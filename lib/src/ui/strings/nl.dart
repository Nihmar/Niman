// The Dutch strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class DutchStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'januari',
    'februari',
    'maart',
    'april',
    'mei',
    'juni',
    'juli',
    'augustus',
    'september',
    'oktober',
    'november',
    'december',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mrt',
    'apr',
    'mei',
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
    'maandag',
    'dinsdag',
    'woensdag',
    'donderdag',
    'vrijdag',
    'zaterdag',
    'zondag',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'ma',
    'di',
    'wo',
    'do',
    'vr',
    'za',
    'zo',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Prullenbak';
  @override
  String get trashOpenTitle => 'Prullenbak openen';
  @override
  String get trashUseTitle => 'Prullenbak gebruiken';
  @override
  String get trashSubtitle => 'Als dit uit staat, is verwijderen definitief';
  @override
  String get trashAutoEmptyTitle => 'Prullenbak automatisch legen';
  @override
  String get trashAutoEmptySubtitle =>
      'Oudere verwijderingen verdwijnen bij het openen';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nooit'
      : days == 1
      ? '1 dag'
      : '$days dagen';
  @override
  String get debugLogsTitle => 'Debuglogs';
  @override
  String get debugLogsSubtitle =>
      'App-evenementen in een buffer in het geheugen vastleggen';
  @override
  String get lineNumbersTitle => 'Regelnummers';
  @override
  String get lineNumbersSubtitle =>
      'Toon de kolom met regelnummers in de notitie-editor';
  @override
  String get readableLineLengthTitle => 'Leesbare regellengte';
  @override
  String get readableLineLengthSubtitle =>
      'De tekst van een notitie in een gecentreerde kolom houden in plaats van '
      'over de hele vensterbreedte';
  @override
  String get noteColumnWidthTitle => 'Kolombreedte';
  @override
  String get noteColumnWidthSubtitle =>
      'Hoe breed de kolom van de notitie is; 100% is de standaard';
  @override
  String get keyboardOnOpenTitle => 'Toetsenbord bij openen';
  @override
  String get keyboardOnOpenSubtitle =>
      'Toont het toetsenbord zodra een notitie opent. Als dit uit staat, bij '
      'de eerste tik.';
  @override
  String get editorKindSource => 'Markdown-brontekst';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'De tekst met zijn tekens, zoals # en **';
  @override
  String get editorKindWysiwygSubtitle => 'Opgemaakte tekst, direct bewerkt';
  @override
  String get editorKindLastOn => 'Minstens één editor moet aan blijven';
  @override
  String get settingsFolderToCreate => 'aan te maken';
  @override
  String get settingsFolderOnUse =>
      'Een ontbrekende map wordt gemaakt zodra die voor het eerst nodig is.';
  @override
  String get settingsFolderIsFile => 'Er is een bestand met deze naam';
  @override
  String get settingsFolderUnreadable => 'Kan niet worden gelezen';
  @override
  String get settingsSearchHint => 'Zoeken in instellingen';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 instelling gevonden' : '$count instellingen gevonden';
  @override
  String get settingsSearchNothing =>
      'Geen instelling heet zo. Probeer een korter woord, of open:';
  @override
  String get settingsSearchFeaturesHint => 'Alles wat je kunt inschakelen';
  @override
  String get settingsWordsThemes =>
      'donker, licht, donker thema, nachtmodus, kleuren';
  @override
  String get settingsWordsTextSize =>
      'grote tekst, kleine tekst, zoom, vergroten, grote letters';
  @override
  String get settingsWordsSpelling =>
      'spelling, spellingcontrole, typefouten, fouten, rode onderstreping';
  @override
  String get settingsWordsSync =>
      'back-up, reservekopie, cloud, wachtwoord, account, andere apparaten';
  @override
  String get settingsWordsShortcuts => 'toetsen, toetscombinaties, toetsenbord';
  @override
  String get settingsWordsFolders => 'pad, locatie, waar bestanden staan';
  @override
  String get settingsWordsClock => 'klok, uur';
  @override
  String get settingsWordsTray =>
      'minimaliseren, achtergrond, pictogram, sluitknop';
  @override
  String get settingsWordsFeatures =>
      'voorinstelling, inschakelen, uitschakelen, verbergen, vereenvoudigen';
  @override
  String get settingsWordsAbout =>
      'over, versie, informatie, hulp, probleem melden';
  @override
  String get settingsWordsProperties => 'metadata, kop, velden';
  @override
  String get settingsWordsOcr => 'scannen, foto, tekst uit afbeeldingen';
  @override
  String get settingsWordsTranscription =>
      'stem, dicteren, spraak naar tekst, opname';
  @override
  String get settingsWordsTrash =>
      'herstellen, terughalen, verwijderde notities, oude versies';
  @override
  String get settingsWordsReminders =>
      'meldingen, waarschuwingen, alarm, wekker';
  @override
  String get settingsWordsNavigation =>
      'onderste balk, tabbladen, menu, startpagina';
  @override
  String get settingsWordsStudy =>
      'flashcards, gespreide herhaling, stapels, herhalen';
  @override
  String get settingsWordsIndex =>
      'repareren, ontbrekende notities, zoeken vindt niets';
  @override
  String get settingsWordsDictionaries =>
      'betekenis, definitie, opzoeken, woordenschat';
  @override
  String get settingsToggleOn => 'Aan';
  @override
  String get settingsToggleOff => 'Uit';
  @override
  String settingTurnOnFirst(String setting) => 'Zet eerst “$setting” aan';
  @override
  String get switchToWysiwygTooltip => 'Over naar de WYSIWYG-editor';
  @override
  String get switchToSourceTooltip => 'Over naar de Markdown-brontekst';
  @override
  String get switchToSourceLabel => 'Bron';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Uiterlijk en lezen';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Uiterlijk van de editor';
  @override
  String get settingsEditorTidy => 'Markdown opruimen';
  @override
  String get settingsSectionReminders => 'Herinneringen';
  @override
  String get keyboardShortcutsTitle => 'Sneltoetsen';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliotheek $name';
  @override
  String get settingsGroupLibraryHint => 'geldt alleen voor deze bibliotheek';
  @override
  String get settingsGroupAppHint => 'geldt voor alle bibliotheken';
  @override
  String get settingsAreaGeneral => 'Algemeen';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Taal, systeemvak, updates' : 'Taal, updates';
  @override
  String get settingsAreaHelp => 'Hulp en info';
  @override
  String get settingsHelpHint =>
      'Opdrachten, Markdown-spiekbrief, wijzigingslog, diagnostiek';
  @override
  String get settingsAppearanceHint => 'Tekst, boeken, strips';
  @override
  String get settingsSectionDiagnostics => 'Diagnostiek';
  @override
  String get settingsAreaJournal => 'Dagboek en kalender';
  @override
  String get settingsJournalHint =>
      'Notities per dag, afspraken, herinneringen';
  @override
  String get settingsAreaIndex => 'Index en zoeken';
  @override
  String get settingsIndexHint => 'Pdf’s en boeken, de index herstellen';
  @override
  String get settingsSectionSearchMisses => 'Als zoeken een notitie niet vindt';
  @override
  String get reindexSubtitle =>
      'Leest de notities opnieuw van de schijf. Probeer dit eerst.';
  @override
  String get rebuildIndexSubtitle =>
      'Begint helemaal opnieuw. De notities blijven zoals ze zijn.';
  @override
  String get settingsAreaTransfer => 'Importeren, omzetten, exporteren';
  @override
  String get settingsSectionImport => 'Importeren';
  @override
  String get settingsSectionConvert => 'Omzetten';
  @override
  String get settingsSectionCalendars => 'Kalenders';
  @override
  String get settingsScopeDevice => 'alleen op dit apparaat';
  @override
  String get settingsScopeLibrary => 'voor deze bibliotheek, op elk apparaat';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Mappen en paden';
  @override
  String get settingsAreaTrashHistory => 'Prullenbak en chronologie';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Vereist een aangesloten fysiek toetsenbord';
  @override
  String get settingsSectionUpdates => 'Updates';
  @override
  String get autoUpdateTitle => 'Automatische updates';
  @override
  String get autoUpdateSubtitle =>
      'GitHub Releases controleren bij het opstarten en elke 6 uur';
  @override
  String get checkForUpdatesTitle => 'Controleren op updates';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version is beschikbaar';
  @override
  String get updateUpToDate => 'Niman is up-to-date';
  @override
  String get updateNoneFound => 'Nog geen nieuwe versie gevonden';
  @override
  String get updateCheckFailed => 'Controleren op updates mislukt';
  @override
  String get updateInstallerStarted => 'Installatieprogramma gestart';
  @override
  String updateDownloading(Object percent) => 'Downloaden… $percent%';
  @override
  String get updateLater => 'Later';
  @override
  String get updateInstallPermissionTitle =>
      'Installatie van de update toestaan';
  @override
  String get updateInstallPermissionBody =>
      'Android vraagt het één keer voordat Niman zijn eigen updates kan '
      'installeren. Zet "Toestaan van deze bron" aan voor Niman en kom terug: '
      'de installatie gaat verder.';
  @override
  String get updateOpenSettings => 'Instellingen openen';
  @override
  String get updateInstallerFailed => 'Het installatieprogramma ging niet open';
  @override
  String get updateInstallPermissionMissing =>
      'De update kan pas worden geïnstalleerd als Niman apps mag '
      'installeren. Het gedownloade bestand blijft bewaard: '
      'Downloaden installeert het zonder het opnieuw op te halen.';
  @override
  String get updateReleasePage => 'Releasepagina';
  @override
  String get updateTestingBuild =>
      'Testversies werken zichzelf niet bij: installeer de volgende met de '
      'hand.';
  @override
  String get updateFromAppStore => 'De App Store houdt Niman up-to-date.';
  @override
  String get updateFromReleasePage =>
      'Op een computer werkt Niman zichzelf niet bij: download de nieuwe '
      'versie van GitHub en installeer die zoals je deze hebt '
      'geïnstalleerd.';
  @override
  String get settingsSpellCheckTitle => 'Spellingscontrole';
  @override
  String get settingsSpellCheckSubtitle =>
      'Onderstreep foutjes terwijl je typt.';
  @override
  String get spellCheckDictionaryTitle => 'Woordenboek';
  @override
  String get spellCheckDictionarySystem => 'Systeemstandaard';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Woordenboeken kiezen';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Kies elke taal waarin deze bibliotheek is geschreven. Een woord '
      'slaat als een gekozen woordenboek het kent; zonder keuzes beslist de '
      'systeemtaal.';
  @override
  String get spellCheckNoDictionaries =>
      'Geen woordenboeken gevonden op dit systeem.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Spellingscontrole';
  @override
  String get spellCheckTitle => 'Spelling';
  @override
  String get spellCheckEmpty => 'Geen spelfouten.';
  @override
  String get spellLanguageLabel => 'Taal van de notitie';
  @override
  String get spellLanguageAuto => 'Talen van de bibliotheek';
  @override
  String get spellLanguageMissing =>
      'Geen woordenboek voor deze taal: de notitie wordt niet '
      'gecontroleerd.';
  @override
  String get spellCheckUnavailable =>
      'hunspell is niet geïnstalleerd op dit systeem.';
  @override
  String get spellCheckNoSuggestions => 'Geen suggesties';
  @override
  String spellCheckCount(int count) => '$count te controleren';
  @override
  String spellCheckLine(int line) => 'regel $line';
  @override
  String get addWordToDictionary => 'Toevoegen aan woordenlijst';
  @override
  String get spellCheckIgnore => 'Negeren';

  @override
  String indentWidthValue(int spaces) => '$spaces spaties';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Helderheid';
  @override
  String get themeBrightnessSubtitle =>
      'Licht, donker of wat het apparaat is ingesteld op';
  @override
  String get themeBrightnessSystem => 'Systeem';
  @override
  String get themeBrightnessDay => 'Licht';
  @override
  String get themeBrightnessNight => 'Donker';
  @override
  String get themeTitle => 'Thema';
  @override
  String get themePaletteSystem => 'Systeem';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => "Thema's";
  @override
  String get themesInUse => 'In gebruik';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nieuw thema';
  @override
  String get themeNewName => 'Naam';
  @override
  String get themeNewStartFrom => 'Beginnen met';
  @override
  String get themeNewRandom => 'Willekeurige kleuren';
  @override
  String get themeNameTaken => 'Er bestaat al een thema met deze naam';
  @override
  String themeDeleteBody(String name) =>
      '„$name” verwijderen? De kleuren zijn dan definitief weg.';
  @override
  String get themeDuplicate => 'Dupliceren';
  @override
  String get themeMenuTooltip => 'Thema-acties';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Bewerken';
  @override
  String get themeEditorTitle => 'Thema bewerken';
  @override
  String get themeEditorChrome => 'Interface';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Takenlijsten (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalender';
  @override
  String get calendarNewEvent => 'Nieuwe gebeurtenis';
  @override
  String get calendarAdd => 'Toevoegen';
  @override
  String get calendarEndOptional => 'Einde optioneel';
  @override
  String get calendarRemindMe => 'Herinner me';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min vooraf';
  @override
  String get calendarLinePreview => 'De regel, zoals die wordt geschreven';
  @override
  String get calendarAddEvent => 'Gebeurtenis toevoegen';
  @override
  String get calendarOpenInFile => 'Openen in calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Herinnering om $time';
  @override
  String get calendarEndsNever => 'Eindigt nooit';
  @override
  String calendarEndsOn(String date) => 'Eindigt op $date';
  @override
  String get calendarSkipAction => 'Overslaan';
  @override
  String get calendarScopeEditTitle => 'Terugkerende gebeurtenis bewerken';
  @override
  String get calendarScopeDeleteTitle => 'Terugkerende gebeurtenis verwijderen';
  @override
  String get calendarScopeThis => 'Deze gebeurtenis';
  @override
  String get calendarScopeFollowing => 'Deze en volgende gebeurtenissen';
  @override
  String get calendarScopeAll => 'Alle gebeurtenissen';
  @override
  String get calendarEventDay => 'Dag';
  @override
  String get journalCalendarTitle => 'Kalender';
  @override
  String get journalCalendarNewTabTitle =>
      'Dagboeknotities openen in een nieuw tabblad';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Een dagboeknotitie die je vanuit de kalender opent, krijgt een '
      'eigen tabblad in plaats van de open notitie te vervangen. Op een '
      'telefoon blijven alle notities sowieso open.';
  @override
  String get journalEventTimesTitle => 'Gebeurtenistijden';
  @override
  String get journalEventTimesSubtitle =>
      'Zoals geschreven in het bestand, of als een klok in uw tijdzone';
  @override
  String get journalEventTimesWritten => 'Zoals geschreven';
  @override
  String get journalEventTimesClock => 'Klok';
  @override
  String get themeEditorRolesHint =>
      'Elke kleur heet zoals het geëxporteerde bestand hem noemt';
  @override
  String get themeEditorDiscardTitle => 'Wijzigingen verwerpen';
  @override
  String get themeEditorDiscardBody =>
      'De kleuren die je hebt gewijzigd worden niet opgeslagen';
  @override
  String get themeEditorDiscard => 'Verwerpen';
  @override
  String get themeEditorBadColor => 'Gebruik #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exporteren';
  @override
  String themeExportDone(String where) => 'Thema geëxporteerd naar $where';
  @override
  String themeFileFailed(String error) =>
      'Het thema kon niet worden verplaatst: $error';
  @override
  String get themeImport => 'Importeren';
  @override
  String get themeImportInvalid => 'Dit bestand is geen Niman-thema';
  @override
  String themeImportVersion(int version) =>
      'Dit thema komt uit een nieuwere Niman (versie $version)';
  @override
  String themeImportBadRole(String role) =>
      'Het bestand geeft geen kleur voor „$role”';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Interface-tekstgrootte';
  @override
  String get uiTextScaleSubtitle =>
      'De boom, de tabbladen en de dialoogvensters; bovenop de '
      'systeeminstelling';
  @override
  String get noteTextScaleTitle => 'Notitie-tekstgrootte';
  @override
  String get noteTextScaleSubtitle =>
      'De editor en het voorbeeld, die altijd overeenkomen';
  @override
  String get sourceFontTitle => 'Lettertype van de broneditor';
  @override
  String get sourceFontSubtitle =>
      'Het lettertype van het bronvenster; de voorvertoning houdt dat van de '
      'notitie';
  @override
  String get sourceFontMonospace => 'Monospatie';
  @override
  String get sourceFontSansSerif => 'Zonder schreven';
  @override
  String get sourceFontSerif => 'Met schreven';
  @override
  String get epubLookTitle => 'Uiterlijk van boeken';
  @override
  String get epubLookSubtitle =>
      'Thema, lettertype en tekstgrootte van EPUB-boeken, los van de notities';
  @override
  String get epubSameAsApp => 'Zoals de app';
  @override
  String get epubFontTitle => 'Lettertype';
  @override
  String get epubFontSerif => 'Schreef';
  @override
  String get epubFontSans => 'Schreefloos';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Tekstgrootte';
  @override
  String get epubScopeThis => 'Dit boek';
  @override
  String get epubScopeAll => 'Alle boeken';
  @override
  String get epubScopeThisHint =>
      'Wat je hier wijzigt, geldt alleen voor dit boek';
  @override
  String get epubScopeAllHint => 'Voor boeken zonder eigen keuzes';
  @override
  String get epubUseSharedLook => 'Waarden van alle boeken gebruiken';
  @override
  String get epubThemeForAll => 'Dit tabblad geldt voor alle boeken';
  @override
  String get epubTwoPagesTitle => "Twee pagina's op een breed scherm";
  @override
  String get epubHyphenateTitle => 'Woordafbreking';
  @override
  String get epubHyphenateMissing =>
      'Niet beschikbaar voor de taal van dit boek';
  @override
  String get epubIndentTitle => 'Inspringing eerste regel';
  @override
  String get epubWeightTitle => 'Dikte van de tekst';
  @override
  String get epubWeightOnlyLiterata => 'Alleen met Literata';
  @override
  String get epubTabText => 'Tekst';
  @override
  String get epubTabParagraphs => "Alinea's";
  @override
  String get epubTabPage => 'Pagina';
  @override
  String get epubLetterSpacingTitle => 'Ruimte tussen letters';
  @override
  String get epubWordSpacingTitle => 'Ruimte tussen woorden';
  @override
  String get epubLineSpacingTitle => 'Regelafstand';
  @override
  String get epubParagraphSpacingTitle => "Ruimte tussen alinea's";
  @override
  String get epubMarginTitle => 'Marges';
  @override
  String get epubColumnAsNotes => 'Zoals de notities';
  @override
  String get epubJustifyTitle => 'Uitgevulde tekst';
  @override
  String get epubSpacingNone => 'Geen';
  @override
  String get epubResetTab => 'Dit tabblad herstellen';
  @override
  String get epubColumnFull => 'De tekst vult het scherm al';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% van het boek · hoofdstuk $chapter van $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Hoofdstuk ≈ $chapter · Boek ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours u $minutes min';
  @override
  String get epubProgressShowBook => 'Voortgang in het boek tonen';
  @override
  String get epubProgressShowTime => 'Resterende tijd tonen';
  @override
  String get epubProgressShowChapter => 'Voortgang in het hoofdstuk tonen';
  @override
  String get epubMoreTooltip => 'Meer voor dit boek';

  @override
  String get epubEditAction => 'Tekst bewerken';

  @override
  String get epubEditFromHere => 'Vanaf hier bewerken';

  @override
  String get epubEditPreviousChapter => 'Vorig hoofdstuk';

  @override
  String get epubEditNextChapter => 'Volgend hoofdstuk';

  @override
  String get epubEditChecking => 'Controleren of dit boek kan worden bewerkt…';

  @override
  String get epubEditNeedsLibrary =>
      'Voeg het boek toe aan de bibliotheek om het te bewerken.';

  @override
  String get epubEditProtected =>
      'Dit boek is beveiligd (DRM): het kan niet worden bewerkt.';

  @override
  String get epubEditSigned =>
      'Dit boek is ondertekend door de uitgever: een wijziging zou de '
      'handtekening verbreken.';

  @override
  String get epubEditUnsupportedZip =>
      'Het bestand van dit boek is zo opgebouwd dat het niet veilig kan '
      'worden herschreven.';

  @override
  String get epubEditNotABook => 'Dit bestand is geen EPUB-boek.';

  @override
  String get epubEditUnreadable =>
      'Dit boek kon niet worden gelezen om het te controleren.';

  @override
  String epubEditLocked(String reason) => 'Alleen-lezen: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Dit hoofdstuk kan niet worden bewerkt: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Geen wijzigingen'
      : count == 1
      ? '1 alinea gewijzigd'
      : '$count alinea’s gewijzigd';

  @override
  String get epubEditDraftKept => 'Concept bewaard op dit apparaat';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 alinea om op te slaan' : '$count alinea’s om op te slaan';

  @override
  String get epubEditStripMerged =>
      'Het boek is gewijzigd nadat je deze wijzigingen schreef. Ze zijn '
      'opnieuw toegepast waar de tekst hetzelfde is.';

  @override
  String get epubEditContinue => 'Verder bewerken';

  @override
  String get epubEditDiscard => 'Verwerpen';

  @override
  String get epubEditDiscardTitle => 'De wijzigingen verwerpen?';

  @override
  String get epubEditDiscardBody =>
      'De niet-opgeslagen wijzigingen in dit boek gaan verloren. Dit kan niet '
      'ongedaan worden gemaakt.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 van je alinea’s kon niet in het gewijzigde boek worden geplaatst'
      : '$count van je alinea’s konden niet in het gewijzigde boek worden '
            'geplaatst';

  @override
  String get epubEditShow => 'Tonen';

  @override
  String get epubEditUnplacedTitle =>
      'Alinea’s die niet konden worden geplaatst';

  @override
  String get epubEditUnplacedBody =>
      'Het boek is gewijzigd nadat je deze schreef. Ze blijven hier bewaard '
      'tot je ze op hun plek zet of negeert.';

  @override
  String get epubEditCopy => 'Kopiëren';

  @override
  String get epubEditDismiss => 'Negeren';

  @override
  String get epubEditBookChanged =>
      'Het boek is op schijf gewijzigd sinds het werd geopend. Het wordt '
      'opnieuw gelezen.';

  @override
  String get epubEditLoadFailed =>
      'Dit hoofdstuk kon niet worden geopend om te bewerken.';

  @override
  String epubEditEditorLabel(String chapter) => '$chapter bewerken';

  @override
  String get epubEditLineBreak => 'Regeleinde in de alinea';

  @override
  String get epubEditNewParagraph => 'Nieuwe alinea';

  @override
  String get epubEditLeaveTitle => 'Weggaan met niet-opgeslagen wijzigingen?';

  @override
  String get epubEditLeaveBody =>
      'Je wijzigingen zijn nog niet in het boek opgeslagen. Bewaar ze als '
      'concept op dit apparaat om later verder te gaan, of verwerp ze: dat kan '
      'niet ongedaan worden gemaakt.';

  @override
  String get epubEditLeaveKeep => 'Concept bewaren en weggaan';

  @override
  String get epubEditPreviousChange => 'Vorige wijziging';

  @override
  String get epubEditNextChange => 'Volgende wijziging';

  @override
  String get epubEditNoChangeToShow =>
      'Er is niets te tonen in de tekst: de resterende wijzigingen zijn '
      'alinea’s die je hebt verwijderd.';

  @override
  String get epubEditReadTooltip =>
      'Terug naar lezen. Je wijzigingen blijven als concept op dit apparaat.';

  @override
  String get epubEditSaveTooltip =>
      'Bekijk de wijzigingen en sla ze daarna op in het boek';

  @override
  String get epubEditCancelTooltip =>
      'De editor verlaten. Als er wijzigingen zijn, kies je wat ermee gebeurt.';

  @override
  String get epubReplaceTitle => 'Vervangen in het boek';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 resultaat' : '$hits resultaten'} in '
      '${chapters == 1 ? '1 hoofdstuk' : '$chapters hoofdstukken'}';

  @override
  String epubReplaceChosen(int count) => '$count gekozen';

  @override
  String get epubReplaceChooseAll => 'Alle resultaten kiezen';

  @override
  String get epubReplaceScope =>
      'Er wordt gezocht in koppen, alinea’s, lijstitems, citaten en '
      'voetnoten; niet in tabellen en code.';

  @override
  String epubReplaceButton(int count) => 'De $count gekozen vervangen';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” wordt “$after”';

  @override
  String epubReplaceDone(int count) => 'Vervangen: $count.';

  @override
  String epubReplaceLeft(int count) => 'Niet vervangen: $count';

  @override
  String get epubReplaceWhyLocked => 'in tekst die niet kan worden bewerkt';

  @override
  String get epubReplaceWhyChanged => 'de tekst is intussen gewijzigd';

  @override
  String get epubReplaceWhyEmpties => 'er zou niets van de alinea overblijven';

  @override
  String get epubReplaceWhyLink => 'een link zou zonder tekst achterblijven';

  @override
  String get epubReplaceWhyUnwritable =>
      'de woorden kunnen daar niet worden geschreven';

  @override
  String get epubReplaceWhyUnopened => 'het hoofdstuk kon niet worden geopend';

  @override
  String get epubLockBytes =>
      'de tekst kan niet byte voor byte worden teruggeschreven';

  @override
  String get epubLockNotXml => 'het hoofdstuk is niet correct opgebouwd';

  @override
  String get epubLockNoBody => 'het hoofdstuk heeft geen hoofdtekst';

  @override
  String get epubLockNotTraced =>
      'de plaats ervan in het boek is niet gevonden';

  @override
  String get epubLockSeveralElements =>
      'het bestaat uit meerdere elementen van het boek';

  @override
  String get epubLockMergedCells => 'een tabel met samengevoegde cellen';

  @override
  String get epubLockNestedTable => 'een tabel in een tabel';

  @override
  String get epubLockUnevenRows =>
      'een tabel waarvan de rijen een verschillend aantal cellen hebben';

  @override
  String get epubLockSvg => 'een vectortekening';

  @override
  String get epubLockFormula => 'een formule';

  @override
  String get epubLockForeign =>
      'het bevat een element dat de tekst niet kan bewaren';

  @override
  String get epubLockMissingPicture => 'een afbeelding die het boek niet heeft';

  @override
  String get epubLockCode => 'code';

  @override
  String get epubLockTerm => 'een term uit een definitielijst';

  @override
  String get epubLockCallout => 'een uitgelicht kader of een diagram';

  @override
  String get epubLockTextAfterList => 'woorden na een geneste lijst';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'een HTML-blok';

  @override
  String get epubLockLinkDefinition => 'een linkdefinitie';

  @override
  String get epubLockColumns => 'kolommen';

  @override
  String get epubLockAppBlock => 'een blok dat een boek niet kan bevatten';

  @override
  String get epubLockContents => 'de inhoudsopgave van het boek';

  @override
  String epubFailNotStorable(String what) =>
      'Een boek kan dit niet opslaan: $what.';

  @override
  String get epubFailNoteAdded =>
      'Een voetnoot kan niet worden toegevoegd: de voetnoten van een '
      'hoofdstuk zijn die van het boek.';

  @override
  String get epubFailNoteStillCited =>
      'De tekst van een voetnoot is verwijderd terwijl het hoofdstuk er nog '
      'naar verwijst.';

  @override
  String get epubFailDanglingNote =>
      'Er is een verwijzing naar een voetnoot die niet bestaat.';

  @override
  String get epubFailTableColumns =>
      'De kolommen van een tabel kunnen niet worden toegevoegd of verwijderd.';

  @override
  String get epubFailTableAlignment =>
      'De kolommen van een tabel kunnen geen uitlijning krijgen.';

  @override
  String get epubFailTaskBox =>
      'Een selectievakje kan niet aan een lijstitem worden toegevoegd of '
      'ervan worden verwijderd.';

  @override
  String get epubFailKindChange => 'Een blok kan niet dit soort blok worden.';

  @override
  String get epubFailNoPlace =>
      'Er is in het hoofdstuk geen plaats voor dit blok.';

  @override
  String get epubFailFormatting =>
      'De opmaak van deze alinea kan niet worden gewijzigd.';

  @override
  String get epubFailRunsMerge =>
      'Als dit wordt verwijderd, lopen de tekst aan beide kanten ineen tot '
      'één alinea.';

  @override
  String get epubFailItemShape =>
      'Een lijstitem of een voetnoot kan maar één blok bevatten.';

  @override
  String get epubFailEmptyChapter =>
      'Het hoofdstuk zou zonder tekst achterblijven.';

  @override
  String get epubFailUnreadable =>
      'Een blok van het boek kon niet veilig worden gelezen.';

  @override
  String get epubFailMismatch =>
      'Het hoofdstuk zou niet worden teruggelezen zoals het is geschreven.';

  @override
  String get epubFailMalformed =>
      'Het hoofdstuk zou niet correct zijn opgebouwd.';

  @override
  String get epubEditElsewhere => 'Dit boek wordt op een andere plek bewerkt.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 alinea gewijzigd in “$book”'
      : '$count alinea’s gewijzigd in “$book”';

  @override
  String get epubReviewWorking => 'Je wijzigingen worden gelezen…';

  @override
  String get epubReviewKindChanged => 'Gewijzigd';

  @override
  String get epubReviewKindReformatted => 'Opmaak gewijzigd';

  @override
  String get epubReviewKindAdded => 'Toegevoegd';

  @override
  String get epubReviewKindRemoved => 'Verwijderd';

  @override
  String get epubReviewKindMoved => 'Verplaatst';

  @override
  String get epubReviewBefore => 'Voor';

  @override
  String get epubReviewAfter => 'Na';

  @override
  String get epubReviewUndo => 'Deze wijziging ongedaan maken';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 markering in je notities wordt bijgewerkt'
      : '$count markeringen in je notities worden bijgewerkt';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 markering blijft in zijn notitie staan, zonder plek in het boek'
      : '$count markeringen blijven in hun notities staan, zonder plek in het '
            'boek';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 markering volgt de tekst'
      : '$count markeringen volgen de tekst';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 aantekening volgt de tekst'
      : '$count aantekeningen volgen de tekst';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 bladwijzer volgt de tekst'
      : '$count bladwijzers volgen de tekst';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 link naar dit boek wordt bijgewerkt'
      : '$count links naar dit boek worden bijgewerkt';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 passage heeft geen plek meer in het boek. De markering blijft in '
            'de notitie staan.'
      : '$count passages hebben geen plek meer in het boek. De markeringen '
            'blijven in de notities staan.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citaat dat je in je notities hebt gewijzigd, blijft zoals het is.'
      : '$count citaten die je in je notities hebt gewijzigd, blijven zoals '
            'ze zijn.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 notitie kon niet worden gelezen. Bij het opslaan wordt het opnieuw '
            'geprobeerd.'
      : '$count notities konden niet worden gelezen. Bij het opslaan wordt '
            'het opnieuw geprobeerd.';

  @override
  String get epubReviewTrash =>
      'Het boek zoals het was gaat naar de prullenbak, waar je het kunt '
      'herstellen.';

  @override
  String epubReviewSyncSize(String size) =>
      'De synchronisatie verstuurt het hele bestand opnieuw ($size).';

  @override
  String get epubReviewNoTrash =>
      'De prullenbak staat uit: er is geen weg terug naar het boek zoals het '
      'was.';

  @override
  String get epubReviewNoTrashConfirm => 'Opslaan zonder weg terug';

  @override
  String get epubReviewCannot => 'Deze alinea kan niet worden geschreven';

  @override
  String get epubReviewGoTo => 'Naar de alinea gaan';

  @override
  String get epubReviewSave => 'Opslaan in het boek';

  @override
  String get epubReviewDiscardAll => 'Alles verwerpen';

  @override
  String get epubReviewKeepWriting => 'Verder schrijven';

  @override
  String get epubCoverMenu => 'Omslag instellen…';

  @override
  String get epubCoverTitle => 'Omslag instellen';

  @override
  String get epubCoverCurrent => 'Huidige omslag';

  @override
  String get epubCoverNew => 'Nieuwe omslag';

  @override
  String get epubCoverChoose => 'Een afbeelding kiezen…';

  @override
  String get epubCoverFromLibrary => 'Uit de bibliotheek…';

  @override
  String get epubCoverPaste => 'Een afbeelding plakken';

  @override
  String get epubCoverLink => 'Adres van een afbeelding';

  @override
  String get epubCoverClipboardEmpty =>
      'Er staat geen afbeelding op het klembord.';

  @override
  String get epubCoverNotAPicture =>
      'Dit is geen afbeelding die Niman kan lezen.';

  @override
  String get epubCoverTooLarge => 'Deze afbeelding is te groot.';

  @override
  String get epubRewriteUnsaved =>
      'Dit boek wordt bewerkt of heeft wijzigingen die niet zijn opgeslagen. '
      'Sla ze op of verwerp ze en probeer het daarna opnieuw.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Het boek is intussen op schijf gewijzigd en er is niets geschreven. '
      'Probeer het opnieuw.';

  @override
  String get epubCoverSet => 'Omslag ingesteld.';

  @override
  String get epubCoverSetTrash =>
      'Omslag ingesteld. Het boek zoals het was staat in de prullenbak.';

  @override
  String get epubDetailsMenu => 'Details bewerken…';

  @override
  String get epubDetailsTitle => 'Details bewerken';

  @override
  String get epubDetailsTitleMissing => 'Een boek heeft een titel nodig.';

  @override
  String get epubDetailsAddAuthor => 'Auteur toevoegen';

  @override
  String get epubDetailsSortedAs => 'Gesorteerd als';

  @override
  String get epubDetailsNumber => 'Nummer';

  @override
  String get epubDetailsNumberWrong =>
      'Schrijf een getal, bijvoorbeeld 3 of 2.5.';

  @override
  String get epubDetailsYear => 'Jaar';

  @override
  String get epubDetailsYearWrong =>
      'Schrijf het jaar in cijfers, bijvoorbeeld 1923.';

  @override
  String get epubDetailsPublisher => 'Uitgever';

  @override
  String get epubDetailsLanguageWrong =>
      'Schrijf een taalcode, bijvoorbeeld nl, en of pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identificatie: $id';

  @override
  String get epubDetailsSubjects => 'Onderwerpen';

  @override
  String get epubDetailsAddSubject => 'Onderwerp toevoegen';

  @override
  String get epubDetailsDescriptionNote =>
      'Deze beschrijving heeft opmaak, die verloren gaat als je haar wijzigt.';

  @override
  String get epubDetailsSavedTrash =>
      'Opgeslagen in het boek. Het boek zoals het was staat in de prullenbak.';

  @override
  String get epubContentsDamaged =>
      'De inhoudsopgave van dit boek staat in een bestand met fouten en kan '
      'niet worden bewerkt.';

  @override
  String get epubContentsEdit => 'Inhoud bewerken';

  @override
  String get epubContentsNone => 'Dit boek heeft geen inhoudsopgave.';

  @override
  String get epubContentsAddHere => 'Hier een item toevoegen';

  @override
  String get epubContentsFind => 'De koppen in de tekst zoeken';

  @override
  String get epubContentsNoHeadings =>
      'De tekst heeft geen koppen die niet al in de inhoud staan.';

  @override
  String get epubContentsNote =>
      'Een item verwijderen verwijdert het hoofdstuk niet: de tekst, de '
      'markeringen en de links blijven waar ze zijn.';

  @override
  String get epubContentsNotShown =>
      'Niet zichtbaar tijdens het lezen: het heeft geen titel of niets om te '
      'openen.';

  @override
  String get epubContentsFromText => 'Uit de tekst';

  @override
  String get epubContentsDiffers =>
      'Dit boek heeft twee inhoudsopgaven, voor nieuwere en voor oudere '
      'lezers, en ze zeggen niet hetzelfde. Na het opslaan wel.';

  @override
  String get epubContentsOnlyStart =>
      'In dit hoofdstuk kan niets worden gemarkeerd, dus het item opent bij '
      'het begin ervan.';

  @override
  String get epubContentsEmpty =>
      'Een inhoudsopgave heeft minstens één item nodig.';

  @override
  String epubContentsLevel(int level) => 'Niveau $level';

  @override
  String get shelfDescriptionMore => 'Meer tonen';

  @override
  String get shelfDescriptionLess => 'Minder tonen';

  @override
  String get epubReviewUnplacedNote => 'Niet geplaatst: blijft in je concept';

  @override
  String get epubReviewEmpty => 'Er is niets om op te slaan.';

  @override
  String get epubReviewBroken => 'De wijzigingen konden niet worden bekeken.';

  @override
  String get epubReviewBrokenChanged =>
      'Het boek is op schijf gewijzigd. Ga terug naar de editor: het boek '
      'wordt opnieuw gelezen.';

  @override
  String get epubSaving => 'Opslaan…';

  @override
  String get epubSaved => 'Opgeslagen in het boek.';

  @override
  String get epubSaveChanged =>
      'Het boek is op schijf gewijzigd terwijl je schreef. Je wijzigingen '
      'zijn toegepast op de nieuwe tekst: bekijk ze en sla opnieuw op.';

  @override
  String get epubSaveUnverified =>
      'Het nieuwe boek kwam niet overeen met het oude, dus er is niets '
      'gewijzigd.';

  @override
  String get epubSaveRefused =>
      'Dit boek kan niet meer worden bewerkt, dus er is niets gewijzigd.';

  @override
  String get epubSaveUnwritable =>
      'Het boek kon niet worden geschreven: er is geen ruimte of toestemming. '
      'Er is niets gewijzigd.';

  @override
  String get epubSaveStale =>
      'De tekst is gewijzigd terwijl de wijzigingen werden gecontroleerd. '
      'Bekijk ze en sla opnieuw op.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Het boek is opgeslagen, maar 1 notitie kon niet worden bijgewerkt.'
      : 'Het boek is opgeslagen, maar $count notities konden niet worden '
            'bijgewerkt.';

  @override
  String get epubSaveTryAgain => 'Opnieuw proberen';

  @override
  String get epubSaveUnexpected =>
      'Het boek kon niet worden opgeslagen. Er is niets gewijzigd; de details '
      'staan in het logboek.';

  @override
  String get epubShowControlsHint => 'Bediening tonen';
  @override
  String get epubStatusClockTitle => 'Tijd op volledig scherm';
  @override
  String get epubStatusBatteryTitle => 'Batterij op volledig scherm';
  @override
  String get epubStatusSubtitle =>
      'Tijdens het lezen van een boek op volledig scherm';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Voorlezen';
  @override
  String get readAloudFromHere => 'Vanaf hier voorlezen';
  @override
  String get readAloudStop => 'Voorlezen stoppen';
  @override
  String get readAloudPrevious => 'Vorige alinea';
  @override
  String get readAloudNext => 'Volgende alinea';
  @override
  String get readAloudPause => 'Pauzeren';
  @override
  String get readAloudResume => 'Hervatten';
  @override
  String readAloudSpeed(String speed) => 'Snelheid $speed';
  @override
  String get readAloudSpeedTitle => 'Snelheid';
  @override
  String get readAloudVoice => 'Stem';
  @override
  String get readAloudVoiceTitle => 'Stem en snelheid';
  @override
  String readAloudVoiceNumber(int n) => 'Stem $n';
  @override
  String get readAloudDefault => 'Standaardstem';
  @override
  String get readAloudLanguage => 'Taal';
  @override
  String get readAloudFromBook => 'uit het boek';
  @override
  String get readAloudOnDevice => 'op het apparaat';
  @override
  String get readAloudNeedsNetwork => 'heeft netwerk nodig';
  @override
  String readAloudListen(String voice) => '$voice beluisteren';
  @override
  String get readAloudSettings => 'Instellingen voor tekst-naar-spraak';
  @override
  String get readAloudBackToVoice => 'Terug naar de stem';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · alinea $paragraph van $paragraphs';
  @override
  String get readAloudPaused => 'Gepauzeerd';
  @override
  String get readAloudDeviceVoice => 'apparaatstem';
  @override
  String readAloudNoVoiceTitle(String language) => 'Geen stem in het $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Dit boek is in het $language, maar het apparaat heeft er geen stem '
      'voor. Je kunt er een installeren in de tekst-naar-spraakinstellingen '
      'van het systeem, of het laten voorlezen met de standaardstem.';
  @override
  String get readAloudUseDefault => 'Standaardstem gebruiken';
  @override
  String get readAloudInstallVoice => 'Een stem installeren';
  @override
  String get readAloudSample => 'Zo leest deze stem.';
  @override
  String get readAloudChannel => 'Voorlezen';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Linkformaat';
  @override
  String get linkTypeSubtitle => 'Wat de linkknop in de editor invoegt';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Links bijwerken na hernoemen of verplaatsen';
  @override
  String get linkUpdateSubtitle =>
      'Wat er gebeurt met links naar een notitie of map die is hernoemd of '
      'verplaatst';
  @override
  String get linkUpdateAutomatic => 'Automatisch';
  @override
  String get linkUpdateAsk => 'Elke keer vragen';
  @override
  String get linkUpdateNever => 'Nooit';
  @override
  String get linkUpdateAskTitle => 'Links bijwerken?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notities die naar het verplaatste verwijzen: $notes. Hun links '
      'bijwerken?';
  @override
  String get linkUpdateConfirm => 'Bijwerken';
  @override
  String get linkUpdateKeep => 'Ongewijzigd laten';
  @override
  String get newItemLocationTitle => 'Nieuwe notities en mappen komen in';
  @override
  String get newItemLocationRoot => 'Bibliotheek-wortel';
  @override
  String get newItemLocationOpenNote => 'Map van de geopende notitie';
  @override
  String get indentWidthTitle => 'Inspringbreedte';
  @override
  String get indentWidthSubtitle =>
      'Spaties die per inspringingsniveau in de editor worden toegevoegd';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Taal';
  @override
  String get languageSubtitle => 'De taal van de tekst van de app zelf';
  @override
  String get languageSystem => 'Systeem';
  @override
  String get weekStartTitle => 'Eerste dag van de week';
  @override
  String get weekStartSubtitle =>
      "Waar de agenda's de week beginnen. Standaard die van het systeem; een "
      'hier gekozen dag geldt op elk apparaat van de bibliotheek.';
  @override
  String get weekStartSystem => 'Systeem';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Item toevoegen';
  @override
  String get listAddTooltip => 'Item toevoegen';
  @override
  String get listEmpty => 'Nog geen items';
  @override
  String get listDragHandleLabel => 'Item van plaats verwisselen';
  @override
  String get shoppingListName => 'Boodschappenlijst';
  @override
  String get checklistName => 'Checklist';
  @override
  String get shoppingQuantityLabel => 'Aantal';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Nog geen opnamen';
  @override
  String get audioRecord => 'Opnemen';
  @override
  String get audioStop => 'Stoppen';
  @override
  String get audioPlay => 'Afspelen';
  @override
  String get audioDelete => 'Opname verwijderen';
  @override
  String get audioImport => 'Audiobestand importeren';
  @override
  String get audioRecording => 'Opnemen…';
  @override
  String get audioPermissionDenied =>
      'Microfoontoegang geweigerd — nodig om op te nemen.';
  @override
  String get newAudioNoteTitle => 'Nieuwe spraaknotitie';
  @override
  String get newAudioNoteDefault => 'Mijn opname';
  @override
  String get showAudioTooltip => 'Opnamen tonen';
  @override
  String get audioMessageHint => 'Schrijf een notitie…';
  @override
  String get audioSend => 'Versturen';
  @override
  String get audioRename => 'Opname hernoemen';
  @override
  String get audioDescriptionHint => 'Beschrijf deze opname…';
  @override
  String get audioEditDescription => 'Omschrijving bewerken';
  @override
  String get audioCopyDescription => 'Omschrijving kopiëren';
  @override
  String get audioDescriptionCopied => 'Omschrijving gekopieerd';
  @override
  String get audioDeleteNote => 'Notitie verwijderen';
  @override
  String get audioEditNote => 'Notitie bewerken';
  @override
  String get audioPause => 'Pauzeren';
  @override
  String get audioSpeed => 'Afspeelsnelheid';
  @override
  String get audioEditTitle => 'Titel bewerken';
  @override
  String get audioTitleHint => 'Titel voor deze opname…';
  @override
  String audioUntitled(int n) => 'Opname $n';
  @override
  String get audioMoreActions => 'Meer acties';
  @override
  String get audioDiscardRecording => 'Opname weggooien';
  @override
  String get audioPauseRecording => 'Opname pauzeren';
  @override
  String get audioResumeRecording => 'Opname hervatten';
  @override
  String get audioRecordingPaused => 'Gepauzeerd';
  @override
  String get audioSavingRecording => 'Opslaan…';

  @override
  String get audioSlideUpToLock => 'Veeg omhoog om te vergrendelen';
  @override
  String get audioPlayFailed => 'Audio kon niet worden afgespeeld';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Snelnotitie';
  @override
  String get trayOpen => 'Niman openen';
  @override
  String get trayQuit => 'Afsluiten';
  @override
  String get closeToTrayTitle => 'Sluiten naar het systeemvak';
  @override
  String get closeToTraySubtitle =>
      'De × van het venster verbergt Niman en laat het doorlopen, zodat '
      'herinneringen blijven komen. Afsluiten gaat via het menu van het '
      'pictogram.';
  @override
  String get shortcutNewTodo => 'Nieuwe taak';
  @override
  String get shortcutNewNote => 'Nieuwe notitie';
  @override
  String get shortcutNewList => 'Nieuwe lijst';
  @override
  String get shortcutNewAudio => 'Nieuwe spraaknotitie';
  @override
  String get shortcutToggleSidebar => 'Bestandsboom tonen of verbergen';
  @override
  String get shortcutCloseTab => 'Huidige notitie sluiten';
  @override
  String get shortcutReopenTab => 'Gesloten tabblad heropenen';
  @override
  String get shortcutNextTab => 'Volgende open notitie';
  @override
  String get shortcutPreviousTab => 'Vorige open notitie';
  @override
  String get shortcutNoteBack => 'Terug';
  @override
  String get shortcutNoteForward => 'Vooruit';
  @override
  String get shortcutEditorSection => 'In de editor';
  @override
  String get shortcutFormatSection => 'Opmaak';
  @override
  String get shortcutCursorSection => 'Cursor en selectie';
  @override
  String get cursorWordLeft => 'Woord links';
  @override
  String get cursorWordRight => 'Woord rechts';
  @override
  String get cursorRowStart => 'Begin van de weergegeven regel';
  @override
  String get cursorRowEnd => 'Einde van de weergegeven regel';
  @override
  String get cursorLineStart => 'Begin van de regel';
  @override
  String get cursorLineEnd => 'Einde van de regel';
  @override
  String get cursorNoteStart => 'Begin van de notitie';
  @override
  String get cursorNoteEnd => 'Einde van de notitie';
  @override
  String get cursorParagraphUp => 'Vorige alinea';
  @override
  String get cursorParagraphDown => 'Volgende alinea';
  @override
  String get cursorPageUp => 'Pagina omhoog';
  @override
  String get cursorPageDown => 'Pagina omlaag';
  @override
  String get cursorDeleteWordBefore => 'Woord ervoor verwijderen';
  @override
  String get cursorDeleteWordAfter => 'Woord erna verwijderen';
  @override
  String get cursorDeleteToLineStart => 'Verwijderen tot begin van regel';
  @override
  String get cursorDeleteToLineEnd => 'Verwijderen tot einde van regel';
  @override
  String cursorSelect(String what) => 'Selecteren: $what';
  @override
  String get shortcutFind => 'Zoeken';
  @override
  String get shortcutReplace => 'Vinden en vervangen';
  @override
  String get shortcutSavingNote =>
      'Wijzigingen worden automatisch opgeslagen, dus er is geen sneltoets '
      'voor opslaan.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Laden…';
  @override
  String get noteStatusSaving => 'Opslaan…';
  @override
  String get noteStatusUnsaved => 'Niet opgeslagen';
  @override
  String get noteStatusSaved => 'Opgeslagen';
  @override
  String get noteStatusError => 'Fout';
  @override
  String get noteStatusSaveFailed => 'Niet opgeslagen · opnieuw proberen';
  @override
  String get noteSaveFailedSnack =>
      'Deze notitie kon niet worden opgeslagen. Niman probeert het opnieuw.';
  @override
  String get noteStatusGone => 'Niet op schijf · opnieuw opslaan';
  @override
  String get noteGoneSnack =>
      'Deze notitie staat niet meer op de schijf. De tekst blijft hier '
      'bewaard – tik op de status om hem opnieuw op te slaan.';
  @override
  String noteHeldSaveFailed(String name) =>
      '"$name" kon niet worden opgeslagen. De tekst blijft in het '
      'geheugen bewaard.';
  @override
  String get noteChangedOnDisk =>
      'Een ander programma heeft deze notitie gewijzigd. Die versie staat in '
      'de geschiedenis.';
  @override
  String get noteNotText =>
      'Dit bestand is geen tekstnotitie, dus Niman kan het hier niet tonen.';
  @override
  String get noteReadAsWindows1252 =>
      'Dit bestand is geen UTF-8, dus het is gelezen als Windows-1252. Bij '
      'het opslaan wordt het als UTF-8 geschreven.';
  @override
  String get noteLoadFailed => 'Deze notitie kon niet worden geopend.';
  @override
  String get noteLoadMissing =>
      'Het bestand van deze notitie staat niet meer op de schijf.';
  @override
  String get noteLoadDenied => 'Niman mag deze notitie niet lezen.';
  @override
  String get noteLoadLocked =>
      'Een ander programma gebruikt deze notitie. Probeer het zo meteen '
      'opnieuw.';
  @override
  String wordCount(int count) => count == 1 ? '1 woord' : '$count woorden';
  @override
  String wordGoalTooltip(int count, int goal) => 'Woorddoel: $count / $goal';
  @override
  String get outlineTooltip => 'Structuur';
  @override
  String get outlineNoHeadings => 'Geen koppen';
  @override
  String get outlineNoTitle => '(geen titel)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Vet';
  @override
  String get toolbarItalic => 'Cursief';
  @override
  String get toolbarStrikethrough => 'Doorhalen';

  @override
  String get toolbarHighlight => 'Markeren';
  @override
  String get toolbarSuperscript => 'Superscript';
  @override
  String get toolbarUnderline => 'Onderstrepen';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Codeblok';
  @override
  String get toolbarImage => 'Afbeelding invoegen';
  @override
  String get toolbarTable => 'Tabel';

  @override
  String get toolbarColumns => 'Kolommen';

  @override
  String get columnsLeft => 'Linkerkolom';

  @override
  String get columnsRight => 'Rechterkolom';
  @override
  String get tableRow => 'Rij';
  @override
  String get tableColumn => 'Kolom';
  @override
  String get tableAddRowAbove => 'Rij erboven invoegen';
  @override
  String get tableAddRowBelow => 'Rij eronder invoegen';
  @override
  String get tableMoveRowUp => 'Rij omhoog';
  @override
  String get tableMoveRowDown => 'Rij omlaag';
  @override
  String get tableDuplicateRow => 'Rij dupliceren';
  @override
  String get tableDeleteRow => 'Rij verwijderen';
  @override
  String get tableAddColumnLeft => 'Kolom links invoegen';
  @override
  String get tableAddColumnRight => 'Kolom rechts invoegen';
  @override
  String get tableMoveColumnLeft => 'Kolom naar links';
  @override
  String get tableMoveColumnRight => 'Kolom naar rechts';
  @override
  String get tableAlignLeft => 'Links uitlijnen';
  @override
  String get tableAlignCenter => 'Centreren';
  @override
  String get tableAlignRight => 'Rechts uitlijnen';
  @override
  String get tableDuplicateColumn => 'Kolom dupliceren';
  @override
  String get tableDeleteColumn => 'Kolom verwijderen';
  @override
  String get tableSortAscending => 'Sorteren op kolom (A → Z)';
  @override
  String get tableSortDescending => 'Sorteren op kolom (Z → A)';
  @override
  String get tableAddRow => 'Rij toevoegen';
  @override
  String get tableAddColumn => 'Kolom toevoegen';
  @override
  String get cheatsheetTitle => 'Markdown-spiekbrief';
  @override
  String get cheatsheetCopy => 'Kopiëren';
  @override
  String get cheatsheetCopied => 'Gekopieerd';
  @override
  String get copyCode => 'Code kopiëren';
  @override
  String get codeCopied => 'Code gekopieerd';
  @override
  String get cheatsheetInsert => 'In de notitie invoegen';
  @override
  String get cheatHeadings => 'Koppen';
  @override
  String get cheatEmphasis => 'Vet, cursief, doorgehaald';
  @override
  String get cheatHtmlFormats => 'Onderstreept, superscript, subscript';
  @override
  String get cheatLists => 'Lijsten';
  @override
  String get cheatChecklists => 'Checklists';
  @override
  String get cheatQuotes => 'Citaten';

  @override
  String get cheatCallouts => 'Callouts';
  @override
  String get cheatLinks => 'Links';
  @override
  String get cheatWikilinks => 'Links naar notities';
  @override
  String get cheatEmbeds => 'Afbeeldingen en insluitingen';
  @override
  String get cheatTags => 'Tags';
  @override
  String get cheatInlineCode => 'Code in een zin';
  @override
  String get cheatCodeBlocks => 'Codeblokken';
  @override
  String get cheatMath => 'Wiskunde';
  @override
  String get cheatTables => 'Tabellen';

  @override
  String get cheatColumns => 'Kolommen';
  @override
  String get cheatFootnotes => 'Voetnoten';
  @override
  String get cheatRule => 'Horizontale lijn';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB-metadata';
  @override
  String get cheatTemplates => 'Sjabloonplaatshouders';
  @override
  String get menuAddLink => 'Link toevoegen';
  @override
  String get menuAddExternalLink => 'Externe link toevoegen';
  @override
  String get menuOpenLink => 'Link openen';
  @override
  String get menuCopyLink => 'Link kopiëren';
  @override
  String get menuFormat => 'Opmaak';
  @override
  String get menuParagraph => 'Alinea';
  @override
  String get menuInsert => 'Invoegen';
  @override
  String get menuBody => 'Platte tekst';
  @override
  String get formatSubscript => 'Subscript';
  @override
  String get formatInlineCode => 'Code';
  @override
  String get insertFootnote => 'Voetnoot';
  @override
  String get insertCallout => 'Callout';
  @override
  String get insertRule => 'Horizontale lijn';
  @override
  String get insertCodeBlock => 'Codeblok';
  @override
  String get insertMathBlock => 'Wiskundeblok';
  @override
  String get menuHeadingWord => 'Kop';
  @override
  String get toolbarHeading => 'Kop';
  @override
  String get toolbarList => 'Lijst';
  @override
  String get toolbarOrderedList => 'Genummerde lijst';
  @override
  String get toolbarChecklist => 'Checklist';
  @override
  String get toolbarQuote => 'Citaat';
  @override
  String get toolbarIndent => 'Inspringen';
  @override
  String get toolbarOutdent => 'Uitspringen';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Gereedschap';
  @override
  String get formatPanelOpen => 'Opmaakpaneel';
  @override
  String get toolbarInlineMath => 'Formule in de regel';
  @override
  String get toolbarEmbedNote => 'Notitie insluiten';
  @override
  String get formatPanelBack => 'Terug naar het toetsenbord';
  @override
  String get formatPanelBody => 'Tekst';
  @override
  String get formatPanelImage => 'Afbeelding';
  @override
  String get formatPanelNoImage =>
      'Buiten een bibliotheek is er geen plek om de afbeelding naartoe te '
      'kopiëren';
  @override
  String get editorToolsTitle => 'Editorgereedschap';
  @override
  String get toolCountListTitle => 'Lijst tellen';
  @override
  String get toolCountListSubtitle =>
      'Telt op wat de regels opsommen, als afvinklijst';
  @override
  String get toolCountListNeedsList =>
      'Deze notitie heeft geen lijst om te tellen';
  @override
  String get tallySourceLabel => 'Lijst';
  @override
  String get tallyCutLabel => 'Lees elke regel als';
  @override
  String get tallyCutDash => 'Naam - waarden';
  @override
  String get tallyCutColon => 'Naam: waarden';
  @override
  String get tallyCutCommas => "Waarden, gescheiden door komma's";
  @override
  String get tallyCutWhole => 'De hele regel, als één waarde';
  @override
  String get tallySortLabel => 'Volgorde';
  @override
  String get tallySortCount => 'Meeste eerst';
  @override
  String get tallySortAlphabetical => 'Alfabetisch';
  @override
  String get tallySortFirstSeen => 'Zoals opgesomd';
  @override
  String get tallyInsert => 'Invoegen';
  @override
  String get tallyUpdate => 'Bijwerken';
  @override
  String get tallyNothingToCount => 'Hier valt niets te tellen';
  @override
  String get headingDialogTitle => 'Kopniveau';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Editor-werkbalk';
  @override
  String get toolbarSettingsHint =>
      'Sleep om te herschikken; het oog toont of verbarg een knop.';
  @override
  String get toolbarShowButton => 'Tonen';
  @override
  String get toolbarHideButton => 'Verbergen';
  @override
  String get toolbarResetOrder => 'Standaardwaarden herstellen';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Voorbeeld tonen';
  @override
  String get showEditorTooltip => 'Editor tonen';
  @override
  String get noteModeEdit => 'Bewerken';
  @override
  String get noteModeRead => 'Lezen';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Notities zoeken';
  @override
  String get searchModeWords => 'Woorden';
  @override
  String get searchModeContains => 'Bevat';
  @override
  String get searchEmptyHint =>
      'Typ om de bibliotheek te doorzoeken. Voeg filters toe zoals #tag, '
      'in:map of status:draft; de knop ? toont de syntaxis';
  @override
  String get searchTooShortHint => 'Typ minstens 2 tekens';
  @override
  String get searchBooksTitle => "Zoeken in pdf's en boeken";
  @override
  String get searchBooksSubtitle =>
      "Leest op de achtergrond de tekst van de pdf's en epubs van de "
      'bibliotheek, zodat de zoekopdracht die kan vinden. Het duurt '
      'minuten tot uren, en de woorden worden alleen op dit apparaat '
      'in een bestand bewaard.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Gelezen boeken: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Niet leesbaar: $count';
  @override
  String get searchBooksNone => "Geen pdf's of epubs in de bibliotheek";
  @override
  String get searchNoMatches => 'Geen overeenkomsten';
  @override
  String get searchLoadMore => 'Meer tonen';
  @override
  String get searchFiltersTooltip => 'Filters';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Map';
  @override
  String get searchFilterModifiedSince => 'Gewijzigd sinds';
  @override
  String get searchFilterModifiedBefore => 'Gewijzigd vóór';
  @override
  String get searchFilterCreatedSince => 'Gemaakt sinds';
  @override
  String get searchFilterCreatedBefore => 'Gemaakt vóór';
  @override
  String get searchFilterHasLinks => 'Heeft links';
  @override
  String get searchFilterHasTasks => 'Heeft open taken';
  @override
  String get searchFilterType => 'Soort notitie';
  @override
  String get searchFilterLinksTo => 'Linkt naar';
  @override
  String get searchOrderRelevance => 'Relevantie';
  @override
  String get searchHelpTitle => 'Zoeksyntaxis';
  @override
  String get searchHelpWords =>
      'Beide woorden; het laatste ook als begin van een woord';
  @override
  String get searchHelpPhrase => 'De exacte zin';
  @override
  String get searchHelpNot => 'Zonder het woord';
  @override
  String get searchHelpOr => 'Het een of het ander (OR in hoofdletters)';
  @override
  String get searchHelpTag => 'Heeft de tag';
  @override
  String get searchHelpField => 'Frontmatter-veld (status = draft kan ook)';
  @override
  String get searchHelpFolder => 'In de map';
  @override
  String get searchHelpDates =>
      'Gewijzigd of gemaakt: een jaar, maand of dag, met > < >= <=';
  @override
  String get searchHelpCompare =>
      'notities op het getal of de datum in een eigenschap, ook 18..30';
  @override
  String get searchHelpSort =>
      'op volgorde van een eigenschap; met het minteken de grootste eerst';
  @override
  String get searchHelpLinks => 'Heeft een link naar een andere notitie';
  @override
  String get searchHelpType => 'Notities van die soort';
  @override
  String get searchHelpLinksTo => 'Notities die naar de notitie linken';
  @override
  String get searchHelpNotes =>
      'OR verbindt twee woorden of twee filters; tussen een woord en een '
      'filter is het gewoon het woord OR.';
  @override
  String get searchInFolderAction => 'Zoeken in deze map';
  @override
  String get searchRecentTitle => 'Recente zoekopdrachten';
  @override
  String get searchSavedTitle => 'Opgeslagen zoekopdrachten';
  @override
  String get searchRemoveRecent => 'Verwijderen uit recente zoekopdrachten';
  @override
  String get searchSaveQuery => 'Deze zoekopdracht opslaan';
  @override
  String get searchUnsaveQuery => 'Verwijderen uit opgeslagen zoekopdrachten';
  @override
  String get searchSavedMoveToTop => 'Naar boven verplaatsen';
  @override
  String get searchStop => 'Stop';
  @override
  String searchScanning(int scanned, int total) =>
      'Zoeken… $scanned van $total notities';
  @override
  String searchShowingFirst(int shown, int total) =>
      'De eerste $shown van $total';
  @override
  String searchTasksAndEvents(int count) => 'Taken en gebeurtenissen · $count';
  @override
  String searchInBooks(int count) => 'In boeken · $count';
  @override
  String searchBookPage(String page) => 'Pagina $page';
  @override
  String searchNotes(int count) => 'Notities · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 overeenkomst' : '$count overeenkomsten';
  @override
  String searchMatchesAtLeast(int count) => '$count+ overeenkomsten';
  @override
  String get searchMatchesFurther => 'Overeenkomsten verderop';
  @override
  String get searchLookingInIndex => 'Zoeken in de woorden van de index…';
  @override
  String get searchInsideWords =>
      'Geen hele woorden gevonden — treffers binnen woorden getoond';
  @override
  String get searchNoWholeWords => 'Geen hele woorden gevonden';
  @override
  String get searchInsideWordsScan =>
      'Zoeken binnen woorden (leest elke notitie)';
  @override
  String searchDidYouMean(String text) => 'Bedoelde je $text?';
  @override
  String searchGoal(String scope) => 'Doel: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Vervangen…';
  @override
  String get replaceInNoteAction => 'Vervangen in deze notitie…';
  @override
  String get replaceInThisNote => 'Vervangen in deze notitie';
  @override
  String get replaceWithLabel => 'Vervangen door';
  @override
  String get replaceCaseSensitive => 'Hoofdlettergevoelig';
  @override
  String get replaceWholeWordsHint =>
      'worden alleen exacte hele-woorden vervangen';
  @override
  String get replaceConfirm => 'Vervangen';
  @override
  String get replaceCancel => 'Sluiten';
  @override
  String get replaceUnavailable => 'Vervangen is nu niet beschikbaar';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'elke voorkomen van de tekst wordt vervangen, ook binnen woorden';
  @override
  String get replaceRegexHint =>
      r'de expressie wordt regel voor regel gelezen; $1 voegt een groep in';
  @override
  String replaceRegexInvalid(String message) =>
      'Geen geldige expressie: $message';

  @override
  String get replaceRegexEmpty =>
      'De expressie kan met geen enkele tekst overeenkomen en zou overal '
      'vervangen: laat haar tekst matchen';
  @override
  String replaceScopeCapped(int count) =>
      'in de eerste $count gevonden notities: het voorbeeld stopt daar, het '
      'vervangen bereikt elke notitie';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'In notitie zoeken';
  @override
  String get editorFindHint => 'Zoeken';
  @override
  String get editorReplaceHint => 'Vervangen';
  @override
  String get editorFindCaseTooltip => 'Hoofdlettergevoelig';
  @override
  String get editorFindWholeWordTooltip => 'Hele woorden';
  @override
  String get editorFindRegexTooltip => 'Reguliere expressie';
  @override
  String get editorFindInSelectionTooltip => 'In selectie';
  @override
  String get editorFindPreserveCaseTooltip => 'Hoofdletters behouden';
  @override
  String get editorFindInvalidPattern => 'Ongeldig patroon';
  @override
  String get editorFindPreviousTooltip => 'Vorige match';
  @override
  String get editorFindNextTooltip => 'Volgende match';
  @override
  String get editorFindCloseTooltip => 'Zoekvenster sluiten';
  @override
  String get readerFindListTooltip => 'Alle treffers';
  @override
  String get readerContentsFilter => 'Filter titels';
  @override
  String get editorFindReplaceModeTooltip => 'Vervangmodus';
  @override
  String get editorReplaceOneTooltip => 'Deze match vervangen';
  @override
  String get editorReplaceAllTooltip => 'Alle matches vervangen';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tags';
  @override
  String get tagsTitle => 'Tags';
  @override
  String get tagsEmpty =>
      'Nog geen tags — voeg een #tag of tags in de frontmatter toe';
  @override
  String get tagsBackTooltip => 'Terug naar zoeken';
  @override
  String get tagsNotesEmpty => 'Geen notities met deze tag';
  @override
  String tagsNotesCapped(int limit) =>
      'Alleen de eerste $limit worden getoond — zoek op de tag om '
      'in te zoomen';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Tag hernoemen';
  @override
  String get tagRenameField => 'Nieuwe naam';
  @override
  String tagRenameCount(int notes) => '$notes notitie(s) worden herschreven';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag bestaat al: de twee tags worden samengevoegd';
  @override
  String get tagRenameMergeAction => 'Samenvoegen';
  @override
  String get tagRenameInvalid =>
      'Een tag bestaat uit letters, cijfers, _ en -, met / tussen de delen';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Hernoemd naar #$tag in $notes notitie(s)';
  @override
  String tagRenameFailed(int failed) =>
      ' ($failed konden niet worden geschreven)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Kop "$from" heet nu "$to": de links ernaar bijwerken in $notes '
      'notitie(s)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings koppen zijn hernoemd: de links ernaar bijwerken in $notes '
      'notitie(s)?';
  @override
  String get headingLinksUpdate => 'Links bijwerken';
  @override
  String headingLinksDone(int notes) => 'Links bijgewerkt in $notes notitie(s)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Vermeldingen zonder link';
  @override
  String get unlinkedMentionsEmpty =>
      'Geen andere notitie noemt deze zonder link';
  @override
  String get unlinkedMentionsLink => 'Koppelen';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Link niet gevonden';
  @override
  String get headingNotFoundTitle => 'Kop niet gevonden';
  @override
  String get blockNotFoundTitle => 'Blok niet gevonden';
  @override
  String get ambiguousLinkTitle => 'Meerdere notities komen overeen';
  @override
  String get linksToNoteTitle => 'Links naar deze notitie';
  @override
  String get linksToNoteEmpty => 'Nog geen notitie verwijst hiernaartoe';
  @override
  String get linksToNoteEmbed => 'ingesloten';
  @override
  String get linksToNoteFurther => 'Verderop genoemd';
  @override
  String linksUpdating(int done, int total) =>
      'Links bijwerken: $done van $total';
  @override
  String get openLinkFailed => 'Kon de link niet openen';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'De notitie bestaat niet';
  @override
  String missingNoteDialogBody(String path) => '„$path" maken?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Klaar';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Alle datums';
  @override
  String get todoFilter => 'Filteren';
  @override
  String get todoNoTokens => 'Geen tokens in deze lijst';
  @override
  String get todoEmptyOpen => 'Nog geen openstaande taken';
  @override
  String get todoEmptyFiltered => 'Geen taken komen overeen';
  @override
  String get todoTitle => 'Te doen';
  @override
  String get todoAddTooltip => 'Taak toevoegen';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Het todo.txt-formaat';
  @override
  String get todoHelpTooltip => 'Formaatinfo';
  @override
  String get todoHelpIntro =>
      'Je taken zijn één plat tekstbestand, een taak per regel. Niman '
      'schrijft de syntax voor je, maar niets is verborgen: je kunt het '
      'bestand in elke editor bewerken en Niman leest het terug.';
  @override
  String get todoHelpFilesTitle => 'De twee bestanden';
  @override
  String get todoHelpFilesBody =>
      'Openstaande taken staan in todo.txt aan de basis van je '
      'bibliotheek. Werk een taak af en de regel gaat naar done.txt, zodat '
      'todo.txt kort blijft. Als een afgeronde regel toch weer in todo.txt '
      'belandt, archiveert Niman hem de volgende keer dat hij de bestanden '
      'leest.';
  @override
  String get todoHelpLineTitle => 'Anatomie van een regel';
  @override
  String get todoHelpLineBody =>
      'Alles vóór de omschrijving is facultatief en moet in deze volgorde:';
  @override
  String get todoHelpDoneBody =>
      'Markeert de taak als afgerond. Niman voegt het toe als je het vakje '
      'aanvinkt.';
  @override
  String get todoHelpPriority => '(A) tot (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioriteit. A is de hoogste. Getoond als badge in de lijst.';
  @override
  String get todoHelpDatesBody =>
      'Voltooingsdatum, dan creatiedatum. Met slechts één datum is het de '
      'creatiedatum, tenzij de regel begint met x.';
  @override
  String get todoHelpTokensTitle => 'Projecten, contexten en tags';
  @override
  String get todoHelpTokensBody =>
      'Overal in de omschrijving wordt een woord met een van deze '
      'voorvoegsels een chip waarop je kunt filteren. Niets is vooraf '
      'gedefinieerd: een token bestaat zodra je het typt.';
  @override
  String get todoHelpProjectBody =>
      'Waarin de taak hoort, bijvoorbeeld +keuken of +scriptie.';
  @override
  String get todoHelpContextBody =>
      'Waar of hoe je het doet, bijvoorbeeld @thuis of @belletjes.';
  @override
  String get todoHelpHashtagBody =>
      'Een vrij label, voor alles wat de andere twee niet dekken.';
  @override
  String get todoHelpTagsTitle => 'Datums en herinneringen';
  @override
  String get todoHelpTagsBody =>
      'Dit zijn sleutel:waarde-tags. Niman schrijft ze uit het taakvenster '
      'en leest ze overal waar ze op de regel voorkomen.';
  @override
  String get todoHelpDueBody =>
      'De vervaldatum. Stuurt de gekleurde badge en de datumfilters.';
  @override
  String get todoHelpRemBody =>
      'Wanneer een melding sturen, in de lokale tijd. Werkt ook met het '
      'scherm uit en de app gesloten.';
  @override
  String get todoHelpRemDesktop =>
      'Op desktop moet Niman op het juiste moment draaien: de herinnering '
      'verschijnt zolang de app open is, en er gaat niets af als de app '
      'gesloten is.';
  @override
  String get todoHelpOtherBody =>
      'Exact zoals getypt bewaard, zodat tags van andere todo.txt-apps een '
      'heen-en-weer overleven. Niman handelt er niet op, rec: included: een '
      'terugkerende taak wordt nog niet herhaald.';
  @override
  String get todoHelpEditTitle => 'Bewerken buiten Niman';
  @override
  String get todoHelpEditBody =>
      'Een taak die je niet hebt aangeraakt wordt byte-voor-byte '
      'weggeschreven, vreemde spasering meegeteld. Bewerk een regel en Niman '
      'schrijft die ene regel in de canonieke vorm, de rest van het bestand '
      'raakt hij niet aan.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Taak toevoegen';
  @override
  String get todoEditTitle => 'Taak bewerken';
  @override
  String get todoDescriptionHint => 'Omschrijving';
  @override
  String get todoCancel => 'Annuleren';
  @override
  String get todoSave => 'Opslaan';
  @override
  String get todoEditAction => 'Bewerken';
  @override
  String get todoDeleteAction => 'Verwijderen';
  @override
  String get todoSetDue => 'Vervaldatum instellen';
  @override
  String get todoDueTomorrow => 'Morgen';
  @override
  String get todoDueNextWeek => 'Over een week';
  @override
  String get todoPickDate => 'Kies een datum…';
  @override
  String get todoQuickAddHint => 'Taak toevoegen — +project @context due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Verlopen';
  @override
  String get todoDueToday => 'Vandaag';
  @override
  String get todoDueNext7 => 'Komende 7 dagen';
  @override
  String get todoDueNoDate => 'Geen datum';
  @override
  String get todoSectionLater => 'Later';
  @override
  String todoSectionPriority(String letter) => 'Prioriteit $letter';
  @override
  String get todoSectionNoPriority => 'Geen prioriteit';
  @override
  String get todoClearFilters => 'Wissen';
  @override
  String todoFilteredCount(int shown, int total) => '$shown van $total';
  @override
  String todoFilterActive(int count) => 'Filteren · $count';
  @override
  String todoDoneOn(String date) => 'Klaar $date';
  @override
  String get todoRowDue => 'Vervalt';
  @override
  String get todoRowDueToday => 'Vervalt vandaag';
  @override
  String get todoSortTooltip => 'Sorteren';
  @override
  String get todoSortDue => 'Vervaldatum';
  @override
  String get todoSortPriority => 'Prioriteit';
  @override
  String get todoSortCreation => 'Creatiedatum';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Geen';
  @override
  String get todoMorePriorities => 'Meer…';
  @override
  String get todoPriorityTitle => 'Prioriteit';
  @override
  String get todoNoDueDate => 'Geen vervaldatum';
  @override
  String get todoNoReminder => 'Geen herinnering';
  @override
  String get todoAddProject => '+ Project';
  @override
  String get todoAddContext => '@ Context';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Projecten';
  @override
  String get todoColumnContexts => 'Contexten';
  @override
  String get todoColumnTags => 'Tags';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Taakherinneringen';
  @override
  String get todoReminderChannelDescription =>
      'Ingeplande meldingen voor taken met een herinneringstijd.';
  @override
  String get todoReminderBody => 'Todo-herinnering';
  @override
  String get todoReminderFallbackTitle => 'Taakherinnering';
  @override
  String get todoReminderBlocked =>
      'Meldingen staan uit, dus er verschijnen geen herinneringen.';
  @override
  String get todoReminderBattery =>
      'Batterijoptimalisatie staat aan voor Niman. Het systeem kan de app '
      'laten slapen en wachtende herinneringen laten verdwijnen.';
  @override
  String get todoReminderInexact =>
      'Dit apparaat staat geen exacte alarmen toe, dus een herinnering kan '
      'met het scherm uit enkele minuten laat aankomen.';
  @override
  String get reminderShowTokensTitle => 'Tags in herinneringsmeldingen';
  @override
  String get reminderShowTokensSubtitle =>
      'Houdt +project, @context en #tag in de melding. Als dit uit staat, '
      'alleen de tekst van de taak.';
  @override
  String get todoReminderFixAction => 'Instellingen openen';
  @override
  String get todoReminderDismissAction => 'Negeren';
  @override
  String get todoReminderDue => 'Vervalt';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Annuleren';
  @override
  String get actionDownload => 'Downloaden';
  @override
  String get actionCreate => 'Aanmaken';
  @override
  String get actionNew => 'Nieuw';
  @override
  String get actionSave => 'Opslaan';
  @override
  String get actionClear => 'Leegmaken';
  @override
  String get actionChoose => 'Kiezen';
  @override
  String get actionDelete => 'Verwijderen';
  @override
  String get actionRename => 'Hernoemen';
  @override
  String get renameNameInvalid =>
      'De naam bevat een teken dat het bestandssysteem weigert.';
  @override
  String renameNameTaken(String name) => 'Deze map heeft al “$name”.';
  @override
  String get actionMove => 'Verplaatsen';
  @override
  String get actionDuplicate => 'Dupliceren';
  @override
  String get saveAndClose => 'Opslaan en sluiten';
  @override
  String get closeUnsavedTitle => 'Niet-opgeslagen wijzigingen';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” heeft wijzigingen die nog niet zijn '
          'opgeslagen. Opslaan voordat er gesloten wordt?';
    }
    return '${names.length} notities hebben wijzigingen die nog niet zijn '
        'opgeslagen. Opslaan voordat er gesloten wordt?';
  }

  @override
  String get closeSaveFailed => 'Kon niet opslaan; nog steeds open.';
  @override
  String get actionRestore => 'Herstellen';
  @override
  String get actionEmpty => 'Leegmaken';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Zijpaneel verbergen';
  @override
  String get showSidebarTooltip => 'Zijpaneel tonen';
  @override
  String get windowMinimizeTooltip => 'Minimaliseren';
  @override
  String get windowMaximizeTooltip => 'Maximaliseren';
  @override
  String get windowRestoreTooltip => 'Herstellen';
  @override
  String get windowCloseTooltip => 'Sluiten';
  @override
  String get tabFiles => 'Notities';
  @override
  String get tabSearch => 'Zoeken';
  @override
  String get tabSettings => 'Instellingen';
  @override
  String get quickNoteTitle => 'Snelnotitie';
  @override
  String get treeEmpty => 'Nog geen notities';
  @override
  String get railHidePlace => 'Verbergen in de balk';
  @override
  String get emptyLibraryTitle => 'Er is hier nog niets';
  @override
  String get emptyLibraryBody =>
      'Elke notitie is een Markdown-bestand in de map die je hebt gekozen.';
  @override
  String get emptyLibraryWrite => 'Schrijf de eerste notitie';
  @override
  String get emptyLibraryWriteHint => 'Geef een naam en begin met schrijven';
  @override
  String get emptyLibraryImportFolderHint => 'Ook een Obsidian-vault';
  @override
  String get emptyLibraryImportNotion => 'Importeren uit Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Uit het geëxporteerde bestand';
  @override
  String get selectANote => 'Kies een notitie';
  @override
  String get showListTooltip => 'Lijst tonen';
  @override
  String get editRawTooltip => 'Ruwe tekst bewerken';

  @override
  String get sortLastModified => 'Laatst gewijzigd';

  @override
  String get sortDateCreated => 'Aanmaakdatum';

  @override
  String get sortSize => 'Grootte';

  @override
  String get sortAscending => 'Oplopend';

  @override
  String get sortDescending => 'Aflopend';
  @override
  String get viewList => 'Lijst';
  @override
  String get viewGrid => 'Raster';
  @override
  String get viewGroup => 'Weergave';
  @override
  String get folderUpTooltip => 'Omhoog (Alt+Omhoog)';
  @override
  String get breadcrumbMoreTooltip => 'Meer mappen';
  @override
  String get libraryCrumb => 'Bibliotheek';
  @override
  String folderEmpty(String name) => 'Nog niets in $name';
  @override
  String get folderEmptyHint => 'Tik op + om hier een notitie of map te maken.';
  @override
  String get newNoteTitle => 'Nieuwe notitie';
  @override
  String get newItemTooltip => 'Nieuw';
  @override
  String get closeMenuTooltip => 'Sluiten';
  @override
  String get shellActionFailed => 'Actie kon niet worden voltooid';
  @override
  String get newFolderTitle => 'Nieuwe map';
  @override
  String get newNoteSameFolder => 'Nieuwe notitie in dezelfde map';
  @override
  String get newFromTemplateSameFolder => 'Nieuw uit sjabloon in dezelfde map';
  @override
  String trashOriginalPath(String path) => 'stond in $path';
  @override
  String get trashOriginalRoot => 'stond in de hoofdmap van de bibliotheek';
  @override
  String trashItemCount(int count) => count == 1 ? '1 item' : '$count items';
  @override
  String get newNoteHere => 'Nieuwe notitie hier';
  @override
  String get newAudioNoteHere => 'Nieuwe spraaknotitie hier';
  @override
  String get newSlidesHere => 'Nieuwe presentatie hier';
  @override
  String get newFlashcardsHere => 'Nieuwe flashcards hier';
  @override
  String get newFolderHere => 'Nieuwe map hier';
  @override
  String get newListNoteTitle => 'Nieuwe lijstnotitie';
  @override
  String get newListNoteDefault => 'Mijn lijst';
  @override
  String get setAsQuickNote => 'Instellen als snelnotitie';
  @override
  String get currentQuickNote => 'Huidige snelnotitie';
  @override
  String pinnedSectionCount(int count) => 'Vastgezet · $count';
  @override
  String get templateFolderTitle => 'Sjabloonmap';
  @override
  String get newFromTemplateTitle => 'Nieuw uit sjabloon';
  @override
  String get newFromTemplateHere => 'Nieuw uit sjabloon hier';
  @override
  String get templateOpenFailed => 'Sjabloon kon niet worden geopend';
  @override
  String get templateFormTitle => 'Sjabloon invullen';
  @override
  String get templateFormBacklink => 'Gekoppeld van';
  @override
  String get templateFormNoNote => 'Geen notitie';
  @override
  String get templateFormPickNote => 'Kies de notitie';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Sjabloon-placeholders';
  @override
  String get templateHelpSubtitle =>
      'Datum, titel en de overige in te vullen waarden';
  @override
  String get quickNoteSubtitle =>
      'De notitie die het tabblad Snelle notitie opent';
  @override
  String get listFolderSubtitle => 'De nieuwe takenlijsten';
  @override
  String get templateFolderSubtitle => 'De bron van „Nieuw uit sjabloon“';
  @override
  String get attachmentsFolderSubtitle =>
      'Afbeeldingen en audio in een notitie';
  @override
  String get templateHelpIntro =>
      'Een sjabloon is een gewone notitie met gaten. Een notitie uit een '
      'sjabloon maken kopieert de tekst en vult de gaten in.';
  @override
  String get templateHelpUnknown =>
      'Een placeholder die Niman niet kent blijft exact zoals getypt, '
      'zodat een typefout in de notitie zichtbaar is in plaats van een '
      'regel stil op te eten.';
  @override
  String get templateHelpValuesTitle => 'Waarden';
  @override
  String get templateHelpTitleBody =>
      'De naam waaronder de notitie wordt aangemaakt.';
  @override
  String get templateHelpDateBody =>
      'Vandaag, en nu het tijdstip. Beide accepteren een opmaak: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'De datum en het tijdstip samen.';
  @override
  String get templateHelpUuidBody =>
      'Een nieuwe identificatiecode, een andere bij elke voorkoming.';
  @override
  String get templateHelpCounterBody =>
      'Een nummer dat per naam omhoog telt, bewaard over herstarts heen: de '
      'eerste notitie schrijft 1, de volgende 2. Dezelfde naam in één '
      'notitie schrijft hetzelfde nummer; combineer met |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Zet de cursor hier wanneer de notitie wordt aangemaakt; de '
      'markering zelf wordt niet geschreven. Eerste markering wint, geen '
      'filters, alleen nieuwe notities — en het toetsenbord opent ook met '
      'autofocus uit.';
  @override
  String get templateHelpDatesTitle => 'Een datum schrijven';
  @override
  String get templateHelpDatesBody =>
      'Deze staan voor delen van de datum binnen een opmaak. Alles anders '
      'is letterlijk, en tekst in enkel aanhalingstekens ook. Maan- en '
      'dagnamen volgen de taal van de app.';
  @override
  String get templateHelpYear => 'het jaar: 2026, 26';
  @override
  String get templateHelpMonth => 'de maand: 03, 3, maart, mrt';
  @override
  String get templateHelpDay => 'de dag: 09, 9, maandag, ma';
  @override
  String get templateHelpTime => 'uren, minuten, seconden';
  @override
  String get templateHelpWeek => 'de ISO-week en het kwartaal: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filters';
  @override
  String get templateHelpFiltersBody =>
      'Een waarde kan gevolgd worden door filters, van links naar rechts '
      'toegepast.';
  @override
  String get templateHelpCaseBody =>
      'Hoofdletters, kleine letters, en de eerste letter van elk woord — '
      'een woord dat je zelf in hoofdletters schreef, wordt niet '
      'aangeroerd.';
  @override
  String get templateHelpSlugBody =>
      'De linkvorm van de tekst, om een wikilink mee te bouwen.';
  @override
  String get templateHelpPadBody =>
      'Knip de uiteinden af; vul aan met nullen tot een breedte; gebruik '
      'een vervanging wanneer de waarde leeg is.';
  @override
  String get templateHelpShiftBody =>
      'Verschuif een datum met dagen, weken, maanden of jaren — de les van '
      'volgende week, het bestand van vorige maand.';
  @override
  String get templateHelpSnapBody =>
      'Zet een datum op het begin of het einde van de week, de maand of het '
      'jaar.';
  @override
  String get templateHelpAskTitle => 'Iets van je vragen';
  @override
  String get templateHelpAskBody =>
      'Vóór de notitie wordt aangemaakt verschijnt een formulier, een veld '
      'per vraag — en een voor de backlink, wanneer het sjabloon die wil. '
      'Twee keer hetzelfde label is één vraag, en het antwoord vult elke '
      'voorkoming — de map en de bestandsnaam meegeteld.';
  @override
  String get templateHelpAskFieldBody =>
      'Een veld om in te typen; de tekst na de tweede dubbele punt is waar '
      'het mee begint.';
  @override
  String get templateHelpChoiceBody =>
      'Een keuze uit een lijst, gescheiden door komma’s.';
  @override
  String get templateHelpWhereTitle => 'Waar de notitie naartoe gaat';
  @override
  String get templateHelpWhereBody =>
      'Dit is geen tekst: het zijn instructies, en ze staan in een niman: '
      'blok in de frontmatter van het sjabloon zelf. Het blok wordt '
      'uitgevoerd en daarna verwijderd, dus het komt nooit in de notitie. '
      'De waarden mogen placeholders bevatten.';
  @override
  String get templateHelpFolderBody =>
      'De map waarin de notitie wordt aangemaakt, aangemaakt als hij er nog '
      'niet is. Zonder hem landt de notitie waar jij was.';
  @override
  String get templateHelpFilenameBody =>
      'Waarnaar de notitie heet. Een sjabloon dat dit opgeeft, wordt niet '
      'om een naam gevraagd.';
  @override
  String get templateHelpAppendBody =>
      'Voeg toe aan de notitie als hij al bestaat, in plaats van een '
      'tweede te maken. Dit maakt van een maand aan vergaderingen één '
      'bestand.';
  @override
  String get templateHelpOpenBody =>
      'Wat er gebeurt zodra de notitie bestaat: de editor (de standaard), '
      'het voorbeeld, of niets — de notitie wordt opgeborgen en je blijft '
      'waar je was.';
  @override
  String get templateHelpAroundTitle => 'Waar het vandaan komt';
  @override
  String get templateHelpParentBody =>
      'Een notitie die je in het formulier kiest; hij stelt degene op het '
      'scherm voor. Schrijf [[{{parent}}]] voor een link terug.';
  @override
  String get templateHelpFolderValueBody =>
      'De map waar de notitie uiteindelijk belandde.';
  @override
  String get templateHelpProjectBody =>
      'De map van het project waarin de notitie wordt gemaakt; leeg buiten '
      'een project.';
  @override
  String get templateHelpClipboardBody =>
      'Wat op het klembord ligt, en de selectie in de editor wanneer de '
      'notitie eruit werd gestart.';
  @override
  String get templateHelpIncludeTitle => 'Een stuk hergebruiken';
  @override
  String get templateHelpIncludeBody =>
      'Plakt een ander sjabloon in, zodat tien sjablonen één controlelijst '
      'kunnen delen. Het wordt eerst in de sjabloonmap gezocht, en de .md '
      'mag worden weggelaten. Zijn eigen vragen komen in hetzelfde '
      'formulier.';
  @override
  String get templateHelpExampleTitle => 'Alles bij elkaar';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ geen sjabloon “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” bevat zichzelf';
  @override
  String includeTooDeep(String path) => '⚠ “$path” is te diep genest';
  @override
  String get frontmatterTitle => 'Eigenschappen';
  @override
  String get frontmatterPanelTitle => 'Eigenschappenpaneel';
  @override
  String get frontmatterPanelSubtitle =>
      'Toont de eigenschappen van de notitie erboven. Gesloten tot '
      'je het opent.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Eigenschappenpaneel in bronmodus';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Toon het ook boven de brontekst, waar het frontmatter-blok al '
      'te zien is.';

  @override
  String get convertHtmlOnPasteTitle => 'HTML omzetten bij plakken';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Tekst die van een webpagina is gekopieerd, wordt als Markdown '
      'geplakt. Het commando ‘Plakken als Markdown’ plakt dan platte '
      'tekst.';
  @override
  String get smartTypographyTitle => 'Slimme typografie';
  @override
  String get smartTypographySubtitle =>
      'Tijdens het typen worden rechte aanhalingstekens '
      'typografisch volgens de taal van de notitie, -- een kort '
      'streepje, --- een lang streepje en ... het beletselteken. '
      'Nooit in code, formules of eigenschappen.';
  @override
  String get frontmatterShowRaw => 'Ruwe YAML';
  @override
  String get frontmatterShowFields => 'Velden';
  @override
  String get frontmatterAddField => 'Eigenschap toevoegen';
  @override
  String get frontmatterNewField => 'Nieuwe eigenschap';
  @override
  String get frontmatterEditField => 'Eigenschap bewerken';
  @override
  String get frontmatterKeyLabel => 'Sleutel';
  @override
  String get frontmatterValueLabel => 'Waarde';
  @override
  String get frontmatterTypeLabel => 'Type';
  @override
  String get frontmatterListHint => 'Scheid items met komma’s';
  @override
  String get frontmatterRemoveField => 'Eigenschap verwijderen';
  @override
  String get frontmatterNoFields => 'Geen eigenschappen';
  @override
  String get frontmatterKeyUnavailable =>
      'Deze eigenschap bestaat al en kan hier niet worden bewerkt.';
  @override
  String get frontmatterTypeText => 'tekst';
  @override
  String get frontmatterTypeNumber => 'getal';
  @override
  String get frontmatterTypeDate => 'datum';
  @override
  String get frontmatterTypeBoolean => 'booleaans';
  @override
  String get frontmatterTypeList => 'lijst';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter niet gelezen: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'De frontmatter van “$template” is niet gelezen, dus de map en de '
      'bestandsnaam hebben niets gedaan: $reason';
  @override
  String get templatePickerTitle => 'Kies een sjabloon';
  @override
  String templatePickerEmpty(String folder) =>
      'Nog geen sjablonen. Leg een notitie in $folder/ en het wordt er een.';

  // Tree actions.
  @override
  String get actionPin => 'Vastzetten';
  @override
  String get actionUnpin => 'Losmaken';
  @override
  String get pinToWidget => 'Vastmaken aan startschermwidget';
  @override
  String get pinnedForWidget =>
      'Vastgemaakt: plaats nu de Notitie-widget op het startscherm';
  @override
  String get pinWidgetUnavailable =>
      'Startschermwidgets zijn beschikbaar op Android';

  @override
  String get widgetOffTodo => 'Te doen staat uit in deze bibliotheek';
  @override
  String get widgetOffStudy => 'Studeren staat uit in deze bibliotheek';
  @override
  String get widgetOffWidgets =>
      'Startschermwidgets staan uit in deze bibliotheek';
  @override
  String get widgetOpenFeatures => 'Functies openen';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Tonen in bestandsbeheer';
  @override
  String get openInDefaultApp => 'Openen met standaardapp';
  @override
  String get newTab => 'Nieuw tabblad';
  @override
  String get launcherRecent => 'Recente notities';
  @override
  String get openNotesTooltip => 'Open notities';
  @override
  String get closeTabTooltip => 'Sluiten';
  @override
  String get openInNewTab => 'Openen in nieuw tabblad';
  @override
  String get splitRight => 'Rechts splitsen';
  @override
  String get splitDown => 'Onder splitsen';
  @override
  String get moveToOtherPane => 'Naar het andere paneel verplaatsen';
  @override
  String get openBeside => 'Ernaast openen';
  @override
  String get actionOpen => 'Openen';
  @override
  String get revealInTree => 'Tonen in de boom';
  @override
  String get closeAllNotes => 'Alles sluiten';
  @override
  String get tabCloseOthers => 'Andere sluiten';
  @override
  String get tabCloseToRight => 'Rechts sluiten';
  @override
  String get copyPathAction => 'Pad kopiëren';
  @override
  String get copyAsWikilinkAction => 'Kopiëren als wikilink';
  @override
  String get sidePanelTooltip => 'Zijpaneel tonen of verbergen';
  @override
  String get historyAllVersions => 'Alle versies';
  @override
  String get commandPaletteTitle => 'Opdrachtpalet';
  @override
  String get goToNoteTitle => 'Naar notitie';
  @override
  String get paletteGroupNote => 'Notitie';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Weergave';
  @override
  String get paletteGroupLibrary => 'Bibliotheek';
  @override
  String get paletteGroupGoTo => 'Ga naar';
  @override
  String get appMenuTooltip => 'Menu';
  @override
  String get appMenuHelp => 'Help';
  @override
  String get macMenuWindow => 'Venster';
  @override
  String get paletteGroupJournal => 'Dagboek';
  @override
  String get journalToday => 'Vandaag';
  @override
  String get journalPrevious => 'Vorige notitie';
  @override
  String get journalNext => 'Volgende notitie';
  @override
  String get commandNeedJournalEntry => 'Vereist een open dagboeknotitie';
  @override
  String journalCreateAsk(String day) =>
      'Nog geen notitie voor $day. Aanmaken?';
  @override
  String journalTemplateMissing(String path) =>
      'De dagboeksjabloon $path kon niet worden gelezen: de notitie is zonder '
      'gemaakt.';
  @override
  String get journalIntro =>
      'Eén notitie per dag, gemaakt uit een sjabloon de eerste keer dat je '
      'die dag opent. Deze instellingen reizen mee met de bibliotheek.';
  @override
  String get journalFolderTitle => 'Dagboekmap';
  @override
  String get journalFolderSubtitle => 'Waar de notities komen';
  @override
  String get journalEntryNameTitle => 'Naam van de notitie';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM of M, DD of D voor de datum; / maakt een map; tekst tussen '
      "'aanhalingstekens' blijft zoals hij is";
  @override
  String journalEntryNamePreview(String path) => 'Vandaag: $path';
  @override
  String get journalEntryNameInvalid =>
      'Vereist YYYY, een maand (MM of M) en een dag (DD of D), en niets wat '
      'een bestandsnaam niet mag bevatten';
  @override
  String get journalTemplateTitle => 'Sjabloon';
  @override
  String get journalTemplateSubtitle => 'Waarmee een nieuwe notitie begint';
  @override
  String get journalTemplateNone => 'Geen: een kop met de datum';
  @override
  String get journalDayStartTitle => 'Een nieuwe dag begint om';
  @override
  String get journalDayStartSubtitle =>
      'Laat op? Om 04:00 blijft de nacht bij de dag ervoor';
  @override
  String get journalRecent => 'Recent';
  @override
  String journalStreak(int days) => 'Reeks in dagen: $days';
  @override
  String get journalOnThisDay => 'Op deze dag';
  @override
  String get journalWeeklyReview => 'Weekoverzicht';
  @override
  String get journalTasksDone => 'Voltooide taken';
  @override
  String get journalWeekEmpty => 'Niets deze week';
  @override
  String get journalNoEntry => 'Geen notitie voor deze dag';
  @override
  String get journalOpenEntry => 'Openen';
  @override
  String get journalNewEntry => 'Nieuwe dagboeknotitie';
  @override
  String get journalShowCalendar => 'Kalender tonen';
  @override
  String get journalFabToday => 'Dagboeknotitie van vandaag';
  @override
  String get journalEvents => 'Gebeurtenissen';
  @override
  String get journalDayEntry => 'Notitie van de dag';
  @override
  String get journalDayTasks => 'Taken van de dag';
  @override
  String journalWeek(int week) => 'Week $week';
  @override
  String journalDueOn(String day) => 'Vervalt op $day';
  @override
  String get commandsTitle => 'Opdrachten';
  @override
  String get commandsIntro =>
      'Het opdrachtenpalet biedt alleen de opdrachten aan die kunnen draaien '
      'waar je bent. Hier staan ze allemaal, en wanneer elke verschijnt.';
  @override
  String get commandsKeysNote =>
      'Hier wordt niets gewijzigd. De toetsen zijn die uit Sneltoetsen en '
      'volgen elke wijziging daar.';
  @override
  String get commandsOpenShortcuts => 'Toetsen wijzigen in Sneltoetsen';
  @override
  String get commandsChangeKeyTooltip => 'Wijzigen in Sneltoetsen';
  @override
  String get commandsSubtitle =>
      'Wat het opdrachtenpalet kan uitvoeren, en wanneer';
  @override
  String get keyboardShortcutsSubtitle =>
      'De toetsen van elke opdracht wijzigen';
  @override
  String get commandNeedNone => 'Altijd beschikbaar';
  @override
  String get commandNeedOpenNote => 'Vereist een geopende notitie';
  @override
  String get commandNeedTextNote => 'Vereist een geopende tekstnotitie';
  @override
  String get commandNeedProseNote => 'Vereist een prosanotitie';
  @override
  String get commandNeedWideWindow => 'Alleen in een breed venster';
  @override
  String get commandNeedDesktop => 'Alleen op de desktop';
  @override
  String get commandNeedNotInZen => 'Niet in zenmodus';
  @override
  String get commandNeedZenRoom =>
      'Desktop, met een notitie open in een tabblad';
  @override
  String get commandNeedPreview =>
      'Met de voorvertoning aan, bij een tekstnotitie';
  @override
  String get commandNeedTwoEditors => 'Met beide editors ingeschakeld';
  @override
  String get searchBoxLabel => 'Zoeken of uitvoeren';
  @override
  String get searchCloseTooltip => 'Zoeken sluiten';
  @override
  String get paletteAll => 'Alles';
  @override
  String get paletteShowAllBeside => 'Alle resultaten ernaast tonen';
  @override
  String get paletteShowAll => 'Alle resultaten tonen';
  @override
  String paletteNewNote(String text) => 'Nieuwe notitie “$text”';
  @override
  String get paletteFilterFooter => 'tab om te filteren';
  @override
  String get paletteHint => 'Notities, taken en opdrachten zoeken';
  @override
  String get paletteNoResults => 'Niets gevonden';
  @override
  String get paletteCommands => 'Opdrachten';
  @override
  String get paletteNotes => 'Notities';
  @override
  String get paletteFooter =>
      '↑↓ om te bewegen · ↵ om te gebruiken · esc om te sluiten';
  @override
  String get paletteFooterTouch =>
      'Tik om te gebruiken · de speld houdt het bovenaan';
  @override
  String get palettePinned => 'Vastgezet';
  @override
  String get palettePin => 'Vastzetten';
  @override
  String get paletteUnpin => 'Losmaken';
  @override
  String get palettePinFooter => 'alt+P om vast te zetten';
  @override
  String get spellCheckScanning => 'Notitie controleren…';
  @override
  String get spellCheckAgain => 'Opnieuw controleren';
  @override
  String spellCheckCapped(int count) =>
      'De eerste $count worden getoond: verbeter er een paar en controleer '
      'opnieuw voor de rest';
  @override
  String get dropHint =>
      'Sleep Markdown-bestanden hierheen om ze te openen, of een map om hem '
      'te importeren';
  @override
  String get dropNothing =>
      'Het bureaublad gaf geen bestanden door bij dat slepen.';
  @override
  String get importFolderAction => 'Importeren';
  @override
  String get notionImportTitle => 'Notion-export importeren';
  @override
  String get notionImportFailed => 'Notion-export kon niet worden geïmporteerd';
  @override
  String get icsImportTitle => 'Afspraken importeren uit een .ics-bestand';
  @override
  String get icsExportTitle => 'Afspraken exporteren als .ics-bestand';
  @override
  String icsImported(int count) => 'Geïmporteerde afspraken: $count';
  @override
  String icsDuplicates(int count) => 'Al in de agenda: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Terugkerende afspraken dag voor dag geschreven: $events, als $lines '
      'afspraken';
  @override
  String icsUnsupported(int count) =>
      'Terugkerende afspraken alleen op de eerste dag: $count';
  @override
  String icsSkipped(int count) => 'Overgeslagen: $count';
  @override
  String get icsImportFailed => 'Dat bestand kon niet worden geïmporteerd';
  @override
  String icsExported(int count) => 'Geëxporteerde afspraken: $count';
  @override
  String get icsExportAll => 'Alle afspraken';
  @override
  String get icsExportRange => 'Kies een periode…';
  @override
  String get icsExportQuestion => 'Welke afspraken wil je exporteren?';
  @override
  String dropRejected(String names) =>
      'Hier openen alleen Markdown-bestanden, EPUB-boeken en mappen: $names';
  @override
  String importFolderTitle(String name) => '“$name” importeren?';
  @override
  String importFolderBody(int count) =>
      'De Markdown-bestanden ($count) worden gekopieerd naar een nieuwe map '
      'in de bibliotheek. De map die je losliet, blijft zoals hij is.';
  @override
  String importFolderDone(String folder) => 'Geïmporteerd in $folder';
  @override
  String importFolderEmpty(String name) => 'Geen Markdown-bestanden in $name';
  @override
  String get importFolderSettingsTitle => 'Een map importeren';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'De Markdown-bestanden ($notes) worden gekopieerd en de webpagina’s '
      '($pages) omgezet in notities, in een nieuwe map in de bibliotheek. De '
      'oorspronkelijke map blijft zoals hij is.';
  @override
  String get importFolderTooLarge => 'Deze map is te groot om te importeren';
  @override
  String get importFolderFailed => 'De map kon niet worden geïmporteerd';
  @override
  String get importFolderReading => 'Map wordt gelezen…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Geïmporteerd in $folder (overgeslagen bestanden: $count)';
  @override
  String get epubConvertCommand => 'EPUB omzetten naar Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Een EPUB omzetten naar Markdown';
  @override
  String get epubConvertReading => 'Boek wordt gelezen…';
  @override
  String get convertPerChapter => 'Eén notitie per hoofdstuk';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notities: $notes · mappen: $folders';
  @override
  String get convertOneNote => 'Eén notitie';
  @override
  String get convertOneNoteDetail => 'Het hele boek in één notitie';
  @override
  String get convertInto => 'Naar';
  @override
  String get convertTargetNote => 'Markdown-notitie';
  @override
  String get convertStart => 'Omzetten';
  @override
  String convertProgress(int done, int total) => 'Schrijven $done van $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Omgezet naar $made (notities: $notes, afbeeldingen: $pictures)';
  @override
  String get epubConvertProtected =>
      'Dit boek is beveiligd (DRM): de tekst kan niet worden omgezet';
  @override
  String epubConvertNotABook(String name) => '“$name” is geen leesbare EPUB';
  @override
  String get epubConvertTooLarge => 'Dit boek is te groot om om te zetten';
  @override
  String get addBookToLibrary => 'Aan bibliotheek toevoegen';
  @override
  String addBookFailed(String name) =>
      '$name kon niet aan de bibliotheek worden toegevoegd';
  @override
  String get convertChapterName => 'Hoofdstuk {n}';
  @override
  String get convertOpening => 'Voorwerk';
  @override
  String get convertContents => 'Inhoud';
  @override
  String get epubConvertPickTitle => 'Kies een EPUB om om te zetten';
  @override
  String get htmlConvertCommand => 'HTML naar Markdown omzetten…';
  @override
  String get htmlConvertSettingsTitle =>
      'Een HTML-bestand naar Markdown omzetten';
  @override
  String get htmlConvertPickTitle => 'Kies een HTML-bestand om om te zetten';
  @override
  String get htmlConvertReading => 'Pagina wordt gelezen…';
  @override
  String htmlConvertMany(int count) => 'HTML-bestanden: $count';
  @override
  String htmlConvertUnreadable(String name) =>
      '“$name” kon niet worden gelezen';
  @override
  String get htmlConvertTooLarge => 'Deze pagina is te groot om om te zetten';
  @override
  String get htmlConvertCharset =>
      'De tekencodering van deze pagina wordt niet ondersteund';
  @override
  String get htmlDropTitle => 'Wat moet er met de neergezette HTML gebeuren?';
  @override
  String get htmlDropConvertDetail =>
      'Maak een notitie van de pagina, met de afbeeldingen';
  @override
  String get htmlDropAttach => 'Bijvoegen';
  @override
  String get htmlDropAttachDetail =>
      'Bewaar het bestand bij de geopende notitie, zoals het is';
  @override
  String get htmlDropBoth => 'Bijvoegen en omzetten';
  @override
  String get htmlDropBothDetail =>
      'Bewaar het bestand bij de geopende notitie '
      'en maak een notitie van de pagina';
  @override
  String get htmlDropNeedsNote =>
      'Voor bijvoegen moet er een notitie open zijn in de bibliotheek';
  @override
  String get openFileTitle => 'Bestand openen';
  @override
  String get outsideFileNote =>
      'Buiten elke bibliotheek: opgeslagen waar het staat, niet geïndexeerd, '
      'geen geschiedenis, links worden niet gevolgd';
  @override
  String get typewriterOn => 'Typemachinemodus aanzetten';
  @override
  String get typewriterOff => 'Typemachinemodus uitzetten';
  @override
  String get typewriterTitle => 'Typemachinemodus';
  @override
  String get formatNoteTitle => 'Markdown opruimen';
  @override
  String get formatNoteDone => 'De notitie is opgeruimd.';
  @override
  String get exportTitle => 'Exporteren';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Buiten de app';
  @override
  String get exportDestinationOutsideDetail =>
      'Opgeslagen waar je kiest, met het systeemvenster';
  @override
  String get exportDestinationLibrary => 'In de bibliotheek';
  @override
  String get exportDestinationLibraryDetail =>
      'Weggeschreven in een map van deze bibliotheek';
  @override
  String exportDestinationWhat(String format, String name) =>
      '“$name” exporteren als $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exporteren';
  @override
  String get pdfPaperTitle => 'Pdf-papier';
  @override
  String get pdfPaperSubtitle =>
      'Het vel waarop een geëxporteerde pdf wordt afgedrukt, voor alle '
      'bibliotheken';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Geëxporteerd naar $place';
  @override
  String exportFailed(Object error) => 'Export mislukt: $error';
  @override
  String get exportSelectionName => 'Selectie';
  @override
  String get exportLibraryTitle => 'Bibliotheek exporteren…';
  @override
  String get exportNoteTitle => 'Notitie exporteren…';
  @override
  String get exportNoteOpenOne => 'Open een notitie om die te exporteren';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Boek zonder metadata';
  @override
  String get exportEpubNoIndex =>
      'Deze map heeft geen index.md in de hoofdmap. Het boek krijgt de '
      'naam van de map en geen auteur, omslag of reeks.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md heeft geen frontmatter. Het boek krijgt de naam van de '
      'map en geen auteur, omslag of reeks.';
  @override
  String get exportAnyway => 'Toch exporteren';
  @override
  String get exportPdfPicture =>
      "De PDF is een afbeelding van de pagina's; installeer een browser "
      'voor selecteerbare tekst.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'De PDF-engine is mislukt ($reason): de notitie is als '
      'afbeelding getekend.';

  @override
  String get exportPdfNoEngineTitle => 'PDF als afbeelding';

  @override
  String get exportPdfNoEngine =>
      'Er is geen browser gevonden op deze computer. De notitie '
      "wordt getekend als een afbeelding van de pagina's: de tekst "
      'kan niet worden geselecteerd of doorzocht, en een lange '
      'notitie duurt langer.';
  @override
  String get lintFixAll => 'Alles corrigeren';
  @override
  String get lintTooLong => 'Deze notitie is te lang om hier te controleren.';
  @override
  String get formatNoteAlreadyTidy => 'De notitie was al opgeruimd.';
  @override
  String get lintRulesTitle => 'Markdown-regels';
  @override
  String get lintRulesSubtitle =>
      'Wat het opruimen regelt: lege regels in lijsten, taakvakjes, spaties '
      'na de markering en codeblokken.';
  @override
  String get lintRulesReset => 'Standaardwaarden herstellen';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Alle $all' : '$on van $all';
  @override
  String get lintRuleTightLists => 'Compacte lijsten';
  @override
  String get lintRuleTaskMarker => 'Taakvakjes';
  @override
  String get lintRuleListSpacing => 'Lijstafstand';
  @override
  String get lintRuleClosingFence => 'Sluitend hek';
  @override
  String get lintRuleFenceLanguage => 'Taal van het codeblok';
  @override
  String get lintRuleJoinWrappedItems => 'Afgebroken lijstitems samenvoegen';
  @override
  String get lintRuleJoinParagraphLines => 'Afgebroken alinea’s samenvoegen';
  @override
  String get lintRuleSplitParagraphLines => 'Regels opsplitsen in alinea’s';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Geforceerde regeleinden omzetten in alinea’s';
  @override
  String get tidyOnCloseTitle => 'Markdown opruimen bij sluiten';
  @override
  String get tidyOnCloseSubtitle =>
      'Als je een notitie sluit die je hebt bewerkt, wordt de Markdown '
      'opgeruimd zoals met de opdracht „Markdown opruimen”. Notities groter '
      'dan 4 MB blijven zoals ze zijn.';
  @override
  String get typewriterSubtitle =>
      'Houd de regel waarop je schrijft in het midden van de editor';
  @override
  String get zenMode => 'Zen-modus';
  @override
  String get zoomIn => 'Inzoomen';
  @override
  String get zoomOut => 'Uitzoomen';
  @override
  String get zoomReset => 'Zoom herstellen';
  @override
  String get zenModeEnter => 'Zen-modus openen';
  @override
  String get zenModeLeave => 'Zen-modus verlaten';
  @override
  String get keySpace => 'Spatie';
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
  String get keyArrowUp => 'Omhoog';
  @override
  String get keyArrowDown => 'Omlaag';
  @override
  String get keyArrowLeft => 'Links';
  @override
  String get keyArrowRight => 'Rechts';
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
  String get shortcutNone => 'Geen sneltoets';
  @override
  String get shortcutRestoreDefaults => 'Standaard herstellen';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Alle sneltoetsen terugzetten zoals Niman ze levert?';
  @override
  String get shortcutRevert => 'Terug naar standaard';
  @override
  String get shortcutClear => 'Sneltoets verwijderen';
  @override
  String get shortcutCapturePrompt =>
      'Druk op de toetsen. Ook Esc en Tab worden opgenomen: Annuleren is de '
      'uitweg.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Voeg Ctrl, Alt of Meta toe: een losse toets is om te typen.';
  @override
  String get shortcutMove => 'Verplaatsen';
  @override
  String get shortcutUseAnyway => 'Toch gebruiken';
  @override
  String get shortcutUndo => 'Ongedaan maken';
  @override
  String get shortcutRedo => 'Opnieuw';
  @override
  String shortcutCaptureTitle(String command) => 'Toetsen voor $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys is al van $other. Hierheen verplaatsen? $other heeft dan geen '
      'sneltoets.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys is ook $what in tekstvelden en de editor. Daar neemt je '
      'opdracht hem over.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys is ook $what in tekstvelden en de editor. Daar neemt deze '
      'cursortoets hem over.';
  @override
  String get openFileMissing =>
      'Het bestand van deze notitie staat niet op de schijf';
  @override
  String get openFileFailed => 'Kon deze notitie niet buiten Niman openen';
  @override
  String get attachmentUnreadable => 'Dit bestand kon niet worden weergegeven.';
  @override
  String get attachmentMissing => 'Dit bestand staat niet op de schijf.';
  @override
  String get attachmentOpenFailed =>
      'Kon dit bestand niet buiten Niman openen.';
  @override
  String get pictureEditAction => 'Roteren en bijsnijden';
  @override
  String get pictureRotateLeft => 'Naar links roteren';
  @override
  String get pictureRotateRight => 'Naar rechts roteren';
  @override
  String get pictureSaveCopy => 'Opslaan als kopie';
  @override
  String get pictureReplace => 'Origineel vervangen';
  @override
  String pictureSaved(String name) => 'Opgeslagen als $name';
  @override
  String get pictureReplaced =>
      'Vervangen. De oude afbeelding staat in de prullenbak.';
  @override
  String get pictureEditFailed => 'De afbeelding kon niet worden opgeslagen.';
  @override
  String get copyPlaceLink => 'Link naar deze plek kopiëren';
  @override
  String get placeLinkCopied => 'Link gekopieerd';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Map voor aantekeningen';
  @override
  String get annotationsFolderSubtitle => 'Notities bij een pdf of boek';
  @override
  String get captureFolderTitle => 'Map voor webknipsels';
  @override
  String get captureFolderSubtitle =>
      'Webpagina’s en citaten vastgelegd als nieuwe notities';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Exportmap';
  @override
  String get exportOpensInSubtitle =>
      'Waar het opslagvenster van een export opent';
  @override
  String get exportOpensInSystem => 'Waar het systeem het opent';
  @override
  String get exportOpensInLibrary => 'De map van deze bibliotheek';
  @override
  String get annotationNoteSuffix => 'Aantekening';
  @override
  String get annotateAction => 'Aantekening maken';
  @override
  String get annotationCommentHint => 'Je opmerking';
  @override
  String get annotationSaved => 'Aantekening opgeslagen';
  @override
  String get annotationOpenNote => 'Notitie openen';
  @override
  String get annotationFailed => 'De aantekening kon niet worden opgeslagen';

  @override
  String get bookmarks => 'Bladwijzers';

  @override
  String get bookmark => 'Bladwijzer';

  @override
  String get bookmarkAdd => 'Hier een bladwijzer zetten';

  @override
  String get bookmarkRemove => 'Bladwijzer verwijderen';

  @override
  String get bookmarkRemoved => 'Bladwijzer verwijderd';

  @override
  String get bookmarkFailed => 'De bladwijzer kon niet worden opgeslagen';

  @override
  String get bookmarkNeedsLibrary =>
      'Voeg toe aan de bibliotheek om bladwijzers te bewaren.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Incognito lezen';

  @override
  String get incognitoStop => 'Incognito uitschakelen';

  @override
  String get incognitoOn => 'Incognito: de leespositie wordt niet opgeslagen';

  @override
  String get incognitoTurnOff => 'Uitschakelen';

  @override
  String get incognitoAsk =>
      'Teruggaan naar de opgeslagen plek of vanaf hier verdergaan? Bij '
      'verdergaan wordt dit de opgeslagen plek.';

  @override
  String get incognitoGoBack => 'Terug naar de opgeslagen plek';

  @override
  String get incognitoGoOn => 'Vanaf hier verdergaan';

  @override
  String get bookmarksFilter => 'Bladwijzers filteren';

  @override
  String get bookmarksEmpty =>
      'Nog geen bladwijzers. De bladwijzerknop onthoudt de plek die je leest.';

  @override
  String get bookmarkRename => 'Bladwijzer hernoemen';

  @override
  String get movedToTrash => 'Naar de prullenbak verplaatst';
  @override
  String get movedMessage => 'Verplaatst';
  @override
  String treeMarkedCount(int count) => 'Geselecteerd: $count';
  @override
  String get holidaysTitle => 'Feestdagen';
  @override
  String get holidaysShownTitle => 'Feestversiering';
  @override
  String get holidaysShownSubtitle =>
      'Een tekening op Home op feestdagen, nooit in de notities';
  @override
  String get holidaysMotionTitle => 'Animatie';
  @override
  String get holidaysMotionSubtitle =>
      'Eén keer per dag, korter dan drie seconden';
  @override
  String get holidaysDaysTitle => 'Dagen';
  @override
  String get holidaysDaysSubtitle =>
      'In het begin die van je taal, een voor een te kiezen';
  @override
  String holidaysDaysValue(int on, int all) => '$on van $all';
  @override
  String get holidaysForEveryone => 'Voor iedereen';
  @override
  String get holidaysForLanguage => 'Voor jouw taal';
  @override
  String get holidaysOthers => 'Overige';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nieuwjaar',
    Holiday.valentine => 'Valentijnsdag',
    Holiday.easter => 'Pasen',
    Holiday.bookDay => 'Wereldboekendag',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Kerstmis',
    Holiday.epiphany => 'Driekoningen',
    Holiday.lunarNewYear => 'Chinees Nieuwjaar',
    Holiday.carnival => 'Carnaval',
    Holiday.firstMarch => 'Eerste maart (Mărțișor)',
    Holiday.midsummer => 'Midzomer',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Sinterklaas',
  };
  @override
  String get treeBoxesTitle => 'Selectievakjes altijd zichtbaar';
  @override
  String get treeBoxesSubtitle =>
      'Een selectievakje aan het einde van elke rij van de bestandslijst '
      'markeert de rij met een klik; een notitie openen laat de markeringen '
      'staan. Alleen op de computer.';
  @override
  String get selectRowAction => 'Selecteren';
  @override
  String get selectAllInFolderAction => 'Alle bestanden in de map selecteren';
  @override
  String get deselectInFolderAction => 'Bestanden in de map deselecteren';
  @override
  String get selectionCloseTooltip => 'Alles deselecteren';
  @override
  String get deletedMessage => 'Verwijderd';
  @override
  String deleteForeverConfirm(String name) =>
      '$name wordt definitief verwijderd';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Verwijder ook de notitie erover'
      : 'Verwijder ook de $count notities erover';

  @override
  String get deleteFileOnly => 'Alleen het bestand verwijderen';
  @override
  String get chooseDestination => 'Kies bestemming';
  @override
  String get libraryRoot => 'Basis van de bibliotheek';
  @override
  String moveTitle(String name) => 'Verplaats $name';
  @override
  String headingLevelLabel(int level) => 'Kop $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Nog geen snelnotitie. Kies een bestaande notitie, of maak een '
      'nieuwe — de snelnotitie opent hier.';
  @override
  String get quickNoteChooseAction => 'Kies een notitie…';
  @override
  String get quickNoteCreateAction => 'Nieuwe notitie maken…';
  @override
  String get quickNoteNewTitle => 'Nieuwe snelnotitie';
  @override
  String get quickNotePickerTitle => 'Snelnotitie kiezen';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nieuwe map';
  @override
  String get folderPickerEmpty => 'Nog geen mappen';
  @override
  String get folderPickerFilter => 'Filter mappen';
  @override
  String get listFolderTitle => 'Lijstmap';
  @override
  String get attachmentsFolderTitle => 'Bijlagenmap';

  // Trash (M1).
  @override
  String get trashEmpty => 'De prullenbak is leeg';
  @override
  String get trashFilterHint => 'Filteren op naam';
  @override
  String get trashNoMatches => 'Geen resultaten';
  @override
  String get trashEmptyAction => 'Prullenbak legen';
  @override
  String get trashEmptyConfirm =>
      'Dit verwijdert alles in de prullenbakmap definitief, inclusief '
      'items die Niman er niet in heeft gelegd.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name wordt definitief verwijderd (niet te herstellen)';
  @override
  String get trashDeletePermanently => 'Definitief verwijderen';
  @override
  String get trashActionFailed =>
      'Notitie kon niet worden hersteld of verwijderd';
  @override
  String get trashEmptyFailed => 'Prullenbak kon niet worden geleegd';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Open een map met Markdown-notities als bibliotheek';
  @override
  String get openLibraryExisting => 'Bestaande openen';
  @override
  String get openLibraryCreate => 'Nieuwe maken';
  @override
  String get openLibraryCreateTitle => 'Nieuwe bibliotheek maken';
  @override
  String get openLibraryFolderName => 'Mapnaam';
  @override
  String get openLibraryChooseFolder => 'Kies de bibliotheekmap';
  @override
  String get openLibraryNoneInDocuments =>
      'Hier is nog geen bibliotheek: maak er een aan.';
  @override
  String get openLibraryChooseParent =>
      'Kies de map waarin de bibliotheek wordt aangemaakt';
  @override
  String get openLibraryUnsupported =>
      'Die map wordt niet ondersteund. Kies een map op de opslag van het '
      'apparaat.';
  @override
  String get indexingTitle => 'Indexeren…';
  @override
  String get indexingPartial =>
      'Er wordt nog geïndexeerd: resultaten kunnen onvolledig zijn.';
  @override
  String indexingCount(int done, int total) => '$done van $total notities';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Je bibliotheken';
  @override
  String get libraryUnreachable => 'Onbereikbaar';
  @override
  String get libraryOpenedToday => 'Vandaag geopend';
  @override
  String get libraryOpenedYesterday => 'Gisteren geopend';
  @override
  String libraryOpenedDaysAgo(int days) => '$days dagen geleden geopend';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Geopend op ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Nu geopend';
  @override
  String get switchLibraryTitle => 'Van bibliotheek wisselen';
  @override
  String get libraryForget => 'Vergeten';
  @override
  String libraryForgetTitle(String name) => '“$name” vergeten?';
  @override
  String get libraryForgetExplained =>
      'Hij komt van deze lijst af. De map, de notities en de '
      'bibliotheekinstellingen erin worden onaangetast gelaten, en opnieuw '
      'openen brengt hem terug.';

  @override
  String get libraryForgetOpenExplained =>
      'Deze bibliotheek is nu open: hij wordt eerst gesloten en verdwijnt '
      'dan uit de lijst. De map, de notities en de bibliotheekinstellingen '
      'erin blijven ongewijzigd, en opnieuw openen brengt hem terug.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Bestandstoegang verlenen';
  @override
  String get storageAccessNeeded =>
      'Zonder “Toegang tot alle bestanden” kan Niman je notities niet '
      'lezen. Verlen het om een bibliotheek te openen.';
  @override
  String get storageAccessExplained =>
      'Niman leest je notities als gewone bestanden, dus Android moet hem '
      'toegang tot alle bestanden geven. Er wordt niets geüpload, en alleen '
      'de bibliotheekmap die je kiest wordt gelezen.';
  @override
  String folderAccessDenied(Object error) =>
      'Het systeem gaf geen toegang tot de map: $error';
  @override
  String folderPickFailed(Object error) => 'Kon geen map kiezen: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliotheekpad';
  @override
  String get reindexTitle => 'Nu herindexeren';
  @override
  String get reindexDone => 'Herindexeren afgerond';
  @override
  String get reindexFailed => 'Bibliotheek kon niet opnieuw worden gelezen';
  @override
  String get closeLibraryTitle => 'Bibliotheek sluiten';
  @override
  String get exportLogTitle => 'Debuglog exporteren';
  @override
  String get exportLogSubtitle =>
      'Sla de opgenomen evenementen op in een bestand dat je kiest';
  @override
  String get exportLogEmpty => 'De buffer van de debuglog is leeg';
  @override
  String get quickNoteUnset => 'Nog niet ingesteld';
  @override
  String exportLogDone(Object target) => 'Debuglog geëxporteerd naar $target';
  @override
  String exportLogFailed(Object error) => 'Exporteren mislukt: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Geen exacte heel-woordmatch van “$term” gevonden';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '$occurrences keer “$term” vervangen in $notes notities';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped open notities overgeslagen)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Geen exacte heel-woordmatch van “$term” '
      '${only == null ? 'gevonden' : 'gevonden in $only'}';
  @override
  String get replaceScopeWholeLibrary => 'hele bibliotheek';
  @override
  String replaceScopeNote(String note) => 'in $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'in 1 notitie' : 'in $count notities';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 notitie kon niet worden geschreven)'
      : ' ($count notities konden niet worden geschreven)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versie';
  @override
  String get changelogTitle => 'Wijzigingslog';
  @override
  String get changelogEmpty => 'Geen wijzigingen beschikbaar';
  @override
  String get changelogProjectsNotice =>
      'Projecten zijn volop in ontwikkeling: hoe ze werken kan in toekomstige '
      'updates nog veranderen.';

  @override
  String changelogWhatsNew(String version) => 'Nieuw in versie $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Geschiedenis';
  @override
  String get noteMenuTooltip => 'Notitieacties';
  @override
  String get historyCurrentVersion => 'Huidige versie';
  @override
  String get historyCurrentSubtitle => 'De notitie zoals die nu is';
  @override
  String get historyToday => 'Vandaag';
  @override
  String get historyYesterday => 'Gisteren';
  @override
  String get historyReasonSession => 'vóór bewerken';
  @override
  String get historyReasonInterval => 'tijdens bewerken';
  @override
  String get historyReasonRestore => 'vóór herstel';
  @override
  String get historyReasonSync => 'vóór sync';
  @override
  String get historyReasonReplace => 'vóór vervangen';
  @override
  String get historyReasonExternal => 'buiten Niman gewijzigd';
  @override
  String get historyReasonUnknown => 'teruggevonden';
  @override
  String get historySyncBase => 'sync-basis';
  @override
  String get historyEmpty =>
      'Nog geen versies. Niman bewaart er een zodra je de notitie gaat '
      'bewerken, en daarna hooguit één om de paar minuten terwijl je schrijft.';
  @override
  String historyKept(int kept, int limit) => '$kept van $limit versies bewaard';
  @override
  String get historyBaseKept =>
      'De sync-basis blijft ook boven de limiet bewaard.';
  @override
  String get historyOff =>
      'Geschiedenis staat uit voor deze bibliotheek '
      '(Instellingen, Prullenbak en chronologie).';
  @override
  String get historyKeepAction => 'Deze versie bewaren…';
  @override
  String get historyKeepTitle => 'Deze versie bewaren als';
  @override
  String historyKeptDone(String name) => 'Bewaard als "$name"';
  @override
  String get historyReasonKept => 'met de hand bewaard';
  @override
  String get historyKeptRelease => 'Niet meer bewaren';
  @override
  String get historyCompareTooltip => 'Twee versies vergelijken';
  @override
  String get historyCompareAction => 'Vergelijken';
  @override
  String get historyComparePick => 'Kies twee versies om te vergelijken';
  @override
  String get historyCompareVersionsSubtitle =>
      'Wat er van de oudere naar de nieuwere versie is veranderd';
  @override
  String get historyLoadFailed => 'Kon de geschiedenis niet lezen';
  @override
  String get historyCompareSubtitle => 'Vergeleken met de huidige versie';
  @override
  String get historyTabChanges => 'Wijzigingen';
  @override
  String get historyTabVersion => 'Versie';
  @override
  String get historyNoChanges => 'Zelfde tekst als de huidige versie.';
  @override
  String get historyRestoreAction => 'Deze versie herstellen';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Versie van $when herstellen?';
  @override
  String get historyRestoreConfirmBody =>
      'De huidige tekst wordt eerst in de geschiedenis bewaard, dus je kunt '
      'altijd terug.';
  @override
  String get historyRestoreConfirm => 'Herstellen';
  @override
  String historyRestored(String when) => 'Versie van $when hersteld';
  @override
  String get historyRestoreFailed => 'Kon de versie niet herstellen';
  @override
  String get actionUndo => 'Ongedaan maken';
  @override
  String diffLineRange(int start, int end) => 'Regels $start–$end';
  @override
  String diffLineSingle(int line) => 'Regel $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 ongewijzigde regel' : '$count ongewijzigde regels';
  @override
  String get historyTakeHunk => 'Hier herstellen';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? '1 wijziging herstellen' : '$count wijzigingen herstellen';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'De gekozen wijzigingen keren terug naar de tekst van deze versie. De '
      'notitie zoals die nu is wordt eerst als versie bewaard, dus je kunt dit '
      'ongedaan maken.';
  @override
  String get historyNoteChangedReloaded =>
      'De notitie is veranderd terwijl je hier was — de vergelijking is '
      'bijgewerkt.';
  @override
  String get historyVersionsTitle => 'Te bewaren versies';
  @override
  String get historyVersionsSubtitle => 'Voor elke notitie';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Geen' : '$count';
  @override
  String get historyIntervalTitle => 'Nieuwe versie hooguit elke';
  @override
  String get historyIntervalSubtitle =>
      'Tijdens het schrijven; beginnen met bewerken bewaart er altijd een';
  @override
  String get historyIntervalOff => 'Er worden geen versies bewaard';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcriptie';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Geen';
  @override
  String get transcriptionLanguageTitle => 'Taal';
  @override
  String get transcriptionLanguageSubtitle =>
      'De taal die in je opnames wordt gesproken. Die opgeven is nauwkeuriger '
      'dan hem laten herkennen.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Zoals de app ($language)';
  @override
  String get transcriptionLanguageDetect => 'Automatisch herkennen';
  @override
  String get transcriptionModelsTitle => 'Transcriptiemodellen';
  @override
  String transcriptionModelsUsed(String size) => '$size in gebruik';
  @override
  String get transcriptionModelsInstalled => 'Gedownload';
  @override
  String get transcriptionModelsDownloading => 'Bezig met downloaden';
  @override
  String get transcriptionModelsAvailable => 'Beschikbaar';
  @override
  String get transcriptionModelsFooter =>
      'Modellen blijven in de opslag van de app op dit apparaat. Ze worden '
      'niet naar de bibliotheek gekopieerd of gesynchroniseerd.';
  @override
  String get transcriptionModelDefault => 'Standaard';
  @override
  String get transcriptionModelSlow => 'Traag';
  @override
  String get transcriptionModelHintTiny => 'Snelst, minst nauwkeurig';
  @override
  String get transcriptionModelHintBase =>
      'Goede balans tussen snelheid en nauwkeurigheid';
  @override
  String get transcriptionModelHintSmall => 'Nauwkeuriger, ongeveer 3× trager';
  @override
  String get transcriptionModelHintMedium =>
      'Zeer nauwkeurig, traag op een telefoon';
  @override
  String get transcriptionModelHintLarge =>
      'Nauwkeurigst, heeft veel geheugen nodig';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Model $model verwijderen?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Dit maakt $size vrij. Je kunt het model later opnieuw downloaden.';
  @override
  String get downloadFailed =>
      'Downloaden mislukt. Controleer de verbinding en probeer het opnieuw.';
  @override
  String get actionRetry => 'Opnieuw proberen';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Verbinding verbroken, nieuwe poging…';
  @override
  String downloadPaused(String progress) => 'Gepauzeerd bij $progress';
  @override
  String get actionResume => 'Hervatten';
  @override
  String get audioTranscribe => 'Transcriberen';
  @override
  String get audioTrim => 'Inkorten';
  @override
  String get audioTrimWavOnly => 'Alleen WAV-clips kunnen worden ingekort';
  @override
  String get audioTrimFailed => 'De clip kon niet worden ingekort.';
  @override
  String get audioTrimReplaced =>
      'Vervangen. De oude clip staat in de prullenbak.';
  @override
  String get audioTranscriptNote => 'Transcriptie opslaan als notitie';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name bestaat al. Vervangen?';
  @override
  String get audioTranscriptNoteFailed =>
      'De notitie kon niet worden opgeslagen.';
  @override
  String get audioTranscribeUnsupported => 'Alleen WAV-opnames op dit apparaat';
  @override
  String get transcriptionQueued => 'In de wachtrij';
  @override
  String get transcriptionPreparing => 'Audio voorbereiden…';
  @override
  String transcriptionRunning(int percent) => 'Transcriberen… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '$model downloaden · $percent%';
  @override
  String get transcriptionSaved =>
      'Transcriptie toegevoegd aan de beschrijving';
  @override
  String get transcriptionNoSpeech => 'Geen spraak herkend in deze opname';
  @override
  String get transcriptionFailed => 'Transcriptie mislukt';
  @override
  String get transcriptionPickModelTitle => 'Kies een model';
  @override
  String get transcriptionPickModelBody =>
      'De transcriptie gebeurt op dit apparaat en de opname wordt nooit '
      'geüpload. Het model wordt één keer gedownload.';
  @override
  String get transcriptionPickModelAction => 'Downloaden en transcriberen';
  @override
  String get transcriptionModelRecommended => 'Aanbevolen';
  @override
  String get transcriptionExistingTitle =>
      'Deze opname heeft al een beschrijving';
  @override
  String get transcriptionExistingBody =>
      'Vervangen door de transcriptie, of de transcriptie eronder toevoegen?';
  @override
  String get transcriptionAppend => 'Eronder toevoegen';
  @override
  String get transcriptionReplace => 'Vervangen';
  @override
  String get settingsSectionSync => 'Synchronisatie';
  @override
  String get syncNotConfigured => 'Niet ingesteld voor deze bibliotheek';
  @override
  String get syncNeverSynced => 'Nog nooit gesynchroniseerd';
  @override
  String syncLastSynced(String when) => 'Gesynchroniseerd $when';
  @override
  String get syncRunning => 'Synchroniseren…';
  @override
  String syncScreenSubtitle(String library) => 'Bibliotheek $library';
  @override
  String get syncUrlLabel => 'Mapadres';
  @override
  String get syncUrlRequired => 'Voer het serveradres in';
  @override
  String get syncUrlHint =>
      'De map moet al bestaan. Kopieer het adres zoals de server '
      'het toont.';
  @override
  String get syncBackendWebdav => 'WebDAV-server';
  @override
  String get syncBackendFolder => 'Lokale map';
  @override
  String get syncFolderLabel => 'Map';
  @override
  String get syncFolderChoose => 'Kies een map…';
  @override
  String get syncFolderHint =>
      'Een map op dit apparaat die een ander programma gesynchroniseerd houdt '
      '— Syncthing, Dropbox, OneDrive, Google Drive. De bibliotheek wordt '
      'ermee gesynchroniseerd zoals met een server.';
  @override
  String get syncFolderRequired => 'Kies eerst een map';
  @override
  String get syncHttpWarning =>
      'Onversleutelde verbinding: prima via een VPN of op je '
      'lokale netwerk.';
  @override
  String get syncUserLabel => 'Gebruiker';
  @override
  String get syncUserHint =>
      'Laat leeg als de server geen inloggegevens vraagt.';
  @override
  String get syncPasswordLabel => 'Wachtwoord';
  @override
  String get syncPasswordHint =>
      'Bewaard in de sleutelhanger van dit apparaat, nooit in de '
      'bestanden van de bibliotheek.';
  @override
  String get syncPasswordKeepHint =>
      'Laat leeg om het opgeslagen wachtwoord te houden.';
  @override
  String get syncShowPassword => 'Wachtwoord tonen';
  @override
  String get syncHidePassword => 'Wachtwoord verbergen';
  @override
  String get syncTestAction => 'Verbinding testen';
  @override
  String get syncTesting => 'Testen…';
  @override
  String get syncRetargetWarning =>
      'Met een nieuw adres of een andere gebruiker begint de '
      'volgende sync opnieuw als eerste sync.';
  @override
  String get syncTestOk => 'Verbinding werkt';
  @override
  String get syncModeFull => 'Volledige modus';
  @override
  String get syncModeCompatible => 'Compatibele modus';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lezen, schrijven en verwijderen';
  @override
  String get syncCapEtags => 'Bestandsvingerafdrukken (ETags)';
  @override
  String get syncCapNoEtags => 'Geen bestandsvingerafdrukken (ETags)';
  @override
  String get syncCapNoEtagsDetail =>
      'Vergelijkt grootte en datum; downloadt opnieuw bij twijfel';
  @override
  String get syncCapGuarded => 'Beveiligde schrijfacties';
  @override
  String get syncCapUnguarded => 'Onbeveiligde schrijfacties';
  @override
  String get syncCapUnguardedDetail =>
      'Controleert het bestand op de server vlak voor het '
      'schrijven';
  @override
  String get syncCapMove => 'Hernoemt zonder opnieuw te uploaden';
  @override
  String get syncCapNoMove => 'Geen hernoemen op de server';
  @override
  String get syncCapNoMoveDetail =>
      'Hernoemen wordt verwijderen plus een nieuwe upload';
  @override
  String get syncCompatibleNote =>
      'In compatibele modus werkt sync hetzelfde, met iets meer '
      'verzoeken.';
  @override
  String get syncTestInvalidUrl => 'Geen geldig adres';
  @override
  String get syncTestInvalidUrlHint =>
      'Voer een adres in dat met http:// of https:// begint, '
      'zonder gebruiker of wachtwoord erin.';
  @override
  String get syncTestOffline => 'Server niet bereikbaar';
  @override
  String get syncTestOfflineHint =>
      'Staat de VPN aan? Een adres als 10.x of 192.168.x werkt '
      'alleen vanaf hetzelfde netwerk.';
  @override
  String get syncTestAuth => 'Gebruiker of wachtwoord geweigerd';
  @override
  String get syncTestAuthHint => 'Controleer ze en test opnieuw.';
  @override
  String get syncTestNotFound => 'De map bestaat niet';
  @override
  String get syncTestNotFoundHint =>
      'Maak hem aan op de server of corrigeer het adres.';
  @override
  String get syncTestUnsupported => 'Geen WebDAV-map';
  @override
  String get syncTestUnsupportedHint =>
      'De server antwoordt, maar niet als WebDAV.';
  @override
  String get syncTestFailed => 'De test is mislukt';
  @override
  String get syncSaveFailed =>
      'De instellingen zijn niet opgeslagen: het wachtwoord kon hier niet '
      'worden bewaard.';
  @override
  String get syncTestCertificate => 'Het certificaat is niet vertrouwd';
  @override
  String get syncTestCertificateHint =>
      'Het certificaat kan niet worden geverifieerd. Vertrouw het alleen als '
      'de vingerafdruk overeenkomt met die de server toont.';
  @override
  String get syncCertTrustTitle => 'Dit certificaat vertrouwen?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Het certificaat voor $host kan niet worden '
      'geverifieerd.\n\nSHA-256-vingerafdruk:\n$fingerprint\n\nVertrouw '
      'het alleen als dit het certificaat is dat je verwacht. Niman '
      'accepteert alleen dit ene certificaat voor deze bestemming en '
      'geen ander.';
  @override
  String get syncCertTrustAction => 'Dit certificaat vertrouwen';
  @override
  String get syncCertTrustedTitle => 'Certificaat vertrouwd';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Dit certificaat vergeten?';
  @override
  String get syncCertForgetBody =>
      'Deze bestemming wordt opnieuw getest tegen het certificaatarchief van '
      'het apparaat, en een zelfondertekend certificaat moet nog één keer '
      'worden bevestigd. Verder verandert er niets.';
  @override
  String get syncCertForgetAction => 'Vergeten';
  @override
  String get syncNowAction => 'Nu synchroniseren';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adres, gebruiker en wachtwoord';
  @override
  String get syncRetestTitle => 'Server opnieuw testen';
  @override
  String syncProbedAgo(String when) => 'Laatste test $when';
  @override
  String get syncDisconnectTitle => 'Deze bibliotheek ontkoppelen';
  @override
  String get syncDisconnectSubtitle => 'Bestanden blijven hier en op de server';
  @override
  String get syncDisconnectConfirmTitle => 'Sync ontkoppelen?';
  @override
  String get syncDisconnectConfirmBody =>
      'Deze bibliotheek wordt op dit apparaat niet meer '
      'gesynchroniseerd. Er wordt geen bestand verwijderd, hier '
      'noch op de server. Koppel je hem opnieuw, dan begint de '
      'eerste sync opnieuw.';
  @override
  String get syncDisconnectConfirm => 'Ontkoppelen';
  @override
  String get syncFirstTitle => 'Eerste sync';
  @override
  String get syncFirstIntro =>
      'De bibliotheek is vergeleken met de map op de server:';
  @override
  String get syncFirstUpload => 'Te uploaden';
  @override
  String get syncFirstDownload => 'Te downloaden';
  @override
  String get syncFirstBoth => 'Aan beide kanten';
  @override
  String get syncFirstBothHint =>
      'Gelijk: geen overdracht. Verschillend: op te lossen';
  @override
  String get syncFirstNoDelete =>
      'De eerste sync verwijdert niets, hier noch op de server.';
  @override
  String get syncStartAction => 'Starten';
  @override
  String syncMassTrashTitle(int count) =>
      '$count bestanden naar de prullenbak verplaatsen?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count van de $total gesynchroniseerde bestanden '
      'ontbreken op de server. Meestal betekent dat een verkeerd '
      'adres, een niet-gekoppelde NAS-schijf of een per ongeluk '
      'geleegde map.';
  @override
  String get syncMassTrashHint =>
      'Heb je ze echt op een ander apparaat verwijderd, bevestig '
      'dan: hier gaan ze naar de prullenbak.';
  @override
  String get syncMassTrashConfirm => 'Naar de prullenbak';
  @override
  String syncMassDeleteTitle(int count) =>
      '$count bestanden van de server verwijderen?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count van de $total gesynchroniseerde bestanden '
      'ontbreken hier. Heb je ze niet verwijderd, annuleer dan '
      'en controleer de bibliotheekmap.';
  @override
  String get syncMassDeleteConfirm => 'Van server verwijderen';
  @override
  String get syncStageConnecting => 'Verbinden met de server…';
  @override
  String get syncStageComparing => 'Vergelijken met de server…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synchroniseren · $done van $total';
  @override
  String get syncStatusWarnings => 'Gesynchroniseerd met waarschuwingen';
  @override
  String syncConflictsHeader(int count) =>
      'Hier en op de server gewijzigd · $count';
  @override
  String get syncConflictHint => 'Geen van beide versies is aangeraakt';
  @override
  String get syncResolveAction => 'Oplossen';
  @override
  String syncFailuresHeader(int count) => 'Niet gesynchroniseerd · $count';
  @override
  String get syncFailuresHint => 'Bij de volgende sync opnieuw geprobeerd';
  @override
  String get syncAbortAuth => 'Wachtwoord geweigerd door de server';
  @override
  String get syncAbortMissingPassword => 'Geen wachtwoord opgeslagen';
  @override
  String get syncAbortOffline => 'Server niet bereikbaar';
  @override
  String get syncAbortRemoteMissing => 'De map op de server is weg';
  @override
  String get syncAbortUnsupported => 'De server werkt niet meer als WebDAV';
  @override
  String get syncAbortFailed => 'Sync is mislukt';
  @override
  String get syncAbortNotConfirmed => 'Sync geannuleerd';
  @override
  String get syncAbortNothingTouched =>
      'Er is geen bestand aangeraakt. Je wijzigingen blijven '
      'hier tot de volgende geslaagde sync.';
  @override
  String syncLastSuccess(String when) => 'Laatste geslaagde sync $when';
  @override
  String get syncNoSuccessYet => 'Nog geen geslaagde sync';
  @override
  String get syncUpdatePasswordAction => 'Wachtwoord bijwerken';
  @override
  String get syncRetryAction => 'Opnieuw proberen';
  @override
  String get syncOpenSettingsAction => 'Instellingen';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Gesynchroniseerd · 1 elders verwijderd bestand staat in '
            'de prullenbak'
      : 'Gesynchroniseerd · $count elders verwijderde bestanden '
            'staan in de prullenbak';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Gesynchroniseerd · 1 conflict op te lossen'
      : 'Gesynchroniseerd · $count conflicten op te lossen';
  @override
  String get syncShowAction => 'Tonen';
  @override
  String get syncConflictTitle => 'Conflict oplossen';
  @override
  String get syncConflictBinary =>
      'Geen tekstbestand: kies welke kopie je houdt.';
  @override
  String get syncConflictKeepNote =>
      'De kopie die je niet houdt, blijft in de geschiedenis van '
      'de notitie.';
  @override
  String get syncKeepLocal => 'Versie van dit apparaat houden';
  @override
  String get syncKeepRemote => 'Versie van de server houden';
  @override
  String get syncConflictLoadFailed => 'Kon de twee versies niet lezen';
  @override
  String get syncResolveFailed => 'Kon het conflict niet oplossen';
  @override
  String get syncResolved => 'Conflict opgelost';
  @override
  String get syncConflictMoved =>
      'Een van de versies is intussen gewijzigd: het conflict is opnieuw '
      'gelezen, kies opnieuw.';
  @override
  String get syncSectionWhen => 'Wanneer synchroniseren';
  @override
  String get syncAutoTitle => 'Automatisch';
  @override
  String get syncAutoSubtitle =>
      'Na wijzigingen, bij openen en met tussenpozen';
  @override
  String get syncIntervalTitle => 'Interval voor servercontrole';
  @override
  String get syncIntervalSubtitle => 'Alleen terwijl de app open is';
  @override
  String get syncIntervalDialogBody =>
      'Om wijzigingen van andere apparaten te zien terwijl de app open is. '
      'Met “Nooit” alleen na wijzigingen en bij openen.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minuut' : '$count minuten';
  @override
  String get syncIntervalNever => 'Nooit';
  @override
  String get syncWifiOnlyTitle => 'Alleen via wifi';
  @override
  String get syncWifiOnlySubtitle =>
      'Via mobiele data alleen handmatig synchroniseren';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 wijziging wacht' : '$count wijzigingen wachten';
  @override
  String syncRetryIn(String wait) => 'nieuwe poging over $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Wachten op wifi';
  @override
  String get syncWaitingForNetwork => 'Wachten op verbinding';
  @override
  String get syncMobileDataHint =>
      '“Nu synchroniseren” gebruikt toch mobiele data.';
  @override
  String get syncQueueKeptHint =>
      'Wijzigingen blijven hier, ook als je de app sluit, en worden vanzelf '
      'verstuurd zodra de server reageert.';
  @override
  String get syncAutoPaused => 'Automatische sync gepauzeerd';
  @override
  String get syncPausedAuthHint =>
      'Gaat verder zodra je het wachtwoord bijwerkt of handmatig '
      'synchroniseert.';
  @override
  String get syncPausedServerHint =>
      'Gaat verder zodra je het adres corrigeert of handmatig synchroniseert.';
  @override
  String get syncPausedConfirmHint =>
      '“Nu synchroniseren” toont wat er verwijderd zou worden en vraagt '
      'eerst.';
  @override
  String get syncNeedsConfirmation => 'Wacht op je bevestiging';
  @override
  String get syncMergeIntro =>
      'Wijzigingen die elkaar niet overlappen, zijn al samengevoegd; kies wat '
      'je houdt waar ze elkaar wel overlappen.';
  @override
  String get syncMergeClean =>
      'De twee versies voegen zichzelf samen: niets overlapt.';
  @override
  String get syncMergeNoBase =>
      'Er is geen gemeenschappelijke versie om op samen te voegen: overal '
      'waar de kopieën verschillen kies je zelf.';
  @override
  String syncMergeOverlap(int index, int total) => 'Overlap $index van $total';
  @override
  String get syncMergeFromLocal => 'Van dit apparaat';
  @override
  String get syncMergeFromRemote => 'Van de server';
  @override
  String get syncMergeRemovedLines => 'Verwijderde regels';
  @override
  String get syncMergeAbsentLines => 'Niet in deze kopie';
  @override
  String get syncMergeKeepLocal => 'Van mij';
  @override
  String get syncMergeKeepRemote => 'Van de server';
  @override
  String get syncMergeKeepBoth => 'Beide';
  @override
  String get syncMergeSave => 'Samenvoeging opslaan';
  @override
  String get syncMergeKeepWhole => 'Of houd één hele kopie';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Overslaan';
  @override
  String get welcomeNext => 'Volgende';
  @override
  String get welcomeBack => 'Terug';
  @override
  String get welcomeStart => 'Begin met schrijven';
  @override
  String get welcomeClose => 'Sluiten';
  @override
  String get welcomeNotesTitle => 'Je notities zijn bestanden';
  @override
  String get welcomeNotesBody =>
      'Eén notitie is één .md-bestand, in mappen die jij kiest. Geen '
      'account en geen eigen formaat: ze blijven van jou, ook zonder '
      'Niman, en synchroniseren met je eigen server.';
  @override
  String get welcomeModesTitle => 'Schrijf zoals jij wilt';
  @override
  String get welcomeModesBody =>
      'Zie de notitie opgemaakt terwijl je schrijft, of schrijf de '
      'Markdown ervan. Met [[ koppel je een andere notitie; formules en '
      'diagrammen tekenen zichzelf.';
  @override
  String get welcomeKindsTitle => 'Een notitie kan meer zijn';
  @override
  String get welcomeKindsBody =>
      'Een boodschappenlijst, een bord, een stapel flashcards, een '
      'presentatie. Alleen de weergave verandert: het bestand blijft een '
      'notitie.';
  @override
  String get welcomeWorkTitle => 'Pak iets groots aan';
  @override
  String get welcomeWorkBody =>
      'Een project houdt een roman, een cursus, een scriptie of software '
      'bij elkaar. Op een whiteboard leg je notities en afbeeldingen '
      'neer en verbind je ze met pijlen.';
  @override
  String get welcomeReadTitle => 'Lees en studeer';
  @override
  String get welcomeReadBody =>
      "Pdf's, boeken en strips openen waar je gebleven was. Wat je "
      'markeert komt in een notitie en kan flashcards worden om te '
      'herhalen.';
  @override
  String get welcomeDaysTitle => 'Houd je dagen bij';
  @override
  String get welcomeDaysBody =>
      'Taken met deadlines en herinneringen, elke dag een notitie in het '
      'dagboek, afspraken in de agenda. Start verzamelt wat je vandaag '
      'nodig hebt.';
  @override
  String get welcomeQuestionTitle => 'Heb je eerder Markdown geschreven?';
  @override
  String get welcomeQuestionNote =>
      'Dit bepaalt alleen hoe de app start. Je kunt elke editor '
      'altijd aan- of uitzetten in Instellingen → Editor.';
  @override
  String get welcomeAnswerNone => 'Nooit';
  @override
  String get welcomeAnswerNoneHint =>
      'De live-editor, en de Markdown-bron wordt niet aangeboden '
      'tot je die aanzet.';
  @override
  String get welcomeAnswerSome => 'Een beetje';
  @override
  String get welcomeAnswerSomeHint =>
      'De live-editor opent notities; de Markdown-bron is één '
      'schakelaar verderop.';
  @override
  String get welcomeAnswerFluent => 'Altijd';
  @override
  String get welcomeAnswerFluentHint => 'De Markdown-bron, zoals de app komt.';
  @override
  String get welcomeTourOffer => 'Laat me de app zien';
  @override
  String get welcomeTourOfferNote =>
      'De rondleiding begint zodra je eerste bibliotheek open is, '
      'en wijst naar de echte bediening.';
  @override
  String get welcomeDeckCommand => 'Wat Niman kan';
  @override
  String get welcomeTourCommand => 'Rondleiding volgen';
  @override
  String get tourDone => 'Klaar';
  @override
  String get tourOfferTitle => 'Zal ik je rondleiden?';
  @override
  String get tourOfferBody =>
      'Een paar stappen door de app, wijzend naar de echte '
      'bediening. Je kunt bij elke stap stoppen en later verdergaan '
      'vanuit het opdrachtpalet.';
  @override
  String get tourOfferYes => 'Laat zien';
  @override
  String get tourOfferNo => 'Nu niet';
  @override
  String get tourTreeTitle => 'Je bibliotheek';
  @override
  String get tourTreeBody =>
      'Dit is de map die je koos, map voor map. Alles wat je buiten '
      'Niman met een bestand doet, verschijnt hier zodra het '
      'aankomt.';
  @override
  String get tourCreateTitle => 'Een notitie maken';
  @override
  String get tourCreateBody =>
      'Notities, lijsten, spraaknotities, sjablonen, mappen en de '
      'snelnotitie beginnen allemaal hier.';
  @override
  String get tourNoteTitle => 'Eén notitie tegelijk';
  @override
  String get tourNoteBody =>
      'De notitie op het scherm; de geopende blijven in tabbladen '
      'erboven, en een tweede paneel kan ernaast openen in een '
      'breed venster.';
  @override
  String get tourModesTitle => 'Drie manieren om te schrijven';
  @override
  String get tourModesBody =>
      'Schrijf de Markdown-bron, schrijf haar zoals ze leest, of '
      'lees haar — deze schakelaar geldt per notitie, en de '
      'bibliotheekinstelling bepaalt wat opent.';
  @override
  String get tourToolbarTitle => 'De werkbalk';
  @override
  String get tourToolbarBody =>
      'Opmaak op de regel waar je bent, en dezelfde acties bij '
      'rechtsklikken. Elk construct dat Niman leest staat in het '
      'spiekbriefje.';
  @override
  String get tourCheatsheetTitle => 'Elk construct, ernaast geschreven';
  @override
  String get tourCheatsheetBody =>
      'Dit is het spiekbriefje. Elk voorbeeld kan worden '
      'gekopieerd, en Invoegen zet het in de notitie die je open '
      'hebt.';
  @override
  String get tourCheatsheetOpen => 'Openen';
  @override
  String get tourDockTitle => 'Structuur, tags, geschiedenis';
  @override
  String get tourDockBody =>
      'De structuur van de notitie, haar tags en haar eerdere '
      'versies, ernaast. Op een telefoon opent het notitiemenu '
      'dezelfde drie.';
  @override
  String get tourLibraryTitle => 'Het bibliotheekmenu';
  @override
  String get tourLibraryBody =>
      'Je bibliotheek staat met haar naam bovenaan de balk. Het menu '
      'opent een andere bibliotheek, toont de synchronisatie, importeert '
      'een map en sluit deze.';
  @override
  String get tourPlacesBody =>
      'Start, Notities, Te doen, Dagboek, Boeken, Studeren, Projecten en '
      'Statistieken, elk met zijn naam. Een rechtsklik op een plaats '
      'opent het menu: ernaast openen bij je notities, of verbergen in '
      'de balk.';
  @override
  String get tourBarBody =>
      'De vier plaatsen die je het meest gebruikt; Instellingen → '
      'Navigatie kiest ze. De rest staat onder Meer.';
  @override
  String get tourColumnTitle => 'Een kolom voor elke plaats';
  @override
  String get tourColumnBody =>
      'Naast de notities heeft elke plaats een eigen kolom: de boom van '
      'Notities, de weergaven van Te doen, de maand van het Dagboek, de '
      'planken van Boeken, de stapels van Studeren. Op de plaats waar je '
      'bent drukken toont of verbergt hem.';
  @override
  String get tourSearchBody =>
      'Notities, taken, opdrachten en instellingen in één zoekactie: typ '
      'om naar een ervan te springen, of om hem uit te voeren.';
  @override
  String get tourCreatePhoneBody =>
      'De + opent het blad Nieuw: een notitie, een taak, een gebeurtenis, '
      'de dagboeknotitie van vandaag en de rest. Ingedrukt gehouden maakt '
      'hij wat bij de plaats hoort.';
  @override
  String get tourMoreBody =>
      'De plaatsen die de balk weglaat, dan de bibliotheek — wisselen, '
      'synchronisatie, importeren, prullenbak — en de Instellingen.';
  @override
  String get tourNotePhoneBody =>
      'De notitie op het scherm. De notities die je opende blijven open: '
      'het getal in de balk opent de lijst.';
  @override
  String welcomePageOf(int page, int of) => '$page van $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Geneste vakjes mee aanvinken';
  @override
  String get cascadeChecklistSubtitle =>
      'Een vakje aanvinken vinkt ook de eronder geneste aan. '
      'Uitzetten laat ze zoals ze zijn.';
  @override
  String get linkPreviewTitle => 'Linkvoorbeeld';
  @override
  String get linkPreviewSubtitle =>
      'Beweeg de muis over een link in de leesweergave, of houd Ctrl (⌘ op '
      'een Mac) ingedrukt boven een link in de editor, om de notitie '
      'waarnaar hij verwijst in een kleine kaart te zien. Houd op een '
      'touchscreen een link in de leesweergave ingedrukt.';
  @override
  String get linkPreviewOpen => 'Openen';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Index opnieuw opbouwen';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Bedoelde je $fix?';
  @override
  String get templateHintNoFix =>
      'Geen correctie voorgesteld — de tekst blijft zoals geschreven.';
  @override
  String get templateHintFixAction => 'Corrigeren';
  @override
  String get templateHintDismissAction => 'Negeren';
  @override
  String templateProblems(int count) => count == 1
      ? '1 probleem in dit sjabloon'
      : '$count problemen in dit sjabloon';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Koppen in $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokken in $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Koppen in de hele bibliotheek';
  @override
  String get wikilinkBlocksEverywhere => 'Blokken in de hele bibliotheek';
  @override
  String wikilinkPlacesIn(String named) => 'Plaatsen in $named';
  @override
  String get wikilinkThisNote => 'deze notitie';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Geen kop komt overeen met “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Geen blok komt overeen met “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Geen notitie komt overeen met “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Geen bestand komt overeen met “$query”.';
  @override
  String get wikilinkNoHeading => 'deze notitie heeft geen kop met die naam';
  @override
  String get wikilinkNoBlock => 'deze notitie heeft geen blok met die id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'geen notitie in de bibliotheek heeft zo’n kop';
  @override
  String get wikilinkNoBlockAnywhere =>
      'geen notitie in de bibliotheek heeft een blok met die id';
  @override
  String get wikilinkNoNote =>
      'niets in de bibliotheek heeft die naam of dat alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Een pagina kies je; die staat niet in een lijst: typ het nummer.';
  @override
  String get wikilinkFooterMove => 'verplaatsen';
  @override
  String get wikilinkFooterOr => 'of';
  @override
  String get wikilinkFooterInsert => 'invoegen';
  @override
  String get wikilinkFooterClose => 'sluiten';
  @override
  String get suggesterPageHint => 'typ een nummer';
  @override
  String get suggesterChapterHint => 'noem een bestand in het boek';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'geopende accolades zonder slot: niets sluit deze placeholder';
  @override
  String get templateProblemEmptyPlaceholder =>
      'lege placeholder: geen naam tussen de accolades';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'onbekende placeholder “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” heeft geen label: het vraagt niets, en de placeholder blijft '
      'staan';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” heeft geen naam: het telt niets, en de placeholder blijft staan';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” neemt geen filters: de cursor wordt niet geplaatst, en de '
      'placeholder blijft staan';
  @override
  String get templateProblemUnclosedQuote =>
      'niet-gesloten aanhalingsteken in de datumnotatie: alles erna wordt als '
      'gewone tekst gelezen';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'onbekend datumsymbool “$token”';
  @override
  String get templateProblemEmptyFilter => 'leeg filter: geen naam na de “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” verschuift een datum: alleen $formats nemen een verschuiving, '
      'en alleen vóór elk ander filter';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” is geen datumverschuiving: een verschuiving is een aantal en '
      'een eenheid, zoals “+7d” of “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” zet vast op $units, niet op “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” heeft een getal nodig voor de breedte, en “$argument” is er '
      'geen';
  @override
  String templateProblemUnknownFilter(String name) => 'onbekend filter “$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Volledig scherm';
  @override
  String get commandInsertDiagram => 'Diagram invoegen…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Alle $count soorten';

  @override
  String get diagramCommonKinds => 'Veelgebruikte soorten';

  @override
  String diagramOpensBuilder(String kind) => '$kind, opent de bouwer';

  @override
  String diagramInsertsStarter(String kind) =>
      '$kind, voegt een startvoorbeeld in';

  @override
  String get diagramKindFlowchart => 'Stroomdiagram';

  @override
  String get diagramHintFlowchart => 'Stappen en keuzes';

  @override
  String get diagramKindSequence => 'Sequentiediagram';

  @override
  String get diagramHintSequence => 'Berichten op volgorde';

  @override
  String get diagramKindPie => 'Taartdiagram';

  @override
  String get diagramHintPie => 'Delen van een geheel';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Taken op datums';

  @override
  String get diagramKindMindMap => 'Mindmap';

  @override
  String get diagramHintMindMap => 'Ideeën rond een kern';

  @override
  String get diagramKindTimeline => 'Tijdlijn';

  @override
  String get diagramHintTimeline => 'Gebeurtenissen op volgorde';

  @override
  String get diagramKindClass => 'Klassediagram';

  @override
  String get diagramHintClass => 'Typen en relaties';

  @override
  String get diagramKindState => 'Toestandsdiagram';

  @override
  String get diagramHintState => 'Toestanden en overgangen';

  @override
  String get diagramKindEr => 'Entiteit-relatie';

  @override
  String get diagramHintEr => 'Entiteiten en relaties';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Mensen en systemen';

  @override
  String get diagramKindRequirement => 'Vereisten';

  @override
  String get diagramHintRequirement => 'Eisen en wat ze dekt';

  @override
  String get diagramKindJourney => 'Gebruikersreis';

  @override
  String get diagramHintJourney => 'Hoe een taak verliep';

  @override
  String get diagramKindGitGraph => 'Git-graaf';

  @override
  String get diagramHintGitGraph => 'Branches en commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kaarten in kolommen';

  @override
  String get diagramKindQuadrant => 'Kwadrant';

  @override
  String get diagramHintQuadrant => 'Punten op twee assen';

  @override
  String get diagramKindXyChart => 'XY-diagram';

  @override
  String get diagramHintXyChart => 'Balken en lijnen';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Stromen tussen knooppunten';

  @override
  String get diagramKindBlock => 'Blok';

  @override
  String get diagramHintBlock => 'Blokken op een raster';

  @override
  String get diagramKindPacket => 'Pakket';

  @override
  String get diagramHintPacket => 'Velden per bit';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Krommen over assen';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Een boom als vlakken';

  @override
  String get diagramKindArchitecture => 'Architectuur';

  @override
  String get diagramHintArchitecture => 'Diensten en koppelingen';

  @override
  String get commandExpandSelection => 'Selectie uitbreiden';

  @override
  String get commandShrinkSelection => 'Selectie verkleinen';

  @override
  String get commandGoToHeading => 'Ga naar kop';

  @override
  String get commandGoToLine => 'Ga naar regel';

  @override
  String get commandNextHeading => 'Volgende kop';

  @override
  String get commandPreviousHeading => 'Vorige kop';

  @override
  String get commandToggleFold => 'In-/uitvouwen';

  @override
  String get commandFoldAll => 'Alles invouwen';

  @override
  String get commandUnfoldAll => 'Alles uitvouwen';

  @override
  String goToLineHint(int line, int lines) =>
      'Regel $line van $lines. Typ een regelnummer, of regel:kolom.';

  @override
  String get commandInsertTemplate => 'Sjabloon invoegen';
  @override
  String get commandInsertColumns => 'Kolommen invoegen';

  @override
  String get commandInsertEisenhower => 'Eisenhower-matrix invoegen';

  @override
  String get eisenhowerMatrix => 'Eisenhower-matrix';

  @override
  String get commandInsertMindMap => 'Mindmap invoegen';

  @override
  String get commandConvertListToMindMap => 'Lijst omzetten in mindmap';
  @override
  String get commandMoveLineUp => 'Regel omhoog verplaatsen';
  @override
  String get commandMoveLineDown => 'Regel omlaag verplaatsen';
  @override
  String get commandDuplicateLineUp => 'Regel omhoog dupliceren';
  @override
  String get commandDuplicateLineDown => 'Regel omlaag dupliceren';
  @override
  String get commandDeleteLine => 'Regel verwijderen';
  @override
  String get commandInsertLineBelow => 'Regel eronder invoegen';
  @override
  String get commandInsertLineAbove => 'Regel erboven invoegen';
  @override
  String get commandSelectLine => 'Regel selecteren';

  @override
  String get commandFormatTable => 'Tabel opmaken';
  @override
  String get commandGoToMatchingBracket => 'Ga naar het bijbehorende haakje';
  @override
  String get commandToggleComment => 'Commentaar in-/uitschakelen';
  @override
  String get commandJoinLines => 'Regels samenvoegen';
  @override
  String get commandUpperCase => 'Omzetten naar hoofdletters';
  @override
  String get commandLowerCase => 'Omzetten naar kleine letters';
  @override
  String get commandTitleCase => 'Omzetten naar titelnotatie';
  @override
  String get commandSortLinesAscending => 'Regels oplopend sorteren';
  @override
  String get commandSortLinesDescending => 'Regels aflopend sorteren';
  @override
  String get toolMindMapSubtitle =>
      'Vervangt de lijst bij de cursor door een mindmap';

  @override
  String get toolMindMapNeedsList => 'De cursor staat niet in een lijst';

  @override
  String get toolEisenhowerSubtitle =>
      'Een raster van dringende en belangrijke taken';

  @override
  String get eisenhowerUrgent => 'Dringend';

  @override
  String get eisenhowerNotUrgent => 'Niet dringend';

  @override
  String get eisenhowerImportant => 'Belangrijk';

  @override
  String get eisenhowerNotImportant => 'Niet belangrijk';

  @override
  String get toolNeedsEditor => 'De notitie is niet geopend in de editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Tekstherkenning';

  @override
  String get ocrIntro =>
      'Leest de tekst van gescande pdf’s en afbeeldingen in een '
      'notitie ernaast. Alles gebeurt op dit apparaat: de engine en '
      'elke taal worden één keer gedownload, wanneer ze voor het '
      'eerst nodig zijn.';

  @override
  String get ocrEngineTitle => 'Engine';

  @override
  String get ocrEngineSystem => 'Systeembibliotheek';

  @override
  String get ocrEngineBundled => 'Inbegrepen in de app';

  @override
  String get ocrEngineUnavailable => 'Geen engine voor dit apparaat';

  @override
  String get ocrEngineDeleteTitle => 'Engine verwijderen?';

  @override
  String get ocrQualityTitle => 'Kwaliteit';

  @override
  String get ocrQualityFast => 'Snel';

  @override
  String get ocrQualityBest => 'Beste';

  @override
  String get ocrQualityHint =>
      'Snel: 1–4 MB per taal, vlot op elk apparaat. Beste: 10–15 MB '
      'per taal, beter bij lastige scans, twee tot drie keer '
      'trager. Elke kwaliteit heeft eigen talen.';

  @override
  String get ocrLanguageTitle => 'Standaardtaal';

  @override
  String get ocrAlsoTitle => 'Tweede taal';

  @override
  String get ocrAlsoSubtitle => "Voor pagina's met twee talen door elkaar";

  @override
  String get ocrAlsoNone => 'Geen';

  @override
  String ocrOnDevice(String size) => 'Op dit apparaat · $size';

  @override
  String get ocrOtherLanguages => 'Andere talen';

  @override
  String ocrSearchLanguages(int count) => 'Zoeken in $count talen';

  @override
  String get ocrLanguageDefault => 'Standaard';

  @override
  String ocrLanguageDeleteTitle(String language) => '$language verwijderen?';

  @override
  String ocrDeleteBody(String size) =>
      'Dit maakt $size vrij. Het bestand wordt opnieuw gedownload '
      'als tekstherkenning het nodig heeft.';

  @override
  String get ocrRecognizeAction => 'Tekst herkennen';

  @override
  String get ocrPagesTitle => "Pagina's";

  @override
  String ocrPagesAll(int count) => 'Alle $count';

  @override
  String ocrPagesThis(int page) => 'Deze pagina ($page)';

  @override
  String get ocrPagesFrom => 'Van';

  @override
  String get ocrPagesTo => 'tot';

  @override
  String get ocrSavedAs => 'Opgeslagen als';

  @override
  String get ocrSavedAsHint =>
      'Een notitie naast het bestand, één sectie per pagina. Zoeken '
      'vindt haar zoals elke notitie.';

  @override
  String get ocrPdfHasText =>
      'Deze pdf bevat al tekst: herkennen is misschien niet nodig.';

  @override
  String ocrNeedsDownload(String size) => 'Eerst een download van $size';

  @override
  String get ocrNeedsDownloadHint => 'Eén keer: daarna werkt het offline.';

  @override
  String get ocrDownloadAndRecognize => 'Downloaden en herkennen';

  @override
  String ocrRecognizing(int page, int total) => 'Herkennen p. $page van $total';

  @override
  String get ocrPreparing => 'Downloaden wat tekstherkenning nodig heeft…';

  @override
  String ocrRecognized(int words) => 'Tekst herkend · $words woorden';

  @override
  String get ocrOpenText => 'Tekst openen';

  @override
  String get ocrFailed => 'Tekstherkenning mislukt';

  @override
  String get commandNeedOcrFile =>
      'Vraagt om een pdf of afbeelding op het scherm';

  @override
  String get ocrTextTitle => 'Tekst';

  @override
  String get ocrScanTitle => 'Scan';

  @override
  String get ocrOpenAsNote => 'Openen als notitie';

  @override
  String get ocrShowText => 'Tekst tonen';

  @override
  String get ocrHideText => 'Tekst verbergen';

  @override
  String get ocrCopyText => 'Kopiëren';
  @override
  String get ocrAreaTitle => 'Herkende tekst';
  @override
  String get ocrAreaAction => 'Tekst van een gebied';
  @override
  String get ocrAreaNothing => 'Geen tekst gevonden.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page: $lines regels zijn hun plaats op de scan kwijt. '
      'Aantekeningen daar horen bij de hele pagina.';

  @override
  String ocrRecognizeAgain(int page) => 'P. $page opnieuw herkennen';

  @override
  String get captureWebPage => 'Webpagina vastleggen';

  @override
  String get capturePageField => 'Pagina';

  @override
  String get captureFromClipboard => 'Overgenomen van het klembord.';

  @override
  String get captureInvalidUrl =>
      'Een webadres begint met http:// of https://.';

  @override
  String get captureRead => 'Lezen';

  @override
  String get captureDownloading => 'Downloaden…';

  @override
  String captureDownloaded(String size) => 'Gedownload · $size';

  @override
  String captureFewWords(int words) => 'Slechts $words woorden gevonden';

  @override
  String get captureRunningBrowser => 'De pagina draait in een browser…';

  @override
  String get captureBrowserPrivacy =>
      'De browser draait verborgen, met een eigen profiel dat daarna wordt '
      'verwijderd: uw browser en zijn aanmeldingen blijven onaangeroerd.';

  @override
  String get captureReadInBrowser =>
      'Gelezen nadat de pagina in een browser draaide';

  @override
  String get captureNoArticle =>
      'Geen artikel gevonden: de notitie houdt de titel, de beschrijving en '
      'de link.';

  @override
  String get captureTitleField => 'Titel';

  @override
  String get captureFolderField => 'Map';

  @override
  String get captureAddTag => 'Tag toevoegen';

  @override
  String get capturePreview => 'Voorbeeld';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words woorden · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'De $count afbeeldingen downloaden naar $folder/';

  @override
  String get captureRemoved => 'Verwijderd';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts en $styles stijlen';

  @override
  String get captureRemovedMenu => 'Het navigatiemenu';

  @override
  String get captureRemovedBanner => 'Een cookiebanner';

  @override
  String captureRemovedAround(int words) =>
      'De rest van de pagina · $words woorden';

  @override
  String get captureSaveNote => 'Notitie opslaan';

  @override
  String get captureSaving => 'Opslaan…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman kon deze pagina niet lezen: ze toont haar tekst pas na een '
      'aanmelding of een script dat niet kon worden uitgevoerd. [Open de '
      'link](<$url>) om haar te lezen.';

  @override
  String get captureFailScheme =>
      "Alleen http- en https-pagina's kunnen worden vastgelegd.";

  @override
  String get captureFailRedirects => 'De pagina stuurt te vaak door.';

  @override
  String get captureFailTimeout => 'De pagina antwoordde niet op tijd.';

  @override
  String get captureFailTooLarge => 'De pagina is groter dan 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Dit is geen webpagina: een bestand, een pdf of een afbeelding.';

  @override
  String captureFailStatus(String code) =>
      'De site antwoordde met een fout ($code).';

  @override
  String get captureFailNetwork =>
      'De pagina is niet bereikbaar: controleer de verbinding.';

  @override
  String get captureDropHint => 'Loslaten om deze pagina vast te leggen';

  @override
  String get captureDropDetail => 'Het vastlegvenster opent ermee.';

  @override
  String get captureSaveToNiman => 'Opslaan in Niman';

  @override
  String get captureBackgroundHint =>
      'U gaat terug naar de browser; een melding laat weten wanneer de '
      'notitie klaar is.';

  @override
  String get captureAppendToNote => 'Toevoegen aan notitie';

  @override
  String get captureAppend => 'Toevoegen';

  @override
  String captureReadingHost(String host) => '$host lezen…';

  @override
  String captureSavedTitle(String title) => 'Opgeslagen: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words woorden · $images afbeeldingen';

  @override
  String get captureSavedUnreadable => 'Opgeslagen zonder het artikel';

  @override
  String captureUnreadableBody(String host) =>
      '$host kon niet worden gelezen: titel, beschrijving en link behouden';

  @override
  String captureQuoteAdded(String note) => 'Citaat toegevoegd aan $note';

  @override
  String captureQuoteFrom(String title) => 'uit „$title”';

  @override
  String captureFailedTitle(String host) => '$host kon niet worden vastgelegd';

  @override
  String get captureShowFolder => 'Map tonen';

  @override
  String get captureOpen => 'Openen';

  @override
  String get captureQuote => 'Citaat';

  @override
  String captureNewNoteIn(String folder) => 'Nieuwe notitie in $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'De afbeeldingen downloaden naar $folder/';

  @override
  String get highlightAction => 'Markeren';

  @override
  String get highlightMark => 'Markering';
  @override
  String get gatherHighlightsAction => 'Markeringen verzamelen';
  @override
  String get gatherHighlightsEmpty =>
      'Nog niets gemarkeerd of van commentaar voorzien.';
  @override
  String get gatherHighlightsKeep => 'Bewaren in de aantekeningennotitie';
  @override
  String get gatherHighlightsKept => 'Bewaard in de aantekeningennotitie.';
  @override
  String get gatherHighlightsHeading => 'Markeringen';

  @override
  String get highlightRemove => 'Markering verwijderen';

  @override
  String get highlightFailed => 'De markering kon niet worden opgeslagen';

  @override
  String get highlightYellow => 'Geel';

  @override
  String get highlightGreen => 'Groen';

  @override
  String get highlightBlue => 'Blauw';

  @override
  String get highlightPink => 'Roze';

  @override
  String get selectionListen => 'Luisteren';

  @override
  String get highlightInYellow => 'Geel markeren';

  @override
  String get highlightInGreen => 'Groen markeren';

  @override
  String get highlightInBlue => 'Blauw markeren';

  @override
  String get highlightInPink => 'Roze markeren';

  @override
  String get otherApps => 'Andere apps';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Vertalers, assistenten, zoeken: 1 app'
      : 'Vertalers, assistenten, zoeken: $count apps';

  @override
  String get otherAppsPinned => 'Vastgezet';

  @override
  String get otherAppsAll => 'Alle';

  @override
  String get otherAppsPinHint =>
      'De punaise zet een app op het eerste blad, boven ‘Andere apps’.';

  @override
  String otherAppsFailed(String app) => '$app kon de tekst niet overnemen';

  @override
  String get otherAppsBack => 'Terug naar Meer';

  @override
  String get highlightCopy => 'Kopiëren';

  @override
  String get pasteAsMarkdown => 'Plakken als Markdown';

  @override
  String get pastedAsTable => 'Geplakt als tabel';

  @override
  String get pastedAsLink => 'Geplakt als link';

  @override
  String get pasteAsText => 'Plakken als tekst';

  @override
  String attachFailed(String name) => '$name kon niet worden bijgevoegd';

  @override
  String get pastedAsMarkdown => 'Geplakt als Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Geplakt als Markdown · met de link naar $host';

  @override
  String get settingsAreaNavigation => 'Navigatie';

  @override
  String get navigationIntro =>
      'Sleep een plaats waar je haar wilt; een verborgen plaats blijft in het '
      'opdrachtenpalet. Op een computer toont de kolom links alles behalve de '
      'verborgen plaatsen, in deze volgorde.';

  @override
  String get navigationScopeLibrary => 'Deze bibliotheek';

  @override
  String get navigationScopeDevice => 'Alleen op dit apparaat';

  @override
  String get tabMore => 'Meer';
  @override
  String get navigationPhoneBar => 'Telefoonbalk';
  @override
  String get navigationSectionBar => 'In de balk';
  @override
  String get navigationSectionMore => 'Onder Meer';
  @override
  String get navigationSectionHidden => 'Verborgen';
  @override
  String get navigationNothingHidden => 'Er is niets verborgen';
  @override
  String get navigationMoveToBar => 'Naar de balk verplaatsen';
  @override
  String get navigationMoveUnderMore => 'Onder Meer verplaatsen';
  @override
  String get navigationBarFull =>
      'In de balk passen vier plaatsen: haal er eerst een uit';
  @override
  String get navigationLastInBar => 'Eén plaats blijft altijd in de balk';
  @override
  String navigationNotInBar(String place) => '$place kan niet in de balk staan';
  @override
  String backToPlace(String place) => 'terug naar $place';
  @override
  String get morePlaces => 'Plaatsen';
  @override
  String get moreImportConvert => 'Importeren en converteren';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflict' : '$count conflicten';
  @override
  String get navigationAlwaysShown => 'Altijd zichtbaar';
  @override
  String get featuresTitle => 'Functies';
  @override
  String get featureOffInFeatures => 'Uitgeschakeld in Functies';
  @override
  String get featureOffInLibrary => 'Uitgeschakeld in deze bibliotheek';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature is uitgeschakeld in deze bibliotheek';
  @override
  String get featureNameSearch => 'Zoeken';
  @override
  String get featureNameQuickNote => 'Snelnotitie';
  @override
  String get featureNameTemplates => 'Sjablonen';
  @override
  String get featureNameCapture => 'Webpagina’s vastleggen';
  @override
  String get featureNameTodo => 'Taken en herinneringen';
  @override
  String get featureNameJournal => 'Dagboek';
  @override
  String get featureNameCalendar => 'Kalender';
  @override
  String get featureNameLists => 'Lijsten';
  @override
  String get featureNameShopping => 'Boodschappenlijsten';
  @override
  String get featureNameAudio => 'Spraaknotities';
  @override
  String get featureNameTranscription => 'Transcriptie';
  @override
  String get featureNameSlides => 'Presentaties';
  @override
  String get featureNameFlashcards => 'Flashcards en studeren';
  @override
  String get featureNameReaders => 'PDF-, EPUB- en striplezers';
  @override
  String get featureNameAnnotations => 'Aantekeningen';
  @override
  String get featureNameOcr => 'Tekstherkenning';
  @override
  String get featureNameHome => 'Start';
  @override
  String get featureNameWidgets => 'Startschermwidgets';
  @override
  String get featuresDescription =>
      'Wat deze bibliotheek gebruikt. Iets uitzetten verwijdert niets uit je '
      'bestanden.';
  @override
  String get featuresPresetLabel => 'Voorinstelling';
  @override
  String get featurePresetEverything => 'Alles';
  @override
  String get featurePresetWriting => 'Schrijven';
  @override
  String get featurePresetNotesOnly => 'Alleen notities';
  @override
  String get featurePresetTasks => 'Taken en dagboek';
  @override
  String get featurePresetCustom => 'Aangepast';
  @override
  String get featurePresetEverythingHint => 'de hele app';
  @override
  String get featurePresetWritingHint => 'notities, zoeken, sjablonen, lezers';
  @override
  String get featurePresetNotesOnlyHint => 'notities, zoeken, koppelingen';
  @override
  String get featurePresetTasksHint => 'taken, dagboek, agenda, Start';
  @override
  String get featuresSectionFinding => 'Zoeken en schrijven';
  @override
  String get featuresSectionPlanning => 'Plannen';
  @override
  String get featuresSectionKinds => 'Soorten notities';
  @override
  String get featuresSectionReading => 'Lezen';
  @override
  String get featuresSectionAround => 'Rond de app';
  @override
  String featureNeeds(String feature) => 'Vereist $feature';
  @override
  String get featureAboutSearch => 'Vindt woorden in al je notities';
  @override
  String get featureAboutQuickNote =>
      'Eén notitie die je altijd bij de hand hebt';
  @override
  String get featureAboutTemplates =>
      'Nieuwe notities die al ingevuld beginnen';
  @override
  String get featureAboutCapture =>
      'Bewaart webpagina’s en citaten als notities';
  @override
  String get featureAboutTodo =>
      'Dingen om te doen in todo.txt, met herinneringen';
  @override
  String get featureAboutJournal => 'Eén notitie per dag';
  @override
  String get featureAboutCalendar =>
      'Afspraken in calendar.txt, met herinneringen';
  @override
  String get featureAboutLists => 'Notities met punten om af te vinken';
  @override
  String get featureAboutShopping => 'Wat je moet kopen, en hoeveel';
  @override
  String get featureAboutAudio => 'Spraakopnamen in een notitie';
  @override
  String get featureAboutTranscription => 'Zet spraakopnamen om in tekst';
  @override
  String get featureAboutSlides => 'Notities getoond als presentatie';
  @override
  String get featureAboutFlashcards =>
      'Kaarten met vraag en antwoord, om uit het hoofd te leren';
  @override
  String get featureAboutKanban =>
      'Kaarten die van kolom naar kolom gaan naarmate het werk vordert';
  @override
  String get featureAboutReaders => 'Opent pdf’s, boeken en strips in Niman';
  @override
  String get featureAboutAnnotations =>
      'Markeringen en opmerkingen bij wat je leest';
  @override
  String get featureAboutCatalogs =>
      'Vindt en downloadt boeken uit onlinecatalogi';
  @override
  String get featureAboutOcr => 'Leest de tekst in afbeeldingen en scans';
  @override
  String get featureAboutHome => 'Een startpagina met de tegels die je kiest';
  @override
  String get featureAboutWidgets =>
      'Je taken en notities op het startscherm van de telefoon';
  @override
  String get featureOffSearch => 'Uit: geen zoekscherm of zoekopdrachten';
  @override
  String get featureOffQuickNote => 'Uit: gedeelde tekst gaat naar Importeren';
  @override
  String get featureOffTemplates =>
      'Uit: nieuwe notities en dagboekitems beginnen met hun standaardinhoud';
  @override
  String get featureOffCapture =>
      'Uit: geen paginavastlegging; koppelingen blijven gewone koppelingen';
  @override
  String get featureOffTodo =>
      'Uit: todo.txt blijft een gewoon bestand; geen herinneringen';
  @override
  String get featureOffJournal => 'Uit: items blijven gewone notities';
  @override
  String get featureOffCalendar =>
      'Uit: calendar.txt blijft een gewoon bestand; geen herinneringen voor '
      'afspraken';
  @override
  String get featureOffKind => 'Uit: ze openen als gewone notities';
  @override
  String get featureOffTranscription =>
      'Uit: geen transcriptieactie; audionotities kun je nog steeds opnemen '
      'en afspelen';
  @override
  String get featureOffReaders => 'Uit: ze openen in de app van het systeem';
  @override
  String get featureOffAnnotations =>
      'Uit: geen markeringen of tekens; bestaande notities blijven';
  @override
  String get featureOffOcr => 'Uit: geen scans; de al gelezen tekst blijft';
  @override
  String get featureOffHome => 'Uit: geen Start-scherm of tegels';
  @override
  String get featureOffWidgets => 'Uit: widgets laten zien dat dit uit staat';
  @override
  String get featuresIntroTitle => 'Kies wat deze bibliotheek gebruikt';
  @override
  String get featuresIntroBody =>
      'Niman laat je nu kiezen wat deze bibliotheek gebruikt. Alles staat '
      'aan; zet uit wat je niet nodig hebt. Je kunt dit later wijzigen in '
      'Instellingen → Functies.';
  @override
  String get featuresIntroDone => 'Klaar';
  @override
  String get featuresCreatedTitle => 'Waarvoor is deze bibliotheek?';
  @override
  String get featuresCreatedBody =>
      'Kies een begin. Het stelt alleen de schakelaars hieronder in; je kunt '
      'ze stuk voor stuk omzetten, nu of later in Instellingen → Functies.';
  @override
  String get featuresShowIntroTitle => 'Deze introductie opnieuw tonen';
  @override
  String get featuresShowIntroBody =>
      'De kaart die dit scherm uitlegt. Er verandert geen enkele schakelaar '
      'door.';
  @override
  String get featuresShowIntroAction => 'Tonen';
  @override
  String featuresRemindersCancelled(int count) => count == 1
      ? '1 herinnering geannuleerd'
      : '$count herinneringen geannuleerd';
  @override
  String get navigationStart => 'Opent op';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden is verborgen: de app opent op $start.';

  @override
  String get newSlidesTitle => 'Nieuwe presentatie';

  @override
  String get newSlidesDefault => 'Mijn presentatie';

  @override
  String get showSlidesTooltip => "Dia's tonen";

  @override
  String get slidesPresent => 'Presenteren';

  @override
  String get slidesPresenterView => 'Presentatorweergave';

  @override
  String get slidesMarkdownPreview => 'Markdown-voorbeeld';

  @override
  String get slidesExportPdf => "Dia's exporteren als pdf";

  @override
  String get slidesSpeakerNotes => 'Sprekersnotities';

  @override
  String get slidesOverview => 'Overzicht';

  @override
  String get slidesNotes => 'Notities';

  @override
  String get slidesExit => 'Afsluiten';

  @override
  String get slidesPrevious => 'Vorige';

  @override
  String get slidesNext => 'Volgende';

  @override
  String get slidesNow => 'Nu';

  @override
  String get slidesElapsed => 'Verstreken';

  @override
  String get slidesSlideOnly => 'Alleen dia';

  @override
  String get slidesPause => 'Pauzeren';

  @override
  String get slidesRestart => 'Opnieuw';

  @override
  String get slidesSwipeToExit => 'Veeg omlaag om af te sluiten';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Vereist een open presentatie';

  @override
  String get slidesTemplateSecond => 'Tweede dia';

  @override
  String get slidesTemplatePoint => 'Een punt';

  @override
  String get slidesTemplateNote => 'wat je hier zegt — alleen jij ziet het.';

  @override
  String get tabHome => 'Start';

  @override
  String get homeTileActions => 'Acties';

  @override
  String get homeTileJournalToday => 'Dagboek van vandaag';

  @override
  String get homeTileTasksDue => 'Taken met deadline';

  @override
  String get homeTileRecent => 'Recent gewijzigd';
  @override
  String get homeTileContinueReading => 'Verder lezen';

  @override
  String get homeTilePinned => 'Vastgezet';

  @override
  String get homeTileJournalCalendar => 'Dagboekkalender';

  @override
  String get homeTileTopTags => 'Meestgebruikte tags';

  @override
  String get homeTileRandomNote => 'Willekeurige notitie';

  @override
  String get homeTileSearch => 'Opgeslagen zoekopdracht';

  @override
  String get homeJournalEmpty => 'Vandaag nog niets geschreven.';

  @override
  String get homeJournalWrite => 'Schrijf het item van vandaag';

  @override
  String get homeTasksEmpty => 'Geen openstaande taken.';
  @override
  String get homeTileEventsToday => 'Gebeurtenissen vandaag';
  @override
  String get homeEventsEmpty => 'Geen gebeurtenissen vandaag';

  @override
  String get homeNotesEmpty => 'Nog geen notities.';
  @override
  String get homeReadingEmpty => 'Nog geen boek, strip of PDF begonnen.';

  @override
  String get homePinnedEmpty => 'Zet een notitie vast en die verschijnt hier.';

  @override
  String get homeTagsEmpty => 'Nog geen tags.';

  @override
  String get homeSearchEmpty => 'Geen resultaten.';

  @override
  String get homeSearchNoQuery => 'Nog geen zoekopdracht.';

  @override
  String get homeRandomAnother => 'Nog een';

  @override
  String get homeEdit => 'Start bewerken';

  @override
  String get homeEditDone => 'Klaar';

  @override
  String get homeReset => 'Herstellen';

  @override
  String get homeResetTitle => 'Start herstellen?';

  @override
  String get homeResetBody => 'Alle tegels gaan terug naar de standaard start.';

  @override
  String get homeUseLibraryTitle => 'De start van de bibliotheek gebruiken?';

  @override
  String get homeUseLibraryBody =>
      'De eigen start van dit apparaat wordt weggegooid en die van de '
      'bibliotheek verschijnt weer.';

  @override
  String get homeUseLibraryConfirm => 'Weggooien';

  @override
  String get homeAddTiles => 'Tegels toevoegen';

  @override
  String get homeHiddenTiles => 'Verborgen';

  @override
  String get homeTileOnHome => 'Op de start';

  @override
  String get homeTileHide => 'Verbergen';

  @override
  String get homeTileShow => 'Tonen';

  @override
  String get homeTileMove => 'Verplaatsen en formaat';

  @override
  String get homeMoveLeft => 'Naar links';

  @override
  String get homeMoveRight => 'Naar rechts';

  @override
  String get homeMoveUp => 'Omhoog';

  @override
  String get homeMoveDown => 'Omlaag';

  @override
  String get homeWider => 'Breder';

  @override
  String get homeNarrower => 'Smaller';

  @override
  String get homeTaller => 'Hoger';

  @override
  String get homeShorter => 'Lager';

  @override
  String get homeTileSettings => 'Tegelinstellingen';

  @override
  String get homeSearchName => 'Naam';

  @override
  String get homeSearchQuery => 'Zoekopdracht';

  @override
  String get homeSearchQueryHint => 'Woorden, of sleutel = waarde';

  @override
  String get homeGridHint =>
      'Sleep een tegel om hem te verplaatsen, en zijn hoek om het formaat te '
      'wijzigen.';

  @override
  String get homeColumnHint =>
      'Houd een tegel ingedrukt en sleep om hem te verplaatsen. Sleep zijn '
      'hoek om het formaat te wijzigen.';

  @override
  String get homeActionAdd => 'Actie toevoegen';

  @override
  String get homeActionAsk => 'Vragen';

  @override
  String get homeActionAskHint => 'Gevraagd bij het indrukken';

  @override
  String get homeActionCaptureFolder => 'De map voor opnames';

  @override
  String get homeActionDefaultFolder => 'Waar nieuwe notities komen';

  @override
  String get homeActionContext => 'Context';

  @override
  String get homeActionEdit => 'Actie bewerken';

  @override
  String get homeActionFieldAdd => 'Veld toevoegen';

  @override
  String get homeActionFieldKey => 'Frontmatter-sleutel';

  @override
  String get homeActionFields => 'Velden';

  @override
  String get homeActionFixed => 'Vast';

  @override
  String get homeActionFixedHint => 'Tekst, of {{date}}';

  @override
  String get homeActionFolder => 'Map';

  @override
  String get homeActionIcon => 'Pictogram';

  @override
  String get homeActionKind => 'Doet';

  @override
  String get homeActionKindOpenNote => 'Een notitie openen';

  @override
  String get homeActionLabel => 'Label';

  @override
  String get homeActionNoNote => 'Geen notitie gekozen';

  @override
  String get homeActionNote => 'Notitie';

  @override
  String get homeActionNoTemplate => 'Geen: een lege notitie';

  @override
  String get homeActionNoteName => 'Naam';

  @override
  String get homeActionOpenAfter => 'Openen na het maken';

  @override
  String get homeActionProject => 'Project';

  @override
  String get homeActionTemplate => 'Sjabloon';

  @override
  String homeActionMissing(String path) =>
      '$path staat niet meer in de bibliotheek';

  @override
  String get flashcardsName => 'Flashcards';
  @override
  String get newFlashcardsTitle => 'Nieuwe flashcards';
  @override
  String get newFlashcardsDefault => 'Mijn flashcards';
  @override
  String get showFlashcardsTooltip => 'Flashcards tonen';
  @override
  String get flashcardsNoCategory => 'Zonder categorie';
  @override
  String flashcardsDueCount(int count) => '$count te herhalen';
  @override
  String flashcardsNewCount(int count) => '$count nieuw';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kaart' : '$count kaarten';
  @override
  String flashcardsStudyCount(int count) => '$count studeren';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? '1 kaart studeren' : '$count kaarten studeren';
  @override
  String get flashcardsStudyDeck => 'Deze stapel studeren';
  @override
  String get flashcardsAddCard => 'Kaart toevoegen';
  @override
  String get flashcardsQuestion => 'Vraag';
  @override
  String get flashcardsAnswer => 'Antwoord';
  @override
  String get flashcardsNextColumn => 'Volgende';
  @override
  String get flashcardsDue => 'Te herhalen';
  @override
  String get flashcardsNew => 'Nieuw';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'over 1 dag' : 'over $count dagen';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'over 1 maand' : 'over $count maanden';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'over 1 jaar' : 'over $count jaar';
  @override
  String get flashcardsRepeated => 'Herhaald';
  @override
  String get flashcardsRepeatedTip =>
      'Deze vraag komt meer dan eens voor in de stapel';
  @override
  String get flashcardsEmpty => 'Nog geen kaarten';
  @override
  String get flashcardsEditCard => 'Kaart bewerken';
  @override
  String get highlightCardsAction => 'Kaart maken';
  @override
  String get highlightCardsCommand =>
      'Kaarten maken van de markeringen van dit boek…';
  @override
  String get highlightCardsTitle => 'Kaarten van markeringen';
  @override
  String get highlightCardsCategory => 'Categorie van de stapel';
  @override
  String get highlightCardsExisting => 'Een bestaande stapel…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Gemaakte kaarten: $made · al aanwezig: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Die notitie is geen kaartenstapel';
  @override
  String get highlightCardsNone => 'Geen markering om kaarten van te maken';
  @override
  String get flashcardsSuspend => 'Kaart opschorten';
  @override
  String get flashcardsResume => 'Kaart hervatten';
  @override
  String get flashcardsBury => 'Uitstellen tot morgen';
  @override
  String get flashcardsSuspended => 'Opgeschort';
  @override
  String get flashcardsBuried => 'Uitgesteld';
  @override
  String get flashcardsLeech => 'Moeilijk';
  @override
  String get flashcardsSentence => 'Zin';
  @override
  String get flashcardsEditNote =>
      'De voortgang blijft behouden zolang de vraag gelijk blijft. '
      'Niman herschrijft deze kaart in de notitie.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 tabelrij' : '$count tabelrijen';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-regel' : '$count ::-regels';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 invulzin' : '$count invulzinnen';
  @override
  String get flashcardsEditMarkdown => 'Bewerken als Markdown';
  @override
  String get flashcardsColumnsTitle => 'Vraag- en antwoordkolommen';
  @override
  String get flashcardsQuestionColumn => 'Vraagkolom';
  @override
  String get flashcardsAnswerColumn => 'Antwoordkolom';
  @override
  String get flashcardsColumnsNone =>
      'Geen tabel in deze notitie heeft meer dan twee kolommen.';
  @override
  String get flashcardsResetAction => 'De herhaling van deze stapel resetten';
  @override
  String get flashcardsResetTitle => 'De herhaling resetten?';
  @override
  String get flashcardsResetBody =>
      'Elke kaart van deze stapel wordt weer nieuw. De notitie blijft '
      'ongewijzigd.';
  @override
  String get flashcardsResetConfirm => 'Resetten';
  @override
  String get commandNeedFlashcardNote =>
      'Vereist een geopende flashcardnotitie';

  @override
  String get flashcardsCardsLabel => 'Kaarten';
  @override
  String get flashcardsShowAnswer => 'Antwoord tonen';
  @override
  String get flashcardsGradeAgain => 'Opnieuw';
  @override
  String get flashcardsGradeHard => 'Moeilijk';
  @override
  String get flashcardsGradeGood => 'Goed';
  @override
  String get flashcardsGradeEasy => 'Makkelijk';
  @override
  String get flashcardsToday => 'vandaag';
  @override
  String get flashcardsTomorrow => 'morgen';
  @override
  String flashcardsReviewTitle(String deck) => 'Studeren · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count opnieuw';
  @override
  String get flashcardsDoneToday => 'Klaar voor vandaag';
  @override
  String flashcardsReviewedCount(int count) => '$count herhaald';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Volgende: $when';
  @override
  String get flashcardsNothingScheduled => 'Geen kaarten gepland';
  @override
  String get flashcardsNextDeck => 'Volgende stapel';
  @override
  String get flashcardsBackToDeck => 'Terug naar de stapel';
  @override
  String get flashcardsEndReview => 'Herhaling beëindigen';
  @override
  String get tabStudy => 'Studeren';
  @override
  String get studyEmpty => 'Nog geen stapels';
  @override
  String get studyEmptyHint =>
      'Een notitie met type: flashcard is een stapel kaarten.';
  @override
  String get studyStatsTitle => 'Statistieken';
  @override
  String get studyStatsForecast => 'Te herhalen in de komende 14 dagen';
  @override
  String get studyStatsReviewed =>
      'Kaarten voor het laatst herhaald in de afgelopen 14 dagen';
  @override
  String studyStatsRetention(int percent) => 'Onthouden: $percent%';
  @override
  String studyStatsStreak(int days) => 'Reeks in dagen: $days';
  @override
  String get studyStatsToday => 'Vandaag';
  @override
  String get statisticsWeek => 'Week';
  @override
  String get statisticsMonth => 'Maand';
  @override
  String get statisticsYear => 'Jaar';
  @override
  String get statisticsTasks => 'Taken gedaan';
  @override
  String get statisticsJournal => 'Dagboekdagen';
  @override
  String get statisticsBooks => 'Boeken uitgelezen';
  @override
  String get statisticsReading => 'Leestijd';
  @override
  String get statisticsStudy => 'Studietijd';
  @override
  String get statisticsCards => 'Kaarten herhaald';
  @override
  String get statisticsWords => 'Woorden geschreven';
  @override
  String get statisticsNotes => 'Notities gemaakt';
  @override
  String statisticsSince(String date) => 'sinds $date';
  @override
  String statisticsHours(int hours) => '$hours u';
  @override
  String get statisticsFromFiles =>
      'Taken, dagboekdagen en uitgelezen boeken worden geteld uit je '
      'bestanden, zo ver als die teruggaan.';
  @override
  String get statisticsFromRecord =>
      'De andere getallen worden geteld vanaf de dag dat het bijhouden '
      'is aangezet.';
  @override
  String get statisticsNothing => 'Niets op deze dag';
  @override
  String statisticsActiveDays(int days) => 'Actieve dagen: $days';
  @override
  String get statisticsLess => 'Minder';
  @override
  String get statisticsMore => 'Meer';
  @override
  String get statisticsRecorded => 'Wat wordt bijgehouden';
  @override
  String get statisticsAskTitle =>
      'Je activiteit in deze bibliotheek bijhouden?';
  @override
  String get statisticsAskBody =>
      'Niman telt taken, dagboekdagen en uitgelezen boeken al uit je '
      'bestanden. Dit kan pas vanaf nu worden geteld:';
  @override
  String get statisticsReadingHint =>
      'Minuten per dag, in boeken, pdf’s en strips';
  @override
  String get statisticsStudyHint => 'Minuten en kaarten per dag';
  @override
  String get statisticsWordsHint =>
      'Geschreven woorden en gemaakte notities per dag, over alle '
      'notities';
  @override
  String get statisticsAskPrivacy =>
      'Alleen dagtotalen worden bewaard, in de map van de bibliotheek: '
      'geen titels, geen tekst. Ze synchroniseren met de bibliotheek. '
      'In een gedeelde bibliotheek zijn ze van iedereen samen, zonder '
      'namen.';
  @override
  String get statisticsRecord => 'Bijhouden';
  @override
  String get statisticsPrevious => 'Vorige periode';
  @override
  String get statisticsNext => 'Volgende periode';
  @override
  String get homeTileActivity => 'Activiteit';
  @override
  String get statisticsThisWeek => 'Deze week';
  @override
  String get studyStatsRecorded => 'Kaarten herhaald in de afgelopen 14 dagen';
  @override
  String get statisticsGoals => 'Doelen';
  @override
  String get statisticsGoalsHint =>
      'Te zien op de pagina Statistieken en op de tegel Activiteit. Geen '
      'meldingen';
  @override
  String get statisticsGoalBooks => 'Boeken per jaar';
  @override
  String get statisticsGoalMinutes => 'Leesminuten per dag';
  @override
  String statisticsBooksIn(String year) => 'Boeken in $year';
  @override
  String get statisticsReadToday => 'Vandaag gelezen';
  @override
  String statisticsOf(String done, String goal) => '$done van $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Hiervoor moet de leestijd worden bijgehouden';
  @override
  String get featureAboutStatistics =>
      'Gedane taken, dagboekdagen, uitgelezen boeken, en de tijd en '
      'woorden die je laat tellen';
  @override
  String get featureOffStatistics =>
      'Uit: geen pagina en er wordt niets bijgehouden. Wat is '
      'bijgehouden blijft';
  @override
  String get settingsWordsStatistics =>
      'activiteit, bijhouden, leestijd, woorden, privacy';
  @override
  String get settingsNewCardsPerDay => 'Nieuwe kaarten per dag';
  @override
  String get settingsNewCardsPerDayHint =>
      'Per stapel. 0 toont geen nieuwe kaarten.';
  @override
  String get settingsSuspendLeeches => 'Moeilijke kaarten opschorten';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Een kaart die je $lapses keer bent vergeten, komt niet meer langs.';
  @override
  String get settingsStudyStartOver => 'Opnieuw beginnen';
  @override
  String get settingsResetAllReviews => 'Alle herhalingen resetten';
  @override
  String get resetAllReviewsTitle => 'Alle herhalingen resetten?';
  @override
  String get resetAllReviewsBody =>
      'Elke kaart van elke stapel wordt weer nieuw. Er wordt geen notitie '
      'gewijzigd.';
  @override
  String get makeFlashcardsTitle => 'Flashcards maken';
  @override
  String get makeFlashcardsDeck => 'Stapel';
  @override
  String get makeFlashcardsDeckHint =>
      'Categorieën gescheiden door /. Leeg: Zonder categorie.';
  @override
  String get makeFlashcardsWrites => 'Wordt in de frontmatter geschreven';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? '1 kaart maken' : '$count kaarten maken';
  @override
  String get makeFlashcardsNone =>
      'Deze notitie heeft geen tabel, ::-regel of markering om kaarten van te '
      'maken.';
  @override
  String get commandNeedPlainNote => 'Vereist een geopende notitie zonder type';
  @override
  String get commandNeedEditorOpen =>
      'Vereist een notitie die in de editor is geopend';
  @override
  String get studyNothingToday => 'Vandaag niets te studeren';
  @override
  String get featureNameKanban => 'Kanbanborden';
  @override
  String get newKanbanHere => 'Nieuw kanbanbord hier';
  @override
  String get newKanbanTitle => 'Nieuw kanbanbord';
  @override
  String get newKanbanDefault => 'Mijn bord';
  @override
  String get featureNameWhiteboards => 'Whiteboards';
  @override
  String get featureAboutWhiteboards =>
      'Een vrij oppervlak van kaarten en pijlen';
  @override
  String get featureNameProjects => 'Projecten';
  @override
  String get featureAboutProjects =>
      'Romans en ander werk, met eigen soorten notities';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Manuscript';
  @override
  String get novelScenes => 'Scènes';
  @override
  String get novelCharacters => 'Personages';
  @override
  String get novelWorld => 'Wereld';
  @override
  String get novelScene => 'Scène';
  @override
  String get novelCharacter => 'Personage';
  @override
  String get novelPlace => 'Plaats';
  @override
  String get novelEvent => 'Gebeurtenis';
  @override
  String get newProjectTitle => 'Nieuw project';
  @override
  String get projectMakeFolder => 'Van deze map een project maken';
  @override
  String get projectFolderTaken => 'Er is hier al iets met die naam';
  @override
  String get projectTypeEmpty => 'Leeg';
  @override
  String get projectTypeEmptyAbout => 'Een projectnotitie en verder niets';
  @override
  String get projectTypeNovelAbout =>
      'Scènes, personages, plaatsen, gebeurtenissen en een manuscript';
  @override
  String get courseType => 'Cursus';
  @override
  String get projectTypeCourseAbout =>
      'Lessen, opdrachten, onderwerpen en materiaal';
  @override
  String get researchType => 'Onderzoek';
  @override
  String get projectTypeResearchAbout =>
      'Vragen, bronnen, experimenten en concepten';
  @override
  String get thesisType => 'Scriptie';
  @override
  String get projectTypeThesisAbout =>
      'Vragen, bronnen, experimenten en een manuscript';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Beslissingen, versies, werk en problemen';
  @override
  String get softwareBody => 'Wat het programma doet, en voor wie.';
  @override
  String get softwareDecision => 'Beslissing';
  @override
  String get softwareDecisions => 'Beslissingen';
  @override
  String get softwareVersions => 'Versies';
  @override
  String get softwareWork => 'Taak';
  @override
  String get softwareWorks => 'Werk';
  @override
  String get softwareProblem => 'Probleem';
  @override
  String get softwareProblems => 'Problemen';
  @override
  String get softwareTaken => 'Genomen op';
  @override
  String get softwareWhy => 'Waarom';
  @override
  String get softwareProposed => 'Voorgesteld';
  @override
  String get softwareInForce => 'Van kracht';
  @override
  String get softwareSuperseded => 'Achterhaald';
  @override
  String get softwareReplaces => 'Vervangt';
  @override
  String get softwareReleaseDay => 'Uitgavedatum';
  @override
  String get softwarePlanned => 'Gepland';
  @override
  String get softwareReleased => 'Uitgebracht';
  @override
  String get softwareSeverity => 'Ernst';
  @override
  String get softwareSevere => 'Ernstig';
  @override
  String get softwareMedium => 'Middel';
  @override
  String get softwareMinor => 'Licht';
  @override
  String get softwareOpen => 'Open';
  @override
  String get softwareSolved => 'Opgelost';
  @override
  String get softwareRejected => 'Afgewezen alternatieven';
  @override
  String get softwareNews => 'Wat is er nieuw';
  @override
  String get softwareRepeat => 'Hoe het te herhalen';
  @override
  String get softwareCause => 'Oorzaak';
  @override
  String get softwareOpenProblems => 'Open problemen';
  @override
  String get softwareDecided => 'Geldende beslissingen';
  @override
  String get softwareUnexplained => 'Beslissingen zonder waarom';
  @override
  String get researchBody => 'Wat je wilt uitzoeken, en waarom.';
  @override
  String get researchQuestions => 'Vragen';
  @override
  String get researchSource => 'Bron';
  @override
  String get researchSources => 'Bronnen';
  @override
  String get researchExperiment => 'Experiment';
  @override
  String get researchExperiments => 'Experimenten';
  @override
  String get researchDraft => 'Concept';
  @override
  String get researchDrafts => 'Concepten';
  @override
  String get researchOpen => 'Open';
  @override
  String get researchPartly => 'Deels';
  @override
  String get researchSettled => 'Opgelost';
  @override
  String get researchAnswer => 'Antwoord tot nu toe';
  @override
  String get researchAgainst => 'Spreekt tegen';
  @override
  String get researchToRead => 'Te lezen';
  @override
  String get researchRead => 'Gelezen';
  @override
  String get researchStart => 'Begin';
  @override
  String get researchEnd => 'Einde';
  @override
  String get researchToPrepare => 'Voor te bereiden';
  @override
  String get researchConcluded => 'Afgerond';
  @override
  String get researchResult => 'Resultaat';
  @override
  String get researchCited => 'Geciteerde bronnen';
  @override
  String get researchToWrite => 'Te schrijven';
  @override
  String get researchWriting => 'In de maak';
  @override
  String get researchRevising => 'In revisie';
  @override
  String get researchFinished => 'Klaar';
  @override
  String get researchMethod => 'Methode';
  @override
  String get researchObservations => 'Waarnemingen';
  @override
  String get researchUnderWay => 'Lopende experimenten';
  @override
  String get researchOpposing => 'Tegensprekende bronnen';
  @override
  String get researchUnasked => 'Experimenten zonder vraag';
  @override
  String get courseBody => 'Waar de cursus over gaat.';
  @override
  String get courseProgress => 'Voortgang';
  @override
  String get courseNext => 'Volgende opdrachten';
  @override
  String get courseReview => 'Te herhalen';
  @override
  String get courseLesson => 'Les';
  @override
  String get courseLessons => 'Lessen';
  @override
  String get courseAssignment => 'Opdracht';
  @override
  String get courseAssignments => 'Opdrachten';
  @override
  String get courseTopic => 'Onderwerp';
  @override
  String get courseTopics => 'Onderwerpen';
  @override
  String get courseMaterial => 'Materiaal';
  @override
  String get courseMaterials => 'Materialen';
  @override
  String get courseDue => 'Inleveren op';
  @override
  String get courseToAttend => 'Te volgen';
  @override
  String get courseAttended => 'Gevolgd';
  @override
  String get courseReviewed => 'Herhaald';
  @override
  String get courseDoing => 'Bezig';
  @override
  String get courseHandedIn => 'Ingeleverd';
  @override
  String get courseGrade => 'Cijfer';
  @override
  String get courseUnderstood => 'Begrepen';
  @override
  String get courseNo => 'Nee';
  @override
  String get coursePartly => 'Deels';
  @override
  String get courseYes => 'Ja';
  @override
  String get courseNeeds => 'Eerst nodig';
  @override
  String get projectTypeOwnAbout => 'Uit je eigen sjablonen';
  @override
  String get projectWillCreate => 'Dit wordt gemaakt';
  @override
  String projectWordsOf(int words, int goal) => '$words van $goal woorden';
  @override
  String get projectsEmpty => 'Nog geen projecten';
  @override
  String get projectsEmptyHint =>
      'Een project houdt de notities van één werk bij elkaar: een roman met '
      'zijn scènes, personages en plaatsen';
  @override
  String get projectsFolderTitle => 'Map voor projecten';
  @override
  String get projectsFolderSubtitle => 'Nieuwe projecten';
  @override
  String sheetNoTemplate(String kind) =>
      'Het projecttype heeft geen sjabloon voor “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'De velden van dit soort notitie kunnen niet uit het sjabloon worden '
      'gelezen';
  @override
  String get sheetOpenTemplate => 'Sjabloon openen';
  @override
  String get manuscriptColumns => 'Kolommen';
  @override
  String get manuscriptList => 'Lijst';
  @override
  String get manuscriptOrder => 'Sorteren op';
  @override
  String get manuscriptGroup => 'Groeperen op';
  @override
  String get manuscriptNoGroup => 'Geen groepen';
  @override
  String get manuscriptChapter => 'Hoofdstuk';
  @override
  String get manuscriptWords => 'Woorden';
  @override
  String get manuscriptAddChapter => 'Hoofdstuk toevoegen';
  @override
  String get manuscriptChapterHint => 'Titel van het hoofdstuk';
  @override
  String get manuscriptDeleteChapter => 'Hoofdstuk verwijderen';
  @override
  String get manuscriptTakeOut => 'Uit het boek halen';
  @override
  String get manuscriptNotPlaced => 'Niet geplaatst';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notities van het project die in geen hoofdstuk staan';
  @override
  String get showManuscriptTooltip => 'Manuscript tonen';
  @override
  String get whiteboardFromProject => 'Uit het project';
  @override
  String get whiteboardOnlyAbsent => 'Alleen wat hier niet staat';
  @override
  String get whiteboardTurnInto => 'Omzetten in';
  @override
  String get whiteboardPlainNote => 'Gewone notitie';
  @override
  String get whiteboardLayOutScenes => 'Per hoofdstuk indelen';
  @override
  String get overviewLast => 'Hier verdergaan';
  @override
  String get overviewChecks => 'Nog uit te zoeken';
  @override
  String get overviewCustomise => 'Aanpassen';
  @override
  String get overviewAddPanel => 'Paneel toevoegen';
  @override
  String get overviewFromNotes => 'Uit de notities van het project';
  @override
  String get overviewFromScratch => 'Vanaf nul';
  @override
  String get overviewOwnView => 'Een eigen weergave';
  @override
  String get overviewOwnText => 'Een tekst';
  @override
  String get overviewPresent => 'Staat er al';
  @override
  String get overviewStandard => 'Terug naar het standaardoverzicht';
  @override
  String get overviewHalf => 'Halve breedte';
  @override
  String get overviewFull => 'Volle breedte';
  @override
  String get viewEdit => 'Weergave bewerken';
  @override
  String get viewInsert => 'Weergave van de notities';
  @override
  String get viewHow => 'Hoe ze te tonen';
  @override
  String get viewParts => 'Kant-en-klare delen';
  @override
  String get viewCounts => 'Aantallen';
  @override
  String get viewHintTable => 'Een rij per notitie, een kolom per eigenschap';
  @override
  String get viewHintCards =>
      'Een kaart per notitie, met haar afbeelding als die er is';
  @override
  String get viewHintColumns =>
      'Een bord: een kaart naar een andere kolom slepen wijzigt haar notitie';
  @override
  String get viewHintCounts => 'Hoeveel notities elke waarde hebben';
  @override
  String get viewHintProgress => 'De geschreven woorden tegenover het doel';
  @override
  String get viewHintProjects => 'De projecten die er deel van zijn';
  @override
  String get viewHintChapters => 'De hoofdstukken, met hun woorden';
  @override
  String get viewHintTimeline =>
      'Wat er gebeurt, in de volgorde waarin het gebeurt';
  @override
  String get viewHintChecks => 'Wat nog geregeld moet worden';
  @override
  String get viewWhich => 'Welke notities';
  @override
  String get viewWhichHint =>
      'Eén soort of meer; zonder keuze notities van elke soort';
  @override
  String get viewAddCondition => 'Voorwaarde toevoegen';
  @override
  String get viewIs => 'is';
  @override
  String get viewIsNot => 'is niet';
  @override
  String get viewHas => 'is er';
  @override
  String get viewLacks => 'ontbreekt';
  @override
  String get viewRest => 'Andere woorden om te zoeken';
  @override
  String get viewRestHint =>
      'Zoals in het zoekvak: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Waar te zoeken';
  @override
  String get viewHere => 'Dit project';
  @override
  String get viewEverywhere => 'De hele bibliotheek';
  @override
  String get viewSees => 'Wat van elke notitie te tonen';
  @override
  String get viewSeesHint => 'In deze volgorde; sleep om te verplaatsen';
  @override
  String get viewOrder => 'Groeperen en sorteren';
  @override
  String get viewNoGroup => 'Geen groepen';
  @override
  String get viewNoSort => 'Zoals de zoekopdracht ze vindt';
  @override
  String get viewMost => 'Hoogstens';
  @override
  String get viewGroupHint => 'Eén kop, kolom of aantal per waarde';
  @override
  String get viewShowText => 'Tekst in de notitie tonen';
  @override
  String get viewFix => 'Herstellen met de editor';
  @override
  String get formatPanelNoView =>
      'Buiten een bibliotheek zijn er geen notities om te tonen';
  @override
  String get viewNoProject => 'Deze notitie zit in geen project.';
  @override
  String get projectTypesTitle => 'Projecttypen';
  @override
  String get projectTypesAbout =>
      'Al geschreven notities worden niet herschreven: een eigenschap die je '
      'hier weghaalt, blijft erin staan.';
  @override
  String get projectOverview => 'Overzicht';
  @override
  String get typeOverviewAbout =>
      'Elk nieuw project van dit type begint met deze panelen. Bestaande '
      'projecten blijven zoals ze zijn.';
  @override
  String get typeOverviewNotesOf => 'Met de notities van';
  @override
  String get kindNewAbout =>
      'Een soort notitie heeft eigen eigenschappen, zoals een scène een status '
      'heeft. Die voeg je daarna toe.';
  @override
  String get kindOne => 'Eén heet';
  @override
  String get kindOneHint => 'De naam van de knop die er een maakt.';
  @override
  String get kindMany => 'Meerdere heten';
  @override
  String get kindManyHint => 'De naam van hun map en hun paneel.';
  @override
  String get kindInOverview => 'In het overzicht tonen';
  @override
  String get kindInOverviewHint =>
      'Een paneel in nieuwe projecten van dit type.';
  @override
  String get kindInProjects => 'Ook in de projecten die je al hebt';
  @override
  String get kindInProjectsHint =>
      'Het paneel komt achteraan in hun overzicht.';
  @override
  String get fieldNameHint => 'Wat je op het blad van de notitie leest.';
  @override
  String get fieldTextHint => 'Een paar woorden, zoals je ze schrijft.';
  @override
  String get fieldNumberHint => 'Een getal, om te vergelijken en te sorteren.';
  @override
  String get fieldDateHint => 'Een dag van de kalender.';
  @override
  String get fieldStoryDateHint =>
      'Een dag van het verhaal, in zijn eigen kalender.';
  @override
  String get fieldBooleanHint => 'Ja of nee, met een vakje om aan te vinken.';
  @override
  String get fieldPictureHint =>
      'Een afbeelding uit de bibliotheek, getoond op het blad.';
  @override
  String get fieldFileHint =>
      'Een bestand uit de bibliotheek, te openen vanaf het blad.';
  @override
  String get fieldChoiceHint =>
      'Voor een status, een rol, een prioriteit: waarden die altijd gelijk '
      'zijn, om te tellen en in kolommen te zetten.';
  @override
  String get fieldLinkHint => 'Een andere notitie, één tik verder.';
  @override
  String get fieldLinksHint => 'Meerdere notities, elk één tik verder.';
  @override
  String get fieldChoicesHint => 'Kolommen en tellingen volgen deze volgorde.';
  @override
  String get fieldChoiceAdd => 'Een waarde toevoegen';
  @override
  String get fieldListHint => 'Naast de titel, in de lijst met notities.';
  @override
  String get fieldTimelineHint =>
      'Op de kaart van zijn dag: er is een datum nodig.';
  @override
  String get fieldWhiteboardHint =>
      'Onder de titel, als de notitie op een whiteboard staat.';
  @override
  String get fieldSheetHint =>
      'Op het blad van de notitie is het altijd te zien.';
  @override
  String get fieldExample => 'Zo ziet het eruit in de notitie';
  @override
  String get fieldWritten => 'Zo staat het in de notitie';
  @override
  String get typeIntro => 'Wat is een projecttype?';
  @override
  String get typeIntroOverview => 'De panelen waarmee een nieuw project opent.';
  @override
  String get typeIntroKinds => 'Soorten notities';
  @override
  String get typeIntroKindsHint =>
      'Scènes, personages, plaatsen: wat je nodig hebt.';
  @override
  String get typeIntroFieldsHint =>
      'Wat je van elk noteert, en waar het te zien is.';
  @override
  String get guideOpen => 'De handleiding openen';
  @override
  String get projectKindAdd => 'Notitiesoort toevoegen';
  @override
  String get projectTypeNews => 'Nieuw in het type van de app';
  @override
  String get projectTypeNewsAbout =>
      'Dit type is een kopie. Wat is aangevinkt wordt toegevoegd, en verder '
      'verandert er niets.';
  @override
  String get fieldStoryDate => 'datum in het verhaal';
  @override
  String get fieldPicture => 'afbeelding';
  @override
  String get fieldFile => 'bestand';
  @override
  String get fileFromDevice => 'Van dit apparaat…';
  @override
  String get fieldChoice => 'keuze';
  @override
  String get fieldLink => 'link naar een notitie';
  @override
  String get fieldLinks => 'links naar notities';
  @override
  String get fieldChoices => 'Waarden, één per regel';
  @override
  String get fieldLinkAny => 'Elke notitie';
  @override
  String get fieldShownIn => 'Ook getoond in';
  @override
  String get fieldRenameNotes => 'Ook in de notities hernoemen?';
  @override
  String get projectPartOf => 'Deel van';
  @override
  String get overviewMisplaced =>
      'Deel van zichzelf, of van een project dat er niet is';
  @override
  String get overviewLoose => 'Notities in geen hoofdstuk';
  @override
  String get overviewAlone => 'Personages in geen scène';
  @override
  String get manuscriptSceneTitles => 'Notitietitels';
  @override
  String get manuscriptGone => 'Notities die er niet meer zijn';
  @override
  String get storyRealCalendar => 'Echte kalender';
  @override
  String get storyNewCalendar => 'Nieuwe kalender';
  @override
  String get storyMainCalendar => 'Hoofdkalender';
  @override
  String get storyMakeMain => 'Maak er de hoofdkalender van';
  @override
  String get storyOtherCalendar =>
      'Een manier om een datum te lezen en in te voeren: de notities houden '
      'die van de hoofdkalender.';
  @override
  String get storyMonths => 'Maanden';
  @override
  String get storyAddMonth => 'Maand toevoegen';
  @override
  String get storyMonthBroken => 'Aantal dagen ontbreekt';
  @override
  String get storyDays => 'Dagen';
  @override
  String get storyLeapDays => 'Schrikkeldagen';
  @override
  String get storyLeapEvery => 'Om de hoeveel jaar';
  @override
  String get storyWeek => 'Dagen van de week';
  @override
  String get storyEra => 'Na het jaar';
  @override
  String get storyEraBefore => 'Vóór het eerste jaar';
  @override
  String get storyFirstDay => 'De eerste dag valt op';
  @override
  String get storySharedDay => 'Geef een gemeenschappelijke dag';
  @override
  String get storySameDays => 'Dezelfde dagen, in beide';
  @override
  String get storyTime => 'Tijd';
  @override
  String get storyOutside => 'Datums die de kalender niet heeft';
  @override
  String get storyDatesMoved => 'Deze datums zouden een andere dag aanduiden';
  @override
  String get storyDatesLeave => 'Laat de datums';
  @override
  String get storyDatesMove => 'Verplaats de datums';
  @override
  String get timelineTitle => 'Tijdlijn';
  @override
  String get timelineChronology => 'Chronologie';
  @override
  String get timelinePlot => 'Plot';
  @override
  String get timelineCompact => 'Compact';
  @override
  String get timelineToScale => 'Op schaal';
  @override
  String get timelineOutOfOrder => 'Buiten de volgorde verteld';
  @override
  String get timelineNoDate => 'Zonder datum';
  @override
  String get timelineAbout =>
      'Geef een notitie een datum en ze staat hier, in de volgorde waarin '
      'alles gebeurt.';
  @override
  String get timelineChanged =>
      'Niet gedaan: de notitie is gewijzigd. Probeer het opnieuw.';
  @override
  String get timelineBoth => 'Chronologie en plot';
  @override
  String get timelinePresent => 'Aanwezig';
  @override
  String get timelineTwice => 'In twee scènes tegelijk';
  @override
  String get timelineSetTime => 'Tijd instellen';
  @override
  String get timelineRows => 'Rijen…';
  @override
  String get timelineAllRows => 'Alle';
  @override
  String get novelUntil => 'Tot';
  @override
  String get novelWhen => 'Wanneer';
  @override
  String get novelPov => 'Perspectief';
  @override
  String get novelStatus => 'Status';
  @override
  String get novelPortrait => 'Portret';
  @override
  String get novelRole => 'Rol';
  @override
  String get novelAge => 'Leeftijd';
  @override
  String get novelBorn => 'Geboren';
  @override
  String get novelHome => 'Woont in';
  @override
  String get novelWants => 'Wil';
  @override
  String get novelFears => 'Vreest';
  @override
  String get novelTies => 'Banden';
  @override
  String get novelPicture => 'Afbeelding';
  @override
  String get novelIdea => 'Idee';
  @override
  String get novelDraft => 'Concept';
  @override
  String get novelRevision => 'Revisie';
  @override
  String get novelDone => 'Klaar';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Bondgenoot';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Manier van spreken';
  @override
  String get novelChanges => 'Wat verandert';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” heeft eigen instellingen eronder nodig, zoals label: Naam';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'onbekende veldsoort “$name”; de soorten zijn: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'onbekende instelling “$name”; een veld heeft: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: heeft een lijst nodig, zoals [a, b]';
  @override
  String get newWhiteboardHere => 'Nieuw whiteboard hier';
  @override
  String get newWhiteboardTitle => 'Nieuw whiteboard';
  @override
  String get newWhiteboardDefault => 'Mijn whiteboard';
  @override
  String get whiteboardChangedSize => 'Formaat gewijzigd';
  @override
  String get whiteboardChangedText => 'Tekst gewijzigd';
  @override
  String get whiteboardChangedColor => 'Kleur gewijzigd';
  @override
  String get whiteboardChangedName => 'Hernoemd';
  @override
  String get whiteboardChangedFile => 'Een ander bestand';
  @override
  String get whiteboardChangedPart => 'Een ander deel van het bestand';
  @override
  String get whiteboardChangedAddress => 'Een ander adres';
  @override
  String get whiteboardChangedBackground => 'Achtergrond gewijzigd';
  @override
  String get whiteboardChangedKind => 'Een ander soort kaart';
  @override
  String get whiteboardChangedOther => 'Andere gegevens gewijzigd';
  @override
  String get whiteboardChangedLabel => 'Label gewijzigd';
  @override
  String get whiteboardChangedCards => 'Tussen andere kaarten';
  @override
  String get whiteboardChangedEnds => 'Zijden of uiteinden gewijzigd';
  @override
  String get whiteboardEmpty => 'Dit whiteboard is leeg.';
  @override
  String get whiteboardUnreadable => 'Dit whiteboard kon niet worden gelezen.';
  @override
  String whiteboardKeptTwice(String name) =>
      '‘$name’: een tekst is op twee plaatsen gewijzigd. Beide zijn bewaard, '
      'naast elkaar.';
  @override
  String get whiteboardChangedOnDisk =>
      'Een ander programma heeft dit whiteboard gewijzigd. Die versie is '
      'bewaard in de geschiedenis.';
  @override
  String get whiteboardSaveFailed =>
      'Dit whiteboard kon niet worden opgeslagen. Niman probeert het opnieuw.';
  @override
  String get whiteboardGone =>
      'Dit whiteboard staat niet meer op de schijf. De inhoud blijft hier '
      'bewaard.';
  @override
  String get whiteboardSaveAgain => 'Opnieuw opslaan';
  @override
  String get whiteboardAddText => 'Tekstkaart toevoegen';
  @override
  String get whiteboardFit => 'Passend maken';
  @override
  String get whiteboardCards => 'Kaarten';
  @override
  String get whiteboardArrows => 'Pijlen';
  @override
  String get whiteboardTurnUndoNotice =>
      'De kaart is weer tekst; de notitie blijft in de bibliotheek.';
  @override
  String get whiteboardIdTwice =>
      'Niet gewijzigd: een andere kaart of pijl in het bestand heeft '
      'dezelfde id.';
  @override
  String get whiteboardOutsideGroups => 'Buiten de groepen';
  @override
  String get whiteboardNoteMissing => 'Notitie niet gevonden';
  @override
  String get whiteboardLookFor => 'Zoeken';
  @override
  String whiteboardInGroup(String group) => 'In $group';
  @override
  String whiteboardArrowTo(String names) => 'Pijl naar $names';
  @override
  String whiteboardArrowFrom(String names) => 'Pijl vanaf $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Pijl in beide richtingen met $names';
  @override
  String whiteboardArrowLine(String names) => 'Lijn naar $names';
  @override
  String get whiteboardConnectCard => 'Verbinden met een andere kaart';
  @override
  String get whiteboardMoveToGroup => 'Naar een andere groep verplaatsen';
  @override
  String get whiteboardAddToGroup => 'Hier een kaart toevoegen';
  @override
  String get whiteboardAddHere => 'In het midden van het scherm toevoegen';
  @override
  String get whiteboardAddLibraryNote =>
      'Notitie of bestand uit de bibliotheek';
  @override
  String get whiteboardAddSystemFile => 'Afbeelding of bestand';
  @override
  String get whiteboardAddFromLibrary => 'Notitie of bestand toevoegen';
  @override
  String get whiteboardFindFile => 'Notities en bestanden zoeken';
  @override
  String get whiteboardAlreadyHere => 'Staat al op dit whiteboard';
  @override
  String get whiteboardEditText => 'Tekst bewerken';
  @override
  String get whiteboardFileMissing => 'Bestand niet gevonden';
  @override
  String get whiteboardKindText => 'Tekst';
  @override
  String get whiteboardKindNote => 'Notitie';
  @override
  String get whiteboardKindPicture => 'Afbeelding';
  @override
  String get whiteboardKindBook => 'Boek';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Strip';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Whiteboard';
  @override
  String get whiteboardKindFile => 'Bestand';
  @override
  String get whiteboardKindPage => 'Webpagina';
  @override
  String get whiteboardKindGroup => 'Groep';
  @override
  String get whiteboardKindOther => 'Kaart';
  @override
  String get whiteboardEmptyText => 'Lege tekst';
  @override
  String get whiteboardUnnamedGroup => 'Groep zonder naam';
  @override
  String get whiteboardOpenAddressTitle => 'Openen met een andere app?';
  @override
  String get whiteboardOpenAddressBody =>
      'Dit adres is geen webpagina. Een andere app opent het:';
  @override
  String get whiteboardConnectPrompt =>
      'Tik op de kaart waar hij naartoe leidt';
  @override
  String get whiteboardAddCard => 'Toevoegen';
  @override
  String get whiteboardGroupName => 'Naam van de groep';
  @override
  String get whiteboardArrowLabel => 'Label van de pijl';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Pijl van ‘$from’ naar ‘$to’';
  @override
  String get whiteboardArrowHeadStart => 'Punt aan het begin';
  @override
  String get whiteboardArrowHeadEnd => 'Punt aan het einde';
  @override
  String get whiteboardConnect => 'Verbinden';
  @override
  String whiteboardConnectFrom(String name) => 'Vanaf ‘$name’';
  @override
  String get whiteboardBringToFront => 'Naar voren halen';
  @override
  String get whiteboardSendToBack => 'Naar achteren sturen';
  @override
  String get whiteboardTurnIntoNote => 'Omzetten in een notitie';
  @override
  String get whiteboardCopyCards => 'Kaarten kopiëren';
  @override
  String get whiteboardPaste => 'Plakken';
  @override
  String get whiteboardColorCyan => 'Cyaan';
  @override
  String get whiteboardChooseText => 'Tekst kiezen';
  @override
  String whiteboardTextsTwice(int count) => 'Dubbel bewaarde teksten: $count';
  @override
  String whiteboardChosen(int count) => 'Geselecteerd: $count';
  @override
  String get whiteboardFirstText => 'Eerste tekst';
  @override
  String get whiteboardSecondText => 'Tweede tekst';
  @override
  String get whiteboardMergedAlready => 'Al samengevoegd';
  @override
  String get whiteboardFromElsewhere => 'Van elders';
  @override
  String get whiteboardExportPdf => 'Exporteren als pdf';
  @override
  String get whiteboardZoomTo100 => 'Zoomen naar 100%';
  @override
  String get whiteboardNameNewNote => 'Naam van de notitie';
  @override
  String get whiteboardWebAddress => 'Adres van de pagina';
  @override
  String get whiteboardSelectionLabel => 'Wat geselecteerd is';
  @override
  String get kanbanColumnTodo => 'Te doen';
  @override
  String get kanbanColumnDoing => 'Bezig';
  @override
  String get kanbanColumnDone => 'Klaar';
  @override
  String get showKanbanTooltip => 'Bord tonen';
  @override
  String get kanbanAddCard => 'Kaart toevoegen';
  @override
  String get kanbanAddColumn => 'Kolom toevoegen';
  @override
  String get kanbanCardHint => 'Titel van de kaart';
  @override
  String get kanbanColumnHint => 'Naam van de kolom';
  @override
  String get kanbanCardActions => 'Kaartacties';
  @override
  String get kanbanColumnActions => 'Kolomacties';
  @override
  String get kanbanDeleteColumn => 'Kolom verwijderen';
  @override
  String get kanbanMoveLeft => 'Naar links verplaatsen';
  @override
  String get kanbanMoveRight => 'Naar rechts verplaatsen';
  @override
  String get kanbanMoveUp => 'Naar boven verplaatsen';
  @override
  String get kanbanMoveDown => 'Naar beneden verplaatsen';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kaart $position van $total, kolom $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Verplaatst naar $column, positie $position van $total';
  @override
  String get kanbanMoveTo => 'Verplaatsen naar…';
  @override
  String get kanbanLongPressHint =>
      'Houd een kaart lang ingedrukt om hem te verplaatsen';
  @override
  String get kanbanEmptyColumn => 'Geen kaarten in deze kolom';
  @override
  String get kanbanEditCard => 'Kaart bewerken';
  @override
  String get kanbanSetLimit => 'Kaartlimiet instellen…';
  @override
  String get kanbanClearLimit => 'Limiet verwijderen';
  @override
  String get kanbanLimitHint => 'Maximum aantal kaarten in de kolom';
  @override
  String get kanbanCollapseColumn => 'Kolom samenvouwen';
  @override
  String get kanbanExpandColumn => 'Kolom uitvouwen';
  @override
  String get kanbanUnsorted => 'Zonder kolom';
  @override
  String get kanbanQueryNoColumns =>
      'Voeg een lijst columns: toe aan de frontmatter om de kolommen van het '
      'bord te bepalen.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Nog geen notitie heeft het label #$tag';
  @override
  String taskLinkOpenTooltip(String path) => '$path openen';
  @override
  String get tasksForNoteTitle => 'Taken voor deze notitie';
  @override
  String get tasksForNoteEmpty => 'Geen taak verwijst naar deze notitie';
  @override
  String get tasksForNoteNew => 'Nieuwe taak';
  @override
  String get tasksForNoteNewHere => 'Nieuwe taak voor deze notitie';
  @override
  String get moveToTasks => 'Verplaats naar taken';
  @override
  String get moveToTasksConfirm => 'Verplaats';
  @override
  String get movedToTasksOne => 'Verplaatst naar taken';
  @override
  String movedToTasks(int n) => '$n verplaatst naar taken';
  @override
  String get moveToTasksHasSubItems => 'Heeft subitems — verplaats die eerst';
  @override
  String get moveToTasksNeedsItem =>
      'Zet de cursor op een item met selectievakje';
  @override
  String get moveToTasksSubtitle =>
      'Maakt items met selectievakje tot taken en haalt ze uit de notitie';
  @override
  String get todoBlockTitle => 'Taken';
  @override
  String get todoBlockLinkedHere => 'hieraan gekoppeld';
  @override
  String todoBlockLinkedTo(String note) => 'gekoppeld aan $note';
  @override
  String todoBlockProject(String name) => 'project $name';
  @override
  String todoBlockContext(String name) => 'context $name';
  @override
  String todoBlockTag(String name) => 'tag $name';
  @override
  String viewNot(String what) => 'niet $what';
  @override
  String viewWith(String what) => 'met $what';
  @override
  String viewWithout(String what) => 'zonder $what';
  @override
  String get todoBlockDueOverdue => 'te laat';
  @override
  String get todoBlockDueToday => 'vandaag verschuldigd';
  @override
  String todoBlockDueWithin(int days) => 'verschuldigd binnen $days dagen';
  @override
  String todoBlockDueOn(String date) => 'verschuldigd $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'verschuldigd van $from tot $to';
  @override
  String todoBlockPriority(String range) => 'prioriteit $range';
  @override
  String get todoBlockDoneOnly => 'afgerond';
  @override
  String get todoBlockOpenAndDone => 'open en afgerond';
  @override
  String get todoBlockSortPriority => 'op prioriteit';
  @override
  String get todoBlockSortFile => 'in bestandsvolgorde';
  @override
  String todoBlockUnknownKey(String key) => 'Onbekende sleutel $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Onbekende sleutel $key — bedoelde je $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '“$value” is niet te lezen voor $key. Verwacht: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key heeft een waarde nodig';
  @override
  String get todoBlockNoColon => 'Verwacht “sleutel: waarde”';
  @override
  String todoBlockRepeatedKey(String key) => '$key is twee keer opgegeven';
  @override
  String todoBlockLine(int n) => 'Regel $n van het blok';
  @override
  String todoBlockNoNote(String name) => 'Geen notitie komt overeen met $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Meerdere notities komen overeen met $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'elke dag' : 'elke $n dagen';
  @override
  String recurWeeks(int n) => n == 1 ? 'elke week' : 'elke $n weken';
  @override
  String recurMonths(int n) => n == 1 ? 'elke maand' : 'elke $n maanden';
  @override
  String recurYears(int n) => n == 1 ? 'elk jaar' : 'elke $n jaar';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'elke werkdag' : 'elke $n werkdagen';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule op $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1e', '2e', '3e', '4e', 'laatste'][i];
    return '$rule op de $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule vanaf de vervaldatum';
  @override
  String get todoRepeat => 'Herhalen';
  @override
  String get todoRepeatNever => 'Nooit';
  @override
  String get todoRepeatCustom => 'Aangepast…';
  @override
  String get recurEvery => 'Elke';
  @override
  String get recurUnitDays => 'Dagen';
  @override
  String get recurUnitWeeks => 'Weken';
  @override
  String get recurUnitMonths => 'Maanden';
  @override
  String get recurUnitYears => 'Jaren';
  @override
  String get recurFromDueDate => 'Vanaf de vervaldatum';
  @override
  String get recurFromCompletion => 'Vanaf voltooiing';

  @override
  String get settingsSectionDictionaries => 'Woordenboeken';

  @override
  String get dictionariesIntro =>
      'Betekenissen worden opgezocht in woordenboeken op dit apparaat, één '
      'per taal. Opzoeken gaat nooit online.';

  @override
  String get dictionariesInstalled => 'Geïnstalleerd';

  @override
  String get dictionariesDownload => 'Een woordenboek downloaden';

  @override
  String get dictionariesSearchHint => 'Zoek een taal';

  @override
  String get dictionariesNoneInstalled => 'Nog geen woordenboek geïnstalleerd.';

  @override
  String get dictionariesUnavailable =>
      'Er zijn nog geen woordenboeken om te downloaden.';

  @override
  String get dictionariesNoMatch =>
      'Geen taal komt overeen met je zoekopdracht.';

  @override
  String get dictionariesAllInstalled =>
      'Alle beschikbare woordenboeken zijn geïnstalleerd.';

  @override
  String dictionaryDefinitions(String language) => 'Definities: $language';

  @override
  String dictionaryServes(String languages) => 'Voor $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Woordenboek $language verwijderen?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Dit maakt $size vrij. Je kunt het opnieuw downloaden.';

  @override
  String get dictionaryUnpacking => 'Uitpakken…';

  @override
  String dictionaryIndexing(int percent) => 'Index opbouwen… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Niet te gebruiken: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Het woordenboek $language kon niet worden verwijderd: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Taal van een pdf';

  @override
  String get dictionaryPdfLanguageNote =>
      'Een pdf geeft zijn taal niet aan: de eerste spellingtaal van de '
      'bibliotheek wordt gebruikt tot je die wijzigt in het betekenispaneel. '
      'De keuze blijft bewaard voor dat bestand.';

  @override
  String get dictionaryNotice =>
      'Woordenboeken staan in de gegevensmap van de app, niet in de '
      'bibliotheek: ze worden niet gesynchroniseerd en zijn geen notities. '
      'De index van een woordenboek bouwt zichzelf opnieuw op als hij wordt '
      'verwijderd.';

  @override
  String get dictionaryLicense =>
      'Teksten van Wiktionary, CC BY-SA 4.0 en GFDL, geëxtraheerd met '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'De index kon niet worden opgebouwd: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Opzoeken';

  @override
  String get lookUpSelectWord => 'Selecteer een woord om het op te zoeken';

  @override
  String get lookUpCopy => 'Definitie kopiëren';

  @override
  String get lookUpAnnotate => 'Annoteren met de definitie';

  @override
  String get lookUpLanguageTitle => 'Opzoeken in';

  @override
  String get lookUpBack => 'Terug naar de vorige opzoeking';

  @override
  String lookUpFromForm(String form) => 'Van “$form”';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Van “$form”, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags van “$lemma”';

  @override
  String lookUpFormOfPlain(String lemma) => 'Vorm van “$lemma”';

  @override
  String get lookUpForms => 'Vormen';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Ook geschreven als “$spelling”';

  @override
  String get lookUpDefinitionEnglish => 'Definitie in het Engels';

  @override
  String get lookUpDidYouMean => 'Bedoel je';

  @override
  String get lookUpNearby => "Lemma's in de buurt";

  @override
  String lookUpNoDefinition(String language) => '$language · geen definitie';

  @override
  String lookUpNotFound(String language) =>
      'Woordenboek $language: geen lemma hiervoor, en ook geen vorm om het van '
      'af te leiden.';

  @override
  String lookUpNoPack(String language) =>
      'Er is geen woordenboek $language op dit apparaat.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Download $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'of kies een andere taal';

  @override
  String lookUpNoPackOffered(String language) =>
      'Er is nog geen woordenboek $language beschikbaar om te downloaden.';

  @override
  String lookUpUnavailable(String language) =>
      'Het woordenboek $language kan niet worden gebruikt.';

  @override
  String get lookUpOpenSettings => 'Woordenboeken openen in Instellingen';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'zelfstandig naamwoord',
    'name': 'eigennaam',
    'verb': 'werkwoord',
    'adj': 'bijvoeglijk naamwoord',
    'adv': 'bijwoord',
    'pron': 'voornaamwoord',
    'det': 'determinator',
    'prep': 'voorzetsel',
    'postp': 'postpositie',
    'conj': 'voegwoord',
    'intj': 'tussenwerpsel',
    'num': 'telwoord',
    'article': 'lidwoord',
    'particle': 'partikel',
    'prefix': 'voorvoegsel',
    'suffix': 'achtervoegsel',
    'phrase': 'uitdrukking',
    'proverb': 'spreekwoord',
    'abbrev': 'afkorting',
    'contraction': 'samentrekking',
    'masculine': 'mannelijk',
    'feminine': 'vrouwelijk',
    'neuter': 'onzijdig',
    'common': 'gemeenschappelijk geslacht',
    'singular': 'enkelvoud',
    'plural': 'meervoud',
    'dual': 'dualis',
    'first-person': 'eerste persoon',
    'second-person': 'tweede persoon',
    'third-person': 'derde persoon',
    'present': 'tegenwoordige tijd',
    'past': 'verleden tijd',
    'future': 'toekomende tijd',
    'imperfect': 'imperfectum',
    'preterite': 'preteritum',
    'participle': 'deelwoord',
    'infinitive': 'infinitief',
    'gerund': 'gerundium',
    'indicative': 'aantonende wijs',
    'subjunctive': 'aanvoegende wijs',
    'conditional': 'voorwaardelijke wijs',
    'imperative': 'gebiedende wijs',
    'comparative': 'vergrotende trap',
    'superlative': 'overtreffende trap',
    'diminutive': 'verkleinwoord',
    'nominative': 'nominatief',
    'accusative': 'accusatief',
    'genitive': 'genitief',
    'dative': 'datief',
    'definite': 'bepaald',
    'indefinite': 'onbepaald',
    'active': 'actief',
    'passive': 'passief',
    'alternative': 'alternatieve vorm',
  };

  @override
  String get shortcutReaderSection => "Boeken en pdf's lezen";

  @override
  String get diagramBuilderTitleFlowchart => 'Nieuw stroomdiagram';
  @override
  String get diagramBuilderTitleSequence => 'Nieuw sequentiediagram';
  @override
  String get diagramBuilderTitlePie => 'Nieuw taartdiagram';
  @override
  String get diagramBuilderTitleMindMap => 'Nieuwe mindmap';
  @override
  String get diagramBuilderEditTitleMindMap => 'Mindmap bewerken';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mindmap. Onderwerpen: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Een onderwerp onder dit toevoegen';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Een onderwerp naast dit toevoegen';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Dit onderwerp verwijderen?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Hierdoor worden ook de onderwerpen eronder verwijderd: $count.';
  @override
  String get diagramBuilderShapePlain => 'Geen omtrek';
  @override
  String get diagramBuilderShapeCloud => 'Wolk';
  @override
  String get diagramBuilderShapeBang => 'Explosie';
  @override
  String get diagramBuilderTitleGantt => 'Nieuw Gantt-diagram';
  @override
  String get diagramBuilderEditTitleGantt => 'Gantt-diagram bewerken';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt-diagram. Taken: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Voeg een taak toe om het diagram te zien.';
  @override
  String get diagramBuilderAddTask => 'Taak';
  @override
  String get diagramBuilderAddTaskAfter => 'Een taak na deze toevoegen';
  @override
  String get diagramBuilderTaskStarts => 'Begint';
  @override
  String get diagramBuilderTaskEnds => 'Eindigt';
  @override
  String get diagramBuilderTaskPrevious => 'Als de vorige eindigt';
  @override
  String get diagramBuilderTaskOnDate => 'Op een datum';
  @override
  String diagramBuilderTaskUntil(String name) => 'Tot het begin van: $name';
  @override
  String get diagramBuilderTaskLasts => 'Duurt';
  @override
  String get diagramBuilderTaskHours => 'Uren';
  @override
  String get diagramBuilderTaskMinutes => 'Minuten';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Schrijf hem als $format';
  @override
  String get diagramBuilderTaskProgress => 'Voortgang';
  @override
  String get diagramBuilderTaskPlanned => 'Gepland';
  @override
  String get diagramBuilderTaskActive => 'Bezig';
  @override
  String get diagramBuilderTaskDone => 'Klaar';
  @override
  String get diagramBuilderTaskCritical => 'Kritiek';
  @override
  String get diagramBuilderTaskMilestone => 'Mijlpaal';
  @override
  String get diagramBuilderDaysOff => 'Vrije dagen';
  @override
  String get diagramBuilderDayOff => 'Datum';
  @override
  String get diagramBuilderAxisFormat => 'Datums op de as';
  @override
  String get diagramBuilderTitleTimeline => 'Nieuwe tijdlijn';
  @override
  String get diagramBuilderEditTitleTimeline => 'Tijdlijn bewerken';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Tijdlijn. Perioden: $periods. Gebeurtenissen: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Voeg een periode toe om de tijdlijn te zien.';
  @override
  String get diagramBuilderAddPeriod => 'Periode';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Deze periode verwijderen?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Hierdoor worden ook de gebeurtenissen ervan verwijderd: $count.';
  @override
  String get diagramBuilderTitleState => 'Nieuw toestandsdiagram';
  @override
  String get diagramBuilderEditTitleState => 'Toestandsdiagram bewerken';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Toestandsdiagram. Toestanden: $states. Pijlen: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Voeg een toestand toe om het diagram te zien.';
  @override
  String diagramBuilderStatesTab(int count) => 'Toestanden $count';
  @override
  String get diagramBuilderAddState => 'Toestand';
  @override
  String get diagramBuilderAddStateAfter => 'Een toestand na deze toevoegen';
  @override
  String get diagramBuilderAddStateBeside =>
      'Een toestand naast deze toevoegen';
  @override
  String get diagramBuilderShapeStart => 'Begin';
  @override
  String get diagramBuilderShapeEnd => 'Einde';
  @override
  String get diagramBuilderShapeFork => 'Splitsing of samenvoeging';
  @override
  String get diagramBuilderNoStates =>
      'Nog geen toestanden. Voeg er hieronder een toe.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Nog geen pijlen. Verbind twee toestanden met Pijl.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Deze toestand verwijderen?';
  @override
  String diagramBuilderGroupStates(int count) => 'Toestanden erin: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Nog geen groepen. Een groep is een toestand die andere bevat.';
  @override
  String diagramBuilderNoteOn(String name) => 'Notitie bij: $name';
  @override
  String get diagramBuilderClose => 'Sluiten';
  @override
  String get diagramBuilderInsert => 'Invoegen';
  @override
  String get diagramBuilderDiscardTitle => 'Dit diagram verwerpen?';
  @override
  String get diagramBuilderDiscardBody =>
      'Wat je hier hebt gemaakt staat nog niet in de notitie.';
  @override
  String get diagramBuilderDiscard => 'Verwerpen';
  @override
  String get diagramBuilderKeepEditing => 'Doorgaan met bewerken';
  @override
  String get diagramBuilderPreviewCaption =>
      'Getekend door Niman, zoals het in de notitie komt te staan';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-tekst';
  @override
  String get diagramBuilderFit => 'Aanpassen aan weergave';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Stroomdiagram. Stappen: $steps. Pijlen: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sequentiediagram. Deelnemers: $participants. Berichten en notities: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Taartdiagram. Taartpunten: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Voeg een stap toe om het stroomdiagram te zien.';
  @override
  String get diagramBuilderEmptySequence =>
      'Voeg een deelnemer toe om het diagram te zien.';
  @override
  String get diagramBuilderEmptyPie =>
      'Voeg een taartpunt met een waarde boven nul toe om de taart te zien.';
  @override
  String get diagramBuilderCannotDraw => 'Dit kan nog niet worden getekend.';
  @override
  String get diagramBuilderMore => 'Meer acties';
  @override
  String get diagramBuilderDragHandle => 'Slepen om te herordenen';
  @override
  String get diagramBuilderLabel => 'Label';
  @override
  String get diagramBuilderText => 'Tekst';
  @override
  String get diagramBuilderFrom => 'Van';
  @override
  String get diagramBuilderTo => 'Naar';
  @override
  String get diagramBuilderTitle => 'Titel';
  @override
  String get diagramBuilderShowValues => 'Waarden tonen';
  @override
  String get diagramBuilderSlices => 'Taartpunten';
  @override
  String diagramBuilderTotal(String total) => '$total in totaal';
  @override
  String get diagramBuilderAddSlice => 'Taartpunt';
  @override
  String get diagramBuilderValue => 'Waarde';
  @override
  String get diagramBuilderValueDown => 'Waarde verlagen';
  @override
  String get diagramBuilderValueUp => 'Waarde verhogen';
  @override
  String get diagramBuilderValueInvalid => 'Voer een getal boven nul in';
  @override
  String get diagramBuilderDirection => 'Richting';
  @override
  String get diagramBuilderDirectionDown => 'Omlaag';
  @override
  String get diagramBuilderDirectionRight => 'Rechts';
  @override
  String get diagramBuilderDirectionUp => 'Omhoog';
  @override
  String get diagramBuilderDirectionLeft => 'Links';
  @override
  String diagramBuilderStepsTab(int count) => 'Stappen $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Pijlen $count';
  @override
  String get diagramBuilderAddStep => 'Stap';
  @override
  String get diagramBuilderAddChoice => 'Keuze';
  @override
  String get diagramBuilderAddArrow => 'Pijl';
  @override
  String get diagramBuilderShape => 'Vorm';
  @override
  String get diagramBuilderShapeBox => 'Rechthoek';
  @override
  String get diagramBuilderShapeRounded => 'Afgeronde rechthoek';
  @override
  String get diagramBuilderShapePill => 'Pil';
  @override
  String get diagramBuilderShapeChoice => 'Keuze';
  @override
  String get diagramBuilderShapeCircle => 'Cirkel';
  @override
  String get diagramBuilderNoSteps =>
      'Nog geen stappen. Voeg hieronder een toe.';
  @override
  String get diagramBuilderNoArrows =>
      'Nog geen pijlen. Verbind twee stappen met Pijl.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Deze stap verwijderen?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Hierdoor worden ook de pijlen verwijderd die eraan raken: $arrows.';
  @override
  String get diagramBuilderEdit => 'Bewerken';
  @override
  String get diagramBuilderNewArrow => 'Nieuwe pijl';
  @override
  String get diagramBuilderEditArrow => 'Pijl bewerken';
  @override
  String get diagramBuilderSwap => 'Van en naar omwisselen';
  @override
  String get diagramBuilderLine => 'Lijn';
  @override
  String get diagramBuilderLineSolid => 'Doorgetrokken';
  @override
  String get diagramBuilderLineDotted => 'Gestippeld';
  @override
  String get diagramBuilderLineThick => 'Dik';
  @override
  String get diagramBuilderLineHidden => 'Verborgen';
  @override
  String get diagramBuilderEnds => 'Uiteinden';
  @override
  String get diagramBuilderEndsArrow => 'Pijl';
  @override
  String get diagramBuilderEndsBoth => 'Beide kanten';
  @override
  String get diagramBuilderEndsNone => 'Geen';
  @override
  String get diagramBuilderEndsCircle => 'Cirkel';
  @override
  String get diagramBuilderEndsCross => 'Kruis';
  @override
  String get diagramBuilderArrowAdd => 'Pijl toevoegen';
  @override
  String get diagramBuilderArrowSave => 'Opslaan';
  @override
  String get diagramBuilderAddAfter => 'Een stap na deze toevoegen';
  @override
  String get diagramBuilderAddBeside => 'Een stap naast deze toevoegen';

  @override
  String get diagramBuilderDrawingTab => 'Tekening';

  @override
  String get diagramBuilderListTab => 'Lijst';

  @override
  String get diagramBuilderDragToConnect => 'Sleep om te verbinden';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Een deelnemer na deze toevoegen';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dubbele cirkel';
  @override
  String get diagramBuilderShapeSubroutine => 'Subproces';
  @override
  String get diagramBuilderShapeDatabase => 'Database';
  @override
  String get diagramBuilderShapeHexagon => 'Zeshoek';
  @override
  String get diagramBuilderShapeFlag => 'Vlag';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Parallellogram naar rechts hellend';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallellogram naar links hellend';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapezium';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Omgekeerd trapezium';
  @override
  String get diagramBuilderColour => 'Kleur';
  @override
  String get diagramBuilderColourNone => 'Geen';
  @override
  String get diagramBuilderColourGrey => 'Grijs';
  @override
  String get diagramBuilderColourRed => 'Rood';
  @override
  String get diagramBuilderColourOrange => 'Oranje';
  @override
  String get diagramBuilderColourYellow => 'Geel';
  @override
  String get diagramBuilderColourGreen => 'Groen';
  @override
  String get diagramBuilderColourTeal => 'Blauwgroen';
  @override
  String get diagramBuilderColourBlue => 'Blauw';
  @override
  String get diagramBuilderColourPurple => 'Paars';
  @override
  String get diagramBuilderColourOther => 'Andere…';
  @override
  String get diagramBuilderColourCustom => 'Aangepast';
  @override
  String diagramBuilderColourClass(String name) => 'Klasse: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Groepen $count';
  @override
  String get diagramBuilderGroup => 'Groep';
  @override
  String get diagramBuilderGroupNone => 'Geen groep';
  @override
  String get diagramBuilderGroupNew => 'Nieuwe groep';
  @override
  String diagramBuilderGroupSteps(int count) => 'Stappen erin: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Nog geen groepen. Een groep is een kader met een titel rond enkele '
      'stappen.';
  @override
  String get diagramBuilderDirectionAsChart => 'Zoals het diagram';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Deze groep verwijderen?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'De inhoud blijft. Ook de pijlen die de groep raken worden verwijderd: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Enkele pijlen verwijderen?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Een pijl kan geen lege groep raken en geen groep verbinden met wat '
      'erin zit. Te verwijderen pijlen: $arrows.';
  @override
  String get diagramBuilderKept => 'Behouden zoals geschreven';
  @override
  String diagramBuilderKeptAfter(String name) => 'Na: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Aan het begin';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Alternatieven';
  @override
  String get diagramBuilderBlockOpt => 'Optioneel';
  @override
  String get diagramBuilderBlockLoop => 'Lus';
  @override
  String get diagramBuilderBlockPar => 'Parallel';
  @override
  String get diagramBuilderBlockCritical => 'Kritiek';
  @override
  String get diagramBuilderBlockBreak => 'Onderbreking';
  @override
  String get diagramBuilderBlockRect => 'Gekleurde achtergrond';
  @override
  String get diagramBuilderBlockSection => 'Sectie';
  @override
  String get diagramBuilderBlockAddSection => 'Een sectie toevoegen';
  @override
  String diagramBuilderBlockEnd(String block) => 'Einde van blok: $block';
  @override
  String get diagramBuilderBlockWrap => 'In een blok zetten';
  @override
  String get diagramBuilderActivationStart => 'Wordt actief';
  @override
  String get diagramBuilderActivationEnd => 'Niet meer actief';
  @override
  String get diagramBuilderActivity => 'Activiteit';
  @override
  String get diagramBuilderActivityNone => 'Geen wijziging';
  @override
  String get diagramBuilderActivityReceiver => 'De ontvanger wordt actief';
  @override
  String get diagramBuilderActivitySender => 'De afzender is niet meer actief';
  @override
  String get diagramBuilderActivityStray =>
      'Hier was de deelnemer niet actief, dus andere Mermaid-apps weigeren '
      'dit diagram.';
  @override
  String get diagramBuilderNumbering => 'Berichtnummers';
  @override
  String get diagramBuilderNumberingOn => 'Zichtbaar vanaf hier';
  @override
  String get diagramBuilderNumberingOff => 'Verborgen vanaf hier';
  @override
  String get diagramBuilderNumberingStart => 'Eerste nummer';
  @override
  String get diagramBuilderNumberingStep => 'Ophogen met';
  @override
  String get diagramBuilderBox => 'Kader';
  @override
  String get diagramBuilderBoxNone => 'Geen kader';
  @override
  String get diagramBuilderBoxNew => 'Nieuw kader';
  @override
  String get diagramBuilderParticipants => 'Wie doet mee';
  @override
  String get diagramBuilderParticipant => 'Deelnemer';
  @override
  String get diagramBuilderActor => 'Actor';
  @override
  String get diagramBuilderName => 'Naam';
  @override
  String get diagramBuilderMoveLeft => 'Naar links';
  @override
  String get diagramBuilderMoveRight => 'Naar rechts';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Deze deelnemer verwijderen?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Hierdoor worden ook de berichten en notities verwijderd die de '
      'deelnemer noemen: $count.';
  @override
  String get diagramBuilderRemove => 'Verwijderen';
  @override
  String get diagramBuilderMessages => 'Berichten, op volgorde';
  @override
  String get diagramBuilderNoMessages => 'Nog geen berichten.';
  @override
  String get diagramBuilderAddMessage => 'Bericht';
  @override
  String get diagramBuilderAddNote => 'Notitie';
  @override
  String get diagramBuilderReply => 'Antwoord';
  @override
  String get diagramBuilderMessageKind => 'Pijlstijl';
  @override
  String get diagramBuilderMsgRequest => 'Verzoek';
  @override
  String get diagramBuilderMsgLine => 'Lijn';
  @override
  String get diagramBuilderMsgDashedLine => 'Gestreepte lijn';
  @override
  String get diagramBuilderMsgCross => 'Kruis';
  @override
  String get diagramBuilderMsgDashedCross => 'Gestreept kruis';
  @override
  String get diagramBuilderMsgAsync => 'Asynchroon';
  @override
  String get diagramBuilderMsgDashedAsync => 'Gestreept asynchroon';
  @override
  String get diagramBuilderNotePlacement => 'Waar';
  @override
  String get diagramBuilderNoteLeft => 'Links van';
  @override
  String get diagramBuilderNoteRight => 'Rechts van';
  @override
  String get diagramBuilderNoteOver => 'Boven';
  @override
  String get diagramBuilderNoteAcross => 'Tot en met';
  @override
  String get diagramBuilderNoteAcrossNone => 'Slechts één';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Stroomdiagram bewerken';
  @override
  String get diagramBuilderEditTitleSequence => 'Sequentiediagram bewerken';
  @override
  String get diagramBuilderEditTitlePie => 'Taartdiagram bewerken';
  @override
  String get diagramBuilderSave => 'Opslaan';
  @override
  String get diagramEdit => 'Diagram bewerken';
  @override
  String get diagramEditAsText => 'Als tekst bewerken';
  @override
  String get diagramSaveImage => 'Opslaan als afbeelding';
  @override
  String get diagramRefusedTitle => 'Dit diagram kan hier niet worden bewerkt';
  @override
  String diagramRefusedLine(int line, String reason) => 'Regel $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Dit diagram heeft te veel regels om hier prettig te bewerken. Bewerk '
      'het als tekst.';
  @override
  String get diagramRefusedNested =>
      'Dit diagram staat in een citaat of een lijst, waar de visuele editor '
      'niet bij kan. Bewerk het als tekst.';
  @override
  String get diagramChangedTitle => 'Het diagram is gewijzigd';
  @override
  String get diagramChangedBody =>
      'Het diagram in de notitie is niet het diagram dat je hebt geopend: het '
      'is intussen gewijzigd. Opslaan zou die wijziging overschrijven.';
  @override
  String get diagramChangedAddBelow => 'Eronder toevoegen als nieuw diagram';
  @override
  String get diagramIssueComment =>
      'Het bevat een opmerking (een regel die begint met %%).';
  @override
  String get diagramIssueDirective => 'Het bevat een %%{ }%%-directive.';
  @override
  String get diagramIssueFrontMatter =>
      'Het bevat een front matter-blok (---).';
  @override
  String get diagramIssueStyling =>
      'Het bevat een stijlregel die de visuele editor niet kan koppelen aan '
      'wat die opmaakt (class of linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Het bevat een subgraph die de visuele editor niet kan behouden: een '
      'met een al gebruikte naam, een lege met een pijl ernaartoe, of een '
      'richting buiten elke subgraph.';
  @override
  String get diagramIssueBlock =>
      'Het bevat een else, and, option of end die niet bij zijn blok past.';
  @override
  String get diagramIssueGroup =>
      'Het bevat een box die leeg is, of die meer bevat dan deelnemers naast '
      'elkaar.';
  @override
  String get diagramIssueLifeline =>
      'Een deelnemer wordt onderweg aangemaakt of verwijderd (create of '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Het bevat toegankelijkheidstekst die de visuele editor niet bewaart.';
  @override
  String get diagramIssueEdge =>
      'Een pijl is geschreven in een stijl die de visuele editor niet biedt.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Iets is twee keer gedefinieerd, op twee verschillende manieren.';
  @override
  String get diagramIssueMessageArrow =>
      'Een bericht gebruikt een pijl die de visuele editor niet biedt.';
  @override
  String get diagramIssueNotePlacement =>
      'Een notitie staat op deelnemers op een manier die de visuele editor '
      'niet biedt.';
  @override
  String get diagramIssueIdentifier => 'Een id kan niet blijven zoals het is.';
  @override
  String get diagramIssueValue =>
      'Een taartpunt heeft een waarde die niet boven nul ligt.';
  @override
  String get diagramIssueUnknownStatement =>
      'De visuele editor kent deze instructie niet.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid kan deze regel niet lezen.';
  @override
  String get diagramIssueWrongKind =>
      'Voor dit soort diagram is er geen formulier.';
  @override
  String get diagramIssueNotEquivalent =>
      'De visuele editor kon dit diagram niet precies terugschrijven zoals het '
      'getekend is.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Vereist de cursor in een taartdiagram, stroomdiagram of '
      'sequentiediagram';
  @override
  String get commandNeedReadsAloud => 'Vereist een apparaat dat kan voorlezen';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Pagina $page van $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      "Pagina's $first–$last van $pages · $percent%";
  @override
  String get comicLookTitle => 'Uiterlijk van strips';
  @override
  String get comicMoreTooltip => 'Meer voor deze strip';
  @override
  String get comicProgressHint => 'Tik of sleep om naar een pagina te gaan';
  @override
  String get comicAppliesTo => 'Geldt voor';
  @override
  String get comicScopeThis => 'Deze strip';
  @override
  String get comicScopeLibrary => 'Alle strips in deze bibliotheek';
  @override
  String get comicScopeDevice => 'Alle van buitenaf geopende strips';
  @override
  String comicScopeThisHint(String name) =>
      '$name: deze keuzes gelden alleen hier.';
  @override
  String get comicScopeLibraryHint =>
      'Het uitgangspunt van elke strip in deze bibliotheek.';
  @override
  String get comicScopeDeviceHint =>
      'Het uitgangspunt van elke strip die van buiten een bibliotheek wordt '
      'geopend, op dit apparaat.';
  @override
  String get comicModeTitle => 'Lezen';
  @override
  String get comicModePages => 'Eén pagina tegelijk';
  @override
  String get comicModeStream => 'Doorlopende stroom';
  @override
  String get comicWidthTitle => "Breedte van de pagina's";
  @override
  String get comicWidthAutomatic => 'Automatisch';
  @override
  String get comicWidthCustom => 'Aangepast';
  @override
  String get comicWidthWindow => 'Hele venster';
  @override
  String get comicWidthHint => "Op een smaller scherm vullen de pagina's het.";
  @override
  String get comicAxisTitle => "Pagina's bladeren";
  @override
  String get comicAxisHorizontal => 'Horizontaal';
  @override
  String get comicAxisVertical => 'Verticaal';
  @override
  String get comicDirectionTitle => 'Richting';
  @override
  String get comicDirectionLtr => 'Van links naar rechts';
  @override
  String get comicDirectionRtl => 'Van rechts naar links';
  @override
  String get comicSpreadsTitle => "Dubbele pagina's";
  @override
  String get comicSpreadsNever => 'Nooit';
  @override
  String get comicSpreadsWide => 'Op een breed scherm';
  @override
  String get comicSpreadsAlways => 'Altijd';
  @override
  String get comicCoverAloneTitle => 'De omslag apart';
  @override
  String get comicCoverAloneHint =>
      "Verschuift de paren met één pagina als de dubbele pagina's niet "
      'kloppen.';
  @override
  String get comicRecognisedManga => 'Herkend als manga via de ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Herkend als webtoon';
  @override
  String get comicRecognisedStrips => "De pagina's zijn lange stroken";
  @override
  String get comicUseLibraryLook => 'Gebruik het uiterlijk van de bibliotheek';
  @override
  String get comicUseDeviceLook =>
      'Gebruik het uiterlijk van de van buitenaf geopende strips';
  @override
  String get comicLookSubtitle => "Pagina's of stroom, richting, thema";
  @override
  String comicPageLabel(int page) => 'Pagina $page';
  @override
  String get comicCopyAreaLink => 'Link naar dit gebied kopiëren';
  @override
  String get annotationPictureHint =>
      'De afbeelding komt in de notitie, opgeslagen in de '
      'bijlagenmap, met de link terug hierheen.';
  @override
  String get annotationPictureFailed =>
      'Er kon geen afbeelding voor deze aantekening worden gemaakt.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Catalogi';
  @override
  String get shelfYourLibrary => 'jouw bibliotheek';
  @override
  String get featureOffCatalogs =>
      'Uit: alleen de eigen boeken van de bibliotheek';
  @override
  String get shelfAddCatalog => 'Catalogus toevoegen';
  @override
  String get shelfNoCatalogs =>
      'Nog geen catalogi. Voeg er een toe om de boeken te bekijken.';
  @override
  String get catalogEdit => 'Bewerken';
  @override
  String get catalogEditTitle => 'Catalogus bewerken';
  @override
  String get catalogRemove => 'Verwijderen';
  @override
  String catalogRemoveTitle(String name) => '‘$name’ verwijderen?';
  @override
  String get catalogRemoveBody =>
      'De catalogus verdwijnt op alle apparaten uit de bibliotheek, en het '
      'wachtwoord van dit apparaat. Al gedownloade boeken blijven staan.';
  @override
  String get catalogAddressLabel => 'Adres van de catalogus';
  @override
  String get catalogName => 'Naam';
  @override
  String get catalogPasswordNote =>
      'Het wachtwoord blijft op dit apparaat, in de beveiligde opslag van het '
      'systeem. Naam, adres en gebruiker van de catalogus reizen mee met de '
      'bibliotheek: andere apparaten vragen alleen om het wachtwoord.';
  @override
  String get catalogTry => 'Proberen';
  @override
  String get catalogAdd => 'Toevoegen';
  @override
  String get catalogPlainWarning =>
      'Het adres is http://: het wachtwoord en de boeken reizen '
      'onversleuteld. Op een thuisnetwerk of via een VPN is dat prima.';
  @override
  String catalogFound(String title) => 'OPDS-catalogus ‘$title’.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-catalogus ‘$title’. Hij vraagt om een gebruiker en wachtwoord.';
  @override
  String get catalogNeedsCredentials =>
      'De catalogus vraagt om een gebruiker en wachtwoord.';
  @override
  String get catalogCredentialsRefused =>
      'De catalogus heeft deze gebruiker en dit wachtwoord niet geaccepteerd.';
  @override
  String get catalogNotOpds =>
      'Dit adres antwoordt, maar niet met een OPDS-catalogus.';
  @override
  String get catalogNotFound => 'Op dit adres is niets te vinden.';
  @override
  String get catalogUnreachable => 'De catalogus is niet bereikbaar.';
  @override
  String get catalogAddressEmpty => 'Typ het adres van de catalogus.';
  @override
  String get catalogAddressScheme =>
      'Het adres moet beginnen met http:// of https://.';
  @override
  String get catalogAddressCredentials =>
      'Zet gebruiker en wachtwoord niet in het adres: daarvoor zijn eigen '
      'velden.';
  @override
  String get catalogAddressInvalid => 'Dit is geen webadres.';
  @override
  String catalogPasswordTitle(String name) => 'Wachtwoord voor ‘$name’';
  @override
  String catalogPasswordPrompt(String user) =>
      'Dit apparaat heeft nog geen wachtwoord voor $user. Het blijft hier, in '
      'de beveiligde opslag van het systeem.';
  @override
  String get catalogEnterPassword => 'Wachtwoord invoeren';
  @override
  String get catalogBack => 'Terug';
  @override
  String get catalogSearchHint => 'Zoeken in de catalogus';
  @override
  String get catalogEmpty => 'Hier is niets.';
  @override
  String get catalogMoreFailed => 'De volgende pagina kon niet worden geladen.';
  @override
  String get catalogStateDrm => 'Beveiligd met DRM: Niman kan het niet openen';
  @override
  String get catalogStateNoFormat => 'Geen formaat dat Niman kan openen';
  @override
  String catalogDownloading(String percent) => 'Downloaden $percent%';
  @override
  String get catalogDownloadingUnknown => 'Downloaden…';
  @override
  String get catalogFormats => 'Formaat';
  @override
  String get catalogFormatNoOpen => 'opent niet in Niman';
  @override
  String catalogFromCatalog(String name) => 'Uit de catalogus $name';
  @override
  String get catalogDownloadIntoLibrary => 'Downloaden naar de bibliotheek';
  @override
  String get tabShelf => 'Boeken';
  @override
  String get shelfInLibrary => 'In de bibliotheek';
  @override
  String shelfFromCatalog(String name) => 'uit $name';
  @override
  String get shelfFromACatalog => 'uit een catalogus';
  @override
  String get shelfReading => 'Aan het lezen';
  @override
  String get shelfAll => 'Alles';
  @override
  String get shelfFound => 'Gevonden';
  @override
  String get shelfUnread => 'Ongelezen';
  @override
  String get shelfRead => 'Gelezen';
  @override
  String get shelfComics => 'Strips';
  @override
  String get shelfKind => 'Formaat';
  @override
  String get shelfState => 'Leesstatus';
  @override
  String get shelfRating => 'Beoordeling';
  @override
  String get shelfRatingAny => 'Elke beoordeling';
  @override
  String get shelfRated => 'Beoordeeld';
  @override
  String get shelfUnrated => 'Niet beoordeeld';
  @override
  String shelfStarsAtLeast(int stars) => '$stars sterren of meer';
  @override
  String shelfStars(int stars) => '$stars van de 5 sterren';

  @override
  String shelfChapters(int count) => '$count hfst.';
  @override
  String get shelfWithReview => 'Met recensie';
  @override
  String get shelfWithHighlights => 'Met markeringen';
  @override
  String get shelfOrigin => 'Herkomst';
  @override
  String get shelfOriginAny => 'Elke herkomst';
  @override
  String get shelfInFolderOnly => 'Alleen in de map';
  @override
  String get shelfAuthor => 'Auteur';
  @override
  String get shelfAuthorAny => 'Elke auteur';
  @override
  String get shelfSeries => 'Reeks';
  @override
  String get shelfSeriesAny => 'Elke reeks';
  @override
  String get shelfFindName => 'Een naam zoeken';
  @override
  String get shelfYourRating => 'Jouw beoordeling';
  @override
  String get shelfRatingHint =>
      'Tik nogmaals op de gekozen ster om hem te wissen';
  @override
  String get shelfReview => 'Recensie';
  @override
  String get shelfReviewHint => 'Wat vond je ervan?';
  @override
  String get shelfReviewWhere =>
      'Staat bovenaan de annotatienotitie van het boek';
  @override
  String shelfReadOn(String date) => 'Gelezen op $date';
  @override
  String get shelfMarkRead => 'Markeren als gelezen';
  @override
  String get shelfMarkUnread => 'Markeren als ongelezen';
  @override
  String get shelfReadAgain => 'Opnieuw lezen vanaf het begin';
  @override
  String get shelfBookDetails => 'Over het boek';
  @override
  String get shelfVerdictFailed =>
      'De notitie van het boek kon niet worden geschreven';
  @override
  String get shelfSaveCopy => 'Een kopie opslaan…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Mislukt voor $failed van $total boeken';
  @override
  String get shelfTrashOff =>
      'De prullenbak staat uit: een hier verwijderd boek zou niet terug te '
      'halen zijn';
  @override
  String get shelfOpenPlace => 'Plek openen';
  @override
  String get shelfSearch => 'In de boeken zoeken';
  @override
  String get shelfSearchHint => 'Titel of auteur';
  @override
  String get shelfSort => 'Sorteren op';
  @override
  String get shelfSortLastRead => 'Laatst gelezen';
  @override
  String get shelfSortUnread => 'Ongelezen eerst';
  @override
  String get shelfSortTitle => 'Titel';
  @override
  String get shelfSortAdded => 'Datum toegevoegd';
  @override
  String get shelfSortChapters => 'Hoofdstukken';
  @override
  String get shelfFilters => 'Filters';
  @override
  String get shelfClearFilters => 'Filters wissen';
  @override
  String get shelfNoBooks =>
      "Nog geen boeken. De EPUB's, pdf's en strips van de bibliotheek "
      'verschijnen hier.';
  @override
  String get shelfNoMatch => 'Geen enkel boek komt overeen met deze filters.';
  @override
  String get shelfLoadFailed => 'De boeken konden niet worden gelezen.';
  @override
  String get catalogStorageFull => 'Er is geen ruimte meer op dit apparaat.';
  @override
  String get catalogStorageFailed =>
      'In de map van de bibliotheek kan niet worden geschreven.';
  @override
  String get catalogDownloadNotBook => 'De catalogus heeft geen boek gestuurd.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '‘$title’ is niet gedownload. $reason';
  @override
  String get booksFolderDefault => 'Boeken';
  @override
  String get unknownAuthorFolder => 'Onbekende auteur';
  @override
  String get catalogDownloadFolderTitle => 'Downloadmap';
  @override
  String get catalogDownloadFolderHint =>
      'Boeken komen hier, één map per auteur.';
  @override
  String get catalogReadOnline => 'Online lezen';
  @override
  String get catalogPageNotPicture =>
      'De catalogus heeft geen afbeelding gestuurd.';
  @override
  String get catalogPagesNotListed =>
      "De catalogus heeft de lijst met pagina's van deze strip niet gestuurd.";
  @override
  String get catalogPublicTitle => 'Openbare catalogi';
  @override
  String get catalogPublicAdded => 'Toegevoegd';
  @override
  String get catalogPublicGutenberg =>
      'Gratis boeken uit het publieke domein, in veel talen';
  @override
  String get catalogPublicTextos =>
      'Gratis klassiekers van de literatuur, in het Spaans';
  @override
  String get catalogPublicWolneLektury =>
      'Gratis Poolse literatuur en schoolleesstof';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Indeling';
  @override
  String get convertHow => 'Hoe';
  @override
  String get convertWhere => 'Waar';
  @override
  String get convertHowBooks => 'Hoe, voor de boeken';
  @override
  String get convertHowFile => 'Eén bestand per notitie';
  @override
  String get convertHowFileDetail => 'Submappen blijven zoals ze zijn';
  @override
  String get convertHowBook => 'Eén boek';
  @override
  String get convertHowBookDetail => 'Elke notitie is een hoofdstuk';
  @override
  String get convertHowZip => 'Alles in één zip';
  @override
  String get convertHowZipDetail => 'Eén bestand om te versturen';
  @override
  String get convertHowOnePdf => 'Eén pdf';
  @override
  String get convertHowOnePdfDetail =>
      'Elke notitie op een nieuwe pagina, eerst de inhoud';
  @override
  String get convertReasonPdfTooLarge =>
      'De notities zijn te groot voor één pdf. Maak een zip.';
  @override
  String get convertPerChapterBooks => 'Een map voor elk boek';
  @override
  String get convertWhereOutsideFiles =>
      'In een nieuwe map, op een plek die je kiest';
  @override
  String get convertWhereOutsideMixed =>
      'Alleen de bestanden van de notities; boeken en webpagina’s worden '
      'notities in de bibliotheek';
  @override
  String convertWhereLibraryAt(String folder) =>
      'In $folder · tik om te wijzigen';
  @override
  String get convertWhereBeside => 'Naast de originelen';
  @override
  String get convertWhereBesideDetail => 'Elk resultaat naast zijn bestand';
  @override
  String convertLeftOut(String names) =>
      'Niets om om te zetten, overgeslagen: $names';
  @override
  String convertKindNotes(int n) => 'Notities: $n';
  @override
  String convertKindBooks(int n) => 'Boeken: $n';
  @override
  String convertKindPages(int n) => 'Webpagina’s: $n';
  @override
  String get convertOriginalsStay => 'De originelen blijven waar ze zijn.';
  @override
  String get convertCounting => 'Notities tellen…';
  @override
  String get convertNoNotes => 'Hier is geen notitie om om te zetten.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Het bestand kon niet worden gelezen.';
  @override
  String get convertReasonPrint => 'De pagina kon niet worden afgedrukt.';
  @override
  String get convertReasonOther => 'Er ging iets mis met dit bestand.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stoppen';
  @override
  String get convertStopping => 'Stoppen…';
  @override
  String get convertPaused =>
      'Gepauzeerd terwijl de app op de achtergrond staat';
  @override
  String get convertPreparing => 'Voorbereiden…';
  @override
  String get convertBusy => 'Er loopt al een andere omzetting.';
  @override
  String get convertReportDone => 'Omzetten voltooid';
  @override
  String get convertReportProblems => 'Sommige bestanden zijn niet omgezet';
  @override
  String get convertReportStopped => 'Omzetten gestopt';
  @override
  String get convertReportNone => 'Er is niets omgezet';
  @override
  String convertReportConverted(int n) => 'Omgezet: $n';
  @override
  String convertReportIn(String place) => 'In $place';
  @override
  String convertReportFailed(int n) => 'Niet omgezet: $n';
  @override
  String convertReportNotReached(int n) => 'Niet bereikt: $n';
  @override
  String get convertReportDiskFull =>
      'De schijf is vol, dus de rest is niet omgezet.';
  @override
  String get convertReportNoEngine =>
      'De pdf-printer is verdwenen, dus de rest is niet omgezet.';
  @override
  String get convertClose => 'Sluiten';
  @override
  String get convertNeedsLibrary =>
      'Open een bibliotheek om bestanden om te zetten.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Omzetten mislukt: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Omzetten…';
  @override
  String get convertLibraryCommand => 'Bibliotheek omzetten…';
  @override
  String get convertBookCommand => 'Een boek omzetten…';
  @override
  String get convertPageCommand => 'Een webpagina omzetten…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Bijlagen';
  @override
  String get attachmentsManage => 'Bijlagen beheren';
  @override
  String get attachmentsManageSubtitle =>
      'Alle bestanden van de bibliotheek, met de grootte en de notities die '
      'ze gebruiken';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count bestand, $size' : '$count bestanden, $size';
  @override
  String get attachmentsNone => 'Nog geen bijlagen';
  @override
  String get attachmentsImages => 'Afbeeldingen';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Documenten';
  @override
  String get attachmentsOther => 'Overige';
  @override
  String get attachmentsUnused => 'Ongebruikt';
  @override
  String get attachmentsDuplicates => 'Duplicaten';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Gebruikt in $notes notitie' : 'Gebruikt in $notes notities';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes notitie' : '$notes notities';
  @override
  String get attachmentNotUsed => 'Niet gebruikt';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count ongebruikt bestand, $size'
      : '$count ongebruikte bestanden, $size';
  @override
  String get attachmentsUnusedNone => 'Alle bestanden worden gebruikt';
  @override
  String get attachmentsUnusedWait =>
      'De bibliotheek wordt nog gelezen. Ongebruikte bestanden verschijnen '
      'zodra dat klaar is.';
  @override
  String get attachmentsUnusedBooks =>
      'Boeken, pdf’s en strips staan hier nooit bij.';
  @override
  String get attachmentNoUse => 'Geen gebruik gevonden';
  @override
  String get attachmentsCheckFirst => 'Eerst controleren';
  @override
  String get attachmentsCheckFirstHint =>
      'Er wijst geen link hierheen, maar de naam staat in de tekst van een '
      'notitie.';
  @override
  String attachmentNamedIn(String note) => 'Genoemd in $note';
  @override
  String get attachmentNamedInTrash =>
      'Genoemd in een notitie in de prullenbak';
  @override
  String attachmentsTrashed(int count) =>
      'Naar de prullenbak verplaatst: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? '$count bestand definitief verwijderen ($size)?'
      : '$count bestanden definitief verwijderen ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'De prullenbak staat uit in deze bibliotheek, dus ze zijn niet terug '
      'te halen. Oudere versies van de notities worden niet nagekeken: een '
      'ervan kan ze nog noemen.';
  @override
  String attachmentsKept(int count) =>
      'Gehouden, omdat iets ze gebruikt: $count';
  @override
  String get attachmentsNotSaved =>
      'Een open notitie kon niet worden opgeslagen, dus er is niets '
      'verplaatst.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups groep, $size terug te winnen'
      : '$groups groepen, $size terug te winnen';
  @override
  String get attachmentsDuplicatesHint =>
      'Bestanden van dezelfde grootte worden gelezen en vergeleken.';
  @override
  String get attachmentsDuplicatesFind => 'Duplicaten zoeken';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Bestanden lezen: $done van $total';
  @override
  String get attachmentsDuplicatesNone => 'Geen enkel bestand is dubbel';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count identieke bestanden, elk $size';
  @override
  String get attachmentKeepOne => 'Eén houden';
  @override
  String get attachmentsKeepOneHint =>
      'De notities die de andere kopieën gebruiken, verwijzen voortaan naar '
      'de kopie die je houdt. De andere gaan naar de prullenbak.';
  @override
  String get attachmentsStayTitle => 'Sommige kopieën blijven';
  @override
  String get attachmentUsedElsewhere => 'Gebruikt buiten de notities';
  @override
  String get attachmentNameUnsure => 'Naar de naam kan niet worden gezocht';
  @override
  String get attachmentsUnusedUnread =>
      'Niet alle bestanden konden worden gelezen, dus het is niet te zeggen '
      'welke ongebruikt zijn. Er is niets verplaatst.';
  @override
  String attachmentFrees(String size) => 'Maakt $size vrij';
  @override
  String get attachmentStayLink =>
      'Een link naar het bestand kon niet worden gewijzigd';
  @override
  String get attachmentStayNamed => 'De naam staat nog in een tekst';
  @override
  String get attachmentStayChanged => 'Het is niet meer hetzelfde bestand';
  @override
  String get attachmentStayFile => 'Het bestand kon niet worden verplaatst';
  @override
  String attachmentsUndoLeft(int count) => 'Niet teruggezet: $count';
  @override
  String attachmentsUnread(int count) => 'Niet leesbaar: $count';

  @override
  String get renameRulesTitle => 'Hernoemen met regels';

  @override
  String get renameRulesHint =>
      'De regels worden van boven naar beneden toegepast.';

  @override
  String get renameRulesRecipe => 'Recept';

  @override
  String get renameRulesRecipeDateFirst => 'Datum vooraan';

  @override
  String get renameRulesRecipeNumbered => 'Op volgorde genummerd';

  @override
  String get renameRulesRecipeAuthorFirst => 'Auteur vooraan';

  @override
  String get renameRulesRecipeNone => 'Geen regels';

  @override
  String get renameRulesRecipeSave => 'Opslaan als recept';

  @override
  String get renameRulesRecipeDelete => 'Recept verwijderen';

  @override
  String get renameRulesRuleClean => 'Opschonen';

  @override
  String get renameRulesRuleDate => 'Datum';

  @override
  String get renameRulesRuleCase => 'Hoofdletters';

  @override
  String get renameRulesRuleNumber => 'Nummering';

  @override
  String get renameRulesCleanUnderscores => 'Underscores naar spaties';

  @override
  String get renameRulesCleanSpaces => 'Overbodige spaties';

  @override
  String get renameRulesCleanCopies => 'De “(1)” van kopieën';

  @override
  String get renameRulesCleanAccents => 'Accenten';

  @override
  String get renameRulesDateFormat => 'Zo schrijven';

  @override
  String get renameRulesDateNone => 'Weghalen';

  @override
  String get renameRulesPlace => 'Waar';

  @override
  String get renameRulesPlaceStart => 'Aan het begin';

  @override
  String get renameRulesPlaceEnd => 'Aan het eind';

  @override
  String get renameRulesPlaceStay => 'Waar hij staat';

  @override
  String get renameRulesCaseSentence => 'Eerste letter hoofdletter';

  @override
  String get renameRulesCaseTitle => 'Elk Woord Hoofdletter';

  @override
  String get renameRulesCaseLower => 'alles kleine letters';

  @override
  String get renameRulesCaseUpper => 'ALLES HOOFDLETTERS';

  @override
  String get renameRulesFindBroken =>
      'De expressie is niet compleet: de regel wacht.';

  @override
  String get renameRulesTooSlow => 'De expressie duurt te lang: pas haar aan.';

  @override
  String get renameRulesNumberFrom => 'Beginnen bij';

  @override
  String get renameRulesNumberDigits => 'Cijfers';

  @override
  String get renameRulesTwins =>
      'Als twee bestanden dezelfde naam zouden krijgen';

  @override
  String get renameRulesTwinsNumber => '2, 3… toevoegen';

  @override
  String get renameRulesTwinsLeave => 'Oude naam houden';

  @override
  String get renameRulesTwinNumbered => 'Naam bezet: genummerd';

  @override
  String get renameRulesTwinLeft => 'Naam bezet: blijft zo';

  @override
  String renameRulesLinksFollow(int count) => 'Links die meegaan: $count';

  @override
  String get renameRulesNothing => 'Geen naam verandert';

  @override
  String renameRulesDone(int count) => 'Hernoemd: $count';

  @override
  String get renameRulesUndoAll => 'Alles ongedaan maken';

  @override
  String get renameRulesUndone => 'De namen zijn weer als voorheen.';

  @override
  String get renameRulesRules => 'Regels';

  @override
  String get renameRulesExample => 'Naar een voorbeeld';

  @override
  String get renameRulesExampleHint =>
      'Schrijf een naam zoals je hem wilt: Niman vindt de regels die hem '
      'geven.';

  @override
  String get renameRulesExampleAnother => 'Nog een voorbeeld';

  @override
  String get renameRulesExampleFound => 'Gevonden regels';

  @override
  String get renameRulesExampleNone =>
      'Geen regel geeft deze naam: hij geldt alleen voor dit bestand.';

  @override
  String get renameRulesExampleEdit => 'Regels bewerken';

  @override
  String get renameRulesEmpty =>
      'Geen regel: kies een recept of voeg er een toe.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-server';
  @override
  String get srvPreview =>
      'De Niman-server is nieuw: hij werkt, maar wordt nog uitgeprobeerd. Je '
      'bestanden blijven zoals altijd op elk apparaat; bewaar er een back-up '
      'van.';
  @override
  String get srvAddress => 'Adres of link';
  @override
  String get srvAddressAbout =>
      'Het adres van je eigen server, of een link die je hebt gekregen: een '
      'uitnodiging, of een link van een ander apparaat van jou.';
  @override
  String get srvContinue => 'Doorgaan';
  @override
  String get srvSetupAbout =>
      'Deze server is nieuw. Bij het starten toonde hij een instelcode: wie '
      'die invoert, wordt eigenaar van de server.';
  @override
  String get srvSetupCode => 'Instelcode';
  @override
  String get srvYourName => 'Je naam, zoals anderen die zien';
  @override
  String get srvRecoverAbout =>
      'Deze server is al in gebruik. Om met dit apparaat binnen te komen, '
      'maak je een link op een ander apparaat van jou (Synchronisatie, “Je '
      'apparaten”, “Een apparaat toevoegen”) of voer je hier je herstelcode '
      'in.';
  @override
  String srvInvited(String from, String title) => '$from deelt “$title” met je';
  @override
  String get srvJoinMerges =>
      'Wat in deze bibliotheek staat en wat op de server staat, wordt één '
      'geheel. Er wordt niets verwijderd: waar een bestand verschilt, kies '
      'jij.';
  @override
  String get srvChooseLibrary => 'Welke bibliotheek';
  @override
  String get srvNewLibrary => 'Deze bibliotheek, nieuw op de server';
  @override
  String srvCopiedLibrary(String path) =>
      'Een kopie van de bibliotheek zoals die was: $path';
  @override
  String get srvRecoveryTitle => 'Herstelcode';
  @override
  String get srvRecoveryBody =>
      'Je notities zijn versleuteld en de server kan ze niet openen. Als je '
      'al je apparaten kwijtraakt, is deze code de enige weg terug. Schrijf '
      'hem op papier; wie hem heeft, kan alles lezen.';
  @override
  String get srvRecoveryKept => 'Ik heb hem opgeschreven';
  @override
  String get srvRecoveryAbout =>
      'De enige weg terug als je al je apparaten kwijtraakt';
  @override
  String get srvRecoveryMissing =>
      'Nog niet opgeschreven: zonder de code ben je met je apparaten ook '
      'kwijt wat op de server staat';
  @override
  String get srvLinkQr => 'De link als QR-code';
  @override
  String get srvRoleOwner => 'Eigenaar';
  @override
  String get srvRoleOwnerAbout =>
      'Leest, schrijft en bepaalt wie er nog meer bij is';
  @override
  String get srvRoleEditor => 'Mag schrijven';
  @override
  String get srvRoleEditorAbout => 'Leest en wijzigt alles';
  @override
  String get srvRoleReader => 'Mag lezen';
  @override
  String get srvRoleReaderAbout => 'Leest, en kan niets wijzigen';
  @override
  String get srvPeople => 'Personen';
  @override
  String srvYou(String name) => '$name (jij)';
  @override
  String get srvThroughLibrary => 'via de bibliotheek';
  @override
  String get srvInvite => 'Iemand uitnodigen';
  @override
  String get srvInviteAbout => 'Een link voor één persoon, drie dagen geldig';
  @override
  String get srvInviteRole => 'Wat mag deze persoon?';
  @override
  String srvInviteTitle(String title) => 'Uitnodiging voor “$title”';
  @override
  String get srvInviteBody =>
      'Stuur deze link naar één persoon: hij werkt één keer, binnen drie '
      'dagen. Die plakt hem in Niman, onder Synchronisatie, Niman-server.';
  @override
  String get srvChangeRole => 'Wijzigen wat deze persoon mag';
  @override
  String srvRemovePersonTitle(String name) => '$name verwijderen?';
  @override
  String get srvRemovePersonBody =>
      'Vanaf nu komt daar niets nieuws meer binnen. Wat al op de apparaten '
      'staat, blijft daar.';
  @override
  String get srvLeave => 'Deze bibliotheek verlaten';
  @override
  String get srvLeaveAbout =>
      'Ze wordt niet meer met dit apparaat gesynchroniseerd. Je bestanden '
      'hier blijven.';
  @override
  String get srvDevices => 'Je apparaten';
  @override
  String get srvDevicesAbout =>
      'Voeg er een toe, of verwijder er een die je kwijt bent';
  @override
  String get srvThisDevice => 'Dit apparaat';
  @override
  String get srvUnnamedDevice => 'Een apparaat zonder naam';
  @override
  String srvSeen(String when) => 'Laatst hier: $when';
  @override
  String get srvAddDevice => 'Een apparaat toevoegen';
  @override
  String get srvAddDeviceAbout =>
      'Een link voor een ander apparaat van jou, een half uur geldig';
  @override
  String get srvAddDeviceBody =>
      'Open Niman op het andere apparaat, onder Synchronisatie, Niman-server, '
      'en plak deze link of richt de camera erop. Hij geeft toegang tot alles '
      'wat je op de server hebt: stuur hem naar niemand.';
  @override
  String get srvRemoveDevice => 'Dit apparaat verwijderen';
  @override
  String get srvRemoveDeviceBody =>
      'Het kan niet meer synchroniseren, en je sleutels worden gewijzigd. Je '
      'krijgt een nieuwe herstelcode: de oude werkt niet meer.';
  @override
  String get srvConnected => 'Verbonden';
  @override
  String get srvNotConnected => 'Niet verbonden';
  @override
  String get srvSharedFolder => 'Gedeelde map';
  @override
  String get srvSharedNote => 'Gedeelde notitie';
  @override
  String get srvShareAction => 'Delen…';
  @override
  String get srvShare => 'Delen';
  @override
  String srvShareTitle(String name) => '“$name” delen?';
  @override
  String get srvShareFolderBody =>
      'De map blijft waar hij is in je bibliotheek, met alles erin. Daarna '
      'nodig je mensen uit, ieder om te lezen of te schrijven.';
  @override
  String get srvShareNoteBody =>
      'De notitie blijft waar ze is in je bibliotheek, en de afbeeldingen '
      'erin gaan mee. Daarna nodig je mensen uit, ieder om te lezen of te '
      'schrijven.';
  @override
  String get srvUnshare => 'Niet meer delen';
  @override
  String get srvUnshareAbout =>
      'Alle anderen verliezen de toegang; wat al op hun apparaten staat, '
      'blijft daar. In je bibliotheek verandert niets.';
  @override
  String get srvPage => 'De pagina van de server';
  @override
  String get srvPageAbout =>
      'Status, statistieken en instellingen van de server, in de browser';
  @override
  String get srvLiveTitle => 'Samen live schrijven';
  @override
  String get srvLiveAbout =>
      'Als een notitie op twee plekken open is, ziet ieder de letters en de '
      'cursor van de ander';
  @override
  String srvLiveWith(String names) => 'Nu hier: $names';
  @override
  String get srvReadOnly => 'Je kunt deze notitie lezen, niet wijzigen';
  @override
  String get srvPlainTitle => 'Leesbare kopie op de server';
  @override
  String get srvPlainAbout =>
      'De server schrijft de bestanden ook in een map, om te openen en er een '
      'back-up van te maken. Wie de server beheert, kan ze lezen.';
  @override
  String get srvPlainOff =>
      'De map wordt van de server verwijderd, en de bibliotheek krijgt een '
      'nieuwe sleutel.';
  @override
  String get srvVersions => 'Op de server';
  @override
  String get srvVersionsAbout => 'Versies van elk apparaat';
  @override
  String get srvDeleted => 'Verwijderd op de server';
  @override
  String get srvDeletedAbout =>
      'Bestanden die op een van de apparaten zijn verwijderd, om terug te '
      'halen';
  @override
  String srvRestored(String path) => 'Hersteld: $path';
  @override
  String get srvEraseBody =>
      'Het bestand en al zijn versies worden van de server verwijderd, en '
      'niemand kan ze terughalen.';
  @override
  String get srvNothing => 'Hier is niets';
  @override
  String get srvErrorOffline => 'De server antwoordt niet.';
  @override
  String get srvErrorNoAccount =>
      'De server kent dit apparaat niet, of niet meer.';
  @override
  String get srvErrorLinkGone =>
      'Deze link is al gebruikt of is te oud. Vraag om een andere.';
  @override
  String get srvErrorWrongCode => 'Deze code klopt niet, of niet meer.';
  @override
  String get srvErrorWrongRecovery =>
      'Dit is geen herstelcode van deze server.';
  @override
  String get srvErrorAlreadySetUp => 'Deze server heeft al een eigenaar.';
  @override
  String get srvErrorAlreadyIn => 'Je bent er al bij.';
  @override
  String get srvErrorLastOwner =>
      'Er moet minstens één eigenaar zijn. Maak eerst iemand anders eigenaar.';
  @override
  String get srvErrorCreating =>
      'Op deze server mag alleen de eigenaar bibliotheken toevoegen. Vraag om '
      'een uitnodiging.';
  @override
  String get srvErrorFull =>
      'De bibliotheek heeft geen ruimte meer op de server.';
  @override
  String get srvErrorSharedAlready =>
      'Iets erin wordt al gedeeld. Stop daar eerst mee.';
  @override
  String get srvErrorRights => 'Dat mag je hier niet doen.';
  @override
  String get srvErrorVersion =>
      'De versies van de app en de server liggen te ver uit elkaar. Werk de '
      'oudste bij.';
  @override
  String get srvErrorNotAServer => 'Op dit adres is geen Niman-server.';
  @override
  String srvErrorOther(String why) => 'Het is niet gelukt: $why';
  @override
  String get sealTitle => 'Versleuteling op dit apparaat';
  @override
  String get sealAbout =>
      'De bestanden van deze bibliotheek zijn op dit apparaat versleuteld, en '
      'alleen Niman opent ze, met een wachtwoord.';
  @override
  String get sealAboutOthers =>
      'Andere programma’s kunnen ze hier niet meer openen, en de namen van '
      'bestanden en mappen blijven leesbaar. Je andere apparaten en de server '
      'veranderen niet.';
  @override
  String get sealAboutForget =>
      'Zonder het wachtwoord kan niemand deze bestanden nog openen. Schrijf '
      'het op.';
  @override
  String get sealAboutLess =>
      'Widgets tonen niets van deze bibliotheek, en herinneringen zeggen niet '
      'waar ze over gaan.';
  @override
  String get sealAgain => 'Het wachtwoord nog een keer';
  @override
  String get sealDiffer => 'De twee wachtwoorden zijn niet gelijk.';
  @override
  String get sealShort => 'Gebruik minstens 8 tekens.';
  @override
  String get sealWrong => 'Dit is niet het wachtwoord.';
  @override
  String get sealKeep => 'Op dit apparaat openen zonder te vragen';
  @override
  String get sealKeepAbout =>
      'Het systeem bewaart de sleutel. Wie dit apparaat kan gebruiken, kan de '
      'bibliotheek openen.';
  @override
  String get sealStart => 'De bibliotheek versleutelen';
  @override
  String get sealWorking => 'De bestanden worden versleuteld';
  @override
  String get sealOpening => 'De versleuteling wordt verwijderd';
  @override
  String get sealWait =>
      'Laat Niman open. Als het wordt onderbroken, gaat er niets verloren: '
      'het gaat verder als de bibliotheek weer wordt geopend.';
  @override
  String sealProgress(String done, String all) => '$done van $all bestanden';
  @override
  String get sealDone => 'De bibliotheek is versleuteld.';
  @override
  String get sealUndone => 'De bibliotheek is niet meer versleuteld.';
  @override
  String sealLeft(String files) =>
      'Deze bestanden konden niet worden gewijzigd en zijn zoals ze waren: '
      '$files';
  @override
  String sealAsk(String name) => '“$name” is versleuteld';
  @override
  String get sealOthers => 'Andere bibliotheken';
  @override
  String get sealLock => 'Nu vergrendelen';
  @override
  String get sealLockAbout =>
      'Sluit de bibliotheek, en vraagt de volgende keer om het wachtwoord';
  @override
  String get sealChange => 'Het wachtwoord wijzigen';
  @override
  String get sealNew => 'Nieuw wachtwoord';
  @override
  String get sealChanged => 'Het wachtwoord is gewijzigd.';
  @override
  String get sealStop => 'De versleuteling verwijderen';
  @override
  String get sealStopAbout =>
      'Wie dit apparaat kan gebruiken, kan de bestanden weer lezen.';
  @override
  String get sealReminder => 'Een herinnering';
  @override
  String get sealReminderAbout => 'Open Niman om haar te lezen.';
  @override
  String get sealCopied =>
      'Dit is een leesbare kopie: wat je erin wijzigt, komt niet terug in de '
      'bibliotheek.';
  @override
  String srvOutside(String files) =>
      'De notities erin tonen bestanden die er niet in staan: $files. De '
      'mensen met wie je hem deelt, zouden ze niet zien.';
  @override
  String get srvBringIn => 'Erin verplaatsen en delen';
  @override
  String get srvShareWithout => 'Delen zonder';
  @override
  String srvMoveIn(String folder) =>
      '‘$folder’ is gedeeld: iedereen erin ziet wat je ernaartoe verplaatst.';
  @override
  String srvMoveOut(String folder) =>
      '‘$folder’ is gedeeld: wat je eruit haalt, verdwijnt voor de mensen met '
      'wie je hem deelt.';
  // End of the sync server.
}
