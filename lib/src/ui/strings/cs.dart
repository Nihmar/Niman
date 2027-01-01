// The Czech strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class CzechStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'leden',
    'únor',
    'březen',
    'duben',
    'květen',
    'červen',
    'červenec',
    'srpen',
    'září',
    'říjen',
    'listopad',
    'prosinec',
  ];
  @override
  List<String> get monthNamesShort => const [
    'led',
    'úno',
    'bře',
    'dub',
    'kvě',
    'čvn',
    'čvc',
    'srp',
    'zář',
    'říj',
    'lis',
    'pro',
  ];
  @override
  List<String> get weekdayNames => const [
    'pondělí',
    'úterý',
    'středa',
    'čtvrtek',
    'pátek',
    'sobota',
    'neděle',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'po',
    'út',
    'st',
    'čt',
    'pá',
    'so',
    'ne',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Koš';
  @override
  String get trashOpenTitle => 'Otevřít koš';
  @override
  String get trashUseTitle => 'Používat koš';
  @override
  String get trashSubtitle => 'Když je vypnuto, mazání je trvalé';
  @override
  String get trashAutoEmptyTitle => 'Automatické vyprázdnění koše';
  @override
  String get trashAutoEmptySubtitle =>
      'Starší smazané položky zmizí natrvalo při otevření knihovny';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nikdy'
      : switch (days) {
          1 => '1 den',
          >= 2 && <= 4 => '$days dny',
          _ => '$days dní',
        };
  @override
  String get debugLogsTitle => 'Ladící protokoly';
  @override
  String get debugLogsSubtitle =>
      'Zapisuje události aplikace do paměťového bufferu';
  @override
  String get lineNumbersTitle => 'Čísla řádků';
  @override
  String get lineNumbersSubtitle =>
      'Zobrazí sloupec čísel řádků v editoru poznámek';
  @override
  String get readableLineLengthTitle => 'Čitelná délka řádku';
  @override
  String get readableLineLengthSubtitle =>
      'Držet text poznámky ve vystředěném sloupci místo přes celou šířku okna';
  @override
  String get noteColumnWidthTitle => 'Šířka sloupce';
  @override
  String get noteColumnWidthSubtitle =>
      'Jak široký je sloupec poznámky; 100% je výchozí';
  @override
  String get keyboardOnOpenTitle => 'Klávesnice při otevření';
  @override
  String get keyboardOnOpenSubtitle =>
      'Zobrazí klávesnici hned po otevření poznámky. Když je vypnuto, až při '
      'prvním dotyku.';
  @override
  String get editorKindSource => 'Zdrojový Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Text se svými značkami, například # a **';
  @override
  String get editorKindWysiwygSubtitle => 'Formátovaný text, upravovaný přímo';
  @override
  String get editorKindLastOn => 'Alespoň jeden editor musí zůstat zapnutý';
  @override
  String get settingsFolderToCreate => 'k vytvoření';
  @override
  String get settingsFolderOnUse =>
      'Chybějící složka se vytvoří, až bude poprvé potřeba.';
  @override
  String get settingsFolderIsFile => 'Existuje soubor s tímto názvem';
  @override
  String get settingsFolderUnreadable => 'Nelze přečíst';
  @override
  String get settingsSearchHint => 'Hledat v nastavení';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 nalezené nastavení' : '$count nalezená nastavení';
  @override
  String get settingsSearchNothing =>
      'Žádné nastavení se tak nejmenuje. Zkuste kratší slovo, nebo otevřete:';
  @override
  String get settingsSearchFeaturesHint => 'Všechno, co jde zapnout';
  @override
  String get settingsWordsThemes =>
      'tmavý, světlý, tmavý režim, noc, barvy, vzhled';
  @override
  String get settingsWordsTextSize =>
      'velký text, malý text, zvětšení, lupa, větší písmo';
  @override
  String get settingsWordsSpelling =>
      'pravopis, překlepy, chyby, červené podtržení, korektor';
  @override
  String get settingsWordsSync =>
      'záloha, zálohování, cloud, heslo, účet, další zařízení';
  @override
  String get settingsWordsShortcuts => 'klávesy, kombinace kláves, klávesnice';
  @override
  String get settingsWordsFolders => 'cesta, umístění, kam se ukládají soubory';
  @override
  String get settingsWordsClock => 'hodiny, hodina';
  @override
  String get settingsWordsTray =>
      'minimalizovat, pozadí, ikona, zavírací tlačítko';
  @override
  String get settingsWordsFeatures =>
      'předvolba, zapnout, vypnout, skrýt, zjednodušit';
  @override
  String get settingsWordsAbout =>
      'o aplikaci, verze, informace, nápověda, nahlásit problém';
  @override
  String get settingsWordsProperties => 'metadata, hlavička, pole';
  @override
  String get settingsWordsOcr => 'skenovat, fotka, text z obrázků';
  @override
  String get settingsWordsTranscription =>
      'hlas, diktování, řeč na text, nahrávka';
  @override
  String get settingsWordsTrash =>
      'obnovit, smazané poznámky, staré verze, vrátit';
  @override
  String get settingsWordsReminders => 'oznámení, upozornění, budík';
  @override
  String get settingsWordsNavigation =>
      'dolní lišta, karty, nabídka, úvodní stránka';
  @override
  String get settingsWordsStudy =>
      'kartičky, rozložené opakování, balíčky, opakování';
  @override
  String get settingsWordsIndex =>
      'opravit, chybějící poznámky, hledání nic nenajde';
  @override
  String get settingsWordsDictionaries =>
      'význam, definice, vyhledat slovo, slovní zásoba';
  @override
  String get settingsToggleOn => 'Zapnuto';
  @override
  String get settingsToggleOff => 'Vypnuto';
  @override
  String settingTurnOnFirst(String setting) => 'Nejdřív zapněte „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Přepnout na editor WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Přepnout na zdrojový Markdown';
  @override
  String get switchToSourceLabel => 'Zdroj';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Vzhled a čtení';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Vzhled editoru';
  @override
  String get settingsEditorTidy => 'Úklid Markdownu';
  @override
  String get settingsSectionReminders => 'Připomínky';
  @override
  String get keyboardShortcutsTitle => 'Klávesové zkratky';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Knihovna $name';
  @override
  String get settingsGroupLibraryHint => 'platí jen pro tuto knihovnu';
  @override
  String get settingsGroupAppHint => 'platí pro všechny knihovny';
  @override
  String get settingsAreaGeneral => 'Obecné';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Jazyk, oznamovací oblast, aktualizace' : 'Jazyk, aktualizace';
  @override
  String get settingsAreaHelp => 'Nápověda a info';
  @override
  String get settingsHelpHint =>
      'Příkazy, tahák k Markdownu, changelog, diagnostika';
  @override
  String get settingsAppearanceHint => 'Text, knihy, komiksy';
  @override
  String get settingsSectionDiagnostics => 'Diagnostika';
  @override
  String get settingsAreaJournal => 'Deník a kalendář';
  @override
  String get settingsJournalHint => 'Záznamy, události, připomínky';
  @override
  String get settingsAreaIndex => 'Index a hledání';
  @override
  String get settingsIndexHint => 'PDF a knihy, oprava indexu';
  @override
  String get settingsSectionSearchMisses => 'Když hledání nenajde poznámku';
  @override
  String get reindexSubtitle =>
      'Znovu načte poznámky z disku. Zkuste nejdřív tohle.';
  @override
  String get rebuildIndexSubtitle => 'Začne od nuly. Poznámek se to nedotkne.';
  @override
  String get settingsAreaTransfer => 'Import, převod, export';
  @override
  String get settingsSectionImport => 'Import';
  @override
  String get settingsSectionConvert => 'Převod';
  @override
  String get settingsSectionCalendars => 'Kalendáře';
  @override
  String get settingsScopeDevice => 'jen na tomto zařízení';
  @override
  String get settingsScopeLibrary => 'pro tuto knihovnu, na všech zařízeních';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Složky a cesty';
  @override
  String get settingsAreaTrashHistory => 'Koš a historie';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Je potřeba připojená fyzická klávesnice';
  @override
  String get settingsSectionUpdates => 'Aktualizace';
  @override
  String get autoUpdateTitle => 'Automatické aktualizace';
  @override
  String get autoUpdateSubtitle =>
      'Kontroluje GitHub Releases při spuštění a každých 6 hodin';
  @override
  String get checkForUpdatesTitle => 'Zkontrolovat aktualizace';
  @override
  String updateAvailableMessage(Object version) =>
      'Je k dispozici Niman $version';
  @override
  String get updateUpToDate => 'Niman je aktuální';
  @override
  String get updateNoneFound => 'Zatím nebyla nalezena žádná nová verze';
  @override
  String get updateCheckFailed => 'Kontrola aktualizací selhala';
  @override
  String get updateInstallerStarted => 'Instalátor spuštěn';
  @override
  String updateDownloading(Object percent) => 'Stahování… $percent %';
  @override
  String get updateLater => 'Později';
  @override
  String get updateInstallPermissionTitle => 'Povolte instalaci aktualizace';
  @override
  String get updateInstallPermissionBody =>
      'Android se jednou zeptá, než Niman smí instalovat své aktualizace. '
      'Zapněte pro Niman „Povolit z tohoto zdroje“ a vraťte se: instalace '
      'bude pokračovat.';
  @override
  String get updateOpenSettings => 'Otevřít nastavení';
  @override
  String get updateInstallerFailed => 'Instalátor se nepodařilo otevřít';
  @override
  String get updateInstallPermissionMissing =>
      'Aktualizaci nelze nainstalovat, dokud Niman nemá povolení '
      'instalovat aplikace. Stažený soubor zůstává uložen: „Stáhnout“ '
      'jej nainstaluje bez opětovného stahování.';
  @override
  String get updateReleasePage => 'Stránka vydání';
  @override
  String get updateTestingBuild =>
      'Testovací sestavení se neaktualizují sama: další nainstalujte ručně.';
  @override
  String get updateFromAppStore => 'Niman aktualizuje App Store.';
  @override
  String get updateFromReleasePage =>
      'Na počítači se Niman neaktualizuje sám: stáhněte novou verzi z '
      'GitHubu a nainstalujte ji stejně jako tuto.';
  @override
  String get settingsSpellCheckTitle => 'Kontrola pravopisu';
  @override
  String get settingsSpellCheckSubtitle =>
      'Podtrhuje překlepy, zatímco píšete.';
  @override
  String get spellCheckDictionaryTitle => 'Slovník';
  @override
  String get spellCheckDictionarySystem => 'Systémový výchozí';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Výběr slovníků';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Vyberte všechny jazyky, ve kterých je knihovna napsaná. Slovo '
      'projde, když je zná některý z vybraných slovníků; bez výběru '
      'rozhoduje jazyk systému.';
  @override
  String get spellCheckNoDictionaries =>
      'Na tomto systému nebyly nalezeny žádné slovníky.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Kontrola pravopisu';
  @override
  String get spellCheckTitle => 'Pravopis';
  @override
  String get spellCheckEmpty => 'Žádné překlepy.';
  @override
  String get spellLanguageLabel => 'Jazyk poznámky';
  @override
  String get spellLanguageAuto => 'Jazyky knihovny';
  @override
  String get spellLanguageMissing =>
      'Pro tento jazyk není slovník: poznámka se nekontroluje.';
  @override
  String get spellCheckUnavailable =>
      'hunspell není nainstalován na tomto systému.';
  @override
  String get spellCheckNoSuggestions => 'Žádné návrhy';
  @override
  String spellCheckCount(int count) => '$count ke kontrole';
  @override
  String spellCheckLine(int line) => 'řádek $line';
  @override
  String get addWordToDictionary => 'Přidat do slovníku';
  @override
  String get spellCheckIgnore => 'Ignorovat';

  @override
  String indentWidthValue(int spaces) => '$spaces mezerníky';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Jasnost';
  @override
  String get themeBrightnessSubtitle => 'Světlý, tmavý nebo nastavení zařízení';
  @override
  String get themeBrightnessSystem => 'Systém';
  @override
  String get themeBrightnessDay => 'Světlý';
  @override
  String get themeBrightnessNight => 'Tmavý';
  @override
  String get themeTitle => 'Motiv';
  @override
  String get themePaletteSystem => 'Systém';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Motivy';
  @override
  String get themesInUse => 'Používá se';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nový motiv';
  @override
  String get themeNewName => 'Název';
  @override
  String get themeNewStartFrom => 'Začít od';
  @override
  String get themeNewRandom => 'Náhodné barvy';
  @override
  String get themeNameTaken => 'Motiv s tímto názvem už existuje';
  @override
  String themeDeleteBody(String name) =>
      'Smazat „$name“? Jeho barvy zmizí navždy.';
  @override
  String get themeDuplicate => 'Duplikovat';
  @override
  String get themeMenuTooltip => 'Akce motivu';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Upravit';
  @override
  String get themeEditorTitle => 'Upravit motiv';
  @override
  String get themeEditorChrome => 'Rozhraní';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Seznamy úkolů (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalendář';
  @override
  String get calendarNewEvent => 'Nová událost';
  @override
  String get calendarAdd => 'Přidat';
  @override
  String get calendarEndOptional => 'Konec (nepovinné)';
  @override
  String get calendarRemindMe => 'Připomenout';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min před';
  @override
  String get calendarLinePreview => 'Řádek, jak bude zapsán';
  @override
  String get calendarAddEvent => 'Přidat událost';
  @override
  String get calendarOpenInFile => 'Otevřít v calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Připomenutí v $time';
  @override
  String get calendarEndsNever => 'Nikdy nekončí';
  @override
  String calendarEndsOn(String date) => 'Končí $date';
  @override
  String get calendarSkipAction => 'Přeskočit';
  @override
  String get calendarScopeEditTitle => 'Upravit opakovanou událost';
  @override
  String get calendarScopeDeleteTitle => 'Smazat opakovanou událost';
  @override
  String get calendarScopeThis => 'Tato událost';
  @override
  String get calendarScopeFollowing => 'Tato a následující události';
  @override
  String get calendarScopeAll => 'Všechny události';
  @override
  String get calendarEventDay => 'Den';
  @override
  String get journalCalendarTitle => 'Kalendář';
  @override
  String get journalCalendarNewTabTitle => 'Otevírat záznamy na nové kartě';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Záznam otevřený z kalendáře dostane vlastní kartu, místo aby '
      'nahradil otevřenou poznámku. V telefonu zůstávají otevřené '
      'všechny poznámky tak jako tak.';
  @override
  String get journalEventTimesTitle => 'Časy událostí';
  @override
  String get journalEventTimesSubtitle =>
      'Jak jsou zapsané v souboru, nebo jako hodiny ve vašem pásmu';
  @override
  String get journalEventTimesWritten => 'Jak jsou zapsané';
  @override
  String get journalEventTimesClock => 'Hodiny';
  @override
  String get themeEditorRolesHint =>
      'Každá barva se jmenuje jako v exportovaném souboru';
  @override
  String get themeEditorDiscardTitle => 'Zahodit změny';
  @override
  String get themeEditorDiscardBody => 'Barvy, které jste změnili, se neuloží';
  @override
  String get themeEditorDiscard => 'Zahodit';
  @override
  String get themeEditorBadColor => 'Použijte #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportovat';
  @override
  String themeExportDone(String where) => 'Motiv exportován do $where';
  @override
  String themeFileFailed(String error) => 'Motiv se nepodařilo přenést: $error';
  @override
  String get themeImport => 'Importovat';
  @override
  String get themeImportInvalid => 'Tento soubor není motiv Nimanu';
  @override
  String themeImportVersion(int version) =>
      'Tento motiv je z novějšího Nimanu (verze $version)';
  @override
  String themeImportBadRole(String role) => 'Soubor neuvádí barvu pro „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Velikost textu rozhraní';
  @override
  String get uiTextScaleSubtitle =>
      'Strom, záložky a dialogy; nad nastavením systému';
  @override
  String get noteTextScaleTitle => 'Velikost textu poznámek';
  @override
  String get noteTextScaleSubtitle => 'Editor a náhled, vždy v souladu';
  @override
  String get sourceFontTitle => 'Písmo editoru zdrojového textu';
  @override
  String get sourceFontSubtitle =>
      'Písmo, kterým je vysázeno okno se zdrojovým textem; náhled si drží '
      'písmo poznámky';
  @override
  String get sourceFontMonospace => 'Neproporcionální';
  @override
  String get sourceFontSansSerif => 'Bez patek';
  @override
  String get sourceFontSerif => 'S patkami';
  @override
  String get epubLookTitle => 'Vzhled knih';
  @override
  String get epubLookSubtitle =>
      'Motiv, písmo a velikost textu knih EPUB, zvlášť od poznámek';
  @override
  String get epubSameAsApp => 'Jako aplikace';
  @override
  String get epubFontTitle => 'Písmo';
  @override
  String get epubFontSerif => 'Patkové';
  @override
  String get epubFontSans => 'Bezpatkové';
  @override
  String get epubFontMono => 'Neproporcionální';
  @override
  String get epubTextSizeTitle => 'Velikost textu';
  @override
  String get epubScopeThis => 'Tato kniha';
  @override
  String get epubScopeAll => 'Všechny knihy';
  @override
  String get epubScopeThisHint => 'Změny zde platí jen pro tuto knihu';
  @override
  String get epubScopeAllHint => 'Pro knihy bez vlastních voleb';
  @override
  String get epubUseSharedLook => 'Použít hodnoty všech knih';
  @override
  String get epubThemeForAll => 'Tato karta platí pro všechny knihy';
  @override
  String get epubTwoPagesTitle => 'Dvě stránky na široké obrazovce';
  @override
  String get epubHyphenateTitle => 'Dělení slov';
  @override
  String get epubHyphenateMissing => 'Není pro jazyk této knihy';
  @override
  String get epubIndentTitle => 'Odsazení prvního řádku';
  @override
  String get epubWeightTitle => 'Tloušťka textu';
  @override
  String get epubWeightOnlyLiterata => 'Jen s písmem Literata';
  @override
  String get epubTabText => 'Text';
  @override
  String get epubTabParagraphs => 'Odstavce';
  @override
  String get epubTabPage => 'Stránka';
  @override
  String get epubLetterSpacingTitle => 'Mezery mezi písmeny';
  @override
  String get epubWordSpacingTitle => 'Mezery mezi slovy';
  @override
  String get epubLineSpacingTitle => 'Řádkování';
  @override
  String get epubParagraphSpacingTitle => 'Mezery mezi odstavci';
  @override
  String get epubMarginTitle => 'Okraje';
  @override
  String get epubColumnAsNotes => 'Jako poznámky';
  @override
  String get epubJustifyTitle => 'Zarovnání do bloku';
  @override
  String get epubSpacingNone => 'Žádné';
  @override
  String get epubResetTab => 'Obnovit tuto kartu';
  @override
  String get epubColumnFull => 'Text už vyplňuje obrazovku';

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
  String get epubProgressShowBook => 'Zobrazit postup v knize';
  @override
  String get epubProgressShowTime => 'Zobrazit zbývající čas';
  @override
  String get epubProgressShowChapter => 'Zobrazit postup v kapitole';
  @override
  String get epubMoreTooltip => 'Další akce pro tuto knihu';

  @override
  String get epubEditAction => 'Upravit text';

  @override
  String get epubEditFromHere => 'Upravit odsud';

  @override
  String get epubEditPreviousChapter => 'Předchozí kapitola';

  @override
  String get epubEditNextChapter => 'Další kapitola';

  @override
  String get epubEditChecking => 'Kontroluje se, zda lze tuto knihu upravovat…';

  @override
  String get epubEditNeedsLibrary =>
      'Přidejte knihu do knihovny, abyste ji mohli upravovat.';

  @override
  String get epubEditProtected =>
      'Tato kniha je chráněná (DRM): nelze ji upravovat.';

  @override
  String get epubEditSigned =>
      'Tato kniha je podepsaná nakladatelem: změna by podpis porušila.';

  @override
  String get epubEditUnsupportedZip =>
      'Soubor této knihy je sestaven tak, že jej nelze bezpečně přepsat.';

  @override
  String get epubEditNotABook => 'Tento soubor není kniha EPUB.';

  @override
  String get epubEditUnreadable =>
      'Tuto knihu se nepodařilo přečíst, aby šla zkontrolovat.';

  @override
  String epubEditLocked(String reason) => 'Pouze pro čtení: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Tuto kapitolu nelze upravovat: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Žádné změny'
      : count == 1
      ? '$count změněný odstavec'
      : count >= 2 && count <= 4
      ? '$count změněné odstavce'
      : '$count změněných odstavců';

  @override
  String get epubEditDraftKept => 'Koncept uložený v tomto zařízení';

  @override
  String epubEditStrip(int count) => count == 1
      ? 'K uložení: $count odstavec'
      : count >= 2 && count <= 4
      ? 'K uložení: $count odstavce'
      : 'K uložení: $count odstavců';

  @override
  String get epubEditStripMerged =>
      'Kniha se změnila poté, co jste tyto změny napsali. Použily se znovu '
      'tam, kde je text stejný.';

  @override
  String get epubEditContinue => 'Pokračovat v úpravách';

  @override
  String get epubEditDiscard => 'Zahodit';

  @override
  String get epubEditDiscardTitle => 'Zahodit změny?';

  @override
  String get epubEditDiscardBody =>
      'Neuložené změny v této knize budou ztraceny. Nelze to vrátit zpět.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? 'Do změněné knihy se nepodařilo umístit $count váš odstavec'
      : count >= 2 && count <= 4
      ? 'Do změněné knihy se nepodařilo umístit $count vaše odstavce'
      : 'Do změněné knihy se nepodařilo umístit $count vašich odstavců';

  @override
  String get epubEditShow => 'Zobrazit';

  @override
  String get epubEditUnplacedTitle => 'Odstavce, které se nepodařilo umístit';

  @override
  String get epubEditUnplacedBody =>
      'Kniha se změnila poté, co jste je napsali. Zůstávají tady, dokud je '
      'nedáte na správné místo nebo je nezavřete.';

  @override
  String get epubEditCopy => 'Kopírovat';

  @override
  String get epubEditDismiss => 'Zavřít';

  @override
  String get epubEditBookChanged =>
      'Kniha se na disku změnila od jejího otevření. Čte se znovu.';

  @override
  String get epubEditLoadFailed =>
      'Tuto kapitolu se nepodařilo otevřít k úpravám.';

  @override
  String epubEditEditorLabel(String chapter) => 'Úpravy: $chapter';

  @override
  String get epubEditLineBreak => 'Zalomení řádku v odstavci';

  @override
  String get epubEditNewParagraph => 'Nový odstavec';

  @override
  String get epubEditLeaveTitle => 'Odejít s neuloženými změnami?';

  @override
  String get epubEditLeaveBody =>
      'Vaše změny ještě nejsou uloženy v knize. Ponechte je jako koncept v '
      'tomto zařízení a pokračujte později, nebo je zahoďte: zahození nelze '
      'vrátit zpět.';

  @override
  String get epubEditLeaveKeep => 'Ponechat koncept a odejít';

  @override
  String get epubEditPreviousChange => 'Předchozí změna';

  @override
  String get epubEditNextChange => 'Další změna';

  @override
  String get epubEditNoChangeToShow =>
      'V textu není co ukázat: zbývající změny jsou odstavce, které jste '
      'odstranili.';

  @override
  String get epubEditReadTooltip =>
      'Zpět ke čtení. Vaše změny zůstanou jako koncept v tomto zařízení.';

  @override
  String get epubEditSaveTooltip =>
      'Zkontrolujte změny a poté je uložte do knihy';

  @override
  String get epubEditCancelTooltip =>
      'Opustit editor. Pokud jsou tu změny, sami rozhodnete, co s nimi bude.';

  @override
  String get epubReplaceTitle => 'Nahradit v knize';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Výsledky: $hits · kapitoly: $chapters';

  @override
  String epubReplaceChosen(int count) => 'vybráno: $count';

  @override
  String get epubReplaceChooseAll => 'Vybrat všechny výsledky';

  @override
  String get epubReplaceScope =>
      'Prohledávají se nadpisy, odstavce, položky seznamů, citace a poznámky '
      'pod čarou; tabulky a kód ne.';

  @override
  String epubReplaceButton(int count) => 'Nahradit vybrané ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ se změní na „$after“';

  @override
  String epubReplaceDone(int count) => 'Nahrazeno: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nenahrazeno: $count';

  @override
  String get epubReplaceWhyLocked => 'v textu, který nelze upravit';

  @override
  String get epubReplaceWhyChanged => 'text se mezitím změnil';

  @override
  String get epubReplaceWhyEmpties => 'z odstavce by nic nezbylo';

  @override
  String get epubReplaceWhyLink => 'odkaz by zůstal bez textu';

  @override
  String get epubReplaceWhyUnwritable => 'slova tam nelze zapsat';

  @override
  String get epubReplaceWhyUnopened => 'kapitolu se nepodařilo otevřít';

  @override
  String get epubLockBytes => 'jeho text nelze zapsat zpět bajt po bajtu';

  @override
  String get epubLockNotXml => 'kapitola není správně utvořená';

  @override
  String get epubLockNoBody => 'kapitola nemá tělo';

  @override
  String get epubLockNotTraced => 'nepodařilo se najít jeho místo v knize';

  @override
  String get epubLockSeveralElements => 'skládá se z několika prvků knihy';

  @override
  String get epubLockMergedCells => 'tabulka se sloučenými buňkami';

  @override
  String get epubLockNestedTable => 'tabulka uvnitř tabulky';

  @override
  String get epubLockUnevenRows =>
      'tabulka, jejíž řádky mají různý počet buněk';

  @override
  String get epubLockSvg => 'vektorová kresba';

  @override
  String get epubLockFormula => 'vzorec';

  @override
  String get epubLockForeign => 'obsahuje prvek, který text nemůže zachovat';

  @override
  String get epubLockMissingPicture => 'obrázek, který kniha nemá';

  @override
  String get epubLockCode => 'kód';

  @override
  String get epubLockTerm => 'pojem ze seznamu definic';

  @override
  String get epubLockCallout => 'rámeček s poznámkou nebo diagram';

  @override
  String get epubLockTextAfterList => 'slova za vnořeným seznamem';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'blok HTML';

  @override
  String get epubLockLinkDefinition => 'definice odkazu';

  @override
  String get epubLockColumns => 'sloupce';

  @override
  String get epubLockAppBlock => 'blok, který kniha nemůže obsahovat';

  @override
  String get epubLockContents => 'obsah knihy';

  @override
  String epubFailNotStorable(String what) => 'Kniha toto nemůže uložit: $what.';

  @override
  String get epubFailNoteAdded =>
      'Poznámku pod čarou nelze přidat: poznámky pod čarou kapitoly patří '
      'celé knize.';

  @override
  String get epubFailNoteStillCited =>
      'Text poznámky pod čarou byl odstraněn, ačkoli ji kapitola stále cituje.';

  @override
  String get epubFailDanglingNote =>
      'Je tu odkaz na poznámku pod čarou, která neexistuje.';

  @override
  String get epubFailTableColumns =>
      'Sloupce tabulky nelze přidávat ani odebírat.';

  @override
  String get epubFailTableAlignment =>
      'Sloupcům tabulky nelze nastavit zarovnání.';

  @override
  String get epubFailTaskBox =>
      'Zaškrtávací políčko nelze přidat k položce seznamu ani z ní odebrat.';

  @override
  String get epubFailKindChange => 'Blok nelze změnit na tento druh bloku.';

  @override
  String get epubFailNoPlace => 'V kapitole není pro tento blok místo.';

  @override
  String get epubFailFormatting => 'Formátování tohoto odstavce nelze změnit.';

  @override
  String get epubFailRunsMerge =>
      'Odstraněním by se text po obou stranách spojil do jednoho odstavce.';

  @override
  String get epubFailItemShape =>
      'Položka seznamu nebo poznámka pod čarou může obsahovat jen jeden blok.';

  @override
  String get epubFailEmptyChapter => 'V kapitole by nezůstal žádný text.';

  @override
  String get epubFailUnreadable => 'Blok knihy se nepodařilo bezpečně přečíst.';

  @override
  String get epubFailMismatch =>
      'Kapitola by se nepřečetla zpět tak, jak byla napsána.';

  @override
  String get epubFailMalformed => 'Kapitola by nebyla správně utvořená.';

  @override
  String get epubEditElsewhere => 'Tato kniha se upravuje na jiném místě.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? 'Změněn $count odstavec v „$book“'
      : count >= 2 && count <= 4
      ? 'Změněny $count odstavce v „$book“'
      : 'Změněno $count odstavců v „$book“';

  @override
  String get epubReviewWorking => 'Čtou se vaše změny…';

  @override
  String get epubReviewKindChanged => 'Změněno';

  @override
  String get epubReviewKindReformatted => 'Změněno formátování';

  @override
  String get epubReviewKindAdded => 'Přidáno';

  @override
  String get epubReviewKindRemoved => 'Odebráno';

  @override
  String get epubReviewKindMoved => 'Přesunuto';

  @override
  String get epubReviewBefore => 'Před';

  @override
  String get epubReviewAfter => 'Po';

  @override
  String get epubReviewUndo => 'Vrátit tuto změnu';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? 'Aktualizuje se $count značka ve vašich poznámkách'
      : count >= 2 && count <= 4
      ? 'Aktualizují se $count značky ve vašich poznámkách'
      : 'Aktualizuje se $count značek ve vašich poznámkách';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '$count značka zůstává ve své poznámce a v knize pro ni už není místo'
      : count >= 2 && count <= 4
      ? '$count značky zůstávají ve svých poznámkách a v knize pro ně už není '
            'místo'
      : '$count značek zůstává ve svých poznámkách a v knize pro ně už není '
            'místo';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '$count zvýraznění sleduje text'
      : count >= 2 && count <= 4
      ? '$count zvýraznění sledují text'
      : '$count zvýraznění sleduje text';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '$count anotace sleduje text'
      : count >= 2 && count <= 4
      ? '$count anotace sledují text'
      : '$count anotací sleduje text';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '$count záložka sleduje text'
      : count >= 2 && count <= 4
      ? '$count záložky sledují text'
      : '$count záložek sleduje text';

  @override
  String epubReviewLinks(int count) => count == 1
      ? 'Aktualizuje se $count odkaz na tuto knihu'
      : count >= 2 && count <= 4
      ? 'Aktualizují se $count odkazy na tuto knihu'
      : 'Aktualizuje se $count odkazů na tuto knihu';

  @override
  String epubReviewLost(int count) => count == 1
      ? '$count pasáž už nemá v knize místo. Její zvýraznění zůstává v '
            'poznámce.'
      : count >= 2 && count <= 4
      ? '$count pasáže už nemají v knize místo. Jejich zvýraznění zůstávají v '
            'poznámkách.'
      : '$count pasáží už nemá v knize místo. Jejich zvýraznění zůstávají v '
            'poznámkách.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '$count citace, kterou jste změnili v poznámkách, zůstává tak, jak je.'
      : count >= 2 && count <= 4
      ? '$count citace, které jste změnili v poznámkách, zůstávají tak, jak '
            'jsou.'
      : '$count citací, které jste změnili v poznámkách, zůstává tak, jak '
            'jsou.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '$count poznámku se nepodařilo přečíst. Při uložení se to zkusí znovu.'
      : count >= 2 && count <= 4
      ? '$count poznámky se nepodařilo přečíst. Při uložení se to zkusí znovu.'
      : '$count poznámek se nepodařilo přečíst. Při uložení se to zkusí znovu.';

  @override
  String get epubReviewTrash =>
      'Kniha, jaká byla, přejde do koše, odkud ji můžete obnovit.';

  @override
  String epubReviewSyncSize(String size) =>
      'Synchronizace odešle celý soubor znovu ($size).';

  @override
  String get epubReviewNoTrash =>
      'Koš je vypnutý: ke knize, jaká byla, se nelze vrátit.';

  @override
  String get epubReviewNoTrashConfirm => 'Uložit bez cesty zpět';

  @override
  String get epubReviewCannot => 'Tento odstavec nelze zapsat';

  @override
  String get epubReviewGoTo => 'Přejít na odstavec';

  @override
  String get epubReviewSave => 'Uložit do knihy';

  @override
  String get epubReviewDiscardAll => 'Zahodit vše';

  @override
  String get epubReviewKeepWriting => 'Psát dál';

  @override
  String get epubCoverMenu => 'Nastavit obálku…';

  @override
  String get epubCoverTitle => 'Nastavit obálku';

  @override
  String get epubCoverCurrent => 'Současná obálka';

  @override
  String get epubCoverNew => 'Nová obálka';

  @override
  String get epubCoverChoose => 'Vybrat obrázek…';

  @override
  String get epubCoverFromLibrary => 'Z knihovny…';

  @override
  String get epubCoverPaste => 'Vložit obrázek';

  @override
  String get epubCoverLink => 'Adresa obrázku';

  @override
  String get epubCoverClipboardEmpty => 'Ve schránce není žádný obrázek.';

  @override
  String get epubCoverNotAPicture =>
      'Tohle není obrázek, který Niman umí přečíst.';

  @override
  String get epubCoverTooLarge => 'Tento obrázek je příliš velký.';

  @override
  String get epubRewriteUnsaved =>
      'Tato kniha se právě upravuje nebo má neuložené změny. Uložte je nebo '
      'zahoďte a zkuste to znovu.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Kniha se mezitím na disku změnila a nic nebylo zapsáno. Zkuste to '
      'znovu.';

  @override
  String get epubCoverSet => 'Obálka nastavena.';

  @override
  String get epubCoverSetTrash =>
      'Obálka nastavena. Kniha, jaká byla, je v koši.';

  @override
  String get epubDetailsMenu => 'Upravit podrobnosti…';

  @override
  String get epubDetailsTitle => 'Upravit podrobnosti';

  @override
  String get epubDetailsTitleMissing => 'Kniha potřebuje název.';

  @override
  String get epubDetailsAddAuthor => 'Přidat autora';

  @override
  String get epubDetailsSortedAs => 'Řadit jako';

  @override
  String get epubDetailsNumber => 'Číslo';

  @override
  String get epubDetailsNumberWrong => 'Napište číslo, například 3 nebo 2.5.';

  @override
  String get epubDetailsYear => 'Rok';

  @override
  String get epubDetailsYearWrong => 'Napište rok číslicemi, například 1923.';

  @override
  String get epubDetailsPublisher => 'Nakladatel';

  @override
  String get epubDetailsLanguageWrong =>
      'Napište kód jazyka, například cs, en nebo pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikátor: $id';

  @override
  String get epubDetailsSubjects => 'Témata';

  @override
  String get epubDetailsAddSubject => 'Přidat téma';

  @override
  String get epubDetailsDescriptionNote =>
      'Tento popis má formátování, které se ztratí, pokud ho změníte.';

  @override
  String get epubDetailsSavedTrash =>
      'Uloženo do knihy. Kniha, jaká byla, je v koši.';

  @override
  String get epubContentsDamaged =>
      'Obsah této knihy je v souboru s chybami a nelze ho upravit.';

  @override
  String get epubContentsEdit => 'Upravit obsah';

  @override
  String get epubContentsNone => 'Tato kniha nemá obsah.';

  @override
  String get epubContentsAddHere => 'Přidat položku zde';

  @override
  String get epubContentsFind => 'Najít nadpisy v textu';

  @override
  String get epubContentsNoHeadings =>
      'V textu nejsou nadpisy, které by v obsahu ještě nebyly.';

  @override
  String get epubContentsNote =>
      'Odebráním položky se kapitola neodebere: text, zvýraznění i odkazy '
      'zůstanou, kde jsou.';

  @override
  String get epubContentsNotShown =>
      'Při čtení se nezobrazuje: nemá název nebo nemá co otevřít.';

  @override
  String get epubContentsFromText => 'Z textu';

  @override
  String get epubContentsDiffers =>
      'Tato kniha má dva obsahy, pro novější a pro starší čtečky, a liší se. '
      'Po uložení budou stejné.';

  @override
  String get epubContentsOnlyStart =>
      'V této kapitole nelze nic označit, položka se proto otevře na jejím '
      'začátku.';

  @override
  String get epubContentsEmpty => 'Obsah musí mít aspoň jednu položku.';

  @override
  String epubContentsLevel(int level) => 'Úroveň $level';

  @override
  String get shelfDescriptionMore => 'Zobrazit více';

  @override
  String get shelfDescriptionLess => 'Zobrazit méně';

  @override
  String get epubReviewUnplacedNote => 'Neumístěno: zůstává ve vašem konceptu';

  @override
  String get epubReviewEmpty => 'Není co ukládat.';

  @override
  String get epubReviewBroken => 'Změny se nepodařilo zkontrolovat.';

  @override
  String get epubReviewBrokenChanged =>
      'Kniha se na disku změnila. Vraťte se do editoru: kniha se přečte znovu.';

  @override
  String get epubSaving => 'Ukládání…';

  @override
  String get epubSaved => 'Uloženo do knihy.';

  @override
  String get epubSaveChanged =>
      'Kniha se na disku změnila, zatímco jste psali. Vaše změny byly použity '
      'na její nový text: projděte je a uložte znovu.';

  @override
  String get epubSaveUnverified =>
      'Nová kniha neodpovídala staré, proto se nic nezměnilo.';

  @override
  String get epubSaveRefused =>
      'Tuto knihu už nelze upravovat, proto se nic nezměnilo.';

  @override
  String get epubSaveUnwritable =>
      'Knihu se nepodařilo zapsat: není místo nebo oprávnění. Nic se '
      'nezměnilo.';

  @override
  String get epubSaveStale =>
      'Text se změnil, zatímco se změny kontrolovaly. Projděte je a uložte '
      'znovu.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Kniha je uložena, ale $count poznámku se nepodařilo aktualizovat.'
      : count >= 2 && count <= 4
      ? 'Kniha je uložena, ale $count poznámky se nepodařilo aktualizovat.'
      : 'Kniha je uložena, ale $count poznámek se nepodařilo aktualizovat.';

  @override
  String get epubSaveTryAgain => 'Zkusit znovu';

  @override
  String get epubSaveUnexpected =>
      'Knihu se nepodařilo uložit. Nic se nezměnilo; podrobnosti jsou v '
      'protokolu.';

  @override
  String get epubShowControlsHint => 'Zobrazit ovládací prvky';
  @override
  String get epubStatusClockTitle => 'Čas na celé obrazovce';
  @override
  String get epubStatusBatteryTitle => 'Baterie na celé obrazovce';
  @override
  String get epubStatusSubtitle => 'Při čtení knihy na celé obrazovce';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Číst nahlas';
  @override
  String get readAloudFromHere => 'Číst nahlas odsud';
  @override
  String get readAloudStop => 'Zastavit čtení';
  @override
  String get readAloudPrevious => 'Předchozí odstavec';
  @override
  String get readAloudNext => 'Další odstavec';
  @override
  String get readAloudPause => 'Pozastavit';
  @override
  String get readAloudResume => 'Pokračovat';
  @override
  String readAloudSpeed(String speed) => 'Rychlost $speed';
  @override
  String get readAloudSpeedTitle => 'Rychlost';
  @override
  String get readAloudVoice => 'Hlas';
  @override
  String get readAloudVoiceTitle => 'Hlas a rychlost';
  @override
  String readAloudVoiceNumber(int n) => 'Hlas $n';
  @override
  String get readAloudDefault => 'Výchozí hlas';
  @override
  String get readAloudLanguage => 'Jazyk';
  @override
  String get readAloudFromBook => 'z knihy';
  @override
  String get readAloudOnDevice => 'v zařízení';
  @override
  String get readAloudNeedsNetwork => 'vyžaduje síť';
  @override
  String readAloudListen(String voice) => 'Poslechnout: $voice';
  @override
  String get readAloudSettings => 'Nastavení převodu textu na řeč';
  @override
  String get readAloudBackToVoice => 'Zpět k hlasu';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · odstavec $paragraph z $paragraphs';
  @override
  String get readAloudPaused => 'Pozastaveno';
  @override
  String get readAloudDeviceVoice => 'hlas zařízení';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Žádný hlas pro jazyk $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Tato kniha je v jazyce $language, ale zařízení pro něj nemá hlas. '
      'Můžete ho nainstalovat v systémovém nastavení převodu textu na řeč, '
      'nebo knihu nechat číst výchozím hlasem.';
  @override
  String get readAloudUseDefault => 'Použít výchozí hlas';
  @override
  String get readAloudInstallVoice => 'Nainstalovat hlas';
  @override
  String get readAloudSample => 'Takto čte tento hlas.';
  @override
  String get readAloudChannel => 'Čtení nahlas';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formát odkazu';
  @override
  String get linkTypeSubtitle => 'Co tlačítko odkazu vloží do editoru';
  @override
  String get linkTypeWikilink => 'Wiki odkaz';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Aktualizovat odkazy po přejmenování nebo přesunutí';
  @override
  String get linkUpdateSubtitle =>
      'Co se stane s odkazy na poznámku nebo složku, která je přejmenována či '
      'přesunuta';
  @override
  String get linkUpdateAutomatic => 'Automaticky';
  @override
  String get linkUpdateAsk => 'Pokaždé se zeptat';
  @override
  String get linkUpdateNever => 'Nikdy';
  @override
  String get linkUpdateAskTitle => 'Aktualizovat odkazy?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Poznámky odkazující na přesunuté: $notes. Aktualizovat jejich odkazy?';
  @override
  String get linkUpdateConfirm => 'Aktualizovat';
  @override
  String get linkUpdateKeep => 'Nechat beze změny';
  @override
  String get newItemLocationTitle => 'Nové poznámky a složky patří do';
  @override
  String get newItemLocationRoot => 'Kořen knihovny';
  @override
  String get newItemLocationOpenNote => 'Složka otevřené poznámky';
  @override
  String get indentWidthTitle => 'Šířka odsazení';
  @override
  String get indentWidthSubtitle =>
      'Počet mezer přidáných na každou úroveň odsazení v editoru';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Jazyk';
  @override
  String get languageSubtitle => 'Jazyk samotného textu aplikace';
  @override
  String get languageSystem => 'Systém';
  @override
  String get weekStartTitle => 'První den v týdnu';
  @override
  String get weekStartSubtitle =>
      'Kterým dnem kalendáře začínají týden. Ve výchozím stavu podle systému; '
      'zde zvolený den platí na všech zařízeních knihovny.';
  @override
  String get weekStartSystem => 'Systém';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Přidat položku';
  @override
  String get listAddTooltip => 'Přidat položku';
  @override
  String get listEmpty => 'Zatím žádné položky';
  @override
  String get listDragHandleLabel => 'Změnit pořadí položky';
  @override
  String get shoppingListName => 'Nákupní seznam';
  @override
  String get checklistName => 'Kontrolní seznam';
  @override
  String get shoppingQuantityLabel => 'Množství';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Zatím žádné nahrávky';
  @override
  String get audioRecord => 'Nahrát';
  @override
  String get audioStop => 'Zastavit';
  @override
  String get audioPlay => 'Přehrát';
  @override
  String get audioDelete => 'Smazat nahrávku';
  @override
  String get audioImport => 'Importovat zvukový soubor';
  @override
  String get audioRecording => 'Nahrávání…';
  @override
  String get audioPermissionDenied =>
      'Oprávnění k mikrofonu bylo zamítnuto — nahrávání ho vyžaduje.';
  @override
  String get newAudioNoteTitle => 'Nová hlasová poznámka';
  @override
  String get newAudioNoteDefault => 'Moje nahrávka';
  @override
  String get showAudioTooltip => 'Zobrazit nahrávky';
  @override
  String get audioMessageHint => 'Napište poznámku…';
  @override
  String get audioSend => 'Odeslat';
  @override
  String get audioRename => 'Přejmenovat nahrávku';
  @override
  String get audioDescriptionHint => 'Popište tuto nahrávku…';
  @override
  String get audioEditDescription => 'Upravit popis';
  @override
  String get audioCopyDescription => 'Kopírovat popis';
  @override
  String get audioDescriptionCopied => 'Popis zkopírován';
  @override
  String get audioDeleteNote => 'Smazat poznámku';
  @override
  String get audioEditNote => 'Upravit poznámku';
  @override
  String get audioPause => 'Pozastavit';
  @override
  String get audioSpeed => 'Rychlost přehrávání';
  @override
  String get audioEditTitle => 'Upravit název';
  @override
  String get audioTitleHint => 'Název této nahrávky…';
  @override
  String audioUntitled(int n) => 'Nahrávka $n';
  @override
  String get audioMoreActions => 'Další akce';
  @override
  String get audioDiscardRecording => 'Zahodit nahrávku';
  @override
  String get audioPauseRecording => 'Pozastavit nahrávání';
  @override
  String get audioResumeRecording => 'Pokračovat v nahrávání';
  @override
  String get audioRecordingPaused => 'Pozastaveno';
  @override
  String get audioSavingRecording => 'Ukládání…';

  @override
  String get audioSlideUpToLock => 'Posunutím nahoru uzamknete';
  @override
  String get audioPlayFailed => 'Zvuk nešlo přehrát';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Rychlá poznámka';
  @override
  String get trayOpen => 'Otevřít Niman';
  @override
  String get trayQuit => 'Ukončit';
  @override
  String get closeToTrayTitle => 'Zavřít do oznamovací oblasti';
  @override
  String get closeToTraySubtitle =>
      '× okna skryje Niman a nechá jej běžet, takže připomínky stále chodí. '
      'Ukončení z nabídky ikony.';
  @override
  String get shortcutNewTodo => 'Nový úkol';
  @override
  String get shortcutNewNote => 'Nová poznámka';
  @override
  String get shortcutNewList => 'Nový seznam';
  @override
  String get shortcutNewAudio => 'Nová hlasová poznámka';
  @override
  String get shortcutToggleSidebar => 'Zobrazit nebo skrýt filtr';
  @override
  String get shortcutCloseTab => 'Zavřít aktuální poznámku';
  @override
  String get shortcutReopenTab => 'Znovu otevřít zavřenou kartu';
  @override
  String get shortcutNextTab => 'Další otevřená poznámka';
  @override
  String get shortcutPreviousTab => 'Předchozí otevřená poznámka';
  @override
  String get shortcutNoteBack => 'Zpět';
  @override
  String get shortcutNoteForward => 'Vpřed';
  @override
  String get shortcutEditorSection => 'V editoru';
  @override
  String get shortcutFormatSection => 'Formátování';
  @override
  String get shortcutCursorSection => 'Kurzor a výběr';
  @override
  String get cursorWordLeft => 'Slovo doleva';
  @override
  String get cursorWordRight => 'Slovo doprava';
  @override
  String get cursorRowStart => 'Začátek zobrazeného řádku';
  @override
  String get cursorRowEnd => 'Konec zobrazeného řádku';
  @override
  String get cursorLineStart => 'Začátek řádku';
  @override
  String get cursorLineEnd => 'Konec řádku';
  @override
  String get cursorNoteStart => 'Začátek poznámky';
  @override
  String get cursorNoteEnd => 'Konec poznámky';
  @override
  String get cursorParagraphUp => 'Předchozí odstavec';
  @override
  String get cursorParagraphDown => 'Další odstavec';
  @override
  String get cursorPageUp => 'Stránka nahoru';
  @override
  String get cursorPageDown => 'Stránka dolů';
  @override
  String get cursorDeleteWordBefore => 'Smazat slovo před';
  @override
  String get cursorDeleteWordAfter => 'Smazat slovo za';
  @override
  String get cursorDeleteToLineStart => 'Smazat do začátku řádku';
  @override
  String get cursorDeleteToLineEnd => 'Smazat do konce řádku';
  @override
  String cursorSelect(String what) => 'Vybrat: $what';
  @override
  String get shortcutFind => 'Hledat';
  @override
  String get shortcutReplace => 'Najít a nahradit';
  @override
  String get shortcutSavingNote =>
      'Změny se ukládají automaticky, takže neexistuje zkratka pro '
      'uložení.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Načítání…';
  @override
  String get noteStatusSaving => 'Ukládání…';
  @override
  String get noteStatusUnsaved => 'Neuloženo';
  @override
  String get noteStatusSaved => 'Uloženo';
  @override
  String get noteStatusError => 'Chyba';
  @override
  String get noteStatusSaveFailed => 'Neuloženo · zkusit znovu';
  @override
  String get noteSaveFailedSnack =>
      'Poznámku se nepodařilo uložit. Niman to zkusí znovu.';
  @override
  String get noteStatusGone => 'Není na disku · uložit znovu';
  @override
  String get noteGoneSnack =>
      'Tato poznámka už na disku není. Její text zůstává zde – '
      'klepnutím na stav ji uložíte znovu.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Poznámku „$name“ se nepodařilo uložit. Její text zůstává v '
      'paměti.';
  @override
  String get noteChangedOnDisk =>
      'Jiný program tuto poznámku změnil. Ta verze je uložena v historii.';
  @override
  String get noteNotText =>
      'Tento soubor není textová poznámka, proto ho Niman nemůže zobrazit zde.';
  @override
  String get noteReadAsWindows1252 =>
      'Tento soubor není v UTF-8, proto byl přečten jako Windows-1252. Při '
      'uložení bude zapsán v UTF-8.';
  @override
  String get noteLoadFailed => 'Tuto poznámku se nepodařilo otevřít.';
  @override
  String get noteLoadMissing => 'Soubor této poznámky už na disku není.';
  @override
  String get noteLoadDenied => 'Niman nemá oprávnění tuto poznámku číst.';
  @override
  String get noteLoadLocked =>
      'Tuto poznámku právě používá jiný program. Zkuste to za chvíli znovu.';
  @override
  String wordCount(int count) => switch (count) {
    1 => '1 slovo',
    >= 2 && <= 4 => '$count slova',
    _ => '$count slov',
  };
  @override
  String wordGoalTooltip(int count, int goal) => 'Cíl slov: $count / $goal';
  @override
  String get outlineTooltip => 'Struktura';
  @override
  String get outlineNoHeadings => 'Žádné nadpisy';
  @override
  String get outlineNoTitle => '(bez názvu)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Tučné';
  @override
  String get toolbarItalic => 'Kurzíva';
  @override
  String get toolbarStrikethrough => 'Překreslené';

  @override
  String get toolbarHighlight => 'Zvýraznění';
  @override
  String get toolbarSuperscript => 'Horní index';
  @override
  String get toolbarUnderline => 'Podtržené';
  @override
  String get toolbarLink => 'Odkaz';
  @override
  String get toolbarCode => 'Kódový blok';
  @override
  String get toolbarImage => 'Vložit obrázek';
  @override
  String get toolbarTable => 'Tabulka';

  @override
  String get toolbarColumns => 'Sloupce';

  @override
  String get columnsLeft => 'Levý sloupec';

  @override
  String get columnsRight => 'Pravý sloupec';
  @override
  String get tableRow => 'Řádek';
  @override
  String get tableColumn => 'Sloupec';
  @override
  String get tableAddRowAbove => 'Vložit řádek nad';
  @override
  String get tableAddRowBelow => 'Vložit řádek pod';
  @override
  String get tableMoveRowUp => 'Posunout řádek nahoru';
  @override
  String get tableMoveRowDown => 'Posunout řádek dolů';
  @override
  String get tableDuplicateRow => 'Duplikovat řádek';
  @override
  String get tableDeleteRow => 'Smazat řádek';
  @override
  String get tableAddColumnLeft => 'Vložit sloupec vlevo';
  @override
  String get tableAddColumnRight => 'Vložit sloupec vpravo';
  @override
  String get tableMoveColumnLeft => 'Posunout sloupec doleva';
  @override
  String get tableMoveColumnRight => 'Posunout sloupec doprava';
  @override
  String get tableAlignLeft => 'Zarovnat vlevo';
  @override
  String get tableAlignCenter => 'Na střed';
  @override
  String get tableAlignRight => 'Zarovnat vpravo';
  @override
  String get tableDuplicateColumn => 'Duplikovat sloupec';
  @override
  String get tableDeleteColumn => 'Smazat sloupec';
  @override
  String get tableSortAscending => 'Seřadit podle sloupce (A → Z)';
  @override
  String get tableSortDescending => 'Seřadit podle sloupce (Z → A)';
  @override
  String get tableAddRow => 'Přidat řádek';
  @override
  String get tableAddColumn => 'Přidat sloupec';
  @override
  String get cheatsheetTitle => 'Tahák k Markdownu';
  @override
  String get cheatsheetCopy => 'Kopírovat';
  @override
  String get cheatsheetCopied => 'Zkopírováno';
  @override
  String get copyCode => 'Kopírovat kód';
  @override
  String get codeCopied => 'Kód zkopírován';
  @override
  String get cheatsheetInsert => 'Vložit do poznámky';
  @override
  String get cheatHeadings => 'Nadpisy';
  @override
  String get cheatEmphasis => 'Tučné, kurzíva, přeškrtnuté';
  @override
  String get cheatHtmlFormats => 'Podtržené, horní index, dolní index';
  @override
  String get cheatLists => 'Seznamy';
  @override
  String get cheatChecklists => 'Kontrolní seznamy';
  @override
  String get cheatQuotes => 'Citace';

  @override
  String get cheatCallouts => 'Zvýrazněné bloky';
  @override
  String get cheatLinks => 'Odkazy';
  @override
  String get cheatWikilinks => 'Odkazy na poznámky';
  @override
  String get cheatEmbeds => 'Obrázky a vložení';
  @override
  String get cheatTags => 'Štítky';
  @override
  String get cheatInlineCode => 'Kód ve větě';
  @override
  String get cheatCodeBlocks => 'Bloky kódu';
  @override
  String get cheatMath => 'Matematika';
  @override
  String get cheatTables => 'Tabulky';

  @override
  String get cheatColumns => 'Sloupce';
  @override
  String get cheatFootnotes => 'Poznámky pod čarou';
  @override
  String get cheatRule => 'Vodorovná čára';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadata EPUB';
  @override
  String get cheatTemplates => 'Zástupné symboly šablon';
  @override
  String get menuAddLink => 'Přidat odkaz';
  @override
  String get menuAddExternalLink => 'Přidat externí odkaz';
  @override
  String get menuOpenLink => 'Otevřít odkaz';
  @override
  String get menuCopyLink => 'Kopírovat odkaz';
  @override
  String get menuFormat => 'Formát';
  @override
  String get menuParagraph => 'Odstavec';
  @override
  String get menuInsert => 'Vložit';
  @override
  String get menuBody => 'Běžný text';
  @override
  String get formatSubscript => 'Dolní index';
  @override
  String get formatInlineCode => 'Kód';
  @override
  String get insertFootnote => 'Poznámka pod čarou';
  @override
  String get insertCallout => 'Zvýrazněný blok';
  @override
  String get insertRule => 'Vodorovná čára';
  @override
  String get insertCodeBlock => 'Blok kódu';
  @override
  String get insertMathBlock => 'Matematický blok';
  @override
  String get menuHeadingWord => 'Nadpis';
  @override
  String get toolbarHeading => 'Nadpis';
  @override
  String get toolbarList => 'Seznam';
  @override
  String get toolbarOrderedList => 'Očíslovaný seznam';
  @override
  String get toolbarChecklist => 'Kontrolní seznam';
  @override
  String get toolbarQuote => 'Citace';
  @override
  String get toolbarIndent => 'Odsadit';
  @override
  String get toolbarOutdent => 'Zmenšit odsazení';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Nástroje';
  @override
  String get formatPanelOpen => 'Panel formátování';
  @override
  String get toolbarInlineMath => 'Vzorec v řádku';
  @override
  String get toolbarEmbedNote => 'Vložit poznámku';
  @override
  String get formatPanelBack => 'Zpět na klávesnici';
  @override
  String get formatPanelBody => 'Text';
  @override
  String get formatPanelImage => 'Obrázek';
  @override
  String get formatPanelNoImage => 'Mimo knihovnu není kam obrázek zkopírovat';
  @override
  String get editorToolsTitle => 'Nástroje editoru';
  @override
  String get toolCountListTitle => 'Spočítat seznam';
  @override
  String get toolCountListSubtitle =>
      'Sečte, co řádky vyjmenovávají, jako zaškrtávací seznam';
  @override
  String get toolCountListNeedsList => 'Tato poznámka nemá seznam ke spočítání';
  @override
  String get tallySourceLabel => 'Seznam';
  @override
  String get tallyCutLabel => 'Číst každý řádek jako';
  @override
  String get tallyCutDash => 'Jméno - hodnoty';
  @override
  String get tallyCutColon => 'Jméno: hodnoty';
  @override
  String get tallyCutCommas => 'Hodnoty oddělené čárkou';
  @override
  String get tallyCutWhole => 'Celý řádek jako jedna hodnota';
  @override
  String get tallySortLabel => 'Pořadí';
  @override
  String get tallySortCount => 'Nejčastější první';
  @override
  String get tallySortAlphabetical => 'Abecedně';
  @override
  String get tallySortFirstSeen => 'Jak jsou uvedeny';
  @override
  String get tallyInsert => 'Vložit';
  @override
  String get tallyUpdate => 'Aktualizovat';
  @override
  String get tallyNothingToCount => 'Tady není co počítat';
  @override
  String get headingDialogTitle => 'Úroveň nadpisu';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Panel nástrojů editoru';
  @override
  String get toolbarSettingsHint =>
      'Přetáhněte pro změnu pořadí; očko zobrazí nebo skrývá tlačítko.';
  @override
  String get toolbarShowButton => 'Zobrazit';
  @override
  String get toolbarHideButton => 'Skrýt';
  @override
  String get toolbarResetOrder => 'Obnovit výchozí';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Zobrazit náhled';
  @override
  String get showEditorTooltip => 'Zobrazit editor';
  @override
  String get noteModeEdit => 'Úpravy';
  @override
  String get noteModeRead => 'Čtení';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Hledat v poznámkách';
  @override
  String get searchModeWords => 'Slova';
  @override
  String get searchModeContains => 'Obsahuje';
  @override
  String get searchEmptyHint =>
      'Pište pro hledání v knihovně. Přidejte filtry, např. #štítek, in:složka '
      'nebo status:draft; tlačítko ? ukáže syntaxi';
  @override
  String get searchTooShortHint => 'Napište alespoň 2 znaky';
  @override
  String get searchBooksTitle => 'Hledat v PDF a knihách';
  @override
  String get searchBooksSubtitle =>
      'Na pozadí čte text PDF a EPUB souborů knihovny, aby ho '
      'vyhledávání mohlo najít. Trvá to minuty až hodiny a slova se '
      'ukládají do souboru jen na tomto zařízení.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Přečtené knihy: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nelze přečíst: $count';
  @override
  String get searchBooksNone => 'V knihovně nejsou žádné soubory PDF ani EPUB';
  @override
  String get searchNoMatches => 'Žádná shoda';
  @override
  String get searchLoadMore => 'Zobrazit další';
  @override
  String get searchFiltersTooltip => 'Filtry';
  @override
  String get searchFilterTag => 'Štítek';
  @override
  String get searchFilterFolder => 'Složka';
  @override
  String get searchFilterModifiedSince => 'Změněno od';
  @override
  String get searchFilterModifiedBefore => 'Změněno před';
  @override
  String get searchFilterCreatedSince => 'Vytvořeno od';
  @override
  String get searchFilterCreatedBefore => 'Vytvořeno před';
  @override
  String get searchFilterHasLinks => 'Má odkazy';
  @override
  String get searchFilterHasTasks => 'Má otevřené úkoly';
  @override
  String get searchFilterType => 'Druh poznámky';
  @override
  String get searchFilterLinksTo => 'Odkazuje na';
  @override
  String get searchOrderRelevance => 'Relevance';
  @override
  String get searchHelpTitle => 'Syntaxe hledání';
  @override
  String get searchHelpWords => 'Obě slova; poslední i jako začátek slova';
  @override
  String get searchHelpPhrase => 'Přesná fráze';
  @override
  String get searchHelpNot => 'Bez slova';
  @override
  String get searchHelpOr => 'Jedno nebo druhé (OR velkými písmeny)';
  @override
  String get searchHelpTag => 'Má štítek';
  @override
  String get searchHelpField => 'Pole frontmatter (platí i status = draft)';
  @override
  String get searchHelpFolder => 'Uvnitř složky';
  @override
  String get searchHelpDates =>
      'Změněno nebo vytvořeno: rok, měsíc nebo den, s > < >= <=';
  @override
  String get searchHelpCompare =>
      'poznámky podle čísla nebo data ve vlastnosti, také 18..30';
  @override
  String get searchHelpSort => 'v pořadí vlastnosti; s minusem největší první';
  @override
  String get searchHelpLinks => 'Má odkaz na jinou poznámku';
  @override
  String get searchHelpType => 'Poznámky tohoto druhu';
  @override
  String get searchHelpLinksTo => 'Poznámky odkazující na poznámku';
  @override
  String get searchHelpNotes =>
      'OR spojuje dvě slova nebo dva filtry; mezi slovem a filtrem je to jen '
      'slovo OR.';
  @override
  String get searchInFolderAction => 'Hledat v této složce';
  @override
  String get searchRecentTitle => 'Nedávná hledání';
  @override
  String get searchSavedTitle => 'Uložená hledání';
  @override
  String get searchRemoveRecent => 'Odebrat z nedávných hledání';
  @override
  String get searchSaveQuery => 'Uložit toto hledání';
  @override
  String get searchUnsaveQuery => 'Odebrat z uložených hledání';
  @override
  String get searchSavedMoveToTop => 'Přesunout nahoru';
  @override
  String get searchStop => 'Zastavit';
  @override
  String searchScanning(int scanned, int total) =>
      'Hledání… $scanned z $total poznámek';
  @override
  String searchShowingFirst(int shown, int total) => 'Prvních $shown z $total';
  @override
  String searchTasksAndEvents(int count) => 'Úkoly a události · $count';
  @override
  String searchInBooks(int count) => 'V knihách · $count';
  @override
  String searchBookPage(String page) => 'Strana $page';
  @override
  String searchNotes(int count) => 'Poznámky · $count';
  @override
  String searchMatches(int count) => 'Shody: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Shody: $count+';
  @override
  String get searchMatchesFurther => 'Shody dále';
  @override
  String get searchLookingInIndex => 'Hledání ve slovech indexu…';
  @override
  String get searchInsideWords =>
      'Nenalezena žádná celá slova — zobrazeny shody uvnitř slov';
  @override
  String get searchNoWholeWords => 'Nenalezena žádná celá slova';
  @override
  String get searchInsideWordsScan =>
      'Hledat uvnitř slov (čte všechny poznámky)';
  @override
  String searchDidYouMean(String text) => 'Mysleli jste $text?';
  @override
  String searchGoal(String scope) => 'Cíl: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Nahradit…';
  @override
  String get replaceInNoteAction => 'Nahradit v této poznámce…';
  @override
  String get replaceInThisNote => 'Nahradit v této poznámce';
  @override
  String get replaceWithLabel => 'Nahradit na';
  @override
  String get replaceCaseSensitive => 'Rozlišovat velká a malá písmena';
  @override
  String get replaceWholeWordsHint =>
      'nahrazují se pouze přesné shody celých slov';
  @override
  String get replaceConfirm => 'Nahradit';
  @override
  String get replaceCancel => 'Zavřít';
  @override
  String get replaceUnavailable => 'Nahrazování není nyní k dispozici';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'nahrazuje se každý výskyt textu, i uvnitř slov';
  @override
  String get replaceRegexHint =>
      r'výraz se čte řádek po řádku; $1 vloží skupinu';
  @override
  String replaceRegexInvalid(String message) => 'Neplatný výraz: $message';

  @override
  String get replaceRegexEmpty =>
      'Výraz se může shodovat s prázdným textem a nahrazoval by všude: '
      'upravte jej, aby odpovídal nějakému textu';
  @override
  String replaceScopeCapped(int count) =>
      'v prvních $count nalezených poznámkách: náhled tam končí, nahrazení '
      'zasáhne každou poznámku';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Hledat v poznámce';
  @override
  String get editorFindHint => 'Hledat';
  @override
  String get editorReplaceHint => 'Nahradit';
  @override
  String get editorFindCaseTooltip => 'Rozlišovat velká a malá písmena';
  @override
  String get editorFindWholeWordTooltip => 'Celá slova';
  @override
  String get editorFindRegexTooltip => 'Regulární výraz';
  @override
  String get editorFindInSelectionTooltip => 'Ve výběru';
  @override
  String get editorFindPreserveCaseTooltip => 'Zachovat velikost písmen';
  @override
  String get editorFindInvalidPattern => 'Neplatný vzor';
  @override
  String get editorFindPreviousTooltip => 'Předchozí shoda';
  @override
  String get editorFindNextTooltip => 'Následující shoda';
  @override
  String get editorFindCloseTooltip => 'Zavřít hledání';
  @override
  String get readerFindListTooltip => 'Všechny shody';
  @override
  String get readerContentsFilter => 'Filtrovat názvy';
  @override
  String get editorFindReplaceModeTooltip => 'Režim nahrazování';
  @override
  String get editorReplaceOneTooltip => 'Nahradit tuto shodu';
  @override
  String get editorReplaceAllTooltip => 'Nahradit všechny shody';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Štítky';
  @override
  String get tagsTitle => 'Štítky';
  @override
  String get tagsEmpty =>
      'Zatím žádné štítky — přidejte #štítek nebo štítky do frontmatteru';
  @override
  String get tagsBackTooltip => 'Zpět na hledání';
  @override
  String get tagsNotesEmpty => 'Žádné poznámky s tímto štítkem';
  @override
  String tagsNotesCapped(int limit) =>
      'Zobrazují se pouze první $limit — vyhledejte štítek pro omezení';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Přejmenovat štítek';
  @override
  String get tagRenameField => 'Nový název';
  @override
  String tagRenameCount(int notes) => 'Bude přepsáno poznámek: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag už existuje: oba štítky budou sloučeny';
  @override
  String get tagRenameMergeAction => 'Sloučit';
  @override
  String get tagRenameInvalid =>
      'Štítek tvoří písmena, číslice, _ a -, mezi částmi /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Přejmenováno na #$tag v poznámkách: $notes';
  @override
  String tagRenameFailed(int failed) => ' (nepodařilo se zapsat: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Nadpis "$from" je nyní "$to": aktualizovat odkazy v poznámkách: $notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Přejmenované nadpisy ($headings): aktualizovat odkazy v poznámkách: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Aktualizovat odkazy';
  @override
  String headingLinksDone(int notes) =>
      'Odkazy aktualizovány v poznámkách: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Zmínky bez odkazu';
  @override
  String get unlinkedMentionsEmpty =>
      'Žádná jiná poznámka tuto nezmiňuje bez odkazu';
  @override
  String get unlinkedMentionsLink => 'Odkázat';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Odkaz nebyl nalezen';
  @override
  String get headingNotFoundTitle => 'Nadpis nebyl nalezen';
  @override
  String get blockNotFoundTitle => 'Blok nebyl nalezen';
  @override
  String get ambiguousLinkTitle => 'Více poznámek odpovídá';
  @override
  String get linksToNoteTitle => 'Odkazy na tuto poznámku';
  @override
  String get linksToNoteEmpty => 'Zatím sem žádná poznámka neodkazuje';
  @override
  String get linksToNoteEmbed => 'vložená';
  @override
  String get linksToNoteFurther => 'Zmíněno dále';
  @override
  String linksUpdating(int done, int total) =>
      'Aktualizace odkazů: $done z $total';
  @override
  String get openLinkFailed => 'Odkaz se nepodařilo otevřít';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Poznámka neexistuje';
  @override
  String missingNoteDialogBody(String path) => 'Vytvořit „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Hotové';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Všechna data';
  @override
  String get todoFilter => 'Filtrovat';
  @override
  String get todoNoTokens => 'Žádné tokeny v tomto seznamu';
  @override
  String get todoEmptyOpen => 'Zatím žádné otevřené úkoly';
  @override
  String get todoEmptyFiltered => 'Žádný úkol neodpovídá';
  @override
  String get todoTitle => 'K udělání';
  @override
  String get todoAddTooltip => 'Přidat úkol';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Formát todo.txt';
  @override
  String get todoHelpTooltip => 'Informace o formátu';
  @override
  String get todoHelpIntro =>
      'Vaše úkoly jsou obyčejný textový soubor, jeden úkol na řádek. '
      'Niman píše syntaxi za vás, ale nic neskrývá: soubor můžete '
      'upravit v libovolném editoru a Niman ho znovu načte.';
  @override
  String get todoHelpFilesTitle => 'Dva soubory';
  @override
  String get todoHelpFilesBody =>
      'Otevřené úkoly žijí v todo.txt v kořeni knihovny. Dokončíte-li '
      'jeden, řádek se přesune do done.txt, takže todo.txt zůstává '
      'krátké. Dokončený řádek, který se znovu dostane do todo.txt, '
      'Niman při dalším načtení souborů archivuje.';
  @override
  String get todoHelpLineTitle => 'Anatomie řádku';
  @override
  String get todoHelpLineBody =>
      'Vše před popisem je volitelné a musí být v tomto pořadí:';
  @override
  String get todoHelpDoneBody =>
      'Označí úkol jako hotový. Niman ho přidá, když zaškrtnete políčko.';
  @override
  String get todoHelpPriority => '(A) až (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Priorita. A je nejvyšší. Zobrazuje se jako odznak v seznamu.';
  @override
  String get todoHelpDatesBody =>
      'Datum dokončení, pak datum vytvoření. Při jediném datu je to datum '
      'vytvoření, pokud řádek nezačíná na x.';
  @override
  String get todoHelpTokensTitle => 'Projekty, kontexty a štítky';
  @override
  String get todoHelpTokensBody =>
      'V celém popisu se slovo s některým z těchto předpon stává '
      'filtrovatelným štítkem. Nic není předem definováno: token '
      'existuje, když ho napíšete.';
  @override
  String get todoHelpProjectBody =>
      'Čemu úkol patří, např. +kuchyně nebo +práce.';
  @override
  String get todoHelpContextBody =>
      'Kde nebo jak ho děláte, např. @domov nebo @schůzky.';
  @override
  String get todoHelpHashtagBody =>
      'Libovolný štítek pro vše, co nepokryjí ostatní dva.';
  @override
  String get todoHelpTagsTitle => 'Data a připomínky';
  @override
  String get todoHelpTagsBody =>
      'To jsou štítky klíč:hodnota. Niman je píše z dialogu úkolů a čte '
      'je, kde se v řádku objeví.';
  @override
  String get todoHelpDueBody => 'Termín. Řídí barvu odznaku a filtry dat.';
  @override
  String get todoHelpRemBody =>
      'Kdy má být odesláno oznámení, ve vašem lokálním čase. Spustí se, '
      'když je obrazovka vypnutá a aplikace zavřená.';
  @override
  String get todoHelpRemDesktop =>
      'Na počítači musí Niman běžet, když přijde čas: připomínka se '
      'zobrazí, když je aplikace otevřená, a nic se nespustí, když je '
      'zavřená.';
  @override
  String get todoHelpOtherBody =>
      'Uloženo přesně tak, jak je napsáno, aby štítky z jiných aplikací '
      'todo.txt přežily cestu. Niman s nimi nepracuje, rec: included: '
      'opakující se úkol se zatím neopakuje.';
  @override
  String get todoHelpEditTitle => 'Úprava mimo Niman';
  @override
  String get todoHelpEditBody =>
      'Úkol, na který nesáhnete, se zapíše znovu byte po bytu, včetně '
      'zvláštních mezer. Upravíte-li řádek, Niman přepíše pouze tento '
      'řádek ve svém kanonickém formátu a zbytek souboru ponechá '
      'nedotčen.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Přidat úkol';
  @override
  String get todoEditTitle => 'Upravit úkol';
  @override
  String get todoDescriptionHint => 'Popis';
  @override
  String get todoCancel => 'Zrušit';
  @override
  String get todoSave => 'Uložit';
  @override
  String get todoEditAction => 'Upravit';
  @override
  String get todoDeleteAction => 'Smazat';
  @override
  String get todoSetDue => 'Nastavit termín';
  @override
  String get todoDueTomorrow => 'Zítra';
  @override
  String get todoDueNextWeek => 'Za týden';
  @override
  String get todoPickDate => 'Vybrat datum…';
  @override
  String get todoQuickAddHint => 'Přidat úkol — +projekt @kontext due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Po termínu';
  @override
  String get todoDueToday => 'Dnes';
  @override
  String get todoDueNext7 => 'Příštích 7 dní';
  @override
  String get todoDueNoDate => 'Bez data';
  @override
  String get todoSectionLater => 'Později';
  @override
  String todoSectionPriority(String letter) => 'Priorita $letter';
  @override
  String get todoSectionNoPriority => 'Bez priority';
  @override
  String get todoClearFilters => 'Zrušit';
  @override
  String todoFilteredCount(int shown, int total) => '$shown z $total';
  @override
  String todoFilterActive(int count) => 'Filtrovat · $count';
  @override
  String todoDoneOn(String date) => 'Hotovo $date';
  @override
  String get todoRowDue => 'Termín';
  @override
  String get todoRowDueToday => 'Termín dnes';
  @override
  String get todoSortTooltip => 'Seřadit';
  @override
  String get todoSortDue => 'Datum termínu';
  @override
  String get todoSortPriority => 'Priorita';
  @override
  String get todoSortCreation => 'Datum vytvoření';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Žádná';
  @override
  String get todoMorePriorities => 'Více…';
  @override
  String get todoPriorityTitle => 'Priorita';
  @override
  String get todoNoDueDate => 'Bez data termínu';
  @override
  String get todoNoReminder => 'Bez připomínky';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontext';
  @override
  String get todoAddHashtag => '# Štítek';
  @override
  String get todoColumnProjects => 'Projekty';
  @override
  String get todoColumnContexts => 'Kontexty';
  @override
  String get todoColumnTags => 'Štítky';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Připomínky úkolů';
  @override
  String get todoReminderChannelDescription =>
      'Naplánovaná oznámení pro úkoly s časem připomínky.';
  @override
  String get todoReminderBody => 'Připomínka úkolu';
  @override
  String get todoReminderFallbackTitle => 'Připomínka úkolu';
  @override
  String get todoReminderBlocked =>
      'Oznámení jsou vypnutá, takže se připomínky nezobrazí.';
  @override
  String get todoReminderBattery =>
      'Optimalizace baterie je u Nimanu zapnutá. Systém může vypnout '
      'aplikaci a ztratit čekající připomínky.';
  @override
  String get todoReminderInexact =>
      'Toto zařízení nepodporuje přesné alarmy, takže připomínka může '
      'přijít o několik minut později, když je obrazovka vypnutá.';
  @override
  String get reminderShowTokensTitle => 'Štítky v oznámeních o připomínkách';
  @override
  String get reminderShowTokensSubtitle =>
      'Ponechá v oznámení +projekt, @kontext a #štítek. Když je vypnuto, jen '
      'text úkolu.';
  @override
  String get todoReminderFixAction => 'Otevřít nastavení';
  @override
  String get todoReminderDismissAction => 'Zavřít';
  @override
  String get todoReminderDue => 'Termín';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Zrušit';
  @override
  String get actionDownload => 'Stáhnout';
  @override
  String get actionCreate => 'Vytvořit';
  @override
  String get actionNew => 'Nová';
  @override
  String get actionSave => 'Uložit';
  @override
  String get actionClear => 'Vymazat';
  @override
  String get actionChoose => 'Vybrat';
  @override
  String get actionDelete => 'Smazat';
  @override
  String get actionRename => 'Přejmenovat';
  @override
  String get renameNameInvalid =>
      'Název obsahuje znak, který souborový systém odmítá.';
  @override
  String renameNameTaken(String name) => 'Tato složka už obsahuje „$name“.';
  @override
  String get actionMove => 'Přesunout';
  @override
  String get actionDuplicate => 'Duplikovat';
  @override
  String get saveAndClose => 'Uložit a zavřít';
  @override
  String get closeUnsavedTitle => 'Neuložené změny';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}“ má neuložené změny. '
          'Uložit je před zavřením?';
    }
    return '${names.length} poznámek mají neuložené změny. '
        'Uložit je před zavřením?';
  }

  @override
  String get closeSaveFailed => 'Nepodařilo se uložit; zůstává otevřená.';
  @override
  String get actionRestore => 'Obnovit';
  @override
  String get actionEmpty => 'Vyprázdnit';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Skrýt boční panel';
  @override
  String get showSidebarTooltip => 'Zobrazit boční panel';
  @override
  String get windowMinimizeTooltip => 'Minimalizovat';
  @override
  String get windowMaximizeTooltip => 'Maximalizovat';
  @override
  String get windowRestoreTooltip => 'Obnovit';
  @override
  String get windowCloseTooltip => 'Zavřít';
  @override
  String get tabFiles => 'Poznámky';
  @override
  String get tabSearch => 'Hledat';
  @override
  String get tabSettings => 'Nastavení';
  @override
  String get quickNoteTitle => 'Rychlá poznámka';
  @override
  String get treeEmpty => 'Zatím žádné poznámky';
  @override
  String get railHidePlace => 'Skrýt z lišty';
  @override
  String get emptyLibraryTitle => 'Zatím tu nic není';
  @override
  String get emptyLibraryBody =>
      'Každá poznámka je soubor Markdown ve složce, kterou jste vybrali.';
  @override
  String get emptyLibraryWrite => 'Napsat první poznámku';
  @override
  String get emptyLibraryWriteHint => 'Pojmenujte ji a začněte psát';
  @override
  String get emptyLibraryImportFolderHint => 'I trezor Obsidianu';
  @override
  String get emptyLibraryImportNotion => 'Importovat z Notionu';
  @override
  String get emptyLibraryImportNotionHint => 'Z exportovaného souboru';
  @override
  String get selectANote => 'Vybrat poznámku';
  @override
  String get showListTooltip => 'Zobrazit seznam';
  @override
  String get editRawTooltip => 'Upravit surově';

  @override
  String get sortLastModified => 'Poslední změna';

  @override
  String get sortDateCreated => 'Datum vytvoření';

  @override
  String get sortSize => 'Velikost';

  @override
  String get sortAscending => 'Vzestupně';

  @override
  String get sortDescending => 'Sestupně';
  @override
  String get viewList => 'Seznam';
  @override
  String get viewGrid => 'Mřížka';
  @override
  String get viewGroup => 'Zobrazení';
  @override
  String get folderUpTooltip => 'Nahoru (Alt+Nahoru)';
  @override
  String get breadcrumbMoreTooltip => 'Další složky';
  @override
  String get libraryCrumb => 'Knihovna';
  @override
  String folderEmpty(String name) => 'V $name zatím nic není';
  @override
  String get folderEmptyHint =>
      'Klepnutím na + vytvoříte poznámku nebo složku.';
  @override
  String get newNoteTitle => 'Nová poznámka';
  @override
  String get newItemTooltip => 'Nový';
  @override
  String get closeMenuTooltip => 'Zavřít';
  @override
  String get shellActionFailed => 'Akci nešlo dokončit';
  @override
  String get newFolderTitle => 'Nová složka';
  @override
  String get newNoteSameFolder => 'Nová poznámka ve stejné složce';
  @override
  String get newFromTemplateSameFolder => 'Nová ze šablony ve stejné složce';
  @override
  String trashOriginalPath(String path) => 'bylo v $path';
  @override
  String get trashOriginalRoot => 'bylo v ko\u0159enu knihovny';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 polo\u017eka' : '$count polo\u017eek';
  @override
  String get newNoteHere => 'Nová poznámka zde';
  @override
  String get newAudioNoteHere => 'Nová hlasová poznámka zde';
  @override
  String get newSlidesHere => 'Nová prezentace zde';
  @override
  String get newFlashcardsHere => 'Nové kartičky zde';
  @override
  String get newFolderHere => 'Nová složka zde';
  @override
  String get newListNoteTitle => 'Nová poznámka se seznamem';
  @override
  String get newListNoteDefault => 'Můj seznam';
  @override
  String get setAsQuickNote => 'Nastavit jako rychlou poznámku';
  @override
  String get currentQuickNote => 'Aktuální rychlá poznámka';
  @override
  String pinnedSectionCount(int count) => 'Připnuté · $count';
  @override
  String get templateFolderTitle => 'Složka šablon';
  @override
  String get newFromTemplateTitle => 'Nová ze šablony';
  @override
  String get newFromTemplateHere => 'Nová ze šablony zde';
  @override
  String get templateOpenFailed => 'Šablonu nešlo otevřít';
  @override
  String get templateFormTitle => 'Vyplnit šablonu';
  @override
  String get templateFormBacklink => 'Odkazováno z';
  @override
  String get templateFormNoNote => 'Bez poznámky';
  @override
  String get templateFormPickNote => 'Vybrat poznámku';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Placeholderové značky šablony';
  @override
  String get templateHelpSubtitle => 'Datum, název a další hodnoty k vyplnění';
  @override
  String get quickNoteSubtitle =>
      'Poznámka, kterou otevírá karta Rychlá poznámka';
  @override
  String get listFolderSubtitle => 'Nové seznamy úkolů';
  @override
  String get templateFolderSubtitle => 'Zdroj pro „Nový ze šablony“';
  @override
  String get attachmentsFolderSubtitle => 'Obrázky a zvuk vložené do poznámky';
  @override
  String get templateHelpIntro =>
      'Šablona je obyčejná poznámka se dírami. Vytvoření poznámky z ní '
      'kopíruje text a vyplní díry.';
  @override
  String get templateHelpUnknown =>
      'Placeholder, který Niman nezná, zůstane přesně tak, jak je '
      'napsáno, takže překlep se objeví v poznámce, nikoli v tichém '
      'rozbití řádku.';
  @override
  String get templateHelpValuesTitle => 'Hodnoty';
  @override
  String get templateHelpTitleBody =>
      'Název, pod kterým má být poznámka vytvořena.';
  @override
  String get templateHelpDateBody =>
      'Dnes a aktuální čas. Oba přijímají formát: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Datum a čas společně.';
  @override
  String get templateHelpUuidBody =>
      'Nový identifikátor, jiný pro každé použití.';
  @override
  String get templateHelpCounterBody =>
      'Číslo počítající podle názvu, zachovávané mezi restarty: první '
      'poznámka zapíše 1, další 2. Stejný název v poznámce zapíše stejné '
      'číslo; skombinujte s |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Umístí kurzor sem při vytváření poznámky; značka se nenapíše. '
      'První značka vyhrává, bez filtrů, pouze nové poznámky — a '
      'klávesnice se otevře i při vypnutém autofokusu.';
  @override
  String get templateHelpDatesTitle => 'Zapisování data';
  @override
  String get templateHelpDatesBody =>
      'Tyto představují části data ve formátu. Vše ostatní je doslovné, '
      'stejně jako text v jednoduchých uvozovkách. Názvy měsíců a dní '
      'týdnu odpovídají jazyku aplikace.';
  @override
  String get templateHelpYear => 'rok: 2026, 26';
  @override
  String get templateHelpMonth => 'měsíc: 03, 3, březen, bře';
  @override
  String get templateHelpDay => 'den: 09, 9, pondělí, po';
  @override
  String get templateHelpTime => 'hodiny, minuty, sekundy';
  @override
  String get templateHelpWeek => 'ISO týden a čtvrtletí: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtry';
  @override
  String get templateHelpFiltersBody =>
      'Hodnotu mohou následovat filtry, aplikované zleva doprava.';
  @override
  String get templateHelpCaseBody =>
      'Velká, malá a první písmeno každého slova — slovo, které jste '
      'napsali s velkou počáteční, se nemění.';
  @override
  String get templateHelpSlugBody =>
      'Forma odkazu textu, pro sestavení wiki odkazu.';
  @override
  String get templateHelpPadBody =>
      'Ořízněte konce; doplňte nulami na šířku; použijte alternativu, '
      'když je hodnota prázdná.';
  @override
  String get templateHelpShiftBody =>
      'Posuňte datum o dny, týdny, měsíce nebo roky — konference '
      'příští týden, soubor z minulého měsíce.';
  @override
  String get templateHelpSnapBody =>
      'Připevněte datum na začátek nebo konec týdne, měsíce nebo roku.';
  @override
  String get templateHelpAskTitle => 'Zeptat se vás';
  @override
  String get templateHelpAskBody =>
      'Před vytvořením poznámky se zobrazí formulář, jedno pole na '
      'otázku — a jedno pro zpětný odkaz, když to šablona vyžaduje. '
      'Stejná značka dvakrát je otázka a její odpověď vyplní všechny '
      'výskyty — včetně složky a názvu souboru.';
  @override
  String get templateHelpAskFieldBody =>
      'Pole pro psaní; text po druhé dvojkolce je začátek.';
  @override
  String get templateHelpChoiceBody => 'Výběr ze seznamu, oddělený čárkami.';
  @override
  String get templateHelpWhereTitle => 'Kde poznámka dopadne';
  @override
  String get templateHelpWhereBody =>
      'Tyto nejsou text: jsou to instrukce a žijí v bloku niman: ve '
      'frontmatteru šablony. Blok se vykoná a smaže, takže se nikdy '
      'nezobrazí v poznámce. Jeho hodnota může obsahovat placeholderové '
      'značky.';
  @override
  String get templateHelpFolderBody =>
      'Složka, ve které se poznámka vytvoří, vytvořená, pokud neexistuje. '
      'Bez toho poznámka dopadne, kde jste byli.';
  @override
  String get templateHelpFilenameBody =>
      'Jak se poznámka bude jmenovat. Šablona, která to říká, se na '
      'název neptá.';
  @override
  String get templateHelpAppendBody =>
      'Přidejte k poznámce, pokud již existuje, místo, abyste vytvořili '
      'další. Díky tomu je měsíc schůzek jediný soubor.';
  @override
  String get templateHelpOpenBody =>
      'Co se stane, když poznámka existuje: editor (výchozí), náhled, '
      'nebo nic — poznámka se archivuje a zůstanete, kde jste byli.';
  @override
  String get templateHelpAroundTitle => 'Odkud přišla';
  @override
  String get templateHelpParentBody =>
      'Poznámka, kterou vyberete ve formuláři, nabídnutá na obrazovce; '
      'napište [[{{parent}}]] pro zpětný odkaz.';
  @override
  String get templateHelpFolderValueBody => 'Složka, kde poznámka dopadla.';
  @override
  String get templateHelpProjectBody =>
      'Složka projektu, ve kterém poznámka vzniká; mimo projekt prázdná.';
  @override
  String get templateHelpClipboardBody =>
      'Co je v schránce a výběr v editoru, když poznámka začala z něj.';
  @override
  String get templateHelpIncludeTitle => 'Znovu použití části';
  @override
  String get templateHelpIncludeBody =>
      'Vložte jinou šablonu, takže deset šablon může sdílet jeden '
      'kontrolní seznam. Hledá se nejdřív ve složce šablon, .md lze '
      'vynechat. Její vlastní otázky jdou do stejného formuláře.';
  @override
  String get templateHelpExampleTitle => 'Vše dohromady';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ neexistuje šablona „$path“';
  @override
  String includeCycle(String path) => '⚠ „$path“ obsahuje sama sebe';
  @override
  String includeTooDeep(String path) => '⚠ „$path“ je příliš hluboce zanořena';
  @override
  String get frontmatterTitle => 'Vlastnosti';
  @override
  String get frontmatterPanelTitle => 'Panel vlastností';
  @override
  String get frontmatterPanelSubtitle =>
      'Zobrazuje vlastnosti poznámky nad ní. Zavřený, dokud ho '
      'neotevřete.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Panel vlastností v režimu zdroje';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Zobrazit ho i nad zdrojovým textem, kde je blok frontmatter '
      'už vidět.';

  @override
  String get convertHtmlOnPasteTitle => 'Převádět HTML při vkládání';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Text zkopírovaný z webové stránky se vloží jako Markdown. Příkaz '
      '„Vložit jako Markdown“ pak vloží prostý text.';
  @override
  String get smartTypographyTitle => 'Chytrá typografie';
  @override
  String get smartTypographySubtitle =>
      'Při psaní se rovné uvozovky mění na typografické podle '
      'jazyka poznámky, -- na půlčtvrtčárku, --- na pomlčku a ... '
      'na výpustku. Nikdy v kódu, vzorcích ani vlastnostech.';
  @override
  String get frontmatterShowRaw => 'Surové YAML';
  @override
  String get frontmatterShowFields => 'Pole';
  @override
  String get frontmatterAddField => 'Přidat vlastnost';
  @override
  String get frontmatterNewField => 'Nová vlastnost';
  @override
  String get frontmatterEditField => 'Upravit vlastnost';
  @override
  String get frontmatterKeyLabel => 'Klíč';
  @override
  String get frontmatterValueLabel => 'Hodnota';
  @override
  String get frontmatterTypeLabel => 'Typ';
  @override
  String get frontmatterListHint => 'Položky oddělujte čárkami';
  @override
  String get frontmatterRemoveField => 'Odebrat vlastnost';
  @override
  String get frontmatterNoFields => 'Žádné vlastnosti';
  @override
  String get frontmatterKeyUnavailable =>
      'Tato vlastnost již existuje a nelze ji zde upravit.';
  @override
  String get frontmatterTypeText => 'text';
  @override
  String get frontmatterTypeNumber => 'číslo';
  @override
  String get frontmatterTypeDate => 'datum';
  @override
  String get frontmatterTypeBoolean => 'logická hodnota';
  @override
  String get frontmatterTypeList => 'seznam';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter se nepodařilo přečíst: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter „$template“ se nepodařilo přečíst, takže složka a '
      'název souboru neměly žádný efekt: $reason';
  @override
  String get templatePickerTitle => 'Výběr šablony';
  @override
  String templatePickerEmpty(String folder) =>
      'Zatím žádné šablony. Vložte poznámku do $folder/ a bude šablonou.';

  // Tree actions.
  @override
  String get actionPin => 'Připnout';
  @override
  String get actionUnpin => 'Odepnout';
  @override
  String get pinToWidget => 'Připnout k vidžetu na ploše';
  @override
  String get pinnedForWidget => 'Připnuto: umístěte vidžet Poznámka na plochu';
  @override
  String get pinWidgetUnavailable =>
      'Vidžety na ploše jsou k dispozici v systému Android';

  @override
  String get widgetOffTodo => 'Úkoly jsou v této knihovně vypnuté';
  @override
  String get widgetOffStudy => 'Studium je v této knihovně vypnuté';
  @override
  String get widgetOffWidgets =>
      'Vidžety na ploše jsou v této knihovně vypnuté';
  @override
  String get widgetOpenFeatures => 'Otevřít funkce';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Zobrazit ve správci souborů';
  @override
  String get openInDefaultApp => 'Otevřít ve výchozí aplikaci';
  @override
  String get newTab => 'Nová karta';
  @override
  String get launcherRecent => 'Nedávné poznámky';
  @override
  String get openNotesTooltip => 'Otevřené poznámky';
  @override
  String get closeTabTooltip => 'Zavřít';
  @override
  String get openInNewTab => 'Otevřít v nové kartě';
  @override
  String get splitRight => 'Rozdělit doprava';
  @override
  String get splitDown => 'Rozdělit dolů';
  @override
  String get moveToOtherPane => 'Přesunout do druhého panelu';
  @override
  String get openBeside => 'Otevřít vedle';
  @override
  String get actionOpen => 'Otevřít';
  @override
  String get revealInTree => 'Zobrazit ve stromu';
  @override
  String get closeAllNotes => 'Zavřít vše';
  @override
  String get tabCloseOthers => 'Zavřít ostatní';
  @override
  String get tabCloseToRight => 'Zavřít vpravo';
  @override
  String get copyPathAction => 'Kopírovat cestu';
  @override
  String get copyAsWikilinkAction => 'Kopírovat jako wiki odkaz';
  @override
  String get sidePanelTooltip => 'Zobrazit nebo skrýt boční panel';
  @override
  String get historyAllVersions => 'Všechny verze';
  @override
  String get commandPaletteTitle => 'Paleta příkazů';
  @override
  String get goToNoteTitle => 'Přejít na poznámku';
  @override
  String get paletteGroupNote => 'Poznámka';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Zobrazení';
  @override
  String get paletteGroupLibrary => 'Knihovna';
  @override
  String get paletteGroupGoTo => 'Přejít na';
  @override
  String get appMenuTooltip => 'Nabídka';
  @override
  String get appMenuHelp => 'Nápověda';
  @override
  String get macMenuWindow => 'Okno';
  @override
  String get paletteGroupJournal => 'Deník';
  @override
  String get journalToday => 'Dnešní záznam';
  @override
  String get journalPrevious => 'Předchozí záznam';
  @override
  String get journalNext => 'Další záznam';
  @override
  String get commandNeedJournalEntry => 'Vyžaduje otevřený záznam deníku';
  @override
  String journalCreateAsk(String day) =>
      'Pro $day zatím není záznam. Vytvořit?';
  @override
  String journalTemplateMissing(String path) =>
      'Šablonu deníku $path se nepodařilo přečíst: záznam byl vytvořen bez ní.';
  @override
  String get journalIntro =>
      'Jedna poznámka denně, vytvořená ze šablony při prvním otevření daného '
      'dne. Tato nastavení cestují s knihovnou.';
  @override
  String get journalFolderTitle => 'Složka deníku';
  @override
  String get journalFolderSubtitle => 'Kam jdou záznamy';
  @override
  String get journalEntryNameTitle => 'Název záznamu';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM nebo M, DD nebo D pro datum; / vytvoří složku; text v '
      "'uvozovkách' zůstane, jak je";
  @override
  String journalEntryNamePreview(String path) => 'Dnešní záznam: $path';
  @override
  String get journalEntryNameInvalid =>
      'Potřebuje YYYY, měsíc (MM nebo M) a den (DD nebo D), a nic, co název '
      'souboru nesmí obsahovat';
  @override
  String get journalTemplateTitle => 'Šablona';
  @override
  String get journalTemplateSubtitle => 'Čím nový záznam začíná';
  @override
  String get journalTemplateNone => 'Žádná: nadpis s datem';
  @override
  String get journalDayStartTitle => 'Nový den začíná v';
  @override
  String get journalDayStartSubtitle =>
      'Ponocujete? V 04:00 noc ještě patří předchozímu dni';
  @override
  String get journalRecent => 'Nedávné';
  @override
  String journalStreak(int days) => 'Série ve dnech: $days';
  @override
  String get journalOnThisDay => 'Tento den';
  @override
  String get journalWeeklyReview => 'Týdenní přehled';
  @override
  String get journalTasksDone => 'Hotové úkoly';
  @override
  String get journalWeekEmpty => 'Tento týden nic';
  @override
  String get journalNoEntry => 'Pro tento den není záznam';
  @override
  String get journalOpenEntry => 'Otevřít';
  @override
  String get journalNewEntry => 'Nový záznam deníku';
  @override
  String get journalShowCalendar => 'Zobrazit kalendář';
  @override
  String get journalFabToday => 'Dnešní záznam deníku';
  @override
  String get journalEvents => 'Události';
  @override
  String get journalDayEntry => 'Záznam dne';
  @override
  String get journalDayTasks => 'Úkoly dne';
  @override
  String journalWeek(int week) => 'Týden $week';
  @override
  String journalDueOn(String day) => 'Termín $day';
  @override
  String get commandsTitle => 'Příkazy';
  @override
  String get commandsIntro =>
      'Paleta příkazů nabízí jen příkazy, které lze spustit tam, kde právě '
      'jste. Tady jsou všechny a kdy se který zobrazí.';
  @override
  String get commandsKeysNote =>
      'Zde se nic nemění. Klávesy jsou ty nastavené v sekci „Klávesové '
      'zkratky“ a řídí se každou změnou tam.';
  @override
  String get commandsOpenShortcuts =>
      'Změnit klávesy v sekci „Klávesové zkratky“';
  @override
  String get commandsChangeKeyTooltip => 'Změnit v sekci „Klávesové zkratky“';
  @override
  String get commandsSubtitle => 'Co může paleta příkazů spustit, a kdy';
  @override
  String get keyboardShortcutsSubtitle => 'Změňte klávesy každého příkazu';
  @override
  String get commandNeedNone => 'Vždy k dispozici';
  @override
  String get commandNeedOpenNote => 'Vyžaduje otevřenou poznámku';
  @override
  String get commandNeedTextNote => 'Vyžaduje otevřenou textovou poznámku';
  @override
  String get commandNeedProseNote => 'Vyžaduje prozaickou poznámku';
  @override
  String get commandNeedWideWindow => 'Jen v širokém okně';
  @override
  String get commandNeedDesktop => 'Jen na počítači';
  @override
  String get commandNeedNotInZen => 'Ne v režimu Zen';
  @override
  String get commandNeedZenRoom => 'Počítač, s poznámkou otevřenou na kartě';
  @override
  String get commandNeedPreview => 'Se zapnutým náhledem, u textové poznámky';
  @override
  String get commandNeedTwoEditors => 'Se zapnutými oběma editory';
  @override
  String get searchBoxLabel => 'Hledat nebo spustit';
  @override
  String get searchCloseTooltip => 'Zavřít hledání';
  @override
  String get paletteAll => 'Vše';
  @override
  String get paletteShowAllBeside => 'Zobrazit všechny výsledky vedle';
  @override
  String get paletteShowAll => 'Zobrazit všechny výsledky';
  @override
  String paletteNewNote(String text) => 'Nová poznámka „$text“';
  @override
  String get paletteFilterFooter => 'tab filtruje';
  @override
  String get paletteHint => 'Hledat poznámky, úkoly a příkazy';
  @override
  String get paletteNoResults => 'Nic neodpovídá';
  @override
  String get paletteCommands => 'Příkazy';
  @override
  String get paletteNotes => 'Poznámky';
  @override
  String get paletteFooter => '↑↓ pohyb · ↵ použít · esc zavřít';
  @override
  String get paletteFooterTouch => 'Klepnutím spustíte · špendlík drží nahoře';
  @override
  String get palettePinned => 'Připnuté';
  @override
  String get palettePin => 'Připnout';
  @override
  String get paletteUnpin => 'Odepnout';
  @override
  String get palettePinFooter => 'alt+P připne';
  @override
  String get spellCheckScanning => 'Kontrola poznámky…';
  @override
  String get spellCheckAgain => 'Zkontrolovat znovu';
  @override
  String spellCheckCapped(int count) =>
      'Zobrazeno je prvních $count: některé opravte a zkontrolujte znovu '
      'kvůli zbytku';
  @override
  String get dropHint =>
      'Přetáhněte soubory Markdown pro otevření, nebo složku pro import';
  @override
  String get dropNothing =>
      'Prostředí nepředalo při tomto upuštění žádné soubory.';
  @override
  String get importFolderAction => 'Importovat';
  @override
  String get notionImportTitle => 'Importovat export z Notion';
  @override
  String get notionImportFailed => 'Export z Notionu nešlo importovat';
  @override
  String get icsImportTitle => 'Importovat události ze souboru .ics';
  @override
  String get icsExportTitle => 'Exportovat události do souboru .ics';
  @override
  String icsImported(int count) => 'Importované události: $count';
  @override
  String icsDuplicates(int count) => 'Již v kalendáři: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Opakované události zapsané po dnech: $events, jako $lines událostí';
  @override
  String icsUnsupported(int count) =>
      'Opakované události jen v prvním dni: $count';
  @override
  String icsSkipped(int count) => 'Vynecháno: $count';
  @override
  String get icsImportFailed => 'Tento soubor se nepodařilo importovat';
  @override
  String icsExported(int count) => 'Exportované události: $count';
  @override
  String get icsExportAll => 'Všechny události';
  @override
  String get icsExportRange => 'Vybrat období…';
  @override
  String get icsExportQuestion => 'Které události exportovat?';
  @override
  String dropRejected(String names) =>
      'Zde se otevírají jen soubory Markdown, knihy EPUB a složky: $names';
  @override
  String importFolderTitle(String name) => 'Importovat „$name“?';
  @override
  String importFolderBody(int count) =>
      'Její soubory Markdown ($count) se zkopírují do nové složky knihovny. '
      'Přetažená složka zůstane beze změny.';
  @override
  String importFolderDone(String folder) => 'Importováno do $folder';
  @override
  String importFolderEmpty(String name) =>
      'Ve složce $name nejsou soubory Markdown';
  @override
  String get importFolderSettingsTitle => 'Importovat složku';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Její soubory Markdown ($notes) se zkopírují a webové stránky ($pages) '
      'se převedou na poznámky, do nové složky knihovny. Původní složka '
      'zůstane beze změny.';
  @override
  String get importFolderTooLarge => 'Tato složka je na import příliš velká';
  @override
  String get importFolderFailed => 'Složku se nepodařilo importovat';
  @override
  String get importFolderReading => 'Čtení složky…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importováno do $folder (vynechané soubory: $count)';
  @override
  String get epubConvertCommand => 'Převést EPUB na Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Převést EPUB na Markdown';
  @override
  String get epubConvertReading => 'Čtení knihy…';
  @override
  String get convertPerChapter => 'Jedna poznámka na kapitolu';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Poznámky: $notes · složky: $folders';
  @override
  String get convertOneNote => 'Jedna poznámka';
  @override
  String get convertOneNoteDetail => 'Celá kniha v jedné poznámce';
  @override
  String get convertInto => 'Do';
  @override
  String get convertTargetNote => 'Poznámka Markdown';
  @override
  String get convertStart => 'Převést';
  @override
  String convertProgress(int done, int total) => 'Zápis $done z $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Převedeno do $made (poznámky: $notes, obrázky: $pictures)';
  @override
  String get epubConvertProtected =>
      'Tato kniha je chráněná (DRM): její text nelze převést';
  @override
  String epubConvertNotABook(String name) => '„$name“ není čitelný EPUB';
  @override
  String get epubConvertTooLarge => 'Tato kniha je na převod příliš velká';
  @override
  String get addBookToLibrary => 'Přidat do knihovny';
  @override
  String addBookFailed(String name) =>
      'Soubor $name se nepodařilo přidat do knihovny';
  @override
  String get convertChapterName => 'Kapitola {n}';
  @override
  String get convertOpening => 'Úvodní strany';
  @override
  String get convertContents => 'Obsah';
  @override
  String get epubConvertPickTitle => 'Vyberte EPUB k převodu';
  @override
  String get htmlConvertCommand => 'Převést HTML na Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Převést soubor HTML na Markdown';
  @override
  String get htmlConvertPickTitle => 'Vyberte soubor HTML k převodu';
  @override
  String get htmlConvertReading => 'Čtení stránky…';
  @override
  String htmlConvertMany(int count) => 'Soubory HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name“ se nepodařilo přečíst';
  @override
  String get htmlConvertTooLarge => 'Tato stránka je na převod příliš velká';
  @override
  String get htmlConvertCharset =>
      'Kódování textu této stránky není podporováno';
  @override
  String get htmlDropTitle => 'Co udělat s přetaženým souborem HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Vytvoří ze stránky poznámku, včetně obrázků';
  @override
  String get htmlDropAttach => 'Připojit';
  @override
  String get htmlDropAttachDetail =>
      'Ponechá soubor u otevřené poznámky tak, jak je';
  @override
  String get htmlDropBoth => 'Připojit a převést';
  @override
  String get htmlDropBothDetail =>
      'Ponechá soubor u otevřené poznámky a vytvoří ze stránky poznámku';
  @override
  String get htmlDropNeedsNote =>
      'K připojení je potřeba mít v knihovně otevřenou poznámku';
  @override
  String get openFileTitle => 'Otevřít soubor';
  @override
  String get outsideFileNote =>
      'Mimo knihovnu: ukládá se na místě, bez indexu, bez historie, odkazy '
      'se nesledují';
  @override
  String get typewriterOn => 'Zapnout režim psacího stroje';
  @override
  String get typewriterOff => 'Vypnout režim psacího stroje';
  @override
  String get typewriterTitle => 'Režim psacího stroje';
  @override
  String get formatNoteTitle => 'Uklidit Markdown';
  @override
  String get formatNoteDone => 'Poznámka byla uklizena.';
  @override
  String get exportTitle => 'Export';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Mimo aplikaci';
  @override
  String get exportDestinationOutsideDetail =>
      'Uloží se, kam zvolíte, systémovým dialogem';
  @override
  String get exportDestinationLibrary => 'Do knihovny';
  @override
  String get exportDestinationLibraryDetail =>
      'Zapíše se do složky této knihovny';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Export „$name“ jako $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Export';
  @override
  String get pdfPaperTitle => 'Papír PDF';
  @override
  String get pdfPaperSubtitle =>
      'List, na který se tiskne exportované PDF, pro všechny knihovny';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportováno do $place';
  @override
  String exportFailed(Object error) => 'Export se nezdařil: $error';
  @override
  String get exportSelectionName => 'Výběr';
  @override
  String get exportLibraryTitle => 'Exportovat knihovnu…';
  @override
  String get exportNoteTitle => 'Exportovat poznámku…';
  @override
  String get exportNoteOpenOne =>
      'Otevřete poznámku, abyste ji mohli exportovat';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Kniha bez metadat';
  @override
  String get exportEpubNoIndex =>
      'Tato složka nemá v kořeni žádný index.md. Kniha ponese název '
      'složky a nebude mít autora, obálku ani sérii.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nemá frontmatter. Kniha ponese název složky a nebude '
      'mít autora, obálku ani sérii.';
  @override
  String get exportAnyway => 'Přesto exportovat';
  @override
  String get exportPdfPicture =>
      'PDF je obrázek stránek; nainstalujte prohlížeč pro text, který lze '
      'vybrat.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Chyba PDF enginu ($reason): poznámka byla vykreslena jako '
      'obrázek.';

  @override
  String get exportPdfNoEngineTitle => 'PDF jako obrázek';

  @override
  String get exportPdfNoEngine =>
      'V tomto počítači nebyl nalezen žádný prohlížeč. Poznámka se '
      'vykreslí jako obrázek stránek: text nelze označit ani '
      'vyhledávat a dlouhá poznámka trvá déle.';
  @override
  String get lintFixAll => 'Opravit vše';
  @override
  String get lintTooLong =>
      'Tato poznámka je příliš dlouhá, aby se tu dala zkontrolovat.';
  @override
  String get formatNoteAlreadyTidy => 'Poznámka už byla uklizená.';
  @override
  String get lintRulesTitle => 'Pravidla Markdownu';
  @override
  String get lintRulesSubtitle =>
      'Co úprava řeší: prázdné řádky v seznamech, zaškrtávací políčka, mezery '
      'za značkou a bloky kódu.';
  @override
  String get lintRulesReset => 'Obnovit výchozí';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Všechna $all' : '$on z $all';
  @override
  String get lintRuleTightLists => 'Husté seznamy';
  @override
  String get lintRuleTaskMarker => 'Zaškrtávací políčka';
  @override
  String get lintRuleListSpacing => 'Mezery v seznamu';
  @override
  String get lintRuleClosingFence => 'Uzavření bloku kódu';
  @override
  String get lintRuleFenceLanguage => 'Jazyk bloku kódu';
  @override
  String get lintRuleJoinWrappedItems => 'Spojit zalomené položky seznamu';
  @override
  String get lintRuleJoinParagraphLines => 'Spojit zalomené odstavce';
  @override
  String get lintRuleSplitParagraphLines => 'Rozdělit řádky na odstavce';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Převést vynucená zalomení řádku na odstavce';
  @override
  String get tidyOnCloseTitle => 'Uklidit Markdown při zavření';
  @override
  String get tidyOnCloseSubtitle =>
      'Když zavřete poznámku, kterou jste upravovali, její Markdown se '
      'uklidí jako příkazem „Uklidit Markdown“. Poznámky větší než 4 MB '
      'zůstanou, jak jsou.';
  @override
  String get typewriterSubtitle =>
      'Řádek, který píšete, zůstává uprostřed editoru';
  @override
  String get zenMode => 'Režim zen';
  @override
  String get zoomIn => 'Přiblížit';
  @override
  String get zoomOut => 'Oddálit';
  @override
  String get zoomReset => 'Obnovit přiblížení';
  @override
  String get zenModeEnter => 'Přejít do režimu zen';
  @override
  String get zenModeLeave => 'Opustit režim zen';
  @override
  String get keySpace => 'Mezerník';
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
  String get keyArrowUp => 'Nahoru';
  @override
  String get keyArrowDown => 'Dolů';
  @override
  String get keyArrowLeft => 'Vlevo';
  @override
  String get keyArrowRight => 'Vpravo';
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
  String get shortcutNone => 'Bez zkratky';
  @override
  String get shortcutRestoreDefaults => 'Obnovit výchozí';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Vrátit všechny zkratky tak, jak je dodává Niman?';
  @override
  String get shortcutRevert => 'Zpět na výchozí';
  @override
  String get shortcutClear => 'Odebrat zkratku';
  @override
  String get shortcutCapturePrompt =>
      'Stiskněte klávesy. Zaznamenají se i Esc a Tab: odejít lze přes Zrušit.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Přidejte Ctrl, Alt nebo Meta: samotná klávesa slouží k psaní.';
  @override
  String get shortcutMove => 'Přesunout';
  @override
  String get shortcutUseAnyway => 'Přesto použít';
  @override
  String get shortcutUndo => 'Zpět';
  @override
  String get shortcutRedo => 'Znovu';
  @override
  String shortcutCaptureTitle(String command) => 'Klávesy pro $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys už patří k $other. Přesunout sem? $other zůstane bez zkratky.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys je také $what v textových polích a editoru. Tam ji převezme váš '
      'příkaz.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys je také $what v textových polích a editoru. Tam ji převezme tato '
      'klávesa kurzoru.';
  @override
  String get openFileMissing => 'Soubor této poznámky na disku není';
  @override
  String get openFileFailed => 'Tuto poznámku se nepodařilo otevřít mimo Niman';
  @override
  String get attachmentUnreadable => 'Tento soubor se nepodařilo zobrazit.';
  @override
  String get attachmentMissing => 'Tento soubor není na disku.';
  @override
  String get attachmentOpenFailed =>
      'Tento soubor se nepodařilo otevřít mimo Niman.';
  @override
  String get pictureEditAction => 'Otočit a oříznout';
  @override
  String get pictureRotateLeft => 'Otočit doleva';
  @override
  String get pictureRotateRight => 'Otočit doprava';
  @override
  String get pictureSaveCopy => 'Uložit jako kopii';
  @override
  String get pictureReplace => 'Nahradit originál';
  @override
  String pictureSaved(String name) => 'Uloženo jako $name';
  @override
  String get pictureReplaced => 'Nahrazeno. Původní obrázek je v koši.';
  @override
  String get pictureEditFailed => 'Obrázek se nepodařilo uložit.';
  @override
  String get copyPlaceLink => 'Kopírovat odkaz na toto místo';
  @override
  String get placeLinkCopied => 'Odkaz zkopírován';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Složka anotací';
  @override
  String get annotationsFolderSubtitle => 'Poznámky k PDF nebo knize';
  @override
  String get captureFolderTitle => 'Složka webových záznamů';
  @override
  String get captureFolderSubtitle =>
      'Webové stránky a citace uložené jako nové poznámky';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Složka exportu';
  @override
  String get exportOpensInSubtitle =>
      'Kde se otevře dialog pro uložení exportu';
  @override
  String get exportOpensInSystem => 'Kde ho otevře systém';
  @override
  String get exportOpensInLibrary => 'Složka této knihovny';
  @override
  String get annotationNoteSuffix => 'Anotace';
  @override
  String get annotateAction => 'Anotovat';
  @override
  String get annotationCommentHint => 'Váš komentář';
  @override
  String get annotationSaved => 'Anotace uložena';
  @override
  String get annotationOpenNote => 'Otevřít poznámku';
  @override
  String get annotationFailed => 'Anotaci se nepodařilo uložit';

  @override
  String get bookmarks => 'Záložky';

  @override
  String get bookmark => 'Záložka';

  @override
  String get bookmarkAdd => 'Přidat sem záložku';

  @override
  String get bookmarkRemove => 'Odebrat záložku';

  @override
  String get bookmarkRemoved => 'Záložka odebrána';

  @override
  String get bookmarkFailed => 'Záložku se nepodařilo uložit';

  @override
  String get bookmarkNeedsLibrary =>
      'Přidejte do knihovny, abyste mohli ukládat záložky.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Číst v anonymním režimu';

  @override
  String get incognitoStop => 'Vypnout anonymní režim';

  @override
  String get incognitoOn => 'Anonymní režim: místo čtení se neukládá';

  @override
  String get incognitoTurnOff => 'Vypnout';

  @override
  String get incognitoAsk =>
      'Vrátit se na uložené místo, nebo pokračovat odsud? Při pokračování se '
      'uloží toto místo.';

  @override
  String get incognitoGoBack => 'Zpět na uložené místo';

  @override
  String get incognitoGoOn => 'Pokračovat odsud';

  @override
  String get bookmarksFilter => 'Filtrovat záložky';

  @override
  String get bookmarksEmpty =>
      'Zatím žádné záložky. Tlačítko záložky uloží místo, které čtete.';

  @override
  String get bookmarkRename => 'Přejmenovat záložku';

  @override
  String get movedToTrash => 'Přesunuto do koše';
  @override
  String get movedMessage => 'Přesunuto';
  @override
  String treeMarkedCount(int count) => 'Vybráno: $count';
  @override
  String get holidaysTitle => 'Svátky';
  @override
  String get holidaysShownTitle => 'Sváteční výzdoba';
  @override
  String get holidaysShownSubtitle =>
      'Kresba na domovské stránce o svátcích, nikdy v poznámkách';
  @override
  String get holidaysMotionTitle => 'Animace';
  @override
  String get holidaysMotionSubtitle => 'Jednou denně, méně než tři sekundy';
  @override
  String get holidaysDaysTitle => 'Dny';
  @override
  String get holidaysDaysSubtitle =>
      'Zpočátku ty z tvého jazyka, vybírej po jednom';
  @override
  String holidaysDaysValue(int on, int all) => '$on z $all';
  @override
  String get holidaysForEveryone => 'Pro všechny';
  @override
  String get holidaysForLanguage => 'Pro tvůj jazyk';
  @override
  String get holidaysOthers => 'Ostatní';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nový rok',
    Holiday.valentine => 'Valentýn',
    Holiday.easter => 'Velikonoce',
    Holiday.bookDay => 'Světový den knihy',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Vánoce',
    Holiday.epiphany => 'Tři králové',
    Holiday.lunarNewYear => 'Lunární nový rok',
    Holiday.carnival => 'Masopust',
    Holiday.firstMarch => 'První březen (Mărțișor)',
    Holiday.midsummer => 'Slunovrat',
    Holiday.diwali => 'Díválí',
    Holiday.saintNicholas => 'Mikuláš',
  };
  @override
  String get treeBoxesTitle => 'Zaškrtávací políčka vždy viditelná';
  @override
  String get treeBoxesSubtitle =>
      'Zaškrtávací políčko na konci každého řádku seznamu souborů ho označí '
      'kliknutím; otevření poznámky označení zachová. Jen na počítači.';
  @override
  String get selectRowAction => 'Vybrat';
  @override
  String get selectAllInFolderAction => 'Vybrat všechny soubory ve složce';
  @override
  String get deselectInFolderAction => 'Zrušit výběr souborů ve složce';
  @override
  String get selectionCloseTooltip => 'Zrušit celý výběr';
  @override
  String get deletedMessage => 'Smazáno';
  @override
  String deleteForeverConfirm(String name) => '$name se trvale smaže';

  @override
  String deleteNotesToo(int count) => 'Smazat i související poznámky ($count)';

  @override
  String get deleteFileOnly => 'Smazat jen soubor';
  @override
  String get chooseDestination => 'Vybrat cíl';
  @override
  String get libraryRoot => 'Kořen knihovny';
  @override
  String moveTitle(String name) => 'Přesunout $name';
  @override
  String headingLevelLabel(int level) => 'Nadpis $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Zatím žádná rychlá poznámka. Vyberte existující poznámku nebo '
      'vytvořte — rychlá poznámka se otevře zde.';
  @override
  String get quickNoteChooseAction => 'Vybrat poznámku…';
  @override
  String get quickNoteCreateAction => 'Vytvořit novou poznámku…';
  @override
  String get quickNoteNewTitle => 'Nová rychlá poznámka';
  @override
  String get quickNotePickerTitle => 'Výběr rychlé poznámky';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nová složka';
  @override
  String get folderPickerEmpty => 'Zatím žádné složky';
  @override
  String get folderPickerFilter => 'Filtrovat složky';
  @override
  String get listFolderTitle => 'Složka seznamů';
  @override
  String get attachmentsFolderTitle => 'Složka příloh';

  // Trash (M1).
  @override
  String get trashEmpty => 'Koš je prázdný';
  @override
  String get trashFilterHint => 'Filtrovat podle názvu';
  @override
  String get trashNoMatches => 'Nic nenalezeno';
  @override
  String get trashEmptyAction => 'Vyprázdnit koš';
  @override
  String get trashEmptyConfirm =>
      'Toto trvale smaže vše, co je v koši, včetně položek, které Niman '
      'nepoložil.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name se trvale smaže (bez obnovení)';
  @override
  String get trashDeletePermanently => 'Smazat trvale';
  @override
  String get trashActionFailed => 'Poznámku nešlo obnovit ani smazat';
  @override
  String get trashEmptyFailed => 'Koš nešlo vysypat';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Otevřít složku s Markdown poznámkami jako knihovnu';
  @override
  String get openLibraryExisting => 'Otevřít existující';
  @override
  String get openLibraryCreate => 'Vytvořit novou';
  @override
  String get openLibraryCreateTitle => 'Vytvořit novou knihovnu';
  @override
  String get openLibraryFolderName => 'Název složky';
  @override
  String get openLibraryChooseFolder => 'Vybrat složku knihovny';
  @override
  String get openLibraryNoneInDocuments =>
      'Zatím tu není žádná knihovna: vytvořte ji.';
  @override
  String get openLibraryChooseParent =>
      'Vybrat složku, ve které se knihovna vytvoří';
  @override
  String get openLibraryUnsupported =>
      'Tato složka není podporována. Vyberte složku v úložišti '
      'zařízení.';
  @override
  String get indexingTitle => 'Indexuji…';
  @override
  String get indexingPartial =>
      'Indexování stále běží: výsledky mohou být neúplné.';
  @override
  String indexingCount(int done, int total) => '$done z $total poznámek';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Vaše knihovny';
  @override
  String get libraryUnreachable => 'Nedostupná';
  @override
  String get libraryOpenedToday => 'Otevřeno dnes';
  @override
  String get libraryOpenedYesterday => 'Otevřeno včera';
  @override
  String libraryOpenedDaysAgo(int days) => 'Otevřeno před $days dny';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Otevřeno ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Otevřeno právě teď';
  @override
  String get switchLibraryTitle => 'Přepnout knihovnu';
  @override
  String get libraryForget => 'Zapomenout';
  @override
  String libraryForgetTitle(String name) => 'Zapomenout „$name“?';
  @override
  String get libraryForgetExplained =>
      'Zmizí z tohoto seznamu. Složka, poznámky a nastavení knihovny v '
      'ní zůstanou nedotčená a znovuotevřením se vrátí.';

  @override
  String get libraryForgetOpenExplained =>
      'Tato knihovna je právě otevřená: nejprve se zavře a pak zmizí ze '
      'seznamu. Složka, poznámky a nastavení knihovny v ní zůstávají '
      'nedotčené a nové otevření je vrátí.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Udělit přístup k souborům';
  @override
  String get storageAccessNeeded =>
      'Niman nemůže číst vaše poznámky bez „Přístupu ke všem souborům“. '
      'Udělte ho pro otevření knihovny.';
  @override
  String get storageAccessExplained =>
      'Niman čte vaše poznámky jako obyčejné soubory, takže Android mu '
      'musí udělit přístup ke všem souborům. Nic se neodesílá a čte se '
      'pouze složka knihovny, kterou vyberete.';
  @override
  String folderAccessDenied(Object error) =>
      'Systém neudělil přístup ke složce: $error';
  @override
  String folderPickFailed(Object error) =>
      'Složku se nepodařilo vybrat: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Cesta knihovny';
  @override
  String get reindexTitle => 'Přeindexovat nyní';
  @override
  String get reindexDone => 'Přeindexování dokončeno';
  @override
  String get reindexFailed => 'Knihovnu nešlo znovu načíst';
  @override
  String get closeLibraryTitle => 'Zavřít knihovnu';
  @override
  String get exportLogTitle => 'Exportovat ladící protokol';
  @override
  String get exportLogSubtitle =>
      'Uložit záznamové události do souboru, který vyberete';
  @override
  String get exportLogEmpty => 'Buffer ladícího protokolu je prázdný';
  @override
  String get quickNoteUnset => 'Nenastaveno';
  @override
  String exportLogDone(Object target) =>
      'Ladící protokol exportován do $target';
  @override
  String exportLogFailed(Object error) => 'Export selhal: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Nenalezena přesná shoda celého slova pro „$term“';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Nahrazeno $occurrences výskytů „$term“ v $notes poznámkách';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped otevřených poznámek přeskočeno)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Nenalezena přesná shoda celého slova pro „$term“'
      '${only == null ? '' : ' v $only'}';
  @override
  String get replaceScopeWholeLibrary => 'celá knihovna';
  @override
  String replaceScopeNote(String note) => 'v $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'v 1 poznámce' : 'v $count poznámkách';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 poznámku nešlo zapsat)'
      : count >= 2 && count <= 4
      ? ' ($count poznámky nešlo zapsat)'
      : ' ($count poznámek nešlo zapsat)';

  // About (issue #80).
  @override
  String get versionTitle => 'Verze';
  @override
  String get changelogTitle => 'Changelog';
  @override
  String get changelogEmpty => 'Záznamy changelogu nejsou k dispozici';
  @override
  String get changelogProjectsNotice =>
      'Projekty jsou v intenzivním vývoji: jejich fungování se v dalších '
      'aktualizacích ještě může změnit.';

  @override
  String changelogWhatsNew(String version) => 'Novinky ve verzi $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historie';
  @override
  String get noteMenuTooltip => 'Akce poznámky';
  @override
  String get historyCurrentVersion => 'Aktuální verze';
  @override
  String get historyCurrentSubtitle => 'Poznámka v současné podobě';
  @override
  String get historyToday => 'Dnes';
  @override
  String get historyYesterday => 'Včera';
  @override
  String get historyReasonSession => 'před úpravami';
  @override
  String get historyReasonInterval => 'během úprav';
  @override
  String get historyReasonRestore => 'před obnovením';
  @override
  String get historyReasonSync => 'před synchronizací';
  @override
  String get historyReasonReplace => 'před nahrazením';
  @override
  String get historyReasonExternal => 'změněno mimo Niman';
  @override
  String get historyReasonUnknown => 'nalezená';
  @override
  String get historySyncBase => 'základ synchronizace';
  @override
  String get historyEmpty =>
      'Zatím žádné verze. Niman jednu uchová, když začnete poznámku '
      'upravovat, a pak nejvýš jednu za pár minut, zatímco píšete.';
  @override
  String historyKept(int kept, int limit) => 'Uchováno verzí: $kept z $limit';
  @override
  String get historyBaseKept => 'Základ synchronizace se uchovává i nad limit.';
  @override
  String get historyOff =>
      'Historie je pro tuto knihovnu vypnutá (Nastavení, Koš a historie).';
  @override
  String get historyKeepAction => 'Ponechat tuto verzi…';
  @override
  String get historyKeepTitle => 'Ponechat verzi jako';
  @override
  String historyKeptDone(String name) => 'Ponecháno jako "$name"';
  @override
  String get historyReasonKept => 'ponecháno ručně';
  @override
  String get historyKeptRelease => 'Přestat ponechávat';
  @override
  String get historyCompareTooltip => 'Porovnat dvě verze';
  @override
  String get historyCompareAction => 'Porovnat';
  @override
  String get historyComparePick => 'Vyberte dvě verze k porovnání';
  @override
  String get historyCompareVersionsSubtitle =>
      'Co se změnilo od starší verze k novější';
  @override
  String get historyLoadFailed => 'Historii se nepodařilo načíst';
  @override
  String get historyCompareSubtitle => 'Porovnáno s aktuální verzí';
  @override
  String get historyTabChanges => 'Změny';
  @override
  String get historyTabVersion => 'Verze';
  @override
  String get historyNoChanges => 'Stejný text jako aktuální verze.';
  @override
  String get historyRestoreAction => 'Obnovit tuto verzi';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Obnovit verzi uloženou $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Aktuální text se nejdřív uloží do historie, takže se můžete '
      'kdykoli vrátit.';
  @override
  String get historyRestoreConfirm => 'Obnovit';
  @override
  String historyRestored(String when) => 'Obnovena verze uložená $when';
  @override
  String get historyRestoreFailed => 'Verzi se nepodařilo obnovit';
  @override
  String get actionUndo => 'Zpět';
  @override
  String diffLineRange(int start, int end) => 'Řádky $start–$end';
  @override
  String diffLineSingle(int line) => 'Řádek $line';
  @override
  String diffUnchanged(int count) => switch (count) {
    1 => '1 nezměněný řádek',
    >= 2 && <= 4 => '$count nezměněné řádky',
    _ => '$count nezměněných řádků',
  };
  @override
  String get historyTakeHunk => 'Obnovit zde';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Obnovit 1 změnu' : 'Obnovit $count změn';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Vybrané změny se vrátí k textu této verze. Poznámka v současné podobě '
      'se nejdřív uchová jako verze, takže to můžeš vzít zpět.';
  @override
  String get historyNoteChangedReloaded =>
      'Poznámka se změnila, zatímco jsi tu byl — porovnání bylo aktualizováno.';
  @override
  String get historyVersionsTitle => 'Počet uchovávaných verzí';
  @override
  String get historyVersionsSubtitle => 'Pro každou poznámku';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Žádné' : '$count';
  @override
  String get historyIntervalTitle => 'Nová verze nejvýš každých';
  @override
  String get historyIntervalSubtitle =>
      'Během psaní; začátek úprav poznámky vždy jednu uchová';
  @override
  String get historyIntervalOff => 'Žádné verze se neuchovávají';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Přepis';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Žádný';
  @override
  String get transcriptionLanguageTitle => 'Jazyk';
  @override
  String get transcriptionLanguageSubtitle =>
      'Jazyk, kterým se ve vašich nahrávkách mluví. Zadat ho je přesnější než '
      'ho nechat rozpoznat.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Jako aplikace ($language)';
  @override
  String get transcriptionLanguageDetect => 'Rozpoznat automaticky';
  @override
  String get transcriptionModelsTitle => 'Modely přepisu';
  @override
  String transcriptionModelsUsed(String size) => 'Využito $size';
  @override
  String get transcriptionModelsInstalled => 'Stažené';
  @override
  String get transcriptionModelsDownloading => 'Stahuje se';
  @override
  String get transcriptionModelsAvailable => 'Dostupné';
  @override
  String get transcriptionModelsFooter =>
      'Modely zůstávají v úložišti aplikace v tomto zařízení. Nekopírují se '
      'do knihovny ani se nesynchronizují.';
  @override
  String get transcriptionModelDefault => 'Výchozí';
  @override
  String get transcriptionModelSlow => 'Pomalý';
  @override
  String get transcriptionModelHintTiny => 'Nejrychlejší, nejméně přesný';
  @override
  String get transcriptionModelHintBase => 'Dobrý poměr rychlosti a přesnosti';
  @override
  String get transcriptionModelHintSmall => 'Přesnější, zhruba 3× pomalejší';
  @override
  String get transcriptionModelHintMedium => 'Velmi přesný, v telefonu pomalý';
  @override
  String get transcriptionModelHintLarge =>
      'Nejpřesnější, potřebuje hodně paměti';
  @override
  String transcriptionModelDeleteTitle(String model) => 'Smazat model $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Uvolní se $size. Model si můžete později stáhnout znovu.';
  @override
  String get downloadFailed =>
      'Stažení se nezdařilo. Zkontrolujte připojení a zkuste to znovu.';
  @override
  String get actionRetry => 'Zkusit znovu';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Připojení se přerušilo, zkouší se znovu…';
  @override
  String downloadPaused(String progress) => 'Pozastaveno na $progress';
  @override
  String get actionResume => 'Pokračovat';
  @override
  String get audioTranscribe => 'Přepsat';
  @override
  String get audioTrim => 'Zkrátit';
  @override
  String get audioTrimWavOnly => 'Zkrátit lze jen klipy WAV';
  @override
  String get audioTrimFailed => 'Klip se nepodařilo zkrátit.';
  @override
  String get audioTrimReplaced => 'Nahrazeno. Původní klip je v koši.';
  @override
  String get audioTranscriptNote => 'Uložit přepis jako poznámku';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name už existuje. Nahradit?';
  @override
  String get audioTranscriptNoteFailed => 'Poznámku se nepodařilo uložit.';
  @override
  String get audioTranscribeUnsupported => 'V tomto zařízení jen nahrávky WAV';
  @override
  String get transcriptionQueued => 'Ve frontě';
  @override
  String get transcriptionPreparing => 'Připravuje se zvuk…';
  @override
  String transcriptionRunning(int percent) => 'Přepisuje se… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Stahuje se $model · $percent %';
  @override
  String get transcriptionSaved => 'Přepis byl přidán do popisu';
  @override
  String get transcriptionNoSpeech =>
      'V této nahrávce nebyla rozpoznána žádná řeč';
  @override
  String get transcriptionFailed => 'Přepis se nezdařil';
  @override
  String get transcriptionPickModelTitle => 'Vyberte model';
  @override
  String get transcriptionPickModelBody =>
      'Přepis probíhá v tomto zařízení a nahrávka se nikam neodesílá. Model '
      'se stahuje jen jednou.';
  @override
  String get transcriptionPickModelAction => 'Stáhnout a přepsat';
  @override
  String get transcriptionModelRecommended => 'Doporučený';
  @override
  String get transcriptionExistingTitle => 'Tato nahrávka už má popis';
  @override
  String get transcriptionExistingBody =>
      'Nahradit ho přepisem, nebo přepis přidat pod něj?';
  @override
  String get transcriptionAppend => 'Přidat pod';
  @override
  String get transcriptionReplace => 'Nahradit';
  @override
  String get settingsSectionSync => 'Synchronizace';
  @override
  String get syncNotConfigured => 'Pro tuto knihovnu není nastaveno';
  @override
  String get syncNeverSynced => 'Dosud nesynchronizováno';
  @override
  String syncLastSynced(String when) => 'Synchronizováno $when';
  @override
  String get syncRunning => 'Synchronizace…';
  @override
  String syncScreenSubtitle(String library) => 'Knihovna $library';
  @override
  String get syncUrlLabel => 'Adresa složky';
  @override
  String get syncUrlRequired => 'Zadejte adresu serveru';
  @override
  String get syncUrlHint =>
      'Složka musí existovat. Zkopírujte adresu tak, jak ji '
      'zobrazuje server.';
  @override
  String get syncBackendWebdav => 'Server WebDAV';
  @override
  String get syncBackendFolder => 'Místní složka';
  @override
  String get syncFolderLabel => 'Složka';
  @override
  String get syncFolderChoose => 'Vybrat složku…';
  @override
  String get syncFolderHint =>
      'Složka na tomto zařízení, kterou synchronizuje jiný nástroj — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Knihovna se s ní '
      'synchronizuje jako se serverem.';
  @override
  String get syncFolderRequired => 'Nejdřív vyberte složku';
  @override
  String get syncHttpWarning =>
      'Nešifrované připojení: v pořádku přes VPN nebo v místní '
      'síti.';
  @override
  String get syncUserLabel => 'Uživatel';
  @override
  String get syncUserHint =>
      'Nechte prázdné, pokud server nežádá přihlašovací údaje.';
  @override
  String get syncPasswordLabel => 'Heslo';
  @override
  String get syncPasswordHint =>
      'Uloženo v klíčence tohoto zařízení, nikdy v souborech '
      'knihovny.';
  @override
  String get syncPasswordKeepHint =>
      'Nechte prázdné, chcete-li ponechat uložené heslo.';
  @override
  String get syncShowPassword => 'Zobrazit heslo';
  @override
  String get syncHidePassword => 'Skrýt heslo';
  @override
  String get syncTestAction => 'Otestovat připojení';
  @override
  String get syncTesting => 'Testování…';
  @override
  String get syncRetargetWarning =>
      'S novou adresou nebo uživatelem začne příští '
      'synchronizace znovu jako první.';
  @override
  String get syncTestOk => 'Připojení funguje';
  @override
  String get syncModeFull => 'Úplný režim';
  @override
  String get syncModeCompatible => 'Kompatibilní režim';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Čtení, zápis a mazání';
  @override
  String get syncCapEtags => 'Otisky souborů (ETagy)';
  @override
  String get syncCapNoEtags => 'Bez otisků souborů (ETagy)';
  @override
  String get syncCapNoEtagsDetail =>
      'Porovnává velikost a datum; v případě pochybností stáhne '
      'znovu';
  @override
  String get syncCapGuarded => 'Chráněné zápisy';
  @override
  String get syncCapUnguarded => 'Nechráněné zápisy';
  @override
  String get syncCapUnguardedDetail =>
      'Těsně před zápisem zkontroluje soubor na serveru';
  @override
  String get syncCapMove => 'Přejmenování bez nového nahrávání';
  @override
  String get syncCapNoMove => 'Bez přejmenování na serveru';
  @override
  String get syncCapNoMoveDetail =>
      'Přejmenování se provede jako smazání a nové nahrání';
  @override
  String get syncCompatibleNote =>
      'V kompatibilním režimu funguje synchronizace stejně, jen '
      's několika požadavky navíc.';
  @override
  String get syncTestInvalidUrl => 'Neplatná adresa';
  @override
  String get syncTestInvalidUrlHint =>
      'Zadejte adresu http:// nebo https:// bez uživatele a '
      'hesla.';
  @override
  String get syncTestOffline => 'Server je nedostupný';
  @override
  String get syncTestOfflineHint =>
      'Je zapnutá VPN? Adresa 10.x nebo 192.168.x funguje jen ze '
      'stejné sítě.';
  @override
  String get syncTestAuth => 'Uživatel nebo heslo byly odmítnuty';
  @override
  String get syncTestAuthHint => 'Zkontrolujte je a otestujte znovu.';
  @override
  String get syncTestNotFound => 'Složka neexistuje';
  @override
  String get syncTestNotFoundHint =>
      'Vytvořte ji na serveru nebo opravte adresu.';
  @override
  String get syncTestUnsupported => 'Není to složka WebDAV';
  @override
  String get syncTestUnsupportedHint => 'Server odpovídá, ale ne jako WebDAV.';
  @override
  String get syncTestFailed => 'Test se nezdařil';
  @override
  String get syncSaveFailed =>
      'Nastavení nebylo uloženo: heslo se sem nepodařilo uložit.';
  @override
  String get syncTestCertificate => 'Certifikátu se nedá věřit';
  @override
  String get syncTestCertificateHint =>
      'Certifikát nelze ověřit. Věřte mu jen tehdy, když jeho otisk odpovídá '
      'tomu, který ukazuje server.';
  @override
  String get syncCertTrustTitle => 'Věřit tomuto certifikátu?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certifikát pro $host nelze ověřit.\n\nOtisk '
      'SHA-256:\n$fingerprint\n\nVěřte mu jen tehdy, když je to '
      'certifikát, který očekáváte. Niman přijme jen tento certifikát '
      'pro tento cíl a žádný jiný.';
  @override
  String get syncCertTrustAction => 'Věřit tomuto certifikátu';
  @override
  String get syncCertTrustedTitle => 'Certifikátu se věří';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Zapomenout tento certifikát?';
  @override
  String get syncCertForgetBody =>
      'Tento cíl se znovu ověří proti úložišti certifikátů zařízení a '
      'samopodepsaný certifikát bude nutné potvrdit ještě jednou. Nic jiného '
      'se nemění.';
  @override
  String get syncCertForgetAction => 'Zapomenout';
  @override
  String get syncNowAction => 'Synchronizovat nyní';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adresa, uživatel a heslo';
  @override
  String get syncRetestTitle => 'Znovu otestovat server';
  @override
  String syncProbedAgo(String when) => 'Poslední test: $when';
  @override
  String get syncDisconnectTitle => 'Odpojit tuto knihovnu';
  @override
  String get syncDisconnectSubtitle => 'Soubory zůstanou tady i na serveru';
  @override
  String get syncDisconnectConfirmTitle => 'Odpojit synchronizaci?';
  @override
  String get syncDisconnectConfirmBody =>
      'Tato knihovna se na tomto zařízení přestane '
      'synchronizovat. Žádný soubor se nesmaže, tady ani na '
      'serveru. Pokud ji znovu připojíte, první synchronizace '
      'začne od začátku.';
  @override
  String get syncDisconnectConfirm => 'Odpojit';
  @override
  String get syncFirstTitle => 'První synchronizace';
  @override
  String get syncFirstIntro => 'Knihovna byla porovnána se složkou na serveru:';
  @override
  String get syncFirstUpload => 'K nahrání';
  @override
  String get syncFirstDownload => 'Ke stažení';
  @override
  String get syncFirstBoth => 'Na obou stranách';
  @override
  String get syncFirstBothHint => 'Stejné: bez přenosu. Rozdílné: k vyřešení';
  @override
  String get syncFirstNoDelete =>
      'První synchronizace nic nesmaže, tady ani na serveru.';
  @override
  String get syncStartAction => 'Spustit';
  @override
  String syncMassTrashTitle(int count) => count == 1
      ? 'Přesunout 1 soubor do koše?'
      : count >= 2 && count <= 4
      ? 'Přesunout $count soubory do koše?'
      : 'Přesunout $count souborů do koše?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Na serveru chybí $count z $total synchronizovaných '
      'souborů. Obvykle to znamená špatnou adresu, nepřipojený '
      'disk NAS nebo omylem vyprázdněnou složku.';
  @override
  String get syncMassTrashHint =>
      'Pokud jste je opravdu smazali na jiném zařízení, '
      'potvrďte: tady se přesunou do koše.';
  @override
  String get syncMassTrashConfirm => 'Přesunout do koše';
  @override
  String syncMassDeleteTitle(int count) => count == 1
      ? 'Smazat 1 soubor ze serveru?'
      : count >= 2 && count <= 4
      ? 'Smazat $count soubory ze serveru?'
      : 'Smazat $count souborů ze serveru?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Tady chybí $count z $total synchronizovaných souborů. '
      'Pokud jste je nesmazali, zrušte akci a zkontrolujte '
      'složku knihovny.';
  @override
  String get syncMassDeleteConfirm => 'Smazat ze serveru';
  @override
  String get syncStageConnecting => 'Připojování k serveru…';
  @override
  String get syncStageComparing => 'Porovnávání se serverem…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synchronizace · $done z $total';
  @override
  String get syncStatusWarnings => 'Synchronizováno s upozorněními';
  @override
  String syncConflictsHeader(int count) => 'Změněno tady i na serveru · $count';
  @override
  String get syncConflictHint => 'Žádná z obou verzí nebyla změněna';
  @override
  String get syncResolveAction => 'Vyřešit';
  @override
  String syncFailuresHeader(int count) => 'Nesynchronizováno · $count';
  @override
  String get syncFailuresHint => 'Zkusí se znovu při příští synchronizaci';
  @override
  String get syncAbortAuth => 'Server odmítl heslo';
  @override
  String get syncAbortMissingPassword => 'Není uloženo žádné heslo';
  @override
  String get syncAbortOffline => 'Server je nedostupný';
  @override
  String get syncAbortRemoteMissing => 'Složka na serveru už neexistuje';
  @override
  String get syncAbortUnsupported => 'Server už nefunguje jako WebDAV';
  @override
  String get syncAbortFailed => 'Synchronizace se nezdařila';
  @override
  String get syncAbortNotConfirmed => 'Synchronizace zrušena';
  @override
  String get syncAbortNothingTouched =>
      'Žádný soubor nebyl změněn. Vaše změny zůstanou tady až do '
      'příští úspěšné synchronizace.';
  @override
  String syncLastSuccess(String when) =>
      'Poslední úspěšná synchronizace: $when';
  @override
  String get syncNoSuccessYet => 'Zatím žádná úspěšná synchronizace';
  @override
  String get syncUpdatePasswordAction => 'Aktualizovat heslo';
  @override
  String get syncRetryAction => 'Zkusit znovu';
  @override
  String get syncOpenSettingsAction => 'Nastavení';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synchronizováno · 1 soubor smazaný jinde je v koši'
      : count >= 2 && count <= 4
      ? 'Synchronizováno · $count soubory smazané jinde jsou v koši'
      : 'Synchronizováno · $count souborů smazaných jinde je v koši';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synchronizováno · 1 konflikt k vyřešení'
      : count >= 2 && count <= 4
      ? 'Synchronizováno · $count konflikty k vyřešení'
      : 'Synchronizováno · $count konfliktů k vyřešení';
  @override
  String get syncShowAction => 'Zobrazit';
  @override
  String get syncConflictTitle => 'Vyřešit konflikt';
  @override
  String get syncConflictBinary =>
      'Nejde o textový soubor: vyberte, kterou kopii ponechat.';
  @override
  String get syncConflictKeepNote =>
      'Kopie, kterou neponecháte, zůstane v historii poznámky.';
  @override
  String get syncKeepLocal => 'Ponechat verzi z tohoto zařízení';
  @override
  String get syncKeepRemote => 'Ponechat verzi ze serveru';
  @override
  String get syncConflictLoadFailed => 'Obě verze se nepodařilo načíst';
  @override
  String get syncResolveFailed => 'Konflikt se nepodařilo vyřešit';
  @override
  String get syncResolved => 'Konflikt vyřešen';
  @override
  String get syncConflictMoved =>
      'Jedna z verzí se mezitím změnila: konflikt byl načten znovu, vyberte '
      'znovu.';
  @override
  String get syncSectionWhen => 'Kdy synchronizovat';
  @override
  String get syncAutoTitle => 'Automaticky';
  @override
  String get syncAutoSubtitle => 'Po úpravách, při otevření a v intervalech';
  @override
  String get syncIntervalTitle => 'Kontrolovat server každých';
  @override
  String get syncIntervalSubtitle => 'Jen když je aplikace otevřená';
  @override
  String get syncIntervalDialogBody =>
      'Abyste viděli změny provedené na jiných zařízeních, dokud je aplikace '
      'otevřená. S „Nikdy“ jen po úpravách a při otevření.';
  @override
  String syncIntervalMinutes(int count) => switch (count) {
    1 => '1 minuta',
    >= 2 && <= 4 => '$count minuty',
    _ => '$count minut',
  };
  @override
  String get syncIntervalNever => 'Nikdy';
  @override
  String get syncWifiOnlyTitle => 'Jen přes Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Na mobilních datech synchronizovat jen ručně';
  @override
  String syncPendingChanges(int count) => switch (count) {
    1 => '1 změna čeká',
    >= 2 && <= 4 => '$count změny čekají',
    _ => '$count změn čeká',
  };
  @override
  String syncRetryIn(String wait) => 'další pokus za $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Čeká se na Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Čeká se na připojení';
  @override
  String get syncMobileDataHint =>
      '„Synchronizovat nyní“ i tak použije mobilní data.';
  @override
  String get syncQueueKeptHint =>
      'Změny tu zůstanou, i když aplikaci zavřete, a odejdou samy, jakmile '
      'server odpoví.';
  @override
  String get syncAutoPaused => 'Automatická synchronizace pozastavena';
  @override
  String get syncPausedAuthHint =>
      'Pokračuje, jakmile aktualizujete heslo nebo synchronizujete ručně.';
  @override
  String get syncPausedServerHint =>
      'Pokračuje, jakmile opravíte adresu nebo synchronizujete ručně.';
  @override
  String get syncPausedConfirmHint =>
      '„Synchronizovat nyní“ ukáže, co by se odstranilo, a nejdřív se zeptá.';
  @override
  String get syncNeedsConfirmation => 'Čeká na vaše potvrzení';
  @override
  String get syncMergeIntro =>
      'Úpravy, které se nepřekrývají, jsou už sloučené; tam, kde se '
      'překrývají, vyberte, co ponechat.';
  @override
  String get syncMergeClean => 'Obě verze se sloučí samy: nic se nepřekrývá.';
  @override
  String get syncMergeNoBase =>
      'Chybí společná verze ke sloučení: všude, kde se obě kopie liší, '
      'vybíráte vy.';
  @override
  String syncMergeOverlap(int index, int total) => 'Překryv $index z $total';
  @override
  String get syncMergeFromLocal => 'Z tohoto zařízení';
  @override
  String get syncMergeFromRemote => 'Ze serveru';
  @override
  String get syncMergeRemovedLines => 'Odebrané řádky';
  @override
  String get syncMergeAbsentLines => 'Není v této kopii';
  @override
  String get syncMergeKeepLocal => 'Moje';
  @override
  String get syncMergeKeepRemote => 'Serveru';
  @override
  String get syncMergeKeepBoth => 'Obojí';
  @override
  String get syncMergeSave => 'Uložit sloučení';
  @override
  String get syncMergeKeepWhole => 'Nebo ponechat jednu celou kopii';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Přeskočit';
  @override
  String get welcomeNext => 'Další';
  @override
  String get welcomeBack => 'Zpět';
  @override
  String get welcomeStart => 'Začít psát';
  @override
  String get welcomeClose => 'Zavřít';
  @override
  String get welcomeNotesTitle => 'Tvoje poznámky jsou soubory';
  @override
  String get welcomeNotesBody =>
      'Jedna poznámka je jeden soubor .md ve složkách, které si vybereš. '
      'Žádný účet a žádný náš formát: zůstávají tvoje i bez Nimanu a '
      'synchronizují se s tvým serverem.';
  @override
  String get welcomeModesTitle => 'Piš, jak ti vyhovuje';
  @override
  String get welcomeModesBody =>
      'Vidíš poznámku naformátovanou už při psaní, nebo píšeš její '
      'Markdown. Pomocí [[ odkážeš na jinou poznámku; vzorce a diagramy '
      'se kreslí samy.';
  @override
  String get welcomeKindsTitle => 'Poznámka může být i něco víc';
  @override
  String get welcomeKindsBody =>
      'Nákupní seznam, tabule, balíček kartiček, prezentace. Mění se jen '
      'pohled: soubor zůstává poznámkou.';
  @override
  String get welcomeWorkTitle => 'Pusť se do něčeho velkého';
  @override
  String get welcomeWorkBody =>
      'Projekt drží pohromadě román, kurz, závěrečnou práci nebo '
      'software. Na tabuli rozmístíš poznámky a obrázky a propojíš je '
      'šipkami.';
  @override
  String get welcomeReadTitle => 'Čti a uč se';
  @override
  String get welcomeReadBody =>
      'PDF, knihy a komiksy se otevřou tam, kde tvé čtení skončilo. Co '
      'zvýrazníš, jde do poznámky a může se stát kartičkami k opakování.';
  @override
  String get welcomeDaysTitle => 'Měj přehled o svých dnech';
  @override
  String get welcomeDaysBody =>
      'Úkoly s termíny a připomínkami, jedna poznámka denně v deníku, '
      'události v kalendáři. Domů shromáždí, co dnes potřebuješ.';
  @override
  String get welcomeQuestionTitle => 'Psal jsi už někdy Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Tohle určuje jen, jak aplikace startuje. Jakýkoli editor '
      'můžeš kdykoli zapnout nebo vypnout v Nastavení → Editor.';
  @override
  String get welcomeAnswerNone => 'Nikdy';
  @override
  String get welcomeAnswerNoneHint =>
      'Živý editor, a zdroj Markdown se nenabízí, dokud ho '
      'nezapneš.';
  @override
  String get welcomeAnswerSome => 'Trochu';
  @override
  String get welcomeAnswerSomeHint =>
      'Živý editor otevírá poznámky; zdroj Markdown je o jeden '
      'přepínač dál.';
  @override
  String get welcomeAnswerFluent => 'Pořád';
  @override
  String get welcomeAnswerFluentHint =>
      'Zdroj Markdown, tak jak aplikace přichází.';
  @override
  String get welcomeTourOffer => 'Ukaž mi aplikaci';
  @override
  String get welcomeTourOfferNote =>
      'Prohlídka začne, jakmile je tvoje první knihovna otevřená, a '
      'ukazuje na skutečné ovládací prvky.';
  @override
  String get welcomeDeckCommand => 'Co Niman umí';
  @override
  String get welcomeTourCommand => 'Projít si aplikaci';
  @override
  String get tourDone => 'Hotovo';
  @override
  String get tourOfferTitle => 'Mám tě provést?';
  @override
  String get tourOfferBody =>
      'Několik kroků aplikací, které ukazují na skutečné ovládací '
      'prvky. Můžeš se zastavit u kteréhokoli kroku a později '
      'pokračovat z palety příkazů.';
  @override
  String get tourOfferYes => 'Ukaž mi';
  @override
  String get tourOfferNo => 'Teď ne';
  @override
  String get tourTreeTitle => 'Tvoje knihovna';
  @override
  String get tourTreeBody =>
      'Tohle je složka, kterou jsi vybral, složka po složce. '
      'Všechno, co uděláš se souborem mimo Nimana, se tu objeví, '
      'jakmile dorazí.';
  @override
  String get tourCreateTitle => 'Vytvoř poznámku';
  @override
  String get tourCreateBody =>
      'Poznámky, seznamy, hlasové poznámky, šablony, složky a rychlá '
      'poznámka začínají tady.';
  @override
  String get tourNoteTitle => 'Jedna poznámka naráz';
  @override
  String get tourNoteBody =>
      'Poznámka na obrazovce; ty, které jsi otevřel, zůstávají v '
      'kartách nad ní, a v širokém okně se vedle může otevřít druhý '
      'panel.';
  @override
  String get tourModesTitle => 'Tři způsoby psaní';
  @override
  String get tourModesBody =>
      'Piš zdroj Markdown, piš ho tak, jak se čte, nebo si ho '
      'přečti — tento přepínač je pro každou poznámku a nastavení '
      'knihovny rozhoduje, co se otevře.';
  @override
  String get tourToolbarTitle => 'Panel nástrojů';
  @override
  String get tourToolbarBody =>
      'Formátování na řádku, na kterém jsi, a stejné akce po '
      'kliknutí pravým tlačítkem. Každý prvek, který Niman čte, je '
      'v taháku.';
  @override
  String get tourCheatsheetTitle => 'Každý prvek, psaný vedle';
  @override
  String get tourCheatsheetBody =>
      'Tohle je tahák. Každý příklad se dá zkopírovat a Vložit ho '
      'vloží do poznámky, kterou máš otevřenou.';
  @override
  String get tourCheatsheetOpen => 'Otevřít ho';
  @override
  String get tourDockTitle => 'Osnova, štítky, historie';
  @override
  String get tourDockBody =>
      'Osnova poznámky, její štítky a její minulé verze, vedle. V '
      'telefonu nabídka poznámky otevře stejné tři.';
  @override
  String get tourLibraryTitle => 'Nabídka knihovny';
  @override
  String get tourLibraryBody =>
      'Tvoje knihovna je pojmenována na začátku lišty. Její nabídka '
      'otevře jinou knihovnu, ukáže synchronizaci, naimportuje složku a '
      'zavře tuto.';
  @override
  String get tourPlacesBody =>
      'Domů, Poznámky, K udělání, Deník, Knihy, Studium, Projekty a '
      'Statistiky, každé se svým názvem. Pravé kliknutí na jedno otevře '
      'jeho nabídku: otevřít ho vedle poznámek, nebo ho skrýt z lišty.';
  @override
  String get tourBarBody =>
      'Čtyři místa, která používáš nejvíc; vybírá je Nastavení → '
      'Navigace. Ostatní jsou pod Více.';
  @override
  String get tourColumnTitle => 'Sloupec pro každé místo';
  @override
  String get tourColumnBody =>
      'Vedle poznámek má každé místo svůj sloupec: strom Poznámek, '
      'pohledy K udělání, měsíc Deníku, police Knih, balíčky Studia. '
      'Stisknutí místa, na kterém jsi, ho ukáže nebo skryje.';
  @override
  String get tourSearchBody =>
      'Poznámky, úkoly, příkazy a nastavení v jednom hledání: piš, a '
      'skočíš na jedno z nich nebo ho spustíš.';
  @override
  String get tourCreatePhoneBody =>
      'Plus otevře list Nová: poznámku, úkol, událost, dnešní záznam '
      'deníku a další. Podržené udělá to, k čemu místo slouží.';
  @override
  String get tourMoreBody =>
      'Místa, která lišta vynechá, pak knihovna — přepnutí, '
      'synchronizace, import, koš — a Nastavení.';
  @override
  String get tourNotePhoneBody =>
      'Poznámka na obrazovce. Otevřené poznámky zůstávají otevřené: číslo '
      'v její liště otevře jejich seznam.';
  @override
  String welcomePageOf(int page, int of) => '$page z $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Zaškrtnout vnořená políčka';
  @override
  String get cascadeChecklistSubtitle =>
      'Zaškrtnutí políčka zaškrtne i ta vnořená pod ním. Odškrtnutí '
      'je nechá být.';
  @override
  String get linkPreviewTitle => 'Náhled odkazů';
  @override
  String get linkPreviewSubtitle =>
      'Najeďte myší na odkaz v zobrazení čtení, nebo v editoru podržte nad '
      'odkazem Ctrl (⌘ na Macu), a uvidíte poznámku, na kterou odkazuje, v '
      'malé kartě. Na dotykové obrazovce odkaz v zobrazení čtení dlouze '
      'stiskněte.';
  @override
  String get linkPreviewOpen => 'Otevřít';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Znovu sestavit index';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Mysleli jste $fix?';
  @override
  String get templateHintNoFix =>
      'Oprava se nenabízí — text zůstává tak, jak je napsán.';
  @override
  String get templateHintFixAction => 'Opravit';
  @override
  String get templateHintDismissAction => 'Zavřít';
  @override
  String templateProblems(int count) {
    if (count == 1) return '1 problém v této šabloně';
    if (count >= 2 && count <= 4) {
      return '$count problémy v této šabloně';
    }
    return '$count problémů v této šabloně';
  }
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Nadpisy v $named';
  @override
  String wikilinkBlocksIn(String named) => 'Bloky v $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Nadpisy v celé knihovně';
  @override
  String get wikilinkBlocksEverywhere => 'Bloky v celé knihovně';
  @override
  String wikilinkPlacesIn(String named) => 'Místa v $named';
  @override
  String get wikilinkThisNote => 'tato poznámka';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Žádný nadpis neodpovídá „$query“.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Žádný blok neodpovídá „$query“.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Žádná poznámka neodpovídá „$query“.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Žádný soubor neodpovídá „$query“.';
  @override
  String get wikilinkNoHeading => 'tato poznámka nemá nadpis s tímto názvem';
  @override
  String get wikilinkNoBlock => 'tato poznámka nemá blok s tímto ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'žádná poznámka v knihovně nemá takový nadpis';
  @override
  String get wikilinkNoBlockAnywhere =>
      'žádná poznámka v knihovně nemá blok s tímto ID';
  @override
  String get wikilinkNoNote => 'nic v knihovně nemá tento název ani alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Stránka se vybírá, nepojmenovává se ze seznamu: napište její číslo.';
  @override
  String get wikilinkFooterMove => 'přesunout';
  @override
  String get wikilinkFooterOr => 'nebo';
  @override
  String get wikilinkFooterInsert => 'vložit';
  @override
  String get wikilinkFooterClose => 'zavřít';
  @override
  String get suggesterPageHint => 'napište číslo';
  @override
  String get suggesterChapterHint => 'pojmenujte soubor v knize';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'otevřené složené závorky bez konce: nic tuto zástupnou hodnotu '
      'neuzavírá';
  @override
  String get templateProblemEmptyPlaceholder =>
      'prázdná zástupná hodnota: mezi závorkami není žádné jméno';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'neznámá zástupná hodnota „$name“';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name“ nemá štítek: na nic se neptá a zástupná hodnota zůstává stát';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name“ nemá název: nic nepočítá a zástupná hodnota zůstává stát';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name“ nepřijímá filtry: kurzor se neumístí a zástupná hodnota zůstává '
      'stát';
  @override
  String get templateProblemUnclosedQuote =>
      'neuzavřená uvozovka ve formátu data: vše za ní se čte jako běžný text';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'neznámý token data „$token“';
  @override
  String get templateProblemEmptyFilter =>
      'prázdný filtr: za „|“ není žádné jméno';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter“ posouvá datum: posun přijímají jen $formats, a jen před '
      'jakýmkoli jiným filtrem';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter“ není posun data: posun je počet a jednotka, jako „+7d“ nebo '
      '„-1w“';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter“ se přichytí k $units, ne k „$unit“';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter“ potřebuje číslo pro svou šířku, a „$argument“ číslo není';
  @override
  String templateProblemUnknownFilter(String name) => 'neznámý filtr „$name“';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Celá obrazovka';
  @override
  String get commandInsertDiagram => 'Vložit diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Všech $count druhů';

  @override
  String get diagramCommonKinds => 'Běžné druhy';

  @override
  String diagramOpensBuilder(String kind) => '$kind, otevře tvůrce';

  @override
  String diagramInsertsStarter(String kind) => '$kind, vloží šablonu';

  @override
  String get diagramKindFlowchart => 'Vývojový diagram';

  @override
  String get diagramHintFlowchart => 'Kroky a rozhodnutí';

  @override
  String get diagramKindSequence => 'Sekvenční';

  @override
  String get diagramHintSequence => 'Zprávy za sebou';

  @override
  String get diagramKindPie => 'Koláčový';

  @override
  String get diagramHintPie => 'Podíly celku';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Úkoly podle dat';

  @override
  String get diagramKindMindMap => 'Myšlenková mapa';

  @override
  String get diagramHintMindMap => 'Nápady kolem kořene';

  @override
  String get diagramKindTimeline => 'Časová osa';

  @override
  String get diagramHintTimeline => 'Události v pořadí';

  @override
  String get diagramKindClass => 'Třídy';

  @override
  String get diagramHintClass => 'Typy a vztahy';

  @override
  String get diagramKindState => 'Stavy';

  @override
  String get diagramHintState => 'Stavy a přechody';

  @override
  String get diagramKindEr => 'Entity a vztahy';

  @override
  String get diagramHintEr => 'Entity a vztahy';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Lidé a systémy';

  @override
  String get diagramKindRequirement => 'Požadavky';

  @override
  String get diagramHintRequirement => 'Potřeby a jejich plnění';

  @override
  String get diagramKindJourney => 'Cesta uživatele';

  @override
  String get diagramHintJourney => 'Jak úkol probíhal';

  @override
  String get diagramKindGitGraph => 'Graf Gitu';

  @override
  String get diagramHintGitGraph => 'Větve a commity';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Karty ve sloupcích';

  @override
  String get diagramKindQuadrant => 'Kvadrant';

  @override
  String get diagramHintQuadrant => 'Body na dvou osách';

  @override
  String get diagramKindXyChart => 'XY graf';

  @override
  String get diagramHintXyChart => 'Sloupce a čáry';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Toky mezi uzly';

  @override
  String get diagramKindBlock => 'Blok';

  @override
  String get diagramHintBlock => 'Bloky v mřížce';

  @override
  String get diagramKindPacket => 'Paket';

  @override
  String get diagramHintPacket => 'Pole podle bitů';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Křivky nad osami';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Strom jako plochy';

  @override
  String get diagramKindArchitecture => 'Architektura';

  @override
  String get diagramHintArchitecture => 'Služby a vazby';

  @override
  String get commandExpandSelection => 'Rozšířit výběr';

  @override
  String get commandShrinkSelection => 'Zúžit výběr';

  @override
  String get commandGoToHeading => 'Přejít na nadpis';

  @override
  String get commandGoToLine => 'Přejít na řádek';

  @override
  String get commandNextHeading => 'Další nadpis';

  @override
  String get commandPreviousHeading => 'Předchozí nadpis';

  @override
  String get commandToggleFold => 'Sbalit nebo rozbalit';

  @override
  String get commandFoldAll => 'Sbalit vše';

  @override
  String get commandUnfoldAll => 'Rozbalit vše';

  @override
  String goToLineHint(int line, int lines) =>
      'Řádek $line z $lines. Zadejte číslo řádku nebo řádek:sloupec.';

  @override
  String get commandInsertTemplate => 'Vložit šablonu';
  @override
  String get commandInsertColumns => 'Vložit sloupce';

  @override
  String get commandInsertEisenhower => 'Vložit Eisenhowerovu matici';

  @override
  String get eisenhowerMatrix => 'Eisenhowerova matice';

  @override
  String get commandInsertMindMap => 'Vložit myšlenkovou mapu';

  @override
  String get commandConvertListToMindMap =>
      'Převést seznam na myšlenkovou mapu';
  @override
  String get commandMoveLineUp => 'Přesunout řádek nahoru';
  @override
  String get commandMoveLineDown => 'Přesunout řádek dolů';
  @override
  String get commandDuplicateLineUp => 'Duplikovat řádek nahoru';
  @override
  String get commandDuplicateLineDown => 'Duplikovat řádek dolů';
  @override
  String get commandDeleteLine => 'Smazat řádek';
  @override
  String get commandInsertLineBelow => 'Vložit řádek pod';
  @override
  String get commandInsertLineAbove => 'Vložit řádek nad';
  @override
  String get commandSelectLine => 'Vybrat řádek';

  @override
  String get commandFormatTable => 'Formátovat tabulku';
  @override
  String get commandGoToMatchingBracket => 'Přejít na odpovídající závorku';
  @override
  String get commandToggleComment => 'Přepnout komentář';
  @override
  String get commandJoinLines => 'Spojit řádky';
  @override
  String get commandUpperCase => 'Převést na velká písmena';
  @override
  String get commandLowerCase => 'Převést na malá písmena';
  @override
  String get commandTitleCase => 'Převést na velká počáteční písmena';
  @override
  String get commandSortLinesAscending => 'Seřadit řádky vzestupně';
  @override
  String get commandSortLinesDescending => 'Seřadit řádky sestupně';
  @override
  String get toolMindMapSubtitle =>
      'Nahradí seznam na kurzoru myšlenkovou mapou';

  @override
  String get toolMindMapNeedsList => 'Kurzor není v seznamu';

  @override
  String get toolEisenhowerSubtitle => 'Mřížka naléhavých a důležitých úkolů';

  @override
  String get eisenhowerUrgent => 'Naléhavé';

  @override
  String get eisenhowerNotUrgent => 'Nenaléhavé';

  @override
  String get eisenhowerImportant => 'Důležité';

  @override
  String get eisenhowerNotImportant => 'Nedůležité';

  @override
  String get toolNeedsEditor => 'Poznámka není otevřená v editoru';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Rozpoznávání textu';

  @override
  String get ocrIntro =>
      'Přečte text naskenovaných PDF a obrázků do poznámky vedle '
      'nich. Vše běží na tomto zařízení: jádro a každý jazyk se '
      'stáhnou jednou, když jsou poprvé potřeba.';

  @override
  String get ocrEngineTitle => 'Jádro';

  @override
  String get ocrEngineSystem => 'Systémová knihovna';

  @override
  String get ocrEngineBundled => 'Součást aplikace';

  @override
  String get ocrEngineUnavailable =>
      'Pro toto zařízení není k dispozici žádné jádro';

  @override
  String get ocrEngineDeleteTitle => 'Smazat jádro?';

  @override
  String get ocrQualityTitle => 'Kvalita';

  @override
  String get ocrQualityFast => 'Rychlá';

  @override
  String get ocrQualityBest => 'Nejlepší';

  @override
  String get ocrQualityHint =>
      'Rychlá: 1–4 MB na jazyk, svižná na každém zařízení. '
      'Nejlepší: 10–15 MB na jazyk, lepší u obtížných skenů, '
      'dvakrát až třikrát pomalejší. Každá kvalita má vlastní '
      'jazyky.';

  @override
  String get ocrLanguageTitle => 'Výchozí jazyk';

  @override
  String get ocrAlsoTitle => 'Druhý jazyk';

  @override
  String get ocrAlsoSubtitle => 'Pro stránky, kde se mísí dva jazyky';

  @override
  String get ocrAlsoNone => 'Žádný';

  @override
  String ocrOnDevice(String size) => 'V tomto zařízení · $size';

  @override
  String get ocrOtherLanguages => 'Další jazyky';

  @override
  String ocrSearchLanguages(int count) => 'Hledat mezi $count jazyky';

  @override
  String get ocrLanguageDefault => 'Výchozí';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Smazat $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Uvolní se $size. Soubor se znovu stáhne, až ho rozpoznávání '
      'textu bude potřebovat.';

  @override
  String get ocrRecognizeAction => 'Rozpoznat text';

  @override
  String get ocrPagesTitle => 'Stránky';

  @override
  String ocrPagesAll(int count) => 'Všech $count';

  @override
  String ocrPagesThis(int page) => 'Tato stránka ($page)';

  @override
  String get ocrPagesFrom => 'Od';

  @override
  String get ocrPagesTo => 'do';

  @override
  String get ocrSavedAs => 'Uloží se jako';

  @override
  String get ocrSavedAsHint =>
      'Poznámka vedle souboru, jedna sekce na stránku. Hledání ji '
      'najde jako každou poznámku.';

  @override
  String get ocrPdfHasText =>
      'Toto PDF už obsahuje text: možná ho není třeba rozpoznávat.';

  @override
  String ocrNeedsDownload(String size) => 'Nejprve stažení $size';

  @override
  String get ocrNeedsDownloadHint => 'Jen jednou: pak funguje offline.';

  @override
  String get ocrDownloadAndRecognize => 'Stáhnout a rozpoznat';

  @override
  String ocrRecognizing(int page, int total) =>
      'Rozpoznávání s. $page z $total';

  @override
  String get ocrPreparing => 'Stahuje se, co rozpoznávání potřebuje…';

  @override
  String ocrRecognized(int words) => 'Text rozpoznán · slov: $words';

  @override
  String get ocrOpenText => 'Otevřít text';

  @override
  String get ocrFailed => 'Rozpoznávání textu selhalo';

  @override
  String get commandNeedOcrFile => 'Vyžaduje PDF nebo obrázek na obrazovce';

  @override
  String get ocrTextTitle => 'Text';

  @override
  String get ocrScanTitle => 'Sken';

  @override
  String get ocrOpenAsNote => 'Otevřít jako poznámku';

  @override
  String get ocrShowText => 'Zobrazit text';

  @override
  String get ocrHideText => 'Skrýt text';

  @override
  String get ocrCopyText => 'Kopírovat';
  @override
  String get ocrAreaTitle => 'Rozpoznaný text';
  @override
  String get ocrAreaAction => 'Text oblasti';
  @override
  String get ocrAreaNothing => 'Nebyl nalezen žádný text.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: řádky bez místa na skenu: $lines. Poznámky se tam '
      'vážou k celé stránce.';

  @override
  String ocrRecognizeAgain(int page) => 'Znovu rozpoznat s. $page';

  @override
  String get captureWebPage => 'Uložit webovou stránku';

  @override
  String get capturePageField => 'Stránka';

  @override
  String get captureFromClipboard => 'Převzato ze schránky.';

  @override
  String get captureInvalidUrl => 'Webová adresa začíná http:// nebo https://.';

  @override
  String get captureRead => 'Načíst';

  @override
  String get captureDownloading => 'Stahování…';

  @override
  String captureDownloaded(String size) => 'Staženo · $size';

  @override
  String captureFewWords(int words) => 'Nalezeno jen slov: $words';

  @override
  String get captureRunningBrowser => 'Stránka se spouští v prohlížeči…';

  @override
  String get captureBrowserPrivacy =>
      'Prohlížeč běží skrytě s vlastním profilem, který se poté smaže: váš '
      'prohlížeč a jeho přihlášení zůstanou nedotčené.';

  @override
  String get captureReadInBrowser => 'Načteno po spuštění stránky v prohlížeči';

  @override
  String get captureNoArticle =>
      'Článek nenalezen: poznámka si ponechá název, popis a odkaz.';

  @override
  String get captureTitleField => 'Název';

  @override
  String get captureFolderField => 'Složka';

  @override
  String get captureAddTag => 'Přidat štítek';

  @override
  String get capturePreview => 'Náhled';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Slov: $words · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Stáhnout obrázky ($count) do $folder/';

  @override
  String get captureRemoved => 'Odstraněno';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Skripty: $scripts, styly: $styles';

  @override
  String get captureRemovedMenu => 'Navigační nabídka';

  @override
  String get captureRemovedBanner => 'Lišta o cookies';

  @override
  String captureRemovedAround(int words) => 'Zbytek stránky · slov: $words';

  @override
  String get captureSaveNote => 'Uložit poznámku';

  @override
  String get captureSaving => 'Ukládání…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman tuto stránku nedokázal přečíst: text ukazuje až po přihlášení '
      'nebo skriptu, který nešlo spustit. [Otevřete odkaz](<$url>) a '
      'přečtěte si ji.';

  @override
  String get captureFailScheme => 'Uložit lze jen stránky http a https.';

  @override
  String get captureFailRedirects => 'Stránka přesměrovává příliš mnohokrát.';

  @override
  String get captureFailTimeout => 'Stránka neodpověděla včas.';

  @override
  String get captureFailTooLarge => 'Stránka je větší než 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Toto není webová stránka: soubor, PDF nebo obrázek.';

  @override
  String captureFailStatus(String code) => 'Web odpověděl chybou ($code).';

  @override
  String get captureFailNetwork =>
      'Stránka není dostupná: zkontrolujte připojení.';

  @override
  String get captureDropHint => 'Pusťte pro uložení této stránky';

  @override
  String get captureDropDetail => 'Otevře se s ní okno uložení.';

  @override
  String get captureSaveToNiman => 'Uložit do Niman';

  @override
  String get captureBackgroundHint =>
      'Vrátíte se do prohlížeče; oznámení dá vědět, až bude poznámka hotová.';

  @override
  String get captureAppendToNote => 'Připojit k poznámce';

  @override
  String get captureAppend => 'Připojit';

  @override
  String captureReadingHost(String host) => 'Načítá se $host…';

  @override
  String captureSavedTitle(String title) => 'Uloženo: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · slov: $words · obrázků: $images';

  @override
  String get captureSavedUnreadable => 'Uloženo bez článku';

  @override
  String captureUnreadableBody(String host) =>
      '$host nešlo přečíst: zůstal název, popis a odkaz';

  @override
  String captureQuoteAdded(String note) => 'Citát přidán do $note';

  @override
  String captureQuoteFrom(String title) => 'z „$title“';

  @override
  String captureFailedTitle(String host) => '$host nešlo uložit';

  @override
  String get captureShowFolder => 'Zobrazit složku';

  @override
  String get captureOpen => 'Otevřít';

  @override
  String get captureQuote => 'Citace';

  @override
  String captureNewNoteIn(String folder) => 'Nová poznámka v $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Stáhnout obrázky do $folder/';

  @override
  String get highlightAction => 'Zvýraznit';

  @override
  String get highlightMark => 'Zvýraznění';
  @override
  String get gatherHighlightsAction => 'Shromáždit zvýraznění';
  @override
  String get gatherHighlightsEmpty =>
      'Zatím není nic zvýrazněno ani opatřeno poznámkou.';
  @override
  String get gatherHighlightsKeep => 'Uložit do poznámky s anotacemi';
  @override
  String get gatherHighlightsKept => 'Uloženo do poznámky s anotacemi.';
  @override
  String get gatherHighlightsHeading => 'Zvýraznění';

  @override
  String get highlightRemove => 'Odebrat zvýraznění';

  @override
  String get highlightFailed => 'Zvýraznění se nepodařilo uložit';

  @override
  String get highlightYellow => 'Žlutá';

  @override
  String get highlightGreen => 'Zelená';

  @override
  String get highlightBlue => 'Modrá';

  @override
  String get highlightPink => 'Růžová';

  @override
  String get selectionListen => 'Poslouchat';

  @override
  String get highlightInYellow => 'Zvýraznit žlutě';

  @override
  String get highlightInGreen => 'Zvýraznit zeleně';

  @override
  String get highlightInBlue => 'Zvýraznit modře';

  @override
  String get highlightInPink => 'Zvýraznit růžově';

  @override
  String get otherApps => 'Další aplikace';

  @override
  String otherAppsCount(int count) => 'Překladače, asistenti, hledání · $count';

  @override
  String get otherAppsPinned => 'Připnuté';

  @override
  String get otherAppsAll => 'Všechny';

  @override
  String get otherAppsPinHint =>
      'Špendlík dá aplikaci na první list, nad „Další aplikace“.';

  @override
  String otherAppsFailed(String app) => 'Aplikace $app text nepřevzala';

  @override
  String get otherAppsBack => 'Zpět na Více';

  @override
  String get highlightCopy => 'Kopírovat';

  @override
  String get pasteAsMarkdown => 'Vložit jako Markdown';

  @override
  String get pastedAsTable => 'Vloženo jako tabulka';

  @override
  String get pastedAsLink => 'Vloženo jako odkaz';

  @override
  String get pasteAsText => 'Vložit jako text';

  @override
  String attachFailed(String name) => 'Soubor $name se nepodařilo připojit';

  @override
  String get pastedAsMarkdown => 'Vloženo jako Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Vloženo jako Markdown · s odkazem na $host';

  @override
  String get settingsAreaNavigation => 'Navigace';

  @override
  String get navigationIntro =>
      'Přetáhněte místo tam, kde ho chcete mít; skryté zůstává v paletě '
      'příkazů. Na počítači sloupec vlevo ukazuje všechna kromě skrytých, v '
      'tomto pořadí.';

  @override
  String get navigationScopeLibrary => 'Tato knihovna';

  @override
  String get navigationScopeDevice => 'Jen na tomto zařízení';

  @override
  String get tabMore => 'Více';
  @override
  String get navigationPhoneBar => 'Lišta telefonu';
  @override
  String get navigationSectionBar => 'V liště';
  @override
  String get navigationSectionMore => 'Pod „Více“';
  @override
  String get navigationSectionHidden => 'Skrytá';
  @override
  String get navigationNothingHidden => 'Nic není skryté';
  @override
  String get navigationMoveToBar => 'Přesunout do lišty';
  @override
  String get navigationMoveUnderMore => 'Přesunout pod „Více“';
  @override
  String get navigationBarFull =>
      'Do lišty se vejdou čtyři místa: nejdřív jedno vyjměte';
  @override
  String get navigationLastInBar => 'Jedno místo v liště vždy zůstává';
  @override
  String navigationNotInBar(String place) => '$place nemůže být v liště';
  @override
  String backToPlace(String place) => 'zpět na $place';
  @override
  String get morePlaces => 'Místa';
  @override
  String get moreImportConvert => 'Import a převod';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konfliktů';
  @override
  String get navigationAlwaysShown => 'Vždy zobrazeno';
  @override
  String get featuresTitle => 'Funkce';
  @override
  String get featureOffInFeatures => 'Vypnuto ve Funkcích';
  @override
  String get featureOffInLibrary => 'Vypnuto v této knihovně';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Vypnuto v této knihovně: $feature';
  @override
  String get featureNameSearch => 'Hledání';
  @override
  String get featureNameQuickNote => 'Rychlá poznámka';
  @override
  String get featureNameTemplates => 'Šablony';
  @override
  String get featureNameCapture => 'Ukládání webových stránek';
  @override
  String get featureNameTodo => 'Úkoly a připomínky';
  @override
  String get featureNameJournal => 'Deník';
  @override
  String get featureNameCalendar => 'Kalendář';
  @override
  String get featureNameLists => 'Seznamy';
  @override
  String get featureNameShopping => 'Nákupní seznamy';
  @override
  String get featureNameAudio => 'Hlasové poznámky';
  @override
  String get featureNameTranscription => 'Přepis';
  @override
  String get featureNameSlides => 'Prezentace';
  @override
  String get featureNameFlashcards => 'Kartičky a studium';
  @override
  String get featureNameReaders => 'Čtečky PDF, EPUB a komiksů';
  @override
  String get featureNameAnnotations => 'Anotace';
  @override
  String get featureNameOcr => 'Rozpoznávání textu';
  @override
  String get featureNameHome => 'Domů';
  @override
  String get featureNameWidgets => 'Widgety na ploše';
  @override
  String get featuresDescription =>
      'Co tato knihovna používá. Vypnutí z vašich souborů nic nesmaže.';
  @override
  String get featuresPresetLabel => 'Předvolba';
  @override
  String get featurePresetEverything => 'Vše';
  @override
  String get featurePresetWriting => 'Psaní';
  @override
  String get featurePresetNotesOnly => 'Jen poznámky';
  @override
  String get featurePresetTasks => 'Úkoly a deník';
  @override
  String get featurePresetCustom => 'Vlastní';
  @override
  String get featurePresetEverythingHint => 'celá aplikace';
  @override
  String get featurePresetWritingHint => 'poznámky, hledání, šablony, čtečky';
  @override
  String get featurePresetNotesOnlyHint => 'poznámky, hledání, odkazy';
  @override
  String get featurePresetTasksHint => 'úkoly, deník, kalendář, Domů';
  @override
  String get featuresSectionFinding => 'Hledání a psaní';
  @override
  String get featuresSectionPlanning => 'Plánování';
  @override
  String get featuresSectionKinds => 'Druhy poznámek';
  @override
  String get featuresSectionReading => 'Čtení';
  @override
  String get featuresSectionAround => 'Kolem aplikace';
  @override
  String featureNeeds(String feature) => 'Vyžaduje: $feature';
  @override
  String get featureAboutSearch => 'Najde slova ve všech poznámkách';
  @override
  String get featureAboutQuickNote => 'Jedna poznámka vždy po ruce';
  @override
  String get featureAboutTemplates =>
      'Nové poznámky, které už jsou předvyplněné';
  @override
  String get featureAboutCapture =>
      'Ukládá webové stránky a citace jako poznámky';
  @override
  String get featureAboutTodo => 'Věci k udělání v todo.txt, s připomínkami';
  @override
  String get featureAboutJournal => 'Jedna poznámka na den';
  @override
  String get featureAboutCalendar => 'Události v calendar.txt, s připomínkami';
  @override
  String get featureAboutLists => 'Poznámky s položkami k odškrtnutí';
  @override
  String get featureAboutShopping => 'Co koupit a kolik';
  @override
  String get featureAboutAudio => 'Hlasové nahrávky uložené v poznámce';
  @override
  String get featureAboutTranscription => 'Převádí hlasové nahrávky na text';
  @override
  String get featureAboutSlides => 'Poznámky zobrazené jako prezentace';
  @override
  String get featureAboutFlashcards =>
      'Kartičky s otázkou a odpovědí k učení nazpaměť';
  @override
  String get featureAboutKanban =>
      'Karty, které se s postupem práce přesouvají ze sloupce do sloupce';
  @override
  String get featureAboutReaders =>
      'Otevírá PDF, knihy a komiksy přímo v Nimanu';
  @override
  String get featureAboutAnnotations =>
      'Zvýraznění a komentáře k tomu, co čtete';
  @override
  String get featureAboutCatalogs => 'Hledá a stahuje knihy z online katalogů';
  @override
  String get featureAboutOcr => 'Přečte text na obrázcích a skenech';
  @override
  String get featureAboutHome =>
      'Úvodní stránka s dlaždicemi podle vašeho výběru';
  @override
  String get featureAboutWidgets => 'Vaše úkoly a poznámky na ploše telefonu';
  @override
  String get featureOffSearch => 'Vypnuto: žádná obrazovka ani příkazy hledání';
  @override
  String get featureOffQuickNote =>
      'Vypnuto: sdílený text jde místo toho do: Importovat';
  @override
  String get featureOffTemplates =>
      'Vypnuto: nové poznámky a zápisy deníku začínají ve výchozí podobě';
  @override
  String get featureOffCapture =>
      'Vypnuto: žádné ukládání stránek; odkazy zůstávají obyčejnými odkazy';
  @override
  String get featureOffTodo =>
      'Vypnuto: todo.txt zůstává obyčejným souborem; žádné připomínky';
  @override
  String get featureOffJournal =>
      'Vypnuto: zápisy zůstávají obyčejnými poznámkami';
  @override
  String get featureOffCalendar =>
      'Vypnuto: calendar.txt zůstává obyčejným souborem; žádné připomínky '
      'událostí';
  @override
  String get featureOffKind => 'Vypnuto: otevírají se jako obyčejné poznámky';
  @override
  String get featureOffTranscription =>
      'Vypnuto: žádná akce přepisu; hlasové poznámky lze dál nahrávat a '
      'přehrávat';
  @override
  String get featureOffReaders => 'Vypnuto: otevírají se v systémové aplikaci';
  @override
  String get featureOffAnnotations =>
      'Vypnuto: žádná zvýraznění ani značky; už vytvořené poznámky zůstávají';
  @override
  String get featureOffOcr =>
      'Vypnuto: žádné skenování; už přečtený text zůstává';
  @override
  String get featureOffHome => 'Vypnuto: žádná obrazovka ani dlaždice Domů';
  @override
  String get featureOffWidgets => 'Vypnuto: widgety ukazují, že je to vypnuté';
  @override
  String get featuresIntroTitle => 'Vyberte, co tato knihovna používá';
  @override
  String get featuresIntroBody =>
      'Niman vám nyní umožňuje vybrat, co tato knihovna používá. Vše je '
      'zapnuté; vypněte, co nepotřebujete. Později to můžete změnit v: '
      'Nastavení → Funkce.';
  @override
  String get featuresIntroDone => 'Hotovo';
  @override
  String get featuresCreatedTitle => 'K čemu je tato knihovna?';
  @override
  String get featuresCreatedBody =>
      'Vyberte začátek. Nastaví jen přepínače níže; kterýkoli z nich můžete '
      'změnit, hned nebo později v: Nastavení → Funkce.';
  @override
  String get featuresShowIntroTitle => 'Zobrazit tento úvod znovu';
  @override
  String get featuresShowIntroBody =>
      'Karta, která vysvětluje tuto obrazovku. Nemění žádný přepínač.';
  @override
  String get featuresShowIntroAction => 'Zobrazit';
  @override
  String featuresRemindersCancelled(int count) => 'Zrušené připomínky: $count';
  @override
  String get navigationStart => 'Otevírá se na';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden je skryto: aplikace se otevírá na $start.';

  @override
  String get newSlidesTitle => 'Nová prezentace';

  @override
  String get newSlidesDefault => 'Moje prezentace';

  @override
  String get showSlidesTooltip => 'Zobrazit snímky';

  @override
  String get slidesPresent => 'Prezentovat';

  @override
  String get slidesPresenterView => 'Zobrazení přednášejícího';

  @override
  String get slidesMarkdownPreview => 'Náhled Markdownu';

  @override
  String get slidesExportPdf => 'Exportovat snímky jako PDF';

  @override
  String get slidesSpeakerNotes => 'Poznámky přednášejícího';

  @override
  String get slidesOverview => 'Přehled';

  @override
  String get slidesNotes => 'Poznámky';

  @override
  String get slidesExit => 'Ukončit';

  @override
  String get slidesPrevious => 'Předchozí';

  @override
  String get slidesNext => 'Další';

  @override
  String get slidesNow => 'Teď';

  @override
  String get slidesElapsed => 'Uplynulo';

  @override
  String get slidesSlideOnly => 'Jen snímek';

  @override
  String get slidesPause => 'Pozastavit';

  @override
  String get slidesRestart => 'Začít znovu';

  @override
  String get slidesSwipeToExit => 'Přejetím dolů ukončíte';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Vyžaduje otevřenou prezentaci';

  @override
  String get slidesTemplateSecond => 'Druhý snímek';

  @override
  String get slidesTemplatePoint => 'Bod';

  @override
  String get slidesTemplateNote => 'co tu říct — vidíte to jen vy.';

  @override
  String get tabHome => 'Domů';

  @override
  String get homeTileActions => 'Akce';

  @override
  String get homeTileJournalToday => 'Dnešní deník';

  @override
  String get homeTileTasksDue => 'Úkoly k termínu';

  @override
  String get homeTileRecent => 'Nedávno upravené';
  @override
  String get homeTileContinueReading => 'Pokračovat ve čtení';

  @override
  String get homeTilePinned => 'Připnuté';

  @override
  String get homeTileJournalCalendar => 'Kalendář deníku';

  @override
  String get homeTileTopTags => 'Nejčastější štítky';

  @override
  String get homeTileRandomNote => 'Náhodná poznámka';

  @override
  String get homeTileSearch => 'Uložené hledání';

  @override
  String get homeJournalEmpty => 'Dnes ještě nic nenapsáno.';

  @override
  String get homeJournalWrite => 'Napsat dnešní záznam';

  @override
  String get homeTasksEmpty => 'Žádné otevřené úkoly.';
  @override
  String get homeTileEventsToday => 'Dnešní události';
  @override
  String get homeEventsEmpty => 'Dnes žádné události';

  @override
  String get homeNotesEmpty => 'Zatím žádné poznámky.';
  @override
  String get homeReadingEmpty =>
      'Zatím nebyla načata žádná kniha, komiks ani PDF.';

  @override
  String get homePinnedEmpty => 'Připněte poznámku a objeví se zde.';

  @override
  String get homeTagsEmpty => 'Zatím žádné štítky.';

  @override
  String get homeSearchEmpty => 'Nic neodpovídá.';

  @override
  String get homeSearchNoQuery => 'Zatím žádný dotaz.';

  @override
  String get homeRandomAnother => 'Jiná';

  @override
  String get homeEdit => 'Upravit domovskou stránku';

  @override
  String get homeEditDone => 'Hotovo';

  @override
  String get homeReset => 'Obnovit';

  @override
  String get homeResetTitle => 'Obnovit domovskou stránku?';

  @override
  String get homeResetBody =>
      'Všechny dlaždice se vrátí na výchozí domovskou stránku.';

  @override
  String get homeUseLibraryTitle => 'Použít domovskou stránku knihovny?';

  @override
  String get homeUseLibraryBody =>
      'Vlastní domovská stránka tohoto zařízení se zahodí a znovu se zobrazí '
      'ta z knihovny.';

  @override
  String get homeUseLibraryConfirm => 'Zahodit';

  @override
  String get homeAddTiles => 'Přidat dlaždice';

  @override
  String get homeHiddenTiles => 'Skryté';

  @override
  String get homeTileOnHome => 'Na domovské stránce';

  @override
  String get homeTileHide => 'Skrýt';

  @override
  String get homeTileShow => 'Zobrazit';

  @override
  String get homeTileMove => 'Přesunout a změnit velikost';

  @override
  String get homeMoveLeft => 'Posunout doleva';

  @override
  String get homeMoveRight => 'Posunout doprava';

  @override
  String get homeMoveUp => 'Posunout nahoru';

  @override
  String get homeMoveDown => 'Posunout dolů';

  @override
  String get homeWider => 'Širší';

  @override
  String get homeNarrower => 'Užší';

  @override
  String get homeTaller => 'Vyšší';

  @override
  String get homeShorter => 'Nižší';

  @override
  String get homeTileSettings => 'Nastavení dlaždice';

  @override
  String get homeSearchName => 'Název';

  @override
  String get homeSearchQuery => 'Dotaz';

  @override
  String get homeSearchQueryHint => 'Slova, nebo klíč = hodnota';

  @override
  String get homeGridHint =>
      'Přetažením dlaždici přesunete, tažením za roh změníte její velikost.';

  @override
  String get homeColumnHint =>
      'Podržte dlaždici a tažením ji přesuňte. Tažením za roh změníte její '
      'velikost.';

  @override
  String get homeActionAdd => 'Přidat akci';

  @override
  String get homeActionAsk => 'Zeptat se';

  @override
  String get homeActionAskHint => 'Zeptá se při stisknutí tlačítka';

  @override
  String get homeActionCaptureFolder => 'Složka pro záchyty';

  @override
  String get homeActionDefaultFolder => 'Kam patří nové poznámky';

  @override
  String get homeActionContext => 'Kontext';

  @override
  String get homeActionEdit => 'Upravit akci';

  @override
  String get homeActionFieldAdd => 'Přidat pole';

  @override
  String get homeActionFieldKey => 'Klíč frontmatteru';

  @override
  String get homeActionFields => 'Pole';

  @override
  String get homeActionFixed => 'Pevné';

  @override
  String get homeActionFixedHint => 'Text nebo {{date}}';

  @override
  String get homeActionFolder => 'Složka';

  @override
  String get homeActionIcon => 'Ikona';

  @override
  String get homeActionKind => 'Dělá';

  @override
  String get homeActionKindOpenNote => 'Otevřít poznámku';

  @override
  String get homeActionLabel => 'Popisek';

  @override
  String get homeActionNoNote => 'Není vybrána žádná poznámka';

  @override
  String get homeActionNote => 'Poznámka';

  @override
  String get homeActionNoTemplate => 'Žádná: prázdná poznámka';

  @override
  String get homeActionNoteName => 'Název';

  @override
  String get homeActionOpenAfter => 'Po vytvoření otevřít';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Šablona';

  @override
  String homeActionMissing(String path) => '$path už v knihovně není';

  @override
  String get flashcardsName => 'Kartičky';
  @override
  String get newFlashcardsTitle => 'Nové kartičky';
  @override
  String get newFlashcardsDefault => 'Moje kartičky';
  @override
  String get showFlashcardsTooltip => 'Zobrazit kartičky';
  @override
  String get flashcardsNoCategory => 'Bez kategorie';
  @override
  String flashcardsDueCount(int count) => 'K opakování: $count';
  @override
  String flashcardsNewCount(int count) => 'Nové: $count';
  @override
  String flashcardsCardCount(int count) => 'Kartiček: $count';
  @override
  String flashcardsStudyCount(int count) => 'Studovat: $count';
  @override
  String flashcardsStudyCards(int count) => 'Studovat kartiček: $count';
  @override
  String get flashcardsStudyDeck => 'Studovat tento balíček';
  @override
  String get flashcardsAddCard => 'Přidat kartičku';
  @override
  String get flashcardsQuestion => 'Otázka';
  @override
  String get flashcardsAnswer => 'Odpověď';
  @override
  String get flashcardsNextColumn => 'Další';
  @override
  String get flashcardsDue => 'K opakování';
  @override
  String get flashcardsNew => 'Nová';
  @override
  String flashcardsInDays(int count) => count == 1 ? 'za 1 den' : 'za $count d';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'za 1 měsíc' : 'za $count měs.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'za 1 rok' : 'za $count r.';
  @override
  String get flashcardsRepeated => 'Opakovaná';
  @override
  String get flashcardsRepeatedTip =>
      'Tato otázka je v balíčku více než jednou';
  @override
  String get flashcardsEmpty => 'Zatím žádné kartičky';
  @override
  String get flashcardsEditCard => 'Upravit kartičku';
  @override
  String get highlightCardsAction => 'Vytvořit kartu';
  @override
  String get highlightCardsCommand =>
      'Vytvořit karty ze zvýraznění v této knize…';
  @override
  String get highlightCardsTitle => 'Karty ze zvýraznění';
  @override
  String get highlightCardsCategory => 'Kategorie balíčku';
  @override
  String get highlightCardsExisting => 'Existující balíček…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Vytvořeno karet: $made · už tam byly: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Tato poznámka není balíček karet';
  @override
  String get highlightCardsNone => 'Žádné zvýraznění pro karty';
  @override
  String get flashcardsSuspend => 'Pozastavit kartu';
  @override
  String get flashcardsResume => 'Obnovit kartu';
  @override
  String get flashcardsBury => 'Odložit do zítřka';
  @override
  String get flashcardsSuspended => 'Pozastavena';
  @override
  String get flashcardsBuried => 'Odložena';
  @override
  String get flashcardsLeech => 'Obtížná';
  @override
  String get flashcardsSentence => 'Věta';
  @override
  String get flashcardsEditNote =>
      'Pokrok se zachová, dokud se otázka nezmění. Niman tuto kartičku '
      'v poznámce přepíše.';
  @override
  String flashcardsKindRows(int count) => 'Řádků tabulky: $count';
  @override
  String flashcardsKindLines(int count) => 'Řádků „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Doplňovaček: $count';
  @override
  String get flashcardsEditMarkdown => 'Upravit jako Markdown';
  @override
  String get flashcardsColumnsTitle => 'Sloupce otázky a odpovědi';
  @override
  String get flashcardsQuestionColumn => 'Sloupec otázky';
  @override
  String get flashcardsAnswerColumn => 'Sloupec odpovědi';
  @override
  String get flashcardsColumnsNone =>
      'Žádná tabulka v této poznámce nemá víc než dva sloupce.';
  @override
  String get flashcardsResetAction => 'Vynulovat opakování tohoto balíčku';
  @override
  String get flashcardsResetTitle => 'Vynulovat opakování?';
  @override
  String get flashcardsResetBody =>
      'Každá kartička v balíčku bude zase nová. Poznámka se nezmění.';
  @override
  String get flashcardsResetConfirm => 'Vynulovat';
  @override
  String get commandNeedFlashcardNote =>
      'Vyžaduje otevřenou poznámku s kartičkami';

  @override
  String get flashcardsCardsLabel => 'Kartičky';
  @override
  String get flashcardsShowAnswer => 'Zobrazit odpověď';
  @override
  String get flashcardsGradeAgain => 'Znovu';
  @override
  String get flashcardsGradeHard => 'Těžké';
  @override
  String get flashcardsGradeGood => 'Dobré';
  @override
  String get flashcardsGradeEasy => 'Snadné';
  @override
  String get flashcardsToday => 'dnes';
  @override
  String get flashcardsTomorrow => 'zítra';
  @override
  String flashcardsReviewTitle(String deck) => 'Studium · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Znovu: $count';
  @override
  String get flashcardsDoneToday => 'Pro dnešek hotovo';
  @override
  String flashcardsReviewedCount(int count) => 'Zopakováno: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Další: $when';
  @override
  String get flashcardsNothingScheduled => 'Žádné naplánované karty';
  @override
  String get flashcardsNextDeck => 'Další balíček';
  @override
  String get flashcardsBackToDeck => 'Zpět na balíček';
  @override
  String get flashcardsEndReview => 'Ukončit opakování';
  @override
  String get tabStudy => 'Studium';
  @override
  String get studyEmpty => 'Zatím žádné balíčky';
  @override
  String get studyEmptyHint => 'Poznámka s type: flashcard je balíček karet.';
  @override
  String get studyStatsTitle => 'Statistiky';
  @override
  String get studyStatsForecast => 'K opakování v příštích 14 dnech';
  @override
  String get studyStatsReviewed =>
      'Karty naposledy opakované za posledních 14 dní';
  @override
  String studyStatsRetention(int percent) => 'Zapamatováno: $percent%';
  @override
  String studyStatsStreak(int days) => 'Série ve dnech: $days';
  @override
  String get studyStatsToday => 'Dnes';
  @override
  String get statisticsWeek => 'Týden';
  @override
  String get statisticsMonth => 'Měsíc';
  @override
  String get statisticsYear => 'Rok';
  @override
  String get statisticsTasks => 'Splněné úkoly';
  @override
  String get statisticsJournal => 'Dny v deníku';
  @override
  String get statisticsBooks => 'Dočtené knihy';
  @override
  String get statisticsReading => 'Čas čtení';
  @override
  String get statisticsStudy => 'Čas studia';
  @override
  String get statisticsCards => 'Zopakované karty';
  @override
  String get statisticsWords => 'Napsaná slova';
  @override
  String get statisticsNotes => 'Vytvořené poznámky';
  @override
  String statisticsSince(String date) => 'od $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Úkoly, dny v deníku a dočtené knihy se počítají z vašich '
      'souborů, kam až sahají.';
  @override
  String get statisticsFromRecord =>
      'Ostatní čísla se počítají ode dne, kdy bylo zaznamenávání '
      'zapnuto.';
  @override
  String get statisticsNothing => 'V tento den nic';
  @override
  String statisticsActiveDays(int days) => 'Aktivní dny: $days';
  @override
  String get statisticsLess => 'Méně';
  @override
  String get statisticsMore => 'Více';
  @override
  String get statisticsRecorded => 'Co se zaznamenává';
  @override
  String get statisticsAskTitle =>
      'Zaznamenávat vaši aktivitu v této knihovně?';
  @override
  String get statisticsAskBody =>
      'Niman už úkoly, dny v deníku a dočtené knihy počítá z vašich '
      'souborů. Toto může počítat až od teď:';
  @override
  String get statisticsReadingHint =>
      'Minuty denně, v knihách, PDF a komiksech';
  @override
  String get statisticsStudyHint => 'Minuty a karty denně';
  @override
  String get statisticsWordsHint =>
      'Napsaná slova a vytvořené poznámky denně, za všechny poznámky';
  @override
  String get statisticsAskPrivacy =>
      'Uchovávají se jen denní součty, ve složce knihovny: žádné '
      'názvy, žádný text. Synchronizují se s knihovnou. Ve sdílené '
      'knihovně jsou to součty všech dohromady, beze jmen.';
  @override
  String get statisticsRecord => 'Zaznamenávat';
  @override
  String get statisticsPrevious => 'Předchozí období';
  @override
  String get statisticsNext => 'Další období';
  @override
  String get homeTileActivity => 'Aktivita';
  @override
  String get statisticsThisWeek => 'Tento týden';
  @override
  String get studyStatsRecorded => 'Karty opakované za posledních 14 dní';
  @override
  String get statisticsGoals => 'Cíle';
  @override
  String get statisticsGoalsHint =>
      'Zobrazují se na stránce Statistiky a na dlaždici Aktivita. Bez oznámení';
  @override
  String get statisticsGoalBooks => 'Knih za rok';
  @override
  String get statisticsGoalMinutes => 'Minut čtení denně';
  @override
  String statisticsBooksIn(String year) => 'Knihy v roce $year';
  @override
  String get statisticsReadToday => 'Čtení dnes';
  @override
  String statisticsOf(String done, String goal) => '$done z $goal';
  @override
  String get statisticsGoalNeedsReading => 'Vyžaduje zaznamenávání času čtení';
  @override
  String get featureAboutStatistics =>
      'Splněné úkoly, dny v deníku, dočtené knihy a čas a slova, která '
      'necháte počítat';
  @override
  String get featureOffStatistics =>
      'Vypnuto: žádná stránka a nic se nezaznamenává. Co bylo '
      'zaznamenáno, zůstává';
  @override
  String get settingsWordsStatistics =>
      'aktivita, sledování, čas čtení, slova, soukromí';
  @override
  String get settingsNewCardsPerDay => 'Nových karet denně';
  @override
  String get settingsNewCardsPerDayHint =>
      'Na balíček. 0 nezobrazí žádné nové karty.';
  @override
  String get settingsSuspendLeeches => 'Pozastavovat obtížné kartičky';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Kartička, kterou jste $lapses× zapomněli, se přestane objevovat.';
  @override
  String get settingsStudyStartOver => 'Začít znovu';
  @override
  String get settingsResetAllReviews => 'Vynulovat všechna opakování';
  @override
  String get resetAllReviewsTitle => 'Vynulovat všechna opakování?';
  @override
  String get resetAllReviewsBody =>
      'Každá karta každého balíčku bude znovu nová. Žádná poznámka se nezmění.';
  @override
  String get makeFlashcardsTitle => 'Vytvořit kartičky';
  @override
  String get makeFlashcardsDeck => 'Balíček';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorie oddělené /. Prázdné: Bez kategorie.';
  @override
  String get makeFlashcardsWrites => 'Zapíše se do frontmatteru';
  @override
  String makeFlashcardsAction(int count) => 'Vytvořit kartiček: $count';
  @override
  String get makeFlashcardsNone =>
      'Tato poznámka nemá tabulku, řádek :: ani zvýraznění, z nichž by '
      'vznikly kartičky.';
  @override
  String get commandNeedPlainNote => 'Vyžaduje otevřenou poznámku bez typu';
  @override
  String get commandNeedEditorOpen => 'Vyžaduje poznámku otevřenou v editoru';
  @override
  String get studyNothingToday => 'Dnes není co studovat';
  @override
  String get featureNameKanban => 'Kanban tabule';
  @override
  String get newKanbanHere => 'Nová kanban tabule zde';
  @override
  String get newKanbanTitle => 'Nová kanban tabule';
  @override
  String get newKanbanDefault => 'Moje tabule';
  @override
  String get featureNameWhiteboards => 'Tabule';
  @override
  String get featureAboutWhiteboards => 'Volná plocha karet a šipek';
  @override
  String get featureNameProjects => 'Projekty';
  @override
  String get featureAboutProjects =>
      'Romány a jiná práce s vlastními druhy poznámek';
  @override
  String get novelType => 'Román';
  @override
  String get novelManuscript => 'Rukopis';
  @override
  String get novelScenes => 'Scény';
  @override
  String get novelCharacters => 'Postavy';
  @override
  String get novelWorld => 'Svět';
  @override
  String get novelScene => 'Scéna';
  @override
  String get novelCharacter => 'Postava';
  @override
  String get novelPlace => 'Místo';
  @override
  String get novelEvent => 'Událost';
  @override
  String get newProjectTitle => 'Nový projekt';
  @override
  String get projectMakeFolder => 'Udělat z této složky projekt';
  @override
  String get projectFolderTaken => 'Něco s tímto názvem tu už je';
  @override
  String get projectTypeEmpty => 'Prázdný';
  @override
  String get projectTypeEmptyAbout => 'Poznámka projektu a nic jiného';
  @override
  String get projectTypeNovelAbout =>
      'Scény, postavy, místa, události a rukopis';
  @override
  String get courseType => 'Kurz';
  @override
  String get projectTypeCourseAbout => 'Lekce, úkoly, témata a materiály';
  @override
  String get researchType => 'Výzkum';
  @override
  String get projectTypeResearchAbout =>
      'Otázky, zdroje, experimenty a koncepty';
  @override
  String get thesisType => 'Závěrečná práce';
  @override
  String get projectTypeThesisAbout => 'Otázky, zdroje, experimenty a rukopis';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout => 'Rozhodnutí, verze, práce a problémy';
  @override
  String get softwareBody => 'Co program dělá, a pro koho.';
  @override
  String get softwareDecision => 'Rozhodnutí';
  @override
  String get softwareDecisions => 'Všechna rozhodnutí';
  @override
  String get softwareVersions => 'Verze';
  @override
  String get softwareWork => 'Práce';
  @override
  String get softwareWorks => 'Všechny práce';
  @override
  String get softwareProblem => 'Problém';
  @override
  String get softwareProblems => 'Problémy';
  @override
  String get softwareTaken => 'Přijato dne';
  @override
  String get softwareWhy => 'Proč';
  @override
  String get softwareProposed => 'Navržené';
  @override
  String get softwareInForce => 'Platné';
  @override
  String get softwareSuperseded => 'Překonané';
  @override
  String get softwareReplaces => 'Nahrazuje';
  @override
  String get softwareReleaseDay => 'Den vydání';
  @override
  String get softwarePlanned => 'Plánovaná';
  @override
  String get softwareReleased => 'Vydaná';
  @override
  String get softwareSeverity => 'Závažnost';
  @override
  String get softwareSevere => 'Závažný';
  @override
  String get softwareMedium => 'Střední';
  @override
  String get softwareMinor => 'Drobný';
  @override
  String get softwareOpen => 'Otevřený';
  @override
  String get softwareSolved => 'Vyřešený';
  @override
  String get softwareRejected => 'Zamítnuté možnosti';
  @override
  String get softwareNews => 'Novinky';
  @override
  String get softwareRepeat => 'Jak to zopakovat';
  @override
  String get softwareCause => 'Příčina';
  @override
  String get softwareOpenProblems => 'Otevřené problémy';
  @override
  String get softwareDecided => 'Platná rozhodnutí';
  @override
  String get softwareUnexplained => 'Rozhodnutí bez důvodu';
  @override
  String get researchBody => 'Co chceš zjistit, a proč.';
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
  String get researchOpen => 'Otevřená';
  @override
  String get researchPartly => 'Zčásti';
  @override
  String get researchSettled => 'Vyřešená';
  @override
  String get researchAnswer => 'Dosavadní odpověď';
  @override
  String get researchAgainst => 'Odporuje';
  @override
  String get researchToRead => 'K přečtení';
  @override
  String get researchRead => 'Přečtený';
  @override
  String get researchStart => 'Začátek';
  @override
  String get researchEnd => 'Konec';
  @override
  String get researchToPrepare => 'K přípravě';
  @override
  String get researchConcluded => 'Uzavřený';
  @override
  String get researchResult => 'Výsledek';
  @override
  String get researchCited => 'Citované zdroje';
  @override
  String get researchToWrite => 'K napsání';
  @override
  String get researchWriting => 'Píše se';
  @override
  String get researchRevising => 'V revizi';
  @override
  String get researchFinished => 'Hotový';
  @override
  String get researchMethod => 'Metoda';
  @override
  String get researchObservations => 'Pozorování';
  @override
  String get researchUnderWay => 'Probíhající experimenty';
  @override
  String get researchOpposing => 'Odporující zdroje';
  @override
  String get researchUnasked => 'Experimenty bez otázky';
  @override
  String get courseBody => 'O čem kurz je.';
  @override
  String get courseProgress => 'Postup';
  @override
  String get courseNext => 'Nejbližší úkoly';
  @override
  String get courseReview => 'K zopakování';
  @override
  String get courseLesson => 'Lekce';
  @override
  String get courseLessons => 'Všechny lekce';
  @override
  String get courseAssignment => 'Úkol';
  @override
  String get courseAssignments => 'Úkoly';
  @override
  String get courseTopic => 'Téma';
  @override
  String get courseTopics => 'Témata';
  @override
  String get courseMaterial => 'Materiál';
  @override
  String get courseMaterials => 'Materiály';
  @override
  String get courseDue => 'Termín';
  @override
  String get courseToAttend => 'Čeká';
  @override
  String get courseAttended => 'Absolvovaná';
  @override
  String get courseReviewed => 'Zopakovaná';
  @override
  String get courseDoing => 'Rozpracovaný';
  @override
  String get courseHandedIn => 'Odevzdaný';
  @override
  String get courseGrade => 'Známka';
  @override
  String get courseUnderstood => 'Pochopeno';
  @override
  String get courseNo => 'Ne';
  @override
  String get coursePartly => 'Zčásti';
  @override
  String get courseYes => 'Ano';
  @override
  String get courseNeeds => 'Nejdřív je třeba';
  @override
  String get projectTypeOwnAbout => 'Z vašich šablon';
  @override
  String get projectWillCreate => 'Vytvoří se';
  @override
  String projectWordsOf(int words, int goal) => '$words z $goal slov';
  @override
  String get projectsEmpty => 'Zatím žádné projekty';
  @override
  String get projectsEmptyHint =>
      'Projekt drží pohromadě poznámky jedné práce: román s jeho scénami, '
      'postavami a místy';
  @override
  String get projectsFolderTitle => 'Složka projektů';
  @override
  String get projectsFolderSubtitle => 'Nové projekty';
  @override
  String sheetNoTemplate(String kind) =>
      'Typ projektu nemá šablonu pro „$kind“';
  @override
  String get sheetBrokenTemplate =>
      'Pole tohoto druhu poznámky nelze z její šablony přečíst';
  @override
  String get sheetOpenTemplate => 'Otevřít šablonu';
  @override
  String get manuscriptColumns => 'Sloupce';
  @override
  String get manuscriptList => 'Seznam';
  @override
  String get manuscriptOrder => 'Řadit podle';
  @override
  String get manuscriptGroup => 'Seskupit podle';
  @override
  String get manuscriptNoGroup => 'Bez skupin';
  @override
  String get manuscriptChapter => 'Kapitola';
  @override
  String get manuscriptWords => 'Slova';
  @override
  String get manuscriptAddChapter => 'Přidat kapitolu';
  @override
  String get manuscriptChapterHint => 'Název kapitoly';
  @override
  String get manuscriptDeleteChapter => 'Smazat kapitolu';
  @override
  String get manuscriptTakeOut => 'Vyjmout z knihy';
  @override
  String get manuscriptNotPlaced => 'Nezařazené';
  @override
  String get manuscriptNotPlacedAbout =>
      'Poznámky projektu, které žádná kapitola neuvádí';
  @override
  String get showManuscriptTooltip => 'Zobrazit rukopis';
  @override
  String get whiteboardFromProject => 'Z projektu';
  @override
  String get whiteboardOnlyAbsent => 'Jen to, co tu není';
  @override
  String get whiteboardTurnInto => 'Změnit na';
  @override
  String get whiteboardPlainNote => 'Obyčejná poznámka';
  @override
  String get whiteboardLayOutScenes => 'Rozložit podle kapitol';
  @override
  String get overviewLast => 'Pokračovat odsud';
  @override
  String get overviewChecks => 'K vyřešení';
  @override
  String get overviewCustomise => 'Přizpůsobit';
  @override
  String get overviewAddPanel => 'Přidat panel';
  @override
  String get overviewFromNotes => 'Z poznámek projektu';
  @override
  String get overviewFromScratch => 'Od nuly';
  @override
  String get overviewOwnView => 'Vlastní pohled';
  @override
  String get overviewOwnText => 'Text';
  @override
  String get overviewPresent => 'Už tam je';
  @override
  String get overviewStandard => 'Zpět ke standardnímu';
  @override
  String get overviewHalf => 'Poloviční šířka';
  @override
  String get overviewFull => 'Celá šířka';
  @override
  String get viewEdit => 'Upravit pohled';
  @override
  String get viewInsert => 'Pohled na poznámky';
  @override
  String get viewHow => 'Jak je zobrazit';
  @override
  String get viewParts => 'Hotové části';
  @override
  String get viewCounts => 'Počty';
  @override
  String get viewHintTable =>
      'Řádek pro každou poznámku, sloupec pro každou vlastnost';
  @override
  String get viewHintCards =>
      'Karta pro každou poznámku, s obrázkem, pokud ho má';
  @override
  String get viewHintColumns =>
      'Nástěnka: karta přesunutá do jiného sloupce změní svou poznámku';
  @override
  String get viewHintCounts => 'Kolik poznámek má každou hodnotu';
  @override
  String get viewHintProgress => 'Napsaná slova oproti cíli';
  @override
  String get viewHintProjects => 'Projekty, které jsou jeho součástí';
  @override
  String get viewHintChapters => 'Kapitoly s počtem slov';
  @override
  String get viewHintTimeline => 'Co se děje, v pořadí, v jakém se to děje';
  @override
  String get viewHintChecks => 'Co zbývá dořešit';
  @override
  String get viewWhich => 'Které poznámky';
  @override
  String get viewWhichHint =>
      'Jeden druh nebo více; bez výběru poznámky všech druhů';
  @override
  String get viewAddCondition => 'Přidat podmínku';
  @override
  String get viewIs => 'je';
  @override
  String get viewIsNot => 'není';
  @override
  String get viewHas => 'existuje';
  @override
  String get viewLacks => 'chybí';
  @override
  String get viewRest => 'Další slova k hledání';
  @override
  String get viewRestHint =>
      'Jako ve vyhledávacím poli: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Kde hledat';
  @override
  String get viewHere => 'Tento projekt';
  @override
  String get viewEverywhere => 'Celá knihovna';
  @override
  String get viewSees => 'Co z každé poznámky zobrazit';
  @override
  String get viewSeesHint => 'V tomto pořadí; přetažením přesunete';
  @override
  String get viewOrder => 'Seskupit a seřadit';
  @override
  String get viewNoGroup => 'Bez skupin';
  @override
  String get viewNoSort => 'Jak je najde hledání';
  @override
  String get viewMost => 'Nejvýše';
  @override
  String get viewGroupHint =>
      'Jeden nadpis, sloupec nebo počet pro každou hodnotu';
  @override
  String get viewShowText => 'Zobrazit text v poznámce';
  @override
  String get viewFix => 'Opravit v editoru';
  @override
  String get formatPanelNoView =>
      'Mimo knihovnu nejsou žádné poznámky k zobrazení';
  @override
  String get viewNoProject => 'Tato poznámka není v žádném projektu.';
  @override
  String get projectTypesTitle => 'Typy projektů';
  @override
  String get projectTypesAbout =>
      'Už napsané poznámky se nepřepisují: vlastnost odebraná zde v nich '
      'zůstává.';
  @override
  String get projectOverview => 'Přehled';
  @override
  String get typeOverviewAbout =>
      'Každý nový projekt tohoto typu začíná s těmito panely. Stávající '
      'projekty zůstanou, jak jsou.';
  @override
  String get typeOverviewNotesOf => 'S poznámkami projektu';
  @override
  String get kindNewAbout =>
      'Druh poznámky má vlastní vlastnosti, jako má scéna stav. Přidáte je '
      'potom.';
  @override
  String get kindOne => 'Jedna se jmenuje';
  @override
  String get kindOneHint => 'Název tlačítka, které ji vytvoří.';
  @override
  String get kindMany => 'Více se jmenuje';
  @override
  String get kindManyHint => 'Název jejich složky a jejich panelu.';
  @override
  String get kindInOverview => 'Zobrazit je v přehledu';
  @override
  String get kindInOverviewHint => 'Panel v nových projektech tohoto typu.';
  @override
  String get kindInProjects => 'Také v projektech, které už máte';
  @override
  String get kindInProjectsHint => 'Panel přijde na konec jejich přehledu.';
  @override
  String get fieldNameHint => 'To, co čtete na kartě poznámky.';
  @override
  String get fieldTextHint => 'Pár slov, jak je napíšete.';
  @override
  String get fieldNumberHint => 'Číslo, k porovnání a řazení.';
  @override
  String get fieldDateHint => 'Den v kalendáři.';
  @override
  String get fieldStoryDateHint => 'Den příběhu, v jeho vlastním kalendáři.';
  @override
  String get fieldBooleanHint => 'Ano nebo ne, se zaškrtávacím políčkem.';
  @override
  String get fieldPictureHint => 'Obrázek z knihovny, zobrazený na kartě.';
  @override
  String get fieldFileHint => 'Soubor z knihovny, otevíraný z karty.';
  @override
  String get fieldChoiceHint =>
      'Pro stav, roli, prioritu: stále stejné hodnoty, které lze počítat a '
      'řadit do sloupců.';
  @override
  String get fieldLinkHint => 'Jiná poznámka, na jedno klepnutí.';
  @override
  String get fieldLinksHint => 'Více poznámek, každá na jedno klepnutí.';
  @override
  String get fieldChoicesHint => 'Sloupce a počty se řídí tímto pořadím.';
  @override
  String get fieldChoiceAdd => 'Přidat hodnotu';
  @override
  String get fieldListHint => 'Vedle názvu, v seznamu poznámek.';
  @override
  String get fieldTimelineHint => 'Na kartě svého dne: potřebuje datum.';
  @override
  String get fieldWhiteboardHint => 'Pod názvem, když je poznámka na tabuli.';
  @override
  String get fieldSheetHint => 'Na kartě poznámky je vidět vždy.';
  @override
  String get fieldExample => 'Jak to vypadá v poznámce';
  @override
  String get fieldWritten => 'Jak je to v poznámce zapsáno';
  @override
  String get typeIntro => 'Co je typ projektu?';
  @override
  String get typeIntroOverview => 'Panely, se kterými se otevře nový projekt.';
  @override
  String get typeIntroKinds => 'Druhy poznámek';
  @override
  String get typeIntroKindsHint =>
      'Scény, postavy, místa: ty, které potřebujete.';
  @override
  String get typeIntroFieldsHint =>
      'Co si o každé zapisujete a kde je to vidět.';
  @override
  String get guideOpen => 'Otevřít příručku';
  @override
  String get projectKindAdd => 'Přidat druh poznámky';
  @override
  String get projectTypeNews => 'Novinky v typu aplikace';
  @override
  String get projectTypeNewsAbout =>
      'Tento typ je kopie. Zaškrtnuté se do něj přidá a nic jiného se nezmění.';
  @override
  String get fieldStoryDate => 'datum v příběhu';
  @override
  String get fieldPicture => 'obrázek';
  @override
  String get fieldFile => 'soubor';
  @override
  String get fileFromDevice => 'Z tohoto zařízení…';
  @override
  String get fieldChoice => 'výběr';
  @override
  String get fieldLink => 'odkaz na poznámku';
  @override
  String get fieldLinks => 'odkazy na poznámky';
  @override
  String get fieldChoices => 'Hodnoty, jedna na řádek';
  @override
  String get fieldLinkAny => 'Libovolná poznámka';
  @override
  String get fieldShownIn => 'Zobrazuje se také v';
  @override
  String get fieldRenameNotes => 'Přejmenovat ji i v poznámkách?';
  @override
  String get projectPartOf => 'Součást projektu';
  @override
  String get overviewMisplaced =>
      'Součást sebe sama nebo projektu, který neexistuje';
  @override
  String get overviewLoose => 'Poznámky mimo kapitoly';
  @override
  String get overviewAlone => 'Postavy bez scény';
  @override
  String get manuscriptSceneTitles => 'Názvy poznámek';
  @override
  String get manuscriptGone => 'Poznámky, které už nejsou';
  @override
  String get storyRealCalendar => 'Skutečný kalendář';
  @override
  String get storyNewCalendar => 'Nový kalendář';
  @override
  String get storyMainCalendar => 'Hlavní kalendář';
  @override
  String get storyMakeMain => 'Nastavit jako hlavní kalendář';
  @override
  String get storyOtherCalendar =>
      'Způsob, jak datum číst a psát: poznámky si nechávají datum hlavního '
      'kalendáře.';
  @override
  String get storyMonths => 'Měsíce';
  @override
  String get storyAddMonth => 'Přidat měsíc';
  @override
  String get storyMonthBroken => 'Chybí počet dnů';
  @override
  String get storyDays => 'Dny';
  @override
  String get storyLeapDays => 'Přestupné dny';
  @override
  String get storyLeapEvery => 'Jednou za kolik let';
  @override
  String get storyWeek => 'Dny v týdnu';
  @override
  String get storyEra => 'Za rokem';
  @override
  String get storyEraBefore => 'Před prvním rokem';
  @override
  String get storyFirstDay => 'Jeho první den připadá na';
  @override
  String get storySharedDay => 'Zadat společný den';
  @override
  String get storySameDays => 'Stejné dny v obou';
  @override
  String get storyTime => 'Čas';
  @override
  String get storyOutside => 'Data, která kalendář nemá';
  @override
  String get storyDatesMoved => 'Tato data by znamenala jiný den';
  @override
  String get storyDatesLeave => 'Ponechat data';
  @override
  String get storyDatesMove => 'Posunout data';
  @override
  String get timelineTitle => 'Časová osa';
  @override
  String get timelineChronology => 'Chronologie';
  @override
  String get timelinePlot => 'Děj';
  @override
  String get timelineCompact => 'Kompaktní';
  @override
  String get timelineToScale => 'V měřítku';
  @override
  String get timelineOutOfOrder => 'Vyprávěno mimo pořadí';
  @override
  String get timelineNoDate => 'Bez data';
  @override
  String get timelineAbout =>
      'Dejte poznámce datum a bude tady, v pořadí, v jakém se věci dějí.';
  @override
  String get timelineChanged =>
      'Neprovedeno: poznámka se změnila. Zkuste to znovu.';
  @override
  String get timelineBoth => 'Chronologie a děj';
  @override
  String get timelinePresent => 'Přítomen';
  @override
  String get timelineTwice => 'Ve dvou scénách zároveň';
  @override
  String get timelineSetTime => 'Nastavit čas';
  @override
  String get timelineRows => 'Řádky…';
  @override
  String get timelineAllRows => 'Všechny';
  @override
  String get novelUntil => 'Do';
  @override
  String get novelWhen => 'Kdy';
  @override
  String get novelPov => 'Úhel pohledu';
  @override
  String get novelStatus => 'Stav';
  @override
  String get novelPortrait => 'Portrét';
  @override
  String get novelRole => 'Role';
  @override
  String get novelAge => 'Věk';
  @override
  String get novelBorn => 'Narození';
  @override
  String get novelHome => 'Bydliště';
  @override
  String get novelWants => 'Chce';
  @override
  String get novelFears => 'Bojí se';
  @override
  String get novelTies => 'Vazby';
  @override
  String get novelPicture => 'Obrázek';
  @override
  String get novelIdea => 'Nápad';
  @override
  String get novelDraft => 'Koncept';
  @override
  String get novelRevision => 'Revize';
  @override
  String get novelDone => 'Hotová';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Spojenec';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Jak mluví';
  @override
  String get novelChanges => 'Co se mění';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name“ potřebuje pod sebou nastavení, například label: Jméno';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'neznámý druh pole „$name“; druhy jsou: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'neznámé nastavení „$name“; pole má: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: potřebuje seznam, například [a, b]';
  @override
  String get newWhiteboardHere => 'Nová tabule zde';
  @override
  String get newWhiteboardTitle => 'Nová tabule';
  @override
  String get newWhiteboardDefault => 'Moje tabule';
  @override
  String get whiteboardChangedSize => 'Změněná velikost';
  @override
  String get whiteboardChangedText => 'Změněný text';
  @override
  String get whiteboardChangedColor => 'Změněná barva';
  @override
  String get whiteboardChangedName => 'Přejmenováno';
  @override
  String get whiteboardChangedFile => 'Jiný soubor';
  @override
  String get whiteboardChangedPart => 'Jiná část souboru';
  @override
  String get whiteboardChangedAddress => 'Jiná adresa';
  @override
  String get whiteboardChangedBackground => 'Změněné pozadí';
  @override
  String get whiteboardChangedKind => 'Jiný druh karty';
  @override
  String get whiteboardChangedOther => 'Změněny další údaje';
  @override
  String get whiteboardChangedLabel => 'Změněný popisek';
  @override
  String get whiteboardChangedCards => 'Mezi jinými kartami';
  @override
  String get whiteboardChangedEnds => 'Změněné strany nebo konce';
  @override
  String get whiteboardEmpty => 'Tato tabule je prázdná.';
  @override
  String get whiteboardUnreadable => 'Tuto tabuli se nepodařilo přečíst.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: text byl změněn na dvou místech. Zůstávají oba, vedle sebe.';
  @override
  String get whiteboardChangedOnDisk =>
      'Jiný program změnil tuto tabuli. Jeho verze je uložena v historii.';
  @override
  String get whiteboardSaveFailed =>
      'Tabuli se nepodařilo uložit. Niman to zkusí znovu.';
  @override
  String get whiteboardGone =>
      'Tato tabule už není na disku. Její obsah zůstává zde.';
  @override
  String get whiteboardSaveAgain => 'Uložit znovu';
  @override
  String get whiteboardAddText => 'Přidat textovou kartu';
  @override
  String get whiteboardFit => 'Přizpůsobit obrazovce';
  @override
  String get whiteboardCards => 'Karty';
  @override
  String get whiteboardArrows => 'Šipky';
  @override
  String get whiteboardTurnUndoNotice =>
      'Karta je znovu text; poznámka zůstává v knihovně.';
  @override
  String get whiteboardIdTwice =>
      'Nezměněno: jiná karta nebo šipka v souboru má stejné id.';
  @override
  String get whiteboardOutsideGroups => 'Mimo skupiny';
  @override
  String get whiteboardNoteMissing => 'Poznámka nenalezena';
  @override
  String get whiteboardLookFor => 'Vyhledat';
  @override
  String whiteboardInGroup(String group) => 'Ve skupině: $group';
  @override
  String whiteboardArrowTo(String names) => 'Šipka k: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Šipka od: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Šipka oběma směry: $names';
  @override
  String whiteboardArrowLine(String names) => 'Čára k: $names';
  @override
  String get whiteboardConnectCard => 'Propojit s jinou kartou';
  @override
  String get whiteboardMoveToGroup => 'Přesunout do jiné skupiny';
  @override
  String get whiteboardAddToGroup => 'Přidat kartu sem';
  @override
  String get whiteboardAddHere => 'Přidat doprostřed obrazovky';
  @override
  String get whiteboardAddLibraryNote => 'Poznámka nebo soubor z knihovny';
  @override
  String get whiteboardAddSystemFile => 'Obrázek nebo soubor';
  @override
  String get whiteboardAddFromLibrary => 'Přidat poznámku nebo soubor';
  @override
  String get whiteboardFindFile => 'Hledat poznámky a soubory';
  @override
  String get whiteboardAlreadyHere => 'Už je na této tabuli';
  @override
  String get whiteboardEditText => 'Upravit text';
  @override
  String get whiteboardFileMissing => 'Soubor nenalezen';
  @override
  String get whiteboardKindText => 'Text';
  @override
  String get whiteboardKindNote => 'Poznámka';
  @override
  String get whiteboardKindPicture => 'Obrázek';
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
  String get whiteboardKindWhiteboard => 'Tabule';
  @override
  String get whiteboardKindFile => 'Soubor';
  @override
  String get whiteboardKindPage => 'Webová stránka';
  @override
  String get whiteboardKindGroup => 'Skupina';
  @override
  String get whiteboardKindOther => 'Karta';
  @override
  String get whiteboardEmptyText => 'Prázdný text';
  @override
  String get whiteboardUnnamedGroup => 'Skupina bez názvu';
  @override
  String get whiteboardOpenAddressTitle => 'Otevřít v jiné aplikaci?';
  @override
  String get whiteboardOpenAddressBody =>
      'Tato adresa není webová stránka. Otevře ji jiná aplikace:';
  @override
  String get whiteboardConnectPrompt => 'Klepněte na kartu, ke které vede';
  @override
  String get whiteboardAddCard => 'Přidat';
  @override
  String get whiteboardGroupName => 'Název skupiny';
  @override
  String get whiteboardArrowLabel => 'Popisek šipky';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Šipka: „$from“ → „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Hrot na začátku';
  @override
  String get whiteboardArrowHeadEnd => 'Hrot na konci';
  @override
  String get whiteboardConnect => 'Propojit';
  @override
  String whiteboardConnectFrom(String name) => 'Od: „$name“';
  @override
  String get whiteboardBringToFront => 'Přenést do popředí';
  @override
  String get whiteboardSendToBack => 'Přenést do pozadí';
  @override
  String get whiteboardTurnIntoNote => 'Změnit na poznámku';
  @override
  String get whiteboardCopyCards => 'Kopírovat karty';
  @override
  String get whiteboardPaste => 'Vložit';
  @override
  String get whiteboardColorCyan => 'Azurová';
  @override
  String get whiteboardChooseText => 'Vybrat text';
  @override
  String whiteboardTextsTwice(int count) => 'Texty zachované dvakrát: $count';
  @override
  String whiteboardChosen(int count) => 'Vybráno: $count';
  @override
  String get whiteboardFirstText => 'První text';
  @override
  String get whiteboardSecondText => 'Druhý text';
  @override
  String get whiteboardMergedAlready => 'Už sloučeno';
  @override
  String get whiteboardFromElsewhere => 'Odjinud';
  @override
  String get whiteboardExportPdf => 'Exportovat jako PDF';
  @override
  String get whiteboardZoomTo100 => 'Přiblížení na 100 %';
  @override
  String get whiteboardNameNewNote => 'Název poznámky';
  @override
  String get whiteboardWebAddress => 'Adresa stránky';
  @override
  String get whiteboardSelectionLabel => 'Co je vybráno';
  @override
  String get kanbanColumnTodo => 'K udělání';
  @override
  String get kanbanColumnDoing => 'Rozpracováno';
  @override
  String get kanbanColumnDone => 'Hotovo';
  @override
  String get showKanbanTooltip => 'Zobrazit tabuli';
  @override
  String get kanbanAddCard => 'Přidat kartu';
  @override
  String get kanbanAddColumn => 'Přidat sloupec';
  @override
  String get kanbanCardHint => 'Název karty';
  @override
  String get kanbanColumnHint => 'Název sloupce';
  @override
  String get kanbanCardActions => 'Akce karty';
  @override
  String get kanbanColumnActions => 'Akce sloupce';
  @override
  String get kanbanDeleteColumn => 'Smazat sloupec';
  @override
  String get kanbanMoveLeft => 'Přesunout doleva';
  @override
  String get kanbanMoveRight => 'Přesunout doprava';
  @override
  String get kanbanMoveUp => 'Přesunout nahoru';
  @override
  String get kanbanMoveDown => 'Přesunout dolů';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Karta $position z $total, sloupec $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Přesunuto do $column, pozice $position z $total';
  @override
  String get kanbanMoveTo => 'Přesunout do…';
  @override
  String get kanbanLongPressHint => 'Podržením karty ji přesunete';
  @override
  String get kanbanEmptyColumn => 'V tomto sloupci nejsou žádné karty';
  @override
  String get kanbanEditCard => 'Upravit kartu';
  @override
  String get kanbanSetLimit => 'Nastavit limit karet…';
  @override
  String get kanbanClearLimit => 'Odebrat limit';
  @override
  String get kanbanLimitHint => 'Nejvyšší počet karet ve sloupci';
  @override
  String get kanbanCollapseColumn => 'Sbalit sloupec';
  @override
  String get kanbanExpandColumn => 'Rozbalit sloupec';
  @override
  String get kanbanUnsorted => 'Bez sloupce';
  @override
  String get kanbanQueryNoColumns =>
      'Přidejte do frontmatteru seznam columns:, kterým určíte sloupce '
      'tabule.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Zatím žádná poznámka nemá štítek #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Otevřít $path';
  @override
  String get tasksForNoteTitle => 'Úkoly k této poznámce';
  @override
  String get tasksForNoteEmpty => 'Žádný úkol na tuto poznámku neodkazuje';
  @override
  String get tasksForNoteNew => 'Nový úkol';
  @override
  String get tasksForNoteNewHere => 'Nový úkol k této poznámce';
  @override
  String get moveToTasks => 'Přesunout do úkolů';
  @override
  String get moveToTasksConfirm => 'Přesunout';
  @override
  String get movedToTasksOne => 'Přesunuto do úkolů';
  @override
  String movedToTasks(int n) => 'Přesunuto do úkolů: $n';
  @override
  String get moveToTasksHasSubItems => 'Má podpoložky — nejdřív přesuňte je';
  @override
  String get moveToTasksNeedsItem => 'Umístěte kurzor na položku s polem';
  @override
  String get moveToTasksSubtitle =>
      'Změní položky s polem na úkoly a odebere je z poznámky';
  @override
  String get todoBlockTitle => 'Úkoly';
  @override
  String get todoBlockLinkedHere => 'propojené s touto poznámkou';
  @override
  String todoBlockLinkedTo(String note) => 'propojené s $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontext $name';
  @override
  String todoBlockTag(String name) => 'štítek $name';
  @override
  String viewNot(String what) => 'ne $what';
  @override
  String viewWith(String what) => 's polem „$what“';
  @override
  String viewWithout(String what) => 'bez pole „$what“';
  @override
  String get todoBlockDueOverdue => 'po termínu';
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
  String get todoBlockOpenAndDone => 'otevřené i hotové';
  @override
  String get todoBlockSortPriority => 'podle priority';
  @override
  String get todoBlockSortFile => 'v pořadí souboru';
  @override
  String todoBlockUnknownKey(String key) => 'Neznámý klíč $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Neznámý klíč $key — mysleli jste $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Nelze přečíst „$value“ pro $key. Očekává se: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key potřebuje hodnotu';
  @override
  String get todoBlockNoColon => 'Očekává se „klíč: hodnota“';
  @override
  String todoBlockRepeatedKey(String key) => '$key je uveden dvakrát';
  @override
  String todoBlockLine(int n) => 'Řádek $n bloku';
  @override
  String todoBlockNoNote(String name) => 'Žádná poznámka neodpovídá $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Více poznámek odpovídá $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1
      ? 'každý den'
      : (n <= 4)
      ? 'každé $n dny'
      : 'každých $n dní';
  @override
  String recurWeeks(int n) => n == 1
      ? 'každý týden'
      : (n <= 4)
      ? 'každé $n týdny'
      : 'každých $n týdnů';
  @override
  String recurMonths(int n) => n == 1
      ? 'každý měsíc'
      : (n <= 4)
      ? 'každé $n měsíce'
      : 'každých $n měsíců';
  @override
  String recurYears(int n) => n == 1
      ? 'každý rok'
      : (n <= 4)
      ? 'každé $n roky'
      : 'každých $n let';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'každý pracovní den'
      : (n <= 4)
      ? 'každé $n pracovní dny'
      : 'každých $n pracovních dní';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'poslední'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, od termínu';
  @override
  String get todoRepeat => 'Opakování';
  @override
  String get todoRepeatNever => 'Nikdy';
  @override
  String get todoRepeatCustom => 'Vlastní…';
  @override
  String get recurEvery => 'Každé';
  @override
  String get recurUnitDays => 'Dny';
  @override
  String get recurUnitWeeks => 'Týdny';
  @override
  String get recurUnitMonths => 'Měsíce';
  @override
  String get recurUnitYears => 'Roky';
  @override
  String get recurFromDueDate => 'Od termínu';
  @override
  String get recurFromCompletion => 'Od dokončení';

  @override
  String get settingsSectionDictionaries => 'Slovníky';

  @override
  String get dictionariesIntro =>
      'Významy se hledají ve slovnících uložených v tomto zařízení, jeden na '
      'jazyk. Vyhledávání nikdy nejde přes internet.';

  @override
  String get dictionariesInstalled => 'Nainstalované';

  @override
  String get dictionariesDownload => 'Stáhnout slovník';

  @override
  String get dictionariesSearchHint => 'Hledat jazyk';

  @override
  String get dictionariesNoneInstalled =>
      'Zatím není nainstalován žádný slovník.';

  @override
  String get dictionariesUnavailable =>
      'Zatím nejsou ke stažení žádné slovníky.';

  @override
  String get dictionariesNoMatch => 'Hledání neodpovídá žádný jazyk.';

  @override
  String get dictionariesAllInstalled =>
      'Všechny dostupné slovníky jsou nainstalovány.';

  @override
  String dictionaryDefinitions(String language) => 'Definice: $language';

  @override
  String dictionaryServes(String languages) => 'Pro: $languages';

  @override
  String dictionaryDeleteTitle(String language) => 'Smazat slovník $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Uvolní $size. Můžete si ho stáhnout znovu.';

  @override
  String get dictionaryUnpacking => 'Rozbaluje se…';

  @override
  String dictionaryIndexing(int percent) => 'Vytváří se index… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Nelze použít: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Slovník $language se nepodařilo smazat: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Jazyk PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF svůj jazyk neuvádí, proto se použije první jazyk pravopisu '
      'knihovny, dokud ho nezměníte v panelu významů. Volba se pamatuje pro '
      'daný soubor.';

  @override
  String get dictionaryNotice =>
      'Slovníky jsou v datové složce aplikace, ne v knihovně: '
      'nesynchronizují se a nejsou to poznámky. Index slovníku se po smazání '
      'sám obnoví.';

  @override
  String get dictionaryLicense =>
      'Texty z Wiktionary, CC BY-SA 4.0 a GFDL, získané pomocí wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Index se nepodařilo vytvořit: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Význam';

  @override
  String get lookUpSelectWord => 'Vyberte slovo, jehož význam chcete zjistit';

  @override
  String get lookUpCopy => 'Zkopírovat definici';

  @override
  String get lookUpAnnotate => 'Anotovat definicí';

  @override
  String get lookUpLanguageTitle => 'Vyhledat v';

  @override
  String get lookUpBack => 'Zpět na předchozí hledání';

  @override
  String lookUpFromForm(String form) => 'Z tvaru „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Z tvaru „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags slova „$lemma“';

  @override
  String lookUpFormOfPlain(String lemma) => 'Tvar slova „$lemma“';

  @override
  String get lookUpForms => 'Tvary';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Píše se také „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Definice v angličtině';

  @override
  String get lookUpDidYouMean => 'Měli jste na mysli';

  @override
  String get lookUpNearby => 'Blízká hesla';

  @override
  String lookUpNoDefinition(String language) => '$language · bez definice';

  @override
  String lookUpNotFound(String language) =>
      'Slovník: $language — k tomuto výrazu není heslo ani tvar, ze kterého by '
      'se dal odvodit.';

  @override
  String lookUpNoPack(String language) =>
      'V tomto zařízení není slovník: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Stáhnout: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'nebo změnit jazyk';

  @override
  String lookUpNoPackOffered(String language) =>
      'Slovník: $language — zatím není ke stažení.';

  @override
  String lookUpUnavailable(String language) =>
      'Slovník: $language — nelze použít.';

  @override
  String get lookUpOpenSettings => 'Otevřít slovníky v Nastavení';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'podstatné jméno',
    'name': 'vlastní jméno',
    'verb': 'sloveso',
    'adj': 'přídavné jméno',
    'adv': 'příslovce',
    'pron': 'zájmeno',
    'det': 'determinativ',
    'prep': 'předložka',
    'postp': 'postpozice',
    'conj': 'spojka',
    'intj': 'citoslovce',
    'num': 'číslovka',
    'article': 'člen',
    'particle': 'částice',
    'prefix': 'předpona',
    'suffix': 'přípona',
    'phrase': 'fráze',
    'proverb': 'přísloví',
    'abbrev': 'zkratka',
    'contraction': 'kontrakce',
    'masculine': 'mužský rod',
    'feminine': 'ženský rod',
    'neuter': 'střední rod',
    'common': 'společný rod',
    'singular': 'jednotné číslo',
    'plural': 'množné číslo',
    'dual': 'dvojné číslo',
    'first-person': 'první osoba',
    'second-person': 'druhá osoba',
    'third-person': 'třetí osoba',
    'present': 'přítomný čas',
    'past': 'minulý čas',
    'future': 'budoucí čas',
    'imperfect': 'imperfektum',
    'preterite': 'préteritum',
    'participle': 'příčestí',
    'infinitive': 'infinitiv',
    'gerund': 'gerundium',
    'indicative': 'oznamovací způsob',
    'subjunctive': 'konjunktiv',
    'conditional': 'podmiňovací způsob',
    'imperative': 'rozkazovací způsob',
    'comparative': 'komparativ',
    'superlative': 'superlativ',
    'diminutive': 'zdrobnělina',
    'nominative': 'nominativ',
    'accusative': 'akuzativ',
    'genitive': 'genitiv',
    'dative': 'dativ',
    'definite': 'určitý',
    'indefinite': 'neurčitý',
    'active': 'činný rod',
    'passive': 'trpný rod',
    'alternative': 'alternativní tvar',
  };

  @override
  String get shortcutReaderSection => 'Čtení knih a PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nový vývojový diagram';
  @override
  String get diagramBuilderTitleSequence => 'Nový sekvenční diagram';
  @override
  String get diagramBuilderTitlePie => 'Nový koláčový graf';
  @override
  String get diagramBuilderTitleMindMap => 'Nová myšlenková mapa';
  @override
  String get diagramBuilderEditTitleMindMap => 'Úprava myšlenkové mapy';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Myšlenková mapa. Témat: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Přidat téma pod toto';
  @override
  String get diagramBuilderAddTopicBeside => 'Přidat téma vedle tohoto';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Smazat toto téma?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Smazáním se smažou i témata pod ním: $count.';
  @override
  String get diagramBuilderShapePlain => 'Bez obrysu';
  @override
  String get diagramBuilderShapeCloud => 'Oblak';
  @override
  String get diagramBuilderShapeBang => 'Výbuch';
  @override
  String get diagramBuilderTitleGantt => 'Nový Ganttův diagram';
  @override
  String get diagramBuilderEditTitleGantt => 'Úprava Ganttova diagramu';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Ganttův diagram. Úkolů: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Přidejte úkol, aby se diagram zobrazil.';
  @override
  String get diagramBuilderAddTask => 'Úkol';
  @override
  String get diagramBuilderAddTaskAfter => 'Přidat úkol za tento';
  @override
  String get diagramBuilderTaskStarts => 'Začíná';
  @override
  String get diagramBuilderTaskEnds => 'Končí';
  @override
  String get diagramBuilderTaskPrevious => 'Až skončí předchozí';
  @override
  String get diagramBuilderTaskOnDate => 'K datu';
  @override
  String diagramBuilderTaskUntil(String name) => 'Do začátku: $name';
  @override
  String get diagramBuilderTaskLasts => 'Trvá';
  @override
  String get diagramBuilderTaskHours => 'Hodiny';
  @override
  String get diagramBuilderTaskMinutes => 'Minuty';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Zapište je jako $format';
  @override
  String get diagramBuilderTaskProgress => 'Průběh';
  @override
  String get diagramBuilderTaskPlanned => 'Plánováno';
  @override
  String get diagramBuilderTaskActive => 'Probíhá';
  @override
  String get diagramBuilderTaskDone => 'Hotovo';
  @override
  String get diagramBuilderTaskCritical => 'Kritický';
  @override
  String get diagramBuilderTaskMilestone => 'Milník';
  @override
  String get diagramBuilderDaysOff => 'Volné dny';
  @override
  String get diagramBuilderDayOff => 'Datum';
  @override
  String get diagramBuilderAxisFormat => 'Data na ose';
  @override
  String get diagramBuilderTitleTimeline => 'Nová časová osa';
  @override
  String get diagramBuilderEditTitleTimeline => 'Úprava časové osy';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Časová osa. Období: $periods. Událostí: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Přidejte období, aby se časová osa zobrazila.';
  @override
  String get diagramBuilderAddPeriod => 'Období';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Smazat toto období?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Smazáním se smažou i jeho události: $count.';
  @override
  String get diagramBuilderTitleState => 'Nový stavový diagram';
  @override
  String get diagramBuilderEditTitleState => 'Úprava stavového diagramu';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Stavový diagram. Stavů: $states. Šipek: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Přidejte stav, aby se diagram zobrazil.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stavy $count';
  @override
  String get diagramBuilderAddState => 'Stav';
  @override
  String get diagramBuilderAddStateAfter => 'Přidat stav za tento';
  @override
  String get diagramBuilderAddStateBeside => 'Přidat stav vedle tohoto';
  @override
  String get diagramBuilderShapeStart => 'Začátek';
  @override
  String get diagramBuilderShapeEnd => 'Konec';
  @override
  String get diagramBuilderShapeFork => 'Rozdělení nebo spojení';
  @override
  String get diagramBuilderNoStates => 'Zatím žádné stavy. Přidejte je níže.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Zatím žádné šipky. Spojte dva stavy tlačítkem Šipka.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Smazat tento stav?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stavů uvnitř: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Zatím žádné skupiny. Skupina je stav, který obsahuje další.';
  @override
  String diagramBuilderNoteOn(String name) => 'Poznámka k: $name';
  @override
  String get diagramBuilderClose => 'Zavřít';
  @override
  String get diagramBuilderInsert => 'Vložit';
  @override
  String get diagramBuilderDiscardTitle => 'Zahodit tento diagram?';
  @override
  String get diagramBuilderDiscardBody =>
      'Co jste zde vytvořili, zatím není v poznámce.';
  @override
  String get diagramBuilderDiscard => 'Zahodit';
  @override
  String get diagramBuilderKeepEditing => 'Pokračovat v úpravách';
  @override
  String get diagramBuilderPreviewCaption =>
      'Nakresleno aplikací Niman, tak jak se zobrazí v poznámce';
  @override
  String get diagramBuilderMermaidText => 'Text Mermaid';
  @override
  String get diagramBuilderFit => 'Přizpůsobit zobrazení';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Vývojový diagram. Kroky: $steps. Šipky: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekvenční diagram. Účastníci: $participants. Zprávy a poznámky: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Koláčový graf. Výseče: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Přidejte krok, aby se zobrazil vývojový diagram.';
  @override
  String get diagramBuilderEmptySequence =>
      'Přidejte účastníka, aby se zobrazil diagram.';
  @override
  String get diagramBuilderEmptyPie =>
      'Přidejte výseč s hodnotou nad nulou, aby se zobrazil graf.';
  @override
  String get diagramBuilderCannotDraw => 'Toto zatím nelze nakreslit.';
  @override
  String get diagramBuilderMore => 'Další akce';
  @override
  String get diagramBuilderDragHandle => 'Přetažením změníte pořadí';
  @override
  String get diagramBuilderLabel => 'Popisek';
  @override
  String get diagramBuilderText => 'Text';
  @override
  String get diagramBuilderFrom => 'Odkud';
  @override
  String get diagramBuilderTo => 'Kam';
  @override
  String get diagramBuilderTitle => 'Název';
  @override
  String get diagramBuilderShowValues => 'Zobrazit hodnoty';
  @override
  String get diagramBuilderSlices => 'Výseče';
  @override
  String diagramBuilderTotal(String total) => 'Celkem $total';
  @override
  String get diagramBuilderAddSlice => 'Výseč';
  @override
  String get diagramBuilderValue => 'Hodnota';
  @override
  String get diagramBuilderValueDown => 'Snížit hodnotu';
  @override
  String get diagramBuilderValueUp => 'Zvýšit hodnotu';
  @override
  String get diagramBuilderValueInvalid => 'Zadejte číslo větší než nula';
  @override
  String get diagramBuilderDirection => 'Směr';
  @override
  String get diagramBuilderDirectionDown => 'Dolů';
  @override
  String get diagramBuilderDirectionRight => 'Doprava';
  @override
  String get diagramBuilderDirectionUp => 'Nahoru';
  @override
  String get diagramBuilderDirectionLeft => 'Doleva';
  @override
  String diagramBuilderStepsTab(int count) => 'Kroky $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Šipky $count';
  @override
  String get diagramBuilderAddStep => 'Krok';
  @override
  String get diagramBuilderAddChoice => 'Rozhodnutí';
  @override
  String get diagramBuilderAddArrow => 'Šipka';
  @override
  String get diagramBuilderShape => 'Tvar';
  @override
  String get diagramBuilderShapeBox => 'Obdélník';
  @override
  String get diagramBuilderShapeRounded => 'Zaoblený obdélník';
  @override
  String get diagramBuilderShapePill => 'Pilulka';
  @override
  String get diagramBuilderShapeChoice => 'Rozhodnutí';
  @override
  String get diagramBuilderShapeCircle => 'Kruh';
  @override
  String get diagramBuilderNoSteps => 'Zatím žádné kroky. Přidejte první níže.';
  @override
  String get diagramBuilderNoArrows =>
      'Zatím žádné šipky. Spojte dva kroky tlačítkem Šipka.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Smazat tento krok?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Smazáním se smažou i šipky, které se ho dotýkají: $arrows.';
  @override
  String get diagramBuilderEdit => 'Upravit';
  @override
  String get diagramBuilderNewArrow => 'Nová šipka';
  @override
  String get diagramBuilderEditArrow => 'Upravit šipku';
  @override
  String get diagramBuilderSwap => 'Prohodit začátek a konec';
  @override
  String get diagramBuilderLine => 'Čára';
  @override
  String get diagramBuilderLineSolid => 'Plná';
  @override
  String get diagramBuilderLineDotted => 'Tečkovaná';
  @override
  String get diagramBuilderLineThick => 'Tlustá';
  @override
  String get diagramBuilderLineHidden => 'Skrytá';
  @override
  String get diagramBuilderEnds => 'Konce';
  @override
  String get diagramBuilderEndsArrow => 'Šipka';
  @override
  String get diagramBuilderEndsBoth => 'Oběma směry';
  @override
  String get diagramBuilderEndsNone => 'Žádný';
  @override
  String get diagramBuilderEndsCircle => 'Kruh';
  @override
  String get diagramBuilderEndsCross => 'Křížek';
  @override
  String get diagramBuilderArrowAdd => 'Přidat šipku';
  @override
  String get diagramBuilderArrowSave => 'Uložit';
  @override
  String get diagramBuilderAddAfter => 'Přidat krok za tento';
  @override
  String get diagramBuilderAddBeside => 'Přidat krok vedle tohoto';

  @override
  String get diagramBuilderDrawingTab => 'Kresba';

  @override
  String get diagramBuilderListTab => 'Seznam';

  @override
  String get diagramBuilderDragToConnect => 'Tažením propojíte';

  @override
  String get diagramBuilderAddParticipantAfter => 'Přidat účastníka za tohoto';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dvojitý kruh';
  @override
  String get diagramBuilderShapeSubroutine => 'Podproces';
  @override
  String get diagramBuilderShapeDatabase => 'Databáze';
  @override
  String get diagramBuilderShapeHexagon => 'Šestiúhelník';
  @override
  String get diagramBuilderShapeFlag => 'Vlajka';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Rovnoběžník nakloněný doprava';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Rovnoběžník nakloněný doleva';
  @override
  String get diagramBuilderShapeTrapezoid => 'Lichoběžník';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Obrácený lichoběžník';
  @override
  String get diagramBuilderColour => 'Barva';
  @override
  String get diagramBuilderColourNone => 'Žádná';
  @override
  String get diagramBuilderColourGrey => 'Šedá';
  @override
  String get diagramBuilderColourRed => 'Červená';
  @override
  String get diagramBuilderColourOrange => 'Oranžová';
  @override
  String get diagramBuilderColourYellow => 'Žlutá';
  @override
  String get diagramBuilderColourGreen => 'Zelená';
  @override
  String get diagramBuilderColourTeal => 'Modrozelená';
  @override
  String get diagramBuilderColourBlue => 'Modrá';
  @override
  String get diagramBuilderColourPurple => 'Fialová';
  @override
  String get diagramBuilderColourOther => 'Jiná…';
  @override
  String get diagramBuilderColourCustom => 'Vlastní';
  @override
  String diagramBuilderColourClass(String name) => 'Třída: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Skupiny $count';
  @override
  String get diagramBuilderGroup => 'Skupina';
  @override
  String get diagramBuilderGroupNone => 'Bez skupiny';
  @override
  String get diagramBuilderGroupNew => 'Nová skupina';
  @override
  String diagramBuilderGroupSteps(int count) => 'Kroků uvnitř: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Zatím žádné skupiny. Skupina je rámeček s názvem kolem několika kroků.';
  @override
  String get diagramBuilderDirectionAsChart => 'Stejný jako diagram';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Odebrat tuto skupinu?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Její obsah zůstane. Odeberou se i šipky, které se skupiny dotýkají: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Smazat některé šipky?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Šipka nemůže vést k prázdné skupině ani spojovat skupinu s tím, co je '
      'v ní. Šipek ke smazání: $arrows.';
  @override
  String get diagramBuilderKept => 'Ponecháno, jak je napsáno';
  @override
  String diagramBuilderKeptAfter(String name) => 'Za: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Na začátku';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Alternativy';
  @override
  String get diagramBuilderBlockOpt => 'Volitelné';
  @override
  String get diagramBuilderBlockLoop => 'Smyčka';
  @override
  String get diagramBuilderBlockPar => 'Souběžně';
  @override
  String get diagramBuilderBlockCritical => 'Kritický';
  @override
  String get diagramBuilderBlockBreak => 'Přerušení';
  @override
  String get diagramBuilderBlockRect => 'Barevné pozadí';
  @override
  String get diagramBuilderBlockSection => 'Oddíl';
  @override
  String get diagramBuilderBlockAddSection => 'Přidat oddíl';
  @override
  String diagramBuilderBlockEnd(String block) => 'Konec bloku: $block';
  @override
  String get diagramBuilderBlockWrap => 'Vložit do bloku';
  @override
  String get diagramBuilderActivationStart => 'Stává se aktivním';
  @override
  String get diagramBuilderActivationEnd => 'Už není aktivní';
  @override
  String get diagramBuilderActivity => 'Aktivita';
  @override
  String get diagramBuilderActivityNone => 'Beze změny';
  @override
  String get diagramBuilderActivityReceiver => 'Příjemce se stává aktivním';
  @override
  String get diagramBuilderActivitySender => 'Odesílatel už není aktivní';
  @override
  String get diagramBuilderActivityStray =>
      'Zde nebyl aktivní, proto jiné aplikace s Mermaid tento diagram '
      'odmítnou.';
  @override
  String get diagramBuilderNumbering => 'Čísla zpráv';
  @override
  String get diagramBuilderNumberingOn => 'Zobrazit odtud';
  @override
  String get diagramBuilderNumberingOff => 'Skrýt odtud';
  @override
  String get diagramBuilderNumberingStart => 'První číslo';
  @override
  String get diagramBuilderNumberingStep => 'Číslovat po';
  @override
  String get diagramBuilderBox => 'Rámeček';
  @override
  String get diagramBuilderBoxNone => 'Bez rámečku';
  @override
  String get diagramBuilderBoxNew => 'Nový rámeček';
  @override
  String get diagramBuilderParticipants => 'Kdo se účastní';
  @override
  String get diagramBuilderParticipant => 'Účastník';
  @override
  String get diagramBuilderActor => 'Aktér';
  @override
  String get diagramBuilderName => 'Jméno';
  @override
  String get diagramBuilderMoveLeft => 'Posunout doleva';
  @override
  String get diagramBuilderMoveRight => 'Posunout doprava';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Odebrat tohoto účastníka?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Odebráním se odeberou i zprávy a poznámky, které ho uvádějí: $count.';
  @override
  String get diagramBuilderRemove => 'Odebrat';
  @override
  String get diagramBuilderMessages => 'Zprávy v pořadí';
  @override
  String get diagramBuilderNoMessages => 'Zatím žádné zprávy.';
  @override
  String get diagramBuilderAddMessage => 'Zpráva';
  @override
  String get diagramBuilderAddNote => 'Poznámka';
  @override
  String get diagramBuilderReply => 'Odpověď';
  @override
  String get diagramBuilderMessageKind => 'Styl šipky';
  @override
  String get diagramBuilderMsgRequest => 'Požadavek';
  @override
  String get diagramBuilderMsgLine => 'Čára';
  @override
  String get diagramBuilderMsgDashedLine => 'Přerušovaná čára';
  @override
  String get diagramBuilderMsgCross => 'Křížek';
  @override
  String get diagramBuilderMsgDashedCross => 'Přerušovaný křížek';
  @override
  String get diagramBuilderMsgAsync => 'Asynchronní';
  @override
  String get diagramBuilderMsgDashedAsync => 'Přerušovaná asynchronní';
  @override
  String get diagramBuilderNotePlacement => 'Kde';
  @override
  String get diagramBuilderNoteLeft => 'Vlevo od';
  @override
  String get diagramBuilderNoteRight => 'Vpravo od';
  @override
  String get diagramBuilderNoteOver => 'Nad';
  @override
  String get diagramBuilderNoteAcross => 'Až po';
  @override
  String get diagramBuilderNoteAcrossNone => 'Jen jeden';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Úprava vývojového diagramu';
  @override
  String get diagramBuilderEditTitleSequence => 'Úprava sekvenčního diagramu';
  @override
  String get diagramBuilderEditTitlePie => 'Úprava koláčového grafu';
  @override
  String get diagramBuilderSave => 'Uložit';
  @override
  String get diagramEdit => 'Upravit diagram';
  @override
  String get diagramEditAsText => 'Upravit jako text';
  @override
  String get diagramSaveImage => 'Uložit jako obrázek';
  @override
  String get diagramRefusedTitle => 'Tento diagram zde nelze upravit';
  @override
  String diagramRefusedLine(int line, String reason) => 'Řádek $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Tento diagram má příliš mnoho řádků na pohodlnou úpravu zde. Upravte ho '
      'jako text.';
  @override
  String get diagramRefusedNested =>
      'Tento diagram je uvnitř citace nebo seznamu, kam se editor nedostane. '
      'Upravte ho jako text.';
  @override
  String get diagramChangedTitle => 'Diagram se změnil';
  @override
  String get diagramChangedBody =>
      'Diagram v poznámce není ten, který jste otevřeli: mezitím se změnil. '
      'Uložením byste tuto změnu přepsali.';
  @override
  String get diagramChangedAddBelow => 'Přidat níže jako nový diagram';
  @override
  String get diagramIssueComment => 'Obsahuje komentář (řádek začínající %%).';
  @override
  String get diagramIssueDirective => 'Obsahuje direktivu %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Obsahuje blok front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Obsahuje řádek stylu, který editor nedokáže přiřadit k tomu, co '
      'upravuje (class nebo linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Obsahuje subgraph, který editor nedokáže zachovat: s již použitým '
      'názvem, prázdný se šipkou k němu, nebo směr mimo jakýkoli subgraph.';
  @override
  String get diagramIssueBlock =>
      'Obsahuje else, and, option nebo end, které neodpovídá svému bloku.';
  @override
  String get diagramIssueGroup =>
      'Obsahuje box, který je prázdný nebo v něm není jen řada účastníků '
      'vedle sebe.';
  @override
  String get diagramIssueLifeline =>
      'Účastník v průběhu vzniká nebo zaniká (create nebo destroy).';
  @override
  String get diagramIssueMetadata =>
      'Obsahuje text pro přístupnost, který editor neuchovává.';
  @override
  String get diagramIssueEdge =>
      'Šipka je zapsána ve stylu, který editor nenabízí.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Něco je definováno dvakrát, dvěma různými způsoby.';
  @override
  String get diagramIssueMessageArrow =>
      'Zpráva používá šipku, kterou editor nenabízí.';
  @override
  String get diagramIssueNotePlacement =>
      'Poznámka je umístěna na účastnících způsobem, který editor nenabízí.';
  @override
  String get diagramIssueIdentifier =>
      'Identifikátor nelze zachovat tak, jak je.';
  @override
  String get diagramIssueValue =>
      'Výseč má hodnotu, která není větší než nula.';
  @override
  String get diagramIssueUnknownStatement => 'Editor tento příkaz nezná.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid nedokáže přečíst tento řádek.';
  @override
  String get diagramIssueWrongKind =>
      'Editor nemá pro tento druh diagramu formulář.';
  @override
  String get diagramIssueNotEquivalent =>
      'Editor nedokázal tento diagram zapsat zpět přesně tak, jak je '
      'nakreslen.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Vyžaduje kurzor v koláčovém diagramu, vývojovém diagramu nebo '
      'sekvenčním diagramu';
  @override
  String get commandNeedReadsAloud =>
      'Vyžaduje zařízení, které umí číst nahlas';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Strana $page z $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Strany $first–$last z $pages · $percent %';
  @override
  String get comicLookTitle => 'Vzhled komiksů';
  @override
  String get comicMoreTooltip => 'Další akce pro tento komiks';
  @override
  String get comicProgressHint => 'Klepnutím nebo tažením přejdete na stranu';
  @override
  String get comicAppliesTo => 'Platí pro';
  @override
  String get comicScopeThis => 'Tento komiks';
  @override
  String get comicScopeLibrary => 'Všechny komiksy v této knihovně';
  @override
  String get comicScopeDevice => 'Všechny komiksy otevřené zvenčí';
  @override
  String comicScopeThisHint(String name) => '$name: tyto volby platí jen tady.';
  @override
  String get comicScopeLibraryHint =>
      'Výchozí bod každého komiksu v této knihovně.';
  @override
  String get comicScopeDeviceHint =>
      'Výchozí bod každého komiksu otevřeného mimo knihovnu na tomto zařízení.';
  @override
  String get comicModeTitle => 'Čtení';
  @override
  String get comicModePages => 'Jedna stránka po druhé';
  @override
  String get comicModeStream => 'Souvislý proud';
  @override
  String get comicWidthTitle => 'Šířka stránek';
  @override
  String get comicWidthAutomatic => 'Automatická';
  @override
  String get comicWidthCustom => 'Vlastní';
  @override
  String get comicWidthWindow => 'Celé okno';
  @override
  String get comicWidthHint => 'Na užším displeji ho stránky vyplní.';
  @override
  String get comicAxisTitle => 'Stránky se otáčejí';
  @override
  String get comicAxisHorizontal => 'Vodorovně';
  @override
  String get comicAxisVertical => 'Svisle';
  @override
  String get comicDirectionTitle => 'Směr';
  @override
  String get comicDirectionLtr => 'Zleva doprava';
  @override
  String get comicDirectionRtl => 'Zprava doleva';
  @override
  String get comicSpreadsTitle => 'Dvoustrany';
  @override
  String get comicSpreadsNever => 'Nikdy';
  @override
  String get comicSpreadsWide => 'Na širokém displeji';
  @override
  String get comicSpreadsAlways => 'Vždy';
  @override
  String get comicCoverAloneTitle => 'Obálka samostatně';
  @override
  String get comicCoverAloneHint =>
      'Posune dvojice o stránku, pokud dvojstránky nesedí.';
  @override
  String get comicRecognisedManga => 'Rozpoznáno jako manga podle ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Rozpoznáno jako webtoon';
  @override
  String get comicRecognisedStrips => 'Jeho stránky jsou dlouhé pásy';
  @override
  String get comicUseLibraryLook => 'Použít vzhled knihovny';
  @override
  String get comicUseDeviceLook => 'Použít vzhled komiksů otevřených zvenčí';
  @override
  String get comicLookSubtitle => 'Stránky nebo proud, směr, motiv';
  @override
  String comicPageLabel(int page) => 'Strana $page';
  @override
  String get comicCopyAreaLink => 'Kopírovat odkaz na tuto oblast';
  @override
  String get annotationPictureHint =>
      'Obrázek se vloží do poznámky, uložený ve '
      'složce příloh, s odkazem zpět sem.';
  @override
  String get annotationPictureFailed =>
      'Pro tuto anotaci se nepodařilo vytvořit obrázek.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalogy';
  @override
  String get shelfYourLibrary => 'vaše knihovna';
  @override
  String get featureOffCatalogs => 'Vypnuto: jen knihy samotné knihovny';
  @override
  String get shelfAddCatalog => 'Přidat katalog';
  @override
  String get shelfNoCatalogs =>
      'Zatím žádné katalogy. Přidejte jeden a procházejte jeho knihy.';
  @override
  String get catalogEdit => 'Upravit';
  @override
  String get catalogEditTitle => 'Úprava katalogu';
  @override
  String get catalogRemove => 'Odebrat';
  @override
  String catalogRemoveTitle(String name) => 'Odebrat „$name“?';
  @override
  String get catalogRemoveBody =>
      'Katalog zmizí z knihovny na všech zařízeních a jeho heslo z tohoto. '
      'Již stažené knihy zůstanou.';
  @override
  String get catalogAddressLabel => 'Adresa katalogu';
  @override
  String get catalogName => 'Název';
  @override
  String get catalogPasswordNote =>
      'Heslo zůstává v tomto zařízení, v zabezpečeném úložišti systému. '
      'Název, adresa a uživatel katalogu putují s knihovnou: ostatní zařízení '
      'se ptají jen na heslo.';
  @override
  String get catalogTry => 'Vyzkoušet';
  @override
  String get catalogAdd => 'Přidat';
  @override
  String get catalogPlainWarning =>
      'Adresa je http://: heslo i knihy putují nešifrovaně. V domácí síti '
      'nebo přes VPN to nevadí.';
  @override
  String catalogFound(String title) => 'Katalog OPDS „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'Katalog OPDS „$title“. Žádá uživatele a heslo.';
  @override
  String get catalogNeedsCredentials => 'Katalog žádá uživatele a heslo.';
  @override
  String get catalogCredentialsRefused =>
      'Katalog tohoto uživatele a heslo nepřijal.';
  @override
  String get catalogNotOpds => 'Adresa odpovídá, ale ne katalogem OPDS.';
  @override
  String get catalogNotFound => 'Na této adrese nic není.';
  @override
  String get catalogUnreachable => 'Katalog se nepodařilo zastihnout.';
  @override
  String get catalogAddressEmpty => 'Zadejte adresu katalogu.';
  @override
  String get catalogAddressScheme =>
      'Adresa musí začínat http:// nebo https://.';
  @override
  String get catalogAddressCredentials =>
      'Uživatele a heslo do adresy nepište: mají vlastní pole.';
  @override
  String get catalogAddressInvalid => 'Toto není webová adresa.';
  @override
  String catalogPasswordTitle(String name) => 'Heslo pro „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Toto zařízení zatím nemá heslo pro $user. Zůstane tady, v zabezpečeném '
      'úložišti systému.';
  @override
  String get catalogEnterPassword => 'Zadat heslo';
  @override
  String get catalogBack => 'Zpět';
  @override
  String get catalogSearchHint => 'Hledat v katalogu';
  @override
  String get catalogEmpty => 'Tady nic není.';
  @override
  String get catalogMoreFailed => 'Další stránku se nepodařilo načíst.';
  @override
  String get catalogStateDrm => 'Chráněno DRM: Niman to neumí otevřít';
  @override
  String get catalogStateNoFormat => 'Žádný formát, který Niman otevře';
  @override
  String catalogDownloading(String percent) => 'Stahování $percent %';
  @override
  String get catalogDownloadingUnknown => 'Stahování…';
  @override
  String get catalogFormats => 'Formát';
  @override
  String get catalogFormatNoOpen => 'v Nimanu se neotevře';
  @override
  String catalogFromCatalog(String name) => 'Z katalogu $name';
  @override
  String get catalogDownloadIntoLibrary => 'Stáhnout do knihovny';
  @override
  String get tabShelf => 'Knihy';
  @override
  String get shelfInLibrary => 'V knihovně';
  @override
  String shelfFromCatalog(String name) => 'z $name';
  @override
  String get shelfFromACatalog => 'z katalogu';
  @override
  String get shelfReading => 'Rozečtené';
  @override
  String get shelfAll => 'Vše';
  @override
  String get shelfFound => 'Nalezené';
  @override
  String get shelfUnread => 'Nepřečtené';
  @override
  String get shelfRead => 'Přečtené';
  @override
  String get shelfComics => 'Komiksy';
  @override
  String get shelfKind => 'Formát';
  @override
  String get shelfState => 'Stav čtení';
  @override
  String get shelfRating => 'Hodnocení';
  @override
  String get shelfRatingAny => 'Jakékoli hodnocení';
  @override
  String get shelfRated => 'Hodnocené';
  @override
  String get shelfUnrated => 'Bez hodnocení';
  @override
  String shelfStarsAtLeast(int stars) => '$stars hvězdy a více';
  @override
  String shelfStars(int stars) => '$stars z 5 hvězdiček';

  @override
  String shelfChapters(int count) => '$count kap.';
  @override
  String get shelfWithReview => 'S recenzí';
  @override
  String get shelfWithHighlights => 'Se zvýrazněními';
  @override
  String get shelfOrigin => 'Původ';
  @override
  String get shelfOriginAny => 'Jakýkoli původ';
  @override
  String get shelfInFolderOnly => 'Jen ve složce';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Jakýkoli autor';
  @override
  String get shelfSeries => 'Série';
  @override
  String get shelfSeriesAny => 'Jakákoli série';
  @override
  String get shelfFindName => 'Najít jméno';
  @override
  String get shelfYourRating => 'Vaše hodnocení';
  @override
  String get shelfRatingHint =>
      'Dalším klepnutím na vybranou hvězdičku hodnocení zrušíte';
  @override
  String get shelfReview => 'Recenze';
  @override
  String get shelfReviewHint => 'Jak se vám líbila?';
  @override
  String get shelfReviewWhere =>
      'Uloženo na začátku poznámky s anotacemi knihy';
  @override
  String shelfReadOn(String date) => 'Přečteno $date';
  @override
  String get shelfMarkRead => 'Označit jako přečtené';
  @override
  String get shelfMarkUnread => 'Označit jako nepřečtené';
  @override
  String get shelfReadAgain => 'Číst znovu od začátku';
  @override
  String get shelfBookDetails => 'O knize';
  @override
  String get shelfVerdictFailed => 'Poznámku knihy se nepodařilo zapsat';
  @override
  String get shelfSaveCopy => 'Uložit kopii…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Nepodařilo se u $failed z $total knih';
  @override
  String get shelfTrashOff =>
      'Koš je vypnutý: knihu smazanou zde by nešlo vrátit';
  @override
  String get shelfOpenPlace => 'Otevřít místo';
  @override
  String get shelfSearch => 'Hledat v knihách';
  @override
  String get shelfSearchHint => 'Název nebo autor';
  @override
  String get shelfSort => 'Řadit podle';
  @override
  String get shelfSortLastRead => 'Naposledy čtené';
  @override
  String get shelfSortUnread => 'Nejdřív nepřečtené';
  @override
  String get shelfSortTitle => 'Název';
  @override
  String get shelfSortAdded => 'Datum přidání';
  @override
  String get shelfSortChapters => 'Kapitoly';
  @override
  String get shelfFilters => 'Filtry';
  @override
  String get shelfClearFilters => 'Zrušit filtry';
  @override
  String get shelfNoBooks =>
      'Zatím žádné knihy. Zde se objeví EPUB, PDF a komiksy z knihovny.';
  @override
  String get shelfNoMatch => 'Žádná kniha neodpovídá těmto filtrům.';
  @override
  String get shelfLoadFailed => 'Knihy se nepodařilo načíst.';
  @override
  String get catalogStorageFull => 'V zařízení už není místo.';
  @override
  String get catalogStorageFailed => 'Do složky knihovny nelze zapisovat.';
  @override
  String get catalogDownloadNotBook => 'Katalog neposlal knihu.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ se nepodařilo stáhnout. $reason';
  @override
  String get booksFolderDefault => 'Knihy';
  @override
  String get unknownAuthorFolder => 'Neznámý autor';
  @override
  String get catalogDownloadFolderTitle => 'Složka pro stažené knihy';
  @override
  String get catalogDownloadFolderHint =>
      'Knihy se ukládají sem, do složky pro každého autora.';
  @override
  String get catalogReadOnline => 'Číst online';
  @override
  String get catalogPageNotPicture => 'Katalog neposlal obrázek.';
  @override
  String get catalogPagesNotListed =>
      'Katalog neposlal seznam stránek tohoto komiksu.';
  @override
  String get catalogPublicTitle => 'Veřejné katalogy';
  @override
  String get catalogPublicAdded => 'Přidáno';
  @override
  String get catalogPublicGutenberg =>
      'Bezplatné knihy ve volném užití, v mnoha jazycích';
  @override
  String get catalogPublicTextos =>
      'Bezplatné klasiky literatury ve španělštině';
  @override
  String get catalogPublicWolneLektury =>
      'Bezplatná polská literatura a školní četba';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formát';
  @override
  String get convertHow => 'Jak';
  @override
  String get convertWhere => 'Kam';
  @override
  String get convertHowBooks => 'Jak, u knih';
  @override
  String get convertHowFile => 'Jeden soubor na poznámku';
  @override
  String get convertHowFileDetail => 'Podsložky zůstanou, jak jsou';
  @override
  String get convertHowBook => 'Jedna kniha';
  @override
  String get convertHowBookDetail => 'Každá poznámka je kapitola';
  @override
  String get convertHowZip => 'Vše v jednom zipu';
  @override
  String get convertHowZipDetail => 'Jeden soubor k odeslání';
  @override
  String get convertHowOnePdf => 'Jedno PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Každá poznámka na nové stránce, nejprve obsah';
  @override
  String get convertReasonPdfTooLarge =>
      'Poznámky jsou na jedno PDF příliš velké. Vytvořte zip.';
  @override
  String get convertPerChapterBooks => 'Složka pro každou knihu';
  @override
  String get convertWhereOutsideFiles => 'V nové složce, na místě podle výběru';
  @override
  String get convertWhereOutsideMixed =>
      'Jen soubory poznámek; knihy a stránky se stanou poznámkami knihovny';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Do $folder · klepnutím změníte';
  @override
  String get convertWhereBeside => 'Vedle originálů';
  @override
  String get convertWhereBesideDetail => 'Každý výsledek vedle svého souboru';
  @override
  String convertLeftOut(String names) => 'Není co převádět, vynecháno: $names';
  @override
  String convertKindNotes(int n) => 'Poznámky: $n';
  @override
  String convertKindBooks(int n) => 'Knihy: $n';
  @override
  String convertKindPages(int n) => 'Webové stránky: $n';
  @override
  String get convertOriginalsStay => 'Originály zůstanou na místě.';
  @override
  String get convertCounting => 'Počítání poznámek…';
  @override
  String get convertNoNotes => 'Zde není žádná poznámka k převedení.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Soubor se nepodařilo přečíst.';
  @override
  String get convertReasonPrint => 'Stránku se nepodařilo vytisknout.';
  @override
  String get convertReasonOther => 'S tímto souborem se něco pokazilo.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Zastavit';
  @override
  String get convertStopping => 'Zastavování…';
  @override
  String get convertPaused => 'Pozastaveno, dokud je aplikace na pozadí';
  @override
  String get convertPreparing => 'Příprava…';
  @override
  String get convertBusy => 'Jiný převod už běží.';
  @override
  String get convertReportDone => 'Převod dokončen';
  @override
  String get convertReportProblems => 'Některé soubory nebyly převedeny';
  @override
  String get convertReportStopped => 'Převod zastaven';
  @override
  String get convertReportNone => 'Nic nebylo převedeno';
  @override
  String convertReportConverted(int n) => 'Převedeno: $n';
  @override
  String convertReportIn(String place) => 'V $place';
  @override
  String convertReportFailed(int n) => 'Nepřevedeno: $n';
  @override
  String convertReportNotReached(int n) => 'Nezpracováno: $n';
  @override
  String get convertReportDiskFull =>
      'Disk je plný, zbytek proto nebyl převeden.';
  @override
  String get convertReportNoEngine =>
      'Tiskárna PDF už není k dispozici, zbytek proto nebyl převeden.';
  @override
  String get convertClose => 'Zavřít';
  @override
  String get convertNeedsLibrary => 'Pro převod souborů otevřete knihovnu.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Převod se nezdařil: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Převést…';
  @override
  String get convertLibraryCommand => 'Převést knihovnu…';
  @override
  String get convertBookCommand => 'Převést knihu…';
  @override
  String get convertPageCommand => 'Převést webovou stránku…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Přílohy';
  @override
  String get attachmentsManage => 'Spravovat přílohy';
  @override
  String get attachmentsManageSubtitle =>
      'Všechny soubory knihovny s velikostí a poznámkami, které je používají';
  @override
  String attachmentsSummary(int count, String size) => count == 1
      ? '$count soubor, $size'
      : count >= 2 && count <= 4
      ? '$count soubory, $size'
      : '$count souborů, $size';
  @override
  String get attachmentsNone => 'Zatím žádné přílohy';
  @override
  String get attachmentsImages => 'Obrázky';
  @override
  String get attachmentsAudio => 'Zvuk';
  @override
  String get attachmentsDocuments => 'Dokumenty';
  @override
  String get attachmentsOther => 'Ostatní';
  @override
  String get attachmentsUnused => 'Nepoužité';
  @override
  String get attachmentsDuplicates => 'Duplikáty';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Použito v $notes poznámce' : 'Použito v $notes poznámkách';
  @override
  String attachmentNotes(int notes) => notes == 1
      ? '$notes poznámka'
      : notes >= 2 && notes <= 4
      ? '$notes poznámky'
      : '$notes poznámek';
  @override
  String get attachmentNotUsed => 'Nepoužito';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count nepoužitý soubor, $size'
      : count >= 2 && count <= 4
      ? '$count nepoužité soubory, $size'
      : '$count nepoužitých souborů, $size';
  @override
  String get attachmentsUnusedNone => 'Všechny soubory se používají';
  @override
  String get attachmentsUnusedWait =>
      'Knihovna se ještě načítá. Nepoužité soubory se zobrazí, až to skončí.';
  @override
  String get attachmentsUnusedBooks =>
      'Knihy, PDF a komiksy se zde nikdy nezobrazují.';
  @override
  String get attachmentNoUse => 'Žádné použití nenalezeno';
  @override
  String get attachmentsCheckFirst => 'Nejdřív zkontrolujte';
  @override
  String get attachmentsCheckFirstHint =>
      'Žádný odkaz sem nevede, ale název je v textu některé poznámky.';
  @override
  String attachmentNamedIn(String note) => 'Zmíněno v poznámce $note';
  @override
  String get attachmentNamedInTrash => 'Zmíněno v poznámce v koši';
  @override
  String attachmentsTrashed(int count) => 'Přesunuto do koše: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Trvale smazat $count soubor ($size)?'
      : count >= 2 && count <= 4
      ? 'Trvale smazat $count soubory ($size)?'
      : 'Trvale smazat $count souborů ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Koš je v této knihovně vypnutý, takže soubory nepůjde vrátit. Starší '
      'verze poznámek se nekontrolují: některá je ještě může zmiňovat.';
  @override
  String attachmentsKept(int count) => 'Ponecháno, protože se používá: $count';
  @override
  String get attachmentsNotSaved =>
      'Otevřenou poznámku se nepodařilo uložit, takže se nic nepřesunulo.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups skupina, lze uvolnit $size'
      : groups >= 2 && groups <= 4
      ? '$groups skupiny, lze uvolnit $size'
      : '$groups skupin, lze uvolnit $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Soubory stejné velikosti se přečtou a porovnají.';
  @override
  String get attachmentsDuplicatesFind => 'Najít duplikáty';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Čtení souborů: $done z $total';
  @override
  String get attachmentsDuplicatesNone => 'Žádný soubor tu není dvakrát';
  @override
  String attachmentIdentical(int count, String size) =>
      'Totožné soubory: $count, každý $size';
  @override
  String get attachmentKeepOne => 'Ponechat jeden';
  @override
  String get attachmentsKeepOneHint =>
      'Poznámky, které používají ostatní kopie, budou odkazovat na tu '
      'ponechanou a kopie se přesunou do koše.';
  @override
  String get attachmentsStayTitle => 'Některé kopie zůstávají';
  @override
  String get attachmentUsedElsewhere => 'Použito mimo poznámky';
  @override
  String get attachmentNameUnsure => 'Název nelze vyhledat';
  @override
  String get attachmentsUnusedUnread =>
      'Některé soubory se nepodařilo přečíst, takže nelze určit, které jsou '
      'nepoužité. Nic se nepřesunulo.';
  @override
  String attachmentFrees(String size) => 'Uvolní $size';
  @override
  String get attachmentStayLink => 'Odkaz na soubor nešlo změnit';
  @override
  String get attachmentStayNamed => 'Název je stále v některém textu';
  @override
  String get attachmentStayChanged => 'Už to není stejný soubor';
  @override
  String get attachmentStayFile => 'Soubor se nepodařilo přesunout';
  @override
  String attachmentsUndoLeft(int count) => 'Nepodařilo se vrátit: $count';
  @override
  String attachmentsUnread(int count) => 'Nelze přečíst: $count';

  @override
  String get renameRulesTitle => 'Přejmenovat podle pravidel';

  @override
  String get renameRulesHint => 'Pravidla se použijí shora dolů.';

  @override
  String get renameRulesRecipe => 'Recept';

  @override
  String get renameRulesRecipeDateFirst => 'Datum na začátku';

  @override
  String get renameRulesRecipeNumbered => 'Očíslovat popořadě';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor na začátku';

  @override
  String get renameRulesRecipeNone => 'Žádná pravidla';

  @override
  String get renameRulesRecipeSave => 'Uložit jako recept';

  @override
  String get renameRulesRecipeDelete => 'Smazat recept';

  @override
  String get renameRulesRuleClean => 'Vyčistit';

  @override
  String get renameRulesRuleDate => 'Datum';

  @override
  String get renameRulesRuleCase => 'Velká písmena';

  @override
  String get renameRulesRuleNumber => 'Číslování';

  @override
  String get renameRulesCleanUnderscores => 'Podtržítka na mezery';

  @override
  String get renameRulesCleanSpaces => 'Přebytečné mezery';

  @override
  String get renameRulesCleanCopies => '„(1)“ u kopií';

  @override
  String get renameRulesCleanAccents => 'Diakritika';

  @override
  String get renameRulesDateFormat => 'Zapsat takto';

  @override
  String get renameRulesDateNone => 'Odstranit';

  @override
  String get renameRulesPlace => 'Kde';

  @override
  String get renameRulesPlaceStart => 'Na začátku';

  @override
  String get renameRulesPlaceEnd => 'Na konci';

  @override
  String get renameRulesPlaceStay => 'Kde je';

  @override
  String get renameRulesCaseSentence => 'První písmeno velké';

  @override
  String get renameRulesCaseTitle => 'Každé Slovo Velkým';

  @override
  String get renameRulesCaseLower => 'vše malými';

  @override
  String get renameRulesCaseUpper => 'VŠE VELKÝMI';

  @override
  String get renameRulesFindBroken => 'Výraz není úplný: pravidlo čeká.';

  @override
  String get renameRulesTooSlow => 'Výraz trvá příliš dlouho: změňte ho.';

  @override
  String get renameRulesNumberFrom => 'Začít od';

  @override
  String get renameRulesNumberDigits => 'Číslice';

  @override
  String get renameRulesTwins => 'Kdyby dva soubory měly stejný název';

  @override
  String get renameRulesTwinsNumber => 'Přidat 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Nechat starý název';

  @override
  String get renameRulesTwinNumbered => 'Název obsazen: očíslováno';

  @override
  String get renameRulesTwinLeft => 'Název obsazen: beze změny';

  @override
  String renameRulesLinksFollow(int count) => 'Odkazy, které se upraví: $count';

  @override
  String get renameRulesNothing => 'Žádný název se nemění';

  @override
  String renameRulesDone(int count) => 'Přejmenováno: $count';

  @override
  String get renameRulesUndoAll => 'Vrátit vše';

  @override
  String get renameRulesUndone => 'Názvy jsou zase jako předtím.';

  @override
  String get renameRulesRules => 'Pravidla';

  @override
  String get renameRulesExample => 'Podle příkladu';

  @override
  String get renameRulesExampleHint =>
      'Napište jeden název, jak ho chcete: Niman najde pravidla, která '
      'ho dají.';

  @override
  String get renameRulesExampleAnother => 'Další příklad';

  @override
  String get renameRulesExampleFound => 'Nalezená pravidla';

  @override
  String get renameRulesExampleNone =>
      'Žádné pravidlo tento název nedá: platí jen pro tento soubor.';

  @override
  String get renameRulesExampleEdit => 'Upravit pravidla';

  @override
  String get renameRulesEmpty =>
      'Žádné pravidlo: vyberte recept, nebo pravidlo přidejte.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Server Niman';
  @override
  String get srvPreview =>
      'Server Niman je nový: funguje, ale stále se zkouší. Vaše soubory '
      'zůstávají jako vždy na každém zařízení; mějte jejich zálohu.';
  @override
  String get srvAddress => 'Adresa nebo odkaz';
  @override
  String get srvAddressAbout =>
      'Adresa vašeho vlastního serveru nebo odkaz, který jste dostali: '
      'pozvánka, nebo odkaz vytvořený na jiném vašem zařízení.';
  @override
  String get srvContinue => 'Pokračovat';
  @override
  String get srvSetupAbout =>
      'Tento server je nový. Při spuštění vypsal instalační kód: kdo ho zadá, '
      'stane se vlastníkem serveru.';
  @override
  String get srvSetupCode => 'Instalační kód';
  @override
  String get srvYourName => 'Vaše jméno, jak ho vidí ostatní';
  @override
  String get srvRecoverAbout =>
      'Tento server se už používá. Abyste se s tímto zařízením dostali '
      'dovnitř, vytvořte odkaz na jiném svém zařízení (Synchronizace, „Vaše '
      'zařízení“, „Přidat zařízení“), nebo zde zadejte svůj obnovovací kód.';
  @override
  String srvInvited(String from, String title) => '$from s vámi sdílí „$title“';
  @override
  String get srvJoinMerges =>
      'Co je v této knihovně a co je na serveru, se spojí. Nic se nesmaže: '
      'kde se soubor liší, vyberete vy.';
  @override
  String get srvChooseLibrary => 'Která knihovna';
  @override
  String get srvNewLibrary => 'Tato knihovna, na serveru nová';
  @override
  String srvCopiedLibrary(String path) => 'Kopie knihovny, jaká byla: $path';
  @override
  String get srvRecoveryTitle => 'Obnovovací kód';
  @override
  String get srvRecoveryBody =>
      'Vaše poznámky jsou zašifrované a server je nemůže otevřít. Pokud '
      'přijdete o všechna zařízení, je tento kód jedinou cestou zpět. Napište '
      'si ho na papír; kdo ho má, může číst všechno.';
  @override
  String get srvRecoveryKept => 'Mám ho zapsaný';
  @override
  String get srvRecoveryAbout =>
      'Jediná cesta zpět, pokud přijdete o všechna zařízení';
  @override
  String get srvRecoveryMissing =>
      'Zatím nezapsaný: bez něj ztráta zařízení znamená ztrátu toho, co je na '
      'serveru';
  @override
  String get srvLinkQr => 'Odkaz jako QR kód';
  @override
  String get srvRoleOwner => 'Vlastník';
  @override
  String get srvRoleOwnerAbout => 'Čte, píše a rozhoduje, kdo další se účastní';
  @override
  String get srvRoleEditor => 'Může psát';
  @override
  String get srvRoleEditorAbout => 'Čte a mění všechno';
  @override
  String get srvRoleReader => 'Může číst';
  @override
  String get srvRoleReaderAbout => 'Čte a nemůže nic změnit';
  @override
  String get srvPeople => 'Lidé';
  @override
  String srvYou(String name) => '$name (vy)';
  @override
  String get srvThroughLibrary => 'z knihovny';
  @override
  String get srvInvite => 'Pozvat někoho';
  @override
  String get srvInviteAbout => 'Odkaz pro jednu osobu, platí tři dny';
  @override
  String get srvInviteRole => 'Co smí tato osoba dělat?';
  @override
  String srvInviteTitle(String title) => 'Pozvánka do „$title“';
  @override
  String get srvInviteBody =>
      'Pošlete tento odkaz jedné osobě: funguje jednou, do tří dnů. Vloží se '
      'v Nimanu do Synchronizace, Server Niman.';
  @override
  String get srvChangeRole => 'Změnit, co smí tato osoba dělat';
  @override
  String srvRemovePersonTitle(String name) => 'Odebrat $name?';
  @override
  String get srvRemovePersonBody =>
      'Od této chvíle nedostane nic nového. Co už na svých zařízeních má, tam '
      'zůstane.';
  @override
  String get srvLeave => 'Opustit tuto knihovnu';
  @override
  String get srvLeaveAbout =>
      'Přestane se s tímto zařízením synchronizovat. Vaše soubory zde '
      'zůstanou.';
  @override
  String get srvDevices => 'Vaše zařízení';
  @override
  String get srvDevicesAbout => 'Přidejte další, nebo odeberte ztracené';
  @override
  String get srvThisDevice => 'Toto zařízení';
  @override
  String get srvUnnamedDevice => 'Zařízení beze jména';
  @override
  String srvSeen(String when) => 'Naposledy zde: $when';
  @override
  String get srvAddDevice => 'Přidat zařízení';
  @override
  String get srvAddDeviceAbout =>
      'Odkaz pro další vaše zařízení, platí půl hodiny';
  @override
  String get srvAddDeviceBody =>
      'Otevřete Niman na druhém zařízení, Synchronizace, Server Niman, a '
      'vložte tento odkaz, nebo na něj namiřte fotoaparát. Dává přístup ke '
      'všemu, co na serveru máte: nikomu ho neposílejte.';
  @override
  String get srvRemoveDevice => 'Odebrat toto zařízení';
  @override
  String get srvRemoveDeviceBody =>
      'Už se nebude moci synchronizovat a vaše klíče se změní. Dostanete nový '
      'obnovovací kód: starý přestane platit.';
  @override
  String get srvConnected => 'Připojeno';
  @override
  String get srvNotConnected => 'Nepřipojeno';
  @override
  String get srvSharedFolder => 'Sdílená složka';
  @override
  String get srvSharedNote => 'Sdílená poznámka';
  @override
  String get srvShareAction => 'Sdílet…';
  @override
  String get srvShare => 'Sdílet';
  @override
  String srvShareTitle(String name) => 'Sdílet „$name“?';
  @override
  String get srvShareFolderBody =>
      'Zůstane ve vaší knihovně tam, kde je, se vším, co obsahuje. Pak '
      'pozvete lidi, každého ke čtení, nebo k psaní.';
  @override
  String get srvShareNoteBody =>
      'Zůstane ve vaší knihovně tam, kde je, a obrázky, které zobrazuje, jdou '
      's ní. Pak pozvete lidi, každého ke čtení, nebo k psaní.';
  @override
  String get srvUnshare => 'Přestat sdílet';
  @override
  String get srvUnshareAbout =>
      'Všichni ostatní ztratí přístup; co už na svých zařízeních mají, tam '
      'zůstane. Ve vaší knihovně se nic nezmění.';
  @override
  String get srvPage => 'Stránka serveru';
  @override
  String get srvPageAbout =>
      'Stav, statistiky a nastavení serveru v prohlížeči';
  @override
  String get srvLiveTitle => 'Psát společně naživo';
  @override
  String get srvLiveAbout =>
      'Když je poznámka otevřená na dvou místech, vidí každý písmena a kurzor '
      'toho druhého';
  @override
  String srvLiveWith(String names) => 'Právě zde: $names';
  @override
  String get srvReadOnly => 'Tuto poznámku můžete číst, ne měnit';
  @override
  String get srvPlainTitle => 'Čitelná kopie na serveru';
  @override
  String get srvPlainAbout =>
      'Server zapisuje soubory také do složky, k otevření a zálohování. Kdo '
      'server spravuje, může je číst.';
  @override
  String get srvPlainOff =>
      'Složka se ze serveru smaže a knihovna dostane nový klíč.';
  @override
  String get srvVersions => 'Na serveru';
  @override
  String get srvVersionsAbout => 'Verze ze všech zařízení';
  @override
  String get srvDeleted => 'Smazané na serveru';
  @override
  String get srvDeletedAbout =>
      'Soubory smazané z kteréhokoli zařízení, které lze vzít zpět';
  @override
  String srvRestored(String path) => 'Obnoveno: $path';
  @override
  String get srvEraseBody =>
      'Soubor a všechny jeho verze se ze serveru smažou a nikdo je nemůže '
      'vzít zpět.';
  @override
  String get srvNothing => 'Nic tu není';
  @override
  String get srvErrorOffline => 'Server neodpovídá.';
  @override
  String get srvErrorNoAccount => 'Server toto zařízení nezná, nebo už ne.';
  @override
  String get srvErrorLinkGone =>
      'Tento odkaz už byl použit, nebo je příliš starý. Požádejte o jiný.';
  @override
  String get srvErrorWrongCode => 'Tento kód neplatí, nebo už ne.';
  @override
  String get srvErrorWrongRecovery =>
      'Toto není obnovovací kód tohoto serveru.';
  @override
  String get srvErrorAlreadySetUp => 'Tento server už má vlastníka.';
  @override
  String get srvErrorAlreadyIn => 'Už jste uvnitř.';
  @override
  String get srvErrorLastOwner =>
      'Musí zůstat alespoň jeden vlastník. Nejprve udělejte vlastníkem někoho '
      'jiného.';
  @override
  String get srvErrorCreating =>
      'Na tomto serveru může knihovny přidávat jen jeho vlastník. Požádejte o '
      'pozvánku.';
  @override
  String get srvErrorFull => 'Knihovna už nemá na serveru místo.';
  @override
  String get srvErrorSharedAlready =>
      'Něco uvnitř se už sdílí. Nejprve to přestaňte sdílet.';
  @override
  String get srvErrorRights => 'Tohle zde nesmíte.';
  @override
  String get srvErrorVersion =>
      'Verze aplikace a serveru jsou příliš vzdálené. Aktualizujte tu starší.';
  @override
  String get srvErrorNotAServer => 'Na této adrese není žádný server Niman.';
  @override
  String srvErrorOther(String why) => 'Nepovedlo se: $why';
  @override
  String get sealTitle => 'Šifrování na tomto zařízení';
  @override
  String get sealAbout =>
      'Soubory této knihovny jsou na tomto zařízení zašifrované a otevře je '
      'jen Niman, s heslem.';
  @override
  String get sealAboutOthers =>
      'Jiné programy je zde už neotevřou a názvy souborů a složek lze stále '
      'číst. Vaše ostatní zařízení a server se nemění.';
  @override
  String get sealAboutForget =>
      'Bez hesla už tyto soubory nikdo neotevře. Zapište si ho.';
  @override
  String get sealAboutLess =>
      'Widgety z této knihovny nic neukazují a připomínky neříkají, čeho se '
      'týkají.';
  @override
  String get sealAgain => 'Heslo ještě jednou';
  @override
  String get sealDiffer => 'Hesla nejsou stejná.';
  @override
  String get sealShort => 'Použijte alespoň 8 znaků.';
  @override
  String get sealWrong => 'Toto není správné heslo.';
  @override
  String get sealKeep => 'Na tomto zařízení otevírat bez ptaní';
  @override
  String get sealKeepAbout =>
      'Klíč uchovává systém. Kdo může používat toto zařízení, může knihovnu '
      'otevřít.';
  @override
  String get sealStart => 'Zašifrovat knihovnu';
  @override
  String get sealWorking => 'Šifrují se soubory';
  @override
  String get sealOpening => 'Odebírá se šifrování';
  @override
  String get sealWait =>
      'Nechte Niman otevřený. Při přerušení se nic neztratí: bude se '
      'pokračovat při příštím otevření knihovny.';
  @override
  String sealProgress(String done, String all) => '$done z $all souborů';
  @override
  String get sealDone => 'Knihovna je zašifrovaná.';
  @override
  String get sealUndone => 'Knihovna už není zašifrovaná.';
  @override
  String sealLeft(String files) =>
      'Tyto soubory nešlo změnit a jsou, jaké byly: $files';
  @override
  String sealAsk(String name) => '„$name“ je zašifrovaná';
  @override
  String get sealOthers => 'Jiné knihovny';
  @override
  String get sealLock => 'Zamknout teď';
  @override
  String get sealLockAbout => 'Zavře knihovnu a příště se zeptá na heslo';
  @override
  String get sealChange => 'Změnit heslo';
  @override
  String get sealNew => 'Nové heslo';
  @override
  String get sealChanged => 'Heslo bylo změněno.';
  @override
  String get sealStop => 'Odebrat šifrování';
  @override
  String get sealStopAbout =>
      'Kdo může používat toto zařízení, bude moci soubory znovu číst.';
  @override
  String get sealReminder => 'Připomínka';
  @override
  String get sealReminderAbout => 'Přečtete si ji v Nimanu.';
  @override
  String get sealCopied =>
      'Toto je čitelná kopie: co v ní změníte, se do knihovny nevrátí.';
  @override
  String srvOutside(String files) =>
      'Její poznámky zobrazují soubory, které v ní nejsou: $files. Lidé, se '
      'kterými ji sdílíte, by je neviděli.';
  @override
  String get srvBringIn => 'Přesunout je do ní a sdílet';
  @override
  String get srvShareWithout => 'Sdílet bez nich';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ je sdílená: všichni v ní uvidí, co tam přesunete.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ je sdílená: co z ní přesunete pryč, zmizí lidem, se kterými '
      'ji sdílíte.';
  // End of the sync server.
}
