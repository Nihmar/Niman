// The Icelandic strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class IcelandicStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'janúar',
    'febrúar',
    'mars',
    'apríl',
    'maí',
    'júní',
    'júlí',
    'ágúst',
    'september',
    'október',
    'nóvember',
    'desember',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mar',
    'apr',
    'maí',
    'jún',
    'júl',
    'ágú',
    'sep',
    'okt',
    'nóv',
    'des',
  ];
  @override
  List<String> get weekdayNames => const [
    'mánudagar',
    'þriðjudagar',
    'miðvikudagar',
    'fimmtudagar',
    'föstudagar',
    'laugardagar',
    'sunnudagar',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'mán',
    'þri',
    'mið',
    'fim',
    'fös',
    'lau',
    'sun',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Korpur';
  @override
  String get trashOpenTitle => 'Opna korpuna';
  @override
  String get trashUseTitle => 'Nota korpuna';
  @override
  String get trashSubtitle => 'Ef slökkt er á þessu er eyðing endanleg';
  @override
  String get trashAutoEmptyTitle => 'Tæma korpu sjálfkrafa';
  @override
  String get trashAutoEmptySubtitle =>
      'Eldri eyðingar hverfa endanlega þegar safnið er opnað';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Aldrei'
      : days == 1
      ? '1 dagur'
      : '$days dagar';
  @override
  String get debugLogsTitle => 'Aflausningarskrá';
  @override
  String get debugLogsSubtitle => 'Skrar atburði forritins í minnisbuffer';
  @override
  String get lineNumbersTitle => 'Línurit';
  @override
  String get lineNumbersSubtitle => 'Sýnir dálkinn með línuröðunum í ritaranum';
  @override
  String get readableLineLengthTitle => 'Læsileg línulengd';
  @override
  String get readableLineLengthSubtitle =>
      'Halda texta minnispunkts í miðjuðum dálki í stað allrar breiddar '
      'gluggans';
  @override
  String get noteColumnWidthTitle => 'Breidd dálks';
  @override
  String get noteColumnWidthSubtitle =>
      'Hversu breiður dálkur minnispunktsins er; 100% er sjálfgefið';
  @override
  String get keyboardOnOpenTitle => 'Lyklaborð við opnun';
  @override
  String get keyboardOnOpenSubtitle =>
      'Sýnir lyklaborðið um leið og minnismiði opnast. Ef slökkt er á þessu, '
      'við fyrstu snertingu.';
  @override
  String get editorKindSource => 'Markdown upprunatexti';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Textinn með táknum sínum, svo sem # og **';
  @override
  String get editorKindWysiwygSubtitle => 'Forsniðinn texti, breytt á staðnum';
  @override
  String get editorKindLastOn =>
      'Að minnsta kosti einn ritill þarf að vera virkur';
  @override
  String get settingsFolderToCreate => 'búa til';
  @override
  String get settingsFolderOnUse =>
      'Mappa sem vantar er búin til þegar hennar er fyrst þörf.';
  @override
  String get settingsFolderIsFile => 'Til er skrá með þessu heiti';
  @override
  String get settingsFolderUnreadable => 'Ekki hægt að lesa';
  @override
  String get settingsSearchHint => 'Leita í stillingum';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 stilling fannst' : '$count stillingar fundust';
  @override
  String get settingsSearchNothing =>
      'Engin stilling heitir þetta. Prófaðu styttra orð eða opnaðu:';
  @override
  String get settingsSearchFeaturesHint => 'Allt sem hægt er að kveikja á';
  @override
  String get settingsWordsThemes =>
      'dökkt, ljóst, dökkt þema, næturstilling, nótt, litir';
  @override
  String get settingsWordsTextSize =>
      'stór texti, lítill texti, aðdráttur, stækka, stærri stafir';
  @override
  String get settingsWordsSpelling =>
      'stafsetning, innsláttarvillur, villur, rautt undirstrik';
  @override
  String get settingsWordsSync =>
      'öryggisafrit, ský, lykilorð, aðgangur, önnur tæki';
  @override
  String get settingsWordsShortcuts =>
      'lyklar, lyklasamsetningar, flýtilyklar, lyklaborð';
  @override
  String get settingsWordsFolders =>
      'slóð, staðsetning, hvar skrár eru vistaðar';
  @override
  String get settingsWordsClock => 'klukka, tími';
  @override
  String get settingsWordsTray => 'lágmarka, bakgrunnur, tákn, lokunarhnappur';
  @override
  String get settingsWordsFeatures =>
      'forstilling, kveikja, slökkva, fela, einfalda';
  @override
  String get settingsWordsAbout =>
      'um forritið, útgáfa, upplýsingar, hjálp, tilkynna vandamál';
  @override
  String get settingsWordsProperties => 'lýsigögn, haus, reitir';
  @override
  String get settingsWordsOcr => 'skanna, ljósmynd, texti úr myndum';
  @override
  String get settingsWordsTranscription =>
      'rödd, upplestur, tal í texta, upptaka';
  @override
  String get settingsWordsTrash =>
      'endurheimta, eyddir minnismiðar, gamlar útgáfur';
  @override
  String get settingsWordsReminders => 'tilkynningar, viðvaranir, vekjari';
  @override
  String get settingsWordsNavigation =>
      'neðri stika, flipar, valmynd, upphafssíða';
  @override
  String get settingsWordsStudy =>
      'minnisspjöld, dreifð endurtekning, stokkar, upprifjun';
  @override
  String get settingsWordsIndex =>
      'gera við, minnismiðar sem vantar, leitin finnur ekkert';
  @override
  String get settingsWordsDictionaries =>
      'merking, skilgreining, fletta upp orði, orðaforði';
  @override
  String get settingsToggleOn => 'Kveikt';
  @override
  String get settingsToggleOff => 'Slökkt';
  @override
  String settingTurnOnFirst(String setting) => 'Kveiktu fyrst á „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Skipta yfir í WYSIWYG ritara';
  @override
  String get switchToSourceTooltip => 'Skipta yfir í Markdown upprunatexta';
  @override
  String get switchToSourceLabel => 'Kóði';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Útlit og lestur';
  @override
  String get settingsSectionEditor => 'Ritari';
  @override
  String get settingsEditorLook => 'Útlit ritarans';
  @override
  String get settingsEditorTidy => 'Tiltekt í Markdown';
  @override
  String get settingsSectionReminders => 'Minnisbrot';
  @override
  String get keyboardShortcutsTitle => 'Lyklaborðssnarstæður';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bókasafn $name';
  @override
  String get settingsGroupLibraryHint => 'gildir eingöngu fyrir þetta bókasafn';
  @override
  String get settingsGroupAppHint => 'gildir fyrir öll bókasöfn';
  @override
  String get settingsAreaGeneral => 'Almennt';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Tungumál, tilkynningasvæði, uppfærslur' : 'Tungumál, uppfærslur';
  @override
  String get settingsAreaHelp => 'Hjálp og upplýsingar';
  @override
  String get settingsHelpHint =>
      'Skipanir, Markdown-minnisblað, breytingar, greining';
  @override
  String get settingsAppearanceHint => 'Texti, bækur, teiknimyndasögur';
  @override
  String get settingsSectionDiagnostics => 'Greining';
  @override
  String get settingsAreaJournal => 'Dagbók og dagatal';
  @override
  String get settingsJournalHint => 'Færslur, viðburðir, áminningar';
  @override
  String get settingsAreaIndex => 'Vísir og leit';
  @override
  String get settingsIndexHint => 'PDF-skjöl og bækur, viðgerð á vísinum';
  @override
  String get settingsSectionSearchMisses => 'Ef leitin finnur ekki minnismiða';
  @override
  String get reindexSubtitle =>
      'Les minnismiðana aftur af diski. Prófaðu þetta fyrst.';
  @override
  String get rebuildIndexSubtitle =>
      'Byrjar frá grunni. Ekki er hreyft við minnismiðunum.';
  @override
  String get settingsAreaTransfer => 'Innflutningur, umbreyting, útflutningur';
  @override
  String get settingsSectionImport => 'Innflutningur';
  @override
  String get settingsSectionConvert => 'Umbreyting';
  @override
  String get settingsSectionCalendars => 'Dagatöl';
  @override
  String get settingsScopeDevice => 'aðeins á þessu tæki';
  @override
  String get settingsScopeLibrary => 'fyrir þetta bókasafn, á öllum tækjum';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Mapar og slóðir';
  @override
  String get settingsAreaTrashHistory => 'Korpur og tímará';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Þarf eðlilegt lyklaborð sem er tengt';
  @override
  String get settingsSectionUpdates => 'Uppfærslur';
  @override
  String get autoUpdateTitle => 'Sjálfvirkar uppfærslur';
  @override
  String get autoUpdateSubtitle =>
      'Athuga GitHub Releases við ræsingu og á 6 klst. fresti';
  @override
  String get checkForUpdatesTitle => 'Leita að uppfærslum';
  @override
  String updateAvailableMessage(Object version) => 'Niman $version er fáanlegt';
  @override
  String get updateUpToDate => 'Niman er uppfært';
  @override
  String get updateNoneFound => 'Engin ný útgáfa hefur fundist enn';
  @override
  String get updateCheckFailed => 'Ekki tókst að leita að uppfærslum';
  @override
  String get updateInstallerStarted => 'Uppsetningarforrit ræst';
  @override
  String updateDownloading(Object percent) => 'Sæki… $percent%';
  @override
  String get updateLater => 'Seinna';
  @override
  String get updateInstallPermissionTitle => 'Leyfa uppsetningu uppfærslunnar';
  @override
  String get updateInstallPermissionBody =>
      'Android spyr einu sinni áður en Niman má setja upp eigin uppfærslur. '
      'Kveiktu á „Leyfa frá þessum uppruna“ fyrir Niman og komdu svo aftur: '
      'uppsetningin heldur áfram.';
  @override
  String get updateOpenSettings => 'Opna stillingar';
  @override
  String get updateInstallerFailed => 'Uppsetningarforritið opnaðist ekki';
  @override
  String get updateInstallPermissionMissing =>
      'Ekki er hægt að setja uppfærsluna upp fyrr en Niman hefur '
      'leyfi til að setja upp forrit. Niðurhalaða skráin er geymd: '
      '„Sækja“ setur hana upp án þess að sækja hana aftur.';
  @override
  String get updateReleasePage => 'Útgáfusíða';
  @override
  String get updateTestingBuild =>
      'Prófunarútgáfur uppfæra sig ekki sjálfar: settu þá næstu upp handvirkt.';
  @override
  String get updateFromAppStore => 'App Store heldur Niman uppfærðu.';
  @override
  String get updateFromReleasePage =>
      'Á tölvu uppfærir Niman sig ekki sjálft: sæktu nýju útgáfuna á '
      'GitHub og settu hana upp eins og þessa.';
  @override
  String get settingsSpellCheckTitle => 'Stafsetningarprófun';
  @override
  String get settingsSpellCheckSubtitle =>
      'Undirstrikur rangt studdar orð meðan þú skrifar.';
  @override
  String get spellCheckDictionaryTitle => 'Orðabók';
  @override
  String get spellCheckDictionarySystem => 'Kerfisstilltan';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Veldu orðabækur';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Veldu hvert tungumál sem þetta bókasafn er skrifað á. Orðið '
      'gengur þegar einn af valdum orðabókum þekkir það; án veldu, '
      'ákvarðar kerfið.';
  @override
  String get spellCheckNoDictionaries =>
      'Engar orðabækur fundust í þessu kerfi.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Stafsetningarprófun';
  @override
  String get spellCheckTitle => 'Stafsetning';
  @override
  String get spellCheckEmpty => 'Engar stafsetningarvillur.';
  @override
  String get spellLanguageLabel => 'Tungumál minnismiðans';
  @override
  String get spellLanguageAuto => 'Tungumál safnsins';
  @override
  String get spellLanguageMissing =>
      'Engin orðabók fyrir þetta tungumál: minnismiðinn er ekki '
      'yfirfarinn.';
  @override
  String get spellCheckUnavailable =>
      'hunspell er ekki sett upp í þessu kerfi.';
  @override
  String get spellCheckNoSuggestions => 'Engar tillagar';
  @override
  String spellCheckCount(int count) => '$count til umskoðunar';
  @override
  String spellCheckLine(int line) => 'lína $line';
  @override
  String get addWordToDictionary => 'Setja í orðbók';
  @override
  String get spellCheckIgnore => 'Hunsa';

  @override
  String indentWidthValue(int spaces) => '$spaces bil';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Birta';
  @override
  String get themeBrightnessSubtitle =>
      'Ljóst, dimmt eða eins og tækin er stillt';
  @override
  String get themeBrightnessSystem => 'Kerfi';
  @override
  String get themeBrightnessDay => 'Ljóst';
  @override
  String get themeBrightnessNight => 'Dimmt';
  @override
  String get themeTitle => 'Þema';
  @override
  String get themePaletteSystem => 'Kerfi';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Þemu';
  @override
  String get themesInUse => 'Í notkun';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nýtt þema';
  @override
  String get themeNewName => 'Heiti';
  @override
  String get themeNewStartFrom => 'Byrja frá';
  @override
  String get themeNewRandom => 'Slemmir litir';
  @override
  String get themeNameTaken => 'Þema með þessu heiti er þegar til';
  @override
  String themeDeleteBody(String name) =>
      'Eyða „$name“? Litirnir hverfa fyrir fullt og allt.';
  @override
  String get themeDuplicate => 'Tvífalda';
  @override
  String get themeMenuTooltip => 'Aðgerðir þema';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Breyta';
  @override
  String get themeEditorTitle => 'Breyta þema';
  @override
  String get themeEditorChrome => 'Viðmót';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Verkefnalistar (todo.txt)';
  @override
  String get themeEditorCalendar => 'Dagatal';
  @override
  String get calendarNewEvent => 'Nýr viðburður';
  @override
  String get calendarAdd => 'Bæta við';
  @override
  String get calendarEndOptional => 'Lok (valfrjálst)';
  @override
  String get calendarRemindMe => 'Minn á mig';
  @override
  String calendarRemindBefore(int minutes) => '$minutes mín fyrr';
  @override
  String get calendarLinePreview => 'Línan eins og hún verður skrifuð';
  @override
  String get calendarAddEvent => 'Bæta við viðburði';
  @override
  String get calendarOpenInFile => 'Opna í calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Áminning kl. $time';
  @override
  String get calendarEndsNever => 'Endar aldrei';
  @override
  String calendarEndsOn(String date) => 'Endar $date';
  @override
  String get calendarSkipAction => 'Sleppa';
  @override
  String get calendarScopeEditTitle => 'Breyta endurteknum viðburði';
  @override
  String get calendarScopeDeleteTitle => 'Eyða endurteknum viðburði';
  @override
  String get calendarScopeThis => 'Þessi viðburður';
  @override
  String get calendarScopeFollowing => 'Þessi og næstu viðburðir';
  @override
  String get calendarScopeAll => 'Allir viðburðir';
  @override
  String get calendarEventDay => 'Dagur';
  @override
  String get journalCalendarTitle => 'Dagatal';
  @override
  String get journalCalendarNewTabTitle => 'Opna færslur í nýjum flipa';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Færsla sem er opnuð úr dagatalinu fær eigin flipa í stað þess að '
      'taka sæti opna minnispunktsins. Í síma haldast allir '
      'minnispunktar opnir hvort sem er.';
  @override
  String get journalEventTimesTitle => 'Tímar viðburða';
  @override
  String get journalEventTimesSubtitle =>
      'Eins og skrifað er í skránni eða sem klukka á þínu svæði';
  @override
  String get journalEventTimesWritten => 'Eins og skrifað';
  @override
  String get journalEventTimesClock => 'Klukka';
  @override
  String get themeEditorRolesHint =>
      'Hver litur heitir því sem útflutta skráin kallar hann';
  @override
  String get themeEditorDiscardTitle => 'Henda breytingum';
  @override
  String get themeEditorDiscardBody => 'Litirnir sem þú breyttir vistast ekki';
  @override
  String get themeEditorDiscard => 'Henda';
  @override
  String get themeEditorBadColor => 'Nota #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Flytja út';
  @override
  String themeExportDone(String where) => 'Þema flutt út í $where';
  @override
  String themeFileFailed(String error) => 'Ekki tókst að flytja þemað: $error';
  @override
  String get themeImport => 'Flytja inn';
  @override
  String get themeImportInvalid => 'Þessi skrá er ekki Niman-þema';
  @override
  String themeImportVersion(int version) =>
      'Þetta þema kemur frá nýrri Niman (útgáfa $version)';
  @override
  String themeImportBadRole(String role) =>
      'Skráin gefur engan lit fyrir „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Stærð viðkomu texta';
  @override
  String get uiTextScaleSubtitle => 'Tré, kort og ræður; yfir kerfistilltanum';
  @override
  String get noteTextScaleTitle => 'Stærð texta minnisblaða';
  @override
  String get noteTextScaleSubtitle => 'Ritari og forsýning, alltaf samstilltir';
  @override
  String get sourceFontTitle => 'Leturgerð frumkóðaritils';
  @override
  String get sourceFontSubtitle =>
      'Leturgerðin sem frumkóðasvæðið er sett í; forskoðunin heldur eigin '
      'leturgerð minnisblaðsins';
  @override
  String get sourceFontMonospace => 'Jafnbreitt';
  @override
  String get sourceFontSansSerif => 'Án stafsokka';
  @override
  String get sourceFontSerif => 'Með stafsokka';
  @override
  String get epubLookTitle => 'Útlit bóka';
  @override
  String get epubLookSubtitle =>
      'Þema, letur og textastærð EPUB-bóka, aðskilið frá glósunum';
  @override
  String get epubSameAsApp => 'Eins og forritið';
  @override
  String get epubFontTitle => 'Letur';
  @override
  String get epubFontSerif => 'Með þverendum';
  @override
  String get epubFontSans => 'Án þverenda';
  @override
  String get epubFontMono => 'Jafnbreitt';
  @override
  String get epubTextSizeTitle => 'Textastærð';
  @override
  String get epubScopeThis => 'Þessi bók';
  @override
  String get epubScopeAll => 'Allar bækur';
  @override
  String get epubScopeThisHint =>
      'Það sem þú breytir hér gildir aðeins um þessa bók';
  @override
  String get epubScopeAllHint => 'Fyrir bækur án eigin stillinga';
  @override
  String get epubUseSharedLook => 'Nota gildi allra bóka';
  @override
  String get epubThemeForAll => 'Þessi flipi gildir um allar bækur';
  @override
  String get epubTwoPagesTitle => 'Tvær síður á breiðum skjá';
  @override
  String get epubHyphenateTitle => 'Orðskipting';
  @override
  String get epubHyphenateMissing => 'Ekki til fyrir tungumál þessarar bókar';
  @override
  String get epubIndentTitle => 'Inndráttur fyrstu línu';
  @override
  String get epubWeightTitle => 'Þykkt texta';
  @override
  String get epubWeightOnlyLiterata => 'Aðeins með Literata';
  @override
  String get epubTabText => 'Texti';
  @override
  String get epubTabParagraphs => 'Efnisgreinar';
  @override
  String get epubTabPage => 'Síða';
  @override
  String get epubLetterSpacingTitle => 'Bil milli stafa';
  @override
  String get epubWordSpacingTitle => 'Bil milli orða';
  @override
  String get epubLineSpacingTitle => 'Línubil';
  @override
  String get epubParagraphSpacingTitle => 'Bil milli efnisgreina';
  @override
  String get epubMarginTitle => 'Spássíur';
  @override
  String get epubColumnAsNotes => 'Eins og minnispunktarnir';
  @override
  String get epubJustifyTitle => 'Jafnaður texti';
  @override
  String get epubSpacingNone => 'Ekkert';
  @override
  String get epubResetTab => 'Endurstilla þennan flipa';
  @override
  String get epubColumnFull => 'Textinn fyllir skjáinn nú þegar';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% af bókinni · kafli $chapter af $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kafli ≈ $chapter · Bók ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes mín' : '$hours klst. $minutes mín';
  @override
  String get epubProgressShowBook => 'Sýna framvindu í bókinni';
  @override
  String get epubProgressShowTime => 'Sýna tímann sem eftir er';
  @override
  String get epubProgressShowChapter => 'Sýna framvindu í kaflanum';
  @override
  String get epubMoreTooltip => 'Meira fyrir þessa bók';

  @override
  String get epubEditAction => 'Breyta texta';

  @override
  String get epubEditFromHere => 'Breyta héðan';

  @override
  String get epubEditPreviousChapter => 'Fyrri kafli';

  @override
  String get epubEditNextChapter => 'Næsti kafli';

  @override
  String get epubEditChecking => 'Athuga hvort hægt sé að breyta þessari bók…';

  @override
  String get epubEditNeedsLibrary =>
      'Bættu bókinni við safnið til að breyta henni.';

  @override
  String get epubEditProtected =>
      'Þessi bók er varin (DRM): ekki er hægt að breyta henni.';

  @override
  String get epubEditSigned =>
      'Útgefandi hefur undirritað þessa bók: breyting myndi rjúfa '
      'undirskriftina.';

  @override
  String get epubEditUnsupportedZip =>
      'Skrá þessarar bókar er byggð þannig að ekki er hægt að endurskrifa '
      'hana á öruggan hátt.';

  @override
  String get epubEditNotABook => 'Þessi skrá er ekki EPUB-bók.';

  @override
  String get epubEditUnreadable =>
      'Ekki tókst að lesa þessa bók til að athuga hana.';

  @override
  String epubEditLocked(String reason) => 'Skrifvarið: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Ekki er hægt að breyta þessum kafla: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Engar breytingar'
      : count % 10 == 1 && count % 100 != 11
      ? '$count málsgrein breytt'
      : '$count málsgreinar breyttar';

  @override
  String get epubEditDraftKept => 'Drög geymd á þessu tæki';

  @override
  String epubEditStrip(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count málsgrein óvistuð'
      : '$count málsgreinar óvistaðar';

  @override
  String get epubEditStripMerged =>
      'Bókin breyttist eftir að þú skrifaðir þessar breytingar. Þær voru '
      'færðar aftur inn þar sem textinn er sá sami.';

  @override
  String get epubEditContinue => 'Halda áfram að breyta';

  @override
  String get epubEditDiscard => 'Henda';

  @override
  String get epubEditDiscardTitle => 'Henda breytingunum?';

  @override
  String get epubEditDiscardBody =>
      'Breytingum á þessari bók sem ekki eru vistaðar verður glatað. Ekki er '
      'hægt að afturkalla þetta.';

  @override
  String epubEditUnplacedBanner(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count af málsgreinum þínum komst ekki fyrir í breyttu bókinni'
      : '$count af málsgreinum þínum komust ekki fyrir í breyttu bókinni';

  @override
  String get epubEditShow => 'Sýna';

  @override
  String get epubEditUnplacedTitle => 'Málsgreinar sem komust ekki fyrir';

  @override
  String get epubEditUnplacedBody =>
      'Bókin breyttist eftir að þú skrifaðir þær. Þær eru geymdar hér þar til '
      'þú setur þær á réttan stað eða hafnar þeim.';

  @override
  String get epubEditCopy => 'Afrita';

  @override
  String get epubEditDismiss => 'Hafna';

  @override
  String get epubEditBookChanged =>
      'Bókinni var breytt á diskinum eftir að hún var opnuð. Hún er lesin '
      'aftur.';

  @override
  String get epubEditLoadFailed =>
      'Ekki tókst að opna þennan kafla til breytinga.';

  @override
  String epubEditEditorLabel(String chapter) => 'Breyting á $chapter';

  @override
  String get epubEditLineBreak => 'Línuskil í málsgrein';

  @override
  String get epubEditNewParagraph => 'Ný málsgrein';

  @override
  String get epubEditLeaveTitle =>
      'Hætta með breytingum sem ekki eru vistaðar?';

  @override
  String get epubEditLeaveBody =>
      'Breytingarnar þínar eru ekki enn vistaðar í bókinni. Geymdu þær sem '
      'drög á þessu tæki til að halda áfram síðar, eða hentu þeim: ekki er '
      'hægt að afturkalla það.';

  @override
  String get epubEditLeaveKeep => 'Geyma drögin og hætta';

  @override
  String get epubEditPreviousChange => 'Fyrri breyting';

  @override
  String get epubEditNextChange => 'Næsta breyting';

  @override
  String get epubEditNoChangeToShow =>
      'Ekkert að sýna í textanum: breytingarnar sem eftir eru eru efnisgreinar '
      'sem þú fjarlægðir.';

  @override
  String get epubEditReadTooltip =>
      'Aftur í lestur. Breytingarnar þínar haldast sem drög á þessu tæki.';

  @override
  String get epubEditSaveTooltip =>
      'Farðu yfir breytingarnar og vistaðu þær svo í bókinni';

  @override
  String get epubEditCancelTooltip =>
      'Hætta í ritlinum. Ef breytingar eru til staðar velur þú hvað verður um '
      'þær.';

  @override
  String get epubReplaceTitle => 'Skipta út í bókinni';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Niðurstöður: $hits · kaflar: $chapters';

  @override
  String epubReplaceChosen(int count) => 'valdar: $count';

  @override
  String get epubReplaceChooseAll => 'Velja allar niðurstöður';

  @override
  String get epubReplaceScope =>
      'Leitað er í fyrirsögnum, málsgreinum, listaliðum, tilvitnunum og '
      'neðanmálsgreinum; ekki í töflum og kóða.';

  @override
  String epubReplaceButton(int count) => 'Skipta út völdum ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ verður „$after“';

  @override
  String epubReplaceDone(int count) => 'Skipt út: $count.';

  @override
  String epubReplaceLeft(int count) => 'Ekki skipt út: $count';

  @override
  String get epubReplaceWhyLocked => 'í texta sem ekki er hægt að breyta';

  @override
  String get epubReplaceWhyChanged => 'textinn breyttist á meðan';

  @override
  String get epubReplaceWhyEmpties => 'ekkert yrði eftir af málsgreininni';

  @override
  String get epubReplaceWhyLink => 'tengill stæði eftir án texta';

  @override
  String get epubReplaceWhyUnwritable => 'ekki er hægt að skrifa orðin þar';

  @override
  String get epubReplaceWhyUnopened => 'ekki tókst að opna kaflann';

  @override
  String get epubLockBytes =>
      'ekki er hægt að skrifa texta þess aftur bæti fyrir bæti';

  @override
  String get epubLockNotXml => 'kaflinn er ekki rétt myndaður';

  @override
  String get epubLockNoBody => 'kaflinn hefur ekkert meginmál';

  @override
  String get epubLockNotTraced => 'ekki tókst að finna stað þess í bókinni';

  @override
  String get epubLockSeveralElements =>
      'það er gert úr nokkrum þáttum bókarinnar';

  @override
  String get epubLockMergedCells => 'tafla með sameinuðum reitum';

  @override
  String get epubLockNestedTable => 'tafla inni í töflu';

  @override
  String get epubLockUnevenRows => 'tafla þar sem raðir hafa mismarga reiti';

  @override
  String get epubLockSvg => 'vektormynd';

  @override
  String get epubLockFormula => 'formúla';

  @override
  String get epubLockForeign =>
      'það inniheldur þátt sem textinn getur ekki varðveitt';

  @override
  String get epubLockMissingPicture => 'mynd sem bókin hefur ekki';

  @override
  String get epubLockCode => 'kóði';

  @override
  String get epubLockTerm => 'hugtak úr skilgreiningalista';

  @override
  String get epubLockCallout => 'áberandi reitur eða skýringarmynd';

  @override
  String get epubLockTextAfterList => 'orð á eftir innfelldum lista';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML-blokk';

  @override
  String get epubLockLinkDefinition => 'tengilsskilgreining';

  @override
  String get epubLockColumns => 'dálkar';

  @override
  String get epubLockAppBlock => 'blokk sem bók getur ekki geymt';

  @override
  String get epubLockContents => 'efnisyfirlit bókarinnar';

  @override
  String epubFailNotStorable(String what) =>
      'Bók getur ekki geymt þetta: $what.';

  @override
  String get epubFailNoteAdded =>
      'Ekki er hægt að bæta við neðanmálsgrein: neðanmálsgreinar kafla '
      'tilheyra bókinni.';

  @override
  String get epubFailNoteStillCited =>
      'Texti neðanmálsgreinar var fjarlægður á meðan kaflinn vitnar enn í '
      'hana.';

  @override
  String get epubFailDanglingNote =>
      'Vísað er í neðanmálsgrein sem er ekki til.';

  @override
  String get epubFailTableColumns =>
      'Ekki er hægt að bæta við eða fjarlægja dálka töflu.';

  @override
  String get epubFailTableAlignment =>
      'Ekki er hægt að stilla jöfnun á dálka töflu.';

  @override
  String get epubFailTaskBox =>
      'Ekki er hægt að bæta gátreit við listaatriði eða fjarlægja hann af því.';

  @override
  String get epubFailKindChange =>
      'Ekki er hægt að gera blokk að þessari tegund blokkar.';

  @override
  String get epubFailNoPlace =>
      'Enginn staður er í kaflanum fyrir þessa blokk.';

  @override
  String get epubFailFormatting =>
      'Ekki er hægt að breyta sniði þessarar málsgreinar.';

  @override
  String get epubFailRunsMerge =>
      'Ef þetta væri fjarlægt rynni textinn beggja vegna saman í eina '
      'málsgrein.';

  @override
  String get epubFailItemShape =>
      'Listaatriði eða neðanmálsgrein getur aðeins innihaldið eina blokk.';

  @override
  String get epubFailEmptyChapter => 'Kaflinn yrði eftir án texta.';

  @override
  String get epubFailUnreadable =>
      'Ekki tókst að lesa blokk bókarinnar á öruggan hátt.';

  @override
  String get epubFailMismatch =>
      'Kaflinn læsist ekki til baka eins og hann var skrifaður.';

  @override
  String get epubFailMalformed => 'Kaflinn yrði ekki rétt myndaður.';

  @override
  String get epubEditElsewhere => 'Þessari bók er breytt á öðrum stað.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count málsgrein breytt í „$book“'
      : '$count málsgreinar breyttar í „$book“';

  @override
  String get epubReviewWorking => 'Les breytingarnar þínar…';

  @override
  String get epubReviewKindChanged => 'Breytt';

  @override
  String get epubReviewKindReformatted => 'Sniði breytt';

  @override
  String get epubReviewKindAdded => 'Bætt við';

  @override
  String get epubReviewKindRemoved => 'Fjarlægt';

  @override
  String get epubReviewKindMoved => 'Fært';

  @override
  String get epubReviewBefore => 'Áður';

  @override
  String get epubReviewAfter => 'Eftir';

  @override
  String get epubReviewUndo => 'Afturkalla þessa breytingu';

  @override
  String epubReviewHintFollow(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count merking í glósunum þínum er uppfærð'
      : '$count merkingar í glósunum þínum eru uppfærðar';

  @override
  String epubReviewHintLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count merking er áfram í glósunni sinni, en á engan stað eftir í '
            'bókinni'
      : '$count merkingar eru áfram í glósunum sínum, en eiga engan stað '
            'eftir í bókinni';

  @override
  String epubReviewHighlights(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count áhersla fylgir textanum'
      : '$count áherslur fylgja textanum';

  @override
  String epubReviewAnnotations(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count athugasemd fylgir textanum'
      : '$count athugasemdir fylgja textanum';

  @override
  String epubReviewBookmarks(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count bókamerki fylgir textanum'
      : '$count bókamerki fylgja textanum';

  @override
  String epubReviewLinks(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count tengill á þessa bók er uppfærður'
      : '$count tenglar á þessa bók eru uppfærðir';

  @override
  String epubReviewLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count textabrot á engan stað lengur í bókinni. Áherslan á það er '
            'áfram í glósunni.'
      : '$count textabrot eiga engan stað lengur í bókinni. Áherslurnar á þau '
            'eru áfram í glósunum.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count tilvitnun sem þú breyttir í glósunum þínum er látin vera eins '
            'og hún er.'
      : '$count tilvitnanir sem þú breyttir í glósunum þínum eru látnar vera '
            'eins og þær eru.';

  @override
  String epubReviewUnread(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Ekki tókst að lesa $count glósu. Reynt er aftur þegar þú vistar.'
      : 'Ekki tókst að lesa $count glósur. Reynt er aftur þegar þú vistar.';

  @override
  String get epubReviewTrash =>
      'Bókin eins og hún var er færð í Korpur, þar sem þú getur endurheimt '
      'hana.';

  @override
  String epubReviewSyncSize(String size) =>
      'Samstillingin sendir alla skrána aftur ($size).';

  @override
  String get epubReviewNoTrash =>
      'Korpur er óvirkur: engin leið er til baka að bókinni eins og hún var.';

  @override
  String get epubReviewNoTrashConfirm => 'Vista án leiðar til baka';

  @override
  String get epubReviewCannot => 'Ekki er hægt að skrifa þessa málsgrein';

  @override
  String get epubReviewGoTo => 'Fara í málsgreinina';

  @override
  String get epubReviewSave => 'Vista í bókinni';

  @override
  String get epubReviewDiscardAll => 'Henda öllu';

  @override
  String get epubReviewKeepWriting => 'Halda áfram að skrifa';

  @override
  String get epubCoverMenu => 'Setja kápu…';

  @override
  String get epubCoverTitle => 'Setja kápu';

  @override
  String get epubCoverCurrent => 'Núverandi kápa';

  @override
  String get epubCoverNew => 'Ný kápa';

  @override
  String get epubCoverChoose => 'Velja mynd…';

  @override
  String get epubCoverFromLibrary => 'Úr safninu…';

  @override
  String get epubCoverPaste => 'Líma mynd';

  @override
  String get epubCoverLink => 'Slóð á mynd';

  @override
  String get epubCoverClipboardEmpty => 'Engin mynd er á klippiborðinu.';

  @override
  String get epubCoverNotAPicture =>
      'Þetta er ekki mynd sem Niman getur lesið.';

  @override
  String get epubCoverTooLarge => 'Þessi mynd er of stór.';

  @override
  String get epubRewriteUnsaved =>
      'Verið er að breyta þessari bók eða hún er með óvistaðar breytingar. '
      'Vistaðu þær eða hentu þeim og reyndu svo aftur.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Bókin breyttist á diskinum á meðan og ekkert var skrifað. Reyndu aftur.';

  @override
  String get epubCoverSet => 'Kápan hefur verið sett.';

  @override
  String get epubCoverSetTrash =>
      'Kápan hefur verið sett. Bókin eins og hún var er í ruslinu.';

  @override
  String get epubDetailsMenu => 'Breyta upplýsingum…';

  @override
  String get epubDetailsTitle => 'Breyta upplýsingum';

  @override
  String get epubDetailsTitleMissing => 'Bók þarf að hafa titil.';

  @override
  String get epubDetailsAddAuthor => 'Bæta við höfundi';

  @override
  String get epubDetailsSortedAs => 'Raðað sem';

  @override
  String get epubDetailsNumber => 'Númer';

  @override
  String get epubDetailsNumberWrong => 'Skrifaðu tölu, til dæmis 3 eða 2.5.';

  @override
  String get epubDetailsYear => 'Ár';

  @override
  String get epubDetailsYearWrong =>
      'Skrifaðu árið með tölustöfum, til dæmis 1923.';

  @override
  String get epubDetailsPublisher => 'Útgefandi';

  @override
  String get epubDetailsLanguageWrong =>
      'Skrifaðu tungumálakóða, til dæmis is, en eða pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Auðkenni: $id';

  @override
  String get epubDetailsSubjects => 'Efnisorð';

  @override
  String get epubDetailsAddSubject => 'Bæta við efnisorði';

  @override
  String get epubDetailsDescriptionNote =>
      'Þessi lýsing er með sniði sem glatast ef þú breytir henni.';

  @override
  String get epubDetailsSavedTrash =>
      'Vistað í bókinni. Bókin eins og hún var er í ruslinu.';

  @override
  String get epubContentsDamaged =>
      'Efnisyfirlit bókarinnar er í skrá með villum og ekki er hægt að '
      'breyta því.';

  @override
  String get epubContentsEdit => 'Breyta efnisyfirlitinu';

  @override
  String get epubContentsNone => 'Þessi bók er ekki með efnisyfirlit.';

  @override
  String get epubContentsAddHere => 'Bæta við færslu hér';

  @override
  String get epubContentsFind => 'Finna fyrirsagnir í textanum';

  @override
  String get epubContentsNoHeadings =>
      'Í textanum eru engar fyrirsagnir sem ekki eru þegar í efnisyfirlitinu.';

  @override
  String get epubContentsNote =>
      'Að fjarlægja færslu fjarlægir ekki kaflann: textinn, yfirstrikanir og '
      'tenglar haldast á sínum stað.';

  @override
  String get epubContentsNotShown =>
      'Sést ekki við lestur: hún hefur engan titil eða ekkert til að opna.';

  @override
  String get epubContentsFromText => 'Úr textanum';

  @override
  String get epubContentsDiffers =>
      'Þessi bók er með tvö efnisyfirlit, fyrir nýrri og eldri lesara, og '
      'þau eru ekki eins. Þegar þau eru vistuð verða þau það.';

  @override
  String get epubContentsOnlyStart =>
      'Ekki er hægt að merkja neitt í þessum kafla, svo færslan opnast í '
      'upphafi hans.';

  @override
  String get epubContentsEmpty =>
      'Efnisyfirlit þarf að minnsta kosti eina færslu.';

  @override
  String epubContentsLevel(int level) => 'Stig $level';

  @override
  String get shelfDescriptionMore => 'Sýna meira';

  @override
  String get shelfDescriptionLess => 'Sýna minna';

  @override
  String get epubReviewUnplacedNote =>
      'Ekki sett á stað: er áfram í drögunum þínum';

  @override
  String get epubReviewEmpty => 'Ekkert er til að vista.';

  @override
  String get epubReviewBroken => 'Ekki tókst að fara yfir breytingarnar.';

  @override
  String get epubReviewBrokenChanged =>
      'Bókinni var breytt á diskinum. Farðu aftur í ritilinn: bókin verður '
      'lesin aftur.';

  @override
  String get epubSaving => 'Vistar…';

  @override
  String get epubSaved => 'Vistað í bókinni.';

  @override
  String get epubSaveChanged =>
      'Bókinni var breytt á diskinum á meðan þú skrifaðir. Breytingarnar '
      'þínar voru færðar á nýja textann hennar: farðu yfir þær og vistaðu '
      'aftur.';

  @override
  String get epubSaveUnverified =>
      'Nýja bókin passaði ekki við þá gömlu, svo engu var breytt.';

  @override
  String get epubSaveRefused =>
      'Ekki er lengur hægt að breyta þessari bók, svo engu var breytt.';

  @override
  String get epubSaveUnwritable =>
      'Ekki tókst að skrifa bókina: ekkert pláss eða engin heimild. Engu var '
      'breytt.';

  @override
  String get epubSaveStale =>
      'Textanum var breytt á meðan breytingarnar voru athugaðar. Farðu yfir '
      'þær og vistaðu aftur.';

  @override
  String epubSavedNotesFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Bókin er vistuð, en ekki tókst að uppfæra $count glósu.'
      : 'Bókin er vistuð, en ekki tókst að uppfæra $count glósur.';

  @override
  String get epubSaveTryAgain => 'Reyna aftur';

  @override
  String get epubSaveUnexpected =>
      'Ekki tókst að vista bókina. Engu var breytt; nánari upplýsingar eru í '
      'annálnum.';

  @override
  String get epubShowControlsHint => 'Sýna stjórntækin';
  @override
  String get epubStatusClockTitle => 'Klukka á fullum skjá';
  @override
  String get epubStatusBatteryTitle => 'Hleðsla á fullum skjá';
  @override
  String get epubStatusSubtitle => 'Þegar þú lest bók á fullum skjá';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Lesa upphátt';
  @override
  String get readAloudFromHere => 'Lesa upphátt héðan';
  @override
  String get readAloudStop => 'Hætta lestri';
  @override
  String get readAloudPrevious => 'Fyrri málsgrein';
  @override
  String get readAloudNext => 'Næsta málsgrein';
  @override
  String get readAloudPause => 'Hlé';
  @override
  String get readAloudResume => 'Halda áfram';
  @override
  String readAloudSpeed(String speed) => 'Hraði $speed';
  @override
  String get readAloudSpeedTitle => 'Hraði';
  @override
  String get readAloudVoice => 'Rödd';
  @override
  String get readAloudVoiceTitle => 'Rödd og hraði';
  @override
  String readAloudVoiceNumber(int n) => 'Rödd $n';
  @override
  String get readAloudDefault => 'Sjálfgefin rödd';
  @override
  String get readAloudLanguage => 'Tungumál';
  @override
  String get readAloudFromBook => 'úr bókinni';
  @override
  String get readAloudOnDevice => 'í tækinu';
  @override
  String get readAloudNeedsNetwork => 'þarf netið';
  @override
  String readAloudListen(String voice) => 'Hlusta á $voice';
  @override
  String get readAloudSettings => 'Stillingar talgervils';
  @override
  String get readAloudBackToVoice => 'Aftur að röddinni';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · málsgrein $paragraph af $paragraphs';
  @override
  String get readAloudPaused => 'Í hléi';
  @override
  String get readAloudDeviceVoice => 'rödd tækisins';
  @override
  String readAloudNoVoiceTitle(String language) => 'Engin rödd á $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Þessi bók er á $language en tækið hefur enga rödd fyrir það. Þú getur '
      'sett upp rödd í talgervilsstillingum kerfisins eða látið lesa hana með '
      'sjálfgefnu röddinni.';
  @override
  String get readAloudUseDefault => 'Nota sjálfgefna rödd';
  @override
  String get readAloudInstallVoice => 'Setja upp rödd';
  @override
  String get readAloudSample => 'Svona les þessi rödd.';
  @override
  String get readAloudChannel => 'Upplestur';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Tengjaform';
  @override
  String get linkTypeSubtitle => 'Hvað tengja hnappurinn í ritara setur inn';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Uppfæra tengla eftir endurnefningu eða flutning';
  @override
  String get linkUpdateSubtitle =>
      'Hvað verður um tengla á minnisblað eða möppu sem er endurnefnd eða '
      'flutt';
  @override
  String get linkUpdateAutomatic => 'Sjálfkrafa';
  @override
  String get linkUpdateAsk => 'Spyrja í hvert skipti';
  @override
  String get linkUpdateNever => 'Aldrei';
  @override
  String get linkUpdateAskTitle => 'Uppfæra tengla?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Minnisblöð sem tengja í það sem var flutt: $notes. Uppfæra tengla '
      'þeirra?';
  @override
  String get linkUpdateConfirm => 'Uppfæra';
  @override
  String get linkUpdateKeep => 'Skilja eftir óbreytta';
  @override
  String get newItemLocationTitle => 'Ný minnisblöð og möppur fara í';
  @override
  String get newItemLocationRoot => 'Rót bókasafns';
  @override
  String get newItemLocationOpenNote => 'Mappa opna minnisblaðsins';
  @override
  String get indentWidthTitle => 'Innhengsbreidd';
  @override
  String get indentWidthSubtitle =>
      'Bil sem bæst við hverja innhengsstig í ritaranum';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Tungumál';
  @override
  String get languageSubtitle => 'Tungumál texta forritsins sjálfs';
  @override
  String get languageSystem => 'Kerfi';
  @override
  String get weekStartTitle => 'Fyrsti dagur vikunnar';
  @override
  String get weekStartSubtitle =>
      'Hvar dagatölin hefja vikuna. Kerfisins sjálfgefið; dagur valinn hér '
      'gildir á öllum tækjum safnsins.';
  @override
  String get weekStartSystem => 'Kerfi';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Bæta við lið';
  @override
  String get listAddTooltip => 'Bæta við lið';
  @override
  String get listEmpty => 'Engir liðir enn';
  @override
  String get listDragHandleLabel => 'Raða lið aftur';
  @override
  String get shoppingListName => 'Innkaupalisti';
  @override
  String get checklistName => 'Gátlisti';
  @override
  String get shoppingQuantityLabel => 'Magn';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Engar upptökur enn';
  @override
  String get audioRecord => 'Taka upp';
  @override
  String get audioStop => 'Stöðva';
  @override
  String get audioPlay => 'Spila';
  @override
  String get audioDelete => 'Eyða upptöku';
  @override
  String get audioImport => 'Flytja inn hljóðskrá';
  @override
  String get audioRecording => 'Tekur upp…';
  @override
  String get audioPermissionDenied =>
      'Aðgangi að hljóðnema hafnað — hann þarf til að taka upp.';
  @override
  String get newAudioNoteTitle => 'Nýtt raddminnisblað';
  @override
  String get newAudioNoteDefault => 'Upptakan mín';
  @override
  String get showAudioTooltip => 'Sýna upptökur';
  @override
  String get audioMessageHint => 'Skrifa athugasröfu…';
  @override
  String get audioSend => 'Senda';
  @override
  String get audioRename => 'Endurheita upptöku';
  @override
  String get audioDescriptionHint => 'Lýsa þessari upptöku…';
  @override
  String get audioEditDescription => 'Breyta lýsingu';
  @override
  String get audioCopyDescription => 'Afrita lýsingu';
  @override
  String get audioDescriptionCopied => 'Lýsing afrituð';
  @override
  String get audioDeleteNote => 'Eyða athugasröfu';
  @override
  String get audioEditNote => 'Breyta athugasröfu';
  @override
  String get audioPause => 'Gera hlé';
  @override
  String get audioSpeed => 'Spilunarhraði';
  @override
  String get audioEditTitle => 'Breyta titli';
  @override
  String get audioTitleHint => 'Titill upptökunnar…';
  @override
  String audioUntitled(int n) => 'Upptaka $n';
  @override
  String get audioMoreActions => 'Fleiri aðgerðir';
  @override
  String get audioDiscardRecording => 'Henda upptöku';
  @override
  String get audioPauseRecording => 'Gera hlé á upptöku';
  @override
  String get audioResumeRecording => 'Halda upptöku áfram';
  @override
  String get audioRecordingPaused => 'Í hléi';
  @override
  String get audioSavingRecording => 'Vistar…';

  @override
  String get audioSlideUpToLock => 'Renndu upp til að læsa';
  @override
  String get audioPlayFailed => 'Ekki tókst að spila hljóðið';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Hraðminnisblað';
  @override
  String get trayOpen => 'Opna Niman';
  @override
  String get trayQuit => 'Loka';
  @override
  String get closeToTrayTitle => 'Loka í bakkann';
  @override
  String get closeToTraySubtitle =>
      '× á glugganum felur Niman og lætur það halda áfram, svo áminningar '
      'berast enn. Lokað er úr valmynd táknsins.';
  @override
  String get shortcutNewTodo => 'Ný verkefni';
  @override
  String get shortcutNewNote => 'Nýtt minnisblað';
  @override
  String get shortcutNewList => 'Nýr listi';
  @override
  String get shortcutNewAudio => 'Nýtt raddminnisblað';
  @override
  String get shortcutToggleSidebar => 'Sýna eða fela skjalatré';
  @override
  String get shortcutCloseTab => 'Loka núverandi minnispunkti';
  @override
  String get shortcutReopenTab => 'Opna lokaðan flipa aftur';
  @override
  String get shortcutNextTab => 'Næsti opni minnispunktur';
  @override
  String get shortcutPreviousTab => 'Fyrri opni minnispunktur';
  @override
  String get shortcutNoteBack => 'Til baka';
  @override
  String get shortcutNoteForward => 'Áfram';
  @override
  String get shortcutEditorSection => 'Í ritara';
  @override
  String get shortcutFormatSection => 'Snið';
  @override
  String get shortcutCursorSection => 'Bendill og val';
  @override
  String get cursorWordLeft => 'Orð til vinstri';
  @override
  String get cursorWordRight => 'Orð til hægri';
  @override
  String get cursorRowStart => 'Upphaf línunnar á skjánum';
  @override
  String get cursorRowEnd => 'Endir línunnar á skjánum';
  @override
  String get cursorLineStart => 'Upphaf línunnar';
  @override
  String get cursorLineEnd => 'Endir línunnar';
  @override
  String get cursorNoteStart => 'Upphaf minnisblaðsins';
  @override
  String get cursorNoteEnd => 'Endir minnisblaðsins';
  @override
  String get cursorParagraphUp => 'Fyrri málsgrein';
  @override
  String get cursorParagraphDown => 'Næsta málsgrein';
  @override
  String get cursorPageUp => 'Síða upp';
  @override
  String get cursorPageDown => 'Síða niður';
  @override
  String get cursorDeleteWordBefore => 'Eyða orðinu á undan';
  @override
  String get cursorDeleteWordAfter => 'Eyða orðinu á eftir';
  @override
  String get cursorDeleteToLineStart => 'Eyða að upphafi línu';
  @override
  String get cursorDeleteToLineEnd => 'Eyða að enda línu';
  @override
  String cursorSelect(String what) => 'Velja: $what';
  @override
  String get shortcutFind => 'Leita';
  @override
  String get shortcutReplace => 'Finna og skipta út';
  @override
  String get shortcutSavingNote =>
      'Breytingar eru vistaðar sjálvfyrir, svo það er engin snarstaða '
      'fyrir vistun.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Hleð…';
  @override
  String get noteStatusSaving => 'Vista…';
  @override
  String get noteStatusUnsaved => 'Óvistað';
  @override
  String get noteStatusSaved => 'Vistað';
  @override
  String get noteStatusError => 'Villa';
  @override
  String get noteStatusSaveFailed => 'Ekki vistað · reyna aftur';
  @override
  String get noteSaveFailedSnack =>
      'Ekki tókst að vista minnispunktinn. Niman reynir aftur.';
  @override
  String get noteStatusGone => 'Ekki á disknum · vista aftur';
  @override
  String get noteGoneSnack =>
      'Þessi minnismiði er ekki lengur á disknum. Textinn er '
      'varðveittur hér – ýttu á stöðuna til að vista hann aftur.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Ekki tókst að vista „$name“. Textinn er varðveittur í minni.';
  @override
  String get noteChangedOnDisk =>
      'Annað forrit breytti þessum minnispunkti. Sú útgáfa er geymd í '
      'ferlinum.';
  @override
  String get noteNotText =>
      'Þessi skrá er ekki textaminnispunktur, svo '
      'Niman getur ekki sýnt hana hér.';
  @override
  String get noteReadAsWindows1252 =>
      'Þessi skrá er ekki í UTF-8, svo hún var lesin sem Windows-1252. Við '
      'vistun verður hún skrifuð sem UTF-8.';
  @override
  String get noteLoadFailed => 'Ekki tókst að opna þennan minnispunkt.';
  @override
  String get noteLoadMissing =>
      'Skrá þessa minnispunkts er ekki lengur á disknum.';
  @override
  String get noteLoadDenied =>
      'Niman hefur ekki leyfi til að lesa þennan minnispunkt.';
  @override
  String get noteLoadLocked =>
      'Annað forrit notar þennan minnispunkt. Reyndu aftur að vörmu spori.';
  @override
  String wordCount(int count) => '$count orð';
  @override
  String wordGoalTooltip(int count, int goal) => 'Orðamarkmið: $count / $goal';
  @override
  String get outlineTooltip => 'Efni';
  @override
  String get outlineNoHeadings => 'Engar titlar';
  @override
  String get outlineNoTitle => '(án titils)';

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  @override
  String get toolbarBold => 'Kraftótt';
  @override
  String get toolbarItalic => 'Skrátt';
  @override
  String get toolbarStrikethrough => 'Stríkað';

  @override
  String get toolbarHighlight => 'Auðkennt';
  @override
  String get toolbarSuperscript => 'Ofanastexti';
  @override
  String get toolbarUnderline => 'Undirstrik';
  @override
  String get toolbarLink => 'Tengill';
  @override
  String get toolbarCode => 'Kóðablokk';
  @override
  String get toolbarImage => 'Setja inn mynd';
  @override
  String get toolbarTable => 'Tafla';

  @override
  String get toolbarColumns => 'Dálkar';

  @override
  String get columnsLeft => 'Vinstri dálkur';

  @override
  String get columnsRight => 'Hægri dálkur';
  @override
  String get tableRow => 'Röð';
  @override
  String get tableColumn => 'Dálkur';
  @override
  String get tableAddRowAbove => 'Setja inn röð fyrir ofan';
  @override
  String get tableAddRowBelow => 'Setja inn röð fyrir neðan';
  @override
  String get tableMoveRowUp => 'Færa röð upp';
  @override
  String get tableMoveRowDown => 'Færa röð niður';
  @override
  String get tableDuplicateRow => 'Tvöfalda röð';
  @override
  String get tableDeleteRow => 'Eyða röð';
  @override
  String get tableAddColumnLeft => 'Setja inn dálk til vinstri';
  @override
  String get tableAddColumnRight => 'Setja inn dálk til hægri';
  @override
  String get tableMoveColumnLeft => 'Færa dálk til vinstri';
  @override
  String get tableMoveColumnRight => 'Færa dálk til hægri';
  @override
  String get tableAlignLeft => 'Vinstrijafna';
  @override
  String get tableAlignCenter => 'Miðja';
  @override
  String get tableAlignRight => 'Hægrijafna';
  @override
  String get tableDuplicateColumn => 'Tvöfalda dálk';
  @override
  String get tableDeleteColumn => 'Eyða dálki';
  @override
  String get tableSortAscending => 'Raða eftir dálki (A → Ö)';
  @override
  String get tableSortDescending => 'Raða eftir dálki (Ö → A)';
  @override
  String get tableAddRow => 'Bæta við röð';
  @override
  String get tableAddColumn => 'Bæta við dálki';
  @override
  String get cheatsheetTitle => 'Markdown-minnisblað';
  @override
  String get cheatsheetCopy => 'Afrita';
  @override
  String get cheatsheetCopied => 'Afritað';
  @override
  String get copyCode => 'Afrita kóða';
  @override
  String get codeCopied => 'Kóði afritaður';
  @override
  String get cheatsheetInsert => 'Setja inn í minnismiðann';
  @override
  String get cheatHeadings => 'Fyrirsagnir';
  @override
  String get cheatEmphasis => 'Feitletrað, skáletrað, yfirstrikað';
  @override
  String get cheatHtmlFormats => 'Undirstrikað, hávísir, lágvísir';
  @override
  String get cheatLists => 'Listar';
  @override
  String get cheatChecklists => 'Gátlistar';
  @override
  String get cheatQuotes => 'Tilvitnanir';

  @override
  String get cheatCallouts => 'Áherslubox';
  @override
  String get cheatLinks => 'Tenglar';
  @override
  String get cheatWikilinks => 'Tenglar í minnismiða';
  @override
  String get cheatEmbeds => 'Myndir og ívafningar';
  @override
  String get cheatTags => 'Merki';
  @override
  String get cheatInlineCode => 'Kóði í setningu';
  @override
  String get cheatCodeBlocks => 'Kóðablokkir';
  @override
  String get cheatMath => 'Stærðfræði';
  @override
  String get cheatTables => 'Töflur';

  @override
  String get cheatColumns => 'Dálkar';
  @override
  String get cheatFootnotes => 'Neðanmálsgreinar';
  @override
  String get cheatRule => 'Lárétt lína';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB lýsigögn';
  @override
  String get cheatTemplates => 'Staðgenglar sniðmáta';
  @override
  String get menuAddLink => 'Bæta við tengli';
  @override
  String get menuAddExternalLink => 'Bæta við ytri tengli';
  @override
  String get menuOpenLink => 'Opna tengil';
  @override
  String get menuCopyLink => 'Afrita tengil';
  @override
  String get menuFormat => 'Snið';
  @override
  String get menuParagraph => 'Málsgrein';
  @override
  String get menuInsert => 'Setja inn';
  @override
  String get menuBody => 'Meginmál';
  @override
  String get formatSubscript => 'Lágvísir';
  @override
  String get formatInlineCode => 'Kóði';
  @override
  String get insertFootnote => 'Neðanmálsgrein';
  @override
  String get insertCallout => 'Áherslubox';
  @override
  String get insertRule => 'Lárétt lína';
  @override
  String get insertCodeBlock => 'Kóðablokk';
  @override
  String get insertMathBlock => 'Stærðfræðiblokk';
  @override
  String get menuHeadingWord => 'Fyrirsögn';
  @override
  String get toolbarHeading => 'Titill';
  @override
  String get toolbarList => 'Listi';
  @override
  String get toolbarOrderedList => 'Talnalista';
  @override
  String get toolbarChecklist => 'Gátlisti';
  @override
  String get toolbarQuote => 'Vist';
  @override
  String get toolbarIndent => 'Innhengja';
  @override
  String get toolbarOutdent => 'Minnka innheng';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Verkfæri';
  @override
  String get formatPanelOpen => 'Sniðspjald';
  @override
  String get toolbarInlineMath => 'Stærðfræði í línu';
  @override
  String get toolbarEmbedNote => 'Fella inn minnismiða';
  @override
  String get formatPanelBack => 'Aftur í lyklaborðið';
  @override
  String get formatPanelBody => 'Texti';
  @override
  String get formatPanelImage => 'Mynd';
  @override
  String get formatPanelNoImage =>
      'Utan safns er enginn staður til að afrita myndina á';
  @override
  String get editorToolsTitle => 'Verkfæri ritils';
  @override
  String get toolCountListTitle => 'Telja lista';
  @override
  String get toolCountListSubtitle =>
      'Leggur saman það sem línurnar telja upp, sem gátlista';
  @override
  String get toolCountListNeedsList =>
      'Þessi minnispunktur hefur engan lista til að telja';
  @override
  String get tallySourceLabel => 'Listi';
  @override
  String get tallyCutLabel => 'Lesa hverja línu sem';
  @override
  String get tallyCutDash => 'Nafn - gildi';
  @override
  String get tallyCutColon => 'Nafn: gildi';
  @override
  String get tallyCutCommas => 'Gildi aðgreind með kommu';
  @override
  String get tallyCutWhole => 'Öll línan sem eitt gildi';
  @override
  String get tallySortLabel => 'Röð';
  @override
  String get tallySortCount => 'Flest fyrst';
  @override
  String get tallySortAlphabetical => 'Í stafrófsröð';
  @override
  String get tallySortFirstSeen => 'Eins og í listanum';
  @override
  String get tallyInsert => 'Setja inn';
  @override
  String get tallyUpdate => 'Uppfæra';
  @override
  String get tallyNothingToCount => 'Hér er ekkert að telja';
  @override
  String get headingDialogTitle => 'Titilstig';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Ritara tólalista';
  @override
  String get toolbarSettingsHint =>
      'Dragðu til að raða; augað sýnir eða felur hnapp.';
  @override
  String get toolbarShowButton => 'Sýna';
  @override
  String get toolbarHideButton => 'Fela';
  @override
  String get toolbarResetOrder => 'Endurstilla';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Sýna forsýningu';
  @override
  String get showEditorTooltip => 'Sýna ritara';
  @override
  String get noteModeEdit => 'Breyta';
  @override
  String get noteModeRead => 'Lesa';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Leita í minnisblöðum';
  @override
  String get searchModeWords => 'Orð';
  @override
  String get searchModeContains => 'Innifalið';
  @override
  String get searchEmptyHint =>
      'Skrifaðu til að leita í safninu. Bættu við síum eins og #merki, '
      'in:mappa eða status:draft; hnappurinn ? sýnir setningafræðina';
  @override
  String get searchTooShortHint => 'Skrifa að minnsta kosti 2 staf';
  @override
  String get searchBooksTitle => 'Leita í PDF-skjölum og bókum';
  @override
  String get searchBooksSubtitle =>
      'Les texta PDF- og EPUB-skráa safnsins í bakgrunni svo leitin '
      'geti fundið hann. Það tekur mínútur upp í klukkustundir og '
      'orðin eru geymd í skrá aðeins á þessu tæki.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Lesnar bækur: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Ekki læsilegt: $count';
  @override
  String get searchBooksNone => 'Engar PDF- eða EPUB-skrár í safninu';
  @override
  String get searchNoMatches => 'Engar samanburðar';
  @override
  String get searchLoadMore => 'Sýna fleiri';
  @override
  String get searchFiltersTooltip => 'Síur';
  @override
  String get searchFilterTag => 'Merki';
  @override
  String get searchFilterFolder => 'Mappa';
  @override
  String get searchFilterModifiedSince => 'Breytt síðan';
  @override
  String get searchFilterModifiedBefore => 'Breytt fyrir';
  @override
  String get searchFilterCreatedSince => 'Búið til síðan';
  @override
  String get searchFilterCreatedBefore => 'Búið til fyrir';
  @override
  String get searchFilterHasLinks => 'Er með tengla';
  @override
  String get searchFilterHasTasks => 'Er með opin verkefni';
  @override
  String get searchFilterType => 'Tegund minnisblaðs';
  @override
  String get searchFilterLinksTo => 'Tengir á';
  @override
  String get searchOrderRelevance => 'Mikilvægi';
  @override
  String get searchHelpTitle => 'Setningafræði leitar';
  @override
  String get searchHelpWords =>
      'Bæði orðin; það síðasta einnig sem upphaf orðs';
  @override
  String get searchHelpPhrase => 'Nákvæma setningin';
  @override
  String get searchHelpNot => 'Án orðsins';
  @override
  String get searchHelpOr => 'Annað hvort (OR með hástöfum)';
  @override
  String get searchHelpTag => 'Er með merkið';
  @override
  String get searchHelpField =>
      'Frontmatter-reitur (status = draft virkar líka)';
  @override
  String get searchHelpFolder => 'Inni í möppunni';
  @override
  String get searchHelpDates =>
      'Breytt eða búið til: ár, mánuður eða dagur, með > < >= <=';
  @override
  String get searchHelpCompare =>
      'minnismiðar eftir tölu eða dagsetningu í eiginleika, einnig 18..30';
  @override
  String get searchHelpSort => 'í röð eiginleika; með mínus þeir stærstu fyrst';
  @override
  String get searchHelpLinks => 'Er með tengil á annað minnisblað';
  @override
  String get searchHelpType => 'Minnisblöð af þeirri tegund';
  @override
  String get searchHelpLinksTo => 'Minnisblöð sem tengja á minnisblaðið';
  @override
  String get searchHelpNotes =>
      'OR tengir tvö orð eða tvær síur; milli orðs og síu er það bara orðið '
      'OR.';
  @override
  String get searchInFolderAction => 'Leita í þessari möppu';
  @override
  String get searchRecentTitle => 'Nýlegar leitir';
  @override
  String get searchSavedTitle => 'Vistaðar leitir';
  @override
  String get searchRemoveRecent => 'Fjarlægja úr nýlegum leitum';
  @override
  String get searchSaveQuery => 'Vista þessa leit';
  @override
  String get searchUnsaveQuery => 'Fjarlægja úr vistuðum leitum';
  @override
  String get searchSavedMoveToTop => 'Færa efst';
  @override
  String get searchStop => 'Stöðva';
  @override
  String searchScanning(int scanned, int total) =>
      'Leita… $scanned af $total minnisblöðum';
  @override
  String searchShowingFirst(int shown, int total) => 'Fyrstu $shown af $total';
  @override
  String searchTasksAndEvents(int count) => 'Verkefni og viðburðir · $count';
  @override
  String searchInBooks(int count) => 'Í bókum · $count';
  @override
  String searchBookPage(String page) => 'Síða $page';
  @override
  String searchNotes(int count) => 'Nótur · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 niðurstaða' : '$count niðurstöður';
  @override
  String searchMatchesAtLeast(int count) => '$count+ niðurstöður';
  @override
  String get searchMatchesFurther => 'Niðurstöður neðar';
  @override
  String get searchLookingInIndex => 'Leita í orðum skrárinnar…';
  @override
  String get searchInsideWords =>
      'Engin heil orð fundust — sýni samsvörun innan orða';
  @override
  String get searchNoWholeWords => 'Engin heil orð fundust';
  @override
  String get searchInsideWordsScan => 'Leita innan orða (les allar glósur)';
  @override
  String searchDidYouMean(String text) => 'Áttu við $text?';
  @override
  String searchGoal(String scope) => 'Markmið: $scope';

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  @override
  String get replaceTooltip => 'Skipta út…';
  @override
  String get replaceInNoteAction => 'Skipta út í þessu minnisblaði…';
  @override
  String get replaceInThisNote => 'Skipta út í þessu minnisblaði';
  @override
  String get replaceWithLabel => 'Skipta út í';
  @override
  String get replaceCaseSensitive => 'Ágreinir hástafir/lágstafir';
  @override
  String get replaceWholeWordsHint =>
      'ekki er ekki skipt um nema nákvæmar heilar orð';
  @override
  String get replaceConfirm => 'Skipta út';
  @override
  String get replaceCancel => 'Loka';
  @override
  String get replaceUnavailable => 'Umskipti er ekki tiltækt núna';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'öllum tilvikum textans er skipt út, líka inni í orðum';
  @override
  String get replaceRegexHint =>
      r'segðin er lesin línu fyrir línu; $1 setur inn hóp';
  @override
  String replaceRegexInvalid(String message) => 'Ógild segð: $message';

  @override
  String get replaceRegexEmpty =>
      'Segðin getur passað við engan texta og myndi skipta út alls staðar: '
      'láttu hana passa við einhvern texta';
  @override
  String replaceScopeCapped(int count) =>
      'í fyrstu $count minnisblöðunum sem fundust: forskoðunin stoppar þar, '
      'skiptin ná til allra minnisblaða';
  // Editor find & replace (the classic in-note bar, re_editor's find
  // controller + NimanFindPanel).
  @override
  String get findInNoteTooltip => 'Finna í minnisblaðinu';
  @override
  String get editorFindHint => 'Finna';
  @override
  String get editorReplaceHint => 'Skipta út';
  @override
  String get editorFindCaseTooltip => 'Há/lágstafir';
  @override
  String get editorFindWholeWordTooltip => 'Heil orð';
  @override
  String get editorFindRegexTooltip => 'Regluleg segð';
  @override
  String get editorFindInSelectionTooltip => 'Í vali';
  @override
  String get editorFindPreserveCaseTooltip => 'Halda há-/lágstöfum';
  @override
  String get editorFindInvalidPattern => 'Ógilt mynstur';
  @override
  String get editorFindPreviousTooltip => 'Fyrri samanburður';
  @override
  String get editorFindNextTooltip => 'Næsti samanburður';
  @override
  String get editorFindCloseTooltip => 'Loka leit';
  @override
  String get readerFindListTooltip => 'Allar niðurstöður';
  @override
  String get readerContentsFilter => 'Sía titla';
  @override
  String get editorFindReplaceModeTooltip => 'Umskiptahamur';
  @override
  String get editorReplaceOneTooltip => 'Skipta út þennan samanburð';
  @override
  String get editorReplaceAllTooltip => 'Skipta út öllum';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Merki';
  @override
  String get tagsTitle => 'Merki';
  @override
  String get tagsEmpty =>
      'Engin merki enn — bættu við #merki eða tags í frontmatter';
  @override
  String get tagsBackTooltip => 'Aftur í leit';
  @override
  String get tagsNotesEmpty => 'Engin minnisblöð með þessu merki';
  @override
  String tagsNotesCapped(int limit) =>
      'Aðeins fyrstu $limit sýndar — leitaðu eftir marki til að '
      'einkavæða';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Endurnefna merki';
  @override
  String get tagRenameField => 'Nýtt nafn';
  @override
  String tagRenameCount(int notes) => '$notes minnisblöð verða endurskrifuð';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag er þegar til: merkin tvö verða sameinuð';
  @override
  String get tagRenameMergeAction => 'Sameina';
  @override
  String get tagRenameInvalid =>
      'Merki er úr bókstöfum, tölustöfum, _ og -, með / milli hluta';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Endurnefnt í #$tag í $notes minnisblöðum';
  @override
  String tagRenameFailed(int failed) => ' ($failed tókst ekki að skrifa)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Fyrirsögnin "$from" heitir nú "$to": uppfæra tengla í $notes '
      'minnisblöðum?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings fyrirsagnir fengu ný nöfn: uppfæra tengla í $notes '
      'minnisblöðum?';
  @override
  String get headingLinksUpdate => 'Uppfæra tengla';
  @override
  String headingLinksDone(int notes) =>
      'Tenglar uppfærðir í $notes minnisblöðum';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Tilvísanir án tengils';
  @override
  String get unlinkedMentionsEmpty =>
      'Ekkert annað minnisblað nefnir þetta án tengils';
  @override
  String get unlinkedMentionsLink => 'Tengja';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Tengillinn fannst ekki';
  @override
  String get headingNotFoundTitle => 'Titillinn fannst ekki';
  @override
  String get blockNotFoundTitle => 'Blokkin fannst ekki';
  @override
  String get ambiguousLinkTitle => 'Fleiri minnisblöð passa';
  @override
  String get linksToNoteTitle => 'Tenglar á þennan minnispunkt';
  @override
  String get linksToNoteEmpty => 'Enginn minnispunktur vísar hingað enn';
  @override
  String get linksToNoteEmbed => 'ívafið';
  @override
  String get linksToNoteFurther => 'Nefnt neðar';
  @override
  String linksUpdating(int done, int total) =>
      'Uppfæri tengla: $done af $total';
  @override
  String get openLinkFailed => 'Það gekk ekki að opna tengilinn';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Minnisblaðið er ekki til';
  @override
  String missingNoteDialogBody(String path) => 'Búa til „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Lokið';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Allar dagsetningar';
  @override
  String get todoFilter => 'Sil';
  @override
  String get todoNoTokens => 'Engir tokenar í þessari listanum';
  @override
  String get todoEmptyOpen => 'Engin opið verkefni enn';
  @override
  String get todoEmptyFiltered => 'Engin verkefni sem passa';
  @override
  String get todoTitle => 'Verkefni';
  @override
  String get todoAddTooltip => 'Bæta við verkefni';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt form';
  @override
  String get todoHelpTooltip => 'Stuðningur við form';
  @override
  String get todoHelpIntro =>
      'Verkefnin þín er eitt venjulegt textaskjal, eitt verkefni á '
      'línu. Niman skrifar samskiptastefnu fyrir þig, en felur ekkert: '
      'þú getur breytt skjala í hvaða ritara sem er, og Niman skilir '
      'það til baka.';
  @override
  String get todoHelpFilesTitle => 'Tvö skjal';
  @override
  String get todoHelpFilesBody =>
      'Opið verkefni eru í todo.txt í rót bókasafns. Lokað af '
      'verkefni færi línu í done.txt, svo todo.txt heldst stutt. Ef '
      'lokið lína kemur aftur í todo.txt, arkivar Niman hana í næstu '
      'skjallesingu.';
  @override
  String get todoHelpLineTitle => 'Byggingar línu';
  @override
  String get todoHelpLineBody =>
      'Allt fyrir framan lýsingu er valfrjálst og verður að koma í '
      'þessari röð:';
  @override
  String get todoHelpDoneBody =>
      'Býr til lokið verkefni. Niman bæti við því þegar þú merkir '
      'kassann.';
  @override
  String get todoHelpPriority => '(A) til (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Forrangur. A er hærst. Birt sem merki í listanum.';
  @override
  String get todoHelpDatesBody =>
      'Dagsetning lokið, síðan dagsetning búins. Með aðeins einni '
      'dagsetningu er hún dagsetning búins, nema línan byrjar á x.';
  @override
  String get todoHelpTokensTitle => 'Verkefni, aðstæður og merki';
  @override
  String get todoHelpTokensBody =>
      'Hvar sem er í lýsingunni, orð með einum af þessum forsíðum '
      'verður chip sem þú getur silað með. Ekkert er forúthávið: '
      'token er til þegar þú skrifar það.';
  @override
  String get todoHelpProjectBody =>
      'Hvað verkefnið er um, t.d. +bygging eða +ritgerð.';
  @override
  String get todoHelpContextBody =>
      'Hvar eða hvernig þú munt framkvæma það, t.d. @heimili eða @sími';
  @override
  String get todoHelpHashtagBody =>
      'Frjálst merki, fyrir allt sem hin tvö ekkert hafa';
  @override
  String get todoHelpTagsTitle => 'Dagsetningar og minnisbrot';
  @override
  String get todoHelpTagsBody =>
      'Þessar eru key:value merki. Niman skrifar þær frá dialogi '
      'verkefnis og skilar þeim hvar sem þeir birtast á línu.';
  @override
  String get todoHelpDueBody =>
      'Dagsetning lokið. Ákvarðar lit merks og sil lokið.';
  @override
  String get todoHelpRemBody =>
      'Hvenær ábendingin er send, í staðbundinn tíma þíns. Keyrir '
      'jafnvel með slökkuðu skjá og lokuðu forriti.';
  @override
  String get todoHelpRemDesktop =>
      'Á desktop, Niman þarf að keyra þegar tími kominn er: minnisbrot '
      'sýnist meðan forritið er opið, og ef lokuð er keyrir ekkert.';
  @override
  String get todoHelpOtherBody =>
      'Verða vistað nákvæmlega eins og skrifuð, svo merki frá öðrum '
      'todo.txt forritum lifa flutningnum. Niman virkjar ekki á þeim, '
      'rec: included: endurtekinn verkefni endurtekist ekki enn.';
  @override
  String get todoHelpEditTitle => 'Ritun utan Niman';
  @override
  String get todoHelpEditBody =>
      'Verkefni sem þú hafir ekki snertur kemur aftur bit af bit, '
      'með óvenjuleg bil. Breytu einni línu og Niman endurskrifar '
      'aðeins þá línu í formi sínum, og sleppur rest skjalsins.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Bæta við verkefni';
  @override
  String get todoEditTitle => 'Breyta verkefni';
  @override
  String get todoDescriptionHint => 'Lýsing';
  @override
  String get todoCancel => 'Hætta við';
  @override
  String get todoSave => 'Vista';
  @override
  String get todoEditAction => 'Breyta';
  @override
  String get todoDeleteAction => 'Eyða';
  @override
  String get todoSetDue => 'Setja skiladag';
  @override
  String get todoDueTomorrow => 'Á morgun';
  @override
  String get todoDueNextWeek => 'Eftir viku';
  @override
  String get todoPickDate => 'Velja dagsetningu…';
  @override
  String get todoQuickAddHint => 'Bæta við verkefni — +verk @samhengi due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Of seint';
  @override
  String get todoDueToday => 'Í dag';
  @override
  String get todoDueNext7 => 'Næstu 7 daga';
  @override
  String get todoDueNoDate => 'Án dagsetningar';
  @override
  String get todoSectionLater => 'Síðar';
  @override
  String todoSectionPriority(String letter) => 'Forrangur $letter';
  @override
  String get todoSectionNoPriority => 'Enginn forrangur';
  @override
  String get todoClearFilters => 'Hreinsa';
  @override
  String todoFilteredCount(int shown, int total) => '$shown af $total';
  @override
  String todoFilterActive(int count) => 'Sil · $count';
  @override
  String todoDoneOn(String date) => 'Lokið $date';
  @override
  String get todoRowDue => 'Lokið';
  @override
  String get todoRowDueToday => 'Lokið í dag';
  @override
  String get todoSortTooltip => 'Raða';
  @override
  String get todoSortDue => 'Dagsetning lokið';
  @override
  String get todoSortPriority => 'Forrangur';
  @override
  String get todoSortCreation => 'Dagsetning búins';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ekkert';
  @override
  String get todoMorePriorities => 'Fleiri…';
  @override
  String get todoPriorityTitle => 'Forrangur';
  @override
  String get todoNoDueDate => 'Án dagsetningar lokið';
  @override
  String get todoNoReminder => 'Án minnisbrot';
  @override
  String get todoAddProject => '+ Verkefni';
  @override
  String get todoAddContext => '@ Aðstæður';
  @override
  String get todoAddHashtag => '# Merki';
  @override
  String get todoColumnProjects => 'Verkefni';
  @override
  String get todoColumnContexts => 'Aðstæður';
  @override
  String get todoColumnTags => 'Merki';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Minnisbrot fyrir verkefni';
  @override
  String get todoReminderChannelDescription =>
      'Áætluð ókallar fyrir verkefni með tíma minnisbrot.';
  @override
  String get todoReminderBody => 'Minnisbrot fyrir verkefni';
  @override
  String get todoReminderFallbackTitle => 'Minnisbrot fyrir verkefni';
  @override
  String get todoReminderBlocked =>
      'Abendingar eru slökktar, svo minnisbrot mun ekki birtast.';
  @override
  String get todoReminderBattery =>
      'Rafhlaðaaðlagning er virk fyrir Niman. Kerfið getur sett forrit '
      'í svefn ástand og tapa fyrir væntum minnisbrotum.';
  @override
  String get todoReminderInexact =>
      'Þetta tæki leyfir ekki nákvæma ókallar, svo minnisbrot gæti '
      'komit nokkrum mínútum seinni með slökkuðu skjá.';
  @override
  String get reminderShowTokensTitle => 'Merki í ábendingum minnisbrot';
  @override
  String get reminderShowTokensSubtitle =>
      'Heldur +verkefni, @samhengi og #merki í tilkynningunni. Ef slökkt er á '
      'þessu, aðeins texta verkefnisins.';
  @override
  String get todoReminderFixAction => 'Opna stilling';
  @override
  String get todoReminderDismissAction => 'Hafna';
  @override
  String get todoReminderDue => 'Lokið';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Hætta við';
  @override
  String get actionDownload => 'Sækja';
  @override
  String get actionCreate => 'Búa til';
  @override
  String get actionNew => 'Nýtt';
  @override
  String get actionSave => 'Vista';
  @override
  String get actionClear => 'Hreinsa';
  @override
  String get actionChoose => 'Velja';
  @override
  String get actionDelete => 'Eyða';
  @override
  String get actionRename => 'Endurheita';
  @override
  String get renameNameInvalid =>
      'Nafnið inniheldur staf sem skráakerfið hafnar.';
  @override
  String renameNameTaken(String name) => 'Mappan inniheldur þegar „$name“.';
  @override
  String get actionMove => 'Færa';
  @override
  String get actionDuplicate => 'Tvífalda';
  @override
  String get saveAndClose => 'Vista og loka';
  @override
  String get closeUnsavedTitle => 'Óvistuðar breytingar';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}“ hefur breytingar sem enn eru ekki '
          'vistaðar. Vista fyrir lokun?';
    }
    return 'Í ${names.length} minnisblöðum eru breytingar sem enn eru '
        'ekki vistaðar. Vistuðu fyrir lokun?';
  }

  @override
  String get closeSaveFailed => 'Gat ekki vistað; er enn opið.';
  @override
  String get actionRestore => 'Endurheimta';
  @override
  String get actionEmpty => 'Hæla';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Fela hliðarskjal';
  @override
  String get showSidebarTooltip => 'Sýna hliðarskjal';
  @override
  String get windowMinimizeTooltip => 'Lágmarka';
  @override
  String get windowMaximizeTooltip => 'Hámarka';
  @override
  String get windowRestoreTooltip => 'Endurheimta';
  @override
  String get windowCloseTooltip => 'Loka';
  @override
  String get tabFiles => 'Minnispunktar';
  @override
  String get tabSearch => 'Leita';
  @override
  String get tabSettings => 'Stillingar';
  @override
  String get quickNoteTitle => 'Hraðminnisblað';
  @override
  String get treeEmpty => 'Engin minnisblöð enn';
  @override
  String get railHidePlace => 'Fela úr stikunni';
  @override
  String get emptyLibraryTitle => 'Hér er ekkert ennþá';
  @override
  String get emptyLibraryBody =>
      'Hvert minnisblað er Markdown-skrá í möppunni sem þú valdir.';
  @override
  String get emptyLibraryWrite => 'Skrifaðu fyrsta minnisblaðið';
  @override
  String get emptyLibraryWriteHint => 'Gefðu því nafn og byrjaðu að skrifa';
  @override
  String get emptyLibraryImportFolderHint => 'Líka Obsidian-hirsla';
  @override
  String get emptyLibraryImportNotion => 'Flytja inn úr Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Úr útfluttu skránni';
  @override
  String get selectANote => 'Velja minnisblað';
  @override
  String get showListTooltip => 'Sýna list';
  @override
  String get editRawTooltip => 'Breyta hrátt';

  @override
  String get sortLastModified => 'Síðast breytt';

  @override
  String get sortDateCreated => 'Stofndagur';

  @override
  String get sortSize => 'Stærð';

  @override
  String get sortAscending => 'Hækkandi';

  @override
  String get sortDescending => 'Lækkandi';
  @override
  String get viewList => 'Listi';
  @override
  String get viewGrid => 'Hnitanet';
  @override
  String get viewGroup => 'Sýn';
  @override
  String get folderUpTooltip => 'Upp (Alt+Upp)';
  @override
  String get breadcrumbMoreTooltip => 'Fleiri möppur';
  @override
  String get libraryCrumb => 'Safn';
  @override
  String folderEmpty(String name) => 'Ekkert í $name ennþá';
  @override
  String get folderEmptyHint =>
      'Ýttu á + til að búa til skýrslu eða möppu hér.';
  @override
  String get newNoteTitle => 'Nýtt minnisblað';
  @override
  String get newItemTooltip => 'Nýtt';
  @override
  String get closeMenuTooltip => 'Loka';
  @override
  String get shellActionFailed => 'Ekki tókst að ljúka aðgerðinni';
  @override
  String get newFolderTitle => 'Ný mappa';
  @override
  String get newNoteSameFolder => 'Nýtt minnisblað í sömu möppu';
  @override
  String get newFromTemplateSameFolder => 'Nýtt úr sniðmáti í sömu möppu';
  @override
  String trashOriginalPath(String path) => 'var í $path';
  @override
  String get trashOriginalRoot => 'var \u00ed r\u00f3t b\u00f3kasafnsins';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 atri\u00f0i' : '$count atri\u00f0i';
  @override
  String get newNoteHere => 'Nýtt minnisblað hér';
  @override
  String get newAudioNoteHere => 'Nýtt raddminnisblað hér';
  @override
  String get newSlidesHere => 'Ný kynning hér';
  @override
  String get newFlashcardsHere => 'Ný minniskort hér';
  @override
  String get newFolderHere => 'Ný mappa hér';
  @override
  String get newListNoteTitle => 'Nýtt listaminnisblað';
  @override
  String get newListNoteDefault => 'Listi minn';
  @override
  String get setAsQuickNote => 'Stilla sem hraðminnisblað';
  @override
  String get currentQuickNote => 'Núverandi hraðminnisblað';
  @override
  String pinnedSectionCount(int count) => 'Fastgirt · $count';
  @override
  String get templateFolderTitle => 'Mappa fyrir smíðir';
  @override
  String get newFromTemplateTitle => 'Nýtt frá smíð';
  @override
  String get newFromTemplateHere => 'Nýtt frá smíð hér';
  @override
  String get templateOpenFailed => 'Ekki tókst að opna sniðmátið';
  @override
  String get templateFormTitle => 'Fylla út smíð';
  @override
  String get templateFormBacklink => 'Tengd frá';
  @override
  String get templateFormNoNote => 'Án minnisblaðs';
  @override
  String get templateFormPickNote => 'Velja minnisblað';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Stafsetningar staðir í smíð';
  @override
  String get templateHelpSubtitle =>
      'Dagsetning, titill og önnur gildi til að fylla út';
  @override
  String get quickNoteSubtitle => 'Minnisblaðið sem flipinn Flýtiglós opnar';
  @override
  String get listFolderSubtitle => 'Nýju verkefnalistarnir';
  @override
  String get templateFolderSubtitle => 'Uppspretta „Nýtt úr sniðmáti“';
  @override
  String get attachmentsFolderSubtitle =>
      'Myndir og hljóð sett inn í minnisblað';
  @override
  String get templateHelpIntro =>
      'Smíð er venjulegt minnisblað með holum. Nýtt minnisblað úr '
      'henni fær textann og holurnar eru fylltar.';
  @override
  String get templateHelpUnknown =>
      'Stafsetningsstaður sem Niman ekki þekkir heldst nákvæmlega eins '
      'og skrifuð, svo stafvilla birtist í minnisblaðinu en ekki broti '
      'línu.';
  @override
  String get templateHelpValuesTitle => 'Gildi';
  @override
  String get templateHelpTitleBody => 'Heitið sem minnisblaðið fær.';
  @override
  String get templateHelpDateBody =>
      'Í dag og núverandi tími. Báðar tekja form: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Dagsetning og tími saman.';
  @override
  String get templateHelpUuidBody => 'Ný auðkennsla, ólík í hverjum birtum.';
  @override
  String get templateHelpCounterBody =>
      'Tala sem eykst nafn, vistuð yfir endurræsingar: fyrsta '
      'minnisblaðið fær 1, það næsta 2. Sama nafn í einu minnisblaði '
      'skrifar sama tölu; samsettu með |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Setur bendilinn hér þegar minnisblaðið er búið til; merkið sjálft er '
      'ekki skrifuð. Fyrsta merkið vinnur, án sila, aðeins nýjar '
      'minnisblöð — og lyklaborð opnast jafnvel þegar sjálfvirkur '
      'fókus er slökktur.';
  @override
  String get templateHelpDatesTitle => 'Skrifa dagsetningar';
  @override
  String get templateHelpDatesBody =>
      'Þessar staðar fyrir hlutum dagsetningar í form. Allt annað er '
      'bóstaflengt, og texti í einföldum merkjum er einnig bóstaflengt. '
      'Nöfn mánaða og daga fylgja tungumáli forritsins.';
  @override
  String get templateHelpYear => 'ár: 2026, 26';
  @override
  String get templateHelpMonth => 'mánuður: 03, 3, Mars, Mar';
  @override
  String get templateHelpDay => 'dagur: 09, 9, Mánudagar, Mán';
  @override
  String get templateHelpTime => 'klukkutímar, mínútur, sekúndur';
  @override
  String get templateHelpWeek => 'ISO vika og fjórðungur: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Sil';
  @override
  String get templateHelpFiltersBody =>
      'Gildin geta fylgast af silum, sett frá vinstri á hægri.';
  @override
  String get templateHelpCaseBody =>
      'Há, lág og fyrsti hástafir hvers orðs — orð sem þú hefur '
      'skrifað sjálfur með hástafi heldst óbreytt.';
  @override
  String get templateHelpSlugBody =>
      'Form texta fyrir tengla, til að byggja wikilink.';
  @override
  String get templateHelpPadBody =>
      'Kortar endann; fyllir með núllum upp í breidd; notar forfelling '
      'þegar gildið er tómt.';
  @override
  String get templateHelpShiftBody =>
      'Færi dagsetningu eftir daga, vikur, mánuði eða ár — kynning '
      'næstu viku, skjal af síðasta mánuði.';
  @override
  String get templateHelpSnapBody =>
      'Festu dagsetningu í byrjun eða lok sína viku, mánuð eða ár.';
  @override
  String get templateHelpAskTitle => 'Eitthvað spyr þig';
  @override
  String get templateHelpAskBody =>
      'Form birtist áður en minnisblaðið er búið til, eitt svið fyrir '
      'hverjar spurningar — og eitt fyrir tengil aftur, þegar smíðin '
      'biðst eitt. Sama merkið tvisvar er ein spurning, og svör hennar '
      'fyllir alla birta — mappa og heiti skjals innifalið.';
  @override
  String get templateHelpAskFieldBody =>
      'Skriftsvid; texti eftir tvær semmur er það sem hefur að fara.';
  @override
  String get templateHelpChoiceBody => 'Val úr listanum, aðskilin með kommu.';
  @override
  String get templateHelpWhereTitle => 'Hvert minnisblaðið fer';
  @override
  String get templateHelpWhereBody =>
      'Þetta er ekki texti: það er leiðbeiningar, og lifir í niman: '
      'blokk í sama frontmatter smíðans. Blokk er virkjað og síðan er '
      'hún fjarlægð, svo hún birtist aldrei í minnisblaðinu. Gildi '
      'þeirra geta innihaldið stafsetningar staði.';
  @override
  String get templateHelpFolderBody =>
      'Mappa þar sem minnisblaðið er búið til, búin til ef hún er ekki '
      'til. Án hennar fer minnisblaðið þangað sem þú varst.';
  @override
  String get templateHelpFilenameBody =>
      'Hvað minnisblaðið heitir. Smíð sem segir það ekki er ekki '
      'spurð um nafn.';
  @override
  String get templateHelpAppendBody =>
      'Bætir við minnisblaðið ef það er þegar til, í stað þess að búa '
      'til annað. Þannig safnast mánuður af fundum í eitt skjal.';
  @override
  String get templateHelpOpenBody =>
      'Hvað gerist eftir að minnisblaðið er búið til: ritill (sjálfgefið), '
      'forskoðun eða ekkert — minnisblaðið er auðkennt og þú verður '
      'þar sem þú varst.';
  @override
  String get templateHelpAroundTitle => 'Hvar kemur það frá';
  @override
  String get templateHelpParentBody =>
      'Minnisblaðið sem þú velur í forminu, sjálfgefið það sem er á '
      'skjánum; skrifaðu [[{{parent}}]] fyrir tengil aftur í það.';
  @override
  String get templateHelpFolderValueBody =>
      'Mappan þar sem minnisblaðið lendir.';
  @override
  String get templateHelpProjectBody =>
      'Mappa verkefnisins sem minnismiðinn verður til í; tóm utan verkefnis.';
  @override
  String get templateHelpClipboardBody =>
      'Það sem er á klemmuspjaldinu, og val ritilsins þegar minnisblaðið '
      'er búið til út frá því.';
  @override
  String get templateHelpIncludeTitle => 'Endurnýting hluta';
  @override
  String get templateHelpIncludeBody =>
      'Setur inn aðra smíð, svo tíu smíðar geta deilt sama checklist. '
      'Leitast fyrst í smíðamappa, og .md getur verið yfirséð. Spurningar '
      'hennar bætast við sama form.';
  @override
  String get templateHelpExampleTitle => 'Allt saman';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ smíð „$path" er ekki til';
  @override
  String includeCycle(String path) => '⚠ „$path" inniheldur sjálfa sig';
  @override
  String includeTooDeep(String path) => '⚠ „$path" er teygð of djúpt';
  @override
  String get frontmatterTitle => 'Eiginleikar';
  @override
  String get frontmatterPanelTitle => 'Eiginleikaspjald';
  @override
  String get frontmatterPanelSubtitle =>
      'Sýnir eiginleika skjalsins fyrir ofan það. Lokað þar til þú '
      'opnar það.';

  @override
  String get frontmatterPanelInSourceTitle => 'Eiginleikaspjald í kóðaham';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Sýna það líka fyrir ofan frumtextann, þar sem '
      'frontmatter-blokkin sést þegar.';

  @override
  String get convertHtmlOnPasteTitle => 'Umbreyta HTML við límingu';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Texti sem er afritaður af vefsíðu er límdur sem Markdown. Skipunin'
      ' '
      '„Líma sem Markdown“ límir þá hreinan texta.';
  @override
  String get smartTypographyTitle => 'Snjöll leturgerð';
  @override
  String get smartTypographySubtitle =>
      'Þegar þú skrifar verða bein gæsalappir að leturfræðilegum '
      'eftir tungumáli minnismiðans, -- að stuttu striki (en), --- '
      'að löngu striki (em) og ... að úrfellingarpunktum. Aldrei í '
      'kóða, formúlum eða eigindum.';
  @override
  String get frontmatterShowRaw => 'Hrátt YAML';
  @override
  String get frontmatterShowFields => 'Reitir';
  @override
  String get frontmatterAddField => 'Bæta við eiginleika';
  @override
  String get frontmatterNewField => 'Nýr eiginleiki';
  @override
  String get frontmatterEditField => 'Breyta eiginleika';
  @override
  String get frontmatterKeyLabel => 'Lykill';
  @override
  String get frontmatterValueLabel => 'Gildi';
  @override
  String get frontmatterTypeLabel => 'Tegund';
  @override
  String get frontmatterListHint => 'Aðgreindu atriði með kommum';
  @override
  String get frontmatterRemoveField => 'Fjarlægja eiginleika';
  @override
  String get frontmatterNoFields => 'Engir eiginleikar';
  @override
  String get frontmatterKeyUnavailable =>
      'Þetta eigindi er þegar til og ekki er hægt að breyta því hér.';
  @override
  String get frontmatterTypeText => 'texti';
  @override
  String get frontmatterTypeNumber => 'tala';
  @override
  String get frontmatterTypeDate => 'dagsetning';
  @override
  String get frontmatterTypeBoolean => 'bólskt';
  @override
  String get frontmatterTypeList => 'listi';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter ekki skilað: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter „$template" ekki skilað, svo mappa og heiti skjals '
      'hennar gerðu ekkert: $reason';
  @override
  String get templatePickerTitle => 'Velja smíð';
  @override
  String templatePickerEmpty(String folder) =>
      'Engar smíðar enn. Settu minnisblað í $folder/ og það verður '
      'ein.';

  // Tree actions.
  @override
  String get actionPin => 'Fastgripa';
  @override
  String get actionUnpin => 'Leyfa lausa';
  @override
  String get pinToWidget => 'Festu á forsíðu-vísí';
  @override
  String get pinnedForWidget => 'Fest: settu núna vísíð Nota á forsíðuna';
  @override
  String get pinWidgetUnavailable => 'Forsíðu-vísí eru til fáan á Android';

  @override
  String get widgetOffTodo => 'Verkefni eru óvirk í þessu bókasafni';
  @override
  String get widgetOffStudy => 'Nám er óvirkt í þessu bókasafni';
  @override
  String get widgetOffWidgets =>
      'Græjur á heimaskjá eru óvirkar í þessu bókasafni';
  @override
  String get widgetOpenFeatures => 'Opna eiginleika';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Sýna í skráastjóra';
  @override
  String get openInDefaultApp => 'Opna í sjálfgefnu forriti';
  @override
  String get newTab => 'Nýr flipi';
  @override
  String get launcherRecent => 'Nýleg minnisblöð';
  @override
  String get openNotesTooltip => 'Opnir minnispunktar';
  @override
  String get closeTabTooltip => 'Loka';
  @override
  String get openInNewTab => 'Opna í nýjum flipa';
  @override
  String get splitRight => 'Skipta til hægri';
  @override
  String get splitDown => 'Skipta niður';
  @override
  String get moveToOtherPane => 'Færa í hina rúðuna';
  @override
  String get openBeside => 'Opna til hliðar';
  @override
  String get actionOpen => 'Opna';
  @override
  String get revealInTree => 'Sýna í trénu';
  @override
  String get closeAllNotes => 'Loka öllu';
  @override
  String get tabCloseOthers => 'Loka hinum';
  @override
  String get tabCloseToRight => 'Loka til hægri';
  @override
  String get copyPathAction => 'Afrita slóð';
  @override
  String get copyAsWikilinkAction => 'Afrita sem wikilink';
  @override
  String get sidePanelTooltip => 'Sýna eða fela hliðarspjaldið';
  @override
  String get historyAllVersions => 'Allar útgáfur';
  @override
  String get commandPaletteTitle => 'Skipanaspjald';
  @override
  String get goToNoteTitle => 'Fara í minnispunkt';
  @override
  String get paletteGroupNote => 'Minnispunktur';
  @override
  String get paletteGroupEditor => 'Ritill';
  @override
  String get paletteGroupView => 'Sýn';
  @override
  String get paletteGroupLibrary => 'Safn';
  @override
  String get paletteGroupGoTo => 'Fara í';
  @override
  String get appMenuTooltip => 'Valmynd';
  @override
  String get appMenuHelp => 'Hjálp';
  @override
  String get macMenuWindow => 'Gluggi';
  @override
  String get paletteGroupJournal => 'Dagbók';
  @override
  String get journalToday => 'Færsla dagsins';
  @override
  String get journalPrevious => 'Fyrri færsla';
  @override
  String get journalNext => 'Næsta færsla';
  @override
  String get commandNeedJournalEntry => 'Þarf opna dagbókarfærslu';
  @override
  String journalCreateAsk(String day) =>
      'Engin færsla enn fyrir $day. Búa hana til?';
  @override
  String journalTemplateMissing(String path) =>
      'Ekki tókst að lesa dagbókarsniðmátið $path: færslan var búin til án '
      'þess.';
  @override
  String get journalIntro =>
      'Ein færsla á dag, búin til úr sniðmáti í fyrsta sinn sem þú opnar '
      'daginn. Þessar stillingar fylgja safninu.';
  @override
  String get journalFolderTitle => 'Dagbókarmappa';
  @override
  String get journalFolderSubtitle => 'Hvert færslurnar fara';
  @override
  String get journalEntryNameTitle => 'Heiti færslu';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM eða M, DD eða D fyrir dagsetninguna; / býr til möppu; texti '
      "innan 'gæsalappa' helst óbreyttur";
  @override
  String journalEntryNamePreview(String path) => 'Færsla dagsins: $path';
  @override
  String get journalEntryNameInvalid =>
      'Þarf YYYY, mánuð (MM eða M) og dag (DD eða D), og ekkert sem '
      'skráarheiti má ekki innihalda';
  @override
  String get journalTemplateTitle => 'Sniðmát';
  @override
  String get journalTemplateSubtitle => 'Á hverju ný færsla byrjar';
  @override
  String get journalTemplateNone => 'Ekkert: fyrirsögn með dagsetningunni';
  @override
  String get journalDayStartTitle => 'Nýr dagur hefst kl.';
  @override
  String get journalDayStartSubtitle =>
      'Seint á fótum? Kl. 04:00 tilheyrir nóttin enn deginum á undan';
  @override
  String get journalRecent => 'Nýlegt';
  @override
  String journalStreak(int days) => 'Röð í dögum: $days';
  @override
  String get journalOnThisDay => 'Á þessum degi';
  @override
  String get journalWeeklyReview => 'Vikuyfirlit';
  @override
  String get journalTasksDone => 'Lokin verkefni';
  @override
  String get journalWeekEmpty => 'Ekkert þessa viku';
  @override
  String get journalNoEntry => 'Engin færsla fyrir þennan dag';
  @override
  String get journalOpenEntry => 'Opna';
  @override
  String get journalNewEntry => 'Ný dagbókarfærsla';
  @override
  String get journalShowCalendar => 'Sýna dagatalið';
  @override
  String get journalFabToday => 'Dagbókarfærsla dagsins';
  @override
  String get journalEvents => 'Viðburðir';
  @override
  String get journalDayEntry => 'Færsla dagsins';
  @override
  String get journalDayTasks => 'Verkefni dagsins';
  @override
  String journalWeek(int week) => 'Vika $week';
  @override
  String journalDueOn(String day) => 'Á gjalddaga $day';
  @override
  String get commandsTitle => 'Skipanir';
  @override
  String get commandsIntro =>
      'Skipanaspjaldið býður aðeins upp á skipanir sem hægt er að keyra þar '
      'sem þú ert. Hér eru þær allar, og hvenær hver birtist.';
  @override
  String get commandsKeysNote =>
      'Hér er engu breytt. Lyklarnir eru þeir sem eru stilltir í '
      '„Lyklaborðssnarstæður“ og fylgja hverri breytingu þar.';
  @override
  String get commandsOpenShortcuts => 'Breyta lyklum í „Lyklaborðssnarstæður“';
  @override
  String get commandsChangeKeyTooltip => 'Breyta í „Lyklaborðssnarstæður“';
  @override
  String get commandsSubtitle => 'Hvað skipanaspjaldið getur keyrt, og hvenær';
  @override
  String get keyboardShortcutsSubtitle => 'Breyta lyklum hverrar skipunar';
  @override
  String get commandNeedNone => 'Alltaf tiltæk';
  @override
  String get commandNeedOpenNote => 'Krefst opinnar glósu';
  @override
  String get commandNeedTextNote => 'Krefst opinnar textaglósu';
  @override
  String get commandNeedProseNote => 'Krefst prósa-glósu';
  @override
  String get commandNeedWideWindow => 'Aðeins í breiðum glugga';
  @override
  String get commandNeedDesktop => 'Aðeins á tölvu';
  @override
  String get commandNeedNotInZen => 'Ekki í Zen-ham';
  @override
  String get commandNeedZenRoom => 'Tölva, með glósu opna í flipa';
  @override
  String get commandNeedPreview => 'Með forskoðun á, í textaglósu';
  @override
  String get commandNeedTwoEditors => 'Með báða ritla virka';
  @override
  String get searchBoxLabel => 'Leita eða keyra';
  @override
  String get searchCloseTooltip => 'Loka leit';
  @override
  String get paletteAll => 'Allt';
  @override
  String get paletteShowAllBeside => 'Sýna allar niðurstöður til hliðar';
  @override
  String get paletteShowAll => 'Sýna allar niðurstöður';
  @override
  String paletteNewNote(String text) => 'Nýtt minnisblað „$text“';
  @override
  String get paletteFilterFooter => 'tab til að sía';
  @override
  String get paletteHint => 'Leita í minnispunktum, verkefnum og skipunum';
  @override
  String get paletteNoResults => 'Ekkert fannst';
  @override
  String get paletteCommands => 'Skipanir';
  @override
  String get paletteNotes => 'Minnispunktar';
  @override
  String get paletteFooter =>
      '↑↓ til að færa · ↵ til að nota · esc til að loka';
  @override
  String get paletteFooterTouch => 'Ýttu til að nota · nælan heldur því efst';
  @override
  String get palettePinned => 'Fest';
  @override
  String get palettePin => 'Festa';
  @override
  String get paletteUnpin => 'Losa';
  @override
  String get palettePinFooter => 'alt+P til að festa';
  @override
  String get spellCheckScanning => 'Athugar minnismiðann…';
  @override
  String get spellCheckAgain => 'Athuga aftur';
  @override
  String spellCheckCapped(int count) =>
      'Fyrstu $count eru sýndar: lagaðu nokkrar og athugaðu svo aftur fyrir '
      'restina';
  @override
  String get dropHint =>
      'Slepptu Markdown-skrám til að opna þær, eða möppu til að flytja hana '
      'inn';
  @override
  String get dropNothing =>
      'Skjáborðið afhenti engar skrár fyrir þetta sleppi.';
  @override
  String get importFolderAction => 'Flytja inn';
  @override
  String get notionImportTitle => 'Flytja inn Notion-útflutning';
  @override
  String get notionImportFailed =>
      'Ekki tókst að flytja inn Notion-útflutninginn';
  @override
  String get icsImportTitle => 'Flytja inn viðburði úr .ics skrá';
  @override
  String get icsExportTitle => 'Flytja út viðburði sem .ics skrá';
  @override
  String icsImported(int count) => 'Innfluttir viðburðir: $count';
  @override
  String icsDuplicates(int count) => 'Þegar í dagatalinu: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Endurtekin viðburðir skrifaðir dag fyrir dag: $events, sem $lines '
      'viðburðir';
  @override
  String icsUnsupported(int count) =>
      'Endurtekin viðburðir aðeins á fyrsta degi: $count';
  @override
  String icsSkipped(int count) => 'Sleppt: $count';
  @override
  String get icsImportFailed => 'Ekki tókst að flytja þá skrá inn';
  @override
  String icsExported(int count) => 'Útfluttir viðburðir: $count';
  @override
  String get icsExportAll => 'Allir viðburðir';
  @override
  String get icsExportRange => 'Veldu tímabil…';
  @override
  String get icsExportQuestion => 'Hvaða viðburði viltu flytja út?';
  @override
  String dropRejected(String names) =>
      'Hér opnast aðeins Markdown-skrár, EPUB-bækur og möppur: $names';
  @override
  String importFolderTitle(String name) => 'Flytja inn „$name“?';
  @override
  String importFolderBody(int count) =>
      'Markdown-skrár hennar ($count) eru afritaðar í nýja möppu í safninu. '
      'Mappan sem þú slepptir helst óbreytt.';
  @override
  String importFolderDone(String folder) => 'Flutt inn í $folder';
  @override
  String importFolderEmpty(String name) => 'Engar Markdown-skrár í $name';
  @override
  String get importFolderSettingsTitle => 'Flytja inn möppu';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Markdown-skrár hennar ($notes) eru afritaðar og vefsíður hennar '
      '($pages) umbreyttar í minnispunkta, í nýrri möppu í safninu. '
      'Upprunalega mappan helst óbreytt.';
  @override
  String get importFolderTooLarge => 'Þessi mappa er of stór til að flytja inn';
  @override
  String get importFolderFailed => 'Ekki tókst að flytja möppuna inn';
  @override
  String get importFolderReading => 'Les möppuna…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Flutt inn í $folder (skrár sem var sleppt: $count)';
  @override
  String get epubConvertCommand => 'Umbreyta EPUB í Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Umbreyta EPUB í Markdown';
  @override
  String get epubConvertReading => 'Les bókina…';
  @override
  String get convertPerChapter => 'Ein glósa á kafla';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Glósur: $notes · möppur: $folders';
  @override
  String get convertOneNote => 'Ein glósa';
  @override
  String get convertOneNoteDetail => 'Öll bókin í einni glósu';
  @override
  String get convertInto => 'Í';
  @override
  String get convertTargetNote => 'Markdown-minnisblað';
  @override
  String get convertStart => 'Umbreyta';
  @override
  String convertProgress(int done, int total) => 'Skrifa $done af $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Umbreytt í $made (glósur: $notes, myndir: $pictures)';
  @override
  String get epubConvertProtected =>
      'Þessi bók er varin (DRM): ekki er hægt að umbreyta textanum';
  @override
  String epubConvertNotABook(String name) =>
      '„$name“ er ekki læsileg EPUB-skrá';
  @override
  String get epubConvertTooLarge => 'Þessi bók er of stór til að umbreyta';
  @override
  String get addBookToLibrary => 'Bæta við bókasafn';
  @override
  String addBookFailed(String name) =>
      'Ekki tókst að bæta $name við bókasafnið';
  @override
  String get convertChapterName => 'Kafli {n}';
  @override
  String get convertOpening => 'Forsíður';
  @override
  String get convertContents => 'Efnisyfirlit';
  @override
  String get epubConvertPickTitle => 'Veldu EPUB til að umbreyta';
  @override
  String get htmlConvertCommand => 'Umbreyta HTML í Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Umbreyta HTML-skrá í Markdown';
  @override
  String get htmlConvertPickTitle => 'Veldu HTML-skrá til að umbreyta';
  @override
  String get htmlConvertReading => 'Les síðuna…';
  @override
  String htmlConvertMany(int count) => 'HTML-skrár: $count';
  @override
  String htmlConvertUnreadable(String name) => 'Ekki tókst að lesa „$name“';
  @override
  String get htmlConvertTooLarge => 'Þessi síða er of stór til að umbreyta';
  @override
  String get htmlConvertCharset => 'Textakóðun þessarar síðu er ekki studd';
  @override
  String get htmlDropTitle => 'Hvað á að gera við HTML-skrána sem var sleppt?';
  @override
  String get htmlDropConvertDetail => 'Búa til glósu úr síðunni, með myndunum';
  @override
  String get htmlDropAttach => 'Hengja við';
  @override
  String get htmlDropAttachDetail => 'Geyma skrána með opnu glósunni, óbreytta';
  @override
  String get htmlDropBoth => 'Hengja við og umbreyta';
  @override
  String get htmlDropBothDetail =>
      'Geyma skrána með opnu glósunni og búa til glósu úr síðunni';
  @override
  String get htmlDropNeedsNote =>
      'Til að hengja við þarf glósa að vera opin í safninu';
  @override
  String get openFileTitle => 'Opna skrá';
  @override
  String get outsideFileNote =>
      'Utan safns: vistuð þar sem hún er, ekki í skrá, engin saga, tenglum '
      'ekki fylgt';
  @override
  String get typewriterOn => 'Kveikja á ritvélarham';
  @override
  String get typewriterOff => 'Slökkva á ritvélarham';
  @override
  String get typewriterTitle => 'Ritvélarhamur';
  @override
  String get formatNoteTitle => 'Taka til í Markdown';
  @override
  String get formatNoteDone => 'Tekið var til í glósunni.';
  @override
  String get exportTitle => 'Flytja út';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Utan forritsins';
  @override
  String get exportDestinationOutsideDetail =>
      'Vistað þar sem þú velur, með glugga kerfisins';
  @override
  String get exportDestinationLibrary => 'Í bókasafnið';
  @override
  String get exportDestinationLibraryDetail =>
      'Skrifað í möppu í þessu bókasafni';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Flytja „$name“ út sem $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Útflutningur';
  @override
  String get pdfPaperTitle => 'Pappír PDF-skjala';
  @override
  String get pdfPaperSubtitle =>
      'Örkin sem útflutt PDF er prentuð á, fyrir öll bókasöfn';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Flutt út í $place';
  @override
  String exportFailed(Object error) => 'Útflutningur mistókst: $error';
  @override
  String get exportSelectionName => 'Val';
  @override
  String get exportLibraryTitle => 'Flytja safnið út…';
  @override
  String get exportNoteTitle => 'Flytja minnisblað út…';
  @override
  String get exportNoteOpenOne => 'Opnaðu minnisblað til að flytja það út';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Bók án lýsigagna';
  @override
  String get exportEpubNoIndex =>
      'Þessi mappa hefur engan index.md í rót sinni. Bókin ber nafn '
      'möppunnar og engan höfund, kápu eða seríu.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md hefur ekkert frontmatter. Bókin ber nafn möppunnar og '
      'engan höfund, kápu eða seríu.';
  @override
  String get exportAnyway => 'Flytja út samt';
  @override
  String get exportPdfPicture =>
      'PDF-skjalið er mynd af síðunum; settu upp vafra fyrir valanlegan '
      'texta.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF-vélin mistókst ($reason): skjalið var teiknað sem mynd.';

  @override
  String get exportPdfNoEngineTitle => 'PDF sem mynd';

  @override
  String get exportPdfNoEngine =>
      'Enginn vafri fannst á þessari tölvu. Nótan er teiknuð sem '
      'mynd af síðunum: ekki er hægt að velja eða leita í textanum, '
      'og löng nóta tekur lengri tíma.';
  @override
  String get lintFixAll => 'Leiðrétta allt';
  @override
  String get lintTooLong =>
      'Þessi minnismiði er of langur til að yfirfara hér.';
  @override
  String get formatNoteAlreadyTidy => 'Glósan var þegar snyrtileg.';
  @override
  String get lintRulesTitle => 'Markdown-reglur';
  @override
  String get lintRulesSubtitle =>
      'Hvað hreinsunin lagar: auðar línur í listum, gátbox, bil eftir '
      'merkingu og kóðablokkir.';
  @override
  String get lintRulesReset => 'Frumstilla';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Allar $all' : '$on af $all';
  @override
  String get lintRuleTightLists => 'Þéttir listar';
  @override
  String get lintRuleTaskMarker => 'Gátbox';
  @override
  String get lintRuleListSpacing => 'Bil í listum';
  @override
  String get lintRuleClosingFence => 'Lokun kóðablokkar';
  @override
  String get lintRuleFenceLanguage => 'Tungumál kóðablokkar';
  @override
  String get lintRuleJoinWrappedItems => 'Sameina línubrotna listaliði';
  @override
  String get lintRuleJoinParagraphLines => 'Sameina línubrotnar málsgreinar';
  @override
  String get lintRuleSplitParagraphLines => 'Skipta línum í málsgreinar';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Breyta þvinguðum línuskiptum í málsgreinar';
  @override
  String get tidyOnCloseTitle => 'Taka til í Markdown við lokun';
  @override
  String get tidyOnCloseSubtitle =>
      'Þegar þú lokar glósu sem þú breyttir er tekið til í Markdown hennar '
      'eins og með skipuninni „Taka til í Markdown“. Glósur yfir 4 MB eru '
      'látnar óbreyttar.';
  @override
  String get typewriterSubtitle =>
      'Línan sem þú skrifar helst fyrir miðju ritilsins';
  @override
  String get zenMode => 'Zen-hamur';
  @override
  String get zoomIn => 'Auka aðdrátt';
  @override
  String get zoomOut => 'Minnka aðdrátt';
  @override
  String get zoomReset => 'Endurstilla aðdrátt';
  @override
  String get zenModeEnter => 'Fara í zen-ham';
  @override
  String get zenModeLeave => 'Hætta í zen-ham';
  @override
  String get keySpace => 'Bil';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Bakklykill';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Upp';
  @override
  String get keyArrowDown => 'Niður';
  @override
  String get keyArrowLeft => 'Vinstri';
  @override
  String get keyArrowRight => 'Hægri';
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
  String get shortcutNone => 'Enginn flýtilykill';
  @override
  String get shortcutRestoreDefaults => 'Endurheimta sjálfgefið';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Setja alla flýtilykla aftur eins og Niman afhendir þá?';
  @override
  String get shortcutRevert => 'Aftur í sjálfgefið';
  @override
  String get shortcutClear => 'Fjarlægja flýtilykil';
  @override
  String get shortcutCapturePrompt =>
      'Ýttu á lyklana. Esc og Tab eru líka tekin: Hætta við er leiðin út.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Bættu við Ctrl, Alt eða Meta: stakur lykill er til að skrifa.';
  @override
  String get shortcutMove => 'Færa hann';
  @override
  String get shortcutUseAnyway => 'Nota samt';
  @override
  String get shortcutUndo => 'Afturkalla';
  @override
  String get shortcutRedo => 'Endurtaka';
  @override
  String shortcutCaptureTitle(String command) => 'Lyklar fyrir $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys tilheyrir þegar $other. Færa hingað? $other verður án '
      'flýtilykils.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys er líka $what í textareitum og ritlinum. Þar tekur skipunin þín '
      'hann.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys er líka $what í textareitum og ritlinum. Þar tekur þessi '
      'bendilslykill hann.';
  @override
  String get openFileMissing => 'Skrá þessa minnisblaðs er ekki á disknum';
  @override
  String get openFileFailed => 'Ekki tókst að opna þetta minnisblað utan Niman';
  @override
  String get attachmentUnreadable => 'Ekki tókst að sýna þessa skrá.';
  @override
  String get attachmentMissing => 'Þessi skrá er ekki á disknum.';
  @override
  String get attachmentOpenFailed =>
      'Ekki tókst að opna þessa skrá utan Niman.';
  @override
  String get pictureEditAction => 'Snúa og klippa';
  @override
  String get pictureRotateLeft => 'Snúa til vinstri';
  @override
  String get pictureRotateRight => 'Snúa til hægri';
  @override
  String get pictureSaveCopy => 'Vista sem afrit';
  @override
  String get pictureReplace => 'Skipta út upprunalegu myndinni';
  @override
  String pictureSaved(String name) => 'Vistað sem $name';
  @override
  String get pictureReplaced => 'Skipt út. Gamla myndin er í ruslinu.';
  @override
  String get pictureEditFailed => 'Ekki tókst að vista myndina.';
  @override
  String get copyPlaceLink => 'Afrita tengil á þennan stað';
  @override
  String get placeLinkCopied => 'Tengill afritaður';
  @override
  String pdfPageLabel(String name, int page) => '$name, bls. $page';
  @override
  String get annotationsFolderTitle => 'Mappa fyrir athugasemdir';
  @override
  String get annotationsFolderSubtitle => 'Glósur sem skýra PDF-skjal eða bók';
  @override
  String get captureFolderTitle => 'Mappa fyrir vefúrklippur';
  @override
  String get captureFolderSubtitle =>
      'Vefsíður og tilvitnanir vistaðar sem nýjar glósur';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Útflutningsmappa';
  @override
  String get exportOpensInSubtitle =>
      'Hvar vistunarglugginn opnast við útflutning';
  @override
  String get exportOpensInSystem => 'Þar sem kerfið opnar hann';
  @override
  String get exportOpensInLibrary => 'Mappa þessa bókasafns';
  @override
  String get annotationNoteSuffix => 'Athugasemd';
  @override
  String get annotateAction => 'Skrifa athugasemd';
  @override
  String get annotationCommentHint => 'Athugasemdin þín';
  @override
  String get annotationSaved => 'Athugasemd vistuð';
  @override
  String get annotationOpenNote => 'Opna glósu';
  @override
  String get annotationFailed => 'Ekki tókst að vista athugasemdina';

  @override
  String get bookmarks => 'Bókamerki';

  @override
  String get bookmark => 'Bókamerki';

  @override
  String get bookmarkAdd => 'Setja bókamerki hér';

  @override
  String get bookmarkRemove => 'Fjarlægja bókamerki';

  @override
  String get bookmarkRemoved => 'Bókamerki fjarlægt';

  @override
  String get bookmarkFailed => 'Ekki tókst að vista bókamerkið';

  @override
  String get bookmarkNeedsLibrary =>
      'Bættu þessu við safnið til að geyma bókamerki.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Lesa í huliðsstillingu';

  @override
  String get incognitoStop => 'Slökkva á huliðsstillingu';

  @override
  String get incognitoOn =>
      'Huliðsstilling: staðurinn í lestrinum er ekki vistaður';

  @override
  String get incognitoTurnOff => 'Slökkva';

  @override
  String get incognitoAsk =>
      'Fara aftur á vistaða staðinn eða halda áfram héðan? Ef þú heldur áfram '
      'verður þetta vistaði staðurinn.';

  @override
  String get incognitoGoBack => 'Fara aftur á vistaða staðinn';

  @override
  String get incognitoGoOn => 'Halda áfram héðan';

  @override
  String get bookmarksFilter => 'Sía bókamerki';

  @override
  String get bookmarksEmpty =>
      'Engin bókamerki enn. Bókamerkjahnappurinn geymir staðinn sem þú ert að '
      'lesa.';

  @override
  String get bookmarkRename => 'Endurnefna bókamerki';

  @override
  String get movedToTrash => 'Fært í korpu';
  @override
  String get movedMessage => 'Fært';
  @override
  String treeMarkedCount(int count) => 'Valið: $count';
  @override
  String get holidaysTitle => 'Hátíðir';
  @override
  String get holidaysShownTitle => 'Hátíðarskraut';
  @override
  String get holidaysShownSubtitle =>
      'Teikning á heimaskjánum á hátíðisdögum, aldrei í minnisblöðunum';
  @override
  String get holidaysMotionTitle => 'Hreyfing';
  @override
  String get holidaysMotionSubtitle =>
      'Einu sinni á dag, innan við þrjár sekúndur';
  @override
  String get holidaysDaysTitle => 'Dagar';
  @override
  String get holidaysDaysSubtitle =>
      'Í byrjun þeir sem tilheyra tungumálinu þínu, veldu einn í einu';
  @override
  String holidaysDaysValue(int on, int all) => '$on af $all';
  @override
  String get holidaysForEveryone => 'Fyrir alla';
  @override
  String get holidaysForLanguage => 'Fyrir tungumálið þitt';
  @override
  String get holidaysOthers => 'Aðrir';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Áramót',
    Holiday.valentine => 'Valentínusardagur',
    Holiday.easter => 'Páskar',
    Holiday.bookDay => 'Dagur bókarinnar',
    Holiday.halloween => 'Hrekkjavaka',
    Holiday.christmas => 'Jól',
    Holiday.epiphany => 'Þrettándinn',
    Holiday.lunarNewYear => 'Tunglnýár',
    Holiday.carnival => 'Kjötkveðjuhátíð',
    Holiday.firstMarch => 'Fyrsti mars (Mărțișor)',
    Holiday.midsummer => 'Jónsmessa',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Nikulásarmessa',
  };
  @override
  String get treeBoxesTitle => 'Gátreitir alltaf sýnilegir';
  @override
  String get treeBoxesSubtitle =>
      'Gátreitur í enda hverrar línu í skráalistanum merkir hana með smelli; '
      'að opna minnismiða heldur merkjunum. Aðeins í tölvu.';
  @override
  String get selectRowAction => 'Velja';
  @override
  String get selectAllInFolderAction => 'Velja allar skrár í möppunni';
  @override
  String get deselectInFolderAction => 'Afvelja skrárnar í möppunni';
  @override
  String get selectionCloseTooltip => 'Afvelja allt';
  @override
  String get deletedMessage => 'Eytt';
  @override
  String deleteForeverConfirm(String name) => '$name verður varanlega eytt';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Eyða líka tengdri athugasemd'
      : 'Eyða líka $count tengdum athugasemdum';

  @override
  String get deleteFileOnly => 'Eyða aðeins skránni';
  @override
  String get chooseDestination => 'Velja áfangastað';
  @override
  String get libraryRoot => 'Rót bókasafns';
  @override
  String moveTitle(String name) => 'Færa $name';
  @override
  String headingLevelLabel(int level) => 'Titilstig $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Ekkert hraðminnisblað enn. Veldu fast minnisblað eða búðu '
      'til nýtt — hraðminnisblaðið opnast hér.';
  @override
  String get quickNoteChooseAction => 'Velja minnisblað…';
  @override
  String get quickNoteCreateAction => 'Búa til nýtt minnisblað…';
  @override
  String get quickNoteNewTitle => 'Nýtt hraðminnisblað';
  @override
  String get quickNotePickerTitle => 'Velja hraðminnisblað';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Ný mappa';
  @override
  String get folderPickerEmpty => 'Engar mappar enn';
  @override
  String get folderPickerFilter => 'Sía möppur';
  @override
  String get listFolderTitle => 'Mappa lista';
  @override
  String get attachmentsFolderTitle => 'Mappa fyrir viðhengi';

  // Trash (M1).
  @override
  String get trashEmpty => 'Korpan er tóm';
  @override
  String get trashFilterHint => 'Sía eftir nafni';
  @override
  String get trashNoMatches => 'Engar niðurstöður';
  @override
  String get trashEmptyAction => 'Hæla korpu';
  @override
  String get trashEmptyConfirm =>
      'Þetta eyðir varanlega öllu því sem er í korpumappanum, innifalið '
      'hluti sem Niman ekki setti þar.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name verður varanlega eytt (án endurheimta)';
  @override
  String get trashDeletePermanently => 'Eyða varanlega';
  @override
  String get trashActionFailed =>
      'Ekki tókst að endurheimta eða eyða minnisblaðinu';
  @override
  String get trashEmptyFailed => 'Ekki tókst að tæma korpuna';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Opnaðu möppu með Markdown-minnisblöðum sem bókasafnið þitt';
  @override
  String get openLibraryExisting => 'Opna tilverandi';
  @override
  String get openLibraryCreate => 'Búa til nýtt';
  @override
  String get openLibraryCreateTitle => 'Búa til nýtt bókasafn';
  @override
  String get openLibraryFolderName => 'Nafn mappa';
  @override
  String get openLibraryChooseFolder => 'Velja mappa bókasafns';
  @override
  String get openLibraryNoneInDocuments =>
      'Ekkert safn hér enn: búðu eitt til.';
  @override
  String get openLibraryChooseParent =>
      'Velja mappa þar sem bókasafnið á að búa til';
  @override
  String get openLibraryUnsupported =>
      'Þessi mappa er ekki stuðlað. Veldu mappu í vistun ritara.';
  @override
  String get indexingTitle => 'Skráning…';
  @override
  String get indexingPartial =>
      'Skráning stendur enn yfir: niðurstöður geta verið ófullkomnar.';
  @override
  String indexingCount(int done, int total) => '$done af $total minnisblöðum';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Bókasöfn þín';
  @override
  String get libraryUnreachable => 'Ónálganlegt';
  @override
  String get libraryOpenedToday => 'Opnað í dag';
  @override
  String get libraryOpenedYesterday => 'Opnað í gær';
  @override
  String libraryOpenedDaysAgo(int days) => 'Opnað $days daga síðar';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Opnað ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Opna nú';
  @override
  String get switchLibraryTitle => 'Skipta um bókasafn';
  @override
  String get libraryForget => 'Gleyma';
  @override
  String libraryForgetTitle(String name) => 'Gleyma „$name"?';
  @override
  String get libraryForgetExplained =>
      'Það hverfur af þessum lista. Mappan, minnisblöðin og stillingar '
      'bókasafnsins haldast óbreytt, og ef það er opnað aftur fer það '
      'aftur á listann.';

  @override
  String get libraryForgetOpenExplained =>
      'Þetta bókasafn er opið núna: það lokast fyrst og fer svo af '
      'listanum. Mappan, minnisblöðin og stillingar bókasafnsins í henni '
      'haldast óbreytt, og ef það er opnað aftur fer það aftur á listann.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Leyfa aðgang að skjölum';
  @override
  String get storageAccessNeeded =>
      'Niman getur ekki lesið minnisblöðin þín án „aðgangs að öllum '
      'skjölum". Leyfa til að opna bókasafn.';
  @override
  String get storageAccessExplained =>
      'Niman les minnisblöðin þín sem venjulegar skrár, svo Android '
      'verður að leyfa aðgang að öllum skjölum. Ekkert er haldið uppi, '
      'og aðeins mappa bókasafnsins sem þú velur er lesin.';
  @override
  String folderAccessDenied(Object error) =>
      'Kerfið gaf ekki aðgang að mappanum: $error';
  @override
  String folderPickFailed(Object error) => 'Gat ekki valið mappu: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Leið bókasafns';
  @override
  String get reindexTitle => 'Endurbygga vísu núna';
  @override
  String get reindexDone => 'Vísu endurbyggt';
  @override
  String get reindexFailed => 'Ekki tókst að lesa bókasafnið aftur';
  @override
  String get closeLibraryTitle => 'Loka bókasafni';
  @override
  String get exportLogTitle => 'Flytja út aflausningarskrá';
  @override
  String get exportLogSubtitle => 'Vista skráðar atburði í skjal sem þú velur';
  @override
  String get exportLogEmpty => 'Buffer aflausningarskrár er tómur';
  @override
  String get quickNoteUnset => 'Ekkert stillt enn';
  @override
  String exportLogDone(Object target) => 'Skrá flutt út í $target';
  @override
  String exportLogFailed(Object error) => 'Flutningur mistókst: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Ekki fannst nákvæmur heilar orð samanburður „$term"';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Skipti $occurrences birtum af „$term" í $notes minnisblöðum';
  @override
  String replaceSkipped(int skipped) => ' ($skipped opnum minnisblöðum sleppt)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Ekki nákvæmur heilar orð samanburður „$term"'
      '${only == null ? "ekki fannst" : "fannst í $only"}';
  @override
  String get replaceScopeWholeLibrary => 'allt bókasafnið';
  @override
  String replaceScopeNote(String note) => 'í $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'í 1 minnisblaði' : 'í $count minnisblöðum';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 minnisblað var ekki skrifað)'
      : ' ($count minnisblöð voru ekki skrifuð)';

  // About (issue #80).
  @override
  String get versionTitle => 'Útgáfa';
  @override
  String get changelogTitle => 'Breytingalogg';
  @override
  String get changelogEmpty => 'Engar færslur í breytingaloggunum';
  @override
  String get changelogProjectsNotice =>
      'Verkefni eru í mikilli þróun: virkni þeirra getur enn breyst í næstu '
      'uppfærslum.';

  @override
  String changelogWhatsNew(String version) => 'Nýtt í útgáfu $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Ferill';
  @override
  String get noteMenuTooltip => 'Aðgerðir minnisblaðs';
  @override
  String get historyCurrentVersion => 'Núverandi útgáfa';
  @override
  String get historyCurrentSubtitle => 'Minnisblaðið eins og það er núna';
  @override
  String get historyToday => 'Í dag';
  @override
  String get historyYesterday => 'Í gær';
  @override
  String get historyReasonSession => 'fyrir breytingar';
  @override
  String get historyReasonInterval => 'við breytingar';
  @override
  String get historyReasonRestore => 'fyrir endurheimt';
  @override
  String get historyReasonSync => 'fyrir samstillingu';
  @override
  String get historyReasonReplace => 'fyrir útskiptingu';
  @override
  String get historyReasonExternal => 'breytt utan Niman';
  @override
  String get historyReasonUnknown => 'fundin aftur';
  @override
  String get historySyncBase => 'samstillingargrunnur';
  @override
  String get historyEmpty =>
      'Engar útgáfur enn. Niman geymir eina þegar þú byrjar að breyta '
      'minnisblaði, síðan í mesta lagi eina á nokkurra mínútna fresti meðan '
      'þú skrifar.';
  @override
  String historyKept(int kept, int limit) => 'Geymdar útgáfur: $kept af $limit';
  @override
  String get historyBaseKept =>
      'Samstillingargrunnurinn er geymdur umfram hámarkið.';
  @override
  String get historyOff =>
      'Ferill er óvirkur fyrir þetta bókasafn (Stillingar, Korpur og tímará).';
  @override
  String get historyKeepAction => 'Geyma þessa útgáfu…';
  @override
  String get historyKeepTitle => 'Geyma útgáfuna sem';
  @override
  String historyKeptDone(String name) => 'Geymt sem "$name"';
  @override
  String get historyReasonKept => 'geymt handvirkt';
  @override
  String get historyKeptRelease => 'Hætta að geyma';
  @override
  String get historyCompareTooltip => 'Bera saman tvær útgáfur';
  @override
  String get historyCompareAction => 'Bera saman';
  @override
  String get historyComparePick => 'Veldu tvær útgáfur til samanburðar';
  @override
  String get historyCompareVersionsSubtitle =>
      'Hvað breyttist frá eldri útgáfu til þeirrar nýrri';
  @override
  String get historyLoadFailed => 'Gat ekki lesið ferilinn';
  @override
  String get historyCompareSubtitle => 'Borin saman við núverandi útgáfu';
  @override
  String get historyTabChanges => 'Breytingar';
  @override
  String get historyTabVersion => 'Útgáfa';
  @override
  String get historyNoChanges => 'Sami texti og í núverandi útgáfu.';
  @override
  String get historyRestoreAction => 'Endurheimta þessa útgáfu';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Endurheimta útgáfuna frá $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Núverandi texti er fyrst vistaður í ferlinum, svo þú getur alltaf '
      'farið til baka.';
  @override
  String get historyRestoreConfirm => 'Endurheimta';
  @override
  String historyRestored(String when) => 'Útgáfan frá $when var endurheimt';
  @override
  String get historyRestoreFailed => 'Gat ekki endurheimt útgáfuna';
  @override
  String get actionUndo => 'Afturkalla';
  @override
  String diffLineRange(int start, int end) => 'Línur $start–$end';
  @override
  String diffLineSingle(int line) => 'Lína $line';
  @override
  String diffUnchanged(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count óbreytt lína'
      : '$count óbreyttar línur';
  @override
  String get historyTakeHunk => 'Endurheimta hér';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Endurheimta 1 breytingu' : 'Endurheimta $count breytingar';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Valdar breytingar fara aftur í texta þessarar útgáfu. Minnispunkturinn '
      'eins og hann er núna er fyrst geymdur sem útgáfa, svo þú getur '
      'afturkallað þetta.';
  @override
  String get historyNoteChangedReloaded =>
      'Minnispunkturinn breyttist á meðan þú varst hér — samanburðurinn hefur '
      'verið uppfærður.';
  @override
  String get historyVersionsTitle => 'Fjöldi geymdra útgáfna';
  @override
  String get historyVersionsSubtitle => 'Fyrir hvern minnismiða';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Engar' : '$count';
  @override
  String get historyIntervalTitle => 'Minnsta bil milli útgáfna';
  @override
  String get historyIntervalSubtitle =>
      'Meðan þú skrifar; alltaf er ein geymd þegar byrjað er að breyta '
      'minnisblaði';
  @override
  String get historyIntervalOff => 'Engar útgáfur eru geymdar';
  @override
  String historyIntervalValue(int minutes) => '$minutes mín';
  @override
  String get settingsSectionTranscription => 'Umritun';
  @override
  String get transcriptionModelTitle => 'Líkan';
  @override
  String get transcriptionModelNone => 'Ekkert';
  @override
  String get transcriptionLanguageTitle => 'Tungumál';
  @override
  String get transcriptionLanguageSubtitle =>
      'Tungumálið sem er talað í upptökunum þínum. Nákvæmara er að velja það '
      'en að láta greina það.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Eins og forritið ($language)';
  @override
  String get transcriptionLanguageDetect => 'Greina sjálfkrafa';
  @override
  String get transcriptionModelsTitle => 'Umritunarlíkön';
  @override
  String transcriptionModelsUsed(String size) => '$size í notkun';
  @override
  String get transcriptionModelsInstalled => 'Sótt';
  @override
  String get transcriptionModelsDownloading => 'Í niðurhali';
  @override
  String get transcriptionModelsAvailable => 'Í boði';
  @override
  String get transcriptionModelsFooter =>
      'Líkönin eru geymd í geymslu forritsins á þessu tæki. Þau eru hvorki '
      'afrituð í safnið né samstillt.';
  @override
  String get transcriptionModelDefault => 'Sjálfgefið';
  @override
  String get transcriptionModelSlow => 'Hægt';
  @override
  String get transcriptionModelHintTiny => 'Hraðast, minnst nákvæmt';
  @override
  String get transcriptionModelHintBase => 'Gott jafnvægi hraða og nákvæmni';
  @override
  String get transcriptionModelHintSmall => 'Nákvæmara, um 3× hægara';
  @override
  String get transcriptionModelHintMedium => 'Mjög nákvæmt, hægt í síma';
  @override
  String get transcriptionModelHintLarge => 'Nákvæmast, þarf mikið minni';
  @override
  String transcriptionModelDeleteTitle(String model) => 'Eyða líkaninu $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Þetta losar $size. Þú getur sótt líkanið aftur seinna.';
  @override
  String get downloadFailed =>
      'Niðurhal mistókst. Athugaðu tenginguna og reyndu aftur.';
  @override
  String get actionRetry => 'Reyna aftur';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Tengingin rofnaði, reynt aftur…';
  @override
  String downloadPaused(String progress) => 'Í bið við $progress';
  @override
  String get actionResume => 'Halda áfram';
  @override
  String get audioTranscribe => 'Umrita';
  @override
  String get audioTrim => 'Stytta';
  @override
  String get audioTrimWavOnly => 'Aðeins er hægt að stytta WAV-bútar';
  @override
  String get audioTrimFailed => 'Ekki tókst að stytta bútinn.';
  @override
  String get audioTrimReplaced => 'Skipt út. Gamli búturinn er í ruslinu.';
  @override
  String get audioTranscriptNote => 'Vista afritið sem glósu';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name er þegar til. Skipta henni út?';
  @override
  String get audioTranscriptNoteFailed => 'Ekki tókst að vista glósuna.';
  @override
  String get audioTranscribeUnsupported => 'Aðeins WAV-upptökur á þessu tæki';
  @override
  String get transcriptionQueued => 'Í biðröð';
  @override
  String get transcriptionPreparing => 'Undirbý hljóðið…';
  @override
  String transcriptionRunning(int percent) => 'Umritar… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Sæki $model · $percent%';
  @override
  String get transcriptionSaved => 'Umrituninni var bætt við lýsinguna';
  @override
  String get transcriptionNoSpeech => 'Ekkert tal greindist í þessari upptöku';
  @override
  String get transcriptionFailed => 'Umritun mistókst';
  @override
  String get transcriptionPickModelTitle => 'Veldu líkan';
  @override
  String get transcriptionPickModelBody =>
      'Umritunin fer fram á þessu tæki og upptakan er aldrei send. Líkanið er '
      'sótt einu sinni.';
  @override
  String get transcriptionPickModelAction => 'Sækja og umrita';
  @override
  String get transcriptionModelRecommended => 'Mælt með';
  @override
  String get transcriptionExistingTitle => 'Þessi upptaka er þegar með lýsingu';
  @override
  String get transcriptionExistingBody =>
      'Skipta henni út fyrir umritunina eða bæta umrituninni fyrir neðan?';
  @override
  String get transcriptionAppend => 'Bæta við fyrir neðan';
  @override
  String get transcriptionReplace => 'Skipta út';
  @override
  String get settingsSectionSync => 'Samstilling';
  @override
  String get syncNotConfigured => 'Ekki sett upp fyrir þetta bókasafn';
  @override
  String get syncNeverSynced => 'Aldrei samstillt';
  @override
  String syncLastSynced(String when) => 'Samstillt: $when';
  @override
  String get syncRunning => 'Samstillir…';
  @override
  String syncScreenSubtitle(String library) => 'Bókasafn $library';
  @override
  String get syncUrlLabel => 'Slóð möppu';
  @override
  String get syncUrlRequired => 'Sláðu inn vistfang þjónsins';
  @override
  String get syncUrlHint =>
      'Mappan verður að vera til. Afritaðu slóðina eins og '
      'netþjónninn sýnir hana.';
  @override
  String get syncBackendWebdav => 'WebDAV-þjónn';
  @override
  String get syncBackendFolder => 'Staðbundin mappa';
  @override
  String get syncFolderLabel => 'Mappa';
  @override
  String get syncFolderChoose => 'Veldu möppu…';
  @override
  String get syncFolderHint =>
      'Mappa á þessu tæki sem annað tól heldur samstilltri — Syncthing, '
      'Dropbox, OneDrive, Google Drive. Safnið er samstillt við hana eins og '
      'við þjón.';
  @override
  String get syncFolderRequired => 'Veldu fyrst möppu';
  @override
  String get syncHttpWarning =>
      'Ódulkóðuð tenging: í lagi um VPN eða á staðarnetinu þínu.';
  @override
  String get syncUserLabel => 'Notandi';
  @override
  String get syncUserHint =>
      'Skildu eftir autt ef netþjónninn biður ekki um auðkenni.';
  @override
  String get syncPasswordLabel => 'Lykilorð';
  @override
  String get syncPasswordHint =>
      'Geymt í lyklakippu þessa tækis, aldrei í skjölum '
      'bókasafnsins.';
  @override
  String get syncPasswordKeepHint =>
      'Skildu eftir autt til að halda vistaða lykilorðinu.';
  @override
  String get syncShowPassword => 'Sýna lykilorð';
  @override
  String get syncHidePassword => 'Fela lykilorð';
  @override
  String get syncTestAction => 'Prófa tengingu';
  @override
  String get syncTesting => 'Prófar…';
  @override
  String get syncRetargetWarning =>
      'Með nýrri slóð eða notanda byrjar næsta samstilling upp á '
      'nýtt sem fyrsta samstilling.';
  @override
  String get syncTestOk => 'Tengingin virkar';
  @override
  String get syncModeFull => 'Fullur hamur';
  @override
  String get syncModeCompatible => 'Samhæfður hamur';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lestur, skrif og eyðing';
  @override
  String get syncCapEtags => 'Fingraför skjala (ETag)';
  @override
  String get syncCapNoEtags => 'Engin fingraför skjala (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Ber saman stærð og dagsetningu; sækir aftur ef vafi '
      'leikur á';
  @override
  String get syncCapGuarded => 'Varin skrif';
  @override
  String get syncCapUnguarded => 'Óvarin skrif';
  @override
  String get syncCapUnguardedDetail =>
      'Athugar skjalið á netþjóninum rétt áður en skrifað er';
  @override
  String get syncCapMove => 'Endurnefnir án þess að hlaða upp aftur';
  @override
  String get syncCapNoMove => 'Engin endurnefning á netþjóninum';
  @override
  String get syncCapNoMoveDetail =>
      'Endurnefning verður að eyðingu og nýrri upphleðslu';
  @override
  String get syncCompatibleNote =>
      'Í samhæfðum ham virkar samstilling eins, bara með nokkrum '
      'fleiri beiðnum.';
  @override
  String get syncTestInvalidUrl => 'Ógild slóð';
  @override
  String get syncTestInvalidUrlHint =>
      'Sláðu inn http:// eða https:// slóð, án notanda eða '
      'lykilorðs í henni.';
  @override
  String get syncTestOffline => 'Ekki næst í netþjóninn';
  @override
  String get syncTestOfflineHint =>
      'Er kveikt á VPN? 10.x eða 192.168.x slóð virkar aðeins á '
      'sama neti.';
  @override
  String get syncTestAuth => 'Notanda eða lykilorði hafnað';
  @override
  String get syncTestAuthHint => 'Athugaðu þau og prófaðu aftur.';
  @override
  String get syncTestNotFound => 'Mappan er ekki til';
  @override
  String get syncTestNotFoundHint =>
      'Búðu hana til á netþjóninum eða lagaðu slóðina.';
  @override
  String get syncTestUnsupported => 'Ekki WebDAV-mappa';
  @override
  String get syncTestUnsupportedHint =>
      'Netþjónninn svarar, en ekki sem WebDAV.';
  @override
  String get syncTestFailed => 'Prófunin tókst ekki';
  @override
  String get syncSaveFailed =>
      'Stillingar voru ekki vistaðar: ekki tókst að geyma lykilorðið hér.';
  @override
  String get syncTestCertificate => 'Vottorðinu er ekki treyst';
  @override
  String get syncTestCertificateHint =>
      'Ekki er hægt að staðfesta vottorðið. Treystu því aðeins ef fingrafar '
      'þess passar við það sem þjónninn sýnir.';
  @override
  String get syncCertTrustTitle => 'Treysta þessu vottorði?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Ekki er hægt að staðfesta vottorðið fyrir $host.\n\nSHA-256 '
      'fingrafar:\n$fingerprint\n\nTreystu því aðeins ef þetta er '
      'vottorðið sem þú býst við. Niman samþykkir aðeins þetta eina '
      'vottorð fyrir þennan áfangastað og ekkert annað.';
  @override
  String get syncCertTrustAction => 'Treysta þessu vottorði';
  @override
  String get syncCertTrustedTitle => 'Vottorð treyst';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Gleyma þessu vottorði?';
  @override
  String get syncCertForgetBody =>
      'Þessi áfangastaður er prófaður aftur gegn vottorðasafni tækisins og '
      'sjálfundirritað vottorð þarf að staðfesta einu sinni enn. Ekkert '
      'annað breytist.';
  @override
  String get syncCertForgetAction => 'Gleyma';
  @override
  String get syncNowAction => 'Samstilla núna';
  @override
  String get syncSectionServer => 'Netþjónn';
  @override
  String get syncServerRow => 'Slóð, notandi og lykilorð';
  @override
  String get syncRetestTitle => 'Prófa netþjóninn aftur';
  @override
  String syncProbedAgo(String when) => 'Síðasta prófun: $when';
  @override
  String get syncDisconnectTitle => 'Aftengja þetta bókasafn';
  @override
  String get syncDisconnectSubtitle =>
      'Skjölin verða áfram hér og á netþjóninum';
  @override
  String get syncDisconnectConfirmTitle => 'Aftengja samstillingu?';
  @override
  String get syncDisconnectConfirmBody =>
      'Þetta bókasafn hættir að samstillast á þessu tæki. Engu '
      'skjali er eytt, hvorki hér né á netþjóninum. Ef þú tengir '
      'það aftur byrjar fyrsta samstillingin upp á nýtt.';
  @override
  String get syncDisconnectConfirm => 'Aftengja';
  @override
  String get syncFirstTitle => 'Fyrsta samstilling';
  @override
  String get syncFirstIntro =>
      'Ég bar bókasafnið saman við möppuna á netþjóninum:';
  @override
  String get syncFirstUpload => 'Til að hlaða upp';
  @override
  String get syncFirstDownload => 'Til að sækja';
  @override
  String get syncFirstBoth => 'Á báðum stöðum';
  @override
  String get syncFirstBothHint =>
      'Eins: enginn flutningur. Ólík: þarf að leysa';
  @override
  String get syncFirstNoDelete =>
      'Fyrsta samstillingin eyðir engu, hvorki hér né á '
      'netþjóninum.';
  @override
  String get syncStartAction => 'Byrja';
  @override
  String syncMassTrashTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Færa $count skjal í korpu?'
      : 'Færa $count skjöl í korpu?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Á netþjóninum vantar $count af $total samstilltum '
      'skjölum. Það þýðir yfirleitt ranga slóð, NAS-disk sem er '
      'ekki tengdur eða möppu sem var tæmd fyrir mistök.';
  @override
  String get syncMassTrashHint =>
      'Ef þú eyddir þeim í alvöru á öðru tæki skaltu staðfesta: '
      'hér fara þau í korpu.';
  @override
  String get syncMassTrashConfirm => 'Færa í korpu';
  @override
  String syncMassDeleteTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Eyða $count skjali af netþjóninum?'
      : 'Eyða $count skjölum af netþjóninum?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Hér vantar $count af $total samstilltum skjölum. Ef þú '
      'eyddir þeim ekki skaltu hætta við og athuga möppu '
      'bókasafnsins.';
  @override
  String get syncMassDeleteConfirm => 'Eyða af netþjóni';
  @override
  String get syncStageConnecting => 'Tengist netþjóninum…';
  @override
  String get syncStageComparing => 'Ber saman við netþjóninn…';
  @override
  String syncStageApplying(int done, int total) =>
      'Samstillir · $done af $total';
  @override
  String get syncStatusWarnings => 'Samstillt með viðvörunum';
  @override
  String syncConflictsHeader(int count) =>
      'Breytt hér og á netþjóninum · $count';
  @override
  String get syncConflictHint => 'Hvorug útgáfan var snert';
  @override
  String get syncResolveAction => 'Leysa';
  @override
  String syncFailuresHeader(int count) => 'Ekki samstillt · $count';
  @override
  String get syncFailuresHint => 'Reynt aftur við næstu samstillingu';
  @override
  String get syncAbortAuth => 'Netþjónninn hafnaði lykilorðinu';
  @override
  String get syncAbortMissingPassword => 'Ekkert lykilorð vistað';
  @override
  String get syncAbortOffline => 'Ekki næst í netþjóninn';
  @override
  String get syncAbortRemoteMissing => 'Mappan á netþjóninum er horfin';
  @override
  String get syncAbortUnsupported =>
      'Netþjónninn virkar ekki lengur sem WebDAV';
  @override
  String get syncAbortFailed => 'Samstillingin tókst ekki';
  @override
  String get syncAbortNotConfirmed => 'Hætt við samstillingu';
  @override
  String get syncAbortNothingTouched =>
      'Ekkert skjal var snert. Breytingarnar þínar verða áfram '
      'hér fram að næstu vel heppnuðu samstillingu.';
  @override
  String syncLastSuccess(String when) =>
      'Síðasta vel heppnaða samstilling: $when';
  @override
  String get syncNoSuccessYet => 'Engin vel heppnuð samstilling enn';
  @override
  String get syncUpdatePasswordAction => 'Uppfæra lykilorð';
  @override
  String get syncRetryAction => 'Reyna aftur';
  @override
  String get syncOpenSettingsAction => 'Stillingar';
  @override
  String syncTrashedSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Samstillt · $count skjal sem var eytt annars staðar er í '
            'korpunni'
      : 'Samstillt · $count skjöl sem var eytt annars staðar eru í '
            'korpunni';
  @override
  String syncConflictsSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Samstillt · $count óleystur árekstur'
      : 'Samstillt · $count óleystir árekstrar';
  @override
  String get syncShowAction => 'Sýna';
  @override
  String get syncConflictTitle => 'Leysa árekstur';
  @override
  String get syncConflictBinary =>
      'Ekki textaskjal: veldu hvaða afrit á að halda.';
  @override
  String get syncConflictKeepNote =>
      'Afritið sem þú heldur ekki verður áfram í ferlinum.';
  @override
  String get syncKeepLocal => 'Halda útgáfu þessa tækis';
  @override
  String get syncKeepRemote => 'Halda útgáfu netþjónsins';
  @override
  String get syncConflictLoadFailed => 'Gat ekki lesið báðar útgáfurnar';
  @override
  String get syncResolveFailed => 'Gat ekki leyst áreksturinn';
  @override
  String get syncResolved => 'Árekstur leystur';
  @override
  String get syncConflictMoved =>
      'Önnur útgáfan breyttist á meðan: árekstrurinn var lesinn aftur, veldu '
      'aftur.';
  @override
  String get syncSectionWhen => 'Hvenær á að samstilla';
  @override
  String get syncAutoTitle => 'Sjálfvirkt';
  @override
  String get syncAutoSubtitle =>
      'Eftir breytingar, við opnun og með reglulegu millibili';
  @override
  String get syncIntervalTitle => 'Tíðni athugana á netþjóni';
  @override
  String get syncIntervalSubtitle => 'Aðeins meðan forritið er opið';
  @override
  String get syncIntervalDialogBody =>
      'Til að sjá breytingar sem gerðar eru í öðrum tækjum meðan forritið er '
      'opið. Með „Aldrei“ aðeins eftir breytingar og við opnun.';
  @override
  String syncIntervalMinutes(int count) =>
      count % 10 == 1 && count % 100 != 11 ? '$count mínúta' : '$count mínútur';
  @override
  String get syncIntervalNever => 'Aldrei';
  @override
  String get syncWifiOnlyTitle => 'Aðeins á Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Á farsímagögnum er aðeins samstillt handvirkt';
  @override
  String syncPendingChanges(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count breyting bíður'
      : '$count breytingar bíða';
  @override
  String syncRetryIn(String wait) => 'reynt aftur eftir $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes mín';
  @override
  String get syncWaitingForWifi => 'Bíður eftir Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Bíður eftir tengingu';
  @override
  String get syncMobileDataHint => '„Samstilla núna“ notar samt farsímagögn.';
  @override
  String get syncQueueKeptHint =>
      'Breytingarnar verða áfram hér, jafnvel þótt þú lokir forritinu, og '
      'fara sjálfkrafa af stað þegar netþjónninn svarar.';
  @override
  String get syncAutoPaused => 'Sjálfvirk samstilling í bið';
  @override
  String get syncPausedAuthHint =>
      'Hún heldur áfram þegar þú uppfærir lykilorðið eða samstillir '
      'handvirkt.';
  @override
  String get syncPausedServerHint =>
      'Hún heldur áfram þegar þú lagfærir slóðina eða samstillir handvirkt.';
  @override
  String get syncPausedConfirmHint =>
      '„Samstilla núna“ sýnir hvað yrði fjarlægt og spyr fyrst.';
  @override
  String get syncNeedsConfirmation => 'Bíður eftir staðfestingu þinni';
  @override
  String get syncMergeIntro =>
      'Breytingar sem skarast ekki eru þegar sameinaðar; veldu hverju á að '
      'halda þar sem þær skarast.';
  @override
  String get syncMergeClean =>
      'Útgáfurnar tvær sameinast af sjálfu sér: ekkert skarast.';
  @override
  String get syncMergeNoBase =>
      'Engin sameiginleg útgáfa til að sameina út frá: þú velur alls staðar '
      'þar sem afritin tvö eru ólík.';
  @override
  String syncMergeOverlap(int index, int total) => 'Skörun $index af $total';
  @override
  String get syncMergeFromLocal => 'Úr þessu tæki';
  @override
  String get syncMergeFromRemote => 'Frá netþjóninum';
  @override
  String get syncMergeRemovedLines => 'Línur fjarlægðar';
  @override
  String get syncMergeAbsentLines => 'Ekki í þessu afriti';
  @override
  String get syncMergeKeepLocal => 'Mínar';
  @override
  String get syncMergeKeepRemote => 'Netþjónsins';
  @override
  String get syncMergeKeepBoth => 'Báðar';
  @override
  String get syncMergeSave => 'Vista sameininguna';
  @override
  String get syncMergeKeepWhole => 'Eða halda einu heilu eintaki';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Sleppa';
  @override
  String get welcomeNext => 'Næsta';
  @override
  String get welcomeBack => 'Til baka';
  @override
  String get welcomeStart => 'Byrja að skrifa';
  @override
  String get welcomeClose => 'Loka';
  @override
  String get welcomeNotesTitle => 'Minnisblöðin þín eru skrár';
  @override
  String get welcomeNotesBody =>
      'Eitt minnisblað er ein .md-skrá, í möppum sem þú velur. Enginn '
      'aðgangur og ekkert okkar snið: þau eru þín líka án Niman og '
      'samstillast við þinn eigin netþjón.';
  @override
  String get welcomeModesTitle => 'Skrifaðu eins og þú vilt';
  @override
  String get welcomeModesBody =>
      'Sjáðu minnisblaðið sniðið á meðan þú skrifar, eða skrifaðu '
      'Markdown þess. Með [[ tengirðu annað minnisblað; formúlur og '
      'skýringarmyndir teiknast sjálfar.';
  @override
  String get welcomeKindsTitle => 'Minnisblað getur verið meira';
  @override
  String get welcomeKindsBody =>
      'Innkaupalisti, tafla, stokkur af minniskortum, kynning. Aðeins '
      'sýnin breytist: skráin er áfram minnisblað.';
  @override
  String get welcomeWorkTitle => 'Taktu þér stórt verk fyrir hendur';
  @override
  String get welcomeWorkBody =>
      'Verkefni heldur saman skáldsögu, námskeiði, lokaritgerð eða '
      'hugbúnaði. Á töflu raðarðu minnisblöðum og myndum og tengir þau '
      'með örvum.';
  @override
  String get welcomeReadTitle => 'Lestu og lærðu';
  @override
  String get welcomeReadBody =>
      'PDF-skjöl, bækur og myndasögur opnast þar sem þú hættir. Það sem '
      'þú yfirstrikar fer í minnisblað og getur orðið að minniskortum.';
  @override
  String get welcomeDaysTitle => 'Hafðu yfirsýn yfir dagana';
  @override
  String get welcomeDaysBody =>
      'Verkefni með skiladögum og áminningum, minnisblað á dag í '
      'dagbókinni, viðburðir í dagatalinu. Heim safnar því sem þú þarft '
      'í dag.';
  @override
  String get welcomeQuestionTitle => 'Hefurðu skrifað Markdown áður?';
  @override
  String get welcomeQuestionNote =>
      'Þetta ræður aðeins hvernig forritið ræsist. Þú getur kveikt '
      'eða slökkt á hvaða ritli sem er í Stillingar → Ritill hvenær '
      'sem er.';
  @override
  String get welcomeAnswerNone => 'Aldrei';
  @override
  String get welcomeAnswerNoneHint =>
      'Ritillinn í beinni, og Markdown-uppruninn er ekki boðinn '
      'fyrr en þú kveikir á honum.';
  @override
  String get welcomeAnswerSome => 'Smá';
  @override
  String get welcomeAnswerSomeHint =>
      'Ritillinn í beinni opnar minnisblöð; Markdown-uppruninn er '
      'einn rofi í burtu.';
  @override
  String get welcomeAnswerFluent => 'Alltaf';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown-uppruninn, eins og forritið kemur.';
  @override
  String get welcomeTourOffer => 'Sýndu mér forritið';
  @override
  String get welcomeTourOfferNote =>
      'Skoðunarferðin byrjar þegar fyrsta bókasafnið þitt er opið, '
      'og bendir á alvöru stýringarnar.';
  @override
  String get welcomeDeckCommand => 'Hvað Niman kann';
  @override
  String get welcomeTourCommand => 'Farðu í skoðunarferð';
  @override
  String get tourDone => 'Búið';
  @override
  String get tourOfferTitle => 'Á ég að sýna þér?';
  @override
  String get tourOfferBody =>
      'Nokkur skref gegnum forritið, sem benda á alvöru '
      'stýringarnar. Þú getur stoppað á hvaða skrefi sem er og '
      'haldið áfram síðar frá skipanapallettinni.';
  @override
  String get tourOfferYes => 'Sýndu mér';
  @override
  String get tourOfferNo => 'Ekki núna';
  @override
  String get tourTreeTitle => 'Bókasafnið þitt';
  @override
  String get tourTreeBody =>
      'Þetta er mappan sem þú valdir, mappa fyrir möppu. Allt sem '
      'þú gerir við skrá utan Nimans birtist hér um leið og hún '
      'kemur.';
  @override
  String get tourCreateTitle => 'Búðu til minnisblað';
  @override
  String get tourCreateBody =>
      'Minnispunktar, listar, raddminnisblöð, sniðmát, möppur og '
      'hraðminnisblaðið byrja öll hér.';
  @override
  String get tourNoteTitle => 'Eitt minnisblað í einu';
  @override
  String get tourNoteBody =>
      'Minnisblaðið á skjánum; þau sem þú opnaðir eru áfram í '
      'flipum fyrir ofan, og annar gluggi getur opnast við hliðina '
      'á breiðum glugga.';
  @override
  String get tourModesTitle => 'Þrjár leiðir til að skrifa';
  @override
  String get tourModesBody =>
      'Skrifaðu Markdown-upprunann, skrifaðu hann eins og hann '
      'lesst, eða lestu hann — þessi rofi er eftir minnisblaði, og '
      'stilling bókasafnsins ræður hvað opnast.';
  @override
  String get tourToolbarTitle => 'Verkfærastikan';
  @override
  String get tourToolbarBody =>
      'Snið á línunni sem þú ert í, og sömu aðgerðir við hægri '
      'smelli. Hver smíð sem Niman les er á svindlblaðinu.';
  @override
  String get tourCheatsheetTitle => 'Hver smíð, skrifuð við hliðina';
  @override
  String get tourCheatsheetBody =>
      'Þetta er svindlblaðið. Hvert dæmi er hægt að afrita, og '
      'Setja inn setur það í minnisblaðið sem þú hefur opið.';
  @override
  String get tourCheatsheetOpen => 'Opnaðu það';
  @override
  String get tourDockTitle => 'Uppbygging, merki, saga';
  @override
  String get tourDockBody =>
      'Uppbygging minnisblaðsins, merkin þess og fyrri útgáfur, við '
      'hliðina. Í símanum opnar valmynd minnisblaðsins sömu þrjú.';
  @override
  String get tourLibraryTitle => 'Bókasafnsvalmyndin';
  @override
  String get tourLibraryBody =>
      'Bókasafnið þitt er nefnt efst í stikunni. Valmynd þess opnar annað '
      'bókasafn, sýnir samstillinguna, flytur inn möppu og lokar þessu.';
  @override
  String get tourPlacesBody =>
      'Heim, Minnispunktar, Verkefni, Dagbók, Bækur, Nám, Verkefni og '
      'Tölfræði, hvert með sínu nafni. Hægrismellur á einn opnar valmynd '
      'hans: opna hann til hliðar við minnispunktana þína eða fela hann '
      'úr stikunni.';
  @override
  String get tourBarBody =>
      'Staðirnir fjórir sem þú notar mest; Stillingar → Leiðsögn velur '
      'þá. Hinir eru undir Meira.';
  @override
  String get tourColumnTitle => 'Dálkur fyrir hvern stað';
  @override
  String get tourColumnBody =>
      'Við hlið minnispunktanna hefur hver staður sinn eigin dálk: tréð í '
      'Minnispunktum, sýnin í Verkefnum, mánuður Dagbókar, hillur Bóka, '
      'bunkar Náms. Að ýta á staðinn sem þú ert á sýnir hann eða felur.';
  @override
  String get tourSearchBody =>
      'Minnispunktar, verkefni, skipanir og stillingar í einni leit: '
      'skrifaðu til að stökkva á eitt þeirra eða keyra það.';
  @override
  String get tourCreatePhoneBody =>
      'Plúsinn opnar blaðið Nýtt: minnispunkt, verkefni, viðburð, '
      'dagbókarfærslu dagsins og fleira. Haldið niðri gerir hann það sem '
      'staðurinn er til fyrir.';
  @override
  String get tourMoreBody =>
      'Staðirnir sem stikan sleppir, svo bókasafnið — skipta, '
      'samstilling, innflutningur, korpur — og Stillingar.';
  @override
  String get tourNotePhoneBody =>
      'Minnispunkturinn á skjánum. Minnispunktarnir sem þú opnaðir '
      'haldast opnir: talan í stikunni opnar listann.';
  @override
  String welcomePageOf(int page, int of) => '$page af $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Haka við innfellda reiti';
  @override
  String get cascadeChecklistSubtitle =>
      'Að haka við reit hakir líka við þá sem eru innfelldir undir. '
      'Að taka hakið af lætur þá standa.';
  @override
  String get linkPreviewTitle => 'Forskoðun tengla';
  @override
  String get linkPreviewSubtitle =>
      'Færðu músina yfir tengil í lestrarsýn, eða haltu Ctrl (⌘ á Mac) '
      'niðri yfir einum í ritlinum, til að sjá minnispunktinn sem hann '
      'vísar á á litlu korti. Á snertiskjá skaltu halda inni tengli í '
      'lestrarsýn.';
  @override
  String get linkPreviewOpen => 'Opna';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Endurbyggja vísi';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Áttir þú við $fix?';
  @override
  String get templateHintNoFix =>
      'Engin leiðrétting boðin — textinn stendur óbreyttur.';
  @override
  String get templateHintFixAction => 'Leiðrétta';
  @override
  String get templateHintDismissAction => 'Hafna';
  @override
  String templateProblems(int count) => count == 1
      ? '1 vandamál í þessari smíð'
      : '$count vandamál í þessari smíð';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Titlar í $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokkir í $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Titlar í öllu safninu';
  @override
  String get wikilinkBlocksEverywhere => 'Blokkir í öllu safninu';
  @override
  String wikilinkPlacesIn(String named) => 'Staðir í $named';
  @override
  String get wikilinkThisNote => 'þessi minnispunktur';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Enginn titill passar við „$query".';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Engin blokk passar við „$query".';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Enginn minnispunktur passar við „$query".';
  @override
  String wikilinkNoMatchFile(String query) => 'Engin skrá passar við „$query“.';
  @override
  String get wikilinkNoHeading =>
      'þessi minnispunktur hefur engan titil með þessu nafni';
  @override
  String get wikilinkNoBlock =>
      'þessi minnispunktur hefur enga blokk með þessu auðkenni';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'enginn minnispunktur í safninu hefur slíkan titil';
  @override
  String get wikilinkNoBlockAnywhere =>
      'enginn minnispunktur í safninu hefur blokk með þessu auðkenni';
  @override
  String get wikilinkNoNote => 'ekkert í safninu ber þetta nafn eða alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Síða er valin, ekki nefnd úr lista: skrifaðu númerið hennar.';
  @override
  String get wikilinkFooterMove => 'færa';
  @override
  String get wikilinkFooterOr => 'eða';
  @override
  String get wikilinkFooterInsert => 'setja inn';
  @override
  String get wikilinkFooterClose => 'loka';
  @override
  String get suggesterPageHint => 'skrifaðu tölu';
  @override
  String get suggesterChapterHint => 'nefndu skrá í bókinni';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'opnar slaufusvigar án loka: ekkert lokar þessum staðgengli';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tómur staðgengill: ekkert nafn milli sviga';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'óþekktur staðgengill „$name"';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name" án merkis: það spyr ekki um neitt og staðgengillinn stendur '
      'áfram';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name" án nafns: það telur ekki neitt og staðgengillinn stendur áfram';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name" tekur enga sía: bendillinn er ekki settur og staðgengillinn '
      'stendur áfram';
  @override
  String get templateProblemUnclosedQuote =>
      'ólokin gæsalappir í dagsetningarformi: allt á eftir er lesið sem '
      'venjulegur texti';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'óþekkt dagsetningartákn „$token"';
  @override
  String get templateProblemEmptyFilter => 'tóm sía: ekkert nafn á eftir „|"';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter" færir dagsetningu: aðeins $formats taka við færslu, og aðeins '
      'fyrir hverja aðra síu';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter" er ekki dagsetningarfærsla: færsla er tala og eining, eins og '
      '„+7d" eða „-1w"';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter" festist við $units, ekki „$unit"';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter" þarf tölu fyrir breiddina, og „$argument" er engin tala';
  @override
  String templateProblemUnknownFilter(String name) => 'óþekkt sía „$name"';
  @override
  String get diagramTitle => 'Skýringarmynd';

  @override
  String get fullScreen => 'Skjár í fullri stærð';
  @override
  String get commandInsertDiagram => 'Setja inn skýringarmynd…';

  @override
  String get toolbarDiagram => 'Skýringarmynd';

  @override
  String diagramAllKinds(int count) => 'Allar $count gerðirnar';

  @override
  String get diagramCommonKinds => 'Algengar gerðir';

  @override
  String diagramOpensBuilder(String kind) => '$kind, opnar smiðinn';

  @override
  String diagramInsertsStarter(String kind) => '$kind, setur inn sniðmát';

  @override
  String get diagramKindFlowchart => 'Flæðirit';

  @override
  String get diagramHintFlowchart => 'Skref og val';

  @override
  String get diagramKindSequence => 'Runurit';

  @override
  String get diagramHintSequence => 'Skilaboð í röð';

  @override
  String get diagramKindPie => 'Skífurit';

  @override
  String get diagramHintPie => 'Hlutar af heild';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Verkefni á dagsetningum';

  @override
  String get diagramKindMindMap => 'Hugarkort';

  @override
  String get diagramHintMindMap => 'Hugmyndir kringum rót';

  @override
  String get diagramKindTimeline => 'Tímalína';

  @override
  String get diagramHintTimeline => 'Atburðir í röð';

  @override
  String get diagramKindClass => 'Klasarit';

  @override
  String get diagramHintClass => 'Gerðir og tengsl';

  @override
  String get diagramKindState => 'Stöðurit';

  @override
  String get diagramHintState => 'Stöður og skipti';

  @override
  String get diagramKindEr => 'Einingatengslarit';

  @override
  String get diagramHintEr => 'Einingar og tengsl';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Fólk og kerfi';

  @override
  String get diagramKindRequirement => 'Kröfur';

  @override
  String get diagramHintRequirement => 'Þarfir og efndir';

  @override
  String get diagramKindJourney => 'Notendaferð';

  @override
  String get diagramHintJourney => 'Hvernig verk gekk';

  @override
  String get diagramKindGitGraph => 'Git-graf';

  @override
  String get diagramHintGitGraph => 'Greinar og commit';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Spjöld í dálkum';

  @override
  String get diagramKindQuadrant => 'Fjórðungsrit';

  @override
  String get diagramHintQuadrant => 'Punktar á tveimur ásum';

  @override
  String get diagramKindXyChart => 'XY-rit';

  @override
  String get diagramHintXyChart => 'Súlur og línur';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Flæði milli hnúta';

  @override
  String get diagramKindBlock => 'Kubbar';

  @override
  String get diagramHintBlock => 'Kubbar á rist';

  @override
  String get diagramKindPacket => 'Gagnapakki';

  @override
  String get diagramHintPacket => 'Reitir eftir bitum';

  @override
  String get diagramKindRadar => 'Ratsjárrit';

  @override
  String get diagramHintRadar => 'Ferlar yfir ása';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Tré sem fletir';

  @override
  String get diagramKindArchitecture => 'Arkitektúr';

  @override
  String get diagramHintArchitecture => 'Þjónustur og tengingar';

  @override
  String get commandExpandSelection => 'Víkka val';

  @override
  String get commandShrinkSelection => 'Þrengja val';

  @override
  String get commandGoToHeading => 'Fara í titil';

  @override
  String get commandGoToLine => 'Fara í línu';

  @override
  String get commandNextHeading => 'Næsti titill';

  @override
  String get commandPreviousHeading => 'Fyrri titill';

  @override
  String get commandToggleFold => 'Fella saman eða opna';

  @override
  String get commandFoldAll => 'Fella allt saman';

  @override
  String get commandUnfoldAll => 'Opna allt';

  @override
  String goToLineHint(int line, int lines) =>
      'Lína $line af $lines. Sláðu inn línunúmer, eða lína:dálkur.';

  @override
  String get commandInsertTemplate => 'Setja inn smíð';
  @override
  String get commandInsertColumns => 'Setja inn dálka';

  @override
  String get commandInsertEisenhower => 'Setja inn Eisenhower-fylki';

  @override
  String get eisenhowerMatrix => 'Eisenhower-fylki';

  @override
  String get commandInsertMindMap => 'Setja inn hugarkort';

  @override
  String get commandConvertListToMindMap => 'Breyta lista í hugarkort';
  @override
  String get commandMoveLineUp => 'Færa línu upp';
  @override
  String get commandMoveLineDown => 'Færa línu niður';
  @override
  String get commandDuplicateLineUp => 'Afrita línu upp';
  @override
  String get commandDuplicateLineDown => 'Afrita línu niður';
  @override
  String get commandDeleteLine => 'Eyða línu';
  @override
  String get commandInsertLineBelow => 'Setja inn línu fyrir neðan';
  @override
  String get commandInsertLineAbove => 'Setja inn línu fyrir ofan';
  @override
  String get commandSelectLine => 'Velja línu';

  @override
  String get commandFormatTable => 'Forsníða töflu';
  @override
  String get commandGoToMatchingBracket => 'Fara í samsvarandi sviga';
  @override
  String get commandToggleComment => 'Víxla athugasemd';
  @override
  String get commandJoinLines => 'Sameina línur';
  @override
  String get commandUpperCase => 'Breyta í há stafi';
  @override
  String get commandLowerCase => 'Breyta í lágstafi';
  @override
  String get commandTitleCase => 'Breyta í titilritun';
  @override
  String get commandSortLinesAscending => 'Raða línum í hækkandi röð';
  @override
  String get commandSortLinesDescending => 'Raða línum í lækkandi röð';
  @override
  String get toolMindMapSubtitle =>
      'Skiptir listanum við bendilinn út fyrir hugarkort';

  @override
  String get toolMindMapNeedsList => 'Bendillinn er ekki í lista';

  @override
  String get toolEisenhowerSubtitle => 'Net af áríðandi og mikilvægum verkum';

  @override
  String get eisenhowerUrgent => 'Áríðandi';

  @override
  String get eisenhowerNotUrgent => 'Ekki áríðandi';

  @override
  String get eisenhowerImportant => 'Mikilvægt';

  @override
  String get eisenhowerNotImportant => 'Ekki mikilvægt';

  @override
  String get toolNeedsEditor => 'Nótan er ekki opin í ritlinum';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Textagreining';

  @override
  String get ocrIntro =>
      'Les texta skannaðra PDF-skjala og mynda inn í minnispunkt '
      'við hliðina á þeim. Allt keyrir á þessu tæki: vélin og hvert '
      'tungumál er sótt einu sinni, þegar þess er fyrst þörf.';

  @override
  String get ocrEngineTitle => 'Vél';

  @override
  String get ocrEngineSystem => 'Kerfissafn';

  @override
  String get ocrEngineBundled => 'Innifalin í forritinu';

  @override
  String get ocrEngineUnavailable => 'Engin vél fyrir þetta tæki';

  @override
  String get ocrEngineDeleteTitle => 'Eyða vélinni?';

  @override
  String get ocrQualityTitle => 'Gæði';

  @override
  String get ocrQualityFast => 'Hröð';

  @override
  String get ocrQualityBest => 'Best';

  @override
  String get ocrQualityHint =>
      'Hröð: 1–4 MB á tungumál, snögg á hvaða tæki sem er. Best: '
      '10–15 MB á tungumál, betri á erfiðum skönnunum, tvisvar til '
      'þrisvar sinnum hægari. Hver gæði hafa sín eigin tungumál.';

  @override
  String get ocrLanguageTitle => 'Sjálfgefið tungumál';

  @override
  String get ocrAlsoTitle => 'Annað tungumál';

  @override
  String get ocrAlsoSubtitle => 'Fyrir síður þar sem tvö tungumál blandast';

  @override
  String get ocrAlsoNone => 'Ekkert';

  @override
  String ocrOnDevice(String size) => 'Á þessu tæki · $size';

  @override
  String get ocrOtherLanguages => 'Önnur tungumál';

  @override
  String ocrSearchLanguages(int count) => 'Leita í $count tungumálum';

  @override
  String get ocrLanguageDefault => 'Sjálfgefið';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Eyða $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Þetta losar $size. Skráin er sótt aftur þegar '
      'textagreiningin þarf á henni að halda.';

  @override
  String get ocrRecognizeAction => 'Greina texta';

  @override
  String get ocrPagesTitle => 'Síður';

  @override
  String ocrPagesAll(int count) => 'Allar $count';

  @override
  String ocrPagesThis(int page) => 'Þessi síða ($page)';

  @override
  String get ocrPagesFrom => 'Frá';

  @override
  String get ocrPagesTo => 'til';

  @override
  String get ocrSavedAs => 'Vistað sem';

  @override
  String get ocrSavedAsHint =>
      'Minnispunktur við hlið skrárinnar, einn hluti á síðu. Leitin '
      'finnur hann eins og alla minnispunkta.';

  @override
  String get ocrPdfHasText =>
      'Þetta PDF inniheldur þegar texta: kannski þarf ekki að greina hann.';

  @override
  String ocrNeedsDownload(String size) => 'Fyrst niðurhal upp á $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Aðeins einu sinni: svo virkar það án nettengingar.';

  @override
  String get ocrDownloadAndRecognize => 'Sækja og greina';

  @override
  String ocrRecognizing(int page, int total) => 'Greini bls. $page af $total';

  @override
  String get ocrPreparing => 'Sæki það sem textagreiningin þarf…';

  @override
  String ocrRecognized(int words) => 'Texti greindur · $words orð';

  @override
  String get ocrOpenText => 'Opna texta';

  @override
  String get ocrFailed => 'Textagreining mistókst';

  @override
  String get commandNeedOcrFile => 'Þarf PDF eða mynd á skjánum';

  @override
  String get ocrTextTitle => 'Texti';

  @override
  String get ocrScanTitle => 'Skönnun';

  @override
  String get ocrOpenAsNote => 'Opna sem minnispunkt';

  @override
  String get ocrShowText => 'Sýna texta';

  @override
  String get ocrHideText => 'Fela texta';

  @override
  String get ocrCopyText => 'Afrita';
  @override
  String get ocrAreaTitle => 'Greindur texti';
  @override
  String get ocrAreaAction => 'Texti svæðis';
  @override
  String get ocrAreaNothing => 'Enginn texti fannst.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'bls. $page: $lines línur misstu stað sinn á skönnuninni. '
      'Athugasemdir þar eiga við alla síðuna.';

  @override
  String ocrRecognizeAgain(int page) => 'Greina bls. $page aftur';

  @override
  String get captureWebPage => 'Vista vefsíðu';

  @override
  String get capturePageField => 'Síða';

  @override
  String get captureFromClipboard => 'Tekið af klippiborðinu.';

  @override
  String get captureInvalidUrl => 'Vefslóð byrjar á http:// eða https://.';

  @override
  String get captureRead => 'Lesa';

  @override
  String get captureDownloading => 'Sæki…';

  @override
  String captureDownloaded(String size) => 'Sótt · $size';

  @override
  String captureFewWords(int words) => 'Aðeins $words orð fundust';

  @override
  String get captureRunningBrowser => 'Síðan keyrð í vafra…';

  @override
  String get captureBrowserPrivacy =>
      'Vafrinn keyrir falinn, með eigin prófíl sem er eytt á eftir: vafrinn '
      'þinn og innskráningar hans eru ósnertar.';

  @override
  String get captureReadInBrowser => 'Lesið eftir að síðan var keyrð í vafra';

  @override
  String get captureNoArticle =>
      'Engin grein fannst: minnisblaðið heldur titlinum, lýsingunni og '
      'tenglinum.';

  @override
  String get captureTitleField => 'Titill';

  @override
  String get captureFolderField => 'Mappa';

  @override
  String get captureAddTag => 'Bæta við merki';

  @override
  String get capturePreview => 'Forskoðun';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words orð · $minutes mín.';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Sækja myndirnar ($count) í $folder/';

  @override
  String get captureRemoved => 'Fjarlægt';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts skriftur og $styles stílar';

  @override
  String get captureRemovedMenu => 'Leiðsagnarvalmyndin';

  @override
  String get captureRemovedBanner => 'Vafrakökuborði';

  @override
  String captureRemovedAround(int words) =>
      'Afgangurinn af síðunni · $words orð';

  @override
  String get captureSaveNote => 'Vista minnisblað';

  @override
  String get captureSaving => 'Vista…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman gat ekki lesið þessa síðu: hún sýnir textann aðeins eftir '
      'innskráningu eða skriftu sem ekki tókst að keyra. [Opnaðu '
      'tengilinn](<$url>) til að lesa hana.';

  @override
  String get captureFailScheme =>
      'Aðeins er hægt að vista http- og https-síður.';

  @override
  String get captureFailRedirects => 'Síðan vísar áfram of oft.';

  @override
  String get captureFailTimeout => 'Síðan svaraði ekki í tæka tíð.';

  @override
  String get captureFailTooLarge => 'Síðan er stærri en 10 MB.';

  @override
  String get captureFailNotHtml => 'Þetta er ekki vefsíða: skrá, PDF eða mynd.';

  @override
  String captureFailStatus(String code) =>
      'Vefsvæðið svaraði með villu ($code).';

  @override
  String get captureFailNetwork => 'Ekki náðist í síðuna: athugaðu tenginguna.';

  @override
  String get captureDropHint => 'Slepptu til að vista þessa síðu';

  @override
  String get captureDropDetail => 'Vistunarglugginn opnast með henni.';

  @override
  String get captureSaveToNiman => 'Vista í Niman';

  @override
  String get captureBackgroundHint =>
      'Þú ferð aftur í vafrann; tilkynning segir til þegar minnisblaðið er '
      'tilbúið.';

  @override
  String get captureAppendToNote => 'Bæta við minnisblað';

  @override
  String get captureAppend => 'Bæta við';

  @override
  String captureReadingHost(String host) => 'Les $host…';

  @override
  String captureSavedTitle(String title) => 'Vistað: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words orð · $images myndir';

  @override
  String get captureSavedUnreadable => 'Vistað án greinarinnar';

  @override
  String captureUnreadableBody(String host) =>
      'Ekki tókst að lesa $host: titill, lýsing og tengill haldast';

  @override
  String captureQuoteAdded(String note) => 'Tilvitnun bætt við $note';

  @override
  String captureQuoteFrom(String title) => 'úr „$title“';

  @override
  String captureFailedTitle(String host) => 'Ekki tókst að vista $host';

  @override
  String get captureShowFolder => 'Sýna möppu';

  @override
  String get captureOpen => 'Opna';

  @override
  String get captureQuote => 'Tilvitnun';

  @override
  String captureNewNoteIn(String folder) => 'Nýtt minnisblað í $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Sækja myndirnar í $folder/';

  @override
  String get highlightAction => 'Áherslumerkja';

  @override
  String get highlightMark => 'Áherslumerking';
  @override
  String get gatherHighlightsAction => 'Safna áherslum';
  @override
  String get gatherHighlightsEmpty =>
      'Ekkert hefur enn verið auðkennt eða skýrt.';
  @override
  String get gatherHighlightsKeep => 'Geyma í athugasemdaglósunni';
  @override
  String get gatherHighlightsKept => 'Vistað í athugasemdaglósunni.';
  @override
  String get gatherHighlightsHeading => 'Áherslur';

  @override
  String get highlightRemove => 'Fjarlægja áherslumerkingu';

  @override
  String get highlightFailed => 'Ekki tókst að vista áherslumerkinguna';

  @override
  String get highlightYellow => 'Gulur';

  @override
  String get highlightGreen => 'Grænn';

  @override
  String get highlightBlue => 'Blár';

  @override
  String get highlightPink => 'Bleikur';

  @override
  String get selectionListen => 'Hlusta';

  @override
  String get highlightInYellow => 'Áherslumerkja með gulu';

  @override
  String get highlightInGreen => 'Áherslumerkja með grænu';

  @override
  String get highlightInBlue => 'Áherslumerkja með bláu';

  @override
  String get highlightInPink => 'Áherslumerkja með bleiku';

  @override
  String get otherApps => 'Önnur forrit';

  @override
  String otherAppsCount(int count) => 'Þýðendur, aðstoð, leit: $count forrit';

  @override
  String get otherAppsPinned => 'Fest';

  @override
  String get otherAppsAll => 'Öll';

  @override
  String get otherAppsPinHint =>
      'Pinninn setur forrit á fyrsta blaðið, fyrir ofan „Önnur forrit“.';

  @override
  String otherAppsFailed(String app) => '$app gat ekki tekið við textanum';

  @override
  String get otherAppsBack => 'Aftur í Meira';

  @override
  String get highlightCopy => 'Afrita';

  @override
  String get pasteAsMarkdown => 'Líma sem Markdown';

  @override
  String get pastedAsTable => 'Límt sem tafla';

  @override
  String get pastedAsLink => 'Límt sem tengill';

  @override
  String get pasteAsText => 'Líma sem texta';

  @override
  String attachFailed(String name) => 'Ekki tókst að hengja $name við';

  @override
  String get pastedAsMarkdown => 'Límt sem Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Límt sem Markdown · með tengli á $host';

  @override
  String get settingsAreaNavigation => 'Leiðsögn';

  @override
  String get navigationIntro =>
      'Dragðu stað þangað sem þú vilt hafa hann; falinn staður er áfram í '
      'skipanaspjaldinu. Í tölvu sýnir dálkurinn til vinstri alla nema þá '
      'földu, í þessari röð.';

  @override
  String get navigationScopeLibrary => 'Þetta safn';

  @override
  String get navigationScopeDevice => 'Aðeins á þessu tæki';

  @override
  String get tabMore => 'Meira';
  @override
  String get navigationPhoneBar => 'Stika á símanum';
  @override
  String get navigationSectionBar => 'Í stikunni';
  @override
  String get navigationSectionMore => 'Undir Meira';
  @override
  String get navigationSectionHidden => 'Faldir';
  @override
  String get navigationNothingHidden => 'Ekkert er falið';
  @override
  String get navigationMoveToBar => 'Færa í stikuna';
  @override
  String get navigationMoveUnderMore => 'Færa undir Meira';
  @override
  String get navigationBarFull =>
      'Stikan rúmar fjóra staði: taktu einn út fyrst';
  @override
  String get navigationLastInBar => 'Einn staður er alltaf í stikunni';
  @override
  String navigationNotInBar(String place) =>
      '$place getur ekki verið í stikunni';
  @override
  String backToPlace(String place) => 'aftur í $place';
  @override
  String get morePlaces => 'Staðir';
  @override
  String get moreImportConvert => 'Flytja inn og umbreyta';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 árekstur' : '$count árekstrar';
  @override
  String get navigationAlwaysShown => 'Alltaf sýnt';
  @override
  String get featuresTitle => 'Eiginleikar';
  @override
  String get featureOffInFeatures => 'Óvirkt í Eiginleikum';
  @override
  String get featureOffInLibrary => 'Óvirkt í þessu bókasafni';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Óvirkt í þessu bókasafni: $feature';
  @override
  String get featureNameSearch => 'Leit';
  @override
  String get featureNameQuickNote => 'Hraðminnisblað';
  @override
  String get featureNameTemplates => 'Smíðar';
  @override
  String get featureNameCapture => 'Vefsíðuvistun';
  @override
  String get featureNameTodo => 'Verkefni og minnisbrot';
  @override
  String get featureNameJournal => 'Dagbók';
  @override
  String get featureNameCalendar => 'Dagatal';
  @override
  String get featureNameLists => 'Listar';
  @override
  String get featureNameShopping => 'Innkaupalistar';
  @override
  String get featureNameAudio => 'Raddminnisblöð';
  @override
  String get featureNameTranscription => 'Umritun';
  @override
  String get featureNameSlides => 'Kynningar';
  @override
  String get featureNameFlashcards => 'Minniskort og nám';
  @override
  String get featureNameReaders => 'PDF-, EPUB- og myndasögulesarar';
  @override
  String get featureNameAnnotations => 'Athugasemdir';
  @override
  String get featureNameOcr => 'Textagreining';
  @override
  String get featureNameHome => 'Heim';
  @override
  String get featureNameWidgets => 'Vísar á heimaskjá';
  @override
  String get featuresDescription =>
      'Hvað þetta bókasafn notar. Ekkert eyðist úr skránum þínum þótt slökkt '
      'sé á einhverju.';
  @override
  String get featuresPresetLabel => 'Forstilling';
  @override
  String get featurePresetEverything => 'Allt';
  @override
  String get featurePresetWriting => 'Skrif';
  @override
  String get featurePresetNotesOnly => 'Aðeins minnismiðar';
  @override
  String get featurePresetTasks => 'Verkefni og dagbók';
  @override
  String get featurePresetCustom => 'Sérsniðið';
  @override
  String get featurePresetEverythingHint => 'allt forritið';
  @override
  String get featurePresetWritingHint => 'minnismiðar, leit, sniðmát, lesarar';
  @override
  String get featurePresetNotesOnlyHint => 'minnismiðar, leit, tenglar';
  @override
  String get featurePresetTasksHint => 'verkefni, dagbók, dagatal, Heim';
  @override
  String get featuresSectionFinding => 'Leit og skrif';
  @override
  String get featuresSectionPlanning => 'Skipulag';
  @override
  String get featuresSectionKinds => 'Tegundir minnismiða';
  @override
  String get featuresSectionReading => 'Lestur';
  @override
  String get featuresSectionAround => 'Í kringum forritið';
  @override
  String featureNeeds(String feature) => 'Þarf $feature';
  @override
  String get featureAboutSearch => 'Finnur orð í öllum minnismiðum';
  @override
  String get featureAboutQuickNote => 'Einn minnismiði alltaf við höndina';
  @override
  String get featureAboutTemplates =>
      'Nýir minnismiðar sem eru þegar útfylltir';
  @override
  String get featureAboutCapture =>
      'Vistar vefsíður og tilvitnanir sem minnismiða';
  @override
  String get featureAboutTodo =>
      'Það sem þarf að gera í todo.txt, með áminningum';
  @override
  String get featureAboutJournal => 'Einn minnismiði á dag';
  @override
  String get featureAboutCalendar => 'Viðburðir í calendar.txt, með áminningum';
  @override
  String get featureAboutLists => 'Minnismiðar með atriðum til að haka við';
  @override
  String get featureAboutShopping => 'Hvað á að kaupa og hversu mikið';
  @override
  String get featureAboutAudio => 'Raddupptökur í minnismiða';
  @override
  String get featureAboutTranscription => 'Breytir raddupptökum í texta';
  @override
  String get featureAboutSlides => 'Minnismiðar sýndir sem kynning';
  @override
  String get featureAboutFlashcards =>
      'Spjöld með spurningu og svari, til að læra utan að';
  @override
  String get featureAboutKanban =>
      'Spjöld sem færast úr dálki í dálk eftir því sem verkinu miðar';
  @override
  String get featureAboutReaders =>
      'Opnar PDF-skjöl, bækur og myndasögur í Niman';
  @override
  String get featureAboutAnnotations =>
      'Áherslur og athugasemdir við það sem þú lest';
  @override
  String get featureAboutCatalogs =>
      'Finnur og sækir bækur úr bókaskrám á netinu';
  @override
  String get featureAboutOcr => 'Les textann í myndum og skönnuðum síðum';
  @override
  String get featureAboutHome => 'Upphafssíða með þeim reitum sem þú velur';
  @override
  String get featureAboutWidgets =>
      'Verkefnin þín og minnismiðarnir á heimaskjá símans';
  @override
  String get featureOffSearch =>
      'Slökkt: engin leitarskjámynd eða leitarskipanir';
  @override
  String get featureOffQuickNote =>
      'Slökkt: deildur texti fer í Flytja inn í staðinn';
  @override
  String get featureOffTemplates =>
      'Slökkt: nýir minnismiðar og dagbókarfærslur byrja með sjálfgefnu efni';
  @override
  String get featureOffCapture =>
      'Slökkt: engin vistun vefsíðna; tenglar haldast venjulegir tenglar';
  @override
  String get featureOffTodo =>
      'Slökkt: todo.txt helst venjuleg skrá; engar áminningar';
  @override
  String get featureOffJournal =>
      'Slökkt: færslur haldast venjulegir minnismiðar';
  @override
  String get featureOffCalendar =>
      'Slökkt: calendar.txt helst venjuleg skrá; engar áminningar um viðburði';
  @override
  String get featureOffKind => 'Slökkt: þeir opnast sem venjulegir minnismiðar';
  @override
  String get featureOffTranscription =>
      'Slökkt: engin umritunaraðgerð; hljóðminnismiðar eru enn teknir upp og '
      'spilaðir';
  @override
  String get featureOffReaders => 'Slökkt: þau opnast í kerfisforritinu';
  @override
  String get featureOffAnnotations =>
      'Slökkt: engar auðkenningar eða merki; minnismiðar sem þegar eru gerðir '
      'haldast';
  @override
  String get featureOffOcr =>
      'Slökkt: engin skönnun; texti sem þegar er lesinn helst';
  @override
  String get featureOffHome => 'Slökkt: engin Heim-skjámynd eða reitir';
  @override
  String get featureOffWidgets => 'Slökkt: græjur sýna að þetta er slökkt';
  @override
  String get featuresIntroTitle => 'Veldu hvað þetta bókasafn notar';
  @override
  String get featuresIntroBody =>
      'Niman leyfir þér nú að velja hvað þetta bókasafn notar. Allt er virkt; '
      'slökktu á því sem þú þarft ekki. Þú getur breytt þessu síðar í '
      'Stillingar → Eiginleikar.';
  @override
  String get featuresIntroDone => 'Lokið';
  @override
  String get featuresCreatedTitle => 'Til hvers er þetta bókasafn?';
  @override
  String get featuresCreatedBody =>
      'Veldu upphaf. Það stillir aðeins rofana hér að neðan; þú getur breytt '
      'hverjum þeirra, núna eða síðar í Stillingar → Eiginleikar.';
  @override
  String get featuresShowIntroTitle => 'Sýna þessa kynningu aftur';
  @override
  String get featuresShowIntroBody =>
      'Spjaldið sem útskýrir þessa skjámynd. Það breytir engum rofa.';
  @override
  String get featuresShowIntroAction => 'Sýna';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 áminningu aflýst' : '$count áminningum aflýst';
  @override
  String get navigationStart => 'Opnast á';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden er falið: forritið opnast á $start.';

  @override
  String get newSlidesTitle => 'Ný kynning';

  @override
  String get newSlidesDefault => 'Kynningin mín';

  @override
  String get showSlidesTooltip => 'Sýna glærur';

  @override
  String get slidesPresent => 'Kynna';

  @override
  String get slidesPresenterView => 'Sýn kynnis';

  @override
  String get slidesMarkdownPreview => 'Markdown-forskoðun';

  @override
  String get slidesExportPdf => 'Flytja glærur út sem PDF';

  @override
  String get slidesSpeakerNotes => 'Minnispunktar kynnis';

  @override
  String get slidesOverview => 'Yfirlit';

  @override
  String get slidesNotes => 'Minnispunktar';

  @override
  String get slidesExit => 'Hætta';

  @override
  String get slidesPrevious => 'Fyrri';

  @override
  String get slidesNext => 'Næsta';

  @override
  String get slidesNow => 'Núna';

  @override
  String get slidesElapsed => 'Liðinn tími';

  @override
  String get slidesSlideOnly => 'Aðeins glæra';

  @override
  String get slidesPause => 'Hlé';

  @override
  String get slidesRestart => 'Byrja aftur';

  @override
  String get slidesSwipeToExit => 'Strjúktu niður til að hætta';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Krefst opinnar kynningar';

  @override
  String get slidesTemplateSecond => 'Önnur glæra';

  @override
  String get slidesTemplatePoint => 'Atriði';

  @override
  String get slidesTemplateNote => 'hvað á að segja hér — aðeins þú sérð það.';

  @override
  String get tabHome => 'Heim';

  @override
  String get homeTileActions => 'Aðgerðir';

  @override
  String get homeTileJournalToday => 'Dagbók dagsins';

  @override
  String get homeTileTasksDue => 'Verkefni á gjalddaga';

  @override
  String get homeTileRecent => 'Nýlega breytt';
  @override
  String get homeTileContinueReading => 'Halda áfram að lesa';

  @override
  String get homeTilePinned => 'Fest';

  @override
  String get homeTileJournalCalendar => 'Dagbókardagatal';

  @override
  String get homeTileTopTags => 'Algengustu merki';

  @override
  String get homeTileRandomNote => 'Handahófskennd glósa';

  @override
  String get homeTileSearch => 'Vistuð leit';

  @override
  String get homeJournalEmpty => 'Ekkert skrifað í dag enn.';

  @override
  String get homeJournalWrite => 'Skrifa færslu dagsins';

  @override
  String get homeTasksEmpty => 'Engin opin verkefni.';
  @override
  String get homeTileEventsToday => 'Dagsins viðburðir';
  @override
  String get homeEventsEmpty => 'Engir viðburðir í dag';

  @override
  String get homeNotesEmpty => 'Engar glósur enn.';
  @override
  String get homeReadingEmpty =>
      'Engin bók, myndasaga eða PDF hefur verið opnuð enn.';

  @override
  String get homePinnedEmpty => 'Festu glósu og hún birtist hér.';

  @override
  String get homeTagsEmpty => 'Engin merki enn.';

  @override
  String get homeSearchEmpty => 'Ekkert passar.';

  @override
  String get homeSearchNoQuery => 'Engin leit enn.';

  @override
  String get homeRandomAnother => 'Aðra';

  @override
  String get homeEdit => 'Breyta heimasíðu';

  @override
  String get homeEditDone => 'Lokið';

  @override
  String get homeReset => 'Endurstilla';

  @override
  String get homeResetTitle => 'Endurstilla heimasíðu?';

  @override
  String get homeResetBody => 'Allir reitir fara aftur á sjálfgefna heimasíðu.';

  @override
  String get homeUseLibraryTitle => 'Nota heimasíðu safnsins?';

  @override
  String get homeUseLibraryBody =>
      'Eigin heimasíðu þessa tækis er hent og heimasíða safnsins birtist hér '
      'aftur.';

  @override
  String get homeUseLibraryConfirm => 'Henda';

  @override
  String get homeAddTiles => 'Bæta við reitum';

  @override
  String get homeHiddenTiles => 'Falið';

  @override
  String get homeTileOnHome => 'Á heimasíðu';

  @override
  String get homeTileHide => 'Fela';

  @override
  String get homeTileShow => 'Sýna';

  @override
  String get homeTileMove => 'Færa og breyta stærð';

  @override
  String get homeMoveLeft => 'Færa til vinstri';

  @override
  String get homeMoveRight => 'Færa til hægri';

  @override
  String get homeMoveUp => 'Færa upp';

  @override
  String get homeMoveDown => 'Færa niður';

  @override
  String get homeWider => 'Breiðara';

  @override
  String get homeNarrower => 'Mjórra';

  @override
  String get homeTaller => 'Hærra';

  @override
  String get homeShorter => 'Lægra';

  @override
  String get homeTileSettings => 'Stillingar reits';

  @override
  String get homeSearchName => 'Heiti';

  @override
  String get homeSearchQuery => 'Leit';

  @override
  String get homeSearchQueryHint => 'Orð, eða lykill = gildi';

  @override
  String get homeGridHint =>
      'Dragðu reit til að færa hann og horn hans til að breyta stærðinni.';

  @override
  String get homeColumnHint =>
      'Haltu reit inni og dragðu hann til að færa hann. Dragðu horn hans '
      'til að breyta stærðinni.';

  @override
  String get homeActionAdd => 'Bæta við aðgerð';

  @override
  String get homeActionAsk => 'Spyrja';

  @override
  String get homeActionAskHint => 'Spurt þegar ýtt er á hnappinn';

  @override
  String get homeActionCaptureFolder => 'Mappan fyrir vistanir';

  @override
  String get homeActionDefaultFolder => 'Hvert ný minnisblöð fara';

  @override
  String get homeActionContext => 'Samhengi';

  @override
  String get homeActionEdit => 'Breyta aðgerð';

  @override
  String get homeActionFieldAdd => 'Bæta við reit';

  @override
  String get homeActionFieldKey => 'Frontmatter-lykill';

  @override
  String get homeActionFields => 'Reitir';

  @override
  String get homeActionFixed => 'Fast';

  @override
  String get homeActionFixedHint => 'Texti, eða {{date}}';

  @override
  String get homeActionFolder => 'Mappa';

  @override
  String get homeActionIcon => 'Tákn';

  @override
  String get homeActionKind => 'Gerir';

  @override
  String get homeActionKindOpenNote => 'Opna glósu';

  @override
  String get homeActionLabel => 'Merki';

  @override
  String get homeActionNoNote => 'Engin glósa valin';

  @override
  String get homeActionNote => 'Glósa';

  @override
  String get homeActionNoTemplate => 'Ekkert: auð glósa';

  @override
  String get homeActionNoteName => 'Heiti';

  @override
  String get homeActionOpenAfter => 'Opna eftir stofnun';

  @override
  String get homeActionProject => 'Verkefni';

  @override
  String get homeActionTemplate => 'Sniðmát';

  @override
  String homeActionMissing(String path) => '$path er ekki lengur í safninu';

  @override
  String get flashcardsName => 'Minniskort';
  @override
  String get newFlashcardsTitle => 'Ný minniskort';
  @override
  String get newFlashcardsDefault => 'Mín minniskort';
  @override
  String get showFlashcardsTooltip => 'Sýna minniskort';
  @override
  String get flashcardsNoCategory => 'Enginn flokkur';
  @override
  String flashcardsDueCount(int count) => '$count til upprifjunar';
  @override
  String flashcardsNewCount(int count) => '$count ný';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kort' : '$count kort';
  @override
  String flashcardsStudyCount(int count) => 'Læra $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Læra 1 kort' : 'Læra $count kort';
  @override
  String get flashcardsStudyDeck => 'Læra þennan stokk';
  @override
  String get flashcardsAddCard => 'Bæta við korti';
  @override
  String get flashcardsQuestion => 'Spurning';
  @override
  String get flashcardsAnswer => 'Svar';
  @override
  String get flashcardsNextColumn => 'Næsta';
  @override
  String get flashcardsDue => 'Á að rifja upp';
  @override
  String get flashcardsNew => 'Nýtt';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'eftir 1 dag' : 'eftir $count daga';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'eftir 1 mánuð' : 'eftir $count mánuði';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'eftir 1 ár' : 'eftir $count ár';
  @override
  String get flashcardsRepeated => 'Endurtekið';
  @override
  String get flashcardsRepeatedTip =>
      'Þessi spurning kemur oftar en einu sinni fyrir í stokknum';
  @override
  String get flashcardsEmpty => 'Engin kort enn';
  @override
  String get flashcardsEditCard => 'Breyta korti';
  @override
  String get highlightCardsAction => 'Búa til spil';
  @override
  String get highlightCardsCommand =>
      'Búa til spil úr áherslum þessarar bókar…';
  @override
  String get highlightCardsTitle => 'Spil úr áherslum';
  @override
  String get highlightCardsCategory => 'Flokkur stokksins';
  @override
  String get highlightCardsExisting => 'Núverandi stokkur…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Spil búin til: $made · voru þegar til: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Þessi minnismiði er ekki spilastokkur';
  @override
  String get highlightCardsNone => 'Engar áherslur til að búa til spil úr';
  @override
  String get flashcardsSuspend => 'Setja spil í bið';
  @override
  String get flashcardsResume => 'Halda áfram með spil';
  @override
  String get flashcardsBury => 'Fresta til morguns';
  @override
  String get flashcardsSuspended => 'Í bið';
  @override
  String get flashcardsBuried => 'Frestað';
  @override
  String get flashcardsLeech => 'Erfitt';
  @override
  String get flashcardsSentence => 'Setning';
  @override
  String get flashcardsEditNote =>
      'Framvindan helst á meðan spurningin er sú sama. Niman '
      'endurskrifar þetta kort í glósunni.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 töflulína' : '$count töflulínur';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-lína' : '$count ::-línur';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 eyða' : '$count eyður';
  @override
  String get flashcardsEditMarkdown => 'Breyta sem Markdown';
  @override
  String get flashcardsColumnsTitle => 'Dálkar spurningar og svars';
  @override
  String get flashcardsQuestionColumn => 'Dálkur spurningar';
  @override
  String get flashcardsAnswerColumn => 'Dálkur svars';
  @override
  String get flashcardsColumnsNone =>
      'Engin tafla í þessari glósu hefur fleiri en tvo dálka.';
  @override
  String get flashcardsResetAction => 'Endurstilla upprifjun þessa stokks';
  @override
  String get flashcardsResetTitle => 'Endurstilla upprifjun?';
  @override
  String get flashcardsResetBody =>
      'Hvert kort í stokknum verður aftur nýtt. Glósunni er ekki '
      'breytt.';
  @override
  String get flashcardsResetConfirm => 'Endurstilla';
  @override
  String get commandNeedFlashcardNote => 'Krefst opinnar minniskortaglósu';

  @override
  String get flashcardsCardsLabel => 'Kort';
  @override
  String get flashcardsShowAnswer => 'Sýna svar';
  @override
  String get flashcardsGradeAgain => 'Aftur';
  @override
  String get flashcardsGradeHard => 'Erfitt';
  @override
  String get flashcardsGradeGood => 'Gott';
  @override
  String get flashcardsGradeEasy => 'Auðvelt';
  @override
  String get flashcardsToday => 'í dag';
  @override
  String get flashcardsTomorrow => 'á morgun';
  @override
  String flashcardsReviewTitle(String deck) => 'Nám · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Aftur: $count';
  @override
  String get flashcardsDoneToday => 'Búið í dag';
  @override
  String flashcardsReviewedCount(int count) => 'Rifjað upp: $count';
  @override
  String flashcardsMinutes(int count) => '$count mín.';
  @override
  String flashcardsNextOn(String when) => 'Næst: $when';
  @override
  String get flashcardsNothingScheduled => 'Engin spjöld á dagskrá';
  @override
  String get flashcardsNextDeck => 'Næsti stokkur';
  @override
  String get flashcardsBackToDeck => 'Aftur í stokkinn';
  @override
  String get flashcardsEndReview => 'Ljúka upprifjun';
  @override
  String get tabStudy => 'Nám';
  @override
  String get studyEmpty => 'Engir stokkar enn';
  @override
  String get studyEmptyHint =>
      'Minnismiði með type: flashcard er spjaldastokkur.';
  @override
  String get studyStatsTitle => 'Tölfræði';
  @override
  String get studyStatsForecast => 'Til upprifjunar næstu 14 daga';
  @override
  String get studyStatsReviewed => 'Spil síðast rifjuð upp síðustu 14 daga';
  @override
  String studyStatsRetention(int percent) => 'Munað: $percent%';
  @override
  String studyStatsStreak(int days) => 'Röð í dögum: $days';
  @override
  String get studyStatsToday => 'Í dag';
  @override
  String get statisticsWeek => 'Vika';
  @override
  String get statisticsMonth => 'Mánuður';
  @override
  String get statisticsYear => 'Ár';
  @override
  String get statisticsTasks => 'Verkefnum lokið';
  @override
  String get statisticsJournal => 'Dagbókardagar';
  @override
  String get statisticsBooks => 'Bókum lokið';
  @override
  String get statisticsReading => 'Lestrartími';
  @override
  String get statisticsStudy => 'Námstími';
  @override
  String get statisticsCards => 'Spjöld rifjuð upp';
  @override
  String get statisticsWords => 'Orð skrifuð';
  @override
  String get statisticsNotes => 'Minnisblöð búin til';
  @override
  String statisticsSince(String date) => 'síðan $date';
  @override
  String statisticsHours(int hours) => '$hours klst.';
  @override
  String get statisticsFromFiles =>
      'Verkefni, dagbókardagar og loknar bækur eru talin úr skránum '
      'þínum, eins langt aftur og þær ná.';
  @override
  String get statisticsFromRecord =>
      'Hinar tölurnar eru taldar frá deginum sem skráning var kveikt.';
  @override
  String get statisticsNothing => 'Ekkert þennan dag';
  @override
  String statisticsActiveDays(int days) => 'Virkir dagar: $days';
  @override
  String get statisticsLess => 'Minna';
  @override
  String get statisticsMore => 'Meira';
  @override
  String get statisticsRecorded => 'Hvað er skráð';
  @override
  String get statisticsAskTitle => 'Skrá virkni þína í þessu bókasafni?';
  @override
  String get statisticsAskBody =>
      'Niman telur nú þegar verkefni, dagbókardaga og loknar bækur úr '
      'skránum þínum. Þetta er aðeins hægt að telja héðan í frá:';
  @override
  String get statisticsReadingHint =>
      'Mínútur á dag, í bókum, PDF-skjölum og myndasögum';
  @override
  String get statisticsStudyHint => 'Mínútur og spjöld á dag';
  @override
  String get statisticsWordsHint =>
      'Skrifuð orð og ný minnisblöð á dag, í öllum minnisblöðum';
  @override
  String get statisticsAskPrivacy =>
      'Aðeins daglegar heildartölur eru geymdar, í möppu bókasafnsins: '
      'engir titlar, enginn texti. Þær samstillast með bókasafninu. Í '
      'sameiginlegu bókasafni eru þær allra saman, án nafna.';
  @override
  String get statisticsRecord => 'Skrá';
  @override
  String get statisticsPrevious => 'Fyrra tímabil';
  @override
  String get statisticsNext => 'Næsta tímabil';
  @override
  String get homeTileActivity => 'Virkni';
  @override
  String get statisticsThisWeek => 'Þessi vika';
  @override
  String get studyStatsRecorded => 'Spjöld rifjuð upp síðustu 14 daga';
  @override
  String get statisticsGoals => 'Markmið';
  @override
  String get statisticsGoalsHint =>
      'Sjást á síðunni Tölfræði og á reitnum Virkni. Engar tilkynningar';
  @override
  String get statisticsGoalBooks => 'Bækur á ári';
  @override
  String get statisticsGoalMinutes => 'Lestrarmínútur á dag';
  @override
  String statisticsBooksIn(String year) => 'Bækur árið $year';
  @override
  String get statisticsReadToday => 'Lesið í dag';
  @override
  String statisticsOf(String done, String goal) => '$done af $goal';
  @override
  String get statisticsGoalNeedsReading => 'Þarf að skrá lestrartíma';
  @override
  String get featureAboutStatistics =>
      'Lokin verkefni, dagbókardagar, loknar bækur, og tíminn og orðin '
      'sem þú leyfir því að telja';
  @override
  String get featureOffStatistics =>
      'Slökkt: engin síða og ekkert er skráð. Það sem var skráð helst';
  @override
  String get settingsWordsStatistics =>
      'virkni, skráning, lestrartími, orð, persónuvernd';
  @override
  String get settingsNewCardsPerDay => 'Ný spjöld á dag';
  @override
  String get settingsNewCardsPerDayHint => 'Á stokk. 0 sýnir engin ný spjöld.';
  @override
  String get settingsSuspendLeeches => 'Setja erfið spjöld í bið';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Spjald sem þú hefur gleymt $lapses sinnum hættir að birtast.';
  @override
  String get settingsStudyStartOver => 'Byrja upp á nýtt';
  @override
  String get settingsResetAllReviews => 'Endurstilla alla upprifjun';
  @override
  String get resetAllReviewsTitle => 'Endurstilla alla upprifjun?';
  @override
  String get resetAllReviewsBody =>
      'Hvert spjald í hverjum stokki verður nýtt aftur. Engum minnismiða er '
      'breytt.';
  @override
  String get makeFlashcardsTitle => 'Búa til minniskort';
  @override
  String get makeFlashcardsDeck => 'Stokkur';
  @override
  String get makeFlashcardsDeckHint =>
      'Flokkar aðgreindir með /. Tómt: Enginn flokkur.';
  @override
  String get makeFlashcardsWrites => 'Skrifað í frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Búa til spjöld: $count';
  @override
  String get makeFlashcardsNone =>
      'Þessi glósa hefur enga töflu, :: línu eða áherslu til að búa til '
      'spjöld úr.';
  @override
  String get commandNeedPlainNote => 'Krefst opinnar glósu án tegundar';
  @override
  String get commandNeedEditorOpen => 'Krefst minnisblaðs opins í ritlinum';
  @override
  String get studyNothingToday => 'Ekkert að læra í dag';
  @override
  String get featureNameKanban => 'Kanban-töflur';
  @override
  String get newKanbanHere => 'Ný kanban-tafla hér';
  @override
  String get newKanbanTitle => 'Ný kanban-tafla';
  @override
  String get newKanbanDefault => 'Taflan mín';
  @override
  String get featureNameWhiteboards => 'Töflur';
  @override
  String get featureAboutWhiteboards => 'Frjálst borð af spjöldum og örvum';
  @override
  String get featureNameProjects => 'Verkefni';
  @override
  String get featureAboutProjects =>
      'Skáldsögur og önnur verk, með eigin gerðum minnismiða';
  @override
  String get novelType => 'Skáldsaga';
  @override
  String get novelManuscript => 'Handrit';
  @override
  String get novelScenes => 'Senur';
  @override
  String get novelCharacters => 'Persónur';
  @override
  String get novelWorld => 'Heimur';
  @override
  String get novelScene => 'Sena';
  @override
  String get novelCharacter => 'Persóna';
  @override
  String get novelPlace => 'Staður';
  @override
  String get novelEvent => 'Atburður';
  @override
  String get newProjectTitle => 'Nýtt verkefni';
  @override
  String get projectMakeFolder => 'Gera þessa möppu að verkefni';
  @override
  String get projectFolderTaken => 'Hér er þegar eitthvað með þessu nafni';
  @override
  String get projectTypeEmpty => 'Autt';
  @override
  String get projectTypeEmptyAbout => 'Einn verkefnismiði og ekkert annað';
  @override
  String get projectTypeNovelAbout =>
      'Senur, persónur, staðir, atburðir og handrit';
  @override
  String get courseType => 'Námskeið';
  @override
  String get projectTypeCourseAbout =>
      'Kennslustundir, verkefni, efnisatriði og námsgögn';
  @override
  String get researchType => 'Rannsókn';
  @override
  String get projectTypeResearchAbout =>
      'Spurningar, heimildir, tilraunir og drög';
  @override
  String get thesisType => 'Lokaritgerð';
  @override
  String get projectTypeThesisAbout =>
      'Spurningar, heimildir, tilraunir og handrit';
  @override
  String get softwareType => 'Hugbúnaður';
  @override
  String get projectTypeSoftwareAbout =>
      'Ákvarðanir, útgáfur, verk og vandamál';
  @override
  String get softwareBody => 'Hvað forritið gerir, og fyrir hvern.';
  @override
  String get softwareDecision => 'Ákvörðun';
  @override
  String get softwareDecisions => 'Ákvarðanir';
  @override
  String get softwareVersions => 'Útgáfur';
  @override
  String get softwareWork => 'Verk';
  @override
  String get softwareWorks => 'Verkin';
  @override
  String get softwareProblem => 'Vandamál';
  @override
  String get softwareProblems => 'Vandamálin';
  @override
  String get softwareTaken => 'Tekin þann';
  @override
  String get softwareWhy => 'Hvers vegna';
  @override
  String get softwareProposed => 'Tillaga';
  @override
  String get softwareInForce => 'Í gildi';
  @override
  String get softwareSuperseded => 'Úrelt';
  @override
  String get softwareReplaces => 'Kemur í stað';
  @override
  String get softwareReleaseDay => 'Útgáfudagur';
  @override
  String get softwarePlanned => 'Fyrirhuguð';
  @override
  String get softwareReleased => 'Útgefin';
  @override
  String get softwareSeverity => 'Alvarleiki';
  @override
  String get softwareSevere => 'Alvarlegt';
  @override
  String get softwareMedium => 'Miðlungs';
  @override
  String get softwareMinor => 'Smávægilegt';
  @override
  String get softwareOpen => 'Opið';
  @override
  String get softwareSolved => 'Leyst';
  @override
  String get softwareRejected => 'Valkostir sem var hafnað';
  @override
  String get softwareNews => 'Nýjungar';
  @override
  String get softwareRepeat => 'Hvernig á að endurtaka það';
  @override
  String get softwareCause => 'Orsök';
  @override
  String get softwareOpenProblems => 'Opin vandamál';
  @override
  String get softwareDecided => 'Ákvarðanir í gildi';
  @override
  String get softwareUnexplained => 'Ákvarðanir án ástæðu';
  @override
  String get researchBody => 'Hvað þú vilt komast að, og hvers vegna.';
  @override
  String get researchQuestions => 'Spurningar';
  @override
  String get researchSource => 'Heimild';
  @override
  String get researchSources => 'Heimildir';
  @override
  String get researchExperiment => 'Tilraun';
  @override
  String get researchExperiments => 'Tilraunir';
  @override
  String get researchDraft => 'Uppkast';
  @override
  String get researchDrafts => 'Drög';
  @override
  String get researchOpen => 'Opin';
  @override
  String get researchPartly => 'Að hluta';
  @override
  String get researchSettled => 'Útkljáð';
  @override
  String get researchAnswer => 'Svar hingað til';
  @override
  String get researchAgainst => 'Andmælir';
  @override
  String get researchToRead => 'Ólesin';
  @override
  String get researchRead => 'Lesin';
  @override
  String get researchStart => 'Upphaf';
  @override
  String get researchEnd => 'Lok';
  @override
  String get researchToPrepare => 'Í undirbúningi';
  @override
  String get researchConcluded => 'Lokið';
  @override
  String get researchResult => 'Niðurstaða';
  @override
  String get researchCited => 'Heimildir sem vitnað er í';
  @override
  String get researchToWrite => 'Óskrifað';
  @override
  String get researchWriting => 'Í skrifum';
  @override
  String get researchRevising => 'Í endurskoðun';
  @override
  String get researchFinished => 'Fullbúið';
  @override
  String get researchMethod => 'Aðferð';
  @override
  String get researchObservations => 'Athuganir';
  @override
  String get researchUnderWay => 'Tilraunir í gangi';
  @override
  String get researchOpposing => 'Andstæðar heimildir';
  @override
  String get researchUnasked => 'Tilraunir án spurningar';
  @override
  String get courseBody => 'Um hvað námskeiðið er.';
  @override
  String get courseProgress => 'Framvinda';
  @override
  String get courseNext => 'Næstu verkefni';
  @override
  String get courseReview => 'Til upprifjunar';
  @override
  String get courseLesson => 'Kennslustund';
  @override
  String get courseLessons => 'Kennslustundir';
  @override
  String get courseAssignment => 'Verkefni';
  @override
  String get courseAssignments => 'Verkefnin';
  @override
  String get courseTopic => 'Efnisatriði';
  @override
  String get courseTopics => 'Efnisatriðin';
  @override
  String get courseMaterial => 'Námsgagn';
  @override
  String get courseMaterials => 'Námsgögn';
  @override
  String get courseDue => 'Skiladagur';
  @override
  String get courseToAttend => 'Ósótt';
  @override
  String get courseAttended => 'Sótt';
  @override
  String get courseReviewed => 'Rifjuð upp';
  @override
  String get courseDoing => 'Í vinnslu';
  @override
  String get courseHandedIn => 'Skilað';
  @override
  String get courseGrade => 'Einkunn';
  @override
  String get courseUnderstood => 'Skilið';
  @override
  String get courseNo => 'Nei';
  @override
  String get coursePartly => 'Að hluta';
  @override
  String get courseYes => 'Já';
  @override
  String get courseNeeds => 'Þarf fyrst';
  @override
  String get projectTypeOwnAbout => 'Úr þínum eigin sniðmátum';
  @override
  String get projectWillCreate => 'Þetta verður búið til';
  @override
  String projectWordsOf(int words, int goal) => '$words af $goal orðum';
  @override
  String get projectsEmpty => 'Engin verkefni enn';
  @override
  String get projectsEmptyHint =>
      'Verkefni heldur minnismiðum eins verks saman: skáldsögu með senum '
      'sínum, persónum og stöðum';
  @override
  String get projectsFolderTitle => 'Mappa fyrir verkefni';
  @override
  String get projectsFolderSubtitle => 'Ný verkefni';
  @override
  String sheetNoTemplate(String kind) =>
      'Gerð verkefnisins á ekkert sniðmát fyrir „$kind"';
  @override
  String get sheetBrokenTemplate =>
      'Ekki er hægt að lesa reiti þessarar tegundar minnismiða úr sniðmátinu';
  @override
  String get sheetOpenTemplate => 'Opna sniðmátið';
  @override
  String get manuscriptColumns => 'Dálkar';
  @override
  String get manuscriptList => 'Listi';
  @override
  String get manuscriptOrder => 'Raða eftir';
  @override
  String get manuscriptGroup => 'Flokka eftir';
  @override
  String get manuscriptNoGroup => 'Engir hópar';
  @override
  String get manuscriptChapter => 'Kafli';
  @override
  String get manuscriptWords => 'Orð';
  @override
  String get manuscriptAddChapter => 'Bæta við kafla';
  @override
  String get manuscriptChapterHint => 'Titill kaflans';
  @override
  String get manuscriptDeleteChapter => 'Eyða kafla';
  @override
  String get manuscriptTakeOut => 'Taka úr bókinni';
  @override
  String get manuscriptNotPlaced => 'Óraðað';
  @override
  String get manuscriptNotPlacedAbout =>
      'Minnisblöð verkefnisins sem enginn kafli nefnir';
  @override
  String get showManuscriptTooltip => 'Sýna handritið';
  @override
  String get whiteboardFromProject => 'Úr verkefninu';
  @override
  String get whiteboardOnlyAbsent => 'Aðeins það sem er ekki hér';
  @override
  String get whiteboardTurnInto => 'Breyta í';
  @override
  String get whiteboardPlainNote => 'Venjulegt minnisblað';
  @override
  String get whiteboardLayOutScenes => 'Raða eftir köflum';
  @override
  String get overviewLast => 'Halda áfram héðan';
  @override
  String get overviewChecks => 'Þarf að laga';
  @override
  String get overviewCustomise => 'Sérsníða';
  @override
  String get overviewAddPanel => 'Bæta við reit';
  @override
  String get overviewFromNotes => 'Úr minnispunktum verkefnisins';
  @override
  String get overviewFromScratch => 'Frá grunni';
  @override
  String get overviewOwnView => 'Þín eigin sýn';
  @override
  String get overviewOwnText => 'Texti';
  @override
  String get overviewPresent => 'Er þegar til staðar';
  @override
  String get overviewStandard => 'Aftur í stöðluðu útgáfuna';
  @override
  String get overviewHalf => 'Hálf breidd';
  @override
  String get overviewFull => 'Öll breiddin';
  @override
  String get viewEdit => 'Breyta sýn';
  @override
  String get viewInsert => 'Sýn á minnispunktana';
  @override
  String get viewHow => 'Hvernig á að sýna þá';
  @override
  String get viewParts => 'Tilbúnir hlutar';
  @override
  String get viewCounts => 'Fjöldi';
  @override
  String get viewHintTable =>
      'Röð fyrir hvern minnispunkt, dálkur fyrir hvern eiginleika';
  @override
  String get viewHintCards =>
      'Spjald fyrir hvern minnispunkt, með mynd ef hún er til';
  @override
  String get viewHintColumns =>
      'Tafla: spjald sem er fært í annan dálk breytir minnispunkti sínum';
  @override
  String get viewHintCounts => 'Hve margir minnispunktar hafa hvert gildi';
  @override
  String get viewHintProgress => 'Skrifuð orð miðað við markmiðið';
  @override
  String get viewHintProjects => 'Verkefnin sem eru hluti af því';
  @override
  String get viewHintChapters => 'Kaflarnir með orðafjölda';
  @override
  String get viewHintTimeline => 'Það sem gerist, í þeirri röð sem það gerist';
  @override
  String get viewHintChecks => 'Það sem á eftir að laga';
  @override
  String get viewWhich => 'Hvaða minnispunktar';
  @override
  String get viewWhichHint =>
      'Ein tegund eða fleiri; án vals, minnispunktar af öllum tegundum';
  @override
  String get viewAddCondition => 'Bæta við skilyrði';
  @override
  String get viewIs => 'er';
  @override
  String get viewIsNot => 'er ekki';
  @override
  String get viewHas => 'er til staðar';
  @override
  String get viewLacks => 'vantar';
  @override
  String get viewRest => 'Önnur leitarorð';
  @override
  String get viewRestHint =>
      'Eins og í leitarreitnum: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Hvar á að leita';
  @override
  String get viewHere => 'Þetta verkefni';
  @override
  String get viewEverywhere => 'Allt safnið';
  @override
  String get viewSees => 'Hvað á að sýna af hverjum minnispunkti';
  @override
  String get viewSeesHint => 'Í þessari röð; dragðu til að færa';
  @override
  String get viewOrder => 'Flokka og raða';
  @override
  String get viewNoGroup => 'Engir hópar';
  @override
  String get viewNoSort => 'Eins og leitin finnur þá';
  @override
  String get viewMost => 'Í mesta lagi';
  @override
  String get viewGroupHint =>
      'Ein fyrirsögn, dálkur eða fjöldi fyrir hvert gildi';
  @override
  String get viewShowText => 'Sýna textann í minnispunktinum';
  @override
  String get viewFix => 'Laga með ritlinum';
  @override
  String get formatPanelNoView =>
      'Utan safns eru engir minnispunktar til að sýna';
  @override
  String get viewNoProject => 'Þessi minnismiði er ekki í neinu verkefni.';
  @override
  String get projectTypesTitle => 'Verkefnagerðir';
  @override
  String get projectTypesAbout =>
      'Minnismiðum sem þegar eru skrifaðir er ekki breytt: eiginleiki sem er '
      'fjarlægður hér verður eftir í þeim.';
  @override
  String get projectOverview => 'Yfirlit';
  @override
  String get typeOverviewAbout =>
      'Hvert nýtt verkefni af þessari gerð byrjar með þessum reitum. Verkefnin '
      'sem eru til haldast óbreytt.';
  @override
  String get typeOverviewNotesOf => 'Með minnispunktum úr';
  @override
  String get kindNewAbout =>
      'Tegund minnispunkta hefur sína eigin eiginleika, eins og atriði hefur '
      'stöðu. Þú bætir þeim við á eftir.';
  @override
  String get kindOne => 'Einn heitir';
  @override
  String get kindOneHint => 'Heiti hnappsins sem býr hann til.';
  @override
  String get kindMany => 'Margir heita';
  @override
  String get kindManyHint => 'Heiti möppunnar og reitsins þeirra.';
  @override
  String get kindInOverview => 'Sýna þá í yfirlitinu';
  @override
  String get kindInOverviewHint => 'Reitur í nýjum verkefnum af þessari gerð.';
  @override
  String get kindInProjects => 'Einnig í verkefnum sem eru til';
  @override
  String get kindInProjectsHint => 'Reiturinn fer aftast í yfirlit þeirra.';
  @override
  String get fieldNameHint => 'Það sem þú lest á blaði minnispunktsins.';
  @override
  String get fieldTextHint => 'Nokkur orð, eins og þú skrifar þau.';
  @override
  String get fieldNumberHint => 'Tala, til að bera saman og raða.';
  @override
  String get fieldDateHint => 'Dagur í dagatalinu.';
  @override
  String get fieldStoryDateHint => 'Dagur sögunnar, í hennar eigin dagatali.';
  @override
  String get fieldBooleanHint => 'Já eða nei, með reit til að haka við.';
  @override
  String get fieldPictureHint => 'Mynd úr safninu, sýnd á blaðinu.';
  @override
  String get fieldFileHint => 'Skrá úr safninu, opnuð af blaðinu.';
  @override
  String get fieldChoiceHint =>
      'Fyrir stöðu, hlutverk, forgang: alltaf sömu gildin, til að telja og '
      'setja í dálka.';
  @override
  String get fieldLinkHint => 'Annar minnispunktur, einni snertingu frá.';
  @override
  String get fieldLinksHint =>
      'Nokkrir minnispunktar, hver einni snertingu frá.';
  @override
  String get fieldChoicesHint => 'Dálkar og talningar fylgja þessari röð.';
  @override
  String get fieldChoiceAdd => 'Bæta við gildi';
  @override
  String get fieldListHint => 'Við hlið titilsins, í lista minnispunktanna.';
  @override
  String get fieldTimelineHint => 'Á spjaldi síns dags: það þarf dagsetningu.';
  @override
  String get fieldWhiteboardHint =>
      'Undir titlinum, þegar minnispunkturinn er á töflu.';
  @override
  String get fieldSheetHint => 'Á blaði minnispunktsins sést það alltaf.';
  @override
  String get fieldExample => 'Hvernig það lítur út í minnispunktinum';
  @override
  String get fieldWritten => 'Hvernig það er skrifað í minnispunktinn';
  @override
  String get typeIntro => 'Hvað er verkefnisgerð?';
  @override
  String get typeIntroOverview => 'Reitirnir sem nýtt verkefni opnast með.';
  @override
  String get typeIntroKinds => 'Tegundir minnispunkta';
  @override
  String get typeIntroKindsHint =>
      'Atriði, persónur, staðir: það sem þú þarft.';
  @override
  String get typeIntroFieldsHint => 'Hvað þú skráir um hvern og hvar það sést.';
  @override
  String get guideOpen => 'Opna leiðbeiningarnar';
  @override
  String get projectKindAdd => 'Bæta við gerð minnismiða';
  @override
  String get projectTypeNews => 'Nýtt í tegund forritsins';
  @override
  String get projectTypeNewsAbout =>
      'Þessi tegund er afrit. Það sem hakað er við bætist við og ekkert annað '
      'breytist.';
  @override
  String get fieldStoryDate => 'dagsetning í sögunni';
  @override
  String get fieldPicture => 'mynd';
  @override
  String get fieldFile => 'skrá';
  @override
  String get fileFromDevice => 'Úr þessu tæki…';
  @override
  String get fieldChoice => 'val';
  @override
  String get fieldLink => 'tengill á minnismiða';
  @override
  String get fieldLinks => 'tenglar á minnismiða';
  @override
  String get fieldChoices => 'Gildi, eitt í hverri línu';
  @override
  String get fieldLinkAny => 'Hvaða minnismiði sem er';
  @override
  String get fieldShownIn => 'Einnig sýnt í';
  @override
  String get fieldRenameNotes => 'Endurnefna hann líka í minnismiðunum?';
  @override
  String get projectPartOf => 'Hluti af';
  @override
  String get overviewMisplaced =>
      'Hluti af sjálfu sér eða af verkefni sem er ekki til';
  @override
  String get overviewLoose => 'Minnisblöð utan kafla';
  @override
  String get overviewAlone => 'Persónur án senu';
  @override
  String get manuscriptSceneTitles => 'Titlar minnisblaða';
  @override
  String get manuscriptGone => 'Minnisblöð sem eru horfin';
  @override
  String get storyRealCalendar => 'Raunverulegt dagatal';
  @override
  String get storyNewCalendar => 'Nýtt dagatal';
  @override
  String get storyMainCalendar => 'Aðaldagatal';
  @override
  String get storyMakeMain => 'Gera að aðaldagatali';
  @override
  String get storyOtherCalendar =>
      'Leið til að lesa dagsetningu og skrifa hana: minnismiðarnir halda '
      'dagsetningu aðaldagatalsins.';
  @override
  String get storyMonths => 'Mánuðir';
  @override
  String get storyAddMonth => 'Bæta við mánuði';
  @override
  String get storyMonthBroken => 'Fjölda daga vantar';
  @override
  String get storyDays => 'Dagar';
  @override
  String get storyLeapDays => 'Hlaupdagar';
  @override
  String get storyLeapEvery => 'Á hve margra ára fresti';
  @override
  String get storyWeek => 'Vikudagar';
  @override
  String get storyEra => 'Á eftir árinu';
  @override
  String get storyEraBefore => 'Fyrir fyrsta árið';
  @override
  String get storyFirstDay => 'Fyrsti dagur þess er';
  @override
  String get storySharedDay => 'Gefa upp sameiginlegan dag';
  @override
  String get storySameDays => 'Sömu dagar í báðum';
  @override
  String get storyTime => 'Tími';
  @override
  String get storyOutside => 'Dagsetningar sem dagatalið hefur ekki';
  @override
  String get storyDatesMoved => 'Þessar dagsetningar myndu eiga við annan dag';
  @override
  String get storyDatesLeave => 'Láta dagsetningarnar vera';
  @override
  String get storyDatesMove => 'Færa dagsetningarnar';
  @override
  String get timelineTitle => 'Tímalína';
  @override
  String get timelineChronology => 'Atburðarás';
  @override
  String get timelinePlot => 'Flétta';
  @override
  String get timelineCompact => 'Þjappað';
  @override
  String get timelineToScale => 'Í kvarða';
  @override
  String get timelineOutOfOrder => 'Sagt utan raðar';
  @override
  String get timelineNoDate => 'Án dagsetningar';
  @override
  String get timelineAbout =>
      'Gefðu minnismiða dagsetningu og hann er hér, í þeirri röð sem '
      'hlutirnir gerast.';
  @override
  String get timelineChanged =>
      'Ekki gert: minnismiðinn hefur breyst. Reyndu aftur.';
  @override
  String get timelineBoth => 'Atburðarás og flétta';
  @override
  String get timelinePresent => 'Viðstödd';
  @override
  String get timelineTwice => 'Í tveimur senum í einu';
  @override
  String get timelineSetTime => 'Setja tíma';
  @override
  String get timelineRows => 'Raðir…';
  @override
  String get timelineAllRows => 'Allar';
  @override
  String get novelUntil => 'Þar til';
  @override
  String get novelWhen => 'Hvenær';
  @override
  String get novelPov => 'Sjónarhorn';
  @override
  String get novelStatus => 'Staða';
  @override
  String get novelPortrait => 'Andlitsmynd';
  @override
  String get novelRole => 'Hlutverk';
  @override
  String get novelAge => 'Aldur';
  @override
  String get novelBorn => 'Fæðing';
  @override
  String get novelHome => 'Býr í';
  @override
  String get novelWants => 'Vill';
  @override
  String get novelFears => 'Óttast';
  @override
  String get novelTies => 'Tengsl';
  @override
  String get novelPicture => 'Mynd';
  @override
  String get novelIdea => 'Hugmynd';
  @override
  String get novelDraft => 'Uppkast';
  @override
  String get novelRevision => 'Endurskoðun';
  @override
  String get novelDone => 'Lokið';
  @override
  String get novelProtagonist => 'Aðalpersóna';
  @override
  String get novelAlly => 'Bandamaður';
  @override
  String get novelAntagonist => 'Andstæðingur';
  @override
  String get novelSpeaks => 'Talsmáti';
  @override
  String get novelChanges => 'Hvað breytist';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name" þarf stillingar sínar undir sér, til dæmis label: Nafn';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'óþekkt gerð reits „$name"; gerðirnar eru: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'óþekkt stilling „$name"; reitur hefur: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: þarf lista, til dæmis [a, b]';
  @override
  String get newWhiteboardHere => 'Ný tafla hér';
  @override
  String get newWhiteboardTitle => 'Ný tafla';
  @override
  String get newWhiteboardDefault => 'Taflan mín';
  @override
  String get whiteboardChangedSize => 'Stærð breytt';
  @override
  String get whiteboardChangedText => 'Texta breytt';
  @override
  String get whiteboardChangedColor => 'Lit breytt';
  @override
  String get whiteboardChangedName => 'Endurnefnt';
  @override
  String get whiteboardChangedFile => 'Önnur skrá';
  @override
  String get whiteboardChangedPart => 'Annar hluti skrárinnar';
  @override
  String get whiteboardChangedAddress => 'Annað veffang';
  @override
  String get whiteboardChangedBackground => 'Bakgrunni breytt';
  @override
  String get whiteboardChangedKind => 'Önnur gerð spjalds';
  @override
  String get whiteboardChangedOther => 'Öðrum atriðum breytt';
  @override
  String get whiteboardChangedLabel => 'Merkingu breytt';
  @override
  String get whiteboardChangedCards => 'Á milli annarra spjalda';
  @override
  String get whiteboardChangedEnds => 'Hliðum eða endum breytt';
  @override
  String get whiteboardEmpty => 'Þessi tafla er tóm.';
  @override
  String get whiteboardUnreadable => 'Ekki tókst að lesa þessa töflu.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: texta var breytt á tveimur stöðum. Báðir eru geymdir, hlið við '
      'hlið.';
  @override
  String get whiteboardChangedOnDisk =>
      'Annað forrit breytti þessari töflu. Sú útgáfa er geymd í ferlinum.';
  @override
  String get whiteboardSaveFailed =>
      'Ekki tókst að vista þessa töflu. Niman reynir aftur.';
  @override
  String get whiteboardGone =>
      'Þessi tafla er ekki lengur á diskinum. Innihald hennar er geymt hér.';
  @override
  String get whiteboardSaveAgain => 'Vista aftur';
  @override
  String get whiteboardAddText => 'Bæta við textaspjaldi';
  @override
  String get whiteboardFit => 'Laga að skjánum';
  @override
  String get whiteboardCards => 'Spjöld';
  @override
  String get whiteboardArrows => 'Örvar';
  @override
  String get whiteboardTurnUndoNotice =>
      'Spjaldið er aftur texti; minnisblaðið er áfram í safninu.';
  @override
  String get whiteboardIdTwice =>
      'Ekki breytt: annað spjald eða önnur ör í skránni hefur sama auðkenni.';
  @override
  String get whiteboardOutsideGroups => 'Utan hópa';
  @override
  String get whiteboardNoteMissing => 'Minnisblað fannst ekki';
  @override
  String get whiteboardLookFor => 'Leita að því';
  @override
  String whiteboardInGroup(String group) => 'Í hópi: $group';
  @override
  String whiteboardArrowTo(String names) => 'Ör að: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Ör frá: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Ör í báðar áttir: $names';
  @override
  String whiteboardArrowLine(String names) => 'Lína að: $names';
  @override
  String get whiteboardConnectCard => 'Tengja við annað spjald';
  @override
  String get whiteboardMoveToGroup => 'Færa í annan hóp';
  @override
  String get whiteboardAddToGroup => 'Bæta við spjaldi hér';
  @override
  String get whiteboardAddHere => 'Bæta við á miðjan skjáinn';
  @override
  String get whiteboardAddLibraryNote => 'Minnisblað eða skrá úr safninu';
  @override
  String get whiteboardAddSystemFile => 'Mynd eða skrá';
  @override
  String get whiteboardAddFromLibrary => 'Bæta við minnisblaði eða skrá';
  @override
  String get whiteboardFindFile => 'Leita að minnisblöðum og skrám';
  @override
  String get whiteboardAlreadyHere => 'Þegar á þessari töflu';
  @override
  String get whiteboardEditText => 'Breyta textanum';
  @override
  String get whiteboardFileMissing => 'Skrá fannst ekki';
  @override
  String get whiteboardKindText => 'Texti';
  @override
  String get whiteboardKindNote => 'Minnisblað';
  @override
  String get whiteboardKindPicture => 'Mynd';
  @override
  String get whiteboardKindBook => 'Bók';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Myndasaga';
  @override
  String get whiteboardKindAudio => 'Hljóð';
  @override
  String get whiteboardKindVideo => 'Myndband';
  @override
  String get whiteboardKindWhiteboard => 'Tafla';
  @override
  String get whiteboardKindFile => 'Skrá';
  @override
  String get whiteboardKindPage => 'Vefsíða';
  @override
  String get whiteboardKindGroup => 'Hópur';
  @override
  String get whiteboardKindOther => 'Spjald';
  @override
  String get whiteboardEmptyText => 'Tómur texti';
  @override
  String get whiteboardUnnamedGroup => 'Hópur án nafns';
  @override
  String get whiteboardOpenAddressTitle => 'Opna með öðru forriti?';
  @override
  String get whiteboardOpenAddressBody =>
      'Þetta veffang er ekki vefsíða. Annað forrit opnar það:';
  @override
  String get whiteboardConnectPrompt => 'Ýttu á spjaldið sem örin liggur að';
  @override
  String get whiteboardAddCard => 'Bæta við';
  @override
  String get whiteboardGroupName => 'Nafn hópsins';
  @override
  String get whiteboardArrowLabel => 'Merking örvarinnar';
  @override
  String whiteboardArrowFromTo(String from, String to) => 'Ör: „$from“ → „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Oddur í upphafi';
  @override
  String get whiteboardArrowHeadEnd => 'Oddur í enda';
  @override
  String get whiteboardConnect => 'Tengja';
  @override
  String whiteboardConnectFrom(String name) => 'Frá: „$name“';
  @override
  String get whiteboardBringToFront => 'Færa fremst';
  @override
  String get whiteboardSendToBack => 'Færa aftast';
  @override
  String get whiteboardTurnIntoNote => 'Breyta í minnisblað';
  @override
  String get whiteboardCopyCards => 'Afrita spjöldin';
  @override
  String get whiteboardPaste => 'Líma';
  @override
  String get whiteboardColorCyan => 'Blágrænn';
  @override
  String get whiteboardChooseText => 'Velja textann';
  @override
  String whiteboardTextsTwice(int count) => 'Textar geymdir tvisvar: $count';
  @override
  String whiteboardChosen(int count) => 'Valið: $count';
  @override
  String get whiteboardFirstText => 'Fyrri texti';
  @override
  String get whiteboardSecondText => 'Seinni texti';
  @override
  String get whiteboardMergedAlready => 'Þegar sameinað';
  @override
  String get whiteboardFromElsewhere => 'Annars staðar frá';
  @override
  String get whiteboardExportPdf => 'Flytja út sem PDF';
  @override
  String get whiteboardZoomTo100 => 'Aðdráttur í 100%';
  @override
  String get whiteboardNameNewNote => 'Nafn minnisblaðsins';
  @override
  String get whiteboardWebAddress => 'Veffang síðunnar';
  @override
  String get whiteboardSelectionLabel => 'Það sem er valið';
  @override
  String get kanbanColumnTodo => 'Á döfinni';
  @override
  String get kanbanColumnDoing => 'Í vinnslu';
  @override
  String get kanbanColumnDone => 'Lokið';
  @override
  String get showKanbanTooltip => 'Sýna töfluna';
  @override
  String get kanbanAddCard => 'Bæta við spjaldi';
  @override
  String get kanbanAddColumn => 'Bæta við dálki';
  @override
  String get kanbanCardHint => 'Titill spjalds';
  @override
  String get kanbanColumnHint => 'Heiti dálks';
  @override
  String get kanbanCardActions => 'Aðgerðir spjalds';
  @override
  String get kanbanColumnActions => 'Aðgerðir dálks';
  @override
  String get kanbanDeleteColumn => 'Eyða dálki';
  @override
  String get kanbanMoveLeft => 'Færa til vinstri';
  @override
  String get kanbanMoveRight => 'Færa til hægri';
  @override
  String get kanbanMoveUp => 'Færa upp';
  @override
  String get kanbanMoveDown => 'Færa niður';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Spjald $position af $total, dálkur $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Fært í $column, staða $position af $total';
  @override
  String get kanbanMoveTo => 'Færa í…';
  @override
  String get kanbanLongPressHint => 'Haltu spjaldi inni til að færa það';
  @override
  String get kanbanEmptyColumn => 'Engin spjöld í þessum dálki';
  @override
  String get kanbanEditCard => 'Breyta spjaldi';
  @override
  String get kanbanSetLimit => 'Setja kortamörk…';
  @override
  String get kanbanClearLimit => 'Fjarlægja mörkin';
  @override
  String get kanbanLimitHint => 'Hámarksfjöldi korta í dálkinum';
  @override
  String get kanbanCollapseColumn => 'Fella dálk saman';
  @override
  String get kanbanExpandColumn => 'Opna dálk';
  @override
  String get kanbanUnsorted => 'Án dálks';
  @override
  String get kanbanQueryNoColumns =>
      'Bættu lista columns: við frontmatter til að ákveða dálka töflunnar.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Engin minnismiði er enn með merkið #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Opna $path';
  @override
  String get tasksForNoteTitle => 'Verkefni fyrir þennan minnispunkt';
  @override
  String get tasksForNoteEmpty => 'Ekkert verkefni vísar á þennan minnispunkt';
  @override
  String get tasksForNoteNew => 'Nýtt verkefni';
  @override
  String get tasksForNoteNewHere => 'Nýtt verkefni fyrir þennan minnispunkt';
  @override
  String get moveToTasks => 'Færa í verkefni';
  @override
  String get moveToTasksConfirm => 'Færa';
  @override
  String get movedToTasksOne => 'Fært í verkefni';
  @override
  String movedToTasks(int n) => '$n fært í verkefni';
  @override
  String get moveToTasksHasSubItems => 'Hefur undirliði — færðu þá fyrst';
  @override
  String get moveToTasksNeedsItem => 'Settu bendilinn á lið með gátreit';
  @override
  String get moveToTasksSubtitle =>
      'Breytir liðum með gátreit í verkefni og tekur þá úr minnispunktinum';
  @override
  String get todoBlockTitle => 'Verkefni';
  @override
  String get todoBlockLinkedHere => 'tengd hingað';
  @override
  String todoBlockLinkedTo(String note) => 'tengd við $note';
  @override
  String todoBlockProject(String name) => 'verkefni $name';
  @override
  String todoBlockContext(String name) => 'samhengi $name';
  @override
  String todoBlockTag(String name) => 'merki $name';
  @override
  String viewNot(String what) => 'ekki $what';
  @override
  String viewWith(String what) => 'með „$what“';
  @override
  String viewWithout(String what) => 'án „$what“';
  @override
  String get todoBlockDueOverdue => 'komin fram yfir skiladag';
  @override
  String get todoBlockDueToday => 'skiladagur í dag';
  @override
  String todoBlockDueWithin(int days) => 'skiladagur innan $days daga';
  @override
  String todoBlockDueOn(String date) => 'skiladagur $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'skiladagur frá $from til $to';
  @override
  String todoBlockPriority(String range) => 'forgangur $range';
  @override
  String get todoBlockDoneOnly => 'lokið';
  @override
  String get todoBlockOpenAndDone => 'opin og kláruð';
  @override
  String get todoBlockSortPriority => 'eftir forgangi';
  @override
  String get todoBlockSortFile => 'í röð skrárinnar';
  @override
  String todoBlockUnknownKey(String key) => 'Óþekktur lykill $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Óþekktur lykill $key — áttirðu við $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Ekki er hægt að lesa “$value” fyrir $key. Búist var við: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key þarf gildi';
  @override
  String get todoBlockNoColon => 'Búist var við “lykill: gildi”';
  @override
  String todoBlockRepeatedKey(String key) => '$key er gefinn tvisvar';
  @override
  String todoBlockLine(int n) => 'Lína $n í blokkinni';
  @override
  String todoBlockNoNote(String name) => 'Engin minnispunktur passar við $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Margir minnispunktar passa við $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'daglega' : 'á $n daga fresti';
  @override
  String recurWeeks(int n) => n == 1 ? 'vikulega' : 'á $n vikna fresti';
  @override
  String recurMonths(int n) => n == 1 ? 'mánaðarlega' : 'á $n mánaða fresti';
  @override
  String recurYears(int n) => n == 1 ? 'árlega' : 'á $n ára fresti';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'á virkum dögum' : 'á $n virkra daga fresti';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'síðasti'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, frá skiladegi';
  @override
  String get todoRepeat => 'Endurtaka';
  @override
  String get todoRepeatNever => 'Aldrei';
  @override
  String get todoRepeatCustom => 'Sérsniðið…';
  @override
  String get recurEvery => 'Á';
  @override
  String get recurUnitDays => 'Dagar';
  @override
  String get recurUnitWeeks => 'Vikur';
  @override
  String get recurUnitMonths => 'Mánuðir';
  @override
  String get recurUnitYears => 'Ár';
  @override
  String get recurFromDueDate => 'Frá skiladegi';
  @override
  String get recurFromCompletion => 'Frá lokum';

  @override
  String get settingsSectionDictionaries => 'Orðabækur';

  @override
  String get dictionariesIntro =>
      'Merkingar eru flettar upp í orðabókum sem eru geymdar á þessu tæki, '
      'einni fyrir hvert tungumál. Uppflettingar fara aldrei á netið.';

  @override
  String get dictionariesInstalled => 'Uppsettar';

  @override
  String get dictionariesDownload => 'Sækja orðabók';

  @override
  String get dictionariesSearchHint => 'Leita að tungumáli';

  @override
  String get dictionariesNoneInstalled => 'Engin orðabók er uppsett ennþá.';

  @override
  String get dictionariesUnavailable =>
      'Engar orðabækur eru tiltækar til niðurhals ennþá.';

  @override
  String get dictionariesNoMatch => 'Ekkert tungumál passar við leitina.';

  @override
  String get dictionariesAllInstalled =>
      'Allar tiltækar orðabækur eru uppsettar.';

  @override
  String dictionaryDefinitions(String language) => 'Skilgreiningar: $language';

  @override
  String dictionaryServes(String languages) => 'Fyrir $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Eyða orðabókinni fyrir $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Losar $size. Þú getur sótt hana aftur.';

  @override
  String get dictionaryUnpacking => 'Pakka upp…';

  @override
  String dictionaryIndexing(int percent) => 'Býr til vísi… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Ekki hægt að nota: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Ekki tókst að eyða orðabókinni fyrir $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Tungumál PDF-skjals';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF-skjal segir ekki á hvaða tungumáli það er, svo fyrsta '
      'stafsetningartungumál bókasafnsins er notað þar til þú breytir því í '
      'merkingarspjaldinu. Valið er munað fyrir þá skrá.';

  @override
  String get dictionaryNotice =>
      'Orðabækurnar eru í gagnamöppu forritsins, ekki í bókasafninu: þær '
      'samstillast ekki og eru ekki minnismiðar. Vísir orðabókar byggist upp '
      'aftur af sjálfu sér ef honum er eytt.';

  @override
  String get dictionaryLicense =>
      'Textar frá Wiktionary, CC BY-SA 4.0 og GFDL, unnir út með wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Ekki tókst að búa til vísinn: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Merking';

  @override
  String get lookUpSelectWord => 'Veldu orð til að fletta því upp';

  @override
  String get lookUpCopy => 'Afrita skilgreininguna';

  @override
  String get lookUpAnnotate => 'Skrá athugasemd með skilgreiningunni';

  @override
  String get lookUpLanguageTitle => 'Fletta upp í';

  @override
  String get lookUpBack => 'Aftur í fyrri uppflettingu';

  @override
  String lookUpFromForm(String form) => 'Úr „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Úr „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags af „$lemma“';

  @override
  String lookUpFormOfPlain(String lemma) => 'Beygingarmynd af „$lemma“';

  @override
  String get lookUpForms => 'Beygingarmyndir';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Einnig ritað „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Skilgreining á ensku';

  @override
  String get lookUpDidYouMean => 'Áttirðu við';

  @override
  String get lookUpNearby => 'Nálægar færslur';

  @override
  String lookUpNoDefinition(String language) =>
      '$language · engin skilgreining';

  @override
  String lookUpNotFound(String language) =>
      'Í orðabókinni $language er engin færsla fyrir þetta og engin mynd sem '
      'leiða má það af.';

  @override
  String lookUpNoPack(String language) =>
      'Engin orðabók fyrir $language er í þessu tæki.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Sækja $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'eða skipta um tungumál';

  @override
  String lookUpNoPackOffered(String language) =>
      'Orðabók fyrir $language er ekki enn tiltæk til niðurhals.';

  @override
  String lookUpUnavailable(String language) =>
      'Ekki er hægt að nota orðabókina fyrir $language.';

  @override
  String get lookUpOpenSettings => 'Opna orðabækur í stillingum';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'nafnorð',
    'name': 'sérnafn',
    'verb': 'sagnorð',
    'adj': 'lýsingarorð',
    'adv': 'atviksorð',
    'pron': 'fornafn',
    'det': 'ákvæðisorð',
    'prep': 'forsetning',
    'postp': 'eftirsetning',
    'conj': 'samtenging',
    'intj': 'upphrópun',
    'num': 'töluorð',
    'article': 'greinir',
    'particle': 'smáorð',
    'prefix': 'forskeyti',
    'suffix': 'viðskeyti',
    'phrase': 'orðasamband',
    'proverb': 'málsháttur',
    'abbrev': 'skammstöfun',
    'contraction': 'samdráttur',
    'masculine': 'karlkyn',
    'feminine': 'kvenkyn',
    'neuter': 'hvorugkyn',
    'common': 'samkyn',
    'singular': 'eintala',
    'plural': 'fleirtala',
    'dual': 'tvítala',
    'first-person': 'fyrsta persóna',
    'second-person': 'önnur persóna',
    'third-person': 'þriðja persóna',
    'present': 'nútíð',
    'past': 'þátíð',
    'future': 'framtíð',
    'imperfect': 'ófullkomin þátíð',
    'preterite': 'einföld þátíð',
    'participle': 'lýsingarháttur',
    'infinitive': 'nafnháttur',
    'gerund': 'gerúndíum',
    'indicative': 'framsöguháttur',
    'subjunctive': 'viðtengingarháttur',
    'conditional': 'skilyrðisháttur',
    'imperative': 'boðháttur',
    'comparative': 'miðstig',
    'superlative': 'efsta stig',
    'diminutive': 'smækkunarmynd',
    'nominative': 'nefnifall',
    'accusative': 'þolfall',
    'genitive': 'eignarfall',
    'dative': 'þágufall',
    'definite': 'ákveðinn',
    'indefinite': 'óákveðinn',
    'active': 'germynd',
    'passive': 'þolmynd',
    'alternative': 'afbrigði',
  };

  @override
  String get shortcutReaderSection => 'Lestur bóka og PDF-skjala';

  @override
  String get diagramBuilderTitleFlowchart => 'Nýtt flæðirit';
  @override
  String get diagramBuilderTitleSequence => 'Nýtt runurit';
  @override
  String get diagramBuilderTitlePie => 'Nýtt skífurit';
  @override
  String get diagramBuilderTitleMindMap => 'Nýtt hugarkort';
  @override
  String get diagramBuilderEditTitleMindMap => 'Breyta hugarkorti';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Hugarkort. Efnisatriði: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Bæta við efnisatriði undir þessu';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Bæta við efnisatriði við hlið þessa';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Eyða þessu efnisatriði?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Ef því er eytt eyðast líka efnisatriðin undir því: $count.';
  @override
  String get diagramBuilderShapePlain => 'Engin útlína';
  @override
  String get diagramBuilderShapeCloud => 'Ský';
  @override
  String get diagramBuilderShapeBang => 'Sprenging';
  @override
  String get diagramBuilderTitleGantt => 'Nýtt Gantt-rit';
  @override
  String get diagramBuilderEditTitleGantt => 'Breyta Gantt-riti';
  @override
  String diagramBuilderSummaryGantt(int tasks) => 'Gantt-rit. Verk: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Bættu við verki til að sjá ritið.';
  @override
  String get diagramBuilderAddTask => 'Verk';
  @override
  String get diagramBuilderAddTaskAfter => 'Bæta við verki á eftir þessu';
  @override
  String get diagramBuilderTaskStarts => 'Hefst';
  @override
  String get diagramBuilderTaskEnds => 'Lýkur';
  @override
  String get diagramBuilderTaskPrevious => 'Þegar því fyrra lýkur';
  @override
  String get diagramBuilderTaskOnDate => 'Á dagsetningu';
  @override
  String diagramBuilderTaskUntil(String name) => 'Þar til hefst: $name';
  @override
  String get diagramBuilderTaskLasts => 'Tekur';
  @override
  String get diagramBuilderTaskHours => 'Klukkustundir';
  @override
  String get diagramBuilderTaskMinutes => 'Mínútur';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Skrifaðu hana sem $format';
  @override
  String get diagramBuilderTaskProgress => 'Framvinda';
  @override
  String get diagramBuilderTaskPlanned => 'Áætlað';
  @override
  String get diagramBuilderTaskActive => 'Í gangi';
  @override
  String get diagramBuilderTaskDone => 'Lokið';
  @override
  String get diagramBuilderTaskCritical => 'Mikilvægt';
  @override
  String get diagramBuilderTaskMilestone => 'Áfangi';
  @override
  String get diagramBuilderDaysOff => 'Frídagar';
  @override
  String get diagramBuilderDayOff => 'Dagsetning';
  @override
  String get diagramBuilderAxisFormat => 'Dagsetningar á ásnum';
  @override
  String get diagramBuilderTitleTimeline => 'Ný tímalína';
  @override
  String get diagramBuilderEditTitleTimeline => 'Breyta tímalínu';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Tímalína. Tímabil: $periods. Atburðir: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Bættu við tímabili til að sjá tímalínuna.';
  @override
  String get diagramBuilderAddPeriod => 'Tímabil';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Eyða þessu tímabili?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Ef því er eytt eyðast líka atburðir þess: $count.';
  @override
  String get diagramBuilderTitleState => 'Nýtt stöðurit';
  @override
  String get diagramBuilderEditTitleState => 'Breyta stöðuriti';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Stöðurit. Stöður: $states. Örvar: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Bættu við stöðu til að sjá ritið.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stöður $count';
  @override
  String get diagramBuilderAddState => 'Staða';
  @override
  String get diagramBuilderAddStateAfter => 'Bæta við stöðu á eftir þessari';
  @override
  String get diagramBuilderAddStateBeside => 'Bæta við stöðu við hlið þessarar';
  @override
  String get diagramBuilderShapeStart => 'Upphaf';
  @override
  String get diagramBuilderShapeEnd => 'Endir';
  @override
  String get diagramBuilderShapeFork => 'Skipting eða sameining';
  @override
  String get diagramBuilderNoStates =>
      'Engar stöður enn. Bættu við einni hér að neðan.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Engar örvar enn. Tengdu tvær stöður með Ör.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Eyða þessari stöðu?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stöður í honum: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Engir hópar enn. Hópur er staða sem inniheldur aðrar.';
  @override
  String diagramBuilderNoteOn(String name) => 'Athugasemd við: $name';
  @override
  String get diagramBuilderClose => 'Loka';
  @override
  String get diagramBuilderInsert => 'Setja inn';
  @override
  String get diagramBuilderDiscardTitle => 'Henda þessu riti?';
  @override
  String get diagramBuilderDiscardBody =>
      'Það sem þú gerðir hér er ekki enn í minnispunktinum.';
  @override
  String get diagramBuilderDiscard => 'Henda';
  @override
  String get diagramBuilderKeepEditing => 'Halda áfram að breyta';
  @override
  String get diagramBuilderPreviewCaption =>
      'Teiknað af Niman, eins og það birtist í minnispunktinum';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-texti';
  @override
  String get diagramBuilderFit => 'Laga að sýn';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Flæðirit. Skref: $steps. Örvar: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Runurit. Þátttakendur: $participants. Skilaboð og athugasemdir: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) => 'Skífurit. Sneiðar: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Bættu við skrefi til að sjá flæðiritið.';
  @override
  String get diagramBuilderEmptySequence =>
      'Bættu við þátttakanda til að sjá ritið.';
  @override
  String get diagramBuilderEmptyPie =>
      'Bættu við sneið með gildi yfir núlli til að sjá skífuritið.';
  @override
  String get diagramBuilderCannotDraw => 'Þetta er ekki hægt að teikna enn.';
  @override
  String get diagramBuilderMore => 'Fleiri aðgerðir';
  @override
  String get diagramBuilderDragHandle => 'Dragðu til að endurraða';
  @override
  String get diagramBuilderLabel => 'Merkimiði';
  @override
  String get diagramBuilderText => 'Texti';
  @override
  String get diagramBuilderFrom => 'Frá';
  @override
  String get diagramBuilderTo => 'Til';
  @override
  String get diagramBuilderTitle => 'Titill';
  @override
  String get diagramBuilderShowValues => 'Sýna gildi';
  @override
  String get diagramBuilderSlices => 'Sneiðar';
  @override
  String diagramBuilderTotal(String total) => '$total alls';
  @override
  String get diagramBuilderAddSlice => 'Sneið';
  @override
  String get diagramBuilderValue => 'Gildi';
  @override
  String get diagramBuilderValueDown => 'Lækka gildi';
  @override
  String get diagramBuilderValueUp => 'Hækka gildi';
  @override
  String get diagramBuilderValueInvalid => 'Sláðu inn tölu yfir núlli';
  @override
  String get diagramBuilderDirection => 'Stefna';
  @override
  String get diagramBuilderDirectionDown => 'Niður';
  @override
  String get diagramBuilderDirectionRight => 'Hægri';
  @override
  String get diagramBuilderDirectionUp => 'Upp';
  @override
  String get diagramBuilderDirectionLeft => 'Vinstri';
  @override
  String diagramBuilderStepsTab(int count) => 'Skref $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Örvar $count';
  @override
  String get diagramBuilderAddStep => 'Skref';
  @override
  String get diagramBuilderAddChoice => 'Val';
  @override
  String get diagramBuilderAddArrow => 'Ör';
  @override
  String get diagramBuilderShape => 'Lögun';
  @override
  String get diagramBuilderShapeBox => 'Kassi';
  @override
  String get diagramBuilderShapeRounded => 'Ávalur kassi';
  @override
  String get diagramBuilderShapePill => 'Hylki';
  @override
  String get diagramBuilderShapeChoice => 'Val';
  @override
  String get diagramBuilderShapeCircle => 'Hringur';
  @override
  String get diagramBuilderNoSteps =>
      'Engin skref enn. Bættu einu við hér að neðan.';
  @override
  String get diagramBuilderNoArrows =>
      'Engar örvar enn. Tengdu tvö skref með Ör.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Eyða þessu skrefi?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Ef því er eytt eyðast líka örvarnar sem snerta það: $arrows.';
  @override
  String get diagramBuilderEdit => 'Breyta';
  @override
  String get diagramBuilderNewArrow => 'Ný ör';
  @override
  String get diagramBuilderEditArrow => 'Breyta ör';
  @override
  String get diagramBuilderSwap => 'Víxla frá og til';
  @override
  String get diagramBuilderLine => 'Lína';
  @override
  String get diagramBuilderLineSolid => 'Heil';
  @override
  String get diagramBuilderLineDotted => 'Punktalína';
  @override
  String get diagramBuilderLineThick => 'Þykk';
  @override
  String get diagramBuilderLineHidden => 'Falin';
  @override
  String get diagramBuilderEnds => 'Endar';
  @override
  String get diagramBuilderEndsArrow => 'Ör';
  @override
  String get diagramBuilderEndsBoth => 'Báðar leiðir';
  @override
  String get diagramBuilderEndsNone => 'Engin';
  @override
  String get diagramBuilderEndsCircle => 'Hringur';
  @override
  String get diagramBuilderEndsCross => 'Kross';
  @override
  String get diagramBuilderArrowAdd => 'Bæta við ör';
  @override
  String get diagramBuilderArrowSave => 'Vista';
  @override
  String get diagramBuilderAddAfter => 'Bæta við skrefi á eftir þessu';
  @override
  String get diagramBuilderAddBeside => 'Bæta við skrefi við hlið þessa';

  @override
  String get diagramBuilderDrawingTab => 'Teikning';

  @override
  String get diagramBuilderListTab => 'Listi';

  @override
  String get diagramBuilderDragToConnect => 'Dragðu til að tengja';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Bæta við þátttakanda á eftir þessum';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Tvöfaldur hringur';
  @override
  String get diagramBuilderShapeSubroutine => 'Undirferli';
  @override
  String get diagramBuilderShapeDatabase => 'Gagnagrunnur';
  @override
  String get diagramBuilderShapeHexagon => 'Sexhyrningur';
  @override
  String get diagramBuilderShapeFlag => 'Fáni';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Samsíðungur sem hallar til hægri';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Samsíðungur sem hallar til vinstri';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapisa';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapisa á hvolfi';
  @override
  String get diagramBuilderColour => 'Litur';
  @override
  String get diagramBuilderColourNone => 'Enginn';
  @override
  String get diagramBuilderColourGrey => 'Grár';
  @override
  String get diagramBuilderColourRed => 'Rauður';
  @override
  String get diagramBuilderColourOrange => 'Appelsínugulur';
  @override
  String get diagramBuilderColourYellow => 'Gulur';
  @override
  String get diagramBuilderColourGreen => 'Grænn';
  @override
  String get diagramBuilderColourTeal => 'Blágrænn';
  @override
  String get diagramBuilderColourBlue => 'Blár';
  @override
  String get diagramBuilderColourPurple => 'Fjólublár';
  @override
  String get diagramBuilderColourOther => 'Annar…';
  @override
  String get diagramBuilderColourCustom => 'Sérsniðinn';
  @override
  String diagramBuilderColourClass(String name) => 'Klasi: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Hópar $count';
  @override
  String get diagramBuilderGroup => 'Hópur';
  @override
  String get diagramBuilderGroupNone => 'Enginn hópur';
  @override
  String get diagramBuilderGroupNew => 'Nýr hópur';
  @override
  String diagramBuilderGroupSteps(int count) => 'Skref í honum: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Engir hópar enn. Hópur er rammi með titli utan um nokkur skref.';
  @override
  String get diagramBuilderDirectionAsChart => 'Eins og ritið';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Fjarlægja þennan hóp?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Það sem er í honum helst. Örvarnar sem snerta hópinn eyðast líka: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Eyða einhverjum örvum?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Ör getur ekki snert tóman hóp né tengt hóp við það sem er í honum. '
      'Örvar sem eyðast: $arrows.';
  @override
  String get diagramBuilderKept => 'Haldið eins og það er skrifað';
  @override
  String diagramBuilderKeptAfter(String name) => 'Á eftir: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Í byrjun';
  @override
  String get diagramBuilderBlock => 'Blokk';
  @override
  String get diagramBuilderBlockAlt => 'Valkostir';
  @override
  String get diagramBuilderBlockOpt => 'Valfrjálst';
  @override
  String get diagramBuilderBlockLoop => 'Lykkja';
  @override
  String get diagramBuilderBlockPar => 'Samhliða';
  @override
  String get diagramBuilderBlockCritical => 'Mikilvægt';
  @override
  String get diagramBuilderBlockBreak => 'Rof';
  @override
  String get diagramBuilderBlockRect => 'Litaður bakgrunnur';
  @override
  String get diagramBuilderBlockSection => 'Hluti';
  @override
  String get diagramBuilderBlockAddSection => 'Bæta við hluta';
  @override
  String diagramBuilderBlockEnd(String block) => 'Lok blokkar: $block';
  @override
  String get diagramBuilderBlockWrap => 'Setja í blokk';
  @override
  String get diagramBuilderActivationStart => 'Verður virkur';
  @override
  String get diagramBuilderActivationEnd => 'Ekki lengur virkur';
  @override
  String get diagramBuilderActivity => 'Virkni';
  @override
  String get diagramBuilderActivityNone => 'Engin breyting';
  @override
  String get diagramBuilderActivityReceiver => 'Viðtakandinn verður virkur';
  @override
  String get diagramBuilderActivitySender => 'Sendandinn er ekki lengur virkur';
  @override
  String get diagramBuilderActivityStray =>
      'Hann var ekki virkur hér, svo önnur Mermaid-forrit hafna þessu riti.';
  @override
  String get diagramBuilderNumbering => 'Númer skilaboða';
  @override
  String get diagramBuilderNumberingOn => 'Sýnd héðan í frá';
  @override
  String get diagramBuilderNumberingOff => 'Falin héðan í frá';
  @override
  String get diagramBuilderNumberingStart => 'Fyrsta númer';
  @override
  String get diagramBuilderNumberingStep => 'Hækka um';
  @override
  String get diagramBuilderBox => 'Rammi';
  @override
  String get diagramBuilderBoxNone => 'Enginn rammi';
  @override
  String get diagramBuilderBoxNew => 'Nýr rammi';
  @override
  String get diagramBuilderParticipants => 'Hverjir taka þátt';
  @override
  String get diagramBuilderParticipant => 'Þátttakandi';
  @override
  String get diagramBuilderActor => 'Leikari';
  @override
  String get diagramBuilderName => 'Nafn';
  @override
  String get diagramBuilderMoveLeft => 'Færa til vinstri';
  @override
  String get diagramBuilderMoveRight => 'Færa til hægri';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Fjarlægja þennan þátttakanda?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Ef hann er fjarlægður hverfa líka skilaboðin og athugasemdirnar sem '
      'nefna hann: $count.';
  @override
  String get diagramBuilderRemove => 'Fjarlægja';
  @override
  String get diagramBuilderMessages => 'Skilaboð, í röð';
  @override
  String get diagramBuilderNoMessages => 'Engin skilaboð enn.';
  @override
  String get diagramBuilderAddMessage => 'Skilaboð';
  @override
  String get diagramBuilderAddNote => 'Athugasemd';
  @override
  String get diagramBuilderReply => 'Svar';
  @override
  String get diagramBuilderMessageKind => 'Stíll örvar';
  @override
  String get diagramBuilderMsgRequest => 'Beiðni';
  @override
  String get diagramBuilderMsgLine => 'Lína';
  @override
  String get diagramBuilderMsgDashedLine => 'Strikalína';
  @override
  String get diagramBuilderMsgCross => 'Kross';
  @override
  String get diagramBuilderMsgDashedCross => 'Strikaður kross';
  @override
  String get diagramBuilderMsgAsync => 'Ósamstillt';
  @override
  String get diagramBuilderMsgDashedAsync => 'Strikað ósamstillt';
  @override
  String get diagramBuilderNotePlacement => 'Hvar';
  @override
  String get diagramBuilderNoteLeft => 'Vinstra megin við';
  @override
  String get diagramBuilderNoteRight => 'Hægra megin við';
  @override
  String get diagramBuilderNoteOver => 'Yfir';
  @override
  String get diagramBuilderNoteAcross => 'Þvert að';
  @override
  String get diagramBuilderNoteAcrossNone => 'Bara einn';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Breyta flæðiriti';
  @override
  String get diagramBuilderEditTitleSequence => 'Breyta runuriti';
  @override
  String get diagramBuilderEditTitlePie => 'Breyta skífuriti';
  @override
  String get diagramBuilderSave => 'Vista';
  @override
  String get diagramEdit => 'Breyta riti';
  @override
  String get diagramEditAsText => 'Breyta sem texta';
  @override
  String get diagramSaveImage => 'Vista sem mynd';
  @override
  String get diagramRefusedTitle => 'Ekki er hægt að breyta þessu riti hér';
  @override
  String diagramRefusedLine(int line, String reason) => 'Lína $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Þetta rit hefur of margar raðir til að hægt sé að breyta því þægilega '
      'hér. Breyttu því sem texta.';
  @override
  String get diagramRefusedNested =>
      'Þetta rit er inni í tilvitnun eða lista þar sem ritillinn nær ekki til '
      'þess. Breyttu því sem texta.';
  @override
  String get diagramChangedTitle => 'Ritinu var breytt';
  @override
  String get diagramChangedBody =>
      'Ritið í minnispunktinum er ekki það sem þú opnaðir: því var breytt á '
      'meðan. Ef þú vistar yfirskrifast sú breyting.';
  @override
  String get diagramChangedAddBelow => 'Bæta við neðan við sem nýju riti';
  @override
  String get diagramIssueComment =>
      'Það inniheldur athugasemd (lína sem byrjar á %%).';
  @override
  String get diagramIssueDirective => 'Það inniheldur tilskipun %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Það inniheldur haus-reit (---).';
  @override
  String get diagramIssueStyling =>
      'Það inniheldur stíllínu sem ritillinn getur ekki tengt við það sem hún '
      'stílar (class eða linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Það inniheldur subgraph sem ritillinn getur ekki haldið: með nafni sem '
      'er þegar í notkun, tómt með ör að því, eða stefnu utan við öll '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'Það inniheldur else, and, option eða end sem passar ekki við blokkina '
      'sína.';
  @override
  String get diagramIssueGroup =>
      'Það inniheldur box sem er tómt, eða sem geymir fleira en þátttakendur '
      'hlið við hlið.';
  @override
  String get diagramIssueLifeline =>
      'Þátttakandi er búinn til eða fjarlægður á leiðinni (create eða '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Það inniheldur aðgengistexta sem ritillinn geymir ekki.';
  @override
  String get diagramIssueEdge =>
      'Ör er skrifuð í stíl sem ritillinn býður ekki upp á.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Eitthvað er skilgreint tvisvar, á tvo ólíka vegu.';
  @override
  String get diagramIssueMessageArrow =>
      'Skilaboð nota ör sem ritillinn býður ekki upp á.';
  @override
  String get diagramIssueNotePlacement =>
      'Athugasemd er sett á þátttakendur á hátt sem ritillinn býður ekki upp '
      'á.';
  @override
  String get diagramIssueIdentifier =>
      'Ekki er hægt að halda auðkenni eins og það er.';
  @override
  String get diagramIssueValue => 'Sneið hefur gildi sem er ekki yfir núlli.';
  @override
  String get diagramIssueUnknownStatement =>
      'Ritillinn þekkir ekki þessa skipun.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid getur ekki lesið þessa línu.';
  @override
  String get diagramIssueWrongKind =>
      'Ekkert eyðublað er til fyrir þessa tegund rits.';
  @override
  String get diagramIssueNotEquivalent =>
      'Ritillinn gat ekki skrifað þetta rit til baka nákvæmlega eins og það er '
      'teiknað.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Krefst bendils í skífuriti, flæðiriti eða runuriti';
  @override
  String get commandNeedReadsAloud => 'Þarf tæki sem getur lesið upphátt';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Síða $page af $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Síður $first–$last af $pages · $percent%';
  @override
  String get comicLookTitle => 'Útlit teiknimyndasagna';
  @override
  String get comicMoreTooltip => 'Meira fyrir þessa teiknimyndasögu';
  @override
  String get comicProgressHint => 'Pikkaðu eða dragðu til að fara á síðu';
  @override
  String get comicAppliesTo => 'Gildir um';
  @override
  String get comicScopeThis => 'Þessa teiknimyndasögu';
  @override
  String get comicScopeLibrary => 'Allar teiknimyndasögur í þessu bókasafni';
  @override
  String get comicScopeDevice => 'Allar teiknimyndasögur opnaðar utan frá';
  @override
  String comicScopeThisHint(String name) =>
      '$name: þessi val gilda aðeins hér.';
  @override
  String get comicScopeLibraryHint =>
      'Upphafspunktur hverrar teiknimyndasögu í þessu bókasafni.';
  @override
  String get comicScopeDeviceHint =>
      'Upphafspunktur hverrar teiknimyndasögu sem er opnuð utan bókasafns, á '
      'þessu tæki.';
  @override
  String get comicModeTitle => 'Lestur';
  @override
  String get comicModePages => 'Ein síða í einu';
  @override
  String get comicModeStream => 'Samfellt flæði';
  @override
  String get comicWidthTitle => 'Breidd síðna';
  @override
  String get comicWidthAutomatic => 'Sjálfvirk';
  @override
  String get comicWidthCustom => 'Sérsniðin';
  @override
  String get comicWidthWindow => 'Allur glugginn';
  @override
  String get comicWidthHint => 'Á mjórri skjá fylla síðurnar hann.';
  @override
  String get comicAxisTitle => 'Síðum er flett';
  @override
  String get comicAxisHorizontal => 'Lárétt';
  @override
  String get comicAxisVertical => 'Lóðrétt';
  @override
  String get comicDirectionTitle => 'Stefna';
  @override
  String get comicDirectionLtr => 'Frá vinstri til hægri';
  @override
  String get comicDirectionRtl => 'Frá hægri til vinstri';
  @override
  String get comicSpreadsTitle => 'Opnur með tveimur síðum';
  @override
  String get comicSpreadsNever => 'Aldrei';
  @override
  String get comicSpreadsWide => 'Á breiðum skjá';
  @override
  String get comicSpreadsAlways => 'Alltaf';
  @override
  String get comicCoverAloneTitle => 'Kápan ein og sér';
  @override
  String get comicCoverAloneHint =>
      'Færir pörin um eina síðu ef tvöföldu síðurnar passa ekki saman.';
  @override
  String get comicRecognisedManga => 'Greind sem manga út frá ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Greind sem webtoon';
  @override
  String get comicRecognisedStrips => 'Síðurnar eru langar ræmur';
  @override
  String get comicUseLibraryLook => 'Nota útlit bókasafnsins';
  @override
  String get comicUseDeviceLook =>
      'Nota útlit teiknimyndasagna sem opnaðar eru utan frá';
  @override
  String get comicLookSubtitle => 'Síður eða flæði, stefna, þema';
  @override
  String comicPageLabel(int page) => 'Blaðsíða $page';
  @override
  String get comicCopyAreaLink => 'Afrita tengil á þetta svæði';
  @override
  String get annotationPictureHint =>
      'Myndin fer í minnismiðann, vistuð í möppu fyrir '
      'viðhengi, með tengli aftur hingað.';
  @override
  String get annotationPictureFailed =>
      'Ekki tókst að búa til mynd fyrir þessa athugasemd.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Bókaskrár';
  @override
  String get shelfYourLibrary => 'safnið þitt';
  @override
  String get featureOffCatalogs => 'Slökkt: aðeins bækur safnsins sjálfs';
  @override
  String get shelfAddCatalog => 'Bæta við bókaskrá';
  @override
  String get shelfNoCatalogs =>
      'Engar bókaskrár ennþá. Bættu einni við til að skoða bækur hennar.';
  @override
  String get catalogEdit => 'Breyta';
  @override
  String get catalogEditTitle => 'Breyta bókaskrá';
  @override
  String get catalogRemove => 'Fjarlægja';
  @override
  String catalogRemoveTitle(String name) => 'Fjarlægja „$name“?';
  @override
  String get catalogRemoveBody =>
      'Bókaskráin er fjarlægð úr safninu á öllum tækjum og lykilorðið af '
      'þessu tæki. Bækur sem þegar hafa verið sóttar haldast.';
  @override
  String get catalogAddressLabel => 'Slóð bókaskrárinnar';
  @override
  String get catalogName => 'Heiti';
  @override
  String get catalogPasswordNote =>
      'Lykilorðið er áfram á þessu tæki, í öruggri geymslu kerfisins. Heiti, '
      'slóð og notandi bókaskrárinnar fylgja safninu: önnur tæki biðja aðeins '
      'um lykilorðið.';
  @override
  String get catalogTry => 'Prófa';
  @override
  String get catalogAdd => 'Bæta við';
  @override
  String get catalogPlainWarning =>
      'Slóðin er http://: lykilorðið og bækurnar fara ódulkóðuð. Það er í '
      'lagi á heimaneti eða yfir VPN.';
  @override
  String catalogFound(String title) => 'OPDS-bókaskrá „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-bókaskrá „$title“. Hún biður um notanda og lykilorð.';
  @override
  String get catalogNeedsCredentials =>
      'Bókaskráin biður um notanda og lykilorð.';
  @override
  String get catalogCredentialsRefused =>
      'Bókaskráin tók ekki við þessum notanda og lykilorði.';
  @override
  String get catalogNotOpds => 'Þessi slóð svarar, en ekki með OPDS-bókaskrá.';
  @override
  String get catalogNotFound => 'Ekkert er á þessari slóð.';
  @override
  String get catalogUnreachable => 'Ekki náðist í bókaskrána.';
  @override
  String get catalogAddressEmpty => 'Sláðu inn slóð bókaskrárinnar.';
  @override
  String get catalogAddressScheme =>
      'Slóðin verður að byrja á http:// eða https://.';
  @override
  String get catalogAddressCredentials =>
      'Hafðu notanda og lykilorð ekki í slóðinni: þau hafa sína eigin reiti.';
  @override
  String get catalogAddressInvalid => 'Þetta er ekki vefslóð.';
  @override
  String catalogPasswordTitle(String name) => 'Lykilorð fyrir „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Þetta tæki á ekki enn lykilorð fyrir $user. Það verður hér, í öruggri '
      'geymslu kerfisins.';
  @override
  String get catalogEnterPassword => 'Slá inn lykilorð';
  @override
  String get catalogBack => 'Til baka';
  @override
  String get catalogSearchHint => 'Leita í bókaskránni';
  @override
  String get catalogEmpty => 'Ekkert hér.';
  @override
  String get catalogMoreFailed => 'Ekki tókst að hlaða næstu síðu.';
  @override
  String get catalogStateDrm => 'Varið með DRM: Niman getur ekki opnað það';
  @override
  String get catalogStateNoFormat => 'Ekkert snið sem Niman getur opnað';
  @override
  String catalogDownloading(String percent) => 'Sæki $percent%';
  @override
  String get catalogDownloadingUnknown => 'Sæki…';
  @override
  String get catalogFormats => 'Snið';
  @override
  String get catalogFormatNoOpen => 'opnast ekki í Niman';
  @override
  String catalogFromCatalog(String name) => 'Úr bókaskránni $name';
  @override
  String get catalogDownloadIntoLibrary => 'Sækja í safnið';
  @override
  String get tabShelf => 'Bækur';
  @override
  String get shelfInLibrary => 'Í safninu';
  @override
  String shelfFromCatalog(String name) => 'úr $name';
  @override
  String get shelfFromACatalog => 'úr bókaskrá';
  @override
  String get shelfReading => 'Í lestri';
  @override
  String get shelfAll => 'Allar';
  @override
  String get shelfFound => 'Fundnar';
  @override
  String get shelfUnread => 'Ólesnar';
  @override
  String get shelfRead => 'Lesnar';
  @override
  String get shelfComics => 'Teiknimyndasögur';
  @override
  String get shelfKind => 'Snið';
  @override
  String get shelfState => 'Lestrarstaða';
  @override
  String get shelfRating => 'Einkunn';
  @override
  String get shelfRatingAny => 'Hvaða einkunn sem er';
  @override
  String get shelfRated => 'Með einkunn';
  @override
  String get shelfUnrated => 'Án einkunnar';
  @override
  String shelfStarsAtLeast(int stars) => '$stars stjörnur eða fleiri';
  @override
  String shelfStars(int stars) => '$stars af 5 stjörnum';

  @override
  String shelfChapters(int count) => '$count kaflar';
  @override
  String get shelfWithReview => 'Með umsögn';
  @override
  String get shelfWithHighlights => 'Með áherslum';
  @override
  String get shelfOrigin => 'Uppruni';
  @override
  String get shelfOriginAny => 'Hvaða uppruni sem er';
  @override
  String get shelfInFolderOnly => 'Aðeins í möppunni';
  @override
  String get shelfAuthor => 'Höfundur';
  @override
  String get shelfAuthorAny => 'Hvaða höfundur sem er';
  @override
  String get shelfSeries => 'Röð';
  @override
  String get shelfSeriesAny => 'Hvaða röð sem er';
  @override
  String get shelfFindName => 'Finna nafn';
  @override
  String get shelfYourRating => 'Einkunnin þín';
  @override
  String get shelfRatingHint =>
      'Ýttu aftur á valda stjörnu til að fjarlægja einkunnina';
  @override
  String get shelfReview => 'Umsögn';
  @override
  String get shelfReviewHint => 'Hvað fannst þér?';
  @override
  String get shelfReviewWhere => 'Geymd efst í athugasemdaglósu bókarinnar';
  @override
  String shelfReadOn(String date) => 'Lesin $date';
  @override
  String get shelfMarkRead => 'Merkja sem lesna';
  @override
  String get shelfMarkUnread => 'Merkja sem ólesna';
  @override
  String get shelfReadAgain => 'Lesa aftur frá byrjun';
  @override
  String get shelfBookDetails => 'Um bókina';
  @override
  String get shelfVerdictFailed => 'Ekki tókst að skrifa glósu bókarinnar';
  @override
  String get shelfSaveCopy => 'Vista afrit…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Mistókst fyrir $failed af $total bókum';
  @override
  String get shelfTrashOff =>
      'Korpur er óvirkur: ekki væri hægt að endurheimta bók sem er eytt hér';
  @override
  String get shelfOpenPlace => 'Opna staðinn';
  @override
  String get shelfSearch => 'Leita í bókunum';
  @override
  String get shelfSearchHint => 'Titill eða höfundur';
  @override
  String get shelfSort => 'Raða eftir';
  @override
  String get shelfSortLastRead => 'Síðast lesið';
  @override
  String get shelfSortUnread => 'Ólesnar fyrst';
  @override
  String get shelfSortTitle => 'Titill';
  @override
  String get shelfSortAdded => 'Dagsetning viðbótar';
  @override
  String get shelfSortChapters => 'Kaflar';
  @override
  String get shelfFilters => 'Síur';
  @override
  String get shelfClearFilters => 'Hreinsa síur';
  @override
  String get shelfNoBooks =>
      'Engar bækur enn. EPUB-skrár, PDF-skrár og teiknimyndasögur safnsins '
      'birtast hér.';
  @override
  String get shelfNoMatch => 'Engin bók passar við þessar síur.';
  @override
  String get shelfLoadFailed => 'Ekki tókst að lesa bækurnar.';
  @override
  String get catalogStorageFull => 'Ekkert pláss er eftir á tækinu.';
  @override
  String get catalogStorageFailed => 'Ekki er hægt að skrifa í möppu safnsins.';
  @override
  String get catalogDownloadNotBook => 'Bókaskráin sendi ekki bók.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ var ekki sótt. $reason';
  @override
  String get booksFolderDefault => 'Bækur';
  @override
  String get unknownAuthorFolder => 'Óþekktur höfundur';
  @override
  String get catalogDownloadFolderTitle => 'Niðurhalsmappa';
  @override
  String get catalogDownloadFolderHint =>
      'Bækurnar fara hingað, ein mappa fyrir hvern höfund.';
  @override
  String get catalogReadOnline => 'Lesa á netinu';
  @override
  String get catalogPageNotPicture => 'Bókaskráin sendi ekki mynd.';
  @override
  String get catalogPagesNotListed =>
      'Bókaskráin sendi ekki lista yfir síður þessarar myndasögu.';
  @override
  String get catalogPublicTitle => 'Opnar bókaskrár';
  @override
  String get catalogPublicAdded => 'Bætt við';
  @override
  String get catalogPublicGutenberg =>
      'Ókeypis bækur í almenningseign á mörgum tungumálum';
  @override
  String get catalogPublicTextos => 'Ókeypis sígild bókmenntaverk á spænsku';
  @override
  String get catalogPublicWolneLektury =>
      'Ókeypis pólskar bókmenntir og skólalesefni';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Snið';
  @override
  String get convertHow => 'Hvernig';
  @override
  String get convertWhere => 'Hvert';
  @override
  String get convertHowBooks => 'Hvernig, fyrir bækurnar';
  @override
  String get convertHowFile => 'Ein skrá á hverja glósu';
  @override
  String get convertHowFileDetail => 'Undirmöppur haldast óbreyttar';
  @override
  String get convertHowBook => 'Ein bók';
  @override
  String get convertHowBookDetail => 'Hver glósa er kafli';
  @override
  String get convertHowZip => 'Allt í einu zip';
  @override
  String get convertHowZipDetail => 'Ein skrá til að senda';
  @override
  String get convertHowOnePdf => 'Eitt PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Hver minnismiði á nýrri síðu, efnisyfirlit fremst';
  @override
  String get convertReasonPdfTooLarge =>
      'Minnismiðarnir eru of stórir fyrir eitt PDF. Búðu til zip.';
  @override
  String get convertPerChapterBooks => 'Mappa fyrir hverja bók';
  @override
  String get convertWhereOutsideFiles => 'Í nýja möppu, á stað sem þú velur';
  @override
  String get convertWhereOutsideMixed =>
      'Aðeins skrár glósanna; bækur og vefsíður verða glósur í bókasafninu';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Í $folder · ýttu til að breyta';
  @override
  String get convertWhereBeside => 'Við hlið frumskránna';
  @override
  String get convertWhereBesideDetail =>
      'Hver niðurstaða við hlið sinnar skrár';
  @override
  String convertLeftOut(String names) => 'Ekkert að umbreyta, sleppt: $names';
  @override
  String convertKindNotes(int n) => 'Glósur: $n';
  @override
  String convertKindBooks(int n) => 'Bækur: $n';
  @override
  String convertKindPages(int n) => 'Vefsíður: $n';
  @override
  String get convertOriginalsStay =>
      'Upprunalegu skrárnar eru áfram á sínum stað.';
  @override
  String get convertCounting => 'Tel glósurnar…';
  @override
  String get convertNoNotes => 'Engin glósa til að umbreyta hér.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Ekki tókst að lesa skrána.';
  @override
  String get convertReasonPrint => 'Ekki tókst að prenta síðuna.';
  @override
  String get convertReasonOther => 'Eitthvað fór úrskeiðis með þessa skrá.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stöðva';
  @override
  String get convertStopping => 'Stöðva…';
  @override
  String get convertPaused => 'Í bið meðan forritið er í bakgrunni';
  @override
  String get convertPreparing => 'Undirbý…';
  @override
  String get convertBusy => 'Önnur umbreyting er þegar í gangi.';
  @override
  String get convertReportDone => 'Umbreytingu lokið';
  @override
  String get convertReportProblems => 'Sumar skrár voru ekki umbreyttar';
  @override
  String get convertReportStopped => 'Umbreyting stöðvuð';
  @override
  String get convertReportNone => 'Ekkert var umbreytt';
  @override
  String convertReportConverted(int n) => 'Umbreytt: $n';
  @override
  String convertReportIn(String place) => 'Í $place';
  @override
  String convertReportFailed(int n) => 'Ekki umbreytt: $n';
  @override
  String convertReportNotReached(int n) => 'Ekki komið að: $n';
  @override
  String get convertReportDiskFull =>
      'Diskurinn er fullur, svo restin var ekki umbreytt.';
  @override
  String get convertReportNoEngine =>
      'PDF-prentarinn er horfinn, svo restin var ekki umbreytt.';
  @override
  String get convertClose => 'Loka';
  @override
  String get convertNeedsLibrary => 'Opnaðu bókasafn til að umbreyta skrám.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Umbreyting mistókst: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Umbreyta…';
  @override
  String get convertLibraryCommand => 'Umbreyta safn…';
  @override
  String get convertBookCommand => 'Umbreyta bók…';
  @override
  String get convertPageCommand => 'Umbreyta vefsíðu…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Viðhengi';
  @override
  String get attachmentsManage => 'Sýsla með viðhengi';
  @override
  String get attachmentsManageSubtitle =>
      'Allar skrár bókasafnsins, með stærð og minnisblöðunum sem nota þær';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count skrá, $size'
      : '$count skrár, $size';
  @override
  String get attachmentsNone => 'Engin viðhengi enn';
  @override
  String get attachmentsImages => 'Myndir';
  @override
  String get attachmentsAudio => 'Hljóð';
  @override
  String get attachmentsDocuments => 'Skjöl';
  @override
  String get attachmentsOther => 'Annað';
  @override
  String get attachmentsUnused => 'Ónotaðar';
  @override
  String get attachmentsDuplicates => 'Tvítök';
  @override
  String attachmentUsedIn(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? 'Notuð í $notes minnisblaði'
      : 'Notuð í $notes minnisblöðum';
  @override
  String attachmentNotes(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? '$notes minnisblað'
      : '$notes minnisblöð';
  @override
  String get attachmentNotUsed => 'Ekki notuð';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count ónotuð skrá, $size'
      : '$count ónotaðar skrár, $size';
  @override
  String get attachmentsUnusedNone => 'Allar skrár eru í notkun';
  @override
  String get attachmentsUnusedWait =>
      'Enn er verið að lesa bókasafnið. Ónotaðar skrár birtast þegar því er '
      'lokið.';
  @override
  String get attachmentsUnusedBooks =>
      'Bækur, PDF-skrár og teiknimyndasögur birtast aldrei hér.';
  @override
  String get attachmentNoUse => 'Engin notkun fannst';
  @override
  String get attachmentsCheckFirst => 'Athuga fyrst';
  @override
  String get attachmentsCheckFirstHint =>
      'Enginn tengill vísar hingað, en nafnið er í texta minnisblaðs.';
  @override
  String attachmentNamedIn(String note) => 'Nefnd í $note';
  @override
  String get attachmentNamedInTrash => 'Nefnd í minnisblaði í korpunni';
  @override
  String attachmentsTrashed(int count) => 'Fært í korpu: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Eyða $count skrá varanlega ($size)?'
      : 'Eyða $count skrám varanlega ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Slökkt er á korpunni í þessu bókasafni og því er ekki hægt að '
      'endurheimta skrárnar. Eldri útgáfur minnisblaðanna eru ekki skoðaðar: '
      'einhver þeirra gæti enn nefnt þær.';
  @override
  String attachmentsKept(int count) =>
      'Haldið eftir, því eitthvað notar þær: $count';
  @override
  String get attachmentsNotSaved =>
      'Ekki tókst að vista opið minnisblað og því var ekkert fært.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 1 && groups % 100 != 11
      ? '$groups hópur, hægt að losa $size'
      : '$groups hópar, hægt að losa $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Skrár af sömu stærð eru lesnar og bornar saman.';
  @override
  String get attachmentsDuplicatesFind => 'Finna tvítök';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Les skrár: $done af $total';
  @override
  String get attachmentsDuplicatesNone => 'Engin skrá er til tvisvar';
  @override
  String attachmentIdentical(int count, String size) =>
      'Eins skrár: $count, $size hver';
  @override
  String get attachmentKeepOne => 'Halda einni';
  @override
  String get attachmentsKeepOneHint =>
      'Minnisblöðin sem nota hin eintökin vísa eftirleiðis á það sem þú '
      'heldur, og hin fara í korpuna.';
  @override
  String get attachmentsStayTitle => 'Sum eintök verða eftir';
  @override
  String get attachmentUsedElsewhere => 'Notuð utan minnisblaða';
  @override
  String get attachmentNameUnsure => 'Ekki er hægt að leita að nafninu';
  @override
  String get attachmentsUnusedUnread =>
      'Ekki tókst að lesa allar skrár og því er ekki hægt að segja hverjar '
      'eru ónotaðar. Ekkert var fært.';
  @override
  String attachmentFrees(String size) => 'Losar $size';
  @override
  String get attachmentStayLink => 'Ekki tókst að breyta tengli á skrána';
  @override
  String get attachmentStayNamed => 'Nafnið er enn í einhverjum texta';
  @override
  String get attachmentStayChanged => 'Þetta er ekki lengur sama skráin';
  @override
  String get attachmentStayFile => 'Ekki tókst að færa skrána';
  @override
  String attachmentsUndoLeft(int count) => 'Ekki tókst að endurheimta: $count';
  @override
  String attachmentsUnread(int count) => 'Ekki læsilegt: $count';

  @override
  String get renameRulesTitle => 'Endurnefna með reglum';

  @override
  String get renameRulesHint => 'Reglunum er beitt ofan frá og niður.';

  @override
  String get renameRulesRecipe => 'Uppskrift';

  @override
  String get renameRulesRecipeDateFirst => 'Dagsetning fremst';

  @override
  String get renameRulesRecipeNumbered => 'Númerað í röð';

  @override
  String get renameRulesRecipeAuthorFirst => 'Höfundur fremst';

  @override
  String get renameRulesRecipeNone => 'Engar reglur';

  @override
  String get renameRulesRecipeSave => 'Vista sem uppskrift';

  @override
  String get renameRulesRecipeDelete => 'Eyða uppskriftinni';

  @override
  String get renameRulesRuleClean => 'Hreinsa';

  @override
  String get renameRulesRuleDate => 'Dagsetning';

  @override
  String get renameRulesRuleCase => 'Hástafir';

  @override
  String get renameRulesRuleNumber => 'Númerun';

  @override
  String get renameRulesCleanUnderscores => 'Undirstrik í bil';

  @override
  String get renameRulesCleanSpaces => 'Aukabil';

  @override
  String get renameRulesCleanCopies => '„(1)“ í afritum';

  @override
  String get renameRulesCleanAccents => 'Broddar';

  @override
  String get renameRulesDateFormat => 'Skrifa hana svona';

  @override
  String get renameRulesDateNone => 'Taka hana út';

  @override
  String get renameRulesPlace => 'Hvar';

  @override
  String get renameRulesPlaceStart => 'Fremst';

  @override
  String get renameRulesPlaceEnd => 'Aftast';

  @override
  String get renameRulesPlaceStay => 'Þar sem hún er';

  @override
  String get renameRulesCaseSentence => 'Fyrsti stafur stór';

  @override
  String get renameRulesCaseTitle => 'Hvert Orð Með Stórum';

  @override
  String get renameRulesCaseLower => 'allt með litlum stöfum';

  @override
  String get renameRulesCaseUpper => 'ALLT MEÐ STÓRUM STÖFUM';

  @override
  String get renameRulesFindBroken => 'Segðin er ekki tilbúin: reglan bíður.';

  @override
  String get renameRulesTooSlow =>
      'Segðin tekur of langan tíma: breyttu henni.';

  @override
  String get renameRulesNumberFrom => 'Byrja á';

  @override
  String get renameRulesNumberDigits => 'Tölustafir';

  @override
  String get renameRulesTwins => 'Ef tvær skrár fengju sama nafn';

  @override
  String get renameRulesTwinsNumber => 'Bæta við 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Halda gamla nafninu';

  @override
  String get renameRulesTwinNumbered => 'Nafn upptekið: númerað';

  @override
  String get renameRulesTwinLeft => 'Nafn upptekið: óbreytt';

  @override
  String renameRulesLinksFollow(int count) => 'Tenglar sem fylgja: $count';

  @override
  String get renameRulesNothing => 'Ekkert nafn breytist';

  @override
  String renameRulesDone(int count) => 'Endurnefnt: $count';

  @override
  String get renameRulesUndoAll => 'Afturkalla allt';

  @override
  String get renameRulesUndone => 'Nöfnin eru eins og áður.';

  @override
  String get renameRulesRules => 'Reglur';

  @override
  String get renameRulesExample => 'Út frá dæmi';

  @override
  String get renameRulesExampleHint =>
      'Skrifaðu eitt nafn eins og þú vilt hafa það: Niman finnur '
      'reglurnar sem gefa það.';

  @override
  String get renameRulesExampleAnother => 'Annað dæmi';

  @override
  String get renameRulesExampleFound => 'Reglur sem fundust';

  @override
  String get renameRulesExampleNone =>
      'Engin regla gefur þetta nafn: það gildir aðeins um þessa skrá.';

  @override
  String get renameRulesExampleEdit => 'Breyta reglunum';

  @override
  String get renameRulesEmpty =>
      'Engin regla: veldu uppskrift eða bættu við reglu.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-þjónn';
  @override
  String get srvPreview =>
      'Niman-þjónninn er nýr: hann virkar, en er enn í prófun. Skrárnar þínar '
      'eru áfram á hverju tæki eins og alltaf; eigðu afrit af þeim.';
  @override
  String get srvAddress => 'Slóð eða tengill';
  @override
  String get srvAddressAbout =>
      'Slóð þíns eigin þjóns, eða tengill sem þú fékkst: boð, eða tengill sem '
      'búinn var til á öðru tæki þínu.';
  @override
  String get srvContinue => 'Áfram';
  @override
  String get srvSetupAbout =>
      'Þessi þjónn er nýr. Þegar hann ræstist sýndi hann uppsetningarkóða: sá '
      'sem slær hann inn á þjóninn.';
  @override
  String get srvSetupCode => 'Uppsetningarkóði';
  @override
  String get srvYourName => 'Nafnið þitt, eins og aðrir sjá það';
  @override
  String get srvRecoverAbout =>
      'Þessi þjónn er þegar í notkun. Til að komast inn með þessu tæki skaltu '
      'búa til tengil á öðru tæki þínu (Samstilling, „Tækin þín“, „Bæta við '
      'tæki“) eða slá endurheimtarkóðann þinn inn hér.';
  @override
  String srvInvited(String from, String title) =>
      '$from deilir „$title“ með þér';
  @override
  String get srvJoinMerges =>
      'Það sem er í þessu bókasafni og það sem er á þjóninum verður eitt. '
      'Engu er eytt: þar sem skrá er ólík velur þú.';
  @override
  String get srvChooseLibrary => 'Hvaða bókasafn';
  @override
  String get srvNewLibrary => 'Þetta bókasafn, nýtt á þjóninum';
  @override
  String srvCopiedLibrary(String path) =>
      'Afrit af bókasafninu eins og það var: $path';
  @override
  String get srvRecoveryTitle => 'Endurheimtarkóði';
  @override
  String get srvRecoveryBody =>
      'Minnisblöðin þín eru dulkóðuð og þjónninn getur ekki opnað þau. Ef þú '
      'týnir öllum tækjunum þínum er þessi kóði eina leiðin aftur inn. '
      'Skrifaðu hann á blað; sá sem hefur hann getur lesið allt.';
  @override
  String get srvRecoveryKept => 'Ég hef skrifað hann niður';
  @override
  String get srvRecoveryAbout =>
      'Eina leiðin aftur inn ef þú týnir öllum tækjunum þínum';
  @override
  String get srvRecoveryMissing =>
      'Ekki enn skrifaður niður: án hans tapast það sem er á þjóninum ef '
      'tækin týnast';
  @override
  String get srvLinkQr => 'Tengillinn sem QR-kóði';
  @override
  String get srvRoleOwner => 'Eigandi';
  @override
  String get srvRoleOwnerAbout =>
      'Les, skrifar og ákveður hverjir aðrir eru með';
  @override
  String get srvRoleEditor => 'Má skrifa';
  @override
  String get srvRoleEditorAbout => 'Les og breytir öllu';
  @override
  String get srvRoleReader => 'Má lesa';
  @override
  String get srvRoleReaderAbout => 'Les, og getur engu breytt';
  @override
  String get srvPeople => 'Fólk';
  @override
  String srvYou(String name) => '$name (þú)';
  @override
  String get srvThroughLibrary => 'úr bókasafninu';
  @override
  String get srvInvite => 'Bjóða einhverjum';
  @override
  String get srvInviteAbout =>
      'Tengill fyrir eina manneskju, gildir í þrjá daga';
  @override
  String get srvInviteRole => 'Hvað má viðkomandi gera?';
  @override
  String srvInviteTitle(String title) => 'Boð í „$title“';
  @override
  String get srvInviteBody =>
      'Sendu þennan tengil einni manneskju: hann virkar einu sinni, innan '
      'þriggja daga. Hann er límdur inn í Niman, undir Samstilling, '
      'Niman-þjónn.';
  @override
  String get srvChangeRole => 'Breyta því hvað viðkomandi má gera';
  @override
  String srvRemovePersonTitle(String name) => 'Fjarlægja $name?';
  @override
  String get srvRemovePersonBody =>
      'Héðan í frá berst viðkomandi ekkert nýtt. Það sem er þegar á tækjunum '
      'verður þar áfram.';
  @override
  String get srvLeave => 'Yfirgefa þetta bókasafn';
  @override
  String get srvLeaveAbout =>
      'Það hættir að samstillast við þetta tæki. Skrárnar þínar hér verða '
      'áfram.';
  @override
  String get srvDevices => 'Tækin þín';
  @override
  String get srvDevicesAbout =>
      'Bættu öðru við, eða fjarlægðu eitt sem þú týndir';
  @override
  String get srvThisDevice => 'Þetta tæki';
  @override
  String get srvUnnamedDevice => 'Tæki án nafns';
  @override
  String srvSeen(String when) => 'Síðast hér: $when';
  @override
  String get srvAddDevice => 'Bæta við tæki';
  @override
  String get srvAddDeviceAbout =>
      'Tengill fyrir annað tæki þitt, gildir í hálftíma';
  @override
  String get srvAddDeviceBody =>
      'Opnaðu Niman á hinu tækinu, undir Samstilling, Niman-þjónn, og límdu '
      'þennan tengil inn, eða beindu myndavélinni að honum. Hann veitir '
      'aðgang að öllu sem þú átt á þjóninum: sendu hann engum.';
  @override
  String get srvRemoveDevice => 'Fjarlægja þetta tæki';
  @override
  String get srvRemoveDeviceBody =>
      'Það getur ekki lengur samstillt, og lyklunum þínum er skipt út. Þú '
      'færð nýjan endurheimtarkóða: sá gamli hættir að virka.';
  @override
  String get srvConnected => 'Tengt';
  @override
  String get srvNotConnected => 'Ekki tengt';
  @override
  String get srvSharedFolder => 'Sameiginleg mappa';
  @override
  String get srvSharedNote => 'Sameiginlegt minnisblað';
  @override
  String get srvShareAction => 'Deila…';
  @override
  String get srvShare => 'Deila';
  @override
  String srvShareTitle(String name) => 'Deila „$name“?';
  @override
  String get srvShareFolderBody =>
      'Hún verður áfram þar sem hún er í bókasafninu þínu, með öllu sem í '
      'henni er. Síðan býður þú fólki, hverjum og einum að lesa eða skrifa.';
  @override
  String get srvShareNoteBody =>
      'Það verður áfram þar sem það er í bókasafninu þínu, og myndirnar sem '
      'það sýnir fylgja með. Síðan býður þú fólki, hverjum og einum að lesa '
      'eða skrifa.';
  @override
  String get srvUnshare => 'Hætta að deila';
  @override
  String get srvUnshareAbout =>
      'Allir aðrir missa aðganginn; það sem þeir eiga þegar á tækjunum sínum '
      'verður þar áfram. Í bókasafninu þínu breytist ekkert.';
  @override
  String get srvPage => 'Síða þjónsins';
  @override
  String get srvPageAbout =>
      'Staða, tölfræði og stillingar þjónsins, í vafranum';
  @override
  String get srvLiveTitle => 'Skrifa saman í beinni';
  @override
  String get srvLiveAbout =>
      'Þegar minnisblað er opið á tveimur stöðum sér hvor um sig stafi og '
      'bendil hins';
  @override
  String srvLiveWith(String names) => 'Hér núna: $names';
  @override
  String get srvReadOnly => 'Þú getur lesið þetta minnisblað, ekki breytt því';
  @override
  String get srvPlainTitle => 'Læsilegt afrit á þjóninum';
  @override
  String get srvPlainAbout =>
      'Þjónninn skrifar skrárnar líka í möppu, til að opna og taka afrit af. '
      'Sá sem rekur þjóninn getur lesið þær.';
  @override
  String get srvPlainOff =>
      'Möppunni er eytt af þjóninum, og bókasafnið fær nýjan lykil.';
  @override
  String get srvVersions => 'Á þjóninum';
  @override
  String get srvVersionsAbout => 'Útgáfur frá öllum tækjum';
  @override
  String get srvDeleted => 'Eytt á þjóninum';
  @override
  String get srvDeletedAbout =>
      'Skrár sem var eytt af einhverju tæki, til að endurheimta';
  @override
  String srvRestored(String path) => 'Endurheimt: $path';
  @override
  String get srvEraseBody =>
      'Skránni og öllum útgáfum hennar er eytt af þjóninum, og enginn getur '
      'endurheimt þær.';
  @override
  String get srvNothing => 'Ekkert hér';
  @override
  String get srvErrorOffline => 'Þjónninn svarar ekki.';
  @override
  String get srvErrorNoAccount =>
      'Þjónninn þekkir ekki þetta tæki, eða ekki lengur.';
  @override
  String get srvErrorLinkGone =>
      'Þessi tengill hefur þegar verið notaður, eða er of gamall. Biddu um '
      'annan.';
  @override
  String get srvErrorWrongCode => 'Þessi kóði gildir ekki, eða ekki lengur.';
  @override
  String get srvErrorWrongRecovery =>
      'Þetta er ekki endurheimtarkóði þessa þjóns.';
  @override
  String get srvErrorAlreadySetUp => 'Þessi þjónn á sér þegar eiganda.';
  @override
  String get srvErrorAlreadyIn => 'Þú ert þegar með.';
  @override
  String get srvErrorLastOwner =>
      'Það verður að vera að minnsta kosti einn eigandi. Gerðu fyrst einhvern '
      'annan að eiganda.';
  @override
  String get srvErrorCreating =>
      'Á þessum þjóni má aðeins eigandinn bæta við bókasöfnum. Biddu um boð.';
  @override
  String get srvErrorFull => 'Bókasafnið á ekkert pláss eftir á þjóninum.';
  @override
  String get srvErrorSharedAlready =>
      'Einhverju í því er þegar deilt. Hættu að deila því fyrst.';
  @override
  String get srvErrorRights => 'Þú mátt ekki gera þetta hér.';
  @override
  String get srvErrorVersion =>
      'Útgáfur forritsins og þjónsins eru of ólíkar. Uppfærðu þá eldri.';
  @override
  String get srvErrorNotAServer => 'Það er enginn Niman-þjónn á þessari slóð.';
  @override
  String srvErrorOther(String why) => 'Þetta tókst ekki: $why';
  @override
  String get sealTitle => 'Dulkóðun á þessu tæki';
  @override
  String get sealAbout =>
      'Skrár þessa bókasafns eru dulkóðaðar á þessu tæki, og aðeins Niman '
      'opnar þær, með lykilorði.';
  @override
  String get sealAboutOthers =>
      'Önnur forrit geta ekki lengur opnað þær hér, og nöfn skráa og mappa er '
      'enn hægt að lesa. Önnur tæki þín og þjónninn breytast ekki.';
  @override
  String get sealAboutForget =>
      'Án lykilorðsins getur enginn opnað þessar skrár aftur. Skrifaðu það '
      'niður.';
  @override
  String get sealAboutLess =>
      'Græjur sýna ekkert úr þessu bókasafni, og áminningar segja ekki um '
      'hvað þær eru.';
  @override
  String get sealAgain => 'Lykilorðið aftur';
  @override
  String get sealDiffer => 'Lykilorðin tvö eru ekki eins.';
  @override
  String get sealShort => 'Notaðu að minnsta kosti 8 stafi.';
  @override
  String get sealWrong => 'Þetta er ekki lykilorðið.';
  @override
  String get sealKeep => 'Opna án þess að spyrja á þessu tæki';
  @override
  String get sealKeepAbout =>
      'Kerfið geymir lykilinn. Sá sem getur notað þetta tæki getur opnað '
      'bókasafnið.';
  @override
  String get sealStart => 'Dulkóða bókasafnið';
  @override
  String get sealWorking => 'Dulkóða skrárnar';
  @override
  String get sealOpening => 'Fjarlægi dulkóðunina';
  @override
  String get sealWait =>
      'Hafðu Niman opið. Ef þetta stöðvast tapast ekkert: það heldur áfram '
      'næst þegar bókasafnið er opnað.';
  @override
  String sealProgress(String done, String all) => '$done af $all skrám';
  @override
  String get sealDone => 'Bókasafnið er dulkóðað.';
  @override
  String get sealUndone => 'Bókasafnið er ekki lengur dulkóðað.';
  @override
  String sealLeft(String files) =>
      'Þessum skrám var ekki hægt að breyta og þær eru eins og þær voru: '
      '$files';
  @override
  String sealAsk(String name) => '„$name“ er dulkóðað';
  @override
  String get sealOthers => 'Önnur bókasöfn';
  @override
  String get sealLock => 'Læsa núna';
  @override
  String get sealLockAbout => 'Lokar bókasafninu, og biður um lykilorðið næst';
  @override
  String get sealChange => 'Breyta lykilorðinu';
  @override
  String get sealNew => 'Nýtt lykilorð';
  @override
  String get sealChanged => 'Lykilorðinu var breytt.';
  @override
  String get sealStop => 'Fjarlægja dulkóðunina';
  @override
  String get sealStopAbout =>
      'Sá sem getur notað þetta tæki getur lesið skrárnar aftur.';
  @override
  String get sealReminder => 'Áminning';
  @override
  String get sealReminderAbout => 'Opnaðu Niman til að lesa hana.';
  @override
  String get sealCopied =>
      'Þetta er læsilegt afrit: það sem þú breytir í því skilar sér ekki í '
      'bókasafnið.';
  @override
  String srvOutside(String files) =>
      'Glósurnar í henni sýna skrár sem eru ekki í henni: $files. Þeir sem þú '
      'deilir henni með sæju þær ekki.';
  @override
  String get srvBringIn => 'Færa þær í hana og deila';
  @override
  String get srvShareWithout => 'Deila án þeirra';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ er deilt: allir í henni sjá það sem þú færir þangað.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ er deilt: það sem þú færir úr henni hverfur hjá þeim sem þú '
      'deilir henni með.';
  // End of the sync server.
}
