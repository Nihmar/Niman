// The Macedonian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class MacedonianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'јануари',
    'февруари',
    'март',
    'април',
    'мај',
    'јуни',
    'јули',
    'август',
    'септември',
    'октомври',
    'ноември',
    'декември',
  ];
  @override
  List<String> get monthNamesShort => const [
    'јан',
    'фев',
    'мар',
    'апр',
    'мај',
    'јун',
    'јул',
    'авг',
    'сеп',
    'окт',
    'ное',
    'дек',
  ];
  @override
  List<String> get weekdayNames => const [
    'понеделник',
    'вторник',
    'среда',
    'четврток',
    'петок',
    'сабота',
    'недела',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'пон',
    'вто',
    'сре',
    'чет',
    'пет',
    'саб',
    'нед',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Корпа';
  @override
  String get trashOpenTitle => 'Отвори ја корпата';
  @override
  String get trashUseTitle => 'Користи ја корпата';
  @override
  String get trashSubtitle => 'Ако е исклучено, бришењето е трајно';
  @override
  String get trashAutoEmptyTitle => 'Автоматско празнење на корпата';
  @override
  String get trashAutoEmptySubtitle =>
      'Постарите бришења исчезнуваат засекогаш при отворање на библиотеката';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Никогаш'
      : days == 1
      ? '1 ден'
      : '$days дена';
  @override
  String get debugLogsTitle => 'Дневници за откланување грешки';
  @override
  String get debugLogsSubtitle =>
      'Записува настани на апликацијата во мемориски буфер';
  @override
  String get lineNumbersTitle => 'Броеви на редови';
  @override
  String get lineNumbersSubtitle =>
      'Го прикажува столбчето со броеви на редови во уредникот';
  @override
  String get readableLineLengthTitle => 'Читлива должина на ред';
  @override
  String get readableLineLengthSubtitle =>
      'Текстот на белешката да стои во центрирана колона наместо низ целата '
      'ширина на прозорецот';
  @override
  String get noteColumnWidthTitle => 'Ширина на колоната';
  @override
  String get noteColumnWidthSubtitle =>
      'Колку е широка колоната на белешката; 100% е стандардната';
  @override
  String get keyboardOnOpenTitle => 'Тастатура при отворање';
  @override
  String get keyboardOnOpenSubtitle =>
      'Ја прикажува тастатурата штом ќе се отвори белешка. Ако е исклучено, '
      'при првиот допир.';
  @override
  String get editorKindSource => 'Markdown извор';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Текстот со неговите знаци, како # и **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Форматиран текст, се уредува директно';
  @override
  String get editorKindLastOn => 'Барем еден уредувач мора да остане вклучен';
  @override
  String get settingsFolderToCreate => 'за создавање';
  @override
  String get settingsFolderOnUse =>
      'Папка што недостасува се создава кога првпат ќе затреба.';
  @override
  String get settingsFolderIsFile => 'Постои датотека со ова име';
  @override
  String get settingsFolderUnreadable => 'Не може да се прочита';
  @override
  String get settingsSearchHint => 'Пребарај поставки';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 пронајдена поставка' : '$count пронајдени поставки';
  @override
  String get settingsSearchNothing =>
      'Ниедна поставка нема такво име. Пробајте со пократок збор или отворете:';
  @override
  String get settingsSearchFeaturesHint => 'Сѐ што може да се вклучи';
  @override
  String get settingsWordsThemes =>
      'темно, светло, темна тема, ноќен режим, ноќ, бои';
  @override
  String get settingsWordsTextSize =>
      'голем текст, мал текст, зум, зголемување, поголеми букви';
  @override
  String get settingsWordsSpelling =>
      'правопис, печатни грешки, грешки, црвена линија';
  @override
  String get settingsWordsSync =>
      'резервна копија, облак, лозинка, сметка, други уреди';
  @override
  String get settingsWordsShortcuts =>
      'копчиња, комбинации од копчиња, тастатура';
  @override
  String get settingsWordsFolders =>
      'патека, локација, каде се чуваат датотеките';
  @override
  String get settingsWordsClock => 'часовник, саат';
  @override
  String get settingsWordsTray => 'спушти, заднина, икона, копче за затворање';
  @override
  String get settingsWordsFeatures =>
      'готов збир, вклучи, исклучи, скриј, поедностави';
  @override
  String get settingsWordsAbout =>
      'за апликацијата, верзија, информации, помош, пријави проблем';
  @override
  String get settingsWordsProperties => 'метаподатоци, заглавие, полиња';
  @override
  String get settingsWordsOcr => 'скенирање, фотографија, текст од слики';
  @override
  String get settingsWordsTranscription =>
      'глас, диктирање, говор во текст, снимка';
  @override
  String get settingsWordsTrash =>
      'врати, избришани белешки, стари верзии, обнови';
  @override
  String get settingsWordsReminders => 'известувања, предупредувања, аларм';
  @override
  String get settingsWordsNavigation =>
      'долна лента, јазичиња, мени, почетна страница';
  @override
  String get settingsWordsStudy =>
      'картички, повторување со растојание, шпилови, повторување';
  @override
  String get settingsWordsIndex =>
      'поправи, белешки што недостасуваат, пребарувањето не наоѓа';
  @override
  String get settingsWordsDictionaries =>
      'значење, дефиниција, побарај збор, речник';
  @override
  String get settingsToggleOn => 'Вклучено';
  @override
  String get settingsToggleOff => 'Исклучено';
  @override
  String settingTurnOnFirst(String setting) => 'Прво вклучете „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Префрли на WYSIWYG уредник';
  @override
  String get switchToSourceTooltip => 'Префрли на Markdown изворот';
  @override
  String get switchToSourceLabel => 'Извор';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Изглед и читање';
  @override
  String get settingsSectionEditor => 'Уредник';
  @override
  String get settingsEditorLook => 'Изглед на уредникот';
  @override
  String get settingsEditorTidy => 'Средување на Markdown';
  @override
  String get settingsSectionReminders => 'Подсетници';
  @override
  String get keyboardShortcutsTitle => 'Тастатурски прецици';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Библиотека $name';
  @override
  String get settingsGroupLibraryHint => 'важи само за оваа библиотека';
  @override
  String get settingsGroupAppHint => 'важи за сите библиотеки';
  @override
  String get settingsAreaGeneral => 'Општо';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Јазик, лента со известувања, ажурирања' : 'Јазик, ажурирања';
  @override
  String get settingsAreaHelp => 'Помош и инфо';
  @override
  String get settingsHelpHint =>
      'Команди, потсетник за Markdown, дневник на промени, дијагностика';
  @override
  String get settingsAppearanceHint => 'Текст, книги, стрипови';
  @override
  String get settingsSectionDiagnostics => 'Дијагностика';
  @override
  String get settingsAreaJournal => 'Дневник и календар';
  @override
  String get settingsJournalHint => 'Записи, настани, потсетници';
  @override
  String get settingsAreaIndex => 'Индекс и пребарување';
  @override
  String get settingsIndexHint => 'PDF и книги, поправка на индексот';
  @override
  String get settingsSectionSearchMisses =>
      'Ако пребарувањето не најде белешка';
  @override
  String get reindexSubtitle =>
      'Повторно ги чита белешките од дискот. Прво пробајте го ова.';
  @override
  String get rebuildIndexSubtitle =>
      'Почнува од нула. Белешките не се допираат.';
  @override
  String get settingsAreaTransfer => 'Увоз, претворање, извоз';
  @override
  String get settingsSectionImport => 'Увоз';
  @override
  String get settingsSectionConvert => 'Претворање';
  @override
  String get settingsSectionCalendars => 'Календари';
  @override
  String get settingsScopeDevice => 'само на овој уред';
  @override
  String get settingsScopeLibrary => 'за оваа библиотека, на сите уреди';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Папки и патеши';
  @override
  String get settingsAreaTrashHistory => 'Корпа и хронологија';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Потребна е поврзана физичка тастатура';
  @override
  String get settingsSectionUpdates => 'Ажурирања';
  @override
  String get autoUpdateTitle => 'Автоматски ажурирања';
  @override
  String get autoUpdateSubtitle =>
      'Проверува GitHub Releases при стартување и на секои 6 часа';
  @override
  String get checkForUpdatesTitle => 'Провери за ажурирања';
  @override
  String updateAvailableMessage(Object version) => 'Достапен е Niman $version';
  @override
  String get updateUpToDate => 'Niman е ажуриран';
  @override
  String get updateNoneFound => 'Сè уште не е најдена нова верзија';
  @override
  String get updateCheckFailed => 'Проверката за ажурирања не успеа';
  @override
  String get updateInstallerStarted => 'Инсталерот е стартуван';
  @override
  String updateDownloading(Object percent) => 'Преземање… $percent%';
  @override
  String get updateLater => 'Подоцна';
  @override
  String get updateInstallPermissionTitle =>
      'Дозволете инсталирање на ажурирањето';
  @override
  String get updateInstallPermissionBody =>
      'Android прашува еднаш пред Niman да може да ги инсталира своите '
      'ажурирања. Вклучете „Дозволи од овој извор“ за Niman и вратете се: '
      'инсталирањето продолжува.';
  @override
  String get updateOpenSettings => 'Отвори поставки';
  @override
  String get updateInstallerFailed => 'Инсталаторот не се отвори';
  @override
  String get updateInstallPermissionMissing =>
      'Ажурирањето не може да се инсталира додека Niman нема дозвола '
      'да инсталира апликации. Преземената датотека е зачувана: '
      '„Преземи“ ја инсталира без повторно преземање.';
  @override
  String get updateReleasePage => 'Страница на изданието';
  @override
  String get updateTestingBuild =>
      'Тестните верзии не се ажурираат сами: следната инсталирајте ја рачно.';
  @override
  String get updateFromAppStore => 'App Store го ажурира Niman.';
  @override
  String get updateFromReleasePage =>
      'На компјутер Niman не се ажурира сам: преземете ја новата верзија '
      'од GitHub и инсталирајте ја како и оваа.';
  @override
  String get settingsSpellCheckTitle => 'Проверка на правопис';
  @override
  String get settingsSpellCheckSubtitle =>
      'Подвлекува погрешно напишани зборови додека пишете.';
  @override
  String get spellCheckDictionaryTitle => 'Речник';
  @override
  String get spellCheckDictionarySystem => 'Системот по подразбирање';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Одбери речници';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Одберете го секој јазик на кој е напишана оваа библиотека. Зборот '
      'минува кога еден од избраните речници го препознава; без избрани, '
      'го одлучува системот.';
  @override
  String get spellCheckNoDictionaries =>
      'Нема пронајдени речници на овој систем.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Проверка на правопис';
  @override
  String get spellCheckTitle => 'Правопис';
  @override
  String get spellCheckEmpty => 'Нема грешки во правописот.';
  @override
  String get spellLanguageLabel => 'Јазик на белешката';
  @override
  String get spellLanguageAuto => 'Јазици на библиотеката';
  @override
  String get spellLanguageMissing =>
      'Нема речник за овој јазик: белешката не се проверува.';
  @override
  String get spellCheckUnavailable =>
      'hunspell не е инсталиран на овој систем.';
  @override
  String get spellCheckNoSuggestions => 'Нема предлози';
  @override
  String spellCheckCount(int count) => '$count за преглед';
  @override
  String spellCheckLine(int line) => 'ред $line';
  @override
  String get addWordToDictionary => 'Додади во речник';
  @override
  String get spellCheckIgnore => 'Игнорирај';

  @override
  String indentWidthValue(int spaces) => '$spaces празнини';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Јасноста';
  @override
  String get themeBrightnessSubtitle =>
      'Светло, темно или онака како што е поставен уредникот';
  @override
  String get themeBrightnessSystem => 'Систем';
  @override
  String get themeBrightnessDay => 'Светло';
  @override
  String get themeBrightnessNight => 'Темно';
  @override
  String get themeTitle => 'Тема';
  @override
  String get themePaletteSystem => 'Систем';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Теми';
  @override
  String get themesInUse => 'Се користи';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Нова тема';
  @override
  String get themeNewName => 'Име';
  @override
  String get themeNewStartFrom => 'Почеток од';
  @override
  String get themeNewRandom => 'Случајни бои';
  @override
  String get themeNameTaken => 'Веќе постои тема со тоа име';
  @override
  String themeDeleteBody(String name) =>
      'Да се избрише „$name“? Неговите бои исчезнуваат засекогаш.';
  @override
  String get themeDuplicate => 'Дуплирај';
  @override
  String get themeMenuTooltip => 'Дејства за тема';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Уреди';
  @override
  String get themeEditorTitle => 'Уреди тема';
  @override
  String get themeEditorChrome => 'Интерфејс';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Листи со задачи (todo.txt)';
  @override
  String get themeEditorCalendar => 'Календар';
  @override
  String get calendarNewEvent => 'Нов настан';
  @override
  String get calendarAdd => 'Додај';
  @override
  String get calendarEndOptional => 'Крај (изборно)';
  @override
  String get calendarRemindMe => 'Потсети ме';
  @override
  String calendarRemindBefore(int minutes) => '$minutes мин. претходно';
  @override
  String get calendarLinePreview => 'Редот, како што ќе биде запишан';
  @override
  String get calendarAddEvent => 'Додај настан';
  @override
  String get calendarOpenInFile => 'Отвори во calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Потсетник во $time';
  @override
  String get calendarEndsNever => 'Никогаш не завршува';
  @override
  String calendarEndsOn(String date) => 'Завршува на $date';
  @override
  String get calendarSkipAction => 'Прескокни';
  @override
  String get calendarScopeEditTitle => 'Уреди настан што се повторува';
  @override
  String get calendarScopeDeleteTitle => 'Избриши настан што се повторува';
  @override
  String get calendarScopeThis => 'Овој настан';
  @override
  String get calendarScopeFollowing => 'Овој и следните настани';
  @override
  String get calendarScopeAll => 'Сите настани';
  @override
  String get calendarEventDay => 'Ден';
  @override
  String get journalCalendarTitle => 'Календар';
  @override
  String get journalCalendarNewTabTitle => 'Отворај ги записите во нов јазичок';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Запис отворен од календарот добива свој јазичок наместо да го '
      'заземе местото на отворената белешка. На телефон сите белешки и '
      'онака остануваат отворени.';
  @override
  String get journalEventTimesTitle => 'Времиња на настани';
  @override
  String get journalEventTimesSubtitle =>
      'Како што е запишано во датотеката или како часовник во вашата зона';
  @override
  String get journalEventTimesWritten => 'Како што е запишано';
  @override
  String get journalEventTimesClock => 'Часовник';
  @override
  String get themeEditorRolesHint =>
      'Секоја боја е именувана како во извезената датотека';
  @override
  String get themeEditorDiscardTitle => 'Отфрли ги промените';
  @override
  String get themeEditorDiscardBody => 'Боите што ги сменивте не се зачувуваат';
  @override
  String get themeEditorDiscard => 'Отфрли';
  @override
  String get themeEditorBadColor => 'Користи #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Извези';
  @override
  String themeExportDone(String where) => 'Темата е извезена во $where';
  @override
  String themeFileFailed(String error) =>
      'Темата не можеше да се пренесе: $error';
  @override
  String get themeImport => 'Увези';
  @override
  String get themeImportInvalid => 'Оваа датотека не е тема на Niman';
  @override
  String themeImportVersion(int version) =>
      'Оваа тема е од понова верзија на Niman (верзија $version)';
  @override
  String themeImportBadRole(String role) =>
      'Датотеката не дава боја за „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Големина на текст на интерфејсот';
  @override
  String get uiTextScaleSubtitle =>
      'Дрвото, картичките и дијалозите; над системската поставка';
  @override
  String get noteTextScaleTitle => 'Големина на текст на белешката';
  @override
  String get noteTextScaleSubtitle =>
      'Уредникот и прегледот, кои секогаш се усогласени';
  @override
  String get sourceFontTitle => 'Фонт на уредувачот на изворниот текст';
  @override
  String get sourceFontSubtitle =>
      'Фонтот со кој е сложена панелата со изворниот текст; прегледот ја '
      'задржува онаа на белешката';
  @override
  String get sourceFontMonospace => 'Еднаква ширина';
  @override
  String get sourceFontSansSerif => 'Без серифи';
  @override
  String get sourceFontSerif => 'Со серифи';
  @override
  String get epubLookTitle => 'Изглед на книгите';
  @override
  String get epubLookSubtitle =>
      'Тема, фонт и големина на текстот на EPUB книгите, одвоено од белешките';
  @override
  String get epubSameAsApp => 'Како апликацијата';
  @override
  String get epubFontTitle => 'Фонт';
  @override
  String get epubFontSerif => 'Серифен';
  @override
  String get epubFontSans => 'Без серифи';
  @override
  String get epubFontMono => 'Моноспејс';
  @override
  String get epubTextSizeTitle => 'Големина на текстот';
  @override
  String get epubScopeThis => 'Оваа книга';
  @override
  String get epubScopeAll => 'Сите книги';
  @override
  String get epubScopeThisHint => 'Промените тука важат само за оваа книга';
  @override
  String get epubScopeAllHint => 'За книгите без свои избори';
  @override
  String get epubUseSharedLook => 'Користи ги вредностите на сите книги';
  @override
  String get epubThemeForAll => 'Ова јазиче важи за сите книги';
  @override
  String get epubTwoPagesTitle => 'Две страници на широк екран';
  @override
  String get epubHyphenateTitle => 'Делење зборови';
  @override
  String get epubHyphenateMissing => 'Нема за јазикот на оваа книга';
  @override
  String get epubIndentTitle => 'Вовлекување на првиот ред';
  @override
  String get epubWeightTitle => 'Дебелина на текстот';
  @override
  String get epubWeightOnlyLiterata => 'Само со Literata';
  @override
  String get epubTabText => 'Текст';
  @override
  String get epubTabParagraphs => 'Пасуси';
  @override
  String get epubTabPage => 'Страница';
  @override
  String get epubLetterSpacingTitle => 'Растојание меѓу буквите';
  @override
  String get epubWordSpacingTitle => 'Растојание меѓу зборовите';
  @override
  String get epubLineSpacingTitle => 'Проред';
  @override
  String get epubParagraphSpacingTitle => 'Растојание меѓу пасусите';
  @override
  String get epubMarginTitle => 'Маргини';
  @override
  String get epubColumnAsNotes => 'Како белешките';
  @override
  String get epubJustifyTitle => 'Двострано порамнување';
  @override
  String get epubSpacingNone => 'Нема';
  @override
  String get epubResetTab => 'Врати го ова јазиче';
  @override
  String get epubColumnFull => 'Текстот веќе го исполнува екранот';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % од книгата · поглавје $chapter од $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Поглавје ≈ $chapter · Книга ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes мин' : '$hours ч $minutes мин';
  @override
  String get epubProgressShowBook => 'Прикажи го напредокот во книгата';
  @override
  String get epubProgressShowTime => 'Прикажи го преостанатото време';
  @override
  String get epubProgressShowChapter => 'Прикажи го напредокот во поглавјето';
  @override
  String get epubMoreTooltip => 'Повеќе за оваа книга';

  @override
  String get epubEditAction => 'Уреди текст';

  @override
  String get epubEditFromHere => 'Уреди од овде';

  @override
  String get epubEditPreviousChapter => 'Претходно поглавје';

  @override
  String get epubEditNextChapter => 'Следно поглавје';

  @override
  String get epubEditChecking =>
      'Се проверува дали оваа книга може да се уредува…';

  @override
  String get epubEditNeedsLibrary =>
      'Додајте ја книгата во библиотеката за да ја уредувате.';

  @override
  String get epubEditProtected =>
      'Оваа книга е заштитена (DRM): не може да се уредува.';

  @override
  String get epubEditSigned =>
      'Оваа книга е потпишана од издавачот: промена би го нарушила потписот.';

  @override
  String get epubEditUnsupportedZip =>
      'Датотеката на оваа книга е изградена на начин што не може безбедно да '
      'се препише.';

  @override
  String get epubEditNotABook => 'Оваа датотека не е EPUB книга.';

  @override
  String get epubEditUnreadable =>
      'Оваа книга не можеше да се прочита за проверка.';

  @override
  String epubEditLocked(String reason) => 'Само за читање: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Ова поглавје не може да се уредува: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Нема промени'
      : count % 10 == 1 && count % 100 != 11
      ? 'Изменет: $count пасус'
      : 'Изменети: $count пасуса';

  @override
  String get epubEditDraftKept => 'Нацртот е зачуван на овој уред';

  @override
  String epubEditStrip(int count) => count % 10 == 1 && count % 100 != 11
      ? 'За зачувување: $count пасус'
      : 'За зачувување: $count пасуса';

  @override
  String get epubEditStripMerged =>
      'Книгата се промени откако ги напишавте овие промени. Тие повторно се '
      'применија таму каде што текстот е ист.';

  @override
  String get epubEditContinue => 'Продолжи со уредување';

  @override
  String get epubEditDiscard => 'Отфрли';

  @override
  String get epubEditDiscardTitle => 'Да се отфрлат ли промените?';

  @override
  String get epubEditDiscardBody =>
      'Незачуваните промени во оваа книга ќе бидат изгубени. Ова не може да '
      'се врати.';

  @override
  String epubEditUnplacedBanner(int count) =>
      'Пасуси што не можеа да се сместат во променетата книга: $count';

  @override
  String get epubEditShow => 'Прикажи';

  @override
  String get epubEditUnplacedTitle => 'Пасуси што не можеа да се сместат';

  @override
  String get epubEditUnplacedBody =>
      'Книгата се промени откако ги напишавте. Се чуваат овде додека не ги '
      'ставите на вистинското место или не ги отфрлите.';

  @override
  String get epubEditCopy => 'Копирај';

  @override
  String get epubEditDismiss => 'Одбаци';

  @override
  String get epubEditBookChanged =>
      'Книгата се промени на дискот откако беше отворена. Повторно се чита.';

  @override
  String get epubEditLoadFailed =>
      'Ова поглавје не можеше да се отвори за уредување.';

  @override
  String epubEditEditorLabel(String chapter) => 'Се уредува: $chapter';

  @override
  String get epubEditLineBreak => 'Прекин на ред во пасусот';

  @override
  String get epubEditNewParagraph => 'Нов пасус';

  @override
  String get epubEditLeaveTitle => 'Да излезете со незачувани промени?';

  @override
  String get epubEditLeaveBody =>
      'Вашите промени сè уште не се зачувани во книгата. Задржете ги како '
      'нацрт на овој уред за да продолжите подоцна или отфрлете ги: тоа не '
      'може да се врати.';

  @override
  String get epubEditLeaveKeep => 'Задржи го нацртот и излези';

  @override
  String get epubEditPreviousChange => 'Претходна промена';

  @override
  String get epubEditNextChange => 'Следна промена';

  @override
  String get epubEditNoChangeToShow =>
      'Во текстот нема што да се покаже: преостанатите промени се параграфи '
      'што сте ги отстраниле.';

  @override
  String get epubEditReadTooltip =>
      'Назад кон читањето. Вашите промени остануваат како нацрт на овој уред.';

  @override
  String get epubEditSaveTooltip =>
      'Прегледајте ги промените, па зачувајте ги во книгата';

  @override
  String get epubEditCancelTooltip =>
      'Излези од уредникот. Ако има промени, вие одлучувате што ќе се случи со '
      'нив.';

  @override
  String get epubReplaceTitle => 'Замени во книгата';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Резултати: $hits · поглавја: $chapters';

  @override
  String epubReplaceChosen(int count) => 'избрани: $count';

  @override
  String get epubReplaceChooseAll => 'Избери ги сите резултати';

  @override
  String get epubReplaceScope =>
      'Се пребаруваат наслови, пасуси, ставки од листи, цитати и фусноти; '
      'табели и код не.';

  @override
  String epubReplaceButton(int count) => 'Замени ги избраните ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ станува „$after“';

  @override
  String epubReplaceDone(int count) => 'Заменети: $count.';

  @override
  String epubReplaceLeft(int count) => 'Незаменети: $count';

  @override
  String get epubReplaceWhyLocked => 'во текст што не може да се уредува';

  @override
  String get epubReplaceWhyChanged => 'текстот во меѓувреме се промени';

  @override
  String get epubReplaceWhyEmpties => 'од пасусот не би останало ништо';

  @override
  String get epubReplaceWhyLink => 'врска би останала без текст';

  @override
  String get epubReplaceWhyUnwritable =>
      'зборовите не можат да се запишат таму';

  @override
  String get epubReplaceWhyUnopened => 'поглавјето не можеше да се отвори';

  @override
  String get epubLockBytes =>
      'неговиот текст не може да се запише назад бајт по бајт';

  @override
  String get epubLockNotXml => 'поглавјето не е правилно формирано';

  @override
  String get epubLockNoBody => 'поглавјето нема тело';

  @override
  String get epubLockNotTraced =>
      'неговото место во книгата не можеше да се најде';

  @override
  String get epubLockSeveralElements =>
      'се состои од неколку елементи на книгата';

  @override
  String get epubLockMergedCells => 'табела со споени ќелии';

  @override
  String get epubLockNestedTable => 'табела во табела';

  @override
  String get epubLockUnevenRows =>
      'табела чии редови имаат различен број ќелии';

  @override
  String get epubLockSvg => 'векторски цртеж';

  @override
  String get epubLockFormula => 'формула';

  @override
  String get epubLockForeign =>
      'содржи елемент што текстот не може да го задржи';

  @override
  String get epubLockMissingPicture => 'слика што книгата ја нема';

  @override
  String get epubLockCode => 'код';

  @override
  String get epubLockTerm => 'поим од листа на дефиниции';

  @override
  String get epubLockCallout => 'истакнато поле или дијаграм';

  @override
  String get epubLockTextAfterList => 'зборови по вгнездена листа';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML блок';

  @override
  String get epubLockLinkDefinition => 'дефиниција на врска';

  @override
  String get epubLockColumns => 'колони';

  @override
  String get epubLockAppBlock => 'блок што книгата не може да го содржи';

  @override
  String get epubLockContents => 'содржината на книгата';

  @override
  String epubFailNotStorable(String what) =>
      'Книгата не може да го зачува ова: $what.';

  @override
  String get epubFailNoteAdded =>
      'Не може да се додаде фуснота: фуснотите на поглавјето се на книгата.';

  @override
  String get epubFailNoteStillCited =>
      'Текстот на фуснотата беше отстранет додека поглавјето сè уште ја '
      'наведува.';

  @override
  String get epubFailDanglingNote => 'Има упатување кон фуснота што не постои.';

  @override
  String get epubFailTableColumns =>
      'Колоните на табелата не можат да се додаваат ниту да се отстрануваат.';

  @override
  String get epubFailTableAlignment =>
      'На колоните на табелата не може да им се зададе порамнување.';

  @override
  String get epubFailTaskBox =>
      'На ставка од листа не може да се додаде ниту да се отстрани поле за '
      'избор.';

  @override
  String get epubFailKindChange =>
      'Блокот не може да се претвори во блок од овој вид.';

  @override
  String get epubFailNoPlace => 'Во поглавјето нема место за овој блок.';

  @override
  String get epubFailFormatting =>
      'Форматирањето на овој пасус не може да се промени.';

  @override
  String get epubFailRunsMerge =>
      'Ако се отстрани, текстот од двете страни би се спојил во еден пасус.';

  @override
  String get epubFailItemShape =>
      'Ставка од листа или фуснота може да содржи само еден блок.';

  @override
  String get epubFailEmptyChapter => 'Поглавјето би останало без текст.';

  @override
  String get epubFailUnreadable =>
      'Блок од книгата не можеше безбедно да се прочита.';

  @override
  String get epubFailMismatch =>
      'Поглавјето не би се прочитало назад онака како што е напишано.';

  @override
  String get epubFailMalformed => 'Поглавјето не би било правилно формирано.';

  @override
  String get epubEditElsewhere => 'Оваа книга се уредува на друго место.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Во „$book“ изменет: $count пасус'
      : 'Во „$book“ изменети: $count пасуса';

  @override
  String get epubReviewWorking => 'Се читаат вашите промени…';

  @override
  String get epubReviewKindChanged => 'Променето';

  @override
  String get epubReviewKindReformatted => 'Променето форматирање';

  @override
  String get epubReviewKindAdded => 'Додадено';

  @override
  String get epubReviewKindRemoved => 'Отстрането';

  @override
  String get epubReviewKindMoved => 'Преместено';

  @override
  String get epubReviewBefore => 'Пред';

  @override
  String get epubReviewAfter => 'Потоа';

  @override
  String get epubReviewUndo => 'Поништи ја оваа промена';

  @override
  String epubReviewHintFollow(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Се ажурира $count ознака во вашите белешки'
      : 'Се ажурираат $count ознаки во вашите белешки';

  @override
  String epubReviewHintLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count ознака останува во својата белешка, а во книгата нема повеќе '
            'место за неа'
      : '$count ознаки остануваат во своите белешки, а во книгата нема повеќе '
            'место за нив';

  @override
  String epubReviewHighlights(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count истакнат дел го следи текстот'
      : '$count истакнати дела го следат текстот';

  @override
  String epubReviewAnnotations(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count анотација го следи текстот'
      : '$count анотации го следат текстот';

  @override
  String epubReviewBookmarks(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count обележувач го следи текстот'
      : '$count обележувачи го следат текстот';

  @override
  String epubReviewLinks(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Се ажурира $count врска кон оваа книга'
      : 'Се ажурираат $count врски кон оваа книга';

  @override
  String epubReviewLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count пасус повеќе нема место во книгата. Неговото истакнување '
            'останува во белешката.'
      : '$count пасуса повеќе немаат место во книгата. Нивните истакнувања '
            'остануваат во белешките.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count цитат што го изменивте во белешките се остава таков каков што '
            'е.'
      : '$count цитати што ги изменивте во белешките се оставаат такви какви '
            'што се.';

  @override
  String epubReviewUnread(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count белешка не можеше да се прочита. Ќе се обиде повторно при '
            'зачувување.'
      : '$count белешки не можеа да се прочитаат. Ќе се обидат повторно при '
            'зачувување.';

  @override
  String get epubReviewTrash =>
      'Книгата каква што беше оди во корпата, од каде можете да ја вратите.';

  @override
  String epubReviewSyncSize(String size) =>
      'Синхронизацијата повторно ќе ја испрати целата датотека ($size).';

  @override
  String get epubReviewNoTrash =>
      'Корпата е исклучена: нема пат назад до книгата каква што беше.';

  @override
  String get epubReviewNoTrashConfirm => 'Зачувај без пат назад';

  @override
  String get epubReviewCannot => 'Овој пасус не може да се запише';

  @override
  String get epubReviewGoTo => 'Оди на пасусот';

  @override
  String get epubReviewSave => 'Зачувај во книгата';

  @override
  String get epubReviewDiscardAll => 'Отфрли сè';

  @override
  String get epubReviewKeepWriting => 'Продолжи да пишуваш';

  @override
  String get epubCoverMenu => 'Постави корица…';

  @override
  String get epubCoverTitle => 'Постави корица';

  @override
  String get epubCoverCurrent => 'Тековна корица';

  @override
  String get epubCoverNew => 'Нова корица';

  @override
  String get epubCoverChoose => 'Избери слика…';

  @override
  String get epubCoverFromLibrary => 'Од библиотеката…';

  @override
  String get epubCoverPaste => 'Залепи слика';

  @override
  String get epubCoverLink => 'Адреса на слика';

  @override
  String get epubCoverClipboardEmpty => 'Нема слика на таблата со исечоци.';

  @override
  String get epubCoverNotAPicture =>
      'Ова не е слика што Niman може да ја прочита.';

  @override
  String get epubCoverTooLarge => 'Оваа слика е преголема.';

  @override
  String get epubRewriteUnsaved =>
      'Оваа книга се уредува или има незачувани промени. Зачувајте ги или '
      'отфрлете ги, а потоа обидете се повторно.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Во меѓувреме книгата се промени на дискот и ништо не е запишано. '
      'Обидете се повторно.';

  @override
  String get epubCoverSet => 'Корицата е поставена.';

  @override
  String get epubCoverSetTrash =>
      'Корицата е поставена. Книгата каква што беше е во ѓубрето.';

  @override
  String get epubDetailsMenu => 'Уреди детали…';

  @override
  String get epubDetailsTitle => 'Уреди детали';

  @override
  String get epubDetailsTitleMissing => 'На книгата ѝ треба наслов.';

  @override
  String get epubDetailsAddAuthor => 'Додај автор';

  @override
  String get epubDetailsSortedAs => 'Подредено како';

  @override
  String get epubDetailsNumber => 'Број';

  @override
  String get epubDetailsNumberWrong => 'Напишете број, на пример 3 или 2.5.';

  @override
  String get epubDetailsYear => 'Година';

  @override
  String get epubDetailsYearWrong =>
      'Напишете ја годината со цифри, на пример 1923.';

  @override
  String get epubDetailsPublisher => 'Издавач';

  @override
  String get epubDetailsLanguageWrong =>
      'Напишете код на јазик, на пример mk, en или pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Идентификатор: $id';

  @override
  String get epubDetailsSubjects => 'Теми';

  @override
  String get epubDetailsAddSubject => 'Додај тема';

  @override
  String get epubDetailsDescriptionNote =>
      'Овој опис има форматирање, кое се губи ако го промените.';

  @override
  String get epubDetailsSavedTrash =>
      'Зачувано во книгата. Книгата каква што беше е во ѓубрето.';

  @override
  String get epubContentsDamaged =>
      'Содржината на оваа книга е во датотека со грешки и не може да се '
      'уредува.';

  @override
  String get epubContentsEdit => 'Уреди ја содржината';

  @override
  String get epubContentsNone => 'Оваа книга нема содржина.';

  @override
  String get epubContentsAddHere => 'Додај ставка тука';

  @override
  String get epubContentsFind => 'Најди ги насловите во текстот';

  @override
  String get epubContentsNoHeadings =>
      'Во текстот нема наслови што веќе ги нема во содржината.';

  @override
  String get epubContentsNote =>
      'Отстранувањето ставка не го отстранува поглавјето: текстот, '
      'истакнувањата и врските остануваат каде што се.';

  @override
  String get epubContentsNotShown =>
      'Не се прикажува при читање: нема наслов или нема што да отвори.';

  @override
  String get epubContentsFromText => 'Од текстот';

  @override
  String get epubContentsDiffers =>
      'Оваа книга има две содржини, за понови и за постари читачи, и не се '
      'исти. Откако ќе се зачуваат, ќе бидат.';

  @override
  String get epubContentsOnlyStart =>
      'Во ова поглавје ништо не може да се означи, па ставката го отвора '
      'неговиот почеток.';

  @override
  String get epubContentsEmpty => 'Содржината мора да има барем една ставка.';

  @override
  String epubContentsLevel(int level) => 'Ниво $level';

  @override
  String get shelfDescriptionMore => 'Прикажи повеќе';

  @override
  String get shelfDescriptionLess => 'Прикажи помалку';

  @override
  String get epubReviewUnplacedNote =>
      'Не е сместено: останува во вашиот нацрт';

  @override
  String get epubReviewEmpty => 'Нема што да се зачува.';

  @override
  String get epubReviewBroken => 'Промените не можеа да се прегледаат.';

  @override
  String get epubReviewBrokenChanged =>
      'Книгата е променета на дискот. Вратете се во уредувачот: книгата ќе се '
      'прочита повторно.';

  @override
  String get epubSaving => 'Се зачувува…';

  @override
  String get epubSaved => 'Зачувано во книгата.';

  @override
  String get epubSaveChanged =>
      'Книгата е променета на дискот додека пишувавте. Вашите промени се '
      'применети на нејзиниот нов текст: прегледајте ги и зачувајте повторно.';

  @override
  String get epubSaveUnverified =>
      'Новата книга не се совпадна со старата, па ништо не е променето.';

  @override
  String get epubSaveRefused =>
      'Оваа книга повеќе не може да се уредува, па ништо не е променето.';

  @override
  String get epubSaveUnwritable =>
      'Книгата не можеше да се запише: нема место или дозвола. Ништо не е '
      'променето.';

  @override
  String get epubSaveStale =>
      'Текстот се промени додека се проверуваа промените. Прегледајте ги и '
      'зачувајте повторно.';

  @override
  String epubSavedNotesFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Книгата е зачувана, но $count белешка не можеше да се ажурира.'
      : 'Книгата е зачувана, но $count белешки не можеа да се ажурираат.';

  @override
  String get epubSaveTryAgain => 'Обиди се повторно';

  @override
  String get epubSaveUnexpected =>
      'Книгата не можеше да се зачува. Ништо не е променето; деталите се во '
      'дневникот.';

  @override
  String get epubShowControlsHint => 'Прикажи ги контролите';
  @override
  String get epubStatusClockTitle => 'Време на целосен екран';
  @override
  String get epubStatusBatteryTitle => 'Батерија на целосен екран';
  @override
  String get epubStatusSubtitle => 'Додека читате книга на цел екран';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Читај на глас';
  @override
  String get readAloudFromHere => 'Читај на глас од тука';
  @override
  String get readAloudStop => 'Запри го читањето';
  @override
  String get readAloudPrevious => 'Претходен пасус';
  @override
  String get readAloudNext => 'Следен пасус';
  @override
  String get readAloudPause => 'Пауза';
  @override
  String get readAloudResume => 'Продолжи';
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
  String get readAloudDefault => 'Стандарден глас';
  @override
  String get readAloudLanguage => 'Јазик';
  @override
  String get readAloudFromBook => 'од книгата';
  @override
  String get readAloudOnDevice => 'на уредот';
  @override
  String get readAloudNeedsNetwork => 'бара мрежа';
  @override
  String readAloudListen(String voice) => 'Слушни: $voice';
  @override
  String get readAloudSettings => 'Поставки за претворање текст во говор';
  @override
  String get readAloudBackToVoice => 'Назад кон гласот';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · пасус $paragraph од $paragraphs';
  @override
  String get readAloudPaused => 'Паузирано';
  @override
  String get readAloudDeviceVoice => 'глас на уредот';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Нема глас за јазикот $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Оваа книга е на $language, но уредот нема глас за него. Можете да '
      'инсталирате глас во системските поставки за претворање текст во говор '
      'или да ја читате со стандардниот глас.';
  @override
  String get readAloudUseDefault => 'Користи го стандардниот глас';
  @override
  String get readAloudInstallVoice => 'Инсталирај глас';
  @override
  String get readAloudSample => 'Вака чита овој глас.';
  @override
  String get readAloudChannel => 'Читање на глас';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Формат на врска';
  @override
  String get linkTypeSubtitle => 'Што копчето за врски во уредникот вметнува';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Ажурирај ги врските по преименување или преместување';
  @override
  String get linkUpdateSubtitle =>
      'Што се случува со врските до белешка или папка што е преименувана или '
      'преместена';
  @override
  String get linkUpdateAutomatic => 'Автоматски';
  @override
  String get linkUpdateAsk => 'Прашај секој пат';
  @override
  String get linkUpdateNever => 'Никогаш';
  @override
  String get linkUpdateAskTitle => 'Да се ажурираат ли врските?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Белешки што упатуваат на преместеното: $notes. Да се ажурираат ли '
      'нивните врски?';
  @override
  String get linkUpdateConfirm => 'Ажурирај';
  @override
  String get linkUpdateKeep => 'Остави како што е';
  @override
  String get newItemLocationTitle => 'Новите белешки и папки одат во';
  @override
  String get newItemLocationRoot => 'Корен на библиотеката';
  @override
  String get newItemLocationOpenNote => 'Папка на отворената белешка';
  @override
  String get indentWidthTitle => 'Ширина на вовлечување';
  @override
  String get indentWidthSubtitle =>
      'Празнини што се додаваат по ниво на вовлечување во уредникот';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Јазик';
  @override
  String get languageSubtitle => 'Јазик на текстот на самата апликација';
  @override
  String get languageSystem => 'Систем';
  @override
  String get weekStartTitle => 'Прв ден од неделата';
  @override
  String get weekStartSubtitle =>
      'Со кој ден календарите ја почнуваат неделата. Стандардно системскиот; '
      'денот избран тука важи на секој уред на библиотеката.';
  @override
  String get weekStartSystem => 'Систем';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Додај ставка';
  @override
  String get listAddTooltip => 'Додај ставка';
  @override
  String get listEmpty => 'Сè уште нема ставки';
  @override
  String get listDragHandleLabel => 'Прередиј ја ставка';
  @override
  String get shoppingListName => 'Листа за купување';
  @override
  String get checklistName => 'Листа за проверка';
  @override
  String get shoppingQuantityLabel => 'Количина';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Сè уште нема снимки';
  @override
  String get audioRecord => 'Сними';
  @override
  String get audioStop => 'Запри';
  @override
  String get audioPlay => 'Пушти';
  @override
  String get audioDelete => 'Избриши снимка';
  @override
  String get audioImport => 'Увези аудио датотека';
  @override
  String get audioRecording => 'Се снима…';
  @override
  String get audioPermissionDenied =>
      'Дозволата за микрофонот е одбиена — потребна е за снимање.';
  @override
  String get newAudioNoteTitle => 'Нова гласовна белешка';
  @override
  String get newAudioNoteDefault => 'Моја снимка';
  @override
  String get showAudioTooltip => 'Прикажи снимки';
  @override
  String get audioMessageHint => 'Напишете белешка…';
  @override
  String get audioSend => 'Испрати';
  @override
  String get audioRename => 'Промени име на снимката';
  @override
  String get audioDescriptionHint => 'Опишете ја оваа снимка…';
  @override
  String get audioEditDescription => 'Уреди опис';
  @override
  String get audioCopyDescription => 'Копирај опис';
  @override
  String get audioDescriptionCopied => 'Описот е копиран';
  @override
  String get audioDeleteNote => 'Избриши белешка';
  @override
  String get audioEditNote => 'Уреди белешка';
  @override
  String get audioPause => 'Пауза';
  @override
  String get audioSpeed => 'Брзина на репродукција';
  @override
  String get audioEditTitle => 'Уреди наслов';
  @override
  String get audioTitleHint => 'Наслов на снимката…';
  @override
  String audioUntitled(int n) => 'Снимка $n';
  @override
  String get audioMoreActions => 'Повеќе дејства';
  @override
  String get audioDiscardRecording => 'Отфрли ја снимката';
  @override
  String get audioPauseRecording => 'Паузирај го снимањето';
  @override
  String get audioResumeRecording => 'Продолжи го снимањето';
  @override
  String get audioRecordingPaused => 'Паузирано';
  @override
  String get audioSavingRecording => 'Се зачувува…';

  @override
  String get audioSlideUpToLock => 'Лизнете нагоре за заклучување';
  @override
  String get audioPlayFailed => 'Аудиото не можеше да се пушти';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Брзо белешко';
  @override
  String get trayOpen => 'Отвори Niman';
  @override
  String get trayQuit => 'Излези';
  @override
  String get closeToTrayTitle => 'Затвори во лентата со известувања';
  @override
  String get closeToTraySubtitle =>
      '× на прозорецот го крие Niman и го остава да работи, па потсетниците '
      'сè уште доаѓаат. Се излегува од менито на иконата.';
  @override
  String get shortcutNewTodo => 'Нова задача';
  @override
  String get shortcutNewNote => 'Нова белешка';
  @override
  String get shortcutNewList => 'Нова листа';
  @override
  String get shortcutNewAudio => 'Нова гласовна белешка';
  @override
  String get shortcutToggleSidebar =>
      'Прикажи или скриј го стаблото на датотеките';
  @override
  String get shortcutCloseTab => 'Затвори ја тековната белешка';
  @override
  String get shortcutReopenTab => 'Повторно отвори го затворениот јазичок';
  @override
  String get shortcutNextTab => 'Следна отворена белешка';
  @override
  String get shortcutPreviousTab => 'Претходна отворена белешка';
  @override
  String get shortcutNoteBack => 'Назад';
  @override
  String get shortcutNoteForward => 'Напред';
  @override
  String get shortcutEditorSection => 'Во уредникот';
  @override
  String get shortcutFormatSection => 'Форматирање';
  @override
  String get shortcutCursorSection => 'Курсор и избор';
  @override
  String get cursorWordLeft => 'Збор налево';
  @override
  String get cursorWordRight => 'Збор надесно';
  @override
  String get cursorRowStart => 'Почеток на прикажаниот ред';
  @override
  String get cursorRowEnd => 'Крај на прикажаниот ред';
  @override
  String get cursorLineStart => 'Почеток на редот';
  @override
  String get cursorLineEnd => 'Крај на редот';
  @override
  String get cursorNoteStart => 'Почеток на белешката';
  @override
  String get cursorNoteEnd => 'Крај на белешката';
  @override
  String get cursorParagraphUp => 'Претходен пасус';
  @override
  String get cursorParagraphDown => 'Следен пасус';
  @override
  String get cursorPageUp => 'Страница нагоре';
  @override
  String get cursorPageDown => 'Страница надолу';
  @override
  String get cursorDeleteWordBefore => 'Избриши го зборот пред';
  @override
  String get cursorDeleteWordAfter => 'Избриши го зборот по';
  @override
  String get cursorDeleteToLineStart => 'Избриши до почетокот на редот';
  @override
  String get cursorDeleteToLineEnd => 'Избриши до крајот на редот';
  @override
  String cursorSelect(String what) => 'Избери: $what';
  @override
  String get shortcutFind => 'Барај';
  @override
  String get shortcutReplace => 'Најди и замени';
  @override
  String get shortcutSavingNote =>
      'Уредувањата се зачувуваат автоматски, па нема прекица за '
      'зачувување.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Вчитување…';
  @override
  String get noteStatusSaving => 'Зачувување…';
  @override
  String get noteStatusUnsaved => 'Незачувано';
  @override
  String get noteStatusSaved => 'Зачувано';
  @override
  String get noteStatusError => 'Грешка';
  @override
  String get noteStatusSaveFailed => 'Не е зачувано · обиди се повторно';
  @override
  String get noteSaveFailedSnack =>
      'Белешката не можеше да се зачува. Niman ќе се обиде повторно.';
  @override
  String get noteStatusGone => 'Не е на дискот · зачувај повторно';
  @override
  String get noteGoneSnack =>
      'Оваа белешка веќе не е на дискот. Нејзиниот текст е зачуван овде '
      '— допрете го статусот за да ја зачувате повторно.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Не успеа зачувувањето на „$name“. Нејзиниот текст е зачуван во '
      'меморијата.';
  @override
  String get noteChangedOnDisk =>
      'Друга програма ја промени оваа белешка. Таа верзија е зачувана во '
      'историјата.';
  @override
  String get noteNotText =>
      'Оваа датотека не е текстуална белешка, па '
      'Niman не може да ја прикаже тука.';
  @override
  String get noteReadAsWindows1252 =>
      'Оваа датотека не е во UTF-8, па затоа е прочитана како Windows-1252. '
      'При зачувување ќе биде запишана во UTF-8.';
  @override
  String get noteLoadFailed => 'Оваа белешка не можеше да се отвори.';
  @override
  String get noteLoadMissing =>
      'Датотеката на оваа белешка веќе не е на дискот.';
  @override
  String get noteLoadDenied => 'Niman нема дозвола да ја чита оваа белешка.';
  @override
  String get noteLoadLocked =>
      'Друга програма ја користи оваа белешка. Обидете се повторно за момент.';
  @override
  String wordCount(int count) =>
      count % 10 == 1 && count % 100 != 11 ? '$count збор' : '$count зборови';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Цел за зборови: $count / $goal';
  @override
  String get outlineTooltip => 'Содржина';
  @override
  String get outlineNoHeadings => 'Нема наслови';
  @override
  String get outlineNoTitle => '(без наслов)';

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  @override
  String get toolbarBold => 'Поембено';
  @override
  String get toolbarItalic => 'Курсив';
  @override
  String get toolbarStrikethrough => 'Пречртано';

  @override
  String get toolbarHighlight => 'Истакнато';
  @override
  String get toolbarSuperscript => 'Суперскрипт';
  @override
  String get toolbarUnderline => 'Подвлечено';
  @override
  String get toolbarLink => 'Врска';
  @override
  String get toolbarCode => 'Блок код';
  @override
  String get toolbarImage => 'Вметни слика';
  @override
  String get toolbarTable => 'Табела';

  @override
  String get toolbarColumns => 'Колони';

  @override
  String get columnsLeft => 'Лева колона';

  @override
  String get columnsRight => 'Десна колона';
  @override
  String get tableRow => 'Ред';
  @override
  String get tableColumn => 'Колона';
  @override
  String get tableAddRowAbove => 'Вметни ред над';
  @override
  String get tableAddRowBelow => 'Вметни ред под';
  @override
  String get tableMoveRowUp => 'Помести го редот нагоре';
  @override
  String get tableMoveRowDown => 'Помести го редот надолу';
  @override
  String get tableDuplicateRow => 'Удвои го редот';
  @override
  String get tableDeleteRow => 'Избриши го редот';
  @override
  String get tableAddColumnLeft => 'Вметни колона лево';
  @override
  String get tableAddColumnRight => 'Вметни колона десно';
  @override
  String get tableMoveColumnLeft => 'Помести ја колоната лево';
  @override
  String get tableMoveColumnRight => 'Помести ја колоната десно';
  @override
  String get tableAlignLeft => 'Порамни лево';
  @override
  String get tableAlignCenter => 'Центрирај';
  @override
  String get tableAlignRight => 'Порамни десно';
  @override
  String get tableDuplicateColumn => 'Удвои ја колоната';
  @override
  String get tableDeleteColumn => 'Избриши ја колоната';
  @override
  String get tableSortAscending => 'Подреди по колона (А → Ш)';
  @override
  String get tableSortDescending => 'Подреди по колона (Ш → А)';
  @override
  String get tableAddRow => 'Додај ред';
  @override
  String get tableAddColumn => 'Додај колона';
  @override
  String get cheatsheetTitle => 'Потсетник за Markdown';
  @override
  String get cheatsheetCopy => 'Копирај';
  @override
  String get cheatsheetCopied => 'Копирано';
  @override
  String get copyCode => 'Копирај код';
  @override
  String get codeCopied => 'Кодот е копиран';
  @override
  String get cheatsheetInsert => 'Вметни во белешката';
  @override
  String get cheatHeadings => 'Наслови';
  @override
  String get cheatEmphasis => 'Задебелено, курзив, прецртано';
  @override
  String get cheatHtmlFormats => 'Потцртано, горен индекс, долен индекс';
  @override
  String get cheatLists => 'Листи';
  @override
  String get cheatChecklists => 'Листи за проверка';
  @override
  String get cheatQuotes => 'Цитати';

  @override
  String get cheatCallouts => 'Истакнати блокови';
  @override
  String get cheatLinks => 'Врски';
  @override
  String get cheatWikilinks => 'Врски до белешки';
  @override
  String get cheatEmbeds => 'Слики и вградувања';
  @override
  String get cheatTags => 'Ознаки';
  @override
  String get cheatInlineCode => 'Код во реченица';
  @override
  String get cheatCodeBlocks => 'Блокови код';
  @override
  String get cheatMath => 'Математика';
  @override
  String get cheatTables => 'Табели';

  @override
  String get cheatColumns => 'Колони';
  @override
  String get cheatFootnotes => 'Фусноти';
  @override
  String get cheatRule => 'Хоризонтална линија';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB метаподатоци';
  @override
  String get cheatTemplates => 'Резервирани места во шаблоните';
  @override
  String get menuAddLink => 'Додај врска';
  @override
  String get menuAddExternalLink => 'Додај надворешна врска';
  @override
  String get menuOpenLink => 'Отвори врска';
  @override
  String get menuCopyLink => 'Копирај врска';
  @override
  String get menuFormat => 'Формат';
  @override
  String get menuParagraph => 'Пасус';
  @override
  String get menuInsert => 'Вметни';
  @override
  String get menuBody => 'Обичен текст';
  @override
  String get formatSubscript => 'Долен индекс';
  @override
  String get formatInlineCode => 'Код';
  @override
  String get insertFootnote => 'Фуснота';
  @override
  String get insertCallout => 'Истакнат блок';
  @override
  String get insertRule => 'Хоризонтална линија';
  @override
  String get insertCodeBlock => 'Блок код';
  @override
  String get insertMathBlock => 'Математички блок';
  @override
  String get menuHeadingWord => 'Наслов';
  @override
  String get toolbarHeading => 'Наслов';
  @override
  String get toolbarList => 'Листа';
  @override
  String get toolbarOrderedList => 'Бројчана листа';
  @override
  String get toolbarChecklist => 'Листа за проверка';
  @override
  String get toolbarQuote => 'Цитат';
  @override
  String get toolbarIndent => 'Вовлечи';
  @override
  String get toolbarOutdent => 'Намали вовлечување';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Алатки';
  @override
  String get formatPanelOpen => 'Панел за форматирање';
  @override
  String get toolbarInlineMath => 'Формула во ред';
  @override
  String get toolbarEmbedNote => 'Вгради белешка';
  @override
  String get formatPanelBack => 'Назад на тастатурата';
  @override
  String get formatPanelBody => 'Текст';
  @override
  String get formatPanelImage => 'Слика';
  @override
  String get formatPanelNoImage =>
      'Надвор од библиотека нема каде да се копира сликата';
  @override
  String get editorToolsTitle => 'Алатки на уредувачот';
  @override
  String get toolCountListTitle => 'Изброј список';
  @override
  String get toolCountListSubtitle =>
      'Собира што наведуваат редовите, како список со штиклирање';
  @override
  String get toolCountListNeedsList => 'Оваа белешка нема список за броење';
  @override
  String get tallySourceLabel => 'Список';
  @override
  String get tallyCutLabel => 'Читај го секој ред како';
  @override
  String get tallyCutDash => 'Име - вредности';
  @override
  String get tallyCutColon => 'Име: вредности';
  @override
  String get tallyCutCommas => 'Вредности одделени со запирка';
  @override
  String get tallyCutWhole => 'Целиот ред како една вредност';
  @override
  String get tallySortLabel => 'Редослед';
  @override
  String get tallySortCount => 'Најмногу прво';
  @override
  String get tallySortAlphabetical => 'По азбучен ред';
  @override
  String get tallySortFirstSeen => 'Како се наведени';
  @override
  String get tallyInsert => 'Вметни';
  @override
  String get tallyUpdate => 'Ажурирај';
  @override
  String get tallyNothingToCount => 'Тука нема што да се брои';
  @override
  String get headingDialogTitle => 'Ниво на наслов';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Уредничка лента';
  @override
  String get toolbarSettingsHint =>
      'Влечете за преуредување; окото прикажува или скрие копче.';
  @override
  String get toolbarShowButton => 'Прикажи';
  @override
  String get toolbarHideButton => 'Скриј';
  @override
  String get toolbarResetOrder => 'Врати ги основните';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Прикажи преглед';
  @override
  String get showEditorTooltip => 'Прикажи уредник';
  @override
  String get noteModeEdit => 'Уредување';
  @override
  String get noteModeRead => 'Читање';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Барање белешки';
  @override
  String get searchModeWords => 'Зборови';
  @override
  String get searchModeContains => 'Содержи';
  @override
  String get searchEmptyHint =>
      'Внесете за пребарување на библиотеката. Додајте филтри, на пр. #ознака, '
      'in:папка или status:draft; копчето ? ја прикажува синтаксата';
  @override
  String get searchTooShortHint => 'Пишете барем 2 знака';
  @override
  String get searchBooksTitle => 'Пребарувај во PDF и книги';
  @override
  String get searchBooksSubtitle =>
      'Во позадина го чита текстот на PDF и EPUB датотеките од '
      'библиотеката за пребарувањето да може да го најде. Трае од '
      'минути до часови, а зборовите се чуваат во датотека само на '
      'овој уред.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Прочитани книги: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Не можеше да се прочита: $count';
  @override
  String get searchBooksNone => 'Нема PDF или EPUB во библиотеката';
  @override
  String get searchNoMatches => 'Нема совпаѓања';
  @override
  String get searchLoadMore => 'Прикажи повеќе';
  @override
  String get searchFiltersTooltip => 'Филтри';
  @override
  String get searchFilterTag => 'Ознака';
  @override
  String get searchFilterFolder => 'Папка';
  @override
  String get searchFilterModifiedSince => 'Изменето од';
  @override
  String get searchFilterModifiedBefore => 'Изменето пред';
  @override
  String get searchFilterCreatedSince => 'Создадено од';
  @override
  String get searchFilterCreatedBefore => 'Создадено пред';
  @override
  String get searchFilterHasLinks => 'Има врски';
  @override
  String get searchFilterHasTasks => 'Има отворени задачи';
  @override
  String get searchFilterType => 'Вид белешка';
  @override
  String get searchFilterLinksTo => 'Се врзува кон';
  @override
  String get searchOrderRelevance => 'Релевантност';
  @override
  String get searchHelpTitle => 'Синтакса на пребарување';
  @override
  String get searchHelpWords =>
      'Двата збора; последниот и како почеток на збор';
  @override
  String get searchHelpPhrase => 'Точната фраза';
  @override
  String get searchHelpNot => 'Без зборот';
  @override
  String get searchHelpOr => 'Едното или другото (OR со големи букви)';
  @override
  String get searchHelpTag => 'Ја има ознаката';
  @override
  String get searchHelpField => 'Поле frontmatter (важи и status = draft)';
  @override
  String get searchHelpFolder => 'Во папката';
  @override
  String get searchHelpDates =>
      'Изменето или создадено: година, месец или ден, со > < >= <=';
  @override
  String get searchHelpCompare =>
      'белешки според бројот или датумот во својство, и 18..30';
  @override
  String get searchHelpSort =>
      'по редот на својство; со минус прво најголемите';
  @override
  String get searchHelpLinks => 'Има врска кон друга белешка';
  @override
  String get searchHelpType => 'Белешки од тој вид';
  @override
  String get searchHelpLinksTo => 'Белешки што се врзуваат кон белешката';
  @override
  String get searchHelpNotes =>
      'OR спојува два збора или два филтри; помеѓу збор и филтер е само зборот '
      'OR.';
  @override
  String get searchInFolderAction => 'Барај во оваа папка';
  @override
  String get searchRecentTitle => 'Неодамнешни пребарувања';
  @override
  String get searchSavedTitle => 'Зачувани пребарувања';
  @override
  String get searchRemoveRecent => 'Отстрани од неодамнешните пребарувања';
  @override
  String get searchSaveQuery => 'Зачувај го ова пребарување';
  @override
  String get searchUnsaveQuery => 'Отстрани од зачуваните пребарувања';
  @override
  String get searchSavedMoveToTop => 'Премести најгоре';
  @override
  String get searchStop => 'Запри';
  @override
  String searchScanning(int scanned, int total) =>
      'Пребарување… $scanned од $total белешки';
  @override
  String searchShowingFirst(int shown, int total) => 'Првите $shown од $total';
  @override
  String searchTasksAndEvents(int count) => 'Задачи и настани · $count';
  @override
  String searchInBooks(int count) => 'Во книги · $count';
  @override
  String searchBookPage(String page) => 'Страница $page';
  @override
  String searchNotes(int count) => 'Белешки · $count';
  @override
  String searchMatches(int count) => 'Совпаѓања: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Совпаѓања: $count+';
  @override
  String get searchMatchesFurther => 'Совпаѓања натаму';
  @override
  String get searchLookingInIndex => 'Пребарување меѓу зборовите на индексот…';
  @override
  String get searchInsideWords =>
      'Не се најдени цели зборови — се прикажуваат '
      'совпаѓања во рамки на зборови';
  @override
  String get searchNoWholeWords => 'Не се најдени цели зборови';
  @override
  String get searchInsideWordsScan =>
      'Барај во рамки на зборови (ги чита сите белешки)';
  @override
  String searchDidYouMean(String text) => 'Дали мислевте $text?';
  @override
  String searchGoal(String scope) => 'Цел: $scope';

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  @override
  String get replaceTooltip => 'Замени…';
  @override
  String get replaceInNoteAction => 'Замени во оваа белешка…';
  @override
  String get replaceInThisNote => 'Замени во оваа белешка';
  @override
  String get replaceWithLabel => 'Замени со';
  @override
  String get replaceCaseSensitive => 'Разликува големи и мали букви';
  @override
  String get replaceWholeWordsHint =>
      'се заменуваат само точни совпаѓања на цели зборови';
  @override
  String get replaceConfirm => 'Замени';
  @override
  String get replaceCancel => 'Затвори';
  @override
  String get replaceUnavailable => 'Заменувањето моментално не е достапно';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'се заменува секое појавување на текстот, и во рамки на зборови';
  @override
  String get replaceRegexHint =>
      r'изразот се чита ред по ред; $1 вметнува група';
  @override
  String replaceRegexInvalid(String message) => 'Неважечки израз: $message';

  @override
  String get replaceRegexEmpty =>
      'Изразот може да не се совпаѓа со никаков текст и би заменувал '
      'насекаде: нека совпаѓа со некој текст';
  @override
  String replaceScopeCapped(int count) =>
      'во првите $count пронајдени белешки: прегледот запира таму, замената '
      'ги опфаќа сите белешки';
  // Editor find & replace (the classic in-note bar, re_editor's find
  // controller + NimanFindPanel).
  @override
  String get findInNoteTooltip => 'Најди во белешката';
  @override
  String get editorFindHint => 'Најди';
  @override
  String get editorReplaceHint => 'Замени';
  @override
  String get editorFindCaseTooltip => 'Совпаѓање големина на букви';
  @override
  String get editorFindWholeWordTooltip => 'Цели зборови';
  @override
  String get editorFindRegexTooltip => 'Регуларен израз';
  @override
  String get editorFindInSelectionTooltip => 'Во изборот';
  @override
  String get editorFindPreserveCaseTooltip => 'Зачувај големина на букви';
  @override
  String get editorFindInvalidPattern => 'Неважечки шаблон';
  @override
  String get editorFindPreviousTooltip => 'Претходно совпаѓање';
  @override
  String get editorFindNextTooltip => 'Следно совпаѓање';
  @override
  String get editorFindCloseTooltip => 'Затвори барање';
  @override
  String get readerFindListTooltip => 'Сите совпаѓања';
  @override
  String get readerContentsFilter => 'Филтрирај наслови';
  @override
  String get editorFindReplaceModeTooltip => 'Режим на замена';
  @override
  String get editorReplaceOneTooltip => 'Замени го ова совпаѓање';
  @override
  String get editorReplaceAllTooltip => 'Замени ги сите совпаѓања';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Ознаки';
  @override
  String get tagsTitle => 'Оознаки';
  @override
  String get tagsEmpty =>
      'Сè уште нема ознаки — додајте #ознака или tags во frontmatter';
  @override
  String get tagsBackTooltip => 'Назад на барање';
  @override
  String get tagsNotesEmpty => 'Нема белешки со оваа ознака';
  @override
  String tagsNotesCapped(int limit) =>
      'Се наведуваат само првите $limit — барајте ја ознаката за да '
      'сузите';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Преименувај ознака';
  @override
  String get tagRenameField => 'Ново име';
  @override
  String tagRenameCount(int notes) => 'Ќе се препишат белешки: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag веќе постои: двете ознаки ќе се спојат';
  @override
  String get tagRenameMergeAction => 'Спои';
  @override
  String get tagRenameInvalid =>
      'Ознаката се состои од букви, цифри, _ и -, со / меѓу деловите';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Преименувано во #$tag во белешки: $notes';
  @override
  String tagRenameFailed(int failed) => ' (не можеше да се запишат: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Насловот "$from" сега е "$to": да се ажурираат врските во белешки: '
      '$notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Преименувани наслови ($headings): да се ажурираат врските во белешки: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Ажурирај врски';
  @override
  String headingLinksDone(int notes) =>
      'Врските се ажурирани во белешки: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Спомнувања без врска';
  @override
  String get unlinkedMentionsEmpty =>
      'Ниедна друга белешка не ја спомнува оваа без врска';
  @override
  String get unlinkedMentionsLink => 'Поврзи';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Врската не е пронајдена';
  @override
  String get headingNotFoundTitle => 'Насловот не е пронајден';
  @override
  String get blockNotFoundTitle => 'Блокот не е пронајден';
  @override
  String get ambiguousLinkTitle => 'Повеќе белешки совпаѓаат';
  @override
  String get linksToNoteTitle => 'Врски до оваа белешка';
  @override
  String get linksToNoteEmpty => 'Сè уште ниту една белешка не води овде';
  @override
  String get linksToNoteEmbed => 'вметната';
  @override
  String get linksToNoteFurther => 'Спомнато подолу';
  @override
  String linksUpdating(int done, int total) =>
      'Ажурирање на врските: $done од $total';
  @override
  String get openLinkFailed => 'Не може да се отвори врската';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Белешката не постои';
  @override
  String missingNoteDialogBody(String path) => 'Да се креира „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Завршено';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Сите датуми';
  @override
  String get todoFilter => 'Филтер';
  @override
  String get todoNoTokens => 'Нема токени во оваа листа';
  @override
  String get todoEmptyOpen => 'Сè уште нема отворени задачи';
  @override
  String get todoEmptyFiltered => 'Нема задачи што совпаѓаат';
  @override
  String get todoTitle => 'Задачи';
  @override
  String get todoAddTooltip => 'Додај задача';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt формат';
  @override
  String get todoHelpTooltip => 'Помош за форматот';
  @override
  String get todoHelpIntro =>
      'Вашите задачи се една обична текстуална датотека, една задача по '
      'ред. Niman ја пишува синтаксата за вас, но ништо не е скриено: '
      'можете да ја уредувате датотеката во било кој уредник, а Niman ќе '
      'ја прочита назад.';
  @override
  String get todoHelpFilesTitle => 'Две датотеки';
  @override
  String get todoHelpFilesBody =>
      'Отворените задачи се во todo.txt во коренот на библиотеката. '
      'Завршувањето на една го преместува нејзиниот ред во done.txt, па '
      'todo.txt останува краток. Ако завршен ред пак заврши во todo.txt, '
      'Niman ја архивира следниот пат кога ги чита датотеките.';
  @override
  String get todoHelpLineTitle => 'Атомия на ред';
  @override
  String get todoHelpLineBody =>
      'Сè пред описот е опционално и мора да дојде во овој редослед:';
  @override
  String get todoHelpDoneBody =>
      'Ја означува задачата завршена. Niman ја додава кога ќе го '
      'штикнете квадратчето.';
  @override
  String get todoHelpPriority => '(A) до (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Приоритет. A е највисок. Се прикажува како значка во листата.';
  @override
  String get todoHelpDatesBody =>
      'Датум на завршување, па датум на креирање. Со само еден датум тоа '
      'е датум на креирање, освен ако редот не почнува со x.';
  @override
  String get todoHelpTokensTitle => 'Проекти, контексти и ознаки';
  @override
  String get todoHelpTokensBody =>
      'Каде и да е во описот, збор со еден од овие префикси станува чип '
      'со кој можете да филтрирате. Ништо не е унапред дефинирано: '
      'токенот постои чим го напишете.';
  @override
  String get todoHelpProjectBody =>
      'Од што е дел задачата, на пример +градба или +теза.';
  @override
  String get todoHelpContextBody =>
      'Каде или како ќе ја извршите, на пример @дома или @повици.';
  @override
  String get todoHelpHashtagBody =>
      'Слободна ознака, за сè што другите две не го покриваат';
  @override
  String get todoHelpTagsTitle => 'Датуми и подсетници';
  @override
  String get todoHelpTagsBody =>
      'Овие се key:value ознаки. Niman ги пишува од дијалогот на '
      'задачата, и ги чита каде и да се појават во редот.';
  @override
  String get todoHelpDueBody =>
      'Датум на доспевање. Ја води бојата на значката и филтерите за '
      'доспевање.';
  @override
  String get todoHelpRemBody =>
      'Кога да се испрати известување, во ваше локално време. Се пушта и '
      'со исклушен екран и со затворена апликација.';
  @override
  String get todoHelpRemDesktop =>
      'На десктоп, Niman мора да работи кога ќе настане времето: '
      'подсетникот се прикажува додека апликацијата е отворена, а кога е '
      'затворена ништо не се пушта.';
  @override
  String get todoHelpOtherBody =>
      'Се зачувува точно како што е напишано, па ознаките од други todo.txt '
      'апликации го преживуваат вратокот. Niman не делува на нив, rec: '
      'included: повторувачка задача сè уште не се повторува.';
  @override
  String get todoHelpEditTitle => 'Уредување надвор од Niman';
  @override
  String get todoHelpEditBody =>
      'Задача што не сте ја допреале се врати бајт по бајт, вклучувајќи '
      'чудни разминувања. Уредете еден ред, и Niman го преписува само тој '
      'ред во неговата канонска форма, оставајќи го остатокот од '
      'датотеката на мир.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Додај задача';
  @override
  String get todoEditTitle => 'Уреди задача';
  @override
  String get todoDescriptionHint => 'Опис';
  @override
  String get todoCancel => 'Откажи';
  @override
  String get todoSave => 'Зачувај';
  @override
  String get todoEditAction => 'Уреди';
  @override
  String get todoDeleteAction => 'Избриши';
  @override
  String get todoSetDue => 'Постави рок';
  @override
  String get todoDueTomorrow => 'Утре';
  @override
  String get todoDueNextWeek => 'За една недела';
  @override
  String get todoPickDate => 'Избери датум…';
  @override
  String get todoQuickAddHint => 'Додај задача — +проект @контекст due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Закасно';
  @override
  String get todoDueToday => 'Денес';
  @override
  String get todoDueNext7 => 'Следните 7 дена';
  @override
  String get todoDueNoDate => 'Без датум';
  @override
  String get todoSectionLater => 'Подоцна';
  @override
  String todoSectionPriority(String letter) => 'Приоритет $letter';
  @override
  String get todoSectionNoPriority => 'Без приоритет';
  @override
  String get todoClearFilters => 'Исчисти';
  @override
  String todoFilteredCount(int shown, int total) => '$shown од $total';
  @override
  String todoFilterActive(int count) => 'Филтер · $count';
  @override
  String todoDoneOn(String date) => 'Завршено $date';
  @override
  String get todoRowDue => 'Доспевање';
  @override
  String get todoRowDueToday => 'Доспевање денес';
  @override
  String get todoSortTooltip => 'Сортирај';
  @override
  String get todoSortDue => 'Датум на доспевање';
  @override
  String get todoSortPriority => 'Приоритет';
  @override
  String get todoSortCreation => 'Датум на креирање';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Нема';
  @override
  String get todoMorePriorities => 'Повеќе…';
  @override
  String get todoPriorityTitle => 'Приоритет';
  @override
  String get todoNoDueDate => 'Без датум на доспевање';
  @override
  String get todoNoReminder => 'Без подсетник';
  @override
  String get todoAddProject => '+ Проект';
  @override
  String get todoAddContext => '@ Контекст';
  @override
  String get todoAddHashtag => '# Ознака';
  @override
  String get todoColumnProjects => 'Проекти';
  @override
  String get todoColumnContexts => 'Контексти';
  @override
  String get todoColumnTags => 'Ознаки';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Подсетници за задачи';
  @override
  String get todoReminderChannelDescription =>
      'Распоредени аларми за задачи со време на подсетник.';
  @override
  String get todoReminderBody => 'Подсетник за задача';
  @override
  String get todoReminderFallbackTitle => 'Подсетник за задача';
  @override
  String get todoReminderBlocked =>
      'Известувањата се исклучени, па подсетниците нема да се појават.';
  @override
  String get todoReminderBattery =>
      'Оптимизацијата на батеријата е вклучена за Niman. Системот може да '
      'го стави апликацијата во сон и да ги испусти очекуваните подсетници.';
  @override
  String get todoReminderInexact =>
      'Овој уред не дозволува прецизни аларми, па подсетникот може да '
      'стигне за неколку минути подоцна со исклушен екран.';
  @override
  String get reminderShowTokensTitle => 'Ознаки во известувањата на подсетници';
  @override
  String get reminderShowTokensSubtitle =>
      'Ги задржува +проект, @контекст и #ознака во известувањето. Ако е '
      'исклучено, само текстот на задачата.';
  @override
  String get todoReminderFixAction => 'Отвори поставки';
  @override
  String get todoReminderDismissAction => 'Одбаци';
  @override
  String get todoReminderDue => 'Доспевање';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Откажи';
  @override
  String get actionDownload => 'Преземи';
  @override
  String get actionCreate => 'Креирај';
  @override
  String get actionNew => 'Ново';
  @override
  String get actionSave => 'Зачувај';
  @override
  String get actionClear => 'Исчисти';
  @override
  String get actionChoose => 'Одбери';
  @override
  String get actionDelete => 'Избриши';
  @override
  String get actionRename => 'Промени име';
  @override
  String get renameNameInvalid =>
      'Името содржи знак што датотечниот систем го одбива.';
  @override
  String renameNameTaken(String name) => 'Оваа папка веќе содржи „$name“.';
  @override
  String get actionMove => 'Премести';
  @override
  String get actionDuplicate => 'Дуплирај';
  @override
  String get saveAndClose => 'Зачувај и затвори';
  @override
  String get closeUnsavedTitle => 'Незачувани уредувања';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}“ има уредувања што сè уште не се зачувани. '
          'Зачувајте пред затворање?';
    }
    return 'Во ${names.length} белешки има уредувања што сè уште не се '
        'зачувани. Зачувајте ги пред затворање?';
  }

  @override
  String get closeSaveFailed => 'Не може да се зачува; сè уште е отворена.';
  @override
  String get actionRestore => 'Врати';
  @override
  String get actionEmpty => 'Испразни';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Скриј го страничниот панел';
  @override
  String get showSidebarTooltip => 'Прикажи го страничниот панел';
  @override
  String get windowMinimizeTooltip => 'Минимизирај';
  @override
  String get windowMaximizeTooltip => 'Максимизирај';
  @override
  String get windowRestoreTooltip => 'Врати';
  @override
  String get windowCloseTooltip => 'Затвори';
  @override
  String get tabFiles => 'Белешки';
  @override
  String get tabSearch => 'Барај';
  @override
  String get tabSettings => 'Поставки';
  @override
  String get quickNoteTitle => 'Брзо белешко';
  @override
  String get treeEmpty => 'Сè уште нема белешки';
  @override
  String get railHidePlace => 'Скриј од лентата';
  @override
  String get emptyLibraryTitle => 'Овде сè уште нема ништо';
  @override
  String get emptyLibraryBody =>
      'Секоја белешка е Markdown датотека во папката што ја избравте.';
  @override
  String get emptyLibraryWrite => 'Напишете ја првата белешка';
  @override
  String get emptyLibraryWriteHint => 'Дајте ѝ име и почнете да пишувате';
  @override
  String get emptyLibraryImportFolderHint => 'Исто така и Obsidian сеф';
  @override
  String get emptyLibraryImportNotion => 'Увези од Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Од извезената датотека';
  @override
  String get selectANote => 'Одбери белешка';
  @override
  String get showListTooltip => 'Прикажи листа';
  @override
  String get editRawTooltip => 'Уреди сурово';

  @override
  String get sortLastModified => 'Последна измена';

  @override
  String get sortDateCreated => 'Датум на создавање';

  @override
  String get sortSize => 'Големина';

  @override
  String get sortAscending => 'Растечки';

  @override
  String get sortDescending => 'Опаѓачки';
  @override
  String get viewList => 'Листа';
  @override
  String get viewGrid => 'Мрежа';
  @override
  String get viewGroup => 'Приказ';
  @override
  String get folderUpTooltip => 'Горе (Alt+Горе)';
  @override
  String get breadcrumbMoreTooltip => 'Повеќе папки';
  @override
  String get libraryCrumb => 'Библиотека';
  @override
  String folderEmpty(String name) => 'Сè уште нема ништо во $name';
  @override
  String get folderEmptyHint => 'Допрете + за да создадете белешка или папка.';
  @override
  String get newNoteTitle => 'Нова белешка';
  @override
  String get newItemTooltip => 'Ново';
  @override
  String get closeMenuTooltip => 'Затвори';
  @override
  String get shellActionFailed => 'Дејството не можеше да се заврши';
  @override
  String get newFolderTitle => 'Нова папка';
  @override
  String get newNoteSameFolder => 'Нова белешка во истата папка';
  @override
  String get newFromTemplateSameFolder => 'Нова од шаблон во истата папка';
  @override
  String trashOriginalPath(String path) => 'беше во $path';
  @override
  String get trashOriginalRoot => 'беше во коренот на библиотеката';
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
  String get newFlashcardsHere => 'Нови картички овде';
  @override
  String get newFolderHere => 'Нова папка овде';
  @override
  String get newListNoteTitle => 'Нова белешка-листа';
  @override
  String get newListNoteDefault => 'Моја листа';
  @override
  String get setAsQuickNote => 'Постави како брзо белешко';
  @override
  String get currentQuickNote => 'Тековно брзо белешко';
  @override
  String pinnedSectionCount(int count) => 'Заквакани · $count';
  @override
  String get templateFolderTitle => 'Папка со шаблони';
  @override
  String get newFromTemplateTitle => 'Ново од шаблон';
  @override
  String get newFromTemplateHere => 'Ново од шаблон овде';
  @override
  String get templateOpenFailed => 'Шаблонот не можеше да се отвори';
  @override
  String get templateFormTitle => 'Пополни го шаблон';
  @override
  String get templateFormBacklink => 'Поврзано од';
  @override
  String get templateFormNoNote => 'Без белешка';
  @override
  String get templateFormPickNote => 'Одбери белешка';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Места за замена во шаблон';
  @override
  String get templateHelpSubtitle =>
      'Датум, наслов и другите вредности за пополнување';
  @override
  String get quickNoteSubtitle =>
      'Белешката што ја отвора картичката за брза белешка';
  @override
  String get listFolderSubtitle => 'Новите листи на задачи';
  @override
  String get templateFolderSubtitle => 'Изворот на „Ново од шаблон“';
  @override
  String get attachmentsFolderSubtitle => 'Слики и аудио вметнати во белешка';
  @override
  String get templateHelpIntro =>
      'Шаблон е обична белешка со дупки. Креирање белешка од него ја '
      'копира неговата текстуа и ги пополнува дупките.';
  @override
  String get templateHelpUnknown =>
      'Место за замена што Niman не го препознава останува точно како '
      'што е напишано, па грешка во пишувањето се гледа во белешката '
      'наместо да го проголува редот.';
  @override
  String get templateHelpValuesTitle => 'Вредности';
  @override
  String get templateHelpTitleBody => 'Името под кое се креира белешката.';
  @override
  String get templateHelpDateBody =>
      'Денес, и моментално време. Двата земаат формат: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Датум и време заедно.';
  @override
  String get templateHelpUuidBody =>
      'Свеж идентификатор, различен на секоја појава.';
  @override
  String get templateHelpCounterBody =>
      'Број што се зголемува по име, зачуван преку рестарти: првата '
      'белешка пишува 1, следнава 2. Истото име во една белешка пишува '
      'истот број; комбинаирајте со |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Го сместа кацачкото тука кога ќе се креира белешката; маркерот сам '
      'по себе не се пишува. Првиот маркер победува, без филтри, само '
      'нови белешки — и тастатурата се отвора дури и кога автофокусот е '
      'исклучен.';
  @override
  String get templateHelpDatesTitle => 'Пишување датум';
  @override
  String get templateHelpDatesBody =>
      'Овие стојат за делови од датумот во формат. Сè останато е буквално, '
      'и текст во едноставни наводи е исто така буквално. Имената на '
      'месеци и денови следат го јазикот на апликацијата.';
  @override
  String get templateHelpYear => 'година: 2026, 26';
  @override
  String get templateHelpMonth => 'месец: 03, 3, Март, Мар';
  @override
  String get templateHelpDay => 'ден: 09, 9, Понеделник, Пон';
  @override
  String get templateHelpTime => 'часови, минути, секунди';
  @override
  String get templateHelpWeek => 'ISO недела и квартал: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Филтери';
  @override
  String get templateHelpFiltersBody =>
      'Вредноста може да и следат филтери, примени од лево на десно.';
  @override
  String get templateHelpCaseBody =>
      'Големо, мало и прва буква на секој збор — збор што сте го '
      'напишеле сами со голема буква останува на мир.';
  @override
  String get templateHelpSlugBody =>
      'Формата на текст за врски, за градба на wikilink.';
  @override
  String get templateHelpPadBody =>
      'Го одсеци крајот; пополнувај со нули до ширина; користи резерва '
      'кога вредноста е празна.';
  @override
  String get templateHelpShiftBody =>
      'Го поместува датумот за денови, недели, месеци или години — '
      'предавање следната недела, датотека од минатиот месец.';
  @override
  String get templateHelpSnapBody =>
      'Го прицврстува датумот на почетокот или крајот на неговата недела, '
      'месец или година.';
  @override
  String get templateHelpAskTitle => 'Нешто ве прашува';
  @override
  String get templateHelpAskBody =>
      'Форма се појавува пред белешката да се креира, едно поле по '
      'прашање — и едно за повратна врска, кога шаблонот сака едно. '
      'Истата ознака двапати е едно прашање, и негов одговор ги '
      'пополнува сите појави — папка и име датотека вклучени.';
  @override
  String get templateHelpAskFieldBody =>
      'Поле за пишување; текстот по вторите два двојточки е она со што '
      'почнува.';
  @override
  String get templateHelpChoiceBody => 'Избор од листа, разделена со зајди.';
  @override
  String get templateHelpWhereTitle => 'Каде оди белешката';
  @override
  String get templateHelpWhereBody =>
      'Ова не е текст: тоа се упатства, и живеат во niman: блок во самиот '
      'frontmatter на шаблонот. Блокот се почитува и потоа се отстранува, '
      'па никогаш не се појавува во белешката. Нивните вредности може да '
      'содржат места за замена.';
  @override
  String get templateHelpFolderBody =>
      'Папката во која се креира белешката, се прави ако не постои. Без '
      'него, белешката оди таму каде што сте биле.';
  @override
  String get templateHelpFilenameBody =>
      'Кака се вика белешката. Шаблон што го вели тоа не се прашува за '
      'име.';
  @override
  String get templateHelpAppendBody =>
      'Додај во белешката ако таа веќе постои, наместо да направи втора. '
      'Ова го претвора месец од состаноци во една датотека.';
  @override
  String get templateHelpOpenBody =>
      'Што се случува откако белешката постои: уредник (по подразбирање), '
      'преглед или ништо — белешката се подложува и вие останува каде '
      'што сте биле.';
  @override
  String get templateHelpAroundTitle => 'Од каде дојде';
  @override
  String get templateHelpParentBody =>
      'Белешка што ја одбирате во формата, која предлаже она на екранот; '
      'напишете [[{{parent}}]] за врска назад кон неа.';
  @override
  String get templateHelpFolderValueBody => 'Папката во која белешката заврши.';
  @override
  String get templateHelpProjectBody =>
      'Папката на проектот во кој се создава белешката; празна надвор од '
      'проект.';
  @override
  String get templateHelpClipboardBody =>
      'Што е на меѓуспој, и селекцијата на уредник кога белешката е '
      'започната од неа.';
  @override
  String get templateHelpIncludeTitle => 'Повторна употреба на дел';
  @override
  String get templateHelpIncludeBody =>
      'Ја вметнува друг шаблон, па десет шаблони може да делат еден '
      'checklist. Се бара прво во папката на шаблони, и .md може да се '
      'изостави. Неговите прашања се придружуваат на истата форма.';
  @override
  String get templateHelpExampleTitle => 'Сè заедно';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ нема шаблон „$path"';
  @override
  String includeCycle(String path) => '⚠ „$path" го вклучува самото себе';
  @override
  String includeTooDeep(String path) =>
      '⚠ „$path" е вгнездено премногу длабоко';
  @override
  String get frontmatterTitle => 'Својства';
  @override
  String get frontmatterPanelTitle => 'Панел со својства';
  @override
  String get frontmatterPanelSubtitle =>
      'Ги прикажува својствата на белешката над неа. Затворен додека '
      'не го отворите.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Панел со својства во изворен режим';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Прикажи го и над изворниот текст, каде што блокот frontmatter '
      'веќе се гледа.';

  @override
  String get convertHtmlOnPasteTitle => 'Претвори го HTML при залепување';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Текстот копиран од веб-страница се залепува како Markdown. '
      'Командата „Залепи како Markdown“ тогаш залепува обичен текст.';
  @override
  String get smartTypographyTitle => 'Паметна типографија';
  @override
  String get smartTypographySubtitle =>
      'При пишување, правите наводници стануваат типографски според '
      'јазикот на белешката, -- станува полуцртичка, --- долга '
      'цртичка, а ... три точки. Никогаш во код, формули или '
      'својства.';
  @override
  String get frontmatterShowRaw => 'Суров YAML';
  @override
  String get frontmatterShowFields => 'Полиња';
  @override
  String get frontmatterAddField => 'Додај својство';
  @override
  String get frontmatterNewField => 'Ново својство';
  @override
  String get frontmatterEditField => 'Уреди својство';
  @override
  String get frontmatterKeyLabel => 'Клуч';
  @override
  String get frontmatterValueLabel => 'Вредност';
  @override
  String get frontmatterTypeLabel => 'Тип';
  @override
  String get frontmatterListHint => 'Оддели ги ставките со запирки';
  @override
  String get frontmatterRemoveField => 'Отстрани својство';
  @override
  String get frontmatterNoFields => 'Нема својства';
  @override
  String get frontmatterKeyUnavailable =>
      'Ова својство веќе постои и не може да се уредува овде.';
  @override
  String get frontmatterTypeText => 'текст';
  @override
  String get frontmatterTypeNumber => 'број';
  @override
  String get frontmatterTypeDate => 'датум';
  @override
  String get frontmatterTypeBoolean => 'логичко';
  @override
  String get frontmatterTypeList => 'список';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter не е прочитан: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter на „$template" не е прочитан, па неговата папка и '
      'име датотека ништо не сториле: $reason';
  @override
  String get templatePickerTitle => 'Одбери шаблон';
  @override
  String templatePickerEmpty(String folder) =>
      'Сè уште нема шаблони. Ставете белешка во $folder/ и ќе стане еден.';

  // Tree actions.
  @override
  String get actionPin => 'Заквакај';
  @override
  String get actionUnpin => 'Откаквај';
  @override
  String get pinToWidget => 'Заквиј на домашен виджет';
  @override
  String get pinnedForWidget =>
      'Заквиено: сега постави го виджетот Белешка на домашниот екран';
  @override
  String get pinWidgetUnavailable =>
      'Виджетите на домашниот екран се достапни на Android';

  @override
  String get widgetOffTodo => 'Задачите се исклучени во оваа библиотека';
  @override
  String get widgetOffStudy => 'Учењето е исклучено во оваа библиотека';
  @override
  String get widgetOffWidgets =>
      'Виджетите на домашниот екран се исклучени во оваа библиотека';
  @override
  String get widgetOpenFeatures => 'Отвори функции';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Прикажи во управувачот на датотеки';
  @override
  String get openInDefaultApp => 'Отвори со стандардната апликација';
  @override
  String get newTab => 'Нов јазичок';
  @override
  String get launcherRecent => 'Неодамнешни белешки';
  @override
  String get openNotesTooltip => 'Отворени белешки';
  @override
  String get closeTabTooltip => 'Затвори';
  @override
  String get openInNewTab => 'Отвори во нов јазичок';
  @override
  String get splitRight => 'Подели десно';
  @override
  String get splitDown => 'Подели надолу';
  @override
  String get moveToOtherPane => 'Премести во другиот панел';
  @override
  String get openBeside => 'Отвори странично';
  @override
  String get actionOpen => 'Отвори';
  @override
  String get revealInTree => 'Прикажи во дрвото';
  @override
  String get closeAllNotes => 'Затвори ги сите';
  @override
  String get tabCloseOthers => 'Затвори ги другите';
  @override
  String get tabCloseToRight => 'Затвори десно';
  @override
  String get copyPathAction => 'Копирај патека';
  @override
  String get copyAsWikilinkAction => 'Копирај како wikilink';
  @override
  String get sidePanelTooltip => 'Прикажи или скриј го страничниот панел';
  @override
  String get historyAllVersions => 'Сите верзии';
  @override
  String get commandPaletteTitle => 'Палета со команди';
  @override
  String get goToNoteTitle => 'Оди на белешка';
  @override
  String get paletteGroupNote => 'Белешка';
  @override
  String get paletteGroupEditor => 'Уредувач';
  @override
  String get paletteGroupView => 'Приказ';
  @override
  String get paletteGroupLibrary => 'Библиотека';
  @override
  String get paletteGroupGoTo => 'Оди на';
  @override
  String get appMenuTooltip => 'Мени';
  @override
  String get appMenuHelp => 'Помош';
  @override
  String get macMenuWindow => 'Прозорец';
  @override
  String get paletteGroupJournal => 'Дневник';
  @override
  String get journalToday => 'Денешен запис';
  @override
  String get journalPrevious => 'Претходен запис';
  @override
  String get journalNext => 'Следен запис';
  @override
  String get commandNeedJournalEntry => 'Потребен е отворен запис од дневникот';
  @override
  String journalCreateAsk(String day) =>
      'Сè уште нема запис за $day. Да се создаде?';
  @override
  String journalTemplateMissing(String path) =>
      'Шаблонот на дневникот $path не можеше да се прочита: записот е '
      'создаден без него.';
  @override
  String get journalIntro =>
      'Една белешка дневно, создадена од шаблон кога тој ден го отвораш прв '
      'пат. Овие поставки патуваат со библиотеката.';
  @override
  String get journalFolderTitle => 'Папка на дневникот';
  @override
  String get journalFolderSubtitle => 'Каде одат записите';
  @override
  String get journalEntryNameTitle => 'Име на записот';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM или M, DD или D за датумот; / создава папка; текстот во '
      "'наводници' останува каков што е";
  @override
  String journalEntryNamePreview(String path) => 'Денешен запис: $path';
  @override
  String get journalEntryNameInvalid =>
      'Потребни се YYYY, месец (MM или M) и ден (DD или D), и ништо што името '
      'на датотека не смее да го содржи';
  @override
  String get journalTemplateTitle => 'Шаблон';
  @override
  String get journalTemplateSubtitle => 'Со што започнува нов запис';
  @override
  String get journalTemplateNone => 'Никој: наслов со датумот';
  @override
  String get journalDayStartTitle => 'Нов ден започнува во';
  @override
  String get journalDayStartSubtitle =>
      'Доцна легнуваш? Во 04:00 ноќта останува на претходниот ден';
  @override
  String get journalRecent => 'Неодамнешни';
  @override
  String journalStreak(int days) => 'Серија во денови: $days';
  @override
  String get journalOnThisDay => 'На овој ден';
  @override
  String get journalWeeklyReview => 'Неделен преглед';
  @override
  String get journalTasksDone => 'Завршени задачи';
  @override
  String get journalWeekEmpty => 'Ништо оваа недела';
  @override
  String get journalNoEntry => 'Нема запис за овој ден';
  @override
  String get journalOpenEntry => 'Отвори';
  @override
  String get journalNewEntry => 'Нов запис во дневникот';
  @override
  String get journalShowCalendar => 'Прикажи го календарот';
  @override
  String get journalFabToday => 'Денешен запис во дневникот';
  @override
  String get journalEvents => 'Настани';
  @override
  String get journalDayEntry => 'Запис за денот';
  @override
  String get journalDayTasks => 'Задачи за денот';
  @override
  String journalWeek(int week) => 'Недела $week';
  @override
  String journalDueOn(String day) => 'Рок $day';
  @override
  String get commandsTitle => 'Команди';
  @override
  String get commandsIntro =>
      'Палетата со команди нуди само команди што може да се извршат таму каде '
      'што сте. Тука се сите, и кога се појавува секоја.';
  @override
  String get commandsKeysNote =>
      'Тука ништо не се менува. Копчињата се оние поставени во делот '
      '„Тастатурски прецици“ и ја следат секоја промена направена таму.';
  @override
  String get commandsOpenShortcuts =>
      'Промени ги копчињата во делот „Тастатурски прецици“';
  @override
  String get commandsChangeKeyTooltip =>
      'Промени во делот „Тастатурски прецици“';
  @override
  String get commandsSubtitle =>
      'Што може да изврши палетата со команди, и кога';
  @override
  String get keyboardShortcutsSubtitle =>
      'Промени ги копчињата на секоја команда';
  @override
  String get commandNeedNone => 'Секогаш достапно';
  @override
  String get commandNeedOpenNote => 'Потребна е отворена белешка';
  @override
  String get commandNeedTextNote => 'Потребна е отворена текстуална белешка';
  @override
  String get commandNeedProseNote => 'Потребна е прозна белешка';
  @override
  String get commandNeedWideWindow => 'Само во широк прозорец';
  @override
  String get commandNeedDesktop => 'Само на компјутер';
  @override
  String get commandNeedNotInZen => 'Не во Зен режим';
  @override
  String get commandNeedZenRoom => 'Компјутер, со белешка отворена во јазиче';
  @override
  String get commandNeedPreview => 'Со вклучен преглед, на текстуална белешка';
  @override
  String get commandNeedTwoEditors => 'Со двата вклучени уредувачи';
  @override
  String get searchBoxLabel => 'Барај или изврши';
  @override
  String get searchCloseTooltip => 'Затвори го пребарувањето';
  @override
  String get paletteAll => 'Сè';
  @override
  String get paletteShowAllBeside => 'Прикажи ги сите резултати настрана';
  @override
  String get paletteShowAll => 'Прикажи ги сите резултати';
  @override
  String paletteNewNote(String text) => 'Нова белешка „$text“';
  @override
  String get paletteFilterFooter => 'tab за филтрирање';
  @override
  String get paletteHint => 'Барај белешки, задачи и команди';
  @override
  String get paletteNoResults => 'Нема совпаѓања';
  @override
  String get paletteCommands => 'Команди';
  @override
  String get paletteNotes => 'Белешки';
  @override
  String get paletteFooter => '↑↓ за движење · ↵ за избор · esc за затворање';
  @override
  String get paletteFooterTouch =>
      'Допрете за да го користите · иглата го држи на врв';
  @override
  String get palettePinned => 'Прикачено';
  @override
  String get palettePin => 'Прикачи';
  @override
  String get paletteUnpin => 'Откачи';
  @override
  String get palettePinFooter => 'alt+P прикачува';
  @override
  String get spellCheckScanning => 'Се проверува белешката…';
  @override
  String get spellCheckAgain => 'Провери повторно';
  @override
  String spellCheckCapped(int count) =>
      'Прикажани се првите $count: поправете неколку, па проверете повторно '
      'за останатите';
  @override
  String get dropHint =>
      'Пуштете Markdown датотеки за да ги отворите или папка за да ја увезете';
  @override
  String get dropNothing =>
      'Работната површина не предаде ниту една датотека при тоа спуштање.';
  @override
  String get importFolderAction => 'Увези';
  @override
  String get notionImportTitle => 'Увези извоз од Notion';
  @override
  String get notionImportFailed => 'Извозот од Notion не можеше да се увезе';
  @override
  String get icsImportTitle => 'Увези настани од .ics датотека';
  @override
  String get icsExportTitle => 'Извези настани како .ics датотека';
  @override
  String icsImported(int count) => 'Увезени настани: $count';
  @override
  String icsDuplicates(int count) => 'Веќе во календарот: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Повторливи настани запишани ден по ден: $events, како $lines настани';
  @override
  String icsUnsupported(int count) =>
      'Повторливи настани само на првиот ден: $count';
  @override
  String icsSkipped(int count) => 'Испуштени: $count';
  @override
  String get icsImportFailed => 'Таа датотека не можеше да се увезе';
  @override
  String icsExported(int count) => 'Извезени настани: $count';
  @override
  String get icsExportAll => 'Сите настани';
  @override
  String get icsExportRange => 'Избери период…';
  @override
  String get icsExportQuestion => 'Кои настани да се извезат?';
  @override
  String dropRejected(String names) =>
      'Тука се отвораат само Markdown датотеки, EPUB книги и папки: $names';
  @override
  String importFolderTitle(String name) => 'Да се увезе „$name“?';
  @override
  String importFolderBody(int count) =>
      'Нејзините Markdown датотеки ($count) се копираат во нова папка на '
      'библиотеката. Пуштената папка останува каква што е.';
  @override
  String importFolderDone(String folder) => 'Увезено во $folder';
  @override
  String importFolderEmpty(String name) => 'Нема Markdown датотеки во $name';
  @override
  String get importFolderSettingsTitle => 'Увези папка';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Нејзините Markdown датотеки ($notes) се копираат, а веб-страниците '
      '($pages) се претвораат во белешки, во нова папка на библиотеката. '
      'Оригиналната папка останува каква што е.';
  @override
  String get importFolderTooLarge => 'Оваа папка е преголема за увоз';
  @override
  String get importFolderFailed => 'Папката не можеше да се увезе';
  @override
  String get importFolderReading => 'Се чита папката…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Увезено во $folder (прескокнати датотеки: $count)';
  @override
  String get epubConvertCommand => 'Претвори EPUB во Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Претвори EPUB во Markdown';
  @override
  String get epubConvertReading => 'Се чита книгата…';
  @override
  String get convertPerChapter => 'Една белешка по поглавје';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Белешки: $notes · папки: $folders';
  @override
  String get convertOneNote => 'Една белешка';
  @override
  String get convertOneNoteDetail => 'Целата книга во една белешка';
  @override
  String get convertInto => 'Во';
  @override
  String get convertTargetNote => 'Markdown белешка';
  @override
  String get convertStart => 'Претвори';
  @override
  String convertProgress(int done, int total) => 'Запишување $done од $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Претворено во $made (белешки: $notes, слики: $pictures)';
  @override
  String get epubConvertProtected =>
      'Оваа книга е заштитена (DRM): нејзиниот текст не може да се претвори';
  @override
  String epubConvertNotABook(String name) => '„$name“ не е читлив EPUB';
  @override
  String get epubConvertTooLarge => 'Оваа книга е преголема за претворање';
  @override
  String get addBookToLibrary => 'Додај во библиотеката';
  @override
  String addBookFailed(String name) =>
      '$name не може да се додаде во библиотеката';
  @override
  String get convertChapterName => 'Поглавје {n}';
  @override
  String get convertOpening => 'Воведни страници';
  @override
  String get convertContents => 'Содржина';
  @override
  String get epubConvertPickTitle => 'Изберете EPUB за претворање';
  @override
  String get htmlConvertCommand => 'Претвори HTML во Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Претвори HTML датотека во Markdown';
  @override
  String get htmlConvertPickTitle => 'Изберете HTML датотека за претворање';
  @override
  String get htmlConvertReading => 'Се чита страницата…';
  @override
  String htmlConvertMany(int count) => 'HTML датотеки: $count';
  @override
  String htmlConvertUnreadable(String name) =>
      '„$name“ не можеше да се прочита';
  @override
  String get htmlConvertTooLarge => 'Оваа страница е преголема за претворање';
  @override
  String get htmlConvertCharset =>
      'Кодирањето на текстот на оваа страница не е поддржано';
  @override
  String get htmlDropTitle => 'Што да се прави со спуштениот HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Направи белешка од страницата, со нејзините слики';
  @override
  String get htmlDropAttach => 'Приложи';
  @override
  String get htmlDropAttachDetail =>
      'Задржи ја датотеката кај отворената белешка, каква што е';
  @override
  String get htmlDropBoth => 'Приложи и претвори';
  @override
  String get htmlDropBothDetail =>
      'Задржи ја датотеката кај отворената '
      'белешка и направи белешка од страницата';
  @override
  String get htmlDropNeedsNote =>
      'За прилог е потребна отворена белешка во библиотеката';
  @override
  String get openFileTitle => 'Отвори датотека';
  @override
  String get outsideFileNote =>
      'Надвор од библиотека: се зачувува каде што е, без индекс, без '
      'историја, врските не се следат';
  @override
  String get typewriterOn => 'Вклучи режим на машина за пишување';
  @override
  String get typewriterOff => 'Исклучи режим на машина за пишување';
  @override
  String get typewriterTitle => 'Режим на машина за пишување';
  @override
  String get formatNoteTitle => 'Средиго Markdown';
  @override
  String get formatNoteDone => 'Белешката е средена.';
  @override
  String get exportTitle => 'Извези';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Надвор од апликацијата';
  @override
  String get exportDestinationOutsideDetail =>
      'Се зачувува каде што ќе изберете, со системскиот дијалог';
  @override
  String get exportDestinationLibrary => 'Во библиотеката';
  @override
  String get exportDestinationLibraryDetail =>
      'Се запишува во папка на оваа библиотека';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Извези „$name“ како $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Извоз';
  @override
  String get pdfPaperTitle => 'Хартија за PDF';
  @override
  String get pdfPaperSubtitle =>
      'Листот на кој се печати извезен PDF, за сите библиотеки';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Извезено во $place';
  @override
  String exportFailed(Object error) => 'Извозот не успеа: $error';
  @override
  String get exportSelectionName => 'Избор';
  @override
  String get exportLibraryTitle => 'Извези библиотека…';
  @override
  String get exportNoteTitle => 'Извези белешка…';
  @override
  String get exportNoteOpenOne => 'Отворете белешка за да ја извезете';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Книга без метаподатоци';
  @override
  String get exportEpubNoIndex =>
      'Оваа папка нема index.md во коренот. Книгата ќе го носи името '
      'на папката и без автор, корица или серија.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md нема frontmatter. Книгата ќе го носи името на папката '
      'и без автор, корица или серија.';
  @override
  String get exportAnyway => 'Сепак извези';
  @override
  String get exportPdfPicture =>
      'PDF е слика од страниците; инсталирајте прелистувач за текст што може '
      'да се избере.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF моторот не успеа ($reason): белешката е нацртана како '
      'слика.';

  @override
  String get exportPdfNoEngineTitle => 'PDF како слика';

  @override
  String get exportPdfNoEngine =>
      'На овој компјутер не е најден прелистувач. Белешката се црта '
      'како слика од страниците: текстот не може да се избере или '
      'пребарува, а долгата белешка трае подолго.';
  @override
  String get lintFixAll => 'Исправи сè';
  @override
  String get lintTooLong => 'Оваа белешка е предолга за да се провери тука.';
  @override
  String get formatNoteAlreadyTidy => 'Белешката веќе беше средена.';
  @override
  String get lintRulesTitle => 'Правила за Markdown';
  @override
  String get lintRulesSubtitle =>
      'Што средува уредувањето: празни редови во списоци, задачи, празни '
      'места по маркерот и кодни блокови.';
  @override
  String get lintRulesReset => 'Врати на стандардно';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Сите $all' : '$on од $all';
  @override
  String get lintRuleTightLists => 'Збиени списоци';
  @override
  String get lintRuleTaskMarker => 'Ознаки за задачи';
  @override
  String get lintRuleListSpacing => 'Празни места во списоци';
  @override
  String get lintRuleClosingFence => 'Затворање на кодот';
  @override
  String get lintRuleFenceLanguage => 'Јазик на кодот';
  @override
  String get lintRuleJoinWrappedItems => 'Спој прекршени ставки од листа';
  @override
  String get lintRuleJoinParagraphLines => 'Спој прекршени пасуси';
  @override
  String get lintRuleSplitParagraphLines => 'Раздели ги редовите во пасуси';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Претвори ги присилните прекини на ред во пасуси';
  @override
  String get tidyOnCloseTitle => 'Средување на Markdown при затворање';
  @override
  String get tidyOnCloseSubtitle =>
      'Кога ќе затворите белешка што сте ја уредувале, нејзиниот Markdown '
      'се средува како со командата „Средиго Markdown“. Белешките поголеми '
      'од 4 МБ остануваат какви што се.';
  @override
  String get typewriterSubtitle =>
      'Редот што го пишувате останува во средината на уредувачот';
  @override
  String get zenMode => 'Зен режим';
  @override
  String get zoomIn => 'Зголеми';
  @override
  String get zoomOut => 'Намали';
  @override
  String get zoomReset => 'Врати ја големината';
  @override
  String get zenModeEnter => 'Влези во зен режим';
  @override
  String get zenModeLeave => 'Излези од зен режим';
  @override
  String get keySpace => 'Празно место';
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
  String get keyArrowDown => 'Долу';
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
  String get shortcutNone => 'Нема кратенка';
  @override
  String get shortcutRestoreDefaults => 'Врати стандардни';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Да се вратат сите кратенки како ги испорачува Niman?';
  @override
  String get shortcutRevert => 'Врати на стандардната';
  @override
  String get shortcutClear => 'Отстрани кратенка';
  @override
  String get shortcutCapturePrompt =>
      'Притиснете ги копчињата. И Esc и Tab се запишуваат: излезете со Откажи.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Додајте Ctrl, Alt или Meta: едно копче само е за пишување.';
  @override
  String get shortcutMove => 'Премести';
  @override
  String get shortcutUseAnyway => 'Сепак користи';
  @override
  String get shortcutUndo => 'Врати';
  @override
  String get shortcutRedo => 'Повтори';
  @override
  String shortcutCaptureTitle(String command) => 'Копчиња за „$command“';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys веќе е на „$other“. Да се премести тука? „$other“ ќе остане без '
      'кратенка.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys е и „$what“ во текстуалните полиња и уредувачот. Таму ќе ја '
      'преземе вашата команда.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys е и „$what“ во текстуалните полиња и уредувачот. Таму ќе ја '
      'преземе ова копче на курсорот.';
  @override
  String get openFileMissing => 'Датотеката на оваа белешка не е на дискот';
  @override
  String get openFileFailed =>
      'Белешката не можеше да се отвори надвор од Niman';
  @override
  String get attachmentUnreadable => 'Оваа датотека не можеше да се прикаже.';
  @override
  String get attachmentMissing => 'Оваа датотека не е на дискот.';
  @override
  String get attachmentOpenFailed =>
      'Датотеката не можеше да се отвори надвор од Niman.';
  @override
  String get pictureEditAction => 'Ротирај и исечи';
  @override
  String get pictureRotateLeft => 'Ротирај налево';
  @override
  String get pictureRotateRight => 'Ротирај надесно';
  @override
  String get pictureSaveCopy => 'Зачувај како копија';
  @override
  String get pictureReplace => 'Замени го оригиналот';
  @override
  String pictureSaved(String name) => 'Зачувано како $name';
  @override
  String get pictureReplaced => 'Заменето. Старата слика е во ѓубрето.';
  @override
  String get pictureEditFailed => 'Сликата не можеше да се зачува.';
  @override
  String get copyPlaceLink => 'Копирај врска до ова место';
  @override
  String get placeLinkCopied => 'Врската е копирана';
  @override
  String pdfPageLabel(String name, int page) => '$name, стр. $page';
  @override
  String get annotationsFolderTitle => 'Папка за анотации';
  @override
  String get annotationsFolderSubtitle => 'Белешки што анотираат PDF или книга';
  @override
  String get captureFolderTitle => 'Папка за веб-зачувувања';
  @override
  String get captureFolderSubtitle =>
      'Веб-страници и цитати зачувани како нови белешки';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Папка за извоз';
  @override
  String get exportOpensInSubtitle =>
      'Каде се отвора дијалогот за зачувување на извозот';
  @override
  String get exportOpensInSystem => 'Каде што го отвора системот';
  @override
  String get exportOpensInLibrary => 'Папката на оваа библиотека';
  @override
  String get annotationNoteSuffix => 'Анотација';
  @override
  String get annotateAction => 'Анотирај';
  @override
  String get annotationCommentHint => 'Вашиот коментар';
  @override
  String get annotationSaved => 'Анотацијата е зачувана';
  @override
  String get annotationOpenNote => 'Отвори белешка';
  @override
  String get annotationFailed => 'Анотацијата не можеше да се зачува';

  @override
  String get bookmarks => 'Обележувачи';

  @override
  String get bookmark => 'Обележувач';

  @override
  String get bookmarkAdd => 'Стави обележувач тука';

  @override
  String get bookmarkRemove => 'Отстрани го обележувачот';

  @override
  String get bookmarkRemoved => 'Обележувачот е отстранет';

  @override
  String get bookmarkFailed => 'Обележувачот не можеше да се зачува';

  @override
  String get bookmarkNeedsLibrary =>
      'Додајте во библиотеката за да чувате обележувачи.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Читај во инкогнито режим';

  @override
  String get incognitoStop => 'Исклучи го инкогнито режимот';

  @override
  String get incognitoOn => 'Инкогнито: местото на читање не се зачувува';

  @override
  String get incognitoTurnOff => 'Исклучи';

  @override
  String get incognitoAsk =>
      'Да се вратите на зачуваното место или да продолжите оттука? Со '
      'продолжување ова станува зачуваното место.';

  @override
  String get incognitoGoBack => 'Назад на зачуваното место';

  @override
  String get incognitoGoOn => 'Продолжи оттука';

  @override
  String get bookmarksFilter => 'Филтрирај обележувачи';

  @override
  String get bookmarksEmpty =>
      'Сè уште нема обележувачи. Копчето за обележувач го чува местото што го '
      'читате.';

  @override
  String get bookmarkRename => 'Преименувај го обележувачот';

  @override
  String get movedToTrash => 'Преместено во корпа';
  @override
  String get movedMessage => 'Преместено';
  @override
  String treeMarkedCount(int count) => 'Избрани: $count';
  @override
  String get holidaysTitle => 'Празници';
  @override
  String get holidaysShownTitle => 'Празнични украси';
  @override
  String get holidaysShownSubtitle =>
      'Цртеж на почетната на празници, никогаш во белешките';
  @override
  String get holidaysMotionTitle => 'Анимација';
  @override
  String get holidaysMotionSubtitle => 'Еднаш дневно, под три секунди';
  @override
  String get holidaysDaysTitle => 'Денови';
  @override
  String get holidaysDaysSubtitle =>
      'На почеток оние на твојот јазик, се избираат еден по еден';
  @override
  String holidaysDaysValue(int on, int all) => '$on од $all';
  @override
  String get holidaysForEveryone => 'За сите';
  @override
  String get holidaysForLanguage => 'За твојот јазик';
  @override
  String get holidaysOthers => 'Други';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Нова година',
    Holiday.valentine => 'Денот на вљубените',
    Holiday.easter => 'Велигден',
    Holiday.bookDay => 'Светски ден на книгата',
    Holiday.halloween => 'Ноќ на вештерките',
    Holiday.christmas => 'Божиќ',
    Holiday.epiphany => 'Богојавление',
    Holiday.lunarNewYear => 'Лунарна Нова година',
    Holiday.carnival => 'Карневал',
    Holiday.firstMarch => 'Први март (мартинка)',
    Holiday.midsummer => 'Ивањден',
    Holiday.diwali => 'Дивали',
    Holiday.saintNicholas => 'Свети Никола',
  };
  @override
  String get treeBoxesTitle => 'Полињата за штиклирање секогаш видливи';
  @override
  String get treeBoxesSubtitle =>
      'Полето за штиклирање на крајот од секој ред во списокот со датотеки го '
      'означува со клик; отворањето белешка ги задржува ознаките. Само на '
      'компјутер.';
  @override
  String get selectRowAction => 'Избери';
  @override
  String get selectAllInFolderAction => 'Избери ги сите датотеки во папката';
  @override
  String get deselectInFolderAction =>
      'Поништи го изборот на датотеките во папката';
  @override
  String get selectionCloseTooltip => 'Поништи го целиот избор';
  @override
  String get deletedMessage => 'Избришано';
  @override
  String deleteForeverConfirm(String name) => '$name ќе биде трајно избришано';

  @override
  String deleteNotesToo(int count) =>
      'Избриши ги и поврзаните белешки ($count)';

  @override
  String get deleteFileOnly => 'Избриши само датотеката';
  @override
  String get chooseDestination => 'Одбери одредиште';
  @override
  String get libraryRoot => 'Корен на библиотека';
  @override
  String moveTitle(String name) => 'Премести $name';
  @override
  String headingLevelLabel(int level) => 'Ниво на наслов $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Сè уште нема брзо белешко. Одберте постојана белешка или креирајте '
      'нова — брзото белешко се отвора тука.';
  @override
  String get quickNoteChooseAction => 'Одбери белешка…';
  @override
  String get quickNoteCreateAction => 'Креирај нова белешка…';
  @override
  String get quickNoteNewTitle => 'Ново брзо белешко';
  @override
  String get quickNotePickerTitle => 'Одбери брзо белешко';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Нова папка';
  @override
  String get folderPickerEmpty => 'Сè уште нема папки';
  @override
  String get folderPickerFilter => 'Филтрирај папки';
  @override
  String get listFolderTitle => 'Папка на листа';
  @override
  String get attachmentsFolderTitle => 'Папка со прилози';

  // Trash (M1).
  @override
  String get trashEmpty => 'Корпата е празна';
  @override
  String get trashFilterHint => 'Филтрирај по име';
  @override
  String get trashNoMatches => 'Нема совпаѓања';
  @override
  String get trashEmptyAction => 'Испразни корпа';
  @override
  String get trashEmptyConfirm =>
      'Ова трајно ги брише сите нешта во папката на корпа, вклучувајќи '
      'предмети што Niman не ги ставил таму.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name ќе биде трајно избришано (без враќање)';
  @override
  String get trashDeletePermanently => 'Избриши трајно';
  @override
  String get trashActionFailed => 'Белешката не можеше да се врати или избрише';
  @override
  String get trashEmptyFailed => 'Корпата не можеше да се испразни';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Отворете папка со Markdown белешки како ваша библиотека';
  @override
  String get openLibraryExisting => 'Отвори постојана';
  @override
  String get openLibraryCreate => 'Креирај нова';
  @override
  String get openLibraryCreateTitle => 'Креирај нова библиотека';
  @override
  String get openLibraryFolderName => 'Име на папка';
  @override
  String get openLibraryChooseFolder => 'Одбери папка на библиотека';
  @override
  String get openLibraryNoneInDocuments =>
      'Тука сè уште нема библиотека: создадете една.';
  @override
  String get openLibraryChooseParent =>
      'Одбери папка во која ќе се креира библиотека';
  @override
  String get openLibraryUnsupported =>
      'Таа папка не се поддржува. Одредете папка на складиштето на '
      'уредникот.';
  @override
  String get indexingTitle => 'Индексирање…';
  @override
  String get indexingPartial =>
      'Индексирањето сè уште трае: резултатите може да се нецелосни.';
  @override
  String indexingCount(int done, int total) => '$done од $total белешки';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Ваши библиотеки';
  @override
  String get libraryUnreachable => 'Недоступна';
  @override
  String get libraryOpenedToday => 'Отворена денес';
  @override
  String get libraryOpenedYesterday => 'Отворена вчера';
  @override
  String libraryOpenedDaysAgo(int days) => 'Отворена пред $days дена';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Отворена на ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Отвори сега';
  @override
  String get switchLibraryTitle => 'Смени библиотека';
  @override
  String get libraryForget => 'Заборави';
  @override
  String libraryForgetTitle(String name) => 'Заборави „$name"?';
  @override
  String get libraryForgetExplained =>
      'Таа оди од овој список. Папката, белешките и поставките на '
      'библиотеката во неа остануваат на мир, и повторно отворање ја '
      'враќа на место.';

  @override
  String get libraryForgetOpenExplained =>
      'Оваа библиотека е отворена сега: прво се затвора, а потоа исчезнува '
      'од списокот. Папката, белешките и поставките на библиотеката во неа '
      'остануваат недопрени, и повторното отворање ја враќа назад.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Дозволи пристап до датотеките';
  @override
  String get storageAccessNeeded =>
      'Niman не може да ги чита вашите белешки без „пристап до сите '
      'датотеки". Дозволете го за да отворите библиотека.';
  @override
  String get storageAccessExplained =>
      'Niman ги чита вашите белешки како обични датотеки, па Android мора '
      'да го дозволи пристап до сите датотеки. Ништо не се качува, и се '
      'чита само папката на библиотеката што ја одбирате.';
  @override
  String folderAccessDenied(Object error) =>
      'Системот не дал пристап до папката: $error';
  @override
  String folderPickFailed(Object error) => 'Не може да се одбере папка: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Патешка на библиотека';
  @override
  String get reindexTitle => 'Повторно индексирај сега';
  @override
  String get reindexDone => 'Повторно индексирано';
  @override
  String get reindexFailed => 'Библиотеката не можеше повторно да се прочита';
  @override
  String get closeLibraryTitle => 'Затвори библиотека';
  @override
  String get exportLogTitle => 'Извези дневник за откланување грешки';
  @override
  String get exportLogSubtitle =>
      'Зачувај ги забележани настани во датотека што ја одбирате';
  @override
  String get exportLogEmpty =>
      'Буферот на дневник за откланување грешки е празен';
  @override
  String get quickNoteUnset => 'Сè уште не е поставено';
  @override
  String exportLogDone(Object target) => 'Дневникот е извезен во $target';
  @override
  String exportLogFailed(Object error) => 'Извозот не успеа: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Не е пронајдено точно совпаѓање на цел збор „$term"';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Заметени $occurrences појави на „$term" во $notes белешки';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped отворени белешки пропуснати)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Нема точно совпаѓање на цел збор „$term"'
      '${only == null ? 'не е пронајдено' : 'пронајдено во $only'}';
  @override
  String get replaceScopeWholeLibrary => 'целата библиотека';
  @override
  String replaceScopeNote(String note) => 'во $note';
  @override
  String replaceScopeNotes(int count) => count % 10 == 1 && count % 100 != 11
      ? 'во $count белешка'
      : 'во $count белешки';
  @override
  String replaceWriteFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? ' ($count белешка не е запишана)'
      : ' ($count белешки не се запишани)';

  // About (issue #80).
  @override
  String get versionTitle => 'Верзија';
  @override
  String get changelogTitle => 'Дневник на промени';
  @override
  String get changelogEmpty => 'Нема достапни записи во дневникот';
  @override
  String get changelogProjectsNotice =>
      'Проектите се во интензивен развој: начинот на кој работат сè уште може '
      'да се промени во следните ажурирања.';

  @override
  String changelogWhatsNew(String version) => 'Ново во верзијата $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Историја';
  @override
  String get noteMenuTooltip => 'Дејства за белешката';
  @override
  String get historyCurrentVersion => 'Тековна верзија';
  @override
  String get historyCurrentSubtitle => 'Белешката каква што е сега';
  @override
  String get historyToday => 'Денес';
  @override
  String get historyYesterday => 'Вчера';
  @override
  String get historyReasonSession => 'пред уредување';
  @override
  String get historyReasonInterval => 'при уредување';
  @override
  String get historyReasonRestore => 'пред враќање';
  @override
  String get historyReasonSync => 'пред синхронизација';
  @override
  String get historyReasonReplace => 'пред замена';
  @override
  String get historyReasonExternal => 'променето надвор од Niman';
  @override
  String get historyReasonUnknown => 'пронајдена';
  @override
  String get historySyncBase => 'основа за синхронизација';
  @override
  String get historyEmpty =>
      'Сè уште нема верзии. Niman зачувува една кога ќе почнете да ја '
      'уредувате белешката, а потоа најмногу една на секои неколку минути '
      'додека пишувате.';
  @override
  String historyKept(int kept, int limit) => 'Зачувани верзии: $kept од $limit';
  @override
  String get historyBaseKept =>
      'Основата за синхронизација се чува и над ограничувањето.';
  @override
  String get historyOff =>
      'Историјата е исклучена за оваа библиотека '
      '(Поставки, Корпа и хронологија).';
  @override
  String get historyKeepAction => 'Задржи ја оваа верзија…';
  @override
  String get historyKeepTitle => 'Задржи ја верзијата како';
  @override
  String historyKeptDone(String name) => 'Задржано како "$name"';
  @override
  String get historyReasonKept => 'задржано рачно';
  @override
  String get historyKeptRelease => 'Престани да задржуваш';
  @override
  String get historyCompareTooltip => 'Спореди две верзии';
  @override
  String get historyCompareAction => 'Спореди';
  @override
  String get historyComparePick => 'Изберете две верзии за споредба';
  @override
  String get historyCompareVersionsSubtitle =>
      'Што се променило од постарата до поновата верзија';
  @override
  String get historyLoadFailed => 'Не може да се прочита историјата';
  @override
  String get historyCompareSubtitle => 'Споредено со тековната верзија';
  @override
  String get historyTabChanges => 'Промени';
  @override
  String get historyTabVersion => 'Верзија';
  @override
  String get historyNoChanges => 'Ист текст како тековната верзија.';
  @override
  String get historyRestoreAction => 'Врати ја оваа верзија';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Да се врати верзијата зачувана $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Тековниот текст прво се зачувува во историјата, па секогаш можете '
      'да се вратите.';
  @override
  String get historyRestoreConfirm => 'Врати';
  @override
  String historyRestored(String when) => 'Вратена е верзијата зачувана $when';
  @override
  String get historyRestoreFailed => 'Не може да се врати верзијата';
  @override
  String get actionUndo => 'Поништи';
  @override
  String diffLineRange(int start, int end) => 'Редови $start–$end';
  @override
  String diffLineSingle(int line) => 'Ред $line';
  @override
  String diffUnchanged(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count непроменет ред'
      : '$count непроменети редови';
  @override
  String get historyTakeHunk => 'Врати овде';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Врати 1 промена' : 'Врати $count промени';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Избраните промени се враќаат на текстот на оваа верзија. Белешката во '
      'сегашната форма прво се чува како верзија, па ова можеш да го поништиш.';
  @override
  String get historyNoteChangedReloaded =>
      'Белешката се смени додека беше тука — споредбата е освежена.';
  @override
  String get historyVersionsTitle => 'Број на зачувани верзии';
  @override
  String get historyVersionsSubtitle => 'За секоја белешка';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Ниедна' : '$count';
  @override
  String get historyIntervalTitle => 'Нова верзија најмногу на секои';
  @override
  String get historyIntervalSubtitle =>
      'Додека пишувате; почнувањето со уредување секогаш зачувува една';
  @override
  String get historyIntervalOff => 'Не се чува ниту една верзија';
  @override
  String historyIntervalValue(int minutes) => '$minutes мин';
  @override
  String get settingsSectionTranscription => 'Транскрипција';
  @override
  String get transcriptionModelTitle => 'Модел';
  @override
  String get transcriptionModelNone => 'Нема';
  @override
  String get transcriptionLanguageTitle => 'Јазик';
  @override
  String get transcriptionLanguageSubtitle =>
      'Јазикот што се зборува во вашите снимки. Да го наведете е попрецизно '
      'од автоматското препознавање.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Како апликацијата ($language)';
  @override
  String get transcriptionLanguageDetect => 'Препознај автоматски';
  @override
  String get transcriptionModelsTitle => 'Модели за транскрипција';
  @override
  String transcriptionModelsUsed(String size) => 'Зафатено $size';
  @override
  String get transcriptionModelsInstalled => 'Преземени';
  @override
  String get transcriptionModelsDownloading => 'Се преземаат';
  @override
  String get transcriptionModelsAvailable => 'Достапни';
  @override
  String get transcriptionModelsFooter =>
      'Моделите остануваат во складиштето на апликацијата на овој уред. Не се '
      'копираат во библиотеката и не се синхронизираат.';
  @override
  String get transcriptionModelDefault => 'Стандарден';
  @override
  String get transcriptionModelSlow => 'Бавен';
  @override
  String get transcriptionModelHintTiny => 'Најбрз, најмалку прецизен';
  @override
  String get transcriptionModelHintBase =>
      'Добра рамнотежа меѓу брзина и прецизност';
  @override
  String get transcriptionModelHintSmall => 'Попрецизен, околу 3× побавен';
  @override
  String get transcriptionModelHintMedium => 'Многу прецизен, бавен на телефон';
  @override
  String get transcriptionModelHintLarge => 'Најпрецизен, бара многу меморија';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Да се избрише моделот $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Ќе се ослободат $size. Моделот можете повторно да го преземете '
      'подоцна.';
  @override
  String get downloadFailed =>
      'Преземањето не успеа. Проверете ја врската и обидете се повторно.';
  @override
  String get actionRetry => 'Обиди се повторно';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Врската е прекината, нов обид…';
  @override
  String downloadPaused(String progress) => 'Паузирано на $progress';
  @override
  String get actionResume => 'Продолжи';
  @override
  String get audioTranscribe => 'Транскрибирај';
  @override
  String get audioTrim => 'Скрати';
  @override
  String get audioTrimWavOnly => 'Може да се скратат само WAV клипови';
  @override
  String get audioTrimFailed => 'Клипот не можеше да се скрати.';
  @override
  String get audioTrimReplaced => 'Заменето. Стариот клип е во ѓубрето.';
  @override
  String get audioTranscriptNote => 'Зачувај го препишаното како белешка';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name веќе постои. Да се замени?';
  @override
  String get audioTranscriptNoteFailed => 'Белешката не можеше да се зачува.';
  @override
  String get audioTranscribeUnsupported => 'На овој уред само WAV снимки';
  @override
  String get transcriptionQueued => 'Во редица';
  @override
  String get transcriptionPreparing => 'Се подготвува звукот…';
  @override
  String transcriptionRunning(int percent) => 'Транскрипција… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Се презема $model · $percent%';
  @override
  String get transcriptionSaved => 'Транскрипцијата е додадена во описот';
  @override
  String get transcriptionNoSpeech => 'Во оваа снимка не е препознаен говор';
  @override
  String get transcriptionFailed => 'Транскрипцијата не успеа';
  @override
  String get transcriptionPickModelTitle => 'Изберете модел';
  @override
  String get transcriptionPickModelBody =>
      'Транскрипцијата се извршува на овој уред и снимката никогаш не се '
      'испраќа. Моделот се презема само еднаш.';
  @override
  String get transcriptionPickModelAction => 'Преземи и транскрибирај';
  @override
  String get transcriptionModelRecommended => 'Препорачано';
  @override
  String get transcriptionExistingTitle => 'Оваа снимка веќе има опис';
  @override
  String get transcriptionExistingBody =>
      'Да се замени со транскрипцијата или транскрипцијата да се додаде '
      'подолу?';
  @override
  String get transcriptionAppend => 'Додај подолу';
  @override
  String get transcriptionReplace => 'Замени';
  @override
  String get settingsSectionSync => 'Синхронизација';
  @override
  String get syncNotConfigured => 'Не е поставена за оваа библиотека';
  @override
  String get syncNeverSynced => 'Никогаш не е синхронизирана';
  @override
  String syncLastSynced(String when) => 'Синхронизирана $when';
  @override
  String get syncRunning => 'Се синхронизира…';
  @override
  String syncScreenSubtitle(String library) => 'Библиотека $library';
  @override
  String get syncUrlLabel => 'Адреса на папката';
  @override
  String get syncUrlRequired => 'Внесете ја адресата на серверот';
  @override
  String get syncUrlHint =>
      'Папката мора да постои. Копирајте ја адресата како што ја '
      'прикажува серверот.';
  @override
  String get syncBackendWebdav => 'WebDAV сервер';
  @override
  String get syncBackendFolder => 'Локална папка';
  @override
  String get syncFolderLabel => 'Папка';
  @override
  String get syncFolderChoose => 'Избери папка…';
  @override
  String get syncFolderHint =>
      'Папка на овој уред што друга алатка ја одржува синхронизирана — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Библиотеката се '
      'синхронизира со неа како со сервер.';
  @override
  String get syncFolderRequired => 'Прво изберете папка';
  @override
  String get syncHttpWarning =>
      'Нешифрирана врска: во ред е преку VPN или во локална '
      'мрежа.';
  @override
  String get syncUserLabel => 'Корисник';
  @override
  String get syncUserHint =>
      'Оставете празно ако серверот не бара податоци за најава.';
  @override
  String get syncPasswordLabel => 'Лозинка';
  @override
  String get syncPasswordHint =>
      'Се чува во складиштето за клучеви на уредот, никогаш во '
      'датотеките на библиотеката.';
  @override
  String get syncPasswordKeepHint =>
      'Оставете празно за да ја задржите зачуваната лозинка.';
  @override
  String get syncShowPassword => 'Прикажи лозинка';
  @override
  String get syncHidePassword => 'Скриј лозинка';
  @override
  String get syncTestAction => 'Тестирај врска';
  @override
  String get syncTesting => 'Се тестира…';
  @override
  String get syncRetargetWarning =>
      'Со нова адреса или корисник, следната синхронизација '
      'почнува од почеток како прва.';
  @override
  String get syncTestOk => 'Врската работи';
  @override
  String get syncModeFull => 'Целосен режим';
  @override
  String get syncModeCompatible => 'Компатибилен режим';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Читање, запишување и бришење';
  @override
  String get syncCapEtags => 'Отпечатоци на датотеки (ETag)';
  @override
  String get syncCapNoEtags => 'Без отпечатоци на датотеки (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Ги споредува големината и датумот; при сомнеж презема '
      'повторно';
  @override
  String get syncCapGuarded => 'Заштитено запишување';
  @override
  String get syncCapUnguarded => 'Незаштитено запишување';
  @override
  String get syncCapUnguardedDetail =>
      'Ја проверува датотеката на серверот непосредно пред '
      'запишување';
  @override
  String get syncCapMove => 'Преименува без повторно качување';
  @override
  String get syncCapNoMove => 'Без преименување на серверот';
  @override
  String get syncCapNoMoveDetail =>
      'Преименувањето станува бришење и ново качување';
  @override
  String get syncCompatibleNote =>
      'Во компатибилен режим синхронизацијата работи исто, со '
      'малку повеќе барања.';
  @override
  String get syncTestInvalidUrl => 'Невалидна адреса';
  @override
  String get syncTestInvalidUrlHint =>
      'Внесете адреса http:// или https://, без корисник и '
      'лозинка во неа.';
  @override
  String get syncTestOffline => 'Серверот не е достапен';
  @override
  String get syncTestOfflineHint =>
      'Дали VPN е вклучен? Адреса 10.x или 192.168.x работи само '
      'од истата мрежа.';
  @override
  String get syncTestAuth => 'Корисникот или лозинката се одбиени';
  @override
  String get syncTestAuthHint => 'Проверете ги, па тестирајте повторно.';
  @override
  String get syncTestNotFound => 'Папката не постои';
  @override
  String get syncTestNotFoundHint =>
      'Создајте ја на серверот или поправете ја адресата.';
  @override
  String get syncTestUnsupported => 'Не е WebDAV папка';
  @override
  String get syncTestUnsupportedHint => 'Серверот одговара, но не како WebDAV.';
  @override
  String get syncTestFailed => 'Тестот не успеа';
  @override
  String get syncSaveFailed =>
      'Поставките не се зачувани: лозинката не можеше да се зачува тука.';
  @override
  String get syncTestCertificate => 'Сертификатот не е доверлив';
  @override
  String get syncTestCertificateHint =>
      'Сертификатот не може да се потврди. Верувајте му само ако неговиот '
      'отпечаток се совпаѓа со тој што го покажува серверот.';
  @override
  String get syncCertTrustTitle => 'Да се верува на овој сертификат?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Сертификатот за $host не може да се потврди.\n\nSHA-256 '
      'отпечаток:\n$fingerprint\n\nВерувајте му само ако е тоа '
      'очекуваниот сертификат. Niman прифаќа само овој сертификат за '
      'оваа дестинација и никој друг.';
  @override
  String get syncCertTrustAction => 'Верувај му на овој сертификат';
  @override
  String get syncCertTrustedTitle => 'Сертификатот е доверен';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Да се заборави овој сертификат?';
  @override
  String get syncCertForgetBody =>
      'Оваа дестинација повторно се проверува против складиштето на '
      'сертификати на уредот и самопотпишан сертификат ќе треба да се потврди '
      'уште еднаш. Ништо друго не се менува.';
  @override
  String get syncCertForgetAction => 'Заборави';
  @override
  String get syncNowAction => 'Синхронизирај сега';
  @override
  String get syncSectionServer => 'Сервер';
  @override
  String get syncServerRow => 'Адреса, корисник и лозинка';
  @override
  String get syncRetestTitle => 'Тестирај го серверот повторно';
  @override
  String syncProbedAgo(String when) => 'Последен тест $when';
  @override
  String get syncDisconnectTitle => 'Исклучи ја оваа библиотека';
  @override
  String get syncDisconnectSubtitle =>
      'Датотеките остануваат тука и на серверот';
  @override
  String get syncDisconnectConfirmTitle => 'Да се исклучи синхронизацијата?';
  @override
  String get syncDisconnectConfirmBody =>
      'Оваа библиотека престанува да се синхронизира на овој '
      'уред. Ниедна датотека не се брише, ни тука ни на '
      'серверот. Ако повторно ја поврзете, првата синхронизација '
      'почнува од почеток.';
  @override
  String get syncDisconnectConfirm => 'Исклучи';
  @override
  String get syncFirstTitle => 'Прва синхронизација';
  @override
  String get syncFirstIntro =>
      'Библиотеката е споредена со папката на серверот:';
  @override
  String get syncFirstUpload => 'За качување';
  @override
  String get syncFirstDownload => 'За преземање';
  @override
  String get syncFirstBoth => 'На двете страни';
  @override
  String get syncFirstBothHint => 'Исти: без пренос. Различни: за решавање';
  @override
  String get syncFirstNoDelete =>
      'Првата синхронизација не брише ништо, ни тука ни на '
      'серверот.';
  @override
  String get syncStartAction => 'Започни';
  @override
  String syncMassTrashTitle(int count) =>
      'Да се преместат датотеки во корпата ($count)?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'На серверот недостасуваат $count од $total синхронизирани '
      'датотеки. Тоа обично значи погрешна адреса, немонтиран '
      'NAS диск или папка испразнета по грешка.';
  @override
  String get syncMassTrashHint =>
      'Ако навистина сте ги избришале на друг уред, потврдете: '
      'тука одат во корпата.';
  @override
  String get syncMassTrashConfirm => 'Премести во корпа';
  @override
  String syncMassDeleteTitle(int count) =>
      'Да се избришат датотеки од серверот ($count)?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Тука недостасуваат $count од $total синхронизирани '
      'датотеки. Ако не сте ги избришале, откажете и проверете '
      'ја папката на библиотеката.';
  @override
  String get syncMassDeleteConfirm => 'Избриши од серверот';
  @override
  String get syncStageConnecting => 'Поврзување со серверот…';
  @override
  String get syncStageComparing => 'Споредување со серверот…';
  @override
  String syncStageApplying(int done, int total) =>
      'Синхронизација · $done од $total';
  @override
  String get syncStatusWarnings => 'Синхронизирана со предупредувања';
  @override
  String syncConflictsHeader(int count) =>
      'Променети тука и на серверот · $count';
  @override
  String get syncConflictHint => 'Ниедна верзија не е допрена';
  @override
  String get syncResolveAction => 'Реши';
  @override
  String syncFailuresHeader(int count) => 'Не се синхронизирани · $count';
  @override
  String get syncFailuresHint => 'Нов обид при следната синхронизација';
  @override
  String get syncAbortAuth => 'Серверот ја одби лозинката';
  @override
  String get syncAbortMissingPassword => 'Нема зачувана лозинка';
  @override
  String get syncAbortOffline => 'Серверот не е достапен';
  @override
  String get syncAbortRemoteMissing => 'Папката на серверот повеќе не постои';
  @override
  String get syncAbortUnsupported => 'Серверот повеќе не работи како WebDAV';
  @override
  String get syncAbortFailed => 'Синхронизацијата не успеа';
  @override
  String get syncAbortNotConfirmed => 'Синхронизацијата е откажана';
  @override
  String get syncAbortNothingTouched =>
      'Ниедна датотека не е допрена. Вашите промени остануваат '
      'тука до следната успешна синхронизација.';
  @override
  String syncLastSuccess(String when) =>
      'Последна успешна синхронизација $when';
  @override
  String get syncNoSuccessYet => 'Сè уште нема успешна синхронизација';
  @override
  String get syncUpdatePasswordAction => 'Ажурирај лозинка';
  @override
  String get syncRetryAction => 'Обиди се повторно';
  @override
  String get syncOpenSettingsAction => 'Поставки';
  @override
  String syncTrashedSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Синхронизирана · $count датотека избришана на друго место '
            'е во корпата'
      : 'Синхронизирана · $count датотеки избришани на друго место '
            'се во корпата';
  @override
  String syncConflictsSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Синхронизирана · $count конфликт за решавање'
      : 'Синхронизирана · $count конфликти за решавање';
  @override
  String get syncShowAction => 'Прикажи';
  @override
  String get syncConflictTitle => 'Реши конфликт';
  @override
  String get syncConflictBinary =>
      'Не е текстуална датотека: изберете која копија да ја '
      'задржите.';
  @override
  String get syncConflictKeepNote =>
      'Копијата што не ја задржувате останува во историјата на '
      'белешката.';
  @override
  String get syncKeepLocal => 'Задржи ја од овој уред';
  @override
  String get syncKeepRemote => 'Задржи ја од серверот';
  @override
  String get syncConflictLoadFailed => 'Не може да се прочитаат двете верзии';
  @override
  String get syncResolveFailed => 'Не може да се реши конфликтот';
  @override
  String get syncResolved => 'Конфликтот е решен';
  @override
  String get syncConflictMoved =>
      'Една од верзиите во меѓувреме се промени: конфликтот е повторно '
      'вчитан, изберете повторно.';
  @override
  String get syncSectionWhen => 'Кога да се синхронизира';
  @override
  String get syncAutoTitle => 'Автоматски';
  @override
  String get syncAutoSubtitle => 'По уредувања, при отворање и на интервали';
  @override
  String get syncIntervalTitle => 'Проверувај го серверот на секои';
  @override
  String get syncIntervalSubtitle => 'Само додека апликацијата е отворена';
  @override
  String get syncIntervalDialogBody =>
      'За да ги гледате промените направени на други уреди додека апликацијата '
      'е отворена. Со „Никогаш“ — само по уредувања и при отворање.';
  @override
  String syncIntervalMinutes(int count) =>
      count % 10 == 1 && count % 100 != 11 ? '$count минута' : '$count минути';
  @override
  String get syncIntervalNever => 'Никогаш';
  @override
  String get syncWifiOnlyTitle => 'Само преку Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Со мобилни податоци синхронизирај само рачно';
  @override
  String syncPendingChanges(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count промена чека'
      : '$count промени чекаат';
  @override
  String syncRetryIn(String wait) => 'нов обид за $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds с';
  @override
  String syncWaitMinutes(int minutes) => '$minutes мин';
  @override
  String get syncWaitingForWifi => 'Се чека Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Се чека врска';
  @override
  String get syncMobileDataHint =>
      '„Синхронизирај сега“ сепак користи мобилни податоци.';
  @override
  String get syncQueueKeptHint =>
      'Промените остануваат тука, дури и ако ја затворите апликацијата, и '
      'заминуваат сами кога серверот ќе одговори.';
  @override
  String get syncAutoPaused => 'Автоматската синхронизација е паузирана';
  @override
  String get syncPausedAuthHint =>
      'Продолжува кога ќе ја ажурирате лозинката или ќе синхронизирате рачно.';
  @override
  String get syncPausedServerHint =>
      'Продолжува кога ќе ја поправите адресата или ќе синхронизирате рачно.';
  @override
  String get syncPausedConfirmHint =>
      '„Синхронизирај сега“ покажува што би било отстрането и прво прашува.';
  @override
  String get syncNeedsConfirmation => 'Се чека вашата потврда';
  @override
  String get syncMergeIntro =>
      'Измените што не се преклопуваат се веќе споени; таму каде што се '
      'преклопуваат, изберете што да задржите.';
  @override
  String get syncMergeClean =>
      'Двете верзии се спојуваат сами: ништо не се преклопува.';
  @override
  String get syncMergeNoBase =>
      'Нема заедничка верзија за спојување: каде и да се разликуваат двете '
      'копии, избирате вие.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Преклопување $index од $total';
  @override
  String get syncMergeFromLocal => 'Од овој уред';
  @override
  String get syncMergeFromRemote => 'Од серверот';
  @override
  String get syncMergeRemovedLines => 'Отстранети редови';
  @override
  String get syncMergeAbsentLines => 'Ги нема во оваа копија';
  @override
  String get syncMergeKeepLocal => 'Моите';
  @override
  String get syncMergeKeepRemote => 'На серверот';
  @override
  String get syncMergeKeepBoth => 'И двете';
  @override
  String get syncMergeSave => 'Зачувај го спојувањето';
  @override
  String get syncMergeKeepWhole => 'Или задржете една цела копија';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Прескокни';
  @override
  String get welcomeNext => 'Следно';
  @override
  String get welcomeBack => 'Назад';
  @override
  String get welcomeStart => 'Почни да пишуваш';
  @override
  String get welcomeClose => 'Затвори';
  @override
  String get welcomeNotesTitle => 'Твоите белешки се датотеки';
  @override
  String get welcomeNotesBody =>
      'Една белешка е една .md датотека, во папки што ги избираш. Без '
      'сметка и без наш формат: твои се и без Niman, а се синхронизираат '
      'со твојот сервер.';
  @override
  String get welcomeModesTitle => 'Пишувај како што сакаш';
  @override
  String get welcomeModesBody =>
      'Гледај ја белешката обликувана додека ја пишуваш или пишувај го '
      'нејзиниот Markdown. Со [[ поврзуваш друга белешка; формулите и '
      'дијаграмите се цртаат сами.';
  @override
  String get welcomeKindsTitle => 'Белешката може да биде и повеќе';
  @override
  String get welcomeKindsBody =>
      'Список за купување, табла, шпил картички, презентација. Се менува '
      'само приказот: датотеката останува белешка.';
  @override
  String get welcomeWorkTitle => 'Фати се за нешто големо';
  @override
  String get welcomeWorkBody =>
      'Проект држи заедно роман, курс, дипломска работа или софтвер. На '
      'табла распоредуваш белешки и слики и ги поврзуваш со стрелки.';
  @override
  String get welcomeReadTitle => 'Читај и учи';
  @override
  String get welcomeReadBody =>
      'PDF-датотеките, книгите и стриповите се отвораат таму каде што '
      'застана читањето. Она што ќе го истакнеш оди во белешка и може да '
      'стане картички за повторување.';
  @override
  String get welcomeDaysTitle => 'Држи ги деновите под око';
  @override
  String get welcomeDaysBody =>
      'Задачи со рокови и потсетници, белешка на ден во дневникот, '
      'настани во календарот. Почетна го собира она што ти треба денес.';
  @override
  String get welcomeQuestionTitle => 'Си пишувал претходно Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Ова само одредува како стартува апликацијата. Секој уредувач '
      'можеш да го вклучиш или исклучиш во Поставки → Уредувач во '
      'секое време.';
  @override
  String get welcomeAnswerNone => 'Никогаш';
  @override
  String get welcomeAnswerNoneHint =>
      'Живиот уредувач, а Markdown изворот не се нуди додека не го '
      'вклучиш.';
  @override
  String get welcomeAnswerSome => 'Малку';
  @override
  String get welcomeAnswerSomeHint =>
      'Живиот уредувач отвора белешки; Markdown изворот е едно '
      'копче подалеку.';
  @override
  String get welcomeAnswerFluent => 'Постојано';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown изворот, како што доаѓа апликацијата.';
  @override
  String get welcomeTourOffer => 'Покажи ми ја апликацијата';
  @override
  String get welcomeTourOfferNote =>
      'Обиколката започнува кога твојата прва библиотека е '
      'отворена, и покажува кон вистинските контроли.';
  @override
  String get welcomeDeckCommand => 'Што знае Niman';
  @override
  String get welcomeTourCommand => 'Направи обиколка';
  @override
  String get tourDone => 'Готово';
  @override
  String get tourOfferTitle => 'Да те прошетам?';
  @override
  String get tourOfferBody =>
      'Неколку чекори низ апликацијата, покажувајќи кон вистинските '
      'контроли. Можеш да застанеш на кој било чекор и подоцна да '
      'продолжиш од палетата со команди.';
  @override
  String get tourOfferYes => 'Покажи ми';
  @override
  String get tourOfferNo => 'Не сега';
  @override
  String get tourTreeTitle => 'Твојата библиотека';
  @override
  String get tourTreeBody =>
      'Ова е папката што ја избра, папка по папка. Сè што ќе '
      'направиш со датотека надвор од Niman се појавува тука во '
      'моментот кога ќе пристигне.';
  @override
  String get tourCreateTitle => 'Создај белешка';
  @override
  String get tourCreateBody =>
      'Белешки, списоци, гласовни белешки, шаблони, папки и брзата '
      'белешка сите почнуваат тука.';
  @override
  String get tourNoteTitle => 'Една белешка истовремено';
  @override
  String get tourNoteBody =>
      'Белешката на екранот; отворените остануваат во картички над '
      'неа, а во широк прозорец покрај неа може да се отвори втор '
      'панел.';
  @override
  String get tourModesTitle => 'Три начини да пишуваш';
  @override
  String get tourModesBody =>
      'Пишувај го Markdown изворот, пишувај го како што се чита, '
      'или читај го — ова копче е по белешка, а поставката на '
      'библиотеката одлучува што се отвора.';
  @override
  String get tourToolbarTitle => 'Лентата со алатки';
  @override
  String get tourToolbarBody =>
      'Форматирање на редот во кој си, и истите дејства со десен '
      'клик. Секоја конструкција што ја чита Niman е во листот за '
      'помош.';
  @override
  String get tourCheatsheetTitle => 'Секоја конструкција, напишана покрај';
  @override
  String get tourCheatsheetBody =>
      'Ова е листот за помош. Секој пример може да се копира, а '
      'Вметни го става во белешката што ја имаш отворено.';
  @override
  String get tourCheatsheetOpen => 'Отвори го';
  @override
  String get tourDockTitle => 'Структура, ознаки, историја';
  @override
  String get tourDockBody =>
      'Структурата на белешката, нејзините ознаки и нејзините '
      'минати верзии, покрај. На телефон менито на белешката ги '
      'отвора истите три.';
  @override
  String get tourLibraryTitle => 'Мени на библиотеката';
  @override
  String get tourLibraryBody =>
      'Твојата библиотека е именувана на почетокот на лентата. Нејзиното '
      'мени отвора друга библиотека, ја прикажува синхронизацијата, '
      'увезува папка и ја затвора оваа.';
  @override
  String get tourPlacesBody =>
      'Почетна, Белешки, Задачи, Дневник, Книги, Учење, Проекти и '
      'Статистика, секое со свое име. Десен клик на едно го отвора '
      'неговото мени: отвори го покрај белешките или скриј го од лентата.';
  @override
  String get tourBarBody =>
      'Четирите места што најчесто ги користиш; ги избираш во Поставки → '
      'Навигација. Останатите се под Повеќе.';
  @override
  String get tourColumnTitle => 'Колона за секое место';
  @override
  String get tourColumnBody =>
      'Покрај белешките, секое место има своја колона: дрвото на Белешки, '
      'прегледите на Задачи, месецот на Дневник, полиците на Книги, '
      'шпиловите на Учење. Притисокот на местото на кое си ја прикажува '
      'или ја крие.';
  @override
  String get tourSearchBody =>
      'Белешки, задачи, команди и поставки во едно пребарување: напиши за '
      'да скокнеш на едно од нив или да го извршиш.';
  @override
  String get tourCreatePhoneBody =>
      'Плусот го отвора листот Ново: белешка, задача, настан, денешен '
      'запис во дневникот и друго. Задржан, го прави она за што е '
      'местото.';
  @override
  String get tourMoreBody =>
      'Местата што лентата ги изоставува, потоа библиотеката — менување, '
      'синхронизација, увоз, корпа — и Поставки.';
  @override
  String get tourNotePhoneBody =>
      'Белешката на екранот. Отворените белешки остануваат отворени: '
      'бројот на нејзината лента го отвора нивниот список.';
  @override
  String welcomePageOf(int page, int of) => '$page од $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Означи вгнездени квадратчиња';
  @override
  String get cascadeChecklistSubtitle =>
      'Означувањето квадратче ги означува и вгнездените под него. '
      'Отстранувањето на ознаката ги остава како се.';
  @override
  String get linkPreviewTitle => 'Преглед на врски';
  @override
  String get linkPreviewSubtitle =>
      'Задржете го покажувачот над врска во приказот за читање или држете '
      'Ctrl (⌘ на Mac) над неа во уредникот за да ја видите белешката на '
      'која упатува во мала картичка. На екран на допир, долго притиснете '
      'врска во приказот за читање.';
  @override
  String get linkPreviewOpen => 'Отвори';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Повторно изгради го индексот';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Дали мислевте $fix?';
  @override
  String get templateHintNoFix =>
      'Не се предлага исправка — текстот останува како што е напишан.';
  @override
  String get templateHintFixAction => 'Исправи';
  @override
  String get templateHintDismissAction => 'Одбаци';
  @override
  String templateProblems(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count проблем во овој шаблон'
      : '$count проблеми во овој шаблон';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Наслови во $named';
  @override
  String wikilinkBlocksIn(String named) => 'Блокови во $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Наслови во целата библиотека';
  @override
  String get wikilinkBlocksEverywhere => 'Блокови во целата библиотека';
  @override
  String wikilinkPlacesIn(String named) => 'Места во $named';
  @override
  String get wikilinkThisNote => 'оваа белешка';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ниту еден наслов не се совпаѓа со „$query".';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ниту еден блок не се совпаѓа со „$query".';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ниту една белешка не се совпаѓа со „$query".';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Ниедна датотека не одговара на „$query“.';
  @override
  String get wikilinkNoHeading => 'оваа белешка нема наслов со тоа име';
  @override
  String get wikilinkNoBlock => 'оваа белешка нема блок со тој ИД';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ниту една белешка во библиотеката нема таков наслов';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ниту една белешка во библиотеката нема блок со тој ИД';
  @override
  String get wikilinkNoNote =>
      'ништо во библиотеката го нема тоа име или алијас';
  @override
  String wikilinkAlias(String alias) => 'алијас $alias';
  @override
  String get wikilinkBookNote =>
      'Страницата се избира, не се именува од список: внесете го нејзиниот '
      'број.';
  @override
  String get wikilinkFooterMove => 'помести';
  @override
  String get wikilinkFooterOr => 'или';
  @override
  String get wikilinkFooterInsert => 'вметни';
  @override
  String get wikilinkFooterClose => 'затвори';
  @override
  String get suggesterPageHint => 'внесете број';
  @override
  String get suggesterChapterHint => 'именувајте датотека во книгата';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'отворени загради без затворање: ништо не го затвора ова место за замена';
  @override
  String get templateProblemEmptyPlaceholder =>
      'празно место за замена: нема име помеѓу заградите';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'непознато место за замена „$name"';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name" нема ознака: ништо не прашува, а местото за замена останува на '
      'место';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name" нема име: ништо не брои, а местото за замена останува на место';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name" не прима филтри: кацачкото не се поставува, а местото за замена '
      'останува на место';
  @override
  String get templateProblemUnclosedQuote =>
      'незатворен наводник во форматот на датумот: сè по него се чита како '
      'обичен текст';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'непознат токен за датум „$token"';
  @override
  String get templateProblemEmptyFilter => 'празен филтер: нема име по „|"';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter" поместува датум: поместување примаат само $formats, и тоа '
      'само '
      'пред кој било друг филтер';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter" не е поместување на датум: поместувањето се број и единица, '
      'како „+7d" или „-1w"';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter" се прицврстува на $units, а не на „$unit"';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter" бара број за својата ширина, а „$argument" не е број';
  @override
  String templateProblemUnknownFilter(String name) => 'непознат филтер „$name"';
  @override
  String get diagramTitle => 'Дијаграм';

  @override
  String get fullScreen => 'Целосен екран';
  @override
  String get commandInsertDiagram => 'Вметни дијаграм…';

  @override
  String get toolbarDiagram => 'Дијаграм';

  @override
  String diagramAllKinds(int count) => 'Сите видови ($count)';

  @override
  String get diagramCommonKinds => 'Вообичаени видови';

  @override
  String diagramOpensBuilder(String kind) => '$kind, отвора помошник';

  @override
  String diagramInsertsStarter(String kind) => '$kind, вметнува почетен пример';

  @override
  String get diagramKindFlowchart => 'Дијаграм на тек';

  @override
  String get diagramHintFlowchart => 'Чекори и одлуки';

  @override
  String get diagramKindSequence => 'Секвенца';

  @override
  String get diagramHintSequence => 'Пораки по ред';

  @override
  String get diagramKindPie => 'Кружен дијаграм';

  @override
  String get diagramHintPie => 'Делови од целина';

  @override
  String get diagramKindGantt => 'Гант';

  @override
  String get diagramHintGantt => 'Задачи по датуми';

  @override
  String get diagramKindMindMap => 'Ментална мапа';

  @override
  String get diagramHintMindMap => 'Идеи околу корен';

  @override
  String get diagramKindTimeline => 'Временска линија';

  @override
  String get diagramHintTimeline => 'Настани по ред';

  @override
  String get diagramKindClass => 'Класи';

  @override
  String get diagramHintClass => 'Типови и односи';

  @override
  String get diagramKindState => 'Состојби';

  @override
  String get diagramHintState => 'Состојби и премини';

  @override
  String get diagramKindEr => 'Ентитет-врска';

  @override
  String get diagramHintEr => 'Ентитети и врски';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Луѓе и системи';

  @override
  String get diagramKindRequirement => 'Барања';

  @override
  String get diagramHintRequirement => 'Потреби и исполнување';

  @override
  String get diagramKindJourney => 'Кориснички пат';

  @override
  String get diagramHintJourney => 'Како помина задачата';

  @override
  String get diagramKindGitGraph => 'Git график';

  @override
  String get diagramHintGitGraph => 'Гранки и комити';

  @override
  String get diagramKindKanban => 'Канбан';

  @override
  String get diagramHintKanban => 'Картички во колони';

  @override
  String get diagramKindQuadrant => 'Квадрант';

  @override
  String get diagramHintQuadrant => 'Точки на две оски';

  @override
  String get diagramKindXyChart => 'XY дијаграм';

  @override
  String get diagramHintXyChart => 'Столбови и линии';

  @override
  String get diagramKindSankey => 'Санки';

  @override
  String get diagramHintSankey => 'Текови меѓу јазли';

  @override
  String get diagramKindBlock => 'Блокови';

  @override
  String get diagramHintBlock => 'Блокови на мрежа';

  @override
  String get diagramKindPacket => 'Пакет';

  @override
  String get diagramHintPacket => 'Полиња по битови';

  @override
  String get diagramKindRadar => 'Радар';

  @override
  String get diagramHintRadar => 'Криви по оски';

  @override
  String get diagramKindTreemap => 'Дрвовидна мапа';

  @override
  String get diagramHintTreemap => 'Дрво како површини';

  @override
  String get diagramKindArchitecture => 'Архитектура';

  @override
  String get diagramHintArchitecture => 'Услуги и врски';

  @override
  String get commandExpandSelection => 'Прошири избор';

  @override
  String get commandShrinkSelection => 'Намали избор';

  @override
  String get commandGoToHeading => 'Оди до наслов';

  @override
  String get commandGoToLine => 'Оди до ред';

  @override
  String get commandNextHeading => 'Следен наслов';

  @override
  String get commandPreviousHeading => 'Претходен наслов';

  @override
  String get commandToggleFold => 'Собери или рашири';

  @override
  String get commandFoldAll => 'Собери сè';

  @override
  String get commandUnfoldAll => 'Рашири сè';

  @override
  String goToLineHint(int line, int lines) =>
      'Ред $line од $lines. Внесете број на ред или ред:колона.';

  @override
  String get commandInsertTemplate => 'Вметни шаблон';
  @override
  String get commandInsertColumns => 'Вметни колони';

  @override
  String get commandInsertEisenhower => 'Вметни матрица на Ајзенхауер';

  @override
  String get eisenhowerMatrix => 'Матрица на Ајзенхауер';

  @override
  String get commandInsertMindMap => 'Вметни ментална мапа';

  @override
  String get commandConvertListToMindMap => 'Претвори листа во ментална мапа';
  @override
  String get commandMoveLineUp => 'Премести ред нагоре';
  @override
  String get commandMoveLineDown => 'Премести ред надолу';
  @override
  String get commandDuplicateLineUp => 'Дуплирај ред нагоре';
  @override
  String get commandDuplicateLineDown => 'Дуплирај ред надолу';
  @override
  String get commandDeleteLine => 'Избриши ред';
  @override
  String get commandInsertLineBelow => 'Вметни ред подолу';
  @override
  String get commandInsertLineAbove => 'Вметни ред погоре';
  @override
  String get commandSelectLine => 'Избери ред';

  @override
  String get commandFormatTable => 'Форматирај ја табелата';
  @override
  String get commandGoToMatchingBracket => 'Оди до соодветната заграда';
  @override
  String get commandToggleComment => 'Вклучи/исклучи коментар';
  @override
  String get commandJoinLines => 'Спој ги редовите';
  @override
  String get commandUpperCase => 'Претвори во големи букви';
  @override
  String get commandLowerCase => 'Претвори во мали букви';
  @override
  String get commandTitleCase => 'Претвори во големи почетни букви';
  @override
  String get commandSortLinesAscending => 'Подреди ги редовите растечки';
  @override
  String get commandSortLinesDescending => 'Подреди ги редовите опаѓачки';
  @override
  String get toolMindMapSubtitle =>
      'Ја заменува листата на курсорот со ментална мапа';

  @override
  String get toolMindMapNeedsList => 'Курсорот не е во листа';

  @override
  String get toolEisenhowerSubtitle => 'Мрежа на итни и важни задачи';

  @override
  String get eisenhowerUrgent => 'Итно';

  @override
  String get eisenhowerNotUrgent => 'Не е итно';

  @override
  String get eisenhowerImportant => 'Важно';

  @override
  String get eisenhowerNotImportant => 'Не е важно';

  @override
  String get toolNeedsEditor => 'Белешката не е отворена во уредувачот';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Препознавање текст';

  @override
  String get ocrIntro =>
      'Го чита текстот од скенирани PDF-документи и слики во '
      'белешка до нив. Сè работи на овој уред: механизмот и секој '
      'јазик се преземаат еднаш, кога првпат ќе затребаат.';

  @override
  String get ocrEngineTitle => 'Механизам';

  @override
  String get ocrEngineSystem => 'Системска библиотека';

  @override
  String get ocrEngineBundled => 'Вклучен во апликацијата';

  @override
  String get ocrEngineUnavailable => 'Нема механизам за овој уред';

  @override
  String get ocrEngineDeleteTitle => 'Да се избрише механизмот?';

  @override
  String get ocrQualityTitle => 'Квалитет';

  @override
  String get ocrQualityFast => 'Брз';

  @override
  String get ocrQualityBest => 'Најдобар';

  @override
  String get ocrQualityHint =>
      'Брз: 1–4 MB по јазик, брз на секој уред. Најдобар: 10–15 MB '
      'по јазик, подобар кај тешки скенирања, два до три пати '
      'побавен. Секој квалитет има свои јазици.';

  @override
  String get ocrLanguageTitle => 'Стандарден јазик';

  @override
  String get ocrAlsoTitle => 'Втор јазик';

  @override
  String get ocrAlsoSubtitle => 'За страници што мешаат два јазика';

  @override
  String get ocrAlsoNone => 'Ниту еден';

  @override
  String ocrOnDevice(String size) => 'На овој уред · $size';

  @override
  String get ocrOtherLanguages => 'Други јазици';

  @override
  String ocrSearchLanguages(int count) => 'Пребарај меѓу $count јазици';

  @override
  String get ocrLanguageDefault => 'Стандарден';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Да се избрише $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Ќе се ослободат $size. Датотеката повторно ќе се преземе '
      'кога препознавањето текст ќе ја побара.';

  @override
  String get ocrRecognizeAction => 'Препознај текст';

  @override
  String get ocrPagesTitle => 'Страници';

  @override
  String ocrPagesAll(int count) => 'Сите ($count)';

  @override
  String ocrPagesThis(int page) => 'Оваа страница ($page)';

  @override
  String get ocrPagesFrom => 'Од';

  @override
  String get ocrPagesTo => 'до';

  @override
  String get ocrSavedAs => 'Се зачувува како';

  @override
  String get ocrSavedAsHint =>
      'Белешка до датотеката, по еден дел за страница. '
      'Пребарувањето ја наоѓа како секоја белешка.';

  @override
  String get ocrPdfHasText =>
      'Овој PDF веќе содржи текст: можеби не треба да се препознава.';

  @override
  String ocrNeedsDownload(String size) => 'Прво, преземање од $size';

  @override
  String get ocrNeedsDownloadHint => 'Само еднаш: потоа работи без мрежа.';

  @override
  String get ocrDownloadAndRecognize => 'Преземи и препознај';

  @override
  String ocrRecognizing(int page, int total) =>
      'Препознавање стр. $page од $total';

  @override
  String get ocrPreparing => 'Се презема она што му треба на препознавањето…';

  @override
  String ocrRecognized(int words) => 'Текстот е препознаен · зборови: $words';

  @override
  String get ocrOpenText => 'Отвори го текстот';

  @override
  String get ocrFailed => 'Препознавањето текст не успеа';

  @override
  String get commandNeedOcrFile => 'Потребен е PDF или слика на екранот';

  @override
  String get ocrTextTitle => 'Текст';

  @override
  String get ocrScanTitle => 'Скен';

  @override
  String get ocrOpenAsNote => 'Отвори како белешка';

  @override
  String get ocrShowText => 'Прикажи го текстот';

  @override
  String get ocrHideText => 'Скриј го текстот';

  @override
  String get ocrCopyText => 'Копирај';
  @override
  String get ocrAreaTitle => 'Препознаен текст';
  @override
  String get ocrAreaAction => 'Текст од област';
  @override
  String get ocrAreaNothing => 'Не е пронајден текст.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'стр. $page: редови без место на скенот: $lines. Белешките '
      'таму се врзуваат за целата страница.';

  @override
  String ocrRecognizeAgain(int page) => 'Повторно препознај стр. $page';

  @override
  String get captureWebPage => 'Зачувај веб-страница';

  @override
  String get capturePageField => 'Страница';

  @override
  String get captureFromClipboard => 'Земено од таблата со исечоци.';

  @override
  String get captureInvalidUrl =>
      'Веб-адресата започнува со http:// или https://.';

  @override
  String get captureRead => 'Прочитај';

  @override
  String get captureDownloading => 'Се презема…';

  @override
  String captureDownloaded(String size) => 'Преземено · $size';

  @override
  String captureFewWords(int words) => 'Пронајдени се само $words зборови';

  @override
  String get captureRunningBrowser => 'Страницата се извршува во прелистувач…';

  @override
  String get captureBrowserPrivacy =>
      'Прелистувачот работи скриено, со сопствен профил што потоа се брише: '
      'вашиот прелистувач и неговите најавувања не се допираат.';

  @override
  String get captureReadInBrowser =>
      'Прочитано откако страницата се изврши во прелистувач';

  @override
  String get captureNoArticle =>
      'Не е пронајдена статија: белешката ги задржува насловот, описот и '
      'врската.';

  @override
  String get captureTitleField => 'Наслов';

  @override
  String get captureFolderField => 'Папка';

  @override
  String get captureAddTag => 'Додај ознака';

  @override
  String get capturePreview => 'Преглед';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words зборови · $minutes мин';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Преземи ги сликите ($count) во $folder/';

  @override
  String get captureRemoved => 'Отстрането';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Скрипти: $scripts, стилови: $styles';

  @override
  String get captureRemovedMenu => 'Навигациското мени';

  @override
  String get captureRemovedBanner => 'Банер за колачиња';

  @override
  String captureRemovedAround(int words) =>
      'Остатокот од страницата · $words зборови';

  @override
  String get captureSaveNote => 'Зачувај белешка';

  @override
  String get captureSaving => 'Се зачувува…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman не можеше да ја прочита оваа страница: го прикажува текстот '
      'само по најавување или скрипта што не можеше да се изврши. [Отворете '
      'ја врската](<$url>) за да ја прочитате.';

  @override
  String get captureFailScheme =>
      'Може да се зачуваат само http и https страници.';

  @override
  String get captureFailRedirects => 'Страницата пренасочува премногу пати.';

  @override
  String get captureFailTimeout => 'Страницата не одговори навреме.';

  @override
  String get captureFailTooLarge => 'Страницата е поголема од 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Ова не е веб-страница: датотека, PDF или слика.';

  @override
  String captureFailStatus(String code) => 'Сајтот одговори со грешка ($code).';

  @override
  String get captureFailNetwork =>
      'Страницата не е достапна: проверете ја врската.';

  @override
  String get captureDropHint => 'Пуштете за да ја зачувате оваа страница';

  @override
  String get captureDropDetail => 'Со неа се отвора прозорецот за зачувување.';

  @override
  String get captureSaveToNiman => 'Зачувај во Niman';

  @override
  String get captureBackgroundHint =>
      'Се враќате во прелистувачот; известување ќе ви каже кога белешката е '
      'готова.';

  @override
  String get captureAppendToNote => 'Додај во белешка';

  @override
  String get captureAppend => 'Додај';

  @override
  String captureReadingHost(String host) => 'Се чита $host…';

  @override
  String captureSavedTitle(String title) => 'Зачувано: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words зборови · $images слики';

  @override
  String get captureSavedUnreadable => 'Зачувано без статијата';

  @override
  String captureUnreadableBody(String host) =>
      '$host не можеше да се прочита: задржани се насловот, описот и врската';

  @override
  String captureQuoteAdded(String note) => 'Цитатот е додаден во $note';

  @override
  String captureQuoteFrom(String title) => 'од „$title“';

  @override
  String captureFailedTitle(String host) => '$host не можеше да се зачува';

  @override
  String get captureShowFolder => 'Прикажи папка';

  @override
  String get captureOpen => 'Отвори';

  @override
  String get captureQuote => 'Цитат';

  @override
  String captureNewNoteIn(String folder) => 'Нова белешка во $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Преземи ги сликите во $folder/';

  @override
  String get highlightAction => 'Истакни';

  @override
  String get highlightMark => 'Истакнување';
  @override
  String get gatherHighlightsAction => 'Собери ги истакнатите делови';
  @override
  String get gatherHighlightsEmpty =>
      'Сè уште ништо не е истакнато или коментирано.';
  @override
  String get gatherHighlightsKeep => 'Задржи во белешката со анотации';
  @override
  String get gatherHighlightsKept => 'Зачувано во белешката со анотации.';
  @override
  String get gatherHighlightsHeading => 'Истакнати делови';

  @override
  String get highlightRemove => 'Отстрани истакнување';

  @override
  String get highlightFailed => 'Истакнувањето не можеше да се зачува';

  @override
  String get highlightYellow => 'Жолта';

  @override
  String get highlightGreen => 'Зелена';

  @override
  String get highlightBlue => 'Сина';

  @override
  String get highlightPink => 'Розова';

  @override
  String get selectionListen => 'Слушај';

  @override
  String get highlightInYellow => 'Истакни со жолта';

  @override
  String get highlightInGreen => 'Истакни со зелена';

  @override
  String get highlightInBlue => 'Истакни со сина';

  @override
  String get highlightInPink => 'Истакни со розова';

  @override
  String get otherApps => 'Други апликации';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Преведувачи, асистенти, пребарување: 1 апликација'
      : 'Преведувачи, асистенти, пребарување: $count апликации';

  @override
  String get otherAppsPinned => 'Прикачени';

  @override
  String get otherAppsAll => 'Сите';

  @override
  String get otherAppsPinHint =>
      'Шпенадлата ја става апликацијата на првиот лист, над „Други апликации“.';

  @override
  String otherAppsFailed(String app) => '$app не можеше да го преземе текстот';

  @override
  String get otherAppsBack => 'Назад на Повеќе';

  @override
  String get highlightCopy => 'Копирај';

  @override
  String get pasteAsMarkdown => 'Залепи како Markdown';

  @override
  String get pastedAsTable => 'Залепено како табела';

  @override
  String get pastedAsLink => 'Залепено како врска';

  @override
  String get pasteAsText => 'Залепи како текст';

  @override
  String attachFailed(String name) => '$name не може да се прикачи';

  @override
  String get pastedAsMarkdown => 'Залепено како Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Залепено како Markdown · со врска до $host';

  @override
  String get settingsAreaNavigation => 'Навигација';

  @override
  String get navigationIntro =>
      'Повлечете место таму каде што го сакате; скриеното останува во '
      'палетата со команди. На компјутер колоната лево ги прикажува сите '
      'освен скриените, по овој редослед.';

  @override
  String get navigationScopeLibrary => 'Оваа библиотека';

  @override
  String get navigationScopeDevice => 'Само на овој уред';

  @override
  String get tabMore => 'Повеќе';
  @override
  String get navigationPhoneBar => 'Лента на телефонот';
  @override
  String get navigationSectionBar => 'Во лентата';
  @override
  String get navigationSectionMore => 'Под „Повеќе“';
  @override
  String get navigationSectionHidden => 'Скриени';
  @override
  String get navigationNothingHidden => 'Ништо не е скриено';
  @override
  String get navigationMoveToBar => 'Премести во лентата';
  @override
  String get navigationMoveUnderMore => 'Премести под „Повеќе“';
  @override
  String get navigationBarFull =>
      'Во лентата има четири места: прво извадете едно';
  @override
  String get navigationLastInBar => 'Едно место секогаш останува во лентата';
  @override
  String navigationNotInBar(String place) =>
      '$place не може да биде во лентата';
  @override
  String backToPlace(String place) => 'назад кон $place';
  @override
  String get morePlaces => 'Места';
  @override
  String get moreImportConvert => 'Увоз и претворање';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 конфликт' : '$count конфликти';
  @override
  String get navigationAlwaysShown => 'Секогаш прикажано';
  @override
  String get featuresTitle => 'Функции';
  @override
  String get featureOffInFeatures => 'Исклучено во Функции';
  @override
  String get featureOffInLibrary => 'Исклучено во оваа библиотека';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Исклучено во оваа библиотека: $feature';
  @override
  String get featureNameSearch => 'Пребарување';
  @override
  String get featureNameQuickNote => 'Брза белешка';
  @override
  String get featureNameTemplates => 'Шаблони';
  @override
  String get featureNameCapture => 'Зачувување веб-страници';
  @override
  String get featureNameTodo => 'Задачи и потсетници';
  @override
  String get featureNameJournal => 'Дневник';
  @override
  String get featureNameCalendar => 'Календар';
  @override
  String get featureNameLists => 'Листи';
  @override
  String get featureNameShopping => 'Листи за купување';
  @override
  String get featureNameAudio => 'Гласовни белешки';
  @override
  String get featureNameTranscription => 'Транскрипција';
  @override
  String get featureNameSlides => 'Презентации';
  @override
  String get featureNameFlashcards => 'Картички и учење';
  @override
  String get featureNameReaders => 'Читачи за PDF, EPUB и стрипови';
  @override
  String get featureNameAnnotations => 'Анотации';
  @override
  String get featureNameOcr => 'Препознавање текст';
  @override
  String get featureNameHome => 'Почетна';
  @override
  String get featureNameWidgets => 'Виџети на почетниот екран';
  @override
  String get featuresDescription =>
      'Што користи оваа библиотека. Исклучувањето не брише ништо од вашите '
      'датотеки.';
  @override
  String get featuresPresetLabel => 'Шаблон';
  @override
  String get featurePresetEverything => 'Сè';
  @override
  String get featurePresetWriting => 'Пишување';
  @override
  String get featurePresetNotesOnly => 'Само белешки';
  @override
  String get featurePresetTasks => 'Задачи и дневник';
  @override
  String get featurePresetCustom => 'Прилагодено';
  @override
  String get featurePresetEverythingHint => 'целата апликација';
  @override
  String get featurePresetWritingHint =>
      'белешки, пребарување, шаблони, читачи';
  @override
  String get featurePresetNotesOnlyHint => 'белешки, пребарување, врски';
  @override
  String get featurePresetTasksHint => 'задачи, дневник, календар, Почетна';
  @override
  String get featuresSectionFinding => 'Барање и пишување';
  @override
  String get featuresSectionPlanning => 'Планирање';
  @override
  String get featuresSectionKinds => 'Видови белешки';
  @override
  String get featuresSectionReading => 'Читање';
  @override
  String get featuresSectionAround => 'Околу апликацијата';
  @override
  String featureNeeds(String feature) => 'Бара: $feature';
  @override
  String get featureAboutSearch => 'Наоѓа зборови во сите белешки';
  @override
  String get featureAboutQuickNote => 'Една белешка секогаш при рака';
  @override
  String get featureAboutTemplates =>
      'Нови белешки кои почнуваат веќе пополнети';
  @override
  String get featureAboutCapture =>
      'Зачувува веб-страници и цитати како белешки';
  @override
  String get featureAboutTodo => 'Работи за вршење во todo.txt, со потсетници';
  @override
  String get featureAboutJournal => 'Една белешка дневно';
  @override
  String get featureAboutCalendar => 'Настани во calendar.txt, со потсетници';
  @override
  String get featureAboutLists => 'Белешки со ставки за штиклирање';
  @override
  String get featureAboutShopping => 'Што да купите и колку';
  @override
  String get featureAboutAudio => 'Гласовни снимки во белешка';
  @override
  String get featureAboutTranscription =>
      'Ги претвора гласовните снимки во текст';
  @override
  String get featureAboutSlides => 'Белешки прикажани како презентација';
  @override
  String get featureAboutFlashcards =>
      'Картички со прашање и одговор, за учење напамет';
  @override
  String get featureAboutKanban =>
      'Картички што преминуваат од колона во колона како што напредува '
      'работата';
  @override
  String get featureAboutReaders => 'Отвора PDF, книги и стрипови во Niman';
  @override
  String get featureAboutAnnotations =>
      'Истакнувања и коментари на она што го читате';
  @override
  String get featureAboutCatalogs => 'Наоѓа и презема книги од онлајн каталози';
  @override
  String get featureAboutOcr => 'Го чита текстот на слики и скенирани страници';
  @override
  String get featureAboutHome =>
      'Почетна страница со плочките што ќе ги изберете';
  @override
  String get featureAboutWidgets =>
      'Вашите задачи и белешки на почетниот екран на телефонот';
  @override
  String get featureOffSearch =>
      'Исклучено: нема екран ни команди за пребарување';
  @override
  String get featureOffQuickNote =>
      'Исклучено: споделениот текст оди наместо тоа во: Увези';
  @override
  String get featureOffTemplates =>
      'Исклучено: новите белешки и записи во дневникот почнуваат со '
      'стандардната содржина';
  @override
  String get featureOffCapture =>
      'Исклучено: нема зачувување страници; врските остануваат обични врски';
  @override
  String get featureOffTodo =>
      'Исклучено: todo.txt останува обична датотека; нема потсетници';
  @override
  String get featureOffJournal =>
      'Исклучено: записите остануваат обични белешки';
  @override
  String get featureOffCalendar =>
      'Исклучено: calendar.txt останува обична датотека; нема потсетници за '
      'настани';
  @override
  String get featureOffKind => 'Исклучено: се отвораат како обични белешки';
  @override
  String get featureOffTranscription =>
      'Исклучено: нема дејство за препишување; гласовните белешки и понатаму '
      'може да се снимаат и пуштаат';
  @override
  String get featureOffReaders =>
      'Исклучено: се отвораат во системската апликација';
  @override
  String get featureOffAnnotations =>
      'Исклучено: нема истакнувања ни ознаки; веќе направените белешки '
      'остануваат';
  @override
  String get featureOffOcr =>
      'Исклучено: нема скенирање; веќе прочитаниот текст останува';
  @override
  String get featureOffHome => 'Исклучено: нема екран ни плочки Почетна';
  @override
  String get featureOffWidgets =>
      'Исклучено: виџетите покажуваат дека ова е исклучено';
  @override
  String get featuresIntroTitle => 'Изберете што користи оваа библиотека';
  @override
  String get featuresIntroBody =>
      'Niman сега ви дозволува да изберете што користи оваа библиотека. Сè е '
      'вклучено; исклучете го она што не ви треба. Може да го промените '
      'подоцна во: Поставки → Функции.';
  @override
  String get featuresIntroDone => 'Готово';
  @override
  String get featuresCreatedTitle => 'За што служи оваа библиотека?';
  @override
  String get featuresCreatedBody =>
      'Изберете почеток. Ги поставува само прекинувачите подолу; кој било од '
      'нив можете да го промените, сега или подоцна во: Поставки → Функции.';
  @override
  String get featuresShowIntroTitle => 'Прикажи го овој вовед повторно';
  @override
  String get featuresShowIntroBody =>
      'Картичката што го објаснува овој екран. Не менува ниту еден прекинувач.';
  @override
  String get featuresShowIntroAction => 'Прикажи';
  @override
  String featuresRemindersCancelled(int count) => 'Откажани потсетници: $count';
  @override
  String get navigationStart => 'Се отвора на';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden е скриено: апликацијата се отвора на $start.';

  @override
  String get newSlidesTitle => 'Нова презентација';

  @override
  String get newSlidesDefault => 'Моја презентација';

  @override
  String get showSlidesTooltip => 'Прикажи слајдови';

  @override
  String get slidesPresent => 'Презентирај';

  @override
  String get slidesPresenterView => 'Приказ на презентерот';

  @override
  String get slidesMarkdownPreview => 'Преглед на Markdown';

  @override
  String get slidesExportPdf => 'Извези слајдови како PDF';

  @override
  String get slidesSpeakerNotes => 'Белешки на говорникот';

  @override
  String get slidesOverview => 'Преглед';

  @override
  String get slidesNotes => 'Белешки';

  @override
  String get slidesExit => 'Излез';

  @override
  String get slidesPrevious => 'Претходен';

  @override
  String get slidesNext => 'Следен';

  @override
  String get slidesNow => 'Сега';

  @override
  String get slidesElapsed => 'Поминато';

  @override
  String get slidesSlideOnly => 'Само слајд';

  @override
  String get slidesPause => 'Пауза';

  @override
  String get slidesRestart => 'Почни одново';

  @override
  String get slidesSwipeToExit => 'Повлечете надолу за излез';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Потребна е отворена презентација';

  @override
  String get slidesTemplateSecond => 'Втор слајд';

  @override
  String get slidesTemplatePoint => 'Точка';

  @override
  String get slidesTemplateNote => 'што да се каже тука — гледате само вие.';

  @override
  String get tabHome => 'Почетна';

  @override
  String get homeTileActions => 'Дејства';

  @override
  String get homeTileJournalToday => 'Денешен дневник';

  @override
  String get homeTileTasksDue => 'Задачи со рок';

  @override
  String get homeTileRecent => 'Неодамна изменети';
  @override
  String get homeTileContinueReading => 'Продолжи со читање';

  @override
  String get homeTilePinned => 'Закачени';

  @override
  String get homeTileJournalCalendar => 'Календар на дневникот';

  @override
  String get homeTileTopTags => 'Најчести ознаки';

  @override
  String get homeTileRandomNote => 'Случајна белешка';

  @override
  String get homeTileSearch => 'Зачувано пребарување';

  @override
  String get homeJournalEmpty => 'Денес сè уште ништо не е напишано.';

  @override
  String get homeJournalWrite => 'Напиши го денешниот запис';

  @override
  String get homeTasksEmpty => 'Нема отворени задачи.';
  @override
  String get homeTileEventsToday => 'Денешни настани';
  @override
  String get homeEventsEmpty => 'Денес нема настани';

  @override
  String get homeNotesEmpty => 'Сè уште нема белешки.';
  @override
  String get homeReadingEmpty => 'Сè уште не е започната книга, стрип или PDF.';

  @override
  String get homePinnedEmpty => 'Закачете белешка и ќе се појави тука.';

  @override
  String get homeTagsEmpty => 'Сè уште нема ознаки.';

  @override
  String get homeSearchEmpty => 'Нема совпаѓања.';

  @override
  String get homeSearchNoQuery => 'Сè уште нема барање.';

  @override
  String get homeRandomAnother => 'Друга';

  @override
  String get homeEdit => 'Уреди почетна';

  @override
  String get homeEditDone => 'Готово';

  @override
  String get homeReset => 'Ресетирај';

  @override
  String get homeResetTitle => 'Да се ресетира почетната?';

  @override
  String get homeResetBody => 'Сите плочки се враќаат на стандардната почетна.';

  @override
  String get homeUseLibraryTitle => 'Да се користи почетната на библиотеката?';

  @override
  String get homeUseLibraryBody =>
      'Сопствената почетна на овој уред се отфрла, а тука повторно се '
      'прикажува онаа на библиотеката.';

  @override
  String get homeUseLibraryConfirm => 'Отфрли';

  @override
  String get homeAddTiles => 'Додај плочки';

  @override
  String get homeHiddenTiles => 'Скриени';

  @override
  String get homeTileOnHome => 'На почетната';

  @override
  String get homeTileHide => 'Скриј';

  @override
  String get homeTileShow => 'Прикажи';

  @override
  String get homeTileMove => 'Премести и промени големина';

  @override
  String get homeMoveLeft => 'Помести лево';

  @override
  String get homeMoveRight => 'Помести десно';

  @override
  String get homeMoveUp => 'Помести горе';

  @override
  String get homeMoveDown => 'Помести долу';

  @override
  String get homeWider => 'Пошироко';

  @override
  String get homeNarrower => 'Потесно';

  @override
  String get homeTaller => 'Повисоко';

  @override
  String get homeShorter => 'Пониско';

  @override
  String get homeTileSettings => 'Поставки на плочката';

  @override
  String get homeSearchName => 'Име';

  @override
  String get homeSearchQuery => 'Барање';

  @override
  String get homeSearchQueryHint => 'Зборови или клуч = вредност';

  @override
  String get homeGridHint =>
      'Повлечете плочка за да ја преместите, а нејзиниот агол за да ја '
      'промените големината.';

  @override
  String get homeColumnHint =>
      'Задржете плочка, па повлечете за да ја преместите. Повлечете го '
      'нејзиниот агол за да ја промените големината.';

  @override
  String get homeActionAdd => 'Додај дејство';

  @override
  String get homeActionAsk => 'Прашај';

  @override
  String get homeActionAskHint => 'Се прашува кога ќе се притисне копчето';

  @override
  String get homeActionCaptureFolder => 'Папката за снимени страници';

  @override
  String get homeActionDefaultFolder => 'Каде одат новите белешки';

  @override
  String get homeActionContext => 'Контекст';

  @override
  String get homeActionEdit => 'Уреди дејство';

  @override
  String get homeActionFieldAdd => 'Додај поле';

  @override
  String get homeActionFieldKey => 'Клуч на frontmatter';

  @override
  String get homeActionFields => 'Полиња';

  @override
  String get homeActionFixed => 'Фиксно';

  @override
  String get homeActionFixedHint => 'Текст или {{date}}';

  @override
  String get homeActionFolder => 'Папка';

  @override
  String get homeActionIcon => 'Икона';

  @override
  String get homeActionKind => 'Прави';

  @override
  String get homeActionKindOpenNote => 'Отвори белешка';

  @override
  String get homeActionLabel => 'Натпис';

  @override
  String get homeActionNoNote => 'Не е избрана белешка';

  @override
  String get homeActionNote => 'Белешка';

  @override
  String get homeActionNoTemplate => 'Ниеден: празна белешка';

  @override
  String get homeActionNoteName => 'Име';

  @override
  String get homeActionOpenAfter => 'Отвори по создавањето';

  @override
  String get homeActionProject => 'Проект';

  @override
  String get homeActionTemplate => 'Шаблон';

  @override
  String homeActionMissing(String path) => '$path веќе не е во библиотеката';

  @override
  String get flashcardsName => 'Картички';
  @override
  String get newFlashcardsTitle => 'Нови картички';
  @override
  String get newFlashcardsDefault => 'Мои картички';
  @override
  String get showFlashcardsTooltip => 'Прикажи картички';
  @override
  String get flashcardsNoCategory => 'Без категорија';
  @override
  String flashcardsDueCount(int count) => 'За повторување: $count';
  @override
  String flashcardsNewCount(int count) => 'Нови: $count';
  @override
  String flashcardsCardCount(int count) => 'Картички: $count';
  @override
  String flashcardsStudyCount(int count) => 'Учи: $count';
  @override
  String flashcardsStudyCards(int count) => 'Учи картички: $count';
  @override
  String get flashcardsStudyDeck => 'Учи го овој шпил';
  @override
  String get flashcardsAddCard => 'Додај картичка';
  @override
  String get flashcardsQuestion => 'Прашање';
  @override
  String get flashcardsAnswer => 'Одговор';
  @override
  String get flashcardsNextColumn => 'Следна';
  @override
  String get flashcardsDue => 'За повторување';
  @override
  String get flashcardsNew => 'Нова';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'за 1 ден' : 'за $count д.';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'за 1 месец' : 'за $count мес.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'за 1 година' : 'за $count год.';
  @override
  String get flashcardsRepeated => 'Повторена';
  @override
  String get flashcardsRepeatedTip =>
      'Ова прашање се појавува повеќе пати во шпилот';
  @override
  String get flashcardsEmpty => 'Сè уште нема картички';
  @override
  String get flashcardsEditCard => 'Уреди картичка';
  @override
  String get highlightCardsAction => 'Направи картичка';
  @override
  String get highlightCardsCommand =>
      'Направи картички од означеното во оваа книга…';
  @override
  String get highlightCardsTitle => 'Картички од означеното';
  @override
  String get highlightCardsCategory => 'Категорија на шпилот';
  @override
  String get highlightCardsExisting => 'Постоечки шпил…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Направени картички: $made · веќе постоеја: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Таа белешка не е шпил со картички';
  @override
  String get highlightCardsNone => 'Нема означено за картички';
  @override
  String get flashcardsSuspend => 'Суспендирај ја картичката';
  @override
  String get flashcardsResume => 'Продолжи ја картичката';
  @override
  String get flashcardsBury => 'Одложи до утре';
  @override
  String get flashcardsSuspended => 'Суспендирана';
  @override
  String get flashcardsBuried => 'Одложена';
  @override
  String get flashcardsLeech => 'Тешка';
  @override
  String get flashcardsSentence => 'Реченица';
  @override
  String get flashcardsEditNote =>
      'Напредокот се задржува додека прашањето не се промени. Niman ја '
      'препишува оваа картичка во белешката.';
  @override
  String flashcardsKindRows(int count) => 'Редови во табела: $count';
  @override
  String flashcardsKindLines(int count) => 'Редови „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Празнини: $count';
  @override
  String get flashcardsEditMarkdown => 'Уреди како Markdown';
  @override
  String get flashcardsColumnsTitle => 'Колони за прашање и одговор';
  @override
  String get flashcardsQuestionColumn => 'Колона за прашање';
  @override
  String get flashcardsAnswerColumn => 'Колона за одговор';
  @override
  String get flashcardsColumnsNone =>
      'Ниедна табела во оваа белешка нема повеќе од две колони.';
  @override
  String get flashcardsResetAction => 'Ресетирај го повторувањето на овој шпил';
  @override
  String get flashcardsResetTitle => 'Да се ресетира ли повторувањето?';
  @override
  String get flashcardsResetBody =>
      'Секоја картичка во шпилот повторно станува нова. Белешката не се '
      'менува.';
  @override
  String get flashcardsResetConfirm => 'Ресетирај';
  @override
  String get commandNeedFlashcardNote => 'Бара отворена белешка со картички';

  @override
  String get flashcardsCardsLabel => 'Картички';
  @override
  String get flashcardsShowAnswer => 'Прикажи одговор';
  @override
  String get flashcardsGradeAgain => 'Повторно';
  @override
  String get flashcardsGradeHard => 'Тешко';
  @override
  String get flashcardsGradeGood => 'Добро';
  @override
  String get flashcardsGradeEasy => 'Лесно';
  @override
  String get flashcardsToday => 'денес';
  @override
  String get flashcardsTomorrow => 'утре';
  @override
  String flashcardsReviewTitle(String deck) => 'Учење · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Повторно: $count';
  @override
  String get flashcardsDoneToday => 'Готово за денес';
  @override
  String flashcardsReviewedCount(int count) => 'Повторени: $count';
  @override
  String flashcardsMinutes(int count) => '$count мин';
  @override
  String flashcardsNextOn(String when) => 'Следни: $when';
  @override
  String get flashcardsNothingScheduled => 'Нема закажани картички';
  @override
  String get flashcardsNextDeck => 'Следен шпил';
  @override
  String get flashcardsBackToDeck => 'Назад кон шпилот';
  @override
  String get flashcardsEndReview => 'Заврши со повторувањето';
  @override
  String get tabStudy => 'Учење';
  @override
  String get studyEmpty => 'Сè уште нема шпилови';
  @override
  String get studyEmptyHint => 'Белешка со type: flashcard е шпил картички.';
  @override
  String get studyStatsTitle => 'Статистика';
  @override
  String get studyStatsForecast => 'За повторување во следните 14 дена';
  @override
  String get studyStatsReviewed =>
      'Картички последен пат повторени во последните 14 дена';
  @override
  String studyStatsRetention(int percent) => 'Запомнето: $percent%';
  @override
  String studyStatsStreak(int days) => 'Серија во денови: $days';
  @override
  String get studyStatsToday => 'Денес';
  @override
  String get statisticsWeek => 'Недела';
  @override
  String get statisticsMonth => 'Месец';
  @override
  String get statisticsYear => 'Година';
  @override
  String get statisticsTasks => 'Завршени задачи';
  @override
  String get statisticsJournal => 'Денови во дневникот';
  @override
  String get statisticsBooks => 'Прочитани книги';
  @override
  String get statisticsReading => 'Време на читање';
  @override
  String get statisticsStudy => 'Време на учење';
  @override
  String get statisticsCards => 'Повторени картички';
  @override
  String get statisticsWords => 'Напишани зборови';
  @override
  String get statisticsNotes => 'Создадени белешки';
  @override
  String statisticsSince(String date) => 'од $date';
  @override
  String statisticsHours(int hours) => '$hours ч';
  @override
  String get statisticsFromFiles =>
      'Задачите, деновите во дневникот и прочитаните книги се бројат '
      'од вашите датотеки, до каде што досегаат.';
  @override
  String get statisticsFromRecord =>
      'Другите броеви се бројат од денот кога е вклучено бележењето.';
  @override
  String get statisticsNothing => 'Ништо на овој ден';
  @override
  String statisticsActiveDays(int days) => 'Активни денови: $days';
  @override
  String get statisticsLess => 'Помалку';
  @override
  String get statisticsMore => 'Повеќе';
  @override
  String get statisticsRecorded => 'Што се бележи';
  @override
  String get statisticsAskTitle =>
      'Да се бележи вашата активност во оваа библиотека?';
  @override
  String get statisticsAskBody =>
      'Niman веќе ги брои задачите, деновите во дневникот и '
      'прочитаните книги од вашите датотеки. Ова може да го брои само '
      'отсега:';
  @override
  String get statisticsReadingHint => 'Минути на ден, во книги, PDF и стрипови';
  @override
  String get statisticsStudyHint => 'Минути и картички на ден';
  @override
  String get statisticsWordsHint =>
      'Напишани зборови и создадени белешки на ден, во сите белешки';
  @override
  String get statisticsAskPrivacy =>
      'Се чуваат само дневни збирови, во папката на библиотеката: без '
      'наслови и без текст. Се синхронизираат со библиотеката. Во '
      'споделена библиотека тоа се збировите на сите заедно, без имиња.';
  @override
  String get statisticsRecord => 'Бележи';
  @override
  String get statisticsPrevious => 'Претходен период';
  @override
  String get statisticsNext => 'Следен период';
  @override
  String get homeTileActivity => 'Активност';
  @override
  String get statisticsThisWeek => 'Оваа недела';
  @override
  String get studyStatsRecorded => 'Картички повторени во последните 14 дена';
  @override
  String get statisticsGoals => 'Цели';
  @override
  String get statisticsGoalsHint =>
      'Се прикажуваат на страницата Статистика и на плочката Активност. Без '
      'известувања';
  @override
  String get statisticsGoalBooks => 'Книги во годината';
  @override
  String get statisticsGoalMinutes => 'Минути читање на ден';
  @override
  String statisticsBooksIn(String year) => 'Книги во $year';
  @override
  String get statisticsReadToday => 'Читање денес';
  @override
  String statisticsOf(String done, String goal) => '$done од $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Потребно е запишување на времето на читање';
  @override
  String get featureAboutStatistics =>
      'Завршени задачи, денови во дневникот, прочитани книги, и '
      'времето и зборовите што ќе дозволите да се бројат';
  @override
  String get featureOffStatistics =>
      'Исклучено: нема страница и ништо не се бележи. Забележаното '
      'останува';
  @override
  String get settingsWordsStatistics =>
      'активност, следење, време на читање, зборови, приватност';
  @override
  String get settingsNewCardsPerDay => 'Нови картички дневно';
  @override
  String get settingsNewCardsPerDayHint =>
      'По шпил. 0 не прикажува нови картички.';
  @override
  String get settingsSuspendLeeches => 'Суспендирај ги тешките картички';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Картичка што сте ја заборавиле $lapses пати повеќе не се појавува.';
  @override
  String get settingsStudyStartOver => 'Почни одново';
  @override
  String get settingsResetAllReviews => 'Ресетирај ги сите повторувања';
  @override
  String get resetAllReviewsTitle => 'Да се ресетираат сите повторувања?';
  @override
  String get resetAllReviewsBody =>
      'Секоја картичка од секој шпил повторно станува нова. Ниту една белешка '
      'не се менува.';
  @override
  String get makeFlashcardsTitle => 'Направи картички';
  @override
  String get makeFlashcardsDeck => 'Шпил';
  @override
  String get makeFlashcardsDeckHint =>
      'Категории одделени со /. Празно: Без категорија.';
  @override
  String get makeFlashcardsWrites => 'Се запишува во frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Направи картички: $count';
  @override
  String get makeFlashcardsNone =>
      'Оваа белешка нема табела, ред :: или истакнување од кои би се '
      'направиле картички.';
  @override
  String get commandNeedPlainNote => 'Бара отворена белешка без тип';
  @override
  String get commandNeedEditorOpen => 'Бара белешка отворена во уредникот';
  @override
  String get studyNothingToday => 'Денес нема ништо за учење';
  @override
  String get featureNameKanban => 'Канбан табли';
  @override
  String get newKanbanHere => 'Нова канбан табла овде';
  @override
  String get newKanbanTitle => 'Нова канбан табла';
  @override
  String get newKanbanDefault => 'Мојата табла';
  @override
  String get featureNameWhiteboards => 'Табли';
  @override
  String get featureAboutWhiteboards =>
      'Слободна површина од картички и стрелки';
  @override
  String get featureNameProjects => 'Проекти';
  @override
  String get featureAboutProjects =>
      'Романи и други дела со свои видови белешки';
  @override
  String get novelType => 'Роман';
  @override
  String get novelManuscript => 'Ракопис';
  @override
  String get novelScenes => 'Сцени';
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
  String get novelEvent => 'Настан';
  @override
  String get newProjectTitle => 'Нов проект';
  @override
  String get projectMakeFolder => 'Претвори ја папкава во проект';
  @override
  String get projectFolderTaken => 'Овде веќе има нешто со тоа име';
  @override
  String get projectTypeEmpty => 'Празен';
  @override
  String get projectTypeEmptyAbout => 'Белешка на проектот и ништо друго';
  @override
  String get projectTypeNovelAbout => 'Сцени, ликови, места, настани и ракопис';
  @override
  String get courseType => 'Курс';
  @override
  String get projectTypeCourseAbout => 'Лекции, задачи, теми и материјали';
  @override
  String get researchType => 'Истражување';
  @override
  String get projectTypeResearchAbout =>
      'Прашања, извори, експерименти и нацрти';
  @override
  String get thesisType => 'Дипломска работа';
  @override
  String get projectTypeThesisAbout =>
      'Прашања, извори, експерименти и ракопис';
  @override
  String get softwareType => 'Софтвер';
  @override
  String get projectTypeSoftwareAbout => 'Одлуки, верзии, работи и проблеми';
  @override
  String get softwareBody => 'Што прави програмата, и за кого.';
  @override
  String get softwareDecision => 'Одлука';
  @override
  String get softwareDecisions => 'Одлуки';
  @override
  String get softwareVersions => 'Верзии';
  @override
  String get softwareWork => 'Работа';
  @override
  String get softwareWorks => 'Работи';
  @override
  String get softwareProblem => 'Проблем';
  @override
  String get softwareProblems => 'Проблеми';
  @override
  String get softwareTaken => 'Донесена на';
  @override
  String get softwareWhy => 'Зошто';
  @override
  String get softwareProposed => 'Предложена';
  @override
  String get softwareInForce => 'Во сила';
  @override
  String get softwareSuperseded => 'Надмината';
  @override
  String get softwareReplaces => 'Заменува';
  @override
  String get softwareReleaseDay => 'Ден на излегување';
  @override
  String get softwarePlanned => 'Планирана';
  @override
  String get softwareReleased => 'Издадена';
  @override
  String get softwareSeverity => 'Сериозност';
  @override
  String get softwareSevere => 'Сериозен';
  @override
  String get softwareMedium => 'Среден';
  @override
  String get softwareMinor => 'Лесен';
  @override
  String get softwareOpen => 'Отворен';
  @override
  String get softwareSolved => 'Решен';
  @override
  String get softwareRejected => 'Отфрлени можности';
  @override
  String get softwareNews => 'Новости';
  @override
  String get softwareRepeat => 'Како да се повтори';
  @override
  String get softwareCause => 'Причина';
  @override
  String get softwareOpenProblems => 'Отворени проблеми';
  @override
  String get softwareDecided => 'Одлуки во сила';
  @override
  String get softwareUnexplained => 'Одлуки без причина';
  @override
  String get researchBody => 'Што сакаш да дознаеш, и зошто.';
  @override
  String get researchQuestions => 'Прашања';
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
  String get researchPartly => 'Делумно';
  @override
  String get researchSettled => 'Решено';
  @override
  String get researchAnswer => 'Досегашен одговор';
  @override
  String get researchAgainst => 'Противречи';
  @override
  String get researchToRead => 'За читање';
  @override
  String get researchRead => 'Прочитан';
  @override
  String get researchStart => 'Почеток';
  @override
  String get researchEnd => 'Крај';
  @override
  String get researchToPrepare => 'За подготовка';
  @override
  String get researchConcluded => 'Заклучен';
  @override
  String get researchResult => 'Резултат';
  @override
  String get researchCited => 'Цитирани извори';
  @override
  String get researchToWrite => 'За пишување';
  @override
  String get researchWriting => 'Се пишува';
  @override
  String get researchRevising => 'Во ревизија';
  @override
  String get researchFinished => 'Завршен';
  @override
  String get researchMethod => 'Метод';
  @override
  String get researchObservations => 'Набљудувања';
  @override
  String get researchUnderWay => 'Експерименти во тек';
  @override
  String get researchOpposing => 'Противречни извори';
  @override
  String get researchUnasked => 'Експерименти без прашање';
  @override
  String get courseBody => 'За што е курсот.';
  @override
  String get courseProgress => 'Напредок';
  @override
  String get courseNext => 'Следни задачи';
  @override
  String get courseReview => 'За повторување';
  @override
  String get courseLesson => 'Лекција';
  @override
  String get courseLessons => 'Лекции';
  @override
  String get courseAssignment => 'Задача';
  @override
  String get courseAssignments => 'Задачи';
  @override
  String get courseTopic => 'Тема';
  @override
  String get courseTopics => 'Теми';
  @override
  String get courseMaterial => 'Материјал';
  @override
  String get courseMaterials => 'Материјали';
  @override
  String get courseDue => 'Рок';
  @override
  String get courseToAttend => 'Претстои';
  @override
  String get courseAttended => 'Одслушана';
  @override
  String get courseReviewed => 'Повторена';
  @override
  String get courseDoing => 'Во тек';
  @override
  String get courseHandedIn => 'Предадена';
  @override
  String get courseGrade => 'Оценка';
  @override
  String get courseUnderstood => 'Разбрано';
  @override
  String get courseNo => 'Не';
  @override
  String get coursePartly => 'Делумно';
  @override
  String get courseYes => 'Да';
  @override
  String get courseNeeds => 'Прво треба';
  @override
  String get projectTypeOwnAbout => 'Од твоите шаблони';
  @override
  String get projectWillCreate => 'Ќе се создаде';
  @override
  String projectWordsOf(int words, int goal) => '$words од $goal зборови';
  @override
  String get projectsEmpty => 'Сè уште нема проекти';
  @override
  String get projectsEmptyHint =>
      'Проектот ги држи заедно белешките на едно дело: роман со неговите '
      'сцени, ликови и места';
  @override
  String get projectsFolderTitle => 'Папка за проекти';
  @override
  String get projectsFolderSubtitle => 'Новите проекти';
  @override
  String sheetNoTemplate(String kind) =>
      'Видот на проектот нема шаблон за „$kind"';
  @override
  String get sheetBrokenTemplate =>
      'Полињата на овој вид белешка не може да се прочитаат од шаблонот';
  @override
  String get sheetOpenTemplate => 'Отвори го шаблонот';
  @override
  String get manuscriptColumns => 'Колони';
  @override
  String get manuscriptList => 'Список';
  @override
  String get manuscriptOrder => 'Подреди по';
  @override
  String get manuscriptGroup => 'Групирај по';
  @override
  String get manuscriptNoGroup => 'Без групи';
  @override
  String get manuscriptChapter => 'Поглавје';
  @override
  String get manuscriptWords => 'Зборови';
  @override
  String get manuscriptAddChapter => 'Додај поглавје';
  @override
  String get manuscriptChapterHint => 'Наслов на поглавјето';
  @override
  String get manuscriptDeleteChapter => 'Избриши поглавје';
  @override
  String get manuscriptTakeOut => 'Извади од книгата';
  @override
  String get manuscriptNotPlaced => 'Нераспоредени';
  @override
  String get manuscriptNotPlacedAbout =>
      'Белешки на проектот што ниедно поглавје не ги наведува';
  @override
  String get showManuscriptTooltip => 'Прикажи го ракописот';
  @override
  String get whiteboardFromProject => 'Од проектот';
  @override
  String get whiteboardOnlyAbsent => 'Само она што го нема тука';
  @override
  String get whiteboardTurnInto => 'Претвори во';
  @override
  String get whiteboardPlainNote => 'Обична белешка';
  @override
  String get whiteboardLayOutScenes => 'Распореди по поглавја';
  @override
  String get overviewLast => 'Продолжи одовде';
  @override
  String get overviewChecks => 'За средување';
  @override
  String get overviewCustomise => 'Приспособи';
  @override
  String get overviewAddPanel => 'Додај панел';
  @override
  String get overviewFromNotes => 'Од белешките на проектот';
  @override
  String get overviewFromScratch => 'Од почеток';
  @override
  String get overviewOwnView => 'Твој приказ';
  @override
  String get overviewOwnText => 'Текст';
  @override
  String get overviewPresent => 'Веќе е таму';
  @override
  String get overviewStandard => 'Врати на стандардниот';
  @override
  String get overviewHalf => 'Половина ширина';
  @override
  String get overviewFull => 'Цела ширина';
  @override
  String get viewEdit => 'Уреди приказ';
  @override
  String get viewInsert => 'Приказ на белешките';
  @override
  String get viewHow => 'Како да се прикажат';
  @override
  String get viewParts => 'Готови делови';
  @override
  String get viewCounts => 'Броеви';
  @override
  String get viewHintTable => 'Ред за секоја белешка, колона за секое својство';
  @override
  String get viewHintCards =>
      'Картичка за секоја белешка, со сликата ако ја има';
  @override
  String get viewHintColumns =>
      'Табла: картичка преместена во друга колона ја менува својата белешка';
  @override
  String get viewHintCounts => 'Колку белешки ја имаат секоја вредност';
  @override
  String get viewHintProgress => 'Напишаните зборови во однос на целта';
  @override
  String get viewHintProjects => 'Проектите што се дел од него';
  @override
  String get viewHintChapters => 'Поглавјата, со нивните зборови';
  @override
  String get viewHintTimeline => 'Што се случува, по редот како се случува';
  @override
  String get viewHintChecks => 'Што останува да се среди';
  @override
  String get viewWhich => 'Кои белешки';
  @override
  String get viewWhichHint =>
      'Еден вид или повеќе; без избор, белешки од секој вид';
  @override
  String get viewAddCondition => 'Додај услов';
  @override
  String get viewIs => 'е';
  @override
  String get viewIsNot => 'не е';
  @override
  String get viewHas => 'постои';
  @override
  String get viewLacks => 'недостасува';
  @override
  String get viewRest => 'Други зборови за барање';
  @override
  String get viewRestHint =>
      'Како во полето за пребарување: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Каде да се бара';
  @override
  String get viewHere => 'Овој проект';
  @override
  String get viewEverywhere => 'Целата библиотека';
  @override
  String get viewSees => 'Што да се прикаже од секоја белешка';
  @override
  String get viewSeesHint => 'По овој ред; влечете за преместување';
  @override
  String get viewOrder => 'Групирај и подреди';
  @override
  String get viewNoGroup => 'Без групи';
  @override
  String get viewNoSort => 'Како што ги наоѓа пребарувањето';
  @override
  String get viewMost => 'Најмногу';
  @override
  String get viewGroupHint => 'Еден наслов, колона или број за секоја вредност';
  @override
  String get viewShowText => 'Прикажи го текстот во белешката';
  @override
  String get viewFix => 'Поправи со уредувачот';
  @override
  String get formatPanelNoView =>
      'Надвор од библиотека нема белешки за прикажување';
  @override
  String get viewNoProject => 'Оваа белешка не е во ниеден проект.';
  @override
  String get projectTypesTitle => 'Видови проекти';
  @override
  String get projectTypesAbout =>
      'Веќе напишаните белешки не се препишуваат: својство отстрането тука '
      'останува во нив.';
  @override
  String get projectOverview => 'Преглед';
  @override
  String get typeOverviewAbout =>
      'Секој нов проект од овој тип почнува со овие панели. Постојните проекти '
      'остануваат какви што се.';
  @override
  String get typeOverviewNotesOf => 'Со белешките на';
  @override
  String get kindNewAbout =>
      'Видот белешка има свои својства, како што сцената има статус. Ги '
      'додавате потоа.';
  @override
  String get kindOne => 'Една се вика';
  @override
  String get kindOneHint => 'Името на копчето што ја создава.';
  @override
  String get kindMany => 'Повеќе се викаат';
  @override
  String get kindManyHint => 'Името на нивната папка и нивниот панел.';
  @override
  String get kindInOverview => 'Прикажи ги во прегледот';
  @override
  String get kindInOverviewHint => 'Панел во новите проекти од овој тип.';
  @override
  String get kindInProjects => 'И во проектите што веќе ги имате';
  @override
  String get kindInProjectsHint => 'Панелот оди на крајот од нивниот преглед.';
  @override
  String get fieldNameHint => 'Она што го читате на листот на белешката.';
  @override
  String get fieldTextHint => 'Неколку зборови, како што ги пишувате.';
  @override
  String get fieldNumberHint => 'Број, за споредба и подредување.';
  @override
  String get fieldDateHint => 'Ден од календарот.';
  @override
  String get fieldStoryDateHint => 'Ден од приказната, во нејзиниот календар.';
  @override
  String get fieldBooleanHint => 'Да или не, со поле за штиклирање.';
  @override
  String get fieldPictureHint => 'Слика од библиотеката, прикажана на листот.';
  @override
  String get fieldFileHint => 'Датотека од библиотеката, се отвора од листот.';
  @override
  String get fieldChoiceHint =>
      'За статус, улога, приоритет: секогаш исти вредности, за броење и '
      'колони.';
  @override
  String get fieldLinkHint => 'Друга белешка, на еден допир.';
  @override
  String get fieldLinksHint => 'Повеќе белешки, секоја на еден допир.';
  @override
  String get fieldChoicesHint => 'Колоните и броењата го следат овој редослед.';
  @override
  String get fieldChoiceAdd => 'Додај вредност';
  @override
  String get fieldListHint => 'До насловот, во списокот на белешки.';
  @override
  String get fieldTimelineHint => 'На картичката на својот ден: треба датум.';
  @override
  String get fieldWhiteboardHint => 'Под насловот, кога белешката е на табла.';
  @override
  String get fieldSheetHint => 'На листот на белешката секогаш се гледа.';
  @override
  String get fieldExample => 'Како изгледа во белешката';
  @override
  String get fieldWritten => 'Како е запишано во белешката';
  @override
  String get typeIntro => 'Што е тип на проект?';
  @override
  String get typeIntroOverview => 'Панелите со кои се отвора нов проект.';
  @override
  String get typeIntroKinds => 'Видови белешки';
  @override
  String get typeIntroKindsHint => 'Сцени, ликови, места: оние што ви требаат.';
  @override
  String get typeIntroFieldsHint => 'Што запишувате за секоја и каде се гледа.';
  @override
  String get guideOpen => 'Отвори го водичот';
  @override
  String get projectKindAdd => 'Додај вид белешка';
  @override
  String get projectTypeNews => 'Ново во типот на апликацијата';
  @override
  String get projectTypeNewsAbout =>
      'Овој тип е копија. Означеното се додава, и ништо друго не се менува.';
  @override
  String get fieldStoryDate => 'датум во приказната';
  @override
  String get fieldPicture => 'слика';
  @override
  String get fieldFile => 'датотека';
  @override
  String get fileFromDevice => 'Од овој уред…';
  @override
  String get fieldChoice => 'избор';
  @override
  String get fieldLink => 'врска до белешка';
  @override
  String get fieldLinks => 'врски до белешки';
  @override
  String get fieldChoices => 'Вредности, по една во ред';
  @override
  String get fieldLinkAny => 'Која било белешка';
  @override
  String get fieldShownIn => 'Се прикажува и во';
  @override
  String get fieldRenameNotes => 'Да се преименува и во белешките?';
  @override
  String get projectPartOf => 'Дел од';
  @override
  String get overviewMisplaced =>
      'Дел од самиот себе или од проект што не постои';
  @override
  String get overviewLoose => 'Белешки надвор од поглавјата';
  @override
  String get overviewAlone => 'Ликови без сцена';
  @override
  String get manuscriptSceneTitles => 'Наслови на белешките';
  @override
  String get manuscriptGone => 'Белешки што веќе ги нема';
  @override
  String get storyRealCalendar => 'Вистински календар';
  @override
  String get storyNewCalendar => 'Нов календар';
  @override
  String get storyMainCalendar => 'Главен календар';
  @override
  String get storyMakeMain => 'Направи го главен календар';
  @override
  String get storyOtherCalendar =>
      'Начин да се прочита и внесе датум: белешките го задржуваат датумот од '
      'главниот календар.';
  @override
  String get storyMonths => 'Месеци';
  @override
  String get storyAddMonth => 'Додај месец';
  @override
  String get storyMonthBroken => 'Недостига бројот на денови';
  @override
  String get storyDays => 'Денови';
  @override
  String get storyLeapDays => 'Престапни денови';
  @override
  String get storyLeapEvery => 'На колку години';
  @override
  String get storyWeek => 'Денови во неделата';
  @override
  String get storyEra => 'По годината';
  @override
  String get storyEraBefore => 'Пред првата година';
  @override
  String get storyFirstDay => 'Првиот ден му паѓа на';
  @override
  String get storySharedDay => 'Наведи заеднички ден';
  @override
  String get storySameDays => 'Истите денови, во двата';
  @override
  String get storyTime => 'Време';
  @override
  String get storyOutside => 'Датуми што ги нема календарот';
  @override
  String get storyDatesMoved => 'Овие датуми би значеле друг ден';
  @override
  String get storyDatesLeave => 'Остави ги датумите';
  @override
  String get storyDatesMove => 'Помести ги датумите';
  @override
  String get timelineTitle => 'Временска линија';
  @override
  String get timelineChronology => 'Хронологија';
  @override
  String get timelinePlot => 'Дејство';
  @override
  String get timelineCompact => 'Збиено';
  @override
  String get timelineToScale => 'Во размер';
  @override
  String get timelineOutOfOrder => 'Раскажано надвор од редоследот';
  @override
  String get timelineNoDate => 'Без датум';
  @override
  String get timelineAbout =>
      'Дајте ѝ датум на белешка и ќе биде тука, по редот по кој се случуваат '
      'работите.';
  @override
  String get timelineChanged =>
      'Не е направено: белешката се смени. Обидете се повторно.';
  @override
  String get timelineBoth => 'Хронологија и дејство';
  @override
  String get timelinePresent => 'Присутен';
  @override
  String get timelineTwice => 'Во две сцени истовремено';
  @override
  String get timelineSetTime => 'Постави време';
  @override
  String get timelineRows => 'Редови…';
  @override
  String get timelineAllRows => 'Сите';
  @override
  String get novelUntil => 'До';
  @override
  String get novelWhen => 'Кога';
  @override
  String get novelPov => 'Гледна точка';
  @override
  String get novelStatus => 'Состојба';
  @override
  String get novelPortrait => 'Портрет';
  @override
  String get novelRole => 'Улога';
  @override
  String get novelAge => 'Возраст';
  @override
  String get novelBorn => 'Раѓање';
  @override
  String get novelHome => 'Живее во';
  @override
  String get novelWants => 'Сака';
  @override
  String get novelFears => 'Се плаши од';
  @override
  String get novelTies => 'Врски';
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
  String get novelProtagonist => 'Протагонист';
  @override
  String get novelAlly => 'Сојузник';
  @override
  String get novelAntagonist => 'Антагонист';
  @override
  String get novelSpeaks => 'Како зборува';
  @override
  String get novelChanges => 'Што се менува';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name" треба свои поставки под себе, на пример label: Име';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'непознат вид поле „$name"; видовите се: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'непозната поставка „$name"; полето има: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: треба список, на пример [a, b]';
  @override
  String get newWhiteboardHere => 'Нова табла тука';
  @override
  String get newWhiteboardTitle => 'Нова табла';
  @override
  String get newWhiteboardDefault => 'Мојата табла';
  @override
  String get whiteboardChangedSize => 'Променета големина';
  @override
  String get whiteboardChangedText => 'Променет текст';
  @override
  String get whiteboardChangedColor => 'Променета боја';
  @override
  String get whiteboardChangedName => 'Преименувано';
  @override
  String get whiteboardChangedFile => 'Друга датотека';
  @override
  String get whiteboardChangedPart => 'Друг дел од датотеката';
  @override
  String get whiteboardChangedAddress => 'Друга адреса';
  @override
  String get whiteboardChangedBackground => 'Променета позадина';
  @override
  String get whiteboardChangedKind => 'Друг вид картичка';
  @override
  String get whiteboardChangedOther => 'Променети други детали';
  @override
  String get whiteboardChangedLabel => 'Променета ознака';
  @override
  String get whiteboardChangedCards => 'Меѓу други картички';
  @override
  String get whiteboardChangedEnds => 'Променети страни или краеви';
  @override
  String get whiteboardEmpty => 'Оваа табла е празна.';
  @override
  String get whiteboardUnreadable => 'Оваа табла не можеше да се прочита.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: еден текст е променет на две места. Зачувани се и двата, еден '
      'до друг.';
  @override
  String get whiteboardChangedOnDisk =>
      'Друга програма ја промени оваа табла. Таа верзија е зачувана во '
      'историјата.';
  @override
  String get whiteboardSaveFailed =>
      'Таблата не можеше да се зачува. Niman ќе се обиде повторно.';
  @override
  String get whiteboardGone =>
      'Оваа табла повеќе не е на дискот. Нејзината содржина останува тука.';
  @override
  String get whiteboardSaveAgain => 'Зачувај повторно';
  @override
  String get whiteboardAddText => 'Додај текстуална картичка';
  @override
  String get whiteboardFit => 'Прилагоди на екранот';
  @override
  String get whiteboardCards => 'Картички';
  @override
  String get whiteboardArrows => 'Стрелки';
  @override
  String get whiteboardTurnUndoNotice =>
      'Картичката повторно е текст; белешката останува во библиотеката.';
  @override
  String get whiteboardIdTwice =>
      'Не е променето: друга картичка или стрелка во датотеката го '
      'има истиот id.';
  @override
  String get whiteboardOutsideGroups => 'Надвор од групите';
  @override
  String get whiteboardNoteMissing => 'Белешката не е најдена';
  @override
  String get whiteboardLookFor => 'Побарај ја';
  @override
  String whiteboardInGroup(String group) => 'Во група: $group';
  @override
  String whiteboardArrowTo(String names) => 'Стрелка кон: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Стрелка од: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Стрелка во двете насоки: $names';
  @override
  String whiteboardArrowLine(String names) => 'Линија до: $names';
  @override
  String get whiteboardConnectCard => 'Поврзи со друга картичка';
  @override
  String get whiteboardMoveToGroup => 'Премести во друга група';
  @override
  String get whiteboardAddToGroup => 'Додај картичка тука';
  @override
  String get whiteboardAddHere => 'Додај во средината на екранот';
  @override
  String get whiteboardAddLibraryNote => 'Белешка или датотека од библиотеката';
  @override
  String get whiteboardAddSystemFile => 'Слика или датотека';
  @override
  String get whiteboardAddFromLibrary => 'Додај белешка или датотека';
  @override
  String get whiteboardFindFile => 'Барај белешки и датотеки';
  @override
  String get whiteboardAlreadyHere => 'Веќе е на оваа табла';
  @override
  String get whiteboardEditText => 'Уреди го текстот';
  @override
  String get whiteboardFileMissing => 'Датотеката не е најдена';
  @override
  String get whiteboardKindText => 'Текст';
  @override
  String get whiteboardKindNote => 'Белешка';
  @override
  String get whiteboardKindPicture => 'Слика';
  @override
  String get whiteboardKindBook => 'Книга';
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
  String get whiteboardKindOther => 'Картичка';
  @override
  String get whiteboardEmptyText => 'Празен текст';
  @override
  String get whiteboardUnnamedGroup => 'Група без име';
  @override
  String get whiteboardOpenAddressTitle => 'Да се отвори со друга апликација?';
  @override
  String get whiteboardOpenAddressBody =>
      'Оваа адреса не е веб-страница. Ќе ја отвори друга апликација:';
  @override
  String get whiteboardConnectPrompt => 'Допрете ја картичката до која води';
  @override
  String get whiteboardAddCard => 'Додај';
  @override
  String get whiteboardGroupName => 'Име на групата';
  @override
  String get whiteboardArrowLabel => 'Ознака на стрелката';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Стрелка од „$from“ до „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Врв на почетокот';
  @override
  String get whiteboardArrowHeadEnd => 'Врв на крајот';
  @override
  String get whiteboardConnect => 'Поврзи';
  @override
  String whiteboardConnectFrom(String name) => 'Од „$name“';
  @override
  String get whiteboardBringToFront => 'Стави најнапред';
  @override
  String get whiteboardSendToBack => 'Стави најназад';
  @override
  String get whiteboardTurnIntoNote => 'Претвори во белешка';
  @override
  String get whiteboardCopyCards => 'Копирај ги картичките';
  @override
  String get whiteboardPaste => 'Залепи';
  @override
  String get whiteboardColorCyan => 'Цијан';
  @override
  String get whiteboardChooseText => 'Избери текст';
  @override
  String whiteboardTextsTwice(int count) => 'Текстови зачувани двапати: $count';
  @override
  String whiteboardChosen(int count) => 'Избрани: $count';
  @override
  String get whiteboardFirstText => 'Прв текст';
  @override
  String get whiteboardSecondText => 'Втор текст';
  @override
  String get whiteboardMergedAlready => 'Веќе споено';
  @override
  String get whiteboardFromElsewhere => 'Од друго место';
  @override
  String get whiteboardExportPdf => 'Извези како PDF';
  @override
  String get whiteboardZoomTo100 => 'Зумирај на 100%';
  @override
  String get whiteboardNameNewNote => 'Име на белешката';
  @override
  String get whiteboardWebAddress => 'Адреса на страницата';
  @override
  String get whiteboardSelectionLabel => 'Што е избрано';
  @override
  String get kanbanColumnTodo => 'За правење';
  @override
  String get kanbanColumnDoing => 'Во тек';
  @override
  String get kanbanColumnDone => 'Завршено';
  @override
  String get showKanbanTooltip => 'Прикажи ја таблата';
  @override
  String get kanbanAddCard => 'Додај картичка';
  @override
  String get kanbanAddColumn => 'Додај колона';
  @override
  String get kanbanCardHint => 'Наслов на картичката';
  @override
  String get kanbanColumnHint => 'Име на колоната';
  @override
  String get kanbanCardActions => 'Дејства на картичката';
  @override
  String get kanbanColumnActions => 'Дејства на колоната';
  @override
  String get kanbanDeleteColumn => 'Избриши колона';
  @override
  String get kanbanMoveLeft => 'Премести лево';
  @override
  String get kanbanMoveRight => 'Премести десно';
  @override
  String get kanbanMoveUp => 'Премести горе';
  @override
  String get kanbanMoveDown => 'Премести долу';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Картичка $position од $total, колона $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Преместено во $column, позиција $position од $total';
  @override
  String get kanbanMoveTo => 'Премести во…';
  @override
  String get kanbanLongPressHint =>
      'Задржете притисната картичка за да ја преместите';
  @override
  String get kanbanEmptyColumn => 'Нема картички во оваа колона';
  @override
  String get kanbanEditCard => 'Уреди картичка';
  @override
  String get kanbanSetLimit => 'Постави ограничување на картички…';
  @override
  String get kanbanClearLimit => 'Отстрани го ограничувањето';
  @override
  String get kanbanLimitHint => 'Најмногу картички во колоната';
  @override
  String get kanbanCollapseColumn => 'Собери ја колоната';
  @override
  String get kanbanExpandColumn => 'Рашири ја колоната';
  @override
  String get kanbanUnsorted => 'Без колона';
  @override
  String get kanbanQueryNoColumns =>
      'Додајте список columns: во frontmatter за да ги определите колоните '
      'на таблата.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Сè уште нема белешка со ознаката #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Отвори $path';
  @override
  String get tasksForNoteTitle => 'Задачи за оваа белешка';
  @override
  String get tasksForNoteEmpty => 'Ниедна задача не води до оваа белешка';
  @override
  String get tasksForNoteNew => 'Нова задача';
  @override
  String get tasksForNoteNewHere => 'Нова задача за оваа белешка';
  @override
  String get moveToTasks => 'Премести во задачи';
  @override
  String get moveToTasksConfirm => 'Премести';
  @override
  String get movedToTasksOne => 'Преместено во задачи';
  @override
  String movedToTasks(int n) => 'Преместени во задачи: $n';
  @override
  String get moveToTasksHasSubItems => 'Има подставки — прво преместете ги нив';
  @override
  String get moveToTasksNeedsItem =>
      'Поставете го курсорот на ставка со квадратче';
  @override
  String get moveToTasksSubtitle =>
      'Ги претвора ставките со квадратче во '
      'задачи и ги отстранува од белешката';
  @override
  String get todoBlockTitle => 'Задачи';
  @override
  String get todoBlockLinkedHere => 'поврзани овде';
  @override
  String todoBlockLinkedTo(String note) => 'поврзани со $note';
  @override
  String todoBlockProject(String name) => 'проект $name';
  @override
  String todoBlockContext(String name) => 'контекст $name';
  @override
  String todoBlockTag(String name) => 'ознака $name';
  @override
  String viewNot(String what) => 'не е $what';
  @override
  String viewWith(String what) => 'со „$what“';
  @override
  String viewWithout(String what) => 'без „$what“';
  @override
  String get todoBlockDueOverdue => 'задоцнети';
  @override
  String get todoBlockDueToday => 'рок денес';
  @override
  String todoBlockDueWithin(int days) => 'рок во следните $days дена';
  @override
  String todoBlockDueOn(String date) => 'рок $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'рок од $from до $to';
  @override
  String todoBlockPriority(String range) => 'приоритет $range';
  @override
  String get todoBlockDoneOnly => 'завршени';
  @override
  String get todoBlockOpenAndDone => 'отворени и завршени';
  @override
  String get todoBlockSortPriority => 'по приоритет';
  @override
  String get todoBlockSortFile => 'по редот во датотеката';
  @override
  String todoBlockUnknownKey(String key) => 'Непознат клуч $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Непознат клуч $key — дали мислевте $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Не може да се прочита “$value” за $key. Очекувано: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key бара вредност';
  @override
  String get todoBlockNoColon => 'Очекувано “клуч: вредност”';
  @override
  String todoBlockRepeatedKey(String key) => '$key е наведен двапати';
  @override
  String todoBlockLine(int n) => 'Ред $n од блокот';
  @override
  String todoBlockNoNote(String name) =>
      'Ниту една белешка не се совпаѓа со $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Повеќе белешки се совпаѓаат со $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'секој ден' : 'на секои $n дена';
  @override
  String recurWeeks(int n) => n == 1 ? 'секоја недела' : 'на секои $n недели';
  @override
  String recurMonths(int n) => n == 1 ? 'секој месец' : 'на секои $n месеци';
  @override
  String recurYears(int n) => n == 1 ? 'секоја година' : 'на секои $n години';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'секој работен ден' : 'на секои $n работни дена';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 6, 7}.contains(weekday)
        ? const ['1-ва', '2-ра', '3-та', '4-та', 'последна']
        : const ['1-ви', '2-ри', '3-ти', '4-ти', 'последен'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, од рокот';
  @override
  String get todoRepeat => 'Повторување';
  @override
  String get todoRepeatNever => 'Никогаш';
  @override
  String get todoRepeatCustom => 'Прилагодено…';
  @override
  String get recurEvery => 'На секои';
  @override
  String get recurUnitDays => 'Денови';
  @override
  String get recurUnitWeeks => 'Недели';
  @override
  String get recurUnitMonths => 'Месеци';
  @override
  String get recurUnitYears => 'Години';
  @override
  String get recurFromDueDate => 'Од рокот';
  @override
  String get recurFromCompletion => 'Од завршувањето';

  @override
  String get settingsSectionDictionaries => 'Речници';

  @override
  String get dictionariesIntro =>
      'Значењата се бараат во речници зачувани на овој уред, по еден за '
      'секој јазик. Пребарувањето никогаш не оди на мрежа.';

  @override
  String get dictionariesInstalled => 'Инсталирани';

  @override
  String get dictionariesDownload => 'Преземи речник';

  @override
  String get dictionariesSearchHint => 'Побарај јазик';

  @override
  String get dictionariesNoneInstalled => 'Сè уште нема инсталиран речник.';

  @override
  String get dictionariesUnavailable => 'Сè уште нема речници за преземање.';

  @override
  String get dictionariesNoMatch =>
      'Ниту еден јазик не одговара на пребарувањето.';

  @override
  String get dictionariesAllInstalled =>
      'Сите достапни речници се инсталирани.';

  @override
  String dictionaryDefinitions(String language) => 'Дефиниции: $language';

  @override
  String dictionaryServes(String languages) => 'За: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Да се избрише речникот $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Ослободува $size. Можете повторно да го преземете.';

  @override
  String get dictionaryUnpacking => 'Распакување…';

  @override
  String dictionaryIndexing(int percent) => 'Изградба на индексот… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Не може да се користи: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Речникот $language не можеше да се избрише: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Јазик на PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF не кажува на кој јазик е, па се користи првиот јазик за правопис '
      'на библиотеката додека не го смените во панелот за значења. Изборот '
      'се помни за таа датотека.';

  @override
  String get dictionaryNotice =>
      'Речниците се во папката со податоци на апликацијата, а не во '
      'библиотеката: не се синхронизираат и не се белешки. Индексот на '
      'речникот сам се обновува ако се избрише.';

  @override
  String get dictionaryLicense =>
      'Текстови од Wiktionary, CC BY-SA 4.0 и GFDL, извлечени со wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Индексот не можеше да се изгради: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Значење';

  @override
  String get lookUpSelectWord =>
      'Изберете збор за да го видите неговото значење';

  @override
  String get lookUpCopy => 'Копирај ја дефиницијата';

  @override
  String get lookUpAnnotate => 'Анотирај со дефиницијата';

  @override
  String get lookUpLanguageTitle => 'Јазик на пребарување';

  @override
  String get lookUpBack => 'Назад кон претходното пребарување';

  @override
  String lookUpFromForm(String form) => 'Од „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Од „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags на „$lemma“';

  @override
  String lookUpFormOfPlain(String lemma) => 'Облик на „$lemma“';

  @override
  String get lookUpForms => 'Облици';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Се пишува и „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Дефиниција на англиски';

  @override
  String get lookUpDidYouMean => 'Дали мислевте';

  @override
  String get lookUpNearby => 'Блиски одредници';

  @override
  String lookUpNoDefinition(String language) => '$language · нема дефиниција';

  @override
  String lookUpNotFound(String language) =>
      'Речник $language: нема одредница за ова, ниту облик од кој може да се '
      'изведе.';

  @override
  String lookUpNoPack(String language) =>
      'На овој уред нема речник за $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Преземи $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'или промени го јазикот';

  @override
  String lookUpNoPackOffered(String language) =>
      'Сè уште нема речник за $language достапен за преземање.';

  @override
  String lookUpUnavailable(String language) =>
      'Речникот за $language не може да се користи.';

  @override
  String get lookUpOpenSettings => 'Отвори ги речниците во Поставки';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'именка',
    'name': 'сопствена именка',
    'verb': 'глагол',
    'adj': 'придавка',
    'adv': 'прилог',
    'pron': 'заменка',
    'det': 'детерминатор',
    'prep': 'предлог',
    'postp': 'постпозиција',
    'conj': 'сврзник',
    'intj': 'извик',
    'num': 'број',
    'article': 'член',
    'particle': 'честичка',
    'prefix': 'префикс',
    'suffix': 'суфикс',
    'phrase': 'фраза',
    'proverb': 'пословица',
    'abbrev': 'скратеница',
    'contraction': 'контракција',
    'masculine': 'машки род',
    'feminine': 'женски род',
    'neuter': 'среден род',
    'common': 'заеднички род',
    'singular': 'еднина',
    'plural': 'множина',
    'dual': 'двојна',
    'first-person': 'прво лице',
    'second-person': 'второ лице',
    'third-person': 'трето лице',
    'present': 'сегашно време',
    'past': 'минато време',
    'future': 'идно време',
    'imperfect': 'имперфект',
    'preterite': 'аорист',
    'participle': 'партицип',
    'infinitive': 'инфинитив',
    'gerund': 'герунд',
    'indicative': 'индикатив',
    'subjunctive': 'субјунктив',
    'conditional': 'кондиционал',
    'imperative': 'императив',
    'comparative': 'компаратив',
    'superlative': 'суперлатив',
    'diminutive': 'деминутив',
    'nominative': 'номинатив',
    'accusative': 'акузатив',
    'genitive': 'генитив',
    'dative': 'датив',
    'definite': 'определен',
    'indefinite': 'неопределен',
    'active': 'активен',
    'passive': 'пасивен',
    'alternative': 'алтернативен облик',
  };

  @override
  String get shortcutReaderSection => 'Читање книги и PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Нов дијаграм на тек';
  @override
  String get diagramBuilderTitleSequence => 'Нов дијаграм на секвенца';
  @override
  String get diagramBuilderTitlePie => 'Нов кружен дијаграм';
  @override
  String get diagramBuilderTitleMindMap => 'Нова ментална мапа';
  @override
  String get diagramBuilderEditTitleMindMap => 'Уреди ментална мапа';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Ментална мапа. Теми: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Додај тема под оваа';
  @override
  String get diagramBuilderAddTopicBeside => 'Додај тема до оваа';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Да се избрише темата?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Со тоа се бришат и темите под неа: $count.';
  @override
  String get diagramBuilderShapePlain => 'Без контура';
  @override
  String get diagramBuilderShapeCloud => 'Облак';
  @override
  String get diagramBuilderShapeBang => 'Експлозија';
  @override
  String get diagramBuilderTitleGantt => 'Нов Гантов дијаграм';
  @override
  String get diagramBuilderEditTitleGantt => 'Уреди Гантов дијаграм';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Гантов дијаграм. Задачи: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Додајте задача за да го видите дијаграмот.';
  @override
  String get diagramBuilderAddTask => 'Задача';
  @override
  String get diagramBuilderAddTaskAfter => 'Додај задача по оваа';
  @override
  String get diagramBuilderTaskStarts => 'Почнува';
  @override
  String get diagramBuilderTaskEnds => 'Завршува';
  @override
  String get diagramBuilderTaskPrevious => 'Кога ќе заврши претходната';
  @override
  String get diagramBuilderTaskOnDate => 'На датум';
  @override
  String diagramBuilderTaskUntil(String name) => 'До почетокот на: $name';
  @override
  String get diagramBuilderTaskLasts => 'Трае';
  @override
  String get diagramBuilderTaskHours => 'Часови';
  @override
  String get diagramBuilderTaskMinutes => 'Минути';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Напишете го како $format';
  @override
  String get diagramBuilderTaskProgress => 'Напредок';
  @override
  String get diagramBuilderTaskPlanned => 'Планирана';
  @override
  String get diagramBuilderTaskActive => 'Во тек';
  @override
  String get diagramBuilderTaskDone => 'Завршена';
  @override
  String get diagramBuilderTaskCritical => 'Критична';
  @override
  String get diagramBuilderTaskMilestone => 'Пресвртница';
  @override
  String get diagramBuilderDaysOff => 'Слободни денови';
  @override
  String get diagramBuilderDayOff => 'Датум';
  @override
  String get diagramBuilderAxisFormat => 'Датуми на оската';
  @override
  String get diagramBuilderTitleTimeline => 'Нова временска линија';
  @override
  String get diagramBuilderEditTitleTimeline => 'Уреди временска линија';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Временска линија. Периоди: $periods. Настани: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Додајте период за да ја видите временската линија.';
  @override
  String get diagramBuilderAddPeriod => 'Период';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Да се избрише периодот?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Со тоа се бришат и неговите настани: $count.';
  @override
  String get diagramBuilderTitleState => 'Нов дијаграм на состојби';
  @override
  String get diagramBuilderEditTitleState => 'Уреди дијаграм на состојби';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Дијаграм на состојби. Состојби: $states. Стрелки: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Додајте состојба за да го видите дијаграмот.';
  @override
  String diagramBuilderStatesTab(int count) => 'Состојби $count';
  @override
  String get diagramBuilderAddState => 'Состојба';
  @override
  String get diagramBuilderAddStateAfter => 'Додај состојба по оваа';
  @override
  String get diagramBuilderAddStateBeside => 'Додај состојба до оваа';
  @override
  String get diagramBuilderShapeStart => 'Почеток';
  @override
  String get diagramBuilderShapeEnd => 'Крај';
  @override
  String get diagramBuilderShapeFork => 'Разгранување или спојување';
  @override
  String get diagramBuilderNoStates => 'Сè уште нема состојби. Додајте подолу.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Сè уште нема стрелки. Поврзете две состојби со Стрелка.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Да се избрише состојбата?';
  @override
  String diagramBuilderGroupStates(int count) => 'Состојби во неа: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Сè уште нема групи. Групата е состојба што содржи други.';
  @override
  String diagramBuilderNoteOn(String name) => 'Белешка за: $name';
  @override
  String get diagramBuilderClose => 'Затвори';
  @override
  String get diagramBuilderInsert => 'Вметни';
  @override
  String get diagramBuilderDiscardTitle => 'Да се отфрли дијаграмот?';
  @override
  String get diagramBuilderDiscardBody =>
      'Она што го направивте тука сè уште не е во белешката.';
  @override
  String get diagramBuilderDiscard => 'Отфрли';
  @override
  String get diagramBuilderKeepEditing => 'Продолжи со уредување';
  @override
  String get diagramBuilderPreviewCaption =>
      'Нацртано од Niman, како што ќе се прикаже во белешката';
  @override
  String get diagramBuilderMermaidText => 'Mermaid текст';
  @override
  String get diagramBuilderFit => 'Прилагоди на прегледот';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Дијаграм на тек. Чекори: $steps. Стрелки: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Дијаграм на секвенца. Учесници: $participants. Пораки и белешки: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Кружен дијаграм. Парчиња: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Додајте чекор за да се прикаже дијаграмот на тек.';
  @override
  String get diagramBuilderEmptySequence =>
      'Додајте учесник за да се прикаже дијаграмот.';
  @override
  String get diagramBuilderEmptyPie =>
      'Додајте парче со вредност над нула за да се прикаже дијаграмот.';
  @override
  String get diagramBuilderCannotDraw => 'Ова сè уште не може да се нацрта.';
  @override
  String get diagramBuilderMore => 'Повеќе дејства';
  @override
  String get diagramBuilderDragHandle => 'Повлечете за промена на редоследот';
  @override
  String get diagramBuilderLabel => 'Натпис';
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
  String get diagramBuilderSlices => 'Парчиња';
  @override
  String diagramBuilderTotal(String total) => '$total вкупно';
  @override
  String get diagramBuilderAddSlice => 'Парче';
  @override
  String get diagramBuilderValue => 'Вредност';
  @override
  String get diagramBuilderValueDown => 'Намали ја вредноста';
  @override
  String get diagramBuilderValueUp => 'Зголеми ја вредноста';
  @override
  String get diagramBuilderValueInvalid => 'Внесете број поголем од нула';
  @override
  String get diagramBuilderDirection => 'Насока';
  @override
  String get diagramBuilderDirectionDown => 'Надолу';
  @override
  String get diagramBuilderDirectionRight => 'Десно';
  @override
  String get diagramBuilderDirectionUp => 'Нагоре';
  @override
  String get diagramBuilderDirectionLeft => 'Лево';
  @override
  String diagramBuilderStepsTab(int count) => 'Чекори $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Стрелки $count';
  @override
  String get diagramBuilderAddStep => 'Чекор';
  @override
  String get diagramBuilderAddChoice => 'Избор';
  @override
  String get diagramBuilderAddArrow => 'Стрелка';
  @override
  String get diagramBuilderShape => 'Облик';
  @override
  String get diagramBuilderShapeBox => 'Правоаголник';
  @override
  String get diagramBuilderShapeRounded => 'Заоблен правоаголник';
  @override
  String get diagramBuilderShapePill => 'Таблета';
  @override
  String get diagramBuilderShapeChoice => 'Избор';
  @override
  String get diagramBuilderShapeCircle => 'Круг';
  @override
  String get diagramBuilderNoSteps =>
      'Сè уште нема чекори. Додајте еден подолу.';
  @override
  String get diagramBuilderNoArrows =>
      'Сè уште нема стрелки. Поврзете два чекора со Стрелка.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Да се избрише чекорот?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Со тоа се бришат и стрелките што го допираат: $arrows.';
  @override
  String get diagramBuilderEdit => 'Уреди';
  @override
  String get diagramBuilderNewArrow => 'Нова стрелка';
  @override
  String get diagramBuilderEditArrow => 'Уреди стрелка';
  @override
  String get diagramBuilderSwap => 'Замени од и до';
  @override
  String get diagramBuilderLine => 'Линија';
  @override
  String get diagramBuilderLineSolid => 'Полна';
  @override
  String get diagramBuilderLineDotted => 'Испрекината со точки';
  @override
  String get diagramBuilderLineThick => 'Дебела';
  @override
  String get diagramBuilderLineHidden => 'Скриена';
  @override
  String get diagramBuilderEnds => 'Краеви';
  @override
  String get diagramBuilderEndsArrow => 'Стрелка';
  @override
  String get diagramBuilderEndsBoth => 'Во двете насоки';
  @override
  String get diagramBuilderEndsNone => 'Нема';
  @override
  String get diagramBuilderEndsCircle => 'Круг';
  @override
  String get diagramBuilderEndsCross => 'Крст';
  @override
  String get diagramBuilderArrowAdd => 'Додај стрелка';
  @override
  String get diagramBuilderArrowSave => 'Зачувај';
  @override
  String get diagramBuilderAddAfter => 'Додај чекор по овој';
  @override
  String get diagramBuilderAddBeside => 'Додај чекор покрај овој';

  @override
  String get diagramBuilderDrawingTab => 'Цртеж';

  @override
  String get diagramBuilderListTab => 'Список';

  @override
  String get diagramBuilderDragToConnect => 'Повлечете за да поврзете';

  @override
  String get diagramBuilderAddParticipantAfter => 'Додај учесник по овој';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Двоен круг';
  @override
  String get diagramBuilderShapeSubroutine => 'Потпроцес';
  @override
  String get diagramBuilderShapeDatabase => 'База на податоци';
  @override
  String get diagramBuilderShapeHexagon => 'Шестоаголник';
  @override
  String get diagramBuilderShapeFlag => 'Знаме';
  @override
  String get diagramBuilderShapeParallelogram => 'Паралелограм наведнат десно';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Паралелограм наведнат лево';
  @override
  String get diagramBuilderShapeTrapezoid => 'Трапез';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Превртен трапез';
  @override
  String get diagramBuilderColour => 'Боја';
  @override
  String get diagramBuilderColourNone => 'Нема';
  @override
  String get diagramBuilderColourGrey => 'Сива';
  @override
  String get diagramBuilderColourRed => 'Црвена';
  @override
  String get diagramBuilderColourOrange => 'Портокалова';
  @override
  String get diagramBuilderColourYellow => 'Жолта';
  @override
  String get diagramBuilderColourGreen => 'Зелена';
  @override
  String get diagramBuilderColourTeal => 'Сино-зелена';
  @override
  String get diagramBuilderColourBlue => 'Сина';
  @override
  String get diagramBuilderColourPurple => 'Виолетова';
  @override
  String get diagramBuilderColourOther => 'Друга…';
  @override
  String get diagramBuilderColourCustom => 'Прилагодена';
  @override
  String diagramBuilderColourClass(String name) => 'Класа: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Групи $count';
  @override
  String get diagramBuilderGroup => 'Група';
  @override
  String get diagramBuilderGroupNone => 'Без група';
  @override
  String get diagramBuilderGroupNew => 'Нова група';
  @override
  String diagramBuilderGroupSteps(int count) => 'Чекори во неа: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Сè уште нема групи. Групата е рамка со наслов околу неколку чекори.';
  @override
  String get diagramBuilderDirectionAsChart => 'Како дијаграмот';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Да се отстрани групата?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Содржината останува. Се бришат и стрелките што ја допираат групата: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Да се избришат некои стрелки?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Стрелка не може да допира празна група, ниту да поврзува група со она '
      'што е во неа. Стрелки за бришење: $arrows.';
  @override
  String get diagramBuilderKept => 'Задржано како што е напишано';
  @override
  String diagramBuilderKeptAfter(String name) => 'По: $name';
  @override
  String get diagramBuilderKeptAtStart => 'На почетокот';
  @override
  String get diagramBuilderBlock => 'Блок';
  @override
  String get diagramBuilderBlockAlt => 'Алтернативи';
  @override
  String get diagramBuilderBlockOpt => 'Изборно';
  @override
  String get diagramBuilderBlockLoop => 'Циклус';
  @override
  String get diagramBuilderBlockPar => 'Паралелно';
  @override
  String get diagramBuilderBlockCritical => 'Критично';
  @override
  String get diagramBuilderBlockBreak => 'Прекин';
  @override
  String get diagramBuilderBlockRect => 'Обоена позадина';
  @override
  String get diagramBuilderBlockSection => 'Дел';
  @override
  String get diagramBuilderBlockAddSection => 'Додај дел';
  @override
  String diagramBuilderBlockEnd(String block) => 'Крај на блокот: $block';
  @override
  String get diagramBuilderBlockWrap => 'Стави во блок';
  @override
  String get diagramBuilderActivationStart => 'Станува активен';
  @override
  String get diagramBuilderActivationEnd => 'Повеќе не е активен';
  @override
  String get diagramBuilderActivity => 'Активност';
  @override
  String get diagramBuilderActivityNone => 'Без промена';
  @override
  String get diagramBuilderActivityReceiver => 'Примачот станува активен';
  @override
  String get diagramBuilderActivitySender => 'Испраќачот повеќе не е активен';
  @override
  String get diagramBuilderActivityStray =>
      'Тука не беше активен, па други апликации за Mermaid го одбиваат овој '
      'дијаграм.';
  @override
  String get diagramBuilderNumbering => 'Броеви на пораките';
  @override
  String get diagramBuilderNumberingOn => 'Прикажани оттука';
  @override
  String get diagramBuilderNumberingOff => 'Скриени оттука';
  @override
  String get diagramBuilderNumberingStart => 'Прв број';
  @override
  String get diagramBuilderNumberingStep => 'Зголемување';
  @override
  String get diagramBuilderBox => 'Рамка';
  @override
  String get diagramBuilderBoxNone => 'Без рамка';
  @override
  String get diagramBuilderBoxNew => 'Нова рамка';
  @override
  String get diagramBuilderParticipants => 'Кој учествува';
  @override
  String get diagramBuilderParticipant => 'Учесник';
  @override
  String get diagramBuilderActor => 'Актер';
  @override
  String get diagramBuilderName => 'Име';
  @override
  String get diagramBuilderMoveLeft => 'Премести лево';
  @override
  String get diagramBuilderMoveRight => 'Премести десно';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Да се отстрани учесникот?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Со тоа се отстрануваат и пораките и белешките што го именуваат: $count.';
  @override
  String get diagramBuilderRemove => 'Отстрани';
  @override
  String get diagramBuilderMessages => 'Пораки, по редослед';
  @override
  String get diagramBuilderNoMessages => 'Сè уште нема пораки.';
  @override
  String get diagramBuilderAddMessage => 'Порака';
  @override
  String get diagramBuilderAddNote => 'Белешка';
  @override
  String get diagramBuilderReply => 'Одговор';
  @override
  String get diagramBuilderMessageKind => 'Стил на стрелка';
  @override
  String get diagramBuilderMsgRequest => 'Барање';
  @override
  String get diagramBuilderMsgLine => 'Линија';
  @override
  String get diagramBuilderMsgDashedLine => 'Испрекината линија';
  @override
  String get diagramBuilderMsgCross => 'Крст';
  @override
  String get diagramBuilderMsgDashedCross => 'Испрекинат крст';
  @override
  String get diagramBuilderMsgAsync => 'Асинхрона';
  @override
  String get diagramBuilderMsgDashedAsync => 'Испрекината асинхрона';
  @override
  String get diagramBuilderNotePlacement => 'Каде';
  @override
  String get diagramBuilderNoteLeft => 'Лево од';
  @override
  String get diagramBuilderNoteRight => 'Десно од';
  @override
  String get diagramBuilderNoteOver => 'Над';
  @override
  String get diagramBuilderNoteAcross => 'До';
  @override
  String get diagramBuilderNoteAcrossNone => 'Само еден';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Уреди дијаграм на тек';
  @override
  String get diagramBuilderEditTitleSequence => 'Уреди дијаграм на секвенца';
  @override
  String get diagramBuilderEditTitlePie => 'Уреди кружен дијаграм';
  @override
  String get diagramBuilderSave => 'Зачувај';
  @override
  String get diagramEdit => 'Уреди дијаграм';
  @override
  String get diagramEditAsText => 'Уреди како текст';
  @override
  String get diagramSaveImage => 'Зачувај како слика';
  @override
  String get diagramRefusedTitle => 'Овој дијаграм не може да се уредува тука';
  @override
  String diagramRefusedLine(int line, String reason) => 'Ред $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Овој дијаграм има премногу редови за удобно уредување тука. Уредете го '
      'како текст.';
  @override
  String get diagramRefusedNested =>
      'Овој дијаграм е во цитат или во листа, каде што визуелниот уредник не '
      'може да стигне. Уредете го како текст.';
  @override
  String get diagramChangedTitle => 'Дијаграмот е променет';
  @override
  String get diagramChangedBody =>
      'Дијаграмот во белешката не е оној што го отворивте: меѓувреме е '
      'променет. Со зачувувањето би ја презапишале таа промена.';
  @override
  String get diagramChangedAddBelow => 'Додај подолу како нов дијаграм';
  @override
  String get diagramIssueComment =>
      'Содржи коментар (ред што започнува со %%).';
  @override
  String get diagramIssueDirective => 'Содржи директива %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Содржи блок front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Содржи ред за стил што визуелниот уредник не може да го поврзе со тоа '
      'што го стилизира (class или linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Содржи subgraph што визуелниот уредник не може да го задржи: со веќе '
      'користено име, празен со стрелка кон него, или насока надвор од секој '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'Содржи else, and, option или end што не одговара на својот блок.';
  @override
  String get diagramIssueGroup =>
      'Содржи box што е празен, или што содржи и друго освен учесници еден до '
      'друг.';
  @override
  String get diagramIssueLifeline =>
      'Учесник се создава или уништува во текот (create или destroy).';
  @override
  String get diagramIssueMetadata =>
      'Содржи текст за пристапност што визуелниот уредник не го задржува.';
  @override
  String get diagramIssueEdge =>
      'Стрелката е напишана во стил што визуелниот уредник не го нуди.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Нешто е дефинирано двапати, на два различни начина.';
  @override
  String get diagramIssueMessageArrow =>
      'Пораката користи стрелка што визуелниот уредник не ја нуди.';
  @override
  String get diagramIssueNotePlacement =>
      'Белешка е поставена на учесници на начин што визуелниот уредник не го '
      'нуди.';
  @override
  String get diagramIssueIdentifier =>
      'Идентификаторот не може да се задржи каков што е.';
  @override
  String get diagramIssueValue => 'Парчето има вредност што не е над нула.';
  @override
  String get diagramIssueUnknownStatement =>
      'Визуелниот уредник не ја познава оваа наредба.';
  @override
  String get diagramIssueSyntaxError =>
      'Mermaid не може да го прочита овој ред.';
  @override
  String get diagramIssueWrongKind => 'Нема формулар за овој вид дијаграм.';
  @override
  String get diagramIssueNotEquivalent =>
      'Визуелниот уредник не можеше да го запише овој дијаграм назад точно '
      'како што е нацртан.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Бара курсор во кружен дијаграм, дијаграм на тек или дијаграм на '
      'секвенца';
  @override
  String get commandNeedReadsAloud =>
      'Потребен е уред што може да чита на глас';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Страница $page од $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Страници $first–$last од $pages · $percent %';
  @override
  String get comicLookTitle => 'Изглед на стриповите';
  @override
  String get comicMoreTooltip => 'Повеќе за овој стрип';
  @override
  String get comicProgressHint =>
      'Допрете или повлечете за да одите на страница';
  @override
  String get comicAppliesTo => 'Важи за';
  @override
  String get comicScopeThis => 'Овој стрип';
  @override
  String get comicScopeLibrary => 'Сите стрипови во оваа библиотека';
  @override
  String get comicScopeDevice => 'Сите стрипови отворени однадвор';
  @override
  String comicScopeThisHint(String name) =>
      '$name: овие избори важат само тука.';
  @override
  String get comicScopeLibraryHint =>
      'Почетната точка на секој стрип во оваа библиотека.';
  @override
  String get comicScopeDeviceHint =>
      'Почетната точка на секој стрип отворен надвор од библиотека, на овој '
      'уред.';
  @override
  String get comicModeTitle => 'Читање';
  @override
  String get comicModePages => 'Една страница по една';
  @override
  String get comicModeStream => 'Непрекинат тек';
  @override
  String get comicWidthTitle => 'Ширина на страниците';
  @override
  String get comicWidthAutomatic => 'Автоматска';
  @override
  String get comicWidthCustom => 'Приспособена';
  @override
  String get comicWidthWindow => 'Целиот прозорец';
  @override
  String get comicWidthHint => 'На потесен екран страниците го исполнуваат.';
  @override
  String get comicAxisTitle => 'Страниците се листаат';
  @override
  String get comicAxisHorizontal => 'Хоризонтално';
  @override
  String get comicAxisVertical => 'Вертикално';
  @override
  String get comicDirectionTitle => 'Насока';
  @override
  String get comicDirectionLtr => 'Од лево на десно';
  @override
  String get comicDirectionRtl => 'Од десно на лево';
  @override
  String get comicSpreadsTitle => 'Двојни страници';
  @override
  String get comicSpreadsNever => 'Никогаш';
  @override
  String get comicSpreadsWide => 'На широк екран';
  @override
  String get comicSpreadsAlways => 'Секогаш';
  @override
  String get comicCoverAloneTitle => 'Корицата сама';
  @override
  String get comicCoverAloneHint =>
      'Ги поместува паровите за една страница ако двојните страници не се '
      'поклопуваат.';
  @override
  String get comicRecognisedManga => 'Препознаен како манга според ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Препознаен како webtoon';
  @override
  String get comicRecognisedStrips => 'Неговите страници се долги ленти';
  @override
  String get comicUseLibraryLook => 'Користи го изгледот на библиотеката';
  @override
  String get comicUseDeviceLook =>
      'Користи го изгледот на стриповите отворени однадвор';
  @override
  String get comicLookSubtitle => 'Страници или тек, насока, тема';
  @override
  String comicPageLabel(int page) => 'Страница $page';
  @override
  String get comicCopyAreaLink => 'Копирај врска до оваа област';
  @override
  String get annotationPictureHint =>
      'Сликата оди во белешката, зачувана во папката со '
      'прилози, со врска назад кон ова место.';
  @override
  String get annotationPictureFailed =>
      'Не можеше да се создаде слика за оваа анотација.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Каталози';
  @override
  String get shelfYourLibrary => 'вашата библиотека';
  @override
  String get featureOffCatalogs =>
      'Исклучено: само книгите на самата библиотека';
  @override
  String get shelfAddCatalog => 'Додај каталог';
  @override
  String get shelfNoCatalogs =>
      'Сè уште нема каталози. Додајте еден за да ги прелистувате неговите '
      'книги.';
  @override
  String get catalogEdit => 'Уреди';
  @override
  String get catalogEditTitle => 'Уредување на каталог';
  @override
  String get catalogRemove => 'Отстрани';
  @override
  String catalogRemoveTitle(String name) => 'Да се отстрани „$name“?';
  @override
  String get catalogRemoveBody =>
      'Каталогот се отстранува од библиотеката на сите уреди, а неговата '
      'лозинка од овој. Веќе преземените книги остануваат.';
  @override
  String get catalogAddressLabel => 'Адреса на каталогот';
  @override
  String get catalogName => 'Име';
  @override
  String get catalogPasswordNote =>
      'Лозинката останува на овој уред, во безбедното складиште на системот. '
      'Името, адресата и корисникот на каталогот патуваат со библиотеката: '
      'другите уреди бараат само лозинка.';
  @override
  String get catalogTry => 'Пробај';
  @override
  String get catalogAdd => 'Додај';
  @override
  String get catalogPlainWarning =>
      'Адресата е http://: лозинката и книгите патуваат нешифрирани. Тоа е во '
      'ред на домашна мрежа или преку VPN.';
  @override
  String catalogFound(String title) => 'OPDS каталог „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS каталог „$title“. Бара корисник и лозинка.';
  @override
  String get catalogNeedsCredentials => 'Каталогот бара корисник и лозинка.';
  @override
  String get catalogCredentialsRefused =>
      'Каталогот не го прифати овој корисник и лозинка.';
  @override
  String get catalogNotOpds => 'Адресата одговара, но не со OPDS каталог.';
  @override
  String get catalogNotFound => 'На оваа адреса нема ништо.';
  @override
  String get catalogUnreachable => 'Каталогот не може да се достигне.';
  @override
  String get catalogAddressEmpty => 'Внесете ја адресата на каталогот.';
  @override
  String get catalogAddressScheme =>
      'Адресата мора да започнува со http:// или https://.';
  @override
  String get catalogAddressCredentials =>
      'Не ставајте корисник и лозинка во адресата: за нив има посебни полиња.';
  @override
  String get catalogAddressInvalid => 'Ова не е веб-адреса.';
  @override
  String catalogPasswordTitle(String name) => 'Лозинка за „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Овој уред сè уште нема лозинка за $user. Ќе остане тука, во безбедното '
      'складиште на системот.';
  @override
  String get catalogEnterPassword => 'Внеси лозинка';
  @override
  String get catalogBack => 'Назад';
  @override
  String get catalogSearchHint => 'Пребарај во каталогот';
  @override
  String get catalogEmpty => 'Овде нема ништо.';
  @override
  String get catalogMoreFailed => 'Следната страница не можеше да се вчита.';
  @override
  String get catalogStateDrm => 'Заштитено со DRM: Niman не може да го отвори';
  @override
  String get catalogStateNoFormat => 'Нема формат што Niman може да го отвори';
  @override
  String catalogDownloading(String percent) => 'Преземање $percent%';
  @override
  String get catalogDownloadingUnknown => 'Преземање…';
  @override
  String get catalogFormats => 'Формат';
  @override
  String get catalogFormatNoOpen => 'не се отвора во Niman';
  @override
  String catalogFromCatalog(String name) => 'Од каталогот $name';
  @override
  String get catalogDownloadIntoLibrary => 'Преземи во библиотеката';
  @override
  String get tabShelf => 'Книги';
  @override
  String get shelfInLibrary => 'Во библиотеката';
  @override
  String shelfFromCatalog(String name) => 'од $name';
  @override
  String get shelfFromACatalog => 'од каталог';
  @override
  String get shelfReading => 'Во читање';
  @override
  String get shelfAll => 'Сите';
  @override
  String get shelfFound => 'Пронајдени';
  @override
  String get shelfUnread => 'Непрочитани';
  @override
  String get shelfRead => 'Прочитани';
  @override
  String get shelfComics => 'Стрипови';
  @override
  String get shelfKind => 'Формат';
  @override
  String get shelfState => 'Состојба на читање';
  @override
  String get shelfRating => 'Оцена';
  @override
  String get shelfRatingAny => 'Било која оцена';
  @override
  String get shelfRated => 'Оценети';
  @override
  String get shelfUnrated => 'Неоценети';
  @override
  String shelfStarsAtLeast(int stars) => '$stars ѕвезди или повеќе';
  @override
  String shelfStars(int stars) => '$stars од 5 ѕвезди';

  @override
  String shelfChapters(int count) => '$count погл.';
  @override
  String get shelfWithReview => 'Со рецензија';
  @override
  String get shelfWithHighlights => 'Со истакнувања';
  @override
  String get shelfOrigin => 'Потекло';
  @override
  String get shelfOriginAny => 'Било кое потекло';
  @override
  String get shelfInFolderOnly => 'Само во папката';
  @override
  String get shelfAuthor => 'Автор';
  @override
  String get shelfAuthorAny => 'Било кој автор';
  @override
  String get shelfSeries => 'Серија';
  @override
  String get shelfSeriesAny => 'Било која серија';
  @override
  String get shelfFindName => 'Најди име';
  @override
  String get shelfYourRating => 'Вашата оцена';
  @override
  String get shelfRatingHint =>
      'Допрете ја повторно избраната ѕвезда за да ја отстраните';
  @override
  String get shelfReview => 'Рецензија';
  @override
  String get shelfReviewHint => 'Што мислите за неа?';
  @override
  String get shelfReviewWhere =>
      'Се чува на почетокот на белешката со анотации на книгата';
  @override
  String shelfReadOn(String date) => 'Прочитана на $date';
  @override
  String get shelfMarkRead => 'Означи како прочитана';
  @override
  String get shelfMarkUnread => 'Означи како непрочитана';
  @override
  String get shelfReadAgain => 'Читај повторно од почеток';
  @override
  String get shelfBookDetails => 'За книгата';
  @override
  String get shelfVerdictFailed =>
      'Белешката на книгата не можеше да се запише';
  @override
  String get shelfSaveCopy => 'Зачувај копија…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Не успеа за $failed од $total книги';
  @override
  String get shelfTrashOff =>
      'Корпата е исклучена: книга избришана тука не би можела да се врати';
  @override
  String get shelfOpenPlace => 'Отвори го местото';
  @override
  String get shelfSearch => 'Барај по книгите';
  @override
  String get shelfSearchHint => 'Наслов или автор';
  @override
  String get shelfSort => 'Подреди по';
  @override
  String get shelfSortLastRead => 'Последно читање';
  @override
  String get shelfSortUnread => 'Прво непрочитаните';
  @override
  String get shelfSortTitle => 'Наслов';
  @override
  String get shelfSortAdded => 'Датум на додавање';
  @override
  String get shelfSortChapters => 'Поглавја';
  @override
  String get shelfFilters => 'Филтри';
  @override
  String get shelfClearFilters => 'Исчисти ги филтрите';
  @override
  String get shelfNoBooks =>
      'Сè уште нема книги. Тука се појавуваат EPUB, PDF и стриповите од '
      'библиотеката.';
  @override
  String get shelfNoMatch => 'Ниту една книга не одговара на овие филтри.';
  @override
  String get shelfLoadFailed => 'Книгите не можеа да се прочитаат.';
  @override
  String get catalogStorageFull => 'На уредот нема повеќе слободен простор.';
  @override
  String get catalogStorageFailed =>
      'Во папката на библиотеката не може да се пишува.';
  @override
  String get catalogDownloadNotBook => 'Каталогот не прати книга.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ не е преземена. $reason';
  @override
  String get booksFolderDefault => 'Книги';
  @override
  String get unknownAuthorFolder => 'Непознат автор';
  @override
  String get catalogDownloadFolderTitle => 'Папка за преземања';
  @override
  String get catalogDownloadFolderHint =>
      'Книгите одат тука, по една папка за автор.';
  @override
  String get catalogReadOnline => 'Читај онлајн';
  @override
  String get catalogPageNotPicture => 'Каталогот не прати слика.';
  @override
  String get catalogPagesNotListed =>
      'Каталогот не го прати списокот на страници на овој стрип.';
  @override
  String get catalogPublicTitle => 'Јавни каталози';
  @override
  String get catalogPublicAdded => 'Додадено';
  @override
  String get catalogPublicGutenberg =>
      'Бесплатни книги во јавна сопственост, на многу јазици';
  @override
  String get catalogPublicTextos => 'Бесплатна класична литература на шпански';
  @override
  String get catalogPublicWolneLektury =>
      'Бесплатна полска литература и училишна лектира';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Формат';
  @override
  String get convertHow => 'Како';
  @override
  String get convertWhere => 'Каде';
  @override
  String get convertHowBooks => 'Како, за книгите';
  @override
  String get convertHowFile => 'Една датотека по белешка';
  @override
  String get convertHowFileDetail => 'Потпапките остануваат како што се';
  @override
  String get convertHowBook => 'Една книга';
  @override
  String get convertHowBookDetail => 'Секоја белешка е поглавје';
  @override
  String get convertHowZip => 'Сè во еден zip';
  @override
  String get convertHowZipDetail => 'Една датотека за испраќање';
  @override
  String get convertHowOnePdf => 'Еден PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Секоја белешка на нова страница, прво содржината';
  @override
  String get convertReasonPdfTooLarge =>
      'Белешките се преголеми за еден PDF. Направете zip.';
  @override
  String get convertPerChapterBooks => 'Папка за секоја книга';
  @override
  String get convertWhereOutsideFiles =>
      'Во нова папка, на место што ќе го изберете';
  @override
  String get convertWhereOutsideMixed =>
      'Само датотеките на белешките; книгите и веб-страниците стануваат '
      'белешки во библиотеката';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Во $folder · допрете за промена';
  @override
  String get convertWhereBeside => 'Покрај оригиналите';
  @override
  String get convertWhereBesideDetail =>
      'Секој резултат покрај својата датотека';
  @override
  String convertLeftOut(String names) =>
      'Нема што да се претвори, изоставено: $names';
  @override
  String convertKindNotes(int n) => 'Белешки: $n';
  @override
  String convertKindBooks(int n) => 'Книги: $n';
  @override
  String convertKindPages(int n) => 'Веб-страници: $n';
  @override
  String get convertOriginalsStay => 'Оригиналите остануваат каде што се.';
  @override
  String get convertCounting => 'Се бројат белешките…';
  @override
  String get convertNoNotes => 'Овде нема белешка за претворање.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Датотеката не можеше да се прочита.';
  @override
  String get convertReasonPrint => 'Страницата не можеше да се отпечати.';
  @override
  String get convertReasonOther => 'Нешто тргна наопаку со оваа датотека.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Прекини';
  @override
  String get convertStopping => 'Се прекинува…';
  @override
  String get convertPaused => 'Паузирано додека апликацијата е во заднина';
  @override
  String get convertPreparing => 'Се подготвува…';
  @override
  String get convertBusy => 'Друго претворање веќе е во тек.';
  @override
  String get convertReportDone => 'Претворањето е завршено';
  @override
  String get convertReportProblems => 'Некои датотеки не беа претворени';
  @override
  String get convertReportStopped => 'Претворањето е прекинато';
  @override
  String get convertReportNone => 'Ништо не беше претворено';
  @override
  String convertReportConverted(int n) => 'Претворени: $n';
  @override
  String convertReportIn(String place) => 'Во $place';
  @override
  String convertReportFailed(int n) => 'Непретворени: $n';
  @override
  String convertReportNotReached(int n) => 'Недостигнати: $n';
  @override
  String get convertReportDiskFull =>
      'Дискот е полн, па остатокот не беше претворен.';
  @override
  String get convertReportNoEngine =>
      'Програмата за печатење PDF повеќе ја нема, па остатокот не беше '
      'претворен.';
  @override
  String get convertClose => 'Затвори';
  @override
  String get convertNeedsLibrary =>
      'Отворете библиотека за да претворате датотеки.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Претворањето не успеа: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Претвори…';
  @override
  String get convertLibraryCommand => 'Претвори библиотека…';
  @override
  String get convertBookCommand => 'Претвори книга…';
  @override
  String get convertPageCommand => 'Претвори веб-страница…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Прилози';
  @override
  String get attachmentsManage => 'Управувај со прилозите';
  @override
  String get attachmentsManageSubtitle =>
      'Сите датотеки во библиотеката, со големината и белешките што ги '
      'користат';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count датотека, $size'
      : '$count датотеки, $size';
  @override
  String get attachmentsNone => 'Сè уште нема прилози';
  @override
  String get attachmentsImages => 'Слики';
  @override
  String get attachmentsAudio => 'Аудио';
  @override
  String get attachmentsDocuments => 'Документи';
  @override
  String get attachmentsOther => 'Друго';
  @override
  String get attachmentsUnused => 'Некористени';
  @override
  String get attachmentsDuplicates => 'Дупликати';
  @override
  String attachmentUsedIn(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? 'Се користи во $notes белешка'
      : 'Се користи во $notes белешки';
  @override
  String attachmentNotes(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? '$notes белешка'
      : '$notes белешки';
  @override
  String get attachmentNotUsed => 'Не се користи';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count некористена датотека, $size'
      : '$count некористени датотеки, $size';
  @override
  String get attachmentsUnusedNone => 'Сите датотеки се користат';
  @override
  String get attachmentsUnusedWait =>
      'Библиотеката сè уште се чита. Некористените датотеки ќе се појават '
      'кога читањето ќе заврши.';
  @override
  String get attachmentsUnusedBooks =>
      'Книгите, PDF и стриповите никогаш не се прикажуваат тука.';
  @override
  String get attachmentNoUse => 'Не е најдена употреба';
  @override
  String get attachmentsCheckFirst => 'Прво проверете';
  @override
  String get attachmentsCheckFirstHint =>
      'Ниедна врска не води овде, но името стои во текстот на некоја белешка.';
  @override
  String attachmentNamedIn(String note) => 'Спомната во $note';
  @override
  String get attachmentNamedInTrash => 'Спомната во белешка во корпата';
  @override
  String attachmentsTrashed(int count) => 'Преместени во корпата: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Да се избрише засекогаш $count датотека ($size)?'
      : 'Да се избришат засекогаш $count датотеки ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Корпата е исклучена во оваа библиотека, па датотеките не може да се '
      'вратат. Постарите верзии на белешките не се проверуваат: некоја '
      'можеби сè уште ги спомнува.';
  @override
  String attachmentsKept(int count) =>
      'Задржани, бидејќи нешто ги користи: $count';
  @override
  String get attachmentsNotSaved =>
      'Отворена белешка не можеше да се зачува, па ништо не е преместено.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 1 && groups % 100 != 11
      ? '$groups група, може да се ослободат $size'
      : '$groups групи, може да се ослободат $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Датотеките со иста големина се читаат и се споредуваат.';
  @override
  String get attachmentsDuplicatesFind => 'Најди дупликати';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Читање датотеки: $done од $total';
  @override
  String get attachmentsDuplicatesNone => 'Ниедна датотека не се повторува';
  @override
  String attachmentIdentical(int count, String size) =>
      'Идентични датотеки: $count, секоја по $size';
  @override
  String get attachmentKeepOne => 'Задржи една';
  @override
  String get attachmentsKeepOneHint =>
      'Белешките што ги користат другите копии ќе водат до онаа што ја '
      'задржувате, а копиите одат во корпата.';
  @override
  String get attachmentsStayTitle => 'Некои копии остануваат';
  @override
  String get attachmentUsedElsewhere => 'Се користи надвор од белешките';
  @override
  String get attachmentNameUnsure => 'Името не може да се пребара';
  @override
  String get attachmentsUnusedUnread =>
      'Не можеа да се прочитаат сите датотеки, па не може да се каже кои се '
      'некористени. Ништо не е преместено.';
  @override
  String attachmentFrees(String size) => 'Ослободува $size';
  @override
  String get attachmentStayLink =>
      'Врска до датотеката не можеше да се промени';
  @override
  String get attachmentStayNamed => 'Името сè уште стои во некој текст';
  @override
  String get attachmentStayChanged => 'Ова веќе не е истата датотека';
  @override
  String get attachmentStayFile => 'Датотеката не можеше да се премести';
  @override
  String attachmentsUndoLeft(int count) => 'Не можеше да се врати: $count';
  @override
  String attachmentsUnread(int count) => 'Не можеа да се прочитаат: $count';

  @override
  String get renameRulesTitle => 'Преименувај со правила';

  @override
  String get renameRulesHint => 'Правилата се применуваат одозгора надолу.';

  @override
  String get renameRulesRecipe => 'Рецепт';

  @override
  String get renameRulesRecipeDateFirst => 'Датум на почеток';

  @override
  String get renameRulesRecipeNumbered => 'Нумерирано по ред';

  @override
  String get renameRulesRecipeAuthorFirst => 'Автор на почеток';

  @override
  String get renameRulesRecipeNone => 'Без правила';

  @override
  String get renameRulesRecipeSave => 'Зачувај како рецепт';

  @override
  String get renameRulesRecipeDelete => 'Избриши го рецептот';

  @override
  String get renameRulesRuleClean => 'Исчисти';

  @override
  String get renameRulesRuleDate => 'Датум';

  @override
  String get renameRulesRuleCase => 'Големи букви';

  @override
  String get renameRulesRuleNumber => 'Нумерирање';

  @override
  String get renameRulesCleanUnderscores => 'Долни црти во празни места';

  @override
  String get renameRulesCleanSpaces => 'Вишок празни места';

  @override
  String get renameRulesCleanCopies => '„(1)“ кај копиите';

  @override
  String get renameRulesCleanAccents => 'Акценти';

  @override
  String get renameRulesDateFormat => 'Напиши го вака';

  @override
  String get renameRulesDateNone => 'Отстрани го';

  @override
  String get renameRulesPlace => 'Каде';

  @override
  String get renameRulesPlaceStart => 'На почеток';

  @override
  String get renameRulesPlaceEnd => 'На крај';

  @override
  String get renameRulesPlaceStay => 'Каде што е';

  @override
  String get renameRulesCaseSentence => 'Прва буква голема';

  @override
  String get renameRulesCaseTitle => 'Секој Збор Со Голема';

  @override
  String get renameRulesCaseLower => 'сè со мали букви';

  @override
  String get renameRulesCaseUpper => 'СÈ СО ГОЛЕМИ БУКВИ';

  @override
  String get renameRulesFindBroken => 'Изразот не е целосен: правилото чека.';

  @override
  String get renameRulesTooSlow => 'Изразот трае предолго: сменете го.';

  @override
  String get renameRulesNumberFrom => 'Почни од';

  @override
  String get renameRulesNumberDigits => 'Цифри';

  @override
  String get renameRulesTwins => 'Ако две датотеки би имале исто име';

  @override
  String get renameRulesTwinsNumber => 'Додај 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Задржи го старото име';

  @override
  String get renameRulesTwinNumbered => 'Името е зафатено: нумерирано';

  @override
  String get renameRulesTwinLeft => 'Името е зафатено: останува исто';

  @override
  String renameRulesLinksFollow(int count) => 'Врски што ќе следат: $count';

  @override
  String get renameRulesNothing => 'Ниедно име не се менува';

  @override
  String renameRulesDone(int count) => 'Преименувани: $count';

  @override
  String get renameRulesUndoAll => 'Врати сè';

  @override
  String get renameRulesUndone => 'Имињата се повторно како порано.';

  @override
  String get renameRulesRules => 'Правила';

  @override
  String get renameRulesExample => 'Според пример';

  @override
  String get renameRulesExampleHint =>
      'Напишете едно име како што го сакате: Niman ги наоѓа правилата '
      'што го даваат.';

  @override
  String get renameRulesExampleAnother => 'Уште еден пример';

  @override
  String get renameRulesExampleFound => 'Најдени правила';

  @override
  String get renameRulesExampleNone =>
      'Ниедно правило не го дава ова име: важи само за оваа датотека.';

  @override
  String get renameRulesExampleEdit => 'Уреди ги правилата';

  @override
  String get renameRulesEmpty =>
      'Нема правила: изберете рецепт или додајте правило.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Сервер Niman';
  @override
  String get srvPreview =>
      'Серверот Niman е нов: работи, но сè уште се испробува. Вашите датотеки '
      'остануваат како и секогаш на секој уред; чувајте резервна копија од '
      'нив.';
  @override
  String get srvAddress => 'Адреса или врска';
  @override
  String get srvAddressAbout =>
      'Адресата на вашиот сервер или врска што сте ја добиле: покана или '
      'врска направена на друг ваш уред.';
  @override
  String get srvContinue => 'Продолжи';
  @override
  String get srvSetupAbout =>
      'Овој сервер е нов. При стартувањето испиша код за поставување: кој ќе '
      'го внесе, станува сопственик на серверот.';
  @override
  String get srvSetupCode => 'Код за поставување';
  @override
  String get srvYourName => 'Вашето име, како што го гледаат другите';
  @override
  String get srvRecoverAbout =>
      'Овој сервер веќе се користи. За да влезете со овој уред, направете '
      'врска на друг ваш уред (Синхронизација, „Вашите уреди“, „Додај уред“) '
      'или внесете го тука кодот за враќање.';
  @override
  String srvInvited(String from, String title) =>
      '$from споделува „$title“ со вас';
  @override
  String get srvJoinMerges =>
      'Она што е во оваа библиотека и она што е на серверот стануваат едно. '
      'Ништо не се брише: каде што датотека се разликува, избирате вие.';
  @override
  String get srvChooseLibrary => 'Која библиотека';
  @override
  String get srvNewLibrary => 'Оваа библиотека, нова на серверот';
  @override
  String srvCopiedLibrary(String path) =>
      'Копија од библиотеката каква што беше: $path';
  @override
  String get srvRecoveryTitle => 'Код за враќање';
  @override
  String get srvRecoveryBody =>
      'Вашите белешки се шифрирани и серверот не може да ги отвори. Ако ги '
      'изгубите сите уреди, овој код е единствениот пат назад. Напишете го на '
      'хартија; кој го има, може да прочита сè.';
  @override
  String get srvRecoveryKept => 'Го запишав';
  @override
  String get srvRecoveryAbout =>
      'Единствениот пат назад ако ги изгубите сите уреди';
  @override
  String get srvRecoveryMissing =>
      'Сè уште не е запишан: без него со уредите го губите и она што е на '
      'серверот';
  @override
  String get srvLinkQr => 'Врската како QR-код';
  @override
  String get srvRoleOwner => 'Сопственик';
  @override
  String get srvRoleOwnerAbout => 'Чита, пишува и одлучува кој уште учествува';
  @override
  String get srvRoleEditor => 'Може да пишува';
  @override
  String get srvRoleEditorAbout => 'Чита и менува сè';
  @override
  String get srvRoleReader => 'Може да чита';
  @override
  String get srvRoleReaderAbout => 'Чита и не може ништо да смени';
  @override
  String get srvPeople => 'Луѓе';
  @override
  String srvYou(String name) => '$name (вие)';
  @override
  String get srvThroughLibrary => 'од библиотеката';
  @override
  String get srvInvite => 'Покани некого';
  @override
  String get srvInviteAbout => 'Врска за едно лице, важи три дена';
  @override
  String get srvInviteRole => 'Што смее тоа лице?';
  @override
  String srvInviteTitle(String title) => 'Покана за „$title“';
  @override
  String get srvInviteBody =>
      'Испратете ја оваа врска на едно лице: работи еднаш, во рок од три '
      'дена. Се вметнува во Niman, Синхронизација, Сервер Niman.';
  @override
  String get srvChangeRole => 'Смени што смее тоа лице';
  @override
  String srvRemovePersonTitle(String name) => 'Да се отстрани $name?';
  @override
  String get srvRemovePersonBody =>
      'Отсега тоа лице не добива ништо ново. Она што веќе го има на своите '
      'уреди останува таму.';
  @override
  String get srvLeave => 'Напушти ја оваа библиотека';
  @override
  String get srvLeaveAbout =>
      'Повеќе не се синхронизира со овој уред. Вашите датотеки тука '
      'остануваат.';
  @override
  String get srvDevices => 'Вашите уреди';
  @override
  String get srvDevicesAbout => 'Додајте уште еден или отстранете изгубен';
  @override
  String get srvThisDevice => 'Овој уред';
  @override
  String get srvUnnamedDevice => 'Уред без име';
  @override
  String srvSeen(String when) => 'Последен пат тука: $when';
  @override
  String get srvAddDevice => 'Додај уред';
  @override
  String get srvAddDeviceAbout => 'Врска за друг ваш уред, важи половина час';
  @override
  String get srvAddDeviceBody =>
      'Отворете го Niman на другиот уред, Синхронизација, Сервер Niman, и '
      'вметнете ја оваа врска или насочете ја камерата кон неа. Дава пристап '
      'до сè што имате на серверот: не ја праќајте никому.';
  @override
  String get srvRemoveDevice => 'Отстрани го овој уред';
  @override
  String get srvRemoveDeviceBody =>
      'Повеќе не може да се синхронизира, а вашите клучеви се менуваат. '
      'Добивате нов код за враќање: стариот престанува да важи.';
  @override
  String get srvConnected => 'Поврзано';
  @override
  String get srvNotConnected => 'Не е поврзано';
  @override
  String get srvSharedFolder => 'Споделена папка';
  @override
  String get srvSharedNote => 'Споделена белешка';
  @override
  String get srvShareAction => 'Сподели…';
  @override
  String get srvShare => 'Сподели';
  @override
  String srvShareTitle(String name) => 'Да се сподели „$name“?';
  @override
  String get srvShareFolderBody =>
      'Останува каде што е во вашата библиотека, со сè што содржи. Потоа '
      'поканувате луѓе, секого да чита или да пишува.';
  @override
  String get srvShareNoteBody =>
      'Останува каде што е во вашата библиотека, а сликите што ги покажува '
      'одат со неа. Потоа поканувате луѓе, секого да чита или да пишува.';
  @override
  String get srvUnshare => 'Прекини со споделување';
  @override
  String get srvUnshareAbout =>
      'Сите други го губат пристапот; она што веќе го имаат на своите уреди '
      'останува таму. Во вашата библиотека ништо не се менува.';
  @override
  String get srvPage => 'Страницата на серверот';
  @override
  String get srvPageAbout =>
      'Состојба, статистика и поставки на серверот, во прелистувачот';
  @override
  String get srvLiveTitle => 'Пишување заедно во живо';
  @override
  String get srvLiveAbout =>
      'Кога белешка е отворена на две места, секој ги гледа буквите и '
      'покажувачот на другиот';
  @override
  String srvLiveWith(String names) => 'Сега тука: $names';
  @override
  String get srvReadOnly =>
      'Оваа белешка можете да ја читате, но не и да ја менувате';
  @override
  String get srvPlainTitle => 'Читлива копија на серверот';
  @override
  String get srvPlainAbout =>
      'Серверот ги запишува датотеките и во папка, за отворање и резервни '
      'копии. Кој го води серверот, може да ги чита.';
  @override
  String get srvPlainOff =>
      'Папката се брише од серверот, а библиотеката добива нов клуч.';
  @override
  String get srvVersions => 'На серверот';
  @override
  String get srvVersionsAbout => 'Верзии од сите уреди';
  @override
  String get srvDeleted => 'Избришано на серверот';
  @override
  String get srvDeletedAbout =>
      'Датотеки избришани од кој било уред, што можете да ги вратите';
  @override
  String srvRestored(String path) => 'Вратено: $path';
  @override
  String get srvEraseBody =>
      'Датотеката и сите нејзини верзии се бришат од серверот и никој не може '
      'да ги врати.';
  @override
  String get srvNothing => 'Тука нема ништо';
  @override
  String get srvErrorOffline => 'Серверот не одговара.';
  @override
  String get srvErrorNoAccount =>
      'Серверот не го познава овој уред или повеќе не го познава.';
  @override
  String get srvErrorLinkGone =>
      'Оваа врска е веќе искористена или е престара. Побарајте друга.';
  @override
  String get srvErrorWrongCode => 'Овој код не важи или повеќе не важи.';
  @override
  String get srvErrorWrongRecovery => 'Ова не е код за враќање на овој сервер.';
  @override
  String get srvErrorAlreadySetUp => 'Овој сервер веќе има сопственик.';
  @override
  String get srvErrorAlreadyIn => 'Веќе сте внатре.';
  @override
  String get srvErrorLastOwner =>
      'Мора да има барем еден сопственик. Прво направете сопственик некој '
      'друг.';
  @override
  String get srvErrorCreating =>
      'На овој сервер само сопственикот може да додава библиотеки. Побарајте '
      'покана.';
  @override
  String get srvErrorFull => 'Библиотеката нема повеќе место на серверот.';
  @override
  String get srvErrorSharedAlready =>
      'Нешто во неа веќе се споделува. Прво прекинете го тоа споделување.';
  @override
  String get srvErrorRights => 'Тоа не смеете да го правите тука.';
  @override
  String get srvErrorVersion =>
      'Верзиите на апликацијата и серверот се премногу далечни. Ажурирајте ја '
      'постарата.';
  @override
  String get srvErrorNotAServer => 'На оваа адреса нема сервер Niman.';
  @override
  String srvErrorOther(String why) => 'Не успеа: $why';
  @override
  String get sealTitle => 'Шифрирање на овој уред';
  @override
  String get sealAbout =>
      'Датотеките на оваа библиотека се шифрирани на овој уред и ги отвора '
      'само Niman, со лозинка.';
  @override
  String get sealAboutOthers =>
      'Другите програми повеќе не можат да ги отворат тука, а имињата на '
      'датотеките и папките сè уште можат да се прочитаат. Другите ваши уреди '
      'и серверот не се менуваат.';
  @override
  String get sealAboutForget =>
      'Без лозинката никој повеќе не може да ги отвори овие датотеки. '
      'Запишете ја.';
  @override
  String get sealAboutLess =>
      'Виџетите не покажуваат ништо од оваа библиотека, а потсетниците не '
      'кажуваат за што се.';
  @override
  String get sealAgain => 'Лозинката уште еднаш';
  @override
  String get sealDiffer => 'Двете лозинки не се исти.';
  @override
  String get sealShort => 'Употребете барем 8 знаци.';
  @override
  String get sealWrong => 'Тоа не е лозинката.';
  @override
  String get sealKeep => 'Отвори без прашување на овој уред';
  @override
  String get sealKeepAbout =>
      'Клучот го чува системот. Кој може да го користи овој уред, може да ја '
      'отвори библиотеката.';
  @override
  String get sealStart => 'Шифрирај ја библиотеката';
  @override
  String get sealWorking => 'Шифрирање на датотеките';
  @override
  String get sealOpening => 'Отстранување на шифрирањето';
  @override
  String get sealWait =>
      'Оставете го Niman отворен. Ако се прекине, ништо не се губи: '
      'продолжува при следното отворање на библиотеката.';
  @override
  String sealProgress(String done, String all) => '$done од $all датотеки';
  @override
  String get sealDone => 'Библиотеката е шифрирана.';
  @override
  String get sealUndone => 'Библиотеката повеќе не е шифрирана.';
  @override
  String sealLeft(String files) =>
      'Овие датотеки не можеа да се сменат и се какви што беа: $files';
  @override
  String sealAsk(String name) => '„$name“ е шифрирана';
  @override
  String get sealOthers => 'Други библиотеки';
  @override
  String get sealLock => 'Заклучи сега';
  @override
  String get sealLockAbout =>
      'Ја затвора библиотеката и следниот пат ја бара лозинката';
  @override
  String get sealChange => 'Смени ја лозинката';
  @override
  String get sealNew => 'Нова лозинка';
  @override
  String get sealChanged => 'Лозинката е сменета.';
  @override
  String get sealStop => 'Отстрани го шифрирањето';
  @override
  String get sealStopAbout =>
      'Кој може да го користи овој уред, пак ќе може да ги чита датотеките.';
  @override
  String get sealReminder => 'Потсетник';
  @override
  String get sealReminderAbout => 'Отворете го Niman за да го прочитате.';
  @override
  String get sealCopied =>
      'Ова е читлива копија: она што ќе го смените во неа не се враќа во '
      'библиотеката.';
  @override
  String srvOutside(String files) =>
      'Нејзините белешки покажуваат датотеки што не се во неа: $files. Оние '
      'со кои ја споделувате нема да ги гледаат.';
  @override
  String get srvBringIn => 'Премести ги во неа и сподели';
  @override
  String get srvShareWithout => 'Сподели без нив';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ е споделена: сите во неа ќе го видат она што ќе го '
      'преместите таму.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ е споделена: она што ќе го извадите од неа исчезнува за оние '
      'со кои ја споделувате.';
  // End of the sync server.
}
