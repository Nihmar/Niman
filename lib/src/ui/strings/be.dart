// The Belarusian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class BelarusianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'студзень',
    'люты',
    'сакавік',
    'красавік',
    'травень',
    'чэрвень',
    'ліпень',
    'жнівень',
    'верасень',
    'кастрычнік',
    'лістапад',
    'снежань',
  ];
  @override
  List<String> get monthNamesShort => const [
    'студ',
    'лют',
    'сак',
    'кра',
    'тра',
    'чэр',
    'ліп',
    'жні',
    'вер',
    'кас',
    'ліст',
    'снеж',
  ];
  @override
  List<String> get weekdayNames => const [
    'панядзелак',
    'аўторак',
    'серада',
    'чацвер',
    'пятніца',
    'субота',
    'недзеля',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'пан',
    'аўт',
    'сер',
    'чац',
    'пят',
    'суб',
    'нед',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Кошык';
  @override
  String get trashOpenTitle => 'Адкрыць кошык';
  @override
  String get trashUseTitle => 'Выкарыстоўваць кошык';
  @override
  String get trashSubtitle => 'Калі выключана, выдаленне канчатковае';
  @override
  String get trashAutoEmptyTitle => 'Аўтаачыстка кошыка';
  @override
  String get trashAutoEmptySubtitle =>
      'Старыя выдаленні знікаюць назаўжды пры адкрыцці бібліятэкі';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Ніколі'
      : switch ((days % 10, days % 100)) {
          (1, != 11) => '$days дзень',
          (2 || 3 || 4, < 12 || > 14) => '$days дні',
          _ => '$days дзён',
        };
  @override
  String get debugLogsTitle => 'Журналы адлагоджвання';
  @override
  String get debugLogsSubtitle => 'Фіксуе падзеі праграмы ў буферы памяці';
  @override
  String get lineNumbersTitle => 'Нумары радоў';
  @override
  String get lineNumbersSubtitle => 'Паказвае слупок нумараў радоў у рэдактары';
  @override
  String get readableLineLengthTitle => 'Зручная даўжыня радка';
  @override
  String get readableLineLengthSubtitle =>
      'Трымаць тэкст нататкі ў цэнтраванай калонцы замест усёй шырыні акна';
  @override
  String get noteColumnWidthTitle => 'Шырыня калонкі';
  @override
  String get noteColumnWidthSubtitle =>
      'Шырыня калонкі нататкі; 100% — прадвызначаная';
  @override
  String get keyboardOnOpenTitle => 'Клавіятура пры адкрыцці';
  @override
  String get keyboardOnOpenSubtitle =>
      'Паказвае клавіятуру адразу пры адкрыцці нататкі. Калі выключана — пры '
      'першым дотыку.';
  @override
  String get editorKindSource => 'Markdown-крэйс';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Тэкст з яго сімваламі, напрыклад # і **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Адфарматаваны тэкст, рэдагуецца на месцы';
  @override
  String get editorKindLastOn =>
      'Прынамсі адзін рэдактар павінен заставацца ўключаным';
  @override
  String get settingsFolderToCreate => 'стварыць';
  @override
  String get settingsFolderOnUse =>
      'Папка, якой няма, ствараецца пры першым выкарыстанні.';
  @override
  String get settingsFolderIsFile => 'Ёсць файл з такой назвай';
  @override
  String get settingsFolderUnreadable => 'Немагчыма прачытаць';
  @override
  String get settingsSearchHint => 'Пошук налад';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 наладу знойдзена' : '$count наладаў знойдзена';
  @override
  String get settingsSearchNothing =>
      'Няма налады з такой назвай. Паспрабуйце карацейшае слова або адкрыйце:';
  @override
  String get settingsSearchFeaturesHint => 'Усё, што можна ўключыць';
  @override
  String get settingsWordsThemes =>
      'цёмны, светлы, цёмная тэма, начны рэжым, ноч, колеры';
  @override
  String get settingsWordsTextSize =>
      'вялікі тэкст, дробны тэкст, маштаб, павялічыць, большыя літары';
  @override
  String get settingsWordsSpelling =>
      'арфаграфія, правапіс, памылкі, апіскі, чырвонае падкрэсліванне';
  @override
  String get settingsWordsSync =>
      'рэзервовая копія, воблака, пароль, уліковы запіс, іншыя прылады';
  @override
  String get settingsWordsShortcuts =>
      'клавішы, гарачыя клавішы, спалучэнні клавіш, клавіятура';
  @override
  String get settingsWordsFolders => 'шлях, размяшчэнне, дзе захоўваюцца файлы';
  @override
  String get settingsWordsClock => 'гадзіннік, гадзіна';
  @override
  String get settingsWordsTray => 'згарнуць, фон, значок, кнопка закрыцця';
  @override
  String get settingsWordsFeatures =>
      'гатовы набор, уключыць, выключыць, схаваць, спрасціць';
  @override
  String get settingsWordsAbout =>
      'пра праграму, версія, інфармацыя, даведка, паведаміць пра праблему';
  @override
  String get settingsWordsProperties => 'метаданыя, загаловак, палі';
  @override
  String get settingsWordsOcr => 'сканаваць, фота, тэкст з малюнкаў';
  @override
  String get settingsWordsTranscription =>
      'голас, дыктоўка, маўленне ў тэкст, запіс';
  @override
  String get settingsWordsTrash => 'аднавіць, выдаленыя нататкі, старыя версіі';
  @override
  String get settingsWordsReminders => 'апавяшчэнні, папярэджанні, будзільнік';
  @override
  String get settingsWordsNavigation =>
      'ніжняя панэль, укладкі, меню, пачатковая старонка';
  @override
  String get settingsWordsStudy =>
      'карткі, інтэрвальнае паўтарэнне, калоды, паўтарэнне';
  @override
  String get settingsWordsIndex =>
      'выправіць, адсутныя нататкі, пошук не знаходзіць';
  @override
  String get settingsWordsDictionaries =>
      'значэнне, вызначэнне, знайсці слова, слоўнікавы запас';
  @override
  String get settingsToggleOn => 'Укл.';
  @override
  String get settingsToggleOff => 'Выкл.';
  @override
  String settingTurnOnFirst(String setting) => 'Спачатку ўключыце «$setting»';
  @override
  String get switchToWysiwygTooltip => 'Пераключыць на WYSIWYG-рэдактар';
  @override
  String get switchToSourceTooltip => 'Пераключыць на Markdown-крэйс';
  @override
  String get switchToSourceLabel => 'Крыніца';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Выгляд і чытанне';
  @override
  String get settingsSectionEditor => 'Рэдактар';
  @override
  String get settingsEditorLook => 'Выгляд рэдактара';
  @override
  String get settingsEditorTidy => 'Парадак у Markdown';
  @override
  String get settingsSectionReminders => 'Напамінні';
  @override
  String get keyboardShortcutsTitle => 'Комбінацыі клавіш';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Бібліятэка $name';
  @override
  String get settingsGroupLibraryHint =>
      'дзейнічае толькі для гэтай бібліятэкі';
  @override
  String get settingsGroupAppHint => 'дзейнічае для ўсіх бібліятэк';
  @override
  String get settingsAreaGeneral => 'Агульныя';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Мова, вобласць апавяшчэнняў, абнаўленні' : 'Мова, абнаўленні';
  @override
  String get settingsAreaHelp => 'Даведка і інфармацыя';
  @override
  String get settingsHelpHint =>
      'Каманды, шпаргалка па Markdown, журнал змен, дыягностыка';
  @override
  String get settingsAppearanceHint => 'Тэкст, кнігі, коміксы';
  @override
  String get settingsSectionDiagnostics => 'Дыягностыка';
  @override
  String get settingsAreaJournal => 'Дзённік і каляндар';
  @override
  String get settingsJournalHint => 'Запісы, падзеі, напаміны';
  @override
  String get settingsAreaIndex => 'Індэкс і пошук';
  @override
  String get settingsIndexHint => 'PDF і кнігі, выпраўленне індэкса';
  @override
  String get settingsSectionSearchMisses => 'Калі пошук не знаходзіць нататку';
  @override
  String get reindexSubtitle =>
      'Зноў чытае нататкі з дыска. Паспрабуйце спачатку гэта.';
  @override
  String get rebuildIndexSubtitle => 'Пачынае з нуля. Нататкі не змяняюцца.';
  @override
  String get settingsAreaTransfer => 'Імпарт, пераўтварэнне, экспарт';
  @override
  String get settingsSectionImport => 'Імпарт';
  @override
  String get settingsSectionConvert => 'Пераўтварэнне';
  @override
  String get settingsSectionCalendars => 'Календары';
  @override
  String get settingsScopeDevice => 'толькі на гэтай прыладзе';
  @override
  String get settingsScopeLibrary => 'для гэтай бібліятэкі, на ўсіх прыладах';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Папкі і шляхі';
  @override
  String get settingsAreaTrashHistory => 'Кошык і гісторыя';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Патрэбная падлучаная фізічная клавіятура';
  @override
  String get settingsSectionUpdates => 'Абнаўленні';
  @override
  String get autoUpdateTitle => 'Аўтаматычныя абнаўленні';
  @override
  String get autoUpdateSubtitle =>
      'Правяраць GitHub Releases пры запуску і кожныя 6 гадзін';
  @override
  String get checkForUpdatesTitle => 'Праверыць абнаўленні';
  @override
  String updateAvailableMessage(Object version) =>
      'Даступная версія Niman $version';
  @override
  String get updateUpToDate => 'У вас апошняя версія Niman';
  @override
  String get updateNoneFound => 'Новай версіі пакуль не знойдзена';
  @override
  String get updateCheckFailed => 'Не ўдалося праверыць абнаўленні';
  @override
  String get updateInstallerStarted => 'Усталёўшчык запушчаны';
  @override
  String updateDownloading(Object percent) => 'Спампоўка… $percent%';
  @override
  String get updateLater => 'Пазней';
  @override
  String get updateInstallPermissionTitle => 'Дазвольце ўсталяваць абнаўленне';
  @override
  String get updateInstallPermissionBody =>
      'Android пытаецца адзін раз, перш чым Niman зможа ўсталёўваць свае '
      'абнаўленні. Уключыце «Дазволіць з гэтай крыніцы» для Niman і '
      'вярніцеся: усталяванне пойдзе далей.';
  @override
  String get updateOpenSettings => 'Адкрыць налады';
  @override
  String get updateInstallerFailed => 'Не ўдалося адкрыць усталёўшчык';
  @override
  String get updateInstallPermissionMissing =>
      'Абнаўленне нельга ўсталяваць, пакуль Niman не мае дазволу '
      'ўсталёўваць праграмы. Спампаваны файл захаваны: «Спампаваць» '
      'усталюе яго без паўторнай загрузкі.';
  @override
  String get updateReleasePage => 'Старонка выпуску';
  @override
  String get updateTestingBuild =>
      'Тэставыя зборкі не абнаўляюцца самі: наступную ўсталюйце ўручную.';
  @override
  String get updateFromAppStore => 'App Store абнаўляе Niman.';
  @override
  String get updateFromReleasePage =>
      "На камп'ютары Niman не абнаўляецца сам: спампуйце новую версію з "
      'GitHub і ўсталюйце яе так, як гэтую.';
  @override
  String get settingsSpellCheckTitle => 'Праверка арфаграфіі';
  @override
  String get settingsSpellCheckSubtitle =>
      'Падсвечвае арфаграфічныя памылкі падчас уводу.';
  @override
  String get spellCheckDictionaryTitle => 'Словнік';
  @override
  String get spellCheckDictionarySystem => 'Сістэмны па змаўчанні';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Выбар словнікаў';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Абярыце ўсе мовы, на якіх напісана бібліятэка. Слоў праходзіць, калі '
      'яго пазнае хаця б адзін абраны словнік; без выбару — мова сістэмы.';
  @override
  String get spellCheckNoDictionaries =>
      'Словнікі не знойдзены ў гэтай сістэме.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Праверка арфаграфіі';
  @override
  String get spellCheckTitle => 'Арфаграфія';
  @override
  String get spellCheckEmpty => 'Арфаграфічных памылак няма.';
  @override
  String get spellLanguageLabel => 'Мова гэтай нататкі';
  @override
  String get spellLanguageAuto => 'Мовы бібліятэкі';
  @override
  String get spellLanguageMissing =>
      'Няма слоўніка для гэтай мовы: нататка не правяраецца.';
  @override
  String get spellCheckUnavailable => 'hunspell не ўсталяваны ў гэтай сістэме.';
  @override
  String get spellCheckNoSuggestions => 'Няма прапаноў';
  @override
  String spellCheckCount(int count) => '$count для прагляду';
  @override
  String spellCheckLine(int line) => 'радок $line';
  @override
  String get addWordToDictionary => 'Дадаць у слоўнік';
  @override
  String get spellCheckIgnore => 'Ігнараваць';

  @override
  String indentWidthValue(int spaces) => '$spaces прабелы';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Святлівасць';
  @override
  String get themeBrightnessSubtitle => 'Светлая, цёмная або налады прыбора';
  @override
  String get themeBrightnessSystem => 'Сістэма';
  @override
  String get themeBrightnessDay => 'Светлая';
  @override
  String get themeBrightnessNight => 'Цёмная';
  @override
  String get themeTitle => 'Тэма';
  @override
  String get themePaletteSystem => 'Сістэма';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Тэмы';
  @override
  String get themesInUse => 'Ужываецца';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Новая тэма';
  @override
  String get themeNewName => 'Назва';
  @override
  String get themeNewStartFrom => 'Пачаць з';
  @override
  String get themeNewRandom => 'Выпадковыя колеры';
  @override
  String get themeNameTaken => 'Тэма з такой назвай ужо ёсць';
  @override
  String themeDeleteBody(String name) =>
      'Выдаліць «$name»? Яго колеры знікнуць назаўсёды.';
  @override
  String get themeDuplicate => 'Дубляваць';
  @override
  String get themeMenuTooltip => 'Дзеянні з тэмай';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Змяніць';
  @override
  String get themeEditorTitle => 'Змяніць тэму';
  @override
  String get themeEditorChrome => 'Інтэрфейс';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Спісы заданняў (todo.txt)';
  @override
  String get themeEditorCalendar => 'Каляндар';
  @override
  String get calendarNewEvent => 'Новая падзея';
  @override
  String get calendarAdd => 'Дадаць';
  @override
  String get calendarEndOptional => 'Канец неабавязковы';
  @override
  String get calendarRemindMe => 'Напомніць';
  @override
  String calendarRemindBefore(int minutes) => '$minutes хв. раней';
  @override
  String get calendarLinePreview => 'Радок, як ён будзе запісаны';
  @override
  String get calendarAddEvent => 'Дадаць падзею';
  @override
  String get calendarOpenInFile => 'Адкрыць у calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Напамін у $time';
  @override
  String get calendarEndsNever => 'Ніколі не заканчваецца';
  @override
  String calendarEndsOn(String date) => 'Заканчваецца $date';
  @override
  String get calendarSkipAction => 'Прапусціць';
  @override
  String get calendarScopeEditTitle => 'Рэдагаваць падзею, якая паўтараецца';
  @override
  String get calendarScopeDeleteTitle => 'Выдаліць падзею, якая паўтараецца';
  @override
  String get calendarScopeThis => 'Гэта падзея';
  @override
  String get calendarScopeFollowing => 'Гэта і наступныя падзеі';
  @override
  String get calendarScopeAll => 'Усе падзеі';
  @override
  String get calendarEventDay => 'Дзень';
  @override
  String get journalCalendarTitle => 'Каляндар';
  @override
  String get journalCalendarNewTabTitle => 'Адкрываць запісы ў новай укладцы';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Запіс, адкрыты з календара, атрымлівае ўласную ўкладку замест '
      'таго, каб заняць месца адкрытай нататкі. На тэлефоне ўсе нататкі '
      'і так застаюцца адкрытымі.';
  @override
  String get journalEventTimesTitle => 'Час падзей';
  @override
  String get journalEventTimesSubtitle =>
      'Як запісана ў файле або як гадзіннік у вашай зоне';
  @override
  String get journalEventTimesWritten => 'Як запісана';
  @override
  String get journalEventTimesClock => 'Гадзіннік';
  @override
  String get themeEditorRolesHint =>
      'Кожны колер названы так, як яго называе файл экспарту';
  @override
  String get themeEditorDiscardTitle => 'Адмяніць змены';
  @override
  String get themeEditorDiscardBody => 'Колеры, якія вы змянілі, не захаваны';
  @override
  String get themeEditorDiscard => 'Адмяніць';
  @override
  String get themeEditorBadColor => 'Выкарыстайце #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Экспарт';
  @override
  String themeExportDone(String where) => 'Тэма экспартавана ў $where';
  @override
  String themeFileFailed(String error) => 'Тэму не ўдалося перанесці: $error';
  @override
  String get themeImport => 'Імпарт';
  @override
  String get themeImportInvalid => 'Гэты файл не з’яўляецца тэмай Niman';
  @override
  String themeImportVersion(int version) =>
      'Гэта тэма з больш новай версіі Niman (версія $version)';
  @override
  String themeImportBadRole(String role) => 'Файл не дае колер для «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Памер тэксту інтэрфейсу';
  @override
  String get uiTextScaleSubtitle =>
      'Дрэва, укладкі ды дыялогі; над наладамі сістэмы';
  @override
  String get noteTextScaleTitle => 'Памер тэксту заўваг';
  @override
  String get noteTextScaleSubtitle =>
      'Рэдактар і прагляд заўсёды сінхранізаваны';
  @override
  String get sourceFontTitle => 'Шрыфт рэдактара зыходнага тэксту';
  @override
  String get sourceFontSubtitle =>
      'Гарнітура, якой набрана панэль зыходнага тэксту; прагляд захоўвае '
      'ўласную гарнітуру нататкі';
  @override
  String get sourceFontMonospace => 'Манашырынны';
  @override
  String get sourceFontSansSerif => 'Без засечак';
  @override
  String get sourceFontSerif => 'З засечкамі';
  @override
  String get epubLookTitle => 'Выгляд кніг';
  @override
  String get epubLookSubtitle =>
      'Тэма, шрыфт і памер тэксту кніг EPUB, асобна ад нататак';
  @override
  String get epubSameAsApp => 'Як у праграме';
  @override
  String get epubFontTitle => 'Шрыфт';
  @override
  String get epubFontSerif => 'З засечкамі';
  @override
  String get epubFontSans => 'Без засечак';
  @override
  String get epubFontMono => 'Монашырынны';
  @override
  String get epubTextSizeTitle => 'Памер тэксту';
  @override
  String get epubScopeThis => 'Гэта кніга';
  @override
  String get epubScopeAll => 'Усе кнігі';
  @override
  String get epubScopeThisHint => 'Змененае тут датычыцца толькі гэтай кнігі';
  @override
  String get epubScopeAllHint => 'Для кніг без уласных налад';
  @override
  String get epubUseSharedLook => 'Ужыць значэнні ўсіх кніг';
  @override
  String get epubThemeForAll => 'Гэта ўкладка датычыцца ўсіх кніг';
  @override
  String get epubTwoPagesTitle => 'Дзве старонкі на шырокім экране';
  @override
  String get epubHyphenateTitle => 'Перанос слоў';
  @override
  String get epubHyphenateMissing => 'Няма для мовы гэтай кнігі';
  @override
  String get epubIndentTitle => 'Водступ першага радка';
  @override
  String get epubWeightTitle => 'Таўшчыня тэксту';
  @override
  String get epubWeightOnlyLiterata => 'Толькі з Literata';
  @override
  String get epubTabText => 'Тэкст';
  @override
  String get epubTabParagraphs => 'Абзацы';
  @override
  String get epubTabPage => 'Старонка';
  @override
  String get epubLetterSpacingTitle => 'Прамежак паміж літарамі';
  @override
  String get epubWordSpacingTitle => 'Прамежак паміж словамі';
  @override
  String get epubLineSpacingTitle => 'Міжрадковы інтэрвал';
  @override
  String get epubParagraphSpacingTitle => 'Прамежак паміж абзацамі';
  @override
  String get epubMarginTitle => 'Палі';
  @override
  String get epubColumnAsNotes => 'Як у нататках';
  @override
  String get epubJustifyTitle => 'Выраўноўванне па шырыні';
  @override
  String get epubSpacingNone => 'Няма';
  @override
  String get epubResetTab => 'Скінуць гэтую ўкладку';
  @override
  String get epubColumnFull => 'Тэкст ужо займае ўвесь экран';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % кнігі · раздзел $chapter з $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Раздзел ≈ $chapter · Кніга ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes хв' : '$hours гадз $minutes хв';
  @override
  String get epubProgressShowBook => 'Паказаць прагрэс у кнізе';
  @override
  String get epubProgressShowTime => 'Паказаць час, які застаўся';
  @override
  String get epubProgressShowChapter => 'Паказаць прагрэс у раздзеле';
  @override
  String get epubMoreTooltip => 'Яшчэ для гэтай кнігі';

  @override
  String get epubEditAction => 'Рэдагаваць тэкст';

  @override
  String get epubEditFromHere => 'Рэдагаваць адсюль';

  @override
  String get epubEditPreviousChapter => 'Папярэдні раздзел';

  @override
  String get epubEditNextChapter => 'Наступны раздзел';

  @override
  String get epubEditChecking =>
      'Правяраецца, ці можна рэдагаваць гэтую кнігу…';

  @override
  String get epubEditNeedsLibrary =>
      'Дадайце кнігу ў бібліятэку, каб рэдагаваць яе.';

  @override
  String get epubEditProtected =>
      'Гэтая кніга абароненая (DRM): яе нельга рэдагаваць.';

  @override
  String get epubEditSigned =>
      'Гэтая кніга падпісана выдаўцом: змяненне пашкодзіць подпіс.';

  @override
  String get epubEditUnsupportedZip =>
      'Файл гэтай кнігі ўладкаваны так, што яго нельга бяспечна перазапісаць.';

  @override
  String get epubEditNotABook => 'Гэты файл не з’яўляецца кнігай EPUB.';

  @override
  String get epubEditUnreadable =>
      'Гэтую кнігу не ўдалося прачытаць для праверкі.';

  @override
  String epubEditLocked(String reason) => 'Толькі для чытання: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Гэты раздзел нельга рэдагаваць: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Няма змяненняў'
      : count % 10 == 1 && count % 100 != 11
      ? 'Змяніўся $count абзац'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Змянілася $count абзацы'
      : 'Змянілася $count абзацаў';

  @override
  String get epubEditDraftKept => 'Чарнавік захаваны на гэтай прыладзе';

  @override
  String epubEditStrip(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Трэба захаваць: $count абзац'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Трэба захаваць: $count абзацы'
      : 'Трэба захаваць: $count абзацаў';

  @override
  String get epubEditStripMerged =>
      'Кніга змянілася пасля таго, як вы напісалі гэтыя змены. Іх ужылі '
      'паўторна там, дзе тэкст супадае.';

  @override
  String get epubEditContinue => 'Працягнуць рэдагаванне';

  @override
  String get epubEditDiscard => 'Адмяніць';

  @override
  String get epubEditDiscardTitle => 'Адмяніць змены?';

  @override
  String get epubEditDiscardBody =>
      'Незахаваныя змены гэтай кнігі будуць страчаныя. Гэта нельга адмяніць.';

  @override
  String epubEditUnplacedBanner(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Не ўдалося змясціць у змененую кнігу: $count ваш абзац'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Не ўдалося змясціць у змененую кнігу: $count вашы абзацы'
      : 'Не ўдалося змясціць у змененую кнігу: $count вашых абзацаў';

  @override
  String get epubEditShow => 'Паказаць';

  @override
  String get epubEditUnplacedTitle => 'Абзацы, якія не ўдалося змясціць';

  @override
  String get epubEditUnplacedBody =>
      'Кніга змянілася пасля таго, як вы напісалі гэта. Яны захоўваюцца тут, '
      'пакуль вы не пакладзяце іх на месца або не закрыеце.';

  @override
  String get epubEditCopy => 'Капіяваць';

  @override
  String get epubEditDismiss => 'Зачыніць';

  @override
  String get epubEditBookChanged =>
      'Кніга змянілася на дыску пасля адкрыцця. Яе чытаюць нанова.';

  @override
  String get epubEditLoadFailed =>
      'Не ўдалося адкрыць гэты раздзел для рэдагавання.';

  @override
  String epubEditEditorLabel(String chapter) => 'Рэдагаванне: $chapter';

  @override
  String get epubEditLineBreak => 'Разрыў радка ў абзацы';

  @override
  String get epubEditNewParagraph => 'Новы абзац';

  @override
  String get epubEditLeaveTitle => 'Выйсці з незахаванымі зменамі?';

  @override
  String get epubEditLeaveBody =>
      'Вашы змены яшчэ не захаваны ў кнізе. Пакіньце іх чарнавіком на гэтай '
      'прыладзе, каб працягнуць пазней, або адмяніце іх: гэта нельга вярнуць.';

  @override
  String get epubEditLeaveKeep => 'Пакінуць чарнавік і выйсці';

  @override
  String get epubEditPreviousChange => 'Папярэдняя змена';

  @override
  String get epubEditNextChange => 'Наступная змена';

  @override
  String get epubEditNoChangeToShow =>
      'У тэксце няма чаго паказаць: засталіся толькі выдаленыя вамі абзацы.';

  @override
  String get epubEditReadTooltip =>
      'Назад да чытання. Вашы змены застаюцца чарнавіком на гэтай прыладзе.';

  @override
  String get epubEditSaveTooltip =>
      'Праглядзіце змены, потым захавайце іх у кнізе';

  @override
  String get epubEditCancelTooltip =>
      'Выйсці з рэдактара. Калі ёсць змены, вы самі выбіраеце, што з імі '
      'рабіць.';

  @override
  String get epubReplaceTitle => 'Замяніць у кнізе';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Вынікі: $hits · раздзелы: $chapters';

  @override
  String epubReplaceChosen(int count) => 'выбрана: $count';

  @override
  String get epubReplaceChooseAll => 'Выбраць усе вынікі';

  @override
  String get epubReplaceScope =>
      'Пошук вядзецца ў загалоўках, абзацах, пунктах спісаў, цытатах і '
      'зносках, але не ў табліцах і кодзе.';

  @override
  String epubReplaceButton(int count) => 'Замяніць выбраныя ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '«$before» стане «$after»';

  @override
  String epubReplaceDone(int count) => 'Заменена: $count.';

  @override
  String epubReplaceLeft(int count) => 'Не заменена: $count';

  @override
  String get epubReplaceWhyLocked => 'у тэксце, які нельга рэдагаваць';

  @override
  String get epubReplaceWhyChanged => 'тэкст тым часам змяніўся';

  @override
  String get epubReplaceWhyEmpties => 'ад абзаца нічога не засталося б';

  @override
  String get epubReplaceWhyLink => 'спасылка засталася б без тэксту';

  @override
  String get epubReplaceWhyUnwritable => 'словы нельга туды запісаць';

  @override
  String get epubReplaceWhyUnopened => 'не ўдалося адкрыць раздзел';

  @override
  String get epubLockBytes => 'яго тэкст нельга запісаць назад байт у байт';

  @override
  String get epubLockNotXml => 'раздзел няправільна сфарміраваны';

  @override
  String get epubLockNoBody => 'у раздзеле няма асноўнай часткі';

  @override
  String get epubLockNotTraced => 'не ўдалося знайсці яго месца ў кнізе';

  @override
  String get epubLockSeveralElements =>
      'ён складаецца з некалькіх элементаў кнігі';

  @override
  String get epubLockMergedCells => 'табліца з аб’яднанымі ячэйкамі';

  @override
  String get epubLockNestedTable => 'табліца ўнутры табліцы';

  @override
  String get epubLockUnevenRows =>
      'табліца, радкі якой маюць розную колькасць ячэек';

  @override
  String get epubLockSvg => 'вектарны малюнак';

  @override
  String get epubLockFormula => 'формула';

  @override
  String get epubLockForeign => 'у ім ёсць элемент, які тэкст не можа захаваць';

  @override
  String get epubLockMissingPicture => 'малюнак, якога няма ў кнізе';

  @override
  String get epubLockCode => 'код';

  @override
  String get epubLockTerm => 'тэрмін са спісу азначэнняў';

  @override
  String get epubLockCallout => 'выноска або дыяграма';

  @override
  String get epubLockTextAfterList => 'словы пасля ўкладзенага спісу';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML-блок';

  @override
  String get epubLockLinkDefinition => 'вызначэнне спасылкі';

  @override
  String get epubLockColumns => 'калонкі';

  @override
  String get epubLockAppBlock => 'блок, які кніга не можа ўтрымліваць';

  @override
  String get epubLockContents => 'змест кнігі';

  @override
  String epubFailNotStorable(String what) =>
      'Кніга не можа захаваць гэта: $what.';

  @override
  String get epubFailNoteAdded =>
      'Нельга дадаць зноску: зноскі раздзела належаць усёй кнізе.';

  @override
  String get epubFailNoteStillCited =>
      'Тэкст зноскі выдалілі, калі раздзел яшчэ спасылаецца на яе.';

  @override
  String get epubFailDanglingNote => 'Ёсць спасылка на зноску, якой не існуе.';

  @override
  String get epubFailTableColumns =>
      'Калонкі табліцы нельга дадаваць або выдаляць.';

  @override
  String get epubFailTableAlignment =>
      'Для калонак табліцы нельга задаць выраўноўванне.';

  @override
  String get epubFailTaskBox =>
      'Нельга дадаць сцяжок да пункта спісу або прыбраць яго.';

  @override
  String get epubFailKindChange => 'Блок нельга зрабіць блокам такога тыпу.';

  @override
  String get epubFailNoPlace => 'У раздзеле няма месца для гэтага блока.';

  @override
  String get epubFailFormatting => 'Фарматаванне гэтага абзаца нельга змяніць.';

  @override
  String get epubFailRunsMerge =>
      'Пасля выдалення тэкст па абодва бакі ад яго зліўся б у адзін абзац.';

  @override
  String get epubFailItemShape =>
      'Пункт спісу або зноска могуць утрымліваць толькі адзін блок.';

  @override
  String get epubFailEmptyChapter => 'У раздзеле не засталося б тэксту.';

  @override
  String get epubFailUnreadable => 'Блок кнігі не ўдалося бяспечна прачытаць.';

  @override
  String get epubFailMismatch =>
      'Раздзел не чытаўся б назад так, як быў напісаны.';

  @override
  String get epubFailMalformed => 'Раздзел быў бы няправільна сфарміраваны.';

  @override
  String get epubEditElsewhere => 'Гэтая кніга рэдагуецца ў іншым месцы.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Змяніўся $count абзац у «$book»'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Змянілася $count абзацы ў «$book»'
      : 'Змянілася $count абзацаў у «$book»';

  @override
  String get epubReviewWorking => 'Чытаюцца вашы змены…';

  @override
  String get epubReviewKindChanged => 'Зменена';

  @override
  String get epubReviewKindReformatted => 'Фарматаванне зменена';

  @override
  String get epubReviewKindAdded => 'Дададзена';

  @override
  String get epubReviewKindRemoved => 'Выдалена';

  @override
  String get epubReviewKindMoved => 'Перамешчана';

  @override
  String get epubReviewBefore => 'Было';

  @override
  String get epubReviewAfter => 'Стала';

  @override
  String get epubReviewUndo => 'Адрабіць гэту змену';

  @override
  String epubReviewHintFollow(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Абноўліваецца $count пазнака ў вашых нататках'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Абноўліваюцца $count пазнакі ў вашых нататках'
      : 'Абноўліваюцца $count пазнак у вашых нататках';

  @override
  String epubReviewHintLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count пазнака застаецца ў сваёй нататцы, але ў кнізе для яе больш '
            'няма месца'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count пазнакі застаюцца ў сваіх нататках, але ў кнізе для іх больш '
            'няма месца'
      : '$count пазнак застаюцца ў сваіх нататках, але ў кнізе для іх больш '
            'няма месца';

  @override
  String epubReviewHighlights(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count вылучэнне ідзе за тэкстам'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count вылучэнні ідуць за тэкстам'
      : '$count вылучэнняў ідуць за тэкстам';

  @override
  String epubReviewAnnotations(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count анатацыя ідзе за тэкстам'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count анатацыі ідуць за тэкстам'
      : '$count анатацый ідуць за тэкстам';

  @override
  String epubReviewBookmarks(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count закладка ідзе за тэкстам'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count закладкі ідуць за тэкстам'
      : '$count закладак ідуць за тэкстам';

  @override
  String epubReviewLinks(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Абноўліваецца $count спасылка на гэту кнігу'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Абноўліваюцца $count спасылкі на гэту кнігу'
      : 'Абноўліваюцца $count спасылак на гэту кнігу';

  @override
  String epubReviewLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count фрагмент больш не мае месца ў кнізе. Яго вылучэнне застаецца '
            'ў нататцы.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count фрагменты больш не маюць месца ў кнізе. Іх вылучэнні '
            'застаюцца ў нататках.'
      : '$count фрагментаў больш не маюць месца ў кнізе. Іх вылучэнні '
            'застаюцца ў нататках.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: «$quote»';

  @override
  String epubReviewQuotesKept(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count цытата, якую вы змянілі ў нататках, пакінута як ёсць.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count цытаты, якія вы змянілі ў нататках, пакінуты як ёсць.'
      : '$count цытат, якія вы змянілі ў нататках, пакінуты як ёсць.';

  @override
  String epubReviewUnread(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count нататку не ўдалося прачытаць. Яе паспрабуюць зноў пры '
            'захаванні.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count нататкі не ўдалося прачытаць. Іх паспрабуюць зноў пры '
            'захаванні.'
      : '$count нататак не ўдалося прачытаць. Іх паспрабуюць зноў пры '
            'захаванні.';

  @override
  String get epubReviewTrash =>
      'Кніга ў ранейшым выглядзе трапляе ў кошык, адкуль яе можна аднавіць.';

  @override
  String epubReviewSyncSize(String size) =>
      'Сінхранізацыя адправіць увесь файл нанова ($size).';

  @override
  String get epubReviewNoTrash =>
      'Кошык выключаны: вярнуцца да кнігі ў ранейшым выглядзе будзе нельга.';

  @override
  String get epubReviewNoTrashConfirm => 'Захаваць без магчымасці вярнуцца';

  @override
  String get epubReviewCannot => 'Гэты абзац нельга запісаць';

  @override
  String get epubReviewGoTo => 'Перайсці да абзаца';

  @override
  String get epubReviewSave => 'Захаваць у кнізе';

  @override
  String get epubReviewDiscardAll => 'Адмяніць усё';

  @override
  String get epubReviewKeepWriting => 'Працягнуць пісаць';

  @override
  String get epubCoverMenu => 'Задаць вокладку…';

  @override
  String get epubCoverTitle => 'Задаць вокладку';

  @override
  String get epubCoverCurrent => 'Цяперашняя вокладка';

  @override
  String get epubCoverNew => 'Новая вокладка';

  @override
  String get epubCoverChoose => 'Выбраць малюнак…';

  @override
  String get epubCoverFromLibrary => 'З бібліятэкі…';

  @override
  String get epubCoverPaste => 'Уставіць малюнак';

  @override
  String get epubCoverLink => 'Адрас малюнка';

  @override
  String get epubCoverClipboardEmpty => 'У буферы абмену няма малюнка.';

  @override
  String get epubCoverNotAPicture =>
      'Гэта не малюнак, які Niman можа прачытаць.';

  @override
  String get epubCoverTooLarge => 'Гэты малюнак занадта вялікі.';

  @override
  String get epubRewriteUnsaved =>
      'Гэтая кніга рэдагуецца або мае незахаваныя змены. Захавайце або '
      'адмяніце іх, а потым паўтарыце спробу.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Тым часам кніга змянілася на дыску, і нічога не было запісана. '
      'Паспрабуйце яшчэ раз.';

  @override
  String get epubCoverSet => 'Вокладка зададзена.';

  @override
  String get epubCoverSetTrash =>
      'Вокладка зададзена. Кніга ў ранейшым выглядзе ў кошыку.';

  @override
  String get epubDetailsMenu => 'Змяніць звесткі…';

  @override
  String get epubDetailsTitle => 'Змяніць звесткі';

  @override
  String get epubDetailsTitleMissing => 'Кнізе патрэбна назва.';

  @override
  String get epubDetailsAddAuthor => 'Дадаць аўтара';

  @override
  String get epubDetailsSortedAs => 'Упарадкаваць як';

  @override
  String get epubDetailsNumber => 'Нумар';

  @override
  String get epubDetailsNumberWrong => 'Напішыце лік, напрыклад 3 або 2.5.';

  @override
  String get epubDetailsYear => 'Год';

  @override
  String get epubDetailsYearWrong => 'Напішыце год лічбамі, напрыклад 1923.';

  @override
  String get epubDetailsPublisher => 'Выдавец';

  @override
  String get epubDetailsLanguageWrong =>
      'Напішыце код мовы, напрыклад be, en або pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Ідэнтыфікатар: $id';

  @override
  String get epubDetailsSubjects => 'Тэмы';

  @override
  String get epubDetailsAddSubject => 'Дадаць тэму';

  @override
  String get epubDetailsDescriptionNote =>
      'Гэтае апісанне мае фарматаванне, якое знікне, калі яго змяніць.';

  @override
  String get epubDetailsSavedTrash =>
      'Захавана ў кнізе. Кніга ў ранейшым выглядзе ў кошыку.';

  @override
  String get epubContentsDamaged =>
      'Змест гэтай кнігі знаходзіцца ў файле з памылкамі, таму змяніць яго '
      'нельга.';

  @override
  String get epubContentsEdit => 'Змяніць змест';

  @override
  String get epubContentsNone => 'У гэтай кнізе няма зместу.';

  @override
  String get epubContentsAddHere => 'Дадаць пункт тут';

  @override
  String get epubContentsFind => 'Знайсці загалоўкі ў тэксце';

  @override
  String get epubContentsNoHeadings =>
      'У тэксце няма загалоўкаў, якіх яшчэ няма ў змесце.';

  @override
  String get epubContentsNote =>
      'Выдаленне пункта не выдаляе раздзел: тэкст, вылучэнні і спасылкі '
      'застаюцца на месцы.';

  @override
  String get epubContentsNotShown =>
      'Не паказваецца пры чытанні: няма назвы або няма чаго адкрываць.';

  @override
  String get epubContentsFromText => 'З тэксту';

  @override
  String get epubContentsDiffers =>
      'У гэтай кнізе два зместы, для новых і для старых чытальнікаў, і яны '
      'розныя. Пасля захавання яны стануць аднолькавымі.';

  @override
  String get epubContentsOnlyStart =>
      'У гэтым раздзеле нічога нельга пазначыць, таму пункт адкрываецца на '
      'яго пачатку.';

  @override
  String get epubContentsEmpty => 'У змесце павінен быць хаця б адзін пункт.';

  @override
  String epubContentsLevel(int level) => 'Узровень $level';

  @override
  String get shelfDescriptionMore => 'Паказаць больш';

  @override
  String get shelfDescriptionLess => 'Паказаць менш';

  @override
  String get epubReviewUnplacedNote => 'Не размешчана: застаецца ў чарнавіку';

  @override
  String get epubReviewEmpty => 'Няма чаго захоўваць.';

  @override
  String get epubReviewBroken => 'Не ўдалося прагледзець змены.';

  @override
  String get epubReviewBrokenChanged =>
      'Кніга змянілася на дыску. Вярніцеся ў рэдактар: кнігу прачытаюць '
      'нанова.';

  @override
  String get epubSaving => 'Захаванне…';

  @override
  String get epubSaved => 'Захавана ў кнізе.';

  @override
  String get epubSaveChanged =>
      'Кніга змянілася на дыску, пакуль вы пісалі. Вашы змены ўжытыя да яе '
      'новага тэксту: праглядзьце іх і захавайце яшчэ раз.';

  @override
  String get epubSaveUnverified =>
      'Новая кніга не супала са старой, таму нічога не змянілася.';

  @override
  String get epubSaveRefused =>
      'Гэтую кнігу больш нельга рэдагаваць, таму нічога не змянілася.';

  @override
  String get epubSaveUnwritable =>
      'Кнігу не ўдалося запісаць: няма месца або дазволу. Нічога не змянілася.';

  @override
  String get epubSaveStale =>
      'Тэкст змяніўся, пакуль змены правяраліся. Праглядзьце іх і захавайце '
      'яшчэ раз.';

  @override
  String epubSavedNotesFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Кніга захавана, але $count нататку не ўдалося абнавіць.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Кніга захавана, але $count нататкі не ўдалося абнавіць.'
      : 'Кніга захавана, але $count нататак не ўдалося абнавіць.';

  @override
  String get epubSaveTryAgain => 'Паспрабаваць зноў';

  @override
  String get epubSaveUnexpected =>
      'Кнігу не ўдалося захаваць. Нічога не змянілася; падрабязнасці ў '
      'журнале.';

  @override
  String get epubShowControlsHint => 'Паказаць элементы кіравання';
  @override
  String get epubStatusClockTitle => 'Час на ўвесь экран';
  @override
  String get epubStatusBatteryTitle => 'Батарэя на ўвесь экран';
  @override
  String get epubStatusSubtitle => 'Падчас чытання кнігі на ўвесь экран';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Чытаць услых';
  @override
  String get readAloudFromHere => 'Чытаць услых адсюль';
  @override
  String get readAloudStop => 'Спыніць чытанне';
  @override
  String get readAloudPrevious => 'Папярэдні абзац';
  @override
  String get readAloudNext => 'Наступны абзац';
  @override
  String get readAloudPause => 'Паўза';
  @override
  String get readAloudResume => 'Працягнуць';
  @override
  String readAloudSpeed(String speed) => 'Хуткасць $speed';
  @override
  String get readAloudSpeedTitle => 'Хуткасць';
  @override
  String get readAloudVoice => 'Голас';
  @override
  String get readAloudVoiceTitle => 'Голас і хуткасць';
  @override
  String readAloudVoiceNumber(int n) => 'Голас $n';
  @override
  String get readAloudDefault => 'Стандартны голас';
  @override
  String get readAloudLanguage => 'Мова';
  @override
  String get readAloudFromBook => 'з кнігі';
  @override
  String get readAloudOnDevice => 'на прыладзе';
  @override
  String get readAloudNeedsNetwork => 'патрэбна сетка';
  @override
  String readAloudListen(String voice) => 'Паслухаць: $voice';
  @override
  String get readAloudSettings => 'Налады сінтэзу маўлення';
  @override
  String get readAloudBackToVoice => 'Назад да голасу';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · абзац $paragraph з $paragraphs';
  @override
  String get readAloudPaused => 'Прыпынена';
  @override
  String get readAloudDeviceVoice => 'голас прылады';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Няма голасу для мовы: $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Гэта кніга на мове $language, але на прыладзе няма голасу для яе. Вы '
      'можаце ўсталяваць яго ў сістэмных наладах сінтэзу маўлення або чытаць '
      'кнігу стандартным голасам.';
  @override
  String get readAloudUseDefault => 'Выкарыстаць стандартны голас';
  @override
  String get readAloudInstallVoice => 'Усталяваць голас';
  @override
  String get readAloudSample => 'Вось так чытае гэты голас.';
  @override
  String get readAloudChannel => 'Чытанне ўслых';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Фармат спасылкі';
  @override
  String get linkTypeSubtitle => 'Што кнопка спасылкі ўстаўляе ў рэдактар';
  @override
  String get linkTypeWikilink => 'Вікіспасылка';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Абнаўляць спасылкі пасля перайменавання або перамяшчэння';
  @override
  String get linkUpdateSubtitle =>
      'Што адбываецца са спасылкамі на нататку або папку, якую перайменавалі '
      'ці перамясцілі';
  @override
  String get linkUpdateAutomatic => 'Аўтаматычна';
  @override
  String get linkUpdateAsk => 'Пытаць кожны раз';
  @override
  String get linkUpdateNever => 'Ніколі';
  @override
  String get linkUpdateAskTitle => 'Абнавіць спасылкі?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Нататкі са спасылкамі на перамешчанае: $notes. Абнавіць іх спасылкі?';
  @override
  String get linkUpdateConfirm => 'Абнавіць';
  @override
  String get linkUpdateKeep => 'Пакінуць як ёсць';
  @override
  String get newItemLocationTitle => 'Новыя заўвагі і папкі ствараюцца ў';
  @override
  String get newItemLocationRoot => 'Карань бібліятэкі';
  @override
  String get newItemLocationOpenNote => 'Папка адкрытай заўвагі';
  @override
  String get indentWidthTitle => 'Шырыня відступу';
  @override
  String get indentWidthSubtitle =>
      'Колькасць прабелаў, якія дадаюцца на кожны ўзровень відступу ў '
      'рэдактары';
  @override
  String get languageTitle => 'Мова';
  @override
  String get languageSubtitle => 'Мова самой праграмы';
  @override
  String get languageSystem => 'Сістэма';
  @override
  String get weekStartTitle => 'Першы дзень тыдня';
  @override
  String get weekStartSubtitle =>
      'З якога дня календары пачынаюць тыдзень. Па змаўчанні сістэмны; дзень, '
      'абраны тут, дзейнічае на кожнай прыладзе бібліятэкі.';
  @override
  String get weekStartSystem => 'Сістэма';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Дадаць элемент';
  @override
  String get listAddTooltip => 'Дадаць элемент';
  @override
  String get listEmpty => 'Элементаў яшчэ няма';
  @override
  String get listDragHandleLabel => 'Змяніць парадак элементаў';
  @override
  String get shoppingListName => 'Спіс пакупак';
  @override
  String get checklistName => 'Кантрольны спіс';
  @override
  String get shoppingQuantityLabel => 'Колькасць';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Запісаў яшчэ няма';
  @override
  String get audioRecord => 'Запісаць';
  @override
  String get audioStop => 'Спыніць';
  @override
  String get audioPlay => 'Прайграць';
  @override
  String get audioDelete => 'Выдаліць запіс';
  @override
  String get audioImport => 'Імпартаваць аўдыяфайл';
  @override
  String get audioRecording => 'Ідзе запіс…';
  @override
  String get audioPermissionDenied =>
      'Няма дазволу на мікрафон — ён патрэбны для запісу.';
  @override
  String get newAudioNoteTitle => 'Новая галасавая заўвага';
  @override
  String get newAudioNoteDefault => 'Мой запіс';
  @override
  String get showAudioTooltip => 'Паказаць запісы';
  @override
  String get audioMessageHint => 'Напішыце заўвагу…';
  @override
  String get audioSend => 'Адправіць';
  @override
  String get audioRename => 'Перайменаваць запіс';
  @override
  String get audioDescriptionHint => 'Апішыце гэты запіс…';
  @override
  String get audioEditDescription => 'Рэдагаваць апісанне';
  @override
  String get audioCopyDescription => 'Капіяваць апісанне';
  @override
  String get audioDescriptionCopied => 'Апісанне скапіявана';
  @override
  String get audioDeleteNote => 'Выдаліць заўвагу';
  @override
  String get audioEditNote => 'Рэдагаваць заўвагу';
  @override
  String get audioPause => 'Паўза';
  @override
  String get audioSpeed => 'Хуткасць прайгравання';
  @override
  String get audioEditTitle => 'Рэдагаваць назву';
  @override
  String get audioTitleHint => 'Назва гэтага запісу…';
  @override
  String audioUntitled(int n) => 'Запіс $n';
  @override
  String get audioMoreActions => 'Больш дзеянняў';
  @override
  String get audioDiscardRecording => 'Адкінуць запіс';
  @override
  String get audioPauseRecording => 'Прыпыніць запіс';
  @override
  String get audioResumeRecording => 'Працягнуць запіс';
  @override
  String get audioRecordingPaused => 'Прыпынена';
  @override
  String get audioSavingRecording => 'Захаванне…';

  @override
  String get audioSlideUpToLock => 'Правядзіце ўверх, каб зафіксаваць';
  @override
  String get audioPlayFailed => 'Не ўдалося прайграць гэтае аўдыё';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Хуткая заўвага';
  @override
  String get trayOpen => 'Адкрыць Niman';
  @override
  String get trayQuit => 'Выйсці';
  @override
  String get closeToTrayTitle => 'Закрываць у вобласць апавяшчэнняў';
  @override
  String get closeToTraySubtitle =>
      '× акна хавае Niman і пакідае яго працаваць, таму нагадванні ўсё яшчэ '
      'прыходзяць. Выйсці можна з меню значка.';
  @override
  String get shortcutNewTodo => 'Новае заданне';
  @override
  String get shortcutNewNote => 'Новая заўвага';
  @override
  String get shortcutNewList => 'Новы спіс';
  @override
  String get shortcutNewAudio => 'Новая галасавая заўвага';
  @override
  String get shortcutToggleSidebar => 'Паказаць або схаваць фільтр';
  @override
  String get shortcutCloseTab => 'Закрыць бягучую нататку';
  @override
  String get shortcutReopenTab => 'Аднавіць закрытую ўкладку';
  @override
  String get shortcutNextTab => 'Наступная адкрытая нататка';
  @override
  String get shortcutPreviousTab => 'Папярэдняя адкрытая нататка';
  @override
  String get shortcutNoteBack => 'Назад';
  @override
  String get shortcutNoteForward => 'Наперад';
  @override
  String get shortcutEditorSection => 'У рэдактары';
  @override
  String get shortcutFormatSection => 'Фарматаванне';
  @override
  String get shortcutCursorSection => 'Курсор і вылучэнне';
  @override
  String get cursorWordLeft => 'Слова налева';
  @override
  String get cursorWordRight => 'Слова направа';
  @override
  String get cursorRowStart => 'Пачатак радка на экране';
  @override
  String get cursorRowEnd => 'Канец радка на экране';
  @override
  String get cursorLineStart => 'Пачатак радка';
  @override
  String get cursorLineEnd => 'Канец радка';
  @override
  String get cursorNoteStart => 'Пачатак нататкі';
  @override
  String get cursorNoteEnd => 'Канец нататкі';
  @override
  String get cursorParagraphUp => 'Папярэдні абзац';
  @override
  String get cursorParagraphDown => 'Наступны абзац';
  @override
  String get cursorPageUp => 'Старонка ўверх';
  @override
  String get cursorPageDown => 'Старонка ўніз';
  @override
  String get cursorDeleteWordBefore => 'Выдаліць слова перад курсорам';
  @override
  String get cursorDeleteWordAfter => 'Выдаліць слова пасля курсора';
  @override
  String get cursorDeleteToLineStart => 'Выдаліць да пачатку радка';
  @override
  String get cursorDeleteToLineEnd => 'Выдаліць да канца радка';
  @override
  String cursorSelect(String what) => 'Вылучыць: $what';
  @override
  String get shortcutFind => 'Шукаць';
  @override
  String get shortcutReplace => 'Знайсці і замяніць';
  @override
  String get shortcutSavingNote =>
      'Змены захоўваюцца аўтаматычна, таму камбінацыі для захавання '
      'няма.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Загрузка…';
  @override
  String get noteStatusSaving => 'Захаванне…';
  @override
  String get noteStatusUnsaved => 'Не захавана';
  @override
  String get noteStatusSaved => 'Захавана';
  @override
  String get noteStatusError => 'Памылка';
  @override
  String get noteStatusSaveFailed => 'Не захавана · паўтарыць';
  @override
  String get noteSaveFailedSnack =>
      'Не ўдалося захаваць нататку. Niman паспрабуе яшчэ раз.';
  @override
  String get noteStatusGone => 'Няма на дыску · захаваць зноў';
  @override
  String get noteGoneSnack =>
      'Гэтай нататкі больш няма на дыску. Яе тэкст захаваны тут — '
      'націсніце стан, каб захаваць яе зноў.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Не ўдалося захаваць «$name». Яе тэкст захаваны ў памяці.';
  @override
  String get noteChangedOnDisk =>
      'Іншая праграма змяніла гэтую нататку. Тая версія захавана ў гісторыі.';
  @override
  String get noteNotText =>
      'Гэты файл не тэкставая нататка, таму Niman не можа паказаць яго тут.';
  @override
  String get noteReadAsWindows1252 =>
      'Гэты файл не ў UTF-8, таму ён прачытаны як Windows-1252. Пры '
      'захаванні ён будзе запісаны ў UTF-8.';
  @override
  String get noteLoadFailed => 'Не ўдалося адкрыць гэту нататку.';
  @override
  String get noteLoadMissing => 'Файла гэтай нататкі больш няма на дыску.';
  @override
  String get noteLoadDenied => 'Niman не мае дазволу чытаць гэтую нататку.';
  @override
  String get noteLoadLocked =>
      'Гэту нататку выкарыстоўвае іншая праграма. Паспрабуйце праз імгненне.';
  @override
  String wordCount(int count) =>
      switch (count % 100 >= 11 && count % 100 <= 14 ? 0 : count % 10) {
        1 => '$count слова',
        >= 2 && <= 4 => '$count словы',
        _ => '$count слоў',
      };
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Мэта па словах: $count / $goal';
  @override
  String get outlineTooltip => 'Структура';
  @override
  String get outlineNoHeadings => 'Загаловакаў няма';
  @override
  String get outlineNoTitle => '(без загаловка)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Тлусты';
  @override
  String get toolbarItalic => 'Курсіў';
  @override
  String get toolbarStrikethrough => 'Закрэслены';

  @override
  String get toolbarHighlight => 'Вылучэнне';
  @override
  String get toolbarSuperscript => 'Верхні індыкс';
  @override
  String get toolbarUnderline => 'Падкрэслены';
  @override
  String get toolbarLink => 'Спасылка';
  @override
  String get toolbarCode => 'Кадавы блок';
  @override
  String get toolbarImage => 'Уставіць выяву';
  @override
  String get toolbarTable => 'Табліца';

  @override
  String get toolbarColumns => 'Слупкі';

  @override
  String get columnsLeft => 'Левы слупок';

  @override
  String get columnsRight => 'Правы слупок';
  @override
  String get tableRow => 'Радок';
  @override
  String get tableColumn => 'Слупок';
  @override
  String get tableAddRowAbove => 'Уставіць радок вышэй';
  @override
  String get tableAddRowBelow => 'Уставіць радок ніжэй';
  @override
  String get tableMoveRowUp => 'Перамясціць радок уверх';
  @override
  String get tableMoveRowDown => 'Перамясціць радок уніз';
  @override
  String get tableDuplicateRow => 'Дубляваць радок';
  @override
  String get tableDeleteRow => 'Выдаліць радок';
  @override
  String get tableAddColumnLeft => 'Уставіць слупок злева';
  @override
  String get tableAddColumnRight => 'Уставіць слупок справа';
  @override
  String get tableMoveColumnLeft => 'Перамясціць слупок улева';
  @override
  String get tableMoveColumnRight => 'Перамясціць слупок управа';
  @override
  String get tableAlignLeft => 'Выраўнаваць злева';
  @override
  String get tableAlignCenter => 'Па цэнтры';
  @override
  String get tableAlignRight => 'Выраўнаваць справа';
  @override
  String get tableDuplicateColumn => 'Дубляваць слупок';
  @override
  String get tableDeleteColumn => 'Выдаліць слупок';
  @override
  String get tableSortAscending => 'Сартаваць па слупку (А → Я)';
  @override
  String get tableSortDescending => 'Сартаваць па слупку (Я → А)';
  @override
  String get tableAddRow => 'Дадаць радок';
  @override
  String get tableAddColumn => 'Дадаць слупок';
  @override
  String get cheatsheetTitle => 'Шпаргалка па Markdown';
  @override
  String get cheatsheetCopy => 'Капіяваць';
  @override
  String get cheatsheetCopied => 'Скапіявана';
  @override
  String get copyCode => 'Скапіяваць код';
  @override
  String get codeCopied => 'Код скапіяваны';
  @override
  String get cheatsheetInsert => 'Уставіць у нататку';
  @override
  String get cheatHeadings => 'Загалоўкі';
  @override
  String get cheatEmphasis => 'Тоўсты, курсіў, закрэслены';
  @override
  String get cheatHtmlFormats => 'Падкрэслены, верхні індэкс, ніжні індэкс';
  @override
  String get cheatLists => 'Спісы';
  @override
  String get cheatChecklists => 'Кантрольныя спісы';
  @override
  String get cheatQuotes => 'Цытаты';

  @override
  String get cheatCallouts => 'Вылучаныя блокі';
  @override
  String get cheatLinks => 'Спасылкі';
  @override
  String get cheatWikilinks => 'Спасылкі на нататкі';
  @override
  String get cheatEmbeds => 'Выявы і ўбудаванні';
  @override
  String get cheatTags => 'Тэгі';
  @override
  String get cheatInlineCode => 'Код у сказе';
  @override
  String get cheatCodeBlocks => 'Блокі кода';
  @override
  String get cheatMath => 'Матэматыка';
  @override
  String get cheatTables => 'Табліцы';

  @override
  String get cheatColumns => 'Слупкі';
  @override
  String get cheatFootnotes => 'Зноскі';
  @override
  String get cheatRule => 'Гарызантальная лінія';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Метаданыя EPUB';
  @override
  String get cheatTemplates => 'Запаўняльнікі шаблонаў';
  @override
  String get menuAddLink => 'Дадаць спасылку';
  @override
  String get menuAddExternalLink => 'Дадаць знешнюю спасылку';
  @override
  String get menuOpenLink => 'Адкрыць спасылку';
  @override
  String get menuCopyLink => 'Капіраваць спасылку';
  @override
  String get menuFormat => 'Фармат';
  @override
  String get menuParagraph => 'Абзац';
  @override
  String get menuInsert => 'Уставіць';
  @override
  String get menuBody => 'Звычайны тэкст';
  @override
  String get formatSubscript => 'Ніжні індэкс';
  @override
  String get formatInlineCode => 'Код';
  @override
  String get insertFootnote => 'Зноска';
  @override
  String get insertCallout => 'Вылучаны блок';
  @override
  String get insertRule => 'Гарызантальная лінія';
  @override
  String get insertCodeBlock => 'Блок кода';
  @override
  String get insertMathBlock => 'Матэматычны блок';
  @override
  String get menuHeadingWord => 'Загаловак';
  @override
  String get toolbarHeading => 'Загаловак';
  @override
  String get toolbarList => 'Спіс';
  @override
  String get toolbarOrderedList => 'Нумараваны спіс';
  @override
  String get toolbarChecklist => 'Кантрольны спіс';
  @override
  String get toolbarQuote => 'Цытата';
  @override
  String get toolbarIndent => 'Відступ';
  @override
  String get toolbarOutdent => 'Прыбраць відступ';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Інструменты';
  @override
  String get formatPanelOpen => 'Панэль фарматавання';
  @override
  String get toolbarInlineMath => 'Формула ў радку';
  @override
  String get toolbarEmbedNote => 'Убудаваць нататку';
  @override
  String get formatPanelBack => 'Назад да клавіятуры';
  @override
  String get formatPanelBody => 'Тэкст';
  @override
  String get formatPanelImage => 'Выява';
  @override
  String get formatPanelNoImage =>
      'Па-за бібліятэкай няма куды скапіяваць выяву';
  @override
  String get editorToolsTitle => 'Інструменты рэдактара';
  @override
  String get toolCountListTitle => 'Падлічыць спіс';
  @override
  String get toolCountListSubtitle =>
      'Падсумаваць тое, што пералічана ў радках, як спіс з галачкамі';
  @override
  String get toolCountListNeedsList => 'У гэтай нататцы няма спісу для падліку';
  @override
  String get tallySourceLabel => 'Спіс';
  @override
  String get tallyCutLabel => 'Чытаць кожны радок як';
  @override
  String get tallyCutDash => 'Імя - значэнні';
  @override
  String get tallyCutColon => 'Імя: значэнні';
  @override
  String get tallyCutCommas => 'Значэнні праз коску';
  @override
  String get tallyCutWhole => 'Увесь радок як адно значэнне';
  @override
  String get tallySortLabel => 'Парадак';
  @override
  String get tallySortCount => 'Спачатку найбольшыя';
  @override
  String get tallySortAlphabetical => 'Па алфавіце';
  @override
  String get tallySortFirstSeen => 'Як у спісе';
  @override
  String get tallyInsert => 'Уставіць';
  @override
  String get tallyUpdate => 'Абнавіць';
  @override
  String get tallyNothingToCount => 'Тут няма чаго лічыць';
  @override
  String get headingDialogTitle => 'Узровень загаловка';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Панэль інструментаў рэдактара';
  @override
  String get toolbarSettingsHint =>
      'Перацягвайце, каб змяніць парадак; вока паказвае або хавае кнопку.';
  @override
  String get toolbarShowButton => 'Паказаць';
  @override
  String get toolbarHideButton => 'Схаваць';
  @override
  String get toolbarResetOrder => 'Аднавіць па змаўчанні';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Паказаць прагляд';
  @override
  String get showEditorTooltip => 'Паказаць рэдактар';
  @override
  String get noteModeEdit => 'Рэдагаванне';
  @override
  String get noteModeRead => 'Чытанне';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Шукаць у заўвагах';
  @override
  String get searchModeWords => 'Словы';
  @override
  String get searchModeContains => 'Змяшчае';
  @override
  String get searchEmptyHint =>
      'Увядзіце, каб шукаць у бібліятэцы. Дадайце фільтры, напрыклад #метка, '
      'in:папка або status:draft; кнопка ? паказвае сінтаксіс';
  @override
  String get searchTooShortHint => 'Увядзіце прынамсі 2 сімвалы';
  @override
  String get searchBooksTitle => 'Шукаць у PDF і кнігах';
  @override
  String get searchBooksSubtitle =>
      'У фонавым рэжыме счытвае тэкст PDF і EPUB з бібліятэкі, каб '
      'пошук мог яго знайсці. Гэта займае ад хвілін да гадзін, а '
      'словы захоўваюцца ў файле толькі на гэтай прыладзе.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Прачытаныя кнігі: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Не ўдалося прачытаць: $count';
  @override
  String get searchBooksNone => 'У бібліятэцы няма файлаў PDF або EPUB';
  @override
  String get searchNoMatches => 'Няма вынікаў';
  @override
  String get searchLoadMore => 'Паказаць яшчэ';
  @override
  String get searchFiltersTooltip => 'Фільтры';
  @override
  String get searchFilterTag => 'Метка';
  @override
  String get searchFilterFolder => 'Папка';
  @override
  String get searchFilterModifiedSince => 'Зменена з';
  @override
  String get searchFilterModifiedBefore => 'Зменена да';
  @override
  String get searchFilterCreatedSince => 'Створана з';
  @override
  String get searchFilterCreatedBefore => 'Створана да';
  @override
  String get searchFilterHasLinks => 'Мае спасылкі';
  @override
  String get searchFilterHasTasks => 'Мае нявыкананыя задачы';
  @override
  String get searchFilterType => 'Тып нататкі';
  @override
  String get searchFilterLinksTo => 'Спасылаецца на';
  @override
  String get searchOrderRelevance => 'Рэлевантнасць';
  @override
  String get searchHelpTitle => 'Сінтаксіс пошуку';
  @override
  String get searchHelpWords => 'Абодва словы; апошняе і як пачатак слова';
  @override
  String get searchHelpPhrase => 'Дакладная фраза';
  @override
  String get searchHelpNot => 'Без слова';
  @override
  String get searchHelpOr => 'Адно або другое (OR вялікімі літарамі)';
  @override
  String get searchHelpTag => 'Мае метку';
  @override
  String get searchHelpField =>
      'Поле frontmatter (падыходзіць і status = draft)';
  @override
  String get searchHelpFolder => 'Унутры папкі';
  @override
  String get searchHelpDates =>
      'Зменена або створана: год, месяц або дзень, з > < >= <=';
  @override
  String get searchHelpCompare =>
      'нататкі паводле ліку або даты ва ўласцівасці, таксама 18..30';
  @override
  String get searchHelpSort =>
      'у парадку ўласцівасці; з мінусам спачатку найбольшыя';
  @override
  String get searchHelpLinks => 'Мае спасылку на іншую нататку';
  @override
  String get searchHelpType => 'Нататкі такога тыпу';
  @override
  String get searchHelpLinksTo => 'Нататкі, якія спасылаюцца на нататку';
  @override
  String get searchHelpNotes =>
      'OR злучае два словы або два фільтры; паміж словам і фільтрам гэта '
      'проста слова OR.';
  @override
  String get searchInFolderAction => 'Шукаць у гэтай папцы';
  @override
  String get searchRecentTitle => 'Нядаўнія пошукі';
  @override
  String get searchSavedTitle => 'Захаваныя пошукі';
  @override
  String get searchRemoveRecent => 'Выдаліць з нядаўніх пошукаў';
  @override
  String get searchSaveQuery => 'Захаваць гэты пошук';
  @override
  String get searchUnsaveQuery => 'Выдаліць з захаваных пошукаў';
  @override
  String get searchSavedMoveToTop => 'Перамясціць угару';
  @override
  String get searchStop => 'Спыніць';
  @override
  String searchScanning(int scanned, int total) =>
      'Пошук… $scanned з $total нататак';
  @override
  String searchShowingFirst(int shown, int total) => 'Першыя $shown з $total';
  @override
  String searchTasksAndEvents(int count) => 'Задачы і падзеі · $count';
  @override
  String searchInBooks(int count) => 'У кнігах · $count';
  @override
  String searchBookPage(String page) => 'Старонка $page';
  @override
  String searchNotes(int count) => 'Нататкі · $count';
  @override
  String searchMatches(int count) => 'Супадзенні: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Супадзенні: $count+';
  @override
  String get searchMatchesFurther => 'Супадзенні далей';
  @override
  String get searchLookingInIndex => 'Пошук па словах індэкса…';
  @override
  String get searchInsideWords =>
      'Цэлых слоў не знойдзена — паказаны супадзенні ўнутры слоў';
  @override
  String get searchNoWholeWords => 'Цэлых слоў не знойдзена';
  @override
  String get searchInsideWordsScan => 'Шукаць унутры слоў (чытае ўсе нататкі)';
  @override
  String searchDidYouMean(String text) => 'Магчыма, вы мелі на ўвазе $text?';
  @override
  String searchGoal(String scope) => 'Мэта: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Замяніць…';
  @override
  String get replaceInNoteAction => 'Замяніць у гэтай заўвазе…';
  @override
  String get replaceInThisNote => 'Замяніць у гэтай заўвазе';
  @override
  String get replaceWithLabel => 'Замяніць на';
  @override
  String get replaceCaseSensitive => 'Адрозніваць вялікія і малыя літары';
  @override
  String get replaceWholeWordsHint =>
      'замяняюцца толькі дакладныя супадзенні цэлага слова';
  @override
  String get replaceConfirm => 'Замяніць';
  @override
  String get replaceCancel => 'Зачыніць';
  @override
  String get replaceUnavailable => 'Замена пакуль недаступная';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'замяняецца кожнае ўваходжанне тэксту, нават унутры слоў';
  @override
  String get replaceRegexHint =>
      r'выраз чытаецца радок за радком; $1 уставіць групу';
  @override
  String replaceRegexInvalid(String message) => 'Няправільны выраз: $message';

  @override
  String get replaceRegexEmpty =>
      'Выраз можа не супадаць ні з якім тэкстам і замяняў бы ўсюды: хай ён '
      'супадае з нейкім тэкстам';
  @override
  String replaceScopeCapped(int count) =>
      'у першых $count знойдзеных нататках: папярэдні прагляд там спыняецца, '
      'замена ахоплівае кожную нататку';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Шукаць у заўвазе';
  @override
  String get editorFindHint => 'Шукаць';
  @override
  String get editorReplaceHint => 'Замяніць';
  @override
  String get editorFindCaseTooltip => 'Адрозніваць вялікія і малыя літары';
  @override
  String get editorFindWholeWordTooltip => 'Слова цалкам';
  @override
  String get editorFindRegexTooltip => 'Рэгулярны выраз';
  @override
  String get editorFindInSelectionTooltip => 'У вылучаным';
  @override
  String get editorFindPreserveCaseTooltip => 'Захоўваць рэгістр';
  @override
  String get editorFindInvalidPattern => 'Няправільны шаблон';
  @override
  String get editorFindPreviousTooltip => 'Папярэдні вынік';
  @override
  String get editorFindNextTooltip => 'Наступны вынік';
  @override
  String get editorFindCloseTooltip => 'Зачыніць пошук';
  @override
  String get readerFindListTooltip => 'Усе супадзенні';
  @override
  String get readerContentsFilter => 'Фільтр загалоўкаў';
  @override
  String get editorFindReplaceModeTooltip => 'Рэжым замены';
  @override
  String get editorReplaceOneTooltip => 'Замяніць гэты вынік';
  @override
  String get editorReplaceAllTooltip => 'Замяніць усе вынікі';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Мэткі';
  @override
  String get tagsTitle => 'Мэткі';
  @override
  String get tagsEmpty =>
      'Мэтак яшчэ няма — дадайце #метку ў заўвагу ці мэткі ў метаданных';
  @override
  String get tagsBackTooltip => 'Назад да пошуку';
  @override
  String get tagsNotesEmpty => 'Няма заўваг з гэтай меткай';
  @override
  String tagsNotesCapped(int limit) =>
      'Паказаны толькі першыя $limit — пошукайце па метцы, каб звузіць';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Перайменаваць тэг';
  @override
  String get tagRenameField => 'Новая назва';
  @override
  String tagRenameCount(int notes) => 'Будзе перапісана нататак: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag ужо існуе: абодва тэгі будуць аб’яднаны';
  @override
  String get tagRenameMergeAction => 'Аб’яднаць';
  @override
  String get tagRenameInvalid =>
      'Тэг складаецца з літар, лічбаў, _ і -, з / паміж часткамі';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Перайменавана ў #$tag у нататках: $notes';
  @override
  String tagRenameFailed(int failed) => ' (не ўдалося запісаць: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Загаловак "$from" цяпер "$to": абнавіць спасылкі ў нататках: $notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Перайменавана загалоўкаў: $headings. Абнавіць спасылкі ў нататках: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Абнавіць спасылкі';
  @override
  String headingLinksDone(int notes) => 'Спасылкі абноўлены ў нататках: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Згадкі без спасылкі';
  @override
  String get unlinkedMentionsEmpty =>
      'Ніводная іншая нататка не згадвае гэту без спасылкі';
  @override
  String get unlinkedMentionsLink => 'Дадаць спасылку';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Спасылка не знойдзена';
  @override
  String get headingNotFoundTitle => 'Загаловак не знойдзены';
  @override
  String get blockNotFoundTitle => 'Блок не знойдзены';
  @override
  String get ambiguousLinkTitle => 'Колькі заўваг адпавядаюць';
  @override
  String get linksToNoteTitle => 'Спасылкі на гэтую нататку';
  @override
  String get linksToNoteEmpty => 'Ніводная нататка яшчэ не спасылаецца сюды';
  @override
  String get linksToNoteEmbed => 'убудаваная';
  @override
  String get linksToNoteFurther => 'Згадана далей';
  @override
  String linksUpdating(int done, int total) =>
      'Абнаўленне спасылак: $done з $total';
  @override
  String get openLinkFailed => 'Не ўдалося адкрыць спасылку';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Заўвага не існуе';
  @override
  String missingNoteDialogBody(String path) => "Стварыць '$path'?";

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Выкананыя';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Усе даты';
  @override
  String get todoFilter => 'Фільтраваць';
  @override
  String get todoNoTokens => 'У гэтым спісе няма токеноў';
  @override
  String get todoEmptyOpen => 'Адкрытых заданняў яшчэ няма';
  @override
  String get todoEmptyFiltered => 'Няма адпаведных заданняў';
  @override
  String get todoTitle => 'Заданні';
  @override
  String get todoAddTooltip => 'Дадаць заданне';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Фармат todo.txt';
  @override
  String get todoHelpTooltip => 'Інфармацыя пра фармат';
  @override
  String get todoHelpIntro =>
      'Вашыя заданні — звычайны тэкставы файл, адно заданне на радок. Niman '
      'піша сінтаксіс за вас, але файл можна рэдагаваць у любым рэдактары, '
      'і Niman зноў яго прачытае.';
  @override
  String get todoHelpFilesTitle => 'Два файлы';
  @override
  String get todoHelpFilesBody =>
      'Адкрытыя заданні жывуць у todo.txt у карані бібліятэкі. Пасля '
      'выканання радок перамяшчаецца ў done.txt, каб todo.txt заставаўся '
      'кораткім. Выкананы радок, які зноў з’явіўся ў todo.txt, Niman '
      'арганізуе пры наступным чытанні файла.';
  @override
  String get todoHelpLineTitle => 'Анатомія радка';
  @override
  String get todoHelpLineBody =>
      'Усё да апісання — гэта выбар, і ён павінен быць у такім парадку:';
  @override
  String get todoHelpDoneBody =>
      'Пазначае заданне як выкананае. Niman дадае яе, калі вы адзначаеце '
      'галачку.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Прыярытэт. A — самы высокі. Паказваецца як эмблема ў спісе.';
  @override
  String get todoHelpDatesBody =>
      'Тэрмін, а потым дата стварэння. Калі адна дата, то гэта дата '
      'стварэння, калі радок не пачынаецца з x.';
  @override
  String get todoHelpTokensTitle => 'Праекты, кантэксты і мэткі';
  @override
  String get todoHelpTokensBody =>
      'Будь-якое слова ў апісанні з адным з гэтых прэфіксаў становіцца '
      'фільтраванай меткай. Нішто не вызначана загадзя: токен існуе, пакуль '
      'яго не напішэце.';
  @override
  String get todoHelpProjectBody =>
      'Якому праекту належыць заданне, напрыклад +кухня або +робата.';
  @override
  String get todoHelpContextBody =>
      'Дзе або як яго зрабіць, напрыклад @дома або @сустрэча.';
  @override
  String get todoHelpHashtagBody =>
      'Свабодная метка для таго, што не пакрываюць дзве іншыя.';
  @override
  String get todoHelpTagsTitle => 'Даты і напамінні';
  @override
  String get todoHelpTagsBody =>
      'Гэта мэткі ключ:значэнне. Niman піша іх з дыялога задання і чытае іх '
      'усюды, дзе яны з’яўляюцца ў радку.';
  @override
  String get todoHelpDueBody =>
      'Тэрмін. Кіруе колерам эмблемы і фільтрамі дат.';
  @override
  String get todoHelpRemBody =>
      'Калі адправіць паведамленне ў вашым часовым поясе. Працуе, калі '
      'экран выключаны, а праграма адкрыта.';
  @override
  String get todoHelpRemDesktop =>
      'На камп’ютары Niman павінен працаваць, калі настане час: напамін '
      'паказваецца, пакуль праграма адкрыта, і нічога не адбываецца, калі '
      'яна зачынена.';
  @override
  String get todoHelpOtherBody =>
      'Яна захоўваецца менавіта так, як запісаная, каб мэткі іншых праграм '
      'todo.txt праграм перажылі пераход. Niman іх не '
      'выкарыстоўвае, rec: included: паўтаральнае заданне '
      'пакуль не паўторваецца.';
  @override
  String get todoHelpEditTitle => 'Рэдагаванне па-за Niman';
  @override
  String get todoHelpEditBody =>
      'Радкі, якіх вы не датыкаецеся, захоўваюцца байт за байтам. Niman '
      'перапісвае толькі гэты радок у кананічным парадку, а астатняя частка '
      'файла застаецца недатыканай.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Дадаць заданне';
  @override
  String get todoEditTitle => 'Рэдагаваць заданне';
  @override
  String get todoDescriptionHint => 'Апісанне';
  @override
  String get todoCancel => 'Адмяніць';
  @override
  String get todoSave => 'Захаваць';
  @override
  String get todoEditAction => 'Рэдагаваць';
  @override
  String get todoDeleteAction => 'Выдаліць';
  @override
  String get todoSetDue => 'Задаць тэрмін';
  @override
  String get todoDueTomorrow => 'Заўтра';
  @override
  String get todoDueNextWeek => 'Праз тыдзень';
  @override
  String get todoPickDate => 'Выбраць дату…';
  @override
  String get todoQuickAddHint => 'Дадаць задачу — +праект @кантэкст due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Тэрмін прайшоў';
  @override
  String get todoDueToday => 'Сёння';
  @override
  String get todoDueNext7 => 'Наступныя 7 дзён';
  @override
  String get todoDueNoDate => 'Без даты';
  @override
  String get todoSectionLater => 'Пазней';
  @override
  String todoSectionPriority(String letter) => 'Прыярытэт $letter';
  @override
  String get todoSectionNoPriority => 'Без прыярытэту';
  @override
  String get todoClearFilters => 'Ачысціць';
  @override
  String todoFilteredCount(int shown, int total) => '$shown з $total';
  @override
  String todoFilterActive(int count) => 'Фільтраваць · $count';
  @override
  String todoDoneOn(String date) => 'Выканана $date';
  @override
  String get todoRowDue => 'Тэрмін';
  @override
  String get todoRowDueToday => 'Тэрмін сёння';
  @override
  String get todoSortTooltip => 'Сартаваць';
  @override
  String get todoSortDue => 'Дата тэрміна';
  @override
  String get todoSortPriority => 'Прыярытэт';
  @override
  String get todoSortCreation => 'Дата стварэння';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Няма';
  @override
  String get todoMorePriorities => 'Больш…';
  @override
  String get todoPriorityTitle => 'Прыярытэт';
  @override
  String get todoNoDueDate => 'Без тэрміна';
  @override
  String get todoNoReminder => 'Без напаміну';
  @override
  String get todoAddProject => '+ Праект';
  @override
  String get todoAddContext => '@ Кантэкст';
  @override
  String get todoAddHashtag => '# Метка';
  @override
  String get todoColumnProjects => 'Праекты';
  @override
  String get todoColumnContexts => 'Кантэксты';
  @override
  String get todoColumnTags => 'Метки';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Напамінні заданняў';
  @override
  String get todoReminderChannelDescription =>
      'Запланаваныя паведамленні для заданняў з часам напаміну.';
  @override
  String get todoReminderBody => 'Напамін задання';
  @override
  String get todoReminderFallbackTitle => 'Напамін задання';
  @override
  String get todoReminderBlocked =>
      'Паведамленні выключаны, таму напамінні не будуць паказвацца.';
  @override
  String get todoReminderBattery =>
      'Для Niman уключана аптымізацыя акумулятара. Сістэма можа спыніць '
      'праграму, і чакаваныя напамінні могуць не прыйсці.';
  @override
  String get todoReminderInexact =>
      'Гэты прыбор не падтрымлівае дакладныя напамінні, таму напамін можа '
      'прыйсці на некалькі хвілін пазней, калі экран выключаны.';
  @override
  String get reminderShowTokensTitle => 'Мэткі ў паведамленнях напамінаў';
  @override
  String get reminderShowTokensSubtitle =>
      'Пакідае +праект, @кантэкст і #метку ў паведамленні. Калі выключана — '
      'толькі тэкст задання.';
  @override
  String get todoReminderFixAction => 'Адкрыць налады';
  @override
  String get todoReminderDismissAction => 'Зачыніць';
  @override
  String get todoReminderDue => 'Тэрмін';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'Добра';
  @override
  String get actionCancel => 'Адмяніць';
  @override
  String get actionDownload => 'Спампаваць';
  @override
  String get actionCreate => 'Стварыць';
  @override
  String get actionNew => 'Новы';
  @override
  String get actionSave => 'Захаваць';
  @override
  String get actionClear => 'Ачысціць';
  @override
  String get actionChoose => 'Абраць';
  @override
  String get actionDelete => 'Выдаліць';
  @override
  String get actionRename => 'Перайменаваць';
  @override
  String get renameNameInvalid =>
      'Назва змяшчае знак, які файлавая сістэма не прымае.';
  @override
  String renameNameTaken(String name) => 'У гэтай папцы ўжо ёсць «$name».';
  @override
  String get actionMove => 'Перамясціць';
  @override
  String get actionDuplicate => 'Дубляваць';
  @override
  String get saveAndClose => 'Захаваць і зачыніць';
  @override
  String get closeUnsavedTitle => 'Незахаваныя змены';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '«${names.first}» мае незархаваныя змены. '
          'Захаваць перад зачыненнем?';
    }
    return 'У ${names.length} заўвагах ёсць незархаваныя змены. '
        'Захаваць перад зачыненнем?';
  }

  @override
  String get closeSaveFailed =>
      'Захаванне не ўдалося; заўвага застаецца адкрытай.';
  @override
  String get actionRestore => 'Аднавіць';
  @override
  String get actionEmpty => 'Ачысціць';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Схаваць бакавую панэль';
  @override
  String get showSidebarTooltip => 'Паказаць бакавую панэль';
  @override
  String get windowMinimizeTooltip => 'Зменшыць';
  @override
  String get windowMaximizeTooltip => 'Увялічыць';
  @override
  String get windowRestoreTooltip => 'Аднавіць';
  @override
  String get windowCloseTooltip => 'Зачыніць';
  @override
  String get tabFiles => 'Нататкі';
  @override
  String get tabSearch => 'Пошук';
  @override
  String get tabSettings => 'Налады';
  @override
  String get quickNoteTitle => 'Хуткая заўвага';
  @override
  String get treeEmpty => 'Заўваг яшчэ няма';
  @override
  String get railHidePlace => 'Схаваць з панэлі';
  @override
  String get emptyLibraryTitle => 'Тут пакуль нічога няма';
  @override
  String get emptyLibraryBody =>
      'Кожная заўвага — гэта файл Markdown у выбранай вамі папцы.';
  @override
  String get emptyLibraryWrite => 'Напісаць першую заўвагу';
  @override
  String get emptyLibraryWriteHint => 'Назавіце яе і пачніце пісаць';
  @override
  String get emptyLibraryImportFolderHint => 'Таксама сховішча Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Імпартаваць з Notion';
  @override
  String get emptyLibraryImportNotionHint => 'З экспартаванага файла';
  @override
  String get selectANote => 'Абярыце заўвагу';
  @override
  String get showListTooltip => 'Паказаць спіс';
  @override
  String get editRawTooltip => 'Рэдагаваць сыры тэкст';

  @override
  String get sortLastModified => 'Апошняе змяненне';

  @override
  String get sortDateCreated => 'Дата стварэння';

  @override
  String get sortSize => 'Памер';

  @override
  String get sortAscending => 'Па ўзрастанні';

  @override
  String get sortDescending => 'Па змяншэнні';
  @override
  String get viewList => 'Спіс';
  @override
  String get viewGrid => 'Сетка';
  @override
  String get viewGroup => 'Выгляд';
  @override
  String get folderUpTooltip => 'Уверх (Alt+Уверх)';
  @override
  String get breadcrumbMoreTooltip => 'Больш папак';
  @override
  String get libraryCrumb => 'Бібліятэка';
  @override
  String folderEmpty(String name) => 'У $name пакуль нічога няма';
  @override
  String get folderEmptyHint =>
      'Дакраніцеся +, каб стварыць тут нататку або папку.';
  @override
  String get newNoteTitle => 'Новая заўвага';
  @override
  String get newItemTooltip => 'Новае';
  @override
  String get closeMenuTooltip => 'Закрыць';
  @override
  String get shellActionFailed => 'Не ўдалося завяршыць дзеянне';
  @override
  String get newFolderTitle => 'Новая папка';
  @override
  String get newNoteSameFolder => 'Новая нататка ў той жа папцы';
  @override
  String get newFromTemplateSameFolder => 'Новая з шаблону ў той жа папцы';
  @override
  String trashOriginalPath(String path) => 'было ў $path';
  @override
  String get trashOriginalRoot => 'было ў корані бібліятэкі';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 элемент' : '$count элементаў';
  @override
  String get newNoteHere => 'Новая заўвага тут';
  @override
  String get newAudioNoteHere => 'Новая галасавая заўвага тут';
  @override
  String get newSlidesHere => 'Новая прэзентацыя тут';
  @override
  String get newFlashcardsHere => 'Новыя картачкі тут';
  @override
  String get newFolderHere => 'Новая папка тут';
  @override
  String get newListNoteTitle => 'Новая заўвага са спісам';
  @override
  String get newListNoteDefault => 'Мой спіс';
  @override
  String get setAsQuickNote => 'Усталяваць як хуткую заўвагу';
  @override
  String get currentQuickNote => 'Поточная хуткая заўвага';
  @override
  String pinnedSectionCount(int count) => 'Замацаваныя · $count';
  @override
  String get templateFolderTitle => 'Папка шаблонаў';
  @override
  String get newFromTemplateTitle => 'Новы з шаблона';
  @override
  String get newFromTemplateHere => 'Новы з шаблона тут';
  @override
  String get templateOpenFailed => 'Не ўдалося адкрыць шаблон';
  @override
  String get templateFormTitle => 'Запоўніць шаблон';
  @override
  String get templateFormBacklink => 'Зваротная спасылка';
  @override
  String get templateFormNoNote => 'Без заўвагі';
  @override
  String get templateFormPickNote => 'Абраць заўвагу';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Плейсхолдеры шаблона';
  @override
  String get templateHelpSubtitle =>
      'Дата, назва і іншыя значэнні для запаўнення';
  @override
  String get quickNoteSubtitle =>
      'Нататка, якую адкрывае ўкладка хуткай нататкі';
  @override
  String get listFolderSubtitle => 'Новыя спісы спраў';
  @override
  String get templateFolderSubtitle => 'Крыніца для «Новай з шаблону»';
  @override
  String get attachmentsFolderSubtitle =>
      'Малюнкі і аўдыё, устаўленыя ў нататку';
  @override
  String get templateHelpIntro =>
      'Шаблон — звычайная заўвага з адтулінамі. Пры стварэнні заўвагі з '
      'яго тэкст капіюецца, а адтуліны запаўняюцца.';
  @override
  String get templateHelpUnknown =>
      'Плейсхолдер, які Niman не ведае, застаецца так, як запісаны: '
      'памылка з клавіятуры бачная ў заўвазе, а не выдаляецца ціха';
  @override
  String get templateHelpValuesTitle => 'Значэнні';
  @override
  String get templateHelpTitleBody =>
      'Імя, якое павінна атрымаць створаная заўвага.';
  @override
  String get templateHelpDateBody =>
      'Сёння і бягучы час. Абодва прымаюць фармат: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Дата і час разам.';
  @override
  String get templateHelpUuidBody =>
      'Новы унікальны ідэнтыфікатар, розны пры кожным выкарыстанні.';
  @override
  String get templateHelpCounterBody =>
      'Лічыльнік, які лічыць па назве, захоўваецца паміж запускамі: першая '
      'заўвага піша 1, наступная — 2. Тая ж назва ў заўвазе піша той самы '
      'лічыльнік; спалучце з |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Пастаўце курсор сюды пры стварэнні заўвагі; сімвал не запісваецца. '
      'Першы сімвал перамагае, без фільтраў, толькі ў новых заўвагах — і '
      'клавіятура адкрываецца нават калі autofocus выключаны.';
  @override
  String get templateHelpDatesTitle => 'Запісванне даты';
  @override
  String get templateHelpDatesBody =>
      'Гэтыя пазначаюць часткі даты ў фармаце. Усё астатняе — буквальна, '
      'ўключна з тэкстам у звычайных лапках. Назвы месяцаў і дзён тыжня '
      'выкарыстоўваюць мову праграмы.';
  @override
  String get templateHelpYear => 'год: 2026, 26';
  @override
  String get templateHelpMonth => 'месяц: 03, 3, сакавік, сак';
  @override
  String get templateHelpDay => 'дзень: 09, 9, панядзелак, пан';
  @override
  String get templateHelpTime => 'гадзіны, хвіліны, секунды';
  @override
  String get templateHelpWeek => 'ISO-тыдзень і квартал: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Фільтры';
  @override
  String get templateHelpFiltersBody =>
      'Пасля значэння могуць ісці фільтры, якія застасоўваюцца злева направа.';
  @override
  String get templateHelpCaseBody =>
      'ВЕЛІКІЯ, малыя літары і першая літара кожнага слова. '
      'Слова, запісанае вялікімі літарамі, застаецца незменным.';
  @override
  String get templateHelpSlugBody =>
      'Фарма спасылкі з тэксту, каб стварыць вікіспасылку.';
  @override
  String get templateHelpPadBody =>
      'Абрэзае краі; дапаўняе нулямі да патрэбнай шырыні; альтэрнатыва, '
      'калі значэнне пустое.';
  @override
  String get templateHelpShiftBody =>
      'Зрушвае дату на дні, тыдні, месяцы або гады — канферэнцыя праз '
      'тыдзень, дакумент з мінулага месяца.';
  @override
  String get templateHelpSnapBody =>
      'Прымацавае дату да пачатку або канца тыдня, месяца ці года.';
  @override
  String get templateHelpAskTitle => 'Запытаць нешта';
  @override
  String get templateHelpAskBody =>
      'Перад стварэннем заўвагі паказваецца форма з палямі пытанняў — і '
      'адна зваротная спасылка, калі шаблон яе патрабуе. Той самы сімвал '
      'двойчы — гэта пытанне, і адказ на яго запаўняе ўсе з’яўленні — папку '
      'і імя файла.';
  @override
  String get templateHelpAskFieldBody =>
      'Поле, аб якім пытаюць; тэкст пасля другой коскі — пачатковае '
      'значэнне.';
  @override
  String get templateHelpChoiceBody => 'Выбар са спіса, аддзеленага коскамі.';
  @override
  String get templateHelpWhereTitle => 'Куды ідзе заўвага';
  @override
  String get templateHelpWhereBody =>
      'Гэта не тэкст: гэта кіраванні, якія жывуць у блоку niman: метаданных '
      'шаблону. Блок апрацоўваецца і выдалаецца, каб яго ніколі не паказвалі '
      'у заўвазе. Значэнне можа змяшчаць плейсхолдэры.';
  @override
  String get templateHelpFolderBody =>
      'Папка, у якой ствараецца заўвага; ствараецца, калі не існуе. Без яе '
      'заўвага ідзе туды, дзе вы былі.';
  @override
  String get templateHelpFilenameBody =>
      'Як называюць заўвагу. Шаблон, у якім гэта ўказана, не пытае імя.';
  @override
  String get templateHelpAppendBody =>
      'Дадае да заўвагі, калі яна ўжо існуе, замест стварэння новай. Так '
      'штомесячная сустрэча становіцца адным файлом.';
  @override
  String get templateHelpOpenBody =>
      'Што адбываецца, калі заўвага існуе: рэдактар (па змаўчанні), прагляд '
      'або нічога не адбываецца — заўвага арганізуецца, і вы '
      'застаецеся там, дзе былі.';
  @override
  String get templateHelpAroundTitle => 'Адкуль яна прыходзіць';
  @override
  String get templateHelpParentBody =>
      'Заўвага, якую вы абіраеце ў форме; запішыце [[{{parent}}]] як '
      'зваротную спасылку.';
  @override
  String get templateHelpFolderValueBody => 'Папка, куды ідзе заўвага.';
  @override
  String get templateHelpProjectBody =>
      'Папка праекта, у якім ствараецца нататка; пустая па-за праектам.';
  @override
  String get templateHelpClipboardBody =>
      'Што ў буферы абмену і вылучана ў рэдактары, калі заўвага пачалася '
      'там.';
  @override
  String get templateHelpIncludeTitle => 'Паўторнае выкарыстанне частак';
  @override
  String get templateHelpIncludeBody =>
      'Уставіце іншы шаблон, каб некалькі шаблонаў дзялілі адзін правераны '
      'спіс. Пошук спачатку ідзе ў папцы шаблонаў, .md можна прапусціць. '
      'Тыя самыя пытанні ідуць у тую саму форму.';
  @override
  String get templateHelpExampleTitle => 'Усё ў адным месцы';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ шаблон „$path” не існуе';
  @override
  String includeCycle(String path) => '⚠ „$path” уключае само сябе';
  @override
  String includeTooDeep(String path) => '⚠ „$path” ўбудавана занадта глыбока';
  @override
  String get frontmatterTitle => 'Уласцівасці';
  @override
  String get frontmatterPanelTitle => 'Панэль уласцівасцей';
  @override
  String get frontmatterPanelSubtitle =>
      'Паказвае ўласцівасці нататкі над ёй. Згорнуты, пакуль вы яго '
      'не адкрыеце.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Панэль уласцівасцей у рэжыме крыніцы';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Паказваць яе і над зыходным тэкстам, дзе блок frontmatter ужо '
      'бачны.';

  @override
  String get convertHtmlOnPasteTitle => 'Пераўтвараць HTML пры ўстаўцы';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Тэкст, скапіяваны з вэб-старонкі, уставіцца як Markdown. Каманда '
      '«Уставіць як Markdown» тады ўстаўляе звычайны тэкст.';
  @override
  String get smartTypographyTitle => 'Разумная тыпаграфіка';
  @override
  String get smartTypographySubtitle =>
      'Пры наборы простыя двукоссі становяцца тыпаграфскімі паводле '
      'мовы нататкі, -- становіцца кароткай рыскай, --- доўгім '
      'працяжнікам, а ... шматкроп’ем. Ніколі ў кодзе, формулах або '
      'ўласцівасцях.';
  @override
  String get frontmatterShowRaw => 'Чысты YAML';
  @override
  String get frontmatterShowFields => 'Палі';
  @override
  String get frontmatterAddField => 'Дадаць уласцівасць';
  @override
  String get frontmatterNewField => 'Новая ўласцівасць';
  @override
  String get frontmatterEditField => 'Рэдагаваць уласцівасць';
  @override
  String get frontmatterKeyLabel => 'Ключ';
  @override
  String get frontmatterValueLabel => 'Значэнне';
  @override
  String get frontmatterTypeLabel => 'Тып';
  @override
  String get frontmatterListHint => 'Раздзяляйце элементы коскамі';
  @override
  String get frontmatterRemoveField => 'Выдаліць уласцівасць';
  @override
  String get frontmatterNoFields => 'Няма ўласцівасцей';
  @override
  String get frontmatterKeyUnavailable =>
      'Такая ўласцівасць ужо існуе, і яе нельга рэдагаваць тут.';
  @override
  String get frontmatterTypeText => 'тэкст';
  @override
  String get frontmatterTypeNumber => 'лік';
  @override
  String get frontmatterTypeDate => 'дата';
  @override
  String get frontmatterTypeBoolean => 'лагічнае';
  @override
  String get frontmatterTypeList => 'спіс';
  @override
  String frontmatterInvalid(String reason) =>
      'Не ўдалося прачытаць метаданныя: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Не ўдалося прачытаць метаданныя „$template”, таму папка і імя файла '
      'не застасоўваліся: $reason';
  @override
  String get templatePickerTitle => 'Выбар шаблона';
  @override
  String templatePickerEmpty(String folder) =>
      'Шаблонаў яшчэ няма. Палажыце заўвагу ў $folder/ і яна стане '
      'шаблонам.';

  // Tree actions.
  @override
  String get actionPin => 'Замацаваць';
  @override
  String get actionUnpin => 'Адмацаваць';
  @override
  String get pinToWidget => 'Замацаваць у віджэце';
  @override
  String get pinnedForWidget =>
      'Замацавана: дадайте віджет «Нотатка» на галоўны экран';
  @override
  String get pinWidgetUnavailable =>
      'Віджэты галоўнага экрана даступныя ў Android';

  @override
  String get widgetOffTodo => 'Заданні адключаны ў гэтай бібліятэцы';
  @override
  String get widgetOffStudy => 'Вывучэнне адключана ў гэтай бібліятэцы';
  @override
  String get widgetOffWidgets =>
      'Віджэты галоўнага экрана адключаны ў гэтай бібліятэцы';
  @override
  String get widgetOpenFeatures => 'Адкрыць функцыі';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Паказаць у файлавым менеджары';
  @override
  String get openInDefaultApp => 'Адкрыць у прадвызначанай праграме';
  @override
  String get newTab => 'Новая ўкладка';
  @override
  String get launcherRecent => 'Апошнія нататкі';
  @override
  String get openNotesTooltip => 'Адкрытыя нататкі';
  @override
  String get closeTabTooltip => 'Закрыць';
  @override
  String get openInNewTab => 'Адкрыць у новай укладцы';
  @override
  String get splitRight => 'Падзяліць управа';
  @override
  String get splitDown => 'Падзяліць уніз';
  @override
  String get moveToOtherPane => 'Перамясціць у іншую панэль';
  @override
  String get openBeside => 'Адкрыць збоку';
  @override
  String get actionOpen => 'Адкрыць';
  @override
  String get revealInTree => 'Паказаць у дрэве';
  @override
  String get closeAllNotes => 'Закрыць усе';
  @override
  String get tabCloseOthers => 'Закрыць астатнія';
  @override
  String get tabCloseToRight => 'Закрыць справа';
  @override
  String get copyPathAction => 'Скапіраваць шлях';
  @override
  String get copyAsWikilinkAction => 'Скапіраваць як вікіспасылку';
  @override
  String get sidePanelTooltip => 'Паказаць або схаваць бакавую панэль';
  @override
  String get historyAllVersions => 'Усе версіі';
  @override
  String get commandPaletteTitle => 'Палітра каманд';
  @override
  String get goToNoteTitle => 'Перайсці да нататкі';
  @override
  String get paletteGroupNote => 'Нататка';
  @override
  String get paletteGroupEditor => 'Рэдактар';
  @override
  String get paletteGroupView => 'Выгляд';
  @override
  String get paletteGroupLibrary => 'Бібліятэка';
  @override
  String get paletteGroupGoTo => 'Перайсці';
  @override
  String get appMenuTooltip => 'Меню';
  @override
  String get appMenuHelp => 'Даведка';
  @override
  String get macMenuWindow => 'Акно';
  @override
  String get paletteGroupJournal => 'Дзённік';
  @override
  String get journalToday => 'Сённяшні запіс';
  @override
  String get journalPrevious => 'Папярэдні запіс';
  @override
  String get journalNext => 'Наступны запіс';
  @override
  String get commandNeedJournalEntry => 'Патрэбны адкрыты запіс дзённіка';
  @override
  String journalCreateAsk(String day) => 'Для $day яшчэ няма запісу. Стварыць?';
  @override
  String journalTemplateMissing(String path) =>
      'Не ўдалося прачытаць шаблон дзённіка $path: запіс створаны без яго.';
  @override
  String get journalIntro =>
      'Адна нататка на дзень, створаная з шаблону, калі ты ўпершыню адкрываеш '
      'гэты дзень. Гэтыя налады падарожнічаюць разам з бібліятэкай.';
  @override
  String get journalFolderTitle => 'Папка дзённіка';
  @override
  String get journalFolderSubtitle => 'Куды ідуць запісы';
  @override
  String get journalEntryNameTitle => 'Назва запісу';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM або M, DD або D для даты; / стварае папку; тэкст у 'двукоссі' "
      'застаецца як ёсць';
  @override
  String journalEntryNamePreview(String path) => 'Сённяшні запіс: $path';
  @override
  String get journalEntryNameInvalid =>
      'Патрэбны YYYY, месяц (MM або M) і дзень (DD або D), і нічога, чаго не '
      'можа змяшчаць назва файла';
  @override
  String get journalTemplateTitle => 'Шаблон';
  @override
  String get journalTemplateSubtitle => 'З чаго пачынаецца новы запіс';
  @override
  String get journalTemplateNone => 'Няма: загаловак з датай';
  @override
  String get journalDayStartTitle => 'Новы дзень пачынаецца а';
  @override
  String get journalDayStartSubtitle =>
      'Позна кладзешся? А 04:00 ноч застаецца на папярэднім дні';
  @override
  String get journalRecent => 'Нядаўнія';
  @override
  String journalStreak(int days) => 'Серыя ў днях: $days';
  @override
  String get journalOnThisDay => 'У гэты дзень';
  @override
  String get journalWeeklyReview => 'Агляд тыдня';
  @override
  String get journalTasksDone => 'Выкананыя задачы';
  @override
  String get journalWeekEmpty => 'На гэтым тыдні нічога';
  @override
  String get journalNoEntry => 'Няма запісу на гэты дзень';
  @override
  String get journalOpenEntry => 'Адкрыць';
  @override
  String get journalNewEntry => 'Новы запіс дзённіка';
  @override
  String get journalShowCalendar => 'Паказаць каляндар';
  @override
  String get journalFabToday => 'Сённяшні запіс дзённіка';
  @override
  String get journalEvents => 'Падзеі';
  @override
  String get journalDayEntry => 'Запіс дня';
  @override
  String get journalDayTasks => 'Заданні дня';
  @override
  String journalWeek(int week) => 'Тыдзень $week';
  @override
  String journalDueOn(String day) => 'Тэрмін $day';
  @override
  String get commandsTitle => 'Каманды';
  @override
  String get commandsIntro =>
      'Палітра каманд прапануе толькі тыя каманды, якія можна выканаць там, '
      "дзе вы ёсць. Тут усе, і калі кожная з'яўляецца.";
  @override
  String get commandsKeysNote =>
      'Тут нічога не змяняецца. Клавішы — тыя, што зададзены ў раздзеле '
      '«Комбінацыі клавіш», і яны ідуць за кожнай зменай там.';
  @override
  String get commandsOpenShortcuts =>
      'Змяніць клавішы ў раздзеле «Комбінацыі клавіш»';
  @override
  String get commandsChangeKeyTooltip =>
      'Змяніць у раздзеле «Комбінацыі клавіш»';
  @override
  String get commandsSubtitle => 'Што можа выканаць палітра каманд, і калі';
  @override
  String get keyboardShortcutsSubtitle => 'Змяніць клавішы кожнай каманды';
  @override
  String get commandNeedNone => 'Заўсёды даступна';
  @override
  String get commandNeedOpenNote => 'Патрэбна адкрытая нататка';
  @override
  String get commandNeedTextNote => 'Патрэбна адкрытая тэкставая нататка';
  @override
  String get commandNeedProseNote => 'Патрэбна празаічная нататка';
  @override
  String get commandNeedWideWindow => 'Толькі ў шырокім акне';
  @override
  String get commandNeedDesktop => "Толькі на камп'ютары";
  @override
  String get commandNeedNotInZen => 'Не ў рэжыме Дзэн';
  @override
  String get commandNeedZenRoom => "Камп'ютар, з нататкай, адкрытай ва ўкладцы";
  @override
  String get commandNeedPreview => 'З уключаным праглядам, у тэкставай нататцы';
  @override
  String get commandNeedTwoEditors => 'З абодвума ўключанымі рэдактарамі';
  @override
  String get searchBoxLabel => 'Шукаць або выканаць';
  @override
  String get searchCloseTooltip => 'Закрыць пошук';
  @override
  String get paletteAll => 'Усе';
  @override
  String get paletteShowAllBeside => 'Паказаць усе вынікі збоку';
  @override
  String get paletteShowAll => 'Паказаць усе вынікі';
  @override
  String paletteNewNote(String text) => 'Новая заўвага «$text»';
  @override
  String get paletteFilterFooter => 'tab фільтраваць';
  @override
  String get paletteHint => 'Шукаць нататкі, заданні і каманды';
  @override
  String get paletteNoResults => 'Нічога не знойдзена';
  @override
  String get paletteCommands => 'Каманды';
  @override
  String get paletteNotes => 'Нататкі';
  @override
  String get paletteFooter => '↑↓ перамяшчэнне · ↵ выбраць · esc закрыць';
  @override
  String get paletteFooterTouch =>
      'Крані, каб выканаць · шпілька трымае зверху';
  @override
  String get palettePinned => 'Прышпіленыя';
  @override
  String get palettePin => 'Прышпіліць';
  @override
  String get paletteUnpin => 'Адшпіліць';
  @override
  String get palettePinFooter => 'alt+P прышпіліць';
  @override
  String get spellCheckScanning => 'Праверка нататкі…';
  @override
  String get spellCheckAgain => 'Праверыць зноў';
  @override
  String spellCheckCapped(int count) =>
      'Паказаны першыя $count: выпраўце некалькі і праверце зноў, каб '
      'убачыць астатнія';
  @override
  String get dropHint =>
      'Перацягніце файлы Markdown, каб адкрыць іх, або папку, каб '
      'імпартаваць яе';
  @override
  String get dropNothing =>
      'Працоўны стол не перадаў ніводнага файла пры гэтым перацягванні.';
  @override
  String get importFolderAction => 'Імпартаваць';
  @override
  String get notionImportTitle => 'Імпарт экспарту Notion';
  @override
  String get notionImportFailed => 'Не ўдалося імпартаваць экспарт Notion';
  @override
  String get icsImportTitle => 'Імпарт падзей з файла .ics';
  @override
  String get icsExportTitle => 'Экспарт падзей у файл .ics';
  @override
  String icsImported(int count) => 'Імпартавана падзей: $count';
  @override
  String icsDuplicates(int count) => 'Ужо ў календары: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Паўторныя падзеі, запісаныя па днях: $events, усяго падзей: $lines';
  @override
  String icsUnsupported(int count) =>
      'Паўторныя падзеі толькі ў першы дзень: $count';
  @override
  String icsSkipped(int count) => 'Прапушчана: $count';
  @override
  String get icsImportFailed => 'Не ўдалося імпартаваць гэты файл';
  @override
  String icsExported(int count) => 'Экспартавана падзей: $count';
  @override
  String get icsExportAll => 'Усе падзеі';
  @override
  String get icsExportRange => 'Выбраць перыяд…';
  @override
  String get icsExportQuestion => 'Якія падзеі экспартаваць?';
  @override
  String dropRejected(String names) =>
      'Тут адкрываюцца толькі файлы Markdown, кнігі EPUB і папкі: $names';
  @override
  String importFolderTitle(String name) => 'Імпартаваць «$name»?';
  @override
  String importFolderBody(int count) =>
      'Яе файлы Markdown ($count) будуць скапіяваны ў новую папку '
      'бібліятэкі. Сама папка застанецца як ёсць.';
  @override
  String importFolderDone(String folder) => 'Імпартавана ў $folder';
  @override
  String importFolderEmpty(String name) => 'У $name няма файлаў Markdown';
  @override
  String get importFolderSettingsTitle => 'Імпартаваць папку';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Яе файлы Markdown ($notes) капіруюцца, а вэб-старонкі ($pages) '
      'пераўтвараюцца ў нататкі ў новай папцы бібліятэкі. Зыходная папка '
      'застаецца як ёсць.';
  @override
  String get importFolderTooLarge => 'Гэта папка завялікая для імпарту';
  @override
  String get importFolderFailed => 'Не ўдалося імпартаваць папку';
  @override
  String get importFolderReading => 'Чытанне папкі…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Імпартавана ў $folder (прапушчана файлаў: $count)';
  @override
  String get epubConvertCommand => 'Пераўтварыць EPUB у Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Пераўтварыць EPUB у Markdown';
  @override
  String get epubConvertReading => 'Чытанне кнігі…';
  @override
  String get convertPerChapter => 'Адна нататка на раздзел';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Нататкі: $notes · папкі: $folders';
  @override
  String get convertOneNote => 'Адна нататка';
  @override
  String get convertOneNoteDetail => 'Уся кніга ў адной нататцы';
  @override
  String get convertInto => 'У';
  @override
  String get convertTargetNote => 'Заўвага Markdown';
  @override
  String get convertStart => 'Пераўтварыць';
  @override
  String convertProgress(int done, int total) => 'Запіс $done з $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Пераўтворана ў $made (нататкі: $notes, выявы: $pictures)';
  @override
  String get epubConvertProtected =>
      'Гэта кніга абароненая (DRM): яе тэкст нельга пераўтварыць';
  @override
  String epubConvertNotABook(String name) =>
      '«$name» не з’яўляецца чытэльным EPUB';
  @override
  String get epubConvertTooLarge => 'Гэта кніга завялікая для пераўтварэння';
  @override
  String get addBookToLibrary => 'Дадаць у бібліятэку';
  @override
  String addBookFailed(String name) => 'Не ўдалося дадаць $name у бібліятэку';
  @override
  String get convertChapterName => 'Раздзел {n}';
  @override
  String get convertOpening => 'Пачатковыя старонкі';
  @override
  String get convertContents => 'Змест';
  @override
  String get epubConvertPickTitle => 'Выберыце EPUB для пераўтварэння';
  @override
  String get htmlConvertCommand => 'Пераўтварыць HTML у Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Пераўтварыць файл HTML у Markdown';
  @override
  String get htmlConvertPickTitle => 'Выберыце файл HTML для пераўтварэння';
  @override
  String get htmlConvertReading => 'Чытанне старонкі…';
  @override
  String htmlConvertMany(int count) => 'Файлы HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '«$name» не ўдалося прачытаць';
  @override
  String get htmlConvertTooLarge =>
      'Гэтая старонка завялікая для пераўтварэння';
  @override
  String get htmlConvertCharset =>
      'Кадзіроўка тэксту гэтай старонкі не падтрымліваецца';
  @override
  String get htmlDropTitle => 'Што рабіць з перацягнутым HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Стварыць нататку са старонкі разам з малюнкамі';
  @override
  String get htmlDropAttach => 'Далучыць';
  @override
  String get htmlDropAttachDetail =>
      'Захаваць файл разам з адкрытай нататкай як ёсць';
  @override
  String get htmlDropBoth => 'Далучыць і пераўтварыць';
  @override
  String get htmlDropBothDetail =>
      'Захаваць файл разам з адкрытай нататкай і стварыць нататку са старонкі';
  @override
  String get htmlDropNeedsNote =>
      'Каб далучыць, у бібліятэцы павінна быць адкрыта нататка';
  @override
  String get openFileTitle => 'Адкрыць файл';
  @override
  String get outsideFileNote =>
      'Па-за бібліятэкай: захоўваецца там, дзе ляжыць, без індэкса, без '
      'гісторыі, спасылкі не адкрываюцца';
  @override
  String get typewriterOn => 'Уключыць рэжым друкавальнай машынкі';
  @override
  String get typewriterOff => 'Выключыць рэжым друкавальнай машынкі';
  @override
  String get typewriterTitle => 'Рэжым друкавальнай машынкі';
  @override
  String get formatNoteTitle => 'Упарадкаваць Markdown';
  @override
  String get formatNoteDone => 'Нататка ўпарадкавана.';
  @override
  String get exportTitle => 'Экспарт';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Па-за праграмай';
  @override
  String get exportDestinationOutsideDetail =>
      'Захаваць туды, дзе вы выберыце, праз сістэмнае акно';
  @override
  String get exportDestinationLibrary => 'У бібліятэку';
  @override
  String get exportDestinationLibraryDetail =>
      'Запісаць у тэчку гэтай бібліятэкі';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Экспарт «$name» як $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Экспарт';
  @override
  String get pdfPaperTitle => 'Папера PDF';
  @override
  String get pdfPaperSubtitle =>
      'Аркуш, на якім друкуецца экспартаваны PDF, для ўсіх бібліятэк';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Экспартавана ў $place';
  @override
  String exportFailed(Object error) => 'Не ўдалося экспартаваць: $error';
  @override
  String get exportSelectionName => 'Выбранае';
  @override
  String get exportLibraryTitle => 'Экспарт бібліятэкі…';
  @override
  String get exportNoteTitle => 'Экспарт заўвагі…';
  @override
  String get exportNoteOpenOne => 'Адкрыйце заўвагу, каб яе экспартаваць';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Кніга без метаданых';
  @override
  String get exportEpubNoIndex =>
      'У гэтай тэчцы няма index.md у яе корані. Кніга атрымае назву '
      'тэчкі і не будзе мець аўтара, вокладкі ці серыі.';
  @override
  String get exportEpubNoFrontmatter =>
      'У index.md няма фронтматэру. Кніга атрымае назву тэчкі і не '
      'будзе мець аўтара, вокладкі ці серыі.';
  @override
  String get exportAnyway => 'Усё роўна экспартаваць';
  @override
  String get exportPdfPicture =>
      'PDF — гэта малюнак старонак; усталюйце браўзер, каб атрымаць '
      'выдзяляльны тэкст.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Памылка рухавіка PDF ($reason): нататка была намалявана як '
      'выява.';

  @override
  String get exportPdfNoEngineTitle => 'PDF як выява';

  @override
  String get exportPdfNoEngine =>
      'На гэтай машыне не знойдзены браўзэр. Нататка малюецца як '
      'выява старонак: тэкст нельга выдзеліць ці шукаць, а доўгая '
      'нататка патрабуе больш часу.';
  @override
  String get lintFixAll => 'Выправіць усё';
  @override
  String get lintTooLong => 'Гэтая нататка занадта доўгая для праверкі тут.';
  @override
  String get formatNoteAlreadyTidy => 'Нататка ўжо была ўпарадкавана.';
  @override
  String get lintRulesTitle => 'Правілы Markdown';
  @override
  String get lintRulesSubtitle =>
      'Што ўпарадкоўвае: пустыя радкі ў спісах, пазнакі задач, прабелы пасля '
      'маркера і блокі коду.';
  @override
  String get lintRulesReset => 'Вярнуць перадвызначаныя';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Усе $all' : '$on з $all';
  @override
  String get lintRuleTightLists => 'Шчыльныя спісы';
  @override
  String get lintRuleTaskMarker => 'Пазнакі задач';
  @override
  String get lintRuleListSpacing => 'Прабелы ў спісах';
  @override
  String get lintRuleClosingFence => 'Закрыццё блока коду';
  @override
  String get lintRuleFenceLanguage => 'Мова блока коду';
  @override
  String get lintRuleJoinWrappedItems =>
      'Аб’ядноўваць перанесеныя элементы спісу';
  @override
  String get lintRuleJoinParagraphLines => 'Аб’ядноўваць перанесеныя абзацы';
  @override
  String get lintRuleSplitParagraphLines => 'Падзяляць радкі на абзацы';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Ператвараць прымусовыя разрывы радка ў абзацы';
  @override
  String get tidyOnCloseTitle => 'Упарадкоўваць Markdown пры закрыцці';
  @override
  String get tidyOnCloseSubtitle =>
      'Калі вы закрываеце нататку, якую змянялі, яе Markdown '
      'упарадкоўваецца, як камандай «Упарадкаваць Markdown». Нататкі '
      'большыя за 4 МБ застаюцца як ёсць.';
  @override
  String get typewriterSubtitle =>
      'Трымаць радок, які вы пішаце, пасярэдзіне рэдактара';
  @override
  String get zenMode => 'Рэжым дзэн';
  @override
  String get zoomIn => 'Павялічыць';
  @override
  String get zoomOut => 'Паменшыць';
  @override
  String get zoomReset => 'Скінуць маштаб';
  @override
  String get zenModeEnter => 'Увайсці ў рэжым дзэн';
  @override
  String get zenModeLeave => 'Выйсці з рэжыму дзэн';
  @override
  String get keySpace => 'Прабел';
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
  String get keyArrowUp => 'Уверх';
  @override
  String get keyArrowDown => 'Уніз';
  @override
  String get keyArrowLeft => 'Улева';
  @override
  String get keyArrowRight => 'Управа';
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
  String get shortcutNone => 'Няма спалучэння';
  @override
  String get shortcutRestoreDefaults => 'Аднавіць стандартныя';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Вярнуць усе спалучэнні, як у Niman па змаўчанні?';
  @override
  String get shortcutRevert => 'Вярнуць стандартнае';
  @override
  String get shortcutClear => 'Выдаліць спалучэнне';
  @override
  String get shortcutCapturePrompt =>
      'Націсніце клавішы. Esc і Tab таксама запісваюцца: выйсці можна праз '
      '«Скасаваць».';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Дадайце Ctrl, Alt або Meta: адна клавіша — для набору тэксту.';
  @override
  String get shortcutMove => 'Перанесці';
  @override
  String get shortcutUseAnyway => 'Усё роўна выкарыстаць';
  @override
  String get shortcutUndo => 'Адрабіць';
  @override
  String get shortcutRedo => 'Паўтарыць';
  @override
  String shortcutCaptureTitle(String command) => 'Клавішы для «$command»';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys ужо ў «$other». Перанесці сюды? «$other» застанецца без '
      'спалучэння.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys таксама $what у тэкставых палях і рэдактары. Там яго возьме '
      'ваша каманда.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys таксама $what у тэкставых палях і рэдактары. Там яго возьме гэты '
      'клавіш курсора.';
  @override
  String get openFileMissing => 'Файла гэтай заўвагі няма на дыску';
  @override
  String get openFileFailed => 'Не ўдалося адкрыць гэтую заўвагу па-за Niman';
  @override
  String get attachmentUnreadable => 'Не ўдалося паказаць гэты файл.';
  @override
  String get attachmentMissing => 'Гэтага файла няма на дыску.';
  @override
  String get attachmentOpenFailed =>
      'Не ўдалося адкрыць гэты файл па-за Niman.';
  @override
  String get pictureEditAction => 'Павярнуць і абрэзаць';
  @override
  String get pictureRotateLeft => 'Павярнуць улева';
  @override
  String get pictureRotateRight => 'Павярнуць управа';
  @override
  String get pictureSaveCopy => 'Захаваць як копію';
  @override
  String get pictureReplace => 'Замяніць арыгінал';
  @override
  String pictureSaved(String name) => 'Захавана як $name';
  @override
  String get pictureReplaced => 'Заменена. Стары малюнак у кошыку.';
  @override
  String get pictureEditFailed => 'Не атрымалася захаваць малюнак.';
  @override
  String get copyPlaceLink => 'Скапіраваць спасылку на гэта месца';
  @override
  String get placeLinkCopied => 'Спасылка скапіравана';
  @override
  String pdfPageLabel(String name, int page) => '$name, с. $page';
  @override
  String get annotationsFolderTitle => 'Папка анатацый';
  @override
  String get annotationsFolderSubtitle =>
      'Нататкі з анатацыямі да PDF ці кнігі';
  @override
  String get captureFolderTitle => 'Папка вэб-захаванняў';
  @override
  String get captureFolderSubtitle =>
      'Вэб-старонкі і цытаты, захаваныя як новыя нататкі';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Папка экспарту';
  @override
  String get exportOpensInSubtitle => 'Дзе адкрываецца акно захавання экспарту';
  @override
  String get exportOpensInSystem => 'Там, дзе яго адкрые сістэма';
  @override
  String get exportOpensInLibrary => 'Папка гэтай бібліятэкі';
  @override
  String get annotationNoteSuffix => 'Анатацыя';
  @override
  String get annotateAction => 'Анатаваць';
  @override
  String get annotationCommentHint => 'Ваш каментарый';
  @override
  String get annotationSaved => 'Анатацыя захавана';
  @override
  String get annotationOpenNote => 'Адкрыць нататку';
  @override
  String get annotationFailed => 'Не ўдалося захаваць анатацыю';

  @override
  String get bookmarks => 'Закладкі';

  @override
  String get bookmark => 'Закладка';

  @override
  String get bookmarkAdd => 'Паставіць тут закладку';

  @override
  String get bookmarkRemove => 'Выдаліць закладку';

  @override
  String get bookmarkRemoved => 'Закладка выдалена';

  @override
  String get bookmarkFailed => 'Не ўдалося захаваць закладку';

  @override
  String get bookmarkNeedsLibrary =>
      'Дадайце ў бібліятэку, каб захоўваць закладкі.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Чытаць у рэжыме інкогніта';

  @override
  String get incognitoStop => 'Выключыць рэжым інкогніта';

  @override
  String get incognitoOn => 'Інкогніта: месца чытання не захоўваецца';

  @override
  String get incognitoTurnOff => 'Выключыць';

  @override
  String get incognitoAsk =>
      'Вярнуцца да захаванага месца ці працягнуць адсюль? Калі працягнуць, '
      'захаваным стане гэта месца.';

  @override
  String get incognitoGoBack => 'Вярнуцца да захаванага месца';

  @override
  String get incognitoGoOn => 'Працягнуць адсюль';

  @override
  String get bookmarksFilter => 'Фільтр закладак';

  @override
  String get bookmarksEmpty =>
      'Закладак пакуль няма. Кнопка закладкі захоўвае месца, якое вы чытаеце.';

  @override
  String get bookmarkRename => 'Перайменаваць закладку';

  @override
  String get movedToTrash => 'Перамешчана ў кошык';
  @override
  String get movedMessage => 'Перамешчана';
  @override
  String treeMarkedCount(int count) => 'Выбрана: $count';
  @override
  String get holidaysTitle => 'Святы';
  @override
  String get holidaysShownTitle => 'Святочныя ўпрыгожанні';
  @override
  String get holidaysShownSubtitle =>
      'Малюнак на галоўнай у святы, ніколі ў заўвагах';
  @override
  String get holidaysMotionTitle => 'Анімацыя';
  @override
  String get holidaysMotionSubtitle => 'Раз на дзень, менш за тры секунды';
  @override
  String get holidaysDaysTitle => 'Дні';
  @override
  String get holidaysDaysSubtitle =>
      'Спачатку святы тваёй мовы, выбірай па адным';
  @override
  String holidaysDaysValue(int on, int all) => '$on з $all';
  @override
  String get holidaysForEveryone => 'Для ўсіх';
  @override
  String get holidaysForLanguage => 'Для тваёй мовы';
  @override
  String get holidaysOthers => 'Іншыя';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Новы год',
    Holiday.valentine => 'Дзень святога Валянціна',
    Holiday.easter => 'Вялікдзень',
    Holiday.bookDay => 'Дзень кнігі',
    Holiday.halloween => 'Хэлоўін',
    Holiday.christmas => 'Каляды',
    Holiday.epiphany => 'Вадохрышча',
    Holiday.lunarNewYear => 'Месяцовы Новы год',
    Holiday.carnival => 'Карнавал',
    Holiday.firstMarch => 'Першае сакавіка (Mărțișor)',
    Holiday.midsummer => 'Купалле',
    Holiday.diwali => 'Дзівалі',
    Holiday.saintNicholas => 'Святы Мікалай',
  };
  @override
  String get treeBoxesTitle => 'Сцяжкі заўсёды бачныя';
  @override
  String get treeBoxesSubtitle =>
      'Сцяжок у канцы кожнага радка спісу файлаў дазваляе адзначыць яго '
      "клікам; адкрыццё нататкі не здымае адзнакі. Толькі на камп'ютары.";
  @override
  String get selectRowAction => 'Выбраць';
  @override
  String get selectAllInFolderAction => 'Выбраць усе файлы ў папцы';
  @override
  String get deselectInFolderAction => 'Зняць выбар з файлаў у папцы';
  @override
  String get selectionCloseTooltip => 'Зняць выбар з усяго';
  @override
  String get deletedMessage => 'Выдалена';
  @override
  String deleteForeverConfirm(String name) => '$name будзе канчаткова выдалена';

  @override
  String deleteNotesToo(int count) =>
      'Таксама выдаліць звязаныя нататкі ($count)';

  @override
  String get deleteFileOnly => 'Выдаліць толькі файл';
  @override
  String get chooseDestination => 'Абраць месца';
  @override
  String get libraryRoot => 'Каран бібліятэкі';
  @override
  String moveTitle(String name) => 'Перамясціць $name';
  @override
  String headingLevelLabel(int level) => 'Узровень загаловка $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Хуткай заўвагі яшчэ няма. Абярыце існуючую заўвагу або стварыце '
      'новую — хуткая заўвага будзе адкрывацца тут.';
  @override
  String get quickNoteChooseAction => 'Абраць заўвагу…';
  @override
  String get quickNoteCreateAction => 'Стварыць новую заўвагу…';
  @override
  String get quickNoteNewTitle => 'Новая хуткая заўвага';
  @override
  String get quickNotePickerTitle => 'Выбар хуткай заўвагі';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Новая папка';
  @override
  String get folderPickerEmpty => 'Папак яшчэ няма';
  @override
  String get folderPickerFilter => 'Фільтр папак';
  @override
  String get listFolderTitle => 'Папка спісаў';
  @override
  String get attachmentsFolderTitle => 'Папка ўкладанняў';

  // Trash (M1).
  @override
  String get trashEmpty => 'Кошык пусты';
  @override
  String get trashFilterHint => 'Фільтр па назве';
  @override
  String get trashNoMatches => 'Нічога не знойдзена';
  @override
  String get trashEmptyAction => 'Ачысціць кошык';
  @override
  String get trashEmptyConfirm =>
      'Гэта канчаткова выдаліць усё ў кошыку, уключна з элементамі, якія '
      'Niman туды не паклаў.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name будзе канчаткова выдалена (без аднаўлення)';
  @override
  String get trashDeletePermanently => 'Выдаліць канчаткова';
  @override
  String get trashActionFailed => 'Не ўдалося аднавіць або выдаліць заўвагу';
  @override
  String get trashEmptyFailed => 'Не ўдалося ачысціць кошык';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Адкрыйце папку з Markdown-заўвагамі як бібліятэку';
  @override
  String get openLibraryExisting => 'Адкрыць існуючую';
  @override
  String get openLibraryCreate => 'Стварыць новую';
  @override
  String get openLibraryCreateTitle => 'Стварыць новую бібліятэку';
  @override
  String get openLibraryFolderName => 'Назва папкі';
  @override
  String get openLibraryChooseFolder => 'Абраць папку бібліятэкі';
  @override
  String get openLibraryNoneInDocuments =>
      'Тут яшчэ няма бібліятэкі: стварыце яе.';
  @override
  String get openLibraryChooseParent =>
      'Абярыце папку, у якой будзе створана бібліятэка';
  @override
  String get openLibraryUnsupported =>
      'Гэтая папка не падтрымліваецца. Абярыце папку з сховішча прыбора.';
  @override
  String get indexingTitle => 'Індэксацыя…';
  @override
  String get indexingPartial =>
      'Індэксацыя яшчэ ідзе: вынікі могуць быць няпоўнымі.';
  @override
  String indexingCount(int done, int total) => '$done / $total заўваг';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Вашыя бібліятэкі';
  @override
  String get libraryUnreachable => 'Недаступная';
  @override
  String get libraryOpenedToday => 'Адкрыта сёння';
  @override
  String get libraryOpenedYesterday => 'Адкрыта ўчора';
  @override
  String libraryOpenedDaysAgo(int days) => 'Адкрыта $days дзён таму';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Адкрыта ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Зараз адкрыта';
  @override
  String get switchLibraryTitle => 'Змяніць бібліятэку';
  @override
  String get libraryForget => 'Забыць';
  @override
  String libraryForgetTitle(String name) => 'Забыць «$name»?';
  @override
  String get libraryForgetExplained =>
      'Яна знікне з гэтага спіса. Папкі, заўвагі і налады бібліятэкі '
      'заостаюцца незмененымі, і паўторнае адкрыццё вяртае яе на '
      'месца.';

  @override
  String get libraryForgetOpenExplained =>
      'Гэтая бібліятэка зараз адкрыта: спачатку яна зачыніцца, а потым '
      'знікне са спісу. Тэчка, нататкі і налады бібліятэкі ў ёй застаюцца '
      'некранутымі, і паўторнае адкрыццё верне яе назад.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Дазволіць доступ да файлаў';
  @override
  String get storageAccessNeeded =>
      'Niman не можа чытаць вашыя заўвагі без «Даступу да ўсіх файлаў». '
      'Дазвольце гэта, каб адкрыць бібліятэку.';
  @override
  String get storageAccessExplained =>
      'Niman чытае вашыя заўвагі як звычайныя файлы, таму Android павінен '
      'даць доступ да ўсіх файлаў. Нічога не адсылаецца, і чытаецца толькі '
      'абраная папка бібліятэкі.';
  @override
  String folderAccessDenied(Object error) =>
      'Сістэма не дазволіла доступ да папкі: $error';
  @override
  String folderPickFailed(Object error) => 'Выбар папкі не ўдаўся: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Шлях бібліятэкі';
  @override
  String get reindexTitle => 'Пераіндэксаваць зараз';
  @override
  String get reindexDone => 'Пераіндэксацыя завершана';
  @override
  String get reindexFailed => 'Не ўдалося перачытаць бібліятэку';
  @override
  String get closeLibraryTitle => 'Зачыніць бібліятэку';
  @override
  String get exportLogTitle => 'Экспартаваць журнал адлагоджвання';
  @override
  String get exportLogSubtitle =>
      'Захавайце зарэгістраваныя падзеі ў файл, які вы абярэце';
  @override
  String get exportLogEmpty => 'Буфер журнала пусты';
  @override
  String get quickNoteUnset => 'Не ўстаноўлена';
  @override
  String exportLogDone(Object target) => 'Журнал экспартаваны ў $target';
  @override
  String exportLogFailed(Object error) => 'Экспарт не ўдаўся: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      '«$term» не мае дакладнага супадзення цэлага слова';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Заменена $occurrences з’яўленняў «$term» у $notes заўвагах';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped адкрытых заўваг прапушчана)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '«$term» не мае дакладнага супадзення цэлага слова'
      '${only == null ? '' : ' — знойдзена толькі $only'}';
  @override
  String get replaceScopeWholeLibrary => 'уся бібліятэка';
  @override
  String replaceScopeNote(String note) => 'у $note';
  @override
  String replaceScopeNotes(int count) => count % 10 == 1 && count % 100 != 11
      ? 'у $count заўвазе'
      : 'у $count заўвагах';
  @override
  String replaceWriteFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? ' ($count заўвага не запісана)'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? ' ($count заўвагі не запісаны)'
      : ' ($count заўваг не запісана)';

  // About (issue #80).
  @override
  String get versionTitle => 'Версія';
  @override
  String get changelogTitle => 'Журнал змен';
  @override
  String get changelogEmpty => 'Запісы журналу змен недаступныя';
  @override
  String get changelogProjectsNotice =>
      'Праекты актыўна распрацоўваюцца: іх праца яшчэ можа змяніцца ў '
      'наступных абнаўленнях.';

  @override
  String changelogWhatsNew(String version) => 'Новае ў версіі $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Гісторыя';
  @override
  String get noteMenuTooltip => 'Дзеянні з заўвагай';
  @override
  String get historyCurrentVersion => 'Бягучая версія';
  @override
  String get historyCurrentSubtitle => 'Заўвага ў цяперашнім выглядзе';
  @override
  String get historyToday => 'Сёння';
  @override
  String get historyYesterday => 'Учора';
  @override
  String get historyReasonSession => 'перад рэдагаваннем';
  @override
  String get historyReasonInterval => 'падчас рэдагавання';
  @override
  String get historyReasonRestore => 'перад аднаўленнем';
  @override
  String get historyReasonSync => 'перад сінхранізацыяй';
  @override
  String get historyReasonReplace => 'перад заменай';
  @override
  String get historyReasonExternal => 'змененая па-за Niman';
  @override
  String get historyReasonUnknown => 'знойдзеная';
  @override
  String get historySyncBase => 'аснова сінхранізацыі';
  @override
  String get historyEmpty =>
      'Версій пакуль няма. Niman захоўвае адну, калі вы пачынаеце '
      'рэдагаваць заўвагу, а потым не часцей за адну раз на некалькі '
      'хвілін, пакуль вы пішаце.';
  @override
  String historyKept(int kept, int limit) => 'Захавана версій: $kept з $limit';
  @override
  String get historyBaseKept =>
      'Аснова сінхранізацыі захоўваецца і па-за лімітам.';
  @override
  String get historyOff =>
      'Гісторыя выключаная для гэтай бібліятэкі (Налады, Кошык і гісторыя).';
  @override
  String get historyKeepAction => 'Захаваць гэту версію…';
  @override
  String get historyKeepTitle => 'Захаваць версію як';
  @override
  String historyKeptDone(String name) => 'Захавана як "$name"';
  @override
  String get historyReasonKept => 'захавана ўручную';
  @override
  String get historyKeptRelease => 'Больш не захоўваць';
  @override
  String get historyCompareTooltip => 'Параўнаць дзве версіі';
  @override
  String get historyCompareAction => 'Параўнаць';
  @override
  String get historyComparePick => 'Выберыце дзве версіі для параўнання';
  @override
  String get historyCompareVersionsSubtitle =>
      'Што змянілася ад старэйшай да навейшай версіі';
  @override
  String get historyLoadFailed => 'Не ўдалося прачытаць гісторыю';
  @override
  String get historyCompareSubtitle => 'У параўнанні з бягучай версіяй';
  @override
  String get historyTabChanges => 'Змены';
  @override
  String get historyTabVersion => 'Версія';
  @override
  String get historyNoChanges => 'Той жа тэкст, што і ў бягучай версіі.';
  @override
  String get historyRestoreAction => 'Аднавіць гэту версію';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Аднавіць версію, захаваную $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Бягучы тэкст спачатку захоўваецца ў гісторыі, таму вы заўсёды '
      'можаце вярнуцца.';
  @override
  String get historyRestoreConfirm => 'Аднавіць';
  @override
  String historyRestored(String when) => 'Адноўлена версія, захаваная $when';
  @override
  String get historyRestoreFailed => 'Не ўдалося аднавіць версію';
  @override
  String get actionUndo => 'Адрабіць';
  @override
  String diffLineRange(int start, int end) => 'Радкі $start–$end';
  @override
  String diffLineSingle(int line) => 'Радок $line';
  @override
  String diffUnchanged(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count нязменены радок',
    (2 || 3 || 4, < 12 || > 14) => '$count нязмененыя радкі',
    _ => '$count нязмененых радкоў',
  };
  @override
  String get historyTakeHunk => 'Аднавіць тут';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Аднавіць 1 змену' : 'Аднавіць $count змен';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Выбраныя змены вяртаюцца да тэксту гэтай версіі. Нататка ў цяперашнім '
      'выглядзе спачатку захоўваецца як версія, таму гэта можна адмяніць.';
  @override
  String get historyNoteChangedReloaded =>
      'Нататка змянілася, пакуль ты быў тут — параўнанне абноўлена.';
  @override
  String get historyVersionsTitle => 'Колькі версій захоўваць';
  @override
  String get historyVersionsSubtitle => 'Для кожнай нататкі';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Няма' : '$count';
  @override
  String get historyIntervalTitle => 'Новая версія не часцей, чым раз на';
  @override
  String get historyIntervalSubtitle =>
      'Падчас пісьма; пачатак рэдагавання заўвагі заўсёды захоўвае адну';
  @override
  String get historyIntervalOff => 'Версіі не захоўваюцца';
  @override
  String historyIntervalValue(int minutes) => '$minutes хв';
  @override
  String get settingsSectionTranscription => 'Транскрыпцыя';
  @override
  String get transcriptionModelTitle => 'Мадэль';
  @override
  String get transcriptionModelNone => 'Няма';
  @override
  String get transcriptionLanguageTitle => 'Мова';
  @override
  String get transcriptionLanguageSubtitle =>
      'Мова, на якой гавораць у вашых запісах. Указаць яе дакладней, чым '
      'вызначаць аўтаматычна.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Як у праграме ($language)';
  @override
  String get transcriptionLanguageDetect => 'Вызначаць аўтаматычна';
  @override
  String get transcriptionModelsTitle => 'Мадэлі транскрыпцыі';
  @override
  String transcriptionModelsUsed(String size) => 'Занята $size';
  @override
  String get transcriptionModelsInstalled => 'Спампаваныя';
  @override
  String get transcriptionModelsDownloading => 'Спампоўваюцца';
  @override
  String get transcriptionModelsAvailable => 'Даступныя';
  @override
  String get transcriptionModelsFooter =>
      'Мадэлі застаюцца ў сховішчы праграмы на гэтай прыладзе. Яны не '
      'капіруюцца ў бібліятэку і не сінхранізуюцца.';
  @override
  String get transcriptionModelDefault => 'Прадвызначаная';
  @override
  String get transcriptionModelSlow => 'Павольная';
  @override
  String get transcriptionModelHintTiny => 'Найхутчэйшая, найменш дакладная';
  @override
  String get transcriptionModelHintBase =>
      'Добры баланс хуткасці і дакладнасці';
  @override
  String get transcriptionModelHintSmall =>
      'Больш дакладная, прыблізна ў 3× павольнейшая';
  @override
  String get transcriptionModelHintMedium =>
      'Вельмі дакладная, павольная на тэлефоне';
  @override
  String get transcriptionModelHintLarge =>
      'Найдакладнейшая, патрабуе шмат памяці';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Выдаліць мадэль $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Вызваліцца $size. Вы зможаце спампаваць мадэль зноў пазней.';
  @override
  String get downloadFailed =>
      'Не ўдалося спампаваць. Праверце злучэнне і паспрабуйце яшчэ раз.';
  @override
  String get actionRetry => 'Паспрабаваць яшчэ раз';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Злучэнне страчана, паўторная спроба…';
  @override
  String downloadPaused(String progress) => 'Прыпынена на $progress';
  @override
  String get actionResume => 'Працягнуць';
  @override
  String get audioTranscribe => 'Транскрыбаваць';
  @override
  String get audioTrim => 'Абрэзаць';
  @override
  String get audioTrimWavOnly => 'Абрэзаць можна толькі WAV-кліпы';
  @override
  String get audioTrimFailed => 'Не атрымалася абрэзаць кліп.';
  @override
  String get audioTrimReplaced => 'Заменена. Стары кліп у кошыку.';
  @override
  String get audioTranscriptNote => 'Захаваць транскрыпцыю як нататку';
  @override
  String audioTranscriptNoteExists(String name) => '$name ужо існуе. Замяніць?';
  @override
  String get audioTranscriptNoteFailed => 'Не атрымалася захаваць нататку.';
  @override
  String get audioTranscribeUnsupported =>
      'На гэтай прыладзе толькі запісы WAV';
  @override
  String get transcriptionQueued => 'У чарзе';
  @override
  String get transcriptionPreparing => 'Падрыхтоўка аўдыя…';
  @override
  String transcriptionRunning(int percent) => 'Транскрыбаванне… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Спампоўка $model · $percent%';
  @override
  String get transcriptionSaved => 'Транскрыпцыя дададзена да апісання';
  @override
  String get transcriptionNoSpeech => 'У гэтым запісе маўленне не распазнана';
  @override
  String get transcriptionFailed => 'Не ўдалося транскрыбаваць';
  @override
  String get transcriptionPickModelTitle => 'Выберыце мадэль';
  @override
  String get transcriptionPickModelBody =>
      'Транскрыбаванне адбываецца на гэтай прыладзе, запіс ніколі не '
      'адпраўляецца. Мадэль спампоўваецца толькі адзін раз.';
  @override
  String get transcriptionPickModelAction => 'Спампаваць і транскрыбаваць';
  @override
  String get transcriptionModelRecommended => 'Рэкамендавана';
  @override
  String get transcriptionExistingTitle => 'Гэты запіс ужо мае апісанне';
  @override
  String get transcriptionExistingBody =>
      'Замяніць яго транскрыпцыяй ці дадаць транскрыпцыю пад ім?';
  @override
  String get transcriptionAppend => 'Дадаць ніжэй';
  @override
  String get transcriptionReplace => 'Замяніць';
  @override
  String get settingsSectionSync => 'Сінхранізацыя';
  @override
  String get syncNotConfigured => 'Не наладжана для гэтай бібліятэкі';
  @override
  String get syncNeverSynced => 'Яшчэ не сінхранізавалася';
  @override
  String syncLastSynced(String when) => 'Сінхранізавана $when';
  @override
  String get syncRunning => 'Сінхранізацыя…';
  @override
  String syncScreenSubtitle(String library) => 'Бібліятэка $library';
  @override
  String get syncUrlLabel => 'Адрас папкі';
  @override
  String get syncUrlRequired => 'Увядзіце адрас сервера';
  @override
  String get syncUrlHint =>
      'Папка павінна існаваць. Скапіруйце адрас так, як яго '
      'паказвае сервер.';
  @override
  String get syncBackendWebdav => 'Сервер WebDAV';
  @override
  String get syncBackendFolder => 'Лакальная папка';
  @override
  String get syncFolderLabel => 'Папка';
  @override
  String get syncFolderChoose => 'Выбраць папку…';
  @override
  String get syncFolderHint =>
      'Папка на гэтай прыладзе, якую сінхранізуе іншая праграма — Syncthing, '
      'Dropbox, OneDrive, Google Drive. Бібліятэка сінхранізуецца з ёй, як з '
      'серверам.';
  @override
  String get syncFolderRequired => 'Спачатку выберыце папку';
  @override
  String get syncHttpWarning =>
      'Незашыфраванае злучэнне: падыходзіць праз VPN або ў '
      'лакальнай сетцы.';
  @override
  String get syncUserLabel => 'Карыстальнік';
  @override
  String get syncUserHint =>
      'Пакіньце пустым, калі сервер не патрабуе ўліковых даных.';
  @override
  String get syncPasswordLabel => 'Пароль';
  @override
  String get syncPasswordHint =>
      'Захоўваецца ў сховішчы ключоў гэтай прылады, ніколі ў '
      'файлах бібліятэкі.';
  @override
  String get syncPasswordKeepHint =>
      'Пакіньце пустым, каб пакінуць захаваны пароль.';
  @override
  String get syncShowPassword => 'Паказаць пароль';
  @override
  String get syncHidePassword => 'Схаваць пароль';
  @override
  String get syncTestAction => 'Праверыць злучэнне';
  @override
  String get syncTesting => 'Праверка…';
  @override
  String get syncRetargetWarning =>
      'З новым адрасам або карыстальнікам наступная '
      'сінхранізацыя пачнецца нанова, як першая.';
  @override
  String get syncTestOk => 'Злучэнне працуе';
  @override
  String get syncModeFull => 'Поўны рэжым';
  @override
  String get syncModeCompatible => 'Сумяшчальны рэжым';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Чытанне, запіс і выдаленне';
  @override
  String get syncCapEtags => 'Адбіткі файлаў (ETag)';
  @override
  String get syncCapNoEtags => 'Без адбіткаў файлаў (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Параўноўвае памер і дату; пры сумненні спампоўвае зноў';
  @override
  String get syncCapGuarded => 'Абароненыя запісы';
  @override
  String get syncCapUnguarded => 'Неабароненыя запісы';
  @override
  String get syncCapUnguardedDetail =>
      'Правярае файл на серверы непасрэдна перад запісам';
  @override
  String get syncCapMove => 'Перайменаванне без паўторнага запампоўвання';
  @override
  String get syncCapNoMove => 'Без перайменавання на серверы';
  @override
  String get syncCapNoMoveDetail =>
      'Перайменаванне становіцца выдаленнем і новым '
      'запампоўваннем';
  @override
  String get syncCompatibleNote =>
      'У сумяшчальным рэжыме сінхранізацыя працуе гэтак жа, '
      'толькі з некалькімі дадатковымі запытамі.';
  @override
  String get syncTestInvalidUrl => 'Няправільны адрас';
  @override
  String get syncTestInvalidUrlHint =>
      'Увядзіце адрас http:// або https:// без імя карыстальніка '
      'і пароля.';
  @override
  String get syncTestOffline => 'Сервер недаступны';
  @override
  String get syncTestOfflineHint =>
      'VPN уключаны? Адрас 10.x або 192.168.x працуе толькі з '
      'той жа сеткі.';
  @override
  String get syncTestAuth => 'Карыстальнік або пароль адхілены';
  @override
  String get syncTestAuthHint => 'Праверце іх і паспрабуйце зноў.';
  @override
  String get syncTestNotFound => 'Папка не існуе';
  @override
  String get syncTestNotFoundHint =>
      'Стварыце яе на серверы або выпраўце адрас.';
  @override
  String get syncTestUnsupported => 'Гэта не папка WebDAV';
  @override
  String get syncTestUnsupportedHint => 'Сервер адказвае, але не як WebDAV.';
  @override
  String get syncTestFailed => 'Праверка не ўдалася';
  @override
  String get syncSaveFailed =>
      'Налады не захаваны: пароль не ўдалося захаваць тут.';
  @override
  String get syncTestCertificate => 'Сертыфікат не лічыцца давераным';
  @override
  String get syncTestCertificateHint =>
      'Сертыфікат не ўдаецца праверыць. Давярайце яму, толькі калі яго адбітак '
      'супадае з тым, што паказвае сервер.';
  @override
  String get syncCertTrustTitle => 'Давяраць гэтаму сертыфікату?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Сертыфікат для $host не ўдаецца праверыць.\n\nАдбітак '
      'SHA-256:\n$fingerprint\n\nДавярайце яму, толькі калі гэта чаканы '
      'сертыфікат. Niman прымае толькі гэты сертыфікат для гэтага '
      'прызначэння і ніякі іншы.';
  @override
  String get syncCertTrustAction => 'Давяраць гэтаму сертыфікату';
  @override
  String get syncCertTrustedTitle => 'Сертыфікат давераны';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Забыць гэты сертыфікат?';
  @override
  String get syncCertForgetBody =>
      'Гэтае прызначэнне зноў правяраецца супраць сховішча сертыфікатаў '
      'прылады, і самападпісаны сертыфікат давядзецца пацвердзіць яшчэ раз. '
      'Больш нічога не змяняецца.';
  @override
  String get syncCertForgetAction => 'Забыць';
  @override
  String get syncNowAction => 'Сінхранізаваць зараз';
  @override
  String get syncSectionServer => 'Сервер';
  @override
  String get syncServerRow => 'Адрас, карыстальнік і пароль';
  @override
  String get syncRetestTitle => 'Праверыць сервер зноў';
  @override
  String syncProbedAgo(String when) => 'Апошняя праверка: $when';
  @override
  String get syncDisconnectTitle => 'Адлучыць гэту бібліятэку';
  @override
  String get syncDisconnectSubtitle => 'Файлы застаюцца тут і на серверы';
  @override
  String get syncDisconnectConfirmTitle => 'Адлучыць сінхранізацыю?';
  @override
  String get syncDisconnectConfirmBody =>
      'Гэта бібліятэка перастане сінхранізавацца на гэтай '
      'прыладзе. Ніводзін файл не выдаляецца ні тут, ні на '
      'серверы. Калі вы падключыце яе зноў, першая сінхранізацыя '
      'пачнецца нанова.';
  @override
  String get syncDisconnectConfirm => 'Адлучыць';
  @override
  String get syncFirstTitle => 'Першая сінхранізацыя';
  @override
  String get syncFirstIntro => 'Бібліятэка параўнана з папкай на серверы:';
  @override
  String get syncFirstUpload => 'Запампаваць';
  @override
  String get syncFirstDownload => 'Спампаваць';
  @override
  String get syncFirstBoth => 'На абодвух баках';
  @override
  String get syncFirstBothHint =>
      'Аднолькавыя: без перадачы. Розныя: трэба вырашыць';
  @override
  String get syncFirstNoDelete =>
      'Першая сінхранізацыя нічога не выдаляе ні тут, ні на '
      'серверы.';
  @override
  String get syncStartAction => 'Пачаць';
  @override
  String syncMassTrashTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Перамясціць $count файл у смус?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Перамясціць $count файлы ў смус?'
      : 'Перамясціць $count файлаў у смус?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'На серверы няма $count з $total сінхранізаваных файлаў. '
      'Звычайна гэта азначае памылковы адрас, непадключаны дыск '
      'NAS або выпадкова ачышчаную папку.';
  @override
  String get syncMassTrashHint =>
      'Калі вы сапраўды выдалілі іх на іншай прыладзе, '
      'пацвердзіце: тут яны трапяць у смус.';
  @override
  String get syncMassTrashConfirm => 'Перамясціць у смус';
  @override
  String syncMassDeleteTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Выдаліць $count файл з сервера?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Выдаліць $count файлы з сервера?'
      : 'Выдаліць $count файлаў з сервера?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Тут няма $count з $total сінхранізаваных файлаў. Калі вы '
      'іх не выдалялі, адмяніце і праверце папку бібліятэкі.';
  @override
  String get syncMassDeleteConfirm => 'Выдаліць з сервера';
  @override
  String get syncStageConnecting => 'Злучэнне з серверам…';
  @override
  String get syncStageComparing => 'Параўнанне з серверам…';
  @override
  String syncStageApplying(int done, int total) =>
      'Сінхранізацыя · $done з $total';
  @override
  String get syncStatusWarnings => 'Сінхранізавана з папярэджаннямі';
  @override
  String syncConflictsHeader(int count) => 'Зменена тут і на серверы · $count';
  @override
  String get syncConflictHint => 'Ніводная з версій не кранутая';
  @override
  String get syncResolveAction => 'Вырашыць';
  @override
  String syncFailuresHeader(int count) => 'Не сінхранізавана · $count';
  @override
  String get syncFailuresHint => 'Паўторная спроба пры наступнай сінхранізацыі';
  @override
  String get syncAbortAuth => 'Сервер адхіліў пароль';
  @override
  String get syncAbortMissingPassword => 'Няма захаванага пароля';
  @override
  String get syncAbortOffline => 'Сервер недаступны';
  @override
  String get syncAbortRemoteMissing => 'Папкі на серверы больш няма';
  @override
  String get syncAbortUnsupported => 'Сервер больш не працуе як WebDAV';
  @override
  String get syncAbortFailed => 'Сінхранізацыя не ўдалася';
  @override
  String get syncAbortNotConfirmed => 'Сінхранізацыя скасаваная';
  @override
  String get syncAbortNothingTouched =>
      'Ніводзін файл не крануты. Вашы змены застаюцца тут да '
      'наступнай паспяховай сінхранізацыі.';
  @override
  String syncLastSuccess(String when) =>
      'Апошняя паспяховая сінхранізацыя: $when';
  @override
  String get syncNoSuccessYet => 'Паспяховай сінхранізацыі яшчэ не было';
  @override
  String get syncUpdatePasswordAction => 'Абнавіць пароль';
  @override
  String get syncRetryAction => 'Паспрабаваць зноў';
  @override
  String get syncOpenSettingsAction => 'Налады';
  @override
  String syncTrashedSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Сінхранізавана · $count файл, выдалены ў іншым месцы, у '
            'смусе'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Сінхранізавана · $count файлы, выдаленыя ў іншым месцы, у '
            'смусе'
      : 'Сінхранізавана · $count файлаў, выдаленых у іншым месцы, '
            'у смусе';
  @override
  String syncConflictsSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Сінхранізавана · $count канфлікт трэба вырашыць'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Сінхранізавана · $count канфлікты трэба вырашыць'
      : 'Сінхранізавана · $count канфліктаў трэба вырашыць';
  @override
  String get syncShowAction => 'Паказаць';
  @override
  String get syncConflictTitle => 'Вырашыць канфлікт';
  @override
  String get syncConflictBinary =>
      'Гэта не тэкставы файл: выберыце, якую копію пакінуць.';
  @override
  String get syncConflictKeepNote =>
      'Копія, якую вы не пакінеце, застанецца ў гісторыі заўвагі.';
  @override
  String get syncKeepLocal => 'Пакінуць версію з гэтай прылады';
  @override
  String get syncKeepRemote => 'Пакінуць версію з сервера';
  @override
  String get syncConflictLoadFailed => 'Не ўдалося прачытаць абедзве версіі';
  @override
  String get syncResolveFailed => 'Не ўдалося вырашыць канфлікт';
  @override
  String get syncResolved => 'Канфлікт вырашаны';
  @override
  String get syncConflictMoved =>
      'Адна з версій тым часам змянілася: канфлікт прачытаны зноў, выберыце '
      'яшчэ раз.';
  @override
  String get syncSectionWhen => 'Калі сінхранізаваць';
  @override
  String get syncAutoTitle => 'Аўтаматычна';
  @override
  String get syncAutoSubtitle =>
      'Пасля змен, пры адкрыцці і праз прамежкі часу';
  @override
  String get syncIntervalTitle => 'Правяраць сервер кожныя';
  @override
  String get syncIntervalSubtitle => 'Толькі пакуль праграма адкрыта';
  @override
  String get syncIntervalDialogBody =>
      'Каб бачыць змены, зробленыя на іншых прыладах, пакуль праграма адкрыта. '
      'З «Ніколі» — толькі пасля змен і пры адкрыцці.';
  @override
  String syncIntervalMinutes(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count хвіліна',
    (2 || 3 || 4, < 12 || > 14) => '$count хвіліны',
    _ => '$count хвілін',
  };
  @override
  String get syncIntervalNever => 'Ніколі';
  @override
  String get syncWifiOnlyTitle => 'Толькі праз Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Праз мабільныя даныя сінхранізаваць толькі ўручную';
  @override
  String syncPendingChanges(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count змена чакае',
    (2 || 3 || 4, < 12 || > 14) => '$count змены чакаюць',
    _ => '$count змен чакае',
  };
  @override
  String syncRetryIn(String wait) => 'новая спроба праз $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds с';
  @override
  String syncWaitMinutes(int minutes) => '$minutes хв';
  @override
  String get syncWaitingForWifi => 'Чаканне Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Чаканне злучэння';
  @override
  String get syncMobileDataHint =>
      '«Сінхранізаваць зараз» усё роўна выкарыстоўвае мабільныя даныя.';
  @override
  String get syncQueueKeptHint =>
      'Змены застаюцца тут, нават калі вы закрыеце праграму, і адпраўляюцца '
      'самі, калі сервер адкажа.';
  @override
  String get syncAutoPaused => 'Аўтаматычная сінхранізацыя прыпынена';
  @override
  String get syncPausedAuthHint =>
      'Яна адновіцца, калі вы абновіце пароль або сінхранізуеце ўручную.';
  @override
  String get syncPausedServerHint =>
      'Яна адновіцца, калі вы выправіце адрас або сінхранізуеце ўручную.';
  @override
  String get syncPausedConfirmHint =>
      '«Сінхранізаваць зараз» пакажа, што будзе выдалена, і спачатку спытае.';
  @override
  String get syncNeedsConfirmation => 'Чаканне вашага пацвярджэння';
  @override
  String get syncMergeIntro =>
      'Змены, якія не перакрываюцца, ужо аб’яднаны; там, дзе перакрываюцца, '
      'выберыце, што пакінуць.';
  @override
  String get syncMergeClean =>
      'Дзве версіі аб’ядноўваюцца самі: нічога не перакрываецца.';
  @override
  String get syncMergeNoBase =>
      'Няма агульнай версіі для аб’яднання: усюды, дзе дзве копіі '
      'адрозніваюцца, выбіраеце вы.';
  @override
  String syncMergeOverlap(int index, int total) => 'Перакрыццё $index з $total';
  @override
  String get syncMergeFromLocal => 'З гэтай прылады';
  @override
  String get syncMergeFromRemote => 'З сервера';
  @override
  String get syncMergeRemovedLines => 'Радкі выдалены';
  @override
  String get syncMergeAbsentLines => 'Няма ў гэтай копіі';
  @override
  String get syncMergeKeepLocal => 'Мае';
  @override
  String get syncMergeKeepRemote => 'Сервера';
  @override
  String get syncMergeKeepBoth => 'Абодва';
  @override
  String get syncMergeSave => 'Захаваць аб’яднанне';
  @override
  String get syncMergeKeepWhole => 'Або пакінуць адну цэлую копію';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Прапусціць';
  @override
  String get welcomeNext => 'Далей';
  @override
  String get welcomeBack => 'Назад';
  @override
  String get welcomeStart => 'Пачаць пісаць';
  @override
  String get welcomeClose => 'Закрыць';
  @override
  String get welcomeNotesTitle => 'Твае заўвагі — гэта файлы';
  @override
  String get welcomeNotesBody =>
      'Адна заўвага — адзін .md файл у папках, якія ты выбіраеш. Без '
      'акаўнта і без нашага фармату: яны твае і без Niman і '
      'сінхранізуюцца з тваім серверам.';
  @override
  String get welcomeModesTitle => 'Пішы так, як зручна';
  @override
  String get welcomeModesBody =>
      'Бач заўвагу ўжо адфарматаванай, пакуль пішаш, або пішы яе '
      'Markdown. Праз [[ дадаеш спасылку на іншую заўвагу; формулы і '
      'дыяграмы малююцца самі.';
  @override
  String get welcomeKindsTitle => 'Заўвага можа быць чымсьці большым';
  @override
  String get welcomeKindsBody =>
      'Спіс пакупак, дошка, калода картачак, прэзентацыя. Мяняецца '
      'толькі выгляд: файл застаецца заўвагай.';
  @override
  String get welcomeWorkTitle => 'Вазьміся за нешта вялікае';
  @override
  String get welcomeWorkBody =>
      'Праект трымае разам раман, курс, дыпломную працу ці праграму. На '
      'дошцы раскладаеш заўвагі і выявы і злучаеш іх стрэлкамі.';
  @override
  String get welcomeReadTitle => 'Чытай і вучыся';
  @override
  String get welcomeReadBody =>
      'PDF, кнігі і коміксы адкрываюцца там, дзе спынілася чытанне. '
      'Вылучанае трапляе ў заўвагу і можа стаць карткамі для паўтарэння.';
  @override
  String get welcomeDaysTitle => 'Трымай дні пад кантролем';
  @override
  String get welcomeDaysBody =>
      'Заданні з тэрмінамі і напамінамі, заўвага на дзень у дзённіку, '
      'падзеі ў календары. Галоўная збірае тое, што патрэбна сёння.';
  @override
  String get welcomeQuestionTitle => 'Ты ўжо пісаў Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Гэта вызначае толькі тое, як запускаецца праграма. Любы '
      'рэдактар можна ўключыць ці выключыць у Налады → Рэдактар у '
      'любы час.';
  @override
  String get welcomeAnswerNone => 'Ніколі';
  @override
  String get welcomeAnswerNoneHint =>
      'Жывы рэдактар, а крыніца Markdown не прапануецца, пакуль ты '
      'яе не ўключыш.';
  @override
  String get welcomeAnswerSome => 'Трохі';
  @override
  String get welcomeAnswerSomeHint =>
      'Жывы рэдактар адкрывае заўвагі; крыніца Markdown — за адзін '
      'перамыкач.';
  @override
  String get welcomeAnswerFluent => 'Пастаянна';
  @override
  String get welcomeAnswerFluentHint => 'Крыніца Markdown, як ідзе праграма.';
  @override
  String get welcomeTourOffer => 'Пакажы мне праграму';
  @override
  String get welcomeTourOfferNote =>
      'Агляд пачынаецца, калі твая першая бібліятэка адкрыта, і '
      'паказвае на сапраўдныя элементы кіравання.';
  @override
  String get welcomeDeckCommand => 'Што ўмее Niman';
  @override
  String get welcomeTourCommand => 'Прайсці агляд';
  @override
  String get tourDone => 'Гатова';
  @override
  String get tourOfferTitle => 'Правесці цябе?';
  @override
  String get tourOfferBody =>
      'Некалькі крокаў праграмай, што паказваюць на сапраўдныя '
      'элементы кіравання. Можаш спыніцца на любым кроку і '
      'працягнуць пазней з палітры каманд.';
  @override
  String get tourOfferYes => 'Пакажы';
  @override
  String get tourOfferNo => 'Не зараз';
  @override
  String get tourTreeTitle => 'Твая бібліятэка';
  @override
  String get tourTreeBody =>
      'Гэта папка, якую ты выбраў, папка за папкай. Усё, што ты '
      'робіш з файлам па-за Niman, з’яўляецца тут у тую ж хвіліну, '
      'калі прыходзіць.';
  @override
  String get tourCreateTitle => 'Ствары заўвагу';
  @override
  String get tourCreateBody =>
      'Нататкі, спісы, галасавыя нататкі, шаблоны, тэчкі і хуткая нататка '
      'пачынаюцца ўсе тут.';
  @override
  String get tourNoteTitle => 'Адна заўвага за раз';
  @override
  String get tourNoteBody =>
      'Заўвага на экране; адкрытыя застаюцца ва ўкладках над ёй, а '
      'ў шырокім акне побач можа адкрыцца другая панэль.';
  @override
  String get tourModesTitle => 'Тры спосабы пісаць';
  @override
  String get tourModesBody =>
      'Пішы крыніцу Markdown, пішы яе так, як чытаецца, або чытай '
      'яе — гэты перамыкач для заўвагі, а налада бібліятэкі '
      'вырашае, што адкрываецца.';
  @override
  String get tourToolbarTitle => 'Панэль інструментаў';
  @override
  String get tourToolbarBody =>
      'Фарматаванне ў радку, у якім ты, і тыя ж дзеянні правай '
      'кнопкай. Кожная канструкцыя, якую чытае Niman, ёсць у '
      'шпаргалцы.';
  @override
  String get tourCheatsheetTitle => 'Кожная канструкцыя, напісаная побач';
  @override
  String get tourCheatsheetBody =>
      'Гэта шпаргалка. Кожны прыклад можна скапіраваць, а Уставіць '
      'дадае яго ў адкрытую заўвагу.';
  @override
  String get tourCheatsheetOpen => 'Адкрый яе';
  @override
  String get tourDockTitle => 'Структура, мэткі, гісторыя';
  @override
  String get tourDockBody =>
      'Структура заўвагі, яе мэткі і яе мінулыя версіі, побач. На '
      'тэлефоне меню заўвагі адкрывае тыя ж тры.';
  @override
  String get tourLibraryTitle => 'Меню бібліятэкі';
  @override
  String get tourLibraryBody =>
      'Твая бібліятэка названа ў пачатку панэлі. Яе меню адкрывае іншую '
      'бібліятэку, паказвае сінхранізацыю, імпартуе тэчку і закрывае '
      'гэтую.';
  @override
  String get tourPlacesBody =>
      'Галоўная, Нататкі, Заданні, Дзённік, Кнігі, Вывучэнне, Праекты і '
      'Статыстыка, кожнае са сваёй назвай. Правы клік на адным адкрывае '
      'яго меню: адкрыць яго побач з нататкамі або схаваць з панэлі.';
  @override
  String get tourBarBody =>
      'Чатыры месцы, якімі ты карыстаешся найчасцей; іх выбіраюць Налады '
      '→ Навігацыя. Астатнія пад Яшчэ.';
  @override
  String get tourColumnTitle => 'Калонка для кожнага месца';
  @override
  String get tourColumnBody =>
      'Побач з нататкамі ў кожнага месца свая калонка: дрэва Нататак, '
      'віды Заданняў, месяц Дзённіка, паліцы Кніг, калоды Вывучэння. '
      'Націск на месца, дзе ты знаходзішся, паказвае або хавае яе.';
  @override
  String get tourSearchBody =>
      'Нататкі, заданні, каманды і налады ў адным пошуку: пішы, каб '
      'перайсці да аднаго з іх або выканаць яго.';
  @override
  String get tourCreatePhoneBody =>
      'Плюс адкрывае ліст Новы: нататку, заданне, падзею, сённяшні запіс '
      'дзённіка і астатняе. Утрыманы, ён робіць тое, для чаго месца.';
  @override
  String get tourMoreBody =>
      'Месцы, якія панэль прапускае, потым бібліятэка — змена, '
      'сінхранізацыя, імпарт, кошык — і Налады.';
  @override
  String get tourNotePhoneBody =>
      'Нататка на экране. Адкрытыя нататкі застаюцца адкрытымі: лічба на '
      'яе панэлі адкрывае іх спіс.';
  @override
  String welcomePageOf(int page, int of) => '$page з $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Адзначыць укладзеныя сцяжкі';
  @override
  String get cascadeChecklistSubtitle =>
      'Адзначэнне сцяжка адзначае і ўкладзеныя пад ім. Зняцце '
      'адзнакі пакідае іх як ёсць.';
  @override
  String get linkPreviewTitle => 'Папярэдні прагляд спасылак';
  @override
  String get linkPreviewSubtitle =>
      'Навядзіце курсор на спасылку ў рэжыме чытання або ўтрымлівайце Ctrl '
      '(⌘ на Mac) над ёй у рэдактары, каб убачыць нататку, на якую яна '
      'вядзе, у маленькай картцы. На сэнсарным экране доўга націсніце '
      'спасылку ў рэжыме чытання.';
  @override
  String get linkPreviewOpen => 'Адкрыць';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Перабудаваць індэкс';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Вы мелі на ўвазе $fix?';
  @override
  String get templateHintNoFix =>
      'Выпраўленне не прапануецца — тэкст застаецца як напісаны.';
  @override
  String get templateHintFixAction => 'Выправіць';
  @override
  String get templateHintDismissAction => 'Зачыніць';
  @override
  String templateProblems(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) {
      return '$count праблема ў гэтым шаблоне';
    }
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count праблемы ў гэтым шаблоне';
    }
    return '$count праблем у гэтым шаблоне';
  }
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Загалоўкі ў $named';
  @override
  String wikilinkBlocksIn(String named) => 'Блокі ў $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Загалоўкі ва ўсёй бібліятэцы';
  @override
  String get wikilinkBlocksEverywhere => 'Блокі ва ўсёй бібліятэцы';
  @override
  String wikilinkPlacesIn(String named) => 'Месцы ў $named';
  @override
  String get wikilinkThisNote => 'гэтая нататка';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ніводзін загаловак не адпавядае „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ніводзін блок не адпавядае „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ніводная нататка не адпавядае „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Няма файла, які адпавядае «$query».';
  @override
  String get wikilinkNoHeading =>
      'у гэтай нататцы няма загалоўка з такой назвай';
  @override
  String get wikilinkNoBlock => 'у гэтай нататцы няма блока з такім ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ні ў адной нататцы бібліятэкі няма такога загалоўка';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ні ў адной нататцы бібліятэкі няма блока з такім ID';
  @override
  String get wikilinkNoNote =>
      'нічога ў бібліятэцы не мае такой назвы ці псеўданіма';
  @override
  String wikilinkAlias(String alias) => 'псеўданім $alias';
  @override
  String get wikilinkBookNote =>
      'Старонку выбіраюць, а не называюць са спіса: увядзіце яе нумар.';
  @override
  String get wikilinkFooterMove => 'перамясціць';
  @override
  String get wikilinkFooterOr => 'або';
  @override
  String get wikilinkFooterInsert => 'уставіць';
  @override
  String get wikilinkFooterClose => 'закрыць';
  @override
  String get suggesterPageHint => 'увядзіце лік';
  @override
  String get suggesterChapterHint => 'назавіце файл у кнізе';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'адкрытыя фігурныя дужкі без закрыцця: нішто не закрывае гэты '
      'запаўняльнік';
  @override
  String get templateProblemEmptyPlaceholder =>
      'пусты запаўняльнік: паміж дужкамі няма назвы';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'невядомы запаўняльнік „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” без подпісу: ён нічога не пытае, і запаўняльнік застаецца на '
      'месцы';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” без назвы: ён нічога не лічыць, і запаўняльнік застаецца на '
      'месцы';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” не прымае фільтраў: курсор не ставіцца, і запаўняльнік '
      'застаецца '
      'на месцы';
  @override
  String get templateProblemUnclosedQuote =>
      'незакрытая лапка ў фармаце даты: усё пасля яе чытаецца як звычайны '
      'тэкст';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'невядомы токен даты „$token”';
  @override
  String get templateProblemEmptyFilter => 'пусты фільтр: пасля „|” няма назвы';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” перамяшчае дату: перамяшчэнне прымаюць толькі $formats, і '
      'толькі перад любым іншым фільтрам';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” не з’яўляецца перамяшчэннем даты: перамяшчэнне — гэта лік і '
      'адзінка, як „+7d” або „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” прывязваецца да $units, а не да „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” патрабуе лік для сваёй шырыні, а „$argument” ім не з’яўляецца';
  @override
  String templateProblemUnknownFilter(String name) => 'невядомы фільтр „$name”';
  @override
  String get diagramTitle => 'Дыяграма';

  @override
  String get fullScreen => 'Поўны экран';
  @override
  String get commandInsertDiagram => 'Уставіць дыяграму…';

  @override
  String get toolbarDiagram => 'Дыяграма';

  @override
  String diagramAllKinds(int count) => 'Усе віды: $count';

  @override
  String get diagramCommonKinds => 'Частыя віды';

  @override
  String diagramOpensBuilder(String kind) => '$kind, адкрывае канструктар';

  @override
  String diagramInsertsStarter(String kind) => '$kind, устаўляе загатоўку';

  @override
  String get diagramKindFlowchart => 'Блок-схема';

  @override
  String get diagramHintFlowchart => 'Крокі і выбары';

  @override
  String get diagramKindSequence => 'Паслядоўнасць';

  @override
  String get diagramHintSequence => 'Паведамленні па чарзе';

  @override
  String get diagramKindPie => 'Кругавая';

  @override
  String get diagramHintPie => 'Долі цэлага';

  @override
  String get diagramKindGantt => 'Гант';

  @override
  String get diagramHintGantt => 'Задачы па датах';

  @override
  String get diagramKindMindMap => 'Карта думак';

  @override
  String get diagramHintMindMap => 'Ідэі вакол кораня';

  @override
  String get diagramKindTimeline => 'Храналогія';

  @override
  String get diagramHintTimeline => 'Падзеі па парадку';

  @override
  String get diagramKindClass => 'Класы';

  @override
  String get diagramHintClass => 'Тыпы і сувязі';

  @override
  String get diagramKindState => 'Станы';

  @override
  String get diagramHintState => 'Станы і пераходы';

  @override
  String get diagramKindEr => 'Сутнасць-сувязь';

  @override
  String get diagramHintEr => 'Сутнасці і сувязі';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Людзі і сістэмы';

  @override
  String get diagramKindRequirement => 'Патрабаванні';

  @override
  String get diagramHintRequirement => 'Патрэбы і іх выкананне';

  @override
  String get diagramKindJourney => 'Шлях карыстальніка';

  @override
  String get diagramHintJourney => 'Як ішла задача';

  @override
  String get diagramKindGitGraph => 'Git-граф';

  @override
  String get diagramHintGitGraph => 'Галіны і каміты';

  @override
  String get diagramKindKanban => 'Канбан';

  @override
  String get diagramHintKanban => 'Карткі ў слупках';

  @override
  String get diagramKindQuadrant => 'Квадрант';

  @override
  String get diagramHintQuadrant => 'Кропкі на дзвюх восях';

  @override
  String get diagramKindXyChart => 'XY-дыяграма';

  @override
  String get diagramHintXyChart => 'Слупкі і лініі';

  @override
  String get diagramKindSankey => 'Санкей';

  @override
  String get diagramHintSankey => 'Патокі паміж вузламі';

  @override
  String get diagramKindBlock => 'Блок';

  @override
  String get diagramHintBlock => 'Блокі на сетцы';

  @override
  String get diagramKindPacket => 'Пакет';

  @override
  String get diagramHintPacket => 'Палі па бітах';

  @override
  String get diagramKindRadar => 'Радар';

  @override
  String get diagramHintRadar => 'Крывыя па восях';

  @override
  String get diagramKindTreemap => 'Іерархічная карта';

  @override
  String get diagramHintTreemap => 'Дрэва ў выглядзе плошчаў';

  @override
  String get diagramKindArchitecture => 'Архітэктура';

  @override
  String get diagramHintArchitecture => 'Сервісы і сувязі';

  @override
  String get commandExpandSelection => 'Пашырыць вылучэнне';

  @override
  String get commandShrinkSelection => 'Звузіць вылучэнне';

  @override
  String get commandGoToHeading => 'Перайсці да загалоўка';

  @override
  String get commandGoToLine => 'Перайсці да радка';

  @override
  String get commandNextHeading => 'Наступны загаловак';

  @override
  String get commandPreviousHeading => 'Папярэдні загаловак';

  @override
  String get commandToggleFold => 'Згарнуць або разгарнуць';

  @override
  String get commandFoldAll => 'Згарнуць усё';

  @override
  String get commandUnfoldAll => 'Разгарнуць усё';

  @override
  String goToLineHint(int line, int lines) =>
      'Радок $line з $lines. Увядзіце нумар радка або радок:слупок.';

  @override
  String get commandInsertTemplate => 'Уставіць шаблон';
  @override
  String get commandInsertColumns => 'Уставіць слупкі';

  @override
  String get commandInsertEisenhower => 'Уставіць матрыцу Эйзенхаўэра';

  @override
  String get eisenhowerMatrix => 'Матрыца Эйзенхаўэра';

  @override
  String get commandInsertMindMap => 'Уставіць карту думак';

  @override
  String get commandConvertListToMindMap => 'Пераўтварыць спіс у карту думак';
  @override
  String get commandMoveLineUp => 'Перамясціць радок уверх';
  @override
  String get commandMoveLineDown => 'Перамясціць радок уніз';
  @override
  String get commandDuplicateLineUp => 'Дубліраваць радок уверх';
  @override
  String get commandDuplicateLineDown => 'Дубліраваць радок уніз';
  @override
  String get commandDeleteLine => 'Выдаліць радок';
  @override
  String get commandInsertLineBelow => 'Уставіць радок ніжэй';
  @override
  String get commandInsertLineAbove => 'Уставіць радок вышэй';
  @override
  String get commandSelectLine => 'Вылучыць радок';

  @override
  String get commandFormatTable => 'Адфарматаваць табліцу';
  @override
  String get commandGoToMatchingBracket => 'Перайсці да парнай дужкі';
  @override
  String get commandToggleComment => 'Пераключыць каментарый';
  @override
  String get commandJoinLines => 'Аб’яднаць радкі';
  @override
  String get commandUpperCase => 'Пераўтварыць у вялікія літары';
  @override
  String get commandLowerCase => 'Пераўтварыць у малыя літары';
  @override
  String get commandTitleCase => 'Пераўтварыць у вялікія першыя літары';
  @override
  String get commandSortLinesAscending => 'Сартаваць радкі па ўзрастанні';
  @override
  String get commandSortLinesDescending => 'Сартаваць радкі па змяншэнні';
  @override
  String get toolMindMapSubtitle => 'Замяняе спіс пад курсорам на карту думак';

  @override
  String get toolMindMapNeedsList => 'Курсор не ў спісе';

  @override
  String get toolEisenhowerSubtitle => 'Сетка з тэрміновых і важных задач';

  @override
  String get eisenhowerUrgent => 'Тэрмінова';

  @override
  String get eisenhowerNotUrgent => 'Не тэрмінова';

  @override
  String get eisenhowerImportant => 'Важна';

  @override
  String get eisenhowerNotImportant => 'Не важна';

  @override
  String get toolNeedsEditor => 'Нататка не адкрыта ў рэдактары';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Распазнаванне тэксту';

  @override
  String get ocrIntro =>
      'Чытае тэкст сканаваных PDF і выяў у нататку побач з імі. Усё '
      'працуе на гэтай прыладзе: рухавік і кожная мова '
      'спампоўваюцца адзін раз, калі ўпершыню спатрэбяцца.';

  @override
  String get ocrEngineTitle => 'Рухавік';

  @override
  String get ocrEngineSystem => 'Сістэмная бібліятэка';

  @override
  String get ocrEngineBundled => 'Убудаваны ў праграму';

  @override
  String get ocrEngineUnavailable => 'Для гэтай прылады няма рухавіка';

  @override
  String get ocrEngineDeleteTitle => 'Выдаліць рухавік?';

  @override
  String get ocrQualityTitle => 'Якасць';

  @override
  String get ocrQualityFast => 'Хуткая';

  @override
  String get ocrQualityBest => 'Найлепшая';

  @override
  String get ocrQualityHint =>
      'Хуткая: 1–4 МБ на мову, спрытная на любой прыладзе. '
      'Найлепшая: 10–15 МБ на мову, лепшая на складаных сканах, у '
      'два-тры разы павольнейшая. Кожная якасць мае свае мовы.';

  @override
  String get ocrLanguageTitle => 'Мова па змаўчанні';

  @override
  String get ocrAlsoTitle => 'Другая мова';

  @override
  String get ocrAlsoSubtitle => 'Для старонак, дзе змешаны дзве мовы';

  @override
  String get ocrAlsoNone => 'Няма';

  @override
  String ocrOnDevice(String size) => 'На гэтай прыладзе · $size';

  @override
  String get ocrOtherLanguages => 'Іншыя мовы';

  @override
  String ocrSearchLanguages(int count) => 'Пошук сярод $count моў';

  @override
  String get ocrLanguageDefault => 'Па змаўчанні';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Выдаліць $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Вызваліцца $size. Файл спампуецца зноў, калі ён спатрэбіцца '
      'для распазнавання тэксту.';

  @override
  String get ocrRecognizeAction => 'Распазнаць тэкст';

  @override
  String get ocrPagesTitle => 'Старонкі';

  @override
  String ocrPagesAll(int count) => 'Усе $count';

  @override
  String ocrPagesThis(int page) => 'Гэта старонка ($page)';

  @override
  String get ocrPagesFrom => 'Ад';

  @override
  String get ocrPagesTo => 'да';

  @override
  String get ocrSavedAs => 'Будзе захавана як';

  @override
  String get ocrSavedAsHint =>
      'Нататка побач з файлам, па раздзеле на старонку. Пошук '
      'знаходзіць яе, як любую нататку.';

  @override
  String get ocrPdfHasText =>
      'Гэты PDF ужо змяшчае тэкст: магчыма, распазнаваць яго не трэба.';

  @override
  String ocrNeedsDownload(String size) => 'Спачатку спампоўка $size';

  @override
  String get ocrNeedsDownloadHint => 'Толькі раз: потым працуе афлайн.';

  @override
  String get ocrDownloadAndRecognize => 'Спампаваць і распазнаць';

  @override
  String ocrRecognizing(int page, int total) =>
      'Распазнаванне с. $page з $total';

  @override
  String get ocrPreparing => 'Спампоўваецца патрэбнае для распазнавання…';

  @override
  String ocrRecognized(int words) => 'Тэкст распазнаны · слоў: $words';

  @override
  String get ocrOpenText => 'Адкрыць тэкст';

  @override
  String get ocrFailed => 'Не ўдалося распазнаць тэкст';

  @override
  String get commandNeedOcrFile => 'Патрэбны PDF або выява на экране';

  @override
  String get ocrTextTitle => 'Тэкст';

  @override
  String get ocrScanTitle => 'Скан';

  @override
  String get ocrOpenAsNote => 'Адкрыць як нататку';

  @override
  String get ocrShowText => 'Паказаць тэкст';

  @override
  String get ocrHideText => 'Схаваць тэкст';

  @override
  String get ocrCopyText => 'Капіяваць';
  @override
  String get ocrAreaTitle => 'Распазнаны тэкст';
  @override
  String get ocrAreaAction => 'Тэкст вобласці';
  @override
  String get ocrAreaNothing => 'Тэкст не знойдзены.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'с. $page: радкоў без месца на скане: $lines. Заўвагі там '
      'тычацца ўсёй старонкі.';

  @override
  String ocrRecognizeAgain(int page) => 'Распазнаць с. $page зноў';

  @override
  String get captureWebPage => 'Захаваць вэб-старонку';

  @override
  String get capturePageField => 'Старонка';

  @override
  String get captureFromClipboard => 'Узята з буфера абмену.';

  @override
  String get captureInvalidUrl =>
      'Вэб-адрас пачынаецца з http:// або https://.';

  @override
  String get captureRead => 'Прачытаць';

  @override
  String get captureDownloading => 'Спампоўванне…';

  @override
  String captureDownloaded(String size) => 'Спампавана · $size';

  @override
  String captureFewWords(int words) => 'Знойдзена толькі слоў: $words';

  @override
  String get captureRunningBrowser => 'Старонка запускаецца ў браўзеры…';

  @override
  String get captureBrowserPrivacy =>
      'Браўзер працуе схавана, з уласным профілем, які потым выдаляецца: ваш '
      'браўзер і яго ўваходы не закранаюцца.';

  @override
  String get captureReadInBrowser =>
      'Прачытана пасля запуску старонкі ў браўзеры';

  @override
  String get captureNoArticle =>
      'Артыкул не знойдзены: заўвага захавае назву, апісанне і спасылку.';

  @override
  String get captureTitleField => 'Назва';

  @override
  String get captureFolderField => 'Папка';

  @override
  String get captureAddTag => 'Дадаць мэтку';

  @override
  String get capturePreview => 'Папярэдні прагляд';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Слоў: $words · $minutes хв';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Спампаваць выявы ($count) у $folder/';

  @override
  String get captureRemoved => 'Выдалена';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Скрыптаў: $scripts, стыляў: $styles';

  @override
  String get captureRemovedMenu => 'Меню навігацыі';

  @override
  String get captureRemovedBanner => 'Банер пра кукі';

  @override
  String captureRemovedAround(int words) =>
      'Астатняя частка старонкі · слоў: $words';

  @override
  String get captureSaveNote => 'Захаваць заўвагу';

  @override
  String get captureSaving => 'Захаванне…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman не змог прачытаць гэтую старонку: яна паказвае тэкст толькі '
      'пасля ўваходу або скрыпту, які не ўдалося запусціць. [Адкрыйце '
      'спасылку](<$url>), каб прачытаць яе.';

  @override
  String get captureFailScheme =>
      'Захаваць можна толькі старонкі http і https.';

  @override
  String get captureFailRedirects =>
      'Старонка перанакіроўвае занадта шмат разоў.';

  @override
  String get captureFailTimeout => 'Старонка не адказала своечасова.';

  @override
  String get captureFailTooLarge => 'Старонка большая за 10 МБ.';

  @override
  String get captureFailNotHtml => 'Гэта не вэб-старонка: файл, PDF або выява.';

  @override
  String captureFailStatus(String code) => 'Сайт адказаў памылкай ($code).';

  @override
  String get captureFailNetwork =>
      'Не ўдалося дабрацца да старонкі: праверце злучэнне.';

  @override
  String get captureDropHint => 'Адпусціце, каб захаваць гэтую старонку';

  @override
  String get captureDropDetail => 'З ёй адкрыецца акно захавання.';

  @override
  String get captureSaveToNiman => 'Захаваць у Niman';

  @override
  String get captureBackgroundHint =>
      'Вы вернецеся ў браўзер; апавяшчэнне паведаміць, калі заўвага будзе '
      'гатовая.';

  @override
  String get captureAppendToNote => 'Дадаць у заўвагу';

  @override
  String get captureAppend => 'Дадаць';

  @override
  String captureReadingHost(String host) => 'Чытанне $host…';

  @override
  String captureSavedTitle(String title) => 'Захавана: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · слоў: $words · выяў: $images';

  @override
  String get captureSavedUnreadable => 'Захавана без артыкула';

  @override
  String captureUnreadableBody(String host) =>
      'Не ўдалося прачытаць $host: захаваныя назва, апісанне і спасылка';

  @override
  String captureQuoteAdded(String note) => 'Цытата дададзена ў $note';

  @override
  String captureQuoteFrom(String title) => 'з «$title»';

  @override
  String captureFailedTitle(String host) => 'Не ўдалося захаваць $host';

  @override
  String get captureShowFolder => 'Паказаць папку';

  @override
  String get captureOpen => 'Адкрыць';

  @override
  String get captureQuote => 'Цытата';

  @override
  String captureNewNoteIn(String folder) => 'Новая заўвага ў $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Спампаваць выявы ў $folder/';

  @override
  String get highlightAction => 'Вылучыць';

  @override
  String get highlightMark => 'Вылучэнне';
  @override
  String get gatherHighlightsAction => 'Сабраць вылучэнні';
  @override
  String get gatherHighlightsEmpty =>
      'Яшчэ нічога не вылучана і не пракамэнтавана.';
  @override
  String get gatherHighlightsKeep => 'Захаваць у нататцы з анатацыямі';
  @override
  String get gatherHighlightsKept => 'Захавана ў нататцы з анатацыямі.';
  @override
  String get gatherHighlightsHeading => 'Вылучэнні';

  @override
  String get highlightRemove => 'Прыбраць вылучэнне';

  @override
  String get highlightFailed => 'Не ўдалося захаваць вылучэнне';

  @override
  String get highlightYellow => 'Жоўты';

  @override
  String get highlightGreen => 'Зялёны';

  @override
  String get highlightBlue => 'Сіні';

  @override
  String get highlightPink => 'Ружовы';

  @override
  String get selectionListen => 'Слухаць';

  @override
  String get highlightInYellow => 'Вылучыць жоўтым';

  @override
  String get highlightInGreen => 'Вылучыць зялёным';

  @override
  String get highlightInBlue => 'Вылучыць сінім';

  @override
  String get highlightInPink => 'Вылучыць ружовым';

  @override
  String get otherApps => 'Іншыя праграмы';

  @override
  String otherAppsCount(int count) => 'Перакладчыкі, памочнікі, пошук · $count';

  @override
  String get otherAppsPinned => 'Замацаваныя';

  @override
  String get otherAppsAll => 'Усе';

  @override
  String get otherAppsPinHint =>
      'Шпілька ставіць праграму на першы аркуш, над «Іншымі праграмамі».';

  @override
  String otherAppsFailed(String app) => '$app не змагла прыняць тэкст';

  @override
  String get otherAppsBack => 'Назад да «Яшчэ»';

  @override
  String get highlightCopy => 'Капіраваць';

  @override
  String get pasteAsMarkdown => 'Уставіць як Markdown';

  @override
  String get pastedAsTable => 'Устаўлена як табліца';

  @override
  String get pastedAsLink => 'Устаўлена як спасылка';

  @override
  String get pasteAsText => 'Уставіць як тэкст';

  @override
  String attachFailed(String name) => 'Не ўдалося далучыць $name';

  @override
  String get pastedAsMarkdown => 'Устаўлена як Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Устаўлена як Markdown · са спасылкай на $host';

  @override
  String get settingsAreaNavigation => 'Навігацыя';

  @override
  String get navigationIntro =>
      'Перацягніце месца туды, дзе яно вам патрэбна; схаванае застаецца ў '
      'палітры каманд. На камп’ютары слупок злева паказвае ўсе, акрамя '
      'схаваных, у гэтым парадку.';

  @override
  String get navigationScopeLibrary => 'Гэтая бібліятэка';

  @override
  String get navigationScopeDevice => 'Толькі на гэтай прыладзе';

  @override
  String get tabMore => 'Яшчэ';
  @override
  String get navigationPhoneBar => 'Панэль тэлефона';
  @override
  String get navigationSectionBar => 'У панэлі';
  @override
  String get navigationSectionMore => 'У «Яшчэ»';
  @override
  String get navigationSectionHidden => 'Схаваныя';
  @override
  String get navigationNothingHidden => 'Нічога не схавана';
  @override
  String get navigationMoveToBar => 'Перамясціць у панэль';
  @override
  String get navigationMoveUnderMore => 'Перамясціць у «Яшчэ»';
  @override
  String get navigationBarFull =>
      'У панэль змяшчаецца чатыры месцы: спачатку прыбярыце адно';
  @override
  String get navigationLastInBar => 'Адно месца заўсёды застаецца ў панэлі';
  @override
  String navigationNotInBar(String place) => '$place не можа быць у панэлі';
  @override
  String backToPlace(String place) => 'назад да $place';
  @override
  String get morePlaces => 'Месцы';
  @override
  String get moreImportConvert => 'Імпарт і пераўтварэнне';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 канфлікт' : '$count канфліктаў';
  @override
  String get navigationAlwaysShown => 'Заўсёды паказана';
  @override
  String get featuresTitle => 'Функцыі';
  @override
  String get featureOffInFeatures => 'Выключана ў Функцыях';
  @override
  String get featureOffInLibrary => 'Выключана ў гэтай бібліятэцы';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Выключана ў гэтай бібліятэцы: $feature';
  @override
  String get featureNameSearch => 'Пошук';
  @override
  String get featureNameQuickNote => 'Хуткая заўвага';
  @override
  String get featureNameTemplates => 'Шаблоны';
  @override
  String get featureNameCapture => 'Захоп вэб-старонак';
  @override
  String get featureNameTodo => 'Заданні і напамінні';
  @override
  String get featureNameJournal => 'Дзённік';
  @override
  String get featureNameCalendar => 'Каляндар';
  @override
  String get featureNameLists => 'Спісы';
  @override
  String get featureNameShopping => 'Спісы пакупак';
  @override
  String get featureNameAudio => 'Галасавыя заўвагі';
  @override
  String get featureNameTranscription => 'Транскрыпцыя';
  @override
  String get featureNameSlides => 'Прэзентацыі';
  @override
  String get featureNameFlashcards => 'Картачкі і вывучэнне';
  @override
  String get featureNameReaders => 'Чытальнікі PDF, EPUB і коміксаў';
  @override
  String get featureNameAnnotations => 'Анатацыі';
  @override
  String get featureNameOcr => 'Распазнаванне тэксту';
  @override
  String get featureNameHome => 'Галоўная';
  @override
  String get featureNameWidgets => 'Віджэты галоўнага экрана';
  @override
  String get featuresDescription =>
      'Што выкарыстоўвае гэтая бібліятэка. Выключэнне нічога не выдаляе з '
      'вашых файлаў.';
  @override
  String get featuresPresetLabel => 'Набор';
  @override
  String get featurePresetEverything => 'Усё';
  @override
  String get featurePresetWriting => 'Пісьмо';
  @override
  String get featurePresetNotesOnly => 'Толькі нататкі';
  @override
  String get featurePresetTasks => 'Заданні і дзённік';
  @override
  String get featurePresetCustom => 'Уласны';
  @override
  String get featurePresetEverythingHint => 'ўся праграма';
  @override
  String get featurePresetWritingHint => 'нататкі, пошук, шаблоны, чытальнікі';
  @override
  String get featurePresetNotesOnlyHint => 'нататкі, пошук, спасылкі';
  @override
  String get featurePresetTasksHint => 'заданні, дзённік, каляндар, Галоўная';
  @override
  String get featuresSectionFinding => 'Пошук і пісьмо';
  @override
  String get featuresSectionPlanning => 'Планаванне';
  @override
  String get featuresSectionKinds => 'Віды нататак';
  @override
  String get featuresSectionReading => 'Чытанне';
  @override
  String get featuresSectionAround => 'Вакол праграмы';
  @override
  String featureNeeds(String feature) => 'Патрабуе: $feature';
  @override
  String get featureAboutSearch => 'Знаходзіць словы ва ўсіх нататках';
  @override
  String get featureAboutQuickNote => 'Адна нататка заўсёды пад рукой';
  @override
  String get featureAboutTemplates => 'Новыя нататкі, ужо часткова запоўненыя';
  @override
  String get featureAboutCapture => 'Захоўвае вэб-старонкі і цытаты як нататкі';
  @override
  String get featureAboutTodo => 'Справы ў todo.txt з напамінамі';
  @override
  String get featureAboutJournal => 'Адна нататка на дзень';
  @override
  String get featureAboutCalendar => 'Падзеі ў calendar.txt з напамінамі';
  @override
  String get featureAboutLists => 'Нататкі з пунктамі, якія можна адзначаць';
  @override
  String get featureAboutShopping => 'Што купіць і колькі';
  @override
  String get featureAboutAudio => 'Галасавыя запісы ўнутры нататкі';
  @override
  String get featureAboutTranscription => 'Ператварае галасавыя запісы ў тэкст';
  @override
  String get featureAboutSlides => 'Нататкі, паказаныя як прэзентацыя';
  @override
  String get featureAboutFlashcards =>
      'Карткі з пытаннем і адказам, каб вучыць на памяць';
  @override
  String get featureAboutKanban =>
      'Карткі, якія пераходзяць са слупка ў слупок па ходзе працы';
  @override
  String get featureAboutReaders => 'Адкрывае PDF, кнігі і коміксы ў Niman';
  @override
  String get featureAboutAnnotations => 'Вылучэнні і каментарыі да прачытанага';
  @override
  String get featureAboutCatalogs =>
      'Знаходзіць і спампоўвае кнігі з анлайн-каталогаў';
  @override
  String get featureAboutOcr => 'Чытае тэкст на відарысах і сканах';
  @override
  String get featureAboutHome => 'Пачатковая старонка з пліткамі на ваш выбар';
  @override
  String get featureAboutWidgets =>
      'Вашы заданні і нататкі на галоўным экране тэлефона';
  @override
  String get featureOffSearch => 'Выключана: няма экрана і каманд пошуку';
  @override
  String get featureOffQuickNote =>
      'Выключана: падзелены тэкст ідзе ў: Імпартаваць';
  @override
  String get featureOffTemplates =>
      'Выключана: новыя нататкі і запісы дзённіка пачынаюцца са стандартнага '
      'пачатку';
  @override
  String get featureOffCapture =>
      'Выключана: няма захавання старонак; спасылкі застаюцца звычайнымі '
      'спасылкамі';
  @override
  String get featureOffTodo =>
      'Выключана: todo.txt застаецца звычайным файлам; няма напамінаў';
  @override
  String get featureOffJournal =>
      'Выключана: запісы застаюцца звычайнымі нататкамі';
  @override
  String get featureOffCalendar =>
      'Выключана: calendar.txt застаецца звычайным файлам; няма напамінаў пра '
      'падзеі';
  @override
  String get featureOffKind => 'Выключана: яны адчыняюцца як звычайныя нататкі';
  @override
  String get featureOffTranscription =>
      'Выключана: няма дзеяння транскрыпцыі; галасавыя нататкі і далей можна '
      'запісваць і прайграваць';
  @override
  String get featureOffReaders => 'Выключана: адчыняюцца ў сістэмнай праграме';
  @override
  String get featureOffAnnotations =>
      'Выключана: няма вылучэнняў і адзнак; ужо створаныя нататкі застаюцца';
  @override
  String get featureOffOcr =>
      'Выключана: няма сканавання; ужо прачытаны тэкст застаецца';
  @override
  String get featureOffHome => 'Выключана: няма экрана і плітак Галоўная';
  @override
  String get featureOffWidgets =>
      'Выключана: віджэты паказваюць, што гэта выключана';
  @override
  String get featuresIntroTitle =>
      'Выберыце, што выкарыстоўвае гэтая бібліятэка';
  @override
  String get featuresIntroBody =>
      'Niman цяпер дазваляе выбраць, што выкарыстоўвае гэтая бібліятэка. Усё '
      'ўключана; выключыце тое, што вам не патрэбна. Змяніць гэта можна '
      'пазней у: Налады → Функцыі.';
  @override
  String get featuresIntroDone => 'Гатова';
  @override
  String get featuresCreatedTitle => 'Для чаго гэтая бібліятэка?';
  @override
  String get featuresCreatedBody =>
      'Выберыце пачатак. Ён толькі ўсталёўвае пераключальнікі ніжэй; любы з '
      'іх можна змяніць, цяпер або пазней у: Налады → Функцыі.';
  @override
  String get featuresShowIntroTitle => 'Паказаць гэты ўступ зноў';
  @override
  String get featuresShowIntroBody =>
      'Картка, якая тлумачыць гэты экран. Яна не змяняе ніводнага '
      'пераключальніка.';
  @override
  String get featuresShowIntroAction => 'Паказаць';
  @override
  String featuresRemindersCancelled(int count) => 'Скасаваныя напаміны: $count';
  @override
  String get navigationStart => 'Адкрываецца на';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden схавана: праграма адкрываецца на $start.';

  @override
  String get newSlidesTitle => 'Новая прэзентацыя';

  @override
  String get newSlidesDefault => 'Мая прэзентацыя';

  @override
  String get showSlidesTooltip => 'Паказаць слайды';

  @override
  String get slidesPresent => 'Паказаць';

  @override
  String get slidesPresenterView => 'Рэжым дакладчыка';

  @override
  String get slidesMarkdownPreview => 'Перадпрагляд Markdown';

  @override
  String get slidesExportPdf => 'Экспартаваць слайды як PDF';

  @override
  String get slidesSpeakerNotes => 'Нататкі дакладчыка';

  @override
  String get slidesOverview => 'Агляд';

  @override
  String get slidesNotes => 'Нататкі';

  @override
  String get slidesExit => 'Выйсці';

  @override
  String get slidesPrevious => 'Папярэдні';

  @override
  String get slidesNext => 'Наступны';

  @override
  String get slidesNow => 'Зараз';

  @override
  String get slidesElapsed => 'Прайшло';

  @override
  String get slidesSlideOnly => 'Толькі слайд';

  @override
  String get slidesPause => 'Паўза';

  @override
  String get slidesRestart => 'Пачаць зноў';

  @override
  String get slidesSwipeToExit => 'Правядзіце ўніз, каб выйсці';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Патрэбна адкрытая прэзентацыя';

  @override
  String get slidesTemplateSecond => 'Другі слайд';

  @override
  String get slidesTemplatePoint => 'Пункт';

  @override
  String get slidesTemplateNote => 'што тут сказаць — бачыце толькі вы.';

  @override
  String get tabHome => 'Галоўная';

  @override
  String get homeTileActions => 'Дзеянні';

  @override
  String get homeTileJournalToday => 'Дзённік на сёння';

  @override
  String get homeTileTasksDue => 'Задачы з тэрмінам';

  @override
  String get homeTileRecent => 'Нядаўна змененыя';
  @override
  String get homeTileContinueReading => 'Працягнуць чытанне';

  @override
  String get homeTilePinned => 'Замацаваныя';

  @override
  String get homeTileJournalCalendar => 'Каляндар дзённіка';

  @override
  String get homeTileTopTags => 'Галоўныя тэгі';

  @override
  String get homeTileRandomNote => 'Выпадковая нататка';

  @override
  String get homeTileSearch => 'Захаваны пошук';

  @override
  String get homeJournalEmpty => 'Сёння яшчэ нічога не напісана.';

  @override
  String get homeJournalWrite => 'Напісаць запіс на сёння';

  @override
  String get homeTasksEmpty => 'Няма адкрытых задач.';
  @override
  String get homeTileEventsToday => 'Падзеі сёння';
  @override
  String get homeEventsEmpty => 'Сёння падзей няма';

  @override
  String get homeNotesEmpty => 'Нататак пакуль няма.';
  @override
  String get homeReadingEmpty => 'Яшчэ няма пачатых кніг, коміксаў і PDF.';

  @override
  String get homePinnedEmpty => "Замацуйце нататку, і яна з'явіцца тут.";

  @override
  String get homeTagsEmpty => 'Тэгаў пакуль няма.';

  @override
  String get homeSearchEmpty => 'Нічога не знойдзена.';

  @override
  String get homeSearchNoQuery => 'Запыт яшчэ не зададзены.';

  @override
  String get homeRandomAnother => 'Іншая';

  @override
  String get homeEdit => 'Змяніць галоўную';

  @override
  String get homeEditDone => 'Гатова';

  @override
  String get homeReset => 'Скінуць';

  @override
  String get homeResetTitle => 'Скінуць галоўную?';

  @override
  String get homeResetBody => 'Усе пліткі вернуцца да галоўнай па змаўчанні.';

  @override
  String get homeUseLibraryTitle => 'Ужываць галоўную бібліятэкі?';

  @override
  String get homeUseLibraryBody =>
      "Уласная галоўная гэтай прылады будзе адкінута, і тут зноў з'явіцца "
      'галоўная бібліятэкі.';

  @override
  String get homeUseLibraryConfirm => 'Адкінуць';

  @override
  String get homeAddTiles => 'Дадаць пліткі';

  @override
  String get homeHiddenTiles => 'Схаваныя';

  @override
  String get homeTileOnHome => 'На галоўнай';

  @override
  String get homeTileHide => 'Схаваць';

  @override
  String get homeTileShow => 'Паказаць';

  @override
  String get homeTileMove => 'Перамясціць і змяніць памер';

  @override
  String get homeMoveLeft => 'Улева';

  @override
  String get homeMoveRight => 'Управа';

  @override
  String get homeMoveUp => 'Уверх';

  @override
  String get homeMoveDown => 'Уніз';

  @override
  String get homeWider => 'Шырэй';

  @override
  String get homeNarrower => 'Вузей';

  @override
  String get homeTaller => 'Вышэй';

  @override
  String get homeShorter => 'Ніжэй';

  @override
  String get homeTileSettings => 'Налады пліткі';

  @override
  String get homeSearchName => 'Назва';

  @override
  String get homeSearchQuery => 'Запыт';

  @override
  String get homeSearchQueryHint => 'Словы або ключ = значэнне';

  @override
  String get homeGridHint =>
      'Цягніце плітку, каб перамясціць яе, і яе вугал, каб змяніць памер.';

  @override
  String get homeColumnHint =>
      'Утрымлівайце плітку, потым цягніце, каб перамясціць яе. Цягніце яе '
      'вугал, каб змяніць памер.';

  @override
  String get homeActionAdd => 'Дадаць дзеянне';

  @override
  String get homeActionAsk => 'Пытаць';

  @override
  String get homeActionAskHint => 'Пытаецца пры націсканні кнопкі';

  @override
  String get homeActionCaptureFolder => 'Папка для захопленняў';

  @override
  String get homeActionDefaultFolder => 'Куды ідуць новыя заўвагі';

  @override
  String get homeActionContext => 'Кантэкст';

  @override
  String get homeActionEdit => 'Змяніць дзеянне';

  @override
  String get homeActionFieldAdd => 'Дадаць поле';

  @override
  String get homeActionFieldKey => 'Ключ frontmatter';

  @override
  String get homeActionFields => 'Палі';

  @override
  String get homeActionFixed => 'Фіксавана';

  @override
  String get homeActionFixedHint => 'Тэкст або {{date}}';

  @override
  String get homeActionFolder => 'Папка';

  @override
  String get homeActionIcon => 'Значок';

  @override
  String get homeActionKind => 'Робіць';

  @override
  String get homeActionKindOpenNote => 'Адкрыць нататку';

  @override
  String get homeActionLabel => 'Подпіс';

  @override
  String get homeActionNoNote => 'Нататка не выбрана';

  @override
  String get homeActionNote => 'Нататка';

  @override
  String get homeActionNoTemplate => 'Няма: пустая нататка';

  @override
  String get homeActionNoteName => 'Назва';

  @override
  String get homeActionOpenAfter => 'Адкрыць пасля стварэння';

  @override
  String get homeActionProject => 'Праект';

  @override
  String get homeActionTemplate => 'Шаблон';

  @override
  String homeActionMissing(String path) => '$path больш няма ў бібліятэцы';

  @override
  String get flashcardsName => 'Картачкі';
  @override
  String get newFlashcardsTitle => 'Новыя картачкі';
  @override
  String get newFlashcardsDefault => 'Мае картачкі';
  @override
  String get showFlashcardsTooltip => 'Паказаць картачкі';
  @override
  String get flashcardsNoCategory => 'Без катэгорыі';
  @override
  String flashcardsDueCount(int count) => 'Да паўтарэння: $count';
  @override
  String flashcardsNewCount(int count) => 'Новых: $count';
  @override
  String flashcardsCardCount(int count) => 'Картачак: $count';
  @override
  String flashcardsStudyCount(int count) => 'Вучыць: $count';
  @override
  String flashcardsStudyCards(int count) => 'Вучыць картачак: $count';
  @override
  String get flashcardsStudyDeck => 'Вучыць гэтую калоду';
  @override
  String get flashcardsAddCard => 'Дадаць картачку';
  @override
  String get flashcardsQuestion => 'Пытанне';
  @override
  String get flashcardsAnswer => 'Адказ';
  @override
  String get flashcardsNextColumn => 'Наступная';
  @override
  String get flashcardsDue => 'Да паўтарэння';
  @override
  String get flashcardsNew => 'Новая';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'праз 1 дзень' : 'праз $count дз.';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'праз 1 месяц' : 'праз $count мес.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'праз 1 год' : 'праз $count г.';
  @override
  String get flashcardsRepeated => 'Паўтараецца';
  @override
  String get flashcardsRepeatedTip =>
      'Гэтае пытанне ў калодзе сустракаецца не раз';
  @override
  String get flashcardsEmpty => 'Картачак пакуль няма';
  @override
  String get flashcardsEditCard => 'Рэдагаваць картачку';
  @override
  String get highlightCardsAction => 'Стварыць картку';
  @override
  String get highlightCardsCommand =>
      'Стварыць карткі з вылучэнняў гэтай кнігі…';
  @override
  String get highlightCardsTitle => 'Карткі з вылучэнняў';
  @override
  String get highlightCardsCategory => 'Катэгорыя калоды';
  @override
  String get highlightCardsExisting => 'Існуючая калода…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Створана картак: $made · ужо былі: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Гэта нататка не калода картак';
  @override
  String get highlightCardsNone => 'Няма вылучэнняў для картак';
  @override
  String get flashcardsSuspend => 'Прыпыніць картку';
  @override
  String get flashcardsResume => 'Аднавіць картку';
  @override
  String get flashcardsBury => 'Адкласці да заўтра';
  @override
  String get flashcardsSuspended => 'Прыпынена';
  @override
  String get flashcardsBuried => 'Адкладзена';
  @override
  String get flashcardsLeech => 'Складаная';
  @override
  String get flashcardsSentence => 'Сказ';
  @override
  String get flashcardsEditNote =>
      'Прагрэс захоўваецца, пакуль пытанне не зменіцца. Niman '
      'перапісвае гэтую картачку ў нататцы.';
  @override
  String flashcardsKindRows(int count) => 'Радкоў табліцы: $count';
  @override
  String flashcardsKindLines(int count) => 'Радкоў «::»: $count';
  @override
  String flashcardsKindClozes(int count) => 'Прапускаў: $count';
  @override
  String get flashcardsEditMarkdown => 'Рэдагаваць як Markdown';
  @override
  String get flashcardsColumnsTitle => 'Слупкі пытання і адказу';
  @override
  String get flashcardsQuestionColumn => 'Слупок пытання';
  @override
  String get flashcardsAnswerColumn => 'Слупок адказу';
  @override
  String get flashcardsColumnsNone =>
      'Ніводная табліца ў гэтай нататцы не мае больш за два слупкі.';
  @override
  String get flashcardsResetAction => 'Скінуць паўтарэнне гэтай калоды';
  @override
  String get flashcardsResetTitle => 'Скінуць паўтарэнне?';
  @override
  String get flashcardsResetBody =>
      'Кожная картачка калоды зноў стане новай. Нататка не зменіцца.';
  @override
  String get flashcardsResetConfirm => 'Скінуць';
  @override
  String get commandNeedFlashcardNote =>
      'Патрэбна адкрытая нататка з картачкамі';

  @override
  String get flashcardsCardsLabel => 'Картачкі';
  @override
  String get flashcardsShowAnswer => 'Паказаць адказ';
  @override
  String get flashcardsGradeAgain => 'Яшчэ раз';
  @override
  String get flashcardsGradeHard => 'Цяжка';
  @override
  String get flashcardsGradeGood => 'Добра';
  @override
  String get flashcardsGradeEasy => 'Лёгка';
  @override
  String get flashcardsToday => 'сёння';
  @override
  String get flashcardsTomorrow => 'заўтра';
  @override
  String flashcardsReviewTitle(String deck) => 'Вывучэнне · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Яшчэ раз: $count';
  @override
  String get flashcardsDoneToday => 'На сёння ўсё';
  @override
  String flashcardsReviewedCount(int count) => 'Паўторана: $count';
  @override
  String flashcardsMinutes(int count) => '$count хв';
  @override
  String flashcardsNextOn(String when) => 'Далей: $when';
  @override
  String get flashcardsNothingScheduled => 'Нічога не запланавана';
  @override
  String get flashcardsNextDeck => 'Наступная калода';
  @override
  String get flashcardsBackToDeck => 'Назад да калоды';
  @override
  String get flashcardsEndReview => 'Скончыць паўтарэнне';
  @override
  String get tabStudy => 'Вывучэнне';
  @override
  String get studyEmpty => 'Пакуль няма калод';
  @override
  String get studyEmptyHint =>
      'Нататка з type: flashcard — гэта калода картак.';
  @override
  String get studyStatsTitle => 'Статыстыка';
  @override
  String get studyStatsForecast => 'Да паўтарэння ў бліжэйшыя 14 дзён';
  @override
  String get studyStatsReviewed => 'Карткі, апошні раз паўтораныя за 14 дзён';
  @override
  String studyStatsRetention(int percent) => 'Запомнена: $percent%';
  @override
  String studyStatsStreak(int days) => 'Серыя ў днях: $days';
  @override
  String get studyStatsToday => 'Сёння';
  @override
  String get statisticsWeek => 'Тыдзень';
  @override
  String get statisticsMonth => 'Месяц';
  @override
  String get statisticsYear => 'Год';
  @override
  String get statisticsTasks => 'Выкананыя заданні';
  @override
  String get statisticsJournal => 'Дні ў дзённіку';
  @override
  String get statisticsBooks => 'Прачытаныя кнігі';
  @override
  String get statisticsReading => 'Час чытання';
  @override
  String get statisticsStudy => 'Час вывучэння';
  @override
  String get statisticsCards => 'Паўтораныя карткі';
  @override
  String get statisticsWords => 'Напісаныя словы';
  @override
  String get statisticsNotes => 'Створаныя заўвагі';
  @override
  String statisticsSince(String date) => 'ад $date';
  @override
  String statisticsHours(int hours) => '$hours гадз';
  @override
  String get statisticsFromFiles =>
      'Заданні, дні ў дзённіку і прачытаныя кнігі лічацца з вашых '
      'файлаў, наколькі даўно яны вядуцца.';
  @override
  String get statisticsFromRecord =>
      'Іншыя лічбы лічацца ад дня, калі быў уключаны запіс.';
  @override
  String get statisticsNothing => 'У гэты дзень нічога';
  @override
  String statisticsActiveDays(int days) => 'Актыўныя дні: $days';
  @override
  String get statisticsLess => 'Менш';
  @override
  String get statisticsMore => 'Больш';
  @override
  String get statisticsRecorded => 'Што запісваецца';
  @override
  String get statisticsAskTitle =>
      'Запісваць вашу актыўнасць у гэтай бібліятэцы?';
  @override
  String get statisticsAskBody =>
      'Niman ужо лічыць заданні, дні ў дзённіку і прачытаныя кнігі з '
      'вашых файлаў. Гэта ён можа лічыць толькі ад цяпер:';
  @override
  String get statisticsReadingHint =>
      'Хвіліны ў дзень, у кнігах, PDF і коміксах';
  @override
  String get statisticsStudyHint => 'Хвіліны і карткі ў дзень';
  @override
  String get statisticsWordsHint =>
      'Напісаныя словы і створаныя заўвагі ў дзень, ва ўсіх заўвагах';
  @override
  String get statisticsAskPrivacy =>
      'Захоўваюцца толькі дзённыя сумы, у папцы бібліятэкі: без назваў '
      'і без тэксту. Яны сінхранізуюцца разам з бібліятэкай. У '
      'агульнай бібліятэцы гэта сумы ўсіх разам, без імёнаў.';
  @override
  String get statisticsRecord => 'Запісваць';
  @override
  String get statisticsPrevious => 'Папярэдні перыяд';
  @override
  String get statisticsNext => 'Наступны перыяд';
  @override
  String get homeTileActivity => 'Актыўнасць';
  @override
  String get statisticsThisWeek => 'Гэты тыдзень';
  @override
  String get studyStatsRecorded => 'Карткі, паўтораныя за апошнія 14 дзён';
  @override
  String get statisticsGoals => 'Мэты';
  @override
  String get statisticsGoalsHint =>
      'Паказваюцца на старонцы «Статыстыка» і на плітцы «Актыўнасць». Без '
      'апавяшчэнняў';
  @override
  String get statisticsGoalBooks => 'Кніг за год';
  @override
  String get statisticsGoalMinutes => 'Хвілін чытання ў дзень';
  @override
  String statisticsBooksIn(String year) => 'Кнігі за $year';
  @override
  String get statisticsReadToday => 'Прачытана сёння';
  @override
  String statisticsOf(String done, String goal) => '$done з $goal';
  @override
  String get statisticsGoalNeedsReading => 'Патрэбен запіс часу чытання';
  @override
  String get featureAboutStatistics =>
      'Выкананыя заданні, дні ў дзённіку, прачытаныя кнігі, а таксама '
      'час і словы, якія вы дазволіце лічыць';
  @override
  String get featureOffStatistics =>
      'Выключана: няма старонкі і нічога не запісваецца. Запісанае '
      'застаецца';
  @override
  String get settingsWordsStatistics =>
      'актыўнасць, адсочванне, час чытання, словы, прыватнасць';
  @override
  String get settingsNewCardsPerDay => 'Новых картак у дзень';
  @override
  String get settingsNewCardsPerDayHint => 'На калоду. 0 — без новых картак.';
  @override
  String get settingsSuspendLeeches => 'Прыпыняць складаныя карткі';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Картка, забытая $lapses разоў, больш не паказваецца.';
  @override
  String get settingsStudyStartOver => 'Пачаць нанова';
  @override
  String get settingsResetAllReviews => 'Скінуць усе паўтарэнні';
  @override
  String get resetAllReviewsTitle => 'Скінуць усе паўтарэнні?';
  @override
  String get resetAllReviewsBody =>
      'Кожная картка кожнай калоды зноў стане новай. Нататкі не змяняюцца.';
  @override
  String get makeFlashcardsTitle => 'Зрабіць картачкі';
  @override
  String get makeFlashcardsDeck => 'Калода';
  @override
  String get makeFlashcardsDeckHint =>
      'Катэгорыі праз /. Пуста: Без катэгорыі.';
  @override
  String get makeFlashcardsWrites => 'Запісваецца ў frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Зрабіць картачак: $count';
  @override
  String get makeFlashcardsNone =>
      'У гэтай нататцы няма табліцы, радка :: або вылучэння для картачак.';
  @override
  String get commandNeedPlainNote => 'Патрэбна адкрытая нататка без тыпу';
  @override
  String get commandNeedEditorOpen => 'Патрэбная нататка, адкрытая ў рэдактары';
  @override
  String get studyNothingToday => 'Сёння няма чаго вучыць';
  @override
  String get featureNameKanban => 'Канбан-дошкі';
  @override
  String get newKanbanHere => 'Новая канбан-дошка тут';
  @override
  String get newKanbanTitle => 'Новая канбан-дошка';
  @override
  String get newKanbanDefault => 'Мая дошка';
  @override
  String get featureNameWhiteboards => 'Дошкі';
  @override
  String get featureAboutWhiteboards => 'Вольная паверхня з картак і стрэлак';
  @override
  String get featureNameProjects => 'Праекты';
  @override
  String get featureAboutProjects =>
      'Раманы і іншая праца з уласнымі відамі нататак';
  @override
  String get novelType => 'Раман';
  @override
  String get novelManuscript => 'Рукапіс';
  @override
  String get novelScenes => 'Сцэны';
  @override
  String get novelCharacters => 'Персанажы';
  @override
  String get novelWorld => 'Свет';
  @override
  String get novelScene => 'Сцэна';
  @override
  String get novelCharacter => 'Персанаж';
  @override
  String get novelPlace => 'Месца';
  @override
  String get novelEvent => 'Падзея';
  @override
  String get newProjectTitle => 'Новы праект';
  @override
  String get projectMakeFolder => 'Зрабіць гэту папку праектам';
  @override
  String get projectFolderTaken => 'Тут ужо ёсць нешта з такой назвай';
  @override
  String get projectTypeEmpty => 'Пусты';
  @override
  String get projectTypeEmptyAbout => 'Нататка праекта і больш нічога';
  @override
  String get projectTypeNovelAbout =>
      'Сцэны, персанажы, месцы, падзеі і рукапіс';
  @override
  String get courseType => 'Курс';
  @override
  String get projectTypeCourseAbout => 'Заняткі, заданні, тэмы і матэрыялы';
  @override
  String get researchType => 'Даследаванне';
  @override
  String get projectTypeResearchAbout =>
      'Пытанні, крыніцы, эксперыменты і чарнавікі';
  @override
  String get thesisType => 'Дыпломная праца';
  @override
  String get projectTypeThesisAbout =>
      'Пытанні, крыніцы, эксперыменты і рукапіс';
  @override
  String get softwareType => 'Праграма';
  @override
  String get projectTypeSoftwareAbout => 'Рашэнні, версіі, працы і праблемы';
  @override
  String get softwareBody => 'Што робіць праграма, і для каго.';
  @override
  String get softwareDecision => 'Рашэнне';
  @override
  String get softwareDecisions => 'Рашэнні';
  @override
  String get softwareVersions => 'Версіі';
  @override
  String get softwareWork => 'Праца';
  @override
  String get softwareWorks => 'Працы';
  @override
  String get softwareProblem => 'Праблема';
  @override
  String get softwareProblems => 'Праблемы';
  @override
  String get softwareTaken => 'Прынята';
  @override
  String get softwareWhy => 'Чаму';
  @override
  String get softwareProposed => 'Прапанаванае';
  @override
  String get softwareInForce => 'Дзейнае';
  @override
  String get softwareSuperseded => 'Састарэлае';
  @override
  String get softwareReplaces => 'Замяняе';
  @override
  String get softwareReleaseDay => 'Дзень выпуску';
  @override
  String get softwarePlanned => 'Запланаваная';
  @override
  String get softwareReleased => 'Выпушчаная';
  @override
  String get softwareSeverity => 'Сур’ёзнасць';
  @override
  String get softwareSevere => 'Сур’ёзная';
  @override
  String get softwareMedium => 'Сярэдняя';
  @override
  String get softwareMinor => 'Нязначная';
  @override
  String get softwareOpen => 'Адкрытая';
  @override
  String get softwareSolved => 'Вырашаная';
  @override
  String get softwareRejected => 'Адхіленыя варыянты';
  @override
  String get softwareNews => 'Новае';
  @override
  String get softwareRepeat => 'Як паўтарыць';
  @override
  String get softwareCause => 'Прычына';
  @override
  String get softwareOpenProblems => 'Адкрытыя праблемы';
  @override
  String get softwareDecided => 'Дзейныя рашэнні';
  @override
  String get softwareUnexplained => 'Рашэнні без тлумачэння';
  @override
  String get researchBody => 'Што вы хочаце высветліць, і чаму.';
  @override
  String get researchQuestions => 'Пытанні';
  @override
  String get researchSource => 'Крыніца';
  @override
  String get researchSources => 'Крыніцы';
  @override
  String get researchExperiment => 'Эксперымент';
  @override
  String get researchExperiments => 'Эксперыменты';
  @override
  String get researchDraft => 'Чарнавік';
  @override
  String get researchDrafts => 'Чарнавікі';
  @override
  String get researchOpen => 'Адкрытае';
  @override
  String get researchPartly => 'Часткова';
  @override
  String get researchSettled => 'Вырашанае';
  @override
  String get researchAnswer => 'Адказ на цяпер';
  @override
  String get researchAgainst => 'Супярэчыць';
  @override
  String get researchToRead => 'Прачытаць';
  @override
  String get researchRead => 'Прачытаная';
  @override
  String get researchStart => 'Пачатак';
  @override
  String get researchEnd => 'Канец';
  @override
  String get researchToPrepare => 'Падрыхтаваць';
  @override
  String get researchConcluded => 'Завершаны';
  @override
  String get researchResult => 'Вынік';
  @override
  String get researchCited => 'Цытаваныя крыніцы';
  @override
  String get researchToWrite => 'Напісаць';
  @override
  String get researchWriting => 'Пішацца';
  @override
  String get researchRevising => 'На дапрацоўцы';
  @override
  String get researchFinished => 'Гатовы';
  @override
  String get researchMethod => 'Метад';
  @override
  String get researchObservations => 'Назіранні';
  @override
  String get researchUnderWay => 'Бягучыя эксперыменты';
  @override
  String get researchOpposing => 'Супярэчлівыя крыніцы';
  @override
  String get researchUnasked => 'Эксперыменты без пытання';
  @override
  String get courseBody => 'Пра што гэты курс.';
  @override
  String get courseProgress => 'Прагрэс';
  @override
  String get courseNext => 'Бліжэйшыя заданні';
  @override
  String get courseReview => 'Паўтарыць';
  @override
  String get courseLesson => 'Занятак';
  @override
  String get courseLessons => 'Заняткі';
  @override
  String get courseAssignment => 'Заданне';
  @override
  String get courseAssignments => 'Заданні';
  @override
  String get courseTopic => 'Тэма';
  @override
  String get courseTopics => 'Тэмы';
  @override
  String get courseMaterial => 'Матэрыял';
  @override
  String get courseMaterials => 'Матэрыялы';
  @override
  String get courseDue => 'Тэрмін';
  @override
  String get courseToAttend => 'Наперадзе';
  @override
  String get courseAttended => 'Пройдзены';
  @override
  String get courseReviewed => 'Паўтораны';
  @override
  String get courseDoing => 'У працы';
  @override
  String get courseHandedIn => 'Здадзена';
  @override
  String get courseGrade => 'Адзнака';
  @override
  String get courseUnderstood => 'Зразумела';
  @override
  String get courseNo => 'Не';
  @override
  String get coursePartly => 'Часткова';
  @override
  String get courseYes => 'Так';
  @override
  String get courseNeeds => 'Спачатку трэба';
  @override
  String get projectTypeOwnAbout => 'З вашых шаблонаў';
  @override
  String get projectWillCreate => 'Будзе створана';
  @override
  String projectWordsOf(int words, int goal) => '$words з $goal слоў';
  @override
  String get projectsEmpty => 'Праектаў яшчэ няма';
  @override
  String get projectsEmptyHint =>
      'Праект трымае разам нататкі адной працы: раман з яго сцэнамі, '
      'персанажамі і месцамі';
  @override
  String get projectsFolderTitle => 'Папка праектаў';
  @override
  String get projectsFolderSubtitle => 'Новыя праекты';
  @override
  String sheetNoTemplate(String kind) =>
      'Тып праекта не мае шаблона для „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Палі гэтага віду нататкі не ўдаецца прачытаць з шаблона';
  @override
  String get sheetOpenTemplate => 'Адкрыць шаблон';
  @override
  String get manuscriptColumns => 'Слупкі';
  @override
  String get manuscriptList => 'Спіс';
  @override
  String get manuscriptOrder => 'Упарадкаваць па';
  @override
  String get manuscriptGroup => 'Групаваць па';
  @override
  String get manuscriptNoGroup => 'Без груп';
  @override
  String get manuscriptChapter => 'Раздзел';
  @override
  String get manuscriptWords => 'Словы';
  @override
  String get manuscriptAddChapter => 'Дадаць раздзел';
  @override
  String get manuscriptChapterHint => 'Назва раздзела';
  @override
  String get manuscriptDeleteChapter => 'Выдаліць раздзел';
  @override
  String get manuscriptTakeOut => 'Выняць з кнігі';
  @override
  String get manuscriptNotPlaced => 'Не размешчаныя';
  @override
  String get manuscriptNotPlacedAbout =>
      'Нататкі праекта, якіх не называе ніводны раздзел';
  @override
  String get showManuscriptTooltip => 'Паказаць рукапіс';
  @override
  String get whiteboardFromProject => 'З праекта';
  @override
  String get whiteboardOnlyAbsent => 'Толькі тое, чаго тут няма';
  @override
  String get whiteboardTurnInto => 'Ператварыць у';
  @override
  String get whiteboardPlainNote => 'Звычайная заўвага';
  @override
  String get whiteboardLayOutScenes => 'Раскласці па раздзелах';
  @override
  String get overviewLast => 'Працягнуць адсюль';
  @override
  String get overviewChecks => 'Трэба ўпарадкаваць';
  @override
  String get overviewCustomise => 'Наладзіць';
  @override
  String get overviewAddPanel => 'Дадаць панэль';
  @override
  String get overviewFromNotes => 'З нататак праекта';
  @override
  String get overviewFromScratch => 'З нуля';
  @override
  String get overviewOwnView => 'Свой выгляд';
  @override
  String get overviewOwnText => 'Тэкст';
  @override
  String get overviewPresent => 'Ужо ёсць';
  @override
  String get overviewStandard => 'Вярнуць стандартны';
  @override
  String get overviewHalf => 'Палова шырыні';
  @override
  String get overviewFull => 'Уся шырыня';
  @override
  String get viewEdit => 'Змяніць выгляд';
  @override
  String get viewInsert => 'Выгляд нататак';
  @override
  String get viewHow => 'Як іх паказваць';
  @override
  String get viewParts => 'Гатовыя часткі';
  @override
  String get viewCounts => 'Падлікі';
  @override
  String get viewHintTable =>
      'Радок для кожнай нататкі, слупок для кожнай уласцівасці';
  @override
  String get viewHintCards =>
      'Картка для кожнай нататкі, з яе выявай, калі яна ёсць';
  @override
  String get viewHintColumns =>
      'Дошка: картка, перанесеная ў іншы слупок, змяняе сваю нататку';
  @override
  String get viewHintCounts => 'Колькі нататак маюць кожнае значэнне';
  @override
  String get viewHintProgress => 'Напісаныя словы ў параўнанні з мэтай';
  @override
  String get viewHintProjects => "Праекты, якія з'яўляюцца яго часткай";
  @override
  String get viewHintChapters => 'Раздзелы з іх словамі';
  @override
  String get viewHintTimeline => 'Тое, што адбываецца, у тым парадку';
  @override
  String get viewHintChecks => 'Што засталося ўпарадкаваць';
  @override
  String get viewWhich => 'Якія нататкі';
  @override
  String get viewWhichHint =>
      'Адзін від або некалькі; без выбару — нататкі ўсіх відаў';
  @override
  String get viewAddCondition => 'Дадаць умову';
  @override
  String get viewIs => 'роўна';
  @override
  String get viewIsNot => 'не роўна';
  @override
  String get viewHas => 'ёсць';
  @override
  String get viewLacks => 'адсутнічае';
  @override
  String get viewRest => 'Іншыя словы для пошуку';
  @override
  String get viewRestHint =>
      'Як у полі пошуку: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Дзе шукаць';
  @override
  String get viewHere => 'Гэты праект';
  @override
  String get viewEverywhere => 'Уся бібліятэка';
  @override
  String get viewSees => 'Што паказваць з кожнай нататкі';
  @override
  String get viewSeesHint => 'У такім парадку; перацягніце, каб перамясціць';
  @override
  String get viewOrder => 'Групы і парадак';
  @override
  String get viewNoGroup => 'Без груп';
  @override
  String get viewNoSort => 'Як іх знаходзіць пошук';
  @override
  String get viewMost => 'Не больш за';
  @override
  String get viewGroupHint =>
      'Адзін загаловак, слупок або падлік для кожнага значэння';
  @override
  String get viewShowText => 'Паказаць тэкст у нататцы';
  @override
  String get viewFix => 'Выправіць у рэдактары';
  @override
  String get formatPanelNoView =>
      'Па-за бібліятэкай няма нататак, якія можна паказаць';
  @override
  String get viewNoProject => 'Гэтая нататка не ўваходзіць ні ў адзін праект.';
  @override
  String get projectTypesTitle => 'Тыпы праектаў';
  @override
  String get projectTypesAbout =>
      'Ужо напісаныя нататкі не перапісваюцца: уласцівасць, прыбраная тут, '
      'застаецца ў іх.';
  @override
  String get projectOverview => 'Агляд';
  @override
  String get typeOverviewAbout =>
      'Кожны новы праект гэтага тыпу пачынаецца з гэтых панэляў. Праекты, што '
      'ўжо ёсць, застаюцца як былі.';
  @override
  String get typeOverviewNotesOf => 'З нататкамі праекта';
  @override
  String get kindNewAbout =>
      'Від нататак мае свае ўласцівасці, як сцэна мае статус. Вы дадасце іх '
      'пасля.';
  @override
  String get kindOne => 'Адна называецца';
  @override
  String get kindOneHint => 'Назва кнопкі, якая яе стварае.';
  @override
  String get kindMany => 'Многія называюцца';
  @override
  String get kindManyHint => 'Назва іх папкі і іх панэлі.';
  @override
  String get kindInOverview => 'Паказваць іх у аглядзе';
  @override
  String get kindInOverviewHint => 'Панэль у новых праектах гэтага тыпу.';
  @override
  String get kindInProjects => 'Таксама ў праектах, якія ўжо ёсць';
  @override
  String get kindInProjectsHint => 'Панэль дадаецца ў канец іх агляду.';
  @override
  String get fieldNameHint => 'Тое, што вы чытаеце на картцы нататкі.';
  @override
  String get fieldTextHint => 'Некалькі слоў, як вы іх напішаце.';
  @override
  String get fieldNumberHint => 'Лік, каб параўноўваць і сартаваць.';
  @override
  String get fieldDateHint => 'Дзень календара.';
  @override
  String get fieldStoryDateHint => 'Дзень гісторыі, у яе ўласным календары.';
  @override
  String get fieldBooleanHint => 'Так або не, са сцяжком.';
  @override
  String get fieldPictureHint => 'Выява з бібліятэкі, паказаная на картцы.';
  @override
  String get fieldFileHint => 'Файл з бібліятэкі, які адкрываецца з карткі.';
  @override
  String get fieldChoiceHint =>
      'Для статусу, ролі, прыярытэту: заўсёды аднолькавыя значэнні, якія можна '
      'лічыць і ставіць у слупкі.';
  @override
  String get fieldLinkHint => 'Іншая нататка, да якой адзін націск.';
  @override
  String get fieldLinksHint => 'Некалькі нататак, да кожнай адзін націск.';
  @override
  String get fieldChoicesHint => 'Слупкі і падлікі ідуць у гэтым парадку.';
  @override
  String get fieldChoiceAdd => 'Дадаць значэнне';
  @override
  String get fieldListHint => 'Побач з назвай, у спісе нататак.';
  @override
  String get fieldTimelineHint => 'На картцы яе дня: патрэбна дата.';
  @override
  String get fieldWhiteboardHint => 'Пад назвай, калі нататка на дошцы.';
  @override
  String get fieldSheetHint => 'На картцы нататкі яна паказваецца заўсёды.';
  @override
  String get fieldExample => 'Як гэта выглядае ў нататцы';
  @override
  String get fieldWritten => 'Як гэта запісана ў нататцы';
  @override
  String get typeIntro => 'Што такое тып праекта?';
  @override
  String get typeIntroOverview => 'Панэлі, з якімі адкрываецца новы праект.';
  @override
  String get typeIntroKinds => 'Віды нататак';
  @override
  String get typeIntroKindsHint =>
      'Сцэны, персанажы, месцы: тыя, што вам патрэбныя.';
  @override
  String get typeIntroFieldsHint =>
      'Што вы запісваеце пра кожную і дзе гэта відаць.';
  @override
  String get guideOpen => 'Адкрыць даведнік';
  @override
  String get projectKindAdd => 'Дадаць від нататкі';
  @override
  String get projectTypeNews => 'Новае ў тыпе праграмы';
  @override
  String get projectTypeNewsAbout =>
      'Гэты тып — копія. Адзначанае дадаецца да яго, і больш нічога не '
      'мяняецца.';
  @override
  String get fieldStoryDate => 'дата ў гісторыі';
  @override
  String get fieldPicture => 'выява';
  @override
  String get fieldFile => 'файл';
  @override
  String get fileFromDevice => 'З гэтай прылады…';
  @override
  String get fieldChoice => 'выбар';
  @override
  String get fieldLink => 'спасылка на нататку';
  @override
  String get fieldLinks => 'спасылкі на нататкі';
  @override
  String get fieldChoices => 'Значэнні, па адным у радку';
  @override
  String get fieldLinkAny => 'Любая нататка';
  @override
  String get fieldShownIn => 'Паказваецца таксама ў';
  @override
  String get fieldRenameNotes => 'Перайменаваць яе і ў нататках?';
  @override
  String get projectPartOf => 'Частка праекта';
  @override
  String get overviewMisplaced => 'Частка самога сябе або праекта, якога няма';
  @override
  String get overviewLoose => 'Нататкі па-за раздзеламі';
  @override
  String get overviewAlone => 'Персанажы без сцэн';
  @override
  String get manuscriptSceneTitles => 'Назвы нататак';
  @override
  String get manuscriptGone => 'Нататкі, якіх ужо няма';
  @override
  String get storyRealCalendar => 'Сапраўдны каляндар';
  @override
  String get storyNewCalendar => 'Новы каляндар';
  @override
  String get storyMainCalendar => 'Асноўны каляндар';
  @override
  String get storyMakeMain => 'Зрабіць асноўным календаром';
  @override
  String get storyOtherCalendar =>
      'Спосаб чытаць і ўводзіць дату: нататкі захоўваюць дату асноўнага '
      'календара.';
  @override
  String get storyMonths => 'Месяцы';
  @override
  String get storyAddMonth => 'Дадаць месяц';
  @override
  String get storyMonthBroken => 'Няма колькасці дзён';
  @override
  String get storyDays => 'Дні';
  @override
  String get storyLeapDays => 'Высакосныя дні';
  @override
  String get storyLeapEvery => 'Раз на колькі гадоў';
  @override
  String get storyWeek => 'Дні тыдня';
  @override
  String get storyEra => 'Пасля года';
  @override
  String get storyEraBefore => 'Да першага года';
  @override
  String get storyFirstDay => 'Яго першы дзень прыпадае на';
  @override
  String get storySharedDay => 'Указаць агульны дзень';
  @override
  String get storySameDays => 'Тыя ж дні ў абодвух';
  @override
  String get storyTime => 'Час';
  @override
  String get storyOutside => 'Даты, якіх няма ў календары';
  @override
  String get storyDatesMoved => 'Гэтыя даты азначалі б іншы дзень';
  @override
  String get storyDatesLeave => 'Пакінуць даты';
  @override
  String get storyDatesMove => 'Перанесці даты';
  @override
  String get timelineTitle => 'Стужка часу';
  @override
  String get timelineChronology => 'Храналогія';
  @override
  String get timelinePlot => 'Сюжэт';
  @override
  String get timelineCompact => 'Сцісла';
  @override
  String get timelineToScale => 'У маштабе';
  @override
  String get timelineOutOfOrder => 'Расказана па-за парадкам';
  @override
  String get timelineNoDate => 'Без даты';
  @override
  String get timelineAbout =>
      'Дайце нататцы дату, і яна будзе тут, у парадку, у якім усё адбываецца.';
  @override
  String get timelineChanged =>
      'Не зроблена: нататка змянілася. Паспрабуйце яшчэ раз.';
  @override
  String get timelineBoth => 'Храналогія і сюжэт';
  @override
  String get timelinePresent => 'Прысутны';
  @override
  String get timelineTwice => 'У дзвюх сцэнах адначасова';
  @override
  String get timelineSetTime => 'Задаць час';
  @override
  String get timelineRows => 'Радкі…';
  @override
  String get timelineAllRows => 'Усе';
  @override
  String get novelUntil => 'Да';
  @override
  String get novelWhen => 'Калі';
  @override
  String get novelPov => 'Пункт гледжання';
  @override
  String get novelStatus => 'Стан';
  @override
  String get novelPortrait => 'Партрэт';
  @override
  String get novelRole => 'Роля';
  @override
  String get novelAge => 'Узрост';
  @override
  String get novelBorn => 'Нараджэнне';
  @override
  String get novelHome => 'Жыве ў';
  @override
  String get novelWants => 'Хоча';
  @override
  String get novelFears => 'Баіцца';
  @override
  String get novelTies => 'Сувязі';
  @override
  String get novelPicture => 'Выява';
  @override
  String get novelIdea => 'Ідэя';
  @override
  String get novelDraft => 'Чарнавік';
  @override
  String get novelRevision => 'Рэдагаванне';
  @override
  String get novelDone => 'Гатова';
  @override
  String get novelProtagonist => 'Пратаганіст';
  @override
  String get novelAlly => 'Саюзнік';
  @override
  String get novelAntagonist => 'Антаганіст';
  @override
  String get novelSpeaks => 'Як гаворыць';
  @override
  String get novelChanges => 'Што змяняецца';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” патрабуе пад сабой налад, напрыклад label: Імя';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'невядомы від поля „$name”; віды: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'невядомая налада „$name”; поле мае: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: патрабуе спіс, напрыклад [a, b]';
  @override
  String get newWhiteboardHere => 'Новая дошка тут';
  @override
  String get newWhiteboardTitle => 'Новая дошка';
  @override
  String get newWhiteboardDefault => 'Мая дошка';
  @override
  String get whiteboardChangedSize => 'Памер зменены';
  @override
  String get whiteboardChangedText => 'Тэкст зменены';
  @override
  String get whiteboardChangedColor => 'Колер зменены';
  @override
  String get whiteboardChangedName => 'Перайменавана';
  @override
  String get whiteboardChangedFile => 'Іншы файл';
  @override
  String get whiteboardChangedPart => 'Іншая частка файла';
  @override
  String get whiteboardChangedAddress => 'Іншы адрас';
  @override
  String get whiteboardChangedBackground => 'Фон зменены';
  @override
  String get whiteboardChangedKind => 'Іншы від карткі';
  @override
  String get whiteboardChangedOther => 'Зменены іншыя звесткі';
  @override
  String get whiteboardChangedLabel => 'Подпіс зменены';
  @override
  String get whiteboardChangedCards => 'Паміж іншымі карткамі';
  @override
  String get whiteboardChangedEnds => 'Зменены бакі або канцы';
  @override
  String get whiteboardEmpty => 'Гэта дошка пустая.';
  @override
  String get whiteboardUnreadable => 'Не ўдалося прачытаць гэту дошку.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: тэкст зменены ў двух месцах. Захаваны абодва, побач.';
  @override
  String get whiteboardChangedOnDisk =>
      'Іншая праграма змяніла гэту дошку. Тая версія захавана ў гісторыі.';
  @override
  String get whiteboardSaveFailed =>
      'Не ўдалося захаваць дошку. Niman паспрабуе зноў.';
  @override
  String get whiteboardGone =>
      'Гэтай дошкі ўжо няма на дыску. Яе змест застаецца тут.';
  @override
  String get whiteboardSaveAgain => 'Захаваць зноў';
  @override
  String get whiteboardAddText => 'Дадаць тэкставую картку';
  @override
  String get whiteboardFit => 'Змясціць на экране';
  @override
  String get whiteboardCards => 'Карткі';
  @override
  String get whiteboardArrows => 'Стрэлкі';
  @override
  String get whiteboardTurnUndoNotice =>
      'Картка зноў стала тэкстам; заўвага застаецца ў бібліятэцы.';
  @override
  String get whiteboardIdTwice =>
      'Не зменена: іншая картка або стрэлка ў файле мае той самы id.';
  @override
  String get whiteboardOutsideGroups => 'Па-за групамі';
  @override
  String get whiteboardNoteMissing => 'Заўвага не знойдзена';
  @override
  String get whiteboardLookFor => 'Знайсці яе';
  @override
  String whiteboardInGroup(String group) => 'У групе: $group';
  @override
  String whiteboardArrowTo(String names) => 'Стрэлка да: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Стрэлка ад: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Стрэлка ў абодва бакі: $names';
  @override
  String whiteboardArrowLine(String names) => 'Лінія да: $names';
  @override
  String get whiteboardConnectCard => 'Злучыць з іншай карткай';
  @override
  String get whiteboardMoveToGroup => 'Перамясціць у іншую групу';
  @override
  String get whiteboardAddToGroup => 'Дадаць картку сюды';
  @override
  String get whiteboardAddHere => 'Дадаць у цэнтр экрана';
  @override
  String get whiteboardAddLibraryNote => 'Заўвага або файл з бібліятэкі';
  @override
  String get whiteboardAddSystemFile => 'Выява або файл';
  @override
  String get whiteboardAddFromLibrary => 'Дадаць заўвагу або файл';
  @override
  String get whiteboardFindFile => 'Пошук заўваг і файлаў';
  @override
  String get whiteboardAlreadyHere => 'Ужо на гэтай дошцы';
  @override
  String get whiteboardEditText => 'Рэдагаваць тэкст';
  @override
  String get whiteboardFileMissing => 'Файл не знойдзены';
  @override
  String get whiteboardKindText => 'Тэкст';
  @override
  String get whiteboardKindNote => 'Заўвага';
  @override
  String get whiteboardKindPicture => 'Выява';
  @override
  String get whiteboardKindBook => 'Кніга';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Комікс';
  @override
  String get whiteboardKindAudio => 'Аўдыя';
  @override
  String get whiteboardKindVideo => 'Відэа';
  @override
  String get whiteboardKindWhiteboard => 'Дошка';
  @override
  String get whiteboardKindFile => 'Файл';
  @override
  String get whiteboardKindPage => 'Вэб-старонка';
  @override
  String get whiteboardKindGroup => 'Група';
  @override
  String get whiteboardKindOther => 'Картка';
  @override
  String get whiteboardEmptyText => 'Пусты тэкст';
  @override
  String get whiteboardUnnamedGroup => 'Група без назвы';
  @override
  String get whiteboardOpenAddressTitle => 'Адкрыць у іншай праграме?';
  @override
  String get whiteboardOpenAddressBody =>
      'Гэты адрас не вэб-старонка. Яго адкрые іншая праграма:';
  @override
  String get whiteboardConnectPrompt =>
      'Дакраніцеся да карткі, да якой яна вядзе';
  @override
  String get whiteboardAddCard => 'Дадаць';
  @override
  String get whiteboardGroupName => 'Назва групы';
  @override
  String get whiteboardArrowLabel => 'Подпіс стрэлкі';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Стрэлка: «$from» → «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Вастрыё ў пачатку';
  @override
  String get whiteboardArrowHeadEnd => 'Вастрыё ў канцы';
  @override
  String get whiteboardConnect => 'Злучыць';
  @override
  String whiteboardConnectFrom(String name) => 'Ад: «$name»';
  @override
  String get whiteboardBringToFront => 'На пярэдні план';
  @override
  String get whiteboardSendToBack => 'На задні план';
  @override
  String get whiteboardTurnIntoNote => 'Ператварыць у заўвагу';
  @override
  String get whiteboardCopyCards => 'Капіяваць карткі';
  @override
  String get whiteboardPaste => 'Уставіць';
  @override
  String get whiteboardColorCyan => 'Блакітны';
  @override
  String get whiteboardChooseText => 'Выбраць тэкст';
  @override
  String whiteboardTextsTwice(int count) => 'Тэксты, захаваныя двойчы: $count';
  @override
  String whiteboardChosen(int count) => 'Выбрана: $count';
  @override
  String get whiteboardFirstText => 'Першы тэкст';
  @override
  String get whiteboardSecondText => 'Другі тэкст';
  @override
  String get whiteboardMergedAlready => 'Ужо аб’яднана';
  @override
  String get whiteboardFromElsewhere => 'З іншага месца';
  @override
  String get whiteboardExportPdf => 'Экспартаваць як PDF';
  @override
  String get whiteboardZoomTo100 => 'Маштаб 100%';
  @override
  String get whiteboardNameNewNote => 'Назва заўвагі';
  @override
  String get whiteboardWebAddress => 'Адрас старонкі';
  @override
  String get whiteboardSelectionLabel => 'Што вылучана';
  @override
  String get kanbanColumnTodo => 'Трэба зрабіць';
  @override
  String get kanbanColumnDoing => 'У працы';
  @override
  String get kanbanColumnDone => 'Гатова';
  @override
  String get showKanbanTooltip => 'Паказаць дошку';
  @override
  String get kanbanAddCard => 'Дадаць картку';
  @override
  String get kanbanAddColumn => 'Дадаць слупок';
  @override
  String get kanbanCardHint => 'Назва карткі';
  @override
  String get kanbanColumnHint => 'Назва слупка';
  @override
  String get kanbanCardActions => 'Дзеянні карткі';
  @override
  String get kanbanColumnActions => 'Дзеянні слупка';
  @override
  String get kanbanDeleteColumn => 'Выдаліць слупок';
  @override
  String get kanbanMoveLeft => 'Перамясціць улева';
  @override
  String get kanbanMoveRight => 'Перамясціць управа';
  @override
  String get kanbanMoveUp => 'Перамясціць уверх';
  @override
  String get kanbanMoveDown => 'Перамясціць уніз';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Картка $position з $total, слупок $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Перамешчана ў $column, пазіцыя $position з $total';
  @override
  String get kanbanMoveTo => 'Перамясціць у…';
  @override
  String get kanbanLongPressHint =>
      'Націсніце і ўтрымлівайце картку, каб перамясціць яе';
  @override
  String get kanbanEmptyColumn => 'У гэтым слупку няма картак';
  @override
  String get kanbanEditCard => 'Змяніць картку';
  @override
  String get kanbanSetLimit => 'Задаць ліміт картак…';
  @override
  String get kanbanClearLimit => 'Прыбраць ліміт';
  @override
  String get kanbanLimitHint => 'Найбольшая колькасць картак у слупку';
  @override
  String get kanbanCollapseColumn => 'Згарнуць слупок';
  @override
  String get kanbanExpandColumn => 'Разгарнуць слупок';
  @override
  String get kanbanUnsorted => 'Без слупка';
  @override
  String get kanbanQueryNoColumns =>
      'Дадайце ў frontmatter спіс columns:, каб задаць слупкі дошкі.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Пакуль ніводная нататка не мае тэга #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Адкрыць $path';
  @override
  String get tasksForNoteTitle => 'Заданні для гэтай нататкі';
  @override
  String get tasksForNoteEmpty =>
      'Ніводнае заданне не спасылаецца на гэту нататку';
  @override
  String get tasksForNoteNew => 'Новае заданне';
  @override
  String get tasksForNoteNewHere => 'Новае заданне для гэтай нататкі';
  @override
  String get moveToTasks => 'Перанесці ў заданні';
  @override
  String get moveToTasksConfirm => 'Перанесці';
  @override
  String get movedToTasksOne => 'Перанесена ў заданні';
  @override
  String movedToTasks(int n) => 'Перанесена ў заданні: $n';
  @override
  String get moveToTasksHasSubItems =>
      'Ёсць укладзеныя пункты — спачатку перанясіце іх';
  @override
  String get moveToTasksNeedsItem => 'Паставіце курсор на пункт са сцяжком';
  @override
  String get moveToTasksSubtitle =>
      'Зрабіць з пунктаў са сцяжком заданні і прыбраць іх з нататкі';
  @override
  String get todoBlockTitle => 'Задачы';
  @override
  String get todoBlockLinkedHere => 'звязаныя з гэтай нататкай';
  @override
  String todoBlockLinkedTo(String note) => 'звязаныя з $note';
  @override
  String todoBlockProject(String name) => 'праект $name';
  @override
  String todoBlockContext(String name) => 'кантэкст $name';
  @override
  String todoBlockTag(String name) => 'тэг $name';
  @override
  String viewNot(String what) => 'не $what';
  @override
  String viewWith(String what) => 'з полем «$what»';
  @override
  String viewWithout(String what) => 'без поля «$what»';
  @override
  String get todoBlockDueOverdue => 'пратэрмінаваныя';
  @override
  String get todoBlockDueToday => 'тэрмін сёння';
  @override
  String todoBlockDueWithin(int days) => 'тэрмін у бліжэйшыя $days дн.';
  @override
  String todoBlockDueOn(String date) => 'тэрмін $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'тэрмін з $from па $to';
  @override
  String todoBlockPriority(String range) => 'прыярытэт $range';
  @override
  String get todoBlockDoneOnly => 'выкананыя';
  @override
  String get todoBlockOpenAndDone => 'адкрытыя і выкананыя';
  @override
  String get todoBlockSortPriority => 'па прыярытэце';
  @override
  String get todoBlockSortFile => 'у парадку файла';
  @override
  String todoBlockUnknownKey(String key) => 'Невядомы ключ $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Невядомы ключ $key — магчыма, $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Не ўдалося прачытаць “$value” для $key. Чакаецца: $expected';
  @override
  String todoBlockMissingValue(String key) => 'Для $key патрэбна значэнне';
  @override
  String get todoBlockNoColon => 'Чакаецца “ключ: значэнне”';
  @override
  String todoBlockRepeatedKey(String key) => '$key паказаны двойчы';
  @override
  String todoBlockLine(int n) => 'Радок $n блока';
  @override
  String todoBlockNoNote(String name) => 'Ніводная нататка не адпавядае $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Некалькі нататак адпавядаюць $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1
      ? 'кожны дзень'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожныя $n дні'
      : 'кожныя $n дзён';
  @override
  String recurWeeks(int n) => n == 1
      ? 'кожны тыдзень'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожныя $n тыдні'
      : 'кожныя $n тыдняў';
  @override
  String recurMonths(int n) => n == 1
      ? 'кожны месяц'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожныя $n месяцы'
      : 'кожныя $n месяцаў';
  @override
  String recurYears(int n) => n == 1
      ? 'кожны год'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожныя $n гады'
      : 'кожныя $n гадоў';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'кожны працоўны дзень'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожныя $n працоўныя дні'
      : 'кожныя $n працоўных дзён';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 5, 6, 7}.contains(weekday)
        ? const ['1-я', '2-я', '3-я', '4-я', 'апошняя']
        : const ['1-ы', '2-і', '3-і', '4-ы', 'апошні'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, ад тэрміну';
  @override
  String get todoRepeat => 'Паўтор';
  @override
  String get todoRepeatNever => 'Ніколі';
  @override
  String get todoRepeatCustom => 'Іншае…';
  @override
  String get recurEvery => 'Кожныя';
  @override
  String get recurUnitDays => 'Дні';
  @override
  String get recurUnitWeeks => 'Тыдні';
  @override
  String get recurUnitMonths => 'Месяцы';
  @override
  String get recurUnitYears => 'Гады';
  @override
  String get recurFromDueDate => 'Ад тэрміну';
  @override
  String get recurFromCompletion => 'Ад выканання';

  @override
  String get settingsSectionDictionaries => 'Слоўнікі';

  @override
  String get dictionariesIntro =>
      'Значэнні шукаюцца ў слоўніках, якія захоўваюцца на гэтай прыладзе, па '
      'адным на мову. Пошук ніколі не выходзіць у сетку.';

  @override
  String get dictionariesInstalled => 'Усталяваныя';

  @override
  String get dictionariesDownload => 'Спампаваць слоўнік';

  @override
  String get dictionariesSearchHint => 'Пошук мовы';

  @override
  String get dictionariesNoneInstalled =>
      'Ніводнага слоўніка яшчэ не ўсталявана.';

  @override
  String get dictionariesUnavailable =>
      'Слоўнікаў для спампоўвання пакуль няма.';

  @override
  String get dictionariesNoMatch => 'Ніводная мова не адпавядае пошуку.';

  @override
  String get dictionariesAllInstalled => 'Усе даступныя слоўнікі ўсталяваны.';

  @override
  String dictionaryDefinitions(String language) => 'Вызначэнні: $language';

  @override
  String dictionaryServes(String languages) => 'Для: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Выдаліць слоўнік $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Вызваліць $size. Яго можна спампаваць зноў.';

  @override
  String get dictionaryUnpacking => 'Распакоўка…';

  @override
  String dictionaryIndexing(int percent) => 'Стварэнне індэкса… $percent%';

  @override
  String dictionaryUnusable(String reason) =>
      'Немагчыма выкарыстоўваць: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Не ўдалося выдаліць слоўнік $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Мова PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF не паказвае, на якой мове ён, таму выкарыстоўваецца першая мова '
      'праверкі правапісу бібліятэкі, пакуль вы не зменіце яе ў панэлі '
      'значэнняў. Выбар запамінаецца для гэтага файла.';

  @override
  String get dictionaryNotice =>
      'Слоўнікі знаходзяцца ў тэчцы даных праграмы, а не ў бібліятэцы: яны '
      "не сінхранізуюцца і не з'яўляюцца нататкамі. Індэкс слоўніка "
      'адбудоўваецца сам, калі яго выдаліць.';

  @override
  String get dictionaryLicense =>
      'Тэксты з Wiktionary, CC BY-SA 4.0 і GFDL, атрыманыя з дапамогай '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Не ўдалося стварыць індэкс: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Значэнне';

  @override
  String get lookUpSelectWord => 'Вылучыце слова, каб знайсці яго значэнне';

  @override
  String get lookUpCopy => 'Скапіяваць азначэнне';

  @override
  String get lookUpAnnotate => 'Анатаваць азначэннем';

  @override
  String get lookUpLanguageTitle => 'Шукаць у';

  @override
  String get lookUpBack => 'Назад да папярэдняга пошуку';

  @override
  String lookUpFromForm(String form) => 'З формы «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'З формы «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags ад «$lemma»';

  @override
  String lookUpFormOfPlain(String lemma) => 'Форма слова «$lemma»';

  @override
  String get lookUpForms => 'Формы';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Таксама пішацца «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Азначэнне па-англійску';

  @override
  String get lookUpDidYouMean => 'Магчыма, вы мелі на ўвазе';

  @override
  String get lookUpNearby => 'Блізкія словы';

  @override
  String lookUpNoDefinition(String language) => '$language · няма азначэння';

  @override
  String lookUpNotFound(String language) =>
      'Слоўнік: $language — няма артыкула для гэтага, як і формы, ад якой яго '
      'можна вывесці.';

  @override
  String lookUpNoPack(String language) =>
      'На гэтай прыладзе няма слоўніка: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Спампаваць: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'або змяніць мову';

  @override
  String lookUpNoPackOffered(String language) =>
      'Слоўнік: $language — пакуль недаступны для спампоўвання.';

  @override
  String lookUpUnavailable(String language) =>
      'Слоўнік: $language — немагчыма выкарыстоўваць.';

  @override
  String get lookUpOpenSettings => 'Адкрыць слоўнікі ў наладах';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'назоўнік',
    'name': 'уласнае імя',
    'verb': 'дзеяслоў',
    'adj': 'прыметнік',
    'adv': 'прыслоўе',
    'pron': 'займеннік',
    'det': 'дэтэрмінатыў',
    'prep': 'прыназоўнік',
    'postp': 'паслялог',
    'conj': 'злучнік',
    'intj': 'выклічнік',
    'num': 'лічэбнік',
    'article': 'артыкль',
    'particle': 'часціца',
    'prefix': 'прыстаўка',
    'suffix': 'суфікс',
    'phrase': 'фраза',
    'proverb': 'прыказка',
    'abbrev': 'абрэвіятура',
    'contraction': 'сцягнутая форма',
    'masculine': 'мужчынскі род',
    'feminine': 'жаночы род',
    'neuter': 'ніякі род',
    'common': 'агульны род',
    'singular': 'адзіночны лік',
    'plural': 'множны лік',
    'dual': 'двойны лік',
    'first-person': 'першая асоба',
    'second-person': 'другая асоба',
    'third-person': 'трэцяя асоба',
    'present': 'цяперашні час',
    'past': 'прошлы час',
    'future': 'будучы час',
    'imperfect': 'імперфект',
    'preterite': 'прэтэрыт',
    'participle': 'дзеепрыметнік',
    'infinitive': 'інфінітыў',
    'gerund': 'герундый',
    'indicative': 'абвесны лад',
    'subjunctive': "кан'юнктыў",
    'conditional': 'умоўны лад',
    'imperative': 'загадны лад',
    'comparative': 'вышэйшая ступень',
    'superlative': 'найвышэйшая ступень',
    'diminutive': 'памяншальная форма',
    'nominative': 'назоўны склон',
    'accusative': 'вінавальны склон',
    'genitive': 'родны склон',
    'dative': 'давальны склон',
    'definite': 'азначаны',
    'indefinite': 'неазначаны',
    'active': 'незалежны залог',
    'passive': 'залежны залог',
    'alternative': 'варыянтная форма',
  };

  @override
  String get shortcutReaderSection => 'Чытанне кніг і PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Новая блок-схема';
  @override
  String get diagramBuilderTitleSequence => 'Новая дыяграма паслядоўнасці';
  @override
  String get diagramBuilderTitlePie => 'Новая кругавая дыяграма';
  @override
  String get diagramBuilderTitleMindMap => 'Новая карта думак';
  @override
  String get diagramBuilderEditTitleMindMap => 'Рэдагаванне карты думак';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Карта думак. Тэм: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Дадаць тэму пад гэтай';
  @override
  String get diagramBuilderAddTopicBeside => 'Дадаць тэму побач з гэтай';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Выдаліць гэту тэму?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Разам з ёй выдаляюцца і тэмы пад ёй: $count.';
  @override
  String get diagramBuilderShapePlain => 'Без контуру';
  @override
  String get diagramBuilderShapeCloud => 'Воблака';
  @override
  String get diagramBuilderShapeBang => 'Успышка';
  @override
  String get diagramBuilderTitleGantt => 'Новая дыяграма Ганта';
  @override
  String get diagramBuilderEditTitleGantt => 'Рэдагаванне дыяграмы Ганта';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Дыяграма Ганта. Задач: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Дадайце задачу, каб убачыць дыяграму.';
  @override
  String get diagramBuilderAddTask => 'Задача';
  @override
  String get diagramBuilderAddTaskAfter => 'Дадаць задачу пасля гэтай';
  @override
  String get diagramBuilderTaskStarts => 'Пачатак';
  @override
  String get diagramBuilderTaskEnds => 'Канец';
  @override
  String get diagramBuilderTaskPrevious => 'Калі скончыцца папярэдняя';
  @override
  String get diagramBuilderTaskOnDate => 'У пэўную дату';
  @override
  String diagramBuilderTaskUntil(String name) => 'Да пачатку: $name';
  @override
  String get diagramBuilderTaskLasts => 'Працягласць';
  @override
  String get diagramBuilderTaskHours => 'Гадзіны';
  @override
  String get diagramBuilderTaskMinutes => 'Хвіліны';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Пішыце ў фармаце $format';
  @override
  String get diagramBuilderTaskProgress => 'Ход';
  @override
  String get diagramBuilderTaskPlanned => 'Запланавана';
  @override
  String get diagramBuilderTaskActive => 'Выконваецца';
  @override
  String get diagramBuilderTaskDone => 'Зроблена';
  @override
  String get diagramBuilderTaskCritical => 'Крытычная';
  @override
  String get diagramBuilderTaskMilestone => 'Вяха';
  @override
  String get diagramBuilderDaysOff => 'Непрацоўныя дні';
  @override
  String get diagramBuilderDayOff => 'Дата';
  @override
  String get diagramBuilderAxisFormat => 'Даты на восі';
  @override
  String get diagramBuilderTitleTimeline => 'Новая храналогія';
  @override
  String get diagramBuilderEditTitleTimeline => 'Рэдагаванне храналогіі';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Храналогія. Перыядаў: $periods. Падзей: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Дадайце перыяд, каб убачыць храналогію.';
  @override
  String get diagramBuilderAddPeriod => 'Перыяд';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Выдаліць гэты перыяд?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Разам з ім выдаляюцца і яго падзеі: $count.';
  @override
  String get diagramBuilderTitleState => 'Новая дыяграма станаў';
  @override
  String get diagramBuilderEditTitleState => 'Рэдагаванне дыяграмы станаў';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Дыяграма станаў. Станаў: $states. Стрэлак: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Дадайце стан, каб убачыць дыяграму.';
  @override
  String diagramBuilderStatesTab(int count) => 'Станы $count';
  @override
  String get diagramBuilderAddState => 'Стан';
  @override
  String get diagramBuilderAddStateAfter => 'Дадаць стан пасля гэтага';
  @override
  String get diagramBuilderAddStateBeside => 'Дадаць стан побач з гэтым';
  @override
  String get diagramBuilderShapeStart => 'Пачатак';
  @override
  String get diagramBuilderShapeEnd => 'Канец';
  @override
  String get diagramBuilderShapeFork => 'Разгалінаванне або зліццё';
  @override
  String get diagramBuilderNoStates => 'Станаў пакуль няма. Дадайце ніжэй.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Стрэлак пакуль няма. Злучыце два станы кнопкай Стрэлка.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Выдаліць гэты стан?';
  @override
  String diagramBuilderGroupStates(int count) => 'Станаў у ёй: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Груп пакуль няма. Група — гэта стан, які змяшчае іншыя.';
  @override
  String diagramBuilderNoteOn(String name) => 'Нататка да: $name';
  @override
  String get diagramBuilderClose => 'Закрыць';
  @override
  String get diagramBuilderInsert => 'Уставіць';
  @override
  String get diagramBuilderDiscardTitle => 'Адкінуць гэту дыяграму?';
  @override
  String get diagramBuilderDiscardBody =>
      'Тое, што вы тут стварылі, яшчэ не ў заўвазе.';
  @override
  String get diagramBuilderDiscard => 'Адкінуць';
  @override
  String get diagramBuilderKeepEditing => 'Працягнуць рэдагаванне';
  @override
  String get diagramBuilderPreviewCaption =>
      'Намалявана Niman, так, як будзе выглядаць у заўвазе';
  @override
  String get diagramBuilderMermaidText => 'Тэкст Mermaid';
  @override
  String get diagramBuilderFit => 'Умясціць у акно';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Блок-схема. Крокі: $steps. Стрэлкі: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Дыяграма паслядоўнасці. Удзельнікі: $participants. Паведамленні і '
      'заўвагі: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Кругавая дыяграма. Долі: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Дадайце крок, каб убачыць блок-схему.';
  @override
  String get diagramBuilderEmptySequence =>
      'Дадайце ўдзельніка, каб убачыць дыяграму.';
  @override
  String get diagramBuilderEmptyPie =>
      'Дадайце долю са значэннем больш за нуль, каб убачыць дыяграму.';
  @override
  String get diagramBuilderCannotDraw => 'Гэта пакуль нельга намаляваць.';
  @override
  String get diagramBuilderMore => 'Іншыя дзеянні';
  @override
  String get diagramBuilderDragHandle => 'Перацягніце, каб змяніць парадак';
  @override
  String get diagramBuilderLabel => 'Подпіс';
  @override
  String get diagramBuilderText => 'Тэкст';
  @override
  String get diagramBuilderFrom => 'Адкуль';
  @override
  String get diagramBuilderTo => 'Куды';
  @override
  String get diagramBuilderTitle => 'Загаловак';
  @override
  String get diagramBuilderShowValues => 'Паказваць значэнні';
  @override
  String get diagramBuilderSlices => 'Долі';
  @override
  String diagramBuilderTotal(String total) => 'Усяго: $total';
  @override
  String get diagramBuilderAddSlice => 'Доля';
  @override
  String get diagramBuilderValue => 'Значэнне';
  @override
  String get diagramBuilderValueDown => 'Паменшыць значэнне';
  @override
  String get diagramBuilderValueUp => 'Павялічыць значэнне';
  @override
  String get diagramBuilderValueInvalid => 'Увядзіце лік больш за нуль';
  @override
  String get diagramBuilderDirection => 'Кірунак';
  @override
  String get diagramBuilderDirectionDown => 'Уніз';
  @override
  String get diagramBuilderDirectionRight => 'Управа';
  @override
  String get diagramBuilderDirectionUp => 'Уверх';
  @override
  String get diagramBuilderDirectionLeft => 'Улева';
  @override
  String diagramBuilderStepsTab(int count) => 'Крокі $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Стрэлкі $count';
  @override
  String get diagramBuilderAddStep => 'Крок';
  @override
  String get diagramBuilderAddChoice => 'Выбар';
  @override
  String get diagramBuilderAddArrow => 'Стрэлка';
  @override
  String get diagramBuilderShape => 'Форма';
  @override
  String get diagramBuilderShapeBox => 'Прамавугольнік';
  @override
  String get diagramBuilderShapeRounded => 'Закруглены прамавугольнік';
  @override
  String get diagramBuilderShapePill => 'Таблетка';
  @override
  String get diagramBuilderShapeChoice => 'Выбар';
  @override
  String get diagramBuilderShapeCircle => 'Круг';
  @override
  String get diagramBuilderNoSteps =>
      'Крокаў пакуль няма. Дадайце першы ніжэй.';
  @override
  String get diagramBuilderNoArrows =>
      'Стрэлак пакуль няма. Злучыце два крокі кнопкай Стрэлка.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Выдаліць гэты крок?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Разам з ім выдаляюцца і стрэлкі, звязаныя з ім: $arrows.';
  @override
  String get diagramBuilderEdit => 'Змяніць';
  @override
  String get diagramBuilderNewArrow => 'Новая стрэлка';
  @override
  String get diagramBuilderEditArrow => 'Змяніць стрэлку';
  @override
  String get diagramBuilderSwap => 'Памяняць месцамі пачатак і канец';
  @override
  String get diagramBuilderLine => 'Лінія';
  @override
  String get diagramBuilderLineSolid => 'Суцэльная';
  @override
  String get diagramBuilderLineDotted => 'Пункцірная';
  @override
  String get diagramBuilderLineThick => 'Тоўстая';
  @override
  String get diagramBuilderLineHidden => 'Схаваная';
  @override
  String get diagramBuilderEnds => 'Канцы';
  @override
  String get diagramBuilderEndsArrow => 'Стрэлка';
  @override
  String get diagramBuilderEndsBoth => 'У абодва бакі';
  @override
  String get diagramBuilderEndsNone => 'Няма';
  @override
  String get diagramBuilderEndsCircle => 'Круг';
  @override
  String get diagramBuilderEndsCross => 'Крыж';
  @override
  String get diagramBuilderArrowAdd => 'Дадаць стрэлку';
  @override
  String get diagramBuilderArrowSave => 'Захаваць';
  @override
  String get diagramBuilderAddAfter => 'Дадаць крок пасля гэтага';
  @override
  String get diagramBuilderAddBeside => 'Дадаць крок побач з гэтым';

  @override
  String get diagramBuilderDrawingTab => 'Малюнак';

  @override
  String get diagramBuilderListTab => 'Спіс';

  @override
  String get diagramBuilderDragToConnect => 'Перацягніце, каб злучыць';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Дадаць удзельніка пасля гэтага';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Падвойны круг';
  @override
  String get diagramBuilderShapeSubroutine => 'Падпрацэс';
  @override
  String get diagramBuilderShapeDatabase => 'База даных';
  @override
  String get diagramBuilderShapeHexagon => 'Шасцівугольнік';
  @override
  String get diagramBuilderShapeFlag => 'Сцяжок';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Паралелаграм з нахілам управа';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Паралелаграм з нахілам улева';
  @override
  String get diagramBuilderShapeTrapezoid => 'Трапецыя';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Перавернутая трапецыя';
  @override
  String get diagramBuilderColour => 'Колер';
  @override
  String get diagramBuilderColourNone => 'Няма';
  @override
  String get diagramBuilderColourGrey => 'Шэры';
  @override
  String get diagramBuilderColourRed => 'Чырвоны';
  @override
  String get diagramBuilderColourOrange => 'Аранжавы';
  @override
  String get diagramBuilderColourYellow => 'Жоўты';
  @override
  String get diagramBuilderColourGreen => 'Зялёны';
  @override
  String get diagramBuilderColourTeal => 'Бірузовы';
  @override
  String get diagramBuilderColourBlue => 'Сіні';
  @override
  String get diagramBuilderColourPurple => 'Фіялетавы';
  @override
  String get diagramBuilderColourOther => 'Іншы…';
  @override
  String get diagramBuilderColourCustom => 'Уласны';
  @override
  String diagramBuilderColourClass(String name) => 'Клас: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Групы $count';
  @override
  String get diagramBuilderGroup => 'Група';
  @override
  String get diagramBuilderGroupNone => 'Без групы';
  @override
  String get diagramBuilderGroupNew => 'Новая група';
  @override
  String diagramBuilderGroupSteps(int count) => 'Крокаў у ёй: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Груп пакуль няма. Група — гэта рамка з загалоўкам вакол некалькіх '
      'крокаў.';
  @override
  String get diagramBuilderDirectionAsChart => 'Як у дыяграмы';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Прыбраць гэту групу?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Яе змест застанецца. Стрэлкі, звязаныя з групай, таксама выдаляюцца: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Выдаліць некаторыя стрэлкі?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Стрэлка не можа весці да пустой групы або злучаць групу з тым, што ў '
      'ёй. Стрэлак да выдалення: $arrows.';
  @override
  String get diagramBuilderKept => 'Пакінута як напісана';
  @override
  String diagramBuilderKeptAfter(String name) => 'Пасля: $name';
  @override
  String get diagramBuilderKeptAtStart => 'У пачатку';
  @override
  String get diagramBuilderBlock => 'Блок';
  @override
  String get diagramBuilderBlockAlt => 'Варыянты';
  @override
  String get diagramBuilderBlockOpt => 'Неабавязкова';
  @override
  String get diagramBuilderBlockLoop => 'Цыкл';
  @override
  String get diagramBuilderBlockPar => 'Паралельна';
  @override
  String get diagramBuilderBlockCritical => 'Крытычны';
  @override
  String get diagramBuilderBlockBreak => 'Перапыненне';
  @override
  String get diagramBuilderBlockRect => 'Каляровы фон';
  @override
  String get diagramBuilderBlockSection => 'Раздзел';
  @override
  String get diagramBuilderBlockAddSection => 'Дадаць раздзел';
  @override
  String diagramBuilderBlockEnd(String block) => 'Канец блока: $block';
  @override
  String get diagramBuilderBlockWrap => 'Змясціць у блок';
  @override
  String get diagramBuilderActivationStart => 'Становіцца актыўным';
  @override
  String get diagramBuilderActivationEnd => 'Больш не актыўны';
  @override
  String get diagramBuilderActivity => 'Актыўнасць';
  @override
  String get diagramBuilderActivityNone => 'Без змен';
  @override
  String get diagramBuilderActivityReceiver =>
      'Атрымальнік становіцца актыўным';
  @override
  String get diagramBuilderActivitySender => 'Адпраўнік больш не актыўны';
  @override
  String get diagramBuilderActivityStray =>
      'Тут ён не быў актыўным, таму іншыя праграмы з Mermaid не прымаюць гэту '
      'дыяграму.';
  @override
  String get diagramBuilderNumbering => 'Нумары паведамленняў';
  @override
  String get diagramBuilderNumberingOn => 'Паказваць адсюль';
  @override
  String get diagramBuilderNumberingOff => 'Схаваць адсюль';
  @override
  String get diagramBuilderNumberingStart => 'Першы нумар';
  @override
  String get diagramBuilderNumberingStep => 'Крок нумарацыі';
  @override
  String get diagramBuilderBox => 'Рамка';
  @override
  String get diagramBuilderBoxNone => 'Без рамкі';
  @override
  String get diagramBuilderBoxNew => 'Новая рамка';
  @override
  String get diagramBuilderParticipants => 'Хто ўдзельнічае';
  @override
  String get diagramBuilderParticipant => 'Удзельнік';
  @override
  String get diagramBuilderActor => 'Акцёр';
  @override
  String get diagramBuilderName => 'Назва';
  @override
  String get diagramBuilderMoveLeft => 'Пасунуць улева';
  @override
  String get diagramBuilderMoveRight => 'Пасунуць управа';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Прыбраць гэтага ўдзельніка?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Разам з ім прыбіраюцца паведамленні і заўвагі, дзе ён названы: $count.';
  @override
  String get diagramBuilderRemove => 'Прыбраць';
  @override
  String get diagramBuilderMessages => 'Паведамленні па чарзе';
  @override
  String get diagramBuilderNoMessages => 'Паведамленняў пакуль няма.';
  @override
  String get diagramBuilderAddMessage => 'Паведамленне';
  @override
  String get diagramBuilderAddNote => 'Заўвага';
  @override
  String get diagramBuilderReply => 'Адказ';
  @override
  String get diagramBuilderMessageKind => 'Стыль стрэлкі';
  @override
  String get diagramBuilderMsgRequest => 'Запыт';
  @override
  String get diagramBuilderMsgLine => 'Лінія';
  @override
  String get diagramBuilderMsgDashedLine => 'Пункірная лінія';
  @override
  String get diagramBuilderMsgCross => 'Крыж';
  @override
  String get diagramBuilderMsgDashedCross => 'Пункірны крыж';
  @override
  String get diagramBuilderMsgAsync => 'Асінхроннае';
  @override
  String get diagramBuilderMsgDashedAsync => 'Пункірнае асінхроннае';
  @override
  String get diagramBuilderNotePlacement => 'Дзе';
  @override
  String get diagramBuilderNoteLeft => 'Злева ад';
  @override
  String get diagramBuilderNoteRight => 'Справа ад';
  @override
  String get diagramBuilderNoteOver => 'Над';
  @override
  String get diagramBuilderNoteAcross => 'Да';
  @override
  String get diagramBuilderNoteAcrossNone => 'Толькі адзін';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Рэдагаванне блок-схемы';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Рэдагаванне дыяграмы паслядоўнасці';
  @override
  String get diagramBuilderEditTitlePie => 'Рэдагаванне кругавой дыяграмы';
  @override
  String get diagramBuilderSave => 'Захаваць';
  @override
  String get diagramEdit => 'Рэдагаваць дыяграму';
  @override
  String get diagramEditAsText => 'Рэдагаваць як тэкст';
  @override
  String get diagramSaveImage => 'Захаваць як выяву';
  @override
  String get diagramRefusedTitle => 'Гэту дыяграму нельга рэдагаваць тут';
  @override
  String diagramRefusedLine(int line, String reason) => 'Радок $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'У гэтай дыяграме занадта шмат радкоў, каб зручна рэдагаваць яе тут. '
      'Рэдагуйце яе як тэкст.';
  @override
  String get diagramRefusedNested =>
      'Гэтая дыяграма знаходзіцца ўнутры цытаты або спісу, куды рэдактар не '
      'мае доступу. Рэдагуйце яе як тэкст.';
  @override
  String get diagramChangedTitle => 'Дыяграма змянілася';
  @override
  String get diagramChangedBody =>
      'Дыяграма ў заўвазе не тая, якую вы адкрылі: яе змянілі за гэты час. Пры '
      'захаванні гэтая змена будзе перазапісана.';
  @override
  String get diagramChangedAddBelow => 'Дадаць ніжэй як новую дыяграму';
  @override
  String get diagramIssueComment =>
      'Ёсць каментарый (радок, які пачынаецца з %%).';
  @override
  String get diagramIssueDirective => 'Ёсць дырэктыва %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Ёсць блок front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Ёсць радок стылю, які рэдактар не можа суаднесці з тым, што ён '
      'афармляе (class або linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Ёсць subgraph, які рэдактар не можа захаваць: з ужо занятай назвай, '
      'пусты са стрэлкай да яго, або накірунак па-за subgraph.';
  @override
  String get diagramIssueBlock =>
      'Ёсць else, and, option або end, якія не адпавядаюць свайму блоку.';
  @override
  String get diagramIssueGroup =>
      'Ёсць box, які пусты або змяшчае не толькі ўдзельнікаў, размешчаных '
      'побач.';
  @override
  String get diagramIssueLifeline =>
      'Удзельнік ствараецца або знішчаецца па ходзе дыяграмы (create або '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Ёсць тэкст спецыяльных магчымасцей, якога рэдактар не захоўвае.';
  @override
  String get diagramIssueEdge =>
      'Стрэлка запісана ў стылі, якога рэдактар не прапаноўвае.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Нешта вызначана двойчы, двума рознымі спосабамі.';
  @override
  String get diagramIssueMessageArrow =>
      'Паведамленне выкарыстоўвае стрэлку, якой рэдактар не прапаноўвае.';
  @override
  String get diagramIssueNotePlacement =>
      'Заўвага размешчана на ўдзельніках спосабам, якога рэдактар не '
      'прапаноўвае.';
  @override
  String get diagramIssueIdentifier => 'Ідэнтыфікатар нельга захаваць як ёсць.';
  @override
  String get diagramIssueValue => 'Доля мае значэнне, якое не большае за нуль.';
  @override
  String get diagramIssueUnknownStatement =>
      'Рэдактар не ведае гэтай інструкцыі.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid не можа прачытаць гэты радок.';
  @override
  String get diagramIssueWrongKind =>
      'Для гэтага віду дыяграм у рэдактары няма формы.';
  @override
  String get diagramIssueNotEquivalent =>
      'Рэдактар не здолеў запісаць гэтую дыяграму назад дакладна такой, якой '
      'яна намалявана.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Патрэбны курсор у кругавой дыяграме, блок-схеме або дыяграме '
      'паслядоўнасці';
  @override
  String get commandNeedReadsAloud =>
      'Патрэбна прылада, якая можа чытаць услых';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Старонка $page з $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Старонкі $first–$last з $pages · $percent %';
  @override
  String get comicLookTitle => 'Выгляд коміксаў';
  @override
  String get comicMoreTooltip => 'Яшчэ для гэтага коміксу';
  @override
  String get comicProgressHint =>
      'Дакраніцеся або правядзіце, каб перайсці да старонкі';
  @override
  String get comicAppliesTo => 'Ужываецца да';
  @override
  String get comicScopeThis => 'Гэты комікс';
  @override
  String get comicScopeLibrary => 'Усе коміксы гэтай бібліятэкі';
  @override
  String get comicScopeDevice => 'Усе коміксы, адкрытыя звонку';
  @override
  String comicScopeThisHint(String name) =>
      '$name: гэты выбар дзейнічае толькі тут.';
  @override
  String get comicScopeLibraryHint =>
      'Пачатковая кропка кожнага коміксу гэтай бібліятэкі.';
  @override
  String get comicScopeDeviceHint =>
      'Пачатковая кропка кожнага коміксу, адкрытага па-за бібліятэкай, на '
      'гэтай прыладзе.';
  @override
  String get comicModeTitle => 'Чытанне';
  @override
  String get comicModePages => 'Па адной старонцы';
  @override
  String get comicModeStream => 'Бесперапынная стужка';
  @override
  String get comicWidthTitle => 'Шырыня старонак';
  @override
  String get comicWidthAutomatic => 'Аўтаматычна';
  @override
  String get comicWidthCustom => 'Свая';
  @override
  String get comicWidthWindow => 'Усё акно';
  @override
  String get comicWidthHint => 'На вузейшым экране старонкі запаўняюць яго.';
  @override
  String get comicAxisTitle => 'Старонкі гартаюцца';
  @override
  String get comicAxisHorizontal => 'Гарызантальна';
  @override
  String get comicAxisVertical => 'Вертыкальна';
  @override
  String get comicDirectionTitle => 'Кірунак';
  @override
  String get comicDirectionLtr => 'Злева направа';
  @override
  String get comicDirectionRtl => 'Справа налева';
  @override
  String get comicSpreadsTitle => 'Развароты';
  @override
  String get comicSpreadsNever => 'Ніколі';
  @override
  String get comicSpreadsWide => 'На шырокім экране';
  @override
  String get comicSpreadsAlways => 'Заўсёды';
  @override
  String get comicCoverAloneTitle => 'Вокладка асобна';
  @override
  String get comicCoverAloneHint =>
      'Зрушвае пары на адну старонку, калі развароты не супадаюць.';
  @override
  String get comicRecognisedManga => 'Распазнана як манга паводле ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Распазнана як вэбтун';
  @override
  String get comicRecognisedStrips => 'Яго старонкі — доўгія палосы';
  @override
  String get comicUseLibraryLook => 'Выкарыстоўваць выгляд бібліятэкі';
  @override
  String get comicUseDeviceLook =>
      'Выкарыстоўваць выгляд коміксаў, адкрытых звонку';
  @override
  String get comicLookSubtitle => 'Старонкі або стужка, кірунак, тэма';
  @override
  String comicPageLabel(int page) => 'Старонка $page';
  @override
  String get comicCopyAreaLink => 'Скапіраваць спасылку на гэтую вобласць';
  @override
  String get annotationPictureHint =>
      'Малюнак трапляе ў нататку, захаваны ў папцы '
      'ўкладанняў, са спасылкай назад сюды.';
  @override
  String get annotationPictureFailed =>
      'Для гэтай анатацыі не ўдалося стварыць малюнак.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Каталогі';
  @override
  String get shelfYourLibrary => 'ваша бібліятэка';
  @override
  String get featureOffCatalogs => 'Выключана: толькі ўласныя кнігі бібліятэкі';
  @override
  String get shelfAddCatalog => 'Дадаць каталог';
  @override
  String get shelfNoCatalogs =>
      'Каталогаў пакуль няма. Дадайце адзін, каб праглядаць яго кнігі.';
  @override
  String get catalogEdit => 'Рэдагаваць';
  @override
  String get catalogEditTitle => 'Рэдагаванне каталога';
  @override
  String get catalogRemove => 'Выдаліць';
  @override
  String catalogRemoveTitle(String name) => 'Выдаліць «$name»?';
  @override
  String get catalogRemoveBody =>
      'Каталог выдаляецца з бібліятэкі на ўсіх прыладах, а яго пароль — з '
      'гэтай. Ужо спампаваныя кнігі застаюцца.';
  @override
  String get catalogAddressLabel => 'Адрас каталога';
  @override
  String get catalogName => 'Назва';
  @override
  String get catalogPasswordNote =>
      'Пароль застаецца на гэтай прыладзе, у бяспечным сховішчы сістэмы. '
      'Назва, адрас і карыстальнік каталога перадаюцца разам з бібліятэкай: '
      'іншыя прылады пытаюцца толькі пароль.';
  @override
  String get catalogTry => 'Праверыць';
  @override
  String get catalogAdd => 'Дадаць';
  @override
  String get catalogPlainWarning =>
      'Адрас пачынаецца з http://: пароль і кнігі перадаюцца незашыфраванымі. '
      'Гэта нармальна ў хатняй сетцы або праз VPN.';
  @override
  String catalogFound(String title) => 'Каталог OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Каталог OPDS «$title». Патрабуе карыстальніка і пароль.';
  @override
  String get catalogNeedsCredentials =>
      'Каталог патрабуе карыстальніка і пароль.';
  @override
  String get catalogCredentialsRefused =>
      'Каталог не прыняў гэтага карыстальніка і пароль.';
  @override
  String get catalogNotOpds =>
      'Па гэтым адрасе нешта адказвае, але гэта не каталог OPDS.';
  @override
  String get catalogNotFound => 'Па гэтым адрасе нічога няма.';
  @override
  String get catalogUnreachable => 'Не ўдалося злучыцца з каталогам.';
  @override
  String get catalogAddressEmpty => 'Увядзіце адрас каталога.';
  @override
  String get catalogAddressScheme =>
      'Адрас павінен пачынацца з http:// або https://.';
  @override
  String get catalogAddressCredentials =>
      'Не пішыце карыстальніка і пароль у адрасе: для іх ёсць асобныя палі.';
  @override
  String get catalogAddressInvalid => 'Гэта не вэб-адрас.';
  @override
  String catalogPasswordTitle(String name) => 'Пароль для «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'На гэтай прыладзе пакуль няма пароля для $user. Ён застанецца тут, у '
      'бяспечным сховішчы сістэмы.';
  @override
  String get catalogEnterPassword => 'Увесці пароль';
  @override
  String get catalogBack => 'Назад';
  @override
  String get catalogSearchHint => 'Пошук у каталозе';
  @override
  String get catalogEmpty => 'Тут нічога няма.';
  @override
  String get catalogMoreFailed => 'Не ўдалося загрузіць наступную старонку.';
  @override
  String get catalogStateDrm => 'Абаронена DRM: Niman не можа яе адкрыць';
  @override
  String get catalogStateNoFormat => 'Няма фармату, які Niman можа адкрыць';
  @override
  String catalogDownloading(String percent) => 'Спампоўка $percent%';
  @override
  String get catalogDownloadingUnknown => 'Спампоўка…';
  @override
  String get catalogFormats => 'Фармат';
  @override
  String get catalogFormatNoOpen => 'не адкрываецца ў Niman';
  @override
  String catalogFromCatalog(String name) => 'З каталога $name';
  @override
  String get catalogDownloadIntoLibrary => 'Спампаваць у бібліятэку';
  @override
  String get tabShelf => 'Кнігі';
  @override
  String get shelfInLibrary => 'У бібліятэцы';
  @override
  String shelfFromCatalog(String name) => 'з $name';
  @override
  String get shelfFromACatalog => 'з каталога';
  @override
  String get shelfReading => 'Чытаю';
  @override
  String get shelfAll => 'Усе';
  @override
  String get shelfFound => 'Знойдзеныя';
  @override
  String get shelfUnread => 'Непрачытаныя';
  @override
  String get shelfRead => 'Прачытаныя';
  @override
  String get shelfComics => 'Коміксы';
  @override
  String get shelfKind => 'Фармат';
  @override
  String get shelfState => 'Стан чытання';
  @override
  String get shelfRating => 'Ацэнка';
  @override
  String get shelfRatingAny => 'Любая ацэнка';
  @override
  String get shelfRated => 'З ацэнкай';
  @override
  String get shelfUnrated => 'Без ацэнкі';
  @override
  String shelfStarsAtLeast(int stars) => '$stars зоркі і больш';
  @override
  String shelfStars(int stars) => '$stars з 5 зорак';

  @override
  String shelfChapters(int count) => '$count разд.';
  @override
  String get shelfWithReview => 'З водгукам';
  @override
  String get shelfWithHighlights => 'З вылучэннямі';
  @override
  String get shelfOrigin => 'Паходжанне';
  @override
  String get shelfOriginAny => 'Любое паходжанне';
  @override
  String get shelfInFolderOnly => 'Толькі ў папцы';
  @override
  String get shelfAuthor => 'Аўтар';
  @override
  String get shelfAuthorAny => 'Любы аўтар';
  @override
  String get shelfSeries => 'Серыя';
  @override
  String get shelfSeriesAny => 'Любая серыя';
  @override
  String get shelfFindName => 'Знайсці імя';
  @override
  String get shelfYourRating => 'Ваша ацэнка';
  @override
  String get shelfRatingHint =>
      'Націсніце выбраную зорку яшчэ раз, каб зняць ацэнку';
  @override
  String get shelfReview => 'Водгук';
  @override
  String get shelfReviewHint => 'Што вы пра яе думаеце?';
  @override
  String get shelfReviewWhere =>
      'Захоўваецца ў пачатку нататкі з анатацыямі кнігі';
  @override
  String shelfReadOn(String date) => 'Прачытана $date';
  @override
  String get shelfMarkRead => 'Пазначыць прачытанай';
  @override
  String get shelfMarkUnread => 'Пазначыць непрачытанай';
  @override
  String get shelfReadAgain => 'Чытаць зноў з пачатку';
  @override
  String get shelfBookDetails => 'Пра кнігу';
  @override
  String get shelfVerdictFailed => 'Не ўдалося запісаць нататку кнігі';
  @override
  String get shelfSaveCopy => 'Захаваць копію…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Не атрымалася для $failed з $total кніг';
  @override
  String get shelfTrashOff =>
      'Кошык выключаны: выдаленую тут кнігу нельга было б вярнуць';
  @override
  String get shelfOpenPlace => 'Адкрыць месца';
  @override
  String get shelfSearch => 'Пошук па кнігах';
  @override
  String get shelfSearchHint => 'Назва або аўтар';
  @override
  String get shelfSort => 'Сартаваць па';
  @override
  String get shelfSortLastRead => 'Апошняе чытанне';
  @override
  String get shelfSortUnread => 'Спачатку непрачытаныя';
  @override
  String get shelfSortTitle => 'Назва';
  @override
  String get shelfSortAdded => 'Дата даданя';
  @override
  String get shelfSortChapters => 'Раздзелы';
  @override
  String get shelfFilters => 'Фільтры';
  @override
  String get shelfClearFilters => 'Скінуць фільтры';
  @override
  String get shelfNoBooks =>
      'Кніг пакуль няма. Тут паказваюцца EPUB, PDF і коміксы з бібліятэкі.';
  @override
  String get shelfNoMatch => 'Ніводная кніга не адпавядае гэтым фільтрам.';
  @override
  String get shelfLoadFailed => 'Не ўдалося прачытаць кнігі.';
  @override
  String get catalogStorageFull => 'На прыладзе не засталося месца.';
  @override
  String get catalogStorageFailed => 'У тэчку бібліятэкі нельга запісаць.';
  @override
  String get catalogDownloadNotBook => 'Каталог не даслаў кнігу.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» не спампавана. $reason';
  @override
  String get booksFolderDefault => 'Кнігі';
  @override
  String get unknownAuthorFolder => 'Невядомы аўтар';
  @override
  String get catalogDownloadFolderTitle => 'Тэчка для спампаваных кніг';
  @override
  String get catalogDownloadFolderHint =>
      'Кнігі трапляюць сюды, у асобную тэчку для кожнага аўтара.';
  @override
  String get catalogReadOnline => 'Чытаць онлайн';
  @override
  String get catalogPageNotPicture => 'Каталог не даслаў малюнак.';
  @override
  String get catalogPagesNotListed =>
      'Каталог не даслаў спіс старонак гэтага коміксу.';
  @override
  String get catalogPublicTitle => 'Публічныя каталогі';
  @override
  String get catalogPublicAdded => 'Дададзена';
  @override
  String get catalogPublicGutenberg =>
      'Бясплатныя кнігі ў грамадскім набытку на многіх мовах';
  @override
  String get catalogPublicTextos =>
      'Бясплатная класічная літаратура на іспанскай мове';
  @override
  String get catalogPublicWolneLektury =>
      'Бясплатная польская літаратура і школьныя лектуры';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Фармат';
  @override
  String get convertHow => 'Як';
  @override
  String get convertWhere => 'Куды';
  @override
  String get convertHowBooks => 'Як, для кніг';
  @override
  String get convertHowFile => 'Адзін файл на нататку';
  @override
  String get convertHowFileDetail => 'Укладзеныя тэчкі застаюцца як ёсць';
  @override
  String get convertHowBook => 'Адна кніга';
  @override
  String get convertHowBookDetail => 'Кожная нататка — раздзел';
  @override
  String get convertHowZip => 'Усё ў адным zip';
  @override
  String get convertHowZipDetail => 'Адзін файл, каб адправіць';
  @override
  String get convertHowOnePdf => 'Адзін PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Кожная нататка з новай старонкі, спачатку змест';
  @override
  String get convertReasonPdfTooLarge =>
      'Нататак зашмат для аднаго PDF. Зрабіце zip.';
  @override
  String get convertPerChapterBooks => 'Тэчка для кожнай кнігі';
  @override
  String get convertWhereOutsideFiles => 'У новай тэчцы, у выбраным вамі месцы';
  @override
  String get convertWhereOutsideMixed =>
      'Толькі файлы нататак; кнігі і старонкі становяцца нататкамі бібліятэкі';
  @override
  String convertWhereLibraryAt(String folder) =>
      'У $folder · націсніце, каб змяніць';
  @override
  String get convertWhereBeside => 'Побач з арыгіналамі';
  @override
  String get convertWhereBesideDetail => 'Кожны вынік побач са сваім файлам';
  @override
  String convertLeftOut(String names) =>
      'Няма чаго пераўтвараць, прапушчана: $names';
  @override
  String convertKindNotes(int n) => 'Нататкі: $n';
  @override
  String convertKindBooks(int n) => 'Кнігі: $n';
  @override
  String convertKindPages(int n) => 'Вэб-старонкі: $n';
  @override
  String get convertOriginalsStay => 'Арыгіналы застаюцца на месцы.';
  @override
  String get convertCounting => 'Падлік нататак…';
  @override
  String get convertNoNotes => 'Тут няма нататак для пераўтварэння.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Не ўдалося прачытаць файл.';
  @override
  String get convertReasonPrint => 'Не ўдалося надрукаваць старонку.';
  @override
  String get convertReasonOther => 'З гэтым файлам нешта пайшло не так.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Спыніць';
  @override
  String get convertStopping => 'Спыняецца…';
  @override
  String get convertPaused => 'Прыпынена, пакуль праграма ў фоне';
  @override
  String get convertPreparing => 'Падрыхтоўка…';
  @override
  String get convertBusy => 'Іншае пераўтварэнне ўжо выконваецца.';
  @override
  String get convertReportDone => 'Пераўтварэнне завершана';
  @override
  String get convertReportProblems => 'Некаторыя файлы не пераўтвораны';
  @override
  String get convertReportStopped => 'Пераўтварэнне спынена';
  @override
  String get convertReportNone => 'Нічога не пераўтворана';
  @override
  String convertReportConverted(int n) => 'Пераўтворана: $n';
  @override
  String convertReportIn(String place) => 'У $place';
  @override
  String convertReportFailed(int n) => 'Не пераўтворана: $n';
  @override
  String convertReportNotReached(int n) => 'Не апрацавана: $n';
  @override
  String get convertReportDiskFull =>
      'Дыск запоўнены, таму астатняе не пераўтворана.';
  @override
  String get convertReportNoEngine =>
      'Друк у PDF больш недаступны, таму астатняе не пераўтворана.';
  @override
  String get convertClose => 'Закрыць';
  @override
  String get convertNeedsLibrary =>
      'Адкрыйце бібліятэку, каб пераўтвараць файлы.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Не ўдалося пераўтварыць: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Пераўтварыць…';
  @override
  String get convertLibraryCommand => 'Пераўтварыць бібліятэку…';
  @override
  String get convertBookCommand => 'Пераўтварыць кнігу…';
  @override
  String get convertPageCommand => 'Пераўтварыць вэб-старонку…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Укладанні';
  @override
  String get attachmentsManage => 'Кіраваць укладаннямі';
  @override
  String get attachmentsManageSubtitle =>
      'Усе файлы бібліятэкі з памерам і нататкамі, якія іх выкарыстоўваюць';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count файл, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count файлы, $size'
      : '$count файлаў, $size';
  @override
  String get attachmentsNone => 'Укладанняў пакуль няма';
  @override
  String get attachmentsImages => 'Малюнкі';
  @override
  String get attachmentsAudio => 'Аўдыё';
  @override
  String get attachmentsDocuments => 'Дакументы';
  @override
  String get attachmentsOther => 'Іншае';
  @override
  String get attachmentsUnused => 'Невыкарыстаныя';
  @override
  String get attachmentsDuplicates => 'Дублікаты';
  @override
  String attachmentUsedIn(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? 'Выкарыстоўваецца ў $notes нататцы'
      : 'Выкарыстоўваецца ў $notes нататках';
  @override
  String attachmentNotes(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? '$notes нататка'
      : notes % 10 >= 2 &&
            notes % 10 <= 4 &&
            (notes % 100 < 12 || notes % 100 > 14)
      ? '$notes нататкі'
      : '$notes нататак';
  @override
  String get attachmentNotUsed => 'Не выкарыстоўваецца';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count невыкарыстаны файл, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count невыкарыстаныя файлы, $size'
      : '$count невыкарыстаных файлаў, $size';
  @override
  String get attachmentsUnusedNone => 'Усе файлы выкарыстоўваюцца';
  @override
  String get attachmentsUnusedWait =>
      'Бібліятэка яшчэ чытаецца. Невыкарыстаныя файлы з’явяцца, калі чытанне '
      'скончыцца.';
  @override
  String get attachmentsUnusedBooks =>
      'Кнігі, PDF і коміксы тут ніколі не паказваюцца.';
  @override
  String get attachmentNoUse => 'Выкарыстання не знойдзена';
  @override
  String get attachmentsCheckFirst => 'Спачатку праверце';
  @override
  String get attachmentsCheckFirstHint =>
      'Ніводная спасылка не вядзе сюды, але назва ёсць у тэксце нататкі.';
  @override
  String attachmentNamedIn(String note) => 'Згадваецца ў нататцы $note';
  @override
  String get attachmentNamedInTrash => 'Згадваецца ў нататцы ў кошыку';
  @override
  String attachmentsTrashed(int count) => 'Перамешчана ў кошык: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Выдаліць назаўсёды $count файл ($size)?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Выдаліць назаўсёды $count файлы ($size)?'
      : 'Выдаліць назаўсёды $count файлаў ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Кошык у гэтай бібліятэцы выключаны, таму вярнуць іх будзе нельга. '
      'Старыя версіі нататак не правяраюцца: у іх гэтыя файлы яшчэ могуць '
      'згадвацца.';
  @override
  String attachmentsKept(int count) => 'Пакінута, бо выкарыстоўваецца: $count';
  @override
  String get attachmentsNotSaved =>
      'Не ўдалося захаваць адкрытую нататку, таму нічога не перамешчана.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 1 && groups % 100 != 11
      ? '$groups група, можна вызваліць $size'
      : groups % 10 >= 2 &&
            groups % 10 <= 4 &&
            (groups % 100 < 12 || groups % 100 > 14)
      ? '$groups групы, можна вызваліць $size'
      : '$groups груп, можна вызваліць $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Файлы аднолькавага памеру чытаюцца і параўноўваюцца.';
  @override
  String get attachmentsDuplicatesFind => 'Знайсці дублікаты';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Чытанне файлаў: $done з $total';
  @override
  String get attachmentsDuplicatesNone => 'Няма файлаў, якія паўтараюцца';
  @override
  String attachmentIdentical(int count, String size) =>
      'Аднолькавыя файлы: $count, кожны $size';
  @override
  String get attachmentKeepOne => 'Пакінуць адзін';
  @override
  String get attachmentsKeepOneHint =>
      'Нататкі, якія выкарыстоўваюць іншыя копіі, будуць спасылацца на '
      'пакінуты файл, а копіі трапяць у кошык.';
  @override
  String get attachmentsStayTitle => 'Некаторыя копіі застаюцца';
  @override
  String get attachmentUsedElsewhere => 'Выкарыстоўваецца па-за нататкамі';
  @override
  String get attachmentNameUnsure => 'Гэту назву немагчыма шукаць';
  @override
  String get attachmentsUnusedUnread =>
      'Не ўсе файлы ўдалося прачытаць, таму нельга вызначыць, якія з іх не '
      'выкарыстоўваюцца. Нічога не перамешчана.';
  @override
  String attachmentFrees(String size) => 'Вызваліць $size';
  @override
  String get attachmentStayLink => 'Не ўдалося змяніць спасылку на файл';
  @override
  String get attachmentStayNamed => 'Назва яшчэ ёсць у тэксце';
  @override
  String get attachmentStayChanged => 'Гэта ўжо іншы файл';
  @override
  String get attachmentStayFile => 'Не ўдалося перамясціць файл';
  @override
  String attachmentsUndoLeft(int count) => 'Не ўдалося вярнуць: $count';
  @override
  String attachmentsUnread(int count) => 'Не ўдалося прачытаць: $count';

  @override
  String get renameRulesTitle => 'Перайменаваць па правілах';

  @override
  String get renameRulesHint => 'Правілы прымяняюцца зверху ўніз.';

  @override
  String get renameRulesRecipe => 'Рэцэпт';

  @override
  String get renameRulesRecipeDateFirst => 'Спачатку дата';

  @override
  String get renameRulesRecipeNumbered => 'Пранумаравана па парадку';

  @override
  String get renameRulesRecipeAuthorFirst => 'Спачатку аўтар';

  @override
  String get renameRulesRecipeNone => 'Без правіл';

  @override
  String get renameRulesRecipeSave => 'Захаваць як рэцэпт';

  @override
  String get renameRulesRecipeDelete => 'Выдаліць рэцэпт';

  @override
  String get renameRulesRuleClean => 'Ачысціць';

  @override
  String get renameRulesRuleDate => 'Дата';

  @override
  String get renameRulesRuleCase => 'Вялікія літары';

  @override
  String get renameRulesRuleNumber => 'Нумарацыя';

  @override
  String get renameRulesCleanUnderscores => 'Падкрэсленні ў прабелы';

  @override
  String get renameRulesCleanSpaces => 'Лішнія прабелы';

  @override
  String get renameRulesCleanCopies => '«(1)» у копіях';

  @override
  String get renameRulesCleanAccents => 'Дыякрытычныя знакі';

  @override
  String get renameRulesDateFormat => 'Запісаць так';

  @override
  String get renameRulesDateNone => 'Прыбраць';

  @override
  String get renameRulesPlace => 'Дзе';

  @override
  String get renameRulesPlaceStart => 'У пачатку';

  @override
  String get renameRulesPlaceEnd => 'У канцы';

  @override
  String get renameRulesPlaceStay => 'Дзе яна ёсць';

  @override
  String get renameRulesCaseSentence => 'Першая літара вялікая';

  @override
  String get renameRulesCaseTitle => 'Кожнае Слова З Вялікай';

  @override
  String get renameRulesCaseLower => 'усё малымі';

  @override
  String get renameRulesCaseUpper => 'УСЁ ВЯЛІКІМІ';

  @override
  String get renameRulesFindBroken => 'Выраз няпоўны: правіла чакае.';

  @override
  String get renameRulesTooSlow =>
      'Выраз выконваецца занадта доўга: змяніце яго.';

  @override
  String get renameRulesNumberFrom => 'Пачаць з';

  @override
  String get renameRulesNumberDigits => 'Лічбы';

  @override
  String get renameRulesTwins => 'Калі б два файлы мелі аднолькавую назву';

  @override
  String get renameRulesTwinsNumber => 'Дадаць 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Пакінуць старую назву';

  @override
  String get renameRulesTwinNumbered => 'Назва занятая: з нумарам';

  @override
  String get renameRulesTwinLeft => 'Назва занятая: без змен';

  @override
  String renameRulesLinksFollow(int count) =>
      'Спасылкі, якія абновяцца: $count';

  @override
  String get renameRulesNothing => 'Ніводная назва не мяняецца';

  @override
  String renameRulesDone(int count) => 'Перайменавана: $count';

  @override
  String get renameRulesUndoAll => 'Адрабіць усё';

  @override
  String get renameRulesUndone => 'Назвы зноў такія, як былі.';

  @override
  String get renameRulesRules => 'Правілы';

  @override
  String get renameRulesExample => 'Па прыкладзе';

  @override
  String get renameRulesExampleHint =>
      'Напішыце адну назву так, як хочаце: Niman знойдзе правілы, якія '
      'яе даюць.';

  @override
  String get renameRulesExampleAnother => 'Яшчэ адзін прыклад';

  @override
  String get renameRulesExampleFound => 'Знойдзеныя правілы';

  @override
  String get renameRulesExampleNone =>
      'Ніводнае правіла не дае гэтай назвы: яна толькі для гэтага файла.';

  @override
  String get renameRulesExampleEdit => 'Змяніць правілы';

  @override
  String get renameRulesEmpty =>
      'Няма правіл: выберыце рэцэпт або дадайце правіла.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Сервер Niman';
  @override
  String get srvPreview =>
      'Сервер Niman новы: ён працуе, але яшчэ выпрабоўваецца. Вашы файлы, як '
      'заўсёды, застаюцца на кожнай прыладзе; майце іх рэзервовую копію.';
  @override
  String get srvAddress => 'Адрас або спасылка';
  @override
  String get srvAddressAbout =>
      'Адрас вашага ўласнага сервера або спасылка, якую вам далі: запрашэнне '
      'ці спасылка, створаная на іншай вашай прыладзе.';
  @override
  String get srvContinue => 'Далей';
  @override
  String get srvSetupAbout =>
      'Гэты сервер новы. Пры запуску ён паказаў код наладжвання: хто яго '
      'ўвядзе, стане ўладальнікам сервера.';
  @override
  String get srvSetupCode => 'Код наладжвання';
  @override
  String get srvYourName => 'Ваша імя, якім яго бачаць іншыя';
  @override
  String get srvRecoverAbout =>
      'Гэты сервер ужо выкарыстоўваецца. Каб увайсці з гэтай прылады, '
      'стварыце спасылку на іншай сваёй прыладзе (Сінхранізацыя, «Вашы '
      'прылады», «Дадаць прыладу») або ўвядзіце тут код аднаўлення.';
  @override
  String srvInvited(String from, String title) =>
      '$from дзеліцца з вамі: «$title»';
  @override
  String get srvJoinMerges =>
      'Тое, што ёсць у гэтай бібліятэцы, і тое, што ёсць на серверы, '
      'становіцца адзіным цэлым. Нічога не выдаляецца: дзе файл '
      'адрозніваецца, выбіраеце вы.';
  @override
  String get srvChooseLibrary => 'Якая бібліятэка';
  @override
  String get srvNewLibrary => 'Гэта бібліятэка, новая на серверы';
  @override
  String srvCopiedLibrary(String path) =>
      'Копія бібліятэкі, якой яна была: $path';
  @override
  String get srvRecoveryTitle => 'Код аднаўлення';
  @override
  String get srvRecoveryBody =>
      'Вашы заўвагі зашыфраваныя, і сервер не можа іх адкрыць. Калі вы '
      'страціце ўсе прылады, гэты код — адзіны шлях назад. Запішыце яго на '
      'паперы; хто яго мае, можа прачытаць усё.';
  @override
  String get srvRecoveryKept => 'Код запісаны';
  @override
  String get srvRecoveryAbout =>
      'Адзіны шлях назад, калі вы страціце ўсе прылады';
  @override
  String get srvRecoveryMissing =>
      'Яшчэ не запісаны: без яго разам з прыладамі страціце і тое, што на '
      'серверы';
  @override
  String get srvLinkQr => 'Спасылка як QR-код';
  @override
  String get srvRoleOwner => 'Уладальнік';
  @override
  String get srvRoleOwnerAbout => 'Чытае, піша і вырашае, хто яшчэ ўдзельнічае';
  @override
  String get srvRoleEditor => 'Можа пісаць';
  @override
  String get srvRoleEditorAbout => 'Чытае і змяняе ўсё';
  @override
  String get srvRoleReader => 'Можа чытаць';
  @override
  String get srvRoleReaderAbout => 'Чытае і не можа нічога змяніць';
  @override
  String get srvPeople => 'Людзі';
  @override
  String srvYou(String name) => '$name (вы)';
  @override
  String get srvThroughLibrary => 'з бібліятэкі';
  @override
  String get srvInvite => 'Запрасіць кагосьці';
  @override
  String get srvInviteAbout =>
      'Спасылка для аднаго чалавека, дзейнічае тры дні';
  @override
  String get srvInviteRole => 'Што яму дазволена?';
  @override
  String srvInviteTitle(String title) => 'Запрашэнне ў «$title»';
  @override
  String get srvInviteBody =>
      'Дашліце гэту спасылку аднаму чалавеку: яна дзейнічае адзін раз, на '
      'працягу трох дзён. Яе ўстаўляюць у Niman, раздзел Сінхранізацыя, '
      'Сервер Niman.';
  @override
  String get srvChangeRole => 'Змяніць дазволы';
  @override
  String srvRemovePersonTitle(String name) => 'Прыбраць $name?';
  @override
  String get srvRemovePersonBody =>
      'З гэтага моманту гэты чалавек не атрымлівае нічога новага. Тое, што '
      'ўжо ёсць на яго прыладах, там і застаецца.';
  @override
  String get srvLeave => 'Пакінуць гэту бібліятэку';
  @override
  String get srvLeaveAbout =>
      'Яна больш не сінхранізуецца з гэтай прыладай. Вашы файлы тут застаюцца.';
  @override
  String get srvDevices => 'Вашы прылады';
  @override
  String get srvDevicesAbout => 'Дадайце яшчэ адну або прыбярыце страчаную';
  @override
  String get srvThisDevice => 'Гэта прылада';
  @override
  String get srvUnnamedDevice => 'Прылада без назвы';
  @override
  String srvSeen(String when) => 'Апошні раз тут: $when';
  @override
  String get srvAddDevice => 'Дадаць прыладу';
  @override
  String get srvAddDeviceAbout =>
      'Спасылка для іншай вашай прылады, дзейнічае паўгадзіны';
  @override
  String get srvAddDeviceBody =>
      'Адкрыйце Niman на іншай прыладзе, раздзел Сінхранізацыя, Сервер Niman, '
      'і ўстаўце гэту спасылку або навядзіце на яе камеру. Яна дае доступ да '
      'ўсяго, што вы маеце на серверы: нікому яе не дасылайце.';
  @override
  String get srvRemoveDevice => 'Прыбраць гэту прыладу';
  @override
  String get srvRemoveDeviceBody =>
      'Яна больш не зможа сінхранізавацца, а вашы ключы будуць зменены. Вы '
      'атрымаеце новы код аднаўлення: стары перастане дзейнічаць.';
  @override
  String get srvConnected => 'Злучана';
  @override
  String get srvNotConnected => 'Няма злучэння';
  @override
  String get srvSharedFolder => 'Агульная папка';
  @override
  String get srvSharedNote => 'Агульная заўвага';
  @override
  String get srvShareAction => 'Падзяліцца…';
  @override
  String get srvShare => 'Падзяліцца';
  @override
  String srvShareTitle(String name) => 'Падзяліцца «$name»?';
  @override
  String get srvShareFolderBody =>
      'Яна застаецца на сваім месцы ў вашай бібліятэцы, з усім, што ў ёй '
      'ёсць. Потым вы запрашаеце людзей, кожнага — чытаць або пісаць.';
  @override
  String get srvShareNoteBody =>
      'Яна застаецца на сваім месцы ў вашай бібліятэцы, а выявы з яе ідуць '
      'разам з ёй. Потым вы запрашаеце людзей, кожнага — чытаць або пісаць.';
  @override
  String get srvUnshare => 'Спыніць агульны доступ';
  @override
  String get srvUnshareAbout =>
      'Усе астатнія страчваюць доступ; тое, што ўжо ёсць на іх прыладах, там '
      'і застаецца. У вашай бібліятэцы нічога не змяняецца.';
  @override
  String get srvPage => 'Старонка сервера';
  @override
  String get srvPageAbout => 'Стан, статыстыка і налады сервера ў браўзеры';
  @override
  String get srvLiveTitle => 'Пісаць разам ужывую';
  @override
  String get srvLiveAbout =>
      'Калі заўвага адкрыта ў двух месцах, кожны бачыць літары і курсор іншага';
  @override
  String srvLiveWith(String names) => 'Зараз тут: $names';
  @override
  String get srvReadOnly => 'Гэту заўвагу можна чытаць, але не змяняць';
  @override
  String get srvPlainTitle => 'Чытэльная копія на серверы';
  @override
  String get srvPlainAbout =>
      'Сервер таксама запісвае файлы ў папку, каб іх можна было адкрываць і '
      'капіраваць. Хто кіруе серверам, можа іх чытаць.';
  @override
  String get srvPlainOff =>
      'Папка будзе выдалена з сервера, а бібліятэка атрымае новы ключ.';
  @override
  String get srvVersions => 'На серверы';
  @override
  String get srvVersionsAbout => 'Версіі з усіх прылад';
  @override
  String get srvDeleted => 'Выдаленае на серверы';
  @override
  String get srvDeletedAbout =>
      'Файлы, выдаленыя з любой прылады, якія можна вярнуць';
  @override
  String srvRestored(String path) => 'Адноўлена: $path';
  @override
  String get srvEraseBody =>
      'Файл і ўсе яго версіі будуць выдалены з сервера, і ніхто не зможа іх '
      'вярнуць.';
  @override
  String get srvNothing => 'Тут нічога няма';
  @override
  String get srvErrorOffline => 'Сервер не адказвае.';
  @override
  String get srvErrorNoAccount =>
      'Сервер не ведае гэтай прылады або ўжо не ведае.';
  @override
  String get srvErrorLinkGone =>
      'Гэта спасылка ўжо выкарыстана або занадта старая. Папрасіце іншую.';
  @override
  String get srvErrorWrongCode => 'Гэты код несапраўдны або ўжо несапраўдны.';
  @override
  String get srvErrorWrongRecovery => 'Гэта не код аднаўлення гэтага сервера.';
  @override
  String get srvErrorAlreadySetUp => 'Гэты сервер ужо мае ўладальніка.';
  @override
  String get srvErrorAlreadyIn => 'Вы ўжо ўнутры.';
  @override
  String get srvErrorLastOwner =>
      'Павінен быць хаця б адзін уладальнік. Спачатку зрабіце ўладальнікам '
      'кагосьці іншага.';
  @override
  String get srvErrorCreating =>
      'На гэтым серверы дадаваць бібліятэкі можа толькі яго ўладальнік. '
      'Папрасіце запрашэнне.';
  @override
  String get srvErrorFull => 'У бібліятэкі больш няма месца на серверы.';
  @override
  String get srvErrorSharedAlready =>
      'Нешта ў ёй ужо агульнае. Спачатку спыніце дзяліцца ім.';
  @override
  String get srvErrorRights => 'Тут вам гэта не дазволена.';
  @override
  String get srvErrorVersion =>
      'Версіі праграмы і сервера занадта далёкія. Абнавіце старэйшую.';
  @override
  String get srvErrorNotAServer => 'Па гэтым адрасе няма сервера Niman.';
  @override
  String srvErrorOther(String why) => 'Не атрымалася: $why';
  @override
  String get sealTitle => 'Шыфраванне на гэтай прыладзе';
  @override
  String get sealAbout =>
      'Файлы гэтай бібліятэкі зашыфраваныя на гэтай прыладзе, і адкрывае іх '
      'толькі Niman, па паролі.';
  @override
  String get sealAboutOthers =>
      'Іншыя праграмы больш не могуць іх тут адкрыць, а назвы файлаў і папак '
      'усё яшчэ можна прачытаць. Іншыя вашы прылады і сервер не змяняюцца.';
  @override
  String get sealAboutForget =>
      'Без пароля ніхто больш не адкрые гэтыя файлы. Запішыце яго.';
  @override
  String get sealAboutLess =>
      'Віджэты нічога не паказваюць з гэтай бібліятэкі, а напаміны не кажуць, '
      'пра што яны.';
  @override
  String get sealAgain => 'Пароль яшчэ раз';
  @override
  String get sealDiffer => 'Паролі не аднолькавыя.';
  @override
  String get sealShort => 'Выкарыстайце не менш за 8 сімвалаў.';
  @override
  String get sealWrong => 'Гэта не той пароль.';
  @override
  String get sealKeep => 'Адкрываць без запыту на гэтай прыладзе';
  @override
  String get sealKeepAbout =>
      'Ключ захоўвае сістэма. Хто можа карыстацца гэтай прыладай, можа '
      'адкрыць бібліятэку.';
  @override
  String get sealStart => 'Зашыфраваць бібліятэку';
  @override
  String get sealWorking => 'Шыфраванне файлаў';
  @override
  String get sealOpening => 'Зняцце шыфравання';
  @override
  String get sealWait =>
      'Не закрывайце Niman. Калі праца перапыніцца, нічога не страціцца: яна '
      'прадоўжыцца пры наступным адкрыцці бібліятэкі.';
  @override
  String sealProgress(String done, String all) => '$done з $all файлаў';
  @override
  String get sealDone => 'Бібліятэка зашыфравана.';
  @override
  String get sealUndone => 'Бібліятэка больш не зашыфравана.';
  @override
  String sealLeft(String files) =>
      'Гэтыя файлы не ўдалося змяніць, яны такія, як былі: $files';
  @override
  String sealAsk(String name) => '«$name» зашыфравана';
  @override
  String get sealOthers => 'Іншыя бібліятэкі';
  @override
  String get sealLock => 'Заблакаваць зараз';
  @override
  String get sealLockAbout =>
      'Закрывае бібліятэку і наступным разам пытаецца пароль';
  @override
  String get sealChange => 'Змяніць пароль';
  @override
  String get sealNew => 'Новы пароль';
  @override
  String get sealChanged => 'Пароль зменены.';
  @override
  String get sealStop => 'Зняць шыфраванне';
  @override
  String get sealStopAbout =>
      'Хто можа карыстацца гэтай прыладай, зноў зможа чытаць файлы.';
  @override
  String get sealReminder => 'Напамін';
  @override
  String get sealReminderAbout => 'Адкрыйце Niman, каб прачытаць яго.';
  @override
  String get sealCopied =>
      'Гэта чытэльная копія: змены ў ёй не вяртаюцца ў бібліятэку.';
  @override
  String srvOutside(String files) =>
      'Яе нататкі паказваюць файлы, якіх у ёй няма: $files. Тыя, з кім вы ёй '
      'дзеліцеся, іх не ўбачаць.';
  @override
  String get srvBringIn => 'Перамясціць іх у яе і падзяліцца';
  @override
  String get srvShareWithout => 'Падзяліцца без іх';
  @override
  String srvMoveIn(String folder) =>
      '«$folder» — агульная: усе ў ёй убачаць тое, што вы туды перамесціце.';
  @override
  String srvMoveOut(String folder) =>
      '«$folder» — агульная: тое, што вы з яе забераце, знікне ў тых, з кім '
      'вы ёй дзеліцеся.';
  // End of the sync server.
}
