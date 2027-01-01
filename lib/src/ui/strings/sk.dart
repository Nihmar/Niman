// The Slovak strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class SlovakStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'január',
    'február',
    'marec',
    'apríl',
    'máj',
    'jún',
    'júl',
    'august',
    'september',
    'október',
    'november',
    'december',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mar',
    'apr',
    'máj',
    'jún',
    'júl',
    'aug',
    'sep',
    'okt',
    'nov',
    'dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'pondelok',
    'utorok',
    'streda',
    'štvrtok',
    'piatok',
    'sobota',
    'nedeľa',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'po',
    'ut',
    'st',
    'št',
    'pi',
    'so',
    'ne',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Kôš';
  @override
  String get trashOpenTitle => 'Otvoriť kôš';
  @override
  String get trashUseTitle => 'Používať kôš';
  @override
  String get trashSubtitle => 'Keď je vypnuté, vymazanie je trvalé';
  @override
  String get trashAutoEmptyTitle => 'Automatické vyprázdnenie koša';
  @override
  String get trashAutoEmptySubtitle =>
      'Staršie zmazané položky zmiznú natrvalo pri otvorení knižnice';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nikdy'
      : switch (days) {
          1 => '1 deň',
          >= 2 && <= 4 => '$days dni',
          _ => '$days dní',
        };
  @override
  String get debugLogsTitle => 'Diagnostické záznamy';
  @override
  String get debugLogsSubtitle =>
      'Ukladá udalosti aplikácie do pamäťového bufferu';
  @override
  String get lineNumbersTitle => 'Čísla riadkov';
  @override
  String get lineNumbersSubtitle =>
      'Zobraziť stĺpec čísel riadkov v editori poznámky';
  @override
  String get readableLineLengthTitle => 'Čitateľná dĺžka riadka';
  @override
  String get readableLineLengthSubtitle =>
      'Držať text poznámky vo vycentrovanom stĺpci namiesto celej šírky okna';
  @override
  String get noteColumnWidthTitle => 'Šírka stĺpca';
  @override
  String get noteColumnWidthSubtitle =>
      'Aký široký je stĺpec poznámky; 100% je predvolená';
  @override
  String get keyboardOnOpenTitle => 'Klávesnica pri otvorení';
  @override
  String get keyboardOnOpenSubtitle =>
      'Zobrazí klávesnicu hneď po otvorení poznámky. Keď je vypnuté, až pri '
      'prvom dotyku.';
  @override
  String get editorKindSource => 'Markdown zdroj';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Text so svojimi značkami, napríklad # a **';
  @override
  String get editorKindWysiwygSubtitle => 'Formátovaný text, upravovaný priamo';
  @override
  String get editorKindLastOn => 'Aspoň jeden editor musí zostať zapnutý';
  @override
  String get settingsFolderToCreate => 'na vytvorenie';
  @override
  String get settingsFolderOnUse =>
      'Chýbajúci priečinok sa vytvorí, keď bude prvýkrát potrebný.';
  @override
  String get settingsFolderIsFile => 'Existuje súbor s týmto názvom';
  @override
  String get settingsFolderUnreadable => 'Nedá sa prečítať';
  @override
  String get settingsSearchHint => 'Hľadať v nastaveniach';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 nájdené nastavenie' : '$count nájdených nastavení';
  @override
  String get settingsSearchNothing =>
      'Žiadne nastavenie sa tak nevolá. Skúste kratšie slovo alebo otvorte:';
  @override
  String get settingsSearchFeaturesHint => 'Všetko, čo sa dá zapnúť';
  @override
  String get settingsWordsThemes =>
      'tmavý, svetlý, tmavý režim, noc, farby, vzhľad';
  @override
  String get settingsWordsTextSize =>
      'veľký text, malý text, zväčšenie, lupa, väčšie písmo';
  @override
  String get settingsWordsSpelling =>
      'pravopis, preklepy, chyby, červené podčiarknutie, korektor';
  @override
  String get settingsWordsSync =>
      'záloha, zálohovanie, cloud, heslo, účet, ďalšie zariadenia';
  @override
  String get settingsWordsShortcuts =>
      'klávesy, kombinácie klávesov, klávesnica';
  @override
  String get settingsWordsFolders =>
      'cesta, umiestnenie, kam sa ukladajú súbory';
  @override
  String get settingsWordsClock => 'hodiny, hodina';
  @override
  String get settingsWordsTray =>
      'minimalizovať, pozadie, ikona, tlačidlo zavrieť';
  @override
  String get settingsWordsFeatures =>
      'predvoľba, zapnúť, vypnúť, skryť, zjednodušiť';
  @override
  String get settingsWordsAbout =>
      'o aplikácii, verzia, informácie, pomoc, nahlásiť problém';
  @override
  String get settingsWordsProperties => 'metadáta, hlavička, polia';
  @override
  String get settingsWordsOcr => 'skenovať, fotka, text z obrázkov';
  @override
  String get settingsWordsTranscription =>
      'hlas, diktovanie, reč na text, nahrávka';
  @override
  String get settingsWordsTrash =>
      'obnoviť, vymazané poznámky, staré verzie, vrátiť';
  @override
  String get settingsWordsReminders => 'oznámenia, upozornenia, budík';
  @override
  String get settingsWordsNavigation =>
      'dolná lišta, karty, ponuka, úvodná stránka';
  @override
  String get settingsWordsStudy =>
      'kartičky, rozložené opakovanie, balíčky, opakovanie';
  @override
  String get settingsWordsIndex =>
      'opraviť, chýbajúce poznámky, hľadanie nič nenájde';
  @override
  String get settingsWordsDictionaries =>
      'význam, definícia, vyhľadať slovo, slovná zásoba';
  @override
  String get settingsToggleOn => 'Zapnuté';
  @override
  String get settingsToggleOff => 'Vypnuté';
  @override
  String settingTurnOnFirst(String setting) => 'Najprv zapnite „$setting”';
  @override
  String get switchToWysiwygTooltip => 'Prepnúť na WYSIWYG editor';
  @override
  String get switchToSourceTooltip => 'Prepnúť na Markdown zdroj';
  @override
  String get switchToSourceLabel => 'Zdroj';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Vzhľad a čítanie';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Vzhľad editora';
  @override
  String get settingsEditorTidy => 'Upratovanie Markdownu';
  @override
  String get settingsSectionReminders => 'Pripomienky';
  @override
  String get keyboardShortcutsTitle => 'Klávesové skratky';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Knižnica $name';
  @override
  String get settingsGroupLibraryHint => 'platí len pre túto knižnicu';
  @override
  String get settingsGroupAppHint => 'platí pre všetky knižnice';
  @override
  String get settingsAreaGeneral => 'Všeobecné';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Jazyk, oblasť upozornení, aktualizácie' : 'Jazyk, aktualizácie';
  @override
  String get settingsAreaHelp => 'Pomocník a info';
  @override
  String get settingsHelpHint =>
      'Príkazy, ťahák k Markdownu, changelog, diagnostika';
  @override
  String get settingsAppearanceHint => 'Text, knihy, komiksy';
  @override
  String get settingsSectionDiagnostics => 'Diagnostika';
  @override
  String get settingsAreaJournal => 'Denník a kalendár';
  @override
  String get settingsJournalHint => 'Záznamy, udalosti, pripomienky';
  @override
  String get settingsAreaIndex => 'Index a hľadanie';
  @override
  String get settingsIndexHint => 'PDF a knihy, oprava indexu';
  @override
  String get settingsSectionSearchMisses => 'Keď hľadanie nenájde poznámku';
  @override
  String get reindexSubtitle =>
      'Znovu načíta poznámky z disku. Skúste najprv toto.';
  @override
  String get rebuildIndexSubtitle => 'Začne od nuly. Poznámok sa to nedotkne.';
  @override
  String get settingsAreaTransfer => 'Import, prevod, export';
  @override
  String get settingsSectionImport => 'Import';
  @override
  String get settingsSectionConvert => 'Prevod';
  @override
  String get settingsSectionCalendars => 'Kalendáre';
  @override
  String get settingsScopeDevice => 'len v tomto zariadení';
  @override
  String get settingsScopeLibrary =>
      'pre túto knižnicu, vo všetkých zariadeniach';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Priečinky a cesty';
  @override
  String get settingsAreaTrashHistory => 'Kôš a kronológia';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Vyžaduje pripojenú fyzickú klávesnicu';
  @override
  String get settingsSectionUpdates => 'Aktualizácie';
  @override
  String get autoUpdateTitle => 'Automatické aktualizácie';
  @override
  String get autoUpdateSubtitle =>
      'Kontroluje GitHub Releases pri spustení a každých 6 hodín';
  @override
  String get checkForUpdatesTitle => 'Skontrolovať aktualizácie';
  @override
  String updateAvailableMessage(Object version) =>
      'K dispozícii je Niman $version';
  @override
  String get updateUpToDate => 'Niman je aktuálny';
  @override
  String get updateNoneFound => 'Zatiaľ sa nenašla žiadna nová verzia';
  @override
  String get updateCheckFailed => 'Kontrola aktualizácií zlyhala';
  @override
  String get updateInstallerStarted => 'Inštalátor spustený';
  @override
  String updateDownloading(Object percent) => 'Sťahuje sa… $percent %';
  @override
  String get updateLater => 'Neskôr';
  @override
  String get updateInstallPermissionTitle => 'Povoľte inštaláciu aktualizácie';
  @override
  String get updateInstallPermissionBody =>
      'Android sa raz opýta, kým Niman môže inštalovať svoje aktualizácie. '
      'Zapnite pre Niman „Povoliť z tohto zdroja“ a vráťte sa: inštalácia '
      'bude pokračovať.';
  @override
  String get updateOpenSettings => 'Otvoriť nastavenia';
  @override
  String get updateInstallerFailed => 'Inštalátor sa nepodarilo otvoriť';
  @override
  String get updateInstallPermissionMissing =>
      'Aktualizáciu nemožno nainštalovať, kým Niman nemá povolenie '
      'inštalovať aplikácie. Stiahnutý súbor sa zachováva: „Stiahnuť“ '
      'ho nainštaluje bez opätovného sťahovania.';
  @override
  String get updateReleasePage => 'Stránka vydania';
  @override
  String get updateTestingBuild =>
      'Testovacie zostavy sa neaktualizujú samy: ďalšiu nainštalujte ručne.';
  @override
  String get updateFromAppStore => 'Niman aktualizuje App Store.';
  @override
  String get updateFromReleasePage =>
      'Na počítači sa Niman neaktualizuje sám: stiahnite novú verziu z '
      'GitHubu a nainštalujte ju rovnako ako túto.';
  @override
  String get settingsSpellCheckTitle => 'Kontrola pravopisu';
  @override
  String get settingsSpellCheckSubtitle =>
      'Podčiarkuje pravopisné chyby počas písania.';
  @override
  String get spellCheckDictionaryTitle => 'Slovník';
  @override
  String get spellCheckDictionarySystem => 'Systémové predvolené';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Výber slovníkov';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Vyberte všetky jazyky, v ktorých je knižnica napísaná. Slovo prejde, '
      'ak ho pozná niektorý z vybraných slovníkov; bez výberu rozhoduje '
      'jazyk systému.';
  @override
  String get spellCheckNoDictionaries =>
      'Na tomto systéme sa nenašli slovníky.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Kontrola pravopisu';
  @override
  String get spellCheckTitle => 'Pravopis';
  @override
  String get spellCheckEmpty => 'Žiadne pravopisné chyby.';
  @override
  String get spellLanguageLabel => 'Jazyk poznámky';
  @override
  String get spellLanguageAuto => 'Jazyky knižnice';
  @override
  String get spellLanguageMissing =>
      'Pre tento jazyk nie je slovník: poznámka sa nekontroluje.';
  @override
  String get spellCheckUnavailable =>
      'hunspell nie je nainštalovaný na tomto systéme.';
  @override
  String get spellCheckNoSuggestions => 'Žiadne návrhy';
  @override
  String spellCheckCount(int count) => '$count na kontrolu';
  @override
  String spellCheckLine(int line) => 'riadok $line';
  @override
  String get addWordToDictionary => 'Pridať do slovníka';
  @override
  String get spellCheckIgnore => 'Ignorovať';

  @override
  String indentWidthValue(int spaces) => '$spaces medzier';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Jas';
  @override
  String get themeBrightnessSubtitle =>
      'Svetlé, tmavé alebo nastavenie zariadenia';
  @override
  String get themeBrightnessSystem => 'Systém';
  @override
  String get themeBrightnessDay => 'Svetlé';
  @override
  String get themeBrightnessNight => 'Tmavé';
  @override
  String get themeTitle => 'Téma';
  @override
  String get themePaletteSystem => 'Systém';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Témy';
  @override
  String get themesInUse => 'Používa sa';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nový motív';
  @override
  String get themeNewName => 'Názov';
  @override
  String get themeNewStartFrom => 'Začať od';
  @override
  String get themeNewRandom => 'Náhodné farby';
  @override
  String get themeNameTaken => 'Motív s týmto názvom už existuje';
  @override
  String themeDeleteBody(String name) =>
      'Odstrániť „$name“? Jeho farby zmiznú navždy.';
  @override
  String get themeDuplicate => 'Duplikovať';
  @override
  String get themeMenuTooltip => 'Akcie motívu';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Upraviť';
  @override
  String get themeEditorTitle => 'Upraviť motív';
  @override
  String get themeEditorChrome => 'Rozhranie';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Zoznamy úloh (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalendár';
  @override
  String get calendarNewEvent => 'Nová udalosť';
  @override
  String get calendarAdd => 'Pridať';
  @override
  String get calendarEndOptional => 'Koniec (voliteľné)';
  @override
  String get calendarRemindMe => 'Pripomenúť';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min pred';
  @override
  String get calendarLinePreview => 'Riadok, ako bude zapísaný';
  @override
  String get calendarAddEvent => 'Pridať udalosť';
  @override
  String get calendarOpenInFile => 'Otvoriť v calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Pripomienka o $time';
  @override
  String get calendarEndsNever => 'Nikdy sa nekončí';
  @override
  String calendarEndsOn(String date) => 'Končí $date';
  @override
  String get calendarSkipAction => 'Preskočiť';
  @override
  String get calendarScopeEditTitle => 'Upraviť opakovanú udalosť';
  @override
  String get calendarScopeDeleteTitle => 'Vymazať opakovanú udalosť';
  @override
  String get calendarScopeThis => 'Táto udalosť';
  @override
  String get calendarScopeFollowing => 'Táto a nasledujúce udalosti';
  @override
  String get calendarScopeAll => 'Všetky udalosti';
  @override
  String get calendarEventDay => 'Deň';
  @override
  String get journalCalendarTitle => 'Kalendár';
  @override
  String get journalCalendarNewTabTitle => 'Otvárať záznamy na novej karte';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Záznam otvorený z kalendára dostane vlastnú kartu, namiesto toho, '
      'aby nahradil otvorenú poznámku. V telefóne zostávajú všetky '
      'poznámky otvorené tak či tak.';
  @override
  String get journalEventTimesTitle => 'Časy udalostí';
  @override
  String get journalEventTimesSubtitle =>
      'Ako sú zapísané v súbore alebo ako hodiny vo vašom pásme';
  @override
  String get journalEventTimesWritten => 'Ako sú zapísané';
  @override
  String get journalEventTimesClock => 'Hodiny';
  @override
  String get themeEditorRolesHint =>
      'Každá farba sa volá ako v exportovanom súbore';
  @override
  String get themeEditorDiscardTitle => 'Zahodiť zmeny';
  @override
  String get themeEditorDiscardBody => 'Farby, ktoré ste zmenili, sa neuložia';
  @override
  String get themeEditorDiscard => 'Zahodiť';
  @override
  String get themeEditorBadColor => 'Použite #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportovať';
  @override
  String themeExportDone(String where) => 'Motív exportovaný do $where';
  @override
  String themeFileFailed(String error) =>
      'Motív sa nepodarilo preniesť: $error';
  @override
  String get themeImport => 'Importovať';
  @override
  String get themeImportInvalid => 'Tento súbor nie je motív Niman';
  @override
  String themeImportVersion(int version) =>
      'Tento motív je z novšieho Nimanu (verzia $version)';
  @override
  String themeImportBadRole(String role) => 'Súbor neuvádza farbu pre „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Veľkosť textu rozhrania';
  @override
  String get uiTextScaleSubtitle =>
      'Strom, záložky a dialógy; nad nastavením systému';
  @override
  String get noteTextScaleTitle => 'Veľkosť textu poznámky';
  @override
  String get noteTextScaleSubtitle => 'Editor a náhľad sú vždy v súlade';
  @override
  String get sourceFontTitle => 'Písmo editora zdrojového textu';
  @override
  String get sourceFontSubtitle =>
      'Písmo, ktorým je vysadené okno so zdrojovým textom; náhľad si drží '
      'písmo poznámky';
  @override
  String get sourceFontMonospace => 'Neproporcionálne';
  @override
  String get sourceFontSansSerif => 'Bez pätiek';
  @override
  String get sourceFontSerif => 'S pätkami';
  @override
  String get epubLookTitle => 'Vzhľad kníh';
  @override
  String get epubLookSubtitle =>
      'Motív, písmo a veľkosť textu kníh EPUB, oddelene od poznámok';
  @override
  String get epubSameAsApp => 'Ako aplikácia';
  @override
  String get epubFontTitle => 'Písmo';
  @override
  String get epubFontSerif => 'Pätkové';
  @override
  String get epubFontSans => 'Bezpätkové';
  @override
  String get epubFontMono => 'Neproporcionálne';
  @override
  String get epubTextSizeTitle => 'Veľkosť textu';
  @override
  String get epubScopeThis => 'Táto kniha';
  @override
  String get epubScopeAll => 'Všetky knihy';
  @override
  String get epubScopeThisHint => 'Zmeny tu platia len pre túto knihu';
  @override
  String get epubScopeAllHint => 'Pre knihy bez vlastných volieb';
  @override
  String get epubUseSharedLook => 'Použiť hodnoty všetkých kníh';
  @override
  String get epubThemeForAll => 'Táto karta platí pre všetky knihy';
  @override
  String get epubTwoPagesTitle => 'Dve strany na širokej obrazovke';
  @override
  String get epubHyphenateTitle => 'Delenie slov';
  @override
  String get epubHyphenateMissing => 'Nie je pre jazyk tejto knihy';
  @override
  String get epubIndentTitle => 'Odsadenie prvého riadka';
  @override
  String get epubWeightTitle => 'Hrúbka textu';
  @override
  String get epubWeightOnlyLiterata => 'Len s písmom Literata';
  @override
  String get epubTabText => 'Text';
  @override
  String get epubTabParagraphs => 'Odseky';
  @override
  String get epubTabPage => 'Strana';
  @override
  String get epubLetterSpacingTitle => 'Medzery medzi písmenami';
  @override
  String get epubWordSpacingTitle => 'Medzery medzi slovami';
  @override
  String get epubLineSpacingTitle => 'Riadkovanie';
  @override
  String get epubParagraphSpacingTitle => 'Medzery medzi odsekmi';
  @override
  String get epubMarginTitle => 'Okraje';
  @override
  String get epubColumnAsNotes => 'Ako poznámky';
  @override
  String get epubJustifyTitle => 'Zarovnanie do bloku';
  @override
  String get epubSpacingNone => 'Žiadne';
  @override
  String get epubResetTab => 'Obnoviť túto kartu';
  @override
  String get epubColumnFull => 'Text už vypĺňa obrazovku';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % knihy · kapitola $chapter z $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kapitola ≈ $chapter · Kniha ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Zobraziť postup v knihe';
  @override
  String get epubProgressShowTime => 'Zobraziť zostávajúci čas';
  @override
  String get epubProgressShowChapter => 'Zobraziť postup v kapitole';
  @override
  String get epubMoreTooltip => 'Ďalšie pre túto knihu';

  @override
  String get epubEditAction => 'Upraviť text';

  @override
  String get epubEditFromHere => 'Upraviť odtiaľto';

  @override
  String get epubEditPreviousChapter => 'Predchádzajúca kapitola';

  @override
  String get epubEditNextChapter => 'Ďalšia kapitola';

  @override
  String get epubEditChecking =>
      'Kontroluje sa, či sa táto kniha dá upravovať…';

  @override
  String get epubEditNeedsLibrary =>
      'Pridajte knihu do knižnice, aby ste ju mohli upravovať.';

  @override
  String get epubEditProtected =>
      'Táto kniha je chránená (DRM): nedá sa upravovať.';

  @override
  String get epubEditSigned =>
      'Táto kniha je podpísaná vydavateľom: zmena by podpis porušila.';

  @override
  String get epubEditUnsupportedZip =>
      'Súbor tejto knihy je zostavený tak, že ho nemožno bezpečne prepísať.';

  @override
  String get epubEditNotABook => 'Tento súbor nie je kniha vo formáte EPUB.';

  @override
  String get epubEditUnreadable =>
      'Túto knihu sa nepodarilo prečítať, aby sa dala skontrolovať.';

  @override
  String epubEditLocked(String reason) => 'Iba na čítanie: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Túto kapitolu nemožno upravovať: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Žiadne zmeny'
      : count == 1
      ? '$count zmenený odsek'
      : count >= 2 && count <= 4
      ? '$count zmenené odseky'
      : '$count zmenených odsekov';

  @override
  String get epubEditDraftKept => 'Koncept uložený v tomto zariadení';

  @override
  String epubEditStrip(int count) => count == 1
      ? 'Na uloženie: $count odsek'
      : count >= 2 && count <= 4
      ? 'Na uloženie: $count odseky'
      : 'Na uloženie: $count odsekov';

  @override
  String get epubEditStripMerged =>
      'Kniha sa zmenila po tom, čo ste napísali tieto zmeny. Použili sa znova '
      'tam, kde je text rovnaký.';

  @override
  String get epubEditContinue => 'Pokračovať v úpravách';

  @override
  String get epubEditDiscard => 'Zahodiť';

  @override
  String get epubEditDiscardTitle => 'Zahodiť zmeny?';

  @override
  String get epubEditDiscardBody =>
      'Neuložené zmeny v tejto knihe sa stratia. Nedá sa to vrátiť späť.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? 'Do zmenenej knihy sa nepodarilo umiestniť $count váš odsek'
      : count >= 2 && count <= 4
      ? 'Do zmenenej knihy sa nepodarilo umiestniť $count vaše odseky'
      : 'Do zmenenej knihy sa nepodarilo umiestniť $count vašich odsekov';

  @override
  String get epubEditShow => 'Zobraziť';

  @override
  String get epubEditUnplacedTitle => 'Odseky, ktoré sa nepodarilo umiestniť';

  @override
  String get epubEditUnplacedBody =>
      'Kniha sa zmenila po tom, čo ste ich napísali. Ostávajú tu, kým ich '
      'nedáte na správne miesto alebo ich nezavriete.';

  @override
  String get epubEditCopy => 'Kopírovať';

  @override
  String get epubEditDismiss => 'Odhodiť';

  @override
  String get epubEditBookChanged =>
      'Kniha sa na disku zmenila od jej otvorenia. Číta sa znova.';

  @override
  String get epubEditLoadFailed =>
      'Túto kapitolu sa nepodarilo otvoriť na úpravy.';

  @override
  String epubEditEditorLabel(String chapter) => 'Úpravy: $chapter';

  @override
  String get epubEditLineBreak => 'Zalomenie riadka v odseku';

  @override
  String get epubEditNewParagraph => 'Nový odsek';

  @override
  String get epubEditLeaveTitle => 'Odísť s neuloženými zmenami?';

  @override
  String get epubEditLeaveBody =>
      'Vaše zmeny ešte nie sú uložené v knihe. Ponechajte ich ako koncept v '
      'tomto zariadení a pokračujte neskôr, alebo ich zahoďte: nedá sa to '
      'vrátiť späť.';

  @override
  String get epubEditLeaveKeep => 'Ponechať koncept a odísť';

  @override
  String get epubEditPreviousChange => 'Predchádzajúca zmena';

  @override
  String get epubEditNextChange => 'Ďalšia zmena';

  @override
  String get epubEditNoChangeToShow =>
      'V texte nie je čo ukázať: zostávajúce zmeny sú odseky, ktoré ste '
      'odstránili.';

  @override
  String get epubEditReadTooltip =>
      'Späť na čítanie. Vaše zmeny zostanú ako koncept v tomto zariadení.';

  @override
  String get epubEditSaveTooltip =>
      'Skontrolujte zmeny a potom ich uložte do knihy';

  @override
  String get epubEditCancelTooltip =>
      'Opustiť editor. Ak sú tu zmeny, sami rozhodnete, čo sa s nimi stane.';

  @override
  String get epubReplaceTitle => 'Nahradiť v knihe';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Výsledky: $hits · kapitoly: $chapters';

  @override
  String epubReplaceChosen(int count) => 'vybrané: $count';

  @override
  String get epubReplaceChooseAll => 'Vybrať všetky výsledky';

  @override
  String get epubReplaceScope =>
      'Prehľadávajú sa nadpisy, odseky, položky zoznamov, citáty a poznámky '
      'pod čiarou; tabuľky a kód nie.';

  @override
  String epubReplaceButton(int count) => 'Nahradiť vybrané ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ sa zmení na „$after“';

  @override
  String epubReplaceDone(int count) => 'Nahradené: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nenahradené: $count';

  @override
  String get epubReplaceWhyLocked => 'v texte, ktorý sa nedá upraviť';

  @override
  String get epubReplaceWhyChanged => 'text sa medzitým zmenil';

  @override
  String get epubReplaceWhyEmpties => 'z odseku by nič nezostalo';

  @override
  String get epubReplaceWhyLink => 'odkaz by zostal bez textu';

  @override
  String get epubReplaceWhyUnwritable => 'slová sa tam nedajú zapísať';

  @override
  String get epubReplaceWhyUnopened => 'kapitolu sa nepodarilo otvoriť';

  @override
  String get epubLockBytes => 'jeho text sa nedá zapísať späť bajt po bajte';

  @override
  String get epubLockNotXml => 'kapitola nie je správne utvorená';

  @override
  String get epubLockNoBody => 'kapitola nemá telo';

  @override
  String get epubLockNotTraced => 'nepodarilo sa nájsť jeho miesto v knihe';

  @override
  String get epubLockSeveralElements => 'skladá sa z viacerých prvkov knihy';

  @override
  String get epubLockMergedCells => 'tabuľka so zlúčenými bunkami';

  @override
  String get epubLockNestedTable => 'tabuľka v tabuľke';

  @override
  String get epubLockUnevenRows =>
      'tabuľka, ktorej riadky majú rôzny počet buniek';

  @override
  String get epubLockSvg => 'vektorová kresba';

  @override
  String get epubLockFormula => 'vzorec';

  @override
  String get epubLockForeign => 'obsahuje prvok, ktorý text nemôže zachovať';

  @override
  String get epubLockMissingPicture => 'obrázok, ktorý kniha nemá';

  @override
  String get epubLockCode => 'kód';

  @override
  String get epubLockTerm => 'pojem zo zoznamu definícií';

  @override
  String get epubLockCallout => 'rámček s poznámkou alebo diagram';

  @override
  String get epubLockTextAfterList => 'slová za vnoreným zoznamom';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'blok HTML';

  @override
  String get epubLockLinkDefinition => 'definícia odkazu';

  @override
  String get epubLockColumns => 'stĺpce';

  @override
  String get epubLockAppBlock => 'blok, ktorý kniha nemôže obsahovať';

  @override
  String get epubLockContents => 'obsah knihy';

  @override
  String epubFailNotStorable(String what) => 'Kniha toto nemôže uložiť: $what.';

  @override
  String get epubFailNoteAdded =>
      'Poznámku pod čiarou nemožno pridať: poznámky pod čiarou kapitoly '
      'patria knihe.';

  @override
  String get epubFailNoteStillCited =>
      'Text poznámky pod čiarou bol odstránený, hoci ju kapitola stále cituje.';

  @override
  String get epubFailDanglingNote =>
      'Existuje odkaz na poznámku pod čiarou, ktorá neexistuje.';

  @override
  String get epubFailTableColumns =>
      'Stĺpce tabuľky nemožno pridávať ani odoberať.';

  @override
  String get epubFailTableAlignment =>
      'Stĺpcom tabuľky nemožno nastaviť zarovnanie.';

  @override
  String get epubFailTaskBox =>
      'Zaškrtávacie políčko nemožno pridať k položke zoznamu ani z nej '
      'odobrať.';

  @override
  String get epubFailKindChange => 'Blok nemožno zmeniť na tento druh bloku.';

  @override
  String get epubFailNoPlace => 'V kapitole nie je pre tento blok miesto.';

  @override
  String get epubFailFormatting => 'Formátovanie tohto odseku nemožno zmeniť.';

  @override
  String get epubFailRunsMerge =>
      'Odstránením by sa text po oboch stranách spojil do jedného odseku.';

  @override
  String get epubFailItemShape =>
      'Položka zoznamu alebo poznámka pod čiarou môže obsahovať iba jeden '
      'blok.';

  @override
  String get epubFailEmptyChapter => 'V kapitole by nezostal žiadny text.';

  @override
  String get epubFailUnreadable =>
      'Blok knihy sa nepodarilo bezpečne prečítať.';

  @override
  String get epubFailMismatch =>
      'Kapitola by sa neprečítala späť tak, ako bola napísaná.';

  @override
  String get epubFailMalformed => 'Kapitola by nebola správne utvorená.';

  @override
  String get epubEditElsewhere => 'Táto kniha sa upravuje na inom mieste.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? 'V „$book“ zmenené: $count odsek'
      : count >= 2 && count <= 4
      ? 'V „$book“ zmenené: $count odseky'
      : 'V „$book“ zmenené: $count odsekov';

  @override
  String get epubReviewWorking => 'Čítajú sa vaše zmeny…';

  @override
  String get epubReviewKindChanged => 'Zmenené';

  @override
  String get epubReviewKindReformatted => 'Zmenené formátovanie';

  @override
  String get epubReviewKindAdded => 'Pridané';

  @override
  String get epubReviewKindRemoved => 'Odstránené';

  @override
  String get epubReviewKindMoved => 'Presunuté';

  @override
  String get epubReviewBefore => 'Pred';

  @override
  String get epubReviewAfter => 'Po';

  @override
  String get epubReviewUndo => 'Vrátiť túto zmenu';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? 'Aktualizuje sa $count značka vo vašich poznámkach'
      : count >= 2 && count <= 4
      ? 'Aktualizujú sa $count značky vo vašich poznámkach'
      : 'Aktualizuje sa $count značiek vo vašich poznámkach';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '$count značka zostáva vo svojej poznámke a v knihe pre ňu už nie je '
            'miesto'
      : count >= 2 && count <= 4
      ? '$count značky zostávajú vo svojich poznámkach a v knihe pre ne už '
            'nie je miesto'
      : '$count značiek zostáva vo svojich poznámkach a v knihe pre ne už nie '
            'je miesto';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '$count zvýraznenie sleduje text'
      : count >= 2 && count <= 4
      ? '$count zvýraznenia sledujú text'
      : '$count zvýraznení sleduje text';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '$count anotácia sleduje text'
      : count >= 2 && count <= 4
      ? '$count anotácie sledujú text'
      : '$count anotácií sleduje text';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '$count záložka sleduje text'
      : count >= 2 && count <= 4
      ? '$count záložky sledujú text'
      : '$count záložiek sleduje text';

  @override
  String epubReviewLinks(int count) => count == 1
      ? 'Aktualizuje sa $count odkaz na túto knihu'
      : count >= 2 && count <= 4
      ? 'Aktualizujú sa $count odkazy na túto knihu'
      : 'Aktualizuje sa $count odkazov na túto knihu';

  @override
  String epubReviewLost(int count) => count == 1
      ? '$count pasáž už nemá v knihe miesto. Jej zvýraznenie zostáva v '
            'poznámke.'
      : count >= 2 && count <= 4
      ? '$count pasáže už nemajú v knihe miesto. Ich zvýraznenia zostávajú v '
            'poznámkach.'
      : '$count pasáží už nemá v knihe miesto. Ich zvýraznenia zostávajú v '
            'poznámkach.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '$count citácia, ktorú ste zmenili v poznámkach, zostáva tak, ako je.'
      : count >= 2 && count <= 4
      ? '$count citácie, ktoré ste zmenili v poznámkach, zostávajú tak, ako sú.'
      : '$count citácií, ktoré ste zmenili v poznámkach, zostáva tak, ako sú.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '$count poznámku sa nepodarilo prečítať. Pri uložení sa to skúsi znova.'
      : count >= 2 && count <= 4
      ? '$count poznámky sa nepodarilo prečítať. Pri uložení sa to skúsi znova.'
      : '$count poznámok sa nepodarilo prečítať. Pri uložení sa to skúsi '
            'znova.';

  @override
  String get epubReviewTrash =>
      'Kniha v pôvodnej podobe sa presunie do koša, odkiaľ ju môžete obnoviť.';

  @override
  String epubReviewSyncSize(String size) =>
      'Synchronizácia odošle celý súbor znova ($size).';

  @override
  String get epubReviewNoTrash =>
      'Kôš je vypnutý: k pôvodnej podobe knihy sa nedá vrátiť.';

  @override
  String get epubReviewNoTrashConfirm => 'Uložiť bez cesty späť';

  @override
  String get epubReviewCannot => 'Tento odsek sa nedá zapísať';

  @override
  String get epubReviewGoTo => 'Prejsť na odsek';

  @override
  String get epubReviewSave => 'Uložiť do knihy';

  @override
  String get epubReviewDiscardAll => 'Zahodiť všetko';

  @override
  String get epubReviewKeepWriting => 'Písať ďalej';

  @override
  String get epubCoverMenu => 'Nastaviť obálku…';

  @override
  String get epubCoverTitle => 'Nastaviť obálku';

  @override
  String get epubCoverCurrent => 'Súčasná obálka';

  @override
  String get epubCoverNew => 'Nová obálka';

  @override
  String get epubCoverChoose => 'Vybrať obrázok…';

  @override
  String get epubCoverFromLibrary => 'Z knižnice…';

  @override
  String get epubCoverPaste => 'Vložiť obrázok';

  @override
  String get epubCoverLink => 'Adresa obrázka';

  @override
  String get epubCoverClipboardEmpty => 'V schránke nie je žiadny obrázok.';

  @override
  String get epubCoverNotAPicture =>
      'Toto nie je obrázok, ktorý Niman dokáže prečítať.';

  @override
  String get epubCoverTooLarge => 'Tento obrázok je príliš veľký.';

  @override
  String get epubRewriteUnsaved =>
      'Táto kniha sa práve upravuje alebo má neuložené zmeny. Uložte ich '
      'alebo zahoďte a potom to skúste znova.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Kniha sa medzitým na disku zmenila a nič sa nezapísalo. Skúste to '
      'znova.';

  @override
  String get epubCoverSet => 'Obálka nastavená.';

  @override
  String get epubCoverSetTrash =>
      'Obálka nastavená. Kniha v pôvodnej podobe je v koši.';

  @override
  String get epubDetailsMenu => 'Upraviť podrobnosti…';

  @override
  String get epubDetailsTitle => 'Upraviť podrobnosti';

  @override
  String get epubDetailsTitleMissing => 'Kniha potrebuje názov.';

  @override
  String get epubDetailsAddAuthor => 'Pridať autora';

  @override
  String get epubDetailsSortedAs => 'Zoradiť ako';

  @override
  String get epubDetailsNumber => 'Číslo';

  @override
  String get epubDetailsNumberWrong => 'Napíšte číslo, napríklad 3 alebo 2.5.';

  @override
  String get epubDetailsYear => 'Rok';

  @override
  String get epubDetailsYearWrong => 'Napíšte rok číslicami, napríklad 1923.';

  @override
  String get epubDetailsPublisher => 'Vydavateľ';

  @override
  String get epubDetailsLanguageWrong =>
      'Napíšte kód jazyka, napríklad sk, en alebo pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikátor: $id';

  @override
  String get epubDetailsSubjects => 'Témy';

  @override
  String get epubDetailsAddSubject => 'Pridať tému';

  @override
  String get epubDetailsDescriptionNote =>
      'Tento popis má formátovanie, ktoré sa stratí, ak ho zmeníte.';

  @override
  String get epubDetailsSavedTrash =>
      'Uložené do knihy. Kniha v pôvodnej podobe je v koši.';

  @override
  String get epubContentsDamaged =>
      'Obsah tejto knihy je v súbore s chybami a nedá sa upraviť.';

  @override
  String get epubContentsEdit => 'Upraviť obsah';

  @override
  String get epubContentsNone => 'Táto kniha nemá obsah.';

  @override
  String get epubContentsAddHere => 'Pridať položku sem';

  @override
  String get epubContentsFind => 'Nájsť nadpisy v texte';

  @override
  String get epubContentsNoHeadings =>
      'V texte nie sú nadpisy, ktoré by ešte neboli v obsahu.';

  @override
  String get epubContentsNote =>
      'Odstránením položky sa kapitola neodstráni: text, zvýraznenia aj '
      'odkazy zostanú, kde sú.';

  @override
  String get epubContentsNotShown =>
      'Pri čítaní sa nezobrazuje: nemá názov alebo nemá čo otvoriť.';

  @override
  String get epubContentsFromText => 'Z textu';

  @override
  String get epubContentsDiffers =>
      'Táto kniha má dva obsahy, pre novšie a pre staršie čítačky, a líšia '
      'sa. Po uložení budú rovnaké.';

  @override
  String get epubContentsOnlyStart =>
      'V tejto kapitole sa nedá nič označiť, položka sa preto otvorí na jej '
      'začiatku.';

  @override
  String get epubContentsEmpty => 'Obsah musí mať aspoň jednu položku.';

  @override
  String epubContentsLevel(int level) => 'Úroveň $level';

  @override
  String get shelfDescriptionMore => 'Zobraziť viac';

  @override
  String get shelfDescriptionLess => 'Zobraziť menej';

  @override
  String get epubReviewUnplacedNote =>
      'Neumiestnené: zostáva vo vašom koncepte';

  @override
  String get epubReviewEmpty => 'Nie je čo ukladať.';

  @override
  String get epubReviewBroken => 'Zmeny sa nepodarilo skontrolovať.';

  @override
  String get epubReviewBrokenChanged =>
      'Kniha sa na disku zmenila. Vráťte sa do editora: kniha sa prečíta '
      'znova.';

  @override
  String get epubSaving => 'Ukladá sa…';

  @override
  String get epubSaved => 'Uložené do knihy.';

  @override
  String get epubSaveChanged =>
      'Kniha sa na disku zmenila, kým ste písali. Vaše zmeny boli použité na '
      'jej nový text: prejdite ich a uložte znova.';

  @override
  String get epubSaveUnverified =>
      'Nová kniha nezodpovedala starej, preto sa nič nezmenilo.';

  @override
  String get epubSaveRefused =>
      'Túto knihu už nemožno upravovať, preto sa nič nezmenilo.';

  @override
  String get epubSaveUnwritable =>
      'Knihu sa nepodarilo zapísať: nie je miesto alebo oprávnenie. Nič sa '
      'nezmenilo.';

  @override
  String get epubSaveStale =>
      'Text sa zmenil, kým sa zmeny kontrolovali. Prejdite ich a uložte znova.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Kniha je uložená, ale $count poznámku sa nepodarilo aktualizovať.'
      : count >= 2 && count <= 4
      ? 'Kniha je uložená, ale $count poznámky sa nepodarilo aktualizovať.'
      : 'Kniha je uložená, ale $count poznámok sa nepodarilo aktualizovať.';

  @override
  String get epubSaveTryAgain => 'Skúsiť znova';

  @override
  String get epubSaveUnexpected =>
      'Knihu sa nepodarilo uložiť. Nič sa nezmenilo; podrobnosti sú v '
      'protokole.';

  @override
  String get epubShowControlsHint => 'Zobraziť ovládacie prvky';
  @override
  String get epubStatusClockTitle => 'Čas na celej obrazovke';
  @override
  String get epubStatusBatteryTitle => 'Batéria na celej obrazovke';
  @override
  String get epubStatusSubtitle => 'Pri čítaní knihy na celej obrazovke';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Čítať nahlas';
  @override
  String get readAloudFromHere => 'Čítať nahlas odtiaľto';
  @override
  String get readAloudStop => 'Zastaviť čítanie';
  @override
  String get readAloudPrevious => 'Predchádzajúci odsek';
  @override
  String get readAloudNext => 'Ďalší odsek';
  @override
  String get readAloudPause => 'Pozastaviť';
  @override
  String get readAloudResume => 'Pokračovať';
  @override
  String readAloudSpeed(String speed) => 'Rýchlosť $speed';
  @override
  String get readAloudSpeedTitle => 'Rýchlosť';
  @override
  String get readAloudVoice => 'Hlas';
  @override
  String get readAloudVoiceTitle => 'Hlas a rýchlosť';
  @override
  String readAloudVoiceNumber(int n) => 'Hlas $n';
  @override
  String get readAloudDefault => 'Predvolený hlas';
  @override
  String get readAloudLanguage => 'Jazyk';
  @override
  String get readAloudFromBook => 'z knihy';
  @override
  String get readAloudOnDevice => 'v zariadení';
  @override
  String get readAloudNeedsNetwork => 'vyžaduje sieť';
  @override
  String readAloudListen(String voice) => 'Vypočuť: $voice';
  @override
  String get readAloudSettings => 'Nastavenia prevodu textu na reč';
  @override
  String get readAloudBackToVoice => 'Späť k hlasu';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · odsek $paragraph z $paragraphs';
  @override
  String get readAloudPaused => 'Pozastavené';
  @override
  String get readAloudDeviceVoice => 'hlas zariadenia';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Žiadny hlas pre jazyk $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Táto kniha je v jazyku $language, ale zariadenie preň nemá hlas. Môžete '
      'ho nainštalovať v systémových nastaveniach prevodu textu na reč alebo '
      'knihu čítať predvoleným hlasom.';
  @override
  String get readAloudUseDefault => 'Použiť predvolený hlas';
  @override
  String get readAloudInstallVoice => 'Nainštalovať hlas';
  @override
  String get readAloudSample => 'Takto číta tento hlas.';
  @override
  String get readAloudChannel => 'Čítanie nahlas';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formát odkazu';
  @override
  String get linkTypeSubtitle => 'Čo gumb odkazu napíše do editora';
  @override
  String get linkTypeWikilink => 'Wiki odkaz';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Aktualizovať odkazy po premenovaní alebo presune';
  @override
  String get linkUpdateSubtitle =>
      'Čo sa stane s odkazmi na poznámku alebo priečinok, ktoré sú '
      'premenované či presunuté';
  @override
  String get linkUpdateAutomatic => 'Automaticky';
  @override
  String get linkUpdateAsk => 'Vždy sa opýtať';
  @override
  String get linkUpdateNever => 'Nikdy';
  @override
  String get linkUpdateAskTitle => 'Aktualizovať odkazy?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Poznámky odkazujúce na presunuté: $notes. Aktualizovať ich odkazy?';
  @override
  String get linkUpdateConfirm => 'Aktualizovať';
  @override
  String get linkUpdateKeep => 'Nechať bez zmeny';
  @override
  String get newItemLocationTitle => 'Nové poznámky a priečinky idú do';
  @override
  String get newItemLocationRoot => 'Koreň knižnice';
  @override
  String get newItemLocationOpenNote => 'Priečinok otvorenej poznámky';
  @override
  String get indentWidthTitle => 'Šírka odsadenia';
  @override
  String get indentWidthSubtitle =>
      'Počet medzier pridaných na každú úroveň odsadenia v editore';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Jazyk';
  @override
  String get languageSubtitle => 'Jazyk vlastného textu aplikácie';
  @override
  String get languageSystem => 'Systém';
  @override
  String get weekStartTitle => 'Prvý deň v týždni';
  @override
  String get weekStartSubtitle =>
      'Ktorým dňom kalendáre začínajú týždeň. Predvolene podľa systému; tu '
      'zvolený deň platí na všetkých zariadeniach knižnice.';
  @override
  String get weekStartSystem => 'Systém';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Pridať položku';
  @override
  String get listAddTooltip => 'Pridať položku';
  @override
  String get listEmpty => 'Zatiaľ žiadne položky';
  @override
  String get listDragHandleLabel => 'Zmeniť poradie položky';
  @override
  String get shoppingListName => 'Nákupný zoznam';
  @override
  String get checklistName => 'Kontrolný zoznam';
  @override
  String get shoppingQuantityLabel => 'Množstvo';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Zatiaľ žiadne nahrávky';
  @override
  String get audioRecord => 'Nahrať';
  @override
  String get audioStop => 'Zastaviť';
  @override
  String get audioPlay => 'Prehrať';
  @override
  String get audioDelete => 'Vymazať nahrávku';
  @override
  String get audioImport => 'Importovať zvukový súbor';
  @override
  String get audioRecording => 'Nahráva sa…';
  @override
  String get audioPermissionDenied =>
      'Povolenie na mikrofón bolo zamietnuté — nahrávanie ho vyžaduje.';
  @override
  String get newAudioNoteTitle => 'Nová hlasová poznámka';
  @override
  String get newAudioNoteDefault => 'Moja nahrávka';
  @override
  String get showAudioTooltip => 'Zobraziť nahrávky';
  @override
  String get audioMessageHint => 'Napíšte poznámku…';
  @override
  String get audioSend => 'Odoslať';
  @override
  String get audioRename => 'Premenovať nahrávku';
  @override
  String get audioDescriptionHint => 'Opíšte túto nahrávku…';
  @override
  String get audioEditDescription => 'Upraviť popis';
  @override
  String get audioCopyDescription => 'Kopírovať popis';
  @override
  String get audioDescriptionCopied => 'Popis skopírovaný';
  @override
  String get audioDeleteNote => 'Vymazať poznámku';
  @override
  String get audioEditNote => 'Upraviť poznámku';
  @override
  String get audioPause => 'Pozastaviť';
  @override
  String get audioSpeed => 'Rýchlosť prehrávania';
  @override
  String get audioEditTitle => 'Upraviť názov';
  @override
  String get audioTitleHint => 'Názov tejto nahrávky…';
  @override
  String audioUntitled(int n) => 'Nahrávka $n';
  @override
  String get audioMoreActions => 'Ďalšie akcie';
  @override
  String get audioDiscardRecording => 'Zahodiť nahrávku';
  @override
  String get audioPauseRecording => 'Pozastaviť nahrávanie';
  @override
  String get audioResumeRecording => 'Pokračovať v nahrávaní';
  @override
  String get audioRecordingPaused => 'Pozastavené';
  @override
  String get audioSavingRecording => 'Ukladanie…';

  @override
  String get audioSlideUpToLock => 'Potiahnutím nahor uzamknete';
  @override
  String get audioPlayFailed => 'Zvuk sa nepodarilo prehrať';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Rýchla poznámka';
  @override
  String get trayOpen => 'Otvoriť Niman';
  @override
  String get trayQuit => 'Ukončiť';
  @override
  String get closeToTrayTitle => 'Zavrieť do oblasti upozornení';
  @override
  String get closeToTraySubtitle =>
      '× okna skryje Niman a nechá ho bežať, takže pripomienky stále '
      'prichádzajú. Ukončenie z ponuky ikony.';
  @override
  String get shortcutNewTodo => 'Nová úloha';
  @override
  String get shortcutNewNote => 'Nová poznámka';
  @override
  String get shortcutNewList => 'Nový zoznam';
  @override
  String get shortcutNewAudio => 'Nová hlasová poznámka';
  @override
  String get shortcutToggleSidebar => 'Zobraziť alebo skryť filter';
  @override
  String get shortcutCloseTab => 'Zavrieť aktuálnu poznámku';
  @override
  String get shortcutReopenTab => 'Znova otvoriť zatvorenú kartu';
  @override
  String get shortcutNextTab => 'Ďalšia otvorená poznámka';
  @override
  String get shortcutPreviousTab => 'Predchádzajúca otvorená poznámka';
  @override
  String get shortcutNoteBack => 'Späť';
  @override
  String get shortcutNoteForward => 'Dopredu';
  @override
  String get shortcutEditorSection => 'V editore';
  @override
  String get shortcutFormatSection => 'Formátovanie';
  @override
  String get shortcutCursorSection => 'Kurzor a výber';
  @override
  String get cursorWordLeft => 'Slovo doľava';
  @override
  String get cursorWordRight => 'Slovo doprava';
  @override
  String get cursorRowStart => 'Začiatok zobrazeného riadka';
  @override
  String get cursorRowEnd => 'Koniec zobrazeného riadka';
  @override
  String get cursorLineStart => 'Začiatok riadka';
  @override
  String get cursorLineEnd => 'Koniec riadka';
  @override
  String get cursorNoteStart => 'Začiatok poznámky';
  @override
  String get cursorNoteEnd => 'Koniec poznámky';
  @override
  String get cursorParagraphUp => 'Predchádzajúci odsek';
  @override
  String get cursorParagraphDown => 'Ďalší odsek';
  @override
  String get cursorPageUp => 'Strana nahor';
  @override
  String get cursorPageDown => 'Strana nadol';
  @override
  String get cursorDeleteWordBefore => 'Zmazať slovo pred';
  @override
  String get cursorDeleteWordAfter => 'Zmazať slovo za';
  @override
  String get cursorDeleteToLineStart => 'Zmazať do začiatku riadka';
  @override
  String get cursorDeleteToLineEnd => 'Zmazať do konca riadka';
  @override
  String cursorSelect(String what) => 'Vybrať: $what';
  @override
  String get shortcutFind => 'Hľadať';
  @override
  String get shortcutReplace => 'Hľadať a nahradiť';
  @override
  String get shortcutSavingNote =>
      'Zmeny sa ukladajú automaticky, takže neexistuje skratka na uloženie.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Načítava sa…';
  @override
  String get noteStatusSaving => 'Ukladá sa…';
  @override
  String get noteStatusUnsaved => 'Neuložené';
  @override
  String get noteStatusSaved => 'Uložené';
  @override
  String get noteStatusError => 'Chyba';
  @override
  String get noteStatusSaveFailed => 'Neuložené · skúsiť znova';
  @override
  String get noteSaveFailedSnack =>
      'Poznámku sa nepodarilo uložiť. Niman to skúsi znova.';
  @override
  String get noteStatusGone => 'Nie je na disku · uložiť znova';
  @override
  String get noteGoneSnack =>
      'Táto poznámka už na disku nie je. Jej text zostáva tu – ťuknutím '
      'na stav ju uložíte znova.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Poznámku „$name“ sa nepodarilo uložiť. Jej text zostáva v '
      'pamäti.';
  @override
  String get noteChangedOnDisk =>
      'Iný program túto poznámku zmenil. Tá verzia je uložená v histórii.';
  @override
  String get noteNotText =>
      'Tento súbor nie je textová poznámka, preto ho Niman nemôže zobraziť tu.';
  @override
  String get noteReadAsWindows1252 =>
      'Tento súbor nie je v UTF-8, preto bol prečítaný ako Windows-1252. Pri '
      'uložení bude zapísaný v UTF-8.';
  @override
  String get noteLoadFailed => 'Túto poznámku sa nepodarilo otvoriť.';
  @override
  String get noteLoadMissing => 'Súbor tejto poznámky už na disku nie je.';
  @override
  String get noteLoadDenied => 'Niman nemá oprávnenie čítať túto poznámku.';
  @override
  String get noteLoadLocked =>
      'Túto poznámku práve používa iný program. Skúste to o chvíľu znova.';
  @override
  String wordCount(int count) => switch (count) {
    1 => '1 slovo',
    >= 2 && <= 4 => '$count slová',
    _ => '$count slov',
  };
  @override
  String wordGoalTooltip(int count, int goal) => 'Cieľ slov: $count / $goal';
  @override
  String get outlineTooltip => 'Štruktúra';
  @override
  String get outlineNoHeadings => 'Žiadne nadpisy';
  @override
  String get outlineNoTitle => '(bez nadpisu)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Tučné';
  @override
  String get toolbarItalic => 'Kurzíva';
  @override
  String get toolbarStrikethrough => 'Prečiarknuté';

  @override
  String get toolbarHighlight => 'Zvýraznenie';
  @override
  String get toolbarSuperscript => 'Horný index';
  @override
  String get toolbarUnderline => 'Podčiarknuté';
  @override
  String get toolbarLink => 'Odkaz';
  @override
  String get toolbarCode => 'Kódový blok';
  @override
  String get toolbarImage => 'Vložiť obrázok';
  @override
  String get toolbarTable => 'Tabuľka';

  @override
  String get toolbarColumns => 'Stĺpce';

  @override
  String get columnsLeft => 'Ľavý stĺpec';

  @override
  String get columnsRight => 'Pravý stĺpec';
  @override
  String get tableRow => 'Riadok';
  @override
  String get tableColumn => 'Stĺpec';
  @override
  String get tableAddRowAbove => 'Vložiť riadok nad';
  @override
  String get tableAddRowBelow => 'Vložiť riadok pod';
  @override
  String get tableMoveRowUp => 'Posunúť riadok nahor';
  @override
  String get tableMoveRowDown => 'Posunúť riadok nadol';
  @override
  String get tableDuplicateRow => 'Duplikovať riadok';
  @override
  String get tableDeleteRow => 'Odstrániť riadok';
  @override
  String get tableAddColumnLeft => 'Vložiť stĺpec vľavo';
  @override
  String get tableAddColumnRight => 'Vložiť stĺpec vpravo';
  @override
  String get tableMoveColumnLeft => 'Posunúť stĺpec doľava';
  @override
  String get tableMoveColumnRight => 'Posunúť stĺpec doprava';
  @override
  String get tableAlignLeft => 'Zarovnať vľavo';
  @override
  String get tableAlignCenter => 'Na stred';
  @override
  String get tableAlignRight => 'Zarovnať vpravo';
  @override
  String get tableDuplicateColumn => 'Duplikovať stĺpec';
  @override
  String get tableDeleteColumn => 'Odstrániť stĺpec';
  @override
  String get tableSortAscending => 'Zoradiť podľa stĺpca (A → Z)';
  @override
  String get tableSortDescending => 'Zoradiť podľa stĺpca (Z → A)';
  @override
  String get tableAddRow => 'Pridať riadok';
  @override
  String get tableAddColumn => 'Pridať stĺpec';
  @override
  String get cheatsheetTitle => 'Ťahák k Markdownu';
  @override
  String get cheatsheetCopy => 'Kopírovať';
  @override
  String get cheatsheetCopied => 'Skopírované';
  @override
  String get copyCode => 'Kopírovať kód';
  @override
  String get codeCopied => 'Kód skopírovaný';
  @override
  String get cheatsheetInsert => 'Vložiť do poznámky';
  @override
  String get cheatHeadings => 'Nadpisy';
  @override
  String get cheatEmphasis => 'Tučné, kurzíva, prečiarknuté';
  @override
  String get cheatHtmlFormats => 'Podčiarknuté, horný index, dolný index';
  @override
  String get cheatLists => 'Zoznamy';
  @override
  String get cheatChecklists => 'Kontrolné zoznamy';
  @override
  String get cheatQuotes => 'Citáty';

  @override
  String get cheatCallouts => 'Zvýraznené bloky';
  @override
  String get cheatLinks => 'Odkazy';
  @override
  String get cheatWikilinks => 'Odkazy na poznámky';
  @override
  String get cheatEmbeds => 'Obrázky a vloženia';
  @override
  String get cheatTags => 'Štítky';
  @override
  String get cheatInlineCode => 'Kód vo vete';
  @override
  String get cheatCodeBlocks => 'Bloky kódu';
  @override
  String get cheatMath => 'Matematika';
  @override
  String get cheatTables => 'Tabuľky';

  @override
  String get cheatColumns => 'Stĺpce';
  @override
  String get cheatFootnotes => 'Poznámky pod čiarou';
  @override
  String get cheatRule => 'Vodorovná čiara';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadáta EPUB';
  @override
  String get cheatTemplates => 'Zástupné symboly šablón';
  @override
  String get menuAddLink => 'Pridať odkaz';
  @override
  String get menuAddExternalLink => 'Pridať externý odkaz';
  @override
  String get menuOpenLink => 'Otvoriť odkaz';
  @override
  String get menuCopyLink => 'Kopírovať odkaz';
  @override
  String get menuFormat => 'Formát';
  @override
  String get menuParagraph => 'Odsek';
  @override
  String get menuInsert => 'Vložiť';
  @override
  String get menuBody => 'Bežný text';
  @override
  String get formatSubscript => 'Dolný index';
  @override
  String get formatInlineCode => 'Kód';
  @override
  String get insertFootnote => 'Poznámka pod čiarou';
  @override
  String get insertCallout => 'Zvýraznený blok';
  @override
  String get insertRule => 'Vodorovná čiara';
  @override
  String get insertCodeBlock => 'Blok kódu';
  @override
  String get insertMathBlock => 'Matematický blok';
  @override
  String get menuHeadingWord => 'Nadpis';
  @override
  String get toolbarHeading => 'Nadpis';
  @override
  String get toolbarList => 'Zoznam';
  @override
  String get toolbarOrderedList => 'Číslovaný zoznam';
  @override
  String get toolbarChecklist => 'Kontrolný zoznam';
  @override
  String get toolbarQuote => 'Citát';
  @override
  String get toolbarIndent => 'Odsadenie';
  @override
  String get toolbarOutdent => 'Zrušiť odsadenie';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Nástroje';
  @override
  String get formatPanelOpen => 'Panel formátovania';
  @override
  String get toolbarInlineMath => 'Vzorec v riadku';
  @override
  String get toolbarEmbedNote => 'Vložiť poznámku';
  @override
  String get formatPanelBack => 'Späť na klávesnicu';
  @override
  String get formatPanelBody => 'Text';
  @override
  String get formatPanelImage => 'Obrázok';
  @override
  String get formatPanelNoImage =>
      'Mimo knižnice nie je kam obrázok skopírovať';
  @override
  String get editorToolsTitle => 'Nástroje editora';
  @override
  String get toolCountListTitle => 'Spočítať zoznam';
  @override
  String get toolCountListSubtitle =>
      'Sčíta, čo riadky vymenúvajú, ako zaškrtávací zoznam';
  @override
  String get toolCountListNeedsList =>
      'Táto poznámka nemá zoznam na spočítanie';
  @override
  String get tallySourceLabel => 'Zoznam';
  @override
  String get tallyCutLabel => 'Čítať každý riadok ako';
  @override
  String get tallyCutDash => 'Meno - hodnoty';
  @override
  String get tallyCutColon => 'Meno: hodnoty';
  @override
  String get tallyCutCommas => 'Hodnoty oddelené čiarkou';
  @override
  String get tallyCutWhole => 'Celý riadok ako jedna hodnota';
  @override
  String get tallySortLabel => 'Poradie';
  @override
  String get tallySortCount => 'Najčastejšie prvé';
  @override
  String get tallySortAlphabetical => 'Abecedne';
  @override
  String get tallySortFirstSeen => 'Ako sú uvedené';
  @override
  String get tallyInsert => 'Vložiť';
  @override
  String get tallyUpdate => 'Aktualizovať';
  @override
  String get tallyNothingToCount => 'Tu nie je čo počítať';
  @override
  String get headingDialogTitle => 'Úroveň nadpisu';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Panel nástrojov editora';
  @override
  String get toolbarSettingsHint =>
      'Potiahnite na zmenu poradia; oko zobrazí alebo skryje gumb.';
  @override
  String get toolbarShowButton => 'Zobraziť';
  @override
  String get toolbarHideButton => 'Skryť';
  @override
  String get toolbarResetOrder => 'Obnoviť predvolené';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Zobraziť náhľad';
  @override
  String get showEditorTooltip => 'Zobraziť editor';
  @override
  String get noteModeEdit => 'Úpravy';
  @override
  String get noteModeRead => 'Čítanie';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Hľadať v poznámkach';
  @override
  String get searchModeWords => 'Slová';
  @override
  String get searchModeContains => 'Obsahuje';
  @override
  String get searchEmptyHint =>
      'Píšte na hľadanie v knižnici. Pridajte filtre, napr. #značka, '
      'in:priečinok alebo status:draft; tlačidlo ? ukáže syntax';
  @override
  String get searchTooShortHint => 'Napíšte aspoň 2 znaky';
  @override
  String get searchBooksTitle => 'Hľadať v PDF a knihách';
  @override
  String get searchBooksSubtitle =>
      'Na pozadí číta text súborov PDF a EPUB v knižnici, aby ho '
      'vyhľadávanie mohlo nájsť. Trvá to minúty až hodiny a slová sa '
      'ukladajú do súboru iba na tomto zariadení.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Prečítané knihy: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nedá sa prečítať: $count';
  @override
  String get searchBooksNone => 'V knižnici nie sú žiadne súbory PDF ani EPUB';
  @override
  String get searchNoMatches => 'Žiadne výsledky';
  @override
  String get searchLoadMore => 'Zobraziť viac';
  @override
  String get searchFiltersTooltip => 'Filtre';
  @override
  String get searchFilterTag => 'Značka';
  @override
  String get searchFilterFolder => 'Priečinok';
  @override
  String get searchFilterModifiedSince => 'Zmenené od';
  @override
  String get searchFilterModifiedBefore => 'Zmenené pred';
  @override
  String get searchFilterCreatedSince => 'Vytvorené od';
  @override
  String get searchFilterCreatedBefore => 'Vytvorené pred';
  @override
  String get searchFilterHasLinks => 'Má odkazy';
  @override
  String get searchFilterHasTasks => 'Má otvorené úlohy';
  @override
  String get searchFilterType => 'Druh poznámky';
  @override
  String get searchFilterLinksTo => 'Odkazuje na';
  @override
  String get searchOrderRelevance => 'Relevancia';
  @override
  String get searchHelpTitle => 'Syntax vyhľadávania';
  @override
  String get searchHelpWords => 'Obe slová; posledné aj ako začiatok slova';
  @override
  String get searchHelpPhrase => 'Presná fráza';
  @override
  String get searchHelpNot => 'Bez slova';
  @override
  String get searchHelpOr => 'Jedno alebo druhé (OR veľkými písmenami)';
  @override
  String get searchHelpTag => 'Má značku';
  @override
  String get searchHelpField => 'Pole frontmatter (platí aj status = draft)';
  @override
  String get searchHelpFolder => 'Vnútri priečinka';
  @override
  String get searchHelpDates =>
      'Zmenené alebo vytvorené: rok, mesiac alebo deň, s > < >= <=';
  @override
  String get searchHelpCompare =>
      'poznámky podľa čísla alebo dátumu vo vlastnosti, aj 18..30';
  @override
  String get searchHelpSort => 'v poradí vlastnosti; s mínusom najväčšie prvé';
  @override
  String get searchHelpLinks => 'Má odkaz na inú poznámku';
  @override
  String get searchHelpType => 'Poznámky tohto druhu';
  @override
  String get searchHelpLinksTo => 'Poznámky odkazujúce na poznámku';
  @override
  String get searchHelpNotes =>
      'OR spája dve slová alebo dva filtre; medzi slovom a filtrom je to len '
      'slovo OR.';
  @override
  String get searchInFolderAction => 'Hľadať v tomto priečinku';
  @override
  String get searchRecentTitle => 'Nedávne hľadania';
  @override
  String get searchSavedTitle => 'Uložené hľadania';
  @override
  String get searchRemoveRecent => 'Odstrániť z nedávnych hľadaní';
  @override
  String get searchSaveQuery => 'Uložiť toto hľadanie';
  @override
  String get searchUnsaveQuery => 'Odstrániť z uložených hľadaní';
  @override
  String get searchSavedMoveToTop => 'Presunúť nahor';
  @override
  String get searchStop => 'Zastaviť';
  @override
  String searchScanning(int scanned, int total) =>
      'Hľadanie… $scanned z $total poznámok';
  @override
  String searchShowingFirst(int shown, int total) => 'Prvých $shown z $total';
  @override
  String searchTasksAndEvents(int count) => 'Úlohy a udalosti · $count';
  @override
  String searchInBooks(int count) => 'V knihách · $count';
  @override
  String searchBookPage(String page) => 'Strana $page';
  @override
  String searchNotes(int count) => 'Poznámky · $count';
  @override
  String searchMatches(int count) => 'Zhody: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Zhody: $count+';
  @override
  String get searchMatchesFurther => 'Zhody ďalej';
  @override
  String get searchLookingInIndex => 'Hľadanie v slovách indexu…';
  @override
  String get searchInsideWords =>
      'Nenašli sa celé slová — zobrazené sú zhody vo vnútri slov';
  @override
  String get searchNoWholeWords => 'Nenašli sa celé slová';
  @override
  String get searchInsideWordsScan =>
      'Hľadať vo vnútri slov (číta všetky poznámky)';
  @override
  String searchDidYouMean(String text) => 'Mali ste na mysli $text?';
  @override
  String searchGoal(String scope) => 'Cieľ: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Nahradiť…';
  @override
  String get replaceInNoteAction => 'Nahradiť v tejto poznámke…';
  @override
  String get replaceInThisNote => 'Nahradiť v tejto poznámke';
  @override
  String get replaceWithLabel => 'Nahradiť na';
  @override
  String get replaceCaseSensitive => 'Rozlišovať veľké a malé písmená';
  @override
  String get replaceWholeWordsHint =>
      'nahrádzajú sa len presné zhody celých slov';
  @override
  String get replaceConfirm => 'Nahradiť';
  @override
  String get replaceCancel => 'Zavrieť';
  @override
  String get replaceUnavailable => 'Náhrada momentálne nie je dostupná';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'nahrádza sa každý výskyt textu, aj vo vnútri slov';
  @override
  String get replaceRegexHint =>
      r'výraz sa číta riadok po riadku; $1 vloží skupinu';
  @override
  String replaceRegexInvalid(String message) => 'Neplatný výraz: $message';

  @override
  String get replaceRegexEmpty =>
      'Výraz sa môže zhodovať s prázdnym textom a nahrádzal by všade: upravte '
      'ho, aby zodpovedal nejakému textu';
  @override
  String replaceScopeCapped(int count) =>
      'v prvých $count nájdených poznámkach: náhľad tam končí, nahradenie '
      'zasiahne každú poznámku';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Hľadať v poznámke';
  @override
  String get editorFindHint => 'Hľadať';
  @override
  String get editorReplaceHint => 'Nahradiť';
  @override
  String get editorFindCaseTooltip => 'Rozlišovať veľké a malé písmená';
  @override
  String get editorFindWholeWordTooltip => 'Celé slová';
  @override
  String get editorFindRegexTooltip => 'Regulárny výraz';
  @override
  String get editorFindInSelectionTooltip => 'Vo výbere';
  @override
  String get editorFindPreserveCaseTooltip => 'Zachovať veľkosť písmen';
  @override
  String get editorFindInvalidPattern => 'Neplatný vzor';
  @override
  String get editorFindPreviousTooltip => 'Predchádzajúci výsledok';
  @override
  String get editorFindNextTooltip => 'Nasledujúci výsledok';
  @override
  String get editorFindCloseTooltip => 'Zavrieť vyhľadávanie';
  @override
  String get readerFindListTooltip => 'Všetky zhody';
  @override
  String get readerContentsFilter => 'Filtrovať názvy';
  @override
  String get editorFindReplaceModeTooltip => 'Režim nahradzovania';
  @override
  String get editorReplaceOneTooltip => 'Nahradiť tento výsledok';
  @override
  String get editorReplaceAllTooltip => 'Nahradiť všetky výsledky';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Značky';
  @override
  String get tagsTitle => 'Značky';
  @override
  String get tagsEmpty =>
      'Zatiaľ žiadna značka — pridajte #značku alebo značky do frontmatteru';
  @override
  String get tagsBackTooltip => 'Späť do vyhľadávania';
  @override
  String get tagsNotesEmpty => 'Žiadna poznámka s touto značkou';
  @override
  String tagsNotesCapped(int limit) =>
      'Zobrazujú sa len prvé $limit — vyhľadajte značku na ohraničenie';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Premenovať štítok';
  @override
  String get tagRenameField => 'Nový názov';
  @override
  String tagRenameCount(int notes) => 'Bude prepísaných poznámok: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag už existuje: oba štítky sa zlúčia';
  @override
  String get tagRenameMergeAction => 'Zlúčiť';
  @override
  String get tagRenameInvalid =>
      'Štítok tvoria písmená, číslice, _ a -, medzi časťami /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Premenované na #$tag v poznámkach: $notes';
  @override
  String tagRenameFailed(int failed) => ' (nepodarilo sa zapísať: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Nadpis "$from" je teraz "$to": aktualizovať odkazy v poznámkach: '
      '$notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Premenované nadpisy ($headings): aktualizovať odkazy v poznámkach: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Aktualizovať odkazy';
  @override
  String headingLinksDone(int notes) =>
      'Odkazy aktualizované v poznámkach: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Zmienky bez odkazu';
  @override
  String get unlinkedMentionsEmpty =>
      'Žiadna iná poznámka túto nezmieňuje bez odkazu';
  @override
  String get unlinkedMentionsLink => 'Odkázať';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Odkaz sa nenašiel';
  @override
  String get headingNotFoundTitle => 'Nadpis sa nenašiel';
  @override
  String get blockNotFoundTitle => 'Blok sa nenašiel';
  @override
  String get ambiguousLinkTitle => 'Viac poznámok zodpovedá';
  @override
  String get linksToNoteTitle => 'Odkazy na túto poznámku';
  @override
  String get linksToNoteEmpty => 'Zatiaľ sem žiadna poznámka neodkazuje';
  @override
  String get linksToNoteEmbed => 'vložená';
  @override
  String get linksToNoteFurther => 'Spomenuté nižšie';
  @override
  String linksUpdating(int done, int total) =>
      'Aktualizácia odkazov: $done z $total';
  @override
  String get openLinkFailed => 'Odkaz sa nedal otvoriť';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Poznámka neexistuje';
  @override
  String missingNoteDialogBody(String path) => 'Vytvoriť „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Hotové';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Všetky dátumy';
  @override
  String get todoFilter => 'Filtrovať';
  @override
  String get todoNoTokens => 'Žiadne tokeny v tomto zozname';
  @override
  String get todoEmptyOpen => 'Zatiaľ žiadne otvorené úlohy';
  @override
  String get todoEmptyFiltered => 'Žiadna úloha nezodpovedá';
  @override
  String get todoTitle => 'Úlohy';
  @override
  String get todoAddTooltip => 'Pridať úlohu';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Formát todo.txt';
  @override
  String get todoHelpTooltip => 'Informácie o formáte';
  @override
  String get todoHelpIntro =>
      'Vaše úlohy sú obyčajný textový súbor, jedna úloha na riadok. Niman '
      'píše syntaxu za vás, ale nič neskrýva: súbor môžete upraviť v '
      'ľubovoľnom editore a Niman ho prečíta znova.';
  @override
  String get todoHelpFilesTitle => 'Dva súbory';
  @override
  String get todoHelpFilesBody =>
      'Otvorené úlohy žijú v todo.txt v koreni knižnice. Ak dokončíte '
      'jednu, riadok sa presunie do done.txt, aby todo.txt zostal krátky. '
      'Hotový riadok, ktorý sa znova ocitne v todo.txt, Niman archivuje pri '
      'ďalšom čítaní súborov.';
  @override
  String get todoHelpLineTitle => 'Anatómia riadku';
  @override
  String get todoHelpLineBody =>
      'Všetko, čo je pred popisom, je voliteľné a musí prísť v tomto '
      'poradí:';
  @override
  String get todoHelpDoneBody =>
      'Označí úlohu ako hotovú. Niman ju pridá, keď zaškrtnete políčko.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Priorita. A je najvyššia. Zobrazuje sa ako emblém v zozname.';
  @override
  String get todoHelpDatesBody =>
      'Termín, potom dátum vytvorenia. S jedným dátumom je to dátum '
      'vytvorenia, pokiaľ riadok nezačína x.';
  @override
  String get todoHelpTokensTitle => 'Projekty, kontexty a značky';
  @override
  String get todoHelpTokensBody =>
      'Akékoľvek slovo v popise s ktorýmkoľvek z týchto predpon sa stane '
      'filtroiteľnou značkou. Nič nie je preddefnované: token existuje, '
      'kým ho píšete.';
  @override
  String get todoHelpProjectBody =>
      'K ktorému projektu úloha patrí, napr. +kuchyňa alebo +práca.';
  @override
  String get todoHelpContextBody =>
      'Kde alebo ako ju robíte, napr. @domov alebo @stretnutia.';
  @override
  String get todoHelpHashtagBody =>
      'Svobodná značka na to, čo nekrývajú prvé dve.';
  @override
  String get todoHelpTagsTitle => 'Dátumy a pripomienky';
  @override
  String get todoHelpTagsBody =>
      'Tieto sú kľúč:hodnota značky. Niman ich píše z dialógu úloh a číta '
      'ich kdekoľvek sa objavia na riadku.';
  @override
  String get todoHelpDueBody =>
      'Termín. Riadi farbu emblému a dátumové filtre.';
  @override
  String get todoHelpRemBody =>
      'Kedy by sa mala odoslať notifikácia, vo vašom časovom pásme. Spustí '
      'sa, keď je obrazovka vypnutá a aplikácia zatvorená.';
  @override
  String get todoHelpRemDesktop =>
      'Na počítači musí Niman bežať, keď nastane čas: pripomienka sa '
      'zobrazí, kým je aplikácia otvorená, a nič sa nespustí, keď je '
      'zatvorená.';
  @override
  String get todoHelpOtherBody =>
      'Udržiava sa presne tak, ako bolo napísané, aby značky iných todo.txt '
      'aplikácií prežili cestu. Niman ich nepoužíva, rec: included: opätovná '
      'úloha sa ešte neopakuje.';
  @override
  String get todoHelpEditTitle => 'Upravenie mimo Niman';
  @override
  String get todoHelpEditBody =>
      'Riadky, ktoré nedotknete, sa zachujú bajt po bajte. Ak upravíte '
      'riadok, Niman prepíše len ten riadok v jeho kanonickom tvare a '
      'ostane ostatok súboru nedotknutý.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Pridať úlohu';
  @override
  String get todoEditTitle => 'Upraviť úlohu';
  @override
  String get todoDescriptionHint => 'Popis';
  @override
  String get todoCancel => 'Zrušiť';
  @override
  String get todoSave => 'Uložiť';
  @override
  String get todoEditAction => 'Upraviť';
  @override
  String get todoDeleteAction => 'Vymazať';
  @override
  String get todoSetDue => 'Nastaviť termín';
  @override
  String get todoDueTomorrow => 'Zajtra';
  @override
  String get todoDueNextWeek => 'O týždeň';
  @override
  String get todoPickDate => 'Vybrať dátum…';
  @override
  String get todoQuickAddHint => 'Pridať úlohu — +projekt @kontext due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Po lehote';
  @override
  String get todoDueToday => 'Dnes';
  @override
  String get todoDueNext7 => 'Nasledujúcich 7 dní';
  @override
  String get todoDueNoDate => 'Bez dátumu';
  @override
  String get todoSectionLater => 'Neskôr';
  @override
  String todoSectionPriority(String letter) => 'Priorita $letter';
  @override
  String get todoSectionNoPriority => 'Bez priority';
  @override
  String get todoClearFilters => 'Zrušiť';
  @override
  String todoFilteredCount(int shown, int total) => '$shown z $total';
  @override
  String todoFilterActive(int count) => 'Filtrovať · $count';
  @override
  String todoDoneOn(String date) => 'Hotovo $date';
  @override
  String get todoRowDue => 'Termín';
  @override
  String get todoRowDueToday => 'Termín dnes';
  @override
  String get todoSortTooltip => 'Zoradiť';
  @override
  String get todoSortDue => 'Dátum termínu';
  @override
  String get todoSortPriority => 'Priorita';
  @override
  String get todoSortCreation => 'Dátum vytvorenia';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Žiadna';
  @override
  String get todoMorePriorities => 'Viac…';
  @override
  String get todoPriorityTitle => 'Priorita';
  @override
  String get todoNoDueDate => 'Bez termínu';
  @override
  String get todoNoReminder => 'Bez pripomienky';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontext';
  @override
  String get todoAddHashtag => '# Značka';
  @override
  String get todoColumnProjects => 'Projekty';
  @override
  String get todoColumnContexts => 'Kontexty';
  @override
  String get todoColumnTags => 'Značky';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Pripomienky úloh';
  @override
  String get todoReminderChannelDescription =>
      'Zaplanované notifikácie pre úlohy s časom pripomienky.';
  @override
  String get todoReminderBody => 'Pripomienka úlohy';
  @override
  String get todoReminderFallbackTitle => 'Pripomienka úlohy';
  @override
  String get todoReminderBlocked =>
      'Notifikácie sú vypnuté, takže sa pripomienky nezobrazia.';
  @override
  String get todoReminderBattery =>
      'Optimalizácia batérie je aktivovaná pre Niman. Systém môže zavesiť '
      'aplikáciu a stratiť čakajúce pripomienky.';
  @override
  String get todoReminderInexact =>
      'Toto zariadenie nepodporuje presné alarmy, takže pripomienka môže '
      'prísť o niekoľko minút neskôr, keď je obrazovka vypnutá.';
  @override
  String get reminderShowTokensTitle => 'Značky v notifikáciách pripomienok';
  @override
  String get reminderShowTokensSubtitle =>
      'Ponechá v oznámení +projekt, @kontext a #značku. Keď je vypnuté, len '
      'text úlohy.';
  @override
  String get todoReminderFixAction => 'Otvoriť nastavenia';
  @override
  String get todoReminderDismissAction => 'Odhodiť';
  @override
  String get todoReminderDue => 'Termín';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Zrušiť';
  @override
  String get actionDownload => 'Stiahnuť';
  @override
  String get actionCreate => 'Vytvoriť';
  @override
  String get actionNew => 'Nové';
  @override
  String get actionSave => 'Uložiť';
  @override
  String get actionClear => 'Vyčistiť';
  @override
  String get actionChoose => 'Vybrať';
  @override
  String get actionDelete => 'Vymazať';
  @override
  String get actionRename => 'Premenovať';
  @override
  String get renameNameInvalid =>
      'Názov obsahuje znak, ktorý súborový systém odmieta.';
  @override
  String renameNameTaken(String name) => 'Tento priečinok už obsahuje „$name“.';
  @override
  String get actionMove => 'Presunúť';
  @override
  String get actionDuplicate => 'Duplikovať';
  @override
  String get saveAndClose => 'Uložiť a uzavrieť';
  @override
  String get closeUnsavedTitle => 'Neuložené zmeny';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” má neuložené zmeny. '
          'Uložiť ich pred zavrením?';
    }
    return '${names.length} poznámok má neuložené zmeny. '
        'Uložiť ich pred zavrením?';
  }

  @override
  String get closeSaveFailed => 'Uloženie zlyhalo; poznámka zostáva otvorená.';
  @override
  String get actionRestore => 'Obnoviť';
  @override
  String get actionEmpty => 'Vyprázdniť';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Skryť bočný panel';
  @override
  String get showSidebarTooltip => 'Zobraziť bočný panel';
  @override
  String get windowMinimizeTooltip => 'Minimalizovať';
  @override
  String get windowMaximizeTooltip => 'Maximalizovať';
  @override
  String get windowRestoreTooltip => 'Obnoviť';
  @override
  String get windowCloseTooltip => 'Zavrieť';
  @override
  String get tabFiles => 'Poznámky';
  @override
  String get tabSearch => 'Vyhľadávanie';
  @override
  String get tabSettings => 'Nastavenia';
  @override
  String get quickNoteTitle => 'Rýchla poznámka';
  @override
  String get treeEmpty => 'Zatiaľ žiadna poznámka';
  @override
  String get railHidePlace => 'Skryť z panela';
  @override
  String get emptyLibraryTitle => 'Zatiaľ tu nič nie je';
  @override
  String get emptyLibraryBody =>
      'Každá poznámka je súbor Markdown v priečinku, ktorý ste vybrali.';
  @override
  String get emptyLibraryWrite => 'Napísať prvú poznámku';
  @override
  String get emptyLibraryWriteHint => 'Pomenujte ju a začnite písať';
  @override
  String get emptyLibraryImportFolderHint => 'Aj trezor Obsidianu';
  @override
  String get emptyLibraryImportNotion => 'Importovať z Notionu';
  @override
  String get emptyLibraryImportNotionHint => 'Z exportovaného súboru';
  @override
  String get selectANote => 'Vybrať poznámku';
  @override
  String get showListTooltip => 'Zobraziť zoznam';
  @override
  String get editRawTooltip => 'Upraviť hrubo';

  @override
  String get sortLastModified => 'Posledná zmena';

  @override
  String get sortDateCreated => 'Dátum vytvorenia';

  @override
  String get sortSize => 'Veľkosť';

  @override
  String get sortAscending => 'Vzostupne';

  @override
  String get sortDescending => 'Zostupne';
  @override
  String get viewList => 'Zoznam';
  @override
  String get viewGrid => 'Mriežka';
  @override
  String get viewGroup => 'Zobrazenie';
  @override
  String get folderUpTooltip => 'Nahor (Alt+Nahor)';
  @override
  String get breadcrumbMoreTooltip => 'Ďalšie priečinky';
  @override
  String get libraryCrumb => 'Knižnica';
  @override
  String folderEmpty(String name) => 'V $name zatiaľ nič nie je';
  @override
  String get folderEmptyHint =>
      'Ťuknutím na + vytvoríte poznámku alebo priečinok.';
  @override
  String get newNoteTitle => 'Nová poznámka';
  @override
  String get newItemTooltip => 'Nový';
  @override
  String get closeMenuTooltip => 'Zavrieť';
  @override
  String get shellActionFailed => 'Akciu sa nepodarilo dokončiť';
  @override
  String get newFolderTitle => 'Nový priečinok';
  @override
  String get newNoteSameFolder => 'Nová poznámka v rovnakom priečinku';
  @override
  String get newFromTemplateSameFolder =>
      'Nová zo šablóny v rovnakom priečinku';
  @override
  String trashOriginalPath(String path) => 'bola v $path';
  @override
  String get trashOriginalRoot => 'bolo v koreni kni\u017enice';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 polo\u017eka' : '$count polo\u017eiek';
  @override
  String get newNoteHere => 'Nová poznámka sem';
  @override
  String get newAudioNoteHere => 'Nová hlasová poznámka sem';
  @override
  String get newSlidesHere => 'Nová prezentácia sem';
  @override
  String get newFlashcardsHere => 'Nové kartičky sem';
  @override
  String get newFolderHere => 'Nový priečinok sem';
  @override
  String get newListNoteTitle => 'Nová poznámka so zoznamom';
  @override
  String get newListNoteDefault => 'Moj zoznam';
  @override
  String get setAsQuickNote => 'Nastaviť ako rýchlu poznámku';
  @override
  String get currentQuickNote => 'Aktuálna rýchla poznámka';
  @override
  String pinnedSectionCount(int count) => 'Pripnuté · $count';
  @override
  String get templateFolderTitle => 'Priečinok šablón';
  @override
  String get newFromTemplateTitle => 'Nové zo šablóny';
  @override
  String get newFromTemplateHere => 'Nové zo šablóny sem';
  @override
  String get templateOpenFailed => 'Šablónu sa nepodarilo otvoriť';
  @override
  String get templateFormTitle => 'Vyplniť šablónu';
  @override
  String get templateFormBacklink => 'Odkaz späť';
  @override
  String get templateFormNoNote => 'Bez poznámky';
  @override
  String get templateFormPickNote => 'Vybrať poznámku';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Zástupné znaky šablóny';
  @override
  String get templateHelpSubtitle =>
      'Dátum, názov a ďalšie hodnoty na vyplnenie';
  @override
  String get quickNoteSubtitle =>
      'Poznámka, ktorú otvára karta Rýchla poznámka';
  @override
  String get listFolderSubtitle => 'Nové zoznamy úloh';
  @override
  String get templateFolderSubtitle => 'Zdroj pre „Nový zo šablóny“';
  @override
  String get attachmentsFolderSubtitle => 'Obrázky a zvuk vložené do poznámky';
  @override
  String get templateHelpIntro =>
      'Šablóna je obyčajná poznámka s dierami. Vytvorením poznámky z nej sa '
      'skopíruje text a vyplnia sa diery.';
  @override
  String get templateHelpUnknown =>
      'Zástupný znak, ktorý Niman nepozná, zostane presne tak, ako je '
      'napísaný, aby sa klávesnica videla v poznámke, nie aby ticho '
      'roztrhala riadok.';
  @override
  String get templateHelpValuesTitle => 'Hodnoty';
  @override
  String get templateHelpTitleBody =>
      'Názov, pod ktorým sa má vytvoriť poznámka.';
  @override
  String get templateHelpDateBody =>
      'Dnes a aktuálny čas. Obe acceptujú formát: {{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Dátum a čas spolu.';
  @override
  String get templateHelpUuidBody =>
      'Nový identifikátor, odlišný pri každom použití.';
  @override
  String get templateHelpCounterBody =>
      'Číslo, ktoré sa počíta podľa názvu, uchováva sa medzi spusteniami: '
      'prvá poznámka napíše 1, ďalšia 2. Ten istý názov v poznámke napíše '
      'to iste číslo; skombinujte s |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Zastavte kurzor tu pri vytvorení poznámky; značka sa nezapíše. Prvá '
      'značka vyhráva, bez filtrov, len nové poznámky — a klávesnica sa '
      'otvorí aj keď je autofocus vypnutý.';
  @override
  String get templateHelpDatesTitle => 'Zapisovanie dátumu';
  @override
  String get templateHelpDatesBody =>
      'Tieto označujú časti dátumu vo formáte. Čokoľvek, čo nie je, je '
      'doslova, vrátane textu v jednoduchých úvodzovkách. Názvy mesiacov a '
      'dní v týždni nasledujú jazyk aplikácie.';
  @override
  String get templateHelpYear => 'rok: 2026, 26';
  @override
  String get templateHelpMonth => 'mesiac: 03, 3, marec, mar';
  @override
  String get templateHelpDay => 'deň: 09, 9, pondelok, po';
  @override
  String get templateHelpTime => 'hodiny, minúty, sekundy';
  @override
  String get templateHelpWeek => 'ISO týždeň a kvartál: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtre';
  @override
  String get templateHelpFiltersBody =>
      'Hodnotu môžu nasledovať filtre, ktoré sa aplikujú zľava doprava.';
  @override
  String get templateHelpCaseBody =>
      'Veľké písmená, malé písmená a prvé písmeno každého slova — slovo, '
      'ktoré ste napísali veľkým, sa nemení.';
  @override
  String get templateHelpSlugBody =>
      'Odkažovací tvar textu, na vytvorenie wiki odkazu.';
  @override
  String get templateHelpPadBody =>
      'Orežte konce; doplňte nulami na požadovanú šírku; alternatíva, keď '
      'je hodnota prázdna.';
  @override
  String get templateHelpShiftBody =>
      'Posuňte dátum o dni, týždne, mesiace alebo roky — konferencia o '
      'týždeň, súbor z minulého mesiaca.';
  @override
  String get templateHelpSnapBody =>
      'Pripnite dátum na začiatok alebo koniec týždňa, mesiaca alebo roka.';
  @override
  String get templateHelpAskTitle => 'Pýtame sa vás na niečo';
  @override
  String get templateHelpAskBody =>
      'Pred vytvorením poznámky sa zobrazí formulár, poľa na otázku — a '
      'jedno na spätný odkaz, ak šablóna žiada. Tá istá značka dvakrát je '
      'otázka a jej odpoveď vyplní všetky výskyty — priečinok aj názov '
      'súboru.';
  @override
  String get templateHelpAskFieldBody =>
      'Poliečko na zápis; text po druhom dvojbode je začiatok.';
  @override
  String get templateHelpChoiceBody => 'Výber zo zoznamu, oddelený čiarkou.';
  @override
  String get templateHelpWhereTitle => 'Kam poznámka prichádza';
  @override
  String get templateHelpWhereBody =>
      'Toto nie je text: sú to inštrukcie, ktoré žijú v niman: bloku '
      'frontmatteru šablóny. Blok sa spustí a vymaže, takže sa nikdy '
      'nezobrazí v poznámke. Hodnota môže obsahovať zástupné znaky.';
  @override
  String get templateHelpFolderBody =>
      'Priečinok, do ktorého sa vytvorí poznámka, vytvorí sa, ak neexistuje. '
      'Bez neho poznámka príde, kde ste boli.';
  @override
  String get templateHelpFilenameBody =>
      'Ako sa poznámke nazve. Šablóna, ktorá to povie, nepýta na názov.';
  @override
  String get templateHelpAppendBody =>
      'Pridá k poznámke, ak už existuje, namiesto vytvorenia novej. Tak '
      'mesiac schôdzok sa stane jedným súborom.';
  @override
  String get templateHelpOpenBody =>
      'Čo sa stane, ak poznámka existuje: editor (predvolené), náhľad, alebo '
      'nič — poznámka sa archivuje a ostávate tam, kde ste boli.';
  @override
  String get templateHelpAroundTitle => 'Odkiaľ to prišlo';
  @override
  String get templateHelpParentBody =>
      'Poznámka, ktorú vyberiete vo formulári, ponúkaná na obrazovke; '
      'napíšte [[{{parent}}]] ako spätný odkaz.';
  @override
  String get templateHelpFolderValueBody =>
      'Priečinok, do ktorého poznámka prišla.';
  @override
  String get templateHelpProjectBody =>
      'Priečinok projektu, v ktorom poznámka vzniká; mimo projektu prázdny.';
  @override
  String get templateHelpClipboardBody =>
      'Čo je v schránke a výber v editore, keď poznámka začala odtiaľ.';
  @override
  String get templateHelpIncludeTitle => 'Opätovné použitie časti';
  @override
  String get templateHelpIncludeBody =>
      'Vložte ďalšiu šablónu, aby desať šablón mohlo zdieľať jeden '
      'kontrolný zoznam. Hľadanie sa vykoná najprv v priečinku šablón, .md '
      'môže chýbať. Jej vlastné otázky idú do toho istého formulára.';
  @override
  String get templateHelpExampleTitle => 'Všetko na jednom mieste';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ neexistuje šablóna „$path”';
  @override
  String includeCycle(String path) => '⚠ „$path” sa vkladá do seba';
  @override
  String includeTooDeep(String path) => '⚠ „$path” je príliš hlboko vložené';
  @override
  String get frontmatterTitle => 'Vlastnosti';
  @override
  String get frontmatterPanelTitle => 'Panel vlastností';
  @override
  String get frontmatterPanelSubtitle =>
      'Zobrazuje vlastnosti poznámky nad ňou. Zatvorený, kým ho '
      'neotvoríte.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Panel vlastností v režime zdroja';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Zobraziť ho aj nad zdrojovým textom, kde blok frontmatter už '
      'vidno.';

  @override
  String get convertHtmlOnPasteTitle => 'Previesť HTML pri vkladaní';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Text skopírovaný z webovej stránky sa vloží ako Markdown. Príkaz '
      '„Vložiť ako Markdown“ potom vloží obyčajný text.';
  @override
  String get smartTypographyTitle => 'Inteligentná typografia';
  @override
  String get smartTypographySubtitle =>
      'Pri písaní sa rovné úvodzovky menia na typografické podľa '
      'jazyka poznámky, -- na polpomlčku, --- na pomlčku a ... na '
      'výpustku. Nikdy v kóde, vzorcoch ani vlastnostiach.';
  @override
  String get frontmatterShowRaw => 'Surové YAML';
  @override
  String get frontmatterShowFields => 'Polia';
  @override
  String get frontmatterAddField => 'Pridať vlastnosť';
  @override
  String get frontmatterNewField => 'Nová vlastnosť';
  @override
  String get frontmatterEditField => 'Upraviť vlastnosť';
  @override
  String get frontmatterKeyLabel => 'Kľúč';
  @override
  String get frontmatterValueLabel => 'Hodnota';
  @override
  String get frontmatterTypeLabel => 'Typ';
  @override
  String get frontmatterListHint => 'Položky oddeľujte čiarkami';
  @override
  String get frontmatterRemoveField => 'Odobrať vlastnosť';
  @override
  String get frontmatterNoFields => 'Žiadne vlastnosti';
  @override
  String get frontmatterKeyUnavailable =>
      'Táto vlastnosť už existuje a nedá sa tu upraviť.';
  @override
  String get frontmatterTypeText => 'text';
  @override
  String get frontmatterTypeNumber => 'číslo';
  @override
  String get frontmatterTypeDate => 'dátum';
  @override
  String get frontmatterTypeBoolean => 'logická hodnota';
  @override
  String get frontmatterTypeList => 'zoznam';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter sa nedal prečítať: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter šablóny „$template” sa nedal prečítať, takže priečinok a '
      'názov súboru nič neurobili: $reason';
  @override
  String get templatePickerTitle => 'Výber šablóny';
  @override
  String templatePickerEmpty(String folder) =>
      'Zatiaľ žiadna šablóna. Vložte poznámku do $folder/ a bude šablónou.';

  // Tree actions.
  @override
  String get actionPin => 'Pripnúť';
  @override
  String get actionUnpin => 'Odpnúť';
  @override
  String get pinToWidget => 'Pripnúť k vidžetu na ploche';
  @override
  String get pinnedForWidget =>
      'Pripnuté: umiestnite vidžet Poznámka na plochu';
  @override
  String get pinWidgetUnavailable =>
      'Vidžety na ploche sú k dispozícii v Androide';

  @override
  String get widgetOffTodo => 'Úlohy sú v tejto knižnici vypnuté';
  @override
  String get widgetOffStudy => 'Štúdium je v tejto knižnici vypnuté';
  @override
  String get widgetOffWidgets =>
      'Vidžety na ploche sú v tejto knižnici vypnuté';
  @override
  String get widgetOpenFeatures => 'Otvoriť funkcie';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Zobraziť v správcovi súborov';
  @override
  String get openInDefaultApp => 'Otvoriť v predvolenej aplikácii';
  @override
  String get newTab => 'Nová karta';
  @override
  String get launcherRecent => 'Nedávne poznámky';
  @override
  String get openNotesTooltip => 'Otvorené poznámky';
  @override
  String get closeTabTooltip => 'Zavrieť';
  @override
  String get openInNewTab => 'Otvoriť na novej karte';
  @override
  String get splitRight => 'Rozdeliť doprava';
  @override
  String get splitDown => 'Rozdeliť nadol';
  @override
  String get moveToOtherPane => 'Presunúť do druhého panela';
  @override
  String get openBeside => 'Otvoriť vedľa';
  @override
  String get actionOpen => 'Otvoriť';
  @override
  String get revealInTree => 'Zobraziť v strome';
  @override
  String get closeAllNotes => 'Zavrieť všetky';
  @override
  String get tabCloseOthers => 'Zavrieť ostatné';
  @override
  String get tabCloseToRight => 'Zavrieť vpravo';
  @override
  String get copyPathAction => 'Kopírovať cestu';
  @override
  String get copyAsWikilinkAction => 'Kopírovať ako wiki odkaz';
  @override
  String get sidePanelTooltip => 'Zobraziť alebo skryť bočný panel';
  @override
  String get historyAllVersions => 'Všetky verzie';
  @override
  String get commandPaletteTitle => 'Paleta príkazov';
  @override
  String get goToNoteTitle => 'Prejsť na poznámku';
  @override
  String get paletteGroupNote => 'Poznámka';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Zobrazenie';
  @override
  String get paletteGroupLibrary => 'Knižnica';
  @override
  String get paletteGroupGoTo => 'Prejsť na';
  @override
  String get appMenuTooltip => 'Ponuka';
  @override
  String get appMenuHelp => 'Pomocník';
  @override
  String get macMenuWindow => 'Okno';
  @override
  String get paletteGroupJournal => 'Denník';
  @override
  String get journalToday => 'Dnešný záznam';
  @override
  String get journalPrevious => 'Predchádzajúci záznam';
  @override
  String get journalNext => 'Ďalší záznam';
  @override
  String get commandNeedJournalEntry => 'Vyžaduje otvorený záznam denníka';
  @override
  String journalCreateAsk(String day) =>
      'Pre $day zatiaľ nie je záznam. Vytvoriť?';
  @override
  String journalTemplateMissing(String path) =>
      'Šablónu denníka $path sa nepodarilo prečítať: záznam bol vytvorený bez '
      'nej.';
  @override
  String get journalIntro =>
      'Jedna poznámka denne, vytvorená zo šablóny pri prvom otvorení daného '
      'dňa. Tieto nastavenia cestujú s knižnicou.';
  @override
  String get journalFolderTitle => 'Priečinok denníka';
  @override
  String get journalFolderSubtitle => 'Kam idú záznamy';
  @override
  String get journalEntryNameTitle => 'Názov záznamu';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM alebo M, DD alebo D pre dátum; / vytvorí priečinok; text v '
      "'úvodzovkách' zostane, ako je";
  @override
  String journalEntryNamePreview(String path) => 'Dnešný záznam: $path';
  @override
  String get journalEntryNameInvalid =>
      'Potrebuje YYYY, mesiac (MM alebo M) a deň (DD alebo D), a nič, čo '
      'názov súboru nesmie obsahovať';
  @override
  String get journalTemplateTitle => 'Šablóna';
  @override
  String get journalTemplateSubtitle => 'Čím nový záznam začína';
  @override
  String get journalTemplateNone => 'Žiadna: nadpis s dátumom';
  @override
  String get journalDayStartTitle => 'Nový deň začína o';
  @override
  String get journalDayStartSubtitle =>
      'Ponocujete? O 04:00 noc ešte patrí predchádzajúcemu dňu';
  @override
  String get journalRecent => 'Nedávne';
  @override
  String journalStreak(int days) => 'Séria v dňoch: $days';
  @override
  String get journalOnThisDay => 'V tento deň';
  @override
  String get journalWeeklyReview => 'Týždenný prehľad';
  @override
  String get journalTasksDone => 'Hotové úlohy';
  @override
  String get journalWeekEmpty => 'Tento týždeň nič';
  @override
  String get journalNoEntry => 'Pre tento deň nie je záznam';
  @override
  String get journalOpenEntry => 'Otvoriť';
  @override
  String get journalNewEntry => 'Nový záznam denníka';
  @override
  String get journalShowCalendar => 'Zobraziť kalendár';
  @override
  String get journalFabToday => 'Dnešný záznam denníka';
  @override
  String get journalEvents => 'Udalosti';
  @override
  String get journalDayEntry => 'Záznam dňa';
  @override
  String get journalDayTasks => 'Úlohy dňa';
  @override
  String journalWeek(int week) => 'Týždeň $week';
  @override
  String journalDueOn(String day) => 'Termín $day';
  @override
  String get commandsTitle => 'Príkazy';
  @override
  String get commandsIntro =>
      'Paleta príkazov ponúka len príkazy, ktoré sa dajú spustiť tam, kde '
      'práve ste. Tu sú všetky a kedy sa ktorý zobrazí.';
  @override
  String get commandsKeysNote =>
      'Tu sa nič nemení. Klávesy sú tie nastavené v sekcii „Klávesové '
      'skratky“ a riadia sa každou zmenou tam.';
  @override
  String get commandsOpenShortcuts =>
      'Zmeniť klávesy v sekcii „Klávesové skratky“';
  @override
  String get commandsChangeKeyTooltip => 'Zmeniť v sekcii „Klávesové skratky“';
  @override
  String get commandsSubtitle => 'Čo môže paleta príkazov spustiť, a kedy';
  @override
  String get keyboardShortcutsSubtitle => 'Zmeňte klávesy každého príkazu';
  @override
  String get commandNeedNone => 'Vždy k dispozícii';
  @override
  String get commandNeedOpenNote => 'Vyžaduje otvorenú poznámku';
  @override
  String get commandNeedTextNote => 'Vyžaduje otvorenú textovú poznámku';
  @override
  String get commandNeedProseNote => 'Vyžaduje prozaickú poznámku';
  @override
  String get commandNeedWideWindow => 'Len v širokom okne';
  @override
  String get commandNeedDesktop => 'Len na počítači';
  @override
  String get commandNeedNotInZen => 'Nie v režime Zen';
  @override
  String get commandNeedZenRoom => 'Počítač, s poznámkou otvorenou na karte';
  @override
  String get commandNeedPreview =>
      'So zapnutým náhľadom, pri textovej poznámke';
  @override
  String get commandNeedTwoEditors => 'So zapnutými oboma editormi';
  @override
  String get searchBoxLabel => 'Hľadať alebo spustiť';
  @override
  String get searchCloseTooltip => 'Zavrieť vyhľadávanie';
  @override
  String get paletteAll => 'Všetko';
  @override
  String get paletteShowAllBeside => 'Zobraziť všetky výsledky vedľa';
  @override
  String get paletteShowAll => 'Zobraziť všetky výsledky';
  @override
  String paletteNewNote(String text) => 'Nová poznámka „$text“';
  @override
  String get paletteFilterFooter => 'tab filtruje';
  @override
  String get paletteHint => 'Hľadať poznámky, úlohy a príkazy';
  @override
  String get paletteNoResults => 'Nič nezodpovedá';
  @override
  String get paletteCommands => 'Príkazy';
  @override
  String get paletteNotes => 'Poznámky';
  @override
  String get paletteFooter => '↑↓ pohyb · ↵ použiť · esc zavrieť';
  @override
  String get paletteFooterTouch => 'Klepnutím spustíte · špendlík drží hore';
  @override
  String get palettePinned => 'Pripnuté';
  @override
  String get palettePin => 'Pripnúť';
  @override
  String get paletteUnpin => 'Odopnúť';
  @override
  String get palettePinFooter => 'alt+P pripne';
  @override
  String get spellCheckScanning => 'Kontrola poznámky…';
  @override
  String get spellCheckAgain => 'Skontrolovať znova';
  @override
  String spellCheckCapped(int count) =>
      'Zobrazených je prvých $count: niektoré opravte a skontrolujte znova '
      'kvôli zvyšku';
  @override
  String get dropHint =>
      'Pretiahnite súbory Markdown na otvorenie alebo priečinok na import';
  @override
  String get dropNothing =>
      'Prostredie pri tomto pustení neodovzdalo žiadne súbory.';
  @override
  String get importFolderAction => 'Importovať';
  @override
  String get notionImportTitle => 'Importovať export z Notion';
  @override
  String get notionImportFailed => 'Export z Notionu sa nepodarilo importovať';
  @override
  String get icsImportTitle => 'Importovať udalosti zo súboru .ics';
  @override
  String get icsExportTitle => 'Exportovať udalosti do súboru .ics';
  @override
  String icsImported(int count) => 'Importované udalosti: $count';
  @override
  String icsDuplicates(int count) => 'Už v kalendári: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Opakované udalosti zapísané po dňoch: $events, ako $lines udalostí';
  @override
  String icsUnsupported(int count) =>
      'Opakované udalosti len v prvý deň: $count';
  @override
  String icsSkipped(int count) => 'Vynechané: $count';
  @override
  String get icsImportFailed => 'Tento súbor sa nepodarilo importovať';
  @override
  String icsExported(int count) => 'Exportované udalosti: $count';
  @override
  String get icsExportAll => 'Všetky udalosti';
  @override
  String get icsExportRange => 'Vybrať obdobie…';
  @override
  String get icsExportQuestion => 'Ktoré udalosti exportovať?';
  @override
  String dropRejected(String names) =>
      'Tu sa otvárajú iba súbory Markdown, knihy EPUB a priečinky: $names';
  @override
  String importFolderTitle(String name) => 'Importovať „$name“?';
  @override
  String importFolderBody(int count) =>
      'Jeho súbory Markdown ($count) sa skopírujú do nového priečinka '
      'knižnice. Pretiahnutý priečinok zostane bez zmeny.';
  @override
  String importFolderDone(String folder) => 'Importované do $folder';
  @override
  String importFolderEmpty(String name) =>
      'V priečinku $name nie sú súbory Markdown';
  @override
  String get importFolderSettingsTitle => 'Importovať priečinok';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Jeho súbory Markdown ($notes) sa skopírujú a webové stránky ($pages) sa '
      'prevedú na poznámky, do nového priečinka knižnice. Pôvodný priečinok '
      'zostane bez zmeny.';
  @override
  String get importFolderTooLarge =>
      'Tento priečinok je na import príliš veľký';
  @override
  String get importFolderFailed => 'Priečinok sa nepodarilo importovať';
  @override
  String get importFolderReading => 'Číta sa priečinok…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importované do $folder (vynechané súbory: $count)';
  @override
  String get epubConvertCommand => 'Previesť EPUB na Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Previesť EPUB na Markdown';
  @override
  String get epubConvertReading => 'Číta sa kniha…';
  @override
  String get convertPerChapter => 'Jedna poznámka na kapitolu';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Poznámky: $notes · priečinky: $folders';
  @override
  String get convertOneNote => 'Jedna poznámka';
  @override
  String get convertOneNoteDetail => 'Celá kniha v jednej poznámke';
  @override
  String get convertInto => 'Do';
  @override
  String get convertTargetNote => 'Poznámka Markdown';
  @override
  String get convertStart => 'Previesť';
  @override
  String convertProgress(int done, int total) => 'Zapisuje sa $done z $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Prevedené do $made (poznámky: $notes, obrázky: $pictures)';
  @override
  String get epubConvertProtected =>
      'Táto kniha je chránená (DRM): jej text nemožno previesť';
  @override
  String epubConvertNotABook(String name) => '„$name“ nie je čitateľný EPUB';
  @override
  String get epubConvertTooLarge => 'Táto kniha je na prevod príliš veľká';
  @override
  String get addBookToLibrary => 'Pridať do knižnice';
  @override
  String addBookFailed(String name) =>
      'Súbor $name sa nepodarilo pridať do knižnice';
  @override
  String get convertChapterName => 'Kapitola {n}';
  @override
  String get convertOpening => 'Úvodné strany';
  @override
  String get convertContents => 'Obsah';
  @override
  String get epubConvertPickTitle => 'Vyberte EPUB na prevod';
  @override
  String get htmlConvertCommand => 'Previesť HTML na Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Previesť súbor HTML na Markdown';
  @override
  String get htmlConvertPickTitle => 'Vyberte súbor HTML na prevod';
  @override
  String get htmlConvertReading => 'Číta sa stránka…';
  @override
  String htmlConvertMany(int count) => 'Súbory HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name“ sa nepodarilo prečítať';
  @override
  String get htmlConvertTooLarge => 'Táto stránka je na prevod príliš veľká';
  @override
  String get htmlConvertCharset =>
      'Kódovanie textu tejto stránky nie je podporované';
  @override
  String get htmlDropTitle => 'Čo urobiť s presunutým súborom HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Vytvoriť zo stránky poznámku spolu s obrázkami';
  @override
  String get htmlDropAttach => 'Priložiť';
  @override
  String get htmlDropAttachDetail =>
      'Ponechať súbor pri otvorenej poznámke tak, ako je';
  @override
  String get htmlDropBoth => 'Priložiť a previesť';
  @override
  String get htmlDropBothDetail =>
      'Ponechať súbor pri otvorenej poznámke a vytvoriť zo stránky poznámku';
  @override
  String get htmlDropNeedsNote =>
      'Na priloženie treba mať v knižnici otvorenú poznámku';
  @override
  String get openFileTitle => 'Otvoriť súbor';
  @override
  String get outsideFileNote =>
      'Mimo knižnice: ukladá sa na mieste, bez indexu, bez histórie, odkazy '
      'sa nesledujú';
  @override
  String get typewriterOn => 'Zapnúť režim písacieho stroja';
  @override
  String get typewriterOff => 'Vypnúť režim písacieho stroja';
  @override
  String get typewriterTitle => 'Režim písacieho stroja';
  @override
  String get formatNoteTitle => 'Upratať Markdown';
  @override
  String get formatNoteDone => 'Poznámka bola upratená.';
  @override
  String get exportTitle => 'Exportovať';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Mimo aplikácie';
  @override
  String get exportDestinationOutsideDetail =>
      'Uloží sa, kam zvolíte, systémovým dialógom';
  @override
  String get exportDestinationLibrary => 'Do knižnice';
  @override
  String get exportDestinationLibraryDetail =>
      'Zapíše sa do priečinka tejto knižnice';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exportovať „$name“ ako $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Export';
  @override
  String get pdfPaperTitle => 'Papier PDF';
  @override
  String get pdfPaperSubtitle =>
      'Hárok, na ktorý sa tlačí exportované PDF, pre všetky knižnice';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportované do $place';
  @override
  String exportFailed(Object error) => 'Export zlyhal: $error';
  @override
  String get exportSelectionName => 'Výber';
  @override
  String get exportLibraryTitle => 'Exportovať knižnicu…';
  @override
  String get exportNoteTitle => 'Exportovať poznámku…';
  @override
  String get exportNoteOpenOne =>
      'Otvorte poznámku, aby ste ju mohli exportovať';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Kniha bez metadát';
  @override
  String get exportEpubNoIndex =>
      'Tento priečinok nemá v koreni žiadny index.md. Kniha ponesie '
      'názov priečinka a nebude mať autora, obálku ani sériu.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nemá frontmatter. Kniha ponesie názov priečinka a '
      'nebude mať autora, obálku ani sériu.';
  @override
  String get exportAnyway => 'Priek tomu exportovať';
  @override
  String get exportPdfPicture =>
      'PDF je obrázok stránok; nainštalujte prehliadač pre vyberateľný text.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF engine zlyhal ($reason): poznámka bola vykreslená ako '
      'obrázok.';

  @override
  String get exportPdfNoEngineTitle => 'PDF ako obrázok';

  @override
  String get exportPdfNoEngine =>
      'V tomto počítači sa nenašiel žiadny prehliadač. Poznámka sa '
      'vykreslí ako obrázok strán: text nie je možné označiť ani '
      'vyhľadávať a dlhá poznámka trvá dlhšie.';
  @override
  String get lintFixAll => 'Opraviť všetko';
  @override
  String get lintTooLong => 'Táto poznámka je príliš dlhá na kontrolu tu.';
  @override
  String get formatNoteAlreadyTidy => 'Poznámka už bola upratená.';
  @override
  String get lintRulesTitle => 'Pravidlá Markdownu';
  @override
  String get lintRulesSubtitle =>
      'Čo úprava rieši: prázdne riadky v zoznamoch, začiarkavacie políčka, '
      'medzery za značkou a bloky kódu.';
  @override
  String get lintRulesReset => 'Obnoviť predvolené';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Všetky $all' : '$on z $all';
  @override
  String get lintRuleTightLists => 'Husté zoznamy';
  @override
  String get lintRuleTaskMarker => 'Začiarkavacie políčka';
  @override
  String get lintRuleListSpacing => 'Medzery v zozname';
  @override
  String get lintRuleClosingFence => 'Uzavretie bloku kódu';
  @override
  String get lintRuleFenceLanguage => 'Jazyk bloku kódu';
  @override
  String get lintRuleJoinWrappedItems => 'Spojiť zalomené položky zoznamu';
  @override
  String get lintRuleJoinParagraphLines => 'Spojiť zalomené odseky';
  @override
  String get lintRuleSplitParagraphLines => 'Rozdeliť riadky na odseky';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Previesť vynútené zalomenia riadka na odseky';
  @override
  String get tidyOnCloseTitle => 'Upratať Markdown pri zatvorení';
  @override
  String get tidyOnCloseSubtitle =>
      'Keď zatvoríte poznámku, ktorú ste upravovali, jej Markdown sa uprace '
      'ako príkazom „Upratať Markdown“. Poznámky väčšie ako 4 MB zostanú '
      'tak, ako sú.';
  @override
  String get typewriterSubtitle =>
      'Riadok, ktorý píšete, zostáva v strede editora';
  @override
  String get zenMode => 'Režim zen';
  @override
  String get zoomIn => 'Priblížiť';
  @override
  String get zoomOut => 'Oddialiť';
  @override
  String get zoomReset => 'Obnoviť priblíženie';
  @override
  String get zenModeEnter => 'Prejsť do režimu zen';
  @override
  String get zenModeLeave => 'Opustiť režim zen';
  @override
  String get keySpace => 'Medzerník';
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
  String get keyArrowUp => 'Hore';
  @override
  String get keyArrowDown => 'Dole';
  @override
  String get keyArrowLeft => 'Doľava';
  @override
  String get keyArrowRight => 'Doprava';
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
  String get shortcutNone => 'Bez skratky';
  @override
  String get shortcutRestoreDefaults => 'Obnoviť predvolené';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Vrátiť všetky skratky tak, ako ich dodáva Niman?';
  @override
  String get shortcutRevert => 'Späť na predvolenú';
  @override
  String get shortcutClear => 'Odstrániť skratku';
  @override
  String get shortcutCapturePrompt =>
      'Stlačte klávesy. Zaznamenajú sa aj Esc a Tab: odísť sa dá cez Zrušiť.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Pridajte Ctrl, Alt alebo Meta: samotný kláves slúži na písanie.';
  @override
  String get shortcutMove => 'Presunúť';
  @override
  String get shortcutUseAnyway => 'Aj tak použiť';
  @override
  String get shortcutUndo => 'Späť';
  @override
  String get shortcutRedo => 'Znova';
  @override
  String shortcutCaptureTitle(String command) => 'Klávesy pre $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys už patrí k $other. Presunúť sem? $other zostane bez skratky.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys je aj $what v textových poliach a editore. Tam ju prevezme váš '
      'príkaz.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys je aj $what v textových poliach a editore. Tam ju prevezme táto '
      'klávesa kurzora.';
  @override
  String get openFileMissing => 'Súbor tejto poznámky na disku nie je';
  @override
  String get openFileFailed =>
      'Túto poznámku sa nepodarilo otvoriť mimo Nimanu';
  @override
  String get attachmentUnreadable => 'Tento súbor sa nepodarilo zobraziť.';
  @override
  String get attachmentMissing => 'Tento súbor na disku nie je.';
  @override
  String get attachmentOpenFailed =>
      'Tento súbor sa nepodarilo otvoriť mimo Nimanu.';
  @override
  String get pictureEditAction => 'Otočiť a orezať';
  @override
  String get pictureRotateLeft => 'Otočiť doľava';
  @override
  String get pictureRotateRight => 'Otočiť doprava';
  @override
  String get pictureSaveCopy => 'Uložiť ako kópiu';
  @override
  String get pictureReplace => 'Nahradiť originál';
  @override
  String pictureSaved(String name) => 'Uložené ako $name';
  @override
  String get pictureReplaced => 'Nahradené. Pôvodný obrázok je v koši.';
  @override
  String get pictureEditFailed => 'Obrázok sa nepodarilo uložiť.';
  @override
  String get copyPlaceLink => 'Kopírovať odkaz na toto miesto';
  @override
  String get placeLinkCopied => 'Odkaz skopírovaný';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Priečinok anotácií';
  @override
  String get annotationsFolderSubtitle => 'Poznámky k PDF alebo knihe';
  @override
  String get captureFolderTitle => 'Priečinok webových záznamov';
  @override
  String get captureFolderSubtitle =>
      'Webové stránky a citáty uložené ako nové poznámky';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Priečinok exportu';
  @override
  String get exportOpensInSubtitle =>
      'Kde sa otvorí dialóg na uloženie exportu';
  @override
  String get exportOpensInSystem => 'Kde ho otvorí systém';
  @override
  String get exportOpensInLibrary => 'Priečinok tejto knižnice';
  @override
  String get annotationNoteSuffix => 'Anotácia';
  @override
  String get annotateAction => 'Anotovať';
  @override
  String get annotationCommentHint => 'Váš komentár';
  @override
  String get annotationSaved => 'Anotácia uložená';
  @override
  String get annotationOpenNote => 'Otvoriť poznámku';
  @override
  String get annotationFailed => 'Anotáciu sa nepodarilo uložiť';

  @override
  String get bookmarks => 'Záložky';

  @override
  String get bookmark => 'Záložka';

  @override
  String get bookmarkAdd => 'Pridať sem záložku';

  @override
  String get bookmarkRemove => 'Odstrániť záložku';

  @override
  String get bookmarkRemoved => 'Záložka odstránená';

  @override
  String get bookmarkFailed => 'Záložku sa nepodarilo uložiť';

  @override
  String get bookmarkNeedsLibrary =>
      'Pridajte do knižnice, aby ste mohli ukladať záložky.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Čítať v režime inkognito';

  @override
  String get incognitoStop => 'Vypnúť režim inkognito';

  @override
  String get incognitoOn => 'Inkognito: miesto čítania sa neukladá';

  @override
  String get incognitoTurnOff => 'Vypnúť';

  @override
  String get incognitoAsk =>
      'Vrátiť sa na uložené miesto alebo pokračovať odtiaľto? Pri pokračovaní '
      'sa uloží toto miesto.';

  @override
  String get incognitoGoBack => 'Späť na uložené miesto';

  @override
  String get incognitoGoOn => 'Pokračovať odtiaľto';

  @override
  String get bookmarksFilter => 'Filtrovať záložky';

  @override
  String get bookmarksEmpty =>
      'Zatiaľ žiadne záložky. Tlačidlo záložky uloží miesto, ktoré čítate.';

  @override
  String get bookmarkRename => 'Premenovať záložku';

  @override
  String get movedToTrash => 'Presunuté do koša';
  @override
  String get movedMessage => 'Presunuté';
  @override
  String treeMarkedCount(int count) => 'Vybrané: $count';
  @override
  String get holidaysTitle => 'Sviatky';
  @override
  String get holidaysShownTitle => 'Sviatočná výzdoba';
  @override
  String get holidaysShownSubtitle =>
      'Kresba na domovskej stránke počas sviatkov, nikdy v poznámkach';
  @override
  String get holidaysMotionTitle => 'Animácia';
  @override
  String get holidaysMotionSubtitle => 'Raz denne, menej ako tri sekundy';
  @override
  String get holidaysDaysTitle => 'Dni';
  @override
  String get holidaysDaysSubtitle =>
      'Na začiatku tie z tvojho jazyka, vyberaj po jednom';
  @override
  String holidaysDaysValue(int on, int all) => '$on z $all';
  @override
  String get holidaysForEveryone => 'Pre všetkých';
  @override
  String get holidaysForLanguage => 'Pre tvoj jazyk';
  @override
  String get holidaysOthers => 'Ostatné';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nový rok',
    Holiday.valentine => 'Valentín',
    Holiday.easter => 'Veľká noc',
    Holiday.bookDay => 'Svetový deň knihy',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Vianoce',
    Holiday.epiphany => 'Traja králi',
    Holiday.lunarNewYear => 'Lunárny nový rok',
    Holiday.carnival => 'Fašiangy',
    Holiday.firstMarch => 'Prvý marec (Mărțișor)',
    Holiday.midsummer => 'Slnovrat',
    Holiday.diwali => 'Dívali',
    Holiday.saintNicholas => 'Mikuláš',
  };
  @override
  String get treeBoxesTitle => 'Zaškrtávacie polia vždy viditeľné';
  @override
  String get treeBoxesSubtitle =>
      'Zaškrtávacie pole na konci každého riadka zoznamu súborov ho označí '
      'kliknutím; otvorenie poznámky označenia zachová. Iba na počítači.';
  @override
  String get selectRowAction => 'Vybrať';
  @override
  String get selectAllInFolderAction => 'Vybrať všetky súbory v priečinku';
  @override
  String get deselectInFolderAction => 'Zrušiť výber súborov v priečinku';
  @override
  String get selectionCloseTooltip => 'Zrušiť celý výber';
  @override
  String get deletedMessage => 'Vymazané';
  @override
  String deleteForeverConfirm(String name) => '$name sa trvalo vymaže';

  @override
  String deleteNotesToo(int count) => 'Zmazať aj súvisiace poznámky ($count)';

  @override
  String get deleteFileOnly => 'Zmazať iba súbor';
  @override
  String get chooseDestination => 'Vybrať cieľ';
  @override
  String get libraryRoot => 'Koreň knižnice';
  @override
  String moveTitle(String name) => 'Presunúť $name';
  @override
  String headingLevelLabel(int level) => 'Nadpis úrovne $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Zatiaľ žiadna rýchla poznámka. Vyberte existujúcu poznámku alebo '
      'vytvorte novú — rýchla poznámka sa otvorí tu.';
  @override
  String get quickNoteChooseAction => 'Vybrať poznámku…';
  @override
  String get quickNoteCreateAction => 'Vytvoriť novú poznámku…';
  @override
  String get quickNoteNewTitle => 'Nová rýchla poznámka';
  @override
  String get quickNotePickerTitle => 'Výber rýchlej poznámky';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nový priečinok';
  @override
  String get folderPickerEmpty => 'Zatiaľ žiadny priečinok';
  @override
  String get folderPickerFilter => 'Filtrovať priečinky';
  @override
  String get listFolderTitle => 'Priečinok zoznamov';
  @override
  String get attachmentsFolderTitle => 'Priečinok príloh';

  // Trash (M1).
  @override
  String get trashEmpty => 'Kôš je prázdny';
  @override
  String get trashFilterHint => 'Filtrovať podľa názvu';
  @override
  String get trashNoMatches => 'Nič sa nenašlo';
  @override
  String get trashEmptyAction => 'Vyprázdniť koš';
  @override
  String get trashEmptyConfirm =>
      'Toto trvalo vymaže všetko, čo je v koši, vrátane prvkov, ktoré Niman '
      'tam nedal.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name sa trvalo vymaže (bez obnovenia)';
  @override
  String get trashDeletePermanently => 'Trvalo vymazať';
  @override
  String get trashActionFailed => 'Poznámku sa nepodarilo obnoviť ani zmazať';
  @override
  String get trashEmptyFailed => 'Kôš sa nepodarilo vysypať';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Otvorte priečinok Markdown poznámok ako knižnicu';
  @override
  String get openLibraryExisting => 'Otvoriť existujúcu';
  @override
  String get openLibraryCreate => 'Vytvoriť novú';
  @override
  String get openLibraryCreateTitle => 'Vytvoriť novú knižnicu';
  @override
  String get openLibraryFolderName => 'Názov priečinoku';
  @override
  String get openLibraryChooseFolder => 'Vybrať priečinok knižnice';
  @override
  String get openLibraryNoneInDocuments =>
      'Zatiaľ tu nie je žiadna knižnica: vytvorte ju.';
  @override
  String get openLibraryChooseParent =>
      'Vybrať priečinok, do ktorého sa knižnica vytvorí';
  @override
  String get openLibraryUnsupported =>
      'Tento priečinok nie je podporovaný. Vyberte priečinok z úložiska '
      'zariadenia.';
  @override
  String get indexingTitle => 'Indexujem…';
  @override
  String get indexingPartial =>
      'Indexovanie stále beží: výsledky môžu byť neúplné.';
  @override
  String indexingCount(int done, int total) => '$done / $total poznámok';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Vaše knižnice';
  @override
  String get libraryUnreachable => 'Nedostupná';
  @override
  String get libraryOpenedToday => 'Otvorené dnes';
  @override
  String get libraryOpenedYesterday => 'Otvorené včera';
  @override
  String libraryOpenedDaysAgo(int days) => 'Otvorené pred $days dňami';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Otvorené ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Otvorené teraz';
  @override
  String get switchLibraryTitle => 'Prepnúť knižnicu';
  @override
  String get libraryForget => 'Zabudnúť';
  @override
  String libraryForgetTitle(String name) => 'Zabudnúť na „$name”?';
  @override
  String get libraryForgetExplained =>
      'Zmizne z tohto zoznamu. Priečinok, poznámky a nastavenia knižnice '
      'zostanú nedotknuté, a opätovné otvorenie vráti na miesto.';

  @override
  String get libraryForgetOpenExplained =>
      'Táto knižnica je teraz otvorená: najprv sa zatvorí a potom zmizne zo '
      'zoznamu. Priečinok, poznámky a nastavenia knižnice v nej zostávajú '
      'nedotknuté a opätovné otvorenie ju vráti späť.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Povoliť prístup k súborom';
  @override
  String get storageAccessNeeded =>
      'Niman nemôže čítať vaše poznámky bez „Prístup ku všetkým súborom”. '
      'Povolete ho na otvorenie knižnice.';
  @override
  String get storageAccessExplained =>
      'Niman číta vaše poznámky ako obyčajné súbory, takže Android musí dať '
      'prístup ku všetkým súborom. Niečo sa neposiela a číta sa len priečinok '
      'vybranej knižnice.';
  @override
  String folderAccessDenied(Object error) =>
      'Systém nepovolil prístup k priečinku: $error';
  @override
  String folderPickFailed(Object error) => 'Výber priečinku zlyhal: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Cesta knižnice';
  @override
  String get reindexTitle => 'Preindexovať teraz';
  @override
  String get reindexDone => 'Preindexovanie dokončené';
  @override
  String get reindexFailed => 'Knižnicu sa nepodarilo znova načítať';
  @override
  String get closeLibraryTitle => 'Zavrieť knižnicu';
  @override
  String get exportLogTitle => 'Exportovať diagnostické záznamy';
  @override
  String get exportLogSubtitle =>
      'Uložte zaznamenané udalosti do súboru, ktorý vyberiete';
  @override
  String get exportLogEmpty => 'Buffer diagnostických záznamov je prázdny';
  @override
  String get quickNoteUnset => 'Nenastavené';
  @override
  String exportLogDone(Object target) =>
      'Diagnostické záznamy exportované do $target';
  @override
  String exportLogFailed(Object error) => 'Export zlyhal: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Žiadny presný výsledok celého slova pre „$term”';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Nahrádzané $occurrences výskytov „$term” v $notes poznámkach';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped otvorených poznámok vynechaných)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Žiadny presný výsledok celého slova pre „$term”'
      '${only == null ? '' : ' sa nenašiel v $only'}';
  @override
  String get replaceScopeWholeLibrary => 'celá knižnica';
  @override
  String replaceScopeNote(String note) => 'v $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'v 1 poznámke' : 'v $count poznámkach';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 poznámku nešlo zapísať)'
      : count >= 2 && count <= 4
      ? ' ($count poznámky nešlo zapísať)'
      : ' ($count poznámok nešlo zapísať)';

  // About (issue #80).
  @override
  String get versionTitle => 'Verzia';
  @override
  String get changelogTitle => 'Changelog';
  @override
  String get changelogEmpty => 'Záznamy changelogu nie sú dostupné';
  @override
  String get changelogProjectsNotice =>
      'Projekty sú v intenzívnom vývoji: ich fungovanie sa v ďalších '
      'aktualizáciách ešte môže zmeniť.';

  @override
  String changelogWhatsNew(String version) => 'Novinky vo verzii $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'História';
  @override
  String get noteMenuTooltip => 'Akcie poznámky';
  @override
  String get historyCurrentVersion => 'Aktuálna verzia';
  @override
  String get historyCurrentSubtitle => 'Poznámka v súčasnej podobe';
  @override
  String get historyToday => 'Dnes';
  @override
  String get historyYesterday => 'Včera';
  @override
  String get historyReasonSession => 'pred úpravami';
  @override
  String get historyReasonInterval => 'počas úprav';
  @override
  String get historyReasonRestore => 'pred obnovením';
  @override
  String get historyReasonSync => 'pred synchronizáciou';
  @override
  String get historyReasonReplace => 'pred nahradením';
  @override
  String get historyReasonExternal => 'zmenené mimo Niman';
  @override
  String get historyReasonUnknown => 'nájdená';
  @override
  String get historySyncBase => 'základ synchronizácie';
  @override
  String get historyEmpty =>
      'Zatiaľ žiadne verzie. Niman jednu uchová, keď začnete poznámku '
      'upravovať, a potom najviac jednu za pár minút, kým píšete.';
  @override
  String historyKept(int kept, int limit) => 'Uchované verzie: $kept z $limit';
  @override
  String get historyBaseKept => 'Základ synchronizácie sa uchová aj nad limit.';
  @override
  String get historyOff =>
      'História je pre túto knižnicu vypnutá (Nastavenia, Kôš a kronológia).';
  @override
  String get historyKeepAction => 'Ponechať túto verziu…';
  @override
  String get historyKeepTitle => 'Ponechať verziu ako';
  @override
  String historyKeptDone(String name) => 'Ponechané ako "$name"';
  @override
  String get historyReasonKept => 'ponechané ručne';
  @override
  String get historyKeptRelease => 'Prestať ponechávať';
  @override
  String get historyCompareTooltip => 'Porovnať dve verzie';
  @override
  String get historyCompareAction => 'Porovnať';
  @override
  String get historyComparePick => 'Vyberte dve verzie na porovnanie';
  @override
  String get historyCompareVersionsSubtitle =>
      'Čo sa zmenilo od staršej verzie k novšej';
  @override
  String get historyLoadFailed => 'Históriu sa nepodarilo načítať';
  @override
  String get historyCompareSubtitle => 'Porovnané s aktuálnou verziou';
  @override
  String get historyTabChanges => 'Zmeny';
  @override
  String get historyTabVersion => 'Verzia';
  @override
  String get historyNoChanges => 'Rovnaký text ako aktuálna verzia.';
  @override
  String get historyRestoreAction => 'Obnoviť túto verziu';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Obnoviť verziu uloženú $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Aktuálny text sa najprv uloží do histórie, takže sa môžete '
      'kedykoľvek vrátiť.';
  @override
  String get historyRestoreConfirm => 'Obnoviť';
  @override
  String historyRestored(String when) => 'Obnovená verzia uložená $when';
  @override
  String get historyRestoreFailed => 'Verziu sa nepodarilo obnoviť';
  @override
  String get actionUndo => 'Späť';
  @override
  String diffLineRange(int start, int end) => 'Riadky $start–$end';
  @override
  String diffLineSingle(int line) => 'Riadok $line';
  @override
  String diffUnchanged(int count) => switch (count) {
    1 => '1 nezmenený riadok',
    >= 2 && <= 4 => '$count nezmenené riadky',
    _ => '$count nezmenených riadkov',
  };
  @override
  String get historyTakeHunk => 'Obnoviť tu';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Obnoviť 1 zmenu' : 'Obnoviť $count zmien';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Vybrané zmeny sa vrátia k textu tejto verzie. Poznámka v súčasnej '
      'podobe sa najprv uchová ako verzia, takže to môžeš vrátiť späť.';
  @override
  String get historyNoteChangedReloaded =>
      'Poznámka sa zmenila, kým si tu bol — porovnanie bolo aktualizované.';
  @override
  String get historyVersionsTitle => 'Počet uchovaných verzií';
  @override
  String get historyVersionsSubtitle => 'Pre každú poznámku';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Žiadne' : '$count';
  @override
  String get historyIntervalTitle => 'Nová verzia najviac každých';
  @override
  String get historyIntervalSubtitle =>
      'Počas písania; začiatok úprav poznámky vždy jednu uchová';
  @override
  String get historyIntervalOff => 'Neuchovávajú sa žiadne verzie';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Prepis';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Žiadny';
  @override
  String get transcriptionLanguageTitle => 'Jazyk';
  @override
  String get transcriptionLanguageSubtitle =>
      'Jazyk, ktorým sa vo vašich nahrávkach hovorí. Zadať ho je presnejšie '
      'ako ho nechať rozpoznať.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Ako aplikácia ($language)';
  @override
  String get transcriptionLanguageDetect => 'Rozpoznať automaticky';
  @override
  String get transcriptionModelsTitle => 'Modely prepisu';
  @override
  String transcriptionModelsUsed(String size) => 'Využité $size';
  @override
  String get transcriptionModelsInstalled => 'Stiahnuté';
  @override
  String get transcriptionModelsDownloading => 'Sťahuje sa';
  @override
  String get transcriptionModelsAvailable => 'Dostupné';
  @override
  String get transcriptionModelsFooter =>
      'Modely zostávajú v úložisku aplikácie v tomto zariadení. Nekopírujú sa '
      'do knižnice ani sa nesynchronizujú.';
  @override
  String get transcriptionModelDefault => 'Predvolený';
  @override
  String get transcriptionModelSlow => 'Pomalý';
  @override
  String get transcriptionModelHintTiny => 'Najrýchlejší, najmenej presný';
  @override
  String get transcriptionModelHintBase => 'Dobrý pomer rýchlosti a presnosti';
  @override
  String get transcriptionModelHintSmall => 'Presnejší, približne 3× pomalší';
  @override
  String get transcriptionModelHintMedium => 'Veľmi presný, v telefóne pomalý';
  @override
  String get transcriptionModelHintLarge =>
      'Najpresnejší, potrebuje veľa pamäte';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Odstrániť model $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Uvoľní sa $size. Model si môžete neskôr stiahnuť znova.';
  @override
  String get downloadFailed =>
      'Stiahnutie zlyhalo. Skontrolujte pripojenie a skúste to znova.';
  @override
  String get actionRetry => 'Skúsiť znova';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Pripojenie sa prerušilo, skúša sa znova…';
  @override
  String downloadPaused(String progress) => 'Pozastavené na $progress';
  @override
  String get actionResume => 'Pokračovať';
  @override
  String get audioTranscribe => 'Prepísať';
  @override
  String get audioTrim => 'Skrátiť';
  @override
  String get audioTrimWavOnly => 'Skrátiť sa dajú len klipy WAV';
  @override
  String get audioTrimFailed => 'Klip sa nepodarilo skrátiť.';
  @override
  String get audioTrimReplaced => 'Nahradené. Pôvodný klip je v koši.';
  @override
  String get audioTranscriptNote => 'Uložiť prepis ako poznámku';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name už existuje. Nahradiť?';
  @override
  String get audioTranscriptNoteFailed => 'Poznámku sa nepodarilo uložiť.';
  @override
  String get audioTranscribeUnsupported => 'V tomto zariadení len nahrávky WAV';
  @override
  String get transcriptionQueued => 'V poradí';
  @override
  String get transcriptionPreparing => 'Pripravuje sa zvuk…';
  @override
  String transcriptionRunning(int percent) => 'Prepisuje sa… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Sťahuje sa $model · $percent %';
  @override
  String get transcriptionSaved => 'Prepis bol pridaný do popisu';
  @override
  String get transcriptionNoSpeech =>
      'V tejto nahrávke sa nerozpoznala žiadna reč';
  @override
  String get transcriptionFailed => 'Prepis zlyhal';
  @override
  String get transcriptionPickModelTitle => 'Vyberte model';
  @override
  String get transcriptionPickModelBody =>
      'Prepis prebieha v tomto zariadení a nahrávka sa nikam neodosiela. '
      'Model sa sťahuje len raz.';
  @override
  String get transcriptionPickModelAction => 'Stiahnuť a prepísať';
  @override
  String get transcriptionModelRecommended => 'Odporúčaný';
  @override
  String get transcriptionExistingTitle => 'Táto nahrávka už má popis';
  @override
  String get transcriptionExistingBody =>
      'Nahradiť ho prepisom, alebo prepis pridať pod neho?';
  @override
  String get transcriptionAppend => 'Pridať pod';
  @override
  String get transcriptionReplace => 'Nahradiť';
  @override
  String get settingsSectionSync => 'Synchronizácia';
  @override
  String get syncNotConfigured => 'Pre túto knižnicu nie je nastavená';
  @override
  String get syncNeverSynced => 'Ešte nesynchronizovaná';
  @override
  String syncLastSynced(String when) => 'Synchronizovaná $when';
  @override
  String get syncRunning => 'Synchronizuje sa…';
  @override
  String syncScreenSubtitle(String library) => 'Knižnica $library';
  @override
  String get syncUrlLabel => 'Adresa priečinka';
  @override
  String get syncUrlRequired => 'Zadajte adresu servera';
  @override
  String get syncUrlHint =>
      'Priečinok musí existovať. Skopírujte adresu tak, ako ju '
      'zobrazuje server.';
  @override
  String get syncBackendWebdav => 'Server WebDAV';
  @override
  String get syncBackendFolder => 'Lokálny priečinok';
  @override
  String get syncFolderLabel => 'Priečinok';
  @override
  String get syncFolderChoose => 'Vybrať priečinok…';
  @override
  String get syncFolderHint =>
      'Priečinok na tomto zariadení, ktorý synchronizuje iný nástroj — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Knižnica sa s ním '
      'synchronizuje ako so serverom.';
  @override
  String get syncFolderRequired => 'Najprv vyberte priečinok';
  @override
  String get syncHttpWarning =>
      'Nešifrované pripojenie: v poriadku cez VPN alebo v '
      'lokálnej sieti.';
  @override
  String get syncUserLabel => 'Používateľ';
  @override
  String get syncUserHint =>
      'Nechajte prázdne, ak server nevyžaduje prihlasovacie '
      'údaje.';
  @override
  String get syncPasswordLabel => 'Heslo';
  @override
  String get syncPasswordHint =>
      'Uložené v kľúčenke tohto zariadenia, nikdy v súboroch '
      'knižnice.';
  @override
  String get syncPasswordKeepHint =>
      'Nechajte prázdne, ak chcete ponechať uložené heslo.';
  @override
  String get syncShowPassword => 'Zobraziť heslo';
  @override
  String get syncHidePassword => 'Skryť heslo';
  @override
  String get syncTestAction => 'Otestovať pripojenie';
  @override
  String get syncTesting => 'Testuje sa…';
  @override
  String get syncRetargetWarning =>
      'S novou adresou alebo používateľom začne ďalšia '
      'synchronizácia odznova ako prvá.';
  @override
  String get syncTestOk => 'Pripojenie funguje';
  @override
  String get syncModeFull => 'Úplný režim';
  @override
  String get syncModeCompatible => 'Kompatibilný režim';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Čítanie, zápis a mazanie';
  @override
  String get syncCapEtags => 'Odtlačky súborov (ETag)';
  @override
  String get syncCapNoEtags => 'Bez odtlačkov súborov (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Porovnáva veľkosť a dátum; pri pochybnostiach sťahuje '
      'znova';
  @override
  String get syncCapGuarded => 'Chránené zápisy';
  @override
  String get syncCapUnguarded => 'Nechránené zápisy';
  @override
  String get syncCapUnguardedDetail =>
      'Tesne pred zápisom skontroluje súbor na serveri';
  @override
  String get syncCapMove => 'Premenúva bez opätovného nahrávania';
  @override
  String get syncCapNoMove => 'Bez premenovania na serveri';
  @override
  String get syncCapNoMoveDetail =>
      'Premenovanie sa zmení na vymazanie a nové nahranie';
  @override
  String get syncCompatibleNote =>
      'V kompatibilnom režime funguje synchronizácia rovnako, '
      'len s niekoľkými požiadavkami navyše.';
  @override
  String get syncTestInvalidUrl => 'Neplatná adresa';
  @override
  String get syncTestInvalidUrlHint =>
      'Zadajte adresu http:// alebo https:// bez používateľa a '
      'hesla.';
  @override
  String get syncTestOffline => 'Server je nedostupný';
  @override
  String get syncTestOfflineHint =>
      'Je zapnutá VPN? Adresa 10.x alebo 192.168.x funguje len z '
      'tej istej siete.';
  @override
  String get syncTestAuth => 'Používateľ alebo heslo boli odmietnuté';
  @override
  String get syncTestAuthHint => 'Skontrolujte ich a otestujte znova.';
  @override
  String get syncTestNotFound => 'Priečinok neexistuje';
  @override
  String get syncTestNotFoundHint =>
      'Vytvorte ho na serveri alebo opravte adresu.';
  @override
  String get syncTestUnsupported => 'Nie je to priečinok WebDAV';
  @override
  String get syncTestUnsupportedHint => 'Server odpovedá, ale nie ako WebDAV.';
  @override
  String get syncTestFailed => 'Test sa nepodaril';
  @override
  String get syncSaveFailed =>
      'Nastavenia sa nepodarilo uložiť: heslo sa sem nepodarilo uložiť.';
  @override
  String get syncTestCertificate => 'Certifikátu sa nedá dôverovať';
  @override
  String get syncTestCertificateHint =>
      'Certifikát sa nedá overiť. Dôverujte mu len vtedy, keď jeho odtlačok '
      'zodpovedá tomu, ktorý zobrazuje server.';
  @override
  String get syncCertTrustTitle => 'Dôverovať tomuto certifikátu?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certifikát pre $host sa nedá overiť.\n\nOdtlačok '
      'SHA-256:\n$fingerprint\n\nDôverujte mu len vtedy, keď je to '
      'certifikát, ktorý očakávate. Niman prijme pre tento cieľ iba '
      'tento certifikát a žiadny iný.';
  @override
  String get syncCertTrustAction => 'Dôverovať tomuto certifikátu';
  @override
  String get syncCertTrustedTitle => 'Certifikátu sa dôveruje';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Zabudnúť tento certifikát?';
  @override
  String get syncCertForgetBody =>
      'Tento cieľ sa znova overí proti úložisku certifikátov zariadenia a '
      'samopodpísaný certifikát bude treba potvrdiť ešte raz. Nič iné sa '
      'nemení.';
  @override
  String get syncCertForgetAction => 'Zabudnúť';
  @override
  String get syncNowAction => 'Synchronizovať teraz';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adresa, používateľ a heslo';
  @override
  String get syncRetestTitle => 'Otestovať server znova';
  @override
  String syncProbedAgo(String when) => 'Posledný test $when';
  @override
  String get syncDisconnectTitle => 'Odpojiť túto knižnicu';
  @override
  String get syncDisconnectSubtitle => 'Súbory zostanú tu aj na serveri';
  @override
  String get syncDisconnectConfirmTitle => 'Odpojiť synchronizáciu?';
  @override
  String get syncDisconnectConfirmBody =>
      'Táto knižnica sa na tomto zariadení prestane '
      'synchronizovať. Nevymaže sa žiadny súbor, ani tu, ani na '
      'serveri. Ak ju znova pripojíte, prvá synchronizácia začne '
      'odznova.';
  @override
  String get syncDisconnectConfirm => 'Odpojiť';
  @override
  String get syncFirstTitle => 'Prvá synchronizácia';
  @override
  String get syncFirstIntro => 'Knižnica porovnaná s priečinkom na serveri:';
  @override
  String get syncFirstUpload => 'Na nahratie';
  @override
  String get syncFirstDownload => 'Na stiahnutie';
  @override
  String get syncFirstBoth => 'Na oboch stranách';
  @override
  String get syncFirstBothHint =>
      'Rovnaké: bez prenosu. Rozdielne: na vyriešenie';
  @override
  String get syncFirstNoDelete =>
      'Prvá synchronizácia nič nevymaže, ani tu, ani na serveri.';
  @override
  String get syncStartAction => 'Spustiť';
  @override
  String syncMassTrashTitle(int count) => count == 1
      ? 'Presunúť 1 súbor do koša?'
      : count >= 2 && count <= 4
      ? 'Presunúť $count súbory do koša?'
      : 'Presunúť $count súborov do koša?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Na serveri chýba $count z $total synchronizovaných '
      'súborov. Zvyčajne to znamená nesprávnu adresu, '
      'nepripojený disk NAS alebo omylom vyprázdnený priečinok.';
  @override
  String get syncMassTrashHint =>
      'Ak ste ich naozaj vymazali na inom zariadení, potvrďte: '
      'tu sa presunú do koša.';
  @override
  String get syncMassTrashConfirm => 'Presunúť do koša';
  @override
  String syncMassDeleteTitle(int count) => count == 1
      ? 'Vymazať 1 súbor zo servera?'
      : count >= 2 && count <= 4
      ? 'Vymazať $count súbory zo servera?'
      : 'Vymazať $count súborov zo servera?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Tu chýba $count z $total synchronizovaných súborov. Ak '
      'ste ich nevymazali vy, zrušte akciu a skontrolujte '
      'priečinok knižnice.';
  @override
  String get syncMassDeleteConfirm => 'Vymazať zo servera';
  @override
  String get syncStageConnecting => 'Pripája sa k serveru…';
  @override
  String get syncStageComparing => 'Porovnáva sa so serverom…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synchronizácia · $done z $total';
  @override
  String get syncStatusWarnings => 'Synchronizovaná s upozorneniami';
  @override
  String syncConflictsHeader(int count) => 'Zmenené tu aj na serveri · $count';
  @override
  String get syncConflictHint => 'Žiadna z verzií nebola zmenená';
  @override
  String get syncResolveAction => 'Vyriešiť';
  @override
  String syncFailuresHeader(int count) => 'Nesynchronizované · $count';
  @override
  String get syncFailuresHint => 'Skúsia sa znova pri ďalšej synchronizácii';
  @override
  String get syncAbortAuth => 'Server odmietol heslo';
  @override
  String get syncAbortMissingPassword => 'Nie je uložené žiadne heslo';
  @override
  String get syncAbortOffline => 'Server je nedostupný';
  @override
  String get syncAbortRemoteMissing => 'Priečinok na serveri už neexistuje';
  @override
  String get syncAbortUnsupported => 'Server už nefunguje ako WebDAV';
  @override
  String get syncAbortFailed => 'Synchronizácia sa nepodarila';
  @override
  String get syncAbortNotConfirmed => 'Synchronizácia zrušená';
  @override
  String get syncAbortNothingTouched =>
      'Žiadny súbor nebol zmenený. Vaše zmeny zostanú tu až do '
      'ďalšej úspešnej synchronizácie.';
  @override
  String syncLastSuccess(String when) =>
      'Posledná úspešná synchronizácia $when';
  @override
  String get syncNoSuccessYet => 'Zatiaľ žiadna úspešná synchronizácia';
  @override
  String get syncUpdatePasswordAction => 'Aktualizovať heslo';
  @override
  String get syncRetryAction => 'Skúsiť znova';
  @override
  String get syncOpenSettingsAction => 'Nastavenia';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synchronizovaná · 1 súbor vymazaný inde je v koši'
      : count >= 2 && count <= 4
      ? 'Synchronizovaná · $count súbory vymazané inde sú v koši'
      : 'Synchronizovaná · $count súborov vymazaných inde je v koši';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synchronizovaná · 1 konflikt na vyriešenie'
      : count >= 2 && count <= 4
      ? 'Synchronizovaná · $count konflikty na vyriešenie'
      : 'Synchronizovaná · $count konfliktov na vyriešenie';
  @override
  String get syncShowAction => 'Zobraziť';
  @override
  String get syncConflictTitle => 'Vyriešiť konflikt';
  @override
  String get syncConflictBinary =>
      'Nie je to textový súbor: vyberte, ktorú kópiu ponechať.';
  @override
  String get syncConflictKeepNote =>
      'Kópia, ktorú neponecháte, zostane v histórii poznámky.';
  @override
  String get syncKeepLocal => 'Ponechať verziu zariadenia';
  @override
  String get syncKeepRemote => 'Ponechať verziu servera';
  @override
  String get syncConflictLoadFailed => 'Obe verzie sa nepodarilo načítať';
  @override
  String get syncResolveFailed => 'Konflikt sa nepodarilo vyriešiť';
  @override
  String get syncResolved => 'Konflikt vyriešený';
  @override
  String get syncConflictMoved =>
      'Jedna z verzií sa medzitým zmenila: konflikt bol načítaný znova, '
      'vyberte znova.';
  @override
  String get syncSectionWhen => 'Kedy synchronizovať';
  @override
  String get syncAutoTitle => 'Automaticky';
  @override
  String get syncAutoSubtitle => 'Po úpravách, pri otvorení a v intervaloch';
  @override
  String get syncIntervalTitle => 'Kontrolovať server každých';
  @override
  String get syncIntervalSubtitle => 'Len keď je aplikácia otvorená';
  @override
  String get syncIntervalDialogBody =>
      'Aby ste videli zmeny urobené na iných zariadeniach, kým je aplikácia '
      'otvorená. Pri „Nikdy” len po úpravách a pri otvorení.';
  @override
  String syncIntervalMinutes(int count) => switch (count) {
    1 => '1 minúta',
    >= 2 && <= 4 => '$count minúty',
    _ => '$count minút',
  };
  @override
  String get syncIntervalNever => 'Nikdy';
  @override
  String get syncWifiOnlyTitle => 'Len cez Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Na mobilných dátach synchronizovať len ručne';
  @override
  String syncPendingChanges(int count) => switch (count) {
    1 => '1 zmena čaká',
    >= 2 && <= 4 => '$count zmeny čakajú',
    _ => '$count zmien čaká',
  };
  @override
  String syncRetryIn(String wait) => 'ďalší pokus o $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Čaká sa na Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Čaká sa na pripojenie';
  @override
  String get syncMobileDataHint =>
      '„Synchronizovať teraz” aj tak použije mobilné dáta.';
  @override
  String get syncQueueKeptHint =>
      'Zmeny tu zostanú, aj keď aplikáciu zavriete, a odídu samy, keď server '
      'odpovie.';
  @override
  String get syncAutoPaused => 'Automatická synchronizácia je pozastavená';
  @override
  String get syncPausedAuthHint =>
      'Pokračuje, keď aktualizujete heslo alebo synchronizujete ručne.';
  @override
  String get syncPausedServerHint =>
      'Pokračuje, keď opravíte adresu alebo synchronizujete ručne.';
  @override
  String get syncPausedConfirmHint =>
      '„Synchronizovať teraz” ukáže, čo by sa odstránilo, a najprv sa spýta.';
  @override
  String get syncNeedsConfirmation => 'Čaká sa na vaše potvrdenie';
  @override
  String get syncMergeIntro =>
      'Úpravy, ktoré sa neprekrývajú, sú už zlúčené; tam, kde sa prekrývajú, '
      'vyberte, čo ponechať.';
  @override
  String get syncMergeClean => 'Obe verzie sa zlúčia samy: nič sa neprekrýva.';
  @override
  String get syncMergeNoBase =>
      'Chýba spoločná verzia na zlúčenie: všade, kde sa obe kópie líšia, '
      'vyberáte vy.';
  @override
  String syncMergeOverlap(int index, int total) => 'Prekryv $index z $total';
  @override
  String get syncMergeFromLocal => 'Z tohto zariadenia';
  @override
  String get syncMergeFromRemote => 'Zo servera';
  @override
  String get syncMergeRemovedLines => 'Odstránené riadky';
  @override
  String get syncMergeAbsentLines => 'Nie je v tejto kópii';
  @override
  String get syncMergeKeepLocal => 'Moje';
  @override
  String get syncMergeKeepRemote => 'Servera';
  @override
  String get syncMergeKeepBoth => 'Oboje';
  @override
  String get syncMergeSave => 'Uložiť zlúčenie';
  @override
  String get syncMergeKeepWhole => 'Alebo ponechať jednu celú kópiu';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Preskočiť';
  @override
  String get welcomeNext => 'Ďalej';
  @override
  String get welcomeBack => 'Späť';
  @override
  String get welcomeStart => 'Začať písať';
  @override
  String get welcomeClose => 'Zavrieť';
  @override
  String get welcomeNotesTitle => 'Tvoje poznámky sú súbory';
  @override
  String get welcomeNotesBody =>
      'Jedna poznámka je jeden súbor .md v priečinkoch, ktoré si '
      'vyberieš. Žiadny účet a žiadny náš formát: zostávajú tvoje aj bez '
      'Nimanu a synchronizujú sa s tvojím serverom.';
  @override
  String get welcomeModesTitle => 'Píš, ako ti vyhovuje';
  @override
  String get welcomeModesBody =>
      'Vidíš poznámku naformátovanú už pri písaní, alebo píšeš jej '
      'Markdown. Pomocou [[ odkážeš na inú poznámku; vzorce a diagramy '
      'sa kreslia samy.';
  @override
  String get welcomeKindsTitle => 'Poznámka môže byť aj niečo viac';
  @override
  String get welcomeKindsBody =>
      'Nákupný zoznam, tabuľa, balíček kartičiek, prezentácia. Mení sa '
      'len pohľad: súbor zostáva poznámkou.';
  @override
  String get welcomeWorkTitle => 'Pusti sa do niečoho veľkého';
  @override
  String get welcomeWorkBody =>
      'Projekt drží pohromade román, kurz, záverečnú prácu alebo '
      'softvér. Na tabuli rozmiestniš poznámky a obrázky a prepojíš ich '
      'šípkami.';
  @override
  String get welcomeReadTitle => 'Čítaj a uč sa';
  @override
  String get welcomeReadBody =>
      'PDF, knihy a komiksy sa otvoria tam, kde tvoje čítanie skončilo. '
      'Čo zvýrazníš, ide do poznámky a môže sa stať kartičkami na '
      'opakovanie.';
  @override
  String get welcomeDaysTitle => 'Maj prehľad o svojich dňoch';
  @override
  String get welcomeDaysBody =>
      'Úlohy s termínmi a pripomienkami, jedna poznámka denne v denníku, '
      'udalosti v kalendári. Domov zhromaždí, čo dnes potrebuješ.';
  @override
  String get welcomeQuestionTitle => 'Písal si už niekedy Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Toto určuje len to, ako aplikácia štartuje. Akýkoľvek editor '
      'môžeš kedykoľvek zapnúť alebo vypnúť v Nastavenia → Editor.';
  @override
  String get welcomeAnswerNone => 'Nikdy';
  @override
  String get welcomeAnswerNoneHint =>
      'Živý editor, a zdroj Markdown sa neponúka, kým ho nezapneš.';
  @override
  String get welcomeAnswerSome => 'Trochu';
  @override
  String get welcomeAnswerSomeHint =>
      'Živý editor otvára poznámky; zdroj Markdown je o jeden '
      'prepínač ďalej.';
  @override
  String get welcomeAnswerFluent => 'Stále';
  @override
  String get welcomeAnswerFluentHint =>
      'Zdroj Markdown, tak ako aplikácia prichádza.';
  @override
  String get welcomeTourOffer => 'Ukáž mi aplikáciu';
  @override
  String get welcomeTourOfferNote =>
      'Prehliadka začne, keď je tvoja prvá knižnica otvorená, a '
      'ukazuje na skutočné ovládacie prvky.';
  @override
  String get welcomeDeckCommand => 'Čo Niman vie';
  @override
  String get welcomeTourCommand => 'Prejsť si aplikáciu';
  @override
  String get tourDone => 'Hotovo';
  @override
  String get tourOfferTitle => 'Mám ťa previesť?';
  @override
  String get tourOfferBody =>
      'Niekoľko krokov aplikáciou, ktoré ukazujú na skutočné '
      'ovládacie prvky. Môžeš sa zastaviť pri ktoromkoľvek kroku a '
      'neskôr pokračovať z palety príkazov.';
  @override
  String get tourOfferYes => 'Ukáž mi';
  @override
  String get tourOfferNo => 'Teraz nie';
  @override
  String get tourTreeTitle => 'Tvoja knižnica';
  @override
  String get tourTreeBody =>
      'Toto je priečinok, ktorý si vybral, priečinok po priečinku. '
      'Všetko, čo urobíš so súborom mimo Nimana, sa tu objaví, hneď '
      'ako dorazí.';
  @override
  String get tourCreateTitle => 'Vytvor poznámku';
  @override
  String get tourCreateBody =>
      'Poznámky, zoznamy, hlasové poznámky, šablóny, priečinky a rýchla '
      'poznámka začínajú tu.';
  @override
  String get tourNoteTitle => 'Jedna poznámka naraz';
  @override
  String get tourNoteBody =>
      'Poznámka na obrazovke; tie, ktoré si otvoril, zostávajú v '
      'kartách nad ňou, a v širokom okne sa vedľa môže otvoriť '
      'druhý panel.';
  @override
  String get tourModesTitle => 'Tri spôsoby písania';
  @override
  String get tourModesBody =>
      'Píš zdroj Markdown, píš ho tak, ako sa číta, alebo si ho '
      'prečítaj — tento prepínač je pre každú poznámku a nastavenie '
      'knižnice rozhoduje, čo sa otvorí.';
  @override
  String get tourToolbarTitle => 'Panel nástrojov';
  @override
  String get tourToolbarBody =>
      'Formátovanie na riadku, na ktorom si, a rovnaké akcie po '
      'kliknutí pravým tlačidlom. Každý prvok, ktorý Niman číta, je '
      'v ťaháku.';
  @override
  String get tourCheatsheetTitle => 'Každý prvok, písaný vedľa';
  @override
  String get tourCheatsheetBody =>
      'Toto je ťahák. Každý príklad sa dá skopírovať a Vložiť ho '
      'vloží do poznámky, ktorú máš otvorenú.';
  @override
  String get tourCheatsheetOpen => 'Otvoriť ho';
  @override
  String get tourDockTitle => 'Osnova, značky, história';
  @override
  String get tourDockBody =>
      'Osnova poznámky, jej značky a jej minulé verzie, vedľa. V '
      'telefóne ponuka poznámky otvorí tie isté tri.';
  @override
  String get tourLibraryTitle => 'Ponuka knižnice';
  @override
  String get tourLibraryBody =>
      'Tvoja knižnica je pomenovaná na začiatku panela. Jej ponuka otvorí '
      'inú knižnicu, ukáže synchronizáciu, naimportuje priečinok a zavrie '
      'túto.';
  @override
  String get tourPlacesBody =>
      'Domov, Poznámky, Úlohy, Denník, Knihy, Štúdium, Projekty a '
      'Štatistiky, každé so svojím názvom. Pravý klik na jedno otvorí '
      'jeho ponuku: otvoriť ho vedľa poznámok, alebo ho skryť z panela.';
  @override
  String get tourBarBody =>
      'Štyri miesta, ktoré používaš najviac; vyberajú ich Nastavenia → '
      'Navigácia. Ostatné sú pod Viac.';
  @override
  String get tourColumnTitle => 'Stĺpec pre každé miesto';
  @override
  String get tourColumnBody =>
      'Vedľa poznámok má každé miesto vlastný stĺpec: strom Poznámok, '
      'pohľady Úloh, mesiac Denníka, police Kníh, balíčky Štúdia. '
      'Stlačenie miesta, na ktorom si, ho ukáže alebo skryje.';
  @override
  String get tourSearchBody =>
      'Poznámky, úlohy, príkazy a nastavenia v jednom vyhľadávaní: píš, a '
      'skočíš na jedno z nich alebo ho spustíš.';
  @override
  String get tourCreatePhoneBody =>
      'Plus otvorí list Nové: poznámku, úlohu, udalosť, dnešný záznam '
      'denníka a ďalšie. Podržané urobí to, na čo miesto slúži.';
  @override
  String get tourMoreBody =>
      'Miesta, ktoré panel vynecháva, potom knižnica — prepnutie, '
      'synchronizácia, import, kôš — a Nastavenia.';
  @override
  String get tourNotePhoneBody =>
      'Poznámka na obrazovke. Otvorené poznámky zostávajú otvorené: číslo '
      'v jej paneli otvorí ich zoznam.';
  @override
  String welcomePageOf(int page, int of) => '$page z $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Zaškrtnúť vnorené políčka';
  @override
  String get cascadeChecklistSubtitle =>
      'Zaškrtnutie políčka zaškrtne aj tie vnorené pod ním. '
      'Odškrtnutie ich nechá tak.';
  @override
  String get linkPreviewTitle => 'Náhľad odkazov';
  @override
  String get linkPreviewSubtitle =>
      'Prejdite myšou nad odkaz v zobrazení čítania, alebo v editore '
      'podržte nad odkazom Ctrl (⌘ na Macu), a uvidíte poznámku, na ktorú '
      'odkazuje, v malej karte. Na dotykovej obrazovke odkaz v zobrazení '
      'čítania dlho stlačte.';
  @override
  String get linkPreviewOpen => 'Otvoriť';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Znovu zostaviť index';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Mysleli ste $fix?';
  @override
  String get templateHintNoFix =>
      'Oprava sa neponúka — text zostáva tak, ako je napísaný.';
  @override
  String get templateHintFixAction => 'Opraviť';
  @override
  String get templateHintDismissAction => 'Odhodiť';
  @override
  String templateProblems(int count) {
    if (count == 1) return '1 problém v tejto šablóne';
    if (count >= 2 && count <= 4) {
      return '$count problémy v tejto šablóne';
    }
    return '$count problémov v tejto šablóne';
  }
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Nadpisy v $named';
  @override
  String wikilinkBlocksIn(String named) => 'Bloky v $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Nadpisy v celej knižnici';
  @override
  String get wikilinkBlocksEverywhere => 'Bloky v celej knižnici';
  @override
  String wikilinkPlacesIn(String named) => 'Miesta v $named';
  @override
  String get wikilinkThisNote => 'táto poznámka';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Žiadny nadpis nezodpovedá „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Žiadny blok nezodpovedá „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Žiadna poznámka nezodpovedá „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Žiadny súbor nezodpovedá „$query“.';
  @override
  String get wikilinkNoHeading => 'táto poznámka nemá nadpis s týmto názvom';
  @override
  String get wikilinkNoBlock => 'táto poznámka nemá blok s týmto ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'žiadna poznámka v knižnici nemá takýto nadpis';
  @override
  String get wikilinkNoBlockAnywhere =>
      'žiadna poznámka v knižnici nemá blok s týmto ID';
  @override
  String get wikilinkNoNote => 'nič v knižnici nemá tento názov ani alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Strana sa vyberá, nepomenúva sa zo zoznamu: napíšte jej číslo.';
  @override
  String get wikilinkFooterMove => 'presunúť';
  @override
  String get wikilinkFooterOr => 'alebo';
  @override
  String get wikilinkFooterInsert => 'vložiť';
  @override
  String get wikilinkFooterClose => 'zavrieť';
  @override
  String get suggesterPageHint => 'napíšte číslo';
  @override
  String get suggesterChapterHint => 'pomenujte súbor v knihe';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'otvorené zložené zátvorky bez konca: nič túto zástupnú hodnotu '
      'nezatvára';
  @override
  String get templateProblemEmptyPlaceholder =>
      'prázdna zástupná hodnota: medzi zátvorkami nie je žiadne meno';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'neznáma zástupná hodnota „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” nemá označenie: na nič sa nepýta a zástupná hodnota zostáva '
      'stáť';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” nemá názov: nič nepočíta a zástupná hodnota zostáva stáť';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” neprijíma filtre: kurzor sa neumiestni a zástupná hodnota '
      'zostáva stáť';
  @override
  String get templateProblemUnclosedQuote =>
      'neuzavretá úvodzovka vo formáte dátumu: všetko za ňou sa číta ako bežný '
      'text';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'neznámy token dátumu „$token”';
  @override
  String get templateProblemEmptyFilter =>
      'prázdny filter: za „|” nie je žiadne meno';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” posúva dátum: posun prijímajú len $formats, a len pred '
      'akýmkoľvek iným filtrom';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” nie je posun dátumu: posun je počet a jednotka, ako „+7d” '
      'alebo „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” sa prichytí na $units, nie na „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” potrebuje číslo pre svoju šírku, a „$argument” ním nie je';
  @override
  String templateProblemUnknownFilter(String name) => 'neznámy filter „$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Celá obrazovka';
  @override
  String get commandInsertDiagram => 'Vložiť diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Všetkých $count druhov';

  @override
  String get diagramCommonKinds => 'Bežné druhy';

  @override
  String diagramOpensBuilder(String kind) => '$kind, otvorí návrhár';

  @override
  String diagramInsertsStarter(String kind) => '$kind, vloží šablónu';

  @override
  String get diagramKindFlowchart => 'Vývojový diagram';

  @override
  String get diagramHintFlowchart => 'Kroky a rozhodnutia';

  @override
  String get diagramKindSequence => 'Sekvencia';

  @override
  String get diagramHintSequence => 'Správy za sebou';

  @override
  String get diagramKindPie => 'Koláčový';

  @override
  String get diagramHintPie => 'Podiely celku';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Úlohy podľa dátumov';

  @override
  String get diagramKindMindMap => 'Myšlienková mapa';

  @override
  String get diagramHintMindMap => 'Nápady okolo témy';

  @override
  String get diagramKindTimeline => 'Časová os';

  @override
  String get diagramHintTimeline => 'Udalosti v poradí';

  @override
  String get diagramKindClass => 'Triedy';

  @override
  String get diagramHintClass => 'Typy a vzťahy';

  @override
  String get diagramKindState => 'Stavy';

  @override
  String get diagramHintState => 'Stavy a prechody';

  @override
  String get diagramKindEr => 'Entity a vzťahy';

  @override
  String get diagramHintEr => 'Entity a ich vzťahy';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Ľudia a systémy';

  @override
  String get diagramKindRequirement => 'Požiadavky';

  @override
  String get diagramHintRequirement => 'Potreby a ich splnenie';

  @override
  String get diagramKindJourney => 'Cesta používateľa';

  @override
  String get diagramHintJourney => 'Ako prebehla úloha';

  @override
  String get diagramKindGitGraph => 'Graf Gitu';

  @override
  String get diagramHintGitGraph => 'Vetvy a commity';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Karty v stĺpcoch';

  @override
  String get diagramKindQuadrant => 'Kvadrant';

  @override
  String get diagramHintQuadrant => 'Body na dvoch osiach';

  @override
  String get diagramKindXyChart => 'Graf XY';

  @override
  String get diagramHintXyChart => 'Stĺpce a čiary';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Toky medzi uzlami';

  @override
  String get diagramKindBlock => 'Blokový';

  @override
  String get diagramHintBlock => 'Bloky v mriežke';

  @override
  String get diagramKindPacket => 'Paket';

  @override
  String get diagramHintPacket => 'Polia podľa bitov';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Krivky na osiach';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Strom ako plochy';

  @override
  String get diagramKindArchitecture => 'Architektúra';

  @override
  String get diagramHintArchitecture => 'Služby a prepojenia';

  @override
  String get commandExpandSelection => 'Rozšíriť výber';

  @override
  String get commandShrinkSelection => 'Zúžiť výber';

  @override
  String get commandGoToHeading => 'Prejsť na nadpis';

  @override
  String get commandGoToLine => 'Prejsť na riadok';

  @override
  String get commandNextHeading => 'Ďalší nadpis';

  @override
  String get commandPreviousHeading => 'Predchádzajúci nadpis';

  @override
  String get commandToggleFold => 'Zbaliť alebo rozbaliť';

  @override
  String get commandFoldAll => 'Zbaliť všetko';

  @override
  String get commandUnfoldAll => 'Rozbaliť všetko';

  @override
  String goToLineHint(int line, int lines) =>
      'Riadok $line z $lines. Zadajte číslo riadka alebo riadok:stĺpec.';

  @override
  String get commandInsertTemplate => 'Vložiť šablónu';
  @override
  String get commandInsertColumns => 'Vložiť stĺpce';

  @override
  String get commandInsertEisenhower => 'Vložiť Eisenhowerovu maticu';

  @override
  String get eisenhowerMatrix => 'Eisenhowerova matica';

  @override
  String get commandInsertMindMap => 'Vložiť myšlienkovú mapu';

  @override
  String get commandConvertListToMindMap =>
      'Previesť zoznam na myšlienkovú mapu';
  @override
  String get commandMoveLineUp => 'Presunúť riadok nahor';
  @override
  String get commandMoveLineDown => 'Presunúť riadok nadol';
  @override
  String get commandDuplicateLineUp => 'Duplikovať riadok nahor';
  @override
  String get commandDuplicateLineDown => 'Duplikovať riadok nadol';
  @override
  String get commandDeleteLine => 'Odstrániť riadok';
  @override
  String get commandInsertLineBelow => 'Vložiť riadok pod';
  @override
  String get commandInsertLineAbove => 'Vložiť riadok nad';
  @override
  String get commandSelectLine => 'Vybrať riadok';

  @override
  String get commandFormatTable => 'Formátovať tabuľku';
  @override
  String get commandGoToMatchingBracket => 'Prejsť na zodpovedajúcu zátvorku';
  @override
  String get commandToggleComment => 'Prepnúť komentár';
  @override
  String get commandJoinLines => 'Spojiť riadky';
  @override
  String get commandUpperCase => 'Previesť na veľké písmená';
  @override
  String get commandLowerCase => 'Previesť na malé písmená';
  @override
  String get commandTitleCase => 'Previesť na veľké začiatočné písmená';
  @override
  String get commandSortLinesAscending => 'Zoradiť riadky vzostupne';
  @override
  String get commandSortLinesDescending => 'Zoradiť riadky zostupne';
  @override
  String get toolMindMapSubtitle =>
      'Nahradí zoznam na kurzore myšlienkovou mapou';

  @override
  String get toolMindMapNeedsList => 'Kurzor nie je v zozname';

  @override
  String get toolEisenhowerSubtitle => 'Mriežka naliehavých a dôležitých úloh';

  @override
  String get eisenhowerUrgent => 'Naliehavé';

  @override
  String get eisenhowerNotUrgent => 'Nenaliehavé';

  @override
  String get eisenhowerImportant => 'Dôležité';

  @override
  String get eisenhowerNotImportant => 'Nedôležité';

  @override
  String get toolNeedsEditor => 'Poznámka nie je otvorená v editore';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Rozpoznávanie textu';

  @override
  String get ocrIntro =>
      'Prečíta text naskenovaných PDF a obrázkov do poznámky vedľa '
      'nich. Všetko beží v tomto zariadení: jadro a každý jazyk sa '
      'stiahnu raz, keď sú prvýkrát potrebné.';

  @override
  String get ocrEngineTitle => 'Jadro';

  @override
  String get ocrEngineSystem => 'Systémová knižnica';

  @override
  String get ocrEngineBundled => 'Súčasť aplikácie';

  @override
  String get ocrEngineUnavailable =>
      'Pre toto zariadenie nie je k dispozícii žiadne jadro';

  @override
  String get ocrEngineDeleteTitle => 'Odstrániť jadro?';

  @override
  String get ocrQualityTitle => 'Kvalita';

  @override
  String get ocrQualityFast => 'Rýchla';

  @override
  String get ocrQualityBest => 'Najlepšia';

  @override
  String get ocrQualityHint =>
      'Rýchla: 1–4 MB na jazyk, svižná na každom zariadení. '
      'Najlepšia: 10–15 MB na jazyk, lepšia pri náročných skenoch, '
      'dva- až trikrát pomalšia. Každá kvalita má vlastné jazyky.';

  @override
  String get ocrLanguageTitle => 'Predvolený jazyk';

  @override
  String get ocrAlsoTitle => 'Druhý jazyk';

  @override
  String get ocrAlsoSubtitle => 'Pre stránky, kde sa miešajú dva jazyky';

  @override
  String get ocrAlsoNone => 'Žiadny';

  @override
  String ocrOnDevice(String size) => 'V tomto zariadení · $size';

  @override
  String get ocrOtherLanguages => 'Ďalšie jazyky';

  @override
  String ocrSearchLanguages(int count) => 'Hľadať medzi $count jazykmi';

  @override
  String get ocrLanguageDefault => 'Predvolený';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Odstrániť $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Uvoľní sa $size. Súbor sa znova stiahne, keď ho '
      'rozpoznávanie textu bude potrebovať.';

  @override
  String get ocrRecognizeAction => 'Rozpoznať text';

  @override
  String get ocrPagesTitle => 'Strany';

  @override
  String ocrPagesAll(int count) => 'Všetkých $count';

  @override
  String ocrPagesThis(int page) => 'Táto strana ($page)';

  @override
  String get ocrPagesFrom => 'Od';

  @override
  String get ocrPagesTo => 'do';

  @override
  String get ocrSavedAs => 'Uloží sa ako';

  @override
  String get ocrSavedAsHint =>
      'Poznámka vedľa súboru, jedna sekcia na stranu. Vyhľadávanie '
      'ju nájde ako každú poznámku.';

  @override
  String get ocrPdfHasText =>
      'Toto PDF už obsahuje text: možno ho netreba rozpoznávať.';

  @override
  String ocrNeedsDownload(String size) => 'Najprv stiahnutie $size';

  @override
  String get ocrNeedsDownloadHint => 'Len raz: potom funguje offline.';

  @override
  String get ocrDownloadAndRecognize => 'Stiahnuť a rozpoznať';

  @override
  String ocrRecognizing(int page, int total) =>
      'Rozpoznáva sa s. $page z $total';

  @override
  String get ocrPreparing => 'Sťahuje sa, čo rozpoznávanie potrebuje…';

  @override
  String ocrRecognized(int words) => 'Text rozpoznaný · slov: $words';

  @override
  String get ocrOpenText => 'Otvoriť text';

  @override
  String get ocrFailed => 'Rozpoznávanie textu zlyhalo';

  @override
  String get commandNeedOcrFile => 'Vyžaduje PDF alebo obrázok na obrazovke';

  @override
  String get ocrTextTitle => 'Text';

  @override
  String get ocrScanTitle => 'Sken';

  @override
  String get ocrOpenAsNote => 'Otvoriť ako poznámku';

  @override
  String get ocrShowText => 'Zobraziť text';

  @override
  String get ocrHideText => 'Skryť text';

  @override
  String get ocrCopyText => 'Kopírovať';
  @override
  String get ocrAreaTitle => 'Rozpoznaný text';
  @override
  String get ocrAreaAction => 'Text oblasti';
  @override
  String get ocrAreaNothing => 'Nebol nájdený žiadny text.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: riadky bez miesta na skene: $lines. Poznámky sa '
      'tam viažu k celej strane.';

  @override
  String ocrRecognizeAgain(int page) => 'Znova rozpoznať s. $page';

  @override
  String get captureWebPage => 'Uložiť webovú stránku';

  @override
  String get capturePageField => 'Stránka';

  @override
  String get captureFromClipboard => 'Prevzaté zo schránky.';

  @override
  String get captureInvalidUrl =>
      'Webová adresa začína http:// alebo https://.';

  @override
  String get captureRead => 'Načítať';

  @override
  String get captureDownloading => 'Sťahovanie…';

  @override
  String captureDownloaded(String size) => 'Stiahnuté · $size';

  @override
  String captureFewWords(int words) => 'Nájdených iba slov: $words';

  @override
  String get captureRunningBrowser => 'Stránka sa spúšťa v prehliadači…';

  @override
  String get captureBrowserPrivacy =>
      'Prehliadač beží skryto s vlastným profilom, ktorý sa potom vymaže: '
      'váš prehliadač a jeho prihlásenia zostanú nedotknuté.';

  @override
  String get captureReadInBrowser =>
      'Načítané po spustení stránky v prehliadači';

  @override
  String get captureNoArticle =>
      'Článok sa nenašiel: poznámka si ponechá názov, popis a odkaz.';

  @override
  String get captureTitleField => 'Názov';

  @override
  String get captureFolderField => 'Priečinok';

  @override
  String get captureAddTag => 'Pridať značku';

  @override
  String get capturePreview => 'Náhľad';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Slov: $words · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Stiahnuť obrázky ($count) do $folder/';

  @override
  String get captureRemoved => 'Odstránené';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Skripty: $scripts, štýly: $styles';

  @override
  String get captureRemovedMenu => 'Navigačná ponuka';

  @override
  String get captureRemovedBanner => 'Lišta o súboroch cookie';

  @override
  String captureRemovedAround(int words) => 'Zvyšok stránky · slov: $words';

  @override
  String get captureSaveNote => 'Uložiť poznámku';

  @override
  String get captureSaving => 'Ukladá sa…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman túto stránku nedokázal prečítať: text ukazuje až po prihlásení '
      'alebo skripte, ktorý sa nepodarilo spustiť. [Otvorte odkaz](<$url>) a '
      'prečítajte si ju.';

  @override
  String get captureFailScheme => 'Uložiť možno iba stránky http a https.';

  @override
  String get captureFailRedirects => 'Stránka presmerúva príliš veľakrát.';

  @override
  String get captureFailTimeout => 'Stránka neodpovedala včas.';

  @override
  String get captureFailTooLarge => 'Stránka je väčšia ako 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Toto nie je webová stránka: súbor, PDF alebo obrázok.';

  @override
  String captureFailStatus(String code) => 'Web odpovedal chybou ($code).';

  @override
  String get captureFailNetwork =>
      'Stránka nie je dostupná: skontrolujte pripojenie.';

  @override
  String get captureDropHint => 'Pustite na uloženie tejto stránky';

  @override
  String get captureDropDetail => 'Otvorí sa s ňou okno uloženia.';

  @override
  String get captureSaveToNiman => 'Uložiť do Niman';

  @override
  String get captureBackgroundHint =>
      'Vrátite sa do prehliadača; oznámenie dá vedieť, keď bude poznámka '
      'hotová.';

  @override
  String get captureAppendToNote => 'Pripojiť k poznámke';

  @override
  String get captureAppend => 'Pripojiť';

  @override
  String captureReadingHost(String host) => 'Načítava sa $host…';

  @override
  String captureSavedTitle(String title) => 'Uložené: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · slov: $words · obrázkov: $images';

  @override
  String get captureSavedUnreadable => 'Uložené bez článku';

  @override
  String captureUnreadableBody(String host) =>
      '$host sa nedalo prečítať: zostal názov, popis a odkaz';

  @override
  String captureQuoteAdded(String note) => 'Citát pridaný do $note';

  @override
  String captureQuoteFrom(String title) => 'z „$title“';

  @override
  String captureFailedTitle(String host) => '$host sa nepodarilo uložiť';

  @override
  String get captureShowFolder => 'Zobraziť priečinok';

  @override
  String get captureOpen => 'Otvoriť';

  @override
  String get captureQuote => 'Citát';

  @override
  String captureNewNoteIn(String folder) => 'Nová poznámka v $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Stiahnuť obrázky do $folder/';

  @override
  String get highlightAction => 'Zvýrazniť';

  @override
  String get highlightMark => 'Zvýraznenie';
  @override
  String get gatherHighlightsAction => 'Zhromaždiť zvýraznenia';
  @override
  String get gatherHighlightsEmpty =>
      'Zatiaľ nie je nič zvýraznené ani okomentované.';
  @override
  String get gatherHighlightsKeep => 'Uložiť do poznámky s anotáciami';
  @override
  String get gatherHighlightsKept => 'Uložené do poznámky s anotáciami.';
  @override
  String get gatherHighlightsHeading => 'Zvýraznenia';

  @override
  String get highlightRemove => 'Odstrániť zvýraznenie';

  @override
  String get highlightFailed => 'Zvýraznenie sa nepodarilo uložiť';

  @override
  String get highlightYellow => 'Žltá';

  @override
  String get highlightGreen => 'Zelená';

  @override
  String get highlightBlue => 'Modrá';

  @override
  String get highlightPink => 'Ružová';

  @override
  String get selectionListen => 'Počúvať';

  @override
  String get highlightInYellow => 'Zvýrazniť nažlto';

  @override
  String get highlightInGreen => 'Zvýrazniť nazeleno';

  @override
  String get highlightInBlue => 'Zvýrazniť namodro';

  @override
  String get highlightInPink => 'Zvýrazniť naružovo';

  @override
  String get otherApps => 'Ďalšie aplikácie';

  @override
  String otherAppsCount(int count) =>
      'Prekladače, asistenti, hľadanie · $count';

  @override
  String get otherAppsPinned => 'Pripnuté';

  @override
  String get otherAppsAll => 'Všetky';

  @override
  String get otherAppsPinHint =>
      'Špendlík dá aplikáciu na prvý list, nad „Ďalšie aplikácie“.';

  @override
  String otherAppsFailed(String app) => 'Aplikácia $app text neprevzala';

  @override
  String get otherAppsBack => 'Späť na Viac';

  @override
  String get highlightCopy => 'Kopírovať';

  @override
  String get pasteAsMarkdown => 'Vložiť ako Markdown';

  @override
  String get pastedAsTable => 'Vložené ako tabuľka';

  @override
  String get pastedAsLink => 'Vložené ako odkaz';

  @override
  String get pasteAsText => 'Vložiť ako text';

  @override
  String attachFailed(String name) => 'Súbor $name sa nepodarilo pripojiť';

  @override
  String get pastedAsMarkdown => 'Vložené ako Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Vložené ako Markdown · s odkazom na $host';

  @override
  String get settingsAreaNavigation => 'Navigácia';

  @override
  String get navigationIntro =>
      'Presuňte miesto tam, kde ho chcete mať; skryté zostáva v palete '
      'príkazov. Na počítači stĺpec vľavo ukazuje všetky okrem skrytých, v '
      'tomto poradí.';

  @override
  String get navigationScopeLibrary => 'Táto knižnica';

  @override
  String get navigationScopeDevice => 'Len na tomto zariadení';

  @override
  String get tabMore => 'Viac';
  @override
  String get navigationPhoneBar => 'Lišta telefónu';
  @override
  String get navigationSectionBar => 'V lište';
  @override
  String get navigationSectionMore => 'Pod „Viac“';
  @override
  String get navigationSectionHidden => 'Skryté';
  @override
  String get navigationNothingHidden => 'Nič nie je skryté';
  @override
  String get navigationMoveToBar => 'Presunúť do lišty';
  @override
  String get navigationMoveUnderMore => 'Presunúť pod „Viac“';
  @override
  String get navigationBarFull =>
      'Do lišty sa zmestia štyri miesta: najprv jedno vyberte';
  @override
  String get navigationLastInBar => 'Jedno miesto v lište vždy zostáva';
  @override
  String navigationNotInBar(String place) => '$place nemôže byť v lište';
  @override
  String backToPlace(String place) => 'späť na $place';
  @override
  String get morePlaces => 'Miesta';
  @override
  String get moreImportConvert => 'Import a konverzia';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konfliktov';
  @override
  String get navigationAlwaysShown => 'Vždy zobrazené';
  @override
  String get featuresTitle => 'Funkcie';
  @override
  String get featureOffInFeatures => 'Vypnuté vo Funkciách';
  @override
  String get featureOffInLibrary => 'Vypnuté v tejto knižnici';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Vypnuté v tejto knižnici: $feature';
  @override
  String get featureNameSearch => 'Vyhľadávanie';
  @override
  String get featureNameQuickNote => 'Rýchla poznámka';
  @override
  String get featureNameTemplates => 'Šablóny';
  @override
  String get featureNameCapture => 'Ukladanie webových stránok';
  @override
  String get featureNameTodo => 'Úlohy a pripomienky';
  @override
  String get featureNameJournal => 'Denník';
  @override
  String get featureNameCalendar => 'Kalendár';
  @override
  String get featureNameLists => 'Zoznamy';
  @override
  String get featureNameShopping => 'Nákupné zoznamy';
  @override
  String get featureNameAudio => 'Hlasové poznámky';
  @override
  String get featureNameTranscription => 'Prepis';
  @override
  String get featureNameSlides => 'Prezentácie';
  @override
  String get featureNameFlashcards => 'Kartičky a štúdium';
  @override
  String get featureNameReaders => 'Čítačky PDF, EPUB a komiksov';
  @override
  String get featureNameAnnotations => 'Anotácie';
  @override
  String get featureNameOcr => 'Rozpoznávanie textu';
  @override
  String get featureNameHome => 'Domov';
  @override
  String get featureNameWidgets => 'Widgety na ploche';
  @override
  String get featuresDescription =>
      'Čo táto knižnica používa. Vypnutie z vašich súborov nič nevymaže.';
  @override
  String get featuresPresetLabel => 'Predvoľba';
  @override
  String get featurePresetEverything => 'Všetko';
  @override
  String get featurePresetWriting => 'Písanie';
  @override
  String get featurePresetNotesOnly => 'Iba poznámky';
  @override
  String get featurePresetTasks => 'Úlohy a denník';
  @override
  String get featurePresetCustom => 'Vlastné';
  @override
  String get featurePresetEverythingHint => 'celá aplikácia';
  @override
  String get featurePresetWritingHint =>
      'poznámky, vyhľadávanie, šablóny, čítačky';
  @override
  String get featurePresetNotesOnlyHint => 'poznámky, vyhľadávanie, odkazy';
  @override
  String get featurePresetTasksHint => 'úlohy, denník, kalendár, Domov';
  @override
  String get featuresSectionFinding => 'Hľadanie a písanie';
  @override
  String get featuresSectionPlanning => 'Plánovanie';
  @override
  String get featuresSectionKinds => 'Druhy poznámok';
  @override
  String get featuresSectionReading => 'Čítanie';
  @override
  String get featuresSectionAround => 'Okolo aplikácie';
  @override
  String featureNeeds(String feature) => 'Vyžaduje: $feature';
  @override
  String get featureAboutSearch => 'Nájde slová vo všetkých poznámkach';
  @override
  String get featureAboutQuickNote => 'Jedna poznámka vždy po ruke';
  @override
  String get featureAboutTemplates =>
      'Nové poznámky, ktoré sú hneď predvyplnené';
  @override
  String get featureAboutCapture =>
      'Ukladá webové stránky a citáty ako poznámky';
  @override
  String get featureAboutTodo =>
      'Veci na vybavenie v todo.txt, s pripomienkami';
  @override
  String get featureAboutJournal => 'Jedna poznámka na deň';
  @override
  String get featureAboutCalendar => 'Udalosti v calendar.txt, s pripomienkami';
  @override
  String get featureAboutLists => 'Poznámky s položkami na odškrtnutie';
  @override
  String get featureAboutShopping => 'Čo kúpiť a koľko';
  @override
  String get featureAboutAudio => 'Hlasové nahrávky uložené v poznámke';
  @override
  String get featureAboutTranscription => 'Mení hlasové nahrávky na text';
  @override
  String get featureAboutSlides => 'Poznámky zobrazené ako prezentácia';
  @override
  String get featureAboutFlashcards =>
      'Kartičky s otázkou a odpoveďou na učenie naspamäť';
  @override
  String get featureAboutKanban =>
      'Karty, ktoré s postupom práce prechádzajú zo stĺpca do stĺpca';
  @override
  String get featureAboutReaders =>
      'Otvára PDF, knihy a komiksy priamo v Nimane';
  @override
  String get featureAboutAnnotations =>
      'Zvýraznenia a komentáre k tomu, čo čítate';
  @override
  String get featureAboutCatalogs => 'Hľadá a sťahuje knihy z online katalógov';
  @override
  String get featureAboutOcr => 'Prečíta text na obrázkoch a skenoch';
  @override
  String get featureAboutHome =>
      'Úvodná stránka s dlaždicami podľa vášho výberu';
  @override
  String get featureAboutWidgets => 'Vaše úlohy a poznámky na ploche telefónu';
  @override
  String get featureOffSearch =>
      'Vypnuté: žiadna obrazovka ani príkazy vyhľadávania';
  @override
  String get featureOffQuickNote =>
      'Vypnuté: zdieľaný text ide namiesto toho do: Importovať';
  @override
  String get featureOffTemplates =>
      'Vypnuté: nové poznámky a záznamy denníka začínajú s predvoleným obsahom';
  @override
  String get featureOffCapture =>
      'Vypnuté: žiadne ukladanie stránok; odkazy zostávajú obyčajnými odkazmi';
  @override
  String get featureOffTodo =>
      'Vypnuté: todo.txt zostáva obyčajným súborom; žiadne pripomienky';
  @override
  String get featureOffJournal =>
      'Vypnuté: záznamy zostávajú obyčajnými poznámkami';
  @override
  String get featureOffCalendar =>
      'Vypnuté: calendar.txt zostáva obyčajným súborom; žiadne pripomienky '
      'udalostí';
  @override
  String get featureOffKind => 'Vypnuté: otvárajú sa ako obyčajné poznámky';
  @override
  String get featureOffTranscription =>
      'Vypnuté: žiadna akcia prepisu; hlasové poznámky možno ďalej nahrávať a '
      'prehrávať';
  @override
  String get featureOffReaders => 'Vypnuté: otvárajú sa v systémovej aplikácii';
  @override
  String get featureOffAnnotations =>
      'Vypnuté: žiadne zvýraznenia ani značky; už vytvorené poznámky zostávajú';
  @override
  String get featureOffOcr =>
      'Vypnuté: žiadne skenovanie; už prečítaný text zostáva';
  @override
  String get featureOffHome => 'Vypnuté: žiadna obrazovka ani dlaždice Domov';
  @override
  String get featureOffWidgets => 'Vypnuté: widgety ukazujú, že je to vypnuté';
  @override
  String get featuresIntroTitle => 'Vyberte, čo táto knižnica používa';
  @override
  String get featuresIntroBody =>
      'Niman vám teraz umožňuje vybrať, čo táto knižnica používa. Všetko je '
      'zapnuté; vypnite, čo nepotrebujete. Neskôr to môžete zmeniť v: '
      'Nastavenia → Funkcie.';
  @override
  String get featuresIntroDone => 'Hotovo';
  @override
  String get featuresCreatedTitle => 'Na čo je táto knižnica?';
  @override
  String get featuresCreatedBody =>
      'Vyberte začiatok. Nastaví len prepínače nižšie; ktorýkoľvek z nich '
      'môžete zmeniť, hneď alebo neskôr v: Nastavenia → Funkcie.';
  @override
  String get featuresShowIntroTitle => 'Zobraziť tento úvod znova';
  @override
  String get featuresShowIntroBody =>
      'Karta, ktorá vysvetľuje túto obrazovku. Nemení žiadny prepínač.';
  @override
  String get featuresShowIntroAction => 'Zobraziť';
  @override
  String featuresRemindersCancelled(int count) => 'Zrušené pripomienky: $count';
  @override
  String get navigationStart => 'Otvára sa na';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden je skryté: aplikácia sa otvára na $start.';

  @override
  String get newSlidesTitle => 'Nová prezentácia';

  @override
  String get newSlidesDefault => 'Moja prezentácia';

  @override
  String get showSlidesTooltip => 'Zobraziť snímky';

  @override
  String get slidesPresent => 'Prezentovať';

  @override
  String get slidesPresenterView => 'Zobrazenie prednášajúceho';

  @override
  String get slidesMarkdownPreview => 'Náhľad Markdownu';

  @override
  String get slidesExportPdf => 'Exportovať snímky ako PDF';

  @override
  String get slidesSpeakerNotes => 'Poznámky prednášajúceho';

  @override
  String get slidesOverview => 'Prehľad';

  @override
  String get slidesNotes => 'Poznámky';

  @override
  String get slidesExit => 'Ukončiť';

  @override
  String get slidesPrevious => 'Predchádzajúca';

  @override
  String get slidesNext => 'Ďalšia';

  @override
  String get slidesNow => 'Teraz';

  @override
  String get slidesElapsed => 'Uplynulo';

  @override
  String get slidesSlideOnly => 'Iba snímka';

  @override
  String get slidesPause => 'Pozastaviť';

  @override
  String get slidesRestart => 'Začať znova';

  @override
  String get slidesSwipeToExit => 'Potiahnutím nadol ukončíte';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Vyžaduje otvorenú prezentáciu';

  @override
  String get slidesTemplateSecond => 'Druhá snímka';

  @override
  String get slidesTemplatePoint => 'Bod';

  @override
  String get slidesTemplateNote => 'čo tu povedať — vidíte to iba vy.';

  @override
  String get tabHome => 'Domov';

  @override
  String get homeTileActions => 'Akcie';

  @override
  String get homeTileJournalToday => 'Dnešný denník';

  @override
  String get homeTileTasksDue => 'Úlohy s termínom';

  @override
  String get homeTileRecent => 'Nedávno upravené';
  @override
  String get homeTileContinueReading => 'Pokračovať v čítaní';

  @override
  String get homeTilePinned => 'Pripnuté';

  @override
  String get homeTileJournalCalendar => 'Kalendár denníka';

  @override
  String get homeTileTopTags => 'Najčastejšie štítky';

  @override
  String get homeTileRandomNote => 'Náhodná poznámka';

  @override
  String get homeTileSearch => 'Uložené hľadanie';

  @override
  String get homeJournalEmpty => 'Dnes ešte nič nenapísané.';

  @override
  String get homeJournalWrite => 'Napísať dnešný záznam';

  @override
  String get homeTasksEmpty => 'Žiadne otvorené úlohy.';
  @override
  String get homeTileEventsToday => 'Dnešné udalosti';
  @override
  String get homeEventsEmpty => 'Dnes žiadne udalosti';

  @override
  String get homeNotesEmpty => 'Zatiaľ žiadne poznámky.';
  @override
  String get homeReadingEmpty =>
      'Zatiaľ nebola začatá žiadna kniha, komiks ani PDF.';

  @override
  String get homePinnedEmpty => 'Pripnite poznámku a zobrazí sa tu.';

  @override
  String get homeTagsEmpty => 'Zatiaľ žiadne štítky.';

  @override
  String get homeSearchEmpty => 'Nič nezodpovedá.';

  @override
  String get homeSearchNoQuery => 'Zatiaľ žiadny dopyt.';

  @override
  String get homeRandomAnother => 'Iná';

  @override
  String get homeEdit => 'Upraviť domov';

  @override
  String get homeEditDone => 'Hotovo';

  @override
  String get homeReset => 'Obnoviť';

  @override
  String get homeResetTitle => 'Obnoviť domov?';

  @override
  String get homeResetBody => 'Všetky dlaždice sa vrátia na predvolený domov.';

  @override
  String get homeUseLibraryTitle => 'Použiť domov knižnice?';

  @override
  String get homeUseLibraryBody =>
      'Vlastný domov tohto zariadenia sa zahodí a znova sa zobrazí domov '
      'knižnice.';

  @override
  String get homeUseLibraryConfirm => 'Zahodiť';

  @override
  String get homeAddTiles => 'Pridať dlaždice';

  @override
  String get homeHiddenTiles => 'Skryté';

  @override
  String get homeTileOnHome => 'Na domove';

  @override
  String get homeTileHide => 'Skryť';

  @override
  String get homeTileShow => 'Zobraziť';

  @override
  String get homeTileMove => 'Presunúť a zmeniť veľkosť';

  @override
  String get homeMoveLeft => 'Posunúť doľava';

  @override
  String get homeMoveRight => 'Posunúť doprava';

  @override
  String get homeMoveUp => 'Posunúť nahor';

  @override
  String get homeMoveDown => 'Posunúť nadol';

  @override
  String get homeWider => 'Širší';

  @override
  String get homeNarrower => 'Užší';

  @override
  String get homeTaller => 'Vyšší';

  @override
  String get homeShorter => 'Nižší';

  @override
  String get homeTileSettings => 'Nastavenia dlaždice';

  @override
  String get homeSearchName => 'Názov';

  @override
  String get homeSearchQuery => 'Dopyt';

  @override
  String get homeSearchQueryHint => 'Slová alebo kľúč = hodnota';

  @override
  String get homeGridHint =>
      'Potiahnutím dlaždicu presuniete, potiahnutím za roh zmeníte jej '
      'veľkosť.';

  @override
  String get homeColumnHint =>
      'Podržte dlaždicu a potiahnutím ju presuňte. Potiahnutím za roh '
      'zmeníte jej veľkosť.';

  @override
  String get homeActionAdd => 'Pridať akciu';

  @override
  String get homeActionAsk => 'Opýtať sa';

  @override
  String get homeActionAskHint => 'Opýta sa pri stlačení tlačidla';

  @override
  String get homeActionCaptureFolder => 'Priečinok pre zachytenia';

  @override
  String get homeActionDefaultFolder => 'Kam idú nové poznámky';

  @override
  String get homeActionContext => 'Kontext';

  @override
  String get homeActionEdit => 'Upraviť akciu';

  @override
  String get homeActionFieldAdd => 'Pridať pole';

  @override
  String get homeActionFieldKey => 'Kľúč frontmatteru';

  @override
  String get homeActionFields => 'Polia';

  @override
  String get homeActionFixed => 'Pevné';

  @override
  String get homeActionFixedHint => 'Text alebo {{date}}';

  @override
  String get homeActionFolder => 'Priečinok';

  @override
  String get homeActionIcon => 'Ikona';

  @override
  String get homeActionKind => 'Robí';

  @override
  String get homeActionKindOpenNote => 'Otvoriť poznámku';

  @override
  String get homeActionLabel => 'Popis';

  @override
  String get homeActionNoNote => 'Nie je vybraná poznámka';

  @override
  String get homeActionNote => 'Poznámka';

  @override
  String get homeActionNoTemplate => 'Žiadna: prázdna poznámka';

  @override
  String get homeActionNoteName => 'Názov';

  @override
  String get homeActionOpenAfter => 'Po vytvorení otvoriť';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Šablóna';

  @override
  String homeActionMissing(String path) => '$path už v knižnici nie je';

  @override
  String get flashcardsName => 'Kartičky';
  @override
  String get newFlashcardsTitle => 'Nové kartičky';
  @override
  String get newFlashcardsDefault => 'Moje kartičky';
  @override
  String get showFlashcardsTooltip => 'Zobraziť kartičky';
  @override
  String get flashcardsNoCategory => 'Bez kategórie';
  @override
  String flashcardsDueCount(int count) => 'Na opakovanie: $count';
  @override
  String flashcardsNewCount(int count) => 'Nové: $count';
  @override
  String flashcardsCardCount(int count) => 'Kartičiek: $count';
  @override
  String flashcardsStudyCount(int count) => 'Študovať: $count';
  @override
  String flashcardsStudyCards(int count) => 'Študovať kartičiek: $count';
  @override
  String get flashcardsStudyDeck => 'Študovať tento balíček';
  @override
  String get flashcardsAddCard => 'Pridať kartičku';
  @override
  String get flashcardsQuestion => 'Otázka';
  @override
  String get flashcardsAnswer => 'Odpoveď';
  @override
  String get flashcardsNextColumn => 'Ďalšia';
  @override
  String get flashcardsDue => 'Na opakovanie';
  @override
  String get flashcardsNew => 'Nová';
  @override
  String flashcardsInDays(int count) => count == 1 ? 'o 1 deň' : 'o $count d';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'o 1 mesiac' : 'o $count mes.';
  @override
  String flashcardsInYears(int count) => count == 1 ? 'o 1 rok' : 'o $count r.';
  @override
  String get flashcardsRepeated => 'Opakovaná';
  @override
  String get flashcardsRepeatedTip => 'Táto otázka je v balíčku viackrát';
  @override
  String get flashcardsEmpty => 'Zatiaľ žiadne kartičky';
  @override
  String get flashcardsEditCard => 'Upraviť kartičku';
  @override
  String get highlightCardsAction => 'Vytvoriť kartu';
  @override
  String get highlightCardsCommand =>
      'Vytvoriť karty zo zvýraznení v tejto knihe…';
  @override
  String get highlightCardsTitle => 'Karty zo zvýraznení';
  @override
  String get highlightCardsCategory => 'Kategória balíčka';
  @override
  String get highlightCardsExisting => 'Existujúci balíček…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Vytvorené karty: $made · už boli: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Táto poznámka nie je balíček kariet';
  @override
  String get highlightCardsNone => 'Žiadne zvýraznenie na karty';
  @override
  String get flashcardsSuspend => 'Pozastaviť kartu';
  @override
  String get flashcardsResume => 'Obnoviť kartu';
  @override
  String get flashcardsBury => 'Odložiť na zajtra';
  @override
  String get flashcardsSuspended => 'Pozastavená';
  @override
  String get flashcardsBuried => 'Odložená';
  @override
  String get flashcardsLeech => 'Ťažká';
  @override
  String get flashcardsSentence => 'Veta';
  @override
  String get flashcardsEditNote =>
      'Pokrok sa zachová, kým sa otázka nezmení. Niman túto kartičku v '
      'poznámke prepíše.';
  @override
  String flashcardsKindRows(int count) => 'Riadkov tabuľky: $count';
  @override
  String flashcardsKindLines(int count) => 'Riadkov „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Doplňovačiek: $count';
  @override
  String get flashcardsEditMarkdown => 'Upraviť ako Markdown';
  @override
  String get flashcardsColumnsTitle => 'Stĺpce otázky a odpovede';
  @override
  String get flashcardsQuestionColumn => 'Stĺpec otázky';
  @override
  String get flashcardsAnswerColumn => 'Stĺpec odpovede';
  @override
  String get flashcardsColumnsNone =>
      'Žiadna tabuľka v tejto poznámke nemá viac ako dva stĺpce.';
  @override
  String get flashcardsResetAction => 'Vynulovať opakovanie tohto balíčka';
  @override
  String get flashcardsResetTitle => 'Vynulovať opakovanie?';
  @override
  String get flashcardsResetBody =>
      'Každá kartička v balíčku bude opäť nová. Poznámka sa nezmení.';
  @override
  String get flashcardsResetConfirm => 'Vynulovať';
  @override
  String get commandNeedFlashcardNote =>
      'Vyžaduje otvorenú poznámku s kartičkami';

  @override
  String get flashcardsCardsLabel => 'Kartičky';
  @override
  String get flashcardsShowAnswer => 'Zobraziť odpoveď';
  @override
  String get flashcardsGradeAgain => 'Znova';
  @override
  String get flashcardsGradeHard => 'Ťažké';
  @override
  String get flashcardsGradeGood => 'Dobré';
  @override
  String get flashcardsGradeEasy => 'Ľahké';
  @override
  String get flashcardsToday => 'dnes';
  @override
  String get flashcardsTomorrow => 'zajtra';
  @override
  String flashcardsReviewTitle(String deck) => 'Štúdium · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Znova: $count';
  @override
  String get flashcardsDoneToday => 'Na dnes hotovo';
  @override
  String flashcardsReviewedCount(int count) => 'Zopakované: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Ďalšie: $when';
  @override
  String get flashcardsNothingScheduled => 'Žiadne naplánované karty';
  @override
  String get flashcardsNextDeck => 'Ďalší balíček';
  @override
  String get flashcardsBackToDeck => 'Späť na balíček';
  @override
  String get flashcardsEndReview => 'Ukončiť opakovanie';
  @override
  String get tabStudy => 'Štúdium';
  @override
  String get studyEmpty => 'Zatiaľ žiadne balíčky';
  @override
  String get studyEmptyHint => 'Poznámka s type: flashcard je balíček kariet.';
  @override
  String get studyStatsTitle => 'Štatistiky';
  @override
  String get studyStatsForecast => 'Na opakovanie v nasledujúcich 14 dňoch';
  @override
  String get studyStatsReviewed =>
      'Karty naposledy opakované za posledných 14 dní';
  @override
  String studyStatsRetention(int percent) => 'Zapamätané: $percent%';
  @override
  String studyStatsStreak(int days) => 'Séria v dňoch: $days';
  @override
  String get studyStatsToday => 'Dnes';
  @override
  String get statisticsWeek => 'Týždeň';
  @override
  String get statisticsMonth => 'Mesiac';
  @override
  String get statisticsYear => 'Rok';
  @override
  String get statisticsTasks => 'Splnené úlohy';
  @override
  String get statisticsJournal => 'Dni v denníku';
  @override
  String get statisticsBooks => 'Dočítané knihy';
  @override
  String get statisticsReading => 'Čas čítania';
  @override
  String get statisticsStudy => 'Čas štúdia';
  @override
  String get statisticsCards => 'Zopakované karty';
  @override
  String get statisticsWords => 'Napísané slová';
  @override
  String get statisticsNotes => 'Vytvorené poznámky';
  @override
  String statisticsSince(String date) => 'od $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Úlohy, dni v denníku a dočítané knihy sa počítajú z vašich '
      'súborov, kam až siahajú.';
  @override
  String get statisticsFromRecord =>
      'Ostatné čísla sa počítajú odo dňa, keď bolo zaznamenávanie '
      'zapnuté.';
  @override
  String get statisticsNothing => 'V tento deň nič';
  @override
  String statisticsActiveDays(int days) => 'Aktívne dni: $days';
  @override
  String get statisticsLess => 'Menej';
  @override
  String get statisticsMore => 'Viac';
  @override
  String get statisticsRecorded => 'Čo sa zaznamenáva';
  @override
  String get statisticsAskTitle =>
      'Zaznamenávať vašu aktivitu v tejto knižnici?';
  @override
  String get statisticsAskBody =>
      'Niman už úlohy, dni v denníku a dočítané knihy počíta z vašich '
      'súborov. Toto môže počítať až odteraz:';
  @override
  String get statisticsReadingHint =>
      'Minúty denne, v knihách, PDF a komiksoch';
  @override
  String get statisticsStudyHint => 'Minúty a karty denne';
  @override
  String get statisticsWordsHint =>
      'Napísané slová a vytvorené poznámky denne, za všetky poznámky';
  @override
  String get statisticsAskPrivacy =>
      'Uchovávajú sa len denné súčty, v priečinku knižnice: žiadne '
      'názvy, žiadny text. Synchronizujú sa s knižnicou. V zdieľanej '
      'knižnici sú to súčty všetkých spolu, bez mien.';
  @override
  String get statisticsRecord => 'Zaznamenávať';
  @override
  String get statisticsPrevious => 'Predchádzajúce obdobie';
  @override
  String get statisticsNext => 'Ďalšie obdobie';
  @override
  String get homeTileActivity => 'Aktivita';
  @override
  String get statisticsThisWeek => 'Tento týždeň';
  @override
  String get studyStatsRecorded => 'Karty opakované za posledných 14 dní';
  @override
  String get statisticsGoals => 'Ciele';
  @override
  String get statisticsGoalsHint =>
      'Zobrazujú sa na stránke Štatistiky a na dlaždici Aktivita. Bez oznámení';
  @override
  String get statisticsGoalBooks => 'Kníh za rok';
  @override
  String get statisticsGoalMinutes => 'Minút čítania denne';
  @override
  String statisticsBooksIn(String year) => 'Knihy v roku $year';
  @override
  String get statisticsReadToday => 'Čítanie dnes';
  @override
  String statisticsOf(String done, String goal) => '$done z $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Vyžaduje zaznamenávanie času čítania';
  @override
  String get featureAboutStatistics =>
      'Splnené úlohy, dni v denníku, dočítané knihy a čas a slová, '
      'ktoré necháte počítať';
  @override
  String get featureOffStatistics =>
      'Vypnuté: žiadna stránka a nič sa nezaznamenáva. Čo bolo '
      'zaznamenané, zostáva';
  @override
  String get settingsWordsStatistics =>
      'aktivita, sledovanie, čas čítania, slová, súkromie';
  @override
  String get settingsNewCardsPerDay => 'Nových kariet denne';
  @override
  String get settingsNewCardsPerDayHint =>
      'Na balíček. 0 nezobrazí žiadne nové karty.';
  @override
  String get settingsSuspendLeeches => 'Pozastavovať ťažké karty';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Karta, ktorú ste zabudli $lapses-krát, sa prestane objavovať.';
  @override
  String get settingsStudyStartOver => 'Začať odznova';
  @override
  String get settingsResetAllReviews => 'Vynulovať všetky opakovania';
  @override
  String get resetAllReviewsTitle => 'Vynulovať všetky opakovania?';
  @override
  String get resetAllReviewsBody =>
      'Každá karta každého balíčka bude znova nová. Žiadna poznámka sa '
      'nezmení.';
  @override
  String get makeFlashcardsTitle => 'Vytvoriť kartičky';
  @override
  String get makeFlashcardsDeck => 'Balíček';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategórie oddelené /. Prázdne: Bez kategórie.';
  @override
  String get makeFlashcardsWrites => 'Zapíše sa do frontmatteru';
  @override
  String makeFlashcardsAction(int count) => 'Vytvoriť kartičiek: $count';
  @override
  String get makeFlashcardsNone =>
      'Táto poznámka nemá tabuľku, riadok :: ani zvýraznenie, z ktorých by '
      'vznikli kartičky.';
  @override
  String get commandNeedPlainNote => 'Vyžaduje otvorenú poznámku bez typu';
  @override
  String get commandNeedEditorOpen => 'Vyžaduje poznámku otvorenú v editore';
  @override
  String get studyNothingToday => 'Dnes nie je čo študovať';
  @override
  String get featureNameKanban => 'Kanban tabule';
  @override
  String get newKanbanHere => 'Nová kanban tabuľa sem';
  @override
  String get newKanbanTitle => 'Nová kanban tabuľa';
  @override
  String get newKanbanDefault => 'Moja tabuľa';
  @override
  String get featureNameWhiteboards => 'Tabule';
  @override
  String get featureAboutWhiteboards => 'Voľná plocha kariet a šípok';
  @override
  String get featureNameProjects => 'Projekty';
  @override
  String get featureAboutProjects =>
      'Romány a iná práca s vlastnými druhmi poznámok';
  @override
  String get novelType => 'Román';
  @override
  String get novelManuscript => 'Rukopis';
  @override
  String get novelScenes => 'Scény';
  @override
  String get novelCharacters => 'Postavy';
  @override
  String get novelWorld => 'Svet';
  @override
  String get novelScene => 'Scéna';
  @override
  String get novelCharacter => 'Postava';
  @override
  String get novelPlace => 'Miesto';
  @override
  String get novelEvent => 'Udalosť';
  @override
  String get newProjectTitle => 'Nový projekt';
  @override
  String get projectMakeFolder => 'Urobiť z tohto priečinka projekt';
  @override
  String get projectFolderTaken => 'Niečo s týmto názvom tu už je';
  @override
  String get projectTypeEmpty => 'Prázdny';
  @override
  String get projectTypeEmptyAbout => 'Poznámka projektu a nič iné';
  @override
  String get projectTypeNovelAbout =>
      'Scény, postavy, miesta, udalosti a rukopis';
  @override
  String get courseType => 'Kurz';
  @override
  String get projectTypeCourseAbout => 'Lekcie, úlohy, témy a materiály';
  @override
  String get researchType => 'Výskum';
  @override
  String get projectTypeResearchAbout =>
      'Otázky, zdroje, experimenty a koncepty';
  @override
  String get thesisType => 'Záverečná práca';
  @override
  String get projectTypeThesisAbout => 'Otázky, zdroje, experimenty a rukopis';
  @override
  String get softwareType => 'Softvér';
  @override
  String get projectTypeSoftwareAbout =>
      'Rozhodnutia, verzie, práce a problémy';
  @override
  String get softwareBody => 'Čo program robí, a pre koho.';
  @override
  String get softwareDecision => 'Rozhodnutie';
  @override
  String get softwareDecisions => 'Rozhodnutia';
  @override
  String get softwareVersions => 'Verzie';
  @override
  String get softwareWork => 'Práca';
  @override
  String get softwareWorks => 'Práce';
  @override
  String get softwareProblem => 'Problém';
  @override
  String get softwareProblems => 'Problémy';
  @override
  String get softwareTaken => 'Prijaté dňa';
  @override
  String get softwareWhy => 'Prečo';
  @override
  String get softwareProposed => 'Navrhnuté';
  @override
  String get softwareInForce => 'Platné';
  @override
  String get softwareSuperseded => 'Prekonané';
  @override
  String get softwareReplaces => 'Nahrádza';
  @override
  String get softwareReleaseDay => 'Deň vydania';
  @override
  String get softwarePlanned => 'Plánovaná';
  @override
  String get softwareReleased => 'Vydaná';
  @override
  String get softwareSeverity => 'Závažnosť';
  @override
  String get softwareSevere => 'Závažný';
  @override
  String get softwareMedium => 'Stredný';
  @override
  String get softwareMinor => 'Drobný';
  @override
  String get softwareOpen => 'Otvorený';
  @override
  String get softwareSolved => 'Vyriešený';
  @override
  String get softwareRejected => 'Zamietnuté možnosti';
  @override
  String get softwareNews => 'Novinky';
  @override
  String get softwareRepeat => 'Ako to zopakovať';
  @override
  String get softwareCause => 'Príčina';
  @override
  String get softwareOpenProblems => 'Otvorené problémy';
  @override
  String get softwareDecided => 'Platné rozhodnutia';
  @override
  String get softwareUnexplained => 'Rozhodnutia bez dôvodu';
  @override
  String get researchBody => 'Čo chceš zistiť, a prečo.';
  @override
  String get researchQuestions => 'Otázky';
  @override
  String get researchSource => 'Zdroj';
  @override
  String get researchSources => 'Zdroje';
  @override
  String get researchExperiment => 'Experiment';
  @override
  String get researchExperiments => 'Experimenty';
  @override
  String get researchDraft => 'Koncept';
  @override
  String get researchDrafts => 'Koncepty';
  @override
  String get researchOpen => 'Otvorená';
  @override
  String get researchPartly => 'Sčasti';
  @override
  String get researchSettled => 'Vyriešená';
  @override
  String get researchAnswer => 'Doterajšia odpoveď';
  @override
  String get researchAgainst => 'Protirečí';
  @override
  String get researchToRead => 'Na prečítanie';
  @override
  String get researchRead => 'Prečítaný';
  @override
  String get researchStart => 'Začiatok';
  @override
  String get researchEnd => 'Koniec';
  @override
  String get researchToPrepare => 'Na prípravu';
  @override
  String get researchConcluded => 'Uzavretý';
  @override
  String get researchResult => 'Výsledok';
  @override
  String get researchCited => 'Citované zdroje';
  @override
  String get researchToWrite => 'Na napísanie';
  @override
  String get researchWriting => 'Píše sa';
  @override
  String get researchRevising => 'V revízii';
  @override
  String get researchFinished => 'Hotový';
  @override
  String get researchMethod => 'Metóda';
  @override
  String get researchObservations => 'Pozorovania';
  @override
  String get researchUnderWay => 'Prebiehajúce experimenty';
  @override
  String get researchOpposing => 'Protirečiace zdroje';
  @override
  String get researchUnasked => 'Experimenty bez otázky';
  @override
  String get courseBody => 'O čom kurz je.';
  @override
  String get courseProgress => 'Postup';
  @override
  String get courseNext => 'Najbližšie úlohy';
  @override
  String get courseReview => 'Na zopakovanie';
  @override
  String get courseLesson => 'Lekcia';
  @override
  String get courseLessons => 'Lekcie';
  @override
  String get courseAssignment => 'Úloha';
  @override
  String get courseAssignments => 'Úlohy';
  @override
  String get courseTopic => 'Téma';
  @override
  String get courseTopics => 'Témy';
  @override
  String get courseMaterial => 'Materiál';
  @override
  String get courseMaterials => 'Materiály';
  @override
  String get courseDue => 'Termín';
  @override
  String get courseToAttend => 'Čaká';
  @override
  String get courseAttended => 'Absolvovaná';
  @override
  String get courseReviewed => 'Zopakovaná';
  @override
  String get courseDoing => 'Rozpracovaná';
  @override
  String get courseHandedIn => 'Odovzdaná';
  @override
  String get courseGrade => 'Známka';
  @override
  String get courseUnderstood => 'Pochopené';
  @override
  String get courseNo => 'Nie';
  @override
  String get coursePartly => 'Sčasti';
  @override
  String get courseYes => 'Áno';
  @override
  String get courseNeeds => 'Najprv treba';
  @override
  String get projectTypeOwnAbout => 'Z vašich šablón';
  @override
  String get projectWillCreate => 'Vytvorí sa';
  @override
  String projectWordsOf(int words, int goal) => '$words z $goal slov';
  @override
  String get projectsEmpty => 'Zatiaľ žiadne projekty';
  @override
  String get projectsEmptyHint =>
      'Projekt drží pohromade poznámky jednej práce: román s jeho scénami, '
      'postavami a miestami';
  @override
  String get projectsFolderTitle => 'Priečinok projektov';
  @override
  String get projectsFolderSubtitle => 'Nové projekty';
  @override
  String sheetNoTemplate(String kind) =>
      'Typ projektu nemá šablónu pre „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Polia tohto druhu poznámky sa nedajú prečítať z jej šablóny';
  @override
  String get sheetOpenTemplate => 'Otvoriť šablónu';
  @override
  String get manuscriptColumns => 'Stĺpce';
  @override
  String get manuscriptList => 'Zoznam';
  @override
  String get manuscriptOrder => 'Zoradiť podľa';
  @override
  String get manuscriptGroup => 'Zoskupiť podľa';
  @override
  String get manuscriptNoGroup => 'Bez skupín';
  @override
  String get manuscriptChapter => 'Kapitola';
  @override
  String get manuscriptWords => 'Slová';
  @override
  String get manuscriptAddChapter => 'Pridať kapitolu';
  @override
  String get manuscriptChapterHint => 'Názov kapitoly';
  @override
  String get manuscriptDeleteChapter => 'Vymazať kapitolu';
  @override
  String get manuscriptTakeOut => 'Vybrať z knihy';
  @override
  String get manuscriptNotPlaced => 'Nezaradené';
  @override
  String get manuscriptNotPlacedAbout =>
      'Poznámky projektu, ktoré žiadna kapitola neuvádza';
  @override
  String get showManuscriptTooltip => 'Zobraziť rukopis';
  @override
  String get whiteboardFromProject => 'Z projektu';
  @override
  String get whiteboardOnlyAbsent => 'Len to, čo tu nie je';
  @override
  String get whiteboardTurnInto => 'Zmeniť na';
  @override
  String get whiteboardPlainNote => 'Obyčajná poznámka';
  @override
  String get whiteboardLayOutScenes => 'Rozložiť podľa kapitol';
  @override
  String get overviewLast => 'Pokračovať odtiaľto';
  @override
  String get overviewChecks => 'Na vyriešenie';
  @override
  String get overviewCustomise => 'Prispôsobiť';
  @override
  String get overviewAddPanel => 'Pridať panel';
  @override
  String get overviewFromNotes => 'Z poznámok projektu';
  @override
  String get overviewFromScratch => 'Od nuly';
  @override
  String get overviewOwnView => 'Vlastný pohľad';
  @override
  String get overviewOwnText => 'Text';
  @override
  String get overviewPresent => 'Už tam je';
  @override
  String get overviewStandard => 'Späť na štandardný';
  @override
  String get overviewHalf => 'Polovičná šírka';
  @override
  String get overviewFull => 'Celá šírka';
  @override
  String get viewEdit => 'Upraviť pohľad';
  @override
  String get viewInsert => 'Pohľad na poznámky';
  @override
  String get viewHow => 'Ako ich zobraziť';
  @override
  String get viewParts => 'Hotové časti';
  @override
  String get viewCounts => 'Počty';
  @override
  String get viewHintTable =>
      'Riadok pre každú poznámku, stĺpec pre každú vlastnosť';
  @override
  String get viewHintCards => 'Karta pre každú poznámku, s obrázkom, ak ho má';
  @override
  String get viewHintColumns =>
      'Nástenka: karta presunutá do iného stĺpca zmení svoju poznámku';
  @override
  String get viewHintCounts => 'Koľko poznámok má každú hodnotu';
  @override
  String get viewHintProgress => 'Napísané slová oproti cieľu';
  @override
  String get viewHintProjects => 'Projekty, ktoré sú jeho súčasťou';
  @override
  String get viewHintChapters => 'Kapitoly s počtom slov';
  @override
  String get viewHintTimeline => 'Čo sa deje, v poradí, v akom sa to deje';
  @override
  String get viewHintChecks => 'Čo ostáva doriešiť';
  @override
  String get viewWhich => 'Ktoré poznámky';
  @override
  String get viewWhichHint =>
      'Jeden druh alebo viac; bez výberu poznámky všetkých druhov';
  @override
  String get viewAddCondition => 'Pridať podmienku';
  @override
  String get viewIs => 'je';
  @override
  String get viewIsNot => 'nie je';
  @override
  String get viewHas => 'existuje';
  @override
  String get viewLacks => 'chýba';
  @override
  String get viewRest => 'Ďalšie hľadané slová';
  @override
  String get viewRestHint =>
      'Ako vo vyhľadávacom poli: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Kde hľadať';
  @override
  String get viewHere => 'Tento projekt';
  @override
  String get viewEverywhere => 'Celá knižnica';
  @override
  String get viewSees => 'Čo z každej poznámky zobraziť';
  @override
  String get viewSeesHint => 'V tomto poradí; potiahnutím presuniete';
  @override
  String get viewOrder => 'Zoskupiť a zoradiť';
  @override
  String get viewNoGroup => 'Bez skupín';
  @override
  String get viewNoSort => 'Ako ich nájde hľadanie';
  @override
  String get viewMost => 'Najviac';
  @override
  String get viewGroupHint =>
      'Jeden nadpis, stĺpec alebo počet pre každú hodnotu';
  @override
  String get viewShowText => 'Zobraziť text v poznámke';
  @override
  String get viewFix => 'Opraviť v editore';
  @override
  String get formatPanelNoView =>
      'Mimo knižnice nie sú žiadne poznámky na zobrazenie';
  @override
  String get viewNoProject => 'Táto poznámka nie je v žiadnom projekte.';
  @override
  String get projectTypesTitle => 'Typy projektov';
  @override
  String get projectTypesAbout =>
      'Už napísané poznámky sa neprepisujú: vlastnosť odobraná tu v nich '
      'zostáva.';
  @override
  String get projectOverview => 'Prehľad';
  @override
  String get typeOverviewAbout =>
      'Každý nový projekt tohto typu sa začína týmito panelmi. Existujúce '
      'projekty zostanú, aké sú.';
  @override
  String get typeOverviewNotesOf => 'S poznámkami projektu';
  @override
  String get kindNewAbout =>
      'Druh poznámky má vlastné vlastnosti, ako má scéna stav. Pridáte ich '
      'potom.';
  @override
  String get kindOne => 'Jedna sa volá';
  @override
  String get kindOneHint => 'Názov tlačidla, ktoré ju vytvorí.';
  @override
  String get kindMany => 'Viaceré sa volajú';
  @override
  String get kindManyHint => 'Názov ich priečinka a panela.';
  @override
  String get kindInOverview => 'Zobraziť ich v prehľade';
  @override
  String get kindInOverviewHint => 'Panel v nových projektoch tohto typu.';
  @override
  String get kindInProjects => 'Aj v projektoch, ktoré už máte';
  @override
  String get kindInProjectsHint => 'Panel pôjde na koniec ich prehľadu.';
  @override
  String get fieldNameHint => 'To, čo čítate na karte poznámky.';
  @override
  String get fieldTextHint => 'Pár slov, ako ich napíšete.';
  @override
  String get fieldNumberHint => 'Číslo, na porovnanie a zoradenie.';
  @override
  String get fieldDateHint => 'Deň v kalendári.';
  @override
  String get fieldStoryDateHint => 'Deň príbehu, v jeho vlastnom kalendári.';
  @override
  String get fieldBooleanHint => 'Áno alebo nie, so začiarkavacím políčkom.';
  @override
  String get fieldPictureHint => 'Obrázok z knižnice, zobrazený na karte.';
  @override
  String get fieldFileHint => 'Súbor z knižnice, otváraný z karty.';
  @override
  String get fieldChoiceHint =>
      'Pre stav, rolu, prioritu: vždy rovnaké hodnoty, ktoré sa dajú počítať a '
      'dať do stĺpcov.';
  @override
  String get fieldLinkHint => 'Iná poznámka, na jedno ťuknutie.';
  @override
  String get fieldLinksHint => 'Viac poznámok, každá na jedno ťuknutie.';
  @override
  String get fieldChoicesHint => 'Stĺpce a počty sa riadia týmto poradím.';
  @override
  String get fieldChoiceAdd => 'Pridať hodnotu';
  @override
  String get fieldListHint => 'Vedľa názvu, v zozname poznámok.';
  @override
  String get fieldTimelineHint => 'Na karte svojho dňa: potrebuje dátum.';
  @override
  String get fieldWhiteboardHint => 'Pod názvom, keď je poznámka na tabuli.';
  @override
  String get fieldSheetHint => 'Na karte poznámky ju vidno vždy.';
  @override
  String get fieldExample => 'Ako to vyzerá v poznámke';
  @override
  String get fieldWritten => 'Ako je to v poznámke zapísané';
  @override
  String get typeIntro => 'Čo je typ projektu?';
  @override
  String get typeIntroOverview => 'Panely, s ktorými sa otvorí nový projekt.';
  @override
  String get typeIntroKinds => 'Druhy poznámok';
  @override
  String get typeIntroKindsHint =>
      'Scény, postavy, miesta: tie, ktoré potrebujete.';
  @override
  String get typeIntroFieldsHint => 'Čo si o každej zapisujete a kde to vidno.';
  @override
  String get guideOpen => 'Otvoriť príručku';
  @override
  String get projectKindAdd => 'Pridať druh poznámky';
  @override
  String get projectTypeNews => 'Novinky v type aplikácie';
  @override
  String get projectTypeNewsAbout =>
      'Tento typ je kópia. Zaškrtnuté sa doň pridá a nič iné sa nezmení.';
  @override
  String get fieldStoryDate => 'dátum v príbehu';
  @override
  String get fieldPicture => 'obrázok';
  @override
  String get fieldFile => 'súbor';
  @override
  String get fileFromDevice => 'Z tohto zariadenia…';
  @override
  String get fieldChoice => 'výber';
  @override
  String get fieldLink => 'odkaz na poznámku';
  @override
  String get fieldLinks => 'odkazy na poznámky';
  @override
  String get fieldChoices => 'Hodnoty, jedna na riadok';
  @override
  String get fieldLinkAny => 'Ľubovoľná poznámka';
  @override
  String get fieldShownIn => 'Zobrazuje sa aj v';
  @override
  String get fieldRenameNotes => 'Premenovať ju aj v poznámkach?';
  @override
  String get projectPartOf => 'Súčasť projektu';
  @override
  String get overviewMisplaced =>
      'Súčasť seba samého alebo projektu, ktorý neexistuje';
  @override
  String get overviewLoose => 'Poznámky mimo kapitol';
  @override
  String get overviewAlone => 'Postavy bez scény';
  @override
  String get manuscriptSceneTitles => 'Názvy poznámok';
  @override
  String get manuscriptGone => 'Poznámky, ktoré už nie sú';
  @override
  String get storyRealCalendar => 'Skutočný kalendár';
  @override
  String get storyNewCalendar => 'Nový kalendár';
  @override
  String get storyMainCalendar => 'Hlavný kalendár';
  @override
  String get storyMakeMain => 'Nastaviť ako hlavný kalendár';
  @override
  String get storyOtherCalendar =>
      'Spôsob, ako dátum čítať a písať: poznámky si nechávajú dátum hlavného '
      'kalendára.';
  @override
  String get storyMonths => 'Mesiace';
  @override
  String get storyAddMonth => 'Pridať mesiac';
  @override
  String get storyMonthBroken => 'Chýba počet dní';
  @override
  String get storyDays => 'Dni';
  @override
  String get storyLeapDays => 'Priestupné dni';
  @override
  String get storyLeapEvery => 'Raz za koľko rokov';
  @override
  String get storyWeek => 'Dni v týždni';
  @override
  String get storyEra => 'Za rokom';
  @override
  String get storyEraBefore => 'Pred prvým rokom';
  @override
  String get storyFirstDay => 'Jeho prvý deň pripadá na';
  @override
  String get storySharedDay => 'Zadať spoločný deň';
  @override
  String get storySameDays => 'Rovnaké dni v oboch';
  @override
  String get storyTime => 'Čas';
  @override
  String get storyOutside => 'Dátumy, ktoré kalendár nemá';
  @override
  String get storyDatesMoved => 'Tieto dátumy by znamenali iný deň';
  @override
  String get storyDatesLeave => 'Ponechať dátumy';
  @override
  String get storyDatesMove => 'Posunúť dátumy';
  @override
  String get timelineTitle => 'Časová os';
  @override
  String get timelineChronology => 'Chronológia';
  @override
  String get timelinePlot => 'Dej';
  @override
  String get timelineCompact => 'Kompaktná';
  @override
  String get timelineToScale => 'V mierke';
  @override
  String get timelineOutOfOrder => 'Rozprávané mimo poradia';
  @override
  String get timelineNoDate => 'Bez dátumu';
  @override
  String get timelineAbout =>
      'Dajte poznámke dátum a bude tu, v poradí, v akom sa veci dejú.';
  @override
  String get timelineChanged =>
      'Nevykonané: poznámka sa zmenila. Skúste to znova.';
  @override
  String get timelineBoth => 'Chronológia a dej';
  @override
  String get timelinePresent => 'Prítomný';
  @override
  String get timelineTwice => 'V dvoch scénach naraz';
  @override
  String get timelineSetTime => 'Nastaviť čas';
  @override
  String get timelineRows => 'Riadky…';
  @override
  String get timelineAllRows => 'Všetky';
  @override
  String get novelUntil => 'Do';
  @override
  String get novelWhen => 'Kedy';
  @override
  String get novelPov => 'Uhol pohľadu';
  @override
  String get novelStatus => 'Stav';
  @override
  String get novelPortrait => 'Portrét';
  @override
  String get novelRole => 'Úloha';
  @override
  String get novelAge => 'Vek';
  @override
  String get novelBorn => 'Narodenie';
  @override
  String get novelHome => 'Bydlisko';
  @override
  String get novelWants => 'Chce';
  @override
  String get novelFears => 'Bojí sa';
  @override
  String get novelTies => 'Väzby';
  @override
  String get novelPicture => 'Obrázok';
  @override
  String get novelIdea => 'Nápad';
  @override
  String get novelDraft => 'Koncept';
  @override
  String get novelRevision => 'Revízia';
  @override
  String get novelDone => 'Hotová';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Spojenec';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Ako hovorí';
  @override
  String get novelChanges => 'Čo sa mení';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” potrebuje pod sebou nastavenia, napríklad label: Meno';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'neznámy druh poľa „$name”; druhy sú: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'neznáme nastavenie „$name”; pole má: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: potrebuje zoznam, napríklad [a, b]';
  @override
  String get newWhiteboardHere => 'Nová tabuľa tu';
  @override
  String get newWhiteboardTitle => 'Nová tabuľa';
  @override
  String get newWhiteboardDefault => 'Moja tabuľa';
  @override
  String get whiteboardChangedSize => 'Zmenená veľkosť';
  @override
  String get whiteboardChangedText => 'Zmenený text';
  @override
  String get whiteboardChangedColor => 'Zmenená farba';
  @override
  String get whiteboardChangedName => 'Premenované';
  @override
  String get whiteboardChangedFile => 'Iný súbor';
  @override
  String get whiteboardChangedPart => 'Iná časť súboru';
  @override
  String get whiteboardChangedAddress => 'Iná adresa';
  @override
  String get whiteboardChangedBackground => 'Zmenené pozadie';
  @override
  String get whiteboardChangedKind => 'Iný druh karty';
  @override
  String get whiteboardChangedOther => 'Zmenené ďalšie údaje';
  @override
  String get whiteboardChangedLabel => 'Zmenený popis';
  @override
  String get whiteboardChangedCards => 'Medzi inými kartami';
  @override
  String get whiteboardChangedEnds => 'Zmenené strany alebo konce';
  @override
  String get whiteboardEmpty => 'Táto tabuľa je prázdna.';
  @override
  String get whiteboardUnreadable => 'Túto tabuľu sa nepodarilo prečítať.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: text bol zmenený na dvoch miestach. Zostávajú oba, vedľa seba.';
  @override
  String get whiteboardChangedOnDisk =>
      'Iný program zmenil túto tabuľu. Jeho verzia je uložená v histórii.';
  @override
  String get whiteboardSaveFailed =>
      'Tabuľu sa nepodarilo uložiť. Niman to skúsi znova.';
  @override
  String get whiteboardGone =>
      'Táto tabuľa už nie je na disku. Jej obsah zostáva tu.';
  @override
  String get whiteboardSaveAgain => 'Uložiť znova';
  @override
  String get whiteboardAddText => 'Pridať textovú kartu';
  @override
  String get whiteboardFit => 'Prispôsobiť obrazovke';
  @override
  String get whiteboardCards => 'Karty';
  @override
  String get whiteboardArrows => 'Šípky';
  @override
  String get whiteboardTurnUndoNotice =>
      'Karta je znova text; poznámka zostáva v knižnici.';
  @override
  String get whiteboardIdTwice =>
      'Nezmenené: iná karta alebo šípka v súbore má rovnaké id.';
  @override
  String get whiteboardOutsideGroups => 'Mimo skupín';
  @override
  String get whiteboardNoteMissing => 'Poznámka sa nenašla';
  @override
  String get whiteboardLookFor => 'Vyhľadať';
  @override
  String whiteboardInGroup(String group) => 'V skupine: $group';
  @override
  String whiteboardArrowTo(String names) => 'Šípka k: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Šípka od: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Šípka oboma smermi: $names';
  @override
  String whiteboardArrowLine(String names) => 'Čiara k: $names';
  @override
  String get whiteboardConnectCard => 'Prepojiť s inou kartou';
  @override
  String get whiteboardMoveToGroup => 'Presunúť do inej skupiny';
  @override
  String get whiteboardAddToGroup => 'Pridať kartu sem';
  @override
  String get whiteboardAddHere => 'Pridať do stredu obrazovky';
  @override
  String get whiteboardAddLibraryNote => 'Poznámka alebo súbor z knižnice';
  @override
  String get whiteboardAddSystemFile => 'Obrázok alebo súbor';
  @override
  String get whiteboardAddFromLibrary => 'Pridať poznámku alebo súbor';
  @override
  String get whiteboardFindFile => 'Hľadať poznámky a súbory';
  @override
  String get whiteboardAlreadyHere => 'Už je na tejto tabuli';
  @override
  String get whiteboardEditText => 'Upraviť text';
  @override
  String get whiteboardFileMissing => 'Súbor sa nenašiel';
  @override
  String get whiteboardKindText => 'Text';
  @override
  String get whiteboardKindNote => 'Poznámka';
  @override
  String get whiteboardKindPicture => 'Obrázok';
  @override
  String get whiteboardKindBook => 'Kniha';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Komiks';
  @override
  String get whiteboardKindAudio => 'Zvuk';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Tabuľa';
  @override
  String get whiteboardKindFile => 'Súbor';
  @override
  String get whiteboardKindPage => 'Webová stránka';
  @override
  String get whiteboardKindGroup => 'Skupina';
  @override
  String get whiteboardKindOther => 'Karta';
  @override
  String get whiteboardEmptyText => 'Prázdny text';
  @override
  String get whiteboardUnnamedGroup => 'Skupina bez názvu';
  @override
  String get whiteboardOpenAddressTitle => 'Otvoriť v inej aplikácii?';
  @override
  String get whiteboardOpenAddressBody =>
      'Táto adresa nie je webová stránka. Otvorí ju iná aplikácia:';
  @override
  String get whiteboardConnectPrompt => 'Ťuknite na kartu, ku ktorej vedie';
  @override
  String get whiteboardAddCard => 'Pridať';
  @override
  String get whiteboardGroupName => 'Názov skupiny';
  @override
  String get whiteboardArrowLabel => 'Popis šípky';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Šípka: „$from“ → „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Hrot na začiatku';
  @override
  String get whiteboardArrowHeadEnd => 'Hrot na konci';
  @override
  String get whiteboardConnect => 'Prepojiť';
  @override
  String whiteboardConnectFrom(String name) => 'Od: „$name“';
  @override
  String get whiteboardBringToFront => 'Preniesť do popredia';
  @override
  String get whiteboardSendToBack => 'Preniesť do pozadia';
  @override
  String get whiteboardTurnIntoNote => 'Zmeniť na poznámku';
  @override
  String get whiteboardCopyCards => 'Kopírovať karty';
  @override
  String get whiteboardPaste => 'Prilepiť';
  @override
  String get whiteboardColorCyan => 'Azúrová';
  @override
  String get whiteboardChooseText => 'Vybrať text';
  @override
  String whiteboardTextsTwice(int count) => 'Texty ponechané dvakrát: $count';
  @override
  String whiteboardChosen(int count) => 'Vybraté: $count';
  @override
  String get whiteboardFirstText => 'Prvý text';
  @override
  String get whiteboardSecondText => 'Druhý text';
  @override
  String get whiteboardMergedAlready => 'Už zlúčené';
  @override
  String get whiteboardFromElsewhere => 'Odinakiaľ';
  @override
  String get whiteboardExportPdf => 'Exportovať ako PDF';
  @override
  String get whiteboardZoomTo100 => 'Priblíženie na 100 %';
  @override
  String get whiteboardNameNewNote => 'Názov poznámky';
  @override
  String get whiteboardWebAddress => 'Adresa stránky';
  @override
  String get whiteboardSelectionLabel => 'Čo je vybrané';
  @override
  String get kanbanColumnTodo => 'Treba urobiť';
  @override
  String get kanbanColumnDoing => 'Rozpracované';
  @override
  String get kanbanColumnDone => 'Hotovo';
  @override
  String get showKanbanTooltip => 'Zobraziť tabuľu';
  @override
  String get kanbanAddCard => 'Pridať kartu';
  @override
  String get kanbanAddColumn => 'Pridať stĺpec';
  @override
  String get kanbanCardHint => 'Názov karty';
  @override
  String get kanbanColumnHint => 'Názov stĺpca';
  @override
  String get kanbanCardActions => 'Akcie karty';
  @override
  String get kanbanColumnActions => 'Akcie stĺpca';
  @override
  String get kanbanDeleteColumn => 'Odstrániť stĺpec';
  @override
  String get kanbanMoveLeft => 'Presunúť doľava';
  @override
  String get kanbanMoveRight => 'Presunúť doprava';
  @override
  String get kanbanMoveUp => 'Presunúť nahor';
  @override
  String get kanbanMoveDown => 'Presunúť nadol';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Karta $position z $total, stĺpec $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Presunuté do $column, pozícia $position z $total';
  @override
  String get kanbanMoveTo => 'Presunúť do…';
  @override
  String get kanbanLongPressHint => 'Podržaním karty ju presuniete';
  @override
  String get kanbanEmptyColumn => 'V tomto stĺpci nie sú žiadne karty';
  @override
  String get kanbanEditCard => 'Upraviť kartu';
  @override
  String get kanbanSetLimit => 'Nastaviť limit kariet…';
  @override
  String get kanbanClearLimit => 'Odstrániť limit';
  @override
  String get kanbanLimitHint => 'Najvyšší počet kariet v stĺpci';
  @override
  String get kanbanCollapseColumn => 'Zbaliť stĺpec';
  @override
  String get kanbanExpandColumn => 'Rozbaliť stĺpec';
  @override
  String get kanbanUnsorted => 'Bez stĺpca';
  @override
  String get kanbanQueryNoColumns =>
      'Pridajte do frontmatteru zoznam columns:, ktorým určíte stĺpce tabule.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Zatiaľ žiadna poznámka nemá štítok #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Otvoriť $path';
  @override
  String get tasksForNoteTitle => 'Úlohy k tejto poznámke';
  @override
  String get tasksForNoteEmpty => 'Žiadna úloha na túto poznámku neodkazuje';
  @override
  String get tasksForNoteNew => 'Nová úloha';
  @override
  String get tasksForNoteNewHere => 'Nová úloha k tejto poznámke';
  @override
  String get moveToTasks => 'Presunúť do úloh';
  @override
  String get moveToTasksConfirm => 'Presunúť';
  @override
  String get movedToTasksOne => 'Presunuté do úloh';
  @override
  String movedToTasks(int n) => 'Presunuté do úloh: $n';
  @override
  String get moveToTasksHasSubItems => 'Má podpoložky — najprv presuňte tie';
  @override
  String get moveToTasksNeedsItem => 'Umiestnite kurzor na položku s políčkom';
  @override
  String get moveToTasksSubtitle =>
      'Zmení položky s políčkom na úlohy a odstráni ich z poznámky';
  @override
  String get todoBlockTitle => 'Úlohy';
  @override
  String get todoBlockLinkedHere => 'prepojené s touto poznámkou';
  @override
  String todoBlockLinkedTo(String note) => 'prepojené s $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontext $name';
  @override
  String todoBlockTag(String name) => 'štítok $name';
  @override
  String viewNot(String what) => 'nie $what';
  @override
  String viewWith(String what) => 's poľom „$what“';
  @override
  String viewWithout(String what) => 'bez poľa „$what“';
  @override
  String get todoBlockDueOverdue => 'po termíne';
  @override
  String get todoBlockDueToday => 'termín dnes';
  @override
  String todoBlockDueWithin(int days) => 'termín do $days dní';
  @override
  String todoBlockDueOn(String date) => 'termín $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'termín od $from do $to';
  @override
  String todoBlockPriority(String range) => 'priorita $range';
  @override
  String get todoBlockDoneOnly => 'hotové';
  @override
  String get todoBlockOpenAndDone => 'otvorené aj hotové';
  @override
  String get todoBlockSortPriority => 'podľa priority';
  @override
  String get todoBlockSortFile => 'v poradí súboru';
  @override
  String todoBlockUnknownKey(String key) => 'Neznámy kľúč $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Neznámy kľúč $key — mysleli ste $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Nedá sa prečítať „$value“ pre $key. Očakáva sa: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key potrebuje hodnotu';
  @override
  String get todoBlockNoColon => 'Očakáva sa „kľúč: hodnota“';
  @override
  String todoBlockRepeatedKey(String key) => '$key je uvedený dvakrát';
  @override
  String todoBlockLine(int n) => 'Riadok $n bloku';
  @override
  String todoBlockNoNote(String name) => 'Žiadna poznámka nezodpovedá $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Viaceré poznámky zodpovedajú $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1
      ? 'každý deň'
      : (n <= 4)
      ? 'každé $n dni'
      : 'každých $n dní';
  @override
  String recurWeeks(int n) => n == 1
      ? 'každý týždeň'
      : (n <= 4)
      ? 'každé $n týždne'
      : 'každých $n týždňov';
  @override
  String recurMonths(int n) => n == 1
      ? 'každý mesiac'
      : (n <= 4)
      ? 'každé $n mesiace'
      : 'každých $n mesiacov';
  @override
  String recurYears(int n) => n == 1
      ? 'každý rok'
      : (n <= 4)
      ? 'každé $n roky'
      : 'každých $n rokov';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'každý pracovný deň'
      : (n <= 4)
      ? 'každé $n pracovné dni'
      : 'každých $n pracovných dní';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 6, 7}.contains(weekday)
        ? const ['1.', '2.', '3.', '4.', 'posledná']
        : const ['1.', '2.', '3.', '4.', 'posledný'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, od termínu';
  @override
  String get todoRepeat => 'Opakovanie';
  @override
  String get todoRepeatNever => 'Nikdy';
  @override
  String get todoRepeatCustom => 'Vlastné…';
  @override
  String get recurEvery => 'Každé';
  @override
  String get recurUnitDays => 'Dni';
  @override
  String get recurUnitWeeks => 'Týždne';
  @override
  String get recurUnitMonths => 'Mesiace';
  @override
  String get recurUnitYears => 'Roky';
  @override
  String get recurFromDueDate => 'Od termínu';
  @override
  String get recurFromCompletion => 'Od dokončenia';

  @override
  String get settingsSectionDictionaries => 'Slovníky';

  @override
  String get dictionariesIntro =>
      'Významy sa hľadajú v slovníkoch uložených v tomto zariadení, jeden na '
      'jazyk. Vyhľadávanie nikdy nejde cez internet.';

  @override
  String get dictionariesInstalled => 'Nainštalované';

  @override
  String get dictionariesDownload => 'Stiahnuť slovník';

  @override
  String get dictionariesSearchHint => 'Hľadať jazyk';

  @override
  String get dictionariesNoneInstalled =>
      'Zatiaľ nie je nainštalovaný žiadny slovník.';

  @override
  String get dictionariesUnavailable =>
      'Zatiaľ nie sú na stiahnutie žiadne slovníky.';

  @override
  String get dictionariesNoMatch => 'Hľadaniu nezodpovedá žiadny jazyk.';

  @override
  String get dictionariesAllInstalled =>
      'Všetky dostupné slovníky sú nainštalované.';

  @override
  String dictionaryDefinitions(String language) => 'Definície: $language';

  @override
  String dictionaryServes(String languages) => 'Pre: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Odstrániť slovník $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Uvoľní $size. Môžete si ho stiahnuť znova.';

  @override
  String get dictionaryUnpacking => 'Rozbaľuje sa…';

  @override
  String dictionaryIndexing(int percent) => 'Vytvára sa index… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Nedá sa použiť: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Slovník $language sa nepodarilo odstrániť: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Jazyk PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF svoj jazyk neuvádza, preto sa použije prvý jazyk pravopisu '
      'knižnice, kým ho nezmeníte v paneli významov. Voľba sa pamätá pre '
      'daný súbor.';

  @override
  String get dictionaryNotice =>
      'Slovníky sú v dátovom priečinku aplikácie, nie v knižnici: '
      'nesynchronizujú sa a nie sú to poznámky. Index slovníka sa po '
      'odstránení sám obnoví.';

  @override
  String get dictionaryLicense =>
      'Texty z Wiktionary, CC BY-SA 4.0 a GFDL, získané pomocou wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Index sa nepodarilo vytvoriť: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Vyhľadať';

  @override
  String get lookUpSelectWord =>
      'Vyberte slovo, ktorého význam chcete vyhľadať';

  @override
  String get lookUpCopy => 'Kopírovať definíciu';

  @override
  String get lookUpAnnotate => 'Anotovať definíciou';

  @override
  String get lookUpLanguageTitle => 'Hľadať v jazyku';

  @override
  String get lookUpBack => 'Späť na predchádzajúce hľadanie';

  @override
  String lookUpFromForm(String form) => 'Z tvaru „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Z tvaru „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) =>
      'Tvar slova „$lemma“ ($tags)';

  @override
  String lookUpFormOfPlain(String lemma) => 'Tvar slova „$lemma“';

  @override
  String get lookUpForms => 'Tvary';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Píše sa aj „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Definícia v angličtine';

  @override
  String get lookUpDidYouMean => 'Mali ste na mysli';

  @override
  String get lookUpNearby => 'Susedné heslá';

  @override
  String lookUpNoDefinition(String language) => '$language · bez definície';

  @override
  String lookUpNotFound(String language) =>
      'Slovník: $language – heslo pre toto neexistuje a nie je ani tvar, z '
      'ktorého by sa dalo odvodiť.';

  @override
  String lookUpNoPack(String language) =>
      'Slovník: $language – v tomto zariadení nie je k dispozícii.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Stiahnuť $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'alebo zmeniť jazyk';

  @override
  String lookUpNoPackOffered(String language) =>
      'Slovník: $language – zatiaľ nie je na stiahnutie.';

  @override
  String lookUpUnavailable(String language) =>
      'Slovník: $language – nedá sa použiť.';

  @override
  String get lookUpOpenSettings => 'Otvoriť slovníky v Nastaveniach';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'podstatné meno',
    'name': 'vlastné meno',
    'verb': 'sloveso',
    'adj': 'prídavné meno',
    'adv': 'príslovka',
    'pron': 'zámeno',
    'det': 'determinant',
    'prep': 'predložka',
    'postp': 'poslepozícia',
    'conj': 'spojka',
    'intj': 'citoslovce',
    'num': 'číslovka',
    'article': 'člen',
    'particle': 'častica',
    'prefix': 'predpona',
    'suffix': 'prípona',
    'phrase': 'fráza',
    'proverb': 'príslovie',
    'abbrev': 'skratka',
    'contraction': 'kontrakcia',
    'masculine': 'mužský rod',
    'feminine': 'ženský rod',
    'neuter': 'stredný rod',
    'common': 'spoločný rod',
    'singular': 'jednotné číslo',
    'plural': 'množné číslo',
    'dual': 'duál',
    'first-person': '1. osoba',
    'second-person': '2. osoba',
    'third-person': '3. osoba',
    'present': 'prítomný čas',
    'past': 'minulý čas',
    'future': 'budúci čas',
    'imperfect': 'imperfektum',
    'preterite': 'préteritum',
    'participle': 'príčastie',
    'infinitive': 'infinitív',
    'gerund': 'gerundium',
    'indicative': 'oznamovací spôsob',
    'subjunctive': 'konjunktív',
    'conditional': 'podmieňovací spôsob',
    'imperative': 'rozkazovací spôsob',
    'comparative': 'komparatív',
    'superlative': 'superlatív',
    'diminutive': 'zdrobnenina',
    'nominative': 'nominatív',
    'accusative': 'akuzatív',
    'genitive': 'genitív',
    'dative': 'datív',
    'definite': 'určitý',
    'indefinite': 'neurčitý',
    'active': 'činný rod',
    'passive': 'trpný rod',
    'alternative': 'alternatívny tvar',
  };

  @override
  String get shortcutReaderSection => 'Čítanie kníh a PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nový vývojový diagram';
  @override
  String get diagramBuilderTitleSequence => 'Nový sekvenčný diagram';
  @override
  String get diagramBuilderTitlePie => 'Nový koláčový graf';
  @override
  String get diagramBuilderTitleMindMap => 'Nová myšlienková mapa';
  @override
  String get diagramBuilderEditTitleMindMap => 'Upraviť myšlienkovú mapu';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Myšlienková mapa. Témy: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Pridať tému pod túto';
  @override
  String get diagramBuilderAddTopicBeside => 'Pridať tému vedľa tejto';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Vymazať túto tému?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Vymazaním sa vymažú aj témy pod ňou: $count.';
  @override
  String get diagramBuilderShapePlain => 'Bez obrysu';
  @override
  String get diagramBuilderShapeCloud => 'Oblak';
  @override
  String get diagramBuilderShapeBang => 'Výbuch';
  @override
  String get diagramBuilderTitleGantt => 'Nový Ganttov diagram';
  @override
  String get diagramBuilderEditTitleGantt => 'Upraviť Ganttov diagram';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Ganttov diagram. Úlohy: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Pridajte úlohu, aby sa diagram zobrazil.';
  @override
  String get diagramBuilderAddTask => 'Úloha';
  @override
  String get diagramBuilderAddTaskAfter => 'Pridať úlohu za túto';
  @override
  String get diagramBuilderTaskStarts => 'Začína';
  @override
  String get diagramBuilderTaskEnds => 'Končí';
  @override
  String get diagramBuilderTaskPrevious => 'Keď skončí predchádzajúca';
  @override
  String get diagramBuilderTaskOnDate => 'K dátumu';
  @override
  String diagramBuilderTaskUntil(String name) => 'Do začiatku: $name';
  @override
  String get diagramBuilderTaskLasts => 'Trvá';
  @override
  String get diagramBuilderTaskHours => 'Hodiny';
  @override
  String get diagramBuilderTaskMinutes => 'Minúty';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Zapíšte ho ako $format';
  @override
  String get diagramBuilderTaskProgress => 'Priebeh';
  @override
  String get diagramBuilderTaskPlanned => 'Naplánovaná';
  @override
  String get diagramBuilderTaskActive => 'Prebieha';
  @override
  String get diagramBuilderTaskDone => 'Hotová';
  @override
  String get diagramBuilderTaskCritical => 'Kritická';
  @override
  String get diagramBuilderTaskMilestone => 'Míľnik';
  @override
  String get diagramBuilderDaysOff => 'Voľné dni';
  @override
  String get diagramBuilderDayOff => 'Dátum';
  @override
  String get diagramBuilderAxisFormat => 'Dátumy na osi';
  @override
  String get diagramBuilderTitleTimeline => 'Nová časová os';
  @override
  String get diagramBuilderEditTitleTimeline => 'Upraviť časovú os';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Časová os. Obdobia: $periods. Udalosti: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Pridajte obdobie, aby sa časová os zobrazila.';
  @override
  String get diagramBuilderAddPeriod => 'Obdobie';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Vymazať toto obdobie?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Vymazaním sa vymažú aj jeho udalosti: $count.';
  @override
  String get diagramBuilderTitleState => 'Nový stavový diagram';
  @override
  String get diagramBuilderEditTitleState => 'Upraviť stavový diagram';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Stavový diagram. Stavy: $states. Šípky: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Pridajte stav, aby sa diagram zobrazil.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stavy $count';
  @override
  String get diagramBuilderAddState => 'Stav';
  @override
  String get diagramBuilderAddStateAfter => 'Pridať stav za tento';
  @override
  String get diagramBuilderAddStateBeside => 'Pridať stav vedľa tohto';
  @override
  String get diagramBuilderShapeStart => 'Začiatok';
  @override
  String get diagramBuilderShapeEnd => 'Koniec';
  @override
  String get diagramBuilderShapeFork => 'Rozdelenie alebo spojenie';
  @override
  String get diagramBuilderNoStates =>
      'Zatiaľ žiadne stavy. Pridajte ich nižšie.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Zatiaľ žiadne šípky. Spojte dva stavy pomocou Šípky.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Vymazať tento stav?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stavy v skupine: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Zatiaľ žiadne skupiny. Skupina je stav, ktorý obsahuje ďalšie.';
  @override
  String diagramBuilderNoteOn(String name) => 'Poznámka k: $name';
  @override
  String get diagramBuilderClose => 'Zavrieť';
  @override
  String get diagramBuilderInsert => 'Vložiť';
  @override
  String get diagramBuilderDiscardTitle => 'Zahodiť tento diagram?';
  @override
  String get diagramBuilderDiscardBody =>
      'To, čo ste tu vytvorili, ešte nie je v poznámke.';
  @override
  String get diagramBuilderDiscard => 'Zahodiť';
  @override
  String get diagramBuilderKeepEditing => 'Pokračovať v úpravách';
  @override
  String get diagramBuilderPreviewCaption =>
      'Nakreslil Niman, tak ako sa zobrazí v poznámke';
  @override
  String get diagramBuilderMermaidText => 'Text Mermaid';
  @override
  String get diagramBuilderFit => 'Prispôsobiť zobrazeniu';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Vývojový diagram. Kroky: $steps. Šípky: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekvenčný diagram. Účastníci: $participants. Správy a poznámky: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Koláčový graf. Výseče: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Pridajte krok, aby sa zobrazil vývojový diagram.';
  @override
  String get diagramBuilderEmptySequence =>
      'Pridajte účastníka, aby sa zobrazil diagram.';
  @override
  String get diagramBuilderEmptyPie =>
      'Pridajte výseč s hodnotou nad nulou, aby sa zobrazil graf.';
  @override
  String get diagramBuilderCannotDraw => 'Zatiaľ sa to nedá nakresliť.';
  @override
  String get diagramBuilderMore => 'Ďalšie akcie';
  @override
  String get diagramBuilderDragHandle => 'Presunutím zmeníte poradie';
  @override
  String get diagramBuilderLabel => 'Popis';
  @override
  String get diagramBuilderText => 'Text';
  @override
  String get diagramBuilderFrom => 'Z';
  @override
  String get diagramBuilderTo => 'Do';
  @override
  String get diagramBuilderTitle => 'Nadpis';
  @override
  String get diagramBuilderShowValues => 'Zobraziť hodnoty';
  @override
  String get diagramBuilderSlices => 'Výseče';
  @override
  String diagramBuilderTotal(String total) => '$total celkom';
  @override
  String get diagramBuilderAddSlice => 'Výseč';
  @override
  String get diagramBuilderValue => 'Hodnota';
  @override
  String get diagramBuilderValueDown => 'Znížiť hodnotu';
  @override
  String get diagramBuilderValueUp => 'Zvýšiť hodnotu';
  @override
  String get diagramBuilderValueInvalid => 'Zadajte číslo väčšie ako nula';
  @override
  String get diagramBuilderDirection => 'Smer';
  @override
  String get diagramBuilderDirectionDown => 'Dole';
  @override
  String get diagramBuilderDirectionRight => 'Vpravo';
  @override
  String get diagramBuilderDirectionUp => 'Hore';
  @override
  String get diagramBuilderDirectionLeft => 'Vľavo';
  @override
  String diagramBuilderStepsTab(int count) => 'Kroky $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Šípky $count';
  @override
  String get diagramBuilderAddStep => 'Krok';
  @override
  String get diagramBuilderAddChoice => 'Voľba';
  @override
  String get diagramBuilderAddArrow => 'Šípka';
  @override
  String get diagramBuilderShape => 'Tvar';
  @override
  String get diagramBuilderShapeBox => 'Obdĺžnik';
  @override
  String get diagramBuilderShapeRounded => 'Zaoblený obdĺžnik';
  @override
  String get diagramBuilderShapePill => 'Kapsula';
  @override
  String get diagramBuilderShapeChoice => 'Voľba';
  @override
  String get diagramBuilderShapeCircle => 'Kruh';
  @override
  String get diagramBuilderNoSteps =>
      'Zatiaľ žiadne kroky. Pridajte ich nižšie.';
  @override
  String get diagramBuilderNoArrows =>
      'Zatiaľ žiadne šípky. Spojte dva kroky pomocou Šípky.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Vymazať tento krok?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Vymazaním sa vymažú aj šípky, ktoré sa ho týkajú: $arrows.';
  @override
  String get diagramBuilderEdit => 'Upraviť';
  @override
  String get diagramBuilderNewArrow => 'Nová šípka';
  @override
  String get diagramBuilderEditArrow => 'Upraviť šípku';
  @override
  String get diagramBuilderSwap => 'Vymeniť Z a Do';
  @override
  String get diagramBuilderLine => 'Čiara';
  @override
  String get diagramBuilderLineSolid => 'Plná';
  @override
  String get diagramBuilderLineDotted => 'Bodkovaná';
  @override
  String get diagramBuilderLineThick => 'Hrubá';
  @override
  String get diagramBuilderLineHidden => 'Skrytá';
  @override
  String get diagramBuilderEnds => 'Konce';
  @override
  String get diagramBuilderEndsArrow => 'Šípka';
  @override
  String get diagramBuilderEndsBoth => 'Oboma smermi';
  @override
  String get diagramBuilderEndsNone => 'Žiadne';
  @override
  String get diagramBuilderEndsCircle => 'Kruh';
  @override
  String get diagramBuilderEndsCross => 'Krížik';
  @override
  String get diagramBuilderArrowAdd => 'Pridať šípku';
  @override
  String get diagramBuilderArrowSave => 'Uložiť';
  @override
  String get diagramBuilderAddAfter => 'Pridať krok za tento';
  @override
  String get diagramBuilderAddBeside => 'Pridať krok vedľa tohto';

  @override
  String get diagramBuilderDrawingTab => 'Kresba';

  @override
  String get diagramBuilderListTab => 'Zoznam';

  @override
  String get diagramBuilderDragToConnect => 'Potiahnutím prepojíte';

  @override
  String get diagramBuilderAddParticipantAfter => 'Pridať účastníka za tohto';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dvojitý kruh';
  @override
  String get diagramBuilderShapeSubroutine => 'Podproces';
  @override
  String get diagramBuilderShapeDatabase => 'Databáza';
  @override
  String get diagramBuilderShapeHexagon => 'Šesťuholník';
  @override
  String get diagramBuilderShapeFlag => 'Vlajka';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Rovnobežník naklonený doprava';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Rovnobežník naklonený doľava';
  @override
  String get diagramBuilderShapeTrapezoid => 'Lichobežník';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Obrátený lichobežník';
  @override
  String get diagramBuilderColour => 'Farba';
  @override
  String get diagramBuilderColourNone => 'Žiadna';
  @override
  String get diagramBuilderColourGrey => 'Sivá';
  @override
  String get diagramBuilderColourRed => 'Červená';
  @override
  String get diagramBuilderColourOrange => 'Oranžová';
  @override
  String get diagramBuilderColourYellow => 'Žltá';
  @override
  String get diagramBuilderColourGreen => 'Zelená';
  @override
  String get diagramBuilderColourTeal => 'Modrozelená';
  @override
  String get diagramBuilderColourBlue => 'Modrá';
  @override
  String get diagramBuilderColourPurple => 'Fialová';
  @override
  String get diagramBuilderColourOther => 'Iná…';
  @override
  String get diagramBuilderColourCustom => 'Vlastná';
  @override
  String diagramBuilderColourClass(String name) => 'Trieda: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Skupiny $count';
  @override
  String get diagramBuilderGroup => 'Skupina';
  @override
  String get diagramBuilderGroupNone => 'Bez skupiny';
  @override
  String get diagramBuilderGroupNew => 'Nová skupina';
  @override
  String diagramBuilderGroupSteps(int count) => 'Kroky v skupine: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Zatiaľ žiadne skupiny. Skupina je rámček s nadpisom okolo niektorých '
      'krokov.';
  @override
  String get diagramBuilderDirectionAsChart => 'Rovnaký ako diagram';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Odstrániť túto skupinu?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Jej obsah zostane. Odstránia sa aj šípky, ktoré sa skupiny týkajú: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Odstrániť niektoré šípky?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Šípka nemôže viesť k prázdnej skupine ani spájať skupinu s tým, čo je '
      'v nej. Šípok na odstránenie: $arrows.';
  @override
  String get diagramBuilderKept => 'Ponechané tak, ako je napísané';
  @override
  String diagramBuilderKeptAfter(String name) => 'Za: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Na začiatku';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Alternatívy';
  @override
  String get diagramBuilderBlockOpt => 'Voliteľné';
  @override
  String get diagramBuilderBlockLoop => 'Cyklus';
  @override
  String get diagramBuilderBlockPar => 'Súbežne';
  @override
  String get diagramBuilderBlockCritical => 'Kritické';
  @override
  String get diagramBuilderBlockBreak => 'Prerušenie';
  @override
  String get diagramBuilderBlockRect => 'Farebné pozadie';
  @override
  String get diagramBuilderBlockSection => 'Sekcia';
  @override
  String get diagramBuilderBlockAddSection => 'Pridať sekciu';
  @override
  String diagramBuilderBlockEnd(String block) => 'Koniec bloku: $block';
  @override
  String get diagramBuilderBlockWrap => 'Vložiť do bloku';
  @override
  String get diagramBuilderActivationStart => 'Stane sa aktívnym';
  @override
  String get diagramBuilderActivationEnd => 'Už nie je aktívny';
  @override
  String get diagramBuilderActivity => 'Aktivita';
  @override
  String get diagramBuilderActivityNone => 'Bez zmeny';
  @override
  String get diagramBuilderActivityReceiver => 'Príjemca sa stane aktívnym';
  @override
  String get diagramBuilderActivitySender => 'Odosielateľ už nie je aktívny';
  @override
  String get diagramBuilderActivityStray =>
      'Tu nebol aktívny, preto iné aplikácie Mermaid tento diagram odmietnu.';
  @override
  String get diagramBuilderNumbering => 'Čísla správ';
  @override
  String get diagramBuilderNumberingOn => 'Zobrazené odtiaľto';
  @override
  String get diagramBuilderNumberingOff => 'Skryté odtiaľto';
  @override
  String get diagramBuilderNumberingStart => 'Prvé číslo';
  @override
  String get diagramBuilderNumberingStep => 'Prírastok';
  @override
  String get diagramBuilderBox => 'Rámček';
  @override
  String get diagramBuilderBoxNone => 'Bez rámčeka';
  @override
  String get diagramBuilderBoxNew => 'Nový rámček';
  @override
  String get diagramBuilderParticipants => 'Kto sa zúčastňuje';
  @override
  String get diagramBuilderParticipant => 'Účastník';
  @override
  String get diagramBuilderActor => 'Aktér';
  @override
  String get diagramBuilderName => 'Názov';
  @override
  String get diagramBuilderMoveLeft => 'Posunúť doľava';
  @override
  String get diagramBuilderMoveRight => 'Posunúť doprava';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Odstrániť tohto účastníka?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Odstránením sa odstránia aj správy a poznámky, ktoré ho uvádzajú: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Odstrániť';
  @override
  String get diagramBuilderMessages => 'Správy v poradí';
  @override
  String get diagramBuilderNoMessages => 'Zatiaľ žiadne správy.';
  @override
  String get diagramBuilderAddMessage => 'Správa';
  @override
  String get diagramBuilderAddNote => 'Poznámka';
  @override
  String get diagramBuilderReply => 'Odpoveď';
  @override
  String get diagramBuilderMessageKind => 'Štýl šípky';
  @override
  String get diagramBuilderMsgRequest => 'Požiadavka';
  @override
  String get diagramBuilderMsgLine => 'Čiara';
  @override
  String get diagramBuilderMsgDashedLine => 'Prerušovaná čiara';
  @override
  String get diagramBuilderMsgCross => 'Krížik';
  @override
  String get diagramBuilderMsgDashedCross => 'Prerušovaný krížik';
  @override
  String get diagramBuilderMsgAsync => 'Asynchrónne';
  @override
  String get diagramBuilderMsgDashedAsync => 'Prerušované asynchrónne';
  @override
  String get diagramBuilderNotePlacement => 'Kde';
  @override
  String get diagramBuilderNoteLeft => 'Naľavo od';
  @override
  String get diagramBuilderNoteRight => 'Napravo od';
  @override
  String get diagramBuilderNoteOver => 'Nad';
  @override
  String get diagramBuilderNoteAcross => 'Cez až po';
  @override
  String get diagramBuilderNoteAcrossNone => 'Len jeden';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Upraviť vývojový diagram';
  @override
  String get diagramBuilderEditTitleSequence => 'Upraviť sekvenčný diagram';
  @override
  String get diagramBuilderEditTitlePie => 'Upraviť koláčový graf';
  @override
  String get diagramBuilderSave => 'Uložiť';
  @override
  String get diagramEdit => 'Upraviť diagram';
  @override
  String get diagramEditAsText => 'Upraviť ako text';
  @override
  String get diagramSaveImage => 'Uložiť ako obrázok';
  @override
  String get diagramRefusedTitle => 'Tento diagram sa tu nedá upraviť';
  @override
  String diagramRefusedLine(int line, String reason) => 'Riadok $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Tento diagram má príliš veľa riadkov na pohodlnú úpravu tu. Upravte ho '
      'ako text.';
  @override
  String get diagramRefusedNested =>
      'Tento diagram je vnútri citátu alebo zoznamu, kam sa vizuálny editor '
      'nedostane. Upravte ho ako text.';
  @override
  String get diagramChangedTitle => 'Diagram sa zmenil';
  @override
  String get diagramChangedBody =>
      'Diagram v poznámke nie je ten, ktorý ste otvorili: medzitým sa zmenil. '
      'Uložením by ste túto zmenu prepísali.';
  @override
  String get diagramChangedAddBelow => 'Pridať pod ako nový diagram';
  @override
  String get diagramIssueComment =>
      'Obsahuje komentár (riadok, ktorý začína %%).';
  @override
  String get diagramIssueDirective => 'Obsahuje direktívu %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Obsahuje blok front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Obsahuje riadok so štýlom, ktorý vizuálny editor nevie priradiť k '
      'tomu, čo štýluje (class alebo linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Obsahuje subgraph, ktorý vizuálny editor nevie zachovať: s už použitým '
      'názvom, prázdny so šípkou doň alebo smer mimo akéhokoľvek subgraph.';
  @override
  String get diagramIssueBlock =>
      'Obsahuje else, and, option alebo end, ktoré nezodpovedá svojmu bloku.';
  @override
  String get diagramIssueGroup =>
      'Obsahuje box, ktorý je prázdny alebo zahŕňa viac než len účastníkov '
      'vedľa seba.';
  @override
  String get diagramIssueLifeline =>
      'Účastník sa vytvára alebo ruší v priebehu diagramu (create alebo '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Obsahuje text pre prístupnosť, ktorý vizuálny editor neuchováva.';
  @override
  String get diagramIssueEdge =>
      'Šípka je zapísaná v štýle, ktorý vizuálny editor neponúka.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Niečo je definované dvakrát, dvoma rôznymi spôsobmi.';
  @override
  String get diagramIssueMessageArrow =>
      'Správa používa šípku, ktorú vizuálny editor neponúka.';
  @override
  String get diagramIssueNotePlacement =>
      'Poznámka je umiestnená pri účastníkoch spôsobom, ktorý vizuálny editor '
      'neponúka.';
  @override
  String get diagramIssueIdentifier =>
      'Identifikátor sa nedá zachovať tak, ako je.';
  @override
  String get diagramIssueValue =>
      'Výseč má hodnotu, ktorá nie je väčšia ako nula.';
  @override
  String get diagramIssueUnknownStatement =>
      'Vizuálny editor tento príkaz nepozná.';
  @override
  String get diagramIssueSyntaxError =>
      'Mermaid nedokáže prečítať tento riadok.';
  @override
  String get diagramIssueWrongKind =>
      'Pre tento druh diagramu nie je formulár.';
  @override
  String get diagramIssueNotEquivalent =>
      'Vizuálny editor nedokázal zapísať tento diagram späť presne tak, ako je '
      'nakreslený.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Vyžaduje kurzor v koláčovom diagrame, vývojovom diagrame alebo diagrame '
      'sekvencie';
  @override
  String get commandNeedReadsAloud =>
      'Vyžaduje zariadenie, ktoré vie čítať nahlas';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Strana $page z $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Strany $first–$last z $pages · $percent %';
  @override
  String get comicLookTitle => 'Vzhľad komiksov';
  @override
  String get comicMoreTooltip => 'Ďalšie pre tento komiks';
  @override
  String get comicProgressHint =>
      'Ťuknutím alebo potiahnutím prejdete na stranu';
  @override
  String get comicAppliesTo => 'Platí pre';
  @override
  String get comicScopeThis => 'Tento komiks';
  @override
  String get comicScopeLibrary => 'Všetky komiksy v tejto knižnici';
  @override
  String get comicScopeDevice => 'Všetky komiksy otvorené zvonka';
  @override
  String comicScopeThisHint(String name) => '$name: tieto voľby platia len tu.';
  @override
  String get comicScopeLibraryHint =>
      'Východiskový bod každého komiksu v tejto knižnici.';
  @override
  String get comicScopeDeviceHint =>
      'Východiskový bod každého komiksu otvoreného mimo knižnice na tomto '
      'zariadení.';
  @override
  String get comicModeTitle => 'Čítanie';
  @override
  String get comicModePages => 'Jedna strana naraz';
  @override
  String get comicModeStream => 'Súvislý tok';
  @override
  String get comicWidthTitle => 'Šírka strán';
  @override
  String get comicWidthAutomatic => 'Automatická';
  @override
  String get comicWidthCustom => 'Vlastná';
  @override
  String get comicWidthWindow => 'Celé okno';
  @override
  String get comicWidthHint => 'Na užšej obrazovke ju strany vyplnia.';
  @override
  String get comicAxisTitle => 'Strany sa otáčajú';
  @override
  String get comicAxisHorizontal => 'Vodorovne';
  @override
  String get comicAxisVertical => 'Zvisle';
  @override
  String get comicDirectionTitle => 'Smer';
  @override
  String get comicDirectionLtr => 'Zľava doprava';
  @override
  String get comicDirectionRtl => 'Sprava doľava';
  @override
  String get comicSpreadsTitle => 'Dvojstrany';
  @override
  String get comicSpreadsNever => 'Nikdy';
  @override
  String get comicSpreadsWide => 'Na širokej obrazovke';
  @override
  String get comicSpreadsAlways => 'Vždy';
  @override
  String get comicCoverAloneTitle => 'Obálka samostatne';
  @override
  String get comicCoverAloneHint =>
      'Posunie dvojice o stranu, ak dvojstrany nesedia.';
  @override
  String get comicRecognisedManga => 'Rozpoznané ako manga podľa ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Rozpoznané ako webtoon';
  @override
  String get comicRecognisedStrips => 'Jeho strany sú dlhé pásy';
  @override
  String get comicUseLibraryLook => 'Použiť vzhľad knižnice';
  @override
  String get comicUseDeviceLook => 'Použiť vzhľad komiksov otvorených zvonka';
  @override
  String get comicLookSubtitle => 'Strany alebo tok, smer, motív';
  @override
  String comicPageLabel(int page) => 'Strana $page';
  @override
  String get comicCopyAreaLink => 'Kopírovať odkaz na túto oblasť';
  @override
  String get annotationPictureHint =>
      'Obrázok sa vloží do poznámky, uložený v '
      'priečinku príloh, s odkazom späť sem.';
  @override
  String get annotationPictureFailed =>
      'Pre túto anotáciu sa nepodarilo vytvoriť obrázok.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalógy';
  @override
  String get shelfYourLibrary => 'vaša knižnica';
  @override
  String get featureOffCatalogs => 'Vypnuté: len knihy samotnej knižnice';
  @override
  String get shelfAddCatalog => 'Pridať katalóg';
  @override
  String get shelfNoCatalogs =>
      'Zatiaľ žiadne katalógy. Pridajte jeden a prehliadajte jeho knihy.';
  @override
  String get catalogEdit => 'Upraviť';
  @override
  String get catalogEditTitle => 'Úprava katalógu';
  @override
  String get catalogRemove => 'Odstrániť';
  @override
  String catalogRemoveTitle(String name) => 'Odstrániť „$name“?';
  @override
  String get catalogRemoveBody =>
      'Katalóg zmizne z knižnice na všetkých zariadeniach a jeho heslo z '
      'tohto. Už stiahnuté knihy zostanú.';
  @override
  String get catalogAddressLabel => 'Adresa katalógu';
  @override
  String get catalogName => 'Názov';
  @override
  String get catalogPasswordNote =>
      'Heslo zostáva v tomto zariadení, v zabezpečenom úložisku systému. '
      'Názov, adresa a používateľ katalógu putujú s knižnicou: ostatné '
      'zariadenia sa pýtajú len na heslo.';
  @override
  String get catalogTry => 'Vyskúšať';
  @override
  String get catalogAdd => 'Pridať';
  @override
  String get catalogPlainWarning =>
      'Adresa je http://: heslo aj knihy putujú nešifrované. V domácej sieti '
      'alebo cez VPN to nevadí.';
  @override
  String catalogFound(String title) => 'Katalóg OPDS „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'Katalóg OPDS „$title“. Žiada používateľa a heslo.';
  @override
  String get catalogNeedsCredentials => 'Katalóg žiada používateľa a heslo.';
  @override
  String get catalogCredentialsRefused =>
      'Katalóg tohto používateľa a heslo neprijal.';
  @override
  String get catalogNotOpds => 'Adresa odpovedá, ale nie katalógom OPDS.';
  @override
  String get catalogNotFound => 'Na tejto adrese nič nie je.';
  @override
  String get catalogUnreachable => 'Katalóg sa nepodarilo zastihnúť.';
  @override
  String get catalogAddressEmpty => 'Zadajte adresu katalógu.';
  @override
  String get catalogAddressScheme =>
      'Adresa musí začínať http:// alebo https://.';
  @override
  String get catalogAddressCredentials =>
      'Používateľa a heslo nepíšte do adresy: majú vlastné polia.';
  @override
  String get catalogAddressInvalid => 'Toto nie je webová adresa.';
  @override
  String catalogPasswordTitle(String name) => 'Heslo pre „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Toto zariadenie ešte nemá heslo pre $user. Zostane tu, v zabezpečenom '
      'úložisku systému.';
  @override
  String get catalogEnterPassword => 'Zadať heslo';
  @override
  String get catalogBack => 'Späť';
  @override
  String get catalogSearchHint => 'Hľadať v katalógu';
  @override
  String get catalogEmpty => 'Nič tu nie je.';
  @override
  String get catalogMoreFailed => 'Ďalšiu stránku sa nepodarilo načítať.';
  @override
  String get catalogStateDrm => 'Chránené DRM: Niman to nevie otvoriť';
  @override
  String get catalogStateNoFormat => 'Žiadny formát, ktorý Niman otvorí';
  @override
  String catalogDownloading(String percent) => 'Sťahovanie $percent %';
  @override
  String get catalogDownloadingUnknown => 'Sťahovanie…';
  @override
  String get catalogFormats => 'Formát';
  @override
  String get catalogFormatNoOpen => 'v Nimane sa neotvorí';
  @override
  String catalogFromCatalog(String name) => 'Z katalógu $name';
  @override
  String get catalogDownloadIntoLibrary => 'Stiahnuť do knižnice';
  @override
  String get tabShelf => 'Knihy';
  @override
  String get shelfInLibrary => 'V knižnici';
  @override
  String shelfFromCatalog(String name) => 'z $name';
  @override
  String get shelfFromACatalog => 'z katalógu';
  @override
  String get shelfReading => 'Rozčítané';
  @override
  String get shelfAll => 'Všetky';
  @override
  String get shelfFound => 'Nájdené';
  @override
  String get shelfUnread => 'Neprečítané';
  @override
  String get shelfRead => 'Prečítané';
  @override
  String get shelfComics => 'Komiksy';
  @override
  String get shelfKind => 'Formát';
  @override
  String get shelfState => 'Stav čítania';
  @override
  String get shelfRating => 'Hodnotenie';
  @override
  String get shelfRatingAny => 'Akékoľvek hodnotenie';
  @override
  String get shelfRated => 'Hodnotené';
  @override
  String get shelfUnrated => 'Bez hodnotenia';
  @override
  String shelfStarsAtLeast(int stars) => '$stars hviezdičky a viac';
  @override
  String shelfStars(int stars) => '$stars z 5 hviezdičiek';

  @override
  String shelfChapters(int count) => '$count kap.';
  @override
  String get shelfWithReview => 'S recenziou';
  @override
  String get shelfWithHighlights => 'So zvýrazneniami';
  @override
  String get shelfOrigin => 'Pôvod';
  @override
  String get shelfOriginAny => 'Akýkoľvek pôvod';
  @override
  String get shelfInFolderOnly => 'Iba v priečinku';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Akýkoľvek autor';
  @override
  String get shelfSeries => 'Séria';
  @override
  String get shelfSeriesAny => 'Akákoľvek séria';
  @override
  String get shelfFindName => 'Nájsť meno';
  @override
  String get shelfYourRating => 'Vaše hodnotenie';
  @override
  String get shelfRatingHint =>
      'Opätovným klepnutím na vybranú hviezdičku hodnotenie zrušíte';
  @override
  String get shelfReview => 'Recenzia';
  @override
  String get shelfReviewHint => 'Ako sa vám páčila?';
  @override
  String get shelfReviewWhere =>
      'Uložené na začiatku poznámky s anotáciami knihy';
  @override
  String shelfReadOn(String date) => 'Prečítané $date';
  @override
  String get shelfMarkRead => 'Označiť ako prečítané';
  @override
  String get shelfMarkUnread => 'Označiť ako neprečítané';
  @override
  String get shelfReadAgain => 'Čítať znova od začiatku';
  @override
  String get shelfBookDetails => 'O knihe';
  @override
  String get shelfVerdictFailed => 'Poznámku knihy sa nepodarilo zapísať';
  @override
  String get shelfSaveCopy => 'Uložiť kópiu…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Nepodarilo sa pri $failed z $total kníh';
  @override
  String get shelfTrashOff =>
      'Kôš je vypnutý: knihu odstránenú tu by sa nedalo vrátiť';
  @override
  String get shelfOpenPlace => 'Otvoriť miesto';
  @override
  String get shelfSearch => 'Hľadať v knihách';
  @override
  String get shelfSearchHint => 'Názov alebo autor';
  @override
  String get shelfSort => 'Zoradiť podľa';
  @override
  String get shelfSortLastRead => 'Naposledy čítané';
  @override
  String get shelfSortUnread => 'Najprv neprečítané';
  @override
  String get shelfSortTitle => 'Názov';
  @override
  String get shelfSortAdded => 'Dátum pridania';
  @override
  String get shelfSortChapters => 'Kapitoly';
  @override
  String get shelfFilters => 'Filtre';
  @override
  String get shelfClearFilters => 'Zrušiť filtre';
  @override
  String get shelfNoBooks =>
      'Zatiaľ žiadne knihy. Tu sa zobrazia EPUB, PDF a komiksy z knižnice.';
  @override
  String get shelfNoMatch => 'Žiadna kniha nezodpovedá týmto filtrom.';
  @override
  String get shelfLoadFailed => 'Knihy sa nepodarilo načítať.';
  @override
  String get catalogStorageFull => 'V zariadení už nie je miesto.';
  @override
  String get catalogStorageFailed => 'Do priečinka knižnice sa nedá zapisovať.';
  @override
  String get catalogDownloadNotBook => 'Katalóg neposlal knihu.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ sa nepodarilo stiahnuť. $reason';
  @override
  String get booksFolderDefault => 'Knihy';
  @override
  String get unknownAuthorFolder => 'Neznámy autor';
  @override
  String get catalogDownloadFolderTitle => 'Priečinok na stiahnuté knihy';
  @override
  String get catalogDownloadFolderHint =>
      'Knihy sa ukladajú sem, do priečinka pre každého autora.';
  @override
  String get catalogReadOnline => 'Čítať online';
  @override
  String get catalogPageNotPicture => 'Katalóg neposlal obrázok.';
  @override
  String get catalogPagesNotListed =>
      'Katalóg neposlal zoznam strán tohto komiksu.';
  @override
  String get catalogPublicTitle => 'Verejné katalógy';
  @override
  String get catalogPublicAdded => 'Pridané';
  @override
  String get catalogPublicGutenberg =>
      'Bezplatné knihy vo verejnej doméne, v mnohých jazykoch';
  @override
  String get catalogPublicTextos =>
      'Bezplatné klasiky literatúry v španielčine';
  @override
  String get catalogPublicWolneLektury =>
      'Bezplatná poľská literatúra a školské čítanie';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formát';
  @override
  String get convertHow => 'Ako';
  @override
  String get convertWhere => 'Kam';
  @override
  String get convertHowBooks => 'Ako, pre knihy';
  @override
  String get convertHowFile => 'Jeden súbor na poznámku';
  @override
  String get convertHowFileDetail => 'Podpriečinky zostanú zachované';
  @override
  String get convertHowBook => 'Jedna kniha';
  @override
  String get convertHowBookDetail => 'Každá poznámka je kapitola';
  @override
  String get convertHowZip => 'Všetko v jednom zip';
  @override
  String get convertHowZipDetail => 'Jeden súbor na odoslanie';
  @override
  String get convertHowOnePdf => 'Jedno PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Každá poznámka na novej strane, najprv obsah';
  @override
  String get convertReasonPdfTooLarge =>
      'Poznámky sú na jedno PDF príliš veľké. Vytvorte zip.';
  @override
  String get convertPerChapterBooks => 'Priečinok pre každú knihu';
  @override
  String get convertWhereOutsideFiles =>
      'Do nového priečinka na zvolenom mieste';
  @override
  String get convertWhereOutsideMixed =>
      'Iba súbory poznámok; knihy a stránky sa stanú poznámkami v knižnici';
  @override
  String convertWhereLibraryAt(String folder) =>
      'V priečinku $folder · ťuknutím zmeníte';
  @override
  String get convertWhereBeside => 'Vedľa originálov';
  @override
  String get convertWhereBesideDetail => 'Každý výsledok vedľa svojho súboru';
  @override
  String convertLeftOut(String names) =>
      'Nie je čo previesť, vynechané: $names';
  @override
  String convertKindNotes(int n) => 'Poznámky: $n';
  @override
  String convertKindBooks(int n) => 'Knihy: $n';
  @override
  String convertKindPages(int n) => 'Webové stránky: $n';
  @override
  String get convertOriginalsStay => 'Originály zostanú tam, kde sú.';
  @override
  String get convertCounting => 'Počítajú sa poznámky…';
  @override
  String get convertNoNotes => 'Tu nie je žiadna poznámka na prevod.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Súbor sa nepodarilo prečítať.';
  @override
  String get convertReasonPrint => 'Stránku sa nepodarilo vytlačiť.';
  @override
  String get convertReasonOther => 'S týmto súborom sa niečo pokazilo.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Zastaviť';
  @override
  String get convertStopping => 'Zastavuje sa…';
  @override
  String get convertPaused => 'Pozastavené, kým je aplikácia na pozadí';
  @override
  String get convertPreparing => 'Pripravuje sa…';
  @override
  String get convertBusy => 'Už beží iný prevod.';
  @override
  String get convertReportDone => 'Prevod dokončený';
  @override
  String get convertReportProblems => 'Niektoré súbory sa nepodarilo previesť';
  @override
  String get convertReportStopped => 'Prevod zastavený';
  @override
  String get convertReportNone => 'Nič sa neprevedlo';
  @override
  String convertReportConverted(int n) => 'Prevedené: $n';
  @override
  String convertReportIn(String place) => 'V $place';
  @override
  String convertReportFailed(int n) => 'Neprevedené: $n';
  @override
  String convertReportNotReached(int n) => 'Nespracované: $n';
  @override
  String get convertReportDiskFull =>
      'Disk je plný, preto sa zvyšok neprevedol.';
  @override
  String get convertReportNoEngine =>
      'Tlačiareň PDF zmizla, preto sa zvyšok neprevedol.';
  @override
  String get convertClose => 'Zavrieť';
  @override
  String get convertNeedsLibrary =>
      'Ak chcete previesť súbory, otvorte knižnicu.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Prevod zlyhal: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Previesť…';
  @override
  String get convertLibraryCommand => 'Previesť knižnicu…';
  @override
  String get convertBookCommand => 'Previesť knihu…';
  @override
  String get convertPageCommand => 'Previesť webovú stránku…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Prílohy';
  @override
  String get attachmentsManage => 'Spravovať prílohy';
  @override
  String get attachmentsManageSubtitle =>
      'Všetky súbory knižnice s veľkosťou a poznámkami, ktoré ich používajú';
  @override
  String attachmentsSummary(int count, String size) => count == 1
      ? '$count súbor, $size'
      : count >= 2 && count <= 4
      ? '$count súbory, $size'
      : '$count súborov, $size';
  @override
  String get attachmentsNone => 'Zatiaľ žiadne prílohy';
  @override
  String get attachmentsImages => 'Obrázky';
  @override
  String get attachmentsAudio => 'Zvuk';
  @override
  String get attachmentsDocuments => 'Dokumenty';
  @override
  String get attachmentsOther => 'Ostatné';
  @override
  String get attachmentsUnused => 'Nepoužité';
  @override
  String get attachmentsDuplicates => 'Duplikáty';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Použité v $notes poznámke' : 'Použité v $notes poznámkach';
  @override
  String attachmentNotes(int notes) => notes == 1
      ? '$notes poznámka'
      : notes >= 2 && notes <= 4
      ? '$notes poznámky'
      : '$notes poznámok';
  @override
  String get attachmentNotUsed => 'Nepoužité';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count nepoužitý súbor, $size'
      : count >= 2 && count <= 4
      ? '$count nepoužité súbory, $size'
      : '$count nepoužitých súborov, $size';
  @override
  String get attachmentsUnusedNone => 'Všetky súbory sa používajú';
  @override
  String get attachmentsUnusedWait =>
      'Knižnica sa ešte načítava. Nepoužité súbory sa zobrazia, keď sa to '
      'skončí.';
  @override
  String get attachmentsUnusedBooks =>
      'Knihy, PDF a komiksy sa tu nikdy nezobrazujú.';
  @override
  String get attachmentNoUse => 'Nenašlo sa žiadne použitie';
  @override
  String get attachmentsCheckFirst => 'Najprv skontrolujte';
  @override
  String get attachmentsCheckFirstHint =>
      'Nevedie sem žiadny odkaz, ale názov je v texte niektorej poznámky.';
  @override
  String attachmentNamedIn(String note) => 'Spomenuté v poznámke $note';
  @override
  String get attachmentNamedInTrash => 'Spomenuté v poznámke v koši';
  @override
  String attachmentsTrashed(int count) => 'Presunuté do koša: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Trvalo vymazať $count súbor ($size)?'
      : count >= 2 && count <= 4
      ? 'Trvalo vymazať $count súbory ($size)?'
      : 'Trvalo vymazať $count súborov ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Kôš je v tejto knižnici vypnutý, takže súbory sa nebudú dať vrátiť. '
      'Staršie verzie poznámok sa nekontrolujú: niektorá ich ešte môže '
      'spomínať.';
  @override
  String attachmentsKept(int count) => 'Ponechané, lebo sa používajú: $count';
  @override
  String get attachmentsNotSaved =>
      'Otvorenú poznámku sa nepodarilo uložiť, takže sa nič nepresunulo.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups skupina, dá sa uvoľniť $size'
      : groups >= 2 && groups <= 4
      ? '$groups skupiny, dá sa uvoľniť $size'
      : '$groups skupín, dá sa uvoľniť $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Súbory rovnakej veľkosti sa prečítajú a porovnajú.';
  @override
  String get attachmentsDuplicatesFind => 'Nájsť duplikáty';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Čítanie súborov: $done z $total';
  @override
  String get attachmentsDuplicatesNone => 'Žiadny súbor tu nie je dvakrát';
  @override
  String attachmentIdentical(int count, String size) =>
      'Totožné súbory: $count, každý $size';
  @override
  String get attachmentKeepOne => 'Ponechať jeden';
  @override
  String get attachmentsKeepOneHint =>
      'Poznámky, ktoré používajú ostatné kópie, budú odkazovať na tú '
      'ponechanú a kópie sa presunú do koša.';
  @override
  String get attachmentsStayTitle => 'Niektoré kópie zostávajú';
  @override
  String get attachmentUsedElsewhere => 'Použité mimo poznámok';
  @override
  String get attachmentNameUnsure => 'Názov sa nedá vyhľadať';
  @override
  String get attachmentsUnusedUnread =>
      'Niektoré súbory sa nepodarilo prečítať, takže sa nedá určiť, ktoré sú '
      'nepoužité. Nič sa nepresunulo.';
  @override
  String attachmentFrees(String size) => 'Uvoľní $size';
  @override
  String get attachmentStayLink => 'Odkaz na súbor sa nedal zmeniť';
  @override
  String get attachmentStayNamed => 'Názov je stále v niektorom texte';
  @override
  String get attachmentStayChanged => 'Už to nie je ten istý súbor';
  @override
  String get attachmentStayFile => 'Súbor sa nepodarilo presunúť';
  @override
  String attachmentsUndoLeft(int count) => 'Nepodarilo sa vrátiť: $count';
  @override
  String attachmentsUnread(int count) => 'Nedá sa prečítať: $count';

  @override
  String get renameRulesTitle => 'Premenovať podľa pravidiel';

  @override
  String get renameRulesHint => 'Pravidlá sa použijú zhora nadol.';

  @override
  String get renameRulesRecipe => 'Recept';

  @override
  String get renameRulesRecipeDateFirst => 'Dátum na začiatku';

  @override
  String get renameRulesRecipeNumbered => 'Očíslovať za sebou';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor na začiatku';

  @override
  String get renameRulesRecipeNone => 'Žiadne pravidlá';

  @override
  String get renameRulesRecipeSave => 'Uložiť ako recept';

  @override
  String get renameRulesRecipeDelete => 'Vymazať recept';

  @override
  String get renameRulesRuleClean => 'Vyčistiť';

  @override
  String get renameRulesRuleDate => 'Dátum';

  @override
  String get renameRulesRuleCase => 'Veľké písmená';

  @override
  String get renameRulesRuleNumber => 'Číslovanie';

  @override
  String get renameRulesCleanUnderscores => 'Podčiarkovníky na medzery';

  @override
  String get renameRulesCleanSpaces => 'Nadbytočné medzery';

  @override
  String get renameRulesCleanCopies => '„(1)“ pri kópiách';

  @override
  String get renameRulesCleanAccents => 'Diakritika';

  @override
  String get renameRulesDateFormat => 'Zapísať takto';

  @override
  String get renameRulesDateNone => 'Odstrániť';

  @override
  String get renameRulesPlace => 'Kde';

  @override
  String get renameRulesPlaceStart => 'Na začiatku';

  @override
  String get renameRulesPlaceEnd => 'Na konci';

  @override
  String get renameRulesPlaceStay => 'Kde je';

  @override
  String get renameRulesCaseSentence => 'Prvé písmeno veľké';

  @override
  String get renameRulesCaseTitle => 'Každé Slovo Veľkým';

  @override
  String get renameRulesCaseLower => 'všetko malými';

  @override
  String get renameRulesCaseUpper => 'VŠETKO VEĽKÝMI';

  @override
  String get renameRulesFindBroken => 'Výraz nie je úplný: pravidlo čaká.';

  @override
  String get renameRulesTooSlow => 'Výraz trvá príliš dlho: zmeňte ho.';

  @override
  String get renameRulesNumberFrom => 'Začať od';

  @override
  String get renameRulesNumberDigits => 'Číslice';

  @override
  String get renameRulesTwins => 'Ak by dva súbory mali rovnaký názov';

  @override
  String get renameRulesTwinsNumber => 'Pridať 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Nechať starý názov';

  @override
  String get renameRulesTwinNumbered => 'Názov obsadený: očíslované';

  @override
  String get renameRulesTwinLeft => 'Názov obsadený: bez zmeny';

  @override
  String renameRulesLinksFollow(int count) =>
      'Odkazy, ktoré sa upravia: $count';

  @override
  String get renameRulesNothing => 'Žiadny názov sa nemení';

  @override
  String renameRulesDone(int count) => 'Premenované: $count';

  @override
  String get renameRulesUndoAll => 'Vrátiť všetko';

  @override
  String get renameRulesUndone => 'Názvy sú zase ako predtým.';

  @override
  String get renameRulesRules => 'Pravidlá';

  @override
  String get renameRulesExample => 'Podľa príkladu';

  @override
  String get renameRulesExampleHint =>
      'Napíšte jeden názov, ako ho chcete: Niman nájde pravidlá, ktoré '
      'ho dajú.';

  @override
  String get renameRulesExampleAnother => 'Ďalší príklad';

  @override
  String get renameRulesExampleFound => 'Nájdené pravidlá';

  @override
  String get renameRulesExampleNone =>
      'Žiadne pravidlo tento názov nedá: platí len pre tento súbor.';

  @override
  String get renameRulesExampleEdit => 'Upraviť pravidlá';

  @override
  String get renameRulesEmpty =>
      'Žiadne pravidlo: vyberte recept alebo pravidlo pridajte.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Server Niman';
  @override
  String get srvPreview =>
      'Server Niman je nový: funguje, ale stále sa skúša. Vaše súbory '
      'zostávajú ako vždy na každom zariadení; majte ich zálohu.';
  @override
  String get srvAddress => 'Adresa alebo odkaz';
  @override
  String get srvAddressAbout =>
      'Adresa vášho vlastného servera alebo odkaz, ktorý ste dostali: '
      'pozvánka, alebo odkaz vytvorený na inom vašom zariadení.';
  @override
  String get srvContinue => 'Pokračovať';
  @override
  String get srvSetupAbout =>
      'Tento server je nový. Pri spustení vypísal inštalačný kód: kto ho '
      'zadá, stane sa vlastníkom servera.';
  @override
  String get srvSetupCode => 'Inštalačný kód';
  @override
  String get srvYourName => 'Vaše meno, ako ho vidia ostatní';
  @override
  String get srvRecoverAbout =>
      'Tento server sa už používa. Aby ste sa s týmto zariadením dostali dnu, '
      'vytvorte odkaz na inom svojom zariadení (Synchronizácia, „Vaše '
      'zariadenia“, „Pridať zariadenie“), alebo sem zadajte svoj obnovovací '
      'kód.';
  @override
  String srvInvited(String from, String title) =>
      '$from s vami zdieľa „$title“';
  @override
  String get srvJoinMerges =>
      'Čo je v tejto knižnici a čo je na serveri, sa spojí. Nič sa nezmaže: '
      'kde sa súbor líši, vyberiete vy.';
  @override
  String get srvChooseLibrary => 'Ktorá knižnica';
  @override
  String get srvNewLibrary => 'Táto knižnica, na serveri nová';
  @override
  String srvCopiedLibrary(String path) => 'Kópia knižnice, aká bola: $path';
  @override
  String get srvRecoveryTitle => 'Obnovovací kód';
  @override
  String get srvRecoveryBody =>
      'Vaše poznámky sú zašifrované a server ich nemôže otvoriť. Ak prídete o '
      'všetky zariadenia, je tento kód jedinou cestou späť. Napíšte si ho na '
      'papier; kto ho má, môže čítať všetko.';
  @override
  String get srvRecoveryKept => 'Mám ho zapísaný';
  @override
  String get srvRecoveryAbout =>
      'Jediná cesta späť, ak prídete o všetky zariadenia';
  @override
  String get srvRecoveryMissing =>
      'Zatiaľ nezapísaný: bez neho strata zariadení znamená stratu toho, čo '
      'je na serveri';
  @override
  String get srvLinkQr => 'Odkaz ako QR kód';
  @override
  String get srvRoleOwner => 'Vlastník';
  @override
  String get srvRoleOwnerAbout =>
      'Číta, píše a rozhoduje, kto ďalší sa zúčastní';
  @override
  String get srvRoleEditor => 'Môže písať';
  @override
  String get srvRoleEditorAbout => 'Číta a mení všetko';
  @override
  String get srvRoleReader => 'Môže čítať';
  @override
  String get srvRoleReaderAbout => 'Číta a nemôže nič zmeniť';
  @override
  String get srvPeople => 'Ľudia';
  @override
  String srvYou(String name) => '$name (vy)';
  @override
  String get srvThroughLibrary => 'z knižnice';
  @override
  String get srvInvite => 'Pozvať niekoho';
  @override
  String get srvInviteAbout => 'Odkaz pre jednu osobu, platí tri dni';
  @override
  String get srvInviteRole => 'Čo smie táto osoba robiť?';
  @override
  String srvInviteTitle(String title) => 'Pozvánka do „$title“';
  @override
  String get srvInviteBody =>
      'Pošlite tento odkaz jednej osobe: funguje raz, do troch dní. Vloží sa '
      'v Nimane do Synchronizácia, Server Niman.';
  @override
  String get srvChangeRole => 'Zmeniť, čo smie táto osoba robiť';
  @override
  String srvRemovePersonTitle(String name) => 'Odobrať $name?';
  @override
  String get srvRemovePersonBody =>
      'Odteraz nedostane nič nové. Čo už na svojich zariadeniach má, tam '
      'zostane.';
  @override
  String get srvLeave => 'Opustiť túto knižnicu';
  @override
  String get srvLeaveAbout =>
      'Prestane sa s týmto zariadením synchronizovať. Vaše súbory tu zostanú.';
  @override
  String get srvDevices => 'Vaše zariadenia';
  @override
  String get srvDevicesAbout => 'Pridajte ďalšie, alebo odoberte stratené';
  @override
  String get srvThisDevice => 'Toto zariadenie';
  @override
  String get srvUnnamedDevice => 'Zariadenie bez mena';
  @override
  String srvSeen(String when) => 'Naposledy tu: $when';
  @override
  String get srvAddDevice => 'Pridať zariadenie';
  @override
  String get srvAddDeviceAbout =>
      'Odkaz pre ďalšie vaše zariadenie, platí pol hodiny';
  @override
  String get srvAddDeviceBody =>
      'Otvorte Niman na druhom zariadení, Synchronizácia, Server Niman, a '
      'vložte tento odkaz, alebo naň namierte fotoaparát. Dáva prístup ku '
      'všetkému, čo na serveri máte: nikomu ho neposielajte.';
  @override
  String get srvRemoveDevice => 'Odobrať toto zariadenie';
  @override
  String get srvRemoveDeviceBody =>
      'Už sa nebude môcť synchronizovať a vaše kľúče sa zmenia. Dostanete '
      'nový obnovovací kód: starý prestane platiť.';
  @override
  String get srvConnected => 'Pripojené';
  @override
  String get srvNotConnected => 'Nepripojené';
  @override
  String get srvSharedFolder => 'Zdieľaný priečinok';
  @override
  String get srvSharedNote => 'Zdieľaná poznámka';
  @override
  String get srvShareAction => 'Zdieľať…';
  @override
  String get srvShare => 'Zdieľať';
  @override
  String srvShareTitle(String name) => 'Zdieľať „$name“?';
  @override
  String get srvShareFolderBody =>
      'Zostane vo vašej knižnici tam, kde je, so všetkým, čo obsahuje. Potom '
      'pozvete ľudí, každého na čítanie alebo na písanie.';
  @override
  String get srvShareNoteBody =>
      'Zostane vo vašej knižnici tam, kde je, a obrázky, ktoré zobrazuje, idú '
      's ňou. Potom pozvete ľudí, každého na čítanie alebo na písanie.';
  @override
  String get srvUnshare => 'Prestať zdieľať';
  @override
  String get srvUnshareAbout =>
      'Všetci ostatní stratia prístup; čo už na svojich zariadeniach majú, '
      'tam zostane. Vo vašej knižnici sa nič nezmení.';
  @override
  String get srvPage => 'Stránka servera';
  @override
  String get srvPageAbout =>
      'Stav, štatistiky a nastavenia servera v prehliadači';
  @override
  String get srvLiveTitle => 'Písať spolu naživo';
  @override
  String get srvLiveAbout =>
      'Keď je poznámka otvorená na dvoch miestach, vidí každý písmená a '
      'kurzor toho druhého';
  @override
  String srvLiveWith(String names) => 'Práve tu: $names';
  @override
  String get srvReadOnly => 'Túto poznámku môžete čítať, nie meniť';
  @override
  String get srvPlainTitle => 'Čitateľná kópia na serveri';
  @override
  String get srvPlainAbout =>
      'Server zapisuje súbory aj do priečinka, na otvorenie a zálohovanie. '
      'Kto server spravuje, môže ich čítať.';
  @override
  String get srvPlainOff =>
      'Priečinok sa zo servera zmaže a knižnica dostane nový kľúč.';
  @override
  String get srvVersions => 'Na serveri';
  @override
  String get srvVersionsAbout => 'Verzie zo všetkých zariadení';
  @override
  String get srvDeleted => 'Zmazané na serveri';
  @override
  String get srvDeletedAbout =>
      'Súbory zmazané z ktoréhokoľvek zariadenia, ktoré možno vziať späť';
  @override
  String srvRestored(String path) => 'Obnovené: $path';
  @override
  String get srvEraseBody =>
      'Súbor a všetky jeho verzie sa zo servera zmažú a nikto ich nemôže '
      'vziať späť.';
  @override
  String get srvNothing => 'Nič tu nie je';
  @override
  String get srvErrorOffline => 'Server neodpovedá.';
  @override
  String get srvErrorNoAccount =>
      'Server toto zariadenie nepozná, alebo už nie.';
  @override
  String get srvErrorLinkGone =>
      'Tento odkaz už bol použitý, alebo je príliš starý. Požiadajte o iný.';
  @override
  String get srvErrorWrongCode => 'Tento kód neplatí, alebo už nie.';
  @override
  String get srvErrorWrongRecovery =>
      'Toto nie je obnovovací kód tohto servera.';
  @override
  String get srvErrorAlreadySetUp => 'Tento server už má vlastníka.';
  @override
  String get srvErrorAlreadyIn => 'Už ste vnútri.';
  @override
  String get srvErrorLastOwner =>
      'Musí zostať aspoň jeden vlastník. Najprv urobte vlastníkom niekoho '
      'iného.';
  @override
  String get srvErrorCreating =>
      'Na tomto serveri môže knižnice pridávať len jeho vlastník. Požiadajte '
      'o pozvánku.';
  @override
  String get srvErrorFull => 'Knižnica už nemá na serveri miesto.';
  @override
  String get srvErrorSharedAlready =>
      'Niečo v nej sa už zdieľa. Najprv to prestaňte zdieľať.';
  @override
  String get srvErrorRights => 'Toto tu nesmiete.';
  @override
  String get srvErrorVersion =>
      'Verzie aplikácie a servera sú príliš vzdialené. Aktualizujte tú '
      'staršiu.';
  @override
  String get srvErrorNotAServer =>
      'Na tejto adrese nie je žiadny server Niman.';
  @override
  String srvErrorOther(String why) => 'Nepodarilo sa: $why';
  @override
  String get sealTitle => 'Šifrovanie na tomto zariadení';
  @override
  String get sealAbout =>
      'Súbory tejto knižnice sú na tomto zariadení zašifrované a otvorí ich '
      'len Niman, s heslom.';
  @override
  String get sealAboutOthers =>
      'Iné programy ich tu už neotvoria a názvy súborov a priečinkov možno '
      'stále čítať. Vaše ostatné zariadenia a server sa nemenia.';
  @override
  String get sealAboutForget =>
      'Bez hesla už tieto súbory nikto neotvorí. Zapíšte si ho.';
  @override
  String get sealAboutLess =>
      'Widgety z tejto knižnice nič neukazujú a pripomienky nehovoria, čoho '
      'sa týkajú.';
  @override
  String get sealAgain => 'Heslo ešte raz';
  @override
  String get sealDiffer => 'Heslá nie sú rovnaké.';
  @override
  String get sealShort => 'Použite aspoň 8 znakov.';
  @override
  String get sealWrong => 'Toto nie je správne heslo.';
  @override
  String get sealKeep => 'Na tomto zariadení otvárať bez pýtania';
  @override
  String get sealKeepAbout =>
      'Kľúč uchováva systém. Kto môže používať toto zariadenie, môže knižnicu '
      'otvoriť.';
  @override
  String get sealStart => 'Zašifrovať knižnicu';
  @override
  String get sealWorking => 'Šifrujú sa súbory';
  @override
  String get sealOpening => 'Odoberá sa šifrovanie';
  @override
  String get sealWait =>
      'Nechajte Niman otvorený. Pri prerušení sa nič nestratí: bude sa '
      'pokračovať pri ďalšom otvorení knižnice.';
  @override
  String sealProgress(String done, String all) => '$done z $all súborov';
  @override
  String get sealDone => 'Knižnica je zašifrovaná.';
  @override
  String get sealUndone => 'Knižnica už nie je zašifrovaná.';
  @override
  String sealLeft(String files) =>
      'Tieto súbory sa nedali zmeniť a sú, aké boli: $files';
  @override
  String sealAsk(String name) => '„$name“ je zašifrovaná';
  @override
  String get sealOthers => 'Iné knižnice';
  @override
  String get sealLock => 'Zamknúť teraz';
  @override
  String get sealLockAbout => 'Zavrie knižnicu a nabudúce sa opýta na heslo';
  @override
  String get sealChange => 'Zmeniť heslo';
  @override
  String get sealNew => 'Nové heslo';
  @override
  String get sealChanged => 'Heslo bolo zmenené.';
  @override
  String get sealStop => 'Odobrať šifrovanie';
  @override
  String get sealStopAbout =>
      'Kto môže používať toto zariadenie, bude môcť súbory znova čítať.';
  @override
  String get sealReminder => 'Pripomienka';
  @override
  String get sealReminderAbout => 'Prečítate si ju v Nimane.';
  @override
  String get sealCopied =>
      'Toto je čitateľná kópia: čo v nej zmeníte, sa do knižnice nevráti.';
  @override
  String srvOutside(String files) =>
      'Jeho poznámky zobrazujú súbory, ktoré v ňom nie sú: $files. Ľudia, s '
      'ktorými ho zdieľate, by ich nevideli.';
  @override
  String get srvBringIn => 'Presunúť ich doň a zdieľať';
  @override
  String get srvShareWithout => 'Zdieľať bez nich';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ je zdieľaný: všetci v ňom uvidia, čo tam presuniete.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ je zdieľaný: čo z neho presuniete preč, zmizne ľuďom, s '
      'ktorými ho zdieľate.';
  // End of the sync server.
}
