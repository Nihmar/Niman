// The Serbian strings (Cyrillic).
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class SerbianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'јануар',
    'фебруар',
    'март',
    'април',
    'мај',
    'јун',
    'јул',
    'август',
    'септембар',
    'октобар',
    'новембар',
    'децембар',
  ];
  @override
  List<String> get monthNamesShort => const [
    'јан',
    'феб',
    'мар',
    'апр',
    'мај',
    'јун',
    'јул',
    'авг',
    'сеп',
    'окт',
    'нов',
    'дек',
  ];
  @override
  List<String> get weekdayNames => const [
    'понедељак',
    'уторак',
    'среда',
    'четвртак',
    'петак',
    'субота',
    'недеља',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'пон',
    'уто',
    'сре',
    'чет',
    'пет',
    'суб',
    'нед',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Кош';
  @override
  String get trashOpenTitle => 'Отвори кош';
  @override
  String get trashUseTitle => 'Користи кош';
  @override
  String get trashSubtitle => 'Ако је искључено, брисање је трајно';
  @override
  String get trashAutoEmptyTitle => 'Аутоматско пражњење коша';
  @override
  String get trashAutoEmptySubtitle =>
      'Старија брисања нестају заувек при отварању библиотеке';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Никад'
      : switch ((days % 10, days % 100)) {
          (1, != 11) => '$days дан',
          _ => '$days дана',
        };
  @override
  String get debugLogsTitle => 'Дневници за отклањање грешака';
  @override
  String get debugLogsSubtitle =>
      'Бележи догађаје апликације у меморијском буферу';
  @override
  String get lineNumbersTitle => 'Бројеви редова';
  @override
  String get lineNumbersSubtitle =>
      'Приказује колону бројева редова у уредитељу';
  @override
  String get readableLineLengthTitle => 'Читљива дужина реда';
  @override
  String get readableLineLengthSubtitle =>
      'Текст белешке држи у центрираној колони уместо преко целе ширине '
      'прозора';
  @override
  String get noteColumnWidthTitle => 'Ширина колоне';
  @override
  String get noteColumnWidthSubtitle =>
      'Колико је широка колона белешке; 100% је подразумевана';
  @override
  String get keyboardOnOpenTitle => 'Тастатура при отварању';
  @override
  String get keyboardOnOpenSubtitle =>
      'Приказује тастатуру чим се белешка отвори. Ако је искључено, на први '
      'додир.';
  @override
  String get editorKindSource => 'Markdown извор';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Текст са својим знаковима, као што су # и **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Форматирани текст, уређује се директно';
  @override
  String get editorKindLastOn => 'Бар један уређивач мора остати укључен';
  @override
  String get settingsFolderToCreate => 'за прављење';
  @override
  String get settingsFolderOnUse =>
      'Фасцикла која недостаје прави се кад први пут затреба.';
  @override
  String get settingsFolderIsFile => 'Постоји датотека с тим именом';
  @override
  String get settingsFolderUnreadable => 'Не може да се прочита';
  @override
  String get settingsSearchHint => 'Претражи поставке';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 пронађена поставка' : '$count пронађених поставки';
  @override
  String get settingsSearchNothing =>
      'Ниједна поставка нема то име. Покушајте с краћом речи или отворите:';
  @override
  String get settingsSearchFeaturesHint => 'Све што може да се укључи';
  @override
  String get settingsWordsThemes =>
      'тамно, светло, тамна тема, ноћни режим, ноћ, боје';
  @override
  String get settingsWordsTextSize =>
      'велики текст, мали текст, зум, увећање, већа слова';
  @override
  String get settingsWordsSpelling =>
      'правопис, словне грешке, грешке, црвена линија';
  @override
  String get settingsWordsSync =>
      'резервна копија, облак, лозинка, налог, други уређаји';
  @override
  String get settingsWordsShortcuts =>
      'тастери, комбинације тастера, тастатура';
  @override
  String get settingsWordsFolders => 'путања, локација, где се чувају датотеке';
  @override
  String get settingsWordsClock => 'сат, часовник';
  @override
  String get settingsWordsTray => 'умањи, позадина, икона, дугме за затварање';
  @override
  String get settingsWordsFeatures =>
      'готов скуп, укључи, искључи, сакриј, поједностави';
  @override
  String get settingsWordsAbout =>
      'о апликацији, верзија, информације, помоћ, пријави проблем';
  @override
  String get settingsWordsProperties => 'метаподаци, заглавље, поља';
  @override
  String get settingsWordsOcr => 'скенирање, фотографија, текст са слика';
  @override
  String get settingsWordsTranscription =>
      'глас, диктирање, говор у текст, снимак';
  @override
  String get settingsWordsTrash =>
      'врати, обрисане белешке, старе верзије, опоравак';
  @override
  String get settingsWordsReminders => 'обавештења, упозорења, аларм';
  @override
  String get settingsWordsNavigation =>
      'доња трака, картице, мени, почетна страница';
  @override
  String get settingsWordsStudy =>
      'картице за учење, размакнуто понављање, шпилови, понављање';
  @override
  String get settingsWordsIndex =>
      'поправи, белешке које недостају, претрага не налази';
  @override
  String get settingsWordsDictionaries =>
      'значење, дефиниција, потражи реч, речник';
  @override
  String get settingsToggleOn => 'Укључено';
  @override
  String get settingsToggleOff => 'Искључено';
  @override
  String settingTurnOnFirst(String setting) => 'Прво укључите „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Пређи на WYSIWYG уредитељ';
  @override
  String get switchToSourceTooltip => 'Пређи на Markdown извор';
  @override
  String get switchToSourceLabel => 'Извор';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Изглед и читање';
  @override
  String get settingsSectionEditor => 'Уредитељ';
  @override
  String get settingsEditorLook => 'Изглед уредитеља';
  @override
  String get settingsEditorTidy => 'Слагање Markdown-а';
  @override
  String get settingsSectionReminders => 'Подсећања';
  @override
  String get keyboardShortcutsTitle => 'Пречице на тастатури';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Библиотека $name';
  @override
  String get settingsGroupLibraryHint => 'важи само за ову библиотеку';
  @override
  String get settingsGroupAppHint => 'важи за све библиотеке';
  @override
  String get settingsAreaGeneral => 'Опште';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Језик, трака обавештења, ажурирања' : 'Језик, ажурирања';
  @override
  String get settingsAreaHelp => 'Помоћ и инфо';
  @override
  String get settingsHelpHint =>
      'Команде, подсетник за Markdown, белешке о изменама, дијагностика';
  @override
  String get settingsAppearanceHint => 'Текст, књиге, стрипови';
  @override
  String get settingsSectionDiagnostics => 'Дијагностика';
  @override
  String get settingsAreaJournal => 'Дневник и календар';
  @override
  String get settingsJournalHint => 'Уноси, догађаји, подсећања';
  @override
  String get settingsAreaIndex => 'Индекс и претрага';
  @override
  String get settingsIndexHint => 'PDF-ови и књиге, поправка индекса';
  @override
  String get settingsSectionSearchMisses => 'Ако претрага не нађе белешку';
  @override
  String get reindexSubtitle =>
      'Поново чита белешке са диска. Прво пробајте ово.';
  @override
  String get rebuildIndexSubtitle => 'Почиње од нуле. Белешке се не дирају.';
  @override
  String get settingsAreaTransfer => 'Увоз, претварање, извоз';
  @override
  String get settingsSectionImport => 'Увоз';
  @override
  String get settingsSectionConvert => 'Претварање';
  @override
  String get settingsSectionCalendars => 'Календари';
  @override
  String get settingsScopeDevice => 'само на овом уређају';
  @override
  String get settingsScopeLibrary => 'за ову библиотеку, на свим уређајима';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Фасцикле и путање';
  @override
  String get settingsAreaTrashHistory => 'Кош и хронологија';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Потребна је повезана физичка тастатура';
  @override
  String get settingsSectionUpdates => 'Ажурирања';
  @override
  String get autoUpdateTitle => 'Аутоматска ажурирања';
  @override
  String get autoUpdateSubtitle =>
      'Проверава GitHub Releases при покретању и сваких 6 сати';
  @override
  String get checkForUpdatesTitle => 'Провери ажурирања';
  @override
  String updateAvailableMessage(Object version) => 'Доступан је Niman $version';
  @override
  String get updateUpToDate => 'Niman је ажуран';
  @override
  String get updateNoneFound => 'Још није пронађена нова верзија';
  @override
  String get updateCheckFailed => 'Провера ажурирања није успела';
  @override
  String get updateInstallerStarted => 'Инсталер је покренут';
  @override
  String updateDownloading(Object percent) => 'Преузимање… $percent%';
  @override
  String get updateLater => 'Касније';
  @override
  String get updateInstallPermissionTitle => 'Дозволите инсталирање ажурирања';
  @override
  String get updateInstallPermissionBody =>
      'Android пита једном пре него што Niman може да инсталира своја '
      'ажурирања. Укључите „Дозволи из овог извора“ за Niman и вратите се: '
      'инсталирање се наставља.';
  @override
  String get updateOpenSettings => 'Отвори подешавања';
  @override
  String get updateInstallerFailed => 'Инсталатор се није отворио';
  @override
  String get updateInstallPermissionMissing =>
      'Ажурирање се не може инсталирати док Niman нема дозволу за '
      'инсталирање апликација. Преузета датотека је сачувана: '
      '„Преузми“ је инсталира без поновног преузимања.';
  @override
  String get updateReleasePage => 'Страница издања';
  @override
  String get updateTestingBuild =>
      'Тестне верзије се не ажурирају саме: следећу инсталирајте ручно.';
  @override
  String get updateFromAppStore => 'App Store ажурира Niman.';
  @override
  String get updateFromReleasePage =>
      'На рачунару се Niman не ажурира сам: преузмите нову верзију са '
      'GitHub-а и инсталирајте је као и ову.';
  @override
  String get settingsSpellCheckTitle => 'Провера правописа';
  @override
  String get settingsSpellCheckSubtitle =>
      'Подвлачи погрешно писане речи док пишете.';
  @override
  String get spellCheckDictionaryTitle => 'Речник';
  @override
  String get spellCheckDictionarySystem => 'Подразумевани системски';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Изабери речнике';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Изаберите сваки језик на коме је ова библиотека написана. Реч '
      'пролази када један изабраних речника препознаје; без изабраних '
      'одлучује системски језик.';
  @override
  String get spellCheckNoDictionaries =>
      'Ниједан речник није пронађен на овом систему.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Провера правописа';
  @override
  String get spellCheckTitle => 'Правопис';
  @override
  String get spellCheckEmpty => 'Нема грешака у правопису.';
  @override
  String get spellLanguageLabel => 'Језик белешке';
  @override
  String get spellLanguageAuto => 'Језици библиотеке';
  @override
  String get spellLanguageMissing =>
      'Нема речника за овај језик: белешка се не проверава.';
  @override
  String get spellCheckUnavailable =>
      'hunspell није инсталиран на овом систему.';
  @override
  String get spellCheckNoSuggestions => 'Нема предлога';
  @override
  String spellCheckCount(int count) => '$count за преглед';
  @override
  String spellCheckLine(int line) => 'ред $line';
  @override
  String get addWordToDictionary => 'Додај у речник';
  @override
  String get spellCheckIgnore => 'Занемари';

  @override
  String indentWidthValue(int spaces) => '$spaces размака';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Осветљење';
  @override
  String get themeBrightnessSubtitle =>
      'Светла, тамна или онакво као што је уређај подешен';
  @override
  String get themeBrightnessSystem => 'Систем';
  @override
  String get themeBrightnessDay => 'Светла';
  @override
  String get themeBrightnessNight => 'Тамна';
  @override
  String get themeTitle => 'Тема';
  @override
  String get themePaletteSystem => 'Систем';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Теме';
  @override
  String get themesInUse => 'У употреби';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Нова тема';
  @override
  String get themeNewName => 'Назив';
  @override
  String get themeNewStartFrom => 'Почетак од';
  @override
  String get themeNewRandom => 'Случајне боје';
  @override
  String get themeNameTaken => 'Већ постоји тема са тим именом';
  @override
  String themeDeleteBody(String name) =>
      'Обрисати „$name“? Његове боје нестају заувек.';
  @override
  String get themeDuplicate => 'Дуплирај';
  @override
  String get themeMenuTooltip => 'Радње за тему';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Уреди';
  @override
  String get themeEditorTitle => 'Уреди тему';
  @override
  String get themeEditorChrome => 'Сучеље';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Листе задатака (todo.txt)';
  @override
  String get themeEditorCalendar => 'Календар';
  @override
  String get calendarNewEvent => 'Нови догађај';
  @override
  String get calendarAdd => 'Додај';
  @override
  String get calendarEndOptional => 'Крај (опционо)';
  @override
  String get calendarRemindMe => 'Подсети ме';
  @override
  String calendarRemindBefore(int minutes) => '$minutes мин пре';
  @override
  String get calendarLinePreview => 'Ред, како ће бити записан';
  @override
  String get calendarAddEvent => 'Додај догађај';
  @override
  String get calendarOpenInFile => 'Отвори у calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Подсетник у $time';
  @override
  String get calendarEndsNever => 'Никад не завршава';
  @override
  String calendarEndsOn(String date) => 'Завршава се $date';
  @override
  String get calendarSkipAction => 'Прескочи';
  @override
  String get calendarScopeEditTitle => 'Уреди догађај који се понавља';
  @override
  String get calendarScopeDeleteTitle => 'Обриши догађај који се понавља';
  @override
  String get calendarScopeThis => 'Овај догађај';
  @override
  String get calendarScopeFollowing => 'Овај и следећи догађаји';
  @override
  String get calendarScopeAll => 'Сви догађаји';
  @override
  String get calendarEventDay => 'Дан';
  @override
  String get journalCalendarTitle => 'Календар';
  @override
  String get journalCalendarNewTabTitle => 'Отварај уносе у новој картици';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Унос отворен из календара добија своју картицу уместо да заузме '
      'место отворене белешке. На телефону све белешке ионако остају '
      'отворене.';
  @override
  String get journalEventTimesTitle => 'Времена догађаја';
  @override
  String get journalEventTimesSubtitle =>
      'Како су записана у датотеци или као сат у вашој зони';
  @override
  String get journalEventTimesWritten => 'Како су записана';
  @override
  String get journalEventTimesClock => 'Сат';
  @override
  String get themeEditorRolesHint =>
      'Свака боја носи име које користи извезена датотека';
  @override
  String get themeEditorDiscardTitle => 'Одбаци измене';
  @override
  String get themeEditorDiscardBody => 'Боје које сте изменили нису сачуване';
  @override
  String get themeEditorDiscard => 'Одбаци';
  @override
  String get themeEditorBadColor => 'Користи #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Извези';
  @override
  String themeExportDone(String where) => 'Тема извезена у $where';
  @override
  String themeFileFailed(String error) =>
      'Тему није било могуће пренети: $error';
  @override
  String get themeImport => 'Увези';
  @override
  String get themeImportInvalid => 'Ова датотека није Niman тема';
  @override
  String themeImportVersion(int version) =>
      'Ова тема је из новијег Niman-а (верзија $version)';
  @override
  String themeImportBadRole(String role) => 'Датотека не даје боју за „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Величина текста сучеља';
  @override
  String get uiTextScaleSubtitle =>
      'Стабло, картице и дијалоги; изнад системског подешавања';
  @override
  String get noteTextScaleTitle => 'Величина текста белешке';
  @override
  String get noteTextScaleSubtitle =>
      'Уредитељ и преглед, који су увек у складу';
  @override
  String get sourceFontTitle => 'Фонт уређивача изворног текста';
  @override
  String get sourceFontSubtitle =>
      'Писмо којим је сложен изворни прозор; преглед задржава писмо белешке';
  @override
  String get sourceFontMonospace => 'Непропорционално';
  @override
  String get sourceFontSansSerif => 'Без серифа';
  @override
  String get sourceFontSerif => 'Са серифима';
  @override
  String get epubLookTitle => 'Изглед књига';
  @override
  String get epubLookSubtitle =>
      'Тема, фонт и величина текста EPUB књига, одвојено од белешки';
  @override
  String get epubSameAsApp => 'Као апликација';
  @override
  String get epubFontTitle => 'Фонт';
  @override
  String get epubFontSerif => 'Серифни';
  @override
  String get epubFontSans => 'Без серифа';
  @override
  String get epubFontMono => 'Моноспејс';
  @override
  String get epubTextSizeTitle => 'Величина текста';
  @override
  String get epubScopeThis => 'Ова књига';
  @override
  String get epubScopeAll => 'Све књиге';
  @override
  String get epubScopeThisHint => 'Промене овде важе само за ову књигу';
  @override
  String get epubScopeAllHint => 'За књиге без сопствених избора';
  @override
  String get epubUseSharedLook => 'Користи вредности свих књига';
  @override
  String get epubThemeForAll => 'Ова картица важи за све књиге';
  @override
  String get epubTwoPagesTitle => 'Две странице на широком екрану';
  @override
  String get epubHyphenateTitle => 'Растављање речи';
  @override
  String get epubHyphenateMissing => 'Нема за језик ове књиге';
  @override
  String get epubIndentTitle => 'Увлака првог реда';
  @override
  String get epubWeightTitle => 'Дебљина текста';
  @override
  String get epubWeightOnlyLiterata => 'Само уз Literata';
  @override
  String get epubTabText => 'Текст';
  @override
  String get epubTabParagraphs => 'Пасуси';
  @override
  String get epubTabPage => 'Страница';
  @override
  String get epubLetterSpacingTitle => 'Размак између слова';
  @override
  String get epubWordSpacingTitle => 'Размак између речи';
  @override
  String get epubLineSpacingTitle => 'Проред';
  @override
  String get epubParagraphSpacingTitle => 'Размак између пасуса';
  @override
  String get epubMarginTitle => 'Маргине';
  @override
  String get epubColumnAsNotes => 'Као белешке';
  @override
  String get epubJustifyTitle => 'Обострано поравнање';
  @override
  String get epubSpacingNone => 'Нема';
  @override
  String get epubResetTab => 'Врати ову картицу на подразумевано';
  @override
  String get epubColumnFull => 'Текст већ испуњава екран';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % књиге · поглавље $chapter од $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Поглавље ≈ $chapter · Књига ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes мин' : '$hours ч $minutes мин';
  @override
  String get epubProgressShowBook => 'Прикажи напредак у књизи';
  @override
  String get epubProgressShowTime => 'Прикажи преостало време';
  @override
  String get epubProgressShowChapter => 'Прикажи напредак у поглављу';
  @override
  String get epubMoreTooltip => 'Више за ову књигу';

  @override
  String get epubEditAction => 'Уреди текст';

  @override
  String get epubEditFromHere => 'Уреди одавде';

  @override
  String get epubEditPreviousChapter => 'Претходно поглавље';

  @override
  String get epubEditNextChapter => 'Следеће поглавље';

  @override
  String get epubEditChecking =>
      'Проверава се да ли ова књига може да се уређује…';

  @override
  String get epubEditNeedsLibrary =>
      'Додајте књигу у библиотеку да бисте је уређивали.';

  @override
  String get epubEditProtected =>
      'Ова књига је заштићена (DRM): не може да се уређује.';

  @override
  String get epubEditSigned =>
      'Ову књигу је потписао издавач: измена би нарушила потпис.';

  @override
  String get epubEditUnsupportedZip =>
      'Датотека ове књиге је направљена тако да не може безбедно да се '
      'препише.';

  @override
  String get epubEditNotABook => 'Ова датотека није EPUB књига.';

  @override
  String get epubEditUnreadable =>
      'Ова књига није могла да се прочита ради провере.';

  @override
  String epubEditLocked(String reason) => 'Само за читање: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Ово поглавље не може да се уређује: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Нема измена'
      : count % 10 == 1 && count % 100 != 11
      ? 'Измењено: $count пасус'
      : 'Измењено: $count пасуса';

  @override
  String get epubEditDraftKept => 'Нацрт је сачуван на овом уређају';

  @override
  String epubEditStrip(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Несачувано: $count пасус'
      : 'Несачувано: $count пасуса';

  @override
  String get epubEditStripMerged =>
      'Књига је измењена након што сте написали ове измене. Примењене су '
      'поново тамо где је текст исти.';

  @override
  String get epubEditContinue => 'Настави уређивање';

  @override
  String get epubEditDiscard => 'Одбаци';

  @override
  String get epubEditDiscardTitle => 'Одбацити измене?';

  @override
  String get epubEditDiscardBody =>
      'Несачуване измене ове књиге биће изгубљене. Ово не може да се поништи.';

  @override
  String epubEditUnplacedBanner(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count ваш пасус није могао да буде смештен у измењену књигу'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count ваша пасуса нису могла да буду смештена у измењену књигу'
      : '$count ваших пасуса није могло да буде смештено у измењену књигу';

  @override
  String get epubEditShow => 'Прикажи';

  @override
  String get epubEditUnplacedTitle => 'Пасуси који нису могли да буду смештени';

  @override
  String get epubEditUnplacedBody =>
      'Књига је измењена након што сте их написали. Чувају се овде док их не '
      'сместите на право место или не одбаците.';

  @override
  String get epubEditCopy => 'Копирај';

  @override
  String get epubEditDismiss => 'Одбаци';

  @override
  String get epubEditBookChanged =>
      'Књига је измењена на диску откако је отворена. Поново се чита.';

  @override
  String get epubEditLoadFailed =>
      'Ово поглавље није могло да се отвори за уређивање.';

  @override
  String epubEditEditorLabel(String chapter) => 'Уређивање: $chapter';

  @override
  String get epubEditLineBreak => 'Прелом реда у пасусу';

  @override
  String get epubEditNewParagraph => 'Нов пасус';

  @override
  String get epubEditLeaveTitle => 'Изаћи са несачуваним изменама?';

  @override
  String get epubEditLeaveBody =>
      'Ваше измене још нису сачуване у књизи. Задржите их као нацрт на овом '
      'уређају да бисте наставили касније или их одбаците: то не може да се '
      'поништи.';

  @override
  String get epubEditLeaveKeep => 'Задржи нацрт и изађи';

  @override
  String get epubEditPreviousChange => 'Претходна измена';

  @override
  String get epubEditNextChange => 'Следећа измена';

  @override
  String get epubEditNoChangeToShow =>
      'У тексту нема шта да се прикаже: преостале измене су пасуси које сте '
      'уклонили.';

  @override
  String get epubEditReadTooltip =>
      'Назад на читање. Ваше измене остају као нацрт на овом уређају.';

  @override
  String get epubEditSaveTooltip =>
      'Прегледајте измене, па их сачувајте у књизи';

  @override
  String get epubEditCancelTooltip =>
      'Изађите из уређивача. Ако има измена, ви бирате шта ће бити с њима.';

  @override
  String get epubReplaceTitle => 'Замени у књизи';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Резултати: $hits · поглавља: $chapters';

  @override
  String epubReplaceChosen(int count) => 'изабрано: $count';

  @override
  String get epubReplaceChooseAll => 'Изабери све резултате';

  @override
  String get epubReplaceScope =>
      'Претражују се наслови, пасуси, ставке листе, цитати и фусноте; табеле '
      'и кôд не.';

  @override
  String epubReplaceButton(int count) => 'Замени изабране ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ постаје „$after“';

  @override
  String epubReplaceDone(int count) => 'Замењено: $count.';

  @override
  String epubReplaceLeft(int count) => 'Није замењено: $count';

  @override
  String get epubReplaceWhyLocked => 'у тексту који не може да се уређује';

  @override
  String get epubReplaceWhyChanged => 'текст се у међувремену променио';

  @override
  String get epubReplaceWhyEmpties => 'од пасуса не би остало ништа';

  @override
  String get epubReplaceWhyLink => 'веза би остала без текста';

  @override
  String get epubReplaceWhyUnwritable => 'речи тамо не могу да се упишу';

  @override
  String get epubReplaceWhyUnopened => 'поглавље није могло да се отвори';

  @override
  String get epubLockBytes =>
      'његов текст не може да се упише назад бајт по бајт';

  @override
  String get epubLockNotXml => 'поглавље није исправно формирано';

  @override
  String get epubLockNoBody => 'поглавље нема тело';

  @override
  String get epubLockNotTraced => 'његово место у књизи није могло да се нађе';

  @override
  String get epubLockSeveralElements =>
      'састоји се од неколико елемената књиге';

  @override
  String get epubLockMergedCells => 'табела са спојеним ћелијама';

  @override
  String get epubLockNestedTable => 'табела унутар табеле';

  @override
  String get epubLockUnevenRows =>
      'табела чији редови имају различит број ћелија';

  @override
  String get epubLockSvg => 'векторски цртеж';

  @override
  String get epubLockFormula => 'формула';

  @override
  String get epubLockForeign => 'садржи елемент који текст не може да задржи';

  @override
  String get epubLockMissingPicture => 'слика коју књига нема';

  @override
  String get epubLockCode => 'кôд';

  @override
  String get epubLockTerm => 'појам са листе дефиниција';

  @override
  String get epubLockCallout => 'истакнуто поље или дијаграм';

  @override
  String get epubLockTextAfterList => 'речи иза угнежђене листе';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML блок';

  @override
  String get epubLockLinkDefinition => 'дефиниција везе';

  @override
  String get epubLockColumns => 'колоне';

  @override
  String get epubLockAppBlock => 'блок који књига не може да садржи';

  @override
  String get epubLockContents => 'садржај књиге';

  @override
  String epubFailNotStorable(String what) =>
      'Књига не може да сачува ово: $what.';

  @override
  String get epubFailNoteAdded =>
      'Фуснота не може да се дода: фусноте поглавља припадају књизи.';

  @override
  String get epubFailNoteStillCited =>
      'Текст фусноте је уклоњен док га поглавље још увек наводи.';

  @override
  String get epubFailDanglingNote =>
      'Постоји упућивање на фусноту која не постоји.';

  @override
  String get epubFailTableColumns =>
      'Колоне табеле не могу да се додају нити да се уклоне.';

  @override
  String get epubFailTableAlignment =>
      'Колонама табеле не може да се зада поравнање.';

  @override
  String get epubFailTaskBox =>
      'Ставци листе не може да се дода нити да се уклони поље за потврду.';

  @override
  String get epubFailKindChange =>
      'Блок не може да се претвори у блок ове врсте.';

  @override
  String get epubFailNoPlace => 'У поглављу нема места за овај блок.';

  @override
  String get epubFailFormatting =>
      'Форматирање овог пасуса не може да се промени.';

  @override
  String get epubFailRunsMerge =>
      'Уклањањем би се текст са обе стране спојио у један пасус.';

  @override
  String get epubFailItemShape =>
      'Ставка листе или фуснота може да садржи само један блок.';

  @override
  String get epubFailEmptyChapter => 'Поглавље би остало без текста.';

  @override
  String get epubFailUnreadable =>
      'Блок књиге није могао безбедно да се прочита.';

  @override
  String get epubFailMismatch =>
      'Поглавље не би могло да се прочита онако како је написано.';

  @override
  String get epubFailMalformed => 'Поглавље не би било исправно формирано.';

  @override
  String get epubEditElsewhere => 'Ова књига се уређује на другом месту.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      count % 10 == 1 && count % 100 != 11
      ? 'У „$book“ измењено: $count пасус'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'У „$book“ измењено: $count пасуса'
      : 'У „$book“ измењено: $count пасуса';

  @override
  String get epubReviewWorking => 'Читање ваших измена…';

  @override
  String get epubReviewKindChanged => 'Измењено';

  @override
  String get epubReviewKindReformatted => 'Измењено форматирање';

  @override
  String get epubReviewKindAdded => 'Додато';

  @override
  String get epubReviewKindRemoved => 'Уклоњено';

  @override
  String get epubReviewKindMoved => 'Премештено';

  @override
  String get epubReviewBefore => 'Пре';

  @override
  String get epubReviewAfter => 'После';

  @override
  String get epubReviewUndo => 'Поништи ову измену';

  @override
  String epubReviewHintFollow(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Ажурира се $count ознака у вашим белешкама'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Ажурирају се $count ознаке у вашим белешкама'
      : 'Ажурира се $count ознака у вашим белешкама';

  @override
  String epubReviewHintLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count ознака остаје у својој белешци, али у књизи за њу више нема '
            'места'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count ознаке остају у својим белешкама, али у књизи за њих више '
            'нема места'
      : '$count ознака остаје у својим белешкама, али у књизи за њих више '
            'нема места';

  @override
  String epubReviewHighlights(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count истакнути део прати текст'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count истакнута дела прате текст'
      : '$count истакнутих делова прати текст';

  @override
  String epubReviewAnnotations(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count анотација прати текст'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count анотације прате текст'
      : '$count анотација прати текст';

  @override
  String epubReviewBookmarks(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count обележивач прати текст'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count обележивача прате текст'
      : '$count обележивача прати текст';

  @override
  String epubReviewLinks(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Ажурира се $count веза ка овој књизи'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Ажурирају се $count везе ка овој књизи'
      : 'Ажурира се $count веза ка овој књизи';

  @override
  String epubReviewLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count одломак више нема места у књизи. Његово истицање остаје у '
            'белешци.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count одломка више немају места у књизи. Њихова истицања остају у '
            'белешкама.'
      : '$count одломака више нема места у књизи. Њихова истицања остају у '
            'белешкама.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count цитат који сте изменили у белешкама остаје какав јесте.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count цитата које сте изменили у белешкама остају каква јесу.'
      : '$count цитата које сте изменили у белешкама остаје како јесте.';

  @override
  String epubReviewUnread(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count белешку није било могуће прочитати. Покушаће се поново при '
            'чувању.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count белешке није било могуће прочитати. Покушаће се поново при '
            'чувању.'
      : '$count белешки није било могуће прочитати. Покушаће се поново при '
            'чувању.';

  @override
  String get epubReviewTrash =>
      'Књига каква је била иде у кош, одакле можете да је вратите.';

  @override
  String epubReviewSyncSize(String size) =>
      'Синхронизација ће поново послати целу датотеку ($size).';

  @override
  String get epubReviewNoTrash =>
      'Кош је искључен: нема пута назад до књиге каква је била.';

  @override
  String get epubReviewNoTrashConfirm => 'Сачувај без повратка';

  @override
  String get epubReviewCannot => 'Овај пасус не може да се упише';

  @override
  String get epubReviewGoTo => 'Иди на пасус';

  @override
  String get epubReviewSave => 'Сачувај у књигу';

  @override
  String get epubReviewDiscardAll => 'Одбаци све';

  @override
  String get epubReviewKeepWriting => 'Настави писање';

  @override
  String get epubCoverMenu => 'Постави насловну страну…';

  @override
  String get epubCoverTitle => 'Постави насловну страну';

  @override
  String get epubCoverCurrent => 'Тренутна насловна страна';

  @override
  String get epubCoverNew => 'Нова насловна страна';

  @override
  String get epubCoverChoose => 'Изабери слику…';

  @override
  String get epubCoverFromLibrary => 'Из библиотеке…';

  @override
  String get epubCoverPaste => 'Налепи слику';

  @override
  String get epubCoverLink => 'Адреса слике';

  @override
  String get epubCoverClipboardEmpty => 'У остави нема слике.';

  @override
  String get epubCoverNotAPicture =>
      'Ово није слика коју Niman може да прочита.';

  @override
  String get epubCoverTooLarge => 'Ова слика је превелика.';

  @override
  String get epubRewriteUnsaved =>
      'Ова књига се уређује или има несачуване измене. Сачувајте их или '
      'одбаците, па покушајте поново.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Књига се у међувремену променила на диску и ништа није уписано. '
      'Покушајте поново.';

  @override
  String get epubCoverSet => 'Насловна страна је постављена.';

  @override
  String get epubCoverSetTrash =>
      'Насловна страна је постављена. Књига каква је била налази се у смећу.';

  @override
  String get epubDetailsMenu => 'Уреди детаље…';

  @override
  String get epubDetailsTitle => 'Уреди детаље';

  @override
  String get epubDetailsTitleMissing => 'Књига мора имати наслов.';

  @override
  String get epubDetailsAddAuthor => 'Додај аутора';

  @override
  String get epubDetailsSortedAs => 'Сортирано као';

  @override
  String get epubDetailsNumber => 'Број';

  @override
  String get epubDetailsNumberWrong => 'Упишите број, на пример 3 или 2.5.';

  @override
  String get epubDetailsYear => 'Година';

  @override
  String get epubDetailsYearWrong => 'Упишите годину цифрама, на пример 1923.';

  @override
  String get epubDetailsPublisher => 'Издавач';

  @override
  String get epubDetailsLanguageWrong =>
      'Упишите код језика, на пример sr, en или pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Идентификатор: $id';

  @override
  String get epubDetailsSubjects => 'Теме';

  @override
  String get epubDetailsAddSubject => 'Додај тему';

  @override
  String get epubDetailsDescriptionNote =>
      'Овај опис има обликовање које се губи ако га промените.';

  @override
  String get epubDetailsSavedTrash =>
      'Сачувано у књизи. Књига каква је била налази се у смећу.';

  @override
  String get epubContentsDamaged =>
      'Садржај ове књиге је у датотеци са грешкама и не може да се уређује.';

  @override
  String get epubContentsEdit => 'Уреди садржај';

  @override
  String get epubContentsNone => 'Ова књига нема садржај.';

  @override
  String get epubContentsAddHere => 'Додај ставку овде';

  @override
  String get epubContentsFind => 'Пронађи наслове у тексту';

  @override
  String get epubContentsNoHeadings =>
      'У тексту нема наслова којих већ нема у садржају.';

  @override
  String get epubContentsNote =>
      'Уклањање ставке не уклања поглавље: текст, истакнути делови и везе '
      'остају где јесу.';

  @override
  String get epubContentsNotShown =>
      'Не приказује се при читању: нема наслов или нема шта да отвори.';

  @override
  String get epubContentsFromText => 'Из текста';

  @override
  String get epubContentsDiffers =>
      'Ова књига има два садржаја, за новије и за старије читаче, и не слажу '
      'се. Када се сачувају, биће исти.';

  @override
  String get epubContentsOnlyStart =>
      'У овом поглављу ништа не може да се означи, па ставка отвара његов '
      'почетак.';

  @override
  String get epubContentsEmpty => 'Садржај мора да има бар једну ставку.';

  @override
  String epubContentsLevel(int level) => 'Ниво $level';

  @override
  String get shelfDescriptionMore => 'Прикажи више';

  @override
  String get shelfDescriptionLess => 'Прикажи мање';

  @override
  String get epubReviewUnplacedNote => 'Није смештено: остаје у вашем нацрту';

  @override
  String get epubReviewEmpty => 'Нема шта да се сачува.';

  @override
  String get epubReviewBroken => 'Измене није било могуће прегледати.';

  @override
  String get epubReviewBrokenChanged =>
      'Књига је измењена на диску. Вратите се у уређивач: књига ће се поново '
      'прочитати.';

  @override
  String get epubSaving => 'Чување…';

  @override
  String get epubSaved => 'Сачувано у књизи.';

  @override
  String get epubSaveChanged =>
      'Књига је измењена на диску док сте писали. Ваше измене су примењене на '
      'њен нови текст: прегледајте их и поново сачувајте.';

  @override
  String get epubSaveUnverified =>
      'Нова књига се није поклапала са старом, па ништа није измењено.';

  @override
  String get epubSaveRefused =>
      'Ова књига више не може да се уређује, па ништа није измењено.';

  @override
  String get epubSaveUnwritable =>
      'Књигу није било могуће записати: нема места или дозволе. Ништа није '
      'измењено.';

  @override
  String get epubSaveStale =>
      'Текст се променио док су се измене проверавале. Прегледајте их и '
      'поново сачувајте.';

  @override
  String epubSavedNotesFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Књига је сачувана, али $count белешку није било могуће ажурирати.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Књига је сачувана, али $count белешке није било могуће ажурирати.'
      : 'Књига је сачувана, али $count белешки није било могуће ажурирати.';

  @override
  String get epubSaveTryAgain => 'Покушај поново';

  @override
  String get epubSaveUnexpected =>
      'Књигу није било могуће сачувати. Ништа није измењено; детаљи су у '
      'дневнику.';

  @override
  String get epubShowControlsHint => 'Прикажи контроле';
  @override
  String get epubStatusClockTitle => 'Време на целом екрану';
  @override
  String get epubStatusBatteryTitle => 'Батерија на целом екрану';
  @override
  String get epubStatusSubtitle => 'Док читате књигу на целом екрану';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Читај наглас';
  @override
  String get readAloudFromHere => 'Читај наглас одавде';
  @override
  String get readAloudStop => 'Заустави читање';
  @override
  String get readAloudPrevious => 'Претходни пасус';
  @override
  String get readAloudNext => 'Следећи пасус';
  @override
  String get readAloudPause => 'Пауза';
  @override
  String get readAloudResume => 'Настави';
  @override
  String readAloudSpeed(String speed) => 'Брзина $speed';
  @override
  String get readAloudSpeedTitle => 'Брзина';
  @override
  String get readAloudVoice => 'Глас';
  @override
  String get readAloudVoiceTitle => 'Глас и брзина';
  @override
  String readAloudVoiceNumber(int n) => 'Глас $n';
  @override
  String get readAloudDefault => 'Подразумевани глас';
  @override
  String get readAloudLanguage => 'Језик';
  @override
  String get readAloudFromBook => 'из књиге';
  @override
  String get readAloudOnDevice => 'на уређају';
  @override
  String get readAloudNeedsNetwork => 'треба мрежу';
  @override
  String readAloudListen(String voice) => 'Послушај: $voice';
  @override
  String get readAloudSettings => 'Подешавања претварања текста у говор';
  @override
  String get readAloudBackToVoice => 'Назад на глас';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · пасус $paragraph од $paragraphs';
  @override
  String get readAloudPaused => 'Паузирано';
  @override
  String get readAloudDeviceVoice => 'глас уређаја';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Нема гласа за језик $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ова књига је на језику $language, али уређај нема глас за њега. Можете '
      'га инсталирати у системским подешавањима претварања текста у говор или '
      'књигу читати подразумеваним гласом.';
  @override
  String get readAloudUseDefault => 'Користи подразумевани глас';
  @override
  String get readAloudInstallVoice => 'Инсталирај глас';
  @override
  String get readAloudSample => 'Овако чита овај глас.';
  @override
  String get readAloudChannel => 'Читање наглас';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Формат везе';
  @override
  String get linkTypeSubtitle => 'Шта тастер за везе у уредитељу уметне';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Ажурирај везе након преименовања или премештања';
  @override
  String get linkUpdateSubtitle =>
      'Шта се дешава са везама ка белешци или фасцикли која је преименована '
      'или премештена';
  @override
  String get linkUpdateAutomatic => 'Аутоматски';
  @override
  String get linkUpdateAsk => 'Питај сваки пут';
  @override
  String get linkUpdateNever => 'Никада';
  @override
  String get linkUpdateAskTitle => 'Ажурирати везе?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Белешке које упућују на премештено: $notes. Ажурирати њихове везе?';
  @override
  String get linkUpdateConfirm => 'Ажурирај';
  @override
  String get linkUpdateKeep => 'Остави како јесте';
  @override
  String get newItemLocationTitle => 'Нове белешке и фасцикле иду у';
  @override
  String get newItemLocationRoot => 'Корен библиотеке';
  @override
  String get newItemLocationOpenNote => 'Фасцикла отворене белешке';
  @override
  String get indentWidthTitle => 'Ширина уступа';
  @override
  String get indentWidthSubtitle =>
      'Размака који се додаје по нивоу уступа у уредитељу';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Језик';
  @override
  String get languageSubtitle => 'Језик текста саме апликације';
  @override
  String get languageSystem => 'Систем';
  @override
  String get weekStartTitle => 'Prvi dan u nedelji';
  @override
  String get weekStartSubtitle =>
      'Kojim danom kalendari počinju nedelju. Podrazumevano sistemski; dan '
      'izabran ovde važi na svakom uređaju biblioteke.';
  @override
  String get weekStartSystem => 'Sistem';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Додај ставку';
  @override
  String get listAddTooltip => 'Додај ставку';
  @override
  String get listEmpty => 'Још нема ставки';
  @override
  String get listDragHandleLabel => 'Преређуј ставку';
  @override
  String get shoppingListName => 'Листа за куповину';
  @override
  String get checklistName => 'Контролна листа';
  @override
  String get shoppingQuantityLabel => 'Количина';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Још нема снимака';
  @override
  String get audioRecord => 'Сними';
  @override
  String get audioStop => 'Заустави';
  @override
  String get audioPlay => 'Пусти';
  @override
  String get audioDelete => 'Обриши снимак';
  @override
  String get audioImport => 'Увези аудио фајл';
  @override
  String get audioRecording => 'Снимање…';
  @override
  String get audioPermissionDenied =>
      'Дозвола за микрофон је одбијена — потребна је за снимање.';
  @override
  String get newAudioNoteTitle => 'Нова гласовна белешка';
  @override
  String get newAudioNoteDefault => 'Мој снимак';
  @override
  String get showAudioTooltip => 'Прикажи снимке';
  @override
  String get audioMessageHint => 'Напишите белешку…';
  @override
  String get audioSend => 'Пошаљи';
  @override
  String get audioRename => 'Промени име снимка';
  @override
  String get audioDescriptionHint => 'Опишите овај снимак…';
  @override
  String get audioEditDescription => 'Уреди опис';
  @override
  String get audioCopyDescription => 'Копирај опис';
  @override
  String get audioDescriptionCopied => 'Опис је копиран';
  @override
  String get audioDeleteNote => 'Обриши белешку';
  @override
  String get audioEditNote => 'Уреди белешку';
  @override
  String get audioPause => 'Пауза';
  @override
  String get audioSpeed => 'Брзина репродукције';
  @override
  String get audioEditTitle => 'Уреди наслов';
  @override
  String get audioTitleHint => 'Наслов овог снимка…';
  @override
  String audioUntitled(int n) => 'Снимак $n';
  @override
  String get audioMoreActions => 'Још радњи';
  @override
  String get audioDiscardRecording => 'Одбаци снимак';
  @override
  String get audioPauseRecording => 'Паузирај снимање';
  @override
  String get audioResumeRecording => 'Настави снимање';
  @override
  String get audioRecordingPaused => 'Паузирано';
  @override
  String get audioSavingRecording => 'Чување…';

  @override
  String get audioSlideUpToLock => 'Повуците нагоре да закључате';
  @override
  String get audioPlayFailed => 'Звук није могао да се пусти';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Брза белешка';
  @override
  String get trayOpen => 'Отвори Niman';
  @override
  String get trayQuit => 'Изађи';
  @override
  String get closeToTrayTitle => 'Затвори у траку обавештења';
  @override
  String get closeToTraySubtitle =>
      '× прозора скрива Niman и оставља га покренутим, па подсетници и даље '
      'долазе. Излази се из менија иконе.';
  @override
  String get shortcutNewTodo => 'Нов задатак';
  @override
  String get shortcutNewNote => 'Нова белешка';
  @override
  String get shortcutNewList => 'Нов списак';
  @override
  String get shortcutNewAudio => 'Нова гласовна белешка';
  @override
  String get shortcutToggleSidebar => 'Прикажи или сакриј стабло датотека';
  @override
  String get shortcutCloseTab => 'Затвори тренутну белешку';
  @override
  String get shortcutReopenTab => 'Поново отвори затворену картицу';
  @override
  String get shortcutNextTab => 'Следећа отворена белешка';
  @override
  String get shortcutPreviousTab => 'Претходна отворена белешка';
  @override
  String get shortcutNoteBack => 'Назад';
  @override
  String get shortcutNoteForward => 'Напред';
  @override
  String get shortcutEditorSection => 'У уредитељу';
  @override
  String get shortcutFormatSection => 'Обликовање';
  @override
  String get shortcutCursorSection => 'Курсор и избор';
  @override
  String get cursorWordLeft => 'Реч улево';
  @override
  String get cursorWordRight => 'Реч удесно';
  @override
  String get cursorRowStart => 'Почетак приказаног реда';
  @override
  String get cursorRowEnd => 'Крај приказаног реда';
  @override
  String get cursorLineStart => 'Почетак реда';
  @override
  String get cursorLineEnd => 'Крај реда';
  @override
  String get cursorNoteStart => 'Почетак белешке';
  @override
  String get cursorNoteEnd => 'Крај белешке';
  @override
  String get cursorParagraphUp => 'Претходни пасус';
  @override
  String get cursorParagraphDown => 'Следећи пасус';
  @override
  String get cursorPageUp => 'Страна горе';
  @override
  String get cursorPageDown => 'Страна доле';
  @override
  String get cursorDeleteWordBefore => 'Обриши реч испред';
  @override
  String get cursorDeleteWordAfter => 'Обриши реч иза';
  @override
  String get cursorDeleteToLineStart => 'Обриши до почетка реда';
  @override
  String get cursorDeleteToLineEnd => 'Обриши до краја реда';
  @override
  String cursorSelect(String what) => 'Изабери: $what';
  @override
  String get shortcutFind => 'Претрага';
  @override
  String get shortcutReplace => 'Пронађи и замени';
  @override
  String get shortcutSavingNote =>
      'Измене се аутоматски сачувају, па нема пречице за чување.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Учитавање…';
  @override
  String get noteStatusSaving => 'Чување…';
  @override
  String get noteStatusUnsaved => 'Несачувано';
  @override
  String get noteStatusSaved => 'Сачувано';
  @override
  String get noteStatusError => 'Грешка';
  @override
  String get noteStatusSaveFailed => 'Није сачувано · покушај поново';
  @override
  String get noteSaveFailedSnack =>
      'Белешка није могла да се сачува. Niman ће покушати поново.';
  @override
  String get noteStatusGone => 'Нема на диску · сачувај поново';
  @override
  String get noteGoneSnack =>
      'Ове белешке више нема на диску. Њен текст је сачуван овде — '
      'додирните статус да је поново сачувате.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Није могуће сачувати „$name“. Њен текст је сачуван у меморији.';
  @override
  String get noteChangedOnDisk =>
      'Други програм је променио ову белешку. Та верзија је сачувана у '
      'историји.';
  @override
  String get noteNotText =>
      'Ова датотека није текстуална белешка, па је '
      'Niman не може приказати овде.';
  @override
  String get noteReadAsWindows1252 =>
      'Ова датотека није у UTF-8, па је прочитана као Windows-1252. Приликом '
      'чувања биће записана у UTF-8.';
  @override
  String get noteLoadFailed => 'Ова белешка није могла да се отвори.';
  @override
  String get noteLoadMissing => 'Датотеке ове белешке више нема на диску.';
  @override
  String get noteLoadDenied => 'Niman нема дозволу да чита ову белешку.';
  @override
  String get noteLoadLocked =>
      'Други програм користи ову белешку. Покушајте поново за тренутак.';
  @override
  String wordCount(int count) =>
      count % 10 == 1 && count % 100 != 11 ? '$count реч' : '$count речи';
  @override
  String wordGoalTooltip(int count, int goal) => 'Циљ речи: $count / $goal';
  @override
  String get outlineTooltip => 'Садржај';
  @override
  String get outlineNoHeadings => 'Нема наслова';
  @override
  String get outlineNoTitle => '(без наслова)';

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  @override
  String get toolbarBold => 'Подебљано';
  @override
  String get toolbarItalic => 'Курсиво';
  @override
  String get toolbarStrikethrough => 'Пречртано';

  @override
  String get toolbarHighlight => 'Истакнуто';
  @override
  String get toolbarSuperscript => 'Суперскрипт';
  @override
  String get toolbarUnderline => 'Подвучено';
  @override
  String get toolbarLink => 'Веза';
  @override
  String get toolbarCode => 'Блок кода';
  @override
  String get toolbarImage => 'Уметни слику';
  @override
  String get toolbarTable => 'Табела';

  @override
  String get toolbarColumns => 'Колоне';

  @override
  String get columnsLeft => 'Лева колона';

  @override
  String get columnsRight => 'Десна колона';
  @override
  String get tableRow => 'Ред';
  @override
  String get tableColumn => 'Колона';
  @override
  String get tableAddRowAbove => 'Уметни ред изнад';
  @override
  String get tableAddRowBelow => 'Уметни ред испод';
  @override
  String get tableMoveRowUp => 'Помери ред горе';
  @override
  String get tableMoveRowDown => 'Помери ред доле';
  @override
  String get tableDuplicateRow => 'Дуплирај ред';
  @override
  String get tableDeleteRow => 'Обриши ред';
  @override
  String get tableAddColumnLeft => 'Уметни колону лево';
  @override
  String get tableAddColumnRight => 'Уметни колону десно';
  @override
  String get tableMoveColumnLeft => 'Помери колону лево';
  @override
  String get tableMoveColumnRight => 'Помери колону десно';
  @override
  String get tableAlignLeft => 'Поравнај лево';
  @override
  String get tableAlignCenter => 'Центрирај';
  @override
  String get tableAlignRight => 'Поравнај десно';
  @override
  String get tableDuplicateColumn => 'Дуплирај колону';
  @override
  String get tableDeleteColumn => 'Обриши колону';
  @override
  String get tableSortAscending => 'Сортирај по колони (А → Ш)';
  @override
  String get tableSortDescending => 'Сортирај по колони (Ш → А)';
  @override
  String get tableAddRow => 'Додај ред';
  @override
  String get tableAddColumn => 'Додај колону';
  @override
  String get cheatsheetTitle => 'Подсетник за Markdown';
  @override
  String get cheatsheetCopy => 'Копирај';
  @override
  String get cheatsheetCopied => 'Копирано';
  @override
  String get copyCode => 'Kopiraj kod';
  @override
  String get codeCopied => 'Kod je kopiran';
  @override
  String get cheatsheetInsert => 'Уметни у белешку';
  @override
  String get cheatHeadings => 'Наслови';
  @override
  String get cheatEmphasis => 'Подебљано, курзив, прецртано';
  @override
  String get cheatHtmlFormats => 'Подвучено, експонент, индекс';
  @override
  String get cheatLists => 'Листе';
  @override
  String get cheatChecklists => 'Контролне листе';
  @override
  String get cheatQuotes => 'Цитати';

  @override
  String get cheatCallouts => 'Истакнути блокови';
  @override
  String get cheatLinks => 'Везе';
  @override
  String get cheatWikilinks => 'Везе ка белешкама';
  @override
  String get cheatEmbeds => 'Слике и уграђивања';
  @override
  String get cheatTags => 'Ознаке';
  @override
  String get cheatInlineCode => 'Кôд у реченици';
  @override
  String get cheatCodeBlocks => 'Блокови кôда';
  @override
  String get cheatMath => 'Математика';
  @override
  String get cheatTables => 'Табеле';

  @override
  String get cheatColumns => 'Колоне';
  @override
  String get cheatFootnotes => 'Фусноте';
  @override
  String get cheatRule => 'Хоризонтална линија';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'ЕПУБ метаподаци';
  @override
  String get cheatTemplates => 'Чувари места у шаблонима';
  @override
  String get menuAddLink => 'Додај везу';
  @override
  String get menuAddExternalLink => 'Додај спољну везу';
  @override
  String get menuOpenLink => 'Отвори везу';
  @override
  String get menuCopyLink => 'Копирај везу';
  @override
  String get menuFormat => 'Формат';
  @override
  String get menuParagraph => 'Пасус';
  @override
  String get menuInsert => 'Уметни';
  @override
  String get menuBody => 'Обичан текст';
  @override
  String get formatSubscript => 'Индекс';
  @override
  String get formatInlineCode => 'Кôд';
  @override
  String get insertFootnote => 'Фуснота';
  @override
  String get insertCallout => 'Истакнути блок';
  @override
  String get insertRule => 'Хоризонтална линија';
  @override
  String get insertCodeBlock => 'Блок кôда';
  @override
  String get insertMathBlock => 'Математички блок';
  @override
  String get menuHeadingWord => 'Наслов';
  @override
  String get toolbarHeading => 'Наслов';
  @override
  String get toolbarList => 'Списак';
  @override
  String get toolbarOrderedList => 'Бројчани списак';
  @override
  String get toolbarChecklist => 'Контролна листа';
  @override
  String get toolbarQuote => 'Цитат';
  @override
  String get toolbarIndent => 'Устави';
  @override
  String get toolbarOutdent => 'Смањи уступа';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Алати';
  @override
  String get formatPanelOpen => 'Панел за форматирање';
  @override
  String get toolbarInlineMath => 'Формула у реду';
  @override
  String get toolbarEmbedNote => 'Угради белешку';
  @override
  String get formatPanelBack => 'Назад на тастатуру';
  @override
  String get formatPanelBody => 'Текст';
  @override
  String get formatPanelImage => 'Слика';
  @override
  String get formatPanelNoImage => 'Ван библиотеке нема где да се копира слика';
  @override
  String get editorToolsTitle => 'Алати уређивача';
  @override
  String get toolCountListTitle => 'Преброј листу';
  @override
  String get toolCountListSubtitle =>
      'Сабира оно што редови наводе, као листу са квачицама';
  @override
  String get toolCountListNeedsList => 'Ова белешка нема листу за бројање';
  @override
  String get tallySourceLabel => 'Листа';
  @override
  String get tallyCutLabel => 'Читај сваки ред као';
  @override
  String get tallyCutDash => 'Име - вредности';
  @override
  String get tallyCutColon => 'Име: вредности';
  @override
  String get tallyCutCommas => 'Вредности одвојене зарезом';
  @override
  String get tallyCutWhole => 'Цео ред као једна вредност';
  @override
  String get tallySortLabel => 'Редослед';
  @override
  String get tallySortCount => 'Највише прво';
  @override
  String get tallySortAlphabetical => 'Азбучно';
  @override
  String get tallySortFirstSeen => 'Како су наведени';
  @override
  String get tallyInsert => 'Уметни';
  @override
  String get tallyUpdate => 'Ажурирај';
  @override
  String get tallyNothingToCount => 'Овде нема шта да се броји';
  @override
  String get headingDialogTitle => 'Ниво наслова';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Уредитељска трака';
  @override
  String get toolbarSettingsHint =>
      'Превуците за преуређивање; око приказује или сакрива тастер.';
  @override
  String get toolbarShowButton => 'Прикажи';
  @override
  String get toolbarHideButton => 'Сакриј';
  @override
  String get toolbarResetOrder => 'Врати основно';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Прикажи преглед';
  @override
  String get showEditorTooltip => 'Прикажи уредитељ';
  @override
  String get noteModeEdit => 'Уређивање';
  @override
  String get noteModeRead => 'Читање';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Претрага белешки';
  @override
  String get searchModeWords => 'Речи';
  @override
  String get searchModeContains => 'Садржи';
  @override
  String get searchEmptyHint =>
      'Упишите за претрагу библиотеке. Додајте филтере, нпр. #означење, '
      'in:фасцикла или status:draft; дугме ? приказује синтаксу';
  @override
  String get searchTooShortHint => 'Укуцајте бар 2 знака';
  @override
  String get searchBooksTitle => 'Претражи PDF-ове и књиге';
  @override
  String get searchBooksSubtitle =>
      'У позадини чита текст PDF-ова и EPUB-ова из библиотеке како би '
      'га претрага могла пронаћи. Траје од неколико минута до '
      'неколико сати, а речи се чувају у датотеци само на овом '
      'уређају.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Прочитане књиге: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Није могуће прочитати: $count';
  @override
  String get searchBooksNone => 'У библиотеци нема PDF-ова ни EPUB-ова';
  @override
  String get searchNoMatches => 'Нема поклапања';
  @override
  String get searchLoadMore => 'Прикажи више';
  @override
  String get searchFiltersTooltip => 'Филтери';
  @override
  String get searchFilterTag => 'Означење';
  @override
  String get searchFilterFolder => 'Фасцикла';
  @override
  String get searchFilterModifiedSince => 'Измењено од';
  @override
  String get searchFilterModifiedBefore => 'Измењено пре';
  @override
  String get searchFilterCreatedSince => 'Направљено од';
  @override
  String get searchFilterCreatedBefore => 'Направљено пре';
  @override
  String get searchFilterHasLinks => 'Има везе';
  @override
  String get searchFilterHasTasks => 'Има отворене задатке';
  @override
  String get searchFilterType => 'Врста белешке';
  @override
  String get searchFilterLinksTo => 'Повезује на';
  @override
  String get searchOrderRelevance => 'Релевантност';
  @override
  String get searchHelpTitle => 'Синтакса претраге';
  @override
  String get searchHelpWords => 'Обе речи; последња и као почетак речи';
  @override
  String get searchHelpPhrase => 'Тачна фраза';
  @override
  String get searchHelpNot => 'Без речи';
  @override
  String get searchHelpOr => 'Једно или друго (OR великим словима)';
  @override
  String get searchHelpTag => 'Има означење';
  @override
  String get searchHelpField => 'Поље frontmatter (важи и status = draft)';
  @override
  String get searchHelpFolder => 'Унутар фасцикле';
  @override
  String get searchHelpDates =>
      'Измењено или направљено: година, месец или дан, уз > < >= <=';
  @override
  String get searchHelpCompare =>
      'белешке према броју или датуму у својству, и 18..30';
  @override
  String get searchHelpSort => 'редоследом својства; са минусом прво највеће';
  @override
  String get searchHelpLinks => 'Има везу на другу белешку';
  @override
  String get searchHelpType => 'Белешке те врсте';
  @override
  String get searchHelpLinksTo => 'Белешке које се повезују на белешку';
  @override
  String get searchHelpNotes =>
      'OR спаја две речи или два филтера; између речи и филтера то је само реч '
      'OR.';
  @override
  String get searchInFolderAction => 'Претражи у овој фасцикли';
  @override
  String get searchRecentTitle => 'Недавне претраге';
  @override
  String get searchSavedTitle => 'Сачуване претраге';
  @override
  String get searchRemoveRecent => 'Уклони из недавних претрага';
  @override
  String get searchSaveQuery => 'Сачувај ову претрагу';
  @override
  String get searchUnsaveQuery => 'Уклони из сачуваних претрага';
  @override
  String get searchSavedMoveToTop => 'Премести на врх';
  @override
  String get searchStop => 'Заустави';
  @override
  String searchScanning(int scanned, int total) =>
      'Претрага… $scanned од $total белешки';
  @override
  String searchShowingFirst(int shown, int total) => 'Првих $shown од $total';
  @override
  String searchTasksAndEvents(int count) => 'Задаци и догађаји · $count';
  @override
  String searchInBooks(int count) => 'У књигама · $count';
  @override
  String searchBookPage(String page) => 'Страница $page';
  @override
  String searchNotes(int count) => 'Белешке · $count';
  @override
  String searchMatches(int count) => 'Подударања: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Подударања: $count+';
  @override
  String get searchMatchesFurther => 'Подударања даље';
  @override
  String get searchLookingInIndex => 'Претрага речи у индексу…';
  @override
  String get searchInsideWords =>
      'Нема целих речи — приказана су поклапања унутар речи';
  @override
  String get searchNoWholeWords => 'Нема целих речи';
  @override
  String get searchInsideWordsScan => 'Тражи унутар речи (чита све белешке)';
  @override
  String searchDidYouMean(String text) => 'Да ли сте мислили $text?';
  @override
  String searchGoal(String scope) => 'Циљ: $scope';

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  @override
  String get replaceTooltip => 'Замени…';
  @override
  String get replaceInNoteAction => 'Замени у овој белешци…';
  @override
  String get replaceInThisNote => 'Замени у овој белешци';
  @override
  String get replaceWithLabel => 'Замени са';
  @override
  String get replaceCaseSensitive => 'Разликуј велика и мала слова';
  @override
  String get replaceWholeWordsHint =>
      'само тачна поклапања целих речи се замењују';
  @override
  String get replaceConfirm => 'Замени';
  @override
  String get replaceCancel => 'Затвори';
  @override
  String get replaceUnavailable => 'Замена тренутно није доступна';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'замењује се свако појављивање текста, и унутар речи';
  @override
  String get replaceRegexHint => r'израз се чита ред по ред; $1 умеће групу';
  @override
  String replaceRegexInvalid(String message) => 'Неважећи израз: $message';

  @override
  String get replaceRegexEmpty =>
      'Израз може да се поклапа са празним текстом и мењао би свуда: нека се '
      'поклапа са неким текстом';
  @override
  String replaceScopeCapped(int count) =>
      'у првих $count пронађених белешки: преглед ту стаје, замена обухвата '
      'сваку белешку';
  // Editor find & replace (the classic in-note bar, re_editor's find
  // controller + NimanFindPanel).
  @override
  String get findInNoteTooltip => 'Пронађи у белешци';
  @override
  String get editorFindHint => 'Пронађи';
  @override
  String get editorReplaceHint => 'Замени';
  @override
  String get editorFindCaseTooltip => 'Разликуј величину слова';
  @override
  String get editorFindWholeWordTooltip => 'Целе речи';
  @override
  String get editorFindRegexTooltip => 'Регуларни израз';
  @override
  String get editorFindInSelectionTooltip => 'У избору';
  @override
  String get editorFindPreserveCaseTooltip => 'Сачувај величину слова';
  @override
  String get editorFindInvalidPattern => 'Неисправан образац';
  @override
  String get editorFindPreviousTooltip => 'Претходно поклапање';
  @override
  String get editorFindNextTooltip => 'Следње поклапање';
  @override
  String get editorFindCloseTooltip => 'Затвори претрагу';
  @override
  String get readerFindListTooltip => 'Сва поклапања';
  @override
  String get readerContentsFilter => 'Филтрирај наслове';
  @override
  String get editorFindReplaceModeTooltip => 'Начин замене';
  @override
  String get editorReplaceOneTooltip => 'Замени ово поклапање';
  @override
  String get editorReplaceAllTooltip => 'Замени сва поклапања';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Означења';
  @override
  String get tagsTitle => 'Означења';
  @override
  String get tagsEmpty =>
      'Још нема означања — додајте #ознаку или tags у frontmatter';
  @override
  String get tagsBackTooltip => 'Назад на претрагу';
  @override
  String get tagsNotesEmpty => 'Нема белешки са овим означањем';
  @override
  String tagsNotesCapped(int limit) =>
      'Наведено је само првих $limit — претражите ознаку да сузите';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Преименуј ознаку';
  @override
  String get tagRenameField => 'Ново име';
  @override
  String tagRenameCount(int notes) => 'Биће преписано белешки: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag већ постоји: обе ознаке ће бити спојене';
  @override
  String get tagRenameMergeAction => 'Споји';
  @override
  String get tagRenameInvalid =>
      'Ознака се састоји од слова, цифара, _ и -, са / између делова';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Преименовано у #$tag у белешкама: $notes';
  @override
  String tagRenameFailed(int failed) => ' (није могуће записати: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Наслов "$from" је сада "$to": ажурирати везе у белешкама: $notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Преименовани наслови ($headings): ажурирати везе у белешкама: $notes?';
  @override
  String get headingLinksUpdate => 'Ажурирај везе';
  @override
  String headingLinksDone(int notes) => 'Везе ажуриране у белешкама: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Помени без везе';
  @override
  String get unlinkedMentionsEmpty =>
      'Ниједна друга белешка не помиње ову без везе';
  @override
  String get unlinkedMentionsLink => 'Повежи';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Веза није пронађена';
  @override
  String get headingNotFoundTitle => 'Наслов није пронађен';
  @override
  String get blockNotFoundTitle => 'Блок није пронађен';
  @override
  String get ambiguousLinkTitle => 'Више белешки поклапа';
  @override
  String get linksToNoteTitle => 'Везе ка овој белешци';
  @override
  String get linksToNoteEmpty => 'Ниједна белешка још не води овамо';
  @override
  String get linksToNoteEmbed => 'уграђена';
  @override
  String get linksToNoteFurther => 'Поменуто даље доле';
  @override
  String linksUpdating(int done, int total) =>
      'Ажурирање веза: $done од $total';
  @override
  String get openLinkFailed => 'Веза се не може отворити';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Белешка не постоји';
  @override
  String missingNoteDialogBody(String path) => 'Креирај „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Завршено';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Сви датуми';
  @override
  String get todoFilter => 'Филтер';
  @override
  String get todoNoTokens => 'Нема токена у овом списку';
  @override
  String get todoEmptyOpen => 'Још нема отворених задатака';
  @override
  String get todoEmptyFiltered => 'Нема задатака који поклапају';
  @override
  String get todoTitle => 'Задаци';
  @override
  String get todoAddTooltip => 'Додај задатак';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt формат';
  @override
  String get todoHelpTooltip => 'Помоћ о формату';
  @override
  String get todoHelpIntro =>
      'Ваши задаци један су обичан текст-фајл, један задатак по реду. '
      'Niman за вас пише синтаксу, али ништа није сакривено: можете '
      'уређивати фајл у било ком уредитељу, а Niman ће га прочитати '
      'назад.';
  @override
  String get todoHelpFilesTitle => 'Два фајла';
  @override
  String get todoHelpFilesBody =>
      'Отворени задаци стоје у todo.txt у корену библиотеке. '
      'Завршавање једнога премешта његов ред у done.txt, па todo.txt '
      'остаје кратак. Ако завршен ред опет заврши у todo.txt, Niman '
      'га архивира следећи пут када чита фајлове.';
  @override
  String get todoHelpLineTitle => 'Анатомија реда';
  @override
  String get todoHelpLineBody =>
      'Све пре описа је опционо и мора доћи у овом редоследу:';
  @override
  String get todoHelpDoneBody =>
      'Означава задатак завршеним. Niman га додаје када откукате '
      'кутију.';
  @override
  String get todoHelpPriority => '(A) до (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Приоритет. A је највиши. Приказан као значка у списку.';
  @override
  String get todoHelpDatesBody =>
      'Датум завршетка, па датум креирања. Са само једним датумом то је '
      'датум креирања, осим ако ред не почине са x.';
  @override
  String get todoHelpTokensTitle => 'Проекти, контексти и означења';
  @override
  String get todoHelpTokensBody =>
      'Биле где у опису, реч са једним од ових префикса постаје чип '
      'којим можете филтрирати. Ништа није унапред дефинисано: токен '
      'постоји чим га наведете.';
  @override
  String get todoHelpProjectBody =>
      'Одељак задатка, на пример +градња или +теза.';
  @override
  String get todoHelpContextBody =>
      'Где или како ћете га обавити, на пример @дома или @позиви.';
  @override
  String get todoHelpHashtagBody =>
      'Слободна ознака, за све што друге два не покривају.';
  @override
  String get todoHelpTagsTitle => 'Датуми и подсећања';
  @override
  String get todoHelpTagsBody =>
      'Ово су key:value ознаке. Niman их пише из дијалога задатка, '
      'и чита их где год се појаве у реду.';
  @override
  String get todoHelpDueBody =>
      'Датум доспећа. Води боју значке и филтере за доспеће.';
  @override
  String get todoHelpRemBody =>
      'Кад да се пошаље обавештење, у вашем локалном времену. Пусти '
      'се и са угашеним екраном и затвореном апликацијом.';
  @override
  String get todoHelpRemDesktop =>
      'На десктопу Niman мора да ради када дође време: подсећање се '
      'приказује док је апликација отворена, а када је затворена ништа '
      'се не пушта.';
  @override
  String get todoHelpOtherBody =>
      'Чува се тачно као што је написано, па означења из других todo.txt '
      'апликација преживљају повратак. Niman на њих не делује, rec: '
      'included: поновљиви задатак се још не понавља.';
  @override
  String get todoHelpEditTitle => 'Уређивање ван Nimana';
  @override
  String get todoHelpEditBody =>
      'Задатак који нисте додирнули врати се бајт за бајт, са свим '
      'необичним размацима. Уредите ред, па Niman преписује само тај '
      'ред у свом канонском облику, остављајући остатак фајла по стране.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Додај задатак';
  @override
  String get todoEditTitle => 'Уреди задатак';
  @override
  String get todoDescriptionHint => 'Опис';
  @override
  String get todoCancel => 'Откажи';
  @override
  String get todoSave => 'Сачувај';
  @override
  String get todoEditAction => 'Уреди';
  @override
  String get todoDeleteAction => 'Обриши';
  @override
  String get todoSetDue => 'Постави рок';
  @override
  String get todoDueTomorrow => 'Сутра';
  @override
  String get todoDueNextWeek => 'За недељу дана';
  @override
  String get todoPickDate => 'Изабери датум…';
  @override
  String get todoQuickAddHint => 'Додај задатак — +пројекат @контекст due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Закаснело';
  @override
  String get todoDueToday => 'Данас';
  @override
  String get todoDueNext7 => 'Следећих 7 дана';
  @override
  String get todoDueNoDate => 'Без датума';
  @override
  String get todoSectionLater => 'Касније';
  @override
  String todoSectionPriority(String letter) => 'Приоритет $letter';
  @override
  String get todoSectionNoPriority => 'Без приоритета';
  @override
  String get todoClearFilters => 'Очисти';
  @override
  String todoFilteredCount(int shown, int total) => '$shown од $total';
  @override
  String todoFilterActive(int count) => 'Филтер · $count';
  @override
  String todoDoneOn(String date) => 'Завршено $date';
  @override
  String get todoRowDue => 'Доспеће';
  @override
  String get todoRowDueToday => 'Доспеће данас';
  @override
  String get todoSortTooltip => 'Сортирај';
  @override
  String get todoSortDue => 'Датум доспећа';
  @override
  String get todoSortPriority => 'Приоритет';
  @override
  String get todoSortCreation => 'Датум креирања';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ниједан';
  @override
  String get todoMorePriorities => 'Више…';
  @override
  String get todoPriorityTitle => 'Приоритет';
  @override
  String get todoNoDueDate => 'Без датума доспећа';
  @override
  String get todoNoReminder => 'Без подсећања';
  @override
  String get todoAddProject => '+ Пројекат';
  @override
  String get todoAddContext => '@ Контекст';
  @override
  String get todoAddHashtag => '# Ознака';
  @override
  String get todoColumnProjects => 'Пројекти';
  @override
  String get todoColumnContexts => 'Контексти';
  @override
  String get todoColumnTags => 'Ознаке';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Подсећања о задацима';
  @override
  String get todoReminderChannelDescription =>
      'Расписани аларми за задатке са временом подсећања.';
  @override
  String get todoReminderBody => 'Подсећање о задатку';
  @override
  String get todoReminderFallbackTitle => 'Подсећање о задатку';
  @override
  String get todoReminderBlocked =>
      'Обавештења су искључена, па подсећања неће изаћи.';
  @override
  String get todoReminderBattery =>
      'Оптимизација батерије је укључена за Niman. Систем може да заспи '
      'апликацију и одбаци недовршена подсећања.';
  @override
  String get todoReminderInexact =>
      'Овај уређај не допушта прецизне аларме, па подсећање може '
      'стигнути за неколико минута касније са угашеним екраном.';
  @override
  String get reminderShowTokensTitle => 'Означења у обавештењима подсећања';
  @override
  String get reminderShowTokensSubtitle =>
      'Задржава +пројекат, @контекст и #ознаку у обавештењу. Ако је '
      'искључено, само текст задатка.';
  @override
  String get todoReminderFixAction => 'Отвори подешавања';
  @override
  String get todoReminderDismissAction => 'Одбаци';
  @override
  String get todoReminderDue => 'Доспеће';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Откажи';
  @override
  String get actionDownload => 'Преузми';
  @override
  String get actionCreate => 'Креирај';
  @override
  String get actionNew => 'Ново';
  @override
  String get actionSave => 'Сачувај';
  @override
  String get actionClear => 'Очисти';
  @override
  String get actionChoose => 'Изабери';
  @override
  String get actionDelete => 'Обриши';
  @override
  String get actionRename => 'Промени име';
  @override
  String get renameNameInvalid =>
      'Назив садржи знак који систем датотека одбија.';
  @override
  String renameNameTaken(String name) => 'Ова фасцикла већ садржи „$name”.';
  @override
  String get actionMove => 'Премести';
  @override
  String get actionDuplicate => 'Дуплирај';
  @override
  String get saveAndClose => 'Сачувај и затвори';
  @override
  String get closeUnsavedTitle => 'Несачуване измене';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '«${names.first}» има измене које још нису сачуване. '
          'Сачувати пре затварања?';
    }
    return 'У ${names.length} белешки има измена које још нису '
        'сачуване. Сачувати пре затварања?';
  }

  @override
  String get closeSaveFailed =>
      'Није могуће сачувавање; белешка је још отворена.';
  @override
  String get actionRestore => 'Врати';
  @override
  String get actionEmpty => 'Очисти';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Сакриј бочни панел';
  @override
  String get showSidebarTooltip => 'Прикажи бочни панел';
  @override
  String get windowMinimizeTooltip => 'Минимизирај';
  @override
  String get windowMaximizeTooltip => 'Максимизирај';
  @override
  String get windowRestoreTooltip => 'Врати';
  @override
  String get windowCloseTooltip => 'Затвори';
  @override
  String get tabFiles => 'Белешке';
  @override
  String get tabSearch => 'Претрага';
  @override
  String get tabSettings => 'Подешавања';
  @override
  String get quickNoteTitle => 'Брза белешка';
  @override
  String get treeEmpty => 'Још нема белешки';
  @override
  String get railHidePlace => 'Сакриј са траке';
  @override
  String get emptyLibraryTitle => 'Овде још нема ништа';
  @override
  String get emptyLibraryBody =>
      'Свака белешка је Markdown датотека у фасцикли коју сте изабрали.';
  @override
  String get emptyLibraryWrite => 'Напишите прву белешку';
  @override
  String get emptyLibraryWriteHint => 'Дајте јој име и почните да пишете';
  @override
  String get emptyLibraryImportFolderHint => 'Може и Obsidian трезор';
  @override
  String get emptyLibraryImportNotion => 'Увези из Notion-а';
  @override
  String get emptyLibraryImportNotionHint => 'Из извезене датотеке';
  @override
  String get selectANote => 'Изабери белешку';
  @override
  String get showListTooltip => 'Прикажи списак';
  @override
  String get editRawTooltip => 'Уреди сирово';

  @override
  String get sortLastModified => 'Последња измена';

  @override
  String get sortDateCreated => 'Датум креирања';

  @override
  String get sortSize => 'Величина';

  @override
  String get sortAscending => 'Растуће';

  @override
  String get sortDescending => 'Опадајуће';
  @override
  String get viewList => 'Листа';
  @override
  String get viewGrid => 'Мрежа';
  @override
  String get viewGroup => 'Приказ';
  @override
  String get folderUpTooltip => 'Горе (Alt+Горе)';
  @override
  String get breadcrumbMoreTooltip => 'Још фасцикли';
  @override
  String get libraryCrumb => 'Библиотека';
  @override
  String folderEmpty(String name) => 'У $name још нема ничега';
  @override
  String get folderEmptyHint =>
      'Додирните + да направите белешку или фасциклу.';
  @override
  String get newNoteTitle => 'Нова белешка';
  @override
  String get newItemTooltip => 'Ново';
  @override
  String get closeMenuTooltip => 'Затвори';
  @override
  String get shellActionFailed => 'Радња није довршена';
  @override
  String get newFolderTitle => 'Нова фасцикла';
  @override
  String get newNoteSameFolder => 'Нова белешка у истој фасцикли';
  @override
  String get newFromTemplateSameFolder => 'Нова из шаблона у истој фасцикли';
  @override
  String trashOriginalPath(String path) => 'било у $path';
  @override
  String get trashOriginalRoot => 'било је у корену библиотеке';
  @override
  String trashItemCount(int count) => count == 1
      ? '1 \u0441\u0442\u0430\u0432\u043a\u0430'
      : '$count \u0441\u0442\u0430\u0432\u043a\u0438';
  @override
  String get newNoteHere => 'Нова белешка овде';
  @override
  String get newAudioNoteHere => 'Нова гласовна белешка овде';
  @override
  String get newSlidesHere => 'Нова презентација овде';
  @override
  String get newFlashcardsHere => 'Нове картице овде';
  @override
  String get newFolderHere => 'Нова фасцикла овде';
  @override
  String get newListNoteTitle => 'Нова белешка-списак';
  @override
  String get newListNoteDefault => 'Мој списак';
  @override
  String get setAsQuickNote => 'Постави као брзу белешку';
  @override
  String get currentQuickNote => 'Тренутна брза белешка';
  @override
  String pinnedSectionCount(int count) => 'Прикачени · $count';
  @override
  String get templateFolderTitle => 'Фасцикла шаблона';
  @override
  String get newFromTemplateTitle => 'Ново из шаблона';
  @override
  String get newFromTemplateHere => 'Ново из шаблона овде';
  @override
  String get templateOpenFailed => 'Шаблон није могао да се отвори';
  @override
  String get templateFormTitle => 'Испуни шаблон';
  @override
  String get templateFormBacklink => 'Повезано из';
  @override
  String get templateFormNoNote => 'Без белешке';
  @override
  String get templateFormPickNote => 'Изабери белешку';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Заменска места шаблона';
  @override
  String get templateHelpSubtitle =>
      'Датум, наслов и остале вредности за попуну';
  @override
  String get quickNoteSubtitle => 'Белешка коју отвара картица брзе белешке';
  @override
  String get listFolderSubtitle => 'Нове листе задатака';
  @override
  String get templateFolderSubtitle => 'Извор за „Ново из шаблона“';
  @override
  String get attachmentsFolderSubtitle => 'Слике и звук уметнути у белешку';
  @override
  String get templateHelpIntro =>
      'Шаблон је обична белешка са рупама. Креирање белешке из њега '
      'копира њен текст и испуњује рупе.';
  @override
  String get templateHelpUnknown =>
      'Заменско место које Niman не препознаје остаје тачно као што је '
      'написано, па грешка у куцању види се у белешки уместо да тихо '
      'поједе ред.';
  @override
  String get templateHelpValuesTitle => 'Вредности';
  @override
  String get templateHelpTitleBody => 'Име под којим се белешка креира.';
  @override
  String get templateHelpDateBody =>
      'Данас, и тренутно време. Оба узимају формат: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Датум и време заједно.';
  @override
  String get templateHelpUuidBody =>
      'Свеж идентификатор, другачији на сваком појављивању.';
  @override
  String get templateHelpCounterBody =>
      'Број који се повећава по имену, и чува се кроз поновна '
      'покретања: прва белешка пише 1, следећа 2. Исто име у једној '
      'белешци пише исти број; спојите са |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Смести каричну овде када се белешка креира; сам маркер се не '
      'пише. Први маркер побеђује, без филтера, само нове белешке — и '
      'тастатура се отвара чак и када је аутофокус искључен.';
  @override
  String get templateHelpDatesTitle => 'Писање датума';
  @override
  String get templateHelpDatesBody =>
      'Ови стоје за делове датума у формату. Све остало је литерално, и '
      'текст у једним наводницима је такође литерално. Називи месеца и '
      'дана у недељи прате језик апликације.';
  @override
  String get templateHelpYear => 'година: 2026, 26';
  @override
  String get templateHelpMonth => 'месец: 03, 3, Март, Мар';
  @override
  String get templateHelpDay => 'дан: 09, 9, Понедељак, Пон';
  @override
  String get templateHelpTime => 'сати, минути, секунде';
  @override
  String get templateHelpWeek => 'ISO недеља и квартал: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Филтери';
  @override
  String get templateHelpFiltersBody =>
      'Вредности могу да прате филтери, примењени лево на десно.';
  @override
  String get templateHelpCaseBody =>
      'Велика слова, мала слова и прво слово сваке речи — реч коју сте '
      'сами писали великим словом остаје по стране.';
  @override
  String get templateHelpSlugBody =>
      'Облик текста за везе, за грађење wikilink-а.';
  @override
  String get templateHelpPadBody =>
      'Одсеци крајеве; попуни нулама до ширине; користи резерву када је '
      'вредност празна.';
  @override
  String get templateHelpShiftBody =>
      'Помери датум за дане, недеље, месеце или године — лекција '
      'следеће недеље, фајл прошлог месеца.';
  @override
  String get templateHelpSnapBody =>
      'Усклади датум на почетак или крај своје недеље, месеца или '
      'године.';
  @override
  String get templateHelpAskTitle => 'Нешто вас пита';
  @override
  String get templateHelpAskBody =>
      'Форма се појављује пре креирања белешке, једно поље по питању — '
      'и једно за повратну везу, када шаблон то жели. Иста ознака двапут '
      'једно је питање, и његов одговор испуњава сва појављивања — '
      'фасциклу и име фајла укључујући.';
  @override
  String get templateHelpAskFieldBody =>
      'Поље за куцање; текст после друге двотачке је оно чим почиње.';
  @override
  String get templateHelpChoiceBody => 'Избор из списка, раздвојеног зарезима.';
  @override
  String get templateHelpWhereTitle => 'Где белешка иде';
  @override
  String get templateHelpWhereBody =>
      'Ово није текст: то су упутства, и живе у niman: блоку у самом '
      'frontmatter шаблона. Блок се поштује и онда се уклања, па се '
      'никад не појављује у белешци. Њихове вредности могу држати '
      'заменска места.';
  @override
  String get templateHelpFolderBody =>
      'Фасцикла у којој се белешка креира, прави се ако не постоји. Без '
      'ње белешка слети тамо где сте били.';
  @override
  String get templateHelpFilenameBody =>
      'Како се белешка зове. Шаблон који то наведе не бива питан за име.';
  @override
  String get templateHelpAppendBody =>
      'Додај белешци ако већ постоји, уместо да прави другу. Ово '
      'претвара месец састанака у један фајл.';
  @override
  String get templateHelpOpenBody =>
      'Што се дешава кад белешка постоји: уредитељ (подразумевано), '
      'преглед или ништа — белешка се подврже, и ви остате где сте '
      'били.';
  @override
  String get templateHelpAroundTitle => 'Одавде је дошла';
  @override
  String get templateHelpParentBody =>
      'Белешка коју изберете у форми, која сугерише онају на екрану; '
      'напишите [[{{parent}}]] за везу назад на њу.';
  @override
  String get templateHelpFolderValueBody =>
      'Фасцикла у којој се белешка завршила.';
  @override
  String get templateHelpProjectBody =>
      'Фасцикла пројекта у ком настаје белешка; празна ван пројекта.';
  @override
  String get templateHelpClipboardBody =>
      'Шта је на међуспоју, и селекција уредитеља када је белешка '
      'започета из ње.';
  @override
  String get templateHelpIncludeTitle => 'Поновна употреба дела';
  @override
  String get templateHelpIncludeBody =>
      'Уметне други шаблон, па десет шаблона може да дели један списак '
      'задака. Прво се тражи у фасцикли шаблона, и .md се може '
      'изоставити. Његова питања се придружују истој форми.';
  @override
  String get templateHelpExampleTitle => 'Све заједно';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ не постоји шаблон „$path"';
  @override
  String includeCycle(String path) => '⚠ „$path" укључује само себе';
  @override
  String includeTooDeep(String path) => '⚠ „$path" је увучено превише дубоко';
  @override
  String get frontmatterTitle => 'Својства';
  @override
  String get frontmatterPanelTitle => 'Панел са својствима';
  @override
  String get frontmatterPanelSubtitle =>
      'Приказује својства белешке изнад ње. Затворен док га не '
      'отворите.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Панел својстава у изворном режиму';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Прикажи га и изнад изворног текста, где се блок frontmatter '
      'већ види.';

  @override
  String get convertHtmlOnPasteTitle => 'Претвори HTML при налепљивању';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Текст копиран са веб-странице налепљује се као Markdown. Наредба '
      '„Налепи као Markdown“ тада налепљује обичан текст.';
  @override
  String get smartTypographyTitle => 'Паметна типографија';
  @override
  String get smartTypographySubtitle =>
      'Током куцања равни наводници постају типографски према '
      'језику белешке, -- постаје полукрата цртица, --- дугачка '
      'цртица, а ... три тачке. Никад у коду, формулама или '
      'својствима.';
  @override
  String get frontmatterShowRaw => 'Сирови YAML';
  @override
  String get frontmatterShowFields => 'Поља';
  @override
  String get frontmatterAddField => 'Додај својство';
  @override
  String get frontmatterNewField => 'Ново својство';
  @override
  String get frontmatterEditField => 'Уреди својство';
  @override
  String get frontmatterKeyLabel => 'Кључ';
  @override
  String get frontmatterValueLabel => 'Вредност';
  @override
  String get frontmatterTypeLabel => 'Тип';
  @override
  String get frontmatterListHint => 'Одвој ставке зарезима';
  @override
  String get frontmatterRemoveField => 'Уклони својство';
  @override
  String get frontmatterNoFields => 'Нема својстава';
  @override
  String get frontmatterKeyUnavailable =>
      'Ово својство већ постоји и не може се овде уређивати.';
  @override
  String get frontmatterTypeText => 'текст';
  @override
  String get frontmatterTypeNumber => 'број';
  @override
  String get frontmatterTypeDate => 'датум';
  @override
  String get frontmatterTypeBoolean => 'логичко';
  @override
  String get frontmatterTypeList => 'листа';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter није прочитан: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter од „$template" није прочитан, па његова фасцикла и '
      'име фајла нису ништа учинили: $reason';
  @override
  String get templatePickerTitle => 'Изабери шаблон';
  @override
  String templatePickerEmpty(String folder) =>
      'Још нема шаблона. Ставите белешку у $folder/ и постаће тај.';

  // Tree actions.
  @override
  String get actionPin => 'Прикачи';
  @override
  String get actionUnpin => 'Откачи';
  @override
  String get pinToWidget => 'Закочи у виџет';
  @override
  String get pinnedForWidget =>
      'Закачено: сада постави виџет Белешке на почетни екран';
  @override
  String get pinWidgetUnavailable =>
      'Виџети почетног екрана доступни су на Андроиду';

  @override
  String get widgetOffTodo => 'Задаци су искључени у овој библиотеци';
  @override
  String get widgetOffStudy => 'Учење је искључено у овој библиотеци';
  @override
  String get widgetOffWidgets =>
      'Виџети почетног екрана су искључени у овој библиотеци';
  @override
  String get widgetOpenFeatures => 'Отвори функције';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Прикажи у управљачу датотека';
  @override
  String get openInDefaultApp => 'Отвори подразумеваном апликацијом';
  @override
  String get newTab => 'Нова картица';
  @override
  String get launcherRecent => 'Недавне белешке';
  @override
  String get openNotesTooltip => 'Отворене белешке';
  @override
  String get closeTabTooltip => 'Затвори';
  @override
  String get openInNewTab => 'Отвори у новој картици';
  @override
  String get splitRight => 'Подели десно';
  @override
  String get splitDown => 'Подели доле';
  @override
  String get moveToOtherPane => 'Премести у друго окно';
  @override
  String get openBeside => 'Отвори са стране';
  @override
  String get actionOpen => 'Отвори';
  @override
  String get revealInTree => 'Прикажи у стаблу';
  @override
  String get closeAllNotes => 'Затвори све';
  @override
  String get tabCloseOthers => 'Затвори остале';
  @override
  String get tabCloseToRight => 'Затвори десно';
  @override
  String get copyPathAction => 'Копирај путању';
  @override
  String get copyAsWikilinkAction => 'Копирај као wikilink';
  @override
  String get sidePanelTooltip => 'Прикажи или сакриј бочну таблу';
  @override
  String get historyAllVersions => 'Све верзије';
  @override
  String get commandPaletteTitle => 'Палета команди';
  @override
  String get goToNoteTitle => 'Иди на белешку';
  @override
  String get paletteGroupNote => 'Белешка';
  @override
  String get paletteGroupEditor => 'Уређивач';
  @override
  String get paletteGroupView => 'Приказ';
  @override
  String get paletteGroupLibrary => 'Библиотека';
  @override
  String get paletteGroupGoTo => 'Иди на';
  @override
  String get appMenuTooltip => 'Мени';
  @override
  String get appMenuHelp => 'Помоћ';
  @override
  String get macMenuWindow => 'Прозор';
  @override
  String get paletteGroupJournal => 'Дневник';
  @override
  String get journalToday => 'Данашњи унос';
  @override
  String get journalPrevious => 'Претходни унос';
  @override
  String get journalNext => 'Следећи унос';
  @override
  String get commandNeedJournalEntry => 'Потребан је отворен унос дневника';
  @override
  String journalCreateAsk(String day) =>
      'За $day још нема уноса. Направити га?';
  @override
  String journalTemplateMissing(String path) =>
      'Шаблон дневника $path није могао да се прочита: унос је направљен без '
      'њега.';
  @override
  String get journalIntro =>
      'Једна белешка дневно, направљена из шаблона када тај дан први пут '
      'отвориш. Ова подешавања путују са библиотеком.';
  @override
  String get journalFolderTitle => 'Фасцикла дневника';
  @override
  String get journalFolderSubtitle => 'Где иду уноси';
  @override
  String get journalEntryNameTitle => 'Назив уноса';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM или M, DD или D за датум; / прави фасциклу; текст у '
      "'наводницима' остаје какав јесте";
  @override
  String journalEntryNamePreview(String path) => 'Данашњи унос: $path';
  @override
  String get journalEntryNameInvalid =>
      'Потребни су YYYY, месец (MM или M) и дан (DD или D), и ништа што назив '
      'датотеке не сме да садржи';
  @override
  String get journalTemplateTitle => 'Шаблон';
  @override
  String get journalTemplateSubtitle => 'Чиме почиње нови унос';
  @override
  String get journalTemplateNone => 'Ниједан: наслов са датумом';
  @override
  String get journalDayStartTitle => 'Нови дан почиње у';
  @override
  String get journalDayStartSubtitle =>
      'Касно лежеш? У 04:00 ноћ остаје на претходном дану';
  @override
  String get journalRecent => 'Недавно';
  @override
  String journalStreak(int days) => 'Низ у данима: $days';
  @override
  String get journalOnThisDay => 'На данашњи дан';
  @override
  String get journalWeeklyReview => 'Недељни преглед';
  @override
  String get journalTasksDone => 'Завршени задаци';
  @override
  String get journalWeekEmpty => 'Ништа ове недеље';
  @override
  String get journalNoEntry => 'Нема уноса за овај дан';
  @override
  String get journalOpenEntry => 'Отвори';
  @override
  String get journalNewEntry => 'Нови унос у дневник';
  @override
  String get journalShowCalendar => 'Прикажи календар';
  @override
  String get journalFabToday => 'Данашњи унос у дневник';
  @override
  String get journalEvents => 'Догађаји';
  @override
  String get journalDayEntry => 'Унос дана';
  @override
  String get journalDayTasks => 'Задаци дана';
  @override
  String journalWeek(int week) => 'Недеља $week';
  @override
  String journalDueOn(String day) => 'Рок $day';
  @override
  String get commandsTitle => 'Команде';
  @override
  String get commandsIntro =>
      'Палета команди нуди само команде које могу да се покрену тамо где сте. '
      'Овде су све, и када се која приказује.';
  @override
  String get commandsKeysNote =>
      'Овде се ништа не мења. Тастери су они подешени у одељку „Пречице на '
      'тастатури“ и прате сваку промену направљену тамо.';
  @override
  String get commandsOpenShortcuts =>
      'Промени тастере у одељку „Пречице на тастатури“';
  @override
  String get commandsChangeKeyTooltip =>
      'Промени у одељку „Пречице на тастатури“';
  @override
  String get commandsSubtitle => 'Шта палета команди може да покрене, и када';
  @override
  String get keyboardShortcutsSubtitle => 'Промени тастере сваке команде';
  @override
  String get commandNeedNone => 'Увек доступно';
  @override
  String get commandNeedOpenNote => 'Потребна је отворена белешка';
  @override
  String get commandNeedTextNote => 'Потребна је отворена текстуална белешка';
  @override
  String get commandNeedProseNote => 'Потребна је прозна белешка';
  @override
  String get commandNeedWideWindow => 'Само у широком прозору';
  @override
  String get commandNeedDesktop => 'Само на рачунару';
  @override
  String get commandNeedNotInZen => 'Не у Зен режиму';
  @override
  String get commandNeedZenRoom => 'Рачунар, са белешком отвореном у картици';
  @override
  String get commandNeedPreview =>
      'Са укљученим прегледом, на текстуалној белешци';
  @override
  String get commandNeedTwoEditors => 'Са оба укључена уређивача';
  @override
  String get searchBoxLabel => 'Тражи или покрени';
  @override
  String get searchCloseTooltip => 'Затвори претрагу';
  @override
  String get paletteAll => 'Све';
  @override
  String get paletteShowAllBeside => 'Прикажи све резултате са стране';
  @override
  String get paletteShowAll => 'Прикажи све резултате';
  @override
  String paletteNewNote(String text) => 'Нова белешка „$text“';
  @override
  String get paletteFilterFooter => 'tab филтрира';
  @override
  String get paletteHint => 'Тражи белешке, задатке и команде';
  @override
  String get paletteNoResults => 'Нема резултата';
  @override
  String get paletteCommands => 'Команде';
  @override
  String get paletteNotes => 'Белешке';
  @override
  String get paletteFooter => '↑↓ за кретање · ↵ за избор · esc за затварање';
  @override
  String get paletteFooterTouch =>
      'Додирните за покретање · чиода држи на врху';
  @override
  String get palettePinned => 'Закачено';
  @override
  String get palettePin => 'Закачи';
  @override
  String get paletteUnpin => 'Откачи';
  @override
  String get palettePinFooter => 'alt+P закачи';
  @override
  String get spellCheckScanning => 'Провера белешке…';
  @override
  String get spellCheckAgain => 'Провери поново';
  @override
  String spellCheckCapped(int count) =>
      'Приказано је првих $count: исправите неке, па поново проверите за '
      'остале';
  @override
  String get dropHint =>
      'Испустите Markdown датотеке да их отворите или фасциклу да је увезете';
  @override
  String get dropNothing =>
      'Радна површина није предала ниједну датотеку при том испуштању.';
  @override
  String get importFolderAction => 'Увези';
  @override
  String get notionImportTitle => 'Увези Notion извоз';
  @override
  String get notionImportFailed => 'Notion извоз није могао да се увезе';
  @override
  String get icsImportTitle => 'Увези догађаје из .ics датотеке';
  @override
  String get icsExportTitle => 'Извези догађаје као .ics датотеку';
  @override
  String icsImported(int count) => 'Увезени догађаји: $count';
  @override
  String icsDuplicates(int count) => 'Већ у календару: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Понављајући догађаји исписани дан по дан: $events, као $lines догађаја';
  @override
  String icsUnsupported(int count) =>
      'Понављајући догађаји само првог дана: $count';
  @override
  String icsSkipped(int count) => 'Изостављено: $count';
  @override
  String get icsImportFailed => 'Та датотека се није могла увести';
  @override
  String icsExported(int count) => 'Извезени догађаји: $count';
  @override
  String get icsExportAll => 'Сви догађаји';
  @override
  String get icsExportRange => 'Изабери опсег…';
  @override
  String get icsExportQuestion => 'Које догађаје извести?';
  @override
  String dropRejected(String names) =>
      'Овде се отварају само Markdown датотеке, EPUB књиге и фасцикле: $names';
  @override
  String importFolderTitle(String name) => 'Увести „$name“?';
  @override
  String importFolderBody(int count) =>
      'Њене Markdown датотеке ($count) копирају се у нову фасциклу '
      'библиотеке. Испуштена фасцикла остаје каква јесте.';
  @override
  String importFolderDone(String folder) => 'Увезено у $folder';
  @override
  String importFolderEmpty(String name) => 'Нема Markdown датотека у $name';
  @override
  String get importFolderSettingsTitle => 'Увези фасциклу';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Њене Markdown датотеке ($notes) се копирају, а веб странице ($pages) '
      'претварају у белешке, у нову фасциклу библиотеке. Изворна фасцикла '
      'остаје каква јесте.';
  @override
  String get importFolderTooLarge => 'Ова фасцикла је превелика за увоз';
  @override
  String get importFolderFailed => 'Фасциклу није могуће увести';
  @override
  String get importFolderReading => 'Читање фасцикле…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Увезено у $folder (изостављене датотеке: $count)';
  @override
  String get epubConvertCommand => 'Претвори EPUB у Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Претвори EPUB у Markdown';
  @override
  String get epubConvertReading => 'Читање књиге…';
  @override
  String get convertPerChapter => 'Једна белешка по поглављу';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Белешке: $notes · фасцикле: $folders';
  @override
  String get convertOneNote => 'Једна белешка';
  @override
  String get convertOneNoteDetail => 'Цела књига у једној белешци';
  @override
  String get convertInto => 'У';
  @override
  String get convertTargetNote => 'Markdown белешка';
  @override
  String get convertStart => 'Претвори';
  @override
  String convertProgress(int done, int total) => 'Уписивање $done од $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Претворено у $made (белешке: $notes, слике: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ова књига је заштићена (DRM): њен текст не може да се претвори';
  @override
  String epubConvertNotABook(String name) => '„$name“ није читљив EPUB';
  @override
  String get epubConvertTooLarge => 'Ова књига је превелика за претварање';
  @override
  String get addBookToLibrary => 'Додај у библиотеку';
  @override
  String addBookFailed(String name) => '$name није могуће додати у библиотеку';
  @override
  String get convertChapterName => 'Поглавље {n}';
  @override
  String get convertOpening => 'Уводне странице';
  @override
  String get convertContents => 'Садржај';
  @override
  String get epubConvertPickTitle => 'Изаберите EPUB за претварање';
  @override
  String get htmlConvertCommand => 'Претвори HTML у Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Претвори HTML датотеку у Markdown';
  @override
  String get htmlConvertPickTitle => 'Изаберите HTML датотеку за претварање';
  @override
  String get htmlConvertReading => 'Читање странице…';
  @override
  String htmlConvertMany(int count) => 'HTML датотеке: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name“ није могуће прочитати';
  @override
  String get htmlConvertTooLarge => 'Ова страница је превелика за претварање';
  @override
  String get htmlConvertCharset => 'Кодирање текста ове странице није подржано';
  @override
  String get htmlDropTitle => 'Шта урадити са превученим HTML-ом?';
  @override
  String get htmlDropConvertDetail =>
      'Направи белешку од странице, заједно са сликама';
  @override
  String get htmlDropAttach => 'Приложи';
  @override
  String get htmlDropAttachDetail =>
      'Задржи датотеку уз отворену белешку, онакву каква јесте';
  @override
  String get htmlDropBoth => 'Приложи и претвори';
  @override
  String get htmlDropBothDetail =>
      'Задржи датотеку уз отворену белешку и направи белешку од странице';
  @override
  String get htmlDropNeedsNote =>
      'За прилагање је потребна отворена белешка у библиотеци';
  @override
  String get openFileTitle => 'Отвори датотеку';
  @override
  String get outsideFileNote =>
      'Ван библиотеке: чува се где јесте, без индекса, без историје, везе се '
      'не прате';
  @override
  String get typewriterOn => 'Укључи режим писаће машине';
  @override
  String get typewriterOff => 'Искључи режим писаће машине';
  @override
  String get typewriterTitle => 'Режим писаће машине';
  @override
  String get formatNoteTitle => 'Сложи Markdown';
  @override
  String get formatNoteDone => 'Белешка је сложена.';
  @override
  String get exportTitle => 'Извези';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Ван апликације';
  @override
  String get exportDestinationOutsideDetail =>
      'Чува се где изаберете, системским дијалогом';
  @override
  String get exportDestinationLibrary => 'У библиотеку';
  @override
  String get exportDestinationLibraryDetail =>
      'Записује се у фасциклу ове библиотеке';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Извези „$name“ као $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Извоз';
  @override
  String get pdfPaperTitle => 'Папир за PDF';
  @override
  String get pdfPaperSubtitle =>
      'Лист на који се штампа извезени PDF, за све библиотеке';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Извезено у $place';
  @override
  String exportFailed(Object error) => 'Извоз није успео: $error';
  @override
  String get exportSelectionName => 'Избор';
  @override
  String get exportLibraryTitle => 'Извези библиотеку…';
  @override
  String get exportNoteTitle => 'Извези белешку…';
  @override
  String get exportNoteOpenOne => 'Отворите белешку да бисте је извезли';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Књига без метаподатака';
  @override
  String get exportEpubNoIndex =>
      'Ова фасцикла нема index.md у корену. Књига ће носити име '
      'фасцикле и без аутора, корица или серије.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md нема frontmatter. Књига ће носити име фасцикле и без '
      'аутора, корица или серије.';
  @override
  String get exportAnyway => 'Ипак извези';
  @override
  String get exportPdfPicture =>
      'PDF је слика страница; инсталирајте прегледач за текст који се може '
      'изабрати.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF мотор није успео ($reason): белешка је нацртана као слика.';

  @override
  String get exportPdfNoEngineTitle => 'PDF као слика';

  @override
  String get exportPdfNoEngine =>
      'На овом рачунару није пронађен прегледач. Белешка се црта '
      'као слика страница: текст се не може изабрати ни '
      'претраживати, а дуга белешка траје дуже.';
  @override
  String get lintFixAll => 'Исправи све';
  @override
  String get lintTooLong => 'Ова белешка је предугачка за проверу овде.';
  @override
  String get formatNoteAlreadyTidy => 'Белешка је већ била сложена.';
  @override
  String get lintRulesTitle => 'Правила за Markdown';
  @override
  String get lintRulesSubtitle =>
      'Шта уређивање решава: празни редови у листама, поља задатака, размаци '
      'после маркера и блокови кода.';
  @override
  String get lintRulesReset => 'Врати на подразумевано';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Сва $all' : '$on од $all';
  @override
  String get lintRuleTightLists => 'Збијене листе';
  @override
  String get lintRuleTaskMarker => 'Ознаке задатака';
  @override
  String get lintRuleListSpacing => 'Размаци у листама';
  @override
  String get lintRuleClosingFence => 'Затварање кода';
  @override
  String get lintRuleFenceLanguage => 'Језик кода';
  @override
  String get lintRuleJoinWrappedItems => 'Spoji prelomljene stavke liste';
  @override
  String get lintRuleJoinParagraphLines => 'Spoji prelomljene pasuse';
  @override
  String get lintRuleSplitParagraphLines => 'Razdvoji redove u pasuse';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Pretvori prisilne prelome reda u pasuse';
  @override
  String get tidyOnCloseTitle => 'Сложи Markdown при затварању';
  @override
  String get tidyOnCloseSubtitle =>
      'Када затворите белешку коју сте уређивали, њен Markdown се сложи као '
      'командом „Сложи Markdown“. Белешке веће од 4 МБ остају какве јесу.';
  @override
  String get typewriterSubtitle => 'Ред који пишете остаје у средини уређивача';
  @override
  String get zenMode => 'Зен режим';
  @override
  String get zoomIn => 'Uvećaj';
  @override
  String get zoomOut => 'Umanji';
  @override
  String get zoomReset => 'Vrati veličinu';
  @override
  String get zenModeEnter => 'Уђи у зен режим';
  @override
  String get zenModeLeave => 'Изађи из зен режима';
  @override
  String get keySpace => 'Размак';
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
  String get keyArrowUp => 'Горе';
  @override
  String get keyArrowDown => 'Доле';
  @override
  String get keyArrowLeft => 'Лево';
  @override
  String get keyArrowRight => 'Десно';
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
  String get shortcutNone => 'Без пречице';
  @override
  String get shortcutRestoreDefaults => 'Врати подразумеване';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Вратити све пречице како их Niman испоручује?';
  @override
  String get shortcutRevert => 'Врати на подразумевану';
  @override
  String get shortcutClear => 'Уклони пречицу';
  @override
  String get shortcutCapturePrompt =>
      'Притисните тастере. И Esc и Tab се бележе: излаз је Откажи.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Додајте Ctrl, Alt или Meta: сам тастер је за куцање.';
  @override
  String get shortcutMove => 'Премести';
  @override
  String get shortcutUseAnyway => 'Ипак користи';
  @override
  String get shortcutUndo => 'Опозови';
  @override
  String get shortcutRedo => 'Понови';
  @override
  String shortcutCaptureTitle(String command) => 'Тастери за „$command“';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys већ припада „$other“. Преместити овде? „$other“ остаје без '
      'пречице.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys је и „$what“ у текстуалним пољима и уређивачу. Тамо ће је '
      'преузети ваша команда.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys је и „$what“ у текстуалним пољима и уређивачу. Тамо ће је '
      'преузети ова типка курсора.';
  @override
  String get openFileMissing => 'Датотека ове белешке није на диску';
  @override
  String get openFileFailed =>
      'Није било могуће отворити ову белешку изван Нимана';
  @override
  String get attachmentUnreadable => 'Ова датотека није могла да се прикаже.';
  @override
  String get attachmentMissing => 'Ова датотека није на диску.';
  @override
  String get attachmentOpenFailed =>
      'Није било могуће отворити ову датотеку изван Нимана.';
  @override
  String get pictureEditAction => 'Ротирај и опсеци';
  @override
  String get pictureRotateLeft => 'Ротирај улево';
  @override
  String get pictureRotateRight => 'Ротирај удесно';
  @override
  String get pictureSaveCopy => 'Сачувај као копију';
  @override
  String get pictureReplace => 'Замени оригинал';
  @override
  String pictureSaved(String name) => 'Сачувано као $name';
  @override
  String get pictureReplaced => 'Замењено. Стара слика је у смећу.';
  @override
  String get pictureEditFailed => 'Слику није било могуће сачувати.';
  @override
  String get copyPlaceLink => 'Копирај везу до овог места';
  @override
  String get placeLinkCopied => 'Веза је копирана';
  @override
  String pdfPageLabel(String name, int page) => '$name, стр. $page';
  @override
  String get annotationsFolderTitle => 'Фасцикла за анотације';
  @override
  String get annotationsFolderSubtitle =>
      'Белешке које анотирају PDF или књигу';
  @override
  String get captureFolderTitle => 'Фасцикла за веб-исечке';
  @override
  String get captureFolderSubtitle =>
      'Веб-странице и цитати сачувани као нове белешке';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Фасцикла за извоз';
  @override
  String get exportOpensInSubtitle => 'Где се отвара дијалог за чување извоза';
  @override
  String get exportOpensInSystem => 'Где га отвори систем';
  @override
  String get exportOpensInLibrary => 'Фасцикла ове библиотеке';
  @override
  String get annotationNoteSuffix => 'Анотација';
  @override
  String get annotateAction => 'Анотирај';
  @override
  String get annotationCommentHint => 'Ваш коментар';
  @override
  String get annotationSaved => 'Анотација је сачувана';
  @override
  String get annotationOpenNote => 'Отвори белешку';
  @override
  String get annotationFailed => 'Анотација није могла да се сачува';

  @override
  String get bookmarks => 'Обележивачи';

  @override
  String get bookmark => 'Обележивач';

  @override
  String get bookmarkAdd => 'Постави обележивач овде';

  @override
  String get bookmarkRemove => 'Уклони обележивач';

  @override
  String get bookmarkRemoved => 'Обележивач је уклоњен';

  @override
  String get bookmarkFailed => 'Обележивач није могао да се сачува';

  @override
  String get bookmarkNeedsLibrary =>
      'Додајте у библиотеку да бисте чували обележиваче.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Читај у режиму без архивирања';

  @override
  String get incognitoStop => 'Искључи режим без архивирања';

  @override
  String get incognitoOn => 'Без архивирања: место читања се не чува';

  @override
  String get incognitoTurnOff => 'Искључи';

  @override
  String get incognitoAsk =>
      'Вратити се на сачувано место или наставити одавде? Настављањем ово '
      'постаје сачувано место.';

  @override
  String get incognitoGoBack => 'Назад на сачувано место';

  @override
  String get incognitoGoOn => 'Настави одавде';

  @override
  String get bookmarksFilter => 'Филтрирај обележиваче';

  @override
  String get bookmarksEmpty =>
      'Још нема обележивача. Дугме за обележивач чува место које читате.';

  @override
  String get bookmarkRename => 'Преименуј обележивач';

  @override
  String get movedToTrash => 'Премештено у кош';
  @override
  String get movedMessage => 'Премештено';
  @override
  String treeMarkedCount(int count) => 'Изабрано: $count';
  @override
  String get holidaysTitle => 'Празници';
  @override
  String get holidaysShownTitle => 'Празнични украси';
  @override
  String get holidaysShownSubtitle =>
      'Цртеж на почетној страни о празницима, никад у белешкама';
  @override
  String get holidaysMotionTitle => 'Анимација';
  @override
  String get holidaysMotionSubtitle => 'Једном дневно, краће од три секунде';
  @override
  String get holidaysDaysTitle => 'Дани';
  @override
  String get holidaysDaysSubtitle =>
      'На почетку они твог језика, бирају се један по један';
  @override
  String holidaysDaysValue(int on, int all) => '$on од $all';
  @override
  String get holidaysForEveryone => 'За све';
  @override
  String get holidaysForLanguage => 'За твој језик';
  @override
  String get holidaysOthers => 'Остали';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Нова година',
    Holiday.valentine => 'Дан заљубљених',
    Holiday.easter => 'Васкрс',
    Holiday.bookDay => 'Светски дан књиге',
    Holiday.halloween => 'Ноћ вештица',
    Holiday.christmas => 'Божић',
    Holiday.epiphany => 'Богојављење',
    Holiday.lunarNewYear => 'Лунарна нова година',
    Holiday.carnival => 'Карневал',
    Holiday.firstMarch => 'Први март (Mărțișor)',
    Holiday.midsummer => 'Ивањдан',
    Holiday.diwali => 'Дивали',
    Holiday.saintNicholas => 'Свети Никола',
  };
  @override
  String get treeBoxesTitle => 'Поља за потврду увек видљива';
  @override
  String get treeBoxesSubtitle =>
      'Поље за потврду на крају сваког реда листе датотека означава га кликом; '
      'отварање белешке задржава ознаке. Само на рачунару.';
  @override
  String get selectRowAction => 'Изабери';
  @override
  String get selectAllInFolderAction => 'Изабери све датотеке у фасцикли';
  @override
  String get deselectInFolderAction => 'Поништи избор датотека у фасцикли';
  @override
  String get selectionCloseTooltip => 'Поништи цео избор';
  @override
  String get deletedMessage => 'Обрисано';
  @override
  String deleteForeverConfirm(String name) => '$name ће бити трајно обрисано';

  @override
  String deleteNotesToo(int count) => 'Избриши и повезане белешке ($count)';

  @override
  String get deleteFileOnly => 'Избриши само датотеку';
  @override
  String get chooseDestination => 'Изабери одредиште';
  @override
  String get libraryRoot => 'Корен библиотеке';
  @override
  String moveTitle(String name) => 'Премести $name';
  @override
  String headingLevelLabel(int level) => 'Ниво наслова $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Још нема брзе белешке. Изаберите постојећу белешку или креирајте '
      'нову — брза белешка се отвара овде.';
  @override
  String get quickNoteChooseAction => 'Изабери белешку…';
  @override
  String get quickNoteCreateAction => 'Креирај нову белешку…';
  @override
  String get quickNoteNewTitle => 'Нова брза белешка';
  @override
  String get quickNotePickerTitle => 'Изабери брзу белешку';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Нова фасцикла';
  @override
  String get folderPickerEmpty => 'Још нема фасцикли';
  @override
  String get folderPickerFilter => 'Филтрирај фасцикле';
  @override
  String get listFolderTitle => 'Фасцикла списка';
  @override
  String get attachmentsFolderTitle => 'Фасцикла прилога';

  // Trash (M1).
  @override
  String get trashEmpty => 'Кош је празан';
  @override
  String get trashFilterHint => 'Филтрирај по имену';
  @override
  String get trashNoMatches => 'Нема подударања';
  @override
  String get trashEmptyAction => 'Очисти кош';
  @override
  String get trashEmptyConfirm =>
      'Ово трајно брише све у фасцикли коша, укључујући ставке које '
      'Niman није тамо ставио.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name ће бити трајно обрисано (без вратења)';
  @override
  String get trashDeletePermanently => 'Обриши трајно';
  @override
  String get trashActionFailed => 'Белешка није могла да се врати ни избрише';
  @override
  String get trashEmptyFailed => 'Кош није могао да се испразни';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Отворите фасциклу Markdown белешки као своју библиотеку';
  @override
  String get openLibraryExisting => 'Отвори постојећу';
  @override
  String get openLibraryCreate => 'Креирај нову';
  @override
  String get openLibraryCreateTitle => 'Креирај нову библиотеку';
  @override
  String get openLibraryFolderName => 'Име фасцикле';
  @override
  String get openLibraryChooseFolder => 'Изабери фасциклу библиотеке';
  @override
  String get openLibraryNoneInDocuments =>
      'Овде још нема библиотеке: направите је.';
  @override
  String get openLibraryChooseParent =>
      'Изабери фасциклу у којој ће библиотека бити креирана';
  @override
  String get openLibraryUnsupported =>
      'Та фасцикла није подржана. Изаберите фасциклу на складишту '
      'уређаја.';
  @override
  String get indexingTitle => 'Индексирање…';
  @override
  String get indexingPartial =>
      'Индексирање је у току: резултати могу бити непотпуни.';
  @override
  String indexingCount(int done, int total) => '$done од $total белешки';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Ваше библиотеке';
  @override
  String get libraryUnreachable => 'Недоступна';
  @override
  String get libraryOpenedToday => 'Отворена данас';
  @override
  String get libraryOpenedYesterday => 'Отворена јуче';
  @override
  String libraryOpenedDaysAgo(int days) => 'Отворена пре $days дана';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Отворена ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Отвори сада';
  @override
  String get switchLibraryTitle => 'Промени библиотеку';
  @override
  String get libraryForget => 'Заборави';
  @override
  String libraryForgetTitle(String name) => 'Заборавити „$name"?';
  @override
  String get libraryForgetExplained =>
      'Она иде ван овог списка. Фасцикла, белешке и подешавања '
      'библиотеке у њој остају по стране, и поновно отварање враћа је '
      'на место.';

  @override
  String get libraryForgetOpenExplained =>
      'Ова библиотека је сада отворена: прво се затвара, а затим нестаје са '
      'листе. Фасцикла, белешке и поставке библиотеке у њој остају '
      'нетакнуте, а поновно отварање је враћа назад.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Дај приступ фајловима';
  @override
  String get storageAccessNeeded =>
      'Niman не може да чита ваше белешке без „приступа свим фајловима". '
      'Дозволите га да бисте отворили библиотеку.';
  @override
  String get storageAccessExplained =>
      'Niman чита ваше белешке као обичне фајлове, па Android мора да му '
      'дозволи приступ свим фајловима. Ништа се не уцељује, и чита се '
      'само фасцикла библиотеке коју изберете.';
  @override
  String folderAccessDenied(Object error) =>
      'Систем није дао приступ фасцикли: $error';
  @override
  String folderPickFailed(Object error) =>
      'Није могуће изабрати фасциклу: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Путања библиотеке';
  @override
  String get reindexTitle => 'Поново индексирај сада';
  @override
  String get reindexDone => 'Поново индексирано';
  @override
  String get reindexFailed => 'Библиотека није могла поново да се прочита';
  @override
  String get closeLibraryTitle => 'Затвори библиотеку';
  @override
  String get exportLogTitle => 'Извези дневник за отклањање грешака';
  @override
  String get exportLogSubtitle =>
      'Сачувај забележене догађаје у фајл који изберете';
  @override
  String get exportLogEmpty => 'Буфер дневника за отклањање грешака је празан';
  @override
  String get quickNoteUnset => 'Још није постављено';
  @override
  String exportLogDone(Object target) => 'Дневник је извезен у $target';
  @override
  String exportLogFailed(Object error) => 'Извоз није успео: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Није пронађено тачно поклапање целих речи за „$term"';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Замењено $occurrences појављивања „$term" у $notes белешки';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped отворених белешака занемарено)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Нема тачног поклапања целих речи за „$term"'
      '${only == null ? 'није пронађено' : 'пронађено у $only'}';
  @override
  String get replaceScopeWholeLibrary => 'цела библиотека';
  @override
  String replaceScopeNote(String note) => 'у $note';
  @override
  String replaceScopeNotes(int count) => count % 10 == 1 && count % 100 != 11
      ? 'у $count белешци'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'у $count белешке'
      : 'у $count белешака';
  @override
  String replaceWriteFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? ' ($count белешка није записана)'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? ' ($count белешке нису записане)'
      : ' ($count белешака није записано)';

  // About (issue #80).
  @override
  String get versionTitle => 'Верзија';
  @override
  String get changelogTitle => 'Белешке о изменама';
  @override
  String get changelogEmpty => 'Нема доступних записа у белешкама';
  @override
  String get changelogProjectsNotice =>
      'Пројекти су у интензивном развоју: начин на који раде још се може '
      'променити у наредним ажурирањима.';

  @override
  String changelogWhatsNew(String version) => 'Novo u verziji $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Историја';
  @override
  String get noteMenuTooltip => 'Радње са белешком';
  @override
  String get historyCurrentVersion => 'Тренутна верзија';
  @override
  String get historyCurrentSubtitle => 'Белешка каква је сада';
  @override
  String get historyToday => 'Данас';
  @override
  String get historyYesterday => 'Јуче';
  @override
  String get historyReasonSession => 'пре уређивања';
  @override
  String get historyReasonInterval => 'током уређивања';
  @override
  String get historyReasonRestore => 'пре враћања';
  @override
  String get historyReasonSync => 'пре синхронизације';
  @override
  String get historyReasonReplace => 'пре замене';
  @override
  String get historyReasonExternal => 'промењено изван Nimana';
  @override
  String get historyReasonUnknown => 'пронађена';
  @override
  String get historySyncBase => 'основа синхронизације';
  @override
  String get historyEmpty =>
      'Још нема верзија. Niman чува једну када почнете да уређујете '
      'белешку, а затим највише једну на сваких неколико минута док пишете.';
  @override
  String historyKept(int kept, int limit) =>
      'Сачуване верзије: $kept од $limit';
  @override
  String get historyBaseKept =>
      'Основа синхронизације се чува и преко ограничења.';
  @override
  String get historyOff =>
      'Историја је искључена за ову библиотеку '
      '(Подешавања, Кош и хронологија).';
  @override
  String get historyKeepAction => 'Задржи ову верзију…';
  @override
  String get historyKeepTitle => 'Задржи верзију као';
  @override
  String historyKeptDone(String name) => 'Задржано као "$name"';
  @override
  String get historyReasonKept => 'задржано ручно';
  @override
  String get historyKeptRelease => 'Престани да задржаваш';
  @override
  String get historyCompareTooltip => 'Упореди две верзије';
  @override
  String get historyCompareAction => 'Упореди';
  @override
  String get historyComparePick => 'Изаберите две верзије за поређење';
  @override
  String get historyCompareVersionsSubtitle =>
      'Шта се променило од старије до новије верзије';
  @override
  String get historyLoadFailed => 'Историја се не може прочитати';
  @override
  String get historyCompareSubtitle => 'У поређењу са тренутном верзијом';
  @override
  String get historyTabChanges => 'Измене';
  @override
  String get historyTabVersion => 'Верзија';
  @override
  String get historyNoChanges => 'Исти текст као тренутна верзија.';
  @override
  String get historyRestoreAction => 'Врати ову верзију';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Вратити верзију сачувану $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Тренутни текст се прво чува у историји, па увек можете да се '
      'вратите.';
  @override
  String get historyRestoreConfirm => 'Врати';
  @override
  String historyRestored(String when) => 'Враћена верзија сачувана $when';
  @override
  String get historyRestoreFailed => 'Верзија се не може вратити';
  @override
  String get actionUndo => 'Поништи';
  @override
  String diffLineRange(int start, int end) => 'Редови $start–$end';
  @override
  String diffLineSingle(int line) => 'Ред $line';
  @override
  String diffUnchanged(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count непромењен ред',
    (2 || 3 || 4, < 12 || > 14) => '$count непромењена реда',
    _ => '$count непромењених редова',
  };
  @override
  String get historyTakeHunk => 'Врати овде';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Врати 1 промену' : 'Врати $count промена';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Изабране промене враћају се на текст ове верзије. Белешка у тренутном '
      'облику прво се чува као верзија, па ово можеш да опозовеш.';
  @override
  String get historyNoteChangedReloaded =>
      'Белешка се променила док си био овде — поређење је освежено.';
  @override
  String get historyVersionsTitle => 'Број чуваних верзија';
  @override
  String get historyVersionsSubtitle => 'За сваку белешку';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Ниједна' : '$count';
  @override
  String get historyIntervalTitle => 'Нова верзија највише на сваких';
  @override
  String get historyIntervalSubtitle =>
      'Док пишете; почетак уређивања белешке увек чува једну';
  @override
  String get historyIntervalOff => 'Не чува се ниједна верзија';
  @override
  String historyIntervalValue(int minutes) => '$minutes мин';
  @override
  String get settingsSectionTranscription => 'Транскрипција';
  @override
  String get transcriptionModelTitle => 'Модел';
  @override
  String get transcriptionModelNone => 'Ниједан';
  @override
  String get transcriptionLanguageTitle => 'Језик';
  @override
  String get transcriptionLanguageSubtitle =>
      'Језик којим се говори у вашим снимцима. Навести га је тачније него '
      'препуштати препознавању.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Као апликација ($language)';
  @override
  String get transcriptionLanguageDetect => 'Препознај аутоматски';
  @override
  String get transcriptionModelsTitle => 'Модели за транскрипцију';
  @override
  String transcriptionModelsUsed(String size) => 'Заузето $size';
  @override
  String get transcriptionModelsInstalled => 'Преузети';
  @override
  String get transcriptionModelsDownloading => 'Преузимање';
  @override
  String get transcriptionModelsAvailable => 'Доступни';
  @override
  String get transcriptionModelsFooter =>
      'Модели остају у складишту апликације на овом уређају. Не копирају се у '
      'библиотеку и не синхронизују се.';
  @override
  String get transcriptionModelDefault => 'Подразумевани';
  @override
  String get transcriptionModelSlow => 'Спор';
  @override
  String get transcriptionModelHintTiny => 'Најбржи, најмање тачан';
  @override
  String get transcriptionModelHintBase => 'Добар однос брзине и тачности';
  @override
  String get transcriptionModelHintSmall => 'Тачнији, око 3× спорији';
  @override
  String get transcriptionModelHintMedium => 'Веома тачан, спор на телефону';
  @override
  String get transcriptionModelHintLarge => 'Најтачнији, треба много меморије';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Избрисати модел $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Ослобађа се $size. Модел можете касније поново да преузмете.';
  @override
  String get downloadFailed =>
      'Преузимање није успело. Проверите везу и покушајте поново.';
  @override
  String get actionRetry => 'Покушај поново';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Веза је прекинута, поновни покушај…';
  @override
  String downloadPaused(String progress) => 'Паузирано на $progress';
  @override
  String get actionResume => 'Настави';
  @override
  String get audioTranscribe => 'Транскрибуј';
  @override
  String get audioTrim => 'Скрати';
  @override
  String get audioTrimWavOnly => 'Могу се скратити само WAV клипови';
  @override
  String get audioTrimFailed => 'Клип није било могуће скратити.';
  @override
  String get audioTrimReplaced => 'Замењено. Стари клип је у смећу.';
  @override
  String get audioTranscriptNote => 'Сачувај транскрипт као белешку';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name већ постоји. Заменити?';
  @override
  String get audioTranscriptNoteFailed => 'Белешку није било могуће сачувати.';
  @override
  String get audioTranscribeUnsupported => 'На овом уређају само WAV снимци';
  @override
  String get transcriptionQueued => 'У реду';
  @override
  String get transcriptionPreparing => 'Припрема звука…';
  @override
  String transcriptionRunning(int percent) => 'Транскрипција… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Преузимање модела $model · $percent%';
  @override
  String get transcriptionSaved => 'Транскрипција је додата у опис';
  @override
  String get transcriptionNoSpeech => 'У овом снимку није препознат говор';
  @override
  String get transcriptionFailed => 'Транскрипција није успела';
  @override
  String get transcriptionPickModelTitle => 'Изаберите модел';
  @override
  String get transcriptionPickModelBody =>
      'Транскрипција се обавља на овом уређају и снимак се никад не шаље. '
      'Модел се преузима само једном.';
  @override
  String get transcriptionPickModelAction => 'Преузми и транскрибуј';
  @override
  String get transcriptionModelRecommended => 'Препоручено';
  @override
  String get transcriptionExistingTitle => 'Овај снимак већ има опис';
  @override
  String get transcriptionExistingBody =>
      'Заменити га транскрипцијом или додати транскрипцију испод?';
  @override
  String get transcriptionAppend => 'Додај испод';
  @override
  String get transcriptionReplace => 'Замени';
  @override
  String get settingsSectionSync => 'Синхронизација';
  @override
  String get syncNotConfigured => 'Није подешена за ову библиотеку';
  @override
  String get syncNeverSynced => 'Још није синхронизована';
  @override
  String syncLastSynced(String when) => 'Синхронизована $when';
  @override
  String get syncRunning => 'Синхронизација у току…';
  @override
  String syncScreenSubtitle(String library) => 'Библиотека $library';
  @override
  String get syncUrlLabel => 'Адреса фасцикле';
  @override
  String get syncUrlRequired => 'Унесите адресу сервера';
  @override
  String get syncUrlHint =>
      'Фасцикла мора да постоји. Копирајте адресу онако како је '
      'приказује сервер.';
  @override
  String get syncBackendWebdav => 'WebDAV сервер';
  @override
  String get syncBackendFolder => 'Локални фолдер';
  @override
  String get syncFolderLabel => 'Фолдер';
  @override
  String get syncFolderChoose => 'Изабери фолдер…';
  @override
  String get syncFolderHint =>
      'Фолдер на овом уређају који други алат држи синхронизованим — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Библиотека се са њим '
      'синхронизује као са сервером.';
  @override
  String get syncFolderRequired => 'Прво изаберите фолдер';
  @override
  String get syncHttpWarning =>
      'Нешифрована веза: у реду уз VPN или у локалној мрежи.';
  @override
  String get syncUserLabel => 'Корисник';
  @override
  String get syncUserHint => 'Оставите празно ако сервер не тражи акредитиве.';
  @override
  String get syncPasswordLabel => 'Лозинка';
  @override
  String get syncPasswordHint =>
      'Чува се у привеску кључева овог уређаја, никад у '
      'фајловима библиотеке.';
  @override
  String get syncPasswordKeepHint =>
      'Оставите празно да бисте задржали сачувану лозинку.';
  @override
  String get syncShowPassword => 'Прикажи лозинку';
  @override
  String get syncHidePassword => 'Сакриј лозинку';
  @override
  String get syncTestAction => 'Тестирај везу';
  @override
  String get syncTesting => 'Тестирање…';
  @override
  String get syncRetargetWarning =>
      'Са новом адресом или корисником следећа синхронизација '
      'почиње испочетка, као прва.';
  @override
  String get syncTestOk => 'Веза ради';
  @override
  String get syncModeFull => 'Пун режим';
  @override
  String get syncModeCompatible => 'Компатибилни режим';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Читање, писање и брисање';
  @override
  String get syncCapEtags => 'Отисци фајлова (ETag)';
  @override
  String get syncCapNoEtags => 'Без отисака фајлова (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Пореди величину и датум; у случају сумње поново преузима';
  @override
  String get syncCapGuarded => 'Заштићени уписи';
  @override
  String get syncCapUnguarded => 'Незаштићени уписи';
  @override
  String get syncCapUnguardedDetail =>
      'Проверава фајл на серверу непосредно пре уписа';
  @override
  String get syncCapMove => 'Преименује без поновног отпремања';
  @override
  String get syncCapNoMove => 'Без преименовања на серверу';
  @override
  String get syncCapNoMoveDetail =>
      'Преименовање постаје брисање и ново отпремање';
  @override
  String get syncCompatibleNote =>
      'У компатибилном режиму синхронизација ради исто, уз нешто '
      'више захтева.';
  @override
  String get syncTestInvalidUrl => 'Неважећа адреса';
  @override
  String get syncTestInvalidUrlHint =>
      'Унесите адресу http:// или https:// без корисника и '
      'лозинке у њој.';
  @override
  String get syncTestOffline => 'Сервер није доступан';
  @override
  String get syncTestOfflineHint =>
      'Да ли је VPN укључен? Адреса 10.x или 192.168.x ради само '
      'из исте мреже.';
  @override
  String get syncTestAuth => 'Корисник или лозинка су одбијени';
  @override
  String get syncTestAuthHint => 'Проверите их, па тестирајте поново.';
  @override
  String get syncTestNotFound => 'Фасцикла не постоји';
  @override
  String get syncTestNotFoundHint =>
      'Направите је на серверу или исправите адресу.';
  @override
  String get syncTestUnsupported => 'Није WebDAV фасцикла';
  @override
  String get syncTestUnsupportedHint => 'Сервер одговара, али не као WebDAV.';
  @override
  String get syncTestFailed => 'Тест није успео';
  @override
  String get syncSaveFailed =>
      'Подешавања нису сачувана: лозинка није могла бити сачувана овде.';
  @override
  String get syncTestCertificate => 'Сертификат није поуздан';
  @override
  String get syncTestCertificateHint =>
      'Сертификат се не може проверити. Веруј му само ако се његов отисак '
      'поклапа са оним који приказује сервер.';
  @override
  String get syncCertTrustTitle => 'Веровати овом сертификату?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Сертификат за $host не може да се провери.\n\nSHA-256 '
      'отисак:\n$fingerprint\n\nВеруј му само ако је то очекивани '
      'сертификат. Niman прихвата само овај сертификат за ово одредиште '
      'и ниједан други.';
  @override
  String get syncCertTrustAction => 'Веруј овом сертификату';
  @override
  String get syncCertTrustedTitle => 'Сертификат поуздан';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Заборавити овај сертификат?';
  @override
  String get syncCertForgetBody =>
      'Ово одредиште се поново проверава према спремишту сертификата уређаја и '
      'самопотписани сертификат ће морати да се потврди још једном. Ништа '
      'друго се не мења.';
  @override
  String get syncCertForgetAction => 'Заборави';
  @override
  String get syncNowAction => 'Синхронизуј сада';
  @override
  String get syncSectionServer => 'Сервер';
  @override
  String get syncServerRow => 'Адреса, корисник и лозинка';
  @override
  String get syncRetestTitle => 'Поново тестирај сервер';
  @override
  String syncProbedAgo(String when) => 'Последњи тест $when';
  @override
  String get syncDisconnectTitle => 'Искључи ову библиотеку';
  @override
  String get syncDisconnectSubtitle => 'Фајлови остају овде и на серверу';
  @override
  String get syncDisconnectConfirmTitle => 'Искључити синхронизацију?';
  @override
  String get syncDisconnectConfirmBody =>
      'Ова библиотека престаје да се синхронизује на овом '
      'уређају. Ниједан фајл се не брише, ни овде ни на серверу. '
      'Ако је поново повежете, прва синхронизација почиње '
      'испочетка.';
  @override
  String get syncDisconnectConfirm => 'Искључи';
  @override
  String get syncFirstTitle => 'Прва синхронизација';
  @override
  String get syncFirstIntro =>
      'Библиотека је упоређена са фасциклом на серверу:';
  @override
  String get syncFirstUpload => 'За отпремање';
  @override
  String get syncFirstDownload => 'За преузимање';
  @override
  String get syncFirstBoth => 'На обе стране';
  @override
  String get syncFirstBothHint => 'Исти: без преноса. Различити: за решавање';
  @override
  String get syncFirstNoDelete =>
      'Прва синхронизација ништа не брише, ни овде ни на серверу.';
  @override
  String get syncStartAction => 'Покрени';
  @override
  String syncMassTrashTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Преместити $count фајл у кош?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Преместити $count фајла у кош?'
      : 'Преместити $count фајлова у кош?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'На серверу недостаје $count од $total синхронизованих '
      'фајлова. То обично значи погрешну адресу, немонтиран NAS '
      'диск или фасциклу испражњену грешком.';
  @override
  String get syncMassTrashHint =>
      'Ако сте их заиста обрисали на другом уређају, потврдите: '
      'овде иду у кош.';
  @override
  String get syncMassTrashConfirm => 'Премести у кош';
  @override
  String syncMassDeleteTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Обрисати $count фајл са сервера?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Обрисати $count фајла са сервера?'
      : 'Обрисати $count фајлова са сервера?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Овде недостаје $count од $total синхронизованих фајлова. '
      'Ако их нисте ви обрисали, откажите и проверите фасциклу '
      'библиотеке.';
  @override
  String get syncMassDeleteConfirm => 'Обриши са сервера';
  @override
  String get syncStageConnecting => 'Повезивање са сервером…';
  @override
  String get syncStageComparing => 'Поређење са сервером…';
  @override
  String syncStageApplying(int done, int total) =>
      'Синхронизација · $done од $total';
  @override
  String get syncStatusWarnings => 'Синхронизована уз упозорења';
  @override
  String syncConflictsHeader(int count) =>
      'Измењено овде и на серверу · $count';
  @override
  String get syncConflictHint => 'Ниједна верзија није дирана';
  @override
  String get syncResolveAction => 'Реши';
  @override
  String syncFailuresHeader(int count) => 'Није синхронизовано · $count';
  @override
  String get syncFailuresHint => 'Нови покушај при следећој синхронизацији';
  @override
  String get syncAbortAuth => 'Сервер је одбио лозинку';
  @override
  String get syncAbortMissingPassword => 'Нема сачуване лозинке';
  @override
  String get syncAbortOffline => 'Сервер није доступан';
  @override
  String get syncAbortRemoteMissing => 'Фасцикла на серверу више не постоји';
  @override
  String get syncAbortUnsupported => 'Сервер више не ради као WebDAV';
  @override
  String get syncAbortFailed => 'Синхронизација није успела';
  @override
  String get syncAbortNotConfirmed => 'Синхронизација је отказана';
  @override
  String get syncAbortNothingTouched =>
      'Ниједан фајл није диран. Ваше измене остају овде до '
      'следеће успешне синхронизације.';
  @override
  String syncLastSuccess(String when) =>
      'Последња успешна синхронизација $when';
  @override
  String get syncNoSuccessYet => 'Још нема успешне синхронизације';
  @override
  String get syncUpdatePasswordAction => 'Ажурирај лозинку';
  @override
  String get syncRetryAction => 'Покушај поново';
  @override
  String get syncOpenSettingsAction => 'Подешавања';
  @override
  String syncTrashedSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Синхронизовано · $count фајл обрисан другде је у кошу'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Синхронизовано · $count фајла обрисана другде су у кошу'
      : 'Синхронизовано · $count фајлова обрисаних другде је у кошу';
  @override
  String syncConflictsSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Синхронизовано · $count конфликт за решавање'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Синхронизовано · $count конфликта за решавање'
      : 'Синхронизовано · $count конфликата за решавање';
  @override
  String get syncShowAction => 'Прикажи';
  @override
  String get syncConflictTitle => 'Реши конфликт';
  @override
  String get syncConflictBinary =>
      'Није текстуални фајл: изаберите коју копију да задржите.';
  @override
  String get syncConflictKeepNote =>
      'Копија коју не задржите остаје у историји белешке.';
  @override
  String get syncKeepLocal => 'Задржи верзију овог уређаја';
  @override
  String get syncKeepRemote => 'Задржи верзију са сервера';
  @override
  String get syncConflictLoadFailed => 'Није могуће прочитати обе верзије';
  @override
  String get syncResolveFailed => 'Није могуће решити конфликт';
  @override
  String get syncResolved => 'Конфликт је решен';
  @override
  String get syncConflictMoved =>
      'Једна од верзија се у међувремену променила: сукоб је поново учитан, '
      'изаберите поново.';
  @override
  String get syncSectionWhen => 'Када синхронизовати';
  @override
  String get syncAutoTitle => 'Аутоматски';
  @override
  String get syncAutoSubtitle => 'После измена, при отварању и у размацима';
  @override
  String get syncIntervalTitle => 'Провери сервер сваких';
  @override
  String get syncIntervalSubtitle => 'Само док је апликација отворена';
  @override
  String get syncIntervalDialogBody =>
      'Да бисте видели измене направљене на другим уређајима док је апликација '
      'отворена. Уз „Никад“ — само после измена и при отварању.';
  @override
  String syncIntervalMinutes(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count минут',
    (2 || 3 || 4, < 12 || > 14) => '$count минута',
    _ => '$count минута',
  };
  @override
  String get syncIntervalNever => 'Никад';
  @override
  String get syncWifiOnlyTitle => 'Само Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'На мобилним подацима синхронизуј само ручно';
  @override
  String syncPendingChanges(int count) => switch ((count % 10, count % 100)) {
    (1, != 11) => '$count измена чека',
    (2 || 3 || 4, < 12 || > 14) => '$count измене чекају',
    _ => '$count измена чека',
  };
  @override
  String syncRetryIn(String wait) => 'нови покушај за $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds с';
  @override
  String syncWaitMinutes(int minutes) => '$minutes мин';
  @override
  String get syncWaitingForWifi => 'Чека се Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Чека се веза';
  @override
  String get syncMobileDataHint =>
      '„Синхронизуј сада“ ипак користи мобилне податке.';
  @override
  String get syncQueueKeptHint =>
      'Измене остају овде, чак и ако затворите апликацију, и саме одлазе када '
      'сервер одговори.';
  @override
  String get syncAutoPaused => 'Аутоматска синхронизација је паузирана';
  @override
  String get syncPausedAuthHint =>
      'Наставља се када ажурирате лозинку или синхронизујете ручно.';
  @override
  String get syncPausedServerHint =>
      'Наставља се када исправите адресу или синхронизујете ручно.';
  @override
  String get syncPausedConfirmHint =>
      '„Синхронизуј сада“ показује шта би било уклоњено и прво пита.';
  @override
  String get syncNeedsConfirmation => 'Чека вашу потврду';
  @override
  String get syncMergeIntro =>
      'Измене које се не преклапају већ су спојене; тамо где се преклапају, '
      'изаберите шта да задржите.';
  @override
  String get syncMergeClean =>
      'Две верзије се спајају саме: ништа се не преклапа.';
  @override
  String get syncMergeNoBase =>
      'Нема заједничке верзије за спајање: где год се две копије разликују, '
      'бираш ти.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Преклапање $index од $total';
  @override
  String get syncMergeFromLocal => 'Са овог уређаја';
  @override
  String get syncMergeFromRemote => 'Са сервера';
  @override
  String get syncMergeRemovedLines => 'Уклоњени редови';
  @override
  String get syncMergeAbsentLines => 'Нема у овој копији';
  @override
  String get syncMergeKeepLocal => 'Моји';
  @override
  String get syncMergeKeepRemote => 'Серверови';
  @override
  String get syncMergeKeepBoth => 'Оба';
  @override
  String get syncMergeSave => 'Сачувај спајање';
  @override
  String get syncMergeKeepWhole => 'Или задржите једну целу копију';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Прескочи';
  @override
  String get welcomeNext => 'Даље';
  @override
  String get welcomeBack => 'Назад';
  @override
  String get welcomeStart => 'Почни да пишеш';
  @override
  String get welcomeClose => 'Затвори';
  @override
  String get welcomeNotesTitle => 'Твоје белешке су датотеке';
  @override
  String get welcomeNotesBody =>
      'Једна белешка је једна .md датотека, у фасциклама које одабереш. '
      'Без налога и без нашег формата: твоје су и без Нимана, а '
      'синхронизују се са твојим сервером.';
  @override
  String get welcomeModesTitle => 'Пиши како ти одговара';
  @override
  String get welcomeModesBody =>
      'Гледај белешку обликовану већ док пишеш или пиши њен Markdown. Са '
      '[[ повезујеш другу белешку; формуле и дијаграми цртају се сами.';
  @override
  String get welcomeKindsTitle => 'Белешка може бити и више';
  @override
  String get welcomeKindsBody =>
      'Листа за куповину, табла, шпил картица, презентација. Мења се '
      'само приказ: датотека остаје белешка.';
  @override
  String get welcomeWorkTitle => 'Прихвати се нечег великог';
  @override
  String get welcomeWorkBody =>
      'Пројекат држи на окупу роман, курс, завршни рад или софтвер. На '
      'табли распоређујеш белешке и слике и повезујеш их стрелицама.';
  @override
  String get welcomeReadTitle => 'Читај и учи';
  @override
  String get welcomeReadBody =>
      'PDF-ови, књиге и стрипови отварају се тамо где је читање стало. '
      'Оно што истакнеш иде у белешку и може постати картице за '
      'понављање.';
  @override
  String get welcomeDaysTitle => 'Држи дане на оку';
  @override
  String get welcomeDaysBody =>
      'Задаци са роковима и подсетницима, белешка на дан у дневнику, '
      'догађаји у календару. Почетна скупља оно што ти данас треба.';
  @override
  String get welcomeQuestionTitle => 'Јеси ли већ писао Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Ово само одређује како апликација креће. Сваки уређивач '
      'можеш укључити или искључити у Подешавања → Уређивач било '
      'када.';
  @override
  String get welcomeAnswerNone => 'Никад';
  @override
  String get welcomeAnswerNoneHint =>
      'Живи уређивач, а Markdown извор се не нуди док га не '
      'укључиш.';
  @override
  String get welcomeAnswerSome => 'Мало';
  @override
  String get welcomeAnswerSomeHint =>
      'Живи уређивач отвара белешке; Markdown извор је један '
      'прекидач даље.';
  @override
  String get welcomeAnswerFluent => 'Стално';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown извор, како апликација долази.';
  @override
  String get welcomeTourOffer => 'Покажи ми апликацију';
  @override
  String get welcomeTourOfferNote =>
      'Обилазак почиње кад је твоја прва библиотека отворена, и '
      'показује на праве контроле.';
  @override
  String get welcomeDeckCommand => 'Шта Niman зна';
  @override
  String get welcomeTourCommand => 'Крени у обилазак';
  @override
  String get tourDone => 'Готово';
  @override
  String get tourOfferTitle => 'Да те проведем?';
  @override
  String get tourOfferBody =>
      'Неколико корака кроз апликацију, показујући на праве '
      'контроле. Можеш стати на било ком кораку и касније наставити '
      'из палете наредби.';
  @override
  String get tourOfferYes => 'Покажи ми';
  @override
  String get tourOfferNo => 'Не сада';
  @override
  String get tourTreeTitle => 'Твоја библиотека';
  @override
  String get tourTreeBody =>
      'Ово је фасцикла коју си одабрао, фасцикла по фасцикла. Све '
      'што учиниш датотеци изван Nimana појављује се овде чим '
      'стигне.';
  @override
  String get tourCreateTitle => 'Створи белешку';
  @override
  String get tourCreateBody =>
      'Белешке, спискови, гласовне белешке, шаблони, фасцикле и брза '
      'белешка почињу овде.';
  @override
  String get tourNoteTitle => 'Једна белешка одједном';
  @override
  String get tourNoteBody =>
      'Белешка на екрану; оне које си отворио остају у картицама '
      'изнад, а други се оквир може отворити поред у широком '
      'прозору.';
  @override
  String get tourModesTitle => 'Три начина писања';
  @override
  String get tourModesBody =>
      'Пиши Markdown извор, пиши га онако како се чита, или га '
      'читај — овај је прекидач по белешци, а подешавање библиотеке '
      'одлучује шта се отвара.';
  @override
  String get tourToolbarTitle => 'Алатна трака';
  @override
  String get tourToolbarBody =>
      'Обликовање у реду у којем јеси, и исте радње десним кликом. '
      'Свака конструкција коју Niman чита је у подсетном листу.';
  @override
  String get tourCheatsheetTitle => 'Свака конструкција, написана поред';
  @override
  String get tourCheatsheetBody =>
      'Ово је подсетни лист. Сваки пример може да се копира, а '
      'Убаци га ставља у белешку коју имаш отворену.';
  @override
  String get tourCheatsheetOpen => 'Отвори га';
  @override
  String get tourDockTitle => 'Структура, означења, историја';
  @override
  String get tourDockBody =>
      'Структура белешке, њена означења и њене прошле верзије, '
      'поред. На телефону изборник белешке отвара иста три.';
  @override
  String get tourLibraryTitle => 'Мени библиотеке';
  @override
  String get tourLibraryBody =>
      'Твоја библиотека има име на врху траке. Њен мени отвара другу '
      'библиотеку, приказује синхронизацију, увози фасциклу и затвара '
      'ову.';
  @override
  String get tourPlacesBody =>
      'Почетна, Белешке, Задаци, Дневник, Књиге, Учење, Пројекти и '
      'Статистика, свако са својим именом. Десни клик на једно отвара '
      'његов мени: отвори га уз белешке или га сакриј са траке.';
  @override
  String get tourBarBody =>
      'Четири места која највише користиш; бирају се у Подешавања → '
      'Навигација. Остала су под Више.';
  @override
  String get tourColumnTitle => 'Колона за свако место';
  @override
  String get tourColumnBody =>
      'Уз белешке свако место има своју колону: стабло Белешки, приказе '
      'Задатака, месец Дневника, полице Књига, шпилове Учења. Притисак на '
      'место на коме си приказује је или скрива.';
  @override
  String get tourSearchBody =>
      'Белешке, задаци, наредбе и подешавања у једној претрази: упиши да '
      'скочиш на једно од њих или га покренеш.';
  @override
  String get tourCreatePhoneBody =>
      'Плус отвара лист Ново: белешку, задатак, догађај, данашњи унос у '
      'дневник и остало. Задржан ради оно чему је место намењено.';
  @override
  String get tourMoreBody =>
      'Места која трака изоставља, затим библиотека — промена, '
      'синхронизација, увоз, кош — и Подешавања.';
  @override
  String get tourNotePhoneBody =>
      'Белешка на екрану. Отворене белешке остају отворене: број на њеној '
      'траци отвара њихов списак.';
  @override
  String welcomePageOf(int page, int of) => '$page од $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Означи уграђене квадратиће';
  @override
  String get cascadeChecklistSubtitle =>
      'Означавање квадратића означава и оне уграђене испод. '
      'Уклањање ознаке их оставља какви јесу.';
  @override
  String get linkPreviewTitle => 'Преглед веза';
  @override
  String get linkPreviewSubtitle =>
      'Задржите показивач изнад везе у приказу читања или држите Ctrl (⌘ на '
      'Mac-у) изнад ње у уреднику да бисте у малој картици видели белешку '
      'на коју води. На екрану осетљивом на додир дуго притисните везу у '
      'приказу читања.';
  @override
  String get linkPreviewOpen => 'Отвори';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Поново изгради индекс';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Да ли сте мислили $fix?';
  @override
  String get templateHintNoFix =>
      'Нема предложене исправке — текст остаје како је написан.';
  @override
  String get templateHintFixAction => 'Исправи';
  @override
  String get templateHintDismissAction => 'Одбаци';
  @override
  String templateProblems(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count проблем у овом шаблону'
      : '$count проблема у овом шаблону';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Наслови у $named';
  @override
  String wikilinkBlocksIn(String named) => 'Блокови у $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Наслови у целој библиотеци';
  @override
  String get wikilinkBlocksEverywhere => 'Блокови у целој библиотеци';
  @override
  String wikilinkPlacesIn(String named) => 'Места у $named';
  @override
  String get wikilinkThisNote => 'ова белешка';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ниједан наслов се не поклапа са „$query".';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ниједан блок се не поклапа са „$query".';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ниједна белешка се не поклапа са „$query".';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Ниједна датотека не одговара „$query”.';
  @override
  String get wikilinkNoHeading => 'ова белешка нема наслов с тим именом';
  @override
  String get wikilinkNoBlock => 'ова белешка нема блок с тим ИД-ом';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ниједна белешка у библиотеци нема такав наслов';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ниједна белешка у библиотеци нема блок с тим ИД-ом';
  @override
  String get wikilinkNoNote => 'ништа у библиотеци нема то име или алијас';
  @override
  String wikilinkAlias(String alias) => 'алијас $alias';
  @override
  String get wikilinkBookNote =>
      'Страница се бира, не именује из списка: упишите њен број.';
  @override
  String get wikilinkFooterMove => 'помери';
  @override
  String get wikilinkFooterOr => 'или';
  @override
  String get wikilinkFooterInsert => 'уметни';
  @override
  String get wikilinkFooterClose => 'затвори';
  @override
  String get suggesterPageHint => 'упишите број';
  @override
  String get suggesterChapterHint => 'именујте датотеку у књизи';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'отворене витичасте заграде без затварања: ништа не затвара ово заменско '
      'место';
  @override
  String get templateProblemEmptyPlaceholder =>
      'празно заменско место: нема имена између заграда';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'непознато заменско место „$name"';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name" нема ознаку: ништа не пита, а заменско место остаје на месту';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name" нема име: ништа не броји, а заменско место остаје на месту';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name" не прима филтере: карична се не поставља, а заменско место '
      'остаје на месту';
  @override
  String get templateProblemUnclosedQuote =>
      'незатворен наводник у формату датума: све после њега чита се као обичан '
      'текст';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'непознат токен датума „$token"';
  @override
  String get templateProblemEmptyFilter =>
      'празан филтер: нема имена после „|"';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter" помера датум: помак примају само $formats, и само пре било '
      'ког '
      'другог филтера';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter" није помак датума: помак су број и јединица, као „+7d" или '
      '„-1w"';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter" се качи на $units, а не на „$unit"';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter" треба број за своју ширину, а „$argument" то није';
  @override
  String templateProblemUnknownFilter(String name) => 'непознат филтер „$name"';
  @override
  String get diagramTitle => 'Дијаграм';

  @override
  String get fullScreen => 'Цео екран';
  @override
  String get commandInsertDiagram => 'Убаци дијаграм…';

  @override
  String get toolbarDiagram => 'Дијаграм';

  @override
  String diagramAllKinds(int count) => 'Свих $count врста';

  @override
  String get diagramCommonKinds => 'Уобичајене врсте';

  @override
  String diagramOpensBuilder(String kind) => '$kind, отвара градитеља';

  @override
  String diagramInsertsStarter(String kind) => '$kind, убацује шаблон';

  @override
  String get diagramKindFlowchart => 'Дијаграм тока';

  @override
  String get diagramHintFlowchart => 'Кораци и избори';

  @override
  String get diagramKindSequence => 'Секвенца';

  @override
  String get diagramHintSequence => 'Поруке редом';

  @override
  String get diagramKindPie => 'Кружни';

  @override
  String get diagramHintPie => 'Делови целине';

  @override
  String get diagramKindGantt => 'Гант';

  @override
  String get diagramHintGantt => 'Задаци по датумима';

  @override
  String get diagramKindMindMap => 'Мапа ума';

  @override
  String get diagramHintMindMap => 'Идеје око теме';

  @override
  String get diagramKindTimeline => 'Временска линија';

  @override
  String get diagramHintTimeline => 'Догађаји редом';

  @override
  String get diagramKindClass => 'Класе';

  @override
  String get diagramHintClass => 'Типови и односи';

  @override
  String get diagramKindState => 'Стања';

  @override
  String get diagramHintState => 'Стања и прелази';

  @override
  String get diagramKindEr => 'Ентитети и односи';

  @override
  String get diagramHintEr => 'Ентитети и везе';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Људи и системи';

  @override
  String get diagramKindRequirement => 'Захтеви';

  @override
  String get diagramHintRequirement => 'Потребе и испуњења';

  @override
  String get diagramKindJourney => 'Корисничко путовање';

  @override
  String get diagramHintJourney => 'Како је текао задатак';

  @override
  String get diagramKindGitGraph => 'Git граф';

  @override
  String get diagramHintGitGraph => 'Гране и комити';

  @override
  String get diagramKindKanban => 'Канбан';

  @override
  String get diagramHintKanban => 'Картице у колонама';

  @override
  String get diagramKindQuadrant => 'Квадрант';

  @override
  String get diagramHintQuadrant => 'Тачке на две осе';

  @override
  String get diagramKindXyChart => 'XY графикон';

  @override
  String get diagramHintXyChart => 'Траке и линије';

  @override
  String get diagramKindSankey => 'Санки';

  @override
  String get diagramHintSankey => 'Токови међу чворовима';

  @override
  String get diagramKindBlock => 'Блок';

  @override
  String get diagramHintBlock => 'Блокови на мрежи';

  @override
  String get diagramKindPacket => 'Пакет';

  @override
  String get diagramHintPacket => 'Поља по битовима';

  @override
  String get diagramKindRadar => 'Радар';

  @override
  String get diagramHintRadar => 'Криве преко оса';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Стабло као површине';

  @override
  String get diagramKindArchitecture => 'Архитектура';

  @override
  String get diagramHintArchitecture => 'Услуге и везе';

  @override
  String get commandExpandSelection => 'Прошири избор';

  @override
  String get commandShrinkSelection => 'Сузи избор';

  @override
  String get commandGoToHeading => 'Иди на наслов';

  @override
  String get commandGoToLine => 'Иди на ред';

  @override
  String get commandNextHeading => 'Следећи наслов';

  @override
  String get commandPreviousHeading => 'Претходни наслов';

  @override
  String get commandToggleFold => 'Скупи или прошири';

  @override
  String get commandFoldAll => 'Скупи све';

  @override
  String get commandUnfoldAll => 'Прошири све';

  @override
  String goToLineHint(int line, int lines) =>
      'Ред $line од $lines. Унесите број реда или ред:колона.';

  @override
  String get commandInsertTemplate => 'Убаци шаблон';
  @override
  String get commandInsertColumns => 'Убаци колоне';

  @override
  String get commandInsertEisenhower => 'Уметни Ајзенхауерову матрицу';

  @override
  String get eisenhowerMatrix => 'Ајзенхауерова матрица';

  @override
  String get commandInsertMindMap => 'Убаци мапу ума';

  @override
  String get commandConvertListToMindMap => 'Претвори листу у мапу ума';
  @override
  String get commandMoveLineUp => 'Помери ред горе';
  @override
  String get commandMoveLineDown => 'Помери ред доле';
  @override
  String get commandDuplicateLineUp => 'Дуплирај ред нагоре';
  @override
  String get commandDuplicateLineDown => 'Дуплирај ред надоле';
  @override
  String get commandDeleteLine => 'Обриши ред';
  @override
  String get commandInsertLineBelow => 'Уметни ред испод';
  @override
  String get commandInsertLineAbove => 'Уметни ред изнад';
  @override
  String get commandSelectLine => 'Изабери ред';

  @override
  String get commandFormatTable => 'Форматирај табелу';
  @override
  String get commandGoToMatchingBracket => 'Иди на одговарајућу заграду';
  @override
  String get commandToggleComment => 'Укључи/искључи коментар';
  @override
  String get commandJoinLines => 'Споји редове';
  @override
  String get commandUpperCase => 'Претвори у велика слова';
  @override
  String get commandLowerCase => 'Претвори у мала слова';
  @override
  String get commandTitleCase => 'Претвори у велика почетна слова';
  @override
  String get commandSortLinesAscending => 'Сортирај редове узлазно';
  @override
  String get commandSortLinesDescending => 'Сортирај редове силазно';
  @override
  String get toolMindMapSubtitle => 'Замењује листу на курзору мапом ума';

  @override
  String get toolMindMapNeedsList => 'Курзор није у листи';

  @override
  String get toolEisenhowerSubtitle => 'Мрежа хитних и важних задатака';

  @override
  String get eisenhowerUrgent => 'Хитно';

  @override
  String get eisenhowerNotUrgent => 'Није хитно';

  @override
  String get eisenhowerImportant => 'Важно';

  @override
  String get eisenhowerNotImportant => 'Није важно';

  @override
  String get toolNeedsEditor => 'Белешка није отворена у уређивачу';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Препознавање текста';

  @override
  String get ocrIntro =>
      'Чита текст скенираних PDF-ова и слика у белешку поред њих. '
      'Све ради на овом уређају: механизам и сваки језик преузимају '
      'се једном, када први пут затребају.';

  @override
  String get ocrEngineTitle => 'Механизам';

  @override
  String get ocrEngineSystem => 'Системска библиотека';

  @override
  String get ocrEngineBundled => 'Укључен у апликацију';

  @override
  String get ocrEngineUnavailable => 'Нема механизма за овај уређај';

  @override
  String get ocrEngineDeleteTitle => 'Избрисати механизам?';

  @override
  String get ocrQualityTitle => 'Квалитет';

  @override
  String get ocrQualityFast => 'Брзи';

  @override
  String get ocrQualityBest => 'Најбољи';

  @override
  String get ocrQualityHint =>
      'Брзи: 1–4 MB по језику, брз на сваком уређају. Најбољи: '
      '10–15 MB по језику, бољи на тешким скеновима, два до три '
      'пута спорији. Сваки квалитет има своје језике.';

  @override
  String get ocrLanguageTitle => 'Подразумевани језик';

  @override
  String get ocrAlsoTitle => 'Други језик';

  @override
  String get ocrAlsoSubtitle => 'За странице на којима се мешају два језика';

  @override
  String get ocrAlsoNone => 'Ниједан';

  @override
  String ocrOnDevice(String size) => 'На овом уређају · $size';

  @override
  String get ocrOtherLanguages => 'Остали језици';

  @override
  String ocrSearchLanguages(int count) => 'Претражи $count језика';

  @override
  String get ocrLanguageDefault => 'Подразумевани';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Избрисати $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Ослобађа се $size. Датотека ће се поново преузети када је '
      'препознавање текста затреба.';

  @override
  String get ocrRecognizeAction => 'Препознај текст';

  @override
  String get ocrPagesTitle => 'Странице';

  @override
  String ocrPagesAll(int count) => 'Све ($count)';

  @override
  String ocrPagesThis(int page) => 'Ова страница ($page)';

  @override
  String get ocrPagesFrom => 'Од';

  @override
  String get ocrPagesTo => 'до';

  @override
  String get ocrSavedAs => 'Чува се као';

  @override
  String get ocrSavedAsHint =>
      'Белешка поред датотеке, један одељак по страници. Претрага '
      'је проналази као сваку белешку.';

  @override
  String get ocrPdfHasText =>
      'Овај PDF већ садржи текст: можда га не треба препознавати.';

  @override
  String ocrNeedsDownload(String size) => 'Прво преузимање од $size';

  @override
  String get ocrNeedsDownloadHint => 'Само једном: затим ради без мреже.';

  @override
  String get ocrDownloadAndRecognize => 'Преузми и препознај';

  @override
  String ocrRecognizing(int page, int total) =>
      'Препознавање стр. $page од $total';

  @override
  String get ocrPreparing => 'Преузима се оно што треба препознавању…';

  @override
  String ocrRecognized(int words) => 'Текст препознат · речи: $words';

  @override
  String get ocrOpenText => 'Отвори текст';

  @override
  String get ocrFailed => 'Препознавање текста није успело';

  @override
  String get commandNeedOcrFile => 'Потребан је PDF или слика на екрану';

  @override
  String get ocrTextTitle => 'Текст';

  @override
  String get ocrScanTitle => 'Скен';

  @override
  String get ocrOpenAsNote => 'Отвори као белешку';

  @override
  String get ocrShowText => 'Прикажи текст';

  @override
  String get ocrHideText => 'Сакриј текст';

  @override
  String get ocrCopyText => 'Копирај';
  @override
  String get ocrAreaTitle => 'Препознати текст';
  @override
  String get ocrAreaAction => 'Текст области';
  @override
  String get ocrAreaNothing => 'Текст није пронађен.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'стр. $page: редови без места на скену: $lines. Белешке се ту '
      'везују за целу страницу.';

  @override
  String ocrRecognizeAgain(int page) => 'Поново препознај стр. $page';

  @override
  String get captureWebPage => 'Сачувај веб-страницу';

  @override
  String get capturePageField => 'Страница';

  @override
  String get captureFromClipboard => 'Узето из оставе.';

  @override
  String get captureInvalidUrl => 'Веб-адреса почиње са http:// или https://.';

  @override
  String get captureRead => 'Прочитај';

  @override
  String get captureDownloading => 'Преузимање…';

  @override
  String captureDownloaded(String size) => 'Преузето · $size';

  @override
  String captureFewWords(int words) => 'Пронађено само речи: $words';

  @override
  String get captureRunningBrowser => 'Страница се покреће у прегледачу…';

  @override
  String get captureBrowserPrivacy =>
      'Прегледач ради скривено, са сопственим профилом који се после брише: '
      'ваш прегледач и његове пријаве остају нетакнути.';

  @override
  String get captureReadInBrowser =>
      'Прочитано након покретања странице у прегледачу';

  @override
  String get captureNoArticle =>
      'Чланак није пронађен: белешка задржава наслов, опис и везу.';

  @override
  String get captureTitleField => 'Наслов';

  @override
  String get captureFolderField => 'Фасцикла';

  @override
  String get captureAddTag => 'Додај ознаку';

  @override
  String get capturePreview => 'Преглед';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Речи: $words · $minutes мин';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Преузми слике ($count) у $folder/';

  @override
  String get captureRemoved => 'Уклоњено';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Скрипте: $scripts, стилови: $styles';

  @override
  String get captureRemovedMenu => 'Навигациони мени';

  @override
  String get captureRemovedBanner => 'Банер о колачићима';

  @override
  String captureRemovedAround(int words) => 'Остатак странице · речи: $words';

  @override
  String get captureSaveNote => 'Сачувај белешку';

  @override
  String get captureSaving => 'Чување…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman није могао да прочита ову страницу: текст приказује тек након '
      'пријаве или скрипте која није могла да се покрене. [Отворите '
      'везу](<$url>) да бисте је прочитали.';

  @override
  String get captureFailScheme =>
      'Могу да се сачувају само http и https странице.';

  @override
  String get captureFailRedirects => 'Страница преусмерава превише пута.';

  @override
  String get captureFailTimeout => 'Страница није одговорила на време.';

  @override
  String get captureFailTooLarge => 'Страница је већа од 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Ово није веб-страница: датотека, PDF или слика.';

  @override
  String captureFailStatus(String code) => 'Сајт је одговорио грешком ($code).';

  @override
  String get captureFailNetwork => 'Страница није доступна: проверите везу.';

  @override
  String get captureDropHint => 'Отпустите да сачувате ову страницу';

  @override
  String get captureDropDetail => 'Са њом се отвара прозор за чување.';

  @override
  String get captureSaveToNiman => 'Сачувај у Niman';

  @override
  String get captureBackgroundHint =>
      'Враћате се у прегледач; обавештење ће јавити када белешка буде спремна.';

  @override
  String get captureAppendToNote => 'Додај у белешку';

  @override
  String get captureAppend => 'Додај';

  @override
  String captureReadingHost(String host) => 'Читање странице $host…';

  @override
  String captureSavedTitle(String title) => 'Сачувано: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · речи: $words · слика: $images';

  @override
  String get captureSavedUnreadable => 'Сачувано без чланка';

  @override
  String captureUnreadableBody(String host) =>
      '$host није могао да се прочита: задржани су наслов, опис и веза';

  @override
  String captureQuoteAdded(String note) => 'Цитат додат у $note';

  @override
  String captureQuoteFrom(String title) => 'из „$title“';

  @override
  String captureFailedTitle(String host) => 'Није могуће сачувати $host';

  @override
  String get captureShowFolder => 'Прикажи фасциклу';

  @override
  String get captureOpen => 'Отвори';

  @override
  String get captureQuote => 'Цитат';

  @override
  String captureNewNoteIn(String folder) => 'Нова белешка у $folder';

  @override
  String captureDownloadPicturesTo(String folder) => 'Преузми слике у $folder/';

  @override
  String get highlightAction => 'Истакни';

  @override
  String get highlightMark => 'Истицање';
  @override
  String get gatherHighlightsAction => 'Прикупи истакнуто';
  @override
  String get gatherHighlightsEmpty =>
      'Још ништа није истакнуто ни коментарисано.';
  @override
  String get gatherHighlightsKeep => 'Задржи у белешци са анотацијама';
  @override
  String get gatherHighlightsKept => 'Задржано у белешци са анотацијама.';
  @override
  String get gatherHighlightsHeading => 'Истакнуто';

  @override
  String get highlightRemove => 'Уклони истицање';

  @override
  String get highlightFailed => 'Истицање није могло да се сачува';

  @override
  String get highlightYellow => 'Жута';

  @override
  String get highlightGreen => 'Зелена';

  @override
  String get highlightBlue => 'Плава';

  @override
  String get highlightPink => 'Розе';

  @override
  String get selectionListen => 'Слушај';

  @override
  String get highlightInYellow => 'Истакни жутом';

  @override
  String get highlightInGreen => 'Истакни зеленом';

  @override
  String get highlightInBlue => 'Истакни плавом';

  @override
  String get highlightInPink => 'Истакни розом';

  @override
  String get otherApps => 'Друге апликације';

  @override
  String otherAppsCount(int count) =>
      'Преводиоци, асистенти, претрага · $count';

  @override
  String get otherAppsPinned => 'Закачене';

  @override
  String get otherAppsAll => 'Све';

  @override
  String get otherAppsPinHint =>
      'Чиода ставља апликацију на први лист, изнад „Друге апликације“.';

  @override
  String otherAppsFailed(String app) => '$app није могла да преузме текст';

  @override
  String get otherAppsBack => 'Назад на Више';

  @override
  String get highlightCopy => 'Копирај';

  @override
  String get pasteAsMarkdown => 'Налепи као Markdown';

  @override
  String get pastedAsTable => 'Налепљено као табела';

  @override
  String get pastedAsLink => 'Налепљено као веза';

  @override
  String get pasteAsText => 'Налепи као текст';

  @override
  String attachFailed(String name) => '$name није могуће приложити';

  @override
  String get pastedAsMarkdown => 'Налепљено као Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Налепљено као Markdown · са везом ка $host';

  @override
  String get settingsAreaNavigation => 'Навигација';

  @override
  String get navigationIntro =>
      'Превуците место где желите; скривено остаје у палети команди. На '
      'рачунару колона слева приказује сва осим скривених, овим редом.';

  @override
  String get navigationScopeLibrary => 'Ова библиотека';

  @override
  String get navigationScopeDevice => 'Само на овом уређају';

  @override
  String get tabMore => 'Више';
  @override
  String get navigationPhoneBar => 'Трака телефона';
  @override
  String get navigationSectionBar => 'У траци';
  @override
  String get navigationSectionMore => 'Под „Више“';
  @override
  String get navigationSectionHidden => 'Скривена';
  @override
  String get navigationNothingHidden => 'Ништа није скривено';
  @override
  String get navigationMoveToBar => 'Премести у траку';
  @override
  String get navigationMoveUnderMore => 'Премести под „Више“';
  @override
  String get navigationBarFull =>
      'У траку стају четири места: прво једно извадите';
  @override
  String get navigationLastInBar => 'Једно место увек остаје у траци';
  @override
  String navigationNotInBar(String place) => '$place не може бити у траци';
  @override
  String backToPlace(String place) => 'назад на $place';
  @override
  String get morePlaces => 'Места';
  @override
  String get moreImportConvert => 'Увоз и претварање';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 сукоб' : '$count сукоба';
  @override
  String get navigationAlwaysShown => 'Увек приказано';
  @override
  String get featuresTitle => 'Функције';
  @override
  String get featureOffInFeatures => 'Искључено у Функцијама';
  @override
  String get featureOffInLibrary => 'Искључено у овој библиотеци';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Искључено у овој библиотеци: $feature';
  @override
  String get featureNameSearch => 'Претрага';
  @override
  String get featureNameQuickNote => 'Брза белешка';
  @override
  String get featureNameTemplates => 'Шаблони';
  @override
  String get featureNameCapture => 'Чување веб-страница';
  @override
  String get featureNameTodo => 'Задаци и подсећања';
  @override
  String get featureNameJournal => 'Дневник';
  @override
  String get featureNameCalendar => 'Календар';
  @override
  String get featureNameLists => 'Листе';
  @override
  String get featureNameShopping => 'Листе за куповину';
  @override
  String get featureNameAudio => 'Гласовне белешке';
  @override
  String get featureNameTranscription => 'Транскрипција';
  @override
  String get featureNameSlides => 'Презентације';
  @override
  String get featureNameFlashcards => 'Картице и учење';
  @override
  String get featureNameReaders => 'Читачи PDF-а, EPUB-а и стрипова';
  @override
  String get featureNameAnnotations => 'Анотације';
  @override
  String get featureNameOcr => 'Препознавање текста';
  @override
  String get featureNameHome => 'Почетна';
  @override
  String get featureNameWidgets => 'Виџети почетног екрана';
  @override
  String get featuresDescription =>
      'Шта ова библиотека користи. Искључивање не брише ништа из ваших '
      'датотека.';
  @override
  String get featuresPresetLabel => 'Шаблон';
  @override
  String get featurePresetEverything => 'Све';
  @override
  String get featurePresetWriting => 'Писање';
  @override
  String get featurePresetNotesOnly => 'Само белешке';
  @override
  String get featurePresetTasks => 'Задаци и дневник';
  @override
  String get featurePresetCustom => 'Прилагођено';
  @override
  String get featurePresetEverythingHint => 'цела апликација';
  @override
  String get featurePresetWritingHint => 'белешке, претрага, шаблони, читачи';
  @override
  String get featurePresetNotesOnlyHint => 'белешке, претрага, везе';
  @override
  String get featurePresetTasksHint => 'задаци, дневник, календар, Почетна';
  @override
  String get featuresSectionFinding => 'Тражење и писање';
  @override
  String get featuresSectionPlanning => 'Планирање';
  @override
  String get featuresSectionKinds => 'Врсте белешки';
  @override
  String get featuresSectionReading => 'Читање';
  @override
  String get featuresSectionAround => 'Око апликације';
  @override
  String featureNeeds(String feature) => 'Захтева: $feature';
  @override
  String get featureAboutSearch => 'Проналази речи у свим белешкама';
  @override
  String get featureAboutQuickNote => 'Једна белешка увек при руци';
  @override
  String get featureAboutTemplates => 'Нове белешке које су већ попуњене';
  @override
  String get featureAboutCapture => 'Чува веб-странице и цитате као белешке';
  @override
  String get featureAboutTodo =>
      'Ствари које треба урадити у todo.txt, с подсећањима';
  @override
  String get featureAboutJournal => 'Једна белешка дневно';
  @override
  String get featureAboutCalendar => 'Догађаји у calendar.txt, с подсећањима';
  @override
  String get featureAboutLists => 'Белешке са ставкама за означавање';
  @override
  String get featureAboutShopping => 'Шта купити и колико';
  @override
  String get featureAboutAudio => 'Гласовни снимци у белешци';
  @override
  String get featureAboutTranscription => 'Претвара гласовне снимке у текст';
  @override
  String get featureAboutSlides => 'Белешке приказане као презентација';
  @override
  String get featureAboutFlashcards =>
      'Картице с питањем и одговором, за учење напамет';
  @override
  String get featureAboutKanban =>
      'Картице које прелазе из колоне у колону како посао напредује';
  @override
  String get featureAboutReaders =>
      'Отвара PDF-ове, књиге и стрипове у Niman-у';
  @override
  String get featureAboutAnnotations =>
      'Истицања и коментари на оно што читате';
  @override
  String get featureAboutCatalogs =>
      'Проналази и преузима књиге из онлајн каталога';
  @override
  String get featureAboutOcr => 'Чита текст са слика и скенираних страница';
  @override
  String get featureAboutHome => 'Почетна страница с плочицама које изаберете';
  @override
  String get featureAboutWidgets =>
      'Ваши задаци и белешке на почетном екрану телефона';
  @override
  String get featureOffSearch =>
      'Искључено: нема екрана ни наредби за претрагу';
  @override
  String get featureOffQuickNote =>
      'Искључено: подељени текст иде уместо тога у: Увези';
  @override
  String get featureOffTemplates =>
      'Искључено: нове белешке и уноси дневника почињу са подразумеваним '
      'садржајем';
  @override
  String get featureOffCapture =>
      'Искључено: нема чувања страница; везе остају обичне везе';
  @override
  String get featureOffTodo =>
      'Искључено: todo.txt остаје обична датотека; нема подсетника';
  @override
  String get featureOffJournal => 'Искључено: уноси остају обичне белешке';
  @override
  String get featureOffCalendar =>
      'Искључено: calendar.txt остаје обична датотека; нема подсетника за '
      'догађаје';
  @override
  String get featureOffKind => 'Искључено: отварају се као обичне белешке';
  @override
  String get featureOffTranscription =>
      'Искључено: нема радње транскрипције; гласовне белешке се и даље могу '
      'снимати и пуштати';
  @override
  String get featureOffReaders =>
      'Искључено: отварају се у системској апликацији';
  @override
  String get featureOffAnnotations =>
      'Искључено: нема истицања ни ознака; већ направљене белешке остају';
  @override
  String get featureOffOcr =>
      'Искључено: нема скенирања; већ прочитани текст остаје';
  @override
  String get featureOffHome => 'Искључено: нема екрана ни плочица Почетна';
  @override
  String get featureOffWidgets =>
      'Искључено: виџети показују да је ово искључено';
  @override
  String get featuresIntroTitle => 'Изаберите шта ова библиотека користи';
  @override
  String get featuresIntroBody =>
      'Niman вам сада омогућава да изаберете шта ова библиотека користи. Све '
      'је укључено; искључите оно што вам не треба. То можете променити '
      'касније у: Подешавања → Функције.';
  @override
  String get featuresIntroDone => 'Готово';
  @override
  String get featuresCreatedTitle => 'Чему служи ова библиотека?';
  @override
  String get featuresCreatedBody =>
      'Изаберите почетак. Поставља само прекидаче у наставку; било који '
      'можете променити, сада или касније у: Подешавања → Функције.';
  @override
  String get featuresShowIntroTitle => 'Поново прикажи овај увод';
  @override
  String get featuresShowIntroBody =>
      'Картица која објашњава овај екран. Не мења ниједан прекидач.';
  @override
  String get featuresShowIntroAction => 'Прикажи';
  @override
  String featuresRemindersCancelled(int count) => 'Отказани подсетници: $count';
  @override
  String get navigationStart => 'Отвара се на';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden је скривено: апликација се отвара на $start.';

  @override
  String get newSlidesTitle => 'Нова презентација';

  @override
  String get newSlidesDefault => 'Моја презентација';

  @override
  String get showSlidesTooltip => 'Прикажи слајдове';

  @override
  String get slidesPresent => 'Презентуј';

  @override
  String get slidesPresenterView => 'Приказ излагача';

  @override
  String get slidesMarkdownPreview => 'Преглед Markdown-а';

  @override
  String get slidesExportPdf => 'Извези слајдове као PDF';

  @override
  String get slidesSpeakerNotes => 'Белешке излагача';

  @override
  String get slidesOverview => 'Преглед';

  @override
  String get slidesNotes => 'Белешке';

  @override
  String get slidesExit => 'Излаз';

  @override
  String get slidesPrevious => 'Претходни';

  @override
  String get slidesNext => 'Следећи';

  @override
  String get slidesNow => 'Сада';

  @override
  String get slidesElapsed => 'Протекло';

  @override
  String get slidesSlideOnly => 'Само слајд';

  @override
  String get slidesPause => 'Пауза';

  @override
  String get slidesRestart => 'Почни изнова';

  @override
  String get slidesSwipeToExit => 'Повуците надоле за излаз';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Потребна је отворена презентација';

  @override
  String get slidesTemplateSecond => 'Други слајд';

  @override
  String get slidesTemplatePoint => 'Тачка';

  @override
  String get slidesTemplateNote => 'шта овде рећи — видите само ви.';

  @override
  String get tabHome => 'Почетна';

  @override
  String get homeTileActions => 'Радње';

  @override
  String get homeTileJournalToday => 'Данашњи дневник';

  @override
  String get homeTileTasksDue => 'Задаци са роком';

  @override
  String get homeTileRecent => 'Недавно измењено';
  @override
  String get homeTileContinueReading => 'Настави читање';

  @override
  String get homeTilePinned => 'Закачено';

  @override
  String get homeTileJournalCalendar => 'Календар дневника';

  @override
  String get homeTileTopTags => 'Најчешће ознаке';

  @override
  String get homeTileRandomNote => 'Насумична белешка';

  @override
  String get homeTileSearch => 'Сачувана претрага';

  @override
  String get homeJournalEmpty => 'Данас још ништа није написано.';

  @override
  String get homeJournalWrite => 'Напиши данашњи унос';

  @override
  String get homeTasksEmpty => 'Нема отворених задатака.';
  @override
  String get homeTileEventsToday => 'Данашњи догађаји';
  @override
  String get homeEventsEmpty => 'Данас нема догађаја';

  @override
  String get homeNotesEmpty => 'Још нема белешки.';
  @override
  String get homeReadingEmpty =>
      'Још није започета ниједна књига, стрип или PDF.';

  @override
  String get homePinnedEmpty => 'Закачи белешку и појавиће се овде.';

  @override
  String get homeTagsEmpty => 'Још нема ознака.';

  @override
  String get homeSearchEmpty => 'Нема резултата.';

  @override
  String get homeSearchNoQuery => 'Још нема упита.';

  @override
  String get homeRandomAnother => 'Друга';

  @override
  String get homeEdit => 'Уреди почетну';

  @override
  String get homeEditDone => 'Готово';

  @override
  String get homeReset => 'Врати';

  @override
  String get homeResetTitle => 'Вратити почетну?';

  @override
  String get homeResetBody =>
      'Све плочице се враћају на подразумевану почетну.';

  @override
  String get homeUseLibraryTitle => 'Користити почетну библиотеке?';

  @override
  String get homeUseLibraryBody =>
      'Сопствена почетна овог уређаја се одбацује, а овде се поново '
      'приказује почетна библиотеке.';

  @override
  String get homeUseLibraryConfirm => 'Одбаци';

  @override
  String get homeAddTiles => 'Додај плочице';

  @override
  String get homeHiddenTiles => 'Скривено';

  @override
  String get homeTileOnHome => 'На почетној';

  @override
  String get homeTileHide => 'Сакриј';

  @override
  String get homeTileShow => 'Прикажи';

  @override
  String get homeTileMove => 'Помери и промени величину';

  @override
  String get homeMoveLeft => 'Помери лево';

  @override
  String get homeMoveRight => 'Помери десно';

  @override
  String get homeMoveUp => 'Помери горе';

  @override
  String get homeMoveDown => 'Помери доле';

  @override
  String get homeWider => 'Шире';

  @override
  String get homeNarrower => 'Уже';

  @override
  String get homeTaller => 'Више';

  @override
  String get homeShorter => 'Ниже';

  @override
  String get homeTileSettings => 'Подешавања плочице';

  @override
  String get homeSearchName => 'Назив';

  @override
  String get homeSearchQuery => 'Упит';

  @override
  String get homeSearchQueryHint => 'Речи или кључ = вредност';

  @override
  String get homeGridHint =>
      'Превуците плочицу да бисте је померили, а њен угао да бисте променили '
      'величину.';

  @override
  String get homeColumnHint =>
      'Задржите плочицу, па је превуците да бисте је померили. Превуците '
      'њен угао да бисте променили величину.';

  @override
  String get homeActionAdd => 'Додај радњу';

  @override
  String get homeActionAsk => 'Питај';

  @override
  String get homeActionAskHint => 'Пита се када се притисне дугме';

  @override
  String get homeActionCaptureFolder => 'Фасцикла за снимке';

  @override
  String get homeActionDefaultFolder => 'Где иду нове белешке';

  @override
  String get homeActionContext => 'Контекст';

  @override
  String get homeActionEdit => 'Уреди радњу';

  @override
  String get homeActionFieldAdd => 'Додај поље';

  @override
  String get homeActionFieldKey => 'Кључ frontmatter-а';

  @override
  String get homeActionFields => 'Поља';

  @override
  String get homeActionFixed => 'Фиксно';

  @override
  String get homeActionFixedHint => 'Текст или {{date}}';

  @override
  String get homeActionFolder => 'Фасцикла';

  @override
  String get homeActionIcon => 'Икона';

  @override
  String get homeActionKind => 'Ради';

  @override
  String get homeActionKindOpenNote => 'Отвори белешку';

  @override
  String get homeActionLabel => 'Ознака';

  @override
  String get homeActionNoNote => 'Није изабрана белешка';

  @override
  String get homeActionNote => 'Белешка';

  @override
  String get homeActionNoTemplate => 'Ниједан: празна белешка';

  @override
  String get homeActionNoteName => 'Назив';

  @override
  String get homeActionOpenAfter => 'Отвори након прављења';

  @override
  String get homeActionProject => 'Пројекат';

  @override
  String get homeActionTemplate => 'Шаблон';

  @override
  String homeActionMissing(String path) => '$path више није у библиотеци';

  @override
  String get flashcardsName => 'Картице';
  @override
  String get newFlashcardsTitle => 'Нове картице';
  @override
  String get newFlashcardsDefault => 'Моје картице';
  @override
  String get showFlashcardsTooltip => 'Прикажи картице';
  @override
  String get flashcardsNoCategory => 'Без категорије';
  @override
  String flashcardsDueCount(int count) => 'За понављање: $count';
  @override
  String flashcardsNewCount(int count) => 'Нове: $count';
  @override
  String flashcardsCardCount(int count) => 'Картица: $count';
  @override
  String flashcardsStudyCount(int count) => 'Учи: $count';
  @override
  String flashcardsStudyCards(int count) => 'Учи картица: $count';
  @override
  String get flashcardsStudyDeck => 'Учи овај шпил';
  @override
  String get flashcardsAddCard => 'Додај картицу';
  @override
  String get flashcardsQuestion => 'Питање';
  @override
  String get flashcardsAnswer => 'Одговор';
  @override
  String get flashcardsNextColumn => 'Следећа';
  @override
  String get flashcardsDue => 'За понављање';
  @override
  String get flashcardsNew => 'Нова';
  @override
  String flashcardsInDays(int count) => count == 1 ? 'за 1 дан' : 'за $count д';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'за 1 месец' : 'за $count мес.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'за 1 годину' : 'за $count год.';
  @override
  String get flashcardsRepeated => 'Поновљено';
  @override
  String get flashcardsRepeatedTip =>
      'Ово се питање у шпилу појављује више пута';
  @override
  String get flashcardsEmpty => 'Још нема картица';
  @override
  String get flashcardsEditCard => 'Уреди картицу';
  @override
  String get highlightCardsAction => 'Направи картицу';
  @override
  String get highlightCardsCommand =>
      'Направи картице од истакнутог у овој књизи…';
  @override
  String get highlightCardsTitle => 'Картице од истакнутог';
  @override
  String get highlightCardsCategory => 'Категорија шпила';
  @override
  String get highlightCardsExisting => 'Постојећи шпил…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Направљено картица: $made · већ постоје: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Та белешка није шпил картица';
  @override
  String get highlightCardsNone => 'Нема истакнутог за картице';
  @override
  String get flashcardsSuspend => 'Суспендуј картицу';
  @override
  String get flashcardsResume => 'Настави картицу';
  @override
  String get flashcardsBury => 'Одложи до сутра';
  @override
  String get flashcardsSuspended => 'Суспендована';
  @override
  String get flashcardsBuried => 'Одложена';
  @override
  String get flashcardsLeech => 'Тешка';
  @override
  String get flashcardsSentence => 'Реченица';
  @override
  String get flashcardsEditNote =>
      'Напредак остаје док се питање не промени. Niman преписује ову '
      'картицу у белешци.';
  @override
  String flashcardsKindRows(int count) => 'Редова табеле: $count';
  @override
  String flashcardsKindLines(int count) => 'Редова „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Празнина: $count';
  @override
  String get flashcardsEditMarkdown => 'Уреди као Markdown';
  @override
  String get flashcardsColumnsTitle => 'Колоне питања и одговора';
  @override
  String get flashcardsQuestionColumn => 'Колона питања';
  @override
  String get flashcardsAnswerColumn => 'Колона одговора';
  @override
  String get flashcardsColumnsNone =>
      'Ниједна табела у овој белешци нема више од две колоне.';
  @override
  String get flashcardsResetAction => 'Поништи понављање овог шпила';
  @override
  String get flashcardsResetTitle => 'Поништити понављање?';
  @override
  String get flashcardsResetBody =>
      'Свака картица у шпилу поново постаје нова. Белешка се не мења.';
  @override
  String get flashcardsResetConfirm => 'Поништи';
  @override
  String get commandNeedFlashcardNote =>
      'Захтева отворену белешку са картицама';

  @override
  String get flashcardsCardsLabel => 'Картице';
  @override
  String get flashcardsShowAnswer => 'Прикажи одговор';
  @override
  String get flashcardsGradeAgain => 'Поново';
  @override
  String get flashcardsGradeHard => 'Тешко';
  @override
  String get flashcardsGradeGood => 'Добро';
  @override
  String get flashcardsGradeEasy => 'Лако';
  @override
  String get flashcardsToday => 'данас';
  @override
  String get flashcardsTomorrow => 'сутра';
  @override
  String flashcardsReviewTitle(String deck) => 'Учење · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Поново: $count';
  @override
  String get flashcardsDoneToday => 'Готово за данас';
  @override
  String flashcardsReviewedCount(int count) => 'Поновљено: $count';
  @override
  String flashcardsMinutes(int count) => '$count мин';
  @override
  String flashcardsNextOn(String when) => 'Следеће: $when';
  @override
  String get flashcardsNothingScheduled => 'Нема заказаних картица';
  @override
  String get flashcardsNextDeck => 'Следећи шпил';
  @override
  String get flashcardsBackToDeck => 'Назад на шпил';
  @override
  String get flashcardsEndReview => 'Заврши понављање';
  @override
  String get tabStudy => 'Учење';
  @override
  String get studyEmpty => 'Још нема шпилова';
  @override
  String get studyEmptyHint => 'Белешка са type: flashcard је шпил картица.';
  @override
  String get studyStatsTitle => 'Статистика';
  @override
  String get studyStatsForecast => 'За понављање у наредних 14 дана';
  @override
  String get studyStatsReviewed =>
      'Картице последњи пут поновљене у претходних 14 дана';
  @override
  String studyStatsRetention(int percent) => 'Запамћено: $percent%';
  @override
  String studyStatsStreak(int days) => 'Низ у данима: $days';
  @override
  String get studyStatsToday => 'Данас';
  @override
  String get statisticsWeek => 'Недеља';
  @override
  String get statisticsMonth => 'Месец';
  @override
  String get statisticsYear => 'Година';
  @override
  String get statisticsTasks => 'Обављени задаци';
  @override
  String get statisticsJournal => 'Дани у дневнику';
  @override
  String get statisticsBooks => 'Прочитане књиге';
  @override
  String get statisticsReading => 'Време читања';
  @override
  String get statisticsStudy => 'Време учења';
  @override
  String get statisticsCards => 'Поновљене картице';
  @override
  String get statisticsWords => 'Написане речи';
  @override
  String get statisticsNotes => 'Направљене белешке';
  @override
  String statisticsSince(String date) => 'од $date';
  @override
  String statisticsHours(int hours) => '$hours ч';
  @override
  String get statisticsFromFiles =>
      'Задаци, дани у дневнику и прочитане књиге броје се из ваших '
      'датотека, докле год оне сежу.';
  @override
  String get statisticsFromRecord =>
      'Остали бројеви броје се од дана када је бележење укључено.';
  @override
  String get statisticsNothing => 'Ништа овог дана';
  @override
  String statisticsActiveDays(int days) => 'Активни дани: $days';
  @override
  String get statisticsLess => 'Мање';
  @override
  String get statisticsMore => 'Више';
  @override
  String get statisticsRecorded => 'Шта се бележи';
  @override
  String get statisticsAskTitle => 'Бележити вашу активност у овој библиотеци?';
  @override
  String get statisticsAskBody =>
      'Niman задатке, дане у дневнику и прочитане књиге већ броји из '
      'ваших датотека. Ово може да броји тек од сада:';
  @override
  String get statisticsReadingHint =>
      'Минути дневно, у књигама, PDF-овима и стриповима';
  @override
  String get statisticsStudyHint => 'Минути и картице дневно';
  @override
  String get statisticsWordsHint =>
      'Написане речи и направљене белешке дневно, у свим белешкама';
  @override
  String get statisticsAskPrivacy =>
      'Чувају се само дневни збирови, у фасцикли библиотеке: без '
      'наслова и без текста. Синхронизују се са библиотеком. У дељеној '
      'библиотеци то су збирови свих заједно, без имена.';
  @override
  String get statisticsRecord => 'Бележи';
  @override
  String get statisticsPrevious => 'Претходни период';
  @override
  String get statisticsNext => 'Следећи период';
  @override
  String get homeTileActivity => 'Активност';
  @override
  String get statisticsThisWeek => 'Ове недеље';
  @override
  String get studyStatsRecorded => 'Картице поновљене у претходних 14 дана';
  @override
  String get statisticsGoals => 'Циљеви';
  @override
  String get statisticsGoalsHint =>
      'Приказани на страници Статистика и на плочици Активност. Без обавештења';
  @override
  String get statisticsGoalBooks => 'Књига у години';
  @override
  String get statisticsGoalMinutes => 'Минута читања дневно';
  @override
  String statisticsBooksIn(String year) => 'Књиге у $year';
  @override
  String get statisticsReadToday => 'Читање данас';
  @override
  String statisticsOf(String done, String goal) => '$done од $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Потребно је бележење времена читања';
  @override
  String get featureAboutStatistics =>
      'Обављени задаци, дани у дневнику, прочитане књиге, и време и '
      'речи које дозволите да се броје';
  @override
  String get featureOffStatistics =>
      'Искључено: нема странице и ништа се не бележи. Забележено остаје';
  @override
  String get settingsWordsStatistics =>
      'активност, праћење, време читања, речи, приватност';
  @override
  String get settingsNewCardsPerDay => 'Нових картица дневно';
  @override
  String get settingsNewCardsPerDayHint =>
      'По шпилу. 0 не приказује нове картице.';
  @override
  String get settingsSuspendLeeches => 'Суспендуј тешке картице';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Картица коју сте заборавили $lapses пута више се не појављује.';
  @override
  String get settingsStudyStartOver => 'Почни испочетка';
  @override
  String get settingsResetAllReviews => 'Поништи сва понављања';
  @override
  String get resetAllReviewsTitle => 'Поништити сва понављања?';
  @override
  String get resetAllReviewsBody =>
      'Свака картица сваког шпила поново постаје нова. Ниједна белешка се не '
      'мења.';
  @override
  String get makeFlashcardsTitle => 'Направи картице';
  @override
  String get makeFlashcardsDeck => 'Шпил';
  @override
  String get makeFlashcardsDeckHint =>
      'Категорије одвојене са /. Празно: Без категорије.';
  @override
  String get makeFlashcardsWrites => 'Уписује се у frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Направи картица: $count';
  @override
  String get makeFlashcardsNone =>
      'Ова белешка нема табелу, ред :: ни истицање од којих би настале '
      'картице.';
  @override
  String get commandNeedPlainNote => 'Захтева отворену белешку без врсте';
  @override
  String get commandNeedEditorOpen => 'Захтева белешку отворену у уређивачу';
  @override
  String get studyNothingToday => 'Данас нема ничега за учење';
  @override
  String get featureNameKanban => 'Канбан табле';
  @override
  String get newKanbanHere => 'Нова канбан табла овде';
  @override
  String get newKanbanTitle => 'Нова канбан табла';
  @override
  String get newKanbanDefault => 'Моја табла';
  @override
  String get featureNameWhiteboards => 'Табле';
  @override
  String get featureAboutWhiteboards => 'Слободна површина картица и стрелица';
  @override
  String get featureNameProjects => 'Пројекти';
  @override
  String get featureAboutProjects =>
      'Романи и други радови са сопственим врстама белешки';
  @override
  String get novelType => 'Роман';
  @override
  String get novelManuscript => 'Рукопис';
  @override
  String get novelScenes => 'Сцене';
  @override
  String get novelCharacters => 'Ликови';
  @override
  String get novelWorld => 'Свет';
  @override
  String get novelScene => 'Сцена';
  @override
  String get novelCharacter => 'Лик';
  @override
  String get novelPlace => 'Место';
  @override
  String get novelEvent => 'Догађај';
  @override
  String get newProjectTitle => 'Нови пројекат';
  @override
  String get projectMakeFolder => 'Претвори ову фасциклу у пројекат';
  @override
  String get projectFolderTaken => 'Овде већ постоји нешто с тим именом';
  @override
  String get projectTypeEmpty => 'Празан';
  @override
  String get projectTypeEmptyAbout => 'Белешка пројекта и ништа друго';
  @override
  String get projectTypeNovelAbout =>
      'Сцене, ликови, места, догађаји и рукопис';
  @override
  String get courseType => 'Курс';
  @override
  String get projectTypeCourseAbout => 'Лекције, задаци, теме и материјали';
  @override
  String get researchType => 'Истраживање';
  @override
  String get projectTypeResearchAbout =>
      'Питања, извори, експерименти и нацрти';
  @override
  String get thesisType => 'Завршни рад';
  @override
  String get projectTypeThesisAbout => 'Питања, извори, експерименти и рукопис';
  @override
  String get softwareType => 'Софтвер';
  @override
  String get projectTypeSoftwareAbout => 'Одлуке, верзије, послови и проблеми';
  @override
  String get softwareBody => 'Шта програм ради, и за кога.';
  @override
  String get softwareDecision => 'Одлука';
  @override
  String get softwareDecisions => 'Одлуке';
  @override
  String get softwareVersions => 'Верзије';
  @override
  String get softwareWork => 'Посао';
  @override
  String get softwareWorks => 'Послови';
  @override
  String get softwareProblem => 'Проблем';
  @override
  String get softwareProblems => 'Проблеми';
  @override
  String get softwareTaken => 'Донета дана';
  @override
  String get softwareWhy => 'Зашто';
  @override
  String get softwareProposed => 'Предложена';
  @override
  String get softwareInForce => 'На снази';
  @override
  String get softwareSuperseded => 'Превазиђена';
  @override
  String get softwareReplaces => 'Замењује';
  @override
  String get softwareReleaseDay => 'Дан изласка';
  @override
  String get softwarePlanned => 'Планирана';
  @override
  String get softwareReleased => 'Издата';
  @override
  String get softwareSeverity => 'Озбиљност';
  @override
  String get softwareSevere => 'Озбиљан';
  @override
  String get softwareMedium => 'Средњи';
  @override
  String get softwareMinor => 'Лакши';
  @override
  String get softwareOpen => 'Отворен';
  @override
  String get softwareSolved => 'Решен';
  @override
  String get softwareRejected => 'Одбачене могућности';
  @override
  String get softwareNews => 'Новости';
  @override
  String get softwareRepeat => 'Како га поновити';
  @override
  String get softwareCause => 'Узрок';
  @override
  String get softwareOpenProblems => 'Отворени проблеми';
  @override
  String get softwareDecided => 'Одлуке на снази';
  @override
  String get softwareUnexplained => 'Одлуке без разлога';
  @override
  String get researchBody => 'Шта желиш да сазнаш, и зашто.';
  @override
  String get researchQuestions => 'Питања';
  @override
  String get researchSource => 'Извор';
  @override
  String get researchSources => 'Извори';
  @override
  String get researchExperiment => 'Експеримент';
  @override
  String get researchExperiments => 'Експерименти';
  @override
  String get researchDraft => 'Нацрт';
  @override
  String get researchDrafts => 'Нацрти';
  @override
  String get researchOpen => 'Отворено';
  @override
  String get researchPartly => 'Делимично';
  @override
  String get researchSettled => 'Решено';
  @override
  String get researchAnswer => 'Досадашњи одговор';
  @override
  String get researchAgainst => 'Противречи';
  @override
  String get researchToRead => 'За читање';
  @override
  String get researchRead => 'Прочитан';
  @override
  String get researchStart => 'Почетак';
  @override
  String get researchEnd => 'Крај';
  @override
  String get researchToPrepare => 'За припрему';
  @override
  String get researchConcluded => 'Закључен';
  @override
  String get researchResult => 'Резултат';
  @override
  String get researchCited => 'Цитирани извори';
  @override
  String get researchToWrite => 'За писање';
  @override
  String get researchWriting => 'У писању';
  @override
  String get researchRevising => 'У ревизији';
  @override
  String get researchFinished => 'Завршен';
  @override
  String get researchMethod => 'Метода';
  @override
  String get researchObservations => 'Запажања';
  @override
  String get researchUnderWay => 'Експерименти у току';
  @override
  String get researchOpposing => 'Противречни извори';
  @override
  String get researchUnasked => 'Експерименти без питања';
  @override
  String get courseBody => 'О чему је курс.';
  @override
  String get courseProgress => 'Напредак';
  @override
  String get courseNext => 'Следећи задаци';
  @override
  String get courseReview => 'За понављање';
  @override
  String get courseLesson => 'Лекција';
  @override
  String get courseLessons => 'Лекције';
  @override
  String get courseAssignment => 'Задатак';
  @override
  String get courseAssignments => 'Задаци';
  @override
  String get courseTopic => 'Тема';
  @override
  String get courseTopics => 'Теме';
  @override
  String get courseMaterial => 'Материјал';
  @override
  String get courseMaterials => 'Материјали';
  @override
  String get courseDue => 'Рок';
  @override
  String get courseToAttend => 'Предстоји';
  @override
  String get courseAttended => 'Одслушана';
  @override
  String get courseReviewed => 'Поновљена';
  @override
  String get courseDoing => 'У току';
  @override
  String get courseHandedIn => 'Предат';
  @override
  String get courseGrade => 'Оцена';
  @override
  String get courseUnderstood => 'Схваћено';
  @override
  String get courseNo => 'Не';
  @override
  String get coursePartly => 'Делимично';
  @override
  String get courseYes => 'Да';
  @override
  String get courseNeeds => 'Прво треба';
  @override
  String get projectTypeOwnAbout => 'Из твојих шаблона';
  @override
  String get projectWillCreate => 'Биће направљено';
  @override
  String projectWordsOf(int words, int goal) => '$words од $goal речи';
  @override
  String get projectsEmpty => 'Још нема пројеката';
  @override
  String get projectsEmptyHint =>
      'Пројекат држи на окупу белешке једног рада: роман са сценама, ликовима '
      'и местима';
  @override
  String get projectsFolderTitle => 'Фасцикла за пројекте';
  @override
  String get projectsFolderSubtitle => 'Нови пројекти';
  @override
  String sheetNoTemplate(String kind) =>
      'Врста пројекта нема шаблон за „$kind"';
  @override
  String get sheetBrokenTemplate =>
      'Поља ове врсте белешке не могу се прочитати из шаблона';
  @override
  String get sheetOpenTemplate => 'Отвори шаблон';
  @override
  String get manuscriptColumns => 'Колоне';
  @override
  String get manuscriptList => 'Листа';
  @override
  String get manuscriptOrder => 'Поређај по';
  @override
  String get manuscriptGroup => 'Групиши по';
  @override
  String get manuscriptNoGroup => 'Без група';
  @override
  String get manuscriptChapter => 'Поглавље';
  @override
  String get manuscriptWords => 'Речи';
  @override
  String get manuscriptAddChapter => 'Додај поглавље';
  @override
  String get manuscriptChapterHint => 'Наслов поглавља';
  @override
  String get manuscriptDeleteChapter => 'Избриши поглавље';
  @override
  String get manuscriptTakeOut => 'Извади из књиге';
  @override
  String get manuscriptNotPlaced => 'Нераспоређене';
  @override
  String get manuscriptNotPlacedAbout =>
      'Белешке пројекта које не наводи ниједно поглавље';
  @override
  String get showManuscriptTooltip => 'Прикажи рукопис';
  @override
  String get whiteboardFromProject => 'Из пројекта';
  @override
  String get whiteboardOnlyAbsent => 'Само оно чега овде нема';
  @override
  String get whiteboardTurnInto => 'Претвори у';
  @override
  String get whiteboardPlainNote => 'Обична белешка';
  @override
  String get whiteboardLayOutScenes => 'Распореди по поглављима';
  @override
  String get overviewLast => 'Настави одавде';
  @override
  String get overviewChecks => 'За сређивање';
  @override
  String get overviewCustomise => 'Прилагоди';
  @override
  String get overviewAddPanel => 'Додај оквир';
  @override
  String get overviewFromNotes => 'Из бележака пројекта';
  @override
  String get overviewFromScratch => 'Од нуле';
  @override
  String get overviewOwnView => 'Ваш приказ';
  @override
  String get overviewOwnText => 'Текст';
  @override
  String get overviewPresent => 'Већ је ту';
  @override
  String get overviewStandard => 'Врати на стандардни';
  @override
  String get overviewHalf => 'Пола ширине';
  @override
  String get overviewFull => 'Цела ширина';
  @override
  String get viewEdit => 'Уреди приказ';
  @override
  String get viewInsert => 'Приказ бележака';
  @override
  String get viewHow => 'Како их приказати';
  @override
  String get viewParts => 'Готови делови';
  @override
  String get viewCounts => 'Бројеви';
  @override
  String get viewHintTable => 'Ред за сваку белешку, колона за свако својство';
  @override
  String get viewHintCards => 'Картица за сваку белешку, са сликом ако је има';
  @override
  String get viewHintColumns =>
      'Табла: картица премештена у другу колону мења своју белешку';
  @override
  String get viewHintCounts => 'Колико бележака има сваку вредност';
  @override
  String get viewHintProgress => 'Написане речи у односу на циљ';
  @override
  String get viewHintProjects => 'Пројекти који су његов део';
  @override
  String get viewHintChapters => 'Поглавља, са њиховим речима';
  @override
  String get viewHintTimeline => 'Шта се дешава, редом којим се дешава';
  @override
  String get viewHintChecks => 'Шта је остало да се среди';
  @override
  String get viewWhich => 'Које белешке';
  @override
  String get viewWhichHint =>
      'Једна врста или више; без избора, белешке свих врста';
  @override
  String get viewAddCondition => 'Додај услов';
  @override
  String get viewIs => 'је';
  @override
  String get viewIsNot => 'није';
  @override
  String get viewHas => 'постоји';
  @override
  String get viewLacks => 'недостаје';
  @override
  String get viewRest => 'Друге речи за тражење';
  @override
  String get viewRestHint =>
      'Као у пољу за претрагу: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Где тражити';
  @override
  String get viewHere => 'Овај пројекат';
  @override
  String get viewEverywhere => 'Цела библиотека';
  @override
  String get viewSees => 'Шта приказати од сваке белешке';
  @override
  String get viewSeesHint => 'Овим редом; превуците да преместите';
  @override
  String get viewOrder => 'Групиши и поређај';
  @override
  String get viewNoGroup => 'Без група';
  @override
  String get viewNoSort => 'Како их претрага нађе';
  @override
  String get viewMost => 'Највише';
  @override
  String get viewGroupHint => 'Један наслов, колона или број за сваку вредност';
  @override
  String get viewShowText => 'Прикажи текст у белешци';
  @override
  String get viewFix => 'Исправи у уређивачу';
  @override
  String get formatPanelNoView => 'Изван библиотеке нема белешки за приказ';
  @override
  String get viewNoProject => 'Ова белешка није ни у једном пројекту.';
  @override
  String get projectTypesTitle => 'Врсте пројеката';
  @override
  String get projectTypesAbout =>
      'Већ написане белешке се не преписују: својство уклоњено овде остаје у '
      'њима.';
  @override
  String get projectOverview => 'Преглед';
  @override
  String get typeOverviewAbout =>
      'Сваки нови пројекат ове врсте почиње овим оквирима. Постојећи пројекти '
      'остају какви јесу.';
  @override
  String get typeOverviewNotesOf => 'Са белешкама пројекта';
  @override
  String get kindNewAbout =>
      'Врста белешке има своја својства, као што сцена има статус. Додајете их '
      'после.';
  @override
  String get kindOne => 'Једна се зове';
  @override
  String get kindOneHint => 'Назив дугмета које је прави.';
  @override
  String get kindMany => 'Више њих се зове';
  @override
  String get kindManyHint => 'Назив њихове фасцикле и оквира.';
  @override
  String get kindInOverview => 'Прикажи их у прегледу';
  @override
  String get kindInOverviewHint => 'Оквир у новим пројектима ове врсте.';
  @override
  String get kindInProjects => 'И у пројектима које већ имате';
  @override
  String get kindInProjectsHint => 'Оквир иде на крај њиховог прегледа.';
  @override
  String get fieldNameHint => 'Оно што читате на листу белешке.';
  @override
  String get fieldTextHint => 'Неколико речи, како их напишете.';
  @override
  String get fieldNumberHint => 'Број, за поређење и ређање.';
  @override
  String get fieldDateHint => 'Дан из календара.';
  @override
  String get fieldStoryDateHint => 'Дан приче, у њеном календару.';
  @override
  String get fieldBooleanHint => 'Да или не, са пољем за штиклирање.';
  @override
  String get fieldPictureHint => 'Слика из библиотеке, приказана на листу.';
  @override
  String get fieldFileHint => 'Датотека из библиотеке, отвара се са листа.';
  @override
  String get fieldChoiceHint =>
      'За статус, улогу, приоритет: увек исте вредности, за бројање и колоне.';
  @override
  String get fieldLinkHint => 'Друга белешка, на један додир.';
  @override
  String get fieldLinksHint => 'Више белешки, свака на један додир.';
  @override
  String get fieldChoicesHint => 'Колоне и бројања прате овај редослед.';
  @override
  String get fieldChoiceAdd => 'Додај вредност';
  @override
  String get fieldListHint => 'Поред наслова, на списку белешки.';
  @override
  String get fieldTimelineHint => 'На картици свог дана: потребан је датум.';
  @override
  String get fieldWhiteboardHint => 'Испод наслова, када је белешка на табли.';
  @override
  String get fieldSheetHint => 'На листу белешке увек се види.';
  @override
  String get fieldExample => 'Како изгледа у белешци';
  @override
  String get fieldWritten => 'Како је записано у белешци';
  @override
  String get typeIntro => 'Шта је врста пројекта?';
  @override
  String get typeIntroOverview => 'Оквири са којима се отвара нови пројекат.';
  @override
  String get typeIntroKinds => 'Врсте белешки';
  @override
  String get typeIntroKindsHint =>
      'Сцене, ликови, места: оне које су вам потребне.';
  @override
  String get typeIntroFieldsHint => 'Шта о свакој бележите и где се види.';
  @override
  String get guideOpen => 'Отвори водич';
  @override
  String get projectKindAdd => 'Додај врсту белешке';
  @override
  String get projectTypeNews => 'Ново у типу апликације';
  @override
  String get projectTypeNewsAbout =>
      'Овај тип је копија. Означено се додаје, и ништа друго се не мења.';
  @override
  String get fieldStoryDate => 'датум у причи';
  @override
  String get fieldPicture => 'слика';
  @override
  String get fieldFile => 'датотека';
  @override
  String get fileFromDevice => 'Са овог уређаја…';
  @override
  String get fieldChoice => 'избор';
  @override
  String get fieldLink => 'веза ка белешци';
  @override
  String get fieldLinks => 'везе ка белешкама';
  @override
  String get fieldChoices => 'Вредности, једна по реду';
  @override
  String get fieldLinkAny => 'Било која белешка';
  @override
  String get fieldShownIn => 'Приказује се и у';
  @override
  String get fieldRenameNotes => 'Преименовати га и у белешкама?';
  @override
  String get projectPartOf => 'Део пројекта';
  @override
  String get overviewMisplaced => 'Део самог себе или пројекта којег нема';
  @override
  String get overviewLoose => 'Белешке ван поглавља';
  @override
  String get overviewAlone => 'Ликови без сцене';
  @override
  String get manuscriptSceneTitles => 'Наслови бележака';
  @override
  String get manuscriptGone => 'Белешке којих више нема';
  @override
  String get storyRealCalendar => 'Стварни календар';
  @override
  String get storyNewCalendar => 'Нови календар';
  @override
  String get storyMainCalendar => 'Главни календар';
  @override
  String get storyMakeMain => 'Постави као главни календар';
  @override
  String get storyOtherCalendar =>
      'Начин читања и уписивања датума: белешке задржавају датум главног '
      'календара.';
  @override
  String get storyMonths => 'Месеци';
  @override
  String get storyAddMonth => 'Додај месец';
  @override
  String get storyMonthBroken => 'Недостаје број дана';
  @override
  String get storyDays => 'Дани';
  @override
  String get storyLeapDays => 'Преступни дани';
  @override
  String get storyLeapEvery => 'На колико година';
  @override
  String get storyWeek => 'Дани у недељи';
  @override
  String get storyEra => 'После године';
  @override
  String get storyEraBefore => 'Пре прве године';
  @override
  String get storyFirstDay => 'Његов први дан пада на';
  @override
  String get storySharedDay => 'Наведи заједнички дан';
  @override
  String get storySameDays => 'Исти дани у оба';
  @override
  String get storyTime => 'Време';
  @override
  String get storyOutside => 'Датуми којих календар нема';
  @override
  String get storyDatesMoved => 'Ови датуми би значили други дан';
  @override
  String get storyDatesLeave => 'Остави датуме';
  @override
  String get storyDatesMove => 'Помери датуме';
  @override
  String get timelineTitle => 'Временска линија';
  @override
  String get timelineChronology => 'Хронологија';
  @override
  String get timelinePlot => 'Радња';
  @override
  String get timelineCompact => 'Сажето';
  @override
  String get timelineToScale => 'У размери';
  @override
  String get timelineOutOfOrder => 'Испричано ван редоследа';
  @override
  String get timelineNoDate => 'Без датума';
  @override
  String get timelineAbout =>
      'Дајте белешци датум и биће овде, редом којим се ствари дешавају.';
  @override
  String get timelineChanged =>
      'Није урађено: белешка се променила. Покушајте поново.';
  @override
  String get timelineBoth => 'Хронологија и радња';
  @override
  String get timelinePresent => 'Присутан';
  @override
  String get timelineTwice => 'У две сцене истовремено';
  @override
  String get timelineSetTime => 'Постави време';
  @override
  String get timelineRows => 'Редови…';
  @override
  String get timelineAllRows => 'Сви';
  @override
  String get novelUntil => 'До';
  @override
  String get novelWhen => 'Када';
  @override
  String get novelPov => 'Тачка гледишта';
  @override
  String get novelStatus => 'Стање';
  @override
  String get novelPortrait => 'Портрет';
  @override
  String get novelRole => 'Улога';
  @override
  String get novelAge => 'Узраст';
  @override
  String get novelBorn => 'Рођење';
  @override
  String get novelHome => 'Живи у';
  @override
  String get novelWants => 'Жели';
  @override
  String get novelFears => 'Боји се';
  @override
  String get novelTies => 'Везе';
  @override
  String get novelPicture => 'Слика';
  @override
  String get novelIdea => 'Идеја';
  @override
  String get novelDraft => 'Нацрт';
  @override
  String get novelRevision => 'Ревизија';
  @override
  String get novelDone => 'Готово';
  @override
  String get novelProtagonist => 'Протагониста';
  @override
  String get novelAlly => 'Савезник';
  @override
  String get novelAntagonist => 'Антагониста';
  @override
  String get novelSpeaks => 'Како говори';
  @override
  String get novelChanges => 'Шта се мења';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name" треба своја подешавања испод себе, на пример label: Име';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'непозната врста поља „$name"; врсте су: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'непознато подешавање „$name"; поље има: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: треба листу, на пример [a, b]';
  @override
  String get newWhiteboardHere => 'Нова табла овде';
  @override
  String get newWhiteboardTitle => 'Нова табла';
  @override
  String get newWhiteboardDefault => 'Моја табла';
  @override
  String get whiteboardChangedSize => 'Промењена величина';
  @override
  String get whiteboardChangedText => 'Промењен текст';
  @override
  String get whiteboardChangedColor => 'Промењена боја';
  @override
  String get whiteboardChangedName => 'Преименовано';
  @override
  String get whiteboardChangedFile => 'Друга датотека';
  @override
  String get whiteboardChangedPart => 'Други део датотеке';
  @override
  String get whiteboardChangedAddress => 'Друга адреса';
  @override
  String get whiteboardChangedBackground => 'Промењена позадина';
  @override
  String get whiteboardChangedKind => 'Друга врста картице';
  @override
  String get whiteboardChangedOther => 'Промењени други детаљи';
  @override
  String get whiteboardChangedLabel => 'Промењена ознака';
  @override
  String get whiteboardChangedCards => 'Између других картица';
  @override
  String get whiteboardChangedEnds => 'Промењене стране или крајеви';
  @override
  String get whiteboardEmpty => 'Ова табла је празна.';
  @override
  String get whiteboardUnreadable => 'Ову таблу није било могуће прочитати.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: текст је промењен на два места. Задржана су оба, један поред '
      'другог.';
  @override
  String get whiteboardChangedOnDisk =>
      'Други програм је променио ову таблу. Та верзија је сачувана у историји.';
  @override
  String get whiteboardSaveFailed =>
      'Таблу није било могуће сачувати. Niman ће покушати поново.';
  @override
  String get whiteboardGone =>
      'Ове табле више нема на диску. Њен садржај остаје овде.';
  @override
  String get whiteboardSaveAgain => 'Сачувај поново';
  @override
  String get whiteboardAddText => 'Додај текстуалну картицу';
  @override
  String get whiteboardFit => 'Прилагоди екрану';
  @override
  String get whiteboardCards => 'Картице';
  @override
  String get whiteboardArrows => 'Стрелице';
  @override
  String get whiteboardTurnUndoNotice =>
      'Картица је поново текст; белешка остаје у библиотеци.';
  @override
  String get whiteboardIdTwice =>
      'Није промењено: друга картица или стрелица у датотеци има исти id.';
  @override
  String get whiteboardOutsideGroups => 'Изван група';
  @override
  String get whiteboardNoteMissing => 'Белешка није пронађена';
  @override
  String get whiteboardLookFor => 'Потражи је';
  @override
  String whiteboardInGroup(String group) => 'У групи: $group';
  @override
  String whiteboardArrowTo(String names) => 'Стрелица ка: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Стрелица од: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Стрелица у оба смера: $names';
  @override
  String whiteboardArrowLine(String names) => 'Линија до: $names';
  @override
  String get whiteboardConnectCard => 'Повежи са другом картицом';
  @override
  String get whiteboardMoveToGroup => 'Премести у другу групу';
  @override
  String get whiteboardAddToGroup => 'Додај картицу овде';
  @override
  String get whiteboardAddHere => 'Додај на средину екрана';
  @override
  String get whiteboardAddLibraryNote => 'Белешка или датотека из библиотеке';
  @override
  String get whiteboardAddSystemFile => 'Слика или датотека';
  @override
  String get whiteboardAddFromLibrary => 'Додај белешку или датотеку';
  @override
  String get whiteboardFindFile => 'Тражи белешке и датотеке';
  @override
  String get whiteboardAlreadyHere => 'Већ је на овој табли';
  @override
  String get whiteboardEditText => 'Уреди текст';
  @override
  String get whiteboardFileMissing => 'Датотека није пронађена';
  @override
  String get whiteboardKindText => 'Текст';
  @override
  String get whiteboardKindNote => 'Белешка';
  @override
  String get whiteboardKindPicture => 'Слика';
  @override
  String get whiteboardKindBook => 'Књига';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Стрип';
  @override
  String get whiteboardKindAudio => 'Аудио';
  @override
  String get whiteboardKindVideo => 'Видео';
  @override
  String get whiteboardKindWhiteboard => 'Табла';
  @override
  String get whiteboardKindFile => 'Датотека';
  @override
  String get whiteboardKindPage => 'Веб-страница';
  @override
  String get whiteboardKindGroup => 'Група';
  @override
  String get whiteboardKindOther => 'Картица';
  @override
  String get whiteboardEmptyText => 'Празан текст';
  @override
  String get whiteboardUnnamedGroup => 'Група без имена';
  @override
  String get whiteboardOpenAddressTitle => 'Отворити другом апликацијом?';
  @override
  String get whiteboardOpenAddressBody =>
      'Ова адреса није веб-страница. Отвориће је друга апликација:';
  @override
  String get whiteboardConnectPrompt => 'Додирните картицу до које води';
  @override
  String get whiteboardAddCard => 'Додај';
  @override
  String get whiteboardGroupName => 'Име групе';
  @override
  String get whiteboardArrowLabel => 'Ознака стрелице';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Стрелица: „$from“ → „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Врх на почетку';
  @override
  String get whiteboardArrowHeadEnd => 'Врх на крају';
  @override
  String get whiteboardConnect => 'Повежи';
  @override
  String whiteboardConnectFrom(String name) => 'Од: „$name“';
  @override
  String get whiteboardBringToFront => 'Стави испред';
  @override
  String get whiteboardSendToBack => 'Стави иза';
  @override
  String get whiteboardTurnIntoNote => 'Претвори у белешку';
  @override
  String get whiteboardCopyCards => 'Копирај картице';
  @override
  String get whiteboardPaste => 'Налепи';
  @override
  String get whiteboardColorCyan => 'Цијан';
  @override
  String get whiteboardChooseText => 'Изабери текст';
  @override
  String whiteboardTextsTwice(int count) => 'Текстови сачувани двапут: $count';
  @override
  String whiteboardChosen(int count) => 'Изабрано: $count';
  @override
  String get whiteboardFirstText => 'Први текст';
  @override
  String get whiteboardSecondText => 'Други текст';
  @override
  String get whiteboardMergedAlready => 'Већ спојено';
  @override
  String get whiteboardFromElsewhere => 'С другог места';
  @override
  String get whiteboardExportPdf => 'Извези као PDF';
  @override
  String get whiteboardZoomTo100 => 'Зумирај на 100%';
  @override
  String get whiteboardNameNewNote => 'Име белешке';
  @override
  String get whiteboardWebAddress => 'Адреса странице';
  @override
  String get whiteboardSelectionLabel => 'Шта је изабрано';
  @override
  String get kanbanColumnTodo => 'За урадити';
  @override
  String get kanbanColumnDoing => 'У току';
  @override
  String get kanbanColumnDone => 'Завршено';
  @override
  String get showKanbanTooltip => 'Прикажи таблу';
  @override
  String get kanbanAddCard => 'Додај картицу';
  @override
  String get kanbanAddColumn => 'Додај колону';
  @override
  String get kanbanCardHint => 'Наслов картице';
  @override
  String get kanbanColumnHint => 'Назив колоне';
  @override
  String get kanbanCardActions => 'Радње картице';
  @override
  String get kanbanColumnActions => 'Радње колоне';
  @override
  String get kanbanDeleteColumn => 'Обриши колону';
  @override
  String get kanbanMoveLeft => 'Премести улево';
  @override
  String get kanbanMoveRight => 'Премести удесно';
  @override
  String get kanbanMoveUp => 'Премести горе';
  @override
  String get kanbanMoveDown => 'Премести доле';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Картица $position од $total, колона $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Премештено у $column, позиција $position од $total';
  @override
  String get kanbanMoveTo => 'Премести у…';
  @override
  String get kanbanLongPressHint =>
      'Дуго притисните картицу да бисте је преместили';
  @override
  String get kanbanEmptyColumn => 'Нема картица у овој колони';
  @override
  String get kanbanEditCard => 'Уреди картицу';
  @override
  String get kanbanSetLimit => 'Постави ограничење картица…';
  @override
  String get kanbanClearLimit => 'Уклони ограничење';
  @override
  String get kanbanLimitHint => 'Највише картица у колони';
  @override
  String get kanbanCollapseColumn => 'Скупи колону';
  @override
  String get kanbanExpandColumn => 'Прошири колону';
  @override
  String get kanbanUnsorted => 'Без колоне';
  @override
  String get kanbanQueryNoColumns =>
      'Додајте списак columns: у frontmatter да одредите колоне табле.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Ниједна белешка још нема ознаку #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Отвори $path';
  @override
  String get tasksForNoteTitle => 'Задаци за ову белешку';
  @override
  String get tasksForNoteEmpty => 'Ниједан задатак не води ка овој белешци';
  @override
  String get tasksForNoteNew => 'Нови задатак';
  @override
  String get tasksForNoteNewHere => 'Нови задатак за ову белешку';
  @override
  String get moveToTasks => 'Премести у задатке';
  @override
  String get moveToTasksConfirm => 'Премести';
  @override
  String get movedToTasksOne => 'Премештено у задатке';
  @override
  String movedToTasks(int n) => 'Премештено у задатке: $n';
  @override
  String get moveToTasksHasSubItems => 'Има подставке — прво их преместите';
  @override
  String get moveToTasksNeedsItem => 'Поставите курсор на ставку са кукицом';
  @override
  String get moveToTasksSubtitle =>
      'Претвара ставке са кукицом у задатке и уклања их из белешке';
  @override
  String get todoBlockTitle => 'Задаци';
  @override
  String get todoBlockLinkedHere => 'повезано са овом белешком';
  @override
  String todoBlockLinkedTo(String note) => 'повезано са $note';
  @override
  String todoBlockProject(String name) => 'пројекат $name';
  @override
  String todoBlockContext(String name) => 'контекст $name';
  @override
  String todoBlockTag(String name) => 'ознака $name';
  @override
  String viewNot(String what) => 'није $what';
  @override
  String viewWith(String what) => 'са пољем „$what“';
  @override
  String viewWithout(String what) => 'без поља „$what“';
  @override
  String get todoBlockDueOverdue => 'закаснело';
  @override
  String get todoBlockDueToday => 'рок данас';
  @override
  String todoBlockDueWithin(int days) => 'рок у наредних $days дана';
  @override
  String todoBlockDueOn(String date) => 'рок $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'рок од $from до $to';
  @override
  String todoBlockPriority(String range) => 'приоритет $range';
  @override
  String get todoBlockDoneOnly => 'завршено';
  @override
  String get todoBlockOpenAndDone => 'отворено и завршено';
  @override
  String get todoBlockSortPriority => 'по приоритету';
  @override
  String get todoBlockSortFile => 'редом из датотеке';
  @override
  String todoBlockUnknownKey(String key) => 'Непознат кључ $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Непознат кључ $key — да ли сте мислили $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Не могу да прочитам “$value” за $key. Очекује се: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key тражи вредност';
  @override
  String get todoBlockNoColon => 'Очекује се “кључ: вредност”';
  @override
  String todoBlockRepeatedKey(String key) => '$key је наведен двапут';
  @override
  String todoBlockLine(int n) => 'Ред $n блока';
  @override
  String todoBlockNoNote(String name) => 'Ниједна белешка не одговара $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Више белешки одговара $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'сваки дан' : 'сваких $n дана';
  @override
  String recurWeeks(int n) => n == 1
      ? 'сваке недеље'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'сваке $n недеље'
      : 'сваких $n недеља';
  @override
  String recurMonths(int n) => n == 1
      ? 'сваки месец'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'сваког $n месеца'
      : 'сваких $n месеци';
  @override
  String recurYears(int n) => n == 1
      ? 'сваке године'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'сваке $n године'
      : 'сваких $n година';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'сваки радни дан' : 'сваких $n радних дана';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 6, 7}.contains(weekday)
        ? const ['1.', '2.', '3.', '4.', 'последња']
        : const ['1.', '2.', '3.', '4.', 'последњи'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, од рока';
  @override
  String get todoRepeat => 'Понављање';
  @override
  String get todoRepeatNever => 'Никад';
  @override
  String get todoRepeatCustom => 'Прилагођено…';
  @override
  String get recurEvery => 'Сваких';
  @override
  String get recurUnitDays => 'Дани';
  @override
  String get recurUnitWeeks => 'Недеље';
  @override
  String get recurUnitMonths => 'Месеци';
  @override
  String get recurUnitYears => 'Године';
  @override
  String get recurFromDueDate => 'Од рока';
  @override
  String get recurFromCompletion => 'Од завршетка';

  @override
  String get settingsSectionDictionaries => 'Речници';

  @override
  String get dictionariesIntro =>
      'Значења се траже у речницима сачуваним на овом уређају, по један за '
      'сваки језик. Претрага никада не иде на мрежу.';

  @override
  String get dictionariesInstalled => 'Инсталирани';

  @override
  String get dictionariesDownload => 'Преузми речник';

  @override
  String get dictionariesSearchHint => 'Тражи језик';

  @override
  String get dictionariesNoneInstalled => 'Још није инсталиран ниједан речник.';

  @override
  String get dictionariesUnavailable => 'Још нема речника за преузимање.';

  @override
  String get dictionariesNoMatch => 'Ниједан језик не одговара претрази.';

  @override
  String get dictionariesAllInstalled => 'Сви доступни речници су инсталирани.';

  @override
  String dictionaryDefinitions(String language) => 'Дефиниције: $language';

  @override
  String dictionaryServes(String languages) => 'За: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Избрисати речник $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Ослобађа $size. Можете га поново преузети.';

  @override
  String get dictionaryUnpacking => 'Распакивање…';

  @override
  String dictionaryIndexing(int percent) => 'Прављење индекса… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Не може се користити: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Речник $language није било могуће избрисати: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Језик PDF-а';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF не каже на ком је језику па се користи први језик провере '
      'правописа библиотеке док га не промените у панелу значења. Избор се '
      'памти за ту датотеку.';

  @override
  String get dictionaryNotice =>
      'Речници су у фасцикли података апликације, не у библиотеци: не '
      'синхронизују се и нису белешке. Индекс речника се сам поново изгради '
      'ако се избрише.';

  @override
  String get dictionaryLicense =>
      'Текстови са Wiktionary-ја, CC BY-SA 4.0 и GFDL, издвојени алатом '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Индекс није било могуће направити: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Значење';

  @override
  String get lookUpSelectWord => 'Изаберите реч да видите њено значење';

  @override
  String get lookUpCopy => 'Копирај дефиницију';

  @override
  String get lookUpAnnotate => 'Забележи са дефиницијом';

  @override
  String get lookUpLanguageTitle => 'Тражи у';

  @override
  String get lookUpBack => 'Назад на претходну претрагу';

  @override
  String lookUpFromForm(String form) => 'Из облика „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Из облика „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) =>
      'Облик речи „$lemma“ ($tags)';

  @override
  String lookUpFormOfPlain(String lemma) => 'Облик речи „$lemma“';

  @override
  String get lookUpForms => 'Облици';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Пише се и „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Дефиниција на енглеском';

  @override
  String get lookUpDidYouMean => 'Да ли сте мислили';

  @override
  String get lookUpNearby => 'Оближњи чланци';

  @override
  String lookUpNoDefinition(String language) => '$language · без дефиниције';

  @override
  String lookUpNotFound(String language) =>
      'Речник: $language – нема одреднице за ово, ни облика из ког би се '
      'извело.';

  @override
  String lookUpNoPack(String language) =>
      'На овом уређају нема речника: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Преузми $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'или промени језик';

  @override
  String lookUpNoPackOffered(String language) =>
      'Речник: $language – још није доступан за преузимање.';

  @override
  String lookUpUnavailable(String language) =>
      'Речник: $language – не може се користити.';

  @override
  String get lookUpOpenSettings => 'Отвори речнике у подешавањима';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'именица',
    'name': 'властита именица',
    'verb': 'глагол',
    'adj': 'придев',
    'adv': 'прилог',
    'pron': 'заменица',
    'det': 'детерминатор',
    'prep': 'предлог',
    'postp': 'постпозиција',
    'conj': 'везник',
    'intj': 'узвик',
    'num': 'број',
    'article': 'члан',
    'particle': 'речца',
    'prefix': 'префикс',
    'suffix': 'суфикс',
    'phrase': 'фраза',
    'proverb': 'пословица',
    'abbrev': 'скраћеница',
    'contraction': 'контракција',
    'masculine': 'мушки род',
    'feminine': 'женски род',
    'neuter': 'средњи род',
    'common': 'заједнички род',
    'singular': 'једнина',
    'plural': 'множина',
    'dual': 'дуал',
    'first-person': 'прво лице',
    'second-person': 'друго лице',
    'third-person': 'треће лице',
    'present': 'презент',
    'past': 'прошло време',
    'future': 'будуће време',
    'imperfect': 'имперфекат',
    'preterite': 'аорист',
    'participle': 'глаголски придев',
    'infinitive': 'инфинитив',
    'gerund': 'глаголски прилог',
    'indicative': 'индикатив',
    'subjunctive': 'конјунктив',
    'conditional': 'потенцијал',
    'imperative': 'императив',
    'comparative': 'компаратив',
    'superlative': 'суперлатив',
    'diminutive': 'деминутив',
    'nominative': 'номинатив',
    'accusative': 'акузатив',
    'genitive': 'генитив',
    'dative': 'датив',
    'definite': 'одређени вид',
    'indefinite': 'неодређени вид',
    'active': 'активни',
    'passive': 'пасивни',
    'alternative': 'алтернативни облик',
  };

  @override
  String get shortcutReaderSection => 'Читање књига и PDF-ова';

  @override
  String get diagramBuilderTitleFlowchart => 'Нови дијаграм тока';
  @override
  String get diagramBuilderTitleSequence => 'Нови секвенцни дијаграм';
  @override
  String get diagramBuilderTitlePie => 'Нови кружни дијаграм';
  @override
  String get diagramBuilderTitleMindMap => 'Нова мапа ума';
  @override
  String get diagramBuilderEditTitleMindMap => 'Уреди мапу ума';
  @override
  String diagramBuilderSummaryMindMap(int topics) => 'Мапа ума. Теме: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Додај тему испод ове';
  @override
  String get diagramBuilderAddTopicBeside => 'Додај тему поред ове';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Обрисати ову тему?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Брисањем се бришу и теме испод ње: $count.';
  @override
  String get diagramBuilderShapePlain => 'Без оквира';
  @override
  String get diagramBuilderShapeCloud => 'Облак';
  @override
  String get diagramBuilderShapeBang => 'Прасак';
  @override
  String get diagramBuilderTitleGantt => 'Нови гантограм';
  @override
  String get diagramBuilderEditTitleGantt => 'Уреди гантограм';
  @override
  String diagramBuilderSummaryGantt(int tasks) => 'Гантограм. Задаци: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Додајте задатак да видите гантограм.';
  @override
  String get diagramBuilderAddTask => 'Задатак';
  @override
  String get diagramBuilderAddTaskAfter => 'Додај задатак после овог';
  @override
  String get diagramBuilderTaskStarts => 'Почиње';
  @override
  String get diagramBuilderTaskEnds => 'Завршава се';
  @override
  String get diagramBuilderTaskPrevious => 'Кад се заврши претходни';
  @override
  String get diagramBuilderTaskOnDate => 'На датум';
  @override
  String diagramBuilderTaskUntil(String name) => 'До почетка: $name';
  @override
  String get diagramBuilderTaskLasts => 'Траје';
  @override
  String get diagramBuilderTaskHours => 'Сати';
  @override
  String get diagramBuilderTaskMinutes => 'Минути';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Напишите га као $format';
  @override
  String get diagramBuilderTaskProgress => 'Напредак';
  @override
  String get diagramBuilderTaskPlanned => 'Планирано';
  @override
  String get diagramBuilderTaskActive => 'У току';
  @override
  String get diagramBuilderTaskDone => 'Готово';
  @override
  String get diagramBuilderTaskCritical => 'Критично';
  @override
  String get diagramBuilderTaskMilestone => 'Прекретница';
  @override
  String get diagramBuilderDaysOff => 'Нерадни дани';
  @override
  String get diagramBuilderDayOff => 'Датум';
  @override
  String get diagramBuilderAxisFormat => 'Датуми на оси';
  @override
  String get diagramBuilderTitleTimeline => 'Нова временска линија';
  @override
  String get diagramBuilderEditTitleTimeline => 'Уреди временску линију';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Временска линија. Периоди: $periods. Догађаји: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Додајте период да видите временску линију.';
  @override
  String get diagramBuilderAddPeriod => 'Период';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Обрисати овај период?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Брисањем се бришу и његови догађаји: $count.';
  @override
  String get diagramBuilderTitleState => 'Нови дијаграм стања';
  @override
  String get diagramBuilderEditTitleState => 'Уреди дијаграм стања';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Дијаграм стања. Стања: $states. Стрелице: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Додајте стање да видите дијаграм.';
  @override
  String diagramBuilderStatesTab(int count) => 'Стања $count';
  @override
  String get diagramBuilderAddState => 'Стање';
  @override
  String get diagramBuilderAddStateAfter => 'Додај стање после овог';
  @override
  String get diagramBuilderAddStateBeside => 'Додај стање поред овог';
  @override
  String get diagramBuilderShapeStart => 'Почетак';
  @override
  String get diagramBuilderShapeEnd => 'Крај';
  @override
  String get diagramBuilderShapeFork => 'Гранање или спајање';
  @override
  String get diagramBuilderNoStates => 'Још нема стања. Додајте га испод.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Још нема стрелица. Повежите два стања помоћу Стрелице.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Обрисати ово стање?';
  @override
  String diagramBuilderGroupStates(int count) => 'Стања у групи: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Још нема група. Група је стање које садржи друга.';
  @override
  String diagramBuilderNoteOn(String name) => 'Белешка уз: $name';
  @override
  String get diagramBuilderClose => 'Затвори';
  @override
  String get diagramBuilderInsert => 'Уметни';
  @override
  String get diagramBuilderDiscardTitle => 'Одбацити овај дијаграм?';
  @override
  String get diagramBuilderDiscardBody =>
      'Оно што сте направили овде још није у белешци.';
  @override
  String get diagramBuilderDiscard => 'Одбаци';
  @override
  String get diagramBuilderKeepEditing => 'Настави са уређивањем';
  @override
  String get diagramBuilderPreviewCaption =>
      'Нацртао Niman, онако како ће изгледати у белешци';
  @override
  String get diagramBuilderMermaidText => 'Mermaid текст';
  @override
  String get diagramBuilderFit => 'Уклопи у приказ';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Дијаграм тока. Кораци: $steps. Стрелице: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Секвенцни дијаграм. Учесници: $participants. Поруке и белешке: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Кружни дијаграм. Исечци: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Додајте корак да бисте видели дијаграм тока.';
  @override
  String get diagramBuilderEmptySequence =>
      'Додајте учесника да бисте видели дијаграм.';
  @override
  String get diagramBuilderEmptyPie =>
      'Додајте исечак са вредношћу изнад нуле да бисте видели дијаграм.';
  @override
  String get diagramBuilderCannotDraw => 'Ово још не може да се нацрта.';
  @override
  String get diagramBuilderMore => 'Још радњи';
  @override
  String get diagramBuilderDragHandle => 'Превуците да промените редослед';
  @override
  String get diagramBuilderLabel => 'Ознака';
  @override
  String get diagramBuilderText => 'Текст';
  @override
  String get diagramBuilderFrom => 'Од';
  @override
  String get diagramBuilderTo => 'До';
  @override
  String get diagramBuilderTitle => 'Наслов';
  @override
  String get diagramBuilderShowValues => 'Прикажи вредности';
  @override
  String get diagramBuilderSlices => 'Исечци';
  @override
  String diagramBuilderTotal(String total) => 'Укупно $total';
  @override
  String get diagramBuilderAddSlice => 'Исечак';
  @override
  String get diagramBuilderValue => 'Вредност';
  @override
  String get diagramBuilderValueDown => 'Смањи вредност';
  @override
  String get diagramBuilderValueUp => 'Повећај вредност';
  @override
  String get diagramBuilderValueInvalid => 'Унесите број изнад нуле';
  @override
  String get diagramBuilderDirection => 'Смер';
  @override
  String get diagramBuilderDirectionDown => 'Доле';
  @override
  String get diagramBuilderDirectionRight => 'Десно';
  @override
  String get diagramBuilderDirectionUp => 'Горе';
  @override
  String get diagramBuilderDirectionLeft => 'Лево';
  @override
  String diagramBuilderStepsTab(int count) => 'Кораци $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Стрелице $count';
  @override
  String get diagramBuilderAddStep => 'Корак';
  @override
  String get diagramBuilderAddChoice => 'Избор';
  @override
  String get diagramBuilderAddArrow => 'Стрелица';
  @override
  String get diagramBuilderShape => 'Облик';
  @override
  String get diagramBuilderShapeBox => 'Правоугаоник';
  @override
  String get diagramBuilderShapeRounded => 'Заобљени правоугаоник';
  @override
  String get diagramBuilderShapePill => 'Капсула';
  @override
  String get diagramBuilderShapeChoice => 'Избор';
  @override
  String get diagramBuilderShapeCircle => 'Круг';
  @override
  String get diagramBuilderNoSteps => 'Још нема корака. Додајте један испод.';
  @override
  String get diagramBuilderNoArrows =>
      'Још нема стрелица. Повежите два корака помоћу Стрелице.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Обрисати овај корак?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Брисањем се бришу и стрелице које га додирују: $arrows.';
  @override
  String get diagramBuilderEdit => 'Уреди';
  @override
  String get diagramBuilderNewArrow => 'Нова стрелица';
  @override
  String get diagramBuilderEditArrow => 'Уреди стрелицу';
  @override
  String get diagramBuilderSwap => 'Замени Од и До';
  @override
  String get diagramBuilderLine => 'Линија';
  @override
  String get diagramBuilderLineSolid => 'Пуна';
  @override
  String get diagramBuilderLineDotted => 'Тачкаста';
  @override
  String get diagramBuilderLineThick => 'Дебела';
  @override
  String get diagramBuilderLineHidden => 'Скривена';
  @override
  String get diagramBuilderEnds => 'Крајеви';
  @override
  String get diagramBuilderEndsArrow => 'Стрелица';
  @override
  String get diagramBuilderEndsBoth => 'У оба смера';
  @override
  String get diagramBuilderEndsNone => 'Нема';
  @override
  String get diagramBuilderEndsCircle => 'Круг';
  @override
  String get diagramBuilderEndsCross => 'Крстић';
  @override
  String get diagramBuilderArrowAdd => 'Додај стрелицу';
  @override
  String get diagramBuilderArrowSave => 'Сачувај';
  @override
  String get diagramBuilderAddAfter => 'Додај корак после овог';
  @override
  String get diagramBuilderAddBeside => 'Додај корак поред овог';

  @override
  String get diagramBuilderDrawingTab => 'Цртеж';

  @override
  String get diagramBuilderListTab => 'Листа';

  @override
  String get diagramBuilderDragToConnect => 'Превуците да повежете';

  @override
  String get diagramBuilderAddParticipantAfter => 'Додај учесника после овог';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Двоструки круг';
  @override
  String get diagramBuilderShapeSubroutine => 'Потпроцес';
  @override
  String get diagramBuilderShapeDatabase => 'База података';
  @override
  String get diagramBuilderShapeHexagon => 'Шестоугао';
  @override
  String get diagramBuilderShapeFlag => 'Застава';
  @override
  String get diagramBuilderShapeParallelogram => 'Паралелограм нагнут удесно';
  @override
  String get diagramBuilderShapeParallelogramAlt => 'Паралелограм нагнут улево';
  @override
  String get diagramBuilderShapeTrapezoid => 'Трапез';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Обрнути трапез';
  @override
  String get diagramBuilderColour => 'Боја';
  @override
  String get diagramBuilderColourNone => 'Нема';
  @override
  String get diagramBuilderColourGrey => 'Сива';
  @override
  String get diagramBuilderColourRed => 'Црвена';
  @override
  String get diagramBuilderColourOrange => 'Наранџаста';
  @override
  String get diagramBuilderColourYellow => 'Жута';
  @override
  String get diagramBuilderColourGreen => 'Зелена';
  @override
  String get diagramBuilderColourTeal => 'Тиркизна';
  @override
  String get diagramBuilderColourBlue => 'Плава';
  @override
  String get diagramBuilderColourPurple => 'Љубичаста';
  @override
  String get diagramBuilderColourOther => 'Друга…';
  @override
  String get diagramBuilderColourCustom => 'Прилагођена';
  @override
  String diagramBuilderColourClass(String name) => 'Класа: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Групе $count';
  @override
  String get diagramBuilderGroup => 'Група';
  @override
  String get diagramBuilderGroupNone => 'Без групе';
  @override
  String get diagramBuilderGroupNew => 'Нова група';
  @override
  String diagramBuilderGroupSteps(int count) => 'Кораци у групи: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Још нема група. Група је оквир са насловом око неких корака.';
  @override
  String get diagramBuilderDirectionAsChart => 'Исто као дијаграм';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Уклонити ову групу?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Њен садржај остаје. Уклањају се и стрелице које додирују групу: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Избрисати неке стрелице?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Стрелица не може да додирује празну групу, нити да спаја групу са оним '
      'што је у њој. Стрелица за брисање: $arrows.';
  @override
  String get diagramBuilderKept => 'Задржано како је написано';
  @override
  String diagramBuilderKeptAfter(String name) => 'После: $name';
  @override
  String get diagramBuilderKeptAtStart => 'На почетку';
  @override
  String get diagramBuilderBlock => 'Блок';
  @override
  String get diagramBuilderBlockAlt => 'Алтернативе';
  @override
  String get diagramBuilderBlockOpt => 'Опционо';
  @override
  String get diagramBuilderBlockLoop => 'Петља';
  @override
  String get diagramBuilderBlockPar => 'Паралелно';
  @override
  String get diagramBuilderBlockCritical => 'Критично';
  @override
  String get diagramBuilderBlockBreak => 'Прекид';
  @override
  String get diagramBuilderBlockRect => 'Обојена позадина';
  @override
  String get diagramBuilderBlockSection => 'Одељак';
  @override
  String get diagramBuilderBlockAddSection => 'Додај одељак';
  @override
  String diagramBuilderBlockEnd(String block) => 'Крај блока: $block';
  @override
  String get diagramBuilderBlockWrap => 'Стави у блок';
  @override
  String get diagramBuilderActivationStart => 'Постаје активан';
  @override
  String get diagramBuilderActivationEnd => 'Више није активан';
  @override
  String get diagramBuilderActivity => 'Активност';
  @override
  String get diagramBuilderActivityNone => 'Без промене';
  @override
  String get diagramBuilderActivityReceiver => 'Прималац постаје активан';
  @override
  String get diagramBuilderActivitySender => 'Пошиљалац више није активан';
  @override
  String get diagramBuilderActivityStray =>
      'Овде није био активан, па друге Mermaid апликације одбијају овај '
      'дијаграм.';
  @override
  String get diagramBuilderNumbering => 'Бројеви порука';
  @override
  String get diagramBuilderNumberingOn => 'Приказани одавде';
  @override
  String get diagramBuilderNumberingOff => 'Скривени одавде';
  @override
  String get diagramBuilderNumberingStart => 'Први број';
  @override
  String get diagramBuilderNumberingStep => 'Увећање';
  @override
  String get diagramBuilderBox => 'Оквир';
  @override
  String get diagramBuilderBoxNone => 'Без оквира';
  @override
  String get diagramBuilderBoxNew => 'Нови оквир';
  @override
  String get diagramBuilderParticipants => 'Ко учествује';
  @override
  String get diagramBuilderParticipant => 'Учесник';
  @override
  String get diagramBuilderActor => 'Актер';
  @override
  String get diagramBuilderName => 'Име';
  @override
  String get diagramBuilderMoveLeft => 'Помери лево';
  @override
  String get diagramBuilderMoveRight => 'Помери десно';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Уклонити овог учесника?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Уклањањем се уклањају и поруке и белешке које га помињу: $count.';
  @override
  String get diagramBuilderRemove => 'Уклони';
  @override
  String get diagramBuilderMessages => 'Поруке, по реду';
  @override
  String get diagramBuilderNoMessages => 'Још нема порука.';
  @override
  String get diagramBuilderAddMessage => 'Порука';
  @override
  String get diagramBuilderAddNote => 'Белешка';
  @override
  String get diagramBuilderReply => 'Одговор';
  @override
  String get diagramBuilderMessageKind => 'Стил стрелице';
  @override
  String get diagramBuilderMsgRequest => 'Захтев';
  @override
  String get diagramBuilderMsgLine => 'Линија';
  @override
  String get diagramBuilderMsgDashedLine => 'Испрекидана линија';
  @override
  String get diagramBuilderMsgCross => 'Крстић';
  @override
  String get diagramBuilderMsgDashedCross => 'Испрекидани крстић';
  @override
  String get diagramBuilderMsgAsync => 'Асинхроно';
  @override
  String get diagramBuilderMsgDashedAsync => 'Испрекидано асинхроно';
  @override
  String get diagramBuilderNotePlacement => 'Где';
  @override
  String get diagramBuilderNoteLeft => 'Лево од';
  @override
  String get diagramBuilderNoteRight => 'Десно од';
  @override
  String get diagramBuilderNoteOver => 'Изнад';
  @override
  String get diagramBuilderNoteAcross => 'Преко до';
  @override
  String get diagramBuilderNoteAcrossNone => 'Само један';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Уреди дијаграм тока';
  @override
  String get diagramBuilderEditTitleSequence => 'Уреди секвенцни дијаграм';
  @override
  String get diagramBuilderEditTitlePie => 'Уреди кружни дијаграм';
  @override
  String get diagramBuilderSave => 'Сачувај';
  @override
  String get diagramEdit => 'Уреди дијаграм';
  @override
  String get diagramEditAsText => 'Уреди као текст';
  @override
  String get diagramSaveImage => 'Сачувај као слику';
  @override
  String get diagramRefusedTitle => 'Овај дијаграм овде не може да се уреди';
  @override
  String diagramRefusedLine(int line, String reason) => 'Ред $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Овај дијаграм има превише редова за удобно уређивање овде. Уредите га '
      'као текст.';
  @override
  String get diagramRefusedNested =>
      'Овај дијаграм се налази унутар цитата или листе, где му визуелни '
      'уређивач не може приступити. Уредите га као текст.';
  @override
  String get diagramChangedTitle => 'Дијаграм је измењен';
  @override
  String get diagramChangedBody =>
      'Дијаграм у белешци није онај који сте отворили: у међувремену је '
      'измењен. Чување би преписало ту измену.';
  @override
  String get diagramChangedAddBelow => 'Додај испод као нови дијаграм';
  @override
  String get diagramIssueComment => 'Садржи коментар (ред који почиње са %%).';
  @override
  String get diagramIssueDirective => 'Садржи директиву %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Садржи блок front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Садржи ред стила који визуелни уређивач не може да повеже са оним што '
      'стилизује (class или linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Садржи subgraph који визуелни уређивач не може да задржи: са већ '
      'искоришћеним именом, празан са стрелицом ка њему или смер изван било '
      'ког subgraph.';
  @override
  String get diagramIssueBlock =>
      'Садржи else, and, option или end који не одговара свом блоку.';
  @override
  String get diagramIssueGroup =>
      'Садржи box који је празан или обухвата више од учесника један поред '
      'другог.';
  @override
  String get diagramIssueLifeline =>
      'Учесник се ствара или уништава успут (create или destroy).';
  @override
  String get diagramIssueMetadata =>
      'Садржи текст за приступачност који визуелни уређивач не чува.';
  @override
  String get diagramIssueEdge =>
      'Стрелица је написана у стилу који визуелни уређивач не нуди.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Нешто је дефинисано двапут, на два различита начина.';
  @override
  String get diagramIssueMessageArrow =>
      'Порука користи стрелицу коју визуелни уређивач не нуди.';
  @override
  String get diagramIssueNotePlacement =>
      'Белешка је постављена уз учеснике на начин који визуелни уређивач не '
      'нуди.';
  @override
  String get diagramIssueIdentifier => 'Ид не може да се задржи какав јесте.';
  @override
  String get diagramIssueValue => 'Исечак има вредност која није изнад нуле.';
  @override
  String get diagramIssueUnknownStatement =>
      'Визуелни уређивач не препознаје ову наредбу.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid не може да прочита овај ред.';
  @override
  String get diagramIssueWrongKind => 'За ову врсту дијаграма нема обрасца.';
  @override
  String get diagramIssueNotEquivalent =>
      'Визуелни уређивач није могао да упише овај дијаграм назад тачно онако '
      'како је нацртан.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Захтева курсор у кружном дијаграму, дијаграму тока или дијаграму '
      'секвенце';
  @override
  String get commandNeedReadsAloud =>
      'Потребан је уређај који може да чита наглас';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Страница $page од $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Странице $first–$last од $pages · $percent %';
  @override
  String get comicLookTitle => 'Изглед стрипова';
  @override
  String get comicMoreTooltip => 'Више за овај стрип';
  @override
  String get comicProgressHint =>
      'Додирните или превуците да бисте отишли на страницу';
  @override
  String get comicAppliesTo => 'Важи за';
  @override
  String get comicScopeThis => 'Овај стрип';
  @override
  String get comicScopeLibrary => 'Сви стрипови у овој библиотеци';
  @override
  String get comicScopeDevice => 'Сви стрипови отворени споља';
  @override
  String comicScopeThisHint(String name) => '$name: ови избори важе само овде.';
  @override
  String get comicScopeLibraryHint =>
      'Полазна тачка сваког стрипа у овој библиотеци.';
  @override
  String get comicScopeDeviceHint =>
      'Полазна тачка сваког стрипа отвореног ван библиотеке, на овом уређају.';
  @override
  String get comicModeTitle => 'Читање';
  @override
  String get comicModePages => 'Једна страница одједном';
  @override
  String get comicModeStream => 'Непрекидан ток';
  @override
  String get comicWidthTitle => 'Ширина страница';
  @override
  String get comicWidthAutomatic => 'Аутоматска';
  @override
  String get comicWidthCustom => 'Прилагођена';
  @override
  String get comicWidthWindow => 'Цео прозор';
  @override
  String get comicWidthHint => 'На ужем екрану странице га испуњавају.';
  @override
  String get comicAxisTitle => 'Странице се окрећу';
  @override
  String get comicAxisHorizontal => 'Хоризонтално';
  @override
  String get comicAxisVertical => 'Вертикално';
  @override
  String get comicDirectionTitle => 'Смер';
  @override
  String get comicDirectionLtr => 'С лева на десно';
  @override
  String get comicDirectionRtl => 'С десна на лево';
  @override
  String get comicSpreadsTitle => 'Дупле странице';
  @override
  String get comicSpreadsNever => 'Никада';
  @override
  String get comicSpreadsWide => 'На широком екрану';
  @override
  String get comicSpreadsAlways => 'Увек';
  @override
  String get comicCoverAloneTitle => 'Насловна страна сама';
  @override
  String get comicCoverAloneHint =>
      'Помера парове за једну страницу ако се дупле странице не поклапају.';
  @override
  String get comicRecognisedManga => 'Препознат као манга према ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Препознат као webtoon';
  @override
  String get comicRecognisedStrips => 'Његове странице су дугачке траке';
  @override
  String get comicUseLibraryLook => 'Користи изглед библиотеке';
  @override
  String get comicUseDeviceLook => 'Користи изглед стрипова отворених споља';
  @override
  String get comicLookSubtitle => 'Странице или ток, смер, тема';
  @override
  String comicPageLabel(int page) => 'Страница $page';
  @override
  String get comicCopyAreaLink => 'Копирај везу до ове области';
  @override
  String get annotationPictureHint =>
      'Слика иде у белешку, сачувана у фасцикли '
      'прилога, са везом назад овамо.';
  @override
  String get annotationPictureFailed =>
      'За ову анотацију није било могуће направити слику.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Каталози';
  @override
  String get shelfYourLibrary => 'ваша библиотека';
  @override
  String get featureOffCatalogs => 'Искључено: само књиге саме библиотеке';
  @override
  String get shelfAddCatalog => 'Додај каталог';
  @override
  String get shelfNoCatalogs =>
      'Још нема каталога. Додајте један да бисте прегледали његове књиге.';
  @override
  String get catalogEdit => 'Уреди';
  @override
  String get catalogEditTitle => 'Уређивање каталога';
  @override
  String get catalogRemove => 'Уклони';
  @override
  String catalogRemoveTitle(String name) => 'Уклонити „$name“?';
  @override
  String get catalogRemoveBody =>
      'Каталог се уклања из библиотеке на свим уређајима, а његова лозинка са '
      'овог. Већ преузете књиге остају.';
  @override
  String get catalogAddressLabel => 'Адреса каталога';
  @override
  String get catalogName => 'Назив';
  @override
  String get catalogPasswordNote =>
      'Лозинка остаје на овом уређају, у безбедној меморији система. Назив, '
      'адреса и корисник каталога путују са библиотеком: други уређаји траже '
      'само лозинку.';
  @override
  String get catalogTry => 'Пробај';
  @override
  String get catalogAdd => 'Додај';
  @override
  String get catalogPlainWarning =>
      'Адреса је http://: лозинка и књиге путују нешифровано. То је у реду на '
      'кућној мрежи или преко VPN-а.';
  @override
  String catalogFound(String title) => 'OPDS каталог „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS каталог „$title“. Тражи корисника и лозинку.';
  @override
  String get catalogNeedsCredentials => 'Каталог тражи корисника и лозинку.';
  @override
  String get catalogCredentialsRefused =>
      'Каталог није прихватио овог корисника и лозинку.';
  @override
  String get catalogNotOpds => 'Адреса одговара, али не OPDS каталогом.';
  @override
  String get catalogNotFound => 'На овој адреси нема ничега.';
  @override
  String get catalogUnreachable => 'Каталог није доступан.';
  @override
  String get catalogAddressEmpty => 'Унесите адресу каталога.';
  @override
  String get catalogAddressScheme =>
      'Адреса мора почињати са http:// или https://.';
  @override
  String get catalogAddressCredentials =>
      'Не стављајте корисника и лозинку у адресу: за њих постоје засебна поља.';
  @override
  String get catalogAddressInvalid => 'Ово није веб адреса.';
  @override
  String catalogPasswordTitle(String name) => 'Лозинка за „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Овај уређај још нема лозинку за $user. Остаће овде, у безбедној '
      'меморији система.';
  @override
  String get catalogEnterPassword => 'Унеси лозинку';
  @override
  String get catalogBack => 'Назад';
  @override
  String get catalogSearchHint => 'Претражи каталог';
  @override
  String get catalogEmpty => 'Овде нема ничега.';
  @override
  String get catalogMoreFailed => 'Следећа страница није учитана.';
  @override
  String get catalogStateDrm => 'Заштићено DRM-ом: Niman не може да га отвори';
  @override
  String get catalogStateNoFormat => 'Нема формата који Niman може да отвори';
  @override
  String catalogDownloading(String percent) => 'Преузимање $percent%';
  @override
  String get catalogDownloadingUnknown => 'Преузимање…';
  @override
  String get catalogFormats => 'Формат';
  @override
  String get catalogFormatNoOpen => 'не отвара се у Niman-у';
  @override
  String catalogFromCatalog(String name) => 'Из каталога $name';
  @override
  String get catalogDownloadIntoLibrary => 'Преузми у библиотеку';
  @override
  String get tabShelf => 'Књиге';
  @override
  String get shelfInLibrary => 'У библиотеци';
  @override
  String shelfFromCatalog(String name) => 'из $name';
  @override
  String get shelfFromACatalog => 'из каталога';
  @override
  String get shelfReading => 'У читању';
  @override
  String get shelfAll => 'Све';
  @override
  String get shelfFound => 'Пронађене';
  @override
  String get shelfUnread => 'Непрочитане';
  @override
  String get shelfRead => 'Прочитане';
  @override
  String get shelfComics => 'Стрипови';
  @override
  String get shelfKind => 'Формат';
  @override
  String get shelfState => 'Стање читања';
  @override
  String get shelfRating => 'Оцена';
  @override
  String get shelfRatingAny => 'Било која оцена';
  @override
  String get shelfRated => 'Оцењене';
  @override
  String get shelfUnrated => 'Без оцене';
  @override
  String shelfStarsAtLeast(int stars) => '$stars звездице или више';
  @override
  String shelfStars(int stars) => '$stars од 5 звездица';

  @override
  String shelfChapters(int count) => '$count погл.';
  @override
  String get shelfWithReview => 'Са рецензијом';
  @override
  String get shelfWithHighlights => 'Са истакнутим деловима';
  @override
  String get shelfOrigin => 'Порекло';
  @override
  String get shelfOriginAny => 'Било које порекло';
  @override
  String get shelfInFolderOnly => 'Само у фолдеру';
  @override
  String get shelfAuthor => 'Аутор';
  @override
  String get shelfAuthorAny => 'Било који аутор';
  @override
  String get shelfSeries => 'Серија';
  @override
  String get shelfSeriesAny => 'Било која серија';
  @override
  String get shelfFindName => 'Пронађи име';
  @override
  String get shelfYourRating => 'Ваша оцена';
  @override
  String get shelfRatingHint =>
      'Поново додирните изабрану звездицу да бисте је уклонили';
  @override
  String get shelfReview => 'Рецензија';
  @override
  String get shelfReviewHint => 'Шта мислите о њој?';
  @override
  String get shelfReviewWhere =>
      'Чува се на почетку белешке са анотацијама књиге';
  @override
  String shelfReadOn(String date) => 'Прочитано $date';
  @override
  String get shelfMarkRead => 'Означи као прочитано';
  @override
  String get shelfMarkUnread => 'Означи као непрочитано';
  @override
  String get shelfReadAgain => 'Читај поново од почетка';
  @override
  String get shelfBookDetails => 'О књизи';
  @override
  String get shelfVerdictFailed => 'Белешка књиге није могла да се запише';
  @override
  String get shelfSaveCopy => 'Сачувај копију…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Није успело за $failed од $total књига';
  @override
  String get shelfTrashOff =>
      'Кош је искључен: књига обрисана овде не би могла да се врати';
  @override
  String get shelfOpenPlace => 'Отвори место';
  @override
  String get shelfSearch => 'Претрага књига';
  @override
  String get shelfSearchHint => 'Наслов или аутор';
  @override
  String get shelfSort => 'Поређај по';
  @override
  String get shelfSortLastRead => 'Последње читање';
  @override
  String get shelfSortUnread => 'Прво непрочитане';
  @override
  String get shelfSortTitle => 'Наслов';
  @override
  String get shelfSortAdded => 'Датум додавања';
  @override
  String get shelfSortChapters => 'Поглавља';
  @override
  String get shelfFilters => 'Филтери';
  @override
  String get shelfClearFilters => 'Уклони филтере';
  @override
  String get shelfNoBooks =>
      'Још нема књига. Овде се појављују EPUB, PDF и стрипови из библиотеке.';
  @override
  String get shelfNoMatch => 'Ниједна књига не одговара овим филтерима.';
  @override
  String get shelfLoadFailed => 'Књиге није било могуће прочитати.';
  @override
  String get catalogStorageFull => 'На уређају нема више слободног простора.';
  @override
  String get catalogStorageFailed =>
      'У фасциклу библиотеке није могуће писати.';
  @override
  String get catalogDownloadNotBook => 'Каталог није послао књигу.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ није преузета. $reason';
  @override
  String get booksFolderDefault => 'Књиге';
  @override
  String get unknownAuthorFolder => 'Непознат аутор';
  @override
  String get catalogDownloadFolderTitle => 'Фасцикла за преузете књиге';
  @override
  String get catalogDownloadFolderHint =>
      'Књиге иду овде, једна фасцикла по аутору.';
  @override
  String get catalogReadOnline => 'Читај на мрежи';
  @override
  String get catalogPageNotPicture => 'Каталог није послао слику.';
  @override
  String get catalogPagesNotListed =>
      'Каталог није послао списак страница овог стрипа.';
  @override
  String get catalogPublicTitle => 'Јавни каталози';
  @override
  String get catalogPublicAdded => 'Додато';
  @override
  String get catalogPublicGutenberg =>
      'Бесплатне књиге у јавном власништву, на многим језицима';
  @override
  String get catalogPublicTextos => 'Бесплатна класична књижевност на шпанском';
  @override
  String get catalogPublicWolneLektury =>
      'Бесплатна пољска књижевност и школска лектира';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Формат';
  @override
  String get convertHow => 'Како';
  @override
  String get convertWhere => 'Где';
  @override
  String get convertHowBooks => 'Како, за књиге';
  @override
  String get convertHowFile => 'Једна датотека по белешци';
  @override
  String get convertHowFileDetail => 'Потфасцикле остају какве јесу';
  @override
  String get convertHowBook => 'Једна књига';
  @override
  String get convertHowBookDetail => 'Свака белешка је поглавље';
  @override
  String get convertHowZip => 'Све у једној ZIP датотеци';
  @override
  String get convertHowZipDetail => 'Једна датотека за слање';
  @override
  String get convertHowOnePdf => 'Један PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Свака белешка на новој страници, прво садржај';
  @override
  String get convertReasonPdfTooLarge =>
      'Белешке су превелике за један PDF. Направите zip.';
  @override
  String get convertPerChapterBooks => 'Фасцикла за сваку књигу';
  @override
  String get convertWhereOutsideFiles =>
      'У нову фасциклу, на месту које изаберете';
  @override
  String get convertWhereOutsideMixed =>
      'Само датотеке белешки; књиге и странице постају белешке у библиотеци';
  @override
  String convertWhereLibraryAt(String folder) =>
      'У $folder · додирните да промените';
  @override
  String get convertWhereBeside => 'Поред оригинала';
  @override
  String get convertWhereBesideDetail => 'Сваки резултат уз своју датотеку';
  @override
  String convertLeftOut(String names) =>
      'Нема шта да се претвори, изостављено: $names';
  @override
  String convertKindNotes(int n) => 'Белешке: $n';
  @override
  String convertKindBooks(int n) => 'Књиге: $n';
  @override
  String convertKindPages(int n) => 'Веб странице: $n';
  @override
  String get convertOriginalsStay => 'Оригинали остају где јесу.';
  @override
  String get convertCounting => 'Бројање белешки…';
  @override
  String get convertNoNotes => 'Овде нема белешке за претварање.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Датотеку није било могуће прочитати.';
  @override
  String get convertReasonPrint => 'Страницу није било могуће одштампати.';
  @override
  String get convertReasonOther => 'Нешто је пошло наопако са овом датотеком.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Заустави';
  @override
  String get convertStopping => 'Заустављање…';
  @override
  String get convertPaused => 'Паузирано док је апликација у позадини';
  @override
  String get convertPreparing => 'Припрема…';
  @override
  String get convertBusy => 'Друго претварање је већ у току.';
  @override
  String get convertReportDone => 'Претварање завршено';
  @override
  String get convertReportProblems => 'Неке датотеке нису претворене';
  @override
  String get convertReportStopped => 'Претварање заустављено';
  @override
  String get convertReportNone => 'Ништа није претворено';
  @override
  String convertReportConverted(int n) => 'Претворено: $n';
  @override
  String convertReportIn(String place) => 'У $place';
  @override
  String convertReportFailed(int n) => 'Непретворено: $n';
  @override
  String convertReportNotReached(int n) => 'Необрађено: $n';
  @override
  String get convertReportDiskFull => 'Диск је пун, па остатак није претворен.';
  @override
  String get convertReportNoEngine =>
      'PDF штампач је нестао, па остатак није претворен.';
  @override
  String get convertClose => 'Затвори';
  @override
  String get convertNeedsLibrary =>
      'Отворите библиотеку да бисте претворили датотеке.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Претварање није успело: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Претвори…';
  @override
  String get convertLibraryCommand => 'Претвори библиотеку…';
  @override
  String get convertBookCommand => 'Претвори књигу…';
  @override
  String get convertPageCommand => 'Претвори веб-страницу…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Прилози';
  @override
  String get attachmentsManage => 'Управљај прилозима';
  @override
  String get attachmentsManageSubtitle =>
      'Све датотеке библиотеке, са величином и белешкама које их користе';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count датотека, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count датотеке, $size'
      : '$count датотека, $size';
  @override
  String get attachmentsNone => 'Још нема прилога';
  @override
  String get attachmentsImages => 'Слике';
  @override
  String get attachmentsAudio => 'Звук';
  @override
  String get attachmentsDocuments => 'Документи';
  @override
  String get attachmentsOther => 'Остало';
  @override
  String get attachmentsUnused => 'Некоришћене';
  @override
  String get attachmentsDuplicates => 'Дупликати';
  @override
  String attachmentUsedIn(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? 'Користи се у $notes белешци'
      : notes % 10 >= 2 &&
            notes % 10 <= 4 &&
            (notes % 100 < 12 || notes % 100 > 14)
      ? 'Користи се у $notes белешке'
      : 'Користи се у $notes белешака';
  @override
  String attachmentNotes(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? '$notes белешка'
      : notes % 10 >= 2 &&
            notes % 10 <= 4 &&
            (notes % 100 < 12 || notes % 100 > 14)
      ? '$notes белешке'
      : '$notes белешака';
  @override
  String get attachmentNotUsed => 'Не користи се';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count некоришћена датотека, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count некоришћене датотеке, $size'
      : '$count некоришћених датотека, $size';
  @override
  String get attachmentsUnusedNone => 'Све датотеке се користе';
  @override
  String get attachmentsUnusedWait =>
      'Библиотека се још чита. Некоришћене датотеке ће се појавити када се '
      'читање заврши.';
  @override
  String get attachmentsUnusedBooks =>
      'Књиге, PDF и стрипови се овде никада не приказују.';
  @override
  String get attachmentNoUse => 'Употреба није пронађена';
  @override
  String get attachmentsCheckFirst => 'Прво проверите';
  @override
  String get attachmentsCheckFirstHint =>
      'Ниједна веза не води овде, али је назив у тексту неке белешке.';
  @override
  String attachmentNamedIn(String note) => 'Помиње се у $note';
  @override
  String get attachmentNamedInTrash => 'Помиње се у белешци у кошу';
  @override
  String attachmentsTrashed(int count) => 'Премештено у кош: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Трајно обрисати $count датотеку ($size)?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Трајно обрисати $count датотеке ($size)?'
      : 'Трајно обрисати $count датотека ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Кош је искључен у овој библиотеци, па датотеке не могу да се врате. '
      'Старије верзије белешки се не проверавају: нека их можда још помиње.';
  @override
  String attachmentsKept(int count) => 'Задржано јер се користи: $count';
  @override
  String get attachmentsNotSaved =>
      'Отворена белешка није могла да се сачува, па ништа није премештено.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 1 && groups % 100 != 11
      ? '$groups група, може се ослободити $size'
      : groups % 10 >= 2 &&
            groups % 10 <= 4 &&
            (groups % 100 < 12 || groups % 100 > 14)
      ? '$groups групе, може се ослободити $size'
      : '$groups група, може се ослободити $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Датотеке исте величине се читају и упоређују.';
  @override
  String get attachmentsDuplicatesFind => 'Пронађи дупликате';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Читање датотека: $done од $total';
  @override
  String get attachmentsDuplicatesNone => 'Ниједна датотека се не понавља';
  @override
  String attachmentIdentical(int count, String size) =>
      'Истоветне датотеке: $count, свака по $size';
  @override
  String get attachmentKeepOne => 'Задржи једну';
  @override
  String get attachmentsKeepOneHint =>
      'Белешке које користе друге копије водиће ка оној коју задржите, а '
      'копије иду у кош.';
  @override
  String get attachmentsStayTitle => 'Неке копије остају';
  @override
  String get attachmentUsedElsewhere => 'Користи се изван белешки';
  @override
  String get attachmentNameUnsure => 'Назив не може да се тражи';
  @override
  String get attachmentsUnusedUnread =>
      'Нису све датотеке могле да се прочитају, па се не може рећи које су '
      'некоришћене. Ништа није премештено.';
  @override
  String attachmentFrees(String size) => 'Ослобађа $size';
  @override
  String get attachmentStayLink => 'Веза ка датотеци није могла да се промени';
  @override
  String get attachmentStayNamed => 'Назив је још у неком тексту';
  @override
  String get attachmentStayChanged => 'Ово више није иста датотека';
  @override
  String get attachmentStayFile => 'Датотека није могла да се премести';
  @override
  String attachmentsUndoLeft(int count) => 'Није могуће вратити: $count';
  @override
  String attachmentsUnread(int count) => 'Није могуће прочитати: $count';

  @override
  String get renameRulesTitle => 'Преименуј по правилима';

  @override
  String get renameRulesHint => 'Правила се примењују одозго надоле.';

  @override
  String get renameRulesRecipe => 'Рецепт';

  @override
  String get renameRulesRecipeDateFirst => 'Датум на почетку';

  @override
  String get renameRulesRecipeNumbered => 'Нумерисано редом';

  @override
  String get renameRulesRecipeAuthorFirst => 'Аутор на почетку';

  @override
  String get renameRulesRecipeNone => 'Без правила';

  @override
  String get renameRulesRecipeSave => 'Сачувај као рецепт';

  @override
  String get renameRulesRecipeDelete => 'Избриши рецепт';

  @override
  String get renameRulesRuleClean => 'Очисти';

  @override
  String get renameRulesRuleDate => 'Датум';

  @override
  String get renameRulesRuleCase => 'Велика слова';

  @override
  String get renameRulesRuleNumber => 'Нумерисање';

  @override
  String get renameRulesCleanUnderscores => 'Доње црте у размаке';

  @override
  String get renameRulesCleanSpaces => 'Сувишни размаци';

  @override
  String get renameRulesCleanCopies => '„(1)” код копија';

  @override
  String get renameRulesCleanAccents => 'Акценти';

  @override
  String get renameRulesDateFormat => 'Напиши га овако';

  @override
  String get renameRulesDateNone => 'Уклони га';

  @override
  String get renameRulesPlace => 'Где';

  @override
  String get renameRulesPlaceStart => 'На почетку';

  @override
  String get renameRulesPlaceEnd => 'На крају';

  @override
  String get renameRulesPlaceStay => 'Где јесте';

  @override
  String get renameRulesCaseSentence => 'Прво слово велико';

  @override
  String get renameRulesCaseTitle => 'Свака Реч Великим';

  @override
  String get renameRulesCaseLower => 'све малим словима';

  @override
  String get renameRulesCaseUpper => 'СВЕ ВЕЛИКИМ СЛОВИМА';

  @override
  String get renameRulesFindBroken => 'Израз није потпун: правило чека.';

  @override
  String get renameRulesTooSlow => 'Израз траје предуго: промените га.';

  @override
  String get renameRulesNumberFrom => 'Почни од';

  @override
  String get renameRulesNumberDigits => 'Цифре';

  @override
  String get renameRulesTwins => 'Ако би две датотеке имале исто име';

  @override
  String get renameRulesTwinsNumber => 'Додај 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Задржи старо име';

  @override
  String get renameRulesTwinNumbered => 'Име заузето: нумерисано';

  @override
  String get renameRulesTwinLeft => 'Име заузето: остаје исто';

  @override
  String renameRulesLinksFollow(int count) => 'Везе које ће пратити: $count';

  @override
  String get renameRulesNothing => 'Ниједно име се не мења';

  @override
  String renameRulesDone(int count) => 'Преименовано: $count';

  @override
  String get renameRulesUndoAll => 'Опозови све';

  @override
  String get renameRulesUndone => 'Имена су опет као пре.';

  @override
  String get renameRulesRules => 'Правила';

  @override
  String get renameRulesExample => 'Према примеру';

  @override
  String get renameRulesExampleHint =>
      'Напишите једно име како га желите: Niman налази правила која га '
      'дају.';

  @override
  String get renameRulesExampleAnother => 'Још један пример';

  @override
  String get renameRulesExampleFound => 'Пронађена правила';

  @override
  String get renameRulesExampleNone =>
      'Ниједно правило не даје ово име: важи само за ову датотеку.';

  @override
  String get renameRulesExampleEdit => 'Уреди правила';

  @override
  String get renameRulesEmpty =>
      'Нема правила: изаберите рецепт или додајте правило.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman сервер';
  @override
  String get srvPreview =>
      'Niman сервер је нов: ради, али се још испробава. Ваше датотеке као и '
      'увек остају на сваком уређају; имајте њихову резервну копију.';
  @override
  String get srvAddress => 'Адреса или веза';
  @override
  String get srvAddressAbout =>
      'Адреса вашег сервера или веза коју сте добили: позивница или веза '
      'направљена на другом вашем уређају.';
  @override
  String get srvContinue => 'Настави';
  @override
  String get srvSetupAbout =>
      'Овај сервер је нов. При покретању је исписао код за подешавање: ко га '
      'унесе, постаје власник сервера.';
  @override
  String get srvSetupCode => 'Код за подешавање';
  @override
  String get srvYourName => 'Ваше име, како га виде други';
  @override
  String get srvRecoverAbout =>
      'Овај сервер се већ користи. Да уђете са овим уређајем, направите везу '
      'на другом свом уређају (Синхронизација, „Ваши уређаји“, „Додај '
      'уређај“) или овде унесите код за опоравак.';
  @override
  String srvInvited(String from, String title) => '$from дели „$title“ са вама';
  @override
  String get srvJoinMerges =>
      'Оно што је у овој библиотеци и оно што је на серверу постаје једно. '
      'Ништа се не брише: где се датотека разликује, бирате ви.';
  @override
  String get srvChooseLibrary => 'Која библиотека';
  @override
  String get srvNewLibrary => 'Ова библиотека, нова на серверу';
  @override
  String srvCopiedLibrary(String path) =>
      'Копија библиотеке каква је била: $path';
  @override
  String get srvRecoveryTitle => 'Код за опоравак';
  @override
  String get srvRecoveryBody =>
      'Ваше белешке су шифроване и сервер не може да их отвори. Ако изгубите '
      'све уређаје, овај код је једини пут назад. Запишите га на папир; ко га '
      'има, може да прочита све.';
  @override
  String get srvRecoveryKept => 'Код је записан';
  @override
  String get srvRecoveryAbout => 'Једини пут назад ако изгубите све уређаје';
  @override
  String get srvRecoveryMissing =>
      'Још није записан: без њега са уређајима губите и оно што је на серверу';
  @override
  String get srvLinkQr => 'Веза као QR код';
  @override
  String get srvRoleOwner => 'Власник';
  @override
  String get srvRoleOwnerAbout => 'Чита, пише и одлучује ко још учествује';
  @override
  String get srvRoleEditor => 'Може да пише';
  @override
  String get srvRoleEditorAbout => 'Чита и мења све';
  @override
  String get srvRoleReader => 'Може да чита';
  @override
  String get srvRoleReaderAbout => 'Чита и не може ништа да промени';
  @override
  String get srvPeople => 'Особе';
  @override
  String srvYou(String name) => '$name (ви)';
  @override
  String get srvThroughLibrary => 'из библиотеке';
  @override
  String get srvInvite => 'Позови некога';
  @override
  String get srvInviteAbout => 'Веза за једну особу, важи три дана';
  @override
  String get srvInviteRole => 'Шта та особа сме?';
  @override
  String srvInviteTitle(String title) => 'Позивница за „$title“';
  @override
  String get srvInviteBody =>
      'Пошаљите ову везу једној особи: ради једном, у року од три дана. '
      'Налепљује се у Niman, Синхронизација, Niman сервер.';
  @override
  String get srvChangeRole => 'Промени шта та особа сме';
  @override
  String srvRemovePersonTitle(String name) => 'Уклонити: $name?';
  @override
  String get srvRemovePersonBody =>
      'Од сада та особа не прима ништа ново. Оно што већ има на својим '
      'уређајима остаје тамо.';
  @override
  String get srvLeave => 'Напусти ову библиотеку';
  @override
  String get srvLeaveAbout =>
      'Више се не синхронизује са овим уређајем. Ваше датотеке овде остају.';
  @override
  String get srvDevices => 'Ваши уређаји';
  @override
  String get srvDevicesAbout => 'Додајте још један или уклоните изгубљени';
  @override
  String get srvThisDevice => 'Овај уређај';
  @override
  String get srvUnnamedDevice => 'Уређај без имена';
  @override
  String srvSeen(String when) => 'Последњи пут овде: $when';
  @override
  String get srvAddDevice => 'Додај уређај';
  @override
  String get srvAddDeviceAbout => 'Веза за други ваш уређај, важи пола сата';
  @override
  String get srvAddDeviceBody =>
      'Отворите Niman на другом уређају, Синхронизација, Niman сервер, и '
      'налепите ову везу или усмерите камеру на њу. Даје приступ свему што '
      'имате на серверу: не шаљите је никоме.';
  @override
  String get srvRemoveDevice => 'Уклони овај уређај';
  @override
  String get srvRemoveDeviceBody =>
      'Више не може да се синхронизује, а ваши кључеви се мењају. Добијате '
      'нов код за опоравак: стари престаје да важи.';
  @override
  String get srvConnected => 'Повезано';
  @override
  String get srvNotConnected => 'Није повезано';
  @override
  String get srvSharedFolder => 'Дељена фасцикла';
  @override
  String get srvSharedNote => 'Дељена белешка';
  @override
  String get srvShareAction => 'Подели…';
  @override
  String get srvShare => 'Подели';
  @override
  String srvShareTitle(String name) => 'Поделити „$name“?';
  @override
  String get srvShareFolderBody =>
      'Остаје где јесте у вашој библиотеци, са свиме што садржи. Затим '
      'позивате особе, сваку да чита или да пише.';
  @override
  String get srvShareNoteBody =>
      'Остаје где јесте у вашој библиотеци, а слике које приказује иду с њом. '
      'Затим позивате особе, сваку да чита или да пише.';
  @override
  String get srvUnshare => 'Престани да делиш';
  @override
  String get srvUnshareAbout =>
      'Сви остали губе приступ; оно што већ имају на својим уређајима остаје '
      'тамо. У вашој библиотеци се ништа не мења.';
  @override
  String get srvPage => 'Страница сервера';
  @override
  String get srvPageAbout =>
      'Стање, статистика и подешавања сервера, у прегледачу';
  @override
  String get srvLiveTitle => 'Заједничко писање уживо';
  @override
  String get srvLiveAbout =>
      'Кад је белешка отворена на два места, свако види слова и курсор оног '
      'другог';
  @override
  String srvLiveWith(String names) => 'Сада овде: $names';
  @override
  String get srvReadOnly => 'Ову белешку можете да читате, али не и да мењате';
  @override
  String get srvPlainTitle => 'Читљива копија на серверу';
  @override
  String get srvPlainAbout =>
      'Сервер уписује датотеке и у фасциклу, за отварање и резервне копије. '
      'Ко води сервер, може да их чита.';
  @override
  String get srvPlainOff =>
      'Фасцикла се брише са сервера, а библиотека добија нов кључ.';
  @override
  String get srvVersions => 'На серверу';
  @override
  String get srvVersionsAbout => 'Верзије са свих уређаја';
  @override
  String get srvDeleted => 'Избрисано на серверу';
  @override
  String get srvDeletedAbout =>
      'Датотеке избрисане са било ког уређаја, које можете да вратите';
  @override
  String srvRestored(String path) => 'Враћено: $path';
  @override
  String get srvEraseBody =>
      'Датотека и све њене верзије бришу се са сервера и нико не може да их '
      'врати.';
  @override
  String get srvNothing => 'Овде нема ничега';
  @override
  String get srvErrorOffline => 'Сервер не одговара.';
  @override
  String get srvErrorNoAccount =>
      'Сервер не познаје овај уређај или га више не познаје.';
  @override
  String get srvErrorLinkGone =>
      'Ова веза је већ искоришћена или је престара. Затражите другу.';
  @override
  String get srvErrorWrongCode => 'Овај код не важи или више не важи.';
  @override
  String get srvErrorWrongRecovery => 'Ово није код за опоравак овог сервера.';
  @override
  String get srvErrorAlreadySetUp => 'Овај сервер већ има власника.';
  @override
  String get srvErrorAlreadyIn => 'Већ сте унутра.';
  @override
  String get srvErrorLastOwner =>
      'Мора постојати бар један власник. Прво неког другог учините власником.';
  @override
  String get srvErrorCreating =>
      'На овом серверу само власник може да додаје библиотеке. Затражите '
      'позивницу.';
  @override
  String get srvErrorFull => 'Библиотека више нема места на серверу.';
  @override
  String get srvErrorSharedAlready =>
      'Нешто у њој се већ дели. Прво престаните то да делите.';
  @override
  String get srvErrorRights => 'То овде не смете.';
  @override
  String get srvErrorVersion =>
      'Верзије апликације и сервера су превише удаљене. Ажурирајте старију.';
  @override
  String get srvErrorNotAServer => 'На овој адреси нема Niman сервера.';
  @override
  String srvErrorOther(String why) => 'Није успело: $why';
  @override
  String get sealTitle => 'Шифровање на овом уређају';
  @override
  String get sealAbout =>
      'Датотеке ове библиотеке шифроване су на овом уређају и отвара их само '
      'Niman, лозинком.';
  @override
  String get sealAboutOthers =>
      'Други програми овде више не могу да их отворе, а имена датотека и '
      'фасцикли и даље могу да се прочитају. Ваши други уређаји и сервер се '
      'не мењају.';
  @override
  String get sealAboutForget =>
      'Без лозинке нико више не може да отвори ове датотеке. Запишите је.';
  @override
  String get sealAboutLess =>
      'Виџети не приказују ништа из ове библиотеке, а подсетници не говоре на '
      'шта се односе.';
  @override
  String get sealAgain => 'Лозинка још једном';
  @override
  String get sealDiffer => 'Лозинке нису исте.';
  @override
  String get sealShort => 'Употребите бар 8 знакова.';
  @override
  String get sealWrong => 'То није права лозинка.';
  @override
  String get sealKeep => 'Отвори без питања на овом уређају';
  @override
  String get sealKeepAbout =>
      'Кључ чува систем. Ко може да користи овај уређај, може да отвори '
      'библиотеку.';
  @override
  String get sealStart => 'Шифруј библиотеку';
  @override
  String get sealWorking => 'Шифровање датотека';
  @override
  String get sealOpening => 'Уклањање шифровања';
  @override
  String get sealWait =>
      'Оставите Niman отворен. Ако се прекине, ништа се не губи: наставља се '
      'при следећем отварању библиотеке.';
  @override
  String sealProgress(String done, String all) => '$done од $all датотека';
  @override
  String get sealDone => 'Библиотека је шифрована.';
  @override
  String get sealUndone => 'Библиотека више није шифрована.';
  @override
  String sealLeft(String files) =>
      'Ове датотеке нису могле да се промене и остале су какве су биле: $files';
  @override
  String sealAsk(String name) => '„$name“ је шифрована';
  @override
  String get sealOthers => 'Друге библиотеке';
  @override
  String get sealLock => 'Закључај сада';
  @override
  String get sealLockAbout => 'Затвара библиотеку и следећи пут тражи лозинку';
  @override
  String get sealChange => 'Промени лозинку';
  @override
  String get sealNew => 'Нова лозинка';
  @override
  String get sealChanged => 'Лозинка је промењена.';
  @override
  String get sealStop => 'Уклони шифровање';
  @override
  String get sealStopAbout =>
      'Ко може да користи овај уређај, поново ће моћи да чита датотеке.';
  @override
  String get sealReminder => 'Подсетник';
  @override
  String get sealReminderAbout => 'Отворите Niman да га прочитате.';
  @override
  String get sealCopied =>
      'Ово је читљива копија: оно што у њој промените не враћа се у '
      'библиотеку.';
  @override
  String srvOutside(String files) =>
      'Њене белешке приказују датотеке које нису у њој: $files. Они са којима '
      'је делите не би их видели.';
  @override
  String get srvBringIn => 'Премести их у њу и подели';
  @override
  String get srvShareWithout => 'Подели без њих';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ је дељена: сви у њој видеће оно што тамо преместите.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ је дељена: оно што из ње извадите нестаје код оних са којима '
      'је делите.';
  // End of the sync server.
}
