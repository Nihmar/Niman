// The Basque strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class BasqueStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'urtarrila',
    'otsaila',
    'martxoa',
    'apirila',
    'maiatza',
    'ekaina',
    'uztaila',
    'abuztua',
    'iraila',
    'urria',
    'azaroa',
    'abendua',
  ];
  @override
  List<String> get monthNamesShort => const [
    'urt',
    'ots',
    'mar',
    'api',
    'mai',
    'eka',
    'uzt',
    'abu',
    'ira',
    'urr',
    'aza',
    'abe',
  ];
  @override
  List<String> get weekdayNames => const [
    'astelehena',
    'asteartea',
    'asteazkena',
    'osteguna',
    'ostirala',
    'larunbata',
    'igandea',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'al',
    'ar',
    'as',
    'og',
    'os',
    'lb',
    'ig',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Zakarrontzia';
  @override
  String get trashOpenTitle => 'Ireki zakarrontzia';
  @override
  String get trashUseTitle => 'Erabili zakarrontzia';
  @override
  String get trashSubtitle => 'Itzalita badago, ezabatzea behin betikoa da';
  @override
  String get trashAutoEmptyTitle => 'Zakarrontzia automatikoki hustu';
  @override
  String get trashAutoEmptySubtitle =>
      'Ezabaketa zaharrenak betiko desagertzen dira biblioteka irekitzean';
  @override
  String trashAutoEmptyValue(int days) => days == 0 ? 'Inoiz ez' : '$days egun';
  @override
  String get debugLogsTitle => 'Arazte-erregistroak';
  @override
  String get debugLogsSubtitle =>
      'Erregistratu aplikazioaren gertaerak memoria-bufreakin';
  @override
  String get lineNumbersTitle => 'Lerro-zenbakiak';
  @override
  String get lineNumbersSubtitle =>
      'Erakutsi lerro-zenbaki zutabea ohar-erreditoran';
  @override
  String get readableLineLengthTitle => 'Lerro-luzera irakurgarria';
  @override
  String get readableLineLengthSubtitle =>
      'Mantendu oharraren testua zutabe zentratu batean, leihoaren zabalera '
      'osoan beharrean';
  @override
  String get noteColumnWidthTitle => 'Zutabearen zabalera';
  @override
  String get noteColumnWidthSubtitle =>
      'Oharraren zutabearen zabalera; 100% lehenetsia da';
  @override
  String get keyboardOnOpenTitle => 'Teklategia irekitzean';
  @override
  String get keyboardOnOpenSubtitle =>
      'Teklatua erakusten du oharra ireki bezain laster. Itzalita badago, '
      'lehen ukituan.';
  @override
  String get editorKindSource => 'Markdown-iturria';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Testua bere ikurrekin, hala nola # eta **';
  @override
  String get editorKindWysiwygSubtitle => 'Formatodun testua, bertan editatua';
  @override
  String get editorKindLastOn =>
      'Gutxienez editore batek piztuta egon behar du';
  @override
  String get settingsFolderToCreate => 'sortzeke';
  @override
  String get settingsFolderOnUse =>
      'Falta den karpeta bat behar den lehen aldian sortzen da.';
  @override
  String get settingsFolderIsFile => 'Bada izen hau duen fitxategi bat';
  @override
  String get settingsFolderUnreadable => 'Ezin da irakurri';
  @override
  String get settingsSearchHint => 'Bilatu ezarpenetan';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 ezarpen aurkituta' : '$count ezarpen aurkituta';
  @override
  String get settingsSearchNothing =>
      'Ez dago izen hori duen ezarpenik. Saiatu hitz laburrago batekin, edo '
      'ireki:';
  @override
  String get settingsSearchFeaturesHint => 'Aktiba dezakezun guztia';
  @override
  String get settingsWordsThemes => 'iluna, argia, gai iluna, gaua, koloreak';
  @override
  String get settingsWordsTextSize =>
      'testu handia, testu txikia, zooma, handitu, letra handiak';
  @override
  String get settingsWordsSpelling =>
      'ortografia, zuzentzailea, akatsak, erroreak, azpimarra gorria';
  @override
  String get settingsWordsSync =>
      'babeskopia, hodeia, pasahitza, kontua, beste gailuak';
  @override
  String get settingsWordsShortcuts => 'teklak, tekla-konbinazioak, teklatua';
  @override
  String get settingsWordsFolders =>
      'bidea, kokapena, non gordetzen diren fitxategiak';
  @override
  String get settingsWordsClock => 'erlojua, ordutegia';
  @override
  String get settingsWordsTray =>
      'ikonotu, txikitu, atzeko planoa, ixteko botoia';
  @override
  String get settingsWordsFeatures =>
      'aurrezarpena, gaitu, desgaitu, ezkutatu, sinplifikatu';
  @override
  String get settingsWordsAbout =>
      'honi buruz, bertsioa, informazioa, laguntza, arazo baten berri eman';
  @override
  String get settingsWordsProperties => 'metadatuak, goiburua, eremuak';
  @override
  String get settingsWordsOcr => 'eskaneatu, argazkia, irudietako testua';
  @override
  String get settingsWordsTranscription =>
      'ahotsa, diktaketa, ahotsa testura, grabazioa';
  @override
  String get settingsWordsTrash =>
      'berreskuratu, leheneratu, ezabatutako oharrak, bertsio zaharrak';
  @override
  String get settingsWordsReminders => 'jakinarazpenak, abisuak, alarma';
  @override
  String get settingsWordsNavigation =>
      'beheko barra, fitxak, menua, hasierako orria';
  @override
  String get settingsWordsStudy =>
      'ikasteko txartelak, errepikapen tartekatua, sortak, errepasoa';
  @override
  String get settingsWordsIndex =>
      'konpondu, falta diren oharrak, bilaketak ez du aurkitzen';
  @override
  String get settingsWordsDictionaries =>
      'esanahia, definizioa, hitza bilatu, hiztegia';
  @override
  String get settingsToggleOn => 'Aktibatuta';
  @override
  String get settingsToggleOff => 'Desaktibatuta';
  @override
  String settingTurnOnFirst(String setting) => 'Lehenik, piztu “$setting”';
  @override
  String get switchToWysiwygTooltip => 'Pasatu WYSIWYG erreditorra';
  @override
  String get switchToSourceTooltip => 'Pasatu Markdown-iturrira';
  @override
  String get switchToSourceLabel => 'Iturria';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Itxura eta irakurketa';
  @override
  String get settingsSectionEditor => 'Erreditorra';
  @override
  String get settingsEditorLook => 'Erreditorraren itxura';
  @override
  String get settingsEditorTidy => 'Markdown txukuntzea';
  @override
  String get settingsSectionReminders => 'Gogorapenak';
  @override
  String get keyboardShortcutsTitle => 'Teklatu-lasterdarrak';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteka $name';
  @override
  String get settingsGroupLibraryHint => 'soilik honi balio du';
  @override
  String get settingsGroupAppHint => 'liburutegi guztietarako balio du';
  @override
  String get settingsAreaGeneral => 'Orokorra';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Hizkuntza, jakinarazpen-eremua, eguneratzeak'
      : 'Hizkuntza, eguneratzeak';
  @override
  String get settingsAreaHelp => 'Laguntza eta informazioa';
  @override
  String get settingsHelpHint =>
      'Komandoak, Markdown gida, aldaketen erregistroa, diagnostikoa';
  @override
  String get settingsAppearanceHint => 'Testua, liburuak, komikiak';
  @override
  String get settingsSectionDiagnostics => 'Diagnostikoa';
  @override
  String get settingsAreaJournal => 'Egunkaria eta egutegia';
  @override
  String get settingsJournalHint => 'Sarrerak, gertaerak, gogorapenak';
  @override
  String get settingsAreaIndex => 'Indizea eta bilaketa';
  @override
  String get settingsIndexHint => 'PDFak eta liburuak, indizea konpontzea';
  @override
  String get settingsSectionSearchMisses =>
      'Bilaketak ohar bat aurkitzen ez badu';
  @override
  String get reindexSubtitle =>
      'Oharrak diskotik berriro irakurtzen ditu. Probatu hau lehenik.';
  @override
  String get rebuildIndexSubtitle =>
      'Hutsetik hasten da. Oharrak ez dira ukitzen.';
  @override
  String get settingsAreaTransfer => 'Inportatu, bihurtu, esportatu';
  @override
  String get settingsSectionImport => 'Inportatu';
  @override
  String get settingsSectionConvert => 'Bihurtu';
  @override
  String get settingsSectionCalendars => 'Egutegiak';
  @override
  String get settingsScopeDevice => 'gailu honetan soilik';
  @override
  String get settingsScopeLibrary => 'biblioteka honetarako, gailu guztietan';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Biltegiak eta bideak';
  @override
  String get settingsAreaTrashHistory => 'Zakarrontzia eta kronologia';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Konektatutako teklatu fisiko bat behar du';
  @override
  String get settingsSectionUpdates => 'Eguneratzeak';
  @override
  String get autoUpdateTitle => 'Eguneratze automatikoak';
  @override
  String get autoUpdateSubtitle =>
      'Egiaztatu GitHub Releases abiaraztean eta 6 orduro';
  @override
  String get checkForUpdatesTitle => 'Bilatu eguneratzeak';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version erabilgarri dago';
  @override
  String get updateUpToDate => 'Niman eguneratuta dago';
  @override
  String get updateNoneFound => 'Oraindik ez da bertsio berririk aurkitu';
  @override
  String get updateCheckFailed => 'Ezin izan dira eguneratzeak egiaztatu';
  @override
  String get updateInstallerStarted => 'Instalatzailea abiarazi da';
  @override
  String updateDownloading(Object percent) => 'Deskargatzen… % $percent';
  @override
  String get updateLater => 'Geroago';
  @override
  String get updateInstallPermissionTitle => 'Baimendu eguneratzea instalatzea';
  @override
  String get updateInstallPermissionBody =>
      'Android-ek behin galdetzen du Niman-ek bere eguneratzeak instalatu '
      'aurretik. Aktibatu «Baimendu iturburu honetatik» Niman-entzat eta '
      'itzuli: instalazioak aurrera jarraitzen du.';
  @override
  String get updateOpenSettings => 'Ireki ezarpenak';
  @override
  String get updateInstallerFailed => 'Instalatzailea ezin izan da ireki';
  @override
  String get updateInstallPermissionMissing =>
      'Eguneratzea ezin da instalatu Nimanek aplikazioak instalatzeko '
      'baimena izan arte. Deskargatutako fitxategia gordeta dago: '
      '«Deskargatu»k berriro deskargatu gabe instalatzen du.';
  @override
  String get updateReleasePage => 'Bertsioaren orria';
  @override
  String get updateTestingBuild =>
      'Proba-bertsioak ez dira berez eguneratzen: instalatu hurrengoa eskuz.';
  @override
  String get updateFromAppStore =>
      'App Storeak Niman eguneratuta mantentzen du.';
  @override
  String get updateFromReleasePage =>
      'Ordenagailuan Niman ez da bere kabuz eguneratzen: deskargatu '
      'bertsio berria GitHub-etik eta instalatu hau instalatu zenuen '
      'bezala.';
  @override
  String get settingsSpellCheckTitle => 'Ortografia-egiaztapena';
  @override
  String get settingsSpellCheckSubtitle =>
      'Azpimarratzen du akats ortografikoak idazten ari zarenean.';
  @override
  String get spellCheckDictionaryTitle => 'Hiztegia';
  @override
  String get spellCheckDictionarySystem => 'Sistemaren lehenespena';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Hiztegiak hautatu';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Hautatu bibliotekan erabilitako hizkuntza guztiak. Hitz bat pasatzen '
      'da hautatutako hiztegi bat ezagutzen duenean; hautapenik gabe, '
      'sistemaren hizkuntzaren arabera.';
  @override
  String get spellCheckNoDictionaries =>
      'Hiztegirik ez da aurkitu sistemako honetan.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Ortografia-egiaztapena';
  @override
  String get spellCheckTitle => 'Ortografia';
  @override
  String get spellCheckEmpty => 'Ez dago ortografia-akatsik.';
  @override
  String get spellLanguageLabel => 'Oharraren hizkuntza';
  @override
  String get spellLanguageAuto => 'Liburutegiaren hizkuntzak';
  @override
  String get spellLanguageMissing =>
      'Hizkuntza honentzat ez dago hiztegirik: oharra ez da '
      'egiaztatzen.';
  @override
  String get spellCheckUnavailable =>
      'hunspell ez dago instalatuta sistemako honetan.';
  @override
  String get spellCheckNoSuggestions => 'Ez dago iradokirik';
  @override
  String spellCheckCount(int count) => '$count begiratzeko';
  @override
  String spellCheckLine(int line) => 'lerroa $line';
  @override
  String get addWordToDictionary => 'Gehitu hiztehirian';
  @override
  String get spellCheckIgnore => 'Ezikusi';

  @override
  String indentWidthValue(int spaces) => '$spaces zuriune';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Argitasuna';
  @override
  String get themeBrightnessSubtitle => 'Argia, iluna edo gailuaren ezarpena';
  @override
  String get themeBrightnessSystem => 'Sistema';
  @override
  String get themeBrightnessDay => 'Argia';
  @override
  String get themeBrightnessNight => 'Iluna';
  @override
  String get themeTitle => 'Gaia';
  @override
  String get themePaletteSystem => 'Sistema';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Gaiak';
  @override
  String get themesInUse => 'Erabiltzen';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Gai berria';
  @override
  String get themeNewName => 'Izena';
  @override
  String get themeNewStartFrom => 'Hasi';
  @override
  String get themeNewRandom => 'Kolore aleatorioak';
  @override
  String get themeNameTaken => 'Badago izen hori duen gai bat';
  @override
  String themeDeleteBody(String name) =>
      '«$name» ezabatu? Bere koloreak betiko galduko dira.';
  @override
  String get themeDuplicate => 'Bikoiztu';
  @override
  String get themeMenuTooltip => 'Gaiaren ekintzak';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Editatu';
  @override
  String get themeEditorTitle => 'Editatu gaia';
  @override
  String get themeEditorChrome => 'Interfazea';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Zeregin-zerrendak (todo.txt)';
  @override
  String get themeEditorCalendar => 'Egutegia';
  @override
  String get calendarNewEvent => 'Gertaera berria';
  @override
  String get calendarAdd => 'Gehitu';
  @override
  String get calendarEndOptional => 'Amaiera aukerakoa';
  @override
  String get calendarRemindMe => 'Gogorarazi';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min lehenago';
  @override
  String get calendarLinePreview => 'Lerroa, idatziko den bezala';
  @override
  String get calendarAddEvent => 'Gehitu gertaera';
  @override
  String get calendarOpenInFile => 'Ireki calendar.txt fitxategian';
  @override
  String calendarReminderAt(String time) => 'Gogorarazpena $time';
  @override
  String get calendarEndsNever => 'Ez da inoiz amaitzen';
  @override
  String calendarEndsOn(String date) => '$date egunean amaitzen da';
  @override
  String get calendarSkipAction => 'Saltatu';
  @override
  String get calendarScopeEditTitle => 'Editatu gertaera errepikakorra';
  @override
  String get calendarScopeDeleteTitle => 'Ezabatu gertaera errepikakorra';
  @override
  String get calendarScopeThis => 'Gertaera hau';
  @override
  String get calendarScopeFollowing => 'Hau eta hurrengoak';
  @override
  String get calendarScopeAll => 'Gertaera guztiak';
  @override
  String get calendarEventDay => 'Eguna';
  @override
  String get journalCalendarTitle => 'Egutegia';
  @override
  String get journalCalendarNewTabTitle => 'Ireki sarrerak fitxa berrian';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Egutegitik irekitako sarrera batek bere fitxa du, irekita dagoen '
      'oharraren lekua hartu beharrean. Telefonoan ohar guztiak irekita '
      'geratzen dira beti.';
  @override
  String get journalEventTimesTitle => 'Gertaeren orduak';
  @override
  String get journalEventTimesSubtitle =>
      'Fitxategian idatzita dauden bezala, edo erloju gisa zure ordu-eremuan';
  @override
  String get journalEventTimesWritten => 'Idatzita dauden bezala';
  @override
  String get journalEventTimesClock => 'Erlojua';
  @override
  String get themeEditorRolesHint =>
      'Kolore bakoitzak esportatutako fitxategiak duen izena du';
  @override
  String get themeEditorDiscardTitle => 'Baztertu aldaketak';
  @override
  String get themeEditorDiscardBody =>
      'Aldatu dituzun koloreak ez dira gordeko';
  @override
  String get themeEditorDiscard => 'Baztertu';
  @override
  String get themeEditorBadColor => 'Erabili #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Esportatu';
  @override
  String themeExportDone(String where) => 'Gaia hona esportatu da: $where';
  @override
  String themeFileFailed(String error) => 'Ezin izan da gaia mugitu: $error';
  @override
  String get themeImport => 'Inportatu';
  @override
  String get themeImportInvalid => 'Fitxategi hori ez da Niman gaia';
  @override
  String themeImportVersion(int version) =>
      'Gai hori Niman berriago batetik dator (bertsioa $version)';
  @override
  String themeImportBadRole(String role) =>
      'Fitxategiak ez du kolorearik ematen «$role»-rentzat';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Interfazearen testuaren tamaina';
  @override
  String get uiTextScaleSubtitle =>
      'Zuhurra, fitxak eta dialoguak; sistemaren ezarpenaren gainetik';
  @override
  String get noteTextScaleTitle => 'Oharreko testuaren tamaina';
  @override
  String get noteTextScaleSubtitle =>
      'Erreditorra eta aurrebista, beti bat etorritakoak';
  @override
  String get sourceFontTitle => 'Iturburu-editorearen letra-tipoa';
  @override
  String get sourceFontSubtitle =>
      'Iturburu-panelaren letra-tipoa; aurrebistak oharraren berea gordetzen '
      'du';
  @override
  String get sourceFontMonospace => 'Zabalera bakarrekoa';
  @override
  String get sourceFontSansSerif => 'Serifarik gabe';
  @override
  String get sourceFontSerif => 'Serifekin';
  @override
  String get epubLookTitle => 'Liburuen itxura';
  @override
  String get epubLookSubtitle =>
      'EPUB liburuen gaia, letra-tipoa eta testu-tamaina, oharretatik aparte';
  @override
  String get epubSameAsApp => 'Aplikazioaren berdina';
  @override
  String get epubFontTitle => 'Letra-tipoa';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Testuaren tamaina';
  @override
  String get epubScopeThis => 'Liburu hau';
  @override
  String get epubScopeAll => 'Liburu guztiak';
  @override
  String get epubScopeThisHint =>
      'Hemen aldatzen duzuna liburu honetarako soilik da';
  @override
  String get epubScopeAllHint => 'Aukera propiorik ez duten liburuetarako';
  @override
  String get epubUseSharedLook => 'Erabili liburu guztien balioak';
  @override
  String get epubThemeForAll => 'Fitxa hau liburu guztietarako da';
  @override
  String get epubTwoPagesTitle => 'Bi orri pantaila zabalean';
  @override
  String get epubHyphenateTitle => 'Hitz-zatiketa';
  @override
  String get epubHyphenateMissing => 'Ez dago liburu honen hizkuntzarako';
  @override
  String get epubIndentTitle => 'Lehen lerroaren koska';
  @override
  String get epubWeightTitle => 'Testuaren lodiera';
  @override
  String get epubWeightOnlyLiterata => 'Literatarekin soilik';
  @override
  String get epubTabText => 'Testua';
  @override
  String get epubTabParagraphs => 'Paragrafoak';
  @override
  String get epubTabPage => 'Orria';
  @override
  String get epubLetterSpacingTitle => 'Hizkien arteko tartea';
  @override
  String get epubWordSpacingTitle => 'Hitzen arteko tartea';
  @override
  String get epubLineSpacingTitle => 'Lerroartea';
  @override
  String get epubParagraphSpacingTitle => 'Paragrafoen arteko tartea';
  @override
  String get epubMarginTitle => 'Marjinak';
  @override
  String get epubColumnAsNotes => 'Oharrak bezala';
  @override
  String get epubJustifyTitle => 'Testu justifikatua';
  @override
  String get epubSpacingNone => 'Bat ere ez';
  @override
  String get epubResetTab => 'Berrezarri fitxa hau';
  @override
  String get epubColumnFull => 'Testuak pantaila betetzen du jada';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      'Liburua: %$percent · $chapter. kapitulua, $chapters guztira';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kapitulua ≈ $chapter · Liburua ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Erakutsi liburuko aurrerapena';
  @override
  String get epubProgressShowTime => 'Erakutsi geratzen den denbora';
  @override
  String get epubProgressShowChapter => 'Erakutsi kapituluko aurrerapena';
  @override
  String get epubMoreTooltip => 'Liburu honetarako gehiago';

  @override
  String get epubEditAction => 'Editatu testua';

  @override
  String get epubEditFromHere => 'Editatu hemendik';

  @override
  String get epubEditPreviousChapter => 'Aurreko kapitulua';

  @override
  String get epubEditNextChapter => 'Hurrengo kapitulua';

  @override
  String get epubEditChecking => 'Liburu hau edita daitekeen egiaztatzen…';

  @override
  String get epubEditNeedsLibrary => 'Gehitu liburua liburutegira editatzeko.';

  @override
  String get epubEditProtected =>
      'Liburu hau babestuta dago (DRM): ezin da editatu.';

  @override
  String get epubEditSigned =>
      'Liburu hau argitaratzaileak sinatu du: aldaketa batek sinadura '
      'hautsiko luke.';

  @override
  String get epubEditUnsupportedZip =>
      'Liburu honen fitxategia era horretan dago eraikita, ezin da '
      'segurtasunez berridatzi.';

  @override
  String get epubEditNotABook => 'Fitxategi hau ez da EPUB liburu bat.';

  @override
  String get epubEditUnreadable =>
      'Liburu hau ezin izan da irakurri egiaztatzeko.';

  @override
  String epubEditLocked(String reason) => 'Irakurtzeko soilik: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Kapitulu hau ezin da editatu: $reason';

  @override
  String epubEditChanged(int count) =>
      count == 0 ? 'Aldaketarik ez' : '$count paragrafo aldatu';

  @override
  String get epubEditDraftKept => 'Zirriborroa gailu honetan gorde da';

  @override
  String epubEditStrip(int count) => '$count paragrafo gordetzeko';

  @override
  String get epubEditStripMerged =>
      'Liburua aldatu egin da aldaketa horiek idatzi ondoren. Berriro '
      'aplikatu dira testua berdina den lekuetan.';

  @override
  String get epubEditContinue => 'Jarraitu editatzen';

  @override
  String get epubEditDiscard => 'Baztertu';

  @override
  String get epubEditDiscardTitle => 'Aldaketak baztertu?';

  @override
  String get epubEditDiscardBody =>
      'Liburu honetako gorde gabeko aldaketak galdu egingo dira. Ezin da '
      'desegin.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 paragrafo ezin izan da aldatutako liburuan kokatu'
      : '$count paragrafo ezin izan dira aldatutako liburuan kokatu';

  @override
  String get epubEditShow => 'Erakutsi';

  @override
  String get epubEditUnplacedTitle => 'Kokatu ezin izan diren paragrafoak';

  @override
  String get epubEditUnplacedBody =>
      'Liburua aldatu egin da horiek idatzi ondoren. Hemen gordetzen dira, '
      'dagozkien lekuan jarri edo baztertu arte.';

  @override
  String get epubEditCopy => 'Kopiatu';

  @override
  String get epubEditDismiss => 'Baztertu';

  @override
  String get epubEditBookChanged =>
      'Liburua aldatu egin da diskoan irekitzeko garaitik. Berriro irakurtzen '
      'ari da.';

  @override
  String get epubEditLoadFailed =>
      'Kapitulu hau ezin izan da editatzeko ireki.';

  @override
  String epubEditEditorLabel(String chapter) => 'Editatzen: $chapter';

  @override
  String get epubEditLineBreak => 'Lerro-jauzia paragrafoan';

  @override
  String get epubEditNewParagraph => 'Paragrafo berria';

  @override
  String get epubEditLeaveTitle => 'Gorde gabeko aldaketekin irten?';

  @override
  String get epubEditLeaveBody =>
      'Zure aldaketak ez daude oraindik liburuan gordeta. Gorde itzazu '
      'zirriborro gisa gailu honetan geroago jarraitzeko, edo baztertu itzazu: '
      'ezin da desegin.';

  @override
  String get epubEditLeaveKeep => 'Mantendu zirriborroa eta irten';

  @override
  String get epubEditPreviousChange => 'Aurreko aldaketa';

  @override
  String get epubEditNextChange => 'Hurrengo aldaketa';

  @override
  String get epubEditNoChangeToShow =>
      'Testuan ez dago ezer erakusteko: gelditzen diren aldaketak kendu '
      'dituzun paragrafoak dira.';

  @override
  String get epubEditReadTooltip =>
      'Itzuli irakurketara. Zure aldaketak zirriborro gisa geratzen dira gailu '
      'honetan.';

  @override
  String get epubEditSaveTooltip =>
      'Berrikusi aldaketak, eta gero gorde itzazu liburuan';

  @override
  String get epubEditCancelTooltip =>
      'Irten editoretik. Aldaketarik badago, zuk erabakitzen duzu zer egin '
      'haiekin.';

  @override
  String get epubReplaceTitle => 'Ordezkatu liburuan';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Emaitzak: $hits · kapituluak: $chapters';

  @override
  String epubReplaceChosen(int count) => 'hautatuak: $count';

  @override
  String get epubReplaceChooseAll => 'Hautatu emaitza guztiak';

  @override
  String get epubReplaceScope =>
      'Izenburuetan, paragrafoetan, zerrendako elementuetan, aipuetan eta '
      'oin-oharretan bilatzen da; ez tauletan eta kodean.';

  @override
  String epubReplaceButton(int count) => 'Ordezkatu hautatuak ($count)';

  @override
  String epubReplaceRow(String before, String after) => '“$before” → “$after”';

  @override
  String epubReplaceDone(int count) => 'Ordezkatuak: $count.';

  @override
  String epubReplaceLeft(int count) => 'Ordezkatu gabeak: $count';

  @override
  String get epubReplaceWhyLocked => 'editatu ezin den testuan';

  @override
  String get epubReplaceWhyChanged => 'testua aldatu egin da bitartean';

  @override
  String get epubReplaceWhyEmpties => 'paragrafotik ez litzateke ezer geratuko';

  @override
  String get epubReplaceWhyLink =>
      'esteka bat testurik gabe geratuko litzateke';

  @override
  String get epubReplaceWhyUnwritable => 'hitzak ezin dira hor idatzi';

  @override
  String get epubReplaceWhyUnopened => 'ezin izan da kapitulua ireki';

  @override
  String get epubLockBytes => 'bere testua ezin da bytez byte berridatzi';

  @override
  String get epubLockNotXml => 'kapitulua ez dago ondo osatua';

  @override
  String get epubLockNoBody => 'kapituluak ez du gorputzik';

  @override
  String get epubLockNotTraced => 'ezin izan da liburuan bere lekua aurkitu';

  @override
  String get epubLockSeveralElements =>
      'liburuko hainbat elementuz osatuta dago';

  @override
  String get epubLockMergedCells => 'gelaxka konbinatuak dituen taula';

  @override
  String get epubLockNestedTable => 'taula baten barruko taula';

  @override
  String get epubLockUnevenRows =>
      'errenkadek gelaxka kopuru ezberdina duten taula';

  @override
  String get epubLockSvg => 'marrazki bektoriala';

  @override
  String get epubLockFormula => 'formula';

  @override
  String get epubLockForeign => 'testuak gorde ezin duen elementu bat dauka';

  @override
  String get epubLockMissingPicture => 'liburuan ez dagoen irudi bat';

  @override
  String get epubLockCode => 'kodea';

  @override
  String get epubLockTerm => 'definizio-zerrenda bateko termino bat';

  @override
  String get epubLockCallout => 'nabarmendutako koadroa edo diagrama';

  @override
  String get epubLockTextAfterList =>
      'habiaratutako zerrenda baten ondorengo hitzak';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML bloke bat';

  @override
  String get epubLockLinkDefinition => 'esteka-definizio bat';

  @override
  String get epubLockColumns => 'zutabeak';

  @override
  String get epubLockAppBlock => 'liburu batek eduki ezin duen bloke bat';

  @override
  String get epubLockContents => 'liburuaren aurkibidea';

  @override
  String epubFailNotStorable(String what) =>
      'Liburu batek ezin du hau gorde: $what.';

  @override
  String get epubFailNoteAdded =>
      'Ezin da oin-oharrik gehitu: kapitulu baten oin-oharrak liburuarenak '
      'dira.';

  @override
  String get epubFailNoteStillCited =>
      'Oin-ohar baten testua kendu da, kapituluak oraindik aipatzen duen '
      'bitartean.';

  @override
  String get epubFailDanglingNote =>
      'Ez dagoen oin-ohar baten erreferentzia bat dago.';

  @override
  String get epubFailTableColumns =>
      'Taula baten zutabeak ezin dira gehitu edo kendu.';

  @override
  String get epubFailTableAlignment =>
      'Taula baten zutabeei ezin zaie lerrokatzerik eman.';

  @override
  String get epubFailTaskBox =>
      'Zerrenda-elementu bati ezin zaio kontrol-laukirik gehitu edo kendu.';

  @override
  String get epubFailKindChange =>
      'Bloke bat ezin da mota honetako bloke bihurtu.';

  @override
  String get epubFailNoPlace =>
      'Kapituluan ez dago leku hutsik bloke honetarako.';

  @override
  String get epubFailFormatting => 'Paragrafo honen formatua ezin da aldatu.';

  @override
  String get epubFailRunsMerge =>
      'Hau kenduz gero, bi aldeetako testua paragrafo bakar batean elkartuko '
      'litzateke.';

  @override
  String get epubFailItemShape =>
      'Zerrenda-elementu batek edo oin-ohar batek bloke bakar bat izan dezake.';

  @override
  String get epubFailEmptyChapter =>
      'Kapitulua testurik gabe geratuko litzateke.';

  @override
  String get epubFailUnreadable =>
      'Liburuko bloke bat ezin izan da segurtasunez irakurri.';

  @override
  String get epubFailMismatch =>
      'Kapitulua ez litzateke idatzi zen bezala irakurriko.';

  @override
  String get epubFailMalformed => 'Kapitulua ez litzateke ondo osatuta egongo.';

  @override
  String get epubEditElsewhere =>
      'Liburu hau beste leku batean editatzen ari da.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? 'Paragrafo 1 aldatu da “$book” liburuan'
      : '$count paragrafo aldatu dira “$book” liburuan';

  @override
  String get epubReviewWorking => 'Zure aldaketak irakurtzen…';

  @override
  String get epubReviewKindChanged => 'Aldatuta';

  @override
  String get epubReviewKindReformatted => 'Formatua aldatuta';

  @override
  String get epubReviewKindAdded => 'Gehituta';

  @override
  String get epubReviewKindRemoved => 'Kenduta';

  @override
  String get epubReviewKindMoved => 'Mugituta';

  @override
  String get epubReviewBefore => 'Aurretik';

  @override
  String get epubReviewAfter => 'Ondoren';

  @override
  String get epubReviewUndo => 'Desegin aldaketa hau';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? 'Zure oharretako marka 1 eguneratzen da'
      : 'Zure oharretako $count marka eguneratzen dira';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? 'Marka 1 bere oharrean geratzen da, liburuan lekurik gabe'
      : '$count marka beren oharretan geratzen dira, liburuan lekurik gabe';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? 'Nabarmendu 1 testuari jarraitzen dio'
      : '$count nabarmendu testuari jarraitzen diote';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? 'Oharpen 1 testuari jarraitzen dio'
      : '$count oharpen testuari jarraitzen diote';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? 'Laster-marka 1 testuari jarraitzen dio'
      : '$count laster-marka testuari jarraitzen diote';

  @override
  String epubReviewLinks(int count) => count == 1
      ? 'Liburu honetarako esteka 1 eguneratzen da'
      : 'Liburu honetarako $count esteka eguneratzen dira';

  @override
  String epubReviewLost(int count) => count == 1
      ? 'Pasarte 1 ez du lekurik liburuan. Bere nabarmenduak oharrean '
            'jarraitzen du.'
      : '$count pasartek ez dute lekurik liburuan. Haien nabarmenduak '
            'oharretan jarraitzen dute.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? 'Zure oharretan aldatu duzun aipu 1 dagoen bezala uzten da.'
      : 'Zure oharretan aldatu dituzun $count aipu dauden bezala uzten dira.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? 'Ohar 1 ezin izan da irakurri. Gordetzean berriro saiatuko da.'
      : '$count ohar ezin izan dira irakurri. Gordetzean berriro saiatuko '
            'dira.';

  @override
  String get epubReviewTrash =>
      'Liburua zegoen bezala zakarrontzira doa, handik berreskura dezakezu.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sinkronizazioak fitxategi osoa berriro bidaliko du ($size).';

  @override
  String get epubReviewNoTrash =>
      'Zakarrontzia desaktibatuta dago: ez dago liburua zegoen bezala '
      'berreskuratzeko biderik.';

  @override
  String get epubReviewNoTrashConfirm => 'Gorde atzera biderik gabe';

  @override
  String get epubReviewCannot => 'Paragrafo hau ezin da idatzi';

  @override
  String get epubReviewGoTo => 'Joan paragrafora';

  @override
  String get epubReviewSave => 'Gorde liburuan';

  @override
  String get epubReviewDiscardAll => 'Baztertu denak';

  @override
  String get epubReviewKeepWriting => 'Jarraitu idazten';

  @override
  String get epubCoverMenu => 'Ezarri azala…';

  @override
  String get epubCoverTitle => 'Ezarri azala';

  @override
  String get epubCoverCurrent => 'Uneko azala';

  @override
  String get epubCoverNew => 'Azal berria';

  @override
  String get epubCoverChoose => 'Aukeratu irudi bat…';

  @override
  String get epubCoverFromLibrary => 'Liburutegitik…';

  @override
  String get epubCoverPaste => 'Itsatsi irudi bat';

  @override
  String get epubCoverLink => 'Irudi baten helbidea';

  @override
  String get epubCoverClipboardEmpty => 'Ez dago irudirik arbelean.';

  @override
  String get epubCoverNotAPicture =>
      'Hau ez da Nimanek irakur dezakeen irudi bat.';

  @override
  String get epubCoverTooLarge => 'Irudi hau handiegia da.';

  @override
  String get epubRewriteUnsaved =>
      'Liburu hau editatzen ari dira edo gorde gabeko aldaketak ditu. Gorde '
      'edo baztertu itzazu, eta gero saiatu berriro.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Bitartean liburua aldatu egin da diskoan, eta ez da ezer idatzi. Saiatu '
      'berriro.';

  @override
  String get epubCoverSet => 'Azala ezarri da.';

  @override
  String get epubCoverSetTrash =>
      'Azala ezarri da. Liburua zegoen bezala zakarrontzian dago.';

  @override
  String get epubDetailsMenu => 'Editatu xehetasunak…';

  @override
  String get epubDetailsTitle => 'Editatu xehetasunak';

  @override
  String get epubDetailsTitleMissing => 'Liburu batek izenburua behar du.';

  @override
  String get epubDetailsAddAuthor => 'Gehitu egilea';

  @override
  String get epubDetailsSortedAs => 'Honela ordenatua';

  @override
  String get epubDetailsNumber => 'Zenbakia';

  @override
  String get epubDetailsNumberWrong =>
      'Idatzi zenbaki bat, adibidez 3 edo 2.5.';

  @override
  String get epubDetailsYear => 'Urtea';

  @override
  String get epubDetailsYearWrong => 'Idatzi urtea zifraz, adibidez 1923.';

  @override
  String get epubDetailsPublisher => 'Argitaletxea';

  @override
  String get epubDetailsLanguageWrong =>
      'Idatzi hizkuntza-kode bat, adibidez eu, en edo pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikatzailea: $id';

  @override
  String get epubDetailsSubjects => 'Gaiak';

  @override
  String get epubDetailsAddSubject => 'Gehitu gai bat';

  @override
  String get epubDetailsDescriptionNote =>
      'Deskribapen honek formatua du, eta galdu egiten da aldatzen baduzu.';

  @override
  String get epubDetailsSavedTrash =>
      'Liburuan gordeta. Liburua zegoen bezala zakarrontzian dago.';

  @override
  String get epubContentsDamaged =>
      'Liburu honen aurkibidea erroreak dituen fitxategi batean dago, eta '
      'ezin da editatu.';

  @override
  String get epubContentsEdit => 'Editatu aurkibidea';

  @override
  String get epubContentsNone => 'Liburu honek ez du aurkibiderik.';

  @override
  String get epubContentsAddHere => 'Gehitu sarrera bat hemen';

  @override
  String get epubContentsFind => 'Bilatu izenburuak testuan';

  @override
  String get epubContentsNoHeadings =>
      'Testuak ez du aurkibidean jada ez dagoen izenbururik.';

  @override
  String get epubContentsNote =>
      'Sarrera bat kentzeak ez du kapitulua kentzen: testua, nabarmentzeak '
      'eta estekak dauden lekuan geratzen dira.';

  @override
  String get epubContentsNotShown =>
      'Irakurtzean ez da erakusten: ez du izenbururik, edo ez du zer ireki.';

  @override
  String get epubContentsFromText => 'Testutik';

  @override
  String get epubContentsDiffers =>
      'Liburu honek bi aurkibide ditu, irakurgailu berrientzat eta '
      'zaharrentzat, eta ez datoz bat. Gordetzean, bat etorriko dira.';

  @override
  String get epubContentsOnlyStart =>
      'Kapitulu honetan ezin da ezer markatu, beraz sarrera haren hasieran '
      'irekitzen da.';

  @override
  String get epubContentsEmpty =>
      'Aurkibide batek gutxienez sarrera bat behar du.';

  @override
  String epubContentsLevel(int level) => '$level. maila';

  @override
  String get shelfDescriptionMore => 'Erakutsi gehiago';

  @override
  String get shelfDescriptionLess => 'Erakutsi gutxiago';

  @override
  String get epubReviewUnplacedNote =>
      'Kokatu gabe: zure zirriborroan geratzen da';

  @override
  String get epubReviewEmpty => 'Ez dago gordetzeko ezer.';

  @override
  String get epubReviewBroken => 'Aldaketak ezin izan dira berrikusi.';

  @override
  String get epubReviewBrokenChanged =>
      'Liburua aldatu da diskoan. Itzuli editorera: liburua berriro '
      'irakurriko da.';

  @override
  String get epubSaving => 'Gordetzen…';

  @override
  String get epubSaved => 'Liburuan gordeta.';

  @override
  String get epubSaveChanged =>
      'Liburua aldatu da diskoan idazten ari zinen bitartean. Zure aldaketak '
      'bere testu berrian aplikatu dira: berrikusi eta gorde berriro.';

  @override
  String get epubSaveUnverified =>
      'Liburu berria ez zetorren zaharrarekin bat, beraz ez da ezer aldatu.';

  @override
  String get epubSaveRefused =>
      'Liburu hau ezin da gehiago editatu, beraz ez da ezer aldatu.';

  @override
  String get epubSaveUnwritable =>
      'Liburua ezin izan da idatzi: ez dago tokirik edo baimenik. Ez da ezer '
      'aldatu.';

  @override
  String get epubSaveStale =>
      'Testua aldatu da aldaketak egiaztatzen ziren bitartean. Berrikusi eta '
      'gorde berriro.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Liburua gorde da, baina ohar 1 ezin izan da eguneratu.'
      : 'Liburua gorde da, baina $count ohar ezin izan dira eguneratu.';

  @override
  String get epubSaveTryAgain => 'Saiatu berriro';

  @override
  String get epubSaveUnexpected =>
      'Liburua ezin izan da gorde. Ez da ezer aldatu; xehetasunak '
      'erregistroan daude.';

  @override
  String get epubShowControlsHint => 'Erakutsi kontrolak';
  @override
  String get epubStatusClockTitle => 'Ordua pantaila osoan';
  @override
  String get epubStatusBatteryTitle => 'Bateria pantaila osoan';
  @override
  String get epubStatusSubtitle => 'Liburu bat pantaila osoan irakurtzean';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Irakurri ozen';
  @override
  String get readAloudFromHere => 'Irakurri ozen hemendik';
  @override
  String get readAloudStop => 'Gelditu irakurketa';
  @override
  String get readAloudPrevious => 'Aurreko paragrafoa';
  @override
  String get readAloudNext => 'Hurrengo paragrafoa';
  @override
  String get readAloudPause => 'Pausatu';
  @override
  String get readAloudResume => 'Jarraitu';
  @override
  String readAloudSpeed(String speed) => 'Abiadura: $speed';
  @override
  String get readAloudSpeedTitle => 'Abiadura';
  @override
  String get readAloudVoice => 'Ahotsa';
  @override
  String get readAloudVoiceTitle => 'Ahotsa eta abiadura';
  @override
  String readAloudVoiceNumber(int n) => '$n. ahotsa';
  @override
  String get readAloudDefault => 'Ahots lehenetsia';
  @override
  String get readAloudLanguage => 'Hizkuntza';
  @override
  String get readAloudFromBook => 'liburutik';
  @override
  String get readAloudOnDevice => 'gailuan';
  @override
  String get readAloudNeedsNetwork => 'sarea behar du';
  @override
  String readAloudListen(String voice) => 'Entzun: $voice';
  @override
  String get readAloudSettings => 'Testua ahots bihurtzeko ezarpenak';
  @override
  String get readAloudBackToVoice => 'Itzuli ahotsera';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · $paragraph/$paragraphs paragrafoa';
  @override
  String get readAloudPaused => 'Pausatuta';
  @override
  String get readAloudDeviceVoice => 'gailuaren ahotsa';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Ez dago ahotsik hizkuntza honetan: $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Liburu hau hizkuntza honetan dago: $language, baina gailuak ez du '
      'ahotsik horretarako. Sistemaren testua ahots bihurtzeko ezarpenetan '
      'instala dezakezu bat, edo ahots lehenetsiarekin irakurri.';
  @override
  String get readAloudUseDefault => 'Erabili ahots lehenetsia';
  @override
  String get readAloudInstallVoice => 'Instalatu ahots bat';
  @override
  String get readAloudSample => 'Honela irakurtzen du ahots honek.';
  @override
  String get readAloudChannel => 'Ozen irakurtzea';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Esteka-forma';
  @override
  String get linkTypeSubtitle => 'Esteka-botoiak erreditoran txertatzen duena';
  @override
  String get linkTypeWikilink => 'Wiki-esteka';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Eguneratu estekak izena aldatzean edo mugitzean';
  @override
  String get linkUpdateSubtitle =>
      'Izena aldatu edo mugitu den ohar edo karpeta batera darraien estekei '
      'zer gertatzen zaien';
  @override
  String get linkUpdateAutomatic => 'Automatikoki';
  @override
  String get linkUpdateAsk => 'Galdetu aldiro';
  @override
  String get linkUpdateNever => 'Inoiz ez';
  @override
  String get linkUpdateAskTitle => 'Estekak eguneratu?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Mugitutakora estekatzen duten oharrak: $notes. Haien estekak eguneratu?';
  @override
  String get linkUpdateConfirm => 'Eguneratu';
  @override
  String get linkUpdateKeep => 'Utzi dagoen bezala';
  @override
  String get newItemLocationTitle => 'Ohar eta karpeta berriak non sortu';
  @override
  String get newItemLocationRoot => 'Bibliotekaren erroan';
  @override
  String get newItemLocationOpenNote => 'Irekitako oharraren karpetan';
  @override
  String get indentWidthTitle => 'Bilketa-zabalera';
  @override
  String get indentWidthSubtitle => 'Erreditoraren bikoiztze-mailako zuriuneak';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Hizkuntza';
  @override
  String get languageSubtitle => 'Aplikazioaren testuaren hizkuntza';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get weekStartTitle => 'Asteko lehen eguna';
  @override
  String get weekStartSubtitle =>
      'Egutegiek astea zein egunetan hasten duten. Sistemarena lehenespenez; '
      'hemen aukeratutako eguna liburutegiaren gailu guztietan aplikatzen da.';
  @override
  String get weekStartSystem => 'Sistema';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Gehitu elementu bat';
  @override
  String get listAddTooltip => 'Gehitu elementu bat';
  @override
  String get listEmpty => 'Oraindik ez dago elementurik';
  @override
  String get listDragHandleLabel => 'Aldatu elementuaren ordena';
  @override
  String get shoppingListName => 'Erosketa-zerrenda';
  @override
  String get checklistName => 'Egiaztapen-zerrenda';
  @override
  String get shoppingQuantityLabel => 'Kopurua';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Oraindik ez dago grabaziorik';
  @override
  String get audioRecord => 'Grabatu';
  @override
  String get audioStop => 'Gelditu';
  @override
  String get audioPlay => 'Erreproduzitu';
  @override
  String get audioDelete => 'Ezabatu grabazioa';
  @override
  String get audioImport => 'Inportatu audio-fitxategi bat';
  @override
  String get audioRecording => 'Grabatzen…';
  @override
  String get audioPermissionDenied =>
      'Mikrofonoaren baimena ukatu da — grabatzeko beharrezkoa da.';
  @override
  String get newAudioNoteTitle => 'Ahots-ohar berria';
  @override
  String get newAudioNoteDefault => 'Nire grabazioa';
  @override
  String get showAudioTooltip => 'Erakutsi grabazioak';
  @override
  String get audioMessageHint => 'Idatzi ohar bat…';
  @override
  String get audioSend => 'Bidali';
  @override
  String get audioRename => 'Grabazioaren izena aldatu';
  @override
  String get audioDescriptionHint => 'Deskribatu grabazio hau…';
  @override
  String get audioEditDescription => 'Editatu deskribapena';
  @override
  String get audioCopyDescription => 'Kopiatu deskribapena';
  @override
  String get audioDescriptionCopied => 'Deskribapena kopiatuta';
  @override
  String get audioDeleteNote => 'Ezabatu oharra';
  @override
  String get audioEditNote => 'Editatu oharra';
  @override
  String get audioPause => 'Pausatu';
  @override
  String get audioSpeed => 'Erreprodukzio-abiadura';
  @override
  String get audioEditTitle => 'Editatu izenburua';
  @override
  String get audioTitleHint => 'Grabazio honen izenburua…';
  @override
  String audioUntitled(int n) => '$n. grabazioa';
  @override
  String get audioMoreActions => 'Ekintza gehiago';
  @override
  String get audioDiscardRecording => 'Baztertu grabazioa';
  @override
  String get audioPauseRecording => 'Grabazioa pausatu';
  @override
  String get audioResumeRecording => 'Grabazioari berrekin';
  @override
  String get audioRecordingPaused => 'Pausatuta';
  @override
  String get audioSavingRecording => 'Gordetzen…';

  @override
  String get audioSlideUpToLock => 'Irristatu gora blokeatzeko';
  @override
  String get audioPlayFailed => 'Ezin izan da audioa erreproduzitu';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Ohar azkarra';
  @override
  String get trayOpen => 'Ireki Niman';
  @override
  String get trayQuit => 'Irten';
  @override
  String get closeToTrayTitle => 'Itxi jakinarazpen-eremura';
  @override
  String get closeToTraySubtitle =>
      'Leihoaren × Niman ezkutatzen du eta martxan uzten, oroigarriak iristen '
      'jarraitzeko. Ikonoaren menutik irteten da.';
  @override
  String get shortcutNewTodo => 'Zeregin berria';
  @override
  String get shortcutNewNote => 'Ohar berria';
  @override
  String get shortcutNewList => 'Zerrenda berria';
  @override
  String get shortcutNewAudio => 'Ahots-ohar berria';
  @override
  String get shortcutToggleSidebar => 'Ezkutatu edo erakutsi iragazkia';
  @override
  String get shortcutCloseTab => 'Itxi uneko oharra';
  @override
  String get shortcutReopenTab => 'Berrireki itxitako fitxa';
  @override
  String get shortcutNextTab => 'Hurrengo ohar irekia';
  @override
  String get shortcutPreviousTab => 'Aurreko ohar irekia';
  @override
  String get shortcutNoteBack => 'Atzera';
  @override
  String get shortcutNoteForward => 'Aurrera';
  @override
  String get shortcutEditorSection => 'Erreditoran';
  @override
  String get shortcutFormatSection => 'Formatua';
  @override
  String get shortcutCursorSection => 'Kurtsorea eta hautapena';
  @override
  String get cursorWordLeft => 'Hitza ezkerrera';
  @override
  String get cursorWordRight => 'Hitza eskuinera';
  @override
  String get cursorRowStart => 'Errenkadaren hasiera';
  @override
  String get cursorRowEnd => 'Errenkadaren amaiera';
  @override
  String get cursorLineStart => 'Lerroaren hasiera';
  @override
  String get cursorLineEnd => 'Lerroaren amaiera';
  @override
  String get cursorNoteStart => 'Oharraren hasiera';
  @override
  String get cursorNoteEnd => 'Oharraren amaiera';
  @override
  String get cursorParagraphUp => 'Aurreko paragrafoa';
  @override
  String get cursorParagraphDown => 'Hurrengo paragrafoa';
  @override
  String get cursorPageUp => 'Orria gora';
  @override
  String get cursorPageDown => 'Orria behera';
  @override
  String get cursorDeleteWordBefore => 'Ezabatu aurreko hitza';
  @override
  String get cursorDeleteWordAfter => 'Ezabatu hurrengo hitza';
  @override
  String get cursorDeleteToLineStart => 'Ezabatu lerroaren hasierara arte';
  @override
  String get cursorDeleteToLineEnd => 'Ezabatu lerroaren amaierara arte';
  @override
  String cursorSelect(String what) => 'Hautatu: $what';
  @override
  String get shortcutFind => 'Bilatu';
  @override
  String get shortcutReplace => 'Bilatu eta ordezkatu';
  @override
  String get shortcutSavingNote =>
      'Aldaketak automatikoki gordetzen dira, beraz ez dago gordetzeko '
      'lasterdarririk.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Kargatzen…';
  @override
  String get noteStatusSaving => 'Gordetzen…';
  @override
  String get noteStatusUnsaved => 'Gorde gabe';
  @override
  String get noteStatusSaved => 'Gordeta';
  @override
  String get noteStatusError => 'Errorea';
  @override
  String get noteStatusSaveFailed => 'Gorde gabe · saiatu berriro';
  @override
  String get noteSaveFailedSnack =>
      'Ezin izan da oharra gorde. Nimanek berriro saiatuko da.';
  @override
  String get noteStatusGone => 'Ez dago diskoan · gorde berriro';
  @override
  String get noteGoneSnack =>
      'Ohar hau ez dago jada diskoan. Bere testua hemen gordetzen da — '
      'ukitu egoera berriro gordetzeko.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Ezin izan da gorde "$name". Bere testua memorian gordetzen da.';
  @override
  String get noteChangedOnDisk =>
      'Beste programa batek ohar hau aldatu du. Bertsio hori historian gorde '
      'da.';
  @override
  String get noteNotText =>
      'Fitxategi hau ez da testu-ohar bat, beraz '
      'Nimanek ezin du hemen erakutsi.';
  @override
  String get noteReadAsWindows1252 =>
      'Fitxategi hau ez dago UTF-8n, beraz Windows-1252 gisa irakurri da. '
      'Gordetzean UTF-8n idatziko da.';
  @override
  String get noteLoadFailed => 'Ezin izan da ohar hau ireki.';
  @override
  String get noteLoadMissing => 'Ohar honen fitxategia ez dago jada diskoan.';
  @override
  String get noteLoadDenied => 'Nimanek ez du ohar hau irakurtzeko baimenik.';
  @override
  String get noteLoadLocked =>
      'Beste programa batek ohar hau erabiltzen ari da. Saiatu berriro une '
      'batean.';
  @override
  String wordCount(int count) => '$count hitz';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Hitz-helburua: $count / $goal';
  @override
  String get outlineTooltip => 'Egitura';
  @override
  String get outlineNoHeadings => 'Ez dago izenbururik';
  @override
  String get outlineNoTitle => '(izenbururik gabe)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Lodia';
  @override
  String get toolbarItalic => 'Etzana';
  @override
  String get toolbarStrikethrough => 'Marratua';

  @override
  String get toolbarHighlight => 'Nabarmendua';
  @override
  String get toolbarSuperscript => 'Goiko indizea';
  @override
  String get toolbarUnderline => 'Azpimarratua';
  @override
  String get toolbarLink => 'Esteka';
  @override
  String get toolbarCode => 'Kode blokea';
  @override
  String get toolbarImage => 'Txertatu irudia';
  @override
  String get toolbarTable => 'Taula';

  @override
  String get toolbarColumns => 'Zutabeak';

  @override
  String get columnsLeft => 'Ezkerreko zutabea';

  @override
  String get columnsRight => 'Eskuineko zutabea';
  @override
  String get tableRow => 'Errenkada';
  @override
  String get tableColumn => 'Zutabea';
  @override
  String get tableAddRowAbove => 'Txertatu errenkada gainean';
  @override
  String get tableAddRowBelow => 'Txertatu errenkada azpian';
  @override
  String get tableMoveRowUp => 'Igo errenkada';
  @override
  String get tableMoveRowDown => 'Jaitsi errenkada';
  @override
  String get tableDuplicateRow => 'Bikoiztu errenkada';
  @override
  String get tableDeleteRow => 'Ezabatu errenkada';
  @override
  String get tableAddColumnLeft => 'Txertatu zutabea ezkerrean';
  @override
  String get tableAddColumnRight => 'Txertatu zutabea eskuinean';
  @override
  String get tableMoveColumnLeft => 'Eraman zutabea ezkerrera';
  @override
  String get tableMoveColumnRight => 'Eraman zutabea eskuinera';
  @override
  String get tableAlignLeft => 'Lerrokatu ezkerrean';
  @override
  String get tableAlignCenter => 'Erdiratu';
  @override
  String get tableAlignRight => 'Lerrokatu eskuinean';
  @override
  String get tableDuplicateColumn => 'Bikoiztu zutabea';
  @override
  String get tableDeleteColumn => 'Ezabatu zutabea';
  @override
  String get tableSortAscending => 'Ordenatu zutabearen arabera (A → Z)';
  @override
  String get tableSortDescending => 'Ordenatu zutabearen arabera (Z → A)';
  @override
  String get tableAddRow => 'Gehitu errenkada';
  @override
  String get tableAddColumn => 'Gehitu zutabea';
  @override
  String get cheatsheetTitle => 'Markdown gida azkarra';
  @override
  String get cheatsheetCopy => 'Kopiatu';
  @override
  String get cheatsheetCopied => 'Kopiatuta';
  @override
  String get copyCode => 'Kopiatu kodea';
  @override
  String get codeCopied => 'Kodea kopiatuta';
  @override
  String get cheatsheetInsert => 'Txertatu oharrean';
  @override
  String get cheatHeadings => 'Izenburuak';
  @override
  String get cheatEmphasis => 'Lodia, etzana, marratua';
  @override
  String get cheatHtmlFormats => 'Azpimarratua, goi-indizea, azpiindizea';
  @override
  String get cheatLists => 'Zerrendak';
  @override
  String get cheatChecklists => 'Egiaztapen-zerrendak';
  @override
  String get cheatQuotes => 'Aipuak';

  @override
  String get cheatCallouts => 'Nabarmendutako blokeak';
  @override
  String get cheatLinks => 'Estekak';
  @override
  String get cheatWikilinks => 'Oharretarako estekak';
  @override
  String get cheatEmbeds => 'Irudiak eta txertaketak';
  @override
  String get cheatTags => 'Etiketak';
  @override
  String get cheatInlineCode => 'Kodea esaldi batean';
  @override
  String get cheatCodeBlocks => 'Kode-blokeak';
  @override
  String get cheatMath => 'Matematika';
  @override
  String get cheatTables => 'Taulak';

  @override
  String get cheatColumns => 'Zutabeak';
  @override
  String get cheatFootnotes => 'Oin-oharrak';
  @override
  String get cheatRule => 'Marra horizontala';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB metadatuak';
  @override
  String get cheatTemplates => 'Txantiloien lekukoak';
  @override
  String get menuAddLink => 'Gehitu esteka';
  @override
  String get menuAddExternalLink => 'Gehitu kanpoko esteka';
  @override
  String get menuOpenLink => 'Ireki esteka';
  @override
  String get menuCopyLink => 'Kopiatu esteka';
  @override
  String get menuFormat => 'Formatua';
  @override
  String get menuParagraph => 'Paragrafoa';
  @override
  String get menuInsert => 'Txertatu';
  @override
  String get menuBody => 'Testu arrunta';
  @override
  String get formatSubscript => 'Azpiindizea';
  @override
  String get formatInlineCode => 'Kodea';
  @override
  String get insertFootnote => 'Oin-oharra';
  @override
  String get insertCallout => 'Nabarmendutako blokea';
  @override
  String get insertRule => 'Marra horizontala';
  @override
  String get insertCodeBlock => 'Kode-blokea';
  @override
  String get insertMathBlock => 'Matematika-blokea';
  @override
  String get menuHeadingWord => 'Izenburua';
  @override
  String get toolbarHeading => 'Izenburua';
  @override
  String get toolbarList => 'Zerrenda';
  @override
  String get toolbarOrderedList => 'Zerrenda zenbatua';
  @override
  String get toolbarChecklist => 'Egiaztapen-zerrenda';
  @override
  String get toolbarQuote => 'Aipua';
  @override
  String get toolbarIndent => 'Bilkatu';
  @override
  String get toolbarOutdent => 'Desbilkatu';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Tresnak';
  @override
  String get formatPanelOpen => 'Formatu-panela';
  @override
  String get toolbarInlineMath => 'Formula lerroan';
  @override
  String get toolbarEmbedNote => 'Txertatu ohar bat';
  @override
  String get formatPanelBack => 'Itzuli teklatura';
  @override
  String get formatPanelBody => 'Testua';
  @override
  String get formatPanelImage => 'Irudia';
  @override
  String get formatPanelNoImage =>
      'Liburutegitik kanpo ez dago irudia non kopiatu';
  @override
  String get editorToolsTitle => 'Editorearen tresnak';
  @override
  String get toolCountListTitle => 'Zerrenda zenbatu';
  @override
  String get toolCountListSubtitle =>
      'Errenkadek zerrendatzen dutena batzen du, egiaztapen-zerrenda gisa';
  @override
  String get toolCountListNeedsList =>
      'Ohar honek ez du zerrendarik zenbatzeko';
  @override
  String get tallySourceLabel => 'Zerrenda';
  @override
  String get tallyCutLabel => 'Irakurri errenkada bakoitza honela';
  @override
  String get tallyCutDash => 'Izena - balioak';
  @override
  String get tallyCutColon => 'Izena: balioak';
  @override
  String get tallyCutCommas => 'Komaz bereizitako balioak';
  @override
  String get tallyCutWhole => 'Errenkada osoa, balio bakar gisa';
  @override
  String get tallySortLabel => 'Ordena';
  @override
  String get tallySortCount => 'Gehien lehenik';
  @override
  String get tallySortAlphabetical => 'Alfabetikoki';
  @override
  String get tallySortFirstSeen => 'Zerrendan bezala';
  @override
  String get tallyInsert => 'Txertatu';
  @override
  String get tallyUpdate => 'Eguneratu';
  @override
  String get tallyNothingToCount => 'Hemen ez dago ezer zenbatzeko';
  @override
  String get headingDialogTitle => 'Izenburu-maila';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Erreditorearen tresna-barra';
  @override
  String get toolbarSettingsHint =>
      'Arrastatu ordena aldatzeko; begiz ikusten edo ezkutatzen du '
      'botoi bat.';
  @override
  String get toolbarShowButton => 'Erakutsi';
  @override
  String get toolbarHideButton => 'Ezkutatu';
  @override
  String get toolbarResetOrder => 'Leheneratu';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Erakutsi aurrebista';
  @override
  String get showEditorTooltip => 'Erakutsi erreditorra';
  @override
  String get noteModeEdit => 'Editatu';
  @override
  String get noteModeRead => 'Irakurri';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Bilatu oharretan';
  @override
  String get searchModeWords => 'Hitzak';
  @override
  String get searchModeContains => 'Eman du';
  @override
  String get searchEmptyHint =>
      'Idatzi liburutegian bilatzeko. Gehitu iragazkiak, adibidez #etiketa, '
      'in:karpeta edo status:draft; ? botoiak sintaxia erakusten du';
  @override
  String get searchTooShortHint => 'Idatzi gutxienez 2 karaktere';
  @override
  String get searchBooksTitle => 'Bilatu PDF eta liburuetan';
  @override
  String get searchBooksSubtitle =>
      'Liburutegiko PDF eta EPUBen testua atzeko planoan irakurtzen '
      'du, bilaketak aurki dezan. Minutuak edo orduak behar ditu, eta '
      'hitzak gailu honetako fitxategi batean bakarrik gordetzen '
      'dira.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Irakurritako liburuak: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Irakurri ezin direnak: $count';
  @override
  String get searchBooksNone => 'Ez dago PDF edo EPUBrik liburutegian';
  @override
  String get searchNoMatches => 'Ez dago emaitzarik';
  @override
  String get searchLoadMore => 'Ikusi gehiago';
  @override
  String get searchFiltersTooltip => 'Iragazkiak';
  @override
  String get searchFilterTag => 'Etiketa';
  @override
  String get searchFilterFolder => 'Karpeta';
  @override
  String get searchFilterModifiedSince => 'Honetatik aldatua';
  @override
  String get searchFilterModifiedBefore => 'Hau baino lehen aldatua';
  @override
  String get searchFilterCreatedSince => 'Honetatik sortua';
  @override
  String get searchFilterCreatedBefore => 'Hau baino lehen sortua';
  @override
  String get searchFilterHasLinks => 'Estekak ditu';
  @override
  String get searchFilterHasTasks => 'Egiteko zereginak ditu';
  @override
  String get searchFilterType => 'Ohar mota';
  @override
  String get searchFilterLinksTo => 'Honetara estekatzen du';
  @override
  String get searchOrderRelevance => 'Garrantzia';
  @override
  String get searchHelpTitle => 'Bilaketaren sintaxia';
  @override
  String get searchHelpWords => 'Bi hitzak; azkena hitz hasiera gisa ere';
  @override
  String get searchHelpPhrase => 'Esaldi zehatza';
  @override
  String get searchHelpNot => 'Hitzik gabe';
  @override
  String get searchHelpOr => 'Bata edo bestea (OR maiuskulaz)';
  @override
  String get searchHelpTag => 'Etiketa du';
  @override
  String get searchHelpField =>
      'Frontmatter eremua (status = draft ere balio du)';
  @override
  String get searchHelpFolder => 'Karpetaren barruan';
  @override
  String get searchHelpDates =>
      'Aldatua edo sortua: urtea, hilabetea edo eguna, > < >= <= erabiliz';
  @override
  String get searchHelpCompare =>
      'oharrak propietate bateko zenbakiaren edo dataren arabera, 18..30 ere '
      'bai';
  @override
  String get searchHelpSort =>
      'propietate baten ordenan; minusarekin, handienak lehenik';
  @override
  String get searchHelpLinks => 'Beste ohar baterako esteka du';
  @override
  String get searchHelpType => 'Mota horretako oharrak';
  @override
  String get searchHelpLinksTo => 'Oharrera estekatzen duten oharrak';
  @override
  String get searchHelpNotes =>
      'OR-ek bi hitz edo bi iragazki lotzen ditu; hitz baten eta iragazki '
      'baten artean OR hitza besterik ez da.';
  @override
  String get searchInFolderAction => 'Bilatu karpeta honetan';
  @override
  String get searchRecentTitle => 'Azken bilaketak';
  @override
  String get searchSavedTitle => 'Gordetako bilaketak';
  @override
  String get searchRemoveRecent => 'Kendu azken bilaketetatik';
  @override
  String get searchSaveQuery => 'Gorde bilaketa hau';
  @override
  String get searchUnsaveQuery => 'Kendu gordetako bilaketetatik';
  @override
  String get searchSavedMoveToTop => 'Eraman gora';
  @override
  String get searchStop => 'Gelditu';
  @override
  String searchScanning(int scanned, int total) =>
      'Bilatzen… $scanned / $total ohar';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Lehen $shown, $total guztitik';
  @override
  String searchTasksAndEvents(int count) => 'Zereginak eta gertaerak · $count';
  @override
  String searchInBooks(int count) => 'Liburuetan · $count';
  @override
  String searchBookPage(String page) => 'Orria $page';
  @override
  String searchNotes(int count) => 'Oharrak · $count';
  @override
  String searchMatches(int count) => '$count bat-etortze';
  @override
  String searchMatchesAtLeast(int count) => '$count+ bat-etortze';
  @override
  String get searchMatchesFurther => 'Bat-etortzeak aurrerago';
  @override
  String get searchLookingInIndex => 'Aurkibideko hitzetan bilatzen…';
  @override
  String get searchInsideWords =>
      'Ez da hitz osorik aurkitu — hitzen barruko bat-etortzeak erakusten dira';
  @override
  String get searchNoWholeWords => 'Ez da hitz osorik aurkitu';
  @override
  String get searchInsideWordsScan =>
      'Bilatu hitzen barruan (ohar guztiak irakurtzen ditu)';
  @override
  String searchDidYouMean(String text) => '$text esan nahi zenuen?';
  @override
  String searchGoal(String scope) => 'Helburua: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Ordezkatu…';
  @override
  String get replaceInNoteAction => 'Ordezkatu ohar honetan…';
  @override
  String get replaceInThisNote => 'Ordezkatu ohar honetan';
  @override
  String get replaceWithLabel => 'Ordezkatu honekin';
  @override
  String get replaceCaseSensitive => 'Maiuskula/minuszkula';
  @override
  String get replaceWholeWordsHint =>
      'soilik zehaztasunezko hitz osoko emaitzak ordezkatzen dira';
  @override
  String get replaceConfirm => 'Ordezkatu';
  @override
  String get replaceCancel => 'Itxi';
  @override
  String get replaceUnavailable => 'Ordezkapena ez dago orain eskuragarri';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'testuaren agerraldi guztiak ordezkatzen dira, hitzen barruan ere';
  @override
  String get replaceRegexHint =>
      r'adierazpena lerroz lerro irakurtzen da; $1 talde bat txertatzen du';
  @override
  String replaceRegexInvalid(String message) =>
      'Adierazpen baliogabea: $message';

  @override
  String get replaceRegexEmpty =>
      'Adierazpena testurik gabekoarekin bat etor daiteke eta toki guztietan '
      'ordezkatuko luke: egin ezazu testu batekin bat etor dadin';
  @override
  String replaceScopeCapped(int count) =>
      'aurkitutako lehen $count oharretan: aurrebistak hor gelditzen da, '
      'ordezkapenak ohar guztietara iristen da';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Bilatu oharrean';
  @override
  String get editorFindHint => 'Bilatu';
  @override
  String get editorReplaceHint => 'Ordezkatu';
  @override
  String get editorFindCaseTooltip => 'Maiuskula/minuszkula';
  @override
  String get editorFindWholeWordTooltip => 'Hitz osoa';
  @override
  String get editorFindRegexTooltip => 'Adierazpen erregularra';
  @override
  String get editorFindInSelectionTooltip => 'Hautapenean';
  @override
  String get editorFindPreserveCaseTooltip => 'Mantendu maiuskulak/minuskulak';
  @override
  String get editorFindInvalidPattern => 'Eredu baliogabea';
  @override
  String get editorFindPreviousTooltip => 'Aurreko emaitza';
  @override
  String get editorFindNextTooltip => 'Hurrengo emaitza';
  @override
  String get editorFindCloseTooltip => 'Itxi bilaketa';
  @override
  String get readerFindListTooltip => 'Bat-etorze guztiak';
  @override
  String get readerContentsFilter => 'Iragazi izenburuak';
  @override
  String get editorFindReplaceModeTooltip => 'Ordezkapen-eredua';
  @override
  String get editorReplaceOneTooltip => 'Ordezkatu emaitza hau';
  @override
  String get editorReplaceAllTooltip => 'Ordezkatu emaitza guztiak';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Etiketak';
  @override
  String get tagsTitle => 'Etiketak';
  @override
  String get tagsEmpty =>
      'Oraindik ez dago etiketarik — gehitu #etiketa bat edo '
      'frontmatter-etiketak';
  @override
  String get tagsBackTooltip => 'Itzuli bilaketara';
  @override
  String get tagsNotesEmpty => 'Ez dago oharrik etiketa honekin';
  @override
  String tagsNotesCapped(int limit) =>
      'Lehenengo $limit bakarrik daude ikusgai — bilatu etiketa '
      'mugatzeko';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Aldatu etiketaren izena';
  @override
  String get tagRenameField => 'Izen berria';
  @override
  String tagRenameCount(int notes) => '$notes ohar berridatziko dira';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag badago jada: bi etiketak batuko dira';
  @override
  String get tagRenameMergeAction => 'Batu';
  @override
  String get tagRenameInvalid =>
      'Etiketa letrek, zifrek, _ eta - ikurrek osatzen dute, atalen artean /';
  @override
  String tagRenameDone(String tag, int notes) =>
      '#$tag izenez aldatu da $notes oharretan';
  @override
  String tagRenameFailed(int failed) => ' ($failed ezin izan dira idatzi)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      '"$from" izenburua orain "$to" da: eguneratu estekak $notes oharretan?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings izenburuk izena aldatu dute: eguneratu estekak $notes '
      'oharretan?';
  @override
  String get headingLinksUpdate => 'Eguneratu estekak';
  @override
  String headingLinksDone(int notes) =>
      'Estekak eguneratu dira $notes oharretan';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Estekarik gabeko aipamenak';
  @override
  String get unlinkedMentionsEmpty =>
      'Beste oharrik ez du hau aipatzen estekarik gabe';
  @override
  String get unlinkedMentionsLink => 'Estekatu';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Ez da estekarik aurkitu';
  @override
  String get headingNotFoundTitle => 'Ez da izenbururik aurkitu';
  @override
  String get blockNotFoundTitle => 'Ez da blokerik aurkitu';
  @override
  String get ambiguousLinkTitle => 'Ohar askok bat etortzen dute';
  @override
  String get linksToNoteTitle => 'Ohar honetara datozen estekak';
  @override
  String get linksToNoteEmpty =>
      'Oraindik ez dago hona estekatzen duen oharrik';
  @override
  String get linksToNoteEmbed => 'txertatua';
  @override
  String get linksToNoteFurther => 'Beherago aipatua';
  @override
  String linksUpdating(int done, int total) =>
      'Estekak eguneratzen: $done / $total';
  @override
  String get openLinkFailed => 'Ezin izan da esteka ireki';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Oharra ez dago';
  @override
  String missingNoteDialogBody(String path) => '«$path» sortu?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Bukatuta';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Data guztiak';
  @override
  String get todoFilter => 'Iragazi';
  @override
  String get todoNoTokens => 'Ez dago tokenerik zerrenda honetan';
  @override
  String get todoEmptyOpen => 'Oraindik ez dago zeregin irekirik';
  @override
  String get todoEmptyFiltered => 'Ez dago zeregirik bat etorritako';
  @override
  String get todoTitle => 'Egin beharrekoa';
  @override
  String get todoAddTooltip => 'Gehitu zeregin';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt formatoa';
  @override
  String get todoHelpTooltip => 'Formatu-azalpena';
  @override
  String get todoHelpIntro =>
      'Zure zereginak testu fitxategi arrunt bat dira, zeregin bat lerroko. '
      'Niman sintaxia zuretzat idazten du, baina ezer ez da ezkutuan: '
      'fitxategia edozein editorean editatu dezakezu, Niman berriro '
      'irakurrita.';
  @override
  String get todoHelpFilesTitle => 'Fitxategi biak';
  @override
  String get todoHelpFilesBody =>
      'Irekitako zereginak todo.txt-n daude bibliotekararen erraizean. '
      'Bat bukatzera, lerroa done.txt-ra joaten da, todo.txt labur '
      'mantentzeko. Lerro bat bukaturik todo.txt-ra itzulitzen bada, Niman '
      'artxibatuko du fitxategiak berriro irakurtzen dituenean.';
  @override
  String get todoHelpLineTitle => 'Lerro baten anatomia';
  @override
  String get todoHelpLineBody =>
      'Deskribapen aurreko guztia aukerakoa da eta ordena honetan etorri '
      'behar da:';
  @override
  String get todoHelpDoneBody =>
      'Zeregina bukatutako gisa markatzen du. Niman markatzen du '
      'atakasiko koadroan markatzen duzunean.';
  @override
  String get todoHelpPriority => '(A) (Z) arte';
  @override
  String get todoHelpPriorityBody =>
      'Lehentasuna. A da altuena. Zerrendan badge gisa agertzen da.';
  @override
  String get todoHelpDatesBody =>
      'Bukatzeko data, eta gero sortze-data. Data bakarra bada, '
      'sortze-data da, lerroa x-ekin hasten ez den bitartean.';
  @override
  String get todoHelpTokensTitle => 'Proiektuak, testuinguruak eta etiketak';
  @override
  String get todoHelpTokensBody =>
      'Deskribapen guztian, aurrarazoi hauetako bat duen hitza chip bat '
      'bihurtzen da iragazteko. Ez dago aurretik definiturik: tokena dago '
      'zuretzat idazten duzunean.';
  @override
  String get todoHelpProjectBody =>
      'Zereginaren zehar, adibidez +suila edo +tramitazioa.';
  @override
  String get todoHelpContextBody =>
      'Non edo nola egiten duzun, adibidez @etxean edo @bitarrerak.';
  @override
  String get todoHelpHashtagBody =>
      'Etiketa askea, bestea bi ez dute estaltzen guztiarentzat.';
  @override
  String get todoHelpTagsTitle => 'Data eta gogorapenak';
  @override
  String get todoHelpTagsBody =>
      'Hau da tekla:balio etiketak. Niman egin zuek egin eta irakurten '
      'dituen zerrendan non agertzen diren.';
  @override
  String get todoHelpDueBody =>
      'Epea. Coloreko badge eta data iragazleen zuzendaria.';
  @override
  String get todoHelpRemBody =>
      'Bekoa bidali behar duenean, zuen unera baliagarri. Pantaila '
      'itzalita eta aplikazioa itxita abiarazten da.';
  @override
  String get todoHelpRemDesktop =>
      'Mahaigainean Niman egon behar du unea iritsi denean: gogorapena '
      'aplikazioa zabalik dagoela erakusten da, eta ez da ezer abiarazten '
      'itxita.';
  @override
  String get todoHelpOtherBody =>
      'Ez da aldatzen idatzitako bezala, todo.txt beste aplikazioetako '
      'etiketak biratzean bizirik irautzeko. Niman ez da horietan '
      'eragiten, rec: included: zeregin errepikagarria oraindik ez da '
      'errepikatzen.';
  @override
  String get todoHelpEditTitle => 'Niman kanpoko edizioa';
  @override
  String get todoHelpEditBody =>
      'Ezin dituzun zereginak zuretzat berriro idazten dira byte byte, '
      'zuriune arrarazoiak kontuan hartuta. Lerro bat editatu eta Niman '
      'kanpoko formatuaren lerro bereziak idazten du, eta fitxategiaren '
      'gainerakoa ez du ukitzen.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Gehitu zeregin';
  @override
  String get todoEditTitle => 'Editatu zeregin';
  @override
  String get todoDescriptionHint => 'Deskribapena';
  @override
  String get todoCancel => 'Utzi';
  @override
  String get todoSave => 'Gorde';
  @override
  String get todoEditAction => 'Editatu';
  @override
  String get todoDeleteAction => 'Ezabatu';
  @override
  String get todoSetDue => 'Ezarri epemuga';
  @override
  String get todoDueTomorrow => 'Bihar';
  @override
  String get todoDueNextWeek => 'Astebete barru';
  @override
  String get todoPickDate => 'Aukeratu data…';
  @override
  String get todoQuickAddHint =>
      'Gehitu zeregina — +proiektua @testuingurua due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Epe galdu';
  @override
  String get todoDueToday => 'Gaur';
  @override
  String get todoDueNext7 => 'Hurrengo 7 egunean';
  @override
  String get todoDueNoDate => 'Datarik gabe';
  @override
  String get todoSectionLater => 'Geroago';
  @override
  String todoSectionPriority(String letter) => 'Lehentasuna $letter';
  @override
  String get todoSectionNoPriority => 'Lehentasunik gabe';
  @override
  String get todoClearFilters => 'Garbitu';
  @override
  String todoFilteredCount(int shown, int total) => '${total}tik $shown';
  @override
  String todoFilterActive(int count) => 'Iragazi · $count';
  @override
  String todoDoneOn(String date) => 'Bukatuta $date';
  @override
  String get todoRowDue => 'Epe';
  @override
  String get todoRowDueToday => 'Epe gaur';
  @override
  String get todoSortTooltip => 'Ordenatu';
  @override
  String get todoSortDue => 'Epe-data';
  @override
  String get todoSortPriority => 'Lehentasuna';
  @override
  String get todoSortCreation => 'Sortze-data';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ez';
  @override
  String get todoMorePriorities => 'Gehiago…';
  @override
  String get todoPriorityTitle => 'Lehentasuna';
  @override
  String get todoNoDueDate => 'Epe datarik gabe';
  @override
  String get todoNoReminder => 'Ez dago gogorapenik';
  @override
  String get todoAddProject => '+ Proiektua';
  @override
  String get todoAddContext => '@ Testuingurua';
  @override
  String get todoAddHashtag => '# Etiketa';
  @override
  String get todoColumnProjects => 'Proiektuak';
  @override
  String get todoColumnContexts => 'Testuinguruak';
  @override
  String get todoColumnTags => 'Etiketak';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Zeregin-gogorapenak';
  @override
  String get todoReminderChannelDescription =>
      'Zeregin gogorapen-unearen aurrez zehaztutako abisua.';
  @override
  String get todoReminderBody => 'Todo gogorapena';
  @override
  String get todoReminderFallbackTitle => 'Zeregin-gogorapena';
  @override
  String get todoReminderBlocked =>
      'Abisuak ez daude gaituta, gogorapenak ez dira erakusten.';
  @override
  String get todoReminderBattery =>
      'Bateria-optimizazioa Niman-entzat gaituta dago. Sistema '
      'aplikazioa loara utzi eta gogorapen itxaromendakoak galdu '
      'ditzake.';
  @override
  String get todoReminderInexact =>
      'Gailu honek ez du alarma zehatzak ahalbidetzen, gogorapena minutu '
      'batzuekin berandu ager daiteke pantaila itzalia.';
  @override
  String get reminderShowTokensTitle => 'Etiketak gogorapen abisuetan';
  @override
  String get reminderShowTokensSubtitle =>
      '+proiektua, @testuingurua eta #etiketa jakinarazpenean uzten ditu. '
      'Itzalita badago, zereginaren testua bakarrik.';
  @override
  String get todoReminderFixAction => 'Ireki ezarpenak';
  @override
  String get todoReminderDismissAction => 'Baztertu';
  @override
  String get todoReminderDue => 'Epe';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'Ados';
  @override
  String get actionCancel => 'Utzi';
  @override
  String get actionDownload => 'Deskargatu';
  @override
  String get actionCreate => 'Sortu';
  @override
  String get actionNew => 'Berria';
  @override
  String get actionSave => 'Gorde';
  @override
  String get actionClear => 'Garbitu';
  @override
  String get actionChoose => 'Hautatu';
  @override
  String get actionDelete => 'Ezabatu';
  @override
  String get actionRename => 'Izena aldatu';
  @override
  String get renameNameInvalid =>
      'Izenak fitxategi-sistemak onartzen ez duen karaktere bat du.';
  @override
  String renameNameTaken(String name) =>
      'Karpeta honek badu «$name» dagoeneko.';
  @override
  String get actionMove => 'Mugitu';
  @override
  String get actionDuplicate => 'Bikoiztu';
  @override
  String get saveAndClose => 'Gorde eta itxi';
  @override
  String get closeUnsavedTitle => 'Gorde gabeko aldaketak';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” oraindik gorde gabeko aldaketak ditu. '
          'Gorde aurre itxi aurretik?';
    }
    return '${names.length} oharrek oraindik gorde gabeko aldaketak '
        'dituzte. Gorde aurre itxi aurretik?';
  }

  @override
  String get closeSaveFailed => 'Ezin izan da gorde; oraindik zabalik.';
  @override
  String get actionRestore => 'Berrezarri';
  @override
  String get actionEmpty => 'Hutsu';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Ezkutatu barra aldekoa';
  @override
  String get showSidebarTooltip => 'Erakutsi barra aldekoa';
  @override
  String get windowMinimizeTooltip => 'Minimizatu';
  @override
  String get windowMaximizeTooltip => 'Maksimatu';
  @override
  String get windowRestoreTooltip => 'Berrezarri';
  @override
  String get windowCloseTooltip => 'Itxi';
  @override
  String get tabFiles => 'Oharrak';
  @override
  String get tabSearch => 'Bilatu';
  @override
  String get tabSettings => 'Ezarpenak';
  @override
  String get quickNoteTitle => 'Ohar azkarra';
  @override
  String get treeEmpty => 'Oraindik ez dago oharrik';
  @override
  String get railHidePlace => 'Ezkutatu barratik';
  @override
  String get emptyLibraryTitle => 'Oraindik ez dago ezer hemen';
  @override
  String get emptyLibraryBody =>
      'Ohar bakoitza Markdown fitxategi bat da aukeratu duzun karpetan.';
  @override
  String get emptyLibraryWrite => 'Idatzi lehen oharra';
  @override
  String get emptyLibraryWriteHint => 'Eman izena eta hasi idazten';
  @override
  String get emptyLibraryImportFolderHint =>
      'Baita Obsidian-en gordailu bat ere';
  @override
  String get emptyLibraryImportNotion => 'Inportatu Notion-etik';
  @override
  String get emptyLibraryImportNotionHint => 'Esportatutako fitxategitik';
  @override
  String get selectANote => 'Hautatu ohar bat';
  @override
  String get showListTooltip => 'Erakutsi zerrenda';
  @override
  String get editRawTooltip => 'Editatu krudoa';

  @override
  String get sortLastModified => 'Azken aldaketa';

  @override
  String get sortDateCreated => 'Sorrera-data';

  @override
  String get sortSize => 'Tamaina';

  @override
  String get sortAscending => 'Gorantz';

  @override
  String get sortDescending => 'Beherantz';
  @override
  String get viewList => 'Zerrenda';
  @override
  String get viewGrid => 'Sareta';
  @override
  String get viewGroup => 'Ikuspegia';
  @override
  String get folderUpTooltip => 'Gora (Alt+Gora)';
  @override
  String get breadcrumbMoreTooltip => 'Karpeta gehiago';
  @override
  String get libraryCrumb => 'Liburutegia';
  @override
  String folderEmpty(String name) => 'Oraindik ez dago ezer $name(e)an';
  @override
  String get folderEmptyHint =>
      'Sakatu + hemen ohar bat edo karpeta bat sortzeko.';
  @override
  String get newNoteTitle => 'Ohar berria';
  @override
  String get newItemTooltip => 'Berria';
  @override
  String get closeMenuTooltip => 'Itxi';
  @override
  String get shellActionFailed => 'Ezin izan da ekintza amaitu';
  @override
  String get newFolderTitle => 'Karpeta berria';
  @override
  String get newNoteSameFolder => 'Ohar berria karpeta berean';
  @override
  String get newFromTemplateSameFolder => 'Txantiloitik berria karpeta berean';
  @override
  String trashOriginalPath(String path) => 'hemen zegoen: $path';
  @override
  String get trashOriginalRoot => 'liburutegiaren erroan zegoen';
  @override
  String trashItemCount(int count) =>
      count == 1 ? 'elementu 1' : '$count elementu';
  @override
  String get newNoteHere => 'Ohar berria hemen';
  @override
  String get newAudioNoteHere => 'Ahots-ohar berria hemen';
  @override
  String get newSlidesHere => 'Aurkezpen berria hemen';
  @override
  String get newFlashcardsHere => 'Fitxa berriak hemen';
  @override
  String get newFolderHere => 'Karpeta berria hemen';
  @override
  String get newListNoteTitle => 'Ohar zerrenda berria';
  @override
  String get newListNoteDefault => 'Nire zerrenda';
  @override
  String get setAsQuickNote => 'Ezarri ohar azkar gisa';
  @override
  String get currentQuickNote => 'Ohar azkar uneko';
  @override
  String pinnedSectionCount(int count) => 'Txertatua · $count';
  @override
  String get templateFolderTitle => 'Txantiloi-biltegia';
  @override
  String get newFromTemplateTitle => 'Berria txantiloitik';
  @override
  String get newFromTemplateHere => 'Berria txantiloitik hemen';
  @override
  String get templateOpenFailed => 'Ezin izan da txantiloia ireki';
  @override
  String get templateFormTitle => 'Bete txantiloia';
  @override
  String get templateFormBacklink => 'Estekatua hemendik';
  @override
  String get templateFormNoNote => 'Oharrik ez';
  @override
  String get templateFormPickNote => 'Hautatu oharra';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Txantiloi leku-ordainleak';
  @override
  String get templateHelpSubtitle =>
      'Data, izenburua eta bete beharreko gainerako balioak';
  @override
  String get quickNoteSubtitle => 'Ohar azkar fitxak irekitzen duen oharra';
  @override
  String get listFolderSubtitle => 'Eginkizun-zerrenda berriak';
  @override
  String get templateFolderSubtitle => '«Txantiloitik berria»-ren iturria';
  @override
  String get attachmentsFolderSubtitle =>
      'Oharrean txertatutako irudiak eta audioa';
  @override
  String get templateHelpIntro =>
      'Txantiloi bat ohar arruntena da zuloekin. Txantiloi batetik oharra '
      'sortzean testua kopiatzen eta zuloak betetzen dira.';
  @override
  String get templateHelpUnknown =>
      'Niman ez du ezagutzen leku-ordainle bakarrak idatzitako modu '
      'zehatz berezira mantentzen, ortografia akats bat ikusten da '
      'oharrean lerro bat begiratu eta irekitzen denean.';
  @override
  String get templateHelpValuesTitle => 'Balioak';
  @override
  String get templateHelpTitleBody => 'Izena oharra sortzeko.';
  @override
  String get templateHelpDateBody =>
      'Gaur, orain unea. Biak forma bat har dute: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Data eta ordua batera.';
  @override
  String get templateHelpUuidBody =>
      'Identifikadore berria, bakoitzak bere berezia.';
  @override
  String get templateHelpCounterBody =>
      'Izen izendapena zenbatzen duen zenbakia, berrabiarazteetan gordeta: '
      'lehenengo oharra 1 idazten du, hurrengoa 2. Izen berdinak ohar '
      'bakarrean zenbaki bera idazten du; |pad:3-kin konbinatu.';
  @override
  String get templateHelpCursorBody =>
      'Kurtsorea hemendik jartzen du oharra sortzen denean; kurtsorea ez '
      'da idazten. Kurtsore lehenengoa irabazten du, iragazlik gabe, ohar '
      'berriak bakarrik — eta teklatua autofokusarekin irekitzen da.';
  @override
  String get templateHelpDatesTitle => 'Data idazteko';
  @override
  String get templateHelpDatesBody =>
      'Hauek data formatuaren zatien ordez datoz. Bestelako guztia '
      'letrak da, eta zati bakarra ez da letrak ere. Hilabeteko eta '
      'aste egun izenak aplikazioaren hizkuntzaren arabera.';
  @override
  String get templateHelpYear => 'urtea: 2026, 26';
  @override
  String get templateHelpMonth => 'hilabetea: 03, 3, martxo, mar';
  @override
  String get templateHelpDay => 'eguna: 09, 9, astelehen, al';
  @override
  String get templateHelpTime => 'ordu, minutu, segundoen';
  @override
  String get templateHelpWeek => 'ISO astea eta hiruhilekoa: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Iragazkiak';
  @override
  String get templateHelpFiltersBody =>
      'Balioak iragazki batzuekin jarraitu daiteke, ezkerretik eskuinera.';
  @override
  String get templateHelpCaseBody =>
      'Maiuskulak, minuskulak, eta hitz bakoitzaren lehen letra — zu '
      'berdin idatzitako hitza ez da ukitzen.';
  @override
  String get templateHelpSlugBody =>
      'Testuaren esteka-forma, wiki-esteka eraikitzeko.';
  @override
  String get templateHelpPadBody =>
      'Muturrak ebaki; zeroraz bete zabalera batera; alternatiboa erabili '
      'balioa hutsa badu.';
  @override
  String get templateHelpShiftBody =>
      'Data egun, aste, hilabete edo urte batzuetan mugitu — hurrengo '
      'astearen auzia, aurreko hilabeteko fitxategia.';
  @override
  String get templateHelpSnapBody =>
      'Data asteko, hilabeteko edo urteko hasierara edo amaierara jarri.';
  @override
  String get templateHelpAskTitle => 'Zuretzat galdetzeko';
  @override
  String get templateHelpAskBody =>
      'Formularioa erakusten da oharra sortu aurretik, galdera bakoitzeko '
      'eremu bat — eta backlink eremu bat txantiloiak nahi badu. Etiketa '
      'bereko biak galdera bat dira, eta erantzuna dena betetzen du — '
      'biltegia eta fitxarraren izena ere kontuan.';
  @override
  String get templateHelpAskFieldBody =>
      'Idazteko eremua; bigarren ikurburuko aurreko testua dena hasierakoa '
      'da.';
  @override
  String get templateHelpChoiceBody => 'Zerrendako hautapena, komaz bereizita.';
  @override
  String get templateHelpWhereTitle => 'Oharra non geratzen den';
  @override
  String get templateHelpWhereBody =>
      'Hauek ez dira testua: aginduak dira, txantiloiaren frontmatter '
      'propioan niman: bloke batean daude. Blokea abiatzen da eta gero '
      'ezabatzen da, ez da inoiz oharrean ikusten. Balioek leku-ordainleak '
      'izan ditzakete.';
  @override
  String get templateHelpFolderBody =>
      'Oharra sortzen den biltegia, ez dagoenean sortzen da. Ez badu, '
      'oharra zeurengandik geratzen da.';
  @override
  String get templateHelpFilenameBody =>
      'Oharra nola izendatzen den. Izendapen hau esaten duen txantiloiari '
      'ez diot izena galdetzen.';
  @override
  String get templateHelpAppendBody =>
      'Oharra gehitu badu, ohar berria sortzearen ordez. Honek hilabeteko '
      'bitera bat fitxategi bakarra bihurtzen du.';
  @override
  String get templateHelpOpenBody =>
      'Oharra badu zer gertatzen den: erreditorra (lehenespena), '
      'aurrebista, edo ezer — oharra artxibatzen da zeurengandik '
      'geratzen zaie.';
  @override
  String get templateHelpAroundTitle => 'Non datorkio';
  @override
  String get templateHelpParentBody =>
      'Formularioan hautatutako oharra, pantailan iradokitzen da; '
      '[[{{parent}}]] idatzi esteka itzultzeko.';
  @override
  String get templateHelpFolderValueBody => 'Oharra geratu den biltegia.';
  @override
  String get templateHelpProjectBody =>
      'Oharra sortzen den proiektuaren karpeta; hutsik proiektu batetik kanpo.';
  @override
  String get templateHelpClipboardBody =>
      'Ordezkaritik zer dagoen, eta oharra hasi aurreko erreditor '
      'hautapena.';
  @override
  String get templateHelpIncludeTitle => 'Zati baten berri';
  @override
  String get templateHelpIncludeBody =>
      'Txantiloi beste bat txertatzen du, txantiloi hamabira zerrenda '
      'kontrolatu bakoitzak izateko. Txantiloi-biltegian lehenik '
      'bilatzen da, .md kendu daiteke. Bere galderak formulario berean '
      'daude.';
  @override
  String get templateHelpExampleTitle => 'Dena batera';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ ez dago txantiloirik “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” bera barne hartzen du';
  @override
  String includeTooDeep(String path) => '⚠ “$path” asko sakon dago';
  @override
  String get frontmatterTitle => 'Propietateak';
  @override
  String get frontmatterPanelTitle => 'Propietateen panela';
  @override
  String get frontmatterPanelSubtitle =>
      'Oharraren propietateak gainean erakusten ditu. Itxita egoten '
      'da ireki arte.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Propietateen panela iturburu moduan';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Erakutsi iturburu-testuaren gainean ere, frontmatter blokea '
      'lehendik ikusten den lekuan.';

  @override
  String get convertHtmlOnPasteTitle => 'Bihurtu HTMLa itsasterakoan';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Web-orri batetik kopiatutako testua Markdown gisa itsasten da. '
      'Orduan «Itsatsi Markdown gisa» komandoak testu soila itsasten du.';
  @override
  String get smartTypographyTitle => 'Tipografia adimenduna';
  @override
  String get smartTypographySubtitle =>
      'Idaztean, komatxo zuzenak oharraren hizkuntzaren arabera '
      'tipografiko bihurtzen dira, -- marratxo (en), --- marra luze '
      '(em) eta ... elipsi. Inoiz ez kodean, formuletan edo '
      'propietateetan.';
  @override
  String get frontmatterShowRaw => 'YAML gordina';
  @override
  String get frontmatterShowFields => 'Eremuak';
  @override
  String get frontmatterAddField => 'Gehitu propietate bat';
  @override
  String get frontmatterNewField => 'Propietate berria';
  @override
  String get frontmatterEditField => 'Editatu propietatea';
  @override
  String get frontmatterKeyLabel => 'Gakoa';
  @override
  String get frontmatterValueLabel => 'Balioa';
  @override
  String get frontmatterTypeLabel => 'Mota';
  @override
  String get frontmatterListHint => 'Bereizi elementuak komarekin';
  @override
  String get frontmatterRemoveField => 'Kendu propietatea';
  @override
  String get frontmatterNoFields => 'Propietaterik ez';
  @override
  String get frontmatterKeyUnavailable =>
      'Propietate hau badago dagoeneko, eta ezin da hemen editatu.';
  @override
  String get frontmatterTypeText => 'testua';
  @override
  String get frontmatterTypeNumber => 'zenbakia';
  @override
  String get frontmatterTypeDate => 'data';
  @override
  String get frontmatterTypeBoolean => 'boolearra';
  @override
  String get frontmatterTypeList => 'zerrenda';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter ez da irakurri: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      '“$template” frontmatter ez da irakurri, biltegia eta fitxarraren '
      'izena ez zuten ezer egin: $reason';
  @override
  String get templatePickerTitle => 'Hautatu txantiloi bat';
  @override
  String templatePickerEmpty(String folder) =>
      'Oraindik ez dago txantiloirik. Ohar bat $folder/-an jarri eta '
      'txantiloi bihurtuko da.';

  // Tree actions.
  @override
  String get actionPin => 'Txertatu';
  @override
  String get actionUnpin => 'Askatu';
  @override
  String get pinToWidget => 'Festu hasierako widgetean';
  @override
  String get pinnedForWidget =>
      'Festuta: jarri orain Oharraren widgeta hasierako pantailan';
  @override
  String get pinWidgetUnavailable =>
      'Hasierako pantailako widgetak Android-en daude eskuragarri';

  @override
  String get widgetOffTodo =>
      'Egin beharrekoa desaktibatuta dago liburutegi honetan';
  @override
  String get widgetOffStudy => 'Ikasketa desaktibatuta dago liburutegi honetan';
  @override
  String get widgetOffWidgets =>
      'Hasierako pantailako widgetak desaktibatuta daude liburutegi honetan';
  @override
  String get widgetOpenFeatures => 'Ireki eginbideak';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Erakutsi fitxategi-kudeatzailean';
  @override
  String get openInDefaultApp => 'Ireki aplikazio lehenetsian';
  @override
  String get newTab => 'Fitxa berria';
  @override
  String get launcherRecent => 'Azken oharrak';
  @override
  String get openNotesTooltip => 'Ohar irekiak';
  @override
  String get closeTabTooltip => 'Itxi';
  @override
  String get openInNewTab => 'Ireki fitxa berrian';
  @override
  String get splitRight => 'Zatitu eskuinera';
  @override
  String get splitDown => 'Zatitu behera';
  @override
  String get moveToOtherPane => 'Eraman beste panelera';
  @override
  String get openBeside => 'Ireki alboan';
  @override
  String get actionOpen => 'Ireki';
  @override
  String get revealInTree => 'Erakutsi zuhaitzean';
  @override
  String get closeAllNotes => 'Itxi guztiak';
  @override
  String get tabCloseOthers => 'Itxi besteak';
  @override
  String get tabCloseToRight => 'Itxi eskuinekoak';
  @override
  String get copyPathAction => 'Kopiatu bidea';
  @override
  String get copyAsWikilinkAction => 'Kopiatu wiki-esteka gisa';
  @override
  String get sidePanelTooltip => 'Erakutsi edo ezkutatu alboko panela';
  @override
  String get historyAllVersions => 'Bertsio guztiak';
  @override
  String get commandPaletteTitle => 'Komando-paleta';
  @override
  String get goToNoteTitle => 'Joan oharrera';
  @override
  String get paletteGroupNote => 'Oharra';
  @override
  String get paletteGroupEditor => 'Editorea';
  @override
  String get paletteGroupView => 'Ikuspegia';
  @override
  String get paletteGroupLibrary => 'Liburutegia';
  @override
  String get paletteGroupGoTo => 'Joan';
  @override
  String get appMenuTooltip => 'Menua';
  @override
  String get appMenuHelp => 'Laguntza';
  @override
  String get macMenuWindow => 'Leihoa';
  @override
  String get paletteGroupJournal => 'Egunkaria';
  @override
  String get journalToday => 'Gaurko sarrera';
  @override
  String get journalPrevious => 'Aurreko sarrera';
  @override
  String get journalNext => 'Hurrengo sarrera';
  @override
  String get commandNeedJournalEntry => 'Egunkariko sarrera bat ireki behar da';
  @override
  String journalCreateAsk(String day) =>
      'Oraindik ez dago sarrerarik $day egunerako. Sortu?';
  @override
  String journalTemplateMissing(String path) =>
      'Ezin izan da $path egunkari-txantiloia irakurri: sarrera hura gabe '
      'sortu da.';
  @override
  String get journalIntro =>
      'Ohar bat egun bakoitzeko, txantiloi batetik sortua egun hori lehen '
      'aldiz irekitzean. Ezarpen hauek liburutegiarekin bidaiatzen dute.';
  @override
  String get journalFolderTitle => 'Egunkariaren karpeta';
  @override
  String get journalFolderSubtitle => 'Sarrerak nora doazen';
  @override
  String get journalEntryNameTitle => 'Sarreraren izena';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM edo M, DD edo D datarako; / karpeta bat sortzen du; 'komatxo "
      "arteko' testua dagoen bezala geratzen da";
  @override
  String journalEntryNamePreview(String path) => 'Gaurko sarrera: $path';
  @override
  String get journalEntryNameInvalid =>
      'YYYY, hilabete bat (MM edo M) eta egun bat (DD edo D) behar ditu, eta '
      'fitxategi-izen batek eduki ezin duen ezer ez';
  @override
  String get journalTemplateTitle => 'Txantiloia';
  @override
  String get journalTemplateSubtitle => 'Zerekin hasten den sarrera berri bat';
  @override
  String get journalTemplateNone => 'Bat ere ez: data duen izenburua';
  @override
  String get journalDayStartTitle => 'Egun berria ordu honetan hasten da';
  @override
  String get journalDayStartSubtitle =>
      'Berandu? 04:00etan gaua aurreko egunean geratzen da';
  @override
  String get journalRecent => 'Azkenak';
  @override
  String journalStreak(int days) => 'Segida egunetan: $days';
  @override
  String get journalOnThisDay => 'Egun honetan';
  @override
  String get journalWeeklyReview => 'Asteko berrikuspena';
  @override
  String get journalTasksDone => 'Egindako zereginak';
  @override
  String get journalWeekEmpty => 'Ezer ez aste honetan';
  @override
  String get journalNoEntry => 'Ez dago sarrerarik egun honetarako';
  @override
  String get journalOpenEntry => 'Ireki';
  @override
  String get journalNewEntry => 'Egunkariko sarrera berria';
  @override
  String get journalShowCalendar => 'Erakutsi egutegia';
  @override
  String get journalFabToday => 'Egunkariko gaurko sarrera';
  @override
  String get journalEvents => 'Gertaerak';
  @override
  String get journalDayEntry => 'Eguneko sarrera';
  @override
  String get journalDayTasks => 'Eguneko zereginak';
  @override
  String journalWeek(int week) => '$week. astea';
  @override
  String journalDueOn(String day) => 'Epea: $day';
  @override
  String get commandsTitle => 'Komandoak';
  @override
  String get commandsIntro =>
      'Komando-paletak zauden lekuan exekutatu daitezkeen komandoak soilik '
      'eskaintzen ditu. Hemen daude guztiak, eta noiz agertzen den bakoitza.';
  @override
  String get commandsKeysNote =>
      'Hemen ez da ezer aldatzen. Teklak «Teklatu-lasterdarrak» atalean '
      'ezarritakoak dira, eta han egindako aldaketa oro jarraitzen dute.';
  @override
  String get commandsOpenShortcuts =>
      'Aldatu teklak «Teklatu-lasterdarrak» atalean';
  @override
  String get commandsChangeKeyTooltip =>
      'Aldatu «Teklatu-lasterdarrak» atalean';
  @override
  String get commandsSubtitle =>
      'Komando-paletak zer exekuta dezakeen, eta noiz';
  @override
  String get keyboardShortcutsSubtitle => 'Aldatu komando bakoitzaren teklak';
  @override
  String get commandNeedNone => 'Beti erabilgarri';
  @override
  String get commandNeedOpenNote => 'Ohar ireki bat behar du';
  @override
  String get commandNeedTextNote => 'Testu-ohar ireki bat behar du';
  @override
  String get commandNeedProseNote => 'Prosa-ohar bat behar du';
  @override
  String get commandNeedWideWindow => 'Leiho zabalean soilik';
  @override
  String get commandNeedDesktop => 'Mahaigainean soilik';
  @override
  String get commandNeedNotInZen => 'Ez Zen moduan';
  @override
  String get commandNeedZenRoom => 'Mahaigaina, ohar bat fitxa batean irekita';
  @override
  String get commandNeedPreview => 'Aurrebista aktibatuta, testu-ohar batean';
  @override
  String get commandNeedTwoEditors => 'Bi editoreak gaituta';
  @override
  String get searchBoxLabel => 'Bilatu edo exekutatu';
  @override
  String get searchCloseTooltip => 'Itxi bilaketa';
  @override
  String get paletteAll => 'Denak';
  @override
  String get paletteShowAllBeside => 'Erakutsi emaitza guztiak alboan';
  @override
  String get paletteShowAll => 'Erakutsi emaitza guztiak';
  @override
  String paletteNewNote(String text) => 'Ohar berria «$text»';
  @override
  String get paletteFilterFooter => 'tab iragazteko';
  @override
  String get paletteHint => 'Bilatu oharrak, zereginak eta komandoak';
  @override
  String get paletteNoResults => 'Ez dago bat datorrenik';
  @override
  String get paletteCommands => 'Komandoak';
  @override
  String get paletteNotes => 'Oharrak';
  @override
  String get paletteFooter => '↑↓ mugitzeko · ↵ erabiltzeko · esc ixteko';
  @override
  String get paletteFooterTouch =>
      'Ukitu erabiltzeko · iltzeak goian mantentzen du';
  @override
  String get palettePinned => 'Ainguratuta';
  @override
  String get palettePin => 'Ainguratu';
  @override
  String get paletteUnpin => 'Askatu';
  @override
  String get palettePinFooter => 'alt+P ainguratzeko';
  @override
  String get spellCheckScanning => 'Oharra egiaztatzen…';
  @override
  String get spellCheckAgain => 'Egiaztatu berriro';
  @override
  String spellCheckCapped(int count) =>
      'Lehen ${count}ak ageri dira: zuzendu batzuk eta egiaztatu berriro '
      'gainerakoak ikusteko';
  @override
  String get dropHint =>
      'Askatu Markdown fitxategiak irekitzeko, edo karpeta bat inportatzeko';
  @override
  String get dropNothing =>
      'Mahaigainak ez du fitxategirik eman arrastatze horretan.';
  @override
  String get importFolderAction => 'Inportatu';
  @override
  String get notionImportTitle => 'Inportatu Notion esportazioa';
  @override
  String get notionImportFailed => 'Ezin izan da Notion esportazioa inportatu';
  @override
  String get icsImportTitle => 'Inportatu gertaerak .ics fitxategi batetik';
  @override
  String get icsExportTitle => 'Esportatu gertaerak .ics fitxategi gisa';
  @override
  String icsImported(int count) => 'Inportatutako gertaerak: $count';
  @override
  String icsDuplicates(int count) => 'Egutegian badaude: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Egunez egun idatzitako gertaera errepikariak: $events, $lines gertaera '
      'gisa';
  @override
  String icsUnsupported(int count) =>
      'Lehen egunean soilik gordetako gertaera errepikariak: $count';
  @override
  String icsSkipped(int count) => 'Kanpoan utzita: $count';
  @override
  String get icsImportFailed => 'Ezin izan da fitxategi hori inportatu';
  @override
  String icsExported(int count) => 'Esportatutako gertaerak: $count';
  @override
  String get icsExportAll => 'Gertaera guztiak';
  @override
  String get icsExportRange => 'Aukeratu tartea…';
  @override
  String get icsExportQuestion => 'Zein gertaera esportatu nahi dituzu?';
  @override
  String dropRejected(String names) =>
      'Hemen Markdown fitxategiak, EPUB liburuak eta karpetak soilik '
      'irekitzen dira: $names';
  @override
  String importFolderTitle(String name) => '«$name» inportatu?';
  @override
  String importFolderBody(int count) =>
      'Bere Markdown fitxategiak ($count) liburutegiko karpeta berri batera '
      'kopiatzen dira. Askatutako karpeta dagoen bezala geratzen da.';
  @override
  String importFolderDone(String folder) => '$folder karpetara inportatua';
  @override
  String importFolderEmpty(String name) =>
      'Ez dago Markdown fitxategirik $name karpetan';
  @override
  String get importFolderSettingsTitle => 'Inportatu karpeta bat';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Bere Markdown fitxategiak ($notes) kopiatzen dira eta web orriak '
      '($pages) ohar bihurtzen dira, liburutegiko karpeta berri batean. '
      'Jatorrizko karpeta dagoen bezala geratzen da.';
  @override
  String get importFolderTooLarge => 'Karpeta hau handiegia da inportatzeko';
  @override
  String get importFolderFailed => 'Ezin izan da karpeta inportatu';
  @override
  String get importFolderReading => 'Karpeta irakurtzen…';
  @override
  String importFolderSkipped(String folder, int count) =>
      '$folder karpetara inportatua (alde batera utzitako fitxategiak: $count)';
  @override
  String get epubConvertCommand => 'Bihurtu EPUB Markdown-era…';
  @override
  String get epubConvertSettingsTitle => 'Bihurtu EPUB bat Markdown-era';
  @override
  String get epubConvertReading => 'Liburua irakurtzen…';
  @override
  String get convertPerChapter => 'Ohar bat kapituluko';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Oharrak: $notes · karpetak: $folders';
  @override
  String get convertOneNote => 'Ohar bakarra';
  @override
  String get convertOneNoteDetail => 'Liburu osoa ohar bakar batean';
  @override
  String get convertInto => 'Hona';
  @override
  String get convertTargetNote => 'Markdown oharra';
  @override
  String get convertStart => 'Bihurtu';
  @override
  String convertProgress(int done, int total) => 'Idazten: $done / $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Hona bihurtua: $made (oharrak: $notes, irudiak: $pictures)';
  @override
  String get epubConvertProtected =>
      'Liburu hau babestuta dago (DRM): ezin da bere testua bihurtu';
  @override
  String epubConvertNotABook(String name) =>
      '«$name» ez da EPUB irakurgarri bat';
  @override
  String get epubConvertTooLarge => 'Liburu hau handiegia da bihurtzeko';
  @override
  String get addBookToLibrary => 'Gehitu bibliotekara';
  @override
  String addBookFailed(String name) => 'Ezin izan da $name bibliotekara gehitu';
  @override
  String get convertChapterName => '{n}. kapitulua';
  @override
  String get convertOpening => 'Hasierako orriak';
  @override
  String get convertContents => 'Aurkibidea';
  @override
  String get epubConvertPickTitle => 'Aukeratu bihurtzeko EPUB bat';
  @override
  String get htmlConvertCommand => 'Bihurtu HTML Markdown formatura…';
  @override
  String get htmlConvertSettingsTitle =>
      'Bihurtu HTML fitxategi bat Markdown formatura';
  @override
  String get htmlConvertPickTitle => 'Aukeratu bihurtzeko HTML fitxategi bat';
  @override
  String get htmlConvertReading => 'Orrialdea irakurtzen…';
  @override
  String htmlConvertMany(int count) => 'HTML fitxategiak: $count';
  @override
  String htmlConvertUnreadable(String name) => '«$name» ezin izan da irakurri';
  @override
  String get htmlConvertTooLarge => 'Orri hau handiegia da bihurtzeko';
  @override
  String get htmlConvertCharset => 'Orri honen testu-kodeketa ez da onartzen';
  @override
  String get htmlDropTitle => 'Zer egin jaregindako HTMLarekin?';
  @override
  String get htmlDropConvertDetail => 'Egin orriaren ohar bat, irudiekin';
  @override
  String get htmlDropAttach => 'Erantsi';
  @override
  String get htmlDropAttachDetail =>
      'Gorde fitxategia irekitako oharrarekin, dagoen bezala';
  @override
  String get htmlDropBoth => 'Erantsi eta bihurtu';
  @override
  String get htmlDropBothDetail =>
      'Gorde fitxategia irekitako oharrarekin eta egin orriaren ohar bat';
  @override
  String get htmlDropNeedsNote =>
      'Erantsi ahal izateko, liburutegian ohar bat irekita egon behar da';
  @override
  String get openFileTitle => 'Ireki fitxategia';
  @override
  String get outsideFileNote =>
      'Liburutegitik kanpo: dagoen tokian gordetzen da, indexatu gabe, '
      'historiarik gabe, estekak ez dira jarraitzen';
  @override
  String get typewriterOn => 'Aktibatu idazmakina modua';
  @override
  String get typewriterOff => 'Desaktibatu idazmakina modua';
  @override
  String get typewriterTitle => 'Idazmakina modua';
  @override
  String get formatNoteTitle => 'Markdown txukundu';
  @override
  String get formatNoteDone => 'Oharra txukundu da.';
  @override
  String get exportTitle => 'Esportatu';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Aplikaziotik kanpora';
  @override
  String get exportDestinationOutsideDetail =>
      'Zuk aukeratutako lekuan gordetzen da, sistemaren '
      'elkarrizketa-koadroarekin';
  @override
  String get exportDestinationLibrary => 'Bibliotekara';
  @override
  String get exportDestinationLibraryDetail =>
      'Biblioteka honen karpeta batean idazten da';
  @override
  String exportDestinationWhat(String format, String name) =>
      '“$name” $format gisa esportatu';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Esportatu';
  @override
  String get pdfPaperTitle => 'PDFaren papera';
  @override
  String get pdfPaperSubtitle =>
      'PDF esportatu bat inprimatzen den orria, liburutegi guztietarako';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Hona esportatu: $place';
  @override
  String exportFailed(Object error) => 'Esportazioak huts egin du: $error';
  @override
  String get exportSelectionName => 'Hautapena';
  @override
  String get exportLibraryTitle => 'Esportatu liburutegia…';
  @override
  String get exportNoteTitle => 'Esportatu oharra…';
  @override
  String get exportNoteOpenOne => 'Ireki ohar bat esportatzeko';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Metadaturik gabeko liburua';
  @override
  String get exportEpubNoIndex =>
      'Karpeta honek ez du index.md-rik erroan. Liburuak karpetaren '
      'izena izango du, eta ez autore, azal edo sailik.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md-k ez du frontmatter-ik. Liburuak karpetaren izena '
      'izango du, eta ez autore, azal edo sailik.';
  @override
  String get exportAnyway => 'Esportatu hala ere';
  @override
  String get exportPdfPicture =>
      'PDFa orrialdeen irudia da; instalatu nabigatzailea testua hautatzeko.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF motorrak huts egin du ($reason): oharra irudi gisa '
      'marraztu da.';

  @override
  String get exportPdfNoEngineTitle => 'PDF irudi gisa';

  @override
  String get exportPdfNoEngine =>
      'Ez da nabigatzailerik aurkitu ordenagailu honetan. Oharra '
      'orrien irudi gisa marrazten da: testua ezin da hautatu edo '
      'bilatu, eta ohar luzeak denbora gehiago behar du.';
  @override
  String get lintFixAll => 'Zuzendu dena';
  @override
  String get lintTooLong => 'Ohar hau luzeegia da hemen egiaztatzeko.';
  @override
  String get formatNoteAlreadyTidy => 'Oharra txukun zegoen jada.';
  @override
  String get lintRulesTitle => 'Markdown arauak';
  @override
  String get lintRulesSubtitle =>
      'Zer zuzentzen duen: zerrendetako lerro hutsak, zeregin-laukiak, '
      'markaren ondoko tarteak eta kode-blokeak.';
  @override
  String get lintRulesReset => 'Lehenetsitakoak leheneratu';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Guztiak $all' : '$on / $all';
  @override
  String get lintRuleTightLists => 'Zerrenda trinkoak';
  @override
  String get lintRuleTaskMarker => 'Zeregin-laukiak';
  @override
  String get lintRuleListSpacing => 'Zerrenden tarteak';
  @override
  String get lintRuleClosingFence => 'Kode-blokearen itxiera';
  @override
  String get lintRuleFenceLanguage => 'Kode-blokearen hizkuntza';
  @override
  String get lintRuleJoinWrappedItems =>
      'Lerro anitzeko zerrenda-elementuak batu';
  @override
  String get lintRuleJoinParagraphLines => 'Lerro anitzeko paragrafoak batu';
  @override
  String get lintRuleSplitParagraphLines => 'Lerroak paragrafotan banandu';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Lerro-jauzi behartuak paragrafo bihurtu';
  @override
  String get tidyOnCloseTitle => 'Markdown txukundu ixtean';
  @override
  String get tidyOnCloseSubtitle =>
      'Editatu duzun ohar bat ixten duzunean, haren Markdown-a txukundu '
      'egiten da, «Markdown txukundu» komandoarekin bezala. 4 MB baino '
      'handiagoak diren oharrak dauden bezala geratzen dira.';
  @override
  String get typewriterSubtitle =>
      'Idazten ari zaren lerroa editorearen erdian mantentzen da';
  @override
  String get zenMode => 'Zen modua';
  @override
  String get zoomIn => 'Handiagotu';
  @override
  String get zoomOut => 'Txikiagotu';
  @override
  String get zoomReset => 'Berrezarri zooma';
  @override
  String get zenModeEnter => 'Sartu zen moduan';
  @override
  String get zenModeLeave => 'Irten zen modutik';
  @override
  String get keySpace => 'Zuriunea';
  @override
  String get keyEnter => 'Sartu';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Atzera';
  @override
  String get keyDelete => 'Ezabatu';
  @override
  String get keyArrowUp => 'Gora';
  @override
  String get keyArrowDown => 'Behera';
  @override
  String get keyArrowLeft => 'Ezkerrera';
  @override
  String get keyArrowRight => 'Eskuinera';
  @override
  String get keyHome => 'Hasiera';
  @override
  String get keyEnd => 'Amaiera';
  @override
  String get keyPageUp => 'Orri gora';
  @override
  String get keyPageDown => 'Orri behera';
  @override
  String get keyInsert => 'Txertatu';
  @override
  String get shortcutNone => 'Lasterbiderik ez';
  @override
  String get shortcutRestoreDefaults => 'Berrezarri lehenetsiak';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Lasterbide guztiak Nimanek dakartzan bezala jarri?';
  @override
  String get shortcutRevert => 'Itzuli lehenetsira';
  @override
  String get shortcutClear => 'Kendu lasterbidea';
  @override
  String get shortcutCapturePrompt =>
      'Sakatu teklak. Esc eta Tab ere hartzen dira: irten Utzi botoiarekin.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Gehitu Ctrl, Alt edo Meta: tekla bakarra idazteko da.';
  @override
  String get shortcutMove => 'Mugitu';
  @override
  String get shortcutUseAnyway => 'Erabili hala ere';
  @override
  String get shortcutUndo => 'Desegin';
  @override
  String get shortcutRedo => 'Berregin';
  @override
  String shortcutCaptureTitle(String command) => 'Teklak: $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys dagoeneko $other-ena da. Hona mugitu? $other lasterbiderik gabe '
      'geratuko da.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys ere $what da testu-eremuetan eta editorean. Han zure komandoak '
      'hartuko du.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys ere $what da testu-eremuetan eta editorean. Han kurtsorearen '
      'tekla honek hartuko du.';
  @override
  String get openFileMissing => 'Ohar honen fitxategia ez dago diskoan';
  @override
  String get openFileFailed => 'Ezin izan da ohar hau Nimanetik kanpo ireki';
  @override
  String get attachmentUnreadable => 'Ezin izan da fitxategi hau erakutsi.';
  @override
  String get attachmentMissing => 'Fitxategi hau ez dago diskoan.';
  @override
  String get attachmentOpenFailed =>
      'Ezin izan da fitxategi hau Nimanetik kanpo ireki.';
  @override
  String get pictureEditAction => 'Biratu eta moztu';
  @override
  String get pictureRotateLeft => 'Biratu ezkerrera';
  @override
  String get pictureRotateRight => 'Biratu eskuinera';
  @override
  String get pictureSaveCopy => 'Gorde kopia gisa';
  @override
  String get pictureReplace => 'Ordeztu jatorrizkoa';
  @override
  String pictureSaved(String name) => '$name gisa gorde da';
  @override
  String get pictureReplaced =>
      'Ordezkatu da. Irudi zaharra zakarrontzian dago.';
  @override
  String get pictureEditFailed => 'Ezin izan da irudia gorde.';
  @override
  String get copyPlaceLink => 'Kopiatu toki honetarako esteka';
  @override
  String get placeLinkCopied => 'Esteka kopiatu da';
  @override
  String pdfPageLabel(String name, int page) => '$name, $page. or.';
  @override
  String get annotationsFolderTitle => 'Oharpenen karpeta';
  @override
  String get annotationsFolderSubtitle =>
      'PDF edo liburu bat oharpentzen duten oharrak';
  @override
  String get captureFolderTitle => 'Web-gordeketen karpeta';
  @override
  String get captureFolderSubtitle =>
      'Ohar berri gisa gordetako web-orriak eta aipuak';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Esportazio-karpeta';
  @override
  String get exportOpensInSubtitle =>
      'Esportazio baten gordetze-leihoa non irekitzen den';
  @override
  String get exportOpensInSystem => 'Sistemak irekitzen duen tokian';
  @override
  String get exportOpensInLibrary => 'Biblioteka honen karpeta';
  @override
  String get annotationNoteSuffix => 'Oharpena';
  @override
  String get annotateAction => 'Oharpena egin';
  @override
  String get annotationCommentHint => 'Zure iruzkina';
  @override
  String get annotationSaved => 'Oharpena gorde da';
  @override
  String get annotationOpenNote => 'Ireki oharra';
  @override
  String get annotationFailed => 'Ezin izan da oharpena gorde';

  @override
  String get bookmarks => 'Laster-markak';

  @override
  String get bookmark => 'Laster-marka';

  @override
  String get bookmarkAdd => 'Jarri laster-marka hemen';

  @override
  String get bookmarkRemove => 'Kendu laster-marka';

  @override
  String get bookmarkRemoved => 'Laster-marka kendu da';

  @override
  String get bookmarkFailed => 'Ezin izan da laster-marka gorde';

  @override
  String get bookmarkNeedsLibrary =>
      'Gehitu liburutegira laster-markak gordetzeko.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Irakurri ezkutuko moduan';

  @override
  String get incognitoStop => 'Desaktibatu ezkutuko modua';

  @override
  String get incognitoOn => 'Ezkutuko modua: irakurketa-puntua ez da gordetzen';

  @override
  String get incognitoTurnOff => 'Desaktibatu';

  @override
  String get incognitoAsk =>
      'Gordetako puntura itzuli edo hemendik jarraitu? Jarraituz gero, hau '
      'izango da gordetako puntua.';

  @override
  String get incognitoGoBack => 'Itzuli gordetako puntura';

  @override
  String get incognitoGoOn => 'Jarraitu hemendik';

  @override
  String get bookmarksFilter => 'Iragazi laster-markak';

  @override
  String get bookmarksEmpty =>
      'Oraindik ez dago laster-markarik. Laster-markaren botoiak irakurtzen '
      'ari zaren lekua gordetzen du.';

  @override
  String get bookmarkRename => 'Aldatu laster-markaren izena';

  @override
  String get movedToTrash => 'Zakarrontzira mugitua';
  @override
  String get movedMessage => 'Mugituta';
  @override
  String treeMarkedCount(int count) => 'Hautatuta: $count';
  @override
  String get holidaysTitle => 'Jaiak';
  @override
  String get holidaysShownTitle => 'Jaietako apaingarriak';
  @override
  String get holidaysShownSubtitle =>
      'Marrazki bat hasieran jai egunetan, inoiz ez oharretan';
  @override
  String get holidaysMotionTitle => 'Animazioa';
  @override
  String get holidaysMotionSubtitle =>
      'Egunean behin, hiru segundo baino gutxiago';
  @override
  String get holidaysDaysTitle => 'Egunak';
  @override
  String get holidaysDaysSubtitle =>
      'Hasieran zure hizkuntzakoak, banan-banan aukeratzeko';
  @override
  String holidaysDaysValue(int on, int all) => '$all(e)tik $on';
  @override
  String get holidaysForEveryone => 'Guztientzat';
  @override
  String get holidaysForLanguage => 'Zure hizkuntzarako';
  @override
  String get holidaysOthers => 'Besteak';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Urteberria',
    Holiday.valentine => 'San Valentin',
    Holiday.easter => 'Pazkoa',
    Holiday.bookDay => 'Liburuaren Eguna',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Gabonak',
    Holiday.epiphany => 'Errege Eguna',
    Holiday.lunarNewYear => 'Ilargi Urte Berria',
    Holiday.carnival => 'Inauteriak',
    Holiday.firstMarch => 'Martxoaren lehena (Mărțișor)',
    Holiday.midsummer => 'Uda erdia',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'San Nikolas',
  };
  @override
  String get treeBoxesTitle => 'Laukitxoak beti ikusgai';
  @override
  String get treeBoxesSubtitle =>
      'Fitxategi-zerrendako errenkada bakoitzaren amaierako laukitxoak klik '
      'batez markatzen du; ohar bat irekitzeak markak mantentzen ditu. '
      'Ordenagailuan soilik.';
  @override
  String get selectRowAction => 'Hautatu';
  @override
  String get selectAllInFolderAction => 'Hautatu karpetako fitxategi guztiak';
  @override
  String get deselectInFolderAction => 'Deshautatu karpetako fitxategiak';
  @override
  String get selectionCloseTooltip => 'Deshautatu dena';
  @override
  String get deletedMessage => 'Ezabatua';
  @override
  String deleteForeverConfirm(String name) => '$name betirako ezabatuko da';

  @override
  String deleteNotesToo(int count) =>
      'Ezabatu harekin lotutako oharrak ere ($count)';

  @override
  String get deleteFileOnly => 'Ezabatu fitxategia bakarrik';
  @override
  String get chooseDestination => 'Hautatu helmuga';
  @override
  String get libraryRoot => 'Bibliotekararen erraizea';
  @override
  String moveTitle(String name) => 'Mugitu $name';
  @override
  String headingLevelLabel(int level) => 'Izenburua $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Oraindik ez dago ohar azkarrik. Ohar bat hautatu, edo berria '
      'sortu — ohar azkarrak hemen irekitzen da.';
  @override
  String get quickNoteChooseAction => 'Hautatu ohar bat…';
  @override
  String get quickNoteCreateAction => 'Sortu ohar berria…';
  @override
  String get quickNoteNewTitle => 'Ohar azkar berria';
  @override
  String get quickNotePickerTitle => 'Hautatu ohar azkarrak';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Karpeta berria';
  @override
  String get folderPickerEmpty => 'Oraindik ez dago karpetarik';
  @override
  String get folderPickerFilter => 'Iragazi karpetak';
  @override
  String get listFolderTitle => 'Zerrenda-biltegia';
  @override
  String get attachmentsFolderTitle => 'Eranskinen biltegia';

  // Trash (M1).
  @override
  String get trashEmpty => 'Zakarrontzia hutsik dago';
  @override
  String get trashFilterHint => 'Iragazi izenez';
  @override
  String get trashNoMatches => 'Ez dago emaitzarik';
  @override
  String get trashEmptyAction => 'Hustu zakarrontzia';
  @override
  String get trashEmptyConfirm =>
      'Honek zakarrontziko guztia betirako ezabatuko du, Niman ez zuen '
      'bertan jarriko elementuak ere.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name betirako ezabatuko da (ez dago berrezarriketa)';
  @override
  String get trashDeletePermanently => 'Ezabatu betirako';
  @override
  String get trashActionFailed =>
      'Ezin izan da oharra berreskuratu edo ezabatu';
  @override
  String get trashEmptyFailed => 'Ezin izan da zakarrontzia hustu';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Ireki ohar Markdownen karpeta bat biblioteka gisa';
  @override
  String get openLibraryExisting => 'Ireki dagoena';
  @override
  String get openLibraryCreate => 'Sortu berria';
  @override
  String get openLibraryCreateTitle => 'Sortu biblioteka berria';
  @override
  String get openLibraryFolderName => 'Biltegiko izena';
  @override
  String get openLibraryChooseFolder => 'Hautatu bibliotekaren karpeta';
  @override
  String get openLibraryNoneInDocuments =>
      'Oraindik ez dago liburutegirik hemen: sortu bat.';
  @override
  String get openLibraryChooseParent => 'Hautatu karpeta non sortuko den';
  @override
  String get openLibraryUnsupported =>
      'Karpeta hau ez da onartzen. Hautatu gailuaren gordailuko '
      'biltegia.';
  @override
  String get indexingTitle => 'Indexatzen…';
  @override
  String get indexingPartial =>
      'Oraindik indexatzen ari da: emaitzak osatu gabe egon daitezke.';
  @override
  String indexingCount(int done, int total) => '$total oharretako $done';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Zure bibliotekak';
  @override
  String get libraryUnreachable => 'Ezin da iritsi';
  @override
  String get libraryOpenedToday => 'Gaur irekita';
  @override
  String get libraryOpenedYesterday => 'Atzo irekita';
  @override
  String libraryOpenedDaysAgo(int days) => '$days egunetan itzulita irekita';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Irekita ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Orain zabalik';
  @override
  String get switchLibraryTitle => 'Aldatu biblioteka';
  @override
  String get libraryForget => 'Ahaztu';
  @override
  String libraryForgetTitle(String name) => '“$name” ahaztu?';
  @override
  String get libraryForgetExplained =>
      'Zerrenda honetatik desagertuko da. Karpeta, oharrak eta '
      'bibliotekararen ezarpenak ez dira ukitzen, berriro irekitzean '
      'itzuliko da.';

  @override
  String get libraryForgetOpenExplained =>
      'Biblioteka hau orain irekita dago: lehenengo itxi egiten da eta gero '
      'zerrendatik ateratzen da. Karpeta, oharrak eta barruko bibliotekaren '
      'ezarpenak ez dira ukitzen, eta berriro irekitzean itzuli egiten da.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Eman fitxategi sarbidea';
  @override
  String get storageAccessNeeded =>
      'Niman ez du zure oharrik irakurri gabe “fitxategi guztietara '
      'sarbidea”. Eman sarbidea biblioteka bat irekitzeko.';
  @override
  String get storageAccessExplained =>
      'Niman zure ohar arruntak irakurtzen du fitxategian, beraz '
      'Android-ek fitxategi guztietara sarbidea eman behar dio. Ezer ez da '
      'igotzen, eta zure hautatutako biblioteka-biltegia bakarrik '
      'irakurtzen da.';
  @override
  String folderAccessDenied(Object error) =>
      'Sistemak ez du karpetarako sarbiderik eman: $error';
  @override
  String folderPickFailed(Object error) =>
      'Ezin izan da karpeta bat hautatu: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliotekararen bidea';
  @override
  String get reindexTitle => 'Berrindekatu orain';
  @override
  String get reindexDone => 'Berrindekatzea amaituta';
  @override
  String get reindexFailed => 'Ezin izan da biblioteka berriro irakurri';
  @override
  String get closeLibraryTitle => 'Itxi biblioteka';
  @override
  String get exportLogTitle => 'Esportatu arazte-erregistroa';
  @override
  String get exportLogSubtitle =>
      'Gordetu erregistratutako gertaerak hautatutako fitxategi batean';
  @override
  String get exportLogEmpty => 'Arazte-erregistroaren buffer hutsik dago';
  @override
  String get quickNoteUnset => 'Oraindik ez da ezarrita';
  @override
  String exportLogDone(Object target) =>
      'Arazte-erregistroa $target-ra esportatua';
  @override
  String exportLogFailed(Object error) => 'Esportazioak huts egin du: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      '“$term”-en hitz osoko emaitzazko emaitzarik ez da aurkitu';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '$occurrences “$term”-en ohar $notes ordezkatua';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped ohar zabalik ez zuen kontuan hartu)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '“$term”-en hitz osoko emaitzazko emaitzarik ez da '
      '${only == null ? 'aurkitu' : '$only-n aurkitu'}';
  @override
  String get replaceScopeWholeLibrary => 'biblioteka osoa';
  @override
  String replaceScopeNote(String note) => '$note fitxategian';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? '1 oharrean' : '$count oharretan';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 oharra ezin izan da idatzi)'
      : ' ($count ohar ezin izan dira idatzi)';

  // About (issue #80).
  @override
  String get versionTitle => 'Bertsioa';
  @override
  String get changelogTitle => 'Aldaketen erregistroa';
  @override
  String get changelogEmpty => 'Ez dago aldaketa-sarerik';
  @override
  String get changelogProjectsNotice =>
      'Proiektuak garapen bizian daude: haien funtzionamendua oraindik alda '
      'daiteke hurrengo eguneratzeetan.';

  @override
  String changelogWhatsNew(String version) => 'Berria $version bertsioan';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historia';
  @override
  String get noteMenuTooltip => 'Oharraren ekintzak';
  @override
  String get historyCurrentVersion => 'Uneko bertsioa';
  @override
  String get historyCurrentSubtitle => 'Oharra orain dagoen bezala';
  @override
  String get historyToday => 'Gaur';
  @override
  String get historyYesterday => 'Atzo';
  @override
  String get historyReasonSession => 'editatu aurretik';
  @override
  String get historyReasonInterval => 'editatzean';
  @override
  String get historyReasonRestore => 'berrezarri aurretik';
  @override
  String get historyReasonSync => 'sinkronizatu aurretik';
  @override
  String get historyReasonReplace => 'ordezkatu aurretik';
  @override
  String get historyReasonExternal => 'Nimanetik kanpo aldatua';
  @override
  String get historyReasonUnknown => 'berreskuratua';
  @override
  String get historySyncBase => 'sinkronizazio-oinarria';
  @override
  String get historyEmpty =>
      'Oraindik ez dago bertsiorik. Niman-ek bat gordetzen du oharra '
      'editatzen hasten zarenean, eta gero, gehienez, bat minutu gutxiro '
      'idazten duzun bitartean.';
  @override
  String historyKept(int kept, int limit) => '$kept/$limit bertsio gordeta';
  @override
  String get historyBaseKept =>
      'Sinkronizazio-oinarria mugaz gain ere gordetzen da.';
  @override
  String get historyOff =>
      'Historia desaktibatuta dago biblioteka honetan '
      '(Ezarpenak, Zakarrontzia eta kronologia).';
  @override
  String get historyKeepAction => 'Gorde bertsio hau…';
  @override
  String get historyKeepTitle => 'Gorde bertsioa izen honekin';
  @override
  String historyKeptDone(String name) => '"$name" izenez gorde da';
  @override
  String get historyReasonKept => 'eskuz gordeta';
  @override
  String get historyKeptRelease => 'Utzi gordetzeari';
  @override
  String get historyCompareTooltip => 'Konparatu bi bertsio';
  @override
  String get historyCompareAction => 'Konparatu';
  @override
  String get historyComparePick => 'Aukeratu konparatzeko bi bertsio';
  @override
  String get historyCompareVersionsSubtitle =>
      'Zer aldatu den bertsio zaharretik berrira';
  @override
  String get historyLoadFailed => 'Ezin izan da historia irakurri';
  @override
  String get historyCompareSubtitle => 'Uneko bertsioarekin alderatuta';
  @override
  String get historyTabChanges => 'Aldaketak';
  @override
  String get historyTabVersion => 'Bertsioa';
  @override
  String get historyNoChanges => 'Uneko bertsioaren testu bera.';
  @override
  String get historyRestoreAction => 'Berrezarri bertsio hau';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Berrezarri bertsio hau ($when)?';
  @override
  String get historyRestoreConfirmBody =>
      'Uneko testua historian gordetzen da lehenik, beraz beti itzul '
      'zaitezke atzera.';
  @override
  String get historyRestoreConfirm => 'Berrezarri';
  @override
  String historyRestored(String when) => 'Bertsioa ($when) berrezarri da';
  @override
  String get historyRestoreFailed => 'Ezin izan da bertsioa berrezarri';
  @override
  String get actionUndo => 'Desegin';
  @override
  String diffLineRange(int start, int end) => 'Lerroak $start–$end';
  @override
  String diffLineSingle(int line) => 'Lerroa $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? 'lerro 1 aldatu gabe' : '$count lerro aldatu gabe';
  @override
  String get historyTakeHunk => 'Berrezarri hemen';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Berrezarri aldaketa 1' : 'Berrezarri $count aldaketa';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Aukeratutako aldaketak bertsio honen testura itzultzen dira. Oharra '
      'dagoen moduan bertsio gisa gordetzen da lehenik, beraz desegin '
      'dezakezu.';
  @override
  String get historyNoteChangedReloaded =>
      'Oharra aldatu egin da hemen zeunden bitartean — konparazioa eguneratu '
      'da.';
  @override
  String get historyVersionsTitle => 'Gorde beharreko bertsioak';
  @override
  String get historyVersionsSubtitle => 'Ohar bakoitzeko';
  @override
  String historyVersionsValue(int count) =>
      count == 0 ? 'Bat ere ez' : '$count';
  @override
  String get historyIntervalTitle => 'Bertsio berrien arteko tarte txikiena';
  @override
  String get historyIntervalSubtitle =>
      'Idazten duzun bitartean; ohar bat editatzen hastean beti gordetzen '
      'da bat';
  @override
  String get historyIntervalOff => 'Ez da bertsiorik gordetzen';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkripzioa';
  @override
  String get transcriptionModelTitle => 'Eredua';
  @override
  String get transcriptionModelNone => 'Bat ere ez';
  @override
  String get transcriptionLanguageTitle => 'Hizkuntza';
  @override
  String get transcriptionLanguageSubtitle =>
      'Grabazioetan hitz egiten den hizkuntza. Zehaztea automatikoki '
      'hautematea baino zehatzagoa da.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Aplikazioaren berdina ($language)';
  @override
  String get transcriptionLanguageDetect => 'Hauteman automatikoki';
  @override
  String get transcriptionModelsTitle => 'Transkripzio-ereduak';
  @override
  String transcriptionModelsUsed(String size) => '$size erabilita';
  @override
  String get transcriptionModelsInstalled => 'Deskargatuak';
  @override
  String get transcriptionModelsDownloading => 'Deskargatzen';
  @override
  String get transcriptionModelsAvailable => 'Erabilgarri';
  @override
  String get transcriptionModelsFooter =>
      'Ereduak gailu honetako aplikazioaren biltegian geratzen dira. Ez dira '
      'liburutegira kopiatzen, ezta sinkronizatzen ere.';
  @override
  String get transcriptionModelDefault => 'Lehenetsia';
  @override
  String get transcriptionModelSlow => 'Motela';
  @override
  String get transcriptionModelHintTiny => 'Azkarrena, zehaztasun txikienekoa';
  @override
  String get transcriptionModelHintBase =>
      'Abiaduraren eta zehaztasunaren arteko oreka ona';
  @override
  String get transcriptionModelHintSmall => 'Zehatzagoa, 3× inguru motelagoa';
  @override
  String get transcriptionModelHintMedium => 'Oso zehatza, motela telefonoan';
  @override
  String get transcriptionModelHintLarge => 'Zehatzena, memoria asko behar du';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      '$model eredua ezabatu?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      '$size askatuko dira. Eredua geroago berriro deskarga dezakezu.';
  @override
  String get downloadFailed =>
      'Ezin izan da deskargatu. Egiaztatu konexioa eta saiatu berriro.';
  @override
  String get actionRetry => 'Saiatu berriro';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Konexioa galdu da, berriro saiatzen…';
  @override
  String downloadPaused(String progress) => 'Pausatuta: $progress';
  @override
  String get actionResume => 'Jarraitu';
  @override
  String get audioTranscribe => 'Transkribatu';
  @override
  String get audioTrim => 'Moztu';
  @override
  String get audioTrimWavOnly => 'WAV klipak bakarrik moztu daitezke';
  @override
  String get audioTrimFailed => 'Ezin izan da klipa moztu.';
  @override
  String get audioTrimReplaced =>
      'Ordezkatu da. Klip zaharra zakarrontzian dago.';
  @override
  String get audioTranscriptNote => 'Gorde transkripzioa ohar gisa';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name badago jada. Ordeztu?';
  @override
  String get audioTranscriptNoteFailed => 'Ezin izan da oharra gorde.';
  @override
  String get audioTranscribeUnsupported =>
      'WAV grabazioak soilik gailu honetan';
  @override
  String get transcriptionQueued => 'Ilaran';
  @override
  String get transcriptionPreparing => 'Audioa prestatzen…';
  @override
  String transcriptionRunning(int percent) => 'Transkribatzen… % $percent';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '$model deskargatzen · % $percent';
  @override
  String get transcriptionSaved => 'Transkripzioa deskribapenari gehitu zaio';
  @override
  String get transcriptionNoSpeech =>
      'Ez da hizketarik hauteman grabazio honetan';
  @override
  String get transcriptionFailed => 'Ezin izan da transkribatu';
  @override
  String get transcriptionPickModelTitle => 'Aukeratu eredu bat';
  @override
  String get transcriptionPickModelBody =>
      'Transkripzioa gailu honetan egiten da eta grabazioa ez da inoiz '
      'igotzen. Eredua behin bakarrik deskargatzen da.';
  @override
  String get transcriptionPickModelAction => 'Deskargatu eta transkribatu';
  @override
  String get transcriptionModelRecommended => 'Gomendatua';
  @override
  String get transcriptionExistingTitle => 'Grabazio honek badu deskribapena';
  @override
  String get transcriptionExistingBody =>
      'Transkripzioarekin ordeztu, edo transkripzioa azpian gehitu?';
  @override
  String get transcriptionAppend => 'Gehitu azpian';
  @override
  String get transcriptionReplace => 'Ordeztu';
  @override
  String get settingsSectionSync => 'Sinkronizazioa';
  @override
  String get syncNotConfigured => 'Ez dago konfiguratuta biblioteka honetarako';
  @override
  String get syncNeverSynced => 'Inoiz ez da sinkronizatu';
  @override
  String syncLastSynced(String when) => 'Sinkronizatuta: $when';
  @override
  String get syncRunning => 'Sinkronizatzen…';
  @override
  String syncScreenSubtitle(String library) => '$library biblioteka';
  @override
  String get syncUrlLabel => 'Karpetaren helbidea';
  @override
  String get syncUrlRequired => 'Sartu zerbitzariaren helbidea';
  @override
  String get syncUrlHint =>
      'Karpetak existitu behar du. Kopiatu helbidea zerbitzariak '
      'erakusten duen bezala.';
  @override
  String get syncBackendWebdav => 'WebDAV zerbitzaria';
  @override
  String get syncBackendFolder => 'Karpeta lokala';
  @override
  String get syncFolderLabel => 'Karpeta';
  @override
  String get syncFolderChoose => 'Aukeratu karpeta…';
  @override
  String get syncFolderHint =>
      'Gailu honetako karpeta bat, beste tresna batek sinkronizatuta '
      'mantentzen duena — Syncthing, Dropbox, OneDrive, Google Drive. '
      'Liburutegia zerbitzari batekin bezala sinkronizatzen da harekin.';
  @override
  String get syncFolderRequired => 'Aukeratu lehenik karpeta bat';
  @override
  String get syncHttpWarning =>
      'Zifratu gabeko konexioa: ondo dago VPN baten bidez edo '
      'sare lokalean.';
  @override
  String get syncUserLabel => 'Erabiltzailea';
  @override
  String get syncUserHint =>
      'Utzi hutsik zerbitzariak kredentzialik eskatzen ez badu.';
  @override
  String get syncPasswordLabel => 'Pasahitza';
  @override
  String get syncPasswordHint =>
      'Gailu honen giltzatakoan gordetzen da, inoiz ez '
      'bibliotekako fitxategietan.';
  @override
  String get syncPasswordKeepHint =>
      'Utzi hutsik gordetako pasahitza mantentzeko.';
  @override
  String get syncShowPassword => 'Erakutsi pasahitza';
  @override
  String get syncHidePassword => 'Ezkutatu pasahitza';
  @override
  String get syncTestAction => 'Probatu konexioa';
  @override
  String get syncTesting => 'Probatzen…';
  @override
  String get syncRetargetWarning =>
      'Beste helbide edo erabiltzaile batekin, hurrengo '
      'sinkronizazioa lehen sinkronizazio gisa hasiko da berriro.';
  @override
  String get syncTestOk => 'Konexioak funtzionatzen du';
  @override
  String get syncModeFull => 'Modu osoa';
  @override
  String get syncModeCompatible => 'Modu bateragarria';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Irakurri, idatzi eta ezabatu';
  @override
  String get syncCapEtags => 'Fitxategien hatz-markak (ETag)';
  @override
  String get syncCapNoEtags => 'Fitxategien hatz-markarik ez (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Tamaina eta data alderatzen ditut; zalantzarik badago, '
      'berriro deskargatzen dut';
  @override
  String get syncCapGuarded => 'Idazketa babestuak';
  @override
  String get syncCapUnguarded => 'Babesik gabeko idazketak';
  @override
  String get syncCapUnguardedDetail =>
      'Zerbitzariko fitxategia egiaztatzen dut idatzi baino lehen';
  @override
  String get syncCapMove => 'Izena aldatzen du berriro igo gabe';
  @override
  String get syncCapNoMove => 'Ez da izenik aldatzen zerbitzarian';
  @override
  String get syncCapNoMoveDetail =>
      'Izen-aldaketa bat ezabatze eta igoera berri bihurtzen da';
  @override
  String get syncCompatibleNote =>
      'Modu bateragarrian sinkronizazioak berdin funtzionatzen '
      'du, eskaera batzuk gehiagorekin.';
  @override
  String get syncTestInvalidUrl => 'Helbidea ez da baliozkoa';
  @override
  String get syncTestInvalidUrlHint =>
      'Idatzi http:// edo https:// helbide bat, erabiltzailerik '
      'eta pasahitzik gabe.';
  @override
  String get syncTestOffline => 'Ezin da zerbitzarira iritsi';
  @override
  String get syncTestOfflineHint =>
      'VPNa aktibatuta dago? 10.x edo 192.168.x helbide batek '
      'sare beretik bakarrik funtzionatzen du.';
  @override
  String get syncTestAuth => 'Erabiltzailea edo pasahitza baztertu da';
  @override
  String get syncTestAuthHint => 'Egiaztatu, eta probatu berriro.';
  @override
  String get syncTestNotFound => 'Karpeta ez da existitzen';
  @override
  String get syncTestNotFoundHint => 'Sortu zerbitzarian edo zuzendu helbidea.';
  @override
  String get syncTestUnsupported => 'Ez da WebDAV karpeta bat';
  @override
  String get syncTestUnsupportedHint =>
      'Zerbitzariak erantzuten du, baina ez WebDAV gisa.';
  @override
  String get syncTestFailed => 'Probak ez du funtzionatu';
  @override
  String get syncSaveFailed =>
      'Ezarpenak ez dira gorde: pasahitza ezin izan da hemen gorde.';
  @override
  String get syncTestCertificate => 'Ziurtagiria ez da fidagarria';
  @override
  String get syncTestCertificateHint =>
      'Ezin da ziurtagiria egiaztatu. Fida zaitez hura soilik zerbitzariak '
      'erakusten duen aztarnarekin bat badator.';
  @override
  String get syncCertTrustTitle => 'Ziurtagiri honetan fidatu?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Ezin da $host zerbitzariaren ziurtagiria egiaztatu.\n\nSHA-256 '
      'aztarna:\n$fingerprint\n\nFida zaitez hura soilik espero duzun '
      'ziurtagiria bada. Niman-ek ziurtagiri hau bakarrik onartzen du '
      'helmuga honetarako, eta beste bat ere ez.';
  @override
  String get syncCertTrustAction => 'Fidatu ziurtagiri honetan';
  @override
  String get syncCertTrustedTitle => 'Ziurtagiria fidagarria';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Ahaztu ziurtagiri hau?';
  @override
  String get syncCertForgetBody =>
      'Helmuga hau berriro probatzen da gailuaren ziurtagiri-biltegiaren '
      'aurka, eta norberak sinatutako ziurtagiria beste behin baieztatu '
      'beharko da. Beste ezer ez da aldatzen.';
  @override
  String get syncCertForgetAction => 'Ahaztu';
  @override
  String get syncNowAction => 'Sinkronizatu orain';
  @override
  String get syncSectionServer => 'Zerbitzaria';
  @override
  String get syncServerRow => 'Helbidea, erabiltzailea eta pasahitza';
  @override
  String get syncRetestTitle => 'Probatu zerbitzaria berriro';
  @override
  String syncProbedAgo(String when) => 'Azken proba: $when';
  @override
  String get syncDisconnectTitle => 'Deskonektatu biblioteka hau';
  @override
  String get syncDisconnectSubtitle =>
      'Fitxategiak hemen eta zerbitzarian geratzen dira';
  @override
  String get syncDisconnectConfirmTitle => 'Sinkronizazioa deskonektatu?';
  @override
  String get syncDisconnectConfirmBody =>
      'Biblioteka hau ez da gehiago sinkronizatuko gailu '
      'honetan. Ez da fitxategirik ezabatzen, ez hemen ez '
      'zerbitzarian. Berriro konektatzen baduzu, lehen '
      'sinkronizazioa hasieratik hasiko da.';
  @override
  String get syncDisconnectConfirm => 'Deskonektatu';
  @override
  String get syncFirstTitle => 'Lehen sinkronizazioa';
  @override
  String get syncFirstIntro =>
      'Biblioteka zerbitzariko karpetarekin alderatu dut:';
  @override
  String get syncFirstUpload => 'Igotzeko';
  @override
  String get syncFirstDownload => 'Deskargatzeko';
  @override
  String get syncFirstBoth => 'Bi aldeetan';
  @override
  String get syncFirstBothHint =>
      'Berdinak: transferentziarik ez. Desberdinak: ebazteko';
  @override
  String get syncFirstNoDelete =>
      'Lehen sinkronizazioak ez du ezer ezabatzen, ez hemen ez '
      'zerbitzarian.';
  @override
  String get syncStartAction => 'Hasi';
  @override
  String syncMassTrashTitle(int count) =>
      '$count fitxategi zaborrontzara mugitu?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Sinkronizatutako $total fitxategietatik $count falta dira '
      'zerbitzarian. Normalean helbide okerra, muntatu gabeko '
      'NAS diskoa edo nahi gabe hustutako karpeta bat esan nahi '
      'du.';
  @override
  String get syncMassTrashHint =>
      'Beste gailu batean benetan ezabatu badituzu, berretsi: '
      'hemen zaborrontzara joango dira.';
  @override
  String get syncMassTrashConfirm => 'Mugitu zaborrontzara';
  @override
  String syncMassDeleteTitle(int count) =>
      '$count fitxategi zerbitzaritik ezabatu?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Sinkronizatutako $total fitxategietatik $count falta dira '
      'hemen. Zuk ezabatu ez badituzu, utzi eta egiaztatu '
      'bibliotekaren karpeta.';
  @override
  String get syncMassDeleteConfirm => 'Ezabatu zerbitzaritik';
  @override
  String get syncStageConnecting => 'Zerbitzarira konektatzen…';
  @override
  String get syncStageComparing => 'Zerbitzariarekin alderatzen…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sinkronizatzen · $done / $total';
  @override
  String get syncStatusWarnings => 'Abisuekin sinkronizatuta';
  @override
  String syncConflictsHeader(int count) =>
      'Hemen eta zerbitzarian aldatuak · $count';
  @override
  String get syncConflictHint => 'Bi bertsioetako bat ere ez da ukitu';
  @override
  String get syncResolveAction => 'Ebatzi';
  @override
  String syncFailuresHeader(int count) => 'Sinkronizatu gabeak · $count';
  @override
  String get syncFailuresHint => 'Hurrengo sinkronizazioan saiatuko da berriro';
  @override
  String get syncAbortAuth => 'Zerbitzariak pasahitza baztertu du';
  @override
  String get syncAbortMissingPassword => 'Ez dago pasahitzik gordeta';
  @override
  String get syncAbortOffline => 'Ezin da zerbitzarira iritsi';
  @override
  String get syncAbortRemoteMissing => 'Zerbitzariko karpeta ez dago jada';
  @override
  String get syncAbortUnsupported =>
      'Zerbitzariak ez du jada WebDAV gisa funtzionatzen';
  @override
  String get syncAbortFailed => 'Sinkronizazioak ez du funtzionatu';
  @override
  String get syncAbortNotConfirmed => 'Sinkronizazioa bertan behera utzi da';
  @override
  String get syncAbortNothingTouched =>
      'Ez da fitxategirik ukitu. Zure aldaketak hemen geratzen '
      'dira hurrengo sinkronizazio arrakastatsura arte.';
  @override
  String syncLastSuccess(String when) =>
      'Azken sinkronizazio arrakastatsua: $when';
  @override
  String get syncNoSuccessYet =>
      'Oraindik ez da sinkronizazio arrakastatsurik egon';
  @override
  String get syncUpdatePasswordAction => 'Eguneratu pasahitza';
  @override
  String get syncRetryAction => 'Saiatu berriro';
  @override
  String get syncOpenSettingsAction => 'Ezarpenak';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sinkronizatuta · beste nonbait ezabatutako fitxategi 1 '
            'zaborrontzan dago'
      : 'Sinkronizatuta · beste nonbait ezabatutako $count '
            'fitxategi zaborrontzan daude';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sinkronizatuta · gatazka 1 ebazteko'
      : 'Sinkronizatuta · $count gatazka ebazteko';
  @override
  String get syncShowAction => 'Erakutsi';
  @override
  String get syncConflictTitle => 'Ebatzi gatazka';
  @override
  String get syncConflictBinary =>
      'Ez da testu-fitxategi bat: aukeratu zein kopia gorde.';
  @override
  String get syncConflictKeepNote =>
      'Gordetzen ez duzun kopia oharraren historian geratzen da.';
  @override
  String get syncKeepLocal => 'Gorde gailu honetakoa';
  @override
  String get syncKeepRemote => 'Gorde zerbitzarikoa';
  @override
  String get syncConflictLoadFailed => 'Ezin izan dira bi bertsioak irakurri';
  @override
  String get syncResolveFailed => 'Ezin izan da gatazka ebatzi';
  @override
  String get syncResolved => 'Gatazka ebatzita';
  @override
  String get syncConflictMoved =>
      'Bertsioetako bat aldatu da bitartean: gatazka berriro irakurri da, '
      'aukeratu berriro.';
  @override
  String get syncSectionWhen => 'Noiz sinkronizatu';
  @override
  String get syncAutoTitle => 'Automatikoki';
  @override
  String get syncAutoSubtitle => 'Aldaketen ondoren, irekitzean eta tarteka';
  @override
  String get syncIntervalTitle => 'Zerbitzaria egiaztatzeko maiztasuna';
  @override
  String get syncIntervalSubtitle =>
      'Aplikazioa irekita dagoen bitartean bakarrik';
  @override
  String get syncIntervalDialogBody =>
      'Beste gailu batzuetan egindako aldaketak ikusteko, aplikazioa irekita '
      'dagoen bitartean. “Inoiz ez” aukerarekin, aldaketen ondoren eta '
      'irekitzean bakarrik.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? 'minutu 1' : '$count minutu';
  @override
  String get syncIntervalNever => 'Inoiz ez';
  @override
  String get syncWifiOnlyTitle => 'Wi-Fi bidez bakarrik';
  @override
  String get syncWifiOnlySubtitle =>
      'Datu mugikorrekin, sinkronizatu eskuz bakarrik';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? 'aldaketa 1 zain' : '$count aldaketa zain';
  @override
  String syncRetryIn(String wait) => '$wait barru berriro saiatuko da';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Wi-Fi zain';
  @override
  String get syncWaitingForNetwork => 'Konexioaren zain';
  @override
  String get syncMobileDataHint =>
      '“Sinkronizatu orain” aukerak datu mugikorrak erabiltzen ditu hala ere.';
  @override
  String get syncQueueKeptHint =>
      'Aldaketak hemen geratzen dira, aplikazioa ixten baduzu ere, eta berez '
      'bidaltzen dira zerbitzariak erantzuten duenean.';
  @override
  String get syncAutoPaused => 'Sinkronizazio automatikoa pausatuta';
  @override
  String get syncPausedAuthHint =>
      'Pasahitza eguneratzean edo eskuz sinkronizatzean berriro abiatuko da.';
  @override
  String get syncPausedServerHint =>
      'Helbidea zuzentzean edo eskuz sinkronizatzean berriro abiatuko da.';
  @override
  String get syncPausedConfirmHint =>
      '“Sinkronizatu orain” aukerak zer kenduko litzatekeen erakusten du eta '
      'aurretik galdetzen du.';
  @override
  String get syncNeedsConfirmation => 'Zure berrespenaren zain';
  @override
  String get syncMergeIntro =>
      'Gainjartzen ez diren aldaketak jada batuta daude; gainjartzen direnetan '
      'aukeratu zer gorde.';
  @override
  String get syncMergeClean =>
      'Bi bertsioak berez batzen dira: ez da ezer gainjartzen.';
  @override
  String get syncMergeNoBase =>
      'Ez dago bateratzeko bertsio komunik: bi kopiak desberdinak diren leku '
      'bakoitzean zuk aukeratzen duzu.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Gainjartzea $index / $total';
  @override
  String get syncMergeFromLocal => 'Gailu honetakoa';
  @override
  String get syncMergeFromRemote => 'Zerbitzarikoa';
  @override
  String get syncMergeRemovedLines => 'Kendutako lerroak';
  @override
  String get syncMergeAbsentLines => 'Ez dago kopia honetan';
  @override
  String get syncMergeKeepLocal => 'Nireak';
  @override
  String get syncMergeKeepRemote => 'Zerbitzarikoak';
  @override
  String get syncMergeKeepBoth => 'Biak';
  @override
  String get syncMergeSave => 'Gorde bateratzea';
  @override
  String get syncMergeKeepWhole => 'Edo gorde kopia oso bat';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Saltatu';
  @override
  String get welcomeNext => 'Hurrengoa';
  @override
  String get welcomeBack => 'Atzera';
  @override
  String get welcomeStart => 'Hasi idazten';
  @override
  String get welcomeClose => 'Itxi';
  @override
  String get welcomeNotesTitle => 'Zure oharrak fitxategiak dira';
  @override
  String get welcomeNotesBody =>
      'Ohar bat .md fitxategi bat da, zuk aukeratutako karpetetan. '
      'Konturik ez eta gure formaturik ez: zureak dira Niman gabe ere, '
      'eta zure zerbitzariarekin sinkronizatzen dira.';
  @override
  String get welcomeModesTitle => 'Idatzi nahi duzun bezala';
  @override
  String get welcomeModesBody =>
      'Ikusi oharra formatuarekin idazten duzun bitartean, edo idatzi '
      'haren Markdowna. [[ idatzita beste ohar bat estekatzen duzu; '
      'formulak eta diagramak berez marrazten dira.';
  @override
  String get welcomeKindsTitle => 'Ohar bat gehiago izan daiteke';
  @override
  String get welcomeKindsBody =>
      'Erosketa-zerrenda bat, taula bat, fitxa sorta bat, aurkezpen bat. '
      'Ikusteko modua aldatzen da: fitxategiak ohar izaten jarraitzen du.';
  @override
  String get welcomeWorkTitle => 'Ekin lan handi bati';
  @override
  String get welcomeWorkBody =>
      'Proiektu batek eleberri bat, ikastaro bat, tesi bat edo software '
      'bat biltzen du. Arbel zuri batean oharrak eta irudiak jartzen '
      'dituzu, eta geziekin lotzen dituzu.';
  @override
  String get welcomeReadTitle => 'Irakurri eta ikasi';
  @override
  String get welcomeReadBody =>
      'PDFak, liburuak eta komikiak utzi zenituen lekuan irekitzen dira. '
      'Nabarmentzen duzuna ohar batera doa, eta errepasatzeko fitxa '
      'bihur daiteke.';
  @override
  String get welcomeDaysTitle => 'Jarraitu zure egunen haria';
  @override
  String get welcomeDaysBody =>
      'Epeak eta gogorarazpenak dituzten zereginak, egunean ohar bat '
      'egunkarian, gertaerak egutegian. Hasierak gaur behar duzuna '
      'biltzen du.';
  @override
  String get welcomeQuestionTitle => 'Idatzi duzu inoiz Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Honek aplikazioa nola abiarazten den baino ez du '
      'erabakitzen. Edozein editore piztu edo itzal dezakezu '
      'Ezarpenak → Erredaktorea atalean, nahi duzunean.';
  @override
  String get welcomeAnswerNone => 'Inoiz ez';
  @override
  String get welcomeAnswerNoneHint =>
      'Zuzenean editorea, eta Markdown iturburua ez da eskaintzen '
      'piztu arte.';
  @override
  String get welcomeAnswerSome => 'Pixka bat';
  @override
  String get welcomeAnswerSomeHint =>
      'Zuzenean editoreak oharrak irekitzen ditu; Markdown '
      'iturburua etengailu batera dago.';
  @override
  String get welcomeAnswerFluent => 'Etengabe';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown iturburua, aplikazioa datorren bezala.';
  @override
  String get welcomeTourOffer => 'Erakutsi aplikazioa';
  @override
  String get welcomeTourOfferNote =>
      'Bira zure lehen biblioteka irekita dagoenean hasten da, eta '
      'benetako kontroletara seinalatzen du.';
  @override
  String get welcomeDeckCommand => 'Zer daki Nimanek';
  @override
  String get welcomeTourCommand => 'Egin bira';
  @override
  String get tourDone => 'Eginda';
  @override
  String get tourOfferTitle => 'Erakutsiko dizut?';
  @override
  String get tourOfferBody =>
      'Aplikazioan zehar hainbat urrats, benetako kontroletara '
      'seinalatuz. Edozein urratsean geldi zaitezke eta geroago '
      'komando paletatik jarrai dezakezu.';
  @override
  String get tourOfferYes => 'Erakutsi';
  @override
  String get tourOfferNo => 'Orain ez';
  @override
  String get tourTreeTitle => 'Zure biblioteka';
  @override
  String get tourTreeBody =>
      'Hau zuk aukeratutako karpeta da, karpetaz karpeta. Nimanetik '
      'kanpo fitxategi bati egiten diozun guztia hemen agertzen da '
      'iristen den unean.';
  @override
  String get tourCreateTitle => 'Sortu ohar bat';
  @override
  String get tourCreateBody =>
      'Oharrak, zerrendak, ahots oharrak, txantiloiak, karpetak eta ohar '
      'azkarra hemen hasten dira denak.';
  @override
  String get tourNoteTitle => 'Ohar bat aldiko';
  @override
  String get tourNoteBody =>
      'Oharra pantailan; irekitakoak gainean fitxetan geratzen '
      'dira, eta bigarren panel bat alboan ireki daiteke leiho '
      'zabal batean.';
  @override
  String get tourModesTitle => 'Idazteko hiru modu';
  @override
  String get tourModesBody =>
      'Idatzi Markdown iturburua, idatzi irakurtzen den bezala, edo '
      'irakurri — etengailu hau oharrez ohar da, eta bibliotekaren '
      'ezarpenak erabakitzen du zer irekitzen den.';
  @override
  String get tourToolbarTitle => 'Tresna barra';
  @override
  String get tourToolbarBody =>
      'Formatuak zauden lerroan, eta ekintza berak eskuineko '
      'klikarekin. Nimanek irakurtzen duen eraikuntza bakoitza '
      'tranpa-orrian dago.';
  @override
  String get tourCheatsheetTitle => 'Eraikuntza bakoitza, alboan idatzita';
  @override
  String get tourCheatsheetBody =>
      'Hau tranpa-orria da. Adibide bakoitza kopia daiteke, eta '
      'Txertatu irekita duzun oharrean jartzen du.';
  @override
  String get tourCheatsheetOpen => 'Ireki';
  @override
  String get tourDockTitle => 'Egitura, etiketak, historia';
  @override
  String get tourDockBody =>
      'Oharraren egitura, bere etiketak eta iraganeko bertsioak, '
      'alboan. Telefonoan oharraren menuak hiru berak irekitzen '
      'ditu.';
  @override
  String get tourLibraryTitle => 'Bibliotekaren menua';
  @override
  String get tourLibraryBody =>
      'Zure bibliotekaren izena barraren hasieran agertzen da. Bere '
      'menuak beste biblioteka bat irekitzen du, sinkronizazioa erakusten '
      'du, karpeta bat inportatzen du eta hau ixten du.';
  @override
  String get tourPlacesBody =>
      'Hasiera, Oharrak, Egin beharrekoa, Egunkaria, Liburuak, Ikasketa, '
      'Proiektuak eta Estatistikak, bakoitza bere izenarekin. Eskuineko '
      'klikak bat irekitzen du bere menua: ireki zure oharren alboan, '
      'edo ezkutatu barratik.';
  @override
  String get tourBarBody =>
      'Gehien erabiltzen dituzun lau lekuak; Ezarpenak → Nabigazioa '
      'atalak aukeratzen ditu. Gainerakoak Gehiago atalean daude.';
  @override
  String get tourColumnTitle => 'Zutabe bat leku bakoitzarentzat';
  @override
  String get tourColumnBody =>
      'Oharren alboan, leku bakoitzak bere zutabea du: Oharren zuhaitza, '
      'Egin beharrekoaren ikuspegiak, Egunkariaren hilabetea, Liburuen '
      'apalak, Ikasketaren sortak. Zauden lekua sakatzeak erakutsi edo '
      'ezkutatu egiten du.';
  @override
  String get tourSearchBody =>
      'Oharrak, zereginak, aginduak eta ezarpenak bilaketa bakar batean: '
      'idatzi horietako batera jauzi egiteko edo exekutatzeko.';
  @override
  String get tourCreatePhoneBody =>
      '+ botoiak Berria orria irekitzen du: ohar bat, zeregin bat, '
      'gertaera bat, gaurko egunkari sarrera eta gainerakoa. Sakatuta '
      'mantenduz, lekuak egiteko duena egiten du.';
  @override
  String get tourMoreBody =>
      'Barrak uzten dituen lekuak, gero liburutegia — aldatu, '
      'sinkronizazioa, inportatu, zakarrontzia — eta Ezarpenak.';
  @override
  String get tourNotePhoneBody =>
      'Pantailako oharra. Ireki dituzun oharrak irekita geratzen dira: '
      'bere barrako zenbakiak zerrenda irekitzen du.';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Markatu habiaratutako laukiak';
  @override
  String get cascadeChecklistSubtitle =>
      'Lauki bat markatzean hark azpian habiaratutakoak ere '
      'markatzen ditu. Marka kentzean dauden bezala uzten ditu.';
  @override
  String get linkPreviewTitle => 'Estekak aurreikusi';
  @override
  String get linkPreviewSubtitle =>
      'Pasatu sagua irakurketako esteka baten gainetik, edo mantendu Ctrl '
      '(⌘ Mac-en) editoreko baten gainean, bideratzen duen oharra txartel '
      'txiki batean ikusteko. Ukipen-pantailan, mantendu sakatuta '
      'irakurketako esteka bat.';
  @override
  String get linkPreviewOpen => 'Ireki';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Berregin indizea';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Hau esan nahi zenuen: $fix?';
  @override
  String get templateHintNoFix =>
      'Ez da zuzenketarik eskaintzen — testua idatzita dagoen bezala uzten da.';
  @override
  String get templateHintFixAction => 'Zuzendu';
  @override
  String get templateHintDismissAction => 'Baztertu';
  @override
  String templateProblems(int count) => '$count arazo txantiloi honetan';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Izenburuak: $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokeak: $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Izenburuak liburutegi osoan';
  @override
  String get wikilinkBlocksEverywhere => 'Blokeak liburutegi osoan';
  @override
  String wikilinkPlacesIn(String named) => 'Kokapenak: $named';
  @override
  String get wikilinkThisNote => 'ohar hau';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ez dago izenbururik “$query” izenarekin.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ez dago blokerik “$query” bilaketarekin bat datorrenik.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ez dago oharrik “$query” izenarekin.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Ez dago «$query»-rekin bat datorren fitxategirik.';
  @override
  String get wikilinkNoHeading => 'ohar honek ez du izen hori duen izenbururik';
  @override
  String get wikilinkNoBlock => 'ohar honek ez du id hori duen blokerik';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'liburutegiko ohar batek ere ez du horrelako izenburuik';
  @override
  String get wikilinkNoBlockAnywhere =>
      'liburutegiko ohar batek ere ez du id hori duen blokerik';
  @override
  String get wikilinkNoNote =>
      'liburutegian ez dago izen edo alias hori duen ezer';
  @override
  String wikilinkAlias(String alias) => 'aliasa: $alias';
  @override
  String get wikilinkBookNote =>
      'Orrialdea ez da zerrenda batetik aukeratzen: idatzi bere zenbakia.';
  @override
  String get wikilinkFooterMove => 'mugitu';
  @override
  String get wikilinkFooterOr => 'edo';
  @override
  String get wikilinkFooterInsert => 'txertatu';
  @override
  String get wikilinkFooterClose => 'itxi';
  @override
  String get suggesterPageHint => 'idatzi zenbaki bat';
  @override
  String get suggesterChapterHint => 'izendatu liburuko fitxategi bat';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'ireki eta itxi gabeko giltzak: leku-ordain hau ez du ezerk ixten';
  @override
  String get templateProblemEmptyPlaceholder =>
      'leku-ordain hutsa: ez dago izenik giltzen artean';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'leku-ordain ezezaguna “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” aukerak ez du etiketarik: ez du ezer galdetzen, eta '
      'leku-ordaina '
      'bere horretan geratzen da';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” aukerak ez du izenik: ez du ezer zenbatzen, eta leku-ordaina '
      'bere horretan geratzen da';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” aukerak ez du iragazkirik onartzen: kurtsorea ez da jartzen, '
      'eta '
      'leku-ordaina bere horretan geratzen da';
  @override
  String get templateProblemUnclosedQuote =>
      'data-formatuan komatxo bat itxi gabe: ondorengo guztia testu arrunta da';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'data-token ezezaguna “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'iragazki hutsa: ez dago izenik “|” ondoren';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” datak mugitzen ditu: $formats bakarrik onartzen dute '
      'mugimendua, eta beste iragazki guztien aurretik soilik';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” ez da data-mugimendua: mugimendua zenbaki bat eta unitate bat '
      'da, “+7d” edo “-1w” bezala';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” $units unitatera doitzen da, ez “$unit” unitatera';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” zabalerarako zenbaki bat behar du, eta “$argument” ez da '
      'zenbaki bat';
  @override
  String templateProblemUnknownFilter(String name) =>
      'iragazki ezezaguna “$name”';
  @override
  String get diagramTitle => 'Diagrama';

  @override
  String get fullScreen => 'Pantaila osoa';
  @override
  String get commandInsertDiagram => 'Txertatu diagrama…';

  @override
  String get toolbarDiagram => 'Diagrama';

  @override
  String diagramAllKinds(int count) => '$count motak guztiak';

  @override
  String get diagramCommonKinds => 'Mota arruntak';

  @override
  String diagramOpensBuilder(String kind) => '$kind, sortzailea irekitzen du';

  @override
  String diagramInsertsStarter(String kind) =>
      '$kind, oinarrizko eredua txertatzen du';

  @override
  String get diagramKindFlowchart => 'Fluxu-diagrama';

  @override
  String get diagramHintFlowchart => 'Urratsak eta aukerak';

  @override
  String get diagramKindSequence => 'Sekuentzia';

  @override
  String get diagramHintSequence => 'Mezuak ordenan';

  @override
  String get diagramKindPie => 'Sektore-diagrama';

  @override
  String get diagramHintPie => 'Osoaren zatiak';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Zereginak datetan';

  @override
  String get diagramKindMindMap => 'Mapa mentala';

  @override
  String get diagramHintMindMap => 'Ideiak erro baten inguruan';

  @override
  String get diagramKindTimeline => 'Denbora-lerroa';

  @override
  String get diagramHintTimeline => 'Gertaerak ordenan';

  @override
  String get diagramKindClass => 'Klase-diagrama';

  @override
  String get diagramHintClass => 'Motak eta erlazioak';

  @override
  String get diagramKindState => 'Egoera-diagrama';

  @override
  String get diagramHintState => 'Egoerak eta aldaketak';

  @override
  String get diagramKindEr => 'Entitate-erlazioa';

  @override
  String get diagramHintEr => 'Entitateak eta erlazioak';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Pertsonak eta sistemak';

  @override
  String get diagramKindRequirement => 'Eskakizunak';

  @override
  String get diagramHintRequirement => 'Beharrak eta erantzunak';

  @override
  String get diagramKindJourney => 'Erabiltzaile-bidaia';

  @override
  String get diagramHintJourney => 'Zeregin baten nondik norakoa';

  @override
  String get diagramKindGitGraph => 'Git grafoa';

  @override
  String get diagramHintGitGraph => 'Adarrak eta commit-ak';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Txartelak zutabeetan';

  @override
  String get diagramKindQuadrant => 'Koadrantea';

  @override
  String get diagramHintQuadrant => 'Puntuak bi ardatzetan';

  @override
  String get diagramKindXyChart => 'XY grafikoa';

  @override
  String get diagramHintXyChart => 'Barrak eta lerroak';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Nodoen arteko fluxuak';

  @override
  String get diagramKindBlock => 'Bloke-diagrama';

  @override
  String get diagramHintBlock => 'Blokeak sareta batean';

  @override
  String get diagramKindPacket => 'Paketea';

  @override
  String get diagramHintPacket => 'Eremuak bitka';

  @override
  String get diagramKindRadar => 'Radarra';

  @override
  String get diagramHintRadar => 'Kurbak ardatzen gainean';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Zuhaitza eremu gisa';

  @override
  String get diagramKindArchitecture => 'Arkitektura';

  @override
  String get diagramHintArchitecture => 'Zerbitzuak eta loturak';

  @override
  String get commandExpandSelection => 'Zabaldu hautapena';

  @override
  String get commandShrinkSelection => 'Murriztu hautapena';

  @override
  String get commandGoToHeading => 'Joan izenburura';

  @override
  String get commandGoToLine => 'Joan lerrora';

  @override
  String get commandNextHeading => 'Hurrengo izenburua';

  @override
  String get commandPreviousHeading => 'Aurreko izenburua';

  @override
  String get commandToggleFold => 'Txandakatu tolestura';

  @override
  String get commandFoldAll => 'Tolestu dena';

  @override
  String get commandUnfoldAll => 'Zabaldu dena';

  @override
  String goToLineHint(int line, int lines) =>
      'Lerroa: $line / $lines. Idatzi lerro-zenbaki bat, edo lerroa:zutabea.';

  @override
  String get commandInsertTemplate => 'Txertatu txantiloia';
  @override
  String get commandInsertColumns => 'Txertatu zutabeak';

  @override
  String get commandInsertEisenhower => 'Txertatu Eisenhower matrizea';

  @override
  String get eisenhowerMatrix => 'Eisenhower matrizea';

  @override
  String get commandInsertMindMap => 'Txertatu mapa mentala';

  @override
  String get commandConvertListToMindMap => 'Bihurtu zerrenda mapa mental';
  @override
  String get commandMoveLineUp => 'Eraman lerroa gora';
  @override
  String get commandMoveLineDown => 'Eraman lerroa behera';
  @override
  String get commandDuplicateLineUp => 'Bikoiztu lerroa gorantz';
  @override
  String get commandDuplicateLineDown => 'Bikoiztu lerroa beherantz';
  @override
  String get commandDeleteLine => 'Ezabatu lerroa';
  @override
  String get commandInsertLineBelow => 'Txertatu lerroa azpian';
  @override
  String get commandInsertLineAbove => 'Txertatu lerroa gainean';
  @override
  String get commandSelectLine => 'Hautatu lerroa';

  @override
  String get commandFormatTable => 'Formatu taula';
  @override
  String get commandGoToMatchingBracket => 'Joan parekatutako parentesira';
  @override
  String get commandToggleComment => 'Txandakatu iruzkina';
  @override
  String get commandJoinLines => 'Elkartu lerroak';
  @override
  String get commandUpperCase => 'Bihurtu maiuskula';
  @override
  String get commandLowerCase => 'Bihurtu minuskula';
  @override
  String get commandTitleCase => 'Bihurtu izenburu-formatura';
  @override
  String get commandSortLinesAscending => 'Ordenatu lerroak gorantz';
  @override
  String get commandSortLinesDescending => 'Ordenatu lerroak beherantz';
  @override
  String get toolMindMapSubtitle =>
      'Kurtsorean dagoen zerrenda mapa mental batekin ordezkatzen du';

  @override
  String get toolMindMapNeedsList => 'Kurtsorea ez dago zerrenda batean';

  @override
  String get toolEisenhowerSubtitle =>
      'Premiazko eta garrantzizko zereginen sareta';

  @override
  String get eisenhowerUrgent => 'Premiazkoa';

  @override
  String get eisenhowerNotUrgent => 'Ez premiazkoa';

  @override
  String get eisenhowerImportant => 'Garrantzitsua';

  @override
  String get eisenhowerNotImportant => 'Ez garrantzitsua';

  @override
  String get toolNeedsEditor => 'Oharra ez dago editorean irekita';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Testu-ezagutza';

  @override
  String get ocrIntro =>
      'Eskaneatutako PDFen eta irudien testua irakurri eta ondoko '
      'ohar batean idazten du. Gailu honetan exekutatzen da: '
      'motorra eta hizkuntza bakoitza behin deskargatzen dira, '
      'lehen aldiz behar direnean.';

  @override
  String get ocrEngineTitle => 'Motorra';

  @override
  String get ocrEngineSystem => 'Sistemaren liburutegia';

  @override
  String get ocrEngineBundled => 'Aplikazioan sartua';

  @override
  String get ocrEngineUnavailable => 'Ez dago motorrik gailu honetarako';

  @override
  String get ocrEngineDeleteTitle => 'Motorra ezabatu?';

  @override
  String get ocrQualityTitle => 'Kalitatea';

  @override
  String get ocrQualityFast => 'Azkarra';

  @override
  String get ocrQualityBest => 'Onena';

  @override
  String get ocrQualityHint =>
      'Azkarra: 1–4 MB hizkuntzako, edozein gailutan bizkorra. '
      'Onena: 10–15 MB hizkuntzako, hobea eskaneatze zailetan, '
      'bizpahiru aldiz motelagoa. Kalitate bakoitzak bere '
      'hizkuntzak ditu.';

  @override
  String get ocrLanguageTitle => 'Hizkuntza lehenetsia';

  @override
  String get ocrAlsoTitle => 'Bigarren hizkuntza';

  @override
  String get ocrAlsoSubtitle => 'Bi hizkuntza nahasten dituzten orrietarako';

  @override
  String get ocrAlsoNone => 'Bat ere ez';

  @override
  String ocrOnDevice(String size) => 'Gailu honetan · $size';

  @override
  String get ocrOtherLanguages => 'Beste hizkuntza batzuk';

  @override
  String ocrSearchLanguages(int count) => 'Bilatu $count hizkuntzatan';

  @override
  String get ocrLanguageDefault => 'Lehenetsia';

  @override
  String ocrLanguageDeleteTitle(String language) => '$language ezabatu?';

  @override
  String ocrDeleteBody(String size) =>
      '$size askatuko dira. Testu-ezagutzak behar duenean berriro '
      'deskargatuko da.';

  @override
  String get ocrRecognizeAction => 'Ezagutu testua';

  @override
  String get ocrPagesTitle => 'Orriak';

  @override
  String ocrPagesAll(int count) => '$count guztiak';

  @override
  String ocrPagesThis(int page) => 'Orri hau ($page)';

  @override
  String get ocrPagesFrom => 'Hemendik';

  @override
  String get ocrPagesTo => 'hona';

  @override
  String get ocrSavedAs => 'Honela gordeko da';

  @override
  String get ocrSavedAsHint =>
      'Fitxategiaren ondoko oharra, orri bakoitzeko atal bat. '
      'Bilaketak beste edozein ohar bezala aurkitzen du.';

  @override
  String get ocrPdfHasText =>
      'PDF honek testua du jada: agian ez da ezagutu behar.';

  @override
  String ocrNeedsDownload(String size) => 'Lehenik, $size-ko deskarga';

  @override
  String get ocrNeedsDownloadHint => 'Behin bakarrik: gero lineaz kanpo dabil.';

  @override
  String get ocrDownloadAndRecognize => 'Deskargatu eta ezagutu';

  @override
  String ocrRecognizing(int page, int total) => '$page/$total orria ezagutzen';

  @override
  String get ocrPreparing => 'Testu-ezagutzak behar duena deskargatzen…';

  @override
  String ocrRecognized(int words) => 'Testua ezagutu da · $words hitz';

  @override
  String get ocrOpenText => 'Ireki testua';

  @override
  String get ocrFailed => 'Testu-ezagutzak huts egin du';

  @override
  String get commandNeedOcrFile => 'PDF bat edo irudi bat behar da pantailan';

  @override
  String get ocrTextTitle => 'Testua';

  @override
  String get ocrScanTitle => 'Eskaneatzea';

  @override
  String get ocrOpenAsNote => 'Ireki ohar gisa';

  @override
  String get ocrShowText => 'Erakutsi testua';

  @override
  String get ocrHideText => 'Ezkutatu testua';

  @override
  String get ocrCopyText => 'Kopiatu';
  @override
  String get ocrAreaTitle => 'Ezagututako testua';
  @override
  String get ocrAreaAction => 'Eremu baten testua';
  @override
  String get ocrAreaNothing => 'Ez da testurik aurkitu.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      '$page. orria: $lines lerrok eskaneatzean zuten lekua galdu '
      'dute. Han oharrak orri osoari lotzen zaizkio.';

  @override
  String ocrRecognizeAgain(int page) => 'Ezagutu berriro $page. orria';

  @override
  String get captureWebPage => 'Gorde web-orria';

  @override
  String get capturePageField => 'Orria';

  @override
  String get captureFromClipboard => 'Arbeletik hartua.';

  @override
  String get captureInvalidUrl =>
      'Web-helbide bat http:// edo https:// hasten da.';

  @override
  String get captureRead => 'Irakurri';

  @override
  String get captureDownloading => 'Deskargatzen…';

  @override
  String captureDownloaded(String size) => 'Deskargatuta · $size';

  @override
  String captureFewWords(int words) => '$words hitz baino ez dira aurkitu';

  @override
  String get captureRunningBrowser => 'Orria nabigatzaile batean exekutatzen…';

  @override
  String get captureBrowserPrivacy =>
      'Nabigatzailea ezkutuan dabil, gero ezabatzen den profil propio '
      'batekin: zure nabigatzailea eta haren saio-hasierak ez dira ukitzen.';

  @override
  String get captureReadInBrowser =>
      'Orria nabigatzaile batean exekutatu ondoren irakurria';

  @override
  String get captureNoArticle =>
      'Ez da artikulurik aurkitu: oharrak izenburua, deskribapena eta esteka '
      'gordetzen ditu.';

  @override
  String get captureTitleField => 'Izenburua';

  @override
  String get captureFolderField => 'Karpeta';

  @override
  String get captureAddTag => 'Gehitu etiketa bat';

  @override
  String get capturePreview => 'Aurrebista';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words hitz · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Deskargatu $count irudiak $folder/ karpetara';

  @override
  String get captureRemoved => 'Kendua';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts script eta $styles estilo';

  @override
  String get captureRemovedMenu => 'Nabigazio-menua';

  @override
  String get captureRemovedBanner => 'Cookie-ohar bat';

  @override
  String captureRemovedAround(int words) => 'Orriaren gainerakoa · $words hitz';

  @override
  String get captureSaveNote => 'Gorde oharra';

  @override
  String get captureSaving => 'Gordetzen…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman-ek ezin izan du orri hau irakurri: saioa hasi ondoren edo '
      'exekutatu ezin izan den script baten ondoren soilik erakusten du '
      'testua. [Ireki esteka](<$url>) irakurtzeko.';

  @override
  String get captureFailScheme =>
      'http eta https orriak soilik gorde daitezke.';

  @override
  String get captureFailRedirects => 'Orriak gehiegitan birbideratzen du.';

  @override
  String get captureFailTimeout => 'Orriak ez du garaiz erantzun.';

  @override
  String get captureFailTooLarge => 'Orriak 10 MB baino gehiago ditu.';

  @override
  String get captureFailNotHtml =>
      'Hau ez da web-orri bat: fitxategi bat, PDF bat edo irudi bat da.';

  @override
  String captureFailStatus(String code) =>
      'Guneak errore batekin erantzun du ($code).';

  @override
  String get captureFailNetwork =>
      'Ezin izan da orrira iritsi: egiaztatu konexioa.';

  @override
  String get captureDropHint => 'Askatu orri hau gordetzeko';

  @override
  String get captureDropDetail => 'Gordetzeko leihoa irekiko da harekin.';

  @override
  String get captureSaveToNiman => 'Gorde Niman-en';

  @override
  String get captureBackgroundHint =>
      'Nabigatzailera itzuliko zara; jakinarazpen batek esango dizu oharra '
      'prest dagoenean.';

  @override
  String get captureAppendToNote => 'Gehitu ohar bati';

  @override
  String get captureAppend => 'Gehitu';

  @override
  String captureReadingHost(String host) => '$host irakurtzen…';

  @override
  String captureSavedTitle(String title) => 'Gordeta: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words hitz · $images irudi';

  @override
  String get captureSavedUnreadable => 'Artikulurik gabe gordeta';

  @override
  String captureUnreadableBody(String host) =>
      'Ezin izan da $host irakurri: izenburua, deskribapena eta esteka gorde '
      'dira';

  @override
  String captureQuoteAdded(String note) => 'Aipua $note oharrari gehitu zaio';

  @override
  String captureQuoteFrom(String title) => '«$title» orritik';

  @override
  String captureFailedTitle(String host) => 'Ezin izan da $host gorde';

  @override
  String get captureShowFolder => 'Erakutsi karpeta';

  @override
  String get captureOpen => 'Ireki';

  @override
  String get captureQuote => 'Aipua';

  @override
  String captureNewNoteIn(String folder) => 'Ohar berria $folder karpetan';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Deskargatu irudiak $folder/ karpetara';

  @override
  String get highlightAction => 'Nabarmendu';

  @override
  String get highlightMark => 'Nabarmentzea';
  @override
  String get gatherHighlightsAction => 'Bildu nabarmenduak';
  @override
  String get gatherHighlightsEmpty =>
      'Oraindik ez dago ezer nabarmenduta edo oharrekin.';
  @override
  String get gatherHighlightsKeep => 'Gorde oharren oharrean';
  @override
  String get gatherHighlightsKept => 'Oharren oharrean gorde da.';
  @override
  String get gatherHighlightsHeading => 'Nabarmenduak';

  @override
  String get highlightRemove => 'Kendu nabarmentzea';

  @override
  String get highlightFailed => 'Ezin izan da nabarmentzea gorde';

  @override
  String get highlightYellow => 'Horia';

  @override
  String get highlightGreen => 'Berdea';

  @override
  String get highlightBlue => 'Urdina';

  @override
  String get highlightPink => 'Arrosa';

  @override
  String get selectionListen => 'Entzun';

  @override
  String get highlightInYellow => 'Nabarmendu horiz';

  @override
  String get highlightInGreen => 'Nabarmendu berdez';

  @override
  String get highlightInBlue => 'Nabarmendu urdinez';

  @override
  String get highlightInPink => 'Nabarmendu arrosaz';

  @override
  String get otherApps => 'Beste aplikazioak';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Itzultzaileak, laguntzaileak, bilaketa: aplikazio 1'
      : 'Itzultzaileak, laguntzaileak, bilaketa: $count aplikazio';

  @override
  String get otherAppsPinned => 'Ainguratuak';

  @override
  String get otherAppsAll => 'Guztiak';

  @override
  String get otherAppsPinHint =>
      'Txintxetak aplikazioa lehen orrian jartzen du, «Beste aplikazioak» '
      'gainean.';

  @override
  String otherAppsFailed(String app) =>
      '$app aplikazioak ezin izan du testua hartu';

  @override
  String get otherAppsBack => 'Itzuli Gehiago orrira';

  @override
  String get highlightCopy => 'Kopiatu';

  @override
  String get pasteAsMarkdown => 'Itsatsi Markdown gisa';

  @override
  String get pastedAsTable => 'Taula gisa itsatsi da';

  @override
  String get pastedAsLink => 'Esteka gisa itsatsi da';

  @override
  String get pasteAsText => 'Itsatsi testu gisa';

  @override
  String attachFailed(String name) => 'Ezin izan da $name erantsi';

  @override
  String get pastedAsMarkdown => 'Markdown gisa itsatsita';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Markdown gisa itsatsita · $host gunerako estekarekin';

  @override
  String get settingsAreaNavigation => 'Nabigazioa';

  @override
  String get navigationIntro =>
      'Arrastatu leku bat nahi duzun tokira; ezkutatutakoa komando-paletan '
      'geratzen da. Ordenagailuan, ezkerreko zutabeak guztiak erakusten ditu, '
      'ezkutukoak izan ezik, ordena honetan.';

  @override
  String get navigationScopeLibrary => 'Liburutegi hau';

  @override
  String get navigationScopeDevice => 'Gailu honetan soilik';

  @override
  String get tabMore => 'Gehiago';
  @override
  String get navigationPhoneBar => 'Telefonoaren barra';
  @override
  String get navigationSectionBar => 'Barran';
  @override
  String get navigationSectionMore => '«Gehiago» atalean';
  @override
  String get navigationSectionHidden => 'Ezkutuak';
  @override
  String get navigationNothingHidden => 'Ez dago ezer ezkutatuta';
  @override
  String get navigationMoveToBar => 'Eraman barrara';
  @override
  String get navigationMoveUnderMore => 'Eraman «Gehiago» atalera';
  @override
  String get navigationBarFull =>
      'Barran lau leku sartzen dira: kendu bat lehenik';
  @override
  String get navigationLastInBar => 'Leku bat beti geratzen da barran';
  @override
  String navigationNotInBar(String place) => '$place ezin da barran egon';
  @override
  String backToPlace(String place) => 'itzuli hona: $place';
  @override
  String get morePlaces => 'Lekuak';
  @override
  String get moreImportConvert => 'Inportatu eta bihurtu';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? 'gatazka 1' : '$count gatazka';
  @override
  String get navigationAlwaysShown => 'Beti ikusgai';
  @override
  String get featuresTitle => 'Eginbideak';
  @override
  String get featureOffInFeatures => 'Itzalita Eginbideetan';
  @override
  String get featureOffInLibrary => 'Itzalita liburutegi honetan';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature itzalita dago liburutegi honetan';
  @override
  String get featureNameSearch => 'Bilaketa';
  @override
  String get featureNameQuickNote => 'Ohar azkarra';
  @override
  String get featureNameTemplates => 'Txantiloiak';
  @override
  String get featureNameCapture => 'Web-orrien gordetzea';
  @override
  String get featureNameTodo => 'Zereginak eta gogorapenak';
  @override
  String get featureNameJournal => 'Egunkaria';
  @override
  String get featureNameCalendar => 'Egutegia';
  @override
  String get featureNameLists => 'Zerrendak';
  @override
  String get featureNameShopping => 'Erosketa-zerrendak';
  @override
  String get featureNameAudio => 'Ahots-oharrak';
  @override
  String get featureNameTranscription => 'Transkripzioa';
  @override
  String get featureNameSlides => 'Aurkezpenak';
  @override
  String get featureNameFlashcards => 'Fitxak eta ikasketa';
  @override
  String get featureNameReaders => 'PDF, EPUB eta komiki irakurgailuak';
  @override
  String get featureNameAnnotations => 'Oharpenak';
  @override
  String get featureNameOcr => 'Testu-ezagutza';
  @override
  String get featureNameHome => 'Hasiera';
  @override
  String get featureNameWidgets => 'Hasierako pantailako widgetak';
  @override
  String get featuresDescription =>
      'Liburutegi honek zer erabiltzen duen. Itzaltzeak ez du ezer ezabatzen '
      'zure fitxategietatik.';
  @override
  String get featuresPresetLabel => 'Aurrezarpena';
  @override
  String get featurePresetEverything => 'Dena';
  @override
  String get featurePresetWriting => 'Idaztea';
  @override
  String get featurePresetNotesOnly => 'Oharrak soilik';
  @override
  String get featurePresetTasks => 'Zereginak eta egunkaria';
  @override
  String get featurePresetCustom => 'Pertsonalizatua';
  @override
  String get featurePresetEverythingHint => 'aplikazio osoa';
  @override
  String get featurePresetWritingHint =>
      'oharrak, bilaketa, txantiloiak, irakurgailuak';
  @override
  String get featurePresetNotesOnlyHint => 'oharrak, bilaketa, estekak';
  @override
  String get featurePresetTasksHint =>
      'zereginak, egunkaria, egutegia, Hasiera';
  @override
  String get featuresSectionFinding => 'Bilatu eta idatzi';
  @override
  String get featuresSectionPlanning => 'Plangintza';
  @override
  String get featuresSectionKinds => 'Ohar motak';
  @override
  String get featuresSectionReading => 'Irakurketa';
  @override
  String get featuresSectionAround => 'Aplikazioaren inguruan';
  @override
  String featureNeeds(String feature) => '$feature behar du';
  @override
  String get featureAboutSearch => 'Hitzak bilatzen ditu ohar guztietan';
  @override
  String get featureAboutQuickNote => 'Ohar bat beti eskura';
  @override
  String get featureAboutTemplates => 'Ohar berriak, hasieratik beteta';
  @override
  String get featureAboutCapture =>
      'Web-orriak eta aipuak ohar gisa gordetzen ditu';
  @override
  String get featureAboutTodo =>
      'Egin beharrekoak todo.txt fitxategian, gogorapenekin';
  @override
  String get featureAboutJournal => 'Ohar bat egunean';
  @override
  String get featureAboutCalendar =>
      'Gertaerak calendar.txt fitxategian, gogorapenekin';
  @override
  String get featureAboutLists => 'Markatzeko elementuak dituzten oharrak';
  @override
  String get featureAboutShopping => 'Zer erosi, eta zenbat';
  @override
  String get featureAboutAudio => 'Ahots-grabazioak ohar baten barruan';
  @override
  String get featureAboutTranscription =>
      'Ahots-grabazioak testu bihurtzen ditu';
  @override
  String get featureAboutSlides => 'Oharrak aurkezpen gisa erakutsita';
  @override
  String get featureAboutFlashcards =>
      'Galdera eta erantzuna dituzten fitxak, buruz ikasteko';
  @override
  String get featureAboutKanban =>
      'Lanak aurrera egin ahala zutabez zutabe doazen fitxak';
  @override
  String get featureAboutReaders =>
      'PDFak, liburuak eta komikiak Niman barruan irekitzen ditu';
  @override
  String get featureAboutAnnotations =>
      'Irakurtzen duzunaren nabarmentzeak eta iruzkinak';
  @override
  String get featureAboutCatalogs =>
      'Lineako katalogoetako liburuak aurkitu eta deskargatzen ditu';
  @override
  String get featureAboutOcr =>
      'Irudietako eta eskaneatzeetako testua irakurtzen du';
  @override
  String get featureAboutHome =>
      'Hasierako orri bat, zuk aukeratutako lauzekin';
  @override
  String get featureAboutWidgets =>
      'Zure zereginak eta oharrak telefonoaren hasierako pantailan';
  @override
  String get featureOffSearch =>
      'Itzalita: bilaketa-pantailarik eta -aginduirik ez';
  @override
  String get featureOffQuickNote =>
      'Itzalita: partekatutako testua Inportatu atalera doa';
  @override
  String get featureOffTemplates =>
      'Itzalita: ohar berriak eta egunkariko sarrerak lehenetsitako '
      'edukiarekin hasten dira';
  @override
  String get featureOffCapture =>
      'Itzalita: orrien kapturarik ez; estekak esteka arruntak izaten '
      'jarraitzen dute';
  @override
  String get featureOffTodo =>
      'Itzalita: todo.txt fitxategi arrunta izaten jarraitzen du; gogorapenik '
      'ez';
  @override
  String get featureOffJournal =>
      'Itzalita: sarrerak ohar arruntak izaten jarraitzen dute';
  @override
  String get featureOffCalendar =>
      'Itzalita: calendar.txt fitxategi arrunta izaten jarraitzen du; '
      'gertaeren gogorapenik ez';
  @override
  String get featureOffKind => 'Itzalita: ohar arrunt gisa irekitzen dira';
  @override
  String get featureOffTranscription =>
      'Itzalita: transkribatzeko ekintzarik ez; ahots-oharrak grabatu eta '
      'erreproduzitu daitezke oraindik';
  @override
  String get featureOffReaders =>
      'Itzalita: sistemaren aplikazioan irekitzen dira';
  @override
  String get featureOffAnnotations =>
      'Itzalita: nabarmentzerik edo markarik ez; jada egindako oharrak '
      'mantentzen dira';
  @override
  String get featureOffOcr =>
      'Itzalita: eskaneatzerik ez; jada irakurritako testua mantentzen da';
  @override
  String get featureOffHome => 'Itzalita: Hasiera pantailarik eta lauzarik ez';
  @override
  String get featureOffWidgets =>
      'Itzalita: widgetek hau itzalita dagoela erakusten dute';
  @override
  String get featuresIntroTitle =>
      'Aukeratu liburutegi honek zer erabiltzen duen';
  @override
  String get featuresIntroBody =>
      'Niman-ek orain liburutegi honek zer erabiltzen duen aukeratzen uzten '
      'dizu. Dena aktibatuta dago; desaktibatu behar ez duzuna. Geroago alda '
      'dezakezu hemen: Ezarpenak → Eginbideak.';
  @override
  String get featuresIntroDone => 'Eginda';
  @override
  String get featuresCreatedTitle => 'Zertarako da liburutegi hau?';
  @override
  String get featuresCreatedBody =>
      'Aukeratu hasiera bat. Beheko etengailuak soilik ezartzen ditu; edozein '
      'alda dezakezu, orain edo geroago hemen: Ezarpenak → Eginbideak.';
  @override
  String get featuresShowIntroTitle => 'Erakutsi sarrera hau berriro';
  @override
  String get featuresShowIntroBody =>
      'Pantaila hau azaltzen duen txartela. Ez du etengailurik aldatzen.';
  @override
  String get featuresShowIntroAction => 'Erakutsi';
  @override
  String featuresRemindersCancelled(int count) => count == 1
      ? 'Gogorapen 1 bertan behera'
      : '$count gogorapen bertan behera';
  @override
  String get navigationStart => 'Hemen irekitzen da';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden ezkutatuta dago: aplikazioa hemen irekitzen da: $start.';

  @override
  String get newSlidesTitle => 'Aurkezpen berria';

  @override
  String get newSlidesDefault => 'Nire aurkezpena';

  @override
  String get showSlidesTooltip => 'Erakutsi diapositibak';

  @override
  String get slidesPresent => 'Aurkeztu';

  @override
  String get slidesPresenterView => 'Aurkezlearen ikuspegia';

  @override
  String get slidesMarkdownPreview => 'Markdown aurrebista';

  @override
  String get slidesExportPdf => 'Esportatu diapositibak PDF gisa';

  @override
  String get slidesSpeakerNotes => 'Hizlariaren oharrak';

  @override
  String get slidesOverview => 'Ikuspegi orokorra';

  @override
  String get slidesNotes => 'Oharrak';

  @override
  String get slidesExit => 'Irten';

  @override
  String get slidesPrevious => 'Aurrekoa';

  @override
  String get slidesNext => 'Hurrengoa';

  @override
  String get slidesNow => 'Orain';

  @override
  String get slidesElapsed => 'Igarotakoa';

  @override
  String get slidesSlideOnly => 'Diapositiba soilik';

  @override
  String get slidesPause => 'Pausatu';

  @override
  String get slidesRestart => 'Berrabiarazi';

  @override
  String get slidesSwipeToExit => 'Irristatu behera irteteko';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Aurkezpen bat ireki behar da';

  @override
  String get slidesTemplateSecond => 'Bigarren diapositiba';

  @override
  String get slidesTemplatePoint => 'Puntu bat';

  @override
  String get slidesTemplateNote =>
      'hemen zer esan — zuk bakarrik ikusten duzu.';

  @override
  String get tabHome => 'Hasiera';

  @override
  String get homeTileActions => 'Ekintzak';

  @override
  String get homeTileJournalToday => 'Gaurko egunkaria';

  @override
  String get homeTileTasksDue => 'Epea duten zereginak';

  @override
  String get homeTileRecent => 'Duela gutxi aldatuak';
  @override
  String get homeTileContinueReading => 'Jarraitu irakurtzen';

  @override
  String get homeTilePinned => 'Finkatuak';

  @override
  String get homeTileJournalCalendar => 'Egunkariaren egutegia';

  @override
  String get homeTileTopTags => 'Etiketa nagusiak';

  @override
  String get homeTileRandomNote => 'Ausazko oharra';

  @override
  String get homeTileSearch => 'Gordetako bilaketa';

  @override
  String get homeJournalEmpty => 'Gaur ez da ezer idatzi oraindik.';

  @override
  String get homeJournalWrite => 'Idatzi gaurko sarrera';

  @override
  String get homeTasksEmpty => 'Ez dago zeregin irekirik.';
  @override
  String get homeTileEventsToday => 'Gaurko gertaerak';
  @override
  String get homeEventsEmpty => 'Gaur ez dago gertaerarik';

  @override
  String get homeNotesEmpty => 'Ez dago oharrik oraindik.';
  @override
  String get homeReadingEmpty =>
      'Oraindik ez da hasi liburu, komiki edo PDFrik.';

  @override
  String get homePinnedEmpty => 'Finkatu ohar bat eta hemen agertuko da.';

  @override
  String get homeTagsEmpty => 'Ez dago etiketarik oraindik.';

  @override
  String get homeSearchEmpty => 'Ez dago bat-etortzerik.';

  @override
  String get homeSearchNoQuery => 'Ez dago kontsultarik oraindik.';

  @override
  String get homeRandomAnother => 'Beste bat';

  @override
  String get homeEdit => 'Editatu hasiera';

  @override
  String get homeEditDone => 'Eginda';

  @override
  String get homeReset => 'Berrezarri';

  @override
  String get homeResetTitle => 'Hasiera berrezarri?';

  @override
  String get homeResetBody =>
      'Lauza guztiak hasiera lehenetsira itzultzen dira.';

  @override
  String get homeUseLibraryTitle => 'Liburutegiaren hasiera erabili?';

  @override
  String get homeUseLibraryBody =>
      'Gailu honen hasiera propioa baztertu egingo da, eta liburutegiarena '
      'agertuko da berriro.';

  @override
  String get homeUseLibraryConfirm => 'Baztertu';

  @override
  String get homeAddTiles => 'Gehitu lauzak';

  @override
  String get homeHiddenTiles => 'Ezkutuak';

  @override
  String get homeTileOnHome => 'Hasieran';

  @override
  String get homeTileHide => 'Ezkutatu';

  @override
  String get homeTileShow => 'Erakutsi';

  @override
  String get homeTileMove => 'Mugitu eta aldatu tamaina';

  @override
  String get homeMoveLeft => 'Mugitu ezkerrera';

  @override
  String get homeMoveRight => 'Mugitu eskuinera';

  @override
  String get homeMoveUp => 'Mugitu gora';

  @override
  String get homeMoveDown => 'Mugitu behera';

  @override
  String get homeWider => 'Zabalagoa';

  @override
  String get homeNarrower => 'Estuagoa';

  @override
  String get homeTaller => 'Altuagoa';

  @override
  String get homeShorter => 'Baxuagoa';

  @override
  String get homeTileSettings => 'Lauzaren ezarpenak';

  @override
  String get homeSearchName => 'Izena';

  @override
  String get homeSearchQuery => 'Kontsulta';

  @override
  String get homeSearchQueryHint => 'Hitzak, edo gakoa = balioa';

  @override
  String get homeGridHint =>
      'Arrastatu lauza bat mugitzeko, eta haren izkina tamaina aldatzeko.';

  @override
  String get homeColumnHint =>
      'Eduki sakatuta lauza bat eta arrastatu mugitzeko. Arrastatu haren '
      'izkina tamaina aldatzeko.';

  @override
  String get homeActionAdd => 'Gehitu ekintza';

  @override
  String get homeActionAsk => 'Galdetu';

  @override
  String get homeActionAskHint => 'Botoia sakatzean galdetzen da';

  @override
  String get homeActionCaptureFolder => 'Kapturen karpeta';

  @override
  String get homeActionDefaultFolder => 'Ohar berriak non sortzen diren';

  @override
  String get homeActionContext => 'Testuingurua';

  @override
  String get homeActionEdit => 'Editatu ekintza';

  @override
  String get homeActionFieldAdd => 'Gehitu eremua';

  @override
  String get homeActionFieldKey => 'Frontmatter gakoa';

  @override
  String get homeActionFields => 'Eremuak';

  @override
  String get homeActionFixed => 'Finkoa';

  @override
  String get homeActionFixedHint => 'Testua, edo {{date}}';

  @override
  String get homeActionFolder => 'Karpeta';

  @override
  String get homeActionIcon => 'Ikonoa';

  @override
  String get homeActionKind => 'Egiten du';

  @override
  String get homeActionKindOpenNote => 'Ireki ohar bat';

  @override
  String get homeActionLabel => 'Etiketa';

  @override
  String get homeActionNoNote => 'Ez da oharrik aukeratu';

  @override
  String get homeActionNote => 'Oharra';

  @override
  String get homeActionNoTemplate => 'Bat ere ez: ohar huts bat';

  @override
  String get homeActionNoteName => 'Izena';

  @override
  String get homeActionOpenAfter => 'Ireki sortu ondoren';

  @override
  String get homeActionProject => 'Proiektua';

  @override
  String get homeActionTemplate => 'Txantiloia';

  @override
  String homeActionMissing(String path) => '$path ez dago jada liburutegian';

  @override
  String get flashcardsName => 'Fitxak';
  @override
  String get newFlashcardsTitle => 'Fitxa berriak';
  @override
  String get newFlashcardsDefault => 'Nire fitxak';
  @override
  String get showFlashcardsTooltip => 'Erakutsi fitxak';
  @override
  String get flashcardsNoCategory => 'Kategoriarik gabe';
  @override
  String flashcardsDueCount(int count) => '$count errepasatzeko';
  @override
  String flashcardsNewCount(int count) => '$count berri';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? 'fitxa 1' : '$count fitxa';
  @override
  String flashcardsStudyCount(int count) => 'Ikasi $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Ikasi fitxa 1' : 'Ikasi $count fitxa';
  @override
  String get flashcardsStudyDeck => 'Ikasi mazo hau';
  @override
  String get flashcardsAddCard => 'Gehitu fitxa';
  @override
  String get flashcardsQuestion => 'Galdera';
  @override
  String get flashcardsAnswer => 'Erantzuna';
  @override
  String get flashcardsNextColumn => 'Hurrengoa';
  @override
  String get flashcardsDue => 'Errepasatzeko';
  @override
  String get flashcardsNew => 'Berria';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'egun 1ean' : '$count egunetan';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'hilabete 1ean' : '$count hilabetetan';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'urte 1ean' : '$count urtetan';
  @override
  String get flashcardsRepeated => 'Errepikatua';
  @override
  String get flashcardsRepeatedTip =>
      'Galdera hau mazoan behin baino gehiagotan agertzen da';
  @override
  String get flashcardsEmpty => 'Oraindik ez dago fitxarik';
  @override
  String get flashcardsEditCard => 'Editatu fitxa';
  @override
  String get highlightCardsAction => 'Sortu txartela';
  @override
  String get highlightCardsCommand =>
      'Sortu txartelak liburu honen nabarmenduekin…';
  @override
  String get highlightCardsTitle => 'Nabarmenduetatik txartelak';
  @override
  String get highlightCardsCategory => 'Mazoaren kategoria';
  @override
  String get highlightCardsExisting => 'Lehendik dagoen mazoa…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Sortutako txartelak: $made · lehendik zeudenak: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ohar hori ez da txartel-mazo bat';
  @override
  String get highlightCardsNone => 'Ez dago txartelak egiteko nabarmendurik';
  @override
  String get flashcardsSuspend => 'Txartela eten';
  @override
  String get flashcardsResume => 'Txartela berrekin';
  @override
  String get flashcardsBury => 'Biharrera arte atzeratu';
  @override
  String get flashcardsSuspended => 'Eten da';
  @override
  String get flashcardsBuried => 'Atzeratuta';
  @override
  String get flashcardsLeech => 'Zaila';
  @override
  String get flashcardsSentence => 'Esaldia';
  @override
  String get flashcardsEditNote =>
      'Galdera berbera den bitartean, aurrerapena gordetzen da. '
      'Niman-ek fitxa hau berridazten du oharrean.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? 'taulako errenkada 1' : 'taulako $count errenkada';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? ':: lerro 1' : '$count :: lerro';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? 'hutsune 1' : '$count hutsune';
  @override
  String get flashcardsEditMarkdown => 'Editatu Markdown gisa';
  @override
  String get flashcardsColumnsTitle => 'Galdera eta erantzun zutabeak';
  @override
  String get flashcardsQuestionColumn => 'Galderaren zutabea';
  @override
  String get flashcardsAnswerColumn => 'Erantzunaren zutabea';
  @override
  String get flashcardsColumnsNone =>
      'Ohar honetako taulek ez dute bi zutabe baino gehiago.';
  @override
  String get flashcardsResetAction => 'Berrezarri mazo honen errepasoa';
  @override
  String get flashcardsResetTitle => 'Errepasoa berrezarri?';
  @override
  String get flashcardsResetBody =>
      'Mazoko fitxa bakoitza berri bihurtuko da berriro. Oharra ez da '
      'aldatzen.';
  @override
  String get flashcardsResetConfirm => 'Berrezarri';
  @override
  String get commandNeedFlashcardNote => 'Fitxa-ohar ireki bat behar du';

  @override
  String get flashcardsCardsLabel => 'Fitxak';
  @override
  String get flashcardsShowAnswer => 'Erakutsi erantzuna';
  @override
  String get flashcardsGradeAgain => 'Berriro';
  @override
  String get flashcardsGradeHard => 'Zaila';
  @override
  String get flashcardsGradeGood => 'Ondo';
  @override
  String get flashcardsGradeEasy => 'Erraza';
  @override
  String get flashcardsToday => 'gaur';
  @override
  String get flashcardsTomorrow => 'bihar';
  @override
  String flashcardsReviewTitle(String deck) => 'Ikasketa · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Berriro: $count';
  @override
  String get flashcardsDoneToday => 'Gaurkoz amaituta';
  @override
  String flashcardsReviewedCount(int count) => 'Errepasatuak: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Hurrengoak: $when';
  @override
  String get flashcardsNothingScheduled => 'Ez dago txartelik programatuta';
  @override
  String get flashcardsNextDeck => 'Hurrengo mazoa';
  @override
  String get flashcardsBackToDeck => 'Itzuli mazora';
  @override
  String get flashcardsEndReview => 'Amaitu errepasoa';
  @override
  String get tabStudy => 'Ikasketa';
  @override
  String get studyEmpty => 'Oraindik ez dago mazorik';
  @override
  String get studyEmptyHint =>
      'type: flashcard duen ohar bat txartel-mazo bat da.';
  @override
  String get studyStatsTitle => 'Estatistikak';
  @override
  String get studyStatsForecast => 'Hurrengo 14 egunetan errepasatzekoak';
  @override
  String get studyStatsReviewed =>
      'Azken 14 egunetan azkenekoz errepasatutako txartelak';
  @override
  String studyStatsRetention(int percent) => 'Gogoratuta: $percent%';
  @override
  String studyStatsStreak(int days) => 'Segida egunetan: $days';
  @override
  String get studyStatsToday => 'Gaur';
  @override
  String get statisticsWeek => 'Astea';
  @override
  String get statisticsMonth => 'Hilabetea';
  @override
  String get statisticsYear => 'Urtea';
  @override
  String get statisticsTasks => 'Egindako zereginak';
  @override
  String get statisticsJournal => 'Egunkariko egunak';
  @override
  String get statisticsBooks => 'Amaitutako liburuak';
  @override
  String get statisticsReading => 'Irakurtzeko denbora';
  @override
  String get statisticsStudy => 'Ikasteko denbora';
  @override
  String get statisticsCards => 'Errepasatutako txartelak';
  @override
  String get statisticsWords => 'Idatzitako hitzak';
  @override
  String get statisticsNotes => 'Sortutako oharrak';
  @override
  String statisticsSince(String date) => '$date geroztik';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Zereginak, egunkariko egunak eta amaitutako liburuak zure '
      'fitxategietatik zenbatzen dira, haiek iristen diren arte.';
  @override
  String get statisticsFromRecord =>
      'Beste zenbakiak erregistroa aktibatu zen egunetik zenbatzen '
      'dira.';
  @override
  String get statisticsNothing => 'Ezer ez egun honetan';
  @override
  String statisticsActiveDays(int days) => 'Egun aktiboak: $days';
  @override
  String get statisticsLess => 'Gutxiago';
  @override
  String get statisticsMore => 'Gehiago';
  @override
  String get statisticsRecorded => 'Zer erregistratzen den';
  @override
  String get statisticsAskTitle =>
      'Zure jarduera erregistratu liburutegi honetan?';
  @override
  String get statisticsAskBody =>
      'Nimanek zereginak, egunkariko egunak eta amaitutako liburuak '
      'zenbatzen ditu jada zure fitxategietatik. Hauek hemendik '
      'aurrera bakarrik zenba ditzake:';
  @override
  String get statisticsReadingHint =>
      'Minutuak egunean, liburu, PDF eta komikietan';
  @override
  String get statisticsStudyHint => 'Minutuak eta txartelak egunean';
  @override
  String get statisticsWordsHint =>
      'Idatzitako hitzak eta sortutako oharrak egunean, ohar guztietan';
  @override
  String get statisticsAskPrivacy =>
      'Eguneko guztizkoak bakarrik gordetzen dira, liburutegiaren '
      'karpetan: ez izenbururik, ez testurik. Liburutegiarekin '
      'sinkronizatzen dira. Partekatutako liburutegi batean guztionak '
      'dira batera, izenik gabe.';
  @override
  String get statisticsRecord => 'Erregistratu';
  @override
  String get statisticsPrevious => 'Aurreko aldia';
  @override
  String get statisticsNext => 'Hurrengo aldia';
  @override
  String get homeTileActivity => 'Jarduera';
  @override
  String get statisticsThisWeek => 'Aste hau';
  @override
  String get studyStatsRecorded => 'Azken 14 egunetan errepasatutako txartelak';
  @override
  String get statisticsGoals => 'Helburuak';
  @override
  String get statisticsGoalsHint =>
      'Estatistikak orrian eta Jarduera laukian ikusten dira. Jakinarazpenik '
      'gabe';
  @override
  String get statisticsGoalBooks => 'Liburuak urtean';
  @override
  String get statisticsGoalMinutes => 'Irakurketa-minutuak egunean';
  @override
  String statisticsBooksIn(String year) => 'Liburuak $year urtean';
  @override
  String get statisticsReadToday => 'Gaur irakurrita';
  @override
  String statisticsOf(String done, String goal) => '$done / $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Irakurtzeko denbora erregistratzea behar du';
  @override
  String get featureAboutStatistics =>
      'Egindako zereginak, egunkariko egunak, amaitutako liburuak, eta '
      'zenbatzen uzten dituzun denbora eta hitzak';
  @override
  String get featureOffStatistics =>
      'Itzalita: orririk ez, eta ez da ezer erregistratzen. '
      'Erregistratutakoa gordeta geratzen da';
  @override
  String get settingsWordsStatistics =>
      'jarduera, jarraipena, irakurtzeko denbora, hitzak, pribatutasuna';
  @override
  String get settingsNewCardsPerDay => 'Txartel berriak eguneko';
  @override
  String get settingsNewCardsPerDayHint =>
      'Mazo bakoitzeko. 0k ez du txartel berririk erakusten.';
  @override
  String get settingsSuspendLeeches => 'Eten txartel zailak';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      '$lapses aldiz ahaztu duzun txartela ez da gehiago agertzen.';
  @override
  String get settingsStudyStartOver => 'Hasi berriro';
  @override
  String get settingsResetAllReviews => 'Berrezarri errepaso guztiak';
  @override
  String get resetAllReviewsTitle => 'Errepaso guztiak berrezarri?';
  @override
  String get resetAllReviewsBody =>
      'Mazo guztietako txartel guztiak berriak izango dira berriro. Ez da '
      'oharrik aldatzen.';
  @override
  String get makeFlashcardsTitle => 'Sortu fitxak';
  @override
  String get makeFlashcardsDeck => 'Mazoa';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategoriak / bidez bereizita. Hutsik: Kategoriarik gabe.';
  @override
  String get makeFlashcardsWrites => 'Frontmatter-ean idazten da';
  @override
  String makeFlashcardsAction(int count) => 'Sortu fitxak: $count';
  @override
  String get makeFlashcardsNone =>
      'Ohar honek ez du taularik, :: lerrorik edo nabarmentzerik fitxak '
      'sortzeko.';
  @override
  String get commandNeedPlainNote => 'Motarik gabeko ohar ireki bat behar du';
  @override
  String get commandNeedEditorOpen => 'Editorean irekitako ohar bat behar du';
  @override
  String get studyNothingToday => 'Gaur ez dago ezer ikasteko';
  @override
  String get featureNameKanban => 'Kanban taulak';
  @override
  String get newKanbanHere => 'Kanban taula berria hemen';
  @override
  String get newKanbanTitle => 'Kanban taula berria';
  @override
  String get newKanbanDefault => 'Nire taula';
  @override
  String get featureNameWhiteboards => 'Arbel zuriak';
  @override
  String get featureAboutWhiteboards =>
      'Karta eta geziz osatutako gainazal librea';
  @override
  String get featureNameProjects => 'Proiektuak';
  @override
  String get featureAboutProjects =>
      'Eleberriak eta beste lan batzuk, beren ohar motekin';
  @override
  String get novelType => 'Eleberria';
  @override
  String get novelManuscript => 'Eskuizkribua';
  @override
  String get novelScenes => 'Eszenak';
  @override
  String get novelCharacters => 'Pertsonaiak';
  @override
  String get novelWorld => 'Mundua';
  @override
  String get novelScene => 'Eszena';
  @override
  String get novelCharacter => 'Pertsonaia';
  @override
  String get novelPlace => 'Lekua';
  @override
  String get novelEvent => 'Gertaera';
  @override
  String get newProjectTitle => 'Proiektu berria';
  @override
  String get projectMakeFolder => 'Bihurtu karpeta hau proiektu';
  @override
  String get projectFolderTaken => 'Hemen badago izen hori duen zerbait';
  @override
  String get projectTypeEmpty => 'Hutsa';
  @override
  String get projectTypeEmptyAbout => 'Proiektu-ohar bat eta besterik ez';
  @override
  String get projectTypeNovelAbout =>
      'Eszenak, pertsonaiak, lekuak, gertaerak eta eskuizkribu bat';
  @override
  String get courseType => 'Ikastaroa';
  @override
  String get projectTypeCourseAbout => 'Ikasgaiak, lanak, gaiak eta materialak';
  @override
  String get researchType => 'Ikerketa';
  @override
  String get projectTypeResearchAbout =>
      'Galderak, iturriak, esperimentuak eta zirriborroak';
  @override
  String get thesisType => 'Tesia';
  @override
  String get projectTypeThesisAbout =>
      'Galderak, iturriak, esperimentuak eta eskuizkribu bat';
  @override
  String get softwareType => 'Softwarea';
  @override
  String get projectTypeSoftwareAbout =>
      'Erabakiak, bertsioak, lanak eta arazoak';
  @override
  String get softwareBody => 'Programak zer egiten duen, eta norentzat.';
  @override
  String get softwareDecision => 'Erabakia';
  @override
  String get softwareDecisions => 'Erabakiak';
  @override
  String get softwareVersions => 'Bertsioak';
  @override
  String get softwareWork => 'Lana';
  @override
  String get softwareWorks => 'Lanak';
  @override
  String get softwareProblem => 'Arazoa';
  @override
  String get softwareProblems => 'Arazoak';
  @override
  String get softwareTaken => 'Hartze-data';
  @override
  String get softwareWhy => 'Zergatik';
  @override
  String get softwareProposed => 'Proposatua';
  @override
  String get softwareInForce => 'Indarrean';
  @override
  String get softwareSuperseded => 'Gaindituta';
  @override
  String get softwareReplaces => 'Ordezkatzen du';
  @override
  String get softwareReleaseDay => 'Argitaratze-data';
  @override
  String get softwarePlanned => 'Aurreikusia';
  @override
  String get softwareReleased => 'Argitaratua';
  @override
  String get softwareSeverity => 'Larritasuna';
  @override
  String get softwareSevere => 'Larria';
  @override
  String get softwareMedium => 'Ertaina';
  @override
  String get softwareMinor => 'Arina';
  @override
  String get softwareOpen => 'Irekia';
  @override
  String get softwareSolved => 'Konpondua';
  @override
  String get softwareRejected => 'Baztertutako aukerak';
  @override
  String get softwareNews => 'Berritasunak';
  @override
  String get softwareRepeat => 'Nola errepikatu';
  @override
  String get softwareCause => 'Arrazoia';
  @override
  String get softwareOpenProblems => 'Arazo irekiak';
  @override
  String get softwareDecided => 'Indarrean dauden erabakiak';
  @override
  String get softwareUnexplained => 'Arrazoirik gabeko erabakiak';
  @override
  String get researchBody => 'Zer jakin nahi duzun, eta zergatik.';
  @override
  String get researchQuestions => 'Galderak';
  @override
  String get researchSource => 'Iturria';
  @override
  String get researchSources => 'Iturriak';
  @override
  String get researchExperiment => 'Esperimentua';
  @override
  String get researchExperiments => 'Esperimentuak';
  @override
  String get researchDraft => 'Zirriborroa';
  @override
  String get researchDrafts => 'Zirriborroak';
  @override
  String get researchOpen => 'Irekia';
  @override
  String get researchPartly => 'Neurri batean';
  @override
  String get researchSettled => 'Argitua';
  @override
  String get researchAnswer => 'Oraingo erantzuna';
  @override
  String get researchAgainst => 'Kontra egiten dio';
  @override
  String get researchToRead => 'Irakurtzeko';
  @override
  String get researchRead => 'Irakurria';
  @override
  String get researchStart => 'Hasiera';
  @override
  String get researchEnd => 'Amaiera';
  @override
  String get researchToPrepare => 'Prestatzeko';
  @override
  String get researchConcluded => 'Bukatua';
  @override
  String get researchResult => 'Emaitza';
  @override
  String get researchCited => 'Aipatutako iturriak';
  @override
  String get researchToWrite => 'Idazteko';
  @override
  String get researchWriting => 'Idazten';
  @override
  String get researchRevising => 'Berrikusten';
  @override
  String get researchFinished => 'Amaitua';
  @override
  String get researchMethod => 'Metodoa';
  @override
  String get researchObservations => 'Behaketak';
  @override
  String get researchUnderWay => 'Abian diren esperimentuak';
  @override
  String get researchOpposing => 'Aurkako iturriak';
  @override
  String get researchUnasked => 'Galderarik gabeko esperimentuak';
  @override
  String get courseBody => 'Zeri buruzkoa den ikastaroa.';
  @override
  String get courseProgress => 'Aurrerapena';
  @override
  String get courseNext => 'Hurrengo lanak';
  @override
  String get courseReview => 'Errepasatzeko';
  @override
  String get courseLesson => 'Ikasgaia';
  @override
  String get courseLessons => 'Ikasgaiak';
  @override
  String get courseAssignment => 'Lana';
  @override
  String get courseAssignments => 'Lanak';
  @override
  String get courseTopic => 'Gaia';
  @override
  String get courseTopics => 'Gaiak';
  @override
  String get courseMaterial => 'Materiala';
  @override
  String get courseMaterials => 'Materialak';
  @override
  String get courseDue => 'Epea';
  @override
  String get courseToAttend => 'Jarraitzeko';
  @override
  String get courseAttended => 'Jarraitua';
  @override
  String get courseReviewed => 'Errepasatua';
  @override
  String get courseDoing => 'Abian';
  @override
  String get courseHandedIn => 'Entregatua';
  @override
  String get courseGrade => 'Nota';
  @override
  String get courseUnderstood => 'Ulertua';
  @override
  String get courseNo => 'Ez';
  @override
  String get coursePartly => 'Erdizka';
  @override
  String get courseYes => 'Bai';
  @override
  String get courseNeeds => 'Aurretik behar';
  @override
  String get projectTypeOwnAbout => 'Zure txantiloietatik';
  @override
  String get projectWillCreate => 'Hau sortuko da';
  @override
  String projectWordsOf(int words, int goal) => '$words / $goal hitz';
  @override
  String get projectsEmpty => 'Oraindik ez dago proiekturik';
  @override
  String get projectsEmptyHint =>
      'Proiektu batek lan baten oharrak elkarrekin gordetzen ditu: eleberri '
      'bat bere eszena, pertsonaia eta lekuekin';
  @override
  String get projectsFolderTitle => 'Proiektuen karpeta';
  @override
  String get projectsFolderSubtitle => 'Proiektu berriak';
  @override
  String sheetNoTemplate(String kind) =>
      'Proiektuaren motak ez du txantiloirik honetarako: “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Ohar mota honen eremuak ezin dira txantiloitik irakurri';
  @override
  String get sheetOpenTemplate => 'Ireki txantiloia';
  @override
  String get manuscriptColumns => 'Zutabeak';
  @override
  String get manuscriptList => 'Zerrenda';
  @override
  String get manuscriptOrder => 'Ordenatu honela';
  @override
  String get manuscriptGroup => 'Taldekatu honela';
  @override
  String get manuscriptNoGroup => 'Talderik gabe';
  @override
  String get manuscriptChapter => 'Kapitulua';
  @override
  String get manuscriptWords => 'Hitzak';
  @override
  String get manuscriptAddChapter => 'Gehitu kapitulua';
  @override
  String get manuscriptChapterHint => 'Kapituluaren izenburua';
  @override
  String get manuscriptDeleteChapter => 'Ezabatu kapitulua';
  @override
  String get manuscriptTakeOut => 'Kendu liburutik';
  @override
  String get manuscriptNotPlaced => 'Kokatu gabe';
  @override
  String get manuscriptNotPlacedAbout =>
      'Inongo kapitulutan ageri ez diren proiektuko oharrak';
  @override
  String get showManuscriptTooltip => 'Erakutsi eskuizkribua';
  @override
  String get whiteboardFromProject => 'Proiektutik';
  @override
  String get whiteboardOnlyAbsent => 'Hemen ez dagoena soilik';
  @override
  String get whiteboardTurnInto => 'Bihurtu';
  @override
  String get whiteboardPlainNote => 'Ohar arrunta';
  @override
  String get whiteboardLayOutScenes => 'Antolatu kapituluka';
  @override
  String get overviewLast => 'Jarraitu hemendik';
  @override
  String get overviewChecks => 'Konpontzeko';
  @override
  String get overviewCustomise => 'Pertsonalizatu';
  @override
  String get overviewAddPanel => 'Gehitu panel bat';
  @override
  String get overviewFromNotes => 'Proiektuko oharretatik';
  @override
  String get overviewFromScratch => 'Hutsetik';
  @override
  String get overviewOwnView => 'Zure ikuspegi bat';
  @override
  String get overviewOwnText => 'Testu bat';
  @override
  String get overviewPresent => 'Hor dago jada';
  @override
  String get overviewStandard => 'Itzuli estandarrera';
  @override
  String get overviewHalf => 'Zabaleraren erdia';
  @override
  String get overviewFull => 'Zabalera osoa';
  @override
  String get viewEdit => 'Editatu ikuspegia';
  @override
  String get viewInsert => 'Oharren ikuspegia';
  @override
  String get viewHow => 'Nola erakutsi';
  @override
  String get viewParts => 'Prest dauden zatiak';
  @override
  String get viewCounts => 'Kopuruak';
  @override
  String get viewHintTable =>
      'Lerro bat ohar bakoitzeko, zutabe bat propietate bakoitzeko';
  @override
  String get viewHintCards =>
      'Fitxa bat ohar bakoitzeko, bere irudiarekin, baldin badu';
  @override
  String get viewHintColumns =>
      'Taula bat: beste zutabe batera eramandako fitxak bere oharra aldatzen '
      'du';
  @override
  String get viewHintCounts => 'Zenbat oharrek duten balio bakoitza';
  @override
  String get viewHintProgress => 'Idatzitako hitzak, helburuaren aldean';
  @override
  String get viewHintProjects => 'Haren zati diren proiektuak';
  @override
  String get viewHintChapters => 'Kapituluak, beren hitzekin';
  @override
  String get viewHintTimeline => 'Gertatzen dena, gertatzen den ordenan';
  @override
  String get viewHintChecks => 'Konpontzeke geratzen dena';
  @override
  String get viewWhich => 'Zein ohar';
  @override
  String get viewWhichHint =>
      'Mota bat edo gehiago; bat ere gabe, mota guztietako oharrak';
  @override
  String get viewAddCondition => 'Gehitu baldintza bat';
  @override
  String get viewIs => 'da';
  @override
  String get viewIsNot => 'ez da';
  @override
  String get viewHas => 'badago';
  @override
  String get viewLacks => 'falta da';
  @override
  String get viewRest => 'Bilatzeko beste hitz batzuk';
  @override
  String get viewRestHint =>
      'Bilaketa-koadroan bezala: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Non bilatu';
  @override
  String get viewHere => 'Proiektu hau';
  @override
  String get viewEverywhere => 'Liburutegi osoa';
  @override
  String get viewSees => 'Zer erakutsi ohar bakoitzetik';
  @override
  String get viewSeesHint => 'Ordena honetan; arrastatu bat mugitzeko';
  @override
  String get viewOrder => 'Taldekatu eta ordenatu';
  @override
  String get viewNoGroup => 'Talderik gabe';
  @override
  String get viewNoSort => 'Bilaketak aurkitzen dituen bezala';
  @override
  String get viewMost => 'Gehienez';
  @override
  String get viewGroupHint =>
      'Izenburu, zutabe edo kopuru bat balio bakoitzeko';
  @override
  String get viewShowText => 'Erakutsi testua oharrean';
  @override
  String get viewFix => 'Zuzendu editorearekin';
  @override
  String get formatPanelNoView =>
      'Liburutegi batetik kanpo ez dago erakusteko oharrik';
  @override
  String get viewNoProject => 'Ohar hau ez dago proiektu batean.';
  @override
  String get projectTypesTitle => 'Proiektu motak';
  @override
  String get projectTypesAbout =>
      'Idatzita dauden oharrak ez dira berridazten: hemen kendutako '
      'propietatea haietan geratzen da.';
  @override
  String get projectOverview => 'Ikuspegi orokorra';
  @override
  String get typeOverviewAbout =>
      'Mota honetako proiektu berri bakoitza panel hauekin hasten da. Lehendik '
      'daudenak dauden bezala geratzen dira.';
  @override
  String get typeOverviewNotesOf => 'Proiektu honen oharrekin';
  @override
  String get kindNewAbout =>
      'Ohar mota batek bere propietateak ditu, eszena batek egoera duen '
      'bezala. Gero gehitzen dituzu.';
  @override
  String get kindOne => 'Batek izena du';
  @override
  String get kindOneHint => 'Bat sortzen duen botoiaren izena.';
  @override
  String get kindMany => 'Askok izena dute';
  @override
  String get kindManyHint => 'Haien karpetaren eta panelaren izena.';
  @override
  String get kindInOverview => 'Erakutsi ikuspegi orokorrean';
  @override
  String get kindInOverviewHint =>
      'Panel bat mota honetako proiektu berrietan.';
  @override
  String get kindInProjects => 'Baita dituzun proiektuetan ere';
  @override
  String get kindInProjectsHint =>
      'Panela haien ikuspegi orokorraren amaieran doa.';
  @override
  String get fieldNameHint => 'Oharraren fitxan irakurtzen duzuna.';
  @override
  String get fieldTextHint => 'Hitz batzuk, idazten dituzun bezala.';
  @override
  String get fieldNumberHint => 'Zenbaki bat, alderatzeko eta ordenatzeko.';
  @override
  String get fieldDateHint => 'Egutegiko egun bat.';
  @override
  String get fieldStoryDateHint => 'Istorioko egun bat, bere egutegian.';
  @override
  String get fieldBooleanHint => 'Bai ala ez, markatzeko lauki batekin.';
  @override
  String get fieldPictureHint => 'Liburutegiko irudi bat, fitxan erakutsia.';
  @override
  String get fieldFileHint =>
      'Liburutegiko fitxategi bat, fitxatik irekitzen dena.';
  @override
  String get fieldChoiceHint =>
      'Egoera, rol edo lehentasun baterako: beti balio berdinak, zenbatzeko '
      'eta zutabeetan jartzeko.';
  @override
  String get fieldLinkHint => 'Beste ohar bat, sakatze batera.';
  @override
  String get fieldLinksHint => 'Hainbat ohar, bakoitza sakatze batera.';
  @override
  String get fieldChoicesHint =>
      'Zutabeek eta zenbaketek ordena hau jarraitzen dute.';
  @override
  String get fieldChoiceAdd => 'Gehitu balio bat';
  @override
  String get fieldListHint => 'Izenburuaren ondoan, oharren zerrendan.';
  @override
  String get fieldTimelineHint => 'Bere eguneko txartelean: data bat behar du.';
  @override
  String get fieldWhiteboardHint =>
      'Izenburuaren azpian, oharra arbel batean dagoenean.';
  @override
  String get fieldSheetHint => 'Oharraren fitxan beti ikusten da.';
  @override
  String get fieldExample => 'Nola ikusten den oharrean';
  @override
  String get fieldWritten => 'Nola idazten den oharrean';
  @override
  String get typeIntro => 'Zer da proiektu mota bat?';
  @override
  String get typeIntroOverview => 'Proiektu berri bat irekitzen duten panelak.';
  @override
  String get typeIntroKinds => 'Ohar motak';
  @override
  String get typeIntroKindsHint =>
      'Eszenak, pertsonaiak, lekuak: behar dituzunak.';
  @override
  String get typeIntroFieldsHint =>
      'Bakoitzaz zer idazten duzun eta non ikusten den.';
  @override
  String get guideOpen => 'Ireki gida';
  @override
  String get projectKindAdd => 'Gehitu ohar mota bat';
  @override
  String get projectTypeNews => 'Berria aplikazioaren motan';
  @override
  String get projectTypeNewsAbout =>
      'Mota hau kopia bat da. Markatutakoa gehitzen zaio, eta ez da beste ezer '
      'aldatzen.';
  @override
  String get fieldStoryDate => 'istorioaren data';
  @override
  String get fieldPicture => 'irudia';
  @override
  String get fieldFile => 'fitxategia';
  @override
  String get fileFromDevice => 'Gailu honetatik…';
  @override
  String get fieldChoice => 'aukera';
  @override
  String get fieldLink => 'ohar baterako esteka';
  @override
  String get fieldLinks => 'oharretarako estekak';
  @override
  String get fieldChoices => 'Balioak, bat lerroko';
  @override
  String get fieldLinkAny => 'Edozein ohar';
  @override
  String get fieldShownIn => 'Hemen ere erakusten da';
  @override
  String get fieldRenameNotes => 'Oharretan ere izena aldatu?';
  @override
  String get projectPartOf => 'Honen zati';
  @override
  String get overviewMisplaced =>
      'Bere buruaren zati, edo ez dagoen proiektu batena';
  @override
  String get overviewLoose => 'Kapitulurik gabeko oharrak';
  @override
  String get overviewAlone => 'Eszenarik gabeko pertsonaiak';
  @override
  String get manuscriptSceneTitles => 'Oharren izenburuak';
  @override
  String get manuscriptGone => 'Jada ez dauden oharrak';
  @override
  String get storyRealCalendar => 'Benetako egutegia';
  @override
  String get storyNewCalendar => 'Egutegi berria';
  @override
  String get storyMainCalendar => 'Egutegi nagusia';
  @override
  String get storyMakeMain => 'Egin egutegi nagusi';
  @override
  String get storyOtherCalendar =>
      'Data bat irakurtzeko eta idazteko modu bat: oharrek egutegi nagusikoa '
      'gordetzen dute.';
  @override
  String get storyMonths => 'Hilabeteak';
  @override
  String get storyAddMonth => 'Gehitu hilabete bat';
  @override
  String get storyMonthBroken => 'Egun kopurua falta da';
  @override
  String get storyDays => 'Egunak';
  @override
  String get storyLeapDays => 'Bisurte-egunak';
  @override
  String get storyLeapEvery => 'Zenbat urtetik behin';
  @override
  String get storyWeek => 'Asteko egunak';
  @override
  String get storyEra => 'Urtearen ondoren';
  @override
  String get storyEraBefore => 'Lehen urtearen aurretik';
  @override
  String get storyFirstDay => 'Lehen eguna noiz den';
  @override
  String get storySharedDay => 'Adierazi bien egun komun bat';
  @override
  String get storySameDays => 'Egun berak, bietan';
  @override
  String get storyTime => 'Ordua';
  @override
  String get storyOutside => 'Egutegiak ez dituen datak';
  @override
  String get storyDatesMoved => 'Data hauek beste egun bat adieraziko lukete';
  @override
  String get storyDatesLeave => 'Utzi datak';
  @override
  String get storyDatesMove => 'Mugitu datak';
  @override
  String get timelineTitle => 'Denbora-lerroa';
  @override
  String get timelineChronology => 'Kronologia';
  @override
  String get timelinePlot => 'Trama';
  @override
  String get timelineCompact => 'Trinkoa';
  @override
  String get timelineToScale => 'Eskalan';
  @override
  String get timelineOutOfOrder => 'Ordenaz kanpo kontatua';
  @override
  String get timelineNoDate => 'Datarik gabe';
  @override
  String get timelineAbout =>
      'Eman data bat ohar bati eta hemen egongo da, gauzak gertatzen diren '
      'ordenan.';
  @override
  String get timelineChanged => 'Ez da egin: oharra aldatu da. Saiatu berriro.';
  @override
  String get timelineBoth => 'Kronologia eta trama';
  @override
  String get timelinePresent => 'Bertan';
  @override
  String get timelineTwice => 'Bi eszenatan batera';
  @override
  String get timelineSetTime => 'Ezarri ordua';
  @override
  String get timelineRows => 'Errenkadak…';
  @override
  String get timelineAllRows => 'Guztiak';
  @override
  String get novelUntil => 'Noiz arte';
  @override
  String get novelWhen => 'Noiz';
  @override
  String get novelPov => 'Ikuspuntua';
  @override
  String get novelStatus => 'Egoera';
  @override
  String get novelPortrait => 'Erretratua';
  @override
  String get novelRole => 'Rola';
  @override
  String get novelAge => 'Adina';
  @override
  String get novelBorn => 'Jaiotza';
  @override
  String get novelHome => 'Bizilekua';
  @override
  String get novelWants => 'Nahi du';
  @override
  String get novelFears => 'Beldur dio';
  @override
  String get novelTies => 'Loturak';
  @override
  String get novelPicture => 'Irudia';
  @override
  String get novelIdea => 'Ideia';
  @override
  String get novelDraft => 'Zirriborroa';
  @override
  String get novelRevision => 'Berrikuspena';
  @override
  String get novelDone => 'Amaituta';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Aliatua';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Nola hitz egiten duen';
  @override
  String get novelChanges => 'Zer aldatzen den';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” eremuak bere ezarpenak behar ditu azpian, adibidez label: Izena';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'eremu mota ezezaguna: “$name”; motak hauek dira: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'ezarpen ezezaguna: “$name”; eremu batek hauek ditu: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: eremuak zerrenda bat behar du, adibidez [a, b]';
  @override
  String get newWhiteboardHere => 'Arbel zuri berria hemen';
  @override
  String get newWhiteboardTitle => 'Arbel zuri berria';
  @override
  String get newWhiteboardDefault => 'Nire arbel zuria';
  @override
  String get whiteboardChangedSize => 'Tamaina aldatuta';
  @override
  String get whiteboardChangedText => 'Testua aldatuta';
  @override
  String get whiteboardChangedColor => 'Kolorea aldatuta';
  @override
  String get whiteboardChangedName => 'Izena aldatuta';
  @override
  String get whiteboardChangedFile => 'Beste fitxategi bat';
  @override
  String get whiteboardChangedPart => 'Fitxategiaren beste zati bat';
  @override
  String get whiteboardChangedAddress => 'Beste helbide bat';
  @override
  String get whiteboardChangedBackground => 'Atzeko planoa aldatuta';
  @override
  String get whiteboardChangedKind => 'Beste txartel mota bat';
  @override
  String get whiteboardChangedOther => 'Beste xehetasun batzuk aldatuta';
  @override
  String get whiteboardChangedLabel => 'Etiketa aldatuta';
  @override
  String get whiteboardChangedCards => 'Beste txartel batzuen artean';
  @override
  String get whiteboardChangedEnds => 'Aldeak edo muturrak aldatuta';
  @override
  String get whiteboardEmpty => 'Arbel zuri hau hutsik dago.';
  @override
  String get whiteboardUnreadable => 'Ezin izan da arbel zuri hau irakurri.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: testu bat bi lekutan aldatu da. Biak gorde dira, bata '
      'bestearen ondoan.';
  @override
  String get whiteboardChangedOnDisk =>
      'Beste programa batek arbel zuri hau aldatu du. Bertsio hura historian '
      'gorde da.';
  @override
  String get whiteboardSaveFailed =>
      'Ezin izan da arbel zuria gorde. Niman berriro saiatuko da.';
  @override
  String get whiteboardGone =>
      'Arbel zuri hau ez dago jada diskoan. Edukia hemen gordetzen da.';
  @override
  String get whiteboardSaveAgain => 'Gorde berriro';
  @override
  String get whiteboardAddText => 'Gehitu testu-txartela';
  @override
  String get whiteboardFit => 'Doitu pantailara';
  @override
  String get whiteboardCards => 'Txartelak';
  @override
  String get whiteboardArrows => 'Geziak';
  @override
  String get whiteboardTurnUndoNotice =>
      'Txartela testua da berriro; oharra liburutegian geratzen da.';
  @override
  String get whiteboardIdTwice =>
      'Ez da aldatu: fitxategiko beste txartel edo gezi batek id bera du.';
  @override
  String get whiteboardOutsideGroups => 'Taldeetatik kanpo';
  @override
  String get whiteboardNoteMissing => 'Ez da oharra aurkitu';
  @override
  String get whiteboardLookFor => 'Bilatu';
  @override
  String whiteboardInGroup(String group) => 'Taldea: $group';
  @override
  String whiteboardArrowTo(String names) => 'Gezia hona: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Gezia hemendik: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Bi noranzkoko gezia: $names';
  @override
  String whiteboardArrowLine(String names) => 'Marra hona: $names';
  @override
  String get whiteboardConnectCard => 'Konektatu beste txartel batekin';
  @override
  String get whiteboardMoveToGroup => 'Eraman beste talde batera';
  @override
  String get whiteboardAddToGroup => 'Gehitu txartel bat hemen';
  @override
  String get whiteboardAddHere => 'Gehitu pantailaren erdian';
  @override
  String get whiteboardAddLibraryNote => 'Liburutegiko oharra edo fitxategia';
  @override
  String get whiteboardAddSystemFile => 'Irudia edo fitxategia';
  @override
  String get whiteboardAddFromLibrary => 'Gehitu oharra edo fitxategia';
  @override
  String get whiteboardFindFile => 'Bilatu oharrak eta fitxategiak';
  @override
  String get whiteboardAlreadyHere => 'Arbel zuri honetan dago jada';
  @override
  String get whiteboardEditText => 'Editatu testua';
  @override
  String get whiteboardFileMissing => 'Ez da fitxategia aurkitu';
  @override
  String get whiteboardKindText => 'Testua';
  @override
  String get whiteboardKindNote => 'Oharra';
  @override
  String get whiteboardKindPicture => 'Irudia';
  @override
  String get whiteboardKindBook => 'Liburua';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Komikia';
  @override
  String get whiteboardKindAudio => 'Audioa';
  @override
  String get whiteboardKindVideo => 'Bideoa';
  @override
  String get whiteboardKindWhiteboard => 'Arbel zuria';
  @override
  String get whiteboardKindFile => 'Fitxategia';
  @override
  String get whiteboardKindPage => 'Web orria';
  @override
  String get whiteboardKindGroup => 'Taldea';
  @override
  String get whiteboardKindOther => 'Txartela';
  @override
  String get whiteboardEmptyText => 'Testu hutsa';
  @override
  String get whiteboardUnnamedGroup => 'Izenik gabeko taldea';
  @override
  String get whiteboardOpenAddressTitle => 'Beste aplikazio batekin ireki?';
  @override
  String get whiteboardOpenAddressBody =>
      'Helbide hau ez da web orri bat. Beste aplikazio batek irekiko du:';
  @override
  String get whiteboardConnectPrompt =>
      'Ukitu geziak seinalatzen duen txartela';
  @override
  String get whiteboardAddCard => 'Gehitu';
  @override
  String get whiteboardGroupName => 'Taldearen izena';
  @override
  String get whiteboardArrowLabel => 'Geziaren etiketa';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Gezia: «$from» → «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Punta hasieran';
  @override
  String get whiteboardArrowHeadEnd => 'Punta amaieran';
  @override
  String get whiteboardConnect => 'Konektatu';
  @override
  String whiteboardConnectFrom(String name) => 'Hemendik: «$name»';
  @override
  String get whiteboardBringToFront => 'Ekarri aurrera';
  @override
  String get whiteboardSendToBack => 'Eraman atzera';
  @override
  String get whiteboardTurnIntoNote => 'Bihurtu ohar';
  @override
  String get whiteboardCopyCards => 'Kopiatu txartelak';
  @override
  String get whiteboardPaste => 'Itsatsi';
  @override
  String get whiteboardColorCyan => 'Ziana';
  @override
  String get whiteboardChooseText => 'Aukeratu testua';
  @override
  String whiteboardTextsTwice(int count) =>
      'Bi aldiz gordetako testuak: $count';
  @override
  String whiteboardChosen(int count) => 'Hautatuta: $count';
  @override
  String get whiteboardFirstText => 'Lehen testua';
  @override
  String get whiteboardSecondText => 'Bigarren testua';
  @override
  String get whiteboardMergedAlready => 'Dagoeneko bateratuta';
  @override
  String get whiteboardFromElsewhere => 'Beste nonbaitetik';
  @override
  String get whiteboardExportPdf => 'Esportatu PDF gisa';
  @override
  String get whiteboardZoomTo100 => 'Zooma % 100era';
  @override
  String get whiteboardNameNewNote => 'Oharraren izena';
  @override
  String get whiteboardWebAddress => 'Orriaren helbidea';
  @override
  String get whiteboardSelectionLabel => 'Hautatutakoa';
  @override
  String get kanbanColumnTodo => 'Egiteko';
  @override
  String get kanbanColumnDoing => 'Egiten';
  @override
  String get kanbanColumnDone => 'Eginda';
  @override
  String get showKanbanTooltip => 'Erakutsi taula';
  @override
  String get kanbanAddCard => 'Gehitu txartel bat';
  @override
  String get kanbanAddColumn => 'Gehitu zutabe bat';
  @override
  String get kanbanCardHint => 'Txartelaren izenburua';
  @override
  String get kanbanColumnHint => 'Zutabearen izena';
  @override
  String get kanbanCardActions => 'Txartelaren ekintzak';
  @override
  String get kanbanColumnActions => 'Zutabearen ekintzak';
  @override
  String get kanbanDeleteColumn => 'Ezabatu zutabea';
  @override
  String get kanbanMoveLeft => 'Eraman ezkerrera';
  @override
  String get kanbanMoveRight => 'Eraman eskuinera';
  @override
  String get kanbanMoveUp => 'Eraman gora';
  @override
  String get kanbanMoveDown => 'Eraman behera';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      '$position. txartela $total artean, $column zutabea';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      '$column zutabera eraman da, $position. posizioa $total artean';
  @override
  String get kanbanMoveTo => 'Eraman hona…';
  @override
  String get kanbanLongPressHint => 'Sakatu luze txartel bat mugitzeko';
  @override
  String get kanbanEmptyColumn => 'Zutabe honetan ez dago txartelik';
  @override
  String get kanbanEditCard => 'Editatu txartela';
  @override
  String get kanbanSetLimit => 'Ezarri txartel-muga…';
  @override
  String get kanbanClearLimit => 'Kendu muga';
  @override
  String get kanbanLimitHint => 'Txartel kopuru handiena zutabean';
  @override
  String get kanbanCollapseColumn => 'Tolestu zutabea';
  @override
  String get kanbanExpandColumn => 'Zabaldu zutabea';
  @override
  String get kanbanUnsorted => 'Zutaberik gabe';
  @override
  String get kanbanQueryNoColumns =>
      'Gehitu columns: zerrenda frontmatterrean, oholaren zutabeak zehazteko.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Ez dago oraindik #$tag etiketa duen oharrik';
  @override
  String taskLinkOpenTooltip(String path) => 'Ireki $path';
  @override
  String get tasksForNoteTitle => 'Ohar honetako zereginak';
  @override
  String get tasksForNoteEmpty =>
      'Ez dago ohar honetara estekatzen duen zereginik';
  @override
  String get tasksForNoteNew => 'Zeregin berria';
  @override
  String get tasksForNoteNewHere => 'Zeregin berria ohar honentzat';
  @override
  String get moveToTasks => 'Eraman zereginetara';
  @override
  String get moveToTasksConfirm => 'Eraman';
  @override
  String get movedToTasksOne => 'Zereginetara eraman da';
  @override
  String movedToTasks(int n) => '$n zereginetara eraman dira';
  @override
  String get moveToTasksHasSubItems =>
      'Azpielementuak ditu — eraman itzazu lehenik';
  @override
  String get moveToTasksNeedsItem => 'Jarri kurtsorea laukidun elementu batean';
  @override
  String get moveToTasksSubtitle =>
      'Laukidun elementuak zeregin bihurtzen ditu eta oharretik kentzen ditu';
  @override
  String get todoBlockTitle => 'Zereginak';
  @override
  String get todoBlockLinkedHere => 'hemen estekatuak';
  @override
  String todoBlockLinkedTo(String note) => '$note oharrari estekatuak';
  @override
  String todoBlockProject(String name) => '$name proiektua';
  @override
  String todoBlockContext(String name) => '$name testuingurua';
  @override
  String todoBlockTag(String name) => '$name etiketa';
  @override
  String viewNot(String what) => 'ez $what';
  @override
  String viewWith(String what) => '«$what» duena';
  @override
  String viewWithout(String what) => '«$what» gabe';
  @override
  String get todoBlockDueOverdue => 'epez kanpo';
  @override
  String get todoBlockDueToday => 'gaur epea';
  @override
  String todoBlockDueWithin(int days) => 'epea $days egunen barruan';
  @override
  String todoBlockDueOn(String date) => 'epea $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'epea $from eta $to artean';
  @override
  String todoBlockPriority(String range) => '$range lehentasuna';
  @override
  String get todoBlockDoneOnly => 'eginak';
  @override
  String get todoBlockOpenAndDone => 'irekiak eta eginak';
  @override
  String get todoBlockSortPriority => 'lehentasunaren arabera';
  @override
  String get todoBlockSortFile => 'fitxategiaren ordenan';
  @override
  String todoBlockUnknownKey(String key) => 'Gako ezezaguna: $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Gako ezezaguna: $key — $suggestion esan nahi zenuen?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '“$value” ezin da $key gakoarentzat irakurri. Espero da: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key gakoak balioa behar du';
  @override
  String get todoBlockNoColon => '“gakoa: balioa” espero da';
  @override
  String todoBlockRepeatedKey(String key) => '$key bitan eman da';
  @override
  String todoBlockLine(int n) => 'Blokearen $n. lerroa';
  @override
  String todoBlockNoNote(String name) => 'Ez dago $name izeneko oharrik';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Ohar batzuk bat datoz $name izenarekin';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'egunero' : '$n egunean behin';
  @override
  String recurWeeks(int n) => n == 1 ? 'astero' : '$n astean behin';
  @override
  String recurMonths(int n) => n == 1 ? 'hilabete oro' : '$n hilabetean behin';
  @override
  String recurYears(int n) => n == 1 ? 'urtero' : '$n urtean behin';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'lanegun oro' : '$n lanegunean behin';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'azken'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, epemugatik hasita';
  @override
  String get todoRepeat => 'Errepikatu';
  @override
  String get todoRepeatNever => 'Inoiz ez';
  @override
  String get todoRepeatCustom => 'Pertsonalizatua…';
  @override
  String get recurEvery => 'Tartea';
  @override
  String get recurUnitDays => 'Egunak';
  @override
  String get recurUnitWeeks => 'Asteak';
  @override
  String get recurUnitMonths => 'Hilabeteak';
  @override
  String get recurUnitYears => 'Urteak';
  @override
  String get recurFromDueDate => 'Epemugatik';
  @override
  String get recurFromCompletion => 'Amaitzetik';

  @override
  String get settingsSectionDictionaries => 'Hiztegiak';

  @override
  String get dictionariesIntro =>
      'Esanahiak gailu honetan gordetako hiztegietan bilatzen dira, '
      'hizkuntza bakoitzeko bat. Bilaketak ez du inoiz sarera jotzen.';

  @override
  String get dictionariesInstalled => 'Instalatuta';

  @override
  String get dictionariesDownload => 'Deskargatu hiztegi bat';

  @override
  String get dictionariesSearchHint => 'Bilatu hizkuntza bat';

  @override
  String get dictionariesNoneInstalled =>
      'Oraindik ez dago hiztegirik instalatuta.';

  @override
  String get dictionariesUnavailable =>
      'Oraindik ez dago deskargatzeko hiztegirik.';

  @override
  String get dictionariesNoMatch =>
      'Ez dago bilaketarekin bat datorren hizkuntzarik.';

  @override
  String get dictionariesAllInstalled =>
      'Eskuragarri dauden hiztegi guztiak instalatuta daude.';

  @override
  String dictionaryDefinitions(String language) => 'Definizioak: $language';

  @override
  String dictionaryServes(String languages) => 'Hauentzat: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      '$language hiztegia ezabatu nahi duzu?';

  @override
  String dictionaryDeleteBody(String size) =>
      '$size askatzen ditu. Berriro deskarga dezakezu.';

  @override
  String get dictionaryUnpacking => 'Deskonprimatzen…';

  @override
  String dictionaryIndexing(int percent) => 'Indizea eraikitzen… %$percent';

  @override
  String dictionaryUnusable(String reason) => 'Ezin da erabili: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Ezin izan da $language hiztegia ezabatu: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDF baten hizkuntza';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF batek ez du esaten zer hizkuntzatan dagoen: liburutegiaren lehen '
      'ortografia-hizkuntza erabiltzen da, esanahien panelean aldatu arte. '
      'Aukera fitxategi horretarako gordetzen da.';

  @override
  String get dictionaryNotice =>
      'Hiztegiak aplikazioaren datu-karpetan daude, ez liburutegian: ez dira '
      'sinkronizatzen eta ez dira oharrak. Hiztegi baten indizea berez '
      'berreraikitzen da ezabatzen bada.';

  @override
  String get dictionaryLicense =>
      'Wiktionary-ko testuak, CC BY-SA 4.0 eta GFDL, wiktextract-ekin atera '
      'direnak.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Ezin izan da indizea eraiki: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Esanahia';

  @override
  String get lookUpSelectWord => 'Hautatu hitz bat haren esanahia ikusteko';

  @override
  String get lookUpCopy => 'Kopiatu definizioa';

  @override
  String get lookUpAnnotate => 'Gehitu definizioa ohar gisa';

  @override
  String get lookUpLanguageTitle => 'Bilaketa-hizkuntza';

  @override
  String get lookUpBack => 'Itzuli aurreko bilaketara';

  @override
  String lookUpFromForm(String form) => '«$form» formatik';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      '«$form» formatik, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '«$lemma» hitzaren $tags';

  @override
  String lookUpFormOfPlain(String lemma) => '«$lemma» hitzaren forma';

  @override
  String get lookUpForms => 'Formak';

  @override
  String lookUpAlsoSpelled(String spelling) => '«$spelling» ere idazten da';

  @override
  String get lookUpDefinitionEnglish => 'Definizioa ingelesez';

  @override
  String get lookUpDidYouMean => 'Agian hau esan nahi zenuen';

  @override
  String get lookUpNearby => 'Inguruko sarrerak';

  @override
  String lookUpNoDefinition(String language) => '$language · definiziorik ez';

  @override
  String lookUpNotFound(String language) =>
      '$language hiztegian ez dago horren sarrerarik, ezta handik eratortzeko '
      'formarik ere.';

  @override
  String lookUpNoPack(String language) =>
      'Gailu honetan ez dago $language hiztegirik.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Deskargatu $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'edo aldatu hizkuntza';

  @override
  String lookUpNoPackOffered(String language) =>
      'Oraindik ez dago $language hiztegirik deskargatzeko.';

  @override
  String lookUpUnavailable(String language) =>
      '$language hiztegia ezin da erabili.';

  @override
  String get lookUpOpenSettings => 'Ireki hiztegiak Ezarpenetan';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'izena',
    'name': 'izen propioa',
    'verb': 'aditza',
    'adj': 'izenondoa',
    'adv': 'adberbioa',
    'pron': 'izenordaina',
    'det': 'determinatzailea',
    'prep': 'preposizioa',
    'postp': 'postposizioa',
    'conj': 'juntagailua',
    'intj': 'interjekzioa',
    'num': 'zenbatzailea',
    'article': 'artikulua',
    'particle': 'partikula',
    'prefix': 'aurrizkia',
    'suffix': 'atzizkia',
    'phrase': 'esapidea',
    'proverb': 'atsotitza',
    'abbrev': 'laburdura',
    'contraction': 'kontrakzioa',
    'masculine': 'maskulinoa',
    'feminine': 'femeninoa',
    'neuter': 'neutroa',
    'common': 'genero komuna',
    'singular': 'singularra',
    'plural': 'plurala',
    'dual': 'duala',
    'first-person': 'lehen pertsona',
    'second-person': 'bigarren pertsona',
    'third-person': 'hirugarren pertsona',
    'present': 'orainaldia',
    'past': 'iraganaldia',
    'future': 'geroaldia',
    'imperfect': 'iragan inperfektua',
    'preterite': 'preteritoa',
    'participle': 'partizipioa',
    'infinitive': 'infinitiboa',
    'gerund': 'gerundioa',
    'indicative': 'indikatiboa',
    'subjunctive': 'subjuntiboa',
    'conditional': 'baldintzazkoa',
    'imperative': 'agintera',
    'comparative': 'konparatiboa',
    'superlative': 'superlatiboa',
    'diminutive': 'txikigarria',
    'nominative': 'nominatiboa',
    'accusative': 'akusatiboa',
    'genitive': 'genitiboa',
    'dative': 'datiboa',
    'definite': 'mugatua',
    'indefinite': 'mugagabea',
    'active': 'aktiboa',
    'passive': 'pasiboa',
    'alternative': 'forma alternatiboa',
  };

  @override
  String get shortcutReaderSection => 'Liburuak eta PDFak irakurtzen';

  @override
  String get diagramBuilderTitleFlowchart => 'Fluxu-diagrama berria';
  @override
  String get diagramBuilderTitleSequence => 'Sekuentzia-diagrama berria';
  @override
  String get diagramBuilderTitlePie => 'Sektore-diagrama berria';
  @override
  String get diagramBuilderTitleMindMap => 'Mapa mental berria';
  @override
  String get diagramBuilderEditTitleMindMap => 'Editatu mapa mentala';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mapa mentala. Gaiak: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Gehitu gai bat honen azpian';
  @override
  String get diagramBuilderAddTopicBeside => 'Gehitu gai bat honen ondoan';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Gai hau ezabatu?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Azpiko gaiak ere ezabatuko dira: $count.';
  @override
  String get diagramBuilderShapePlain => 'Ingeradarik gabe';
  @override
  String get diagramBuilderShapeCloud => 'Hodeia';
  @override
  String get diagramBuilderShapeBang => 'Leherketa';
  @override
  String get diagramBuilderTitleGantt => 'Gantt diagrama berria';
  @override
  String get diagramBuilderEditTitleGantt => 'Editatu Gantt diagrama';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt diagrama. Zereginak: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Gehitu zeregin bat diagrama ikusteko.';
  @override
  String get diagramBuilderAddTask => 'Zeregina';
  @override
  String get diagramBuilderAddTaskAfter => 'Gehitu zeregin bat honen ondoren';
  @override
  String get diagramBuilderTaskStarts => 'Hasiera';
  @override
  String get diagramBuilderTaskEnds => 'Amaiera';
  @override
  String get diagramBuilderTaskPrevious => 'Aurrekoa amaitzean';
  @override
  String get diagramBuilderTaskOnDate => 'Data batean';
  @override
  String diagramBuilderTaskUntil(String name) => 'Hau hasi arte: $name';
  @override
  String get diagramBuilderTaskLasts => 'Iraupena';
  @override
  String get diagramBuilderTaskHours => 'Orduak';
  @override
  String get diagramBuilderTaskMinutes => 'Minutuak';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Idatzi honela: $format';
  @override
  String get diagramBuilderTaskProgress => 'Aurrerapena';
  @override
  String get diagramBuilderTaskPlanned => 'Planifikatua';
  @override
  String get diagramBuilderTaskActive => 'Abian';
  @override
  String get diagramBuilderTaskDone => 'Eginda';
  @override
  String get diagramBuilderTaskCritical => 'Kritikoa';
  @override
  String get diagramBuilderTaskMilestone => 'Mugarria';
  @override
  String get diagramBuilderDaysOff => 'Jaiegunak';
  @override
  String get diagramBuilderDayOff => 'Data';
  @override
  String get diagramBuilderAxisFormat => 'Ardatzeko datak';
  @override
  String get diagramBuilderTitleTimeline => 'Denbora-lerro berria';
  @override
  String get diagramBuilderEditTitleTimeline => 'Editatu denbora-lerroa';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Denbora-lerroa. Aldiak: $periods. Gertaerak: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Gehitu aldi bat denbora-lerroa ikusteko.';
  @override
  String get diagramBuilderAddPeriod => 'Aldia';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Aldi hau ezabatu?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Bere gertaerak ere ezabatuko dira: $count.';
  @override
  String get diagramBuilderTitleState => 'Egoera-diagrama berria';
  @override
  String get diagramBuilderEditTitleState => 'Editatu egoera-diagrama';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Egoera-diagrama. Egoerak: $states. Geziak: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Gehitu egoera bat diagrama ikusteko.';
  @override
  String diagramBuilderStatesTab(int count) => 'Egoerak $count';
  @override
  String get diagramBuilderAddState => 'Egoera';
  @override
  String get diagramBuilderAddStateAfter => 'Gehitu egoera bat honen ondoren';
  @override
  String get diagramBuilderAddStateBeside => 'Gehitu egoera bat honen ondoan';
  @override
  String get diagramBuilderShapeStart => 'Hasiera';
  @override
  String get diagramBuilderShapeEnd => 'Amaiera';
  @override
  String get diagramBuilderShapeFork => 'Banatzea edo elkartzea';
  @override
  String get diagramBuilderNoStates =>
      'Ez dago egoerarik oraindik. Gehitu bat behean.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Ez dago gezirik oraindik. Lotu bi egoera Gezia erabiliz.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Egoera hau ezabatu?';
  @override
  String diagramBuilderGroupStates(int count) => 'Barruko egoerak: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Ez dago talderik oraindik. Taldea beste batzuk dituen egoera da.';
  @override
  String diagramBuilderNoteOn(String name) => 'Oharra: $name';
  @override
  String get diagramBuilderClose => 'Itxi';
  @override
  String get diagramBuilderInsert => 'Txertatu';
  @override
  String get diagramBuilderDiscardTitle => 'Diagrama hau baztertu?';
  @override
  String get diagramBuilderDiscardBody =>
      'Hemen egin duzuna ez dago oraindik oharrean.';
  @override
  String get diagramBuilderDiscard => 'Baztertu';
  @override
  String get diagramBuilderKeepEditing => 'Jarraitu editatzen';
  @override
  String get diagramBuilderPreviewCaption =>
      'Nimanek marraztua, oharrean agertuko den bezala';
  @override
  String get diagramBuilderMermaidText => 'Mermaid testua';
  @override
  String get diagramBuilderFit => 'Egokitu ikuspegira';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Fluxu-diagrama. Urratsak: $steps. Geziak: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekuentzia-diagrama. Parte-hartzaileak: $participants. Mezuak eta '
      'oharrak: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Sektore-diagrama. Sektoreak: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Gehitu urrats bat fluxu-diagrama ikusteko.';
  @override
  String get diagramBuilderEmptySequence =>
      'Gehitu parte-hartzaile bat diagrama ikusteko.';
  @override
  String get diagramBuilderEmptyPie =>
      'Gehitu zero baino balio handiagoko sektore bat diagrama ikusteko.';
  @override
  String get diagramBuilderCannotDraw => 'Hau ezin da oraindik marraztu.';
  @override
  String get diagramBuilderMore => 'Ekintza gehiago';
  @override
  String get diagramBuilderDragHandle => 'Arrastatu ordena aldatzeko';
  @override
  String get diagramBuilderLabel => 'Etiketa';
  @override
  String get diagramBuilderText => 'Testua';
  @override
  String get diagramBuilderFrom => 'Nondik';
  @override
  String get diagramBuilderTo => 'Nora';
  @override
  String get diagramBuilderTitle => 'Izenburua';
  @override
  String get diagramBuilderShowValues => 'Erakutsi balioak';
  @override
  String get diagramBuilderSlices => 'Sektoreak';
  @override
  String diagramBuilderTotal(String total) => '$total guztira';
  @override
  String get diagramBuilderAddSlice => 'Sektorea';
  @override
  String get diagramBuilderValue => 'Balioa';
  @override
  String get diagramBuilderValueDown => 'Txikitu balioa';
  @override
  String get diagramBuilderValueUp => 'Handitu balioa';
  @override
  String get diagramBuilderValueInvalid =>
      'Sartu zero baino handiagoa den zenbaki bat';
  @override
  String get diagramBuilderDirection => 'Norabidea';
  @override
  String get diagramBuilderDirectionDown => 'Behera';
  @override
  String get diagramBuilderDirectionRight => 'Eskuinera';
  @override
  String get diagramBuilderDirectionUp => 'Gora';
  @override
  String get diagramBuilderDirectionLeft => 'Ezkerrera';
  @override
  String diagramBuilderStepsTab(int count) => 'Urratsak $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Geziak $count';
  @override
  String get diagramBuilderAddStep => 'Urratsa';
  @override
  String get diagramBuilderAddChoice => 'Aukera';
  @override
  String get diagramBuilderAddArrow => 'Gezia';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Kaxa';
  @override
  String get diagramBuilderShapeRounded => 'Ertz biribileko kaxa';
  @override
  String get diagramBuilderShapePill => 'Kapsula';
  @override
  String get diagramBuilderShapeChoice => 'Aukera';
  @override
  String get diagramBuilderShapeCircle => 'Zirkulua';
  @override
  String get diagramBuilderNoSteps =>
      'Ez dago urratsik oraindik. Gehitu bat behean.';
  @override
  String get diagramBuilderNoArrows =>
      'Ez dago gezirik oraindik. Lotu bi urrats Gezia erabiliz.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Urrats hau ezabatu?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Harekin lotutako geziak ere ezabatuko dira: $arrows.';
  @override
  String get diagramBuilderEdit => 'Editatu';
  @override
  String get diagramBuilderNewArrow => 'Gezi berria';
  @override
  String get diagramBuilderEditArrow => 'Editatu gezia';
  @override
  String get diagramBuilderSwap => 'Trukatu nondik eta nora';
  @override
  String get diagramBuilderLine => 'Lerroa';
  @override
  String get diagramBuilderLineSolid => 'Jarraitua';
  @override
  String get diagramBuilderLineDotted => 'Puntuduna';
  @override
  String get diagramBuilderLineThick => 'Lodia';
  @override
  String get diagramBuilderLineHidden => 'Ezkutua';
  @override
  String get diagramBuilderEnds => 'Muturrak';
  @override
  String get diagramBuilderEndsArrow => 'Gezia';
  @override
  String get diagramBuilderEndsBoth => 'Bi norabideetan';
  @override
  String get diagramBuilderEndsNone => 'Bat ere ez';
  @override
  String get diagramBuilderEndsCircle => 'Zirkulua';
  @override
  String get diagramBuilderEndsCross => 'Gurutzea';
  @override
  String get diagramBuilderArrowAdd => 'Gehitu gezia';
  @override
  String get diagramBuilderArrowSave => 'Gorde';
  @override
  String get diagramBuilderAddAfter => 'Gehitu urrats bat honen ondoren';
  @override
  String get diagramBuilderAddBeside => 'Gehitu urrats bat honen ondoan';

  @override
  String get diagramBuilderDrawingTab => 'Marrazkia';

  @override
  String get diagramBuilderListTab => 'Zerrenda';

  @override
  String get diagramBuilderDragToConnect => 'Arrastatu konektatzeko';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Gehitu parte-hartzaile bat honen ondoren';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Zirkulu bikoitza';
  @override
  String get diagramBuilderShapeSubroutine => 'Azpiprozesua';
  @override
  String get diagramBuilderShapeDatabase => 'Datu-basea';
  @override
  String get diagramBuilderShapeHexagon => 'Hexagonoa';
  @override
  String get diagramBuilderShapeFlag => 'Bandera';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Eskuinera okertutako paralelogramoa';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Ezkerrera okertutako paralelogramoa';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapezioa';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Alderantzizko trapezioa';
  @override
  String get diagramBuilderColour => 'Kolorea';
  @override
  String get diagramBuilderColourNone => 'Bat ere ez';
  @override
  String get diagramBuilderColourGrey => 'Grisa';
  @override
  String get diagramBuilderColourRed => 'Gorria';
  @override
  String get diagramBuilderColourOrange => 'Laranja';
  @override
  String get diagramBuilderColourYellow => 'Horia';
  @override
  String get diagramBuilderColourGreen => 'Berdea';
  @override
  String get diagramBuilderColourTeal => 'Berde urdinxka';
  @override
  String get diagramBuilderColourBlue => 'Urdina';
  @override
  String get diagramBuilderColourPurple => 'Morea';
  @override
  String get diagramBuilderColourOther => 'Beste bat…';
  @override
  String get diagramBuilderColourCustom => 'Pertsonalizatua';
  @override
  String diagramBuilderColourClass(String name) => 'Klasea: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Taldeak $count';
  @override
  String get diagramBuilderGroup => 'Taldea';
  @override
  String get diagramBuilderGroupNone => 'Talderik ez';
  @override
  String get diagramBuilderGroupNew => 'Talde berria';
  @override
  String diagramBuilderGroupSteps(int count) => 'Barruko urratsak: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Ez dago talderik oraindik. Taldea urrats batzuen inguruko marko '
      'izenburuduna da.';
  @override
  String get diagramBuilderDirectionAsChart => 'Diagramaren berdina';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Talde hau kendu?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Barruan dagoena geratuko da. Taldearekin lotutako geziak ere kenduko '
      'dira: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Gezi batzuk ezabatu?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Gezi batek ezin du talde huts bat ukitu, ezta talde bat barruan '
      'duenarekin lotu ere. Ezabatuko diren geziak: $arrows.';
  @override
  String get diagramBuilderKept => 'Idatzita dagoen bezala gordeta';
  @override
  String diagramBuilderKeptAfter(String name) => 'Honen ondoren: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Hasieran';
  @override
  String get diagramBuilderBlock => 'Blokea';
  @override
  String get diagramBuilderBlockAlt => 'Alternatibak';
  @override
  String get diagramBuilderBlockOpt => 'Aukerakoa';
  @override
  String get diagramBuilderBlockLoop => 'Begizta';
  @override
  String get diagramBuilderBlockPar => 'Paraleloan';
  @override
  String get diagramBuilderBlockCritical => 'Kritikoa';
  @override
  String get diagramBuilderBlockBreak => 'Etenaldia';
  @override
  String get diagramBuilderBlockRect => 'Atzealde koloreztatua';
  @override
  String get diagramBuilderBlockSection => 'Atala';
  @override
  String get diagramBuilderBlockAddSection => 'Gehitu atal bat';
  @override
  String diagramBuilderBlockEnd(String block) => 'Blokearen amaiera: $block';
  @override
  String get diagramBuilderBlockWrap => 'Jarri bloke batean';
  @override
  String get diagramBuilderActivationStart => 'Aktibo bihurtzen da';
  @override
  String get diagramBuilderActivationEnd => 'Jada ez dago aktibo';
  @override
  String get diagramBuilderActivity => 'Jarduera';
  @override
  String get diagramBuilderActivityNone => 'Aldaketarik ez';
  @override
  String get diagramBuilderActivityReceiver => 'Hartzailea aktibo bihurtzen da';
  @override
  String get diagramBuilderActivitySender => 'Bidaltzailea jada ez dago aktibo';
  @override
  String get diagramBuilderActivityStray =>
      'Hemen ez zegoen aktibo; beraz, Mermaid duten beste aplikazioek ez dute '
      'diagrama hau onartzen.';
  @override
  String get diagramBuilderNumbering => 'Mezuen zenbakiak';
  @override
  String get diagramBuilderNumberingOn => 'Hemendik aurrera ikusgai';
  @override
  String get diagramBuilderNumberingOff => 'Hemendik aurrera ezkutuan';
  @override
  String get diagramBuilderNumberingStart => 'Lehen zenbakia';
  @override
  String get diagramBuilderNumberingStep => 'Gehikuntza';
  @override
  String get diagramBuilderBox => 'Markoa';
  @override
  String get diagramBuilderBoxNone => 'Markorik ez';
  @override
  String get diagramBuilderBoxNew => 'Marko berria';
  @override
  String get diagramBuilderParticipants => 'Nork parte hartzen duen';
  @override
  String get diagramBuilderParticipant => 'Parte-hartzailea';
  @override
  String get diagramBuilderActor => 'Aktorea';
  @override
  String get diagramBuilderName => 'Izena';
  @override
  String get diagramBuilderMoveLeft => 'Eraman ezkerrera';
  @override
  String get diagramBuilderMoveRight => 'Eraman eskuinera';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Parte-hartzaile hau kendu?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Harekin lotutako mezuak eta oharrak ere kenduko dira: $count.';
  @override
  String get diagramBuilderRemove => 'Kendu';
  @override
  String get diagramBuilderMessages => 'Mezuak, ordenan';
  @override
  String get diagramBuilderNoMessages => 'Ez dago mezurik oraindik.';
  @override
  String get diagramBuilderAddMessage => 'Mezua';
  @override
  String get diagramBuilderAddNote => 'Oharra';
  @override
  String get diagramBuilderReply => 'Erantzuna';
  @override
  String get diagramBuilderMessageKind => 'Gezi-estiloa';
  @override
  String get diagramBuilderMsgRequest => 'Eskaera';
  @override
  String get diagramBuilderMsgLine => 'Lerroa';
  @override
  String get diagramBuilderMsgDashedLine => 'Lerro etena';
  @override
  String get diagramBuilderMsgCross => 'Gurutzea';
  @override
  String get diagramBuilderMsgDashedCross => 'Gurutze etena';
  @override
  String get diagramBuilderMsgAsync => 'Asinkronoa';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asinkrono etena';
  @override
  String get diagramBuilderNotePlacement => 'Non';
  @override
  String get diagramBuilderNoteLeft => 'Ezkerrean';
  @override
  String get diagramBuilderNoteRight => 'Eskuinean';
  @override
  String get diagramBuilderNoteOver => 'Gainean';
  @override
  String get diagramBuilderNoteAcross => 'Honaino';
  @override
  String get diagramBuilderNoteAcrossNone => 'Bakarra';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Editatu fluxu-diagrama';
  @override
  String get diagramBuilderEditTitleSequence => 'Editatu sekuentzia-diagrama';
  @override
  String get diagramBuilderEditTitlePie => 'Editatu sektore-diagrama';
  @override
  String get diagramBuilderSave => 'Gorde';
  @override
  String get diagramEdit => 'Editatu diagrama';
  @override
  String get diagramEditAsText => 'Editatu testu gisa';
  @override
  String get diagramSaveImage => 'Gorde irudi gisa';
  @override
  String get diagramRefusedTitle => 'Diagrama hau ezin da hemen editatu';
  @override
  String diagramRefusedLine(int line, String reason) =>
      '$line. lerroa: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Diagrama honek errenkada gehiegi ditu hemen erosoki editatzeko. Editatu '
      'testu gisa.';
  @override
  String get diagramRefusedNested =>
      'Diagrama hau aipu baten edo zerrenda baten barruan dago, eta editoreak '
      'ezin du bertara iritsi. Editatu testu gisa.';
  @override
  String get diagramChangedTitle => 'Diagrama aldatu da';
  @override
  String get diagramChangedBody =>
      'Oharreko diagrama ez da zuk ireki duzuna: bitartean aldatu da. '
      'Gordetzeak aldaketa hori gainidatziko luke.';
  @override
  String get diagramChangedAddBelow => 'Gehitu behean diagrama berri gisa';
  @override
  String get diagramIssueComment =>
      'Iruzkin bat du (%% zeinuekin hasten den lerro bat).';
  @override
  String get diagramIssueDirective => '%%{ }%% zuzentarau bat du.';
  @override
  String get diagramIssueFrontMatter => 'Goiburu-bloke bat du (---).';
  @override
  String get diagramIssueStyling =>
      'Estilo-lerro bat du, editoreak formateatzen duenarekin lotu ezin duena '
      '(class edo linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Editoreak gorde ezin duen subgraph bat du: lehendik erabilitako izena '
      'duena, hutsik egonda gezi bat jasotzen duena, edo subgraph guztietatik '
      'kanpoko norabide bat.';
  @override
  String get diagramIssueBlock =>
      'Bere blokearekin bat ez datorren else, and, option edo end bat du.';
  @override
  String get diagramIssueGroup =>
      'Hutsik dagoen box bat du, edo elkarren ondoko parte-hartzaileez gain '
      'beste zerbait duena.';
  @override
  String get diagramIssueLifeline =>
      'Parte-hartzaile bat bidean sortzen edo suntsitzen da (create edo '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Eskuragarritasun-testua du, editoreak gordetzen ez duena.';
  @override
  String get diagramIssueEdge =>
      'Gezi bat editoreak eskaintzen ez duen estilo batean idatzita dago.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Zerbait birritan definituta dago, bi modu desberdinetan.';
  @override
  String get diagramIssueMessageArrow =>
      'Mezu batek editoreak eskaintzen ez duen gezi bat erabiltzen du.';
  @override
  String get diagramIssueNotePlacement =>
      'Ohar bat parte-hartzaileen gainean editoreak eskaintzen ez duen moduan '
      'dago jarrita.';
  @override
  String get diagramIssueIdentifier =>
      'Identifikatzaile bat ezin da dagoen bezala gorde.';
  @override
  String get diagramIssueValue =>
      'Sektore baten balioa ez da zero baino handiagoa.';
  @override
  String get diagramIssueUnknownStatement =>
      'Editoreak ez du ezagutzen instrukzio hau.';
  @override
  String get diagramIssueSyntaxError =>
      'Mermaid-ek ezin du lerro hau irakurri.';
  @override
  String get diagramIssueWrongKind =>
      'Ez dago inprimakirik diagrama mota honetarako.';
  @override
  String get diagramIssueNotEquivalent =>
      'Editoreak ezin izan du diagrama hau marraztuta dagoen bezala berriro '
      'idatzi.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Kurtsorea sektore-diagrama, fluxu-diagrama edo sekuentzia-diagrama '
      'batean behar du';
  @override
  String get commandNeedReadsAloud => 'Ozen irakur dezakeen gailu bat behar du';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      '$page. orria, $pages guztira · %$percent';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      '$first.–$last. orriak, $pages guztira · %$percent';
  @override
  String get comicLookTitle => 'Komikien itxura';
  @override
  String get comicMoreTooltip => 'Komiki honetarako gehiago';
  @override
  String get comicProgressHint => 'Sakatu edo arrastatu orri batera joateko';
  @override
  String get comicAppliesTo => 'Hauei aplikatzen zaie';
  @override
  String get comicScopeThis => 'Komiki hau';
  @override
  String get comicScopeLibrary => 'Liburutegi honetako komiki guztiak';
  @override
  String get comicScopeDevice => 'Kanpotik irekitako komiki guztiak';
  @override
  String comicScopeThisHint(String name) =>
      '$name: aukera hauek hemen bakarrik balio dute.';
  @override
  String get comicScopeLibraryHint =>
      'Liburutegi honetako komiki bakoitzaren abiapuntua.';
  @override
  String get comicScopeDeviceHint =>
      'Liburutegi batetik kanpo irekitako komiki bakoitzaren abiapuntua, gailu '
      'honetan.';
  @override
  String get comicModeTitle => 'Irakurketa';
  @override
  String get comicModePages => 'Orri bat aldiz';
  @override
  String get comicModeStream => 'Jario jarraitua';
  @override
  String get comicWidthTitle => 'Orrien zabalera';
  @override
  String get comicWidthAutomatic => 'Automatikoa';
  @override
  String get comicWidthCustom => 'Pertsonalizatua';
  @override
  String get comicWidthWindow => 'Leiho osoa';
  @override
  String get comicWidthHint =>
      'Pantaila estuago batean, orriek bete egiten dute.';
  @override
  String get comicAxisTitle => 'Orriak pasatzen dira';
  @override
  String get comicAxisHorizontal => 'Horizontalki';
  @override
  String get comicAxisVertical => 'Bertikalki';
  @override
  String get comicDirectionTitle => 'Norabidea';
  @override
  String get comicDirectionLtr => 'Ezkerretik eskuinera';
  @override
  String get comicDirectionRtl => 'Eskuinetik ezkerrera';
  @override
  String get comicSpreadsTitle => 'Orri bikoitzak';
  @override
  String get comicSpreadsNever => 'Inoiz ez';
  @override
  String get comicSpreadsWide => 'Pantaila zabalean';
  @override
  String get comicSpreadsAlways => 'Beti';
  @override
  String get comicCoverAloneTitle => 'Azala bakarrik';
  @override
  String get comicCoverAloneHint =>
      'Bikoteak orri bat lekuz aldatzen ditu, orri bikoitzak bat etortzen ez '
      'badira.';
  @override
  String get comicRecognisedManga => 'ComicInfo-tik manga gisa ezagutua';
  @override
  String get comicRecognisedWebtoon => 'Webtoon gisa ezagutua';
  @override
  String get comicRecognisedStrips => 'Bere orriak zerrenda luzeak dira';
  @override
  String get comicUseLibraryLook => 'Erabili liburutegiaren itxura';
  @override
  String get comicUseDeviceLook => 'Erabili kanpotik irekitako komikien itxura';
  @override
  String get comicLookSubtitle => 'Orriak edo jarioa, norabidea, gaia';
  @override
  String comicPageLabel(int page) => '$page. orrialdea';
  @override
  String get comicCopyAreaLink => 'Kopiatu eremu honetarako esteka';
  @override
  String get annotationPictureHint =>
      'Irudia oharrean sartzen da, eranskinen biltegian '
      'gordeta, hona itzultzeko estekarekin.';
  @override
  String get annotationPictureFailed =>
      'Ezin izan da irudirik sortu ohar honetarako.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalogoak';
  @override
  String get shelfYourLibrary => 'zure liburutegia';
  @override
  String get featureOffCatalogs =>
      'Itzalita: liburutegiaren beraren liburuak bakarrik';
  @override
  String get shelfAddCatalog => 'Gehitu katalogoa';
  @override
  String get shelfNoCatalogs =>
      'Oraindik ez dago katalogorik. Gehitu bat bere liburuak arakatzeko.';
  @override
  String get catalogEdit => 'Editatu';
  @override
  String get catalogEditTitle => 'Katalogoa editatu';
  @override
  String get catalogRemove => 'Kendu';
  @override
  String catalogRemoveTitle(String name) => '«$name» kendu?';
  @override
  String get catalogRemoveBody =>
      'Katalogoa liburutegitik kentzen da gailu guztietan, eta bere pasahitza '
      'gailu honetatik. Dagoeneko deskargatutako liburuak mantentzen dira.';
  @override
  String get catalogAddressLabel => 'Katalogoaren helbidea';
  @override
  String get catalogName => 'Izena';
  @override
  String get catalogPasswordNote =>
      'Pasahitza gailu honetan geratzen da, sistemaren biltegi seguruan. '
      'Katalogoaren izena, helbidea eta erabiltzailea liburutegiarekin '
      'bidaiatzen dute: beste gailuek pasahitza bakarrik eskatzen dute.';
  @override
  String get catalogTry => 'Probatu';
  @override
  String get catalogAdd => 'Gehitu';
  @override
  String get catalogPlainWarning =>
      'Helbidea http:// da: pasahitza eta liburuak enkriptatu gabe bidaiatzen '
      'dute. Etxeko sare batean edo VPN batean ondo dago.';
  @override
  String catalogFound(String title) => 'OPDS katalogoa: «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS katalogoa: «$title». Erabiltzailea eta pasahitza eskatzen ditu.';
  @override
  String get catalogNeedsCredentials =>
      'Katalogoak erabiltzailea eta pasahitza eskatzen ditu.';
  @override
  String get catalogCredentialsRefused =>
      'Katalogoak ez ditu erabiltzaile eta pasahitz hauek onartu.';
  @override
  String get catalogNotOpds =>
      'Helbide honek erantzuten du, baina ez OPDS katalogo batekin.';
  @override
  String get catalogNotFound => 'Helbide honetan ez dago ezer.';
  @override
  String get catalogUnreachable => 'Ezin izan da katalogoarekin konektatu.';
  @override
  String get catalogAddressEmpty => 'Idatzi katalogoaren helbidea.';
  @override
  String get catalogAddressScheme =>
      'Helbidea http:// edo https:// bidez hasi behar da.';
  @override
  String get catalogAddressCredentials =>
      'Ez jarri erabiltzailea eta pasahitza helbidean: bere eremuak dituzte.';
  @override
  String get catalogAddressInvalid => 'Hau ez da web-helbide bat.';
  @override
  String catalogPasswordTitle(String name) => '«$name» katalogoaren pasahitza';
  @override
  String catalogPasswordPrompt(String user) =>
      'Gailu honek ez du oraindik $user erabiltzailearen pasahitzik. Hemen '
      'geratuko da, sistemaren biltegi seguruan.';
  @override
  String get catalogEnterPassword => 'Sartu pasahitza';
  @override
  String get catalogBack => 'Atzera';
  @override
  String get catalogSearchHint => 'Bilatu katalogoan';
  @override
  String get catalogEmpty => 'Hemen ez dago ezer.';
  @override
  String get catalogMoreFailed => 'Ezin izan da hurrengo orria kargatu.';
  @override
  String get catalogStateDrm => 'DRM bidez babestua: Nimanek ezin du ireki';
  @override
  String get catalogStateNoFormat => 'Nimanek ireki dezakeen formaturik ez';
  @override
  String catalogDownloading(String percent) => 'Deskargatzen $percent%';
  @override
  String get catalogDownloadingUnknown => 'Deskargatzen…';
  @override
  String get catalogFormats => 'Formatua';
  @override
  String get catalogFormatNoOpen => 'ez da Niman-en irekitzen';
  @override
  String catalogFromCatalog(String name) => '$name katalogotik';
  @override
  String get catalogDownloadIntoLibrary => 'Deskargatu liburutegira';
  @override
  String get tabShelf => 'Liburuak';
  @override
  String get shelfInLibrary => 'Liburutegian';
  @override
  String shelfFromCatalog(String name) => '$name katalogotik';
  @override
  String get shelfFromACatalog => 'katalogo batetik';
  @override
  String get shelfReading => 'Irakurtzen';
  @override
  String get shelfAll => 'Denak';
  @override
  String get shelfFound => 'Aurkituak';
  @override
  String get shelfUnread => 'Irakurri gabeak';
  @override
  String get shelfRead => 'Irakurriak';
  @override
  String get shelfComics => 'Komikiak';
  @override
  String get shelfKind => 'Formatua';
  @override
  String get shelfState => 'Irakurketa-egoera';
  @override
  String get shelfRating => 'Balorazioa';
  @override
  String get shelfRatingAny => 'Edozein balorazio';
  @override
  String get shelfRated => 'Baloratuak';
  @override
  String get shelfUnrated => 'Baloratu gabeak';
  @override
  String shelfStarsAtLeast(int stars) => '$stars izar edo gehiago';
  @override
  String shelfStars(int stars) => '5 izarretik $stars';

  @override
  String shelfChapters(int count) => '$count kap.';
  @override
  String get shelfWithReview => 'Iritziarekin';
  @override
  String get shelfWithHighlights => 'Nabarmenduekin';
  @override
  String get shelfOrigin => 'Jatorria';
  @override
  String get shelfOriginAny => 'Edozein jatorri';
  @override
  String get shelfInFolderOnly => 'Karpetan soilik';
  @override
  String get shelfAuthor => 'Egilea';
  @override
  String get shelfAuthorAny => 'Edozein egile';
  @override
  String get shelfSeries => 'Saila';
  @override
  String get shelfSeriesAny => 'Edozein sail';
  @override
  String get shelfFindName => 'Bilatu izen bat';
  @override
  String get shelfYourRating => 'Zure balorazioa';
  @override
  String get shelfRatingHint => 'Sakatu berriro hautatutako izarra kentzeko';
  @override
  String get shelfReview => 'Kritika';
  @override
  String get shelfReviewHint => 'Zer iruditu zaizu?';
  @override
  String get shelfReviewWhere =>
      'Liburuaren oharpenen oharraren hasieran gordetzen da';
  @override
  String shelfReadOn(String date) => 'Irakurrita: $date';
  @override
  String get shelfMarkRead => 'Markatu irakurritako gisa';
  @override
  String get shelfMarkUnread => 'Markatu irakurri gabeko gisa';
  @override
  String get shelfReadAgain => 'Irakurri berriro hasieratik';
  @override
  String get shelfBookDetails => 'Liburuari buruz';
  @override
  String get shelfVerdictFailed => 'Ezin izan da liburuaren oharra idatzi';
  @override
  String get shelfSaveCopy => 'Gorde kopia bat…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Huts egin du $total liburutik ${failed}rekin';
  @override
  String get shelfTrashOff =>
      'Zakarrontzia desaktibatuta dago: hemen ezabatutako liburua ezingo '
      'litzateke berreskuratu';
  @override
  String get shelfOpenPlace => 'Ireki lekua';
  @override
  String get shelfSearch => 'Bilatu liburuetan';
  @override
  String get shelfSearchHint => 'Izenburua edo egilea';
  @override
  String get shelfSort => 'Ordenatu honen arabera';
  @override
  String get shelfSortLastRead => 'Azken irakurketa';
  @override
  String get shelfSortUnread => 'Irakurri gabeak lehenik';
  @override
  String get shelfSortTitle => 'Izenburua';
  @override
  String get shelfSortAdded => 'Gehitze-data';
  @override
  String get shelfSortChapters => 'Kapituluak';
  @override
  String get shelfFilters => 'Iragazkiak';
  @override
  String get shelfClearFilters => 'Garbitu iragazkiak';
  @override
  String get shelfNoBooks =>
      'Oraindik ez dago libururik. Liburutegiko EPUB, PDF eta komikiak hemen '
      'agertzen dira.';
  @override
  String get shelfNoMatch => 'Ez dago iragazki hauei dagokien libururik.';
  @override
  String get shelfLoadFailed => 'Ezin izan dira liburuak irakurri.';
  @override
  String get catalogStorageFull => 'Ez dago leku libre gehiagorik gailuan.';
  @override
  String get catalogStorageFailed => 'Ezin da liburutegiaren karpetan idatzi.';
  @override
  String get catalogDownloadNotBook => 'Katalogoak ez du libururik bidali.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» ez da deskargatu. $reason';
  @override
  String get booksFolderDefault => 'Liburuak';
  @override
  String get unknownAuthorFolder => 'Egile ezezaguna';
  @override
  String get catalogDownloadFolderTitle => 'Deskargen karpeta';
  @override
  String get catalogDownloadFolderHint =>
      'Liburuak hemen gordetzen dira, egile bakoitzeko karpeta bat.';
  @override
  String get catalogReadOnline => 'Irakurri linean';
  @override
  String get catalogPageNotPicture => 'Katalogoak ez du irudirik bidali.';
  @override
  String get catalogPagesNotListed =>
      'Katalogoak ez du komiki honen orrialdeen zerrendarik bidali.';
  @override
  String get catalogPublicTitle => 'Katalogo publikoak';
  @override
  String get catalogPublicAdded => 'Gehituta';
  @override
  String get catalogPublicGutenberg =>
      'Jabetza publikoko liburu doakoak, hizkuntza askotan';
  @override
  String get catalogPublicTextos =>
      'Literaturaren klasiko doakoak, gaztelaniaz';
  @override
  String get catalogPublicWolneLektury =>
      'Poloniar literatura doakoa eta eskola-irakurgaiak';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formatua';
  @override
  String get convertHow => 'Nola';
  @override
  String get convertWhere => 'Non';
  @override
  String get convertHowBooks => 'Nola, liburuentzat';
  @override
  String get convertHowFile => 'Fitxategi bat ohar bakoitzeko';
  @override
  String get convertHowFileDetail => 'Azpikarpetak horrela geratzen dira';
  @override
  String get convertHowBook => 'Liburu bat';
  @override
  String get convertHowBookDetail => 'Ohar bakoitza kapitulu bat da';
  @override
  String get convertHowZip => 'Dena zip batean';
  @override
  String get convertHowZipDetail => 'Bidaltzeko fitxategi bakarra';
  @override
  String get convertHowOnePdf => 'PDF bakarra';
  @override
  String get convertHowOnePdfDetail =>
      'Ohar bakoitza orri berri batean, aurkibidea lehenik';
  @override
  String get convertReasonPdfTooLarge =>
      'Oharrak handiegiak dira PDF bakar baterako. Egin zip bat.';
  @override
  String get convertPerChapterBooks => 'Karpeta bat liburu bakoitzeko';
  @override
  String get convertWhereOutsideFiles =>
      'Karpeta berri batean, aukeratzen duzun lekuan';
  @override
  String get convertWhereOutsideMixed =>
      'Oharren fitxategiak bakarrik; liburuak eta web-orriak bibliotekako '
      'ohar bihurtzen dira';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Hemen: $folder · ukitu aldatzeko';
  @override
  String get convertWhereBeside => 'Jatorrizkoen ondoan';
  @override
  String get convertWhereBesideDetail =>
      'Emaitza bakoitza bere fitxategiaren ondoan';
  @override
  String convertLeftOut(String names) =>
      'Bihurtzeko ezer ez, kanpoan utzita: $names';
  @override
  String convertKindNotes(int n) => 'Oharrak: $n';
  @override
  String convertKindBooks(int n) => 'Liburuak: $n';
  @override
  String convertKindPages(int n) => 'Web-orriak: $n';
  @override
  String get convertOriginalsStay =>
      'Jatorrizkoak dauden lekuan geratzen dira.';
  @override
  String get convertCounting => 'Oharrak zenbatzen…';
  @override
  String get convertNoNotes => 'Ez dago hemen bihurtzeko oharrik.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Ezin izan da fitxategia irakurri.';
  @override
  String get convertReasonPrint => 'Ezin izan da orria inprimatu.';
  @override
  String get convertReasonOther => 'Zerbait gaizki atera da fitxategi honekin.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Gelditu';
  @override
  String get convertStopping => 'Gelditzen…';
  @override
  String get convertPaused =>
      'Pausatuta aplikazioa atzeko planoan dagoen bitartean';
  @override
  String get convertPreparing => 'Prestatzen…';
  @override
  String get convertBusy => 'Beste bihurketa bat martxan dago jada.';
  @override
  String get convertReportDone => 'Bihurketa eginda';
  @override
  String get convertReportProblems => 'Fitxategi batzuk ez dira bihurtu';
  @override
  String get convertReportStopped => 'Bihurketa gelditu da';
  @override
  String get convertReportNone => 'Ez da ezer bihurtu';
  @override
  String convertReportConverted(int n) => 'Bihurtuta: $n';
  @override
  String convertReportIn(String place) => 'Hemen: $place';
  @override
  String convertReportFailed(int n) => 'Bihurtu gabe: $n';
  @override
  String convertReportNotReached(int n) => 'Iritsi gabe: $n';
  @override
  String get convertReportDiskFull =>
      'Diskoa beteta dago, beraz gainerakoa ez da bihurtu.';
  @override
  String get convertReportNoEngine =>
      'PDF inprimagailua desagertu da, beraz gainerakoa ez da bihurtu.';
  @override
  String get convertClose => 'Itxi';
  @override
  String get convertNeedsLibrary =>
      'Ireki biblioteka bat fitxategiak bihurtzeko.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Bihurketak huts egin du: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Bihurtu…';
  @override
  String get convertLibraryCommand => 'Bihurtu liburutegia…';
  @override
  String get convertBookCommand => 'Bihurtu liburu bat…';
  @override
  String get convertPageCommand => 'Bihurtu web-orri bat…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Eranskinak';
  @override
  String get attachmentsManage => 'Kudeatu eranskinak';
  @override
  String get attachmentsManageSubtitle =>
      'Liburutegiko fitxategi guztiak, tamainarekin eta erabiltzen dituzten '
      'oharrekin';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? 'Fitxategi $count, $size' : '$count fitxategi, $size';
  @override
  String get attachmentsNone => 'Oraindik ez dago eranskinik';
  @override
  String get attachmentsImages => 'Irudiak';
  @override
  String get attachmentsAudio => 'Audioa';
  @override
  String get attachmentsDocuments => 'Dokumentuak';
  @override
  String get attachmentsOther => 'Bestelakoak';
  @override
  String get attachmentsUnused => 'Erabili gabeak';
  @override
  String get attachmentsDuplicates => 'Bikoiztuak';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Ohar batek erabilia' : '$notes oharrek erabilia';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? 'Ohar $notes' : '$notes ohar';
  @override
  String get attachmentNotUsed => 'Erabili gabe';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? 'Erabili gabeko fitxategi $count, $size'
      : 'Erabili gabeko $count fitxategi, $size';
  @override
  String get attachmentsUnusedNone => 'Fitxategi guztiak erabiltzen dira';
  @override
  String get attachmentsUnusedWait =>
      'Liburutegia oraindik irakurtzen ari da. Erabili gabeko fitxategiak '
      'amaitzean agertuko dira.';
  @override
  String get attachmentsUnusedBooks =>
      'Liburuak, PDFak eta komikiak ez dira inoiz hemen agertzen.';
  @override
  String get attachmentNoUse => 'Ez da erabilerarik aurkitu';
  @override
  String get attachmentsCheckFirst => 'Egiaztatu lehenik';
  @override
  String get attachmentsCheckFirstHint =>
      'Ez dago hona dakarren estekarik, baina ohar batek izena du testuan.';
  @override
  String attachmentNamedIn(String note) => 'Ohar honetan aipatua: $note';
  @override
  String get attachmentNamedInTrash => 'Zakarrontziko ohar batean aipatua';
  @override
  String attachmentsTrashed(int count) => 'Zakarrontzira mugituak: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Fitxategi $count betiko ezabatu ($size)?'
      : '$count fitxategi betiko ezabatu ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Liburutegi honetan zakarrontzia desaktibatuta dago, beraz ezingo dira '
      'berreskuratu. Oharren bertsio zaharrak ez dira egiaztatzen: batek '
      'oraindik aipa ditzake.';
  @override
  String attachmentsKept(int count) =>
      'Gordeak, zerbaitek erabiltzen dituelako: $count';
  @override
  String get attachmentsNotSaved =>
      'Ezin izan da ireki dagoen ohar bat gorde, beraz ez da ezer mugitu.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? 'Talde $groups, $size berreskuratzeko'
      : '$groups talde, $size berreskuratzeko';
  @override
  String get attachmentsDuplicatesHint =>
      'Tamaina bereko fitxategiak irakurri eta alderatu egiten dira.';
  @override
  String get attachmentsDuplicatesFind => 'Bilatu bikoiztuak';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Fitxategiak irakurtzen: $done / $total';
  @override
  String get attachmentsDuplicatesNone => 'Ez dago fitxategi errepikaturik';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count fitxategi berdin, $size bakoitza';
  @override
  String get attachmentKeepOne => 'Gorde bat';
  @override
  String get attachmentsKeepOneHint =>
      'Beste kopiak erabiltzen dituzten oharrek gordetzen duzuna erabiliko '
      'dute, eta kopiak zakarrontzira joango dira.';
  @override
  String get attachmentsStayTitle => 'Kopia batzuk gelditzen dira';
  @override
  String get attachmentUsedElsewhere => 'Oharretatik kanpo erabilia';
  @override
  String get attachmentNameUnsure => 'Ezin da izena bilatu';
  @override
  String get attachmentsUnusedUnread =>
      'Ezin izan dira fitxategi guztiak irakurri, beraz ezin da jakin zein '
      'dauden erabili gabe. Ez da ezer mugitu.';
  @override
  String attachmentFrees(String size) => '$size askatzen ditu';
  @override
  String get attachmentStayLink =>
      'Ezin izan da fitxategirako esteka bat aldatu';
  @override
  String get attachmentStayNamed => 'Testu batek oraindik izena du';
  @override
  String get attachmentStayChanged => 'Jada ez da fitxategi bera';
  @override
  String get attachmentStayFile => 'Ezin izan da fitxategia mugitu';
  @override
  String attachmentsUndoLeft(int count) => 'Leheneratu ezin direnak: $count';
  @override
  String attachmentsUnread(int count) => 'Irakurri ezin direnak: $count';

  @override
  String get renameRulesTitle => 'Aldatu izena arauekin';

  @override
  String get renameRulesHint => 'Arauak goitik behera aplikatzen dira.';

  @override
  String get renameRulesRecipe => 'Errezeta';

  @override
  String get renameRulesRecipeDateFirst => 'Data hasieran';

  @override
  String get renameRulesRecipeNumbered => 'Zenbakitu ordenan';

  @override
  String get renameRulesRecipeAuthorFirst => 'Egilea hasieran';

  @override
  String get renameRulesRecipeNone => 'Araurik ez';

  @override
  String get renameRulesRecipeSave => 'Gorde errezeta gisa';

  @override
  String get renameRulesRecipeDelete => 'Ezabatu errezeta';

  @override
  String get renameRulesRuleClean => 'Garbitu';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Maiuskulak';

  @override
  String get renameRulesRuleNumber => 'Zenbakitzea';

  @override
  String get renameRulesCleanUnderscores => 'Azpimarrak zuriune';

  @override
  String get renameRulesCleanSpaces => 'Soberako zuriuneak';

  @override
  String get renameRulesCleanCopies => 'Kopien «(1)»';

  @override
  String get renameRulesCleanAccents => 'Azentuak';

  @override
  String get renameRulesDateFormat => 'Idatzi honela';

  @override
  String get renameRulesDateNone => 'Kendu';

  @override
  String get renameRulesPlace => 'Non';

  @override
  String get renameRulesPlaceStart => 'Hasieran';

  @override
  String get renameRulesPlaceEnd => 'Amaieran';

  @override
  String get renameRulesPlaceStay => 'Dagoen lekuan';

  @override
  String get renameRulesCaseSentence => 'Lehen letra maiuskulaz';

  @override
  String get renameRulesCaseTitle => 'Hitz Bakoitza Maiuskulaz';

  @override
  String get renameRulesCaseLower => 'dena minuskulaz';

  @override
  String get renameRulesCaseUpper => 'DENA MAIUSKULAZ';

  @override
  String get renameRulesFindBroken =>
      'Adierazpena ez dago osorik: araua zain dago.';

  @override
  String get renameRulesTooSlow => 'Adierazpenak gehiegi irauten du: aldatu.';

  @override
  String get renameRulesNumberFrom => 'Hasi hemendik';

  @override
  String get renameRulesNumberDigits => 'Digituak';

  @override
  String get renameRulesTwins => 'Bi fitxategik izen bera izango balute';

  @override
  String get renameRulesTwinsNumber => 'Gehitu 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Utzi aurreko izena';

  @override
  String get renameRulesTwinNumbered => 'Izena hartuta: zenbakituta';

  @override
  String get renameRulesTwinLeft => 'Izena hartuta: bere horretan';

  @override
  String renameRulesLinksFollow(int count) =>
      'Jarraituko duten estekak: $count';

  @override
  String get renameRulesNothing => 'Ez da izenik aldatzen';

  @override
  String renameRulesDone(int count) => 'Izena aldatuta: $count';

  @override
  String get renameRulesUndoAll => 'Desegin dena';

  @override
  String get renameRulesUndone => 'Izenak lehen bezala daude.';

  @override
  String get renameRulesRules => 'Arauak';

  @override
  String get renameRulesExample => 'Adibide batetik';

  @override
  String get renameRulesExampleHint =>
      'Idatzi izen bat nahi duzun bezala: Nimanek hori ematen duten '
      'arauak aurkituko ditu.';

  @override
  String get renameRulesExampleAnother => 'Beste adibide bat';

  @override
  String get renameRulesExampleFound => 'Aurkitutako arauak';

  @override
  String get renameRulesExampleNone =>
      'Ez dago izen hau ematen duen araurik: fitxategi honetarako '
      'bakarrik da.';

  @override
  String get renameRulesExampleEdit => 'Editatu arauak';

  @override
  String get renameRulesEmpty =>
      'Araurik ez: aukeratu errezeta bat edo gehitu bat.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman zerbitzaria';
  @override
  String get srvPreview =>
      'Niman zerbitzaria berria da: badabil, baina oraindik proban dago. Zure '
      'fitxategiak beti bezala gailu bakoitzean daude; gorde babeskopia bat.';
  @override
  String get srvAddress => 'Helbidea edo esteka';
  @override
  String get srvAddressAbout =>
      'Zure zerbitzariaren helbidea, edo eman dizuten esteka bat: gonbidapen '
      'bat, edo zure beste gailu batean sortutakoa.';
  @override
  String get srvContinue => 'Jarraitu';
  @override
  String get srvSetupAbout =>
      'Zerbitzari hau berria da. Abiaraztean konfigurazio-kode bat erakutsi '
      'zuen: sartzen duena zerbitzariaren jabe izango da.';
  @override
  String get srvSetupCode => 'Konfigurazio-kodea';
  @override
  String get srvYourName => 'Zure izena, besteek ikusten duten bezala';
  @override
  String get srvRecoverAbout =>
      'Zerbitzari hau erabiltzen ari dira jada. Gailu honekin sartzeko, sortu '
      'esteka bat zure beste gailu batean (Sinkronizazioa, «Zure gailuak», '
      '«Gehitu gailu bat») edo idatzi hemen berreskuratze-kodea.';
  @override
  String srvInvited(String from, String title) =>
      '$from(e)k «$title» partekatzen du zurekin';
  @override
  String get srvJoinMerges =>
      'Liburutegi honetan dagoena eta zerbitzarian dagoena bat egiten dira. '
      'Ez da ezer ezabatzen: fitxategi bat desberdina bada, zuk aukeratzen '
      'duzu.';
  @override
  String get srvChooseLibrary => 'Zein liburutegi';
  @override
  String get srvNewLibrary => 'Liburutegi hau, berria zerbitzarian';
  @override
  String srvCopiedLibrary(String path) =>
      'Liburutegiaren kopia bat, zegoen bezala: $path';
  @override
  String get srvRecoveryTitle => 'Berreskuratze-kodea';
  @override
  String get srvRecoveryBody =>
      'Zure oharrak zifratuta daude eta zerbitzariak ezin ditu ireki. Gailu '
      'guztiak galtzen badituzu, kode hau da itzultzeko bide bakarra. Idatzi '
      'paperean; duenak dena irakur dezake.';
  @override
  String get srvRecoveryKept => 'Idatzita daukat';
  @override
  String get srvRecoveryAbout =>
      'Itzultzeko bide bakarra, gailu guztiak galtzen badituzu';
  @override
  String get srvRecoveryMissing =>
      'Oraindik idatzi gabe: hura gabe, gailuak galtzea zerbitzarian dagoena '
      'galtzea da';
  @override
  String get srvLinkQr => 'Esteka QR kode gisa';
  @override
  String get srvRoleOwner => 'Jabea';
  @override
  String get srvRoleOwnerAbout =>
      'Irakurri, idatzi eta beste nor dagoen erabakitzen du';
  @override
  String get srvRoleEditor => 'Idatz dezake';
  @override
  String get srvRoleEditorAbout => 'Dena irakurri eta aldatzen du';
  @override
  String get srvRoleReader => 'Irakur dezake';
  @override
  String get srvRoleReaderAbout => 'Irakurtzen du, eta ezin du ezer aldatu';
  @override
  String get srvPeople => 'Pertsonak';
  @override
  String srvYou(String name) => '$name (zu)';
  @override
  String get srvThroughLibrary => 'liburutegitik';
  @override
  String get srvInvite => 'Gonbidatu norbait';
  @override
  String get srvInviteAbout =>
      'Pertsona batentzako esteka, hiru egunez balio du';
  @override
  String get srvInviteRole => 'Zer egin dezake?';
  @override
  String srvInviteTitle(String title) => '«$title» liburutegirako gonbidapena';
  @override
  String get srvInviteBody =>
      'Bidali esteka hau pertsona bakar bati: behin funtzionatzen du, hiru '
      'eguneko epean. Niman-en itsasten da, Sinkronizazioa, Niman zerbitzaria '
      'atalean.';
  @override
  String get srvChangeRole => 'Aldatu zer egin dezakeen';
  @override
  String srvRemovePersonTitle(String name) => '$name kendu?';
  @override
  String get srvRemovePersonBody =>
      'Hemendik aurrera ez du ezer berririk jasoko. Bere gailuetan duena han '
      'geratzen da.';
  @override
  String get srvLeave => 'Utzi liburutegi hau';
  @override
  String get srvLeaveAbout =>
      'Ez da gehiago gailu honekin sinkronizatuko. Hemengo zure fitxategiak '
      'geratzen dira.';
  @override
  String get srvDevices => 'Zure gailuak';
  @override
  String get srvDevicesAbout => 'Gehitu beste bat, edo kendu galdu duzuna';
  @override
  String get srvThisDevice => 'Gailu hau';
  @override
  String get srvUnnamedDevice => 'Izenik gabeko gailua';
  @override
  String srvSeen(String when) => 'Azkenekoz hemen: $when';
  @override
  String get srvAddDevice => 'Gehitu gailu bat';
  @override
  String get srvAddDeviceAbout =>
      'Zure beste gailu batentzako esteka, ordu erdiz balio du';
  @override
  String get srvAddDeviceBody =>
      'Ireki Niman beste gailuan, Sinkronizazioa, Niman zerbitzaria atalean, '
      'eta itsatsi esteka hau, edo fokatu kamerarekin. Zerbitzarian duzun '
      'guztirako sarbidea ematen du: ez bidali inori.';
  @override
  String get srvRemoveDevice => 'Kendu gailu hau';
  @override
  String get srvRemoveDeviceBody =>
      'Ezin izango da gehiago sinkronizatu, eta zure gakoak aldatzen dira. '
      'Berreskuratze-kode berria jasoko duzu: zaharrak balioa galtzen du.';
  @override
  String get srvConnected => 'Konektatuta';
  @override
  String get srvNotConnected => 'Konektatu gabe';
  @override
  String get srvSharedFolder => 'Partekatutako karpeta';
  @override
  String get srvSharedNote => 'Partekatutako oharra';
  @override
  String get srvShareAction => 'Partekatu…';
  @override
  String get srvShare => 'Partekatu';
  @override
  String srvShareTitle(String name) => '«$name» partekatu?';
  @override
  String get srvShareFolderBody =>
      'Zure liburutegian dagoen lekuan geratzen da, barruan duen guztiarekin. '
      'Gero jendea gonbidatzen duzu, bakoitza irakurtzera edo idaztera.';
  @override
  String get srvShareNoteBody =>
      'Zure liburutegian dagoen lekuan geratzen da, eta erakusten dituen '
      'irudiak berarekin doaz. Gero jendea gonbidatzen duzu, bakoitza '
      'irakurtzera edo idaztera.';
  @override
  String get srvUnshare => 'Utzi partekatzeari';
  @override
  String get srvUnshareAbout =>
      'Beste guztiek sarbidea galtzen dute; beren gailuetan dutena han '
      'geratzen da. Zure liburutegian ez da ezer aldatzen.';
  @override
  String get srvPage => 'Zerbitzariaren orria';
  @override
  String get srvPageAbout =>
      'Zerbitzariaren egoera, estatistikak eta ezarpenak, nabigatzailean';
  @override
  String get srvLiveTitle => 'Idatzi elkarrekin zuzenean';
  @override
  String get srvLiveAbout =>
      'Ohar bat bi lekutan irekita dagoenean, bakoitzak bestearen letrak eta '
      'kurtsorea ikusten ditu';
  @override
  String srvLiveWith(String names) => 'Hemen orain: $names';
  @override
  String get srvReadOnly => 'Ohar hau irakur dezakezu, ez aldatu';
  @override
  String get srvPlainTitle => 'Kopia irakurgarria zerbitzarian';
  @override
  String get srvPlainAbout =>
      'Zerbitzariak fitxategiak karpeta batean ere idazten ditu, irekitzeko '
      'eta babeskopiak egiteko. Zerbitzaria kudeatzen duenak irakur ditzake.';
  @override
  String get srvPlainOff =>
      'Karpeta zerbitzaritik ezabatzen da, eta liburutegiak gako berria '
      'jasotzen du.';
  @override
  String get srvVersions => 'Zerbitzarian';
  @override
  String get srvVersionsAbout => 'Gailu guztietako bertsioak';
  @override
  String get srvDeleted => 'Zerbitzarian ezabatuak';
  @override
  String get srvDeletedAbout =>
      'Edozein gailutatik ezabatutako fitxategiak, berreskuratzeko';
  @override
  String srvRestored(String path) => 'Leheneratuta: $path';
  @override
  String get srvEraseBody =>
      'Fitxategia eta haren bertsio guztiak zerbitzaritik ezabatzen dira, eta '
      'inork ezin ditu berreskuratu.';
  @override
  String get srvNothing => 'Hemen ez dago ezer';
  @override
  String get srvErrorOffline => 'Zerbitzariak ez du erantzuten.';
  @override
  String get srvErrorNoAccount =>
      'Zerbitzariak ez du gailu hau ezagutzen, edo jada ez.';
  @override
  String get srvErrorLinkGone =>
      'Esteka hau erabilita dago, edo zaharregia da. Eskatu beste bat.';
  @override
  String get srvErrorWrongCode => 'Kode honek ez du balio, edo jada ez.';
  @override
  String get srvErrorWrongRecovery =>
      'Hau ez da zerbitzari honen berreskuratze-kodea.';
  @override
  String get srvErrorAlreadySetUp => 'Zerbitzari honek badu jabea.';
  @override
  String get srvErrorAlreadyIn => 'Barruan zaude jada.';
  @override
  String get srvErrorLastOwner =>
      'Gutxienez jabe bat egon behar da. Egin lehenik beste norbait jabe.';
  @override
  String get srvErrorCreating =>
      'Zerbitzari honetan jabeak bakarrik gehi ditzake liburutegiak. Eskatu '
      'gonbidapen bat.';
  @override
  String get srvErrorFull => 'Liburutegiak ez du leku gehiagorik zerbitzarian.';
  @override
  String get srvErrorSharedAlready =>
      'Barruko zerbait partekatuta dago jada. Utzi lehenik hura partekatzeari.';
  @override
  String get srvErrorRights => 'Hemen ezin duzu hori egin.';
  @override
  String get srvErrorVersion =>
      'Aplikazioaren eta zerbitzariaren bertsioak urrunegi daude. Eguneratu '
      'zaharrena.';
  @override
  String get srvErrorNotAServer =>
      'Helbide honetan ez dago Niman zerbitzaririk.';
  @override
  String srvErrorOther(String why) => 'Ez du funtzionatu: $why';
  @override
  String get sealTitle => 'Zifratzea gailu honetan';
  @override
  String get sealAbout =>
      'Liburutegi honetako fitxategiak zifratuta daude gailu honetan, eta '
      'Niman-ek bakarrik irekitzen ditu, pasahitz batekin.';
  @override
  String get sealAboutOthers =>
      'Beste programek ezin dituzte hemen gehiago ireki, eta fitxategien eta '
      'karpeten izenak oraindik irakur daitezke. Zure beste gailuak eta '
      'zerbitzaria ez dira aldatzen.';
  @override
  String get sealAboutForget =>
      'Pasahitzik gabe inork ezin izango ditu fitxategi hauek berriro ireki. '
      'Idatzi nonbait.';
  @override
  String get sealAboutLess =>
      'Widgetek ez dute liburutegi honetako ezer erakusten, eta oroigarriek '
      'ez dute esaten zeri buruzkoak diren.';
  @override
  String get sealAgain => 'Pasahitza berriro';
  @override
  String get sealDiffer => 'Bi pasahitzak ez dira berdinak.';
  @override
  String get sealShort => 'Erabili gutxienez 8 karaktere.';
  @override
  String get sealWrong => 'Hori ez da pasahitza.';
  @override
  String get sealKeep => 'Ireki galdetu gabe gailu honetan';
  @override
  String get sealKeepAbout =>
      'Sistemak gordetzen du gakoa. Gailu hau erabil dezakeenak liburutegia '
      'ireki dezake.';
  @override
  String get sealStart => 'Zifratu liburutegia';
  @override
  String get sealWorking => 'Fitxategiak zifratzen';
  @override
  String get sealOpening => 'Zifratzea kentzen';
  @override
  String get sealWait =>
      'Utzi Niman irekita. Eteten bada, ez da ezer galtzen: liburutegia '
      'irekitzen den hurrengoan jarraituko du.';
  @override
  String sealProgress(String done, String all) => '$done / $all fitxategi';
  @override
  String get sealDone => 'Liburutegia zifratuta dago.';
  @override
  String get sealUndone => 'Liburutegia ez dago jada zifratuta.';
  @override
  String sealLeft(String files) =>
      'Fitxategi hauek ezin izan dira aldatu eta zeuden bezala daude: $files';
  @override
  String sealAsk(String name) => '«$name» zifratuta dago';
  @override
  String get sealOthers => 'Beste liburutegiak';
  @override
  String get sealLock => 'Blokeatu orain';
  @override
  String get sealLockAbout =>
      'Liburutegia ixten du, eta pasahitza eskatzen du hurrengoan';
  @override
  String get sealChange => 'Aldatu pasahitza';
  @override
  String get sealNew => 'Pasahitz berria';
  @override
  String get sealChanged => 'Pasahitza aldatu da.';
  @override
  String get sealStop => 'Kendu zifratzea';
  @override
  String get sealStopAbout =>
      'Gailu hau erabil dezakeenak berriro irakur ditzake fitxategiak.';
  @override
  String get sealReminder => 'Oroigarri bat';
  @override
  String get sealReminderAbout => 'Ireki Niman irakurtzeko.';
  @override
  String get sealCopied =>
      'Hau kopia irakurgarri bat da: bertan aldatzen duzuna ez da '
      'liburutegira itzultzen.';
  @override
  String srvOutside(String files) =>
      'Bertako oharrek ez dauden fitxategiak erakusten dituzte: $files. '
      'Partekatzen duzunek ez lituzkete ikusiko.';
  @override
  String get srvBringIn => 'Eraman bertara eta partekatu';
  @override
  String get srvShareWithout => 'Partekatu horiek gabe';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” partekatuta dago: bertako guztiek ikusiko dute hara eramaten '
      'duzuna.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” partekatuta dago: hortik ateratzen duzuna desagertu egiten '
      'da partekatzen duzunentzat.';
  // End of the sync server.
}
