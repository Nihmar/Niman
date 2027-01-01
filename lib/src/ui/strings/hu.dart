// The Hungarian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class HungarianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'január',
    'február',
    'március',
    'április',
    'május',
    'június',
    'július',
    'augusztus',
    'szeptember',
    'október',
    'november',
    'december',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'febr',
    'márc',
    'ápr',
    'máj',
    'jún',
    'júl',
    'aug',
    'szept',
    'okt',
    'nov',
    'dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'hétfő',
    'kedd',
    'szerda',
    'csütörtök',
    'péntek',
    'szombat',
    'vasárnap',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'h',
    'k',
    'sze',
    'cs',
    'p',
    'szo',
    'v',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Kuka';
  @override
  String get trashOpenTitle => 'Kuka megnyitása';
  @override
  String get trashUseTitle => 'Kuka használata';
  @override
  String get trashSubtitle => 'Kikapcsolva a törlés végleges';
  @override
  String get trashAutoEmptyTitle => 'Kuka automatikus ürítése';
  @override
  String get trashAutoEmptySubtitle =>
      'A régebbi törlések véglegesen eltűnnek a könyvtár megnyitásakor';
  @override
  String trashAutoEmptyValue(int days) => days == 0 ? 'Soha' : '$days nap';
  @override
  String get debugLogsTitle => 'Hibakeresési naplók';
  @override
  String get debugLogsSubtitle =>
      'Az alkalmazás eseményeinek bufferingje a memóriában';
  @override
  String get lineNumbersTitle => 'Sorszámozás';
  @override
  String get lineNumbersSubtitle =>
      'Sorszámok megjelenítése a jegyzet szerkesztőben';
  @override
  String get readableLineLengthTitle => 'Olvasható sorhossz';
  @override
  String get readableLineLengthSubtitle =>
      'A jegyzet szövege középre igazított oszlopban maradjon az ablak teljes '
      'szélessége helyett';
  @override
  String get noteColumnWidthTitle => 'Oszlopszélesség';
  @override
  String get noteColumnWidthSubtitle =>
      'Milyen széles a jegyzet oszlopa; a 100% az alapértelmezett';
  @override
  String get keyboardOnOpenTitle => 'Billentyűzet megnyitáskor';
  @override
  String get keyboardOnOpenSubtitle =>
      'Megjeleníti a billentyűzetet, amint megnyílik egy jegyzet. Kikapcsolva '
      'csak az első érintésre.';
  @override
  String get editorKindSource => 'Markdown forrás';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'A szöveg a jeleivel együtt, például # és **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Formázott szöveg, helyben szerkesztve';
  @override
  String get editorKindLastOn =>
      'Legalább egy szerkesztőnek bekapcsolva kell maradnia';
  @override
  String get settingsFolderToCreate => 'létrehozandó';
  @override
  String get settingsFolderOnUse =>
      'A hiányzó mappa akkor jön létre, amikor először szükség van rá.';
  @override
  String get settingsFolderIsFile => 'Van ilyen nevű fájl';
  @override
  String get settingsFolderUnreadable => 'Nem olvasható';
  @override
  String get settingsSearchHint => 'Keresés a beállításokban';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 beállítás található' : '$count beállítás található';
  @override
  String get settingsSearchNothing =>
      'Nincs ilyen nevű beállítás. Próbálj rövidebb szót, vagy nyisd meg:';
  @override
  String get settingsSearchFeaturesHint => 'Minden, ami bekapcsolható';
  @override
  String get settingsWordsThemes =>
      'sötét, világos, sötét téma, éjszakai mód, színek';
  @override
  String get settingsWordsTextSize =>
      'nagy szöveg, kis szöveg, nagyítás, zoom, nagyobb betűk';
  @override
  String get settingsWordsSpelling =>
      'helyesírás, elütések, hibák, piros aláhúzás';
  @override
  String get settingsWordsSync =>
      'biztonsági mentés, felhő, jelszó, fiók, más eszközök';
  @override
  String get settingsWordsShortcuts =>
      'billentyűk, billentyűkombinációk, gyorsbillentyűk, billentyűzet';
  @override
  String get settingsWordsFolders => 'útvonal, hely, hová kerülnek a fájlok';
  @override
  String get settingsWordsClock => 'óra, pontos idő';
  @override
  String get settingsWordsTray => 'kis méret, háttér, ikon, bezárás gomb';
  @override
  String get settingsWordsFeatures =>
      'előbeállítás, bekapcsolás, kikapcsolás, elrejtés, egyszerűsítés';
  @override
  String get settingsWordsAbout =>
      'névjegy, verzió, információ, súgó, hiba bejelentése';
  @override
  String get settingsWordsProperties => 'metaadatok, fejléc, mezők';
  @override
  String get settingsWordsOcr => 'beolvasás, fénykép, szöveg képekből';
  @override
  String get settingsWordsTranscription =>
      'hang, diktálás, beszédből szöveg, felvétel';
  @override
  String get settingsWordsTrash =>
      'helyreállítás, visszaállítás, törölt jegyzetek, régi verziók';
  @override
  String get settingsWordsReminders =>
      'értesítések, figyelmeztetések, ébresztő';
  @override
  String get settingsWordsNavigation => 'alsó sáv, lapok, menü, kezdőlap';
  @override
  String get settingsWordsStudy =>
      'tanulókártyák, időközönkénti ismétlés, paklik, ismétlés';
  @override
  String get settingsWordsIndex =>
      'javítás, hiányzó jegyzetek, a keresés nem talál';
  @override
  String get settingsWordsDictionaries =>
      'jelentés, meghatározás, szó keresése, szókincs';
  @override
  String get settingsToggleOn => 'Be';
  @override
  String get settingsToggleOff => 'Ki';
  @override
  String settingTurnOnFirst(String setting) =>
      'Először kapcsold be ezt: „$setting”';
  @override
  String get switchToWysiwygTooltip => 'Váltás WYSIWYG szerkesztőre';
  @override
  String get switchToSourceTooltip => 'Váltás Markdown forrásra';
  @override
  String get switchToSourceLabel => 'Forrás';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Megjelenés és olvasás';
  @override
  String get settingsSectionEditor => 'Szerkesztő';
  @override
  String get settingsEditorLook => 'A szerkesztő megjelenése';
  @override
  String get settingsEditorTidy => 'A Markdown rendbetétele';
  @override
  String get settingsSectionReminders => 'Emlékeztetők';
  @override
  String get keyboardShortcutsTitle => 'Billentyűparancsok';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Könyvtár $name';
  @override
  String get settingsGroupLibraryHint => 'csak ehhez a könyvtárhoz van';
  @override
  String get settingsGroupAppHint => 'minden könyvtárra érvényes';
  @override
  String get settingsAreaGeneral => 'Általános';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Nyelv, értesítési terület, frissítések' : 'Nyelv, frissítések';
  @override
  String get settingsAreaHelp => 'Súgó és infó';
  @override
  String get settingsHelpHint =>
      'Parancsok, Markdown puska, változási napló, diagnosztika';
  @override
  String get settingsAppearanceHint => 'Szöveg, könyvek, képregények';
  @override
  String get settingsSectionDiagnostics => 'Diagnosztika';
  @override
  String get settingsAreaJournal => 'Napló és naptár';
  @override
  String get settingsJournalHint => 'Bejegyzések, események, emlékeztetők';
  @override
  String get settingsAreaIndex => 'Index és keresés';
  @override
  String get settingsIndexHint => 'PDF-ek és könyvek, az index javítása';
  @override
  String get settingsSectionSearchMisses =>
      'Ha a keresés nem talál egy jegyzetet';
  @override
  String get reindexSubtitle =>
      'Újra beolvassa a jegyzeteket a lemezről. Először ezt próbáld.';
  @override
  String get rebuildIndexSubtitle => 'Nulláról kezdi. A jegyzetekhez nem nyúl.';
  @override
  String get settingsAreaTransfer => 'Importálás, átalakítás, exportálás';
  @override
  String get settingsSectionImport => 'Importálás';
  @override
  String get settingsSectionConvert => 'Átalakítás';
  @override
  String get settingsSectionCalendars => 'Naptárak';
  @override
  String get settingsScopeDevice => 'csak ezen az eszközön';
  @override
  String get settingsScopeLibrary => 'ehhez a könyvtárhoz, minden eszközön';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Mappák és útvonalak';
  @override
  String get settingsAreaTrashHistory => 'Kuka és kronológia';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Csatlakoztatott fizikai billentyűzet szükséges';
  @override
  String get settingsSectionUpdates => 'Frissítések';
  @override
  String get autoUpdateTitle => 'Automatikus frissítések';
  @override
  String get autoUpdateSubtitle =>
      'GitHub Releases ellenőrzése indításkor és 6 óránként';
  @override
  String get checkForUpdatesTitle => 'Frissítések keresése';
  @override
  String updateAvailableMessage(Object version) => 'Elérhető a Niman $version';
  @override
  String get updateUpToDate => 'A Niman naprakész';
  @override
  String get updateNoneFound => 'Még nincs új verzió';
  @override
  String get updateCheckFailed => 'A frissítések ellenőrzése nem sikerült';
  @override
  String get updateInstallerStarted => 'A telepítő elindult';
  @override
  String updateDownloading(Object percent) => 'Letöltés… $percent%';
  @override
  String get updateLater => 'Később';
  @override
  String get updateInstallPermissionTitle =>
      'Engedélyezze a frissítés telepítését';
  @override
  String get updateInstallPermissionBody =>
      'Az Android egyszer rákérdez, mielőtt a Niman telepítheti a saját '
      'frissítéseit. Kapcsolja be a Niman számára az „Engedélyezés ebből a '
      'forrásból” beállítást, majd térjen vissza: a telepítés folytatódik.';
  @override
  String get updateOpenSettings => 'Beállítások megnyitása';
  @override
  String get updateInstallerFailed => 'A telepítő nem nyílt meg';
  @override
  String get updateInstallPermissionMissing =>
      'A frissítés addig nem telepíthető, amíg a Niman nem kap '
      'engedélyt alkalmazások telepítésére. A letöltött fájl '
      'megmarad: a „Letöltés” újbóli letöltés nélkül telepíti.';
  @override
  String get updateReleasePage => 'Kiadási oldal';
  @override
  String get updateTestingBuild =>
      'A tesztverziók nem frissülnek maguktól: a következőt kézzel telepítse.';
  @override
  String get updateFromAppStore => 'Az App Store naprakészen tartja a Nimant.';
  @override
  String get updateFromReleasePage =>
      'Számítógépen a Niman nem frissíti magát: töltsd le az új verziót '
      'a GitHubról, és telepítsd úgy, ahogy ezt.';
  @override
  String get settingsSpellCheckTitle => 'Helyesírásellenőrzés';
  @override
  String get settingsSpellCheckSubtitle =>
      'A helyesírási hibák aláhúzása írás közben.';
  @override
  String get spellCheckDictionaryTitle => 'Szótár';
  @override
  String get spellCheckDictionarySystem => 'Rendszer alapértelmezése';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Szótárválasztás';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Válaszd ki az összes nyelvet, amelyben a könyvtár íródott. Ha egy '
      'kiválasztott szótár ismeri, a szó átmegy; kiválasztás nélkül a '
      'rendszer nyelve dönt.';
  @override
  String get spellCheckNoDictionaries =>
      'Nem található szótár ezen a rendszeren.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Helyesírásellenőrzés';
  @override
  String get spellCheckTitle => 'Helyesírás';
  @override
  String get spellCheckEmpty => 'Nincs helyesírási hiba.';
  @override
  String get spellLanguageLabel => 'A jegyzet nyelve';
  @override
  String get spellLanguageAuto => 'A könyvtár nyelvei';
  @override
  String get spellLanguageMissing =>
      'Ehhez a nyelvhez nincs szótár: a jegyzetet nem ellenőrzi.';
  @override
  String get spellCheckUnavailable =>
      'A hunspell nincs telepítve ezen a rendszeren.';
  @override
  String get spellCheckNoSuggestions => 'Nincs javaslat';
  @override
  String spellCheckCount(int count) => '$count ellenőrizendő';
  @override
  String spellCheckLine(int line) => '$line. sor';
  @override
  String get addWordToDictionary => 'Hozzáadás a szótárhoz';
  @override
  String get spellCheckIgnore => 'Kihagyás';

  @override
  String indentWidthValue(int spaces) => '$spaces szóköz';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Világosság';
  @override
  String get themeBrightnessSubtitle =>
      'Világos, sötét vagy a készülék beállítása';
  @override
  String get themeBrightnessSystem => 'Rendszer';
  @override
  String get themeBrightnessDay => 'Világos';
  @override
  String get themeBrightnessNight => 'Sötét';
  @override
  String get themeTitle => 'Téma';
  @override
  String get themePaletteSystem => 'Rendszer';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Témák';
  @override
  String get themesInUse => 'Használatban';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Új motívum';
  @override
  String get themeNewName => 'Név';
  @override
  String get themeNewStartFrom => 'Kiindulás';
  @override
  String get themeNewRandom => 'Véletlen színek';
  @override
  String get themeNameTaken => 'Már van ilyen nevű motívum';
  @override
  String themeDeleteBody(String name) =>
      'Törli a(z) „$name” motívumot? A színei végleg elvesznek.';
  @override
  String get themeDuplicate => 'Duplikálás';
  @override
  String get themeMenuTooltip => 'Motívumműveletek';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Szerkesztés';
  @override
  String get themeEditorTitle => 'Motívum szerkesztése';
  @override
  String get themeEditorChrome => 'Felület';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Feladatlisták (todo.txt)';
  @override
  String get themeEditorCalendar => 'Naptár';
  @override
  String get calendarNewEvent => 'Új esemény';
  @override
  String get calendarAdd => 'Hozzáadás';
  @override
  String get calendarEndOptional => 'Befejezés (nem kötelező)';
  @override
  String get calendarRemindMe => 'Emlékeztetés';
  @override
  String calendarRemindBefore(int minutes) => '$minutes perccel előbb';
  @override
  String get calendarLinePreview => 'A sor, ahogy íródni fog';
  @override
  String get calendarAddEvent => 'Esemény hozzáadása';
  @override
  String get calendarOpenInFile => 'Megnyitás a calendar.txt fájlban';
  @override
  String calendarReminderAt(String time) => 'Emlékeztető $time-kor';
  @override
  String get calendarEndsNever => 'Soha nem ér véget';
  @override
  String calendarEndsOn(String date) => '$date napon ér véget';
  @override
  String get calendarSkipAction => 'Kihagyás';
  @override
  String get calendarScopeEditTitle => 'Ismétlődő esemény szerkesztése';
  @override
  String get calendarScopeDeleteTitle => 'Ismétlődő esemény törlése';
  @override
  String get calendarScopeThis => 'Ez az esemény';
  @override
  String get calendarScopeFollowing => 'Ez és a következő események';
  @override
  String get calendarScopeAll => 'Minden esemény';
  @override
  String get calendarEventDay => 'Nap';
  @override
  String get journalCalendarTitle => 'Naptár';
  @override
  String get journalCalendarNewTabTitle => 'Bejegyzések megnyitása új lapon';
  @override
  String get journalCalendarNewTabSubtitle =>
      'A naptárból megnyitott bejegyzés saját lapot kap, és nem a '
      'megnyitott jegyzet helyére kerül. Telefonon amúgy is minden '
      'jegyzet nyitva marad.';
  @override
  String get journalEventTimesTitle => 'Eseményidők';
  @override
  String get journalEventTimesSubtitle =>
      'Ahogy a fájlban szerepel, vagy óraként az Ön időzónájában';
  @override
  String get journalEventTimesWritten => 'Ahogy szerepel';
  @override
  String get journalEventTimesClock => 'Óra';
  @override
  String get themeEditorRolesHint =>
      'Minden szín neve az exportált fájlban szereplő név';
  @override
  String get themeEditorDiscardTitle => 'Módosítások elvetése';
  @override
  String get themeEditorDiscardBody =>
      'A módosított színek nem kerülnek mentésre';
  @override
  String get themeEditorDiscard => 'Elvetés';
  @override
  String get themeEditorBadColor => 'Használj #RRGGBB alakot';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportálás';
  @override
  String themeExportDone(String where) => 'Motívum exportálva ide: $where';
  @override
  String themeFileFailed(String error) =>
      'A motívumot nem sikerült átmozgatni: $error';
  @override
  String get themeImport => 'Importálás';
  @override
  String get themeImportInvalid => 'Ez a fájl nem Niman-motívum';
  @override
  String themeImportVersion(int version) =>
      'Ez a motívum újabb Nimanból származik (verzió: $version)';
  @override
  String themeImportBadRole(String role) =>
      'A fájl nem ad színt ehhez: „$role”';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Felületi szövegméret';
  @override
  String get uiTextScaleSubtitle =>
      'Fák, fülek, dialógusok; a rendszer beállítása fölé';
  @override
  String get noteTextScaleTitle => 'Jegyzet szövegmérete';
  @override
  String get noteTextScaleSubtitle =>
      'A szerkesztő és az előnézet mindig azonos';
  @override
  String get sourceFontTitle => 'Forrásszerkesztő betűtípusa';
  @override
  String get sourceFontSubtitle =>
      'A forráspanel betűtípusa; az előnézet a jegyzet sajátját tartja meg';
  @override
  String get sourceFontMonospace => 'Fix szélességű';
  @override
  String get sourceFontSansSerif => 'Talpak nélkül';
  @override
  String get sourceFontSerif => 'Talpas';
  @override
  String get epubLookTitle => 'Könyvek megjelenése';
  @override
  String get epubLookSubtitle =>
      'Az EPUB könyvek témája, betűtípusa és szövegmérete, a jegyzetektől '
      'külön';
  @override
  String get epubSameAsApp => 'Mint az alkalmazás';
  @override
  String get epubFontTitle => 'Betűtípus';
  @override
  String get epubFontSerif => 'Talpas';
  @override
  String get epubFontSans => 'Talpatlan';
  @override
  String get epubFontMono => 'Fix szélességű';
  @override
  String get epubTextSizeTitle => 'Szövegméret';
  @override
  String get epubScopeThis => 'Ez a könyv';
  @override
  String get epubScopeAll => 'Minden könyv';
  @override
  String get epubScopeThisHint =>
      'Az itteni változtatások csak erre a könyvre érvényesek';
  @override
  String get epubScopeAllHint => 'A saját beállítás nélküli könyvekhez';
  @override
  String get epubUseSharedLook => 'Az összes könyv értékeinek használata';
  @override
  String get epubThemeForAll => 'Ez a lap minden könyvre érvényes';
  @override
  String get epubTwoPagesTitle => 'Két oldal széles képernyőn';
  @override
  String get epubHyphenateTitle => 'Elválasztás';
  @override
  String get epubHyphenateMissing =>
      'Ennek a könyvnek a nyelvéhez nem érhető el';
  @override
  String get epubIndentTitle => 'Első sor behúzása';
  @override
  String get epubWeightTitle => 'A szöveg vastagsága';
  @override
  String get epubWeightOnlyLiterata => 'Csak Literatával';
  @override
  String get epubTabText => 'Szöveg';
  @override
  String get epubTabParagraphs => 'Bekezdések';
  @override
  String get epubTabPage => 'Oldal';
  @override
  String get epubLetterSpacingTitle => 'Betűköz';
  @override
  String get epubWordSpacingTitle => 'Szóköz mérete';
  @override
  String get epubLineSpacingTitle => 'Sorköz';
  @override
  String get epubParagraphSpacingTitle => 'Bekezdések közötti hely';
  @override
  String get epubMarginTitle => 'Margók';
  @override
  String get epubColumnAsNotes => 'Mint a jegyzeteké';
  @override
  String get epubJustifyTitle => 'Sorkizárt szöveg';
  @override
  String get epubSpacingNone => 'Nincs';
  @override
  String get epubResetTab => 'A lap visszaállítása';
  @override
  String get epubColumnFull => 'A szöveg már kitölti a képernyőt';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      'A könyv $percent%-a · $chapter./$chapters fejezet';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Fejezet ≈ $chapter · Könyv ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes perc' : '$hours óra $minutes perc';
  @override
  String get epubProgressShowBook => 'A könyvbeli haladás mutatása';
  @override
  String get epubProgressShowTime => 'A hátralévő idő mutatása';
  @override
  String get epubProgressShowChapter => 'A fejezetbeli haladás mutatása';
  @override
  String get epubMoreTooltip => 'Továbbiak ehhez a könyvhöz';

  @override
  String get epubEditAction => 'Szöveg szerkesztése';

  @override
  String get epubEditFromHere => 'Szerkesztés innen';

  @override
  String get epubEditPreviousChapter => 'Előző fejezet';

  @override
  String get epubEditNextChapter => 'Következő fejezet';

  @override
  String get epubEditChecking =>
      'Annak ellenőrzése, hogy a könyv szerkeszthető-e…';

  @override
  String get epubEditNeedsLibrary =>
      'A szerkesztéshez add hozzá a könyvet a könyvtárhoz.';

  @override
  String get epubEditProtected => 'Ez a könyv védett (DRM): nem szerkeszthető.';

  @override
  String get epubEditSigned =>
      'Ezt a könyvet a kiadó aláírta: egy módosítás megtörné az aláírást.';

  @override
  String get epubEditUnsupportedZip =>
      'Ennek a könyvnek a fájlja úgy épül fel, hogy nem írható át '
      'biztonságosan.';

  @override
  String get epubEditNotABook => 'Ez a fájl nem EPUB-könyv.';

  @override
  String get epubEditUnreadable =>
      'Ezt a könyvet nem sikerült elolvasni az ellenőrzéshez.';

  @override
  String epubEditLocked(String reason) => 'Csak olvasható: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Ez a fejezet nem szerkeszthető: $reason';

  @override
  String epubEditChanged(int count) =>
      count == 0 ? 'Nincs módosítás' : '$count bekezdés módosítva';

  @override
  String get epubEditDraftKept => 'Piszkozat az eszközön megőrizve';

  @override
  String epubEditStrip(int count) => '$count bekezdés mentésre vár';

  @override
  String get epubEditStripMerged =>
      'A könyv megváltozott, miután megírtad ezeket a módosításokat. Ott, '
      'ahol a szöveg ugyanaz, újra alkalmaztuk őket.';

  @override
  String get epubEditContinue => 'Szerkesztés folytatása';

  @override
  String get epubEditDiscard => 'Elvetés';

  @override
  String get epubEditDiscardTitle => 'Elveted a módosításokat?';

  @override
  String get epubEditDiscardBody =>
      'A könyv nem mentett módosításai elvesznek. Ez nem vonható vissza.';

  @override
  String epubEditUnplacedBanner(int count) =>
      '$count bekezdésed nem helyezhető el a megváltozott könyvben';

  @override
  String get epubEditShow => 'Megjelenítés';

  @override
  String get epubEditUnplacedTitle => 'Elhelyezhetetlen bekezdések';

  @override
  String get epubEditUnplacedBody =>
      'A könyv megváltozott, miután megírtad ezeket. Itt maradnak, amíg a '
      'helyükre nem teszed őket, vagy el nem veted őket.';

  @override
  String get epubEditCopy => 'Másolás';

  @override
  String get epubEditDismiss => 'Elvetés';

  @override
  String get epubEditBookChanged =>
      'A könyv megváltozott a lemezen a megnyitása óta. Újraolvassuk.';

  @override
  String get epubEditLoadFailed =>
      'Ez a fejezet nem nyitható meg szerkesztésre.';

  @override
  String epubEditEditorLabel(String chapter) => 'Szerkesztés: $chapter';

  @override
  String get epubEditLineBreak => 'Sortörés a bekezdésben';

  @override
  String get epubEditNewParagraph => 'Új bekezdés';

  @override
  String get epubEditLeaveTitle => 'Kilépsz a nem mentett módosításokkal?';

  @override
  String get epubEditLeaveBody =>
      'A módosításaid még nincsenek elmentve a könyvbe. Tartsd meg őket '
      'piszkozatként ezen az eszközön, hogy később folytathasd, vagy vesd el '
      'őket: ez nem vonható vissza.';

  @override
  String get epubEditLeaveKeep => 'Piszkozat megtartása és kilépés';

  @override
  String get epubEditPreviousChange => 'Előző módosítás';

  @override
  String get epubEditNextChange => 'Következő módosítás';

  @override
  String get epubEditNoChangeToShow =>
      'A szövegben nincs mit mutatni: a megmaradt módosítások az általad '
      'eltávolított bekezdések.';

  @override
  String get epubEditReadTooltip =>
      'Vissza az olvasáshoz. A módosításaid piszkozatként megmaradnak ezen az '
      'eszközön.';

  @override
  String get epubEditSaveTooltip =>
      'Nézd át a módosításokat, aztán mentsd őket a könyvbe';

  @override
  String get epubEditCancelTooltip =>
      'Kilépés a szerkesztőből. Ha vannak módosítások, te döntöd el, mi legyen '
      'velük.';

  @override
  String get epubReplaceTitle => 'Csere a könyvben';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '$hits találat $chapters fejezetben';

  @override
  String epubReplaceChosen(int count) => '$count kiválasztva';

  @override
  String get epubReplaceChooseAll => 'Minden találat kiválasztása';

  @override
  String get epubReplaceScope =>
      'A keresés a címekre, bekezdésekre, listaelemekre, idézetekre és '
      'lábjegyzetekre terjed ki; a táblázatokra és a kódra nem.';

  @override
  String epubReplaceButton(int count) => 'A kiválasztott $count cseréje';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before” helyett „$after”';

  @override
  String epubReplaceDone(int count) => 'Kicserélve: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nincs kicserélve: $count';

  @override
  String get epubReplaceWhyLocked => 'nem szerkeszthető szövegben';

  @override
  String get epubReplaceWhyChanged => 'a szöveg közben megváltozott';

  @override
  String get epubReplaceWhyEmpties => 'semmi sem maradna a bekezdésből';

  @override
  String get epubReplaceWhyLink => 'egy hivatkozás szöveg nélkül maradna';

  @override
  String get epubReplaceWhyUnwritable => 'a szavak oda nem írhatók be';

  @override
  String get epubReplaceWhyUnopened => 'a fejezetet nem sikerült megnyitni';

  @override
  String get epubLockBytes => 'a szövege nem írható vissza bájtról bájtra';

  @override
  String get epubLockNotXml => 'a fejezet nem jól formált';

  @override
  String get epubLockNoBody => 'a fejezetnek nincs törzse';

  @override
  String get epubLockNotTraced => 'a helye a könyvben nem található';

  @override
  String get epubLockSeveralElements => 'a könyv több elemből áll';

  @override
  String get epubLockMergedCells => 'összevont cellákat tartalmazó táblázat';

  @override
  String get epubLockNestedTable => 'táblázat egy táblázatban';

  @override
  String get epubLockUnevenRows =>
      'olyan táblázat, amelynek sorai különböző számú cellát tartalmaznak';

  @override
  String get epubLockSvg => 'vektorrajz';

  @override
  String get epubLockFormula => 'képlet';

  @override
  String get epubLockForeign =>
      'olyan elemet tartalmaz, amelyet a szöveg nem tud megtartani';

  @override
  String get epubLockMissingPicture => 'olyan kép, amely nincs a könyvben';

  @override
  String get epubLockCode => 'kód';

  @override
  String get epubLockTerm => 'egy definíciós lista fogalma';

  @override
  String get epubLockCallout => 'kiemelt doboz vagy diagram';

  @override
  String get epubLockTextAfterList => 'szavak egy beágyazott lista után';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML-blokk';

  @override
  String get epubLockLinkDefinition => 'hivatkozásdefiníció';

  @override
  String get epubLockColumns => 'oszlopok';

  @override
  String get epubLockAppBlock => 'olyan blokk, amelyet a könyv nem tud tárolni';

  @override
  String get epubLockContents => 'a könyv tartalomjegyzéke';

  @override
  String epubFailNotStorable(String what) =>
      'A könyv ezt nem tudja tárolni: $what.';

  @override
  String get epubFailNoteAdded =>
      'Lábjegyzet nem adható hozzá: egy fejezet lábjegyzetei a könyvhöz '
      'tartoznak.';

  @override
  String get epubFailNoteStillCited =>
      'Egy lábjegyzet szövegét eltávolították, miközben a fejezet még '
      'hivatkozik rá.';

  @override
  String get epubFailDanglingNote =>
      'Van hivatkozás egy lábjegyzetre, amely nem létezik.';

  @override
  String get epubFailTableColumns =>
      'Táblázat oszlopai nem adhatók hozzá és nem távolíthatók el.';

  @override
  String get epubFailTableAlignment =>
      'Táblázat oszlopaihoz nem adható igazítás.';

  @override
  String get epubFailTaskBox =>
      'Listaelemhez jelölőnégyzet nem adható hozzá, és nem vehető le róla.';

  @override
  String get epubFailKindChange => 'Egy blokkból nem lehet ilyen fajta blokk.';

  @override
  String get epubFailNoPlace => 'A fejezetben nincs hely ennek a blokknak.';

  @override
  String get epubFailFormatting =>
      'Ennek a bekezdésnek a formázása nem módosítható.';

  @override
  String get epubFailRunsMerge =>
      'Az eltávolítása a két oldalán lévő szöveget egyetlen bekezdéssé '
      'olvasztaná.';

  @override
  String get epubFailItemShape =>
      'Egy listaelem vagy lábjegyzet csak egy blokkot tartalmazhat.';

  @override
  String get epubFailEmptyChapter => 'A fejezetben nem maradna szöveg.';

  @override
  String get epubFailUnreadable =>
      'A könyv egyik blokkját nem sikerült biztonságosan elolvasni.';

  @override
  String get epubFailMismatch =>
      'A fejezet nem olvasódna vissza úgy, ahogy meg lett írva.';

  @override
  String get epubFailMalformed => 'A fejezet nem lenne jól formált.';

  @override
  String get epubEditElsewhere => 'Ezt a könyvet máshol szerkesztik.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      '$count bekezdés módosult itt: „$book”';

  @override
  String get epubReviewWorking => 'A módosításaid beolvasása…';

  @override
  String get epubReviewKindChanged => 'Módosítva';

  @override
  String get epubReviewKindReformatted => 'Formázás módosítva';

  @override
  String get epubReviewKindAdded => 'Hozzáadva';

  @override
  String get epubReviewKindRemoved => 'Eltávolítva';

  @override
  String get epubReviewKindMoved => 'Áthelyezve';

  @override
  String get epubReviewBefore => 'Előtte';

  @override
  String get epubReviewAfter => 'Utána';

  @override
  String get epubReviewUndo => 'Módosítás visszavonása';

  @override
  String epubReviewHintFollow(int count) =>
      '$count jelölés frissül a jegyzeteidben';

  @override
  String epubReviewHintLost(int count) =>
      '$count jelölés a jegyzetében marad, de a könyvben már nincs helye';

  @override
  String epubReviewHighlights(int count) => '$count kiemelés követi a szöveget';

  @override
  String epubReviewAnnotations(int count) =>
      '$count kommentár követi a szöveget';

  @override
  String epubReviewBookmarks(int count) =>
      '$count könyvjelző követi a szöveget';

  @override
  String epubReviewLinks(int count) =>
      '$count erre a könyvre mutató hivatkozás frissül';

  @override
  String epubReviewLost(int count) =>
      '$count szakasznak már nincs helye a könyvben. A kiemelése a jegyzetben '
      'marad.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote”';

  @override
  String epubReviewQuotesKept(int count) =>
      '$count idézet, amelyet a jegyzeteidben módosítottál, változatlan marad.';

  @override
  String epubReviewUnread(int count) =>
      '$count jegyzetet nem sikerült elolvasni. Mentéskor újra megpróbáljuk.';

  @override
  String get epubReviewTrash =>
      'A könyv eredeti állapota a kukába kerül, onnan visszaállíthatod.';

  @override
  String epubReviewSyncSize(String size) =>
      'A szinkronizálás újra elküldi a teljes fájlt ($size).';

  @override
  String get epubReviewNoTrash =>
      'A kuka ki van kapcsolva: nincs visszaút a könyv eredeti állapotához.';

  @override
  String get epubReviewNoTrashConfirm => 'Mentés visszaút nélkül';

  @override
  String get epubReviewCannot => 'Ez a bekezdés nem írható meg';

  @override
  String get epubReviewGoTo => 'Ugrás a bekezdéshez';

  @override
  String get epubReviewSave => 'Mentés a könyvbe';

  @override
  String get epubReviewDiscardAll => 'Összes elvetése';

  @override
  String get epubReviewKeepWriting => 'Írás folytatása';

  @override
  String get epubCoverMenu => 'Borító beállítása…';

  @override
  String get epubCoverTitle => 'Borító beállítása';

  @override
  String get epubCoverCurrent => 'Jelenlegi borító';

  @override
  String get epubCoverNew => 'Új borító';

  @override
  String get epubCoverChoose => 'Kép kiválasztása…';

  @override
  String get epubCoverFromLibrary => 'A könyvtárból…';

  @override
  String get epubCoverPaste => 'Kép beillesztése';

  @override
  String get epubCoverLink => 'Egy kép címe';

  @override
  String get epubCoverClipboardEmpty => 'Nincs kép a vágólapon.';

  @override
  String get epubCoverNotAPicture =>
      'Ez nem olyan kép, amelyet a Niman be tud olvasni.';

  @override
  String get epubCoverTooLarge => 'Ez a kép túl nagy.';

  @override
  String get epubRewriteUnsaved =>
      'Ezt a könyvet éppen szerkeszted, vagy nem mentett módosításai vannak. '
      'Mentsd vagy vesd el őket, majd próbáld újra.';

  @override
  String get epubRewriteChangedOnDisk =>
      'A könyv közben megváltozott a lemezen, és semmi sem lett kiírva. '
      'Próbáld újra.';

  @override
  String get epubCoverSet => 'A borító be van állítva.';

  @override
  String get epubCoverSetTrash =>
      'A borító be van állítva. A könyv korábbi állapota a kukában van.';

  @override
  String get epubDetailsMenu => 'Részletek szerkesztése…';

  @override
  String get epubDetailsTitle => 'Részletek szerkesztése';

  @override
  String get epubDetailsTitleMissing => 'Egy könyvnek kell egy cím.';

  @override
  String get epubDetailsAddAuthor => 'Szerző hozzáadása';

  @override
  String get epubDetailsSortedAs => 'Rendezés mint';

  @override
  String get epubDetailsNumber => 'Szám';

  @override
  String get epubDetailsNumberWrong => 'Írj egy számot, például 3 vagy 2.5.';

  @override
  String get epubDetailsYear => 'Év';

  @override
  String get epubDetailsYearWrong => 'Írd számjegyekkel az évet, például 1923.';

  @override
  String get epubDetailsPublisher => 'Kiadó';

  @override
  String get epubDetailsLanguageWrong =>
      'Írj egy nyelvkódot, például hu, en vagy pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Azonosító: $id';

  @override
  String get epubDetailsSubjects => 'Témák';

  @override
  String get epubDetailsAddSubject => 'Téma hozzáadása';

  @override
  String get epubDetailsDescriptionNote =>
      'Ennek a leírásnak formázása van, ami elvész, ha módosítod.';

  @override
  String get epubDetailsSavedTrash =>
      'Mentve a könyvbe. A könyv korábbi állapota a kukában van.';

  @override
  String get epubContentsDamaged =>
      'Ennek a könyvnek a tartalomjegyzéke egy hibás fájlban van, ezért nem '
      'szerkeszthető.';

  @override
  String get epubContentsEdit => 'Tartalom szerkesztése';

  @override
  String get epubContentsNone => 'Ennek a könyvnek nincs tartalomjegyzéke.';

  @override
  String get epubContentsAddHere => 'Bejegyzés hozzáadása itt';

  @override
  String get epubContentsFind => 'Címsorok keresése a szövegben';

  @override
  String get epubContentsNoHeadings =>
      'A szövegben nincs olyan címsor, amely ne lenne már a tartalomban.';

  @override
  String get epubContentsNote =>
      'Egy bejegyzés eltávolítása nem távolítja el a fejezetet: a szöveg, a '
      'kiemelések és a hivatkozások a helyükön maradnak.';

  @override
  String get epubContentsNotShown =>
      'Olvasáskor nem látszik: nincs címe, vagy nincs mit megnyitnia.';

  @override
  String get epubContentsFromText => 'A szövegből';

  @override
  String get epubContentsDiffers =>
      'Ennek a könyvnek két tartalomjegyzéke van, az újabb és a régebbi '
      'olvasókhoz, és nem egyeznek. Mentés után egyezni fognak.';

  @override
  String get epubContentsOnlyStart =>
      'Ebben a fejezetben semmi sem jelölhető meg, ezért a bejegyzés az '
      'elején nyílik meg.';

  @override
  String get epubContentsEmpty =>
      'A tartalomjegyzékhez legalább egy bejegyzés kell.';

  @override
  String epubContentsLevel(int level) => '$level. szint';

  @override
  String get shelfDescriptionMore => 'Több megjelenítése';

  @override
  String get shelfDescriptionLess => 'Kevesebb megjelenítése';

  @override
  String get epubReviewUnplacedNote =>
      'Nincs elhelyezve: a piszkozatodban marad';

  @override
  String get epubReviewEmpty => 'Nincs mit menteni.';

  @override
  String get epubReviewBroken => 'A módosításokat nem sikerült áttekinteni.';

  @override
  String get epubReviewBrokenChanged =>
      'A könyv megváltozott a lemezen. Térj vissza a szerkesztőhöz: a könyvet '
      'újraolvassuk.';

  @override
  String get epubSaving => 'Mentés…';

  @override
  String get epubSaved => 'Mentve a könyvbe.';

  @override
  String get epubSaveChanged =>
      'A könyv megváltozott a lemezen, miközben írtál. A módosításaid az új '
      'szövegre lettek alkalmazva: nézd át őket, és mentsd újra.';

  @override
  String get epubSaveUnverified =>
      'Az új könyv nem egyezett a régivel, ezért semmi sem változott.';

  @override
  String get epubSaveRefused =>
      'Ezt a könyvet már nem lehet szerkeszteni, ezért semmi sem változott.';

  @override
  String get epubSaveUnwritable =>
      'A könyvet nem sikerült megírni: nincs hely vagy engedély. Semmi sem '
      'változott.';

  @override
  String get epubSaveStale =>
      'A szöveg megváltozott, miközben a módosításokat ellenőriztük. Nézd át '
      'őket, és mentsd újra.';

  @override
  String epubSavedNotesFailed(int count) =>
      'A könyv mentve, de $count jegyzetet nem sikerült frissíteni.';

  @override
  String get epubSaveTryAgain => 'Próbáld újra';

  @override
  String get epubSaveUnexpected =>
      'A könyvet nem sikerült menteni. Semmi sem változott; a részletek a '
      'naplóban vannak.';

  @override
  String get epubShowControlsHint => 'A vezérlők megjelenítése';
  @override
  String get epubStatusClockTitle => 'Idő teljes képernyőn';
  @override
  String get epubStatusBatteryTitle => 'Akkumulátor teljes képernyőn';
  @override
  String get epubStatusSubtitle => 'Könyv olvasása közben, teljes képernyőn';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Felolvasás';
  @override
  String get readAloudFromHere => 'Felolvasás innen';
  @override
  String get readAloudStop => 'Felolvasás leállítása';
  @override
  String get readAloudPrevious => 'Előző bekezdés';
  @override
  String get readAloudNext => 'Következő bekezdés';
  @override
  String get readAloudPause => 'Szünet';
  @override
  String get readAloudResume => 'Folytatás';
  @override
  String readAloudSpeed(String speed) => 'Sebesség: $speed';
  @override
  String get readAloudSpeedTitle => 'Sebesség';
  @override
  String get readAloudVoice => 'Hang';
  @override
  String get readAloudVoiceTitle => 'Hang és sebesség';
  @override
  String readAloudVoiceNumber(int n) => '$n. hang';
  @override
  String get readAloudDefault => 'Alapértelmezett hang';
  @override
  String get readAloudLanguage => 'Nyelv';
  @override
  String get readAloudFromBook => 'a könyvből';
  @override
  String get readAloudOnDevice => 'az eszközön';
  @override
  String get readAloudNeedsNetwork => 'hálózat kell';
  @override
  String readAloudListen(String voice) => 'Meghallgatás: $voice';
  @override
  String get readAloudSettings => 'Szövegfelolvasási beállítások';
  @override
  String get readAloudBackToVoice => 'Vissza a hanghoz';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · $paragraph./$paragraphs bekezdés';
  @override
  String get readAloudPaused => 'Szüneteltetve';
  @override
  String get readAloudDeviceVoice => 'az eszköz hangja';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Nincs hang ehhez a nyelvhez: $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ez a könyv ezen a nyelven íródott: $language, de az eszközön nincs '
      'hozzá hang. A rendszer szövegfelolvasási beállításaiban telepíthet '
      'egyet, vagy felolvastathatja az alapértelmezett hanggal.';
  @override
  String get readAloudUseDefault => 'Alapértelmezett hang használata';
  @override
  String get readAloudInstallVoice => 'Hang telepítése';
  @override
  String get readAloudSample => 'Így olvas ez a hang.';
  @override
  String get readAloudChannel => 'Felolvasás';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Hivatkozás formátuma';
  @override
  String get linkTypeSubtitle => 'Mit ír a hivatkozás gomb a szerkesztőbe';
  @override
  String get linkTypeWikilink => 'Wikihivatkozás';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Hivatkozások frissítése átnevezés vagy áthelyezés után';
  @override
  String get linkUpdateSubtitle =>
      'Mi történik az átnevezett vagy áthelyezett jegyzetre vagy mappára '
      'mutató hivatkozásokkal';
  @override
  String get linkUpdateAutomatic => 'Automatikusan';
  @override
  String get linkUpdateAsk => 'Mindig kérdezzen';
  @override
  String get linkUpdateNever => 'Soha';
  @override
  String get linkUpdateAskTitle => 'Frissíti a hivatkozásokat?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Az áthelyezettre hivatkozó jegyzetek: $notes. Frissíti a '
      'hivatkozásaikat?';
  @override
  String get linkUpdateConfirm => 'Frissítés';
  @override
  String get linkUpdateKeep => 'Hagyja változatlanul';
  @override
  String get newItemLocationTitle => 'Új jegyzetek és mappák létrehozása';
  @override
  String get newItemLocationRoot => 'A könyvtár gyökerében';
  @override
  String get newItemLocationOpenNote => 'A megnyitott jegyzet mappájában';
  @override
  String get indentWidthTitle => 'Behúzás szélessége';
  @override
  String get indentWidthSubtitle =>
      'A szerkesztőben egy-egy behúzási szintre hozzáadott szóközök száma';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Nyelv';
  @override
  String get languageSubtitle => 'Az alkalmazás saját szövegének nyelve';
  @override
  String get languageSystem => 'Rendszer';
  @override
  String get weekStartTitle => 'A hét első napja';
  @override
  String get weekStartSubtitle =>
      'Melyik nappal kezdik a naptárak a hetet. Alapértelmezés szerint a '
      'rendszeré; az itt választott nap a könyvtár minden eszközén érvényes.';
  @override
  String get weekStartSystem => 'Rendszer';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Elem hozzáadása';
  @override
  String get listAddTooltip => 'Elem hozzáadása';
  @override
  String get listEmpty => 'Nincs elem';
  @override
  String get listDragHandleLabel => 'Elem sorrendjének módosítása';
  @override
  String get shoppingListName => 'Bevásárlólista';
  @override
  String get checklistName => 'Ellenőrzőlista';
  @override
  String get shoppingQuantityLabel => 'Mennyiség';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Még nincs felvétel';
  @override
  String get audioRecord => 'Felvétel';
  @override
  String get audioStop => 'Leállítás';
  @override
  String get audioPlay => 'Lejátszás';
  @override
  String get audioDelete => 'Felvétel törlése';
  @override
  String get audioImport => 'Hangfájl importálása';
  @override
  String get audioRecording => 'Felvétel folyamatban…';
  @override
  String get audioPermissionDenied =>
      'Mikrofonhozzáférés megtagadva — a felvételhez szükséges.';
  @override
  String get newAudioNoteTitle => 'Új hangjegyzet';
  @override
  String get newAudioNoteDefault => 'A felvételem';
  @override
  String get showAudioTooltip => 'Felvételek megjelenítése';
  @override
  String get audioMessageHint => 'Írj egy jegyzetet…';
  @override
  String get audioSend => 'Küldés';
  @override
  String get audioRename => 'Felvétel átnevezése';
  @override
  String get audioDescriptionHint => 'Írd le ezt a felvételt…';
  @override
  String get audioEditDescription => 'Leírás szerkesztése';
  @override
  String get audioCopyDescription => 'Leírás másolása';
  @override
  String get audioDescriptionCopied => 'Leírás másolva';
  @override
  String get audioDeleteNote => 'Jegyzet törlése';
  @override
  String get audioEditNote => 'Jegyzet szerkesztése';
  @override
  String get audioPause => 'Szünet';
  @override
  String get audioSpeed => 'Lejátszási sebesség';
  @override
  String get audioEditTitle => 'Cím szerkesztése';
  @override
  String get audioTitleHint => 'A felvétel címe…';
  @override
  String audioUntitled(int n) => '$n. felvétel';
  @override
  String get audioMoreActions => 'További műveletek';
  @override
  String get audioDiscardRecording => 'Felvétel elvetése';
  @override
  String get audioPauseRecording => 'Felvétel szüneteltetése';
  @override
  String get audioResumeRecording => 'Felvétel folytatása';
  @override
  String get audioRecordingPaused => 'Szüneteltetve';
  @override
  String get audioSavingRecording => 'Mentés…';

  @override
  String get audioSlideUpToLock => 'Csúsztasd fel a rögzítéshez';
  @override
  String get audioPlayFailed => 'A hangot nem sikerült lejátszani';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Gyorsjegyzet';
  @override
  String get trayOpen => 'Niman megnyitása';
  @override
  String get trayQuit => 'Kilépés';
  @override
  String get closeToTrayTitle => 'Bezárás a tálcára';
  @override
  String get closeToTraySubtitle =>
      'Az ablak × jele elrejti a Nimant és futni hagyja, így az emlékeztetők '
      'továbbra is megjönnek. Kilépés az ikon menüjéből.';
  @override
  String get shortcutNewTodo => 'Új feladat';
  @override
  String get shortcutNewNote => 'Új jegyzet';
  @override
  String get shortcutNewList => 'Új lista';
  @override
  String get shortcutNewAudio => 'Új hangjegyzet';
  @override
  String get shortcutToggleSidebar => 'Szűrő megjelenítése vagy elrejtése';
  @override
  String get shortcutCloseTab => 'Az aktuális jegyzet bezárása';
  @override
  String get shortcutReopenTab => 'Bezárt lap újranyitása';
  @override
  String get shortcutNextTab => 'Következő megnyitott jegyzet';
  @override
  String get shortcutPreviousTab => 'Előző megnyitott jegyzet';
  @override
  String get shortcutNoteBack => 'Vissza';
  @override
  String get shortcutNoteForward => 'Előre';
  @override
  String get shortcutEditorSection => 'A szerkesztőben';
  @override
  String get shortcutFormatSection => 'Formázás';
  @override
  String get shortcutCursorSection => 'Kurzor és kijelölés';
  @override
  String get cursorWordLeft => 'Szó balra';
  @override
  String get cursorWordRight => 'Szó jobbra';
  @override
  String get cursorRowStart => 'A megjelenített sor eleje';
  @override
  String get cursorRowEnd => 'A megjelenített sor vége';
  @override
  String get cursorLineStart => 'A sor eleje';
  @override
  String get cursorLineEnd => 'A sor vége';
  @override
  String get cursorNoteStart => 'A jegyzet eleje';
  @override
  String get cursorNoteEnd => 'A jegyzet vége';
  @override
  String get cursorParagraphUp => 'Előző bekezdés';
  @override
  String get cursorParagraphDown => 'Következő bekezdés';
  @override
  String get cursorPageUp => 'Oldal fel';
  @override
  String get cursorPageDown => 'Oldal le';
  @override
  String get cursorDeleteWordBefore => 'Előző szó törlése';
  @override
  String get cursorDeleteWordAfter => 'Következő szó törlése';
  @override
  String get cursorDeleteToLineStart => 'Törlés a sor elejéig';
  @override
  String get cursorDeleteToLineEnd => 'Törlés a sor végéig';
  @override
  String cursorSelect(String what) => 'Kijelölés: $what';
  @override
  String get shortcutFind => 'Keresés';
  @override
  String get shortcutReplace => 'Keresés és csere';
  @override
  String get shortcutSavingNote =>
      'A módosítások automatikusan elmentődnek, így nincs mentés parancs.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Betöltés…';
  @override
  String get noteStatusSaving => 'Mentés…';
  @override
  String get noteStatusUnsaved => 'Nincs mentve';
  @override
  String get noteStatusSaved => 'Mentve';
  @override
  String get noteStatusError => 'Hiba';
  @override
  String get noteStatusSaveFailed => 'Nincs mentve · újra';
  @override
  String get noteSaveFailedSnack =>
      'A jegyzetet nem sikerült menteni. A Niman újra megpróbálja.';
  @override
  String get noteStatusGone => 'Nincs a lemezen · mentés újra';
  @override
  String get noteGoneSnack =>
      'Ez a jegyzet már nincs a lemezen. A szövege itt megmarad – '
      'koppintson az állapotra az újbóli mentéshez.';
  @override
  String noteHeldSaveFailed(String name) =>
      'A(z) „$name” jegyzetet nem sikerült menteni. A szövege a '
      'memóriában megmarad.';
  @override
  String get noteChangedOnDisk =>
      'Egy másik program módosította ezt a jegyzetet. Az a változat megmaradt '
      'az előzményekben.';
  @override
  String get noteNotText =>
      'Ez a fájl nem szöveges jegyzet, ezért a '
      'Niman itt nem tudja megjeleníteni.';
  @override
  String get noteReadAsWindows1252 =>
      'Ez a fájl nem UTF-8, ezért Windows-1252-ként olvastuk be. Mentéskor '
      'UTF-8-ként lesz kiírva.';
  @override
  String get noteLoadFailed => 'Ezt a jegyzetet nem sikerült megnyitni.';
  @override
  String get noteLoadMissing => 'A jegyzet fájlja már nincs a lemezen.';
  @override
  String get noteLoadDenied =>
      'A Nimannek nincs engedélye a jegyzet olvasásához.';
  @override
  String get noteLoadLocked =>
      'Egy másik program használja ezt a jegyzetet. Próbáld újra egy pillanat '
      'múlva.';
  @override
  String wordCount(int count) => '$count szó';
  @override
  String wordGoalTooltip(int count, int goal) => 'Szócél: $count / $goal';
  @override
  String get outlineTooltip => 'Struktúra';
  @override
  String get outlineNoHeadings => 'Nincs címsor';
  @override
  String get outlineNoTitle => '(nincs cím)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Félkövér';
  @override
  String get toolbarItalic => 'Dőlt';
  @override
  String get toolbarStrikethrough => 'Áthúzott';

  @override
  String get toolbarHighlight => 'Kiemelés';
  @override
  String get toolbarSuperscript => 'Felírott';
  @override
  String get toolbarUnderline => 'Aláhúzott';
  @override
  String get toolbarLink => 'Hivatkozás';
  @override
  String get toolbarCode => 'Kódblokk';
  @override
  String get toolbarImage => 'Kép beszúrása';
  @override
  String get toolbarTable => 'Táblázat';

  @override
  String get toolbarColumns => 'Hasábok';

  @override
  String get columnsLeft => 'Bal hasáb';

  @override
  String get columnsRight => 'Jobb hasáb';
  @override
  String get tableRow => 'Sor';
  @override
  String get tableColumn => 'Oszlop';
  @override
  String get tableAddRowAbove => 'Sor beszúrása fölé';
  @override
  String get tableAddRowBelow => 'Sor beszúrása alá';
  @override
  String get tableMoveRowUp => 'Sor feljebb';
  @override
  String get tableMoveRowDown => 'Sor lejjebb';
  @override
  String get tableDuplicateRow => 'Sor megkettőzése';
  @override
  String get tableDeleteRow => 'Sor törlése';
  @override
  String get tableAddColumnLeft => 'Oszlop beszúrása balra';
  @override
  String get tableAddColumnRight => 'Oszlop beszúrása jobbra';
  @override
  String get tableMoveColumnLeft => 'Oszlop balra';
  @override
  String get tableMoveColumnRight => 'Oszlop jobbra';
  @override
  String get tableAlignLeft => 'Balra igazítás';
  @override
  String get tableAlignCenter => 'Középre';
  @override
  String get tableAlignRight => 'Jobbra igazítás';
  @override
  String get tableDuplicateColumn => 'Oszlop megkettőzése';
  @override
  String get tableDeleteColumn => 'Oszlop törlése';
  @override
  String get tableSortAscending => 'Rendezés oszlop szerint (A → Z)';
  @override
  String get tableSortDescending => 'Rendezés oszlop szerint (Z → A)';
  @override
  String get tableAddRow => 'Sor hozzáadása';
  @override
  String get tableAddColumn => 'Oszlop hozzáadása';
  @override
  String get cheatsheetTitle => 'Markdown puska';
  @override
  String get cheatsheetCopy => 'Másolás';
  @override
  String get cheatsheetCopied => 'Másolva';
  @override
  String get copyCode => 'Kód másolása';
  @override
  String get codeCopied => 'Kód másolva';
  @override
  String get cheatsheetInsert => 'Beszúrás a jegyzetbe';
  @override
  String get cheatHeadings => 'Címsorok';
  @override
  String get cheatEmphasis => 'Félkövér, dőlt, áthúzott';
  @override
  String get cheatHtmlFormats => 'Aláhúzott, felső index, alsó index';
  @override
  String get cheatLists => 'Listák';
  @override
  String get cheatChecklists => 'Ellenőrzőlisták';
  @override
  String get cheatQuotes => 'Idézetek';

  @override
  String get cheatCallouts => 'Kiemelt dobozok';
  @override
  String get cheatLinks => 'Hivatkozások';
  @override
  String get cheatWikilinks => 'Hivatkozások jegyzetekre';
  @override
  String get cheatEmbeds => 'Képek és beágyazások';
  @override
  String get cheatTags => 'Címkék';
  @override
  String get cheatInlineCode => 'Kód a mondatban';
  @override
  String get cheatCodeBlocks => 'Kódblokkok';
  @override
  String get cheatMath => 'Matematika';
  @override
  String get cheatTables => 'Táblázatok';

  @override
  String get cheatColumns => 'Hasábok';
  @override
  String get cheatFootnotes => 'Lábjegyzetek';
  @override
  String get cheatRule => 'Vízszintes vonal';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB metaadatok';
  @override
  String get cheatTemplates => 'Sablon-helyőrzők';
  @override
  String get menuAddLink => 'Hivatkozás hozzáadása';
  @override
  String get menuAddExternalLink => 'Külső hivatkozás hozzáadása';
  @override
  String get menuOpenLink => 'Hivatkozás megnyitása';
  @override
  String get menuCopyLink => 'Hivatkozás másolása';
  @override
  String get menuFormat => 'Formázás';
  @override
  String get menuParagraph => 'Bekezdés';
  @override
  String get menuInsert => 'Beszúrás';
  @override
  String get menuBody => 'Törzsszöveg';
  @override
  String get formatSubscript => 'Alsó index';
  @override
  String get formatInlineCode => 'Kód';
  @override
  String get insertFootnote => 'Lábjegyzet';
  @override
  String get insertCallout => 'Kiemelt doboz';
  @override
  String get insertRule => 'Vízszintes vonal';
  @override
  String get insertCodeBlock => 'Kódblokk';
  @override
  String get insertMathBlock => 'Matematikai blokk';
  @override
  String get menuHeadingWord => 'Címsor';
  @override
  String get toolbarHeading => 'Cím';
  @override
  String get toolbarList => 'Lista';
  @override
  String get toolbarOrderedList => 'Számozott lista';
  @override
  String get toolbarChecklist => 'Jelölőnégyzetes lista';
  @override
  String get toolbarQuote => 'Idézet';
  @override
  String get toolbarIndent => 'Behúzás';
  @override
  String get toolbarOutdent => 'Kibeszúzás';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Eszközök';
  @override
  String get formatPanelOpen => 'Formázási panel';
  @override
  String get toolbarInlineMath => 'Soron belüli képlet';
  @override
  String get toolbarEmbedNote => 'Jegyzet beágyazása';
  @override
  String get formatPanelBack => 'Vissza a billentyűzethez';
  @override
  String get formatPanelBody => 'Szöveg';
  @override
  String get formatPanelImage => 'Kép';
  @override
  String get formatPanelNoImage =>
      'Könyvtáron kívül nincs hová másolni a képet';
  @override
  String get editorToolsTitle => 'Szerkesztő eszközei';
  @override
  String get toolCountListTitle => 'Lista megszámlálása';
  @override
  String get toolCountListSubtitle =>
      'Összesíti, amit a sorok felsorolnak, jelölőlistaként';
  @override
  String get toolCountListNeedsList =>
      'Ebben a jegyzetben nincs megszámlálható lista';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Minden sor olvasása így';
  @override
  String get tallyCutDash => 'Név - értékek';
  @override
  String get tallyCutColon => 'Név: értékek';
  @override
  String get tallyCutCommas => 'Vesszővel elválasztott értékek';
  @override
  String get tallyCutWhole => 'A teljes sor egyetlen értékként';
  @override
  String get tallySortLabel => 'Sorrend';
  @override
  String get tallySortCount => 'A legtöbb elöl';
  @override
  String get tallySortAlphabetical => 'Betűrendben';
  @override
  String get tallySortFirstSeen => 'A lista sorrendjében';
  @override
  String get tallyInsert => 'Beszúrás';
  @override
  String get tallyUpdate => 'Frissítés';
  @override
  String get tallyNothingToCount => 'Itt nincs mit megszámlálni';
  @override
  String get headingDialogTitle => 'Címszint';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Szerkesztő eszköztársa';
  @override
  String get toolbarSettingsHint =>
      'Húzd a sorrend módosításához; a szem ikon mutat vagy rejt egy '
      'gombot.';
  @override
  String get toolbarShowButton => 'Megjelenítés';
  @override
  String get toolbarHideButton => 'Elrejtés';
  @override
  String get toolbarResetOrder => 'Visszaállítás alapértelmezettre';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Előnézet megjelenítése';
  @override
  String get showEditorTooltip => 'Szerkesztő megjelenítése';
  @override
  String get noteModeEdit => 'Szerkesztés';
  @override
  String get noteModeRead => 'Olvasás';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Keresés a jegyzetekben';
  @override
  String get searchModeWords => 'Szavak';
  @override
  String get searchModeContains => 'Tartalmaz';
  @override
  String get searchEmptyHint =>
      'Írjon a könyvtárban való kereséshez. Adjon hozzá szűrőket, pl. #címke, '
      'in:mappa vagy status:draft; a ? gomb mutatja a szintaxist';
  @override
  String get searchTooShortHint => 'Írd be legalább 2 jelet';
  @override
  String get searchBooksTitle => 'Keresés PDF-ekben és könyvekben';
  @override
  String get searchBooksSubtitle =>
      'A háttérben beolvassa a könyvtár PDF- és EPUB-fájljainak '
      'szövegét, hogy a keresés megtalálhassa. Percektől órákig '
      'tarthat, és a szavakat egy fájl őrzi, csak ezen az eszközön.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Beolvasott könyvek: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nem olvasható: $count';
  @override
  String get searchBooksNone => 'Nincs PDF vagy EPUB a könyvtárban';
  @override
  String get searchNoMatches => 'Nincs találat';
  @override
  String get searchLoadMore => 'Több megjelenítése';
  @override
  String get searchFiltersTooltip => 'Szűrők';
  @override
  String get searchFilterTag => 'Címke';
  @override
  String get searchFilterFolder => 'Mappa';
  @override
  String get searchFilterModifiedSince => 'Módosítva ettől';
  @override
  String get searchFilterModifiedBefore => 'Módosítva eddig';
  @override
  String get searchFilterCreatedSince => 'Létrehozva ettől';
  @override
  String get searchFilterCreatedBefore => 'Létrehozva eddig';
  @override
  String get searchFilterHasLinks => 'Vannak hivatkozásai';
  @override
  String get searchFilterHasTasks => 'Vannak nyitott feladatai';
  @override
  String get searchFilterType => 'Jegyzet típusa';
  @override
  String get searchFilterLinksTo => 'Hivatkozik rá';
  @override
  String get searchOrderRelevance => 'Relevancia';
  @override
  String get searchHelpTitle => 'Keresési szintaxis';
  @override
  String get searchHelpWords => 'Mindkét szó; az utolsó szókezdetként is';
  @override
  String get searchHelpPhrase => 'A pontos kifejezés';
  @override
  String get searchHelpNot => 'A szó nélkül';
  @override
  String get searchHelpOr => 'Az egyik vagy a másik (OR nagybetűvel)';
  @override
  String get searchHelpTag => 'Megvan a címkéje';
  @override
  String get searchHelpField => 'Frontmatter mező (a status = draft is jó)';
  @override
  String get searchHelpFolder => 'A mappán belül';
  @override
  String get searchHelpDates =>
      'Módosítva vagy létrehozva: év, hónap vagy nap, > < >= <= jelekkel';
  @override
  String get searchHelpCompare =>
      'jegyzetek egy tulajdonság száma vagy dátuma szerint, 18..30 is';
  @override
  String get searchHelpSort =>
      'egy tulajdonság sorrendjében; mínusszal a legnagyobbak elöl';
  @override
  String get searchHelpLinks => 'Hivatkozik egy másik jegyzetre';
  @override
  String get searchHelpType => 'Ilyen típusú jegyzetek';
  @override
  String get searchHelpLinksTo =>
      'Jegyzetek, amelyek erre a jegyzetre hivatkoznak';
  @override
  String get searchHelpNotes =>
      'Az OR két szót vagy két szűrőt kapcsol; szó és szűrő között csak az OR '
      'szó.';
  @override
  String get searchInFolderAction => 'Keresés ebben a mappában';
  @override
  String get searchRecentTitle => 'Legutóbbi keresések';
  @override
  String get searchSavedTitle => 'Mentett keresések';
  @override
  String get searchRemoveRecent => 'Eltávolítás a legutóbbi keresések közül';
  @override
  String get searchSaveQuery => 'Keresés mentése';
  @override
  String get searchUnsaveQuery => 'Eltávolítás a mentett keresések közül';
  @override
  String get searchSavedMoveToTop => 'Mozgatás az élre';
  @override
  String get searchStop => 'Leállítás';
  @override
  String searchScanning(int scanned, int total) =>
      'Keresés… $scanned / $total jegyzet';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Az első $shown a(z) $total közül';
  @override
  String searchTasksAndEvents(int count) => 'Feladatok és események · $count';
  @override
  String searchInBooks(int count) => 'Könyvekben · $count';
  @override
  String searchBookPage(String page) => 'Oldal $page';
  @override
  String searchNotes(int count) => 'Jegyzetek · $count';
  @override
  String searchMatches(int count) => '$count találat';
  @override
  String searchMatchesAtLeast(int count) => '$count+ találat';
  @override
  String get searchMatchesFurther => 'Találatok lejjebb';
  @override
  String get searchLookingInIndex => 'Keresés az index szavai között…';
  @override
  String get searchInsideWords =>
      'Nincs egész szó — a szavakon belüli találatok láthatók';
  @override
  String get searchNoWholeWords => 'Nincs egész szó';
  @override
  String get searchInsideWordsScan =>
      'Keresés szavakon belül (minden jegyzetet beolvas)';
  @override
  String searchDidYouMean(String text) => 'Erre gondolt: $text?';
  @override
  String searchGoal(String scope) => '$scope cél';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Csere…';
  @override
  String get replaceInNoteAction => 'Csere ebben a jegyzetben…';
  @override
  String get replaceInThisNote => 'Csere ebben a jegyzetben';
  @override
  String get replaceWithLabel => 'Erre cserél';
  @override
  String get replaceCaseSensitive => 'Nagy és kisbetűk megkülönböztetése';
  @override
  String get replaceWholeWordsHint =>
      'csak a pontos, teljes szó találatok cserélődnek';
  @override
  String get replaceConfirm => 'Csere';
  @override
  String get replaceCancel => 'Bezárás';
  @override
  String get replaceUnavailable => 'A cserélés most nem érhető el';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'a szöveg minden előfordulása cserélődik, szavakon belül is';
  @override
  String get replaceRegexHint =>
      r'a kifejezést soronként olvassa; az $1 egy csoportot szúr be';
  @override
  String replaceRegexInvalid(String message) =>
      'Érvénytelen kifejezés: $message';

  @override
  String get replaceRegexEmpty =>
      'A kifejezés illeszkedhet üres szövegre, így mindenhol cserélne: úgy '
      'módosítsa, hogy szövegre illeszkedjen';
  @override
  String replaceScopeCapped(int count) =>
      'az első $count talált jegyzetben: az előnézet itt megáll, a csere '
      'minden jegyzetet elér';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Keresés a jegyzetben';
  @override
  String get editorFindHint => 'Keresés';
  @override
  String get editorReplaceHint => 'Csere';
  @override
  String get editorFindCaseTooltip => 'Nagy és kisbetűk megkülönböztetése';
  @override
  String get editorFindWholeWordTooltip => 'Egész szó';
  @override
  String get editorFindRegexTooltip => 'Reguláris kifejezés';
  @override
  String get editorFindInSelectionTooltip => 'A kijelölésben';
  @override
  String get editorFindPreserveCaseTooltip => 'Kis- és nagybetűk megőrzése';
  @override
  String get editorFindInvalidPattern => 'Érvénytelen minta';
  @override
  String get editorFindPreviousTooltip => 'Előző találat';
  @override
  String get editorFindNextTooltip => 'Következő találat';
  @override
  String get editorFindCloseTooltip => 'Keresés bezárása';
  @override
  String get readerFindListTooltip => 'Összes találat';
  @override
  String get readerContentsFilter => 'Címek szűrése';
  @override
  String get editorFindReplaceModeTooltip => 'Csere mód';
  @override
  String get editorReplaceOneTooltip => 'Ez a találat cserélése';
  @override
  String get editorReplaceAllTooltip => 'Minden találat cserélése';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Címkék';
  @override
  String get tagsTitle => 'Címkék';
  @override
  String get tagsEmpty =>
      'Még nincs címke — adj hozzá egy #címkét, vagy címkéket a frontmatterbe';
  @override
  String get tagsBackTooltip => 'Vissza a kereséshez';
  @override
  String get tagsNotesEmpty => 'Nincs jegyzet ezzel a címkével';
  @override
  String tagsNotesCapped(int limit) =>
      'Csak az első $limit jelenik meg — a címkére keress a korlátozáshoz';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Címke átnevezése';
  @override
  String get tagRenameField => 'Új név';
  @override
  String tagRenameCount(int notes) => '$notes jegyzet lesz átírva';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag már létezik: a két címke egyesítve lesz';
  @override
  String get tagRenameMergeAction => 'Egyesítés';
  @override
  String get tagRenameInvalid =>
      'A címke betűkből, számjegyekből, _ és - jelekből áll, a részek között /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Átnevezve #$tag névre $notes jegyzetben';
  @override
  String tagRenameFailed(int failed) => ' ($failed nem írható)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'A(z) "$from" fejléc neve most "$to": frissítsem a hivatkozásokat '
      '$notes jegyzetben?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings fejlécet átneveztek: frissítsem a hivatkozásokat $notes '
      'jegyzetben?';
  @override
  String get headingLinksUpdate => 'Hivatkozások frissítése';
  @override
  String headingLinksDone(int notes) =>
      'Hivatkozások frissítve $notes jegyzetben';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Hivatkozás nélküli említések';
  @override
  String get unlinkedMentionsEmpty =>
      'Nincs másik jegyzet, amely hivatkozás nélkül említi ezt';
  @override
  String get unlinkedMentionsLink => 'Hivatkozás';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'A hivatkozás nem található';
  @override
  String get headingNotFoundTitle => 'A cím nem található';
  @override
  String get blockNotFoundTitle => 'A blokk nem található';
  @override
  String get ambiguousLinkTitle => 'Több jegyzet is egyezik';
  @override
  String get linksToNoteTitle => 'Hivatkozások erre a jegyzetre';
  @override
  String get linksToNoteEmpty => 'Még egy jegyzet sem hivatkozik erre';
  @override
  String get linksToNoteEmbed => 'beágyazva';
  @override
  String get linksToNoteFurther => 'Lejjebb említve';
  @override
  String linksUpdating(int done, int total) =>
      'Hivatkozások frissítése: $done / $total';
  @override
  String get openLinkFailed => 'A hivatkozás nem nyitható meg';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'A jegyzet nem létezik';
  @override
  String missingNoteDialogBody(String path) => 'Létrehozás: „$path"?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Kész';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Minden dátum';
  @override
  String get todoFilter => 'Szűrés';
  @override
  String get todoNoTokens => 'Nincs token ezen a listán';
  @override
  String get todoEmptyOpen => 'Még nincs nyitott feladat';
  @override
  String get todoEmptyFiltered => 'Nincs illeszkedő feladat';
  @override
  String get todoTitle => 'Teendők';
  @override
  String get todoAddTooltip => 'Feladat hozzáadása';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt formátum';
  @override
  String get todoHelpTooltip => 'Formátum ismertető';
  @override
  String get todoHelpIntro =>
      'A feladataid egy sima szöveges fájl, egy feladat soronként. A Niman a '
      'szintaxisért ír neked, de nem rejti el semmit: bármilyen szerkesztőben '
      'szerkesztheted a fájlt, és a Niman újból elolvassa.';
  @override
  String get todoHelpFilesTitle => 'A két fájl';
  @override
  String get todoHelpFilesBody =>
      'A nyitott feladatok a könyvtár gyökerében lévő todo.txt-ben élnek. '
      'Ha készre jelölsz egyet, a sor a done.txt-be kerül, így a todo.txt '
      'rövid marad. Ha egy kész sor újra a todo.txt-be kerül, a Niman a '
      'következő fájlolvasáskor archiválja.';
  @override
  String get todoHelpLineTitle => 'Egy sor felépítése';
  @override
  String get todoHelpLineBody =>
      'A leírás előtti minden elem opcionális, és ebben a sorrendben kell, '
      'hogy következzen:';
  @override
  String get todoHelpDoneBody =>
      'Készre jelöli a feladatot. A Niman ezt adja hozzá, amikor bejelölöd '
      'a jelölőnégyzetet.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritás. Az A a legmagasabb. Képként jelenik meg a listában.';
  @override
  String get todoHelpDatesBody =>
      'Esedékes dátum, aztán a létrehozás dátuma. Egy dátum esetén az a '
      'létrehozás dátuma, hacsak nem x-sel kezdődik a sor.';
  @override
  String get todoHelpTokensTitle => 'Projektek, kontextusok és címkék';
  @override
  String get todoHelpTokensBody =>
      'A leírásban bármelyik előtaggal kezdődő szó szűrhető címkévé válik. '
      'Semmi nem van előre definiálva: a token létezik, amíg te írod.';
  @override
  String get todoHelpProjectBody =>
      'Melyik projekthez tartozik a feladat, például +konyha vagy +munka.';
  @override
  String get todoHelpContextBody =>
      'Hol vagy hogyan teszed, például @otthon vagy @találkozások.';
  @override
  String get todoHelpHashtagBody =>
      'Szabad címke, amire a másik kettő nem illeszkedik.';
  @override
  String get todoHelpTagsTitle => 'Dátumok és emlékeztetők';
  @override
  String get todoHelpTagsBody =>
      'Ezek kulcs:érték jelölések. A Niman a feladat dialógusból írja őket, '
      'és a sorban bármelyik helyen elolvassa őket.';
  @override
  String get todoHelpDueBody =>
      'Esedékesség. A jelvény színét és a dátumszűrőket uralja.';
  @override
  String get todoHelpRemBody =>
      'Amikor kellene küldeni az értesítést, a helyi időzónádban. Ekkor '
      'cseng, amikor a képernyő ki van kapcsolva és az alkalmazás bezárva '
      'van.';
  @override
  String get todoHelpRemDesktop =>
      'Asztali gépen a Nimanon futnia kell, amikor eljön az idő: az '
      'emlékeztető akkor jelenik meg, amikor az alkalmazás nyitva van, és '
      'semmi sem történik, amikor bezárva van.';
  @override
  String get todoHelpOtherBody =>
      'Pontosan úgy őrződik, ahogy megírták, így más todo.txt alkalmazások '
      'jelöléseit az utazás során is élve hagyják. A Niman nem használja '
      'őket, rec: included: az ismétlődő feladat még nem ismétlődik.';
  @override
  String get todoHelpEditTitle => 'Szerkesztés a Nimanon kívül';
  @override
  String get todoHelpEditBody =>
      'A feladat, amit nem érintesz, byte-nként újraíródik, a furcsa '
      'szóközök is. Ha szerkesztesz egy sort, a Niman csak azt a sort írja '
      'újra a saját kanonikus formában, a fájl többi részét érintetlenül '
      'hagyja.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Feladat hozzáadása';
  @override
  String get todoEditTitle => 'Feladat szerkesztése';
  @override
  String get todoDescriptionHint => 'Leírás';
  @override
  String get todoCancel => 'Mégse';
  @override
  String get todoSave => 'Mentés';
  @override
  String get todoEditAction => 'Szerkesztés';
  @override
  String get todoDeleteAction => 'Törlés';
  @override
  String get todoSetDue => 'Határidő beállítása';
  @override
  String get todoDueTomorrow => 'Holnap';
  @override
  String get todoDueNextWeek => 'Egy hét múlva';
  @override
  String get todoPickDate => 'Dátum választása…';
  @override
  String get todoQuickAddHint =>
      'Feladat hozzáadása — +projekt @környezet due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Lejárt';
  @override
  String get todoDueToday => 'Ma';
  @override
  String get todoDueNext7 => 'Következő 7 nap';
  @override
  String get todoDueNoDate => 'Nincs dátum';
  @override
  String get todoSectionLater => 'Később';
  @override
  String todoSectionPriority(String letter) => '$letter prioritás';
  @override
  String get todoSectionNoPriority => 'Nincs prioritás';
  @override
  String get todoClearFilters => 'Törlés';
  @override
  String todoFilteredCount(int shown, int total) => '$shown / $total';
  @override
  String todoFilterActive(int count) => 'Szűrés · $count';
  @override
  String todoDoneOn(String date) => 'Kész: $date';
  @override
  String get todoRowDue => 'Esedékesség';
  @override
  String get todoRowDueToday => 'Ma esedékes';
  @override
  String get todoSortTooltip => 'Rendezés';
  @override
  String get todoSortDue => 'Esedékes dátum';
  @override
  String get todoSortPriority => 'Prioritás';
  @override
  String get todoSortCreation => 'Létrehozás dátuma';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Nincs';
  @override
  String get todoMorePriorities => 'Több…';
  @override
  String get todoPriorityTitle => 'Prioritás';
  @override
  String get todoNoDueDate => 'Nincs esedékesség';
  @override
  String get todoNoReminder => 'Nincs emlékeztető';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontextus';
  @override
  String get todoAddHashtag => '# Címke';
  @override
  String get todoColumnProjects => 'Projektek';
  @override
  String get todoColumnContexts => 'Kontextusok';
  @override
  String get todoColumnTags => 'Címkék';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Feladatemlékeztetők';
  @override
  String get todoReminderChannelDescription =>
      'Ütemezett értesítések emlékeztetőidős feladatokhoz.';
  @override
  String get todoReminderBody => 'Feladatemlékeztető';
  @override
  String get todoReminderFallbackTitle => 'Feladatemlékeztető';
  @override
  String get todoReminderBlocked =>
      'Az értesítések kikapcsolva vannak, így az emlékeztetők nem jelennek '
      'meg.';
  @override
  String get todoReminderBattery =>
      'A Nimanon aktiválva van az akkumulátoroptimalizálás. A rendszer '
      'felfüggesztheti az alkalmazást, és elveszítheti a várakozó '
      'emlékeztetőket.';
  @override
  String get todoReminderInexact =>
      'Ez a készülék nem támogatja a pontos riasztásokat, így az '
      'emlékeztető néhány perccel később jöhet, amikor a képernyő ki van '
      'kapcsolva.';
  @override
  String get reminderShowTokensTitle => 'Címkék az emlékeztető értesítésekben';
  @override
  String get reminderShowTokensSubtitle =>
      'Megtartja a +projekt, @kontextus és #címke jelöléseket az '
      'értesítésben. Kikapcsolva csak a teendő szövegét.';
  @override
  String get todoReminderFixAction => 'Beállítások megnyitása';
  @override
  String get todoReminderDismissAction => 'Elvetés';
  @override
  String get todoReminderDue => 'Esedékesség';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Mégse';
  @override
  String get actionDownload => 'Letöltés';
  @override
  String get actionCreate => 'Létrehozás';
  @override
  String get actionNew => 'Új';
  @override
  String get actionSave => 'Mentés';
  @override
  String get actionClear => 'Törlés';
  @override
  String get actionChoose => 'Választás';
  @override
  String get actionDelete => 'Törlés';
  @override
  String get actionRename => 'Átnevezés';
  @override
  String get renameNameInvalid =>
      'A név olyan karaktert tartalmaz, amelyet a fájlrendszer nem fogad el.';
  @override
  String renameNameTaken(String name) => 'Ebben a mappában már van „$name”.';
  @override
  String get actionMove => 'Áthelyezés';
  @override
  String get actionDuplicate => 'Duplikálás';
  @override
  String get saveAndClose => 'Mentés és bezárás';
  @override
  String get closeUnsavedTitle => 'Nem mentett módosítások';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” nem mentett módosításokkal rendelkezik. '
          'Kimentjük bezárás előtt?';
    }
    return '${names.length} jegyzet nem mentett módosításokkal '
        'rendelkezik. Kimentjük bezárás előtt?';
  }

  @override
  String get closeSaveFailed => 'A mentés sikertelen; a jegyzet nyitva marad.';
  @override
  String get actionRestore => 'Visszaállítás';
  @override
  String get actionEmpty => 'Üresítés';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Oldalsó sáv elrejtése';
  @override
  String get showSidebarTooltip => 'Oldalsó sáv megjelenítése';
  @override
  String get windowMinimizeTooltip => 'Kicsinyítés';
  @override
  String get windowMaximizeTooltip => 'Nagyítás';
  @override
  String get windowRestoreTooltip => 'Visszaállítás';
  @override
  String get windowCloseTooltip => 'Bezárás';
  @override
  String get tabFiles => 'Jegyzetek';
  @override
  String get tabSearch => 'Keresés';
  @override
  String get tabSettings => 'Beállítások';
  @override
  String get quickNoteTitle => 'Gyorsjegyzet';
  @override
  String get treeEmpty => 'Még nincs jegyzet';
  @override
  String get railHidePlace => 'Elrejtés a sávból';
  @override
  String get emptyLibraryTitle => 'Itt még nincs semmi';
  @override
  String get emptyLibraryBody =>
      'Minden jegyzet egy Markdown-fájl a kiválasztott mappában.';
  @override
  String get emptyLibraryWrite => 'Írd meg az első jegyzetet';
  @override
  String get emptyLibraryWriteHint => 'Adj neki nevet, és kezdj írni';
  @override
  String get emptyLibraryImportFolderHint => 'Obsidian-széf is lehet';
  @override
  String get emptyLibraryImportNotion => 'Importálás a Notionból';
  @override
  String get emptyLibraryImportNotionHint => 'Az exportált fájlból';
  @override
  String get selectANote => 'Jegyzet kiválasztása';
  @override
  String get showListTooltip => 'Lista megjelenítése';
  @override
  String get editRawTooltip => 'Nyers szerkesztés';

  @override
  String get sortLastModified => 'Utoljára módosítva';

  @override
  String get sortDateCreated => 'Létrehozás dátuma';

  @override
  String get sortSize => 'Méret';

  @override
  String get sortAscending => 'Növekvő';

  @override
  String get sortDescending => 'Csökkenő';
  @override
  String get viewList => 'Lista';
  @override
  String get viewGrid => 'Rács';
  @override
  String get viewGroup => 'Nézet';
  @override
  String get folderUpTooltip => 'Fel (Alt+Fel)';
  @override
  String get breadcrumbMoreTooltip => 'További mappák';
  @override
  String get libraryCrumb => 'Könyvtár';
  @override
  String folderEmpty(String name) => 'Még nincs semmi itt: $name';
  @override
  String get folderEmptyHint =>
      'Koppints a + gombra jegyzet vagy mappa létrehozásához.';
  @override
  String get newNoteTitle => 'Új jegyzet';
  @override
  String get newItemTooltip => 'Új';
  @override
  String get closeMenuTooltip => 'Bezárás';
  @override
  String get shellActionFailed => 'A műveletet nem sikerült befejezni';
  @override
  String get newFolderTitle => 'Új mappa';
  @override
  String get newNoteSameFolder => 'Új jegyzet ugyanabban a mappában';
  @override
  String get newFromTemplateSameFolder => 'Új sablonból ugyanabban a mappában';
  @override
  String trashOriginalPath(String path) => 'itt volt: $path';
  @override
  String get trashOriginalRoot =>
      'a k\u00f6nyvt\u00e1r gy\u00f6ker\u00e9ben volt';
  @override
  String trashItemCount(int count) => count == 1 ? '1 elem' : '$count elem';
  @override
  String get newNoteHere => 'Új jegyzet ide';
  @override
  String get newAudioNoteHere => 'Új hangjegyzet ide';
  @override
  String get newSlidesHere => 'Új bemutató ide';
  @override
  String get newFlashcardsHere => 'Új kártyák ide';
  @override
  String get newFolderHere => 'Új mappa ide';
  @override
  String get newListNoteTitle => 'Új listajegyzet';
  @override
  String get newListNoteDefault => 'A listám';
  @override
  String get setAsQuickNote => 'Beállítás gyorsjegyzetnek';
  @override
  String get currentQuickNote => 'Jelenlegi gyorsjegyzet';
  @override
  String pinnedSectionCount(int count) => 'Rögzített · $count';
  @override
  String get templateFolderTitle => 'Sablonmappa';
  @override
  String get newFromTemplateTitle => 'Új sablonból';
  @override
  String get newFromTemplateHere => 'Új sablonból ide';
  @override
  String get templateOpenFailed => 'A sablont nem sikerült megnyitni';
  @override
  String get templateFormTitle => 'Sablon kitöltése';
  @override
  String get templateFormBacklink => 'Visszahivatkozás';
  @override
  String get templateFormNoNote => 'Nincs jegyzet';
  @override
  String get templateFormPickNote => 'Jegyzet kiválasztása';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Sablon helyőrzők';
  @override
  String get templateHelpSubtitle => 'Dátum, cím és a többi kitöltendő érték';
  @override
  String get quickNoteSubtitle =>
      'A jegyzet, amelyet a Gyorsjegyzet lap megnyit';
  @override
  String get listFolderSubtitle => 'Az új feladatlisták';
  @override
  String get templateFolderSubtitle => 'A „Új sablonból” forrása';
  @override
  String get attachmentsFolderSubtitle => 'Jegyzetbe illesztett képek és hang';
  @override
  String get templateHelpIntro =>
      'A sablon egy sima jegyzet lyukakkal. A jegyzet onnan való létrehozása '
      'a szöveget másolja, és kitölti a lyukakat.';
  @override
  String get templateHelpUnknown =>
      'A Niman által nem ismert helyőrző pontosan úgy marad, ahogy megírták, '
      'így a billentyűzet hiba a jegyzetben jelenik meg, nem pedig csendben '
      'egy sort tör.';
  @override
  String get templateHelpValuesTitle => 'Értékek';
  @override
  String get templateHelpTitleBody =>
      'A név, amelyik néven a jegyzet létrehozandó.';
  @override
  String get templateHelpDateBody =>
      'Ma és a jelenlegi idő. Mindkettő elfogad formátumot: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Dátum és idő együtt.';
  @override
  String get templateHelpUuidBody =>
      'Új azonosító, minden használatnál eltérő.';
  @override
  String get templateHelpCounterBody =>
      'Egy szám, amit név szerint számol, indítások között megőrződik: az '
      'első jegyzet 1-et ír, a következő 2-t. Ugyanez a név egy jegyzetben '
      'ugyanazt a számot írja; párosítsd |pad:3-mal.';
  @override
  String get templateHelpCursorBody =>
      'Ide állítsd a kurzort, amikor a jegyzet létrehozódik; a jelölőt nem '
      'írják be. Az első jelölő nyer, szűrők nélkül, csak új jegyzeteken — '
      'és a billentyűzet akkor is megnyílik, ha az autofókusz letiltva.';
  @override
  String get templateHelpDatesTitle => 'Dátum írása';
  @override
  String get templateHelpDatesBody =>
      'Ezek a dátum részeit jelentik egy formátumban. Minden más betű, így '
      'az egybesimás jelek szövege is. A hónapok és a hét napjai nevei '
      'követik az alkalmazás nyelvét.';
  @override
  String get templateHelpYear => 'év: 2026, 26';
  @override
  String get templateHelpMonth => 'hónap: 03, 3, március, már';
  @override
  String get templateHelpDay => 'nap: 09, 9, hétfő, h';
  @override
  String get templateHelpTime => 'órák, percek, másodpercek';
  @override
  String get templateHelpWeek => 'ISO hét és negyedév: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Szűrők';
  @override
  String get templateHelpFiltersBody =>
      'Az értéket szűrők követik, balról jobbra alkalmazva.';
  @override
  String get templateHelpCaseBody =>
      'Nagybetű, kisbetű és minden szó első betűje — egy szó, amit nagybetűvel '
      'írtál, nem változik.';
  @override
  String get templateHelpSlugBody =>
      'A szöveg hivatkozási formája, wikihivatkozás készítéséhez.';
  @override
  String get templateHelpPadBody =>
      'Vágd le a végeket; töltse ki nullákkal a kívánt szélességig; '
      'alternatíva használata, ha az érték üres.';
  @override
  String get templateHelpShiftBody =>
      'Dátum eltolása nap, hét, hónap vagy évvel — a jövő heti konferencia, '
      'a múlt hónap fájlja.';
  @override
  String get templateHelpSnapBody =>
      'Dátum rögzítése a hét, a hónap vagy az év elején vagy végén.';
  @override
  String get templateHelpAskTitle => 'Kérdezünk tőled valamit';
  @override
  String get templateHelpAskBody =>
      'A jegyzet létrehozása előtt űrlap jelenik meg, egy mező '
      'kérdésenként — és egy a visszahivatkozáshoz, ha a sablon megkívánja. '
      'Ugyanez a címke kétszer egy kérdés, és a válasza kitölti az összes '
      'előfordulást — a mappát és a fájlnevet is.';
  @override
  String get templateHelpAskFieldBody =>
      'Írásmező; a második kettőspont utáni szöveg az eleje.';
  @override
  String get templateHelpChoiceBody =>
      'Választás listából, vesszővel elválasztva.';
  @override
  String get templateHelpWhereTitle => 'Hová kerül a jegyzet';
  @override
  String get templateHelpWhereBody =>
      'Ezek nem szöveg: utasítások, a sablon saját frontmatterében lévő '
      'niman: blokkban élnek. A blokk fut, és törölődik, így soha nem '
      'jelenik meg a jegyzetben. Az értéke lehet helyőrző.';
  @override
  String get templateHelpFolderBody =>
      'A mappa, amelybe a jegyzet létrehozódik, létrehozásra, ha nincs. '
      'Enélkül a jegyzet oda kerül, ahol voltál.';
  @override
  String get templateHelpFilenameBody =>
      'Milyen névvel rendelkezik a jegyzet. A sablon, amely ezt mondja, nem '
      'kér név.';
  @override
  String get templateHelpAppendBody =>
      'Ha már létezik, a jegyzethez fűzi, nem pedig újat hoz létre. Így egy '
      'hónap tárgyalás egy fájl lesz.';
  @override
  String get templateHelpOpenBody =>
      'Mi történik, ha a jegyzet létezik: szerkesztő (alapértelmezett), '
      'előnézet, vagy semmi — a jegyzet archiválódik, és ahol voltál, ott '
      'maradsz.';
  @override
  String get templateHelpAroundTitle => 'Honnan jött';
  @override
  String get templateHelpParentBody =>
      'A jegyzet, amelyet az űrlapban választasz, képernyőn nyújtva; írd be '
      '[[{{parent}}]]-t visszahivatkozásként.';
  @override
  String get templateHelpFolderValueBody =>
      'A mappa, amelybe a jegyzet került.';
  @override
  String get templateHelpProjectBody =>
      'Annak a projektnek a mappája, amelyben a jegyzet készül; projekten '
      'kívül üres.';
  @override
  String get templateHelpClipboardBody =>
      'Amit a vágólap tart, és a szerkesztő kijelölése, amikor a jegyzet '
      'onnan indult.';
  @override
  String get templateHelpIncludeTitle => 'Egy rész újrafelhasználása';
  @override
  String get templateHelpIncludeBody =>
      'Más sablon beillesztése, hogy tíz sablon megosszon egy '
      'ellenőrzőlistát. Először a sablonmappában keres, a .md kihagyható. '
      'A saját kérdései ugyanabba az űrlapba kerülnek.';
  @override
  String get templateHelpExampleTitle => 'Mind egyben';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ nincs „$path” sablon';
  @override
  String includeCycle(String path) => '⚠ „$path” magába illeszt';
  @override
  String includeTooDeep(String path) =>
      '⚠ „$path” túl mélyen egymásba illesztve';
  @override
  String get frontmatterTitle => 'Tulajdonságok';
  @override
  String get frontmatterPanelTitle => 'Tulajdonságok panel';
  @override
  String get frontmatterPanelSubtitle =>
      'A jegyzet tulajdonságait mutatja felette. Csukva, amíg ki nem '
      'nyitod.';

  @override
  String get frontmatterPanelInSourceTitle => 'Tulajdonságpanel forrás módban';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Megjelenítés a forrásszöveg felett is, ahol a frontmatter '
      'blokk már látszik.';

  @override
  String get convertHtmlOnPasteTitle => 'HTML átalakítása beillesztéskor';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'A weboldalról másolt szöveg Markdownként kerül beillesztésre. A '
      '„Beillesztés Markdownként” parancs ilyenkor egyszerű szöveget '
      'illeszt be.';
  @override
  String get smartTypographyTitle => 'Okos tipográfia';
  @override
  String get smartTypographySubtitle =>
      'Gépelés közben az egyenes idézőjelek a jegyzet nyelve '
      'szerinti tipográfiai idézőjelekké, a -- nagykötőjellé (en), '
      'a --- gondolatjellé (em), a ... pedig három ponttá alakul. '
      'Soha nem kódban, képletben vagy tulajdonságban.';
  @override
  String get frontmatterShowRaw => 'Nyers YAML';
  @override
  String get frontmatterShowFields => 'Mezők';
  @override
  String get frontmatterAddField => 'Tulajdonság hozzáadása';
  @override
  String get frontmatterNewField => 'Új tulajdonság';
  @override
  String get frontmatterEditField => 'Tulajdonság szerkesztése';
  @override
  String get frontmatterKeyLabel => 'Kulcs';
  @override
  String get frontmatterValueLabel => 'Érték';
  @override
  String get frontmatterTypeLabel => 'Típus';
  @override
  String get frontmatterListHint => 'Az elemeket vesszővel válaszd el';
  @override
  String get frontmatterRemoveField => 'Tulajdonság eltávolítása';
  @override
  String get frontmatterNoFields => 'Nincs tulajdonság';
  @override
  String get frontmatterKeyUnavailable =>
      'Ez a tulajdonság már létezik, és itt nem szerkeszthető.';
  @override
  String get frontmatterTypeText => 'szöveg';
  @override
  String get frontmatterTypeNumber => 'szám';
  @override
  String get frontmatterTypeDate => 'dátum';
  @override
  String get frontmatterTypeBoolean => 'logikai';
  @override
  String get frontmatterTypeList => 'lista';
  @override
  String frontmatterInvalid(String reason) =>
      'A frontmatter nem olvasható: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'A „$template” sablon frontmatterje nem olvasható, így a mappát és a '
      'fájlnevet nem tette semmivel: $reason';
  @override
  String get templatePickerTitle => 'Sablonválasztó';
  @override
  String templatePickerEmpty(String folder) =>
      'Még nincs sablon. Helyezzen egy jegyzetet a $folder/ mappába, és az '
      'lesz.';

  // Tree actions.
  @override
  String get actionPin => 'Rögzítés';
  @override
  String get actionUnpin => 'Rögzítés feloldása';
  @override
  String get pinToWidget => 'Rögzítés widgetre';
  @override
  String get pinnedForWidget =>
      'Rögzítve: most addja a Megjegyzés-widgetet a kezdőképernyőhöz';
  @override
  String get pinWidgetUnavailable =>
      'A kezdőképernyő-widgetek Androidon érhetők el';

  @override
  String get widgetOffTodo =>
      'A teendők ki vannak kapcsolva ebben a könyvtárban';
  @override
  String get widgetOffStudy => 'A tanulás ki van kapcsolva ebben a könyvtárban';
  @override
  String get widgetOffWidgets =>
      'A kezdőképernyő-widgetek ki vannak kapcsolva ebben a könyvtárban';
  @override
  String get widgetOpenFeatures => 'Funkciók megnyitása';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Megjelenítés a fájlkezelőben';
  @override
  String get openInDefaultApp => 'Megnyitás az alapértelmezett alkalmazással';
  @override
  String get newTab => 'Új lap';
  @override
  String get launcherRecent => 'Legutóbbi jegyzetek';
  @override
  String get openNotesTooltip => 'Megnyitott jegyzetek';
  @override
  String get closeTabTooltip => 'Bezárás';
  @override
  String get openInNewTab => 'Megnyitás új lapon';
  @override
  String get splitRight => 'Felosztás jobbra';
  @override
  String get splitDown => 'Felosztás lefelé';
  @override
  String get moveToOtherPane => 'Áthelyezés a másik ablaktáblába';
  @override
  String get openBeside => 'Megnyitás mellette';
  @override
  String get actionOpen => 'Megnyitás';
  @override
  String get revealInTree => 'Megjelenítés a fában';
  @override
  String get closeAllNotes => 'Összes bezárása';
  @override
  String get tabCloseOthers => 'A többi bezárása';
  @override
  String get tabCloseToRight => 'Jobbra lévők bezárása';
  @override
  String get copyPathAction => 'Útvonal másolása';
  @override
  String get copyAsWikilinkAction => 'Másolás wikihivatkozásként';
  @override
  String get sidePanelTooltip => 'Oldalsó panel megjelenítése vagy elrejtése';
  @override
  String get historyAllVersions => 'Összes verzió';
  @override
  String get commandPaletteTitle => 'Parancspaletta';
  @override
  String get goToNoteTitle => 'Ugrás jegyzetre';
  @override
  String get paletteGroupNote => 'Jegyzet';
  @override
  String get paletteGroupEditor => 'Szerkesztő';
  @override
  String get paletteGroupView => 'Nézet';
  @override
  String get paletteGroupLibrary => 'Könyvtár';
  @override
  String get paletteGroupGoTo => 'Ugrás';
  @override
  String get appMenuTooltip => 'Menü';
  @override
  String get appMenuHelp => 'Súgó';
  @override
  String get macMenuWindow => 'Ablak';
  @override
  String get paletteGroupJournal => 'Napló';
  @override
  String get journalToday => 'Mai bejegyzés';
  @override
  String get journalPrevious => 'Előző bejegyzés';
  @override
  String get journalNext => 'Következő bejegyzés';
  @override
  String get commandNeedJournalEntry => 'Nyitott naplóbejegyzés kell hozzá';
  @override
  String journalCreateAsk(String day) =>
      'Még nincs bejegyzés erre a napra: $day. Létrehozza?';
  @override
  String journalTemplateMissing(String path) =>
      'A(z) $path naplósablon nem olvasható: a bejegyzés nélküle készült el.';
  @override
  String get journalIntro =>
      'Naponta egy jegyzet, sablonból készül, amikor először nyitja meg az '
      'adott napot. Ezek a beállítások a könyvtárral utaznak.';
  @override
  String get journalFolderTitle => 'Napló mappája';
  @override
  String get journalFolderSubtitle => 'Hová kerülnek a bejegyzések';
  @override
  String get journalEntryNameTitle => 'Bejegyzés neve';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM vagy M, DD vagy D a dátumhoz; a / mappát hoz létre; az '
      "'idézőjeles' szöveg változatlan marad";
  @override
  String journalEntryNamePreview(String path) => 'Mai bejegyzés: $path';
  @override
  String get journalEntryNameInvalid =>
      'Kell YYYY, egy hónap (MM vagy M) és egy nap (DD vagy D), és semmi, '
      'amit egy fájlnév nem tartalmazhat';
  @override
  String get journalTemplateTitle => 'Sablon';
  @override
  String get journalTemplateSubtitle => 'Mivel kezdődik egy új bejegyzés';
  @override
  String get journalTemplateNone => 'Nincs: címsor a dátummal';
  @override
  String get journalDayStartTitle => 'Az új nap kezdete';
  @override
  String get journalDayStartSubtitle =>
      'Későn fekszik? 04:00-kor az éjszaka még az előző naphoz tartozik';
  @override
  String get journalRecent => 'Legutóbbiak';
  @override
  String journalStreak(int days) => 'Sorozat napokban: $days';
  @override
  String get journalOnThisDay => 'Ezen a napon';
  @override
  String get journalWeeklyReview => 'Heti áttekintés';
  @override
  String get journalTasksDone => 'Elvégzett feladatok';
  @override
  String get journalWeekEmpty => 'Ezen a héten nincs semmi';
  @override
  String get journalNoEntry => 'Erre a napra nincs bejegyzés';
  @override
  String get journalOpenEntry => 'Megnyitás';
  @override
  String get journalNewEntry => 'Új naplóbejegyzés';
  @override
  String get journalShowCalendar => 'Naptár megjelenítése';
  @override
  String get journalFabToday => 'Mai naplóbejegyzés';
  @override
  String get journalEvents => 'Események';
  @override
  String get journalDayEntry => 'A nap bejegyzése';
  @override
  String get journalDayTasks => 'A nap feladatai';
  @override
  String journalWeek(int week) => 'Hét $week';
  @override
  String journalDueOn(String day) => 'Határidő: $day';
  @override
  String get commandsTitle => 'Parancsok';
  @override
  String get commandsIntro =>
      'A parancspaletta csak azokat a parancsokat kínálja, amelyek ott '
      'futtathatók, ahol éppen vagy. Itt van mind, és hogy melyik mikor '
      'jelenik meg.';
  @override
  String get commandsKeysNote =>
      'Itt semmi sem változik. A billentyűk a Billentyűparancsokban '
      'beállítottak, és követnek minden ott végzett módosítást.';
  @override
  String get commandsOpenShortcuts =>
      'Billentyűk módosítása a Billentyűparancsokban';
  @override
  String get commandsChangeKeyTooltip => 'Módosítás a Billentyűparancsokban';
  @override
  String get commandsSubtitle => 'Mit futtathat a parancspaletta, és mikor';
  @override
  String get keyboardShortcutsSubtitle =>
      'Minden parancs billentyűinek módosítása';
  @override
  String get commandNeedNone => 'Mindig elérhető';
  @override
  String get commandNeedOpenNote => 'Nyitott jegyzet kell hozzá';
  @override
  String get commandNeedTextNote => 'Nyitott szöveges jegyzet kell hozzá';
  @override
  String get commandNeedProseNote => 'Prózai jegyzet szükséges';
  @override
  String get commandNeedWideWindow => 'Csak széles ablakban';
  @override
  String get commandNeedDesktop => 'Csak asztali gépen';
  @override
  String get commandNeedNotInZen => 'Nem Zen módban';
  @override
  String get commandNeedZenRoom =>
      'Asztali gép, jegyzettel egy lapon megnyitva';
  @override
  String get commandNeedPreview => 'Bekapcsolt előnézettel, szöveges jegyzeten';
  @override
  String get commandNeedTwoEditors => 'Mindkét szerkesztő bekapcsolásával';
  @override
  String get searchBoxLabel => 'Keresés vagy futtatás';
  @override
  String get searchCloseTooltip => 'Keresés bezárása';
  @override
  String get paletteAll => 'Mind';
  @override
  String get paletteShowAllBeside => 'Összes találat megjelenítése oldalt';
  @override
  String get paletteShowAll => 'Összes találat megjelenítése';
  @override
  String paletteNewNote(String text) => 'Új jegyzet „$text”';
  @override
  String get paletteFilterFooter => 'tab a szűréshez';
  @override
  String get paletteHint => 'Jegyzetek, teendők és parancsok keresése';
  @override
  String get paletteNoResults => 'Nincs találat';
  @override
  String get paletteCommands => 'Parancsok';
  @override
  String get paletteNotes => 'Jegyzetek';
  @override
  String get paletteFooter => '↑↓ mozgás · ↵ használat · esc bezárás';
  @override
  String get paletteFooterTouch =>
      'Koppints a futtatáshoz · a gombostű fent tartja';
  @override
  String get palettePinned => 'Kitűzve';
  @override
  String get palettePin => 'Kitűzés';
  @override
  String get paletteUnpin => 'Levétel';
  @override
  String get palettePinFooter => 'alt+P a kitűzéshez';
  @override
  String get spellCheckScanning => 'Jegyzet ellenőrzése…';
  @override
  String get spellCheckAgain => 'Ellenőrzés újra';
  @override
  String spellCheckCapped(int count) =>
      'Az első $count látható: javíts ki néhányat, majd ellenőrizz újra a '
      'többiért';
  @override
  String get dropHint =>
      'Húzz ide Markdown-fájlokat a megnyitáshoz, vagy egy mappát az '
      'importáláshoz';
  @override
  String get dropNothing =>
      'Az asztali környezet nem adott át fájlt ehhez az ejtéshez.';
  @override
  String get importFolderAction => 'Importálás';
  @override
  String get notionImportTitle => 'Notion-exportálás importálása';
  @override
  String get notionImportFailed => 'A Notion-exportot nem sikerült importálni';
  @override
  String get icsImportTitle => 'Események importálása .ics fájlból';
  @override
  String get icsExportTitle => 'Események exportálása .ics fájlba';
  @override
  String icsImported(int count) => 'Importált események: $count';
  @override
  String icsDuplicates(int count) => 'Már a naptárban van: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Naponként kiírt ismétlődő események: $events, összesen $lines esemény';
  @override
  String icsUnsupported(int count) =>
      'Csak az első napon megtartott ismétlődő események: $count';
  @override
  String icsSkipped(int count) => 'Kihagyva: $count';
  @override
  String get icsImportFailed => 'Ezt a fájlt nem sikerült importálni';
  @override
  String icsExported(int count) => 'Exportált események: $count';
  @override
  String get icsExportAll => 'Minden esemény';
  @override
  String get icsExportRange => 'Időszak kiválasztása…';
  @override
  String get icsExportQuestion => 'Mely eseményeket exportálja?';
  @override
  String dropRejected(String names) =>
      'Itt csak Markdown-fájlok, EPUB-könyvek és mappák nyílnak meg: $names';
  @override
  String importFolderTitle(String name) => 'Importálod: „$name”?';
  @override
  String importFolderBody(int count) =>
      'A Markdown-fájljai ($count) a könyvtár egy új mappájába másolódnak. A '
      'behúzott mappa változatlan marad.';
  @override
  String importFolderDone(String folder) => 'Importálva ide: $folder';
  @override
  String importFolderEmpty(String name) => 'Nincs Markdown-fájl itt: $name';
  @override
  String get importFolderSettingsTitle => 'Mappa importálása';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'A Markdown-fájljai ($notes) átmásolódnak, a weboldalai ($pages) pedig '
      'jegyzetekké alakulnak, a könyvtár egy új mappájában. Az eredeti mappa '
      'változatlan marad.';
  @override
  String get importFolderTooLarge => 'Ez a mappa túl nagy az importáláshoz';
  @override
  String get importFolderFailed => 'A mappát nem sikerült importálni';
  @override
  String get importFolderReading => 'A mappa beolvasása…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importálva ide: $folder (kihagyott fájlok: $count)';
  @override
  String get epubConvertCommand => 'EPUB átalakítása Markdownná…';
  @override
  String get epubConvertSettingsTitle => 'EPUB átalakítása Markdownná';
  @override
  String get epubConvertReading => 'A könyv olvasása…';
  @override
  String get convertPerChapter => 'Fejezetenként egy jegyzet';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Jegyzetek: $notes · mappák: $folders';
  @override
  String get convertOneNote => 'Egyetlen jegyzet';
  @override
  String get convertOneNoteDetail => 'Az egész könyv egyetlen jegyzetben';
  @override
  String get convertInto => 'Ide';
  @override
  String get convertTargetNote => 'Markdown jegyzet';
  @override
  String get convertStart => 'Átalakítás';
  @override
  String convertProgress(int done, int total) => 'Írás: $done / $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Átalakítva ide: $made (jegyzetek: $notes, képek: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ez a könyv védett (DRM): a szövege nem alakítható át';
  @override
  String epubConvertNotABook(String name) => '„$name” nem olvasható EPUB';
  @override
  String get epubConvertTooLarge => 'Ez a könyv túl nagy az átalakításhoz';
  @override
  String get addBookToLibrary => 'Hozzáadás a könyvtárhoz';
  @override
  String addBookFailed(String name) =>
      'A(z) $name nem adható hozzá a könyvtárhoz';
  @override
  String get convertChapterName => '{n}. fejezet';
  @override
  String get convertOpening => 'Előzéklapok';
  @override
  String get convertContents => 'Tartalom';
  @override
  String get epubConvertPickTitle => 'Válassz egy átalakítandó EPUB-ot';
  @override
  String get htmlConvertCommand => 'HTML átalakítása Markdownná…';
  @override
  String get htmlConvertSettingsTitle => 'HTML-fájl átalakítása Markdownná';
  @override
  String get htmlConvertPickTitle => 'Válassz egy átalakítandó HTML-fájlt';
  @override
  String get htmlConvertReading => 'Az oldal beolvasása…';
  @override
  String htmlConvertMany(int count) => 'HTML-fájlok: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name” nem olvasható';
  @override
  String get htmlConvertTooLarge => 'Ez az oldal túl nagy az átalakításhoz';
  @override
  String get htmlConvertCharset => 'Az oldal szövegkódolása nem támogatott';
  @override
  String get htmlDropTitle => 'Mi legyen az eldobott HTML-lel?';
  @override
  String get htmlDropConvertDetail =>
      'Jegyzet készítése az oldalból a képeivel együtt';
  @override
  String get htmlDropAttach => 'Csatolás';
  @override
  String get htmlDropAttachDetail =>
      'A fájl megtartása a megnyitott jegyzet mellett, változatlanul';
  @override
  String get htmlDropBoth => 'Csatolás és átalakítás';
  @override
  String get htmlDropBothDetail =>
      'A fájl megtartása a megnyitott jegyzet '
      'mellett, és jegyzet készítése az oldalból';
  @override
  String get htmlDropNeedsNote =>
      'A csatoláshoz a könyvtárban meg kell nyitni egy jegyzetet';
  @override
  String get openFileTitle => 'Fájl megnyitása';
  @override
  String get outsideFileNote =>
      'Könyvtáron kívül: a helyén mentődik, nincs indexelve, nincs előzmény, '
      'a hivatkozások nem nyílnak meg';
  @override
  String get typewriterOn => 'Írógépmód bekapcsolása';
  @override
  String get typewriterOff => 'Írógépmód kikapcsolása';
  @override
  String get typewriterTitle => 'Írógépmód';
  @override
  String get formatNoteTitle => 'Markdown rendbetétele';
  @override
  String get formatNoteDone => 'A jegyzet rendbe lett téve.';
  @override
  String get exportTitle => 'Exportálás';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Az alkalmazáson kívül';
  @override
  String get exportDestinationOutsideDetail =>
      'A rendszer párbeszédablakában választott helyre kerül';
  @override
  String get exportDestinationLibrary => 'A könyvtárba';
  @override
  String get exportDestinationLibraryDetail => 'A könyvtár egy mappájába kerül';
  @override
  String exportDestinationWhat(String format, String name) =>
      '„$name” exportálása $format formátumban';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportálás';
  @override
  String get pdfPaperTitle => 'PDF-papír';
  @override
  String get pdfPaperSubtitle =>
      'A lap, amelyre az exportált PDF készül, minden könyvtárban';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportálva ide: $place';
  @override
  String exportFailed(Object error) => 'Az exportálás nem sikerült: $error';
  @override
  String get exportSelectionName => 'Kijelölés';
  @override
  String get exportLibraryTitle => 'Könyvtár exportálása…';
  @override
  String get exportNoteTitle => 'Jegyzet exportálása…';
  @override
  String get exportNoteOpenOne => 'Nyisson meg egy jegyzetet az exportáláshoz';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Könyv metaadatok nélkül';
  @override
  String get exportEpubNoIndex =>
      'Ebben a mappában nincs index.md a gyökérben. A könyv a mappa '
      'nevét viseli, és nem lesz szerzője, borítója vagy sorozata.';
  @override
  String get exportEpubNoFrontmatter =>
      'Az index.md nem tartalmaz frontmattert. A könyv a mappa nevét '
      'viseli, és nem lesz szerzője, borítója vagy sorozata.';
  @override
  String get exportAnyway => 'Exportálás mégis';
  @override
  String get exportPdfPicture =>
      'A PDF az oldalak képe; választható szöveghez telepítsd a böngészőt.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'A PDF-motor hibázott ($reason): a jegyzet képként készült el.';

  @override
  String get exportPdfNoEngineTitle => 'PDF képként';

  @override
  String get exportPdfNoEngine =>
      'Ezen a gépen nem található böngésző. A jegyzet az oldalak '
      'képként rajzolódik ki: a szöveg nem jelölhető ki és nem '
      'kereshető, a hosszú jegyzet pedig tovább tart.';
  @override
  String get lintFixAll => 'Összes javítása';
  @override
  String get lintTooLong =>
      'Ez a jegyzet túl hosszú ahhoz, hogy itt ellenőrizzük.';
  @override
  String get formatNoteAlreadyTidy => 'A jegyzet már rendben volt.';
  @override
  String get lintRulesTitle => 'Markdown-szabályok';
  @override
  String get lintRulesSubtitle =>
      'Mit rendez a tisztítás: üres sorok a listákban, feladatjelölők, a '
      'jelölő utáni térközök és kódblokkok.';
  @override
  String get lintRulesReset => 'Alapértelmezések visszaállítása';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Mind a(z) $all' : '$on / $all';
  @override
  String get lintRuleTightLists => 'Sűrű listák';
  @override
  String get lintRuleTaskMarker => 'Feladatjelölők';
  @override
  String get lintRuleListSpacing => 'Listatérközök';
  @override
  String get lintRuleClosingFence => 'Kódblokk lezárása';
  @override
  String get lintRuleFenceLanguage => 'Kódblokk nyelve';
  @override
  String get lintRuleJoinWrappedItems => 'Tördelt listaelemek összevonása';
  @override
  String get lintRuleJoinParagraphLines => 'Tördelt bekezdések összevonása';
  @override
  String get lintRuleSplitParagraphLines => 'Sorok szétválasztása bekezdésekre';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Kényszerített sortörések bekezdésekké alakítása';
  @override
  String get tidyOnCloseTitle => 'Markdown rendbetétele bezáráskor';
  @override
  String get tidyOnCloseSubtitle =>
      'Egy szerkesztett jegyzet bezárásakor a Markdownja rendbe lesz téve, '
      'akárcsak a „Markdown rendbetétele” paranccsal. A 4 MB-nál nagyobb '
      'jegyzetek változatlanok maradnak.';
  @override
  String get typewriterSubtitle =>
      'Az éppen írt sor a szerkesztő közepén marad';
  @override
  String get zenMode => 'Zen mód';
  @override
  String get zoomIn => 'Nagyítás';
  @override
  String get zoomOut => 'Kicsinyítés';
  @override
  String get zoomReset => 'Nagyítás visszaállítása';
  @override
  String get zenModeEnter => 'Zen mód bekapcsolása';
  @override
  String get zenModeLeave => 'Kilépés a zen módból';
  @override
  String get keySpace => 'Szóköz';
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
  String get keyArrowUp => 'Fel';
  @override
  String get keyArrowDown => 'Le';
  @override
  String get keyArrowLeft => 'Balra';
  @override
  String get keyArrowRight => 'Jobbra';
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
  String get shortcutNone => 'Nincs billentyűparancs';
  @override
  String get shortcutRestoreDefaults => 'Alapértékek visszaállítása';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Visszaállítod az összes billentyűparancsot úgy, ahogy a Niman '
      'szállítja?';
  @override
  String get shortcutRevert => 'Vissza az alapértékre';
  @override
  String get shortcutClear => 'Billentyűparancs eltávolítása';
  @override
  String get shortcutCapturePrompt =>
      'Nyomd le a billentyűket. Az Esc és a Tab is rögzül: a Mégse gombbal '
      'léphetsz ki.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Adj hozzá Ctrl-t, Alt-ot vagy Metát: egy billentyű magában gépelésre '
      'való.';
  @override
  String get shortcutMove => 'Áthelyezés';
  @override
  String get shortcutUseAnyway => 'Használat mégis';
  @override
  String get shortcutUndo => 'Visszavonás';
  @override
  String get shortcutRedo => 'Ismétlés';
  @override
  String shortcutCaptureTitle(String command) => 'Billentyűk: $command';
  @override
  String shortcutConflict(String keys, String other) =>
      'A(z) $keys már a(z) $other parancsé. Áthelyezed ide? A(z) $other '
      'billentyűparancs nélkül marad.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      'A(z) $keys a szövegmezőkben és a szerkesztőben $what is. Ott a '
      'parancsod veszi át.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      'A(z) $keys a szövegmezőkben és a szerkesztőben $what is. Ott ez a '
      'kurzorbillentyű veszi át.';
  @override
  String get openFileMissing => 'Ennek a jegyzetnek a fájlja nincs a lemezen';
  @override
  String get openFileFailed =>
      'A jegyzetet nem sikerült a Nimanon kívül megnyitni';
  @override
  String get attachmentUnreadable => 'Ezt a fájlt nem sikerült megjeleníteni.';
  @override
  String get attachmentMissing => 'Ez a fájl nincs a lemezen.';
  @override
  String get attachmentOpenFailed =>
      'A fájlt nem sikerült a Nimanon kívül megnyitni.';
  @override
  String get pictureEditAction => 'Forgatás és vágás';
  @override
  String get pictureRotateLeft => 'Forgatás balra';
  @override
  String get pictureRotateRight => 'Forgatás jobbra';
  @override
  String get pictureSaveCopy => 'Mentés másolatként';
  @override
  String get pictureReplace => 'Az eredeti cseréje';
  @override
  String pictureSaved(String name) => 'Mentve mint $name';
  @override
  String get pictureReplaced => 'Lecserélve. A régi kép a kukában van.';
  @override
  String get pictureEditFailed => 'A képet nem sikerült elmenteni.';
  @override
  String get copyPlaceLink => 'Hivatkozás másolása erre a helyre';
  @override
  String get placeLinkCopied => 'Hivatkozás másolva';
  @override
  String pdfPageLabel(String name, int page) => '$name, $page. o.';
  @override
  String get annotationsFolderTitle => 'Kommentárok mappája';
  @override
  String get annotationsFolderSubtitle =>
      'PDF-et vagy könyvet kommentáló jegyzetek';
  @override
  String get captureFolderTitle => 'Webes mentések mappája';
  @override
  String get captureFolderSubtitle =>
      'Új jegyzetként mentett weboldalak és idézetek';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Exportálási mappa';
  @override
  String get exportOpensInSubtitle =>
      'Hol nyílik meg az exportálás mentési ablaka';
  @override
  String get exportOpensInSystem => 'Ahol a rendszer megnyitja';
  @override
  String get exportOpensInLibrary => 'Ennek a könyvtárnak a mappája';
  @override
  String get annotationNoteSuffix => 'Kommentár';
  @override
  String get annotateAction => 'Kommentálás';
  @override
  String get annotationCommentHint => 'A megjegyzésed';
  @override
  String get annotationSaved => 'Kommentár mentve';
  @override
  String get annotationOpenNote => 'Jegyzet megnyitása';
  @override
  String get annotationFailed => 'A kommentárt nem sikerült menteni';

  @override
  String get bookmarks => 'Könyvjelzők';

  @override
  String get bookmark => 'Könyvjelző';

  @override
  String get bookmarkAdd => 'Könyvjelző ide';

  @override
  String get bookmarkRemove => 'Könyvjelző eltávolítása';

  @override
  String get bookmarkRemoved => 'Könyvjelző eltávolítva';

  @override
  String get bookmarkFailed => 'A könyvjelzőt nem sikerült menteni';

  @override
  String get bookmarkNeedsLibrary =>
      'Könyvjelzők mentéséhez add hozzá a könyvtárhoz.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Olvasás inkognitó módban';

  @override
  String get incognitoStop => 'Inkognitó mód kikapcsolása';

  @override
  String get incognitoOn => 'Inkognitó: az olvasási hely nem lesz elmentve';

  @override
  String get incognitoTurnOff => 'Kikapcsolás';

  @override
  String get incognitoAsk =>
      'Visszatérsz a mentett helyre, vagy innen folytatod? Ha folytatod, ez '
      'lesz a mentett hely.';

  @override
  String get incognitoGoBack => 'Vissza a mentett helyre';

  @override
  String get incognitoGoOn => 'Folytatás innen';

  @override
  String get bookmarksFilter => 'Könyvjelzők szűrése';

  @override
  String get bookmarksEmpty =>
      'Még nincs könyvjelző. A könyvjelző gomb megjegyzi, hol tartasz az '
      'olvasásban.';

  @override
  String get bookmarkRename => 'Könyvjelző átnevezése';

  @override
  String get movedToTrash => 'A kukába került';
  @override
  String get movedMessage => 'Áthelyezve';
  @override
  String treeMarkedCount(int count) => 'Kijelölve: $count';
  @override
  String get holidaysTitle => 'Ünnepek';
  @override
  String get holidaysShownTitle => 'Ünnepi díszítés';
  @override
  String get holidaysShownSubtitle =>
      'Egy rajz a kezdőlapon az ünnepeken, a jegyzetekben soha';
  @override
  String get holidaysMotionTitle => 'Animáció';
  @override
  String get holidaysMotionSubtitle =>
      'Naponta egyszer, három másodpercnél rövidebben';
  @override
  String get holidaysDaysTitle => 'Napok';
  @override
  String get holidaysDaysSubtitle =>
      'Kezdetben a nyelvedhez tartozók, egyenként választhatók';
  @override
  String holidaysDaysValue(int on, int all) => '$all/$on';
  @override
  String get holidaysForEveryone => 'Mindenkinek';
  @override
  String get holidaysForLanguage => 'A nyelvedhez';
  @override
  String get holidaysOthers => 'Egyéb';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Újév',
    Holiday.valentine => 'Valentin-nap',
    Holiday.easter => 'Húsvét',
    Holiday.bookDay => 'A könyv napja',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Karácsony',
    Holiday.epiphany => 'Vízkereszt',
    Holiday.lunarNewYear => 'Holdújév',
    Holiday.carnival => 'Farsang',
    Holiday.firstMarch => 'Március elseje (Mărțișor)',
    Holiday.midsummer => 'Nyárközép',
    Holiday.diwali => 'Díváli',
    Holiday.saintNicholas => 'Mikulás',
  };
  @override
  String get treeBoxesTitle => 'Jelölőnégyzetek mindig láthatók';
  @override
  String get treeBoxesSubtitle =>
      'A fájllista minden sorának végén lévő jelölőnégyzet egy kattintással '
      'kijelöli a sort; jegyzet megnyitása megtartja a jelöléseket. Csak '
      'számítógépen.';
  @override
  String get selectRowAction => 'Kijelölés';
  @override
  String get selectAllInFolderAction => 'A mappa összes fájljának kijelölése';
  @override
  String get deselectInFolderAction => 'A mappa fájljai kijelölésének törlése';
  @override
  String get selectionCloseTooltip => 'Összes kijelölés törlése';
  @override
  String get deletedMessage => 'Törölve';
  @override
  String deleteForeverConfirm(String name) => '$name véglegesen törlődik';

  @override
  String deleteNotesToo(int count) =>
      'A kapcsolódó jegyzetek törlése is ($count)';

  @override
  String get deleteFileOnly => 'Csak a fájl törlése';
  @override
  String get chooseDestination => 'Cél kiválasztása';
  @override
  String get libraryRoot => 'A könyvtár gyökere';
  @override
  String moveTitle(String name) => '$name áthelyezése';
  @override
  String headingLevelLabel(int level) => '$level. szintű cím';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Még nincs gyorsjegyzet. Válassz egy meglévő jegyzetet, vagy hozz '
      'létre egyet — a gyorsjegyzet itt nyílik meg.';
  @override
  String get quickNoteChooseAction => 'Jegyzet kiválasztása…';
  @override
  String get quickNoteCreateAction => 'Új jegyzet létrehozása…';
  @override
  String get quickNoteNewTitle => 'Új gyorsjegyzet';
  @override
  String get quickNotePickerTitle => 'Gyorsjegyzet-választó';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Új mappa';
  @override
  String get folderPickerEmpty => 'Még nincs mappa';
  @override
  String get folderPickerFilter => 'Mappák szűrése';
  @override
  String get listFolderTitle => 'Listamappa';
  @override
  String get attachmentsFolderTitle => 'Mellékletmappa';

  // Trash (M1).
  @override
  String get trashEmpty => 'A kuka üres';
  @override
  String get trashFilterHint => 'Szűrés név szerint';
  @override
  String get trashNoMatches => 'Nincs találat';
  @override
  String get trashEmptyAction => 'Kuka kiürítése';
  @override
  String get trashEmptyConfirm =>
      'Ez véglegesen törli mindazt, ami a kukában van, ideértve azokat az '
      'elemeket is, amelyeket a Niman nem rakott ide.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name véglegesen törlődik (visszaállítás nélkül)';
  @override
  String get trashDeletePermanently => 'Végleges törlés';
  @override
  String get trashActionFailed =>
      'A jegyzetet nem sikerült visszaállítani vagy törölni';
  @override
  String get trashEmptyFailed => 'A kukát nem sikerült kiüríteni';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Nyissa meg a Markdown jegyzetek mappáját könyvtárként';
  @override
  String get openLibraryExisting => 'Meglévő megnyitása';
  @override
  String get openLibraryCreate => 'Új létrehozása';
  @override
  String get openLibraryCreateTitle => 'Új könyvtár létrehozása';
  @override
  String get openLibraryFolderName => 'A mappa neve';
  @override
  String get openLibraryChooseFolder => 'A könyvtár mappájának kiválasztása';
  @override
  String get openLibraryNoneInDocuments =>
      'Még nincs itt könyvtár: hozz létre egyet.';
  @override
  String get openLibraryChooseParent =>
      'A mappa kiválasztása, amelybe a könyvtár létrehozandó';
  @override
  String get openLibraryUnsupported =>
      'Ez a mappa nem támogatja. Válassz mappát a készülék tárolóhelyéből.';
  @override
  String get indexingTitle => 'Indexelés…';
  @override
  String get indexingPartial =>
      'Az indexelés még folyamatban van: az eredmények hiányosak lehetnek.';
  @override
  String indexingCount(int done, int total) => '$done / $total jegyzet';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'A könyvtáraid';
  @override
  String get libraryUnreachable => 'Nem érhető el';
  @override
  String get libraryOpenedToday => 'Ma nyitott';
  @override
  String get libraryOpenedYesterday => 'Tegnap nyitott';
  @override
  String libraryOpenedDaysAgo(int days) => '$days napja ezelőtt nyitott';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Nyitva ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Most nyitva';
  @override
  String get switchLibraryTitle => 'Könyvtár váltása';
  @override
  String get libraryForget => 'Elfelejtés';
  @override
  String libraryForgetTitle(String name) => 'Elfelejtjük: „$name”?';
  @override
  String get libraryForgetExplained =>
      'Ez a listáról eltűnik. A könyvtár mappája, jegyzetei és beállításai '
      'érintetlenül maradnak, az újra megnyitás visszaállítja.';

  @override
  String get libraryForgetOpenExplained =>
      'Ez a könyvtár most nyitva van: először bezárul, aztán eltűnik a '
      'listáról. A mappa, a jegyzetek és a benne lévő könyvtárbeállítások '
      'érintetlenek maradnak, és az újbóli megnyitás visszahozza.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Fájlhozzáférés megadása';
  @override
  String get storageAccessNeeded =>
      'A Niman nem tudja olvasni a jegyzeteidet „Minden fájlhoz hozzáférés” '
      'nélkül. Adja meg a könyvtár megnyitásához.';
  @override
  String get storageAccessExplained =>
      'A Niman a jegyzeteidet sima fájlokként olvassa, így az Androidnak meg '
      'kell adnia neki minden fájlhoz való hozzáférést. Semmit nem küldünk, '
      'és csak a kiválasztott könyvtár mappáját olvassuk.';
  @override
  String folderAccessDenied(Object error) =>
      'A rendszer nem adta meg a mappa hozzáférését: $error';
  @override
  String folderPickFailed(Object error) =>
      'A mappa kiválasztása nem sikerült: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'A könyvtár útvonala';
  @override
  String get reindexTitle => 'Újra indexelés most';
  @override
  String get reindexDone => 'Újra indexelés kész';
  @override
  String get reindexFailed => 'A könyvtárat nem sikerült újraolvasni';
  @override
  String get closeLibraryTitle => 'Könyvtár bezárása';
  @override
  String get exportLogTitle => 'Hibakeresési napló exportálása';
  @override
  String get exportLogSubtitle =>
      'A naplózott események mentése egy fájlba, amelyet kiválasztasz';
  @override
  String get exportLogEmpty => 'A hibakeresési napló bufferje üres';
  @override
  String get quickNoteUnset => 'Nincs beállítva';
  @override
  String exportLogDone(Object target) =>
      'A hibakeresési napló ide exportálva: $target';
  @override
  String exportLogFailed(Object error) => 'Az exportálás nem sikerült: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Nincs pontos, teljes szó találat a „$term” esetén';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '$occurrences „$term” előfordulás csere $notes jegyzetben';
  @override
  String replaceSkipped(int skipped) => ' ($skipped nyitott jegyzet kihagyva)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Nincs pontos, teljes szó találat a „$term” esetén'
      '${only == null ? '' : ' a $only-ban'}';
  @override
  String get replaceScopeWholeLibrary => 'a teljes könyvtár';
  @override
  String replaceScopeNote(String note) => '$note fájlban';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? '1 jegyzetben' : '$count jegyzetekben';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 jegyzetet nem sikerült kiírni)'
      : ' ($count jegyzetet nem sikerült kiírni)';

  // About (issue #80).
  @override
  String get versionTitle => 'Verzió';
  @override
  String get changelogTitle => 'Változási napló';
  @override
  String get changelogEmpty => 'Nincs elérhető naplóbejegyzés';
  @override
  String get changelogProjectsNotice =>
      'A projektek intenzív fejlesztés alatt állnak: a működésük a következő '
      'frissítésekben még változhat.';

  @override
  String changelogWhatsNew(String version) =>
      'Újdonságok a(z) $version verzióban';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Előzmények';
  @override
  String get noteMenuTooltip => 'Jegyzetműveletek';
  @override
  String get historyCurrentVersion => 'Jelenlegi verzió';
  @override
  String get historyCurrentSubtitle => 'A jegyzet jelenlegi állapota';
  @override
  String get historyToday => 'Ma';
  @override
  String get historyYesterday => 'Tegnap';
  @override
  String get historyReasonSession => 'szerkesztés előtt';
  @override
  String get historyReasonInterval => 'szerkesztés közben';
  @override
  String get historyReasonRestore => 'visszaállítás előtt';
  @override
  String get historyReasonSync => 'szinkronizálás előtt';
  @override
  String get historyReasonReplace => 'csere előtt';
  @override
  String get historyReasonExternal => 'a Nimanen kívül módosítva';
  @override
  String get historyReasonUnknown => 'helyreállított';
  @override
  String get historySyncBase => 'szinkronalap';
  @override
  String get historyEmpty =>
      'Még nincsenek verziók. A Niman ment egyet, amikor elkezded szerkeszteni '
      'a jegyzetet, majd írás közben legfeljebb néhány percenként egyet.';
  @override
  String historyKept(int kept, int limit) => '$kept/$limit verzió megőrizve';
  @override
  String get historyBaseKept => 'A szinkronalap a korláton felül is megmarad.';
  @override
  String get historyOff =>
      'Az előzmények ki vannak kapcsolva ebben a könyvtárban '
      '(Beállítások, Kuka és kronológia).';
  @override
  String get historyKeepAction => 'Verzió megőrzése…';
  @override
  String get historyKeepTitle => 'A verzió megőrzése ezen a néven';
  @override
  String historyKeptDone(String name) => 'Megőrizve "$name" néven';
  @override
  String get historyReasonKept => 'kézzel megőrizve';
  @override
  String get historyKeptRelease => 'Megőrzés megszüntetése';
  @override
  String get historyCompareTooltip => 'Két verzió összehasonlítása';
  @override
  String get historyCompareAction => 'Összehasonlítás';
  @override
  String get historyComparePick =>
      'Válasszon két verziót az összehasonlításhoz';
  @override
  String get historyCompareVersionsSubtitle =>
      'Mi változott a régebbi verzióról az újabbra';
  @override
  String get historyLoadFailed => 'Az előzmények nem olvashatók';
  @override
  String get historyCompareSubtitle => 'Összevetve a jelenlegi verzióval';
  @override
  String get historyTabChanges => 'Változások';
  @override
  String get historyTabVersion => 'Verzió';
  @override
  String get historyNoChanges =>
      'Ugyanaz a szöveg, mint a jelenlegi verzióban.';
  @override
  String get historyRestoreAction => 'Visszaállítás erre a verzióra';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Visszaállítod ezt a verziót: $when?';
  @override
  String get historyRestoreConfirmBody =>
      'A jelenlegi szöveg előbb bekerül az előzményekbe, így bármikor '
      'visszatérhetsz.';
  @override
  String get historyRestoreConfirm => 'Visszaállítás';
  @override
  String historyRestored(String when) => 'Verzió visszaállítva: $when';
  @override
  String get historyRestoreFailed => 'A verzió nem állítható vissza';
  @override
  String get actionUndo => 'Visszavonás';
  @override
  String diffLineRange(int start, int end) => '$start–$end. sor';
  @override
  String diffLineSingle(int line) => '$line. sor';
  @override
  String diffUnchanged(int count) => '$count változatlan sor';
  @override
  String get historyTakeHunk => 'Visszaállítás itt';
  @override
  String historyRestoreSelectedAction(int count) => count == 1
      ? '1 változás visszaállítása'
      : '$count változás visszaállítása';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'A kiválasztott változások visszatérnek ennek a verziónak a szövegéhez. '
      'A jegyzet mostani állapota előbb verzióként megmarad, így vissza tudod '
      'vonni.';
  @override
  String get historyNoteChangedReloaded =>
      'A jegyzet megváltozott, amíg itt voltál — az összehasonlítás frissült.';
  @override
  String get historyVersionsTitle => 'Megőrzendő verziók';
  @override
  String get historyVersionsSubtitle => 'Jegyzetenként';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Nincs' : '$count';
  @override
  String get historyIntervalTitle => 'Új verzió legfeljebb';
  @override
  String get historyIntervalSubtitle =>
      'Írás közben; a szerkesztés megkezdésekor mindig készül egy';
  @override
  String get historyIntervalOff => 'Egyetlen verzió sincs megőrizve';
  @override
  String historyIntervalValue(int minutes) => '$minutes percenként';
  @override
  String get settingsSectionTranscription => 'Átirat';
  @override
  String get transcriptionModelTitle => 'Modell';
  @override
  String get transcriptionModelNone => 'Nincs';
  @override
  String get transcriptionLanguageTitle => 'Nyelv';
  @override
  String get transcriptionLanguageSubtitle =>
      'A felvételeiden beszélt nyelv. Megadni pontosabb, mint felismertetni.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Mint az alkalmazás ($language)';
  @override
  String get transcriptionLanguageDetect => 'Automatikus felismerés';
  @override
  String get transcriptionModelsTitle => 'Átiratmodellek';
  @override
  String transcriptionModelsUsed(String size) => '$size foglalt';
  @override
  String get transcriptionModelsInstalled => 'Letöltve';
  @override
  String get transcriptionModelsDownloading => 'Letöltés folyamatban';
  @override
  String get transcriptionModelsAvailable => 'Elérhető';
  @override
  String get transcriptionModelsFooter =>
      'A modellek az alkalmazás tárhelyén maradnak ezen az eszközön. Nem '
      'kerülnek a könyvtárba, és nem szinkronizálódnak.';
  @override
  String get transcriptionModelDefault => 'Alapértelmezett';
  @override
  String get transcriptionModelSlow => 'Lassú';
  @override
  String get transcriptionModelHintTiny => 'A leggyorsabb, a legkevésbé pontos';
  @override
  String get transcriptionModelHintBase =>
      'Jó egyensúly a sebesség és a pontosság között';
  @override
  String get transcriptionModelHintSmall => 'Pontosabb, nagyjából 3× lassabb';
  @override
  String get transcriptionModelHintMedium => 'Nagyon pontos, telefonon lassú';
  @override
  String get transcriptionModelHintLarge =>
      'A legpontosabb, sok memóriát igényel';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Törlöd a(z) $model modellt?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Ezzel $size szabadul fel. A modellt később újra letöltheted.';
  @override
  String get downloadFailed =>
      'A letöltés sikertelen. Ellenőrizd a kapcsolatot, és próbáld újra.';
  @override
  String get actionRetry => 'Újra';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Megszakadt a kapcsolat, újrapróbálkozás…';
  @override
  String downloadPaused(String progress) => 'Szüneteltetve: $progress';
  @override
  String get actionResume => 'Folytatás';
  @override
  String get audioTranscribe => 'Átírás';
  @override
  String get audioTrim => 'Vágás';
  @override
  String get audioTrimWavOnly => 'Csak a WAV klipek vághatók';
  @override
  String get audioTrimFailed => 'A klipet nem sikerült megvágni.';
  @override
  String get audioTrimReplaced => 'Lecserélve. A régi klip a kukában van.';
  @override
  String get audioTranscriptNote => 'A leirat mentése jegyzetként';
  @override
  String audioTranscriptNoteExists(String name) =>
      'A(z) $name már létezik. Lecseréled?';
  @override
  String get audioTranscriptNoteFailed => 'A jegyzetet nem sikerült elmenteni.';
  @override
  String get audioTranscribeUnsupported =>
      'Ezen az eszközön csak WAV-felvételek';
  @override
  String get transcriptionQueued => 'Sorban áll';
  @override
  String get transcriptionPreparing => 'Hang előkészítése…';
  @override
  String transcriptionRunning(int percent) => 'Átírás… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '$model letöltése · $percent%';
  @override
  String get transcriptionSaved => 'Az átirat bekerült a leírásba';
  @override
  String get transcriptionNoSpeech =>
      'Ebben a felvételben nem sikerült beszédet felismerni';
  @override
  String get transcriptionFailed => 'Az átírás sikertelen';
  @override
  String get transcriptionPickModelTitle => 'Válassz modellt';
  @override
  String get transcriptionPickModelBody =>
      'Az átírás ezen az eszközön történik, a felvétel sosem kerül '
      'feltöltésre. A modellt csak egyszer kell letölteni.';
  @override
  String get transcriptionPickModelAction => 'Letöltés és átírás';
  @override
  String get transcriptionModelRecommended => 'Ajánlott';
  @override
  String get transcriptionExistingTitle =>
      'Ennek a felvételnek már van leírása';
  @override
  String get transcriptionExistingBody =>
      'Lecseréled az átiratra, vagy alá írod az átiratot?';
  @override
  String get transcriptionAppend => 'Hozzáadás alá';
  @override
  String get transcriptionReplace => 'Csere';
  @override
  String get settingsSectionSync => 'Szinkronizálás';
  @override
  String get syncNotConfigured => 'Ehhez a könyvtárhoz nincs beállítva';
  @override
  String get syncNeverSynced => 'Még sosem szinkronizált';
  @override
  String syncLastSynced(String when) => 'Szinkronizálva: $when';
  @override
  String get syncRunning => 'Szinkronizálás…';
  @override
  String syncScreenSubtitle(String library) => 'Könyvtár: $library';
  @override
  String get syncUrlLabel => 'Mappa címe';
  @override
  String get syncUrlRequired => 'Adja meg a kiszolgáló címét';
  @override
  String get syncUrlHint =>
      'A mappának léteznie kell. Másold ki a címet úgy, ahogy a '
      'szerver mutatja.';
  @override
  String get syncBackendWebdav => 'WebDAV-kiszolgáló';
  @override
  String get syncBackendFolder => 'Helyi mappa';
  @override
  String get syncFolderLabel => 'Mappa';
  @override
  String get syncFolderChoose => 'Mappa kiválasztása…';
  @override
  String get syncFolderHint =>
      'Ezen az eszközön lévő mappa, amelyet egy másik eszköz szinkronban tart '
      '— Syncthing, Dropbox, OneDrive, Google Drive. A könyvtár ezzel úgy '
      'szinkronizál, mint egy kiszolgálóval.';
  @override
  String get syncFolderRequired => 'Először válasszon mappát';
  @override
  String get syncHttpWarning =>
      'Titkosítatlan kapcsolat: VPN-en vagy helyi hálózaton '
      'rendben van.';
  @override
  String get syncUserLabel => 'Felhasználó';
  @override
  String get syncUserHint =>
      'Hagyd üresen, ha a szerver nem kér hitelesítő adatokat.';
  @override
  String get syncPasswordLabel => 'Jelszó';
  @override
  String get syncPasswordHint =>
      'A készülék kulcstartójában tárolódik, sosem a könyvtár '
      'fájljaiban.';
  @override
  String get syncPasswordKeepHint =>
      'Hagyd üresen a mentett jelszó megtartásához.';
  @override
  String get syncShowPassword => 'Jelszó megjelenítése';
  @override
  String get syncHidePassword => 'Jelszó elrejtése';
  @override
  String get syncTestAction => 'Kapcsolat tesztelése';
  @override
  String get syncTesting => 'Tesztelés…';
  @override
  String get syncRetargetWarning =>
      'Új címmel vagy felhasználóval a következő szinkronizálás '
      'elölről indul, első szinkronizálásként.';
  @override
  String get syncTestOk => 'A kapcsolat működik';
  @override
  String get syncModeFull => 'Teljes mód';
  @override
  String get syncModeCompatible => 'Kompatibilis mód';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Olvasás, írás és törlés';
  @override
  String get syncCapEtags => 'Fájlujjlenyomatok (ETag)';
  @override
  String get syncCapNoEtags => 'Nincsenek fájlujjlenyomatok (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Méretet és dátumot hasonlítok össze; kétség esetén újra '
      'letöltöm';
  @override
  String get syncCapGuarded => 'Védett írás';
  @override
  String get syncCapUnguarded => 'Védtelen írás';
  @override
  String get syncCapUnguardedDetail =>
      'Közvetlenül írás előtt ellenőrzöm a fájlt a szerveren';
  @override
  String get syncCapMove => 'Átnevezés újrafeltöltés nélkül';
  @override
  String get syncCapNoMove => 'Nincs átnevezés a szerveren';
  @override
  String get syncCapNoMoveDetail =>
      'Az átnevezésből törlés és új feltöltés lesz';
  @override
  String get syncCompatibleNote =>
      'Kompatibilis módban a szinkronizálás ugyanúgy működik, '
      'csak néhány kéréssel többel.';
  @override
  String get syncTestInvalidUrl => 'Érvénytelen cím';
  @override
  String get syncTestInvalidUrlHint =>
      'Adj meg egy http:// vagy https:// címet, felhasználó és '
      'jelszó nélkül.';
  @override
  String get syncTestOffline => 'A szerver nem érhető el';
  @override
  String get syncTestOfflineHint =>
      'Be van kapcsolva a VPN? Egy 10.x vagy 192.168.x cím csak '
      'ugyanarról a hálózatról működik.';
  @override
  String get syncTestAuth => 'Elutasított felhasználó vagy jelszó';
  @override
  String get syncTestAuthHint => 'Ellenőrizd őket, majd teszteld újra.';
  @override
  String get syncTestNotFound => 'A mappa nem létezik';
  @override
  String get syncTestNotFoundHint =>
      'Hozd létre a szerveren, vagy javítsd a címet.';
  @override
  String get syncTestUnsupported => 'Nem WebDAV-mappa';
  @override
  String get syncTestUnsupportedHint =>
      'A szerver válaszol, de nem WebDAV-ként.';
  @override
  String get syncTestFailed => 'A teszt nem sikerült';
  @override
  String get syncSaveFailed =>
      'A beállítások nem mentődtek el: a jelszót nem sikerült itt tárolni.';
  @override
  String get syncTestCertificate => 'A tanúsítvány nem megbízható';
  @override
  String get syncTestCertificateHint =>
      'A tanúsítvány nem ellenőrizhető. Csak akkor bízz benne, ha az '
      'ujjlenyomata megegyezik a szerver által mutatottal.';
  @override
  String get syncCertTrustTitle => 'Megbízni ebben a tanúsítványban?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'A(z) $host tanúsítványa nem ellenőrizhető.\n\nSHA-256 '
      'ujjlenyomat:\n$fingerprint\n\nCsak akkor bízz benne, ha ez a várt '
      'tanúsítvány. A Niman ehhez a célhoz csak ezt az egy tanúsítványt '
      'fogadja el, másikat nem.';
  @override
  String get syncCertTrustAction => 'Megbízom ebben a tanúsítványban';
  @override
  String get syncCertTrustedTitle => 'Tanúsítvány megbízható';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Elfelejteni ezt a tanúsítványt?';
  @override
  String get syncCertForgetBody =>
      'Ez a cél újra az eszköz tanúsítványtárával szemben ellenőrződik, és az '
      'önaláírt tanúsítványt még egyszer meg kell erősíteni. Más nem változik.';
  @override
  String get syncCertForgetAction => 'Elfelejtés';
  @override
  String get syncNowAction => 'Szinkronizálás most';
  @override
  String get syncSectionServer => 'Szerver';
  @override
  String get syncServerRow => 'Cím, felhasználó és jelszó';
  @override
  String get syncRetestTitle => 'Szerver újratesztelése';
  @override
  String syncProbedAgo(String when) => 'Utolsó teszt: $when';
  @override
  String get syncDisconnectTitle => 'Könyvtár leválasztása';
  @override
  String get syncDisconnectSubtitle =>
      'A fájlok itt és a szerveren is megmaradnak';
  @override
  String get syncDisconnectConfirmTitle => 'Leválasztod a szinkronizálást?';
  @override
  String get syncDisconnectConfirmBody =>
      'Ez a könyvtár nem szinkronizál többé ezen a készüléken. '
      'Egyetlen fájl sem törlődik, sem itt, sem a szerveren. Ha '
      'újra összekapcsolod, az első szinkronizálás elölről '
      'kezdődik.';
  @override
  String get syncDisconnectConfirm => 'Leválasztás';
  @override
  String get syncFirstTitle => 'Első szinkronizálás';
  @override
  String get syncFirstIntro =>
      'Összehasonlítottam a könyvtárat a szerveren lévő mappával:';
  @override
  String get syncFirstUpload => 'Feltöltendő';
  @override
  String get syncFirstDownload => 'Letöltendő';
  @override
  String get syncFirstBoth => 'Mindkét oldalon';
  @override
  String get syncFirstBothHint =>
      'Azonosak: nincs átvitel. Eltérők: feloldandó';
  @override
  String get syncFirstNoDelete =>
      'Az első szinkronizálás semmit sem töröl, sem itt, sem a '
      'szerveren.';
  @override
  String get syncStartAction => 'Indítás';
  @override
  String syncMassTrashTitle(int count) => 'Áthelyezel $count fájlt a kukába?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$total szinkronizált fájlból $count hiányzik a '
      'szerverről. Ez általában hibás címet, csatolatlan '
      'NAS-lemezt vagy véletlenül kiürített mappát jelent.';
  @override
  String get syncMassTrashHint =>
      'Ha tényleg törölted őket egy másik készüléken, erősítsd '
      'meg: itt a kukába kerülnek.';
  @override
  String get syncMassTrashConfirm => 'Áthelyezés a kukába';
  @override
  String syncMassDeleteTitle(int count) => 'Törölsz $count fájlt a szerverről?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$total szinkronizált fájlból $count itt hiányzik. Ha nem '
      'te törölted őket, válaszd a Mégse gombot, és ellenőrizd a '
      'könyvtár mappáját.';
  @override
  String get syncMassDeleteConfirm => 'Törlés a szerverről';
  @override
  String get syncStageConnecting => 'Csatlakozás a szerverhez…';
  @override
  String get syncStageComparing => 'Összehasonlítás a szerverrel…';
  @override
  String syncStageApplying(int done, int total) =>
      'Szinkronizálás · $done/$total';
  @override
  String get syncStatusWarnings => 'Szinkronizálva, figyelmeztetésekkel';
  @override
  String syncConflictsHeader(int count) =>
      'Itt és a szerveren is módosult · $count';
  @override
  String get syncConflictHint => 'Egyik verzió sem változott';
  @override
  String get syncResolveAction => 'Feloldás';
  @override
  String syncFailuresHeader(int count) => 'Nem szinkronizált · $count';
  @override
  String get syncFailuresHint => 'Újrapróbálás a következő szinkronizáláskor';
  @override
  String get syncAbortAuth => 'A szerver elutasította a jelszót';
  @override
  String get syncAbortMissingPassword => 'Nincs mentett jelszó';
  @override
  String get syncAbortOffline => 'A szerver nem érhető el';
  @override
  String get syncAbortRemoteMissing => 'A mappa már nincs meg a szerveren';
  @override
  String get syncAbortUnsupported => 'A szerver már nem működik WebDAV-ként';
  @override
  String get syncAbortFailed => 'A szinkronizálás nem sikerült';
  @override
  String get syncAbortNotConfirmed => 'Szinkronizálás megszakítva';
  @override
  String get syncAbortNothingTouched =>
      'Egyetlen fájl sem változott. A módosításaid itt maradnak '
      'a következő sikeres szinkronizálásig.';
  @override
  String syncLastSuccess(String when) => 'Utolsó sikeres szinkronizálás: $when';
  @override
  String get syncNoSuccessYet => 'Még nem volt sikeres szinkronizálás';
  @override
  String get syncUpdatePasswordAction => 'Jelszó frissítése';
  @override
  String get syncRetryAction => 'Próbáld újra';
  @override
  String get syncOpenSettingsAction => 'Beállítások';
  @override
  String syncTrashedSnack(int count) =>
      'Szinkronizálva · $count máshol törölt fájl a kukába került';
  @override
  String syncConflictsSnack(int count) =>
      'Szinkronizálva · $count feloldandó ütközés';
  @override
  String get syncShowAction => 'Megjelenítés';
  @override
  String get syncConflictTitle => 'Ütközés feloldása';
  @override
  String get syncConflictBinary =>
      'Nem szövegfájl: válaszd ki, melyik példányt tartod meg.';
  @override
  String get syncConflictKeepNote =>
      'A meg nem tartott példány a jegyzet előzményeiben marad.';
  @override
  String get syncKeepLocal => 'A készülék változatának megtartása';
  @override
  String get syncKeepRemote => 'A szerver változatának megtartása';
  @override
  String get syncConflictLoadFailed => 'Nem sikerült mindkét verziót beolvasni';
  @override
  String get syncResolveFailed => 'Nem sikerült feloldani az ütközést';
  @override
  String get syncResolved => 'Ütközés feloldva';
  @override
  String get syncConflictMoved =>
      'Az egyik változat közben módosult: az ütközést újra beolvastuk, '
      'válasszon újra.';
  @override
  String get syncSectionWhen => 'Mikor szinkronizáljon';
  @override
  String get syncAutoTitle => 'Automatikusan';
  @override
  String get syncAutoSubtitle =>
      'Módosítások után, megnyitáskor és időközönként';
  @override
  String get syncIntervalTitle => 'A szerver ellenőrzése';
  @override
  String get syncIntervalSubtitle => 'Csak amíg az alkalmazás nyitva van';
  @override
  String get syncIntervalDialogBody =>
      'Hogy lásd a más készülékeken végzett módosításokat, amíg az '
      'alkalmazás nyitva van. „Soha” esetén csak módosítások után és '
      'megnyitáskor.';
  @override
  String syncIntervalMinutes(int count) => '$count percenként';
  @override
  String get syncIntervalNever => 'Soha';
  @override
  String get syncWifiOnlyTitle => 'Csak Wi-Fi-n';
  @override
  String get syncWifiOnlySubtitle => 'Mobiladaton csak kézi szinkronizálás';
  @override
  String syncPendingChanges(int count) => '$count módosítás várakozik';
  @override
  String syncRetryIn(String wait) => 'újrapróbálás $wait múlva';
  @override
  String syncWaitSeconds(int seconds) => '$seconds mp';
  @override
  String syncWaitMinutes(int minutes) => '$minutes perc';
  @override
  String get syncWaitingForWifi => 'Várakozás Wi-Fi-re';
  @override
  String get syncWaitingForNetwork => 'Várakozás kapcsolatra';
  @override
  String get syncMobileDataHint =>
      'A „Szinkronizálás most” mobiladaton is működik.';
  @override
  String get syncQueueKeptHint =>
      'A módosítások itt maradnak akkor is, ha bezárod az alkalmazást, és '
      'maguktól elmennek, amikor a szerver válaszol.';
  @override
  String get syncAutoPaused => 'Az automatikus szinkronizálás szünetel';
  @override
  String get syncPausedAuthHint =>
      'Folytatódik, ha frissíted a jelszót, vagy kézzel szinkronizálsz.';
  @override
  String get syncPausedServerHint =>
      'Folytatódik, ha kijavítod a címet, vagy kézzel szinkronizálsz.';
  @override
  String get syncPausedConfirmHint =>
      'A „Szinkronizálás most” megmutatja, mi törlődne, és előbb '
      'rákérdez.';
  @override
  String get syncNeedsConfirmation => 'A megerősítésedre vár';
  @override
  String get syncMergeIntro =>
      'Az egymást nem átfedő módosítások már össze vannak fésülve; '
      'ahol átfedik egymást, válaszd ki, mi maradjon.';
  @override
  String get syncMergeClean =>
      'A két verzió magától összeáll: semmi sem fedi egymást.';
  @override
  String get syncMergeNoBase =>
      'Nincs közös változat az egyesítéshez: ahol a két példány eltér, ott Ön '
      'választ.';
  @override
  String syncMergeOverlap(int index, int total) => 'Átfedés $index / $total';
  @override
  String get syncMergeFromLocal => 'Erről a készülékről';
  @override
  String get syncMergeFromRemote => 'A szerverről';
  @override
  String get syncMergeRemovedLines => 'Törölt sorok';
  @override
  String get syncMergeAbsentLines => 'Nincs ebben a példányban';
  @override
  String get syncMergeKeepLocal => 'Enyém';
  @override
  String get syncMergeKeepRemote => 'Szerveré';
  @override
  String get syncMergeKeepBoth => 'Mindkettő';
  @override
  String get syncMergeSave => 'Összefésülés mentése';
  @override
  String get syncMergeKeepWhole => 'Vagy tarts meg egy teljes példányt';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Kihagyás';
  @override
  String get welcomeNext => 'Tovább';
  @override
  String get welcomeBack => 'Vissza';
  @override
  String get welcomeStart => 'Kezdj el írni';
  @override
  String get welcomeClose => 'Bezárás';
  @override
  String get welcomeNotesTitle => 'A jegyzeteid fájlok';
  @override
  String get welcomeNotesBody =>
      'Egy jegyzet egy .md-fájl, általad választott mappákban. Nincs '
      'fiók, és nincs saját formátumunk: Niman nélkül is a tieid, és a '
      'saját szervereddel szinkronizálódnak.';
  @override
  String get welcomeModesTitle => 'Írj úgy, ahogy szeretsz';
  @override
  String get welcomeModesBody =>
      'Lásd a jegyzetet írás közben már megformázva, vagy írd a '
      'Markdownját. A [[ jellel másik jegyzetre hivatkozol; a képletek '
      'és a diagramok maguktól rajzolódnak ki.';
  @override
  String get welcomeKindsTitle => 'Egy jegyzet több is lehet';
  @override
  String get welcomeKindsBody =>
      'Bevásárlólista, tábla, egy pakli kártya, bemutató. Csak az '
      'változik, ahogyan látod: a fájl jegyzet marad.';
  @override
  String get welcomeWorkTitle => 'Vágj bele valami nagyba';
  @override
  String get welcomeWorkBody =>
      'Egy projekt összefog egy regényt, egy tanfolyamot, egy '
      'szakdolgozatot vagy egy szoftvert. Egy táblán jegyzeteket és '
      'képeket rendezel el, és nyilakkal kötöd össze őket.';
  @override
  String get welcomeReadTitle => 'Olvass és tanulj';
  @override
  String get welcomeReadBody =>
      'A PDF-ek, a könyvek és a képregények ott nyílnak meg, ahol '
      'abbahagytad. Amit kiemelsz, jegyzetbe kerül, és ismételhető '
      'kártyává válhat.';
  @override
  String get welcomeDaysTitle => 'Kövesd a napjaidat';
  @override
  String get welcomeDaysBody =>
      'Teendők határidővel és emlékeztetővel, napi egy jegyzet a '
      'naplóban, események a naptárban. A Kezdőlap összegyűjti, ami ma '
      'kell.';
  @override
  String get welcomeQuestionTitle => 'Írtál már Markdownt?';
  @override
  String get welcomeQuestionNote =>
      'Ez csak azt dönti el, hogyan indul az alkalmazás. Bármelyik '
      'szerkesztőt bármikor be- vagy kikapcsolhatod a Beállítások → '
      'Szerkesztő alatt.';
  @override
  String get welcomeAnswerNone => 'Soha';
  @override
  String get welcomeAnswerNoneHint =>
      'Az élő szerkesztő, és a Markdown-forrás nem jelenik meg, '
      'amíg be nem kapcsolod.';
  @override
  String get welcomeAnswerSome => 'Egy kicsit';
  @override
  String get welcomeAnswerSomeHint =>
      'Az élő szerkesztő nyitja a jegyzeteket; a Markdown-forrás '
      'egy kapcsolóra van.';
  @override
  String get welcomeAnswerFluent => 'Folyamatosan';
  @override
  String get welcomeAnswerFluentHint =>
      'A Markdown-forrás, ahogy az alkalmazás jön.';
  @override
  String get welcomeTourOffer => 'Mutasd meg az alkalmazást';
  @override
  String get welcomeTourOfferNote =>
      'A körút akkor indul, ha az első könyvtárad nyitva van, és a '
      'valódi vezérlőkre mutat.';
  @override
  String get welcomeDeckCommand => 'Mit tud a Niman';
  @override
  String get welcomeTourCommand => 'Körút indítása';
  @override
  String get tourDone => 'Kész';
  @override
  String get tourOfferTitle => 'Megmutassam?';
  @override
  String get tourOfferBody =>
      'Néhány lépés az alkalmazáson át, a valódi vezérlőkre '
      'mutatva. Bármelyik lépésnél megállhatsz, és később '
      'folytathatod a parancspalettáról.';
  @override
  String get tourOfferYes => 'Mutasd';
  @override
  String get tourOfferNo => 'Most nem';
  @override
  String get tourTreeTitle => 'A könyvtárad';
  @override
  String get tourTreeBody =>
      'Ez az a mappa, amit választottál, mappa mappára. Minden, '
      'amit egy fájllal a Nimanon kívül teszel, itt jelenik meg, '
      'amint megérkezik.';
  @override
  String get tourCreateTitle => 'Készíts jegyzetet';
  @override
  String get tourCreateBody =>
      'Jegyzetek, listák, hangjegyzetek, sablonok, mappák és a '
      'gyorsjegyzet mind innen indulnak.';
  @override
  String get tourNoteTitle => 'Egyszerre egy jegyzet';
  @override
  String get tourNoteBody =>
      'A jegyzet a képernyőn; a megnyitottak lapokban maradnak '
      'felette, és egy széles ablakban egy második panel nyílhat '
      'mellé.';
  @override
  String get tourModesTitle => 'Három mód az írásra';
  @override
  String get tourModesBody =>
      'Írd a Markdown-forrást, írd úgy, ahogy olvasódik, vagy '
      'olvasd — ez a kapcsoló jegyzetenként szól, és a könyvtár '
      'beállítása dönti el, mi nyílik meg.';
  @override
  String get tourToolbarTitle => 'Az eszköztár';
  @override
  String get tourToolbarBody =>
      'Formázás abban a sorban, ahol vagy, és ugyanazok a műveletek '
      'jobb kattintásra. Minden szerkezet, amit a Niman olvas, a '
      'csalólapon van.';
  @override
  String get tourCheatsheetTitle => 'Minden szerkezet, mellé írva';
  @override
  String get tourCheatsheetBody =>
      'Ez a csalólap. Minden példa másolható, a Beszúrás pedig '
      'beilleszti a nyitott jegyzetbe.';
  @override
  String get tourCheatsheetOpen => 'Nyisd meg';
  @override
  String get tourDockTitle => 'Vázlat, címkék, előzmények';
  @override
  String get tourDockBody =>
      'A jegyzet vázlata, címkéi és korábbi verziói, mellette. '
      'Telefonon a jegyzet menüje nyitja ugyanezt a hármat.';
  @override
  String get tourLibraryTitle => 'A könyvtár menüje';
  @override
  String get tourLibraryBody =>
      'A könyvtárad neve a sáv elején áll. A menüje megnyit egy másik '
      'könyvtárat, megmutatja a szinkronizálást, importál egy mappát, és '
      'bezárja ezt.';
  @override
  String get tourPlacesBody =>
      'Kezdőlap, Jegyzetek, Teendők, Napló, Könyvek, Tanulás, Projektek '
      'és Statisztika, mind a saját nevével. Jobb kattintás az egyiken '
      'megnyitja a menüjét: nyisd meg a jegyzeteid mellett, vagy rejtsd '
      'el a sávból.';
  @override
  String get tourBarBody =>
      'A négy hely, amelyet a leggyakrabban használsz; a Beállítások → '
      'Navigáció választja ki őket. A többi a Továbbiak alatt van.';
  @override
  String get tourColumnTitle => 'Minden helynek saját oszlop';
  @override
  String get tourColumnBody =>
      'A jegyzetek mellett minden helynek saját oszlopa van: a Jegyzetek '
      'fája, a Teendők nézetei, a Napló hónapja, a Könyvek polcai, a '
      'Tanulás paklijai. Az aktuális hely megnyomása megmutatja vagy '
      'elrejti.';
  @override
  String get tourSearchBody =>
      'Jegyzetek, feladatok, parancsok és beállítások egyetlen '
      'keresésben: gépelj, hogy odaugorj valamelyikhez, vagy lefuttasd.';
  @override
  String get tourCreatePhoneBody =>
      'A plusz megnyitja az Új lapot: jegyzetet, feladatot, eseményt, a '
      'mai naplóbejegyzést és a többit. Nyomva tartva azt hozza létre, '
      'amire a hely való.';
  @override
  String get tourMoreBody =>
      'A helyek, amelyeket a sáv kihagy, aztán a könyvtár — váltás, '
      'szinkronizálás, import, kuka — és a Beállítások.';
  @override
  String get tourNotePhoneBody =>
      'A jegyzet a képernyőn. A megnyitott jegyzetek nyitva maradnak: a '
      'sávjában lévő szám megnyitja a listájukat.';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'A beágyazott négyzetek bejelölése';
  @override
  String get cascadeChecklistSubtitle =>
      'Egy négyzet bejelölése az alatta beágyazottakat is bejelöli. '
      'A jelölés levétele úgy hagyja őket.';
  @override
  String get linkPreviewTitle => 'Hivatkozások előnézete';
  @override
  String get linkPreviewSubtitle =>
      'Vidd az egeret egy hivatkozás fölé az olvasónézetben, vagy tartsd '
      'lenyomva a Ctrl-t (Macen ⌘) egy fölött a szerkesztőben, hogy egy kis '
      'kártyán lásd a jegyzetet, amelyre mutat. Érintőképernyőn nyomd '
      'hosszan a hivatkozást az olvasónézetben.';
  @override
  String get linkPreviewOpen => 'Megnyitás';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Index újraépítése';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Erre gondoltál: $fix?';
  @override
  String get templateHintNoFix =>
      'Nincs javasolt javítás — a szöveg úgy marad, ahogy írtad.';
  @override
  String get templateHintFixAction => 'Javítás';
  @override
  String get templateHintDismissAction => 'Elvetés';
  @override
  String templateProblems(int count) => count == 1
      ? '1 probléma ebben a sablonban'
      : '$count probléma ebben a sablonban';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Címsorok: $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokkok: $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Címsorok az egész könyvtárban';
  @override
  String get wikilinkBlocksEverywhere => 'Blokkok az egész könyvtárban';
  @override
  String wikilinkPlacesIn(String named) => 'Helyek: $named';
  @override
  String get wikilinkThisNote => 'ez a jegyzet';
  @override
  String wikilinkNoMatchHeading(String query) => 'Nincs „$query” címsor.';
  @override
  String wikilinkNoMatchBlock(String query) => 'Nincs „$query” blokk.';
  @override
  String wikilinkNoMatchNote(String query) => 'Nincs „$query” jegyzet.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Egy fájl sem egyezik ezzel: „$query”.';
  @override
  String get wikilinkNoHeading => 'ennek a jegyzetnek nincs ilyen nevű címsora';
  @override
  String get wikilinkNoBlock =>
      'ennek a jegyzetnek nincs ilyen azonosítójú blokkja';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'a könyvtár egyetlen jegyzetének sincs ilyen címsora';
  @override
  String get wikilinkNoBlockAnywhere =>
      'a könyvtár egyetlen jegyzetének sincs ilyen azonosítójú blokkja';
  @override
  String get wikilinkNoNote =>
      'a könyvtárban semminek nincs ilyen neve vagy álneve';
  @override
  String wikilinkAlias(String alias) => 'álnév: $alias';
  @override
  String get wikilinkBookNote =>
      'Az oldalt kiválasztják, nem listából nevezik meg: írd be a számát.';
  @override
  String get wikilinkFooterMove => 'mozgatás';
  @override
  String get wikilinkFooterOr => 'vagy';
  @override
  String get wikilinkFooterInsert => 'beszúrás';
  @override
  String get wikilinkFooterClose => 'bezárás';
  @override
  String get suggesterPageHint => 'írj be egy számot';
  @override
  String get suggesterChapterHint => 'nevezd meg a könyv egy fájlját';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'nyitó kapcsos zárójel zárás nélkül: semmi nem zárja be ezt a helyőrzőt';
  @override
  String get templateProblemEmptyPlaceholder =>
      'üres helyőrző: nincs név a kapcsos zárójelek között';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'ismeretlen helyőrző „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” címke nélkül: nem kérdez semmit, és a helyőrző a helyén marad';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” név nélkül: nem számol semmit, és a helyőrző a helyén marad';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” nem fogad szűrőket: a kurzor nem kerül a helyére, és a helyőrző '
      'a helyén marad';
  @override
  String get templateProblemUnclosedQuote =>
      'zárás nélküli idézőjel a dátumformátumban: minden utána közönséges '
      'szövegként olvasódik';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'ismeretlen dátumjelölő „$token”';
  @override
  String get templateProblemEmptyFilter => 'üres szűrő: nincs név a „|” után';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” dátumot mozgat: mozgatást csak a $formats fogad, és csak '
      'minden más szűrő előtt';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” nem dátummozgatás: a mozgatás egy szám és egy egység, mint a '
      '„+7d” vagy a „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” a $units egységhez igazít, nem a „$unit” egységhez';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” számot kér a szélességéhez, a „$argument” pedig nem az';
  @override
  String templateProblemUnknownFilter(String name) =>
      'ismeretlen szűrő „$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Teljes képernyő';
  @override
  String get commandInsertDiagram => 'Diagram beszúrása…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Összes típus ($count)';

  @override
  String get diagramCommonKinds => 'Gyakori típusok';

  @override
  String diagramOpensBuilder(String kind) => '$kind, megnyitja a szerkesztőt';

  @override
  String diagramInsertsStarter(String kind) => '$kind, kezdősablont szúr be';

  @override
  String get diagramKindFlowchart => 'Folyamatábra';

  @override
  String get diagramHintFlowchart => 'Lépések és döntések';

  @override
  String get diagramKindSequence => 'Szekvencia';

  @override
  String get diagramHintSequence => 'Üzenetek sorban';

  @override
  String get diagramKindPie => 'Kördiagram';

  @override
  String get diagramHintPie => 'Az egész részei';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Feladatok dátumokon';

  @override
  String get diagramKindMindMap => 'Elmetérkép';

  @override
  String get diagramHintMindMap => 'Ötletek a gyökér körül';

  @override
  String get diagramKindTimeline => 'Idővonal';

  @override
  String get diagramHintTimeline => 'Események sorrendben';

  @override
  String get diagramKindClass => 'Osztály';

  @override
  String get diagramHintClass => 'Típusok és kapcsolatok';

  @override
  String get diagramKindState => 'Állapot';

  @override
  String get diagramHintState => 'Állapotok és átmenetek';

  @override
  String get diagramKindEr => 'Egyed-kapcsolat';

  @override
  String get diagramHintEr => 'Egyedek és kapcsolatok';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Emberek és rendszerek';

  @override
  String get diagramKindRequirement => 'Követelmények';

  @override
  String get diagramHintRequirement => 'Igények és teljesítésük';

  @override
  String get diagramKindJourney => 'Felhasználói út';

  @override
  String get diagramHintJourney => 'Egy feladat menete';

  @override
  String get diagramKindGitGraph => 'Git-gráf';

  @override
  String get diagramHintGitGraph => 'Ágak és commitok';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kártyák oszlopokban';

  @override
  String get diagramKindQuadrant => 'Kvadráns';

  @override
  String get diagramHintQuadrant => 'Pontok két tengelyen';

  @override
  String get diagramKindXyChart => 'XY-diagram';

  @override
  String get diagramHintXyChart => 'Oszlopok és vonalak';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Folyamok csomópontok közt';

  @override
  String get diagramKindBlock => 'Blokk';

  @override
  String get diagramHintBlock => 'Blokkok rácson';

  @override
  String get diagramKindPacket => 'Csomag';

  @override
  String get diagramHintPacket => 'Mezők bitek szerint';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Görbék a tengelyeken';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Fa területekként';

  @override
  String get diagramKindArchitecture => 'Architektúra';

  @override
  String get diagramHintArchitecture => 'Szolgáltatások, kapcsolatok';

  @override
  String get commandExpandSelection => 'Kijelölés bővítése';

  @override
  String get commandShrinkSelection => 'Kijelölés szűkítése';

  @override
  String get commandGoToHeading => 'Ugrás a címsorra';

  @override
  String get commandGoToLine => 'Ugrás a sorra';

  @override
  String get commandNextHeading => 'Következő címsor';

  @override
  String get commandPreviousHeading => 'Előző címsor';

  @override
  String get commandToggleFold => 'Összecsukás/kibontás';

  @override
  String get commandFoldAll => 'Az összes összecsukása';

  @override
  String get commandUnfoldAll => 'Az összes kibontása';

  @override
  String goToLineHint(int line, int lines) =>
      'Sor: $line / $lines. Írjon be egy sorszámot, vagy sor:oszlop alakot.';

  @override
  String get commandInsertTemplate => 'Sablon beszúrása';
  @override
  String get commandInsertColumns => 'Hasábok beszúrása';

  @override
  String get commandInsertEisenhower => 'Eisenhower-mátrix beszúrása';

  @override
  String get eisenhowerMatrix => 'Eisenhower-mátrix';

  @override
  String get commandInsertMindMap => 'Elmetérkép beszúrása';

  @override
  String get commandConvertListToMindMap => 'Lista átalakítása elmetérképpé';
  @override
  String get commandMoveLineUp => 'Sor mozgatása felfelé';
  @override
  String get commandMoveLineDown => 'Sor mozgatása lefelé';
  @override
  String get commandDuplicateLineUp => 'Sor másolása felfelé';
  @override
  String get commandDuplicateLineDown => 'Sor másolása lefelé';
  @override
  String get commandDeleteLine => 'Sor törlése';
  @override
  String get commandInsertLineBelow => 'Sor beszúrása alá';
  @override
  String get commandInsertLineAbove => 'Sor beszúrása fölé';
  @override
  String get commandSelectLine => 'Sor kijelölése';

  @override
  String get commandFormatTable => 'Táblázat formázása';
  @override
  String get commandGoToMatchingBracket => 'Ugrás a megfelelő zárójelre';
  @override
  String get commandToggleComment => 'Megjegyzés be/ki';
  @override
  String get commandJoinLines => 'Sorok egyesítése';
  @override
  String get commandUpperCase => 'Átalakítás nagybetűssé';
  @override
  String get commandLowerCase => 'Átalakítás kisbetűssé';
  @override
  String get commandTitleCase => 'Átalakítás címszerű írásmóddá';
  @override
  String get commandSortLinesAscending => 'Sorok rendezése növekvő sorrendben';
  @override
  String get commandSortLinesDescending =>
      'Sorok rendezése csökkenő sorrendben';
  @override
  String get toolMindMapSubtitle =>
      'A kurzornál lévő listát elmetérképre cseréli';

  @override
  String get toolMindMapNeedsList => 'A kurzor nincs listában';

  @override
  String get toolEisenhowerSubtitle => 'Rács a sürgős és fontos feladatokhoz';

  @override
  String get eisenhowerUrgent => 'Sürgős';

  @override
  String get eisenhowerNotUrgent => 'Nem sürgős';

  @override
  String get eisenhowerImportant => 'Fontos';

  @override
  String get eisenhowerNotImportant => 'Nem fontos';

  @override
  String get toolNeedsEditor => 'A jegyzet nincs megnyitva a szerkesztőben';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Szövegfelismerés';

  @override
  String get ocrIntro =>
      'Beolvassa a szkennelt PDF-ek és képek szövegét egy mellettük '
      'lévő jegyzetbe. Minden ezen az eszközön fut: a motor és '
      'minden nyelv egyszer töltődik le, amikor először szükség van '
      'rá.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Rendszerkönyvtár';

  @override
  String get ocrEngineBundled => 'Az alkalmazás része';

  @override
  String get ocrEngineUnavailable => 'Ehhez az eszközhöz nincs motor';

  @override
  String get ocrEngineDeleteTitle => 'Törlöd a motort?';

  @override
  String get ocrQualityTitle => 'Minőség';

  @override
  String get ocrQualityFast => 'Gyors';

  @override
  String get ocrQualityBest => 'Legjobb';

  @override
  String get ocrQualityHint =>
      'Gyors: nyelvenként 1–4 MB, bármely eszközön fürge. Legjobb: '
      'nyelvenként 10–15 MB, jobb a nehéz szkenneken, két-háromszor '
      'lassabb. Minden minőségnek saját nyelvei vannak.';

  @override
  String get ocrLanguageTitle => 'Alapértelmezett nyelv';

  @override
  String get ocrAlsoTitle => 'Második nyelv';

  @override
  String get ocrAlsoSubtitle => 'Két nyelvet keverő oldalakhoz';

  @override
  String get ocrAlsoNone => 'Nincs';

  @override
  String ocrOnDevice(String size) => 'Ezen az eszközön · $size';

  @override
  String get ocrOtherLanguages => 'További nyelvek';

  @override
  String ocrSearchLanguages(int count) => 'Keresés $count nyelv között';

  @override
  String get ocrLanguageDefault => 'Alapértelmezett';

  @override
  String ocrLanguageDeleteTitle(String language) =>
      'Törlöd a(z) $language nyelvet?';

  @override
  String ocrDeleteBody(String size) =>
      '$size szabadul fel. A fájl újra letöltődik, amikor a '
      'szövegfelismerésnek szüksége lesz rá.';

  @override
  String get ocrRecognizeAction => 'Szöveg felismerése';

  @override
  String get ocrPagesTitle => 'Oldalak';

  @override
  String ocrPagesAll(int count) => 'Mind a(z) $count';

  @override
  String ocrPagesThis(int page) => 'Ez az oldal ($page)';

  @override
  String get ocrPagesFrom => 'Ettől';

  @override
  String get ocrPagesTo => 'eddig';

  @override
  String get ocrSavedAs => 'Mentés ezen a néven';

  @override
  String get ocrSavedAsHint =>
      'Jegyzet a fájl mellett, oldalanként egy szakasz. A keresés '
      'megtalálja, mint bármely jegyzetet.';

  @override
  String get ocrPdfHasText =>
      'Ez a PDF már tartalmaz szöveget: lehet, hogy nem kell felismerni.';

  @override
  String ocrNeedsDownload(String size) => 'Előbb $size letöltése';

  @override
  String get ocrNeedsDownloadHint => 'Csak egyszer: utána offline is működik.';

  @override
  String get ocrDownloadAndRecognize => 'Letöltés és felismerés';

  @override
  String ocrRecognizing(int page, int total) =>
      'Felismerés: $page. oldal / $total';

  @override
  String get ocrPreparing =>
      'A szövegfelismeréshez szükséges fájlok letöltése…';

  @override
  String ocrRecognized(int words) => 'Szöveg felismerve · $words szó';

  @override
  String get ocrOpenText => 'Szöveg megnyitása';

  @override
  String get ocrFailed => 'A szövegfelismerés nem sikerült';

  @override
  String get commandNeedOcrFile => 'PDF vagy kép kell a képernyőn';

  @override
  String get ocrTextTitle => 'Szöveg';

  @override
  String get ocrScanTitle => 'Szkennelés';

  @override
  String get ocrOpenAsNote => 'Megnyitás jegyzetként';

  @override
  String get ocrShowText => 'Szöveg megjelenítése';

  @override
  String get ocrHideText => 'Szöveg elrejtése';

  @override
  String get ocrCopyText => 'Másolás';
  @override
  String get ocrAreaTitle => 'Felismert szöveg';
  @override
  String get ocrAreaAction => 'Egy terület szövege';
  @override
  String get ocrAreaNothing => 'Nem található szöveg.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      '$page. o.: $lines sor elvesztette a helyét a szkennen. Az '
      'ottani jegyzetek az egész oldalhoz kötődnek.';

  @override
  String ocrRecognizeAgain(int page) => '$page. oldal újbóli felismerése';

  @override
  String get captureWebPage => 'Weboldal mentése';

  @override
  String get capturePageField => 'Oldal';

  @override
  String get captureFromClipboard => 'A vágólapról.';

  @override
  String get captureInvalidUrl =>
      'A webcím http:// vagy https:// előtaggal kezdődik.';

  @override
  String get captureRead => 'Beolvasás';

  @override
  String get captureDownloading => 'Letöltés…';

  @override
  String captureDownloaded(String size) => 'Letöltve · $size';

  @override
  String captureFewWords(int words) => 'Csak $words szó található';

  @override
  String get captureRunningBrowser => 'Az oldal futtatása böngészőben…';

  @override
  String get captureBrowserPrivacy =>
      'A böngésző rejtve fut, saját profillal, amelyet utána törlünk: az Ön '
      'böngészőjéhez és bejelentkezéseihez nem nyúlunk.';

  @override
  String get captureReadInBrowser =>
      'Beolvasva, miután az oldal böngészőben futott';

  @override
  String get captureNoArticle =>
      'Nem található cikk: a jegyzet megőrzi a címet, a leírást és a '
      'hivatkozást.';

  @override
  String get captureTitleField => 'Cím';

  @override
  String get captureFolderField => 'Mappa';

  @override
  String get captureAddTag => 'Címke hozzáadása';

  @override
  String get capturePreview => 'Előnézet';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words szó · $minutes perc';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'A(z) $count kép letöltése ide: $folder/';

  @override
  String get captureRemoved => 'Eltávolítva';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts szkript és $styles stílus';

  @override
  String get captureRemovedMenu => 'A navigációs menü';

  @override
  String get captureRemovedBanner => 'Egy sütiértesítő';

  @override
  String captureRemovedAround(int words) => 'Az oldal többi része · $words szó';

  @override
  String get captureSaveNote => 'Jegyzet mentése';

  @override
  String get captureSaving => 'Mentés…';

  @override
  String captureUnreadableNotice(String url) =>
      'A Niman nem tudta beolvasni ezt az oldalt: a szövegét csak '
      'bejelentkezés után vagy egy olyan szkript futása után mutatja, '
      'amelyet nem sikerült futtatni. [Nyissa meg a hivatkozást](<$url>) az '
      'elolvasásához.';

  @override
  String get captureFailScheme => 'Csak http és https oldalak menthetők.';

  @override
  String get captureFailRedirects => 'Az oldal túl sokszor irányít át.';

  @override
  String get captureFailTimeout => 'Az oldal nem válaszolt időben.';

  @override
  String get captureFailTooLarge => 'Az oldal 10 MB-nál nagyobb.';

  @override
  String get captureFailNotHtml => 'Ez nem weboldal: fájl, PDF vagy kép.';

  @override
  String captureFailStatus(String code) =>
      'A webhely hibával válaszolt ($code).';

  @override
  String get captureFailNetwork =>
      'Az oldal nem érhető el: ellenőrizze a kapcsolatot.';

  @override
  String get captureDropHint => 'Engedje el az oldal mentéséhez';

  @override
  String get captureDropDetail => 'Megnyílik vele a mentés ablak.';

  @override
  String get captureSaveToNiman => 'Mentés a Nimanba';

  @override
  String get captureBackgroundHint =>
      'Visszatér a böngészőbe; egy értesítés jelzi, ha a jegyzet elkészült.';

  @override
  String get captureAppendToNote => 'Hozzáfűzés jegyzethez';

  @override
  String get captureAppend => 'Hozzáfűzés';

  @override
  String captureReadingHost(String host) => '$host beolvasása…';

  @override
  String captureSavedTitle(String title) => 'Mentve: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words szó · $images kép';

  @override
  String get captureSavedUnreadable => 'Mentve a cikk nélkül';

  @override
  String captureUnreadableBody(String host) =>
      'A(z) $host nem olvasható: a cím, a leírás és a hivatkozás megmaradt';

  @override
  String captureQuoteAdded(String note) => 'Idézet hozzáfűzve: $note';

  @override
  String captureQuoteFrom(String title) => 'innen: $title';

  @override
  String captureFailedTitle(String host) => 'A(z) $host nem menthető';

  @override
  String get captureShowFolder => 'Mappa megjelenítése';

  @override
  String get captureOpen => 'Megnyitás';

  @override
  String get captureQuote => 'Idézet';

  @override
  String captureNewNoteIn(String folder) => 'Új jegyzet ide: $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'A képek letöltése ide: $folder/';

  @override
  String get highlightAction => 'Kiemelés';

  @override
  String get highlightMark => 'Kiemelés';
  @override
  String get gatherHighlightsAction => 'Kiemelések összegyűjtése';
  @override
  String get gatherHighlightsEmpty =>
      'Még nincs semmi kiemelve vagy megjegyzéssel ellátva.';
  @override
  String get gatherHighlightsKeep => 'Megtartás a jegyzetek jegyzetében';
  @override
  String get gatherHighlightsKept => 'Megtartva a jegyzetek jegyzetében.';
  @override
  String get gatherHighlightsHeading => 'Kiemelések';

  @override
  String get highlightRemove => 'Kiemelés eltávolítása';

  @override
  String get highlightFailed => 'A kiemelést nem sikerült menteni';

  @override
  String get highlightYellow => 'Sárga';

  @override
  String get highlightGreen => 'Zöld';

  @override
  String get highlightBlue => 'Kék';

  @override
  String get highlightPink => 'Rózsaszín';

  @override
  String get selectionListen => 'Hallgatás';

  @override
  String get highlightInYellow => 'Kiemelés sárgával';

  @override
  String get highlightInGreen => 'Kiemelés zölddel';

  @override
  String get highlightInBlue => 'Kiemelés kékkel';

  @override
  String get highlightInPink => 'Kiemelés rózsaszínnel';

  @override
  String get otherApps => 'Más alkalmazások';

  @override
  String otherAppsCount(int count) =>
      'Fordítók, asszisztensek, keresés: $count alkalmazás';

  @override
  String get otherAppsPinned => 'Kitűzöttek';

  @override
  String get otherAppsAll => 'Összes';

  @override
  String get otherAppsPinHint =>
      'A rajzszög az első lapra, a „Más alkalmazások” fölé teszi az '
      'alkalmazást.';

  @override
  String otherAppsFailed(String app) =>
      'A(z) $app nem tudta átvenni a szöveget';

  @override
  String get otherAppsBack => 'Vissza ide: Továbbiak';

  @override
  String get highlightCopy => 'Másolás';

  @override
  String get pasteAsMarkdown => 'Beillesztés Markdownként';

  @override
  String get pastedAsTable => 'Táblázatként beillesztve';

  @override
  String get pastedAsLink => 'Hivatkozásként beillesztve';

  @override
  String get pasteAsText => 'Beillesztés szövegként';

  @override
  String attachFailed(String name) => 'A(z) $name nem csatolható';

  @override
  String get pastedAsMarkdown => 'Beillesztve Markdownként';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Beillesztve Markdownként · hivatkozással ide: $host';

  @override
  String get settingsAreaNavigation => 'Navigáció';

  @override
  String get navigationIntro =>
      'Húzz egy helyet oda, ahol látni szeretnéd; az elrejtett a '
      'parancspalettán marad. Számítógépen a bal oldali oszlop az elrejtettek '
      'kivételével mindet mutatja, ebben a sorrendben.';

  @override
  String get navigationScopeLibrary => 'Ez a könyvtár';

  @override
  String get navigationScopeDevice => 'Csak ezen az eszközön';

  @override
  String get tabMore => 'Továbbiak';
  @override
  String get navigationPhoneBar => 'Telefon sávja';
  @override
  String get navigationSectionBar => 'A sávban';
  @override
  String get navigationSectionMore => 'A Továbbiak alatt';
  @override
  String get navigationSectionHidden => 'Elrejtett';
  @override
  String get navigationNothingHidden => 'Semmi sincs elrejtve';
  @override
  String get navigationMoveToBar => 'Áthelyezés a sávba';
  @override
  String get navigationMoveUnderMore => 'Áthelyezés a Továbbiak alá';
  @override
  String get navigationBarFull =>
      'A sávban négy hely fér el: előbb vegyél ki egyet';
  @override
  String get navigationLastInBar => 'Egy hely mindig a sávban marad';
  @override
  String navigationNotInBar(String place) => '$place nem lehet a sávban';
  @override
  String backToPlace(String place) => 'vissza: $place';
  @override
  String get morePlaces => 'Helyek';
  @override
  String get moreImportConvert => 'Importálás és átalakítás';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 ütközés' : '$count ütközés';
  @override
  String get navigationAlwaysShown => 'Mindig látható';
  @override
  String get featuresTitle => 'Funkciók';
  @override
  String get featureOffInFeatures => 'Kikapcsolva a Funkciókban';
  @override
  String get featureOffInLibrary => 'Kikapcsolva ebben a könyvtárban';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature ki van kapcsolva ebben a könyvtárban';
  @override
  String get featureNameSearch => 'Keresés';
  @override
  String get featureNameQuickNote => 'Gyorsjegyzet';
  @override
  String get featureNameTemplates => 'Sablonok';
  @override
  String get featureNameCapture => 'Weboldalak mentése';
  @override
  String get featureNameTodo => 'Teendők és emlékeztetők';
  @override
  String get featureNameJournal => 'Napló';
  @override
  String get featureNameCalendar => 'Naptár';
  @override
  String get featureNameLists => 'Listák';
  @override
  String get featureNameShopping => 'Bevásárlólisták';
  @override
  String get featureNameAudio => 'Hangjegyzetek';
  @override
  String get featureNameTranscription => 'Átirat';
  @override
  String get featureNameSlides => 'Bemutatók';
  @override
  String get featureNameFlashcards => 'Kártyák és tanulás';
  @override
  String get featureNameReaders => 'PDF-, EPUB- és képregényolvasók';
  @override
  String get featureNameAnnotations => 'Megjegyzések';
  @override
  String get featureNameOcr => 'Szövegfelismerés';
  @override
  String get featureNameHome => 'Kezdőlap';
  @override
  String get featureNameWidgets => 'Kezdőképernyő-widgetek';
  @override
  String get featuresDescription =>
      'Mit használ ez a könyvtár. A kikapcsolás semmit sem töröl a '
      'fájljaidból.';
  @override
  String get featuresPresetLabel => 'Előbeállítás';
  @override
  String get featurePresetEverything => 'Minden';
  @override
  String get featurePresetWriting => 'Írás';
  @override
  String get featurePresetNotesOnly => 'Csak jegyzetek';
  @override
  String get featurePresetTasks => 'Feladatok és napló';
  @override
  String get featurePresetCustom => 'Egyéni';
  @override
  String get featurePresetEverythingHint => 'az egész alkalmazás';
  @override
  String get featurePresetWritingHint =>
      'jegyzetek, keresés, sablonok, olvasók';
  @override
  String get featurePresetNotesOnlyHint => 'jegyzetek, keresés, hivatkozások';
  @override
  String get featurePresetTasksHint => 'teendők, napló, naptár, Kezdőlap';
  @override
  String get featuresSectionFinding => 'Keresés és írás';
  @override
  String get featuresSectionPlanning => 'Tervezés';
  @override
  String get featuresSectionKinds => 'Jegyzettípusok';
  @override
  String get featuresSectionReading => 'Olvasás';
  @override
  String get featuresSectionAround => 'Az alkalmazás körül';
  @override
  String featureNeeds(String feature) => 'Szükséges hozzá: $feature';
  @override
  String get featureAboutSearch => 'Szavakat keres az összes jegyzetedben';
  @override
  String get featureAboutQuickNote => 'Egy jegyzet, amely mindig kéznél van';
  @override
  String get featureAboutTemplates =>
      'Új jegyzetek, amelyek már kitöltve indulnak';
  @override
  String get featureAboutCapture =>
      'Weboldalakat és idézeteket ment jegyzetként';
  @override
  String get featureAboutTodo =>
      'Tennivalók a todo.txt fájlban, emlékeztetőkkel';
  @override
  String get featureAboutJournal => 'Naponta egy jegyzet';
  @override
  String get featureAboutCalendar =>
      'Események a calendar.txt fájlban, emlékeztetőkkel';
  @override
  String get featureAboutLists => 'Jegyzetek kipipálható tételekkel';
  @override
  String get featureAboutShopping => 'Mit kell venni, és mennyit';
  @override
  String get featureAboutAudio => 'Hangfelvételek egy jegyzetben';
  @override
  String get featureAboutTranscription =>
      'Szöveggé alakítja a hangfelvételeket';
  @override
  String get featureAboutSlides => 'Bemutatóként megjelenített jegyzetek';
  @override
  String get featureAboutFlashcards =>
      'Kérdés-válasz kártyák, hogy fejből megtanuld';
  @override
  String get featureAboutKanban =>
      'Kártyák, amelyek a munka haladtával oszlopról oszlopra lépnek';
  @override
  String get featureAboutReaders =>
      'PDF-eket, könyveket és képregényeket nyit meg a Nimanban';
  @override
  String get featureAboutAnnotations =>
      'Kiemelések és megjegyzések ahhoz, amit olvasol';
  @override
  String get featureAboutCatalogs =>
      'Könyveket keres és tölt le online katalógusokból';
  @override
  String get featureAboutOcr =>
      'Kiolvassa a képeken és a beolvasott oldalakon lévő szöveget';
  @override
  String get featureAboutHome => 'Kezdőlap az általad választott csempékkel';
  @override
  String get featureAboutWidgets =>
      'A teendőid és a jegyzeteid a telefon kezdőképernyőjén';
  @override
  String get featureOffSearch => 'Ki: nincs keresőképernyő és keresési parancs';
  @override
  String get featureOffQuickNote =>
      'Ki: a megosztott szöveg a(z) Importálás helyre kerül';
  @override
  String get featureOffTemplates =>
      'Ki: az új jegyzetek és naplóbejegyzések az alapértelmezett tartalommal '
      'indulnak';
  @override
  String get featureOffCapture =>
      'Ki: nincs oldalmentés; a hivatkozások sima hivatkozások maradnak';
  @override
  String get featureOffTodo =>
      'Ki: a todo.txt egyszerű fájl marad; nincsenek emlékeztetők';
  @override
  String get featureOffJournal =>
      'Ki: a bejegyzések közönséges jegyzetek maradnak';
  @override
  String get featureOffCalendar =>
      'Ki: a calendar.txt egyszerű fájl marad; nincsenek eseményemlékeztetők';
  @override
  String get featureOffKind => 'Ki: ezek sima jegyzetként nyílnak meg';
  @override
  String get featureOffTranscription =>
      'Ki: nincs átírási művelet; a hangjegyzetek továbbra is rögzíthetők és '
      'lejátszhatók';
  @override
  String get featureOffReaders => 'Ki: a rendszer alkalmazásában nyílnak meg';
  @override
  String get featureOffAnnotations =>
      'Ki: nincsenek kiemelések vagy jelölések; a már elkészült jegyzetek '
      'megmaradnak';
  @override
  String get featureOffOcr =>
      'Ki: nincs beolvasás; a már felismert szöveg megmarad';
  @override
  String get featureOffHome => 'Ki: nincs Kezdőlap-képernyő és csempe';
  @override
  String get featureOffWidgets =>
      'Ki: a widgetek jelzik, hogy ez ki van kapcsolva';
  @override
  String get featuresIntroTitle => 'Válaszd ki, mit használjon ez a könyvtár';
  @override
  String get featuresIntroBody =>
      'A Niman mostantól engedi kiválasztani, mit használjon ez a könyvtár. '
      'Minden be van kapcsolva; kapcsold ki, amire nincs szükséged. Később '
      'módosíthatod itt: Beállítások → Funkciók.';
  @override
  String get featuresIntroDone => 'Kész';
  @override
  String get featuresCreatedTitle => 'Mire való ez a könyvtár?';
  @override
  String get featuresCreatedBody =>
      'Válassz egy kiindulást. Csak az alábbi kapcsolókat állítja be; '
      'bármelyiket átkapcsolhatod, most vagy később itt: Beállítások → '
      'Funkciók.';
  @override
  String get featuresShowIntroTitle => 'Bemutató megjelenítése újra';
  @override
  String get featuresShowIntroBody =>
      'A kártya, amely elmagyarázza ezt a képernyőt. Egyetlen kapcsolót sem '
      'változtat meg.';
  @override
  String get featuresShowIntroAction => 'Megjelenítés';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 emlékeztető törölve' : '$count emlékeztető törölve';
  @override
  String get navigationStart => 'Indításkor';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden rejtve van: az alkalmazás ezzel indul: $start.';

  @override
  String get newSlidesTitle => 'Új bemutató';

  @override
  String get newSlidesDefault => 'Saját bemutató';

  @override
  String get showSlidesTooltip => 'Diák megjelenítése';

  @override
  String get slidesPresent => 'Bemutatás';

  @override
  String get slidesPresenterView => 'Előadói nézet';

  @override
  String get slidesMarkdownPreview => 'Markdown-előnézet';

  @override
  String get slidesExportPdf => 'Diák exportálása PDF-be';

  @override
  String get slidesSpeakerNotes => 'Előadói jegyzetek';

  @override
  String get slidesOverview => 'Áttekintés';

  @override
  String get slidesNotes => 'Jegyzetek';

  @override
  String get slidesExit => 'Kilépés';

  @override
  String get slidesPrevious => 'Előző';

  @override
  String get slidesNext => 'Következő';

  @override
  String get slidesNow => 'Most';

  @override
  String get slidesElapsed => 'Eltelt';

  @override
  String get slidesSlideOnly => 'Csak a dia';

  @override
  String get slidesPause => 'Szünet';

  @override
  String get slidesRestart => 'Újrakezdés';

  @override
  String get slidesSwipeToExit => 'Kilépéshez húzza lefelé';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Nyitott bemutató szükséges';

  @override
  String get slidesTemplateSecond => 'Második dia';

  @override
  String get slidesTemplatePoint => 'Egy pont';

  @override
  String get slidesTemplateNote => 'mit mondj itt — csak te látod.';

  @override
  String get tabHome => 'Kezdőlap';

  @override
  String get homeTileActions => 'Műveletek';

  @override
  String get homeTileJournalToday => 'Mai napló';

  @override
  String get homeTileTasksDue => 'Esedékes feladatok';

  @override
  String get homeTileRecent => 'Nemrég módosított';
  @override
  String get homeTileContinueReading => 'Olvasás folytatása';

  @override
  String get homeTilePinned => 'Kitűzött';

  @override
  String get homeTileJournalCalendar => 'Naplónaptár';

  @override
  String get homeTileTopTags => 'Legtöbbet használt címkék';

  @override
  String get homeTileRandomNote => 'Véletlen jegyzet';

  @override
  String get homeTileSearch => 'Mentett keresés';

  @override
  String get homeJournalEmpty => 'Ma még nincs semmi leírva.';

  @override
  String get homeJournalWrite => 'Mai bejegyzés írása';

  @override
  String get homeTasksEmpty => 'Nincs nyitott feladat.';
  @override
  String get homeTileEventsToday => 'Mai események';
  @override
  String get homeEventsEmpty => 'Ma nincs esemény';

  @override
  String get homeNotesEmpty => 'Még nincsenek jegyzetek.';
  @override
  String get homeReadingEmpty =>
      'Még nem kezdtél el könyvet, képregényt vagy PDF-et.';

  @override
  String get homePinnedEmpty => 'Tűzz ki egy jegyzetet, és itt jelenik meg.';

  @override
  String get homeTagsEmpty => 'Még nincsenek címkék.';

  @override
  String get homeSearchEmpty => 'Nincs találat.';

  @override
  String get homeSearchNoQuery => 'Még nincs keresés.';

  @override
  String get homeRandomAnother => 'Másikat';

  @override
  String get homeEdit => 'Kezdőlap szerkesztése';

  @override
  String get homeEditDone => 'Kész';

  @override
  String get homeReset => 'Visszaállítás';

  @override
  String get homeResetTitle => 'Visszaállítod a kezdőlapot?';

  @override
  String get homeResetBody =>
      'Minden csempe visszaáll az alapértelmezett kezdőlapra.';

  @override
  String get homeUseLibraryTitle => 'A könyvtár kezdőlapját használod?';

  @override
  String get homeUseLibraryBody =>
      'Az eszköz saját kezdőlapja elvetésre kerül, és ismét a könyvtáré '
      'jelenik meg.';

  @override
  String get homeUseLibraryConfirm => 'Elvetés';

  @override
  String get homeAddTiles => 'Csempék hozzáadása';

  @override
  String get homeHiddenTiles => 'Elrejtett';

  @override
  String get homeTileOnHome => 'A kezdőlapon';

  @override
  String get homeTileHide => 'Elrejtés';

  @override
  String get homeTileShow => 'Megjelenítés';

  @override
  String get homeTileMove => 'Áthelyezés és méretezés';

  @override
  String get homeMoveLeft => 'Mozgatás balra';

  @override
  String get homeMoveRight => 'Mozgatás jobbra';

  @override
  String get homeMoveUp => 'Mozgatás fel';

  @override
  String get homeMoveDown => 'Mozgatás le';

  @override
  String get homeWider => 'Szélesebb';

  @override
  String get homeNarrower => 'Keskenyebb';

  @override
  String get homeTaller => 'Magasabb';

  @override
  String get homeShorter => 'Alacsonyabb';

  @override
  String get homeTileSettings => 'Csempe beállításai';

  @override
  String get homeSearchName => 'Név';

  @override
  String get homeSearchQuery => 'Keresés';

  @override
  String get homeSearchQueryHint => 'Szavak vagy kulcs = érték';

  @override
  String get homeGridHint =>
      'Húzz egy csempét az áthelyezéshez, a sarkát az átméretezéshez.';

  @override
  String get homeColumnHint =>
      'Az áthelyezéshez tartsd nyomva a csempét, majd húzd el. Az '
      'átméretezéshez húzd a sarkát.';

  @override
  String get homeActionAdd => 'Művelet hozzáadása';

  @override
  String get homeActionAsk => 'Kérdezés';

  @override
  String get homeActionAskHint => 'A gomb megnyomásakor kérdezi';

  @override
  String get homeActionCaptureFolder => 'A mentések mappája';

  @override
  String get homeActionDefaultFolder => 'Ahová az új jegyzetek kerülnek';

  @override
  String get homeActionContext => 'Környezet';

  @override
  String get homeActionEdit => 'Művelet szerkesztése';

  @override
  String get homeActionFieldAdd => 'Mező hozzáadása';

  @override
  String get homeActionFieldKey => 'Frontmatter-kulcs';

  @override
  String get homeActionFields => 'Mezők';

  @override
  String get homeActionFixed => 'Rögzített';

  @override
  String get homeActionFixedHint => 'Szöveg vagy {{date}}';

  @override
  String get homeActionFolder => 'Mappa';

  @override
  String get homeActionIcon => 'Ikon';

  @override
  String get homeActionKind => 'Mit csinál';

  @override
  String get homeActionKindOpenNote => 'Jegyzet megnyitása';

  @override
  String get homeActionLabel => 'Felirat';

  @override
  String get homeActionNoNote => 'Nincs kiválasztott jegyzet';

  @override
  String get homeActionNote => 'Jegyzet';

  @override
  String get homeActionNoTemplate => 'Nincs: üres jegyzet';

  @override
  String get homeActionNoteName => 'Név';

  @override
  String get homeActionOpenAfter => 'Megnyitás létrehozás után';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Sablon';

  @override
  String homeActionMissing(String path) => '$path már nincs a könyvtárban';

  @override
  String get flashcardsName => 'Kártyák';
  @override
  String get newFlashcardsTitle => 'Új kártyák';
  @override
  String get newFlashcardsDefault => 'Saját kártyáim';
  @override
  String get showFlashcardsTooltip => 'Kártyák megjelenítése';
  @override
  String get flashcardsNoCategory => 'Kategória nélkül';
  @override
  String flashcardsDueCount(int count) => '$count esedékes';
  @override
  String flashcardsNewCount(int count) => '$count új';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kártya' : '$count kártya';
  @override
  String flashcardsStudyCount(int count) => '$count tanulása';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? '1 kártya tanulása' : '$count kártya tanulása';
  @override
  String get flashcardsStudyDeck => 'Pakli tanulása';
  @override
  String get flashcardsAddCard => 'Kártya hozzáadása';
  @override
  String get flashcardsQuestion => 'Kérdés';
  @override
  String get flashcardsAnswer => 'Válasz';
  @override
  String get flashcardsNextColumn => 'Következő';
  @override
  String get flashcardsDue => 'Esedékes';
  @override
  String get flashcardsNew => 'Új';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? '1 nap múlva' : '$count nap múlva';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? '1 hónap múlva' : '$count hónap múlva';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? '1 év múlva' : '$count év múlva';
  @override
  String get flashcardsRepeated => 'Ismétlődő';
  @override
  String get flashcardsRepeatedTip =>
      'Ez a kérdés többször szerepel a pakliban';
  @override
  String get flashcardsEmpty => 'Még nincs kártya';
  @override
  String get flashcardsEditCard => 'Kártya szerkesztése';
  @override
  String get highlightCardsAction => 'Kártya készítése';
  @override
  String get highlightCardsCommand =>
      'Kártyák készítése a könyv kiemeléseiből…';
  @override
  String get highlightCardsTitle => 'Kártyák kiemelésekből';
  @override
  String get highlightCardsCategory => 'A pakli kategóriája';
  @override
  String get highlightCardsExisting => 'Meglévő pakli…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Létrehozott kártyák: $made · már megvolt: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ez a jegyzet nem kártyapakli';
  @override
  String get highlightCardsNone => 'Nincs kiemelés, amiből kártya készíthető';
  @override
  String get flashcardsSuspend => 'Kártya felfüggesztése';
  @override
  String get flashcardsResume => 'Kártya visszaállítása';
  @override
  String get flashcardsBury => 'Halasztás holnapig';
  @override
  String get flashcardsSuspended => 'Felfüggesztve';
  @override
  String get flashcardsBuried => 'Elhalasztva';
  @override
  String get flashcardsLeech => 'Nehéz';
  @override
  String get flashcardsSentence => 'Mondat';
  @override
  String get flashcardsEditNote =>
      'A haladás megmarad, amíg a kérdés ugyanaz. A Niman átírja ezt a '
      'kártyát a jegyzetben.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 táblázatsor' : '$count táblázatsor';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-sor' : '$count ::-sor';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 hiányos szöveg' : '$count hiányos szöveg';
  @override
  String get flashcardsEditMarkdown => 'Szerkesztés Markdownként';
  @override
  String get flashcardsColumnsTitle => 'Kérdés- és válaszoszlopok';
  @override
  String get flashcardsQuestionColumn => 'Kérdés oszlopa';
  @override
  String get flashcardsAnswerColumn => 'Válasz oszlopa';
  @override
  String get flashcardsColumnsNone =>
      'A jegyzet egyik táblázata sem szélesebb két oszlopnál.';
  @override
  String get flashcardsResetAction => 'A pakli ismétlésének visszaállítása';
  @override
  String get flashcardsResetTitle => 'Visszaállítod az ismétlést?';
  @override
  String get flashcardsResetBody =>
      'A pakli minden kártyája újra új lesz. A jegyzet nem változik.';
  @override
  String get flashcardsResetConfirm => 'Visszaállítás';
  @override
  String get commandNeedFlashcardNote => 'Megnyitott kártyajegyzetet igényel';

  @override
  String get flashcardsCardsLabel => 'Kártyák';
  @override
  String get flashcardsShowAnswer => 'Válasz mutatása';
  @override
  String get flashcardsGradeAgain => 'Újra';
  @override
  String get flashcardsGradeHard => 'Nehéz';
  @override
  String get flashcardsGradeGood => 'Jó';
  @override
  String get flashcardsGradeEasy => 'Könnyű';
  @override
  String get flashcardsToday => 'ma';
  @override
  String get flashcardsTomorrow => 'holnap';
  @override
  String flashcardsReviewTitle(String deck) => 'Tanulás · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Újra: $count';
  @override
  String get flashcardsDoneToday => 'Mára kész';
  @override
  String flashcardsReviewedCount(int count) => 'Ismételve: $count';
  @override
  String flashcardsMinutes(int count) => '$count perc';
  @override
  String flashcardsNextOn(String when) => 'Következő: $when';
  @override
  String get flashcardsNothingScheduled => 'Nincs ütemezett kártya';
  @override
  String get flashcardsNextDeck => 'Következő pakli';
  @override
  String get flashcardsBackToDeck => 'Vissza a paklihoz';
  @override
  String get flashcardsEndReview => 'Ismétlés befejezése';
  @override
  String get tabStudy => 'Tanulás';
  @override
  String get studyEmpty => 'Még nincs pakli';
  @override
  String get studyEmptyHint =>
      'A type: flashcard jelölésű jegyzet egy kártyapakli.';
  @override
  String get studyStatsTitle => 'Statisztika';
  @override
  String get studyStatsForecast => 'Esedékes a következő 14 napban';
  @override
  String get studyStatsReviewed =>
      'Utoljára az elmúlt 14 napban átismételt kártyák';
  @override
  String studyStatsRetention(int percent) => 'Megjegyzett: $percent%';
  @override
  String studyStatsStreak(int days) => 'Sorozat napokban: $days';
  @override
  String get studyStatsToday => 'Ma';
  @override
  String get statisticsWeek => 'Hét';
  @override
  String get statisticsMonth => 'Hónap';
  @override
  String get statisticsYear => 'Év';
  @override
  String get statisticsTasks => 'Elvégzett teendők';
  @override
  String get statisticsJournal => 'Naplózott napok';
  @override
  String get statisticsBooks => 'Befejezett könyvek';
  @override
  String get statisticsReading => 'Olvasási idő';
  @override
  String get statisticsStudy => 'Tanulási idő';
  @override
  String get statisticsCards => 'Átismételt kártyák';
  @override
  String get statisticsWords => 'Leírt szavak';
  @override
  String get statisticsNotes => 'Létrehozott jegyzetek';
  @override
  String statisticsSince(String date) => '$date óta';
  @override
  String statisticsHours(int hours) => '$hours óra';
  @override
  String get statisticsFromFiles =>
      'A teendőket, a naplózott napokat és a befejezett könyveket a '
      'fájljaidból számoljuk, ameddig azok visszanyúlnak.';
  @override
  String get statisticsFromRecord =>
      'A többi számot attól a naptól számoljuk, amikor a rögzítést '
      'bekapcsolták.';
  @override
  String get statisticsNothing => 'Ezen a napon semmi';
  @override
  String statisticsActiveDays(int days) => 'Aktív napok: $days';
  @override
  String get statisticsLess => 'Kevesebb';
  @override
  String get statisticsMore => 'Több';
  @override
  String get statisticsRecorded => 'Mi kerül rögzítésre';
  @override
  String get statisticsAskTitle =>
      'Rögzítsük a tevékenységedet ebben a könyvtárban?';
  @override
  String get statisticsAskBody =>
      'A Niman a teendőket, a naplózott napokat és a befejezett '
      'könyveket már most is a fájljaidból számolja. Ezeket csak '
      'mostantól tudja számolni:';
  @override
  String get statisticsReadingHint =>
      'Percek naponta, könyvekben, PDF-ekben és képregényekben';
  @override
  String get statisticsStudyHint => 'Percek és kártyák naponta';
  @override
  String get statisticsWordsHint =>
      'Leírt szavak és létrehozott jegyzetek naponta, az összes '
      'jegyzetben';
  @override
  String get statisticsAskPrivacy =>
      'Csak napi összegek maradnak meg, a könyvtár saját mappájában: '
      'se cím, se szöveg. A könyvtárral együtt szinkronizálódnak. '
      'Megosztott könyvtárban mindenkié együtt, nevek nélkül.';
  @override
  String get statisticsRecord => 'Rögzítés';
  @override
  String get statisticsPrevious => 'Előző időszak';
  @override
  String get statisticsNext => 'Következő időszak';
  @override
  String get homeTileActivity => 'Tevékenység';
  @override
  String get statisticsThisWeek => 'Ez a hét';
  @override
  String get studyStatsRecorded => 'Az elmúlt 14 napban átismételt kártyák';
  @override
  String get statisticsGoals => 'Célok';
  @override
  String get statisticsGoalsHint =>
      'A Statisztika oldalon és a Tevékenység csempén látszanak. Nincs '
      'értesítés';
  @override
  String get statisticsGoalBooks => 'Könyvek egy évben';
  @override
  String get statisticsGoalMinutes => 'Olvasási percek naponta';
  @override
  String statisticsBooksIn(String year) => 'Könyvek: $year';
  @override
  String get statisticsReadToday => 'Ma olvasva';
  @override
  String statisticsOf(String done, String goal) => '$done / $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Ehhez rögzíteni kell az olvasási időt';
  @override
  String get featureAboutStatistics =>
      'Elvégzett teendők, naplózott napok, befejezett könyvek, '
      'valamint az idő és a szavak, amelyeket engedsz számolni';
  @override
  String get featureOffStatistics =>
      'Ki: nincs oldal, és semmi sem kerül rögzítésre. Ami rögzítve '
      'volt, megmarad';
  @override
  String get settingsWordsStatistics =>
      'tevékenység, követés, olvasási idő, szavak, adatvédelem';
  @override
  String get settingsNewCardsPerDay => 'Új kártya naponta';
  @override
  String get settingsNewCardsPerDayHint =>
      'Paklinként. 0 esetén nincs új kártya.';
  @override
  String get settingsSuspendLeeches => 'Nehéz kártyák felfüggesztése';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'A $lapses alkalommal elfelejtett kártya többé nem kerül elő.';
  @override
  String get settingsStudyStartOver => 'Újrakezdés';
  @override
  String get settingsResetAllReviews => 'Minden ismétlés visszaállítása';
  @override
  String get resetAllReviewsTitle => 'Visszaállítod az összes ismétlést?';
  @override
  String get resetAllReviewsBody =>
      'Minden pakli minden kártyája újra új lesz. Egyik jegyzet sem változik.';
  @override
  String get makeFlashcardsTitle => 'Kártyák készítése';
  @override
  String get makeFlashcardsDeck => 'Pakli';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategóriák / jellel elválasztva. Üres: Kategória nélkül.';
  @override
  String get makeFlashcardsWrites => 'A frontmatterbe kerül';
  @override
  String makeFlashcardsAction(int count) => 'Kártyák készítése: $count';
  @override
  String get makeFlashcardsNone =>
      'Ebben a jegyzetben nincs táblázat, :: sor vagy kiemelés, amiből kártya '
      'lehetne.';
  @override
  String get commandNeedPlainNote =>
      'Típus nélküli megnyitott jegyzetet igényel';
  @override
  String get commandNeedEditorOpen =>
      'A szerkesztőben megnyitott jegyzet szükséges';
  @override
  String get studyNothingToday => 'Ma nincs mit tanulni';
  @override
  String get featureNameKanban => 'Kanban-táblák';
  @override
  String get newKanbanHere => 'Új kanban-tábla ide';
  @override
  String get newKanbanTitle => 'Új kanban-tábla';
  @override
  String get newKanbanDefault => 'Saját tábla';
  @override
  String get featureNameWhiteboards => 'Táblák';
  @override
  String get featureAboutWhiteboards =>
      'Szabad felület kártyákkal és nyilakkal';
  @override
  String get featureNameProjects => 'Projektek';
  @override
  String get featureAboutProjects =>
      'Regények és más munkák, saját jegyzetfajtákkal';
  @override
  String get novelType => 'Regény';
  @override
  String get novelManuscript => 'Kézirat';
  @override
  String get novelScenes => 'Jelenetek';
  @override
  String get novelCharacters => 'Szereplők';
  @override
  String get novelWorld => 'Világ';
  @override
  String get novelScene => 'Jelenet';
  @override
  String get novelCharacter => 'Szereplő';
  @override
  String get novelPlace => 'Helyszín';
  @override
  String get novelEvent => 'Esemény';
  @override
  String get newProjectTitle => 'Új projekt';
  @override
  String get projectMakeFolder => 'A mappa projektté alakítása';
  @override
  String get projectFolderTaken => 'Itt már van valami ezzel a névvel';
  @override
  String get projectTypeEmpty => 'Üres';
  @override
  String get projectTypeEmptyAbout => 'Egy projektjegyzet és semmi más';
  @override
  String get projectTypeNovelAbout =>
      'Jelenetek, szereplők, helyszínek, események és egy kézirat';
  @override
  String get courseType => 'Kurzus';
  @override
  String get projectTypeCourseAbout => 'Órák, beadandók, témák és anyagok';
  @override
  String get researchType => 'Kutatás';
  @override
  String get projectTypeResearchAbout =>
      'Kérdések, források, kísérletek és vázlatok';
  @override
  String get thesisType => 'Szakdolgozat';
  @override
  String get projectTypeThesisAbout =>
      'Kérdések, források, kísérletek és egy kézirat';
  @override
  String get softwareType => 'Szoftver';
  @override
  String get projectTypeSoftwareAbout => 'Döntések, verziók, munkák és hibák';
  @override
  String get softwareBody => 'Mit csinál a program, és kinek.';
  @override
  String get softwareDecision => 'Döntés';
  @override
  String get softwareDecisions => 'Döntések';
  @override
  String get softwareVersions => 'Verziók';
  @override
  String get softwareWork => 'Munka';
  @override
  String get softwareWorks => 'Munkák';
  @override
  String get softwareProblem => 'Hiba';
  @override
  String get softwareProblems => 'Hibák';
  @override
  String get softwareTaken => 'Meghozva';
  @override
  String get softwareWhy => 'Miért';
  @override
  String get softwareProposed => 'Javasolt';
  @override
  String get softwareInForce => 'Érvényben';
  @override
  String get softwareSuperseded => 'Túlhaladott';
  @override
  String get softwareReplaces => 'Felváltja';
  @override
  String get softwareReleaseDay => 'Megjelenés napja';
  @override
  String get softwarePlanned => 'Tervezett';
  @override
  String get softwareReleased => 'Megjelent';
  @override
  String get softwareSeverity => 'Súlyosság';
  @override
  String get softwareSevere => 'Súlyos';
  @override
  String get softwareMedium => 'Közepes';
  @override
  String get softwareMinor => 'Enyhe';
  @override
  String get softwareOpen => 'Nyitott';
  @override
  String get softwareSolved => 'Megoldott';
  @override
  String get softwareRejected => 'Elvetett lehetőségek';
  @override
  String get softwareNews => 'Újdonságok';
  @override
  String get softwareRepeat => 'Hogyan ismételhető meg';
  @override
  String get softwareCause => 'Ok';
  @override
  String get softwareOpenProblems => 'Nyitott hibák';
  @override
  String get softwareDecided => 'Érvényben lévő döntések';
  @override
  String get softwareUnexplained => 'Döntések indoklás nélkül';
  @override
  String get researchBody => 'Mit szeretnél kideríteni, és miért.';
  @override
  String get researchQuestions => 'Kérdések';
  @override
  String get researchSource => 'Forrás';
  @override
  String get researchSources => 'Források';
  @override
  String get researchExperiment => 'Kísérlet';
  @override
  String get researchExperiments => 'Kísérletek';
  @override
  String get researchDraft => 'Vázlat';
  @override
  String get researchDrafts => 'Vázlatok';
  @override
  String get researchOpen => 'Nyitott';
  @override
  String get researchPartly => 'Részben';
  @override
  String get researchSettled => 'Megoldott';
  @override
  String get researchAnswer => 'Eddigi válasz';
  @override
  String get researchAgainst => 'Ellentmond';
  @override
  String get researchToRead => 'Olvasandó';
  @override
  String get researchRead => 'Elolvasva';
  @override
  String get researchStart => 'Kezdet';
  @override
  String get researchEnd => 'Vég';
  @override
  String get researchToPrepare => 'Előkészítendő';
  @override
  String get researchConcluded => 'Lezárva';
  @override
  String get researchResult => 'Eredmény';
  @override
  String get researchCited => 'Idézett források';
  @override
  String get researchToWrite => 'Megírandó';
  @override
  String get researchWriting => 'Írás alatt';
  @override
  String get researchRevising => 'Átdolgozás alatt';
  @override
  String get researchFinished => 'Kész';
  @override
  String get researchMethod => 'Módszer';
  @override
  String get researchObservations => 'Megfigyelések';
  @override
  String get researchUnderWay => 'Folyamatban lévő kísérletek';
  @override
  String get researchOpposing => 'Ellentmondó források';
  @override
  String get researchUnasked => 'Kísérletek kérdés nélkül';
  @override
  String get courseBody => 'Miről szól a kurzus.';
  @override
  String get courseProgress => 'Haladás';
  @override
  String get courseNext => 'Következő beadandók';
  @override
  String get courseReview => 'Átismétlendő';
  @override
  String get courseLesson => 'Óra';
  @override
  String get courseLessons => 'Órák';
  @override
  String get courseAssignment => 'Beadandó';
  @override
  String get courseAssignments => 'Beadandók';
  @override
  String get courseTopic => 'Téma';
  @override
  String get courseTopics => 'Témák';
  @override
  String get courseMaterial => 'Anyag';
  @override
  String get courseMaterials => 'Anyagok';
  @override
  String get courseDue => 'Határidő';
  @override
  String get courseToAttend => 'Hátravan';
  @override
  String get courseAttended => 'Megvolt';
  @override
  String get courseReviewed => 'Átismételve';
  @override
  String get courseDoing => 'Folyamatban';
  @override
  String get courseHandedIn => 'Beadva';
  @override
  String get courseGrade => 'Jegy';
  @override
  String get courseUnderstood => 'Megértve';
  @override
  String get courseNo => 'Nem';
  @override
  String get coursePartly => 'Részben';
  @override
  String get courseYes => 'Igen';
  @override
  String get courseNeeds => 'Előbb kell';
  @override
  String get projectTypeOwnAbout => 'A saját sablonjaidból';
  @override
  String get projectWillCreate => 'Ez jön létre';
  @override
  String projectWordsOf(int words, int goal) => '$words / $goal szó';
  @override
  String get projectsEmpty => 'Még nincsenek projektek';
  @override
  String get projectsEmptyHint =>
      'Egy projekt egy munka jegyzeteit tartja együtt: egy regényt a '
      'jeleneteivel, szereplőivel és helyszíneivel';
  @override
  String get projectsFolderTitle => 'Projektek mappája';
  @override
  String get projectsFolderSubtitle => 'Az új projektek';
  @override
  String sheetNoTemplate(String kind) =>
      'A projekt típusának nincs sablonja ehhez: „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Az ilyen jegyzet mezői nem olvashatók ki a sablonjából';
  @override
  String get sheetOpenTemplate => 'Sablon megnyitása';
  @override
  String get manuscriptColumns => 'Oszlopok';
  @override
  String get manuscriptList => 'Lista';
  @override
  String get manuscriptOrder => 'Rendezés';
  @override
  String get manuscriptGroup => 'Csoportosítás';
  @override
  String get manuscriptNoGroup => 'Csoportok nélkül';
  @override
  String get manuscriptChapter => 'Fejezet';
  @override
  String get manuscriptWords => 'Szavak';
  @override
  String get manuscriptAddChapter => 'Fejezet hozzáadása';
  @override
  String get manuscriptChapterHint => 'A fejezet címe';
  @override
  String get manuscriptDeleteChapter => 'Fejezet törlése';
  @override
  String get manuscriptTakeOut => 'Kivétel a könyvből';
  @override
  String get manuscriptNotPlaced => 'Nincs elhelyezve';
  @override
  String get manuscriptNotPlacedAbout =>
      'A projekt jegyzetei, amelyeket egy fejezet sem nevez meg';
  @override
  String get showManuscriptTooltip => 'A kézirat megjelenítése';
  @override
  String get whiteboardFromProject => 'A projektből';
  @override
  String get whiteboardOnlyAbsent => 'Csak ami nincs itt';
  @override
  String get whiteboardTurnInto => 'Átalakítás';
  @override
  String get whiteboardPlainNote => 'Egyszerű jegyzet';
  @override
  String get whiteboardLayOutScenes => 'Elrendezés fejezetenként';
  @override
  String get overviewLast => 'Folytatás innen';
  @override
  String get overviewChecks => 'Rendezésre vár';
  @override
  String get overviewCustomise => 'Testreszabás';
  @override
  String get overviewAddPanel => 'Panel hozzáadása';
  @override
  String get overviewFromNotes => 'A projekt jegyzeteiből';
  @override
  String get overviewFromScratch => 'A nulláról';
  @override
  String get overviewOwnView => 'Saját nézet';
  @override
  String get overviewOwnText => 'Szöveg';
  @override
  String get overviewPresent => 'Már ott van';
  @override
  String get overviewStandard => 'Vissza az alapértelmezetthez';
  @override
  String get overviewHalf => 'Fél szélesség';
  @override
  String get overviewFull => 'Teljes szélesség';
  @override
  String get viewEdit => 'Nézet szerkesztése';
  @override
  String get viewInsert => 'A jegyzetek nézete';
  @override
  String get viewHow => 'Hogyan jelenjenek meg';
  @override
  String get viewParts => 'Kész részek';
  @override
  String get viewCounts => 'Darabszámok';
  @override
  String get viewHintTable =>
      'Egy sor minden jegyzetnek, egy oszlop minden tulajdonságnak';
  @override
  String get viewHintCards => 'Egy kártya minden jegyzetnek, a képével, ha van';
  @override
  String get viewHintColumns =>
      'Tábla: a másik oszlopba húzott kártya módosítja a jegyzetét';
  @override
  String get viewHintCounts => 'Hány jegyzetnek van meg az egyes értéke';
  @override
  String get viewHintProgress => 'A megírt szavak a célhoz képest';
  @override
  String get viewHintProjects => 'A hozzá tartozó projektek';
  @override
  String get viewHintChapters => 'A fejezetek a szavaikkal';
  @override
  String get viewHintTimeline => 'Ami történik, a történések sorrendjében';
  @override
  String get viewHintChecks => 'Amit még rendezni kell';
  @override
  String get viewWhich => 'Mely jegyzetek';
  @override
  String get viewWhichHint =>
      'Egy vagy több fajta; választás nélkül minden fajta jegyzet';
  @override
  String get viewAddCondition => 'Feltétel hozzáadása';
  @override
  String get viewIs => 'egyenlő';
  @override
  String get viewIsNot => 'nem egyenlő';
  @override
  String get viewHas => 'megvan';
  @override
  String get viewLacks => 'hiányzik';
  @override
  String get viewRest => 'További keresett szavak';
  @override
  String get viewRestHint =>
      'Mint a keresőmezőben: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Hol keressen';
  @override
  String get viewHere => 'Ez a projekt';
  @override
  String get viewEverywhere => 'Az egész könyvtár';
  @override
  String get viewSees => 'Mi látsszon az egyes jegyzetekből';
  @override
  String get viewSeesHint => 'Ebben a sorrendben; húzással mozgatható';
  @override
  String get viewOrder => 'Csoportosítás és sorrend';
  @override
  String get viewNoGroup => 'Nincsenek csoportok';
  @override
  String get viewNoSort => 'Ahogy a keresés megtalálja';
  @override
  String get viewMost => 'Legfeljebb';
  @override
  String get viewGroupHint => 'Egy címsor, oszlop vagy darabszám értékenként';
  @override
  String get viewShowText => 'A szöveg megjelenítése a jegyzetben';
  @override
  String get viewFix => 'Javítás a szerkesztővel';
  @override
  String get formatPanelNoView =>
      'Könyvtáron kívül nincs megjeleníthető jegyzet';
  @override
  String get viewNoProject => 'Ez a jegyzet egyik projektben sincs.';
  @override
  String get projectTypesTitle => 'Projekttípusok';
  @override
  String get projectTypesAbout =>
      'A már megírt jegyzetek nem íródnak át: az itt eltávolított tulajdonság '
      'bennük marad.';
  @override
  String get projectOverview => 'Áttekintés';
  @override
  String get typeOverviewAbout =>
      'Minden új, ilyen típusú projekt ezekkel a panelekkel indul. A meglévő '
      'projektek maradnak, ahogy vannak.';
  @override
  String get typeOverviewNotesOf => 'Ennek a jegyzeteivel';
  @override
  String get kindNewAbout =>
      'Egy jegyzetfajtának saját tulajdonságai vannak, ahogy a jelenetnek '
      'állapota. Ezeket utána adod hozzá.';
  @override
  String get kindOne => 'Egynek a neve';
  @override
  String get kindOneHint => 'A létrehozó gomb neve.';
  @override
  String get kindMany => 'Többnek a neve';
  @override
  String get kindManyHint => 'A mappájuk és a paneljük neve.';
  @override
  String get kindInOverview => 'Megjelenítés az áttekintésben';
  @override
  String get kindInOverviewHint => 'Egy panel az ilyen típusú új projektekben.';
  @override
  String get kindInProjects => 'A meglévő projektekben is';
  @override
  String get kindInProjectsHint => 'A panel az áttekintésük végére kerül.';
  @override
  String get fieldNameHint => 'Amit a jegyzet lapján olvasol.';
  @override
  String get fieldTextHint => 'Néhány szó, ahogy leírod.';
  @override
  String get fieldNumberHint => 'Egy szám, összehasonlításhoz és rendezéshez.';
  @override
  String get fieldDateHint => 'A naptár egy napja.';
  @override
  String get fieldStoryDateHint => 'A történet egy napja, a saját naptárában.';
  @override
  String get fieldBooleanHint => 'Igen vagy nem, egy bejelölhető négyzettel.';
  @override
  String get fieldPictureHint => 'A könyvtár egy képe, a lapon megjelenítve.';
  @override
  String get fieldFileHint => 'A könyvtár egy fájlja, a lapról megnyitva.';
  @override
  String get fieldChoiceHint =>
      'Állapothoz, szerephez, fontossághoz: mindig azonos értékek, amelyek '
      'számolhatók és oszlopba tehetők.';
  @override
  String get fieldLinkHint => 'Egy másik jegyzet, egy érintésnyire.';
  @override
  String get fieldLinksHint => 'Több jegyzet, mindegyik egy érintésnyire.';
  @override
  String get fieldChoicesHint =>
      'Az oszlopok és a számlálások ezt a sorrendet követik.';
  @override
  String get fieldChoiceAdd => 'Érték hozzáadása';
  @override
  String get fieldListHint => 'A cím mellett, a jegyzetek listájában.';
  @override
  String get fieldTimelineHint => 'A napja kártyáján: dátum kell hozzá.';
  @override
  String get fieldWhiteboardHint => 'A cím alatt, ha a jegyzet egy táblán van.';
  @override
  String get fieldSheetHint => 'A jegyzet lapján mindig látszik.';
  @override
  String get fieldExample => 'Így néz ki a jegyzetben';
  @override
  String get fieldWritten => 'Így van leírva a jegyzetben';
  @override
  String get typeIntro => 'Mi az a projekttípus?';
  @override
  String get typeIntroOverview =>
      'A panelek, amelyekkel egy új projekt megnyílik.';
  @override
  String get typeIntroKinds => 'Jegyzetfajták';
  @override
  String get typeIntroKindsHint =>
      'Jelenetek, szereplők, helyszínek: amire szükséged van.';
  @override
  String get typeIntroFieldsHint =>
      'Mit jegyzel fel mindegyikről, és hol látszik.';
  @override
  String get guideOpen => 'Az útmutató megnyitása';
  @override
  String get projectKindAdd => 'Jegyzetfajta hozzáadása';
  @override
  String get projectTypeNews => 'Újdonságok az alkalmazás típusában';
  @override
  String get projectTypeNewsAbout =>
      'Ez a típus másolat. A bejelöltek belekerülnek, más nem változik.';
  @override
  String get fieldStoryDate => 'a történet dátuma';
  @override
  String get fieldPicture => 'kép';
  @override
  String get fieldFile => 'fájl';
  @override
  String get fileFromDevice => 'Erről az eszközről…';
  @override
  String get fieldChoice => 'választás';
  @override
  String get fieldLink => 'hivatkozás egy jegyzetre';
  @override
  String get fieldLinks => 'hivatkozások jegyzetekre';
  @override
  String get fieldChoices => 'Értékek, soronként egy';
  @override
  String get fieldLinkAny => 'Bármelyik jegyzet';
  @override
  String get fieldShownIn => 'Itt is megjelenik';
  @override
  String get fieldRenameNotes => 'Átnevezed a jegyzetekben is?';
  @override
  String get projectPartOf => 'Része ennek';
  @override
  String get overviewMisplaced => 'Önmaga vagy egy nem létező projekt része';
  @override
  String get overviewLoose => 'Jegyzetek fejezet nélkül';
  @override
  String get overviewAlone => 'Szereplők jelenet nélkül';
  @override
  String get manuscriptSceneTitles => 'Jegyzetek címei';
  @override
  String get manuscriptGone => 'Már nem létező jegyzetek';
  @override
  String get storyRealCalendar => 'Valódi naptár';
  @override
  String get storyNewCalendar => 'Új naptár';
  @override
  String get storyMainCalendar => 'Fő naptár';
  @override
  String get storyMakeMain => 'Legyen ez a fő naptár';
  @override
  String get storyOtherCalendar =>
      'Egy mód a dátum olvasására és beírására: a jegyzetek a fő naptár '
      'dátumát őrzik.';
  @override
  String get storyMonths => 'Hónapok';
  @override
  String get storyAddMonth => 'Hónap hozzáadása';
  @override
  String get storyMonthBroken => 'Hiányzik a napok száma';
  @override
  String get storyDays => 'Napok';
  @override
  String get storyLeapDays => 'Szökőnapok';
  @override
  String get storyLeapEvery => 'Hány évente';
  @override
  String get storyWeek => 'A hét napjai';
  @override
  String get storyEra => 'Az év után';
  @override
  String get storyEraBefore => 'Az első év előtt';
  @override
  String get storyFirstDay => 'Első napja erre esik';
  @override
  String get storySharedDay => 'Közös nap megadása';
  @override
  String get storySameDays => 'Ugyanazok a napok mindkettőben';
  @override
  String get storyTime => 'Idő';
  @override
  String get storyOutside => 'A naptárban nem létező dátumok';
  @override
  String get storyDatesMoved => 'Ezek a dátumok más napot jelentenének';
  @override
  String get storyDatesLeave => 'Dátumok meghagyása';
  @override
  String get storyDatesMove => 'Dátumok áthelyezése';
  @override
  String get timelineTitle => 'Idővonal';
  @override
  String get timelineChronology => 'Kronológia';
  @override
  String get timelinePlot => 'Cselekmény';
  @override
  String get timelineCompact => 'Tömör';
  @override
  String get timelineToScale => 'Méretarányos';
  @override
  String get timelineOutOfOrder => 'Sorrenden kívül elmesélve';
  @override
  String get timelineNoDate => 'Dátum nélkül';
  @override
  String get timelineAbout =>
      'Adj dátumot egy jegyzetnek, és itt lesz, a történések sorrendjében.';
  @override
  String get timelineChanged =>
      'Nem történt meg: a jegyzet megváltozott. Próbáld újra.';
  @override
  String get timelineBoth => 'Kronológia és cselekmény';
  @override
  String get timelinePresent => 'Jelen van';
  @override
  String get timelineTwice => 'Két jelenetben egyszerre';
  @override
  String get timelineSetTime => 'Időpont megadása';
  @override
  String get timelineRows => 'Sorok…';
  @override
  String get timelineAllRows => 'Mind';
  @override
  String get novelUntil => 'Eddig';
  @override
  String get novelWhen => 'Mikor';
  @override
  String get novelPov => 'Nézőpont';
  @override
  String get novelStatus => 'Állapot';
  @override
  String get novelPortrait => 'Arckép';
  @override
  String get novelRole => 'Szerep';
  @override
  String get novelAge => 'Életkor';
  @override
  String get novelBorn => 'Születés';
  @override
  String get novelHome => 'Lakóhely';
  @override
  String get novelWants => 'Vágya';
  @override
  String get novelFears => 'Félelme';
  @override
  String get novelTies => 'Kapcsolatok';
  @override
  String get novelPicture => 'Kép';
  @override
  String get novelIdea => 'Ötlet';
  @override
  String get novelDraft => 'Vázlat';
  @override
  String get novelRevision => 'Átdolgozás';
  @override
  String get novelDone => 'Kész';
  @override
  String get novelProtagonist => 'Főhős';
  @override
  String get novelAlly => 'Szövetséges';
  @override
  String get novelAntagonist => 'Ellenfél';
  @override
  String get novelSpeaks => 'Hogyan beszél';
  @override
  String get novelChanges => 'Mi változik';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” alatt meg kell adni a beállításait, például label: Név';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'ismeretlen mezőfajta: „$name”; a fajták: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'ismeretlen beállítás: „$name”; egy mezőé lehet: $settings';
  @override
  String get templateProblemFieldChoice => 'choice: listát vár, például [a, b]';
  @override
  String get newWhiteboardHere => 'Új tábla itt';
  @override
  String get newWhiteboardTitle => 'Új tábla';
  @override
  String get newWhiteboardDefault => 'Az én táblám';
  @override
  String get whiteboardChangedSize => 'Átméretezve';
  @override
  String get whiteboardChangedText => 'Szöveg módosítva';
  @override
  String get whiteboardChangedColor => 'Szín módosítva';
  @override
  String get whiteboardChangedName => 'Átnevezve';
  @override
  String get whiteboardChangedFile => 'Másik fájl';
  @override
  String get whiteboardChangedPart => 'A fájl másik része';
  @override
  String get whiteboardChangedAddress => 'Másik cím';
  @override
  String get whiteboardChangedBackground => 'Háttér módosítva';
  @override
  String get whiteboardChangedKind => 'Másfajta kártya';
  @override
  String get whiteboardChangedOther => 'Egyéb adatok módosítva';
  @override
  String get whiteboardChangedLabel => 'Felirat módosítva';
  @override
  String get whiteboardChangedCards => 'Más kártyák között';
  @override
  String get whiteboardChangedEnds => 'Oldalak vagy végek módosítva';
  @override
  String get whiteboardEmpty => 'Ez a tábla üres.';
  @override
  String get whiteboardUnreadable => 'Ez a tábla nem olvasható.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name”: egy szöveg két helyen módosult. Mindkettő megmaradt, egymás '
      'mellett.';
  @override
  String get whiteboardChangedOnDisk =>
      'Egy másik program módosította ezt a táblát. Az a változat megmaradt az '
      'előzményekben.';
  @override
  String get whiteboardSaveFailed =>
      'A táblát nem sikerült menteni. A Niman újra megpróbálja.';
  @override
  String get whiteboardGone =>
      'Ez a tábla már nincs a lemezen. A tartalma itt megmarad.';
  @override
  String get whiteboardSaveAgain => 'Mentés újra';
  @override
  String get whiteboardAddText => 'Szövegkártya hozzáadása';
  @override
  String get whiteboardFit => 'Illesztés a képernyőhöz';
  @override
  String get whiteboardCards => 'Kártyák';
  @override
  String get whiteboardArrows => 'Nyilak';
  @override
  String get whiteboardTurnUndoNotice =>
      'A kártya ismét szöveg; a jegyzet a könyvtárban marad.';
  @override
  String get whiteboardIdTwice =>
      'Nem változott: a fájlban egy másik kártyának vagy nyílnak '
      'ugyanez az azonosítója.';
  @override
  String get whiteboardOutsideGroups => 'Csoportokon kívül';
  @override
  String get whiteboardNoteMissing => 'A jegyzet nem található';
  @override
  String get whiteboardLookFor => 'Megkeresés';
  @override
  String whiteboardInGroup(String group) => 'Csoport: $group';
  @override
  String whiteboardArrowTo(String names) => 'Nyíl ide: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Nyíl innen: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Kétirányú nyíl: $names';
  @override
  String whiteboardArrowLine(String names) => 'Vonal ide: $names';
  @override
  String get whiteboardConnectCard => 'Összekötés másik kártyával';
  @override
  String get whiteboardMoveToGroup => 'Áthelyezés másik csoportba';
  @override
  String get whiteboardAddToGroup => 'Kártya hozzáadása ide';
  @override
  String get whiteboardAddHere => 'Hozzáadás a képernyő közepére';
  @override
  String get whiteboardAddLibraryNote => 'Jegyzet vagy fájl a könyvtárból';
  @override
  String get whiteboardAddSystemFile => 'Kép vagy fájl';
  @override
  String get whiteboardAddFromLibrary => 'Jegyzet vagy fájl hozzáadása';
  @override
  String get whiteboardFindFile => 'Jegyzetek és fájlok keresése';
  @override
  String get whiteboardAlreadyHere => 'Már ezen a táblán van';
  @override
  String get whiteboardEditText => 'Szöveg szerkesztése';
  @override
  String get whiteboardFileMissing => 'A fájl nem található';
  @override
  String get whiteboardKindText => 'Szöveg';
  @override
  String get whiteboardKindNote => 'Jegyzet';
  @override
  String get whiteboardKindPicture => 'Kép';
  @override
  String get whiteboardKindBook => 'Könyv';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Képregény';
  @override
  String get whiteboardKindAudio => 'Hang';
  @override
  String get whiteboardKindVideo => 'Videó';
  @override
  String get whiteboardKindWhiteboard => 'Tábla';
  @override
  String get whiteboardKindFile => 'Fájl';
  @override
  String get whiteboardKindPage => 'Weboldal';
  @override
  String get whiteboardKindGroup => 'Csoport';
  @override
  String get whiteboardKindOther => 'Kártya';
  @override
  String get whiteboardEmptyText => 'Üres szöveg';
  @override
  String get whiteboardUnnamedGroup => 'Névtelen csoport';
  @override
  String get whiteboardOpenAddressTitle => 'Megnyitás másik alkalmazással?';
  @override
  String get whiteboardOpenAddressBody =>
      'Ez a cím nem weboldal. Egy másik alkalmazás nyitja meg:';
  @override
  String get whiteboardConnectPrompt => 'Koppints a kártyára, amelyhez vezet';
  @override
  String get whiteboardAddCard => 'Hozzáadás';
  @override
  String get whiteboardGroupName => 'A csoport neve';
  @override
  String get whiteboardArrowLabel => 'A nyíl felirata';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Nyíl: „$from” → „$to”';
  @override
  String get whiteboardArrowHeadStart => 'Nyílhegy az elején';
  @override
  String get whiteboardArrowHeadEnd => 'Nyílhegy a végén';
  @override
  String get whiteboardConnect => 'Összekötés';
  @override
  String whiteboardConnectFrom(String name) => 'Innen: „$name”';
  @override
  String get whiteboardBringToFront => 'Előtérbe hozás';
  @override
  String get whiteboardSendToBack => 'Háttérbe küldés';
  @override
  String get whiteboardTurnIntoNote => 'Jegyzetté alakítás';
  @override
  String get whiteboardCopyCards => 'Kártyák másolása';
  @override
  String get whiteboardPaste => 'Beillesztés';
  @override
  String get whiteboardColorCyan => 'Cián';
  @override
  String get whiteboardChooseText => 'Szöveg kiválasztása';
  @override
  String whiteboardTextsTwice(int count) =>
      'Kétszer megőrzött szövegek: $count';
  @override
  String whiteboardChosen(int count) => 'Kijelölve: $count';
  @override
  String get whiteboardFirstText => 'Első szöveg';
  @override
  String get whiteboardSecondText => 'Második szöveg';
  @override
  String get whiteboardMergedAlready => 'Már egyesítve';
  @override
  String get whiteboardFromElsewhere => 'Máshonnan';
  @override
  String get whiteboardExportPdf => 'Exportálás PDF-be';
  @override
  String get whiteboardZoomTo100 => 'Nagyítás 100%-ra';
  @override
  String get whiteboardNameNewNote => 'A jegyzet neve';
  @override
  String get whiteboardWebAddress => 'Az oldal címe';
  @override
  String get whiteboardSelectionLabel => 'Kijelölt elemek';
  @override
  String get kanbanColumnTodo => 'Teendő';
  @override
  String get kanbanColumnDoing => 'Folyamatban';
  @override
  String get kanbanColumnDone => 'Kész';
  @override
  String get showKanbanTooltip => 'Tábla megjelenítése';
  @override
  String get kanbanAddCard => 'Kártya hozzáadása';
  @override
  String get kanbanAddColumn => 'Oszlop hozzáadása';
  @override
  String get kanbanCardHint => 'A kártya címe';
  @override
  String get kanbanColumnHint => 'Az oszlop neve';
  @override
  String get kanbanCardActions => 'Kártyaműveletek';
  @override
  String get kanbanColumnActions => 'Oszlopműveletek';
  @override
  String get kanbanDeleteColumn => 'Oszlop törlése';
  @override
  String get kanbanMoveLeft => 'Mozgatás balra';
  @override
  String get kanbanMoveRight => 'Mozgatás jobbra';
  @override
  String get kanbanMoveUp => 'Mozgatás felfelé';
  @override
  String get kanbanMoveDown => 'Mozgatás lefelé';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kártya: $position/$total, oszlop: $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Áthelyezve ide: $column, pozíció: $position/$total';
  @override
  String get kanbanMoveTo => 'Áthelyezés ide…';
  @override
  String get kanbanLongPressHint => 'Tartsa nyomva a kártyát az áthelyezéshez';
  @override
  String get kanbanEmptyColumn => 'Nincs kártya ebben az oszlopban';
  @override
  String get kanbanEditCard => 'Kártya szerkesztése';
  @override
  String get kanbanSetLimit => 'Kártyakorlát beállítása…';
  @override
  String get kanbanClearLimit => 'Korlát eltávolítása';
  @override
  String get kanbanLimitHint => 'Legfeljebb ennyi kártya az oszlopban';
  @override
  String get kanbanCollapseColumn => 'Oszlop összecsukása';
  @override
  String get kanbanExpandColumn => 'Oszlop kibontása';
  @override
  String get kanbanUnsorted => 'Oszlop nélkül';
  @override
  String get kanbanQueryNoColumns =>
      'Adj hozzá egy columns: listát a frontmatterhez a tábla oszlopainak '
      'megadásához.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Egyik jegyzetnek sincs még #$tag címkéje';
  @override
  String taskLinkOpenTooltip(String path) => '$path megnyitása';
  @override
  String get tasksForNoteTitle => 'A jegyzet feladatai';
  @override
  String get tasksForNoteEmpty => 'Egy feladat sem hivatkozik erre a jegyzetre';
  @override
  String get tasksForNoteNew => 'Új feladat';
  @override
  String get tasksForNoteNewHere => 'Új feladat ehhez a jegyzethez';
  @override
  String get moveToTasks => 'Áthelyezés a feladatok közé';
  @override
  String get moveToTasksConfirm => 'Áthelyezés';
  @override
  String get movedToTasksOne => 'Áthelyezve a feladatok közé';
  @override
  String movedToTasks(int n) => '$n áthelyezve a feladatok közé';
  @override
  String get moveToTasksHasSubItems =>
      'Vannak alelemei — előbb azokat helyezze át';
  @override
  String get moveToTasksNeedsItem =>
      'Tegye a kurzort egy jelölőnégyzetes elemre';
  @override
  String get moveToTasksSubtitle =>
      'A jelölőnégyzetes elemeket feladattá alakítja, és kiveszi a jegyzetből';
  @override
  String get todoBlockTitle => 'Feladatok';
  @override
  String get todoBlockLinkedHere => 'ide kapcsolt';
  @override
  String todoBlockLinkedTo(String note) => '$note jegyzethez kapcsolt';
  @override
  String todoBlockProject(String name) => '$name projekt';
  @override
  String todoBlockContext(String name) => '$name környezet';
  @override
  String todoBlockTag(String name) => '$name címke';
  @override
  String viewNot(String what) => 'nem $what';
  @override
  String viewWith(String what) => '„$what” mezővel';
  @override
  String viewWithout(String what) => '„$what” mező nélkül';
  @override
  String get todoBlockDueOverdue => 'lejárt';
  @override
  String get todoBlockDueToday => 'ma esedékes';
  @override
  String todoBlockDueWithin(int days) => 'esedékes $days napon belül';
  @override
  String todoBlockDueOn(String date) => 'esedékes: $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'esedékes: $from – $to';
  @override
  String todoBlockPriority(String range) => 'prioritás: $range';
  @override
  String get todoBlockDoneOnly => 'kész';
  @override
  String get todoBlockOpenAndDone => 'nyitott és kész';
  @override
  String get todoBlockSortPriority => 'prioritás szerint';
  @override
  String get todoBlockSortFile => 'a fájl sorrendjében';
  @override
  String todoBlockUnknownKey(String key) => 'Ismeretlen kulcs: $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Ismeretlen kulcs: $key — erre gondolt: $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'A(z) “$value” nem olvasható a(z) $key kulcshoz. Várható: $expected';
  @override
  String todoBlockMissingValue(String key) => 'A(z) $key kulcshoz érték kell';
  @override
  String get todoBlockNoColon => 'Várható: “kulcs: érték”';
  @override
  String todoBlockRepeatedKey(String key) => 'A(z) $key kétszer szerepel';
  @override
  String todoBlockLine(int n) => 'A blokk $n. sora';
  @override
  String todoBlockNoNote(String name) => 'Egy jegyzet sem egyezik: $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Több jegyzet is egyezik: $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'naponta' : '$n naponta';
  @override
  String recurWeeks(int n) => n == 1 ? 'hetente' : '$n hetente';
  @override
  String recurMonths(int n) => n == 1 ? 'havonta' : '$n havonta';
  @override
  String recurYears(int n) => n == 1 ? 'évente' : '$n évente';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'munkanaponta' : '$n munkanaponta';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'utolsó'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, a határidőtől';
  @override
  String get todoRepeat => 'Ismétlés';
  @override
  String get todoRepeatNever => 'Soha';
  @override
  String get todoRepeatCustom => 'Egyéni…';
  @override
  String get recurEvery => 'Minden';
  @override
  String get recurUnitDays => 'Napok';
  @override
  String get recurUnitWeeks => 'Hetek';
  @override
  String get recurUnitMonths => 'Hónapok';
  @override
  String get recurUnitYears => 'Évek';
  @override
  String get recurFromDueDate => 'A határidőtől';
  @override
  String get recurFromCompletion => 'A teljesítéstől';

  @override
  String get settingsSectionDictionaries => 'Szótárak';

  @override
  String get dictionariesIntro =>
      'A jelentéseket az ezen az eszközön tárolt szótárakban keresi, '
      'nyelvenként egyben. A keresés sosem megy az internetre.';

  @override
  String get dictionariesInstalled => 'Telepítve';

  @override
  String get dictionariesDownload => 'Szótár letöltése';

  @override
  String get dictionariesSearchHint => 'Nyelv keresése';

  @override
  String get dictionariesNoneInstalled => 'Még nincs telepített szótár.';

  @override
  String get dictionariesUnavailable => 'Még nincs letölthető szótár.';

  @override
  String get dictionariesNoMatch => 'Egy nyelv sem felel meg a keresésnek.';

  @override
  String get dictionariesAllInstalled =>
      'Minden elérhető szótár telepítve van.';

  @override
  String dictionaryDefinitions(String language) => 'Meghatározások: $language';

  @override
  String dictionaryServes(String languages) => 'Ehhez: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Törlöd a(z) $language szótárt?';

  @override
  String dictionaryDeleteBody(String size) =>
      '$size szabadul fel. Később újra letöltheted.';

  @override
  String get dictionaryUnpacking => 'Kicsomagolás…';

  @override
  String dictionaryIndexing(int percent) => 'Index építése… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Nem használható: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'A(z) $language szótár törlése nem sikerült: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'A PDF nyelve';

  @override
  String get dictionaryPdfLanguageNote =>
      'A PDF nem árulja el a nyelvét, ezért a könyvtár első helyesírási '
      'nyelvét használja, amíg a jelentés panelen meg nem változtatod. A '
      'választás megmarad az adott fájlhoz.';

  @override
  String get dictionaryNotice =>
      'A szótárak az alkalmazás adatmappájában vannak, nem a könyvtárban: '
      'nem szinkronizálódnak, és nem jegyzetek. A szótár indexe magától '
      'újraépül, ha törlik.';

  @override
  String get dictionaryLicense =>
      'A szövegek a Wiktionaryből származnak, CC BY-SA 4.0 és GFDL, a '
      'wiktextract nyerte ki őket.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Az indexet nem sikerült felépíteni: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Jelentés';

  @override
  String get lookUpSelectWord =>
      'Jelöljön ki egy szót a jelentésének megtekintéséhez';

  @override
  String get lookUpCopy => 'Definíció másolása';

  @override
  String get lookUpAnnotate => 'Jegyzet a definícióval';

  @override
  String get lookUpLanguageTitle => 'Keresés ebben:';

  @override
  String get lookUpBack => 'Vissza az előző kereséshez';

  @override
  String lookUpFromForm(String form) => 'Ebből: „$form”';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Ebből: „$form”, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '„$lemma” alakja: $tags';

  @override
  String lookUpFormOfPlain(String lemma) => '„$lemma” egy alakja';

  @override
  String get lookUpForms => 'Alakok';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Írják így is: „$spelling”';

  @override
  String get lookUpDefinitionEnglish => 'Meghatározás angolul';

  @override
  String get lookUpDidYouMean => 'Erre gondoltál';

  @override
  String get lookUpNearby => 'Közeli szócikkek';

  @override
  String lookUpNoDefinition(String language) => '$language · nincs definíció';

  @override
  String lookUpNotFound(String language) =>
      'A(z) $language szótárban nincs szócikk ehhez, és olyan alak sincs, '
      'amelyből levezethető lenne.';

  @override
  String lookUpNoPack(String language) =>
      'Ezen az eszközön nincs $language szótár.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      '$language letöltése · $size';

  @override
  String get lookUpOrChangeLanguage => 'vagy másik nyelv választása';

  @override
  String lookUpNoPackOffered(String language) =>
      'Még nem tölthető le $language szótár.';

  @override
  String lookUpUnavailable(String language) =>
      'A(z) $language szótár nem használható.';

  @override
  String get lookUpOpenSettings => 'Szótárak megnyitása a beállításokban';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'főnév',
    'name': 'tulajdonnév',
    'verb': 'ige',
    'adj': 'melléknév',
    'adv': 'határozószó',
    'pron': 'névmás',
    'det': 'determináns',
    'prep': 'elöljárószó',
    'postp': 'névutó',
    'conj': 'kötőszó',
    'intj': 'indulatszó',
    'num': 'számnév',
    'article': 'névelő',
    'particle': 'partikula',
    'prefix': 'előtag',
    'suffix': 'toldalék',
    'phrase': 'kifejezés',
    'proverb': 'közmondás',
    'abbrev': 'rövidítés',
    'contraction': 'összevonás',
    'masculine': 'hímnem',
    'feminine': 'nőnem',
    'neuter': 'semleges nem',
    'common': 'közös nem',
    'singular': 'egyes szám',
    'plural': 'többes szám',
    'dual': 'kettes szám',
    'first-person': 'első személy',
    'second-person': 'második személy',
    'third-person': 'harmadik személy',
    'present': 'jelen idő',
    'past': 'múlt idő',
    'future': 'jövő idő',
    'imperfect': 'imperfektum',
    'preterite': 'preteritum',
    'participle': 'igenév',
    'infinitive': 'főnévi igenév',
    'gerund': 'határozói igenév',
    'indicative': 'kijelentő mód',
    'subjunctive': 'kötőmód',
    'conditional': 'feltételes mód',
    'imperative': 'felszólító mód',
    'comparative': 'középfok',
    'superlative': 'felsőfok',
    'diminutive': 'kicsinyítő alak',
    'nominative': 'alanyeset',
    'accusative': 'tárgyeset',
    'genitive': 'birtokos eset',
    'dative': 'részes eset',
    'definite': 'határozott',
    'indefinite': 'határozatlan',
    'active': 'cselekvő',
    'passive': 'szenvedő',
    'alternative': 'alternatív alak',
  };

  @override
  String get shortcutReaderSection => 'Könyvek és PDF-ek olvasása';

  @override
  String get diagramBuilderTitleFlowchart => 'Új folyamatábra';
  @override
  String get diagramBuilderTitleSequence => 'Új szekvenciadiagram';
  @override
  String get diagramBuilderTitlePie => 'Új kördiagram';
  @override
  String get diagramBuilderTitleMindMap => 'Új elmetérkép';
  @override
  String get diagramBuilderEditTitleMindMap => 'Elmetérkép szerkesztése';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Elmetérkép. Témák: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Téma hozzáadása ez alá';
  @override
  String get diagramBuilderAddTopicBeside => 'Téma hozzáadása emellé';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Törlöd ezt a témát?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'A törlés az alatta lévő témákat is törli: $count.';
  @override
  String get diagramBuilderShapePlain => 'Körvonal nélkül';
  @override
  String get diagramBuilderShapeCloud => 'Felhő';
  @override
  String get diagramBuilderShapeBang => 'Robbanás';
  @override
  String get diagramBuilderTitleGantt => 'Új Gantt-diagram';
  @override
  String get diagramBuilderEditTitleGantt => 'Gantt-diagram szerkesztése';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt-diagram. Feladatok: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Adj hozzá egy feladatot a diagram megtekintéséhez.';
  @override
  String get diagramBuilderAddTask => 'Feladat';
  @override
  String get diagramBuilderAddTaskAfter => 'Feladat hozzáadása ez után';
  @override
  String get diagramBuilderTaskStarts => 'Kezdődik';
  @override
  String get diagramBuilderTaskEnds => 'Véget ér';
  @override
  String get diagramBuilderTaskPrevious => 'Amikor az előző véget ér';
  @override
  String get diagramBuilderTaskOnDate => 'Adott napon';
  @override
  String diagramBuilderTaskUntil(String name) => 'Eddig a kezdetig: $name';
  @override
  String get diagramBuilderTaskLasts => 'Időtartam';
  @override
  String get diagramBuilderTaskHours => 'Óra';
  @override
  String get diagramBuilderTaskMinutes => 'Perc';
  @override
  String diagramBuilderTaskDateInvalid(String format) => 'Így írd: $format';
  @override
  String get diagramBuilderTaskProgress => 'Haladás';
  @override
  String get diagramBuilderTaskPlanned => 'Tervezett';
  @override
  String get diagramBuilderTaskActive => 'Folyamatban';
  @override
  String get diagramBuilderTaskDone => 'Kész';
  @override
  String get diagramBuilderTaskCritical => 'Kritikus';
  @override
  String get diagramBuilderTaskMilestone => 'Mérföldkő';
  @override
  String get diagramBuilderDaysOff => 'Szabadnapok';
  @override
  String get diagramBuilderDayOff => 'Dátum';
  @override
  String get diagramBuilderAxisFormat => 'Dátumok a tengelyen';
  @override
  String get diagramBuilderTitleTimeline => 'Új idővonal';
  @override
  String get diagramBuilderEditTitleTimeline => 'Idővonal szerkesztése';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Idővonal. Időszakok: $periods. Események: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Adj hozzá egy időszakot az idővonal megtekintéséhez.';
  @override
  String get diagramBuilderAddPeriod => 'Időszak';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Törlöd ezt az időszakot?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'A törlés az eseményeit is törli: $count.';
  @override
  String get diagramBuilderTitleState => 'Új állapotdiagram';
  @override
  String get diagramBuilderEditTitleState => 'Állapotdiagram szerkesztése';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Állapotdiagram. Állapotok: $states. Nyilak: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Adj hozzá egy állapotot a diagram megtekintéséhez.';
  @override
  String diagramBuilderStatesTab(int count) => 'Állapotok $count';
  @override
  String get diagramBuilderAddState => 'Állapot';
  @override
  String get diagramBuilderAddStateAfter => 'Állapot hozzáadása ez után';
  @override
  String get diagramBuilderAddStateBeside => 'Állapot hozzáadása emellé';
  @override
  String get diagramBuilderShapeStart => 'Kezdet';
  @override
  String get diagramBuilderShapeEnd => 'Vég';
  @override
  String get diagramBuilderShapeFork => 'Elágazás vagy egyesülés';
  @override
  String get diagramBuilderNoStates =>
      'Még nincs állapot. Adj hozzá egyet lent.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Még nincs nyíl. Köss össze két állapotot a Nyíl gombbal.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Törlöd ezt az állapotot?';
  @override
  String diagramBuilderGroupStates(int count) => 'Állapotok benne: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Még nincs csoport. A csoport olyan állapot, amely másokat tartalmaz.';
  @override
  String diagramBuilderNoteOn(String name) => 'Megjegyzés ehhez: $name';
  @override
  String get diagramBuilderClose => 'Bezárás';
  @override
  String get diagramBuilderInsert => 'Beszúrás';
  @override
  String get diagramBuilderDiscardTitle => 'Elveted ezt a diagramot?';
  @override
  String get diagramBuilderDiscardBody =>
      'Amit itt készítettél, az még nincs a jegyzetben.';
  @override
  String get diagramBuilderDiscard => 'Elvetés';
  @override
  String get diagramBuilderKeepEditing => 'Szerkesztés folytatása';
  @override
  String get diagramBuilderPreviewCaption =>
      'A Niman rajzolta, úgy, ahogy a jegyzetben megjelenik';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-szöveg';
  @override
  String get diagramBuilderFit => 'Igazítás a nézethez';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Folyamatábra. Lépések: $steps. Nyilak: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Szekvenciadiagram. Résztvevők: $participants. Üzenetek és megjegyzések: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Kördiagram. Szeletek: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Adj hozzá egy lépést a folyamatábra megtekintéséhez.';
  @override
  String get diagramBuilderEmptySequence =>
      'Adj hozzá egy résztvevőt a diagram megtekintéséhez.';
  @override
  String get diagramBuilderEmptyPie =>
      'Adj hozzá egy nullánál nagyobb értékű szeletet a kördiagram '
      'megtekintéséhez.';
  @override
  String get diagramBuilderCannotDraw => 'Ez még nem rajzolható meg.';
  @override
  String get diagramBuilderMore => 'További műveletek';
  @override
  String get diagramBuilderDragHandle => 'Húzd az átrendezéshez';
  @override
  String get diagramBuilderLabel => 'Címke';
  @override
  String get diagramBuilderText => 'Szöveg';
  @override
  String get diagramBuilderFrom => 'Honnan';
  @override
  String get diagramBuilderTo => 'Hová';
  @override
  String get diagramBuilderTitle => 'Cím';
  @override
  String get diagramBuilderShowValues => 'Értékek megjelenítése';
  @override
  String get diagramBuilderSlices => 'Szeletek';
  @override
  String diagramBuilderTotal(String total) => 'Összesen $total';
  @override
  String get diagramBuilderAddSlice => 'Szelet';
  @override
  String get diagramBuilderValue => 'Érték';
  @override
  String get diagramBuilderValueDown => 'Érték csökkentése';
  @override
  String get diagramBuilderValueUp => 'Érték növelése';
  @override
  String get diagramBuilderValueInvalid =>
      'Adj meg egy nullánál nagyobb számot';
  @override
  String get diagramBuilderDirection => 'Irány';
  @override
  String get diagramBuilderDirectionDown => 'Le';
  @override
  String get diagramBuilderDirectionRight => 'Jobbra';
  @override
  String get diagramBuilderDirectionUp => 'Fel';
  @override
  String get diagramBuilderDirectionLeft => 'Balra';
  @override
  String diagramBuilderStepsTab(int count) => 'Lépések $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Nyilak $count';
  @override
  String get diagramBuilderAddStep => 'Lépés';
  @override
  String get diagramBuilderAddChoice => 'Döntés';
  @override
  String get diagramBuilderAddArrow => 'Nyíl';
  @override
  String get diagramBuilderShape => 'Alak';
  @override
  String get diagramBuilderShapeBox => 'Doboz';
  @override
  String get diagramBuilderShapeRounded => 'Lekerekített doboz';
  @override
  String get diagramBuilderShapePill => 'Kapszula';
  @override
  String get diagramBuilderShapeChoice => 'Döntés';
  @override
  String get diagramBuilderShapeCircle => 'Kör';
  @override
  String get diagramBuilderNoSteps => 'Még nincs lépés. Adj hozzá egyet alul.';
  @override
  String get diagramBuilderNoArrows =>
      'Még nincs nyíl. Köss össze két lépést a Nyíl gombbal.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Törlöd ezt a lépést?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'A törlés a hozzá csatlakozó nyilakat is törli: $arrows.';
  @override
  String get diagramBuilderEdit => 'Szerkesztés';
  @override
  String get diagramBuilderNewArrow => 'Új nyíl';
  @override
  String get diagramBuilderEditArrow => 'Nyíl szerkesztése';
  @override
  String get diagramBuilderSwap => 'Honnan és hová cseréje';
  @override
  String get diagramBuilderLine => 'Vonal';
  @override
  String get diagramBuilderLineSolid => 'Folytonos';
  @override
  String get diagramBuilderLineDotted => 'Pontozott';
  @override
  String get diagramBuilderLineThick => 'Vastag';
  @override
  String get diagramBuilderLineHidden => 'Rejtett';
  @override
  String get diagramBuilderEnds => 'Végek';
  @override
  String get diagramBuilderEndsArrow => 'Nyíl';
  @override
  String get diagramBuilderEndsBoth => 'Mindkét irányba';
  @override
  String get diagramBuilderEndsNone => 'Nincs';
  @override
  String get diagramBuilderEndsCircle => 'Kör';
  @override
  String get diagramBuilderEndsCross => 'Kereszt';
  @override
  String get diagramBuilderArrowAdd => 'Nyíl hozzáadása';
  @override
  String get diagramBuilderArrowSave => 'Mentés';
  @override
  String get diagramBuilderAddAfter => 'Lépés hozzáadása ez után';
  @override
  String get diagramBuilderAddBeside => 'Lépés hozzáadása ez mellé';

  @override
  String get diagramBuilderDrawingTab => 'Rajz';

  @override
  String get diagramBuilderListTab => 'Lista';

  @override
  String get diagramBuilderDragToConnect => 'Húzza az összekötéshez';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Résztvevő hozzáadása ez után';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dupla kör';
  @override
  String get diagramBuilderShapeSubroutine => 'Alfolyamat';
  @override
  String get diagramBuilderShapeDatabase => 'Adatbázis';
  @override
  String get diagramBuilderShapeHexagon => 'Hatszög';
  @override
  String get diagramBuilderShapeFlag => 'Zászló';
  @override
  String get diagramBuilderShapeParallelogram => 'Jobbra dőlő paralelogramma';
  @override
  String get diagramBuilderShapeParallelogramAlt => 'Balra dőlő paralelogramma';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapéz';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Fordított trapéz';
  @override
  String get diagramBuilderColour => 'Szín';
  @override
  String get diagramBuilderColourNone => 'Nincs';
  @override
  String get diagramBuilderColourGrey => 'Szürke';
  @override
  String get diagramBuilderColourRed => 'Piros';
  @override
  String get diagramBuilderColourOrange => 'Narancssárga';
  @override
  String get diagramBuilderColourYellow => 'Sárga';
  @override
  String get diagramBuilderColourGreen => 'Zöld';
  @override
  String get diagramBuilderColourTeal => 'Kékeszöld';
  @override
  String get diagramBuilderColourBlue => 'Kék';
  @override
  String get diagramBuilderColourPurple => 'Lila';
  @override
  String get diagramBuilderColourOther => 'Más…';
  @override
  String get diagramBuilderColourCustom => 'Egyéni';
  @override
  String diagramBuilderColourClass(String name) => 'Osztály: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Csoportok $count';
  @override
  String get diagramBuilderGroup => 'Csoport';
  @override
  String get diagramBuilderGroupNone => 'Nincs csoport';
  @override
  String get diagramBuilderGroupNew => 'Új csoport';
  @override
  String diagramBuilderGroupSteps(int count) => 'Lépések benne: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Még nincs csoport. A csoport egy címmel ellátott keret néhány lépés '
      'körül.';
  @override
  String get diagramBuilderDirectionAsChart => 'Mint a diagramé';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Eltávolítod ezt a csoportot?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'A tartalma megmarad. A csoporthoz csatlakozó nyilak is törlődnek: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Törölsz néhány nyilat?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Egy nyíl nem érinthet üres csoportot, és nem köthet össze csoportot '
      'azzal, ami benne van. Törlendő nyilak: $arrows.';
  @override
  String get diagramBuilderKept => 'Változatlanul megtartva';
  @override
  String diagramBuilderKeptAfter(String name) => 'Ez után: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Az elején';
  @override
  String get diagramBuilderBlock => 'Blokk';
  @override
  String get diagramBuilderBlockAlt => 'Alternatívák';
  @override
  String get diagramBuilderBlockOpt => 'Nem kötelező';
  @override
  String get diagramBuilderBlockLoop => 'Ciklus';
  @override
  String get diagramBuilderBlockPar => 'Párhuzamosan';
  @override
  String get diagramBuilderBlockCritical => 'Kritikus';
  @override
  String get diagramBuilderBlockBreak => 'Megszakítás';
  @override
  String get diagramBuilderBlockRect => 'Színezett háttér';
  @override
  String get diagramBuilderBlockSection => 'Szakasz';
  @override
  String get diagramBuilderBlockAddSection => 'Szakasz hozzáadása';
  @override
  String diagramBuilderBlockEnd(String block) => 'Blokk vége: $block';
  @override
  String get diagramBuilderBlockWrap => 'Blokkba helyezés';
  @override
  String get diagramBuilderActivationStart => 'Aktívvá válik';
  @override
  String get diagramBuilderActivationEnd => 'Már nem aktív';
  @override
  String get diagramBuilderActivity => 'Aktivitás';
  @override
  String get diagramBuilderActivityNone => 'Nincs változás';
  @override
  String get diagramBuilderActivityReceiver => 'A címzett aktívvá válik';
  @override
  String get diagramBuilderActivitySender => 'A feladó már nem aktív';
  @override
  String get diagramBuilderActivityStray =>
      'Itt nem volt aktív, ezért más Mermaid-alkalmazások elutasítják ezt a '
      'diagramot.';
  @override
  String get diagramBuilderNumbering => 'Üzenetek számozása';
  @override
  String get diagramBuilderNumberingOn => 'Innentől látható';
  @override
  String get diagramBuilderNumberingOff => 'Innentől rejtett';
  @override
  String get diagramBuilderNumberingStart => 'Első szám';
  @override
  String get diagramBuilderNumberingStep => 'Növelés';
  @override
  String get diagramBuilderBox => 'Keret';
  @override
  String get diagramBuilderBoxNone => 'Nincs keret';
  @override
  String get diagramBuilderBoxNew => 'Új keret';
  @override
  String get diagramBuilderParticipants => 'Kik vesznek részt';
  @override
  String get diagramBuilderParticipant => 'Résztvevő';
  @override
  String get diagramBuilderActor => 'Szereplő';
  @override
  String get diagramBuilderName => 'Név';
  @override
  String get diagramBuilderMoveLeft => 'Mozgatás balra';
  @override
  String get diagramBuilderMoveRight => 'Mozgatás jobbra';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Eltávolítod ezt a résztvevőt?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Az eltávolítás a hozzá tartozó üzeneteket és megjegyzéseket is '
      'eltávolítja: $count.';
  @override
  String get diagramBuilderRemove => 'Eltávolítás';
  @override
  String get diagramBuilderMessages => 'Üzenetek sorrendben';
  @override
  String get diagramBuilderNoMessages => 'Még nincs üzenet.';
  @override
  String get diagramBuilderAddMessage => 'Üzenet';
  @override
  String get diagramBuilderAddNote => 'Megjegyzés';
  @override
  String get diagramBuilderReply => 'Válasz';
  @override
  String get diagramBuilderMessageKind => 'Nyíl stílusa';
  @override
  String get diagramBuilderMsgRequest => 'Kérés';
  @override
  String get diagramBuilderMsgLine => 'Vonal';
  @override
  String get diagramBuilderMsgDashedLine => 'Szaggatott vonal';
  @override
  String get diagramBuilderMsgCross => 'Kereszt';
  @override
  String get diagramBuilderMsgDashedCross => 'Szaggatott kereszt';
  @override
  String get diagramBuilderMsgAsync => 'Aszinkron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Szaggatott aszinkron';
  @override
  String get diagramBuilderNotePlacement => 'Hol';
  @override
  String get diagramBuilderNoteLeft => 'Balra';
  @override
  String get diagramBuilderNoteRight => 'Jobbra';
  @override
  String get diagramBuilderNoteOver => 'Felett';
  @override
  String get diagramBuilderNoteAcross => 'Eddig';
  @override
  String get diagramBuilderNoteAcrossNone => 'Csak egy';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Folyamatábra szerkesztése';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Szekvenciadiagram szerkesztése';
  @override
  String get diagramBuilderEditTitlePie => 'Kördiagram szerkesztése';
  @override
  String get diagramBuilderSave => 'Mentés';
  @override
  String get diagramEdit => 'Diagram szerkesztése';
  @override
  String get diagramEditAsText => 'Szerkesztés szövegként';
  @override
  String get diagramSaveImage => 'Mentés képként';
  @override
  String get diagramRefusedTitle => 'Ez a diagram itt nem szerkeszthető';
  @override
  String diagramRefusedLine(int line, String reason) => '$line. sor: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Ez a diagram túl sok sort tartalmaz ahhoz, hogy kényelmesen lehessen '
      'itt szerkeszteni. Szerkeszd szövegként.';
  @override
  String get diagramRefusedNested =>
      'Ez a diagram idézetben vagy listában van, ahová a szerkesztő nem ér el. '
      'Szerkeszd szövegként.';
  @override
  String get diagramChangedTitle => 'A diagram megváltozott';
  @override
  String get diagramChangedBody =>
      'A jegyzetben lévő diagram nem az, amelyet megnyitottál: időközben '
      'módosították. A mentés felülírná ezt a módosítást.';
  @override
  String get diagramChangedAddBelow => 'Hozzáadás alá új diagramként';
  @override
  String get diagramIssueComment =>
      'Megjegyzést tartalmaz (%% jellel kezdődő sor).';
  @override
  String get diagramIssueDirective => '%%{ }%% direktívát tartalmaz.';
  @override
  String get diagramIssueFrontMatter => 'Fejlécblokkot tartalmaz (---).';
  @override
  String get diagramIssueStyling =>
      'Olyan stílussort tartalmaz, amelyet a szerkesztő nem tud ahhoz kötni, '
      'amit formáz (class vagy linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Olyan subgraph van benne, amelyet a szerkesztő nem tud megtartani: már '
      'használt nevű, üres, amelyhez nyíl vezet, vagy irány minden '
      'subgraph-on kívül.';
  @override
  String get diagramIssueBlock =>
      'Olyan else, and, option vagy end van benne, amely nem illik a '
      'blokkjához.';
  @override
  String get diagramIssueGroup =>
      'Olyan box van benne, amely üres, vagy amelyben nem csak egymás '
      'melletti résztvevők vannak.';
  @override
  String get diagramIssueLifeline =>
      'Egy résztvevő menet közben jön létre vagy szűnik meg (create vagy '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Akadálymentesítési szöveget tartalmaz, amelyet a szerkesztő nem őriz '
      'meg.';
  @override
  String get diagramIssueEdge =>
      'Egy nyíl olyan stílusban van megírva, amelyet a szerkesztő nem kínál.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Valami kétszer van definiálva, két különböző módon.';
  @override
  String get diagramIssueMessageArrow =>
      'Egy üzenet olyan nyilat használ, amelyet a szerkesztő nem kínál.';
  @override
  String get diagramIssueNotePlacement =>
      'Egy megjegyzés olyan módon áll a résztvevőknél, amelyet a szerkesztő '
      'nem kínál.';
  @override
  String get diagramIssueIdentifier =>
      'Egy azonosítót nem lehet úgy megtartani, ahogy van.';
  @override
  String get diagramIssueValue => 'Egy szelet értéke nem nagyobb nullánál.';
  @override
  String get diagramIssueUnknownStatement =>
      'A szerkesztő nem ismeri ezt az utasítást.';
  @override
  String get diagramIssueSyntaxError =>
      'A Mermaid nem tudja elolvasni ezt a sort.';
  @override
  String get diagramIssueWrongKind => 'Ehhez a diagramfajtához nincs űrlap.';
  @override
  String get diagramIssueNotEquivalent =>
      'A szerkesztő nem tudta pontosan úgy visszaírni ezt a diagramot, ahogy '
      'ki van rajzolva.';
  @override
  String get commandNeedDiagramAtCaret =>
      'A kurzor kördiagramban, folyamatábrában vagy szekvenciadiagramban '
      'szükséges';
  @override
  String get commandNeedReadsAloud =>
      'Olyan eszköz kell hozzá, amely fel tud olvasni';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      '$page. oldal / $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      '$first–$last. oldal / $pages · $percent%';
  @override
  String get comicLookTitle => 'Képregények megjelenése';
  @override
  String get comicMoreTooltip => 'Továbbiak ehhez a képregényhez';
  @override
  String get comicProgressHint =>
      'Koppintson vagy húzza, hogy egy oldalra ugorjon';
  @override
  String get comicAppliesTo => 'Erre vonatkozik';
  @override
  String get comicScopeThis => 'Ez a képregény';
  @override
  String get comicScopeLibrary => 'A könyvtár összes képregénye';
  @override
  String get comicScopeDevice => 'Az összes kívülről megnyitott képregény';
  @override
  String comicScopeThisHint(String name) =>
      '$name: ezek a beállítások csak itt érvényesek.';
  @override
  String get comicScopeLibraryHint =>
      'A könyvtár minden képregényének kiindulópontja.';
  @override
  String get comicScopeDeviceHint =>
      'A könyvtáron kívülről megnyitott minden képregény kiindulópontja ezen '
      'az eszközön.';
  @override
  String get comicModeTitle => 'Olvasás';
  @override
  String get comicModePages => 'Egyszerre egy oldal';
  @override
  String get comicModeStream => 'Folyamatos görgetés';
  @override
  String get comicWidthTitle => 'Az oldalak szélessége';
  @override
  String get comicWidthAutomatic => 'Automatikus';
  @override
  String get comicWidthCustom => 'Egyéni';
  @override
  String get comicWidthWindow => 'Teljes ablak';
  @override
  String get comicWidthHint => 'Keskenyebb képernyőt az oldalak kitöltik.';
  @override
  String get comicAxisTitle => 'Lapozás';
  @override
  String get comicAxisHorizontal => 'Vízszintesen';
  @override
  String get comicAxisVertical => 'Függőlegesen';
  @override
  String get comicDirectionTitle => 'Irány';
  @override
  String get comicDirectionLtr => 'Balról jobbra';
  @override
  String get comicDirectionRtl => 'Jobbról balra';
  @override
  String get comicSpreadsTitle => 'Kétoldalas nézet';
  @override
  String get comicSpreadsNever => 'Soha';
  @override
  String get comicSpreadsWide => 'Széles képernyőn';
  @override
  String get comicSpreadsAlways => 'Mindig';
  @override
  String get comicCoverAloneTitle => 'A borító egyedül';
  @override
  String get comicCoverAloneHint =>
      'Egy oldallal eltolja a párokat, ha a dupla oldalak nem illeszkednek.';
  @override
  String get comicRecognisedManga => 'A ComicInfo alapján mangaként felismerve';
  @override
  String get comicRecognisedWebtoon => 'Webtoonként felismerve';
  @override
  String get comicRecognisedStrips => 'Oldalai hosszú csíkok';
  @override
  String get comicUseLibraryLook => 'A könyvtár megjelenésének használata';
  @override
  String get comicUseDeviceLook =>
      'A kívülről megnyitott képregények megjelenésének használata';
  @override
  String get comicLookSubtitle => 'Oldalak vagy görgetés, irány, téma';
  @override
  String comicPageLabel(int page) => '$page. oldal';
  @override
  String get comicCopyAreaLink => 'Hivatkozás másolása erre a területre';
  @override
  String get annotationPictureHint =>
      'A kép a jegyzetbe kerül, a mellékletmappába '
      'mentve, az ide visszavezető hivatkozással.';
  @override
  String get annotationPictureFailed =>
      'Ehhez a kommenthez nem sikerült képet készíteni.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalógusok';
  @override
  String get shelfYourLibrary => 'a könyvtárad';
  @override
  String get featureOffCatalogs => 'Ki: csak a könyvtár saját könyvei';
  @override
  String get shelfAddCatalog => 'Katalógus hozzáadása';
  @override
  String get shelfNoCatalogs =>
      'Még nincs katalógus. Adj hozzá egyet, hogy böngészhesd a könyveit.';
  @override
  String get catalogEdit => 'Szerkesztés';
  @override
  String get catalogEditTitle => 'Katalógus szerkesztése';
  @override
  String get catalogRemove => 'Eltávolítás';
  @override
  String catalogRemoveTitle(String name) => 'Eltávolítod: „$name”?';
  @override
  String get catalogRemoveBody =>
      'A katalógus minden eszközön kikerül a könyvtárból, a jelszava pedig '
      'erről az eszközről. A már letöltött könyvek megmaradnak.';
  @override
  String get catalogAddressLabel => 'A katalógus címe';
  @override
  String get catalogName => 'Név';
  @override
  String get catalogPasswordNote =>
      'A jelszó ezen az eszközön marad, a rendszer biztonságos tárolójában. A '
      'katalógus neve, címe és felhasználója a könyvtárral utazik: a többi '
      'eszköz csak a jelszót kéri.';
  @override
  String get catalogTry => 'Kipróbálás';
  @override
  String get catalogAdd => 'Hozzáadás';
  @override
  String get catalogPlainWarning =>
      'A cím http://: a jelszó és a könyvek titkosítatlanul utaznak. Otthoni '
      'hálózaton vagy VPN-en ez rendben van.';
  @override
  String catalogFound(String title) => 'OPDS-katalógus: „$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-katalógus: „$title”. Felhasználót és jelszót kér.';
  @override
  String get catalogNeedsCredentials =>
      'A katalógus felhasználót és jelszót kér.';
  @override
  String get catalogCredentialsRefused =>
      'A katalógus nem fogadta el ezt a felhasználót és jelszót.';
  @override
  String get catalogNotOpds => 'A cím válaszol, de nem OPDS-katalógussal.';
  @override
  String get catalogNotFound => 'Ezen a címen nincs semmi.';
  @override
  String get catalogUnreachable => 'A katalógus nem érhető el.';
  @override
  String get catalogAddressEmpty => 'Írd be a katalógus címét.';
  @override
  String get catalogAddressScheme =>
      'A címnek http://-rel vagy https://-sel kell kezdődnie.';
  @override
  String get catalogAddressCredentials =>
      'Ne írd a felhasználót és a jelszót a címbe: nekik külön mezőjük van.';
  @override
  String get catalogAddressInvalid => 'Ez nem webcím.';
  @override
  String catalogPasswordTitle(String name) => '„$name” jelszava';
  @override
  String catalogPasswordPrompt(String user) =>
      'Ezen az eszközön még nincs jelszó $user számára. Itt marad, a rendszer '
      'biztonságos tárolójában.';
  @override
  String get catalogEnterPassword => 'Jelszó megadása';
  @override
  String get catalogBack => 'Vissza';
  @override
  String get catalogSearchHint => 'Keresés a katalógusban';
  @override
  String get catalogEmpty => 'Itt nincs semmi.';
  @override
  String get catalogMoreFailed => 'A következő oldalt nem sikerült betölteni.';
  @override
  String get catalogStateDrm => 'DRM-védett: a Niman nem tudja megnyitni';
  @override
  String get catalogStateNoFormat =>
      'Nincs olyan formátum, amelyet a Niman megnyit';
  @override
  String catalogDownloading(String percent) => 'Letöltés $percent%';
  @override
  String get catalogDownloadingUnknown => 'Letöltés…';
  @override
  String get catalogFormats => 'Formátum';
  @override
  String get catalogFormatNoOpen => 'nem nyílik meg a Nimanben';
  @override
  String catalogFromCatalog(String name) => 'A(z) $name katalógusból';
  @override
  String get catalogDownloadIntoLibrary => 'Letöltés a könyvtárba';
  @override
  String get tabShelf => 'Könyvek';
  @override
  String get shelfInLibrary => 'A könyvtárban';
  @override
  String shelfFromCatalog(String name) => '$name katalógusból';
  @override
  String get shelfFromACatalog => 'egy katalógusból';
  @override
  String get shelfReading => 'Olvasás alatt';
  @override
  String get shelfAll => 'Mind';
  @override
  String get shelfFound => 'Megtalált';
  @override
  String get shelfUnread => 'Olvasatlan';
  @override
  String get shelfRead => 'Elolvasott';
  @override
  String get shelfComics => 'Képregények';
  @override
  String get shelfKind => 'Formátum';
  @override
  String get shelfState => 'Olvasási állapot';
  @override
  String get shelfRating => 'Értékelés';
  @override
  String get shelfRatingAny => 'Bármilyen értékelés';
  @override
  String get shelfRated => 'Értékelt';
  @override
  String get shelfUnrated => 'Értékelés nélküli';
  @override
  String shelfStarsAtLeast(int stars) => '$stars csillag vagy több';
  @override
  String shelfStars(int stars) => '$stars csillag az 5-ből';

  @override
  String shelfChapters(int count) => '$count fej.';
  @override
  String get shelfWithReview => 'Értékeléssel';
  @override
  String get shelfWithHighlights => 'Kiemelésekkel';
  @override
  String get shelfOrigin => 'Forrás';
  @override
  String get shelfOriginAny => 'Bármilyen forrás';
  @override
  String get shelfInFolderOnly => 'Csak a mappában';
  @override
  String get shelfAuthor => 'Szerző';
  @override
  String get shelfAuthorAny => 'Bármely szerző';
  @override
  String get shelfSeries => 'Sorozat';
  @override
  String get shelfSeriesAny => 'Bármely sorozat';
  @override
  String get shelfFindName => 'Név keresése';
  @override
  String get shelfYourRating => 'Az értékelésed';
  @override
  String get shelfRatingHint =>
      'Az értékelés törléséhez koppints újra a kiválasztott csillagra';
  @override
  String get shelfReview => 'Vélemény';
  @override
  String get shelfReviewHint => 'Hogy tetszett?';
  @override
  String get shelfReviewWhere =>
      'A könyv megjegyzéseket tartalmazó jegyzetének elején van';
  @override
  String shelfReadOn(String date) => 'Elolvasva: $date';
  @override
  String get shelfMarkRead => 'Megjelölés olvasottként';
  @override
  String get shelfMarkUnread => 'Megjelölés olvasatlanként';
  @override
  String get shelfReadAgain => 'Újraolvasás az elejétől';
  @override
  String get shelfBookDetails => 'A könyvről';
  @override
  String get shelfVerdictFailed => 'A könyv jegyzetét nem sikerült megírni';
  @override
  String get shelfSaveCopy => 'Másolat mentése…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      '$total könyvből $failed esetén nem sikerült';
  @override
  String get shelfTrashOff =>
      'A kuka ki van kapcsolva: az itt törölt könyvet nem lehetne visszahozni';
  @override
  String get shelfOpenPlace => 'Hely megnyitása';
  @override
  String get shelfSearch => 'Keresés a könyvek között';
  @override
  String get shelfSearchHint => 'Cím vagy szerző';
  @override
  String get shelfSort => 'Rendezés alapja';
  @override
  String get shelfSortLastRead => 'Utoljára olvasott';
  @override
  String get shelfSortUnread => 'Olvasatlanok elöl';
  @override
  String get shelfSortTitle => 'Cím';
  @override
  String get shelfSortAdded => 'Hozzáadás dátuma';
  @override
  String get shelfSortChapters => 'Fejezetek';
  @override
  String get shelfFilters => 'Szűrők';
  @override
  String get shelfClearFilters => 'Szűrők törlése';
  @override
  String get shelfNoBooks =>
      'Még nincs könyv. A könyvtár EPUB-jai, PDF-jei és képregényei itt '
      'jelennek meg.';
  @override
  String get shelfNoMatch => 'Egy könyv sem felel meg ezeknek a szűrőknek.';
  @override
  String get shelfLoadFailed => 'A könyveket nem sikerült beolvasni.';
  @override
  String get catalogStorageFull => 'Nincs több hely az eszközön.';
  @override
  String get catalogStorageFailed => 'A könyvtár mappájába nem lehet írni.';
  @override
  String get catalogDownloadNotBook => 'A katalógus nem könyvet küldött.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      'A(z) „$title” letöltése nem sikerült. $reason';
  @override
  String get booksFolderDefault => 'Könyvek';
  @override
  String get unknownAuthorFolder => 'Ismeretlen szerző';
  @override
  String get catalogDownloadFolderTitle => 'Letöltési mappa';
  @override
  String get catalogDownloadFolderHint =>
      'A könyvek ide kerülnek, szerzőnként egy mappába.';
  @override
  String get catalogReadOnline => 'Olvasás online';
  @override
  String get catalogPageNotPicture => 'A katalógus nem küldött képet.';
  @override
  String get catalogPagesNotListed =>
      'A katalógus nem küldte el a képregény oldalainak listáját.';
  @override
  String get catalogPublicTitle => 'Nyilvános katalógusok';
  @override
  String get catalogPublicAdded => 'Hozzáadva';
  @override
  String get catalogPublicGutenberg => 'Ingyenes, közkincs könyvek sok nyelven';
  @override
  String get catalogPublicTextos => 'Ingyenes irodalmi klasszikusok spanyolul';
  @override
  String get catalogPublicWolneLektury =>
      'Ingyenes lengyel irodalom és iskolai olvasmányok';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formátum';
  @override
  String get convertHow => 'Hogyan';
  @override
  String get convertWhere => 'Hová';
  @override
  String get convertHowBooks => 'Hogyan, a könyvekhez';
  @override
  String get convertHowFile => 'Egy fájl jegyzetenként';
  @override
  String get convertHowFileDetail => 'Az almappák megmaradnak';
  @override
  String get convertHowBook => 'Egy könyv';
  @override
  String get convertHowBookDetail => 'Minden jegyzet egy fejezet';
  @override
  String get convertHowZip => 'Minden egy zipben';
  @override
  String get convertHowZipDetail => 'Egyetlen fájl a küldéshez';
  @override
  String get convertHowOnePdf => 'Egyetlen PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Minden jegyzet új oldalon, elöl a tartalomjegyzék';
  @override
  String get convertReasonPdfTooLarge =>
      'A jegyzetek túl nagyok egyetlen PDF-hez. Készíts zipet.';
  @override
  String get convertPerChapterBooks => 'Egy mappa minden könyvnek';
  @override
  String get convertWhereOutsideFiles => 'Új mappába, a választott helyre';
  @override
  String get convertWhereOutsideMixed =>
      'Csak a jegyzetek fájljai; a könyvek és a weboldalak a könyvtár '
      'jegyzeteivé válnak';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Ide: $folder · koppintson a módosításhoz';
  @override
  String get convertWhereBeside => 'Az eredetik mellé';
  @override
  String get convertWhereBesideDetail => 'Minden eredmény a saját fájlja mellé';
  @override
  String convertLeftOut(String names) =>
      'Nincs mit átalakítani, kihagyva: $names';
  @override
  String convertKindNotes(int n) => 'Jegyzetek: $n';
  @override
  String convertKindBooks(int n) => 'Könyvek: $n';
  @override
  String convertKindPages(int n) => 'Weboldalak: $n';
  @override
  String get convertOriginalsStay => 'Az eredetik a helyükön maradnak.';
  @override
  String get convertCounting => 'Jegyzetek megszámolása…';
  @override
  String get convertNoNotes => 'Itt nincs átalakítandó jegyzet.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'A fájlt nem sikerült beolvasni.';
  @override
  String get convertReasonPrint => 'Az oldalt nem sikerült kinyomtatni.';
  @override
  String get convertReasonOther => 'Valami hiba történt ennél a fájlnál.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Leállítás';
  @override
  String get convertStopping => 'Leállítás folyamatban…';
  @override
  String get convertPaused =>
      'Szüneteltetve, amíg az alkalmazás a háttérben van';
  @override
  String get convertPreparing => 'Előkészítés…';
  @override
  String get convertBusy => 'Már fut egy másik átalakítás.';
  @override
  String get convertReportDone => 'Az átalakítás kész';
  @override
  String get convertReportProblems => 'Néhány fájl nem lett átalakítva';
  @override
  String get convertReportStopped => 'Az átalakítás leállt';
  @override
  String get convertReportNone => 'Semmi nem lett átalakítva';
  @override
  String convertReportConverted(int n) => 'Átalakítva: $n';
  @override
  String convertReportIn(String place) => 'Helye: $place';
  @override
  String convertReportFailed(int n) => 'Nem alakítva át: $n';
  @override
  String convertReportNotReached(int n) => 'El sem kezdve: $n';
  @override
  String get convertReportDiskFull =>
      'A lemez megtelt, ezért a többi nem lett átalakítva.';
  @override
  String get convertReportNoEngine =>
      'A PDF-nyomtató eltűnt, ezért a többi nem lett átalakítva.';
  @override
  String get convertClose => 'Bezárás';
  @override
  String get convertNeedsLibrary =>
      'Nyisson meg egy könyvtárat a fájlok átalakításához.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Az átalakítás nem sikerült: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Átalakítás…';
  @override
  String get convertLibraryCommand => 'Könyvtár átalakítása…';
  @override
  String get convertBookCommand => 'Könyv átalakítása…';
  @override
  String get convertPageCommand => 'Weboldal átalakítása…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Mellékletek';
  @override
  String get attachmentsManage => 'Mellékletek kezelése';
  @override
  String get attachmentsManageSubtitle =>
      'A könyvtár összes fájlja, a méretükkel és az őket használó '
      'jegyzetekkel';
  @override
  String attachmentsSummary(int count, String size) => '$count fájl, $size';
  @override
  String get attachmentsNone => 'Még nincs melléklet';
  @override
  String get attachmentsImages => 'Képek';
  @override
  String get attachmentsAudio => 'Hang';
  @override
  String get attachmentsDocuments => 'Dokumentumok';
  @override
  String get attachmentsOther => 'Egyéb';
  @override
  String get attachmentsUnused => 'Nem használt';
  @override
  String get attachmentsDuplicates => 'Duplikátumok';
  @override
  String attachmentUsedIn(int notes) => '$notes jegyzet használja';
  @override
  String attachmentNotes(int notes) => '$notes jegyzet';
  @override
  String get attachmentNotUsed => 'Nincs használatban';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      '$count nem használt fájl, $size';
  @override
  String get attachmentsUnusedNone => 'Minden fájl használatban van';
  @override
  String get attachmentsUnusedWait =>
      'A könyvtár beolvasása még tart. A nem használt fájlok a végén '
      'jelennek meg.';
  @override
  String get attachmentsUnusedBooks =>
      'A könyvek, PDF-ek és képregények soha nem jelennek meg itt.';
  @override
  String get attachmentNoUse => 'Nem található használat';
  @override
  String get attachmentsCheckFirst => 'Előbb ellenőrizd';
  @override
  String get attachmentsCheckFirstHint =>
      'Egyetlen hivatkozás sem mutat ide, de egy jegyzet szövegében szerepel '
      'a név.';
  @override
  String attachmentNamedIn(String note) => 'Említi: $note';
  @override
  String get attachmentNamedInTrash => 'Egy kukában lévő jegyzet említi';
  @override
  String attachmentsTrashed(int count) => 'A kukába került: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      'Véglegesen törölsz $count fájlt ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Ebben a könyvtárban a kuka ki van kapcsolva, ezért a fájlokat nem '
      'lehet visszahozni. A jegyzetek régebbi verzióit a Niman nem '
      'ellenőrzi: valamelyik még említheti őket.';
  @override
  String attachmentsKept(int count) =>
      'Megtartva, mert valami használja: $count';
  @override
  String get attachmentsNotSaved =>
      'Egy megnyitott jegyzetet nem sikerült menteni, ezért semmi sem lett '
      'áthelyezve.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      '$groups csoport, $size szabadítható fel';
  @override
  String get attachmentsDuplicatesHint =>
      'Az azonos méretű fájlokat a Niman beolvassa és összehasonlítja.';
  @override
  String get attachmentsDuplicatesFind => 'Duplikátumok keresése';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Fájlok beolvasása: $done / $total';
  @override
  String get attachmentsDuplicatesNone => 'Egyetlen fájl sincs meg kétszer';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count azonos fájl, egyenként $size';
  @override
  String get attachmentKeepOne => 'Egy megtartása';
  @override
  String get attachmentsKeepOneHint =>
      'A többi példányt használó jegyzetek a megtartottra fognak mutatni, a '
      'példányok pedig a kukába kerülnek.';
  @override
  String get attachmentsStayTitle => 'Néhány példány marad';
  @override
  String get attachmentUsedElsewhere => 'A jegyzeteken kívül használva';
  @override
  String get attachmentNameUnsure => 'A nevére nem lehet keresni';
  @override
  String get attachmentsUnusedUnread =>
      'Nem sikerült minden fájlt beolvasni, ezért nem tudni, melyek '
      'nincsenek használatban. Semmi sem lett áthelyezve.';
  @override
  String attachmentFrees(String size) => '$size szabadul fel';
  @override
  String get attachmentStayLink =>
      'Egy rá mutató hivatkozást nem sikerült módosítani';
  @override
  String get attachmentStayNamed => 'Egy szövegben még szerepel a neve';
  @override
  String get attachmentStayChanged => 'Ez már nem ugyanaz a fájl';
  @override
  String get attachmentStayFile => 'A fájlt nem sikerült áthelyezni';
  @override
  String attachmentsUndoLeft(int count) =>
      'Nem sikerült visszaállítani: $count';
  @override
  String attachmentsUnread(int count) => 'Nem olvasható: $count';

  @override
  String get renameRulesTitle => 'Átnevezés szabályokkal';

  @override
  String get renameRulesHint => 'A szabályok fentről lefelé érvényesülnek.';

  @override
  String get renameRulesRecipe => 'Recept';

  @override
  String get renameRulesRecipeDateFirst => 'Dátum elöl';

  @override
  String get renameRulesRecipeNumbered => 'Sorban számozva';

  @override
  String get renameRulesRecipeAuthorFirst => 'Szerző elöl';

  @override
  String get renameRulesRecipeNone => 'Nincs szabály';

  @override
  String get renameRulesRecipeSave => 'Mentés receptként';

  @override
  String get renameRulesRecipeDelete => 'Recept törlése';

  @override
  String get renameRulesRuleClean => 'Tisztítás';

  @override
  String get renameRulesRuleDate => 'Dátum';

  @override
  String get renameRulesRuleCase => 'Nagybetűk';

  @override
  String get renameRulesRuleNumber => 'Számozás';

  @override
  String get renameRulesCleanUnderscores => 'Aláhúzásból szóköz';

  @override
  String get renameRulesCleanSpaces => 'Fölösleges szóközök';

  @override
  String get renameRulesCleanCopies => 'A másolatok „(1)” jele';

  @override
  String get renameRulesCleanAccents => 'Ékezetek';

  @override
  String get renameRulesDateFormat => 'Így írva';

  @override
  String get renameRulesDateNone => 'Kivéve';

  @override
  String get renameRulesPlace => 'Hol';

  @override
  String get renameRulesPlaceStart => 'Az elején';

  @override
  String get renameRulesPlaceEnd => 'A végén';

  @override
  String get renameRulesPlaceStay => 'Ahol van';

  @override
  String get renameRulesCaseSentence => 'Nagy kezdőbetű';

  @override
  String get renameRulesCaseTitle => 'Minden Szó Nagybetűvel';

  @override
  String get renameRulesCaseLower => 'csupa kisbetű';

  @override
  String get renameRulesCaseUpper => 'CSUPA NAGYBETŰ';

  @override
  String get renameRulesFindBroken => 'A kifejezés nem teljes: a szabály vár.';

  @override
  String get renameRulesTooSlow => 'A kifejezés túl sokáig tart: módosítsa.';

  @override
  String get renameRulesNumberFrom => 'Kezdés ettől';

  @override
  String get renameRulesNumberDigits => 'Számjegyek';

  @override
  String get renameRulesTwins => 'Ha két fájl neve azonos lenne';

  @override
  String get renameRulesTwinsNumber => '2, 3… hozzáadása';

  @override
  String get renameRulesTwinsLeave => 'A régi név marad';

  @override
  String get renameRulesTwinNumbered => 'Foglalt név: számozva';

  @override
  String get renameRulesTwinLeft => 'Foglalt név: marad, ami volt';

  @override
  String renameRulesLinksFollow(int count) => 'Követő hivatkozások: $count';

  @override
  String get renameRulesNothing => 'Egyik név sem változik';

  @override
  String renameRulesDone(int count) => 'Átnevezve: $count';

  @override
  String get renameRulesUndoAll => 'Összes visszavonása';

  @override
  String get renameRulesUndone => 'A nevek újra olyanok, mint előtte.';

  @override
  String get renameRulesRules => 'Szabályok';

  @override
  String get renameRulesExample => 'Példa alapján';

  @override
  String get renameRulesExampleHint =>
      'Írjon le egy nevet úgy, ahogy szeretné: a Niman megkeresi a hozzá '
      'vezető szabályokat.';

  @override
  String get renameRulesExampleAnother => 'Még egy példa';

  @override
  String get renameRulesExampleFound => 'Talált szabályok';

  @override
  String get renameRulesExampleNone =>
      'Egyik szabály sem adja ezt a nevet: csak ennek a fájlnak szól.';

  @override
  String get renameRulesExampleEdit => 'Szabályok szerkesztése';

  @override
  String get renameRulesEmpty =>
      'Nincs szabály: válasszon receptet, vagy adjon hozzá egyet.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-kiszolgáló';
  @override
  String get srvPreview =>
      'A Niman-kiszolgáló új: működik, de még próbálgatjuk. A fájljaid mindig '
      'megmaradnak minden eszközön; legyen róluk biztonsági másolatod.';
  @override
  String get srvAddress => 'Cím vagy hivatkozás';
  @override
  String get srvAddressAbout =>
      'A saját kiszolgálód címe, vagy egy kapott hivatkozás: meghívó, vagy '
      'egy másik eszközödön készített hivatkozás.';
  @override
  String get srvContinue => 'Tovább';
  @override
  String get srvSetupAbout =>
      'Ez a kiszolgáló új. Induláskor kiírt egy beállítókódot: aki beírja, az '
      'a kiszolgáló tulajdonosa.';
  @override
  String get srvSetupCode => 'Beállítókód';
  @override
  String get srvYourName => 'A neved, ahogy mások látják';
  @override
  String get srvRecoverAbout =>
      'Ez a kiszolgáló már használatban van. Ha ezzel az eszközzel szeretnél '
      'belépni, készíts hivatkozást egy másik eszközödön (Szinkronizálás, „Az '
      'eszközeid”, „Eszköz hozzáadása”), vagy írd be ide a helyreállító '
      'kódodat.';
  @override
  String srvInvited(String from, String title) =>
      '$from megosztja veled: „$title”';
  @override
  String get srvJoinMerges =>
      'Ami ebben a könyvtárban és ami a kiszolgálón van, eggyé válik. Semmi '
      'sem törlődik: ahol egy fájl eltér, te választasz.';
  @override
  String get srvChooseLibrary => 'Melyik könyvtár';
  @override
  String get srvNewLibrary => 'Ez a könyvtár, újként a kiszolgálón';
  @override
  String srvCopiedLibrary(String path) =>
      'A könyvtár másolata, amilyen volt: $path';
  @override
  String get srvRecoveryTitle => 'Helyreállító kód';
  @override
  String get srvRecoveryBody =>
      'A jegyzeteid titkosítva vannak, a kiszolgáló nem tudja megnyitni őket. '
      'Ha minden eszközödet elveszíted, ez a kód az egyetlen út vissza. Írd '
      'fel papírra; akinél megvan, mindent elolvashat.';
  @override
  String get srvRecoveryKept => 'Felírtam';
  @override
  String get srvRecoveryAbout =>
      'Az egyetlen út vissza, ha minden eszközödet elveszíted';
  @override
  String get srvRecoveryMissing =>
      'Még nincs felírva: nélküle az eszközeiddel együtt az is elvész, ami a '
      'kiszolgálón van';
  @override
  String get srvLinkQr => 'A hivatkozás QR-kódként';
  @override
  String get srvRoleOwner => 'Tulajdonos';
  @override
  String get srvRoleOwnerAbout => 'Olvas, ír, és eldönti, ki vehet még részt';
  @override
  String get srvRoleEditor => 'Írhat';
  @override
  String get srvRoleEditorAbout => 'Mindent olvas és módosít';
  @override
  String get srvRoleReader => 'Olvashat';
  @override
  String get srvRoleReaderAbout => 'Olvas, és semmit sem módosíthat';
  @override
  String get srvPeople => 'Személyek';
  @override
  String srvYou(String name) => '$name (te)';
  @override
  String get srvThroughLibrary => 'a könyvtárból';
  @override
  String get srvInvite => 'Valaki meghívása';
  @override
  String get srvInviteAbout =>
      'Hivatkozás egy személynek, három napig érvényes';
  @override
  String get srvInviteRole => 'Mit tehet?';
  @override
  String srvInviteTitle(String title) => 'Meghívó ide: „$title”';
  @override
  String get srvInviteBody =>
      'Küldd el ezt a hivatkozást egy személynek: egyszer működik, három '
      'napon belül. A Nimanban kell beilleszteni: Szinkronizálás, '
      'Niman-kiszolgáló.';
  @override
  String get srvChangeRole => 'Jogosultság módosítása';
  @override
  String srvRemovePersonTitle(String name) => 'Eltávolítod: $name?';
  @override
  String get srvRemovePersonBody =>
      'Mostantól semmi újat nem kap. Ami már az eszközein van, ott marad.';
  @override
  String get srvLeave => 'Kilépés ebből a könyvtárból';
  @override
  String get srvLeaveAbout =>
      'Többé nem szinkronizál ezzel az eszközzel. A fájljaid itt megmaradnak.';
  @override
  String get srvDevices => 'Az eszközeid';
  @override
  String get srvDevicesAbout =>
      'Adj hozzá egy másikat, vagy távolíts el egy elveszettet';
  @override
  String get srvThisDevice => 'Ez az eszköz';
  @override
  String get srvUnnamedDevice => 'Név nélküli eszköz';
  @override
  String srvSeen(String when) => 'Utoljára itt: $when';
  @override
  String get srvAddDevice => 'Eszköz hozzáadása';
  @override
  String get srvAddDeviceAbout =>
      'Hivatkozás egy másik eszközödnek, fél óráig érvényes';
  @override
  String get srvAddDeviceBody =>
      'Nyisd meg a Nimant a másik eszközön (Szinkronizálás, '
      'Niman-kiszolgáló), és illeszd be ezt a hivatkozást, vagy irányítsd rá '
      'a kamerát. Mindenhez hozzáférést ad, ami a kiszolgálón a tiéd: ne '
      'küldd el senkinek.';
  @override
  String get srvRemoveDevice => 'Az eszköz eltávolítása';
  @override
  String get srvRemoveDeviceBody =>
      'Többé nem szinkronizálhat, és a kulcsaid megváltoznak. Új helyreállító '
      'kódot kapsz: a régi nem működik tovább.';
  @override
  String get srvConnected => 'Kapcsolódva';
  @override
  String get srvNotConnected => 'Nincs kapcsolat';
  @override
  String get srvSharedFolder => 'Megosztott mappa';
  @override
  String get srvSharedNote => 'Megosztott jegyzet';
  @override
  String get srvShareAction => 'Megosztás…';
  @override
  String get srvShare => 'Megosztás';
  @override
  String srvShareTitle(String name) => 'Megosztod: „$name”?';
  @override
  String get srvShareFolderBody =>
      'A helyén marad a könyvtáradban, mindennel, ami benne van. Ezután '
      'embereket hívsz meg, mindenkit olvasásra vagy írásra.';
  @override
  String get srvShareNoteBody =>
      'A helyén marad a könyvtáradban, és a benne látható képek vele mennek. '
      'Ezután embereket hívsz meg, mindenkit olvasásra vagy írásra.';
  @override
  String get srvUnshare => 'Megosztás megszüntetése';
  @override
  String get srvUnshareAbout =>
      'Mindenki más elveszíti a hozzáférést; ami már az eszközeiken van, ott '
      'marad. A te könyvtáradban semmi sem változik.';
  @override
  String get srvPage => 'A kiszolgáló oldala';
  @override
  String get srvPageAbout =>
      'A kiszolgáló állapota, statisztikái és beállításai, a böngészőben';
  @override
  String get srvLiveTitle => 'Közös írás élőben';
  @override
  String get srvLiveAbout =>
      'Ha egy jegyzet két helyen van nyitva, mindenki látja a másik betűit és '
      'kurzorát';
  @override
  String srvLiveWith(String names) => 'Most itt: $names';
  @override
  String get srvReadOnly => 'Ezt a jegyzetet olvashatod, de nem módosíthatod';
  @override
  String get srvPlainTitle => 'Olvasható másolat a kiszolgálón';
  @override
  String get srvPlainAbout =>
      'A kiszolgáló a fájlokat egy mappába is kiírja, megnyitásra és '
      'biztonsági mentésre. A kiszolgáló üzemeltetője elolvashatja őket.';
  @override
  String get srvPlainOff =>
      'A mappa törlődik a kiszolgálóról, és a könyvtár új kulcsot kap.';
  @override
  String get srvVersions => 'A kiszolgálón';
  @override
  String get srvVersionsAbout => 'Változatok minden eszközről';
  @override
  String get srvDeleted => 'Törölve a kiszolgálón';
  @override
  String get srvDeletedAbout =>
      'Bármelyik eszközről törölt, visszavehető fájlok';
  @override
  String srvRestored(String path) => 'Visszaállítva: $path';
  @override
  String get srvEraseBody =>
      'A fájl és minden változata törlődik a kiszolgálóról, és senki sem '
      'veheti vissza.';
  @override
  String get srvNothing => 'Itt nincs semmi';
  @override
  String get srvErrorOffline => 'A kiszolgáló nem válaszol.';
  @override
  String get srvErrorNoAccount =>
      'A kiszolgáló nem ismeri ezt az eszközt, vagy már nem.';
  @override
  String get srvErrorLinkGone =>
      'Ezt a hivatkozást már felhasználták, vagy túl régi. Kérj másikat.';
  @override
  String get srvErrorWrongCode => 'Ez a kód nem érvényes, vagy már nem az.';
  @override
  String get srvErrorWrongRecovery =>
      'Ez nem ennek a kiszolgálónak a helyreállító kódja.';
  @override
  String get srvErrorAlreadySetUp =>
      'Ennek a kiszolgálónak már van tulajdonosa.';
  @override
  String get srvErrorAlreadyIn => 'Már bent vagy.';
  @override
  String get srvErrorLastOwner =>
      'Legalább egy tulajdonosnak lennie kell. Előbb tégy valaki mást '
      'tulajdonossá.';
  @override
  String get srvErrorCreating =>
      'Ezen a kiszolgálón csak a tulajdonos adhat hozzá könyvtárat. Kérj '
      'meghívót.';
  @override
  String get srvErrorFull => 'A könyvtárnak nincs több helye a kiszolgálón.';
  @override
  String get srvErrorSharedAlready =>
      'Valami már meg van osztva benne. Előbb annak a megosztását szüntesd '
      'meg.';
  @override
  String get srvErrorRights => 'Ezt itt nem teheted meg.';
  @override
  String get srvErrorVersion =>
      'Az alkalmazás és a kiszolgáló verziója túl messze van egymástól. '
      'Frissítsd a régebbit.';
  @override
  String get srvErrorNotAServer => 'Ezen a címen nincs Niman-kiszolgáló.';
  @override
  String srvErrorOther(String why) => 'Nem sikerült: $why';
  @override
  String get sealTitle => 'Titkosítás ezen az eszközön';
  @override
  String get sealAbout =>
      'A könyvtár fájljai titkosítva vannak ezen az eszközön, és csak a Niman '
      'nyitja meg őket, jelszóval.';
  @override
  String get sealAboutOthers =>
      'Más programok itt többé nem tudják megnyitni őket, a fájlok és mappák '
      'neve viszont továbbra is olvasható. A többi eszközöd és a kiszolgáló '
      'nem változik.';
  @override
  String get sealAboutForget =>
      'A jelszó nélkül senki sem nyithatja meg újra ezeket a fájlokat. Írd '
      'fel.';
  @override
  String get sealAboutLess =>
      'A widgetek semmit sem mutatnak ebből a könyvtárból, és az emlékeztetők '
      'nem mondják meg, miről szólnak.';
  @override
  String get sealAgain => 'A jelszó még egyszer';
  @override
  String get sealDiffer => 'A két jelszó nem egyezik.';
  @override
  String get sealShort => 'Legalább 8 karaktert használj.';
  @override
  String get sealWrong => 'Ez nem a jelszó.';
  @override
  String get sealKeep => 'Megnyitás kérdés nélkül ezen az eszközön';
  @override
  String get sealKeepAbout =>
      'A kulcsot a rendszer őrzi. Aki használhatja ezt az eszközt, '
      'megnyithatja a könyvtárat.';
  @override
  String get sealStart => 'A könyvtár titkosítása';
  @override
  String get sealWorking => 'A fájlok titkosítása';
  @override
  String get sealOpening => 'A titkosítás eltávolítása';
  @override
  String get sealWait =>
      'Hagyd nyitva a Nimant. Ha megszakad, semmi sem vész el: a könyvtár '
      'következő megnyitásakor folytatódik.';
  @override
  String sealProgress(String done, String all) => '$done / $all fájl';
  @override
  String get sealDone => 'A könyvtár titkosítva van.';
  @override
  String get sealUndone => 'A könyvtár már nincs titkosítva.';
  @override
  String sealLeft(String files) =>
      'Ezeket a fájlokat nem lehetett módosítani, és olyanok, amilyenek '
      'voltak: $files';
  @override
  String sealAsk(String name) => '„$name” titkosítva van';
  @override
  String get sealOthers => 'Más könyvtárak';
  @override
  String get sealLock => 'Zárolás most';
  @override
  String get sealLockAbout =>
      'Bezárja a könyvtárat, és legközelebb kéri a jelszót';
  @override
  String get sealChange => 'Jelszó módosítása';
  @override
  String get sealNew => 'Új jelszó';
  @override
  String get sealChanged => 'A jelszó megváltozott.';
  @override
  String get sealStop => 'Titkosítás eltávolítása';
  @override
  String get sealStopAbout =>
      'Aki használhatja ezt az eszközt, újra elolvashatja a fájlokat.';
  @override
  String get sealReminder => 'Emlékeztető';
  @override
  String get sealReminderAbout => 'Nyisd meg a Nimant az elolvasásához.';
  @override
  String get sealCopied =>
      'Ez egy olvasható másolat: amit benne módosítasz, nem kerül vissza a '
      'könyvtárba.';
  @override
  String srvOutside(String files) =>
      'A jegyzetei olyan fájlokat mutatnak, amelyek nincsenek benne: $files. '
      'Akikkel megosztod, nem látnák őket.';
  @override
  String get srvBringIn => 'Áthelyezés ebbe és megosztás';
  @override
  String get srvShareWithout => 'Megosztás nélkülük';
  @override
  String srvMoveIn(String folder) =>
      'A(z) „$folder” meg van osztva: mindenki, aki benne van, látni fogja, '
      'amit ide áthelyezel.';
  @override
  String srvMoveOut(String folder) =>
      'A(z) „$folder” meg van osztva: amit kiveszel belőle, eltűnik azoknál, '
      'akikkel megosztod.';
  // End of the sync server.
}
