// The Estonian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class EstonianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'jaanuar',
    'veebruar',
    'märts',
    'aprill',
    'mai',
    'juuni',
    'juuli',
    'august',
    'september',
    'oktoober',
    'november',
    'detsember',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jaan',
    'veebr',
    'märts',
    'apr',
    'mai',
    'juuni',
    'juuli',
    'aug',
    'sep',
    'okt',
    'nov',
    'dets',
  ];
  @override
  List<String> get weekdayNames => const [
    'esmaspäev',
    'teisipäev',
    'kolmapäev',
    'neljapäev',
    'reede',
    'laupäev',
    'pühapäev',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'E',
    'T',
    'K',
    'N',
    'R',
    'L',
    'P',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Prügikast';
  @override
  String get trashOpenTitle => 'Ava prügikast';
  @override
  String get trashUseTitle => 'Kasuta prügikasti';
  @override
  String get trashSubtitle => 'Kui see on väljas, on kustutamine jäädav';
  @override
  String get trashAutoEmptyTitle => 'Prügikasti automaatne tühjendamine';
  @override
  String get trashAutoEmptySubtitle =>
      'Vanemad kustutamised kaovad jäädavalt kogu avamisel';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Mitte kunagi'
      : days == 1
      ? '1 päev'
      : '$days päeva';
  @override
  String get debugLogsTitle => 'Silumise logid';
  @override
  String get debugLogsSubtitle => 'Logib rakenduse sündmused mälupufferis';
  @override
  String get lineNumbersTitle => 'Ridade numbrid';
  @override
  String get lineNumbersSubtitle => 'Kuvab numbrite veeru märgiste redaktoris';
  @override
  String get readableLineLengthTitle => 'Loetav reapikkus';
  @override
  String get readableLineLengthSubtitle =>
      'Hoia märkme tekst keskel veerus, mitte kogu akna laiuses';
  @override
  String get noteColumnWidthTitle => 'Veeru laius';
  @override
  String get noteColumnWidthSubtitle =>
      'Kui lai on märkme veerg; 100% on vaikimisi';
  @override
  String get keyboardOnOpenTitle => 'Klaviatuur avamisel';
  @override
  String get keyboardOnOpenSubtitle =>
      'Näitab klaviatuuri kohe, kui märge avaneb. Kui see on väljas, siis '
      'esimesel puudutusel.';
  @override
  String get editorKindSource => 'Markdowni allikas';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Tekst koos märkidega, näiteks # ja **';
  @override
  String get editorKindWysiwygSubtitle => 'Vormindatud tekst, muudetakse otse';
  @override
  String get editorKindLastOn => 'Vähemalt üks redaktor peab sisse jääma';
  @override
  String get settingsFolderToCreate => 'luua';
  @override
  String get settingsFolderOnUse =>
      'Puuduv kaust luuakse siis, kui seda esimest korda vaja läheb.';
  @override
  String get settingsFolderIsFile => 'Selle nimega fail on olemas';
  @override
  String get settingsFolderUnreadable => 'Ei saa lugeda';
  @override
  String get settingsSearchHint => 'Otsi seadetest';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 seade leitud' : '$count seadet leitud';
  @override
  String get settingsSearchNothing =>
      'Sellise nimega seadet pole. Proovi lühemat sõna või ava:';
  @override
  String get settingsSearchFeaturesHint => 'Kõik, mida saab sisse lülitada';
  @override
  String get settingsWordsThemes => 'tume, hele, tume teema, öörežiim, värvid';
  @override
  String get settingsWordsTextSize =>
      'suur tekst, väike tekst, suum, suurenda, suuremad tähed';
  @override
  String get settingsWordsSpelling =>
      'õigekiri, kirjavead, vead, punane allajoonimine';
  @override
  String get settingsWordsSync =>
      'varukoopia, pilv, parool, konto, teised seadmed';
  @override
  String get settingsWordsShortcuts =>
      'klahvid, klahvikombinatsioonid, kiirklahvid';
  @override
  String get settingsWordsFolders => 'tee, asukoht, kuhu failid salvestatakse';
  @override
  String get settingsWordsClock => 'kellaaeg, aeg';
  @override
  String get settingsWordsTray => 'minimeeri, taust, ikoon, sulgemisnupp';
  @override
  String get settingsWordsFeatures =>
      'eelseadistus, lülita sisse, lülita välja, peida, lihtsusta';
  @override
  String get settingsWordsAbout => 'teave, versioon, abi, teata probleemist';
  @override
  String get settingsWordsProperties => 'metaandmed, päis, väljad';
  @override
  String get settingsWordsOcr => 'skanni, foto, tekst piltidelt';
  @override
  String get settingsWordsTranscription =>
      'hääl, dikteerimine, kõne tekstiks, salvestus';
  @override
  String get settingsWordsTrash =>
      'taasta, kustutatud märkmed, vanad versioonid';
  @override
  String get settingsWordsReminders => 'teavitused, märguanded, alarm, äratus';
  @override
  String get settingsWordsNavigation =>
      'alumine riba, vahekaardid, menüü, avaleht';
  @override
  String get settingsWordsStudy =>
      'mälukaardid, hajutatud kordamine, pakid, kordamine';
  @override
  String get settingsWordsIndex => 'paranda, puuduvad märkmed, otsing ei leia';
  @override
  String get settingsWordsDictionaries =>
      'tähendus, definitsioon, otsi sõna, sõnavara';
  @override
  String get settingsToggleOn => 'Sees';
  @override
  String get settingsToggleOff => 'Väljas';
  @override
  String settingTurnOnFirst(String setting) => 'Lülita enne sisse „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Lülita WYSIWYG-redaktorile';
  @override
  String get switchToSourceTooltip => 'Lülita Markdowni allikale';
  @override
  String get switchToSourceLabel => 'Lähe';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Välimus ja lugemine';
  @override
  String get settingsSectionEditor => 'Redaktor';
  @override
  String get settingsEditorLook => 'Redaktori välimus';
  @override
  String get settingsEditorTidy => 'Markdowni korrastamine';
  @override
  String get settingsSectionReminders => 'Meeldetuletused';
  @override
  String get keyboardShortcutsTitle => 'Klaviatuuri lühendid';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Kogu $name';
  @override
  String get settingsGroupLibraryHint => 'kehtib ainult selle kogu puhul';
  @override
  String get settingsGroupAppHint => 'kehtib kõigi kogude puhul';
  @override
  String get settingsAreaGeneral => 'Üldine';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Keel, teavitusala, uuendused' : 'Keel, uuendused';
  @override
  String get settingsAreaHelp => 'Abi ja info';
  @override
  String get settingsHelpHint =>
      'Käsud, Markdowni spikker, muudatuste logi, diagnostika';
  @override
  String get settingsAppearanceHint => 'Tekst, raamatud, koomiksid';
  @override
  String get settingsSectionDiagnostics => 'Diagnostika';
  @override
  String get settingsAreaJournal => 'Päevik ja kalender';
  @override
  String get settingsJournalHint => 'Sissekanded, sündmused, meeldetuletused';
  @override
  String get settingsAreaIndex => 'Indeks ja otsing';
  @override
  String get settingsIndexHint => 'PDF-id ja raamatud, indeksi parandamine';
  @override
  String get settingsSectionSearchMisses => 'Kui otsing ei leia märget';
  @override
  String get reindexSubtitle =>
      'Loeb märkmed kettalt uuesti. Proovi kõigepealt seda.';
  @override
  String get rebuildIndexSubtitle => 'Alustab nullist. Märkmeid ei puudutata.';
  @override
  String get settingsAreaTransfer => 'Import, teisendamine, eksport';
  @override
  String get settingsSectionImport => 'Import';
  @override
  String get settingsSectionConvert => 'Teisendamine';
  @override
  String get settingsSectionCalendars => 'Kalendrid';
  @override
  String get settingsScopeDevice => 'ainult selles seadmes';
  @override
  String get settingsScopeLibrary => 'selle kogu jaoks, kõigis seadmetes';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Kaustad ja aadressid';
  @override
  String get settingsAreaTrashHistory => 'Prügikast ja ajalugu';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Vajab ühendatud füüsilist klaviatuuri';
  @override
  String get settingsSectionUpdates => 'Uuendused';
  @override
  String get autoUpdateTitle => 'Automaatsed uuendused';
  @override
  String get autoUpdateSubtitle =>
      'Kontrolli GitHub Releases uuendusi käivitamisel ja iga 6 tunni järel';
  @override
  String get checkForUpdatesTitle => 'Otsi uuendusi';
  @override
  String updateAvailableMessage(Object version) => 'Niman $version on saadaval';
  @override
  String get updateUpToDate => 'Niman on ajakohane';
  @override
  String get updateNoneFound => 'Uut versiooni pole veel leitud';
  @override
  String get updateCheckFailed => 'Uuenduste kontroll ebaõnnestus';
  @override
  String get updateInstallerStarted => 'Paigaldusprogramm käivitati';
  @override
  String updateDownloading(Object percent) => 'Allalaadimine… $percent%';
  @override
  String get updateLater => 'Hiljem';
  @override
  String get updateInstallPermissionTitle => 'Luba värskenduse paigaldamine';
  @override
  String get updateInstallPermissionBody =>
      'Android küsib ühe korra, enne kui Niman saab oma värskendusi '
      'paigaldada. Lülita Nimani jaoks sisse „Luba sellest allikast“ ja tule '
      'tagasi: paigaldus jätkub.';
  @override
  String get updateOpenSettings => 'Ava seaded';
  @override
  String get updateInstallerFailed => 'Paigaldajat ei õnnestunud avada';
  @override
  String get updateInstallPermissionMissing =>
      'Värskendust ei saa installida enne, kui Nimanil on luba '
      'rakendusi installida. Allalaaditud fail jääb alles: „Laadi '
      'alla“ installib selle ilma uuesti allalaadimata.';
  @override
  String get updateReleasePage => 'Väljalaske leht';
  @override
  String get updateTestingBuild =>
      'Testversioonid ei uuenda end ise: paigalda järgmine käsitsi.';
  @override
  String get updateFromAppStore => 'App Store hoiab Nimani ajakohasena.';
  @override
  String get updateFromReleasePage =>
      'Arvutis Niman ennast ise ei uuenda: laadi uus versioon GitHubist '
      'alla ja paigalda see nii, nagu paigaldasid selle.';
  @override
  String get settingsSpellCheckTitle => 'Õigekirjapide';
  @override
  String get settingsSpellCheckSubtitle =>
      'Allkirjeldab õigekirjavigad kirjutamisel.';
  @override
  String get spellCheckDictionaryTitle => 'Sõnaraamat';
  @override
  String get spellCheckDictionarySystem => 'Süsteemi vaike';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Sõnaraamatute valik';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Valige kõik keeled, milles kogu on kirjutatud. Sõna läbib, kui üks '
      'valitud sõnaraamatutest seda tunneb; ilma valikuta otsustab süsteemi '
      'keel.';
  @override
  String get spellCheckNoDictionaries =>
      'Selles süsteemis ei leitud sõnaraamatuid.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Õigekirjapide';
  @override
  String get spellCheckTitle => 'Õigekiri';
  @override
  String get spellCheckEmpty => 'Õigekirjavigade pole.';
  @override
  String get spellLanguageLabel => 'Märkme keel';
  @override
  String get spellLanguageAuto => 'Teegi keeled';
  @override
  String get spellLanguageMissing =>
      'Selle keele sõnastikku pole: märget ei kontrollita.';
  @override
  String get spellCheckUnavailable =>
      'hunspell pole selles süsteemis installitud.';
  @override
  String get spellCheckNoSuggestions => 'Soovitused puuduvad';
  @override
  String spellCheckCount(int count) => '$count kontrollimiseks';
  @override
  String spellCheckLine(int line) => 'rida $line';
  @override
  String get addWordToDictionary => 'Lisa sõnaraamatusse';
  @override
  String get spellCheckIgnore => 'Eira';

  @override
  String indentWidthValue(int spaces) => '$spaces tühikut';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Heledus';
  @override
  String get themeBrightnessSubtitle => 'Hele, tume või seadme seadistus';
  @override
  String get themeBrightnessSystem => 'Süsteem';
  @override
  String get themeBrightnessDay => 'Hele';
  @override
  String get themeBrightnessNight => 'Tume';
  @override
  String get themeTitle => 'Teema';
  @override
  String get themePaletteSystem => 'Süsteem';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Teemad';
  @override
  String get themesInUse => 'Kasutusel';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Uus teema';
  @override
  String get themeNewName => 'Nimi';
  @override
  String get themeNewStartFrom => 'Alusta';
  @override
  String get themeNewRandom => 'Juhuslikud värvid';
  @override
  String get themeNameTaken => 'Selle nimega teema on juba olemas';
  @override
  String themeDeleteBody(String name) =>
      'Kas kustutada „$name“? Selle värvid kaovad jäädavalt.';
  @override
  String get themeDuplicate => 'Dubleeri';
  @override
  String get themeMenuTooltip => 'Teema toimingud';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Muuda';
  @override
  String get themeEditorTitle => 'Muuda teemat';
  @override
  String get themeEditorChrome => 'Kasutajaliides';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Ülesannete loendid (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalender';
  @override
  String get calendarNewEvent => 'Uus sündmus';
  @override
  String get calendarAdd => 'Lisa';
  @override
  String get calendarEndOptional => 'Lõpp valikuline';
  @override
  String get calendarRemindMe => 'Tuleta meelde';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min enne';
  @override
  String get calendarLinePreview => 'Rida, nagu see kirjutatakse';
  @override
  String get calendarAddEvent => 'Lisa sündmus';
  @override
  String get calendarOpenInFile => 'Ava failis calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Meeldetuletus kell $time';
  @override
  String get calendarEndsNever => 'Ei lõpe kunagi';
  @override
  String calendarEndsOn(String date) => 'Lõpeb $date';
  @override
  String get calendarSkipAction => 'Jäta vahele';
  @override
  String get calendarScopeEditTitle => 'Muuda korduvat sündmust';
  @override
  String get calendarScopeDeleteTitle => 'Kustuta korduv sündmus';
  @override
  String get calendarScopeThis => 'See sündmus';
  @override
  String get calendarScopeFollowing => 'See ja järgmised sündmused';
  @override
  String get calendarScopeAll => 'Kõik sündmused';
  @override
  String get calendarEventDay => 'Päev';
  @override
  String get journalCalendarTitle => 'Kalender';
  @override
  String get journalCalendarNewTabTitle => 'Ava sissekanded uuel vahekaardil';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Kalendrist avatud sissekanne saab oma vahekaardi ega võta avatud '
      'märkme kohta. Telefonis jäävad kõik märkmed niikuinii '
      'avatuks.';
  @override
  String get journalEventTimesTitle => 'Sündmuste ajad';
  @override
  String get journalEventTimesSubtitle =>
      'Nagu faili kirjutatud või kellana sinu ajavööndis';
  @override
  String get journalEventTimesWritten => 'Nagu kirjutatud';
  @override
  String get journalEventTimesClock => 'Kell';
  @override
  String get themeEditorRolesHint =>
      'Iga värv on nimetatud nii, nagu seda nimetab eksporditud fail';
  @override
  String get themeEditorDiscardTitle => 'Loobu muudatustest';
  @override
  String get themeEditorDiscardBody => 'Muudetud värve ei salvestata';
  @override
  String get themeEditorDiscard => 'Loobu';
  @override
  String get themeEditorBadColor => 'Kasuta #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Ekspordi';
  @override
  String themeExportDone(String where) => 'Teema eksporditud asukohta $where';
  @override
  String themeFileFailed(String error) => 'Teemat ei saanud teisaldada: $error';
  @override
  String get themeImport => 'Impordi';
  @override
  String get themeImportInvalid => 'See fail ei ole Niman teema';
  @override
  String themeImportVersion(int version) =>
      'See teema on uuemast Nimanist (versioon $version)';
  @override
  String themeImportBadRole(String role) =>
      'Fail ei anna värve rollile „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Kasutajaliidese teksti suurus';
  @override
  String get uiTextScaleSubtitle =>
      'Puus, kaardid ja dialoogid; süsteemi seadistuse kohal';
  @override
  String get noteTextScaleTitle => 'Märgiste teksti suurus';
  @override
  String get noteTextScaleSubtitle =>
      'Redaktor ja eelvaade on alati sünkroonis';
  @override
  String get sourceFontTitle => 'Lähteteksti redaktori font';
  @override
  String get sourceFontSubtitle =>
      'Font, milles lähteteksti paneel on; eelvaade jätab märkme oma fondi';
  @override
  String get sourceFontMonospace => 'Ühe laiusega';
  @override
  String get sourceFontSansSerif => 'Ilma seriifideta';
  @override
  String get sourceFontSerif => 'Seriifidega';
  @override
  String get epubLookTitle => 'Raamatute välimus';
  @override
  String get epubLookSubtitle =>
      'EPUB-raamatute teema, font ja teksti suurus, märkmetest eraldi';
  @override
  String get epubSameAsApp => 'Nagu rakendus';
  @override
  String get epubFontTitle => 'Font';
  @override
  String get epubFontSerif => 'Seriifidega';
  @override
  String get epubFontSans => 'Seriifideta';
  @override
  String get epubFontMono => 'Püsisammuga';
  @override
  String get epubTextSizeTitle => 'Teksti suurus';
  @override
  String get epubScopeThis => 'See raamat';
  @override
  String get epubScopeAll => 'Kõik raamatud';
  @override
  String get epubScopeThisHint =>
      'Siin muudetu kehtib ainult selle raamatu kohta';
  @override
  String get epubScopeAllHint => 'Raamatutele, millel pole oma valikuid';
  @override
  String get epubUseSharedLook => 'Kasuta kõigi raamatute väärtusi';
  @override
  String get epubThemeForAll => 'See kaart kehtib kõigi raamatute kohta';
  @override
  String get epubTwoPagesTitle => 'Kaks lehekülge laial ekraanil';
  @override
  String get epubHyphenateTitle => 'Poolitamine';
  @override
  String get epubHyphenateMissing => 'Selle raamatu keele jaoks pole';
  @override
  String get epubIndentTitle => 'Esimese rea taane';
  @override
  String get epubWeightTitle => 'Teksti paksus';
  @override
  String get epubWeightOnlyLiterata => 'Ainult Literataga';
  @override
  String get epubTabText => 'Tekst';
  @override
  String get epubTabParagraphs => 'Lõigud';
  @override
  String get epubTabPage => 'Lehekülg';
  @override
  String get epubLetterSpacingTitle => 'Tähtede vahe';
  @override
  String get epubWordSpacingTitle => 'Sõnade vahe';
  @override
  String get epubLineSpacingTitle => 'Reavahe';
  @override
  String get epubParagraphSpacingTitle => 'Lõikude vahe';
  @override
  String get epubMarginTitle => 'Veerised';
  @override
  String get epubColumnAsNotes => 'Nagu märkmetel';
  @override
  String get epubJustifyTitle => 'Rööpjoondatud tekst';
  @override
  String get epubSpacingNone => 'Puudub';
  @override
  String get epubResetTab => 'Lähtesta see kaart';
  @override
  String get epubColumnFull => 'Tekst täidab juba ekraani';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% raamatust · peatükk $chapter/$chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Peatükk ≈ $chapter · Raamat ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Näita edenemist raamatus';
  @override
  String get epubProgressShowTime => 'Näita järelejäänud aega';
  @override
  String get epubProgressShowChapter => 'Näita edenemist peatükis';
  @override
  String get epubMoreTooltip => 'Veel selle raamatu jaoks';

  @override
  String get epubEditAction => 'Redigeeri teksti';

  @override
  String get epubEditFromHere => 'Redigeeri siit alates';

  @override
  String get epubEditPreviousChapter => 'Eelmine peatükk';

  @override
  String get epubEditNextChapter => 'Järgmine peatükk';

  @override
  String get epubEditChecking =>
      'Kontrollitakse, kas seda raamatut saab redigeerida…';

  @override
  String get epubEditNeedsLibrary =>
      'Raamatu redigeerimiseks lisa see kogusse.';

  @override
  String get epubEditProtected =>
      'See raamat on kaitstud (DRM): seda ei saa redigeerida.';

  @override
  String get epubEditSigned =>
      'See raamat on kirjastaja allkirjastatud: muudatus rikuks allkirja.';

  @override
  String get epubEditUnsupportedZip =>
      'Selle raamatu fail on ehitatud nii, et seda ei saa turvaliselt ümber '
      'kirjutada.';

  @override
  String get epubEditNotABook => 'See fail ei ole EPUB-raamat.';

  @override
  String get epubEditUnreadable =>
      'Seda raamatut ei õnnestunud kontrollimiseks lugeda.';

  @override
  String epubEditLocked(String reason) => 'Ainult lugemiseks: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Seda peatükki ei saa redigeerida: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Muudatusi pole'
      : count == 1
      ? '1 lõik muudetud'
      : '$count lõiku muudetud';

  @override
  String get epubEditDraftKept => 'Mustand salvestatud sellesse seadmesse';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 lõik salvestamata' : '$count lõiku salvestamata';

  @override
  String get epubEditStripMerged =>
      'Raamat muutus pärast seda, kui sa need muudatused kirjutasid. Neid '
      'rakendati uuesti seal, kus tekst on sama.';

  @override
  String get epubEditContinue => 'Jätka redigeerimist';

  @override
  String get epubEditDiscard => 'Loobu';

  @override
  String get epubEditDiscardTitle => 'Kas loobuda muudatustest?';

  @override
  String get epubEditDiscardBody =>
      'Selle raamatu salvestamata muudatused lähevad kaotsi. Seda ei saa '
      'tagasi võtta.';

  @override
  String epubEditUnplacedBanner(int count) =>
      '$count sinu lõiku ei õnnestunud muudetud raamatus paigutada';

  @override
  String get epubEditShow => 'Kuva';

  @override
  String get epubEditUnplacedTitle => 'Lõigud, mida ei õnnestunud paigutada';

  @override
  String get epubEditUnplacedBody =>
      'Raamat muutus pärast nende kirjutamist. Need hoitakse siin, kuni paned '
      'need õigesse kohta või loobud neist.';

  @override
  String get epubEditCopy => 'Kopeeri';

  @override
  String get epubEditDismiss => 'Aldesta';

  @override
  String get epubEditBookChanged =>
      'Raamat muutus kettal pärast avamist. Seda loetakse uuesti.';

  @override
  String get epubEditLoadFailed =>
      'Seda peatükki ei õnnestunud redigeerimiseks avada.';

  @override
  String epubEditEditorLabel(String chapter) => 'Redigeeritakse: $chapter';

  @override
  String get epubEditLineBreak => 'Reavahetus lõigus';

  @override
  String get epubEditNewParagraph => 'Uus lõik';

  @override
  String get epubEditLeaveTitle => 'Kas lahkuda salvestamata muudatustega?';

  @override
  String get epubEditLeaveBody =>
      'Su muudatused ei ole veel raamatusse salvestatud. Hoia neid mustandina '
      'selles seadmes, et hiljem jätkata, või loobu neist: seda ei saa tagasi '
      'võtta.';

  @override
  String get epubEditLeaveKeep => 'Hoia mustandit ja lahku';

  @override
  String get epubEditPreviousChange => 'Eelmine muudatus';

  @override
  String get epubEditNextChange => 'Järgmine muudatus';

  @override
  String get epubEditNoChangeToShow =>
      'Tekstis pole midagi näidata: ülejäänud muudatused on lõigud, mille sa '
      'eemaldasid.';

  @override
  String get epubEditReadTooltip =>
      'Tagasi lugemise juurde. Sinu muudatused jäävad mustandina sellesse '
      'seadmesse.';

  @override
  String get epubEditSaveTooltip =>
      'Vaata muudatused üle ja salvesta need siis raamatusse';

  @override
  String get epubEditCancelTooltip =>
      'Lahku redaktorist. Kui on muudatusi, otsustad sina, mis nendega juhtub.';

  @override
  String get epubReplaceTitle => 'Asenda raamatus';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Tulemusi: $hits · peatükke: $chapters';

  @override
  String epubReplaceChosen(int count) => 'valitud: $count';

  @override
  String get epubReplaceChooseAll => 'Vali kõik tulemused';

  @override
  String get epubReplaceScope =>
      'Otsitakse pealkirjadest, lõikudest, loendi üksustest, tsitaatidest ja '
      'joonealustest märkustest; mitte tabelitest ega koodist.';

  @override
  String epubReplaceButton(int count) => 'Asenda valitud ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ asemele tuleb „$after“';

  @override
  String epubReplaceDone(int count) => 'Asendatud: $count.';

  @override
  String epubReplaceLeft(int count) => 'Asendamata: $count';

  @override
  String get epubReplaceWhyLocked => 'tekstis, mida ei saa redigeerida';

  @override
  String get epubReplaceWhyChanged => 'tekst on vahepeal muutunud';

  @override
  String get epubReplaceWhyEmpties => 'lõigust ei jääks midagi järele';

  @override
  String get epubReplaceWhyLink => 'link jääks tekstita';

  @override
  String get epubReplaceWhyUnwritable => 'sõnu ei saa sinna kirjutada';

  @override
  String get epubReplaceWhyUnopened => 'peatükki ei õnnestunud avada';

  @override
  String get epubLockBytes => 'selle teksti ei saa baithaaval tagasi kirjutada';

  @override
  String get epubLockNotXml => 'peatükk ei ole korrektselt vormistatud';

  @override
  String get epubLockNoBody => 'peatükil puudub põhiosa';

  @override
  String get epubLockNotTraced => 'selle kohta raamatus ei leitud';

  @override
  String get epubLockSeveralElements =>
      'see koosneb mitmest raamatu elemendist';

  @override
  String get epubLockMergedCells => 'tabel ühendatud lahtritega';

  @override
  String get epubLockNestedTable => 'tabel tabeli sees';

  @override
  String get epubLockUnevenRows =>
      'tabel, mille ridades on erinev arv lahtreid';

  @override
  String get epubLockSvg => 'vektorjoonis';

  @override
  String get epubLockFormula => 'valem';

  @override
  String get epubLockForeign =>
      'selles on element, mida tekst ei suuda säilitada';

  @override
  String get epubLockMissingPicture => 'pilt, mida raamatus ei ole';

  @override
  String get epubLockCode => 'kood';

  @override
  String get epubLockTerm => 'definitsiooniloendi termin';

  @override
  String get epubLockCallout => 'esiletõstetud kast või diagramm';

  @override
  String get epubLockTextAfterList => 'sõnad pesastatud loendi järel';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML-plokk';

  @override
  String get epubLockLinkDefinition => 'viite definitsioon';

  @override
  String get epubLockColumns => 'veerud';

  @override
  String get epubLockAppBlock => 'plokk, mida raamat ei saa sisaldada';

  @override
  String get epubLockContents => 'raamatu sisukord';

  @override
  String epubFailNotStorable(String what) =>
      'Raamat ei saa seda salvestada: $what.';

  @override
  String get epubFailNoteAdded =>
      'Joonealust märkust ei saa lisada: peatüki joonealused märkused '
      'kuuluvad raamatule.';

  @override
  String get epubFailNoteStillCited =>
      'Joonealuse märkuse tekst eemaldati, kuigi peatükk viitab sellele '
      'endiselt.';

  @override
  String get epubFailDanglingNote =>
      'On viide joonealusele märkusele, mida ei ole olemas.';

  @override
  String get epubFailTableColumns =>
      'Tabeli veerge ei saa lisada ega eemaldada.';

  @override
  String get epubFailTableAlignment =>
      'Tabeli veergudele ei saa joondust määrata.';

  @override
  String get epubFailTaskBox =>
      'Märkeruutu ei saa loendi punktile lisada ega sellelt eemaldada.';

  @override
  String get epubFailKindChange => 'Plokist ei saa teha seda liiki plokki.';

  @override
  String get epubFailNoPlace => 'Peatükis pole sellele plokile kohta.';

  @override
  String get epubFailFormatting => 'Selle lõigu vormingut ei saa muuta.';

  @override
  String get epubFailRunsMerge =>
      'Selle eemaldamine liidaks teksti mõlemal pool üheks lõiguks.';

  @override
  String get epubFailItemShape =>
      'Loendi punkt või joonealune märkus saab sisaldada ainult ühte plokki.';

  @override
  String get epubFailEmptyChapter => 'Peatükile ei jääks teksti.';

  @override
  String get epubFailUnreadable =>
      'Raamatu plokki ei õnnestunud turvaliselt lugeda.';

  @override
  String get epubFailMismatch =>
      'Peatükk ei loeks tagasi nii, nagu see kirjutati.';

  @override
  String get epubFailMalformed => 'Peatükk ei oleks korrektselt vormistatud.';

  @override
  String get epubEditElsewhere => 'Seda raamatut redigeeritakse mujal.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 lõik muudetud raamatus „$book“'
      : '$count lõiku muudetud raamatus „$book“';

  @override
  String get epubReviewWorking => 'Sinu muudatusi loetakse…';

  @override
  String get epubReviewKindChanged => 'Muudetud';

  @override
  String get epubReviewKindReformatted => 'Vorming muudetud';

  @override
  String get epubReviewKindAdded => 'Lisatud';

  @override
  String get epubReviewKindRemoved => 'Eemaldatud';

  @override
  String get epubReviewKindMoved => 'Liigutatud';

  @override
  String get epubReviewBefore => 'Enne';

  @override
  String get epubReviewAfter => 'Pärast';

  @override
  String get epubReviewUndo => 'Võta see muudatus tagasi';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 märgis sinu märkmetes uuendatakse'
      : '$count märgist sinu märkmetes uuendatakse';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 märgis jääb oma märkme juurde, raamatus pole sellele enam kohta'
      : '$count märgist jääb oma märkmete juurde, raamatus pole neile enam '
            'kohta';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 esiletõst järgib teksti'
      : '$count esiletõstu järgivad teksti';

  @override
  String epubReviewAnnotations(int count) =>
      count == 1 ? '1 märkus järgib teksti' : '$count märkust järgivad teksti';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 järjehoidja järgib teksti'
      : '$count järjehoidjat järgivad teksti';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 viide sellele raamatule uuendatakse'
      : '$count viidet sellele raamatule uuendatakse';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 lõigul pole raamatus enam kohta. Selle esiletõst jääb märkmesse.'
      : '$count lõigul pole raamatus enam kohta. Nende esiletõstud jäävad '
            'märkmetesse.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 tsitaat, mida märkmetes muutsid, jäetakse nii, nagu see on.'
      : '$count tsitaati, mida märkmetes muutsid, jäetakse nii, nagu need on.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 märget ei õnnestunud lugeda. Salvestamisel proovitakse uuesti.'
      : '$count märget ei õnnestunud lugeda. Salvestamisel proovitakse uuesti.';

  @override
  String get epubReviewTrash =>
      'Raamat sellisena, nagu see oli, läheb prügikasti, kust saad selle '
      'taastada.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sünkroonimine saadab kogu faili uuesti ($size).';

  @override
  String get epubReviewNoTrash =>
      'Prügikast on välja lülitatud: raamatu algse kujuni ei ole tagasiteed.';

  @override
  String get epubReviewNoTrashConfirm => 'Salvesta ilma tagasiteeta';

  @override
  String get epubReviewCannot => 'Seda lõiku ei saa kirjutada';

  @override
  String get epubReviewGoTo => 'Mine lõigu juurde';

  @override
  String get epubReviewSave => 'Salvesta raamatusse';

  @override
  String get epubReviewDiscardAll => 'Loobu kõigest';

  @override
  String get epubReviewKeepWriting => 'Jätka kirjutamist';

  @override
  String get epubCoverMenu => 'Määra kaas…';

  @override
  String get epubCoverTitle => 'Määra kaas';

  @override
  String get epubCoverCurrent => 'Praegune kaas';

  @override
  String get epubCoverNew => 'Uus kaas';

  @override
  String get epubCoverChoose => 'Vali pilt…';

  @override
  String get epubCoverFromLibrary => 'Raamatukogust…';

  @override
  String get epubCoverPaste => 'Kleebi pilt';

  @override
  String get epubCoverLink => 'Pildi aadress';

  @override
  String get epubCoverClipboardEmpty => 'Lõikelaual ei ole pilti.';

  @override
  String get epubCoverNotAPicture =>
      'See ei ole pilt, mida Niman oskab lugeda.';

  @override
  String get epubCoverTooLarge => 'See pilt on liiga suur.';

  @override
  String get epubRewriteUnsaved =>
      'Seda raamatut muudetakse või on selles salvestamata muudatusi. '
      'Salvesta need või loobu neist ja proovi siis uuesti.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Raamat muutus vahepeal kettal ja midagi ei kirjutatud. Proovi uuesti.';

  @override
  String get epubCoverSet => 'Kaas on määratud.';

  @override
  String get epubCoverSetTrash =>
      'Kaas on määratud. Raamat sellisena, nagu see oli, on prügikastis.';

  @override
  String get epubDetailsMenu => 'Muuda andmeid…';

  @override
  String get epubDetailsTitle => 'Muuda andmeid';

  @override
  String get epubDetailsTitleMissing => 'Raamatul peab olema pealkiri.';

  @override
  String get epubDetailsAddAuthor => 'Lisa autor';

  @override
  String get epubDetailsSortedAs => 'Järjestatakse kui';

  @override
  String get epubDetailsNumber => 'Number';

  @override
  String get epubDetailsNumberWrong => 'Kirjuta arv, näiteks 3 või 2.5.';

  @override
  String get epubDetailsYear => 'Aasta';

  @override
  String get epubDetailsYearWrong => 'Kirjuta aasta numbritega, näiteks 1923.';

  @override
  String get epubDetailsPublisher => 'Kirjastus';

  @override
  String get epubDetailsLanguageWrong =>
      'Kirjuta keelekood, näiteks et, en või pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikaator: $id';

  @override
  String get epubDetailsSubjects => 'Teemad';

  @override
  String get epubDetailsAddSubject => 'Lisa teema';

  @override
  String get epubDetailsDescriptionNote =>
      'Sellel kirjeldusel on vormindus, mis läheb muutmisel kaotsi.';

  @override
  String get epubDetailsSavedTrash =>
      'Raamatusse salvestatud. Raamat sellisena, nagu see oli, on '
      'prügikastis.';

  @override
  String get epubContentsDamaged =>
      'Selle raamatu sisukord on vigases failis ja seda ei saa muuta.';

  @override
  String get epubContentsEdit => 'Muuda sisukorda';

  @override
  String get epubContentsNone => 'Sellel raamatul ei ole sisukorda.';

  @override
  String get epubContentsAddHere => 'Lisa kirje siia';

  @override
  String get epubContentsFind => 'Leia tekstist pealkirjad';

  @override
  String get epubContentsNoHeadings =>
      'Tekstis ei ole pealkirju, mida sisukorras juba poleks.';

  @override
  String get epubContentsNote =>
      'Kirje eemaldamine ei eemalda peatükki: tekst, esiletõsted ja lingid '
      'jäävad oma kohale.';

  @override
  String get epubContentsNotShown =>
      'Lugedes ei näidata: sel pole pealkirja või pole midagi avada.';

  @override
  String get epubContentsFromText => 'Tekstist';

  @override
  String get epubContentsDiffers =>
      'Sellel raamatul on kaks sisukorda, uuematele ja vanematele '
      'lugeritele, ja need ei ühti. Pärast salvestamist ühtivad.';

  @override
  String get epubContentsOnlyStart =>
      'Selles peatükis ei saa midagi märgistada, seega avaneb kirje selle '
      'algusest.';

  @override
  String get epubContentsEmpty => 'Sisukorras peab olema vähemalt üks kirje.';

  @override
  String epubContentsLevel(int level) => 'Tase $level';

  @override
  String get shelfDescriptionMore => 'Näita rohkem';

  @override
  String get shelfDescriptionLess => 'Näita vähem';

  @override
  String get epubReviewUnplacedNote => 'Paigutamata: jääb sinu mustandisse';

  @override
  String get epubReviewEmpty => 'Salvestada pole midagi.';

  @override
  String get epubReviewBroken => 'Muudatusi ei õnnestunud üle vaadata.';

  @override
  String get epubReviewBrokenChanged =>
      'Raamat muutus kettal. Mine tagasi redaktori juurde: raamat loetakse '
      'uuesti.';

  @override
  String get epubSaving => 'Salvestamine…';

  @override
  String get epubSaved => 'Raamatusse salvestatud.';

  @override
  String get epubSaveChanged =>
      'Raamat muutus kettal, kui kirjutasid. Sinu muudatused rakendati selle '
      'uuele tekstile: vaata need üle ja salvesta uuesti.';

  @override
  String get epubSaveUnverified =>
      'Uus raamat ei ühtinud vanaga, seega ei muudetud midagi.';

  @override
  String get epubSaveRefused =>
      'Seda raamatut ei saa enam redigeerida, seega ei muudetud midagi.';

  @override
  String get epubSaveUnwritable =>
      'Raamatut ei õnnestunud kirjutada: ruumi või luba pole. Midagi ei '
      'muudetud.';

  @override
  String get epubSaveStale =>
      'Tekst muutus muudatuste kontrollimise ajal. Vaata need üle ja salvesta '
      'uuesti.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Raamat on salvestatud, aga 1 märget ei õnnestunud uuendada.'
      : 'Raamat on salvestatud, aga $count märget ei õnnestunud uuendada.';

  @override
  String get epubSaveTryAgain => 'Proovi uuesti';

  @override
  String get epubSaveUnexpected =>
      'Raamatut ei õnnestunud salvestada. Midagi ei muudetud; üksikasjad on '
      'logis.';

  @override
  String get epubShowControlsHint => 'Näita juhtnuppe';
  @override
  String get epubStatusClockTitle => 'Kell täisekraanil';
  @override
  String get epubStatusBatteryTitle => 'Aku täisekraanil';
  @override
  String get epubStatusSubtitle => 'Raamatu lugemisel täisekraanil';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Loe ette';
  @override
  String get readAloudFromHere => 'Loe siit ette';
  @override
  String get readAloudStop => 'Lõpeta ettelugemine';
  @override
  String get readAloudPrevious => 'Eelmine lõik';
  @override
  String get readAloudNext => 'Järgmine lõik';
  @override
  String get readAloudPause => 'Paus';
  @override
  String get readAloudResume => 'Jätka';
  @override
  String readAloudSpeed(String speed) => 'Kiirus $speed';
  @override
  String get readAloudSpeedTitle => 'Kiirus';
  @override
  String get readAloudVoice => 'Hääl';
  @override
  String get readAloudVoiceTitle => 'Hääl ja kiirus';
  @override
  String readAloudVoiceNumber(int n) => 'Hääl $n';
  @override
  String get readAloudDefault => 'Vaikehääl';
  @override
  String get readAloudLanguage => 'Keel';
  @override
  String get readAloudFromBook => 'raamatust';
  @override
  String get readAloudOnDevice => 'seadmes';
  @override
  String get readAloudNeedsNetwork => 'vajab võrku';
  @override
  String readAloudListen(String voice) => 'Kuula: $voice';
  @override
  String get readAloudSettings => 'Kõnesünteesi seaded';
  @override
  String get readAloudBackToVoice => 'Tagasi hääle juurde';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · lõik $paragraph/$paragraphs';
  @override
  String get readAloudPaused => 'Peatatud';
  @override
  String get readAloudDeviceVoice => 'seadme hääl';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Keele $language jaoks pole häält';
  @override
  String readAloudNoVoiceBody(String language) =>
      'See raamat on keeles $language, kuid seadmel pole selle jaoks häält. '
      'Saad selle paigaldada süsteemi kõnesünteesi seadetes või lasta raamatut '
      'lugeda vaikehäälega.';
  @override
  String get readAloudUseDefault => 'Kasuta vaikehäält';
  @override
  String get readAloudInstallVoice => 'Paigalda hääl';
  @override
  String get readAloudSample => 'Nii loeb see hääl.';
  @override
  String get readAloudChannel => 'Ettelugemine';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Viide formaat';
  @override
  String get linkTypeSubtitle => 'Mida viide nupp redaktorisse kirjutab';
  @override
  String get linkTypeWikilink => 'Viikiviide';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Värskenda lingid ümbernimetamisel või teisaldamisel';
  @override
  String get linkUpdateSubtitle =>
      'Mis juhtub linkidega, mis viitavad ümber nimetatud või teisaldatud '
      'märkmele või kaustale';
  @override
  String get linkUpdateAutomatic => 'Automaatselt';
  @override
  String get linkUpdateAsk => 'Küsi iga kord';
  @override
  String get linkUpdateNever => 'Mitte kunagi';
  @override
  String get linkUpdateAskTitle => 'Kas värskendada lingid?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Teisaldatule viitavad märkmed: $notes. Kas värskendada nende lingid?';
  @override
  String get linkUpdateConfirm => 'Värskenda';
  @override
  String get linkUpdateKeep => 'Jäta muutmata';
  @override
  String get newItemLocationTitle => 'Uued märkmed ja kaustad luuakse siia';
  @override
  String get newItemLocationRoot => 'Biblioteka juur';
  @override
  String get newItemLocationOpenNote => 'Avatud märkme kaust';
  @override
  String get indentWidthTitle => 'Taande laius';
  @override
  String get indentWidthSubtitle =>
      'Taande iga taseme lisandatud tühikute arv redaktoris';
  @override
  String get languageTitle => 'Keel';
  @override
  String get languageSubtitle => 'Rakenduse enda teksti keel';
  @override
  String get languageSystem => 'Süsteem';
  @override
  String get weekStartTitle => 'Nädala esimene päev';
  @override
  String get weekStartSubtitle =>
      'Millest kalendrid nädalat alustavad. Vaikimisi süsteemi oma; siin '
      'valitud päev kehtib kogu teegi seadmetes.';
  @override
  String get weekStartSystem => 'Süsteem';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Lisa element';
  @override
  String get listAddTooltip => 'Lisa element';
  @override
  String get listEmpty => 'Elemente veel pole';
  @override
  String get listDragHandleLabel => 'Muuda elemendi järjekorda';
  @override
  String get shoppingListName => 'Ostunimekiri';
  @override
  String get checklistName => 'Kontrollnimekiri';
  @override
  String get shoppingQuantityLabel => 'Kogus';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Salvestisi veel pole';
  @override
  String get audioRecord => 'Salvesta';
  @override
  String get audioStop => 'Peata';
  @override
  String get audioPlay => 'Esita';
  @override
  String get audioDelete => 'Kustuta salvestis';
  @override
  String get audioImport => 'Impordi helifail';
  @override
  String get audioRecording => 'Salvestamine…';
  @override
  String get audioPermissionDenied =>
      'Mikrofoni luba keelatud — salvestamiseks on see vajalik.';
  @override
  String get newAudioNoteTitle => 'Uus häälmärge';
  @override
  String get newAudioNoteDefault => 'Minu salvestis';
  @override
  String get showAudioTooltip => 'Kuva salvestised';
  @override
  String get audioMessageHint => 'Kirjuta märge…';
  @override
  String get audioSend => 'Saada';
  @override
  String get audioRename => 'Muuda salvestise nime';
  @override
  String get audioDescriptionHint => 'Kirjelda seda salvestist…';
  @override
  String get audioEditDescription => 'Muuda kirjeldust';
  @override
  String get audioCopyDescription => 'Kopeeri kirjeldus';
  @override
  String get audioDescriptionCopied => 'Kirjeldus kopeeritud';
  @override
  String get audioDeleteNote => 'Kustuta märge';
  @override
  String get audioEditNote => 'Muuda märget';
  @override
  String get audioPause => 'Paus';
  @override
  String get audioSpeed => 'Taasesituskiirus';
  @override
  String get audioEditTitle => 'Muuda pealkirja';
  @override
  String get audioTitleHint => 'Anna salvestisele pealkiri…';
  @override
  String audioUntitled(int n) => 'Salvestis $n';
  @override
  String get audioMoreActions => 'Rohkem toiminguid';
  @override
  String get audioDiscardRecording => 'Loobu salvestisest';
  @override
  String get audioPauseRecording => 'Peata salvestamine';
  @override
  String get audioResumeRecording => 'Jätka salvestamist';
  @override
  String get audioRecordingPaused => 'Peatatud';
  @override
  String get audioSavingRecording => 'Salvestamine…';

  @override
  String get audioSlideUpToLock => 'Lukustamiseks libista üles';
  @override
  String get audioPlayFailed => 'Heli ei õnnestunud esitada';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Kiirmärge';
  @override
  String get trayOpen => 'Ava Niman';
  @override
  String get trayQuit => 'Välju';
  @override
  String get closeToTrayTitle => 'Sule teavitusalale';
  @override
  String get closeToTraySubtitle =>
      'Akna × peidab Nimani ja jätab selle tööle, nii et meeldetuletused '
      'tulevad edasi. Väljumine ikooni menüüst.';
  @override
  String get shortcutNewTodo => 'Uus ülesanne';
  @override
  String get shortcutNewNote => 'Uus märge';
  @override
  String get shortcutNewList => 'Uus loetelu';
  @override
  String get shortcutNewAudio => 'Uus häälmärge';
  @override
  String get shortcutToggleSidebar => 'Kuva või peida filter';
  @override
  String get shortcutCloseTab => 'Sulge praegune märge';
  @override
  String get shortcutReopenTab => 'Ava suletud vahekaart uuesti';
  @override
  String get shortcutNextTab => 'Järgmine avatud märge';
  @override
  String get shortcutPreviousTab => 'Eelmine avatud märge';
  @override
  String get shortcutNoteBack => 'Tagasi';
  @override
  String get shortcutNoteForward => 'Edasi';
  @override
  String get shortcutEditorSection => 'Redaktoris';
  @override
  String get shortcutFormatSection => 'Vormindus';
  @override
  String get shortcutCursorSection => 'Kursor ja valik';
  @override
  String get cursorWordLeft => 'Sõna vasakule';
  @override
  String get cursorWordRight => 'Sõna paremale';
  @override
  String get cursorRowStart => 'Kuvatud rea algus';
  @override
  String get cursorRowEnd => 'Kuvatud rea lõpp';
  @override
  String get cursorLineStart => 'Rea algus';
  @override
  String get cursorLineEnd => 'Rea lõpp';
  @override
  String get cursorNoteStart => 'Märkme algus';
  @override
  String get cursorNoteEnd => 'Märkme lõpp';
  @override
  String get cursorParagraphUp => 'Eelmine lõik';
  @override
  String get cursorParagraphDown => 'Järgmine lõik';
  @override
  String get cursorPageUp => 'Leht üles';
  @override
  String get cursorPageDown => 'Leht alla';
  @override
  String get cursorDeleteWordBefore => 'Kustuta eelnev sõna';
  @override
  String get cursorDeleteWordAfter => 'Kustuta järgmine sõna';
  @override
  String get cursorDeleteToLineStart => 'Kustuta rea alguseni';
  @override
  String get cursorDeleteToLineEnd => 'Kustuta rea lõpuni';
  @override
  String cursorSelect(String what) => 'Vali: $what';
  @override
  String get shortcutFind => 'Otsing';
  @override
  String get shortcutReplace => 'Otsi ja asenda';
  @override
  String get shortcutSavingNote =>
      'Muudused salvestatakse automaatselt, seega salvestamise lühendit ei '
      'ole.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Laadimine…';
  @override
  String get noteStatusSaving => 'Salvestamine…';
  @override
  String get noteStatusUnsaved => 'Salvestamata';
  @override
  String get noteStatusSaved => 'Salvestatud';
  @override
  String get noteStatusError => 'Viga';
  @override
  String get noteStatusSaveFailed => 'Pole salvestatud · proovi uuesti';
  @override
  String get noteSaveFailedSnack =>
      'Märget ei õnnestunud salvestada. Niman proovib uuesti.';
  @override
  String get noteStatusGone => 'Pole kettal · salvesta uuesti';
  @override
  String get noteGoneSnack =>
      'Seda märget pole enam kettal. Selle tekst säilib siin – '
      'puudutage olekut, et see uuesti salvestada.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Märget „$name“ ei õnnestunud salvestada. Selle tekst säilib '
      'mälus.';
  @override
  String get noteChangedOnDisk =>
      'Teine programm muutis seda märget. See versioon on ajaloos alles.';
  @override
  String get noteNotText =>
      'See fail ei ole tekstimärge, seega ei saa Niman seda siin näidata.';
  @override
  String get noteReadAsWindows1252 =>
      'See fail ei ole UTF-8, seega loeti see Windows-1252-na. Salvestamisel '
      'kirjutatakse see UTF-8-na.';
  @override
  String get noteLoadFailed => 'Seda märget ei õnnestunud avada.';
  @override
  String get noteLoadMissing => 'Selle märke faili pole enam kettal.';
  @override
  String get noteLoadDenied => 'Nimanil pole luba seda märget lugeda.';
  @override
  String get noteLoadLocked =>
      'Teine programm kasutab seda märget. Proovi hetke pärast uuesti.';
  @override
  String wordCount(int count) => '$count sõna';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Sõnade eesmärk: $count / $goal';
  @override
  String get outlineTooltip => 'Struktuur';
  @override
  String get outlineNoHeadings => 'Pealkirju pole';
  @override
  String get outlineNoTitle => '(pealkirjata)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Rasvane';
  @override
  String get toolbarItalic => 'Kalded';
  @override
  String get toolbarStrikethrough => 'Läbijoonitud';

  @override
  String get toolbarHighlight => 'Esiletõst';
  @override
  String get toolbarSuperscript => 'Üleind';
  @override
  String get toolbarUnderline => 'Alljoonitud';
  @override
  String get toolbarLink => 'Viide';
  @override
  String get toolbarCode => 'Koodiplokk';
  @override
  String get toolbarImage => 'Sisesta pilt';
  @override
  String get toolbarTable => 'Tabel';

  @override
  String get toolbarColumns => 'Veerud';

  @override
  String get columnsLeft => 'Vasak veerg';

  @override
  String get columnsRight => 'Parem veerg';
  @override
  String get tableRow => 'Rida';
  @override
  String get tableColumn => 'Veerg';
  @override
  String get tableAddRowAbove => 'Lisa rida üles';
  @override
  String get tableAddRowBelow => 'Lisa rida alla';
  @override
  String get tableMoveRowUp => 'Liiguta rida üles';
  @override
  String get tableMoveRowDown => 'Liiguta rida alla';
  @override
  String get tableDuplicateRow => 'Kopeeri rida';
  @override
  String get tableDeleteRow => 'Kustuta rida';
  @override
  String get tableAddColumnLeft => 'Lisa veerg vasakule';
  @override
  String get tableAddColumnRight => 'Lisa veerg paremale';
  @override
  String get tableMoveColumnLeft => 'Liiguta veergu vasakule';
  @override
  String get tableMoveColumnRight => 'Liiguta veergu paremale';
  @override
  String get tableAlignLeft => 'Joonda vasakule';
  @override
  String get tableAlignCenter => 'Joonda keskele';
  @override
  String get tableAlignRight => 'Joonda paremale';
  @override
  String get tableDuplicateColumn => 'Kopeeri veerg';
  @override
  String get tableDeleteColumn => 'Kustuta veerg';
  @override
  String get tableSortAscending => 'Sordi veeru järgi (A → Z)';
  @override
  String get tableSortDescending => 'Sordi veeru järgi (Z → A)';
  @override
  String get tableAddRow => 'Lisa rida';
  @override
  String get tableAddColumn => 'Lisa veerg';
  @override
  String get cheatsheetTitle => 'Markdowni spikker';
  @override
  String get cheatsheetCopy => 'Kopeeri';
  @override
  String get cheatsheetCopied => 'Kopeeritud';
  @override
  String get copyCode => 'Kopeeri kood';
  @override
  String get codeCopied => 'Kood kopeeritud';
  @override
  String get cheatsheetInsert => 'Lisa märkmesse';
  @override
  String get cheatHeadings => 'Pealkirjad';
  @override
  String get cheatEmphasis => 'Paks, kaldkiri, läbikriipsutatud';
  @override
  String get cheatHtmlFormats => 'Allajoonitud, ülaindeks, alaindeks';
  @override
  String get cheatLists => 'Loendid';
  @override
  String get cheatChecklists => 'Kontrollnimekirjad';
  @override
  String get cheatQuotes => 'Tsitaadid';

  @override
  String get cheatCallouts => 'Esiletõstetud plokid';
  @override
  String get cheatLinks => 'Lingid';
  @override
  String get cheatWikilinks => 'Lingid märkmetele';
  @override
  String get cheatEmbeds => 'Pildid ja manused';
  @override
  String get cheatTags => 'Sildid';
  @override
  String get cheatInlineCode => 'Kood lauses';
  @override
  String get cheatCodeBlocks => 'Koodiplokid';
  @override
  String get cheatMath => 'Matemaatika';
  @override
  String get cheatTables => 'Tabelid';

  @override
  String get cheatColumns => 'Veerud';
  @override
  String get cheatFootnotes => 'Joonealused märkused';
  @override
  String get cheatRule => 'Horisontaaljoon';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB metaandmed';
  @override
  String get cheatTemplates => 'Mallide kohatäited';
  @override
  String get menuAddLink => 'Lisa link';
  @override
  String get menuAddExternalLink => 'Lisa väline link';
  @override
  String get menuOpenLink => 'Ava link';
  @override
  String get menuCopyLink => 'Kopeeri link';
  @override
  String get menuFormat => 'Vorming';
  @override
  String get menuParagraph => 'Lõik';
  @override
  String get menuInsert => 'Lisa';
  @override
  String get menuBody => 'Põhitekst';
  @override
  String get formatSubscript => 'Alaindeks';
  @override
  String get formatInlineCode => 'Kood';
  @override
  String get insertFootnote => 'Joonealune märkus';
  @override
  String get insertCallout => 'Esiletõstetud plokk';
  @override
  String get insertRule => 'Horisontaaljoon';
  @override
  String get insertCodeBlock => 'Koodiplokk';
  @override
  String get insertMathBlock => 'Matemaatikaplokk';
  @override
  String get menuHeadingWord => 'Pealkiri';
  @override
  String get toolbarHeading => 'Pealkiri';
  @override
  String get toolbarList => 'Loetelu';
  @override
  String get toolbarOrderedList => 'Numbreeritud loetelu';
  @override
  String get toolbarChecklist => 'Kontrollnimekiri';
  @override
  String get toolbarQuote => 'Tsitaat';
  @override
  String get toolbarIndent => 'Taande';
  @override
  String get toolbarOutdent => 'Tühista taande';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Tööriistad';
  @override
  String get formatPanelOpen => 'Vormindamise paneel';
  @override
  String get toolbarInlineMath => 'Valem real';
  @override
  String get toolbarEmbedNote => 'Põimi märge';
  @override
  String get formatPanelBack => 'Tagasi klaviatuurile';
  @override
  String get formatPanelBody => 'Tekst';
  @override
  String get formatPanelImage => 'Pilt';
  @override
  String get formatPanelNoImage =>
      'Väljaspool raamatukogu pole pilti kuhugi kopeerida';
  @override
  String get editorToolsTitle => 'Redaktori tööriistad';
  @override
  String get toolCountListTitle => 'Loenda loend';
  @override
  String get toolCountListSubtitle =>
      'Liidab kokku selle, mida read loetlevad, märkeloendina';
  @override
  String get toolCountListNeedsList =>
      'Selles märkmes pole loendit, mida loendada';
  @override
  String get tallySourceLabel => 'Loend';
  @override
  String get tallyCutLabel => 'Loe iga rida kui';
  @override
  String get tallyCutDash => 'Nimi - väärtused';
  @override
  String get tallyCutColon => 'Nimi: väärtused';
  @override
  String get tallyCutCommas => 'Komadega eraldatud väärtused';
  @override
  String get tallyCutWhole => 'Terve rida ühe väärtusena';
  @override
  String get tallySortLabel => 'Järjestus';
  @override
  String get tallySortCount => 'Kõige rohkem esimesena';
  @override
  String get tallySortAlphabetical => 'Tähestikuliselt';
  @override
  String get tallySortFirstSeen => 'Loendi järjekorras';
  @override
  String get tallyInsert => 'Lisa';
  @override
  String get tallyUpdate => 'Uuenda';
  @override
  String get tallyNothingToCount => 'Siin pole midagi loendada';
  @override
  String get headingDialogTitle => 'Pealkirja tase';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Redaktori tööriistapaneel';
  @override
  String get toolbarSettingsHint =>
      'Lohista järjekorra muutmiseks; silm kuvab või peidab nupu.';
  @override
  String get toolbarShowButton => 'Kuva';
  @override
  String get toolbarHideButton => 'Peida';
  @override
  String get toolbarResetOrder => 'Taasta vaikimisi';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Kuva eelvaadet';
  @override
  String get showEditorTooltip => 'Kuva redaktorit';
  @override
  String get noteModeEdit => 'Muuda';
  @override
  String get noteModeRead => 'Loe';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Otsi märgistest';
  @override
  String get searchModeWords => 'Sõnad';
  @override
  String get searchModeContains => 'Sisaldab';
  @override
  String get searchEmptyHint =>
      'Kirjuta, et raamatukogust otsida. Lisa filtreid, nt #silt, in:kaust või '
      'status:draft; nupp ? näitab süntaksit';
  @override
  String get searchTooShortHint => 'Kirjuta vähemalt 2 tähte';
  @override
  String get searchBooksTitle => 'Otsi PDF-idest ja raamatutest';
  @override
  String get searchBooksSubtitle =>
      'Loeb raamatukogu PDF- ja EPUB-failide teksti taustal, et '
      'otsing seda leiaks. See võtab minuteid kuni tunde ning sõnu '
      'hoitakse failis ainult sellel seadmel.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Loetud raamatud: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Ei õnnestunud lugeda: $count';
  @override
  String get searchBooksNone => 'Raamatukogus pole PDF- ega EPUB-faile';
  @override
  String get searchNoMatches => 'Tulemusi pole';
  @override
  String get searchLoadMore => 'Kuva rohkem';
  @override
  String get searchFiltersTooltip => 'Filtrid';
  @override
  String get searchFilterTag => 'Silt';
  @override
  String get searchFilterFolder => 'Kaust';
  @override
  String get searchFilterModifiedSince => 'Muudetud alates';
  @override
  String get searchFilterModifiedBefore => 'Muudetud enne';
  @override
  String get searchFilterCreatedSince => 'Loodud alates';
  @override
  String get searchFilterCreatedBefore => 'Loodud enne';
  @override
  String get searchFilterHasLinks => 'Sisaldab linke';
  @override
  String get searchFilterHasTasks => 'Sisaldab avatud ülesandeid';
  @override
  String get searchFilterType => 'Märkme liik';
  @override
  String get searchFilterLinksTo => 'Lingib märkmele';
  @override
  String get searchOrderRelevance => 'Asjakohasus';
  @override
  String get searchHelpTitle => 'Otsingu süntaks';
  @override
  String get searchHelpWords => 'Mõlemad sõnad; viimane ka sõna algusena';
  @override
  String get searchHelpPhrase => 'Täpne fraas';
  @override
  String get searchHelpNot => 'Ilma sõnata';
  @override
  String get searchHelpOr => 'Üks või teine (OR suurtähtedega)';
  @override
  String get searchHelpTag => 'Sisaldab silti';
  @override
  String get searchHelpField => 'Frontmatteri väli (sobib ka status = draft)';
  @override
  String get searchHelpFolder => 'Kausta sees';
  @override
  String get searchHelpDates =>
      'Muudetud või loodud: aasta, kuu või päev, märkidega > < >= <=';
  @override
  String get searchHelpCompare =>
      'märkmed omaduse arvu või kuupäeva järgi, ka 18..30';
  @override
  String get searchHelpSort =>
      'omaduse järjekorras; miinusega suurimad eespool';
  @override
  String get searchHelpLinks => 'Sisaldab linki teisele märkmele';
  @override
  String get searchHelpType => 'Seda liiki märkmed';
  @override
  String get searchHelpLinksTo => 'Märkmed, mis lingivad märkmele';
  @override
  String get searchHelpNotes =>
      'OR ühendab kaks sõna või kaks filtrit; sõna ja filtri vahel on see '
      'lihtsalt sõna OR.';
  @override
  String get searchInFolderAction => 'Otsi sellest kaustast';
  @override
  String get searchRecentTitle => 'Hiljutised otsingud';
  @override
  String get searchSavedTitle => 'Salvestatud otsingud';
  @override
  String get searchRemoveRecent => 'Eemalda hiljutistest otsingutest';
  @override
  String get searchSaveQuery => 'Salvesta see otsing';
  @override
  String get searchUnsaveQuery => 'Eemalda salvestatud otsingutest';
  @override
  String get searchSavedMoveToTop => 'Teisalda ülemiseks';
  @override
  String get searchStop => 'Peata';
  @override
  String searchScanning(int scanned, int total) =>
      'Otsin… $scanned / $total märget';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Esimesed $shown $total-st';
  @override
  String searchTasksAndEvents(int count) => 'Ülesanded ja sündmused · $count';
  @override
  String searchInBooks(int count) => 'Raamatutes · $count';
  @override
  String searchBookPage(String page) => 'Lehekülg $page';
  @override
  String searchNotes(int count) => 'Märkmed · $count';
  @override
  String searchMatches(int count) => count == 1 ? '1 vaste' : '$count vastet';
  @override
  String searchMatchesAtLeast(int count) => '$count+ vastet';
  @override
  String get searchMatchesFurther => 'Vasteid edasi';
  @override
  String get searchLookingInIndex => 'Otsin indeksi sõnadest…';
  @override
  String get searchInsideWords =>
      'Terveid sõnu ei leitud — näitan vasteid sõnade seest';
  @override
  String get searchNoWholeWords => 'Terveid sõnu ei leitud';
  @override
  String get searchInsideWordsScan => 'Otsi sõnade seest (loeb kõiki märkmeid)';
  @override
  String searchDidYouMean(String text) => 'Kas mõtlesid $text?';
  @override
  String searchGoal(String scope) => 'Eesmärk: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Asenda …';
  @override
  String get replaceInNoteAction => 'Asenda selle märgise sees …';
  @override
  String get replaceInThisNote => 'Asenda selle märgise sees';
  @override
  String get replaceWithLabel => 'Asenda';
  @override
  String get replaceCaseSensitive => 'Suur- ja väiketundlik';
  @override
  String get replaceWholeWordsHint =>
      'asendatakse ainult täpsed täissõnade vasted';
  @override
  String get replaceConfirm => 'Asenda';
  @override
  String get replaceCancel => 'Sulge';
  @override
  String get replaceUnavailable => 'Asendus hetkel ei ole saadaval';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'asendatakse teksti iga esinemine, ka sõnade sees';
  @override
  String get replaceRegexHint =>
      r'avaldist loetakse rida haaval; $1 lisab rühma';
  @override
  String replaceRegexInvalid(String message) => 'Sobimatu avaldis: $message';

  @override
  String get replaceRegexEmpty =>
      'Avaldis võib sobida tühja tekstiga ja asendaks kõikjal: tee see nii, '
      'et see sobiks mõne tekstiga';
  @override
  String replaceScopeCapped(int count) =>
      'esimeses $count leitud märkmes: eelvaade peatub seal, asendus ulatub '
      'igasse märkmesse';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Otsi märgisest';
  @override
  String get editorFindHint => 'Otsi';
  @override
  String get editorReplaceHint => 'Asenda';
  @override
  String get editorFindCaseTooltip => 'Suur- ja väiketundlik';
  @override
  String get editorFindWholeWordTooltip => 'Terved sõnad';
  @override
  String get editorFindRegexTooltip => 'Regulaaravaldis';
  @override
  String get editorFindInSelectionTooltip => 'Valikus';
  @override
  String get editorFindPreserveCaseTooltip => 'Säilita suurtähed';
  @override
  String get editorFindInvalidPattern => 'Kehtetu muster';
  @override
  String get editorFindPreviousTooltip => 'Eelmine tulemus';
  @override
  String get editorFindNextTooltip => 'Järgmine tulemus';
  @override
  String get editorFindCloseTooltip => 'Sulge otsing';
  @override
  String get readerFindListTooltip => 'Kõik vasted';
  @override
  String get readerContentsFilter => 'Filtreeri pealkirju';
  @override
  String get editorFindReplaceModeTooltip => 'Asendamisrežiim';
  @override
  String get editorReplaceOneTooltip => 'Asenda see tulemus';
  @override
  String get editorReplaceAllTooltip => 'Asenda kõik tulemused';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Sildid';
  @override
  String get tagsTitle => 'Sildid';
  @override
  String get tagsEmpty =>
      'Sildid pole veel — lisa #sild või sildid frontmatterisse';
  @override
  String get tagsBackTooltip => 'Tagasi otsingusse';
  @override
  String get tagsNotesEmpty => 'Selle sildiga märgist ei ole';
  @override
  String tagsNotesCapped(int limit) =>
      'Kuvatakse ainult esimesed $limit — otsige silti, et kitsendada';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Nimeta silt ümber';
  @override
  String get tagRenameField => 'Uus nimi';
  @override
  String tagRenameCount(int notes) => 'Ümber kirjutatakse $notes märget';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag on juba olemas: kaks silti liidetakse';
  @override
  String get tagRenameMergeAction => 'Liida';
  @override
  String get tagRenameInvalid =>
      'Silt koosneb tähtedest, numbritest, _ ja -, osade vahel /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Nimetatud ümber #$tag: $notes märkmes';
  @override
  String tagRenameFailed(int failed) => ' ($failed ei õnnestunud salvestada)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Pealkiri "$from" on nüüd "$to": kas uuendada lingid $notes märkmes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings pealkirja nimetati ümber: kas uuendada lingid $notes märkmes?';
  @override
  String get headingLinksUpdate => 'Uuenda lingid';
  @override
  String headingLinksDone(int notes) => 'Lingid uuendatud $notes märkmes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Mainimised ilma lingita';
  @override
  String get unlinkedMentionsEmpty =>
      'Ükski teine märge ei maini seda ilma lingita';
  @override
  String get unlinkedMentionsLink => 'Lingi';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Viidet ei leitud';
  @override
  String get headingNotFoundTitle => 'Pealkirja ei leitud';
  @override
  String get blockNotFoundTitle => 'Plokki ei leitud';
  @override
  String get ambiguousLinkTitle => 'Mitu märgist vastab';
  @override
  String get linksToNoteTitle => 'Lingid sellele märkele';
  @override
  String get linksToNoteEmpty => 'Ükski märge ei viita siia veel';
  @override
  String get linksToNoteEmbed => 'manustatud';
  @override
  String get linksToNoteFurther => 'Mainitud allpool';
  @override
  String linksUpdating(int done, int total) =>
      'Linkide uuendamine: $done / $total';
  @override
  String get openLinkFailed => 'Viidet ei õnnestunud avada';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Märkme pole olemas';
  @override
  String missingNoteDialogBody(String path) => 'Loo „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Lõpetatud';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Kõik kuupäevad';
  @override
  String get todoFilter => 'Filtreeri';
  @override
  String get todoNoTokens => 'Selles loetelus pole tokeneid';
  @override
  String get todoEmptyOpen => 'Avatud ülesandeid pole veel';
  @override
  String get todoEmptyFiltered => 'Ülesanne ei vasta';
  @override
  String get todoTitle => 'Ülesanded';
  @override
  String get todoAddTooltip => 'Lisa ülesanne';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt formaat';
  @override
  String get todoHelpTooltip => 'Formaati infot';
  @override
  String get todoHelpIntro =>
      'Teie ülesanded on tavaline tekstifail, üks ülesanne rida kohta. Niman '
      'kirjutab süntaksit teie eest, kuid ei peida midagi: faili saab muuta '
      'mis tahes redaktoris ja Niman loeb selle uuesti.';
  @override
  String get todoHelpFilesTitle => 'Kaks faili';
  @override
  String get todoHelpFilesBody =>
      'Avatud ülesanded elavad kogu juures olevas todo.txt-is. Lõpetades '
      'ühe, liigutatakse rida done.txt-i, et todo.txt jääks lühikeseks. '
      'Lõpetatud rida, mis uuesti todo.txt-sse satub, arhiveerib Niman '
      'järgmisel failide lugemisel.';
  @override
  String get todoHelpLineTitle => 'Rida anatoomia';
  @override
  String get todoHelpLineBody =>
      'Kõik, mis on kirjelduse ees, on valikuline ja peab tulema selles '
      'järjekorras:';
  @override
  String get todoHelpDoneBody =>
      'Tähistab ülesande lõpetatuna. Niman lisab selle, kui kontrollite kasti.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioriteet. A on kõige kõrgem. Kuvatakse embleemina loetelus.';
  @override
  String get todoHelpDatesBody =>
      'Lõpp, seejärel loomise kuupäev. Ühe kuupäevaga on see loomise '
      'kuupäev, kui rida ei algne tähe x-iga.';
  @override
  String get todoHelpTokensTitle => 'Projektid, kontekstid ja sildid';
  @override
  String get todoHelpTokensBody =>
      'Iga sõna kirjelduses, millel on üks neist eesliitest, muutub '
      'filtreeritavaks sildiks. Midagi ei ole eeldefineeritud: token '
      'eksisteerib, kuni seda kirjutatakse.';
  @override
  String get todoHelpProjectBody =>
      'Millisele projektile ülesanne kuulub, nt +köök või +töö.';
  @override
  String get todoHelpContextBody =>
      'Kus või kuidas seda tehakse, nt @kodu või @kohtumised.';
  @override
  String get todoHelpHashtagBody =>
      'Vaba sild selle jaoks, mida esimesed kaks ei kata.';
  @override
  String get todoHelpTagsTitle => 'Kuupäevad ja meeldetuletused';
  @override
  String get todoHelpTagsBody =>
      'Need on võti:väärtus sildid. Niman kirjutab need ülesannete dialoogist '
      'ja loeb neid, kuhu iganes need ridadel ilmuvad.';
  @override
  String get todoHelpDueBody =>
      'Lõpp. Juhib embleemi värvi ja kuupäevafiltreid.';
  @override
  String get todoHelpRemBody =>
      'Millal tuleks teavitus saata, teie ajavöös. Käivitub, kui ekraan on '
      'välja lülitatud ja rakendus suletud.';
  @override
  String get todoHelpRemDesktop =>
      'Arvutis peab Niman töötama, kui aeg on käes: meeldetuletus kuvatakse, '
      'kui rakendus on avatud, ja käivitamist ei toimu, kui see on suletud.';
  @override
  String get todoHelpOtherBody =>
      'Säilitatakse täpselt kirjutatud kujul, et muude todo.txt rakenduste '
      'sildid saaksid teekonda ellu jääda. Niman ei kasuta neid, rec: '
      'included: korduv ülesanne ei kordu veel.';
  @override
  String get todoHelpEditTitle => 'Muutmine Nimanis';
  @override
  String get todoHelpEditBody =>
      'Ridad, mida ei puudutatud, säilitatakse baitide kaupa. Muudetud rida '
      'kirjutab Niman ainult selle rida kanonilises vormis, muu osa failist '
      'jääb puutumatuks.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Lisa ülesanne';
  @override
  String get todoEditTitle => 'Muuda ülesannet';
  @override
  String get todoDescriptionHint => 'Kirjeldus';
  @override
  String get todoCancel => 'Tühista';
  @override
  String get todoSave => 'Salvesta';
  @override
  String get todoEditAction => 'Muuda';
  @override
  String get todoDeleteAction => 'Kustuta';
  @override
  String get todoSetDue => 'Määra tähtaeg';
  @override
  String get todoDueTomorrow => 'Homme';
  @override
  String get todoDueNextWeek => 'Nädala pärast';
  @override
  String get todoPickDate => 'Vali kuupäev…';
  @override
  String get todoQuickAddHint => 'Lisa ülesanne — +projekt @kontekst due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Aegumiskäik möödas';
  @override
  String get todoDueToday => 'Täna';
  @override
  String get todoDueNext7 => 'Järgmise 7 päeva';
  @override
  String get todoDueNoDate => 'Kuupäevata';
  @override
  String get todoSectionLater => 'Hiljem';
  @override
  String todoSectionPriority(String letter) => 'Prioriteet $letter';
  @override
  String get todoSectionNoPriority => 'Prioriteedita';
  @override
  String get todoClearFilters => 'Eemalda';
  @override
  String todoFilteredCount(int shown, int total) => '$shown / $total';
  @override
  String todoFilterActive(int count) => 'Filtreeri · $count';
  @override
  String todoDoneOn(String date) => 'Lõpetatud $date';
  @override
  String get todoRowDue => 'Lõpp';
  @override
  String get todoRowDueToday => 'Lõpp täna';
  @override
  String get todoSortTooltip => 'Sorteeri';
  @override
  String get todoSortDue => 'Lõppkuupäev';
  @override
  String get todoSortPriority => 'Prioriteet';
  @override
  String get todoSortCreation => 'Loomise kuupäev';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Puudub';
  @override
  String get todoMorePriorities => 'Rohkem …';
  @override
  String get todoPriorityTitle => 'Prioriteet';
  @override
  String get todoNoDueDate => 'Lõputa';
  @override
  String get todoNoReminder => 'Meeldetuletuseta';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontekst';
  @override
  String get todoAddHashtag => '# Sild';
  @override
  String get todoColumnProjects => 'Projektid';
  @override
  String get todoColumnContexts => 'Kontekstid';
  @override
  String get todoColumnTags => 'Sildid';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Ülesannete meeldetuletused';
  @override
  String get todoReminderChannelDescription =>
      'Planeeritud teavitused ülesannete jaoks, millel on meeldetuletuse aeg.';
  @override
  String get todoReminderBody => 'Ülesande meeldetuletus';
  @override
  String get todoReminderFallbackTitle => 'Ülesande meeldetuletus';
  @override
  String get todoReminderBlocked =>
      'Teavitused on välja lülitatud, seega meeldetuletusi ei kuvata.';
  @override
  String get todoReminderBattery =>
      'Aku optimeerimine on Niman jaoks sisse lülitatud. Süsteem võib '
      'rakenduse kuhjata ja ootavad meeldetuletused kaotada.';
  @override
  String get todoReminderInexact =>
      'See seade ei toeta täpseid alarme, seega meeldetuletus võib tulla '
      'paar minutit hiljem, kui ekraan on välja lülitatud.';
  @override
  String get reminderShowTokensTitle => 'Sildid meeldetuletuse teavitustes';
  @override
  String get reminderShowTokensSubtitle =>
      'Jätab teavitusse +projekti, @konteksti ja #sildi. Kui see on väljas, '
      'siis ainult ülesande teksti.';
  @override
  String get todoReminderFixAction => 'Ava seaded';
  @override
  String get todoReminderDismissAction => 'Aldesta';
  @override
  String get todoReminderDue => 'Lõpp';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Tühista';
  @override
  String get actionDownload => 'Laadi alla';
  @override
  String get actionCreate => 'Loo';
  @override
  String get actionNew => 'Uus';
  @override
  String get actionSave => 'Salvesta';
  @override
  String get actionClear => 'Tühjendi';
  @override
  String get actionChoose => 'Vali';
  @override
  String get actionDelete => 'Kustuta';
  @override
  String get actionRename => 'Nime muuda';
  @override
  String get renameNameInvalid => 'Nimes on märk, mida failisüsteem ei luba.';
  @override
  String renameNameTaken(String name) => 'Selles kaustas on juba „$name“.';
  @override
  String get actionMove => 'Liiguta';
  @override
  String get actionDuplicate => 'Dubleeri';
  @override
  String get saveAndClose => 'Salvesta ja sulge';
  @override
  String get closeUnsavedTitle => 'Salvestamata muudused';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” on salvestamata muudused. '
          'Kas salvestada enne sulgemist?';
    }
    return '${names.length} märgist on salvestamata muudused. '
        'Kas salvestada enne sulgemist?';
  }

  @override
  String get closeSaveFailed => 'Salvestamine ebaõnnestus; märge jääb avatuks.';
  @override
  String get actionRestore => 'Taasta';
  @override
  String get actionEmpty => 'Tühjendi';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Peida külgpaneel';
  @override
  String get showSidebarTooltip => 'Kuva külgpaneel';
  @override
  String get windowMinimizeTooltip => 'Minimeeri';
  @override
  String get windowMaximizeTooltip => 'Maksimeeri';
  @override
  String get windowRestoreTooltip => 'Taasta';
  @override
  String get windowCloseTooltip => 'Sulge';
  @override
  String get tabFiles => 'Märkmed';
  @override
  String get tabSearch => 'Otsing';
  @override
  String get tabSettings => 'Seaded';
  @override
  String get quickNoteTitle => 'Kiirmärge';
  @override
  String get treeEmpty => 'Märgist ei ole veel';
  @override
  String get railHidePlace => 'Peida ribalt';
  @override
  String get emptyLibraryTitle => 'Siin pole veel midagi';
  @override
  String get emptyLibraryBody =>
      'Iga märge on Markdown-fail sinu valitud kaustas.';
  @override
  String get emptyLibraryWrite => 'Kirjuta esimene märge';
  @override
  String get emptyLibraryWriteHint => 'Pane sellele nimi ja alusta kirjutamist';
  @override
  String get emptyLibraryImportFolderHint => 'Ka Obsidiani hoidla';
  @override
  String get emptyLibraryImportNotion => 'Impordi Notionist';
  @override
  String get emptyLibraryImportNotionHint => 'Eksporditud failist';
  @override
  String get selectANote => 'Vali märge';
  @override
  String get showListTooltip => 'Kuva loetelu';
  @override
  String get editRawTooltip => 'Muuda toorelt';

  @override
  String get sortLastModified => 'Viimati muudetud';

  @override
  String get sortDateCreated => 'Loomiskuupäev';

  @override
  String get sortSize => 'Suurus';

  @override
  String get sortAscending => 'Kasvavalt';

  @override
  String get sortDescending => 'Kahanevalt';
  @override
  String get viewList => 'Loend';
  @override
  String get viewGrid => 'Ruudustik';
  @override
  String get viewGroup => 'Vaade';
  @override
  String get folderUpTooltip => 'Üles (Alt+Üles)';
  @override
  String get breadcrumbMoreTooltip => 'Rohkem kaustu';
  @override
  String get libraryCrumb => 'Teek';
  @override
  String folderEmpty(String name) => '$name on veel tühi';
  @override
  String get folderEmptyHint => 'Puuduta +, et luua siia märge või kaust.';
  @override
  String get newNoteTitle => 'Uus märge';
  @override
  String get newItemTooltip => 'Uus';
  @override
  String get closeMenuTooltip => 'Sulge';
  @override
  String get shellActionFailed => 'Toimingut ei õnnestunud lõpetada';
  @override
  String get newFolderTitle => 'Uus kaust';
  @override
  String get newNoteSameFolder => 'Uus märkmik samas kaustas';
  @override
  String get newFromTemplateSameFolder => 'Uus mallist samas kaustas';
  @override
  String trashOriginalPath(String path) => 'asus siin: $path';
  @override
  String get trashOriginalRoot => 'oli kogu juurkataloogis';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 \u00fcksus' : '$count \u00fcksust';
  @override
  String get newNoteHere => 'Uus märge siia';
  @override
  String get newAudioNoteHere => 'Uus häälmärge siia';
  @override
  String get newSlidesHere => 'Uus esitlus siia';
  @override
  String get newFlashcardsHere => 'Uued kaardid siia';
  @override
  String get newFolderHere => 'Uus kaust siia';
  @override
  String get newListNoteTitle => 'Uus märge loeteluga';
  @override
  String get newListNoteDefault => 'Minu loetelu';
  @override
  String get setAsQuickNote => 'Määra kiirmärgiks';
  @override
  String get currentQuickNote => 'Aktuaalne kiirmärge';
  @override
  String pinnedSectionCount(int count) => 'Kinnitatud · $count';
  @override
  String get templateFolderTitle => 'Šabloonide kaust';
  @override
  String get newFromTemplateTitle => 'Uus šabloonist';
  @override
  String get newFromTemplateHere => 'Uus šabloonist siia';
  @override
  String get templateOpenFailed => 'Malli ei õnnestunud avada';
  @override
  String get templateFormTitle => 'Täita šabloon';
  @override
  String get templateFormBacklink => 'Tagasiviide';
  @override
  String get templateFormNoNote => 'Märgita';
  @override
  String get templateFormPickNote => 'Vali märge';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Šablooni asendused';
  @override
  String get templateHelpSubtitle =>
      'Kuupäev, pealkiri ja muud täidetavad väärtused';
  @override
  String get quickNoteSubtitle => 'Märkus, mille avab kiirmenüü kaart';
  @override
  String get listFolderSubtitle => 'Uued ülesandeloendid';
  @override
  String get templateFolderSubtitle => 'Mallist uue allikas';
  @override
  String get attachmentsFolderSubtitle => 'Märkusesse lisatud pildid ja heli';
  @override
  String get templateHelpIntro =>
      'Šabloon on tavaline märge, millel on augud. Märgise loomine sellest '
      'kopioneerib teksti ja täidab augud.';
  @override
  String get templateHelpUnknown =>
      'Asendus, mida Niman ei tunne, jääb täpselt kirjutatud kujul, et '
      'vigad näeksid välja märge, mitte et vaikselt katkeks rida.';
  @override
  String get templateHelpValuesTitle => 'Väärtused';
  @override
  String get templateHelpTitleBody => 'Nimi, mille all märge tuleb luua.';
  @override
  String get templateHelpDateBody =>
      'Täna ja aktuaalne aeg. Mõlemad acceptuju formaati: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Kuupäev ja aeg koos.';
  @override
  String get templateHelpUuidBody =>
      'Uus identifikaator, iga kasutamise jaoks erinev.';
  @override
  String get templateHelpCounterBody =>
      'Nime järgi lugemis hoiab arvu käikude vahel: esimene märge kirjutab '
      '1, järgmine 2. Sama nimi märgist kirjutab sama arvu; kombineerige '
      '|pad:3-ga.';
  @override
  String get templateHelpCursorBody =>
      'Pange kursor siia märgise loomisel; märk ei kirjutata. Esimene märk '
      'võidab, filtreerimata, ainult uued märgid — ja klaviatuur avaneb ka, '
      'kui autofocus on välja lülitatud.';
  @override
  String get templateHelpDatesTitle => 'Kuupäeva kirjutamine';
  @override
  String get templateHelpDatesBody =>
      'Need tähistavad formaadis kuupäeva osi. Kõik, mis ei ole, on '
      'kirjaviisne, kaasa arvatud teksti ühekordses ümbermõõdus. Kuu- ja '
      'päevanimed järgnevad rakenduse keelt.';
  @override
  String get templateHelpYear => 'aasta: 2026, 26';
  @override
  String get templateHelpMonth => 'kuu: 03, 3, märts, mär';
  @override
  String get templateHelpDay => 'päev: 09, 9, esmaspäev, E';
  @override
  String get templateHelpTime => 'tunnid, minutid, sekundid';
  @override
  String get templateHelpWeek => 'ISO nädal ja kvartal: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtrid';
  @override
  String get templateHelpFiltersBody =>
      'Väärtusele järgnevad filtrid, mis rakendatakse vasakult paremale.';
  @override
  String get templateHelpCaseBody =>
      'Suurkirjad, väikekirjad ja igas sõnas esimene täht — suurekirjaga '
      'kirjutatud sõna ei muutu.';
  @override
  String get templateHelpSlugBody => 'Teksti viidevorm, viikiviide luumiseks.';
  @override
  String get templateHelpPadBody =>
      'Lõigake otsad; täitke nullidega soovitud laiusele; alternatiiv, kui '
      'väärtus on tühi.';
  @override
  String get templateHelpShiftBody =>
      'Liigutage kuupäeva päevi, nädalaid, kuud või aastaid — konverents '
      'nädala pärast, dokument eelmisest kuust.';
  @override
  String get templateHelpSnapBody =>
      'Kinnitage kuupäev nädala, kuu või aasta algusse või lõppu.';
  @override
  String get templateHelpAskTitle => 'Küsim teile midagi';
  @override
  String get templateHelpAskBody =>
      'Enne märgise loomist kuvatakse vorm, küsimuse väljad — ja üks '
      'tagasiviide, kui šabloon seda nõuab. Sama märk kaks korda on küsimus '
      'ja selle vastus täidab kõik esinemised — kausta ja failinime.';
  @override
  String get templateHelpAskFieldBody =>
      'Kirjutamise väli; tekst teise koma järel on algus.';
  @override
  String get templateHelpChoiceBody => 'Valik loetelust, komaga eraldatud.';
  @override
  String get templateHelpWhereTitle => 'Kuhu märge jõuab';
  @override
  String get templateHelpWhereBody =>
      'See ei ole tekst: need on juhised, mis elavad šablooni frontmatteri '
      'niman: blokkis. Blokk käivitatakse ja kustutatakse, et see kunagi '
      'märgis ei kuvata. Väärtus võib sisaldada asendusi.';
  @override
  String get templateHelpFolderBody =>
      'Kaust, kuhu märge luuakse, luuakse, kui see ei eksisteeri. Ilma '
      'selleeta jõuab märge sinna, kus te olite.';
  @override
  String get templateHelpFilenameBody =>
      'Kuidas märge nimetatakse. Šabloon, mis selle ütleb, ei küsi nime.';
  @override
  String get templateHelpAppendBody =>
      'Lisatakse märgise juurde, kui see juba eksisteerib, uue loomise '
      'asemel. Nii saab kuu kokkusaamistest ühest failist.';
  @override
  String get templateHelpOpenBody =>
      'Mis juhtub, kui märge eksisteerib: redaktor (vaike), eelvaade või '
      'midagi — märge arhiveeritakse ja te jääte sinna, kus olite.';
  @override
  String get templateHelpAroundTitle => 'Kust see tuleb';
  @override
  String get templateHelpParentBody =>
      'Märge, mille te vormis valite, kuvatakse ekraanil; kirjutage '
      '[[{{parent}}]] tagasiviidena.';
  @override
  String get templateHelpFolderValueBody => 'Kaust, kuhu märge jõuab.';
  @override
  String get templateHelpProjectBody =>
      'Projekti kaust, milles märge luuakse; väljaspool projekti tühi.';
  @override
  String get templateHelpClipboardBody =>
      'Mis on lõikepuhvris ja valik redaktoris, kui märge sealt alustas.';
  @override
  String get templateHelpIncludeTitle => 'Osade korduvkasutus';
  @override
  String get templateHelpIncludeBody =>
      'Sisestage teine šabloon, et kümme šabloon jagaks ühte kontrollloetelu. '
      'Otsing toimub esmalt šabloonide kaustas, .md võib puududa. Selle '
      'omased küsimused lähevad samasse vormi.';
  @override
  String get templateHelpExampleTitle => 'Kõik ühes kohas';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ šabloon „$path” ei eksisteeri';
  @override
  String includeCycle(String path) => '⚠ „$path” sisestub iseendasse';
  @override
  String includeTooDeep(String path) =>
      '⚠ „$path” on liiga sügavalt sisestatud';
  @override
  String get frontmatterTitle => 'Atribuudid';
  @override
  String get frontmatterPanelTitle => 'Omaduste paneel';
  @override
  String get frontmatterPanelSubtitle =>
      'Näitab märkme omadusi selle kohal. Suletud, kuni selle avad.';

  @override
  String get frontmatterPanelInSourceTitle => 'Omaduste paneel lähterežiimis';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Näita seda ka lähteteksti kohal, kus frontmatter-plokk on '
      'juba näha.';

  @override
  String get convertHtmlOnPasteTitle => 'Teisenda HTML kleepimisel';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Veebilehelt kopeeritud tekst kleebitakse Markdownina. Käsk „Kleebi'
      ' '
      'Markdownina“ kleebib siis lihttekstina.';
  @override
  String get smartTypographyTitle => 'Nutikas tüpograafia';
  @override
  String get smartTypographySubtitle =>
      'Kirjutades muutuvad sirged jutumärgid märkme keele järgi '
      'tüpograafilisteks, -- lühikeseks mõttekriipsuks (en), --- '
      'pikaks mõttekriipsuks (em) ja ... kolmeks punktiks. Mitte '
      'kunagi koodis, valemites ega atribuutides.';
  @override
  String get frontmatterShowRaw => 'Töötlemata YAML';
  @override
  String get frontmatterShowFields => 'Väljad';
  @override
  String get frontmatterAddField => 'Lisa atribuut';
  @override
  String get frontmatterNewField => 'Uus atribuut';
  @override
  String get frontmatterEditField => 'Muuda atribuuti';
  @override
  String get frontmatterKeyLabel => 'Võti';
  @override
  String get frontmatterValueLabel => 'Väärtus';
  @override
  String get frontmatterTypeLabel => 'Tüüp';
  @override
  String get frontmatterListHint => 'Eralda üksused komadega';
  @override
  String get frontmatterRemoveField => 'Eemalda atribuut';
  @override
  String get frontmatterNoFields => 'Atribuute pole';
  @override
  String get frontmatterKeyUnavailable =>
      'See atribuut on juba olemas ja seda ei saa siin muuta.';
  @override
  String get frontmatterTypeText => 'tekst';
  @override
  String get frontmatterTypeNumber => 'arv';
  @override
  String get frontmatterTypeDate => 'kuupäev';
  @override
  String get frontmatterTypeBoolean => 'tõeväärtus';
  @override
  String get frontmatterTypeList => 'loend';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatteri ei õnnestunud lugeda: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Šablooni „$template” frontmatteri ei õnnestunud lugeda, seega kaust ja '
      'failinime ei toimeta midagi: $reason';
  @override
  String get templatePickerTitle => 'Šabloonide valik';
  @override
  String templatePickerEmpty(String folder) =>
      'Šabloonid pole veel. Sisestage märge $folder/ ja see on šabloon.';

  // Tree actions.
  @override
  String get actionPin => 'Kinnita';
  @override
  String get actionUnpin => 'Eemalda kinnitus';
  @override
  String get pinToWidget => 'Kinnita avakuva vidžetisse';
  @override
  String get pinnedForWidget =>
      'Kinnitatud: paiguta nüüd Märkuse vidžet avakuvale';
  @override
  String get pinWidgetUnavailable => 'Avakuva vidžetid on Androidis saadaval';

  @override
  String get widgetOffTodo => 'Ülesanded on selles kogus välja lülitatud';
  @override
  String get widgetOffStudy => 'Õppimine on selles kogus välja lülitatud';
  @override
  String get widgetOffWidgets =>
      'Avakuva vidžetid on selles kogus välja lülitatud';
  @override
  String get widgetOpenFeatures => 'Ava funktsioonid';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Näita failihalduris';
  @override
  String get openInDefaultApp => 'Ava vaikerakenduses';
  @override
  String get newTab => 'Uus vahekaart';
  @override
  String get launcherRecent => 'Hiljutised märkmed';
  @override
  String get openNotesTooltip => 'Avatud märkmed';
  @override
  String get closeTabTooltip => 'Sulge';
  @override
  String get openInNewTab => 'Ava uuel vahekaardil';
  @override
  String get splitRight => 'Jaga paremale';
  @override
  String get splitDown => 'Jaga alla';
  @override
  String get moveToOtherPane => 'Teisalda teisele paanile';
  @override
  String get openBeside => 'Ava kõrval';
  @override
  String get actionOpen => 'Ava';
  @override
  String get revealInTree => 'Näita puus';
  @override
  String get closeAllNotes => 'Sulge kõik';
  @override
  String get tabCloseOthers => 'Sulge teised';
  @override
  String get tabCloseToRight => 'Sulge paremal';
  @override
  String get copyPathAction => 'Kopeeri tee';
  @override
  String get copyAsWikilinkAction => 'Kopeeri viikiviitena';
  @override
  String get sidePanelTooltip => 'Näita või peida külgpaneel';
  @override
  String get historyAllVersions => 'Kõik versioonid';
  @override
  String get commandPaletteTitle => 'Käsupalett';
  @override
  String get goToNoteTitle => 'Mine märkmele';
  @override
  String get paletteGroupNote => 'Märge';
  @override
  String get paletteGroupEditor => 'Redaktor';
  @override
  String get paletteGroupView => 'Vaade';
  @override
  String get paletteGroupLibrary => 'Teek';
  @override
  String get paletteGroupGoTo => 'Mine';
  @override
  String get appMenuTooltip => 'Menüü';
  @override
  String get appMenuHelp => 'Abi';
  @override
  String get macMenuWindow => 'Aken';
  @override
  String get paletteGroupJournal => 'Päevik';
  @override
  String get journalToday => 'Tänane sissekanne';
  @override
  String get journalPrevious => 'Eelmine sissekanne';
  @override
  String get journalNext => 'Järgmine sissekanne';
  @override
  String get commandNeedJournalEntry => 'Vajab avatud päeviku sissekannet';
  @override
  String journalCreateAsk(String day) =>
      'Päeva $day jaoks pole veel sissekannet. Kas luua?';
  @override
  String journalTemplateMissing(String path) =>
      'Päeviku malli $path ei saanud lugeda: sissekanne loodi ilma selleta.';
  @override
  String get journalIntro =>
      'Üks märkus päevas, mis tehakse mallist, kui avad selle päeva esimest '
      'korda. Need seaded liiguvad koos teegiga.';
  @override
  String get journalFolderTitle => 'Päeviku kaust';
  @override
  String get journalFolderSubtitle => 'Kuhu sissekanded lähevad';
  @override
  String get journalEntryNameTitle => 'Sissekande nimi';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM või M, DD või D kuupäeva jaoks; / loob kausta; 'jutumärkides' "
      'tekst jääb nagu on';
  @override
  String journalEntryNamePreview(String path) => 'Tänane sissekanne: $path';
  @override
  String get journalEntryNameInvalid =>
      'Vajab YYYY-d, kuud (MM või M) ja päeva (DD või D) ning mitte midagi, '
      'mida failinimi ei tohi sisaldada';
  @override
  String get journalTemplateTitle => 'Mall';
  @override
  String get journalTemplateSubtitle => 'Millega uus sissekanne algab';
  @override
  String get journalTemplateNone => 'Puudub: pealkiri kuupäevaga';
  @override
  String get journalDayStartTitle => 'Uus päev algab kell';
  @override
  String get journalDayStartSubtitle =>
      'Hiline? Kell 04:00 jääb öö eelmise päeva juurde';
  @override
  String get journalRecent => 'Viimased';
  @override
  String journalStreak(int days) => 'Seeria päevades: $days';
  @override
  String get journalOnThisDay => 'Sel päeval';
  @override
  String get journalWeeklyReview => 'Nädala ülevaade';
  @override
  String get journalTasksDone => 'Tehtud ülesanded';
  @override
  String get journalWeekEmpty => 'Sel nädalal pole midagi';
  @override
  String get journalNoEntry => 'Selle päeva kohta pole sissekannet';
  @override
  String get journalOpenEntry => 'Ava';
  @override
  String get journalNewEntry => 'Uus päeviku sissekanne';
  @override
  String get journalShowCalendar => 'Näita kalendrit';
  @override
  String get journalFabToday => 'Tänane päeviku sissekanne';
  @override
  String get journalEvents => 'Sündmused';
  @override
  String get journalDayEntry => 'Päeva sissekanne';
  @override
  String get journalDayTasks => 'Päeva ülesanded';
  @override
  String journalWeek(int week) => 'Nädal $week';
  @override
  String journalDueOn(String day) => 'Tähtaeg $day';
  @override
  String get commandsTitle => 'Käsud';
  @override
  String get commandsIntro =>
      'Käsupalett pakub ainult käske, mida saab seal, kus sa oled, käivitada. '
      'Siin on need kõik ja millal igaüks ilmub.';
  @override
  String get commandsKeysNote =>
      'Siin ei muudeta midagi. Klahvid on need, mis on määratud jaotises '
      '„Klaviatuuri lühendid“, ja järgivad iga seal tehtud muudatust.';
  @override
  String get commandsOpenShortcuts =>
      'Muuda klahve jaotises „Klaviatuuri lühendid“';
  @override
  String get commandsChangeKeyTooltip =>
      'Muuda jaotises „Klaviatuuri lühendid“';
  @override
  String get commandsSubtitle => 'Mida käsupalett saab käivitada, ja millal';
  @override
  String get keyboardShortcutsSubtitle => 'Muuda iga käsu klahve';
  @override
  String get commandNeedNone => 'Alati saadaval';
  @override
  String get commandNeedOpenNote => 'Vajab avatud märget';
  @override
  String get commandNeedTextNote => 'Vajab avatud tekstimärget';
  @override
  String get commandNeedProseNote => 'Vajab proosamärget';
  @override
  String get commandNeedWideWindow => 'Ainult laias aknas';
  @override
  String get commandNeedDesktop => 'Ainult arvutis';
  @override
  String get commandNeedNotInZen => 'Mitte Zen-režiimis';
  @override
  String get commandNeedZenRoom => 'Arvuti, märge avatud vahekaardil';
  @override
  String get commandNeedPreview => 'Eelvaade sees, tekstimärkmel';
  @override
  String get commandNeedTwoEditors => 'Kui mõlemad redaktorid on lubatud';
  @override
  String get searchBoxLabel => 'Otsi või käivita';
  @override
  String get searchCloseTooltip => 'Sulge otsing';
  @override
  String get paletteAll => 'Kõik';
  @override
  String get paletteShowAllBeside => 'Näita kõiki tulemusi kõrval';
  @override
  String get paletteShowAll => 'Näita kõiki tulemusi';
  @override
  String paletteNewNote(String text) => 'Uus märge „$text“';
  @override
  String get paletteFilterFooter => 'tab filtreerimiseks';
  @override
  String get paletteHint => 'Otsi märkmeid, ülesandeid ja käske';
  @override
  String get paletteNoResults => 'Midagi ei leitud';
  @override
  String get paletteCommands => 'Käsud';
  @override
  String get paletteNotes => 'Märkmed';
  @override
  String get paletteFooter =>
      '↑↓ liikumiseks · ↵ kasutamiseks · esc sulgemiseks';
  @override
  String get paletteFooterTouch =>
      'Puuduta kasutamiseks · nööpnõel hoiab selle üleval';
  @override
  String get palettePinned => 'Kinnitatud';
  @override
  String get palettePin => 'Kinnita';
  @override
  String get paletteUnpin => 'Eemalda';
  @override
  String get palettePinFooter => 'alt+P kinnitab';
  @override
  String get spellCheckScanning => 'Märkme kontrollimine…';
  @override
  String get spellCheckAgain => 'Kontrolli uuesti';
  @override
  String spellCheckCapped(int count) =>
      'Näidatakse esimesed $count: paranda mõned ja kontrolli ülejäänute '
      'jaoks uuesti';
  @override
  String get dropHint =>
      'Lohista Markdowni failid avamiseks või kaust importimiseks';
  @override
  String get dropNothing =>
      'Töölaud ei andnud selle lohistamisega ühtegi faili.';
  @override
  String get importFolderAction => 'Impordi';
  @override
  String get notionImportTitle => 'Impordi Notioni eksport';
  @override
  String get notionImportFailed => 'Notioni eksporti ei õnnestunud importida';
  @override
  String get icsImportTitle => 'Impordi sündmused .ics-failist';
  @override
  String get icsExportTitle => 'Ekspordi sündmused .ics-failina';
  @override
  String icsImported(int count) => 'Imporditud sündmusi: $count';
  @override
  String icsDuplicates(int count) => 'Juba kalendris: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Päev-päevalt kirjutatud korduvad sündmused: $events, kokku $lines '
      'sündmust';
  @override
  String icsUnsupported(int count) =>
      'Korduvad sündmused ainult esimesel päeval: $count';
  @override
  String icsSkipped(int count) => 'Välja jäetud: $count';
  @override
  String get icsImportFailed => 'Seda faili ei õnnestunud importida';
  @override
  String icsExported(int count) => 'Eksporditud sündmusi: $count';
  @override
  String get icsExportAll => 'Kõik sündmused';
  @override
  String get icsExportRange => 'Vali ajavahemik…';
  @override
  String get icsExportQuestion => 'Milliseid sündmusi eksportida?';
  @override
  String dropRejected(String names) =>
      'Siin avanevad ainult Markdowni failid, EPUB-raamatud ja kaustad: $names';
  @override
  String importFolderTitle(String name) => 'Kas importida „$name“?';
  @override
  String importFolderBody(int count) =>
      'Selle Markdowni failid ($count) kopeeritakse raamatukogu uude kausta. '
      'Lohistatud kaust jääb samaks.';
  @override
  String importFolderDone(String folder) => 'Imporditud kausta $folder';
  @override
  String importFolderEmpty(String name) => 'Kaustas $name pole Markdowni faile';
  @override
  String get importFolderSettingsTitle => 'Impordi kaust';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Selle Markdowni failid ($notes) kopeeritakse ja veebilehed ($pages) '
      'teisendatakse märkmeteks, raamatukogu uude kausta. Algne kaust jääb '
      'samaks.';
  @override
  String get importFolderTooLarge => 'See kaust on importimiseks liiga suur';
  @override
  String get importFolderFailed => 'Kausta ei õnnestunud importida';
  @override
  String get importFolderReading => 'Kausta lugemine…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Imporditud kausta $folder (vahele jäetud faile: $count)';
  @override
  String get epubConvertCommand => 'Teisenda EPUB Markdowniks…';
  @override
  String get epubConvertSettingsTitle => 'Teisenda EPUB Markdowniks';
  @override
  String get epubConvertReading => 'Raamatut loetakse…';
  @override
  String get convertPerChapter => 'Üks märge peatüki kohta';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Märkmeid: $notes · kaustu: $folders';
  @override
  String get convertOneNote => 'Üks märge';
  @override
  String get convertOneNoteDetail => 'Kogu raamat ühes märkmes';
  @override
  String get convertInto => 'Kausta';
  @override
  String get convertTargetNote => 'Markdown-märge';
  @override
  String get convertStart => 'Teisenda';
  @override
  String convertProgress(int done, int total) => 'Kirjutamine $done/$total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Teisendatud: $made (märkmeid: $notes, pilte: $pictures)';
  @override
  String get epubConvertProtected =>
      'See raamat on kaitstud (DRM): selle teksti ei saa teisendada';
  @override
  String epubConvertNotABook(String name) => '„$name“ ei ole loetav EPUB';
  @override
  String get epubConvertTooLarge => 'See raamat on teisendamiseks liiga suur';
  @override
  String get addBookToLibrary => 'Lisa kogusse';
  @override
  String addBookFailed(String name) =>
      'Faili $name ei õnnestunud kogusse lisada';
  @override
  String get convertChapterName => 'Peatükk {n}';
  @override
  String get convertOpening => 'Eessõnalehed';
  @override
  String get convertContents => 'Sisukord';
  @override
  String get epubConvertPickTitle => 'Vali teisendatav EPUB';
  @override
  String get htmlConvertCommand => 'Teisenda HTML Markdowniks…';
  @override
  String get htmlConvertSettingsTitle => 'Teisenda HTML-fail Markdowniks';
  @override
  String get htmlConvertPickTitle => 'Vali teisendatav HTML-fail';
  @override
  String get htmlConvertReading => 'Lehe lugemine…';
  @override
  String htmlConvertMany(int count) => 'HTML-faile: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name“ ei õnnestunud lugeda';
  @override
  String get htmlConvertTooLarge => 'See leht on teisendamiseks liiga suur';
  @override
  String get htmlConvertCharset => 'Selle lehe tekstikodeeringut ei toetata';
  @override
  String get htmlDropTitle => 'Mida teha ülekantud HTML-iga?';
  @override
  String get htmlDropConvertDetail => 'Tee lehest märge koos piltidega';
  @override
  String get htmlDropAttach => 'Lisa manusena';
  @override
  String get htmlDropAttachDetail =>
      'Hoia fail avatud märkme juures sellisena, nagu see on';
  @override
  String get htmlDropBoth => 'Lisa manusena ja teisenda';
  @override
  String get htmlDropBothDetail =>
      'Hoia fail avatud märkme juures ja tee lehest märge';
  @override
  String get htmlDropNeedsNote =>
      'Manusena lisamiseks peab kogus olema märge avatud';
  @override
  String get openFileTitle => 'Ava fail';
  @override
  String get outsideFileNote =>
      'Väljaspool raamatukogu: salvestatakse oma kohale, indekseerimata, '
      'ajaloota, linke ei järgita';
  @override
  String get typewriterOn => 'Lülita kirjutusmasina režiim sisse';
  @override
  String get typewriterOff => 'Lülita kirjutusmasina režiim välja';
  @override
  String get typewriterTitle => 'Kirjutusmasina režiim';
  @override
  String get formatNoteTitle => 'Korrasta Markdown';
  @override
  String get formatNoteDone => 'Märge korrastati.';
  @override
  String get exportTitle => 'Ekspordi';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Rakendusest väljapoole';
  @override
  String get exportDestinationOutsideDetail =>
      'Salvestatakse sinu valitud kohta süsteemi dialoogiga';
  @override
  String get exportDestinationLibrary => 'Kogusse';
  @override
  String get exportDestinationLibraryDetail => 'Kirjutatakse selle kogu kausta';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Ekspordi „$name“ vormingus $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Eksport';
  @override
  String get pdfPaperTitle => 'PDF-i paber';
  @override
  String get pdfPaperSubtitle =>
      'Leht, millele eksporditud PDF prinditakse, kõigi kogude jaoks';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Eksporditud asukohta $place';
  @override
  String exportFailed(Object error) => 'Eksport ebaõnnestus: $error';
  @override
  String get exportSelectionName => 'Valik';
  @override
  String get exportLibraryTitle => 'Ekspordi teek…';
  @override
  String get exportNoteTitle => 'Ekspordi märge…';
  @override
  String get exportNoteOpenOne => 'Ava märge, et seda eksportida';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Raamat ilma metaandmeteta';
  @override
  String get exportEpubNoIndex =>
      'Selles kaustas pole juuretasandil index.md faili. Raamat kannab '
      'kausta nime ning sellel pole autorit, kaant ega sarja.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md failil pole frontmatterit. Raamat kannab kausta nime '
      'ning sellel pole autorit, kaant ega sarja.';
  @override
  String get exportAnyway => 'Ekspordi siiski';
  @override
  String get exportPdfPicture =>
      'PDF on lehekülgede pilt; valitava teksti saamiseks paigalda brauseri.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF-mootor ebaõnnestus ($reason): märge joonistati pildina.';

  @override
  String get exportPdfNoEngineTitle => 'PDF pildina';

  @override
  String get exportPdfNoEngine =>
      'Selles arvutis ei leitud brauserit. Märge joonistatakse '
      'lehekülgede pildina: teksti ei saa valida ega otsida ning '
      'pikk märge võtab kauem aega.';
  @override
  String get lintFixAll => 'Paranda kõik';
  @override
  String get lintTooLong => 'See märge on siin kontrollimiseks liiga pikk.';
  @override
  String get formatNoteAlreadyTidy => 'Märge oli juba korras.';
  @override
  String get lintRulesTitle => 'Markdowni reeglid';
  @override
  String get lintRulesSubtitle =>
      'Mida korrastamine korda teeb: tühjad read loendites, ülesannete '
      'märkeruudud, tühikud pärast märgist ja koodiplokid.';
  @override
  String get lintRulesReset => 'Lähteväärtuste taastamine';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Kõik $all' : '$on / $all';
  @override
  String get lintRuleTightLists => 'Tihedad loendid';
  @override
  String get lintRuleTaskMarker => 'Ülesannete märkeruudud';
  @override
  String get lintRuleListSpacing => 'Loendi vahed';
  @override
  String get lintRuleClosingFence => 'Koodiploki sulgemine';
  @override
  String get lintRuleFenceLanguage => 'Koodiploki keel';
  @override
  String get lintRuleJoinWrappedItems => 'Ühenda murtud loendi üksused';
  @override
  String get lintRuleJoinParagraphLines => 'Ühenda murtud lõigud';
  @override
  String get lintRuleSplitParagraphLines => 'Jaga read lõikudeks';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Muuda sunnitud reavahetused lõikudeks';
  @override
  String get tidyOnCloseTitle => 'Korrasta Markdown sulgemisel';
  @override
  String get tidyOnCloseSubtitle =>
      'Kui sulged märkme, mida muutsid, korrastatakse selle Markdown nagu '
      'käsuga „Korrasta Markdown“. Üle 4 MB märkmed jäävad nii, nagu need '
      'on.';
  @override
  String get typewriterSubtitle =>
      'Rida, mida kirjutad, püsib redaktori keskel';
  @override
  String get zenMode => 'Zen-režiim';
  @override
  String get zoomIn => 'Suurenda';
  @override
  String get zoomOut => 'Vähenda';
  @override
  String get zoomReset => 'Lähtesta suum';
  @override
  String get zenModeEnter => 'Lülitu zen-režiimi';
  @override
  String get zenModeLeave => 'Välju zen-režiimist';
  @override
  String get keySpace => 'Tühik';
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
  String get keyArrowUp => 'Üles';
  @override
  String get keyArrowDown => 'Alla';
  @override
  String get keyArrowLeft => 'Vasakule';
  @override
  String get keyArrowRight => 'Paremale';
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
  String get shortcutNone => 'Kiirklahv puudub';
  @override
  String get shortcutRestoreDefaults => 'Taasta vaikeväärtused';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Kas panna kõik kiirklahvid tagasi nii, nagu Niman need tarnib?';
  @override
  String get shortcutRevert => 'Tagasi vaikeväärtusele';
  @override
  String get shortcutClear => 'Eemalda kiirklahv';
  @override
  String get shortcutCapturePrompt =>
      'Vajuta klahve. Ka Esc ja Tab salvestatakse: välju nupuga Loobu.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Lisa Ctrl, Alt või Meta: üksik klahv on trükkimiseks.';
  @override
  String get shortcutMove => 'Teisalda';
  @override
  String get shortcutUseAnyway => 'Kasuta siiski';
  @override
  String get shortcutUndo => 'Võta tagasi';
  @override
  String get shortcutRedo => 'Tee uuesti';
  @override
  String shortcutCaptureTitle(String command) => 'Klahvid: $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys kuulub juba käsule $other. Kas teisaldada siia? $other jääb '
      'kiirklahvita.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys on tekstiväljades ja redaktoris ka $what. Seal võtab selle üle '
      'sinu käsk.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys on tekstiväljades ja redaktoris ka $what. Seal võtab selle üle '
      'see kursoriklahv.';
  @override
  String get openFileMissing => 'Selle märkme faili kettal ei ole';
  @override
  String get openFileFailed =>
      'Seda märget ei saanud Nimanist väljaspool avada';
  @override
  String get attachmentUnreadable => 'Seda faili ei õnnestunud kuvada.';
  @override
  String get attachmentMissing => 'Seda faili kettal ei ole.';
  @override
  String get attachmentOpenFailed =>
      'Seda faili ei saanud Nimanist väljaspool avada.';
  @override
  String get pictureEditAction => 'Pööra ja kärbi';
  @override
  String get pictureRotateLeft => 'Pööra vasakule';
  @override
  String get pictureRotateRight => 'Pööra paremale';
  @override
  String get pictureSaveCopy => 'Salvesta koopiana';
  @override
  String get pictureReplace => 'Asenda originaal';
  @override
  String pictureSaved(String name) => 'Salvestatud nimega $name';
  @override
  String get pictureReplaced => 'Asendatud. Vana pilt on prügikastis.';
  @override
  String get pictureEditFailed => 'Pilti ei õnnestunud salvestada.';
  @override
  String get copyPlaceLink => 'Kopeeri link selle kohani';
  @override
  String get placeLinkCopied => 'Link kopeeritud';
  @override
  String pdfPageLabel(String name, int page) => '$name, lk $page';
  @override
  String get annotationsFolderTitle => 'Märkuste kaust';
  @override
  String get annotationsFolderSubtitle =>
      'PDF-i või raamatu kohta tehtud märkmed';
  @override
  String get captureFolderTitle => 'Veebisalvestuste kaust';
  @override
  String get captureFolderSubtitle =>
      'Uute märkmetena salvestatud veebilehed ja tsitaadid';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Ekspordikaust';
  @override
  String get exportOpensInSubtitle => 'Kus avaneb ekspordi salvestusdialoog';
  @override
  String get exportOpensInSystem => 'Kus süsteem selle avab';
  @override
  String get exportOpensInLibrary => 'Selle kogu kaust';
  @override
  String get annotationNoteSuffix => 'Märkus';
  @override
  String get annotateAction => 'Lisa märkus';
  @override
  String get annotationCommentHint => 'Sinu kommentaar';
  @override
  String get annotationSaved => 'Märkus salvestatud';
  @override
  String get annotationOpenNote => 'Ava märge';
  @override
  String get annotationFailed => 'Märkust ei õnnestunud salvestada';

  @override
  String get bookmarks => 'Järjehoidjad';

  @override
  String get bookmark => 'Järjehoidja';

  @override
  String get bookmarkAdd => 'Lisa siia järjehoidja';

  @override
  String get bookmarkRemove => 'Eemalda järjehoidja';

  @override
  String get bookmarkRemoved => 'Järjehoidja eemaldatud';

  @override
  String get bookmarkFailed => 'Järjehoidjat ei saanud salvestada';

  @override
  String get bookmarkNeedsLibrary =>
      'Järjehoidjate hoidmiseks lisa see kogusse.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Loe inkognito režiimis';

  @override
  String get incognitoStop => 'Lülita inkognito režiim välja';

  @override
  String get incognitoOn => 'Inkognito: lugemiskohta ei salvestata';

  @override
  String get incognitoTurnOff => 'Lülita välja';

  @override
  String get incognitoAsk =>
      'Kas minna tagasi salvestatud kohta või jätkata siit? Jätkates saab '
      'sellest salvestatud koht.';

  @override
  String get incognitoGoBack => 'Mine tagasi salvestatud kohta';

  @override
  String get incognitoGoOn => 'Jätka siit';

  @override
  String get bookmarksFilter => 'Filtreeri järjehoidjaid';

  @override
  String get bookmarksEmpty =>
      'Järjehoidjaid veel pole. Järjehoidja nupp jätab meelde koha, mida loed.';

  @override
  String get bookmarkRename => 'Nimeta järjehoidja ümber';

  @override
  String get movedToTrash => 'Liigutatud prügikastu';
  @override
  String get movedMessage => 'Liigutatud';
  @override
  String treeMarkedCount(int count) => 'Valitud: $count';
  @override
  String get holidaysTitle => 'Pühad';
  @override
  String get holidaysShownTitle => 'Pühade kaunistused';
  @override
  String get holidaysShownSubtitle =>
      'Joonistus avalehel pühade ajal, mitte kunagi märkmetes';
  @override
  String get holidaysMotionTitle => 'Animatsioon';
  @override
  String get holidaysMotionSubtitle => 'Kord päevas, alla kolme sekundi';
  @override
  String get holidaysDaysTitle => 'Päevad';
  @override
  String get holidaysDaysSubtitle => 'Alguses sinu keele omad, vali ükshaaval';
  @override
  String holidaysDaysValue(int on, int all) => '$on/$all';
  @override
  String get holidaysForEveryone => 'Kõigile';
  @override
  String get holidaysForLanguage => 'Sinu keelele';
  @override
  String get holidaysOthers => 'Muud';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Uusaasta',
    Holiday.valentine => 'Valentinipäev',
    Holiday.easter => 'Lihavõtted',
    Holiday.bookDay => 'Raamatupäev',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Jõulud',
    Holiday.epiphany => 'Kolmekuningapäev',
    Holiday.lunarNewYear => 'Kuu-uusaasta',
    Holiday.carnival => 'Karneval',
    Holiday.firstMarch => 'Esimene märts (Mărțișor)',
    Holiday.midsummer => 'Jaanipäev',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Nigulapäev',
  };
  @override
  String get treeBoxesTitle => 'Märkeruudud alati nähtaval';
  @override
  String get treeBoxesSubtitle =>
      'Märkeruut faililoendi iga rea lõpus märgib rea klõpsuga; märkme avamine '
      'jätab märgistused alles. Ainult arvutis.';
  @override
  String get selectRowAction => 'Vali';
  @override
  String get selectAllInFolderAction => 'Vali kõik kaustas olevad failid';
  @override
  String get deselectInFolderAction => 'Tühista kaustas olevate failide valik';
  @override
  String get selectionCloseTooltip => 'Tühista kogu valik';
  @override
  String get deletedMessage => 'Kustutatud';
  @override
  String deleteForeverConfirm(String name) => '$name kustutatakse püsivalt';

  @override
  String deleteNotesToo(int count) => 'Kustuta ka seotud märkmed ($count)';

  @override
  String get deleteFileOnly => 'Kustuta ainult fail';
  @override
  String get chooseDestination => 'Vali sihtkoht';
  @override
  String get libraryRoot => 'Kogu juur';
  @override
  String moveTitle(String name) => 'Liiguta $name';
  @override
  String headingLevelLabel(int level) => 'Pealkiri taseme $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Kiirmärgi pole veel. Valige olemasolev märge või looge uue — kiirmärge '
      'avaneb siin.';
  @override
  String get quickNoteChooseAction => 'Vali märge …';
  @override
  String get quickNoteCreateAction => 'Loo uus märge …';
  @override
  String get quickNoteNewTitle => 'Uus kiirmärge';
  @override
  String get quickNotePickerTitle => 'Kiirmärgi valik';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Uus kaust';
  @override
  String get folderPickerEmpty => 'Kaustu pole veel';
  @override
  String get folderPickerFilter => 'Filtreeri kaustu';
  @override
  String get listFolderTitle => 'Loetelute kaust';
  @override
  String get attachmentsFolderTitle => 'Manuste kaust';

  // Trash (M1).
  @override
  String get trashEmpty => 'Prügikast on tühi';
  @override
  String get trashFilterHint => 'Filtreeri nime järgi';
  @override
  String get trashNoMatches => 'Vasteid pole';
  @override
  String get trashEmptyAction => 'Tühjendi prügikasti';
  @override
  String get trashEmptyConfirm =>
      'See kustutab püsivalt kõik, mis prügikastus on, kaasa arvatud '
      'elemendid, mida Niman sinna ei pannud.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name kustutatakse püsivalt (taastamata)';
  @override
  String get trashDeletePermanently => 'Kustuta püsivalt';
  @override
  String get trashActionFailed => 'Märget ei õnnestunud taastada ega kustutada';
  @override
  String get trashEmptyFailed => 'Prügikasti ei õnnestunud tühjendada';

  // The open/create library screen.
  @override
  String get openLibraryIntro => 'Ava Markdowni märkiste kaust kogu';
  @override
  String get openLibraryExisting => 'Ava olemasolev';
  @override
  String get openLibraryCreate => 'Loo uus';
  @override
  String get openLibraryCreateTitle => 'Loo uus kogu';
  @override
  String get openLibraryFolderName => 'Kausta nimi';
  @override
  String get openLibraryChooseFolder => 'Vali kogu kaust';
  @override
  String get openLibraryNoneInDocuments =>
      'Siin pole veel ühtegi raamatukogu: loo üks.';
  @override
  String get openLibraryChooseParent => 'Vali kaust, kuhu kogu luuakse';
  @override
  String get openLibraryUnsupported =>
      'Seda kausta ei toetata. Valige seadme hoiukohast kaust.';
  @override
  String get indexingTitle => 'Indekseerin…';
  @override
  String get indexingPartial =>
      'Indekseerimine käib veel: tulemused võivad olla mittetäielikud.';
  @override
  String indexingCount(int done, int total) => '$done / $total märgist';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Teie kogud';
  @override
  String get libraryUnreachable => 'Saavutamatu';
  @override
  String get libraryOpenedToday => 'Avatud täna';
  @override
  String get libraryOpenedYesterday => 'Avatud eile';
  @override
  String libraryOpenedDaysAgo(int days) => 'Avatud $days päeva eest';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Avatud ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Avatud hetkel';
  @override
  String get switchLibraryTitle => 'Lülita kogu';
  @override
  String get libraryForget => 'Unusta';
  @override
  String libraryForgetTitle(String name) => 'Unustada „$name”?';
  @override
  String get libraryForgetExplained =>
      'Kaob sellest loetelust. Kaust, märgid ja koguse seaded jäävad '
      'puutumatuks ja uuesti avamine viib kohale.';

  @override
  String get libraryForgetOpenExplained =>
      'See teek on praegu avatud: see suletakse esmalt ja kaob siis '
      'loendist. Kaust, märkmed ja selles olevad teegi seaded jäävad '
      'puutumata ning uuesti avamine toob selle tagasi.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Luba failidele ligipääs';
  @override
  String get storageAccessNeeded =>
      'Niman ei saa teie märgisi lugeda ilma „Kõikide failide juurdepääs”eta. '
      'Lubage see kogu avamiseks.';
  @override
  String get storageAccessExplained =>
      'Niman loeb teie märgisi tavalistena failidena, seega peab Android '
      'andma kõigi failide juurdepääsu. Midagi ei saadeta ja luuakse ainult '
      'valitud kogu kaust.';
  @override
  String folderAccessDenied(Object error) =>
      'Süsteem ei lubanud kausta ligipääsu: $error';
  @override
  String folderPickFailed(Object error) => 'Kausta valik ebaõnnestus: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Kogu aadress';
  @override
  String get reindexTitle => 'Indekseeri uuesti hetkel';
  @override
  String get reindexDone => 'Uuesti indekseerimine lõpetatud';
  @override
  String get reindexFailed => 'Kogu ei õnnestunud uuesti lugeda';
  @override
  String get closeLibraryTitle => 'Sulge kogu';
  @override
  String get exportLogTitle => 'Ekspordi silumise logid';
  @override
  String get exportLogSubtitle =>
      'Salvestage registreeritud sündmused faili, mille te valite';
  @override
  String get exportLogEmpty => 'Logi bufer on tühi';
  @override
  String get quickNoteUnset => 'Määramata';
  @override
  String exportLogDone(Object target) => 'Logid eksporditud $target';
  @override
  String exportLogFailed(Object error) => 'Ekspordi ebaõnnestus: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) => '„$term” täpset täissõna vastet ei ole';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Asendatud $occurrences esinemised „$term” $notes märgist';
  @override
  String replaceSkipped(int skipped) => ' ($skipped avatud märgist jäetud)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '„$term” täpset täissõna vastet ei ole'
      '${only == null ? '' : ' ei leitud $only-s'}';
  @override
  String get replaceScopeWholeLibrary => 'terve kogu';
  @override
  String replaceScopeNote(String note) => 'failis $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? '1 märkes' : '$count märkides';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 märget ei õnnestunud kirjutada)'
      : ' ($count märget ei õnnestunud kirjutada)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versioon';
  @override
  String get changelogTitle => 'Muudatuste logi';
  @override
  String get changelogEmpty => 'Muudatuste logis ei ole kirjeid';
  @override
  String get changelogProjectsNotice =>
      'Projektid on aktiivses arenduses: nende toimimine võib tulevastes '
      'uuendustes veel muutuda.';

  @override
  String changelogWhatsNew(String version) => 'Uut versioonis $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Ajalugu';
  @override
  String get noteMenuTooltip => 'Märkme toimingud';
  @override
  String get historyCurrentVersion => 'Praegune versioon';
  @override
  String get historyCurrentSubtitle => 'Märge praegusel kujul';
  @override
  String get historyToday => 'Täna';
  @override
  String get historyYesterday => 'Eile';
  @override
  String get historyReasonSession => 'enne muutmist';
  @override
  String get historyReasonInterval => 'muutmise ajal';
  @override
  String get historyReasonRestore => 'enne taastamist';
  @override
  String get historyReasonSync => 'enne sünkroonimist';
  @override
  String get historyReasonReplace => 'enne asendamist';
  @override
  String get historyReasonExternal => 'muudetud väljaspool Nimani';
  @override
  String get historyReasonUnknown => 'taasleitud';
  @override
  String get historySyncBase => 'sünkroonimisalus';
  @override
  String get historyEmpty =>
      'Versioone veel pole. Niman salvestab ühe, kui hakkad märget muutma, '
      'ning seejärel kirjutamise ajal kõige rohkem ühe iga paari minuti järel.';
  @override
  String historyKept(int kept, int limit) =>
      'Säilitatud versioone: $kept/$limit';
  @override
  String get historyBaseKept =>
      'Sünkroonimisalus säilitatakse ka üle piirangu.';
  @override
  String get historyOff =>
      'Ajalugu on selles kogus välja lülitatud (Seaded, Prügikast ja ajalugu).';
  @override
  String get historyKeepAction => 'Säilita see versioon…';
  @override
  String get historyKeepTitle => 'Säilita versioon nimega';
  @override
  String historyKeptDone(String name) => 'Salvestatud nimega "$name"';
  @override
  String get historyReasonKept => 'käsitsi säilitatud';
  @override
  String get historyKeptRelease => 'Ära enam säilita';
  @override
  String get historyCompareTooltip => 'Võrdle kahte versiooni';
  @override
  String get historyCompareAction => 'Võrdle';
  @override
  String get historyComparePick => 'Vali võrdlemiseks kaks versiooni';
  @override
  String get historyCompareVersionsSubtitle =>
      'Mis muutus vanemast versioonist uuemani';
  @override
  String get historyLoadFailed => 'Ajalugu ei õnnestunud lugeda';
  @override
  String get historyCompareSubtitle => 'Võrreldud praeguse versiooniga';
  @override
  String get historyTabChanges => 'Muudatused';
  @override
  String get historyTabVersion => 'Versioon';
  @override
  String get historyNoChanges => 'Sama tekst mis praeguses versioonis.';
  @override
  String get historyRestoreAction => 'Taasta see versioon';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Kas taastada versioon $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Praegune tekst salvestatakse enne ajalukku, nii et saad alati tagasi '
      'minna.';
  @override
  String get historyRestoreConfirm => 'Taasta';
  @override
  String historyRestored(String when) => 'Versioon $when taastati';
  @override
  String get historyRestoreFailed => 'Versiooni ei õnnestunud taastada';
  @override
  String get actionUndo => 'Võta tagasi';
  @override
  String diffLineRange(int start, int end) => 'Read $start–$end';
  @override
  String diffLineSingle(int line) => 'Rida $line';
  @override
  String diffUnchanged(int count) => '$count muutmata rida';
  @override
  String get historyTakeHunk => 'Taasta siin';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Taasta 1 muudatus' : 'Taasta $count muudatust';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Valitud muudatused pöörduvad tagasi selle versiooni teksti juurde. '
      'Märkme praegune kuju säilitatakse enne versioonina, nii et saad selle '
      'tagasi võtta.';
  @override
  String get historyNoteChangedReloaded =>
      'Märge muutus, kui sa siin olid — võrdlus on värskendatud.';
  @override
  String get historyVersionsTitle => 'Säilitatavad versioonid';
  @override
  String get historyVersionsSubtitle => 'Iga märkme kohta';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Pole' : '$count';
  @override
  String get historyIntervalTitle => 'Versioonide vähim vahe';
  @override
  String get historyIntervalSubtitle =>
      'Kirjutamise ajal; märkme muutmise alustamine salvestab alati ühe';
  @override
  String get historyIntervalOff => 'Ühtegi versiooni ei säilitata';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkriptsioon';
  @override
  String get transcriptionModelTitle => 'Mudel';
  @override
  String get transcriptionModelNone => 'Puudub';
  @override
  String get transcriptionLanguageTitle => 'Keel';
  @override
  String get transcriptionLanguageSubtitle =>
      'Keel, mida su salvestistes räägitakse. Selle määramine on täpsem kui '
      'tuvastamine.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Nagu rakendus ($language)';
  @override
  String get transcriptionLanguageDetect => 'Tuvasta automaatselt';
  @override
  String get transcriptionModelsTitle => 'Transkriptsioonimudelid';
  @override
  String transcriptionModelsUsed(String size) => 'Kasutusel $size';
  @override
  String get transcriptionModelsInstalled => 'Allalaaditud';
  @override
  String get transcriptionModelsDownloading => 'Allalaadimisel';
  @override
  String get transcriptionModelsAvailable => 'Saadaval';
  @override
  String get transcriptionModelsFooter =>
      'Mudelid jäävad selle seadme rakenduse salvestusruumi. Neid ei '
      'kopeerita teeki ega sünkroonita.';
  @override
  String get transcriptionModelDefault => 'Vaikimisi';
  @override
  String get transcriptionModelSlow => 'Aeglane';
  @override
  String get transcriptionModelHintTiny => 'Kiireim, kõige ebatäpsem';
  @override
  String get transcriptionModelHintBase =>
      'Hea tasakaal kiiruse ja täpsuse vahel';
  @override
  String get transcriptionModelHintSmall => 'Täpsem, umbes 3× aeglasem';
  @override
  String get transcriptionModelHintMedium => 'Väga täpne, telefonis aeglane';
  @override
  String get transcriptionModelHintLarge => 'Kõige täpsem, vajab palju mälu';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Kas kustutada mudel $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'See vabastab $size. Saad mudeli hiljem uuesti alla laadida.';
  @override
  String get downloadFailed =>
      'Allalaadimine ebaõnnestus. Kontrolli ühendust ja proovi uuesti.';
  @override
  String get actionRetry => 'Proovi uuesti';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Ühendus katkes, proovitakse uuesti…';
  @override
  String downloadPaused(String progress) => 'Peatatud: $progress';
  @override
  String get actionResume => 'Jätka';
  @override
  String get audioTranscribe => 'Transkribeeri';
  @override
  String get audioTrim => 'Lõika';
  @override
  String get audioTrimWavOnly => 'Lõigata saab ainult WAV-klippe';
  @override
  String get audioTrimFailed => 'Klippi ei õnnestunud lõigata.';
  @override
  String get audioTrimReplaced => 'Asendatud. Vana klipp on prügikastis.';
  @override
  String get audioTranscriptNote => 'Salvesta transkriptsioon märkmena';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name on juba olemas. Kas asendada?';
  @override
  String get audioTranscriptNoteFailed => 'Märkust ei õnnestunud salvestada.';
  @override
  String get audioTranscribeUnsupported =>
      'Selles seadmes ainult WAV-salvestised';
  @override
  String get transcriptionQueued => 'Järjekorras';
  @override
  String get transcriptionPreparing => 'Heli ettevalmistamine…';
  @override
  String transcriptionRunning(int percent) => 'Transkribeerimine… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Mudeli $model allalaadimine · $percent%';
  @override
  String get transcriptionSaved => 'Transkriptsioon lisati kirjeldusse';
  @override
  String get transcriptionNoSpeech => 'Selles salvestises kõnet ei tuvastatud';
  @override
  String get transcriptionFailed => 'Transkribeerimine ebaõnnestus';
  @override
  String get transcriptionPickModelTitle => 'Vali mudel';
  @override
  String get transcriptionPickModelBody =>
      'Transkribeerimine toimub selles seadmes ja salvestist ei saadeta '
      'kuhugi. Mudel laaditakse alla vaid korra.';
  @override
  String get transcriptionPickModelAction => 'Laadi alla ja transkribeeri';
  @override
  String get transcriptionModelRecommended => 'Soovitatud';
  @override
  String get transcriptionExistingTitle =>
      'Sellel salvestisel on juba kirjeldus';
  @override
  String get transcriptionExistingBody =>
      'Kas asendada see transkriptsiooniga või lisada transkriptsioon selle '
      'alla?';
  @override
  String get transcriptionAppend => 'Lisa alla';
  @override
  String get transcriptionReplace => 'Asenda';
  @override
  String get settingsSectionSync => 'Sünkroonimine';
  @override
  String get syncNotConfigured => 'Selle kogu jaoks pole seadistatud';
  @override
  String get syncNeverSynced => 'Pole kunagi sünkroonitud';
  @override
  String syncLastSynced(String when) => 'Sünkroonitud: $when';
  @override
  String get syncRunning => 'Sünkroonimine…';
  @override
  String syncScreenSubtitle(String library) => 'Kogu $library';
  @override
  String get syncUrlLabel => 'Kausta aadress';
  @override
  String get syncUrlRequired => 'Sisestage serveri aadress';
  @override
  String get syncUrlHint =>
      'Kaust peab olemas olema. Kopeeri aadress nii, nagu server '
      'seda näitab.';
  @override
  String get syncBackendWebdav => 'WebDAV-server';
  @override
  String get syncBackendFolder => 'Kohalik kaust';
  @override
  String get syncFolderLabel => 'Kaust';
  @override
  String get syncFolderChoose => 'Vali kaust…';
  @override
  String get syncFolderHint =>
      'Selle seadme kaust, mida mõni teine tööriist sünkroonis hoiab — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Teek sünkroonitakse sellega '
      'nagu serveriga.';
  @override
  String get syncFolderRequired => 'Vali esmalt kaust';
  @override
  String get syncHttpWarning =>
      'Krüptimata ühendus: sobib VPN-i kaudu või kohtvõrgus.';
  @override
  String get syncUserLabel => 'Kasutaja';
  @override
  String get syncUserHint =>
      'Jäta tühjaks, kui server kasutajatunnuseid ei küsi.';
  @override
  String get syncPasswordLabel => 'Parool';
  @override
  String get syncPasswordHint =>
      'Hoitakse selle seadme võtmehoidjas, mitte kunagi kogu '
      'failides.';
  @override
  String get syncPasswordKeepHint =>
      'Jäta tühjaks, et salvestatud parool alles jääks.';
  @override
  String get syncShowPassword => 'Kuva parool';
  @override
  String get syncHidePassword => 'Peida parool';
  @override
  String get syncTestAction => 'Testi ühendust';
  @override
  String get syncTesting => 'Testimine…';
  @override
  String get syncRetargetWarning =>
      'Uue aadressi või kasutajaga algab järgmine sünkroonimine '
      'otsast peale, nagu esimene sünkroonimine.';
  @override
  String get syncTestOk => 'Ühendus töötab';
  @override
  String get syncModeFull => 'Täisrežiim';
  @override
  String get syncModeCompatible => 'Ühilduvusrežiim';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lugemine, kirjutamine ja kustutamine';
  @override
  String get syncCapEtags => 'Failide sõrmejäljed (ETag)';
  @override
  String get syncCapNoEtags => 'Failide sõrmejälgi pole (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Võrdlen suurust ja kuupäeva; kahtluse korral laadin '
      'uuesti alla';
  @override
  String get syncCapGuarded => 'Kaitstud kirjutamine';
  @override
  String get syncCapUnguarded => 'Kaitseta kirjutamine';
  @override
  String get syncCapUnguardedDetail =>
      'Kontrollin faili serveris vahetult enne kirjutamist';
  @override
  String get syncCapMove => 'Ümbernimetamine ilma uuesti üles laadimata';
  @override
  String get syncCapNoMove => 'Serveris ümbernimetamist pole';
  @override
  String get syncCapNoMoveDetail =>
      'Ümbernimetamisest saab kustutamine ja uus üleslaadimine';
  @override
  String get syncCompatibleNote =>
      'Ühilduvusrežiimis töötab sünkroonimine samamoodi, '
      'lihtsalt mõne päringu võrra rohkem.';
  @override
  String get syncTestInvalidUrl => 'Sobimatu aadress';
  @override
  String get syncTestInvalidUrlHint =>
      'Sisesta http:// või https:// aadress, ilma kasutaja ja '
      'paroolita.';
  @override
  String get syncTestOffline => 'Server pole kättesaadav';
  @override
  String get syncTestOfflineHint =>
      'Kas VPN on sees? Aadress 10.x või 192.168.x töötab ainult '
      'samast võrgust.';
  @override
  String get syncTestAuth => 'Kasutaja või parool lükati tagasi';
  @override
  String get syncTestAuthHint => 'Kontrolli neid ja testi uuesti.';
  @override
  String get syncTestNotFound => 'Kausta pole olemas';
  @override
  String get syncTestNotFoundHint => 'Loo see serveris või paranda aadress.';
  @override
  String get syncTestUnsupported => 'See pole WebDAV-kaust';
  @override
  String get syncTestUnsupportedHint => 'Server vastab, aga mitte WebDAV-ina.';
  @override
  String get syncTestFailed => 'Test ei õnnestunud';
  @override
  String get syncSaveFailed =>
      'Seaded ei salvestunud: parooli ei õnnestunud siia salvestada.';
  @override
  String get syncTestCertificate => 'Sertifikaat ei ole usaldusväärne';
  @override
  String get syncTestCertificateHint =>
      'Sertifikaati ei saa kontrollida. Usalda seda ainult siis, kui selle '
      'sõrmejälg vastab serveri näidatule.';
  @override
  String get syncCertTrustTitle => 'Kas usaldada seda sertifikaati?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Sertifikaati hostile $host ei saa kontrollida.\n\nSHA-256 '
      'sõrmejälg:\n$fingerprint\n\nUsalda seda ainult siis, kui see on '
      'oodatud sertifikaat. Niman aktsepteerib selle sihtkoha jaoks '
      'ainult seda üht sertifikaati ja ühtegi teist mitte.';
  @override
  String get syncCertTrustAction => 'Usalda seda sertifikaati';
  @override
  String get syncCertTrustedTitle => 'Sertifikaat on usaldusväärne';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Kas unustada see sertifikaat?';
  @override
  String get syncCertForgetBody =>
      'Seda sihtkohta kontrollitakse uuesti seadme sertifikaadihoidla vastu ja '
      'iseallkirjastatud sertifikaat tuleb veel kord kinnitada. Muu ei muutu.';
  @override
  String get syncCertForgetAction => 'Unusta';
  @override
  String get syncNowAction => 'Sünkrooni kohe';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Aadress, kasutaja ja parool';
  @override
  String get syncRetestTitle => 'Testi serverit uuesti';
  @override
  String syncProbedAgo(String when) => 'Viimane test: $when';
  @override
  String get syncDisconnectTitle => 'Katkesta selle kogu ühendus';
  @override
  String get syncDisconnectSubtitle => 'Failid jäävad siia ja serverisse';
  @override
  String get syncDisconnectConfirmTitle => 'Kas katkestada sünkroonimine?';
  @override
  String get syncDisconnectConfirmBody =>
      'See kogu ei sünkrooni enam selles seadmes. Ühtegi faili '
      'ei kustutata, ei siin ega serveris. Kui ühendad selle '
      'uuesti, algab esimene sünkroonimine otsast peale.';
  @override
  String get syncDisconnectConfirm => 'Katkesta ühendus';
  @override
  String get syncFirstTitle => 'Esimene sünkroonimine';
  @override
  String get syncFirstIntro => 'Võrdlesin kogu serveris oleva kaustaga:';
  @override
  String get syncFirstUpload => 'Üles laadida';
  @override
  String get syncFirstDownload => 'Alla laadida';
  @override
  String get syncFirstBoth => 'Mõlemal pool';
  @override
  String get syncFirstBothHint =>
      'Samad: ülekannet pole. Erinevad: vaja lahendada';
  @override
  String get syncFirstNoDelete =>
      'Esimene sünkroonimine ei kustuta midagi, ei siin ega '
      'serveris.';
  @override
  String get syncStartAction => 'Alusta';
  @override
  String syncMassTrashTitle(int count) => 'Kas viia $count faili prügikasti?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Serverist puudub $total sünkroonitud failist $count. '
      'Tavaliselt tähendab see valet aadressi, ühendamata NAS-i '
      'ketast või kogemata tühjendatud kausta.';
  @override
  String get syncMassTrashHint =>
      'Kui kustutasid need tõesti mõnes teises seadmes, kinnita: '
      'siin lähevad need prügikasti.';
  @override
  String get syncMassTrashConfirm => 'Vii prügikasti';
  @override
  String syncMassDeleteTitle(int count) =>
      'Kas kustutada serverist $count faili?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Siin puudub $total sünkroonitud failist $count. Kui sa '
      'neid ei kustutanud, tühista ja kontrolli kogu kausta.';
  @override
  String get syncMassDeleteConfirm => 'Kustuta serverist';
  @override
  String get syncStageConnecting => 'Serveriga ühendamine…';
  @override
  String get syncStageComparing => 'Serveriga võrdlemine…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sünkroonimine · $done/$total';
  @override
  String get syncStatusWarnings => 'Sünkroonitud hoiatustega';
  @override
  String syncConflictsHeader(int count) => 'Muudetud siin ja serveris · $count';
  @override
  String get syncConflictHint => 'Kumbagi versiooni ei puudutatud';
  @override
  String get syncResolveAction => 'Lahenda';
  @override
  String syncFailuresHeader(int count) => 'Sünkroonimata · $count';
  @override
  String get syncFailuresHint => 'Proovitakse uuesti järgmisel sünkroonimisel';
  @override
  String get syncAbortAuth => 'Server lükkas parooli tagasi';
  @override
  String get syncAbortMissingPassword => 'Parooli pole salvestatud';
  @override
  String get syncAbortOffline => 'Server pole kättesaadav';
  @override
  String get syncAbortRemoteMissing => 'Serveris olevat kausta enam pole';
  @override
  String get syncAbortUnsupported => 'Server ei tööta enam WebDAV-ina';
  @override
  String get syncAbortFailed => 'Sünkroonimine ei õnnestunud';
  @override
  String get syncAbortNotConfirmed => 'Sünkroonimine tühistati';
  @override
  String get syncAbortNothingTouched =>
      'Ühtegi faili ei puudutatud. Sinu muudatused jäävad siia '
      'kuni järgmise õnnestunud sünkroonimiseni.';
  @override
  String syncLastSuccess(String when) =>
      'Viimane õnnestunud sünkroonimine: $when';
  @override
  String get syncNoSuccessYet => 'Õnnestunud sünkroonimist veel pole';
  @override
  String get syncUpdatePasswordAction => 'Uuenda parooli';
  @override
  String get syncRetryAction => 'Proovi uuesti';
  @override
  String get syncOpenSettingsAction => 'Seaded';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sünkroonitud · 1 mujal kustutatud fail on prügikastis'
      : 'Sünkroonitud · $count mujal kustutatud faili on '
            'prügikastis';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sünkroonitud · 1 lahendamata konflikt'
      : 'Sünkroonitud · $count lahendamata konflikti';
  @override
  String get syncShowAction => 'Kuva';
  @override
  String get syncConflictTitle => 'Lahenda konflikt';
  @override
  String get syncConflictBinary =>
      'See pole tekstifail: vali, milline koopia alles jätta.';
  @override
  String get syncConflictKeepNote =>
      'Koopia, mida alles ei jäta, jääb märkme ajalukku.';
  @override
  String get syncKeepLocal => 'Jäta selle seadme oma';
  @override
  String get syncKeepRemote => 'Jäta serveri oma';
  @override
  String get syncConflictLoadFailed => 'Mõlemat versiooni ei õnnestunud lugeda';
  @override
  String get syncResolveFailed => 'Konflikti ei õnnestunud lahendada';
  @override
  String get syncResolved => 'Konflikt lahendatud';
  @override
  String get syncConflictMoved =>
      'Üks versioon muutus vahepeal: konflikt loeti uuesti, vali uuesti.';
  @override
  String get syncSectionWhen => 'Millal sünkroonida';
  @override
  String get syncAutoTitle => 'Automaatselt';
  @override
  String get syncAutoSubtitle =>
      'Pärast muudatusi, avamisel ja kindla intervalliga';
  @override
  String get syncIntervalTitle => 'Serveri kontrollimise intervall';
  @override
  String get syncIntervalSubtitle => 'Ainult siis, kui rakendus on avatud';
  @override
  String get syncIntervalDialogBody =>
      'Et näha teistes seadmetes tehtud muudatusi, kui rakendus on avatud. '
      'Valikuga „Mitte kunagi“ ainult pärast muudatusi ja avamisel.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minut' : '$count minutit';
  @override
  String get syncIntervalNever => 'Mitte kunagi';
  @override
  String get syncWifiOnlyTitle => 'Ainult Wi-Fi kaudu';
  @override
  String get syncWifiOnlySubtitle =>
      'Mobiilse andmesidega sünkrooni ainult käsitsi';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 muudatus ootab' : '$count muudatust ootab';
  @override
  String syncRetryIn(String wait) => 'uus katse $wait pärast';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Ootab Wi-Fi-ühendust';
  @override
  String get syncWaitingForNetwork => 'Ootab ühendust';
  @override
  String get syncMobileDataHint =>
      '„Sünkrooni kohe“ kasutab siiski mobiilset andmesidet.';
  @override
  String get syncQueueKeptHint =>
      'Muudatused jäävad siia ka siis, kui rakenduse sulged, ja saadetakse '
      'ise ära, kui server vastab.';
  @override
  String get syncAutoPaused => 'Automaatne sünkroonimine on peatatud';
  @override
  String get syncPausedAuthHint =>
      'See jätkub, kui uuendad parooli või sünkroonid käsitsi.';
  @override
  String get syncPausedServerHint =>
      'See jätkub, kui parandad aadressi või sünkroonid käsitsi.';
  @override
  String get syncPausedConfirmHint =>
      '„Sünkrooni kohe“ näitab, mis eemaldataks, ja küsib enne kinnitust.';
  @override
  String get syncNeedsConfirmation => 'Ootab sinu kinnitust';
  @override
  String get syncMergeIntro =>
      'Muudatused, mis ei kattu, on juba ühendatud; seal, kus need kattuvad, '
      'vali, mis alles jätta.';
  @override
  String get syncMergeClean => 'Kaks versiooni ühinevad ise: miski ei kattu.';
  @override
  String get syncMergeNoBase =>
      'Ühendamiseks pole ühist versiooni: igas kohas, kus kaks koopiat '
      'erinevad, valid sina.';
  @override
  String syncMergeOverlap(int index, int total) => 'Kattuvus $index / $total';
  @override
  String get syncMergeFromLocal => 'Sellest seadmest';
  @override
  String get syncMergeFromRemote => 'Serverist';
  @override
  String get syncMergeRemovedLines => 'Eemaldatud read';
  @override
  String get syncMergeAbsentLines => 'Pole selles koopias';
  @override
  String get syncMergeKeepLocal => 'Minu';
  @override
  String get syncMergeKeepRemote => 'Serveri';
  @override
  String get syncMergeKeepBoth => 'Mõlemad';
  @override
  String get syncMergeSave => 'Salvesta ühendamine';
  @override
  String get syncMergeKeepWhole => 'Või jäta alles üks terve koopia';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Jäta vahele';
  @override
  String get welcomeNext => 'Edasi';
  @override
  String get welcomeBack => 'Tagasi';
  @override
  String get welcomeStart => 'Alusta kirjutamist';
  @override
  String get welcomeClose => 'Sulge';
  @override
  String get welcomeNotesTitle => 'Sinu märkmed on failid';
  @override
  String get welcomeNotesBody =>
      'Üks märge on üks .md-fail sinu valitud kaustades. Pole kontot ega '
      'meie oma vormingut: need jäävad sinu omaks ka ilma Nimanita ja '
      'sünkroonitakse sinu enda serveriga.';
  @override
  String get welcomeModesTitle => 'Kirjuta nii, nagu meeldib';
  @override
  String get welcomeModesBody =>
      'Näe märget kirjutamise ajal kohe vormindatuna või kirjuta selle '
      'Markdowni. Märkidega [[ lingid teise märkme; valemid ja '
      'diagrammid joonistuvad ise.';
  @override
  String get welcomeKindsTitle => 'Märge võib olla enamat';
  @override
  String get welcomeKindsBody =>
      'Ostunimekiri, tahvel, kaardipakk, esitlus. Muutub vaid see, '
      'kuidas sa seda näed: fail jääb märkmeks.';
  @override
  String get welcomeWorkTitle => 'Võta ette midagi suurt';
  @override
  String get welcomeWorkBody =>
      'Projekt hoiab koos romaani, kursust, lõputööd või tarkvara. '
      'Whiteboardil paigutad märkmeid ja pilte ning ühendad need '
      'nooltega.';
  @override
  String get welcomeReadTitle => 'Loe ja õpi';
  @override
  String get welcomeReadBody =>
      'PDF-id, raamatud ja koomiksid avanevad sealt, kus pooleli jäid. '
      'See, mille esile tõstad, läheb märkmesse ja sellest võivad saada '
      'kordamiskaardid.';
  @override
  String get welcomeDaysTitle => 'Hoia oma päevadel silma peal';
  @override
  String get welcomeDaysBody =>
      'Ülesanded tähtaegade ja meeldetuletustega, märge päevas päevikus, '
      'sündmused kalendris. Avaleht koondab selle, mida täna vaja läheb.';
  @override
  String get welcomeQuestionTitle => 'Kas oled varem Markdowni kirjutanud?';
  @override
  String get welcomeQuestionNote =>
      'See määrab ainult, kuidas rakendus käivitub. Iga redaktori '
      'saad igal ajal sisse või välja lülitada jaotises Seaded → '
      'Redaktor.';
  @override
  String get welcomeAnswerNone => 'Mitte kunagi';
  @override
  String get welcomeAnswerNoneHint =>
      'Otse-redaktor, ja Markdown-allikat ei pakuta enne, kui selle '
      'sisse lülitad.';
  @override
  String get welcomeAnswerSome => 'Natuke';
  @override
  String get welcomeAnswerSomeHint =>
      'Otse-redaktor avab märkmed; Markdown-allikas on ühe lüliti '
      'kaugusel.';
  @override
  String get welcomeAnswerFluent => 'Kogu aeg';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown-allikas, nii nagu rakendus tuleb.';
  @override
  String get welcomeTourOffer => 'Näita mulle rakendust';
  @override
  String get welcomeTourOfferNote =>
      'Ringkäik algab, kui sinu esimene kogu on avatud, ja osutab '
      'päris juhtelementidele.';
  @override
  String get welcomeDeckCommand => 'Mida Niman oskab';
  @override
  String get welcomeTourCommand => 'Tee ringkäik';
  @override
  String get tourDone => 'Valmis';
  @override
  String get tourOfferTitle => 'Kas näitan sulle?';
  @override
  String get tourOfferBody =>
      'Mõned sammud läbi rakenduse, osutades päris '
      'juhtelementidele. Võid peatuda mis tahes sammul ja jätkata '
      'hiljem käsukataloogist.';
  @override
  String get tourOfferYes => 'Näita';
  @override
  String get tourOfferNo => 'Mitte praegu';
  @override
  String get tourTreeTitle => 'Sinu kogu';
  @override
  String get tourTreeBody =>
      'See on kaust, mille valisid, kaust kausta haaval. Kõik, mida '
      'teed failiga väljaspool Nimani, ilmub siia kohe, kui see '
      'saabub.';
  @override
  String get tourCreateTitle => 'Loo märge';
  @override
  String get tourCreateBody =>
      'Märkmed, nimekirjad, häälemärkmed, mallid, kaustad ja kiirmärge '
      'algavad kõik siit.';
  @override
  String get tourNoteTitle => 'Üks märge korraga';
  @override
  String get tourNoteBody =>
      'Märge ekraanil; avatud jäävad vahelehtedele selle kohal, ja '
      'laias aknas saab kõrvale avada teise paneeli.';
  @override
  String get tourModesTitle => 'Kolm viisi kirjutada';
  @override
  String get tourModesBody =>
      'Kirjuta Markdown-allikas, kirjuta see nii, nagu loetakse, '
      'või loe seda — see lüliti on märkme kaupa ja kogu seade '
      'otsustab, mis avaneb.';
  @override
  String get tourToolbarTitle => 'Tööriistariba';
  @override
  String get tourToolbarBody =>
      'Vormindus real, kus oled, ja samad toimingud paremklõpsul. '
      'Iga konstruktsioon, mida Niman loeb, on spikris.';
  @override
  String get tourCheatsheetTitle => 'Iga konstruktsioon, kõrvale kirjutatud';
  @override
  String get tourCheatsheetBody =>
      'See on spikker. Iga näidet saab kopeerida ja Sisesta paneb '
      'selle avatud märkmesse.';
  @override
  String get tourCheatsheetOpen => 'Ava see';
  @override
  String get tourDockTitle => 'Liigendus, sildid, ajalugu';
  @override
  String get tourDockBody =>
      'Märkme liigendus, selle sildid ja varasemad versioonid, '
      'kõrval. Telefonis avab märkme menüü samad kolm.';
  @override
  String get tourLibraryTitle => 'Kogu menüü';
  @override
  String get tourLibraryBody =>
      'Sinu kogu nimi on ribal esimesena. Selle menüü avab teise kogu, '
      'näitab sünkroonimist, impordib kausta ja sulgeb selle.';
  @override
  String get tourPlacesBody =>
      'Avaleht, Märkmed, Ülesanded, Päevik, Raamatud, Õppimine, '
      'Projektid ja Statistika, igaüks oma nimega. Paremklõps ühel avab '
      'selle menüü: ava see märkmete kõrval või peida see ribalt.';
  @override
  String get tourBarBody =>
      'Neli kohta, mida kasutad kõige rohkem; need valib Seaded → '
      'Navigeerimine. Ülejäänud on jaotises Veel.';
  @override
  String get tourColumnTitle => 'Veerg igale kohale';
  @override
  String get tourColumnBody =>
      'Märkmete kõrval on igal kohal oma veerg: Märkmete puu, Ülesannete '
      'vaated, Päeviku kuu, Raamatute riiulid, Õppimise pakid. Koha '
      'vajutamine, kus oled, näitab või peidab selle.';
  @override
  String get tourSearchBody =>
      'Märkmed, ülesanded, käsud ja seaded ühes otsingus: kirjuta, et '
      'hüpata ühe juurde või see käivitada.';
  @override
  String get tourCreatePhoneBody =>
      'Plussmärk avab lehe Uus: märke, ülesande, sündmuse, tänase päeviku '
      'sissekande ja muu. Pikalt all hoides teeb see seda, milleks koht '
      'on.';
  @override
  String get tourMoreBody =>
      'Kohad, mille riba välja jätab, siis kogu — vaheta, sünkroonimine, '
      'import, prügikast — ja Seaded.';
  @override
  String get tourNotePhoneBody =>
      'Märge ekraanil. Avatud märked jäävad lahti: ribal olev arv avab '
      'nende loendi.';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Märgi pesastatud märkeruudud';
  @override
  String get cascadeChecklistSubtitle =>
      'Märkeruudu märkimine märgib ka selle alla pesastatud. Märgi '
      'eemaldamine jätab need puutumata.';
  @override
  String get linkPreviewTitle => 'Linkide eelvaade';
  @override
  String get linkPreviewSubtitle =>
      'Liiguta hiir lugemisvaates lingi kohale või hoia redaktoris lingi '
      'kohal all Ctrl (Macis ⌘), et näha väikesel kaardil märget, millele '
      'see viitab. Puuteekraanil vajuta lugemisvaates linki pikalt.';
  @override
  String get linkPreviewOpen => 'Ava';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Ehita indeks uuesti üles';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Kas mõtlesid $fix?';
  @override
  String get templateHintNoFix =>
      'Parandust ei pakuta — tekst jääb kirjutatud kujul.';
  @override
  String get templateHintFixAction => 'Paranda';
  @override
  String get templateHintDismissAction => 'Aldesta';
  @override
  String templateProblems(int count) => count == 1
      ? '1 probleem selles šabloonis'
      : '$count probleemi selles šabloonis';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Pealkirjad: $named';
  @override
  String wikilinkBlocksIn(String named) => 'Plokid: $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Pealkirjad kogu kogus';
  @override
  String get wikilinkBlocksEverywhere => 'Plokid kogu kogus';
  @override
  String wikilinkPlacesIn(String named) => 'Kohad: $named';
  @override
  String get wikilinkThisNote => 'see märge';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ükski pealkiri ei vasta päringule „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ükski plokk ei vasta päringule „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ükski märge ei vasta päringule „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Ükski fail ei vasta päringule „$query“.';
  @override
  String get wikilinkNoHeading => 'selles märkes pole sellenimelist pealkirja';
  @override
  String get wikilinkNoBlock => 'selles märkes pole sellise ID-ga plokki';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ühelgi kogu märkel pole sellist pealkirja';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ühelgi kogu märkel pole sellise ID-ga plokki';
  @override
  String get wikilinkNoNote => 'kogus pole midagi selle nime või aliasega';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Leht valitakse, mitte ei nimetata nimekirjast: kirjuta selle number.';
  @override
  String get wikilinkFooterMove => 'liiguta';
  @override
  String get wikilinkFooterOr => 'või';
  @override
  String get wikilinkFooterInsert => 'sisesta';
  @override
  String get wikilinkFooterClose => 'sulge';
  @override
  String get suggesterPageHint => 'kirjuta number';
  @override
  String get suggesterChapterHint => 'nimeta fail raamatus';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'avatud loogsulud ilma lõputa: miski ei sulge seda kohatäidet';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tühi kohatäide: sulgude vahel pole nime';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'tundmatu kohatäide „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” ilma sildita: see ei küsi midagi ja kohatäide jääb paigale';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” ilma nimeta: see ei loenda midagi ja kohatäide jääb paigale';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” ei võta filtreid: kursorit ei asetata ja kohatäide jääb paigale';
  @override
  String get templateProblemUnclosedQuote =>
      'sulgemata jutumärk kuupäevaformaatis: kõik selle järel loetakse '
      'tavalise '
      'tekstina';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'tundmatu kuupäevatoken „$token”';
  @override
  String get templateProblemEmptyFilter => 'tühi filter: „|” järel pole nime';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” liigutab kuupäeva: liigutamist võtavad vastu ainult $formats, '
      'ja ainult enne ükskõik millist muud filtrit';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” ei ole kuupäeva liigutamine: liigutamine on arv ja ühik, nagu '
      '„+7d” või „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” kinnitub $units külge, mitte „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” vajab laiuse jaoks arvu ja „$argument” pole see';
  @override
  String templateProblemUnknownFilter(String name) => 'tundmatu filter „$name”';
  @override
  String get diagramTitle => 'Diagramm';

  @override
  String get fullScreen => 'Täisekraan';
  @override
  String get commandInsertDiagram => 'Lisa diagramm…';

  @override
  String get toolbarDiagram => 'Diagramm';

  @override
  String diagramAllKinds(int count) => 'Kõik $count liiki';

  @override
  String get diagramCommonKinds => 'Levinumad liigid';

  @override
  String diagramOpensBuilder(String kind) => '$kind, avab koostaja';

  @override
  String diagramInsertsStarter(String kind) => '$kind, lisab näidise';

  @override
  String get diagramKindFlowchart => 'Vooskeem';

  @override
  String get diagramHintFlowchart => 'Sammud ja valikud';

  @override
  String get diagramKindSequence => 'Jadadiagramm';

  @override
  String get diagramHintSequence => 'Sõnumid järjest';

  @override
  String get diagramKindPie => 'Sektordiagramm';

  @override
  String get diagramHintPie => 'Osad tervikust';

  @override
  String get diagramKindGantt => 'Gantti diagramm';

  @override
  String get diagramHintGantt => 'Ülesanded kuupäevadel';

  @override
  String get diagramKindMindMap => 'Mõttemap';

  @override
  String get diagramHintMindMap => 'Ideed juure ümber';

  @override
  String get diagramKindTimeline => 'Ajajoon';

  @override
  String get diagramHintTimeline => 'Sündmused järjest';

  @override
  String get diagramKindClass => 'Klassidiagramm';

  @override
  String get diagramHintClass => 'Tüübid ja seosed';

  @override
  String get diagramKindState => 'Olekudiagramm';

  @override
  String get diagramHintState => 'Olekud ja üleminekud';

  @override
  String get diagramKindEr => 'Olemi-suhte diagramm';

  @override
  String get diagramHintEr => 'Olemid ja seosed';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Inimesed ja süsteemid';

  @override
  String get diagramKindRequirement => 'Nõuded';

  @override
  String get diagramHintRequirement => 'Vajadused ja täitjad';

  @override
  String get diagramKindJourney => 'Kasutajateekond';

  @override
  String get diagramHintJourney => 'Ülesande käik';

  @override
  String get diagramKindGitGraph => 'Giti graaf';

  @override
  String get diagramHintGitGraph => 'Harud ja kommitid';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kaardid veergudes';

  @override
  String get diagramKindQuadrant => 'Kvadrant';

  @override
  String get diagramHintQuadrant => 'Punktid kahel teljel';

  @override
  String get diagramKindXyChart => 'XY-diagramm';

  @override
  String get diagramHintXyChart => 'Tulbad ja jooned';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Voogud sõlmede vahel';

  @override
  String get diagramKindBlock => 'Plokkskeem';

  @override
  String get diagramHintBlock => 'Plokid ruudustikul';

  @override
  String get diagramKindPacket => 'Pakett';

  @override
  String get diagramHintPacket => 'Väljad bittide kaupa';

  @override
  String get diagramKindRadar => 'Radardiagramm';

  @override
  String get diagramHintRadar => 'Kõverad telgedel';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Puu pindaladena';

  @override
  String get diagramKindArchitecture => 'Arhitektuur';

  @override
  String get diagramHintArchitecture => 'Teenused ja seosed';

  @override
  String get commandExpandSelection => 'Laienda valikut';

  @override
  String get commandShrinkSelection => 'Ahenda valikut';

  @override
  String get commandGoToHeading => 'Mine pealkirjale';

  @override
  String get commandGoToLine => 'Mine reale';

  @override
  String get commandNextHeading => 'Järgmine pealkiri';

  @override
  String get commandPreviousHeading => 'Eelmine pealkiri';

  @override
  String get commandToggleFold => 'Voldi või laienda';

  @override
  String get commandFoldAll => 'Voldi kõik kokku';

  @override
  String get commandUnfoldAll => 'Laienda kõik';

  @override
  String goToLineHint(int line, int lines) =>
      'Rida $line / $lines. Sisesta reanumber või rida:veerg.';

  @override
  String get commandInsertTemplate => 'Lisa šabloon';
  @override
  String get commandInsertColumns => 'Lisa veerud';

  @override
  String get commandInsertEisenhower => 'Lisa Eisenhoweri maatriks';

  @override
  String get eisenhowerMatrix => 'Eisenhoweri maatriks';

  @override
  String get commandInsertMindMap => 'Lisa mõttemap';

  @override
  String get commandConvertListToMindMap => 'Teisenda loend mõttemapiks';
  @override
  String get commandMoveLineUp => 'Teisalda rida üles';
  @override
  String get commandMoveLineDown => 'Teisalda rida alla';
  @override
  String get commandDuplicateLineUp => 'Dubleeri rida üles';
  @override
  String get commandDuplicateLineDown => 'Dubleeri rida alla';
  @override
  String get commandDeleteLine => 'Kustuta rida';
  @override
  String get commandInsertLineBelow => 'Lisa rida allapoole';
  @override
  String get commandInsertLineAbove => 'Lisa rida ülespoole';
  @override
  String get commandSelectLine => 'Vali rida';

  @override
  String get commandFormatTable => 'Vorminda tabel';
  @override
  String get commandGoToMatchingBracket => 'Mine vastavale sulule';
  @override
  String get commandToggleComment => 'Lülita kommentaar sisse/välja';
  @override
  String get commandJoinLines => 'Ühenda read';
  @override
  String get commandUpperCase => 'Muuda suurtähtedeks';
  @override
  String get commandLowerCase => 'Muuda väiketähtedeks';
  @override
  String get commandTitleCase => 'Muuda pealkirjakujuks';
  @override
  String get commandSortLinesAscending => 'Sorteeri read kasvavalt';
  @override
  String get commandSortLinesDescending => 'Sorteeri read kahanevalt';
  @override
  String get toolMindMapSubtitle => 'Asendab kursoril oleva loendi mõttemapiga';

  @override
  String get toolMindMapNeedsList => 'Kursor ei ole loendis';

  @override
  String get toolEisenhowerSubtitle =>
      'Ruudustik kiireloomulistest ja olulistest ülesannetest';

  @override
  String get eisenhowerUrgent => 'Kiireloomuline';

  @override
  String get eisenhowerNotUrgent => 'Ei ole kiireloomuline';

  @override
  String get eisenhowerImportant => 'Oluline';

  @override
  String get eisenhowerNotImportant => 'Ei ole oluline';

  @override
  String get toolNeedsEditor => 'Märge ei ole redaktoris avatud';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Tekstituvastus';

  @override
  String get ocrIntro =>
      'Loeb skannitud PDF-ide ja piltide teksti nende kõrvale '
      'märkmesse. Kõik toimub selles seadmes: mootor ja iga keel '
      'laaditakse alla üks kord, kui neid esimest korda vaja läheb.';

  @override
  String get ocrEngineTitle => 'Mootor';

  @override
  String get ocrEngineSystem => 'Süsteemi teek';

  @override
  String get ocrEngineBundled => 'Rakendusega kaasas';

  @override
  String get ocrEngineUnavailable => 'Selle seadme jaoks pole mootorit';

  @override
  String get ocrEngineDeleteTitle => 'Kas kustutada mootor?';

  @override
  String get ocrQualityTitle => 'Kvaliteet';

  @override
  String get ocrQualityFast => 'Kiire';

  @override
  String get ocrQualityBest => 'Parim';

  @override
  String get ocrQualityHint =>
      'Kiire: 1–4 MB keele kohta, nobe igas seadmes. Parim: 10–15 '
      'MB keele kohta, parem keeruliste skannide puhul, kaks kuni '
      'kolm korda aeglasem. Igal kvaliteedil on oma keeled.';

  @override
  String get ocrLanguageTitle => 'Vaikekeel';

  @override
  String get ocrAlsoTitle => 'Teine keel';

  @override
  String get ocrAlsoSubtitle => 'Lehtedele, kus on segamini kaks keelt';

  @override
  String get ocrAlsoNone => 'Puudub';

  @override
  String ocrOnDevice(String size) => 'Selles seadmes · $size';

  @override
  String get ocrOtherLanguages => 'Muud keeled';

  @override
  String ocrSearchLanguages(int count) => 'Otsi $count keele seast';

  @override
  String get ocrLanguageDefault => 'Vaikimisi';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Kas kustutada $language?';

  @override
  String ocrDeleteBody(String size) =>
      'See vabastab $size. Fail laaditakse uuesti alla, kui '
      'tekstituvastus seda vajab.';

  @override
  String get ocrRecognizeAction => 'Tuvasta tekst';

  @override
  String get ocrPagesTitle => 'Lehed';

  @override
  String ocrPagesAll(int count) => 'Kõik $count';

  @override
  String ocrPagesThis(int page) => 'See leht ($page)';

  @override
  String get ocrPagesFrom => 'Alates';

  @override
  String get ocrPagesTo => 'kuni';

  @override
  String get ocrSavedAs => 'Salvestatakse nimega';

  @override
  String get ocrSavedAsHint =>
      'Märge faili kõrval, iga lehe jaoks üks jaotis. Otsing leiab '
      'selle nagu iga märkme.';

  @override
  String get ocrPdfHasText =>
      'See PDF sisaldab juba teksti: seda ei pruugi olla vaja tuvastada.';

  @override
  String ocrNeedsDownload(String size) => 'Kõigepealt $size allalaadimist';

  @override
  String get ocrNeedsDownloadHint =>
      'Ainult üks kord: siis töötab võrguühenduseta.';

  @override
  String get ocrDownloadAndRecognize => 'Laadi alla ja tuvasta';

  @override
  String ocrRecognizing(int page, int total) => 'Tuvastan lk $page / $total';

  @override
  String get ocrPreparing => 'Laadin alla, mida tekstituvastus vajab…';

  @override
  String ocrRecognized(int words) => 'Tekst tuvastatud · $words sõna';

  @override
  String get ocrOpenText => 'Ava tekst';

  @override
  String get ocrFailed => 'Tekstituvastus nurjus';

  @override
  String get commandNeedOcrFile => 'Vajab ekraanile PDF-i või pilti';

  @override
  String get ocrTextTitle => 'Tekst';

  @override
  String get ocrScanTitle => 'Skann';

  @override
  String get ocrOpenAsNote => 'Ava märkmena';

  @override
  String get ocrShowText => 'Näita teksti';

  @override
  String get ocrHideText => 'Peida tekst';

  @override
  String get ocrCopyText => 'Kopeeri';
  @override
  String get ocrAreaTitle => 'Tuvastatud tekst';
  @override
  String get ocrAreaAction => 'Ala tekst';
  @override
  String get ocrAreaNothing => 'Teksti ei leitud.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'lk $page: $lines rida kaotas oma koha skannil. Märkused seal '
      'kehtivad kogu lehe kohta.';

  @override
  String ocrRecognizeAgain(int page) => 'Tuvasta lk $page uuesti';

  @override
  String get captureWebPage => 'Salvesta veebileht';

  @override
  String get capturePageField => 'Leht';

  @override
  String get captureFromClipboard => 'Võetud lõikelaualt.';

  @override
  String get captureInvalidUrl => 'Veebiaadress algab http:// või https://.';

  @override
  String get captureRead => 'Loe';

  @override
  String get captureDownloading => 'Laadin alla…';

  @override
  String captureDownloaded(String size) => 'Alla laaditud · $size';

  @override
  String captureFewWords(int words) => 'Leiti ainult $words sõna';

  @override
  String get captureRunningBrowser => 'Lehte käitatakse brauseris…';

  @override
  String get captureBrowserPrivacy =>
      'Brauser töötab peidetult, oma profiiliga, mis pärast kustutatakse: '
      'sinu brauserit ja selle sisselogimisi ei puudutata.';

  @override
  String get captureReadInBrowser => 'Loetud pärast lehe käitamist brauseris';

  @override
  String get captureNoArticle =>
      'Artiklit ei leitud: märkmesse jäävad pealkiri, kirjeldus ja link.';

  @override
  String get captureTitleField => 'Pealkiri';

  @override
  String get captureFolderField => 'Kaust';

  @override
  String get captureAddTag => 'Lisa silt';

  @override
  String get capturePreview => 'Eelvaade';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words sõna · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Laadi $count pilti kausta $folder/';

  @override
  String get captureRemoved => 'Eemaldatud';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts skripti ja $styles stiili';

  @override
  String get captureRemovedMenu => 'Navigeerimismenüü';

  @override
  String get captureRemovedBanner => 'Küpsiste bänner';

  @override
  String captureRemovedAround(int words) => 'Ülejäänud leht · $words sõna';

  @override
  String get captureSaveNote => 'Salvesta märge';

  @override
  String get captureSaving => 'Salvestan…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman ei saanud seda lehte lugeda: see näitab oma teksti alles pärast '
      'sisselogimist või skripti, mida ei õnnestunud käitada. [Ava '
      'link](<$url>), et seda lugeda.';

  @override
  String get captureFailScheme =>
      'Salvestada saab ainult http- ja https-lehti.';

  @override
  String get captureFailRedirects => 'Leht suunab liiga palju kordi ümber.';

  @override
  String get captureFailTimeout => 'Leht ei vastanud õigel ajal.';

  @override
  String get captureFailTooLarge => 'Leht on suurem kui 10 MB.';

  @override
  String get captureFailNotHtml => 'See pole veebileht: fail, PDF või pilt.';

  @override
  String captureFailStatus(String code) => 'Sait vastas veaga ($code).';

  @override
  String get captureFailNetwork =>
      'Lehte ei õnnestunud avada: kontrolli ühendust.';

  @override
  String get captureDropHint => 'Lase lahti, et see leht salvestada';

  @override
  String get captureDropDetail => 'Sellega avaneb salvestamise aken.';

  @override
  String get captureSaveToNiman => 'Salvesta Nimanisse';

  @override
  String get captureBackgroundHint =>
      'Naased brauserisse; teavitus annab teada, kui märge on valmis.';

  @override
  String get captureAppendToNote => 'Lisa märkmele';

  @override
  String get captureAppend => 'Lisa';

  @override
  String captureReadingHost(String host) => 'Loen lehte $host…';

  @override
  String captureSavedTitle(String title) => 'Salvestatud: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words sõna · $images pilti';

  @override
  String get captureSavedUnreadable => 'Salvestatud ilma artiklita';

  @override
  String captureUnreadableBody(String host) =>
      '$host lugeda ei õnnestunud: alles on pealkiri, kirjeldus ja link';

  @override
  String captureQuoteAdded(String note) => 'Tsitaat lisati märkmele $note';

  @override
  String captureQuoteFrom(String title) => 'lehelt „$title“';

  @override
  String captureFailedTitle(String host) => '$host salvestamine ebaõnnestus';

  @override
  String get captureShowFolder => 'Näita kausta';

  @override
  String get captureOpen => 'Ava';

  @override
  String get captureQuote => 'Tsitaat';

  @override
  String captureNewNoteIn(String folder) => 'Uus märge kaustas $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Laadi pildid kausta $folder/';

  @override
  String get highlightAction => 'Tõsta esile';

  @override
  String get highlightMark => 'Esiletõst';
  @override
  String get gatherHighlightsAction => 'Kogu esiletõstud';
  @override
  String get gatherHighlightsEmpty =>
      'Midagi pole veel esile tõstetud ega märkustega varustatud.';
  @override
  String get gatherHighlightsKeep => 'Hoia märkmete märkuses';
  @override
  String get gatherHighlightsKept => 'Salvestatud märkmete märkusesse.';
  @override
  String get gatherHighlightsHeading => 'Esiletõstud';

  @override
  String get highlightRemove => 'Eemalda esiletõst';

  @override
  String get highlightFailed => 'Esiletõstu ei õnnestunud salvestada';

  @override
  String get highlightYellow => 'Kollane';

  @override
  String get highlightGreen => 'Roheline';

  @override
  String get highlightBlue => 'Sinine';

  @override
  String get highlightPink => 'Roosa';

  @override
  String get selectionListen => 'Kuula';

  @override
  String get highlightInYellow => 'Tõsta esile kollasega';

  @override
  String get highlightInGreen => 'Tõsta esile rohelisega';

  @override
  String get highlightInBlue => 'Tõsta esile sinisega';

  @override
  String get highlightInPink => 'Tõsta esile roosaga';

  @override
  String get otherApps => 'Teised rakendused';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Tõlkijad, assistendid, otsing: 1 rakendus'
      : 'Tõlkijad, assistendid, otsing: $count rakendust';

  @override
  String get otherAppsPinned => 'Kinnitatud';

  @override
  String get otherAppsAll => 'Kõik';

  @override
  String get otherAppsPinHint =>
      'Nööpnõel toob rakenduse esimesele lehele, „Teiste rakenduste“ kohale.';

  @override
  String otherAppsFailed(String app) => '$app ei saanud teksti vastu võtta';

  @override
  String get otherAppsBack => 'Tagasi: Veel';

  @override
  String get highlightCopy => 'Kopeeri';

  @override
  String get pasteAsMarkdown => 'Kleebi Markdownina';

  @override
  String get pastedAsTable => 'Kleebiti tabelina';

  @override
  String get pastedAsLink => 'Kleebiti viitena';

  @override
  String get pasteAsText => 'Kleebi tekstina';

  @override
  String attachFailed(String name) => 'Faili $name ei õnnestunud lisada';

  @override
  String get pastedAsMarkdown => 'Kleebitud Markdownina';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Kleebitud Markdownina · lingiga lehele $host';

  @override
  String get settingsAreaNavigation => 'Navigeerimine';

  @override
  String get navigationIntro =>
      'Lohista koht sinna, kuhu soovid; peidetud koht jääb käsupaletti. '
      'Arvutis näitab vasak veerg selles järjekorras kõiki peale peidetute.';

  @override
  String get navigationScopeLibrary => 'See teek';

  @override
  String get navigationScopeDevice => 'Ainult selles seadmes';

  @override
  String get tabMore => 'Veel';
  @override
  String get navigationPhoneBar => 'Telefoni riba';
  @override
  String get navigationSectionBar => 'Ribal';
  @override
  String get navigationSectionMore => 'Jaotises „Veel“';
  @override
  String get navigationSectionHidden => 'Peidetud';
  @override
  String get navigationNothingHidden => 'Midagi pole peidetud';
  @override
  String get navigationMoveToBar => 'Teisalda ribale';
  @override
  String get navigationMoveUnderMore => 'Teisalda jaotisse „Veel“';
  @override
  String get navigationBarFull => 'Ribale mahub neli kohta: võta enne üks ära';
  @override
  String get navigationLastInBar => 'Üks koht jääb alati ribale';
  @override
  String navigationNotInBar(String place) => '$place ei saa ribal olla';
  @override
  String backToPlace(String place) => 'tagasi: $place';
  @override
  String get morePlaces => 'Kohad';
  @override
  String get moreImportConvert => 'Import ja teisendus';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konflikti';
  @override
  String get navigationAlwaysShown => 'Alati nähtav';
  @override
  String get featuresTitle => 'Funktsioonid';
  @override
  String get featureOffInFeatures => 'Funktsioonides välja lülitatud';
  @override
  String get featureOffInLibrary => 'Selles kogus välja lülitatud';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature on selles kogus välja lülitatud';
  @override
  String get featureNameSearch => 'Otsing';
  @override
  String get featureNameQuickNote => 'Kiirmärge';
  @override
  String get featureNameTemplates => 'Šabloonid';
  @override
  String get featureNameCapture => 'Veebilehtede salvestamine';
  @override
  String get featureNameTodo => 'Ülesanded ja meeldetuletused';
  @override
  String get featureNameJournal => 'Päevik';
  @override
  String get featureNameCalendar => 'Kalender';
  @override
  String get featureNameLists => 'Loendid';
  @override
  String get featureNameShopping => 'Ostunimekirjad';
  @override
  String get featureNameAudio => 'Häälmärkmed';
  @override
  String get featureNameTranscription => 'Transkriptsioon';
  @override
  String get featureNameSlides => 'Esitlused';
  @override
  String get featureNameFlashcards => 'Kaardid ja õppimine';
  @override
  String get featureNameReaders => 'PDF-, EPUB- ja koomiksilugejad';
  @override
  String get featureNameAnnotations => 'Märkused';
  @override
  String get featureNameOcr => 'Tekstituvastus';
  @override
  String get featureNameHome => 'Avaleht';
  @override
  String get featureNameWidgets => 'Avakuva vidinad';
  @override
  String get featuresDescription =>
      'Mida see kogu kasutab. Väljalülitamine ei kustuta sinu failidest '
      'midagi.';
  @override
  String get featuresPresetLabel => 'Eelseadistus';
  @override
  String get featurePresetEverything => 'Kõik';
  @override
  String get featurePresetWriting => 'Kirjutamine';
  @override
  String get featurePresetNotesOnly => 'Ainult märkmed';
  @override
  String get featurePresetTasks => 'Ülesanded ja päevik';
  @override
  String get featurePresetCustom => 'Kohandatud';
  @override
  String get featurePresetEverythingHint => 'kogu rakendus';
  @override
  String get featurePresetWritingHint => 'märkmed, otsing, mallid, lugejad';
  @override
  String get featurePresetNotesOnlyHint => 'märkmed, otsing, lingid';
  @override
  String get featurePresetTasksHint => 'ülesanded, päevik, kalender, Avaleht';
  @override
  String get featuresSectionFinding => 'Otsimine ja kirjutamine';
  @override
  String get featuresSectionPlanning => 'Planeerimine';
  @override
  String get featuresSectionKinds => 'Märkmetüübid';
  @override
  String get featuresSectionReading => 'Lugemine';
  @override
  String get featuresSectionAround => 'Rakenduse ümber';
  @override
  String featureNeeds(String feature) => 'Vajab: $feature';
  @override
  String get featureAboutSearch => 'Leiab sõnu kõigist märkmetest';
  @override
  String get featureAboutQuickNote => 'Üks märge alati käepärast';
  @override
  String get featureAboutTemplates => 'Uued märkmed, mis on kohe eeltäidetud';
  @override
  String get featureAboutCapture =>
      'Salvestab veebilehti ja tsitaate märkmetena';
  @override
  String get featureAboutTodo =>
      'Tegemist vajavad asjad failis todo.txt, koos meeldetuletustega';
  @override
  String get featureAboutJournal => 'Üks märge päevas';
  @override
  String get featureAboutCalendar =>
      'Sündmused failis calendar.txt, koos meeldetuletustega';
  @override
  String get featureAboutLists => 'Märkmed ridadega, mida saab ära märkida';
  @override
  String get featureAboutShopping => 'Mida osta ja kui palju';
  @override
  String get featureAboutAudio => 'Helisalvestised märkme sees';
  @override
  String get featureAboutTranscription => 'Muudab häälsalvestised tekstiks';
  @override
  String get featureAboutSlides => 'Märkmed esitlusena näidatuna';
  @override
  String get featureAboutFlashcards =>
      'Küsimuse ja vastusega kaardid pähe õppimiseks';
  @override
  String get featureAboutKanban =>
      'Kaardid, mis liiguvad töö edenedes veerust veergu';
  @override
  String get featureAboutReaders =>
      'Avab PDF-id, raamatud ja koomiksid Nimanis';
  @override
  String get featureAboutAnnotations =>
      'Esiletõstmised ja kommentaarid loetu kohta';
  @override
  String get featureAboutCatalogs =>
      'Leiab ja laadib alla raamatuid veebikataloogidest';
  @override
  String get featureAboutOcr =>
      'Loeb piltidel ja skannitud lehtedel olevat teksti';
  @override
  String get featureAboutHome => 'Avaleht sinu valitud paanidega';
  @override
  String get featureAboutWidgets =>
      'Sinu ülesanded ja märkmed telefoni avakuval';
  @override
  String get featureOffSearch => 'Väljas: otsinguvaadet ega -käske pole';
  @override
  String get featureOffQuickNote =>
      'Väljas: jagatud tekst läheb hoopis kohta Impordi';
  @override
  String get featureOffTemplates =>
      'Väljas: uued märkmed ja päevikukirjed algavad vaikimisi sisuga';
  @override
  String get featureOffCapture =>
      'Väljas: lehti ei salvestata; lingid jäävad tavalisteks linkideks';
  @override
  String get featureOffTodo =>
      'Väljas: todo.txt jääb tavaliseks failiks; meeldetuletusi pole';
  @override
  String get featureOffJournal =>
      'Väljas: kirjed jäävad tavalisteks märkmeteks';
  @override
  String get featureOffCalendar =>
      'Väljas: calendar.txt jääb tavaliseks failiks; sündmuste meeldetuletusi '
      'pole';
  @override
  String get featureOffKind => 'Väljas: need avanevad tavaliste märkmetena';
  @override
  String get featureOffTranscription =>
      'Väljas: transkribeerimistoimingut pole; helimärkmeid saab endiselt '
      'salvestada ja esitada';
  @override
  String get featureOffReaders => 'Väljas: need avanevad süsteemirakenduses';
  @override
  String get featureOffAnnotations =>
      'Väljas: esiletõstmisi ega märke pole; juba tehtud märkmed jäävad';
  @override
  String get featureOffOcr => 'Väljas: skannimist pole; juba loetud tekst jääb';
  @override
  String get featureOffHome => 'Väljas: Avaleht-vaadet ega paane pole';
  @override
  String get featureOffWidgets =>
      'Väljas: vidinad näitavad, et see on välja lülitatud';
  @override
  String get featuresIntroTitle => 'Vali, mida see kogu kasutab';
  @override
  String get featuresIntroBody =>
      'Niman laseb nüüd valida, mida see kogu kasutab. Kõik on sees; lülita '
      'välja see, mida sa ei vaja. Seda saab hiljem muuta jaotises Seaded → '
      'Funktsioonid.';
  @override
  String get featuresIntroDone => 'Valmis';
  @override
  String get featuresCreatedTitle => 'Milleks see kogu on?';
  @override
  String get featuresCreatedBody =>
      'Vali algus. See seab ainult allolevad lülitid; igaüht neist saad ümber '
      'lülitada, kohe või hiljem jaotises Seaded → Funktsioonid.';
  @override
  String get featuresShowIntroTitle => 'Näita seda tutvustust uuesti';
  @override
  String get featuresShowIntroBody =>
      'Kaart, mis selgitab seda vaadet. See ei muuda ühtegi lülitit.';
  @override
  String get featuresShowIntroAction => 'Näita';
  @override
  String featuresRemindersCancelled(int count) => count == 1
      ? '1 meeldetuletus tühistatud'
      : '$count meeldetuletust tühistatud';
  @override
  String get navigationStart => 'Avaneb vaates';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden on peidetud: rakendus avaneb vaates $start.';

  @override
  String get newSlidesTitle => 'Uus esitlus';

  @override
  String get newSlidesDefault => 'Minu esitlus';

  @override
  String get showSlidesTooltip => 'Näita slaide';

  @override
  String get slidesPresent => 'Esita';

  @override
  String get slidesPresenterView => 'Esitaja vaade';

  @override
  String get slidesMarkdownPreview => 'Markdowni eelvaade';

  @override
  String get slidesExportPdf => 'Ekspordi slaidid PDF-ina';

  @override
  String get slidesSpeakerNotes => 'Esineja märkmed';

  @override
  String get slidesOverview => 'Ülevaade';

  @override
  String get slidesNotes => 'Märkmed';

  @override
  String get slidesExit => 'Välju';

  @override
  String get slidesPrevious => 'Eelmine';

  @override
  String get slidesNext => 'Järgmine';

  @override
  String get slidesNow => 'Praegu';

  @override
  String get slidesElapsed => 'Möödunud';

  @override
  String get slidesSlideOnly => 'Ainult slaid';

  @override
  String get slidesPause => 'Paus';

  @override
  String get slidesRestart => 'Alusta uuesti';

  @override
  String get slidesSwipeToExit => 'Väljumiseks pühi alla';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Vajab avatud esitlust';

  @override
  String get slidesTemplateSecond => 'Teine slaid';

  @override
  String get slidesTemplatePoint => 'Üks punkt';

  @override
  String get slidesTemplateNote => 'mida siin öelda — ainult sina näed seda.';

  @override
  String get tabHome => 'Avaleht';

  @override
  String get homeTileActions => 'Toimingud';

  @override
  String get homeTileJournalToday => 'Tänane päevik';

  @override
  String get homeTileTasksDue => 'Tähtajaga ülesanded';

  @override
  String get homeTileRecent => 'Hiljuti muudetud';
  @override
  String get homeTileContinueReading => 'Jätka lugemist';

  @override
  String get homeTilePinned => 'Kinnitatud';

  @override
  String get homeTileJournalCalendar => 'Päeviku kalender';

  @override
  String get homeTileTopTags => 'Populaarsed sildid';

  @override
  String get homeTileRandomNote => 'Juhuslik märge';

  @override
  String get homeTileSearch => 'Salvestatud otsing';

  @override
  String get homeJournalEmpty => 'Täna pole veel midagi kirjutatud.';

  @override
  String get homeJournalWrite => 'Kirjuta tänane sissekanne';

  @override
  String get homeTasksEmpty => 'Avatud ülesandeid pole.';
  @override
  String get homeTileEventsToday => 'Tänased sündmused';
  @override
  String get homeEventsEmpty => 'Täna sündmusi ei ole';

  @override
  String get homeNotesEmpty => 'Märkmeid veel pole.';
  @override
  String get homeReadingEmpty =>
      'Ühtegi raamatut, koomiksit ega PDF-i pole veel alustatud.';

  @override
  String get homePinnedEmpty => 'Kinnita märge ja see ilmub siia.';

  @override
  String get homeTagsEmpty => 'Silte veel pole.';

  @override
  String get homeSearchEmpty => 'Vasteid pole.';

  @override
  String get homeSearchNoQuery => 'Päringut veel pole.';

  @override
  String get homeRandomAnother => 'Veel üks';

  @override
  String get homeEdit => 'Muuda avalehte';

  @override
  String get homeEditDone => 'Valmis';

  @override
  String get homeReset => 'Lähtesta';

  @override
  String get homeResetTitle => 'Lähtestada avaleht?';

  @override
  String get homeResetBody => 'Kõik paanid lähevad tagasi vaikimisi avalehele.';

  @override
  String get homeUseLibraryTitle => 'Kasutada kogu avalehte?';

  @override
  String get homeUseLibraryBody =>
      'Selle seadme oma avaleht visatakse ära ja siin kuvatakse taas kogu '
      'oma.';

  @override
  String get homeUseLibraryConfirm => 'Viska ära';

  @override
  String get homeAddTiles => 'Lisa paane';

  @override
  String get homeHiddenTiles => 'Peidetud';

  @override
  String get homeTileOnHome => 'Avalehel';

  @override
  String get homeTileHide => 'Peida';

  @override
  String get homeTileShow => 'Näita';

  @override
  String get homeTileMove => 'Liiguta ja muuda suurust';

  @override
  String get homeMoveLeft => 'Liiguta vasakule';

  @override
  String get homeMoveRight => 'Liiguta paremale';

  @override
  String get homeMoveUp => 'Liiguta üles';

  @override
  String get homeMoveDown => 'Liiguta alla';

  @override
  String get homeWider => 'Laiemaks';

  @override
  String get homeNarrower => 'Kitsamaks';

  @override
  String get homeTaller => 'Kõrgemaks';

  @override
  String get homeShorter => 'Madalamaks';

  @override
  String get homeTileSettings => 'Paani seaded';

  @override
  String get homeSearchName => 'Nimi';

  @override
  String get homeSearchQuery => 'Päring';

  @override
  String get homeSearchQueryHint => 'Sõnad või võti = väärtus';

  @override
  String get homeGridHint =>
      'Lohista paani selle liigutamiseks ja selle nurka suuruse muutmiseks.';

  @override
  String get homeColumnHint =>
      'Hoia paani all ja lohista seda liigutamiseks. Suuruse muutmiseks '
      'lohista selle nurka.';

  @override
  String get homeActionAdd => 'Lisa toiming';

  @override
  String get homeActionAsk => 'Küsi';

  @override
  String get homeActionAskHint => 'Küsitakse nupu vajutamisel';

  @override
  String get homeActionCaptureFolder => 'Salvestuste kaust';

  @override
  String get homeActionDefaultFolder => 'Kuhu uued märkmed lähevad';

  @override
  String get homeActionContext => 'Kontekst';

  @override
  String get homeActionEdit => 'Muuda toimingut';

  @override
  String get homeActionFieldAdd => 'Lisa väli';

  @override
  String get homeActionFieldKey => 'Frontmatteri võti';

  @override
  String get homeActionFields => 'Väljad';

  @override
  String get homeActionFixed => 'Fikseeritud';

  @override
  String get homeActionFixedHint => 'Tekst või {{date}}';

  @override
  String get homeActionFolder => 'Kaust';

  @override
  String get homeActionIcon => 'Ikoon';

  @override
  String get homeActionKind => 'Teeb';

  @override
  String get homeActionKindOpenNote => 'Ava märge';

  @override
  String get homeActionLabel => 'Silt';

  @override
  String get homeActionNoNote => 'Märget pole valitud';

  @override
  String get homeActionNote => 'Märge';

  @override
  String get homeActionNoTemplate => 'Puudub: tühi märge';

  @override
  String get homeActionNoteName => 'Nimi';

  @override
  String get homeActionOpenAfter => 'Ava pärast loomist';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Mall';

  @override
  String homeActionMissing(String path) => '$path pole enam kogus';

  @override
  String get flashcardsName => 'Kaardid';
  @override
  String get newFlashcardsTitle => 'Uued kaardid';
  @override
  String get newFlashcardsDefault => 'Minu kaardid';
  @override
  String get showFlashcardsTooltip => 'Näita kaarte';
  @override
  String get flashcardsNoCategory => 'Kategooriata';
  @override
  String flashcardsDueCount(int count) => '$count kordamiseks';
  @override
  String flashcardsNewCount(int count) => '$count uut';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kaart' : '$count kaarti';
  @override
  String flashcardsStudyCount(int count) => 'Õpi $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Õpi 1 kaarti' : 'Õpi $count kaarti';
  @override
  String get flashcardsStudyDeck => 'Õpi seda pakki';
  @override
  String get flashcardsAddCard => 'Lisa kaart';
  @override
  String get flashcardsQuestion => 'Küsimus';
  @override
  String get flashcardsAnswer => 'Vastus';
  @override
  String get flashcardsNextColumn => 'Järgmine';
  @override
  String get flashcardsDue => 'Tähtaeg käes';
  @override
  String get flashcardsNew => 'Uus';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? '1 päeva pärast' : '$count päeva pärast';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? '1 kuu pärast' : '$count kuu pärast';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? '1 aasta pärast' : '$count aasta pärast';
  @override
  String get flashcardsRepeated => 'Korduv';
  @override
  String get flashcardsRepeatedTip =>
      'See küsimus esineb pakis rohkem kui üks kord';
  @override
  String get flashcardsEmpty => 'Kaarte veel pole';
  @override
  String get flashcardsEditCard => 'Muuda kaarti';
  @override
  String get highlightCardsAction => 'Tee kaart';
  @override
  String get highlightCardsCommand =>
      'Tee kaardid selle raamatu esiletõstetutest…';
  @override
  String get highlightCardsTitle => 'Kaardid esiletõstetutest';
  @override
  String get highlightCardsCategory => 'Paki kategooria';
  @override
  String get highlightCardsExisting => 'Olemasolev pakk…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Tehtud kaarte: $made · juba olemas: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'See märge pole kaardipakk';
  @override
  String get highlightCardsNone => 'Pole esiletõstetut, millest kaarte teha';
  @override
  String get flashcardsSuspend => 'Peata kaart';
  @override
  String get flashcardsResume => 'Jätka kaardiga';
  @override
  String get flashcardsBury => 'Lükka homseni edasi';
  @override
  String get flashcardsSuspended => 'Peatatud';
  @override
  String get flashcardsBuried => 'Edasi lükatud';
  @override
  String get flashcardsLeech => 'Raske';
  @override
  String get flashcardsSentence => 'Lause';
  @override
  String get flashcardsEditNote =>
      'Edenemine säilib, kuni küsimus samaks jääb. Niman kirjutab selle '
      'kaardi märkuses ümber.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 tabelirida' : '$count tabelirida';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-rida' : '$count ::-rida';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 lünk' : '$count lünka';
  @override
  String get flashcardsEditMarkdown => 'Muuda Markdownina';
  @override
  String get flashcardsColumnsTitle => 'Küsimuse ja vastuse veerud';
  @override
  String get flashcardsQuestionColumn => 'Küsimuse veerg';
  @override
  String get flashcardsAnswerColumn => 'Vastuse veerg';
  @override
  String get flashcardsColumnsNone =>
      'Üheski selle märkuse tabelis pole üle kahe veeru.';
  @override
  String get flashcardsResetAction => 'Lähtesta selle paki kordamine';
  @override
  String get flashcardsResetTitle => 'Kas lähtestada kordamine?';
  @override
  String get flashcardsResetBody =>
      'Iga paki kaart muutub uuesti uueks. Märkust ei muudeta.';
  @override
  String get flashcardsResetConfirm => 'Lähtesta';
  @override
  String get commandNeedFlashcardNote => 'Vajab avatud kaartide märkust';

  @override
  String get flashcardsCardsLabel => 'Kaardid';
  @override
  String get flashcardsShowAnswer => 'Näita vastust';
  @override
  String get flashcardsGradeAgain => 'Uuesti';
  @override
  String get flashcardsGradeHard => 'Raske';
  @override
  String get flashcardsGradeGood => 'Hea';
  @override
  String get flashcardsGradeEasy => 'Lihtne';
  @override
  String get flashcardsToday => 'täna';
  @override
  String get flashcardsTomorrow => 'homme';
  @override
  String flashcardsReviewTitle(String deck) => 'Õppimine · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Uuesti: $count';
  @override
  String get flashcardsDoneToday => 'Tänaseks valmis';
  @override
  String flashcardsReviewedCount(int count) => 'Korratud: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Järgmised: $when';
  @override
  String get flashcardsNothingScheduled => 'Ühtegi kaarti pole ajastatud';
  @override
  String get flashcardsNextDeck => 'Järgmine pakk';
  @override
  String get flashcardsBackToDeck => 'Tagasi pakki';
  @override
  String get flashcardsEndReview => 'Lõpeta kordamine';
  @override
  String get tabStudy => 'Õppimine';
  @override
  String get studyEmpty => 'Pakke veel pole';
  @override
  String get studyEmptyHint =>
      'Märge, millel on type: flashcard, on kaardipakk.';
  @override
  String get studyStatsTitle => 'Statistika';
  @override
  String get studyStatsForecast => 'Kordamisele järgmise 14 päeva jooksul';
  @override
  String get studyStatsReviewed =>
      'Kaardid, mida viimati kordati viimase 14 päeva jooksul';
  @override
  String studyStatsRetention(int percent) => 'Meeles: $percent%';
  @override
  String studyStatsStreak(int days) => 'Seeria päevades: $days';
  @override
  String get studyStatsToday => 'Täna';
  @override
  String get statisticsWeek => 'Nädal';
  @override
  String get statisticsMonth => 'Kuu';
  @override
  String get statisticsYear => 'Aasta';
  @override
  String get statisticsTasks => 'Tehtud ülesanded';
  @override
  String get statisticsJournal => 'Päevikupäevad';
  @override
  String get statisticsBooks => 'Läbi loetud raamatud';
  @override
  String get statisticsReading => 'Lugemisaeg';
  @override
  String get statisticsStudy => 'Õppimisaeg';
  @override
  String get statisticsCards => 'Korratud kaardid';
  @override
  String get statisticsWords => 'Kirjutatud sõnad';
  @override
  String get statisticsNotes => 'Loodud märkmed';
  @override
  String statisticsSince(String date) => 'alates $date';
  @override
  String statisticsHours(int hours) => '$hours t';
  @override
  String get statisticsFromFiles =>
      'Ülesanded, päevikupäevad ja läbi loetud raamatud loetakse kokku '
      'sinu failidest, nii kaugele kui need ulatuvad.';
  @override
  String get statisticsFromRecord =>
      'Ülejäänud arvud loetakse alates päevast, mil salvestamine sisse '
      'lülitati.';
  @override
  String get statisticsNothing => 'Sel päeval polnud midagi';
  @override
  String statisticsActiveDays(int days) => 'Aktiivseid päevi: $days';
  @override
  String get statisticsLess => 'Vähem';
  @override
  String get statisticsMore => 'Rohkem';
  @override
  String get statisticsRecorded => 'Mida salvestatakse';
  @override
  String get statisticsAskTitle => 'Kas salvestada sinu tegevus selles kogus?';
  @override
  String get statisticsAskBody =>
      'Niman loendab juba ülesandeid, päevikupäevi ja läbi loetud '
      'raamatuid sinu failidest. Neid saab loendada alles nüüdsest:';
  @override
  String get statisticsReadingHint =>
      'Minutit päevas, raamatutes, PDF-ides ja koomiksites';
  @override
  String get statisticsStudyHint => 'Minutit ja kaarti päevas';
  @override
  String get statisticsWordsHint =>
      'Kirjutatud sõnad ja loodud märkmed päevas, kõigis märkmetes';
  @override
  String get statisticsAskPrivacy =>
      'Alles hoitakse ainult päevased kogusummad, kogu enda kaustas: '
      'ei pealkirju ega teksti. Need sünkroonitakse koos koguga. '
      'Jagatud kogus on need kõigi omad koos, ilma nimedeta.';
  @override
  String get statisticsRecord => 'Salvesta';
  @override
  String get statisticsPrevious => 'Eelmine periood';
  @override
  String get statisticsNext => 'Järgmine periood';
  @override
  String get homeTileActivity => 'Tegevus';
  @override
  String get statisticsThisWeek => 'See nädal';
  @override
  String get studyStatsRecorded => 'Viimase 14 päeva jooksul korratud kaardid';
  @override
  String get statisticsGoals => 'Eesmärgid';
  @override
  String get statisticsGoalsHint =>
      'Näidatakse lehel Statistika ja paanil Tegevus. Teavitusi pole';
  @override
  String get statisticsGoalBooks => 'Raamatuid aastas';
  @override
  String get statisticsGoalMinutes => 'Lugemisminuteid päevas';
  @override
  String statisticsBooksIn(String year) => 'Raamatud aastal $year';
  @override
  String get statisticsReadToday => 'Täna loetud';
  @override
  String statisticsOf(String done, String goal) => '$done / $goal';
  @override
  String get statisticsGoalNeedsReading => 'Vajab lugemisaja salvestamist';
  @override
  String get featureAboutStatistics =>
      'Tehtud ülesanded, päevikupäevad, läbi loetud raamatud ning aeg '
      'ja sõnad, mida lubad loendada';
  @override
  String get featureOffStatistics =>
      'Väljas: lehte pole ja midagi ei salvestata. Salvestatu jääb '
      'alles';
  @override
  String get settingsWordsStatistics =>
      'tegevus, jälgimine, lugemisaeg, sõnad, privaatsus';
  @override
  String get settingsNewCardsPerDay => 'Uusi kaarte päevas';
  @override
  String get settingsNewCardsPerDayHint =>
      'Paki kohta. 0 ei näita uusi kaarte.';
  @override
  String get settingsSuspendLeeches => 'Peata rasked kaardid';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Kaarti, mille oled $lapses korda unustanud, enam ei näidata.';
  @override
  String get settingsStudyStartOver => 'Alusta otsast';
  @override
  String get settingsResetAllReviews => 'Lähtesta kõik kordamised';
  @override
  String get resetAllReviewsTitle => 'Kas lähtestada kõik kordamised?';
  @override
  String get resetAllReviewsBody =>
      'Iga paki iga kaart muutub taas uueks. Ühtegi märget ei muudeta.';
  @override
  String get makeFlashcardsTitle => 'Loo kaardid';
  @override
  String get makeFlashcardsDeck => 'Pakk';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategooriad eraldatud märgiga /. Tühi: Kategooriata.';
  @override
  String get makeFlashcardsWrites => 'Kirjutatakse frontmatterisse';
  @override
  String makeFlashcardsAction(int count) => 'Loo kaarte: $count';
  @override
  String get makeFlashcardsNone =>
      'Selles märkmes pole tabelit, :: rida ega esiletõstu, millest kaarte '
      'teha.';
  @override
  String get commandNeedPlainNote => 'Vajab avatud tüübita märget';
  @override
  String get commandNeedEditorOpen => 'Nõuab redaktoris avatud märget';
  @override
  String get studyNothingToday => 'Täna pole midagi õppida';
  @override
  String get featureNameKanban => 'Kanbani tahvlid';
  @override
  String get newKanbanHere => 'Uus kanbani tahvel siia';
  @override
  String get newKanbanTitle => 'Uus kanbani tahvel';
  @override
  String get newKanbanDefault => 'Minu tahvel';
  @override
  String get featureNameWhiteboards => 'Whiteboardid';
  @override
  String get featureAboutWhiteboards => 'Vaba pind kaartidest ja nooltest';
  @override
  String get featureNameProjects => 'Projektid';
  @override
  String get featureAboutProjects =>
      'Romaanid ja muud tööd oma märkmeliikidega';
  @override
  String get novelType => 'Romaan';
  @override
  String get novelManuscript => 'Käsikiri';
  @override
  String get novelScenes => 'Stseenid';
  @override
  String get novelCharacters => 'Tegelased';
  @override
  String get novelWorld => 'Maailm';
  @override
  String get novelScene => 'Stseen';
  @override
  String get novelCharacter => 'Tegelane';
  @override
  String get novelPlace => 'Koht';
  @override
  String get novelEvent => 'Sündmus';
  @override
  String get newProjectTitle => 'Uus projekt';
  @override
  String get projectMakeFolder => 'Muuda see kaust projektiks';
  @override
  String get projectFolderTaken => 'Siin on juba midagi selle nimega';
  @override
  String get projectTypeEmpty => 'Tühi';
  @override
  String get projectTypeEmptyAbout => 'Üks projektimärge ja ei midagi muud';
  @override
  String get projectTypeNovelAbout =>
      'Stseenid, tegelased, kohad, sündmused ja käsikiri';
  @override
  String get courseType => 'Kursus';
  @override
  String get projectTypeCourseAbout =>
      'Tunnid, ülesanded, teemad ja materjalid';
  @override
  String get researchType => 'Uurimus';
  @override
  String get projectTypeResearchAbout =>
      'Küsimused, allikad, katsed ja mustandid';
  @override
  String get thesisType => 'Lõputöö';
  @override
  String get projectTypeThesisAbout => 'Küsimused, allikad, katsed ja käsikiri';
  @override
  String get softwareType => 'Tarkvara';
  @override
  String get projectTypeSoftwareAbout =>
      'Otsused, versioonid, tööd ja probleemid';
  @override
  String get softwareBody => 'Mida programm teeb, ja kellele.';
  @override
  String get softwareDecision => 'Otsus';
  @override
  String get softwareDecisions => 'Otsused';
  @override
  String get softwareVersions => 'Versioonid';
  @override
  String get softwareWork => 'Töö';
  @override
  String get softwareWorks => 'Tööd';
  @override
  String get softwareProblem => 'Probleem';
  @override
  String get softwareProblems => 'Probleemid';
  @override
  String get softwareTaken => 'Vastu võetud';
  @override
  String get softwareWhy => 'Miks';
  @override
  String get softwareProposed => 'Ettepanek';
  @override
  String get softwareInForce => 'Kehtiv';
  @override
  String get softwareSuperseded => 'Aegunud';
  @override
  String get softwareReplaces => 'Asendab';
  @override
  String get softwareReleaseDay => 'Väljalaskepäev';
  @override
  String get softwarePlanned => 'Kavandatud';
  @override
  String get softwareReleased => 'Välja antud';
  @override
  String get softwareSeverity => 'Raskus';
  @override
  String get softwareSevere => 'Raske';
  @override
  String get softwareMedium => 'Keskmine';
  @override
  String get softwareMinor => 'Kerge';
  @override
  String get softwareOpen => 'Lahtine';
  @override
  String get softwareSolved => 'Lahendatud';
  @override
  String get softwareRejected => 'Kõrvale jäetud valikud';
  @override
  String get softwareNews => 'Uuendused';
  @override
  String get softwareRepeat => 'Kuidas seda korrata';
  @override
  String get softwareCause => 'Põhjus';
  @override
  String get softwareOpenProblems => 'Lahtised probleemid';
  @override
  String get softwareDecided => 'Kehtivad otsused';
  @override
  String get softwareUnexplained => 'Põhjenduseta otsused';
  @override
  String get researchBody => 'Mida tahad teada saada, ja miks.';
  @override
  String get researchQuestions => 'Küsimused';
  @override
  String get researchSource => 'Allikas';
  @override
  String get researchSources => 'Allikad';
  @override
  String get researchExperiment => 'Katse';
  @override
  String get researchExperiments => 'Katsed';
  @override
  String get researchDraft => 'Mustand';
  @override
  String get researchDrafts => 'Mustandid';
  @override
  String get researchOpen => 'Lahtine';
  @override
  String get researchPartly => 'Osaliselt';
  @override
  String get researchSettled => 'Lahendatud';
  @override
  String get researchAnswer => 'Seni leitud vastus';
  @override
  String get researchAgainst => 'Räägib vastu';
  @override
  String get researchToRead => 'Lugeda';
  @override
  String get researchRead => 'Loetud';
  @override
  String get researchStart => 'Algus';
  @override
  String get researchEnd => 'Lõpp';
  @override
  String get researchToPrepare => 'Ette valmistada';
  @override
  String get researchConcluded => 'Lõpetatud';
  @override
  String get researchResult => 'Tulemus';
  @override
  String get researchCited => 'Viidatud allikad';
  @override
  String get researchToWrite => 'Kirjutada';
  @override
  String get researchWriting => 'Kirjutamisel';
  @override
  String get researchRevising => 'Läbivaatamisel';
  @override
  String get researchFinished => 'Valmis';
  @override
  String get researchMethod => 'Meetod';
  @override
  String get researchObservations => 'Vaatlused';
  @override
  String get researchUnderWay => 'Käimasolevad katsed';
  @override
  String get researchOpposing => 'Vasturääkivad allikad';
  @override
  String get researchUnasked => 'Katsed ilma küsimuseta';
  @override
  String get courseBody => 'Millest kursus räägib.';
  @override
  String get courseProgress => 'Edenemine';
  @override
  String get courseNext => 'Järgmised ülesanded';
  @override
  String get courseReview => 'Kordamiseks';
  @override
  String get courseLesson => 'Tund';
  @override
  String get courseLessons => 'Tunnid';
  @override
  String get courseAssignment => 'Ülesanne';
  @override
  String get courseAssignments => 'Ülesanded';
  @override
  String get courseTopic => 'Teema';
  @override
  String get courseTopics => 'Teemad';
  @override
  String get courseMaterial => 'Materjal';
  @override
  String get courseMaterials => 'Materjalid';
  @override
  String get courseDue => 'Tähtaeg';
  @override
  String get courseToAttend => 'Ees ootamas';
  @override
  String get courseAttended => 'Osaletud';
  @override
  String get courseReviewed => 'Korratud';
  @override
  String get courseDoing => 'Pooleli';
  @override
  String get courseHandedIn => 'Esitatud';
  @override
  String get courseGrade => 'Hinne';
  @override
  String get courseUnderstood => 'Arusaadav';
  @override
  String get courseNo => 'Ei';
  @override
  String get coursePartly => 'Osaliselt';
  @override
  String get courseYes => 'Jah';
  @override
  String get courseNeeds => 'Enne vajalik';
  @override
  String get projectTypeOwnAbout => 'Sinu enda mallidest';
  @override
  String get projectWillCreate => 'Luuakse';
  @override
  String projectWordsOf(int words, int goal) => '$words / $goal sõna';
  @override
  String get projectsEmpty => 'Projekte veel pole';
  @override
  String get projectsEmptyHint =>
      'Projekt hoiab ühe töö märkmed koos: romaani koos stseenide, tegelaste '
      'ja kohtadega';
  @override
  String get projectsFolderTitle => 'Projektide kaust';
  @override
  String get projectsFolderSubtitle => 'Uued projektid';
  @override
  String sheetNoTemplate(String kind) => 'Projekti tüübil pole malli: „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Seda liiki märkme välju ei saa mallist lugeda';
  @override
  String get sheetOpenTemplate => 'Ava mall';
  @override
  String get manuscriptColumns => 'Veerud';
  @override
  String get manuscriptList => 'Loend';
  @override
  String get manuscriptOrder => 'Järjesta';
  @override
  String get manuscriptGroup => 'Rühmita';
  @override
  String get manuscriptNoGroup => 'Rühmadeta';
  @override
  String get manuscriptChapter => 'Peatükk';
  @override
  String get manuscriptWords => 'Sõnad';
  @override
  String get manuscriptAddChapter => 'Lisa peatükk';
  @override
  String get manuscriptChapterHint => 'Peatüki pealkiri';
  @override
  String get manuscriptDeleteChapter => 'Kustuta peatükk';
  @override
  String get manuscriptTakeOut => 'Võta raamatust välja';
  @override
  String get manuscriptNotPlaced => 'Paigutamata';
  @override
  String get manuscriptNotPlacedAbout =>
      'Projekti märkmed, mida ükski peatükk ei nimeta';
  @override
  String get showManuscriptTooltip => 'Näita käsikirja';
  @override
  String get whiteboardFromProject => 'Projektist';
  @override
  String get whiteboardOnlyAbsent => 'Ainult see, mida siin pole';
  @override
  String get whiteboardTurnInto => 'Muuda';
  @override
  String get whiteboardPlainNote => 'Tavaline märge';
  @override
  String get whiteboardLayOutScenes => 'Paiguta peatükkide kaupa';
  @override
  String get overviewLast => 'Jätka siit';
  @override
  String get overviewChecks => 'Vaja korrastada';
  @override
  String get overviewCustomise => 'Kohanda';
  @override
  String get overviewAddPanel => 'Lisa paneel';
  @override
  String get overviewFromNotes => 'Projekti märkmetest';
  @override
  String get overviewFromScratch => 'Nullist';
  @override
  String get overviewOwnView => 'Oma vaade';
  @override
  String get overviewOwnText => 'Tekst';
  @override
  String get overviewPresent => 'Juba olemas';
  @override
  String get overviewStandard => 'Tagasi standardse juurde';
  @override
  String get overviewHalf => 'Pool laiust';
  @override
  String get overviewFull => 'Kogu laius';
  @override
  String get viewEdit => 'Muuda vaadet';
  @override
  String get viewInsert => 'Märkmete vaade';
  @override
  String get viewHow => 'Kuidas neid näidata';
  @override
  String get viewParts => 'Valmis osad';
  @override
  String get viewCounts => 'Arvud';
  @override
  String get viewHintTable => 'Rida iga märkme, veerg iga omaduse jaoks';
  @override
  String get viewHintCards =>
      'Kaart iga märkme jaoks, pildiga, kui see on olemas';
  @override
  String get viewHintColumns =>
      'Tahvel: teise veergu tõstetud kaart muudab oma märget';
  @override
  String get viewHintCounts => 'Mitmel märkmel on iga väärtus';
  @override
  String get viewHintProgress => 'Kirjutatud sõnad võrreldes eesmärgiga';
  @override
  String get viewHintProjects => 'Projektid, mis on selle osad';
  @override
  String get viewHintChapters => 'Peatükid koos sõnade arvuga';
  @override
  String get viewHintTimeline =>
      'Mis juhtub, selles järjekorras, kuidas see juhtub';
  @override
  String get viewHintChecks => 'Mis on veel korda seada';
  @override
  String get viewWhich => 'Millised märkmed';
  @override
  String get viewWhichHint =>
      'Üks liik või mitu; ilma valikuta igat liiki märkmed';
  @override
  String get viewAddCondition => 'Lisa tingimus';
  @override
  String get viewIs => 'on';
  @override
  String get viewIsNot => 'ei ole';
  @override
  String get viewHas => 'on olemas';
  @override
  String get viewLacks => 'puudub';
  @override
  String get viewRest => 'Muud otsitavad sõnad';
  @override
  String get viewRestHint =>
      'Nagu otsinguväljal: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Kust otsida';
  @override
  String get viewHere => 'See projekt';
  @override
  String get viewEverywhere => 'Kogu teek';
  @override
  String get viewSees => 'Mida igast märkmest näidata';
  @override
  String get viewSeesHint => 'Selles järjekorras; lohista, et liigutada';
  @override
  String get viewOrder => 'Rühmita ja järjesta';
  @override
  String get viewNoGroup => 'Rühmadeta';
  @override
  String get viewNoSort => 'Nii, nagu otsing need leiab';
  @override
  String get viewMost => 'Kõige rohkem';
  @override
  String get viewGroupHint => 'Üks pealkiri, veerg või arv iga väärtuse jaoks';
  @override
  String get viewShowText => 'Näita teksti märkmes';
  @override
  String get viewFix => 'Paranda redaktoris';
  @override
  String get formatPanelNoView => 'Väljaspool kogu pole märkmeid, mida näidata';
  @override
  String get viewNoProject => 'See märge ei ole üheski projektis.';
  @override
  String get projectTypesTitle => 'Projektitüübid';
  @override
  String get projectTypesAbout =>
      'Juba kirjutatud märkmeid ei kirjutata ümber: siin eemaldatud omadus '
      'jääb neisse alles.';
  @override
  String get projectOverview => 'Ülevaade';
  @override
  String get typeOverviewAbout =>
      'Iga uus seda tüüpi projekt algab nende paneelidega. Olemasolevad '
      'projektid jäävad nii, nagu on.';
  @override
  String get typeOverviewNotesOf => 'Projekti märkmetega';
  @override
  String get kindNewAbout =>
      'Märkme liigil on oma omadused, nagu stseenil on olek. Need lisad '
      'hiljem.';
  @override
  String get kindOne => 'Üks on';
  @override
  String get kindOneHint => 'Nupu nimi, mis selle loob.';
  @override
  String get kindMany => 'Mitu on';
  @override
  String get kindManyHint => 'Nende kausta ja paneeli nimi.';
  @override
  String get kindInOverview => 'Näita neid ülevaates';
  @override
  String get kindInOverviewHint => 'Paneel seda tüüpi uutes projektides.';
  @override
  String get kindInProjects => 'Ka projektides, mis sul juba on';
  @override
  String get kindInProjectsHint => 'Paneel läheb nende ülevaate lõppu.';
  @override
  String get fieldNameHint => 'See, mida loed märkme lehel.';
  @override
  String get fieldTextHint => 'Paar sõna, nagu sa need kirjutad.';
  @override
  String get fieldNumberHint => 'Arv, võrdlemiseks ja järjestamiseks.';
  @override
  String get fieldDateHint => 'Kalendri päev.';
  @override
  String get fieldStoryDateHint => 'Loo päev selle oma kalendris.';
  @override
  String get fieldBooleanHint => 'Jah või ei, märkeruuduga.';
  @override
  String get fieldPictureHint => 'Kogu pilt, mida lehel näidatakse.';
  @override
  String get fieldFileHint => 'Kogu fail, mis avaneb lehelt.';
  @override
  String get fieldChoiceHint =>
      'Oleku, rolli või tähtsuse jaoks: alati samad väärtused, mida loendada '
      'ja veergudesse panna.';
  @override
  String get fieldLinkHint => 'Teine märge, ühe vajutuse kaugusel.';
  @override
  String get fieldLinksHint => 'Mitu märget, igaüks ühe vajutuse kaugusel.';
  @override
  String get fieldChoicesHint =>
      'Veerud ja loendused järgivad seda järjekorda.';
  @override
  String get fieldChoiceAdd => 'Lisa väärtus';
  @override
  String get fieldListHint => 'Pealkirja kõrval, märkmete loendis.';
  @override
  String get fieldTimelineHint => 'Oma päeva kaardil: vajab kuupäeva.';
  @override
  String get fieldWhiteboardHint => 'Pealkirja all, kui märge on tahvlil.';
  @override
  String get fieldSheetHint => 'Märkme lehel on see alati näha.';
  @override
  String get fieldExample => 'Kuidas see märkmes välja näeb';
  @override
  String get fieldWritten => 'Kuidas see on märkmesse kirjutatud';
  @override
  String get typeIntro => 'Mis on projekti tüüp?';
  @override
  String get typeIntroOverview => 'Paneelid, millega uus projekt avaneb.';
  @override
  String get typeIntroKinds => 'Märkmete liigid';
  @override
  String get typeIntroKindsHint =>
      'Stseenid, tegelased, kohad: need, mida vajad.';
  @override
  String get typeIntroFieldsHint =>
      'Mida igaühe kohta kirja paned ja kus see näha on.';
  @override
  String get guideOpen => 'Ava juhend';
  @override
  String get projectKindAdd => 'Lisa märkme liik';
  @override
  String get projectTypeNews => 'Uut rakenduse tüübis';
  @override
  String get projectTypeNewsAbout =>
      'See tüüp on koopia. Märgitu lisatakse sellele ja midagi muud ei muutu.';
  @override
  String get fieldStoryDate => 'loo kuupäev';
  @override
  String get fieldPicture => 'pilt';
  @override
  String get fieldFile => 'fail';
  @override
  String get fileFromDevice => 'Sellest seadmest…';
  @override
  String get fieldChoice => 'valik';
  @override
  String get fieldLink => 'link märkmele';
  @override
  String get fieldLinks => 'lingid märkmetele';
  @override
  String get fieldChoices => 'Väärtused, üks real';
  @override
  String get fieldLinkAny => 'Mis tahes märge';
  @override
  String get fieldShownIn => 'Näidatakse ka';
  @override
  String get fieldRenameNotes => 'Kas nimetada see ümber ka märkmetes?';
  @override
  String get projectPartOf => 'Osa projektist';
  @override
  String get overviewMisplaced => 'Osa iseendast või projektist, mida pole';
  @override
  String get overviewLoose => 'Märkmed väljaspool peatükke';
  @override
  String get overviewAlone => 'Tegelased ilma stseenita';
  @override
  String get manuscriptSceneTitles => 'Märkmete pealkirjad';
  @override
  String get manuscriptGone => 'Märkmed, mida enam pole';
  @override
  String get storyRealCalendar => 'Päris kalender';
  @override
  String get storyNewCalendar => 'Uus kalender';
  @override
  String get storyMainCalendar => 'Põhikalender';
  @override
  String get storyMakeMain => 'Tee põhikalendriks';
  @override
  String get storyOtherCalendar =>
      'Viis kuupäeva lugeda ja kirjutada: märkmed hoiavad põhikalendri '
      'kuupäeva.';
  @override
  String get storyMonths => 'Kuud';
  @override
  String get storyAddMonth => 'Lisa kuu';
  @override
  String get storyMonthBroken => 'Päevade arv puudub';
  @override
  String get storyDays => 'Päevad';
  @override
  String get storyLeapDays => 'Liigpäevad';
  @override
  String get storyLeapEvery => 'Mitme aasta tagant';
  @override
  String get storyWeek => 'Nädalapäevad';
  @override
  String get storyEra => 'Aasta järel';
  @override
  String get storyEraBefore => 'Enne esimest aastat';
  @override
  String get storyFirstDay => 'Selle esimene päev on';
  @override
  String get storySharedDay => 'Anna ühine päev';
  @override
  String get storySameDays => 'Samad päevad mõlemas';
  @override
  String get storyTime => 'Kellaaeg';
  @override
  String get storyOutside => 'Kuupäevad, mida kalendris pole';
  @override
  String get storyDatesMoved => 'Need kuupäevad tähendaksid teist päeva';
  @override
  String get storyDatesLeave => 'Jäta kuupäevad';
  @override
  String get storyDatesMove => 'Nihuta kuupäevad';
  @override
  String get timelineTitle => 'Ajajoon';
  @override
  String get timelineChronology => 'Kronoloogia';
  @override
  String get timelinePlot => 'Süžee';
  @override
  String get timelineCompact => 'Tihe';
  @override
  String get timelineToScale => 'Mõõtkavas';
  @override
  String get timelineOutOfOrder => 'Jutustatud väljaspool järjekorda';
  @override
  String get timelineNoDate => 'Kuupäevata';
  @override
  String get timelineAbout =>
      'Anna märkmele kuupäev ja see on siin, asjade toimumise järjekorras.';
  @override
  String get timelineChanged => 'Tegemata: märge on muutunud. Proovi uuesti.';
  @override
  String get timelineBoth => 'Kronoloogia ja süžee';
  @override
  String get timelinePresent => 'Kohal';
  @override
  String get timelineTwice => 'Kahes stseenis korraga';
  @override
  String get timelineSetTime => 'Määra kellaaeg';
  @override
  String get timelineRows => 'Read…';
  @override
  String get timelineAllRows => 'Kõik';
  @override
  String get novelUntil => 'Kuni';
  @override
  String get novelWhen => 'Millal';
  @override
  String get novelPov => 'Vaatepunkt';
  @override
  String get novelStatus => 'Olek';
  @override
  String get novelPortrait => 'Portree';
  @override
  String get novelRole => 'Roll';
  @override
  String get novelAge => 'Vanus';
  @override
  String get novelBorn => 'Sünd';
  @override
  String get novelHome => 'Elukoht';
  @override
  String get novelWants => 'Tahab';
  @override
  String get novelFears => 'Kardab';
  @override
  String get novelTies => 'Sidemed';
  @override
  String get novelPicture => 'Pilt';
  @override
  String get novelIdea => 'Idee';
  @override
  String get novelDraft => 'Mustand';
  @override
  String get novelRevision => 'Toimetamine';
  @override
  String get novelDone => 'Valmis';
  @override
  String get novelProtagonist => 'Peategelane';
  @override
  String get novelAlly => 'Liitlane';
  @override
  String get novelAntagonist => 'Vastane';
  @override
  String get novelSpeaks => 'Kõneviis';
  @override
  String get novelChanges => 'Mis muutub';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” vajab enda all seadeid, näiteks label: Nimi';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tundmatu välja liik „$name”; liigid on: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'tundmatu seade „$name”; väljal on: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: vajab loendit, näiteks [a, b]';
  @override
  String get newWhiteboardHere => 'Uus whiteboard siia';
  @override
  String get newWhiteboardTitle => 'Uus whiteboard';
  @override
  String get newWhiteboardDefault => 'Minu whiteboard';
  @override
  String get whiteboardChangedSize => 'Suurus muudetud';
  @override
  String get whiteboardChangedText => 'Tekst muudetud';
  @override
  String get whiteboardChangedColor => 'Värv muudetud';
  @override
  String get whiteboardChangedName => 'Ümber nimetatud';
  @override
  String get whiteboardChangedFile => 'Teine fail';
  @override
  String get whiteboardChangedPart => 'Faili teine osa';
  @override
  String get whiteboardChangedAddress => 'Teine aadress';
  @override
  String get whiteboardChangedBackground => 'Taust muudetud';
  @override
  String get whiteboardChangedKind => 'Teist liiki kaart';
  @override
  String get whiteboardChangedOther => 'Muud andmed muudetud';
  @override
  String get whiteboardChangedLabel => 'Silt muudetud';
  @override
  String get whiteboardChangedCards => 'Teiste kaartide vahel';
  @override
  String get whiteboardChangedEnds => 'Küljed või otsad muudetud';
  @override
  String get whiteboardEmpty => 'See whiteboard on tühi.';
  @override
  String get whiteboardUnreadable => 'Seda whiteboardi ei saanud lugeda.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: üht teksti muudeti kahes kohas. Mõlemad on alles, kõrvuti.';
  @override
  String get whiteboardChangedOnDisk =>
      'Teine programm muutis seda whiteboardi. See versioon on alles ajaloos.';
  @override
  String get whiteboardSaveFailed =>
      'Whiteboardi ei saanud salvestada. Niman proovib uuesti.';
  @override
  String get whiteboardGone =>
      'Seda whiteboardi pole enam kettal. Selle sisu on siin alles.';
  @override
  String get whiteboardSaveAgain => 'Salvesta uuesti';
  @override
  String get whiteboardAddText => 'Lisa tekstikaart';
  @override
  String get whiteboardFit => 'Sobita ekraanile';
  @override
  String get whiteboardCards => 'Kaardid';
  @override
  String get whiteboardArrows => 'Nooled';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kaart on jälle tekst; märge jääb kogusse.';
  @override
  String get whiteboardIdTwice =>
      'Ei muudetud: failis on teisel kaardil või noolel sama id.';
  @override
  String get whiteboardOutsideGroups => 'Väljaspool rühmi';
  @override
  String get whiteboardNoteMissing => 'Märget ei leitud';
  @override
  String get whiteboardLookFor => 'Otsi see üles';
  @override
  String whiteboardInGroup(String group) => 'Rühmas: $group';
  @override
  String whiteboardArrowTo(String names) => 'Nool kaardile: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Nool kaardilt: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Kahesuunaline nool: $names';
  @override
  String whiteboardArrowLine(String names) => 'Joon kaardini: $names';
  @override
  String get whiteboardConnectCard => 'Ühenda teise kaardiga';
  @override
  String get whiteboardMoveToGroup => 'Teisalda teise rühma';
  @override
  String get whiteboardAddToGroup => 'Lisa siia kaart';
  @override
  String get whiteboardAddHere => 'Lisa ekraani keskele';
  @override
  String get whiteboardAddLibraryNote => 'Kogu märge või fail';
  @override
  String get whiteboardAddSystemFile => 'Pilt või fail';
  @override
  String get whiteboardAddFromLibrary => 'Lisa märge või fail';
  @override
  String get whiteboardFindFile => 'Otsi märkmeid ja faile';
  @override
  String get whiteboardAlreadyHere => 'Juba sellel whiteboardil';
  @override
  String get whiteboardEditText => 'Muuda teksti';
  @override
  String get whiteboardFileMissing => 'Faili ei leitud';
  @override
  String get whiteboardKindText => 'Tekst';
  @override
  String get whiteboardKindNote => 'Märge';
  @override
  String get whiteboardKindPicture => 'Pilt';
  @override
  String get whiteboardKindBook => 'Raamat';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Koomiks';
  @override
  String get whiteboardKindAudio => 'Heli';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Whiteboard';
  @override
  String get whiteboardKindFile => 'Fail';
  @override
  String get whiteboardKindPage => 'Veebileht';
  @override
  String get whiteboardKindGroup => 'Rühm';
  @override
  String get whiteboardKindOther => 'Kaart';
  @override
  String get whiteboardEmptyText => 'Tühi tekst';
  @override
  String get whiteboardUnnamedGroup => 'Nimeta rühm';
  @override
  String get whiteboardOpenAddressTitle => 'Kas avada teise rakendusega?';
  @override
  String get whiteboardOpenAddressBody =>
      'See aadress ei ole veebileht. Selle avab teine rakendus:';
  @override
  String get whiteboardConnectPrompt => 'Puuduta kaarti, milleni see viib';
  @override
  String get whiteboardAddCard => 'Lisa';
  @override
  String get whiteboardGroupName => 'Rühma nimi';
  @override
  String get whiteboardArrowLabel => 'Noole silt';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Nool: „$from“ → „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Nooleots alguses';
  @override
  String get whiteboardArrowHeadEnd => 'Nooleots lõpus';
  @override
  String get whiteboardConnect => 'Ühenda';
  @override
  String whiteboardConnectFrom(String name) => 'Kaardilt: „$name“';
  @override
  String get whiteboardBringToFront => 'Too ette';
  @override
  String get whiteboardSendToBack => 'Vii taha';
  @override
  String get whiteboardTurnIntoNote => 'Muuda märkmeks';
  @override
  String get whiteboardCopyCards => 'Kopeeri kaardid';
  @override
  String get whiteboardPaste => 'Kleebi';
  @override
  String get whiteboardColorCyan => 'Tsüaan';
  @override
  String get whiteboardChooseText => 'Vali tekst';
  @override
  String whiteboardTextsTwice(int count) =>
      'Kahel kujul alles jäetud tekstid: $count';
  @override
  String whiteboardChosen(int count) => 'Valitud: $count';
  @override
  String get whiteboardFirstText => 'Esimene tekst';
  @override
  String get whiteboardSecondText => 'Teine tekst';
  @override
  String get whiteboardMergedAlready => 'Juba ühendatud';
  @override
  String get whiteboardFromElsewhere => 'Mujalt';
  @override
  String get whiteboardExportPdf => 'Ekspordi PDF-ina';
  @override
  String get whiteboardZoomTo100 => 'Suum 100%';
  @override
  String get whiteboardNameNewNote => 'Märkme nimi';
  @override
  String get whiteboardWebAddress => 'Lehe aadress';
  @override
  String get whiteboardSelectionLabel => 'Mis on valitud';
  @override
  String get kanbanColumnTodo => 'Tegemata';
  @override
  String get kanbanColumnDoing => 'Tegemisel';
  @override
  String get kanbanColumnDone => 'Tehtud';
  @override
  String get showKanbanTooltip => 'Näita tahvlit';
  @override
  String get kanbanAddCard => 'Lisa kaart';
  @override
  String get kanbanAddColumn => 'Lisa veerg';
  @override
  String get kanbanCardHint => 'Kaardi pealkiri';
  @override
  String get kanbanColumnHint => 'Veeru nimi';
  @override
  String get kanbanCardActions => 'Kaardi toimingud';
  @override
  String get kanbanColumnActions => 'Veeru toimingud';
  @override
  String get kanbanDeleteColumn => 'Kustuta veerg';
  @override
  String get kanbanMoveLeft => 'Liiguta vasakule';
  @override
  String get kanbanMoveRight => 'Liiguta paremale';
  @override
  String get kanbanMoveUp => 'Liiguta üles';
  @override
  String get kanbanMoveDown => 'Liiguta alla';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kaart $position/$total, veerg $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Liigutatud veergu $column, koht $position/$total';
  @override
  String get kanbanMoveTo => 'Liiguta veergu…';
  @override
  String get kanbanLongPressHint => 'Kaardi liigutamiseks vajuta seda pikalt';
  @override
  String get kanbanEmptyColumn => 'Selles veerus pole kaarte';
  @override
  String get kanbanEditCard => 'Muuda kaarti';
  @override
  String get kanbanSetLimit => 'Määra kaartide piir…';
  @override
  String get kanbanClearLimit => 'Eemalda piir';
  @override
  String get kanbanLimitHint => 'Kaartide arvu ülempiir veerus';
  @override
  String get kanbanCollapseColumn => 'Ahenda veerg';
  @override
  String get kanbanExpandColumn => 'Laienda veerg';
  @override
  String get kanbanUnsorted => 'Veeruta';
  @override
  String get kanbanQueryNoColumns =>
      'Lisa frontmatterisse loend columns:, et määrata tahvli veerud.';
  @override
  String kanbanQueryEmpty(String tag) => 'Ühelgi märkmel pole veel silti #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Ava $path';
  @override
  String get tasksForNoteTitle => 'Selle märke ülesanded';
  @override
  String get tasksForNoteEmpty => 'Ükski ülesanne ei viita sellele märkele';
  @override
  String get tasksForNoteNew => 'Uus ülesanne';
  @override
  String get tasksForNoteNewHere => 'Uus ülesanne sellele märkele';
  @override
  String get moveToTasks => 'Teisalda ülesannetesse';
  @override
  String get moveToTasksConfirm => 'Teisalda';
  @override
  String get movedToTasksOne => 'Teisaldatud ülesannetesse';
  @override
  String movedToTasks(int n) => 'Teisaldatud ülesannetesse: $n';
  @override
  String get moveToTasksHasSubItems =>
      'Sisaldab alamüksusi — teisalda need esmalt';
  @override
  String get moveToTasksNeedsItem => 'Pane kursor märkeruuduga real';
  @override
  String get moveToTasksSubtitle =>
      'Muudab märkeruuduga read ülesanneteks ja eemaldab need märkmest';
  @override
  String get todoBlockTitle => 'Ülesanded';
  @override
  String get todoBlockLinkedHere => 'siia lingitud';
  @override
  String todoBlockLinkedTo(String note) => 'lingitud märkmega $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontekst $name';
  @override
  String todoBlockTag(String name) => 'silt $name';
  @override
  String viewNot(String what) => 'mitte $what';
  @override
  String viewWith(String what) => 'väljaga „$what“';
  @override
  String viewWithout(String what) => 'väljata „$what“';
  @override
  String get todoBlockDueOverdue => 'tähtaja ületanud';
  @override
  String get todoBlockDueToday => 'tähtaeg täna';
  @override
  String todoBlockDueWithin(int days) => 'tähtaeg $days päeva jooksul';
  @override
  String todoBlockDueOn(String date) => 'tähtaeg $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'tähtaeg $from kuni $to';
  @override
  String todoBlockPriority(String range) => 'prioriteet $range';
  @override
  String get todoBlockDoneOnly => 'tehtud';
  @override
  String get todoBlockOpenAndDone => 'avatud ja tehtud';
  @override
  String get todoBlockSortPriority => 'prioriteedi järgi';
  @override
  String get todoBlockSortFile => 'faili järjekorras';
  @override
  String todoBlockUnknownKey(String key) => 'Tundmatu võti $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Tundmatu võti $key — kas mõtlesite $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Väärtust “$value” ei saa võtmele $key lugeda. Oodatud: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key vajab väärtust';
  @override
  String get todoBlockNoColon => 'Oodatud “võti: väärtus”';
  @override
  String todoBlockRepeatedKey(String key) => '$key on antud kaks korda';
  @override
  String todoBlockLine(int n) => 'Ploki rida $n';
  @override
  String todoBlockNoNote(String name) => 'Ükski märge ei vasta nimele $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Mitu märget vastab nimele $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'iga päev' : 'iga $n. päev';
  @override
  String recurWeeks(int n) => n == 1 ? 'iga nädal' : 'iga $n. nädal';
  @override
  String recurMonths(int n) => n == 1 ? 'iga kuu' : 'iga $n. kuu';
  @override
  String recurYears(int n) => n == 1 ? 'iga aasta' : 'iga $n. aasta';
  @override
  String recurBusinessDays(int n) => n == 1 ? 'iga tööpäev' : 'iga $n. tööpäev';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'viimane'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, tähtajast';
  @override
  String get todoRepeat => 'Kordus';
  @override
  String get todoRepeatNever => 'Mitte kunagi';
  @override
  String get todoRepeatCustom => 'Kohandatud…';
  @override
  String get recurEvery => 'Iga';
  @override
  String get recurUnitDays => 'Päevad';
  @override
  String get recurUnitWeeks => 'Nädalad';
  @override
  String get recurUnitMonths => 'Kuud';
  @override
  String get recurUnitYears => 'Aastad';
  @override
  String get recurFromDueDate => 'Tähtajast';
  @override
  String get recurFromCompletion => 'Lõpetamisest';

  @override
  String get settingsSectionDictionaries => 'Sõnastikud';

  @override
  String get dictionariesIntro =>
      'Tähendusi otsitakse sellesse seadmesse salvestatud sõnastikest, igale '
      'keelele üks. Otsing ei lähe kunagi võrku.';

  @override
  String get dictionariesInstalled => 'Paigaldatud';

  @override
  String get dictionariesDownload => 'Laadi sõnastik alla';

  @override
  String get dictionariesSearchHint => 'Otsi keelt';

  @override
  String get dictionariesNoneInstalled =>
      'Ühtegi sõnastikku pole veel paigaldatud.';

  @override
  String get dictionariesUnavailable => 'Allalaaditavaid sõnastikke pole veel.';

  @override
  String get dictionariesNoMatch => 'Ükski keel ei vasta otsingule.';

  @override
  String get dictionariesAllInstalled =>
      'Kõik saadaolevad sõnastikud on paigaldatud.';

  @override
  String dictionaryDefinitions(String language) => 'Definitsioonid: $language';

  @override
  String dictionaryServes(String languages) => 'Keelele: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Kas kustutada sõnastik $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'See vabastab $size. Saad selle uuesti alla laadida.';

  @override
  String get dictionaryUnpacking => 'Lahtipakkimine…';

  @override
  String dictionaryIndexing(int percent) => 'Indeksi loomine… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Ei saa kasutada: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Sõnastikku $language ei õnnestunud kustutada: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDF-i keel';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF ei ütle, mis keeles see on, seega kasutatakse kogu esimest '
      'õigekirjakeelt, kuni muudad seda tähenduste paneelil. Valik jäetakse '
      'selle faili jaoks meelde.';

  @override
  String get dictionaryNotice =>
      'Sõnastikud on rakenduse andmekaustas, mitte kogus: need ei '
      'sünkroonita ja need ei ole märkmed. Sõnastiku indeks ehitatakse ise '
      'uuesti üles, kui see kustutatakse.';

  @override
  String get dictionaryLicense =>
      'Tekstid Wiktionaryst, CC BY-SA 4.0 ja GFDL, välja võetud '
      'wiktextractiga.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Indeksi loomine ebaõnnestus: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Otsi sõnastikust';

  @override
  String get lookUpSelectWord => 'Vali sõna, mida sõnastikust otsida';

  @override
  String get lookUpCopy => 'Kopeeri definitsioon';

  @override
  String get lookUpAnnotate => 'Lisa märkus definitsiooniga';

  @override
  String get lookUpLanguageTitle => 'Otsingu keel';

  @override
  String get lookUpBack => 'Tagasi eelmise otsingu juurde';

  @override
  String lookUpFromForm(String form) => 'Vormist „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Vormist „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => 'Sõna „$lemma“ vorm: $tags';

  @override
  String lookUpFormOfPlain(String lemma) => 'Sõna „$lemma“ vorm';

  @override
  String get lookUpForms => 'Vormid';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Kirjutatakse ka „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Definitsioon inglise keeles';

  @override
  String get lookUpDidYouMean => 'Kas mõtlesid';

  @override
  String get lookUpNearby => 'Lähedased märksõnad';

  @override
  String lookUpNoDefinition(String language) =>
      '$language · definitsioon puudub';

  @override
  String lookUpNotFound(String language) =>
      '$language sõnastikus pole selle kohta kirjet ega vormi, millest seda '
      'tuletada.';

  @override
  String lookUpNoPack(String language) =>
      'Selles seadmes pole $language sõnastikku.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Laadi alla: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'või muuda keelt';

  @override
  String lookUpNoPackOffered(String language) =>
      '$language sõnastikku ei ole veel allalaadimiseks saadaval.';

  @override
  String lookUpUnavailable(String language) =>
      '$language sõnastikku ei saa kasutada.';

  @override
  String get lookUpOpenSettings => 'Ava sõnastikud seadetes';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'nimisõna',
    'name': 'pärisnimi',
    'verb': 'tegusõna',
    'adj': 'omadussõna',
    'adv': 'määrsõna',
    'pron': 'asesõna',
    'det': 'determinant',
    'prep': 'eessõna',
    'postp': 'tagasõna',
    'conj': 'sidesõna',
    'intj': 'hüüdsõna',
    'num': 'arvsõna',
    'article': 'artikkel',
    'particle': 'partikkel',
    'prefix': 'eesliide',
    'suffix': 'järelliide',
    'phrase': 'fraas',
    'proverb': 'vanasõna',
    'abbrev': 'lühend',
    'contraction': 'kokkutõmme',
    'masculine': 'meessugu',
    'feminine': 'naissugu',
    'neuter': 'kesksugu',
    'common': 'ühine sugu',
    'singular': 'ainsus',
    'plural': 'mitmus',
    'dual': 'kahendarv',
    'first-person': '1. isik',
    'second-person': '2. isik',
    'third-person': '3. isik',
    'present': 'olevik',
    'past': 'minevik',
    'future': 'tulevik',
    'imperfect': 'imperfekt',
    'preterite': 'preteeritum',
    'participle': 'kesksõna',
    'infinitive': 'infinitiiv',
    'gerund': 'gerundium',
    'indicative': 'kindel kõneviis',
    'subjunctive': 'konjunktiiv',
    'conditional': 'tingiv kõneviis',
    'imperative': 'käskiv kõneviis',
    'comparative': 'keskvõrre',
    'superlative': 'ülivõrre',
    'diminutive': 'deminutiiv',
    'nominative': 'nimetav',
    'accusative': 'akusatiiv',
    'genitive': 'omastav',
    'dative': 'datiiv',
    'definite': 'määratud',
    'indefinite': 'määramata',
    'active': 'aktiiv',
    'passive': 'passiiv',
    'alternative': 'alternatiivvorm',
  };

  @override
  String get shortcutReaderSection => 'Raamatute ja PDF-ide lugemine';

  @override
  String get diagramBuilderTitleFlowchart => 'Uus vooskeem';
  @override
  String get diagramBuilderTitleSequence => 'Uus jadadiagramm';
  @override
  String get diagramBuilderTitlePie => 'Uus sektordiagramm';
  @override
  String get diagramBuilderTitleMindMap => 'Uus mõttekaart';
  @override
  String get diagramBuilderEditTitleMindMap => 'Muuda mõttekaarti';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mõttekaart. Teemasid: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Lisa teema selle alla';
  @override
  String get diagramBuilderAddTopicBeside => 'Lisa teema selle kõrvale';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Kas kustutada see teema?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Samuti kustuvad teemad selle all: $count.';
  @override
  String get diagramBuilderShapePlain => 'Ilma piirjooneta';
  @override
  String get diagramBuilderShapeCloud => 'Pilv';
  @override
  String get diagramBuilderShapeBang => 'Plahvatus';
  @override
  String get diagramBuilderTitleGantt => 'Uus Gantti diagramm';
  @override
  String get diagramBuilderEditTitleGantt => 'Muuda Gantti diagrammi';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantti diagramm. Ülesandeid: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Diagrammi nägemiseks lisa ülesanne.';
  @override
  String get diagramBuilderAddTask => 'Ülesanne';
  @override
  String get diagramBuilderAddTaskAfter => 'Lisa ülesanne pärast seda';
  @override
  String get diagramBuilderTaskStarts => 'Algab';
  @override
  String get diagramBuilderTaskEnds => 'Lõpeb';
  @override
  String get diagramBuilderTaskPrevious => 'Kui eelmine lõpeb';
  @override
  String get diagramBuilderTaskOnDate => 'Kuupäeval';
  @override
  String diagramBuilderTaskUntil(String name) => 'Kuni algab: $name';
  @override
  String get diagramBuilderTaskLasts => 'Kestab';
  @override
  String get diagramBuilderTaskHours => 'Tunnid';
  @override
  String get diagramBuilderTaskMinutes => 'Minutid';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Kirjuta see kujul $format';
  @override
  String get diagramBuilderTaskProgress => 'Edenemine';
  @override
  String get diagramBuilderTaskPlanned => 'Kavandatud';
  @override
  String get diagramBuilderTaskActive => 'Pooleli';
  @override
  String get diagramBuilderTaskDone => 'Tehtud';
  @override
  String get diagramBuilderTaskCritical => 'Kriitiline';
  @override
  String get diagramBuilderTaskMilestone => 'Verstapost';
  @override
  String get diagramBuilderDaysOff => 'Vabad päevad';
  @override
  String get diagramBuilderDayOff => 'Kuupäev';
  @override
  String get diagramBuilderAxisFormat => 'Kuupäevad teljel';
  @override
  String get diagramBuilderTitleTimeline => 'Uus ajajoon';
  @override
  String get diagramBuilderEditTitleTimeline => 'Muuda ajajoont';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Ajajoon. Perioode: $periods. Sündmusi: $events.';
  @override
  String get diagramBuilderEmptyTimeline => 'Ajajoone nägemiseks lisa periood.';
  @override
  String get diagramBuilderAddPeriod => 'Periood';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Kas kustutada see periood?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Samuti kustuvad selle sündmused: $count.';
  @override
  String get diagramBuilderTitleState => 'Uus olekudiagramm';
  @override
  String get diagramBuilderEditTitleState => 'Muuda olekudiagrammi';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Olekudiagramm. Olekuid: $states. Nooli: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Diagrammi nägemiseks lisa olek.';
  @override
  String diagramBuilderStatesTab(int count) => 'Olekud $count';
  @override
  String get diagramBuilderAddState => 'Olek';
  @override
  String get diagramBuilderAddStateAfter => 'Lisa olek pärast seda';
  @override
  String get diagramBuilderAddStateBeside => 'Lisa olek selle kõrvale';
  @override
  String get diagramBuilderShapeStart => 'Algus';
  @override
  String get diagramBuilderShapeEnd => 'Lõpp';
  @override
  String get diagramBuilderShapeFork => 'Hargnemine või ühinemine';
  @override
  String get diagramBuilderNoStates => 'Olekuid pole veel. Lisa üks allpool.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Nooli pole veel. Ühenda kaks olekut noolega.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Kas kustutada see olek?';
  @override
  String diagramBuilderGroupStates(int count) => 'Olekuid selles: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Rühmi pole veel. Rühm on olek, mis sisaldab teisi.';
  @override
  String diagramBuilderNoteOn(String name) => 'Märkus: $name';
  @override
  String get diagramBuilderClose => 'Sulge';
  @override
  String get diagramBuilderInsert => 'Lisa';
  @override
  String get diagramBuilderDiscardTitle => 'Kas loobuda sellest diagrammist?';
  @override
  String get diagramBuilderDiscardBody => 'Siin tehtu pole veel märkes.';
  @override
  String get diagramBuilderDiscard => 'Loobu';
  @override
  String get diagramBuilderKeepEditing => 'Jätka muutmist';
  @override
  String get diagramBuilderPreviewCaption =>
      'Niman joonistas selle nii, nagu see märkes paistab';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-tekst';
  @override
  String get diagramBuilderFit => 'Mahuta vaatesse';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Vooskeem. Sammud: $steps. Nooled: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Jadadiagramm. Osalejad: $participants. Sõnumid ja märkused: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Sektordiagramm. Sektorid: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart => 'Lisa samm, et näha vooskeemi.';
  @override
  String get diagramBuilderEmptySequence => 'Lisa osaleja, et näha diagrammi.';
  @override
  String get diagramBuilderEmptyPie =>
      'Lisa sektor, mille väärtus on üle nulli, et näha diagrammi.';
  @override
  String get diagramBuilderCannotDraw => 'Seda ei saa veel joonistada.';
  @override
  String get diagramBuilderMore => 'Veel toiminguid';
  @override
  String get diagramBuilderDragHandle => 'Lohista järjestamiseks';
  @override
  String get diagramBuilderLabel => 'Silt';
  @override
  String get diagramBuilderText => 'Tekst';
  @override
  String get diagramBuilderFrom => 'Kust';
  @override
  String get diagramBuilderTo => 'Kuhu';
  @override
  String get diagramBuilderTitle => 'Pealkiri';
  @override
  String get diagramBuilderShowValues => 'Näita väärtusi';
  @override
  String get diagramBuilderSlices => 'Sektorid';
  @override
  String diagramBuilderTotal(String total) => 'Kokku $total';
  @override
  String get diagramBuilderAddSlice => 'Sektor';
  @override
  String get diagramBuilderValue => 'Väärtus';
  @override
  String get diagramBuilderValueDown => 'Vähenda väärtust';
  @override
  String get diagramBuilderValueUp => 'Suurenda väärtust';
  @override
  String get diagramBuilderValueInvalid => 'Sisesta number üle nulli';
  @override
  String get diagramBuilderDirection => 'Suund';
  @override
  String get diagramBuilderDirectionDown => 'Alla';
  @override
  String get diagramBuilderDirectionRight => 'Paremale';
  @override
  String get diagramBuilderDirectionUp => 'Üles';
  @override
  String get diagramBuilderDirectionLeft => 'Vasakule';
  @override
  String diagramBuilderStepsTab(int count) => 'Sammud $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Nooled $count';
  @override
  String get diagramBuilderAddStep => 'Samm';
  @override
  String get diagramBuilderAddChoice => 'Valik';
  @override
  String get diagramBuilderAddArrow => 'Nool';
  @override
  String get diagramBuilderShape => 'Kuju';
  @override
  String get diagramBuilderShapeBox => 'Kast';
  @override
  String get diagramBuilderShapeRounded => 'Ümardatud kast';
  @override
  String get diagramBuilderShapePill => 'Kapsel';
  @override
  String get diagramBuilderShapeChoice => 'Valik';
  @override
  String get diagramBuilderShapeCircle => 'Ring';
  @override
  String get diagramBuilderNoSteps => 'Samme pole veel. Lisa allpool üks.';
  @override
  String get diagramBuilderNoArrows =>
      'Nooli pole veel. Ühenda kaks sammu noolega.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Kas kustutada see samm?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Samuti kustuvad nooled, mis selle külge puutuvad: $arrows.';
  @override
  String get diagramBuilderEdit => 'Muuda';
  @override
  String get diagramBuilderNewArrow => 'Uus nool';
  @override
  String get diagramBuilderEditArrow => 'Muuda noolt';
  @override
  String get diagramBuilderSwap => 'Vaheta kust ja kuhu';
  @override
  String get diagramBuilderLine => 'Joon';
  @override
  String get diagramBuilderLineSolid => 'Pidev';
  @override
  String get diagramBuilderLineDotted => 'Punktiir';
  @override
  String get diagramBuilderLineThick => 'Paks';
  @override
  String get diagramBuilderLineHidden => 'Peidetud';
  @override
  String get diagramBuilderEnds => 'Otsad';
  @override
  String get diagramBuilderEndsArrow => 'Nool';
  @override
  String get diagramBuilderEndsBoth => 'Mõlemal pool';
  @override
  String get diagramBuilderEndsNone => 'Puudub';
  @override
  String get diagramBuilderEndsCircle => 'Ring';
  @override
  String get diagramBuilderEndsCross => 'Rist';
  @override
  String get diagramBuilderArrowAdd => 'Lisa nool';
  @override
  String get diagramBuilderArrowSave => 'Salvesta';
  @override
  String get diagramBuilderAddAfter => 'Lisa samm pärast seda';
  @override
  String get diagramBuilderAddBeside => 'Lisa samm selle kõrvale';

  @override
  String get diagramBuilderDrawingTab => 'Joonis';

  @override
  String get diagramBuilderListTab => 'Loend';

  @override
  String get diagramBuilderDragToConnect => 'Ühendamiseks lohista';

  @override
  String get diagramBuilderAddParticipantAfter => 'Lisa osaleja pärast seda';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Topeltring';
  @override
  String get diagramBuilderShapeSubroutine => 'Alamprotsess';
  @override
  String get diagramBuilderShapeDatabase => 'Andmebaas';
  @override
  String get diagramBuilderShapeHexagon => 'Kuusnurk';
  @override
  String get diagramBuilderShapeFlag => 'Lipp';
  @override
  String get diagramBuilderShapeParallelogram => 'Paremale kaldu rööpkülik';
  @override
  String get diagramBuilderShapeParallelogramAlt => 'Vasakule kaldu rööpkülik';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapets';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Tagurpidi trapets';
  @override
  String get diagramBuilderColour => 'Värv';
  @override
  String get diagramBuilderColourNone => 'Puudub';
  @override
  String get diagramBuilderColourGrey => 'Hall';
  @override
  String get diagramBuilderColourRed => 'Punane';
  @override
  String get diagramBuilderColourOrange => 'Oranž';
  @override
  String get diagramBuilderColourYellow => 'Kollane';
  @override
  String get diagramBuilderColourGreen => 'Roheline';
  @override
  String get diagramBuilderColourTeal => 'Sinakasroheline';
  @override
  String get diagramBuilderColourBlue => 'Sinine';
  @override
  String get diagramBuilderColourPurple => 'Lilla';
  @override
  String get diagramBuilderColourOther => 'Muu…';
  @override
  String get diagramBuilderColourCustom => 'Kohandatud';
  @override
  String diagramBuilderColourClass(String name) => 'Klass: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Rühmad $count';
  @override
  String get diagramBuilderGroup => 'Rühm';
  @override
  String get diagramBuilderGroupNone => 'Rühma pole';
  @override
  String get diagramBuilderGroupNew => 'Uus rühm';
  @override
  String diagramBuilderGroupSteps(int count) => 'Samme selles: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Rühmi pole veel. Rühm on pealkirjaga raam mõne sammu ümber.';
  @override
  String get diagramBuilderDirectionAsChart => 'Sama mis diagrammil';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Kas eemaldada see rühm?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Rühma sisu jääb alles. Samuti eemaldatakse nooled, mis rühma külge '
      'puutuvad: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Kas kustutada mõned nooled?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Nool ei saa puudutada tühja rühma ega ühendada rühma sellega, mis on '
      'selle sees. Kustutatavaid nooli: $arrows.';
  @override
  String get diagramBuilderKept => 'Säilitatud kirjutatud kujul';
  @override
  String diagramBuilderKeptAfter(String name) => 'Pärast: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Alguses';
  @override
  String get diagramBuilderBlock => 'Plokk';
  @override
  String get diagramBuilderBlockAlt => 'Alternatiivid';
  @override
  String get diagramBuilderBlockOpt => 'Valikuline';
  @override
  String get diagramBuilderBlockLoop => 'Tsükkel';
  @override
  String get diagramBuilderBlockPar => 'Paralleelselt';
  @override
  String get diagramBuilderBlockCritical => 'Kriitiline';
  @override
  String get diagramBuilderBlockBreak => 'Katkestus';
  @override
  String get diagramBuilderBlockRect => 'Värviline taust';
  @override
  String get diagramBuilderBlockSection => 'Jaotis';
  @override
  String get diagramBuilderBlockAddSection => 'Lisa jaotis';
  @override
  String diagramBuilderBlockEnd(String block) => 'Ploki lõpp: $block';
  @override
  String get diagramBuilderBlockWrap => 'Pane plokki';
  @override
  String get diagramBuilderActivationStart => 'Muutub aktiivseks';
  @override
  String get diagramBuilderActivationEnd => 'Pole enam aktiivne';
  @override
  String get diagramBuilderActivity => 'Aktiivsus';
  @override
  String get diagramBuilderActivityNone => 'Muutuseta';
  @override
  String get diagramBuilderActivityReceiver => 'Saaja muutub aktiivseks';
  @override
  String get diagramBuilderActivitySender => 'Saatja pole enam aktiivne';
  @override
  String get diagramBuilderActivityStray =>
      'Siin polnud ta aktiivne, seega teised Mermaidi rakendused ei võta seda '
      'diagrammi vastu.';
  @override
  String get diagramBuilderNumbering => 'Sõnumite numbrid';
  @override
  String get diagramBuilderNumberingOn => 'Nähtavad siit alates';
  @override
  String get diagramBuilderNumberingOff => 'Peidetud siit alates';
  @override
  String get diagramBuilderNumberingStart => 'Esimene number';
  @override
  String get diagramBuilderNumberingStep => 'Numbrite samm';
  @override
  String get diagramBuilderBox => 'Raam';
  @override
  String get diagramBuilderBoxNone => 'Raami pole';
  @override
  String get diagramBuilderBoxNew => 'Uus raam';
  @override
  String get diagramBuilderParticipants => 'Osalejad';
  @override
  String get diagramBuilderParticipant => 'Osaleja';
  @override
  String get diagramBuilderActor => 'Tegutseja';
  @override
  String get diagramBuilderName => 'Nimi';
  @override
  String get diagramBuilderMoveLeft => 'Liiguta vasakule';
  @override
  String get diagramBuilderMoveRight => 'Liiguta paremale';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Kas eemaldada see osaleja?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Samuti eemaldatakse sõnumid ja märkused, mis teda nimetavad: $count.';
  @override
  String get diagramBuilderRemove => 'Eemalda';
  @override
  String get diagramBuilderMessages => 'Sõnumid järjekorras';
  @override
  String get diagramBuilderNoMessages => 'Sõnumeid pole veel.';
  @override
  String get diagramBuilderAddMessage => 'Sõnum';
  @override
  String get diagramBuilderAddNote => 'Märkus';
  @override
  String get diagramBuilderReply => 'Vastus';
  @override
  String get diagramBuilderMessageKind => 'Noole stiil';
  @override
  String get diagramBuilderMsgRequest => 'Päring';
  @override
  String get diagramBuilderMsgLine => 'Joon';
  @override
  String get diagramBuilderMsgDashedLine => 'Katkendjoon';
  @override
  String get diagramBuilderMsgCross => 'Rist';
  @override
  String get diagramBuilderMsgDashedCross => 'Katkendlik rist';
  @override
  String get diagramBuilderMsgAsync => 'Asünkroonne';
  @override
  String get diagramBuilderMsgDashedAsync => 'Katkendlik asünkroonne';
  @override
  String get diagramBuilderNotePlacement => 'Kus';
  @override
  String get diagramBuilderNoteLeft => 'Vasakul pool';
  @override
  String get diagramBuilderNoteRight => 'Paremal pool';
  @override
  String get diagramBuilderNoteOver => 'Kohal';
  @override
  String get diagramBuilderNoteAcross => 'Kuni';
  @override
  String get diagramBuilderNoteAcrossNone => 'Ainult üks';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Muuda vooskeemi';
  @override
  String get diagramBuilderEditTitleSequence => 'Muuda jadadiagrammi';
  @override
  String get diagramBuilderEditTitlePie => 'Muuda sektordiagrammi';
  @override
  String get diagramBuilderSave => 'Salvesta';
  @override
  String get diagramEdit => 'Muuda diagrammi';
  @override
  String get diagramEditAsText => 'Muuda tekstina';
  @override
  String get diagramSaveImage => 'Salvesta pildina';
  @override
  String get diagramRefusedTitle => 'Seda diagrammi ei saa siin muuta';
  @override
  String diagramRefusedLine(int line, String reason) => 'Rida $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Selles diagrammis on liiga palju ridu, et seda siin mugavalt muuta. '
      'Muuda seda tekstina.';
  @override
  String get diagramRefusedNested =>
      'See diagramm asub tsitaadis või loendis, kuhu redaktor ei ulatu. Muuda '
      'seda tekstina.';
  @override
  String get diagramChangedTitle => 'Diagramm muutus';
  @override
  String get diagramChangedBody =>
      'Märkmes olev diagramm pole see, mille avasid: seda muudeti vahepeal. '
      'Salvestamine kirjutaks selle muudatuse üle.';
  @override
  String get diagramChangedAddBelow => 'Lisa allpool uue diagrammina';
  @override
  String get diagramIssueComment =>
      'Selles on kommentaar (rida, mis algab märkidega %%).';
  @override
  String get diagramIssueDirective => 'Selles on direktiiv %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Selles on päiseplokk (---).';
  @override
  String get diagramIssueStyling =>
      'Selles on stiilirida, mida redaktor ei suuda kujundatavaga seostada '
      '(class või linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Selles on subgraph, mida redaktor ei saa säilitada: juba kasutatud '
      'nimega, tühi, millele osutab nool, või suund väljaspool kõiki '
      'subgraph-plokke.';
  @override
  String get diagramIssueBlock =>
      'Selles on else, and, option või end, mis ei vasta oma plokile.';
  @override
  String get diagramIssueGroup =>
      'Selles on box, mis on tühi või sisaldab muudki kui kõrvuti asuvaid '
      'osalejaid.';
  @override
  String get diagramIssueLifeline =>
      'Osaleja luuakse või hävitatakse diagrammi käigus (create või destroy).';
  @override
  String get diagramIssueMetadata =>
      'Selles on ligipääsetavuse tekst, mida redaktor ei säilita.';
  @override
  String get diagramIssueEdge =>
      'Nool on kirjutatud stiilis, mida redaktor ei paku.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Midagi on defineeritud kaks korda, kahel eri viisil.';
  @override
  String get diagramIssueMessageArrow =>
      'Sõnum kasutab noolt, mida redaktor ei paku.';
  @override
  String get diagramIssueNotePlacement =>
      'Märkus asub osalejate juures viisil, mida redaktor ei paku.';
  @override
  String get diagramIssueIdentifier => 'Tunnust ei saa sellisena säilitada.';
  @override
  String get diagramIssueValue => 'Sektori väärtus pole üle nulli.';
  @override
  String get diagramIssueUnknownStatement => 'Redaktor ei tunne seda lauset.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid ei saa sellest reast aru.';
  @override
  String get diagramIssueWrongKind => 'Selle diagrammiliigi jaoks pole vormi.';
  @override
  String get diagramIssueNotEquivalent =>
      'Redaktor ei suutnud seda diagrammi täpselt sellisena tagasi kirjutada, '
      'nagu see on joonistatud.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Nõuab kursorit sektordiagrammis, vooskeemis või jadadiagrammis';
  @override
  String get commandNeedReadsAloud => 'Vajab seadet, mis oskab ette lugeda';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Leht $page/$pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Lehed $first–$last/$pages · $percent%';
  @override
  String get comicLookTitle => 'Koomiksite välimus';
  @override
  String get comicMoreTooltip => 'Veel selle koomiksi jaoks';
  @override
  String get comicProgressHint => 'Puudutage või lohistage, et minna lehele';
  @override
  String get comicAppliesTo => 'Kehtib';
  @override
  String get comicScopeThis => 'See koomiks';
  @override
  String get comicScopeLibrary => 'Kõik selle kogu koomiksid';
  @override
  String get comicScopeDevice => 'Kõik väljastpoolt avatud koomiksid';
  @override
  String comicScopeThisHint(String name) =>
      '$name: need valikud kehtivad ainult siin.';
  @override
  String get comicScopeLibraryHint => 'Selle kogu iga koomiksi lähtepunkt.';
  @override
  String get comicScopeDeviceHint =>
      'Väljaspool kogu avatud iga koomiksi lähtepunkt sellel seadmel.';
  @override
  String get comicModeTitle => 'Lugemine';
  @override
  String get comicModePages => 'Üks lehekülg korraga';
  @override
  String get comicModeStream => 'Pidev voog';
  @override
  String get comicWidthTitle => 'Lehekülgede laius';
  @override
  String get comicWidthAutomatic => 'Automaatne';
  @override
  String get comicWidthCustom => 'Kohandatud';
  @override
  String get comicWidthWindow => 'Kogu aken';
  @override
  String get comicWidthHint => 'Kitsamal ekraanil täidavad leheküljed selle.';
  @override
  String get comicAxisTitle => 'Lehekülgi pööratakse';
  @override
  String get comicAxisHorizontal => 'Horisontaalselt';
  @override
  String get comicAxisVertical => 'Vertikaalselt';
  @override
  String get comicDirectionTitle => 'Suund';
  @override
  String get comicDirectionLtr => 'Vasakult paremale';
  @override
  String get comicDirectionRtl => 'Paremalt vasakule';
  @override
  String get comicSpreadsTitle => 'Kahe lehekülje vaated';
  @override
  String get comicSpreadsNever => 'Mitte kunagi';
  @override
  String get comicSpreadsWide => 'Laial ekraanil';
  @override
  String get comicSpreadsAlways => 'Alati';
  @override
  String get comicCoverAloneTitle => 'Kaas eraldi';
  @override
  String get comicCoverAloneHint =>
      'Nihutab paare ühe lehekülje võrra, kui topeltlehed ei klapi.';
  @override
  String get comicRecognisedManga => 'Tuvastatud mangana ComicInfo järgi';
  @override
  String get comicRecognisedWebtoon => 'Tuvastatud webtoonina';
  @override
  String get comicRecognisedStrips => 'Selle leheküljed on pikad ribad';
  @override
  String get comicUseLibraryLook => 'Kasuta kogu välimust';
  @override
  String get comicUseDeviceLook =>
      'Kasuta väljastpoolt avatud koomiksite välimust';
  @override
  String get comicLookSubtitle => 'Leheküljed või voog, suund, teema';
  @override
  String comicPageLabel(int page) => 'Lehekülg $page';
  @override
  String get comicCopyAreaLink => 'Kopeeri link sellele alale';
  @override
  String get annotationPictureHint =>
      'Pilt läheb märkmesse, salvestatuna manuste '
      'kausta, koos lingiga siia tagasi.';
  @override
  String get annotationPictureFailed =>
      'Selle märkuse jaoks ei õnnestunud pilti luua.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Kataloogid';
  @override
  String get shelfYourLibrary => 'sinu raamatukogu';
  @override
  String get featureOffCatalogs => 'Väljas: ainult raamatukogu enda raamatud';
  @override
  String get shelfAddCatalog => 'Lisa kataloog';
  @override
  String get shelfNoCatalogs =>
      'Katalooge veel pole. Lisa üks, et selle raamatuid sirvida.';
  @override
  String get catalogEdit => 'Muuda';
  @override
  String get catalogEditTitle => 'Kataloogi muutmine';
  @override
  String get catalogRemove => 'Eemalda';
  @override
  String catalogRemoveTitle(String name) => 'Kas eemaldada „$name“?';
  @override
  String get catalogRemoveBody =>
      'Kataloog eemaldatakse raamatukogust kõigis seadmetes ja selle parool '
      'sellest seadmest. Juba alla laaditud raamatud jäävad alles.';
  @override
  String get catalogAddressLabel => 'Kataloogi aadress';
  @override
  String get catalogName => 'Nimi';
  @override
  String get catalogPasswordNote =>
      'Parool jääb sellesse seadmesse, süsteemi turvalisse hoidlasse. '
      'Kataloogi nimi, aadress ja kasutaja liiguvad raamatukoguga kaasa: '
      'teised seadmed küsivad ainult parooli.';
  @override
  String get catalogTry => 'Proovi';
  @override
  String get catalogAdd => 'Lisa';
  @override
  String get catalogPlainWarning =>
      'Aadress on http://: parool ja raamatud liiguvad krüpteerimata. '
      'Koduvõrgus või VPN-is on see korras.';
  @override
  String catalogFound(String title) => 'OPDS-kataloog „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-kataloog „$title“. See nõuab kasutajat ja parooli.';
  @override
  String get catalogNeedsCredentials => 'Kataloog nõuab kasutajat ja parooli.';
  @override
  String get catalogCredentialsRefused =>
      'Kataloog ei võtnud seda kasutajat ja parooli vastu.';
  @override
  String get catalogNotOpds =>
      'See aadress vastab, kuid mitte OPDS-kataloogiga.';
  @override
  String get catalogNotFound => 'Sellel aadressil pole midagi.';
  @override
  String get catalogUnreachable => 'Kataloogiga ei saadud ühendust.';
  @override
  String get catalogAddressEmpty => 'Sisestage kataloogi aadress.';
  @override
  String get catalogAddressScheme =>
      'Aadress peab algama http:// või https://.';
  @override
  String get catalogAddressCredentials =>
      'Ärge pange kasutajat ja parooli aadressi sisse: neil on oma väljad.';
  @override
  String get catalogAddressInvalid => 'See pole veebiaadress.';
  @override
  String catalogPasswordTitle(String name) => 'Parool: „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Sellel seadmel pole kasutaja $user parooli veel. See jääb siia, '
      'süsteemi turvalisse hoidlasse.';
  @override
  String get catalogEnterPassword => 'Sisesta parool';
  @override
  String get catalogBack => 'Tagasi';
  @override
  String get catalogSearchHint => 'Otsi kataloogist';
  @override
  String get catalogEmpty => 'Siin pole midagi.';
  @override
  String get catalogMoreFailed => 'Järgmist lehte ei saanud laadida.';
  @override
  String get catalogStateDrm => 'DRM-iga kaitstud: Niman ei saa seda avada';
  @override
  String get catalogStateNoFormat => 'Ühtegi vormingut, mida Niman avada saab';
  @override
  String catalogDownloading(String percent) => 'Allalaadimine $percent%';
  @override
  String get catalogDownloadingUnknown => 'Allalaadimine…';
  @override
  String get catalogFormats => 'Vorming';
  @override
  String get catalogFormatNoOpen => 'ei avane Nimanis';
  @override
  String catalogFromCatalog(String name) => 'Kataloogist $name';
  @override
  String get catalogDownloadIntoLibrary => 'Laadi raamatukokku alla';
  @override
  String get tabShelf => 'Raamatud';
  @override
  String get shelfInLibrary => 'Raamatukogus';
  @override
  String shelfFromCatalog(String name) => 'kataloogist $name';
  @override
  String get shelfFromACatalog => 'kataloogist';
  @override
  String get shelfReading => 'Pooleli';
  @override
  String get shelfAll => 'Kõik';
  @override
  String get shelfFound => 'Leitud';
  @override
  String get shelfUnread => 'Lugemata';
  @override
  String get shelfRead => 'Loetud';
  @override
  String get shelfComics => 'Koomiksid';
  @override
  String get shelfKind => 'Vorming';
  @override
  String get shelfState => 'Lugemisolek';
  @override
  String get shelfRating => 'Hinnang';
  @override
  String get shelfRatingAny => 'Mis tahes hinnang';
  @override
  String get shelfRated => 'Hinnatud';
  @override
  String get shelfUnrated => 'Hindamata';
  @override
  String shelfStarsAtLeast(int stars) => '$stars tärni või rohkem';
  @override
  String shelfStars(int stars) => '$stars tärni 5-st';

  @override
  String shelfChapters(int count) => '$count ptk';
  @override
  String get shelfWithReview => 'Arvustusega';
  @override
  String get shelfWithHighlights => 'Esiletõstetega';
  @override
  String get shelfOrigin => 'Päritolu';
  @override
  String get shelfOriginAny => 'Mis tahes päritolu';
  @override
  String get shelfInFolderOnly => 'Ainult kaustas';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Mis tahes autor';
  @override
  String get shelfSeries => 'Sari';
  @override
  String get shelfSeriesAny => 'Mis tahes sari';
  @override
  String get shelfFindName => 'Otsi nime';
  @override
  String get shelfYourRating => 'Sinu hinnang';
  @override
  String get shelfRatingHint =>
      'Hinnangu eemaldamiseks puuduta valitud tärni uuesti';
  @override
  String get shelfReview => 'Arvustus';
  @override
  String get shelfReviewHint => 'Mida sa sellest arvad?';
  @override
  String get shelfReviewWhere => 'Hoitakse raamatu märkuste märkme alguses';
  @override
  String shelfReadOn(String date) => 'Loetud $date';
  @override
  String get shelfMarkRead => 'Märgi loetuks';
  @override
  String get shelfMarkUnread => 'Märgi lugemata';
  @override
  String get shelfReadAgain => 'Loe uuesti algusest';
  @override
  String get shelfBookDetails => 'Raamatu teave';
  @override
  String get shelfVerdictFailed => 'Raamatu märget ei saanud kirjutada';
  @override
  String get shelfSaveCopy => 'Salvesta koopia…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Ebaõnnestus $total raamatust $failed puhul';
  @override
  String get shelfTrashOff =>
      'Prügikast on välja lülitatud: siin kustutatud raamatut ei saaks '
      'taastada';
  @override
  String get shelfOpenPlace => 'Ava koht';
  @override
  String get shelfSearch => 'Otsi raamatutest';
  @override
  String get shelfSearchHint => 'Pealkiri või autor';
  @override
  String get shelfSort => 'Sorteeri järgi';
  @override
  String get shelfSortLastRead => 'Viimati loetud';
  @override
  String get shelfSortUnread => 'Kõigepealt lugemata';
  @override
  String get shelfSortTitle => 'Pealkiri';
  @override
  String get shelfSortAdded => 'Lisamise kuupäev';
  @override
  String get shelfSortChapters => 'Peatükid';
  @override
  String get shelfFilters => 'Filtrid';
  @override
  String get shelfClearFilters => 'Tühista filtrid';
  @override
  String get shelfNoBooks =>
      'Raamatuid veel pole. Siin kuvatakse raamatukogu EPUB-id, PDF-id ja '
      'koomiksid.';
  @override
  String get shelfNoMatch => 'Ükski raamat neile filtritele ei vasta.';
  @override
  String get shelfLoadFailed => 'Raamatuid ei õnnestunud lugeda.';
  @override
  String get catalogStorageFull => 'Seadmes pole enam ruumi.';
  @override
  String get catalogStorageFailed => 'Raamatukogu kausta ei saa kirjutada.';
  @override
  String get catalogDownloadNotBook => 'Kataloog ei saatnud raamatut.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ ei laaditud alla. $reason';
  @override
  String get booksFolderDefault => 'Raamatud';
  @override
  String get unknownAuthorFolder => 'Tundmatu autor';
  @override
  String get catalogDownloadFolderTitle => 'Allalaaditud raamatute kaust';
  @override
  String get catalogDownloadFolderHint =>
      'Raamatud lähevad siia, iga autori jaoks eraldi kaust.';
  @override
  String get catalogReadOnline => 'Loe veebis';
  @override
  String get catalogPageNotPicture => 'Kataloog ei saatnud pilti.';
  @override
  String get catalogPagesNotListed =>
      'Kataloog ei saatnud selle koomiksi lehekülgede loendit.';
  @override
  String get catalogPublicTitle => 'Avalikud kataloogid';
  @override
  String get catalogPublicAdded => 'Lisatud';
  @override
  String get catalogPublicGutenberg =>
      'Tasuta avalikus omandis raamatud paljudes keeltes';
  @override
  String get catalogPublicTextos =>
      'Tasuta kirjanduse klassika hispaania keeles';
  @override
  String get catalogPublicWolneLektury =>
      'Tasuta poola kirjandus ja koolilektüür';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Vorming';
  @override
  String get convertHow => 'Kuidas';
  @override
  String get convertWhere => 'Kuhu';
  @override
  String get convertHowBooks => 'Kuidas, raamatute puhul';
  @override
  String get convertHowFile => 'Üks fail märke kohta';
  @override
  String get convertHowFileDetail => 'Alamkaustad jäävad samaks';
  @override
  String get convertHowBook => 'Üks raamat';
  @override
  String get convertHowBookDetail => 'Iga märge on peatükk';
  @override
  String get convertHowZip => 'Kõik ühes zip-failis';
  @override
  String get convertHowZipDetail => 'Üks fail saatmiseks';
  @override
  String get convertHowOnePdf => 'Üks PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Iga märge uuel lehel, kõigepealt sisukord';
  @override
  String get convertReasonPdfTooLarge =>
      'Märkmed on ühe PDF-i jaoks liiga suured. Tee zip.';
  @override
  String get convertPerChapterBooks => 'Kaust iga raamatu jaoks';
  @override
  String get convertWhereOutsideFiles => 'Uude kausta, sinu valitud kohta';
  @override
  String get convertWhereOutsideMixed =>
      'Ainult märgete failid; raamatud ja veebilehed saavad kogu märgeteks';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Kausta $folder · puuduta muutmiseks';
  @override
  String get convertWhereBeside => 'Originaalide kõrvale';
  @override
  String get convertWhereBesideDetail => 'Iga tulemus oma faili kõrvale';
  @override
  String convertLeftOut(String names) =>
      'Pole midagi teisendada, vahele jäetud: $names';
  @override
  String convertKindNotes(int n) => 'Märkmeid: $n';
  @override
  String convertKindBooks(int n) => 'Raamatuid: $n';
  @override
  String convertKindPages(int n) => 'Veebilehti: $n';
  @override
  String get convertOriginalsStay => 'Originaalid jäävad paigale.';
  @override
  String get convertCounting => 'Märgete lugemine…';
  @override
  String get convertNoNotes => 'Siin pole ühtegi teisendatavat märget.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Faili ei õnnestunud lugeda.';
  @override
  String get convertReasonPrint => 'Lehte ei õnnestunud printida.';
  @override
  String get convertReasonOther => 'Selle failiga läks midagi valesti.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Peata';
  @override
  String get convertStopping => 'Peatamine…';
  @override
  String get convertPaused => 'Peatatud, kuni rakendus on taustal';
  @override
  String get convertPreparing => 'Ettevalmistus…';
  @override
  String get convertBusy => 'Teine teisendamine juba käib.';
  @override
  String get convertReportDone => 'Teisendamine valmis';
  @override
  String get convertReportProblems => 'Mõnda faili ei teisendatud';
  @override
  String get convertReportStopped => 'Teisendamine peatati';
  @override
  String get convertReportNone => 'Midagi ei teisendatud';
  @override
  String convertReportConverted(int n) => 'Teisendatud: $n';
  @override
  String convertReportIn(String place) => 'Asukoht: $place';
  @override
  String convertReportFailed(int n) => 'Teisendamata: $n';
  @override
  String convertReportNotReached(int n) => 'Jõudmata: $n';
  @override
  String get convertReportDiskFull =>
      'Ketas on täis, seega ülejäänut ei teisendatud.';
  @override
  String get convertReportNoEngine =>
      'PDF-printer kadus, seega ülejäänut ei teisendatud.';
  @override
  String get convertClose => 'Sulge';
  @override
  String get convertNeedsLibrary => 'Failide teisendamiseks ava kogu.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Teisendamine ebaõnnestus: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Teisenda…';
  @override
  String get convertLibraryCommand => 'Teisenda teek…';
  @override
  String get convertBookCommand => 'Teisenda raamat…';
  @override
  String get convertPageCommand => 'Teisenda veebileht…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Manused';
  @override
  String get attachmentsManage => 'Halda manuseid';
  @override
  String get attachmentsManageSubtitle =>
      'Kõik kogu failid koos suuruse ja märkmetega, mis neid kasutavad';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count fail, $size' : '$count faili, $size';
  @override
  String get attachmentsNone => 'Manuseid veel pole';
  @override
  String get attachmentsImages => 'Pildid';
  @override
  String get attachmentsAudio => 'Heli';
  @override
  String get attachmentsDocuments => 'Dokumendid';
  @override
  String get attachmentsOther => 'Muud';
  @override
  String get attachmentsUnused => 'Kasutamata';
  @override
  String get attachmentsDuplicates => 'Duplikaadid';
  @override
  String attachmentUsedIn(int notes) => 'Kasutusel $notes märkmes';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes märge' : '$notes märget';
  @override
  String get attachmentNotUsed => 'Pole kasutusel';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count kasutamata fail, $size'
      : '$count kasutamata faili, $size';
  @override
  String get attachmentsUnusedNone => 'Kõik failid on kasutusel';
  @override
  String get attachmentsUnusedWait =>
      'Kogu loetakse veel. Kasutamata failid ilmuvad, kui see on valmis.';
  @override
  String get attachmentsUnusedBooks =>
      'Raamatuid, PDF-e ja koomikseid siin kunagi ei näidata.';
  @override
  String get attachmentNoUse => 'Kasutust ei leitud';
  @override
  String get attachmentsCheckFirst => 'Kontrolli enne';
  @override
  String get attachmentsCheckFirstHint =>
      'Ükski link siia ei vii, kuid nimi on ühe märkme tekstis.';
  @override
  String attachmentNamedIn(String note) => 'Mainitud märkmes $note';
  @override
  String get attachmentNamedInTrash => 'Mainitud prügikastis olevas märkmes';
  @override
  String attachmentsTrashed(int count) => 'Liigutatud prügikasti: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Kas kustutada $count fail jäädavalt ($size)?'
      : 'Kas kustutada $count faili jäädavalt ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Prügikast on selles kogus välja lülitatud, seega neid ei saa '
      'taastada. Märkmete vanemaid versioone ei kontrollita: mõni neist võib '
      'neid veel mainida.';
  @override
  String attachmentsKept(int count) =>
      'Alles jäetud, sest miski kasutab neid: $count';
  @override
  String get attachmentsNotSaved =>
      'Avatud märget ei õnnestunud salvestada, seega midagi ei liigutatud.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups rühm, vabastada saab $size'
      : '$groups rühma, vabastada saab $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Sama suurusega failid loetakse läbi ja võrreldakse.';
  @override
  String get attachmentsDuplicatesFind => 'Otsi duplikaate';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Failide lugemine: $done / $total';
  @override
  String get attachmentsDuplicatesNone => 'Ükski fail ei kordu';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count identset faili, igaüks $size';
  @override
  String get attachmentKeepOne => 'Jäta üks alles';
  @override
  String get attachmentsKeepOneHint =>
      'Märkmed, mis kasutavad teisi koopiaid, suunatakse alles jäetud '
      'koopiale ja ülejäänud lähevad prügikasti.';
  @override
  String get attachmentsStayTitle => 'Mõni koopia jääb alles';
  @override
  String get attachmentUsedElsewhere => 'Kasutusel väljaspool märkmeid';
  @override
  String get attachmentNameUnsure => 'Selle nime ei saa otsida';
  @override
  String get attachmentsUnusedUnread =>
      'Kõiki faile ei õnnestunud lugeda, seega pole teada, millised on '
      'kasutamata. Midagi ei liigutatud.';
  @override
  String attachmentFrees(String size) => 'Vabastab $size';
  @override
  String get attachmentStayLink => 'Linki sellele failile ei õnnestunud muuta';
  @override
  String get attachmentStayNamed => 'Nimi on veel ühes tekstis';
  @override
  String get attachmentStayChanged => 'See pole enam sama fail';
  @override
  String get attachmentStayFile => 'Faili ei õnnestunud liigutada';
  @override
  String attachmentsUndoLeft(int count) => 'Ei õnnestunud taastada: $count';
  @override
  String attachmentsUnread(int count) => 'Ei õnnestunud lugeda: $count';

  @override
  String get renameRulesTitle => 'Nimeta reeglitega ümber';

  @override
  String get renameRulesHint => 'Reegleid rakendatakse ülalt alla.';

  @override
  String get renameRulesRecipe => 'Retsept';

  @override
  String get renameRulesRecipeDateFirst => 'Kuupäev ees';

  @override
  String get renameRulesRecipeNumbered => 'Järjest nummerdatud';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor ees';

  @override
  String get renameRulesRecipeNone => 'Reegleid pole';

  @override
  String get renameRulesRecipeSave => 'Salvesta retseptina';

  @override
  String get renameRulesRecipeDelete => 'Kustuta retsept';

  @override
  String get renameRulesRuleClean => 'Puhasta';

  @override
  String get renameRulesRuleDate => 'Kuupäev';

  @override
  String get renameRulesRuleCase => 'Suurtähed';

  @override
  String get renameRulesRuleNumber => 'Nummerdamine';

  @override
  String get renameRulesCleanUnderscores => 'Allkriipsud tühikuteks';

  @override
  String get renameRulesCleanSpaces => 'Liigsed tühikud';

  @override
  String get renameRulesCleanCopies => 'Koopiate „(1)“';

  @override
  String get renameRulesCleanAccents => 'Rõhumärgid';

  @override
  String get renameRulesDateFormat => 'Kirjuta nii';

  @override
  String get renameRulesDateNone => 'Võta välja';

  @override
  String get renameRulesPlace => 'Kus';

  @override
  String get renameRulesPlaceStart => 'Alguses';

  @override
  String get renameRulesPlaceEnd => 'Lõpus';

  @override
  String get renameRulesPlaceStay => 'Seal, kus on';

  @override
  String get renameRulesCaseSentence => 'Esimene täht suur';

  @override
  String get renameRulesCaseTitle => 'Iga Sõna Suure Tähega';

  @override
  String get renameRulesCaseLower => 'kõik väikeste tähtedega';

  @override
  String get renameRulesCaseUpper => 'KÕIK SUURTE TÄHTEDEGA';

  @override
  String get renameRulesFindBroken => 'Avaldis pole valmis: reegel ootab.';

  @override
  String get renameRulesTooSlow => 'Avaldis võtab liiga kaua aega: muuda seda.';

  @override
  String get renameRulesNumberFrom => 'Alusta arvust';

  @override
  String get renameRulesNumberDigits => 'Numbrikohti';

  @override
  String get renameRulesTwins => 'Kui kahel failil oleks sama nimi';

  @override
  String get renameRulesTwinsNumber => 'Lisa 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Jäta vana nimi';

  @override
  String get renameRulesTwinNumbered => 'Nimi võetud: nummerdatud';

  @override
  String get renameRulesTwinLeft => 'Nimi võetud: jääb samaks';

  @override
  String renameRulesLinksFollow(int count) => 'Kaasa tulevad lingid: $count';

  @override
  String get renameRulesNothing => 'Ükski nimi ei muutu';

  @override
  String renameRulesDone(int count) => 'Ümber nimetatud: $count';

  @override
  String get renameRulesUndoAll => 'Võta kõik tagasi';

  @override
  String get renameRulesUndone => 'Nimed on jälle nagu enne.';

  @override
  String get renameRulesRules => 'Reeglid';

  @override
  String get renameRulesExample => 'Näite järgi';

  @override
  String get renameRulesExampleHint =>
      'Kirjuta üks nimi nii, nagu soovid: Niman leiab reeglid, mis selle '
      'annavad.';

  @override
  String get renameRulesExampleAnother => 'Veel üks näide';

  @override
  String get renameRulesExampleFound => 'Leitud reeglid';

  @override
  String get renameRulesExampleNone =>
      'Ükski reegel ei anna seda nime: see kehtib ainult sellele failile.';

  @override
  String get renameRulesExampleEdit => 'Muuda reegleid';

  @override
  String get renameRulesEmpty => 'Reegleid pole: vali retsept või lisa reegel.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Nimani server';
  @override
  String get srvPreview =>
      'Nimani server on uus: see töötab, kuid on veel katsetamisel. Sinu '
      'failid jäävad nagu alati igasse seadmesse; hoia neist varukoopiat.';
  @override
  String get srvAddress => 'Aadress või link';
  @override
  String get srvAddressAbout =>
      'Sinu enda serveri aadress või sulle antud link: kutse või mõnes teises '
      'sinu seadmes loodud link.';
  @override
  String get srvContinue => 'Jätka';
  @override
  String get srvSetupAbout =>
      'See server on uus. Käivitudes näitas see seadistuskoodi: kes selle '
      'sisestab, saab serveri omanikuks.';
  @override
  String get srvSetupCode => 'Seadistuskood';
  @override
  String get srvYourName => 'Sinu nimi, nagu teised seda näevad';
  @override
  String get srvRecoverAbout =>
      'See server on juba kasutusel. Selle seadmega sisenemiseks loo link '
      'mõnes teises oma seadmes (Sünkroonimine, „Sinu seadmed“, „Lisa seade“) '
      'või sisesta siia oma taastekood.';
  @override
  String srvInvited(String from, String title) =>
      '$from jagab sinuga: „$title“';
  @override
  String get srvJoinMerges =>
      'Selle kogu ja serveri sisu saavad üheks. Midagi ei kustutata: kui fail '
      'erineb, valid sina.';
  @override
  String get srvChooseLibrary => 'Milline kogu';
  @override
  String get srvNewLibrary => 'See kogu, serveris uus';
  @override
  String srvCopiedLibrary(String path) =>
      'Koopia kogust sellisena, nagu see oli: $path';
  @override
  String get srvRecoveryTitle => 'Taastekood';
  @override
  String get srvRecoveryBody =>
      'Sinu märkmed on krüpteeritud ja server ei saa neid avada. Kui kaotad '
      'kõik oma seadmed, on see kood ainus tee tagasi. Kirjuta see paberile; '
      'kellel see on, saab kõike lugeda.';
  @override
  String get srvRecoveryKept => 'Kirjutasin selle üles';
  @override
  String get srvRecoveryAbout =>
      'Ainus tee tagasi, kui kaotad kõik oma seadmed';
  @override
  String get srvRecoveryMissing =>
      'Veel üles kirjutamata: ilma selleta kaotad koos seadmetega ka serveris '
      'oleva';
  @override
  String get srvLinkQr => 'Link QR-koodina';
  @override
  String get srvRoleOwner => 'Omanik';
  @override
  String get srvRoleOwnerAbout => 'Loeb, kirjutab ja otsustab, kes veel osaleb';
  @override
  String get srvRoleEditor => 'Võib kirjutada';
  @override
  String get srvRoleEditorAbout => 'Loeb ja muudab kõike';
  @override
  String get srvRoleReader => 'Võib lugeda';
  @override
  String get srvRoleReaderAbout => 'Loeb ega saa midagi muuta';
  @override
  String get srvPeople => 'Inimesed';
  @override
  String srvYou(String name) => '$name (sina)';
  @override
  String get srvThroughLibrary => 'kogu kaudu';
  @override
  String get srvInvite => 'Kutsu keegi';
  @override
  String get srvInviteAbout => 'Link ühele inimesele, kehtib kolm päeva';
  @override
  String get srvInviteRole => 'Mida ta teha võib?';
  @override
  String srvInviteTitle(String title) => 'Kutse: „$title“';
  @override
  String get srvInviteBody =>
      'Saada see link ühele inimesele: see töötab ühe korra, kolme päeva '
      'jooksul. Ta kleebib selle Nimanisse, Sünkroonimine, Nimani server.';
  @override
  String get srvChangeRole => 'Muuda, mida ta teha võib';
  @override
  String srvRemovePersonTitle(String name) => 'Kas eemaldada $name?';
  @override
  String get srvRemovePersonBody =>
      'Nüüdsest ei saa ta midagi uut. See, mis tal seadmetes juba on, jääb '
      'sinna.';
  @override
  String get srvLeave => 'Lahku sellest kogust';
  @override
  String get srvLeaveAbout =>
      'Seda ei sünkroonita enam selle seadmega. Sinu failid siin jäävad alles.';
  @override
  String get srvDevices => 'Sinu seadmed';
  @override
  String get srvDevicesAbout => 'Lisa uus või eemalda kaotatu';
  @override
  String get srvThisDevice => 'See seade';
  @override
  String get srvUnnamedDevice => 'Nimetu seade';
  @override
  String srvSeen(String when) => 'Viimati siin: $when';
  @override
  String get srvAddDevice => 'Lisa seade';
  @override
  String get srvAddDeviceAbout =>
      'Link teisele sinu seadmele, kehtib pool tundi';
  @override
  String get srvAddDeviceBody =>
      'Ava teises seadmes Niman, Sünkroonimine, Nimani server, ja kleebi see '
      'link või suuna sellele kaamera. See annab ligipääsu kõigele, mis sul '
      'serveris on: ära saada seda kellelegi.';
  @override
  String get srvRemoveDevice => 'Eemalda see seade';
  @override
  String get srvRemoveDeviceBody =>
      'See ei saa enam sünkroonida ja sinu võtmed vahetatakse. Saad uue '
      'taastekoodi: vana lakkab töötamast.';
  @override
  String get srvConnected => 'Ühendatud';
  @override
  String get srvNotConnected => 'Ühendamata';
  @override
  String get srvSharedFolder => 'Jagatud kaust';
  @override
  String get srvSharedNote => 'Jagatud märge';
  @override
  String get srvShareAction => 'Jaga…';
  @override
  String get srvShare => 'Jaga';
  @override
  String srvShareTitle(String name) => 'Kas jagada „$name“?';
  @override
  String get srvShareFolderBody =>
      'See jääb sinu kogus oma kohale koos kõige sisalduvaga. Seejärel kutsud '
      'inimesi, igaühe kas lugema või kirjutama.';
  @override
  String get srvShareNoteBody =>
      'See jääb sinu kogus oma kohale ja selles olevad pildid lähevad kaasa. '
      'Seejärel kutsud inimesi, igaühe kas lugema või kirjutama.';
  @override
  String get srvUnshare => 'Lõpeta jagamine';
  @override
  String get srvUnshareAbout =>
      'Kõik teised kaotavad ligipääsu; see, mis neil seadmetes juba on, jääb '
      'sinna. Sinu kogus ei muutu midagi.';
  @override
  String get srvPage => 'Serveri leht';
  @override
  String get srvPageAbout =>
      'Serveri olek, statistika ja seaded veebilehitsejas';
  @override
  String get srvLiveTitle => 'Kirjutage koos reaalajas';
  @override
  String get srvLiveAbout =>
      'Kui märge on avatud kahes kohas, näeb kumbki teise tähti ja kursorit';
  @override
  String srvLiveWith(String names) => 'Praegu siin: $names';
  @override
  String get srvReadOnly => 'Saad seda märget lugeda, mitte muuta';
  @override
  String get srvPlainTitle => 'Loetav koopia serveris';
  @override
  String get srvPlainAbout =>
      'Server kirjutab failid ka kausta, et neid avada ja varundada. Serveri '
      'haldaja saab neid lugeda.';
  @override
  String get srvPlainOff =>
      'Kaust kustutatakse serverist ja kogu saab uue võtme.';
  @override
  String get srvVersions => 'Serveris';
  @override
  String get srvVersionsAbout => 'Versioonid kõigist seadmetest';
  @override
  String get srvDeleted => 'Serveris kustutatud';
  @override
  String get srvDeletedAbout =>
      'Mis tahes seadmest kustutatud failid, mida saab tagasi võtta';
  @override
  String srvRestored(String path) => 'Taastatud: $path';
  @override
  String get srvEraseBody =>
      'Fail ja kõik selle versioonid kustutatakse serverist ning keegi ei saa '
      'neid tagasi võtta.';
  @override
  String get srvNothing => 'Siin pole midagi';
  @override
  String get srvErrorOffline => 'Server ei vasta.';
  @override
  String get srvErrorNoAccount =>
      'Server ei tunne seda seadet või ei tunne enam.';
  @override
  String get srvErrorLinkGone =>
      'See link on juba kasutatud või liiga vana. Küsi uus.';
  @override
  String get srvErrorWrongCode => 'See kood ei kehti või ei kehti enam.';
  @override
  String get srvErrorWrongRecovery => 'See ei ole selle serveri taastekood.';
  @override
  String get srvErrorAlreadySetUp => 'Sellel serveril on juba omanik.';
  @override
  String get srvErrorAlreadyIn => 'Sa juba osaled.';
  @override
  String get srvErrorLastOwner =>
      'Vähemalt üks omanik peab olema. Tee enne omanikuks keegi teine.';
  @override
  String get srvErrorCreating =>
      'Selles serveris saab kogusid lisada ainult omanik. Küsi kutse.';
  @override
  String get srvErrorFull => 'Kogul pole serveris enam ruumi.';
  @override
  String get srvErrorSharedAlready =>
      'Midagi selles on juba jagatud. Lõpeta enne selle jagamine.';
  @override
  String get srvErrorRights => 'Seda ei tohi sa siin teha.';
  @override
  String get srvErrorVersion =>
      'Rakenduse ja serveri versioonid on liiga erinevad. Uuenda vanemat.';
  @override
  String get srvErrorNotAServer => 'Sellel aadressil pole Nimani serverit.';
  @override
  String srvErrorOther(String why) => 'See ei õnnestunud: $why';
  @override
  String get sealTitle => 'Krüpteerimine selles seadmes';
  @override
  String get sealAbout =>
      'Selle kogu failid on selles seadmes krüpteeritud ja ainult Niman avab '
      'need, parooliga.';
  @override
  String get sealAboutOthers =>
      'Teised programmid ei saa neid siin enam avada, kuid failide ja '
      'kaustade nimed on endiselt loetavad. Sinu teised seadmed ja server ei '
      'muutu.';
  @override
  String get sealAboutForget =>
      'Ilma paroolita ei saa keegi neid faile enam avada. Kirjuta see üles.';
  @override
  String get sealAboutLess =>
      'Vidinad ei näita sellest kogust midagi ja meeldetuletused ei ütle, '
      'mille kohta need on.';
  @override
  String get sealAgain => 'Parool uuesti';
  @override
  String get sealDiffer => 'Paroolid ei ole ühesugused.';
  @override
  String get sealShort => 'Kasuta vähemalt 8 märki.';
  @override
  String get sealWrong => 'See ei ole õige parool.';
  @override
  String get sealKeep => 'Ava selles seadmes küsimata';
  @override
  String get sealKeepAbout =>
      'Võtit hoiab süsteem. Kes saab seda seadet kasutada, saab kogu avada.';
  @override
  String get sealStart => 'Krüpteeri kogu';
  @override
  String get sealWorking => 'Failide krüpteerimine';
  @override
  String get sealOpening => 'Krüpteeringu eemaldamine';
  @override
  String get sealWait =>
      'Jäta Niman avatuks. Katkemisel ei lähe midagi kaotsi: see jätkub, kui '
      'kogu järgmine kord avatakse.';
  @override
  String sealProgress(String done, String all) => '$done/$all faili';
  @override
  String get sealDone => 'Kogu on krüpteeritud.';
  @override
  String get sealUndone => 'Kogu ei ole enam krüpteeritud.';
  @override
  String sealLeft(String files) =>
      'Neid faile ei saanud muuta ja need on nagu enne: $files';
  @override
  String sealAsk(String name) => '„$name“ on krüpteeritud';
  @override
  String get sealOthers => 'Teised kogud';
  @override
  String get sealLock => 'Lukusta kohe';
  @override
  String get sealLockAbout => 'Sulgeb kogu ja küsib järgmine kord parooli';
  @override
  String get sealChange => 'Muuda parooli';
  @override
  String get sealNew => 'Uus parool';
  @override
  String get sealChanged => 'Parool on muudetud.';
  @override
  String get sealStop => 'Eemalda krüpteering';
  @override
  String get sealStopAbout =>
      'Kes saab seda seadet kasutada, saab faile jälle lugeda.';
  @override
  String get sealReminder => 'Meeldetuletus';
  @override
  String get sealReminderAbout => 'Selle lugemiseks ava Niman.';
  @override
  String get sealCopied =>
      'See on loetav koopia: selles tehtud muudatused ei jõua kogusse tagasi.';
  @override
  String srvOutside(String files) =>
      'Selle märkmed näitavad faile, mida selles pole: $files. Need, kellega '
      'seda jagad, neid ei näeks.';
  @override
  String get srvBringIn => 'Teisalda need sinna ja jaga';
  @override
  String get srvShareWithout => 'Jaga ilma nendeta';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ on jagatud: kõik selles olijad näevad, mida sinna teisaldad.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ on jagatud: see, mille sealt välja teisaldad, kaob neil, '
      'kellega seda jagad.';
  // End of the sync server.
}
