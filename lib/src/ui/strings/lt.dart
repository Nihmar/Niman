// The Lithuanian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class LithuanianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'sausis',
    'vasaris',
    'kovas',
    'balandis',
    'gegužė',
    'birželis',
    'liepa',
    'rugpjūtis',
    'rugsėjis',
    'spalis',
    'lapkritis',
    'gruodis',
  ];
  @override
  List<String> get monthNamesShort => const [
    'saus',
    'vas',
    'kov',
    'bal',
    'geg',
    'birž',
    'liep',
    'rgp',
    'rgs',
    'spal',
    'lapk',
    'gruo',
  ];
  @override
  List<String> get weekdayNames => const [
    'pirmadienis',
    'antradienis',
    'trečiadienis',
    'ketvirtadienis',
    'penktadienis',
    'šeštadienis',
    'sekmadienis',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'pr',
    'an',
    'tr',
    'kt',
    'pk',
    'št',
    'sk',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Šiukšlinė';
  @override
  String get trashOpenTitle => 'Atidaryti šiukšlinę';
  @override
  String get trashUseTitle => 'Naudoti šiukšlinę';
  @override
  String get trashSubtitle => 'Kai išjungta, ištrinama negrįžtamai';
  @override
  String get trashAutoEmptyTitle => 'Automatiškai ištuštinti šiukšlinę';
  @override
  String get trashAutoEmptySubtitle =>
      'Senesni ištrynimai dingsta visam laikui atveriant biblioteką';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Niekada'
      : days % 10 == 1 && days % 100 != 11
      ? '$days diena'
      : days % 10 >= 2 && (days % 100 < 11 || days % 100 > 19)
      ? '$days dienos'
      : '$days dienų';
  @override
  String get debugLogsTitle => 'Derinimo žurnalai';
  @override
  String get debugLogsSubtitle =>
      'Fiksuoja programos įvykius atminties buferiui';
  @override
  String get lineNumbersTitle => 'Eilučių numeriai';
  @override
  String get lineNumbersSubtitle =>
      'Rodys eilučių numerių stulpelį pastabų redaktoriaus ekrane';
  @override
  String get readableLineLengthTitle => 'Patogus eilutės ilgis';
  @override
  String get readableLineLengthSubtitle =>
      'Laikyti užrašo tekstą centruotame stulpelyje, o ne per visą lango plotį';
  @override
  String get noteColumnWidthTitle => 'Stulpelio plotis';
  @override
  String get noteColumnWidthSubtitle =>
      'Koks platus užrašo stulpelis; 100% – numatytasis';
  @override
  String get keyboardOnOpenTitle => 'Klaviatūra atidarant';
  @override
  String get keyboardOnOpenSubtitle =>
      'Parodo klaviatūrą vos atidarius užrašą. Kai išjungta – pirmą kartą '
      'palietus.';
  @override
  String get editorKindSource => 'Markdown šaltinis';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Tekstas su jo simboliais, pavyzdžiui, # ir **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Suformatuotas tekstas, redaguojamas vietoje';
  @override
  String get editorKindLastOn => 'Bent vienas redaktorius turi likti įjungtas';
  @override
  String get settingsFolderToCreate => 'sukurti';
  @override
  String get settingsFolderOnUse =>
      'Trūkstamas aplankas sukuriamas, kai jo prireikia pirmą kartą.';
  @override
  String get settingsFolderIsFile => 'Yra failas tokiu pavadinimu';
  @override
  String get settingsFolderUnreadable => 'Nepavyksta perskaityti';
  @override
  String get settingsSearchHint => 'Ieškoti nustatymuose';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 nustatymas rastas' : '$count nustatymai rasti';
  @override
  String get settingsSearchNothing =>
      'Nėra nustatymo tokiu pavadinimu. Pabandykite trumpesnį žodį arba '
      'atverkite:';
  @override
  String get settingsSearchFeaturesHint => 'Viskas, ką galima įjungti';
  @override
  String get settingsWordsThemes =>
      'tamsus, šviesus, tamsus režimas, naktis, spalvos';
  @override
  String get settingsWordsTextSize =>
      'didelis tekstas, mažas tekstas, mastelis, padidinti, didesnės raidės';
  @override
  String get settingsWordsSpelling =>
      'rašyba, rašybos klaidos, klaidos, raudonas pabraukimas';
  @override
  String get settingsWordsSync =>
      'atsarginė kopija, debesis, slaptažodis, paskyra, kiti įrenginiai';
  @override
  String get settingsWordsShortcuts => 'klavišai, klavišų deriniai';
  @override
  String get settingsWordsFolders => 'kelias, vieta, kur saugomi failai';
  @override
  String get settingsWordsClock => 'laikrodis, valanda';
  @override
  String get settingsWordsTray =>
      'sumažinti, fonas, piktograma, uždarymo mygtukas';
  @override
  String get settingsWordsFeatures =>
      'išankstinis rinkinys, įjungti, išjungti, slėpti, supaprastinti';
  @override
  String get settingsWordsAbout =>
      'apie, versija, informacija, pagalba, pranešti apie problemą';
  @override
  String get settingsWordsProperties => 'metaduomenys, antraštė, laukai';
  @override
  String get settingsWordsOcr => 'skenuoti, nuotrauka, tekstas iš paveikslėlių';
  @override
  String get settingsWordsTranscription =>
      'balsas, diktavimas, kalba į tekstą, įrašas';
  @override
  String get settingsWordsTrash =>
      'atkurti, susigrąžinti, ištrinti užrašai, senos versijos';
  @override
  String get settingsWordsReminders => 'pranešimai, įspėjimai, žadintuvas';
  @override
  String get settingsWordsNavigation =>
      'apatinė juosta, kortelės, meniu, pradžios puslapis';
  @override
  String get settingsWordsStudy =>
      'mokymosi kortelės, kartojimas su pertraukomis, kaladės, kartojimas';
  @override
  String get settingsWordsIndex =>
      'taisyti, trūkstami užrašai, paieška neranda';
  @override
  String get settingsWordsDictionaries =>
      'reikšmė, apibrėžimas, ieškoti žodžio, žodynas';
  @override
  String get settingsToggleOn => 'Įjungta';
  @override
  String get settingsToggleOff => 'Išjungta';
  @override
  String settingTurnOnFirst(String setting) => 'Pirmiausia įjunkite „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Perjungti į WYSIWYG redaktorių';
  @override
  String get switchToSourceTooltip => 'Perjungti į Markdown šaltinį';
  @override
  String get switchToSourceLabel => 'Šaltinis';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Išvaizda ir skaitymas';
  @override
  String get settingsSectionEditor => 'Redaktorius';
  @override
  String get settingsEditorLook => 'Redaktoriaus išvaizda';
  @override
  String get settingsEditorTidy => 'Markdown tvarkymas';
  @override
  String get settingsSectionReminders => 'PrimINIMAI';
  @override
  String get keyboardShortcutsTitle => 'Klaviatūros santraupos';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteka $name';
  @override
  String get settingsGroupLibraryHint => 'taiko tik šiai bibliotekai';
  @override
  String get settingsGroupAppHint => 'taikoma visoms bibliotekoms';
  @override
  String get settingsAreaGeneral => 'Bendrieji';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Kalba, pranešimų sritis, atnaujinimai' : 'Kalba, atnaujinimai';
  @override
  String get settingsAreaHelp => 'Pagalba ir info';
  @override
  String get settingsHelpHint =>
      'Komandos, Markdown atmintinė, pakeitimų žurnalas, diagnostika';
  @override
  String get settingsAppearanceHint => 'Tekstas, knygos, komiksai';
  @override
  String get settingsSectionDiagnostics => 'Diagnostika';
  @override
  String get settingsAreaJournal => 'Dienoraštis ir kalendorius';
  @override
  String get settingsJournalHint => 'Įrašai, įvykiai, priminimai';
  @override
  String get settingsAreaIndex => 'Indeksas ir paieška';
  @override
  String get settingsIndexHint => 'PDF failai ir knygos, indekso taisymas';
  @override
  String get settingsSectionSearchMisses => 'Jei paieška neranda užrašo';
  @override
  String get reindexSubtitle =>
      'Iš naujo perskaito užrašus iš disko. Pirmiausia išbandykite tai.';
  @override
  String get rebuildIndexSubtitle => 'Pradeda nuo nulio. Užrašai neliečiami.';
  @override
  String get settingsAreaTransfer => 'Importas, konvertavimas, eksportas';
  @override
  String get settingsSectionImport => 'Importas';
  @override
  String get settingsSectionConvert => 'Konvertavimas';
  @override
  String get settingsSectionCalendars => 'Kalendoriai';
  @override
  String get settingsScopeDevice => 'tik šiame įrenginyje';
  @override
  String get settingsScopeLibrary => 'šiai bibliotekai, visuose įrenginiuose';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Katalogai ir keliai';
  @override
  String get settingsAreaTrashHistory => 'Šiukšlinė ir istorija';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Reikia prijungtos fizinės klaviatūros';
  @override
  String get settingsSectionUpdates => 'Atnaujinimai';
  @override
  String get autoUpdateTitle => 'Automatiniai atnaujinimai';
  @override
  String get autoUpdateSubtitle =>
      'Tikrinti GitHub Releases paleidžiant ir kas 6 valandas';
  @override
  String get checkForUpdatesTitle => 'Tikrinti atnaujinimus';
  @override
  String updateAvailableMessage(Object version) => 'Pasiekiama Niman $version';
  @override
  String get updateUpToDate => 'Naudojate naujausią Niman versiją';
  @override
  String get updateNoneFound => 'Naujos versijos dar nerasta';
  @override
  String get updateCheckFailed => 'Nepavyko patikrinti atnaujinimų';
  @override
  String get updateInstallerStarted => 'Diegimo programa paleista';
  @override
  String updateDownloading(Object percent) => 'Atsisiunčiama… $percent %';
  @override
  String get updateLater => 'Vėliau';
  @override
  String get updateInstallPermissionTitle => 'Leiskite įdiegti naujinį';
  @override
  String get updateInstallPermissionBody =>
      'Android vieną kartą paklausia, prieš leisdama Niman diegti savo '
      'naujinius. Įjunkite „Leisti iš šio šaltinio“ Niman programai ir '
      'grįžkite: diegimas tęsis.';
  @override
  String get updateOpenSettings => 'Atverti nustatymus';
  @override
  String get updateInstallerFailed => 'Diegimo programa neatsidarė';
  @override
  String get updateInstallPermissionMissing =>
      'Atnaujinimo įdiegti negalima, kol Niman neturi leidimo diegti '
      'programų. Atsisiųstas failas išsaugotas: „Atsisiųsti“ jį '
      'įdiegia be pakartotinio atsisiuntimo.';
  @override
  String get updateReleasePage => 'Leidimo puslapis';
  @override
  String get updateTestingBuild =>
      'Bandomosios versijos neatsinaujina pačios: kitą įdiekite rankiniu būdu.';
  @override
  String get updateFromAppStore => 'App Store atnaujina Niman.';
  @override
  String get updateFromReleasePage =>
      'Kompiuteryje Niman pats neatsinaujina: atsisiųskite naują versiją '
      'iš GitHub ir įdiekite ją taip, kaip įdiegėte šią.';
  @override
  String get settingsSpellCheckTitle => 'Rašybos patikra';
  @override
  String get settingsSpellCheckSubtitle => 'Paryškina rašybos klaidas rašant.';
  @override
  String get spellCheckDictionaryTitle => 'Žodynas';
  @override
  String get spellCheckDictionarySystem => 'Sistemos numatytasis';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Žodynų parinkimas';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Pasirinkite visas kalbas, kuriose parašyta biblioteka. Žodis praeina, '
      'jei jį atpažįsta bent vienas pasirinktas žodynas; ne pasirinkus – '
      'sistemos kalba.';
  @override
  String get spellCheckNoDictionaries => 'Šioje sistemoje žodynai nerasta.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Rašybos patikra';
  @override
  String get spellCheckTitle => 'Rašyba';
  @override
  String get spellCheckEmpty => 'Rašybos klaidų nėra.';
  @override
  String get spellLanguageLabel => 'Užrašo kalba';
  @override
  String get spellLanguageAuto => 'Bibliotekos kalbos';
  @override
  String get spellLanguageMissing =>
      'Šiai kalbai nėra žodyno: užrašas netikrinamas.';
  @override
  String get spellCheckUnavailable => 'hunspell nėra įdiegtas šioje sistemoje.';
  @override
  String get spellCheckNoSuggestions => 'Pasiūlymų nėra';
  @override
  String spellCheckCount(int count) => '$count tikrinamų';
  @override
  String spellCheckLine(int line) => 'eilutė $line';
  @override
  String get addWordToDictionary => 'Pridėti į žodyną';
  @override
  String get spellCheckIgnore => 'Ignoruoti';

  @override
  String indentWidthValue(int spaces) => '$spaces tarpai';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Šviesumas';
  @override
  String get themeBrightnessSubtitle =>
      'Šviesi, tamsi arba įrenginio nustatymas';
  @override
  String get themeBrightnessSystem => 'Sistema';
  @override
  String get themeBrightnessDay => 'Šviesi';
  @override
  String get themeBrightnessNight => 'Tamsi';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sistema';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Temos';
  @override
  String get themesInUse => 'Naudojama';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nauja tema';
  @override
  String get themeNewName => 'Pavadinimas';
  @override
  String get themeNewStartFrom => 'Pradėti nuo';
  @override
  String get themeNewRandom => 'Atsitiktinės spalvos';
  @override
  String get themeNameTaken => 'Tema tokiu pavadinimu jau yra';
  @override
  String themeDeleteBody(String name) =>
      'Ištrinti „$name“? Jos spalvos dings visam laikui.';
  @override
  String get themeDuplicate => 'Dubliuoti';
  @override
  String get themeMenuTooltip => 'Temos veiksmai';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Redaguoti';
  @override
  String get themeEditorTitle => 'Redaguoti temą';
  @override
  String get themeEditorChrome => 'Sąsaja';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Užduočių sąrašai (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalendorius';
  @override
  String get calendarNewEvent => 'Naujas įvykis';
  @override
  String get calendarAdd => 'Pridėti';
  @override
  String get calendarEndOptional => 'Pabaiga (nebūtina)';
  @override
  String get calendarRemindMe => 'Priminti';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min. prieš';
  @override
  String get calendarLinePreview => 'Eilutė, kaip bus įrašyta';
  @override
  String get calendarAddEvent => 'Pridėti įvykį';
  @override
  String get calendarOpenInFile => 'Atidaryti calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Priminimas $time';
  @override
  String get calendarEndsNever => 'Niekada nesibaigia';
  @override
  String calendarEndsOn(String date) => 'Baigiasi $date';
  @override
  String get calendarSkipAction => 'Praleisti';
  @override
  String get calendarScopeEditTitle => 'Redaguoti pasikartojantį įvykį';
  @override
  String get calendarScopeDeleteTitle => 'Ištrinti pasikartojantį įvykį';
  @override
  String get calendarScopeThis => 'Šis įvykis';
  @override
  String get calendarScopeFollowing => 'Šis ir tolesni įvykiai';
  @override
  String get calendarScopeAll => 'Visi įvykiai';
  @override
  String get calendarEventDay => 'Diena';
  @override
  String get journalCalendarTitle => 'Kalendorius';
  @override
  String get journalCalendarNewTabTitle => 'Atverti įrašus naujoje kortelėje';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Iš kalendoriaus atvertas įrašas gauna savo kortelę, o ne užima '
      'atverto užrašo vietą. Telefone visi užrašai ir taip lieka '
      'atverti.';
  @override
  String get journalEventTimesTitle => 'Įvykių laikai';
  @override
  String get journalEventTimesSubtitle =>
      'Kaip įrašyta failo arba kaip laikrodis jūsų zonoje';
  @override
  String get journalEventTimesWritten => 'Kaip įrašyta';
  @override
  String get journalEventTimesClock => 'Laikrodis';
  @override
  String get themeEditorRolesHint =>
      'Kiekviena spalva pavadinta taip, kaip eksportuotame faile';
  @override
  String get themeEditorDiscardTitle => 'Atmesti pakeitimus';
  @override
  String get themeEditorDiscardBody => 'Pakeistos spalvos nebus išsaugotos';
  @override
  String get themeEditorDiscard => 'Atmesti';
  @override
  String get themeEditorBadColor => 'Naudokite #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Eksportuoti';
  @override
  String themeExportDone(String where) => 'Tema eksportuota į $where';
  @override
  String themeFileFailed(String error) => 'Temos perkelti nepavyko: $error';
  @override
  String get themeImport => 'Importuoti';
  @override
  String get themeImportInvalid => 'Šis failas nėra Niman tema';
  @override
  String themeImportVersion(int version) =>
      'Ši tema iš naujesnio Niman (versija $version)';
  @override
  String themeImportBadRole(String role) => 'Failas nenurodo spalvos „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Sąsijos teksto dydis';
  @override
  String get uiTextScaleSubtitle =>
      'Medis, kortelės ir dialogai; virš sistemos nustatymo';
  @override
  String get noteTextScaleTitle => 'Pastabų teksto dydis';
  @override
  String get noteTextScaleSubtitle =>
      'Redaktorius ir peržiūra visada suderinami';
  @override
  String get sourceFontTitle => 'Šaltinio redaktoriaus šriftas';
  @override
  String get sourceFontSubtitle =>
      'Šriftas, kuriuo surinkta šaltinio sritis; peržiūra išlaiko užrašo '
      'šriftą';
  @override
  String get sourceFontMonospace => 'Vienodo pločio';
  @override
  String get sourceFontSansSerif => 'Be serifų';
  @override
  String get sourceFontSerif => 'Su serifais';
  @override
  String get epubLookTitle => 'Knygų išvaizda';
  @override
  String get epubLookSubtitle =>
      'EPUB knygų tema, šriftas ir teksto dydis, atskirai nuo pastabų';
  @override
  String get epubSameAsApp => 'Kaip programoje';
  @override
  String get epubFontTitle => 'Šriftas';
  @override
  String get epubFontSerif => 'Su užraitais';
  @override
  String get epubFontSans => 'Be užraitų';
  @override
  String get epubFontMono => 'Lygiaplotis';
  @override
  String get epubTextSizeTitle => 'Teksto dydis';
  @override
  String get epubScopeThis => 'Ši knyga';
  @override
  String get epubScopeAll => 'Visos knygos';
  @override
  String get epubScopeThisHint =>
      'Tai, ką čia pakeisite, galioja tik šiai knygai';
  @override
  String get epubScopeAllHint => 'Knygoms be savo pasirinkimų';
  @override
  String get epubUseSharedLook => 'Naudoti visų knygų reikšmes';
  @override
  String get epubThemeForAll => 'Ši kortelė galioja visoms knygoms';
  @override
  String get epubTwoPagesTitle => 'Du puslapiai plačiame ekrane';
  @override
  String get epubHyphenateTitle => 'Žodžių kėlimas';
  @override
  String get epubHyphenateMissing => 'Šios knygos kalbai nėra';
  @override
  String get epubIndentTitle => 'Pirmos eilutės įtrauka';
  @override
  String get epubWeightTitle => 'Teksto storis';
  @override
  String get epubWeightOnlyLiterata => 'Tik su „Literata“';
  @override
  String get epubTabText => 'Tekstas';
  @override
  String get epubTabParagraphs => 'Pastraipos';
  @override
  String get epubTabPage => 'Puslapis';
  @override
  String get epubLetterSpacingTitle => 'Tarpas tarp raidžių';
  @override
  String get epubWordSpacingTitle => 'Tarpas tarp žodžių';
  @override
  String get epubLineSpacingTitle => 'Tarpas tarp eilučių';
  @override
  String get epubParagraphSpacingTitle => 'Tarpas tarp pastraipų';
  @override
  String get epubMarginTitle => 'Paraštės';
  @override
  String get epubColumnAsNotes => 'Kaip užrašų';
  @override
  String get epubJustifyTitle => 'Abipusė lygiuotė';
  @override
  String get epubSpacingNone => 'Nėra';
  @override
  String get epubResetTab => 'Atkurti šią kortelę';
  @override
  String get epubColumnFull => 'Tekstas jau užpildo ekraną';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % knygos · $chapter skyrius iš $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Skyrius ≈ $chapter · Knyga ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min.' : '$hours val. $minutes min.';
  @override
  String get epubProgressShowBook => 'Rodyti pažangą knygoje';
  @override
  String get epubProgressShowTime => 'Rodyti likusį laiką';
  @override
  String get epubProgressShowChapter => 'Rodyti pažangą skyriuje';
  @override
  String get epubMoreTooltip => 'Daugiau šiai knygai';

  @override
  String get epubEditAction => 'Redaguoti tekstą';

  @override
  String get epubEditFromHere => 'Redaguoti nuo čia';

  @override
  String get epubEditPreviousChapter => 'Ankstesnis skyrius';

  @override
  String get epubEditNextChapter => 'Kitas skyrius';

  @override
  String get epubEditChecking => 'Tikrinama, ar šią knygą galima redaguoti…';

  @override
  String get epubEditNeedsLibrary =>
      'Pridėkite knygą į biblioteką, kad galėtumėte ją redaguoti.';

  @override
  String get epubEditProtected =>
      'Ši knyga apsaugota (DRM): jos redaguoti negalima.';

  @override
  String get epubEditSigned =>
      'Šią knygą pasirašė leidėjas: pakeitimas sugadintų parašą.';

  @override
  String get epubEditUnsupportedZip =>
      'Šios knygos failas sukurtas taip, kad jo negalima saugiai perrašyti.';

  @override
  String get epubEditNotABook => 'Šis failas nėra EPUB knyga.';

  @override
  String get epubEditUnreadable =>
      'Šios knygos nepavyko perskaityti, kad būtų galima ją patikrinti.';

  @override
  String epubEditLocked(String reason) => 'Tik skaitymui: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Šio skyriaus redaguoti negalima: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Pakeitimų nėra'
      : count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? '$count pastraipų pakeista'
      : count % 10 == 1
      ? '$count pastraipa pakeista'
      : '$count pastraipos pakeistos';

  @override
  String get epubEditDraftKept => 'Juodraštis išsaugotas šiame įrenginyje';

  @override
  String epubEditStrip(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? 'Neišsaugota: $count pastraipų'
      : count % 10 == 1
      ? 'Neišsaugota: $count pastraipa'
      : 'Neišsaugota: $count pastraipos';

  @override
  String get epubEditStripMerged =>
      'Knyga pasikeitė po to, kai parašėte šiuos pakeitimus. Jie pritaikyti '
      'iš naujo ten, kur tekstas toks pat.';

  @override
  String get epubEditContinue => 'Tęsti redagavimą';

  @override
  String get epubEditDiscard => 'Atmesti';

  @override
  String get epubEditDiscardTitle => 'Atmesti pakeitimus?';

  @override
  String get epubEditDiscardBody =>
      'Neišsaugoti šios knygos pakeitimai bus prarasti. To atšaukti negalima.';

  @override
  String epubEditUnplacedBanner(int count) =>
      'Pakeistoje knygoje nepavyko patalpinti jūsų pastraipų: $count';

  @override
  String get epubEditShow => 'Rodyti';

  @override
  String get epubEditUnplacedTitle => 'Pastraipos, kurių nepavyko patalpinti';

  @override
  String get epubEditUnplacedBody =>
      'Knyga pasikeitė po to, kai jas parašėte. Jos laikomos čia, kol įdėsite '
      'jas į tinkamą vietą arba atmesite.';

  @override
  String get epubEditCopy => 'Kopijuoti';

  @override
  String get epubEditDismiss => 'Atmesti';

  @override
  String get epubEditBookChanged =>
      'Knyga diske pasikeitė nuo jos atidarymo. Ji skaitoma iš naujo.';

  @override
  String get epubEditLoadFailed => 'Šio skyriaus nepavyko atidaryti redaguoti.';

  @override
  String epubEditEditorLabel(String chapter) => 'Redaguojama: $chapter';

  @override
  String get epubEditLineBreak => 'Eilutės lūžis pastraipoje';

  @override
  String get epubEditNewParagraph => 'Nauja pastraipa';

  @override
  String get epubEditLeaveTitle => 'Išeiti su neišsaugotais pakeitimais?';

  @override
  String get epubEditLeaveBody =>
      'Jūsų pakeitimai dar neišsaugoti knygoje. Palikite juos juodraščiu šiame '
      'įrenginyje, kad galėtumėte tęsti vėliau, arba atmeskite: to atšaukti '
      'negalima.';

  @override
  String get epubEditLeaveKeep => 'Palikti juodraštį ir išeiti';

  @override
  String get epubEditPreviousChange => 'Ankstesnis pakeitimas';

  @override
  String get epubEditNextChange => 'Kitas pakeitimas';

  @override
  String get epubEditNoChangeToShow =>
      'Tekste nėra ką parodyti: likę pakeitimai yra pastraipos, kurias '
      'pašalinote.';

  @override
  String get epubEditReadTooltip =>
      'Atgal į skaitymą. Jūsų pakeitimai liks juodraščiu šiame įrenginyje.';

  @override
  String get epubEditSaveTooltip =>
      'Peržiūrėkite pakeitimus, tada išsaugokite juos knygoje';

  @override
  String get epubEditCancelTooltip =>
      'Išeiti iš redaktoriaus. Jei yra pakeitimų, patys pasirenkate, kas su '
      'jais bus.';

  @override
  String get epubReplaceTitle => 'Pakeisti knygoje';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Rezultatai: $hits · skyriai: $chapters';

  @override
  String epubReplaceChosen(int count) => 'pasirinkta: $count';

  @override
  String get epubReplaceChooseAll => 'Pasirinkti visus rezultatus';

  @override
  String get epubReplaceScope =>
      'Ieškoma antraštėse, pastraipose, sąrašų elementuose, citatose ir '
      'išnašose; lentelėse ir kode neieškoma.';

  @override
  String epubReplaceButton(int count) => 'Pakeisti pasirinktus ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ virsta „$after“';

  @override
  String epubReplaceDone(int count) => 'Pakeista: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nepakeista: $count';

  @override
  String get epubReplaceWhyLocked => 'tekste, kurio negalima redaguoti';

  @override
  String get epubReplaceWhyChanged => 'tekstas tuo metu pasikeitė';

  @override
  String get epubReplaceWhyEmpties => 'iš pastraipos nieko neliktų';

  @override
  String get epubReplaceWhyLink => 'nuoroda liktų be teksto';

  @override
  String get epubReplaceWhyUnwritable => 'žodžių ten įrašyti negalima';

  @override
  String get epubReplaceWhyUnopened => 'skyriaus nepavyko atidaryti';

  @override
  String get epubLockBytes =>
      'jos teksto negalima įrašyti atgal baitas į baitą';

  @override
  String get epubLockNotXml => 'skyrius nėra tinkamai sudarytas';

  @override
  String get epubLockNoBody => 'skyrius neturi turinio dalies';

  @override
  String get epubLockNotTraced => 'nepavyko rasti jo vietos knygoje';

  @override
  String get epubLockSeveralElements =>
      'jis sudarytas iš kelių knygos elementų';

  @override
  String get epubLockMergedCells => 'lentelė su sujungtais langeliais';

  @override
  String get epubLockNestedTable => 'lentelė lentelėje';

  @override
  String get epubLockUnevenRows =>
      'lentelė, kurios eilutėse skirtingas langelių skaičius';

  @override
  String get epubLockSvg => 'vektorinis piešinys';

  @override
  String get epubLockFormula => 'formulė';

  @override
  String get epubLockForeign =>
      'jame yra elementas, kurio tekstas negali išlaikyti';

  @override
  String get epubLockMissingPicture => 'paveikslėlis, kurio knygoje nėra';

  @override
  String get epubLockCode => 'kodas';

  @override
  String get epubLockTerm => 'apibrėžimų sąrašo terminas';

  @override
  String get epubLockCallout => 'paryškintas langelis arba diagrama';

  @override
  String get epubLockTextAfterList => 'žodžiai po įdėtojo sąrašo';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML blokas';

  @override
  String get epubLockLinkDefinition => 'nuorodos apibrėžimas';

  @override
  String get epubLockColumns => 'stulpeliai';

  @override
  String get epubLockAppBlock => 'blokas, kurio knyga negali talpinti';

  @override
  String get epubLockContents => 'knygos turinys';

  @override
  String epubFailNotStorable(String what) =>
      'Knyga negali išsaugoti šito: $what.';

  @override
  String get epubFailNoteAdded =>
      'Išnašos pridėti negalima: skyriaus išnašos priklauso knygai.';

  @override
  String get epubFailNoteStillCited =>
      'Išnašos tekstas pašalintas, nors skyrius vis dar ją cituoja.';

  @override
  String get epubFailDanglingNote => 'Yra nuoroda į išnašą, kurios nėra.';

  @override
  String get epubFailTableColumns =>
      'Lentelės stulpelių pridėti ar pašalinti negalima.';

  @override
  String get epubFailTableAlignment =>
      'Lentelės stulpeliams negalima nustatyti lygiavimo.';

  @override
  String get epubFailTaskBox =>
      'Žymimojo langelio prie sąrašo elemento pridėti ar jo nuimti negalima.';

  @override
  String get epubFailKindChange => 'Bloko negalima paversti šios rūšies bloku.';

  @override
  String get epubFailNoPlace => 'Skyriuje nėra vietos šiam blokui.';

  @override
  String get epubFailFormatting =>
      'Šios pastraipos formatavimo pakeisti negalima.';

  @override
  String get epubFailRunsMerge =>
      'Pašalinus tai, tekstas abipus susilietų į vieną pastraipą.';

  @override
  String get epubFailItemShape =>
      'Sąrašo elementas ar išnaša gali turėti tik vieną bloką.';

  @override
  String get epubFailEmptyChapter => 'Skyriuje neliktų teksto.';

  @override
  String get epubFailUnreadable => 'Knygos bloko nepavyko saugiai perskaityti.';

  @override
  String get epubFailMismatch =>
      'Skyrius nebūtų perskaitomas atgal taip, kaip buvo parašytas.';

  @override
  String get epubFailMalformed => 'Skyrius nebūtų tinkamai sudarytas.';

  @override
  String get epubEditElsewhere => 'Ši knyga redaguojama kitoje vietoje.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? 'Knygoje „$book“ pakeista $count pastraipų'
      : count % 10 == 1
      ? 'Knygoje „$book“ pakeista $count pastraipa'
      : 'Knygoje „$book“ pakeistos $count pastraipos';

  @override
  String get epubReviewWorking => 'Skaitomi jūsų pakeitimai…';

  @override
  String get epubReviewKindChanged => 'Pakeista';

  @override
  String get epubReviewKindReformatted => 'Pakeistas formatavimas';

  @override
  String get epubReviewKindAdded => 'Pridėta';

  @override
  String get epubReviewKindRemoved => 'Pašalinta';

  @override
  String get epubReviewKindMoved => 'Perkelta';

  @override
  String get epubReviewBefore => 'Prieš';

  @override
  String get epubReviewAfter => 'Po';

  @override
  String get epubReviewUndo => 'Anuliuoti šį pakeitimą';

  @override
  String epubReviewHintFollow(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? 'Atnaujinama $count jūsų pastabų žymių'
      : count % 10 == 1
      ? 'Atnaujinama $count jūsų pastabų žymė'
      : 'Atnaujinamos $count jūsų pastabų žymės';

  @override
  String epubReviewHintLost(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? '$count žymių lieka savo pastabose, o knygoje joms vietos nebėra'
      : count % 10 == 1
      ? '$count žymė lieka savo pastaboje, o knygoje jai vietos nebėra'
      : '$count žymės lieka savo pastabose, o knygoje joms vietos nebėra';

  @override
  String epubReviewHighlights(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? '$count paryškinimų seka tekstą'
      : count % 10 == 1
      ? '$count paryškinimas seka tekstą'
      : '$count paryškinimai seka tekstą';

  @override
  String epubReviewAnnotations(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? '$count anotacijų seka tekstą'
      : count % 10 == 1
      ? '$count anotacija seka tekstą'
      : '$count anotacijos seka tekstą';

  @override
  String epubReviewBookmarks(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? '$count žymių seka tekstą'
      : count % 10 == 1
      ? '$count žymė seka tekstą'
      : '$count žymės seka tekstą';

  @override
  String epubReviewLinks(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? 'Atnaujinama $count nuorodų į šią knygą'
      : count % 10 == 1
      ? 'Atnaujinama $count nuoroda į šią knygą'
      : 'Atnaujinamos $count nuorodos į šią knygą';

  @override
  String epubReviewLost(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? '$count ištraukų knygoje nebeturi vietos. Jų paryškinimai lieka '
            'pastabose.'
      : count % 10 == 1
      ? '$count ištrauka knygoje nebeturi vietos. Jos paryškinimas lieka '
            'pastaboje.'
      : '$count ištraukos knygoje nebeturi vietos. Jų paryškinimai lieka '
            'pastabose.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? '$count citatų, kurias pakeitėte pastabose, paliekama tokių, kokios '
            'yra.'
      : count % 10 == 1
      ? '$count citata, kurią pakeitėte pastabose, paliekama tokia, kokia yra.'
      : '$count citatos, kurias pakeitėte pastabose, paliekamos tokios, '
            'kokios yra.';

  @override
  String epubReviewUnread(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? 'Nepavyko perskaityti $count pastabų. Bandoma dar kartą išsaugant.'
      : count % 10 == 1
      ? 'Nepavyko perskaityti $count pastabos. Bandoma dar kartą išsaugant.'
      : 'Nepavyko perskaityti $count pastabų. Bandoma dar kartą išsaugant.';

  @override
  String get epubReviewTrash =>
      'Knyga tokia, kokia buvo, patenka į šiukšlinę, iš kurios galite ją '
      'atkurti.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sinchronizavimas dar kartą išsiųs visą failą ($size).';

  @override
  String get epubReviewNoTrash =>
      'Šiukšlinė išjungta: kelio atgal į knygą, kokia buvo, nėra.';

  @override
  String get epubReviewNoTrashConfirm => 'Išsaugoti be kelio atgal';

  @override
  String get epubReviewCannot => 'Šios pastraipos negalima įrašyti';

  @override
  String get epubReviewGoTo => 'Eiti į pastraipą';

  @override
  String get epubReviewSave => 'Išsaugoti knygoje';

  @override
  String get epubReviewDiscardAll => 'Atmesti viską';

  @override
  String get epubReviewKeepWriting => 'Rašyti toliau';

  @override
  String get epubCoverMenu => 'Nustatyti viršelį…';

  @override
  String get epubCoverTitle => 'Nustatyti viršelį';

  @override
  String get epubCoverCurrent => 'Dabartinis viršelis';

  @override
  String get epubCoverNew => 'Naujas viršelis';

  @override
  String get epubCoverChoose => 'Pasirinkti paveikslėlį…';

  @override
  String get epubCoverFromLibrary => 'Iš bibliotekos…';

  @override
  String get epubCoverPaste => 'Įklijuoti paveikslėlį';

  @override
  String get epubCoverLink => 'Paveikslėlio adresas';

  @override
  String get epubCoverClipboardEmpty => 'Iškarpinėje nėra paveikslėlio.';

  @override
  String get epubCoverNotAPicture =>
      'Tai nėra paveikslėlis, kurį Niman gali perskaityti.';

  @override
  String get epubCoverTooLarge => 'Šis paveikslėlis per didelis.';

  @override
  String get epubRewriteUnsaved =>
      'Ši knyga redaguojama arba turi neišsaugotų pakeitimų. Išsaugokite '
      'arba atmeskite juos, tada bandykite dar kartą.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Tuo metu knyga diske pasikeitė ir nieko neįrašyta. Bandykite dar kartą.';

  @override
  String get epubCoverSet => 'Viršelis nustatytas.';

  @override
  String get epubCoverSetTrash =>
      'Viršelis nustatytas. Knyga tokia, kokia buvo, yra šiukšlinėje.';

  @override
  String get epubDetailsMenu => 'Redaguoti informaciją…';

  @override
  String get epubDetailsTitle => 'Redaguoti informaciją';

  @override
  String get epubDetailsTitleMissing => 'Knygai reikia pavadinimo.';

  @override
  String get epubDetailsAddAuthor => 'Pridėti autorių';

  @override
  String get epubDetailsSortedAs => 'Rikiuojama kaip';

  @override
  String get epubDetailsNumber => 'Numeris';

  @override
  String get epubDetailsNumberWrong =>
      'Įrašykite skaičių, pavyzdžiui, 3 arba 2.5.';

  @override
  String get epubDetailsYear => 'Metai';

  @override
  String get epubDetailsYearWrong =>
      'Įrašykite metus skaitmenimis, pavyzdžiui, 1923.';

  @override
  String get epubDetailsPublisher => 'Leidykla';

  @override
  String get epubDetailsLanguageWrong =>
      'Įrašykite kalbos kodą, pavyzdžiui, lt, en arba pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikatorius: $id';

  @override
  String get epubDetailsSubjects => 'Temos';

  @override
  String get epubDetailsAddSubject => 'Pridėti temą';

  @override
  String get epubDetailsDescriptionNote =>
      'Šis aprašymas turi formatavimą, kuris dings, jei jį pakeisite.';

  @override
  String get epubDetailsSavedTrash =>
      'Išsaugota knygoje. Knyga tokia, kokia buvo, yra šiukšlinėje.';

  @override
  String get epubContentsDamaged =>
      'Šios knygos turinys yra faile su klaidomis, todėl jo redaguoti '
      'negalima.';

  @override
  String get epubContentsEdit => 'Redaguoti turinį';

  @override
  String get epubContentsNone => 'Ši knyga neturi turinio.';

  @override
  String get epubContentsAddHere => 'Pridėti įrašą čia';

  @override
  String get epubContentsFind => 'Rasti antraštes tekste';

  @override
  String get epubContentsNoHeadings =>
      'Tekste nėra antraščių, kurių dar nebūtų turinyje.';

  @override
  String get epubContentsNote =>
      'Pašalinus įrašą skyrius nepašalinamas: tekstas, paryškinimai ir '
      'nuorodos lieka savo vietose.';

  @override
  String get epubContentsNotShown =>
      'Skaitant nerodomas: neturi pavadinimo arba neturi ko atverti.';

  @override
  String get epubContentsFromText => 'Iš teksto';

  @override
  String get epubContentsDiffers =>
      'Ši knyga turi du turinius, naujesnėms ir senesnėms skaityklėms, ir '
      'jie nesutampa. Įrašius jie sutaps.';

  @override
  String get epubContentsOnlyStart =>
      'Šiame skyriuje nieko negalima pažymėti, todėl įrašas atveria jo '
      'pradžią.';

  @override
  String get epubContentsEmpty => 'Turinyje turi būti bent vienas įrašas.';

  @override
  String epubContentsLevel(int level) => '$level lygis';

  @override
  String get shelfDescriptionMore => 'Rodyti daugiau';

  @override
  String get shelfDescriptionLess => 'Rodyti mažiau';

  @override
  String get epubReviewUnplacedNote => 'Nepadėta: lieka jūsų juodraštyje';

  @override
  String get epubReviewEmpty => 'Nėra ką išsaugoti.';

  @override
  String get epubReviewBroken => 'Nepavyko peržiūrėti pakeitimų.';

  @override
  String get epubReviewBrokenChanged =>
      'Knyga diske pasikeitė. Grįžkite į redaktorių: knyga bus perskaityta iš '
      'naujo.';

  @override
  String get epubSaving => 'Išsaugoma…';

  @override
  String get epubSaved => 'Išsaugota knygoje.';

  @override
  String get epubSaveChanged =>
      'Knyga diske pasikeitė, kol rašėte. Jūsų pakeitimai pritaikyti naujam '
      'jos tekstui: peržiūrėkite juos ir išsaugokite dar kartą.';

  @override
  String get epubSaveUnverified =>
      'Nauja knyga neatitiko senosios, todėl nieko nepakeista.';

  @override
  String get epubSaveRefused =>
      'Šios knygos nebegalima redaguoti, todėl nieko nepakeista.';

  @override
  String get epubSaveUnwritable =>
      'Knygos nepavyko įrašyti: nėra vietos arba leidimo. Nieko nepakeista.';

  @override
  String get epubSaveStale =>
      'Tekstas pasikeitė tikrinant pakeitimus. Peržiūrėkite juos ir '
      'išsaugokite dar kartą.';

  @override
  String epubSavedNotesFailed(int count) =>
      count % 100 >= 11 && count % 100 <= 19 || count % 10 == 0
      ? 'Knyga išsaugota, bet nepavyko atnaujinti $count pastabų.'
      : count % 10 == 1
      ? 'Knyga išsaugota, bet nepavyko atnaujinti $count pastabos.'
      : 'Knyga išsaugota, bet nepavyko atnaujinti $count pastabų.';

  @override
  String get epubSaveTryAgain => 'Bandyti dar kartą';

  @override
  String get epubSaveUnexpected =>
      'Knygos nepavyko išsaugoti. Nieko nepakeista; išsami informacija yra '
      'žurnale.';

  @override
  String get epubShowControlsHint => 'Rodyti valdiklius';
  @override
  String get epubStatusClockTitle => 'Laikas visame ekrane';
  @override
  String get epubStatusBatteryTitle => 'Baterija visame ekrane';
  @override
  String get epubStatusSubtitle => 'Skaitant knygą visame ekrane';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Skaityti garsiai';
  @override
  String get readAloudFromHere => 'Skaityti garsiai nuo čia';
  @override
  String get readAloudStop => 'Baigti skaityti';
  @override
  String get readAloudPrevious => 'Ankstesnė pastraipa';
  @override
  String get readAloudNext => 'Kita pastraipa';
  @override
  String get readAloudPause => 'Pristabdyti';
  @override
  String get readAloudResume => 'Tęsti';
  @override
  String readAloudSpeed(String speed) => 'Greitis $speed';
  @override
  String get readAloudSpeedTitle => 'Greitis';
  @override
  String get readAloudVoice => 'Balsas';
  @override
  String get readAloudVoiceTitle => 'Balsas ir greitis';
  @override
  String readAloudVoiceNumber(int n) => 'Balsas $n';
  @override
  String get readAloudDefault => 'Numatytasis balsas';
  @override
  String get readAloudLanguage => 'Kalba';
  @override
  String get readAloudFromBook => 'iš knygos';
  @override
  String get readAloudOnDevice => 'įrenginyje';
  @override
  String get readAloudNeedsNetwork => 'reikia tinklo';
  @override
  String readAloudListen(String voice) => 'Klausyti: $voice';
  @override
  String get readAloudSettings => 'Teksto vertimo kalba nustatymai';
  @override
  String get readAloudBackToVoice => 'Atgal prie balso';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · pastraipa $paragraph iš $paragraphs';
  @override
  String get readAloudPaused => 'Pristabdyta';
  @override
  String get readAloudDeviceVoice => 'įrenginio balsas';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Nėra balso kalbai: $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ši knyga yra kalba $language, bet įrenginyje jai nėra balso. Galite jį '
      'įdiegti sistemos teksto vertimo kalba nustatymuose arba skaityti '
      'numatytuoju balsu.';
  @override
  String get readAloudUseDefault => 'Naudoti numatytąjį balsą';
  @override
  String get readAloudInstallVoice => 'Įdiegti balsą';
  @override
  String get readAloudSample => 'Taip skaito šis balsas.';
  @override
  String get readAloudChannel => 'Skaitymas garsiai';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Nuorodos formatas';
  @override
  String get linkTypeSubtitle => 'Ką nuorodos mygtukas įrašo redaktoriuje';
  @override
  String get linkTypeWikilink => 'Vikinuoroda';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Atnaujinti nuorodas pervadinus ar perkėlus';
  @override
  String get linkUpdateSubtitle =>
      'Kas nutinka nuorodoms į pervadintą ar perkeltą užrašą ar aplanką';
  @override
  String get linkUpdateAutomatic => 'Automatiškai';
  @override
  String get linkUpdateAsk => 'Klausti kiekvieną kartą';
  @override
  String get linkUpdateNever => 'Niekada';
  @override
  String get linkUpdateAskTitle => 'Atnaujinti nuorodas?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Užrašai, nurodantys į perkeltą elementą: $notes. Atnaujinti jų '
      'nuorodas?';
  @override
  String get linkUpdateConfirm => 'Atnaujinti';
  @override
  String get linkUpdateKeep => 'Palikti kaip yra';
  @override
  String get newItemLocationTitle => 'Naujų pastabų ir katalogų kūrimas';
  @override
  String get newItemLocationRoot => 'Bibliotekos šaknyje';
  @override
  String get newItemLocationOpenNote => 'Atidarytos pastabos kataloge';
  @override
  String get indentWidthTitle => 'Įtraukos plotis';
  @override
  String get indentWidthSubtitle =>
      'Tarpų skaičius, pridedamas kiekvienu įtraukos lygmenyje redaktoriuje';
  @override
  String get languageTitle => 'Kalba';
  @override
  String get languageSubtitle => 'Pati programos teksto kalba';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get weekStartTitle => 'Pirmoji savaitės diena';
  @override
  String get weekStartSubtitle =>
      'Nuo kurios dienos kalendoriai pradeda savaitę. Pagal numatytuosius '
      'sistemos; čia pasirinkta diena galioja visuose bibliotekos '
      'įrenginiuose.';
  @override
  String get weekStartSystem => 'Sistema';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Pridėti elementą';
  @override
  String get listAddTooltip => 'Pridėti elementą';
  @override
  String get listEmpty => 'Elementų dar nėra';
  @override
  String get listDragHandleLabel => 'Keisti elemento tvarką';
  @override
  String get shoppingListName => 'Pirkinių sąrašas';
  @override
  String get checklistName => 'Kontrolinis sąrašas';
  @override
  String get shoppingQuantityLabel => 'Kiekis';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Įrašų dar nėra';
  @override
  String get audioRecord => 'Įrašyti';
  @override
  String get audioStop => 'Stabdyti';
  @override
  String get audioPlay => 'Groti';
  @override
  String get audioDelete => 'Ištrinti įrašą';
  @override
  String get audioImport => 'Importuoti garso failą';
  @override
  String get audioRecording => 'Įrašoma…';
  @override
  String get audioPermissionDenied =>
      'Nėra leidimo naudoti mikrofoną — jis reikalingas įrašymui.';
  @override
  String get newAudioNoteTitle => 'Nauja balso pastaba';
  @override
  String get newAudioNoteDefault => 'Mano įrašas';
  @override
  String get showAudioTooltip => 'Rodyti įrašus';
  @override
  String get audioMessageHint => 'Parašykite pastabą…';
  @override
  String get audioSend => 'Siųsti';
  @override
  String get audioRename => 'Pervadinti įrašą';
  @override
  String get audioDescriptionHint => 'Aprašykite šį įrašą…';
  @override
  String get audioEditDescription => 'Redaguoti aprašą';
  @override
  String get audioCopyDescription => 'Kopijuoti aprašą';
  @override
  String get audioDescriptionCopied => 'Aprašas nukopijuotas';
  @override
  String get audioDeleteNote => 'Ištrinti pastabą';
  @override
  String get audioEditNote => 'Redaguoti pastabą';
  @override
  String get audioPause => 'Pristabdyti';
  @override
  String get audioSpeed => 'Atkūrimo greitis';
  @override
  String get audioEditTitle => 'Redaguoti pavadinimą';
  @override
  String get audioTitleHint => 'Įrašo pavadinimas…';
  @override
  String audioUntitled(int n) => 'Įrašas $n';
  @override
  String get audioMoreActions => 'Daugiau veiksmų';
  @override
  String get audioDiscardRecording => 'Atmesti įrašą';
  @override
  String get audioPauseRecording => 'Pristabdyti įrašymą';
  @override
  String get audioResumeRecording => 'Tęsti įrašymą';
  @override
  String get audioRecordingPaused => 'Pristabdyta';
  @override
  String get audioSavingRecording => 'Išsaugoma…';

  @override
  String get audioSlideUpToLock => 'Perbraukite aukštyn, kad užrakintumėte';
  @override
  String get audioPlayFailed => 'Nepavyko paleisti garso';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Greita pastaba';
  @override
  String get trayOpen => 'Atverti Niman';
  @override
  String get trayQuit => 'Baigti';
  @override
  String get closeToTrayTitle => 'Užverti į dėklą';
  @override
  String get closeToTraySubtitle =>
      'Lango × paslepia Niman ir palieka jį veikti, todėl priminimai vis dar '
      'ateina. Baigiama iš piktogramos meniu.';
  @override
  String get shortcutNewTodo => 'Nauja užduotis';
  @override
  String get shortcutNewNote => 'Nauja pastaba';
  @override
  String get shortcutNewList => 'Naujas sąrašas';
  @override
  String get shortcutNewAudio => 'Nauja balso pastaba';
  @override
  String get shortcutToggleSidebar => 'Rodyti arba slėpti filtrą';
  @override
  String get shortcutCloseTab => 'Uždaryti dabartinį užrašą';
  @override
  String get shortcutReopenTab => 'Atkurti uždarytą kortelę';
  @override
  String get shortcutNextTab => 'Kitas atvertas užrašas';
  @override
  String get shortcutPreviousTab => 'Ankstesnis atvertas užrašas';
  @override
  String get shortcutNoteBack => 'Atgal';
  @override
  String get shortcutNoteForward => 'Pirmyn';
  @override
  String get shortcutEditorSection => 'Redaktoriuje';
  @override
  String get shortcutFormatSection => 'Formatavimas';
  @override
  String get shortcutCursorSection => 'Žymeklis ir pasirinkimas';
  @override
  String get cursorWordLeft => 'Žodis kairėn';
  @override
  String get cursorWordRight => 'Žodis dešinėn';
  @override
  String get cursorRowStart => 'Rodomos eilutės pradžia';
  @override
  String get cursorRowEnd => 'Rodomos eilutės pabaiga';
  @override
  String get cursorLineStart => 'Eilutės pradžia';
  @override
  String get cursorLineEnd => 'Eilutės pabaiga';
  @override
  String get cursorNoteStart => 'Užrašo pradžia';
  @override
  String get cursorNoteEnd => 'Užrašo pabaiga';
  @override
  String get cursorParagraphUp => 'Ankstesnė pastraipa';
  @override
  String get cursorParagraphDown => 'Kita pastraipa';
  @override
  String get cursorPageUp => 'Puslapis aukštyn';
  @override
  String get cursorPageDown => 'Puslapis žemyn';
  @override
  String get cursorDeleteWordBefore => 'Ištrinti žodį prieš';
  @override
  String get cursorDeleteWordAfter => 'Ištrinti žodį po';
  @override
  String get cursorDeleteToLineStart => 'Ištrinti iki eilutės pradžios';
  @override
  String get cursorDeleteToLineEnd => 'Ištrinti iki eilutės pabaigos';
  @override
  String cursorSelect(String what) => 'Pasirinkti: $what';
  @override
  String get shortcutFind => 'Ieškoti';
  @override
  String get shortcutReplace => 'Ieškoti ir pakeisti';
  @override
  String get shortcutSavingNote =>
      'Pakeitimai išsaugomi automatiškai, todėl išsaugojimo santraukos '
      'nėra.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Įkeliama…';
  @override
  String get noteStatusSaving => 'Įrašoma…';
  @override
  String get noteStatusUnsaved => 'Neįrašyta';
  @override
  String get noteStatusSaved => 'Įrašyta';
  @override
  String get noteStatusError => 'Klaida';
  @override
  String get noteStatusSaveFailed => 'Neišsaugota · bandyti dar kartą';
  @override
  String get noteSaveFailedSnack =>
      'Užrašo išsaugoti nepavyko. Niman bandys dar kartą.';
  @override
  String get noteStatusGone => 'Nėra diske · įrašyti iš naujo';
  @override
  String get noteGoneSnack =>
      'Šio užrašo diske nebėra. Jo tekstas išsaugotas čia – '
      'bakstelėkite būseną, kad įrašytumėte iš naujo.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Nepavyko įrašyti „$name“. Jo tekstas išsaugotas atmintyje.';
  @override
  String get noteChangedOnDisk =>
      'Kita programa pakeitė šį užrašą. Ta versija išsaugota istorijoje.';
  @override
  String get noteNotText =>
      'Šis failas nėra tekstinis užrašas, todėl Niman negali jo čia parodyti.';
  @override
  String get noteReadAsWindows1252 =>
      'Šis failas nėra UTF-8, todėl jis perskaitytas kaip Windows-1252. '
      'Išsaugant jis bus įrašytas UTF-8 formatu.';
  @override
  String get noteLoadFailed => 'Šio užrašo atidaryti nepavyko.';
  @override
  String get noteLoadMissing => 'Šio užrašo failo diske nebėra.';
  @override
  String get noteLoadDenied => 'Niman neturi leidimo skaityti šio užrašo.';
  @override
  String get noteLoadLocked =>
      'Kita programa naudoja šį užrašą. Pabandykite dar kartą po akimirkos.';
  @override
  String wordCount(int count) => count % 100 >= 11 && count % 100 <= 19
      ? '$count žodžių'
      : switch (count % 10) {
          1 => '$count žodis',
          0 => '$count žodžių',
          _ => '$count žodžiai',
        };
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Žodžių tikslas: $count / $goal';
  @override
  String get outlineTooltip => 'Struktūra';
  @override
  String get outlineNoHeadings => 'Antraščių nėra';
  @override
  String get outlineNoTitle => '(be pavadinimo)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Paryškintas';
  @override
  String get toolbarItalic => 'Kursyvas';
  @override
  String get toolbarStrikethrough => 'Perbrauktas';

  @override
  String get toolbarHighlight => 'Paryškinimas';
  @override
  String get toolbarSuperscript => 'Viršutinis indeksas';
  @override
  String get toolbarUnderline => 'Pabrauktas';
  @override
  String get toolbarLink => 'Nuoroda';
  @override
  String get toolbarCode => 'Kodo blokas';
  @override
  String get toolbarImage => 'Įterpti vaizdą';
  @override
  String get toolbarTable => 'Lentelė';

  @override
  String get toolbarColumns => 'Stulpeliai';

  @override
  String get columnsLeft => 'Kairysis stulpelis';

  @override
  String get columnsRight => 'Dešinysis stulpelis';
  @override
  String get tableRow => 'Eilutė';
  @override
  String get tableColumn => 'Stulpelis';
  @override
  String get tableAddRowAbove => 'Įterpti eilutę virš';
  @override
  String get tableAddRowBelow => 'Įterpti eilutę po';
  @override
  String get tableMoveRowUp => 'Perkelti eilutę aukštyn';
  @override
  String get tableMoveRowDown => 'Perkelti eilutę žemyn';
  @override
  String get tableDuplicateRow => 'Dubliuoti eilutę';
  @override
  String get tableDeleteRow => 'Ištrinti eilutę';
  @override
  String get tableAddColumnLeft => 'Įterpti stulpelį kairėje';
  @override
  String get tableAddColumnRight => 'Įterpti stulpelį dešinėje';
  @override
  String get tableMoveColumnLeft => 'Perkelti stulpelį kairėn';
  @override
  String get tableMoveColumnRight => 'Perkelti stulpelį dešinėn';
  @override
  String get tableAlignLeft => 'Lygiuoti kairėje';
  @override
  String get tableAlignCenter => 'Centruoti';
  @override
  String get tableAlignRight => 'Lygiuoti dešinėje';
  @override
  String get tableDuplicateColumn => 'Dubliuoti stulpelį';
  @override
  String get tableDeleteColumn => 'Ištrinti stulpelį';
  @override
  String get tableSortAscending => 'Rikiuoti pagal stulpelį (A → Z)';
  @override
  String get tableSortDescending => 'Rikiuoti pagal stulpelį (Z → A)';
  @override
  String get tableAddRow => 'Pridėti eilutę';
  @override
  String get tableAddColumn => 'Pridėti stulpelį';
  @override
  String get cheatsheetTitle => 'Markdown atmintinė';
  @override
  String get cheatsheetCopy => 'Kopijuoti';
  @override
  String get cheatsheetCopied => 'Nukopijuota';
  @override
  String get copyCode => 'Kopijuoti kodą';
  @override
  String get codeCopied => 'Kodas nukopijuotas';
  @override
  String get cheatsheetInsert => 'Įterpti į užrašą';
  @override
  String get cheatHeadings => 'Antraštės';
  @override
  String get cheatEmphasis => 'Paryškintas, kursyvas, perbrauktas';
  @override
  String get cheatHtmlFormats => 'Pabrauktas, viršutinis, apatinis indeksas';
  @override
  String get cheatLists => 'Sąrašai';
  @override
  String get cheatChecklists => 'Kontroliniai sąrašai';
  @override
  String get cheatQuotes => 'Citatos';

  @override
  String get cheatCallouts => 'Išskirti blokai';
  @override
  String get cheatLinks => 'Nuorodos';
  @override
  String get cheatWikilinks => 'Nuorodos į užrašus';
  @override
  String get cheatEmbeds => 'Paveikslėliai ir įterpiniai';
  @override
  String get cheatTags => 'Žymės';
  @override
  String get cheatInlineCode => 'Kodas sakinyje';
  @override
  String get cheatCodeBlocks => 'Kodo blokai';
  @override
  String get cheatMath => 'Matematika';
  @override
  String get cheatTables => 'Lentelės';

  @override
  String get cheatColumns => 'Stulpeliai';
  @override
  String get cheatFootnotes => 'Išnašos';
  @override
  String get cheatRule => 'Horizontali linija';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB metaduomenys';
  @override
  String get cheatTemplates => 'Šablonų vietos rezervavimo ženklai';
  @override
  String get menuAddLink => 'Pridėti nuorodą';
  @override
  String get menuAddExternalLink => 'Pridėti išorinę nuorodą';
  @override
  String get menuOpenLink => 'Atidaryti nuorodą';
  @override
  String get menuCopyLink => 'Kopijuoti nuorodą';
  @override
  String get menuFormat => 'Formatas';
  @override
  String get menuParagraph => 'Pastraipa';
  @override
  String get menuInsert => 'Įterpti';
  @override
  String get menuBody => 'Pagrindinis tekstas';
  @override
  String get formatSubscript => 'Apatinis indeksas';
  @override
  String get formatInlineCode => 'Kodas';
  @override
  String get insertFootnote => 'Išnaša';
  @override
  String get insertCallout => 'Išskirtas blokas';
  @override
  String get insertRule => 'Horizontali linija';
  @override
  String get insertCodeBlock => 'Kodo blokas';
  @override
  String get insertMathBlock => 'Matematikos blokas';
  @override
  String get menuHeadingWord => 'Antraštė';
  @override
  String get toolbarHeading => 'Antraštė';
  @override
  String get toolbarList => 'Sąrašas';
  @override
  String get toolbarOrderedList => 'Numeruotas sąrašas';
  @override
  String get toolbarChecklist => 'Kontrolinis sąrašas';
  @override
  String get toolbarQuote => 'Citata';
  @override
  String get toolbarIndent => 'Įtrauka';
  @override
  String get toolbarOutdent => 'Atleisti įtrauką';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Įrankiai';
  @override
  String get formatPanelOpen => 'Formatavimo skydelis';
  @override
  String get toolbarInlineMath => 'Formulė eilutėje';
  @override
  String get toolbarEmbedNote => 'Įterpti užrašą';
  @override
  String get formatPanelBack => 'Atgal į klaviatūrą';
  @override
  String get formatPanelBody => 'Tekstas';
  @override
  String get formatPanelImage => 'Vaizdas';
  @override
  String get formatPanelNoImage =>
      'Už bibliotekos ribų nėra kur nukopijuoti vaizdo';
  @override
  String get editorToolsTitle => 'Redaktoriaus įrankiai';
  @override
  String get toolCountListTitle => 'Suskaičiuoti sąrašą';
  @override
  String get toolCountListSubtitle =>
      'Sudeda tai, ką eilutės išvardija, kaip žymimąjį sąrašą';
  @override
  String get toolCountListNeedsList =>
      'Šiame užraše nėra sąrašo, kurį būtų galima suskaičiuoti';
  @override
  String get tallySourceLabel => 'Sąrašas';
  @override
  String get tallyCutLabel => 'Kiekvieną eilutę skaityti kaip';
  @override
  String get tallyCutDash => 'Vardas - reikšmės';
  @override
  String get tallyCutColon => 'Vardas: reikšmės';
  @override
  String get tallyCutCommas => 'Kableliais atskirtos reikšmės';
  @override
  String get tallyCutWhole => 'Visa eilutė kaip viena reikšmė';
  @override
  String get tallySortLabel => 'Tvarka';
  @override
  String get tallySortCount => 'Daugiausia pirmiausia';
  @override
  String get tallySortAlphabetical => 'Abėcėlės tvarka';
  @override
  String get tallySortFirstSeen => 'Sąrašo tvarka';
  @override
  String get tallyInsert => 'Įterpti';
  @override
  String get tallyUpdate => 'Atnaujinti';
  @override
  String get tallyNothingToCount => 'Čia nėra ko skaičiuoti';
  @override
  String get headingDialogTitle => 'Antraštės lygis';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Redaktoriaus įrankių juosta';
  @override
  String get toolbarSettingsHint =>
      'Tempkite, kad keistumėte tvarką; akis rodo arba slepia mygtuką.';
  @override
  String get toolbarShowButton => 'Rodyti';
  @override
  String get toolbarHideButton => 'Slėpti';
  @override
  String get toolbarResetOrder => 'Atkurti numatytąjį';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Rodyti peržiūrą';
  @override
  String get showEditorTooltip => 'Rodyti redaktorių';
  @override
  String get noteModeEdit => 'Redaguoti';
  @override
  String get noteModeRead => 'Skaityti';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Ieškoti pastabose';
  @override
  String get searchModeWords => 'Žodžiai';
  @override
  String get searchModeContains => 'Turi';
  @override
  String get searchEmptyHint =>
      'Rašykite, kad ieškotumėte bibliotekoje. Pridėkite filtrų, pvz., #žyma, '
      'in:aplankas ar status:draft; mygtukas ? rodo sintaksę';
  @override
  String get searchTooShortHint => 'Rašykite bent 2 simbolius';
  @override
  String get searchBooksTitle => 'Ieškoti PDF failuose ir knygose';
  @override
  String get searchBooksSubtitle =>
      'Fone nuskaito bibliotekos PDF ir EPUB failų tekstą, kad '
      'paieška jį rastų. Tai trunka nuo minučių iki valandų, o '
      'žodžiai saugomi faile tik šiame įrenginyje.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Perskaitytos knygos: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nepavyko perskaityti: $count';
  @override
  String get searchBooksNone => 'Bibliotekoje nėra PDF ar EPUB failų';
  @override
  String get searchNoMatches => 'Rezultatų nėra';
  @override
  String get searchLoadMore => 'Rodyti daugiau';
  @override
  String get searchFiltersTooltip => 'Filtrai';
  @override
  String get searchFilterTag => 'Žyma';
  @override
  String get searchFilterFolder => 'Aplankas';
  @override
  String get searchFilterModifiedSince => 'Pakeista nuo';
  @override
  String get searchFilterModifiedBefore => 'Pakeista iki';
  @override
  String get searchFilterCreatedSince => 'Sukurta nuo';
  @override
  String get searchFilterCreatedBefore => 'Sukurta iki';
  @override
  String get searchFilterHasLinks => 'Turi nuorodų';
  @override
  String get searchFilterHasTasks => 'Turi neatliktų užduočių';
  @override
  String get searchFilterType => 'Užrašo tipas';
  @override
  String get searchFilterLinksTo => 'Nurodo į';
  @override
  String get searchOrderRelevance => 'Aktualumas';
  @override
  String get searchHelpTitle => 'Paieškos sintaksė';
  @override
  String get searchHelpWords =>
      'Abu žodžiai; paskutinis ir kaip žodžio pradžia';
  @override
  String get searchHelpPhrase => 'Tiksli frazė';
  @override
  String get searchHelpNot => 'Be žodžio';
  @override
  String get searchHelpOr => 'Vienas arba kitas (OR didžiosiomis)';
  @override
  String get searchHelpTag => 'Turi žymą';
  @override
  String get searchHelpField => 'Frontmatter laukas (tinka ir status = draft)';
  @override
  String get searchHelpFolder => 'Aplanko viduje';
  @override
  String get searchHelpDates =>
      'Pakeista arba sukurta: metai, mėnuo ar diena, su > < >= <=';
  @override
  String get searchHelpCompare =>
      'užrašai pagal savybės skaičių ar datą, taip pat 18..30';
  @override
  String get searchHelpSort => 'savybės tvarka; su minusu didžiausi pirmiau';
  @override
  String get searchHelpLinks => 'Turi nuorodą į kitą užrašą';
  @override
  String get searchHelpType => 'Šio tipo užrašai';
  @override
  String get searchHelpLinksTo => 'Užrašai, nurodantys į užrašą';
  @override
  String get searchHelpNotes =>
      'OR sujungia du žodžius arba du filtrus; tarp žodžio ir filtro tai tik '
      'žodis OR.';
  @override
  String get searchInFolderAction => 'Ieškoti šiame aplanke';
  @override
  String get searchRecentTitle => 'Naujausios paieškos';
  @override
  String get searchSavedTitle => 'Išsaugotos paieškos';
  @override
  String get searchRemoveRecent => 'Pašalinti iš naujausių paieškų';
  @override
  String get searchSaveQuery => 'Išsaugoti šią paiešką';
  @override
  String get searchUnsaveQuery => 'Pašalinti iš išsaugotų paieškų';
  @override
  String get searchSavedMoveToTop => 'Perkelti į viršų';
  @override
  String get searchStop => 'Stabdyti';
  @override
  String searchScanning(int scanned, int total) =>
      'Ieškoma… $scanned iš $total užrašų';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Pirmieji $shown iš $total';
  @override
  String searchTasksAndEvents(int count) => 'Užduotys ir įvykiai · $count';
  @override
  String searchInBooks(int count) => 'Knygose · $count';
  @override
  String searchBookPage(String page) => 'Puslapis $page';
  @override
  String searchNotes(int count) => 'Užrašai · $count';
  @override
  String searchMatches(int count) => 'Atitikmenys: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Atitikmenys: $count+';
  @override
  String get searchMatchesFurther => 'Atitikmenys toliau';
  @override
  String get searchLookingInIndex => 'Ieškoma indekso žodžiuose…';
  @override
  String get searchInsideWords =>
      'Sveikų žodžių nerasta — rodomi atitikmenys žodžių viduje';
  @override
  String get searchNoWholeWords => 'Sveikų žodžių nerasta';
  @override
  String get searchInsideWordsScan =>
      'Ieškoti žodžių viduje (perskaito visas pastabas)';
  @override
  String searchDidYouMean(String text) => 'Ar turėjote omenyje $text?';
  @override
  String searchGoal(String scope) => 'Tikslas: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Pakeisti…';
  @override
  String get replaceInNoteAction => 'Pakeisti šioje pastaboje…';
  @override
  String get replaceInThisNote => 'Pakeisti šioje pastaboje';
  @override
  String get replaceWithLabel => 'Pakeisti į';
  @override
  String get replaceCaseSensitive => 'Skirti didžiąsias ir mažąsias raides';
  @override
  String get replaceWholeWordsHint =>
      'keičiami tik visą žodį tiksliai atitinkantys';
  @override
  String get replaceConfirm => 'Pakeisti';
  @override
  String get replaceCancel => 'Uždaryti';
  @override
  String get replaceUnavailable => 'Pakeitimas dabar nepasiekiamas';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'keičiamas kiekvienas teksto atvejis, net žodžių viduje';
  @override
  String get replaceRegexHint =>
      r'reiškinys skaitomas eilutė po eilutės; $1 įterpia grupę';
  @override
  String replaceRegexInvalid(String message) =>
      'Netinkamas reiškinys: $message';

  @override
  String get replaceRegexEmpty =>
      'Reiškinys gali neatitikti jokio teksto ir keistų visur: padarykite, '
      'kad jis atitiktų kokį nors tekstą';
  @override
  String replaceScopeCapped(int count) =>
      'pirmuose $count rastų užrašų: peržiūra ten sustoja, keitimas apima '
      'kiekvieną užrašą';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Ieškoti pastaboje';
  @override
  String get editorFindHint => 'Ieškoti';
  @override
  String get editorReplaceHint => 'Pakeisti';
  @override
  String get editorFindCaseTooltip => 'Skirti didžiąsias ir mažąsias raides';
  @override
  String get editorFindWholeWordTooltip => 'Ištisi žodžiai';
  @override
  String get editorFindRegexTooltip => 'Reguliarioji išraiška';
  @override
  String get editorFindInSelectionTooltip => 'Pažymėtame';
  @override
  String get editorFindPreserveCaseTooltip => 'Išlaikyti raidžių dydį';
  @override
  String get editorFindInvalidPattern => 'Netinkamas šablonas';
  @override
  String get editorFindPreviousTooltip => 'Ankstesnis rezultatas';
  @override
  String get editorFindNextTooltip => 'Kitas rezultatas';
  @override
  String get editorFindCloseTooltip => 'Uždaryti paiešką';
  @override
  String get readerFindListTooltip => 'Visi atitikmenys';
  @override
  String get readerContentsFilter => 'Filtruoti pavadinimus';
  @override
  String get editorFindReplaceModeTooltip => 'Pakeitimo režimas';
  @override
  String get editorReplaceOneTooltip => 'Pakeisti šį rezultatą';
  @override
  String get editorReplaceAllTooltip => 'Pakeisti visus rezultatus';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Žymos';
  @override
  String get tagsTitle => 'Žymos';
  @override
  String get tagsEmpty =>
      'Žymų dar nėra – pridėkite pastaboje #žyma ar žymas metaduomenyse';
  @override
  String get tagsBackTooltip => 'Atgal į paiešką';
  @override
  String get tagsNotesEmpty => 'Pastabos su šia žyma nėra';
  @override
  String tagsNotesCapped(int limit) =>
      'Rodomos tik pirmos $limit – ieškokite žymos, kad susiaurintumėte';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Pervadinti žymą';
  @override
  String get tagRenameField => 'Naujas pavadinimas';
  @override
  String tagRenameCount(int notes) => 'Bus perrašyta užrašų: $notes';
  @override
  String tagRenameMerge(String tag) => '#$tag jau yra: abi žymos bus sujungtos';
  @override
  String get tagRenameMergeAction => 'Sujungti';
  @override
  String get tagRenameInvalid =>
      'Žymą sudaro raidės, skaitmenys, _ ir -, dalis skiria /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Pervardyta į #$tag užrašuose: $notes';
  @override
  String tagRenameFailed(int failed) => ' (nepavyko įrašyti: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Antraštė "$from" dabar yra "$to": atnaujinti nuorodas užrašuose: '
      '$notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Pervardytos antraštės ($headings): atnaujinti nuorodas užrašuose: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Atnaujinti nuorodas';
  @override
  String headingLinksDone(int notes) =>
      'Nuorodos atnaujintos užrašuose: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Paminėjimai be nuorodos';
  @override
  String get unlinkedMentionsEmpty =>
      'Joks kitas užrašas šio nemini be nuorodos';
  @override
  String get unlinkedMentionsLink => 'Susieti';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Nuoroda nerasta';
  @override
  String get headingNotFoundTitle => 'Antraštė nerasta';
  @override
  String get blockNotFoundTitle => 'Blokas nerastas';
  @override
  String get ambiguousLinkTitle => 'Kelioms pastaboms tinka';
  @override
  String get linksToNoteTitle => 'Nuorodos į šią pastabą';
  @override
  String get linksToNoteEmpty => 'Kol kas jokia pastaba nenurodo čia';
  @override
  String get linksToNoteEmbed => 'įterpta';
  @override
  String get linksToNoteFurther => 'Paminėta toliau';
  @override
  String linksUpdating(int done, int total) =>
      'Atnaujinamos nuorodos: $done iš $total';
  @override
  String get openLinkFailed => 'Nepavyko atidaryti nuorodos';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Pastaba neegzistuoja';
  @override
  String missingNoteDialogBody(String path) => 'Sukurti „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Atliktos';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Visos datos';
  @override
  String get todoFilter => 'Filtruoti';
  @override
  String get todoNoTokens => 'Šiame sąraše žetonų nėra';
  @override
  String get todoEmptyOpen => 'Atidarytų užduočių dar nėra';
  @override
  String get todoEmptyFiltered => 'Atitinkančių užduočių nėra';
  @override
  String get todoTitle => 'Užduotys';
  @override
  String get todoAddTooltip => 'Pridėti užduotį';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt formatas';
  @override
  String get todoHelpTooltip => 'Informacija apie formatą';
  @override
  String get todoHelpIntro =>
      'Jūsų užduotys – įprastas teksto failas, viena užduotis eilutėje. Niman '
      'rašo sintaksę jūsų vietoje, tačiau failą galima redaguoti bet kuriame '
      'redaktoriuje, o Niman jį vėl perskaitys.';
  @override
  String get todoHelpFilesTitle => 'Du failai';
  @override
  String get todoHelpFilesBody =>
      'Atidarytos užduotys gyvena todo.txt bibliotekos šaknyje. Atlikus '
      'vieną, eilutė perkel į done.txt, kad todo.txt liktų trumpa. Atlikta '
      'eilutė, vėl patekusi į todo.txt, Niman archyvuoja sekaname failo '
      'skaityme.';
  @override
  String get todoHelpLineTitle => 'Eilutės anatomija';
  @override
  String get todoHelpLineBody =>
      'Viskas prieš aprašą – pasirinkimai, ir jie turi būti šia tvarka:';
  @override
  String get todoHelpDoneBody =>
      'Žyma užduotį kaip atliktą. Niman ją prideda, kai pažymėjote langelį.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritetas. A yra aukščiausias. Rodomas kaip simbolis sąraše.';
  @override
  String get todoHelpDatesBody =>
      'Įvykdymo data, tada sukūrimo data. Su viena data tai sukūrimo data, '
      'jei eilutė nesideda nuo x.';
  @override
  String get todoHelpTokensTitle => 'Projektai, kontekstai ir žymos';
  @override
  String get todoHelpTokensBody =>
      'Bet kuris aprašo žodis su vienu iš šių priesakių tampa filtruojama '
      'žyma. Nieko nėra išanksto apibrėžta: žetonas egzistuoja, kol jis '
      'neįrašytas.';
  @override
  String get todoHelpProjectBody =>
      'Kuriam projektui užduotis priklauso, pvz., +virtuvė ar +darbas.';
  @override
  String get todoHelpContextBody =>
      'Kur arba kaip tai atlikti, pvz., @namie arba @susitikimas.';
  @override
  String get todoHelpHashtagBody => 'Laisva žyma tam, ko kitos dvi neapsengia.';
  @override
  String get todoHelpTagsTitle => 'Datos ir primINIMAI';
  @override
  String get todoHelpTagsBody =>
      'Šios yra raktas:vertė žymos. Niman jas rašo iš užduoties dialogo ir '
      'skaitys ten, kur jos pasirodys eilutėje.';
  @override
  String get todoHelpDueBody =>
      'Įvykdymo terminas. Valdo simbolio spalvą ir datų filtrus.';
  @override
  String get todoHelpRemBody =>
      'Kai siųsti prANEŠIMĄ jūsų laiko juostoje. Veikia, kai ekranas '
      'išjungtas, o programa uždaryta.';
  @override
  String get todoHelpRemDesktop =>
      'Kompiuteryje, kad veiktų laiku, Niman turi veikti: primINIMAS rodomas, '
      'kol programa atidaryta, o uždarius nieko nenutinka.';
  @override
  String get todoHelpOtherBody =>
      'Ji saugoma taip, kaip įrašyta, kad kitų todo.txt programų žymos '
      'išgyventų kelionę. Niman jų nenaudoja, rec: included: pasikartojanti '
      'užduotis vis dar nekartojasi.';
  @override
  String get todoHelpEditTitle => 'Redagavimas išoriškai';
  @override
  String get todoHelpEditBody =>
      'Eilutės, kurių nepadarėte, saugomos bajtų bajtais. Niman tik tai '
      'eilutę įrašo kanonine tvarka, o likusi failo dalis lieka nepaliesta.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Pridėti užduotį';
  @override
  String get todoEditTitle => 'Redaguoti užduotį';
  @override
  String get todoDescriptionHint => 'Aprašas';
  @override
  String get todoCancel => 'Atšaukti';
  @override
  String get todoSave => 'Išsaugoti';
  @override
  String get todoEditAction => 'Redaguoti';
  @override
  String get todoDeleteAction => 'Ištrinti';
  @override
  String get todoSetDue => 'Nustatyti terminą';
  @override
  String get todoDueTomorrow => 'Rytoj';
  @override
  String get todoDueNextWeek => 'Po savaitės';
  @override
  String get todoPickDate => 'Pasirinkti datą…';
  @override
  String get todoQuickAddHint =>
      'Pridėti užduotį — +projektas @kontekstas due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Terminas praleistas';
  @override
  String get todoDueToday => 'Šiandien';
  @override
  String get todoDueNext7 => 'Kitos 7 dienos';
  @override
  String get todoDueNoDate => 'Bez datos';
  @override
  String get todoSectionLater => 'Vėliau';
  @override
  String todoSectionPriority(String letter) => 'Prioritetas $letter';
  @override
  String get todoSectionNoPriority => 'Be prioriteto';
  @override
  String get todoClearFilters => 'Išvalyti';
  @override
  String todoFilteredCount(int shown, int total) => '$shown iš $total';
  @override
  String todoFilterActive(int count) => 'Filtruoti · $count';
  @override
  String todoDoneOn(String date) => 'Atlikta $date';
  @override
  String get todoRowDue => 'Terminas';
  @override
  String get todoRowDueToday => 'Terminas šiandien';
  @override
  String get todoSortTooltip => 'Rizuoti';
  @override
  String get todoSortDue => 'Įvykdymo data';
  @override
  String get todoSortPriority => 'Prioritetas';
  @override
  String get todoSortCreation => 'Sukūrimo data';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Nėra';
  @override
  String get todoMorePriorities => 'Daugiau…';
  @override
  String get todoPriorityTitle => 'Prioritetas';
  @override
  String get todoNoDueDate => 'Bez termino';
  @override
  String get todoNoReminder => 'Bez primINIMO';
  @override
  String get todoAddProject => '+ Projektai';
  @override
  String get todoAddContext => '@ Kontekstas';
  @override
  String get todoAddHashtag => '# Žyma';
  @override
  String get todoColumnProjects => 'Projektai';
  @override
  String get todoColumnContexts => 'Kontekstai';
  @override
  String get todoColumnTags => 'Žymos';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Užduočių primINIMAI';
  @override
  String get todoReminderChannelDescription =>
      'Suplanuoti prANEŠIMAI užduotims, turinčioms primINIMO laiką.';
  @override
  String get todoReminderBody => 'Užduoties primINIMAS';
  @override
  String get todoReminderFallbackTitle => 'Užduoties primINIMAS';
  @override
  String get todoReminderBlocked =>
      'PrANEŠIMAI išjungti, todėl primINIMAI nerodomi.';
  @override
  String get todoReminderBattery =>
      'Niman yra įjungta baterijų optimizacija. Sistema gali sustabdyti '
      'programą ir prarasti laukiančius primINIMUS.';
  @override
  String get todoReminderInexact =>
      'Šis įrenginys nepalaiko tikslių pabudimų, todėl, jei ekranas '
      'išjungtas, primINIMAS gali pasiekti po kelių minučių.';
  @override
  String get reminderShowTokensTitle => 'Žymos primINIMO prANEŠIMUOSE';
  @override
  String get reminderShowTokensSubtitle =>
      'Palieka pranešime +projektą, @kontekstą ir #žymą. Kai išjungta – tik '
      'užduoties tekstą.';
  @override
  String get todoReminderFixAction => 'Atidaryti nustatymus';
  @override
  String get todoReminderDismissAction => 'Atmesti';
  @override
  String get todoReminderDue => 'Terminas';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'Gerai';
  @override
  String get actionCancel => 'Atšaukti';
  @override
  String get actionDownload => 'Atsisiųsti';
  @override
  String get actionCreate => 'Sukurti';
  @override
  String get actionNew => 'Naujas';
  @override
  String get actionSave => 'Išsaugoti';
  @override
  String get actionClear => 'Išvalyti';
  @override
  String get actionChoose => 'Pasirinkti';
  @override
  String get actionDelete => 'Ištrinti';
  @override
  String get actionRename => 'Pervadinti';
  @override
  String get renameNameInvalid =>
      'Pavadinime yra simbolis, kurio failų sistema neleidžia.';
  @override
  String renameNameTaken(String name) => 'Šiame aplanke jau yra „$name“.';
  @override
  String get actionMove => 'Perkelti';
  @override
  String get actionDuplicate => 'Dubliuoti';
  @override
  String get saveAndClose => 'Išsaugoti ir uždaryti';
  @override
  String get closeUnsavedTitle => 'Neišsaugoti pakeitimai';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” turi neišsaugotų pakeitimų. '
          'Išsaugoti prieš uždarydami?';
    }
    return '${names.length} pastabos turi neišsaugotų pakeitimų. '
        'Išsaugoti prieš uždarydami?';
  }

  @override
  String get closeSaveFailed => 'Išsaugoti nepavyko; pastaba lieka atidaryta.';
  @override
  String get actionRestore => 'Atkurti';
  @override
  String get actionEmpty => 'Ištuštinti';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Paslėpti šoninį panelį';
  @override
  String get showSidebarTooltip => 'Rodyti šoninį panelį';
  @override
  String get windowMinimizeTooltip => 'Sup mažinti';
  @override
  String get windowMaximizeTooltip => 'Padidinti';
  @override
  String get windowRestoreTooltip => 'Atkurti';
  @override
  String get windowCloseTooltip => 'Uždaryti';
  @override
  String get tabFiles => 'Užrašai';
  @override
  String get tabSearch => 'Paieška';
  @override
  String get tabSettings => 'Nustatymai';
  @override
  String get quickNoteTitle => 'Greita pastaba';
  @override
  String get treeEmpty => 'Pastabų dar nėra';
  @override
  String get railHidePlace => 'Slėpti iš juostos';
  @override
  String get emptyLibraryTitle => 'Čia dar nieko nėra';
  @override
  String get emptyLibraryBody =>
      'Kiekviena pastaba yra Markdown failas jūsų pasirinktame aplanke.';
  @override
  String get emptyLibraryWrite => 'Parašyti pirmąją pastabą';
  @override
  String get emptyLibraryWriteHint => 'Pavadinkite ją ir pradėkite rašyti';
  @override
  String get emptyLibraryImportFolderHint => 'Taip pat ir „Obsidian“ saugykla';
  @override
  String get emptyLibraryImportNotion => 'Importuoti iš „Notion“';
  @override
  String get emptyLibraryImportNotionHint => 'Iš eksportuoto failo';
  @override
  String get selectANote => 'Pasirinkite pastabą';
  @override
  String get showListTooltip => 'Rodyti sąrašą';
  @override
  String get editRawTooltip => 'Redaguoti žalią';

  @override
  String get sortLastModified => 'Paskutinis keitimas';

  @override
  String get sortDateCreated => 'Sukūrimo data';

  @override
  String get sortSize => 'Dydis';

  @override
  String get sortAscending => 'Didėjančiai';

  @override
  String get sortDescending => 'Mažėjančiai';
  @override
  String get viewList => 'Sąrašas';
  @override
  String get viewGrid => 'Tinklelis';
  @override
  String get viewGroup => 'Rodinys';
  @override
  String get folderUpTooltip => 'Aukštyn (Alt+Aukštyn)';
  @override
  String get breadcrumbMoreTooltip => 'Daugiau aplankų';
  @override
  String get libraryCrumb => 'Biblioteka';
  @override
  String folderEmpty(String name) => '$name kol kas tuščias';
  @override
  String get folderEmptyHint =>
      'Bakstelėkite +, kad čia sukurtumėte pastabą ar aplanką.';
  @override
  String get newNoteTitle => 'Nauja pastaba';
  @override
  String get newItemTooltip => 'Naujas';
  @override
  String get closeMenuTooltip => 'Uždaryti';
  @override
  String get shellActionFailed => 'Nepavyko užbaigti veiksmo';
  @override
  String get newFolderTitle => 'Naujas katalogas';
  @override
  String get newNoteSameFolder => 'Nauja pastaba tame pačiame aplanke';
  @override
  String get newFromTemplateSameFolder =>
      'Nauja iš šablono tame pačiame aplanke';
  @override
  String trashOriginalPath(String path) => 'buvo: $path';
  @override
  String get trashOriginalRoot => 'buvo bibliotekos \u0161aknyje';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 elementas' : '$count elementai';
  @override
  String get newNoteHere => 'Nauja pastaba čia';
  @override
  String get newAudioNoteHere => 'Nauja balso pastaba čia';
  @override
  String get newSlidesHere => 'Nauja pateiktis čia';
  @override
  String get newFlashcardsHere => 'Naujos kortelės čia';
  @override
  String get newFolderHere => 'Naujas katalogas čia';
  @override
  String get newListNoteTitle => 'Nauja sąrašo pastaba';
  @override
  String get newListNoteDefault => 'Mano sąrašas';
  @override
  String get setAsQuickNote => 'Nustatyti kaip greitą pastabą';
  @override
  String get currentQuickNote => 'Dabartinė greita pastaba';
  @override
  String pinnedSectionCount(int count) => 'Prisegta · $count';
  @override
  String get templateFolderTitle => 'Šablonų katalogas';
  @override
  String get newFromTemplateTitle => 'Nauja iš šablonų';
  @override
  String get newFromTemplateHere => 'Nauja iš šablonų čia';
  @override
  String get templateOpenFailed => 'Nepavyko atidaryti šablono';
  @override
  String get templateFormTitle => 'Užpildyti šabloną';
  @override
  String get templateFormBacklink => 'Atgalinė nuoroda';
  @override
  String get templateFormNoNote => 'Bez pastabos';
  @override
  String get templateFormPickNote => 'Pasirinkti pastabą';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Šablonų vietos';
  @override
  String get templateHelpSubtitle =>
      'Data, pavadinimas ir kitos pildytinos reikšmės';
  @override
  String get quickNoteSubtitle => 'Užrašas, kurį atidaro greito užrašo kortelė';
  @override
  String get listFolderSubtitle => 'Nauji užduočių sąrašai';
  @override
  String get templateFolderSubtitle => 'Šaltinis „Naujas iš šablono“';
  @override
  String get attachmentsFolderSubtitle => 'Į užrašą įterpti vaizdai ir garsas';
  @override
  String get templateHelpIntro =>
      'Šablonas – įprasta pastaba su vietomis. Sukūrus pastabą iš jo, '
      'tekstas nukopijuojamas, o vietos užpildomos.';
  @override
  String get templateHelpUnknown =>
      'Vietojos, kurios Niman nežino, lieka taip, kaip įrašytos, kad '
      'klaviatūros klaida būtų matoma pastaboje, o ne tyliai praleistos '
      'eilutės.';
  @override
  String get templateHelpValuesTitle => 'Vertės';
  @override
  String get templateHelpTitleBody =>
      'Pavadinimas, kuriuo pastaba turi būti sukurta.';
  @override
  String get templateHelpDateBody =>
      'Šiandien ir dabartinis laikas. Abi priima formatą: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Data ir laikas kartu.';
  @override
  String get templateHelpUuidBody =>
      'Naujas unikalus identifikatorius, skirtingas kiekviename naudojime.';
  @override
  String get templateHelpCounterBody =>
      'Skaičius, skaičiuojamas pagal pavadinimą, saugojamas tarp '
      'paleidimų: pirmoji pastaba rašo 1, antroji – 2. Tas pats pavadinimas '
      'pastaboje rašo tą patį skaičių; sujungite su |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Padėkite kursorą čia sukurdami pastabą; simbolis nėra įrašomas. '
      'Pirmasis simbolis laimėja, be filtrų, tik naujose pastabose – ir '
      'klaviatūra atsivers netgi, jei autofocus yra išjungtas.';
  @override
  String get templateHelpDatesTitle => 'Datos rašymas';
  @override
  String get templateHelpDatesBody =>
      'Šios žymi datas formato dalyje. Viskas, kas nėra, yra tiesioginis, '
      'įskaitant tekstą tiesioginėse kabutėse. Mėnesio ir savaitės dienos '
      'pavadinimai naudoja programos kalbą.';
  @override
  String get templateHelpYear => 'metai: 2026, 26';
  @override
  String get templateHelpMonth => 'mėnuo: 03, 3, kovas, kov';
  @override
  String get templateHelpDay => 'diena: 09, 9, pirmadienis, pr';
  @override
  String get templateHelpTime => 'valandos, minutės, sekundės';
  @override
  String get templateHelpWeek => 'ISO savaitė ir ketvirtis: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtrai';
  @override
  String get templateHelpFiltersBody =>
      'Po vertės gali eiti filtrai, taikomi iš kairės į dešinę.';
  @override
  String get templateHelpCaseBody =>
      'Didžiosios, mažosios ir pirmoji kiekvieno žodžio raidė – žodis, '
      'įrašytas su didžiąja raide, lieka nepasikeitęs.';
  @override
  String get templateHelpSlugBody =>
      'Teksto nuorodos forma, kad sukurtumėte vikinuorodą.';
  @override
  String get templateHelpPadBody =>
      'Sup trinti galus; užpildyti nuliais iki norimo pločio; alternatyva, '
      'jei vertė tuščia.';
  @override
  String get templateHelpShiftBody =>
      'Perkelti datą dienomis, savaitėmis, mėnesiais ar metais – '
      'konferencija po savaitės, dokumentas iš praėjusio mėnesio.';
  @override
  String get templateHelpSnapBody =>
      'Prisegti datą savaitės, mėnesio ar metų pradžiai arba pabaigai.';
  @override
  String get templateHelpAskTitle => 'Klausti kažko';
  @override
  String get templateHelpAskBody =>
      'Prieš sukūrant pastabą rodosi forma su klausimų laukais – ir viena '
      'atgalinė nuoroda, jei šablonas jos prašo. Toks pats simbolis du '
      'kartus yra klausimas, ir jo atsakymas užpildo visus pasirodymus – '
      'katalogą ir failo pavadinimą.';
  @override
  String get templateHelpAskFieldBody =>
      'Laukas, apie kurį klausiamasi; tekstas po antrojo kablelio yra '
      'pradžia.';
  @override
  String get templateHelpChoiceBody =>
      'Parinkimas iš sąrašo, atskirta kableliais.';
  @override
  String get templateHelpWhereTitle => 'Kur pastaba patenka';
  @override
  String get templateHelpWhereBody =>
      'Tai ne tekstas: tai nurodymai, gyvuojantys šablonų metaduomenų '
      'niman: bloke. Blokas paleidžiamas ir išimamas, kad niekada '
      'nerodytų pastaboje. Vertė gali turėti vietų.';
  @override
  String get templateHelpFolderBody =>
      'Katalogas, kuriame sukuriama pastaba, sukuriamas, jei jo nėra. Be '
      'jos pastaba patenka ten, kur buvote.';
  @override
  String get templateHelpFilenameBody =>
      'Kaip pavadinama pastaba. Šablonas, kuris to sako, neklausia '
      'pavadinimo.';
  @override
  String get templateHelpAppendBody =>
      'Pridėti prie pastabos, jei ji jau egzistuoja, o ne kurti naują. Taip '
      'kas mėnesį susitikimas tampa vienu failu.';
  @override
  String get templateHelpOpenBody =>
      'Kas nutinka, jei pastaba egzistuoja: redaktorius (numatytas), '
      'peržiūra arba niekas – pastaba archyvuojama ir liekate ten, kur '
      'buvote.';
  @override
  String get templateHelpAroundTitle => 'Iš kur ji ateina';
  @override
  String get templateHelpParentBody =>
      'Pastaba, kurią pasirinkote formoje; įrašykite [[{{parent}}]] kaip '
      'atgalinę nuorodą.';
  @override
  String get templateHelpFolderValueBody =>
      'Katalogas, kuriame pastaba patenka.';
  @override
  String get templateHelpProjectBody =>
      'Projekto, kuriame kuriamas užrašas, aplankas; už projekto ribų tuščias.';
  @override
  String get templateHelpClipboardBody =>
      'Kas yra tarpinėje atmintyje ir kas pasirinkta redaktoriuje, jei '
      'pastaba prasidėjo ten.';
  @override
  String get templateHelpIncludeTitle => 'Dalies pakartotinas naudojimas';
  @override
  String get templateHelpIncludeBody =>
      'Įterpkite kitą šabloną, kad keli šablonai dalytų vieną kontrolinį '
      'sąrašą. Paieška pirmiausia vyksta šablonų kataloge, .md gali būti '
      'praleista. Tokie pat klausimai eina į tą pačią formą.';
  @override
  String get templateHelpExampleTitle => 'Viskas vienoje vietoje';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ šablonas „$path” neegzistuoja';
  @override
  String includeCycle(String path) => '⚠ „$path” įterpia pats save';
  @override
  String includeTooDeep(String path) => '⚠ „$path” įterpta per giliai';
  @override
  String get frontmatterTitle => 'Savybės';
  @override
  String get frontmatterPanelTitle => 'Savybių skydelis';
  @override
  String get frontmatterPanelSubtitle =>
      'Rodo užrašo savybes virš jo. Uždarytas, kol atversite.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Savybių skydelis šaltinio režimu';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Rodyti jį ir virš šaltinio teksto, kur frontmatter blokas jau '
      'matomas.';

  @override
  String get convertHtmlOnPasteTitle => 'Konvertuoti HTML įklijuojant';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Iš interneto puslapio nukopijuotas tekstas įklijuojamas kaip '
      'Markdown. Tuomet komanda „Įklijuoti kaip Markdown“ įklijuoja '
      'paprastą tekstą.';
  @override
  String get smartTypographyTitle => 'Išmanioji tipografija';
  @override
  String get smartTypographySubtitle =>
      'Rašant tiesios kabutės pakeičiamos tipografinėmis pagal '
      'užrašo kalbą, -- tampa trumpu brūkšniu (en), --- ilguoju '
      'brūkšniu (em), o ... daugtaškiu. Niekada kode, formulėse ar '
      'ypatybėse.';
  @override
  String get frontmatterShowRaw => 'Neapdorotas YAML';
  @override
  String get frontmatterShowFields => 'Laukai';
  @override
  String get frontmatterAddField => 'Pridėti savybę';
  @override
  String get frontmatterNewField => 'Nauja savybė';
  @override
  String get frontmatterEditField => 'Redaguoti savybę';
  @override
  String get frontmatterKeyLabel => 'Raktas';
  @override
  String get frontmatterValueLabel => 'Reikšmė';
  @override
  String get frontmatterTypeLabel => 'Tipas';
  @override
  String get frontmatterListHint => 'Atskirkite elementus kableliais';
  @override
  String get frontmatterRemoveField => 'Pašalinti savybę';
  @override
  String get frontmatterNoFields => 'Savybių nėra';
  @override
  String get frontmatterKeyUnavailable =>
      'Ši savybė jau egzistuoja ir čia jos redaguoti negalima.';
  @override
  String get frontmatterTypeText => 'tekstas';
  @override
  String get frontmatterTypeNumber => 'skaičius';
  @override
  String get frontmatterTypeDate => 'data';
  @override
  String get frontmatterTypeBoolean => 'loginė reikšmė';
  @override
  String get frontmatterTypeList => 'sąrašas';
  @override
  String frontmatterInvalid(String reason) =>
      'Metaduomenų nepavyko perskaityti: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Šablonas „$template” metaduomenų nepavyko perskaityti, todėl '
      'katalogas ir failo pavadinimas netaikė: $reason';
  @override
  String get templatePickerTitle => 'Šablonų parinkimas';
  @override
  String templatePickerEmpty(String folder) =>
      'Šablonų dar nėra. Įdėkite pastabą $folder/ ir ji bus šablonu.';

  // Tree actions.
  @override
  String get actionPin => 'Prisegti';
  @override
  String get actionUnpin => 'Atsegti';
  @override
  String get pinToWidget => 'Užfiksuoti į pradinio ekrano valdiklį';
  @override
  String get pinnedForWidget =>
      'Užfiksuota: dabar įdėkite „Pastaba“ valdiklį į pradinį ekraną';
  @override
  String get pinWidgetUnavailable =>
      'Pradinio ekrano valdikliai prieinami Android';

  @override
  String get widgetOffTodo => 'Užduotys šioje bibliotekoje išjungtos';
  @override
  String get widgetOffStudy => 'Mokymasis šioje bibliotekoje išjungtas';
  @override
  String get widgetOffWidgets =>
      'Pradinio ekrano valdikliai šioje bibliotekoje išjungti';
  @override
  String get widgetOpenFeatures => 'Atverti funkcijas';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Rodyti failų tvarkytuvėje';
  @override
  String get openInDefaultApp => 'Atverti numatytąja programa';
  @override
  String get newTab => 'Nauja kortelė';
  @override
  String get launcherRecent => 'Naujausi užrašai';
  @override
  String get openNotesTooltip => 'Atverti užrašai';
  @override
  String get closeTabTooltip => 'Uždaryti';
  @override
  String get openInNewTab => 'Atverti naujoje kortelėje';
  @override
  String get splitRight => 'Skaidyti į dešinę';
  @override
  String get splitDown => 'Skaidyti žemyn';
  @override
  String get moveToOtherPane => 'Perkelti į kitą polangį';
  @override
  String get openBeside => 'Atverti šalia';
  @override
  String get actionOpen => 'Atidaryti';
  @override
  String get revealInTree => 'Rodyti medyje';
  @override
  String get closeAllNotes => 'Uždaryti visus';
  @override
  String get tabCloseOthers => 'Uždaryti kitus';
  @override
  String get tabCloseToRight => 'Uždaryti dešinėje';
  @override
  String get copyPathAction => 'Kopijuoti kelią';
  @override
  String get copyAsWikilinkAction => 'Kopijuoti kaip vikinuorodą';
  @override
  String get sidePanelTooltip => 'Rodyti arba slėpti šoninį skydelį';
  @override
  String get historyAllVersions => 'Visos versijos';
  @override
  String get commandPaletteTitle => 'Komandų paletė';
  @override
  String get goToNoteTitle => 'Eiti į užrašą';
  @override
  String get paletteGroupNote => 'Užrašas';
  @override
  String get paletteGroupEditor => 'Redaktorius';
  @override
  String get paletteGroupView => 'Rodinys';
  @override
  String get paletteGroupLibrary => 'Biblioteka';
  @override
  String get paletteGroupGoTo => 'Eiti į';
  @override
  String get appMenuTooltip => 'Meniu';
  @override
  String get appMenuHelp => 'Pagalba';
  @override
  String get macMenuWindow => 'Langas';
  @override
  String get paletteGroupJournal => 'Dienoraštis';
  @override
  String get journalToday => 'Šiandienos įrašas';
  @override
  String get journalPrevious => 'Ankstesnis įrašas';
  @override
  String get journalNext => 'Kitas įrašas';
  @override
  String get commandNeedJournalEntry => 'Reikia atverto dienoraščio įrašo';
  @override
  String journalCreateAsk(String day) => 'Dienai $day dar nėra įrašo. Sukurti?';
  @override
  String journalTemplateMissing(String path) =>
      'Nepavyko perskaityti dienoraščio šablono $path: įrašas sukurtas be jo.';
  @override
  String get journalIntro =>
      'Viena pastaba per dieną, sukurta iš šablono, kai tą dieną atveriate '
      'pirmą kartą. Šie nustatymai keliauja su biblioteka.';
  @override
  String get journalFolderTitle => 'Dienoraščio aplankas';
  @override
  String get journalFolderSubtitle => 'Kur keliauja įrašai';
  @override
  String get journalEntryNameTitle => 'Įrašo pavadinimas';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM arba M, DD arba D datai; / sukuria aplanką; tekstas '
      "'kabutėse' lieka koks yra";
  @override
  String journalEntryNamePreview(String path) => 'Šiandienos įrašas: $path';
  @override
  String get journalEntryNameInvalid =>
      'Reikia YYYY, mėnesio (MM arba M) ir dienos (DD arba D), ir nieko, ko '
      'negali turėti failo pavadinimas';
  @override
  String get journalTemplateTitle => 'Šablonas';
  @override
  String get journalTemplateSubtitle => 'Kuo prasideda naujas įrašas';
  @override
  String get journalTemplateNone => 'Jokio: antraštė su data';
  @override
  String get journalDayStartTitle => 'Nauja diena prasideda';
  @override
  String get journalDayStartSubtitle =>
      'Vėlai? 04:00 naktis vis dar priklauso ankstesnei dienai';
  @override
  String get journalRecent => 'Naujausi';
  @override
  String journalStreak(int days) => 'Serija dienomis: $days';
  @override
  String get journalOnThisDay => 'Šią dieną';
  @override
  String get journalWeeklyReview => 'Savaitės apžvalga';
  @override
  String get journalTasksDone => 'Atliktos užduotys';
  @override
  String get journalWeekEmpty => 'Šią savaitę nieko';
  @override
  String get journalNoEntry => 'Šiai dienai įrašo nėra';
  @override
  String get journalOpenEntry => 'Atverti';
  @override
  String get journalNewEntry => 'Naujas dienoraščio įrašas';
  @override
  String get journalShowCalendar => 'Rodyti kalendorių';
  @override
  String get journalFabToday => 'Šiandienos dienoraščio įrašas';
  @override
  String get journalEvents => 'Įvykiai';
  @override
  String get journalDayEntry => 'Dienos įrašas';
  @override
  String get journalDayTasks => 'Dienos užduotys';
  @override
  String journalWeek(int week) => 'Savaitė $week';
  @override
  String journalDueOn(String day) => 'Terminas $day';
  @override
  String get commandsTitle => 'Komandos';
  @override
  String get commandsIntro =>
      'Komandų paletė siūlo tik tas komandas, kurias galima vykdyti ten, kur '
      'esate. Čia jos visos ir kada kiekviena rodoma.';
  @override
  String get commandsKeysNote =>
      'Čia niekas nekeičiama. Klavišai yra tie, kurie nustatyti skiltyje '
      '„Klaviatūros santraupos“, ir seka kiekvieną ten padarytą pakeitimą.';
  @override
  String get commandsOpenShortcuts =>
      'Keisti klavišus skiltyje „Klaviatūros santraupos“';
  @override
  String get commandsChangeKeyTooltip =>
      'Keisti skiltyje „Klaviatūros santraupos“';
  @override
  String get commandsSubtitle => 'Ką komandų paletė gali vykdyti, ir kada';
  @override
  String get keyboardShortcutsSubtitle => 'Keisti kiekvienos komandos klavišus';
  @override
  String get commandNeedNone => 'Visada prieinama';
  @override
  String get commandNeedOpenNote => 'Reikia atidarytos pastabos';
  @override
  String get commandNeedTextNote => 'Reikia atidarytos tekstinės pastabos';
  @override
  String get commandNeedProseNote => 'Reikia prozinės pastabos';
  @override
  String get commandNeedWideWindow => 'Tik plačiame lange';
  @override
  String get commandNeedDesktop => 'Tik kompiuteryje';
  @override
  String get commandNeedNotInZen => 'Ne Zen režimu';
  @override
  String get commandNeedZenRoom => 'Kompiuteris, pastaba atidaryta kortelėje';
  @override
  String get commandNeedPreview => 'Įjungus peržiūrą, tekstinėje pastaboje';
  @override
  String get commandNeedTwoEditors => 'Įjungus abu redaktorius';
  @override
  String get searchBoxLabel => 'Ieškoti arba vykdyti';
  @override
  String get searchCloseTooltip => 'Uždaryti paiešką';
  @override
  String get paletteAll => 'Viskas';
  @override
  String get paletteShowAllBeside => 'Rodyti visus rezultatus šone';
  @override
  String get paletteShowAll => 'Rodyti visus rezultatus';
  @override
  String paletteNewNote(String text) => 'Nauja pastaba „$text“';
  @override
  String get paletteFilterFooter => 'tab filtruoti';
  @override
  String get paletteHint => 'Ieškoti užrašų, užduočių ir komandų';
  @override
  String get paletteNoResults => 'Nieko nerasta';
  @override
  String get paletteCommands => 'Komandos';
  @override
  String get paletteNotes => 'Užrašai';
  @override
  String get paletteFooter => '↑↓ judėti · ↵ naudoti · esc uždaryti';
  @override
  String get paletteFooterTouch =>
      'Bakstelėkite, kad naudotumėte · smeigtukas laiko viršuje';
  @override
  String get palettePinned => 'Prisegti';
  @override
  String get palettePin => 'Prisegti';
  @override
  String get paletteUnpin => 'Atsegti';
  @override
  String get palettePinFooter => 'alt+P prisegti';
  @override
  String get spellCheckScanning => 'Tikrinamas užrašas…';
  @override
  String get spellCheckAgain => 'Tikrinti dar kartą';
  @override
  String spellCheckCapped(int count) =>
      'Rodomi pirmieji $count: pataisykite kelis ir patikrinkite dar kartą, '
      'kad pamatytumėte likusius';
  @override
  String get dropHint =>
      'Numeskite Markdown failus, kad juos atidarytumėte, arba aplanką, kad '
      'jį importuotumėte';
  @override
  String get dropNothing => 'Darbalaukis šiam numetimui neperdavė jokių failų.';
  @override
  String get importFolderAction => 'Importuoti';
  @override
  String get notionImportTitle => 'Importuoti „Notion“ eksportą';
  @override
  String get notionImportFailed => 'Nepavyko importuoti Notion eksporto';
  @override
  String get icsImportTitle => 'Importuoti įvykius iš .ics failo';
  @override
  String get icsExportTitle => 'Eksportuoti įvykius į .ics failą';
  @override
  String icsImported(int count) => 'Importuota įvykių: $count';
  @override
  String icsDuplicates(int count) => 'Jau kalendoriuje: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Pasikartojantys įvykiai, surašyti dieną po dienos: $events, iš viso '
      '$lines įvykių';
  @override
  String icsUnsupported(int count) =>
      'Pasikartojantys įvykiai tik pirmą dieną: $count';
  @override
  String icsSkipped(int count) => 'Praleista: $count';
  @override
  String get icsImportFailed => 'Šio failo nepavyko importuoti';
  @override
  String icsExported(int count) => 'Eksportuota įvykių: $count';
  @override
  String get icsExportAll => 'Visi įvykiai';
  @override
  String get icsExportRange => 'Pasirinkti laikotarpį…';
  @override
  String get icsExportQuestion => 'Kuriuos įvykius eksportuoti?';
  @override
  String dropRejected(String names) =>
      'Čia atidaromi tik Markdown failai, EPUB knygos ir aplankai: $names';
  @override
  String importFolderTitle(String name) => 'Importuoti „$name“?';
  @override
  String importFolderBody(int count) =>
      'Jo Markdown failai ($count) nukopijuojami į naują bibliotekos '
      'aplanką. Numestas aplankas lieka nepakitęs.';
  @override
  String importFolderDone(String folder) => 'Importuota į $folder';
  @override
  String importFolderEmpty(String name) => 'Aplanke $name nėra Markdown failų';
  @override
  String get importFolderSettingsTitle => 'Importuoti aplanką';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Jo Markdown failai ($notes) nukopijuojami, o internetiniai puslapiai '
      '($pages) konvertuojami į užrašus, naujame bibliotekos aplanke. Pradinis '
      'aplankas lieka nepakitęs.';
  @override
  String get importFolderTooLarge => 'Šis aplankas per didelis importuoti';
  @override
  String get importFolderFailed => 'Aplanko importuoti nepavyko';
  @override
  String get importFolderReading => 'Skaitomas aplankas…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importuota į $folder (praleisti failai: $count)';
  @override
  String get epubConvertCommand => 'Konvertuoti EPUB į Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Konvertuoti EPUB į Markdown';
  @override
  String get epubConvertReading => 'Skaitoma knyga…';
  @override
  String get convertPerChapter => 'Viena pastaba skyriui';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Pastabos: $notes · aplankai: $folders';
  @override
  String get convertOneNote => 'Viena pastaba';
  @override
  String get convertOneNoteDetail => 'Visa knyga vienoje pastaboje';
  @override
  String get convertInto => 'Į';
  @override
  String get convertTargetNote => 'Markdown pastaba';
  @override
  String get convertStart => 'Konvertuoti';
  @override
  String convertProgress(int done, int total) => 'Rašoma $done iš $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Konvertuota į $made (pastabos: $notes, paveikslėliai: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ši knyga apsaugota (DRM): jos teksto konvertuoti negalima';
  @override
  String epubConvertNotABook(String name) => '„$name“ nėra skaitomas EPUB';
  @override
  String get epubConvertTooLarge => 'Ši knyga per didelė konvertuoti';
  @override
  String get addBookToLibrary => 'Pridėti į biblioteką';
  @override
  String addBookFailed(String name) => 'Nepavyko pridėti $name į biblioteką';
  @override
  String get convertChapterName => '{n} skyrius';
  @override
  String get convertOpening => 'Įžanginiai puslapiai';
  @override
  String get convertContents => 'Turinys';
  @override
  String get epubConvertPickTitle => 'Pasirinkite EPUB konvertuoti';
  @override
  String get htmlConvertCommand => 'Konvertuoti HTML į Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Konvertuoti HTML failą į Markdown';
  @override
  String get htmlConvertPickTitle => 'Pasirinkite HTML failą konvertuoti';
  @override
  String get htmlConvertReading => 'Skaitomas puslapis…';
  @override
  String htmlConvertMany(int count) => 'HTML failai: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name“ nepavyko perskaityti';
  @override
  String get htmlConvertTooLarge => 'Šis puslapis per didelis konvertuoti';
  @override
  String get htmlConvertCharset => 'Šio puslapio teksto koduotė nepalaikoma';
  @override
  String get htmlDropTitle => 'Ką daryti su numestu HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Sukurti puslapio pastabą kartu su paveikslėliais';
  @override
  String get htmlDropAttach => 'Prisegti';
  @override
  String get htmlDropAttachDetail =>
      'Palikti failą prie atidarytos pastabos tokį, koks yra';
  @override
  String get htmlDropBoth => 'Prisegti ir konvertuoti';
  @override
  String get htmlDropBothDetail =>
      'Palikti failą prie atidarytos pastabos ir sukurti puslapio pastabą';
  @override
  String get htmlDropNeedsNote =>
      'Norint prisegti, bibliotekoje turi būti atidaryta pastaba';
  @override
  String get openFileTitle => 'Atidaryti failą';
  @override
  String get outsideFileNote =>
      'Už bibliotekos ribų: išsaugoma vietoje, neindeksuojama, be istorijos, '
      'nuorodos neatidaromos';
  @override
  String get typewriterOn => 'Įjungti rašomosios mašinėlės režimą';
  @override
  String get typewriterOff => 'Išjungti rašomosios mašinėlės režimą';
  @override
  String get typewriterTitle => 'Rašomosios mašinėlės režimas';
  @override
  String get formatNoteTitle => 'Sutvarkyti Markdown';
  @override
  String get formatNoteDone => 'Pastaba sutvarkyta.';
  @override
  String get exportTitle => 'Eksportuoti';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Už programos ribų';
  @override
  String get exportDestinationOutsideDetail =>
      'Išsaugoma jūsų pasirinktoje vietoje, sistemos dialogu';
  @override
  String get exportDestinationLibrary => 'Į biblioteką';
  @override
  String get exportDestinationLibraryDetail =>
      'Įrašoma į šios bibliotekos aplanką';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Eksportuoti „$name“ kaip $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Eksportas';
  @override
  String get pdfPaperTitle => 'PDF popierius';
  @override
  String get pdfPaperSubtitle =>
      'Lapas, ant kurio spausdinamas eksportuotas PDF, visoms bibliotekoms';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Eksportuota į $place';
  @override
  String exportFailed(Object error) => 'Eksportuoti nepavyko: $error';
  @override
  String get exportSelectionName => 'Pasirinkimas';
  @override
  String get exportLibraryTitle => 'Eksportuoti biblioteką…';
  @override
  String get exportNoteTitle => 'Eksportuoti pastabą…';
  @override
  String get exportNoteOpenOne => 'Atidarykite pastabą, kad ją eksportuotumėte';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Knyga be metaduomenų';
  @override
  String get exportEpubNoIndex =>
      'Šiame aplanke šaknyje nėra index.md. Knyga vadinsis aplanko '
      'vardu ir neturės autoriaus, viršelio ar serijos.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md neturi frontmatter. Knyga vadinsis aplanko vardu ir '
      'neturės autoriaus, viršelio ar serijos.';
  @override
  String get exportAnyway => 'Vis tiek eksportuoti';
  @override
  String get exportPdfPicture =>
      'PDF yra puslapių paveikslėlis; įdiekite naršyklę, kad tekstą būtų '
      'galima žymėti.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF variklis nepavyko ($reason): užrašas nupieštas kaip '
      'vaizdas.';

  @override
  String get exportPdfNoEngineTitle => 'PDF kaip vaizdas';

  @override
  String get exportPdfNoEngine =>
      'Šiame kompiuteryje naršyklės nerasta. Pastaba piešiama kaip '
      'puslapių vaizdas: teksto negalima pažymėti ar ieškoti, o '
      'ilga pastaba užima daugiau laiko.';
  @override
  String get lintFixAll => 'Taisyti viską';
  @override
  String get lintTooLong => 'Šis užrašas per ilgas, kad būtų tikrinamas čia.';
  @override
  String get formatNoteAlreadyTidy => 'Pastaba jau buvo tvarkinga.';
  @override
  String get lintRulesTitle => 'Markdown taisyklės';
  @override
  String get lintRulesSubtitle =>
      'Ką sutvarko tvarkymas: tuščios eilutės sąrašuose, užduočių langeliai, '
      'tarpai po žymeklio ir kodo blokai.';
  @override
  String get lintRulesReset => 'Atkurti numatytuosius';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Visos $all' : '$on iš $all';
  @override
  String get lintRuleTightLists => 'Tankūs sąrašai';
  @override
  String get lintRuleTaskMarker => 'Užduočių žymės';
  @override
  String get lintRuleListSpacing => 'Sąrašų tarpai';
  @override
  String get lintRuleClosingFence => 'Kodo bloko uždarymas';
  @override
  String get lintRuleFenceLanguage => 'Kodo bloko kalba';
  @override
  String get lintRuleJoinWrappedItems => 'Sujungti perkeltus sąrašo elementus';
  @override
  String get lintRuleJoinParagraphLines => 'Sujungti perkeltas pastraipas';
  @override
  String get lintRuleSplitParagraphLines => 'Skaidyti eilutes į pastraipas';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Priverstinius eilučių lūžius paversti pastraipomis';
  @override
  String get tidyOnCloseTitle => 'Sutvarkyti Markdown uždarant';
  @override
  String get tidyOnCloseSubtitle =>
      'Uždarius pastabą, kurią redagavote, jos Markdown sutvarkomas kaip '
      'komanda „Sutvarkyti Markdown“. Didesnės nei 4 MB pastabos paliekamos '
      'tokios, kokios yra.';
  @override
  String get typewriterSubtitle =>
      'Eilutė, kurią rašote, lieka redaktoriaus viduryje';
  @override
  String get zenMode => 'Zen režimas';
  @override
  String get zoomIn => 'Didinti';
  @override
  String get zoomOut => 'Mažinti';
  @override
  String get zoomReset => 'Atkurti mastelį';
  @override
  String get zenModeEnter => 'Įjungti zen režimą';
  @override
  String get zenModeLeave => 'Išeiti iš zen režimo';
  @override
  String get keySpace => 'Tarpas';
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
  String get keyArrowUp => 'Aukštyn';
  @override
  String get keyArrowDown => 'Žemyn';
  @override
  String get keyArrowLeft => 'Kairėn';
  @override
  String get keyArrowRight => 'Dešinėn';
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
  String get shortcutNone => 'Nėra spartiojo klavišo';
  @override
  String get shortcutRestoreDefaults => 'Atkurti numatytuosius';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Grąžinti visus sparčiuosius klavišus, kaip juos pateikia Niman?';
  @override
  String get shortcutRevert => 'Grąžinti numatytąjį';
  @override
  String get shortcutClear => 'Pašalinti spartųjį klavišą';
  @override
  String get shortcutCapturePrompt =>
      'Paspauskite klavišus. Esc ir Tab taip pat įrašomi: išeiti galima '
      'mygtuku Atšaukti.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Pridėkite Ctrl, Alt arba Meta: vienas klavišas skirtas rašyti.';
  @override
  String get shortcutMove => 'Perkelti';
  @override
  String get shortcutUseAnyway => 'Vis tiek naudoti';
  @override
  String get shortcutUndo => 'Anuliuoti';
  @override
  String get shortcutRedo => 'Pakartoti';
  @override
  String shortcutCaptureTitle(String command) => 'Klavišai: $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys jau priklauso $other. Perkelti čia? $other liks be sparčiojo '
      'klavišo.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys teksto laukuose ir redaktoriuje taip pat yra $what. Ten jį '
      'perims jūsų komanda.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys teksto laukuose ir redaktoriuje taip pat yra $what. Ten jį perims '
      'šis žymeklio klavišas.';
  @override
  String get openFileMissing => 'Šios pastabos failo diske nėra';
  @override
  String get openFileFailed => 'Nepavyko atverti šios pastabos už Niman ribų';
  @override
  String get attachmentUnreadable => 'Nepavyko parodyti šio failo.';
  @override
  String get attachmentMissing => 'Šio failo diske nėra.';
  @override
  String get attachmentOpenFailed =>
      'Nepavyko atverti šio failo už Niman ribų.';
  @override
  String get pictureEditAction => 'Pasukti ir apkarpyti';
  @override
  String get pictureRotateLeft => 'Pasukti kairėn';
  @override
  String get pictureRotateRight => 'Pasukti dešinėn';
  @override
  String get pictureSaveCopy => 'Išsaugoti kaip kopiją';
  @override
  String get pictureReplace => 'Pakeisti originalą';
  @override
  String pictureSaved(String name) => 'Išsaugota kaip $name';
  @override
  String get pictureReplaced => 'Pakeista. Senas paveikslėlis yra šiukšlinėje.';
  @override
  String get pictureEditFailed => 'Nepavyko išsaugoti paveikslėlio.';
  @override
  String get copyPlaceLink => 'Kopijuoti nuorodą į šią vietą';
  @override
  String get placeLinkCopied => 'Nuoroda nukopijuota';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Anotacijų aplankas';
  @override
  String get annotationsFolderSubtitle => 'Užrašai, anotuojantys PDF ar knygą';
  @override
  String get captureFolderTitle => 'Tinklo įrašų aplankas';
  @override
  String get captureFolderSubtitle =>
      'Tinklalapiai ir citatos, išsaugoti kaip nauji užrašai';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Eksporto aplankas';
  @override
  String get exportOpensInSubtitle =>
      'Kur atidaromas eksporto išsaugojimo langas';
  @override
  String get exportOpensInSystem => 'Kur jį atidaro sistema';
  @override
  String get exportOpensInLibrary => 'Šios bibliotekos aplankas';
  @override
  String get annotationNoteSuffix => 'Anotacija';
  @override
  String get annotateAction => 'Anotuoti';
  @override
  String get annotationCommentHint => 'Jūsų komentaras';
  @override
  String get annotationSaved => 'Anotacija išsaugota';
  @override
  String get annotationOpenNote => 'Atverti užrašą';
  @override
  String get annotationFailed => 'Nepavyko išsaugoti anotacijos';

  @override
  String get bookmarks => 'Žymės';

  @override
  String get bookmark => 'Žymė';

  @override
  String get bookmarkAdd => 'Padėti žymę čia';

  @override
  String get bookmarkRemove => 'Pašalinti žymę';

  @override
  String get bookmarkRemoved => 'Žymė pašalinta';

  @override
  String get bookmarkFailed => 'Nepavyko išsaugoti žymės';

  @override
  String get bookmarkNeedsLibrary =>
      'Pridėkite į biblioteką, kad galėtumėte saugoti žymes.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Skaityti inkognito režimu';

  @override
  String get incognitoStop => 'Išjungti inkognito režimą';

  @override
  String get incognitoOn => 'Inkognito: skaitymo vieta neišsaugoma';

  @override
  String get incognitoTurnOff => 'Išjungti';

  @override
  String get incognitoAsk =>
      'Grįžti į išsaugotą vietą ar tęsti nuo čia? Tęsiant ši taps išsaugota '
      'vieta.';

  @override
  String get incognitoGoBack => 'Grįžti į išsaugotą vietą';

  @override
  String get incognitoGoOn => 'Tęsti nuo čia';

  @override
  String get bookmarksFilter => 'Filtruoti žymes';

  @override
  String get bookmarksEmpty =>
      'Žymių dar nėra. Žymės mygtukas išsaugo vietą, kurią skaitote.';

  @override
  String get bookmarkRename => 'Pervadinti žymę';

  @override
  String get movedToTrash => 'Perkelta į šiukšlinę';
  @override
  String get movedMessage => 'Perkelta';
  @override
  String treeMarkedCount(int count) => 'Pažymėta: $count';
  @override
  String get holidaysTitle => 'Šventės';
  @override
  String get holidaysShownTitle => 'Švenčių puošmenos';
  @override
  String get holidaysShownSubtitle =>
      'Piešinys pradžios lange per šventes, niekada pastabose';
  @override
  String get holidaysMotionTitle => 'Animacija';
  @override
  String get holidaysMotionSubtitle =>
      'Kartą per dieną, trumpiau nei tris sekundes';
  @override
  String get holidaysDaysTitle => 'Dienos';
  @override
  String get holidaysDaysSubtitle =>
      'Iš pradžių tavo kalbos šventės, renkamos po vieną';
  @override
  String holidaysDaysValue(int on, int all) => '$on iš $all';
  @override
  String get holidaysForEveryone => 'Visiems';
  @override
  String get holidaysForLanguage => 'Tavo kalbai';
  @override
  String get holidaysOthers => 'Kitos';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Naujieji metai',
    Holiday.valentine => 'Valentino diena',
    Holiday.easter => 'Velykos',
    Holiday.bookDay => 'Knygos diena',
    Holiday.halloween => 'Helovinas',
    Holiday.christmas => 'Kalėdos',
    Holiday.epiphany => 'Trys karaliai',
    Holiday.lunarNewYear => 'Mėnulio Naujieji metai',
    Holiday.carnival => 'Karnavalas',
    Holiday.firstMarch => 'Kovo pirmoji (Mărțișor)',
    Holiday.midsummer => 'Joninės',
    Holiday.diwali => 'Divalis',
    Holiday.saintNicholas => 'Šventasis Mikalojus',
  };
  @override
  String get treeBoxesTitle => 'Žymimieji langeliai visada matomi';
  @override
  String get treeBoxesSubtitle =>
      'Žymimasis langelis kiekvienos failų sąrašo eilutės gale pažymi ją '
      'spustelėjus; atidarius užrašą žymės išlieka. Tik kompiuteryje.';
  @override
  String get selectRowAction => 'Pažymėti';
  @override
  String get selectAllInFolderAction =>
      'Pažymėti visus aplanke esančius failus';
  @override
  String get deselectInFolderAction => 'Atžymėti aplanke esančius failus';
  @override
  String get selectionCloseTooltip => 'Atžymėti viską';
  @override
  String get deletedMessage => 'Ištrintas';
  @override
  String deleteForeverConfirm(String name) =>
      '$name bus nevildinamai ištrintas';

  @override
  String deleteNotesToo(int count) =>
      'Taip pat ištrinti susijusius užrašus ($count)';

  @override
  String get deleteFileOnly => 'Ištrinti tik failą';
  @override
  String get chooseDestination => 'Pasirinkti paskirtį';
  @override
  String get libraryRoot => 'Bibliotekos šaknis';
  @override
  String moveTitle(String name) => 'Perkelti $name';
  @override
  String headingLevelLabel(int level) => 'Antraštės lygis $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Greitos pastabos dar nėra. Pasirinkite esamą pastabą arba sukurkite '
      'naują – greita pastaba atsivers čia.';
  @override
  String get quickNoteChooseAction => 'Pasirinkti pastabą…';
  @override
  String get quickNoteCreateAction => 'Sukurti naują pastabą…';
  @override
  String get quickNoteNewTitle => 'Nauja greita pastaba';
  @override
  String get quickNotePickerTitle => 'Greitos pastabos parinkimas';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Naujas katalogas';
  @override
  String get folderPickerEmpty => 'Katalogų dar nėra';
  @override
  String get folderPickerFilter => 'Filtruoti katalogus';
  @override
  String get listFolderTitle => 'Sąrašų katalogas';
  @override
  String get attachmentsFolderTitle => 'Priedų katalogas';

  // Trash (M1).
  @override
  String get trashEmpty => 'Šiukšlinė tuščia';
  @override
  String get trashFilterHint => 'Filtruoti pagal pavadinimą';
  @override
  String get trashNoMatches => 'Nieko nerasta';
  @override
  String get trashEmptyAction => 'Ištuštinti šiukšlinę';
  @override
  String get trashEmptyConfirm =>
      'Tai negrįžtamai ištrins viską, kas yra šiukšlinėje, įskaitant '
      'elementus, kurių Niman ten neįdėjo.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name bus nevildinamai ištrintas (be atkūrimo)';
  @override
  String get trashDeletePermanently => 'Ištrinti nevildinamai';
  @override
  String get trashActionFailed => 'Nepavyko atkurti ar ištrinti pastabos';
  @override
  String get trashEmptyFailed => 'Nepavyko išvalyti šiukšlinės';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Atidarykite Markdown pastabų katalogą kaip biblioteką';
  @override
  String get openLibraryExisting => 'Atidaryti esamą';
  @override
  String get openLibraryCreate => 'Sukurti naują';
  @override
  String get openLibraryCreateTitle => 'Sukurti naują biblioteką';
  @override
  String get openLibraryFolderName => 'Katalogo pavadinimas';
  @override
  String get openLibraryChooseFolder => 'Pasirinkti bibliotekos katalogą';
  @override
  String get openLibraryNoneInDocuments =>
      'Čia dar nėra bibliotekos: sukurkite ją.';
  @override
  String get openLibraryChooseParent =>
      'Pasirinkite katalogą, kuriame sukuriama biblioteka';
  @override
  String get openLibraryUnsupported =>
      'Šio katalogo nepalaikoma. Pasirinkite katalogą iš įrenginio '
      'saugyklos.';
  @override
  String get indexingTitle => 'Indeksuojama…';
  @override
  String get indexingPartial =>
      'Dar indeksuojama: rezultatai gali būti neišsamūs.';
  @override
  String indexingCount(int done, int total) => '$done / $total pastabos';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Jūsų bibliotekos';
  @override
  String get libraryUnreachable => 'Nepasiekiama';
  @override
  String get libraryOpenedToday => 'Atidaryta šiandien';
  @override
  String get libraryOpenedYesterday => 'Atidaryta vakar';
  @override
  String libraryOpenedDaysAgo(int days) => 'Atidaryta prieš $days dienas';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Atidaryta ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Dabar atidaryta';
  @override
  String get switchLibraryTitle => 'Perjungti biblioteką';
  @override
  String get libraryForget => 'Pamiršti';
  @override
  String libraryForgetTitle(String name) => 'Pamiršti „$name”?';
  @override
  String get libraryForgetExplained =>
      'Ji išnyks iš šio sąrašo. Katalogas, pastabos ir bibliotekos '
      'nustatymai lieka nepaliesti, ir dar kartą atidarius grįžta į '
      'vietą.';

  @override
  String get libraryForgetOpenExplained =>
      'Ši biblioteka dabar atidaryta: ji pirmiausia uždaroma, o tada '
      'dingsta iš sąrašo. Aplankas, užrašai ir joje esantys bibliotekos '
      'nustatymai lieka nepaliesti, o atidarius ją vėl ji sugrįžta.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Leisti failų prieigą';
  @override
  String get storageAccessNeeded =>
      'Niman negali skaityti jūsų pastabų be „Prieiga visiems failams”. '
      'Leiskite tai, kad atidarytumėte biblioteką.';
  @override
  String get storageAccessExplained =>
      'Niman skaitys jūsų pastabas kaip įprastus failus, todėl Android '
      'reikia duoti prieigą prie visų failų. Nieko nesiunčiama, ir skaitymas '
      'vyksta tik pasirinktame bibliotekos kataloge.';
  @override
  String folderAccessDenied(Object error) =>
      'Sistema neleido prieiti prie katalogo: $error';
  @override
  String folderPickFailed(Object error) =>
      'Katalogo parinkimas nepavyko: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliotekos kelias';
  @override
  String get reindexTitle => 'Perskirti dabar';
  @override
  String get reindexDone => 'Perskirta baigta';
  @override
  String get reindexFailed => 'Nepavyko iš naujo nuskaityti bibliotekos';
  @override
  String get closeLibraryTitle => 'Uždaryti biblioteką';
  @override
  String get exportLogTitle => 'Eksportuoti derinimo žurnalą';
  @override
  String get exportLogSubtitle =>
      'Išsaugoti užregistruotus įvykius faile, kurį pasirinksite';
  @override
  String get exportLogEmpty => 'Žurnalo buferis tuščias';
  @override
  String get quickNoteUnset => 'Nenustatyta';
  @override
  String exportLogDone(Object target) => 'Žurnalas eksportuotas į $target';
  @override
  String exportLogFailed(Object error) => 'Eksportas nepavyko: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      '„$term” neturi tikslaus visą žodį atitinkančio atitikmens';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Pakeisti $occurrences „$term” pasirodymų $notes pastabose';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped atidarytų pastabų praleista)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '„$term” neturi tikslaus visą žodį atitinkančio atitikmens'
      '${only == null ? '' : ' – tik $only rasta'}';
  @override
  String get replaceScopeWholeLibrary => 'visa biblioteka';
  @override
  String replaceScopeNote(String note) => 'faile $note';
  @override
  String replaceScopeNotes(int count) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? '$count pastabų'
      : count % 10 == 1 && count % 100 != 11
      ? '$count pastaboje'
      : '$count pastabose';
  @override
  String replaceWriteFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? ' ($count pastabos nepavyko įrašyti)'
      : ' ($count pastabų nepavyko įrašyti)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versija';
  @override
  String get changelogTitle => 'Pakeitimų žurnalas';
  @override
  String get changelogEmpty => 'Pakeitimų žurnalo įrašų nėra';
  @override
  String get changelogProjectsNotice =>
      'Projektai intensyviai kuriami: jų veikimas būsimuose atnaujinimuose dar '
      'gali keistis.';

  @override
  String changelogWhatsNew(String version) => 'Naujienos versijoje $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Istorija';
  @override
  String get noteMenuTooltip => 'Pastabos veiksmai';
  @override
  String get historyCurrentVersion => 'Dabartinė versija';
  @override
  String get historyCurrentSubtitle => 'Pastaba tokia, kokia yra dabar';
  @override
  String get historyToday => 'Šiandien';
  @override
  String get historyYesterday => 'Vakar';
  @override
  String get historyReasonSession => 'prieš redagavimą';
  @override
  String get historyReasonInterval => 'redaguojant';
  @override
  String get historyReasonRestore => 'prieš atkūrimą';
  @override
  String get historyReasonSync => 'prieš sinchronizavimą';
  @override
  String get historyReasonReplace => 'prieš pakeitimą';
  @override
  String get historyReasonExternal => 'pakeista ne Niman programoje';
  @override
  String get historyReasonUnknown => 'atgauta';
  @override
  String get historySyncBase => 'sinchronizavimo bazė';
  @override
  String get historyEmpty =>
      'Versijų dar nėra. Niman išsaugo vieną, kai pradedate redaguoti '
      'pastabą, o paskui – ne dažniau nei kas kelias minutes, kol rašote.';
  @override
  String historyKept(int kept, int limit) =>
      'Išsaugota versijų: $kept iš $limit';
  @override
  String get historyBaseKept =>
      'Sinchronizavimo bazė išsaugoma ir viršijus ribą.';
  @override
  String get historyOff =>
      'Šios bibliotekos istorija išjungta (Nustatymai, Šiukšlinė ir istorija).';
  @override
  String get historyKeepAction => 'Išsaugoti šią versiją…';
  @override
  String get historyKeepTitle => 'Išsaugoti versiją kaip';
  @override
  String historyKeptDone(String name) => 'Išsaugota kaip "$name"';
  @override
  String get historyReasonKept => 'išsaugota rankiniu būdu';
  @override
  String get historyKeptRelease => 'Nebesaugoti';
  @override
  String get historyCompareTooltip => 'Palyginti dvi versijas';
  @override
  String get historyCompareAction => 'Palyginti';
  @override
  String get historyComparePick => 'Pasirinkite dvi versijas palyginimui';
  @override
  String get historyCompareVersionsSubtitle =>
      'Kas pasikeitė nuo senesnės iki naujesnės versijos';
  @override
  String get historyLoadFailed => 'Nepavyko perskaityti istorijos';
  @override
  String get historyCompareSubtitle => 'Palyginta su dabartine versija';
  @override
  String get historyTabChanges => 'Pakeitimai';
  @override
  String get historyTabVersion => 'Versija';
  @override
  String get historyNoChanges => 'Tekstas toks pat kaip dabartinėje versijoje.';
  @override
  String get historyRestoreAction => 'Atkurti šią versiją';
  @override
  String historyRestoreConfirmTitle(String when) => 'Atkurti versiją ($when)?';
  @override
  String get historyRestoreConfirmBody =>
      'Dabartinis tekstas pirmiausia išsaugomas istorijoje, todėl visada '
      'galėsite grįžti.';
  @override
  String get historyRestoreConfirm => 'Atkurti';
  @override
  String historyRestored(String when) => 'Versija atkurta ($when)';
  @override
  String get historyRestoreFailed => 'Nepavyko atkurti versijos';
  @override
  String get actionUndo => 'Anuliuoti';
  @override
  String diffLineRange(int start, int end) => 'Eilutės $start–$end';
  @override
  String diffLineSingle(int line) => 'Eilutė $line';
  @override
  String diffUnchanged(int count) => switch ((count % 10, count % 100)) {
    (_, >= 11 && <= 19) => '$count nepakeistų eilučių',
    (1, _) => '$count nepakeista eilutė',
    (0, _) => '$count nepakeistų eilučių',
    _ => '$count nepakeistos eilutės',
  };
  @override
  String get historyTakeHunk => 'Atkurti čia';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Atkurti 1 pakeitimą' : 'Atkurti $count pakeitimus';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Pasirinkti pakeitimai grįžta į šios versijos tekstą. Užrašas toks, koks '
      'yra dabar, pirma išsaugomas kaip versija, todėl gali tai atšaukti.';
  @override
  String get historyNoteChangedReloaded =>
      'Užrašas pasikeitė, kol buvai čia — palyginimas atnaujintas.';
  @override
  String get historyVersionsTitle => 'Kiek versijų saugoti';
  @override
  String get historyVersionsSubtitle => 'Kiekvienam užrašui';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Nė vienos' : '$count';
  @override
  String get historyIntervalTitle => 'Nauja versija ne dažniau nei kas';
  @override
  String get historyIntervalSubtitle =>
      'Rašant; pradėjus redaguoti pastabą, versija išsaugoma visada';
  @override
  String get historyIntervalOff => 'Nesaugoma jokių versijų';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkripcija';
  @override
  String get transcriptionModelTitle => 'Modelis';
  @override
  String get transcriptionModelNone => 'Nėra';
  @override
  String get transcriptionLanguageTitle => 'Kalba';
  @override
  String get transcriptionLanguageSubtitle =>
      'Kalba, kuria kalbama jūsų įrašuose. Ją nurodyti tiksliau nei leisti '
      'atpažinti.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Kaip programoje ($language)';
  @override
  String get transcriptionLanguageDetect => 'Atpažinti automatiškai';
  @override
  String get transcriptionModelsTitle => 'Transkripcijos modeliai';
  @override
  String transcriptionModelsUsed(String size) => 'Užimta $size';
  @override
  String get transcriptionModelsInstalled => 'Atsisiųsti';
  @override
  String get transcriptionModelsDownloading => 'Siunčiama';
  @override
  String get transcriptionModelsAvailable => 'Galimi';
  @override
  String get transcriptionModelsFooter =>
      'Modeliai lieka programos saugykloje šiame įrenginyje. Jie '
      'nekopijuojami į biblioteką ir nesinchronizuojami.';
  @override
  String get transcriptionModelDefault => 'Numatytasis';
  @override
  String get transcriptionModelSlow => 'Lėtas';
  @override
  String get transcriptionModelHintTiny => 'Greičiausias, mažiausiai tikslus';
  @override
  String get transcriptionModelHintBase =>
      'Gera greičio ir tikslumo pusiausvyra';
  @override
  String get transcriptionModelHintSmall => 'Tikslesnis, maždaug 3× lėtesnis';
  @override
  String get transcriptionModelHintMedium => 'Labai tikslus, telefone lėtas';
  @override
  String get transcriptionModelHintLarge =>
      'Tiksliausias, reikia daug atminties';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Ištrinti modelį $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Bus atlaisvinta $size. Modelį vėliau galėsite atsisiųsti iš naujo.';
  @override
  String get downloadFailed =>
      'Atsisiųsti nepavyko. Patikrinkite ryšį ir bandykite dar kartą.';
  @override
  String get actionRetry => 'Bandyti dar kartą';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Ryšys nutrūko, bandoma dar kartą…';
  @override
  String downloadPaused(String progress) => 'Pristabdyta: $progress';
  @override
  String get actionResume => 'Tęsti';
  @override
  String get audioTranscribe => 'Transkribuoti';
  @override
  String get audioTrim => 'Apkarpyti';
  @override
  String get audioTrimWavOnly => 'Apkarpyti galima tik WAV įrašus';
  @override
  String get audioTrimFailed => 'Nepavyko apkarpyti įrašo.';
  @override
  String get audioTrimReplaced => 'Pakeista. Senas įrašas yra šiukšlinėje.';
  @override
  String get audioTranscriptNote => 'Išsaugoti transkripciją kaip užrašą';
  @override
  String audioTranscriptNoteExists(String name) => '$name jau yra. Pakeisti?';
  @override
  String get audioTranscriptNoteFailed => 'Nepavyko išsaugoti užrašo.';
  @override
  String get audioTranscribeUnsupported => 'Šiame įrenginyje tik WAV įrašai';
  @override
  String get transcriptionQueued => 'Eilėje';
  @override
  String get transcriptionPreparing => 'Ruošiamas garsas…';
  @override
  String transcriptionRunning(int percent) => 'Transkribuojama… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Siunčiamas $model · $percent %';
  @override
  String get transcriptionSaved => 'Transkripcija pridėta prie aprašo';
  @override
  String get transcriptionNoSpeech => 'Šiame įraše kalba neatpažinta';
  @override
  String get transcriptionFailed => 'Transkribuoti nepavyko';
  @override
  String get transcriptionPickModelTitle => 'Pasirinkite modelį';
  @override
  String get transcriptionPickModelBody =>
      'Transkribuojama šiame įrenginyje, įrašas niekur nesiunčiamas. Modelis '
      'atsisiunčiamas tik kartą.';
  @override
  String get transcriptionPickModelAction => 'Atsisiųsti ir transkribuoti';
  @override
  String get transcriptionModelRecommended => 'Rekomenduojama';
  @override
  String get transcriptionExistingTitle => 'Šis įrašas jau turi aprašą';
  @override
  String get transcriptionExistingBody =>
      'Pakeisti jį transkripcija ar pridėti transkripciją po juo?';
  @override
  String get transcriptionAppend => 'Pridėti apačioje';
  @override
  String get transcriptionReplace => 'Pakeisti';
  @override
  String get settingsSectionSync => 'Sinchronizavimas';
  @override
  String get syncNotConfigured => 'Šiai bibliotekai nenustatyta';
  @override
  String get syncNeverSynced => 'Dar nesinchronizuota';
  @override
  String syncLastSynced(String when) => 'Sinchronizuota $when';
  @override
  String get syncRunning => 'Sinchronizuojama…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteka $library';
  @override
  String get syncUrlLabel => 'Katalogo adresas';
  @override
  String get syncUrlRequired => 'Įveskite serverio adresą';
  @override
  String get syncUrlHint =>
      'Katalogas turi egzistuoti. Nukopijuokite adresą taip, '
      'kaip jį rodo serveris.';
  @override
  String get syncBackendWebdav => 'WebDAV serveris';
  @override
  String get syncBackendFolder => 'Vietinis aplankas';
  @override
  String get syncFolderLabel => 'Aplankas';
  @override
  String get syncFolderChoose => 'Pasirinkti aplanką…';
  @override
  String get syncFolderHint =>
      'Šio įrenginio aplankas, kurį sinchronizuotą laiko kita priemonė — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Biblioteka su juo '
      'sinchronizuojama kaip su serveriu.';
  @override
  String get syncFolderRequired => 'Pirmiausia pasirinkite aplanką';
  @override
  String get syncHttpWarning =>
      'Nešifruotas ryšys: tinka per VPN arba vietiniame tinkle.';
  @override
  String get syncUserLabel => 'Naudotojas';
  @override
  String get syncUserHint =>
      'Palikite tuščią, jei serveris neprašo prisijungimo '
      'duomenų.';
  @override
  String get syncPasswordLabel => 'Slaptažodis';
  @override
  String get syncPasswordHint =>
      'Saugomas šio įrenginio raktų saugykloje, niekada ne '
      'bibliotekos failuose.';
  @override
  String get syncPasswordKeepHint =>
      'Palikite tuščią, kad liktų išsaugotas slaptažodis.';
  @override
  String get syncShowPassword => 'Rodyti slaptažodį';
  @override
  String get syncHidePassword => 'Slėpti slaptažodį';
  @override
  String get syncTestAction => 'Tikrinti ryšį';
  @override
  String get syncTesting => 'Tikrinama…';
  @override
  String get syncRetargetWarning =>
      'Pakeitus adresą ar naudotoją, kitas sinchronizavimas '
      'prasidės iš naujo kaip pirmasis.';
  @override
  String get syncTestOk => 'Ryšys veikia';
  @override
  String get syncModeFull => 'Visas režimas';
  @override
  String get syncModeCompatible => 'Suderinamumo režimas';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Skaitymas, rašymas ir trynimas';
  @override
  String get syncCapEtags => 'Failų atspaudai (ETag)';
  @override
  String get syncCapNoEtags => 'Nėra failų atspaudų (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Lyginamas dydis ir data; abejojant atsisiunčiama iš naujo';
  @override
  String get syncCapGuarded => 'Apsaugotas rašymas';
  @override
  String get syncCapUnguarded => 'Neapsaugotas rašymas';
  @override
  String get syncCapUnguardedDetail =>
      'Failas serveryje patikrinamas prieš pat rašant';
  @override
  String get syncCapMove => 'Pervadinama neįkeliant iš naujo';
  @override
  String get syncCapNoMove => 'Serveryje pervadinti negalima';
  @override
  String get syncCapNoMoveDetail =>
      'Pervadinimas tampa trynimu ir nauju įkėlimu';
  @override
  String get syncCompatibleNote =>
      'Suderinamumo režimu sinchronizavimas veikia taip pat, tik '
      'su keliomis papildomomis užklausomis.';
  @override
  String get syncTestInvalidUrl => 'Netinkamas adresas';
  @override
  String get syncTestInvalidUrlHint =>
      'Įveskite http:// arba https:// adresą be naudotojo ir '
      'slaptažodžio.';
  @override
  String get syncTestOffline => 'Serveris nepasiekiamas';
  @override
  String get syncTestOfflineHint =>
      'Ar įjungtas VPN? 10.x arba 192.168.x adresas veikia tik '
      'iš to paties tinklo.';
  @override
  String get syncTestAuth => 'Naudotojas arba slaptažodis atmestas';
  @override
  String get syncTestAuthHint => 'Patikrinkite juos ir bandykite dar kartą.';
  @override
  String get syncTestNotFound => 'Katalogas neegzistuoja';
  @override
  String get syncTestNotFoundHint =>
      'Sukurkite jį serveryje arba pataisykite adresą.';
  @override
  String get syncTestUnsupported => 'Tai ne WebDAV katalogas';
  @override
  String get syncTestUnsupportedHint => 'Serveris atsako, bet ne kaip WebDAV.';
  @override
  String get syncTestFailed => 'Patikrinti nepavyko';
  @override
  String get syncSaveFailed =>
      'Nustatymai neišsaugoti: slaptažodžio čia įrašyti nepavyko.';
  @override
  String get syncTestCertificate => 'Sertifikatu nepasitikima';
  @override
  String get syncTestCertificateHint =>
      'Sertifikato patikrinti nepavyksta. Pasitikėkite juo tik jei jo '
      'atspaudas sutampa su tuo, kurį rodo serveris.';
  @override
  String get syncCertTrustTitle => 'Pasitikėti šiuo sertifikatu?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Nepavyksta patikrinti $host sertifikato.\n\nSHA-256 '
      'atspaudas:\n$fingerprint\n\nPasitikėkite juo tik jei tai '
      'laukiamas sertifikatas. Niman priima tik šį sertifikatą šiai '
      'paskirčiai ir jokio kito.';
  @override
  String get syncCertTrustAction => 'Pasitikėti šiuo sertifikatu';
  @override
  String get syncCertTrustedTitle => 'Sertifikatu pasitikima';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Pamiršti šį sertifikatą?';
  @override
  String get syncCertForgetBody =>
      'Ši paskirtis vėl tikrinama pagal įrenginio sertifikatų saugyklą, o '
      'savarankiškai pasirašytą sertifikatą teks patvirtinti dar kartą. '
      'Daugiau niekas nesikeičia.';
  @override
  String get syncCertForgetAction => 'Pamiršti';
  @override
  String get syncNowAction => 'Sinchronizuoti dabar';
  @override
  String get syncSectionServer => 'Serveris';
  @override
  String get syncServerRow => 'Adresas, naudotojas ir slaptažodis';
  @override
  String get syncRetestTitle => 'Dar kartą patikrinti serverį';
  @override
  String syncProbedAgo(String when) => 'Paskutinis patikrinimas $when';
  @override
  String get syncDisconnectTitle => 'Atjungti šią biblioteką';
  @override
  String get syncDisconnectSubtitle => 'Failai lieka čia ir serveryje';
  @override
  String get syncDisconnectConfirmTitle => 'Atjungti sinchronizavimą?';
  @override
  String get syncDisconnectConfirmBody =>
      'Ši biblioteka šiame įrenginyje nebebus sinchronizuojama. '
      'Joks failas neištrinamas nei čia, nei serveryje. Vėl '
      'prijungus, pirmasis sinchronizavimas prasidės iš naujo.';
  @override
  String get syncDisconnectConfirm => 'Atjungti';
  @override
  String get syncFirstTitle => 'Pirmasis sinchronizavimas';
  @override
  String get syncFirstIntro => 'Biblioteka palyginta su katalogu serveryje:';
  @override
  String get syncFirstUpload => 'Bus įkelta';
  @override
  String get syncFirstDownload => 'Bus atsisiųsta';
  @override
  String get syncFirstBoth => 'Abiejose pusėse';
  @override
  String get syncFirstBothHint =>
      'Vienodi: neperduodama. Skirtingi: reikia išspręsti';
  @override
  String get syncFirstNoDelete =>
      'Pirmasis sinchronizavimas nieko neištrina nei čia, nei '
      'serveryje.';
  @override
  String get syncStartAction => 'Pradėti';
  @override
  String syncMassTrashTitle(int count) =>
      'Perkelti failus į šiukšlinę ($count)?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Serveryje trūksta $count iš $total sinchronizuotų failų. '
      'Dažniausiai tai reiškia neteisingą adresą, neprijungtą '
      'NAS diską arba per klaidą ištuštintą katalogą.';
  @override
  String get syncMassTrashHint =>
      'Jei tikrai juos ištrynėte kitame įrenginyje, '
      'patvirtinkite: čia jie bus perkelti į šiukšlinę.';
  @override
  String get syncMassTrashConfirm => 'Perkelti į šiukšlinę';
  @override
  String syncMassDeleteTitle(int count) =>
      'Ištrinti failus iš serverio ($count)?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Čia trūksta $count iš $total sinchronizuotų failų. Jei jų '
      'neištrynėte, atšaukite ir patikrinkite bibliotekos '
      'katalogą.';
  @override
  String get syncMassDeleteConfirm => 'Ištrinti iš serverio';
  @override
  String get syncStageConnecting => 'Jungiamasi prie serverio…';
  @override
  String get syncStageComparing => 'Lyginama su serveriu…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sinchronizuojama · $done iš $total';
  @override
  String get syncStatusWarnings => 'Sinchronizuota su įspėjimais';
  @override
  String syncConflictsHeader(int count) => 'Pakeista čia ir serveryje · $count';
  @override
  String get syncConflictHint => 'Nė viena versija nepaliesta';
  @override
  String get syncResolveAction => 'Išspręsti';
  @override
  String syncFailuresHeader(int count) => 'Nesinchronizuota · $count';
  @override
  String get syncFailuresHint => 'Bus bandoma per kitą sinchronizavimą';
  @override
  String get syncAbortAuth => 'Serveris atmetė slaptažodį';
  @override
  String get syncAbortMissingPassword => 'Slaptažodis neišsaugotas';
  @override
  String get syncAbortOffline => 'Serveris nepasiekiamas';
  @override
  String get syncAbortRemoteMissing => 'Katalogo serveryje nebėra';
  @override
  String get syncAbortUnsupported => 'Serveris nebeveikia kaip WebDAV';
  @override
  String get syncAbortFailed => 'Sinchronizuoti nepavyko';
  @override
  String get syncAbortNotConfirmed => 'Sinchronizavimas atšauktas';
  @override
  String get syncAbortNothingTouched =>
      'Nė vienas failas nepaliestas. Jūsų pakeitimai lieka čia '
      'iki kito sėkmingo sinchronizavimo.';
  @override
  String syncLastSuccess(String when) =>
      'Paskutinis sėkmingas sinchronizavimas $when';
  @override
  String get syncNoSuccessYet => 'Dar nė vieno sėkmingo sinchronizavimo';
  @override
  String get syncUpdatePasswordAction => 'Atnaujinti slaptažodį';
  @override
  String get syncRetryAction => 'Bandyti dar kartą';
  @override
  String get syncOpenSettingsAction => 'Nustatymai';
  @override
  String syncTrashedSnack(int count) => switch ((count % 10, count % 100)) {
    (_, >= 11 && <= 19) =>
      'Sinchronizuota · $count kitur ištrintų failų yra '
          'šiukšlinėje',
    (1, _) =>
      'Sinchronizuota · $count kitur ištrintas failas yra '
          'šiukšlinėje',
    (0, _) =>
      'Sinchronizuota · $count kitur ištrintų failų yra '
          'šiukšlinėje',
    _ =>
      'Sinchronizuota · $count kitur ištrinti failai yra '
          'šiukšlinėje',
  };
  @override
  String syncConflictsSnack(int count) => switch ((count % 10, count % 100)) {
    (_, >= 11 && <= 19) => 'Sinchronizuota · $count konfliktų laukia sprendimo',
    (1, _) => 'Sinchronizuota · $count konfliktas laukia sprendimo',
    (0, _) => 'Sinchronizuota · $count konfliktų laukia sprendimo',
    _ => 'Sinchronizuota · $count konfliktai laukia sprendimo',
  };
  @override
  String get syncShowAction => 'Rodyti';
  @override
  String get syncConflictTitle => 'Išspręsti konfliktą';
  @override
  String get syncConflictBinary =>
      'Tai ne tekstinis failas: pasirinkite, kurią kopiją '
      'palikti.';
  @override
  String get syncConflictKeepNote =>
      'Nepalikta kopija lieka pastabos istorijoje.';
  @override
  String get syncKeepLocal => 'Palikti šio įrenginio';
  @override
  String get syncKeepRemote => 'Palikti serverio';
  @override
  String get syncConflictLoadFailed => 'Nepavyko perskaityti abiejų versijų';
  @override
  String get syncResolveFailed => 'Nepavyko išspręsti konflikto';
  @override
  String get syncResolved => 'Konfliktas išspręstas';
  @override
  String get syncConflictMoved =>
      'Viena iš versijų tuo metu pasikeitė: konfliktas perskaitytas iš naujo, '
      'pasirinkite dar kartą.';
  @override
  String get syncSectionWhen => 'Kada sinchronizuoti';
  @override
  String get syncAutoTitle => 'Automatiškai';
  @override
  String get syncAutoSubtitle =>
      'Po pakeitimų, atidarius ir kas tam tikrą laiką';
  @override
  String get syncIntervalTitle => 'Serverio tikrinimo intervalas';
  @override
  String get syncIntervalSubtitle => 'Tik kol programa atidaryta';
  @override
  String get syncIntervalDialogBody =>
      'Kad matytumėte kituose įrenginiuose atliktus pakeitimus, kol programa '
      'atidaryta. Pasirinkus „Niekada“ – tik po pakeitimų ir atidarius.';
  @override
  String syncIntervalMinutes(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count minutė'
      : count % 10 >= 2 && (count % 100 < 11 || count % 100 > 19)
      ? '$count minutės'
      : '$count minučių';
  @override
  String get syncIntervalNever => 'Niekada';
  @override
  String get syncWifiOnlyTitle => 'Tik per Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Mobiliuoju ryšiu sinchronizuoti tik rankiniu būdu';
  @override
  String syncPendingChanges(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count pakeitimas laukia'
      : count % 10 >= 2 && (count % 100 < 11 || count % 100 > 19)
      ? '$count pakeitimai laukia'
      : '$count pakeitimų laukia';
  @override
  String syncRetryIn(String wait) => 'kitas bandymas po $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Laukiama Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Laukiama ryšio';
  @override
  String get syncMobileDataHint =>
      '„Sinchronizuoti dabar“ vis tiek naudoja mobiliuosius duomenis.';
  @override
  String get syncQueueKeptHint =>
      'Pakeitimai lieka čia, net jei uždarysite programą, ir išsiunčiami '
      'patys, kai serveris atsako.';
  @override
  String get syncAutoPaused => 'Automatinis sinchronizavimas pristabdytas';
  @override
  String get syncPausedAuthHint =>
      'Jis bus tęsiamas, kai atnaujinsite slaptažodį arba sinchronizuosite '
      'rankiniu būdu.';
  @override
  String get syncPausedServerHint =>
      'Jis bus tęsiamas, kai pataisysite adresą arba sinchronizuosite '
      'rankiniu būdu.';
  @override
  String get syncPausedConfirmHint =>
      '„Sinchronizuoti dabar“ parodo, kas būtų pašalinta, ir pirmiausia '
      'paklausia.';
  @override
  String get syncNeedsConfirmation => 'Laukiama jūsų patvirtinimo';
  @override
  String get syncMergeIntro =>
      'Pakeitimai, kurie nepersidengia, jau sulieti; ten, kur persidengia, '
      'pasirinkite, ką palikti.';
  @override
  String get syncMergeClean =>
      'Abi versijos susilieja pačios: niekas nepersidengia.';
  @override
  String get syncMergeNoBase =>
      'Nėra bendros versijos, pagal kurią sujungti: kiekvienoje vietoje, kur '
      'kopijos skiriasi, renkatės jūs.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Persidengimas $index iš $total';
  @override
  String get syncMergeFromLocal => 'Iš šio įrenginio';
  @override
  String get syncMergeFromRemote => 'Iš serverio';
  @override
  String get syncMergeRemovedLines => 'Pašalintos eilutės';
  @override
  String get syncMergeAbsentLines => 'Nėra šioje kopijoje';
  @override
  String get syncMergeKeepLocal => 'Mano';
  @override
  String get syncMergeKeepRemote => 'Serverio';
  @override
  String get syncMergeKeepBoth => 'Abi';
  @override
  String get syncMergeSave => 'Išsaugoti suliejimą';
  @override
  String get syncMergeKeepWhole => 'Arba palikti vieną visą kopiją';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Praleisti';
  @override
  String get welcomeNext => 'Toliau';
  @override
  String get welcomeBack => 'Atgal';
  @override
  String get welcomeStart => 'Pradėk rašyti';
  @override
  String get welcomeClose => 'Uždaryti';
  @override
  String get welcomeNotesTitle => 'Tavo pastabos yra failai';
  @override
  String get welcomeNotesBody =>
      'Viena pastaba yra vienas .md failas tavo pasirinktuose '
      'kataloguose. Jokios paskyros ir jokio mūsų formato: jos lieka '
      'tavo ir be Niman, o sinchronizuojamos su tavo serveriu.';
  @override
  String get welcomeModesTitle => 'Rašyk, kaip tau patogu';
  @override
  String get welcomeModesBody =>
      'Matyk pastabą jau suformatuotą, kol rašai, arba rašyk jos '
      'Markdown. Su [[ susiesi kitą pastabą; formulės ir diagramos '
      'nusipiešia pačios.';
  @override
  String get welcomeKindsTitle => 'Pastaba gali būti ir daugiau';
  @override
  String get welcomeKindsBody =>
      'Pirkinių sąrašas, lenta, kortelių kaladė, pateiktis. Keičiasi tik '
      'vaizdas: failas lieka pastaba.';
  @override
  String get welcomeWorkTitle => 'Imkis ko nors didelio';
  @override
  String get welcomeWorkBody =>
      'Projektas laiko kartu romaną, kursą, baigiamąjį darbą ar '
      'programinę įrangą. Lentoje išdėstai pastabas ir paveikslėlius ir '
      'sujungi juos rodyklėmis.';
  @override
  String get welcomeReadTitle => 'Skaityk ir mokykis';
  @override
  String get welcomeReadBody =>
      'PDF, knygos ir komiksai atsiveria ten, kur baigei skaityti. Tai, '
      'ką pažymi, patenka į pastabą ir gali virsti kortelėmis kartojimui.';
  @override
  String get welcomeDaysTitle => 'Sek savo dienas';
  @override
  String get welcomeDaysBody =>
      'Užduotys su terminais ir priminimais, po pastabą per dieną '
      'dienoraštyje, įvykiai kalendoriuje. Pradžia surenka tai, ko '
      'reikia šiandien.';
  @override
  String get welcomeQuestionTitle => 'Ar jau rašei Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Tai nustato tik, kaip programa paleidžiama. Bet kurį '
      'redaktorių gali įjungti ar išjungti skiltyje Nustatymai → '
      'Redaktorius bet kada.';
  @override
  String get welcomeAnswerNone => 'Niekada';
  @override
  String get welcomeAnswerNoneHint =>
      'Gyvasis redaktorius, o Markdown šaltinis nesiūlomas, kol jo '
      'neįjungi.';
  @override
  String get welcomeAnswerSome => 'Šiek tiek';
  @override
  String get welcomeAnswerSomeHint =>
      'Gyvasis redaktorius atidaro pastabas; Markdown šaltinis yra '
      'per vieną jungiklį.';
  @override
  String get welcomeAnswerFluent => 'Visą laiką';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown šaltinis, kaip programa ateina.';
  @override
  String get welcomeTourOffer => 'Parodyk man programą';
  @override
  String get welcomeTourOfferNote =>
      'Apžvalga prasideda, kai tavo pirmoji biblioteka atidaryta, '
      'ir rodo į tikruosius valdiklius.';
  @override
  String get welcomeDeckCommand => 'Ką Niman moka';
  @override
  String get welcomeTourCommand => 'Atlik apžvalgą';
  @override
  String get tourDone => 'Baigta';
  @override
  String get tourOfferTitle => 'Parodyti tau?';
  @override
  String get tourOfferBody =>
      'Keli žingsniai per programą, rodant į tikruosius valdiklius. '
      'Gali sustoti bet kuriame žingsnyje ir vėliau tęsti iš '
      'komandų paletės.';
  @override
  String get tourOfferYes => 'Parodyk';
  @override
  String get tourOfferNo => 'Ne dabar';
  @override
  String get tourTreeTitle => 'Tavo biblioteka';
  @override
  String get tourTreeBody =>
      'Tai katalogas, kurį pasirinkai, katalogas po katalogo. '
      'Viskas, ką padarai failui už Nimano ribų, atsiranda čia tą '
      'akimirką, kai jis atkeliauja.';
  @override
  String get tourCreateTitle => 'Sukurk pastabą';
  @override
  String get tourCreateBody =>
      'Užrašai, sąrašai, balso pastabos, šablonai, katalogai ir greita '
      'pastaba visi prasideda čia.';
  @override
  String get tourNoteTitle => 'Viena pastaba vienu metu';
  @override
  String get tourNoteBody =>
      'Pastaba ekrane; atidarytos lieka kortelėse virš jos, o '
      'plačiame lange šalia gali atsiverti antras skydelis.';
  @override
  String get tourModesTitle => 'Trys būdai rašyti';
  @override
  String get tourModesBody =>
      'Rašyk Markdown šaltinį, rašyk jį taip, kaip skaitoma, arba '
      'skaityk jį — šis jungiklis yra pagal pastabą, o bibliotekos '
      'nustatymas lemia, kas atsidaro.';
  @override
  String get tourToolbarTitle => 'Įrankių juosta';
  @override
  String get tourToolbarBody =>
      'Formatavimas eilutėje, kurioje esi, ir tie patys veiksmai '
      'dešiniuoju pelės klavišu. Kiekviena konstrukcija, kurią '
      'Niman skaito, yra sukčiavimo lapelyje.';
  @override
  String get tourCheatsheetTitle => 'Kiekviena konstrukcija, parašyta šalia';
  @override
  String get tourCheatsheetBody =>
      'Tai sukčiavimo lapelis. Kiekvieną pavyzdį galima '
      'nukopijuoti, o Įterpti įdeda jį į atidarytą pastabą.';
  @override
  String get tourCheatsheetOpen => 'Atidaryk jį';
  @override
  String get tourDockTitle => 'Struktūra, žymos, istorija';
  @override
  String get tourDockBody =>
      'Pastabos struktūra, jos žymos ir ankstesnės versijos, šalia. '
      'Telefone pastabos meniu atidaro tuos pačius tris.';
  @override
  String get tourLibraryTitle => 'Bibliotekos meniu';
  @override
  String get tourLibraryBody =>
      'Tavo biblioteka įvardyta juostos pradžioje. Jos meniu atveria kitą '
      'biblioteką, parodo sinchronizavimą, importuoja katalogą ir uždaro '
      'šią.';
  @override
  String get tourPlacesBody =>
      'Pradžia, Užrašai, Užduotys, Dienoraštis, Knygos, Mokymasis, '
      'Projektai ir Statistika, kiekvienas su savo pavadinimu. Dešinysis '
      'paspaudimas ant vieno atveria jo meniu: atverk jį šalia užrašų '
      'arba paslėpk iš juostos.';
  @override
  String get tourBarBody =>
      'Keturios vietos, kurias naudoji dažniausiai; jas parenka '
      'Nustatymai → Naršymas. Likusios yra skiltyje Daugiau.';
  @override
  String get tourColumnTitle => 'Stulpelis kiekvienai vietai';
  @override
  String get tourColumnBody =>
      'Šalia užrašų kiekviena vieta turi savo stulpelį: Užrašų medį, '
      'Užduočių rodinius, Dienoraščio mėnesį, Knygų lentynas, Mokymosi '
      'kaladės. Paspaudus vietą, kurioje esi, stulpelis parodomas arba '
      'paslepiamas.';
  @override
  String get tourSearchBody =>
      'Užrašai, užduotys, komandos ir nustatymai vienoje paieškoje: '
      'rašyk, kad peršoktum prie vieno iš jų arba jį paleistum.';
  @override
  String get tourCreatePhoneBody =>
      'Pliusas atveria lapą Naujas: užrašą, užduotį, įvykį, šiandienos '
      'dienoraščio įrašą ir kita. Palaikytas daro tai, kam skirta vieta.';
  @override
  String get tourMoreBody =>
      'Vietos, kurių juosta nerodo, tada biblioteka — perjungimas, '
      'sinchronizavimas, importas, šiukšlinė — ir Nustatymai.';
  @override
  String get tourNotePhoneBody =>
      'Užrašas ekrane. Atverti užrašai lieka atverti: skaičius jo '
      'juostoje atveria jų sąrašą.';
  @override
  String welcomePageOf(int page, int of) => '$page iš $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Žymėti įdėtus langelius';
  @override
  String get cascadeChecklistSubtitle =>
      'Pažymėjus langelį pažymimi ir po juo įdėti. Nuėmus žymę jie '
      'paliekami.';
  @override
  String get linkPreviewTitle => 'Nuorodų peržiūra';
  @override
  String get linkPreviewSubtitle =>
      'Perkelkite pelę virš nuorodos skaitymo rodinyje arba laikykite '
      'nuspaudę Ctrl (Mac – ⌘) virš nuorodos redaktoriuje, kad mažoje '
      'kortelėje pamatytumėte pastabą, į kurią ji rodo. Jutikliniame ekrane '
      'skaitymo rodinyje ilgai palieskite nuorodą.';
  @override
  String get linkPreviewOpen => 'Atidaryti';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Perkurti indeksą';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Ar turėjote omenyje $fix?';
  @override
  String get templateHintNoFix =>
      'Pataisymas nesiūlomas — tekstas lieka toks, koks parašytas.';
  @override
  String get templateHintFixAction => 'Taisyti';
  @override
  String get templateHintDismissAction => 'Atmesti';
  @override
  String templateProblems(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) {
      return '$count problema šiame šablone';
    }
    if (mod10 >= 2 && mod10 <= 9 && (mod100 < 11 || mod100 > 19)) {
      return '$count problemos šiame šablone';
    }
    return '$count problemų šiame šablone';
  }
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Antraštės: $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokai: $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Antraštės visoje bibliotekoje';
  @override
  String get wikilinkBlocksEverywhere => 'Blokai visoje bibliotekoje';
  @override
  String wikilinkPlacesIn(String named) => 'Vietos: $named';
  @override
  String get wikilinkThisNote => 'ši pastaba';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Nė viena antraštė neatitinka „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Joks blokas neatitinka „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Nė viena pastaba neatitinka „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Joks failas neatitinka „$query“.';
  @override
  String get wikilinkNoHeading =>
      'šioje pastaboje nėra antraštės tokiu pavadinimu';
  @override
  String get wikilinkNoBlock => 'šioje pastaboje nėra bloko su tokiu ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'jokioje bibliotekos pastaboje nėra tokios antraštės';
  @override
  String get wikilinkNoBlockAnywhere =>
      'jokioje bibliotekos pastaboje nėra bloko su tokiu ID';
  @override
  String get wikilinkNoNote =>
      'bibliotekoje nėra nieko tokiu pavadinimu ar slapyvardžiu';
  @override
  String wikilinkAlias(String alias) => 'slapyvardis $alias';
  @override
  String get wikilinkBookNote =>
      'Puslapis pasirenkamas, o ne įvardijamas iš sąrašo: įrašykite jo numerį.';
  @override
  String get wikilinkFooterMove => 'perkelti';
  @override
  String get wikilinkFooterOr => 'arba';
  @override
  String get wikilinkFooterInsert => 'įterpti';
  @override
  String get wikilinkFooterClose => 'uždaryti';
  @override
  String get suggesterPageHint => 'įrašykite skaičių';
  @override
  String get suggesterChapterHint => 'pavadinkite failą knygoje';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'atidaryti riestiniai skliaustai neuždaryti: niekas neuždaro šios vietos '
      'rezervavimo žymos';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tuščia vietos rezervavimo žyma: tarp skliaustų nėra pavadinimo';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'nežinoma vietos rezervavimo žyma „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” be etiketės: nieko neklausia, o vietos rezervavimo žyma lieka '
      'vietoje';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” be pavadinimo: nieko neskaičiuoja, o vietos rezervavimo žyma '
      'lieka vietoje';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” nepriima filtrų: žymeklis neįrašomas, o vietos rezervavimo žyma '
      'lieka vietoje';
  @override
  String get templateProblemUnclosedQuote =>
      'neuždaryta kabutė datų formate: viskas po jos skaitoma kaip paprastas '
      'tekstas';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'nežinomas datos tokenas „$token”';
  @override
  String get templateProblemEmptyFilter =>
      'tuščias filtras: po „|” nėra pavadinimo';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” perkelia datą: perkėlimą priima tik $formats, ir tik prieš '
      'bet '
      'kurį kitą filtrą';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” nėra datos perkėlimas: perkėlimas yra skaičius ir vienetas, '
      'kaip „+7d” arba „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” pritraukia prie $units, o ne prie „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” reikia skaičiaus jo pločiui, o „$argument” juo nėra';
  @override
  String templateProblemUnknownFilter(String name) =>
      'nežinomas filtras „$name”';
  @override
  String get diagramTitle => 'Diagrama';

  @override
  String get fullScreen => 'Visas ekranas';
  @override
  String get commandInsertDiagram => 'Įterpti diagramą…';

  @override
  String get toolbarDiagram => 'Diagrama';

  @override
  String diagramAllKinds(int count) => 'Visi tipai ($count)';

  @override
  String get diagramCommonKinds => 'Dažni tipai';

  @override
  String diagramOpensBuilder(String kind) => '$kind, atidaro kūrimo įrankį';

  @override
  String diagramInsertsStarter(String kind) => '$kind, įterpia pradinį šabloną';

  @override
  String get diagramKindFlowchart => 'Srautų diagrama';

  @override
  String get diagramHintFlowchart => 'Žingsniai ir sprendimai';

  @override
  String get diagramKindSequence => 'Sekų diagrama';

  @override
  String get diagramHintSequence => 'Žinutės iš eilės';

  @override
  String get diagramKindPie => 'Skritulinė diagrama';

  @override
  String get diagramHintPie => 'Visumos dalys';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Užduotys pagal datas';

  @override
  String get diagramKindMindMap => 'Minčių žemėlapis';

  @override
  String get diagramHintMindMap => 'Idėjos aplink šaknį';

  @override
  String get diagramKindTimeline => 'Laiko juosta';

  @override
  String get diagramHintTimeline => 'Įvykiai iš eilės';

  @override
  String get diagramKindClass => 'Klasių diagrama';

  @override
  String get diagramHintClass => 'Tipai ir ryšiai';

  @override
  String get diagramKindState => 'Būsenų diagrama';

  @override
  String get diagramHintState => 'Būsenos ir perėjimai';

  @override
  String get diagramKindEr => 'Esybių ryšių';

  @override
  String get diagramHintEr => 'Esybės ir ryšiai';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Žmonės ir sistemos';

  @override
  String get diagramKindRequirement => 'Reikalavimai';

  @override
  String get diagramHintRequirement => 'Poreikiai ir jų atitiktis';

  @override
  String get diagramKindJourney => 'Vartotojo kelionė';

  @override
  String get diagramHintJourney => 'Kaip vyko užduotis';

  @override
  String get diagramKindGitGraph => 'Git grafas';

  @override
  String get diagramHintGitGraph => "Šakos ir commit'ai";

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kortelės stulpeliuose';

  @override
  String get diagramKindQuadrant => 'Kvadrantai';

  @override
  String get diagramHintQuadrant => 'Taškai ant dviejų ašių';

  @override
  String get diagramKindXyChart => 'XY diagrama';

  @override
  String get diagramHintXyChart => 'Stulpeliai ir linijos';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Srautai tarp mazgų';

  @override
  String get diagramKindBlock => 'Blokai';

  @override
  String get diagramHintBlock => 'Blokai tinklelyje';

  @override
  String get diagramKindPacket => 'Paketas';

  @override
  String get diagramHintPacket => 'Laukai pagal bitus';

  @override
  String get diagramKindRadar => 'Radaras';

  @override
  String get diagramHintRadar => 'Kreivės virš ašių';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Medis kaip plotai';

  @override
  String get diagramKindArchitecture => 'Architektūra';

  @override
  String get diagramHintArchitecture => 'Paslaugos ir ryšiai';

  @override
  String get commandExpandSelection => 'Išplėsti pasirinkimą';

  @override
  String get commandShrinkSelection => 'Susiaurinti pasirinkimą';

  @override
  String get commandGoToHeading => 'Eiti į antraštę';

  @override
  String get commandGoToLine => 'Eiti į eilutę';

  @override
  String get commandNextHeading => 'Kita antraštė';

  @override
  String get commandPreviousHeading => 'Ankstesnė antraštė';

  @override
  String get commandToggleFold => 'Perjungti sutraukimą';

  @override
  String get commandFoldAll => 'Sutraukti viską';

  @override
  String get commandUnfoldAll => 'Išskleisti viską';

  @override
  String goToLineHint(int line, int lines) =>
      'Eilutė $line iš $lines. Įveskite eilutės numerį arba eilutė:stulpelis.';

  @override
  String get commandInsertTemplate => 'Įterpti šabloną';
  @override
  String get commandInsertColumns => 'Įterpti stulpelius';

  @override
  String get commandInsertEisenhower => 'Įterpti Eisenhowerio matricą';

  @override
  String get eisenhowerMatrix => 'Eisenhowerio matrica';

  @override
  String get commandInsertMindMap => 'Įterpti minčių žemėlapį';

  @override
  String get commandConvertListToMindMap =>
      'Konvertuoti sąrašą į minčių žemėlapį';
  @override
  String get commandMoveLineUp => 'Perkelti eilutę aukštyn';
  @override
  String get commandMoveLineDown => 'Perkelti eilutę žemyn';
  @override
  String get commandDuplicateLineUp => 'Dubliuoti eilutę aukštyn';
  @override
  String get commandDuplicateLineDown => 'Dubliuoti eilutę žemyn';
  @override
  String get commandDeleteLine => 'Ištrinti eilutę';
  @override
  String get commandInsertLineBelow => 'Įterpti eilutę žemiau';
  @override
  String get commandInsertLineAbove => 'Įterpti eilutę aukščiau';
  @override
  String get commandSelectLine => 'Pasirinkti eilutę';

  @override
  String get commandFormatTable => 'Formatuoti lentelę';
  @override
  String get commandGoToMatchingBracket => 'Eiti prie atitinkamo skliaustelio';
  @override
  String get commandToggleComment => 'Perjungti komentarą';
  @override
  String get commandJoinLines => 'Sujungti eilutes';
  @override
  String get commandUpperCase => 'Konvertuoti į didžiąsias raides';
  @override
  String get commandLowerCase => 'Konvertuoti į mažąsias raides';
  @override
  String get commandTitleCase => 'Konvertuoti į antraštės raides';
  @override
  String get commandSortLinesAscending => 'Rikiuoti eilutes didėjimo tvarka';
  @override
  String get commandSortLinesDescending => 'Rikiuoti eilutes mažėjimo tvarka';
  @override
  String get toolMindMapSubtitle =>
      'Pakeičia sąrašą prie žymeklio minčių žemėlapiu';

  @override
  String get toolMindMapNeedsList => 'Žymeklis nėra sąraše';

  @override
  String get toolEisenhowerSubtitle =>
      'Tinklelis su skubiais ir svarbiais darbais';

  @override
  String get eisenhowerUrgent => 'Skubu';

  @override
  String get eisenhowerNotUrgent => 'Neskubu';

  @override
  String get eisenhowerImportant => 'Svarbu';

  @override
  String get eisenhowerNotImportant => 'Nesvarbu';

  @override
  String get toolNeedsEditor => 'Užrašas neatidarytas redaktoriuje';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Teksto atpažinimas';

  @override
  String get ocrIntro =>
      'Nuskaito nuskenuotų PDF ir paveikslėlių tekstą į šalia '
      'esantį užrašą. Viskas vyksta šiame įrenginyje: variklis ir '
      'kiekviena kalba atsisiunčiami vieną kartą, kai prireikia '
      'pirmą kartą.';

  @override
  String get ocrEngineTitle => 'Variklis';

  @override
  String get ocrEngineSystem => 'Sistemos biblioteka';

  @override
  String get ocrEngineBundled => 'Įtrauktas į programėlę';

  @override
  String get ocrEngineUnavailable => 'Šiam įrenginiui variklio nėra';

  @override
  String get ocrEngineDeleteTitle => 'Ištrinti variklį?';

  @override
  String get ocrQualityTitle => 'Kokybė';

  @override
  String get ocrQualityFast => 'Greita';

  @override
  String get ocrQualityBest => 'Geriausia';

  @override
  String get ocrQualityHint =>
      'Greita: 1–4 MB kalbai, sparti bet kuriame įrenginyje. '
      'Geriausia: 10–15 MB kalbai, geresnė sudėtingiems skenams, '
      'du–tris kartus lėtesnė. Kiekviena kokybė turi savo kalbas.';

  @override
  String get ocrLanguageTitle => 'Numatytoji kalba';

  @override
  String get ocrAlsoTitle => 'Antroji kalba';

  @override
  String get ocrAlsoSubtitle => 'Puslapiams, kuriuose maišosi dvi kalbos';

  @override
  String get ocrAlsoNone => 'Nėra';

  @override
  String ocrOnDevice(String size) => 'Šiame įrenginyje · $size';

  @override
  String get ocrOtherLanguages => 'Kitos kalbos';

  @override
  String ocrSearchLanguages(int count) => 'Ieškoti tarp $count kalbų';

  @override
  String get ocrLanguageDefault => 'Numatytoji';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Ištrinti $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Bus atlaisvinta $size. Failas bus atsisiųstas iš naujo, kai '
      'jo prireiks teksto atpažinimui.';

  @override
  String get ocrRecognizeAction => 'Atpažinti tekstą';

  @override
  String get ocrPagesTitle => 'Puslapiai';

  @override
  String ocrPagesAll(int count) => 'Visi $count';

  @override
  String ocrPagesThis(int page) => 'Šis puslapis ($page)';

  @override
  String get ocrPagesFrom => 'Nuo';

  @override
  String get ocrPagesTo => 'iki';

  @override
  String get ocrSavedAs => 'Bus įrašyta kaip';

  @override
  String get ocrSavedAsHint =>
      'Užrašas šalia failo, po skyrių kiekvienam puslapiui. Paieška '
      'jį randa kaip bet kurį užrašą.';

  @override
  String get ocrPdfHasText =>
      'Šiame PDF jau yra teksto: galbūt jo atpažinti nereikia.';

  @override
  String ocrNeedsDownload(String size) => 'Pirmiausia atsisiųsti $size';

  @override
  String get ocrNeedsDownloadHint => 'Tik kartą: vėliau veikia neprisijungus.';

  @override
  String get ocrDownloadAndRecognize => 'Atsisiųsti ir atpažinti';

  @override
  String ocrRecognizing(int page, int total) =>
      'Atpažįstamas $page psl. iš $total';

  @override
  String get ocrPreparing => 'Atsisiunčiama, ko reikia atpažinimui…';

  @override
  String ocrRecognized(int words) => 'Tekstas atpažintas · žodžių: $words';

  @override
  String get ocrOpenText => 'Atverti tekstą';

  @override
  String get ocrFailed => 'Teksto atpažinti nepavyko';

  @override
  String get commandNeedOcrFile => 'Reikia PDF arba paveikslėlio ekrane';

  @override
  String get ocrTextTitle => 'Tekstas';

  @override
  String get ocrScanTitle => 'Skenas';

  @override
  String get ocrOpenAsNote => 'Atverti kaip užrašą';

  @override
  String get ocrShowText => 'Rodyti tekstą';

  @override
  String get ocrHideText => 'Slėpti tekstą';

  @override
  String get ocrCopyText => 'Kopijuoti';
  @override
  String get ocrAreaTitle => 'Atpažintas tekstas';
  @override
  String get ocrAreaAction => 'Srities tekstas';
  @override
  String get ocrAreaNothing => 'Teksto nerasta.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      '$page psl.: $lines eil. prarado vietą skenuotame vaizde. '
      'Pastabos ten taikomos visam puslapiui.';

  @override
  String ocrRecognizeAgain(int page) => 'Atpažinti $page psl. iš naujo';

  @override
  String get captureWebPage => 'Išsaugoti tinklalapį';

  @override
  String get capturePageField => 'Puslapis';

  @override
  String get captureFromClipboard => 'Paimta iš iškarpinės.';

  @override
  String get captureInvalidUrl =>
      'Žiniatinklio adresas prasideda http:// arba https://.';

  @override
  String get captureRead => 'Skaityti';

  @override
  String get captureDownloading => 'Atsisiunčiama…';

  @override
  String captureDownloaded(String size) => 'Atsisiųsta · $size';

  @override
  String captureFewWords(int words) => 'Rasta tik žodžių: $words';

  @override
  String get captureRunningBrowser => 'Puslapis paleidžiamas naršyklėje…';

  @override
  String get captureBrowserPrivacy =>
      'Naršyklė veikia paslėpta, su savo profiliu, kuris vėliau ištrinamas: '
      'jūsų naršyklė ir jos prisijungimai neliečiami.';

  @override
  String get captureReadInBrowser => 'Perskaityta paleidus puslapį naršyklėje';

  @override
  String get captureNoArticle =>
      'Straipsnis nerastas: pastaba išsaugo pavadinimą, aprašymą ir nuorodą.';

  @override
  String get captureTitleField => 'Pavadinimas';

  @override
  String get captureFolderField => 'Aplankas';

  @override
  String get captureAddTag => 'Pridėti žymą';

  @override
  String get capturePreview => 'Peržiūra';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Žodžių: $words · $minutes min.';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Atsisiųsti paveikslėlius ($count) į $folder/';

  @override
  String get captureRemoved => 'Pašalinta';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Scenarijų: $scripts, stilių: $styles';

  @override
  String get captureRemovedMenu => 'Naršymo meniu';

  @override
  String get captureRemovedBanner => 'Slapukų reklamjuostė';

  @override
  String captureRemovedAround(int words) =>
      'Likusi puslapio dalis · žodžių: $words';

  @override
  String get captureSaveNote => 'Išsaugoti pastabą';

  @override
  String get captureSaving => 'Išsaugoma…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman nepavyko perskaityti šio puslapio: tekstą jis rodo tik '
      'prisijungus arba paleidus scenarijų, kurio nepavyko paleisti. '
      '[Atidarykite nuorodą](<$url>), kad jį perskaitytumėte.';

  @override
  String get captureFailScheme =>
      'Išsaugoti galima tik http ir https puslapius.';

  @override
  String get captureFailRedirects => 'Puslapis peradresuoja per daug kartų.';

  @override
  String get captureFailTimeout => 'Puslapis neatsakė laiku.';

  @override
  String get captureFailTooLarge => 'Puslapis didesnis nei 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Tai ne tinklalapis: failas, PDF ar paveikslėlis.';

  @override
  String captureFailStatus(String code) => 'Svetainė atsakė klaida ($code).';

  @override
  String get captureFailNetwork =>
      'Puslapio pasiekti nepavyko: patikrinkite ryšį.';

  @override
  String get captureDropHint => 'Paleiskite, kad išsaugotumėte šį puslapį';

  @override
  String get captureDropDetail => 'Su juo atsidarys išsaugojimo langas.';

  @override
  String get captureSaveToNiman => 'Išsaugoti Niman';

  @override
  String get captureBackgroundHint =>
      'Grįšite į naršyklę; pranešimas praneš, kai pastaba bus paruošta.';

  @override
  String get captureAppendToNote => 'Pridėti prie pastabos';

  @override
  String get captureAppend => 'Pridėti';

  @override
  String captureReadingHost(String host) => 'Skaitoma $host…';

  @override
  String captureSavedTitle(String title) => 'Išsaugota: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · žodžių: $words · paveikslėlių: $images';

  @override
  String get captureSavedUnreadable => 'Išsaugota be straipsnio';

  @override
  String captureUnreadableBody(String host) =>
      '$host nepavyko perskaityti: išsaugoti pavadinimas, aprašymas ir nuoroda';

  @override
  String captureQuoteAdded(String note) => 'Citata pridėta prie $note';

  @override
  String captureQuoteFrom(String title) => 'iš „$title“';

  @override
  String captureFailedTitle(String host) => 'Nepavyko išsaugoti $host';

  @override
  String get captureShowFolder => 'Rodyti aplanką';

  @override
  String get captureOpen => 'Atidaryti';

  @override
  String get captureQuote => 'Citata';

  @override
  String captureNewNoteIn(String folder) => 'Nauja pastaba aplanke $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Atsisiųsti paveikslėlius į $folder/';

  @override
  String get highlightAction => 'Paryškinti';

  @override
  String get highlightMark => 'Paryškinimas';
  @override
  String get gatherHighlightsAction => 'Surinkti paryškinimus';
  @override
  String get gatherHighlightsEmpty =>
      'Dar nieko neparyškinta ir nepakomentuota.';
  @override
  String get gatherHighlightsKeep => 'Išsaugoti anotacijų užrašuose';
  @override
  String get gatherHighlightsKept => 'Išsaugota anotacijų užrašuose.';
  @override
  String get gatherHighlightsHeading => 'Paryškinimai';

  @override
  String get highlightRemove => 'Pašalinti paryškinimą';

  @override
  String get highlightFailed => 'Nepavyko išsaugoti paryškinimo';

  @override
  String get highlightYellow => 'Geltona';

  @override
  String get highlightGreen => 'Žalia';

  @override
  String get highlightBlue => 'Mėlyna';

  @override
  String get highlightPink => 'Rožinė';

  @override
  String get selectionListen => 'Klausyti';

  @override
  String get highlightInYellow => 'Paryškinti geltonai';

  @override
  String get highlightInGreen => 'Paryškinti žaliai';

  @override
  String get highlightInBlue => 'Paryškinti mėlynai';

  @override
  String get highlightInPink => 'Paryškinti rožine';

  @override
  String get otherApps => 'Kitos programos';

  @override
  String otherAppsCount(int count) => 'Vertėjai, asistentai, paieška · $count';

  @override
  String get otherAppsPinned => 'Prisegtos';

  @override
  String get otherAppsAll => 'Visos';

  @override
  String get otherAppsPinHint =>
      'Smeigtukas perkelia programą į pirmą lapą, virš „Kitos programos“.';

  @override
  String otherAppsFailed(String app) => '$app negalėjo priimti teksto';

  @override
  String get otherAppsBack => 'Atgal į Daugiau';

  @override
  String get highlightCopy => 'Kopijuoti';

  @override
  String get pasteAsMarkdown => 'Įklijuoti kaip Markdown';

  @override
  String get pastedAsTable => 'Įklijuota kaip lentelė';

  @override
  String get pastedAsLink => 'Įklijuota kaip nuoroda';

  @override
  String get pasteAsText => 'Įklijuoti kaip tekstą';

  @override
  String attachFailed(String name) => 'Nepavyko pridėti $name';

  @override
  String get pastedAsMarkdown => 'Įklijuota kaip Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Įklijuota kaip Markdown · su nuoroda į $host';

  @override
  String get settingsAreaNavigation => 'Naršymas';

  @override
  String get navigationIntro =>
      'Nutempkite vietą ten, kur norite; paslėpta lieka komandų paletėje. '
      'Kompiuteryje kairysis stulpelis rodo visas, išskyrus paslėptas, šia '
      'tvarka.';

  @override
  String get navigationScopeLibrary => 'Ši biblioteka';

  @override
  String get navigationScopeDevice => 'Tik šiame įrenginyje';

  @override
  String get tabMore => 'Daugiau';
  @override
  String get navigationPhoneBar => 'Telefono juosta';
  @override
  String get navigationSectionBar => 'Juostoje';
  @override
  String get navigationSectionMore => 'Skiltyje „Daugiau“';
  @override
  String get navigationSectionHidden => 'Paslėptos';
  @override
  String get navigationNothingHidden => 'Nieko nepaslėpta';
  @override
  String get navigationMoveToBar => 'Perkelti į juostą';
  @override
  String get navigationMoveUnderMore => 'Perkelti į „Daugiau“';
  @override
  String get navigationBarFull =>
      'Juostoje telpa keturios vietos: pirmiausia vieną išimkite';
  @override
  String get navigationLastInBar => 'Viena vieta visada lieka juostoje';
  @override
  String navigationNotInBar(String place) => '$place negali būti juostoje';
  @override
  String backToPlace(String place) => 'atgal į $place';
  @override
  String get morePlaces => 'Vietos';
  @override
  String get moreImportConvert => 'Importuoti ir konvertuoti';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konfliktas' : '$count konfliktai';
  @override
  String get navigationAlwaysShown => 'Visada rodoma';
  @override
  String get featuresTitle => 'Funkcijos';
  @override
  String get featureOffInFeatures => 'Išjungta skiltyje Funkcijos';
  @override
  String get featureOffInLibrary => 'Išjungta šioje bibliotekoje';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Išjungta šioje bibliotekoje: $feature';
  @override
  String get featureNameSearch => 'Paieška';
  @override
  String get featureNameQuickNote => 'Greita pastaba';
  @override
  String get featureNameTemplates => 'Šablonai';
  @override
  String get featureNameCapture => 'Tinklalapių išsaugojimas';
  @override
  String get featureNameTodo => 'Užduotys ir priminimai';
  @override
  String get featureNameJournal => 'Dienoraštis';
  @override
  String get featureNameCalendar => 'Kalendorius';
  @override
  String get featureNameLists => 'Sąrašai';
  @override
  String get featureNameShopping => 'Pirkinių sąrašai';
  @override
  String get featureNameAudio => 'Balso pastabos';
  @override
  String get featureNameTranscription => 'Transkripcija';
  @override
  String get featureNameSlides => 'Pateiktys';
  @override
  String get featureNameFlashcards => 'Kortelės ir mokymasis';
  @override
  String get featureNameReaders => 'PDF, EPUB ir komiksų skaitytuvai';
  @override
  String get featureNameAnnotations => 'Anotacijos';
  @override
  String get featureNameOcr => 'Teksto atpažinimas';
  @override
  String get featureNameHome => 'Pradžia';
  @override
  String get featureNameWidgets => 'Pradinio ekrano valdikliai';
  @override
  String get featuresDescription =>
      'Ką naudoja ši biblioteka. Išjungus niekas neištrinama iš jūsų failų.';
  @override
  String get featuresPresetLabel => 'Išankstinis rinkinys';
  @override
  String get featurePresetEverything => 'Viskas';
  @override
  String get featurePresetWriting => 'Rašymas';
  @override
  String get featurePresetNotesOnly => 'Tik užrašai';
  @override
  String get featurePresetTasks => 'Užduotys ir dienoraštis';
  @override
  String get featurePresetCustom => 'Pasirinktinis';
  @override
  String get featurePresetEverythingHint => 'visa programėlė';
  @override
  String get featurePresetWritingHint =>
      'užrašai, paieška, šablonai, skaitytuvai';
  @override
  String get featurePresetNotesOnlyHint => 'užrašai, paieška, nuorodos';
  @override
  String get featurePresetTasksHint =>
      'užduotys, dienoraštis, kalendorius, Pradžia';
  @override
  String get featuresSectionFinding => 'Paieška ir rašymas';
  @override
  String get featuresSectionPlanning => 'Planavimas';
  @override
  String get featuresSectionKinds => 'Užrašų rūšys';
  @override
  String get featuresSectionReading => 'Skaitymas';
  @override
  String get featuresSectionAround => 'Aplink programėlę';
  @override
  String featureNeeds(String feature) => 'Reikia: $feature';
  @override
  String get featureAboutSearch => 'Randa žodžius visuose užrašuose';
  @override
  String get featureAboutQuickNote => 'Vienas užrašas visada po ranka';
  @override
  String get featureAboutTemplates =>
      'Nauji užrašai, kurie iškart būna užpildyti';
  @override
  String get featureAboutCapture =>
      'Išsaugo tinklalapius ir citatas kaip užrašus';
  @override
  String get featureAboutTodo => 'Darbai faile todo.txt, su priminimais';
  @override
  String get featureAboutJournal => 'Vienas užrašas per dieną';
  @override
  String get featureAboutCalendar =>
      'Įvykiai faile calendar.txt, su priminimais';
  @override
  String get featureAboutLists =>
      'Užrašai su punktais, kuriuos galima pažymėti';
  @override
  String get featureAboutShopping => 'Ką pirkti ir kiek';
  @override
  String get featureAboutAudio => 'Balso įrašai užraše';
  @override
  String get featureAboutTranscription => 'Paverčia balso įrašus tekstu';
  @override
  String get featureAboutSlides => 'Užrašai, rodomi kaip pateiktis';
  @override
  String get featureAboutFlashcards =>
      'Kortelės su klausimu ir atsakymu, kad išmoktumėte mintinai';
  @override
  String get featureAboutKanban =>
      'Kortelės, kurios darbui judant pereina iš stulpelio į stulpelį';
  @override
  String get featureAboutReaders =>
      'Atidaro PDF, knygas ir komiksus programoje „Niman“';
  @override
  String get featureAboutAnnotations =>
      'Paryškinimai ir komentarai prie to, ką skaitote';
  @override
  String get featureAboutCatalogs =>
      'Randa ir atsisiunčia knygas iš internetinių katalogų';
  @override
  String get featureAboutOcr =>
      'Perskaito tekstą paveikslėliuose ir nuskaitytuose puslapiuose';
  @override
  String get featureAboutHome =>
      'Pradžios puslapis su jūsų pasirinktomis plytelėmis';
  @override
  String get featureAboutWidgets =>
      'Jūsų užduotys ir užrašai telefono pradiniame ekrane';
  @override
  String get featureOffSearch => 'Išjungta: nėra paieškos ekrano ir komandų';
  @override
  String get featureOffQuickNote =>
      'Išjungta: bendrinamas tekstas keliauja į: Importuoti';
  @override
  String get featureOffTemplates =>
      'Išjungta: nauji užrašai ir dienoraščio įrašai prasideda numatytuoju '
      'turiniu';
  @override
  String get featureOffCapture =>
      'Išjungta: puslapių neišsaugoma; nuorodos lieka paprastos nuorodos';
  @override
  String get featureOffTodo =>
      'Išjungta: todo.txt lieka paprastas failas; priminimų nėra';
  @override
  String get featureOffJournal => 'Išjungta: įrašai lieka paprasti užrašai';
  @override
  String get featureOffCalendar =>
      'Išjungta: calendar.txt lieka paprastas failas; priminimų apie įvykius '
      'nėra';
  @override
  String get featureOffKind => 'Išjungta: jie atsidaro kaip paprasti užrašai';
  @override
  String get featureOffTranscription =>
      'Išjungta: nėra perrašymo veiksmo; garso užrašus vis dar galima įrašyti '
      'ir groti';
  @override
  String get featureOffReaders =>
      'Išjungta: jie atsidaro sistemos programėlėje';
  @override
  String get featureOffAnnotations =>
      'Išjungta: nėra paryškinimų ir žymų; jau padaryti užrašai lieka';
  @override
  String get featureOffOcr =>
      'Išjungta: nėra skenavimo; jau perskaitytas tekstas lieka';
  @override
  String get featureOffHome => 'Išjungta: nėra Pradžia ekrano ir plytelių';
  @override
  String get featureOffWidgets => 'Išjungta: valdikliai rodo, kad tai išjungta';
  @override
  String get featuresIntroTitle => 'Pasirinkite, ką naudoja ši biblioteka';
  @override
  String get featuresIntroBody =>
      'Dabar Niman leidžia pasirinkti, ką naudoja ši biblioteka. Viskas '
      'įjungta; išjunkite tai, ko nereikia. Vėliau tai galite pakeisti '
      'skiltyje: Nustatymai → Funkcijos.';
  @override
  String get featuresIntroDone => 'Baigta';
  @override
  String get featuresCreatedTitle => 'Kam skirta ši biblioteka?';
  @override
  String get featuresCreatedBody =>
      'Pasirinkite pradžią. Ji nustato tik žemiau esančius jungiklius; bet '
      'kurį jų galite perjungti, dabar arba vėliau skiltyje: Nustatymai → '
      'Funkcijos.';
  @override
  String get featuresShowIntroTitle => 'Rodyti šią įžangą dar kartą';
  @override
  String get featuresShowIntroBody =>
      'Kortelė, aiškinanti šį ekraną. Ji nekeičia jokio jungiklio.';
  @override
  String get featuresShowIntroAction => 'Rodyti';
  @override
  String featuresRemindersCancelled(int count) => 'Atšaukti priminimai: $count';
  @override
  String get navigationStart => 'Atsidaro skiltyje';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden paslėpta: programa atsidaro skiltyje $start.';

  @override
  String get newSlidesTitle => 'Nauja pateiktis';

  @override
  String get newSlidesDefault => 'Mano pateiktis';

  @override
  String get showSlidesTooltip => 'Rodyti skaidres';

  @override
  String get slidesPresent => 'Pristatyti';

  @override
  String get slidesPresenterView => 'Pranešėjo rodinys';

  @override
  String get slidesMarkdownPreview => 'Markdown peržiūra';

  @override
  String get slidesExportPdf => 'Eksportuoti skaidres kaip PDF';

  @override
  String get slidesSpeakerNotes => 'Pranešėjo pastabos';

  @override
  String get slidesOverview => 'Apžvalga';

  @override
  String get slidesNotes => 'Pastabos';

  @override
  String get slidesExit => 'Išeiti';

  @override
  String get slidesPrevious => 'Ankstesnė';

  @override
  String get slidesNext => 'Kita';

  @override
  String get slidesNow => 'Dabar';

  @override
  String get slidesElapsed => 'Praėjo';

  @override
  String get slidesSlideOnly => 'Tik skaidrė';

  @override
  String get slidesPause => 'Pristabdyti';

  @override
  String get slidesRestart => 'Pradėti iš naujo';

  @override
  String get slidesSwipeToExit => 'Perbraukite žemyn, kad išeitumėte';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Reikia atvertos pateikties';

  @override
  String get slidesTemplateSecond => 'Antra skaidrė';

  @override
  String get slidesTemplatePoint => 'Punktas';

  @override
  String get slidesTemplateNote => 'ką čia pasakyti — matote tik jūs.';

  @override
  String get tabHome => 'Pradžia';

  @override
  String get homeTileActions => 'Veiksmai';

  @override
  String get homeTileJournalToday => 'Šiandienos dienoraštis';

  @override
  String get homeTileTasksDue => 'Artėjančios užduotys';

  @override
  String get homeTileRecent => 'Neseniai keisti';
  @override
  String get homeTileContinueReading => 'Tęsti skaitymą';

  @override
  String get homeTilePinned => 'Prisegti';

  @override
  String get homeTileJournalCalendar => 'Dienoraščio kalendorius';

  @override
  String get homeTileTopTags => 'Dažniausios žymos';

  @override
  String get homeTileRandomNote => 'Atsitiktinis užrašas';

  @override
  String get homeTileSearch => 'Išsaugota paieška';

  @override
  String get homeJournalEmpty => 'Šiandien dar nieko neparašyta.';

  @override
  String get homeJournalWrite => 'Rašyti šiandienos įrašą';

  @override
  String get homeTasksEmpty => 'Atvirų užduočių nėra.';
  @override
  String get homeTileEventsToday => 'Šiandienos įvykiai';
  @override
  String get homeEventsEmpty => 'Šiandien įvykių nėra';

  @override
  String get homeNotesEmpty => 'Užrašų dar nėra.';
  @override
  String get homeReadingEmpty =>
      'Dar nepradėta nė viena knyga, komiksas ar PDF.';

  @override
  String get homePinnedEmpty => 'Prisekite užrašą ir jis bus rodomas čia.';

  @override
  String get homeTagsEmpty => 'Žymų dar nėra.';

  @override
  String get homeSearchEmpty => 'Nieko nerasta.';

  @override
  String get homeSearchNoQuery => 'Užklausos dar nėra.';

  @override
  String get homeRandomAnother => 'Kitas';

  @override
  String get homeEdit => 'Redaguoti pradžią';

  @override
  String get homeEditDone => 'Atlikta';

  @override
  String get homeReset => 'Atstatyti';

  @override
  String get homeResetTitle => 'Atstatyti pradžią?';

  @override
  String get homeResetBody => 'Visos plytelės grįžta į numatytąją pradžią.';

  @override
  String get homeUseLibraryTitle => 'Naudoti bibliotekos pradžią?';

  @override
  String get homeUseLibraryBody =>
      'Šio įrenginio pradžia atmetama, ir čia vėl rodoma bibliotekos pradžia.';

  @override
  String get homeUseLibraryConfirm => 'Atmesti';

  @override
  String get homeAddTiles => 'Pridėti plyteles';

  @override
  String get homeHiddenTiles => 'Paslėptos';

  @override
  String get homeTileOnHome => 'Pradžioje';

  @override
  String get homeTileHide => 'Slėpti';

  @override
  String get homeTileShow => 'Rodyti';

  @override
  String get homeTileMove => 'Perkelti ir keisti dydį';

  @override
  String get homeMoveLeft => 'Perkelti kairėn';

  @override
  String get homeMoveRight => 'Perkelti dešinėn';

  @override
  String get homeMoveUp => 'Perkelti aukštyn';

  @override
  String get homeMoveDown => 'Perkelti žemyn';

  @override
  String get homeWider => 'Platesnis';

  @override
  String get homeNarrower => 'Siauresnis';

  @override
  String get homeTaller => 'Aukštesnis';

  @override
  String get homeShorter => 'Žemesnis';

  @override
  String get homeTileSettings => 'Plytelės nustatymai';

  @override
  String get homeSearchName => 'Pavadinimas';

  @override
  String get homeSearchQuery => 'Užklausa';

  @override
  String get homeSearchQueryHint => 'Žodžiai arba raktas = reikšmė';

  @override
  String get homeGridHint =>
      'Vilkite plytelę, kad ją perkeltumėte, o jos kampą – kad pakeistumėte '
      'dydį.';

  @override
  String get homeColumnHint =>
      'Palaikykite plytelę nuspaudę ir vilkite, kad ją perkeltumėte. '
      'Vilkite jos kampą, kad pakeistumėte dydį.';

  @override
  String get homeActionAdd => 'Pridėti veiksmą';

  @override
  String get homeActionAsk => 'Klausti';

  @override
  String get homeActionAskHint => 'Klausiama paspaudus mygtuką';

  @override
  String get homeActionCaptureFolder => 'Išsaugojimų aplankas';

  @override
  String get homeActionDefaultFolder => 'Kur kuriamos naujos pastabos';

  @override
  String get homeActionContext => 'Kontekstas';

  @override
  String get homeActionEdit => 'Redaguoti veiksmą';

  @override
  String get homeActionFieldAdd => 'Pridėti lauką';

  @override
  String get homeActionFieldKey => 'Frontmatter raktas';

  @override
  String get homeActionFields => 'Laukai';

  @override
  String get homeActionFixed => 'Fiksuota';

  @override
  String get homeActionFixedHint => 'Tekstas arba {{date}}';

  @override
  String get homeActionFolder => 'Aplankas';

  @override
  String get homeActionIcon => 'Piktograma';

  @override
  String get homeActionKind => 'Daro';

  @override
  String get homeActionKindOpenNote => 'Atidaryti užrašą';

  @override
  String get homeActionLabel => 'Užrašas';

  @override
  String get homeActionNoNote => 'Užrašas nepasirinktas';

  @override
  String get homeActionNote => 'Užrašas';

  @override
  String get homeActionNoTemplate => 'Nėra: tuščias užrašas';

  @override
  String get homeActionNoteName => 'Pavadinimas';

  @override
  String get homeActionOpenAfter => 'Atidaryti sukūrus';

  @override
  String get homeActionProject => 'Projektas';

  @override
  String get homeActionTemplate => 'Šablonas';

  @override
  String homeActionMissing(String path) => '$path nebėra bibliotekoje';

  @override
  String get flashcardsName => 'Kortelės';
  @override
  String get newFlashcardsTitle => 'Naujos kortelės';
  @override
  String get newFlashcardsDefault => 'Mano kortelės';
  @override
  String get showFlashcardsTooltip => 'Rodyti korteles';
  @override
  String get flashcardsNoCategory => 'Be kategorijos';
  @override
  String flashcardsDueCount(int count) => 'Kartoti: $count';
  @override
  String flashcardsNewCount(int count) => 'Naujos: $count';
  @override
  String flashcardsCardCount(int count) => 'Kortelių: $count';
  @override
  String flashcardsStudyCount(int count) => 'Mokytis: $count';
  @override
  String flashcardsStudyCards(int count) => 'Mokytis kortelių: $count';
  @override
  String get flashcardsStudyDeck => 'Mokytis šią kaladę';
  @override
  String get flashcardsAddCard => 'Pridėti kortelę';
  @override
  String get flashcardsQuestion => 'Klausimas';
  @override
  String get flashcardsAnswer => 'Atsakymas';
  @override
  String get flashcardsNextColumn => 'Kita';
  @override
  String get flashcardsDue => 'Kartoti';
  @override
  String get flashcardsNew => 'Nauja';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'po 1 dienos' : 'po $count d.';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'po 1 mėnesio' : 'po $count mėn.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'po 1 metų' : 'po $count m.';
  @override
  String get flashcardsRepeated => 'Pasikartoja';
  @override
  String get flashcardsRepeatedTip =>
      'Šis klausimas kaladėje pasitaiko ne vieną kartą';
  @override
  String get flashcardsEmpty => 'Kortelių dar nėra';
  @override
  String get flashcardsEditCard => 'Redaguoti kortelę';
  @override
  String get highlightCardsAction => 'Sukurti kortelę';
  @override
  String get highlightCardsCommand =>
      'Sukurti korteles iš šios knygos paryškinimų…';
  @override
  String get highlightCardsTitle => 'Kortelės iš paryškinimų';
  @override
  String get highlightCardsCategory => 'Kaladės kategorija';
  @override
  String get highlightCardsExisting => 'Esama kaladė…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Sukurta kortelių: $made · jau buvo: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ši pastaba nėra kortelių kaladė';
  @override
  String get highlightCardsNone => 'Nėra paryškinimų kortelėms';
  @override
  String get flashcardsSuspend => 'Sustabdyti kortelę';
  @override
  String get flashcardsResume => 'Atnaujinti kortelę';
  @override
  String get flashcardsBury => 'Atidėti iki rytoj';
  @override
  String get flashcardsSuspended => 'Sustabdyta';
  @override
  String get flashcardsBuried => 'Atidėta';
  @override
  String get flashcardsLeech => 'Sunki';
  @override
  String get flashcardsSentence => 'Sakinys';
  @override
  String get flashcardsEditNote =>
      'Pažanga išlieka, kol klausimas nesikeičia. Niman perrašo šią '
      'kortelę užrašuose.';
  @override
  String flashcardsKindRows(int count) => 'Lentelės eilučių: $count';
  @override
  String flashcardsKindLines(int count) => 'Eilučių „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Tarpų: $count';
  @override
  String get flashcardsEditMarkdown => 'Redaguoti kaip Markdown';
  @override
  String get flashcardsColumnsTitle => 'Klausimo ir atsakymo stulpeliai';
  @override
  String get flashcardsQuestionColumn => 'Klausimo stulpelis';
  @override
  String get flashcardsAnswerColumn => 'Atsakymo stulpelis';
  @override
  String get flashcardsColumnsNone =>
      'Nė viena šio užrašo lentelė neturi daugiau nei dviejų stulpelių.';
  @override
  String get flashcardsResetAction => 'Atstatyti šios kaladės kartojimą';
  @override
  String get flashcardsResetTitle => 'Atstatyti kartojimą?';
  @override
  String get flashcardsResetBody =>
      'Kiekviena kaladės kortelė vėl taps nauja. Užrašas nesikeičia.';
  @override
  String get flashcardsResetConfirm => 'Atstatyti';
  @override
  String get commandNeedFlashcardNote => 'Reikia atidaryto kortelių užrašo';

  @override
  String get flashcardsCardsLabel => 'Kortelės';
  @override
  String get flashcardsShowAnswer => 'Rodyti atsakymą';
  @override
  String get flashcardsGradeAgain => 'Dar kartą';
  @override
  String get flashcardsGradeHard => 'Sunku';
  @override
  String get flashcardsGradeGood => 'Gerai';
  @override
  String get flashcardsGradeEasy => 'Lengva';
  @override
  String get flashcardsToday => 'šiandien';
  @override
  String get flashcardsTomorrow => 'rytoj';
  @override
  String flashcardsReviewTitle(String deck) => 'Mokymasis · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Dar kartą: $count';
  @override
  String get flashcardsDoneToday => 'Šiandienai baigta';
  @override
  String flashcardsReviewedCount(int count) => 'Pakartota: $count';
  @override
  String flashcardsMinutes(int count) => '$count min.';
  @override
  String flashcardsNextOn(String when) => 'Kitos: $when';
  @override
  String get flashcardsNothingScheduled => 'Nėra suplanuotų kortelių';
  @override
  String get flashcardsNextDeck => 'Kita kaladė';
  @override
  String get flashcardsBackToDeck => 'Atgal į kaladę';
  @override
  String get flashcardsEndReview => 'Baigti kartojimą';
  @override
  String get tabStudy => 'Mokymasis';
  @override
  String get studyEmpty => 'Kaladžių dar nėra';
  @override
  String get studyEmptyHint =>
      'Užrašas su type: flashcard yra kortelių kaladė.';
  @override
  String get studyStatsTitle => 'Statistika';
  @override
  String get studyStatsForecast => 'Kartoti per artimiausias 14 dienų';
  @override
  String get studyStatsReviewed =>
      'Kortelės, paskutinį kartą kartotos per pastarąsias 14 dienų';
  @override
  String studyStatsRetention(int percent) => 'Įsiminta: $percent%';
  @override
  String studyStatsStreak(int days) => 'Serija dienomis: $days';
  @override
  String get studyStatsToday => 'Šiandien';
  @override
  String get statisticsWeek => 'Savaitė';
  @override
  String get statisticsMonth => 'Mėnuo';
  @override
  String get statisticsYear => 'Metai';
  @override
  String get statisticsTasks => 'Atliktos užduotys';
  @override
  String get statisticsJournal => 'Dienoraščio dienos';
  @override
  String get statisticsBooks => 'Perskaitytos knygos';
  @override
  String get statisticsReading => 'Skaitymo laikas';
  @override
  String get statisticsStudy => 'Mokymosi laikas';
  @override
  String get statisticsCards => 'Pakartotos kortelės';
  @override
  String get statisticsWords => 'Parašyti žodžiai';
  @override
  String get statisticsNotes => 'Sukurtos pastabos';
  @override
  String statisticsSince(String date) => 'nuo $date';
  @override
  String statisticsHours(int hours) => '$hours val.';
  @override
  String get statisticsFromFiles =>
      'Užduotys, dienoraščio dienos ir perskaitytos knygos '
      'skaičiuojamos iš jūsų failų, kiek toli jie siekia.';
  @override
  String get statisticsFromRecord =>
      'Kiti skaičiai skaičiuojami nuo dienos, kai buvo įjungtas '
      'registravimas.';
  @override
  String get statisticsNothing => 'Šią dieną nieko';
  @override
  String statisticsActiveDays(int days) => 'Aktyvių dienų: $days';
  @override
  String get statisticsLess => 'Mažiau';
  @override
  String get statisticsMore => 'Daugiau';
  @override
  String get statisticsRecorded => 'Kas registruojama';
  @override
  String get statisticsAskTitle =>
      'Registruoti jūsų veiklą šioje bibliotekoje?';
  @override
  String get statisticsAskBody =>
      'Niman jau skaičiuoja užduotis, dienoraščio dienas ir '
      'perskaitytas knygas iš jūsų failų. Tai galima skaičiuoti tik '
      'nuo dabar:';
  @override
  String get statisticsReadingHint =>
      'Minutės per dieną, knygose, PDF ir komiksuose';
  @override
  String get statisticsStudyHint => 'Minutės ir kortelės per dieną';
  @override
  String get statisticsWordsHint =>
      'Parašyti žodžiai ir sukurtos pastabos per dieną, visose '
      'pastabose';
  @override
  String get statisticsAskPrivacy =>
      'Saugomos tik dienos sumos, bibliotekos aplanke: jokių '
      'pavadinimų, jokio teksto. Jos sinchronizuojamos su biblioteka. '
      'Bendroje bibliotekoje tai visų sumos kartu, be vardų.';
  @override
  String get statisticsRecord => 'Registruoti';
  @override
  String get statisticsPrevious => 'Ankstesnis laikotarpis';
  @override
  String get statisticsNext => 'Kitas laikotarpis';
  @override
  String get homeTileActivity => 'Veikla';
  @override
  String get statisticsThisWeek => 'Ši savaitė';
  @override
  String get studyStatsRecorded =>
      'Kortelės, kartotos per pastarąsias 14 dienų';
  @override
  String get statisticsGoals => 'Tikslai';
  @override
  String get statisticsGoalsHint =>
      'Rodomi puslapyje „Statistika“ ir plytelėje „Veikla“. Be pranešimų';
  @override
  String get statisticsGoalBooks => 'Knygų per metus';
  @override
  String get statisticsGoalMinutes => 'Skaitymo minučių per dieną';
  @override
  String statisticsBooksIn(String year) => 'Knygos $year m.';
  @override
  String get statisticsReadToday => 'Šiandien skaityta';
  @override
  String statisticsOf(String done, String goal) => '$done iš $goal';
  @override
  String get statisticsGoalNeedsReading => 'Reikia įrašyti skaitymo laiką';
  @override
  String get featureAboutStatistics =>
      'Atliktos užduotys, dienoraščio dienos, perskaitytos knygos ir '
      'laikas bei žodžiai, kuriuos leidžiate skaičiuoti';
  @override
  String get featureOffStatistics =>
      'Išjungta: nėra puslapio ir niekas neregistruojama. Tai, kas '
      'užregistruota, lieka';
  @override
  String get settingsWordsStatistics =>
      'veikla, sekimas, skaitymo laikas, žodžiai, privatumas';
  @override
  String get settingsNewCardsPerDay => 'Naujų kortelių per dieną';
  @override
  String get settingsNewCardsPerDayHint => 'Kaladei. 0 nerodo naujų kortelių.';
  @override
  String get settingsSuspendLeeches => 'Sustabdyti sunkias korteles';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Kortelė, kurią pamiršote $lapses kartus, daugiau neberodoma.';
  @override
  String get settingsStudyStartOver => 'Pradėti iš naujo';
  @override
  String get settingsResetAllReviews => 'Atstatyti visus kartojimus';
  @override
  String get resetAllReviewsTitle => 'Atstatyti visus kartojimus?';
  @override
  String get resetAllReviewsBody =>
      'Kiekviena kiekvienos kaladės kortelė vėl taps nauja. Užrašai '
      'nekeičiami.';
  @override
  String get makeFlashcardsTitle => 'Sukurti korteles';
  @override
  String get makeFlashcardsDeck => 'Kaladė';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorijos atskirtos /. Tuščia: Be kategorijos.';
  @override
  String get makeFlashcardsWrites => 'Įrašoma į frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Sukurti kortelių: $count';
  @override
  String get makeFlashcardsNone =>
      'Šiame užraše nėra lentelės, :: eilutės ar paryškinimo kortelėms '
      'sukurti.';
  @override
  String get commandNeedPlainNote => 'Reikia atidaryto užrašo be tipo';
  @override
  String get commandNeedEditorOpen =>
      'Reikalinga redaktoriuje atidaryta pastaba';
  @override
  String get studyNothingToday => 'Šiandien nėra ką mokytis';
  @override
  String get featureNameKanban => 'Kanban lentos';
  @override
  String get newKanbanHere => 'Nauja kanban lenta čia';
  @override
  String get newKanbanTitle => 'Nauja kanban lenta';
  @override
  String get newKanbanDefault => 'Mano lenta';
  @override
  String get featureNameWhiteboards => 'Lentos';
  @override
  String get featureAboutWhiteboards =>
      'Laisvas kortelių ir rodyklių paviršius';
  @override
  String get featureNameProjects => 'Projektai';
  @override
  String get featureAboutProjects =>
      'Romanai ir kiti darbai su savo užrašų rūšimis';
  @override
  String get novelType => 'Romanas';
  @override
  String get novelManuscript => 'Rankraštis';
  @override
  String get novelScenes => 'Scenos';
  @override
  String get novelCharacters => 'Veikėjai';
  @override
  String get novelWorld => 'Pasaulis';
  @override
  String get novelScene => 'Scena';
  @override
  String get novelCharacter => 'Veikėjas';
  @override
  String get novelPlace => 'Vieta';
  @override
  String get novelEvent => 'Įvykis';
  @override
  String get newProjectTitle => 'Naujas projektas';
  @override
  String get projectMakeFolder => 'Paversti šį aplanką projektu';
  @override
  String get projectFolderTaken => 'Čia jau yra kažkas tokiu pavadinimu';
  @override
  String get projectTypeEmpty => 'Tuščias';
  @override
  String get projectTypeEmptyAbout => 'Projekto užrašas ir nieko daugiau';
  @override
  String get projectTypeNovelAbout =>
      'Scenos, veikėjai, vietos, įvykiai ir rankraštis';
  @override
  String get courseType => 'Kursas';
  @override
  String get projectTypeCourseAbout => 'Pamokos, užduotys, temos ir medžiaga';
  @override
  String get researchType => 'Tyrimas';
  @override
  String get projectTypeResearchAbout =>
      'Klausimai, šaltiniai, eksperimentai ir juodraščiai';
  @override
  String get thesisType => 'Baigiamasis darbas';
  @override
  String get projectTypeThesisAbout =>
      'Klausimai, šaltiniai, eksperimentai ir rankraštis';
  @override
  String get softwareType => 'Programinė įranga';
  @override
  String get projectTypeSoftwareAbout =>
      'Sprendimai, versijos, darbai ir problemos';
  @override
  String get softwareBody => 'Ką programa daro, ir kam.';
  @override
  String get softwareDecision => 'Sprendimas';
  @override
  String get softwareDecisions => 'Sprendimai';
  @override
  String get softwareVersions => 'Versijos';
  @override
  String get softwareWork => 'Darbas';
  @override
  String get softwareWorks => 'Darbai';
  @override
  String get softwareProblem => 'Problema';
  @override
  String get softwareProblems => 'Problemos';
  @override
  String get softwareTaken => 'Priimtas';
  @override
  String get softwareWhy => 'Kodėl';
  @override
  String get softwareProposed => 'Pasiūlytas';
  @override
  String get softwareInForce => 'Galioja';
  @override
  String get softwareSuperseded => 'Pasenęs';
  @override
  String get softwareReplaces => 'Pakeičia';
  @override
  String get softwareReleaseDay => 'Išleidimo diena';
  @override
  String get softwarePlanned => 'Planuojama';
  @override
  String get softwareReleased => 'Išleista';
  @override
  String get softwareSeverity => 'Rimtumas';
  @override
  String get softwareSevere => 'Rimta';
  @override
  String get softwareMedium => 'Vidutinė';
  @override
  String get softwareMinor => 'Lengva';
  @override
  String get softwareOpen => 'Atvira';
  @override
  String get softwareSolved => 'Išspręsta';
  @override
  String get softwareRejected => 'Atmestos alternatyvos';
  @override
  String get softwareNews => 'Naujovės';
  @override
  String get softwareRepeat => 'Kaip pakartoti';
  @override
  String get softwareCause => 'Priežastis';
  @override
  String get softwareOpenProblems => 'Atviros problemos';
  @override
  String get softwareDecided => 'Galiojantys sprendimai';
  @override
  String get softwareUnexplained => 'Sprendimai be priežasties';
  @override
  String get researchBody => 'Ką nori išsiaiškinti, ir kodėl.';
  @override
  String get researchQuestions => 'Klausimai';
  @override
  String get researchSource => 'Šaltinis';
  @override
  String get researchSources => 'Šaltiniai';
  @override
  String get researchExperiment => 'Eksperimentas';
  @override
  String get researchExperiments => 'Eksperimentai';
  @override
  String get researchDraft => 'Juodraštis';
  @override
  String get researchDrafts => 'Juodraščiai';
  @override
  String get researchOpen => 'Atviras';
  @override
  String get researchPartly => 'Iš dalies';
  @override
  String get researchSettled => 'Išspręstas';
  @override
  String get researchAnswer => 'Atsakymas iki šiol';
  @override
  String get researchAgainst => 'Prieštarauja';
  @override
  String get researchToRead => 'Skaityti';
  @override
  String get researchRead => 'Perskaitytas';
  @override
  String get researchStart => 'Pradžia';
  @override
  String get researchEnd => 'Pabaiga';
  @override
  String get researchToPrepare => 'Paruošti';
  @override
  String get researchConcluded => 'Baigtas';
  @override
  String get researchResult => 'Rezultatas';
  @override
  String get researchCited => 'Cituoti šaltiniai';
  @override
  String get researchToWrite => 'Parašyti';
  @override
  String get researchWriting => 'Rašomas';
  @override
  String get researchRevising => 'Taisomas';
  @override
  String get researchFinished => 'Užbaigtas';
  @override
  String get researchMethod => 'Metodas';
  @override
  String get researchObservations => 'Stebėjimai';
  @override
  String get researchUnderWay => 'Vykstantys eksperimentai';
  @override
  String get researchOpposing => 'Prieštaraujantys šaltiniai';
  @override
  String get researchUnasked => 'Eksperimentai be klausimo';
  @override
  String get courseBody => 'Apie ką kursas.';
  @override
  String get courseProgress => 'Eiga';
  @override
  String get courseNext => 'Artimiausios užduotys';
  @override
  String get courseReview => 'Pakartoti';
  @override
  String get courseLesson => 'Pamoka';
  @override
  String get courseLessons => 'Pamokos';
  @override
  String get courseAssignment => 'Užduotis';
  @override
  String get courseAssignments => 'Užduotys';
  @override
  String get courseTopic => 'Tema';
  @override
  String get courseTopics => 'Temos';
  @override
  String get courseMaterial => 'Šaltinis';
  @override
  String get courseMaterials => 'Medžiaga';
  @override
  String get courseDue => 'Terminas';
  @override
  String get courseToAttend => 'Laukia';
  @override
  String get courseAttended => 'Išklausyta';
  @override
  String get courseReviewed => 'Pakartota';
  @override
  String get courseDoing => 'Vykdoma';
  @override
  String get courseHandedIn => 'Atiduota';
  @override
  String get courseGrade => 'Pažymys';
  @override
  String get courseUnderstood => 'Suprasta';
  @override
  String get courseNo => 'Ne';
  @override
  String get coursePartly => 'Iš dalies';
  @override
  String get courseYes => 'Taip';
  @override
  String get courseNeeds => 'Pirma reikia';
  @override
  String get projectTypeOwnAbout => 'Iš jūsų šablonų';
  @override
  String get projectWillCreate => 'Bus sukurta';
  @override
  String projectWordsOf(int words, int goal) => '$words iš $goal žodžių';
  @override
  String get projectsEmpty => 'Projektų dar nėra';
  @override
  String get projectsEmptyHint =>
      'Projektas laiko vieno darbo užrašus kartu: romaną su jo scenomis, '
      'veikėjais ir vietomis';
  @override
  String get projectsFolderTitle => 'Projektų aplankas';
  @override
  String get projectsFolderSubtitle => 'Nauji projektai';
  @override
  String sheetNoTemplate(String kind) =>
      'Projekto tipas neturi šablono: „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Šios rūšies užrašo laukų nepavyksta perskaityti iš šablono';
  @override
  String get sheetOpenTemplate => 'Atverti šabloną';
  @override
  String get manuscriptColumns => 'Stulpeliai';
  @override
  String get manuscriptList => 'Sąrašas';
  @override
  String get manuscriptOrder => 'Rikiuoti pagal';
  @override
  String get manuscriptGroup => 'Grupuoti pagal';
  @override
  String get manuscriptNoGroup => 'Be grupių';
  @override
  String get manuscriptChapter => 'Skyrius';
  @override
  String get manuscriptWords => 'Žodžiai';
  @override
  String get manuscriptAddChapter => 'Pridėti skyrių';
  @override
  String get manuscriptChapterHint => 'Skyriaus pavadinimas';
  @override
  String get manuscriptDeleteChapter => 'Ištrinti skyrių';
  @override
  String get manuscriptTakeOut => 'Išimti iš knygos';
  @override
  String get manuscriptNotPlaced => 'Nepriskirti';
  @override
  String get manuscriptNotPlacedAbout =>
      'Projekto užrašai, kurių nemini joks skyrius';
  @override
  String get showManuscriptTooltip => 'Rodyti rankraštį';
  @override
  String get whiteboardFromProject => 'Iš projekto';
  @override
  String get whiteboardOnlyAbsent => 'Tik tai, ko čia nėra';
  @override
  String get whiteboardTurnInto => 'Paversti';
  @override
  String get whiteboardPlainNote => 'Paprasta pastaba';
  @override
  String get whiteboardLayOutScenes => 'Išdėstyti pagal skyrius';
  @override
  String get overviewLast => 'Tęsti nuo čia';
  @override
  String get overviewChecks => 'Reikia sutvarkyti';
  @override
  String get overviewCustomise => 'Tinkinti';
  @override
  String get overviewAddPanel => 'Pridėti skydelį';
  @override
  String get overviewFromNotes => 'Iš projekto užrašų';
  @override
  String get overviewFromScratch => 'Nuo nulio';
  @override
  String get overviewOwnView => 'Savas rodinys';
  @override
  String get overviewOwnText => 'Tekstas';
  @override
  String get overviewPresent => 'Jau yra';
  @override
  String get overviewStandard => 'Grįžti prie standartinės';
  @override
  String get overviewHalf => 'Pusė pločio';
  @override
  String get overviewFull => 'Visas plotis';
  @override
  String get viewEdit => 'Redaguoti rodinį';
  @override
  String get viewInsert => 'Užrašų rodinys';
  @override
  String get viewHow => 'Kaip juos rodyti';
  @override
  String get viewParts => 'Paruoštos dalys';
  @override
  String get viewCounts => 'Kiekiai';
  @override
  String get viewHintTable =>
      'Eilutė kiekvienam užrašui, stulpelis kiekvienai savybei';
  @override
  String get viewHintCards =>
      'Kortelė kiekvienam užrašui, su jo paveikslėliu, jei yra';
  @override
  String get viewHintColumns =>
      'Lenta: į kitą stulpelį perkelta kortelė pakeičia savo užrašą';
  @override
  String get viewHintCounts => 'Kiek užrašų turi kiekvieną reikšmę';
  @override
  String get viewHintProgress => 'Parašyti žodžiai, palyginti su tikslu';
  @override
  String get viewHintProjects => 'Projektai, kurie yra jo dalis';
  @override
  String get viewHintChapters => 'Skyriai su jų žodžiais';
  @override
  String get viewHintTimeline => 'Kas vyksta, ta tvarka, kuria vyksta';
  @override
  String get viewHintChecks => 'Ką dar reikia sutvarkyti';
  @override
  String get viewWhich => 'Kurie užrašai';
  @override
  String get viewWhichHint =>
      'Viena rūšis ar daugiau; nepasirinkus – visų rūšių užrašai';
  @override
  String get viewAddCondition => 'Pridėti sąlygą';
  @override
  String get viewIs => 'yra';
  @override
  String get viewIsNot => 'nėra';
  @override
  String get viewHas => 'užpildyta';
  @override
  String get viewLacks => 'trūksta';
  @override
  String get viewRest => 'Kiti ieškomi žodžiai';
  @override
  String get viewRestHint =>
      'Kaip paieškos laukelyje: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Kur ieškoti';
  @override
  String get viewHere => 'Šis projektas';
  @override
  String get viewEverywhere => 'Visa biblioteka';
  @override
  String get viewSees => 'Ką rodyti iš kiekvieno užrašo';
  @override
  String get viewSeesHint => 'Šia tvarka; vilkite, kad perkeltumėte';
  @override
  String get viewOrder => 'Grupuoti ir rikiuoti';
  @override
  String get viewNoGroup => 'Be grupių';
  @override
  String get viewNoSort => 'Kaip juos randa paieška';
  @override
  String get viewMost => 'Daugiausia';
  @override
  String get viewGroupHint =>
      'Viena antraštė, stulpelis ar kiekis kiekvienai reikšmei';
  @override
  String get viewShowText => 'Rodyti tekstą užraše';
  @override
  String get viewFix => 'Taisyti rengyklėje';
  @override
  String get formatPanelNoView =>
      'Už bibliotekos ribų nėra užrašų, kuriuos būtų galima rodyti';
  @override
  String get viewNoProject => 'Šis užrašas nėra jokiame projekte.';
  @override
  String get projectTypesTitle => 'Projektų tipai';
  @override
  String get projectTypesAbout =>
      'Jau parašyti užrašai neperrašomi: čia pašalinta savybė juose lieka.';
  @override
  String get projectOverview => 'Apžvalga';
  @override
  String get typeOverviewAbout =>
      'Kiekvienas naujas šio tipo projektas prasideda šiais skydeliais. Esami '
      'projektai lieka tokie, kokie yra.';
  @override
  String get typeOverviewNotesOf => 'Su projekto užrašais';
  @override
  String get kindNewAbout =>
      'Užrašų rūšis turi savų savybių, kaip scena turi būseną. Jas pridėsite '
      'vėliau.';
  @override
  String get kindOne => 'Vienas vadinasi';
  @override
  String get kindOneHint => 'Jį kuriančio mygtuko pavadinimas.';
  @override
  String get kindMany => 'Daug vadinasi';
  @override
  String get kindManyHint => 'Jų aplanko ir skydelio pavadinimas.';
  @override
  String get kindInOverview => 'Rodyti apžvalgoje';
  @override
  String get kindInOverviewHint => 'Skydelis naujuose šio tipo projektuose.';
  @override
  String get kindInProjects => 'Ir projektuose, kuriuos jau turite';
  @override
  String get kindInProjectsHint => 'Skydelis dedamas jų apžvalgos gale.';
  @override
  String get fieldNameHint => 'Tai, ką skaitote užrašo lape.';
  @override
  String get fieldTextHint => 'Keli žodžiai, kaip juos parašote.';
  @override
  String get fieldNumberHint => 'Skaičius palyginti ir rikiuoti.';
  @override
  String get fieldDateHint => 'Kalendoriaus diena.';
  @override
  String get fieldStoryDateHint => 'Istorijos diena jos pačios kalendoriuje.';
  @override
  String get fieldBooleanHint => 'Taip arba ne, su žymimuoju langeliu.';
  @override
  String get fieldPictureHint => 'Bibliotekos paveikslėlis, rodomas lape.';
  @override
  String get fieldFileHint => 'Bibliotekos failas, atveriamas iš lapo.';
  @override
  String get fieldChoiceHint =>
      'Būsenai, vaidmeniui, svarbai: visada tos pačios reikšmės, kurias galima '
      'skaičiuoti ir dėti į stulpelius.';
  @override
  String get fieldLinkHint => 'Kitas užrašas, vienu paspaudimu.';
  @override
  String get fieldLinksHint => 'Keli užrašai, kiekvienas vienu paspaudimu.';
  @override
  String get fieldChoicesHint =>
      'Stulpeliai ir skaičiavimai laikosi šios tvarkos.';
  @override
  String get fieldChoiceAdd => 'Pridėti reikšmę';
  @override
  String get fieldListHint => 'Šalia pavadinimo, užrašų sąraše.';
  @override
  String get fieldTimelineHint => 'Savo dienos kortelėje: reikia datos.';
  @override
  String get fieldWhiteboardHint => 'Po pavadinimu, kai užrašas yra lentoje.';
  @override
  String get fieldSheetHint => 'Užrašo lape rodoma visada.';
  @override
  String get fieldExample => 'Kaip tai atrodo užraše';
  @override
  String get fieldWritten => 'Kaip tai įrašyta užraše';
  @override
  String get typeIntro => 'Kas yra projekto tipas?';
  @override
  String get typeIntroOverview =>
      'Skydeliai, su kuriais atsiveria naujas projektas.';
  @override
  String get typeIntroKinds => 'Užrašų rūšys';
  @override
  String get typeIntroKindsHint =>
      'Scenos, veikėjai, vietos: tos, kurių reikia.';
  @override
  String get typeIntroFieldsHint =>
      'Ką apie kiekvieną užsirašote ir kur tai matyti.';
  @override
  String get guideOpen => 'Atverti vadovą';
  @override
  String get projectKindAdd => 'Pridėti užrašo rūšį';
  @override
  String get projectTypeNews => 'Nauja programėlės tipe';
  @override
  String get projectTypeNewsAbout =>
      'Šis tipas yra kopija. Pažymėti dalykai pridedami, ir niekas kitas '
      'nesikeičia.';
  @override
  String get fieldStoryDate => 'istorijos data';
  @override
  String get fieldPicture => 'paveikslėlis';
  @override
  String get fieldFile => 'failas';
  @override
  String get fileFromDevice => 'Iš šio įrenginio…';
  @override
  String get fieldChoice => 'pasirinkimas';
  @override
  String get fieldLink => 'nuoroda į užrašą';
  @override
  String get fieldLinks => 'nuorodos į užrašus';
  @override
  String get fieldChoices => 'Reikšmės, po vieną eilutėje';
  @override
  String get fieldLinkAny => 'Bet kuris užrašas';
  @override
  String get fieldShownIn => 'Taip pat rodoma';
  @override
  String get fieldRenameNotes => 'Pervadinti ją ir užrašuose?';
  @override
  String get projectPartOf => 'Dalis projekto';
  @override
  String get overviewMisplaced => 'Savo paties arba nesamo projekto dalis';
  @override
  String get overviewLoose => 'Užrašai be skyriaus';
  @override
  String get overviewAlone => 'Veikėjai be scenos';
  @override
  String get manuscriptSceneTitles => 'Užrašų pavadinimai';
  @override
  String get manuscriptGone => 'Užrašai, kurių nebėra';
  @override
  String get storyRealCalendar => 'Tikrasis kalendorius';
  @override
  String get storyNewCalendar => 'Naujas kalendorius';
  @override
  String get storyMainCalendar => 'Pagrindinis kalendorius';
  @override
  String get storyMakeMain => 'Padaryti pagrindiniu kalendoriumi';
  @override
  String get storyOtherCalendar =>
      'Būdas skaityti ir rašyti datą: užrašuose lieka pagrindinio kalendoriaus '
      'data.';
  @override
  String get storyMonths => 'Mėnesiai';
  @override
  String get storyAddMonth => 'Pridėti mėnesį';
  @override
  String get storyMonthBroken => 'Trūksta dienų skaičiaus';
  @override
  String get storyDays => 'Dienos';
  @override
  String get storyLeapDays => 'Keliamosios dienos';
  @override
  String get storyLeapEvery => 'Kas kiek metų';
  @override
  String get storyWeek => 'Savaitės dienos';
  @override
  String get storyEra => 'Po metų';
  @override
  String get storyEraBefore => 'Prieš pirmuosius metus';
  @override
  String get storyFirstDay => 'Pirmoji jo diena yra';
  @override
  String get storySharedDay => 'Nurodyti bendrą dieną';
  @override
  String get storySameDays => 'Tos pačios dienos abiejuose';
  @override
  String get storyTime => 'Laikas';
  @override
  String get storyOutside => 'Datos, kurių kalendoriuje nėra';
  @override
  String get storyDatesMoved => 'Šios datos reikštų kitą dieną';
  @override
  String get storyDatesLeave => 'Palikti datas';
  @override
  String get storyDatesMove => 'Perkelti datas';
  @override
  String get timelineTitle => 'Laiko juosta';
  @override
  String get timelineChronology => 'Chronologija';
  @override
  String get timelinePlot => 'Siužetas';
  @override
  String get timelineCompact => 'Glaustai';
  @override
  String get timelineToScale => 'Masteliu';
  @override
  String get timelineOutOfOrder => 'Papasakota ne iš eilės';
  @override
  String get timelineNoDate => 'Be datos';
  @override
  String get timelineAbout =>
      'Suteikite užrašui datą ir jis bus čia, ta tvarka, kuria viskas vyksta.';
  @override
  String get timelineChanged =>
      'Neatlikta: užrašas pasikeitė. Bandykite dar kartą.';
  @override
  String get timelineBoth => 'Chronologija ir siužetas';
  @override
  String get timelinePresent => 'Dalyvauja';
  @override
  String get timelineTwice => 'Dviejose scenose vienu metu';
  @override
  String get timelineSetTime => 'Nurodyti laiką';
  @override
  String get timelineRows => 'Eilutės…';
  @override
  String get timelineAllRows => 'Visos';
  @override
  String get novelUntil => 'Iki';
  @override
  String get novelWhen => 'Kada';
  @override
  String get novelPov => 'Požiūrio taškas';
  @override
  String get novelStatus => 'Būsena';
  @override
  String get novelPortrait => 'Portretas';
  @override
  String get novelRole => 'Vaidmuo';
  @override
  String get novelAge => 'Amžius';
  @override
  String get novelBorn => 'Gimimas';
  @override
  String get novelHome => 'Gyvena';
  @override
  String get novelWants => 'Nori';
  @override
  String get novelFears => 'Bijo';
  @override
  String get novelTies => 'Ryšiai';
  @override
  String get novelPicture => 'Paveikslėlis';
  @override
  String get novelIdea => 'Idėja';
  @override
  String get novelDraft => 'Juodraštis';
  @override
  String get novelRevision => 'Taisymas';
  @override
  String get novelDone => 'Baigta';
  @override
  String get novelProtagonist => 'Pagrindinis veikėjas';
  @override
  String get novelAlly => 'Sąjungininkas';
  @override
  String get novelAntagonist => 'Priešininkas';
  @override
  String get novelSpeaks => 'Kalbėjimo būdas';
  @override
  String get novelChanges => 'Kas keičiasi';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” po savimi reikia nuostatų, pavyzdžiui, label: Vardas';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'nežinoma lauko rūšis „$name”; rūšys yra: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'nežinoma nuostata „$name”; laukas turi: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: reikia sąrašo, pavyzdžiui, [a, b]';
  @override
  String get newWhiteboardHere => 'Nauja lenta čia';
  @override
  String get newWhiteboardTitle => 'Nauja lenta';
  @override
  String get newWhiteboardDefault => 'Mano lenta';
  @override
  String get whiteboardChangedSize => 'Pakeistas dydis';
  @override
  String get whiteboardChangedText => 'Pakeistas tekstas';
  @override
  String get whiteboardChangedColor => 'Pakeista spalva';
  @override
  String get whiteboardChangedName => 'Pervadinta';
  @override
  String get whiteboardChangedFile => 'Kitas failas';
  @override
  String get whiteboardChangedPart => 'Kita failo dalis';
  @override
  String get whiteboardChangedAddress => 'Kitas adresas';
  @override
  String get whiteboardChangedBackground => 'Pakeistas fonas';
  @override
  String get whiteboardChangedKind => 'Kitos rūšies kortelė';
  @override
  String get whiteboardChangedOther => 'Pakeista kita informacija';
  @override
  String get whiteboardChangedLabel => 'Pakeista etiketė';
  @override
  String get whiteboardChangedCards => 'Tarp kitų kortelių';
  @override
  String get whiteboardChangedEnds => 'Pakeistos kraštinės arba galai';
  @override
  String get whiteboardEmpty => 'Ši lenta tuščia.';
  @override
  String get whiteboardUnreadable => 'Šios lentos nepavyko perskaityti.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: tekstas pakeistas dviejose vietose. Išsaugoti abu, vienas '
      'šalia kito.';
  @override
  String get whiteboardChangedOnDisk =>
      'Kita programa pakeitė šią lentą. Ta versija išsaugota istorijoje.';
  @override
  String get whiteboardSaveFailed =>
      'Lentos nepavyko išsaugoti. Niman bandys dar kartą.';
  @override
  String get whiteboardGone =>
      'Šios lentos diske nebėra. Jos turinys lieka čia.';
  @override
  String get whiteboardSaveAgain => 'Išsaugoti dar kartą';
  @override
  String get whiteboardAddText => 'Pridėti teksto kortelę';
  @override
  String get whiteboardFit => 'Talpinti į ekraną';
  @override
  String get whiteboardCards => 'Kortelės';
  @override
  String get whiteboardArrows => 'Rodyklės';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kortelė vėl yra tekstas; pastaba lieka bibliotekoje.';
  @override
  String get whiteboardIdTwice =>
      'Nepakeista: kita kortelė ar rodyklė faile turi tą patį id.';
  @override
  String get whiteboardOutsideGroups => 'Už grupių ribų';
  @override
  String get whiteboardNoteMissing => 'Pastaba nerasta';
  @override
  String get whiteboardLookFor => 'Ieškoti jos';
  @override
  String whiteboardInGroup(String group) => 'Grupėje: $group';
  @override
  String whiteboardArrowTo(String names) => 'Rodyklė į: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Rodyklė iš: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Dvikryptė rodyklė: $names';
  @override
  String whiteboardArrowLine(String names) => 'Linija į: $names';
  @override
  String get whiteboardConnectCard => 'Sujungti su kita kortele';
  @override
  String get whiteboardMoveToGroup => 'Perkelti į kitą grupę';
  @override
  String get whiteboardAddToGroup => 'Pridėti kortelę čia';
  @override
  String get whiteboardAddHere => 'Pridėti ekrano viduryje';
  @override
  String get whiteboardAddLibraryNote => 'Bibliotekos pastaba arba failas';
  @override
  String get whiteboardAddSystemFile => 'Paveikslėlis arba failas';
  @override
  String get whiteboardAddFromLibrary => 'Pridėti pastabą arba failą';
  @override
  String get whiteboardFindFile => 'Ieškoti pastabų ir failų';
  @override
  String get whiteboardAlreadyHere => 'Jau yra šioje lentoje';
  @override
  String get whiteboardEditText => 'Redaguoti tekstą';
  @override
  String get whiteboardFileMissing => 'Failas nerastas';
  @override
  String get whiteboardKindText => 'Tekstas';
  @override
  String get whiteboardKindNote => 'Pastaba';
  @override
  String get whiteboardKindPicture => 'Paveikslėlis';
  @override
  String get whiteboardKindBook => 'Knyga';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Komiksas';
  @override
  String get whiteboardKindAudio => 'Garsas';
  @override
  String get whiteboardKindVideo => 'Vaizdo įrašas';
  @override
  String get whiteboardKindWhiteboard => 'Lenta';
  @override
  String get whiteboardKindFile => 'Failas';
  @override
  String get whiteboardKindPage => 'Tinklalapis';
  @override
  String get whiteboardKindGroup => 'Grupė';
  @override
  String get whiteboardKindOther => 'Kortelė';
  @override
  String get whiteboardEmptyText => 'Tuščias tekstas';
  @override
  String get whiteboardUnnamedGroup => 'Grupė be pavadinimo';
  @override
  String get whiteboardOpenAddressTitle => 'Atidaryti kita programa?';
  @override
  String get whiteboardOpenAddressBody =>
      'Šis adresas nėra tinklalapis. Jį atidarys kita programa:';
  @override
  String get whiteboardConnectPrompt => 'Palieskite kortelę, į kurią ji veda';
  @override
  String get whiteboardAddCard => 'Pridėti';
  @override
  String get whiteboardGroupName => 'Grupės pavadinimas';
  @override
  String get whiteboardArrowLabel => 'Rodyklės etiketė';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Rodyklė: „$from“ → „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Smaigalys pradžioje';
  @override
  String get whiteboardArrowHeadEnd => 'Smaigalys pabaigoje';
  @override
  String get whiteboardConnect => 'Sujungti';
  @override
  String whiteboardConnectFrom(String name) => 'Iš: „$name“';
  @override
  String get whiteboardBringToFront => 'Perkelti į priekį';
  @override
  String get whiteboardSendToBack => 'Perkelti į galą';
  @override
  String get whiteboardTurnIntoNote => 'Paversti pastaba';
  @override
  String get whiteboardCopyCards => 'Kopijuoti korteles';
  @override
  String get whiteboardPaste => 'Įklijuoti';
  @override
  String get whiteboardColorCyan => 'Žydra';
  @override
  String get whiteboardChooseText => 'Pasirinkti tekstą';
  @override
  String whiteboardTextsTwice(int count) =>
      'Du kartus išsaugoti tekstai: $count';
  @override
  String whiteboardChosen(int count) => 'Pasirinkta: $count';
  @override
  String get whiteboardFirstText => 'Pirmas tekstas';
  @override
  String get whiteboardSecondText => 'Antras tekstas';
  @override
  String get whiteboardMergedAlready => 'Jau sulieta';
  @override
  String get whiteboardFromElsewhere => 'Iš kitur';
  @override
  String get whiteboardExportPdf => 'Eksportuoti kaip PDF';
  @override
  String get whiteboardZoomTo100 => 'Mastelis 100 %';
  @override
  String get whiteboardNameNewNote => 'Pastabos pavadinimas';
  @override
  String get whiteboardWebAddress => 'Puslapio adresas';
  @override
  String get whiteboardSelectionLabel => 'Kas pasirinkta';
  @override
  String get kanbanColumnTodo => 'Planuojama';
  @override
  String get kanbanColumnDoing => 'Vykdoma';
  @override
  String get kanbanColumnDone => 'Atlikta';
  @override
  String get showKanbanTooltip => 'Rodyti lentą';
  @override
  String get kanbanAddCard => 'Pridėti kortelę';
  @override
  String get kanbanAddColumn => 'Pridėti stulpelį';
  @override
  String get kanbanCardHint => 'Kortelės pavadinimas';
  @override
  String get kanbanColumnHint => 'Stulpelio pavadinimas';
  @override
  String get kanbanCardActions => 'Kortelės veiksmai';
  @override
  String get kanbanColumnActions => 'Stulpelio veiksmai';
  @override
  String get kanbanDeleteColumn => 'Ištrinti stulpelį';
  @override
  String get kanbanMoveLeft => 'Perkelti į kairę';
  @override
  String get kanbanMoveRight => 'Perkelti į dešinę';
  @override
  String get kanbanMoveUp => 'Perkelti aukštyn';
  @override
  String get kanbanMoveDown => 'Perkelti žemyn';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kortelė $position iš $total, stulpelis $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Perkelta į $column, vieta $position iš $total';
  @override
  String get kanbanMoveTo => 'Perkelti į…';
  @override
  String get kanbanLongPressHint =>
      'Palaikykite nuspaudę kortelę, kad ją perkeltumėte';
  @override
  String get kanbanEmptyColumn => 'Šiame stulpelyje kortelių nėra';
  @override
  String get kanbanEditCard => 'Redaguoti kortelę';
  @override
  String get kanbanSetLimit => 'Nustatyti kortelių limitą…';
  @override
  String get kanbanClearLimit => 'Pašalinti limitą';
  @override
  String get kanbanLimitHint => 'Daugiausia kortelių stulpelyje';
  @override
  String get kanbanCollapseColumn => 'Suskleisti stulpelį';
  @override
  String get kanbanExpandColumn => 'Išskleisti stulpelį';
  @override
  String get kanbanUnsorted => 'Be stulpelio';
  @override
  String get kanbanQueryNoColumns =>
      'Pridėkite į frontmatter sąrašą columns:, kad nustatytumėte lentos '
      'stulpelius.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Nė viena pastaba dar neturi žymos #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Atidaryti $path';
  @override
  String get tasksForNoteTitle => 'Šios pastabos užduotys';
  @override
  String get tasksForNoteEmpty => 'Jokia užduotis nenurodo į šią pastabą';
  @override
  String get tasksForNoteNew => 'Nauja užduotis';
  @override
  String get tasksForNoteNewHere => 'Nauja užduotis šiai pastabai';
  @override
  String get moveToTasks => 'Perkelti į užduotis';
  @override
  String get moveToTasksConfirm => 'Perkelti';
  @override
  String get movedToTasksOne => 'Perkelta į užduotis';
  @override
  String movedToTasks(int n) => 'Perkelta į užduotis: $n';
  @override
  String get moveToTasksHasSubItems =>
      'Turi požymių — pirmiausia perkelkite juos';
  @override
  String get moveToTasksNeedsItem =>
      'Padėkite žymeklį ant elemento su žymės langeliu';
  @override
  String get moveToTasksSubtitle =>
      'Elementus su žymės langeliu paverčia užduotimis ir pašalina iš pastabos';
  @override
  String get todoBlockTitle => 'Užduotys';
  @override
  String get todoBlockLinkedHere => 'susietos čia';
  @override
  String todoBlockLinkedTo(String note) => 'susietos su $note';
  @override
  String todoBlockProject(String name) => 'projektas $name';
  @override
  String todoBlockContext(String name) => 'kontekstas $name';
  @override
  String todoBlockTag(String name) => 'žyma $name';
  @override
  String viewNot(String what) => 'ne $what';
  @override
  String viewWith(String what) => 'su lauku „$what“';
  @override
  String viewWithout(String what) => 'be lauko „$what“';
  @override
  String get todoBlockDueOverdue => 'pavėluotos';
  @override
  String get todoBlockDueToday => 'terminas šiandien';
  @override
  String todoBlockDueWithin(int days) => 'terminas per artimiausias $days d.';
  @override
  String todoBlockDueOn(String date) => 'terminas $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'terminas nuo $from iki $to';
  @override
  String todoBlockPriority(String range) => 'prioritetas $range';
  @override
  String get todoBlockDoneOnly => 'atliktos';
  @override
  String get todoBlockOpenAndDone => 'atviros ir atliktos';
  @override
  String get todoBlockSortPriority => 'pagal prioritetą';
  @override
  String get todoBlockSortFile => 'failo tvarka';
  @override
  String todoBlockUnknownKey(String key) => 'Nežinomas raktas $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Nežinomas raktas $key — ar turėjote omenyje $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Nepavyko perskaityti „$value“ raktui $key. Tikėtasi: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key reikia reikšmės';
  @override
  String get todoBlockNoColon => 'Tikėtasi „raktas: reikšmė“';
  @override
  String todoBlockRepeatedKey(String key) => '$key nurodytas du kartus';
  @override
  String todoBlockLine(int n) => 'Bloko $n eilutė';
  @override
  String todoBlockNoNote(String name) => 'Jokia pastaba neatitinka $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Kelios pastabos atitinka $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1
      ? 'kiekvieną dieną'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'kas $n dieną'
      : (n % 10 >= 2 && !(n % 100 >= 11 && n % 100 <= 19))
      ? 'kas $n dienas'
      : 'kas $n dienų';
  @override
  String recurWeeks(int n) => n == 1
      ? 'kiekvieną savaitę'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'kas $n savaitę'
      : (n % 10 >= 2 && !(n % 100 >= 11 && n % 100 <= 19))
      ? 'kas $n savaites'
      : 'kas $n savaičių';
  @override
  String recurMonths(int n) => n == 1
      ? 'kiekvieną mėnesį'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'kas $n mėnesį'
      : (n % 10 >= 2 && !(n % 100 >= 11 && n % 100 <= 19))
      ? 'kas $n mėnesius'
      : 'kas $n mėnesių';
  @override
  String recurYears(int n) => n == 1
      ? 'kiekvienais metais'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'kas $n metus'
      : (n % 10 >= 2 && !(n % 100 >= 11 && n % 100 <= 19))
      ? 'kas $n metus'
      : 'kas $n metų';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'kiekvieną darbo dieną'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'kas $n darbo dieną'
      : (n % 10 >= 2 && !(n % 100 >= 11 && n % 100 <= 19))
      ? 'kas $n darbo dienas'
      : 'kas $n darbo dienų';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1-as', '2-as', '3-ias', '4-as', 'paskutinis'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, nuo termino';
  @override
  String get todoRepeat => 'Kartoti';
  @override
  String get todoRepeatNever => 'Niekada';
  @override
  String get todoRepeatCustom => 'Pasirinktinis…';
  @override
  String get recurEvery => 'Kas';
  @override
  String get recurUnitDays => 'Dienos';
  @override
  String get recurUnitWeeks => 'Savaitės';
  @override
  String get recurUnitMonths => 'Mėnesiai';
  @override
  String get recurUnitYears => 'Metai';
  @override
  String get recurFromDueDate => 'Nuo termino';
  @override
  String get recurFromCompletion => 'Nuo atlikimo';

  @override
  String get settingsSectionDictionaries => 'Žodynai';

  @override
  String get dictionariesIntro =>
      'Reikšmių ieškoma šiame įrenginyje saugomuose žodynuose, po vieną '
      'kiekvienai kalbai. Paieška niekada nesikreipia į tinklą.';

  @override
  String get dictionariesInstalled => 'Įdiegti';

  @override
  String get dictionariesDownload => 'Atsisiųsti žodyną';

  @override
  String get dictionariesSearchHint => 'Ieškoti kalbos';

  @override
  String get dictionariesNoneInstalled => 'Dar neįdiegtas joks žodynas.';

  @override
  String get dictionariesUnavailable => 'Atsisiųsti skirtų žodynų dar nėra.';

  @override
  String get dictionariesNoMatch => 'Jokia kalba neatitinka paieškos.';

  @override
  String get dictionariesAllInstalled => 'Visi prieinami žodynai įdiegti.';

  @override
  String dictionaryDefinitions(String language) => 'Apibrėžimai: $language';

  @override
  String dictionaryServes(String languages) => 'Kalboms: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Ištrinti žodyną: $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Atlaisvins $size. Galėsite jį atsisiųsti iš naujo.';

  @override
  String get dictionaryUnpacking => 'Išpakuojama…';

  @override
  String dictionaryIndexing(int percent) => 'Kuriamas indeksas… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Negalima naudoti: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Nepavyko ištrinti žodyno ($language): $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDF kalba';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF nenurodo, kokia kalba jis parašytas, todėl naudojama pirmoji '
      'bibliotekos rašybos kalba, kol pakeisite ją reikšmių skydelyje. '
      'Pasirinkimas įsimenamas tam failui.';

  @override
  String get dictionaryNotice =>
      'Žodynai yra programos duomenų aplanke, o ne bibliotekoje: jie '
      'nesinchronizuojami ir nėra užrašai. Žodyno indeksas pats atsikuria, '
      'jei jis ištrinamas.';

  @override
  String get dictionaryLicense =>
      'Tekstai iš Wiktionary, CC BY-SA 4.0 ir GFDL, išgauti naudojant '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Nepavyko sukurti indekso: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Ieškoti žodyne';

  @override
  String get lookUpSelectWord => 'Pasirinkite žodį, kad jį rastumėte žodyne';

  @override
  String get lookUpCopy => 'Kopijuoti apibrėžimą';

  @override
  String get lookUpAnnotate => 'Anotuoti apibrėžimu';

  @override
  String get lookUpLanguageTitle => 'Paieškos kalba';

  @override
  String get lookUpBack => 'Atgal į ankstesnę paiešką';

  @override
  String lookUpFromForm(String form) => 'Iš „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Iš „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => 'Žodžio „$lemma“ $tags';

  @override
  String lookUpFormOfPlain(String lemma) => 'Žodžio „$lemma“ forma';

  @override
  String get lookUpForms => 'Formos';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Taip pat rašoma „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Apibrėžimas anglų kalba';

  @override
  String get lookUpDidYouMean => 'Ar turėjote omenyje';

  @override
  String get lookUpNearby => 'Artimi įrašai';

  @override
  String lookUpNoDefinition(String language) => '$language · apibrėžimo nėra';

  @override
  String lookUpNotFound(String language) =>
      'Žodynas $language: tokio įrašo nėra ir nėra formos, iš kurios jį būtų '
      'galima išvesti.';

  @override
  String lookUpNoPack(String language) =>
      'Šiame įrenginyje nėra žodyno $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Atsisiųsti $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'arba pakeisti kalbą';

  @override
  String lookUpNoPackOffered(String language) =>
      'Žodyno $language atsisiųsti dar negalima.';

  @override
  String lookUpUnavailable(String language) =>
      'Žodyno $language naudoti negalima.';

  @override
  String get lookUpOpenSettings => 'Atidaryti žodynus nustatymuose';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'daiktavardis',
    'name': 'tikrinis daiktavardis',
    'verb': 'veiksmažodis',
    'adj': 'būdvardis',
    'adv': 'prieveiksmis',
    'pron': 'įvardis',
    'det': 'determinantas',
    'prep': 'prielinksnis',
    'postp': 'poliniksnis',
    'conj': 'jungtukas',
    'intj': 'jaustukas',
    'num': 'skaitvardis',
    'article': 'artikelis',
    'particle': 'dalelytė',
    'prefix': 'priešdėlis',
    'suffix': 'priesaga',
    'phrase': 'frazė',
    'proverb': 'patarlė',
    'abbrev': 'santrumpa',
    'contraction': 'sutrauka',
    'masculine': 'vyriškoji giminė',
    'feminine': 'moteriškoji giminė',
    'neuter': 'bevardė giminė',
    'common': 'bendroji giminė',
    'singular': 'vienaskaita',
    'plural': 'daugiskaita',
    'dual': 'dviskaita',
    'first-person': 'pirmasis asmuo',
    'second-person': 'antrasis asmuo',
    'third-person': 'trečiasis asmuo',
    'present': 'esamasis laikas',
    'past': 'būtasis laikas',
    'future': 'būsimasis laikas',
    'imperfect': 'imperfektas',
    'preterite': 'būtasis kartinis laikas',
    'participle': 'dalyvis',
    'infinitive': 'bendratis',
    'gerund': 'gerundijus',
    'indicative': 'tiesioginė nuosaka',
    'subjunctive': 'konjunktyvas',
    'conditional': 'tariamoji nuosaka',
    'imperative': 'liepiamoji nuosaka',
    'comparative': 'aukštesnysis laipsnis',
    'superlative': 'aukščiausiasis laipsnis',
    'diminutive': 'mažybinė forma',
    'nominative': 'vardininkas',
    'accusative': 'galininkas',
    'genitive': 'kilmininkas',
    'dative': 'naudininkas',
    'definite': 'apibrėžtoji forma',
    'indefinite': 'neapibrėžtoji forma',
    'active': 'aktyvas',
    'passive': 'pasyvas',
    'alternative': 'alternatyvi forma',
  };

  @override
  String get shortcutReaderSection => 'Knygų ir PDF skaitymas';

  @override
  String get diagramBuilderTitleFlowchart => 'Nauja srautų diagrama';
  @override
  String get diagramBuilderTitleSequence => 'Nauja sekų diagrama';
  @override
  String get diagramBuilderTitlePie => 'Nauja skritulinė diagrama';
  @override
  String get diagramBuilderTitleMindMap => 'Naujas minčių žemėlapis';
  @override
  String get diagramBuilderEditTitleMindMap => 'Redaguoti minčių žemėlapį';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Minčių žemėlapis. Temų: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Pridėti temą po šia';
  @override
  String get diagramBuilderAddTopicBeside => 'Pridėti temą šalia šios';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Ištrinti šią temą?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Kartu bus ištrintos ir po ja esančios temos: $count.';
  @override
  String get diagramBuilderShapePlain => 'Be kontūro';
  @override
  String get diagramBuilderShapeCloud => 'Debesis';
  @override
  String get diagramBuilderShapeBang => 'Sprogimas';
  @override
  String get diagramBuilderTitleGantt => 'Nauja Ganto diagrama';
  @override
  String get diagramBuilderEditTitleGantt => 'Redaguoti Ganto diagramą';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Ganto diagrama. Užduočių: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Pridėkite užduotį, kad pamatytumėte diagramą.';
  @override
  String get diagramBuilderAddTask => 'Užduotis';
  @override
  String get diagramBuilderAddTaskAfter => 'Pridėti užduotį po šios';
  @override
  String get diagramBuilderTaskStarts => 'Prasideda';
  @override
  String get diagramBuilderTaskEnds => 'Baigiasi';
  @override
  String get diagramBuilderTaskPrevious => 'Kai baigiasi ankstesnė';
  @override
  String get diagramBuilderTaskOnDate => 'Nurodytą dieną';
  @override
  String diagramBuilderTaskUntil(String name) => 'Iki pradžios: $name';
  @override
  String get diagramBuilderTaskLasts => 'Trunka';
  @override
  String get diagramBuilderTaskHours => 'Valandos';
  @override
  String get diagramBuilderTaskMinutes => 'Minutės';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Rašykite taip: $format';
  @override
  String get diagramBuilderTaskProgress => 'Eiga';
  @override
  String get diagramBuilderTaskPlanned => 'Suplanuota';
  @override
  String get diagramBuilderTaskActive => 'Vykdoma';
  @override
  String get diagramBuilderTaskDone => 'Atlikta';
  @override
  String get diagramBuilderTaskCritical => 'Kritinė';
  @override
  String get diagramBuilderTaskMilestone => 'Gairė';
  @override
  String get diagramBuilderDaysOff => 'Laisvos dienos';
  @override
  String get diagramBuilderDayOff => 'Data';
  @override
  String get diagramBuilderAxisFormat => 'Datos ašyje';
  @override
  String get diagramBuilderTitleTimeline => 'Nauja laiko juosta';
  @override
  String get diagramBuilderEditTitleTimeline => 'Redaguoti laiko juostą';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Laiko juosta. Laikotarpių: $periods. Įvykių: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Pridėkite laikotarpį, kad pamatytumėte laiko juostą.';
  @override
  String get diagramBuilderAddPeriod => 'Laikotarpis';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Ištrinti šį laikotarpį?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Kartu bus ištrinti ir jo įvykiai: $count.';
  @override
  String get diagramBuilderTitleState => 'Nauja būsenų diagrama';
  @override
  String get diagramBuilderEditTitleState => 'Redaguoti būsenų diagramą';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Būsenų diagrama. Būsenų: $states. Rodyklių: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Pridėkite būseną, kad pamatytumėte diagramą.';
  @override
  String diagramBuilderStatesTab(int count) => 'Būsenos $count';
  @override
  String get diagramBuilderAddState => 'Būsena';
  @override
  String get diagramBuilderAddStateAfter => 'Pridėti būseną po šios';
  @override
  String get diagramBuilderAddStateBeside => 'Pridėti būseną šalia šios';
  @override
  String get diagramBuilderShapeStart => 'Pradžia';
  @override
  String get diagramBuilderShapeEnd => 'Pabaiga';
  @override
  String get diagramBuilderShapeFork => 'Išsišakojimas arba susijungimas';
  @override
  String get diagramBuilderNoStates => 'Būsenų dar nėra. Pridėkite žemiau.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Rodyklių dar nėra. Sujunkite dvi būsenas rodykle.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Ištrinti šią būseną?';
  @override
  String diagramBuilderGroupStates(int count) => 'Būsenos joje: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Grupių dar nėra. Grupė – tai būsena, kurioje yra kitų.';
  @override
  String diagramBuilderNoteOn(String name) => 'Pastaba prie: $name';
  @override
  String get diagramBuilderClose => 'Uždaryti';
  @override
  String get diagramBuilderInsert => 'Įterpti';
  @override
  String get diagramBuilderDiscardTitle => 'Atmesti šią diagramą?';
  @override
  String get diagramBuilderDiscardBody =>
      'To, ką čia sukūrėte, dar nėra pastaboje.';
  @override
  String get diagramBuilderDiscard => 'Atmesti';
  @override
  String get diagramBuilderKeepEditing => 'Redaguoti toliau';
  @override
  String get diagramBuilderPreviewCaption =>
      'Nupiešė Niman, kaip bus rodoma užrašuose';
  @override
  String get diagramBuilderMermaidText => 'Mermaid tekstas';
  @override
  String get diagramBuilderFit => 'Priderinti prie vaizdo';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Srautų diagrama. Žingsniai: $steps. Rodyklės: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekų diagrama. Dalyviai: $participants. Žinutės ir pastabos: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Skritulinė diagrama. Sektoriai: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Pridėkite žingsnį, kad pamatytumėte srautų diagramą.';
  @override
  String get diagramBuilderEmptySequence =>
      'Pridėkite dalyvį, kad pamatytumėte diagramą.';
  @override
  String get diagramBuilderEmptyPie =>
      'Pridėkite sektorių, kurio reikšmė didesnė už nulį, kad pamatytumėte '
      'diagramą.';
  @override
  String get diagramBuilderCannotDraw => 'Kol kas to nepavyksta nupiešti.';
  @override
  String get diagramBuilderMore => 'Daugiau veiksmų';
  @override
  String get diagramBuilderDragHandle => 'Vilkite, kad pakeistumėte tvarką';
  @override
  String get diagramBuilderLabel => 'Etiketė';
  @override
  String get diagramBuilderText => 'Tekstas';
  @override
  String get diagramBuilderFrom => 'Iš';
  @override
  String get diagramBuilderTo => 'Į';
  @override
  String get diagramBuilderTitle => 'Pavadinimas';
  @override
  String get diagramBuilderShowValues => 'Rodyti reikšmes';
  @override
  String get diagramBuilderSlices => 'Sektoriai';
  @override
  String diagramBuilderTotal(String total) => 'Iš viso: $total';
  @override
  String get diagramBuilderAddSlice => 'Sektorius';
  @override
  String get diagramBuilderValue => 'Reikšmė';
  @override
  String get diagramBuilderValueDown => 'Sumažinti reikšmę';
  @override
  String get diagramBuilderValueUp => 'Padidinti reikšmę';
  @override
  String get diagramBuilderValueInvalid => 'Įveskite skaičių, didesnį už nulį';
  @override
  String get diagramBuilderDirection => 'Kryptis';
  @override
  String get diagramBuilderDirectionDown => 'Žemyn';
  @override
  String get diagramBuilderDirectionRight => 'Dešinėn';
  @override
  String get diagramBuilderDirectionUp => 'Aukštyn';
  @override
  String get diagramBuilderDirectionLeft => 'Kairėn';
  @override
  String diagramBuilderStepsTab(int count) => 'Žingsniai $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Rodyklės $count';
  @override
  String get diagramBuilderAddStep => 'Žingsnis';
  @override
  String get diagramBuilderAddChoice => 'Sprendimas';
  @override
  String get diagramBuilderAddArrow => 'Rodyklė';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Stačiakampis';
  @override
  String get diagramBuilderShapeRounded => 'Suapvalintas stačiakampis';
  @override
  String get diagramBuilderShapePill => 'Tabletė';
  @override
  String get diagramBuilderShapeChoice => 'Sprendimas';
  @override
  String get diagramBuilderShapeCircle => 'Apskritimas';
  @override
  String get diagramBuilderNoSteps =>
      'Žingsnių dar nėra. Pridėkite vieną žemiau.';
  @override
  String get diagramBuilderNoArrows =>
      'Rodyklių dar nėra. Sujunkite du žingsnius rodykle.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Ištrinti šį žingsnį?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Kartu bus ištrintos ir su juo susijusios rodyklės: $arrows.';
  @override
  String get diagramBuilderEdit => 'Redaguoti';
  @override
  String get diagramBuilderNewArrow => 'Nauja rodyklė';
  @override
  String get diagramBuilderEditArrow => 'Redaguoti rodyklę';
  @override
  String get diagramBuilderSwap => 'Sukeisti iš ir į';
  @override
  String get diagramBuilderLine => 'Linija';
  @override
  String get diagramBuilderLineSolid => 'Ištisinė';
  @override
  String get diagramBuilderLineDotted => 'Punktyrinė';
  @override
  String get diagramBuilderLineThick => 'Stora';
  @override
  String get diagramBuilderLineHidden => 'Paslėpta';
  @override
  String get diagramBuilderEnds => 'Galai';
  @override
  String get diagramBuilderEndsArrow => 'Rodyklė';
  @override
  String get diagramBuilderEndsBoth => 'Į abi puses';
  @override
  String get diagramBuilderEndsNone => 'Nėra';
  @override
  String get diagramBuilderEndsCircle => 'Apskritimas';
  @override
  String get diagramBuilderEndsCross => 'Kryžiukas';
  @override
  String get diagramBuilderArrowAdd => 'Pridėti rodyklę';
  @override
  String get diagramBuilderArrowSave => 'Išsaugoti';
  @override
  String get diagramBuilderAddAfter => 'Pridėti žingsnį po šio';
  @override
  String get diagramBuilderAddBeside => 'Pridėti žingsnį šalia šio';

  @override
  String get diagramBuilderDrawingTab => 'Piešinys';

  @override
  String get diagramBuilderListTab => 'Sąrašas';

  @override
  String get diagramBuilderDragToConnect => 'Vilkite, kad sujungtumėte';

  @override
  String get diagramBuilderAddParticipantAfter => 'Pridėti dalyvį po šio';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dvigubas apskritimas';
  @override
  String get diagramBuilderShapeSubroutine => 'Paprocesis';
  @override
  String get diagramBuilderShapeDatabase => 'Duomenų bazė';
  @override
  String get diagramBuilderShapeHexagon => 'Šešiakampis';
  @override
  String get diagramBuilderShapeFlag => 'Vėliava';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Dešinėn pasviręs lygiagretainis';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Kairėn pasviręs lygiagretainis';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapecija';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Apversta trapecija';
  @override
  String get diagramBuilderColour => 'Spalva';
  @override
  String get diagramBuilderColourNone => 'Nėra';
  @override
  String get diagramBuilderColourGrey => 'Pilka';
  @override
  String get diagramBuilderColourRed => 'Raudona';
  @override
  String get diagramBuilderColourOrange => 'Oranžinė';
  @override
  String get diagramBuilderColourYellow => 'Geltona';
  @override
  String get diagramBuilderColourGreen => 'Žalia';
  @override
  String get diagramBuilderColourTeal => 'Žalsvai mėlyna';
  @override
  String get diagramBuilderColourBlue => 'Mėlyna';
  @override
  String get diagramBuilderColourPurple => 'Violetinė';
  @override
  String get diagramBuilderColourOther => 'Kita…';
  @override
  String get diagramBuilderColourCustom => 'Pasirinktinė';
  @override
  String diagramBuilderColourClass(String name) => 'Klasė: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupės $count';
  @override
  String get diagramBuilderGroup => 'Grupė';
  @override
  String get diagramBuilderGroupNone => 'Be grupės';
  @override
  String get diagramBuilderGroupNew => 'Nauja grupė';
  @override
  String diagramBuilderGroupSteps(int count) => 'Žingsniai joje: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Grupių dar nėra. Grupė – tai rėmelis su pavadinimu aplink kelis '
      'žingsnius.';
  @override
  String get diagramBuilderDirectionAsChart => 'Kaip diagramos';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Pašalinti šią grupę?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Jos turinys liks. Kartu bus ištrintos ir su grupe susijusios rodyklės: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Ištrinti kai kurias rodykles?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Rodyklė negali liesti tuščios grupės nei jungti grupės su tuo, kas '
      'joje yra. Bus ištrinta rodyklių: $arrows.';
  @override
  String get diagramBuilderKept => 'Palikta taip, kaip parašyta';
  @override
  String diagramBuilderKeptAfter(String name) => 'Po: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Pradžioje';
  @override
  String get diagramBuilderBlock => 'Blokas';
  @override
  String get diagramBuilderBlockAlt => 'Alternatyvos';
  @override
  String get diagramBuilderBlockOpt => 'Nebūtina';
  @override
  String get diagramBuilderBlockLoop => 'Ciklas';
  @override
  String get diagramBuilderBlockPar => 'Lygiagrečiai';
  @override
  String get diagramBuilderBlockCritical => 'Kritinis';
  @override
  String get diagramBuilderBlockBreak => 'Nutraukimas';
  @override
  String get diagramBuilderBlockRect => 'Spalvotas fonas';
  @override
  String get diagramBuilderBlockSection => 'Sekcija';
  @override
  String get diagramBuilderBlockAddSection => 'Pridėti sekciją';
  @override
  String diagramBuilderBlockEnd(String block) => 'Bloko pabaiga: $block';
  @override
  String get diagramBuilderBlockWrap => 'Įdėti į bloką';
  @override
  String get diagramBuilderActivationStart => 'Tampa aktyvus';
  @override
  String get diagramBuilderActivationEnd => 'Nebėra aktyvus';
  @override
  String get diagramBuilderActivity => 'Aktyvumas';
  @override
  String get diagramBuilderActivityNone => 'Be pakeitimų';
  @override
  String get diagramBuilderActivityReceiver => 'Gavėjas tampa aktyvus';
  @override
  String get diagramBuilderActivitySender => 'Siuntėjas nebėra aktyvus';
  @override
  String get diagramBuilderActivityStray =>
      'Čia jis nebuvo aktyvus, todėl kitos Mermaid programos šios diagramos '
      'nepriima.';
  @override
  String get diagramBuilderNumbering => 'Žinučių numeriai';
  @override
  String get diagramBuilderNumberingOn => 'Rodomi nuo čia';
  @override
  String get diagramBuilderNumberingOff => 'Paslėpti nuo čia';
  @override
  String get diagramBuilderNumberingStart => 'Pirmas numeris';
  @override
  String get diagramBuilderNumberingStep => 'Didinti po';
  @override
  String get diagramBuilderBox => 'Rėmelis';
  @override
  String get diagramBuilderBoxNone => 'Be rėmelio';
  @override
  String get diagramBuilderBoxNew => 'Naujas rėmelis';
  @override
  String get diagramBuilderParticipants => 'Kas dalyvauja';
  @override
  String get diagramBuilderParticipant => 'Dalyvis';
  @override
  String get diagramBuilderActor => 'Veikėjas';
  @override
  String get diagramBuilderName => 'Pavadinimas';
  @override
  String get diagramBuilderMoveLeft => 'Perkelti į kairę';
  @override
  String get diagramBuilderMoveRight => 'Perkelti į dešinę';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Pašalinti šį dalyvį?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Kartu bus pašalintos ir jį mininčios žinutės bei pastabos: $count.';
  @override
  String get diagramBuilderRemove => 'Pašalinti';
  @override
  String get diagramBuilderMessages => 'Žinutės pagal eiliškumą';
  @override
  String get diagramBuilderNoMessages => 'Žinučių dar nėra.';
  @override
  String get diagramBuilderAddMessage => 'Žinutė';
  @override
  String get diagramBuilderAddNote => 'Pastaba';
  @override
  String get diagramBuilderReply => 'Atsakymas';
  @override
  String get diagramBuilderMessageKind => 'Rodyklės stilius';
  @override
  String get diagramBuilderMsgRequest => 'Užklausa';
  @override
  String get diagramBuilderMsgLine => 'Linija';
  @override
  String get diagramBuilderMsgDashedLine => 'Brūkšninė linija';
  @override
  String get diagramBuilderMsgCross => 'Kryžiukas';
  @override
  String get diagramBuilderMsgDashedCross => 'Brūkšninis kryžiukas';
  @override
  String get diagramBuilderMsgAsync => 'Asinchroninė';
  @override
  String get diagramBuilderMsgDashedAsync => 'Brūkšninė asinchroninė';
  @override
  String get diagramBuilderNotePlacement => 'Kur';
  @override
  String get diagramBuilderNoteLeft => 'Kairėje nuo';
  @override
  String get diagramBuilderNoteRight => 'Dešinėje nuo';
  @override
  String get diagramBuilderNoteOver => 'Virš';
  @override
  String get diagramBuilderNoteAcross => 'Iki';
  @override
  String get diagramBuilderNoteAcrossNone => 'Tik vienas';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Redaguoti srautų diagramą';
  @override
  String get diagramBuilderEditTitleSequence => 'Redaguoti sekų diagramą';
  @override
  String get diagramBuilderEditTitlePie => 'Redaguoti skritulinę diagramą';
  @override
  String get diagramBuilderSave => 'Išsaugoti';
  @override
  String get diagramEdit => 'Redaguoti diagramą';
  @override
  String get diagramEditAsText => 'Redaguoti kaip tekstą';
  @override
  String get diagramSaveImage => 'Įrašyti kaip paveikslėlį';
  @override
  String get diagramRefusedTitle => 'Šios diagramos čia redaguoti negalima';
  @override
  String diagramRefusedLine(int line, String reason) => '$line eilutė: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Šioje diagramoje per daug eilučių, kad ją būtų patogu redaguoti čia. '
      'Redaguokite ją kaip tekstą.';
  @override
  String get diagramRefusedNested =>
      'Ši diagrama yra citatoje arba sąraše, kurio vaizdinis redaktorius '
      'pasiekti negali. Redaguokite ją kaip tekstą.';
  @override
  String get diagramChangedTitle => 'Diagrama pasikeitė';
  @override
  String get diagramChangedBody =>
      'Pastaboje esanti diagrama nėra ta, kurią atidarėte: ji buvo pakeista '
      'per tą laiką. Išsaugojus tas pakeitimas būtų perrašytas.';
  @override
  String get diagramChangedAddBelow => 'Pridėti žemiau kaip naują diagramą';
  @override
  String get diagramIssueComment =>
      'Joje yra komentaras (eilutė, prasidedanti %%).';
  @override
  String get diagramIssueDirective => 'Joje yra %%{ }%% direktyva.';
  @override
  String get diagramIssueFrontMatter => 'Joje yra front matter blokas (---).';
  @override
  String get diagramIssueStyling =>
      'Joje yra stiliaus eilutė, kurios vaizdinis redaktorius negali susieti '
      'su tuo, kam ji taikoma (class arba linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Joje yra subgraph, kurio vaizdinis redaktorius negali išsaugoti: jau '
      'panaudotu pavadinimu, tuščias, į kurį veda rodyklė, arba kryptis už '
      'bet kurio subgraph ribų.';
  @override
  String get diagramIssueBlock =>
      'Joje yra else, and, option arba end, neatitinkantis savo bloko.';
  @override
  String get diagramIssueGroup =>
      'Joje yra box, kuris tuščias arba kuriame yra ne tik greta esantys '
      'dalyviai.';
  @override
  String get diagramIssueLifeline =>
      'Dalyvis sukuriamas arba sunaikinamas eigoje (create arba destroy).';
  @override
  String get diagramIssueMetadata =>
      'Joje yra prieinamumo tekstas, kurio vaizdinis redaktorius nesaugo.';
  @override
  String get diagramIssueEdge =>
      'Rodyklė parašyta stiliumi, kurio vaizdinis redaktorius nesiūlo.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Kažkas apibrėžta du kartus dviem skirtingais būdais.';
  @override
  String get diagramIssueMessageArrow =>
      'Žinutė naudoja rodyklę, kurios vaizdinis redaktorius nesiūlo.';
  @override
  String get diagramIssueNotePlacement =>
      'Pastaba pritvirtinta prie dalyvių taip, kaip vaizdinis redaktorius '
      'nesiūlo.';
  @override
  String get diagramIssueIdentifier =>
      'Identifikatoriaus negalima palikti tokio, koks yra.';
  @override
  String get diagramIssueValue => 'Sektoriaus reikšmė nėra didesnė už nulį.';
  @override
  String get diagramIssueUnknownStatement =>
      'Vaizdinis redaktorius nepažįsta šios komandos.';
  @override
  String get diagramIssueSyntaxError =>
      'Mermaid negali perskaityti šios eilutės.';
  @override
  String get diagramIssueWrongKind => 'Šios rūšies diagramai formos nėra.';
  @override
  String get diagramIssueNotEquivalent =>
      'Vaizdinis redaktorius negalėjo užrašyti šios diagramos atgal tiksliai '
      'taip, kaip ji nupiešta.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Reikalingas žymeklis skritulinėje diagramoje, srautų diagramoje arba '
      'sekų diagramoje';
  @override
  String get commandNeedReadsAloud =>
      'Reikia įrenginio, kuris gali skaityti garsiai';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Puslapis $page iš $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Puslapiai $first–$last iš $pages · $percent %';
  @override
  String get comicLookTitle => 'Komiksų išvaizda';
  @override
  String get comicMoreTooltip => 'Daugiau šiam komiksui';
  @override
  String get comicProgressHint =>
      'Bakstelėkite arba vilkite, kad pereitumėte į puslapį';
  @override
  String get comicAppliesTo => 'Taikoma';
  @override
  String get comicScopeThis => 'Šis komiksas';
  @override
  String get comicScopeLibrary => 'Visi šios bibliotekos komiksai';
  @override
  String get comicScopeDevice => 'Visi iš išorės atidaryti komiksai';
  @override
  String comicScopeThisHint(String name) =>
      '$name: šie pasirinkimai galioja tik čia.';
  @override
  String get comicScopeLibraryHint =>
      'Kiekvieno šios bibliotekos komikso pradinė reikšmė.';
  @override
  String get comicScopeDeviceHint =>
      'Kiekvieno ne iš bibliotekos atidaryto komikso pradinė reikšmė šiame '
      'įrenginyje.';
  @override
  String get comicModeTitle => 'Skaitymas';
  @override
  String get comicModePages => 'Vienas puslapis vienu metu';
  @override
  String get comicModeStream => 'Ištisinis srautas';
  @override
  String get comicWidthTitle => 'Puslapių plotis';
  @override
  String get comicWidthAutomatic => 'Automatinis';
  @override
  String get comicWidthCustom => 'Pasirinktas';
  @override
  String get comicWidthWindow => 'Visas langas';
  @override
  String get comicWidthHint => 'Siauresniame ekrane puslapiai jį užpildo.';
  @override
  String get comicAxisTitle => 'Puslapiai verčiami';
  @override
  String get comicAxisHorizontal => 'Horizontaliai';
  @override
  String get comicAxisVertical => 'Vertikaliai';
  @override
  String get comicDirectionTitle => 'Kryptis';
  @override
  String get comicDirectionLtr => 'Iš kairės į dešinę';
  @override
  String get comicDirectionRtl => 'Iš dešinės į kairę';
  @override
  String get comicSpreadsTitle => 'Dviejų puslapių skleidimas';
  @override
  String get comicSpreadsNever => 'Niekada';
  @override
  String get comicSpreadsWide => 'Plačiame ekrane';
  @override
  String get comicSpreadsAlways => 'Visada';
  @override
  String get comicCoverAloneTitle => 'Viršelis atskirai';
  @override
  String get comicCoverAloneHint =>
      'Pastumia poras vienu puslapiu, jei dvigubi puslapiai nesutampa.';
  @override
  String get comicRecognisedManga => 'Atpažintas kaip manga pagal ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Atpažintas kaip webtoon';
  @override
  String get comicRecognisedStrips => 'Jo puslapiai yra ilgos juostos';
  @override
  String get comicUseLibraryLook => 'Naudoti bibliotekos išvaizdą';
  @override
  String get comicUseDeviceLook =>
      'Naudoti iš išorės atidarytų komiksų išvaizdą';
  @override
  String get comicLookSubtitle => 'Puslapiai ar srautas, kryptis, tema';
  @override
  String comicPageLabel(int page) => '$page puslapis';
  @override
  String get comicCopyAreaLink => 'Kopijuoti nuorodą į šią sritį';
  @override
  String get annotationPictureHint =>
      'Paveikslėlis patenka į užrašą, išsaugotas '
      'priedų kataloge, su nuoroda atgal čia.';
  @override
  String get annotationPictureFailed =>
      'Šiai anotacijai paveikslėlio sukurti nepavyko.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalogai';
  @override
  String get shelfYourLibrary => 'jūsų biblioteka';
  @override
  String get featureOffCatalogs => 'Išjungta: tik pačios bibliotekos knygos';
  @override
  String get shelfAddCatalog => 'Pridėti katalogą';
  @override
  String get shelfNoCatalogs =>
      'Katalogų dar nėra. Pridėkite vieną, kad galėtumėte naršyti jo knygas.';
  @override
  String get catalogEdit => 'Redaguoti';
  @override
  String get catalogEditTitle => 'Katalogo redagavimas';
  @override
  String get catalogRemove => 'Pašalinti';
  @override
  String catalogRemoveTitle(String name) => 'Pašalinti „$name“?';
  @override
  String get catalogRemoveBody =>
      'Katalogas pašalinamas iš bibliotekos visuose įrenginiuose, o jo '
      'slaptažodis – iš šio. Jau atsisiųstos knygos lieka.';
  @override
  String get catalogAddressLabel => 'Katalogo adresas';
  @override
  String get catalogName => 'Pavadinimas';
  @override
  String get catalogPasswordNote =>
      'Slaptažodis lieka šiame įrenginyje, saugioje sistemos saugykloje. '
      'Katalogo pavadinimas, adresas ir naudotojas keliauja su biblioteka: '
      'kiti įrenginiai klausia tik slaptažodžio.';
  @override
  String get catalogTry => 'Išbandyti';
  @override
  String get catalogAdd => 'Pridėti';
  @override
  String get catalogPlainWarning =>
      'Adresas yra http://: slaptažodis ir knygos perduodami nešifruoti. Namų '
      'tinkle ar per VPN tai gerai.';
  @override
  String catalogFound(String title) => 'OPDS katalogas „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS katalogas „$title“. Prašo naudotojo ir slaptažodžio.';
  @override
  String get catalogNeedsCredentials =>
      'Katalogas prašo naudotojo ir slaptažodžio.';
  @override
  String get catalogCredentialsRefused =>
      'Katalogas nepriėmė šio naudotojo ir slaptažodžio.';
  @override
  String get catalogNotOpds => 'Šis adresas atsako, bet ne OPDS katalogu.';
  @override
  String get catalogNotFound => 'Šiuo adresu nieko nėra.';
  @override
  String get catalogUnreachable => 'Su katalogu susisiekti nepavyko.';
  @override
  String get catalogAddressEmpty => 'Įveskite katalogo adresą.';
  @override
  String get catalogAddressScheme =>
      'Adresas turi prasidėti http:// arba https://.';
  @override
  String get catalogAddressCredentials =>
      'Nerašykite naudotojo ir slaptažodžio adrese: jiems skirti atskiri '
      'laukai.';
  @override
  String get catalogAddressInvalid => 'Tai nėra interneto adresas.';
  @override
  String catalogPasswordTitle(String name) => '„$name“ slaptažodis';
  @override
  String catalogPasswordPrompt(String user) =>
      'Šiame įrenginyje dar nėra $user slaptažodžio. Jis liks čia, saugioje '
      'sistemos saugykloje.';
  @override
  String get catalogEnterPassword => 'Įvesti slaptažodį';
  @override
  String get catalogBack => 'Atgal';
  @override
  String get catalogSearchHint => 'Ieškoti kataloge';
  @override
  String get catalogEmpty => 'Čia nieko nėra.';
  @override
  String get catalogMoreFailed => 'Nepavyko įkelti kito puslapio.';
  @override
  String get catalogStateDrm => 'Apsaugota DRM: Niman jos atidaryti negali';
  @override
  String get catalogStateNoFormat =>
      'Nėra formato, kurį Niman galėtų atidaryti';
  @override
  String catalogDownloading(String percent) => 'Atsisiunčiama $percent%';
  @override
  String get catalogDownloadingUnknown => 'Atsisiunčiama…';
  @override
  String get catalogFormats => 'Formatas';
  @override
  String get catalogFormatNoOpen => 'Niman jo neatidaro';
  @override
  String catalogFromCatalog(String name) => 'Iš katalogo $name';
  @override
  String get catalogDownloadIntoLibrary => 'Atsisiųsti į biblioteką';
  @override
  String get tabShelf => 'Knygos';
  @override
  String get shelfInLibrary => 'Bibliotekoje';
  @override
  String shelfFromCatalog(String name) => 'iš $name';
  @override
  String get shelfFromACatalog => 'iš katalogo';
  @override
  String get shelfReading => 'Skaitoma';
  @override
  String get shelfAll => 'Visos';
  @override
  String get shelfFound => 'Rastos';
  @override
  String get shelfUnread => 'Neskaitytos';
  @override
  String get shelfRead => 'Perskaitytos';
  @override
  String get shelfComics => 'Komiksai';
  @override
  String get shelfKind => 'Formatas';
  @override
  String get shelfState => 'Skaitymo būsena';
  @override
  String get shelfRating => 'Įvertinimas';
  @override
  String get shelfRatingAny => 'Bet koks įvertinimas';
  @override
  String get shelfRated => 'Įvertintos';
  @override
  String get shelfUnrated => 'Neįvertintos';
  @override
  String shelfStarsAtLeast(int stars) => '$stars žvaigždutės ar daugiau';
  @override
  String shelfStars(int stars) => '$stars iš 5 žvaigždučių';

  @override
  String shelfChapters(int count) => '$count sk.';
  @override
  String get shelfWithReview => 'Su recenzija';
  @override
  String get shelfWithHighlights => 'Su paryškinimais';
  @override
  String get shelfOrigin => 'Kilmė';
  @override
  String get shelfOriginAny => 'Bet kokia kilmė';
  @override
  String get shelfInFolderOnly => 'Tik aplanke';
  @override
  String get shelfAuthor => 'Autorius';
  @override
  String get shelfAuthorAny => 'Bet kuris autorius';
  @override
  String get shelfSeries => 'Serija';
  @override
  String get shelfSeriesAny => 'Bet kuri serija';
  @override
  String get shelfFindName => 'Rasti vardą';
  @override
  String get shelfYourRating => 'Jūsų įvertinimas';
  @override
  String get shelfRatingHint =>
      'Dar kartą palieskite pasirinktą žvaigždutę, kad ją panaikintumėte';
  @override
  String get shelfReview => 'Atsiliepimas';
  @override
  String get shelfReviewHint => 'Ką apie ją manote?';
  @override
  String get shelfReviewWhere => 'Laikoma knygos anotacijų užrašo pradžioje';
  @override
  String shelfReadOn(String date) => 'Perskaityta $date';
  @override
  String get shelfMarkRead => 'Pažymėti kaip perskaitytą';
  @override
  String get shelfMarkUnread => 'Pažymėti kaip neskaitytą';
  @override
  String get shelfReadAgain => 'Skaityti iš naujo nuo pradžios';
  @override
  String get shelfBookDetails => 'Apie knygą';
  @override
  String get shelfVerdictFailed => 'Nepavyko įrašyti knygos užrašo';
  @override
  String get shelfSaveCopy => 'Išsaugoti kopiją…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Nepavyko $failed iš $total knygų';
  @override
  String get shelfTrashOff =>
      'Šiukšlinė išjungta: čia ištrintos knygos nebūtų galima susigrąžinti';
  @override
  String get shelfOpenPlace => 'Atverti vietą';
  @override
  String get shelfSearch => 'Ieškoti knygose';
  @override
  String get shelfSearchHint => 'Pavadinimas arba autorius';
  @override
  String get shelfSort => 'Rūšiuoti pagal';
  @override
  String get shelfSortLastRead => 'Paskutinis skaitymas';
  @override
  String get shelfSortUnread => 'Pirmiausia neskaitytos';
  @override
  String get shelfSortTitle => 'Pavadinimas';
  @override
  String get shelfSortAdded => 'Pridėjimo data';
  @override
  String get shelfSortChapters => 'Skyriai';
  @override
  String get shelfFilters => 'Filtrai';
  @override
  String get shelfClearFilters => 'Išvalyti filtrus';
  @override
  String get shelfNoBooks =>
      'Knygų dar nėra. Čia rodomi bibliotekos EPUB, PDF ir komiksai.';
  @override
  String get shelfNoMatch => 'Nė viena knyga neatitinka šių filtrų.';
  @override
  String get shelfLoadFailed => 'Nepavyko perskaityti knygų.';
  @override
  String get catalogStorageFull => 'Įrenginyje nebėra vietos.';
  @override
  String get catalogStorageFailed => 'Į bibliotekos aplanką rašyti negalima.';
  @override
  String get catalogDownloadNotBook => 'Katalogas neatsiuntė knygos.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ neatsisiųsta. $reason';
  @override
  String get booksFolderDefault => 'Knygos';
  @override
  String get unknownAuthorFolder => 'Nežinomas autorius';
  @override
  String get catalogDownloadFolderTitle => 'Atsisiuntimų aplankas';
  @override
  String get catalogDownloadFolderHint =>
      'Knygos patenka čia, kiekvienam autoriui po aplanką.';
  @override
  String get catalogReadOnline => 'Skaityti internetu';
  @override
  String get catalogPageNotPicture => 'Katalogas neatsiuntė paveikslėlio.';
  @override
  String get catalogPagesNotListed =>
      'Katalogas neatsiuntė šio komikso puslapių sąrašo.';
  @override
  String get catalogPublicTitle => 'Viešieji katalogai';
  @override
  String get catalogPublicAdded => 'Pridėta';
  @override
  String get catalogPublicGutenberg =>
      'Nemokamos viešojo domeno knygos daugeliu kalbų';
  @override
  String get catalogPublicTextos => 'Nemokama literatūros klasika ispanų kalba';
  @override
  String get catalogPublicWolneLektury =>
      'Nemokama lenkų literatūra ir mokyklinė lektūra';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formatas';
  @override
  String get convertHow => 'Kaip';
  @override
  String get convertWhere => 'Kur';
  @override
  String get convertHowBooks => 'Kaip, knygoms';
  @override
  String get convertHowFile => 'Vienas failas kiekvienam užrašui';
  @override
  String get convertHowFileDetail => 'Poaplankiai lieka tokie, kokie yra';
  @override
  String get convertHowBook => 'Viena knyga';
  @override
  String get convertHowBookDetail => 'Kiekvienas užrašas – skyrius';
  @override
  String get convertHowZip => 'Viskas viename zip faile';
  @override
  String get convertHowZipDetail => 'Vienas failas, kurį lengva išsiųsti';
  @override
  String get convertHowOnePdf => 'Vienas PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Kiekvienas užrašas naujame puslapyje, pirma turinys';
  @override
  String get convertReasonPdfTooLarge =>
      'Užrašai per dideli vienam PDF. Sukurkite zip.';
  @override
  String get convertPerChapterBooks => 'Aplankas kiekvienai knygai';
  @override
  String get convertWhereOutsideFiles =>
      'Naujame aplanke, jūsų pasirinktoje vietoje';
  @override
  String get convertWhereOutsideMixed =>
      'Tik užrašų failai; knygos ir tinklalapiai tampa bibliotekos užrašais';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Aplanke $folder · palieskite, kad pakeistumėte';
  @override
  String get convertWhereBeside => 'Šalia originalų';
  @override
  String get convertWhereBesideDetail =>
      'Kiekvienas rezultatas šalia savo failo';
  @override
  String convertLeftOut(String names) =>
      'Nėra ko konvertuoti, praleista: $names';
  @override
  String convertKindNotes(int n) => 'Užrašai: $n';
  @override
  String convertKindBooks(int n) => 'Knygos: $n';
  @override
  String convertKindPages(int n) => 'Tinklalapiai: $n';
  @override
  String get convertOriginalsStay => 'Originalai lieka savo vietoje.';
  @override
  String get convertCounting => 'Skaičiuojami užrašai…';
  @override
  String get convertNoNotes =>
      'Čia nėra užrašų, kuriuos būtų galima konvertuoti.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Nepavyko perskaityti failo.';
  @override
  String get convertReasonPrint => 'Nepavyko išspausdinti puslapio.';
  @override
  String get convertReasonOther => 'Su šiuo failu kažkas nepavyko.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stabdyti';
  @override
  String get convertStopping => 'Stabdoma…';
  @override
  String get convertPaused => 'Pristabdyta, kol programa veikia fone';
  @override
  String get convertPreparing => 'Ruošiama…';
  @override
  String get convertBusy => 'Kita konversija jau vykdoma.';
  @override
  String get convertReportDone => 'Konversija baigta';
  @override
  String get convertReportProblems => 'Kai kurie failai nebuvo konvertuoti';
  @override
  String get convertReportStopped => 'Konversija sustabdyta';
  @override
  String get convertReportNone => 'Nieko nekonvertuota';
  @override
  String convertReportConverted(int n) => 'Konvertuota: $n';
  @override
  String convertReportIn(String place) => 'Aplanke $place';
  @override
  String convertReportFailed(int n) => 'Nekonvertuota: $n';
  @override
  String convertReportNotReached(int n) => 'Nepasiekta: $n';
  @override
  String get convertReportDiskFull =>
      'Diskas pilnas, todėl likusi dalis nebuvo konvertuota.';
  @override
  String get convertReportNoEngine =>
      'PDF spausdinimo priemonės nebėra, todėl likusi dalis nebuvo '
      'konvertuota.';
  @override
  String get convertClose => 'Uždaryti';
  @override
  String get convertNeedsLibrary =>
      'Norėdami konvertuoti failus, atidarykite biblioteką.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Konvertuoti nepavyko: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Konvertuoti…';
  @override
  String get convertLibraryCommand => 'Konvertuoti biblioteką…';
  @override
  String get convertBookCommand => 'Konvertuoti knygą…';
  @override
  String get convertPageCommand => 'Konvertuoti tinklalapį…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Priedai';
  @override
  String get attachmentsManage => 'Tvarkyti priedus';
  @override
  String get attachmentsManageSubtitle =>
      'Visi bibliotekos failai su dydžiu ir užrašais, kuriuose jie naudojami';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? '$count failų, $size'
      : count % 10 == 1
      ? '$count failas, $size'
      : '$count failai, $size';
  @override
  String get attachmentsNone => 'Priedų dar nėra';
  @override
  String get attachmentsImages => 'Vaizdai';
  @override
  String get attachmentsAudio => 'Garsas';
  @override
  String get attachmentsDocuments => 'Dokumentai';
  @override
  String get attachmentsOther => 'Kita';
  @override
  String get attachmentsUnused => 'Nenaudojami';
  @override
  String get attachmentsDuplicates => 'Dublikatai';
  @override
  String attachmentUsedIn(int notes) => 'Naudojama užrašuose: $notes';
  @override
  String attachmentNotes(int notes) =>
      notes % 10 == 0 || (notes % 100 >= 11 && notes % 100 <= 19)
      ? '$notes užrašų'
      : notes % 10 == 1
      ? '$notes užrašas'
      : '$notes užrašai';
  @override
  String get attachmentNotUsed => 'Nenaudojama';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? '$count nenaudojamų failų, $size'
      : count % 10 == 1
      ? '$count nenaudojamas failas, $size'
      : '$count nenaudojami failai, $size';
  @override
  String get attachmentsUnusedNone => 'Visi failai naudojami';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteka dar skaitoma. Nenaudojami failai bus parodyti, kai '
      'skaitymas baigsis.';
  @override
  String get attachmentsUnusedBooks =>
      'Knygos, PDF ir komiksai čia niekada nerodomi.';
  @override
  String get attachmentNoUse => 'Naudojimo nerasta';
  @override
  String get attachmentsCheckFirst => 'Pirmiausia patikrinkite';
  @override
  String get attachmentsCheckFirstHint =>
      'Jokia nuoroda čia neveda, bet pavadinimas yra užrašo tekste.';
  @override
  String attachmentNamedIn(String note) => 'Paminėta užraše $note';
  @override
  String get attachmentNamedInTrash => 'Paminėta užraše, esančiame šiukšlinėje';
  @override
  String attachmentsTrashed(int count) => 'Perkelta į šiukšlinę: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? 'Visam laikui ištrinti $count failų ($size)?'
      : count % 10 == 1
      ? 'Visam laikui ištrinti $count failą ($size)?'
      : 'Visam laikui ištrinti $count failus ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Šioje bibliotekoje šiukšlinė išjungta, todėl failų nebus galima '
      'susigrąžinti. Senesnės užrašų versijos netikrinamos: kuri nors gali '
      'juos dar minėti.';
  @override
  String attachmentsKept(int count) => 'Palikta, nes naudojama: $count';
  @override
  String get attachmentsNotSaved =>
      'Nepavyko išsaugoti atverto užrašo, todėl niekas neperkelta.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 0 || (groups % 100 >= 11 && groups % 100 <= 19)
      ? '$groups grupių, galima atlaisvinti $size'
      : groups % 10 == 1
      ? '$groups grupė, galima atlaisvinti $size'
      : '$groups grupės, galima atlaisvinti $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Vienodo dydžio failai perskaitomi ir palyginami.';
  @override
  String get attachmentsDuplicatesFind => 'Rasti dublikatus';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Skaitomi failai: $done iš $total';
  @override
  String get attachmentsDuplicatesNone => 'Nė vienas failas nesikartoja';
  @override
  String attachmentIdentical(int count, String size) =>
      'Vienodi failai: $count, kiekvienas $size';
  @override
  String get attachmentKeepOne => 'Palikti vieną';
  @override
  String get attachmentsKeepOneHint =>
      'Užrašai, kuriuose naudojamos kitos kopijos, bus nukreipti į '
      'paliktąją, o kopijos bus perkeltos į šiukšlinę.';
  @override
  String get attachmentsStayTitle => 'Kai kurios kopijos lieka';
  @override
  String get attachmentUsedElsewhere => 'Naudojama ne užrašuose';
  @override
  String get attachmentNameUnsure => 'Šio pavadinimo ieškoti negalima';
  @override
  String get attachmentsUnusedUnread =>
      'Ne visus failus pavyko perskaityti, todėl negalima nustatyti, kurie '
      'nenaudojami. Niekas neperkelta.';
  @override
  String attachmentFrees(String size) => 'Atlaisvins $size';
  @override
  String get attachmentStayLink => 'Nepavyko pakeisti nuorodos į failą';
  @override
  String get attachmentStayNamed => 'Pavadinimas dar yra kažkuriame tekste';
  @override
  String get attachmentStayChanged => 'Tai jau nebe tas pats failas';
  @override
  String get attachmentStayFile => 'Failo perkelti nepavyko';
  @override
  String attachmentsUndoLeft(int count) => 'Nepavyko grąžinti: $count';
  @override
  String attachmentsUnread(int count) => 'Nepavyko perskaityti: $count';

  @override
  String get renameRulesTitle => 'Pervadinti pagal taisykles';

  @override
  String get renameRulesHint => 'Taisyklės taikomos iš viršaus žemyn.';

  @override
  String get renameRulesRecipe => 'Receptas';

  @override
  String get renameRulesRecipeDateFirst => 'Data pradžioje';

  @override
  String get renameRulesRecipeNumbered => 'Sunumeruota iš eilės';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autorius pradžioje';

  @override
  String get renameRulesRecipeNone => 'Be taisyklių';

  @override
  String get renameRulesRecipeSave => 'Išsaugoti kaip receptą';

  @override
  String get renameRulesRecipeDelete => 'Ištrinti receptą';

  @override
  String get renameRulesRuleClean => 'Išvalyti';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Didžiosios raidės';

  @override
  String get renameRulesRuleNumber => 'Numeravimas';

  @override
  String get renameRulesCleanUnderscores => 'Pabraukimai į tarpus';

  @override
  String get renameRulesCleanSpaces => 'Nereikalingi tarpai';

  @override
  String get renameRulesCleanCopies => 'Kopijų „(1)“';

  @override
  String get renameRulesCleanAccents => 'Diakritiniai ženklai';

  @override
  String get renameRulesDateFormat => 'Rašyti taip';

  @override
  String get renameRulesDateNone => 'Pašalinti';

  @override
  String get renameRulesPlace => 'Kur';

  @override
  String get renameRulesPlaceStart => 'Pradžioje';

  @override
  String get renameRulesPlaceEnd => 'Pabaigoje';

  @override
  String get renameRulesPlaceStay => 'Ten, kur yra';

  @override
  String get renameRulesCaseSentence => 'Pirmoji raidė didžioji';

  @override
  String get renameRulesCaseTitle => 'Kiekvienas Žodis Didžiąja';

  @override
  String get renameRulesCaseLower => 'viskas mažosiomis';

  @override
  String get renameRulesCaseUpper => 'VISKAS DIDŽIOSIOMIS';

  @override
  String get renameRulesFindBroken => 'Reiškinys nebaigtas: taisyklė laukia.';

  @override
  String get renameRulesTooSlow => 'Reiškinys trunka per ilgai: pakeiskite jį.';

  @override
  String get renameRulesNumberFrom => 'Pradėti nuo';

  @override
  String get renameRulesNumberDigits => 'Skaitmenys';

  @override
  String get renameRulesTwins => 'Jei du failai turėtų tą patį pavadinimą';

  @override
  String get renameRulesTwinsNumber => 'Pridėti 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Palikti seną pavadinimą';

  @override
  String get renameRulesTwinNumbered => 'Pavadinimas užimtas: sunumeruotas';

  @override
  String get renameRulesTwinLeft => 'Pavadinimas užimtas: nekeičiamas';

  @override
  String renameRulesLinksFollow(int count) =>
      'Nuorodos, kurios bus atnaujintos: $count';

  @override
  String get renameRulesNothing => 'Joks pavadinimas nesikeičia';

  @override
  String renameRulesDone(int count) => 'Pervadinta: $count';

  @override
  String get renameRulesUndoAll => 'Atšaukti viską';

  @override
  String get renameRulesUndone => 'Pavadinimai vėl tokie, kokie buvo.';

  @override
  String get renameRulesRules => 'Taisyklės';

  @override
  String get renameRulesExample => 'Pagal pavyzdį';

  @override
  String get renameRulesExampleHint =>
      'Parašykite vieną pavadinimą, kokio norite: „Niman“ ras jį '
      'duodančias taisykles.';

  @override
  String get renameRulesExampleAnother => 'Dar vienas pavyzdys';

  @override
  String get renameRulesExampleFound => 'Rastos taisyklės';

  @override
  String get renameRulesExampleNone =>
      'Jokia taisyklė neduoda šio pavadinimo: jis tik šiam failui.';

  @override
  String get renameRulesExampleEdit => 'Keisti taisykles';

  @override
  String get renameRulesEmpty =>
      'Taisyklių nėra: pasirinkite receptą arba pridėkite taisyklę.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => '„Niman“ serveris';
  @override
  String get srvPreview =>
      '„Niman“ serveris naujas: jis veikia, bet dar bandomas. Jūsų failai '
      'kaip visada lieka kiekviename įrenginyje; turėkite jų atsarginę kopiją.';
  @override
  String get srvAddress => 'Adresas arba nuoroda';
  @override
  String get srvAddressAbout =>
      'Jūsų serverio adresas arba gauta nuoroda: kvietimas arba kitame jūsų '
      'įrenginyje sukurta nuoroda.';
  @override
  String get srvContinue => 'Tęsti';
  @override
  String get srvSetupAbout =>
      'Šis serveris naujas. Paleidžiamas jis parodė sąrankos kodą: kas jį '
      'įves, taps serverio savininku.';
  @override
  String get srvSetupCode => 'Sąrankos kodas';
  @override
  String get srvYourName => 'Jūsų vardas, kokį mato kiti';
  @override
  String get srvRecoverAbout =>
      'Šis serveris jau naudojamas. Kad patektumėte su šiuo įrenginiu, '
      'sukurkite nuorodą kitame savo įrenginyje (Sinchronizavimas, „Jūsų '
      'įrenginiai“, „Pridėti įrenginį“) arba čia įveskite atkūrimo kodą.';
  @override
  String srvInvited(String from, String title) =>
      '$from bendrina su jumis „$title“';
  @override
  String get srvJoinMerges =>
      'Tai, kas yra šioje bibliotekoje, ir tai, kas yra serveryje, '
      'susijungia. Niekas neištrinama: jei failas skiriasi, renkatės jūs.';
  @override
  String get srvChooseLibrary => 'Kuri biblioteka';
  @override
  String get srvNewLibrary => 'Ši biblioteka, nauja serveryje';
  @override
  String srvCopiedLibrary(String path) =>
      'Bibliotekos kopija, kokia ji buvo: $path';
  @override
  String get srvRecoveryTitle => 'Atkūrimo kodas';
  @override
  String get srvRecoveryBody =>
      'Jūsų pastabos užšifruotos ir serveris negali jų atverti. Jei prarasite '
      'visus įrenginius, šis kodas yra vienintelis kelias atgal. Užrašykite '
      'jį ant popieriaus; kas jį turi, gali skaityti viską.';
  @override
  String get srvRecoveryKept => 'Kodas užrašytas';
  @override
  String get srvRecoveryAbout =>
      'Vienintelis kelias atgal, jei prarasite visus įrenginius';
  @override
  String get srvRecoveryMissing =>
      'Dar neužrašytas: be jo praradę įrenginius prarasite ir tai, kas yra '
      'serveryje';
  @override
  String get srvLinkQr => 'Nuoroda kaip QR kodas';
  @override
  String get srvRoleOwner => 'Savininkas';
  @override
  String get srvRoleOwnerAbout =>
      'Skaito, rašo ir sprendžia, kas dar dalyvauja';
  @override
  String get srvRoleEditor => 'Gali rašyti';
  @override
  String get srvRoleEditorAbout => 'Skaito ir keičia viską';
  @override
  String get srvRoleReader => 'Gali skaityti';
  @override
  String get srvRoleReaderAbout => 'Skaito ir nieko negali keisti';
  @override
  String get srvPeople => 'Žmonės';
  @override
  String srvYou(String name) => '$name (jūs)';
  @override
  String get srvThroughLibrary => 'iš bibliotekos';
  @override
  String get srvInvite => 'Pakviesti žmogų';
  @override
  String get srvInviteAbout => 'Nuoroda vienam žmogui, galioja tris dienas';
  @override
  String get srvInviteRole => 'Ką jam leidžiama?';
  @override
  String srvInviteTitle(String title) => 'Kvietimas į „$title“';
  @override
  String get srvInviteBody =>
      'Siųskite šią nuorodą vienam žmogui: ji veikia vieną kartą, per tris '
      'dienas. Ji įklijuojama programoje „Niman“: Sinchronizavimas, „Niman“ '
      'serveris.';
  @override
  String get srvChangeRole => 'Keisti, kas leidžiama';
  @override
  String srvRemovePersonTitle(String name) => 'Pašalinti $name?';
  @override
  String get srvRemovePersonBody =>
      'Nuo šiol šis žmogus negaus nieko naujo. Tai, ką jau turi savo '
      'įrenginiuose, ten ir lieka.';
  @override
  String get srvLeave => 'Palikti šią biblioteką';
  @override
  String get srvLeaveAbout =>
      'Ji nebesinchronizuojama su šiuo įrenginiu. Jūsų failai čia lieka.';
  @override
  String get srvDevices => 'Jūsų įrenginiai';
  @override
  String get srvDevicesAbout => 'Pridėkite kitą arba pašalinkite prarastą';
  @override
  String get srvThisDevice => 'Šis įrenginys';
  @override
  String get srvUnnamedDevice => 'Įrenginys be pavadinimo';
  @override
  String srvSeen(String when) => 'Paskutinį kartą čia: $when';
  @override
  String get srvAddDevice => 'Pridėti įrenginį';
  @override
  String get srvAddDeviceAbout =>
      'Nuoroda kitam jūsų įrenginiui, galioja pusvalandį';
  @override
  String get srvAddDeviceBody =>
      'Kitame įrenginyje atverkite „Niman“, Sinchronizavimas, „Niman“ '
      'serveris, ir įklijuokite šią nuorodą arba nukreipkite į ją kamerą. Ji '
      'suteikia prieigą prie visko, ką turite serveryje: niekam jos '
      'nesiųskite.';
  @override
  String get srvRemoveDevice => 'Pašalinti šį įrenginį';
  @override
  String get srvRemoveDeviceBody =>
      'Jis nebegalės sinchronizuotis, o jūsų raktai bus pakeisti. Gausite '
      'naują atkūrimo kodą: senasis nebegalios.';
  @override
  String get srvConnected => 'Prisijungta';
  @override
  String get srvNotConnected => 'Neprisijungta';
  @override
  String get srvSharedFolder => 'Bendrinamas katalogas';
  @override
  String get srvSharedNote => 'Bendrinama pastaba';
  @override
  String get srvShareAction => 'Bendrinti…';
  @override
  String get srvShare => 'Bendrinti';
  @override
  String srvShareTitle(String name) => 'Bendrinti „$name“?';
  @override
  String get srvShareFolderBody =>
      'Jis lieka savo vietoje jūsų bibliotekoje su viskuo, kas jame yra. Tada '
      'pakviesite žmones, kiekvieną skaityti arba rašyti.';
  @override
  String get srvShareNoteBody =>
      'Ji lieka savo vietoje jūsų bibliotekoje, o joje rodomi paveikslėliai '
      'keliauja kartu. Tada pakviesite žmones, kiekvieną skaityti arba rašyti.';
  @override
  String get srvUnshare => 'Nebebendrinti';
  @override
  String get srvUnshareAbout =>
      'Visi kiti praranda prieigą; tai, ką jie jau turi savo įrenginiuose, '
      'ten ir lieka. Jūsų bibliotekoje niekas nesikeičia.';
  @override
  String get srvPage => 'Serverio puslapis';
  @override
  String get srvPageAbout =>
      'Serverio būsena, statistika ir nuostatos naršyklėje';
  @override
  String get srvLiveTitle => 'Rašyti kartu tiesiogiai';
  @override
  String get srvLiveAbout =>
      'Kai pastaba atverta dviejose vietose, kiekvienas mato kito raides ir '
      'žymeklį';
  @override
  String srvLiveWith(String names) => 'Dabar čia: $names';
  @override
  String get srvReadOnly => 'Šią pastabą galite skaityti, bet ne keisti';
  @override
  String get srvPlainTitle => 'Skaitoma kopija serveryje';
  @override
  String get srvPlainAbout =>
      'Serveris failus įrašo ir į katalogą, kad juos būtų galima atverti ir '
      'pasidaryti atsarginę kopiją. Serverį prižiūrintis žmogus gali juos '
      'skaityti.';
  @override
  String get srvPlainOff =>
      'Katalogas ištrinamas iš serverio, o biblioteka gauna naują raktą.';
  @override
  String get srvVersions => 'Serveryje';
  @override
  String get srvVersionsAbout => 'Versijos iš visų įrenginių';
  @override
  String get srvDeleted => 'Ištrinta serveryje';
  @override
  String get srvDeletedAbout =>
      'Iš bet kurio įrenginio ištrinti failai, kuriuos galima susigrąžinti';
  @override
  String srvRestored(String path) => 'Atkurta: $path';
  @override
  String get srvEraseBody =>
      'Failas ir visos jo versijos ištrinami iš serverio, ir niekas negali jų '
      'susigrąžinti.';
  @override
  String get srvNothing => 'Čia nieko nėra';
  @override
  String get srvErrorOffline => 'Serveris neatsako.';
  @override
  String get srvErrorNoAccount =>
      'Serveris nepažįsta šio įrenginio arba jo nebepažįsta.';
  @override
  String get srvErrorLinkGone =>
      'Ši nuoroda jau panaudota arba per sena. Paprašykite kitos.';
  @override
  String get srvErrorWrongCode => 'Šis kodas negalioja arba nebegalioja.';
  @override
  String get srvErrorWrongRecovery => 'Tai nėra šio serverio atkūrimo kodas.';
  @override
  String get srvErrorAlreadySetUp => 'Šis serveris jau turi savininką.';
  @override
  String get srvErrorAlreadyIn => 'Jūs jau dalyvaujate.';
  @override
  String get srvErrorLastOwner =>
      'Turi būti bent vienas savininkas. Pirmiausia savininku padarykite ką '
      'nors kitą.';
  @override
  String get srvErrorCreating =>
      'Šiame serveryje bibliotekas gali pridėti tik savininkas. Paprašykite '
      'kvietimo.';
  @override
  String get srvErrorFull => 'Bibliotekai serveryje nebėra vietos.';
  @override
  String get srvErrorSharedAlready =>
      'Kažkas joje jau bendrinama. Pirmiausia nustokite tai bendrinti.';
  @override
  String get srvErrorRights => 'Čia jums to daryti neleidžiama.';
  @override
  String get srvErrorVersion =>
      'Programos ir serverio versijos per daug skiriasi. Atnaujinkite senesnę.';
  @override
  String get srvErrorNotAServer => 'Šiuo adresu nėra „Niman“ serverio.';
  @override
  String srvErrorOther(String why) => 'Nepavyko: $why';
  @override
  String get sealTitle => 'Šifravimas šiame įrenginyje';
  @override
  String get sealAbout =>
      'Šios bibliotekos failai šiame įrenginyje užšifruoti, ir juos atveria '
      'tik „Niman“ su slaptažodžiu.';
  @override
  String get sealAboutOthers =>
      'Kitos programos čia jų nebegali atverti, o failų ir katalogų '
      'pavadinimus vis dar galima perskaityti. Kiti jūsų įrenginiai ir '
      'serveris nesikeičia.';
  @override
  String get sealAboutForget =>
      'Be slaptažodžio niekas nebegalės atverti šių failų. Užsirašykite jį.';
  @override
  String get sealAboutLess =>
      'Valdikliai nerodo nieko iš šios bibliotekos, o priminimai nesako, apie '
      'ką jie.';
  @override
  String get sealAgain => 'Slaptažodis dar kartą';
  @override
  String get sealDiffer => 'Slaptažodžiai nesutampa.';
  @override
  String get sealShort => 'Naudokite bent 8 ženklus.';
  @override
  String get sealWrong => 'Tai ne tas slaptažodis.';
  @override
  String get sealKeep => 'Šiame įrenginyje atverti neklausiant';
  @override
  String get sealKeepAbout =>
      'Raktą saugo sistema. Kas gali naudotis šiuo įrenginiu, gali atverti '
      'biblioteką.';
  @override
  String get sealStart => 'Užšifruoti biblioteką';
  @override
  String get sealWorking => 'Šifruojami failai';
  @override
  String get sealOpening => 'Šalinamas šifravimas';
  @override
  String get sealWait =>
      'Palikite „Niman“ atvertą. Jei darbas nutrūktų, niekas neprarandama: '
      'jis bus tęsiamas kitą kartą atvėrus biblioteką.';
  @override
  String sealProgress(String done, String all) => '$done iš $all failų';
  @override
  String get sealDone => 'Biblioteka užšifruota.';
  @override
  String get sealUndone => 'Biblioteka nebeužšifruota.';
  @override
  String sealLeft(String files) =>
      'Šių failų pakeisti nepavyko, jie liko tokie, kokie buvo: $files';
  @override
  String sealAsk(String name) => '„$name“ užšifruota';
  @override
  String get sealOthers => 'Kitos bibliotekos';
  @override
  String get sealLock => 'Užrakinti dabar';
  @override
  String get sealLockAbout =>
      'Užveria biblioteką ir kitą kartą paprašo slaptažodžio';
  @override
  String get sealChange => 'Keisti slaptažodį';
  @override
  String get sealNew => 'Naujas slaptažodis';
  @override
  String get sealChanged => 'Slaptažodis pakeistas.';
  @override
  String get sealStop => 'Pašalinti šifravimą';
  @override
  String get sealStopAbout =>
      'Kas gali naudotis šiuo įrenginiu, vėl galės skaityti failus.';
  @override
  String get sealReminder => 'Priminimas';
  @override
  String get sealReminderAbout => 'Atverkite „Niman“, kad jį perskaitytumėte.';
  @override
  String get sealCopied =>
      'Tai skaitoma kopija: ką joje pakeisite, į biblioteką negrįš.';
  @override
  String srvOutside(String files) =>
      'Jo užrašai rodo failus, kurių jame nėra: $files. Tie, su kuriais juo '
      'dalijatės, jų nematytų.';
  @override
  String get srvBringIn => 'Perkelti juos į jį ir bendrinti';
  @override
  String get srvShareWithout => 'Bendrinti be jų';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ yra bendrinamas: visi jame esantys matys, ką ten perkelsite.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ yra bendrinamas: tai, ką iš jo iškelsite, dings tiems, su '
      'kuriais juo dalijatės.';
  // End of the sync server.
}
