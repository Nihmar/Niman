// The Norwegian (Bokmål) strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class NorwegianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'januar',
    'februar',
    'mars',
    'april',
    'mai',
    'juni',
    'juli',
    'august',
    'september',
    'oktober',
    'november',
    'desember',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mar',
    'apr',
    'mai',
    'jun',
    'jul',
    'aug',
    'sep',
    'okt',
    'nov',
    'des',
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
  String get trashTitle => 'Papirkorg';
  @override
  String get trashOpenTitle => 'Åpne papirkorgen';
  @override
  String get trashUseTitle => 'Bruk papirkorgen';
  @override
  String get trashSubtitle => 'Når dette er av, er sletting permanent';
  @override
  String get trashAutoEmptyTitle => 'Tøm papirkorgen automatisk';
  @override
  String get trashAutoEmptySubtitle =>
      'Eldre slettinger forsvinner for godt når biblioteket åpnes';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Aldri'
      : days == 1
      ? '1 dag'
      : '$days dager';
  @override
  String get debugLogsTitle => 'Feilsøksingslogger';
  @override
  String get debugLogsSubtitle => 'Registrer appens hendelser i en minnebuffer';
  @override
  String get lineNumbersTitle => 'Linjetall';
  @override
  String get lineNumbersSubtitle =>
      'Vis kolonnen med linjetall i notateditoren';
  @override
  String get readableLineLengthTitle => 'Lesbar linjelengde';
  @override
  String get readableLineLengthSubtitle =>
      'Hold notatets tekst i en sentrert kolonne i stedet for hele '
      'vindusbredden';
  @override
  String get noteColumnWidthTitle => 'Kolonnebredde';
  @override
  String get noteColumnWidthSubtitle =>
      'Hvor bred notatkolonnen er; 100% er standard';
  @override
  String get keyboardOnOpenTitle => 'Tastatur ved åpning';
  @override
  String get keyboardOnOpenSubtitle =>
      'Viser tastaturet så snart et notat åpnes. Når dette er av: ved første '
      'trykk.';
  @override
  String get editorKindSource => 'Markdown-kilde';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Teksten med symbolene sine, som # og **';
  @override
  String get editorKindWysiwygSubtitle => 'Formatert tekst, redigeres direkte';
  @override
  String get editorKindLastOn => 'Minst én editor må være på';
  @override
  String get settingsFolderToCreate => 'opprettes';
  @override
  String get settingsFolderOnUse =>
      'En mappe som mangler, opprettes første gang den trengs.';
  @override
  String get settingsFolderIsFile => 'Det finnes en fil med dette navnet';
  @override
  String get settingsFolderUnreadable => 'Kan ikke leses';
  @override
  String get settingsSearchHint => 'Søk i innstillinger';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 innstilling funnet' : '$count innstillinger funnet';
  @override
  String get settingsSearchNothing =>
      'Ingen innstilling heter dette. Prøv et kortere ord, eller åpne:';
  @override
  String get settingsSearchFeaturesHint => 'Alt du kan slå på';
  @override
  String get settingsWordsThemes => 'mørk, lys, mørkt tema, nattmodus, farger';
  @override
  String get settingsWordsTextSize =>
      'stor tekst, liten tekst, zoom, forstørre, større bokstaver';
  @override
  String get settingsWordsSpelling =>
      'staving, rettskriving, skrivefeil, feil, rød understreking';
  @override
  String get settingsWordsSync =>
      'sikkerhetskopi, backup, sky, passord, konto, andre enheter';
  @override
  String get settingsWordsShortcuts =>
      'taster, tastekombinasjoner, hurtigtaster';
  @override
  String get settingsWordsFolders => 'sti, plassering, hvor filer lagres';
  @override
  String get settingsWordsClock => 'klokke, tid';
  @override
  String get settingsWordsTray => 'minimere, bakgrunn, ikon, lukkeknapp';
  @override
  String get settingsWordsFeatures =>
      'forvalg, slå på, slå av, skjule, forenkle';
  @override
  String get settingsWordsAbout =>
      'om, versjon, informasjon, hjelp, meld fra om et problem';
  @override
  String get settingsWordsProperties => 'metadata, topptekst, felt';
  @override
  String get settingsWordsOcr => 'skanne, bilde, foto, tekst fra bilder';
  @override
  String get settingsWordsTranscription =>
      'stemme, diktering, tale til tekst, opptak';
  @override
  String get settingsWordsTrash =>
      'gjenopprette, slettede notater, gamle versjoner, angre';
  @override
  String get settingsWordsReminders => 'varsler, påminnelser, alarm';
  @override
  String get settingsWordsNavigation =>
      'nederste linje, faner, meny, startside';
  @override
  String get settingsWordsStudy =>
      'flashkort, spredt repetisjon, kortstokker, repetere';
  @override
  String get settingsWordsIndex =>
      'reparere, manglende notater, søket finner ingenting';
  @override
  String get settingsWordsDictionaries =>
      'betydning, definisjon, slå opp, ordforråd';
  @override
  String get settingsToggleOn => 'På';
  @override
  String get settingsToggleOff => 'Av';
  @override
  String settingTurnOnFirst(String setting) => 'Slå på «$setting» først';
  @override
  String get switchToWysiwygTooltip => 'Bytt til WYSIWYG-editoren';
  @override
  String get switchToSourceTooltip => 'Bytt til Markdown-kilden';
  @override
  String get switchToSourceLabel => 'Kilde';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Utseende og lesing';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Editorens utseende';
  @override
  String get settingsEditorTidy => 'Opprydding i Markdown';
  @override
  String get settingsSectionReminders => 'Påminnelser';
  @override
  String get keyboardShortcutsTitle => 'Tastaturforkortelser';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliotek $name';
  @override
  String get settingsGroupLibraryHint => 'gjelder bare for dette biblioteket';
  @override
  String get settingsGroupAppHint => 'gjelder for alle biblioteker';
  @override
  String get settingsAreaGeneral => 'Generelt';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Språk, varslingsområde, oppdateringer' : 'Språk, oppdateringer';
  @override
  String get settingsAreaHelp => 'Hjelp og info';
  @override
  String get settingsHelpHint =>
      'Kommandoer, Markdown-jukselapp, endringslogg, diagnostikk';
  @override
  String get settingsAppearanceHint => 'Tekst, bøker, tegneserier';
  @override
  String get settingsSectionDiagnostics => 'Diagnostikk';
  @override
  String get settingsAreaJournal => 'Dagbok og kalender';
  @override
  String get settingsJournalHint => 'Innlegg, hendelser, påminnelser';
  @override
  String get settingsAreaIndex => 'Indeks og søk';
  @override
  String get settingsIndexHint => 'PDF-er og bøker, reparasjon av indeksen';
  @override
  String get settingsSectionSearchMisses => 'Hvis søket ikke finner et notat';
  @override
  String get reindexSubtitle =>
      'Leser notatene fra disken på nytt. Prøv dette først.';
  @override
  String get rebuildIndexSubtitle =>
      'Begynner helt på nytt. Notatene røres ikke.';
  @override
  String get settingsAreaTransfer => 'Import, konvertering, eksport';
  @override
  String get settingsSectionImport => 'Import';
  @override
  String get settingsSectionConvert => 'Konvertering';
  @override
  String get settingsSectionCalendars => 'Kalendere';
  @override
  String get settingsScopeDevice => 'bare på denne enheten';
  @override
  String get settingsScopeLibrary => 'for dette biblioteket, på alle enheter';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Mapper og stier';
  @override
  String get settingsAreaTrashHistory => 'Papirkorg og historikk';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Krever et tilkoblet fysisk tastatur';
  @override
  String get settingsSectionUpdates => 'Oppdateringer';
  @override
  String get autoUpdateTitle => 'Automatiske oppdateringer';
  @override
  String get autoUpdateSubtitle =>
      'Sjekk GitHub Releases ved oppstart og hver 6. time';
  @override
  String get checkForUpdatesTitle => 'Se etter oppdateringer';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version er tilgjengelig';
  @override
  String get updateUpToDate => 'Niman er oppdatert';
  @override
  String get updateNoneFound => 'Ingen ny versjon funnet ennå';
  @override
  String get updateCheckFailed => 'Kunne ikke se etter oppdateringer';
  @override
  String get updateInstallerStarted => 'Installasjonsprogrammet er startet';
  @override
  String updateDownloading(Object percent) => 'Laster ned … $percent %';
  @override
  String get updateLater => 'Senere';
  @override
  String get updateInstallPermissionTitle =>
      'Tillat installering av oppdateringen';
  @override
  String get updateInstallPermissionBody =>
      'Android spør én gang før Niman kan installere sine egne oppdateringer. '
      'Slå på «Tillat fra denne kilden» for Niman, og kom tilbake: '
      'installeringen fortsetter.';
  @override
  String get updateOpenSettings => 'Åpne innstillinger';
  @override
  String get updateInstallerFailed => 'Installasjonsprogrammet åpnet seg ikke';
  @override
  String get updateInstallPermissionMissing =>
      'Oppdateringen kan ikke installeres før Niman har tillatelse '
      'til å installere apper. Den nedlastede filen er beholdt: «Last '
      'ned» installerer den uten å laste den ned på nytt.';
  @override
  String get updateReleasePage => 'Utgivelsesside';
  @override
  String get updateTestingBuild =>
      'Testversjoner oppdaterer seg ikke selv: installer den neste manuelt.';
  @override
  String get updateFromAppStore => 'App Store holder Niman oppdatert.';
  @override
  String get updateFromReleasePage =>
      'På en datamaskin oppdaterer ikke Niman seg selv: last ned den nye '
      'versjonen fra GitHub og installer den slik du installerte denne.';
  @override
  String get settingsSpellCheckTitle => 'Stavekontroll';
  @override
  String get settingsSpellCheckSubtitle =>
      'Understreker feilstavinger mens du skriver.';
  @override
  String get spellCheckDictionaryTitle => 'Ordbok';
  @override
  String get spellCheckDictionarySystem => 'Systemstandard';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Velg ordbøker';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Velg alle språkene biblioteket er skrevet på. Et ord går gjennom '
      'når noen av de valgte ordbøkene kjenner det; uten valg bestemmer '
      'systemspråket.';
  @override
  String get spellCheckNoDictionaries =>
      'Ingen ordbøker funnet på dette systemet.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Stavekontroll';
  @override
  String get spellCheckTitle => 'Staving';
  @override
  String get spellCheckEmpty => 'Ingen stavefeil.';
  @override
  String get spellLanguageLabel => 'Notatets språk';
  @override
  String get spellLanguageAuto => 'Bibliotekets språk';
  @override
  String get spellLanguageMissing =>
      'Ingen ordbok for dette språket: notatet blir ikke '
      'kontrollert.';
  @override
  String get spellCheckUnavailable =>
      'hunspell er ikke installert på dette systemet.';
  @override
  String get spellCheckNoSuggestions => 'Ingen forslag';
  @override
  String spellCheckCount(int count) => '$count å gjennomgå';
  @override
  String spellCheckLine(int line) => 'linje $line';
  @override
  String get addWordToDictionary => 'Legg til i ordbogen';
  @override
  String get spellCheckIgnore => 'Ignorer';

  @override
  String indentWidthValue(int spaces) => '$spaces mellomrom';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Lysstyrke';
  @override
  String get themeBrightnessSubtitle =>
      'Lys, mørk eller det enheten er innstilt på';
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
  String get themesInUse => 'I bruk';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nytt tema';
  @override
  String get themeNewName => 'Navn';
  @override
  String get themeNewStartFrom => 'Start fra';
  @override
  String get themeNewRandom => 'Tilfeldige farger';
  @override
  String get themeNameTaken => 'Det finnes allerede et tema med det navnet';
  @override
  String themeDeleteBody(String name) =>
      'Slette «$name»? Fargene forsvinner for godt.';
  @override
  String get themeDuplicate => 'Dupliser';
  @override
  String get themeMenuTooltip => 'Temahandlinger';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Rediger';
  @override
  String get themeEditorTitle => 'Rediger tema';
  @override
  String get themeEditorChrome => 'Grensesnitt';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Oppgavelister (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalender';
  @override
  String get calendarNewEvent => 'Ny hendelse';
  @override
  String get calendarAdd => 'Legg til';
  @override
  String get calendarEndOptional => 'Slutt valgfritt';
  @override
  String get calendarRemindMe => 'Påminn meg';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min før';
  @override
  String get calendarLinePreview => 'Linjen slik den skrives';
  @override
  String get calendarAddEvent => 'Legg til hendelse';
  @override
  String get calendarOpenInFile => 'Åpne i calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Påminnelse kl. $time';
  @override
  String get calendarEndsNever => 'Slutter aldri';
  @override
  String calendarEndsOn(String date) => 'Slutter $date';
  @override
  String get calendarSkipAction => 'Hopp over';
  @override
  String get calendarScopeEditTitle => 'Rediger gjentakende hendelse';
  @override
  String get calendarScopeDeleteTitle => 'Slett gjentakende hendelse';
  @override
  String get calendarScopeThis => 'Denne hendelsen';
  @override
  String get calendarScopeFollowing => 'Denne og følgende hendelser';
  @override
  String get calendarScopeAll => 'Alle hendelser';
  @override
  String get calendarEventDay => 'Dag';
  @override
  String get journalCalendarTitle => 'Kalender';
  @override
  String get journalCalendarNewTabTitle => 'Åpne innlegg i en ny fane';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Et innlegg åpnet fra kalenderen får sin egen fane i stedet for å ta '
      'plassen til det åpne notatet. På en telefon forblir alle notater åpne '
      'uansett.';
  @override
  String get journalEventTimesTitle => 'Hendelsestider';
  @override
  String get journalEventTimesSubtitle =>
      'Som skrevet i filen, eller som en klokke i din tidssone';
  @override
  String get journalEventTimesWritten => 'Som skrevet';
  @override
  String get journalEventTimesClock => 'Klokke';
  @override
  String get themeEditorRolesHint =>
      'Hver farge heter det den eksporterte filen kaller den';
  @override
  String get themeEditorDiscardTitle => 'Forkast endringer';
  @override
  String get themeEditorDiscardBody => 'Fargene du endret lagres ikke';
  @override
  String get themeEditorDiscard => 'Forkast';
  @override
  String get themeEditorBadColor => 'Bruk #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Eksporter';
  @override
  String themeExportDone(String where) => 'Temaet er eksportert til $where';
  @override
  String themeFileFailed(String error) => 'Temaet kunne ikke flyttes: $error';
  @override
  String get themeImport => 'Importer';
  @override
  String get themeImportInvalid => 'Denne filen er ikke et Niman-tema';
  @override
  String themeImportVersion(int version) =>
      'Dette temaet er fra en nyere Niman (versjon $version)';
  @override
  String themeImportBadRole(String role) => 'Filen gir ingen farge for «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Grensesnitttekstens størrelse';
  @override
  String get uiTextScaleSubtitle =>
      'Treet, fanene og dialogene; over systeminnstillingen';
  @override
  String get noteTextScaleTitle => 'Notattekstens størrelse';
  @override
  String get noteTextScaleSubtitle =>
      'Editoren og forhåndsvisingen, som alltid er enige';
  @override
  String get sourceFontTitle => 'Skrifttypen til kildekodeeditoren';
  @override
  String get sourceFontSubtitle =>
      'Skrifttypen kildekodepanelet er satt i; forhåndsvisningen beholder '
      'notatets egen';
  @override
  String get sourceFontMonospace => 'Fast bredde';
  @override
  String get sourceFontSansSerif => 'Uten seriffer';
  @override
  String get sourceFontSerif => 'Med seriffer';
  @override
  String get epubLookTitle => 'Bøkenes utseende';
  @override
  String get epubLookSubtitle =>
      'Tema, skrift og tekststørrelse for EPUB-bøker, adskilt fra notatene';
  @override
  String get epubSameAsApp => 'Som appen';
  @override
  String get epubFontTitle => 'Skrift';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Tekststørrelse';
  @override
  String get epubScopeThis => 'Denne boken';
  @override
  String get epubScopeAll => 'Alle bøker';
  @override
  String get epubScopeThisHint => 'Det du endrer her, gjelder bare denne boken';
  @override
  String get epubScopeAllHint => 'For bøker uten egne valg';
  @override
  String get epubUseSharedLook => 'Bruk verdiene for alle bøker';
  @override
  String get epubThemeForAll => 'Denne fanen gjelder alle bøker';
  @override
  String get epubTwoPagesTitle => 'To sider på bred skjerm';
  @override
  String get epubHyphenateTitle => 'Orddeling';
  @override
  String get epubHyphenateMissing => 'Finnes ikke for språket i denne boken';
  @override
  String get epubIndentTitle => 'Innrykk på første linje';
  @override
  String get epubWeightTitle => 'Tekstens tykkelse';
  @override
  String get epubWeightOnlyLiterata => 'Bare med Literata';
  @override
  String get epubTabText => 'Tekst';
  @override
  String get epubTabParagraphs => 'Avsnitt';
  @override
  String get epubTabPage => 'Side';
  @override
  String get epubLetterSpacingTitle => 'Avstand mellom bokstaver';
  @override
  String get epubWordSpacingTitle => 'Avstand mellom ord';
  @override
  String get epubLineSpacingTitle => 'Linjeavstand';
  @override
  String get epubParagraphSpacingTitle => 'Avstand mellom avsnitt';
  @override
  String get epubMarginTitle => 'Marger';
  @override
  String get epubColumnAsNotes => 'Som notatene';
  @override
  String get epubJustifyTitle => 'Blokkjustert tekst';
  @override
  String get epubSpacingNone => 'Ingen';
  @override
  String get epubResetTab => 'Tilbakestill denne fanen';
  @override
  String get epubColumnFull => 'Teksten fyller allerede skjermen';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % av boka · kapittel $chapter av $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kapittel ≈ $chapter · Bok ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours t $minutes min';
  @override
  String get epubProgressShowBook => 'Vis framdrift i boka';
  @override
  String get epubProgressShowTime => 'Vis gjenstående tid';
  @override
  String get epubProgressShowChapter => 'Vis framdrift i kapittelet';
  @override
  String get epubMoreTooltip => 'Mer for denne boken';

  @override
  String get epubEditAction => 'Rediger tekst';

  @override
  String get epubEditFromHere => 'Rediger herfra';

  @override
  String get epubEditPreviousChapter => 'Forrige kapittel';

  @override
  String get epubEditNextChapter => 'Neste kapittel';

  @override
  String get epubEditChecking => 'Sjekker om denne boken kan redigeres…';

  @override
  String get epubEditNeedsLibrary =>
      'Legg boken til i biblioteket for å redigere den.';

  @override
  String get epubEditProtected =>
      'Denne boken er beskyttet (DRM): den kan ikke redigeres.';

  @override
  String get epubEditSigned =>
      'Denne boken er signert av utgiveren: en endring ville ødelegge '
      'signaturen.';

  @override
  String get epubEditUnsupportedZip =>
      'Filen til denne boken er bygget på en måte som gjør at den ikke kan '
      'skrives om trygt.';

  @override
  String get epubEditNotABook => 'Denne filen er ikke en EPUB-bok.';

  @override
  String get epubEditUnreadable =>
      'Denne boken kunne ikke leses for å sjekkes.';

  @override
  String epubEditLocked(String reason) => 'Skrivebeskyttet: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Dette kapittelet kan ikke redigeres: $reason';

  @override
  String epubEditChanged(int count) =>
      count == 0 ? 'Ingen endringer' : '$count avsnitt endret';

  @override
  String get epubEditDraftKept => 'Kladd lagret på denne enheten';

  @override
  String epubEditStrip(int count) => '$count avsnitt å lagre';

  @override
  String get epubEditStripMerged =>
      'Boken ble endret etter at du skrev disse endringene. De er brukt på '
      'nytt der teksten er den samme.';

  @override
  String get epubEditContinue => 'Fortsett å redigere';

  @override
  String get epubEditDiscard => 'Forkast';

  @override
  String get epubEditDiscardTitle => 'Forkaste endringene?';

  @override
  String get epubEditDiscardBody =>
      'Endringene i denne boken som ikke er lagret, går tapt. Dette kan ikke '
      'angres.';

  @override
  String epubEditUnplacedBanner(int count) =>
      '$count av avsnittene dine kunne ikke plasseres i den endrede boken';

  @override
  String get epubEditShow => 'Vis';

  @override
  String get epubEditUnplacedTitle => 'Avsnitt som ikke kunne plasseres';

  @override
  String get epubEditUnplacedBody =>
      'Boken ble endret etter at du skrev dem. De beholdes her til du setter '
      'dem der de hører hjemme, eller avviser dem.';

  @override
  String get epubEditCopy => 'Kopier';

  @override
  String get epubEditDismiss => 'Avvis';

  @override
  String get epubEditBookChanged =>
      'Boken er endret på disken siden den ble åpnet. Den leses på nytt.';

  @override
  String get epubEditLoadFailed =>
      'Dette kapittelet kunne ikke åpnes for redigering.';

  @override
  String epubEditEditorLabel(String chapter) => 'Redigerer $chapter';

  @override
  String get epubEditLineBreak => 'Linjeskift i avsnittet';

  @override
  String get epubEditNewParagraph => 'Nytt avsnitt';

  @override
  String get epubEditLeaveTitle => 'Forlate med endringer som ikke er lagret?';

  @override
  String get epubEditLeaveBody =>
      'Endringene dine er ikke lagret i boken ennå. Behold dem som en kladd på '
      'denne enheten for å fortsette senere, eller forkast dem: Det kan ikke '
      'angres.';

  @override
  String get epubEditLeaveKeep => 'Behold kladden og forlat';

  @override
  String get epubEditPreviousChange => 'Forrige endring';

  @override
  String get epubEditNextChange => 'Neste endring';

  @override
  String get epubEditNoChangeToShow =>
      'Det er ingenting å vise i teksten: endringene som er igjen er avsnitt '
      'du fjernet.';

  @override
  String get epubEditReadTooltip =>
      'Tilbake til lesing. Endringene dine blir liggende som en kladd på denne '
      'enheten.';

  @override
  String get epubEditSaveTooltip =>
      'Gå gjennom endringene, og lagre dem så i boken';

  @override
  String get epubEditCancelTooltip =>
      'Forlat redigeringen. Hvis det er endringer, velger du hva som skjer med '
      'dem.';

  @override
  String get epubReplaceTitle => 'Erstatt i boken';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 treff' : '$hits treff'} i '
      '${chapters == 1 ? '1 kapittel' : '$chapters kapitler'}';

  @override
  String epubReplaceChosen(int count) => '$count valgt';

  @override
  String get epubReplaceChooseAll => 'Velg alle treff';

  @override
  String get epubReplaceScope =>
      'Det søkes i overskrifter, avsnitt, listepunkter, sitater og fotnoter; '
      'ikke i tabeller og kode.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Erstatt det valgte' : 'Erstatt de $count valgte';

  @override
  String epubReplaceRow(String before, String after) =>
      '«$before» blir til «$after»';

  @override
  String epubReplaceDone(int count) => 'Erstattet: $count.';

  @override
  String epubReplaceLeft(int count) => 'Ikke erstattet: $count';

  @override
  String get epubReplaceWhyLocked => 'i tekst som ikke kan redigeres';

  @override
  String get epubReplaceWhyChanged => 'teksten er endret i mellomtiden';

  @override
  String get epubReplaceWhyEmpties =>
      'det ville ikke være noe igjen av avsnittet';

  @override
  String get epubReplaceWhyLink => 'en lenke ville stå uten tekst';

  @override
  String get epubReplaceWhyUnwritable => 'ordene kan ikke skrives der';

  @override
  String get epubReplaceWhyUnopened => 'kapittelet kunne ikke åpnes';

  @override
  String get epubLockBytes => 'teksten kan ikke skrives tilbake byte for byte';

  @override
  String get epubLockNotXml => 'kapittelet er ikke velformet';

  @override
  String get epubLockNoBody => 'kapittelet har ingen brødtekst';

  @override
  String get epubLockNotTraced => 'plasseringen i boken ble ikke funnet';

  @override
  String get epubLockSeveralElements => 'den består av flere elementer i boken';

  @override
  String get epubLockMergedCells => 'en tabell med sammenslåtte celler';

  @override
  String get epubLockNestedTable => 'en tabell i en tabell';

  @override
  String get epubLockUnevenRows =>
      'en tabell der radene har ulikt antall celler';

  @override
  String get epubLockSvg => 'en vektortegning';

  @override
  String get epubLockFormula => 'en formel';

  @override
  String get epubLockForeign =>
      'den inneholder et element teksten ikke kan beholde';

  @override
  String get epubLockMissingPicture => 'et bilde boken ikke har';

  @override
  String get epubLockCode => 'kode';

  @override
  String get epubLockTerm => 'et begrep i en definisjonsliste';

  @override
  String get epubLockCallout => 'en uthevet boks eller et diagram';

  @override
  String get epubLockTextAfterList => 'ord etter en nestet liste';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'en HTML-blokk';

  @override
  String get epubLockLinkDefinition => 'en lenkedefinisjon';

  @override
  String get epubLockColumns => 'kolonner';

  @override
  String get epubLockAppBlock => 'en blokk en bok ikke kan romme';

  @override
  String get epubLockContents => 'bokens innholdsfortegnelse';

  @override
  String epubFailNotStorable(String what) =>
      'En bok kan ikke lagre dette: $what.';

  @override
  String get epubFailNoteAdded =>
      'En fotnote kan ikke legges til: et kapittels fotnoter hører til boken.';

  @override
  String get epubFailNoteStillCited =>
      'Teksten til en fotnote ble fjernet mens kapittelet fortsatt henviser '
      'til den.';

  @override
  String get epubFailDanglingNote =>
      'Det finnes en henvisning til en fotnote som ikke finnes.';

  @override
  String get epubFailTableColumns =>
      'En tabells kolonner kan ikke legges til eller fjernes.';

  @override
  String get epubFailTableAlignment =>
      'En tabells kolonner kan ikke få justering.';

  @override
  String get epubFailTaskBox =>
      'En avmerkingsboks kan ikke legges til et listepunkt eller fjernes fra '
      'det.';

  @override
  String get epubFailKindChange =>
      'En blokk kan ikke gjøres om til denne typen blokk.';

  @override
  String get epubFailNoPlace =>
      'Det er ingen plass i kapittelet til denne blokken.';

  @override
  String get epubFailFormatting =>
      'Formateringen av dette avsnittet kan ikke endres.';

  @override
  String get epubFailRunsMerge =>
      'Hvis dette fjernes, ville teksten på hver side gå sammen til ett '
      'avsnitt.';

  @override
  String get epubFailItemShape =>
      'Et listepunkt eller en fotnote kan bare romme én blokk.';

  @override
  String get epubFailEmptyChapter => 'Kapittelet ville stå uten tekst.';

  @override
  String get epubFailUnreadable => 'En blokk i boken kunne ikke leses trygt.';

  @override
  String get epubFailMismatch =>
      'Kapittelet ville ikke blitt lest tilbake slik det ble skrevet.';

  @override
  String get epubFailMalformed => 'Kapittelet ville ikke vært velformet.';

  @override
  String get epubEditElsewhere => 'Denne boken redigeres et annet sted.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      '$count avsnitt endret i «$book»';

  @override
  String get epubReviewWorking => 'Leser endringene dine…';

  @override
  String get epubReviewKindChanged => 'Endret';

  @override
  String get epubReviewKindReformatted => 'Formatering endret';

  @override
  String get epubReviewKindAdded => 'Lagt til';

  @override
  String get epubReviewKindRemoved => 'Fjernet';

  @override
  String get epubReviewKindMoved => 'Flyttet';

  @override
  String get epubReviewBefore => 'Før';

  @override
  String get epubReviewAfter => 'Etter';

  @override
  String get epubReviewUndo => 'Angre denne endringen';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 markering i notatene dine oppdateres'
      : '$count markeringer i notatene dine oppdateres';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 markering blir værende i notatet sitt, uten plass i boken'
      : '$count markeringer blir værende i notatene sine, uten plass i boken';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 utheving følger teksten'
      : '$count uthevinger følger teksten';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 merknad følger teksten'
      : '$count merknader følger teksten';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 bokmerke følger teksten'
      : '$count bokmerker følger teksten';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 lenke til denne boken oppdateres'
      : '$count lenker til denne boken oppdateres';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 passasje har ikke lenger plass i boken. Uthevingen blir værende i '
            'notatet.'
      : '$count passasjer har ikke lenger plass i boken. Uthevingene blir '
            'værende i notatene.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: «$quote»';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 sitat du endret i notatene dine, beholdes slik det er.'
      : '$count sitater du endret i notatene dine, beholdes slik de er.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 notat kunne ikke leses. Det prøves på nytt når du lagrer.'
      : '$count notater kunne ikke leses. De prøves på nytt når du lagrer.';

  @override
  String get epubReviewTrash =>
      'Boken slik den var havner i papirkorgen, der du kan gjenopprette den.';

  @override
  String epubReviewSyncSize(String size) =>
      'Synkroniseringen sender hele filen på nytt ($size).';

  @override
  String get epubReviewNoTrash =>
      'Papirkorgen er av: det er ingen vei tilbake til boken slik den var.';

  @override
  String get epubReviewNoTrashConfirm => 'Lagre uten vei tilbake';

  @override
  String get epubReviewCannot => 'Dette avsnittet kan ikke skrives';

  @override
  String get epubReviewGoTo => 'Gå til avsnittet';

  @override
  String get epubReviewSave => 'Lagre i boken';

  @override
  String get epubReviewDiscardAll => 'Forkast alle';

  @override
  String get epubReviewKeepWriting => 'Fortsett å skrive';

  @override
  String get epubCoverMenu => 'Angi omslag…';

  @override
  String get epubCoverTitle => 'Angi omslag';

  @override
  String get epubCoverCurrent => 'Nåværende omslag';

  @override
  String get epubCoverNew => 'Nytt omslag';

  @override
  String get epubCoverChoose => 'Velg et bilde…';

  @override
  String get epubCoverFromLibrary => 'Fra biblioteket…';

  @override
  String get epubCoverPaste => 'Lim inn et bilde';

  @override
  String get epubCoverLink => 'Adressen til et bilde';

  @override
  String get epubCoverClipboardEmpty =>
      'Det er ikke noe bilde på utklippstavlen.';

  @override
  String get epubCoverNotAPicture => 'Dette er ikke et bilde Niman kan lese.';

  @override
  String get epubCoverTooLarge => 'Bildet er for stort.';

  @override
  String get epubRewriteUnsaved =>
      'Boken er under redigering eller har endringer som ikke er lagret. '
      'Lagre eller forkast dem, og prøv så igjen.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Boken ble endret på disken i mellomtiden, og ingenting ble skrevet. '
      'Prøv igjen.';

  @override
  String get epubCoverSet => 'Omslaget er angitt.';

  @override
  String get epubCoverSetTrash =>
      'Omslaget er angitt. Boken slik den var ligger i papirkurven.';

  @override
  String get epubDetailsMenu => 'Rediger detaljer…';

  @override
  String get epubDetailsTitle => 'Rediger detaljer';

  @override
  String get epubDetailsTitleMissing => 'En bok trenger en tittel.';

  @override
  String get epubDetailsAddAuthor => 'Legg til forfatter';

  @override
  String get epubDetailsSortedAs => 'Sorteres som';

  @override
  String get epubDetailsNumber => 'Nummer';

  @override
  String get epubDetailsNumberWrong =>
      'Skriv et tall, for eksempel 3 eller 2.5.';

  @override
  String get epubDetailsYear => 'År';

  @override
  String get epubDetailsYearWrong => 'Skriv året med sifre, for eksempel 1923.';

  @override
  String get epubDetailsPublisher => 'Forlag';

  @override
  String get epubDetailsLanguageWrong =>
      'Skriv en språkkode, for eksempel nb, en eller pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikator: $id';

  @override
  String get epubDetailsSubjects => 'Emner';

  @override
  String get epubDetailsAddSubject => 'Legg til et emne';

  @override
  String get epubDetailsDescriptionNote =>
      'Beskrivelsen har formatering, som går tapt hvis du endrer den.';

  @override
  String get epubDetailsSavedTrash =>
      'Lagret i boken. Boken slik den var ligger i papirkurven.';

  @override
  String get epubContentsDamaged =>
      'Innholdsfortegnelsen i denne boken ligger i en fil med feil og kan '
      'ikke redigeres.';

  @override
  String get epubContentsEdit => 'Rediger innholdet';

  @override
  String get epubContentsNone => 'Denne boken har ingen innholdsfortegnelse.';

  @override
  String get epubContentsAddHere => 'Legg til en oppføring her';

  @override
  String get epubContentsFind => 'Finn overskriftene i teksten';

  @override
  String get epubContentsNoHeadings =>
      'Teksten har ingen overskrifter som ikke allerede er i innholdet.';

  @override
  String get epubContentsNote =>
      'Å fjerne en oppføring fjerner ikke kapittelet: teksten, uthevingene '
      'og lenkene blir der de er.';

  @override
  String get epubContentsNotShown =>
      'Vises ikke under lesing: den har ingen tittel eller ingenting å åpne.';

  @override
  String get epubContentsFromText => 'Fra teksten';

  @override
  String get epubContentsDiffers =>
      'Denne boken har to innholdsfortegnelser, for nyere og for eldre '
      'lesere, og de sier ikke det samme. Når de er lagret, gjør de det.';

  @override
  String get epubContentsOnlyStart =>
      'Ingenting i dette kapittelet kan merkes, så oppføringen åpner ved '
      'starten av det.';

  @override
  String get epubContentsEmpty =>
      'En innholdsfortegnelse må ha minst én oppføring.';

  @override
  String epubContentsLevel(int level) => 'Nivå $level';

  @override
  String get shelfDescriptionMore => 'Vis mer';

  @override
  String get shelfDescriptionLess => 'Vis mindre';

  @override
  String get epubReviewUnplacedNote =>
      'Ikke plassert: det blir værende i kladden din';

  @override
  String get epubReviewEmpty => 'Det er ingenting å lagre.';

  @override
  String get epubReviewBroken => 'Endringene kunne ikke gjennomgås.';

  @override
  String get epubReviewBrokenChanged =>
      'Boken er endret på disken. Gå tilbake til editoren: boken leses på '
      'nytt.';

  @override
  String get epubSaving => 'Lagrer…';

  @override
  String get epubSaved => 'Lagret i boken.';

  @override
  String get epubSaveChanged =>
      'Boken ble endret på disken mens du skrev. Endringene dine er brukt på '
      'den nye teksten: se gjennom dem og lagre på nytt.';

  @override
  String get epubSaveUnverified =>
      'Den nye boken stemte ikke med den gamle, så ingenting er endret.';

  @override
  String get epubSaveRefused =>
      'Denne boken kan ikke redigeres lenger, så ingenting er endret.';

  @override
  String get epubSaveUnwritable =>
      'Boken kunne ikke skrives: det er ikke plass eller tillatelse. '
      'Ingenting er endret.';

  @override
  String get epubSaveStale =>
      'Teksten ble endret mens endringene ble kontrollert. Se gjennom dem og '
      'lagre på nytt.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Boken er lagret, men 1 notat kunne ikke oppdateres.'
      : 'Boken er lagret, men $count notater kunne ikke oppdateres.';

  @override
  String get epubSaveTryAgain => 'Prøv igjen';

  @override
  String get epubSaveUnexpected =>
      'Boken kunne ikke lagres. Ingenting er endret; detaljene står i loggen.';

  @override
  String get epubShowControlsHint => 'Vis kontrollene';
  @override
  String get epubStatusClockTitle => 'Klokke i fullskjerm';
  @override
  String get epubStatusBatteryTitle => 'Batteri i fullskjerm';
  @override
  String get epubStatusSubtitle => 'Mens du leser en bok i fullskjerm';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Les høyt';
  @override
  String get readAloudFromHere => 'Les høyt herfra';
  @override
  String get readAloudStop => 'Stopp opplesingen';
  @override
  String get readAloudPrevious => 'Forrige avsnitt';
  @override
  String get readAloudNext => 'Neste avsnitt';
  @override
  String get readAloudPause => 'Pause';
  @override
  String get readAloudResume => 'Fortsett';
  @override
  String readAloudSpeed(String speed) => 'Hastighet $speed';
  @override
  String get readAloudSpeedTitle => 'Hastighet';
  @override
  String get readAloudVoice => 'Stemme';
  @override
  String get readAloudVoiceTitle => 'Stemme og hastighet';
  @override
  String readAloudVoiceNumber(int n) => 'Stemme $n';
  @override
  String get readAloudDefault => 'Standardstemme';
  @override
  String get readAloudLanguage => 'Språk';
  @override
  String get readAloudFromBook => 'fra boka';
  @override
  String get readAloudOnDevice => 'på enheten';
  @override
  String get readAloudNeedsNetwork => 'trenger nettverk';
  @override
  String readAloudListen(String voice) => 'Lytt til $voice';
  @override
  String get readAloudSettings => 'Innstillinger for tekst til tale';
  @override
  String get readAloudBackToVoice => 'Tilbake til stemmen';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · avsnitt $paragraph av $paragraphs';
  @override
  String get readAloudPaused => 'På pause';
  @override
  String get readAloudDeviceVoice => 'enhetens stemme';
  @override
  String readAloudNoVoiceTitle(String language) => 'Ingen stemme på $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Denne boka er på $language, men enheten har ingen stemme for det. Du '
      'kan installere en i systemets innstillinger for tekst til tale, eller '
      'få den lest med standardstemmen.';
  @override
  String get readAloudUseDefault => 'Bruk standardstemmen';
  @override
  String get readAloudInstallVoice => 'Installer en stemme';
  @override
  String get readAloudSample => 'Slik leser denne stemmen.';
  @override
  String get readAloudChannel => 'Opplesing';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Lenkeformat';
  @override
  String get linkTypeSubtitle => 'Hva lenkeknappen i editoren setter inn';
  @override
  String get linkTypeWikilink => 'Wikilenke';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Oppdater lenker etter omdøping eller flytting';
  @override
  String get linkUpdateSubtitle =>
      'Hva som skjer med lenker til et notat eller en mappe som omdøpes eller '
      'flyttes';
  @override
  String get linkUpdateAutomatic => 'Automatisk';
  @override
  String get linkUpdateAsk => 'Spør hver gang';
  @override
  String get linkUpdateNever => 'Aldri';
  @override
  String get linkUpdateAskTitle => 'Oppdatere lenkene?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notater som lenker til det som ble flyttet: $notes. Oppdatere lenkene '
      'deres?';
  @override
  String get linkUpdateConfirm => 'Oppdater';
  @override
  String get linkUpdateKeep => 'La dem stå';
  @override
  String get newItemLocationTitle => 'Nye notater og mapper havner i';
  @override
  String get newItemLocationRoot => 'Bibliotekets rotmappe';
  @override
  String get newItemLocationOpenNote => 'Mappen til det åpne notatet';
  @override
  String get indentWidthTitle => 'Innrykkingsbredde';
  @override
  String get indentWidthSubtitle =>
      'Mellomrom som legges til per innrykksnivå i editoren';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Språk';
  @override
  String get languageSubtitle => 'Språket i appens egen tekst';
  @override
  String get languageSystem => 'System';
  @override
  String get weekStartTitle => 'Ukens første dag';
  @override
  String get weekStartSubtitle =>
      'Hvor kalenderne starter uken. Systemets som standard; en dag valgt her '
      'gjelder på alle bibliotekets enheter.';
  @override
  String get weekStartSystem => 'System';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Legg til et element';
  @override
  String get listAddTooltip => 'Legg til et element';
  @override
  String get listEmpty => 'Ingen elementer ennå';
  @override
  String get listDragHandleLabel => 'Endre rekkefølge på elementet';
  @override
  String get shoppingListName => 'Handleliste';
  @override
  String get checklistName => 'Sjekkliste';
  @override
  String get shoppingQuantityLabel => 'Antall';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Ingen opptak ennå';
  @override
  String get audioRecord => 'Ta opp';
  @override
  String get audioStop => 'Stopp';
  @override
  String get audioPlay => 'Spill av';
  @override
  String get audioDelete => 'Slett opptak';
  @override
  String get audioImport => 'Importer en lydfil';
  @override
  String get audioRecording => 'Tar opp…';
  @override
  String get audioPermissionDenied =>
      'Mikrofontillatelse avslått — opptak krever den.';
  @override
  String get newAudioNoteTitle => 'Nytt talenotat';
  @override
  String get newAudioNoteDefault => 'Mitt opptak';
  @override
  String get showAudioTooltip => 'Vis opptak';
  @override
  String get audioMessageHint => 'Skriv et notat…';
  @override
  String get audioSend => 'Send';
  @override
  String get audioRename => 'Endre navn på opptak';
  @override
  String get audioDescriptionHint => 'Beskriv dette opptaket…';
  @override
  String get audioEditDescription => 'Rediger beskrivelse';
  @override
  String get audioCopyDescription => 'Kopier beskrivelse';
  @override
  String get audioDescriptionCopied => 'Beskrivelse kopiert';
  @override
  String get audioDeleteNote => 'Slett notat';
  @override
  String get audioEditNote => 'Rediger notat';
  @override
  String get audioPause => 'Pause';
  @override
  String get audioSpeed => 'Avspillingshastighet';
  @override
  String get audioEditTitle => 'Rediger tittel';
  @override
  String get audioTitleHint => 'Gi opptaket en tittel…';
  @override
  String audioUntitled(int n) => 'Opptak $n';
  @override
  String get audioMoreActions => 'Flere handlinger';
  @override
  String get audioDiscardRecording => 'Forkast opptak';
  @override
  String get audioPauseRecording => 'Sett opptaket på pause';
  @override
  String get audioResumeRecording => 'Fortsett opptaket';
  @override
  String get audioRecordingPaused => 'Pauset';
  @override
  String get audioSavingRecording => 'Lagrer…';

  @override
  String get audioSlideUpToLock => 'Skyv opp for å låse';
  @override
  String get audioPlayFailed => 'Lyden kunne ikke spilles av';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Hurtignotat';
  @override
  String get trayOpen => 'Åpne Niman';
  @override
  String get trayQuit => 'Avslutt';
  @override
  String get closeToTrayTitle => 'Lukk til systemkurven';
  @override
  String get closeToTraySubtitle =>
      'Vinduets × skjuler Niman og lar det kjøre, så påminnelser fortsatt '
      'kommer. Avslutt fra ikonets meny.';
  @override
  String get shortcutNewTodo => 'Ny oppgave';
  @override
  String get shortcutNewNote => 'Nytt notat';
  @override
  String get shortcutNewList => 'Ny liste';
  @override
  String get shortcutNewAudio => 'Nytt talenotat';
  @override
  String get shortcutToggleSidebar => 'Vis eller skjul filtreet';
  @override
  String get shortcutCloseTab => 'Lukk det gjeldende notatet';
  @override
  String get shortcutReopenTab => 'Åpne lukket fane på nytt';
  @override
  String get shortcutNextTab => 'Neste åpne notat';
  @override
  String get shortcutPreviousTab => 'Forrige åpne notat';
  @override
  String get shortcutNoteBack => 'Tilbake';
  @override
  String get shortcutNoteForward => 'Fremover';
  @override
  String get shortcutEditorSection => 'I editoren';
  @override
  String get shortcutFormatSection => 'Formatering';
  @override
  String get shortcutCursorSection => 'Markør og utvalg';
  @override
  String get cursorWordLeft => 'Ord til venstre';
  @override
  String get cursorWordRight => 'Ord til høyre';
  @override
  String get cursorRowStart => 'Starten av raden';
  @override
  String get cursorRowEnd => 'Slutten av raden';
  @override
  String get cursorLineStart => 'Starten av linjen';
  @override
  String get cursorLineEnd => 'Slutten av linjen';
  @override
  String get cursorNoteStart => 'Starten av notatet';
  @override
  String get cursorNoteEnd => 'Slutten av notatet';
  @override
  String get cursorParagraphUp => 'Forrige avsnitt';
  @override
  String get cursorParagraphDown => 'Neste avsnitt';
  @override
  String get cursorPageUp => 'Side opp';
  @override
  String get cursorPageDown => 'Side ned';
  @override
  String get cursorDeleteWordBefore => 'Slett ordet før';
  @override
  String get cursorDeleteWordAfter => 'Slett ordet etter';
  @override
  String get cursorDeleteToLineStart => 'Slett til starten av linjen';
  @override
  String get cursorDeleteToLineEnd => 'Slett til slutten av linjen';
  @override
  String cursorSelect(String what) => 'Marker: $what';
  @override
  String get shortcutFind => 'Søk';
  @override
  String get shortcutReplace => 'Finn og erstat';
  @override
  String get shortcutSavingNote =>
      'Endringer lagres automatisk, så det finnes ingen '
      'lagringsforkortelse.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Laster…';
  @override
  String get noteStatusSaving => 'Lagrer…';
  @override
  String get noteStatusUnsaved => 'Ikke lagret';
  @override
  String get noteStatusSaved => 'Lagret';
  @override
  String get noteStatusError => 'Feil';
  @override
  String get noteStatusSaveFailed => 'Ikke lagret · prøv igjen';
  @override
  String get noteSaveFailedSnack =>
      'Notatet kunne ikke lagres. Niman prøver igjen.';
  @override
  String get noteStatusGone => 'Ikke på disken · lagre på nytt';
  @override
  String get noteGoneSnack =>
      'Dette notatet finnes ikke lenger på disken. Teksten er bevart '
      'her – trykk på statusen for å lagre det på nytt.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Kunne ikke lagre «$name». Teksten er bevart i minnet.';
  @override
  String get noteChangedOnDisk =>
      'Et annet program endret notatet. Den versjonen er bevart i historikken.';
  @override
  String get noteNotText =>
      'Denne filen er ikke et tekstnotat, så Niman kan ikke vise den her.';
  @override
  String get noteReadAsWindows1252 =>
      'Denne filen er ikke i UTF-8, så den ble lest som Windows-1252. Ved '
      'lagring skrives den som UTF-8.';
  @override
  String get noteLoadFailed => 'Notatet kunne ikke åpnes.';
  @override
  String get noteLoadMissing =>
      'Filen til notatet finnes ikke lenger på disken.';
  @override
  String get noteLoadDenied => 'Niman har ikke tillatelse til å lese notatet.';
  @override
  String get noteLoadLocked =>
      'Et annet program bruker notatet. Prøv igjen om et øyeblikk.';
  @override
  String wordCount(int count) => '$count ord';
  @override
  String wordGoalTooltip(int count, int goal) => 'Ordmål: $count / $goal';
  @override
  String get outlineTooltip => 'Struktur';
  @override
  String get outlineNoHeadings => 'Ingen overskrifter';
  @override
  String get outlineNoTitle => '(uten tittel)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Fet';
  @override
  String get toolbarItalic => 'Kursiv';
  @override
  String get toolbarStrikethrough => 'Gjennomstreking';

  @override
  String get toolbarHighlight => 'Utheving';
  @override
  String get toolbarSuperscript => 'Opphøyd';
  @override
  String get toolbarUnderline => 'Understreking';
  @override
  String get toolbarLink => 'Lenke';
  @override
  String get toolbarCode => 'Kodeblokk';
  @override
  String get toolbarImage => 'Sett inn bilde';
  @override
  String get toolbarTable => 'Tabell';

  @override
  String get toolbarColumns => 'Kolonner';

  @override
  String get columnsLeft => 'Venstre kolonne';

  @override
  String get columnsRight => 'Høyre kolonne';
  @override
  String get tableRow => 'Rad';
  @override
  String get tableColumn => 'Kolonne';
  @override
  String get tableAddRowAbove => 'Sett inn rad over';
  @override
  String get tableAddRowBelow => 'Sett inn rad under';
  @override
  String get tableMoveRowUp => 'Flytt rad opp';
  @override
  String get tableMoveRowDown => 'Flytt rad ned';
  @override
  String get tableDuplicateRow => 'Dupliser rad';
  @override
  String get tableDeleteRow => 'Slett rad';
  @override
  String get tableAddColumnLeft => 'Sett inn kolonne til venstre';
  @override
  String get tableAddColumnRight => 'Sett inn kolonne til høyre';
  @override
  String get tableMoveColumnLeft => 'Flytt kolonne til venstre';
  @override
  String get tableMoveColumnRight => 'Flytt kolonne til høyre';
  @override
  String get tableAlignLeft => 'Venstrejuster';
  @override
  String get tableAlignCenter => 'Midtstill';
  @override
  String get tableAlignRight => 'Høyrejuster';
  @override
  String get tableDuplicateColumn => 'Dupliser kolonne';
  @override
  String get tableDeleteColumn => 'Slett kolonne';
  @override
  String get tableSortAscending => 'Sorter etter kolonne (A → Å)';
  @override
  String get tableSortDescending => 'Sorter etter kolonne (Å → A)';
  @override
  String get tableAddRow => 'Legg til rad';
  @override
  String get tableAddColumn => 'Legg til kolonne';
  @override
  String get cheatsheetTitle => 'Markdown-jukselapp';
  @override
  String get cheatsheetCopy => 'Kopier';
  @override
  String get cheatsheetCopied => 'Kopiert';
  @override
  String get copyCode => 'Kopier kode';
  @override
  String get codeCopied => 'Kode kopiert';
  @override
  String get cheatsheetInsert => 'Sett inn i notatet';
  @override
  String get cheatHeadings => 'Overskrifter';
  @override
  String get cheatEmphasis => 'Fet, kursiv, gjennomstreket';
  @override
  String get cheatHtmlFormats => 'Understreket, hevet, senket';
  @override
  String get cheatLists => 'Lister';
  @override
  String get cheatChecklists => 'Sjekklister';
  @override
  String get cheatQuotes => 'Sitater';

  @override
  String get cheatCallouts => 'Uthevede blokker';
  @override
  String get cheatLinks => 'Lenker';
  @override
  String get cheatWikilinks => 'Lenker til notater';
  @override
  String get cheatEmbeds => 'Bilder og innbygginger';
  @override
  String get cheatTags => 'Tagger';
  @override
  String get cheatInlineCode => 'Kode i en setning';
  @override
  String get cheatCodeBlocks => 'Kodeblokker';
  @override
  String get cheatMath => 'Matematikk';
  @override
  String get cheatTables => 'Tabeller';

  @override
  String get cheatColumns => 'Kolonner';
  @override
  String get cheatFootnotes => 'Fotnoter';
  @override
  String get cheatRule => 'Horisontal linje';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB-metadata';
  @override
  String get cheatTemplates => 'Malplassholdere';
  @override
  String get menuAddLink => 'Legg til lenke';
  @override
  String get menuAddExternalLink => 'Legg til ekstern lenke';
  @override
  String get menuOpenLink => 'Åpne lenke';
  @override
  String get menuCopyLink => 'Kopier lenke';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Avsnitt';
  @override
  String get menuInsert => 'Sett inn';
  @override
  String get menuBody => 'Brødtekst';
  @override
  String get formatSubscript => 'Senket';
  @override
  String get formatInlineCode => 'Kode';
  @override
  String get insertFootnote => 'Fotnote';
  @override
  String get insertCallout => 'Uthevet blokk';
  @override
  String get insertRule => 'Horisontal linje';
  @override
  String get insertCodeBlock => 'Kodeblokk';
  @override
  String get insertMathBlock => 'Matematikkblokk';
  @override
  String get menuHeadingWord => 'Overskrift';
  @override
  String get toolbarHeading => 'Overskrift';
  @override
  String get toolbarList => 'Liste';
  @override
  String get toolbarOrderedList => 'Nummerert liste';
  @override
  String get toolbarChecklist => 'Sjekkliste';
  @override
  String get toolbarQuote => 'Sitat';
  @override
  String get toolbarIndent => 'Rykk inn';
  @override
  String get toolbarOutdent => 'Rykk ut';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Verktøy';
  @override
  String get formatPanelOpen => 'Formateringspanel';
  @override
  String get toolbarInlineMath => 'Formel i teksten';
  @override
  String get toolbarEmbedNote => 'Bygg inn et notat';
  @override
  String get formatPanelBack => 'Tilbake til tastaturet';
  @override
  String get formatPanelBody => 'Tekst';
  @override
  String get formatPanelImage => 'Bilde';
  @override
  String get formatPanelNoImage =>
      'Utenfor et bibliotek er det ikke noe sted å kopiere bildet til';
  @override
  String get editorToolsTitle => 'Redigeringsverktøy';
  @override
  String get toolCountListTitle => 'Tell en liste';
  @override
  String get toolCountListSubtitle =>
      'Summerer det radene lister opp, som en sjekkliste';
  @override
  String get toolCountListNeedsList => 'Dette notatet har ingen liste å telle';
  @override
  String get tallySourceLabel => 'Liste';
  @override
  String get tallyCutLabel => 'Les hver rad som';
  @override
  String get tallyCutDash => 'Navn - verdier';
  @override
  String get tallyCutColon => 'Navn: verdier';
  @override
  String get tallyCutCommas => 'Verdier atskilt med komma';
  @override
  String get tallyCutWhole => 'Hele raden som én verdi';
  @override
  String get tallySortLabel => 'Rekkefølge';
  @override
  String get tallySortCount => 'Flest først';
  @override
  String get tallySortAlphabetical => 'Alfabetisk';
  @override
  String get tallySortFirstSeen => 'Som oppført';
  @override
  String get tallyInsert => 'Sett inn';
  @override
  String get tallyUpdate => 'Oppdater';
  @override
  String get tallyNothingToCount => 'Her er det ingenting å telle';
  @override
  String get headingDialogTitle => 'Overskriftsnivå';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Editorverktøylinje';
  @override
  String get toolbarSettingsHint =>
      'Dra for å endre rekkefølge; øyet viser eller skjuler en knapp.';
  @override
  String get toolbarShowButton => 'Vis';
  @override
  String get toolbarHideButton => 'Skjul';
  @override
  String get toolbarResetOrder => 'Gjenopprett standard';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Vis forhåndsvising';
  @override
  String get showEditorTooltip => 'Vis editor';
  @override
  String get noteModeEdit => 'Rediger';
  @override
  String get noteModeRead => 'Les';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Søk i notater';
  @override
  String get searchModeWords => 'Ord';
  @override
  String get searchModeContains => 'Inneholder';
  @override
  String get searchEmptyHint =>
      'Skriv for å søke i biblioteket. Legg til filtre som #tag, in:mappe '
      'eller status:draft; knappen ? viser syntaksen';
  @override
  String get searchTooShortHint => 'Skriv minst 2 tegn';
  @override
  String get searchBooksTitle => 'Søk i PDF-er og bøker';
  @override
  String get searchBooksSubtitle =>
      'Leser teksten i bibliotekets PDF-er og EPUB-er i bakgrunnen '
      'slik at søket kan finne den. Det tar minutter til timer, og '
      'ordene lagres i en fil bare på denne enheten.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Leste bøker: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Kunne ikke leses: $count';
  @override
  String get searchBooksNone => 'Ingen PDF-er eller EPUB-er i biblioteket';
  @override
  String get searchNoMatches => 'Ingen treff';
  @override
  String get searchLoadMore => 'Vis mer';
  @override
  String get searchFiltersTooltip => 'Filtre';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Mappe';
  @override
  String get searchFilterModifiedSince => 'Endret siden';
  @override
  String get searchFilterModifiedBefore => 'Endret før';
  @override
  String get searchFilterCreatedSince => 'Opprettet siden';
  @override
  String get searchFilterCreatedBefore => 'Opprettet før';
  @override
  String get searchFilterHasLinks => 'Har lenker';
  @override
  String get searchFilterHasTasks => 'Har åpne oppgaver';
  @override
  String get searchFilterType => 'Notattype';
  @override
  String get searchFilterLinksTo => 'Lenker til';
  @override
  String get searchOrderRelevance => 'Relevans';
  @override
  String get searchHelpTitle => 'Søkesyntaks';
  @override
  String get searchHelpWords =>
      'Begge ordene; det siste også som begynnelsen på et ord';
  @override
  String get searchHelpPhrase => 'Den nøyaktige frasen';
  @override
  String get searchHelpNot => 'Uten ordet';
  @override
  String get searchHelpOr => 'Det ene eller det andre (OR med store bokstaver)';
  @override
  String get searchHelpTag => 'Har taggen';
  @override
  String get searchHelpField =>
      'Frontmatter-felt (status = draft fungerer også)';
  @override
  String get searchHelpFolder => 'I mappen';
  @override
  String get searchHelpDates =>
      'Endret eller opprettet: et år, en måned eller en dag, med > < >= <=';
  @override
  String get searchHelpCompare =>
      'notater etter tallet eller datoen i en egenskap, også 18..30';
  @override
  String get searchHelpSort =>
      'i rekkefølgen til en egenskap; med minus de største først';
  @override
  String get searchHelpLinks => 'Har en lenke til et annet notat';
  @override
  String get searchHelpType => 'Notater av den typen';
  @override
  String get searchHelpLinksTo => 'Notater som lenker til notatet';
  @override
  String get searchHelpNotes =>
      'OR forbinder to ord eller to filtre; mellom et ord og et filter er det '
      'bare ordet OR.';
  @override
  String get searchInFolderAction => 'Søk i denne mappen';
  @override
  String get searchRecentTitle => 'Siste søk';
  @override
  String get searchSavedTitle => 'Lagrede søk';
  @override
  String get searchRemoveRecent => 'Fjern fra siste søk';
  @override
  String get searchSaveQuery => 'Lagre dette søket';
  @override
  String get searchUnsaveQuery => 'Fjern fra lagrede søk';
  @override
  String get searchSavedMoveToTop => 'Flytt til toppen';
  @override
  String get searchStop => 'Stopp';
  @override
  String searchScanning(int scanned, int total) =>
      'Søker… $scanned av $total notater';
  @override
  String searchShowingFirst(int shown, int total) =>
      'De første $shown av $total';
  @override
  String searchTasksAndEvents(int count) => 'Oppgaver og hendelser · $count';
  @override
  String searchInBooks(int count) => 'I bøker · $count';
  @override
  String searchBookPage(String page) => 'Side $page';
  @override
  String searchNotes(int count) => 'Notater · $count';
  @override
  String searchMatches(int count) => '$count treff';
  @override
  String searchMatchesAtLeast(int count) => '$count+ treff';
  @override
  String get searchMatchesFurther => 'Treff lenger ned';
  @override
  String get searchLookingInIndex => 'Søker i indeksens ord…';
  @override
  String get searchInsideWords =>
      'Fant ingen hele ord — viser treff inne i ord';
  @override
  String get searchNoWholeWords => 'Fant ingen hele ord';
  @override
  String get searchInsideWordsScan => 'Søk inne i ord (leser alle notater)';
  @override
  String searchDidYouMean(String text) => 'Mente du $text?';
  @override
  String searchGoal(String scope) => 'Mål: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Erstatt…';
  @override
  String get replaceInNoteAction => 'Erstatt i dette notatet…';
  @override
  String get replaceInThisNote => 'Erstatt i dette notatet';
  @override
  String get replaceWithLabel => 'Erstatt med';
  @override
  String get replaceCaseSensitive => 'Skiller store og små bokstaver';
  @override
  String get replaceWholeWordsHint => 'kun eksakte helt-ord-treff erstattes';
  @override
  String get replaceConfirm => 'Erstatt';
  @override
  String get replaceCancel => 'Lukk';
  @override
  String get replaceUnavailable => 'Erstatting er ikke tilgjengelig nå';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'hver forekomst av teksten erstattes, også inni ord';
  @override
  String get replaceRegexHint =>
      r'uttrykket leses linje for linje; $1 setter inn en gruppe';
  @override
  String replaceRegexInvalid(String message) =>
      'Ikke et gyldig uttrykk: $message';

  @override
  String get replaceRegexEmpty =>
      'Uttrykket kan matche ingen tekst og ville erstatte overalt: la det '
      'matche noe tekst';
  @override
  String replaceScopeCapped(int count) =>
      'i de første $count funnede notatene: forhåndsvisningen stopper der, '
      'erstatningen når alle notater';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Finn i notat';
  @override
  String get editorFindHint => 'Finn';
  @override
  String get editorReplaceHint => 'Erstatt';
  @override
  String get editorFindCaseTooltip => 'Skiller store og små bokstaver';
  @override
  String get editorFindWholeWordTooltip => 'Hele ord';
  @override
  String get editorFindRegexTooltip => 'Regulært uttrykk';
  @override
  String get editorFindInSelectionTooltip => 'I markeringen';
  @override
  String get editorFindPreserveCaseTooltip => 'Behold store/små bokstaver';
  @override
  String get editorFindInvalidPattern => 'Ugyldig mønster';
  @override
  String get editorFindPreviousTooltip => 'Forrige treff';
  @override
  String get editorFindNextTooltip => 'Neste treff';
  @override
  String get editorFindCloseTooltip => 'Lukk søk';
  @override
  String get readerFindListTooltip => 'Alle treff';
  @override
  String get readerContentsFilter => 'Filtrer titler';
  @override
  String get editorFindReplaceModeTooltip => 'Erstatningsmodus';
  @override
  String get editorReplaceOneTooltip => 'Erstatt dette treffet';
  @override
  String get editorReplaceAllTooltip => 'Erstatt alle treff';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tags';
  @override
  String get tagsTitle => 'Tags';
  @override
  String get tagsEmpty =>
      'Ingen tags ennå — legg til en #tag eller tags i frontmatter';
  @override
  String get tagsBackTooltip => 'Tilbake til søk';
  @override
  String get tagsNotesEmpty => 'Ingen notater med denne taggen';
  @override
  String tagsNotesCapped(int limit) =>
      'Kun de første $limit vises — søk taggen for å innskrenke';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Gi nytt navn til tagg';
  @override
  String get tagRenameField => 'Nytt navn';
  @override
  String tagRenameCount(int notes) => '$notes notat(er) skrives om';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag finnes allerede: de to taggene slås sammen';
  @override
  String get tagRenameMergeAction => 'Slå sammen';
  @override
  String get tagRenameInvalid =>
      'En tagg består av bokstaver, sifre, _ og -, med / mellom delene';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Omdøpt til #$tag i $notes notat(er)';
  @override
  String tagRenameFailed(int failed) => ' ($failed kunne ikke skrives)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Overskriften "$from" heter nå "$to": oppdatere lenkene i $notes '
      'notat(er)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings overskrifter er omdøpt: oppdatere lenkene i $notes notat(er)?';
  @override
  String get headingLinksUpdate => 'Oppdater lenker';
  @override
  String headingLinksDone(int notes) => 'Lenker oppdatert i $notes notat(er)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Omtaler uten lenke';
  @override
  String get unlinkedMentionsEmpty =>
      'Ingen andre notater nevner dette uten lenke';
  @override
  String get unlinkedMentionsLink => 'Lenk';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Lenken ble ikke funnet';
  @override
  String get headingNotFoundTitle => 'Overskriften ble ikke funnet';
  @override
  String get blockNotFoundTitle => 'Blokken ble ikke funnet';
  @override
  String get ambiguousLinkTitle => 'Flere notater samsvarer';
  @override
  String get linksToNoteTitle => 'Lenker til dette notatet';
  @override
  String get linksToNoteEmpty => 'Ingen notater lenker hit ennå';
  @override
  String get linksToNoteEmbed => 'innebygd';
  @override
  String get linksToNoteFurther => 'Nevnt lenger ned';
  @override
  String linksUpdating(int done, int total) =>
      'Oppdaterer lenker: $done av $total';
  @override
  String get openLinkFailed => 'Kunne ikke åpne lenken';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Notatet finnes ikke';
  @override
  String missingNoteDialogBody(String path) => 'Opprette „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Ferdig';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Alle datoer';
  @override
  String get todoFilter => 'Filtrer';
  @override
  String get todoNoTokens => 'Ingen token i denne listen';
  @override
  String get todoEmptyOpen => 'Ingen pågående oppgaver ennå';
  @override
  String get todoEmptyFiltered => 'Ingen oppgaver samsvarer';
  @override
  String get todoTitle => 'Å gjøre';
  @override
  String get todoAddTooltip => 'Legg til oppgave';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt-formatet';
  @override
  String get todoHelpTooltip => 'Formatinformasjon';
  @override
  String get todoHelpIntro =>
      'Oppgavene dine er én vanlig tekstfil, én oppgave per linje. Niman '
      'skriver syntaksen for deg, men ingenting skjules: du kan redigere '
      'filen i redaktøren du vil og Niman leser den igjen.';
  @override
  String get todoHelpFilesTitle => 'De to filene';
  @override
  String get todoHelpFilesBody =>
      'Åpne oppgaver ligger i todo.txt i roten av biblioteket. Fullfør én '
      'og linjen flyttes til done.txt, så todo.txt holdes kort. Hvis en '
      'fullført linje havner tilbake i todo.txt arkiverer Niman den neste '
      'gang den leser filene.';
  @override
  String get todoHelpLineTitle => 'En linjes anatomi';
  @override
  String get todoHelpLineBody =>
      'Alt før beskrivelsen er valgfritt og må komme i denne '
      'rekkefølgen:';
  @override
  String get todoHelpDoneBody =>
      'Markerer oppgaven som ferdig. Niman legger den til når du krysser av '
      'i avmerkingsfeltet.';
  @override
  String get todoHelpPriority => '(A) til (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritet. A er den høyeste. Vises som et merke i listen.';
  @override
  String get todoHelpDatesBody =>
      'Ferdigstillelsesdato, så opprettingsdato. Med bare én dato er det '
      'opprettingsdatoen, med mindre linjen starter med x.';
  @override
  String get todoHelpTokensTitle => 'Prosjekter, kontekster og tags';
  @override
  String get todoHelpTokensBody =>
      'Overalt i beskrivelsen blir et ord med ett av disse prefiksene en '
      'chip du kan filtrere på. Intet er forhåndsdefinert: en token finnes '
      'så snart du skriver den.';
  @override
  String get todoHelpProjectBody =>
      'Hva oppgaven hører til, for eksempel +kjøkken eller +oppgave.';
  @override
  String get todoHelpContextBody =>
      'Hvor eller hvordan du gjør den, for eksempel @hjem eller @samtaler.';
  @override
  String get todoHelpHashtagBody =>
      'Et fritt label, for alt de to andre ikke dekker.';
  @override
  String get todoHelpTagsTitle => 'Datoer og påminnelser';
  @override
  String get todoHelpTagsBody =>
      'Disse er nøkkel:verdi-tags. Niman skriver dem fra '
      'oppgavedialogen og leser dem hvor de enn dukker opp på linjen.';
  @override
  String get todoHelpDueBody =>
      'Fristen. Styrt av det fargede merket og datofiltrene.';
  @override
  String get todoHelpRemBody =>
      'Når et varsel skal sendes, i din lokale tid. Det utløses med '
      'skjermen av og appen lukket.';
  @override
  String get todoHelpRemDesktop =>
      'På skrivebord må Niman kjøre når det er tid: påminnelsen vises mens '
      'appen er åpen, og intet utløses når den er lukket.';
  @override
  String get todoHelpOtherBody =>
      'Beholdt nøyaktig som skrevet, slik at tags fra andre todo.txt-app '
      'overlever en rundtur. Niman handler ikke på dem, rec: included: en '
      'gjentagende oppgave gjentas ennå ikke.';
  @override
  String get todoHelpEditTitle => 'Redigering utenfor Niman';
  @override
  String get todoHelpEditBody =>
      'En oppgave du ikke har rørt skrives tilbake byte for byte, rart '
      'mellomrum medregnet. Rediger en linje og Niman skriver om nettopp '
      'den linjen i sitt kanoniske format og rører resten av filen ikke.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Legg til oppgave';
  @override
  String get todoEditTitle => 'Rediger oppgave';
  @override
  String get todoDescriptionHint => 'Beskrivelse';
  @override
  String get todoCancel => 'Avbryt';
  @override
  String get todoSave => 'Lagre';
  @override
  String get todoEditAction => 'Rediger';
  @override
  String get todoDeleteAction => 'Slett';
  @override
  String get todoSetDue => 'Angi forfall';
  @override
  String get todoDueTomorrow => 'I morgen';
  @override
  String get todoDueNextWeek => 'Om en uke';
  @override
  String get todoPickDate => 'Velg en dato…';
  @override
  String get todoQuickAddHint =>
      'Legg til en oppgave — +prosjekt @kontekst due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Forfalt';
  @override
  String get todoDueToday => 'I dag';
  @override
  String get todoDueNext7 => 'Neste 7 dager';
  @override
  String get todoDueNoDate => 'Ingen dato';
  @override
  String get todoSectionLater => 'Senere';
  @override
  String todoSectionPriority(String letter) => 'Prioritet $letter';
  @override
  String get todoSectionNoPriority => 'Ingen prioritet';
  @override
  String get todoClearFilters => 'Fjern';
  @override
  String todoFilteredCount(int shown, int total) => '$shown av $total';
  @override
  String todoFilterActive(int count) => 'Filtrer · $count';
  @override
  String todoDoneOn(String date) => 'Ferdig $date';
  @override
  String get todoRowDue => 'Forfall';
  @override
  String get todoRowDueToday => 'Forfaller i dag';
  @override
  String get todoSortTooltip => 'Sorter';
  @override
  String get todoSortDue => 'Forfallsdato';
  @override
  String get todoSortPriority => 'Prioritet';
  @override
  String get todoSortCreation => 'Opprettingsdato';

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
  String get todoNoReminder => 'Ingen påminnelse';
  @override
  String get todoAddProject => '+ Prosjekt';
  @override
  String get todoAddContext => '@ Kontekst';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Prosjekter';
  @override
  String get todoColumnContexts => 'Kontekster';
  @override
  String get todoColumnTags => 'Tagger';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Oppgavepåminnelser';
  @override
  String get todoReminderChannelDescription =>
      'Planlagte varsler for oppgaver med påminnelsestid.';
  @override
  String get todoReminderBody => 'Å-gjøre-påminnelse';
  @override
  String get todoReminderFallbackTitle => 'Oppgavepåminnelse';
  @override
  String get todoReminderBlocked =>
      'Varsler er slått av, så påminnelser vises ikke.';
  @override
  String get todoReminderBattery =>
      'Batterioptimering er slått på for Niman. Systemet kan la appen '
      'sovne og miste ventende påminnelser.';
  @override
  String get todoReminderInexact =>
      'Denne enheten tillater ikke nøyaktige alarmer, så en påminnelse kan '
      'ankomme flere minutter seint med skjermen av.';
  @override
  String get reminderShowTokensTitle => 'Tags i påminnelsevarsler';
  @override
  String get reminderShowTokensSubtitle =>
      'Beholder +prosjekt, @kontekst og #tag i varselet. Når dette er av: '
      'bare teksten i oppgaven.';
  @override
  String get todoReminderFixAction => 'Åpne innstillinger';
  @override
  String get todoReminderDismissAction => 'Avvis';
  @override
  String get todoReminderDue => 'Forfall';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Avbryt';
  @override
  String get actionDownload => 'Last ned';
  @override
  String get actionCreate => 'Opprett';
  @override
  String get actionNew => 'Ny';
  @override
  String get actionSave => 'Lagre';
  @override
  String get actionClear => 'Tøm';
  @override
  String get actionChoose => 'Velg';
  @override
  String get actionDelete => 'Slett';
  @override
  String get actionRename => 'Endre navn';
  @override
  String get renameNameInvalid =>
      'Navnet inneholder et tegn filsystemet avviser.';
  @override
  String renameNameTaken(String name) => 'Mappen har allerede «$name».';
  @override
  String get actionMove => 'Flytt';
  @override
  String get actionDuplicate => 'Dupliser';
  @override
  String get saveAndClose => 'Lagre og lukk';
  @override
  String get closeUnsavedTitle => 'Ulagre endringer';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” har endringer som ikke er lagret ennå. '
          'Lagre dem før lukking?';
    }
    return '${names.length} notater har endringer som ikke er lagret '
        'ennå. Lagre dem før lukking?';
  }

  @override
  String get closeSaveFailed => 'Kunne ikke lagre; fortsatt åpen.';
  @override
  String get actionRestore => 'Gjenopprett';
  @override
  String get actionEmpty => 'Tøm';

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
  String get windowRestoreTooltip => 'Gjenopprett';
  @override
  String get windowCloseTooltip => 'Lukk';
  @override
  String get tabFiles => 'Notater';
  @override
  String get tabSearch => 'Søk';
  @override
  String get tabSettings => 'Innstillinger';
  @override
  String get quickNoteTitle => 'Hurtignotat';
  @override
  String get treeEmpty => 'Ingen notater ennå';
  @override
  String get railHidePlace => 'Skjul fra linjen';
  @override
  String get emptyLibraryTitle => 'Her er det ingenting ennå';
  @override
  String get emptyLibraryBody =>
      'Hvert notat er en Markdown-fil i mappen du valgte.';
  @override
  String get emptyLibraryWrite => 'Skriv det første notatet';
  @override
  String get emptyLibraryWriteHint => 'Gi det et navn og begynn å skrive';
  @override
  String get emptyLibraryImportFolderHint => 'Også en Obsidian-vault';
  @override
  String get emptyLibraryImportNotion => 'Importer fra Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Fra den eksporterte filen';
  @override
  String get selectANote => 'Velg et notat';
  @override
  String get showListTooltip => 'Vis liste';
  @override
  String get editRawTooltip => 'Rediger rå';

  @override
  String get sortLastModified => 'Sist endret';

  @override
  String get sortDateCreated => 'Opprettelsesdato';

  @override
  String get sortSize => 'Størrelse';

  @override
  String get sortAscending => 'Stigende';

  @override
  String get sortDescending => 'Synkende';
  @override
  String get viewList => 'Liste';
  @override
  String get viewGrid => 'Rutenett';
  @override
  String get viewGroup => 'Visning';
  @override
  String get folderUpTooltip => 'Opp (Alt+Opp)';
  @override
  String get breadcrumbMoreTooltip => 'Flere mapper';
  @override
  String get libraryCrumb => 'Bibliotek';
  @override
  String folderEmpty(String name) => 'Ingenting i $name ennå';
  @override
  String get folderEmptyHint =>
      'Trykk + for å lage et notat eller en mappe her.';
  @override
  String get newNoteTitle => 'Nytt notat';
  @override
  String get newItemTooltip => 'Ny';
  @override
  String get closeMenuTooltip => 'Lukk';
  @override
  String get shellActionFailed => 'Handlingen kunne ikke fullføres';
  @override
  String get newFolderTitle => 'Ny mappe';
  @override
  String get newNoteSameFolder => 'Nytt notat i samme mappe';
  @override
  String get newFromTemplateSameFolder => 'Nytt fra mal i samme mappe';
  @override
  String trashOriginalPath(String path) => 'lå i $path';
  @override
  String get trashOriginalRoot => 'var i roten av biblioteket';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 element' : '$count elementer';
  @override
  String get newNoteHere => 'Nytt notat her';
  @override
  String get newAudioNoteHere => 'Nytt talenotat her';
  @override
  String get newSlidesHere => 'Ny presentasjon her';
  @override
  String get newFlashcardsHere => 'Nye flashcards her';
  @override
  String get newFolderHere => 'Ny mappe her';
  @override
  String get newListNoteTitle => 'Nytt listenotat';
  @override
  String get newListNoteDefault => 'Min liste';
  @override
  String get setAsQuickNote => 'Sett som hurtignotat';
  @override
  String get currentQuickNote => 'Gjeldende hurtignotat';
  @override
  String pinnedSectionCount(int count) => 'Festet · $count';
  @override
  String get templateFolderTitle => 'Malmappe';
  @override
  String get newFromTemplateTitle => 'Ny fra mal';
  @override
  String get newFromTemplateHere => 'Ny fra mal her';
  @override
  String get templateOpenFailed => 'Malen kunne ikke åpnes';
  @override
  String get templateFormTitle => 'Fyll inn malen';
  @override
  String get templateFormBacklink => 'Lenket fra';
  @override
  String get templateFormNoNote => 'Ingen notat';
  @override
  String get templateFormPickNote => 'Velg notatet';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Mal-plassholdere';
  @override
  String get templateHelpSubtitle =>
      'Dato, tittel og de øvrige verdiene å fylle ut';
  @override
  String get quickNoteSubtitle => 'Notatet Hurtiglapp-fanen åpner';
  @override
  String get listFolderSubtitle => 'De nye oppgavelistene';
  @override
  String get templateFolderSubtitle => 'Kilden til „Ny fra mal“';
  @override
  String get attachmentsFolderSubtitle => 'Bilder og lyd satt inn i et notat';
  @override
  String get templateHelpIntro =>
      'En mal er et vanlig notat med hull i. Å opprette et notat fra den '
      'kopierer teksten og fyller hullene.';
  @override
  String get templateHelpUnknown =>
      'En plassholder Niman ikke kjenner til beholdes nøyaktig som '
      'skrevet, så en stavefeil vises i notatet i stedet for å stille '
      'spise en linje.';
  @override
  String get templateHelpValuesTitle => 'Verdier';
  @override
  String get templateHelpTitleBody => 'Navnet notatet skal opprettes med.';
  @override
  String get templateHelpDateBody =>
      'I dag, og klokken nå. Begge tar et format: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Dato og klokke sammen.';
  @override
  String get templateHelpUuidBody =>
      'En ny identifikator, en annen ved hver forekomst.';
  @override
  String get templateHelpCounterBody =>
      'Et tall som teller opp per navn, beholdt over omstarter: første '
      'notat skriver 1, neste 2. Samme navn i ett notat skriver samme '
      'tall; kombinér med |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Setter pekeren her når notatet opprettes; markøren selv skrives '
      'ikke. Første markør vinner, ingen filtre, kun nye notater — og '
      'tastaturet åpnes også med autofokus av.';
  @override
  String get templateHelpDatesTitle => 'Skrive en dato';
  @override
  String get templateHelpDatesBody =>
      'Disse står for deler av datoen i et format. Alt annet er '
      'litteralt, og tekst i enkelte anførselstegn er også litteralt. '
      'Måne- og ukedagsnavn følger appens språk.';
  @override
  String get templateHelpYear => 'året: 2026, 26';
  @override
  String get templateHelpMonth => 'måneden: 03, 3, mars, mar';
  @override
  String get templateHelpDay => 'dagen: 09, 9, mandag, man';
  @override
  String get templateHelpTime => 'timer, minutter, sekunder';
  @override
  String get templateHelpWeek => 'ISO-uken og kvartalet: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtre';
  @override
  String get templateHelpFiltersBody =>
      'En verdi kan følges av filtre, påført fra venstre til høyre.';
  @override
  String get templateHelpCaseBody =>
      'Store bokstaver, små bokstaver, og den første bokstaven i hvert '
      'ord — et ord du selv har skrevet med stort forbokstav røres ikke.';
  @override
  String get templateHelpSlugBody =>
      'Lenkeformen av teksten, for å bygge en wikilenke.';
  @override
  String get templateHelpPadBody =>
      'Klipp av endene; fyll med nuller til en bredde; bruk et alternativ '
      'når verdien er tom.';
  @override
  String get templateHelpShiftBody =>
      'Flytt en dato med dager, uker, måneder eller år — neste ukes '
      'forelesning, forrige måneds fil.';
  @override
  String get templateHelpSnapBody =>
      'Sett en dato til starten eller slutten av uken, måneden eller året.';
  @override
  String get templateHelpAskTitle => 'Å spørre deg om noe';
  @override
  String get templateHelpAskBody =>
      'Et skjema vises før notatet opprettes, ett felt per spørsmål — og '
      'ett for tilbakelenken, når malen vil ha en. Den samme etiketten to '
      'gånger er ett spørsmål, og svaret fyller alle forekomster — mappen '
      'og filnavnet medregnet.';
  @override
  String get templateHelpAskFieldBody =>
      'Et felt å skrive i; teksten etter det andre kolontegnet er det den '
      'starter med.';
  @override
  String get templateHelpChoiceBody =>
      'Et valg fra en liste, separert med komma.';
  @override
  String get templateHelpWhereTitle => 'Hvor notatet havner';
  @override
  String get templateHelpWhereBody =>
      'Disse er ikke tekst: de er instruksjoner, og de bor i et niman: '
      'blokk i malens egen frontmatter. Blokken utføres og fjernes '
      'deretter, så den vises aldri i notatet. Verdien deres kan inneholde '
      'plassholdere.';
  @override
  String get templateHelpFolderBody =>
      'Mappen notatet opprettes i, opprettet hvis den ikke finnes. Uten '
      'den havner notatet der du var.';
  @override
  String get templateHelpFilenameBody =>
      'Hva notatet heter. En mal som sier dette blir ikke spurt om et '
      'navn.';
  @override
  String get templateHelpAppendBody =>
      'Legg til i notatet hvis den allerede er der, i stedet for å lage '
      'en annen. Det er dette som gjør en måned av møter til én fil.';
  @override
  String get templateHelpOpenBody =>
      'Hva som skjer når notatet finnes: editoren (standard), '
      'forhåndsvisingen, eller ingenting — notatet arkiveres og du blir '
      'der du var.';
  @override
  String get templateHelpAroundTitle => 'Hvor det kom fra';
  @override
  String get templateHelpParentBody =>
      'Et notat du velger i skjemaet, som foreslår det på skjermen; skriv '
      '[[{{parent}}]] for en lenke tilbake.';
  @override
  String get templateHelpFolderValueBody => 'Mappen notatet havnet i.';
  @override
  String get templateHelpProjectBody =>
      'Mappen til prosjektet notatet lages i; tom utenfor et prosjekt.';
  @override
  String get templateHelpClipboardBody =>
      'Hva som ligger på utklippstavlen, og editorvalget når notatet '
      'startet fra ett.';
  @override
  String get templateHelpIncludeTitle => 'Å gjenbruke en del';
  @override
  String get templateHelpIncludeBody =>
      'Limer inn en annen mal, slik at ti maler kan dele én sjekkliste. '
      'Den letes opp i malmappen først, og .md kan utelates. Dens egne '
      'spørsmål blir med i samme skjema.';
  @override
  String get templateHelpExampleTitle => 'Alt sammen';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ ingen mal “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” inkluderer seg selv';
  @override
  String includeTooDeep(String path) => '⚠ “$path” er for dypt nøstet';
  @override
  String get frontmatterTitle => 'Egenskaper';
  @override
  String get frontmatterPanelTitle => 'Egenskapspanel';
  @override
  String get frontmatterPanelSubtitle =>
      'Viser notatets egenskaper over det. Lukket til du åpner det.';

  @override
  String get frontmatterPanelInSourceTitle => 'Egenskapspanel i kildemodus';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Vis det også over kildeteksten, der frontmatter-blokken '
      'allerede er synlig.';

  @override
  String get convertHtmlOnPasteTitle => 'Konverter HTML ved innliming';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Tekst kopiert fra en nettside limes inn som Markdown. Kommandoen '
      '«Lim inn som Markdown» limer da inn ren tekst.';
  @override
  String get smartTypographyTitle => 'Smart typografi';
  @override
  String get smartTypographySubtitle =>
      'Når du skriver, blir rette anførselstegn typografiske etter '
      'notatets språk, -- en tankestrek (en), --- en lang '
      'tankestrek (em) og ... tre prikker. Aldri i kode, formler '
      'eller egenskaper.';
  @override
  String get frontmatterShowRaw => 'Rå YAML';
  @override
  String get frontmatterShowFields => 'Felter';
  @override
  String get frontmatterAddField => 'Legg til en egenskap';
  @override
  String get frontmatterNewField => 'Ny egenskap';
  @override
  String get frontmatterEditField => 'Rediger egenskap';
  @override
  String get frontmatterKeyLabel => 'Nøkkel';
  @override
  String get frontmatterValueLabel => 'Verdi';
  @override
  String get frontmatterTypeLabel => 'Type';
  @override
  String get frontmatterListHint => 'Skill elementer med komma';
  @override
  String get frontmatterRemoveField => 'Fjern egenskap';
  @override
  String get frontmatterNoFields => 'Ingen egenskaper';
  @override
  String get frontmatterKeyUnavailable =>
      'Denne egenskapen finnes allerede og kan ikke redigeres her.';
  @override
  String get frontmatterTypeText => 'tekst';
  @override
  String get frontmatterTypeNumber => 'tall';
  @override
  String get frontmatterTypeDate => 'dato';
  @override
  String get frontmatterTypeBoolean => 'boolsk';
  @override
  String get frontmatterTypeList => 'liste';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter ikke lest: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter i “$template” ble ikke lest, så mappen og filnavnet '
      'gjorde ingenting: $reason';
  @override
  String get templatePickerTitle => 'Velg en mal';
  @override
  String templatePickerEmpty(String folder) =>
      'Ingen maler ennå. Legg et notat i $folder/ og det blir en.';

  // Tree actions.
  @override
  String get actionPin => 'Fest';
  @override
  String get actionUnpin => 'Løs';
  @override
  String get pinToWidget => 'Fest til startskjermwidgeten';
  @override
  String get pinnedForWidget => 'Festet: legg nå Notat-widgeten på startsiden';
  @override
  String get pinWidgetUnavailable =>
      'Startskjermwidgets er tilgjengelige på Android';

  @override
  String get widgetOffTodo => 'Å gjøre er slått av i dette biblioteket';
  @override
  String get widgetOffStudy => 'Studer er slått av i dette biblioteket';
  @override
  String get widgetOffWidgets =>
      'Startskjermwidgets er slått av i dette biblioteket';
  @override
  String get widgetOpenFeatures => 'Åpne funksjoner';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Vis i filbehandler';
  @override
  String get openInDefaultApp => 'Åpne i standardappen';
  @override
  String get newTab => 'Ny fane';
  @override
  String get launcherRecent => 'Nylige notater';
  @override
  String get openNotesTooltip => 'Åpne notater';
  @override
  String get closeTabTooltip => 'Lukk';
  @override
  String get openInNewTab => 'Åpne i ny fane';
  @override
  String get splitRight => 'Del til høyre';
  @override
  String get splitDown => 'Del nedover';
  @override
  String get moveToOtherPane => 'Flytt til den andre ruten';
  @override
  String get openBeside => 'Åpne ved siden av';
  @override
  String get actionOpen => 'Åpne';
  @override
  String get revealInTree => 'Vis i treet';
  @override
  String get closeAllNotes => 'Lukk alle';
  @override
  String get tabCloseOthers => 'Lukk de andre';
  @override
  String get tabCloseToRight => 'Lukk til høyre';
  @override
  String get copyPathAction => 'Kopier sti';
  @override
  String get copyAsWikilinkAction => 'Kopier som wikilenke';
  @override
  String get sidePanelTooltip => 'Vis eller skjul sidepanelet';
  @override
  String get historyAllVersions => 'Alle versjoner';
  @override
  String get commandPaletteTitle => 'Kommandopalett';
  @override
  String get goToNoteTitle => 'Gå til notat';
  @override
  String get paletteGroupNote => 'Notat';
  @override
  String get paletteGroupEditor => 'Redigering';
  @override
  String get paletteGroupView => 'Visning';
  @override
  String get paletteGroupLibrary => 'Bibliotek';
  @override
  String get paletteGroupGoTo => 'Gå til';
  @override
  String get appMenuTooltip => 'Meny';
  @override
  String get appMenuHelp => 'Hjelp';
  @override
  String get macMenuWindow => 'Vindu';
  @override
  String get paletteGroupJournal => 'Dagbok';
  @override
  String get journalToday => 'Dagens innlegg';
  @override
  String get journalPrevious => 'Forrige innlegg';
  @override
  String get journalNext => 'Neste innlegg';
  @override
  String get commandNeedJournalEntry => 'Krever et åpent dagbokinnlegg';
  @override
  String journalCreateAsk(String day) =>
      'Det finnes ikke noe innlegg for $day ennå. Opprette det?';
  @override
  String journalTemplateMissing(String path) =>
      'Dagbokmalen $path kunne ikke leses: innlegget ble opprettet uten.';
  @override
  String get journalIntro =>
      'Ett notat per dag, laget fra en mal første gang du åpner dagen. Disse '
      'innstillingene følger biblioteket.';
  @override
  String get journalFolderTitle => 'Dagbokmappe';
  @override
  String get journalFolderSubtitle => 'Hvor innleggene legges';
  @override
  String get journalEntryNameTitle => 'Innleggets navn';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM eller M, DD eller D for datoen; / lager en mappe; tekst i '
      "'anførselstegn' blir som den er";
  @override
  String journalEntryNamePreview(String path) => 'Dagens innlegg: $path';
  @override
  String get journalEntryNameInvalid =>
      'Krever YYYY, en måned (MM eller M) og en dag (DD eller D), og '
      'ingenting et filnavn ikke kan inneholde';
  @override
  String get journalTemplateTitle => 'Mal';
  @override
  String get journalTemplateSubtitle => 'Hva et nytt innlegg begynner med';
  @override
  String get journalTemplateNone => 'Ingen: en overskrift med datoen';
  @override
  String get journalDayStartTitle => 'En ny dag begynner kl.';
  @override
  String get journalDayStartSubtitle =>
      'Sent oppe? Kl. 04:00 hører natten fortsatt til dagen før';
  @override
  String get journalRecent => 'Nylige';
  @override
  String journalStreak(int days) => 'Rekke i dager: $days';
  @override
  String get journalOnThisDay => 'På denne dagen';
  @override
  String get journalWeeklyReview => 'Ukesoversikt';
  @override
  String get journalTasksDone => 'Fullførte oppgaver';
  @override
  String get journalWeekEmpty => 'Ingenting denne uken';
  @override
  String get journalNoEntry => 'Ingen innlegg for denne dagen';
  @override
  String get journalOpenEntry => 'Åpne';
  @override
  String get journalNewEntry => 'Nytt dagbokinnlegg';
  @override
  String get journalShowCalendar => 'Vis kalenderen';
  @override
  String get journalFabToday => 'Dagens dagbokinnlegg';
  @override
  String get journalEvents => 'Hendelser';
  @override
  String get journalDayEntry => 'Dagens innlegg';
  @override
  String get journalDayTasks => 'Dagens oppgaver';
  @override
  String journalWeek(int week) => 'Uke $week';
  @override
  String journalDueOn(String day) => 'Forfaller $day';
  @override
  String get commandsTitle => 'Kommandoer';
  @override
  String get commandsIntro =>
      'Kommandopaletten tilbyr bare kommandoene som kan kjøres der du er. Her '
      'er alle, og når hver av dem vises.';
  @override
  String get commandsKeysNote =>
      'Her endres ingenting. Tastene er de som er satt i '
      '«Tastaturforkortelser», og de følger hver endring der.';
  @override
  String get commandsOpenShortcuts => 'Endre taster i «Tastaturforkortelser»';
  @override
  String get commandsChangeKeyTooltip => 'Endre i «Tastaturforkortelser»';
  @override
  String get commandsSubtitle => 'Hva kommandopaletten kan kjøre, og når';
  @override
  String get keyboardShortcutsSubtitle => 'Endre tastene for hver kommando';
  @override
  String get commandNeedNone => 'Alltid tilgjengelig';
  @override
  String get commandNeedOpenNote => 'Krever et åpent notat';
  @override
  String get commandNeedTextNote => 'Krever et åpent tekstnotat';
  @override
  String get commandNeedProseNote => 'Krever et prosanotat';
  @override
  String get commandNeedWideWindow => 'Bare i bredt vindu';
  @override
  String get commandNeedDesktop => 'Bare på datamaskin';
  @override
  String get commandNeedNotInZen => 'Ikke i Zen-modus';
  @override
  String get commandNeedZenRoom => 'Datamaskin, med et notat åpent i en fane';
  @override
  String get commandNeedPreview => 'Med forhåndsvisning på, på et tekstnotat';
  @override
  String get commandNeedTwoEditors =>
      'Med begge redigeringsprogrammene slått på';
  @override
  String get searchBoxLabel => 'Søk eller kjør';
  @override
  String get searchCloseTooltip => 'Lukk søket';
  @override
  String get paletteAll => 'Alle';
  @override
  String get paletteShowAllBeside => 'Vis alle resultater ved siden av';
  @override
  String get paletteShowAll => 'Vis alle resultater';
  @override
  String paletteNewNote(String text) => 'Nytt notat «$text»';
  @override
  String get paletteFilterFooter => 'tab for å filtrere';
  @override
  String get paletteHint => 'Søk i notater, oppgaver og kommandoer';
  @override
  String get paletteNoResults => 'Ingen treff';
  @override
  String get paletteCommands => 'Kommandoer';
  @override
  String get paletteNotes => 'Notater';
  @override
  String get paletteFooter =>
      '↑↓ for å flytte · ↵ for å bruke · esc for å lukke';
  @override
  String get paletteFooterTouch =>
      'Trykk for å bruke · nålen holder den øverst';
  @override
  String get palettePinned => 'Festet';
  @override
  String get palettePin => 'Fest';
  @override
  String get paletteUnpin => 'Løsne';
  @override
  String get palettePinFooter => 'alt+P for å feste';
  @override
  String get spellCheckScanning => 'Kontrollerer notatet…';
  @override
  String get spellCheckAgain => 'Kontroller igjen';
  @override
  String spellCheckCapped(int count) =>
      'De første $count vises: rett noen, og kontroller igjen for resten';
  @override
  String get dropHint =>
      'Slipp Markdown-filer for å åpne dem, eller en mappe for å importere den';
  @override
  String get dropNothing => 'Skrivebordet leverte ingen filer for det slippet.';
  @override
  String get importFolderAction => 'Importer';
  @override
  String get notionImportTitle => 'Importer Notion-eksport';
  @override
  String get notionImportFailed => 'Notion-eksporten kunne ikke importeres';
  @override
  String get icsImportTitle => 'Importer hendelser fra en .ics-fil';
  @override
  String get icsExportTitle => 'Eksporter hendelser som en .ics-fil';
  @override
  String icsImported(int count) => 'Importerte hendelser: $count';
  @override
  String icsDuplicates(int count) => 'Allerede i kalenderen: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Gjentatte hendelser skrevet dag for dag: $events, som $lines hendelser';
  @override
  String icsUnsupported(int count) =>
      'Gjentatte hendelser bare på første dag: $count';
  @override
  String icsSkipped(int count) => 'Utelatt: $count';
  @override
  String get icsImportFailed => 'Filen kunne ikke importeres';
  @override
  String icsExported(int count) => 'Eksporterte hendelser: $count';
  @override
  String get icsExportAll => 'Alle hendelser';
  @override
  String get icsExportRange => 'Velg en periode…';
  @override
  String get icsExportQuestion => 'Hvilke hendelser vil du eksportere?';
  @override
  String dropRejected(String names) =>
      'Her åpnes bare Markdown-filer, EPUB-bøker og mapper: $names';
  @override
  String importFolderTitle(String name) => 'Importere «$name»?';
  @override
  String importFolderBody(int count) =>
      'Markdown-filene ($count) kopieres til en ny mappe i biblioteket. '
      'Mappen du slapp, forblir som den er.';
  @override
  String importFolderDone(String folder) => 'Importert til $folder';
  @override
  String importFolderEmpty(String name) => 'Ingen Markdown-filer i $name';
  @override
  String get importFolderSettingsTitle => 'Importer en mappe';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Markdown-filene ($notes) kopieres, og nettsidene ($pages) konverteres '
      'til notater, i en ny mappe i biblioteket. Den opprinnelige mappen '
      'forblir som den er.';
  @override
  String get importFolderTooLarge =>
      'Denne mappen er for stor til å importeres';
  @override
  String get importFolderFailed => 'Mappen kunne ikke importeres';
  @override
  String get importFolderReading => 'Leser mappen…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importert til $folder (utelatte filer: $count)';
  @override
  String get epubConvertCommand => 'Konverter EPUB til Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Konverter en EPUB til Markdown';
  @override
  String get epubConvertReading => 'Leser boken…';
  @override
  String get convertPerChapter => 'Ett notat per kapittel';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notater: $notes · mapper: $folders';
  @override
  String get convertOneNote => 'Ett notat';
  @override
  String get convertOneNoteDetail => 'Hele boken i ett notat';
  @override
  String get convertInto => 'Til';
  @override
  String get convertTargetNote => 'Markdown-notat';
  @override
  String get convertStart => 'Konverter';
  @override
  String convertProgress(int done, int total) => 'Skriver $done av $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Konvertert til $made (notater: $notes, bilder: $pictures)';
  @override
  String get epubConvertProtected =>
      'Denne boken er beskyttet (DRM): teksten kan ikke konverteres';
  @override
  String epubConvertNotABook(String name) => '«$name» er ikke en lesbar EPUB';
  @override
  String get epubConvertTooLarge => 'Denne boken er for stor til å konverteres';
  @override
  String get addBookToLibrary => 'Legg til i biblioteket';
  @override
  String addBookFailed(String name) =>
      'Kunne ikke legge $name til i biblioteket';
  @override
  String get convertChapterName => 'Kapittel {n}';
  @override
  String get convertOpening => 'Innledende sider';
  @override
  String get convertContents => 'Innhold';
  @override
  String get epubConvertPickTitle => 'Velg en EPUB å konvertere';
  @override
  String get htmlConvertCommand => 'Konverter HTML til Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Konverter en HTML-fil til Markdown';
  @override
  String get htmlConvertPickTitle => 'Velg en HTML-fil å konvertere';
  @override
  String get htmlConvertReading => 'Leser siden…';
  @override
  String htmlConvertMany(int count) => 'HTML-filer: $count';
  @override
  String htmlConvertUnreadable(String name) => '«$name» kunne ikke leses';
  @override
  String get htmlConvertTooLarge => 'Denne siden er for stor til å konverteres';
  @override
  String get htmlConvertCharset => 'Tekstkodingen på denne siden støttes ikke';
  @override
  String get htmlDropTitle => 'Hva skal gjøres med den slippede HTML-filen?';
  @override
  String get htmlDropConvertDetail => 'Lag et notat av siden, med bildene';
  @override
  String get htmlDropAttach => 'Legg ved';
  @override
  String get htmlDropAttachDetail =>
      'Behold filen sammen med det åpne notatet, som den er';
  @override
  String get htmlDropBoth => 'Legg ved og konverter';
  @override
  String get htmlDropBothDetail =>
      'Behold filen sammen med det åpne notatet, og lag et notat av siden';
  @override
  String get htmlDropNeedsNote =>
      'For å legge ved må et notat være åpent i biblioteket';
  @override
  String get openFileTitle => 'Åpne fil';
  @override
  String get outsideFileNote =>
      'Utenfor biblioteker: lagres der den ligger, ikke indeksert, ingen '
      'historikk, lenker følges ikke';
  @override
  String get typewriterOn => 'Slå på skrivemaskinmodus';
  @override
  String get typewriterOff => 'Slå av skrivemaskinmodus';
  @override
  String get typewriterTitle => 'Skrivemaskinmodus';
  @override
  String get formatNoteTitle => 'Rydd opp i Markdown';
  @override
  String get formatNoteDone => 'Notatet ble ryddet.';
  @override
  String get exportTitle => 'Eksporter';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Utenfor appen';
  @override
  String get exportDestinationOutsideDetail =>
      'Lagres der du velger, med systemets dialog';
  @override
  String get exportDestinationLibrary => 'Inn i biblioteket';
  @override
  String get exportDestinationLibraryDetail =>
      'Skrives til en mappe i dette biblioteket';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Eksporter «$name» som $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Eksport';
  @override
  String get pdfPaperTitle => 'PDF-papir';
  @override
  String get pdfPaperSubtitle =>
      'Arket en eksportert PDF skrives ut på, for alle biblioteker';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Eksportert til $place';
  @override
  String exportFailed(Object error) => 'Eksporten mislyktes: $error';
  @override
  String get exportSelectionName => 'Utvalg';
  @override
  String get exportLibraryTitle => 'Eksporter bibliotek…';
  @override
  String get exportNoteTitle => 'Eksporter notat…';
  @override
  String get exportNoteOpenOne => 'Åpne et notat for å eksportere det';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Bok uten metadata';
  @override
  String get exportEpubNoIndex =>
      'Denne mappen har ingen index.md i roten. Boken får mappens navn '
      'og ingen forfatter, forside eller serie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md har ingen frontmatter. Boken får mappens navn og ingen '
      'forfatter, forside eller serie.';
  @override
  String get exportAnyway => 'Eksporter likevel';
  @override
  String get exportPdfPicture =>
      'PDF-en er et bilde av sidene; installer en nettleser for valgbar tekst.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF-motoren feilet ($reason): notatet ble tegnet som et bilde.';

  @override
  String get exportPdfNoEngineTitle => 'PDF som bilde';

  @override
  String get exportPdfNoEngine =>
      'Fant ingen nettleser på denne maskinen. Notatet tegnes som '
      'et bilde av sidene: teksten kan ikke velges eller søkes i, '
      'og et langt notat tar lengre tid.';
  @override
  String get lintFixAll => 'Rett alt';
  @override
  String get lintTooLong =>
      'Dette notatet er for langt til å kontrolleres her.';
  @override
  String get formatNoteAlreadyTidy => 'Notatet var allerede ryddig.';
  @override
  String get lintRulesTitle => 'Markdown-regler';
  @override
  String get lintRulesSubtitle =>
      'Hva ryddingen ordner: tomme linjer i lister, avkrysningsbokser, '
      'mellomrom etter markøren og kodeblokker.';
  @override
  String get lintRulesReset => 'Tilbakestill til standard';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Alle $all' : '$on av $all';
  @override
  String get lintRuleTightLists => 'Tette lister';
  @override
  String get lintRuleTaskMarker => 'Avkrysningsbokser';
  @override
  String get lintRuleListSpacing => 'Listeavstand';
  @override
  String get lintRuleClosingFence => 'Lukking av kodeblokk';
  @override
  String get lintRuleFenceLanguage => 'Språk i kodeblokk';
  @override
  String get lintRuleJoinWrappedItems => 'Slå sammen ombrutte listepunkter';
  @override
  String get lintRuleJoinParagraphLines => 'Slå sammen ombrutte avsnitt';
  @override
  String get lintRuleSplitParagraphLines => 'Del linjer opp i avsnitt';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Gjør tvungne linjeskift om til avsnitt';
  @override
  String get tidyOnCloseTitle => 'Rydd opp i Markdown ved lukking';
  @override
  String get tidyOnCloseSubtitle =>
      'Når du lukker et notat du har redigert, blir Markdown-en ryddet opp '
      'som med kommandoen «Rydd opp i Markdown». Notater over 4 MB blir '
      'stående som de er.';
  @override
  String get typewriterSubtitle =>
      'Hold linjen du skriver på midt i redigeringsfeltet';
  @override
  String get zenMode => 'Zen-modus';
  @override
  String get zoomIn => 'Zoom inn';
  @override
  String get zoomOut => 'Zoom ut';
  @override
  String get zoomReset => 'Tilbakestill zoom';
  @override
  String get zenModeEnter => 'Gå til zen-modus';
  @override
  String get zenModeLeave => 'Gå ut av zen-modus';
  @override
  String get keySpace => 'Mellomrom';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Tilbake';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Opp';
  @override
  String get keyArrowDown => 'Ned';
  @override
  String get keyArrowLeft => 'Venstre';
  @override
  String get keyArrowRight => 'Høyre';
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
  String get shortcutNone => 'Ingen snarvei';
  @override
  String get shortcutRestoreDefaults => 'Gjenopprett standard';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Sette alle snarveier tilbake slik Niman leverer dem?';
  @override
  String get shortcutRevert => 'Tilbake til standard';
  @override
  String get shortcutClear => 'Fjern snarveien';
  @override
  String get shortcutCapturePrompt =>
      'Trykk tastene. Esc og Tab tas også opp: Avbryt er veien ut.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Legg til Ctrl, Alt eller Meta: en tast alene er for å skrive.';
  @override
  String get shortcutMove => 'Flytt den';
  @override
  String get shortcutUseAnyway => 'Bruk likevel';
  @override
  String get shortcutUndo => 'Angre';
  @override
  String get shortcutRedo => 'Gjør om';
  @override
  String shortcutCaptureTitle(String command) => 'Taster for $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys tilhører allerede $other. Flytte den hit? $other får ingen '
      'snarvei.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys er også $what i tekstfelt og redigeringen. Der tar kommandoen '
      'din den.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys er også $what i tekstfelt og redigeringen. Der tar denne '
      'markørtasten den.';
  @override
  String get openFileMissing => 'Filen til dette notatet finnes ikke på disken';
  @override
  String get openFileFailed => 'Notatet kunne ikke åpnes utenfor Niman';
  @override
  String get attachmentUnreadable => 'Denne filen kunne ikke vises.';
  @override
  String get attachmentMissing => 'Denne filen finnes ikke på disken.';
  @override
  String get attachmentOpenFailed => 'Filen kunne ikke åpnes utenfor Niman.';
  @override
  String get pictureEditAction => 'Roter og beskjær';
  @override
  String get pictureRotateLeft => 'Roter til venstre';
  @override
  String get pictureRotateRight => 'Roter til høyre';
  @override
  String get pictureSaveCopy => 'Lagre som kopi';
  @override
  String get pictureReplace => 'Erstatt originalen';
  @override
  String pictureSaved(String name) => 'Lagret som $name';
  @override
  String get pictureReplaced =>
      'Erstattet. Det gamle bildet ligger i papirkurven.';
  @override
  String get pictureEditFailed => 'Bildet kunne ikke lagres.';
  @override
  String get copyPlaceLink => 'Kopier lenke til dette stedet';
  @override
  String get placeLinkCopied => 'Lenke kopiert';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Mappe for merknader';
  @override
  String get annotationsFolderSubtitle =>
      'Notater som kommenterer en PDF eller en bok';
  @override
  String get captureFolderTitle => 'Mappe for nettutklipp';
  @override
  String get captureFolderSubtitle =>
      'Nettsider og sitater lagret som nye notater';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Eksportmappe';
  @override
  String get exportOpensInSubtitle =>
      'Hvor lagringsdialogen for en eksport åpnes';
  @override
  String get exportOpensInSystem => 'Der systemet åpner den';
  @override
  String get exportOpensInLibrary => 'Mappen til dette biblioteket';
  @override
  String get annotationNoteSuffix => 'Merknad';
  @override
  String get annotateAction => 'Legg til merknad';
  @override
  String get annotationCommentHint => 'Din kommentar';
  @override
  String get annotationSaved => 'Merknad lagret';
  @override
  String get annotationOpenNote => 'Åpne notat';
  @override
  String get annotationFailed => 'Merknaden kunne ikke lagres';

  @override
  String get bookmarks => 'Bokmerker';

  @override
  String get bookmark => 'Bokmerke';

  @override
  String get bookmarkAdd => 'Sett et bokmerke her';

  @override
  String get bookmarkRemove => 'Fjern bokmerket';

  @override
  String get bookmarkRemoved => 'Bokmerket er fjernet';

  @override
  String get bookmarkFailed => 'Bokmerket kunne ikke lagres';

  @override
  String get bookmarkNeedsLibrary =>
      'Legg til i biblioteket for å ta vare på bokmerker.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Les i inkognitomodus';

  @override
  String get incognitoStop => 'Slå av inkognitomodus';

  @override
  String get incognitoOn => 'Inkognito: lesestedet lagres ikke';

  @override
  String get incognitoTurnOff => 'Slå av';

  @override
  String get incognitoAsk =>
      'Vil du gå tilbake til det lagrede stedet eller fortsette herfra? Hvis '
      'du fortsetter, blir dette det lagrede stedet.';

  @override
  String get incognitoGoBack => 'Gå tilbake til det lagrede stedet';

  @override
  String get incognitoGoOn => 'Fortsett herfra';

  @override
  String get bookmarksFilter => 'Filtrer bokmerker';

  @override
  String get bookmarksEmpty =>
      'Ingen bokmerker ennå. Bokmerkeknappen tar vare på stedet du leser.';

  @override
  String get bookmarkRename => 'Gi bokmerket nytt navn';

  @override
  String get movedToTrash => 'Flyttet til papirkorg';
  @override
  String get movedMessage => 'Flyttet';
  @override
  String treeMarkedCount(int count) => 'Valgt: $count';
  @override
  String get holidaysTitle => 'Høytider';
  @override
  String get holidaysShownTitle => 'Høytidspynt';
  @override
  String get holidaysShownSubtitle =>
      'En tegning på Hjem på høytidsdager, aldri i notatene';
  @override
  String get holidaysMotionTitle => 'Animasjon';
  @override
  String get holidaysMotionSubtitle => 'Én gang om dagen, under tre sekunder';
  @override
  String get holidaysDaysTitle => 'Dager';
  @override
  String get holidaysDaysSubtitle =>
      'Til å begynne med de som hører til språket ditt, velg én og én';
  @override
  String holidaysDaysValue(int on, int all) => '$on av $all';
  @override
  String get holidaysForEveryone => 'For alle';
  @override
  String get holidaysForLanguage => 'For språket ditt';
  @override
  String get holidaysOthers => 'Andre';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nyttår',
    Holiday.valentine => 'Valentinsdagen',
    Holiday.easter => 'Påske',
    Holiday.bookDay => 'Verdens bokdag',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Jul',
    Holiday.epiphany => 'Helligtrekongersdag',
    Holiday.lunarNewYear => 'Månenyttår',
    Holiday.carnival => 'Karneval',
    Holiday.firstMarch => 'Første mars (Mărțișor)',
    Holiday.midsummer => 'Sankthans',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Sankt Nikolas',
  };
  @override
  String get treeBoxesTitle => 'Avkrysningsbokser alltid synlige';
  @override
  String get treeBoxesSubtitle =>
      'En avkrysningsboks i enden av hver rad i fillisten markerer den med et '
      'klikk; å åpne et notat beholder markeringene. Bare på datamaskin.';
  @override
  String get selectRowAction => 'Velg';
  @override
  String get selectAllInFolderAction => 'Velg alle filer i mappen';
  @override
  String get deselectInFolderAction => 'Fjern valget av filene i mappen';
  @override
  String get selectionCloseTooltip => 'Fjern alle valg';
  @override
  String get deletedMessage => 'Slettet';
  @override
  String deleteForeverConfirm(String name) => '$name slettes permanent';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Slett også notatet om det'
      : 'Slett også de $count notatene om det';

  @override
  String get deleteFileOnly => 'Slett bare filen';
  @override
  String get chooseDestination => 'Velg mål';
  @override
  String get libraryRoot => 'Bibliotekets rot';
  @override
  String moveTitle(String name) => 'Flytt $name';
  @override
  String headingLevelLabel(int level) => 'Overskrift $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Ingen hurtignotat ennå. Velg et eksisterende notat, eller opprett '
      'et nytt — hurtignotatet åpnes her.';
  @override
  String get quickNoteChooseAction => 'Velg et notat…';
  @override
  String get quickNoteCreateAction => 'Opprett et nytt notat…';
  @override
  String get quickNoteNewTitle => 'Nytt hurtignotat';
  @override
  String get quickNotePickerTitle => 'Velg hurtignotat';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Ny mappe';
  @override
  String get folderPickerEmpty => 'Ingen mapper ennå';
  @override
  String get folderPickerFilter => 'Filtrer mapper';
  @override
  String get listFolderTitle => 'Listemappe';
  @override
  String get attachmentsFolderTitle => 'Vedleggsmappe';

  // Trash (M1).
  @override
  String get trashEmpty => 'Papirkorgen er tom';
  @override
  String get trashFilterHint => 'Filtrer etter navn';
  @override
  String get trashNoMatches => 'Ingen treff';
  @override
  String get trashEmptyAction => 'Tøm papirkorgen';
  @override
  String get trashEmptyConfirm =>
      'Dette sletter alt i papirkorgen permanent, inkludert elementer '
      'Niman ikke la dit.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name slettes permanent (ingen gjenoppretting)';
  @override
  String get trashDeletePermanently => 'Slett permanent';
  @override
  String get trashActionFailed =>
      'Notatet kunne ikke gjenopprettes eller slettes';
  @override
  String get trashEmptyFailed => 'Papirkorgen kunne ikke tømmes';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Åpne en mappe med Markdown-notater som bibliotek';
  @override
  String get openLibraryExisting => 'Åpne eksisterende';
  @override
  String get openLibraryCreate => 'Opprett ny';
  @override
  String get openLibraryCreateTitle => 'Opprett nytt bibliotek';
  @override
  String get openLibraryFolderName => 'Mappenavn';
  @override
  String get openLibraryChooseFolder => 'Velg biblioteksmappen';
  @override
  String get openLibraryNoneInDocuments =>
      'Ikke noe bibliotek her ennå: opprett et.';
  @override
  String get openLibraryChooseParent =>
      'Velg mappen biblioteket skal opprettes i';
  @override
  String get openLibraryUnsupported =>
      'Den mappen støttes ikke. Velg en mappe på enhetens lagring.';
  @override
  String get indexingTitle => 'Indekserer…';
  @override
  String get indexingPartial =>
      'Indekseringen pågår fortsatt: resultatene kan være ufullstendige.';
  @override
  String indexingCount(int done, int total) => '$done av $total notater';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Bibliotekene dine';
  @override
  String get libraryUnreachable => 'Unåelig';
  @override
  String get libraryOpenedToday => 'Åpnet i dag';
  @override
  String get libraryOpenedYesterday => 'Åpnet i går';
  @override
  String libraryOpenedDaysAgo(int days) => 'Åpnet for $days dager siden';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Åpnet ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Åpent nå';
  @override
  String get switchLibraryTitle => 'Bytt bibliotek';
  @override
  String get libraryForget => 'Glem';
  @override
  String libraryForgetTitle(String name) => 'Glemme “$name”?';
  @override
  String get libraryForgetExplained =>
      'Den forsvinner fra denne listen. Mappen, notatene og '
      'bibliotekinnstillingene i den røres ikke, og å åpne den igjen tar '
      'den tilbake.';

  @override
  String get libraryForgetOpenExplained =>
      'Dette biblioteket er åpent nå: det lukkes først og forsvinner så fra '
      'listen. Mappen, notatene og bibliotekinnstillingene i det blir ikke '
      'rørt, og å åpne det igjen henter det tilbake.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Gi filtilgang';
  @override
  String get storageAccessNeeded =>
      'Niman kan ikke lese notatene dine uten “Tilgang til alle filer”. '
      'Gi den for å åpne et bibliotek.';
  @override
  String get storageAccessExplained =>
      'Niman leser notatene dine som vanlige filer, så Android må gi den '
      'tilgang til alle filer. Intet lastes opp, og kun den '
      'biblioteksmappen du velger leses.';
  @override
  String folderAccessDenied(Object error) =>
      'Systemet ga ikke tilgang til mappen: $error';
  @override
  String folderPickFailed(Object error) => 'Kunne ikke velge en mappe: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliotekssti';
  @override
  String get reindexTitle => 'Indeksér om nå';
  @override
  String get reindexDone => 'Omindexering fullført';
  @override
  String get reindexFailed => 'Biblioteket kunne ikke leses på nytt';
  @override
  String get closeLibraryTitle => 'Lukk biblioteket';
  @override
  String get exportLogTitle => 'Eksporter feilsøksingslogg';
  @override
  String get exportLogSubtitle =>
      'Lagre de registrerte hendelsene til en fil du velger';
  @override
  String get exportLogEmpty => 'Feilsøkingsloggbufferen er tom';
  @override
  String get quickNoteUnset => 'Ikke satt ennå';
  @override
  String exportLogDone(Object target) =>
      'Feilsøksingsloggen eksportert til $target';
  @override
  String exportLogFailed(Object error) => 'Eksport mislyktes: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Ingen eksakt helt-ord-treff på “$term” ble funnet';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Erstattet $occurrences forekomster av “$term” i $notes notater';
  @override
  String replaceSkipped(int skipped) => ' ($skipped åpne notater hoppet over)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Ingen eksakt helt-ord-treff på “$term” '
      '${only == null ? 'ble funnet' : 'funnet i $only'}';
  @override
  String get replaceScopeWholeLibrary => 'hele biblioteket';
  @override
  String replaceScopeNote(String note) => 'i $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'i 1 notat' : 'i $count notater';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 notat kunne ikke skrives)'
      : ' ($count notater kunne ikke skrives)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versjon';
  @override
  String get changelogTitle => 'Endringslogg';
  @override
  String get changelogEmpty => 'Ingen endringsloggposter tilgjengelig';
  @override
  String get changelogProjectsNotice =>
      'Prosjekter er under kraftig utvikling: måten de fungerer på, kan '
      'fortsatt endre seg i kommende oppdateringer.';

  @override
  String changelogWhatsNew(String version) => 'Nyhet i versjon $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historikk';
  @override
  String get noteMenuTooltip => 'Notathandlinger';
  @override
  String get historyCurrentVersion => 'Gjeldende versjon';
  @override
  String get historyCurrentSubtitle => 'Notatet slik det er nå';
  @override
  String get historyToday => 'I dag';
  @override
  String get historyYesterday => 'I går';
  @override
  String get historyReasonSession => 'før redigering';
  @override
  String get historyReasonInterval => 'under redigering';
  @override
  String get historyReasonRestore => 'før gjenoppretting';
  @override
  String get historyReasonSync => 'før synk';
  @override
  String get historyReasonReplace => 'før erstatning';
  @override
  String get historyReasonExternal => 'endret utenfor Niman';
  @override
  String get historyReasonUnknown => 'gjenfunnet';
  @override
  String get historySyncBase => 'synkbase';
  @override
  String get historyEmpty =>
      'Ingen versjoner ennå. Niman tar vare på én når du begynner å redigere '
      'notatet, og deretter høyst én med noen minutters mellomrom mens du '
      'skriver.';
  @override
  String historyKept(int kept, int limit) =>
      '$kept av $limit versjoner beholdt';
  @override
  String get historyBaseKept => 'Synkbasen beholdes utover grensen.';
  @override
  String get historyOff =>
      'Historikk er slått av for dette biblioteket '
      '(Innstillinger, Papirkorg og historikk).';
  @override
  String get historyKeepAction => 'Behold denne versjonen…';
  @override
  String get historyKeepTitle => 'Behold versjonen som';
  @override
  String historyKeptDone(String name) => 'Beholdt som "$name"';
  @override
  String get historyReasonKept => 'beholdt manuelt';
  @override
  String get historyKeptRelease => 'Ikke behold lenger';
  @override
  String get historyCompareTooltip => 'Sammenlign to versjoner';
  @override
  String get historyCompareAction => 'Sammenlign';
  @override
  String get historyComparePick => 'Velg to versjoner å sammenligne';
  @override
  String get historyCompareVersionsSubtitle =>
      'Hva som er endret fra den eldre til den nyere versjonen';
  @override
  String get historyLoadFailed => 'Kunne ikke lese historikken';
  @override
  String get historyCompareSubtitle => 'Sammenlignet med gjeldende versjon';
  @override
  String get historyTabChanges => 'Endringer';
  @override
  String get historyTabVersion => 'Versjon';
  @override
  String get historyNoChanges => 'Samme tekst som gjeldende versjon.';
  @override
  String get historyRestoreAction => 'Gjenopprett denne versjonen';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Gjenopprette versjonen fra $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Gjeldende tekst lagres først i historikken, så du kan alltid gå '
      'tilbake.';
  @override
  String get historyRestoreConfirm => 'Gjenopprett';
  @override
  String historyRestored(String when) => 'Gjenopprettet versjonen fra $when';
  @override
  String get historyRestoreFailed => 'Kunne ikke gjenopprette versjonen';
  @override
  String get actionUndo => 'Angre';
  @override
  String diffLineRange(int start, int end) => 'Linjer $start–$end';
  @override
  String diffLineSingle(int line) => 'Linje $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 uendret linje' : '$count uendrede linjer';
  @override
  String get historyTakeHunk => 'Gjenopprett her';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Gjenopprett 1 endring' : 'Gjenopprett $count endringer';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'De valgte endringene går tilbake til teksten i denne versjonen. Notatet '
      'slik det er nå beholdes først som en versjon, så du kan angre.';
  @override
  String get historyNoteChangedReloaded =>
      'Notatet ble endret mens du var her — sammenligningen er oppdatert.';
  @override
  String get historyVersionsTitle => 'Versjoner som beholdes';
  @override
  String get historyVersionsSubtitle => 'For hvert notat';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Ingen' : '$count';
  @override
  String get historyIntervalTitle => 'Ny versjon høyst hver';
  @override
  String get historyIntervalSubtitle =>
      'Mens du skriver; når du begynner å redigere et notat, lagres alltid én';
  @override
  String get historyIntervalOff => 'Ingen versjoner tas vare på';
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
      'Språket som snakkes i opptakene dine. Å oppgi det er mer nøyaktig enn '
      'å la det gjenkjennes.';
  @override
  String transcriptionLanguageApp(String language) => 'Som appen ($language)';
  @override
  String get transcriptionLanguageDetect => 'Gjenkjenn automatisk';
  @override
  String get transcriptionModelsTitle => 'Transkriberingsmodeller';
  @override
  String transcriptionModelsUsed(String size) => '$size brukt';
  @override
  String get transcriptionModelsInstalled => 'Lastet ned';
  @override
  String get transcriptionModelsDownloading => 'Lastes ned';
  @override
  String get transcriptionModelsAvailable => 'Tilgjengelige';
  @override
  String get transcriptionModelsFooter =>
      'Modellene ligger i appens lagring på denne enheten. De kopieres ikke '
      'til biblioteket og synkroniseres ikke.';
  @override
  String get transcriptionModelDefault => 'Standard';
  @override
  String get transcriptionModelSlow => 'Treg';
  @override
  String get transcriptionModelHintTiny => 'Raskest, minst nøyaktig';
  @override
  String get transcriptionModelHintBase =>
      'God balanse mellom fart og nøyaktighet';
  @override
  String get transcriptionModelHintSmall => 'Mer nøyaktig, omtrent 3× tregere';
  @override
  String get transcriptionModelHintMedium => 'Svært nøyaktig, treg på telefon';
  @override
  String get transcriptionModelHintLarge => 'Mest nøyaktig, trenger mye minne';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Slette modellen $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Dette frigjør $size. Du kan laste ned modellen igjen senere.';
  @override
  String get downloadFailed =>
      'Nedlastingen mislyktes. Sjekk tilkoblingen og prøv igjen.';
  @override
  String get actionRetry => 'Prøv igjen';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Tilkoblingen ble brutt, prøver igjen…';
  @override
  String downloadPaused(String progress) => 'Satt på pause ved $progress';
  @override
  String get actionResume => 'Fortsett';
  @override
  String get audioTranscribe => 'Transkriber';
  @override
  String get audioTrim => 'Beskjær';
  @override
  String get audioTrimWavOnly => 'Bare WAV-klipp kan beskjæres';
  @override
  String get audioTrimFailed => 'Klippet kunne ikke beskjæres.';
  @override
  String get audioTrimReplaced =>
      'Erstattet. Det gamle klippet ligger i papirkurven.';
  @override
  String get audioTranscriptNote => 'Lagre transkripsjonen som et notat';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name finnes allerede. Vil du erstatte det?';
  @override
  String get audioTranscriptNoteFailed => 'Notatet kunne ikke lagres.';
  @override
  String get audioTranscribeUnsupported => 'Bare WAV-opptak på denne enheten';
  @override
  String get transcriptionQueued => 'I kø';
  @override
  String get transcriptionPreparing => 'Klargjør lyden…';
  @override
  String transcriptionRunning(int percent) => 'Transkriberer… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Laster ned $model · $percent %';
  @override
  String get transcriptionSaved =>
      'Transkripsjonen ble lagt til i beskrivelsen';
  @override
  String get transcriptionNoSpeech =>
      'Ingen tale ble gjenkjent i dette opptaket';
  @override
  String get transcriptionFailed => 'Transkriberingen mislyktes';
  @override
  String get transcriptionPickModelTitle => 'Velg en modell';
  @override
  String get transcriptionPickModelBody =>
      'Transkriberingen skjer på denne enheten, og opptaket lastes aldri opp. '
      'Modellen lastes ned én gang.';
  @override
  String get transcriptionPickModelAction => 'Last ned og transkriber';
  @override
  String get transcriptionModelRecommended => 'Anbefalt';
  @override
  String get transcriptionExistingTitle =>
      'Opptaket har allerede en beskrivelse';
  @override
  String get transcriptionExistingBody =>
      'Erstatte den med transkripsjonen, eller legge transkripsjonen til '
      'under?';
  @override
  String get transcriptionAppend => 'Legg til under';
  @override
  String get transcriptionReplace => 'Erstatt';
  @override
  String get settingsSectionSync => 'Synkronisering';
  @override
  String get syncNotConfigured => 'Ikke satt opp for dette biblioteket';
  @override
  String get syncNeverSynced => 'Aldri synkronisert';
  @override
  String syncLastSynced(String when) => 'Synkronisert $when';
  @override
  String get syncRunning => 'Synkroniserer…';
  @override
  String syncScreenSubtitle(String library) => 'Bibliotek $library';
  @override
  String get syncUrlLabel => 'Mappeadresse';
  @override
  String get syncUrlRequired => 'Skriv inn serveradressen';
  @override
  String get syncUrlHint =>
      'Mappen må finnes. Kopier adressen slik serveren viser den.';
  @override
  String get syncBackendWebdav => 'WebDAV-server';
  @override
  String get syncBackendFolder => 'Lokal mappe';
  @override
  String get syncFolderLabel => 'Mappe';
  @override
  String get syncFolderChoose => 'Velg en mappe…';
  @override
  String get syncFolderHint =>
      'En mappe på denne enheten som et annet verktøy holder synkronisert — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Biblioteket synkroniseres '
      'med den som med en server.';
  @override
  String get syncFolderRequired => 'Velg en mappe først';
  @override
  String get syncHttpWarning =>
      'Ukryptert tilkobling: greit over VPN eller på det lokale '
      'nettverket.';
  @override
  String get syncUserLabel => 'Bruker';
  @override
  String get syncUserHint =>
      'La stå tomt hvis serveren ikke ber om '
      'påloggingsinformasjon.';
  @override
  String get syncPasswordLabel => 'Passord';
  @override
  String get syncPasswordHint =>
      'Lagres i nøkkelringen på denne enheten, aldri i '
      'bibliotekfilene.';
  @override
  String get syncPasswordKeepHint =>
      'La stå tomt for å beholde det lagrede passordet.';
  @override
  String get syncShowPassword => 'Vis passord';
  @override
  String get syncHidePassword => 'Skjul passord';
  @override
  String get syncTestAction => 'Test tilkoblingen';
  @override
  String get syncTesting => 'Tester…';
  @override
  String get syncRetargetWarning =>
      'Med ny adresse eller bruker starter neste synk på nytt '
      'som en første synk.';
  @override
  String get syncTestOk => 'Tilkoblingen virker';
  @override
  String get syncModeFull => 'Full modus';
  @override
  String get syncModeCompatible => 'Kompatibel modus';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lese, skrive og slette';
  @override
  String get syncCapEtags => 'Filfingeravtrykk (ETag)';
  @override
  String get syncCapNoEtags => 'Ingen filfingeravtrykk (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Sammenligner størrelse og dato; laster ned på nytt ved '
      'tvil';
  @override
  String get syncCapGuarded => 'Beskyttet skriving';
  @override
  String get syncCapUnguarded => 'Ubeskyttet skriving';
  @override
  String get syncCapUnguardedDetail =>
      'Sjekker filen på serveren rett før skriving';
  @override
  String get syncCapMove => 'Endrer navn uten ny opplasting';
  @override
  String get syncCapNoMove => 'Ingen navneendring på serveren';
  @override
  String get syncCapNoMoveDetail =>
      'En navneendring blir en sletting og en ny opplasting';
  @override
  String get syncCompatibleNote =>
      'I kompatibel modus fungerer synk likt, med noen flere '
      'forespørsler.';
  @override
  String get syncTestInvalidUrl => 'Ikke en gyldig adresse';
  @override
  String get syncTestInvalidUrlHint =>
      'Skriv inn en adresse med http:// eller https://, uten '
      'bruker eller passord i den.';
  @override
  String get syncTestOffline => 'Serveren kan ikke nås';
  @override
  String get syncTestOfflineHint =>
      'Er VPN på? En adresse på 10.x eller 192.168.x virker bare '
      'fra samme nettverk.';
  @override
  String get syncTestAuth => 'Bruker eller passord avvist';
  @override
  String get syncTestAuthHint => 'Sjekk dem, og test igjen.';
  @override
  String get syncTestNotFound => 'Mappen finnes ikke';
  @override
  String get syncTestNotFoundHint =>
      'Opprett den på serveren eller rett adressen.';
  @override
  String get syncTestUnsupported => 'Ikke en WebDAV-mappe';
  @override
  String get syncTestUnsupportedHint => 'Serveren svarer, men ikke som WebDAV.';
  @override
  String get syncTestFailed => 'Testen mislyktes';
  @override
  String get syncSaveFailed =>
      'Innstillingene ble ikke lagret: passordet kunne ikke lagres her.';
  @override
  String get syncTestCertificate => 'Sertifikatet er ikke betrodd';
  @override
  String get syncTestCertificateHint =>
      'Sertifikatet kan ikke bekreftes. Stol på det bare hvis fingeravtrykket '
      'stemmer med det serveren viser.';
  @override
  String get syncCertTrustTitle => 'Stol på dette sertifikatet?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Sertifikatet for $host kan ikke '
      'bekreftes.\n\nSHA-256-fingeravtrykk:\n$fingerprint\n\nStol på det '
      'bare hvis det er sertifikatet du forventer. Niman godtar bare '
      'dette ene sertifikatet for denne destinasjonen, og ingen andre.';
  @override
  String get syncCertTrustAction => 'Stol på dette sertifikatet';
  @override
  String get syncCertTrustedTitle => 'Sertifikatet er betrodd';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Glem dette sertifikatet?';
  @override
  String get syncCertForgetBody =>
      'Denne destinasjonen prøves på nytt mot enhetens sertifikatlager, og et '
      'selvsignert sertifikat må bekreftes enda en gang. Ingenting annet '
      'endres.';
  @override
  String get syncCertForgetAction => 'Glem';
  @override
  String get syncNowAction => 'Synkroniser nå';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adresse, bruker og passord';
  @override
  String get syncRetestTitle => 'Test serveren igjen';
  @override
  String syncProbedAgo(String when) => 'Siste test $when';
  @override
  String get syncDisconnectTitle => 'Koble fra dette biblioteket';
  @override
  String get syncDisconnectSubtitle =>
      'Filene blir liggende her og på serveren';
  @override
  String get syncDisconnectConfirmTitle => 'Koble fra synk?';
  @override
  String get syncDisconnectConfirmBody =>
      'Dette biblioteket slutter å synkronisere på denne '
      'enheten. Ingen filer slettes, verken her eller på '
      'serveren. Kobler du det til igjen, starter første synk på '
      'nytt.';
  @override
  String get syncDisconnectConfirm => 'Koble fra';
  @override
  String get syncFirstTitle => 'Første synk';
  @override
  String get syncFirstIntro =>
      'Biblioteket er sammenlignet med mappen på serveren:';
  @override
  String get syncFirstUpload => 'Skal lastes opp';
  @override
  String get syncFirstDownload => 'Skal lastes ned';
  @override
  String get syncFirstBoth => 'På begge sider';
  @override
  String get syncFirstBothHint => 'Like: ingen overføring. Ulike: må løses';
  @override
  String get syncFirstNoDelete =>
      'Første synk sletter ingenting, verken her eller på '
      'serveren.';
  @override
  String get syncStartAction => 'Start';
  @override
  String syncMassTrashTitle(int count) =>
      'Flytte $count filer til papirkorgen?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count av de $total synkroniserte filene mangler på '
      'serveren. Det betyr som regel feil adresse, en NAS-disk '
      'som ikke er montert, eller en mappe som er tømt ved en '
      'feil.';
  @override
  String get syncMassTrashHint =>
      'Hvis du virkelig slettet dem på en annen enhet, bekreft: '
      'her havner de i papirkorgen.';
  @override
  String get syncMassTrashConfirm => 'Flytt til papirkorgen';
  @override
  String syncMassDeleteTitle(int count) => 'Slette $count filer fra serveren?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count av de $total synkroniserte filene mangler her. '
      'Hvis du ikke slettet dem, avbryt og sjekk bibliotekmappen.';
  @override
  String get syncMassDeleteConfirm => 'Slett fra serveren';
  @override
  String get syncStageConnecting => 'Kobler til serveren…';
  @override
  String get syncStageComparing => 'Sammenligner med serveren…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synkroniserer · $done av $total';
  @override
  String get syncStatusWarnings => 'Synkronisert med advarsler';
  @override
  String syncConflictsHeader(int count) => 'Endret her og på serveren · $count';
  @override
  String get syncConflictHint => 'Ingen av versjonene ble rørt';
  @override
  String get syncResolveAction => 'Løs';
  @override
  String syncFailuresHeader(int count) => 'Ikke synkronisert · $count';
  @override
  String get syncFailuresHint => 'Prøves igjen ved neste synk';
  @override
  String get syncAbortAuth => 'Passordet ble avvist av serveren';
  @override
  String get syncAbortMissingPassword => 'Ingen passord lagret';
  @override
  String get syncAbortOffline => 'Serveren kan ikke nås';
  @override
  String get syncAbortRemoteMissing => 'Mappen på serveren er borte';
  @override
  String get syncAbortUnsupported => 'Serveren virker ikke lenger som WebDAV';
  @override
  String get syncAbortFailed => 'Synk mislyktes';
  @override
  String get syncAbortNotConfirmed => 'Synk avbrutt';
  @override
  String get syncAbortNothingTouched =>
      'Ingen filer ble rørt. Endringene dine blir liggende her '
      'til neste vellykkede synk.';
  @override
  String syncLastSuccess(String when) => 'Siste vellykkede synk $when';
  @override
  String get syncNoSuccessYet => 'Ingen vellykket synk ennå';
  @override
  String get syncUpdatePasswordAction => 'Oppdater passord';
  @override
  String get syncRetryAction => 'Prøv igjen';
  @override
  String get syncOpenSettingsAction => 'Innstillinger';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synkronisert · 1 fil slettet et annet sted ligger i '
            'papirkorgen'
      : 'Synkronisert · $count filer slettet et annet sted ligger '
            'i papirkorgen';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synkronisert · 1 konflikt å løse'
      : 'Synkronisert · $count konflikter å løse';
  @override
  String get syncShowAction => 'Vis';
  @override
  String get syncConflictTitle => 'Løs konflikt';
  @override
  String get syncConflictBinary =>
      'Ikke en tekstfil: velg hvilken kopi du vil beholde.';
  @override
  String get syncConflictKeepNote =>
      'Kopien du ikke beholder, blir liggende i historikken til '
      'notatet.';
  @override
  String get syncKeepLocal => 'Behold denne enhetens';
  @override
  String get syncKeepRemote => 'Behold serverens';
  @override
  String get syncConflictLoadFailed => 'Kunne ikke lese begge versjonene';
  @override
  String get syncResolveFailed => 'Kunne ikke løse konflikten';
  @override
  String get syncResolved => 'Konflikten er løst';
  @override
  String get syncConflictMoved =>
      'En av versjonene er endret i mellomtiden: konflikten er lest på nytt, '
      'velg igjen.';
  @override
  String get syncSectionWhen => 'Når det skal synkroniseres';
  @override
  String get syncAutoTitle => 'Automatisk';
  @override
  String get syncAutoSubtitle =>
      'Etter endringer, ved åpning og med jevne mellomrom';
  @override
  String get syncIntervalTitle => 'Intervall for serversjekk';
  @override
  String get syncIntervalSubtitle => 'Bare mens appen er åpen';
  @override
  String get syncIntervalDialogBody =>
      'For å se endringer gjort på andre enheter mens appen er åpen. Med '
      '«Aldri» bare etter endringer og ved åpning.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minutt' : '$count minutter';
  @override
  String get syncIntervalNever => 'Aldri';
  @override
  String get syncWifiOnlyTitle => 'Bare på Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'På mobildata synkroniseres det bare manuelt';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 endring venter' : '$count endringer venter';
  @override
  String syncRetryIn(String wait) => 'nytt forsøk om $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Venter på Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Venter på tilkobling';
  @override
  String get syncMobileDataHint => '«Synkroniser nå» bruker likevel mobildata.';
  @override
  String get syncQueueKeptHint =>
      'Endringene blir liggende her, også om du lukker appen, og sendes av '
      'seg selv når serveren svarer.';
  @override
  String get syncAutoPaused => 'Automatisk synk satt på pause';
  @override
  String get syncPausedAuthHint =>
      'Den fortsetter når du oppdaterer passordet eller synkroniserer '
      'manuelt.';
  @override
  String get syncPausedServerHint =>
      'Den fortsetter når du retter adressen eller synkroniserer manuelt.';
  @override
  String get syncPausedConfirmHint =>
      '«Synkroniser nå» viser hva som ville blitt fjernet, og spør først.';
  @override
  String get syncNeedsConfirmation => 'Venter på bekreftelsen din';
  @override
  String get syncMergeIntro =>
      'Endringer som ikke overlapper, er allerede flettet; velg hva du vil '
      'beholde der de overlapper.';
  @override
  String get syncMergeClean =>
      'De to versjonene flettes av seg selv: ingenting overlapper.';
  @override
  String get syncMergeNoBase =>
      'Det finnes ingen felles versjon å slå sammen fra: der de to kopiene er '
      'ulike, velger du.';
  @override
  String syncMergeOverlap(int index, int total) => 'Overlapp $index av $total';
  @override
  String get syncMergeFromLocal => 'Fra denne enheten';
  @override
  String get syncMergeFromRemote => 'Fra serveren';
  @override
  String get syncMergeRemovedLines => 'Linjer fjernet';
  @override
  String get syncMergeAbsentLines => 'Ikke i denne kopien';
  @override
  String get syncMergeKeepLocal => 'Mine';
  @override
  String get syncMergeKeepRemote => 'Serverens';
  @override
  String get syncMergeKeepBoth => 'Begge';
  @override
  String get syncMergeSave => 'Lagre flettingen';
  @override
  String get syncMergeKeepWhole => 'Eller behold én hel kopi';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Hopp over';
  @override
  String get welcomeNext => 'Neste';
  @override
  String get welcomeBack => 'Tilbake';
  @override
  String get welcomeStart => 'Begynn å skrive';
  @override
  String get welcomeClose => 'Lukk';
  @override
  String get welcomeNotesTitle => 'Notatene dine er filer';
  @override
  String get welcomeNotesBody =>
      'Ett notat er én .md-fil i mapper du velger. Ingen konto og ikke '
      'noe eget format: De er dine også uten Niman, og synkroniseres med '
      'din egen server.';
  @override
  String get welcomeModesTitle => 'Skriv slik du vil';
  @override
  String get welcomeModesBody =>
      'Se notatet formatert mens du skriver, eller skriv Markdown. Med '
      '[[ lenker du til et annet notat; formler og diagrammer tegner seg '
      'selv.';
  @override
  String get welcomeKindsTitle => 'Et notat kan være mer';
  @override
  String get welcomeKindsBody =>
      'En handleliste, en tavle, en bunke flashcards, en presentasjon. '
      'Bare visningen endrer seg: Filen er fortsatt et notat.';
  @override
  String get welcomeWorkTitle => 'Ta fatt på noe stort';
  @override
  String get welcomeWorkBody =>
      'Et prosjekt holder sammen en roman, et kurs, en avhandling eller '
      'et stykke programvare. På et whiteboard legger du ut notater og '
      'bilder og binder dem sammen med piler.';
  @override
  String get welcomeReadTitle => 'Les og studer';
  @override
  String get welcomeReadBody =>
      'PDF-er, bøker og tegneserier åpnes der du slapp. Det du uthever '
      'havner i et notat, og kan bli til flashcards.';
  @override
  String get welcomeDaysTitle => 'Hold oversikt over dagene';
  @override
  String get welcomeDaysBody =>
      'Oppgaver med frister og påminnelser, et notat om dagen i '
      'dagboken, hendelser i kalenderen. Hjem samler det du trenger i '
      'dag.';
  @override
  String get welcomeQuestionTitle => 'Har du skrevet Markdown før?';
  @override
  String get welcomeQuestionNote =>
      'Dette bestemmer bare hvordan appen starter. Du kan slå på '
      'eller av hvilken som helst editor i Innstillinger → Editor '
      'når som helst.';
  @override
  String get welcomeAnswerNone => 'Aldri';
  @override
  String get welcomeAnswerNoneHint =>
      'Live-editoren, og Markdown-kilden tilbys ikke før du slår '
      'den på.';
  @override
  String get welcomeAnswerSome => 'Litt';
  @override
  String get welcomeAnswerSomeHint =>
      'Live-editoren åpner notater; Markdown-kilden er én bryter '
      'unna.';
  @override
  String get welcomeAnswerFluent => 'Hele tiden';
  @override
  String get welcomeAnswerFluentHint => 'Markdown-kilden, slik appen kommer.';
  @override
  String get welcomeTourOffer => 'Vis meg rundt i appen';
  @override
  String get welcomeTourOfferNote =>
      'Rundturen starter når det første biblioteket er åpent, og '
      'peker på de virkelige kontrollene.';
  @override
  String get welcomeDeckCommand => 'Hva Niman kan';
  @override
  String get welcomeTourCommand => 'Ta rundturen';
  @override
  String get tourDone => 'Ferdig';
  @override
  String get tourOfferTitle => 'Skal jeg vise deg rundt?';
  @override
  String get tourOfferBody =>
      'Noen steg gjennom appen, som peker på de virkelige '
      'kontrollene. Du kan stoppe ved hvilket som helst steg og '
      'fortsette senere fra kommandopaletten.';
  @override
  String get tourOfferYes => 'Vis meg';
  @override
  String get tourOfferNo => 'Ikke nå';
  @override
  String get tourTreeTitle => 'Biblioteket ditt';
  @override
  String get tourTreeBody =>
      'Dette er mappen du valgte, mappe for mappe. Alt du gjør med '
      'en fil utenfor Niman dukker opp her i det øyeblikket den '
      'lander.';
  @override
  String get tourCreateTitle => 'Lag et notat';
  @override
  String get tourCreateBody =>
      'Notater, lister, talenotater, maler, mapper og hurtignotatet '
      'starter alle her.';
  @override
  String get tourNoteTitle => 'Ett notat om gangen';
  @override
  String get tourNoteBody =>
      'Notatet på skjermen; de du åpnet blir i faner over det, og '
      'et andre panel kan åpnes ved siden av i et bredt vindu.';
  @override
  String get tourModesTitle => 'Tre måter å skrive';
  @override
  String get tourModesBody =>
      'Skriv Markdown-kilden, skriv den slik den leses, eller les '
      'den — denne bryteren gjelder per notat, og '
      'biblioteksinnstillingen avgjør hva som åpnes.';
  @override
  String get tourToolbarTitle => 'Verktøylinjen';
  @override
  String get tourToolbarBody =>
      'Formatering på linjen du er i, og de samme handlingene ved '
      'høyreklikk. Hver konstruksjon Niman leser, står i '
      'juksearket.';
  @override
  String get tourCheatsheetTitle => 'Hver konstruksjon, skrevet ved siden av';
  @override
  String get tourCheatsheetBody =>
      'Dette er juksearket. Hvert eksempel kan kopieres, og Sett '
      'inn legger det i notatet du har åpent.';
  @override
  String get tourCheatsheetOpen => 'Åpne det';
  @override
  String get tourDockTitle => 'Disposisjon, tags, historikk';
  @override
  String get tourDockBody =>
      'Notatets disposisjon, taggene og de tidligere versjonene, '
      'ved siden av. På en telefon åpner notatmenyen de samme tre.';
  @override
  String get tourLibraryTitle => 'Bibliotekmenyen';
  @override
  String get tourLibraryBody =>
      'Biblioteket ditt står med navnet øverst i linjen. Menyen åpner et '
      'annet bibliotek, viser synkroniseringen, importerer en mappe og '
      'lukker dette.';
  @override
  String get tourPlacesBody =>
      'Hjem, Notater, Å gjøre, Dagbok, Bøker, Studer, Prosjekter og '
      'Statistikk, hver med sitt navn. Et høyreklikk på et sted åpner '
      'menyen: åpne det ved siden av notatene dine, eller skjul det fra '
      'linjen.';
  @override
  String get tourBarBody =>
      'De fire stedene du bruker mest; Innstillinger → Navigasjon velger '
      'dem. De andre ligger under Mer.';
  @override
  String get tourColumnTitle => 'En kolonne for hvert sted';
  @override
  String get tourColumnBody =>
      'Ved siden av notatene har hvert sted sin egen kolonne: treet i '
      'Notater, visningene i Å gjøre, måneden i Dagbok, hyllene i Bøker, '
      'bunkene i Studer. Å trykke på stedet du er på viser eller skjuler '
      'den.';
  @override
  String get tourSearchBody =>
      'Notater, oppgaver, kommandoer og innstillinger i ett søk: skriv '
      'for å hoppe til en av dem eller kjøre den.';
  @override
  String get tourCreatePhoneBody =>
      'Pluss-tegnet åpner arket Ny: et notat, en oppgave, en hendelse, '
      'dagens dagbokinnlegg og resten. Holdt inne lager det det stedet er '
      'til for.';
  @override
  String get tourMoreBody =>
      'Stedene linjen lar ligge, så biblioteket — bytt, synkronisering, '
      'import, papirkurv — og Innstillinger.';
  @override
  String get tourNotePhoneBody =>
      'Notatet på skjermen. Notatene du har åpnet, blir åpne: tallet i '
      'linjen åpner listen.';
  @override
  String welcomePageOf(int page, int of) => '$page av $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Huk av nøstede bokser';
  @override
  String get cascadeChecklistSubtitle =>
      'Å huke av en boks huker også av dem som er nøstet under. Å '
      'fjerne haken lar dem stå.';
  @override
  String get linkPreviewTitle => 'Forhåndsvis lenker';
  @override
  String get linkPreviewSubtitle =>
      'Hold musepekeren over en lenke i lesevisningen, eller hold inne Ctrl '
      '(⌘ på Mac) over en i redigeringsvisningen, for å se notatet den '
      'peker på i et lite kort. På berøringsskjerm: trykk og hold på en '
      'lenke i lesevisningen.';
  @override
  String get linkPreviewOpen => 'Åpne';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Bygg indeksen på nytt';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Mente du $fix?';
  @override
  String get templateHintNoFix =>
      'Ingen retting foreslått — teksten står som skrevet.';
  @override
  String get templateHintFixAction => 'Rett';
  @override
  String get templateHintDismissAction => 'Avvis';
  @override
  String templateProblems(int count) =>
      count == 1 ? '1 problem i denne malen' : '$count problemer i denne malen';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Overskrifter i $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokker i $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Overskrifter i hele biblioteket';
  @override
  String get wikilinkBlocksEverywhere => 'Blokker i hele biblioteket';
  @override
  String wikilinkPlacesIn(String named) => 'Steder i $named';
  @override
  String get wikilinkThisNote => 'dette notatet';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ingen overskrift samsvarer med “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ingen blokk samsvarer med “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ingen notater samsvarer med “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Ingen fil samsvarer med «$query».';
  @override
  String get wikilinkNoHeading =>
      'dette notatet har ingen overskrift med det navnet';
  @override
  String get wikilinkNoBlock => 'dette notatet har ingen blokk med den iden';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ingen notater i biblioteket har en slik overskrift';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ingen notater i biblioteket har en blokk med den iden';
  @override
  String get wikilinkNoNote =>
      'ingenting i biblioteket har det navnet eller aliaset';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'En side velges, den navngis ikke fra en liste: skriv inn nummeret.';
  @override
  String get wikilinkFooterMove => 'flytt';
  @override
  String get wikilinkFooterOr => 'eller';
  @override
  String get wikilinkFooterInsert => 'sett inn';
  @override
  String get wikilinkFooterClose => 'lukk';
  @override
  String get suggesterPageHint => 'skriv et tall';
  @override
  String get suggesterChapterHint => 'navngi en fil i boken';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'åpnede krøllparenteser uten slutt: ingenting lukker denne plassholderen';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tom plassholder: ingen navn mellom krøllparentesene';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'ukjent plassholder “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” har ingen etikett: den spør om ingenting, og plassholderen blir '
      'stående';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” har ingen navn: den teller ingenting, og plassholderen blir '
      'stående';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” tar ingen filtre: markøren plasseres ikke, og plassholderen '
      'blir '
      'stående';
  @override
  String get templateProblemUnclosedQuote =>
      'uavsluttet anførselstegn i datoformatet: alt etter leses som vanlig '
      'tekst';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'ukjent datotoken “$token”';
  @override
  String get templateProblemEmptyFilter => 'tomt filter: ingen navn etter “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” flytter en dato: bare $formats tar en forskyvning, og bare '
      'før '
      'ethvert annet filter';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” er ikke en datoforskyvning: en forskyvning er et antall og en '
      'enhet, som “+7d” eller “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” fester til $units, ikke “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” trenger et tall for bredden, og “$argument” er ikke ett';
  @override
  String templateProblemUnknownFilter(String name) => 'ukjent filter “$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Fullskjerm';
  @override
  String get commandInsertDiagram => 'Sett inn diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Alle $count typer';

  @override
  String get diagramCommonKinds => 'Vanlige typer';

  @override
  String diagramOpensBuilder(String kind) => '$kind, åpner byggeren';

  @override
  String diagramInsertsStarter(String kind) => '$kind, setter inn en startmal';

  @override
  String get diagramKindFlowchart => 'Flytdiagram';

  @override
  String get diagramHintFlowchart => 'Trinn og valg';

  @override
  String get diagramKindSequence => 'Sekvensdiagram';

  @override
  String get diagramHintSequence => 'Meldinger i rekkefølge';

  @override
  String get diagramKindPie => 'Kakediagram';

  @override
  String get diagramHintPie => 'Andeler av en helhet';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Oppgaver på datoer';

  @override
  String get diagramKindMindMap => 'Tankekart';

  @override
  String get diagramHintMindMap => 'Ideer rundt en rot';

  @override
  String get diagramKindTimeline => 'Tidslinje';

  @override
  String get diagramHintTimeline => 'Hendelser i rekkefølge';

  @override
  String get diagramKindClass => 'Klassediagram';

  @override
  String get diagramHintClass => 'Typer og relasjoner';

  @override
  String get diagramKindState => 'Tilstandsdiagram';

  @override
  String get diagramHintState => 'Tilstander og overganger';

  @override
  String get diagramKindEr => 'Entitet-relasjon';

  @override
  String get diagramHintEr => 'Entiteter og relasjoner';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Personer og systemer';

  @override
  String get diagramKindRequirement => 'Krav';

  @override
  String get diagramHintRequirement => 'Krav og hva som dekker dem';

  @override
  String get diagramKindJourney => 'Brukerreise';

  @override
  String get diagramHintJourney => 'Hvordan en oppgave gikk';

  @override
  String get diagramKindGitGraph => 'Git-graf';

  @override
  String get diagramHintGitGraph => 'Grener og commits';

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
  String get diagramHintXyChart => 'Søyler og linjer';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Strømmer mellom noder';

  @override
  String get diagramKindBlock => 'Blokk';

  @override
  String get diagramHintBlock => 'Blokker i et rutenett';

  @override
  String get diagramKindPacket => 'Pakke';

  @override
  String get diagramHintPacket => 'Felt etter bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Kurver over akser';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Et tre som flater';

  @override
  String get diagramKindArchitecture => 'Arkitektur';

  @override
  String get diagramHintArchitecture => 'Tjenester og koblinger';

  @override
  String get commandExpandSelection => 'Utvid markering';

  @override
  String get commandShrinkSelection => 'Krymp markering';

  @override
  String get commandGoToHeading => 'Gå til overskrift';

  @override
  String get commandGoToLine => 'Gå til linje';

  @override
  String get commandNextHeading => 'Neste overskrift';

  @override
  String get commandPreviousHeading => 'Forrige overskrift';

  @override
  String get commandToggleFold => 'Fold sammen eller ut';

  @override
  String get commandFoldAll => 'Fold sammen alt';

  @override
  String get commandUnfoldAll => 'Fold ut alt';

  @override
  String goToLineHint(int line, int lines) =>
      'Linje $line av $lines. Skriv et linjenummer eller linje:kolonne.';

  @override
  String get commandInsertTemplate => 'Sett inn mal';
  @override
  String get commandInsertColumns => 'Sett inn kolonner';

  @override
  String get commandInsertEisenhower => 'Sett inn Eisenhower-matrise';

  @override
  String get eisenhowerMatrix => 'Eisenhower-matrise';

  @override
  String get commandInsertMindMap => 'Sett inn tankekart';

  @override
  String get commandConvertListToMindMap => 'Gjør listen om til tankekart';
  @override
  String get commandMoveLineUp => 'Flytt linje opp';
  @override
  String get commandMoveLineDown => 'Flytt linje ned';
  @override
  String get commandDuplicateLineUp => 'Dupliser linje opp';
  @override
  String get commandDuplicateLineDown => 'Dupliser linje ned';
  @override
  String get commandDeleteLine => 'Slett linje';
  @override
  String get commandInsertLineBelow => 'Sett inn linje under';
  @override
  String get commandInsertLineAbove => 'Sett inn linje over';
  @override
  String get commandSelectLine => 'Merk linje';

  @override
  String get commandFormatTable => 'Formater tabell';
  @override
  String get commandGoToMatchingBracket => 'Gå til tilsvarende parentes';
  @override
  String get commandToggleComment => 'Veksle kommentar';
  @override
  String get commandJoinLines => 'Slå sammen linjer';
  @override
  String get commandUpperCase => 'Konverter til store bokstaver';
  @override
  String get commandLowerCase => 'Konverter til små bokstaver';
  @override
  String get commandTitleCase => 'Konverter til tittelformat';
  @override
  String get commandSortLinesAscending => 'Sorter linjer stigende';
  @override
  String get commandSortLinesDescending => 'Sorter linjer synkende';
  @override
  String get toolMindMapSubtitle =>
      'Erstatter listen ved markøren med et tankekart';

  @override
  String get toolMindMapNeedsList => 'Markøren er ikke i en liste';

  @override
  String get toolEisenhowerSubtitle =>
      'Et rutenett av haster og viktige oppgaver';

  @override
  String get eisenhowerUrgent => 'Haster';

  @override
  String get eisenhowerNotUrgent => 'Haster ikke';

  @override
  String get eisenhowerImportant => 'Viktig';

  @override
  String get eisenhowerNotImportant => 'Ikke viktig';

  @override
  String get toolNeedsEditor => 'Notatet er ikke åpnet i editoren';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Tekstgjenkjenning';

  @override
  String get ocrIntro =>
      'Leser teksten i skannede PDF-er og bilder inn i et notat ved '
      'siden av dem. Alt kjører på denne enheten: motoren og hvert '
      'språk lastes ned én gang, første gang de trengs.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Systembibliotek';

  @override
  String get ocrEngineBundled => 'Inkludert i appen';

  @override
  String get ocrEngineUnavailable => 'Ingen motor for denne enheten';

  @override
  String get ocrEngineDeleteTitle => 'Slette motoren?';

  @override
  String get ocrQualityTitle => 'Kvalitet';

  @override
  String get ocrQualityFast => 'Rask';

  @override
  String get ocrQualityBest => 'Best';

  @override
  String get ocrQualityHint =>
      'Rask: 1–4 MB per språk, kjapp på alle enheter. Best: 10–15 '
      'MB per språk, bedre på vanskelige skanninger, to til tre '
      'ganger tregere. Hver kvalitet har sine egne språk.';

  @override
  String get ocrLanguageTitle => 'Standardspråk';

  @override
  String get ocrAlsoTitle => 'Andre språk';

  @override
  String get ocrAlsoSubtitle => 'For sider som blander to språk';

  @override
  String get ocrAlsoNone => 'Ingen';

  @override
  String ocrOnDevice(String size) => 'På denne enheten · $size';

  @override
  String get ocrOtherLanguages => 'Andre språk';

  @override
  String ocrSearchLanguages(int count) => 'Søk blant $count språk';

  @override
  String get ocrLanguageDefault => 'Standard';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Slette $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Dette frigjør $size. Filen lastes ned igjen når '
      'tekstgjenkjenningen trenger den.';

  @override
  String get ocrRecognizeAction => 'Gjenkjenn tekst';

  @override
  String get ocrPagesTitle => 'Sider';

  @override
  String ocrPagesAll(int count) => 'Alle $count';

  @override
  String ocrPagesThis(int page) => 'Denne siden ($page)';

  @override
  String get ocrPagesFrom => 'Fra';

  @override
  String get ocrPagesTo => 'til';

  @override
  String get ocrSavedAs => 'Lagres som';

  @override
  String get ocrSavedAsHint =>
      'Et notat ved siden av filen, én del per side. Søket finner '
      'det som alle notater.';

  @override
  String get ocrPdfHasText =>
      'Denne PDF-en inneholder allerede tekst: den trenger kanskje ikke '
      'å gjenkjennes.';

  @override
  String ocrNeedsDownload(String size) => 'Først en nedlasting på $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Bare én gang: deretter virker det uten nett.';

  @override
  String get ocrDownloadAndRecognize => 'Last ned og gjenkjenn';

  @override
  String ocrRecognizing(int page, int total) =>
      'Gjenkjenner s. $page av $total';

  @override
  String get ocrPreparing => 'Laster ned det tekstgjenkjenningen trenger…';

  @override
  String ocrRecognized(int words) => 'Tekst gjenkjent · $words ord';

  @override
  String get ocrOpenText => 'Åpne teksten';

  @override
  String get ocrFailed => 'Tekstgjenkjenningen mislyktes';

  @override
  String get commandNeedOcrFile => 'Krever en PDF eller et bilde på skjermen';

  @override
  String get ocrTextTitle => 'Tekst';

  @override
  String get ocrScanTitle => 'Skanning';

  @override
  String get ocrOpenAsNote => 'Åpne som notat';

  @override
  String get ocrShowText => 'Vis teksten';

  @override
  String get ocrHideText => 'Skjul teksten';

  @override
  String get ocrCopyText => 'Kopier';
  @override
  String get ocrAreaTitle => 'Gjenkjent tekst';
  @override
  String get ocrAreaAction => 'Tekst fra et område';
  @override
  String get ocrAreaNothing => 'Fant ingen tekst.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: $lines linjer har mistet plassen sin på '
      'skanningen. Merknader der gjelder hele siden.';

  @override
  String ocrRecognizeAgain(int page) => 'Gjenkjenn s. $page på nytt';

  @override
  String get captureWebPage => 'Lagre nettside';

  @override
  String get capturePageField => 'Side';

  @override
  String get captureFromClipboard => 'Hentet fra utklippstavlen.';

  @override
  String get captureInvalidUrl =>
      'En nettadresse begynner med http:// eller https://.';

  @override
  String get captureRead => 'Les';

  @override
  String get captureDownloading => 'Laster ned…';

  @override
  String captureDownloaded(String size) => 'Lastet ned · $size';

  @override
  String captureFewWords(int words) => 'Bare $words ord funnet';

  @override
  String get captureRunningBrowser => 'Siden kjøres i en nettleser…';

  @override
  String get captureBrowserPrivacy =>
      'Nettleseren kjører skjult, med en egen profil som slettes etterpå: '
      'nettleseren din og innloggingene der røres ikke.';

  @override
  String get captureReadInBrowser =>
      'Lest etter at siden ble kjørt i en nettleser';

  @override
  String get captureNoArticle =>
      'Ingen artikkel funnet: notatet beholder tittelen, beskrivelsen og '
      'lenken.';

  @override
  String get captureTitleField => 'Tittel';

  @override
  String get captureFolderField => 'Mappe';

  @override
  String get captureAddTag => 'Legg til en tagg';

  @override
  String get capturePreview => 'Forhåndsvisning';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words ord · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Last ned de $count bildene til $folder/';

  @override
  String get captureRemoved => 'Fjernet';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts skript og $styles stiler';

  @override
  String get captureRemovedMenu => 'Navigasjonsmenyen';

  @override
  String get captureRemovedBanner => 'Et informasjonskapselbanner';

  @override
  String captureRemovedAround(int words) => 'Resten av siden · $words ord';

  @override
  String get captureSaveNote => 'Lagre notat';

  @override
  String get captureSaving => 'Lagrer…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman kunne ikke lese denne siden: den viser teksten bare etter en '
      'innlogging eller et skript som ikke kunne kjøres. [Åpne '
      'lenken](<$url>) for å lese den.';

  @override
  String get captureFailScheme => 'Bare http- og https-sider kan lagres.';

  @override
  String get captureFailRedirects => 'Siden videresender for mange ganger.';

  @override
  String get captureFailTimeout => 'Siden svarte ikke i tide.';

  @override
  String get captureFailTooLarge => 'Siden er større enn 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Dette er ikke en nettside: en fil, en PDF eller et bilde.';

  @override
  String captureFailStatus(String code) =>
      'Nettstedet svarte med en feil ($code).';

  @override
  String get captureFailNetwork => 'Siden kunne ikke nås: sjekk tilkoblingen.';

  @override
  String get captureDropHint => 'Slipp for å lagre denne siden';

  @override
  String get captureDropDetail => 'Lagringsvinduet åpnes med den.';

  @override
  String get captureSaveToNiman => 'Lagre i Niman';

  @override
  String get captureBackgroundHint =>
      'Du går tilbake til nettleseren; et varsel sier fra når notatet er '
      'klart.';

  @override
  String get captureAppendToNote => 'Legg til i notat';

  @override
  String get captureAppend => 'Legg til';

  @override
  String captureReadingHost(String host) => 'Leser $host…';

  @override
  String captureSavedTitle(String title) => 'Lagret: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words ord · $images bilder';

  @override
  String get captureSavedUnreadable => 'Lagret uten artikkelen';

  @override
  String captureUnreadableBody(String host) =>
      '$host kunne ikke leses: tittel, beskrivelse og lenke er beholdt';

  @override
  String captureQuoteAdded(String note) => 'Sitat lagt til i $note';

  @override
  String captureQuoteFrom(String title) => 'fra «$title»';

  @override
  String captureFailedTitle(String host) => 'Kunne ikke lagre $host';

  @override
  String get captureShowFolder => 'Vis mappe';

  @override
  String get captureOpen => 'Åpne';

  @override
  String get captureQuote => 'Sitat';

  @override
  String captureNewNoteIn(String folder) => 'Nytt notat i $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Last ned bildene til $folder/';

  @override
  String get highlightAction => 'Uthev';

  @override
  String get highlightMark => 'Utheving';
  @override
  String get gatherHighlightsAction => 'Samle markeringer';
  @override
  String get gatherHighlightsEmpty =>
      'Ingenting er markert eller kommentert ennå.';
  @override
  String get gatherHighlightsKeep => 'Behold i merknadsnotatet';
  @override
  String get gatherHighlightsKept => 'Beholdt i merknadsnotatet.';
  @override
  String get gatherHighlightsHeading => 'Markeringer';

  @override
  String get highlightRemove => 'Fjern utheving';

  @override
  String get highlightFailed => 'Uthevingen kunne ikke lagres';

  @override
  String get highlightYellow => 'Gul';

  @override
  String get highlightGreen => 'Grønn';

  @override
  String get highlightBlue => 'Blå';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Lytt';

  @override
  String get highlightInYellow => 'Uthev med gult';

  @override
  String get highlightInGreen => 'Uthev med grønt';

  @override
  String get highlightInBlue => 'Uthev med blått';

  @override
  String get highlightInPink => 'Uthev med rosa';

  @override
  String get otherApps => 'Andre apper';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Oversettere, assistenter, søk: 1 app'
      : 'Oversettere, assistenter, søk: $count apper';

  @override
  String get otherAppsPinned => 'Festede';

  @override
  String get otherAppsAll => 'Alle';

  @override
  String get otherAppsPinHint =>
      'Nålen setter en app på det første arket, over «Andre apper».';

  @override
  String otherAppsFailed(String app) => '$app kunne ikke ta imot teksten';

  @override
  String get otherAppsBack => 'Tilbake til Mer';

  @override
  String get highlightCopy => 'Kopier';

  @override
  String get pasteAsMarkdown => 'Lim inn som Markdown';

  @override
  String get pastedAsTable => 'Limt inn som tabell';

  @override
  String get pastedAsLink => 'Limt inn som lenke';

  @override
  String get pasteAsText => 'Lim inn som tekst';

  @override
  String attachFailed(String name) => 'Kunne ikke legge ved $name';

  @override
  String get pastedAsMarkdown => 'Limt inn som Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Limt inn som Markdown · med lenke til $host';

  @override
  String get settingsAreaNavigation => 'Navigasjon';

  @override
  String get navigationIntro =>
      'Dra et sted dit du vil ha det; et skjult sted finnes fortsatt i '
      'kommandopaletten. På en datamaskin viser kolonnen til venstre alle '
      'unntatt de skjulte, i denne rekkefølgen.';

  @override
  String get navigationScopeLibrary => 'Dette biblioteket';

  @override
  String get navigationScopeDevice => 'Bare på denne enheten';

  @override
  String get tabMore => 'Mer';
  @override
  String get navigationPhoneBar => 'Telefonlinjen';
  @override
  String get navigationSectionBar => 'I linjen';
  @override
  String get navigationSectionMore => 'Under Mer';
  @override
  String get navigationSectionHidden => 'Skjult';
  @override
  String get navigationNothingHidden => 'Ingenting er skjult';
  @override
  String get navigationMoveToBar => 'Flytt til linjen';
  @override
  String get navigationMoveUnderMore => 'Flytt under Mer';
  @override
  String get navigationBarFull =>
      'Linjen har plass til fire steder: ta ut ett først';
  @override
  String get navigationLastInBar => 'Ett sted blir alltid værende i linjen';
  @override
  String navigationNotInBar(String place) => '$place kan ikke stå i linjen';
  @override
  String backToPlace(String place) => 'tilbake til $place';
  @override
  String get morePlaces => 'Steder';
  @override
  String get moreImportConvert => 'Importer og konverter';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konflikter';
  @override
  String get navigationAlwaysShown => 'Alltid vist';
  @override
  String get featuresTitle => 'Funksjoner';
  @override
  String get featureOffInFeatures => 'Slått av i Funksjoner';
  @override
  String get featureOffInLibrary => 'Slått av i dette biblioteket';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature er slått av i dette biblioteket';
  @override
  String get featureNameSearch => 'Søk';
  @override
  String get featureNameQuickNote => 'Hurtignotat';
  @override
  String get featureNameTemplates => 'Maler';
  @override
  String get featureNameCapture => 'Nettsidelagring';
  @override
  String get featureNameTodo => 'Å gjøre og påminnelser';
  @override
  String get featureNameJournal => 'Dagbok';
  @override
  String get featureNameCalendar => 'Kalender';
  @override
  String get featureNameLists => 'Lister';
  @override
  String get featureNameShopping => 'Handlelister';
  @override
  String get featureNameAudio => 'Talenotater';
  @override
  String get featureNameTranscription => 'Transkribering';
  @override
  String get featureNameSlides => 'Presentasjoner';
  @override
  String get featureNameFlashcards => 'Flashcards og studier';
  @override
  String get featureNameReaders => 'PDF-, EPUB- og tegneserielesere';
  @override
  String get featureNameAnnotations => 'Merknader';
  @override
  String get featureNameOcr => 'Tekstgjenkjenning';
  @override
  String get featureNameHome => 'Hjem';
  @override
  String get featureNameWidgets => 'Startskjermwidgeter';
  @override
  String get featuresDescription =>
      'Hva dette biblioteket bruker. Å slå av noe sletter ingenting fra '
      'filene dine.';
  @override
  String get featuresPresetLabel => 'Forhåndsvalg';
  @override
  String get featurePresetEverything => 'Alt';
  @override
  String get featurePresetWriting => 'Skriving';
  @override
  String get featurePresetNotesOnly => 'Bare notater';
  @override
  String get featurePresetTasks => 'Oppgaver og dagbok';
  @override
  String get featurePresetCustom => 'Egendefinert';
  @override
  String get featurePresetEverythingHint => 'hele appen';
  @override
  String get featurePresetWritingHint => 'notater, søk, maler, lesere';
  @override
  String get featurePresetNotesOnlyHint => 'notater, søk, lenker';
  @override
  String get featurePresetTasksHint => 'å gjøre, dagbok, kalender, Hjem';
  @override
  String get featuresSectionFinding => 'Finne og skrive';
  @override
  String get featuresSectionPlanning => 'Planlegging';
  @override
  String get featuresSectionKinds => 'Notattyper';
  @override
  String get featuresSectionReading => 'Lesing';
  @override
  String get featuresSectionAround => 'Rundt appen';
  @override
  String featureNeeds(String feature) => 'Krever $feature';
  @override
  String get featureAboutSearch => 'Finner ord i alle notatene dine';
  @override
  String get featureAboutQuickNote => 'Ett notat som alltid er for hånden';
  @override
  String get featureAboutTemplates => 'Nye notater som er utfylt fra start';
  @override
  String get featureAboutCapture => 'Lagrer nettsider og sitater som notater';
  @override
  String get featureAboutTodo => 'Ting å gjøre i todo.txt, med påminnelser';
  @override
  String get featureAboutJournal => 'Ett notat om dagen';
  @override
  String get featureAboutCalendar =>
      'Hendelser i calendar.txt, med påminnelser';
  @override
  String get featureAboutLists => 'Notater med punkter du kan krysse av';
  @override
  String get featureAboutShopping => 'Hva du skal kjøpe, og hvor mye';
  @override
  String get featureAboutAudio => 'Lydopptak lagret i et notat';
  @override
  String get featureAboutTranscription => 'Gjør taleopptak om til tekst';
  @override
  String get featureAboutSlides => 'Notater vist som en presentasjon';
  @override
  String get featureAboutFlashcards =>
      'Kort med spørsmål og svar, for å lære utenat';
  @override
  String get featureAboutKanban =>
      'Kort som flytter fra kolonne til kolonne etter hvert som arbeidet går '
      'framover';
  @override
  String get featureAboutReaders =>
      'Åpner PDF-er, bøker og tegneserier i Niman';
  @override
  String get featureAboutAnnotations =>
      'Uthevinger og kommentarer til det du leser';
  @override
  String get featureAboutCatalogs =>
      'Finner og laster ned bøker fra nettkataloger';
  @override
  String get featureAboutOcr => 'Leser teksten i bilder og skanninger';
  @override
  String get featureAboutHome => 'En startside med flisene du velger';
  @override
  String get featureAboutWidgets =>
      'Oppgavene og notatene dine på telefonens startskjerm';
  @override
  String get featureOffSearch => 'Av: ingen søkeskjerm eller søkekommandoer';
  @override
  String get featureOffQuickNote => 'Av: delt tekst går til Importer i stedet';
  @override
  String get featureOffTemplates =>
      'Av: nye notater og dagboksoppføringer starter med standardinnholdet';
  @override
  String get featureOffCapture =>
      'Av: ingen sidefangst; lenker forblir vanlige lenker';
  @override
  String get featureOffTodo =>
      'Av: todo.txt forblir en vanlig fil; ingen påminnelser';
  @override
  String get featureOffJournal => 'Av: oppføringer forblir vanlige notater';
  @override
  String get featureOffCalendar =>
      'Av: calendar.txt forblir en vanlig fil; ingen påminnelser om hendelser';
  @override
  String get featureOffKind => 'Av: de åpnes som vanlige notater';
  @override
  String get featureOffTranscription =>
      'Av: ingen transkripsjonshandling; lydnotater kan fortsatt tas opp og '
      'spilles av';
  @override
  String get featureOffReaders => 'Av: de åpnes i systemets app';
  @override
  String get featureOffAnnotations =>
      'Av: ingen markeringer eller tegn; notatene som allerede er laget, blir';
  @override
  String get featureOffOcr =>
      'Av: ingen skanning; teksten som allerede er lest, blir';
  @override
  String get featureOffHome => 'Av: ingen Hjem-skjerm eller fliser';
  @override
  String get featureOffWidgets => 'Av: widgeter viser at dette er slått av';
  @override
  String get featuresIntroTitle => 'Velg hva dette biblioteket bruker';
  @override
  String get featuresIntroBody =>
      'Niman lar deg nå velge hva dette biblioteket bruker. Alt er på; slå av '
      'det du ikke trenger. Du kan endre det senere i Innstillinger → '
      'Funksjoner.';
  @override
  String get featuresIntroDone => 'Ferdig';
  @override
  String get featuresCreatedTitle => 'Hva skal dette biblioteket brukes til?';
  @override
  String get featuresCreatedBody =>
      'Velg en start. Den stiller bare inn bryterne nedenfor; du kan skifte '
      'hver av dem, nå eller senere i Innstillinger → Funksjoner.';
  @override
  String get featuresShowIntroTitle => 'Vis denne introduksjonen igjen';
  @override
  String get featuresShowIntroBody =>
      'Kortet som forklarer denne skjermen. Det endrer ingen bryter.';
  @override
  String get featuresShowIntroAction => 'Vis';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 påminnelse avbrutt' : '$count påminnelser avbrutt';
  @override
  String get navigationStart => 'Åpner på';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden er skjult: appen åpner på $start.';

  @override
  String get newSlidesTitle => 'Ny presentasjon';

  @override
  String get newSlidesDefault => 'Min presentasjon';

  @override
  String get showSlidesTooltip => 'Vis lysbilder';

  @override
  String get slidesPresent => 'Presenter';

  @override
  String get slidesPresenterView => 'Presentatørvisning';

  @override
  String get slidesMarkdownPreview => 'Markdown-forhåndsvisning';

  @override
  String get slidesExportPdf => 'Eksporter lysbilder som PDF';

  @override
  String get slidesSpeakerNotes => 'Talernotater';

  @override
  String get slidesOverview => 'Oversikt';

  @override
  String get slidesNotes => 'Notater';

  @override
  String get slidesExit => 'Avslutt';

  @override
  String get slidesPrevious => 'Forrige';

  @override
  String get slidesNext => 'Neste';

  @override
  String get slidesNow => 'Nå';

  @override
  String get slidesElapsed => 'Medgått';

  @override
  String get slidesSlideOnly => 'Bare lysbilde';

  @override
  String get slidesPause => 'Pause';

  @override
  String get slidesRestart => 'Start på nytt';

  @override
  String get slidesSwipeToExit => 'Sveip ned for å avslutte';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Krever en åpen presentasjon';

  @override
  String get slidesTemplateSecond => 'Andre lysbilde';

  @override
  String get slidesTemplatePoint => 'Et punkt';

  @override
  String get slidesTemplateNote => 'hva du skal si her — bare du ser det.';

  @override
  String get tabHome => 'Hjem';

  @override
  String get homeTileActions => 'Handlinger';

  @override
  String get homeTileJournalToday => 'Dagens dagbok';

  @override
  String get homeTileTasksDue => 'Oppgaver med frist';

  @override
  String get homeTileRecent => 'Nylig endret';
  @override
  String get homeTileContinueReading => 'Fortsett å lese';

  @override
  String get homeTilePinned => 'Festet';

  @override
  String get homeTileJournalCalendar => 'Dagbokkalender';

  @override
  String get homeTileTopTags => 'Mest brukte tagger';

  @override
  String get homeTileRandomNote => 'Tilfeldig notat';

  @override
  String get homeTileSearch => 'Lagret søk';

  @override
  String get homeJournalEmpty => 'Ingenting skrevet i dag ennå.';

  @override
  String get homeJournalWrite => 'Skriv dagens innlegg';

  @override
  String get homeTasksEmpty => 'Ingen åpne oppgaver.';
  @override
  String get homeTileEventsToday => 'Dagens hendelser';
  @override
  String get homeEventsEmpty => 'Ingen hendelser i dag';

  @override
  String get homeNotesEmpty => 'Ingen notater ennå.';
  @override
  String get homeReadingEmpty =>
      'Ingen bok, tegneserie eller PDF er påbegynt ennå.';

  @override
  String get homePinnedEmpty => 'Fest et notat, så vises det her.';

  @override
  String get homeTagsEmpty => 'Ingen tagger ennå.';

  @override
  String get homeSearchEmpty => 'Ingen treff.';

  @override
  String get homeSearchNoQuery => 'Ingen søk ennå.';

  @override
  String get homeRandomAnother => 'En annen';

  @override
  String get homeEdit => 'Rediger hjem';

  @override
  String get homeEditDone => 'Ferdig';

  @override
  String get homeReset => 'Tilbakestill';

  @override
  String get homeResetTitle => 'Tilbakestille hjem?';

  @override
  String get homeResetBody => 'Alle felt går tilbake til standard hjem.';

  @override
  String get homeUseLibraryTitle => 'Bruke bibliotekets hjem?';

  @override
  String get homeUseLibraryBody =>
      'Denne enhetens eget hjem forkastes, og bibliotekets vises her igjen.';

  @override
  String get homeUseLibraryConfirm => 'Forkast';

  @override
  String get homeAddTiles => 'Legg til felt';

  @override
  String get homeHiddenTiles => 'Skjult';

  @override
  String get homeTileOnHome => 'På hjem';

  @override
  String get homeTileHide => 'Skjul';

  @override
  String get homeTileShow => 'Vis';

  @override
  String get homeTileMove => 'Flytt og endre størrelse';

  @override
  String get homeMoveLeft => 'Flytt til venstre';

  @override
  String get homeMoveRight => 'Flytt til høyre';

  @override
  String get homeMoveUp => 'Flytt opp';

  @override
  String get homeMoveDown => 'Flytt ned';

  @override
  String get homeWider => 'Bredere';

  @override
  String get homeNarrower => 'Smalere';

  @override
  String get homeTaller => 'Høyere';

  @override
  String get homeShorter => 'Lavere';

  @override
  String get homeTileSettings => 'Feltinnstillinger';

  @override
  String get homeSearchName => 'Navn';

  @override
  String get homeSearchQuery => 'Søk';

  @override
  String get homeSearchQueryHint => 'Ord, eller nøkkel = verdi';

  @override
  String get homeGridHint =>
      'Dra et felt for å flytte det, og hjørnet for å endre størrelsen.';

  @override
  String get homeColumnHint =>
      'Hold på et felt og dra for å flytte det. Dra i hjørnet for å endre '
      'størrelsen.';

  @override
  String get homeActionAdd => 'Legg til handling';

  @override
  String get homeActionAsk => 'Spør';

  @override
  String get homeActionAskHint => 'Spørres når knappen trykkes';

  @override
  String get homeActionCaptureFolder => 'Mappen for lagrede sider';

  @override
  String get homeActionDefaultFolder => 'Hvor nye notater havner';

  @override
  String get homeActionContext => 'Kontekst';

  @override
  String get homeActionEdit => 'Rediger handling';

  @override
  String get homeActionFieldAdd => 'Legg til felt';

  @override
  String get homeActionFieldKey => 'Frontmatter-nøkkel';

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
  String get homeActionKind => 'Gjør';

  @override
  String get homeActionKindOpenNote => 'Åpne et notat';

  @override
  String get homeActionLabel => 'Etikett';

  @override
  String get homeActionNoNote => 'Ikke noe notat valgt';

  @override
  String get homeActionNote => 'Notat';

  @override
  String get homeActionNoTemplate => 'Ingen: et tomt notat';

  @override
  String get homeActionNoteName => 'Navn';

  @override
  String get homeActionOpenAfter => 'Åpne etter oppretting';

  @override
  String get homeActionProject => 'Prosjekt';

  @override
  String get homeActionTemplate => 'Mal';

  @override
  String homeActionMissing(String path) => '$path er ikke lenger i biblioteket';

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
  String flashcardsDueCount(int count) => '$count å repetere';
  @override
  String flashcardsNewCount(int count) => '$count nye';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kort' : '$count kort';
  @override
  String flashcardsStudyCount(int count) => 'Studer $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Studer 1 kort' : 'Studer $count kort';
  @override
  String get flashcardsStudyDeck => 'Studer denne kortstokken';
  @override
  String get flashcardsAddCard => 'Legg til kort';
  @override
  String get flashcardsQuestion => 'Spørsmål';
  @override
  String get flashcardsAnswer => 'Svar';
  @override
  String get flashcardsNextColumn => 'Neste';
  @override
  String get flashcardsDue => 'Til repetisjon';
  @override
  String get flashcardsNew => 'Nytt';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'om 1 dag' : 'om $count dager';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'om 1 måned' : 'om $count måneder';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'om 1 år' : 'om $count år';
  @override
  String get flashcardsRepeated => 'Gjentatt';
  @override
  String get flashcardsRepeatedTip =>
      'Dette spørsmålet står mer enn én gang i kortstokken';
  @override
  String get flashcardsEmpty => 'Ingen kort ennå';
  @override
  String get flashcardsEditCard => 'Rediger kort';
  @override
  String get highlightCardsAction => 'Lag et kort';
  @override
  String get highlightCardsCommand => 'Lag kort av uthevingene i denne boken…';
  @override
  String get highlightCardsTitle => 'Kort av uthevinger';
  @override
  String get highlightCardsCategory => 'Kortstokkens kategori';
  @override
  String get highlightCardsExisting => 'En eksisterende kortstokk…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Kort laget: $made · fantes fra før: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Det notatet er ikke en kortstokk';
  @override
  String get highlightCardsNone => 'Ingen uthevinger å lage kort av';
  @override
  String get flashcardsSuspend => 'Sett kortet på pause';
  @override
  String get flashcardsResume => 'Gjenoppta kortet';
  @override
  String get flashcardsBury => 'Utsett til i morgen';
  @override
  String get flashcardsSuspended => 'På pause';
  @override
  String get flashcardsBuried => 'Utsatt';
  @override
  String get flashcardsLeech => 'Vanskelig';
  @override
  String get flashcardsSentence => 'Setning';
  @override
  String get flashcardsEditNote =>
      'Fremdriften beholdes så lenge spørsmålet er det samme. Niman '
      'skriver om dette kortet i notatet.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 tabellrad' : '$count tabellrader';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-linje' : '$count ::-linjer';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 hullsetning' : '$count hullsetninger';
  @override
  String get flashcardsEditMarkdown => 'Rediger som Markdown';
  @override
  String get flashcardsColumnsTitle => 'Spørsmåls- og svarkolonner';
  @override
  String get flashcardsQuestionColumn => 'Spørsmålskolonne';
  @override
  String get flashcardsAnswerColumn => 'Svarkolonne';
  @override
  String get flashcardsColumnsNone =>
      'Ingen tabell i dette notatet har mer enn to kolonner.';
  @override
  String get flashcardsResetAction =>
      'Nullstill repetisjonen av denne kortstokken';
  @override
  String get flashcardsResetTitle => 'Nullstille repetisjonen?';
  @override
  String get flashcardsResetBody =>
      'Hvert kort i kortstokken blir nytt igjen. Notatet endres ikke.';
  @override
  String get flashcardsResetConfirm => 'Nullstill';
  @override
  String get commandNeedFlashcardNote => 'Krever et åpent flashcard-notat';

  @override
  String get flashcardsCardsLabel => 'Kort';
  @override
  String get flashcardsShowAnswer => 'Vis svar';
  @override
  String get flashcardsGradeAgain => 'Igjen';
  @override
  String get flashcardsGradeHard => 'Vanskelig';
  @override
  String get flashcardsGradeGood => 'Bra';
  @override
  String get flashcardsGradeEasy => 'Lett';
  @override
  String get flashcardsToday => 'i dag';
  @override
  String get flashcardsTomorrow => 'i morgen';
  @override
  String flashcardsReviewTitle(String deck) => 'Studer · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count igjen';
  @override
  String get flashcardsDoneToday => 'Ferdig for i dag';
  @override
  String flashcardsReviewedCount(int count) => '$count repetert';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Neste: $when';
  @override
  String get flashcardsNothingScheduled => 'Ingen kort planlagt';
  @override
  String get flashcardsNextDeck => 'Neste kortstokk';
  @override
  String get flashcardsBackToDeck => 'Tilbake til kortstokken';
  @override
  String get flashcardsEndReview => 'Avslutt repetisjonen';
  @override
  String get tabStudy => 'Studer';
  @override
  String get studyEmpty => 'Ingen kortstokker ennå';
  @override
  String get studyEmptyHint => 'Et notat med type: flashcard er en kortstokk.';
  @override
  String get studyStatsTitle => 'Statistikk';
  @override
  String get studyStatsForecast => 'Til repetisjon de neste 14 dagene';
  @override
  String get studyStatsReviewed => 'Kort sist repetert de siste 14 dagene';
  @override
  String studyStatsRetention(int percent) => 'Husket: $percent%';
  @override
  String studyStatsStreak(int days) => 'Rekke i dager: $days';
  @override
  String get studyStatsToday => 'I dag';
  @override
  String get statisticsWeek => 'Uke';
  @override
  String get statisticsMonth => 'Måned';
  @override
  String get statisticsYear => 'År';
  @override
  String get statisticsTasks => 'Oppgaver utført';
  @override
  String get statisticsJournal => 'Dagbokdager';
  @override
  String get statisticsBooks => 'Bøker lest ferdig';
  @override
  String get statisticsReading => 'Lesetid';
  @override
  String get statisticsStudy => 'Studietid';
  @override
  String get statisticsCards => 'Kort repetert';
  @override
  String get statisticsWords => 'Ord skrevet';
  @override
  String get statisticsNotes => 'Notater opprettet';
  @override
  String statisticsSince(String date) => 'siden $date';
  @override
  String statisticsHours(int hours) => '$hours t';
  @override
  String get statisticsFromFiles =>
      'Oppgaver, dagbokdager og ferdigleste bøker telles fra filene '
      'dine, så langt tilbake som de går.';
  @override
  String get statisticsFromRecord =>
      'De andre tallene telles fra dagen registreringen ble slått på.';
  @override
  String get statisticsNothing => 'Ingenting denne dagen';
  @override
  String statisticsActiveDays(int days) => 'Aktive dager: $days';
  @override
  String get statisticsLess => 'Mindre';
  @override
  String get statisticsMore => 'Mer';
  @override
  String get statisticsRecorded => 'Hva som registreres';
  @override
  String get statisticsAskTitle =>
      'Registrere aktiviteten din i dette biblioteket?';
  @override
  String get statisticsAskBody =>
      'Niman teller allerede oppgaver, dagbokdager og ferdigleste '
      'bøker fra filene dine. Dette kan først telles fra nå av:';
  @override
  String get statisticsReadingHint =>
      'Minutter per dag, i bøker, PDF-er og tegneserier';
  @override
  String get statisticsStudyHint => 'Minutter og kort per dag';
  @override
  String get statisticsWordsHint =>
      'Skrevne ord og opprettede notater per dag, for alle notater';
  @override
  String get statisticsAskPrivacy =>
      'Bare daglige totaler lagres, i bibliotekets egen mappe: ingen '
      'titler, ingen tekst. De synkroniseres med biblioteket. I et '
      'delt bibliotek er de alles til sammen, uten navn.';
  @override
  String get statisticsRecord => 'Registrer';
  @override
  String get statisticsPrevious => 'Forrige periode';
  @override
  String get statisticsNext => 'Neste periode';
  @override
  String get homeTileActivity => 'Aktivitet';
  @override
  String get statisticsThisWeek => 'Denne uken';
  @override
  String get studyStatsRecorded => 'Kort repetert de siste 14 dagene';
  @override
  String get statisticsGoals => 'Mål';
  @override
  String get statisticsGoalsHint =>
      'Vises på siden Statistikk og på flisen Aktivitet. Ingen varsler';
  @override
  String get statisticsGoalBooks => 'Bøker på et år';
  @override
  String get statisticsGoalMinutes => 'Leseminutter per dag';
  @override
  String statisticsBooksIn(String year) => 'Bøker i $year';
  @override
  String get statisticsReadToday => 'Lest i dag';
  @override
  String statisticsOf(String done, String goal) => '$done av $goal';
  @override
  String get statisticsGoalNeedsReading => 'Krever at lesetid registreres';
  @override
  String get featureAboutStatistics =>
      'Utførte oppgaver, dagbokdager, ferdigleste bøker, og tiden og '
      'ordene du lar den telle';
  @override
  String get featureOffStatistics =>
      'Av: ingen side, og ingenting registreres. Det som er '
      'registrert, blir værende';
  @override
  String get settingsWordsStatistics =>
      'aktivitet, sporing, lesetid, ord, personvern';
  @override
  String get settingsNewCardsPerDay => 'Nye kort per dag';
  @override
  String get settingsNewCardsPerDayHint =>
      'Per kortstokk. 0 viser ingen nye kort.';
  @override
  String get settingsSuspendLeeches => 'Sett vanskelige kort på pause';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Et kort du har glemt $lapses ganger, dukker ikke opp lenger.';
  @override
  String get settingsStudyStartOver => 'Begynn på nytt';
  @override
  String get settingsResetAllReviews => 'Nullstill all repetisjon';
  @override
  String get resetAllReviewsTitle => 'Nullstille all repetisjon?';
  @override
  String get resetAllReviewsBody =>
      'Hvert kort i hver kortstokk blir nytt igjen. Ingen notater endres.';
  @override
  String get makeFlashcardsTitle => 'Lag flashcards';
  @override
  String get makeFlashcardsDeck => 'Kortstokk';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorier skilt med /. Tomt: Ingen kategori.';
  @override
  String get makeFlashcardsWrites => 'Skrives i frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Lag 1 kort' : 'Lag $count kort';
  @override
  String get makeFlashcardsNone =>
      'Dette notatet har ingen tabell, :: linje eller utheving å lage kort av.';
  @override
  String get commandNeedPlainNote => 'Krever et åpent notat uten type';
  @override
  String get commandNeedEditorOpen => 'Krever et notat åpnet i editoren';
  @override
  String get studyNothingToday => 'Ingenting å studere i dag';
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
  String get featureAboutWhiteboards => 'En fri flate av kort og piler';
  @override
  String get featureNameProjects => 'Prosjekter';
  @override
  String get featureAboutProjects =>
      'Romaner og annet arbeid, med egne slags notater';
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
  String get novelEvent => 'Hendelse';
  @override
  String get newProjectTitle => 'Nytt prosjekt';
  @override
  String get projectMakeFolder => 'Gjør denne mappen til et prosjekt';
  @override
  String get projectFolderTaken => 'Det finnes allerede noe med det navnet her';
  @override
  String get projectTypeEmpty => 'Tomt';
  @override
  String get projectTypeEmptyAbout => 'Et prosjektnotat og ingenting annet';
  @override
  String get projectTypeNovelAbout =>
      'Scener, personer, steder, hendelser og et manuskript';
  @override
  String get courseType => 'Kurs';
  @override
  String get projectTypeCourseAbout =>
      'Leksjoner, oppgaver, emner og materiell';
  @override
  String get researchType => 'Forskning';
  @override
  String get projectTypeResearchAbout =>
      'Spørsmål, kilder, eksperimenter og utkast';
  @override
  String get thesisType => 'Avhandling';
  @override
  String get projectTypeThesisAbout =>
      'Spørsmål, kilder, eksperimenter og et manuskript';
  @override
  String get softwareType => 'Programvare';
  @override
  String get projectTypeSoftwareAbout =>
      'Beslutninger, versjoner, arbeid og problemer';
  @override
  String get softwareBody => 'Hva programmet gjør, og for hvem.';
  @override
  String get softwareDecision => 'Beslutning';
  @override
  String get softwareDecisions => 'Beslutninger';
  @override
  String get softwareVersions => 'Versjoner';
  @override
  String get softwareWork => 'Oppgave';
  @override
  String get softwareWorks => 'Arbeid';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Problemer';
  @override
  String get softwareTaken => 'Tatt den';
  @override
  String get softwareWhy => 'Hvorfor';
  @override
  String get softwareProposed => 'Foreslått';
  @override
  String get softwareInForce => 'Gjeldende';
  @override
  String get softwareSuperseded => 'Utdatert';
  @override
  String get softwareReplaces => 'Erstatter';
  @override
  String get softwareReleaseDay => 'Utgivelsesdag';
  @override
  String get softwarePlanned => 'Planlagt';
  @override
  String get softwareReleased => 'Utgitt';
  @override
  String get softwareSeverity => 'Alvor';
  @override
  String get softwareSevere => 'Alvorlig';
  @override
  String get softwareMedium => 'Middels';
  @override
  String get softwareMinor => 'Lett';
  @override
  String get softwareOpen => 'Åpent';
  @override
  String get softwareSolved => 'Løst';
  @override
  String get softwareRejected => 'Forkastede alternativer';
  @override
  String get softwareNews => 'Nyheter';
  @override
  String get softwareRepeat => 'Slik gjentas det';
  @override
  String get softwareCause => 'Årsak';
  @override
  String get softwareOpenProblems => 'Åpne problemer';
  @override
  String get softwareDecided => 'Gjeldende beslutninger';
  @override
  String get softwareUnexplained => 'Beslutninger uten et hvorfor';
  @override
  String get researchBody => 'Hva du vil finne ut, og hvorfor.';
  @override
  String get researchQuestions => 'Alle spørsmål';
  @override
  String get researchSource => 'Kilde';
  @override
  String get researchSources => 'Kilder';
  @override
  String get researchExperiment => 'Eksperiment';
  @override
  String get researchExperiments => 'Eksperimenter';
  @override
  String get researchDraft => 'Utkast';
  @override
  String get researchDrafts => 'Alle utkast';
  @override
  String get researchOpen => 'Åpent';
  @override
  String get researchPartly => 'Delvis';
  @override
  String get researchSettled => 'Avklart';
  @override
  String get researchAnswer => 'Svar så langt';
  @override
  String get researchAgainst => 'Motsier';
  @override
  String get researchToRead => 'Å lese';
  @override
  String get researchRead => 'Lest';
  @override
  String get researchStart => 'Start';
  @override
  String get researchEnd => 'Slutt';
  @override
  String get researchToPrepare => 'Å forberede';
  @override
  String get researchConcluded => 'Avsluttet';
  @override
  String get researchResult => 'Resultat';
  @override
  String get researchCited => 'Siterte kilder';
  @override
  String get researchToWrite => 'Å skrive';
  @override
  String get researchWriting => 'Skrives';
  @override
  String get researchRevising => 'Revideres';
  @override
  String get researchFinished => 'Ferdig';
  @override
  String get researchMethod => 'Metode';
  @override
  String get researchObservations => 'Observasjoner';
  @override
  String get researchUnderWay => 'Pågående eksperimenter';
  @override
  String get researchOpposing => 'Motstridende kilder';
  @override
  String get researchUnasked => 'Eksperimenter uten spørsmål';
  @override
  String get courseBody => 'Hva kurset handler om.';
  @override
  String get courseProgress => 'Fremdrift';
  @override
  String get courseNext => 'Neste oppgaver';
  @override
  String get courseReview => 'Å repetere';
  @override
  String get courseLesson => 'Leksjon';
  @override
  String get courseLessons => 'Leksjoner';
  @override
  String get courseAssignment => 'Oppgave';
  @override
  String get courseAssignments => 'Oppgaver';
  @override
  String get courseTopic => 'Emne';
  @override
  String get courseTopics => 'Emner';
  @override
  String get courseMaterial => 'Materiell';
  @override
  String get courseMaterials => 'Materiellet';
  @override
  String get courseDue => 'Frist';
  @override
  String get courseToAttend => 'Å følge';
  @override
  String get courseAttended => 'Fulgt';
  @override
  String get courseReviewed => 'Repetert';
  @override
  String get courseDoing => 'Pågår';
  @override
  String get courseHandedIn => 'Levert';
  @override
  String get courseGrade => 'Karakter';
  @override
  String get courseUnderstood => 'Forstått';
  @override
  String get courseNo => 'Nei';
  @override
  String get coursePartly => 'Delvis';
  @override
  String get courseYes => 'Ja';
  @override
  String get courseNeeds => 'Krever først';
  @override
  String get projectTypeOwnAbout => 'Fra dine egne maler';
  @override
  String get projectWillCreate => 'Dette blir opprettet';
  @override
  String projectWordsOf(int words, int goal) => '$words av $goal ord';
  @override
  String get projectsEmpty => 'Ingen prosjekter ennå';
  @override
  String get projectsEmptyHint =>
      'Et prosjekt holder notatene til ett arbeid samlet: en roman med '
      'scenene, personene og stedene sine';
  @override
  String get projectsFolderTitle => 'Mappe for prosjekter';
  @override
  String get projectsFolderSubtitle => 'Nye prosjekter';
  @override
  String sheetNoTemplate(String kind) =>
      'Prosjekttypen har ingen mal for “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Feltene for denne typen notat kan ikke leses fra malen';
  @override
  String get sheetOpenTemplate => 'Åpne malen';
  @override
  String get manuscriptColumns => 'Kolonner';
  @override
  String get manuscriptList => 'Liste';
  @override
  String get manuscriptOrder => 'Sorter etter';
  @override
  String get manuscriptGroup => 'Grupper etter';
  @override
  String get manuscriptNoGroup => 'Ingen grupper';
  @override
  String get manuscriptChapter => 'Kapittel';
  @override
  String get manuscriptWords => 'Ord';
  @override
  String get manuscriptAddChapter => 'Legg til et kapittel';
  @override
  String get manuscriptChapterHint => 'Kapittelets tittel';
  @override
  String get manuscriptDeleteChapter => 'Slett kapittel';
  @override
  String get manuscriptTakeOut => 'Ta ut av boken';
  @override
  String get manuscriptNotPlaced => 'Ikke plassert';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notater i prosjektet som ingen kapitler nevner';
  @override
  String get showManuscriptTooltip => 'Vis manuskriptet';
  @override
  String get whiteboardFromProject => 'Fra prosjektet';
  @override
  String get whiteboardOnlyAbsent => 'Bare det som ikke er her';
  @override
  String get whiteboardTurnInto => 'Gjør om til';
  @override
  String get whiteboardPlainNote => 'Vanlig notat';
  @override
  String get whiteboardLayOutScenes => 'Legg ut etter kapittel';
  @override
  String get overviewLast => 'Fortsett herfra';
  @override
  String get overviewChecks => 'Må ordnes';
  @override
  String get overviewCustomise => 'Tilpass';
  @override
  String get overviewAddPanel => 'Legg til et panel';
  @override
  String get overviewFromNotes => 'Fra prosjektets notater';
  @override
  String get overviewFromScratch => 'Fra bunnen av';
  @override
  String get overviewOwnView => 'Din egen visning';
  @override
  String get overviewOwnText => 'En tekst';
  @override
  String get overviewPresent => 'Er der allerede';
  @override
  String get overviewStandard => 'Tilbake til standarden';
  @override
  String get overviewHalf => 'Halv bredde';
  @override
  String get overviewFull => 'Hele bredden';
  @override
  String get viewEdit => 'Rediger visning';
  @override
  String get viewInsert => 'Visning av notatene';
  @override
  String get viewHow => 'Hvordan de vises';
  @override
  String get viewParts => 'Ferdige deler';
  @override
  String get viewCounts => 'Antall';
  @override
  String get viewHintTable =>
      'En rad for hvert notat, en kolonne for hver egenskap';
  @override
  String get viewHintCards =>
      'Et kort for hvert notat, med bildet hvis det har et';
  @override
  String get viewHintColumns =>
      'En tavle: et kort flyttet til en annen kolonne endrer notatet sitt';
  @override
  String get viewHintCounts => 'Hvor mange notater som har hver verdi';
  @override
  String get viewHintProgress => 'Ordene som er skrevet, mot målet';
  @override
  String get viewHintProjects => 'Prosjektene som er en del av det';
  @override
  String get viewHintChapters => 'Kapitlene, med ordene sine';
  @override
  String get viewHintTimeline => 'Det som skjer, i den rekkefølgen det skjer';
  @override
  String get viewHintChecks => 'Det som gjenstår å ordne';
  @override
  String get viewWhich => 'Hvilke notater';
  @override
  String get viewWhichHint =>
      'Én type eller flere; uten valg, notater av alle typer';
  @override
  String get viewAddCondition => 'Legg til en betingelse';
  @override
  String get viewIs => 'er';
  @override
  String get viewIsNot => 'er ikke';
  @override
  String get viewHas => 'finnes';
  @override
  String get viewLacks => 'mangler';
  @override
  String get viewRest => 'Andre ord å søke etter';
  @override
  String get viewRestHint =>
      'Som i søkefeltet: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Hvor det skal søkes';
  @override
  String get viewHere => 'Dette prosjektet';
  @override
  String get viewEverywhere => 'Hele biblioteket';
  @override
  String get viewSees => 'Hva som vises av hvert notat';
  @override
  String get viewSeesHint => 'I denne rekkefølgen; dra for å flytte';
  @override
  String get viewOrder => 'Grupper og sorter';
  @override
  String get viewNoGroup => 'Ingen grupper';
  @override
  String get viewNoSort => 'Slik søket finner dem';
  @override
  String get viewMost => 'Høyst';
  @override
  String get viewGroupHint =>
      'Én overskrift, kolonne eller antall for hver verdi';
  @override
  String get viewShowText => 'Vis teksten i notatet';
  @override
  String get viewFix => 'Rett med redigeringen';
  @override
  String get formatPanelNoView =>
      'Utenfor et bibliotek er det ingen notater å vise';
  @override
  String get viewNoProject => 'Dette notatet er ikke i et prosjekt.';
  @override
  String get projectTypesTitle => 'Prosjekttyper';
  @override
  String get projectTypesAbout =>
      'Notater som allerede er skrevet, blir ikke skrevet om: en egenskap '
      'fjernet her blir værende i dem.';
  @override
  String get projectOverview => 'Oversikt';
  @override
  String get typeOverviewAbout =>
      'Hvert nytt prosjekt av denne typen begynner med disse panelene. '
      'Prosjektene som finnes, forblir som de er.';
  @override
  String get typeOverviewNotesOf => 'Med notatene fra';
  @override
  String get kindNewAbout =>
      'En notattype har sine egne egenskaper, slik en scene har status. Dem '
      'legger du til etterpå.';
  @override
  String get kindOne => 'Ett heter';
  @override
  String get kindOneHint => 'Navnet på knappen som lager et.';
  @override
  String get kindMany => 'Flere heter';
  @override
  String get kindManyHint => 'Navnet på mappen og panelet deres.';
  @override
  String get kindInOverview => 'Vis dem i oversikten';
  @override
  String get kindInOverviewHint => 'Et panel i nye prosjekter av denne typen.';
  @override
  String get kindInProjects => 'Også i prosjektene du allerede har';
  @override
  String get kindInProjectsHint => 'Panelet kommer sist i oversikten deres.';
  @override
  String get fieldNameHint => 'Det du leser på notatets ark.';
  @override
  String get fieldTextHint => 'Noen ord, slik du skriver dem.';
  @override
  String get fieldNumberHint => 'Et tall, til å sammenligne og sortere.';
  @override
  String get fieldDateHint => 'En dag i kalenderen.';
  @override
  String get fieldStoryDateHint => 'En dag i historien, i dens egen kalender.';
  @override
  String get fieldBooleanHint => 'Ja eller nei, med en boks å krysse av.';
  @override
  String get fieldPictureHint => 'Et bilde fra biblioteket, vist på arket.';
  @override
  String get fieldFileHint => 'En fil fra biblioteket, åpnet fra arket.';
  @override
  String get fieldChoiceHint =>
      'For en status, en rolle, en prioritet: verdier som alltid er like, til '
      'å telle og sette i kolonner.';
  @override
  String get fieldLinkHint => 'Et annet notat, ett trykk unna.';
  @override
  String get fieldLinksHint => 'Flere notater, hvert ett trykk unna.';
  @override
  String get fieldChoicesHint =>
      'Kolonner og tellinger følger denne rekkefølgen.';
  @override
  String get fieldChoiceAdd => 'Legg til en verdi';
  @override
  String get fieldListHint => 'Ved siden av tittelen, i listen over notater.';
  @override
  String get fieldTimelineHint => 'På kortet for sin dag: det trenger en dato.';
  @override
  String get fieldWhiteboardHint =>
      'Under tittelen, når notatet er på en tavle.';
  @override
  String get fieldSheetHint => 'På notatets ark vises den alltid.';
  @override
  String get fieldExample => 'Slik ser det ut i notatet';
  @override
  String get fieldWritten => 'Slik er det skrevet i notatet';
  @override
  String get typeIntro => 'Hva er en prosjekttype?';
  @override
  String get typeIntroOverview => 'Panelene et nytt prosjekt åpnes med.';
  @override
  String get typeIntroKinds => 'Notattyper';
  @override
  String get typeIntroKindsHint => 'Scener, figurer, steder: de du trenger.';
  @override
  String get typeIntroFieldsHint =>
      'Det du skriver ned om hver, og hvor det vises.';
  @override
  String get guideOpen => 'Åpne veiledningen';
  @override
  String get projectKindAdd => 'Legg til en type notat';
  @override
  String get projectTypeNews => 'Nytt i appens type';
  @override
  String get projectTypeNewsAbout =>
      'Denne typen er en kopi. Det avkryssede legges til, og ingenting annet '
      'endres.';
  @override
  String get fieldStoryDate => 'dato i historien';
  @override
  String get fieldPicture => 'bilde';
  @override
  String get fieldFile => 'fil';
  @override
  String get fileFromDevice => 'Fra denne enheten…';
  @override
  String get fieldChoice => 'valg';
  @override
  String get fieldLink => 'lenke til et notat';
  @override
  String get fieldLinks => 'lenker til notater';
  @override
  String get fieldChoices => 'Verdier, én per linje';
  @override
  String get fieldLinkAny => 'Ethvert notat';
  @override
  String get fieldShownIn => 'Vises også i';
  @override
  String get fieldRenameNotes => 'Gi den nytt navn i notatene også?';
  @override
  String get projectPartOf => 'Del av';
  @override
  String get overviewMisplaced =>
      'Del av seg selv, eller av et prosjekt som ikke finnes';
  @override
  String get overviewLoose => 'Notater utenfor kapitlene';
  @override
  String get overviewAlone => 'Figurer uten scene';
  @override
  String get manuscriptSceneTitles => 'Notattitler';
  @override
  String get manuscriptGone => 'Notater som ikke finnes lenger';
  @override
  String get storyRealCalendar => 'Virkelig kalender';
  @override
  String get storyNewCalendar => 'Ny kalender';
  @override
  String get storyMainCalendar => 'Hovedkalender';
  @override
  String get storyMakeMain => 'Gjør den til hovedkalender';
  @override
  String get storyOtherCalendar =>
      'En måte å lese og skrive en dato på: notatene beholder '
      'hovedkalenderens.';
  @override
  String get storyMonths => 'Måneder';
  @override
  String get storyAddMonth => 'Legg til en måned';
  @override
  String get storyMonthBroken => 'Antall dager mangler';
  @override
  String get storyDays => 'Dager';
  @override
  String get storyLeapDays => 'Skuddager';
  @override
  String get storyLeapEvery => 'Hvert hvor mange år';
  @override
  String get storyWeek => 'Ukedager';
  @override
  String get storyEra => 'Etter året';
  @override
  String get storyEraBefore => 'Før det første året';
  @override
  String get storyFirstDay => 'Den første dagen faller på';
  @override
  String get storySharedDay => 'Oppgi en felles dag';
  @override
  String get storySameDays => 'De samme dagene i begge';
  @override
  String get storyTime => 'Tid';
  @override
  String get storyOutside => 'Datoer kalenderen ikke har';
  @override
  String get storyDatesMoved => 'Disse datoene ville betydd en annen dag';
  @override
  String get storyDatesLeave => 'La datoene være';
  @override
  String get storyDatesMove => 'Flytt datoene';
  @override
  String get timelineTitle => 'Tidslinje';
  @override
  String get timelineChronology => 'Kronologi';
  @override
  String get timelinePlot => 'Plott';
  @override
  String get timelineCompact => 'Kompakt';
  @override
  String get timelineToScale => 'I skala';
  @override
  String get timelineOutOfOrder => 'Fortalt utenfor rekkefølgen';
  @override
  String get timelineNoDate => 'Uten dato';
  @override
  String get timelineAbout =>
      'Gi et notat en dato, så er det her i den rekkefølgen ting skjer.';
  @override
  String get timelineChanged => 'Ikke utført: notatet er endret. Prøv igjen.';
  @override
  String get timelineBoth => 'Kronologi og plott';
  @override
  String get timelinePresent => 'Til stede';
  @override
  String get timelineTwice => 'I to scener samtidig';
  @override
  String get timelineSetTime => 'Angi et klokkeslett';
  @override
  String get timelineRows => 'Rader…';
  @override
  String get timelineAllRows => 'Alle';
  @override
  String get novelUntil => 'Til';
  @override
  String get novelWhen => 'Når';
  @override
  String get novelPov => 'Synsvinkel';
  @override
  String get novelStatus => 'Status';
  @override
  String get novelPortrait => 'Portrett';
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
  String get novelFears => 'Frykter';
  @override
  String get novelTies => 'Bånd';
  @override
  String get novelPicture => 'Bilde';
  @override
  String get novelIdea => 'Idé';
  @override
  String get novelDraft => 'Utkast';
  @override
  String get novelRevision => 'Revisjon';
  @override
  String get novelDone => 'Ferdig';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Alliert';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Måte å snakke på';
  @override
  String get novelChanges => 'Hva som endrer seg';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” trenger innstillingene sine under seg, for eksempel label: Navn';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'ukjent felttype “$name”; typene er: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'ukjent innstilling “$name”; et felt har: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: trenger en liste, for eksempel [a, b]';
  @override
  String get newWhiteboardHere => 'Ny whiteboard her';
  @override
  String get newWhiteboardTitle => 'Ny whiteboard';
  @override
  String get newWhiteboardDefault => 'Min whiteboard';
  @override
  String get whiteboardChangedSize => 'Størrelse endret';
  @override
  String get whiteboardChangedText => 'Tekst endret';
  @override
  String get whiteboardChangedColor => 'Farge endret';
  @override
  String get whiteboardChangedName => 'Omdøpt';
  @override
  String get whiteboardChangedFile => 'En annen fil';
  @override
  String get whiteboardChangedPart => 'En annen del av filen';
  @override
  String get whiteboardChangedAddress => 'En annen adresse';
  @override
  String get whiteboardChangedBackground => 'Bakgrunn endret';
  @override
  String get whiteboardChangedKind => 'En annen type kort';
  @override
  String get whiteboardChangedOther => 'Andre detaljer endret';
  @override
  String get whiteboardChangedLabel => 'Etikett endret';
  @override
  String get whiteboardChangedCards => 'Mellom andre kort';
  @override
  String get whiteboardChangedEnds => 'Sider eller ender endret';
  @override
  String get whiteboardEmpty => 'Denne whiteboarden er tom.';
  @override
  String get whiteboardUnreadable => 'Denne whiteboarden kunne ikke leses.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: en tekst ble endret to steder. Begge er beholdt, side om side.';
  @override
  String get whiteboardChangedOnDisk =>
      'Et annet program endret denne whiteboarden. Den versjonen er beholdt i '
      'historikken.';
  @override
  String get whiteboardSaveFailed =>
      'Denne whiteboarden kunne ikke lagres. Niman prøver igjen.';
  @override
  String get whiteboardGone =>
      'Denne whiteboarden er ikke lenger på disken. Innholdet beholdes her.';
  @override
  String get whiteboardSaveAgain => 'Lagre på nytt';
  @override
  String get whiteboardAddText => 'Legg til tekstkort';
  @override
  String get whiteboardFit => 'Tilpass til skjermen';
  @override
  String get whiteboardCards => 'Kort';
  @override
  String get whiteboardArrows => 'Piler';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kortet er tekst igjen; notatet blir i biblioteket.';
  @override
  String get whiteboardIdTwice =>
      'Ikke endret: et annet kort eller en annen pil i filen har samme id.';
  @override
  String get whiteboardOutsideGroups => 'Utenfor gruppene';
  @override
  String get whiteboardNoteMissing => 'Fant ikke notatet';
  @override
  String get whiteboardLookFor => 'Finn det';
  @override
  String whiteboardInGroup(String group) => 'I $group';
  @override
  String whiteboardArrowTo(String names) => 'Pil til $names';
  @override
  String whiteboardArrowFrom(String names) => 'Pil fra $names';
  @override
  String whiteboardArrowBoth(String names) => 'Pil begge veier med $names';
  @override
  String whiteboardArrowLine(String names) => 'Linje til $names';
  @override
  String get whiteboardConnectCard => 'Koble til et annet kort';
  @override
  String get whiteboardMoveToGroup => 'Flytt til en annen gruppe';
  @override
  String get whiteboardAddToGroup => 'Legg til et kort her';
  @override
  String get whiteboardAddHere => 'Legg til midt på skjermen';
  @override
  String get whiteboardAddLibraryNote => 'Notat eller fil fra biblioteket';
  @override
  String get whiteboardAddSystemFile => 'Bilde eller fil';
  @override
  String get whiteboardAddFromLibrary => 'Legg til et notat eller en fil';
  @override
  String get whiteboardFindFile => 'Søk i notater og filer';
  @override
  String get whiteboardAlreadyHere => 'Allerede på denne whiteboarden';
  @override
  String get whiteboardEditText => 'Rediger teksten';
  @override
  String get whiteboardFileMissing => 'Fant ikke filen';
  @override
  String get whiteboardKindText => 'Tekst';
  @override
  String get whiteboardKindNote => 'Notat';
  @override
  String get whiteboardKindPicture => 'Bilde';
  @override
  String get whiteboardKindBook => 'Bok';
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
  String get whiteboardKindPage => 'Nettside';
  @override
  String get whiteboardKindGroup => 'Gruppe';
  @override
  String get whiteboardKindOther => 'Kort';
  @override
  String get whiteboardEmptyText => 'Tom tekst';
  @override
  String get whiteboardUnnamedGroup => 'Gruppe uten navn';
  @override
  String get whiteboardOpenAddressTitle => 'Åpne med en annen app?';
  @override
  String get whiteboardOpenAddressBody =>
      'Denne adressen er ikke en nettside. En annen app åpner den:';
  @override
  String get whiteboardConnectPrompt => 'Trykk på kortet den fører til';
  @override
  String get whiteboardAddCard => 'Legg til';
  @override
  String get whiteboardGroupName => 'Navn på gruppen';
  @override
  String get whiteboardArrowLabel => 'Etikett på pilen';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Pil fra «$from» til «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Spiss i starten';
  @override
  String get whiteboardArrowHeadEnd => 'Spiss i slutten';
  @override
  String get whiteboardConnect => 'Koble til';
  @override
  String whiteboardConnectFrom(String name) => 'Fra «$name»';
  @override
  String get whiteboardBringToFront => 'Plasser fremst';
  @override
  String get whiteboardSendToBack => 'Plasser bakerst';
  @override
  String get whiteboardTurnIntoNote => 'Gjør om til et notat';
  @override
  String get whiteboardCopyCards => 'Kopier kortene';
  @override
  String get whiteboardPaste => 'Lim inn';
  @override
  String get whiteboardColorCyan => 'Cyan';
  @override
  String get whiteboardChooseText => 'Velg teksten';
  @override
  String whiteboardTextsTwice(int count) => 'Tekster beholdt to ganger: $count';
  @override
  String whiteboardChosen(int count) => 'Valgt: $count';
  @override
  String get whiteboardFirstText => 'Første tekst';
  @override
  String get whiteboardSecondText => 'Andre tekst';
  @override
  String get whiteboardMergedAlready => 'Allerede flettet';
  @override
  String get whiteboardFromElsewhere => 'Fra et annet sted';
  @override
  String get whiteboardExportPdf => 'Eksporter som PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom til 100 %';
  @override
  String get whiteboardNameNewNote => 'Navn på notatet';
  @override
  String get whiteboardWebAddress => 'Adressen til siden';
  @override
  String get whiteboardSelectionLabel => 'Det som er valgt';
  @override
  String get kanbanColumnTodo => 'Å gjøre';
  @override
  String get kanbanColumnDoing => 'Pågår';
  @override
  String get kanbanColumnDone => 'Ferdig';
  @override
  String get showKanbanTooltip => 'Vis tavlen';
  @override
  String get kanbanAddCard => 'Legg til et kort';
  @override
  String get kanbanAddColumn => 'Legg til en kolonne';
  @override
  String get kanbanCardHint => 'Korttittel';
  @override
  String get kanbanColumnHint => 'Kolonnenavn';
  @override
  String get kanbanCardActions => 'Korthandlinger';
  @override
  String get kanbanColumnActions => 'Kolonnehandlinger';
  @override
  String get kanbanDeleteColumn => 'Slett kolonne';
  @override
  String get kanbanMoveLeft => 'Flytt til venstre';
  @override
  String get kanbanMoveRight => 'Flytt til høyre';
  @override
  String get kanbanMoveUp => 'Flytt opp';
  @override
  String get kanbanMoveDown => 'Flytt ned';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kort $position av $total, kolonne $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Flyttet til $column, plass $position av $total';
  @override
  String get kanbanMoveTo => 'Flytt til…';
  @override
  String get kanbanLongPressHint => 'Trykk lenge på et kort for å flytte det';
  @override
  String get kanbanEmptyColumn => 'Ingen kort i denne kolonnen';
  @override
  String get kanbanEditCard => 'Rediger kort';
  @override
  String get kanbanSetLimit => 'Angi kortgrense…';
  @override
  String get kanbanClearLimit => 'Fjern grensen';
  @override
  String get kanbanLimitHint => 'Høyeste antall kort i kolonnen';
  @override
  String get kanbanCollapseColumn => 'Skjul kolonne';
  @override
  String get kanbanExpandColumn => 'Vis kolonne';
  @override
  String get kanbanUnsorted => 'Uten kolonne';
  @override
  String get kanbanQueryNoColumns =>
      'Legg til en liste columns: i frontmatter for å angi tavlens kolonner.';
  @override
  String kanbanQueryEmpty(String tag) => 'Ingen notater har ennå merket #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Åpne $path';
  @override
  String get tasksForNoteTitle => 'Oppgaver for dette notatet';
  @override
  String get tasksForNoteEmpty => 'Ingen oppgaver lenker til dette notatet';
  @override
  String get tasksForNoteNew => 'Ny oppgave';
  @override
  String get tasksForNoteNewHere => 'Ny oppgave for dette notatet';
  @override
  String get moveToTasks => 'Flytt til oppgaver';
  @override
  String get moveToTasksConfirm => 'Flytt';
  @override
  String get movedToTasksOne => 'Flyttet til oppgaver';
  @override
  String movedToTasks(int n) => 'Flyttet $n til oppgaver';
  @override
  String get moveToTasksHasSubItems => 'Har underpunkter — flytt dem først';
  @override
  String get moveToTasksNeedsItem =>
      'Sett markøren på et punkt med avkrysningsboks';
  @override
  String get moveToTasksSubtitle =>
      'Gjør punkter med avkrysningsboks til '
      'oppgaver og fjerner dem fra notatet';
  @override
  String get todoBlockTitle => 'Oppgaver';
  @override
  String get todoBlockLinkedHere => 'knyttet hit';
  @override
  String todoBlockLinkedTo(String note) => 'knyttet til $note';
  @override
  String todoBlockProject(String name) => 'prosjekt $name';
  @override
  String todoBlockContext(String name) => 'kontekst $name';
  @override
  String todoBlockTag(String name) => 'tagg $name';
  @override
  String viewNot(String what) => 'ikke $what';
  @override
  String viewWith(String what) => 'med $what';
  @override
  String viewWithout(String what) => 'uten $what';
  @override
  String get todoBlockDueOverdue => 'forfalt';
  @override
  String get todoBlockDueToday => 'forfaller i dag';
  @override
  String todoBlockDueWithin(int days) => 'forfaller innen $days dager';
  @override
  String todoBlockDueOn(String date) => 'forfaller $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'forfaller fra $from til $to';
  @override
  String todoBlockPriority(String range) => 'prioritet $range';
  @override
  String get todoBlockDoneOnly => 'utført';
  @override
  String get todoBlockOpenAndDone => 'åpne og utførte';
  @override
  String get todoBlockSortPriority => 'etter prioritet';
  @override
  String get todoBlockSortFile => 'i filens rekkefølge';
  @override
  String todoBlockUnknownKey(String key) => 'Ukjent nøkkel $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Ukjent nøkkel $key — mente du $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Kan ikke lese “$value” for $key. Forventet: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key trenger en verdi';
  @override
  String get todoBlockNoColon => 'Forventet “nøkkel: verdi”';
  @override
  String todoBlockRepeatedKey(String key) => '$key er oppgitt to ganger';
  @override
  String todoBlockLine(int n) => 'Linje $n i blokken';
  @override
  String todoBlockNoNote(String name) => 'Ingen notater passer til $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Flere notater passer til $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'hver dag' : 'hver $n. dag';
  @override
  String recurWeeks(int n) => n == 1 ? 'hver uke' : 'hver $n. uke';
  @override
  String recurMonths(int n) => n == 1 ? 'hver måned' : 'hver $n. måned';
  @override
  String recurYears(int n) => n == 1 ? 'hvert år' : 'hvert $n. år';
  @override
  String recurBusinessDays(int n) => n == 1 ? 'hver ukedag' : 'hver $n. ukedag';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule på $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'siste'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule fra fristen';
  @override
  String get todoRepeat => 'Gjenta';
  @override
  String get todoRepeatNever => 'Aldri';
  @override
  String get todoRepeatCustom => 'Egendefinert…';
  @override
  String get recurEvery => 'Hver';
  @override
  String get recurUnitDays => 'Dager';
  @override
  String get recurUnitWeeks => 'Uker';
  @override
  String get recurUnitMonths => 'Måneder';
  @override
  String get recurUnitYears => 'År';
  @override
  String get recurFromDueDate => 'Fra fristen';
  @override
  String get recurFromCompletion => 'Fra fullføring';

  @override
  String get settingsSectionDictionaries => 'Ordbøker';

  @override
  String get dictionariesIntro =>
      'Betydninger slås opp i ordbøker som ligger på denne enheten, én per '
      'språk. Et oppslag går aldri ut på nett.';

  @override
  String get dictionariesInstalled => 'Installert';

  @override
  String get dictionariesDownload => 'Last ned en ordbok';

  @override
  String get dictionariesSearchHint => 'Søk etter et språk';

  @override
  String get dictionariesNoneInstalled => 'Ingen ordbok er installert ennå.';

  @override
  String get dictionariesUnavailable =>
      'Det finnes ingen ordbøker å laste ned ennå.';

  @override
  String get dictionariesNoMatch => 'Ingen språk samsvarer med søket.';

  @override
  String get dictionariesAllInstalled =>
      'Alle tilgjengelige ordbøker er installert.';

  @override
  String dictionaryDefinitions(String language) => 'Definisjoner: $language';

  @override
  String dictionaryServes(String languages) => 'For $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Slette ordboken for $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Det frigjør $size. Du kan laste den ned igjen.';

  @override
  String get dictionaryUnpacking => 'Pakker ut…';

  @override
  String dictionaryIndexing(int percent) => 'Bygger indeksen… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Kan ikke brukes: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Kunne ikke slette ordboken for $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Språket i en PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'En PDF oppgir ikke hvilket språk den er på: bibliotekets første '
      'rettskrivingsspråk brukes til du endrer det i betydningspanelet. '
      'Valget huskes for den filen.';

  @override
  String get dictionaryNotice =>
      'Ordbøkene ligger i appens datamappe, ikke i biblioteket: de '
      'synkroniseres ikke og er ikke notater. Indeksen til en ordbok bygges '
      'opp igjen av seg selv hvis den slettes.';

  @override
  String get dictionaryLicense =>
      'Tekster fra Wiktionary, CC BY-SA 4.0 og GFDL, hentet ut med '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Indeksen kunne ikke bygges: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Slå opp';

  @override
  String get lookUpSelectWord => 'Merk et ord for å slå det opp';

  @override
  String get lookUpCopy => 'Kopier definisjonen';

  @override
  String get lookUpAnnotate => 'Annoter med definisjonen';

  @override
  String get lookUpLanguageTitle => 'Slå opp i';

  @override
  String get lookUpBack => 'Tilbake til forrige oppslag';

  @override
  String lookUpFromForm(String form) => 'Fra «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Fra «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags av «$lemma»';

  @override
  String lookUpFormOfPlain(String lemma) => 'Form av «$lemma»';

  @override
  String get lookUpForms => 'Former';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Skrives også «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Definisjon på engelsk';

  @override
  String get lookUpDidYouMean => 'Mente du';

  @override
  String get lookUpNearby => 'Oppslag i nærheten';

  @override
  String lookUpNoDefinition(String language) => '$language · ingen definisjon';

  @override
  String lookUpNotFound(String language) =>
      'Ordboken for $language har ingen oppføring for dette, og heller ingen '
      'form det kan avledes fra.';

  @override
  String lookUpNoPack(String language) =>
      'Det finnes ingen ordbok for $language på denne enheten.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Last ned $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'eller bytt språk';

  @override
  String lookUpNoPackOffered(String language) =>
      'Ingen ordbok for $language er tilgjengelig for nedlasting ennå.';

  @override
  String lookUpUnavailable(String language) =>
      'Ordboken for $language kan ikke brukes.';

  @override
  String get lookUpOpenSettings => 'Åpne ordbøkene i Innstillinger';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'substantiv',
    'name': 'egennavn',
    'verb': 'verb',
    'adj': 'adjektiv',
    'adv': 'adverb',
    'pron': 'pronomen',
    'det': 'determinativ',
    'prep': 'preposisjon',
    'postp': 'postposisjon',
    'conj': 'konjunksjon',
    'intj': 'interjeksjon',
    'num': 'tallord',
    'article': 'artikkel',
    'particle': 'partikkel',
    'prefix': 'prefiks',
    'suffix': 'suffiks',
    'phrase': 'frase',
    'proverb': 'ordtak',
    'abbrev': 'forkortelse',
    'contraction': 'sammentrekning',
    'masculine': 'maskulinum',
    'feminine': 'femininum',
    'neuter': 'nøytrum',
    'common': 'felleskjønn',
    'singular': 'entall',
    'plural': 'flertall',
    'dual': 'dual',
    'first-person': 'første person',
    'second-person': 'andre person',
    'third-person': 'tredje person',
    'present': 'presens',
    'past': 'fortid',
    'future': 'futurum',
    'imperfect': 'imperfektum',
    'preterite': 'preteritum',
    'participle': 'partisipp',
    'infinitive': 'infinitiv',
    'gerund': 'gerundium',
    'indicative': 'indikativ',
    'subjunctive': 'konjunktiv',
    'conditional': 'kondisjonalis',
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
  String get shortcutReaderSection => 'Lese bøker og PDF-er';

  @override
  String get diagramBuilderTitleFlowchart => 'Nytt flytdiagram';
  @override
  String get diagramBuilderTitleSequence => 'Nytt sekvensdiagram';
  @override
  String get diagramBuilderTitlePie => 'Nytt kakediagram';
  @override
  String get diagramBuilderTitleMindMap => 'Nytt tankekart';
  @override
  String get diagramBuilderEditTitleMindMap => 'Rediger tankekart';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Tankekart. Emner: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Legg til et emne under dette';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Legg til et emne ved siden av dette';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Slette dette emnet?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Å slette det sletter også emnene under det: $count.';
  @override
  String get diagramBuilderShapePlain => 'Uten omriss';
  @override
  String get diagramBuilderShapeCloud => 'Sky';
  @override
  String get diagramBuilderShapeBang => 'Eksplosjon';
  @override
  String get diagramBuilderTitleGantt => 'Nytt Gantt-diagram';
  @override
  String get diagramBuilderEditTitleGantt => 'Rediger Gantt-diagram';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt-diagram. Oppgaver: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Legg til en oppgave for å se diagrammet.';
  @override
  String get diagramBuilderAddTask => 'Oppgave';
  @override
  String get diagramBuilderAddTaskAfter => 'Legg til en oppgave etter denne';
  @override
  String get diagramBuilderTaskStarts => 'Starter';
  @override
  String get diagramBuilderTaskEnds => 'Slutter';
  @override
  String get diagramBuilderTaskPrevious => 'Når den forrige slutter';
  @override
  String get diagramBuilderTaskOnDate => 'På en dato';
  @override
  String diagramBuilderTaskUntil(String name) => 'Til start av: $name';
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
  String get diagramBuilderTaskProgress => 'Fremdrift';
  @override
  String get diagramBuilderTaskPlanned => 'Planlagt';
  @override
  String get diagramBuilderTaskActive => 'Pågår';
  @override
  String get diagramBuilderTaskDone => 'Ferdig';
  @override
  String get diagramBuilderTaskCritical => 'Kritisk';
  @override
  String get diagramBuilderTaskMilestone => 'Milepæl';
  @override
  String get diagramBuilderDaysOff => 'Fridager';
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
      'Tidslinje. Perioder: $periods. Hendelser: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Legg til en periode for å se tidslinjen.';
  @override
  String get diagramBuilderAddPeriod => 'Periode';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Slette denne perioden?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Å slette den sletter også hendelsene i den: $count.';
  @override
  String get diagramBuilderTitleState => 'Nytt tilstandsdiagram';
  @override
  String get diagramBuilderEditTitleState => 'Rediger tilstandsdiagram';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Tilstandsdiagram. Tilstander: $states. Piler: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Legg til en tilstand for å se diagrammet.';
  @override
  String diagramBuilderStatesTab(int count) => 'Tilstander $count';
  @override
  String get diagramBuilderAddState => 'Tilstand';
  @override
  String get diagramBuilderAddStateAfter => 'Legg til en tilstand etter denne';
  @override
  String get diagramBuilderAddStateBeside =>
      'Legg til en tilstand ved siden av denne';
  @override
  String get diagramBuilderShapeStart => 'Start';
  @override
  String get diagramBuilderShapeEnd => 'Slutt';
  @override
  String get diagramBuilderShapeFork => 'Deling eller samling';
  @override
  String get diagramBuilderNoStates =>
      'Ingen tilstander ennå. Legg til en nedenfor.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Ingen piler ennå. Koble sammen to tilstander med Pil.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Slette denne tilstanden?';
  @override
  String diagramBuilderGroupStates(int count) => 'Tilstander i den: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Ingen grupper ennå. En gruppe er en tilstand som inneholder andre.';
  @override
  String diagramBuilderNoteOn(String name) => 'Notat til: $name';
  @override
  String get diagramBuilderClose => 'Lukk';
  @override
  String get diagramBuilderInsert => 'Sett inn';
  @override
  String get diagramBuilderDiscardTitle => 'Forkaste dette diagrammet?';
  @override
  String get diagramBuilderDiscardBody =>
      'Det du har laget her, er ikke i notatet ennå.';
  @override
  String get diagramBuilderDiscard => 'Forkast';
  @override
  String get diagramBuilderKeepEditing => 'Fortsett å redigere';
  @override
  String get diagramBuilderPreviewCaption =>
      'Tegnet av Niman, slik det vises i notatet';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-tekst';
  @override
  String get diagramBuilderFit => 'Tilpass til visningen';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Flytdiagram. Trinn: $steps. Piler: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekvensdiagram. Deltakere: $participants. Meldinger og notater: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Kakediagram. Stykker: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Legg til et trinn for å se flytdiagrammet.';
  @override
  String get diagramBuilderEmptySequence =>
      'Legg til en deltaker for å se diagrammet.';
  @override
  String get diagramBuilderEmptyPie =>
      'Legg til et stykke med en verdi over null for å se kaken.';
  @override
  String get diagramBuilderCannotDraw => 'Dette kan ikke tegnes ennå.';
  @override
  String get diagramBuilderMore => 'Flere handlinger';
  @override
  String get diagramBuilderDragHandle => 'Dra for å endre rekkefølge';
  @override
  String get diagramBuilderLabel => 'Etikett';
  @override
  String get diagramBuilderText => 'Tekst';
  @override
  String get diagramBuilderFrom => 'Fra';
  @override
  String get diagramBuilderTo => 'Til';
  @override
  String get diagramBuilderTitle => 'Tittel';
  @override
  String get diagramBuilderShowValues => 'Vis verdier';
  @override
  String get diagramBuilderSlices => 'Stykker';
  @override
  String diagramBuilderTotal(String total) => '$total til sammen';
  @override
  String get diagramBuilderAddSlice => 'Stykke';
  @override
  String get diagramBuilderValue => 'Verdi';
  @override
  String get diagramBuilderValueDown => 'Reduser verdi';
  @override
  String get diagramBuilderValueUp => 'Øk verdi';
  @override
  String get diagramBuilderValueInvalid => 'Skriv inn et tall over null';
  @override
  String get diagramBuilderDirection => 'Retning';
  @override
  String get diagramBuilderDirectionDown => 'Ned';
  @override
  String get diagramBuilderDirectionRight => 'Høyre';
  @override
  String get diagramBuilderDirectionUp => 'Opp';
  @override
  String get diagramBuilderDirectionLeft => 'Venstre';
  @override
  String diagramBuilderStepsTab(int count) => 'Trinn $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Piler $count';
  @override
  String get diagramBuilderAddStep => 'Trinn';
  @override
  String get diagramBuilderAddChoice => 'Valg';
  @override
  String get diagramBuilderAddArrow => 'Pil';
  @override
  String get diagramBuilderShape => 'Form';
  @override
  String get diagramBuilderShapeBox => 'Boks';
  @override
  String get diagramBuilderShapeRounded => 'Avrundet boks';
  @override
  String get diagramBuilderShapePill => 'Pille';
  @override
  String get diagramBuilderShapeChoice => 'Valg';
  @override
  String get diagramBuilderShapeCircle => 'Sirkel';
  @override
  String get diagramBuilderNoSteps =>
      'Ingen trinn ennå. Legg til ett nedenfor.';
  @override
  String get diagramBuilderNoArrows =>
      'Ingen piler ennå. Koble sammen to trinn med Pil.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Slette dette trinnet?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Å slette det sletter også pilene som berører det: $arrows.';
  @override
  String get diagramBuilderEdit => 'Rediger';
  @override
  String get diagramBuilderNewArrow => 'Ny pil';
  @override
  String get diagramBuilderEditArrow => 'Rediger pil';
  @override
  String get diagramBuilderSwap => 'Bytt fra og til';
  @override
  String get diagramBuilderLine => 'Linje';
  @override
  String get diagramBuilderLineSolid => 'Hel';
  @override
  String get diagramBuilderLineDotted => 'Prikket';
  @override
  String get diagramBuilderLineThick => 'Tykk';
  @override
  String get diagramBuilderLineHidden => 'Skjult';
  @override
  String get diagramBuilderEnds => 'Ender';
  @override
  String get diagramBuilderEndsArrow => 'Pil';
  @override
  String get diagramBuilderEndsBoth => 'Begge veier';
  @override
  String get diagramBuilderEndsNone => 'Ingen';
  @override
  String get diagramBuilderEndsCircle => 'Sirkel';
  @override
  String get diagramBuilderEndsCross => 'Kryss';
  @override
  String get diagramBuilderArrowAdd => 'Legg til pil';
  @override
  String get diagramBuilderArrowSave => 'Lagre';
  @override
  String get diagramBuilderAddAfter => 'Legg til et trinn etter dette';
  @override
  String get diagramBuilderAddBeside => 'Legg til et trinn ved siden av dette';

  @override
  String get diagramBuilderDrawingTab => 'Tegning';

  @override
  String get diagramBuilderListTab => 'Liste';

  @override
  String get diagramBuilderDragToConnect => 'Dra for å koble til';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Legg til en deltaker etter denne';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dobbel sirkel';
  @override
  String get diagramBuilderShapeSubroutine => 'Delprosess';
  @override
  String get diagramBuilderShapeDatabase => 'Database';
  @override
  String get diagramBuilderShapeHexagon => 'Sekskant';
  @override
  String get diagramBuilderShapeFlag => 'Flagg';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Parallellogram som heller mot høyre';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallellogram som heller mot venstre';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapes';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Opp-ned trapes';
  @override
  String get diagramBuilderColour => 'Farge';
  @override
  String get diagramBuilderColourNone => 'Ingen';
  @override
  String get diagramBuilderColourGrey => 'Grå';
  @override
  String get diagramBuilderColourRed => 'Rød';
  @override
  String get diagramBuilderColourOrange => 'Oransje';
  @override
  String get diagramBuilderColourYellow => 'Gul';
  @override
  String get diagramBuilderColourGreen => 'Grønn';
  @override
  String get diagramBuilderColourTeal => 'Blågrønn';
  @override
  String get diagramBuilderColourBlue => 'Blå';
  @override
  String get diagramBuilderColourPurple => 'Lilla';
  @override
  String get diagramBuilderColourOther => 'Annen…';
  @override
  String get diagramBuilderColourCustom => 'Egendefinert';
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
  String diagramBuilderGroupSteps(int count) => 'Trinn i den: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Ingen grupper ennå. En gruppe er en ramme med tittel rundt noen trinn.';
  @override
  String get diagramBuilderDirectionAsChart => 'Samme som diagrammet';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Fjerne denne gruppen?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Innholdet blir værende. Pilene som berører gruppen, slettes også: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Slette noen piler?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'En pil kan ikke berøre en tom gruppe eller koble en gruppe til det som '
      'er i den. Piler som slettes: $arrows.';
  @override
  String get diagramBuilderKept => 'Beholdt som skrevet';
  @override
  String diagramBuilderKeptAfter(String name) => 'Etter: $name';
  @override
  String get diagramBuilderKeptAtStart => 'I starten';
  @override
  String get diagramBuilderBlock => 'Blokk';
  @override
  String get diagramBuilderBlockAlt => 'Alternativer';
  @override
  String get diagramBuilderBlockOpt => 'Valgfritt';
  @override
  String get diagramBuilderBlockLoop => 'Løkke';
  @override
  String get diagramBuilderBlockPar => 'Parallelt';
  @override
  String get diagramBuilderBlockCritical => 'Kritisk';
  @override
  String get diagramBuilderBlockBreak => 'Avbrudd';
  @override
  String get diagramBuilderBlockRect => 'Farget bakgrunn';
  @override
  String get diagramBuilderBlockSection => 'Del';
  @override
  String get diagramBuilderBlockAddSection => 'Legg til en del';
  @override
  String diagramBuilderBlockEnd(String block) => 'Slutt på blokk: $block';
  @override
  String get diagramBuilderBlockWrap => 'Legg i en blokk';
  @override
  String get diagramBuilderActivationStart => 'Blir aktiv';
  @override
  String get diagramBuilderActivationEnd => 'Ikke lenger aktiv';
  @override
  String get diagramBuilderActivity => 'Aktivitet';
  @override
  String get diagramBuilderActivityNone => 'Ingen endring';
  @override
  String get diagramBuilderActivityReceiver => 'Mottakeren blir aktiv';
  @override
  String get diagramBuilderActivitySender => 'Avsenderen er ikke lenger aktiv';
  @override
  String get diagramBuilderActivityStray =>
      'Den var ikke aktiv her, så andre Mermaid-apper avviser dette '
      'diagrammet.';
  @override
  String get diagramBuilderNumbering => 'Meldingsnumre';
  @override
  String get diagramBuilderNumberingOn => 'Vises herfra';
  @override
  String get diagramBuilderNumberingOff => 'Skjult herfra';
  @override
  String get diagramBuilderNumberingStart => 'Første nummer';
  @override
  String get diagramBuilderNumberingStep => 'Øk med';
  @override
  String get diagramBuilderBox => 'Ramme';
  @override
  String get diagramBuilderBoxNone => 'Ingen ramme';
  @override
  String get diagramBuilderBoxNew => 'Ny ramme';
  @override
  String get diagramBuilderParticipants => 'Hvem som deltar';
  @override
  String get diagramBuilderParticipant => 'Deltaker';
  @override
  String get diagramBuilderActor => 'Aktør';
  @override
  String get diagramBuilderName => 'Navn';
  @override
  String get diagramBuilderMoveLeft => 'Flytt til venstre';
  @override
  String get diagramBuilderMoveRight => 'Flytt til høyre';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Fjerne denne deltakeren?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Å fjerne den fjerner også meldingene og notatene som nevner den: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Fjern';
  @override
  String get diagramBuilderMessages => 'Meldinger, i rekkefølge';
  @override
  String get diagramBuilderNoMessages => 'Ingen meldinger ennå.';
  @override
  String get diagramBuilderAddMessage => 'Melding';
  @override
  String get diagramBuilderAddNote => 'Notat';
  @override
  String get diagramBuilderReply => 'Svar';
  @override
  String get diagramBuilderMessageKind => 'Pilstil';
  @override
  String get diagramBuilderMsgRequest => 'Forespørsel';
  @override
  String get diagramBuilderMsgLine => 'Linje';
  @override
  String get diagramBuilderMsgDashedLine => 'Stiplet linje';
  @override
  String get diagramBuilderMsgCross => 'Kryss';
  @override
  String get diagramBuilderMsgDashedCross => 'Stiplet kryss';
  @override
  String get diagramBuilderMsgAsync => 'Asynkron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Stiplet asynkron';
  @override
  String get diagramBuilderNotePlacement => 'Hvor';
  @override
  String get diagramBuilderNoteLeft => 'Til venstre for';
  @override
  String get diagramBuilderNoteRight => 'Til høyre for';
  @override
  String get diagramBuilderNoteOver => 'Over';
  @override
  String get diagramBuilderNoteAcross => 'Over til';
  @override
  String get diagramBuilderNoteAcrossNone => 'Bare én';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Rediger flytdiagram';
  @override
  String get diagramBuilderEditTitleSequence => 'Rediger sekvensdiagram';
  @override
  String get diagramBuilderEditTitlePie => 'Rediger kakediagram';
  @override
  String get diagramBuilderSave => 'Lagre';
  @override
  String get diagramEdit => 'Rediger diagram';
  @override
  String get diagramEditAsText => 'Rediger som tekst';
  @override
  String get diagramSaveImage => 'Lagre som bilde';
  @override
  String get diagramRefusedTitle => 'Dette diagrammet kan ikke redigeres her';
  @override
  String diagramRefusedLine(int line, String reason) => 'Linje $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Dette diagrammet har for mange rader til å redigeres komfortabelt her. '
      'Rediger det som tekst.';
  @override
  String get diagramRefusedNested =>
      'Dette diagrammet ligger inne i et sitat eller en liste, som den '
      'visuelle editoren ikke kommer til. Rediger det som tekst.';
  @override
  String get diagramChangedTitle => 'Diagrammet er endret';
  @override
  String get diagramChangedBody =>
      'Diagrammet i notatet er ikke det du åpnet: det ble endret i '
      'mellomtiden. Hvis du lagrer, overskriver du den endringen.';
  @override
  String get diagramChangedAddBelow => 'Legg til under som nytt diagram';
  @override
  String get diagramIssueComment =>
      'Det har en kommentar (en linje som begynner med %%).';
  @override
  String get diagramIssueDirective => 'Det har et %%{ }%%-direktiv.';
  @override
  String get diagramIssueFrontMatter => 'Det har en front matter-blokk (---).';
  @override
  String get diagramIssueStyling =>
      'Det har en stillinje som den visuelle editoren ikke kan knytte til det '
      'den gjelder (class eller linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Det har en subgraph som den visuelle editoren ikke kan beholde: en med '
      'et navn som allerede er brukt, en tom med en pil til seg, eller en '
      'retning utenfor enhver subgraph.';
  @override
  String get diagramIssueBlock =>
      'Det har en else, and, option eller end som ikke passer til blokken sin.';
  @override
  String get diagramIssueGroup =>
      'Det har en box som er tom, eller som inneholder mer enn deltakere side '
      'om side.';
  @override
  String get diagramIssueLifeline =>
      'En deltaker opprettes eller fjernes underveis (create eller destroy).';
  @override
  String get diagramIssueMetadata =>
      'Det har tilgjengelighetstekst som den visuelle editoren ikke beholder.';
  @override
  String get diagramIssueEdge =>
      'En pil er skrevet i en stil som den visuelle editoren ikke tilbyr.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Noe er definert to ganger, på to ulike måter.';
  @override
  String get diagramIssueMessageArrow =>
      'En melding bruker en pil som den visuelle editoren ikke tilbyr.';
  @override
  String get diagramIssueNotePlacement =>
      'Et notat ligger på deltakere på en måte som den visuelle editoren ikke '
      'tilbyr.';
  @override
  String get diagramIssueIdentifier => 'En id kan ikke beholdes som den er.';
  @override
  String get diagramIssueValue =>
      'Et stykke har en verdi som ikke er over null.';
  @override
  String get diagramIssueUnknownStatement =>
      'Den visuelle editoren kjenner ikke denne instruksjonen.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid kan ikke lese denne linjen.';
  @override
  String get diagramIssueWrongKind =>
      'Det finnes ikke noe skjema for denne typen diagram.';
  @override
  String get diagramIssueNotEquivalent =>
      'Den visuelle editoren kunne ikke skrive dette diagrammet tilbake '
      'nøyaktig slik det er tegnet.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Krever markøren i et kakediagram, flytdiagram eller sekvensdiagram';
  @override
  String get commandNeedReadsAloud => 'Krever en enhet som kan lese høyt';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Side $page av $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Side $first–$last av $pages · $percent %';
  @override
  String get comicLookTitle => 'Tegneserienes utseende';
  @override
  String get comicMoreTooltip => 'Mer for denne tegneserien';
  @override
  String get comicProgressHint => 'Trykk eller dra for å gå til en side';
  @override
  String get comicAppliesTo => 'Gjelder for';
  @override
  String get comicScopeThis => 'Denne tegneserien';
  @override
  String get comicScopeLibrary => 'Alle tegneserier i dette biblioteket';
  @override
  String get comicScopeDevice => 'Alle tegneserier åpnet utenfra';
  @override
  String comicScopeThisHint(String name) =>
      '$name: disse valgene gjelder bare her.';
  @override
  String get comicScopeLibraryHint =>
      'Utgangspunktet for hver tegneserie i dette biblioteket.';
  @override
  String get comicScopeDeviceHint =>
      'Utgangspunktet for hver tegneserie som åpnes utenfor et bibliotek, på '
      'denne enheten.';
  @override
  String get comicModeTitle => 'Lesing';
  @override
  String get comicModePages => 'Én side om gangen';
  @override
  String get comicModeStream => 'Kontinuerlig strøm';
  @override
  String get comicWidthTitle => 'Bredde på sidene';
  @override
  String get comicWidthAutomatic => 'Automatisk';
  @override
  String get comicWidthCustom => 'Tilpasset';
  @override
  String get comicWidthWindow => 'Hele vinduet';
  @override
  String get comicWidthHint => 'På en smalere skjerm fyller sidene den.';
  @override
  String get comicAxisTitle => 'Sidene vendes';
  @override
  String get comicAxisHorizontal => 'Vannrett';
  @override
  String get comicAxisVertical => 'Loddrett';
  @override
  String get comicDirectionTitle => 'Retning';
  @override
  String get comicDirectionLtr => 'Fra venstre mot høyre';
  @override
  String get comicDirectionRtl => 'Fra høyre mot venstre';
  @override
  String get comicSpreadsTitle => 'Oppslag med to sider';
  @override
  String get comicSpreadsNever => 'Aldri';
  @override
  String get comicSpreadsWide => 'På bred skjerm';
  @override
  String get comicSpreadsAlways => 'Alltid';
  @override
  String get comicCoverAloneTitle => 'Omslaget alene';
  @override
  String get comicCoverAloneHint =>
      'Flytter parene én side hvis dobbeltsidene ikke passer sammen.';
  @override
  String get comicRecognisedManga => 'Gjenkjent som manga fra ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Gjenkjent som webtoon';
  @override
  String get comicRecognisedStrips => 'Sidene er lange strimler';
  @override
  String get comicUseLibraryLook => 'Bruk bibliotekets utseende';
  @override
  String get comicUseDeviceLook =>
      'Bruk utseendet for tegneserier åpnet utenfra';
  @override
  String get comicLookSubtitle => 'Sider eller strøm, retning, tema';
  @override
  String comicPageLabel(int page) => 'Side $page';
  @override
  String get comicCopyAreaLink => 'Kopier lenke til dette området';
  @override
  String get annotationPictureHint =>
      'Bildet legges i notatet, lagret i '
      'vedleggsmappen, med lenken tilbake hit.';
  @override
  String get annotationPictureFailed =>
      'Det kunne ikke lages noe bilde til denne merknaden.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Kataloger';
  @override
  String get shelfYourLibrary => 'ditt bibliotek';
  @override
  String get featureOffCatalogs => 'Av: bare bibliotekets egne bøker';
  @override
  String get shelfAddCatalog => 'Legg til katalog';
  @override
  String get shelfNoCatalogs =>
      'Ingen kataloger ennå. Legg til en for å bla gjennom bøkene.';
  @override
  String get catalogEdit => 'Rediger';
  @override
  String get catalogEditTitle => 'Rediger katalog';
  @override
  String get catalogRemove => 'Fjern';
  @override
  String catalogRemoveTitle(String name) => 'Fjerne «$name»?';
  @override
  String get catalogRemoveBody =>
      'Katalogen fjernes fra biblioteket på alle enheter, og passordet fra '
      'denne. Bøker som allerede er lastet ned, blir værende.';
  @override
  String get catalogAddressLabel => 'Katalogens adresse';
  @override
  String get catalogName => 'Navn';
  @override
  String get catalogPasswordNote =>
      'Passordet blir på denne enheten, i systemets sikre lagring. Katalogens '
      'navn, adresse og bruker følger biblioteket: andre enheter spør bare om '
      'passordet.';
  @override
  String get catalogTry => 'Prøv';
  @override
  String get catalogAdd => 'Legg til';
  @override
  String get catalogPlainWarning =>
      'Adressen er http://: passordet og bøkene sendes ukryptert. Det går '
      'fint på et hjemmenettverk eller over VPN.';
  @override
  String catalogFound(String title) => 'OPDS-katalog «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-katalog «$title». Den ber om bruker og passord.';
  @override
  String get catalogNeedsCredentials => 'Katalogen ber om bruker og passord.';
  @override
  String get catalogCredentialsRefused =>
      'Katalogen godtok ikke denne brukeren og dette passordet.';
  @override
  String get catalogNotOpds => 'Adressen svarer, men ikke med en OPDS-katalog.';
  @override
  String get catalogNotFound => 'Det er ingenting på denne adressen.';
  @override
  String get catalogUnreachable => 'Katalogen kunne ikke nås.';
  @override
  String get catalogAddressEmpty => 'Skriv inn katalogens adresse.';
  @override
  String get catalogAddressScheme =>
      'Adressen må begynne med http:// eller https://.';
  @override
  String get catalogAddressCredentials =>
      'La bruker og passord stå utenfor adressen: de har egne felt.';
  @override
  String get catalogAddressInvalid => 'Dette er ikke en nettadresse.';
  @override
  String catalogPasswordTitle(String name) => 'Passord for «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'Denne enheten har ikke passord for $user ennå. Det blir her, i '
      'systemets sikre lagring.';
  @override
  String get catalogEnterPassword => 'Skriv inn passord';
  @override
  String get catalogBack => 'Tilbake';
  @override
  String get catalogSearchHint => 'Søk i katalogen';
  @override
  String get catalogEmpty => 'Ingenting her.';
  @override
  String get catalogMoreFailed => 'Neste side kunne ikke lastes.';
  @override
  String get catalogStateDrm => 'Beskyttet med DRM: Niman kan ikke åpne den';
  @override
  String get catalogStateNoFormat => 'Ingen format som Niman kan åpne';
  @override
  String catalogDownloading(String percent) => 'Laster ned $percent %';
  @override
  String get catalogDownloadingUnknown => 'Laster ned…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'åpnes ikke i Niman';
  @override
  String catalogFromCatalog(String name) => 'Fra katalogen $name';
  @override
  String get catalogDownloadIntoLibrary => 'Last ned til biblioteket';
  @override
  String get tabShelf => 'Bøker';
  @override
  String get shelfInLibrary => 'I biblioteket';
  @override
  String shelfFromCatalog(String name) => 'fra $name';
  @override
  String get shelfFromACatalog => 'fra en katalog';
  @override
  String get shelfReading => 'Under lesing';
  @override
  String get shelfAll => 'Alle';
  @override
  String get shelfFound => 'Funnet';
  @override
  String get shelfUnread => 'Uleste';
  @override
  String get shelfRead => 'Leste';
  @override
  String get shelfComics => 'Tegneserier';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Lesestatus';
  @override
  String get shelfRating => 'Vurdering';
  @override
  String get shelfRatingAny => 'Enhver vurdering';
  @override
  String get shelfRated => 'Vurdert';
  @override
  String get shelfUnrated => 'Uten vurdering';
  @override
  String shelfStarsAtLeast(int stars) => '$stars stjerner eller flere';
  @override
  String shelfStars(int stars) => '$stars av 5 stjerner';

  @override
  String shelfChapters(int count) => '$count kap.';
  @override
  String get shelfWithReview => 'Med anmeldelse';
  @override
  String get shelfWithHighlights => 'Med uthevinger';
  @override
  String get shelfOrigin => 'Opprinnelse';
  @override
  String get shelfOriginAny => 'Enhver opprinnelse';
  @override
  String get shelfInFolderOnly => 'Bare i mappen';
  @override
  String get shelfAuthor => 'Forfatter';
  @override
  String get shelfAuthorAny => 'Enhver forfatter';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Enhver serie';
  @override
  String get shelfFindName => 'Finn et navn';
  @override
  String get shelfYourRating => 'Din vurdering';
  @override
  String get shelfRatingHint =>
      'Trykk på den valgte stjernen igjen for å fjerne den';
  @override
  String get shelfReview => 'Anmeldelse';
  @override
  String get shelfReviewHint => 'Hva syntes du om den?';
  @override
  String get shelfReviewWhere => 'Lagres øverst i bokens merknadsnotat';
  @override
  String shelfReadOn(String date) => 'Lest $date';
  @override
  String get shelfMarkRead => 'Merk som lest';
  @override
  String get shelfMarkUnread => 'Merk som ulest';
  @override
  String get shelfReadAgain => 'Les på nytt fra begynnelsen';
  @override
  String get shelfBookDetails => 'Om boken';
  @override
  String get shelfVerdictFailed => 'Notatet til boken kunne ikke skrives';
  @override
  String get shelfSaveCopy => 'Lagre en kopi…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Mislyktes for $failed av $total bøker';
  @override
  String get shelfTrashOff =>
      'Papirkorgen er av: en bok slettet her kunne ikke hentes tilbake';
  @override
  String get shelfOpenPlace => 'Åpne stedet';
  @override
  String get shelfSearch => 'Søk i bøkene';
  @override
  String get shelfSearchHint => 'Tittel eller forfatter';
  @override
  String get shelfSort => 'Sorter etter';
  @override
  String get shelfSortLastRead => 'Sist lest';
  @override
  String get shelfSortUnread => 'Uleste først';
  @override
  String get shelfSortTitle => 'Tittel';
  @override
  String get shelfSortAdded => 'Dato lagt til';
  @override
  String get shelfSortChapters => 'Kapitler';
  @override
  String get shelfFilters => 'Filtre';
  @override
  String get shelfClearFilters => 'Fjern filtre';
  @override
  String get shelfNoBooks =>
      'Ingen bøker ennå. Bibliotekets EPUB-er, PDF-er og tegneserier vises '
      'her.';
  @override
  String get shelfNoMatch => 'Ingen bøker passer til disse filtrene.';
  @override
  String get shelfLoadFailed => 'Bøkene kunne ikke leses.';
  @override
  String get catalogStorageFull => 'Det er ikke mer plass på enheten.';
  @override
  String get catalogStorageFailed =>
      'Det går ikke an å skrive til bibliotekets mappe.';
  @override
  String get catalogDownloadNotBook => 'Katalogen sendte ikke en bok.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» ble ikke lastet ned. $reason';
  @override
  String get booksFolderDefault => 'Bøker';
  @override
  String get unknownAuthorFolder => 'Ukjent forfatter';
  @override
  String get catalogDownloadFolderTitle => 'Nedlastingsmappe';
  @override
  String get catalogDownloadFolderHint =>
      'Bøkene legges her, én mappe per forfatter.';
  @override
  String get catalogReadOnline => 'Les på nett';
  @override
  String get catalogPageNotPicture => 'Katalogen sendte ikke et bilde.';
  @override
  String get catalogPagesNotListed =>
      'Katalogen sendte ikke listen over sidene i denne tegneserien.';
  @override
  String get catalogPublicTitle => 'Offentlige kataloger';
  @override
  String get catalogPublicAdded => 'Lagt til';
  @override
  String get catalogPublicGutenberg =>
      'Gratis bøker uten opphavsrett, på mange språk';
  @override
  String get catalogPublicTextos => 'Gratis litterære klassikere på spansk';
  @override
  String get catalogPublicWolneLektury =>
      'Gratis polsk litteratur og skolelektyre';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Hvordan';
  @override
  String get convertWhere => 'Hvor';
  @override
  String get convertHowBooks => 'Hvordan, for bøker';
  @override
  String get convertHowFile => 'Én fil per notat';
  @override
  String get convertHowFileDetail => 'Undermapper beholdes som de er';
  @override
  String get convertHowBook => 'Én bok';
  @override
  String get convertHowBookDetail => 'Hvert notat blir et kapittel';
  @override
  String get convertHowZip => 'Alt i én zip-fil';
  @override
  String get convertHowZipDetail => 'Én fil å sende';
  @override
  String get convertHowOnePdf => 'Én PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Hvert notat på en ny side, innholdet først';
  @override
  String get convertReasonPdfTooLarge =>
      'Notatene er for store for én PDF. Lag en zip.';
  @override
  String get convertPerChapterBooks => 'En mappe for hver bok';
  @override
  String get convertWhereOutsideFiles => 'I en ny mappe, på et sted du velger';
  @override
  String get convertWhereOutsideMixed =>
      'Bare filene til notatene; bøker og nettsider blir notater i biblioteket';
  @override
  String convertWhereLibraryAt(String folder) =>
      'I $folder · trykk for å endre';
  @override
  String get convertWhereBeside => 'Ved siden av originalene';
  @override
  String get convertWhereBesideDetail =>
      'Hvert resultat ved siden av filen sin';
  @override
  String convertLeftOut(String names) =>
      'Ingenting å konvertere, utelatt: $names';
  @override
  String convertKindNotes(int n) => 'Notater: $n';
  @override
  String convertKindBooks(int n) => 'Bøker: $n';
  @override
  String convertKindPages(int n) => 'Nettsider: $n';
  @override
  String get convertOriginalsStay => 'Originalene blir værende der de er.';
  @override
  String get convertCounting => 'Teller notatene…';
  @override
  String get convertNoNotes => 'Det er ingen notater å konvertere her.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Filen kunne ikke leses.';
  @override
  String get convertReasonPrint => 'Siden kunne ikke skrives ut.';
  @override
  String get convertReasonOther => 'Noe gikk galt med denne filen.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stopp';
  @override
  String get convertStopping => 'Stopper…';
  @override
  String get convertPaused => 'Satt på pause mens appen er i bakgrunnen';
  @override
  String get convertPreparing => 'Forbereder…';
  @override
  String get convertBusy => 'En annen konvertering pågår allerede.';
  @override
  String get convertReportDone => 'Konverteringen er ferdig';
  @override
  String get convertReportProblems => 'Noen filer ble ikke konvertert';
  @override
  String get convertReportStopped => 'Konverteringen ble stoppet';
  @override
  String get convertReportNone => 'Ingenting ble konvertert';
  @override
  String convertReportConverted(int n) => 'Konvertert: $n';
  @override
  String convertReportIn(String place) => 'I $place';
  @override
  String convertReportFailed(int n) => 'Ikke konvertert: $n';
  @override
  String convertReportNotReached(int n) => 'Ikke nådd: $n';
  @override
  String get convertReportDiskFull =>
      'Disken er full, så resten ble ikke konvertert.';
  @override
  String get convertReportNoEngine =>
      'PDF-skriveren finnes ikke lenger, så resten ble ikke konvertert.';
  @override
  String get convertClose => 'Lukk';
  @override
  String get convertNeedsLibrary => 'Åpne et bibliotek for å konvertere filer.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Konverteringen mislyktes: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Konverter…';
  @override
  String get convertLibraryCommand => 'Konverter bibliotek…';
  @override
  String get convertBookCommand => 'Konverter en bok…';
  @override
  String get convertPageCommand => 'Konverter en nettside…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Vedlegg';
  @override
  String get attachmentsManage => 'Administrer vedlegg';
  @override
  String get attachmentsManageSubtitle =>
      'Alle filene i biblioteket, med størrelse og notatene som bruker dem';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count fil, $size' : '$count filer, $size';
  @override
  String get attachmentsNone => 'Ingen vedlegg ennå';
  @override
  String get attachmentsImages => 'Bilder';
  @override
  String get attachmentsAudio => 'Lyd';
  @override
  String get attachmentsDocuments => 'Dokumenter';
  @override
  String get attachmentsOther => 'Annet';
  @override
  String get attachmentsUnused => 'Ubrukte';
  @override
  String get attachmentsDuplicates => 'Duplikater';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Brukt i $notes notat' : 'Brukt i $notes notater';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes notat' : '$notes notater';
  @override
  String get attachmentNotUsed => 'Ikke brukt';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count == 1 ? '$count ubrukt fil, $size' : '$count ubrukte filer, $size';
  @override
  String get attachmentsUnusedNone => 'Alle filene er i bruk';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteket leses fortsatt. Ubrukte filer vises når det er ferdig.';
  @override
  String get attachmentsUnusedBooks =>
      'Bøker, PDF-er og tegneserier vises aldri her.';
  @override
  String get attachmentNoUse => 'Ingen bruk funnet';
  @override
  String get attachmentsCheckFirst => 'Sjekk først';
  @override
  String get attachmentsCheckFirstHint =>
      'Ingen lenke peker hit, men navnet står i teksten i et notat.';
  @override
  String attachmentNamedIn(String note) => 'Nevnt i $note';
  @override
  String get attachmentNamedInTrash => 'Nevnt i et notat i papirkorgen';
  @override
  String attachmentsTrashed(int count) => 'Flyttet til papirkorgen: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Slette $count fil for godt ($size)?'
      : 'Slette $count filer for godt ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Papirkorgen er av i dette biblioteket, så de kan ikke hentes tilbake. '
      'Eldre versjoner av notatene blir ikke sjekket: en av dem kan fortsatt '
      'nevne dem.';
  @override
  String attachmentsKept(int count) => 'Beholdt fordi noe bruker dem: $count';
  @override
  String get attachmentsNotSaved =>
      'Et åpent notat kunne ikke lagres, så ingenting ble flyttet.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups gruppe, $size å spare'
      : '$groups grupper, $size å spare';
  @override
  String get attachmentsDuplicatesHint =>
      'Filer med samme størrelse leses og sammenlignes.';
  @override
  String get attachmentsDuplicatesFind => 'Finn duplikater';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Leser filer: $done av $total';
  @override
  String get attachmentsDuplicatesNone => 'Ingen fil finnes to ganger';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count identiske filer, $size hver';
  @override
  String get attachmentKeepOne => 'Behold én';
  @override
  String get attachmentsKeepOneHint =>
      'Notatene som bruker de andre kopiene, peker heretter til den du '
      'beholder, og kopiene havner i papirkorgen.';
  @override
  String get attachmentsStayTitle => 'Noen kopier blir værende';
  @override
  String get attachmentUsedElsewhere => 'Brukt utenfor notatene';
  @override
  String get attachmentNameUnsure => 'Navnet kan ikke søkes etter';
  @override
  String get attachmentsUnusedUnread =>
      'Ikke alle filene kunne leses, så det er ikke mulig å si hvilke som er '
      'ubrukte. Ingenting ble flyttet.';
  @override
  String attachmentFrees(String size) => 'Frigjør $size';
  @override
  String get attachmentStayLink => 'En lenke til filen kunne ikke endres';
  @override
  String get attachmentStayNamed => 'En tekst inneholder fortsatt navnet';
  @override
  String get attachmentStayChanged => 'Det er ikke lenger den samme filen';
  @override
  String get attachmentStayFile => 'Filen kunne ikke flyttes';
  @override
  String attachmentsUndoLeft(int count) => 'Kunne ikke gjenopprettes: $count';
  @override
  String attachmentsUnread(int count) => 'Kunne ikke leses: $count';

  @override
  String get renameRulesTitle => 'Gi nytt navn med regler';

  @override
  String get renameRulesHint => 'Reglene brukes ovenfra og ned.';

  @override
  String get renameRulesRecipe => 'Oppskrift';

  @override
  String get renameRulesRecipeDateFirst => 'Dato først';

  @override
  String get renameRulesRecipeNumbered => 'Nummerert i rekkefølge';

  @override
  String get renameRulesRecipeAuthorFirst => 'Forfatter først';

  @override
  String get renameRulesRecipeNone => 'Ingen regler';

  @override
  String get renameRulesRecipeSave => 'Lagre som oppskrift';

  @override
  String get renameRulesRecipeDelete => 'Slett oppskriften';

  @override
  String get renameRulesRuleClean => 'Rydd opp';

  @override
  String get renameRulesRuleDate => 'Dato';

  @override
  String get renameRulesRuleCase => 'Store bokstaver';

  @override
  String get renameRulesRuleNumber => 'Nummerering';

  @override
  String get renameRulesCleanUnderscores => 'Understreker til mellomrom';

  @override
  String get renameRulesCleanSpaces => 'Overflødige mellomrom';

  @override
  String get renameRulesCleanCopies => 'Kopienes «(1)»';

  @override
  String get renameRulesCleanAccents => 'Aksenter';

  @override
  String get renameRulesDateFormat => 'Skriv den slik';

  @override
  String get renameRulesDateNone => 'Fjern den';

  @override
  String get renameRulesPlace => 'Hvor';

  @override
  String get renameRulesPlaceStart => 'I begynnelsen';

  @override
  String get renameRulesPlaceEnd => 'Til slutt';

  @override
  String get renameRulesPlaceStay => 'Der den er';

  @override
  String get renameRulesCaseSentence => 'Første bokstav stor';

  @override
  String get renameRulesCaseTitle => 'Hvert Ord Med Stor';

  @override
  String get renameRulesCaseLower => 'alt med små';

  @override
  String get renameRulesCaseUpper => 'ALT MED STORE';

  @override
  String get renameRulesFindBroken =>
      'Uttrykket er ikke ferdig: regelen venter.';

  @override
  String get renameRulesTooSlow => 'Uttrykket tar for lang tid: endre det.';

  @override
  String get renameRulesNumberFrom => 'Start fra';

  @override
  String get renameRulesNumberDigits => 'Sifre';

  @override
  String get renameRulesTwins => 'Hvis to filer ville fått samme navn';

  @override
  String get renameRulesTwinsNumber => 'Legg til 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Behold det gamle navnet';

  @override
  String get renameRulesTwinNumbered => 'Navn opptatt: nummerert';

  @override
  String get renameRulesTwinLeft => 'Navn opptatt: uendret';

  @override
  String renameRulesLinksFollow(int count) => 'Lenker som følger med: $count';

  @override
  String get renameRulesNothing => 'Ingen navn endres';

  @override
  String renameRulesDone(int count) => 'Nytt navn: $count';

  @override
  String get renameRulesUndoAll => 'Angre alt';

  @override
  String get renameRulesUndone => 'Navnene er som før.';

  @override
  String get renameRulesRules => 'Regler';

  @override
  String get renameRulesExample => 'Fra et eksempel';

  @override
  String get renameRulesExampleHint =>
      'Skriv et navn slik du vil ha det: Niman finner reglene som gir '
      'det.';

  @override
  String get renameRulesExampleAnother => 'Ett eksempel til';

  @override
  String get renameRulesExampleFound => 'Regler funnet';

  @override
  String get renameRulesExampleNone =>
      'Ingen regel gir dette navnet: det gjelder bare denne filen.';

  @override
  String get renameRulesExampleEdit => 'Rediger reglene';

  @override
  String get renameRulesEmpty =>
      'Ingen regel: velg en oppskrift, eller legg til en.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-server';
  @override
  String get srvPreview =>
      'Niman-serveren er ny: Den virker, men er fortsatt under utprøving. '
      'Filene dine blir som alltid på hver enhet; ta vare på en '
      'sikkerhetskopi av dem.';
  @override
  String get srvAddress => 'Adresse eller lenke';
  @override
  String get srvAddressAbout =>
      'Adressen til din egen server, eller en lenke du har fått: en '
      'invitasjon, eller en som er laget på en annen av enhetene dine.';
  @override
  String get srvContinue => 'Fortsett';
  @override
  String get srvSetupAbout =>
      'Denne serveren er ny. Da den startet, viste den en oppsettskode: Den '
      'som skriver den inn, eier serveren.';
  @override
  String get srvSetupCode => 'Oppsettskode';
  @override
  String get srvYourName => 'Navnet ditt, slik andre ser det';
  @override
  String get srvRecoverAbout =>
      'Denne serveren er allerede i bruk. For å komme inn med denne enheten '
      'lager du en lenke på en annen av enhetene dine (Synkronisering, '
      '«Enhetene dine», «Legg til en enhet»), eller skriver inn '
      'gjenopprettingskoden din her.';
  @override
  String srvInvited(String from, String title) =>
      '$from deler «$title» med deg';
  @override
  String get srvJoinMerges =>
      'Det som er i dette biblioteket, og det som er på serveren, blir til '
      'ett. Ingenting slettes: Der en fil er forskjellig, velger du.';
  @override
  String get srvChooseLibrary => 'Hvilket bibliotek';
  @override
  String get srvNewLibrary => 'Dette biblioteket, nytt på serveren';
  @override
  String srvCopiedLibrary(String path) =>
      'En kopi av biblioteket slik det var: $path';
  @override
  String get srvRecoveryTitle => 'Gjenopprettingskode';
  @override
  String get srvRecoveryBody =>
      'Notatene dine er kryptert, og serveren kan ikke åpne dem. Hvis du '
      'mister alle enhetene dine, er denne koden den eneste veien tilbake. '
      'Skriv den på papir; den som har den, kan lese alt.';
  @override
  String get srvRecoveryKept => 'Jeg har skrevet den ned';
  @override
  String get srvRecoveryAbout =>
      'Den eneste veien tilbake hvis du mister alle enhetene dine';
  @override
  String get srvRecoveryMissing =>
      'Ikke skrevet ned ennå: Uten den mister du det som er på serveren hvis '
      'du mister enhetene dine';
  @override
  String get srvLinkQr => 'Lenken som QR-kode';
  @override
  String get srvRoleOwner => 'Eier';
  @override
  String get srvRoleOwnerAbout =>
      'Leser, skriver og bestemmer hvem andre som er med';
  @override
  String get srvRoleEditor => 'Kan skrive';
  @override
  String get srvRoleEditorAbout => 'Leser og endrer alt';
  @override
  String get srvRoleReader => 'Kan lese';
  @override
  String get srvRoleReaderAbout => 'Leser, og kan ikke endre noe';
  @override
  String get srvPeople => 'Personer';
  @override
  String srvYou(String name) => '$name (deg)';
  @override
  String get srvThroughLibrary => 'fra biblioteket';
  @override
  String get srvInvite => 'Inviter noen';
  @override
  String get srvInviteAbout => 'En lenke til én person, gyldig i tre dager';
  @override
  String get srvInviteRole => 'Hva får personen gjøre?';
  @override
  String srvInviteTitle(String title) => 'Invitasjon til «$title»';
  @override
  String get srvInviteBody =>
      'Send denne lenken til én person: Den virker én gang, innen tre dager. '
      'Personen limer den inn i Niman, under Synkronisering, Niman-server.';
  @override
  String get srvChangeRole => 'Endre hva personen får gjøre';
  @override
  String srvRemovePersonTitle(String name) => 'Fjerne $name?';
  @override
  String get srvRemovePersonBody =>
      'Fra nå av mottar personen ikke noe nytt. Det som allerede er på '
      'enhetene, blir der.';
  @override
  String get srvLeave => 'Forlat dette biblioteket';
  @override
  String get srvLeaveAbout =>
      'Det synkroniseres ikke lenger med denne enheten. Filene dine her blir.';
  @override
  String get srvDevices => 'Enhetene dine';
  @override
  String get srvDevicesAbout => 'Legg til en til, eller fjern en du har mistet';
  @override
  String get srvThisDevice => 'Denne enheten';
  @override
  String get srvUnnamedDevice => 'En enhet uten navn';
  @override
  String srvSeen(String when) => 'Sist her: $when';
  @override
  String get srvAddDevice => 'Legg til en enhet';
  @override
  String get srvAddDeviceAbout =>
      'En lenke til en annen av enhetene dine, gyldig i en halvtime';
  @override
  String get srvAddDeviceBody =>
      'Åpne Niman på den andre enheten, under Synkronisering, Niman-server, '
      'og lim inn denne lenken, eller rett kameraet mot den. Den gir tilgang '
      'til alt du har på serveren: Ikke send den til noen.';
  @override
  String get srvRemoveDevice => 'Fjern denne enheten';
  @override
  String get srvRemoveDeviceBody =>
      'Den kan ikke lenger synkronisere, og nøklene dine byttes. Du får en ny '
      'gjenopprettingskode: Den gamle slutter å virke.';
  @override
  String get srvConnected => 'Tilkoblet';
  @override
  String get srvNotConnected => 'Ikke tilkoblet';
  @override
  String get srvSharedFolder => 'Delt mappe';
  @override
  String get srvSharedNote => 'Delt notat';
  @override
  String get srvShareAction => 'Del…';
  @override
  String get srvShare => 'Del';
  @override
  String srvShareTitle(String name) => 'Dele «$name»?';
  @override
  String get srvShareFolderBody =>
      'Den blir der den er i biblioteket ditt, med alt i den. Deretter '
      'inviterer du personer, hver til å lese eller skrive.';
  @override
  String get srvShareNoteBody =>
      'Det blir der det er i biblioteket ditt, og bildene det viser, følger '
      'med. Deretter inviterer du personer, hver til å lese eller skrive.';
  @override
  String get srvUnshare => 'Slutt å dele';
  @override
  String get srvUnshareAbout =>
      'Alle andre mister tilgangen; det de allerede har på enhetene sine, '
      'blir der. I biblioteket ditt endres ingenting.';
  @override
  String get srvPage => 'Serverens side';
  @override
  String get srvPageAbout =>
      'Serverens status, statistikk og innstillinger, i nettleseren';
  @override
  String get srvLiveTitle => 'Skriv sammen direkte';
  @override
  String get srvLiveAbout =>
      'Når et notat er åpent to steder, ser hver av dere den andres bokstaver '
      'og markør';
  @override
  String srvLiveWith(String names) => 'Her nå: $names';
  @override
  String get srvReadOnly => 'Du kan lese dette notatet, ikke endre det';
  @override
  String get srvPlainTitle => 'Lesbar kopi på serveren';
  @override
  String get srvPlainAbout =>
      'Serveren skriver også filene i en mappe, til å åpne og '
      'sikkerhetskopiere. Den som driver serveren, kan lese dem.';
  @override
  String get srvPlainOff =>
      'Mappen slettes fra serveren, og biblioteket får en ny nøkkel.';
  @override
  String get srvVersions => 'På serveren';
  @override
  String get srvVersionsAbout => 'Versjoner fra alle enheter';
  @override
  String get srvDeleted => 'Slettet på serveren';
  @override
  String get srvDeletedAbout =>
      'Filer slettet fra en hvilken som helst enhet, til å hente tilbake';
  @override
  String srvRestored(String path) => 'Gjenopprettet: $path';
  @override
  String get srvEraseBody =>
      'Filen og alle versjonene av den slettes fra serveren, og ingen kan '
      'hente dem tilbake.';
  @override
  String get srvNothing => 'Ingenting her';
  @override
  String get srvErrorOffline => 'Serveren svarer ikke.';
  @override
  String get srvErrorNoAccount =>
      'Serveren kjenner ikke denne enheten, eller ikke lenger.';
  @override
  String get srvErrorLinkGone =>
      'Denne lenken er allerede brukt, eller for gammel. Be om en ny.';
  @override
  String get srvErrorWrongCode =>
      'Denne koden er ikke gyldig, eller ikke lenger.';
  @override
  String get srvErrorWrongRecovery =>
      'Dette er ikke en gjenopprettingskode for denne serveren.';
  @override
  String get srvErrorAlreadySetUp => 'Denne serveren har allerede en eier.';
  @override
  String get srvErrorAlreadyIn => 'Du er allerede med.';
  @override
  String get srvErrorLastOwner =>
      'Det må være minst én eier. Gjør først noen andre til eier.';
  @override
  String get srvErrorCreating =>
      'På denne serveren kan bare eieren legge til biblioteker. Be om en '
      'invitasjon.';
  @override
  String get srvErrorFull => 'Biblioteket har ikke mer plass på serveren.';
  @override
  String get srvErrorSharedAlready =>
      'Noe i det er allerede delt. Slutt å dele det først.';
  @override
  String get srvErrorRights => 'Det kan du ikke gjøre her.';
  @override
  String get srvErrorVersion =>
      'Versjonene av appen og serveren er for langt fra hverandre. Oppdater '
      'den eldste.';
  @override
  String get srvErrorNotAServer =>
      'Det er ingen Niman-server på denne adressen.';
  @override
  String srvErrorOther(String why) => 'Det gikk ikke: $why';
  @override
  String get sealTitle => 'Kryptering på denne enheten';
  @override
  String get sealAbout =>
      'Filene i dette biblioteket er kryptert på denne enheten, og bare Niman '
      'åpner dem, med et passord.';
  @override
  String get sealAboutOthers =>
      'Andre programmer kan ikke lenger åpne dem her, og navnene på filer og '
      'mapper kan fortsatt leses. De andre enhetene dine og serveren endres '
      'ikke.';
  @override
  String get sealAboutForget =>
      'Uten passordet kan ingen åpne disse filene igjen. Skriv det ned.';
  @override
  String get sealAboutLess =>
      'Widgeter viser ingenting fra dette biblioteket, og påminnelser sier '
      'ikke hva de gjelder.';
  @override
  String get sealAgain => 'Passordet en gang til';
  @override
  String get sealDiffer => 'De to passordene er ikke like.';
  @override
  String get sealShort => 'Bruk minst 8 tegn.';
  @override
  String get sealWrong => 'Dette er ikke passordet.';
  @override
  String get sealKeep => 'Åpne uten å spørre på denne enheten';
  @override
  String get sealKeepAbout =>
      'Systemet tar vare på nøkkelen. Den som kan bruke denne enheten, kan '
      'åpne biblioteket.';
  @override
  String get sealStart => 'Krypter biblioteket';
  @override
  String get sealWorking => 'Krypterer filene';
  @override
  String get sealOpening => 'Fjerner krypteringen';
  @override
  String get sealWait =>
      'La Niman være åpen. Hvis det avbrytes, går ingenting tapt: Det '
      'fortsetter neste gang biblioteket åpnes.';
  @override
  String sealProgress(String done, String all) => '$done av $all filer';
  @override
  String get sealDone => 'Biblioteket er kryptert.';
  @override
  String get sealUndone => 'Biblioteket er ikke lenger kryptert.';
  @override
  String sealLeft(String files) =>
      'Disse filene kunne ikke endres og er som de var: $files';
  @override
  String sealAsk(String name) => '«$name» er kryptert';
  @override
  String get sealOthers => 'Andre biblioteker';
  @override
  String get sealLock => 'Lås nå';
  @override
  String get sealLockAbout =>
      'Lukker biblioteket, og spør om passordet neste gang';
  @override
  String get sealChange => 'Bytt passord';
  @override
  String get sealNew => 'Nytt passord';
  @override
  String get sealChanged => 'Passordet er byttet.';
  @override
  String get sealStop => 'Fjern krypteringen';
  @override
  String get sealStopAbout =>
      'Den som kan bruke denne enheten, kan lese filene igjen.';
  @override
  String get sealReminder => 'En påminnelse';
  @override
  String get sealReminderAbout => 'Åpne Niman for å lese den.';
  @override
  String get sealCopied =>
      'Dette er en lesbar kopi: Det du endrer i den, kommer ikke tilbake til '
      'biblioteket.';
  @override
  String srvOutside(String files) =>
      'Notatene i den viser filer som ikke er i den: $files. De du deler den '
      'med, ville ikke sett dem.';
  @override
  String get srvBringIn => 'Flytt dem inn i den og del';
  @override
  String get srvShareWithout => 'Del uten dem';
  @override
  String srvMoveIn(String folder) =>
      '«$folder» er delt: alle i den vil se det du flytter dit.';
  @override
  String srvMoveOut(String folder) =>
      '«$folder» er delt: det du flytter ut av den, forsvinner for dem du '
      'deler den med.';
  // End of the sync server.
}
