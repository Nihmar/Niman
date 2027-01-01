// The Bulgarian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class BulgarianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'януари',
    'февруари',
    'март',
    'април',
    'май',
    'юни',
    'юли',
    'август',
    'септември',
    'октомври',
    'ноември',
    'декември',
  ];
  @override
  List<String> get monthNamesShort => const [
    'ян',
    'фев',
    'март',
    'апр',
    'май',
    'юни',
    'юли',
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
    'сряда',
    'четвъртък',
    'петък',
    'събота',
    'неделя',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'пн',
    'вт',
    'ср',
    'чт',
    'пт',
    'сб',
    'нд',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Кошът';
  @override
  String get trashOpenTitle => 'Отвори коша';
  @override
  String get trashUseTitle => 'Използвай коша';
  @override
  String get trashSubtitle => 'Ако е изключено, изтриването е окончателно';
  @override
  String get trashAutoEmptyTitle => 'Автоматично изпразване на коша';
  @override
  String get trashAutoEmptySubtitle =>
      'Старите изтривания изчезват завинаги при отваряне на библиотеката';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Никога'
      : days == 1
      ? '1 ден'
      : '$days дни';
  @override
  String get debugLogsTitle => 'Джурнали за отключване';
  @override
  String get debugLogsSubtitle =>
      'Записва събитията на програмата в буфер в паметта';
  @override
  String get lineNumbersTitle => 'Номера на редовете';
  @override
  String get lineNumbersSubtitle =>
      'Показва колоната с номера на редовете в редактора';
  @override
  String get readableLineLengthTitle => 'Четима дължина на реда';
  @override
  String get readableLineLengthSubtitle =>
      'Текстът на бележката стои в центрирана колона вместо по цялата ширина '
      'на прозореца';
  @override
  String get noteColumnWidthTitle => 'Ширина на колоната';
  @override
  String get noteColumnWidthSubtitle =>
      'Колко широка е колоната на бележката; 100% е стандартната';
  @override
  String get keyboardOnOpenTitle => 'Клавиатура при отваряне';
  @override
  String get keyboardOnOpenSubtitle =>
      'Показва клавиатурата веднага щом се отвори бележка. Ако е изключено — '
      'при първото докосване.';
  @override
  String get editorKindSource => 'Изходен код на Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Текстът с неговите символи, например # и **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Форматиран текст, редактира се директно';
  @override
  String get editorKindLastOn => 'Поне един редактор трябва да остане включен';
  @override
  String get settingsFolderToCreate => 'за създаване';
  @override
  String get settingsFolderOnUse =>
      'Липсваща папка се създава при първото ѝ използване.';
  @override
  String get settingsFolderIsFile => 'Има файл с това име';
  @override
  String get settingsFolderUnreadable => 'Не може да се прочете';
  @override
  String get settingsSearchHint => 'Търсене в настройките';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 намерена настройка' : '$count намерени настройки';
  @override
  String get settingsSearchNothing =>
      'Няма настройка с това име. Опитайте с по-кратка дума или отворете:';
  @override
  String get settingsSearchFeaturesHint => 'Всичко, което може да се включи';
  @override
  String get settingsWordsThemes =>
      'тъмно, светло, тъмна тема, нощен режим, нощ, цветове';
  @override
  String get settingsWordsTextSize =>
      'голям текст, малък текст, мащаб, увеличи, по-големи букви';
  @override
  String get settingsWordsSpelling =>
      'правопис, печатни грешки, грешки, червено подчертаване';
  @override
  String get settingsWordsSync =>
      'резервно копие, архив, облак, парола, акаунт, други устройства';
  @override
  String get settingsWordsShortcuts =>
      'клавиши, комбинации от клавиши, бързи клавиши, клавиатура';
  @override
  String get settingsWordsFolders =>
      'път, местоположение, къде се пазят файловете';
  @override
  String get settingsWordsClock => 'часовник, часа';
  @override
  String get settingsWordsTray =>
      'минимизиране, фон, икона, бутон за затваряне';
  @override
  String get settingsWordsFeatures =>
      'готов набор, включване, изключване, скриване, опростяване';
  @override
  String get settingsWordsAbout =>
      'относно, версия, информация, помощ, съобщи за проблем';
  @override
  String get settingsWordsProperties => 'метаданни, заглавна част, полета';
  @override
  String get settingsWordsOcr => 'сканиране, снимка, текст от изображения';
  @override
  String get settingsWordsTranscription => 'глас, диктовка, реч в текст, запис';
  @override
  String get settingsWordsTrash =>
      'възстановяване, изтрити бележки, стари версии';
  @override
  String get settingsWordsReminders => 'известия, предупреждения, аларма';
  @override
  String get settingsWordsNavigation =>
      'долна лента, раздели, меню, начална страница';
  @override
  String get settingsWordsStudy =>
      'флашкарти, разпределено повторение, тестета, преговор';
  @override
  String get settingsWordsIndex =>
      'поправка, липсващи бележки, търсенето не намира';
  @override
  String get settingsWordsDictionaries =>
      'значение, определение, търсене на дума, речник';
  @override
  String get settingsToggleOn => 'Вкл.';
  @override
  String get settingsToggleOff => 'Изкл.';
  @override
  String settingTurnOnFirst(String setting) => 'Първо включете „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Превключване към WYSIWYG редактор';
  @override
  String get switchToSourceTooltip =>
      'Превключване към изходен Markdown '
      'код';
  @override
  String get switchToSourceLabel => 'Изходник';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Изглед и четене';
  @override
  String get settingsSectionEditor => 'Редактор';
  @override
  String get settingsEditorLook => 'Изглед на редактора';
  @override
  String get settingsEditorTidy => 'Подреждане на Markdown';
  @override
  String get settingsSectionReminders => 'Напомняния';
  @override
  String get keyboardShortcutsTitle => 'Клавишни комбинации';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Библиотека $name';
  @override
  String get settingsGroupLibraryHint => 'важи само за тази библиотека';
  @override
  String get settingsGroupAppHint => 'важи за всички библиотеки';
  @override
  String get settingsAreaGeneral => 'Общи';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Език, област за известия, актуализации' : 'Език, актуализации';
  @override
  String get settingsAreaHelp => 'Помощ и инфо';
  @override
  String get settingsHelpHint =>
      'Команди, пищов за Markdown, дневник на промените, диагностика';
  @override
  String get settingsAppearanceHint => 'Текст, книги, комикси';
  @override
  String get settingsSectionDiagnostics => 'Диагностика';
  @override
  String get settingsAreaJournal => 'Дневник и календар';
  @override
  String get settingsJournalHint => 'Записи, събития, напомняния';
  @override
  String get settingsAreaIndex => 'Индекс и търсене';
  @override
  String get settingsIndexHint => 'PDF файлове и книги, поправка на индекса';
  @override
  String get settingsSectionSearchMisses => 'Ако търсенето не намира бележка';
  @override
  String get reindexSubtitle =>
      'Прочита бележките от диска отново. Опитайте първо това.';
  @override
  String get rebuildIndexSubtitle =>
      'Започва от нулата. Бележките не се променят.';
  @override
  String get settingsAreaTransfer => 'Импортиране, преобразуване, експортиране';
  @override
  String get settingsSectionImport => 'Импортиране';
  @override
  String get settingsSectionConvert => 'Преобразуване';
  @override
  String get settingsSectionCalendars => 'Календари';
  @override
  String get settingsScopeDevice => 'само на това устройство';
  @override
  String get settingsScopeLibrary => 'за тази библиотека, на всички устройства';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Папки и пътища';
  @override
  String get settingsAreaTrashHistory => 'Кош и история';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Нужна е свързана физическа клавиатура';
  @override
  String get settingsSectionUpdates => 'Актуализации';
  @override
  String get autoUpdateTitle => 'Автоматични актуализации';
  @override
  String get autoUpdateSubtitle =>
      'Проверява GitHub Releases при стартиране и на всеки 6 часа';
  @override
  String get checkForUpdatesTitle => 'Провери за актуализации';
  @override
  String updateAvailableMessage(Object version) => 'Niman $version е наличен';
  @override
  String get updateUpToDate => 'Niman е актуален';
  @override
  String get updateNoneFound => 'Все още не е намерена нова версия';
  @override
  String get updateCheckFailed => 'Проверката за актуализации е неуспешна';
  @override
  String get updateInstallerStarted => 'Инсталаторът е стартиран';
  @override
  String updateDownloading(Object percent) => 'Изтегляне… $percent%';
  @override
  String get updateLater => 'По-късно';
  @override
  String get updateInstallPermissionTitle =>
      'Разрешете инсталирането на актуализацията';
  @override
  String get updateInstallPermissionBody =>
      'Android пита веднъж, преди Niman да може да инсталира свои '
      'актуализации. Включете „Разрешаване от този източник“ за Niman и се '
      'върнете: инсталирането ще продължи.';
  @override
  String get updateOpenSettings => 'Отвори настройките';
  @override
  String get updateInstallerFailed => 'Инсталаторът не се отвори';
  @override
  String get updateInstallPermissionMissing =>
      'Актуализацията не може да се инсталира, докато Niman няма '
      'разрешение да инсталира приложения. Изтегленият файл е '
      'запазен: „Изтегляне“ го инсталира без ново изтегляне.';
  @override
  String get updateReleasePage => 'Страница на версията';
  @override
  String get updateTestingBuild =>
      'Тестовите версии не се актуализират сами: инсталирайте следващата '
      'ръчно.';
  @override
  String get updateFromAppStore => 'App Store поддържа Niman актуален.';
  @override
  String get updateFromReleasePage =>
      'На компютър Niman не се обновява сам: изтеглете новата версия от '
      'GitHub и я инсталирайте както тази.';
  @override
  String get settingsSpellCheckTitle => 'Проверка за правопис';
  @override
  String get settingsSpellCheckSubtitle =>
      'Подчертава правописни грешки докато пишете.';
  @override
  String get spellCheckDictionaryTitle => 'Словар';
  @override
  String get spellCheckDictionarySystem => 'Системен по подразбиране';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Избор на словари';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Изберете всички езици, на които е написана библиотеката. Думата '
      'минава, ако някой от избраните словари я разпознае; без избор — '
      'езикът на системата.';
  @override
  String get spellCheckNoDictionaries =>
      'Не са намерени словари в тази система.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Проверка за правопис';
  @override
  String get spellCheckTitle => 'Правопис';
  @override
  String get spellCheckEmpty => 'Няма правописни грешки.';
  @override
  String get spellLanguageLabel => 'Език на бележката';
  @override
  String get spellLanguageAuto => 'Езици на библиотеката';
  @override
  String get spellLanguageMissing =>
      'Няма речник за този език: бележката не се проверява.';
  @override
  String get spellCheckUnavailable =>
      'hunspell не е инсталиран в тази система.';
  @override
  String get spellCheckNoSuggestions => 'Няма предложения';
  @override
  String spellCheckCount(int count) => '$count за преглед';
  @override
  String spellCheckLine(int line) => 'ред $line';
  @override
  String get addWordToDictionary => 'Добави в речника';
  @override
  String get spellCheckIgnore => 'Пропусни';

  @override
  String indentWidthValue(int spaces) => '$spaces интервала';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Яркост';
  @override
  String get themeBrightnessSubtitle =>
      'Светла, тъмна или настройка на устройството';
  @override
  String get themeBrightnessSystem => 'Система';
  @override
  String get themeBrightnessDay => 'Светла';
  @override
  String get themeBrightnessNight => 'Тъмна';
  @override
  String get themeTitle => 'Тема';
  @override
  String get themePaletteSystem => 'Система';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Теми';
  @override
  String get themesInUse => 'Използва се';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Нова тема';
  @override
  String get themeNewName => 'Име';
  @override
  String get themeNewStartFrom => 'Начало от';
  @override
  String get themeNewRandom => 'Случайни цветове';
  @override
  String get themeNameTaken => 'Вече има тема с това име';
  @override
  String themeDeleteBody(String name) =>
      'Да изтриете „$name“? Цветовете му ще изчезнат завинаги.';
  @override
  String get themeDuplicate => 'Дублиране';
  @override
  String get themeMenuTooltip => 'Действия с тема';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Редактиране';
  @override
  String get themeEditorTitle => 'Редактиране на тема';
  @override
  String get themeEditorChrome => 'Интерфейс';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Списъци със задачи (todo.txt)';
  @override
  String get themeEditorCalendar => 'Календар';
  @override
  String get calendarNewEvent => 'Ново събитие';
  @override
  String get calendarAdd => 'Добави';
  @override
  String get calendarEndOptional => 'Край (по избор)';
  @override
  String get calendarRemindMe => 'Напомни ми';
  @override
  String calendarRemindBefore(int minutes) => '$minutes мин. преди';
  @override
  String get calendarLinePreview => 'Редът, както ще бъде записан';
  @override
  String get calendarAddEvent => 'Добави събитие';
  @override
  String get calendarOpenInFile => 'Отвори в calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Напомняне в $time';
  @override
  String get calendarEndsNever => 'Никога не свършва';
  @override
  String calendarEndsOn(String date) => 'Свършва на $date';
  @override
  String get calendarSkipAction => 'Пропусни';
  @override
  String get calendarScopeEditTitle => 'Редактирай повтарящо се събитие';
  @override
  String get calendarScopeDeleteTitle => 'Изтрий повтарящо се събитие';
  @override
  String get calendarScopeThis => 'Това събитие';
  @override
  String get calendarScopeFollowing => 'Това и следващите събития';
  @override
  String get calendarScopeAll => 'Всички събития';
  @override
  String get calendarEventDay => 'Ден';
  @override
  String get journalCalendarTitle => 'Календар';
  @override
  String get journalCalendarNewTabTitle => 'Отваряне на записите в нов раздел';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Запис, отворен от календара, получава собствен раздел, вместо да '
      'заеме мястото на отворената бележка. На телефон всички бележки и '
      'без това остават отворени.';
  @override
  String get journalEventTimesTitle => 'Часове на събитията';
  @override
  String get journalEventTimesSubtitle =>
      'Както са записани във файла, или като часовник във вашата зона';
  @override
  String get journalEventTimesWritten => 'Както са записани';
  @override
  String get journalEventTimesClock => 'Часовник';
  @override
  String get themeEditorRolesHint =>
      'Всеки цвят е с името, което използва експортираният файл';
  @override
  String get themeEditorDiscardTitle => 'Отказ от промените';
  @override
  String get themeEditorDiscardBody =>
      'Цветовете, които променихте, не са запазени';
  @override
  String get themeEditorDiscard => 'Откажи';
  @override
  String get themeEditorBadColor => 'Използвайте #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Изнасяне';
  @override
  String themeExportDone(String where) => 'Темата е изнесена в $where';
  @override
  String themeFileFailed(String error) =>
      'Темата не може да бъде преместена: $error';
  @override
  String get themeImport => 'Внасяне';
  @override
  String get themeImportInvalid => 'Този файл не е тема на Niman';
  @override
  String themeImportVersion(int version) =>
      'Тази тема е от по-нова версия на Niman (версия $version)';
  @override
  String themeImportBadRole(String role) => 'Файлът не дава цвят за „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Размер на текста в интерфейса';
  @override
  String get uiTextScaleSubtitle =>
      'Дървото, картите и диалоговите прозорци; върху системната '
      'настройка';
  @override
  String get noteTextScaleTitle => 'Размер на текста в бележките';
  @override
  String get noteTextScaleSubtitle =>
      'Редакторът и прегледът винаги са синхронизирани';
  @override
  String get sourceFontTitle => 'Шрифт на редактора за изходния текст';
  @override
  String get sourceFontSubtitle =>
      'Шрифтът на панела с изходния текст; прегледът запазва шрифта на '
      'бележката';
  @override
  String get sourceFontMonospace => 'Моноширинен';
  @override
  String get sourceFontSansSerif => 'Без серифи';
  @override
  String get sourceFontSerif => 'Със серифи';
  @override
  String get epubLookTitle => 'Облик на книгите';
  @override
  String get epubLookSubtitle =>
      'Тема, шрифт и размер на текста на EPUB книгите, отделно от бележките';
  @override
  String get epubSameAsApp => 'Както в приложението';
  @override
  String get epubFontTitle => 'Шрифт';
  @override
  String get epubFontSerif => 'Серифен';
  @override
  String get epubFontSans => 'Безсерифен';
  @override
  String get epubFontMono => 'Моноширинен';
  @override
  String get epubTextSizeTitle => 'Размер на текста';
  @override
  String get epubScopeThis => 'Тази книга';
  @override
  String get epubScopeAll => 'Всички книги';
  @override
  String get epubScopeThisHint => 'Промененото тук важи само за тази книга';
  @override
  String get epubScopeAllHint => 'За книгите без собствени настройки';
  @override
  String get epubUseSharedLook => 'Използване на стойностите за всички книги';
  @override
  String get epubThemeForAll => 'Този раздел важи за всички книги';
  @override
  String get epubTwoPagesTitle => 'Две страници на широк екран';
  @override
  String get epubHyphenateTitle => 'Сричкопренасяне';
  @override
  String get epubHyphenateMissing => 'Няма за езика на тази книга';
  @override
  String get epubIndentTitle => 'Отстъп на първия ред';
  @override
  String get epubWeightTitle => 'Дебелина на текста';
  @override
  String get epubWeightOnlyLiterata => 'Само с Literata';
  @override
  String get epubTabText => 'Текст';
  @override
  String get epubTabParagraphs => 'Абзаци';
  @override
  String get epubTabPage => 'Страница';
  @override
  String get epubLetterSpacingTitle => 'Разстояние между буквите';
  @override
  String get epubWordSpacingTitle => 'Разстояние между думите';
  @override
  String get epubLineSpacingTitle => 'Междуредие';
  @override
  String get epubParagraphSpacingTitle => 'Разстояние между абзаците';
  @override
  String get epubMarginTitle => 'Полета';
  @override
  String get epubColumnAsNotes => 'Като в бележките';
  @override
  String get epubJustifyTitle => 'Двустранно подравняване';
  @override
  String get epubSpacingNone => 'Няма';
  @override
  String get epubResetTab => 'Нулиране на този раздел';
  @override
  String get epubColumnFull => 'Текстът вече запълва екрана';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % от книгата · глава $chapter от $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Глава ≈ $chapter · Книга ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes мин' : '$hours ч $minutes мин';
  @override
  String get epubProgressShowBook => 'Покажи напредъка в книгата';
  @override
  String get epubProgressShowTime => 'Покажи оставащото време';
  @override
  String get epubProgressShowChapter => 'Покажи напредъка в главата';
  @override
  String get epubMoreTooltip => 'Още за тази книга';

  @override
  String get epubEditAction => 'Редактиране на текста';

  @override
  String get epubEditFromHere => 'Редактиране оттук';

  @override
  String get epubEditPreviousChapter => 'Предишна глава';

  @override
  String get epubEditNextChapter => 'Следваща глава';

  @override
  String get epubEditChecking =>
      'Проверява се дали тази книга може да се редактира…';

  @override
  String get epubEditNeedsLibrary =>
      'Добавете книгата в библиотеката, за да я редактирате.';

  @override
  String get epubEditProtected =>
      'Тази книга е защитена (DRM): не може да се редактира.';

  @override
  String get epubEditSigned =>
      'Тази книга е подписана от издателя: промяна би нарушила подписа.';

  @override
  String get epubEditUnsupportedZip =>
      'Файлът на тази книга е устроен по начин, който не позволява безопасно '
      'презаписване.';

  @override
  String get epubEditNotABook => 'Този файл не е книга във формат EPUB.';

  @override
  String get epubEditUnreadable =>
      'Тази книга не можа да бъде прочетена, за да се провери.';

  @override
  String epubEditLocked(String reason) => 'Само за четене: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Тази глава не може да се редактира: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Няма промени'
      : count == 1
      ? '$count променен абзац'
      : '$count променени абзаца';

  @override
  String get epubEditDraftKept => 'Чернова, запазена на това устройство';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '$count абзац за запазване' : '$count абзаца за запазване';

  @override
  String get epubEditStripMerged =>
      'Книгата е променена, след като сте написали тези промени. Те са '
      'приложени отново там, където текстът съвпада.';

  @override
  String get epubEditContinue => 'Продължи редактирането';

  @override
  String get epubEditDiscard => 'Откажи';

  @override
  String get epubEditDiscardTitle => 'Да се откажат ли промените?';

  @override
  String get epubEditDiscardBody =>
      'Незапазените промени в тази книга ще бъдат загубени. Това не може да '
      'се отмени.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '$count от вашите абзаци не можа да бъде поставен в променената книга'
      : '$count от вашите абзаци не можаха да бъдат поставени в променената '
            'книга';

  @override
  String get epubEditShow => 'Покажи';

  @override
  String get epubEditUnplacedTitle =>
      'Абзаци, които не можаха да бъдат поставени';

  @override
  String get epubEditUnplacedBody =>
      'Книгата е променена, след като сте написали тези абзаци. Те се пазят '
      'тук, докато ги поставите там, където им е мястото, или ги отхвърлите.';

  @override
  String get epubEditCopy => 'Копирай';

  @override
  String get epubEditDismiss => 'Отхвърли';

  @override
  String get epubEditBookChanged =>
      'Книгата е променена на диска, откакто е отворена. Чете се отново.';

  @override
  String get epubEditLoadFailed =>
      'Тази глава не можа да бъде отворена за редактиране.';

  @override
  String epubEditEditorLabel(String chapter) => 'Редактиране: $chapter';

  @override
  String get epubEditLineBreak => 'Нов ред в абзаца';

  @override
  String get epubEditNewParagraph => 'Нов абзац';

  @override
  String get epubEditLeaveTitle => 'Да излезете ли с незапазени промени?';

  @override
  String get epubEditLeaveBody =>
      'Промените ви още не са запазени в книгата. Задръжте ги като чернова на '
      'това устройство, за да продължите по-късно, или ги откажете: това не '
      'може да се отмени.';

  @override
  String get epubEditLeaveKeep => 'Запази черновата и излез';

  @override
  String get epubEditPreviousChange => 'Предишна промяна';

  @override
  String get epubEditNextChange => 'Следваща промяна';

  @override
  String get epubEditNoChangeToShow =>
      'В текста няма какво да се покаже: останалите промени са изтрити абзаци.';

  @override
  String get epubEditReadTooltip =>
      'Обратно към четенето. Промените ви остават като чернова на това '
      'устройство.';

  @override
  String get epubEditSaveTooltip =>
      'Прегледайте промените, после ги запазете в книгата';

  @override
  String get epubEditCancelTooltip =>
      'Излизане от редактора. Ако има промени, вие избирате какво да стане с '
      'тях.';

  @override
  String get epubReplaceTitle => 'Замяна в книгата';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Резултати: $hits · глави: $chapters';

  @override
  String epubReplaceChosen(int count) => 'избрани: $count';

  @override
  String get epubReplaceChooseAll => 'Избери всички резултати';

  @override
  String get epubReplaceScope =>
      'Търси се в заглавия, абзаци, елементи на списъци, цитати и бележки '
      'под линия; не и в таблици и код.';

  @override
  String epubReplaceButton(int count) => 'Замени избраните ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ става „$after“';

  @override
  String epubReplaceDone(int count) => 'Заменени: $count.';

  @override
  String epubReplaceLeft(int count) => 'Незаменени: $count';

  @override
  String get epubReplaceWhyLocked => 'в текст, който не може да се редактира';

  @override
  String get epubReplaceWhyChanged => 'текстът междувременно се промени';

  @override
  String get epubReplaceWhyEmpties => 'от абзаца не би останало нищо';

  @override
  String get epubReplaceWhyLink => 'връзка би останала без текст';

  @override
  String get epubReplaceWhyUnwritable =>
      'думите не могат да бъдат записани там';

  @override
  String get epubReplaceWhyUnopened => 'главата не можа да бъде отворена';

  @override
  String get epubLockBytes =>
      'текстът ѝ не може да се запише обратно байт по байт';

  @override
  String get epubLockNotXml => 'главата не е правилно оформена';

  @override
  String get epubLockNoBody => 'главата няма основна част';

  @override
  String get epubLockNotTraced =>
      'мястото ѝ в книгата не можа да бъде намерено';

  @override
  String get epubLockSeveralElements =>
      'състои се от няколко елемента на книгата';

  @override
  String get epubLockMergedCells => 'таблица със слети клетки';

  @override
  String get epubLockNestedTable => 'таблица в таблица';

  @override
  String get epubLockUnevenRows =>
      'таблица, чиито редове имат различен брой клетки';

  @override
  String get epubLockSvg => 'векторна рисунка';

  @override
  String get epubLockFormula => 'формула';

  @override
  String get epubLockForeign =>
      'съдържа елемент, който текстът не може да запази';

  @override
  String get epubLockMissingPicture => 'картина, която книгата няма';

  @override
  String get epubLockCode => 'код';

  @override
  String get epubLockTerm => 'термин от списък с определения';

  @override
  String get epubLockCallout => 'изнесен блок или диаграма';

  @override
  String get epubLockTextAfterList => 'думи след вложен списък';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML блок';

  @override
  String get epubLockLinkDefinition => 'дефиниция на връзка';

  @override
  String get epubLockColumns => 'колони';

  @override
  String get epubLockAppBlock => 'блок, който книгата не може да съдържа';

  @override
  String get epubLockContents => 'съдържанието на книгата';

  @override
  String epubFailNotStorable(String what) =>
      'Книгата не може да съхрани това: $what.';

  @override
  String get epubFailNoteAdded =>
      'Не може да се добави бележка под линия: бележките под линия на една '
      'глава принадлежат на цялата книга.';

  @override
  String get epubFailNoteStillCited =>
      'Текстът на бележка под линия беше премахнат, докато главата още я '
      'цитира.';

  @override
  String get epubFailDanglingNote =>
      'Има препратка към бележка под линия, която не съществува.';

  @override
  String get epubFailTableColumns =>
      'Колоните на таблица не могат да се добавят или премахват.';

  @override
  String get epubFailTableAlignment =>
      'На колоните на таблица не може да се зададе подравняване.';

  @override
  String get epubFailTaskBox =>
      'Не може да се добави или премахне отметка от елемент на списък.';

  @override
  String get epubFailKindChange => 'Блокът не може да стане блок от този вид.';

  @override
  String get epubFailNoPlace => 'В главата няма място за този блок.';

  @override
  String get epubFailFormatting =>
      'Форматирането на този абзац не може да се променя.';

  @override
  String get epubFailRunsMerge =>
      'Ако това се премахне, текстът от двете му страни ще се слее в един '
      'абзац.';

  @override
  String get epubFailItemShape =>
      'Елемент на списък или бележка под линия може да съдържа само един блок.';

  @override
  String get epubFailEmptyChapter => 'В главата не би останал текст.';

  @override
  String get epubFailUnreadable =>
      'Блок от книгата не можа да бъде прочетен безопасно.';

  @override
  String get epubFailMismatch =>
      'Главата не би се прочела обратно така, както е написана.';

  @override
  String get epubFailMalformed => 'Главата не би била правилно оформена.';

  @override
  String get epubEditElsewhere => 'Тази книга се редактира на друго място.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 променен абзац в „$book“'
      : '$count променени абзаца в „$book“';

  @override
  String get epubReviewWorking => 'Прочитат се вашите промени…';

  @override
  String get epubReviewKindChanged => 'Променено';

  @override
  String get epubReviewKindReformatted => 'Променено форматиране';

  @override
  String get epubReviewKindAdded => 'Добавено';

  @override
  String get epubReviewKindRemoved => 'Премахнато';

  @override
  String get epubReviewKindMoved => 'Преместено';

  @override
  String get epubReviewBefore => 'Преди';

  @override
  String get epubReviewAfter => 'След';

  @override
  String get epubReviewUndo => 'Отмени тази промяна';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 отметка във вашите бележки се обновява'
      : '$count отметки във вашите бележки се обновяват';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 отметка остава в бележката си, но в книгата вече няма място за нея'
      : '$count отметки остават в бележките си, но в книгата вече няма място '
            'за тях';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 открояване следва текста'
      : '$count открояния следват текста';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 анотация следва текста'
      : '$count анотации следват текста';

  @override
  String epubReviewBookmarks(int count) =>
      count == 1 ? '1 отметка следва текста' : '$count отметки следват текста';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 връзка към тази книга се обновява'
      : '$count връзки към тази книга се обновяват';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 откъс вече няма място в книгата. Откроеното остава в бележката.'
      : '$count откъса вече нямат място в книгата. Откроеното остава в '
            'бележките.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 цитат, който сте променили в бележките си, е оставен непроменен.'
      : '$count цитата, които сте променили в бележките си, са оставени '
            'непроменени.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 бележка не можа да бъде прочетена. Опитва се отново при запазване.'
      : '$count бележки не можаха да бъдат прочетени. Опитват се отново при '
            'запазване.';

  @override
  String get epubReviewTrash =>
      'Книгата във вида, в който беше, отива в коша, откъдето можете да я '
      'възстановите.';

  @override
  String epubReviewSyncSize(String size) =>
      'Синхронизацията ще изпрати целия файл отново ($size).';

  @override
  String get epubReviewNoTrash =>
      'Кошът е изключен: няма начин да се върнете към книгата във вида, в '
      'който беше.';

  @override
  String get epubReviewNoTrashConfirm => 'Запази без връщане назад';

  @override
  String get epubReviewCannot => 'Този абзац не може да бъде записан';

  @override
  String get epubReviewGoTo => 'Към абзаца';

  @override
  String get epubReviewSave => 'Запази в книгата';

  @override
  String get epubReviewDiscardAll => 'Откажи всички';

  @override
  String get epubReviewKeepWriting => 'Продължи писането';

  @override
  String get epubCoverMenu => 'Задай корица…';

  @override
  String get epubCoverTitle => 'Задай корица';

  @override
  String get epubCoverCurrent => 'Текуща корица';

  @override
  String get epubCoverNew => 'Нова корица';

  @override
  String get epubCoverChoose => 'Избери изображение…';

  @override
  String get epubCoverFromLibrary => 'От библиотеката…';

  @override
  String get epubCoverPaste => 'Постави изображение';

  @override
  String get epubCoverLink => 'Адрес на изображение';

  @override
  String get epubCoverClipboardEmpty => 'В клипборда няма изображение.';

  @override
  String get epubCoverNotAPicture =>
      'Това не е изображение, което Niman може да прочете.';

  @override
  String get epubCoverTooLarge => 'Това изображение е твърде голямо.';

  @override
  String get epubRewriteUnsaved =>
      'Тази книга се редактира или има незапазени промени. Запазете ги или '
      'ги откажете, след което опитайте отново.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Междувременно книгата е променена на диска и нищо не е записано. '
      'Опитайте отново.';

  @override
  String get epubCoverSet => 'Корицата е зададена.';

  @override
  String get epubCoverSetTrash =>
      'Корицата е зададена. Книгата във вида, в който беше, е в кошчето.';

  @override
  String get epubDetailsMenu => 'Редактиране на данните…';

  @override
  String get epubDetailsTitle => 'Редактиране на данните';

  @override
  String get epubDetailsTitleMissing => 'Книгата трябва да има заглавие.';

  @override
  String get epubDetailsAddAuthor => 'Добавяне на автор';

  @override
  String get epubDetailsSortedAs => 'Подредено като';

  @override
  String get epubDetailsNumber => 'Номер';

  @override
  String get epubDetailsNumberWrong => 'Напишете число, например 3 или 2.5.';

  @override
  String get epubDetailsYear => 'Година';

  @override
  String get epubDetailsYearWrong =>
      'Напишете годината с цифри, например 1923.';

  @override
  String get epubDetailsPublisher => 'Издател';

  @override
  String get epubDetailsLanguageWrong =>
      'Напишете код на език, например bg, en или pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Идентификатор: $id';

  @override
  String get epubDetailsSubjects => 'Теми';

  @override
  String get epubDetailsAddSubject => 'Добавяне на тема';

  @override
  String get epubDetailsDescriptionNote =>
      'Това описание има форматиране, което се губи, ако го промените.';

  @override
  String get epubDetailsSavedTrash =>
      'Запазено в книгата. Книгата във вида, в който беше, е в кошчето.';

  @override
  String get epubContentsDamaged =>
      'Съдържанието на тази книга е във файл с грешки и не може да се '
      'редактира.';

  @override
  String get epubContentsEdit => 'Редактиране на съдържанието';

  @override
  String get epubContentsNone => 'Тази книга няма съдържание.';

  @override
  String get epubContentsAddHere => 'Добавяне на запис тук';

  @override
  String get epubContentsFind => 'Намиране на заглавията в текста';

  @override
  String get epubContentsNoHeadings =>
      'В текста няма заглавия, които още да не са в съдържанието.';

  @override
  String get epubContentsNote =>
      'Премахването на запис не премахва главата: текстът, откроените места '
      'и връзките остават, където са.';

  @override
  String get epubContentsNotShown =>
      'Не се показва при четене: няма заглавие или няма какво да отвори.';

  @override
  String get epubContentsFromText => 'От текста';

  @override
  String get epubContentsDiffers =>
      'Тази книга има две съдържания, за по-нови и за по-стари четци, и те '
      'не са еднакви. След записване ще бъдат.';

  @override
  String get epubContentsOnlyStart =>
      'Нищо в тази глава не може да се отбележи, затова записът отваря '
      'началото ѝ.';

  @override
  String get epubContentsEmpty => 'Съдържанието трябва да има поне един запис.';

  @override
  String epubContentsLevel(int level) => 'Ниво $level';

  @override
  String get shelfDescriptionMore => 'Показване на още';

  @override
  String get shelfDescriptionLess => 'Показване на по-малко';

  @override
  String get epubReviewUnplacedNote => 'Не е поставен: остава в черновата ви';

  @override
  String get epubReviewEmpty => 'Няма какво да се запази.';

  @override
  String get epubReviewBroken => 'Промените не можаха да бъдат прегледани.';

  @override
  String get epubReviewBrokenChanged =>
      'Книгата е променена на диска. Върнете се в редактора: книгата ще бъде '
      'прочетена отново.';

  @override
  String get epubSaving => 'Запазване…';

  @override
  String get epubSaved => 'Запазено в книгата.';

  @override
  String get epubSaveChanged =>
      'Книгата е променена на диска, докато сте писали. Промените ви са '
      'приложени към новия ѝ текст: прегледайте ги и запазете отново.';

  @override
  String get epubSaveUnverified =>
      'Новата книга не съвпадна със старата, затова нищо не е променено.';

  @override
  String get epubSaveRefused =>
      'Тази книга вече не може да се редактира, затова нищо не е променено.';

  @override
  String get epubSaveUnwritable =>
      'Книгата не можа да бъде записана: няма място или права. Нищо не е '
      'променено.';

  @override
  String get epubSaveStale =>
      'Текстът се промени, докато промените се проверяваха. Прегледайте ги и '
      'запазете отново.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Книгата е запазена, но 1 бележка не можа да бъде обновена.'
      : 'Книгата е запазена, но $count бележки не можаха да бъдат обновени.';

  @override
  String get epubSaveTryAgain => 'Опитай отново';

  @override
  String get epubSaveUnexpected =>
      'Книгата не можа да бъде запазена. Нищо не е променено; подробностите '
      'са в дневника.';

  @override
  String get epubShowControlsHint => 'Покажи контролите';
  @override
  String get epubStatusClockTitle => 'Час на цял екран';
  @override
  String get epubStatusBatteryTitle => 'Батерия на цял екран';
  @override
  String get epubStatusSubtitle => 'Докато четете книга на цял екран';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Четене на глас';
  @override
  String get readAloudFromHere => 'Четене на глас оттук';
  @override
  String get readAloudStop => 'Спиране на четенето';
  @override
  String get readAloudPrevious => 'Предишен абзац';
  @override
  String get readAloudNext => 'Следващ абзац';
  @override
  String get readAloudPause => 'Пауза';
  @override
  String get readAloudResume => 'Продължаване';
  @override
  String readAloudSpeed(String speed) => 'Скорост $speed';
  @override
  String get readAloudSpeedTitle => 'Скорост';
  @override
  String get readAloudVoice => 'Глас';
  @override
  String get readAloudVoiceTitle => 'Глас и скорост';
  @override
  String readAloudVoiceNumber(int n) => 'Глас $n';
  @override
  String get readAloudDefault => 'Глас по подразбиране';
  @override
  String get readAloudLanguage => 'Език';
  @override
  String get readAloudFromBook => 'от книгата';
  @override
  String get readAloudOnDevice => 'на устройството';
  @override
  String get readAloudNeedsNetwork => 'изисква мрежа';
  @override
  String readAloudListen(String voice) => 'Чуйте: $voice';
  @override
  String get readAloudSettings => 'Настройки за преобразуване на текст в говор';
  @override
  String get readAloudBackToVoice => 'Обратно към гласа';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · абзац $paragraph от $paragraphs';
  @override
  String get readAloudPaused => 'На пауза';
  @override
  String get readAloudDeviceVoice => 'глас на устройството';
  @override
  String readAloudNoVoiceTitle(String language) => 'Няма глас за $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Тази книга е на $language, но устройството няма глас за този език. '
      'Можете да инсталирате глас в системните настройки за преобразуване на '
      'текст в говор или да я четете с гласа по подразбиране.';
  @override
  String get readAloudUseDefault => 'Използване на гласа по подразбиране';
  @override
  String get readAloudInstallVoice => 'Инсталиране на глас';
  @override
  String get readAloudSample => 'Ето как чете този глас.';
  @override
  String get readAloudChannel => 'Четене на глас';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Формат на връзката';
  @override
  String get linkTypeSubtitle => 'Какво бутонът за връзка вписва в редактора';
  @override
  String get linkTypeWikilink => 'Вики връзка';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Обновяване на връзките след преименуване или преместване';
  @override
  String get linkUpdateSubtitle =>
      'Какво се случва с връзките към преименувана или преместена бележка или '
      'папка';
  @override
  String get linkUpdateAutomatic => 'Автоматично';
  @override
  String get linkUpdateAsk => 'Питай всеки път';
  @override
  String get linkUpdateNever => 'Никога';
  @override
  String get linkUpdateAskTitle => 'Да се обновят ли връзките?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Бележки, сочещи към преместеното: $notes. Да се обновят ли техните '
      'връзки?';
  @override
  String get linkUpdateConfirm => 'Обнови';
  @override
  String get linkUpdateKeep => 'Остави без промяна';
  @override
  String get newItemLocationTitle => 'Нови бележки и папки отиват в';
  @override
  String get newItemLocationRoot => 'Корен на библиотеката';
  @override
  String get newItemLocationOpenNote => 'Папката на отворената бележка';
  @override
  String get indentWidthTitle => 'Ширина на отстъпа';
  @override
  String get indentWidthSubtitle =>
      'Брой интервали, добавени на всяко ниво на отстъп в редактора';
  @override
  String get languageTitle => 'Език';
  @override
  String get languageSubtitle => 'Език на самата програма';
  @override
  String get languageSystem => 'Система';
  @override
  String get weekStartTitle => 'Първи ден от седмицата';
  @override
  String get weekStartSubtitle =>
      'С кой ден календарите започват седмицата. По подразбиране този на '
      'системата; избраният тук ден важи на всяко устройство на библиотеката.';
  @override
  String get weekStartSystem => 'Система';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Добавете елемент';
  @override
  String get listAddTooltip => 'Добавете елемент';
  @override
  String get listEmpty => 'Все още няма елементи';
  @override
  String get listDragHandleLabel => 'Сменете реда на елементите';
  @override
  String get shoppingListName => 'Списък за пазаруване';
  @override
  String get checklistName => 'Контролен списък';
  @override
  String get shoppingQuantityLabel => 'Количество';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Все още няма записи';
  @override
  String get audioRecord => 'Запиши';
  @override
  String get audioStop => 'Спри';
  @override
  String get audioPlay => 'Пусни';
  @override
  String get audioDelete => 'Изтрий записа';
  @override
  String get audioImport => 'Импортирай аудиофайл';
  @override
  String get audioRecording => 'Записване…';
  @override
  String get audioPermissionDenied =>
      'Достъпът до микрофона е отказан — нужен е за записване.';
  @override
  String get newAudioNoteTitle => 'Нова гласова бележка';
  @override
  String get newAudioNoteDefault => 'Моят запис';
  @override
  String get showAudioTooltip => 'Покажи записите';
  @override
  String get audioMessageHint => 'Напишете бележка…';
  @override
  String get audioSend => 'Изпрати';
  @override
  String get audioRename => 'Презаглави записа';
  @override
  String get audioDescriptionHint => 'Опишете този запис…';
  @override
  String get audioEditDescription => 'Редактирай описанието';
  @override
  String get audioCopyDescription => 'Копирай описанието';
  @override
  String get audioDescriptionCopied => 'Описанието е копирано';
  @override
  String get audioDeleteNote => 'Изтрий бележката';
  @override
  String get audioEditNote => 'Редактирай бележката';
  @override
  String get audioPause => 'Пауза';
  @override
  String get audioSpeed => 'Скорост на възпроизвеждане';
  @override
  String get audioEditTitle => 'Редактиране на заглавието';
  @override
  String get audioTitleHint => 'Заглавие на записа…';
  @override
  String audioUntitled(int n) => 'Запис $n';
  @override
  String get audioMoreActions => 'Още действия';
  @override
  String get audioDiscardRecording => 'Отхвърляне на записа';
  @override
  String get audioPauseRecording => 'Пауза на записа';
  @override
  String get audioResumeRecording => 'Продължи записа';
  @override
  String get audioRecordingPaused => 'На пауза';
  @override
  String get audioSavingRecording => 'Запазване…';

  @override
  String get audioSlideUpToLock => 'Плъзнете нагоре за заключване';
  @override
  String get audioPlayFailed => 'Аудиото не можа да се възпроизведе';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Бърза бележка';
  @override
  String get trayOpen => 'Отвори Niman';
  @override
  String get trayQuit => 'Изход';
  @override
  String get closeToTrayTitle => 'Затваряне в областта за известия';
  @override
  String get closeToTraySubtitle =>
      '× на прозореца скрива Niman и го оставя да работи, така напомнянията '
      'продължават да идват. Излиза се от менюто на иконата.';
  @override
  String get shortcutNewTodo => 'Нова задача';
  @override
  String get shortcutNewNote => 'Нова бележка';
  @override
  String get shortcutNewList => 'Нов списък';
  @override
  String get shortcutNewAudio => 'Нова гласова бележка';
  @override
  String get shortcutToggleSidebar => 'Покажи или скрий филтъра';
  @override
  String get shortcutCloseTab => 'Затвори текущата бележка';
  @override
  String get shortcutReopenTab => 'Отвори отново затворения раздел';
  @override
  String get shortcutNextTab => 'Следваща отворена бележка';
  @override
  String get shortcutPreviousTab => 'Предишна отворена бележка';
  @override
  String get shortcutNoteBack => 'Назад';
  @override
  String get shortcutNoteForward => 'Напред';
  @override
  String get shortcutEditorSection => 'В редактора';
  @override
  String get shortcutFormatSection => 'Форматиране';
  @override
  String get shortcutCursorSection => 'Курсор и избор';
  @override
  String get cursorWordLeft => 'Дума наляво';
  @override
  String get cursorWordRight => 'Дума надясно';
  @override
  String get cursorRowStart => 'Начало на показания ред';
  @override
  String get cursorRowEnd => 'Край на показания ред';
  @override
  String get cursorLineStart => 'Начало на реда';
  @override
  String get cursorLineEnd => 'Край на реда';
  @override
  String get cursorNoteStart => 'Начало на бележката';
  @override
  String get cursorNoteEnd => 'Край на бележката';
  @override
  String get cursorParagraphUp => 'Предишен параграф';
  @override
  String get cursorParagraphDown => 'Следващ параграф';
  @override
  String get cursorPageUp => 'Страница нагоре';
  @override
  String get cursorPageDown => 'Страница надолу';
  @override
  String get cursorDeleteWordBefore => 'Изтриване на думата преди';
  @override
  String get cursorDeleteWordAfter => 'Изтриване на думата след';
  @override
  String get cursorDeleteToLineStart => 'Изтриване до началото на реда';
  @override
  String get cursorDeleteToLineEnd => 'Изтриване до края на реда';
  @override
  String cursorSelect(String what) => 'Избери: $what';
  @override
  String get shortcutFind => 'Търси';
  @override
  String get shortcutReplace => 'Намери и замени';
  @override
  String get shortcutSavingNote =>
      'Промените се запазват автоматично, така че няма клавишна комбинация '
      'за записване.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Зареждане…';
  @override
  String get noteStatusSaving => 'Запазване…';
  @override
  String get noteStatusUnsaved => 'Незапазено';
  @override
  String get noteStatusSaved => 'Запазено';
  @override
  String get noteStatusError => 'Грешка';
  @override
  String get noteStatusSaveFailed => 'Не е запазено · опитай пак';
  @override
  String get noteSaveFailedSnack =>
      'Бележката не можа да бъде запазена. Niman ще опита отново.';
  @override
  String get noteStatusGone => 'Липсва на диска · запази отново';
  @override
  String get noteGoneSnack =>
      'Тази бележка вече не е на диска. Текстът ѝ се пази тук — '
      'докоснете състоянието, за да я запазите отново.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Не може да се запази „$name“. Текстът ѝ се пази в паметта.';
  @override
  String get noteChangedOnDisk =>
      'Друга програма е променила тази бележка. Онази версия е запазена в '
      'историята.';
  @override
  String get noteNotText =>
      'Този файл не е текстова бележка, затова Niman не може да го покаже тук.';
  @override
  String get noteReadAsWindows1252 =>
      'Този файл не е в UTF-8, затова е прочетен като Windows-1252. При '
      'запис ще бъде записан в UTF-8.';
  @override
  String get noteLoadFailed => 'Тази бележка не можа да бъде отворена.';
  @override
  String get noteLoadMissing => 'Файлът на тази бележка вече го няма на диска.';
  @override
  String get noteLoadDenied => 'Niman няма разрешение да чете тази бележка.';
  @override
  String get noteLoadLocked =>
      'Друга програма използва тази бележка. Опитайте отново след малко.';
  @override
  String wordCount(int count) => count == 1 ? '1 дума' : '$count думи';
  @override
  String wordGoalTooltip(int count, int goal) => 'Цел за думи: $count / $goal';
  @override
  String get outlineTooltip => 'Структура';
  @override
  String get outlineNoHeadings => 'Няма заглавия';
  @override
  String get outlineNoTitle => '(без заглавие)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Получер';
  @override
  String get toolbarItalic => 'Курсив';
  @override
  String get toolbarStrikethrough => 'Зачеркано';

  @override
  String get toolbarHighlight => 'Открояване';
  @override
  String get toolbarSuperscript => 'Надстрочен индекс';
  @override
  String get toolbarUnderline => 'Подчертано';
  @override
  String get toolbarLink => 'Връзка';
  @override
  String get toolbarCode => 'Кодов блок';
  @override
  String get toolbarImage => 'Вмъкване на изображение';
  @override
  String get toolbarTable => 'Таблица';

  @override
  String get toolbarColumns => 'Колони';

  @override
  String get columnsLeft => 'Лява колона';

  @override
  String get columnsRight => 'Дясна колона';
  @override
  String get tableRow => 'Ред';
  @override
  String get tableColumn => 'Колона';
  @override
  String get tableAddRowAbove => 'Вмъкни ред отгоре';
  @override
  String get tableAddRowBelow => 'Вмъкни ред отдолу';
  @override
  String get tableMoveRowUp => 'Премести реда нагоре';
  @override
  String get tableMoveRowDown => 'Премести реда надолу';
  @override
  String get tableDuplicateRow => 'Дублирай реда';
  @override
  String get tableDeleteRow => 'Изтрий реда';
  @override
  String get tableAddColumnLeft => 'Вмъкни колона вляво';
  @override
  String get tableAddColumnRight => 'Вмъкни колона вдясно';
  @override
  String get tableMoveColumnLeft => 'Премести колоната наляво';
  @override
  String get tableMoveColumnRight => 'Премести колоната надясно';
  @override
  String get tableAlignLeft => 'Подравни вляво';
  @override
  String get tableAlignCenter => 'Центрирай';
  @override
  String get tableAlignRight => 'Подравни вдясно';
  @override
  String get tableDuplicateColumn => 'Дублирай колоната';
  @override
  String get tableDeleteColumn => 'Изтрий колоната';
  @override
  String get tableSortAscending => 'Сортирай по колона (А → Я)';
  @override
  String get tableSortDescending => 'Сортирай по колона (Я → А)';
  @override
  String get tableAddRow => 'Добави ред';
  @override
  String get tableAddColumn => 'Добави колона';
  @override
  String get cheatsheetTitle => 'Пищов за Markdown';
  @override
  String get cheatsheetCopy => 'Копирай';
  @override
  String get cheatsheetCopied => 'Копирано';
  @override
  String get copyCode => 'Копиране на кода';
  @override
  String get codeCopied => 'Кодът е копиран';
  @override
  String get cheatsheetInsert => 'Вмъкни в бележката';
  @override
  String get cheatHeadings => 'Заглавия';
  @override
  String get cheatEmphasis => 'Удебелен, курсив, зачертан';
  @override
  String get cheatHtmlFormats => 'Подчертан, горен индекс, долен индекс';
  @override
  String get cheatLists => 'Списъци';
  @override
  String get cheatChecklists => 'Списъци със задачи';
  @override
  String get cheatQuotes => 'Цитати';

  @override
  String get cheatCallouts => 'Акцентни блокове';
  @override
  String get cheatLinks => 'Връзки';
  @override
  String get cheatWikilinks => 'Връзки към бележки';
  @override
  String get cheatEmbeds => 'Изображения и вграждания';
  @override
  String get cheatTags => 'Етикети';
  @override
  String get cheatInlineCode => 'Код в изречение';
  @override
  String get cheatCodeBlocks => 'Блокове код';
  @override
  String get cheatMath => 'Математика';
  @override
  String get cheatTables => 'Таблици';

  @override
  String get cheatColumns => 'Колони';
  @override
  String get cheatFootnotes => 'Бележки под линия';
  @override
  String get cheatRule => 'Хоризонтална линия';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB метаданни';
  @override
  String get cheatTemplates => 'Заместители в шаблоните';
  @override
  String get menuAddLink => 'Добави връзка';
  @override
  String get menuAddExternalLink => 'Добави външна връзка';
  @override
  String get menuOpenLink => 'Отвори връзка';
  @override
  String get menuCopyLink => 'Копирай връзка';
  @override
  String get menuFormat => 'Формат';
  @override
  String get menuParagraph => 'Абзац';
  @override
  String get menuInsert => 'Вмъкни';
  @override
  String get menuBody => 'Обикновен текст';
  @override
  String get formatSubscript => 'Долен индекс';
  @override
  String get formatInlineCode => 'Код';
  @override
  String get insertFootnote => 'Бележка под линия';
  @override
  String get insertCallout => 'Акцентен блок';
  @override
  String get insertRule => 'Хоризонтална линия';
  @override
  String get insertCodeBlock => 'Блок код';
  @override
  String get insertMathBlock => 'Математически блок';
  @override
  String get menuHeadingWord => 'Заглавие';
  @override
  String get toolbarHeading => 'Заглавие';
  @override
  String get toolbarList => 'Списък';
  @override
  String get toolbarOrderedList => 'Номериран списък';
  @override
  String get toolbarChecklist => 'Списък със задачи';
  @override
  String get toolbarQuote => 'Цитат';
  @override
  String get toolbarIndent => 'Отстъп';
  @override
  String get toolbarOutdent => 'Премахване на отстъп';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Инструменти';
  @override
  String get formatPanelOpen => 'Панел за форматиране';
  @override
  String get toolbarInlineMath => 'Формула в реда';
  @override
  String get toolbarEmbedNote => 'Вграждане на бележка';
  @override
  String get formatPanelBack => 'Обратно към клавиатурата';
  @override
  String get formatPanelBody => 'Текст';
  @override
  String get formatPanelImage => 'Изображение';
  @override
  String get formatPanelNoImage =>
      'Извън библиотека няма къде да се копира изображението';
  @override
  String get editorToolsTitle => 'Инструменти на редактора';
  @override
  String get toolCountListTitle => 'Преброй списък';
  @override
  String get toolCountListSubtitle =>
      'Обобщава изброеното в редовете като списък с отметки';
  @override
  String get toolCountListNeedsList =>
      'Тази бележка няма списък за преброяване';
  @override
  String get tallySourceLabel => 'Списък';
  @override
  String get tallyCutLabel => 'Чети всеки ред като';
  @override
  String get tallyCutDash => 'Име - стойности';
  @override
  String get tallyCutColon => 'Име: стойности';
  @override
  String get tallyCutCommas => 'Стойности, разделени със запетая';
  @override
  String get tallyCutWhole => 'Целият ред като една стойност';
  @override
  String get tallySortLabel => 'Подредба';
  @override
  String get tallySortCount => 'Най-често първо';
  @override
  String get tallySortAlphabetical => 'По азбучен ред';
  @override
  String get tallySortFirstSeen => 'Както са изброени';
  @override
  String get tallyInsert => 'Вмъкни';
  @override
  String get tallyUpdate => 'Обнови';
  @override
  String get tallyNothingToCount => 'Тук няма какво да се брои';
  @override
  String get headingDialogTitle => 'Ниво на заглавието';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Панел на редактора';
  @override
  String get toolbarSettingsHint =>
      'Плъзгайте, за да смените реда; окото показва или скрива бутон.';
  @override
  String get toolbarShowButton => 'Покажи';
  @override
  String get toolbarHideButton => 'Скрий';
  @override
  String get toolbarResetOrder => 'Възстанови по подразбиране';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Покажи преглед';
  @override
  String get showEditorTooltip => 'Покажи редактор';
  @override
  String get noteModeEdit => 'Редакция';
  @override
  String get noteModeRead => 'Четене';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Търси в бележките';
  @override
  String get searchModeWords => 'Думи';
  @override
  String get searchModeContains => 'Съдържа';
  @override
  String get searchEmptyHint =>
      'Въведете, за да търсите в библиотеката. Добавете филтри като #етикет, '
      'in:папка или status:draft; бутонът ? показва синтаксиса';
  @override
  String get searchTooShortHint => 'Въведете поне 2 символа';
  @override
  String get searchBooksTitle => 'Търсене в PDF файлове и книги';
  @override
  String get searchBooksSubtitle =>
      'Чете на заден план текста на PDF и EPUB файловете в '
      'библиотеката, за да може търсенето да го намира. Отнема от '
      'минути до часове, а думите се пазят във файл само на това '
      'устройство.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Прочетени книги: $done / $total';
  @override
  String searchBooksUnreadable(int count) =>
      'Не можаха да бъдат прочетени: $count';
  @override
  String get searchBooksNone => 'Няма PDF или EPUB файлове в библиотеката';
  @override
  String get searchNoMatches => 'Няма резултати';
  @override
  String get searchLoadMore => 'Покажи още';
  @override
  String get searchFiltersTooltip => 'Филтри';
  @override
  String get searchFilterTag => 'Етикет';
  @override
  String get searchFilterFolder => 'Папка';
  @override
  String get searchFilterModifiedSince => 'Променена от';
  @override
  String get searchFilterModifiedBefore => 'Променена преди';
  @override
  String get searchFilterCreatedSince => 'Създадена от';
  @override
  String get searchFilterCreatedBefore => 'Създадена преди';
  @override
  String get searchFilterHasLinks => 'Има връзки';
  @override
  String get searchFilterHasTasks => 'Има отворени задачи';
  @override
  String get searchFilterType => 'Вид бележка';
  @override
  String get searchFilterLinksTo => 'Сочи към';
  @override
  String get searchOrderRelevance => 'Релевантност';
  @override
  String get searchHelpTitle => 'Синтаксис на търсенето';
  @override
  String get searchHelpWords => 'Двете думи; последната и като начало на дума';
  @override
  String get searchHelpPhrase => 'Точната фраза';
  @override
  String get searchHelpNot => 'Без думата';
  @override
  String get searchHelpOr => 'Едното или другото (OR с главни букви)';
  @override
  String get searchHelpTag => 'Има етикета';
  @override
  String get searchHelpField => 'Поле на frontmatter (важи и status = draft)';
  @override
  String get searchHelpFolder => 'В папката';
  @override
  String get searchHelpDates =>
      'Променена или създадена: година, месец или ден, с > < >= <=';
  @override
  String get searchHelpCompare =>
      'бележки по числото или датата в свойство, също 18..30';
  @override
  String get searchHelpSort =>
      'по реда на свойство; с минус първо най-големите';
  @override
  String get searchHelpLinks => 'Има връзка към друга бележка';
  @override
  String get searchHelpType => 'Бележки от този вид';
  @override
  String get searchHelpLinksTo => 'Бележки, които сочат към бележката';
  @override
  String get searchHelpNotes =>
      'OR свързва две думи или два филтъра; между дума и филтър е просто '
      'думата OR.';
  @override
  String get searchInFolderAction => 'Търсене в тази папка';
  @override
  String get searchRecentTitle => 'Скорошни търсения';
  @override
  String get searchSavedTitle => 'Запазени търсения';
  @override
  String get searchRemoveRecent => 'Премахване от скорошните търсения';
  @override
  String get searchSaveQuery => 'Запазване на това търсене';
  @override
  String get searchUnsaveQuery => 'Премахване от запазените търсения';
  @override
  String get searchSavedMoveToTop => 'Преместване най-горе';
  @override
  String get searchStop => 'Спри';
  @override
  String searchScanning(int scanned, int total) =>
      'Търсене… $scanned от $total бележки';
  @override
  String searchShowingFirst(int shown, int total) => 'Първите $shown от $total';
  @override
  String searchTasksAndEvents(int count) => 'Задачи и събития · $count';
  @override
  String searchInBooks(int count) => 'В книгите · $count';
  @override
  String searchBookPage(String page) => 'Страница $page';
  @override
  String searchNotes(int count) => 'Бележки · $count';
  @override
  String searchMatches(int count) => 'Съвпадения: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Съвпадения: $count+';
  @override
  String get searchMatchesFurther => 'Съвпадения по-нататък';
  @override
  String get searchLookingInIndex => 'Търсене в думите на индекса…';
  @override
  String get searchInsideWords =>
      'Няма цели думи — показани са съвпадения вътре в думите';
  @override
  String get searchNoWholeWords => 'Няма цели думи';
  @override
  String get searchInsideWordsScan =>
      'Търсене вътре в думите (чете всички бележки)';
  @override
  String searchDidYouMean(String text) => 'Може би имахте предвид $text?';
  @override
  String searchGoal(String scope) => 'Цел: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Замени…';
  @override
  String get replaceInNoteAction => 'Замени в тази бележка…';
  @override
  String get replaceInThisNote => 'Замени в тази бележка';
  @override
  String get replaceWithLabel => 'Замени с';
  @override
  String get replaceCaseSensitive => 'Различава главни и малки букви';
  @override
  String get replaceWholeWordsHint =>
      'замества се само точното съвпадение на цялата дума';
  @override
  String get replaceConfirm => 'Замени';
  @override
  String get replaceCancel => 'Затвори';
  @override
  String get replaceUnavailable => 'Заместването не е налично в момента';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'заменя се всяко срещане на текста, дори вътре в думи';
  @override
  String get replaceRegexHint => r'изразът се чете ред по ред; $1 вмъква група';
  @override
  String replaceRegexInvalid(String message) => 'Невалиден израз: $message';

  @override
  String get replaceRegexEmpty =>
      'Изразът може да не съвпада с никакъв текст и би заменял навсякъде: '
      'нека съвпада с някакъв текст';
  @override
  String replaceScopeCapped(int count) =>
      'в първите $count намерени бележки: прегледът спира там, замяната '
      'обхваща всяка бележка';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Търси в бележката';
  @override
  String get editorFindHint => 'Търси';
  @override
  String get editorReplaceHint => 'Замени';
  @override
  String get editorFindCaseTooltip => 'Различава главни и малки букви';
  @override
  String get editorFindWholeWordTooltip => 'Цели думи';
  @override
  String get editorFindRegexTooltip => 'Регулярен израз';
  @override
  String get editorFindInSelectionTooltip => 'В избраното';
  @override
  String get editorFindPreserveCaseTooltip => 'Запазване на регистъра';
  @override
  String get editorFindInvalidPattern => 'Невалиден шаблон';
  @override
  String get editorFindPreviousTooltip => 'Предишен резултат';
  @override
  String get editorFindNextTooltip => 'Следващ резултат';
  @override
  String get editorFindCloseTooltip => 'Затвори търсенето';
  @override
  String get readerFindListTooltip => 'Всички съвпадения';
  @override
  String get readerContentsFilter => 'Филтър на заглавията';
  @override
  String get editorFindReplaceModeTooltip => 'Режим на заместване';
  @override
  String get editorReplaceOneTooltip => 'Замени този резултат';
  @override
  String get editorReplaceAllTooltip => 'Замени всички резултати';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Етикети';
  @override
  String get tagsTitle => 'Етикети';
  @override
  String get tagsEmpty =>
      'Все още няма етикети — добавете #етикета в бележка или етикети в '
      'метаданните';
  @override
  String get tagsBackTooltip => 'Назад към търсенето';
  @override
  String get tagsNotesEmpty => 'Няма бележки с този етикет';
  @override
  String tagsNotesCapped(int limit) =>
      'Показват се само първите $limit — потърсете по етикет, за да '
      'стесните';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Преименуване на етикет';
  @override
  String get tagRenameField => 'Ново име';
  @override
  String tagRenameCount(int notes) => 'Ще бъдат пренаписани бележки: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag вече съществува: двата етикета ще бъдат слети';
  @override
  String get tagRenameMergeAction => 'Слей';
  @override
  String get tagRenameInvalid =>
      'Етикетът се състои от букви, цифри, _ и -, с / между частите';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Преименуван на #$tag в бележки: $notes';
  @override
  String tagRenameFailed(int failed) =>
      ' ($failed не можаха да бъдат записани)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Заглавието "$from" вече е "$to": да се обновят ли връзките в бележки: '
      '$notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Преименувани заглавия ($headings): да се обновят ли връзките в '
      'бележки: $notes?';
  @override
  String get headingLinksUpdate => 'Обнови връзките';
  @override
  String headingLinksDone(int notes) =>
      'Връзките са обновени в бележки: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Споменавания без връзка';
  @override
  String get unlinkedMentionsEmpty =>
      'Никоя друга бележка не споменава тази без връзка';
  @override
  String get unlinkedMentionsLink => 'Свържи';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Връзката не е намерена';
  @override
  String get headingNotFoundTitle => 'Заглавието не е намерено';
  @override
  String get blockNotFoundTitle => 'Блокът не е намерен';
  @override
  String get ambiguousLinkTitle => 'Няколко бележки съответстват';
  @override
  String get linksToNoteTitle => 'Връзки към тази бележка';
  @override
  String get linksToNoteEmpty => 'Все още никоя бележка не води насам';
  @override
  String get linksToNoteEmbed => 'вградена';
  @override
  String get linksToNoteFurther => 'Спомената по-надолу';
  @override
  String linksUpdating(int done, int total) =>
      'Обновяване на връзките: $done от $total';
  @override
  String get openLinkFailed => 'Не може да се отвори връзката';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Бележката не съществува';
  @override
  String missingNoteDialogBody(String path) => 'Да се създаде „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Завършени';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Всички дати';
  @override
  String get todoFilter => 'Филтрирай';
  @override
  String get todoNoTokens => 'Няма токени в този списък';
  @override
  String get todoEmptyOpen => 'Все още няма отворени задачи';
  @override
  String get todoEmptyFiltered => 'Няма съответстващи задачи';
  @override
  String get todoTitle => 'Задачи';
  @override
  String get todoAddTooltip => 'Добавете задача';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Формат на todo.txt';
  @override
  String get todoHelpTooltip => 'Информация за формата';
  @override
  String get todoHelpIntro =>
      'Задачите ви са обикновен текстов файл, една задача на ред. Niman '
      'записва синтаксиса вместо вас, но файлът може да се редактира в '
      'който и да е редактор и Niman ще го прочете отново.';
  @override
  String get todoHelpFilesTitle => 'Два файла';
  @override
  String get todoHelpFilesBody =>
      'Отворените задачи живеят в todo.txt в корена на библиотеката. При '
      'завършване редът се премества в done.txt, за да остане todo.txt '
      'кратък. Завършеният ред, който се появи отново в todo.txt, Niman '
      'архивира при следващото четене на файла.';
  @override
  String get todoHelpLineTitle => 'Анатомия на реда';
  @override
  String get todoHelpLineBody =>
      'Всичко преди описанието е избор и трябва да е в този ред:';
  @override
  String get todoHelpDoneBody =>
      'Означава задачата като завършена. Niman я добавя, когато отметнете '
      'полето.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Приоритет. A е най-висок. Показва се като емблема в списъка.';
  @override
  String get todoHelpDatesBody =>
      'Краен срок, след това дата на създаване. С една дата това е датата '
      'на създаване, ако редът не започва с x.';
  @override
  String get todoHelpTokensTitle => 'Проекти, контексти и етикети';
  @override
  String get todoHelpTokensBody =>
      'Всяка дума в описанието с един от тези префикси става филтрируем '
      'етикет. Нищо не е дефинирано предварително: токенът съществува, '
      'докато не го напишете.';
  @override
  String get todoHelpProjectBody =>
      'Кой проект притежава задачата, напр. +кухня или +работа.';
  @override
  String get todoHelpContextBody =>
      'Къде или как да я направите, напр. @у дома или @среща.';
  @override
  String get todoHelpHashtagBody =>
      'Свободен етикет за това, което другите два не покриват.';
  @override
  String get todoHelpTagsTitle => 'Дати и напомняния';
  @override
  String get todoHelpTagsBody =>
      'Тези са етикети с ключ:стойност. Niman ги записва от диалога за '
      'задачата и ги прочита навсякъде, където се появят в реда.';
  @override
  String get todoHelpDueBody =>
      'Краен срок. Управлява цвета на емблемата и датните филтри.';
  @override
  String get todoHelpRemBody =>
      'Кога да се изпрати известие във вашия часови пояс. Работи, когато '
      'екранът е изключен, а програмата е отворена.';
  @override
  String get todoHelpRemDesktop =>
      'На компютър Niman трябва да се изпълнява, когато настъпи часът: '
      'напомнянето се показва, докато програмата е отворена, и нищо не се '
      'случва, когато е затворена.';
  @override
  String get todoHelpOtherBody =>
      'Той се запазва точно както е записан, така че етикетите от други '
      'todo.txt програми да оцелеят при преминаването. Niman не ги '
      'използва, rec: включено: повтаряща се задача все още не се повтаря.';
  @override
  String get todoHelpEditTitle => 'Редактиране извън Niman';
  @override
  String get todoHelpEditBody =>
      'Редовете, които не докосвате, се запазват байт по байт. Niman '
      'преписва само този ред в каноничен ред, а останалата част от файла '
      'остава непроменена.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Добавете задача';
  @override
  String get todoEditTitle => 'Редактиране на задача';
  @override
  String get todoDescriptionHint => 'Описание';
  @override
  String get todoCancel => 'Отказ';
  @override
  String get todoSave => 'Запази';
  @override
  String get todoEditAction => 'Редактирай';
  @override
  String get todoDeleteAction => 'Изтрий';
  @override
  String get todoSetDue => 'Задай срок';
  @override
  String get todoDueTomorrow => 'Утре';
  @override
  String get todoDueNextWeek => 'След седмица';
  @override
  String get todoPickDate => 'Избери дата…';
  @override
  String get todoQuickAddHint => 'Добави задача — +проект @контекст due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Краен срок е просрочен';
  @override
  String get todoDueToday => 'Днес';
  @override
  String get todoDueNext7 => 'Следващите 7 дни';
  @override
  String get todoDueNoDate => 'Без дата';
  @override
  String get todoSectionLater => 'По-късно';
  @override
  String todoSectionPriority(String letter) => 'Приоритет $letter';
  @override
  String get todoSectionNoPriority => 'Без приоритет';
  @override
  String get todoClearFilters => 'Изчисти';
  @override
  String todoFilteredCount(int shown, int total) => '$shown от $total';
  @override
  String todoFilterActive(int count) => 'Филтрирай · $count';
  @override
  String todoDoneOn(String date) => 'Завършено $date';
  @override
  String get todoRowDue => 'Краен срок';
  @override
  String get todoRowDueToday => 'Краен срок днес';
  @override
  String get todoSortTooltip => 'Сортирай';
  @override
  String get todoSortDue => 'Дата на крайния срок';
  @override
  String get todoSortPriority => 'Приоритет';
  @override
  String get todoSortCreation => 'Дата на създаване';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Няма';
  @override
  String get todoMorePriorities => 'Още…';
  @override
  String get todoPriorityTitle => 'Приоритет';
  @override
  String get todoNoDueDate => 'Без краен срок';
  @override
  String get todoNoReminder => 'Без напомняне';
  @override
  String get todoAddProject => '+ Проект';
  @override
  String get todoAddContext => '@ Контекст';
  @override
  String get todoAddHashtag => '# Етикет';
  @override
  String get todoColumnProjects => 'Проекти';
  @override
  String get todoColumnContexts => 'Контексти';
  @override
  String get todoColumnTags => 'Етикети';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Напомняния за задачи';
  @override
  String get todoReminderChannelDescription =>
      'Планирани известия за задачи с време за напомняне.';
  @override
  String get todoReminderBody => 'Напомняне за задача';
  @override
  String get todoReminderFallbackTitle => 'Напомняне за задача';
  @override
  String get todoReminderBlocked =>
      'Известията са изключени, така че напомняванията няма да бъдат '
      'показани.';
  @override
  String get todoReminderBattery =>
      'Оптимизацията на батерията е включена за Niman. Системата може да '
      'спре програмата и да загуби очакваните напомняния.';
  @override
  String get todoReminderInexact =>
      'Това устройство не поддържа точни будници, така че напомнянето '
      'може да стигне с няколко минути по-късно, ако екранът е изключен.';
  @override
  String get reminderShowTokensTitle =>
      'Етикети в известията за '
      'напомняне';
  @override
  String get reminderShowTokensSubtitle =>
      'Запазва +проект, @контекст и #етикет в известието. Ако е изключено — '
      'само текста на задачата.';
  @override
  String get todoReminderFixAction => 'Отвори настройките';
  @override
  String get todoReminderDismissAction => 'Отхвърли';
  @override
  String get todoReminderDue => 'Краен срок';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'Добре';
  @override
  String get actionCancel => 'Отказ';
  @override
  String get actionDownload => 'Изтегляне';
  @override
  String get actionCreate => 'Създай';
  @override
  String get actionNew => 'Нов';
  @override
  String get actionSave => 'Запази';
  @override
  String get actionClear => 'Изчисти';
  @override
  String get actionChoose => 'Избери';
  @override
  String get actionDelete => 'Изтрий';
  @override
  String get actionRename => 'Презаглави';
  @override
  String get renameNameInvalid =>
      'Името съдържа знак, който файловата система отказва.';
  @override
  String renameNameTaken(String name) => 'Тази папка вече съдържа „$name“.';
  @override
  String get actionMove => 'Премести';
  @override
  String get actionDuplicate => 'Дублиране';
  @override
  String get saveAndClose => 'Запази и затвори';
  @override
  String get closeUnsavedTitle => 'Незапазени промени';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” има незапазени промени. '
          'Да се запази ли преди затваряне?';
    }
    return '${names.length} бележки имат незапазени промени. '
        'Да се запази ли преди затваряне?';
  }

  @override
  String get closeSaveFailed =>
      'Записването не успя; бележката остава отворена.';
  @override
  String get actionRestore => 'Възстанови';
  @override
  String get actionEmpty => 'Изпразни';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Скрий страничната лента';
  @override
  String get showSidebarTooltip => 'Покажи страничната лента';
  @override
  String get windowMinimizeTooltip => 'Минимизиране';
  @override
  String get windowMaximizeTooltip => 'Максимизиране';
  @override
  String get windowRestoreTooltip => 'Възстанови';
  @override
  String get windowCloseTooltip => 'Затвори';
  @override
  String get tabFiles => 'Бележки';
  @override
  String get tabSearch => 'Търсене';
  @override
  String get tabSettings => 'Настройки';
  @override
  String get quickNoteTitle => 'Бърза бележка';
  @override
  String get treeEmpty => 'Все още няма бележки';
  @override
  String get railHidePlace => 'Скриване от лентата';
  @override
  String get emptyLibraryTitle => 'Тук още няма нищо';
  @override
  String get emptyLibraryBody =>
      'Всяка бележка е файл Markdown в избраната от вас папка.';
  @override
  String get emptyLibraryWrite => 'Напишете първата бележка';
  @override
  String get emptyLibraryWriteHint => 'Дайте ѝ име и започнете да пишете';
  @override
  String get emptyLibraryImportFolderHint => 'Също и хранилище на Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Импортиране от Notion';
  @override
  String get emptyLibraryImportNotionHint => 'От експортирания файл';
  @override
  String get selectANote => 'Изберете бележка';
  @override
  String get showListTooltip => 'Покажи списъка';
  @override
  String get editRawTooltip => 'Редактирай изходен код';

  @override
  String get sortLastModified => 'Последна промяна';

  @override
  String get sortDateCreated => 'Дата на създаване';

  @override
  String get sortSize => 'Размер';

  @override
  String get sortAscending => 'По възходящ ред';

  @override
  String get sortDescending => 'По низходящ ред';
  @override
  String get viewList => 'Списък';
  @override
  String get viewGrid => 'Мрежа';
  @override
  String get viewGroup => 'Изглед';
  @override
  String get folderUpTooltip => 'Нагоре (Alt+Нагоре)';
  @override
  String get breadcrumbMoreTooltip => 'Още папки';
  @override
  String get libraryCrumb => 'Библиотека';
  @override
  String folderEmpty(String name) => 'Още няма нищо в $name';
  @override
  String get folderEmptyHint =>
      'Докоснете +, за да създадете бележка или папка.';
  @override
  String get newNoteTitle => 'Нова бележка';
  @override
  String get newItemTooltip => 'Ново';
  @override
  String get closeMenuTooltip => 'Затваряне';
  @override
  String get shellActionFailed => 'Действието не можа да завърши';
  @override
  String get newFolderTitle => 'Нова папка';
  @override
  String get newNoteSameFolder => 'Нова бележка в същата папка';
  @override
  String get newFromTemplateSameFolder => 'Нова от шаблон в същата папка';
  @override
  String trashOriginalPath(String path) => 'беше в $path';
  @override
  String get trashOriginalRoot => 'беше в корена на библиотеката';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 елемент' : '$count елемента';
  @override
  String get newNoteHere => 'Нова бележка тук';
  @override
  String get newAudioNoteHere => 'Нова гласова бележка тук';
  @override
  String get newSlidesHere => 'Нова презентация тук';
  @override
  String get newFlashcardsHere => 'Нови карти тук';
  @override
  String get newFolderHere => 'Нова папка тук';
  @override
  String get newListNoteTitle => 'Нова бележка със списък';
  @override
  String get newListNoteDefault => 'Моят списък';
  @override
  String get setAsQuickNote => 'Задай като бърза бележка';
  @override
  String get currentQuickNote => 'Текуща бърза бележка';
  @override
  String pinnedSectionCount(int count) => 'Закачени · $count';
  @override
  String get templateFolderTitle => 'Папка за шаблони';
  @override
  String get newFromTemplateTitle => 'Нов от шаблон';
  @override
  String get newFromTemplateHere => 'Нов от шаблон тук';
  @override
  String get templateOpenFailed => 'Шаблонът не можа да се отвори';
  @override
  String get templateFormTitle => 'Попълни шаблон';
  @override
  String get templateFormBacklink => 'Обратна връзка';
  @override
  String get templateFormNoNote => 'Без бележка';
  @override
  String get templateFormPickNote => 'Избери бележка';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Замятащи знаци на шаблона';
  @override
  String get templateHelpSubtitle =>
      'Дата, заглавие и останалите стойности за попълване';
  @override
  String get quickNoteSubtitle =>
      'Бележката, която отваря разделът за бърза бележка';
  @override
  String get listFolderSubtitle => 'Новите списъци със задачи';
  @override
  String get templateFolderSubtitle => 'Източникът на „Нова от шаблон“';
  @override
  String get attachmentsFolderSubtitle =>
      'Изображения и звук, вмъкнати в бележка';
  @override
  String get templateHelpIntro =>
      'Шаблонът е обикновена бележка с отвори. При създаване на бележка '
      'от него текстът се копира, а отворите се попълват.';
  @override
  String get templateHelpUnknown =>
      'Замятащ знак, който Niman не познава, остава както е записан, така '
      'че грешката от клавиатурата да се види в бележката, а не да изтрие '
      'реда в мълчание.';
  @override
  String get templateHelpValuesTitle => 'Стойности';
  @override
  String get templateHelpTitleBody =>
      'Име, с което бележката трябва да бъде създадена.';
  @override
  String get templateHelpDateBody =>
      'Днес и текущото време. И двата приемат формата: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Дата и час заедно.';
  @override
  String get templateHelpUuidBody =>
      'Нов уникален идентификатор, различен при всяко използване.';
  @override
  String get templateHelpCounterBody =>
      'Брой, броен по името, запазен между стартовете: първата бележка '
      'записва 1, следващата — 2. Същото име в бележка записва същия '
      'брой; комбинирайте с |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Поставете курсора тук при създаване на бележка; знакът не се '
      'записва. Първият знак печели, без филтри, само в новите бележки — '
      'и клавиатурата се отваря дори ако autofocus е изключен.';
  @override
  String get templateHelpDatesTitle => 'Записване на дата';
  @override
  String get templateHelpDatesBody =>
      'Тези означават части от датата в формата. Всичко останало е '
      'буквално, включително текст в обикновени кавички. Имената на '
      'месеците и дните от седмицата използват езика на програмата.';
  @override
  String get templateHelpYear => 'година: 2026, 26';
  @override
  String get templateHelpMonth => 'месец: 03, 3, март, мар';
  @override
  String get templateHelpDay => 'ден: 09, 9, понеделник, пн';
  @override
  String get templateHelpTime => 'часове, минути, секунди';
  @override
  String get templateHelpWeek => 'ISO седмица и тримесечие: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Филтри';
  @override
  String get templateHelpFiltersBody =>
      'Стойността може да бъде последвана от филтри, приложени от ляво '
      'на дясно.';
  @override
  String get templateHelpCaseBody =>
      'ГОЛЕМИ, малки и всяка дума с главна буква — дума, записана с '
      'главна, остава непроменена.';
  @override
  String get templateHelpSlugBody =>
      'Формата на връзката от текст, за да създаде вики връзка.';
  @override
  String get templateHelpPadBody =>
      'Изрязва краищата; попълва с нули до желаната ширина; алтернатива, '
      'ако стойността е празна.';
  @override
  String get templateHelpShiftBody =>
      'Премести датата с дни, седмици, месеци или години — конференция '
      'след седмица, документ от миналия месец.';
  @override
  String get templateHelpSnapBody =>
      'Закачи датата за началото или края на седмица, месец или година.';
  @override
  String get templateHelpAskTitle => 'Да питаме за нещо';
  @override
  String get templateHelpAskBody =>
      'Преди създаването на бележката се показва форма с полета за '
      'въпроси — и една обратна връзка, ако шаблонът я изисква. Същият '
      'знак два пъти е въпрос и отговорът му попълва всички появления — '
      'папката и името на файла.';
  @override
  String get templateHelpAskFieldBody =>
      'Полето, за което се пита; текстът след втората запетая е начална '
      'стойност.';
  @override
  String get templateHelpChoiceBody => 'Избор от списък, разделен със запетаи.';
  @override
  String get templateHelpWhereTitle => 'Къде бележката отива';
  @override
  String get templateHelpWhereBody =>
      'Това не е текст: това са указания, които живеят в niman: блока на '
      'метаданните на шаблона. Блокът се изпълнява и се маха, така че '
      'никога да не се показва в бележката. Стойността може да съдържа '
      'замятащи знаци.';
  @override
  String get templateHelpFolderBody =>
      'Папката, в която бележката се създава, се създава, ако не '
      'съществува. Без нея бележката отива там, където бяхте.';
  @override
  String get templateHelpFilenameBody =>
      'Как бележката се казва. Шаблонът, който казва това, не пита за '
      'име.';
  @override
  String get templateHelpAppendBody =>
      'Добавете към бележката, ако вече съществува, вместо да създаде '
      'нова. Така месечната среща става един файл.';
  @override
  String get templateHelpOpenBody =>
      'Какво се случва, ако бележката съществува: редактор (по '
      'подразбиране), преглед или нищо — бележката се архивира и вие '
      'оставате там, където бяхте.';
  @override
  String get templateHelpAroundTitle => 'Откъде идва';
  @override
  String get templateHelpParentBody =>
      'Бележка, която изберете в формата; запишете [[{{parent}}]] като '
      'обратна връзка.';
  @override
  String get templateHelpFolderValueBody => 'Папката, в която бележката отива.';
  @override
  String get templateHelpProjectBody =>
      'Папката на проекта, в който се създава бележката; празна извън проект.';
  @override
  String get templateHelpClipboardBody =>
      'Какво е в клипборда и избрано в редактора, ако бележката е '
      'започнала там.';
  @override
  String get templateHelpIncludeTitle => 'Повторно използване на части';
  @override
  String get templateHelpIncludeBody =>
      'Вмъкнете друг шаблон, така че няколко шаблона да споделят един '
      'проверен списък. Търсенето първо става в папката за шаблони, .md '
      'може да е пропуснато. Същите въпроси отиват в същата форма.';
  @override
  String get templateHelpExampleTitle => 'Всичко на едно място';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ шаблонът „$path” не съществува';
  @override
  String includeCycle(String path) => '⚠ „$path” се вмъкнат самите се';
  @override
  String includeTooDeep(String path) => '⚠ „$path” е вмъкната твърде дълбоко';
  @override
  String get frontmatterTitle => 'Свойства';
  @override
  String get frontmatterPanelTitle => 'Панел със свойства';
  @override
  String get frontmatterPanelSubtitle =>
      'Показва свойствата на бележката над нея. Затворен, докато не '
      'го отворите.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Панел със свойства в режим „Изходник“';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Да се показва и над изходния текст, където блокът frontmatter '
      'вече се вижда.';

  @override
  String get convertHtmlOnPasteTitle => 'Преобразуване на HTML при поставяне';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Текст, копиран от уеб страница, се поставя като Markdown. '
      'Командата „Поставяне като Markdown“ тогава поставя обикновен '
      'текст.';
  @override
  String get smartTypographyTitle => 'Умна типография';
  @override
  String get smartTypographySubtitle =>
      'При писане правите кавички стават типографски според езика '
      'на бележката, -- става средно тире, --- дълго тире, а ... '
      'многоточие. Никога в код, формули или свойства.';
  @override
  String get frontmatterShowRaw => 'Суров YAML';
  @override
  String get frontmatterShowFields => 'Полета';
  @override
  String get frontmatterAddField => 'Добавяне на свойство';
  @override
  String get frontmatterNewField => 'Ново свойство';
  @override
  String get frontmatterEditField => 'Редакция на свойство';
  @override
  String get frontmatterKeyLabel => 'Ключ';
  @override
  String get frontmatterValueLabel => 'Стойност';
  @override
  String get frontmatterTypeLabel => 'Тип';
  @override
  String get frontmatterListHint => 'Разделяйте елементите със запетаи';
  @override
  String get frontmatterRemoveField => 'Премахване на свойство';
  @override
  String get frontmatterNoFields => 'Няма свойства';
  @override
  String get frontmatterKeyUnavailable =>
      'Това свойство вече съществува и не може да се редактира тук.';
  @override
  String get frontmatterTypeText => 'текст';
  @override
  String get frontmatterTypeNumber => 'число';
  @override
  String get frontmatterTypeDate => 'дата';
  @override
  String get frontmatterTypeBoolean => 'булево';
  @override
  String get frontmatterTypeList => 'списък';
  @override
  String frontmatterInvalid(String reason) =>
      'Не може да се прочетат метаданните: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Не може да се прочетат метаданните на „$template”, така че папката '
      'и името на файла не се прилагаха: $reason';
  @override
  String get templatePickerTitle => 'Избор на шаблон';
  @override
  String templatePickerEmpty(String folder) =>
      'Все още няма шаблони. Поставете бележка в $folder/ и тя ще бъде.';

  // Tree actions.
  @override
  String get actionPin => 'Закачи';
  @override
  String get actionUnpin => 'Откачи';
  @override
  String get pinToWidget => 'Закачи към домашен виджет';
  @override
  String get pinnedForWidget =>
      'Закачено: поставете виджета „Бележка“ на домашния екран';
  @override
  String get pinWidgetUnavailable =>
      'Виджетите на домашния екран са достъпни в Android';

  @override
  String get widgetOffTodo => 'Задачите са изключени в тази библиотека';
  @override
  String get widgetOffStudy => 'Ученето е изключено в тази библиотека';
  @override
  String get widgetOffWidgets =>
      'Виджетите на началния екран са изключени в тази библиотека';
  @override
  String get widgetOpenFeatures => 'Отвори функциите';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Показване във файловия мениджър';
  @override
  String get openInDefaultApp => 'Отваряне с приложението по подразбиране';
  @override
  String get newTab => 'Нов раздел';
  @override
  String get launcherRecent => 'Последни бележки';
  @override
  String get openNotesTooltip => 'Отворени бележки';
  @override
  String get closeTabTooltip => 'Затвори';
  @override
  String get openInNewTab => 'Отвори в нов раздел';
  @override
  String get splitRight => 'Раздели надясно';
  @override
  String get splitDown => 'Раздели надолу';
  @override
  String get moveToOtherPane => 'Премести в другия панел';
  @override
  String get openBeside => 'Отвори отстрани';
  @override
  String get actionOpen => 'Отвори';
  @override
  String get revealInTree => 'Покажи в дървото';
  @override
  String get closeAllNotes => 'Затвори всички';
  @override
  String get tabCloseOthers => 'Затвори другите';
  @override
  String get tabCloseToRight => 'Затвори вдясно';
  @override
  String get copyPathAction => 'Копирай пътя';
  @override
  String get copyAsWikilinkAction => 'Копирай като вики връзка';
  @override
  String get sidePanelTooltip => 'Покажи или скрий страничния панел';
  @override
  String get historyAllVersions => 'Всички версии';
  @override
  String get commandPaletteTitle => 'Палитра с команди';
  @override
  String get goToNoteTitle => 'Към бележка';
  @override
  String get paletteGroupNote => 'Бележка';
  @override
  String get paletteGroupEditor => 'Редактор';
  @override
  String get paletteGroupView => 'Изглед';
  @override
  String get paletteGroupLibrary => 'Библиотека';
  @override
  String get paletteGroupGoTo => 'Към';
  @override
  String get appMenuTooltip => 'Меню';
  @override
  String get appMenuHelp => 'Помощ';
  @override
  String get macMenuWindow => 'Прозорец';
  @override
  String get paletteGroupJournal => 'Дневник';
  @override
  String get journalToday => 'Днешен запис';
  @override
  String get journalPrevious => 'Предишен запис';
  @override
  String get journalNext => 'Следващ запис';
  @override
  String get commandNeedJournalEntry => 'Нужен е отворен запис от дневника';
  @override
  String journalCreateAsk(String day) =>
      'Все още няма запис за $day. Да се създаде ли?';
  @override
  String journalTemplateMissing(String path) =>
      'Шаблонът на дневника $path не можа да се прочете: записът е създаден '
      'без него.';
  @override
  String get journalIntro =>
      'Една бележка на ден, създадена от шаблон, когато отвориш деня за първи '
      'път. Тези настройки пътуват с библиотеката.';
  @override
  String get journalFolderTitle => 'Папка на дневника';
  @override
  String get journalFolderSubtitle => 'Къде отиват записите';
  @override
  String get journalEntryNameTitle => 'Име на записа';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM или M, DD или D за датата; / създава папка; текстът в '
      "'кавички' остава какъвто е";
  @override
  String journalEntryNamePreview(String path) => 'Днешен запис: $path';
  @override
  String get journalEntryNameInvalid =>
      'Нужни са YYYY, месец (MM или M) и ден (DD или D), и нищо, което име на '
      'файл не може да съдържа';
  @override
  String get journalTemplateTitle => 'Шаблон';
  @override
  String get journalTemplateSubtitle => 'С какво започва нов запис';
  @override
  String get journalTemplateNone => 'Без: заглавие с датата';
  @override
  String get journalDayStartTitle => 'Новият ден започва в';
  @override
  String get journalDayStartSubtitle =>
      'Лягаш късно? В 04:00 нощта остава към предишния ден';
  @override
  String get journalRecent => 'Скорошни';
  @override
  String journalStreak(int days) => 'Серия в дни: $days';
  @override
  String get journalOnThisDay => 'В този ден';
  @override
  String get journalWeeklyReview => 'Преглед на седмицата';
  @override
  String get journalTasksDone => 'Изпълнени задачи';
  @override
  String get journalWeekEmpty => 'Нищо тази седмица';
  @override
  String get journalNoEntry => 'Няма запис за този ден';
  @override
  String get journalOpenEntry => 'Отвори';
  @override
  String get journalNewEntry => 'Нов запис в дневника';
  @override
  String get journalShowCalendar => 'Покажи календара';
  @override
  String get journalFabToday => 'Днешен запис в дневника';
  @override
  String get journalEvents => 'Събития';
  @override
  String get journalDayEntry => 'Запис за деня';
  @override
  String get journalDayTasks => 'Задачи за деня';
  @override
  String journalWeek(int week) => 'Седмица $week';
  @override
  String journalDueOn(String day) => 'Срок $day';
  @override
  String get commandsTitle => 'Команди';
  @override
  String get commandsIntro =>
      'Палитрата с команди предлага само командите, които могат да се '
      'изпълнят там, където сте. Тук са всички и кога се показва всяка.';
  @override
  String get commandsKeysNote =>
      'Тук нищо не се променя. Клавишите са зададените в „Клавишни '
      'комбинации“ и следват всяка промяна там.';
  @override
  String get commandsOpenShortcuts =>
      'Смяна на клавишите в „Клавишни комбинации“';
  @override
  String get commandsChangeKeyTooltip => 'Смяна в „Клавишни комбинации“';
  @override
  String get commandsSubtitle =>
      'Какво може да изпълни палитрата с команди, и кога';
  @override
  String get keyboardShortcutsSubtitle => 'Смяна на клавишите на всяка команда';
  @override
  String get commandNeedNone => 'Винаги налично';
  @override
  String get commandNeedOpenNote => 'Изисква отворена бележка';
  @override
  String get commandNeedTextNote => 'Изисква отворена текстова бележка';
  @override
  String get commandNeedProseNote => 'Нужна е прозаична бележка';
  @override
  String get commandNeedWideWindow => 'Само в широк прозорец';
  @override
  String get commandNeedDesktop => 'Само на компютър';
  @override
  String get commandNeedNotInZen => 'Не в режим Дзен';
  @override
  String get commandNeedZenRoom => 'Компютър, с бележка, отворена в раздел';
  @override
  String get commandNeedPreview => 'С включен преглед, при текстова бележка';
  @override
  String get commandNeedTwoEditors => 'С двата включени редактора';
  @override
  String get searchBoxLabel => 'Търсене или изпълнение';
  @override
  String get searchCloseTooltip => 'Затваряне на търсенето';
  @override
  String get paletteAll => 'Всичко';
  @override
  String get paletteShowAllBeside => 'Показване на всички резултати отстрани';
  @override
  String get paletteShowAll => 'Показване на всички резултати';
  @override
  String paletteNewNote(String text) => 'Нова бележка „$text“';
  @override
  String get paletteFilterFooter => 'tab за филтриране';
  @override
  String get paletteHint => 'Търсене на бележки, задачи и команди';
  @override
  String get paletteNoResults => 'Няма съвпадения';
  @override
  String get paletteCommands => 'Команди';
  @override
  String get paletteNotes => 'Бележки';
  @override
  String get paletteFooter =>
      '↑↓ за придвижване · ↵ за избор · esc за затваряне';
  @override
  String get paletteFooterTouch =>
      'Докоснете, за да използвате · карфицата го държи най-горе';
  @override
  String get palettePinned => 'Закачени';
  @override
  String get palettePin => 'Закачи';
  @override
  String get paletteUnpin => 'Откачи';
  @override
  String get palettePinFooter => 'alt+P закача';
  @override
  String get spellCheckScanning => 'Проверка на бележката…';
  @override
  String get spellCheckAgain => 'Провери отново';
  @override
  String spellCheckCapped(int count) =>
      'Показани са първите $count: поправете някои и проверете отново за '
      'останалите';
  @override
  String get dropHint =>
      'Пуснете файлове Markdown, за да ги отворите, или папка, за да я '
      'импортирате';
  @override
  String get dropNothing =>
      'Работният плот не предаде файлове при това пускане.';
  @override
  String get importFolderAction => 'Импортиране';
  @override
  String get notionImportTitle => 'Импортиране на експорт от Notion';
  @override
  String get notionImportFailed =>
      'Експортът от Notion не можа да се импортира';
  @override
  String get icsImportTitle => 'Импортиране на събития от .ics файл';
  @override
  String get icsExportTitle => 'Експортиране на събития като .ics файл';
  @override
  String icsImported(int count) => 'Импортирани събития: $count';
  @override
  String icsDuplicates(int count) => 'Вече в календара: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Повтарящи се събития, записани ден по ден: $events, като $lines събития';
  @override
  String icsUnsupported(int count) =>
      'Повтарящи се събития само в първия ден: $count';
  @override
  String icsSkipped(int count) => 'Пропуснати: $count';
  @override
  String get icsImportFailed => 'Този файл не можа да бъде импортиран';
  @override
  String icsExported(int count) => 'Експортирани събития: $count';
  @override
  String get icsExportAll => 'Всички събития';
  @override
  String get icsExportRange => 'Избор на период…';
  @override
  String get icsExportQuestion => 'Кои събития да се експортират?';
  @override
  String dropRejected(String names) =>
      'Тук се отварят само Markdown файлове, EPUB книги и папки: $names';
  @override
  String importFolderTitle(String name) => 'Да се импортира ли „$name“?';
  @override
  String importFolderBody(int count) =>
      'Файловете ѝ Markdown ($count) се копират в нова папка на '
      'библиотеката. Пуснатата папка остава непроменена.';
  @override
  String importFolderDone(String folder) => 'Импортирано в $folder';
  @override
  String importFolderEmpty(String name) => 'Няма файлове Markdown в $name';
  @override
  String get importFolderSettingsTitle => 'Импортиране на папка';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Файловете ѝ Markdown ($notes) се копират, а уеб страниците ($pages) се '
      'преобразуват в бележки в нова папка на библиотеката. Оригиналната папка '
      'остава непроменена.';
  @override
  String get importFolderTooLarge =>
      'Тази папка е твърде голяма за импортиране';
  @override
  String get importFolderFailed => 'Папката не може да се импортира';
  @override
  String get importFolderReading => 'Четене на папката…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Импортирано в $folder (пропуснати файлове: $count)';
  @override
  String get epubConvertCommand => 'Преобразуване на EPUB в Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Преобразуване на EPUB в Markdown';
  @override
  String get epubConvertReading => 'Четене на книгата…';
  @override
  String get convertPerChapter => 'Една бележка на глава';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Бележки: $notes · папки: $folders';
  @override
  String get convertOneNote => 'Една бележка';
  @override
  String get convertOneNoteDetail => 'Цялата книга в една бележка';
  @override
  String get convertInto => 'В';
  @override
  String get convertTargetNote => 'Бележка в Markdown';
  @override
  String get convertStart => 'Преобразуване';
  @override
  String convertProgress(int done, int total) => 'Записване $done от $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Преобразувано в $made (бележки: $notes, изображения: $pictures)';
  @override
  String get epubConvertProtected =>
      'Тази книга е защитена (DRM): текстът ѝ не може да бъде преобразуван';
  @override
  String epubConvertNotABook(String name) => '„$name“ не е четим EPUB';
  @override
  String get epubConvertTooLarge =>
      'Тази книга е твърде голяма за преобразуване';
  @override
  String get addBookToLibrary => 'Добавяне в библиотеката';
  @override
  String addBookFailed(String name) =>
      'Неуспешно добавяне на $name в библиотеката';
  @override
  String get convertChapterName => 'Глава {n}';
  @override
  String get convertOpening => 'Начални страници';
  @override
  String get convertContents => 'Съдържание';
  @override
  String get epubConvertPickTitle => 'Изберете EPUB за преобразуване';
  @override
  String get htmlConvertCommand => 'Преобразуване на HTML в Markdown…';
  @override
  String get htmlConvertSettingsTitle =>
      'Преобразуване на HTML файл в Markdown';
  @override
  String get htmlConvertPickTitle => 'Изберете HTML файл за преобразуване';
  @override
  String get htmlConvertReading => 'Четене на страницата…';
  @override
  String htmlConvertMany(int count) => 'HTML файлове: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name“ не може да се прочете';
  @override
  String get htmlConvertTooLarge =>
      'Тази страница е твърде голяма за преобразуване';
  @override
  String get htmlConvertCharset =>
      'Кодирането на текста на тази страница не се поддържа';
  @override
  String get htmlDropTitle => 'Какво да се направи с пуснатия HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Създава бележка от страницата, заедно със снимките';
  @override
  String get htmlDropAttach => 'Прикачи';
  @override
  String get htmlDropAttachDetail =>
      'Запазва файла към отворената бележка както е';
  @override
  String get htmlDropBoth => 'Прикачи и преобразувай';
  @override
  String get htmlDropBothDetail =>
      'Запазва файла към отворената бележка и създава бележка от страницата';
  @override
  String get htmlDropNeedsNote =>
      'За прикачване е нужна отворена бележка в библиотеката';
  @override
  String get openFileTitle => 'Отвори файл';
  @override
  String get outsideFileNote =>
      'Извън библиотека: записва се на място, без индекс, без история, '
      'връзките не се следват';
  @override
  String get typewriterOn => 'Включи режим „пишеща машина“';
  @override
  String get typewriterOff => 'Изключи режим „пишеща машина“';
  @override
  String get typewriterTitle => 'Режим „пишеща машина“';
  @override
  String get formatNoteTitle => 'Подреди Markdown';
  @override
  String get formatNoteDone => 'Бележката беше подредена.';
  @override
  String get exportTitle => 'Изнасяне';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Извън приложението';
  @override
  String get exportDestinationOutsideDetail =>
      'Записва се там, където изберете, със системния диалог';
  @override
  String get exportDestinationLibrary => 'В библиотеката';
  @override
  String get exportDestinationLibraryDetail =>
      'Записва се в папка на тази библиотека';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Изнасяне на „$name“ като $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Експортиране';
  @override
  String get pdfPaperTitle => 'Хартия за PDF';
  @override
  String get pdfPaperSubtitle =>
      'Листът, на който се отпечатва експортиран PDF, за всички библиотеки';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Изнесено в $place';
  @override
  String exportFailed(Object error) => 'Изнасянето не успя: $error';
  @override
  String get exportSelectionName => 'Избрани';
  @override
  String get exportLibraryTitle => 'Изнасяне на библиотеката…';
  @override
  String get exportNoteTitle => 'Изнасяне на бележката…';
  @override
  String get exportNoteOpenOne => 'Отворете бележка, за да я изнесете';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Книга без метаданни';
  @override
  String get exportEpubNoIndex =>
      'Тази папка няма index.md в основата си. Книгата ще носи името '
      'на папката и без автор, корица или поредица.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md няма frontmatter. Книгата ще носи името на папката и '
      'без автор, корица или поредица.';
  @override
  String get exportAnyway => 'Експортирай въпреки това';
  @override
  String get exportPdfPicture =>
      'PDF е картина на страниците; инсталирайте браузър за избираем текст.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Грешка в машината за PDF ($reason): бележката е начертана '
      'като изображение.';

  @override
  String get exportPdfNoEngineTitle => 'PDF като изображение';

  @override
  String get exportPdfNoEngine =>
      'На тази машина не бе намерен браузър. Бележката се рисува '
      'като изображение на страниците: текстът не може да се '
      'маркира или търси, а дългата бележка отнема повече време.';
  @override
  String get lintFixAll => 'Поправи всички';
  @override
  String get lintTooLong =>
      'Тази бележка е твърде дълга, за да се провери тук.';
  @override
  String get formatNoteAlreadyTidy => 'Бележката вече беше подредена.';
  @override
  String get lintRulesTitle => 'Правила за Markdown';
  @override
  String get lintRulesSubtitle =>
      'Какво подрежда: празните редове в списъци, отметките на задачи, '
      'интервалите след маркера и блоковете код.';
  @override
  String get lintRulesReset => 'Възстановяване по подразбиране';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Всички $all' : '$on от $all';
  @override
  String get lintRuleTightLists => 'Плътни списъци';
  @override
  String get lintRuleTaskMarker => 'Отметки на задачи';
  @override
  String get lintRuleListSpacing => 'Разстояния в списъци';
  @override
  String get lintRuleClosingFence => 'Затваряне на кода';
  @override
  String get lintRuleFenceLanguage => 'Език на кода';
  @override
  String get lintRuleJoinWrappedItems =>
      'Обединяване на пренесени елементи от списък';
  @override
  String get lintRuleJoinParagraphLines => 'Обединяване на пренесени абзаци';
  @override
  String get lintRuleSplitParagraphLines => 'Разделяне на редовете на абзаци';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Принудителните нови редове стават абзаци';
  @override
  String get tidyOnCloseTitle => 'Подреждане на Markdown при затваряне';
  @override
  String get tidyOnCloseSubtitle =>
      'Когато затворите бележка, която сте редактирали, нейният Markdown се '
      'подрежда като с командата „Подреди Markdown“. Бележките над 4 МБ '
      'остават такива, каквито са.';
  @override
  String get typewriterSubtitle =>
      'Редът, който пишете, остава в средата на редактора';
  @override
  String get zenMode => 'Режим „Дзен“';
  @override
  String get zoomIn => 'Увеличаване';
  @override
  String get zoomOut => 'Намаляване';
  @override
  String get zoomReset => 'Нулиране на мащаба';
  @override
  String get zenModeEnter => 'Влез в режим „Дзен“';
  @override
  String get zenModeLeave => 'Излез от режим „Дзен“';
  @override
  String get keySpace => 'Интервал';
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
  String get keyArrowUp => 'Нагоре';
  @override
  String get keyArrowDown => 'Надолу';
  @override
  String get keyArrowLeft => 'Наляво';
  @override
  String get keyArrowRight => 'Надясно';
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
  String get shortcutNone => 'Без клавиш';
  @override
  String get shortcutRestoreDefaults => 'Възстанови стандартните';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Да се върнат ли всички клавишни комбинации както са в Niman?';
  @override
  String get shortcutRevert => 'Върни стандартната';
  @override
  String get shortcutClear => 'Премахни комбинацията';
  @override
  String get shortcutCapturePrompt =>
      'Натиснете клавишите. Esc и Tab също се записват: излезте с „Отказ“.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Добавете Ctrl, Alt или Meta: самостоятелен клавиш е за писане.';
  @override
  String get shortcutMove => 'Премести';
  @override
  String get shortcutUseAnyway => 'Използвай въпреки това';
  @override
  String get shortcutUndo => 'Отмяна';
  @override
  String get shortcutRedo => 'Повтори';
  @override
  String shortcutCaptureTitle(String command) => 'Клавиши за „$command“';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys вече е на „$other“. Да се премести ли тук? „$other“ ще остане '
      'без комбинация.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys е и „$what“ в текстовите полета и редактора. Там ще я поеме '
      'вашата команда.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys е и „$what“ в текстовите полета и редактора. Там ще я поеме този '
      'клавиш за курсора.';
  @override
  String get openFileMissing => 'Файлът на тази бележка не е на диска';
  @override
  String get openFileFailed => 'Бележката не можа да бъде отворена извън Niman';
  @override
  String get attachmentUnreadable => 'Този файл не можа да бъде показан.';
  @override
  String get attachmentMissing => 'Този файл не е на диска.';
  @override
  String get attachmentOpenFailed =>
      'Файлът не можа да бъде отворен извън Niman.';
  @override
  String get pictureEditAction => 'Завъртане и изрязване';
  @override
  String get pictureRotateLeft => 'Завъртане наляво';
  @override
  String get pictureRotateRight => 'Завъртане надясно';
  @override
  String get pictureSaveCopy => 'Запази като копие';
  @override
  String get pictureReplace => 'Замени оригинала';
  @override
  String pictureSaved(String name) => 'Запазено като $name';
  @override
  String get pictureReplaced => 'Заменено. Старата снимка е в кошчето.';
  @override
  String get pictureEditFailed => 'Снимката не можа да бъде запазена.';
  @override
  String get copyPlaceLink => 'Копиране на връзка към това място';
  @override
  String get placeLinkCopied => 'Връзката е копирана';
  @override
  String pdfPageLabel(String name, int page) => '$name, с. $page';
  @override
  String get annotationsFolderTitle => 'Папка за анотации';
  @override
  String get annotationsFolderSubtitle =>
      'Бележки, които анотират PDF или книга';
  @override
  String get captureFolderTitle => 'Папка за уеб записи';
  @override
  String get captureFolderSubtitle =>
      'Уеб страници и цитати, запазени като нови бележки';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Папка за експорт';
  @override
  String get exportOpensInSubtitle =>
      'Къде се отваря прозорецът за запазване на експорт';
  @override
  String get exportOpensInSystem => 'Където го отвори системата';
  @override
  String get exportOpensInLibrary => 'Папката на тази библиотека';
  @override
  String get annotationNoteSuffix => 'Анотация';
  @override
  String get annotateAction => 'Анотирай';
  @override
  String get annotationCommentHint => 'Вашият коментар';
  @override
  String get annotationSaved => 'Анотацията е запазена';
  @override
  String get annotationOpenNote => 'Отвори бележката';
  @override
  String get annotationFailed => 'Анотацията не можа да бъде запазена';

  @override
  String get bookmarks => 'Отметки';

  @override
  String get bookmark => 'Отметка';

  @override
  String get bookmarkAdd => 'Постави отметка тук';

  @override
  String get bookmarkRemove => 'Премахни отметката';

  @override
  String get bookmarkRemoved => 'Отметката е премахната';

  @override
  String get bookmarkFailed => 'Отметката не можа да бъде запазена';

  @override
  String get bookmarkNeedsLibrary =>
      'Добавете в библиотеката, за да пазите отметки.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Четене в режим „инкогнито“';

  @override
  String get incognitoStop => 'Изключване на режим „инкогнито“';

  @override
  String get incognitoOn => 'Инкогнито: мястото на четене не се запазва';

  @override
  String get incognitoTurnOff => 'Изключване';

  @override
  String get incognitoAsk =>
      'Връщане към запазеното място или продължаване оттук? При продължаване '
      'това става запазеното място.';

  @override
  String get incognitoGoBack => 'Към запазеното място';

  @override
  String get incognitoGoOn => 'Продължаване оттук';

  @override
  String get bookmarksFilter => 'Филтър на отметките';

  @override
  String get bookmarksEmpty =>
      'Още няма отметки. Бутонът за отметка пази мястото, което четете.';

  @override
  String get bookmarkRename => 'Преименуване на отметката';

  @override
  String get movedToTrash => 'Преместен в коша';
  @override
  String get movedMessage => 'Преместено';
  @override
  String treeMarkedCount(int count) => 'Избрани: $count';
  @override
  String get holidaysTitle => 'Празници';
  @override
  String get holidaysShownTitle => 'Празнична украса';
  @override
  String get holidaysShownSubtitle =>
      'Рисунка на началния екран в празнични дни, никога в бележките';
  @override
  String get holidaysMotionTitle => 'Анимация';
  @override
  String get holidaysMotionSubtitle => 'Веднъж дневно, под три секунди';
  @override
  String get holidaysDaysTitle => 'Дни';
  @override
  String get holidaysDaysSubtitle =>
      'В началото тези на твоя език, избират се един по един';
  @override
  String holidaysDaysValue(int on, int all) => '$on от $all';
  @override
  String get holidaysForEveryone => 'За всички';
  @override
  String get holidaysForLanguage => 'За твоя език';
  @override
  String get holidaysOthers => 'Други';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Нова година',
    Holiday.valentine => 'Свети Валентин',
    Holiday.easter => 'Великден',
    Holiday.bookDay => 'Ден на книгата',
    Holiday.halloween => 'Хелоуин',
    Holiday.christmas => 'Коледа',
    Holiday.epiphany => 'Богоявление',
    Holiday.lunarNewYear => 'Лунна Нова година',
    Holiday.carnival => 'Карнавал',
    Holiday.firstMarch => 'Баба Марта',
    Holiday.midsummer => 'Еньовден',
    Holiday.diwali => 'Дивали',
    Holiday.saintNicholas => 'Никулден',
  };
  @override
  String get treeBoxesTitle => 'Квадратчета винаги видими';
  @override
  String get treeBoxesSubtitle =>
      'Квадратче в края на всеки ред от списъка с файлове го отбелязва с '
      'щракване; отварянето на бележка запазва отметките. Само на компютър.';
  @override
  String get selectRowAction => 'Избери';
  @override
  String get selectAllInFolderAction => 'Избери всички файлове в папката';
  @override
  String get deselectInFolderAction => 'Отмени избора на файловете в папката';
  @override
  String get selectionCloseTooltip => 'Отмени избора на всички';
  @override
  String get deletedMessage => 'Изтрито';
  @override
  String deleteForeverConfirm(String name) =>
      '$name ще бъде изтрит окончателно';

  @override
  String deleteNotesToo(int count) => 'Изтрий и свързаните бележки ($count)';

  @override
  String get deleteFileOnly => 'Изтрий само файла';
  @override
  String get chooseDestination => 'Изберете дестинация';
  @override
  String get libraryRoot => 'Корен на библиотеката';
  @override
  String moveTitle(String name) => 'Премести $name';
  @override
  String headingLevelLabel(int level) => 'Ниво на заглавието $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Все още няма бърза бележка. Изберете съществуваща бележка или '
      'създайте нова — бързата бележка ще се отвори тук.';
  @override
  String get quickNoteChooseAction => 'Изберете бележка…';
  @override
  String get quickNoteCreateAction => 'Създайте нова бележка…';
  @override
  String get quickNoteNewTitle => 'Нова бърза бележка';
  @override
  String get quickNotePickerTitle => 'Избор на бърза бележка';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Нова папка';
  @override
  String get folderPickerEmpty => 'Все още няма папки';
  @override
  String get folderPickerFilter => 'Филтър на папките';
  @override
  String get listFolderTitle => 'Папка за списъци';
  @override
  String get attachmentsFolderTitle => 'Папка за прикачени файлове';

  // Trash (M1).
  @override
  String get trashEmpty => 'Кошът е празен';
  @override
  String get trashFilterHint => 'Филтър по име';
  @override
  String get trashNoMatches => 'Няма съвпадения';
  @override
  String get trashEmptyAction => 'Изпразни коша';
  @override
  String get trashEmptyConfirm =>
      'Това окончателно ще изтрие всичко в коша, включително елементи, '
      'които Niman не е поставил там.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name ще бъде окончателно изтрит (без възстановяване)';
  @override
  String get trashDeletePermanently => 'Изтрий окончателно';
  @override
  String get trashActionFailed =>
      'Бележката не можа да се възстанови или изтрие';
  @override
  String get trashEmptyFailed => 'Кошът не можа да се изпразни';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Отворете папка с Markdown бележки като библиотека';
  @override
  String get openLibraryExisting => 'Отвори съществуваща';
  @override
  String get openLibraryCreate => 'Създайте нова';
  @override
  String get openLibraryCreateTitle => 'Създайте нова библиотека';
  @override
  String get openLibraryFolderName => 'Име на папка';
  @override
  String get openLibraryChooseFolder => 'Изберете папката на библиотеката';
  @override
  String get openLibraryNoneInDocuments =>
      'Тук все още няма библиотека: създайте една.';
  @override
  String get openLibraryChooseParent =>
      'Изберете папката, в която ще бъде създадена библиотеката';
  @override
  String get openLibraryUnsupported =>
      'Тази папка не се поддържа. Изберете папка от хранилището на '
      'устройството.';
  @override
  String get indexingTitle => 'Индексиране…';
  @override
  String get indexingPartial =>
      'Индексирането още върви: резултатите може да са непълни.';
  @override
  String indexingCount(int done, int total) => '$done / $total бележки';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Библиотеки';
  @override
  String get libraryUnreachable => 'Недостъпна';
  @override
  String get libraryOpenedToday => 'Отворена днес';
  @override
  String get libraryOpenedYesterday => 'Отворена вчера';
  @override
  String libraryOpenedDaysAgo(int days) => 'Отворена преди $days дни';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Отворена ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Отворена в момента';
  @override
  String get switchLibraryTitle => 'Смени библиотеката';
  @override
  String get libraryForget => 'Забрави';
  @override
  String libraryForgetTitle(String name) => 'Забравяне на „$name”?';
  @override
  String get libraryForgetExplained =>
      'Тя ще изчезне от този списък. Папката, бележките и настройките на '
      'библиотеката остават непроменени и повторното отваряне я връща на '
      'място.';

  @override
  String get libraryForgetOpenExplained =>
      'Тази библиотека е отворена сега: първо се затваря, а след това '
      'изчезва от списъка. Папката, бележките и настройките на библиотеката '
      'в нея остават непокътнати и повторното отваряне я връща обратно.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Разреши достъп до файлове';
  @override
  String get storageAccessNeeded =>
      'Niman не може да чете бележките ви без „Достъп до всички '
      'файлове”. Разрешете го, за да отворите библиотеката.';
  @override
  String get storageAccessExplained =>
      'Niman чете бележките ви като обикновени файлове, така че Android '
      'трябва да даде достъп до всички файлове. Нищо не се изпраща и се '
      'чете само избраната папка на библиотеката.';
  @override
  String folderAccessDenied(Object error) =>
      'Системата не позволи достъп до папката: $error';
  @override
  String folderPickFailed(Object error) => 'Изборът на папка не успя: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Път на библиотеката';
  @override
  String get reindexTitle => 'Презиндексирай сега';
  @override
  String get reindexDone => 'Презиндексирането е завършено';
  @override
  String get reindexFailed => 'Библиотеката не можа да се прочете отново';
  @override
  String get closeLibraryTitle => 'Затвори библиотеката';
  @override
  String get exportLogTitle => 'Експортирай джурнала за отключване';
  @override
  String get exportLogSubtitle =>
      'Запазете регистрираните събития във файл, който изберете';
  @override
  String get exportLogEmpty => 'Буферът на джурнала е празен';
  @override
  String get quickNoteUnset => 'Не е зададен';
  @override
  String exportLogDone(Object target) => 'Джурналът е експортиран в $target';
  @override
  String exportLogFailed(Object error) => 'Експортирането не успя: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      '„$term” няма точното съвпадение на цялата дума';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Заместени са $occurrences появления „$term” в $notes бележки';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped отворени бележки са пропускнати)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '„$term” няма точното съвпадение на цялата дума'
      '${only == null ? '' : ' — намерено е само $only'}';
  @override
  String get replaceScopeWholeLibrary => 'цялата библиотека';
  @override
  String replaceScopeNote(String note) => 'в $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'в 1 бележка' : 'в $count бележки';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 бележка не бе записана)'
      : ' ($count бележки не бяха записани)';

  // About (issue #80).
  @override
  String get versionTitle => 'Версия';
  @override
  String get changelogTitle => 'Дневник на промените';
  @override
  String get changelogEmpty => 'Няма налични записи в дневника';
  @override
  String get changelogProjectsNotice =>
      'Проектите са в активна разработка: начинът им на работа все още може да '
      'се промени в следващите обновявания.';

  @override
  String changelogWhatsNew(String version) => 'Ново във версия $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'История';
  @override
  String get noteMenuTooltip => 'Действия с бележката';
  @override
  String get historyCurrentVersion => 'Текуща версия';
  @override
  String get historyCurrentSubtitle => 'Бележката в сегашния ѝ вид';
  @override
  String get historyToday => 'Днес';
  @override
  String get historyYesterday => 'Вчера';
  @override
  String get historyReasonSession => 'преди редакция';
  @override
  String get historyReasonInterval => 'по време на редакция';
  @override
  String get historyReasonRestore => 'преди възстановяване';
  @override
  String get historyReasonSync => 'преди синхронизация';
  @override
  String get historyReasonReplace => 'преди замяна';
  @override
  String get historyReasonExternal => 'променена извън Niman';
  @override
  String get historyReasonUnknown => 'открита';
  @override
  String get historySyncBase => 'база за синхронизация';
  @override
  String get historyEmpty =>
      'Все още няма версии. Niman запазва една, когато започнете да '
      'редактирате бележката, а след това най-много по една на няколко '
      'минути, докато пишете.';
  @override
  String historyKept(int kept, int limit) => 'Запазени версии: $kept от $limit';
  @override
  String get historyBaseKept =>
      'Базата за синхронизация се пази и извън лимита.';
  @override
  String get historyOff =>
      'Историята е изключена за тази библиотека (Настройки, Кош и история).';
  @override
  String get historyKeepAction => 'Запази тази версия…';
  @override
  String get historyKeepTitle => 'Запази версията като';
  @override
  String historyKeptDone(String name) => 'Запазена като "$name"';
  @override
  String get historyReasonKept => 'запазена ръчно';
  @override
  String get historyKeptRelease => 'Спри да се пази';
  @override
  String get historyCompareTooltip => 'Сравни две версии';
  @override
  String get historyCompareAction => 'Сравни';
  @override
  String get historyComparePick => 'Изберете две версии за сравнение';
  @override
  String get historyCompareVersionsSubtitle =>
      'Какво се е променило от по-старата към по-новата версия';
  @override
  String get historyLoadFailed => 'Не може да се прочете историята';
  @override
  String get historyCompareSubtitle => 'Сравнена с текущата версия';
  @override
  String get historyTabChanges => 'Промени';
  @override
  String get historyTabVersion => 'Версия';
  @override
  String get historyNoChanges => 'Същият текст като текущата версия.';
  @override
  String get historyRestoreAction => 'Възстанови тази версия';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Да се възстанови ли версията, запазена $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Текущият текст първо се запазва в историята, така че винаги можете '
      'да се върнете.';
  @override
  String get historyRestoreConfirm => 'Възстанови';
  @override
  String historyRestored(String when) =>
      'Възстановена е версията, запазена $when';
  @override
  String get historyRestoreFailed => 'Не може да се възстанови версията';
  @override
  String get actionUndo => 'Отмени';
  @override
  String diffLineRange(int start, int end) => 'Редове $start–$end';
  @override
  String diffLineSingle(int line) => 'Ред $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 непроменен ред' : '$count непроменени реда';
  @override
  String get historyTakeHunk => 'Възстанови тук';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Възстанови 1 промяна' : 'Възстанови $count промени';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Избраните промени се връщат към текста на тази версия. Бележката в '
      'сегашния ѝ вид първо се запазва като версия, така че можеш да отмениш '
      'това.';
  @override
  String get historyNoteChangedReloaded =>
      'Бележката се промени, докато беше тук — сравнението е обновено.';
  @override
  String get historyVersionsTitle => 'Брой пазени версии';
  @override
  String get historyVersionsSubtitle => 'За всяка бележка';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Няма' : '$count';
  @override
  String get historyIntervalTitle => 'Нова версия най-много на всеки';
  @override
  String get historyIntervalSubtitle =>
      'Докато пишете; започването на редакция винаги запазва една';
  @override
  String get historyIntervalOff => 'Не се пазят версии';
  @override
  String historyIntervalValue(int minutes) => '$minutes мин';
  @override
  String get settingsSectionTranscription => 'Транскрипция';
  @override
  String get transcriptionModelTitle => 'Модел';
  @override
  String get transcriptionModelNone => 'Няма';
  @override
  String get transcriptionLanguageTitle => 'Език';
  @override
  String get transcriptionLanguageSubtitle =>
      'Езикът, който се говори във вашите записи. Да го посочите е по-точно '
      'от автоматичното разпознаване.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Като приложението ($language)';
  @override
  String get transcriptionLanguageDetect => 'Автоматично разпознаване';
  @override
  String get transcriptionModelsTitle => 'Модели за транскрипция';
  @override
  String transcriptionModelsUsed(String size) => 'Заети $size';
  @override
  String get transcriptionModelsInstalled => 'Изтеглени';
  @override
  String get transcriptionModelsDownloading => 'Изтеглят се';
  @override
  String get transcriptionModelsAvailable => 'Налични';
  @override
  String get transcriptionModelsFooter =>
      'Моделите остават в хранилището на приложението на това устройство. Не '
      'се копират в библиотеката и не се синхронизират.';
  @override
  String get transcriptionModelDefault => 'По подразбиране';
  @override
  String get transcriptionModelSlow => 'Бавен';
  @override
  String get transcriptionModelHintTiny => 'Най-бърз, най-малко точен';
  @override
  String get transcriptionModelHintBase =>
      'Добър баланс между скорост и точност';
  @override
  String get transcriptionModelHintSmall => 'По-точен, около 3× по-бавен';
  @override
  String get transcriptionModelHintMedium => 'Много точен, бавен на телефон';
  @override
  String get transcriptionModelHintLarge => 'Най-точен, изисква много памет';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Да се изтрие ли моделът $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Ще се освободят $size. Можете да изтеглите модела отново по-късно.';
  @override
  String get downloadFailed =>
      'Изтеглянето не бе успешно. Проверете връзката и опитайте отново.';
  @override
  String get actionRetry => 'Опитай отново';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Връзката прекъсна, нов опит…';
  @override
  String downloadPaused(String progress) => 'На пауза при $progress';
  @override
  String get actionResume => 'Продължи';
  @override
  String get audioTranscribe => 'Транскрибиране';
  @override
  String get audioTrim => 'Подрязване';
  @override
  String get audioTrimWavOnly => 'Могат да се подрязват само WAV клипове';
  @override
  String get audioTrimFailed => 'Клипът не можа да бъде подрязан.';
  @override
  String get audioTrimReplaced => 'Заменено. Старият клип е в кошчето.';
  @override
  String get audioTranscriptNote => 'Запази транскрипцията като бележка';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name вече съществува. Да се замени ли?';
  @override
  String get audioTranscriptNoteFailed => 'Бележката не можа да бъде запазена.';
  @override
  String get audioTranscribeUnsupported => 'На това устройство само WAV записи';
  @override
  String get transcriptionQueued => 'На опашка';
  @override
  String get transcriptionPreparing => 'Аудиото се подготвя…';
  @override
  String transcriptionRunning(int percent) => 'Транскрибиране… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Изтегляне на $model · $percent%';
  @override
  String get transcriptionSaved => 'Транскрипцията е добавена към описанието';
  @override
  String get transcriptionNoSpeech => 'В този запис не е разпозната реч';
  @override
  String get transcriptionFailed => 'Транскрибирането не бе успешно';
  @override
  String get transcriptionPickModelTitle => 'Изберете модел';
  @override
  String get transcriptionPickModelBody =>
      'Транскрибирането става на това устройство и записът никога не се '
      'изпраща. Моделът се изтегля само веднъж.';
  @override
  String get transcriptionPickModelAction => 'Изтегляне и транскрибиране';
  @override
  String get transcriptionModelRecommended => 'Препоръчан';
  @override
  String get transcriptionExistingTitle => 'Този запис вече има описание';
  @override
  String get transcriptionExistingBody =>
      'Да се замени ли с транскрипцията, или транскрипцията да се добави '
      'отдолу?';
  @override
  String get transcriptionAppend => 'Добави отдолу';
  @override
  String get transcriptionReplace => 'Замени';
  @override
  String get settingsSectionSync => 'Синхронизация';
  @override
  String get syncNotConfigured => 'Не е настроена за тази библиотека';
  @override
  String get syncNeverSynced => 'Никога не е синхронизирана';
  @override
  String syncLastSynced(String when) => 'Синхронизирана $when';
  @override
  String get syncRunning => 'Синхронизиране…';
  @override
  String syncScreenSubtitle(String library) => 'Библиотека $library';
  @override
  String get syncUrlLabel => 'Адрес на папката';
  @override
  String get syncUrlRequired => 'Въведете адреса на сървъра';
  @override
  String get syncUrlHint =>
      'Папката трябва да съществува. Копирайте адреса така, '
      'както го показва сървърът.';
  @override
  String get syncBackendWebdav => 'WebDAV сървър';
  @override
  String get syncBackendFolder => 'Локална папка';
  @override
  String get syncFolderLabel => 'Папка';
  @override
  String get syncFolderChoose => 'Избор на папка…';
  @override
  String get syncFolderHint =>
      'Папка на това устройство, която друго приложение държи синхронизирана — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Библиотеката се '
      'синхронизира с нея като със сървър.';
  @override
  String get syncFolderRequired => 'Първо изберете папка';
  @override
  String get syncHttpWarning =>
      'Нешифрована връзка: подходяща през VPN или в локалната ви '
      'мрежа.';
  @override
  String get syncUserLabel => 'Потребител';
  @override
  String get syncUserHint =>
      'Оставете празно, ако сървърът не иска данни за вход.';
  @override
  String get syncPasswordLabel => 'Парола';
  @override
  String get syncPasswordHint =>
      'Пази се в ключодържателя на това устройство, никога във '
      'файловете на библиотеката.';
  @override
  String get syncPasswordKeepHint =>
      'Оставете празно, за да запазите записаната парола.';
  @override
  String get syncShowPassword => 'Покажи паролата';
  @override
  String get syncHidePassword => 'Скрий паролата';
  @override
  String get syncTestAction => 'Тествай връзката';
  @override
  String get syncTesting => 'Тестване…';
  @override
  String get syncRetargetWarning =>
      'С нов адрес или потребител следващата синхронизация '
      'започва отначало като първа.';
  @override
  String get syncTestOk => 'Връзката работи';
  @override
  String get syncModeFull => 'Пълен режим';
  @override
  String get syncModeCompatible => 'Съвместим режим';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Четене, запис и изтриване';
  @override
  String get syncCapEtags => 'Отпечатъци на файловете (ETag)';
  @override
  String get syncCapNoEtags => 'Без отпечатъци на файловете (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Сравнява размер и дата; при съмнение изтегля отново';
  @override
  String get syncCapGuarded => 'Защитени записи';
  @override
  String get syncCapUnguarded => 'Незащитени записи';
  @override
  String get syncCapUnguardedDetail =>
      'Проверява файла на сървъра точно преди запис';
  @override
  String get syncCapMove => 'Преименува без повторно качване';
  @override
  String get syncCapNoMove => 'Без преименуване на сървъра';
  @override
  String get syncCapNoMoveDetail =>
      'Преименуването става изтриване и ново качване';
  @override
  String get syncCompatibleNote =>
      'В съвместим режим синхронизацията работи по същия начин, '
      'с малко повече заявки.';
  @override
  String get syncTestInvalidUrl => 'Невалиден адрес';
  @override
  String get syncTestInvalidUrlHint =>
      'Въведете адрес с http:// или https://, без потребител и '
      'парола в него.';
  @override
  String get syncTestOffline => 'Сървърът е недостъпен';
  @override
  String get syncTestOfflineHint =>
      'Включена ли е VPN връзката? Адрес 10.x или 192.168.x '
      'работи само от същата мрежа.';
  @override
  String get syncTestAuth => 'Потребителят или паролата са отхвърлени';
  @override
  String get syncTestAuthHint => 'Проверете ги и тествайте отново.';
  @override
  String get syncTestNotFound => 'Папката не съществува';
  @override
  String get syncTestNotFoundHint =>
      'Създайте я на сървъра или поправете адреса.';
  @override
  String get syncTestUnsupported => 'Не е WebDAV папка';
  @override
  String get syncTestUnsupportedHint => 'Сървърът отговаря, но не като WebDAV.';
  @override
  String get syncTestFailed => 'Тестът не успя';
  @override
  String get syncSaveFailed =>
      'Настройките не са запазени: паролата не можа да се съхрани тук.';
  @override
  String get syncTestCertificate => 'Сертификатът не е доверен';
  @override
  String get syncTestCertificateHint =>
      'Сертификатът не може да се провери. Доверете му се само ако отпечатъкът '
      'му съвпада с този, който показва сървърът.';
  @override
  String get syncCertTrustTitle => 'Да се довери ли на този сертификат?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Сертификатът за $host не може да се провери.\n\nОтпечатък '
      'SHA-256:\n$fingerprint\n\nДоверете му се само ако това е '
      'очакваният сертификат. Niman приема само този сертификат за тази '
      'дестинация и никой друг.';
  @override
  String get syncCertTrustAction => 'Довери се на този сертификат';
  @override
  String get syncCertTrustedTitle => 'Сертификатът е доверен';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Да се забрави ли този сертификат?';
  @override
  String get syncCertForgetBody =>
      'Тази дестинация се проверява отново спрямо хранилището със сертификати '
      'на устройството и самоподписаният сертификат ще трябва да се потвърди '
      'още веднъж. Нищо друго не се променя.';
  @override
  String get syncCertForgetAction => 'Забрави';
  @override
  String get syncNowAction => 'Синхронизирай сега';
  @override
  String get syncSectionServer => 'Сървър';
  @override
  String get syncServerRow => 'Адрес, потребител и парола';
  @override
  String get syncRetestTitle => 'Тествай сървъра отново';
  @override
  String syncProbedAgo(String when) => 'Последен тест: $when';
  @override
  String get syncDisconnectTitle => 'Разкачи тази библиотека';
  @override
  String get syncDisconnectSubtitle => 'Файловете остават тук и на сървъра';
  @override
  String get syncDisconnectConfirmTitle => 'Да се разкачи ли синхронизацията?';
  @override
  String get syncDisconnectConfirmBody =>
      'Тази библиотека спира да се синхронизира на това '
      'устройство. Не се изтрива нито един файл, нито тук, нито '
      'на сървъра. Ако я свържете отново, първата синхронизация '
      'започва отначало.';
  @override
  String get syncDisconnectConfirm => 'Разкачи';
  @override
  String get syncFirstTitle => 'Първа синхронизация';
  @override
  String get syncFirstIntro => 'Библиотеката е сравнена с папката на сървъра:';
  @override
  String get syncFirstUpload => 'За качване';
  @override
  String get syncFirstDownload => 'За изтегляне';
  @override
  String get syncFirstBoth => 'И от двете страни';
  @override
  String get syncFirstBothHint =>
      'Еднакви: без прехвърляне. Различни: за разрешаване';
  @override
  String get syncFirstNoDelete =>
      'Първата синхронизация не изтрива нищо, нито тук, нито на '
      'сървъра.';
  @override
  String get syncStartAction => 'Започни';
  @override
  String syncMassTrashTitle(int count) => count == 1
      ? 'Да се премести ли 1 файл в коша?'
      : 'Да се преместят ли $count файла в коша?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Липсващи на сървъра: $count от $total синхронизирани '
      'файла. Обикновено това означава грешен адрес, немонтиран '
      'диск на NAS или папка, изпразнена по грешка.';
  @override
  String get syncMassTrashHint =>
      'Ако наистина сте ги изтрили на друго устройство, '
      'потвърдете: тук те отиват в коша.';
  @override
  String get syncMassTrashConfirm => 'Премести в коша';
  @override
  String syncMassDeleteTitle(int count) => count == 1
      ? 'Да се изтрие ли 1 файл от сървъра?'
      : 'Да се изтрият ли $count файла от сървъра?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Липсващи тук: $count от $total синхронизирани файла. Ако '
      'не сте ги изтрили вие, откажете и проверете папката на '
      'библиотеката.';
  @override
  String get syncMassDeleteConfirm => 'Изтрий от сървъра';
  @override
  String get syncStageConnecting => 'Свързване със сървъра…';
  @override
  String get syncStageComparing => 'Сравняване със сървъра…';
  @override
  String syncStageApplying(int done, int total) =>
      'Синхронизиране · $done от $total';
  @override
  String get syncStatusWarnings => 'Синхронизирана с предупреждения';
  @override
  String syncConflictsHeader(int count) =>
      'Променени тук и на сървъра · $count';
  @override
  String get syncConflictHint => 'Нито една от двете версии не е пипана';
  @override
  String get syncResolveAction => 'Разреши';
  @override
  String syncFailuresHeader(int count) => 'Несинхронизирани · $count';
  @override
  String get syncFailuresHint => 'Нов опит при следващата синхронизация';
  @override
  String get syncAbortAuth => 'Сървърът отхвърли паролата';
  @override
  String get syncAbortMissingPassword => 'Няма записана парола';
  @override
  String get syncAbortOffline => 'Сървърът е недостъпен';
  @override
  String get syncAbortRemoteMissing => 'Папката на сървъра вече я няма';
  @override
  String get syncAbortUnsupported => 'Сървърът вече не работи като WebDAV';
  @override
  String get syncAbortFailed => 'Синхронизацията не успя';
  @override
  String get syncAbortNotConfirmed => 'Синхронизацията е отказана';
  @override
  String get syncAbortNothingTouched =>
      'Нито един файл не е пипан. Промените ви остават тук до '
      'следващата успешна синхронизация.';
  @override
  String syncLastSuccess(String when) =>
      'Последна успешна синхронизация: $when';
  @override
  String get syncNoSuccessYet => 'Все още няма успешна синхронизация';
  @override
  String get syncUpdatePasswordAction => 'Обнови паролата';
  @override
  String get syncRetryAction => 'Опитай отново';
  @override
  String get syncOpenSettingsAction => 'Настройки';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Синхронизирана · 1 файл, изтрит другаде, е в коша'
      : 'Синхронизирана · $count файла, изтрити другаде, са в коша';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Синхронизирана · 1 конфликт за разрешаване'
      : 'Синхронизирана · $count конфликта за разрешаване';
  @override
  String get syncShowAction => 'Покажи';
  @override
  String get syncConflictTitle => 'Разреши конфликта';
  @override
  String get syncConflictBinary =>
      'Не е текстов файл: изберете кое копие да запазите.';
  @override
  String get syncConflictKeepNote =>
      'Копието, което не запазите, остава в историята на '
      'бележката.';
  @override
  String get syncKeepLocal => 'Запази версията от това устройство';
  @override
  String get syncKeepRemote => 'Запази версията от сървъра';
  @override
  String get syncConflictLoadFailed => 'Двете версии не могат да се прочетат';
  @override
  String get syncResolveFailed => 'Конфликтът не може да се разреши';
  @override
  String get syncResolved => 'Конфликтът е разрешен';
  @override
  String get syncConflictMoved =>
      'Една от версиите се промени междувременно: конфликтът е прочетен '
      'отново, изберете пак.';
  @override
  String get syncSectionWhen => 'Кога да се синхронизира';
  @override
  String get syncAutoTitle => 'Автоматично';
  @override
  String get syncAutoSubtitle => 'След промени, при отваряне и на интервали';
  @override
  String get syncIntervalTitle => 'Проверявай сървъра на всеки';
  @override
  String get syncIntervalSubtitle => 'Само докато програмата е отворена';
  @override
  String get syncIntervalDialogBody =>
      'За да виждате промените, направени на други устройства, докато '
      'програмата е отворена. С „Никога“ — само след промени и при отваряне.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 минута' : '$count минути';
  @override
  String get syncIntervalNever => 'Никога';
  @override
  String get syncWifiOnlyTitle => 'Само през Wi-Fi';
  @override
  String get syncWifiOnlySubtitle => 'С мобилни данни синхронизирай само ръчно';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 промяна чака' : '$count промени чакат';
  @override
  String syncRetryIn(String wait) => 'нов опит след $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds с';
  @override
  String syncWaitMinutes(int minutes) => '$minutes мин';
  @override
  String get syncWaitingForWifi => 'Изчакване на Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Изчакване на връзка';
  @override
  String get syncMobileDataHint =>
      '„Синхронизирай сега“ пак използва мобилни данни.';
  @override
  String get syncQueueKeptHint =>
      'Промените остават тук, дори ако затворите програмата, и тръгват сами, '
      'когато сървърът отговори.';
  @override
  String get syncAutoPaused => 'Автоматичното синхронизиране е на пауза';
  @override
  String get syncPausedAuthHint =>
      'Възобновява се, когато обновите паролата или синхронизирате ръчно.';
  @override
  String get syncPausedServerHint =>
      'Възобновява се, когато поправите адреса или синхронизирате ръчно.';
  @override
  String get syncPausedConfirmHint =>
      '„Синхронизирай сега“ показва какво ще бъде премахнато и първо пита.';
  @override
  String get syncNeedsConfirmation => 'Изчаква вашето потвърждение';
  @override
  String get syncMergeIntro =>
      'Промените, които не се припокриват, вече са слети; там, където се '
      'припокриват, изберете какво да запазите.';
  @override
  String get syncMergeClean =>
      'Двете версии се сливат сами: нищо не се припокрива.';
  @override
  String get syncMergeNoBase =>
      'Няма обща версия за сливане: навсякъде, където двете копия се '
      'различават, избирате вие.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Припокриване $index от $total';
  @override
  String get syncMergeFromLocal => 'От това устройство';
  @override
  String get syncMergeFromRemote => 'От сървъра';
  @override
  String get syncMergeRemovedLines => 'Премахнати редове';
  @override
  String get syncMergeAbsentLines => 'Липсва в това копие';
  @override
  String get syncMergeKeepLocal => 'Моите';
  @override
  String get syncMergeKeepRemote => 'На сървъра';
  @override
  String get syncMergeKeepBoth => 'И двете';
  @override
  String get syncMergeSave => 'Запази сливането';
  @override
  String get syncMergeKeepWhole => 'Или запазете едно цяло копие';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Пропусни';
  @override
  String get welcomeNext => 'Напред';
  @override
  String get welcomeBack => 'Назад';
  @override
  String get welcomeStart => 'Започни да пишеш';
  @override
  String get welcomeClose => 'Затвори';
  @override
  String get welcomeNotesTitle => 'Бележките ти са файлове';
  @override
  String get welcomeNotesBody =>
      'Една бележка е един .md файл, в папки, които избираш. Без акаунт '
      'и без наш формат: остават твои и без Niman и се синхронизират с '
      'твоя сървър.';
  @override
  String get welcomeModesTitle => 'Пиши, както ти харесва';
  @override
  String get welcomeModesBody =>
      'Виж бележката оформена, докато я пишеш, или пиши нейния Markdown. '
      'С [[ свързваш друга бележка; формулите и диаграмите се чертаят '
      'сами.';
  @override
  String get welcomeKindsTitle => 'Бележката може да е и нещо повече';
  @override
  String get welcomeKindsBody =>
      'Списък за пазаруване, дъска, тесте карти, презентация. Променя се '
      'само изгледът: файлът си остава бележка.';
  @override
  String get welcomeWorkTitle => 'Захвани се с нещо голямо';
  @override
  String get welcomeWorkBody =>
      'Проектът държи заедно роман, курс, дипломна работа или софтуер. '
      'На дъска подреждаш бележки и картини и ги свързваш със стрелки.';
  @override
  String get welcomeReadTitle => 'Чети и учи';
  @override
  String get welcomeReadBody =>
      'PDF файловете, книгите и комиксите се отварят там, където е '
      'спряло четенето. Каквото маркираш, отива в бележка и може да '
      'стане карти за преговор.';
  @override
  String get welcomeDaysTitle => 'Следи дните си';
  @override
  String get welcomeDaysBody =>
      'Задачи със срокове и напомняния, бележка на ден в дневника, '
      'събития в календара. Начало събира каквото ти трябва днес.';
  @override
  String get welcomeQuestionTitle => 'Писал ли си вече Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Това определя само как стартира приложението. Всеки редактор '
      'можеш да включиш или изключиш в Настройки → Редактор по '
      'всяко време.';
  @override
  String get welcomeAnswerNone => 'Никога';
  @override
  String get welcomeAnswerNoneHint =>
      'Живият редактор, а Markdown източникът не се предлага, '
      'докато не го включиш.';
  @override
  String get welcomeAnswerSome => 'Малко';
  @override
  String get welcomeAnswerSomeHint =>
      'Живият редактор отваря бележките; Markdown източникът е на '
      'един превключвател.';
  @override
  String get welcomeAnswerFluent => 'Постоянно';
  @override
  String get welcomeAnswerFluentHint =>
      'Markdown източникът, както идва приложението.';
  @override
  String get welcomeTourOffer => 'Покажи ми приложението';
  @override
  String get welcomeTourOfferNote =>
      'Обиколката започва, когато първата ти библиотека е отворена, '
      'и сочи към истинските контроли.';
  @override
  String get welcomeDeckCommand => 'Какво може Niman';
  @override
  String get welcomeTourCommand => 'Направи обиколка';
  @override
  String get tourDone => 'Готово';
  @override
  String get tourOfferTitle => 'Да те разведа?';
  @override
  String get tourOfferBody =>
      'Няколко стъпки из приложението, сочещи към истинските '
      'контроли. Можеш да спреш на всяка стъпка и да продължиш '
      'по-късно от палитрата с команди.';
  @override
  String get tourOfferYes => 'Покажи';
  @override
  String get tourOfferNo => 'Не сега';
  @override
  String get tourTreeTitle => 'Твоята библиотека';
  @override
  String get tourTreeBody =>
      'Това е папката, която избра, папка по папка. Всичко, което '
      'направиш с файл извън Niman, се появява тук в момента, в '
      'който пристигне.';
  @override
  String get tourCreateTitle => 'Създай бележка';
  @override
  String get tourCreateBody =>
      'Бележки, списъци, гласови бележки, шаблони, папки и бързата '
      'бележка започват всички оттук.';
  @override
  String get tourNoteTitle => 'Една бележка наведнъж';
  @override
  String get tourNoteBody =>
      'Бележката на екрана; отворените остават в раздели отгоре, а '
      'в широк прозорец до нея може да се отвори втори панел.';
  @override
  String get tourModesTitle => 'Три начина да пишеш';
  @override
  String get tourModesBody =>
      'Пиши Markdown източника, пиши го както се чете, или го чети '
      '— този превключвател е за бележка, а настройката на '
      'библиотеката решава какво се отваря.';
  @override
  String get tourToolbarTitle => 'Лентата с инструменти';
  @override
  String get tourToolbarBody =>
      'Форматиране на реда, в който си, и същите действия с десен '
      'клик. Всяка конструкция, която Niman чете, е в мамения лист.';
  @override
  String get tourCheatsheetTitle => 'Всяка конструкция, написана отстрани';
  @override
  String get tourCheatsheetBody =>
      'Това е маменият лист. Всеки пример може да се копира, а '
      'Вмъкни го слага в отворената бележка.';
  @override
  String get tourCheatsheetOpen => 'Отвори го';
  @override
  String get tourDockTitle => 'Структура, етикети, история';
  @override
  String get tourDockBody =>
      'Структурата на бележката, етикетите и предишните ѝ версии, '
      'отстрани. На телефона менюто на бележката отваря същите три.';
  @override
  String get tourLibraryTitle => 'Менюто на библиотеката';
  @override
  String get tourLibraryBody =>
      'Твоята библиотека е наименувана в началото на лентата. Менюто ѝ '
      'отваря друга библиотека, показва синхронизацията, внася папка и '
      'затваря тази.';
  @override
  String get tourPlacesBody =>
      'Начало, Бележки, Задачи, Дневник, Книги, Учене, Проекти и '
      'Статистика, всяко със своето име. Десен клик върху едно отваря '
      'менюто му: отвори го до бележките или го скрий от лентата.';
  @override
  String get tourBarBody =>
      'Четирите места, които използваш най-много; избираш ги в Настройки '
      '→ Навигация. Останалите са под Още.';
  @override
  String get tourColumnTitle => 'Колона за всяко място';
  @override
  String get tourColumnBody =>
      'До бележките всяко място има своя колона: дървото на Бележки, '
      'изгледите на Задачи, месеца на Дневника, рафтовете на Книги, '
      'тестетата на Учене. Натискането на мястото, на което си, я показва '
      'или скрива.';
  @override
  String get tourSearchBody =>
      'Бележки, задачи, команди и настройки в едно търсене: пиши, за да '
      'скочиш до едно от тях или да го изпълниш.';
  @override
  String get tourCreatePhoneBody =>
      'Плюсът отваря листа Нов: бележка, задача, събитие, днешния запис в '
      'дневника и друго. Задържан, прави онова, за което е мястото.';
  @override
  String get tourMoreBody =>
      'Местата, които лентата пропуска, после библиотеката — смяна, '
      'синхронизация, внасяне, кошът — и Настройки.';
  @override
  String get tourNotePhoneBody =>
      'Бележката на екрана. Отворените бележки остават отворени: числото '
      'в лентата ѝ отваря списъка им.';
  @override
  String welcomePageOf(int page, int of) => '$page от $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Отмятане на вложените квадратчета';
  @override
  String get cascadeChecklistSubtitle =>
      'Отмятането на квадратче отмята и вложените под него. '
      'Махането на отметката ги оставя както са.';
  @override
  String get linkPreviewTitle => 'Преглед на връзките';
  @override
  String get linkPreviewSubtitle =>
      'Задръжте показалеца върху връзка в изгледа за четене или дръжте Ctrl '
      '(⌘ на Mac) върху нея в редактора, за да видите бележката, към която '
      'води, в малка карта. На сензорен екран натиснете и задръжте връзка в '
      'изгледа за четене.';
  @override
  String get linkPreviewOpen => 'Отвори';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Преизгради индекса';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Имахте предвид $fix?';
  @override
  String get templateHintNoFix =>
      'Не се предлага поправка — текстът остава както е написан.';
  @override
  String get templateHintFixAction => 'Поправи';
  @override
  String get templateHintDismissAction => 'Отхвърли';
  @override
  String templateProblems(int count) =>
      count == 1 ? '1 проблем в този шаблон' : '$count проблема в този шаблон';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Заглавия в $named';
  @override
  String wikilinkBlocksIn(String named) => 'Блокове в $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Заглавия в цялата библиотека';
  @override
  String get wikilinkBlocksEverywhere => 'Блокове в цялата библиотека';
  @override
  String wikilinkPlacesIn(String named) => 'Места в $named';
  @override
  String get wikilinkThisNote => 'тази бележка';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Никое заглавие не съвпада с „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Никой блок не съвпада с „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Никоя бележка не съвпада с „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Няма файл, който да съвпада с „$query“.';
  @override
  String get wikilinkNoHeading => 'тази бележка няма заглавие с това име';
  @override
  String get wikilinkNoBlock => 'тази бележка няма блок с този ИД';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'никоя бележка в библиотеката няма такова заглавие';
  @override
  String get wikilinkNoBlockAnywhere =>
      'никоя бележка в библиотеката няма блок с този ИД';
  @override
  String get wikilinkNoNote =>
      'нищо в библиотеката няма това име или псевдоним';
  @override
  String wikilinkAlias(String alias) => 'псевдоним $alias';
  @override
  String get wikilinkBookNote =>
      'Страницата се избира, не се именува от списък: въведете номера ѝ.';
  @override
  String get wikilinkFooterMove => 'премести';
  @override
  String get wikilinkFooterOr => 'или';
  @override
  String get wikilinkFooterInsert => 'вмъкни';
  @override
  String get wikilinkFooterClose => 'затвори';
  @override
  String get suggesterPageHint => 'въведете число';
  @override
  String get suggesterChapterHint => 'именувайте файл в книгата';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'отворени фигурни скоби без затваряне: нищо не затваря този заместител';
  @override
  String get templateProblemEmptyPlaceholder =>
      'празен заместител: няма име между скобите';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'непознат заместител „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” няма етикет: не пита нищо и заместителят остава на мястото си';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” няма име: не брои нищо и заместителят остава на мястото си';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” не приема филтри: курсорът не се поставя и заместителят остава '
      'на мястото си';
  @override
  String get templateProblemUnclosedQuote =>
      'незатворена кавичка във формата за дата: всичко след нея се чете като '
      'обикновен текст';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'непознат токен за дата „$token”';
  @override
  String get templateProblemEmptyFilter => 'празен филтър: няма име след „|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” премества дата: преместване приемат само $formats, и то само '
      'преди всеки друг филтър';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” не е преместване на дата: преместването е число и единица, '
      'като „+7d” или „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” се закача за $units, а не за „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” иска число за ширината си, а „$argument” не е число';
  @override
  String templateProblemUnknownFilter(String name) => 'непознат филтър „$name”';
  @override
  String get diagramTitle => 'Диаграма';

  @override
  String get fullScreen => 'Цял екран';
  @override
  String get commandInsertDiagram => 'Вмъкни диаграма…';

  @override
  String get toolbarDiagram => 'Диаграма';

  @override
  String diagramAllKinds(int count) => 'Всички $count вида';

  @override
  String get diagramCommonKinds => 'Често използвани';

  @override
  String diagramOpensBuilder(String kind) => '$kind, отваря конструктора';

  @override
  String diagramInsertsStarter(String kind) => '$kind, вмъква шаблон';

  @override
  String get diagramKindFlowchart => 'Блок-схема';

  @override
  String get diagramHintFlowchart => 'Стъпки и избори';

  @override
  String get diagramKindSequence => 'Последователност';

  @override
  String get diagramHintSequence => 'Съобщения по ред';

  @override
  String get diagramKindPie => 'Кръгова';

  @override
  String get diagramHintPie => 'Дялове от цяло';

  @override
  String get diagramKindGantt => 'Гант';

  @override
  String get diagramHintGantt => 'Задачи по дати';

  @override
  String get diagramKindMindMap => 'Интелектуална карта';

  @override
  String get diagramHintMindMap => 'Идеи около корен';

  @override
  String get diagramKindTimeline => 'Времева линия';

  @override
  String get diagramHintTimeline => 'Събития по ред';

  @override
  String get diagramKindClass => 'Класове';

  @override
  String get diagramHintClass => 'Типове и връзки';

  @override
  String get diagramKindState => 'Състояния';

  @override
  String get diagramHintState => 'Състояния и преходи';

  @override
  String get diagramKindEr => 'Същност-връзка';

  @override
  String get diagramHintEr => 'Същности и връзки';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Хора и системи';

  @override
  String get diagramKindRequirement => 'Изисквания';

  @override
  String get diagramHintRequirement => 'Нужди и как се покриват';

  @override
  String get diagramKindJourney => 'Потребителски път';

  @override
  String get diagramHintJourney => 'Как е минала задачата';

  @override
  String get diagramKindGitGraph => 'Git граф';

  @override
  String get diagramHintGitGraph => 'Клонове и къмити';

  @override
  String get diagramKindKanban => 'Канбан';

  @override
  String get diagramHintKanban => 'Карти в колони';

  @override
  String get diagramKindQuadrant => 'Квадрант';

  @override
  String get diagramHintQuadrant => 'Точки по две оси';

  @override
  String get diagramKindXyChart => 'XY диаграма';

  @override
  String get diagramHintXyChart => 'Колони и линии';

  @override
  String get diagramKindSankey => 'Санки';

  @override
  String get diagramHintSankey => 'Потоци между възли';

  @override
  String get diagramKindBlock => 'Блок';

  @override
  String get diagramHintBlock => 'Блокове в мрежа';

  @override
  String get diagramKindPacket => 'Пакет';

  @override
  String get diagramHintPacket => 'Полета по битове';

  @override
  String get diagramKindRadar => 'Радар';

  @override
  String get diagramHintRadar => 'Криви по оси';

  @override
  String get diagramKindTreemap => 'Дървовидна карта';

  @override
  String get diagramHintTreemap => 'Дърво като площи';

  @override
  String get diagramKindArchitecture => 'Архитектура';

  @override
  String get diagramHintArchitecture => 'Услуги и връзки';

  @override
  String get commandExpandSelection => 'Разшири избора';

  @override
  String get commandShrinkSelection => 'Стесни избора';

  @override
  String get commandGoToHeading => 'Към заглавие';

  @override
  String get commandGoToLine => 'Към ред';

  @override
  String get commandNextHeading => 'Следващо заглавие';

  @override
  String get commandPreviousHeading => 'Предишно заглавие';

  @override
  String get commandToggleFold => 'Свиване или разгъване';

  @override
  String get commandFoldAll => 'Свий всичко';

  @override
  String get commandUnfoldAll => 'Разгъни всичко';

  @override
  String goToLineHint(int line, int lines) =>
      'Ред $line от $lines. Въведете номер на ред или ред:колона.';

  @override
  String get commandInsertTemplate => 'Вмъкни шаблон';
  @override
  String get commandInsertColumns => 'Вмъкни колони';

  @override
  String get commandInsertEisenhower => 'Вмъкни матрица на Айзенхауер';

  @override
  String get eisenhowerMatrix => 'Матрица на Айзенхауер';

  @override
  String get commandInsertMindMap => 'Вмъкни интелектуална карта';

  @override
  String get commandConvertListToMindMap =>
      'Превърни списъка в интелектуална карта';
  @override
  String get commandMoveLineUp => 'Премести реда нагоре';
  @override
  String get commandMoveLineDown => 'Премести реда надолу';
  @override
  String get commandDuplicateLineUp => 'Дублирай реда нагоре';
  @override
  String get commandDuplicateLineDown => 'Дублирай реда надолу';
  @override
  String get commandDeleteLine => 'Изтрий реда';
  @override
  String get commandInsertLineBelow => 'Вмъкни ред отдолу';
  @override
  String get commandInsertLineAbove => 'Вмъкни ред отгоре';
  @override
  String get commandSelectLine => 'Избери реда';

  @override
  String get commandFormatTable => 'Форматиране на таблицата';
  @override
  String get commandGoToMatchingBracket => 'Към съответната скоба';
  @override
  String get commandToggleComment => 'Превключване на коментар';
  @override
  String get commandJoinLines => 'Обединяване на редове';
  @override
  String get commandUpperCase => 'Преобразуване в главни букви';
  @override
  String get commandLowerCase => 'Преобразуване в малки букви';
  @override
  String get commandTitleCase => 'Преобразуване в заглавни начални букви';
  @override
  String get commandSortLinesAscending =>
      'Сортиране на редове във възходящ ред';
  @override
  String get commandSortLinesDescending => 'Сортиране на редове в низходящ ред';
  @override
  String get toolMindMapSubtitle =>
      'Заменя списъка при курсора с интелектуална карта';

  @override
  String get toolMindMapNeedsList => 'Курсорът не е в списък';

  @override
  String get toolEisenhowerSubtitle => 'Мрежа от спешни и важни задачи';

  @override
  String get eisenhowerUrgent => 'Спешно';

  @override
  String get eisenhowerNotUrgent => 'Не е спешно';

  @override
  String get eisenhowerImportant => 'Важно';

  @override
  String get eisenhowerNotImportant => 'Не е важно';

  @override
  String get toolNeedsEditor => 'Бележката не е отворена в редактора';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Разпознаване на текст';

  @override
  String get ocrIntro =>
      'Чете текста от сканирани PDF файлове и изображения в бележка '
      'до тях. Всичко работи на това устройство: механизмът и всеки '
      'език се изтеглят веднъж, когато потрябват за първи път.';

  @override
  String get ocrEngineTitle => 'Механизъм';

  @override
  String get ocrEngineSystem => 'Системна библиотека';

  @override
  String get ocrEngineBundled => 'Включен в приложението';

  @override
  String get ocrEngineUnavailable => 'Няма механизъм за това устройство';

  @override
  String get ocrEngineDeleteTitle => 'Да се изтрие ли механизмът?';

  @override
  String get ocrQualityTitle => 'Качество';

  @override
  String get ocrQualityFast => 'Бързо';

  @override
  String get ocrQualityBest => 'Най-добро';

  @override
  String get ocrQualityHint =>
      'Бързо: 1–4 MB на език, пъргаво на всяко устройство. '
      'Най-добро: 10–15 MB на език, по-точно при трудни сканирания, '
      'два до три пъти по-бавно. Всяко качество има свои езици.';

  @override
  String get ocrLanguageTitle => 'Език по подразбиране';

  @override
  String get ocrAlsoTitle => 'Втори език';

  @override
  String get ocrAlsoSubtitle => 'За страници, в които се смесват два езика';

  @override
  String get ocrAlsoNone => 'Няма';

  @override
  String ocrOnDevice(String size) => 'На това устройство · $size';

  @override
  String get ocrOtherLanguages => 'Други езици';

  @override
  String ocrSearchLanguages(int count) => 'Търсене сред $count езика';

  @override
  String get ocrLanguageDefault => 'По подразбиране';

  @override
  String ocrLanguageDeleteTitle(String language) =>
      'Да се изтрие ли $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Ще се освободят $size. Файлът ще бъде изтеглен отново, '
      'когато разпознаването на текст има нужда от него.';

  @override
  String get ocrRecognizeAction => 'Разпознай текста';

  @override
  String get ocrPagesTitle => 'Страници';

  @override
  String ocrPagesAll(int count) => 'Всички $count';

  @override
  String ocrPagesThis(int page) => 'Тази страница ($page)';

  @override
  String get ocrPagesFrom => 'От';

  @override
  String get ocrPagesTo => 'до';

  @override
  String get ocrSavedAs => 'Ще се запише като';

  @override
  String get ocrSavedAsHint =>
      'Бележка до файла, по един раздел за страница. Търсенето я '
      'намира като всяка бележка.';

  @override
  String get ocrPdfHasText =>
      'Този PDF вече съдържа текст: може би не е нужно да се разпознава.';

  @override
  String ocrNeedsDownload(String size) => 'Първо изтегляне от $size';

  @override
  String get ocrNeedsDownloadHint => 'Само веднъж: после работи офлайн.';

  @override
  String get ocrDownloadAndRecognize => 'Изтегли и разпознай';

  @override
  String ocrRecognizing(int page, int total) =>
      'Разпознаване на стр. $page от $total';

  @override
  String get ocrPreparing => 'Изтегля се нужното за разпознаването…';

  @override
  String ocrRecognized(int words) => 'Текстът е разпознат · думи: $words';

  @override
  String get ocrOpenText => 'Отвори текста';

  @override
  String get ocrFailed => 'Разпознаването на текст не успя';

  @override
  String get commandNeedOcrFile => 'Нужен е PDF или изображение на екрана';

  @override
  String get ocrTextTitle => 'Текст';

  @override
  String get ocrScanTitle => 'Сканиране';

  @override
  String get ocrOpenAsNote => 'Отвори като бележка';

  @override
  String get ocrShowText => 'Покажи текста';

  @override
  String get ocrHideText => 'Скрий текста';

  @override
  String get ocrCopyText => 'Копирай';
  @override
  String get ocrAreaTitle => 'Разпознат текст';
  @override
  String get ocrAreaAction => 'Текст от област';
  @override
  String get ocrAreaNothing => 'Не е намерен текст.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'стр. $page: редове без място на сканирането: $lines. '
      'Бележките там се отнасят до цялата страница.';

  @override
  String ocrRecognizeAgain(int page) => 'Разпознай отново стр. $page';

  @override
  String get captureWebPage => 'Запазване на уеб страница';

  @override
  String get capturePageField => 'Страница';

  @override
  String get captureFromClipboard => 'Взето от клипборда.';

  @override
  String get captureInvalidUrl => 'Уеб адресът започва с http:// или https://.';

  @override
  String get captureRead => 'Прочитане';

  @override
  String get captureDownloading => 'Изтегляне…';

  @override
  String captureDownloaded(String size) => 'Изтеглено · $size';

  @override
  String captureFewWords(int words) => 'Намерени са само $words думи';

  @override
  String get captureRunningBrowser => 'Страницата се изпълнява в браузър…';

  @override
  String get captureBrowserPrivacy =>
      'Браузърът работи скрито, със собствен профил, който после се изтрива: '
      'вашият браузър и влизанията в него не се засягат.';

  @override
  String get captureReadInBrowser =>
      'Прочетено след изпълнение на страницата в браузър';

  @override
  String get captureNoArticle =>
      'Не е намерена статия: бележката ще запази заглавието, описанието и '
      'връзката.';

  @override
  String get captureTitleField => 'Заглавие';

  @override
  String get captureFolderField => 'Папка';

  @override
  String get captureAddTag => 'Добавяне на етикет';

  @override
  String get capturePreview => 'Преглед';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words думи · $minutes мин';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Изтегляне на изображенията ($count) в $folder/';

  @override
  String get captureRemoved => 'Премахнато';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Скриптове: $scripts, стилове: $styles';

  @override
  String get captureRemovedMenu => 'Навигационното меню';

  @override
  String get captureRemovedBanner => 'Банер за бисквитки';

  @override
  String captureRemovedAround(int words) =>
      'Останалата част от страницата · $words думи';

  @override
  String get captureSaveNote => 'Запазване на бележката';

  @override
  String get captureSaving => 'Запазване…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman не можа да прочете тази страница: тя показва текста си само '
      'след вход или скрипт, който не можа да се изпълни. [Отворете '
      'връзката](<$url>), за да я прочетете.';

  @override
  String get captureFailScheme =>
      'Могат да се запазват само страници с http и https.';

  @override
  String get captureFailRedirects => 'Страницата пренасочва твърде много пъти.';

  @override
  String get captureFailTimeout => 'Страницата не отговори навреме.';

  @override
  String get captureFailTooLarge => 'Страницата е по-голяма от 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Това не е уеб страница: файл, PDF или изображение.';

  @override
  String captureFailStatus(String code) => 'Сайтът отговори с грешка ($code).';

  @override
  String get captureFailNetwork =>
      'Страницата не е достъпна: проверете връзката.';

  @override
  String get captureDropHint => 'Пуснете, за да запазите тази страница';

  @override
  String get captureDropDetail => 'Прозорецът за запазване ще се отвори с нея.';

  @override
  String get captureSaveToNiman => 'Запазване в Niman';

  @override
  String get captureBackgroundHint =>
      'Връщате се в браузъра; известие ще ви каже, когато бележката е готова.';

  @override
  String get captureAppendToNote => 'Добавяне към бележка';

  @override
  String get captureAppend => 'Добавяне';

  @override
  String captureReadingHost(String host) => 'Четене на $host…';

  @override
  String captureSavedTitle(String title) => 'Запазено: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words думи · $images изображения';

  @override
  String get captureSavedUnreadable => 'Запазено без статията';

  @override
  String captureUnreadableBody(String host) =>
      '$host не можа да бъде прочетен: запазени са заглавието, описанието и '
      'връзката';

  @override
  String captureQuoteAdded(String note) => 'Цитатът е добавен в $note';

  @override
  String captureQuoteFrom(String title) => 'от „$title“';

  @override
  String captureFailedTitle(String host) => '$host не можа да бъде запазен';

  @override
  String get captureShowFolder => 'Показване на папката';

  @override
  String get captureOpen => 'Отваряне';

  @override
  String get captureQuote => 'Цитат';

  @override
  String captureNewNoteIn(String folder) => 'Нова бележка в $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Изтегляне на изображенията в $folder/';

  @override
  String get highlightAction => 'Маркирай';

  @override
  String get highlightMark => 'Маркиране';
  @override
  String get gatherHighlightsAction => 'Събери откроеното';
  @override
  String get gatherHighlightsEmpty => 'Още няма нищо открито или анотирано.';
  @override
  String get gatherHighlightsKeep => 'Запази в бележката с анотациите';
  @override
  String get gatherHighlightsKept => 'Запазено в бележката с анотациите.';
  @override
  String get gatherHighlightsHeading => 'Откроено';

  @override
  String get highlightRemove => 'Премахни маркирането';

  @override
  String get highlightFailed => 'Маркирането не можа да бъде запазено';

  @override
  String get highlightYellow => 'Жълто';

  @override
  String get highlightGreen => 'Зелено';

  @override
  String get highlightBlue => 'Синьо';

  @override
  String get highlightPink => 'Розово';

  @override
  String get selectionListen => 'Слушай';

  @override
  String get highlightInYellow => 'Маркирай в жълто';

  @override
  String get highlightInGreen => 'Маркирай в зелено';

  @override
  String get highlightInBlue => 'Маркирай в синьо';

  @override
  String get highlightInPink => 'Маркирай в розово';

  @override
  String get otherApps => 'Други приложения';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Преводачи, асистенти, търсене: 1 приложение'
      : 'Преводачи, асистенти, търсене: $count приложения';

  @override
  String get otherAppsPinned => 'Закачени';

  @override
  String get otherAppsAll => 'Всички';

  @override
  String get otherAppsPinHint =>
      'Кабърчето поставя приложението на първия лист, над „Други приложения“.';

  @override
  String otherAppsFailed(String app) => '$app не можа да приеме текста';

  @override
  String get otherAppsBack => 'Обратно към „Още“';

  @override
  String get highlightCopy => 'Копирай';

  @override
  String get pasteAsMarkdown => 'Поставяне като Markdown';

  @override
  String get pastedAsTable => 'Поставено като таблица';

  @override
  String get pastedAsLink => 'Поставено като връзка';

  @override
  String get pasteAsText => 'Постави като текст';

  @override
  String attachFailed(String name) => 'Неуспешно прикачване на $name';

  @override
  String get pastedAsMarkdown => 'Поставено като Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Поставено като Markdown · с връзка към $host';

  @override
  String get settingsAreaNavigation => 'Навигация';

  @override
  String get navigationIntro =>
      'Плъзнете място там, където го искате; скритото остава в палитрата с '
      'команди. На компютър колоната вляво показва всички без скритите, в '
      'този ред.';

  @override
  String get navigationScopeLibrary => 'Тази библиотека';

  @override
  String get navigationScopeDevice => 'Само на това устройство';

  @override
  String get tabMore => 'Още';
  @override
  String get navigationPhoneBar => 'Лента на телефона';
  @override
  String get navigationSectionBar => 'В лентата';
  @override
  String get navigationSectionMore => 'В „Още“';
  @override
  String get navigationSectionHidden => 'Скрити';
  @override
  String get navigationNothingHidden => 'Нищо не е скрито';
  @override
  String get navigationMoveToBar => 'Преместване в лентата';
  @override
  String get navigationMoveUnderMore => 'Преместване в „Още“';
  @override
  String get navigationBarFull =>
      'В лентата се събират четири места: първо извадете едно';
  @override
  String get navigationLastInBar => 'Едно място винаги остава в лентата';
  @override
  String navigationNotInBar(String place) => '$place не може да бъде в лентата';
  @override
  String backToPlace(String place) => 'назад към $place';
  @override
  String get morePlaces => 'Места';
  @override
  String get moreImportConvert => 'Внос и преобразуване';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 конфликт' : '$count конфликта';
  @override
  String get navigationAlwaysShown => 'Винаги показано';
  @override
  String get featuresTitle => 'Функции';
  @override
  String get featureOffInFeatures => 'Изключено във Функции';
  @override
  String get featureOffInLibrary => 'Изключено в тази библиотека';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Изключено в тази библиотека: $feature';
  @override
  String get featureNameSearch => 'Търсене';
  @override
  String get featureNameQuickNote => 'Бърза бележка';
  @override
  String get featureNameTemplates => 'Шаблони';
  @override
  String get featureNameCapture => 'Запазване на уеб страници';
  @override
  String get featureNameTodo => 'Задачи и напомняния';
  @override
  String get featureNameJournal => 'Дневник';
  @override
  String get featureNameCalendar => 'Календар';
  @override
  String get featureNameLists => 'Списъци';
  @override
  String get featureNameShopping => 'Списъци за пазаруване';
  @override
  String get featureNameAudio => 'Гласови бележки';
  @override
  String get featureNameTranscription => 'Транскрипция';
  @override
  String get featureNameSlides => 'Презентации';
  @override
  String get featureNameFlashcards => 'Карти и учене';
  @override
  String get featureNameReaders => 'Четци за PDF, EPUB и комикси';
  @override
  String get featureNameAnnotations => 'Анотации';
  @override
  String get featureNameOcr => 'Разпознаване на текст';
  @override
  String get featureNameHome => 'Начало';
  @override
  String get featureNameWidgets => 'Джаджи на началния екран';
  @override
  String get featuresDescription =>
      'Какво използва тази библиотека. Изключването не изтрива нищо от '
      'файловете ви.';
  @override
  String get featuresPresetLabel => 'Предварителна настройка';
  @override
  String get featurePresetEverything => 'Всичко';
  @override
  String get featurePresetWriting => 'Писане';
  @override
  String get featurePresetNotesOnly => 'Само бележки';
  @override
  String get featurePresetTasks => 'Задачи и дневник';
  @override
  String get featurePresetCustom => 'Персонализирана';
  @override
  String get featurePresetEverythingHint => 'цялото приложение';
  @override
  String get featurePresetWritingHint => 'бележки, търсене, шаблони, четци';
  @override
  String get featurePresetNotesOnlyHint => 'бележки, търсене, връзки';
  @override
  String get featurePresetTasksHint => 'задачи, дневник, календар, Начало';
  @override
  String get featuresSectionFinding => 'Търсене и писане';
  @override
  String get featuresSectionPlanning => 'Планиране';
  @override
  String get featuresSectionKinds => 'Видове бележки';
  @override
  String get featuresSectionReading => 'Четене';
  @override
  String get featuresSectionAround => 'Около приложението';
  @override
  String featureNeeds(String feature) => 'Изисква: $feature';
  @override
  String get featureAboutSearch => 'Намира думи във всички бележки';
  @override
  String get featureAboutQuickNote => 'Една бележка винаги под ръка';
  @override
  String get featureAboutTemplates =>
      'Нови бележки, които започват вече попълнени';
  @override
  String get featureAboutCapture =>
      'Запазва уеб страници и цитати като бележки';
  @override
  String get featureAboutTodo => 'Неща за вършене в todo.txt, с напомняния';
  @override
  String get featureAboutJournal => 'По една бележка на ден';
  @override
  String get featureAboutCalendar => 'Събития в calendar.txt, с напомняния';
  @override
  String get featureAboutLists => 'Бележки с точки за отмятане';
  @override
  String get featureAboutShopping => 'Какво да купите и колко';
  @override
  String get featureAboutAudio => 'Гласови записи в бележка';
  @override
  String get featureAboutTranscription => 'Превръща гласовите записи в текст';
  @override
  String get featureAboutSlides => 'Бележки, показани като презентация';
  @override
  String get featureAboutFlashcards =>
      'Карти с въпрос и отговор за учене наизуст';
  @override
  String get featureAboutKanban =>
      'Карти, които се местят от колона в колона с напредъка на работата';
  @override
  String get featureAboutReaders => 'Отваря PDF, книги и комикси в Niman';
  @override
  String get featureAboutAnnotations =>
      'Маркирания и коментари към прочетеното';
  @override
  String get featureAboutCatalogs =>
      'Намира и изтегля книги от онлайн каталози';
  @override
  String get featureAboutOcr =>
      'Чете текста в изображения и сканирани страници';
  @override
  String get featureAboutHome => 'Начална страница с плочките, които изберете';
  @override
  String get featureAboutWidgets =>
      'Вашите задачи и бележки на началния екран на телефона';
  @override
  String get featureOffSearch => 'Изключено: няма екран и команди за търсене';
  @override
  String get featureOffQuickNote =>
      'Изключено: споделеният текст отива в: Импортиране';
  @override
  String get featureOffTemplates =>
      'Изключено: новите бележки и записи в дневника започват с началото си по '
      'подразбиране';
  @override
  String get featureOffCapture =>
      'Изключено: няма запазване на страници; връзките остават обикновени '
      'връзки';
  @override
  String get featureOffTodo =>
      'Изключено: todo.txt остава обикновен файл; няма напомняния';
  @override
  String get featureOffJournal =>
      'Изключено: записите остават обикновени бележки';
  @override
  String get featureOffCalendar =>
      'Изключено: calendar.txt остава обикновен файл; няма напомняния за '
      'събития';
  @override
  String get featureOffKind => 'Изключено: отварят се като обикновени бележки';
  @override
  String get featureOffTranscription =>
      'Изключено: няма действие за преписване; гласовите бележки продължават '
      'да се записват и възпроизвеждат';
  @override
  String get featureOffReaders =>
      'Изключено: отварят се в системното приложение';
  @override
  String get featureOffAnnotations =>
      'Изключено: няма отбелязвания и маркировки; вече направените бележки '
      'остават';
  @override
  String get featureOffOcr =>
      'Изключено: няма сканиране; вече прочетеният текст остава';
  @override
  String get featureOffHome => 'Изключено: няма екран и плочки „Начало“';
  @override
  String get featureOffWidgets =>
      'Изключено: приспособленията показват, че това е изключено';
  @override
  String get featuresIntroTitle => 'Изберете какво използва тази библиотека';
  @override
  String get featuresIntroBody =>
      'Niman вече ви позволява да изберете какво използва тази библиотека. '
      'Всичко е включено; изключете това, от което нямате нужда. Можете да го '
      'промените по-късно в: Настройки → Функции.';
  @override
  String get featuresIntroDone => 'Готово';
  @override
  String get featuresCreatedTitle => 'За какво е тази библиотека?';
  @override
  String get featuresCreatedBody =>
      'Изберете начало. То настройва само превключвателите по-долу; можете да '
      'смените всеки от тях, сега или по-късно в: Настройки → Функции.';
  @override
  String get featuresShowIntroTitle => 'Покажи този увод отново';
  @override
  String get featuresShowIntroBody =>
      'Картата, която обяснява този екран. Не променя нито един превключвател.';
  @override
  String get featuresShowIntroAction => 'Покажи';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? 'Отменено напомняне: 1' : 'Отменени напомняния: $count';
  @override
  String get navigationStart => 'Отваря се на';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden е скрито: приложението се отваря на $start.';

  @override
  String get newSlidesTitle => 'Нова презентация';

  @override
  String get newSlidesDefault => 'Моята презентация';

  @override
  String get showSlidesTooltip => 'Покажи слайдовете';

  @override
  String get slidesPresent => 'Представи';

  @override
  String get slidesPresenterView => 'Изглед на водещия';

  @override
  String get slidesMarkdownPreview => 'Преглед на Markdown';

  @override
  String get slidesExportPdf => 'Експортирай слайдовете като PDF';

  @override
  String get slidesSpeakerNotes => 'Бележки на водещия';

  @override
  String get slidesOverview => 'Общ преглед';

  @override
  String get slidesNotes => 'Бележки';

  @override
  String get slidesExit => 'Изход';

  @override
  String get slidesPrevious => 'Предишен';

  @override
  String get slidesNext => 'Следващ';

  @override
  String get slidesNow => 'Сега';

  @override
  String get slidesElapsed => 'Изминало';

  @override
  String get slidesSlideOnly => 'Само слайд';

  @override
  String get slidesPause => 'Пауза';

  @override
  String get slidesRestart => 'Започни отначало';

  @override
  String get slidesSwipeToExit => 'Плъзнете надолу за изход';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Нужна е отворена презентация';

  @override
  String get slidesTemplateSecond => 'Втори слайд';

  @override
  String get slidesTemplatePoint => 'Точка';

  @override
  String get slidesTemplateNote => 'какво да кажете тук — виждате само вие.';

  @override
  String get tabHome => 'Начало';

  @override
  String get homeTileActions => 'Действия';

  @override
  String get homeTileJournalToday => 'Дневник за днес';

  @override
  String get homeTileTasksDue => 'Задачи за срок';

  @override
  String get homeTileRecent => 'Наскоро променени';
  @override
  String get homeTileContinueReading => 'Продължи четенето';

  @override
  String get homeTilePinned => 'Закачени';

  @override
  String get homeTileJournalCalendar => 'Календар на дневника';

  @override
  String get homeTileTopTags => 'Основни етикети';

  @override
  String get homeTileRandomNote => 'Случайна бележка';

  @override
  String get homeTileSearch => 'Запазено търсене';

  @override
  String get homeJournalEmpty => 'Днес още нищо не е написано.';

  @override
  String get homeJournalWrite => 'Напиши днешния запис';

  @override
  String get homeTasksEmpty => 'Няма отворени задачи.';
  @override
  String get homeTileEventsToday => 'Днешни събития';
  @override
  String get homeEventsEmpty => 'Днес няма събития';

  @override
  String get homeNotesEmpty => 'Все още няма бележки.';
  @override
  String get homeReadingEmpty => 'Още няма започната книга, комикс или PDF.';

  @override
  String get homePinnedEmpty => 'Закачете бележка и тя ще се появи тук.';

  @override
  String get homeTagsEmpty => 'Все още няма етикети.';

  @override
  String get homeSearchEmpty => 'Няма съвпадения.';

  @override
  String get homeSearchNoQuery => 'Все още няма заявка.';

  @override
  String get homeRandomAnother => 'Друга';

  @override
  String get homeEdit => 'Редактиране на началото';

  @override
  String get homeEditDone => 'Готово';

  @override
  String get homeReset => 'Нулиране';

  @override
  String get homeResetTitle => 'Да се нулира ли началото?';

  @override
  String get homeResetBody =>
      'Всички плочки се връщат към началото по подразбиране.';

  @override
  String get homeUseLibraryTitle =>
      'Да се използва ли началото на библиотеката?';

  @override
  String get homeUseLibraryBody =>
      'Собственото начало на това устройство се изхвърля и тук отново се '
      'показва това на библиотеката.';

  @override
  String get homeUseLibraryConfirm => 'Изхвърляне';

  @override
  String get homeAddTiles => 'Добавяне на плочки';

  @override
  String get homeHiddenTiles => 'Скрити';

  @override
  String get homeTileOnHome => 'В началото';

  @override
  String get homeTileHide => 'Скриване';

  @override
  String get homeTileShow => 'Показване';

  @override
  String get homeTileMove => 'Преместване и размер';

  @override
  String get homeMoveLeft => 'Наляво';

  @override
  String get homeMoveRight => 'Надясно';

  @override
  String get homeMoveUp => 'Нагоре';

  @override
  String get homeMoveDown => 'Надолу';

  @override
  String get homeWider => 'По-широко';

  @override
  String get homeNarrower => 'По-тясно';

  @override
  String get homeTaller => 'По-високо';

  @override
  String get homeShorter => 'По-ниско';

  @override
  String get homeTileSettings => 'Настройки на плочката';

  @override
  String get homeSearchName => 'Име';

  @override
  String get homeSearchQuery => 'Заявка';

  @override
  String get homeSearchQueryHint => 'Думи или ключ = стойност';

  @override
  String get homeGridHint =>
      'Плъзнете плочка, за да я преместите, и ъгъла ѝ, за да промените '
      'размера.';

  @override
  String get homeColumnHint =>
      'Задръжте плочка, после я плъзнете, за да я преместите. Плъзнете '
      'ъгъла ѝ, за да промените размера.';

  @override
  String get homeActionAdd => 'Добавяне на действие';

  @override
  String get homeActionAsk => 'Питане';

  @override
  String get homeActionAskHint => 'Пита се при натискане на бутона';

  @override
  String get homeActionCaptureFolder => 'Папката за запазени страници';

  @override
  String get homeActionDefaultFolder => 'Където отиват новите бележки';

  @override
  String get homeActionContext => 'Контекст';

  @override
  String get homeActionEdit => 'Редактиране на действието';

  @override
  String get homeActionFieldAdd => 'Добавяне на поле';

  @override
  String get homeActionFieldKey => 'Ключ на frontmatter';

  @override
  String get homeActionFields => 'Полета';

  @override
  String get homeActionFixed => 'Фиксирано';

  @override
  String get homeActionFixedHint => 'Текст или {{date}}';

  @override
  String get homeActionFolder => 'Папка';

  @override
  String get homeActionIcon => 'Икона';

  @override
  String get homeActionKind => 'Прави';

  @override
  String get homeActionKindOpenNote => 'Отваряне на бележка';

  @override
  String get homeActionLabel => 'Етикет';

  @override
  String get homeActionNoNote => 'Не е избрана бележка';

  @override
  String get homeActionNote => 'Бележка';

  @override
  String get homeActionNoTemplate => 'Няма: празна бележка';

  @override
  String get homeActionNoteName => 'Име';

  @override
  String get homeActionOpenAfter => 'Отваряне след създаване';

  @override
  String get homeActionProject => 'Проект';

  @override
  String get homeActionTemplate => 'Шаблон';

  @override
  String homeActionMissing(String path) => '$path вече не е в библиотеката';

  @override
  String get flashcardsName => 'Карти за учене';
  @override
  String get newFlashcardsTitle => 'Нови карти';
  @override
  String get newFlashcardsDefault => 'Моите карти';
  @override
  String get showFlashcardsTooltip => 'Показване на картите';
  @override
  String get flashcardsNoCategory => 'Без категория';
  @override
  String flashcardsDueCount(int count) => '$count за преговор';
  @override
  String flashcardsNewCount(int count) => '$count нови';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 карта' : '$count карти';
  @override
  String flashcardsStudyCount(int count) => 'Учене: $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Учене: 1 карта' : 'Учене: $count карти';
  @override
  String get flashcardsStudyDeck => 'Учене на това тесте';
  @override
  String get flashcardsAddCard => 'Добавяне на карта';
  @override
  String get flashcardsQuestion => 'Въпрос';
  @override
  String get flashcardsAnswer => 'Отговор';
  @override
  String get flashcardsNextColumn => 'Следваща';
  @override
  String get flashcardsDue => 'За преговор';
  @override
  String get flashcardsNew => 'Нова';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'след 1 ден' : 'след $count дни';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'след 1 месец' : 'след $count месеца';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'след 1 година' : 'след $count години';
  @override
  String get flashcardsRepeated => 'Повторена';
  @override
  String get flashcardsRepeatedTip =>
      'Този въпрос се среща в тестето повече от веднъж';
  @override
  String get flashcardsEmpty => 'Още няма карти';
  @override
  String get flashcardsEditCard => 'Редактиране на карта';
  @override
  String get highlightCardsAction => 'Създай карта';
  @override
  String get highlightCardsCommand =>
      'Създай карти от маркираното в тази книга…';
  @override
  String get highlightCardsTitle => 'Карти от маркираното';
  @override
  String get highlightCardsCategory => 'Категория на тестето';
  @override
  String get highlightCardsExisting => 'Съществуващо тесте…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Създадени карти: $made · вече налични: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Тази бележка не е тесте с карти';
  @override
  String get highlightCardsNone => 'Няма маркирани пасажи за карти';
  @override
  String get flashcardsSuspend => 'Спри картата';
  @override
  String get flashcardsResume => 'Възобнови картата';
  @override
  String get flashcardsBury => 'Отложи до утре';
  @override
  String get flashcardsSuspended => 'Спряна';
  @override
  String get flashcardsBuried => 'Отложена';
  @override
  String get flashcardsLeech => 'Трудна';
  @override
  String get flashcardsSentence => 'Изречение';
  @override
  String get flashcardsEditNote =>
      'Напредъкът се запазва, докато въпросът не се промени. Niman '
      'пренаписва тази карта в бележката.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 ред от таблица' : '$count реда от таблица';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ред „::“' : '$count реда „::“';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 пропуск' : '$count пропуска';
  @override
  String get flashcardsEditMarkdown => 'Редактиране като Markdown';
  @override
  String get flashcardsColumnsTitle => 'Колони за въпрос и отговор';
  @override
  String get flashcardsQuestionColumn => 'Колона за въпрос';
  @override
  String get flashcardsAnswerColumn => 'Колона за отговор';
  @override
  String get flashcardsColumnsNone =>
      'Нито една таблица в тази бележка няма повече от две колони.';
  @override
  String get flashcardsResetAction => 'Нулиране на преговора на това тесте';
  @override
  String get flashcardsResetTitle => 'Да се нулира ли преговорът?';
  @override
  String get flashcardsResetBody =>
      'Всяка карта в тестето отново става нова. Бележката не се '
      'променя.';
  @override
  String get flashcardsResetConfirm => 'Нулиране';
  @override
  String get commandNeedFlashcardNote => 'Изисква отворена бележка с карти';

  @override
  String get flashcardsCardsLabel => 'Карти';
  @override
  String get flashcardsShowAnswer => 'Покажи отговора';
  @override
  String get flashcardsGradeAgain => 'Отново';
  @override
  String get flashcardsGradeHard => 'Трудно';
  @override
  String get flashcardsGradeGood => 'Добре';
  @override
  String get flashcardsGradeEasy => 'Лесно';
  @override
  String get flashcardsToday => 'днес';
  @override
  String get flashcardsTomorrow => 'утре';
  @override
  String flashcardsReviewTitle(String deck) => 'Учене · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Отново: $count';
  @override
  String get flashcardsDoneToday => 'Готово за днес';
  @override
  String flashcardsReviewedCount(int count) => 'Преговорени: $count';
  @override
  String flashcardsMinutes(int count) => '$count мин';
  @override
  String flashcardsNextOn(String when) => 'Следващи: $when';
  @override
  String get flashcardsNothingScheduled => 'Няма планирани карти';
  @override
  String get flashcardsNextDeck => 'Следващо тесте';
  @override
  String get flashcardsBackToDeck => 'Обратно към тестето';
  @override
  String get flashcardsEndReview => 'Край на преговора';
  @override
  String get tabStudy => 'Учене';
  @override
  String get studyEmpty => 'Още няма тестета';
  @override
  String get studyEmptyHint => 'Бележка с type: flashcard е тесте с карти.';
  @override
  String get studyStatsTitle => 'Статистика';
  @override
  String get studyStatsForecast => 'За преговор през следващите 14 дни';
  @override
  String get studyStatsReviewed =>
      'Карти, последно преговорени през последните 14 дни';
  @override
  String studyStatsRetention(int percent) => 'Запомнени: $percent%';
  @override
  String studyStatsStreak(int days) => 'Серия в дни: $days';
  @override
  String get studyStatsToday => 'Днес';
  @override
  String get statisticsWeek => 'Седмица';
  @override
  String get statisticsMonth => 'Месец';
  @override
  String get statisticsYear => 'Година';
  @override
  String get statisticsTasks => 'Изпълнени задачи';
  @override
  String get statisticsJournal => 'Дни в дневника';
  @override
  String get statisticsBooks => 'Прочетени книги';
  @override
  String get statisticsReading => 'Време за четене';
  @override
  String get statisticsStudy => 'Време за учене';
  @override
  String get statisticsCards => 'Преговорени карти';
  @override
  String get statisticsWords => 'Написани думи';
  @override
  String get statisticsNotes => 'Създадени бележки';
  @override
  String statisticsSince(String date) => 'от $date';
  @override
  String statisticsHours(int hours) => '$hours ч';
  @override
  String get statisticsFromFiles =>
      'Задачите, дните в дневника и прочетените книги се броят от '
      'вашите файлове, докъдето стигат те.';
  @override
  String get statisticsFromRecord =>
      'Останалите числа се броят от деня, в който записването е '
      'включено.';
  @override
  String get statisticsNothing => 'Нищо на този ден';
  @override
  String statisticsActiveDays(int days) => 'Активни дни: $days';
  @override
  String get statisticsLess => 'По-малко';
  @override
  String get statisticsMore => 'Повече';
  @override
  String get statisticsRecorded => 'Какво се записва';
  @override
  String get statisticsAskTitle =>
      'Да се записва ли дейността ви в тази библиотека?';
  @override
  String get statisticsAskBody =>
      'Niman вече брои задачите, дните в дневника и прочетените книги '
      'от вашите файлове. Това може да брои само отсега нататък:';
  @override
  String get statisticsReadingHint =>
      'Минути на ден, в книги, PDF файлове и комикси';
  @override
  String get statisticsStudyHint => 'Минути и карти на ден';
  @override
  String get statisticsWordsHint =>
      'Написани думи и създадени бележки на ден, във всички бележки';
  @override
  String get statisticsAskPrivacy =>
      'Пазят се само дневни сборове, в папката на библиотеката: без '
      'заглавия и без текст. Те се синхронизират с библиотеката. В '
      'споделена библиотека са на всички заедно, без имена.';
  @override
  String get statisticsRecord => 'Записване';
  @override
  String get statisticsPrevious => 'Предишен период';
  @override
  String get statisticsNext => 'Следващ период';
  @override
  String get homeTileActivity => 'Активност';
  @override
  String get statisticsThisWeek => 'Тази седмица';
  @override
  String get studyStatsRecorded => 'Карти, преговорени през последните 14 дни';
  @override
  String get statisticsGoals => 'Цели';
  @override
  String get statisticsGoalsHint =>
      'Показват се на страницата „Статистика“ и в плочката „Активност“. Без '
      'известия';
  @override
  String get statisticsGoalBooks => 'Книги за година';
  @override
  String get statisticsGoalMinutes => 'Минути четене на ден';
  @override
  String statisticsBooksIn(String year) => 'Книги през $year';
  @override
  String get statisticsReadToday => 'Четене днес';
  @override
  String statisticsOf(String done, String goal) => '$done от $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Изисква записване на времето за четене';
  @override
  String get featureAboutStatistics =>
      'Изпълнени задачи, дни в дневника, прочетени книги, както и '
      'времето и думите, които позволите да се броят';
  @override
  String get featureOffStatistics =>
      'Изключено: няма страница и нищо не се записва. Записаното остава';
  @override
  String get settingsWordsStatistics =>
      'активност, проследяване, време за четене, думи, поверителност';
  @override
  String get settingsNewCardsPerDay => 'Нови карти на ден';
  @override
  String get settingsNewCardsPerDayHint => 'За тесте. 0 не показва нови карти.';
  @override
  String get settingsSuspendLeeches => 'Спиране на трудните карти';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Карта, която сте забравили $lapses пъти, вече не се показва.';
  @override
  String get settingsStudyStartOver => 'Започване отначало';
  @override
  String get settingsResetAllReviews => 'Нулиране на всички прегледи';
  @override
  String get resetAllReviewsTitle => 'Нулиране на всички прегледи?';
  @override
  String get resetAllReviewsBody =>
      'Всяка карта от всяко тесте отново става нова. Бележките не се променят.';
  @override
  String get makeFlashcardsTitle => 'Създай карти за учене';
  @override
  String get makeFlashcardsDeck => 'Тесте';
  @override
  String get makeFlashcardsDeckHint =>
      'Категории, разделени с /. Празно: Без категория.';
  @override
  String get makeFlashcardsWrites => 'Записва се във frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Създай карти: $count';
  @override
  String get makeFlashcardsNone =>
      'Тази бележка няма таблица, ред :: или открояване, от които да станат '
      'карти.';
  @override
  String get commandNeedPlainNote => 'Изисква отворена бележка без тип';
  @override
  String get commandNeedEditorOpen => 'Изисква бележка, отворена в редактора';
  @override
  String get studyNothingToday => 'Днес няма нищо за учене';
  @override
  String get featureNameKanban => 'Канбан дъски';
  @override
  String get newKanbanHere => 'Нова канбан дъска тук';
  @override
  String get newKanbanTitle => 'Нова канбан дъска';
  @override
  String get newKanbanDefault => 'Моята дъска';
  @override
  String get featureNameWhiteboards => 'Дъски';
  @override
  String get featureAboutWhiteboards =>
      'Свободна повърхност от карти и стрелки';
  @override
  String get featureNameProjects => 'Проекти';
  @override
  String get featureAboutProjects =>
      'Романи и друга работа със собствени видове бележки';
  @override
  String get novelType => 'Роман';
  @override
  String get novelManuscript => 'Ръкопис';
  @override
  String get novelScenes => 'Сцени';
  @override
  String get novelCharacters => 'Герои';
  @override
  String get novelWorld => 'Свят';
  @override
  String get novelScene => 'Сцена';
  @override
  String get novelCharacter => 'Герой';
  @override
  String get novelPlace => 'Място';
  @override
  String get novelEvent => 'Събитие';
  @override
  String get newProjectTitle => 'Нов проект';
  @override
  String get projectMakeFolder => 'Превръщане на тази папка в проект';
  @override
  String get projectFolderTaken => 'Тук вече има нещо с това име';
  @override
  String get projectTypeEmpty => 'Празен';
  @override
  String get projectTypeEmptyAbout => 'Бележка на проекта и нищо друго';
  @override
  String get projectTypeNovelAbout => 'Сцени, герои, места, събития и ръкопис';
  @override
  String get courseType => 'Курс';
  @override
  String get projectTypeCourseAbout => 'Уроци, задания, теми и материали';
  @override
  String get researchType => 'Изследване';
  @override
  String get projectTypeResearchAbout =>
      'Въпроси, източници, експерименти и чернови';
  @override
  String get thesisType => 'Дипломна работа';
  @override
  String get projectTypeThesisAbout =>
      'Въпроси, източници, експерименти и ръкопис';
  @override
  String get softwareType => 'Софтуер';
  @override
  String get projectTypeSoftwareAbout => 'Решения, версии, работа и проблеми';
  @override
  String get softwareBody => 'Какво прави програмата, и за кого.';
  @override
  String get softwareDecision => 'Решение';
  @override
  String get softwareDecisions => 'Решения';
  @override
  String get softwareVersions => 'Версии';
  @override
  String get softwareWork => 'Задача';
  @override
  String get softwareWorks => 'Работа';
  @override
  String get softwareProblem => 'Проблем';
  @override
  String get softwareProblems => 'Проблеми';
  @override
  String get softwareTaken => 'Взето на';
  @override
  String get softwareWhy => 'Защо';
  @override
  String get softwareProposed => 'Предложено';
  @override
  String get softwareInForce => 'В сила';
  @override
  String get softwareSuperseded => 'Отпаднало';
  @override
  String get softwareReplaces => 'Заменя';
  @override
  String get softwareReleaseDay => 'Ден на излизане';
  @override
  String get softwarePlanned => 'Планирана';
  @override
  String get softwareReleased => 'Излязла';
  @override
  String get softwareSeverity => 'Тежест';
  @override
  String get softwareSevere => 'Тежък';
  @override
  String get softwareMedium => 'Среден';
  @override
  String get softwareMinor => 'Лек';
  @override
  String get softwareOpen => 'Отворен';
  @override
  String get softwareSolved => 'Решен';
  @override
  String get softwareRejected => 'Отхвърлени варианти';
  @override
  String get softwareNews => 'Новости';
  @override
  String get softwareRepeat => 'Как да се повтори';
  @override
  String get softwareCause => 'Причина';
  @override
  String get softwareOpenProblems => 'Отворени проблеми';
  @override
  String get softwareDecided => 'Решения в сила';
  @override
  String get softwareUnexplained => 'Решения без причина';
  @override
  String get researchBody => 'Какво искаш да разбереш, и защо.';
  @override
  String get researchQuestions => 'Въпроси';
  @override
  String get researchSource => 'Източник';
  @override
  String get researchSources => 'Източници';
  @override
  String get researchExperiment => 'Експеримент';
  @override
  String get researchExperiments => 'Експерименти';
  @override
  String get researchDraft => 'Чернова';
  @override
  String get researchDrafts => 'Чернови';
  @override
  String get researchOpen => 'Отворен';
  @override
  String get researchPartly => 'Отчасти';
  @override
  String get researchSettled => 'Решен';
  @override
  String get researchAnswer => 'Отговор досега';
  @override
  String get researchAgainst => 'Противоречи';
  @override
  String get researchToRead => 'За четене';
  @override
  String get researchRead => 'Прочетен';
  @override
  String get researchStart => 'Начало';
  @override
  String get researchEnd => 'Край';
  @override
  String get researchToPrepare => 'За подготовка';
  @override
  String get researchConcluded => 'Приключен';
  @override
  String get researchResult => 'Резултат';
  @override
  String get researchCited => 'Цитирани източници';
  @override
  String get researchToWrite => 'За писане';
  @override
  String get researchWriting => 'Пише се';
  @override
  String get researchRevising => 'В редакция';
  @override
  String get researchFinished => 'Завършена';
  @override
  String get researchMethod => 'Метод';
  @override
  String get researchObservations => 'Наблюдения';
  @override
  String get researchUnderWay => 'Текущи експерименти';
  @override
  String get researchOpposing => 'Противоречащи източници';
  @override
  String get researchUnasked => 'Експерименти без въпрос';
  @override
  String get courseBody => 'За какво е курсът.';
  @override
  String get courseProgress => 'Напредък';
  @override
  String get courseNext => 'Следващи задания';
  @override
  String get courseReview => 'За преговор';
  @override
  String get courseLesson => 'Урок';
  @override
  String get courseLessons => 'Уроци';
  @override
  String get courseAssignment => 'Задание';
  @override
  String get courseAssignments => 'Задания';
  @override
  String get courseTopic => 'Тема';
  @override
  String get courseTopics => 'Теми';
  @override
  String get courseMaterial => 'Материал';
  @override
  String get courseMaterials => 'Материали';
  @override
  String get courseDue => 'Срок';
  @override
  String get courseToAttend => 'Предстои';
  @override
  String get courseAttended => 'Посетен';
  @override
  String get courseReviewed => 'Преговорен';
  @override
  String get courseDoing => 'В процес';
  @override
  String get courseHandedIn => 'Предадено';
  @override
  String get courseGrade => 'Оценка';
  @override
  String get courseUnderstood => 'Разбрано';
  @override
  String get courseNo => 'Не';
  @override
  String get coursePartly => 'Отчасти';
  @override
  String get courseYes => 'Да';
  @override
  String get courseNeeds => 'Първо изисква';
  @override
  String get projectTypeOwnAbout => 'От вашите шаблони';
  @override
  String get projectWillCreate => 'Ще бъдат създадени';
  @override
  String projectWordsOf(int words, int goal) => '$words от $goal думи';
  @override
  String get projectsEmpty => 'Все още няма проекти';
  @override
  String get projectsEmptyHint =>
      'Проектът държи заедно бележките на една работа: роман с неговите '
      'сцени, герои и места';
  @override
  String get projectsFolderTitle => 'Папка за проекти';
  @override
  String get projectsFolderSubtitle => 'Новите проекти';
  @override
  String sheetNoTemplate(String kind) =>
      'Видът на проекта няма шаблон за „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Полетата на този вид бележка не могат да се прочетат от шаблона ѝ';
  @override
  String get sheetOpenTemplate => 'Отваряне на шаблона';
  @override
  String get manuscriptColumns => 'Колони';
  @override
  String get manuscriptList => 'Списък';
  @override
  String get manuscriptOrder => 'Подреждане по';
  @override
  String get manuscriptGroup => 'Групиране по';
  @override
  String get manuscriptNoGroup => 'Без групи';
  @override
  String get manuscriptChapter => 'Глава';
  @override
  String get manuscriptWords => 'Думи';
  @override
  String get manuscriptAddChapter => 'Добавяне на глава';
  @override
  String get manuscriptChapterHint => 'Заглавие на главата';
  @override
  String get manuscriptDeleteChapter => 'Изтриване на главата';
  @override
  String get manuscriptTakeOut => 'Изваждане от книгата';
  @override
  String get manuscriptNotPlaced => 'Неподредени';
  @override
  String get manuscriptNotPlacedAbout =>
      'Бележки от проекта, които никоя глава не назовава';
  @override
  String get showManuscriptTooltip => 'Покажи ръкописа';
  @override
  String get whiteboardFromProject => 'От проекта';
  @override
  String get whiteboardOnlyAbsent => 'Само това, което го няма тук';
  @override
  String get whiteboardTurnInto => 'Превърни в';
  @override
  String get whiteboardPlainNote => 'Обикновена бележка';
  @override
  String get whiteboardLayOutScenes => 'Подреждане по глави';
  @override
  String get overviewLast => 'Продължете оттук';
  @override
  String get overviewChecks => 'За оправяне';
  @override
  String get overviewCustomise => 'Персонализиране';
  @override
  String get overviewAddPanel => 'Добавяне на панел';
  @override
  String get overviewFromNotes => 'От бележките на проекта';
  @override
  String get overviewFromScratch => 'От нулата';
  @override
  String get overviewOwnView => 'Ваш изглед';
  @override
  String get overviewOwnText => 'Текст';
  @override
  String get overviewPresent => 'Вече е там';
  @override
  String get overviewStandard => 'Обратно към стандартния';
  @override
  String get overviewHalf => 'Половин ширина';
  @override
  String get overviewFull => 'Цялата ширина';
  @override
  String get viewEdit => 'Редактиране на изгледа';
  @override
  String get viewInsert => 'Изглед на бележките';
  @override
  String get viewHow => 'Как да се показват';
  @override
  String get viewParts => 'Готови части';
  @override
  String get viewCounts => 'Броения';
  @override
  String get viewHintTable => 'Ред за всяка бележка, колона за всяко свойство';
  @override
  String get viewHintCards => 'Карта за всяка бележка, с картината ѝ, ако има';
  @override
  String get viewHintColumns =>
      'Дъска: карта, преместена в друга колона, променя бележката си';
  @override
  String get viewHintCounts => 'Колко бележки имат всяка стойност';
  @override
  String get viewHintProgress => 'Написаните думи спрямо целта';
  @override
  String get viewHintProjects => 'Проектите, които са част от него';
  @override
  String get viewHintChapters => 'Главите с думите им';
  @override
  String get viewHintTimeline => 'Какво се случва, в реда, в който се случва';
  @override
  String get viewHintChecks => 'Какво остава за оправяне';
  @override
  String get viewWhich => 'Кои бележки';
  @override
  String get viewWhichHint =>
      'Един вид или повече; без избор — бележки от всеки вид';
  @override
  String get viewAddCondition => 'Добавяне на условие';
  @override
  String get viewIs => 'е';
  @override
  String get viewIsNot => 'не е';
  @override
  String get viewHas => 'има го';
  @override
  String get viewLacks => 'липсва';
  @override
  String get viewRest => 'Други думи за търсене';
  @override
  String get viewRestHint =>
      'Както в полето за търсене: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Къде да се търси';
  @override
  String get viewHere => 'Този проект';
  @override
  String get viewEverywhere => 'Цялата библиотека';
  @override
  String get viewSees => 'Какво да се показва от всяка бележка';
  @override
  String get viewSeesHint => 'В този ред; плъзнете, за да преместите';
  @override
  String get viewOrder => 'Групиране и подреждане';
  @override
  String get viewNoGroup => 'Без групи';
  @override
  String get viewNoSort => 'Както ги намира търсенето';
  @override
  String get viewMost => 'Най-много';
  @override
  String get viewGroupHint =>
      'Едно заглавие, колона или броене за всяка стойност';
  @override
  String get viewShowText => 'Показване на текста в бележката';
  @override
  String get viewFix => 'Поправяне с редактора';
  @override
  String get formatPanelNoView => 'Извън библиотека няма бележки за показване';
  @override
  String get viewNoProject => 'Тази бележка не е в никой проект.';
  @override
  String get projectTypesTitle => 'Видове проекти';
  @override
  String get projectTypesAbout =>
      'Вече написаните бележки не се пренаписват: свойство, махнато тук, '
      'остава в тях.';
  @override
  String get projectOverview => 'Преглед';
  @override
  String get typeOverviewAbout =>
      'Всеки нов проект от този тип започва с тези панели. Съществуващите '
      'проекти остават каквито са.';
  @override
  String get typeOverviewNotesOf => 'С бележките на';
  @override
  String get kindNewAbout =>
      'Видът бележка има свои свойства, както сцената има състояние. Добавяте '
      'ги после.';
  @override
  String get kindOne => 'Една се нарича';
  @override
  String get kindOneHint => 'Името на бутона, който я създава.';
  @override
  String get kindMany => 'Много се наричат';
  @override
  String get kindManyHint => 'Името на папката и на панела им.';
  @override
  String get kindInOverview => 'Показване в прегледа';
  @override
  String get kindInOverviewHint => 'Панел в новите проекти от този тип.';
  @override
  String get kindInProjects => 'И в проектите, които вече имате';
  @override
  String get kindInProjectsHint => 'Панелът отива в края на техния преглед.';
  @override
  String get fieldNameHint => 'Това, което четете в картона на бележката.';
  @override
  String get fieldTextHint => 'Няколко думи, както ги пишете.';
  @override
  String get fieldNumberHint => 'Число за сравняване и подреждане.';
  @override
  String get fieldDateHint => 'Ден от календара.';
  @override
  String get fieldStoryDateHint => 'Ден от историята, в нейния календар.';
  @override
  String get fieldBooleanHint => 'Да или не, с поле за отметка.';
  @override
  String get fieldPictureHint =>
      'Изображение от библиотеката, показано в картона.';
  @override
  String get fieldFileHint =>
      'Файл от библиотеката, който се отваря от картона.';
  @override
  String get fieldChoiceHint =>
      'За състояние, роля, приоритет: винаги едни и същи стойности, които се '
      'броят и подреждат в колони.';
  @override
  String get fieldLinkHint => 'Друга бележка, на едно докосване.';
  @override
  String get fieldLinksHint => 'Няколко бележки, всяка на едно докосване.';
  @override
  String get fieldChoicesHint => 'Колоните и броенето следват този ред.';
  @override
  String get fieldChoiceAdd => 'Добавяне на стойност';
  @override
  String get fieldListHint => 'До заглавието, в списъка с бележките.';
  @override
  String get fieldTimelineHint => 'На картата на своя ден: нужна е дата.';
  @override
  String get fieldWhiteboardHint =>
      'Под заглавието, когато бележката е на дъска.';
  @override
  String get fieldSheetHint => 'В картона на бележката се вижда винаги.';
  @override
  String get fieldExample => 'Как изглежда в бележката';
  @override
  String get fieldWritten => 'Как е записано в бележката';
  @override
  String get typeIntro => 'Какво е тип проект?';
  @override
  String get typeIntroOverview => 'Панелите, с които се отваря нов проект.';
  @override
  String get typeIntroKinds => 'Видове бележки';
  @override
  String get typeIntroKindsHint => 'Сцени, герои, места: които ви трябват.';
  @override
  String get typeIntroFieldsHint => 'Какво записвате за всяка и къде се вижда.';
  @override
  String get guideOpen => 'Отваряне на ръководството';
  @override
  String get projectKindAdd => 'Добавяне на вид бележка';
  @override
  String get projectTypeNews => 'Ново в типа на приложението';
  @override
  String get projectTypeNewsAbout =>
      'Този тип е копие. Отметнатото се добавя към него и нищо друго не се '
      'променя.';
  @override
  String get fieldStoryDate => 'дата в историята';
  @override
  String get fieldPicture => 'изображение';
  @override
  String get fieldFile => 'файл';
  @override
  String get fileFromDevice => 'От това устройство…';
  @override
  String get fieldChoice => 'избор';
  @override
  String get fieldLink => 'връзка към бележка';
  @override
  String get fieldLinks => 'връзки към бележки';
  @override
  String get fieldChoices => 'Стойности, по една на ред';
  @override
  String get fieldLinkAny => 'Която и да е бележка';
  @override
  String get fieldShownIn => 'Показва се и в';
  @override
  String get fieldRenameNotes => 'Да се преименува ли и в бележките?';
  @override
  String get projectPartOf => 'Част от';
  @override
  String get overviewMisplaced =>
      'Част от себе си или от проект, който го няма';
  @override
  String get overviewLoose => 'Бележки извън главите';
  @override
  String get overviewAlone => 'Герои без сцена';
  @override
  String get manuscriptSceneTitles => 'Заглавия на бележките';
  @override
  String get manuscriptGone => 'Бележки, които вече ги няма';
  @override
  String get storyRealCalendar => 'Истински календар';
  @override
  String get storyNewCalendar => 'Нов календар';
  @override
  String get storyMainCalendar => 'Основен календар';
  @override
  String get storyMakeMain => 'Направи го основен календар';
  @override
  String get storyOtherCalendar =>
      'Начин да се чете и въвежда дата: бележките пазят датата по основния '
      'календар.';
  @override
  String get storyMonths => 'Месеци';
  @override
  String get storyAddMonth => 'Добавяне на месец';
  @override
  String get storyMonthBroken => 'Липсва броят на дните';
  @override
  String get storyDays => 'Дни';
  @override
  String get storyLeapDays => 'Високосни дни';
  @override
  String get storyLeapEvery => 'На колко години';
  @override
  String get storyWeek => 'Дни от седмицата';
  @override
  String get storyEra => 'След годината';
  @override
  String get storyEraBefore => 'Преди първата година';
  @override
  String get storyFirstDay => 'Първият му ден е на';
  @override
  String get storySharedDay => 'Посочване на общ ден';
  @override
  String get storySameDays => 'Същите дни в двата';
  @override
  String get storyTime => 'Час';
  @override
  String get storyOutside => 'Дати, които календарът няма';
  @override
  String get storyDatesMoved => 'Тези дати биха означавали друг ден';
  @override
  String get storyDatesLeave => 'Остави датите';
  @override
  String get storyDatesMove => 'Премести датите';
  @override
  String get timelineTitle => 'Времева линия';
  @override
  String get timelineChronology => 'Хронология';
  @override
  String get timelinePlot => 'Сюжет';
  @override
  String get timelineCompact => 'Сбито';
  @override
  String get timelineToScale => 'В мащаб';
  @override
  String get timelineOutOfOrder => 'Разказана извън реда';
  @override
  String get timelineNoDate => 'Без дата';
  @override
  String get timelineAbout =>
      'Дайте дата на бележка и ще е тук, в реда, в който нещата се случват.';
  @override
  String get timelineChanged =>
      'Не е направено: бележката е променена. Опитайте отново.';
  @override
  String get timelineBoth => 'Хронология и сюжет';
  @override
  String get timelinePresent => 'Присъства';
  @override
  String get timelineTwice => 'В две сцени едновременно';
  @override
  String get timelineSetTime => 'Задаване на час';
  @override
  String get timelineRows => 'Редове…';
  @override
  String get timelineAllRows => 'Всички';
  @override
  String get novelUntil => 'До';
  @override
  String get novelWhen => 'Кога';
  @override
  String get novelPov => 'Гледна точка';
  @override
  String get novelStatus => 'Състояние';
  @override
  String get novelPortrait => 'Портрет';
  @override
  String get novelRole => 'Роля';
  @override
  String get novelAge => 'Възраст';
  @override
  String get novelBorn => 'Раждане';
  @override
  String get novelHome => 'Живее в';
  @override
  String get novelWants => 'Иска';
  @override
  String get novelFears => 'Страхува се от';
  @override
  String get novelTies => 'Връзки';
  @override
  String get novelPicture => 'Изображение';
  @override
  String get novelIdea => 'Идея';
  @override
  String get novelDraft => 'Чернова';
  @override
  String get novelRevision => 'Редакция';
  @override
  String get novelDone => 'Готова';
  @override
  String get novelProtagonist => 'Протагонист';
  @override
  String get novelAlly => 'Съюзник';
  @override
  String get novelAntagonist => 'Антагонист';
  @override
  String get novelSpeaks => 'Как говори';
  @override
  String get novelChanges => 'Какво се променя';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” има нужда от настройки под себе си, например label: Име';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'непознат вид поле „$name”; видовете са: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'непозната настройка „$name”; полето има: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: изисква списък, например [a, b]';
  @override
  String get newWhiteboardHere => 'Нова дъска тук';
  @override
  String get newWhiteboardTitle => 'Нова дъска';
  @override
  String get newWhiteboardDefault => 'Моята дъска';
  @override
  String get whiteboardChangedSize => 'Променен размер';
  @override
  String get whiteboardChangedText => 'Променен текст';
  @override
  String get whiteboardChangedColor => 'Променен цвят';
  @override
  String get whiteboardChangedName => 'Преименувано';
  @override
  String get whiteboardChangedFile => 'Друг файл';
  @override
  String get whiteboardChangedPart => 'Друга част от файла';
  @override
  String get whiteboardChangedAddress => 'Друг адрес';
  @override
  String get whiteboardChangedBackground => 'Променен фон';
  @override
  String get whiteboardChangedKind => 'Друг вид карта';
  @override
  String get whiteboardChangedOther => 'Променени други данни';
  @override
  String get whiteboardChangedLabel => 'Променен надпис';
  @override
  String get whiteboardChangedCards => 'Между други карти';
  @override
  String get whiteboardChangedEnds => 'Променени страни или краища';
  @override
  String get whiteboardEmpty => 'Тази дъска е празна.';
  @override
  String get whiteboardUnreadable => 'Тази дъска не можа да бъде прочетена.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: един текст е променен на две места. Запазени са и двата, един '
      'до друг.';
  @override
  String get whiteboardChangedOnDisk =>
      'Друга програма промени тази дъска. Онази версия е запазена в историята.';
  @override
  String get whiteboardSaveFailed =>
      'Дъската не можа да бъде запазена. Niman ще опита отново.';
  @override
  String get whiteboardGone =>
      'Тази дъска вече не е на диска. Съдържанието ѝ остава тук.';
  @override
  String get whiteboardSaveAgain => 'Запази отново';
  @override
  String get whiteboardAddText => 'Добави текстова карта';
  @override
  String get whiteboardFit => 'Побери в екрана';
  @override
  String get whiteboardCards => 'Карти';
  @override
  String get whiteboardArrows => 'Стрелки';
  @override
  String get whiteboardTurnUndoNotice =>
      'Картата отново е текст; бележката остава в библиотеката.';
  @override
  String get whiteboardIdTwice =>
      'Не е променено: друга карта или стрелка във файла има същия id.';
  @override
  String get whiteboardOutsideGroups => 'Извън групите';
  @override
  String get whiteboardNoteMissing => 'Бележката не е намерена';
  @override
  String get whiteboardLookFor => 'Потърси я';
  @override
  String whiteboardInGroup(String group) => 'В група: $group';
  @override
  String whiteboardArrowTo(String names) => 'Стрелка към: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Стрелка от: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Стрелка в двете посоки: $names';
  @override
  String whiteboardArrowLine(String names) => 'Линия към: $names';
  @override
  String get whiteboardConnectCard => 'Свържи с друга карта';
  @override
  String get whiteboardMoveToGroup => 'Премести в друга група';
  @override
  String get whiteboardAddToGroup => 'Добави карта тук';
  @override
  String get whiteboardAddHere => 'Добави в средата на екрана';
  @override
  String get whiteboardAddLibraryNote => 'Бележка или файл от библиотеката';
  @override
  String get whiteboardAddSystemFile => 'Изображение или файл';
  @override
  String get whiteboardAddFromLibrary => 'Добави бележка или файл';
  @override
  String get whiteboardFindFile => 'Търсене на бележки и файлове';
  @override
  String get whiteboardAlreadyHere => 'Вече е на тази дъска';
  @override
  String get whiteboardEditText => 'Редактирай текста';
  @override
  String get whiteboardFileMissing => 'Файлът не е намерен';
  @override
  String get whiteboardKindText => 'Текст';
  @override
  String get whiteboardKindNote => 'Бележка';
  @override
  String get whiteboardKindPicture => 'Изображение';
  @override
  String get whiteboardKindBook => 'Книга';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Комикс';
  @override
  String get whiteboardKindAudio => 'Аудио';
  @override
  String get whiteboardKindVideo => 'Видео';
  @override
  String get whiteboardKindWhiteboard => 'Дъска';
  @override
  String get whiteboardKindFile => 'Файл';
  @override
  String get whiteboardKindPage => 'Уеб страница';
  @override
  String get whiteboardKindGroup => 'Група';
  @override
  String get whiteboardKindOther => 'Карта';
  @override
  String get whiteboardEmptyText => 'Празен текст';
  @override
  String get whiteboardUnnamedGroup => 'Група без име';
  @override
  String get whiteboardOpenAddressTitle => 'Отваряне с друго приложение?';
  @override
  String get whiteboardOpenAddressBody =>
      'Този адрес не е уеб страница. Ще го отвори друго приложение:';
  @override
  String get whiteboardConnectPrompt => 'Докоснете картата, към която води';
  @override
  String get whiteboardAddCard => 'Добави';
  @override
  String get whiteboardGroupName => 'Име на групата';
  @override
  String get whiteboardArrowLabel => 'Надпис на стрелката';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Стрелка от „$from“ към „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Връх в началото';
  @override
  String get whiteboardArrowHeadEnd => 'Връх в края';
  @override
  String get whiteboardConnect => 'Свържи';
  @override
  String whiteboardConnectFrom(String name) => 'От „$name“';
  @override
  String get whiteboardBringToFront => 'Премести най-отпред';
  @override
  String get whiteboardSendToBack => 'Премести най-отзад';
  @override
  String get whiteboardTurnIntoNote => 'Превърни в бележка';
  @override
  String get whiteboardCopyCards => 'Копирай картите';
  @override
  String get whiteboardPaste => 'Постави';
  @override
  String get whiteboardColorCyan => 'Циан';
  @override
  String get whiteboardChooseText => 'Избор на текст';
  @override
  String whiteboardTextsTwice(int count) =>
      'Текстове, запазени два пъти: $count';
  @override
  String whiteboardChosen(int count) => 'Избрани: $count';
  @override
  String get whiteboardFirstText => 'Първи текст';
  @override
  String get whiteboardSecondText => 'Втори текст';
  @override
  String get whiteboardMergedAlready => 'Вече обединено';
  @override
  String get whiteboardFromElsewhere => 'От другаде';
  @override
  String get whiteboardExportPdf => 'Експортиране като PDF';
  @override
  String get whiteboardZoomTo100 => 'Мащаб 100%';
  @override
  String get whiteboardNameNewNote => 'Име на бележката';
  @override
  String get whiteboardWebAddress => 'Адрес на страницата';
  @override
  String get whiteboardSelectionLabel => 'Избрано';
  @override
  String get kanbanColumnTodo => 'За правене';
  @override
  String get kanbanColumnDoing => 'В процес';
  @override
  String get kanbanColumnDone => 'Готово';
  @override
  String get showKanbanTooltip => 'Покажи дъската';
  @override
  String get kanbanAddCard => 'Добавяне на карта';
  @override
  String get kanbanAddColumn => 'Добавяне на колона';
  @override
  String get kanbanCardHint => 'Заглавие на картата';
  @override
  String get kanbanColumnHint => 'Име на колоната';
  @override
  String get kanbanCardActions => 'Действия за картата';
  @override
  String get kanbanColumnActions => 'Действия за колоната';
  @override
  String get kanbanDeleteColumn => 'Изтриване на колоната';
  @override
  String get kanbanMoveLeft => 'Преместване наляво';
  @override
  String get kanbanMoveRight => 'Преместване надясно';
  @override
  String get kanbanMoveUp => 'Преместване нагоре';
  @override
  String get kanbanMoveDown => 'Преместване надолу';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Карта $position от $total, колона $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Преместена в $column, позиция $position от $total';
  @override
  String get kanbanMoveTo => 'Преместване в…';
  @override
  String get kanbanLongPressHint =>
      'Натиснете и задръжте карта, за да я преместите';
  @override
  String get kanbanEmptyColumn => 'Няма карти в тази колона';
  @override
  String get kanbanEditCard => 'Редактиране на карта';
  @override
  String get kanbanSetLimit => 'Задаване на лимит на картите…';
  @override
  String get kanbanClearLimit => 'Премахване на лимита';
  @override
  String get kanbanLimitHint => 'Най-много карти в колоната';
  @override
  String get kanbanCollapseColumn => 'Свиване на колоната';
  @override
  String get kanbanExpandColumn => 'Разгъване на колоната';
  @override
  String get kanbanUnsorted => 'Без колона';
  @override
  String get kanbanQueryNoColumns =>
      'Добавете списък columns: във frontmatter, за да зададете колоните на '
      'таблото.';
  @override
  String kanbanQueryEmpty(String tag) => 'Още няма бележка с етикет #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Отвори $path';
  @override
  String get tasksForNoteTitle => 'Задачи за тази бележка';
  @override
  String get tasksForNoteEmpty => 'Никоя задача не води към тази бележка';
  @override
  String get tasksForNoteNew => 'Нова задача';
  @override
  String get tasksForNoteNewHere => 'Нова задача за тази бележка';
  @override
  String get moveToTasks => 'Преместване в задачи';
  @override
  String get moveToTasksConfirm => 'Премести';
  @override
  String get movedToTasksOne => 'Преместено в задачи';
  @override
  String movedToTasks(int n) => 'Преместени в задачи: $n';
  @override
  String get moveToTasksHasSubItems => 'Има подточки — първо преместете тях';
  @override
  String get moveToTasksNeedsItem => 'Поставете курсора върху точка с отметка';
  @override
  String get moveToTasksSubtitle =>
      'Превръща точките с отметка в задачи и ги премахва от бележката';
  @override
  String get todoBlockTitle => 'Задачи';
  @override
  String get todoBlockLinkedHere => 'свързани с тази бележка';
  @override
  String todoBlockLinkedTo(String note) => 'свързани с $note';
  @override
  String todoBlockProject(String name) => 'проект $name';
  @override
  String todoBlockContext(String name) => 'контекст $name';
  @override
  String todoBlockTag(String name) => 'етикет $name';
  @override
  String viewNot(String what) => 'не е $what';
  @override
  String viewWith(String what) => 'с „$what“';
  @override
  String viewWithout(String what) => 'без „$what“';
  @override
  String get todoBlockDueOverdue => 'просрочени';
  @override
  String get todoBlockDueToday => 'срок днес';
  @override
  String todoBlockDueWithin(int days) => 'срок до $days дни';
  @override
  String todoBlockDueOn(String date) => 'срок $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'срок от $from до $to';
  @override
  String todoBlockPriority(String range) => 'приоритет $range';
  @override
  String get todoBlockDoneOnly => 'свършени';
  @override
  String get todoBlockOpenAndDone => 'отворени и свършени';
  @override
  String get todoBlockSortPriority => 'по приоритет';
  @override
  String get todoBlockSortFile => 'по реда във файла';
  @override
  String todoBlockUnknownKey(String key) => 'Непознат ключ $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Непознат ключ $key — може би $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Не може да се прочете “$value” за $key. Очаква се: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key се нуждае от стойност';
  @override
  String get todoBlockNoColon => 'Очаква се “ключ: стойност”';
  @override
  String todoBlockRepeatedKey(String key) => '$key е зададен два пъти';
  @override
  String todoBlockLine(int n) => 'Ред $n от блока';
  @override
  String todoBlockNoNote(String name) => 'Нито една бележка не съвпада с $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Няколко бележки съвпадат с $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'всеки ден' : 'на всеки $n дни';
  @override
  String recurWeeks(int n) => n == 1 ? 'всяка седмица' : 'на всеки $n седмици';
  @override
  String recurMonths(int n) => n == 1 ? 'всеки месец' : 'на всеки $n месеца';
  @override
  String recurYears(int n) => n == 1 ? 'всяка година' : 'на всеки $n години';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'всеки работен ден' : 'на всеки $n работни дни';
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
  String recurFromDue(String rule) => '$rule, от крайния срок';
  @override
  String get todoRepeat => 'Повторение';
  @override
  String get todoRepeatNever => 'Никога';
  @override
  String get todoRepeatCustom => 'По избор…';
  @override
  String get recurEvery => 'На всеки';
  @override
  String get recurUnitDays => 'Дни';
  @override
  String get recurUnitWeeks => 'Седмици';
  @override
  String get recurUnitMonths => 'Месеци';
  @override
  String get recurUnitYears => 'Години';
  @override
  String get recurFromDueDate => 'От крайния срок';
  @override
  String get recurFromCompletion => 'От изпълнението';

  @override
  String get settingsSectionDictionaries => 'Речници';

  @override
  String get dictionariesIntro =>
      'Значенията се търсят в речници, съхранявани на това устройство, по '
      'един за всеки език. Търсенето никога не излиза в мрежата.';

  @override
  String get dictionariesInstalled => 'Инсталирани';

  @override
  String get dictionariesDownload => 'Изтегляне на речник';

  @override
  String get dictionariesSearchHint => 'Търсене на език';

  @override
  String get dictionariesNoneInstalled => 'Все още няма инсталиран речник.';

  @override
  String get dictionariesUnavailable => 'Все още няма речници за изтегляне.';

  @override
  String get dictionariesNoMatch => 'Никой език не съвпада с търсенето.';

  @override
  String get dictionariesAllInstalled =>
      'Всички налични речници са инсталирани.';

  @override
  String dictionaryDefinitions(String language) => 'Дефиниции: $language';

  @override
  String dictionaryServes(String languages) => 'За: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Да се изтрие ли речникът за $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Освобождава $size. Можете да го изтеглите отново.';

  @override
  String get dictionaryUnpacking => 'Разархивиране…';

  @override
  String dictionaryIndexing(int percent) => 'Изграждане на индекса… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Не може да се използва: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Речникът за $language не можа да бъде изтрит: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Език на PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF не посочва езика си, затова се използва първият език за правопис '
      'на библиотеката, докато не го смените в панела със значения. Изборът '
      'се запазва за този файл.';

  @override
  String get dictionaryNotice =>
      'Речниците са в папката с данни на приложението, а не в библиотеката: '
      'не се синхронизират и не са бележки. Индексът на речника се изгражда '
      'отново сам, ако бъде изтрит.';

  @override
  String get dictionaryLicense =>
      'Текстове от Wiktionary, CC BY-SA 4.0 и GFDL, извлечени с wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Индексът не можа да бъде изграден: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Значение';

  @override
  String get lookUpSelectWord => 'Изберете дума, за да видите значението ѝ';

  @override
  String get lookUpCopy => 'Копиране на определението';

  @override
  String get lookUpAnnotate => 'Анотиране с определението';

  @override
  String get lookUpLanguageTitle => 'Търсене в';

  @override
  String get lookUpBack => 'Назад към предишното търсене';

  @override
  String lookUpFromForm(String form) => 'От „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) => 'От „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags на „$lemma“';

  @override
  String lookUpFormOfPlain(String lemma) => 'Форма на „$lemma“';

  @override
  String get lookUpForms => 'Форми';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Пише се и „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Определение на английски';

  @override
  String get lookUpDidYouMean => 'Може би имахте предвид';

  @override
  String get lookUpNearby => 'Близки думи';

  @override
  String lookUpNoDefinition(String language) => '$language · няма определение';

  @override
  String lookUpNotFound(String language) =>
      'Речник: $language — няма статия за това, нито форма, от която да се '
      'изведе.';

  @override
  String lookUpNoPack(String language) =>
      'На това устройство няма речник: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Изтегляне: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'или смяна на езика';

  @override
  String lookUpNoPackOffered(String language) =>
      'Речник: $language — все още не е наличен за изтегляне.';

  @override
  String lookUpUnavailable(String language) =>
      'Речник: $language — не може да се използва.';

  @override
  String get lookUpOpenSettings => 'Отваряне на речниците в Настройки';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'съществително име',
    'name': 'собствено име',
    'verb': 'глагол',
    'adj': 'прилагателно име',
    'adv': 'наречие',
    'pron': 'местоимение',
    'det': 'определител',
    'prep': 'предлог',
    'postp': 'послелог',
    'conj': 'съюз',
    'intj': 'междуметие',
    'num': 'числително име',
    'article': 'член',
    'particle': 'частица',
    'prefix': 'представка',
    'suffix': 'наставка',
    'phrase': 'фраза',
    'proverb': 'поговорка',
    'abbrev': 'съкращение',
    'contraction': 'съкратена форма',
    'masculine': 'мъжки род',
    'feminine': 'женски род',
    'neuter': 'среден род',
    'common': 'общ род',
    'singular': 'единствено число',
    'plural': 'множествено число',
    'dual': 'двойствено число',
    'first-person': 'първо лице',
    'second-person': 'второ лице',
    'third-person': 'трето лице',
    'present': 'сегашно време',
    'past': 'минало време',
    'future': 'бъдеще време',
    'imperfect': 'имперфект',
    'preterite': 'аорист',
    'participle': 'причастие',
    'infinitive': 'инфинитив',
    'gerund': 'деепричастие',
    'indicative': 'изявително наклонение',
    'subjunctive': 'подчинително наклонение',
    'conditional': 'условно наклонение',
    'imperative': 'повелително наклонение',
    'comparative': 'сравнителна степен',
    'superlative': 'превъзходна степен',
    'diminutive': 'умалителна форма',
    'nominative': 'именителен падеж',
    'accusative': 'винителен падеж',
    'genitive': 'родителен падеж',
    'dative': 'дателен падеж',
    'definite': 'определен',
    'indefinite': 'неопределен',
    'active': 'действителен залог',
    'passive': 'страдателен залог',
    'alternative': 'алтернативна форма',
  };

  @override
  String get shortcutReaderSection => 'Четене на книги и PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Нова блок-схема';
  @override
  String get diagramBuilderTitleSequence => 'Нова диаграма на последователност';
  @override
  String get diagramBuilderTitlePie => 'Нова кръгова диаграма';
  @override
  String get diagramBuilderTitleMindMap => 'Нова интелектуална карта';
  @override
  String get diagramBuilderEditTitleMindMap =>
      'Редактиране на интелектуална карта';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Интелектуална карта. Теми: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Добави тема под тази';
  @override
  String get diagramBuilderAddTopicBeside => 'Добави тема до тази';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Да се изтрие ли тази тема?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Заедно с нея се изтриват и темите под нея: $count.';
  @override
  String get diagramBuilderShapePlain => 'Без контур';
  @override
  String get diagramBuilderShapeCloud => 'Облак';
  @override
  String get diagramBuilderShapeBang => 'Избухване';
  @override
  String get diagramBuilderTitleGantt => 'Нова диаграма на Гант';
  @override
  String get diagramBuilderEditTitleGantt => 'Редактиране на диаграма на Гант';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Диаграма на Гант. Задачи: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Добавете задача, за да видите диаграмата.';
  @override
  String get diagramBuilderAddTask => 'Задача';
  @override
  String get diagramBuilderAddTaskAfter => 'Добави задача след тази';
  @override
  String get diagramBuilderTaskStarts => 'Започва';
  @override
  String get diagramBuilderTaskEnds => 'Завършва';
  @override
  String get diagramBuilderTaskPrevious => 'Когато свърши предишната';
  @override
  String get diagramBuilderTaskOnDate => 'На дата';
  @override
  String diagramBuilderTaskUntil(String name) => 'До началото на: $name';
  @override
  String get diagramBuilderTaskLasts => 'Продължава';
  @override
  String get diagramBuilderTaskHours => 'Часове';
  @override
  String get diagramBuilderTaskMinutes => 'Минути';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Напишете я като $format';
  @override
  String get diagramBuilderTaskProgress => 'Напредък';
  @override
  String get diagramBuilderTaskPlanned => 'Планирана';
  @override
  String get diagramBuilderTaskActive => 'В ход';
  @override
  String get diagramBuilderTaskDone => 'Готова';
  @override
  String get diagramBuilderTaskCritical => 'Критична';
  @override
  String get diagramBuilderTaskMilestone => 'Важен етап';
  @override
  String get diagramBuilderDaysOff => 'Почивни дни';
  @override
  String get diagramBuilderDayOff => 'Дата';
  @override
  String get diagramBuilderAxisFormat => 'Дати по оста';
  @override
  String get diagramBuilderTitleTimeline => 'Нова времева линия';
  @override
  String get diagramBuilderEditTitleTimeline => 'Редактиране на времева линия';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Времева линия. Периоди: $periods. Събития: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Добавете период, за да видите времевата линия.';
  @override
  String get diagramBuilderAddPeriod => 'Период';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Да се изтрие ли този период?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Заедно с него се изтриват и събитията му: $count.';
  @override
  String get diagramBuilderTitleState => 'Нова диаграма на състоянията';
  @override
  String get diagramBuilderEditTitleState =>
      'Редактиране на диаграма на състоянията';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Диаграма на състоянията. Състояния: $states. Стрелки: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Добавете състояние, за да видите диаграмата.';
  @override
  String diagramBuilderStatesTab(int count) => 'Състояния $count';
  @override
  String get diagramBuilderAddState => 'Състояние';
  @override
  String get diagramBuilderAddStateAfter => 'Добави състояние след това';
  @override
  String get diagramBuilderAddStateBeside => 'Добави състояние до това';
  @override
  String get diagramBuilderShapeStart => 'Начало';
  @override
  String get diagramBuilderShapeEnd => 'Край';
  @override
  String get diagramBuilderShapeFork => 'Разклонение или сливане';
  @override
  String get diagramBuilderNoStates => 'Още няма състояния. Добавете по-долу.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Още няма стрелки. Свържете две състояния със Стрелка.';
  @override
  String get diagramBuilderDeleteStateTitle =>
      'Да се изтрие ли това състояние?';
  @override
  String diagramBuilderGroupStates(int count) => 'Състояния в нея: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Още няма групи. Групата е състояние, което съдържа други.';
  @override
  String diagramBuilderNoteOn(String name) => 'Бележка към: $name';
  @override
  String get diagramBuilderClose => 'Затвори';
  @override
  String get diagramBuilderInsert => 'Вмъкни';
  @override
  String get diagramBuilderDiscardTitle => 'Да се отхвърли ли тази диаграма?';
  @override
  String get diagramBuilderDiscardBody =>
      'Направеното тук още не е в бележката.';
  @override
  String get diagramBuilderDiscard => 'Отхвърли';
  @override
  String get diagramBuilderKeepEditing => 'Продължи редактирането';
  @override
  String get diagramBuilderPreviewCaption =>
      'Начертано от Niman, както ще се покаже в бележката';
  @override
  String get diagramBuilderMermaidText => 'Mermaid текст';
  @override
  String get diagramBuilderFit => 'Побери в изгледа';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Блок-схема. Стъпки: $steps. Стрелки: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Диаграма на последователност. Участници: $participants. Съобщения и '
      'бележки: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Кръгова диаграма. Дялове: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Добавете стъпка, за да видите блок-схемата.';
  @override
  String get diagramBuilderEmptySequence =>
      'Добавете участник, за да видите диаграмата.';
  @override
  String get diagramBuilderEmptyPie =>
      'Добавете дял със стойност над нула, за да видите диаграмата.';
  @override
  String get diagramBuilderCannotDraw => 'Това още не може да се начертае.';
  @override
  String get diagramBuilderMore => 'Още действия';
  @override
  String get diagramBuilderDragHandle => 'Плъзнете, за да смените реда';
  @override
  String get diagramBuilderLabel => 'Етикет';
  @override
  String get diagramBuilderText => 'Текст';
  @override
  String get diagramBuilderFrom => 'От';
  @override
  String get diagramBuilderTo => 'До';
  @override
  String get diagramBuilderTitle => 'Заглавие';
  @override
  String get diagramBuilderShowValues => 'Покажи стойностите';
  @override
  String get diagramBuilderSlices => 'Дялове';
  @override
  String diagramBuilderTotal(String total) => 'Общо $total';
  @override
  String get diagramBuilderAddSlice => 'Дял';
  @override
  String get diagramBuilderValue => 'Стойност';
  @override
  String get diagramBuilderValueDown => 'Намали стойността';
  @override
  String get diagramBuilderValueUp => 'Увеличи стойността';
  @override
  String get diagramBuilderValueInvalid => 'Въведете число над нула';
  @override
  String get diagramBuilderDirection => 'Посока';
  @override
  String get diagramBuilderDirectionDown => 'Надолу';
  @override
  String get diagramBuilderDirectionRight => 'Надясно';
  @override
  String get diagramBuilderDirectionUp => 'Нагоре';
  @override
  String get diagramBuilderDirectionLeft => 'Наляво';
  @override
  String diagramBuilderStepsTab(int count) => 'Стъпки $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Стрелки $count';
  @override
  String get diagramBuilderAddStep => 'Стъпка';
  @override
  String get diagramBuilderAddChoice => 'Избор';
  @override
  String get diagramBuilderAddArrow => 'Стрелка';
  @override
  String get diagramBuilderShape => 'Форма';
  @override
  String get diagramBuilderShapeBox => 'Правоъгълник';
  @override
  String get diagramBuilderShapeRounded => 'Закръглен правоъгълник';
  @override
  String get diagramBuilderShapePill => 'Таблетка';
  @override
  String get diagramBuilderShapeChoice => 'Избор';
  @override
  String get diagramBuilderShapeCircle => 'Кръг';
  @override
  String get diagramBuilderNoSteps => 'Още няма стъпки. Добавете една отдолу.';
  @override
  String get diagramBuilderNoArrows =>
      'Още няма стрелки. Свържете две стъпки със Стрелка.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Да се изтрие ли тази стъпка?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Заедно с нея се изтриват и стрелките, свързани с нея: $arrows.';
  @override
  String get diagramBuilderEdit => 'Редактиране';
  @override
  String get diagramBuilderNewArrow => 'Нова стрелка';
  @override
  String get diagramBuilderEditArrow => 'Редактиране на стрелка';
  @override
  String get diagramBuilderSwap => 'Размени начало и край';
  @override
  String get diagramBuilderLine => 'Линия';
  @override
  String get diagramBuilderLineSolid => 'Плътна';
  @override
  String get diagramBuilderLineDotted => 'Точкова';
  @override
  String get diagramBuilderLineThick => 'Дебела';
  @override
  String get diagramBuilderLineHidden => 'Скрита';
  @override
  String get diagramBuilderEnds => 'Краища';
  @override
  String get diagramBuilderEndsArrow => 'Стрелка';
  @override
  String get diagramBuilderEndsBoth => 'В двете посоки';
  @override
  String get diagramBuilderEndsNone => 'Без';
  @override
  String get diagramBuilderEndsCircle => 'Кръг';
  @override
  String get diagramBuilderEndsCross => 'Кръст';
  @override
  String get diagramBuilderArrowAdd => 'Добави стрелка';
  @override
  String get diagramBuilderArrowSave => 'Запази';
  @override
  String get diagramBuilderAddAfter => 'Добави стъпка след тази';
  @override
  String get diagramBuilderAddBeside => 'Добави стъпка до тази';

  @override
  String get diagramBuilderDrawingTab => 'Чертеж';

  @override
  String get diagramBuilderListTab => 'Списък';

  @override
  String get diagramBuilderDragToConnect => 'Плъзнете, за да свържете';

  @override
  String get diagramBuilderAddParticipantAfter => 'Добави участник след този';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Двоен кръг';
  @override
  String get diagramBuilderShapeSubroutine => 'Подпроцес';
  @override
  String get diagramBuilderShapeDatabase => 'База данни';
  @override
  String get diagramBuilderShapeHexagon => 'Шестоъгълник';
  @override
  String get diagramBuilderShapeFlag => 'Флаг';
  @override
  String get diagramBuilderShapeParallelogram => 'Успоредник с наклон надясно';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Успоредник с наклон наляво';
  @override
  String get diagramBuilderShapeTrapezoid => 'Трапец';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Обърнат трапец';
  @override
  String get diagramBuilderColour => 'Цвят';
  @override
  String get diagramBuilderColourNone => 'Без';
  @override
  String get diagramBuilderColourGrey => 'Сиво';
  @override
  String get diagramBuilderColourRed => 'Червено';
  @override
  String get diagramBuilderColourOrange => 'Оранжево';
  @override
  String get diagramBuilderColourYellow => 'Жълто';
  @override
  String get diagramBuilderColourGreen => 'Зелено';
  @override
  String get diagramBuilderColourTeal => 'Синьо-зелено';
  @override
  String get diagramBuilderColourBlue => 'Синьо';
  @override
  String get diagramBuilderColourPurple => 'Лилаво';
  @override
  String get diagramBuilderColourOther => 'Друг…';
  @override
  String get diagramBuilderColourCustom => 'Персонализиран';
  @override
  String diagramBuilderColourClass(String name) => 'Клас: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Групи $count';
  @override
  String get diagramBuilderGroup => 'Група';
  @override
  String get diagramBuilderGroupNone => 'Без група';
  @override
  String get diagramBuilderGroupNew => 'Нова група';
  @override
  String diagramBuilderGroupSteps(int count) => 'Стъпки в нея: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Още няма групи. Групата е рамка със заглавие около няколко стъпки.';
  @override
  String get diagramBuilderDirectionAsChart => 'Като на диаграмата';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Да се премахне ли тази група?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Съдържанието ѝ остава. Премахват се и стрелките, свързани с групата: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Да се изтрият ли някои стрелки?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Стрелка не може да води до празна група, нито да свързва група с нещо '
      'в нея. Стрелки за изтриване: $arrows.';
  @override
  String get diagramBuilderKept => 'Запазено както е написано';
  @override
  String diagramBuilderKeptAfter(String name) => 'След: $name';
  @override
  String get diagramBuilderKeptAtStart => 'В началото';
  @override
  String get diagramBuilderBlock => 'Блок';
  @override
  String get diagramBuilderBlockAlt => 'Алтернативи';
  @override
  String get diagramBuilderBlockOpt => 'По избор';
  @override
  String get diagramBuilderBlockLoop => 'Цикъл';
  @override
  String get diagramBuilderBlockPar => 'Паралелно';
  @override
  String get diagramBuilderBlockCritical => 'Критичен';
  @override
  String get diagramBuilderBlockBreak => 'Прекъсване';
  @override
  String get diagramBuilderBlockRect => 'Цветен фон';
  @override
  String get diagramBuilderBlockSection => 'Раздел';
  @override
  String get diagramBuilderBlockAddSection => 'Добави раздел';
  @override
  String diagramBuilderBlockEnd(String block) => 'Край на блока: $block';
  @override
  String get diagramBuilderBlockWrap => 'Постави в блок';
  @override
  String get diagramBuilderActivationStart => 'Става активен';
  @override
  String get diagramBuilderActivationEnd => 'Вече не е активен';
  @override
  String get diagramBuilderActivity => 'Активност';
  @override
  String get diagramBuilderActivityNone => 'Без промяна';
  @override
  String get diagramBuilderActivityReceiver => 'Получателят става активен';
  @override
  String get diagramBuilderActivitySender => 'Подателят вече не е активен';
  @override
  String get diagramBuilderActivityStray =>
      'Тук не е бил активен, затова други приложения с Mermaid отказват тази '
      'диаграма.';
  @override
  String get diagramBuilderNumbering => 'Номера на съобщенията';
  @override
  String get diagramBuilderNumberingOn => 'Показани оттук';
  @override
  String get diagramBuilderNumberingOff => 'Скрити оттук';
  @override
  String get diagramBuilderNumberingStart => 'Първи номер';
  @override
  String get diagramBuilderNumberingStep => 'Стъпка на броене';
  @override
  String get diagramBuilderBox => 'Рамка';
  @override
  String get diagramBuilderBoxNone => 'Без рамка';
  @override
  String get diagramBuilderBoxNew => 'Нова рамка';
  @override
  String get diagramBuilderParticipants => 'Кой участва';
  @override
  String get diagramBuilderParticipant => 'Участник';
  @override
  String get diagramBuilderActor => 'Актьор';
  @override
  String get diagramBuilderName => 'Име';
  @override
  String get diagramBuilderMoveLeft => 'Премести наляво';
  @override
  String get diagramBuilderMoveRight => 'Премести надясно';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Да се премахне ли този участник?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Заедно с него се премахват съобщенията и бележките, които го назовават: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Премахни';
  @override
  String get diagramBuilderMessages => 'Съобщения по ред';
  @override
  String get diagramBuilderNoMessages => 'Още няма съобщения.';
  @override
  String get diagramBuilderAddMessage => 'Съобщение';
  @override
  String get diagramBuilderAddNote => 'Бележка';
  @override
  String get diagramBuilderReply => 'Отговор';
  @override
  String get diagramBuilderMessageKind => 'Стил на стрелката';
  @override
  String get diagramBuilderMsgRequest => 'Заявка';
  @override
  String get diagramBuilderMsgLine => 'Линия';
  @override
  String get diagramBuilderMsgDashedLine => 'Пунктирана линия';
  @override
  String get diagramBuilderMsgCross => 'Кръст';
  @override
  String get diagramBuilderMsgDashedCross => 'Пунктиран кръст';
  @override
  String get diagramBuilderMsgAsync => 'Асинхронно';
  @override
  String get diagramBuilderMsgDashedAsync => 'Пунктирано асинхронно';
  @override
  String get diagramBuilderNotePlacement => 'Къде';
  @override
  String get diagramBuilderNoteLeft => 'Отляво на';
  @override
  String get diagramBuilderNoteRight => 'Отдясно на';
  @override
  String get diagramBuilderNoteOver => 'Над';
  @override
  String get diagramBuilderNoteAcross => 'Обхваща до';
  @override
  String get diagramBuilderNoteAcrossNone => 'Само един';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Редактиране на блок-схема';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Редактиране на диаграма на последователност';
  @override
  String get diagramBuilderEditTitlePie => 'Редактиране на кръгова диаграма';
  @override
  String get diagramBuilderSave => 'Запази';
  @override
  String get diagramEdit => 'Редактирай диаграмата';
  @override
  String get diagramEditAsText => 'Редактирай като текст';
  @override
  String get diagramSaveImage => 'Запази като изображение';
  @override
  String get diagramRefusedTitle => 'Тази диаграма не може да се редактира тук';
  @override
  String diagramRefusedLine(int line, String reason) => 'Ред $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Тази диаграма има твърде много редове, за да се редактира удобно тук. '
      'Редактирайте я като текст.';
  @override
  String get diagramRefusedNested =>
      'Тази диаграма е в цитат или списък, където редакторът не може да я '
      'достигне. Редактирайте я като текст.';
  @override
  String get diagramChangedTitle => 'Диаграмата е променена';
  @override
  String get diagramChangedBody =>
      'Диаграмата в бележката не е същата, която отворихте: междувременно е '
      'променена. Запазването би презаписало тази промяна.';
  @override
  String get diagramChangedAddBelow => 'Добави отдолу като нова диаграма';
  @override
  String get diagramIssueComment => 'Има коментар (ред, който започва с %%).';
  @override
  String get diagramIssueDirective => 'Има директива %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Има блок front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Има ред за стил, който редакторът не може да свърже с това, което '
      'оформя (class или linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Има subgraph, който редакторът не може да запази: с вече използвано '
      'име, празен със стрелка към него или посока извън всеки subgraph.';
  @override
  String get diagramIssueBlock =>
      'Има else, and, option или end, който не съответства на блока си.';
  @override
  String get diagramIssueGroup =>
      'Има box, който е празен или съдържа не само участници един до друг.';
  @override
  String get diagramIssueLifeline =>
      'Участник се създава или унищожава по пътя (create или destroy).';
  @override
  String get diagramIssueMetadata =>
      'Има текст за достъпност, който редакторът не запазва.';
  @override
  String get diagramIssueEdge =>
      'Стрелка е записана в стил, който редакторът не предлага.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Нещо е дефинирано два пъти, по два различни начина.';
  @override
  String get diagramIssueMessageArrow =>
      'Съобщение използва стрелка, която редакторът не предлага.';
  @override
  String get diagramIssueNotePlacement =>
      'Бележка е поставена върху участници по начин, който редакторът не '
      'предлага.';
  @override
  String get diagramIssueIdentifier =>
      'Идентификатор не може да се запази както е.';
  @override
  String get diagramIssueValue => 'Дял има стойност, която не е над нула.';
  @override
  String get diagramIssueUnknownStatement =>
      'Редакторът не познава тази инструкция.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid не може да прочете този ред.';
  @override
  String get diagramIssueWrongKind =>
      'Редакторът няма форма за този вид диаграма.';
  @override
  String get diagramIssueNotEquivalent =>
      'Редакторът не можа да запише тази диаграма обратно точно както е '
      'начертана.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Изисква курсор в кръгова диаграма, блок-схема или диаграма на '
      'последователност';
  @override
  String get commandNeedReadsAloud =>
      'Изисква устройство, което може да чете на глас';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Страница $page от $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Страници $first–$last от $pages · $percent %';
  @override
  String get comicLookTitle => 'Облик на комиксите';
  @override
  String get comicMoreTooltip => 'Още за този комикс';
  @override
  String get comicProgressHint =>
      'Докоснете или плъзнете, за да отидете на страница';
  @override
  String get comicAppliesTo => 'Важи за';
  @override
  String get comicScopeThis => 'Този комикс';
  @override
  String get comicScopeLibrary => 'Всички комикси в тази библиотека';
  @override
  String get comicScopeDevice => 'Всички комикси, отворени отвън';
  @override
  String comicScopeThisHint(String name) =>
      '$name: тези избори важат само тук.';
  @override
  String get comicScopeLibraryHint =>
      'Отправната точка на всеки комикс в тази библиотека.';
  @override
  String get comicScopeDeviceHint =>
      'Отправната точка на всеки комикс, отворен извън библиотека, на това '
      'устройство.';
  @override
  String get comicModeTitle => 'Четене';
  @override
  String get comicModePages => 'По една страница';
  @override
  String get comicModeStream => 'Непрекъснат поток';
  @override
  String get comicWidthTitle => 'Ширина на страниците';
  @override
  String get comicWidthAutomatic => 'Автоматична';
  @override
  String get comicWidthCustom => 'По избор';
  @override
  String get comicWidthWindow => 'Целият прозорец';
  @override
  String get comicWidthHint => 'На по-тесен екран страниците го запълват.';
  @override
  String get comicAxisTitle => 'Страниците се обръщат';
  @override
  String get comicAxisHorizontal => 'Хоризонтално';
  @override
  String get comicAxisVertical => 'Вертикално';
  @override
  String get comicDirectionTitle => 'Посока';
  @override
  String get comicDirectionLtr => 'Отляво надясно';
  @override
  String get comicDirectionRtl => 'Отдясно наляво';
  @override
  String get comicSpreadsTitle => 'Двойни страници';
  @override
  String get comicSpreadsNever => 'Никога';
  @override
  String get comicSpreadsWide => 'На широк екран';
  @override
  String get comicSpreadsAlways => 'Винаги';
  @override
  String get comicCoverAloneTitle => 'Корицата отделно';
  @override
  String get comicCoverAloneHint =>
      'Измества двойките с една страница, ако двойните страници не съвпадат.';
  @override
  String get comicRecognisedManga => 'Разпознат като манга по ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Разпознат като уебтуун';
  @override
  String get comicRecognisedStrips => 'Страниците му са дълги ленти';
  @override
  String get comicUseLibraryLook => 'Използвай облика на библиотеката';
  @override
  String get comicUseDeviceLook =>
      'Използвай облика на комиксите, отворени отвън';
  @override
  String get comicLookSubtitle => 'Страници или поток, посока, тема';
  @override
  String comicPageLabel(int page) => 'Страница $page';
  @override
  String get comicCopyAreaLink => 'Копирай връзка към тази област';
  @override
  String get annotationPictureHint =>
      'Изображението отива в бележката, запазено в папката за '
      'прикачени файлове, с връзка обратно тук.';
  @override
  String get annotationPictureFailed =>
      'Не можа да се създаде изображение за тази анотация.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Каталози';
  @override
  String get shelfYourLibrary => 'вашата библиотека';
  @override
  String get featureOffCatalogs =>
      'Изключено: само книгите на самата библиотека';
  @override
  String get shelfAddCatalog => 'Добавяне на каталог';
  @override
  String get shelfNoCatalogs =>
      'Още няма каталози. Добавете един, за да разглеждате книгите му.';
  @override
  String get catalogEdit => 'Редактиране';
  @override
  String get catalogEditTitle => 'Редактиране на каталог';
  @override
  String get catalogRemove => 'Премахване';
  @override
  String catalogRemoveTitle(String name) => 'Да се премахне ли «$name»?';
  @override
  String get catalogRemoveBody =>
      'Каталогът се премахва от библиотеката на всички устройства, а паролата '
      'му — от това. Вече изтеглените книги остават.';
  @override
  String get catalogAddressLabel => 'Адрес на каталога';
  @override
  String get catalogName => 'Име';
  @override
  String get catalogPasswordNote =>
      'Паролата остава на това устройство, в защитеното хранилище на '
      'системата. Името, адресът и потребителят на каталога пътуват с '
      'библиотеката: другите устройства питат само за паролата.';
  @override
  String get catalogTry => 'Опитай';
  @override
  String get catalogAdd => 'Добави';
  @override
  String get catalogPlainWarning =>
      'Адресът е http://: паролата и книгите пътуват некриптирани. Това е '
      'допустимо в домашна мрежа или през VPN.';
  @override
  String catalogFound(String title) => 'OPDS каталог «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS каталог «$title». Иска потребител и парола.';
  @override
  String get catalogNeedsCredentials => 'Каталогът иска потребител и парола.';
  @override
  String get catalogCredentialsRefused =>
      'Каталогът не прие този потребител и парола.';
  @override
  String get catalogNotOpds => 'Адресът отговаря, но не с OPDS каталог.';
  @override
  String get catalogNotFound => 'На този адрес няма нищо.';
  @override
  String get catalogUnreachable => 'Каталогът не може да бъде достигнат.';
  @override
  String get catalogAddressEmpty => 'Въведете адреса на каталога.';
  @override
  String get catalogAddressScheme =>
      'Адресът трябва да започва с http:// или https://.';
  @override
  String get catalogAddressCredentials =>
      'Не слагайте потребител и парола в адреса: за тях има отделни полета.';
  @override
  String get catalogAddressInvalid => 'Това не е уеб адрес.';
  @override
  String catalogPasswordTitle(String name) => 'Парола за «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'На това устройство още няма парола за $user. Тя ще остане тук, в '
      'защитеното хранилище на системата.';
  @override
  String get catalogEnterPassword => 'Въведи парола';
  @override
  String get catalogBack => 'Назад';
  @override
  String get catalogSearchHint => 'Търсене в каталога';
  @override
  String get catalogEmpty => 'Тук няма нищо.';
  @override
  String get catalogMoreFailed => 'Следващата страница не можа да се зареди.';
  @override
  String get catalogStateDrm => 'Защитена с DRM: Niman не може да я отвори';
  @override
  String get catalogStateNoFormat => 'Няма формат, който Niman може да отвори';
  @override
  String catalogDownloading(String percent) => 'Изтегляне $percent%';
  @override
  String get catalogDownloadingUnknown => 'Изтегляне…';
  @override
  String get catalogFormats => 'Формат';
  @override
  String get catalogFormatNoOpen => 'не се отваря в Niman';
  @override
  String catalogFromCatalog(String name) => 'От каталога $name';
  @override
  String get catalogDownloadIntoLibrary => 'Изтегли в библиотеката';
  @override
  String get tabShelf => 'Книги';
  @override
  String get shelfInLibrary => 'В библиотеката';
  @override
  String shelfFromCatalog(String name) => 'от $name';
  @override
  String get shelfFromACatalog => 'от каталог';
  @override
  String get shelfReading => 'Чета в момента';
  @override
  String get shelfAll => 'Всички';
  @override
  String get shelfFound => 'Намерени';
  @override
  String get shelfUnread => 'Непрочетени';
  @override
  String get shelfRead => 'Прочетени';
  @override
  String get shelfComics => 'Комикси';
  @override
  String get shelfKind => 'Формат';
  @override
  String get shelfState => 'Състояние на четенето';
  @override
  String get shelfRating => 'Оценка';
  @override
  String get shelfRatingAny => 'Всякаква оценка';
  @override
  String get shelfRated => 'С оценка';
  @override
  String get shelfUnrated => 'Без оценка';
  @override
  String shelfStarsAtLeast(int stars) => '$stars звезди или повече';
  @override
  String shelfStars(int stars) => '$stars от 5 звезди';

  @override
  String shelfChapters(int count) => '$count гл.';
  @override
  String get shelfWithReview => 'С отзив';
  @override
  String get shelfWithHighlights => 'С маркирания';
  @override
  String get shelfOrigin => 'Произход';
  @override
  String get shelfOriginAny => 'Всякакъв произход';
  @override
  String get shelfInFolderOnly => 'Само в папката';
  @override
  String get shelfAuthor => 'Автор';
  @override
  String get shelfAuthorAny => 'Всеки автор';
  @override
  String get shelfSeries => 'Серия';
  @override
  String get shelfSeriesAny => 'Всяка серия';
  @override
  String get shelfFindName => 'Търсене на име';
  @override
  String get shelfYourRating => 'Вашата оценка';
  @override
  String get shelfRatingHint =>
      'Докоснете отново избраната звезда, за да премахнете оценката';
  @override
  String get shelfReview => 'Рецензия';
  @override
  String get shelfReviewHint => 'Какво мислите за нея?';
  @override
  String get shelfReviewWhere =>
      'Пази се в началото на бележката с анотации на книгата';
  @override
  String shelfReadOn(String date) => 'Прочетена на $date';
  @override
  String get shelfMarkRead => 'Отбелязване като прочетена';
  @override
  String get shelfMarkUnread => 'Отбелязване като непрочетена';
  @override
  String get shelfReadAgain => 'Четене отново от началото';
  @override
  String get shelfBookDetails => 'За книгата';
  @override
  String get shelfVerdictFailed =>
      'Бележката на книгата не можа да бъде записана';
  @override
  String get shelfSaveCopy => 'Запазване на копие…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Неуспешно за $failed от $total книги';
  @override
  String get shelfTrashOff =>
      'Кошът е изключен: книга, изтрита оттук, не би могла да се върне';
  @override
  String get shelfOpenPlace => 'Отваряне на мястото';
  @override
  String get shelfSearch => 'Търсене в книгите';
  @override
  String get shelfSearchHint => 'Заглавие или автор';
  @override
  String get shelfSort => 'Подреждане по';
  @override
  String get shelfSortLastRead => 'Последно четене';
  @override
  String get shelfSortUnread => 'Първо непрочетените';
  @override
  String get shelfSortTitle => 'Заглавие';
  @override
  String get shelfSortAdded => 'Дата на добавяне';
  @override
  String get shelfSortChapters => 'Глави';
  @override
  String get shelfFilters => 'Филтри';
  @override
  String get shelfClearFilters => 'Изчисти филтрите';
  @override
  String get shelfNoBooks =>
      'Още няма книги. Тук се появяват EPUB, PDF и комиксите от библиотеката.';
  @override
  String get shelfNoMatch => 'Няма книга, която отговаря на тези филтри.';
  @override
  String get shelfLoadFailed => 'Книгите не можаха да бъдат прочетени.';
  @override
  String get catalogStorageFull => 'На устройството не е останало място.';
  @override
  String get catalogStorageFailed =>
      'В папката на библиотеката не може да се пише.';
  @override
  String get catalogDownloadNotBook => 'Каталогът не изпрати книга.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» не беше изтеглена. $reason';
  @override
  String get booksFolderDefault => 'Книги';
  @override
  String get unknownAuthorFolder => 'Неизвестен автор';
  @override
  String get catalogDownloadFolderTitle => 'Папка за изтеглените книги';
  @override
  String get catalogDownloadFolderHint =>
      'Книгите отиват тук, по една папка за автор.';
  @override
  String get catalogReadOnline => 'Четене онлайн';
  @override
  String get catalogPageNotPicture => 'Каталогът не изпрати изображение.';
  @override
  String get catalogPagesNotListed =>
      'Каталогът не изпрати списък със страниците на този комикс.';
  @override
  String get catalogPublicTitle => 'Публични каталози';
  @override
  String get catalogPublicAdded => 'Добавен';
  @override
  String get catalogPublicGutenberg =>
      'Безплатни книги в публичното достояние на много езици';
  @override
  String get catalogPublicTextos =>
      'Безплатна класическа литература на испански';
  @override
  String get catalogPublicWolneLektury =>
      'Безплатна полска литература и училищно четиво';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Формат';
  @override
  String get convertHow => 'Как';
  @override
  String get convertWhere => 'Къде';
  @override
  String get convertHowBooks => 'Как, за книгите';
  @override
  String get convertHowFile => 'Един файл на бележка';
  @override
  String get convertHowFileDetail => 'Подпапките се запазват';
  @override
  String get convertHowBook => 'Една книга';
  @override
  String get convertHowBookDetail => 'Всяка бележка е глава';
  @override
  String get convertHowZip => 'Всичко в един zip';
  @override
  String get convertHowZipDetail => 'Един файл за изпращане';
  @override
  String get convertHowOnePdf => 'Един PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Всяка бележка на нова страница, първо съдържанието';
  @override
  String get convertReasonPdfTooLarge =>
      'Бележките са твърде много за един PDF. Направете zip.';
  @override
  String get convertPerChapterBooks => 'Папка за всяка книга';
  @override
  String get convertWhereOutsideFiles => 'В нова папка, на място по ваш избор';
  @override
  String get convertWhereOutsideMixed =>
      'Само файловете на бележките; книгите и страниците стават бележки в '
      'библиотеката';
  @override
  String convertWhereLibraryAt(String folder) =>
      'В $folder · докоснете за промяна';
  @override
  String get convertWhereBeside => 'До оригиналите';
  @override
  String get convertWhereBesideDetail => 'Всеки резултат до своя файл';
  @override
  String convertLeftOut(String names) =>
      'Няма какво да се преобразува, пропуснати: $names';
  @override
  String convertKindNotes(int n) => 'Бележки: $n';
  @override
  String convertKindBooks(int n) => 'Книги: $n';
  @override
  String convertKindPages(int n) => 'Уеб страници: $n';
  @override
  String get convertOriginalsStay => 'Оригиналите остават на мястото си.';
  @override
  String get convertCounting => 'Броене на бележките…';
  @override
  String get convertNoNotes => 'Тук няма бележки за преобразуване.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Файлът не можа да бъде прочетен.';
  @override
  String get convertReasonPrint => 'Страницата не можа да бъде отпечатана.';
  @override
  String get convertReasonOther => 'Нещо се обърка с този файл.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Спри';
  @override
  String get convertStopping => 'Спиране…';
  @override
  String get convertPaused => 'На пауза, докато приложението е на заден план';
  @override
  String get convertPreparing => 'Подготовка…';
  @override
  String get convertBusy => 'Вече се изпълнява друго преобразуване.';
  @override
  String get convertReportDone => 'Преобразуването приключи';
  @override
  String get convertReportProblems => 'Някои файлове не бяха преобразувани';
  @override
  String get convertReportStopped => 'Преобразуването е спряно';
  @override
  String get convertReportNone => 'Нищо не беше преобразувано';
  @override
  String convertReportConverted(int n) => 'Преобразувани: $n';
  @override
  String convertReportIn(String place) => 'В $place';
  @override
  String convertReportFailed(int n) => 'Непреобразувани: $n';
  @override
  String convertReportNotReached(int n) => 'Необработени: $n';
  @override
  String get convertReportDiskFull =>
      'Дискът е пълен, затова останалото не беше преобразувано.';
  @override
  String get convertReportNoEngine =>
      'PDF принтерът вече не е наличен, затова останалото не беше '
      'преобразувано.';
  @override
  String get convertClose => 'Затвори';
  @override
  String get convertNeedsLibrary =>
      'Отворете библиотека, за да преобразувате файлове.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Преобразуването не успя: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Преобразуване…';
  @override
  String get convertLibraryCommand => 'Преобразуване на библиотеката…';
  @override
  String get convertBookCommand => 'Преобразуване на книга…';
  @override
  String get convertPageCommand => 'Преобразуване на уеб страница…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Прикачени файлове';
  @override
  String get attachmentsManage => 'Управление на прикачените файлове';
  @override
  String get attachmentsManageSubtitle =>
      'Всички файлове в библиотеката с размера им и бележките, които ги '
      'използват';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count файл, $size' : '$count файла, $size';
  @override
  String get attachmentsNone => 'Още няма прикачени файлове';
  @override
  String get attachmentsImages => 'Изображения';
  @override
  String get attachmentsAudio => 'Звук';
  @override
  String get attachmentsDocuments => 'Документи';
  @override
  String get attachmentsOther => 'Други';
  @override
  String get attachmentsUnused => 'Неизползвани';
  @override
  String get attachmentsDuplicates => 'Дубликати';
  @override
  String attachmentUsedIn(int notes) => notes == 1
      ? 'Използва се в $notes бележка'
      : 'Използва се в $notes бележки';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes бележка' : '$notes бележки';
  @override
  String get attachmentNotUsed => 'Не се използва';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count неизползван файл, $size'
      : '$count неизползвани файла, $size';
  @override
  String get attachmentsUnusedNone => 'Всички файлове се използват';
  @override
  String get attachmentsUnusedWait =>
      'Библиотеката още се чете. Неизползваните файлове ще се покажат, '
      'когато четенето приключи.';
  @override
  String get attachmentsUnusedBooks =>
      'Книгите, PDF файловете и комиксите никога не се показват тук.';
  @override
  String get attachmentNoUse => 'Не е намерена употреба';
  @override
  String get attachmentsCheckFirst => 'Първо проверете';
  @override
  String get attachmentsCheckFirstHint =>
      'Никоя връзка не води насам, но името се среща в текста на бележка.';
  @override
  String attachmentNamedIn(String note) => 'Споменат в $note';
  @override
  String get attachmentNamedInTrash => 'Споменат в бележка в коша';
  @override
  String attachmentsTrashed(int count) => 'Преместени в коша: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Да се изтрие ли завинаги $count файл ($size)?'
      : 'Да се изтрият ли завинаги $count файла ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Кошът в тази библиотека е изключен и файловете няма да могат да се '
      'върнат. По-старите версии на бележките не се проверяват: някоя може '
      'още да ги споменава.';
  @override
  String attachmentsKept(int count) => 'Запазени, защото се използват: $count';
  @override
  String get attachmentsNotSaved =>
      'Отворена бележка не можа да бъде запазена, затова нищо не е '
      'преместено.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups група, могат да се освободят $size'
      : '$groups групи, могат да се освободят $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Файловете с еднакъв размер се прочитат и сравняват.';
  @override
  String get attachmentsDuplicatesFind => 'Намери дубликати';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Четене на файлове: $done от $total';
  @override
  String get attachmentsDuplicatesNone => 'Няма повтарящи се файлове';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count еднакви файла, всеки по $size';
  @override
  String get attachmentKeepOne => 'Запази един';
  @override
  String get attachmentsKeepOneHint =>
      'Бележките, които използват другите копия, ще сочат към запазеното, а '
      'копията отиват в коша.';
  @override
  String get attachmentsStayTitle => 'Някои копия остават';
  @override
  String get attachmentUsedElsewhere => 'Използва се извън бележките';
  @override
  String get attachmentNameUnsure => 'Името му не може да се търси';
  @override
  String get attachmentsUnusedUnread =>
      'Не всички файлове можаха да бъдат прочетени, затова не може да се '
      'каже кои са неизползвани. Нищо не е преместено.';
  @override
  String attachmentFrees(String size) => 'Освобождава $size';
  @override
  String get attachmentStayLink => 'Връзка към файла не можа да бъде променена';
  @override
  String get attachmentStayNamed => 'Името му още се среща в текст';
  @override
  String get attachmentStayChanged => 'Вече не е същият файл';
  @override
  String get attachmentStayFile => 'Файлът не можа да бъде преместен';
  @override
  String attachmentsUndoLeft(int count) => 'Не можаха да бъдат върнати: $count';
  @override
  String attachmentsUnread(int count) => 'Не можаха да бъдат прочетени: $count';

  @override
  String get renameRulesTitle => 'Преименуване с правила';

  @override
  String get renameRulesHint => 'Правилата се прилагат отгоре надолу.';

  @override
  String get renameRulesRecipe => 'Рецепта';

  @override
  String get renameRulesRecipeDateFirst => 'Датата отпред';

  @override
  String get renameRulesRecipeNumbered => 'Номерирани подред';

  @override
  String get renameRulesRecipeAuthorFirst => 'Авторът отпред';

  @override
  String get renameRulesRecipeNone => 'Без правила';

  @override
  String get renameRulesRecipeSave => 'Запазване като рецепта';

  @override
  String get renameRulesRecipeDelete => 'Изтриване на рецептата';

  @override
  String get renameRulesRuleClean => 'Почистване';

  @override
  String get renameRulesRuleDate => 'Дата';

  @override
  String get renameRulesRuleCase => 'Главни букви';

  @override
  String get renameRulesRuleNumber => 'Номериране';

  @override
  String get renameRulesCleanUnderscores => 'Долни черти в интервали';

  @override
  String get renameRulesCleanSpaces => 'Излишни интервали';

  @override
  String get renameRulesCleanCopies => '„(1)“ на копията';

  @override
  String get renameRulesCleanAccents => 'Ударения';

  @override
  String get renameRulesDateFormat => 'Изписване така';

  @override
  String get renameRulesDateNone => 'Премахване';

  @override
  String get renameRulesPlace => 'Къде';

  @override
  String get renameRulesPlaceStart => 'В началото';

  @override
  String get renameRulesPlaceEnd => 'В края';

  @override
  String get renameRulesPlaceStay => 'Където е';

  @override
  String get renameRulesCaseSentence => 'Първа буква главна';

  @override
  String get renameRulesCaseTitle => 'Всяка Дума С Главна';

  @override
  String get renameRulesCaseLower => 'всичко с малки букви';

  @override
  String get renameRulesCaseUpper => 'ВСИЧКО С ГЛАВНИ БУКВИ';

  @override
  String get renameRulesFindBroken => 'Изразът не е пълен: правилото чака.';

  @override
  String get renameRulesTooSlow => 'Изразът отнема твърде дълго: променете го.';

  @override
  String get renameRulesNumberFrom => 'Започване от';

  @override
  String get renameRulesNumberDigits => 'Цифри';

  @override
  String get renameRulesTwins => 'Ако два файла биха имали едно и също име';

  @override
  String get renameRulesTwinsNumber => 'Добавяне на 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Запазване на старото име';

  @override
  String get renameRulesTwinNumbered => 'Името е заето: номерирано';

  @override
  String get renameRulesTwinLeft => 'Името е заето: остава същото';

  @override
  String renameRulesLinksFollow(int count) =>
      'Връзки, които ще последват: $count';

  @override
  String get renameRulesNothing => 'Никое име не се променя';

  @override
  String renameRulesDone(int count) => 'Преименувани: $count';

  @override
  String get renameRulesUndoAll => 'Отмяна на всичко';

  @override
  String get renameRulesUndone => 'Имената са отново както преди.';

  @override
  String get renameRulesRules => 'Правила';

  @override
  String get renameRulesExample => 'По пример';

  @override
  String get renameRulesExampleHint =>
      'Напишете едно име, както го искате: Niman намира правилата, които '
      'го дават.';

  @override
  String get renameRulesExampleAnother => 'Още един пример';

  @override
  String get renameRulesExampleFound => 'Намерени правила';

  @override
  String get renameRulesExampleNone =>
      'Никое правило не дава това име: то е само за този файл.';

  @override
  String get renameRulesExampleEdit => 'Редактиране на правилата';

  @override
  String get renameRulesEmpty =>
      'Няма правила: изберете рецепта или добавете правило.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Сървър Niman';
  @override
  String get srvPreview =>
      'Сървърът Niman е нов: работи, но още се изпробва. Файловете ви остават '
      'както винаги на всяко устройство; пазете тяхно резервно копие.';
  @override
  String get srvAddress => 'Адрес или връзка';
  @override
  String get srvAddressAbout =>
      'Адресът на вашия собствен сървър или връзка, която са ви дали: покана '
      'или връзка, създадена на друго ваше устройство.';
  @override
  String get srvContinue => 'Продължаване';
  @override
  String get srvSetupAbout =>
      'Този сървър е нов. При стартирането си показа код за настройка: който '
      'го въведе, става собственик на сървъра.';
  @override
  String get srvSetupCode => 'Код за настройка';
  @override
  String get srvYourName => 'Вашето име, както го виждат другите';
  @override
  String get srvRecoverAbout =>
      'Този сървър вече се използва. За да влезете с това устройство, '
      'създайте връзка на друго свое устройство (Синхронизация, „Вашите '
      'устройства“, „Добавяне на устройство“) или въведете тук кода си за '
      'възстановяване.';
  @override
  String srvInvited(String from, String title) =>
      '$from споделя с вас „$title“';
  @override
  String get srvJoinMerges =>
      'Това, което е в тази библиотека, и това, което е на сървъра, стават '
      'едно. Нищо не се изтрива: където файл се различава, избирате вие.';
  @override
  String get srvChooseLibrary => 'Коя библиотека';
  @override
  String get srvNewLibrary => 'Тази библиотека, нова на сървъра';
  @override
  String srvCopiedLibrary(String path) =>
      'Копие на библиотеката, каквато беше: $path';
  @override
  String get srvRecoveryTitle => 'Код за възстановяване';
  @override
  String get srvRecoveryBody =>
      'Бележките ви са шифровани и сървърът не може да ги отвори. Ако '
      'загубите всичките си устройства, този код е единственият път обратно. '
      'Напишете го на хартия; който го има, може да прочете всичко.';
  @override
  String get srvRecoveryKept => 'Записах го';
  @override
  String get srvRecoveryAbout =>
      'Единственият път обратно, ако загубите всичките си устройства';
  @override
  String get srvRecoveryMissing =>
      'Още не е записан: без него загубата на устройствата е загуба и на '
      'това, което е на сървъра';
  @override
  String get srvLinkQr => 'Връзката като QR код';
  @override
  String get srvRoleOwner => 'Собственик';
  @override
  String get srvRoleOwnerAbout => 'Чете, пише и решава кой още участва';
  @override
  String get srvRoleEditor => 'Може да пише';
  @override
  String get srvRoleEditorAbout => 'Чете и променя всичко';
  @override
  String get srvRoleReader => 'Може да чете';
  @override
  String get srvRoleReaderAbout => 'Чете и не може да промени нищо';
  @override
  String get srvPeople => 'Хора';
  @override
  String srvYou(String name) => '$name (вие)';
  @override
  String get srvThroughLibrary => 'от библиотеката';
  @override
  String get srvInvite => 'Покана на някого';
  @override
  String get srvInviteAbout => 'Връзка за един човек, важи три дни';
  @override
  String get srvInviteRole => 'Какво може да прави?';
  @override
  String srvInviteTitle(String title) => 'Покана за „$title“';
  @override
  String get srvInviteBody =>
      'Изпратете тази връзка на един човек: работи веднъж, в рамките на три '
      'дни. Поставя се в Niman, в Синхронизация, Сървър Niman.';
  @override
  String get srvChangeRole => 'Промяна на това, което може да прави';
  @override
  String srvRemovePersonTitle(String name) => 'Премахване на $name?';
  @override
  String get srvRemovePersonBody =>
      'Отсега нататък този човек не получава нищо ново. Това, което вече е на '
      'устройствата му, остава там.';
  @override
  String get srvLeave => 'Напускане на тази библиотека';
  @override
  String get srvLeaveAbout =>
      'Спира да се синхронизира с това устройство. Файловете ви тук остават.';
  @override
  String get srvDevices => 'Вашите устройства';
  @override
  String get srvDevicesAbout => 'Добавете още едно или премахнете изгубено';
  @override
  String get srvThisDevice => 'Това устройство';
  @override
  String get srvUnnamedDevice => 'Устройство без име';
  @override
  String srvSeen(String when) => 'Последно тук: $when';
  @override
  String get srvAddDevice => 'Добавяне на устройство';
  @override
  String get srvAddDeviceAbout =>
      'Връзка за друго ваше устройство, важи половин час';
  @override
  String get srvAddDeviceBody =>
      'Отворете Niman на другото устройство, в Синхронизация, Сървър Niman, и '
      'поставете тази връзка или насочете камерата към нея. Тя дава достъп до '
      'всичко, което имате на сървъра: не я изпращайте на никого.';
  @override
  String get srvRemoveDevice => 'Премахване на това устройство';
  @override
  String get srvRemoveDeviceBody =>
      'То вече не може да се синхронизира и ключовете ви се сменят. '
      'Получавате нов код за възстановяване: старият спира да важи.';
  @override
  String get srvConnected => 'Свързано';
  @override
  String get srvNotConnected => 'Няма връзка';
  @override
  String get srvSharedFolder => 'Споделена папка';
  @override
  String get srvSharedNote => 'Споделена бележка';
  @override
  String get srvShareAction => 'Споделяне…';
  @override
  String get srvShare => 'Споделяне';
  @override
  String srvShareTitle(String name) => 'Споделяне на „$name“?';
  @override
  String get srvShareFolderBody =>
      'Остава където е във вашата библиотека, с всичко в нея. След това '
      'каните хора, всеки да чете или да пише.';
  @override
  String get srvShareNoteBody =>
      'Остава където е във вашата библиотека, а изображенията, които показва, '
      'отиват с нея. След това каните хора, всеки да чете или да пише.';
  @override
  String get srvUnshare => 'Спиране на споделянето';
  @override
  String get srvUnshareAbout =>
      'Всички останали губят достъп; това, което вече имат на устройствата '
      'си, остава там. Във вашата библиотека нищо не се променя.';
  @override
  String get srvPage => 'Страницата на сървъра';
  @override
  String get srvPageAbout =>
      'Състояние, статистика и настройки на сървъра, в браузъра';
  @override
  String get srvLiveTitle => 'Писане заедно на живо';
  @override
  String get srvLiveAbout =>
      'Когато бележка е отворена на две места, всеки вижда буквите и курсора '
      'на другия';
  @override
  String srvLiveWith(String names) => 'Тук сега: $names';
  @override
  String get srvReadOnly =>
      'Можете да четете тази бележка, но не и да я променяте';
  @override
  String get srvPlainTitle => 'Четимо копие на сървъра';
  @override
  String get srvPlainAbout =>
      'Сървърът записва файловете и в папка, за отваряне и архивиране. Който '
      'управлява сървъра, може да ги чете.';
  @override
  String get srvPlainOff =>
      'Папката се изтрива от сървъра и библиотеката получава нов ключ.';
  @override
  String get srvVersions => 'На сървъра';
  @override
  String get srvVersionsAbout => 'Версии от всички устройства';
  @override
  String get srvDeleted => 'Изтрити на сървъра';
  @override
  String get srvDeletedAbout =>
      'Файлове, изтрити от което и да е устройство, които може да върнете';
  @override
  String srvRestored(String path) => 'Възстановено: $path';
  @override
  String get srvEraseBody =>
      'Файлът и всичките му версии се изтриват от сървъра и никой не може да '
      'ги върне.';
  @override
  String get srvNothing => 'Тук няма нищо';
  @override
  String get srvErrorOffline => 'Сървърът не отговаря.';
  @override
  String get srvErrorNoAccount =>
      'Сървърът не познава това устройство или вече не го познава.';
  @override
  String get srvErrorLinkGone =>
      'Тази връзка вече е използвана или е твърде стара. Поискайте друга.';
  @override
  String get srvErrorWrongCode => 'Този код не е валиден или вече не е.';
  @override
  String get srvErrorWrongRecovery =>
      'Това не е код за възстановяване на този сървър.';
  @override
  String get srvErrorAlreadySetUp => 'Този сървър вече има собственик.';
  @override
  String get srvErrorAlreadyIn => 'Вече сте вътре.';
  @override
  String get srvErrorLastOwner =>
      'Трябва да има поне един собственик. Първо направете собственик някой '
      'друг.';
  @override
  String get srvErrorCreating =>
      'На този сървър само собственикът може да добавя библиотеки. Поискайте '
      'покана.';
  @override
  String get srvErrorFull => 'Библиотеката няма повече място на сървъра.';
  @override
  String get srvErrorSharedAlready =>
      'Нещо в нея вече е споделено. Първо спрете споделянето му.';
  @override
  String get srvErrorRights => 'Не можете да правите това тук.';
  @override
  String get srvErrorVersion =>
      'Версиите на приложението и сървъра са твърде далечни. Обновете '
      'по-старата.';
  @override
  String get srvErrorNotAServer => 'На този адрес няма сървър Niman.';
  @override
  String srvErrorOther(String why) => 'Не се получи: $why';
  @override
  String get sealTitle => 'Шифроване на това устройство';
  @override
  String get sealAbout =>
      'Файловете на тази библиотека са шифровани на това устройство и само '
      'Niman ги отваря, с парола.';
  @override
  String get sealAboutOthers =>
      'Другите програми вече не могат да ги отварят тук, а имената на файлове '
      'и папки все още могат да се прочетат. Другите ви устройства и сървърът '
      'не се променят.';
  @override
  String get sealAboutForget =>
      'Без паролата никой не може да отвори отново тези файлове. Запишете я.';
  @override
  String get sealAboutLess =>
      'Уиджетите не показват нищо от тази библиотека, а напомнянията не '
      'казват за какво са.';
  @override
  String get sealAgain => 'Паролата отново';
  @override
  String get sealDiffer => 'Двете пароли не са еднакви.';
  @override
  String get sealShort => 'Използвайте поне 8 знака.';
  @override
  String get sealWrong => 'Това не е паролата.';
  @override
  String get sealKeep => 'Отваряне без питане на това устройство';
  @override
  String get sealKeepAbout =>
      'Ключът се пази от системата. Който може да използва това устройство, '
      'може да отвори библиотеката.';
  @override
  String get sealStart => 'Шифроване на библиотеката';
  @override
  String get sealWorking => 'Файловете се шифроват';
  @override
  String get sealOpening => 'Шифроването се премахва';
  @override
  String get sealWait =>
      'Оставете Niman отворен. При прекъсване нищо не се губи: продължава при '
      'следващото отваряне на библиотеката.';
  @override
  String sealProgress(String done, String all) => '$done от $all файла';
  @override
  String get sealDone => 'Библиотеката е шифрована.';
  @override
  String get sealUndone => 'Библиотеката вече не е шифрована.';
  @override
  String sealLeft(String files) =>
      'Тези файлове не можаха да бъдат променени и са каквито бяха: $files';
  @override
  String sealAsk(String name) => '„$name“ е шифрована';
  @override
  String get sealOthers => 'Други библиотеки';
  @override
  String get sealLock => 'Заключване сега';
  @override
  String get sealLockAbout =>
      'Затваря библиотеката и следващия път иска паролата';
  @override
  String get sealChange => 'Смяна на паролата';
  @override
  String get sealNew => 'Нова парола';
  @override
  String get sealChanged => 'Паролата е сменена.';
  @override
  String get sealStop => 'Премахване на шифроването';
  @override
  String get sealStopAbout =>
      'Който може да използва това устройство, отново може да чете файловете.';
  @override
  String get sealReminder => 'Напомняне';
  @override
  String get sealReminderAbout => 'Отворете Niman, за да го прочетете.';
  @override
  String get sealCopied =>
      'Това е четимо копие: промените в него не се връщат в библиотеката.';
  @override
  String srvOutside(String files) =>
      'Бележките в нея показват файлове, които не са в нея: $files. Хората, с '
      'които я споделяте, няма да ги виждат.';
  @override
  String get srvBringIn => 'Преместване в нея и споделяне';
  @override
  String get srvShareWithout => 'Споделяне без тях';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ е споделена: всички в нея ще виждат това, което преместите '
      'там.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ е споделена: това, което извадите от нея, изчезва за хората, '
      'с които я споделяте.';
  // End of the sync server.
}
