// The Ukrainian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class UkrainianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'січень',
    'лютий',
    'березень',
    'квітень',
    'травень',
    'червень',
    'липень',
    'серпень',
    'вересень',
    'жовтень',
    'листопад',
    'грудень',
  ];
  @override
  List<String> get monthNamesShort => const [
    'січ',
    'лют',
    'бер',
    'квіт',
    'трав',
    'чер',
    'лип',
    'серп',
    'вер',
    'жовт',
    'лист',
    'груд',
  ];
  @override
  List<String> get weekdayNames => const [
    'понеділок',
    'вівторок',
    'середа',
    'четвер',
    'п’ятниця',
    'субота',
    'неділя',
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
  String get trashTitle => 'Кошик';
  @override
  String get trashOpenTitle => 'Відкрити кошик';
  @override
  String get trashUseTitle => 'Використовувати кошик';
  @override
  String get trashSubtitle => 'Якщо вимкнено, видалення остаточне';
  @override
  String get trashAutoEmptyTitle => 'Автоочищення кошика';
  @override
  String get trashAutoEmptySubtitle =>
      'Старіші видалення зникають назавжди під час відкриття бібліотеки';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Ніколи'
      : switch ((days % 10, days % 100)) {
          (_, >= 11 && <= 14) => '$days днів',
          (1, _) => '$days день',
          (>= 2 && <= 4, _) => '$days дні',
          _ => '$days днів',
        };
  @override
  String get debugLogsTitle => 'Журнали налагодження';
  @override
  String get debugLogsSubtitle => 'Фіксує події програми в буфері пам’яті';
  @override
  String get lineNumbersTitle => 'Номери рядків';
  @override
  String get lineNumbersSubtitle =>
      'Показує стовпчик номерів рядків у редакторі';
  @override
  String get readableLineLengthTitle => 'Зручна довжина рядка';
  @override
  String get readableLineLengthSubtitle =>
      'Тримати текст нотатки в центрованій колонці замість усієї ширини вікна';
  @override
  String get noteColumnWidthTitle => 'Ширина колонки';
  @override
  String get noteColumnWidthSubtitle => 'Ширина колонки нотатки; 100% — типова';
  @override
  String get keyboardOnOpenTitle => 'Клавіатура при відкритті';
  @override
  String get keyboardOnOpenSubtitle =>
      'Показує клавіатуру, щойно відкривається нотатка. Якщо вимкнено — після '
      'першого дотику.';
  @override
  String get editorKindSource => 'Markdown-джерело';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Текст із його символами, як-от # і **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Форматований текст, редагується на місці';
  @override
  String get editorKindLastOn =>
      'Принаймні один редактор має залишатися ввімкненим';
  @override
  String get settingsFolderToCreate => 'створити';
  @override
  String get settingsFolderOnUse =>
      'Папка, якої немає, створюється, коли вперше знадобиться.';
  @override
  String get settingsFolderIsFile => 'Є файл із такою назвою';
  @override
  String get settingsFolderUnreadable => 'Не вдається прочитати';
  @override
  String get settingsSearchHint => 'Пошук налаштувань';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 налаштування знайдено' : '$count налаштувань знайдено';
  @override
  String get settingsSearchNothing =>
      'Немає налаштування з такою назвою. Спробуйте коротше слово або '
      'відкрийте:';
  @override
  String get settingsSearchFeaturesHint => 'Усе, що можна увімкнути';
  @override
  String get settingsWordsThemes =>
      'темний, світлий, темна тема, нічний режим, ніч, кольори';
  @override
  String get settingsWordsTextSize =>
      'великий текст, дрібний текст, масштаб, збільшити, більші літери';
  @override
  String get settingsWordsSpelling =>
      'орфографія, правопис, помилки, одруки, червоне підкреслення';
  @override
  String get settingsWordsSync =>
      'резервна копія, хмара, пароль, обліковий запис, інші пристрої';
  @override
  String get settingsWordsShortcuts =>
      'клавіші, гарячі клавіші, сполучення клавіш, клавіатура';
  @override
  String get settingsWordsFolders =>
      'шлях, розташування, де зберігаються файли';
  @override
  String get settingsWordsClock => 'годинник, година';
  @override
  String get settingsWordsTray => 'згорнути, тло, фон, значок, кнопка закриття';
  @override
  String get settingsWordsFeatures =>
      'готовий набір, увімкнути, вимкнути, приховати, спростити';
  @override
  String get settingsWordsAbout =>
      'про програму, версія, інформація, довідка, повідомити про проблему';
  @override
  String get settingsWordsProperties => 'метадані, заголовок, поля';
  @override
  String get settingsWordsOcr => 'сканувати, фото, текст із зображень';
  @override
  String get settingsWordsTranscription =>
      'голос, диктування, мовлення в текст, запис';
  @override
  String get settingsWordsTrash => 'відновити, видалені нотатки, старі версії';
  @override
  String get settingsWordsReminders => 'сповіщення, попередження, будильник';
  @override
  String get settingsWordsNavigation =>
      'нижня панель, вкладки, меню, початкова сторінка';
  @override
  String get settingsWordsStudy =>
      'картки, інтервальне повторення, колоди, повторення';
  @override
  String get settingsWordsIndex =>
      'виправити, відсутні нотатки, пошук не знаходить';
  @override
  String get settingsWordsDictionaries =>
      'значення, визначення, знайти слово, словниковий запас';
  @override
  String get settingsToggleOn => 'Увімк.';
  @override
  String get settingsToggleOff => 'Вимк.';
  @override
  String settingTurnOnFirst(String setting) => 'Спершу ввімкніть «$setting»';
  @override
  String get switchToWysiwygTooltip => 'Перемкнути на WYSIWYG-редактор';
  @override
  String get switchToSourceTooltip => 'Перемкнути на Markdown-джерело';
  @override
  String get switchToSourceLabel => 'Джерело';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Вигляд і читання';
  @override
  String get settingsSectionEditor => 'Редактор';
  @override
  String get settingsEditorLook => 'Вигляд редактора';
  @override
  String get settingsEditorTidy => 'Упорядкування Markdown';
  @override
  String get settingsSectionReminders => 'Нагадування';
  @override
  String get keyboardShortcutsTitle => 'Комбінації клавіш';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Бібліотека $name';
  @override
  String get settingsGroupLibraryHint =>
      'застосовується лише до цієї бібліотеки';
  @override
  String get settingsGroupAppHint => 'застосовується до всіх бібліотек';
  @override
  String get settingsAreaGeneral => 'Загальні';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Мова, область сповіщень, оновлення' : 'Мова, оновлення';
  @override
  String get settingsAreaHelp => 'Довідка та інфо';
  @override
  String get settingsHelpHint =>
      'Команди, шпаргалка з Markdown, журнал змін, діагностика';
  @override
  String get settingsAppearanceHint => 'Текст, книги, комікси';
  @override
  String get settingsSectionDiagnostics => 'Діагностика';
  @override
  String get settingsAreaJournal => 'Щоденник і календар';
  @override
  String get settingsJournalHint => 'Записи, події, нагадування';
  @override
  String get settingsAreaIndex => 'Індекс і пошук';
  @override
  String get settingsIndexHint => 'PDF і книги, відновлення індексу';
  @override
  String get settingsSectionSearchMisses => 'Якщо пошук не знаходить нотатку';
  @override
  String get reindexSubtitle =>
      'Знову читає нотатки з диска. Спершу спробуйте це.';
  @override
  String get rebuildIndexSubtitle => 'Починає з нуля. Нотатки не змінюються.';
  @override
  String get settingsAreaTransfer => 'Імпорт, перетворення, експорт';
  @override
  String get settingsSectionImport => 'Імпорт';
  @override
  String get settingsSectionConvert => 'Перетворення';
  @override
  String get settingsSectionCalendars => 'Календарі';
  @override
  String get settingsScopeDevice => 'лише на цьому пристрої';
  @override
  String get settingsScopeLibrary => 'для цієї бібліотеки, на всіх пристроях';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Папки та шляхи';
  @override
  String get settingsAreaTrashHistory => 'Кошик і хронологія';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Потрібна підключена фізична клавіатура';
  @override
  String get settingsSectionUpdates => 'Оновлення';
  @override
  String get autoUpdateTitle => 'Автоматичні оновлення';
  @override
  String get autoUpdateSubtitle =>
      'Перевіряти GitHub Releases під час запуску та кожні 6 годин';
  @override
  String get checkForUpdatesTitle => 'Перевірити оновлення';
  @override
  String updateAvailableMessage(Object version) =>
      'Доступна версія Niman $version';
  @override
  String get updateUpToDate => 'У вас остання версія Niman';
  @override
  String get updateNoneFound => 'Нової версії ще не знайдено';
  @override
  String get updateCheckFailed => 'Не вдалося перевірити оновлення';
  @override
  String get updateInstallerStarted => 'Інсталятор запущено';
  @override
  String updateDownloading(Object percent) => 'Завантаження… $percent%';
  @override
  String get updateLater => 'Пізніше';
  @override
  String get updateInstallPermissionTitle => 'Дозвольте встановити оновлення';
  @override
  String get updateInstallPermissionBody =>
      'Android один раз питає, перш ніж Niman зможе встановлювати власні '
      'оновлення. Увімкніть «Дозволити з цього джерела» для Niman і '
      'поверніться: встановлення продовжиться.';
  @override
  String get updateOpenSettings => 'Відкрити налаштування';
  @override
  String get updateInstallerFailed => 'Не вдалося відкрити інсталятор';
  @override
  String get updateInstallPermissionMissing =>
      'Оновлення не можна встановити, доки Niman не має дозволу '
      'встановлювати застосунки. Завантажений файл збережено: '
      '«Завантажити» встановить його без повторного завантаження.';
  @override
  String get updateReleasePage => 'Сторінка випуску';
  @override
  String get updateTestingBuild =>
      'Тестові збірки не оновлюються самі: наступну встановіть вручну.';
  @override
  String get updateFromAppStore => 'App Store оновлює Niman.';
  @override
  String get updateFromReleasePage =>
      "На комп'ютері Niman не оновлюється сам: завантажте нову версію з "
      'GitHub і встановіть її так само, як цю.';
  @override
  String get settingsSpellCheckTitle => 'Перевірка орфографії';
  @override
  String get settingsSpellCheckSubtitle =>
      'Підсвічує орфографічні помилки під час введення.';
  @override
  String get spellCheckDictionaryTitle => 'Словник';
  @override
  String get spellCheckDictionarySystem => 'Системний за замовчуванням';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Вибір словників';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Оберіть усі мови, якими написана бібліотека. Слово проходить, якщо '
      'його впізнає хоча б один обраний словник; без вибору — мова системи.';
  @override
  String get spellCheckNoDictionaries => 'Словники не знайдено в цій системі.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Перевірка орфографії';
  @override
  String get spellCheckTitle => 'Орфографія';
  @override
  String get spellCheckEmpty => 'Орфографічних помилок немає.';
  @override
  String get spellLanguageLabel => 'Мова нотатки';
  @override
  String get spellLanguageAuto => 'Мови бібліотеки';
  @override
  String get spellLanguageMissing =>
      'Немає словника для цієї мови: нотатку не перевіряють.';
  @override
  String get spellCheckUnavailable => 'hunspell не встановлено в цій системі.';
  @override
  String get spellCheckNoSuggestions => 'Немає пропозицій';
  @override
  String spellCheckCount(int count) => '$count для перегляду';
  @override
  String spellCheckLine(int line) => 'рядок $line';
  @override
  String get addWordToDictionary => 'Додати до словника';
  @override
  String get spellCheckIgnore => 'Ігнорувати';

  @override
  String indentWidthValue(int spaces) => '$spaces проміжки';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Світлість';
  @override
  String get themeBrightnessSubtitle =>
      'Світла, темна або налаштування пристрою';
  @override
  String get themeBrightnessSystem => 'Система';
  @override
  String get themeBrightnessDay => 'Світла';
  @override
  String get themeBrightnessNight => 'Темна';
  @override
  String get themeTitle => 'Тема';
  @override
  String get themePaletteSystem => 'Система';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Теми';
  @override
  String get themesInUse => 'Використовується';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Нова тема';
  @override
  String get themeNewName => 'Назва';
  @override
  String get themeNewStartFrom => 'Почати з';
  @override
  String get themeNewRandom => 'Випадкові кольори';
  @override
  String get themeNameTaken => 'Тема з такою назвою вже є';
  @override
  String themeDeleteBody(String name) =>
      'Видалити «$name»? Його кольори зникнуть назавжди.';
  @override
  String get themeDuplicate => 'Дублювати';
  @override
  String get themeMenuTooltip => 'Дії з темою';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Редагувати';
  @override
  String get themeEditorTitle => 'Редагувати тему';
  @override
  String get themeEditorChrome => 'Інтерфейс';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Списки завдань (todo.txt)';
  @override
  String get themeEditorCalendar => 'Календар';
  @override
  String get calendarNewEvent => 'Нова подія';
  @override
  String get calendarAdd => 'Додати';
  @override
  String get calendarEndOptional => 'Кінець (необов’язково)';
  @override
  String get calendarRemindMe => 'Нагадати';
  @override
  String calendarRemindBefore(int minutes) => '$minutes хв. раніше';
  @override
  String get calendarLinePreview => 'Рядок, як він буде записаний';
  @override
  String get calendarAddEvent => 'Додати подію';
  @override
  String get calendarOpenInFile => 'Відкрити у calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Нагадування о $time';
  @override
  String get calendarEndsNever => 'Ніколи не завершується';
  @override
  String calendarEndsOn(String date) => 'Завершується $date';
  @override
  String get calendarSkipAction => 'Пропустити';
  @override
  String get calendarScopeEditTitle => 'Редагувати подію, що повторюється';
  @override
  String get calendarScopeDeleteTitle => 'Видалити подію, що повторюється';
  @override
  String get calendarScopeThis => 'Ця подія';
  @override
  String get calendarScopeFollowing => 'Ця й наступні події';
  @override
  String get calendarScopeAll => 'Усі події';
  @override
  String get calendarEventDay => 'День';
  @override
  String get journalCalendarTitle => 'Календар';
  @override
  String get journalCalendarNewTabTitle => 'Відкривати записи в новій вкладці';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Запис, відкритий із календаря, отримує власну вкладку, а не '
      'займає місце відкритої нотатки. На телефоні всі нотатки й так '
      'залишаються відкритими.';
  @override
  String get journalEventTimesTitle => 'Час подій';
  @override
  String get journalEventTimesSubtitle =>
      'Як записано у файлі або як годинник у вашому поясі';
  @override
  String get journalEventTimesWritten => 'Як записано';
  @override
  String get journalEventTimesClock => 'Годинник';
  @override
  String get themeEditorRolesHint =>
      'Кожен колір названо так, як у файлі експорту';
  @override
  String get themeEditorDiscardTitle => 'Скасувати зміни';
  @override
  String get themeEditorDiscardBody => 'Кольори, які ви змінили, не збережено';
  @override
  String get themeEditorDiscard => 'Скасувати';
  @override
  String get themeEditorBadColor => 'Використайте #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Експортувати';
  @override
  String themeExportDone(String where) => 'Тему експортовано до $where';
  @override
  String themeFileFailed(String error) => 'Тему не вдалося перенести: $error';
  @override
  String get themeImport => 'Імпортувати';
  @override
  String get themeImportInvalid => 'Цей файл не є темою Niman';
  @override
  String themeImportVersion(int version) =>
      'Ця тема з новішого Niman (версія $version)';
  @override
  String themeImportBadRole(String role) => 'Файл не дає кольору для «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Розмір тексту інтерфейсу';
  @override
  String get uiTextScaleSubtitle =>
      'Дерево, вкладки та діалоги; над налаштуванням системи';
  @override
  String get noteTextScaleTitle => 'Розмір тексту нотаток';
  @override
  String get noteTextScaleSubtitle =>
      'Редактор і перегляд завжди синхронізовані';
  @override
  String get sourceFontTitle => 'Шрифт редактора вихідного тексту';
  @override
  String get sourceFontSubtitle =>
      'Гарнітура, якою набрано панель вихідного тексту; перегляд зберігає '
      'власну гарнітуру нотатки';
  @override
  String get sourceFontMonospace => 'Одноширинний';
  @override
  String get sourceFontSansSerif => 'Без засічок';
  @override
  String get sourceFontSerif => 'Із засічками';
  @override
  String get epubLookTitle => 'Вигляд книжок';
  @override
  String get epubLookSubtitle =>
      'Тема, шрифт і розмір тексту книжок EPUB, окремо від нотаток';
  @override
  String get epubSameAsApp => 'Як у застосунку';
  @override
  String get epubFontTitle => 'Шрифт';
  @override
  String get epubFontSerif => 'Із засічками';
  @override
  String get epubFontSans => 'Без засічок';
  @override
  String get epubFontMono => 'Моноширинний';
  @override
  String get epubTextSizeTitle => 'Розмір тексту';
  @override
  String get epubScopeThis => 'Ця книга';
  @override
  String get epubScopeAll => 'Усі книги';
  @override
  String get epubScopeThisHint => 'Змінене тут стосується лише цієї книги';
  @override
  String get epubScopeAllHint => 'Для книг без власних налаштувань';
  @override
  String get epubUseSharedLook => 'Використати значення всіх книг';
  @override
  String get epubThemeForAll => 'Ця вкладка стосується всіх книг';
  @override
  String get epubTwoPagesTitle => 'Дві сторінки на широкому екрані';
  @override
  String get epubHyphenateTitle => 'Перенесення слів';
  @override
  String get epubHyphenateMissing => 'Немає для мови цієї книги';
  @override
  String get epubIndentTitle => 'Відступ першого рядка';
  @override
  String get epubWeightTitle => 'Товщина тексту';
  @override
  String get epubWeightOnlyLiterata => 'Лише з Literata';
  @override
  String get epubTabText => 'Текст';
  @override
  String get epubTabParagraphs => 'Абзаци';
  @override
  String get epubTabPage => 'Сторінка';
  @override
  String get epubLetterSpacingTitle => 'Проміжок між літерами';
  @override
  String get epubWordSpacingTitle => 'Проміжок між словами';
  @override
  String get epubLineSpacingTitle => 'Міжрядковий інтервал';
  @override
  String get epubParagraphSpacingTitle => 'Проміжок між абзацами';
  @override
  String get epubMarginTitle => 'Поля';
  @override
  String get epubColumnAsNotes => 'Як у нотатках';
  @override
  String get epubJustifyTitle => 'Вирівнювання за шириною';
  @override
  String get epubSpacingNone => 'Немає';
  @override
  String get epubResetTab => 'Скинути цю вкладку';
  @override
  String get epubColumnFull => 'Текст уже займає весь екран';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % книги · розділ $chapter з $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Розділ ≈ $chapter · Книга ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes хв' : '$hours год $minutes хв';
  @override
  String get epubProgressShowBook => 'Показати поступ у книзі';
  @override
  String get epubProgressShowTime => 'Показати час, що лишився';
  @override
  String get epubProgressShowChapter => 'Показати поступ у розділі';
  @override
  String get epubMoreTooltip => 'Більше для цієї книги';

  @override
  String get epubEditAction => 'Редагувати текст';

  @override
  String get epubEditFromHere => 'Редагувати звідси';

  @override
  String get epubEditPreviousChapter => 'Попередній розділ';

  @override
  String get epubEditNextChapter => 'Наступний розділ';

  @override
  String get epubEditChecking => 'Перевіряється, чи можна редагувати цю книгу…';

  @override
  String get epubEditNeedsLibrary =>
      'Додайте книгу до бібліотеки, щоб її редагувати.';

  @override
  String get epubEditProtected =>
      'Ця книга захищена (DRM): її не можна редагувати.';

  @override
  String get epubEditSigned =>
      'Цю книгу підписано видавцем: зміна пошкодила б підпис.';

  @override
  String get epubEditUnsupportedZip =>
      'Файл цієї книги побудовано так, що його не можна безпечно переписати.';

  @override
  String get epubEditNotABook => 'Цей файл не є книгою EPUB.';

  @override
  String get epubEditUnreadable =>
      'Цю книгу не вдалося прочитати для перевірки.';

  @override
  String epubEditLocked(String reason) => 'Лише для читання: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Цей розділ не можна редагувати: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Немає змін'
      : count % 10 == 1 && count % 100 != 11
      ? 'Змінено: $count абзац'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Змінено: $count абзаци'
      : 'Змінено: $count абзаців';

  @override
  String get epubEditDraftKept => 'Чернетку збережено на цьому пристрої';

  @override
  String epubEditStrip(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Потрібно зберегти: $count абзац'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Потрібно зберегти: $count абзаци'
      : 'Потрібно зберегти: $count абзаців';

  @override
  String get epubEditStripMerged =>
      'Книга змінилася після того, як ви написали ці зміни. Їх застосовано '
      'знову там, де текст однаковий.';

  @override
  String get epubEditContinue => 'Продовжити редагування';

  @override
  String get epubEditDiscard => 'Скасувати';

  @override
  String get epubEditDiscardTitle => 'Скасувати зміни?';

  @override
  String get epubEditDiscardBody =>
      'Незбережені зміни в цій книзі буде втрачено. Це не можна скасувати.';

  @override
  String epubEditUnplacedBanner(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Не вдалося розмістити у зміненій книзі: $count ваш абзац'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Не вдалося розмістити у зміненій книзі: $count ваші абзаци'
      : 'Не вдалося розмістити у зміненій книзі: $count ваших абзаців';

  @override
  String get epubEditShow => 'Показати';

  @override
  String get epubEditUnplacedTitle => 'Абзаци, які не вдалося розмістити';

  @override
  String get epubEditUnplacedBody =>
      'Книга змінилася після того, як ви їх написали. Вони зберігаються тут, '
      'доки ви не поставите їх на місце або не закриєте.';

  @override
  String get epubEditCopy => 'Копіювати';

  @override
  String get epubEditDismiss => 'Закрити';

  @override
  String get epubEditBookChanged =>
      'Книга змінилася на диску після відкриття. Її читають знову.';

  @override
  String get epubEditLoadFailed =>
      'Цей розділ не вдалося відкрити для редагування.';

  @override
  String epubEditEditorLabel(String chapter) => 'Редагування: $chapter';

  @override
  String get epubEditLineBreak => 'Розрив рядка в абзаці';

  @override
  String get epubEditNewParagraph => 'Новий абзац';

  @override
  String get epubEditLeaveTitle => 'Вийти з незбереженими змінами?';

  @override
  String get epubEditLeaveBody =>
      'Ваші зміни ще не збережено в книзі. Залиште їх чернеткою на цьому '
      'пристрої, щоб продовжити пізніше, або скасуйте їх: це не можна '
      'скасувати.';

  @override
  String get epubEditLeaveKeep => 'Залишити чернетку й вийти';

  @override
  String get epubEditPreviousChange => 'Попередня зміна';

  @override
  String get epubEditNextChange => 'Наступна зміна';

  @override
  String get epubEditNoChangeToShow =>
      'У тексті нічого показувати: решта змін — абзаци, які ви видалили.';

  @override
  String get epubEditReadTooltip =>
      'Назад до читання. Ваші зміни залишаться чернеткою на цьому пристрої.';

  @override
  String get epubEditSaveTooltip =>
      'Перегляньте зміни, а потім збережіть їх у книзі';

  @override
  String get epubEditCancelTooltip =>
      'Вийти з редактора. Якщо є зміни, ви самі вирішуєте, що з ними буде.';

  @override
  String get epubReplaceTitle => 'Замінити в книзі';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Результати: $hits · розділи: $chapters';

  @override
  String epubReplaceChosen(int count) => 'вибрано: $count';

  @override
  String get epubReplaceChooseAll => 'Вибрати всі результати';

  @override
  String get epubReplaceScope =>
      'Пошук ведеться в заголовках, абзацах, пунктах списків, цитатах і '
      'виносках, але не в таблицях і коді.';

  @override
  String epubReplaceButton(int count) => 'Замінити вибрані ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '«$before» стане «$after»';

  @override
  String epubReplaceDone(int count) => 'Замінено: $count.';

  @override
  String epubReplaceLeft(int count) => 'Не замінено: $count';

  @override
  String get epubReplaceWhyLocked => 'у тексті, який не можна редагувати';

  @override
  String get epubReplaceWhyChanged => 'текст тим часом змінився';

  @override
  String get epubReplaceWhyEmpties => 'від абзацу нічого не залишилося б';

  @override
  String get epubReplaceWhyLink => 'посилання залишилося б без тексту';

  @override
  String get epubReplaceWhyUnwritable => 'слова не можна туди записати';

  @override
  String get epubReplaceWhyUnopened => 'розділ не вдалося відкрити';

  @override
  String get epubLockBytes => 'його текст не можна записати назад байт у байт';

  @override
  String get epubLockNotXml => 'розділ не є правильно сформованим';

  @override
  String get epubLockNoBody => 'розділ не має основної частини';

  @override
  String get epubLockNotTraced => 'його місце в книзі не вдалося знайти';

  @override
  String get epubLockSeveralElements =>
      'він складається з кількох елементів книги';

  @override
  String get epubLockMergedCells => 'таблиця з об’єднаними клітинками';

  @override
  String get epubLockNestedTable => 'таблиця всередині таблиці';

  @override
  String get epubLockUnevenRows =>
      'таблиця, рядки якої мають різну кількість клітинок';

  @override
  String get epubLockSvg => 'векторний малюнок';

  @override
  String get epubLockFormula => 'формула';

  @override
  String get epubLockForeign =>
      'він містить елемент, який текст не може зберегти';

  @override
  String get epubLockMissingPicture => 'зображення, якого немає в книзі';

  @override
  String get epubLockCode => 'код';

  @override
  String get epubLockTerm => 'термін зі списку визначень';

  @override
  String get epubLockCallout => 'виділений блок або діаграма';

  @override
  String get epubLockTextAfterList => 'слова після вкладеного списку';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'блок HTML';

  @override
  String get epubLockLinkDefinition => 'визначення посилання';

  @override
  String get epubLockColumns => 'стовпці';

  @override
  String get epubLockAppBlock => 'блок, який книга не може містити';

  @override
  String get epubLockContents => 'зміст книги';

  @override
  String epubFailNotStorable(String what) =>
      'Книга не може зберегти це: $what.';

  @override
  String get epubFailNoteAdded =>
      'Виноску не можна додати: виноски розділу належать книзі.';

  @override
  String get epubFailNoteStillCited =>
      'Текст виноски вилучено, хоча розділ досі на неї посилається.';

  @override
  String get epubFailDanglingNote => 'Є посилання на виноску, якої не існує.';

  @override
  String get epubFailTableColumns =>
      'Стовпці таблиці не можна додавати чи вилучати.';

  @override
  String get epubFailTableAlignment =>
      'Стовпцям таблиці не можна задати вирівнювання.';

  @override
  String get epubFailTaskBox =>
      'Прапорець не можна додати до елемента списку чи зняти з нього.';

  @override
  String get epubFailKindChange =>
      'Блок не можна перетворити на блок цього виду.';

  @override
  String get epubFailNoPlace => 'У розділі немає місця для цього блоку.';

  @override
  String get epubFailFormatting =>
      'Форматування цього абзацу не можна змінити.';

  @override
  String get epubFailRunsMerge =>
      'Якщо це вилучити, текст з обох боків зіллється в один абзац.';

  @override
  String get epubFailItemShape =>
      'Елемент списку або виноска може містити лише один блок.';

  @override
  String get epubFailEmptyChapter => 'У розділі не лишилося б тексту.';

  @override
  String get epubFailUnreadable => 'Блок книги не вдалося безпечно прочитати.';

  @override
  String get epubFailMismatch =>
      'Розділ не прочитався б назад так, як його написано.';

  @override
  String get epubFailMalformed => 'Розділ не був би правильно сформованим.';

  @override
  String get epubEditElsewhere => 'Цю книгу редагують в іншому місці.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      count % 10 == 1 && count % 100 != 11
      ? 'У «$book» змінено: $count абзац'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'У «$book» змінено: $count абзаци'
      : 'У «$book» змінено: $count абзаців';

  @override
  String get epubReviewWorking => 'Читаються ваші зміни…';

  @override
  String get epubReviewKindChanged => 'Змінено';

  @override
  String get epubReviewKindReformatted => 'Змінено форматування';

  @override
  String get epubReviewKindAdded => 'Додано';

  @override
  String get epubReviewKindRemoved => 'Вилучено';

  @override
  String get epubReviewKindMoved => 'Переміщено';

  @override
  String get epubReviewBefore => 'До';

  @override
  String get epubReviewAfter => 'Після';

  @override
  String get epubReviewUndo => 'Скасувати цю зміну';

  @override
  String epubReviewHintFollow(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Оновлюється $count позначка у ваших нотатках'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Оновлюються $count позначки у ваших нотатках'
      : 'Оновлюється $count позначок у ваших нотатках';

  @override
  String epubReviewHintLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count позначка залишається у своїй нотатці, але в книзі для неї вже '
            'немає місця'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count позначки залишаються у своїх нотатках, але в книзі для них '
            'вже немає місця'
      : '$count позначок залишається у своїх нотатках, але в книзі для них '
            'вже немає місця';

  @override
  String epubReviewHighlights(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count виділення йде за текстом'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count виділення йдуть за текстом'
      : '$count виділень іде за текстом';

  @override
  String epubReviewAnnotations(int count) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count анотація йде за текстом'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count анотації йдуть за текстом'
      : '$count анотацій іде за текстом';

  @override
  String epubReviewBookmarks(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count закладка йде за текстом'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count закладки йдуть за текстом'
      : '$count закладок іде за текстом';

  @override
  String epubReviewLinks(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Оновлюється $count посилання на цю книгу'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Оновлюються $count посилання на цю книгу'
      : 'Оновлюється $count посилань на цю книгу';

  @override
  String epubReviewLost(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count уривок більше не має місця в книзі. Його виділення '
            'залишається в нотатці.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count уривки більше не мають місця в книзі. Їхні виділення '
            'залишаються в нотатках.'
      : '$count уривків більше не мають місця в книзі. Їхні виділення '
            'залишаються в нотатках.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: «$quote»';

  @override
  String epubReviewQuotesKept(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count цитату, яку ви змінили в нотатках, залишено як є.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count цитати, які ви змінили в нотатках, залишено як є.'
      : '$count цитат, які ви змінили в нотатках, залишено як є.';

  @override
  String epubReviewUnread(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count нотатку не вдалося прочитати. Під час збереження буде ще одна '
            'спроба.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count нотатки не вдалося прочитати. Під час збереження буде ще одна '
            'спроба.'
      : '$count нотаток не вдалося прочитати. Під час збереження буде ще одна '
            'спроба.';

  @override
  String get epubReviewTrash =>
      'Книга в колишньому вигляді потрапляє до кошика, звідки її можна '
      'відновити.';

  @override
  String epubReviewSyncSize(String size) =>
      'Синхронізація знову надішле весь файл ($size).';

  @override
  String get epubReviewNoTrash =>
      'Кошик вимкнено: повернутися до книги в колишньому вигляді не вийде.';

  @override
  String get epubReviewNoTrashConfirm => 'Зберегти без шляху назад';

  @override
  String get epubReviewCannot => 'Цей абзац не можна записати';

  @override
  String get epubReviewGoTo => 'Перейти до абзацу';

  @override
  String get epubReviewSave => 'Зберегти в книзі';

  @override
  String get epubReviewDiscardAll => 'Скасувати все';

  @override
  String get epubReviewKeepWriting => 'Писати далі';

  @override
  String get epubCoverMenu => 'Установити обкладинку…';

  @override
  String get epubCoverTitle => 'Установити обкладинку';

  @override
  String get epubCoverCurrent => 'Поточна обкладинка';

  @override
  String get epubCoverNew => 'Нова обкладинка';

  @override
  String get epubCoverChoose => 'Вибрати зображення…';

  @override
  String get epubCoverFromLibrary => 'З бібліотеки…';

  @override
  String get epubCoverPaste => 'Вставити зображення';

  @override
  String get epubCoverLink => 'Адреса зображення';

  @override
  String get epubCoverClipboardEmpty => 'У буфері обміну немає зображення.';

  @override
  String get epubCoverNotAPicture =>
      'Це не зображення, яке Niman може прочитати.';

  @override
  String get epubCoverTooLarge => 'Це зображення завелике.';

  @override
  String get epubRewriteUnsaved =>
      'Цю книгу редагують, або вона має незбережені зміни. Збережіть чи '
      'скасуйте їх, а потім спробуйте ще раз.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Тим часом книга змінилася на диску, і нічого не було записано. '
      'Спробуйте ще раз.';

  @override
  String get epubCoverSet => 'Обкладинку встановлено.';

  @override
  String get epubCoverSetTrash =>
      'Обкладинку встановлено. Книга в колишньому вигляді в кошику.';

  @override
  String get epubDetailsMenu => 'Змінити відомості…';

  @override
  String get epubDetailsTitle => 'Змінити відомості';

  @override
  String get epubDetailsTitleMissing => 'Книзі потрібна назва.';

  @override
  String get epubDetailsAddAuthor => 'Додати автора';

  @override
  String get epubDetailsSortedAs => 'Упорядкувати як';

  @override
  String get epubDetailsNumber => 'Номер';

  @override
  String get epubDetailsNumberWrong => 'Напишіть число, наприклад 3 або 2.5.';

  @override
  String get epubDetailsYear => 'Рік';

  @override
  String get epubDetailsYearWrong => 'Напишіть рік цифрами, наприклад 1923.';

  @override
  String get epubDetailsPublisher => 'Видавець';

  @override
  String get epubDetailsLanguageWrong =>
      'Напишіть код мови, наприклад uk, en або pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Ідентифікатор: $id';

  @override
  String get epubDetailsSubjects => 'Теми';

  @override
  String get epubDetailsAddSubject => 'Додати тему';

  @override
  String get epubDetailsDescriptionNote =>
      'Цей опис має форматування, яке зникне, якщо його змінити.';

  @override
  String get epubDetailsSavedTrash =>
      'Збережено в книзі. Книга в колишньому вигляді в кошику.';

  @override
  String get epubContentsDamaged =>
      'Зміст цієї книги міститься у файлі з помилками, тож змінити його не '
      'можна.';

  @override
  String get epubContentsEdit => 'Змінити зміст';

  @override
  String get epubContentsNone => 'У цій книзі немає змісту.';

  @override
  String get epubContentsAddHere => 'Додати пункт тут';

  @override
  String get epubContentsFind => 'Знайти заголовки в тексті';

  @override
  String get epubContentsNoHeadings =>
      'У тексті немає заголовків, яких ще немає у змісті.';

  @override
  String get epubContentsNote =>
      'Вилучення пункту не вилучає розділ: текст, виділення й посилання '
      'лишаються на місці.';

  @override
  String get epubContentsNotShown =>
      'Не показується під час читання: немає назви або немає чого відкрити.';

  @override
  String get epubContentsFromText => 'З тексту';

  @override
  String get epubContentsDiffers =>
      'У цій книзі два змісти, для новіших і для старіших читалок, і вони '
      'різні. Після збереження вони стануть однаковими.';

  @override
  String get epubContentsOnlyStart =>
      'У цьому розділі нічого не можна позначити, тож пункт відкривається на '
      'його початку.';

  @override
  String get epubContentsEmpty => 'У змісті має бути принаймні один пункт.';

  @override
  String epubContentsLevel(int level) => 'Рівень $level';

  @override
  String get shelfDescriptionMore => 'Показати більше';

  @override
  String get shelfDescriptionLess => 'Показати менше';

  @override
  String get epubReviewUnplacedNote =>
      'Не розміщено: залишається у вашій чернетці';

  @override
  String get epubReviewEmpty => 'Немає чого зберігати.';

  @override
  String get epubReviewBroken => 'Зміни не вдалося переглянути.';

  @override
  String get epubReviewBrokenChanged =>
      'Книга змінилася на диску. Поверніться до редактора: книгу буде '
      'прочитано знову.';

  @override
  String get epubSaving => 'Збереження…';

  @override
  String get epubSaved => 'Збережено в книзі.';

  @override
  String get epubSaveChanged =>
      'Книга змінилася на диску, поки ви писали. Ваші зміни застосовано до її '
      'нового тексту: перегляньте їх і збережіть знову.';

  @override
  String get epubSaveUnverified =>
      'Нова книга не збіглася зі старою, тому нічого не змінено.';

  @override
  String get epubSaveRefused =>
      'Цю книгу більше не можна редагувати, тому нічого не змінено.';

  @override
  String get epubSaveUnwritable =>
      'Книгу не вдалося записати: немає місця або дозволу. Нічого не змінено.';

  @override
  String get epubSaveStale =>
      'Текст змінився під час перевірки змін. Перегляньте їх і збережіть '
      'знову.';

  @override
  String epubSavedNotesFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Книгу збережено, але $count нотатку не вдалося оновити.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Книгу збережено, але $count нотатки не вдалося оновити.'
      : 'Книгу збережено, але $count нотаток не вдалося оновити.';

  @override
  String get epubSaveTryAgain => 'Спробувати знову';

  @override
  String get epubSaveUnexpected =>
      'Книгу не вдалося зберегти. Нічого не змінено; подробиці в журналі.';

  @override
  String get epubShowControlsHint => 'Показати елементи керування';
  @override
  String get epubStatusClockTitle => 'Час на весь екран';
  @override
  String get epubStatusBatteryTitle => 'Батарея на весь екран';
  @override
  String get epubStatusSubtitle => 'Під час читання книги на весь екран';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Читати вголос';
  @override
  String get readAloudFromHere => 'Читати вголос звідси';
  @override
  String get readAloudStop => 'Зупинити читання';
  @override
  String get readAloudPrevious => 'Попередній абзац';
  @override
  String get readAloudNext => 'Наступний абзац';
  @override
  String get readAloudPause => 'Пауза';
  @override
  String get readAloudResume => 'Продовжити';
  @override
  String readAloudSpeed(String speed) => 'Швидкість $speed';
  @override
  String get readAloudSpeedTitle => 'Швидкість';
  @override
  String get readAloudVoice => 'Голос';
  @override
  String get readAloudVoiceTitle => 'Голос і швидкість';
  @override
  String readAloudVoiceNumber(int n) => 'Голос $n';
  @override
  String get readAloudDefault => 'Типовий голос';
  @override
  String get readAloudLanguage => 'Мова';
  @override
  String get readAloudFromBook => 'з книги';
  @override
  String get readAloudOnDevice => 'на пристрої';
  @override
  String get readAloudNeedsNetwork => 'потрібна мережа';
  @override
  String readAloudListen(String voice) => 'Прослухати: $voice';
  @override
  String get readAloudSettings => 'Налаштування синтезу мовлення';
  @override
  String get readAloudBackToVoice => 'Назад до голосу';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · абзац $paragraph з $paragraphs';
  @override
  String get readAloudPaused => 'Призупинено';
  @override
  String get readAloudDeviceVoice => 'голос пристрою';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Немає голосу для мови: $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ця книга мовою $language, але на пристрої немає голосу для неї. Ви '
      'можете встановити його в системних налаштуваннях синтезу мовлення або '
      'читати книгу типовим голосом.';
  @override
  String get readAloudUseDefault => 'Використати типовий голос';
  @override
  String get readAloudInstallVoice => 'Установити голос';
  @override
  String get readAloudSample => 'Ось так читає цей голос.';
  @override
  String get readAloudChannel => 'Читання вголос';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Формат посилання';
  @override
  String get linkTypeSubtitle => 'Що кнопка посилання вставляє в редактор';
  @override
  String get linkTypeWikilink => 'Вікіпосилання';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Оновлювати посилання після перейменування або переміщення';
  @override
  String get linkUpdateSubtitle =>
      'Що відбувається з посиланнями на нотатку чи теку, яку перейменовано '
      'або переміщено';
  @override
  String get linkUpdateAutomatic => 'Автоматично';
  @override
  String get linkUpdateAsk => 'Питати щоразу';
  @override
  String get linkUpdateNever => 'Ніколи';
  @override
  String get linkUpdateAskTitle => 'Оновити посилання?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Нотатки з посиланнями на переміщене: $notes. Оновити їхні посилання?';
  @override
  String get linkUpdateConfirm => 'Оновити';
  @override
  String get linkUpdateKeep => 'Залишити як є';
  @override
  String get newItemLocationTitle => 'Нові нотатки й папки створюються в';
  @override
  String get newItemLocationRoot => 'Корень бібліотеки';
  @override
  String get newItemLocationOpenNote => 'Папка відкритої нотатки';
  @override
  String get indentWidthTitle => 'Ширина відступу';
  @override
  String get indentWidthSubtitle =>
      'Кількість проміжків, що додається на кожен рівень відступу в '
      'редакторі';
  @override
  String get languageTitle => 'Мова';
  @override
  String get languageSubtitle => 'Мова самої програми';
  @override
  String get languageSystem => 'Система';
  @override
  String get weekStartTitle => 'Перший день тижня';
  @override
  String get weekStartSubtitle =>
      'З якого дня календарі починають тиждень. Типово системний; день, '
      'вибраний тут, діє на кожному пристрої бібліотеки.';
  @override
  String get weekStartSystem => 'Система';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Додати елемент';
  @override
  String get listAddTooltip => 'Додати елемент';
  @override
  String get listEmpty => 'Елементів ще немає';
  @override
  String get listDragHandleLabel => 'Змінити порядок елементів';
  @override
  String get shoppingListName => 'Список покупок';
  @override
  String get checklistName => 'Контрольний список';
  @override
  String get shoppingQuantityLabel => 'Кількість';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Записів ще немає';
  @override
  String get audioRecord => 'Записати';
  @override
  String get audioStop => 'Зупинити';
  @override
  String get audioPlay => 'Відтворити';
  @override
  String get audioDelete => 'Видалити запис';
  @override
  String get audioImport => 'Імпортувати аудіофайл';
  @override
  String get audioRecording => 'Триває запис…';
  @override
  String get audioPermissionDenied =>
      'Немає дозволу на мікрофон — він потрібен для запису.';
  @override
  String get newAudioNoteTitle => 'Нова голосова нотатка';
  @override
  String get newAudioNoteDefault => 'Мій запис';
  @override
  String get showAudioTooltip => 'Показати записи';
  @override
  String get audioMessageHint => 'Напишіть нотатку…';
  @override
  String get audioSend => 'Надіслати';
  @override
  String get audioRename => 'Перейменувати запис';
  @override
  String get audioDescriptionHint => 'Опишіть цей запис…';
  @override
  String get audioEditDescription => 'Редагувати опис';
  @override
  String get audioCopyDescription => 'Копіювати опис';
  @override
  String get audioDescriptionCopied => 'Опис скопійовано';
  @override
  String get audioDeleteNote => 'Видалити нотатку';
  @override
  String get audioEditNote => 'Редагувати нотатку';
  @override
  String get audioPause => 'Пауза';
  @override
  String get audioSpeed => 'Швидкість відтворення';
  @override
  String get audioEditTitle => 'Редагувати назву';
  @override
  String get audioTitleHint => 'Назва цього запису…';
  @override
  String audioUntitled(int n) => 'Запис $n';
  @override
  String get audioMoreActions => 'Більше дій';
  @override
  String get audioDiscardRecording => 'Відкинути запис';
  @override
  String get audioPauseRecording => 'Призупинити запис';
  @override
  String get audioResumeRecording => 'Продовжити запис';
  @override
  String get audioRecordingPaused => 'Призупинено';
  @override
  String get audioSavingRecording => 'Збереження…';

  @override
  String get audioSlideUpToLock => 'Проведіть угору, щоб зафіксувати';
  @override
  String get audioPlayFailed => 'Не вдалося відтворити аудіо';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Швидка нотатка';
  @override
  String get trayOpen => 'Відкрити Niman';
  @override
  String get trayQuit => 'Вийти';
  @override
  String get closeToTrayTitle => 'Закривати в область повідомлень';
  @override
  String get closeToTraySubtitle =>
      '× вікна ховає Niman і залишає його працювати, тому нагадування й далі '
      'приходять. Вийти можна з меню значка.';
  @override
  String get shortcutNewTodo => 'Нове завдання';
  @override
  String get shortcutNewNote => 'Нова нотатка';
  @override
  String get shortcutNewList => 'Новий список';
  @override
  String get shortcutNewAudio => 'Нова голосова нотатка';
  @override
  String get shortcutToggleSidebar => 'Показати або приховати фільтр';
  @override
  String get shortcutCloseTab => 'Закрити поточну нотатку';
  @override
  String get shortcutReopenTab => 'Відкрити закриту вкладку знову';
  @override
  String get shortcutNextTab => 'Наступна відкрита нотатка';
  @override
  String get shortcutPreviousTab => 'Попередня відкрита нотатка';
  @override
  String get shortcutNoteBack => 'Назад';
  @override
  String get shortcutNoteForward => 'Вперед';
  @override
  String get shortcutEditorSection => 'У редакторі';
  @override
  String get shortcutFormatSection => 'Форматування';
  @override
  String get shortcutCursorSection => 'Курсор і виділення';
  @override
  String get cursorWordLeft => 'Слово ліворуч';
  @override
  String get cursorWordRight => 'Слово праворуч';
  @override
  String get cursorRowStart => 'Початок рядка на екрані';
  @override
  String get cursorRowEnd => 'Кінець рядка на екрані';
  @override
  String get cursorLineStart => 'Початок рядка';
  @override
  String get cursorLineEnd => 'Кінець рядка';
  @override
  String get cursorNoteStart => 'Початок нотатки';
  @override
  String get cursorNoteEnd => 'Кінець нотатки';
  @override
  String get cursorParagraphUp => 'Попередній абзац';
  @override
  String get cursorParagraphDown => 'Наступний абзац';
  @override
  String get cursorPageUp => 'Сторінка вгору';
  @override
  String get cursorPageDown => 'Сторінка вниз';
  @override
  String get cursorDeleteWordBefore => 'Видалити слово перед курсором';
  @override
  String get cursorDeleteWordAfter => 'Видалити слово після курсора';
  @override
  String get cursorDeleteToLineStart => 'Видалити до початку рядка';
  @override
  String get cursorDeleteToLineEnd => 'Видалити до кінця рядка';
  @override
  String cursorSelect(String what) => 'Виділити: $what';
  @override
  String get shortcutFind => 'Шукати';
  @override
  String get shortcutReplace => 'Знайти і замінити';
  @override
  String get shortcutSavingNote =>
      'Зміни зберігаються автоматично, тому комбінації для збереження '
      'немає.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Завантаження…';
  @override
  String get noteStatusSaving => 'Збереження…';
  @override
  String get noteStatusUnsaved => 'Не збережено';
  @override
  String get noteStatusSaved => 'Збережено';
  @override
  String get noteStatusError => 'Помилка';
  @override
  String get noteStatusSaveFailed => 'Не збережено · повторити';
  @override
  String get noteSaveFailedSnack =>
      'Нотатку не вдалося зберегти. Niman спробує ще раз.';
  @override
  String get noteStatusGone => 'Немає на диску · зберегти знову';
  @override
  String get noteGoneSnack =>
      'Цієї нотатки більше немає на диску. Її текст збережено тут — '
      'торкніться статусу, щоб зберегти її знову.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Не вдалося зберегти «$name». Її текст збережено в пам’яті.';
  @override
  String get noteChangedOnDisk =>
      'Інша програма змінила цю нотатку. Ту версію збережено в історії.';
  @override
  String get noteNotText =>
      'Цей файл не є текстовою нотаткою, тож Niman не може показати його тут.';
  @override
  String get noteReadAsWindows1252 =>
      'Цей файл не в UTF-8, тому його прочитано як Windows-1252. Під час '
      'збереження його буде записано в UTF-8.';
  @override
  String get noteLoadFailed => 'Не вдалося відкрити цю нотатку.';
  @override
  String get noteLoadMissing => 'Файлу цієї нотатки більше немає на диску.';
  @override
  String get noteLoadDenied => 'Niman не має дозволу читати цю нотатку.';
  @override
  String get noteLoadLocked =>
      'Інша програма використовує цю нотатку. Спробуйте ще раз за мить.';
  @override
  String wordCount(int count) =>
      switch (count % 100 >= 11 && count % 100 <= 14 ? 0 : count % 10) {
        1 => '$count слово',
        >= 2 && <= 4 => '$count слова',
        _ => '$count слів',
      };
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Мета за словами: $count / $goal';
  @override
  String get outlineTooltip => 'Структура';
  @override
  String get outlineNoHeadings => 'Заголовків немає';
  @override
  String get outlineNoTitle => '(без заголовка)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Жирний';
  @override
  String get toolbarItalic => 'Курсив';
  @override
  String get toolbarStrikethrough => 'Закреслений';

  @override
  String get toolbarHighlight => 'Виділення';
  @override
  String get toolbarSuperscript => 'Верхній індекс';
  @override
  String get toolbarUnderline => 'Підкреслений';
  @override
  String get toolbarLink => 'Посилання';
  @override
  String get toolbarCode => 'Кодовий блок';
  @override
  String get toolbarImage => 'Вставити зображення';
  @override
  String get toolbarTable => 'Таблиця';

  @override
  String get toolbarColumns => 'Стовпці';

  @override
  String get columnsLeft => 'Лівий стовпець';

  @override
  String get columnsRight => 'Правий стовпець';
  @override
  String get tableRow => 'Рядок';
  @override
  String get tableColumn => 'Стовпець';
  @override
  String get tableAddRowAbove => 'Вставити рядок вище';
  @override
  String get tableAddRowBelow => 'Вставити рядок нижче';
  @override
  String get tableMoveRowUp => 'Перемістити рядок вгору';
  @override
  String get tableMoveRowDown => 'Перемістити рядок вниз';
  @override
  String get tableDuplicateRow => 'Дублювати рядок';
  @override
  String get tableDeleteRow => 'Видалити рядок';
  @override
  String get tableAddColumnLeft => 'Вставити стовпець ліворуч';
  @override
  String get tableAddColumnRight => 'Вставити стовпець праворуч';
  @override
  String get tableMoveColumnLeft => 'Перемістити стовпець ліворуч';
  @override
  String get tableMoveColumnRight => 'Перемістити стовпець праворуч';
  @override
  String get tableAlignLeft => 'Вирівняти ліворуч';
  @override
  String get tableAlignCenter => 'По центру';
  @override
  String get tableAlignRight => 'Вирівняти праворуч';
  @override
  String get tableDuplicateColumn => 'Дублювати стовпець';
  @override
  String get tableDeleteColumn => 'Видалити стовпець';
  @override
  String get tableSortAscending => 'Сортувати за стовпцем (А → Я)';
  @override
  String get tableSortDescending => 'Сортувати за стовпцем (Я → А)';
  @override
  String get tableAddRow => 'Додати рядок';
  @override
  String get tableAddColumn => 'Додати стовпець';
  @override
  String get cheatsheetTitle => 'Шпаргалка з Markdown';
  @override
  String get cheatsheetCopy => 'Копіювати';
  @override
  String get cheatsheetCopied => 'Скопійовано';
  @override
  String get copyCode => 'Копіювати код';
  @override
  String get codeCopied => 'Код скопійовано';
  @override
  String get cheatsheetInsert => 'Вставити в нотатку';
  @override
  String get cheatHeadings => 'Заголовки';
  @override
  String get cheatEmphasis => 'Жирний, курсив, закреслений';
  @override
  String get cheatHtmlFormats => 'Підкреслений, верхній індекс, нижній індекс';
  @override
  String get cheatLists => 'Списки';
  @override
  String get cheatChecklists => 'Контрольні списки';
  @override
  String get cheatQuotes => 'Цитати';

  @override
  String get cheatCallouts => 'Виділені блоки';
  @override
  String get cheatLinks => 'Посилання';
  @override
  String get cheatWikilinks => 'Посилання на нотатки';
  @override
  String get cheatEmbeds => 'Зображення та вбудовування';
  @override
  String get cheatTags => 'Теги';
  @override
  String get cheatInlineCode => 'Код у реченні';
  @override
  String get cheatCodeBlocks => 'Блоки коду';
  @override
  String get cheatMath => 'Математика';
  @override
  String get cheatTables => 'Таблиці';

  @override
  String get cheatColumns => 'Стовпці';
  @override
  String get cheatFootnotes => 'Виноски';
  @override
  String get cheatRule => 'Горизонтальна лінія';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Метадані EPUB';
  @override
  String get cheatTemplates => 'Заповнювачі шаблонів';
  @override
  String get menuAddLink => 'Додати посилання';
  @override
  String get menuAddExternalLink => 'Додати зовнішнє посилання';
  @override
  String get menuOpenLink => 'Відкрити посилання';
  @override
  String get menuCopyLink => 'Копіювати посилання';
  @override
  String get menuFormat => 'Формат';
  @override
  String get menuParagraph => 'Абзац';
  @override
  String get menuInsert => 'Вставити';
  @override
  String get menuBody => 'Звичайний текст';
  @override
  String get formatSubscript => 'Нижній індекс';
  @override
  String get formatInlineCode => 'Код';
  @override
  String get insertFootnote => 'Виноска';
  @override
  String get insertCallout => 'Виділений блок';
  @override
  String get insertRule => 'Горизонтальна лінія';
  @override
  String get insertCodeBlock => 'Блок коду';
  @override
  String get insertMathBlock => 'Математичний блок';
  @override
  String get menuHeadingWord => 'Заголовок';
  @override
  String get toolbarHeading => 'Заголовок';
  @override
  String get toolbarList => 'Список';
  @override
  String get toolbarOrderedList => 'Нумерований список';
  @override
  String get toolbarChecklist => 'Контрольний список';
  @override
  String get toolbarQuote => 'Цитата';
  @override
  String get toolbarIndent => 'Відступ';
  @override
  String get toolbarOutdent => 'Прибрати відступ';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Інструменти';
  @override
  String get formatPanelOpen => 'Панель форматування';
  @override
  String get toolbarInlineMath => 'Формула в рядку';
  @override
  String get toolbarEmbedNote => 'Вбудувати нотатку';
  @override
  String get formatPanelBack => 'Назад до клавіатури';
  @override
  String get formatPanelBody => 'Текст';
  @override
  String get formatPanelImage => 'Зображення';
  @override
  String get formatPanelNoImage =>
      'Поза бібліотекою нікуди скопіювати зображення';
  @override
  String get editorToolsTitle => 'Інструменти редактора';
  @override
  String get toolCountListTitle => 'Порахувати список';
  @override
  String get toolCountListSubtitle =>
      'Підсумовує те, що перелічують рядки, як список із позначками';
  @override
  String get toolCountListNeedsList =>
      'У цій нотатці немає списку для підрахунку';
  @override
  String get tallySourceLabel => 'Список';
  @override
  String get tallyCutLabel => 'Читати кожен рядок як';
  @override
  String get tallyCutDash => "Ім'я - значення";
  @override
  String get tallyCutColon => "Ім'я: значення";
  @override
  String get tallyCutCommas => 'Значення через кому';
  @override
  String get tallyCutWhole => 'Увесь рядок як одне значення';
  @override
  String get tallySortLabel => 'Порядок';
  @override
  String get tallySortCount => 'Спочатку найбільші';
  @override
  String get tallySortAlphabetical => 'За абеткою';
  @override
  String get tallySortFirstSeen => 'У порядку списку';
  @override
  String get tallyInsert => 'Вставити';
  @override
  String get tallyUpdate => 'Оновити';
  @override
  String get tallyNothingToCount => 'Тут немає чого рахувати';
  @override
  String get headingDialogTitle => 'Рівень заголовка';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Панель інструментів редактора';
  @override
  String get toolbarSettingsHint =>
      'Перетягуйте, щоб змінити порядок; око показує чи приховує кнопку.';
  @override
  String get toolbarShowButton => 'Показати';
  @override
  String get toolbarHideButton => 'Приховати';
  @override
  String get toolbarResetOrder => 'Відновити за замовчуванням';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Показати перегляд';
  @override
  String get showEditorTooltip => 'Показати редактор';
  @override
  String get noteModeEdit => 'Редагування';
  @override
  String get noteModeRead => 'Читання';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Шукати в нотатках';
  @override
  String get searchModeWords => 'Слова';
  @override
  String get searchModeContains => 'Містить';
  @override
  String get searchEmptyHint =>
      'Введіть, щоб шукати в бібліотеці. Додайте фільтри, наприклад #мітка, '
      'in:тека або status:draft; кнопка ? показує синтаксис';
  @override
  String get searchTooShortHint => 'Введіть щонайменше 2 символи';
  @override
  String get searchBooksTitle => 'Шукати в PDF і книгах';
  @override
  String get searchBooksSubtitle =>
      'У фоновому режимі зчитує текст PDF та EPUB із бібліотеки, щоб '
      'пошук міг його знайти. Це триває від хвилин до годин, а слова '
      'зберігаються у файлі лише на цьому пристрої.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Прочитані книги: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Не вдалося прочитати: $count';
  @override
  String get searchBooksNone => 'У бібліотеці немає файлів PDF чи EPUB';
  @override
  String get searchNoMatches => 'Немає результатів';
  @override
  String get searchLoadMore => 'Показати ще';
  @override
  String get searchFiltersTooltip => 'Фільтри';
  @override
  String get searchFilterTag => 'Мітка';
  @override
  String get searchFilterFolder => 'Тека';
  @override
  String get searchFilterModifiedSince => 'Змінено з';
  @override
  String get searchFilterModifiedBefore => 'Змінено до';
  @override
  String get searchFilterCreatedSince => 'Створено з';
  @override
  String get searchFilterCreatedBefore => 'Створено до';
  @override
  String get searchFilterHasLinks => 'Має посилання';
  @override
  String get searchFilterHasTasks => 'Має невиконані завдання';
  @override
  String get searchFilterType => 'Тип нотатки';
  @override
  String get searchFilterLinksTo => 'Посилається на';
  @override
  String get searchOrderRelevance => 'Релевантність';
  @override
  String get searchHelpTitle => 'Синтаксис пошуку';
  @override
  String get searchHelpWords => 'Обидва слова; останнє також як початок слова';
  @override
  String get searchHelpPhrase => 'Точна фраза';
  @override
  String get searchHelpNot => 'Без слова';
  @override
  String get searchHelpOr => 'Одне або інше (OR великими літерами)';
  @override
  String get searchHelpTag => 'Має мітку';
  @override
  String get searchHelpField => 'Поле frontmatter (підходить і status = draft)';
  @override
  String get searchHelpFolder => 'Усередині теки';
  @override
  String get searchHelpDates =>
      'Змінено або створено: рік, місяць або день, з > < >= <=';
  @override
  String get searchHelpCompare =>
      'нотатки за числом або датою у властивості, також 18..30';
  @override
  String get searchHelpSort =>
      'у порядку властивості; з мінусом спершу найбільші';
  @override
  String get searchHelpLinks => 'Має посилання на іншу нотатку';
  @override
  String get searchHelpType => 'Нотатки такого типу';
  @override
  String get searchHelpLinksTo => 'Нотатки, що посилаються на нотатку';
  @override
  String get searchHelpNotes =>
      'OR поєднує два слова або два фільтри; між словом і фільтром це просто '
      'слово OR.';
  @override
  String get searchInFolderAction => 'Шукати в цій теці';
  @override
  String get searchRecentTitle => 'Нещодавні пошуки';
  @override
  String get searchSavedTitle => 'Збережені пошуки';
  @override
  String get searchRemoveRecent => 'Видалити з нещодавніх пошуків';
  @override
  String get searchSaveQuery => 'Зберегти цей пошук';
  @override
  String get searchUnsaveQuery => 'Видалити зі збережених пошуків';
  @override
  String get searchSavedMoveToTop => 'Перемістити нагору';
  @override
  String get searchStop => 'Зупинити';
  @override
  String searchScanning(int scanned, int total) =>
      'Пошук… $scanned із $total нотаток';
  @override
  String searchShowingFirst(int shown, int total) => 'Перші $shown із $total';
  @override
  String searchTasksAndEvents(int count) => 'Завдання та події · $count';
  @override
  String searchInBooks(int count) => 'У книгах · $count';
  @override
  String searchBookPage(String page) => 'Сторінка $page';
  @override
  String searchNotes(int count) => 'Нотатки · $count';
  @override
  String searchMatches(int count) => 'Збіги: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Збіги: $count+';
  @override
  String get searchMatchesFurther => 'Збіги далі';
  @override
  String get searchLookingInIndex => 'Пошук у словах індексу…';
  @override
  String get searchInsideWords =>
      'Цілих слів не знайдено — показано збіги всередині слів';
  @override
  String get searchNoWholeWords => 'Цілих слів не знайдено';
  @override
  String get searchInsideWordsScan =>
      'Шукати всередині слів (читає всі нотатки)';
  @override
  String searchDidYouMean(String text) => 'Можливо, ви мали на увазі $text?';
  @override
  String searchGoal(String scope) => 'Мета: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Замінити…';
  @override
  String get replaceInNoteAction => 'Замінити в цій нотатці…';
  @override
  String get replaceInThisNote => 'Замінити в цій нотатці';
  @override
  String get replaceWithLabel => 'Замінити на';
  @override
  String get replaceCaseSensitive => 'Відмінювати великі та малі літери';
  @override
  String get replaceWholeWordsHint =>
      'замінюються лише точні збіги цілого слова';
  @override
  String get replaceConfirm => 'Замінити';
  @override
  String get replaceCancel => 'Закрити';
  @override
  String get replaceUnavailable => 'Заміна зараз недоступна';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'замінюється кожне входження тексту, зокрема всередині слів';
  @override
  String get replaceRegexHint =>
      r'вираз читається рядок за рядком; $1 вставляє групу';
  @override
  String replaceRegexInvalid(String message) => 'Недійсний вираз: $message';

  @override
  String get replaceRegexEmpty =>
      'Вираз може не збігатися з жодним текстом і замінював би скрізь: нехай '
      'він збігається з якимось текстом';
  @override
  String replaceScopeCapped(int count) =>
      'у перших $count знайдених нотатках: попередній перегляд там '
      'зупиняється, заміна охоплює кожну нотатку';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Шукати в нотатці';
  @override
  String get editorFindHint => 'Шукати';
  @override
  String get editorReplaceHint => 'Замінити';
  @override
  String get editorFindCaseTooltip => 'Відмінювати великі та малі літери';
  @override
  String get editorFindWholeWordTooltip => 'Цілі слова';
  @override
  String get editorFindRegexTooltip => 'Регулярний вираз';
  @override
  String get editorFindInSelectionTooltip => 'У виділеному';
  @override
  String get editorFindPreserveCaseTooltip => 'Зберігати регістр';
  @override
  String get editorFindInvalidPattern => 'Недійсний шаблон';
  @override
  String get editorFindPreviousTooltip => 'Попередній результат';
  @override
  String get editorFindNextTooltip => 'Наступний результат';
  @override
  String get editorFindCloseTooltip => 'Закрити пошук';
  @override
  String get readerFindListTooltip => 'Усі збіги';
  @override
  String get readerContentsFilter => 'Фільтр заголовків';
  @override
  String get editorFindReplaceModeTooltip => 'Режим заміни';
  @override
  String get editorReplaceOneTooltip => 'Замінити цей результат';
  @override
  String get editorReplaceAllTooltip => 'Замінити всі результати';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Мітки';
  @override
  String get tagsTitle => 'Мітки';
  @override
  String get tagsEmpty =>
      'Міток ще немає — додайте #мітку в нотатку чи мітки в метаданих';
  @override
  String get tagsBackTooltip => 'Назад до пошуку';
  @override
  String get tagsNotesEmpty => 'Немає нотаток з цією міткою';
  @override
  String tagsNotesCapped(int limit) =>
      'Показано лише перші $limit — пошукайте за міткою, щоб звузити';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Перейменувати тег';
  @override
  String get tagRenameField => 'Нова назва';
  @override
  String tagRenameCount(int notes) => 'Буде переписано нотаток: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag уже існує: обидва теги буде об’єднано';
  @override
  String get tagRenameMergeAction => 'Об’єднати';
  @override
  String get tagRenameInvalid =>
      'Тег складається з літер, цифр, _ і -, із / між частинами';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Перейменовано на #$tag у нотатках: $notes';
  @override
  String tagRenameFailed(int failed) => ' (не вдалося записати: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Заголовок "$from" тепер "$to": оновити посилання в нотатках: $notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Перейменовано заголовків: $headings. Оновити посилання в нотатках: '
      '$notes?';
  @override
  String get headingLinksUpdate => 'Оновити посилання';
  @override
  String headingLinksDone(int notes) => 'Посилання оновлено в нотатках: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Згадки без посилання';
  @override
  String get unlinkedMentionsEmpty =>
      'Жодна інша нотатка не згадує цю без посилання';
  @override
  String get unlinkedMentionsLink => 'Додати посилання';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Посилання не знайдено';
  @override
  String get headingNotFoundTitle => 'Заголовок не знайдено';
  @override
  String get blockNotFoundTitle => 'Блок не знайдено';
  @override
  String get ambiguousLinkTitle => 'Кілька нотаток відповідають';
  @override
  String get linksToNoteTitle => 'Посилання на цю нотатку';
  @override
  String get linksToNoteEmpty => 'Жодна нотатка ще не посилається сюди';
  @override
  String get linksToNoteEmbed => 'вбудована';
  @override
  String get linksToNoteFurther => 'Згадується нижче';
  @override
  String linksUpdating(int done, int total) =>
      'Оновлення посилань: $done з $total';
  @override
  String get openLinkFailed => 'Не вдалося відкрити посилання';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Нотатка не існує';
  @override
  String missingNoteDialogBody(String path) => 'Створити «$path»?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Виконані';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Усі дати';
  @override
  String get todoFilter => 'Фільтрувати';
  @override
  String get todoNoTokens => 'У цьому списку немає токенів';
  @override
  String get todoEmptyOpen => 'Відкритих завдань ще немає';
  @override
  String get todoEmptyFiltered => 'Немає відповідних завдань';
  @override
  String get todoTitle => 'Завдання';
  @override
  String get todoAddTooltip => 'Додати завдання';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Формат todo.txt';
  @override
  String get todoHelpTooltip => 'Інформація про формат';
  @override
  String get todoHelpIntro =>
      'Ваші завдання — звичайний текстовий файл, одне завдання на рядок. '
      'Niman пише синтаксис за вас, але файл можна редагувати в будь-якому '
      'редакторі, і Niman знову його прочитає.';
  @override
  String get todoHelpFilesTitle => 'Два файли';
  @override
  String get todoHelpFilesBody =>
      'Відкриті завдання живуть у todo.txt в корені бібліотеки. Після '
      'виконання рядок переміщується в done.txt, щоб todo.txt залишався '
      'коротким. Виконаний рядок, що знову з’явився в todo.txt, Niman '
      'архівує при наступному читанні файлу.';
  @override
  String get todoHelpLineTitle => 'Анатомія рядка';
  @override
  String get todoHelpLineBody =>
      'Усе до опису — це вибір, і він має бути в такому порядку:';
  @override
  String get todoHelpDoneBody =>
      'Позначає завдання як виконане. Niman додає її, коли ви позначаєте '
      'галочку.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Пріоритет. A — найвищий. Показується як емблема у списку.';
  @override
  String get todoHelpDatesBody =>
      'Строк, а потім дата створення. Якщо одна дата, то це дата створення, '
      'якщо рядок не починається з x.';
  @override
  String get todoHelpTokensTitle => 'Проєкти, контексти та мітки';
  @override
  String get todoHelpTokensBody =>
      'Будь-яке слово в описі з одним із цих префіксів стає фільтрованим '
      'міткою. Нічого не визначено заздалегідь: токен існує, поки його не '
      'напишете.';
  @override
  String get todoHelpProjectBody =>
      'Якому проєкту належить завдання, наприклад +кухня або +робота.';
  @override
  String get todoHelpContextBody =>
      'Де або як його зробити, наприклад @додому або @зустріч.';
  @override
  String get todoHelpHashtagBody =>
      'Вільна мітка для того, що не покривають дві інші.';
  @override
  String get todoHelpTagsTitle => 'Дати та нагадування';
  @override
  String get todoHelpTagsBody =>
      'Це мітки ключ:значення. Niman пише їх із діалогу завдання і читає їх '
      'всюди, де вони з’являються в рядку.';
  @override
  String get todoHelpDueBody =>
      'Строк. Керує кольором емблеми та фільтрами дат.';
  @override
  String get todoHelpRemBody =>
      'Коли надсилити повідомлення у вашому часовому поясі. Працює, коли '
      'екран вимкнено, а програма відкрита.';
  @override
  String get todoHelpRemDesktop =>
      'На комп’ютері Niman має працювати, коли настане час: нагадування '
      'показується, поки програма відкрита, і нічого не відбувається, коли '
      'вона закрита.';
  @override
  String get todoHelpOtherBody =>
      'Вона зберігається саме так, як записана, щоб мітки інших програм '
      'todo.txt пережили перехід. Niman їх не використовує, rec: included: '
      'повторюване завдання поки що не повторюється.';
  @override
  String get todoHelpEditTitle => 'Редагування поза Niman';
  @override
  String get todoHelpEditBody =>
      'Рядки, які ви не торкаєтесь, зберігаються байт за байтом. Niman '
      'переписує лише цей рядок у канонічному порядку, а решта файлу '
      'залишається недоторканою.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Додати завдання';
  @override
  String get todoEditTitle => 'Редагувати завдання';
  @override
  String get todoDescriptionHint => 'Опис';
  @override
  String get todoCancel => 'Скасувати';
  @override
  String get todoSave => 'Зберегти';
  @override
  String get todoEditAction => 'Редагувати';
  @override
  String get todoDeleteAction => 'Видалити';
  @override
  String get todoSetDue => 'Встановити термін';
  @override
  String get todoDueTomorrow => 'Завтра';
  @override
  String get todoDueNextWeek => 'Через тиждень';
  @override
  String get todoPickDate => 'Вибрати дату…';
  @override
  String get todoQuickAddHint => 'Додати завдання — +проєкт @контекст due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Строк минув';
  @override
  String get todoDueToday => 'Сьогодні';
  @override
  String get todoDueNext7 => 'Наступні 7 днів';
  @override
  String get todoDueNoDate => 'Без дати';
  @override
  String get todoSectionLater => 'Пізніше';
  @override
  String todoSectionPriority(String letter) => 'Пріоритет $letter';
  @override
  String get todoSectionNoPriority => 'Без пріоритету';
  @override
  String get todoClearFilters => 'Скинути';
  @override
  String todoFilteredCount(int shown, int total) => '$shown з $total';
  @override
  String todoFilterActive(int count) => 'Фільтрувати · $count';
  @override
  String todoDoneOn(String date) => 'Виконано $date';
  @override
  String get todoRowDue => 'Строк';
  @override
  String get todoRowDueToday => 'Строк сьогодні';
  @override
  String get todoSortTooltip => 'Сортувати';
  @override
  String get todoSortDue => 'Дата строку';
  @override
  String get todoSortPriority => 'Пріоритет';
  @override
  String get todoSortCreation => 'Дата створення';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Немає';
  @override
  String get todoMorePriorities => 'Більше…';
  @override
  String get todoPriorityTitle => 'Пріоритет';
  @override
  String get todoNoDueDate => 'Без строку';
  @override
  String get todoNoReminder => 'Без нагадування';
  @override
  String get todoAddProject => '+ Проєкт';
  @override
  String get todoAddContext => '@ Контекст';
  @override
  String get todoAddHashtag => '# Мітка';
  @override
  String get todoColumnProjects => 'Проєкти';
  @override
  String get todoColumnContexts => 'Контексти';
  @override
  String get todoColumnTags => 'Мітки';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Нагадування завдань';
  @override
  String get todoReminderChannelDescription =>
      'Заплановані повідомлення для завдань із часом нагадування.';
  @override
  String get todoReminderBody => 'Нагадування завдання';
  @override
  String get todoReminderFallbackTitle => 'Нагадування завдання';
  @override
  String get todoReminderBlocked =>
      'Повідомлення вимкнено, тому нагадування не показуватимуться.';
  @override
  String get todoReminderBattery =>
      'Для Niman увімкнено оптимізацію акумулятора. Система може зупинити '
      'програму і втратити очікувані нагадування.';
  @override
  String get todoReminderInexact =>
      'Цей пристрій не підтримує точні будильники, тому нагадування може '
      'прийти на кілька хвилин пізніше, якщо екран вимкнено.';
  @override
  String get reminderShowTokensTitle => 'Мітки в повідомленнях нагадувань';
  @override
  String get reminderShowTokensSubtitle =>
      'Залишає +проєкт, @контекст і #мітку в сповіщенні. Якщо вимкнено — лише '
      'текст завдання.';
  @override
  String get todoReminderFixAction => 'Відкрити налаштування';
  @override
  String get todoReminderDismissAction => 'Закрити';
  @override
  String get todoReminderDue => 'Строк';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'Гаразд';
  @override
  String get actionCancel => 'Скасувати';
  @override
  String get actionDownload => 'Завантажити';
  @override
  String get actionCreate => 'Створити';
  @override
  String get actionNew => 'Новий';
  @override
  String get actionSave => 'Зберегти';
  @override
  String get actionClear => 'Очистити';
  @override
  String get actionChoose => 'Обрати';
  @override
  String get actionDelete => 'Видалити';
  @override
  String get actionRename => 'Перейменувати';
  @override
  String get renameNameInvalid =>
      'Назва містить символ, який файлова система не приймає.';
  @override
  String renameNameTaken(String name) => 'У цій теці вже є «$name».';
  @override
  String get actionMove => 'Перемістити';
  @override
  String get actionDuplicate => 'Дублювати';
  @override
  String get saveAndClose => 'Зберегти і закрити';
  @override
  String get closeUnsavedTitle => 'Незбережені зміни';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '«${names.first}» має незбережені зміни. '
          'Зберегти перед закриттям?';
    }
    return 'У ${names.length} нотатках є незбережені зміни. '
        'Зберегти перед закриттям?';
  }

  @override
  String get closeSaveFailed =>
      'Збереження не вдалося; нотатка лишається відкритою.';
  @override
  String get actionRestore => 'Відновити';
  @override
  String get actionEmpty => 'Очистити';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Приховати бічну панель';
  @override
  String get showSidebarTooltip => 'Показати бічну панель';
  @override
  String get windowMinimizeTooltip => 'Зменшити';
  @override
  String get windowMaximizeTooltip => 'Збільшити';
  @override
  String get windowRestoreTooltip => 'Відновити';
  @override
  String get windowCloseTooltip => 'Закрити';
  @override
  String get tabFiles => 'Нотатки';
  @override
  String get tabSearch => 'Пошук';
  @override
  String get tabSettings => 'Налаштування';
  @override
  String get quickNoteTitle => 'Швидка нотатка';
  @override
  String get treeEmpty => 'Нотаток ще немає';
  @override
  String get railHidePlace => 'Приховати з панелі';
  @override
  String get emptyLibraryTitle => 'Тут поки що нічого немає';
  @override
  String get emptyLibraryBody =>
      'Кожна нотатка — це файл Markdown у вибраній вами теці.';
  @override
  String get emptyLibraryWrite => 'Написати першу нотатку';
  @override
  String get emptyLibraryWriteHint => 'Дайте їй назву й починайте писати';
  @override
  String get emptyLibraryImportFolderHint => 'Також сховище Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Імпортувати з Notion';
  @override
  String get emptyLibraryImportNotionHint => 'З експортованого файлу';
  @override
  String get selectANote => 'Оберіть нотатку';
  @override
  String get showListTooltip => 'Показати список';
  @override
  String get editRawTooltip => 'Редагувати сирий';

  @override
  String get sortLastModified => 'Остання зміна';

  @override
  String get sortDateCreated => 'Дата створення';

  @override
  String get sortSize => 'Розмір';

  @override
  String get sortAscending => 'За зростанням';

  @override
  String get sortDescending => 'За спаданням';
  @override
  String get viewList => 'Список';
  @override
  String get viewGrid => 'Сітка';
  @override
  String get viewGroup => 'Вигляд';
  @override
  String get folderUpTooltip => 'Вгору (Alt+Вгору)';
  @override
  String get breadcrumbMoreTooltip => 'Більше папок';
  @override
  String get libraryCrumb => 'Бібліотека';
  @override
  String folderEmpty(String name) => 'У $name ще нічого немає';
  @override
  String get folderEmptyHint =>
      'Торкніться +, щоб створити тут нотатку або папку.';
  @override
  String get newNoteTitle => 'Нова нотатка';
  @override
  String get newItemTooltip => 'Нове';
  @override
  String get closeMenuTooltip => 'Закрити';
  @override
  String get shellActionFailed => 'Не вдалося завершити дію';
  @override
  String get newFolderTitle => 'Нова папка';
  @override
  String get newNoteSameFolder => 'Нова нотатка в тій самій теці';
  @override
  String get newFromTemplateSameFolder => 'Нова із шаблону в тій самій теці';
  @override
  String trashOriginalPath(String path) => 'була в $path';
  @override
  String get trashOriginalRoot => 'було в корені бібліотеки';
  @override
  String trashItemCount(int count) => count == 1
      ? '1 \u0435\u043b\u0435\u043c\u0435\u043d\u0442'
      : '$count \u0435\u043b\u0435\u043c\u0435\u043d\u0442\u0456\u0432';
  @override
  String get newNoteHere => 'Нова нотатка тут';
  @override
  String get newAudioNoteHere => 'Нова голосова нотатка тут';
  @override
  String get newSlidesHere => 'Нова презентація тут';
  @override
  String get newFlashcardsHere => 'Нові картки тут';
  @override
  String get newFolderHere => 'Нова папка тут';
  @override
  String get newListNoteTitle => 'Нова нотатка зі списком';
  @override
  String get newListNoteDefault => 'Мій список';
  @override
  String get setAsQuickNote => 'Задати як швидку нотатку';
  @override
  String get currentQuickNote => 'Поточна швидка нотатка';
  @override
  String pinnedSectionCount(int count) => 'Закріплені · $count';
  @override
  String get templateFolderTitle => 'Папка шаблонів';
  @override
  String get newFromTemplateTitle => 'Новий зі шаблону';
  @override
  String get newFromTemplateHere => 'Новий зі шаблону тут';
  @override
  String get templateOpenFailed => 'Не вдалося відкрити шаблон';
  @override
  String get templateFormTitle => 'Заповнити шаблон';
  @override
  String get templateFormBacklink => 'Зворотне посилання';
  @override
  String get templateFormNoNote => 'Без нотатки';
  @override
  String get templateFormPickNote => 'Обрати нотатку';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Плейсхолдери шаблону';
  @override
  String get templateHelpSubtitle =>
      'Дата, назва й інші значення для заповнення';
  @override
  String get quickNoteSubtitle =>
      'Нотатка, яку відкриває вкладка Швидка нотатка';
  @override
  String get listFolderSubtitle => 'Нові списки справ';
  @override
  String get templateFolderSubtitle => 'Джерело для „Нової з шаблону“';
  @override
  String get attachmentsFolderSubtitle =>
      'Зображення й аудіо, вставлені в нотатку';
  @override
  String get templateHelpIntro =>
      'Шаблон — звичайна нотатка з отворами. При створенні нотатки з нього '
      'текст копіюється, а отвори заповнюються.';
  @override
  String get templateHelpUnknown =>
      'Плейсхолдер, якого Niman не знає, лишається так, як записаний, щоб '
      'помилка з клавіатури була бачною в нотатці, а не тихо видалення '
      'рядка.';
  @override
  String get templateHelpValuesTitle => 'Значення';
  @override
  String get templateHelpTitleBody => 'Ім’я, яким має бути створена нотатка.';
  @override
  String get templateHelpDateBody =>
      'Сьогодні й поточний час. Обидва приймають формат: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Дата й час разом.';
  @override
  String get templateHelpUuidBody =>
      'Новий унікальний ідентифікатор, різний при кожному використанні.';
  @override
  String get templateHelpCounterBody =>
      'Лічильник, що лічить за назвою, зберігається між запусками: перша '
      'нотатка пише 1, наступна — 2. Та сама назва в нотатці пише той самий '
      'лічильник; поєднайте з |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Поставте курсор сюди при створенні нотатки; символ не записується. '
      'Перший символ перемагає, без фільтрів, лише в нових нотатках — і '
      'клавіатура відкривається навіть якщо autofocus вимкнено.';
  @override
  String get templateHelpDatesTitle => 'Записування дати';
  @override
  String get templateHelpDatesBody =>
      'Ці позначають частини дати у форматі. Усе інше — буквально, включно '
      'з текстом у звичайних лапках. Назви місяців і днів тижня '
      'використовують мову програми.';
  @override
  String get templateHelpYear => 'рік: 2026, 26';
  @override
  String get templateHelpMonth => 'місяць: 03, 3, березень, бер';
  @override
  String get templateHelpDay => 'день: 09, 9, понеділок, пн';
  @override
  String get templateHelpTime => 'години, хвилини, секунди';
  @override
  String get templateHelpWeek => 'ISO-тиждень і квартал: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Фільтри';
  @override
  String get templateHelpFiltersBody =>
      'Після значення можуть йти фільтри, що застосовуються зліва направо.';
  @override
  String get templateHelpCaseBody =>
      'ВЕЛИКІ, малі та перша літера кожного слова — слово, записане '
      'великою, лишається незмінним.';
  @override
  String get templateHelpSlugBody =>
      'Форма посилання з тексту, щоб створити вікіпосилання.';
  @override
  String get templateHelpPadBody =>
      'Обрізає краї; доповнює нулями до потрібної ширини; альтернатива, '
      'якщо значення порожнє.';
  @override
  String get templateHelpShiftBody =>
      'Зсуває дату на дні, тижні, місяці або роки — конференція через '
      'тиждень, документ з минулого місяця.';
  @override
  String get templateHelpSnapBody =>
      'Прив’язує дату до початку або кінця тижня, місяця чи року.';
  @override
  String get templateHelpAskTitle => 'Запитати щось';
  @override
  String get templateHelpAskBody =>
      'Перед створенням нотатки показується форма з полями питань — і одне '
      'зворотне посилання, якщо шаблон його вимагає. Той самий символ '
      'двічі — це питання, і його відповідь заповнює всі появи — папку й '
      'ім’я файлу.';
  @override
  String get templateHelpAskFieldBody =>
      'Поле, про яке питають; текст після другої коми — стартове '
      'значення.';
  @override
  String get templateHelpChoiceBody =>
      'Вибір зі списку, відокремленого комами.';
  @override
  String get templateHelpWhereTitle => 'Куди йде нотатка';
  @override
  String get templateHelpWhereBody =>
      'Це не текст: це вказівки, що живуть у блоці niman: метаданих '
      'шаблону. Блок запускається й видаляється, щоб його ніколи не '
      'показували в нотатці. Значення може містити плейсхолдери.';
  @override
  String get templateHelpFolderBody =>
      'Папка, в якій створюється нотатка, створюється, якщо не існує. Без '
      'неї нотатка йде туди, де ви були.';
  @override
  String get templateHelpFilenameBody =>
      'Як називають нотатку. Шаблон, який це вказує, не питає ім’я.';
  @override
  String get templateHelpAppendBody =>
      'Додає до нотатки, якщо вона вже існує, замість створення нової. Так '
      'щомісячна зустріч стає одним файлом.';
  @override
  String get templateHelpOpenBody =>
      'Що стається, якщо нотатка існує: редактор (за замовчуванням), '
      'перегляд або нічого — нотатку архівують, і ви лишаетесь там, де '
      'були.';
  @override
  String get templateHelpAroundTitle => 'Звідки вона приходить';
  @override
  String get templateHelpParentBody =>
      'Нотатка, яку ви обираєте у формі; запишіть [[{{parent}}]] як '
      'зворотне посилання.';
  @override
  String get templateHelpFolderValueBody => 'Папка, куди йде нотатка.';
  @override
  String get templateHelpProjectBody =>
      'Тека проєкту, у якому створюється нотатка; порожня поза проєктом.';
  @override
  String get templateHelpClipboardBody =>
      'Що в буфері обміну та виділено в редакторі, якщо нотатка почалася '
      'там.';
  @override
  String get templateHelpIncludeTitle => 'Повторне використання частин';
  @override
  String get templateHelpIncludeBody =>
      'Вставте інший шаблон, щоб кілька шаблонів ділили один перевірений '
      'список. Пошук спочатку йде в папці шаблонів, .md можна пропустити. '
      'Ті самі питання йдуть у ту саму форму.';
  @override
  String get templateHelpExampleTitle => 'Усе в одному місці';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ шаблон „$path” не існує';
  @override
  String includeCycle(String path) => '⚠ „$path” включає саме себе';
  @override
  String includeTooDeep(String path) => '⚠ „$path” вкладено надто глибоко';
  @override
  String get frontmatterTitle => 'Властивості';
  @override
  String get frontmatterPanelTitle => 'Панель властивостей';
  @override
  String get frontmatterPanelSubtitle =>
      'Показує властивості нотатки над нею. Закрито, доки ви його не '
      'відкриєте.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Панель властивостей у режимі джерела';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Показувати її й над вихідним текстом, де блок frontmatter уже '
      'видно.';

  @override
  String get convertHtmlOnPasteTitle => 'Перетворювати HTML під час вставлення';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Текст, скопійований з вебсторінки, вставляється як Markdown. '
      'Команда «Вставити як Markdown» тоді вставляє звичайний текст.';
  @override
  String get smartTypographyTitle => 'Розумна типографіка';
  @override
  String get smartTypographySubtitle =>
      'Під час введення прямі лапки стають типографськими за мовою '
      'нотатки, -- стає короткою рискою, --- довгим тире, а ... '
      'трьома крапками. Ніколи в коді, формулах чи властивостях.';
  @override
  String get frontmatterShowRaw => 'Необроблений YAML';
  @override
  String get frontmatterShowFields => 'Поля';
  @override
  String get frontmatterAddField => 'Додати властивість';
  @override
  String get frontmatterNewField => 'Нова властивість';
  @override
  String get frontmatterEditField => 'Редагувати властивість';
  @override
  String get frontmatterKeyLabel => 'Ключ';
  @override
  String get frontmatterValueLabel => 'Значення';
  @override
  String get frontmatterTypeLabel => 'Тип';
  @override
  String get frontmatterListHint => 'Розділяйте елементи комами';
  @override
  String get frontmatterRemoveField => 'Вилучити властивість';
  @override
  String get frontmatterNoFields => 'Немає властивостей';
  @override
  String get frontmatterKeyUnavailable =>
      'Ця властивість уже існує, і її не можна редагувати тут.';
  @override
  String get frontmatterTypeText => 'текст';
  @override
  String get frontmatterTypeNumber => 'число';
  @override
  String get frontmatterTypeDate => 'дата';
  @override
  String get frontmatterTypeBoolean => 'логічне';
  @override
  String get frontmatterTypeList => 'список';
  @override
  String frontmatterInvalid(String reason) =>
      'Не вдалося прочитати метадані: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Не вдалося прочитати метадані „$template”, тому папка й ім’я файлу '
      'не застосовувалися: $reason';
  @override
  String get templatePickerTitle => 'Вибір шаблону';
  @override
  String templatePickerEmpty(String folder) =>
      'Шаблонів ще немає. Покладіть нотатку в $folder/ і вона стане '
      'шаблоном.';

  // Tree actions.
  @override
  String get actionPin => 'Закріпити';
  @override
  String get actionUnpin => 'Відкріпити';
  @override
  String get pinToWidget => 'Закріпити у віджеті';
  @override
  String get pinnedForWidget =>
      'Закріплено: тепер додайте віджет «Нотатка» на головний екран';
  @override
  String get pinWidgetUnavailable =>
      'Віджети головного екрана доступні в Android';

  @override
  String get widgetOffTodo => 'Завдання вимкнено в цій бібліотеці';
  @override
  String get widgetOffStudy => 'Навчання вимкнено в цій бібліотеці';
  @override
  String get widgetOffWidgets =>
      'Віджети головного екрана вимкнено в цій бібліотеці';
  @override
  String get widgetOpenFeatures => 'Відкрити функції';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Показати у файловому менеджері';
  @override
  String get openInDefaultApp => 'Відкрити у типовій програмі';
  @override
  String get newTab => 'Нова вкладка';
  @override
  String get launcherRecent => 'Останні нотатки';
  @override
  String get openNotesTooltip => 'Відкриті нотатки';
  @override
  String get closeTabTooltip => 'Закрити';
  @override
  String get openInNewTab => 'Відкрити в новій вкладці';
  @override
  String get splitRight => 'Розділити праворуч';
  @override
  String get splitDown => 'Розділити донизу';
  @override
  String get moveToOtherPane => 'Перемістити в іншу панель';
  @override
  String get openBeside => 'Відкрити збоку';
  @override
  String get actionOpen => 'Відкрити';
  @override
  String get revealInTree => 'Показати в дереві';
  @override
  String get closeAllNotes => 'Закрити всі';
  @override
  String get tabCloseOthers => 'Закрити інші';
  @override
  String get tabCloseToRight => 'Закрити праворуч';
  @override
  String get copyPathAction => 'Копіювати шлях';
  @override
  String get copyAsWikilinkAction => 'Копіювати як вікіпосилання';
  @override
  String get sidePanelTooltip => 'Показати або сховати бічну панель';
  @override
  String get historyAllVersions => 'Усі версії';
  @override
  String get commandPaletteTitle => 'Палітра команд';
  @override
  String get goToNoteTitle => 'Перейти до нотатки';
  @override
  String get paletteGroupNote => 'Нотатка';
  @override
  String get paletteGroupEditor => 'Редактор';
  @override
  String get paletteGroupView => 'Вигляд';
  @override
  String get paletteGroupLibrary => 'Бібліотека';
  @override
  String get paletteGroupGoTo => 'Перейти до';
  @override
  String get appMenuTooltip => 'Меню';
  @override
  String get appMenuHelp => 'Довідка';
  @override
  String get macMenuWindow => 'Вікно';
  @override
  String get paletteGroupJournal => 'Щоденник';
  @override
  String get journalToday => 'Сьогоднішній запис';
  @override
  String get journalPrevious => 'Попередній запис';
  @override
  String get journalNext => 'Наступний запис';
  @override
  String get commandNeedJournalEntry => 'Потрібен відкритий запис щоденника';
  @override
  String journalCreateAsk(String day) => 'Для $day ще немає запису. Створити?';
  @override
  String journalTemplateMissing(String path) =>
      'Не вдалося прочитати шаблон щоденника $path: запис створено без нього.';
  @override
  String get journalIntro =>
      'Одна нотатка на день, створена з шаблону, коли ти вперше відкриваєш '
      'цей день. Ці налаштування подорожують разом із бібліотекою.';
  @override
  String get journalFolderTitle => 'Тека щоденника';
  @override
  String get journalFolderSubtitle => 'Куди йдуть записи';
  @override
  String get journalEntryNameTitle => 'Назва запису';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM або M, DD або D для дати; / створює теку; текст у 'лапках' "
      'лишається як є';
  @override
  String journalEntryNamePreview(String path) => 'Сьогоднішній запис: $path';
  @override
  String get journalEntryNameInvalid =>
      'Потрібні YYYY, місяць (MM або M) і день (DD або D), і нічого, чого не '
      'може містити назва файлу';
  @override
  String get journalTemplateTitle => 'Шаблон';
  @override
  String get journalTemplateSubtitle => 'З чого починається новий запис';
  @override
  String get journalTemplateNone => 'Немає: заголовок із датою';
  @override
  String get journalDayStartTitle => 'Новий день починається о';
  @override
  String get journalDayStartSubtitle =>
      'Пізно лягаєш? О 04:00 ніч лишається на попередньому дні';
  @override
  String get journalRecent => 'Нещодавні';
  @override
  String journalStreak(int days) => 'Серія у днях: $days';
  @override
  String get journalOnThisDay => 'У цей день';
  @override
  String get journalWeeklyReview => 'Огляд тижня';
  @override
  String get journalTasksDone => 'Виконані завдання';
  @override
  String get journalWeekEmpty => 'Нічого цього тижня';
  @override
  String get journalNoEntry => 'Немає запису на цей день';
  @override
  String get journalOpenEntry => 'Відкрити';
  @override
  String get journalNewEntry => 'Новий запис щоденника';
  @override
  String get journalShowCalendar => 'Показати календар';
  @override
  String get journalFabToday => 'Сьогоднішній запис щоденника';
  @override
  String get journalEvents => 'Події';
  @override
  String get journalDayEntry => 'Запис дня';
  @override
  String get journalDayTasks => 'Завдання дня';
  @override
  String journalWeek(int week) => 'Тиждень $week';
  @override
  String journalDueOn(String day) => 'Термін $day';
  @override
  String get commandsTitle => 'Команди';
  @override
  String get commandsIntro =>
      'Палітра команд пропонує лише ті команди, які можна виконати там, де ви '
      "є. Тут усі, і коли кожна з'являється.";
  @override
  String get commandsKeysNote =>
      'Тут нічого не змінюється. Клавіші — це ті, що задані в розділі '
      '«Комбінації клавіш», і вони слідують за кожною зміною там.';
  @override
  String get commandsOpenShortcuts =>
      'Змінити клавіші в розділі «Комбінації клавіш»';
  @override
  String get commandsChangeKeyTooltip =>
      'Змінити в розділі «Комбінації клавіш»';
  @override
  String get commandsSubtitle => 'Що може виконати палітра команд, і коли';
  @override
  String get keyboardShortcutsSubtitle => 'Змінити клавіші кожної команди';
  @override
  String get commandNeedNone => 'Завжди доступно';
  @override
  String get commandNeedOpenNote => 'Потрібна відкрита нотатка';
  @override
  String get commandNeedTextNote => 'Потрібна відкрита текстова нотатка';
  @override
  String get commandNeedProseNote => 'Потрібна прозова нотатка';
  @override
  String get commandNeedWideWindow => 'Лише в широкому вікні';
  @override
  String get commandNeedDesktop => "Лише на комп'ютері";
  @override
  String get commandNeedNotInZen => 'Не в режимі Дзен';
  @override
  String get commandNeedZenRoom => "Комп'ютер, з нотаткою, відкритою у вкладці";
  @override
  String get commandNeedPreview =>
      'З увімкненим переглядом, у текстовій нотатці';
  @override
  String get commandNeedTwoEditors => 'З обома увімкненими редакторами';
  @override
  String get searchBoxLabel => 'Шукати або виконати';
  @override
  String get searchCloseTooltip => 'Закрити пошук';
  @override
  String get paletteAll => 'Усе';
  @override
  String get paletteShowAllBeside => 'Показати всі результати збоку';
  @override
  String get paletteShowAll => 'Показати всі результати';
  @override
  String paletteNewNote(String text) => 'Нова нотатка «$text»';
  @override
  String get paletteFilterFooter => 'tab фільтрувати';
  @override
  String get paletteHint => 'Шукати нотатки, завдання й команди';
  @override
  String get paletteNoResults => 'Нічого не знайдено';
  @override
  String get paletteCommands => 'Команди';
  @override
  String get paletteNotes => 'Нотатки';
  @override
  String get paletteFooter => '↑↓ переміщення · ↵ вибрати · esc закрити';
  @override
  String get paletteFooterTouch =>
      'Торкніться, щоб виконати · шпилька тримає вгорі';
  @override
  String get palettePinned => 'Закріплені';
  @override
  String get palettePin => 'Закріпити';
  @override
  String get paletteUnpin => 'Відкріпити';
  @override
  String get palettePinFooter => 'alt+P закріпити';
  @override
  String get spellCheckScanning => 'Перевірка нотатки…';
  @override
  String get spellCheckAgain => 'Перевірити знову';
  @override
  String spellCheckCapped(int count) =>
      'Показано перші $count: виправте кілька, а потім перевірте знову, щоб '
      'побачити решту';
  @override
  String get dropHint =>
      'Перетягніть файли Markdown, щоб відкрити їх, або теку, щоб '
      'імпортувати її';
  @override
  String get dropNothing =>
      'Стільниця не передала жодного файла під час цього перетягування.';
  @override
  String get importFolderAction => 'Імпортувати';
  @override
  String get notionImportTitle => 'Імпорт експорту Notion';
  @override
  String get notionImportFailed => 'Не вдалося імпортувати експорт Notion';
  @override
  String get icsImportTitle => 'Імпортувати події з файлу .ics';
  @override
  String get icsExportTitle => 'Експортувати події у файл .ics';
  @override
  String icsImported(int count) => 'Імпортовано подій: $count';
  @override
  String icsDuplicates(int count) => 'Уже в календарі: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Повторювані події, записані по днях: $events, як $lines подій';
  @override
  String icsUnsupported(int count) =>
      'Повторювані події лише в перший день: $count';
  @override
  String icsSkipped(int count) => 'Пропущено: $count';
  @override
  String get icsImportFailed => 'Не вдалося імпортувати цей файл';
  @override
  String icsExported(int count) => 'Експортовано подій: $count';
  @override
  String get icsExportAll => 'Усі події';
  @override
  String get icsExportRange => 'Вибрати період…';
  @override
  String get icsExportQuestion => 'Які події експортувати?';
  @override
  String dropRejected(String names) =>
      'Тут відкриваються лише файли Markdown, книги EPUB і теки: $names';
  @override
  String importFolderTitle(String name) => 'Імпортувати «$name»?';
  @override
  String importFolderBody(int count) =>
      'Її файли Markdown ($count) буде скопійовано в нову теку бібліотеки. '
      'Перетягнута тека залишиться як є.';
  @override
  String importFolderDone(String folder) => 'Імпортовано до $folder';
  @override
  String importFolderEmpty(String name) => 'У $name немає файлів Markdown';
  @override
  String get importFolderSettingsTitle => 'Імпортувати теку';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Її файли Markdown ($notes) буде скопійовано, а вебсторінки ($pages) '
      'перетворено на нотатки в новій теці бібліотеки. Початкова тека '
      'залишиться як є.';
  @override
  String get importFolderTooLarge => 'Ця тека завелика для імпорту';
  @override
  String get importFolderFailed => 'Не вдалося імпортувати теку';
  @override
  String get importFolderReading => 'Читання теки…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Імпортовано до $folder (пропущено файлів: $count)';
  @override
  String get epubConvertCommand => 'Перетворити EPUB на Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Перетворити EPUB на Markdown';
  @override
  String get epubConvertReading => 'Читання книги…';
  @override
  String get convertPerChapter => 'Одна нотатка на розділ';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Нотатки: $notes · теки: $folders';
  @override
  String get convertOneNote => 'Одна нотатка';
  @override
  String get convertOneNoteDetail => 'Уся книга в одній нотатці';
  @override
  String get convertInto => 'До';
  @override
  String get convertTargetNote => 'Нотатка Markdown';
  @override
  String get convertStart => 'Перетворити';
  @override
  String convertProgress(int done, int total) => 'Запис $done з $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Перетворено до $made (нотатки: $notes, зображення: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ця книга захищена (DRM): її текст не можна перетворити';
  @override
  String epubConvertNotABook(String name) => '«$name» не є читабельним EPUB';
  @override
  String get epubConvertTooLarge => 'Ця книга завелика для перетворення';
  @override
  String get addBookToLibrary => 'Додати до бібліотеки';
  @override
  String addBookFailed(String name) => 'Не вдалося додати $name до бібліотеки';
  @override
  String get convertChapterName => 'Розділ {n}';
  @override
  String get convertOpening => 'Початкові сторінки';
  @override
  String get convertContents => 'Зміст';
  @override
  String get epubConvertPickTitle => 'Виберіть EPUB для перетворення';
  @override
  String get htmlConvertCommand => 'Перетворити HTML на Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Перетворити файл HTML на Markdown';
  @override
  String get htmlConvertPickTitle => 'Виберіть файл HTML для перетворення';
  @override
  String get htmlConvertReading => 'Читання сторінки…';
  @override
  String htmlConvertMany(int count) => 'Файли HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '«$name» не вдалося прочитати';
  @override
  String get htmlConvertTooLarge => 'Ця сторінка завелика для перетворення';
  @override
  String get htmlConvertCharset =>
      'Кодування тексту цієї сторінки не підтримується';
  @override
  String get htmlDropTitle => 'Що зробити з перетягнутим файлом HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Створити нотатку зі сторінки разом із зображеннями';
  @override
  String get htmlDropAttach => 'Прикріпити';
  @override
  String get htmlDropAttachDetail => 'Залишити файл при відкритій нотатці як є';
  @override
  String get htmlDropBoth => 'Прикріпити й перетворити';
  @override
  String get htmlDropBothDetail =>
      'Залишити файл при відкритій нотатці та створити нотатку зі сторінки';
  @override
  String get htmlDropNeedsNote =>
      'Щоб прикріпити, потрібна відкрита нотатка в бібліотеці';
  @override
  String get openFileTitle => 'Відкрити файл';
  @override
  String get outsideFileNote =>
      'Поза бібліотекою: зберігається на місці, без індексу, без історії, '
      'посилання не відкриваються';
  @override
  String get typewriterOn => 'Увімкнути режим друкарської машинки';
  @override
  String get typewriterOff => 'Вимкнути режим друкарської машинки';
  @override
  String get typewriterTitle => 'Режим друкарської машинки';
  @override
  String get formatNoteTitle => 'Упорядкувати Markdown';
  @override
  String get formatNoteDone => 'Нотатку впорядковано.';
  @override
  String get exportTitle => 'Експортувати';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Поза застосунком';
  @override
  String get exportDestinationOutsideDetail =>
      'Зберігається туди, куди ви виберете, системним діалогом';
  @override
  String get exportDestinationLibrary => 'До бібліотеки';
  @override
  String get exportDestinationLibraryDetail =>
      'Записується в папку цієї бібліотеки';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Експортувати «$name» як $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Експорт';
  @override
  String get pdfPaperTitle => 'Папір PDF';
  @override
  String get pdfPaperSubtitle =>
      'Аркуш, на якому друкується експортований PDF, для всіх бібліотек';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Експортовано до $place';
  @override
  String exportFailed(Object error) => 'Експорт не вдався: $error';
  @override
  String get exportSelectionName => 'Вибране';
  @override
  String get exportLibraryTitle => 'Експортувати бібліотеку…';
  @override
  String get exportNoteTitle => 'Експортувати нотатку…';
  @override
  String get exportNoteOpenOne => 'Відкрийте нотатку, щоб її експортувати';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Книга без метаданих';
  @override
  String get exportEpubNoIndex =>
      'У цій теці немає index.md у її корені. Книга матиме назву теки '
      'і не матиме автора, обкладинки чи серії.';
  @override
  String get exportEpubNoFrontmatter =>
      'У index.md немає frontmatter. Книга матиме назву теки і не '
      'матиме автора, обкладинки чи серії.';
  @override
  String get exportAnyway => 'Усе одно експортувати';
  @override
  String get exportPdfPicture =>
      'PDF — це зображення сторінок; встановіть браузер, щоб текст можна '
      'було виділяти.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Рушій PDF не впорався ($reason): нотатку намальовано як '
      'зображення.';

  @override
  String get exportPdfNoEngineTitle => 'PDF як зображення';

  @override
  String get exportPdfNoEngine =>
      'На цій машині не знайдено браузера. Нотатка малюється як '
      'зображення сторінок: текст не можна виділити чи шукати, а '
      'довга нотатка триває довше.';
  @override
  String get lintFixAll => 'Виправити все';
  @override
  String get lintTooLong => 'Ця нотатка надто довга, щоб перевіряти її тут.';
  @override
  String get formatNoteAlreadyTidy => 'Нотатка вже була впорядкована.';
  @override
  String get lintRulesTitle => 'Правила Markdown';
  @override
  String get lintRulesSubtitle =>
      'Що виправляє впорядкування: порожні рядки в списках, позначки завдань, '
      'проміжки після маркера та блоки коду.';
  @override
  String get lintRulesReset => 'Відновити типові';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Усі $all' : '$on з $all';
  @override
  String get lintRuleTightLists => 'Щільні списки';
  @override
  String get lintRuleTaskMarker => 'Позначки завдань';
  @override
  String get lintRuleListSpacing => 'Проміжки в списках';
  @override
  String get lintRuleClosingFence => 'Закриття блоку коду';
  @override
  String get lintRuleFenceLanguage => 'Мова блоку коду';
  @override
  String get lintRuleJoinWrappedItems =>
      'Об’єднувати перенесені елементи списку';
  @override
  String get lintRuleJoinParagraphLines => 'Об’єднувати перенесені абзаци';
  @override
  String get lintRuleSplitParagraphLines => 'Розділяти рядки на абзаци';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Перетворювати примусові розриви рядка на абзаци';
  @override
  String get tidyOnCloseTitle => 'Упорядковувати Markdown під час закриття';
  @override
  String get tidyOnCloseSubtitle =>
      'Коли ви закриваєте нотатку, яку редагували, її Markdown '
      'упорядковується, як командою «Упорядкувати Markdown». Нотатки понад '
      '4 МБ залишаються як є.';
  @override
  String get typewriterSubtitle =>
      'Рядок, який ви пишете, залишається посередині редактора';
  @override
  String get zenMode => 'Режим дзен';
  @override
  String get zoomIn => 'Збільшити';
  @override
  String get zoomOut => 'Зменшити';
  @override
  String get zoomReset => 'Скинути масштаб';
  @override
  String get zenModeEnter => 'Увійти в режим дзен';
  @override
  String get zenModeLeave => 'Вийти з режиму дзен';
  @override
  String get keySpace => 'Пробіл';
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
  String get keyArrowUp => 'Угору';
  @override
  String get keyArrowDown => 'Униз';
  @override
  String get keyArrowLeft => 'Ліворуч';
  @override
  String get keyArrowRight => 'Праворуч';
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
  String get shortcutNone => 'Немає скорочення';
  @override
  String get shortcutRestoreDefaults => 'Відновити типові';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Повернути всі скорочення, як їх постачає Niman?';
  @override
  String get shortcutRevert => 'Повернути типове';
  @override
  String get shortcutClear => 'Видалити скорочення';
  @override
  String get shortcutCapturePrompt =>
      'Натисніть клавіші. Esc і Tab теж записуються: вийти можна кнопкою '
      '«Скасувати».';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Додайте Ctrl, Alt або Meta: одна клавіша — для набору тексту.';
  @override
  String get shortcutMove => 'Перемістити';
  @override
  String get shortcutUseAnyway => 'Усе одно використати';
  @override
  String get shortcutUndo => 'Скасувати дію';
  @override
  String get shortcutRedo => 'Повторити';
  @override
  String shortcutCaptureTitle(String command) => 'Клавіші для «$command»';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys уже належить «$other». Перемістити сюди? «$other» залишиться '
      'без скорочення.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys також «$what» у текстових полях і редакторі. Там його візьме '
      'ваша команда.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys також «$what» у текстових полях і редакторі. Там його візьме ця '
      'клавіша курсора.';
  @override
  String get openFileMissing => 'Файлу цієї нотатки немає на диску';
  @override
  String get openFileFailed => 'Не вдалося відкрити цю нотатку поза Niman';
  @override
  String get attachmentUnreadable => 'Не вдалося показати цей файл.';
  @override
  String get attachmentMissing => 'Цього файлу немає на диску.';
  @override
  String get attachmentOpenFailed => 'Не вдалося відкрити цей файл поза Niman.';
  @override
  String get pictureEditAction => 'Повернути й обрізати';
  @override
  String get pictureRotateLeft => 'Повернути ліворуч';
  @override
  String get pictureRotateRight => 'Повернути праворуч';
  @override
  String get pictureSaveCopy => 'Зберегти як копію';
  @override
  String get pictureReplace => 'Замінити оригінал';
  @override
  String pictureSaved(String name) => 'Збережено як $name';
  @override
  String get pictureReplaced => 'Замінено. Старе зображення в кошику.';
  @override
  String get pictureEditFailed => 'Не вдалося зберегти зображення.';
  @override
  String get copyPlaceLink => 'Копіювати посилання на це місце';
  @override
  String get placeLinkCopied => 'Посилання скопійовано';
  @override
  String pdfPageLabel(String name, int page) => '$name, с. $page';
  @override
  String get annotationsFolderTitle => 'Тека анотацій';
  @override
  String get annotationsFolderSubtitle =>
      'Нотатки з анотаціями до PDF чи книги';
  @override
  String get captureFolderTitle => 'Тека вебзбережень';
  @override
  String get captureFolderSubtitle =>
      'Вебсторінки й цитати, збережені як нові нотатки';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Тека експорту';
  @override
  String get exportOpensInSubtitle =>
      'Де відкривається вікно збереження експорту';
  @override
  String get exportOpensInSystem => 'Там, де його відкриє система';
  @override
  String get exportOpensInLibrary => 'Тека цієї бібліотеки';
  @override
  String get annotationNoteSuffix => 'Анотація';
  @override
  String get annotateAction => 'Анотувати';
  @override
  String get annotationCommentHint => 'Ваш коментар';
  @override
  String get annotationSaved => 'Анотацію збережено';
  @override
  String get annotationOpenNote => 'Відкрити нотатку';
  @override
  String get annotationFailed => 'Не вдалося зберегти анотацію';

  @override
  String get bookmarks => 'Закладки';

  @override
  String get bookmark => 'Закладка';

  @override
  String get bookmarkAdd => 'Поставити тут закладку';

  @override
  String get bookmarkRemove => 'Вилучити закладку';

  @override
  String get bookmarkRemoved => 'Закладку вилучено';

  @override
  String get bookmarkFailed => 'Не вдалося зберегти закладку';

  @override
  String get bookmarkNeedsLibrary =>
      'Додайте до бібліотеки, щоб зберігати закладки.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Читати в режимі інкогніто';

  @override
  String get incognitoStop => 'Вимкнути режим інкогніто';

  @override
  String get incognitoOn => 'Інкогніто: місце читання не зберігається';

  @override
  String get incognitoTurnOff => 'Вимкнути';

  @override
  String get incognitoAsk =>
      'Повернутися до збереженого місця чи продовжити звідси? Якщо '
      'продовжити, збереженим стане це місце.';

  @override
  String get incognitoGoBack => 'Повернутися до збереженого місця';

  @override
  String get incognitoGoOn => 'Продовжити звідси';

  @override
  String get bookmarksFilter => 'Фільтр закладок';

  @override
  String get bookmarksEmpty =>
      'Закладок ще немає. Кнопка закладки зберігає місце, яке ви читаєте.';

  @override
  String get bookmarkRename => 'Перейменувати закладку';

  @override
  String get movedToTrash => 'Переміщено в кошик';
  @override
  String get movedMessage => 'Переміщено';
  @override
  String treeMarkedCount(int count) => 'Вибрано: $count';
  @override
  String get holidaysTitle => 'Свята';
  @override
  String get holidaysShownTitle => 'Святкові прикраси';
  @override
  String get holidaysShownSubtitle =>
      'Малюнок на головній у свята, ніколи в нотатках';
  @override
  String get holidaysMotionTitle => 'Анімація';
  @override
  String get holidaysMotionSubtitle => 'Раз на день, менше трьох секунд';
  @override
  String get holidaysDaysTitle => 'Дні';
  @override
  String get holidaysDaysSubtitle =>
      'Спочатку свята твоєї мови, вибирай по одному';
  @override
  String holidaysDaysValue(int on, int all) => '$on з $all';
  @override
  String get holidaysForEveryone => 'Для всіх';
  @override
  String get holidaysForLanguage => 'Для твоєї мови';
  @override
  String get holidaysOthers => 'Інші';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Новий рік',
    Holiday.valentine => 'День святого Валентина',
    Holiday.easter => 'Великдень',
    Holiday.bookDay => 'День книги',
    Holiday.halloween => 'Гелловін',
    Holiday.christmas => 'Різдво',
    Holiday.epiphany => 'Богоявлення',
    Holiday.lunarNewYear => 'Місячний Новий рік',
    Holiday.carnival => 'Карнавал',
    Holiday.firstMarch => 'Перше березня (Mărțișor)',
    Holiday.midsummer => 'Середина літа',
    Holiday.diwali => 'Дівалі',
    Holiday.saintNicholas => 'Святий Миколай',
  };
  @override
  String get treeBoxesTitle => 'Прапорці завжди видимі';
  @override
  String get treeBoxesSubtitle =>
      'Прапорець у кінці кожного рядка списку файлів позначає його кліком; '
      "відкриття нотатки зберігає позначки. Лише на комп'ютері.";
  @override
  String get selectRowAction => 'Вибрати';
  @override
  String get selectAllInFolderAction => 'Вибрати всі файли в папці';
  @override
  String get deselectInFolderAction => 'Зняти вибір із файлів у папці';
  @override
  String get selectionCloseTooltip => 'Зняти весь вибір';
  @override
  String get deletedMessage => 'Видалено';
  @override
  String deleteForeverConfirm(String name) => '$name буде остаточно видалено';

  @override
  String deleteNotesToo(int count) =>
      'Також видалити повʼязані нотатки ($count)';

  @override
  String get deleteFileOnly => 'Видалити лише файл';
  @override
  String get chooseDestination => 'Обрати призначення';
  @override
  String get libraryRoot => 'Корінь бібліотеки';
  @override
  String moveTitle(String name) => 'Перемістити $name';
  @override
  String headingLevelLabel(int level) => 'Рівень заголовка $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Швидкої нотатки ще немає. Оберіть існуючу нотатку або створіть '
      'нову — швидка нотатка відкриватиметься тут.';
  @override
  String get quickNoteChooseAction => 'Обрати нотатку…';
  @override
  String get quickNoteCreateAction => 'Створити нову нотатку…';
  @override
  String get quickNoteNewTitle => 'Нова швидка нотатка';
  @override
  String get quickNotePickerTitle => 'Вибір швидкої нотатки';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Нова папка';
  @override
  String get folderPickerEmpty => 'Папок ще немає';
  @override
  String get folderPickerFilter => 'Фільтр папок';
  @override
  String get listFolderTitle => 'Папка списків';
  @override
  String get attachmentsFolderTitle => 'Папка вкладень';

  // Trash (M1).
  @override
  String get trashEmpty => 'Кошик порожній';
  @override
  String get trashFilterHint => 'Фільтр за назвою';
  @override
  String get trashNoMatches => 'Нічого не знайдено';
  @override
  String get trashEmptyAction => 'Очистити кошик';
  @override
  String get trashEmptyConfirm =>
      'Це остаточно видалить усе в кошику, включно з елементами, які Niman '
      'туди не покладав.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name буде остаточно видалено (без відновлення)';
  @override
  String get trashDeletePermanently => 'Видалити остаточно';
  @override
  String get trashActionFailed => 'Не вдалося відновити або видалити нотатку';
  @override
  String get trashEmptyFailed => 'Не вдалося спорожнити кошик';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Відкрийте папку з Markdown-нотатками як бібліотеку';
  @override
  String get openLibraryExisting => 'Відкрити існуючу';
  @override
  String get openLibraryCreate => 'Створити нову';
  @override
  String get openLibraryCreateTitle => 'Створити нову бібліотеку';
  @override
  String get openLibraryFolderName => 'Назва папки';
  @override
  String get openLibraryChooseFolder => 'Обрати папку бібліотеки';
  @override
  String get openLibraryNoneInDocuments =>
      'Тут ще немає бібліотеки: створіть її.';
  @override
  String get openLibraryChooseParent =>
      'Оберіть папку, в якій буде створено бібліотеку';
  @override
  String get openLibraryUnsupported =>
      'Ця папка не підтримується. Оберіть папку зі сховища пристрою.';
  @override
  String get indexingTitle => 'Індексація…';
  @override
  String get indexingPartial =>
      'Індексація ще триває: результати можуть бути неповними.';
  @override
  String indexingCount(int done, int total) => '$done / $total нотаток';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Ваші бібліотеки';
  @override
  String get libraryUnreachable => 'Недоступна';
  @override
  String get libraryOpenedToday => 'Відкрита сьогодні';
  @override
  String get libraryOpenedYesterday => 'Відкрита вчора';
  @override
  String libraryOpenedDaysAgo(int days) => 'Відкрита $days днів тому';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Відкрита ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Зараз відкрита';
  @override
  String get switchLibraryTitle => 'Змінити бібліотеку';
  @override
  String get libraryForget => 'Забути';
  @override
  String libraryForgetTitle(String name) => 'Забути «$name»?';
  @override
  String get libraryForgetExplained =>
      'Вона зникне з цього списку. Папка, нотатки й налаштування '
      'бібліотеки лишаються недоторканими, і повторне відкриття повертає '
      'її на місце.';

  @override
  String get libraryForgetOpenExplained =>
      'Ця бібліотека зараз відкрита: спочатку вона закриється, а потім '
      'зникне зі списку. Тека, нотатки та налаштування бібліотеки в ній '
      'залишаються недоторканими, і повторне відкриття поверне її назад.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Дозволити доступ до файлів';
  @override
  String get storageAccessNeeded =>
      'Niman не може читати ваші нотатки без «Доступу до всіх файлів». '
      'Дозвольте це, щоб відкрити бібліотеку.';
  @override
  String get storageAccessExplained =>
      'Niman читає ваші нотатки як звичайні файли, тому Android має дати '
      'доступ до всіх файлів. Нічого не надсилається, і читається лише '
      'обрана папка бібліотеки.';
  @override
  String folderAccessDenied(Object error) =>
      'Система не дозволила доступ до папки: $error';
  @override
  String folderPickFailed(Object error) => 'Вибір папки не вдався: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Шлях бібліотеки';
  @override
  String get reindexTitle => 'Переіндексувати зараз';
  @override
  String get reindexDone => 'Переіндексацію завершено';
  @override
  String get reindexFailed => 'Не вдалося перечитати бібліотеку';
  @override
  String get closeLibraryTitle => 'Закрити бібліотеку';
  @override
  String get exportLogTitle => 'Експортувати журнал налагодження';
  @override
  String get exportLogSubtitle =>
      'Збережіть зареєстровані події у файл, який оберете';
  @override
  String get exportLogEmpty => 'Буфер журналу порожній';
  @override
  String get quickNoteUnset => 'Не задано';
  @override
  String exportLogDone(Object target) => 'Журнал експортовано в $target';
  @override
  String exportLogFailed(Object error) => 'Експорт не вдався: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      '«$term» не має точного збігу цілого слова';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Замінено $occurrences появи «$term» у $notes нотатках';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped відкритих нотаток пропущено)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '«$term» не має точного збігу цілого слова'
      '${only == null ? '' : ' — знайдено лише $only'}';
  @override
  String get replaceScopeWholeLibrary => 'уся бібліотека';
  @override
  String replaceScopeNote(String note) => 'у $note';
  @override
  String replaceScopeNotes(int count) => count % 10 == 1 && count % 100 != 11
      ? 'у $count нотатці'
      : 'у $count нотатках';
  @override
  String replaceWriteFailed(int count) => count % 10 == 1 && count % 100 != 11
      ? ' ($count нотатку не вдалося записати)'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? ' ($count нотатки не вдалося записати)'
      : ' ($count нотаток не вдалося записати)';

  // About (issue #80).
  @override
  String get versionTitle => 'Версія';
  @override
  String get changelogTitle => 'Журнал змін';
  @override
  String get changelogEmpty => 'Записи журналу змін недоступні';
  @override
  String get changelogProjectsNotice =>
      'Проєкти активно розробляються: їхня робота ще може змінитися в '
      'наступних оновленнях.';

  @override
  String changelogWhatsNew(String version) => 'Новини у версії $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Історія';
  @override
  String get noteMenuTooltip => 'Дії з нотаткою';
  @override
  String get historyCurrentVersion => 'Поточна версія';
  @override
  String get historyCurrentSubtitle => 'Нотатка в її поточному стані';
  @override
  String get historyToday => 'Сьогодні';
  @override
  String get historyYesterday => 'Вчора';
  @override
  String get historyReasonSession => 'до редагування';
  @override
  String get historyReasonInterval => 'під час редагування';
  @override
  String get historyReasonRestore => 'до відновлення';
  @override
  String get historyReasonSync => 'до синхронізації';
  @override
  String get historyReasonReplace => 'до заміни';
  @override
  String get historyReasonExternal => 'змінено поза Niman';
  @override
  String get historyReasonUnknown => 'віднайдена';
  @override
  String get historySyncBase => 'база синхронізації';
  @override
  String get historyEmpty =>
      'Версій ще немає. Niman зберігає одну, коли ви починаєте редагувати '
      'нотатку, а далі щонайбільше одну раз на кілька хвилин, поки ви '
      'пишете.';
  @override
  String historyKept(int kept, int limit) =>
      'Збережено версій: $kept із $limit';
  @override
  String get historyBaseKept => 'База синхронізації зберігається понад ліміт.';
  @override
  String get historyOff =>
      'Історію вимкнено для цієї бібліотеки '
      '(Налаштування, Кошик і хронологія).';
  @override
  String get historyKeepAction => 'Зберегти цю версію…';
  @override
  String get historyKeepTitle => 'Зберегти версію як';
  @override
  String historyKeptDone(String name) => 'Збережено як "$name"';
  @override
  String get historyReasonKept => 'збережено вручну';
  @override
  String get historyKeptRelease => 'Більше не зберігати';
  @override
  String get historyCompareTooltip => 'Порівняти дві версії';
  @override
  String get historyCompareAction => 'Порівняти';
  @override
  String get historyComparePick => 'Виберіть дві версії для порівняння';
  @override
  String get historyCompareVersionsSubtitle =>
      'Що змінилося від старішої до новішої версії';
  @override
  String get historyLoadFailed => 'Не вдалося прочитати історію';
  @override
  String get historyCompareSubtitle => 'Порівняно з поточною версією';
  @override
  String get historyTabChanges => 'Зміни';
  @override
  String get historyTabVersion => 'Версія';
  @override
  String get historyNoChanges => 'Текст такий самий, як у поточній версії.';
  @override
  String get historyRestoreAction => 'Відновити цю версію';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Відновити версію від $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Спершу поточний текст збережеться в історії, тож ви завжди зможете '
      'повернутися.';
  @override
  String get historyRestoreConfirm => 'Відновити';
  @override
  String historyRestored(String when) => 'Відновлено версію від $when';
  @override
  String get historyRestoreFailed => 'Не вдалося відновити версію';
  @override
  String get actionUndo => 'Скасувати';
  @override
  String diffLineRange(int start, int end) => 'Рядки $start–$end';
  @override
  String diffLineSingle(int line) => 'Рядок $line';
  @override
  String diffUnchanged(int count) => switch ((count % 10, count % 100)) {
    (_, >= 11 && <= 14) => '$count незмінених рядків',
    (1, _) => '$count незмінений рядок',
    (>= 2 && <= 4, _) => '$count незмінені рядки',
    _ => '$count незмінених рядків',
  };
  @override
  String get historyTakeHunk => 'Відновити тут';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Відновити 1 зміну' : 'Відновити $count змін';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Вибрані зміни повертаються до тексту цієї версії. Нотатку в її '
      'теперішньому вигляді спершу збережено як версію, тож це можна '
      'скасувати.';
  @override
  String get historyNoteChangedReloaded =>
      'Нотатка змінилася, поки ти був тут — порівняння оновлено.';
  @override
  String get historyVersionsTitle => 'Скільки версій зберігати';
  @override
  String get historyVersionsSubtitle => 'Для кожної нотатки';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Жодної' : '$count';
  @override
  String get historyIntervalTitle => 'Нова версія щонайбільше раз на';
  @override
  String get historyIntervalSubtitle =>
      'Поки ви пишете; на початку редагування нотатки версія зберігається '
      'завжди';
  @override
  String get historyIntervalOff => 'Жодна версія не зберігається';
  @override
  String historyIntervalValue(int minutes) => '$minutes хв';
  @override
  String get settingsSectionTranscription => 'Транскрипція';
  @override
  String get transcriptionModelTitle => 'Модель';
  @override
  String get transcriptionModelNone => 'Немає';
  @override
  String get transcriptionLanguageTitle => 'Мова';
  @override
  String get transcriptionLanguageSubtitle =>
      'Мова, якою говорять у ваших записах. Вказати її точніше, ніж визначати '
      'автоматично.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Як у застосунку ($language)';
  @override
  String get transcriptionLanguageDetect => 'Визначати автоматично';
  @override
  String get transcriptionModelsTitle => 'Моделі транскрипції';
  @override
  String transcriptionModelsUsed(String size) => 'Зайнято $size';
  @override
  String get transcriptionModelsInstalled => 'Завантажені';
  @override
  String get transcriptionModelsDownloading => 'Завантажуються';
  @override
  String get transcriptionModelsAvailable => 'Доступні';
  @override
  String get transcriptionModelsFooter =>
      'Моделі залишаються в сховищі застосунку на цьому пристрої. Вони не '
      'копіюються до бібліотеки і не синхронізуються.';
  @override
  String get transcriptionModelDefault => 'Типова';
  @override
  String get transcriptionModelSlow => 'Повільна';
  @override
  String get transcriptionModelHintTiny => 'Найшвидша, найменш точна';
  @override
  String get transcriptionModelHintBase => 'Добрий баланс швидкості й точності';
  @override
  String get transcriptionModelHintSmall =>
      'Точніша, приблизно в 3× повільніша';
  @override
  String get transcriptionModelHintMedium => 'Дуже точна, повільна на телефоні';
  @override
  String get transcriptionModelHintLarge =>
      "Найточніша, потребує багато пам'яті";
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Видалити модель $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Звільниться $size. Ви зможете завантажити модель знову пізніше.';
  @override
  String get downloadFailed =>
      "Не вдалося завантажити. Перевірте з'єднання і спробуйте ще раз.";
  @override
  String get actionRetry => 'Спробувати ще раз';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => "З'єднання втрачено, повторна спроба…";
  @override
  String downloadPaused(String progress) => 'Призупинено на $progress';
  @override
  String get actionResume => 'Продовжити';
  @override
  String get audioTranscribe => 'Транскрибувати';
  @override
  String get audioTrim => 'Обрізати';
  @override
  String get audioTrimWavOnly => 'Обрізати можна лише WAV-кліпи';
  @override
  String get audioTrimFailed => 'Не вдалося обрізати кліп.';
  @override
  String get audioTrimReplaced => 'Замінено. Старий кліп у кошику.';
  @override
  String get audioTranscriptNote => 'Зберегти транскрипцію як нотатку';
  @override
  String audioTranscriptNoteExists(String name) => '$name уже існує. Замінити?';
  @override
  String get audioTranscriptNoteFailed => 'Не вдалося зберегти нотатку.';
  @override
  String get audioTranscribeUnsupported => 'На цьому пристрої лише записи WAV';
  @override
  String get transcriptionQueued => 'У черзі';
  @override
  String get transcriptionPreparing => 'Підготовка аудіо…';
  @override
  String transcriptionRunning(int percent) => 'Транскрибування… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Завантаження $model · $percent%';
  @override
  String get transcriptionSaved => 'Транскрипцію додано до опису';
  @override
  String get transcriptionNoSpeech => 'У цьому записі мовлення не розпізнано';
  @override
  String get transcriptionFailed => 'Не вдалося транскрибувати';
  @override
  String get transcriptionPickModelTitle => 'Виберіть модель';
  @override
  String get transcriptionPickModelBody =>
      'Транскрибування відбувається на цьому пристрої, запис ніколи не '
      'надсилається. Модель завантажується лише один раз.';
  @override
  String get transcriptionPickModelAction => 'Завантажити й транскрибувати';
  @override
  String get transcriptionModelRecommended => 'Рекомендовано';
  @override
  String get transcriptionExistingTitle => 'Цей запис уже має опис';
  @override
  String get transcriptionExistingBody =>
      'Замінити його транскрипцією чи додати транскрипцію під ним?';
  @override
  String get transcriptionAppend => 'Додати нижче';
  @override
  String get transcriptionReplace => 'Замінити';
  @override
  String get settingsSectionSync => 'Синхронізація';
  @override
  String get syncNotConfigured => 'Не налаштовано для цієї бібліотеки';
  @override
  String get syncNeverSynced => 'Ще не синхронізовано';
  @override
  String syncLastSynced(String when) => 'Синхронізовано $when';
  @override
  String get syncRunning => 'Синхронізація…';
  @override
  String syncScreenSubtitle(String library) => 'Бібліотека $library';
  @override
  String get syncUrlLabel => 'Адреса папки';
  @override
  String get syncUrlRequired => 'Введіть адресу сервера';
  @override
  String get syncUrlHint =>
      'Папка має існувати. Скопіюйте адресу так, як її показує '
      'сервер.';
  @override
  String get syncBackendWebdav => 'Сервер WebDAV';
  @override
  String get syncBackendFolder => 'Локальна тека';
  @override
  String get syncFolderLabel => 'Тека';
  @override
  String get syncFolderChoose => 'Вибрати теку…';
  @override
  String get syncFolderHint =>
      'Тека на цьому пристрої, яку синхронізує інший інструмент — Syncthing, '
      'Dropbox, OneDrive, Google Drive. Бібліотека синхронізується з нею, як '
      'із сервером.';
  @override
  String get syncFolderRequired => 'Спершу виберіть теку';
  @override
  String get syncHttpWarning =>
      'Незашифроване з’єднання: прийнятно через VPN або в '
      'локальній мережі.';
  @override
  String get syncUserLabel => 'Користувач';
  @override
  String get syncUserHint =>
      'Залиште порожнім, якщо сервер не вимагає облікових даних.';
  @override
  String get syncPasswordLabel => 'Пароль';
  @override
  String get syncPasswordHint =>
      'Зберігається у сховищі ключів цього пристрою, ніколи у '
      'файлах бібліотеки.';
  @override
  String get syncPasswordKeepHint =>
      'Залиште порожнім, щоб лишити збережений пароль.';
  @override
  String get syncShowPassword => 'Показати пароль';
  @override
  String get syncHidePassword => 'Приховати пароль';
  @override
  String get syncTestAction => 'Перевірити з’єднання';
  @override
  String get syncTesting => 'Перевірка…';
  @override
  String get syncRetargetWarning =>
      'З новою адресою чи користувачем наступна синхронізація '
      'почнеться спочатку, як перша.';
  @override
  String get syncTestOk => 'З’єднання працює';
  @override
  String get syncModeFull => 'Повний режим';
  @override
  String get syncModeCompatible => 'Сумісний режим';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Читання, запис і видалення';
  @override
  String get syncCapEtags => 'Відбитки файлів (ETag)';
  @override
  String get syncCapNoEtags => 'Без відбитків файлів (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Порівнює розмір і дату; у разі сумніву завантажує знову';
  @override
  String get syncCapGuarded => 'Захищений запис';
  @override
  String get syncCapUnguarded => 'Незахищений запис';
  @override
  String get syncCapUnguardedDetail =>
      'Перевіряє файл на сервері безпосередньо перед записом';
  @override
  String get syncCapMove => 'Перейменовує без повторного вивантаження';
  @override
  String get syncCapNoMove => 'Без перейменування на сервері';
  @override
  String get syncCapNoMoveDetail =>
      'Перейменування стає видаленням і новим вивантаженням';
  @override
  String get syncCompatibleNote =>
      'У сумісному режимі синхронізація працює так само, лише з '
      'кількома додатковими запитами.';
  @override
  String get syncTestInvalidUrl => 'Недійсна адреса';
  @override
  String get syncTestInvalidUrlHint =>
      'Введіть адресу http:// або https:// без імені користувача '
      'й пароля.';
  @override
  String get syncTestOffline => 'Сервер недоступний';
  @override
  String get syncTestOfflineHint =>
      'VPN увімкнено? Адреса 10.x або 192.168.x працює лише з '
      'тієї самої мережі.';
  @override
  String get syncTestAuth => 'Користувача або пароль відхилено';
  @override
  String get syncTestAuthHint => 'Перевірте їх і спробуйте знову.';
  @override
  String get syncTestNotFound => 'Папки не існує';
  @override
  String get syncTestNotFoundHint =>
      'Створіть її на сервері або виправте адресу.';
  @override
  String get syncTestUnsupported => 'Це не папка WebDAV';
  @override
  String get syncTestUnsupportedHint => 'Сервер відповідає, але не як WebDAV.';
  @override
  String get syncTestFailed => 'Перевірка не вдалася';
  @override
  String get syncSaveFailed =>
      'Налаштування не збережено: пароль не вдалося зберегти тут.';
  @override
  String get syncTestCertificate => 'Сертифікат не є довіреним';
  @override
  String get syncTestCertificateHint =>
      'Сертифікат не вдається перевірити. Довіряйте йому, лише якщо його '
      'відбиток збігається з тим, що показує сервер.';
  @override
  String get syncCertTrustTitle => 'Довіряти цьому сертифікату?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Сертифікат для $host не вдається перевірити.\n\nВідбиток '
      'SHA-256:\n$fingerprint\n\nДовіряйте йому, лише якщо це очікуваний '
      'сертифікат. Niman приймає лише цей сертифікат для цього '
      'призначення й жодного іншого.';
  @override
  String get syncCertTrustAction => 'Довіряти цьому сертифікату';
  @override
  String get syncCertTrustedTitle => 'Сертифікат довірений';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Забути цей сертифікат?';
  @override
  String get syncCertForgetBody =>
      'Це призначення знову перевіряється проти сховища сертифікатів пристрою, '
      'і самопідписаний сертифікат доведеться підтвердити ще раз. Більше '
      'нічого не змінюється.';
  @override
  String get syncCertForgetAction => 'Забути';
  @override
  String get syncNowAction => 'Синхронізувати зараз';
  @override
  String get syncSectionServer => 'Сервер';
  @override
  String get syncServerRow => 'Адреса, користувач і пароль';
  @override
  String get syncRetestTitle => 'Перевірити сервер знову';
  @override
  String syncProbedAgo(String when) => 'Остання перевірка $when';
  @override
  String get syncDisconnectTitle => 'Від’єднати цю бібліотеку';
  @override
  String get syncDisconnectSubtitle => 'Файли лишаються тут і на сервері';
  @override
  String get syncDisconnectConfirmTitle => 'Від’єднати синхронізацію?';
  @override
  String get syncDisconnectConfirmBody =>
      'Ця бібліотека перестане синхронізуватися на цьому '
      'пристрої. Жоден файл не буде видалено ні тут, ні на '
      'сервері. Якщо ви під’єднаєте її знову, перша '
      'синхронізація почнеться спочатку.';
  @override
  String get syncDisconnectConfirm => 'Від’єднати';
  @override
  String get syncFirstTitle => 'Перша синхронізація';
  @override
  String get syncFirstIntro => 'Бібліотеку порівняно з папкою на сервері:';
  @override
  String get syncFirstUpload => 'Вивантажити';
  @override
  String get syncFirstDownload => 'Завантажити';
  @override
  String get syncFirstBoth => 'З обох боків';
  @override
  String get syncFirstBothHint =>
      'Однакові: без передавання. Різні: потрібно розв’язати';
  @override
  String get syncFirstNoDelete =>
      'Перша синхронізація нічого не видаляє ні тут, ні на '
      'сервері.';
  @override
  String get syncStartAction => 'Почати';
  @override
  String syncMassTrashTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Перемістити $count файл у кошик?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Перемістити $count файли у кошик?'
      : 'Перемістити $count файлів у кошик?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'На сервері бракує $count із $total синхронізованих '
      'файлів. Зазвичай це означає хибну адресу, непідключений '
      'диск NAS або випадково спорожнену папку.';
  @override
  String get syncMassTrashHint =>
      'Якщо ви справді видалили їх на іншому пристрої, '
      'підтвердьте: тут вони потраплять у кошик.';
  @override
  String get syncMassTrashConfirm => 'Перемістити в кошик';
  @override
  String syncMassDeleteTitle(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Видалити $count файл із сервера?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Видалити $count файли із сервера?'
      : 'Видалити $count файлів із сервера?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Тут бракує $count із $total синхронізованих файлів. Якщо '
      'ви їх не видаляли, скасуйте й перевірте папку бібліотеки.';
  @override
  String get syncMassDeleteConfirm => 'Видалити із сервера';
  @override
  String get syncStageConnecting => 'Підключення до сервера…';
  @override
  String get syncStageComparing => 'Порівняння із сервером…';
  @override
  String syncStageApplying(int done, int total) =>
      'Синхронізація · $done із $total';
  @override
  String get syncStatusWarnings => 'Синхронізовано з попередженнями';
  @override
  String syncConflictsHeader(int count) => 'Змінено тут і на сервері · $count';
  @override
  String get syncConflictHint => 'Жодну з версій не змінено';
  @override
  String get syncResolveAction => 'Розв’язати';
  @override
  String syncFailuresHeader(int count) => 'Не синхронізовано · $count';
  @override
  String get syncFailuresHint =>
      'Повторна спроба під час наступної синхронізації';
  @override
  String get syncAbortAuth => 'Сервер відхилив пароль';
  @override
  String get syncAbortMissingPassword => 'Пароль не збережено';
  @override
  String get syncAbortOffline => 'Сервер недоступний';
  @override
  String get syncAbortRemoteMissing => 'Папки на сервері більше немає';
  @override
  String get syncAbortUnsupported => 'Сервер більше не працює як WebDAV';
  @override
  String get syncAbortFailed => 'Синхронізація не вдалася';
  @override
  String get syncAbortNotConfirmed => 'Синхронізацію скасовано';
  @override
  String get syncAbortNothingTouched =>
      'Жоден файл не змінено. Ваші зміни лишаються тут до '
      'наступної успішної синхронізації.';
  @override
  String syncLastSuccess(String when) => 'Остання успішна синхронізація $when';
  @override
  String get syncNoSuccessYet => 'Ще жодної успішної синхронізації';
  @override
  String get syncUpdatePasswordAction => 'Оновити пароль';
  @override
  String get syncRetryAction => 'Спробувати знову';
  @override
  String get syncOpenSettingsAction => 'Налаштування';
  @override
  String syncTrashedSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Синхронізовано · $count файл, видалений деінде, у кошику'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Синхронізовано · $count файли, видалені деінде, у кошику'
      : 'Синхронізовано · $count файлів, видалених деінде, у кошику';
  @override
  String syncConflictsSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Синхронізовано · $count конфлікт потрібно розв’язати'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Синхронізовано · $count конфлікти потрібно розв’язати'
      : 'Синхронізовано · $count конфліктів потрібно розв’язати';
  @override
  String get syncShowAction => 'Показати';
  @override
  String get syncConflictTitle => 'Розв’язати конфлікт';
  @override
  String get syncConflictBinary =>
      'Це не текстовий файл: виберіть, яку копію залишити.';
  @override
  String get syncConflictKeepNote =>
      'Копія, яку ви не залишите, лишиться в історії нотатки.';
  @override
  String get syncKeepLocal => 'Залишити версію цього пристрою';
  @override
  String get syncKeepRemote => 'Залишити версію сервера';
  @override
  String get syncConflictLoadFailed => 'Не вдалося прочитати обидві версії';
  @override
  String get syncResolveFailed => 'Не вдалося розв’язати конфлікт';
  @override
  String get syncResolved => 'Конфлікт розв’язано';
  @override
  String get syncConflictMoved =>
      'Одна з версій тим часом змінилася: конфлікт прочитано знову, виберіть '
      'ще раз.';
  @override
  String get syncSectionWhen => 'Коли синхронізувати';
  @override
  String get syncAutoTitle => 'Автоматично';
  @override
  String get syncAutoSubtitle =>
      'Після змін, під час відкриття та через проміжки часу';
  @override
  String get syncIntervalTitle => 'Перевіряти сервер кожні';
  @override
  String get syncIntervalSubtitle => 'Лише поки програма відкрита';
  @override
  String get syncIntervalDialogBody =>
      'Щоб бачити зміни, зроблені на інших пристроях, поки програма відкрита. '
      'З «Ніколи» — лише після змін і під час відкриття.';
  @override
  String syncIntervalMinutes(int count) => switch ((count % 10, count % 100)) {
    (_, >= 11 && <= 14) => '$count хвилин',
    (1, _) => '$count хвилина',
    (>= 2 && <= 4, _) => '$count хвилини',
    _ => '$count хвилин',
  };
  @override
  String get syncIntervalNever => 'Ніколи';
  @override
  String get syncWifiOnlyTitle => 'Лише через Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Через мобільні дані синхронізувати лише вручну';
  @override
  String syncPendingChanges(int count) => switch ((count % 10, count % 100)) {
    (_, >= 11 && <= 14) => '$count змін чекає',
    (1, _) => '$count зміна чекає',
    (>= 2 && <= 4, _) => '$count зміни чекають',
    _ => '$count змін чекає',
  };
  @override
  String syncRetryIn(String wait) => 'наступна спроба через $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds с';
  @override
  String syncWaitMinutes(int minutes) => '$minutes хв';
  @override
  String get syncWaitingForWifi => 'Очікування Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Очікування з’єднання';
  @override
  String get syncMobileDataHint =>
      '«Синхронізувати зараз» усе одно використовує мобільні дані.';
  @override
  String get syncQueueKeptHint =>
      'Зміни залишаються тут, навіть якщо ви закриєте програму, і вирушають '
      'самі, коли сервер відповість.';
  @override
  String get syncAutoPaused => 'Автоматична синхронізація призупинена';
  @override
  String get syncPausedAuthHint =>
      'Вона відновиться, коли ви оновите пароль або синхронізуєте вручну.';
  @override
  String get syncPausedServerHint =>
      'Вона відновиться, коли ви виправите адресу або синхронізуєте вручну.';
  @override
  String get syncPausedConfirmHint =>
      '«Синхронізувати зараз» покаже, що буде вилучено, і спершу запитає.';
  @override
  String get syncNeedsConfirmation => 'Очікування вашого підтвердження';
  @override
  String get syncMergeIntro =>
      'Зміни, які не перекриваються, уже об’єднано; там, де перекриваються, '
      'виберіть, що залишити.';
  @override
  String get syncMergeClean =>
      'Дві версії об’єднуються самі: ніщо не перекривається.';
  @override
  String get syncMergeNoBase =>
      'Немає спільної версії для об’єднання: скрізь, де дві копії '
      'відрізняються, вибираєте ви.';
  @override
  String syncMergeOverlap(int index, int total) => 'Перекриття $index з $total';
  @override
  String get syncMergeFromLocal => 'Із цього пристрою';
  @override
  String get syncMergeFromRemote => 'Із сервера';
  @override
  String get syncMergeRemovedLines => 'Вилучені рядки';
  @override
  String get syncMergeAbsentLines => 'Немає в цій копії';
  @override
  String get syncMergeKeepLocal => 'Мої';
  @override
  String get syncMergeKeepRemote => 'Сервера';
  @override
  String get syncMergeKeepBoth => 'Обидва';
  @override
  String get syncMergeSave => 'Зберегти об’єднання';
  @override
  String get syncMergeKeepWhole => 'Або залишити одну цілу копію';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Пропустити';
  @override
  String get welcomeNext => 'Далі';
  @override
  String get welcomeBack => 'Назад';
  @override
  String get welcomeStart => 'Почати писати';
  @override
  String get welcomeClose => 'Закрити';
  @override
  String get welcomeNotesTitle => 'Твої нотатки — це файли';
  @override
  String get welcomeNotesBody =>
      'Одна нотатка — один .md файл у папках, які ти обираєш. Без '
      'акаунта й без нашого формату: вони твої й без Niman і '
      'синхронізуються з твоїм сервером.';
  @override
  String get welcomeModesTitle => 'Пиши так, як зручно';
  @override
  String get welcomeModesBody =>
      'Бач нотатку вже відформатованою, поки пишеш, або пиши її '
      'Markdown. Через [[ додаєш посилання на іншу нотатку; формули й '
      'діаграми малюються самі.';
  @override
  String get welcomeKindsTitle => 'Нотатка може бути чимось більшим';
  @override
  String get welcomeKindsBody =>
      'Список покупок, дошка, колода карток, презентація. Змінюється '
      'лише вигляд: файл лишається нотаткою.';
  @override
  String get welcomeWorkTitle => 'Візьмися за щось велике';
  @override
  String get welcomeWorkBody =>
      'Проєкт тримає разом роман, курс, дипломну роботу чи програму. На '
      'дошці розкладаєш нотатки й зображення та з’єднуєш їх стрілками.';
  @override
  String get welcomeReadTitle => 'Читай і вчися';
  @override
  String get welcomeReadBody =>
      'PDF, книги й комікси відкриваються там, де зупинилося читання. '
      'Виділене потрапляє в нотатку й може стати картками для повторення.';
  @override
  String get welcomeDaysTitle => 'Тримай дні під контролем';
  @override
  String get welcomeDaysBody =>
      'Завдання зі строками й нагадуваннями, нотатка на день у '
      'щоденнику, події в календарі. Головна збирає те, що потрібно '
      'сьогодні.';
  @override
  String get welcomeQuestionTitle => 'Ти вже писав Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Це визначає лише те, як запускається застосунок. Будь-який '
      'редактор можна увімкнути чи вимкнути в Налаштування → '
      'Редактор будь-коли.';
  @override
  String get welcomeAnswerNone => 'Ніколи';
  @override
  String get welcomeAnswerNoneHint =>
      'Живий редактор, а джерело Markdown не пропонується, доки ти '
      'його не увімкнеш.';
  @override
  String get welcomeAnswerSome => 'Трохи';
  @override
  String get welcomeAnswerSomeHint =>
      'Живий редактор відкриває нотатки; джерело Markdown — за один '
      'перемикач.';
  @override
  String get welcomeAnswerFluent => 'Постійно';
  @override
  String get welcomeAnswerFluentHint => 'Джерело Markdown, як іде застосунок.';
  @override
  String get welcomeTourOffer => 'Покажи мені застосунок';
  @override
  String get welcomeTourOfferNote =>
      'Огляд починається, коли твоя перша бібліотека відкрита, і '
      'вказує на справжні елементи керування.';
  @override
  String get welcomeDeckCommand => 'Що вміє Niman';
  @override
  String get welcomeTourCommand => 'Пройти огляд';
  @override
  String get tourDone => 'Готово';
  @override
  String get tourOfferTitle => 'Провести тебе?';
  @override
  String get tourOfferBody =>
      'Кілька кроків застосунком, що вказують на справжні елементи '
      'керування. Можеш зупинитися на будь-якому кроці й продовжити '
      'пізніше з палітри команд.';
  @override
  String get tourOfferYes => 'Покажи';
  @override
  String get tourOfferNo => 'Не зараз';
  @override
  String get tourTreeTitle => 'Твоя бібліотека';
  @override
  String get tourTreeBody =>
      'Це папка, яку ти обрав, папка за папкою. Усе, що ти робиш із '
      'файлом поза Niman, з’являється тут тієї миті, коли '
      'надходить.';
  @override
  String get tourCreateTitle => 'Створи нотатку';
  @override
  String get tourCreateBody =>
      'Нотатки, списки, голосові нотатки, шаблони, папки й швидка нотатка '
      'починаються всі тут.';
  @override
  String get tourNoteTitle => 'Одна нотатка за раз';
  @override
  String get tourNoteBody =>
      'Нотатка на екрані; відкриті залишаються у вкладках над нею, '
      'а в широкому вікні поруч може відкритися друга панель.';
  @override
  String get tourModesTitle => 'Три способи писати';
  @override
  String get tourModesBody =>
      'Пиши джерело Markdown, пиши його так, як читається, або '
      'читай його — цей перемикач для нотатки, а налаштування '
      'бібліотеки вирішує, що відкривається.';
  @override
  String get tourToolbarTitle => 'Панель інструментів';
  @override
  String get tourToolbarBody =>
      'Форматування в рядку, у якому ти, і ті самі дії правою '
      'кнопкою. Кожна конструкція, яку читає Niman, є у шпаргалці.';
  @override
  String get tourCheatsheetTitle => 'Кожна конструкція, написана поруч';
  @override
  String get tourCheatsheetBody =>
      'Це шпаргалка. Кожен приклад можна скопіювати, а Вставити '
      'додає його до відкритої нотатки.';
  @override
  String get tourCheatsheetOpen => 'Відкрий її';
  @override
  String get tourDockTitle => 'Структура, мітки, історія';
  @override
  String get tourDockBody =>
      'Структура нотатки, її мітки та її минулі версії, поруч. На '
      'телефоні меню нотатки відкриває ті самі три.';
  @override
  String get tourLibraryTitle => 'Меню бібліотеки';
  @override
  String get tourLibraryBody =>
      'Твоя бібліотека названа на початку панелі. Її меню відкриває іншу '
      'бібліотеку, показує синхронізацію, імпортує папку й закриває цю.';
  @override
  String get tourPlacesBody =>
      'Головна, Нотатки, Завдання, Щоденник, Книги, Навчання, Проєкти й '
      'Статистика, кожне зі своєю назвою. Правий клік на одному '
      'відкриває його меню: відкрити його поруч із нотатками або сховати '
      'з панелі.';
  @override
  String get tourBarBody =>
      'Чотири місця, якими ти користуєшся найчастіше; їх обирають '
      'Налаштування → Навігація. Решта під Ще.';
  @override
  String get tourColumnTitle => 'Колонка для кожного місця';
  @override
  String get tourColumnBody =>
      'Поруч із нотатками кожне місце має свою колонку: дерево Нотаток, '
      'подання Завдань, місяць Щоденника, полиці Книг, колоди Навчання. '
      'Натискання місця, де ти є, показує або ховає її.';
  @override
  String get tourSearchBody =>
      'Нотатки, завдання, команди й налаштування в одному пошуку: пиши, '
      'щоб перейти до одного з них або виконати його.';
  @override
  String get tourCreatePhoneBody =>
      'Плюс відкриває аркуш Новий: нотатку, завдання, подію, сьогоднішній '
      'запис щоденника й решту. Утримуваний, він робить те, для чого '
      'місце.';
  @override
  String get tourMoreBody =>
      'Місця, які панель пропускає, потім бібліотека — зміна, '
      'синхронізація, імпорт, кошик — і Налаштування.';
  @override
  String get tourNotePhoneBody =>
      'Нотатка на екрані. Відкриті нотатки лишаються відкритими: число на '
      'її панелі відкриває їхній список.';
  @override
  String welcomePageOf(int page, int of) => '$page з $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Позначати вкладені прапорці';
  @override
  String get cascadeChecklistSubtitle =>
      'Позначення прапорця позначає й вкладені під ним. Зняття '
      'позначки залишає їх як є.';
  @override
  String get linkPreviewTitle => 'Попередній перегляд посилань';
  @override
  String get linkPreviewSubtitle =>
      'Наведіть курсор на посилання в режимі читання або утримуйте Ctrl (⌘ '
      'на Mac) над ним у редакторі, щоб побачити нотатку, на яку воно веде, '
      'у маленькій картці. На сенсорному екрані довго натисніть посилання в '
      'режимі читання.';
  @override
  String get linkPreviewOpen => 'Відкрити';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Перебудувати індекс';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Ви мали на увазі $fix?';
  @override
  String get templateHintNoFix =>
      'Виправлення не пропонується — текст залишається як написано.';
  @override
  String get templateHintFixAction => 'Виправити';
  @override
  String get templateHintDismissAction => 'Закрити';
  @override
  String templateProblems(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) {
      return '$count проблема в цьому шаблоні';
    }
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count проблеми в цьому шаблоні';
    }
    return '$count проблем у цьому шаблоні';
  }
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Заголовки в $named';
  @override
  String wikilinkBlocksIn(String named) => 'Блоки в $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Заголовки в усій бібліотеці';
  @override
  String get wikilinkBlocksEverywhere => 'Блоки в усій бібліотеці';
  @override
  String wikilinkPlacesIn(String named) => 'Місця в $named';
  @override
  String get wikilinkThisNote => 'ця нотатка';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Жоден заголовок не відповідає „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Жоден блок не відповідає „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Жодна нотатка не відповідає „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Жоден файл не відповідає «$query».';
  @override
  String get wikilinkNoHeading =>
      'у цій нотатці немає заголовка з такою назвою';
  @override
  String get wikilinkNoBlock => 'у цій нотатці немає блока з таким ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'у жодній нотатці бібліотеки немає такого заголовка';
  @override
  String get wikilinkNoBlockAnywhere =>
      'у жодній нотатці бібліотеки немає блока з таким ID';
  @override
  String get wikilinkNoNote =>
      'нічого в бібліотеці не має такої назви чи псевдоніма';
  @override
  String wikilinkAlias(String alias) => 'псевдонім $alias';
  @override
  String get wikilinkBookNote =>
      'Сторінку вибирають, а не називають зі списку: введіть її номер.';
  @override
  String get wikilinkFooterMove => 'перемістити';
  @override
  String get wikilinkFooterOr => 'або';
  @override
  String get wikilinkFooterInsert => 'вставити';
  @override
  String get wikilinkFooterClose => 'закрити';
  @override
  String get suggesterPageHint => 'введіть число';
  @override
  String get suggesterChapterHint => 'назвіть файл у книзі';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'відкриті фігурні дужки без закриття: ніщо не закриває цей заповнювач';
  @override
  String get templateProblemEmptyPlaceholder =>
      'порожній заповнювач: між дужками немає назви';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'невідомий заповнювач „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” без підпису: він нічого не питає, і заповнювач залишається на '
      'місці';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” без назви: він нічого не рахує, і заповнювач залишається на '
      'місці';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” не приймає фільтрів: курсор не ставиться, і заповнювач '
      'залишається на місці';
  @override
  String get templateProblemUnclosedQuote =>
      'незакрита лапка у форматі дати: усе після неї читається як звичайний '
      'текст';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'невідомий токен дати „$token”';
  @override
  String get templateProblemEmptyFilter =>
      'порожній фільтр: після „|” немає назви';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” переміщує дату: переміщення приймають лише $formats, і лише '
      'перед будь-яким іншим фільтром';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” не є переміщенням дати: переміщення — це число й одиниця, як '
      '„+7d” або „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” прив’язується до $units, а не до „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” потребує числа для своєї ширини, а „$argument” ним не є';
  @override
  String templateProblemUnknownFilter(String name) =>
      'невідомий фільтр „$name”';
  @override
  String get diagramTitle => 'Діаграма';

  @override
  String get fullScreen => 'Повний екран';
  @override
  String get commandInsertDiagram => 'Вставити діаграму…';

  @override
  String get toolbarDiagram => 'Діаграма';

  @override
  String diagramAllKinds(int count) => 'Усі $count видів';

  @override
  String get diagramCommonKinds => 'Поширені види';

  @override
  String diagramOpensBuilder(String kind) => '$kind, відкриває конструктор';

  @override
  String diagramInsertsStarter(String kind) => '$kind, вставляє заготовку';

  @override
  String get diagramKindFlowchart => 'Блок-схема';

  @override
  String get diagramHintFlowchart => 'Кроки й рішення';

  @override
  String get diagramKindSequence => 'Послідовність';

  @override
  String get diagramHintSequence => 'Повідомлення по черзі';

  @override
  String get diagramKindPie => 'Кругова';

  @override
  String get diagramHintPie => 'Частки цілого';

  @override
  String get diagramKindGantt => 'Діаграма Ганта';

  @override
  String get diagramHintGantt => 'Завдання за датами';

  @override
  String get diagramKindMindMap => 'Карта думок';

  @override
  String get diagramHintMindMap => 'Ідеї навколо теми';

  @override
  String get diagramKindTimeline => 'Часова шкала';

  @override
  String get diagramHintTimeline => 'Події по порядку';

  @override
  String get diagramKindClass => 'Класи';

  @override
  String get diagramHintClass => "Типи та зв'язки";

  @override
  String get diagramKindState => 'Стани';

  @override
  String get diagramHintState => 'Стани й переходи';

  @override
  String get diagramKindEr => "Сутність-зв'язок";

  @override
  String get diagramHintEr => "Сутності та зв'язки";

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Люди та системи';

  @override
  String get diagramKindRequirement => 'Вимоги';

  @override
  String get diagramHintRequirement => 'Потреби й виконання';

  @override
  String get diagramKindJourney => 'Шлях користувача';

  @override
  String get diagramHintJourney => 'Як минуло завдання';

  @override
  String get diagramKindGitGraph => 'Git-граф';

  @override
  String get diagramHintGitGraph => 'Гілки та коміти';

  @override
  String get diagramKindKanban => 'Канбан';

  @override
  String get diagramHintKanban => 'Картки в стовпцях';

  @override
  String get diagramKindQuadrant => 'Квадрант';

  @override
  String get diagramHintQuadrant => 'Точки на двох осях';

  @override
  String get diagramKindXyChart => 'Графік XY';

  @override
  String get diagramHintXyChart => 'Стовпці та лінії';

  @override
  String get diagramKindSankey => 'Санкей';

  @override
  String get diagramHintSankey => 'Потоки між вузлами';

  @override
  String get diagramKindBlock => 'Блок';

  @override
  String get diagramHintBlock => 'Блоки на сітці';

  @override
  String get diagramKindPacket => 'Пакет';

  @override
  String get diagramHintPacket => 'Поля за бітами';

  @override
  String get diagramKindRadar => 'Радар';

  @override
  String get diagramHintRadar => 'Криві на осях';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Дерево як площі';

  @override
  String get diagramKindArchitecture => 'Архітектура';

  @override
  String get diagramHintArchitecture => "Сервіси та зв'язки";

  @override
  String get commandExpandSelection => 'Розширити виділення';

  @override
  String get commandShrinkSelection => 'Звузити виділення';

  @override
  String get commandGoToHeading => 'Перейти до заголовка';

  @override
  String get commandGoToLine => 'Перейти до рядка';

  @override
  String get commandNextHeading => 'Наступний заголовок';

  @override
  String get commandPreviousHeading => 'Попередній заголовок';

  @override
  String get commandToggleFold => 'Згорнути або розгорнути';

  @override
  String get commandFoldAll => 'Згорнути все';

  @override
  String get commandUnfoldAll => 'Розгорнути все';

  @override
  String goToLineHint(int line, int lines) =>
      'Рядок $line з $lines. Введіть номер рядка або рядок:стовпець.';

  @override
  String get commandInsertTemplate => 'Вставити шаблон';
  @override
  String get commandInsertColumns => 'Вставити стовпці';

  @override
  String get commandInsertEisenhower => 'Вставити матрицю Ейзенхауера';

  @override
  String get eisenhowerMatrix => 'Матриця Ейзенхауера';

  @override
  String get commandInsertMindMap => 'Вставити карту думок';

  @override
  String get commandConvertListToMindMap => 'Перетворити список на карту думок';
  @override
  String get commandMoveLineUp => 'Перемістити рядок угору';
  @override
  String get commandMoveLineDown => 'Перемістити рядок униз';
  @override
  String get commandDuplicateLineUp => 'Дублювати рядок угору';
  @override
  String get commandDuplicateLineDown => 'Дублювати рядок униз';
  @override
  String get commandDeleteLine => 'Видалити рядок';
  @override
  String get commandInsertLineBelow => 'Вставити рядок нижче';
  @override
  String get commandInsertLineAbove => 'Вставити рядок вище';
  @override
  String get commandSelectLine => 'Виділити рядок';

  @override
  String get commandFormatTable => 'Форматувати таблицю';
  @override
  String get commandGoToMatchingBracket => 'Перейти до парної дужки';
  @override
  String get commandToggleComment => 'Перемкнути коментар';
  @override
  String get commandJoinLines => 'Об’єднати рядки';
  @override
  String get commandUpperCase => 'Перетворити на великі літери';
  @override
  String get commandLowerCase => 'Перетворити на малі літери';
  @override
  String get commandTitleCase => 'Перетворити на великі початкові літери';
  @override
  String get commandSortLinesAscending => 'Сортувати рядки за зростанням';
  @override
  String get commandSortLinesDescending => 'Сортувати рядки за спаданням';
  @override
  String get toolMindMapSubtitle =>
      'Замінює список під курсором на карту думок';

  @override
  String get toolMindMapNeedsList => 'Курсор не в списку';

  @override
  String get toolEisenhowerSubtitle => 'Сітка з нагальних і важливих завдань';

  @override
  String get eisenhowerUrgent => 'Терміново';

  @override
  String get eisenhowerNotUrgent => 'Не терміново';

  @override
  String get eisenhowerImportant => 'Важливо';

  @override
  String get eisenhowerNotImportant => 'Не важливо';

  @override
  String get toolNeedsEditor => 'Нотатка не відкрита в редакторі';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Розпізнавання тексту';

  @override
  String get ocrIntro =>
      'Читає текст сканованих PDF і зображень у нотатку поруч із '
      'ними. Усе працює на цьому пристрої: рушій і кожна мова '
      'завантажуються один раз, коли вперше знадобляться.';

  @override
  String get ocrEngineTitle => 'Рушій';

  @override
  String get ocrEngineSystem => 'Системна бібліотека';

  @override
  String get ocrEngineBundled => 'Вбудований у застосунок';

  @override
  String get ocrEngineUnavailable => 'Для цього пристрою немає рушія';

  @override
  String get ocrEngineDeleteTitle => 'Видалити рушій?';

  @override
  String get ocrQualityTitle => 'Якість';

  @override
  String get ocrQualityFast => 'Швидка';

  @override
  String get ocrQualityBest => 'Найкраща';

  @override
  String get ocrQualityHint =>
      'Швидка: 1–4 МБ на мову, жвава на будь-якому пристрої. '
      'Найкраща: 10–15 МБ на мову, краща на складних сканах, у '
      'два-три рази повільніша. Кожна якість має власні мови.';

  @override
  String get ocrLanguageTitle => 'Мова за замовчуванням';

  @override
  String get ocrAlsoTitle => 'Друга мова';

  @override
  String get ocrAlsoSubtitle => 'Для сторінок, де змішано дві мови';

  @override
  String get ocrAlsoNone => 'Немає';

  @override
  String ocrOnDevice(String size) => 'На цьому пристрої · $size';

  @override
  String get ocrOtherLanguages => 'Інші мови';

  @override
  String ocrSearchLanguages(int count) => 'Пошук серед $count мов';

  @override
  String get ocrLanguageDefault => 'За замовчуванням';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Видалити $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Звільниться $size. Файл завантажиться знову, коли він '
      'знадобиться для розпізнавання тексту.';

  @override
  String get ocrRecognizeAction => 'Розпізнати текст';

  @override
  String get ocrPagesTitle => 'Сторінки';

  @override
  String ocrPagesAll(int count) => 'Усі $count';

  @override
  String ocrPagesThis(int page) => 'Ця сторінка ($page)';

  @override
  String get ocrPagesFrom => 'Від';

  @override
  String get ocrPagesTo => 'до';

  @override
  String get ocrSavedAs => 'Буде збережено як';

  @override
  String get ocrSavedAsHint =>
      'Нотатка поруч із файлом, по розділу на сторінку. Пошук '
      'знаходить її, як будь-яку нотатку.';

  @override
  String get ocrPdfHasText =>
      'Цей PDF уже містить текст: можливо, розпізнавати його не потрібно.';

  @override
  String ocrNeedsDownload(String size) => 'Спершу завантаження $size';

  @override
  String get ocrNeedsDownloadHint => 'Лише раз: далі працює офлайн.';

  @override
  String get ocrDownloadAndRecognize => 'Завантажити й розпізнати';

  @override
  String ocrRecognizing(int page, int total) =>
      'Розпізнавання с. $page з $total';

  @override
  String get ocrPreparing => 'Завантаження потрібного для розпізнавання…';

  @override
  String ocrRecognized(int words) => 'Текст розпізнано · слів: $words';

  @override
  String get ocrOpenText => 'Відкрити текст';

  @override
  String get ocrFailed => 'Не вдалося розпізнати текст';

  @override
  String get commandNeedOcrFile => 'Потрібен PDF або зображення на екрані';

  @override
  String get ocrTextTitle => 'Текст';

  @override
  String get ocrScanTitle => 'Скан';

  @override
  String get ocrOpenAsNote => 'Відкрити як нотатку';

  @override
  String get ocrShowText => 'Показати текст';

  @override
  String get ocrHideText => 'Сховати текст';

  @override
  String get ocrCopyText => 'Копіювати';
  @override
  String get ocrAreaTitle => 'Розпізнаний текст';
  @override
  String get ocrAreaAction => 'Текст ділянки';
  @override
  String get ocrAreaNothing => 'Текст не знайдено.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'с. $page: рядків без місця на скані: $lines. Примітки там '
      'стосуються всієї сторінки.';

  @override
  String ocrRecognizeAgain(int page) => 'Розпізнати с. $page знову';

  @override
  String get captureWebPage => 'Зберегти вебсторінку';

  @override
  String get capturePageField => 'Сторінка';

  @override
  String get captureFromClipboard => 'Узято з буфера обміну.';

  @override
  String get captureInvalidUrl =>
      'Вебадреса починається з http:// або https://.';

  @override
  String get captureRead => 'Прочитати';

  @override
  String get captureDownloading => 'Завантаження…';

  @override
  String captureDownloaded(String size) => 'Завантажено · $size';

  @override
  String captureFewWords(int words) => 'Знайдено лише слів: $words';

  @override
  String get captureRunningBrowser => 'Сторінка запускається в браузері…';

  @override
  String get captureBrowserPrivacy =>
      'Браузер працює приховано, з власним профілем, який потім видаляється: '
      'ваш браузер і його входи не зачіпаються.';

  @override
  String get captureReadInBrowser =>
      'Прочитано після запуску сторінки в браузері';

  @override
  String get captureNoArticle =>
      'Статтю не знайдено: нотатка збереже назву, опис і посилання.';

  @override
  String get captureTitleField => 'Назва';

  @override
  String get captureFolderField => 'Тека';

  @override
  String get captureAddTag => 'Додати мітку';

  @override
  String get capturePreview => 'Попередній перегляд';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Слів: $words · $minutes хв';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Завантажити зображення ($count) до $folder/';

  @override
  String get captureRemoved => 'Вилучено';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Скриптів: $scripts, стилів: $styles';

  @override
  String get captureRemovedMenu => 'Меню навігації';

  @override
  String get captureRemovedBanner => 'Банер про файли cookie';

  @override
  String captureRemovedAround(int words) => 'Решта сторінки · слів: $words';

  @override
  String get captureSaveNote => 'Зберегти нотатку';

  @override
  String get captureSaving => 'Збереження…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman не зміг прочитати цю сторінку: вона показує текст лише після '
      'входу або скрипту, який не вдалося запустити. [Відкрийте '
      'посилання](<$url>), щоб прочитати її.';

  @override
  String get captureFailScheme => 'Зберегти можна лише сторінки http і https.';

  @override
  String get captureFailRedirects => 'Сторінка переспрямовує забагато разів.';

  @override
  String get captureFailTimeout => 'Сторінка не відповіла вчасно.';

  @override
  String get captureFailTooLarge => 'Сторінка більша за 10 МБ.';

  @override
  String get captureFailNotHtml =>
      'Це не вебсторінка: файл, PDF або зображення.';

  @override
  String captureFailStatus(String code) => 'Сайт відповів помилкою ($code).';

  @override
  String get captureFailNetwork =>
      "Не вдалося дістатися до сторінки: перевірте з'єднання.";

  @override
  String get captureDropHint => 'Відпустіть, щоб зберегти цю сторінку';

  @override
  String get captureDropDetail => 'З нею відкриється вікно збереження.';

  @override
  String get captureSaveToNiman => 'Зберегти в Niman';

  @override
  String get captureBackgroundHint =>
      'Ви повернетеся до браузера; сповіщення повідомить, коли нотатка буде '
      'готова.';

  @override
  String get captureAppendToNote => 'Додати до нотатки';

  @override
  String get captureAppend => 'Додати';

  @override
  String captureReadingHost(String host) => 'Читання $host…';

  @override
  String captureSavedTitle(String title) => 'Збережено: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · слів: $words · зображень: $images';

  @override
  String get captureSavedUnreadable => 'Збережено без статті';

  @override
  String captureUnreadableBody(String host) =>
      'Не вдалося прочитати $host: збережено назву, опис і посилання';

  @override
  String captureQuoteAdded(String note) => 'Цитату додано до $note';

  @override
  String captureQuoteFrom(String title) => 'з «$title»';

  @override
  String captureFailedTitle(String host) => 'Не вдалося зберегти $host';

  @override
  String get captureShowFolder => 'Показати теку';

  @override
  String get captureOpen => 'Відкрити';

  @override
  String get captureQuote => 'Цитата';

  @override
  String captureNewNoteIn(String folder) => 'Нова нотатка в $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Завантажити зображення до $folder/';

  @override
  String get highlightAction => 'Виділити';

  @override
  String get highlightMark => 'Виділення';
  @override
  String get gatherHighlightsAction => 'Зібрати виділення';
  @override
  String get gatherHighlightsEmpty =>
      'Ще нічого не виділено й не прокоментовано.';
  @override
  String get gatherHighlightsKeep => 'Зберегти в нотатці з анотаціями';
  @override
  String get gatherHighlightsKept => 'Збережено в нотатці з анотаціями.';
  @override
  String get gatherHighlightsHeading => 'Виділення';

  @override
  String get highlightRemove => 'Прибрати виділення';

  @override
  String get highlightFailed => 'Не вдалося зберегти виділення';

  @override
  String get highlightYellow => 'Жовтий';

  @override
  String get highlightGreen => 'Зелений';

  @override
  String get highlightBlue => 'Синій';

  @override
  String get highlightPink => 'Рожевий';

  @override
  String get selectionListen => 'Слухати';

  @override
  String get highlightInYellow => 'Виділити жовтим';

  @override
  String get highlightInGreen => 'Виділити зеленим';

  @override
  String get highlightInBlue => 'Виділити синім';

  @override
  String get highlightInPink => 'Виділити рожевим';

  @override
  String get otherApps => 'Інші застосунки';

  @override
  String otherAppsCount(int count) => 'Перекладачі, помічники, пошук · $count';

  @override
  String get otherAppsPinned => 'Закріплені';

  @override
  String get otherAppsAll => 'Усі';

  @override
  String get otherAppsPinHint =>
      'Шпилька ставить застосунок на перший аркуш, над «Іншими застосунками».';

  @override
  String otherAppsFailed(String app) => '$app не зміг прийняти текст';

  @override
  String get otherAppsBack => 'Назад до «Ще»';

  @override
  String get highlightCopy => 'Копіювати';

  @override
  String get pasteAsMarkdown => 'Вставити як Markdown';

  @override
  String get pastedAsTable => 'Вставлено як таблицю';

  @override
  String get pastedAsLink => 'Вставлено як посилання';

  @override
  String get pasteAsText => 'Вставити як текст';

  @override
  String attachFailed(String name) => 'Не вдалося долучити $name';

  @override
  String get pastedAsMarkdown => 'Вставлено як Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Вставлено як Markdown · з посиланням на $host';

  @override
  String get settingsAreaNavigation => 'Навігація';

  @override
  String get navigationIntro =>
      'Перетягніть місце туди, де воно має бути; приховане лишається в '
      'палітрі команд. На комп’ютері стовпець ліворуч показує всі, крім '
      'прихованих, у цьому порядку.';

  @override
  String get navigationScopeLibrary => 'Ця бібліотека';

  @override
  String get navigationScopeDevice => 'Лише на цьому пристрої';

  @override
  String get tabMore => 'Ще';
  @override
  String get navigationPhoneBar => 'Панель телефона';
  @override
  String get navigationSectionBar => 'На панелі';
  @override
  String get navigationSectionMore => 'У «Ще»';
  @override
  String get navigationSectionHidden => 'Приховані';
  @override
  String get navigationNothingHidden => 'Нічого не приховано';
  @override
  String get navigationMoveToBar => 'Перемістити на панель';
  @override
  String get navigationMoveUnderMore => 'Перемістити в «Ще»';
  @override
  String get navigationBarFull =>
      'На панелі вміщається чотири місця: спершу заберіть одне';
  @override
  String get navigationLastInBar => 'Одне місце завжди лишається на панелі';
  @override
  String navigationNotInBar(String place) => '$place не може бути на панелі';
  @override
  String backToPlace(String place) => 'назад до $place';
  @override
  String get morePlaces => 'Місця';
  @override
  String get moreImportConvert => 'Імпорт і перетворення';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 конфлікт' : '$count конфліктів';
  @override
  String get navigationAlwaysShown => 'Завжди показано';
  @override
  String get featuresTitle => 'Функції';
  @override
  String get featureOffInFeatures => 'Вимкнено у Функціях';
  @override
  String get featureOffInLibrary => 'Вимкнено в цій бібліотеці';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Вимкнено в цій бібліотеці: $feature';
  @override
  String get featureNameSearch => 'Пошук';
  @override
  String get featureNameQuickNote => 'Швидка нотатка';
  @override
  String get featureNameTemplates => 'Шаблони';
  @override
  String get featureNameCapture => 'Збереження вебсторінок';
  @override
  String get featureNameTodo => 'Завдання й нагадування';
  @override
  String get featureNameJournal => 'Щоденник';
  @override
  String get featureNameCalendar => 'Календар';
  @override
  String get featureNameLists => 'Списки';
  @override
  String get featureNameShopping => 'Списки покупок';
  @override
  String get featureNameAudio => 'Голосові нотатки';
  @override
  String get featureNameTranscription => 'Транскрипція';
  @override
  String get featureNameSlides => 'Презентації';
  @override
  String get featureNameFlashcards => 'Картки й навчання';
  @override
  String get featureNameReaders => 'Читачі PDF, EPUB та коміксів';
  @override
  String get featureNameAnnotations => 'Анотації';
  @override
  String get featureNameOcr => 'Розпізнавання тексту';
  @override
  String get featureNameHome => 'Головна';
  @override
  String get featureNameWidgets => 'Віджети головного екрана';
  @override
  String get featuresDescription =>
      'Що використовує ця бібліотека. Вимкнення нічого не видаляє з ваших '
      'файлів.';
  @override
  String get featuresPresetLabel => 'Набір';
  @override
  String get featurePresetEverything => 'Усе';
  @override
  String get featurePresetWriting => 'Письмо';
  @override
  String get featurePresetNotesOnly => 'Лише нотатки';
  @override
  String get featurePresetTasks => 'Завдання й щоденник';
  @override
  String get featurePresetCustom => 'Власний';
  @override
  String get featurePresetEverythingHint => 'увесь застосунок';
  @override
  String get featurePresetWritingHint => 'нотатки, пошук, шаблони, читачі';
  @override
  String get featurePresetNotesOnlyHint => 'нотатки, пошук, посилання';
  @override
  String get featurePresetTasksHint => 'завдання, щоденник, календар, Головна';
  @override
  String get featuresSectionFinding => 'Пошук і письмо';
  @override
  String get featuresSectionPlanning => 'Планування';
  @override
  String get featuresSectionKinds => 'Види нотаток';
  @override
  String get featuresSectionReading => 'Читання';
  @override
  String get featuresSectionAround => 'Навколо застосунку';
  @override
  String featureNeeds(String feature) => 'Потребує: $feature';
  @override
  String get featureAboutSearch => 'Знаходить слова в усіх нотатках';
  @override
  String get featureAboutQuickNote => 'Одна нотатка завжди під рукою';
  @override
  String get featureAboutTemplates => 'Нові нотатки, які одразу вже заповнені';
  @override
  String get featureAboutCapture => 'Зберігає вебсторінки й цитати як нотатки';
  @override
  String get featureAboutTodo => 'Справи в todo.txt з нагадуваннями';
  @override
  String get featureAboutJournal => 'Одна нотатка на день';
  @override
  String get featureAboutCalendar => 'Події в calendar.txt з нагадуваннями';
  @override
  String get featureAboutLists => 'Нотатки з пунктами, які можна позначати';
  @override
  String get featureAboutShopping => 'Що купити й скільки';
  @override
  String get featureAboutAudio => 'Голосові записи в нотатці';
  @override
  String get featureAboutTranscription => 'Перетворює голосові записи на текст';
  @override
  String get featureAboutSlides => 'Нотатки, показані як презентація';
  @override
  String get featureAboutFlashcards =>
      'Картки із запитанням і відповіддю, щоб учити напам’ять';
  @override
  String get featureAboutKanban =>
      'Картки, що переходять зі стовпця в стовпець у міру роботи';
  @override
  String get featureAboutReaders => 'Відкриває PDF, книги й комікси в Niman';
  @override
  String get featureAboutAnnotations => 'Виділення й коментарі до прочитаного';
  @override
  String get featureAboutCatalogs =>
      'Знаходить і завантажує книги з онлайн-каталогів';
  @override
  String get featureAboutOcr => 'Читає текст на зображеннях і сканах';
  @override
  String get featureAboutHome => 'Початкова сторінка з плитками на ваш вибір';
  @override
  String get featureAboutWidgets =>
      'Ваші завдання й нотатки на головному екрані телефона';
  @override
  String get featureOffSearch => 'Вимкнено: немає екрана й команд пошуку';
  @override
  String get featureOffQuickNote =>
      'Вимкнено: надісланий текст іде до: Імпортувати';
  @override
  String get featureOffTemplates =>
      'Вимкнено: нові нотатки й записи щоденника починаються зі стандартного '
      'вмісту';
  @override
  String get featureOffCapture =>
      'Вимкнено: немає збереження сторінок; посилання лишаються звичайними '
      'посиланнями';
  @override
  String get featureOffTodo =>
      'Вимкнено: todo.txt лишається звичайним файлом; немає нагадувань';
  @override
  String get featureOffJournal =>
      'Вимкнено: записи лишаються звичайними нотатками';
  @override
  String get featureOffCalendar =>
      'Вимкнено: calendar.txt лишається звичайним файлом; немає нагадувань '
      'про події';
  @override
  String get featureOffKind =>
      'Вимкнено: вони відкриваються як звичайні нотатки';
  @override
  String get featureOffTranscription =>
      'Вимкнено: немає дії транскрибування; голосові нотатки й надалі можна '
      'записувати та відтворювати';
  @override
  String get featureOffReaders =>
      'Вимкнено: відкриваються в системному застосунку';
  @override
  String get featureOffAnnotations =>
      'Вимкнено: немає виділень і позначок; уже створені нотатки лишаються';
  @override
  String get featureOffOcr =>
      'Вимкнено: немає сканування; уже прочитаний текст лишається';
  @override
  String get featureOffHome => 'Вимкнено: немає екрана й плиток Головна';
  @override
  String get featureOffWidgets => 'Вимкнено: віджети показують, що це вимкнено';
  @override
  String get featuresIntroTitle => 'Виберіть, що використовує ця бібліотека';
  @override
  String get featuresIntroBody =>
      'Niman тепер дає змогу вибрати, що використовує ця бібліотека. Усе '
      'ввімкнено; вимкніть те, що вам не потрібне. Змінити це можна пізніше '
      'в: Налаштування → Функції.';
  @override
  String get featuresIntroDone => 'Готово';
  @override
  String get featuresCreatedTitle => 'Для чого ця бібліотека?';
  @override
  String get featuresCreatedBody =>
      'Виберіть початок. Він лише встановлює перемикачі нижче; будь-який із '
      'них можна змінити, зараз або пізніше в: Налаштування → Функції.';
  @override
  String get featuresShowIntroTitle => 'Показати цей вступ знову';
  @override
  String get featuresShowIntroBody =>
      'Картка, що пояснює цей екран. Вона не змінює жодного перемикача.';
  @override
  String get featuresShowIntroAction => 'Показати';
  @override
  String featuresRemindersCancelled(int count) =>
      'Скасовані нагадування: $count';
  @override
  String get navigationStart => 'Відкривається на';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden приховано: застосунок відкривається на $start.';

  @override
  String get newSlidesTitle => 'Нова презентація';

  @override
  String get newSlidesDefault => 'Моя презентація';

  @override
  String get showSlidesTooltip => 'Показати слайди';

  @override
  String get slidesPresent => 'Показати';

  @override
  String get slidesPresenterView => 'Режим доповідача';

  @override
  String get slidesMarkdownPreview => 'Перегляд Markdown';

  @override
  String get slidesExportPdf => 'Експортувати слайди як PDF';

  @override
  String get slidesSpeakerNotes => 'Нотатки доповідача';

  @override
  String get slidesOverview => 'Огляд';

  @override
  String get slidesNotes => 'Нотатки';

  @override
  String get slidesExit => 'Вийти';

  @override
  String get slidesPrevious => 'Попередній';

  @override
  String get slidesNext => 'Наступний';

  @override
  String get slidesNow => 'Зараз';

  @override
  String get slidesElapsed => 'Минуло';

  @override
  String get slidesSlideOnly => 'Лише слайд';

  @override
  String get slidesPause => 'Пауза';

  @override
  String get slidesRestart => 'Почати знову';

  @override
  String get slidesSwipeToExit => 'Проведіть униз, щоб вийти';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Потрібна відкрита презентація';

  @override
  String get slidesTemplateSecond => 'Другий слайд';

  @override
  String get slidesTemplatePoint => 'Пункт';

  @override
  String get slidesTemplateNote => 'що тут сказати — бачите лише ви.';

  @override
  String get tabHome => 'Головна';

  @override
  String get homeTileActions => 'Дії';

  @override
  String get homeTileJournalToday => 'Щоденник на сьогодні';

  @override
  String get homeTileTasksDue => 'Завдання з терміном';

  @override
  String get homeTileRecent => 'Нещодавно змінені';
  @override
  String get homeTileContinueReading => 'Продовжити читання';

  @override
  String get homeTilePinned => 'Закріплені';

  @override
  String get homeTileJournalCalendar => 'Календар щоденника';

  @override
  String get homeTileTopTags => 'Найчастіші теги';

  @override
  String get homeTileRandomNote => 'Випадкова нотатка';

  @override
  String get homeTileSearch => 'Збережений пошук';

  @override
  String get homeJournalEmpty => 'Сьогодні ще нічого не написано.';

  @override
  String get homeJournalWrite => 'Написати запис на сьогодні';

  @override
  String get homeTasksEmpty => 'Немає відкритих завдань.';
  @override
  String get homeTileEventsToday => 'Події сьогодні';
  @override
  String get homeEventsEmpty => 'Сьогодні подій немає';

  @override
  String get homeNotesEmpty => 'Нотаток ще немає.';
  @override
  String get homeReadingEmpty =>
      'Ще не розпочато жодної книги, коміксу чи PDF.';

  @override
  String get homePinnedEmpty => "Закріпіть нотатку, і вона з'явиться тут.";

  @override
  String get homeTagsEmpty => 'Тегів ще немає.';

  @override
  String get homeSearchEmpty => 'Нічого не знайдено.';

  @override
  String get homeSearchNoQuery => 'Запиту ще немає.';

  @override
  String get homeRandomAnother => 'Інша';

  @override
  String get homeEdit => 'Редагувати головну';

  @override
  String get homeEditDone => 'Готово';

  @override
  String get homeReset => 'Скинути';

  @override
  String get homeResetTitle => 'Скинути головну?';

  @override
  String get homeResetBody => 'Усі плитки повертаються до типової головної.';

  @override
  String get homeUseLibraryTitle => 'Використовувати головну бібліотеки?';

  @override
  String get homeUseLibraryBody =>
      "Власну головну цього пристрою буде відкинуто, і тут знову з'явиться "
      'головна бібліотеки.';

  @override
  String get homeUseLibraryConfirm => 'Відкинути';

  @override
  String get homeAddTiles => 'Додати плитки';

  @override
  String get homeHiddenTiles => 'Приховані';

  @override
  String get homeTileOnHome => 'На головній';

  @override
  String get homeTileHide => 'Приховати';

  @override
  String get homeTileShow => 'Показати';

  @override
  String get homeTileMove => 'Перемістити й змінити розмір';

  @override
  String get homeMoveLeft => 'Посунути ліворуч';

  @override
  String get homeMoveRight => 'Посунути праворуч';

  @override
  String get homeMoveUp => 'Посунути вгору';

  @override
  String get homeMoveDown => 'Посунути вниз';

  @override
  String get homeWider => 'Ширше';

  @override
  String get homeNarrower => 'Вужче';

  @override
  String get homeTaller => 'Вище';

  @override
  String get homeShorter => 'Нижче';

  @override
  String get homeTileSettings => 'Налаштування плитки';

  @override
  String get homeSearchName => 'Назва';

  @override
  String get homeSearchQuery => 'Запит';

  @override
  String get homeSearchQueryHint => 'Слова або ключ = значення';

  @override
  String get homeGridHint =>
      'Перетягніть плитку, щоб перемістити її, а її кут — щоб змінити розмір.';

  @override
  String get homeColumnHint =>
      'Утримуйте плитку, а потім перетягніть, щоб перемістити її. '
      'Перетягніть її кут, щоб змінити розмір.';

  @override
  String get homeActionAdd => 'Додати дію';

  @override
  String get homeActionAsk => 'Питати';

  @override
  String get homeActionAskHint => 'Запитується під час натискання кнопки';

  @override
  String get homeActionCaptureFolder => 'Тека для захоплень';

  @override
  String get homeActionDefaultFolder => 'Куди потрапляють нові нотатки';

  @override
  String get homeActionContext => 'Контекст';

  @override
  String get homeActionEdit => 'Редагувати дію';

  @override
  String get homeActionFieldAdd => 'Додати поле';

  @override
  String get homeActionFieldKey => 'Ключ frontmatter';

  @override
  String get homeActionFields => 'Поля';

  @override
  String get homeActionFixed => 'Фіксоване';

  @override
  String get homeActionFixedHint => 'Текст або {{date}}';

  @override
  String get homeActionFolder => 'Тека';

  @override
  String get homeActionIcon => 'Значок';

  @override
  String get homeActionKind => 'Робить';

  @override
  String get homeActionKindOpenNote => 'Відкрити нотатку';

  @override
  String get homeActionLabel => 'Підпис';

  @override
  String get homeActionNoNote => 'Нотатку не вибрано';

  @override
  String get homeActionNote => 'Нотатка';

  @override
  String get homeActionNoTemplate => 'Немає: порожня нотатка';

  @override
  String get homeActionNoteName => 'Назва';

  @override
  String get homeActionOpenAfter => 'Відкрити після створення';

  @override
  String get homeActionProject => 'Проєкт';

  @override
  String get homeActionTemplate => 'Шаблон';

  @override
  String homeActionMissing(String path) => '$path більше немає в бібліотеці';

  @override
  String get flashcardsName => 'Картки';
  @override
  String get newFlashcardsTitle => 'Нові картки';
  @override
  String get newFlashcardsDefault => 'Мої картки';
  @override
  String get showFlashcardsTooltip => 'Показати картки';
  @override
  String get flashcardsNoCategory => 'Без категорії';
  @override
  String flashcardsDueCount(int count) => 'До повторення: $count';
  @override
  String flashcardsNewCount(int count) => 'Нових: $count';
  @override
  String flashcardsCardCount(int count) => 'Карток: $count';
  @override
  String flashcardsStudyCount(int count) => 'Вчити: $count';
  @override
  String flashcardsStudyCards(int count) => 'Вчити карток: $count';
  @override
  String get flashcardsStudyDeck => 'Вчити цю колоду';
  @override
  String get flashcardsAddCard => 'Додати картку';
  @override
  String get flashcardsQuestion => 'Питання';
  @override
  String get flashcardsAnswer => 'Відповідь';
  @override
  String get flashcardsNextColumn => 'Наступна';
  @override
  String get flashcardsDue => 'До повторення';
  @override
  String get flashcardsNew => 'Нова';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'через 1 день' : 'через $count дн.';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'через 1 місяць' : 'через $count міс.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'через 1 рік' : 'через $count р.';
  @override
  String get flashcardsRepeated => 'Повторюється';
  @override
  String get flashcardsRepeatedTip => 'Це питання трапляється в колоді не раз';
  @override
  String get flashcardsEmpty => 'Карток ще немає';
  @override
  String get flashcardsEditCard => 'Редагувати картку';
  @override
  String get highlightCardsAction => 'Створити картку';
  @override
  String get highlightCardsCommand => 'Створити картки з виділень цієї книги…';
  @override
  String get highlightCardsTitle => 'Картки з виділень';
  @override
  String get highlightCardsCategory => 'Категорія колоди';
  @override
  String get highlightCardsExisting => 'Наявна колода…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Створено карток: $made · уже були: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ця нотатка не є колодою карток';
  @override
  String get highlightCardsNone => 'Немає виділень для карток';
  @override
  String get flashcardsSuspend => 'Призупинити картку';
  @override
  String get flashcardsResume => 'Відновити картку';
  @override
  String get flashcardsBury => 'Відкласти до завтра';
  @override
  String get flashcardsSuspended => 'Призупинено';
  @override
  String get flashcardsBuried => 'Відкладено';
  @override
  String get flashcardsLeech => 'Складна';
  @override
  String get flashcardsSentence => 'Речення';
  @override
  String get flashcardsEditNote =>
      'Прогрес зберігається, доки питання не зміниться. Niman '
      'перезаписує цю картку в нотатці.';
  @override
  String flashcardsKindRows(int count) => 'Рядків таблиці: $count';
  @override
  String flashcardsKindLines(int count) => 'Рядків «::»: $count';
  @override
  String flashcardsKindClozes(int count) => 'Пропусків: $count';
  @override
  String get flashcardsEditMarkdown => 'Редагувати як Markdown';
  @override
  String get flashcardsColumnsTitle => 'Стовпці питання й відповіді';
  @override
  String get flashcardsQuestionColumn => 'Стовпець питання';
  @override
  String get flashcardsAnswerColumn => 'Стовпець відповіді';
  @override
  String get flashcardsColumnsNone =>
      'Жодна таблиця в цій нотатці не має більше двох стовпців.';
  @override
  String get flashcardsResetAction => 'Скинути повторення цієї колоди';
  @override
  String get flashcardsResetTitle => 'Скинути повторення?';
  @override
  String get flashcardsResetBody =>
      'Кожна картка колоди знову стане новою. Нотатка не зміниться.';
  @override
  String get flashcardsResetConfirm => 'Скинути';
  @override
  String get commandNeedFlashcardNote => 'Потрібна відкрита нотатка з картками';

  @override
  String get flashcardsCardsLabel => 'Картки';
  @override
  String get flashcardsShowAnswer => 'Показати відповідь';
  @override
  String get flashcardsGradeAgain => 'Ще раз';
  @override
  String get flashcardsGradeHard => 'Важко';
  @override
  String get flashcardsGradeGood => 'Добре';
  @override
  String get flashcardsGradeEasy => 'Легко';
  @override
  String get flashcardsToday => 'сьогодні';
  @override
  String get flashcardsTomorrow => 'завтра';
  @override
  String flashcardsReviewTitle(String deck) => 'Навчання · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Ще раз: $count';
  @override
  String get flashcardsDoneToday => 'На сьогодні все';
  @override
  String flashcardsReviewedCount(int count) => 'Повторено: $count';
  @override
  String flashcardsMinutes(int count) => '$count хв';
  @override
  String flashcardsNextOn(String when) => 'Далі: $when';
  @override
  String get flashcardsNothingScheduled => 'Нічого не заплановано';
  @override
  String get flashcardsNextDeck => 'Наступна колода';
  @override
  String get flashcardsBackToDeck => 'Назад до колоди';
  @override
  String get flashcardsEndReview => 'Завершити повторення';
  @override
  String get tabStudy => 'Навчання';
  @override
  String get studyEmpty => 'Ще немає колод';
  @override
  String get studyEmptyHint => 'Нотатка з type: flashcard — це колода карток.';
  @override
  String get studyStatsTitle => 'Статистика';
  @override
  String get studyStatsForecast => 'До повторення в найближчі 14 днів';
  @override
  String get studyStatsReviewed =>
      'Картки, востаннє повторені за останні 14 днів';
  @override
  String studyStatsRetention(int percent) => "Запам'ятано: $percent%";
  @override
  String studyStatsStreak(int days) => 'Серія у днях: $days';
  @override
  String get studyStatsToday => 'Сьогодні';
  @override
  String get statisticsWeek => 'Тиждень';
  @override
  String get statisticsMonth => 'Місяць';
  @override
  String get statisticsYear => 'Рік';
  @override
  String get statisticsTasks => 'Виконані завдання';
  @override
  String get statisticsJournal => 'Дні в щоденнику';
  @override
  String get statisticsBooks => 'Прочитані книжки';
  @override
  String get statisticsReading => 'Час читання';
  @override
  String get statisticsStudy => 'Час навчання';
  @override
  String get statisticsCards => 'Повторені картки';
  @override
  String get statisticsWords => 'Написані слова';
  @override
  String get statisticsNotes => 'Створені нотатки';
  @override
  String statisticsSince(String date) => 'від $date';
  @override
  String statisticsHours(int hours) => '$hours год';
  @override
  String get statisticsFromFiles =>
      'Завдання, дні в щоденнику та прочитані книжки рахуються з ваших '
      'файлів, наскільки давно вони ведуться.';
  @override
  String get statisticsFromRecord =>
      'Інші числа рахуються від дня, коли було ввімкнено запис.';
  @override
  String get statisticsNothing => 'Цього дня нічого';
  @override
  String statisticsActiveDays(int days) => 'Активні дні: $days';
  @override
  String get statisticsLess => 'Менше';
  @override
  String get statisticsMore => 'Більше';
  @override
  String get statisticsRecorded => 'Що записується';
  @override
  String get statisticsAskTitle =>
      'Записувати вашу активність у цій бібліотеці?';
  @override
  String get statisticsAskBody =>
      'Niman уже рахує завдання, дні в щоденнику та прочитані книжки з '
      'ваших файлів. Це він може рахувати лише відтепер:';
  @override
  String get statisticsReadingHint =>
      'Хвилини на день, у книжках, PDF і коміксах';
  @override
  String get statisticsStudyHint => 'Хвилини й картки на день';
  @override
  String get statisticsWordsHint =>
      'Написані слова та створені нотатки на день, в усіх нотатках';
  @override
  String get statisticsAskPrivacy =>
      'Зберігаються лише денні підсумки, у теці бібліотеки: без назв і '
      'без тексту. Вони синхронізуються разом із бібліотекою. У '
      'спільній бібліотеці це підсумки всіх разом, без імен.';
  @override
  String get statisticsRecord => 'Записувати';
  @override
  String get statisticsPrevious => 'Попередній період';
  @override
  String get statisticsNext => 'Наступний період';
  @override
  String get homeTileActivity => 'Активність';
  @override
  String get statisticsThisWeek => 'Цей тиждень';
  @override
  String get studyStatsRecorded => 'Картки, повторені за останні 14 днів';
  @override
  String get statisticsGoals => 'Цілі';
  @override
  String get statisticsGoalsHint =>
      'Показуються на сторінці «Статистика» й на плитці «Активність». Без '
      'сповіщень';
  @override
  String get statisticsGoalBooks => 'Книжок за рік';
  @override
  String get statisticsGoalMinutes => 'Хвилин читання на день';
  @override
  String statisticsBooksIn(String year) => 'Книжки за $year';
  @override
  String get statisticsReadToday => 'Прочитано сьогодні';
  @override
  String statisticsOf(String done, String goal) => '$done з $goal';
  @override
  String get statisticsGoalNeedsReading => 'Потрібен запис часу читання';
  @override
  String get featureAboutStatistics =>
      'Виконані завдання, дні в щоденнику, прочитані книжки, а також '
      'час і слова, які ви дозволите рахувати';
  @override
  String get featureOffStatistics =>
      'Вимкнено: немає сторінки й нічого не записується. Записане '
      'залишається';
  @override
  String get settingsWordsStatistics =>
      'активність, відстеження, час читання, слова, приватність';
  @override
  String get settingsNewCardsPerDay => 'Нових карток на день';
  @override
  String get settingsNewCardsPerDayHint => 'На колоду. 0 — без нових карток.';
  @override
  String get settingsSuspendLeeches => 'Призупиняти складні картки';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Картка, яку ви забули $lapses разів, більше не з’являється.';
  @override
  String get settingsStudyStartOver => 'Почати спочатку';
  @override
  String get settingsResetAllReviews => 'Скинути всі повторення';
  @override
  String get resetAllReviewsTitle => 'Скинути всі повторення?';
  @override
  String get resetAllReviewsBody =>
      'Кожна картка кожної колоди знову стане новою. Нотатки не змінюються.';
  @override
  String get makeFlashcardsTitle => 'Створити картки';
  @override
  String get makeFlashcardsDeck => 'Колода';
  @override
  String get makeFlashcardsDeckHint =>
      'Категорії через /. Порожньо: Без категорії.';
  @override
  String get makeFlashcardsWrites => 'Записується у frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Створити карток: $count';
  @override
  String get makeFlashcardsNone =>
      'У цій нотатці немає таблиці, рядка :: чи виділення, з яких можна '
      'зробити картки.';
  @override
  String get commandNeedPlainNote => 'Потрібна відкрита нотатка без типу';
  @override
  String get commandNeedEditorOpen => 'Потрібна нотатка, відкрита в редакторі';
  @override
  String get studyNothingToday => 'Сьогодні нічого вчити';
  @override
  String get featureNameKanban => 'Канбан-дошки';
  @override
  String get newKanbanHere => 'Нова канбан-дошка тут';
  @override
  String get newKanbanTitle => 'Нова канбан-дошка';
  @override
  String get newKanbanDefault => 'Моя дошка';
  @override
  String get featureNameWhiteboards => 'Дошки';
  @override
  String get featureAboutWhiteboards => 'Вільна поверхня з карток і стрілок';
  @override
  String get featureNameProjects => 'Проєкти';
  @override
  String get featureAboutProjects =>
      'Романи та інша робота з власними видами нотаток';
  @override
  String get novelType => 'Роман';
  @override
  String get novelManuscript => 'Рукопис';
  @override
  String get novelScenes => 'Сцени';
  @override
  String get novelCharacters => 'Персонажі';
  @override
  String get novelWorld => 'Світ';
  @override
  String get novelScene => 'Сцена';
  @override
  String get novelCharacter => 'Персонаж';
  @override
  String get novelPlace => 'Місце';
  @override
  String get novelEvent => 'Подія';
  @override
  String get newProjectTitle => 'Новий проєкт';
  @override
  String get projectMakeFolder => 'Зробити цю теку проєктом';
  @override
  String get projectFolderTaken => 'Тут уже є щось із такою назвою';
  @override
  String get projectTypeEmpty => 'Порожній';
  @override
  String get projectTypeEmptyAbout => 'Нотатка проєкту й більше нічого';
  @override
  String get projectTypeNovelAbout =>
      'Сцени, персонажі, місця, події та рукопис';
  @override
  String get courseType => 'Курс';
  @override
  String get projectTypeCourseAbout => 'Заняття, завдання, теми та матеріали';
  @override
  String get researchType => 'Дослідження';
  @override
  String get projectTypeResearchAbout =>
      'Питання, джерела, експерименти та чернетки';
  @override
  String get thesisType => 'Дипломна робота';
  @override
  String get projectTypeThesisAbout =>
      'Питання, джерела, експерименти та рукопис';
  @override
  String get softwareType => 'Програма';
  @override
  String get projectTypeSoftwareAbout => 'Рішення, версії, роботи та проблеми';
  @override
  String get softwareBody => 'Що робить програма, і для кого.';
  @override
  String get softwareDecision => 'Рішення';
  @override
  String get softwareDecisions => 'Усі рішення';
  @override
  String get softwareVersions => 'Версії';
  @override
  String get softwareWork => 'Робота';
  @override
  String get softwareWorks => 'Роботи';
  @override
  String get softwareProblem => 'Проблема';
  @override
  String get softwareProblems => 'Проблеми';
  @override
  String get softwareTaken => 'Прийнято';
  @override
  String get softwareWhy => 'Чому';
  @override
  String get softwareProposed => 'Запропоноване';
  @override
  String get softwareInForce => 'Чинне';
  @override
  String get softwareSuperseded => 'Застаріле';
  @override
  String get softwareReplaces => 'Замінює';
  @override
  String get softwareReleaseDay => 'День випуску';
  @override
  String get softwarePlanned => 'Запланована';
  @override
  String get softwareReleased => 'Випущена';
  @override
  String get softwareSeverity => 'Серйозність';
  @override
  String get softwareSevere => 'Серйозна';
  @override
  String get softwareMedium => 'Середня';
  @override
  String get softwareMinor => 'Незначна';
  @override
  String get softwareOpen => 'Відкрита';
  @override
  String get softwareSolved => 'Розв’язана';
  @override
  String get softwareRejected => 'Відхилені варіанти';
  @override
  String get softwareNews => 'Нове';
  @override
  String get softwareRepeat => 'Як повторити';
  @override
  String get softwareCause => 'Причина';
  @override
  String get softwareOpenProblems => 'Відкриті проблеми';
  @override
  String get softwareDecided => 'Чинні рішення';
  @override
  String get softwareUnexplained => 'Рішення без пояснення';
  @override
  String get researchBody => 'Що ви хочете з’ясувати, і чому.';
  @override
  String get researchQuestions => 'Усі питання';
  @override
  String get researchSource => 'Джерело';
  @override
  String get researchSources => 'Джерела';
  @override
  String get researchExperiment => 'Експеримент';
  @override
  String get researchExperiments => 'Експерименти';
  @override
  String get researchDraft => 'Чернетка';
  @override
  String get researchDrafts => 'Чернетки';
  @override
  String get researchOpen => 'Відкрите';
  @override
  String get researchPartly => 'Частково';
  @override
  String get researchSettled => 'Вирішене';
  @override
  String get researchAnswer => 'Відповідь на зараз';
  @override
  String get researchAgainst => 'Суперечить';
  @override
  String get researchToRead => 'Прочитати';
  @override
  String get researchRead => 'Прочитане';
  @override
  String get researchStart => 'Початок';
  @override
  String get researchEnd => 'Кінець';
  @override
  String get researchToPrepare => 'Підготувати';
  @override
  String get researchConcluded => 'Завершений';
  @override
  String get researchResult => 'Результат';
  @override
  String get researchCited => 'Цитовані джерела';
  @override
  String get researchToWrite => 'Написати';
  @override
  String get researchWriting => 'Пишеться';
  @override
  String get researchRevising => 'На доопрацюванні';
  @override
  String get researchFinished => 'Готова';
  @override
  String get researchMethod => 'Метод';
  @override
  String get researchObservations => 'Спостереження';
  @override
  String get researchUnderWay => 'Поточні експерименти';
  @override
  String get researchOpposing => 'Суперечливі джерела';
  @override
  String get researchUnasked => 'Експерименти без питання';
  @override
  String get courseBody => 'Про що цей курс.';
  @override
  String get courseProgress => 'Поступ';
  @override
  String get courseNext => 'Найближчі завдання';
  @override
  String get courseReview => 'Повторити';
  @override
  String get courseLesson => 'Заняття';
  @override
  String get courseLessons => 'Усі заняття';
  @override
  String get courseAssignment => 'Завдання';
  @override
  String get courseAssignments => 'Усі завдання';
  @override
  String get courseTopic => 'Тема';
  @override
  String get courseTopics => 'Теми';
  @override
  String get courseMaterial => 'Матеріал';
  @override
  String get courseMaterials => 'Матеріали';
  @override
  String get courseDue => 'Термін';
  @override
  String get courseToAttend => 'Попереду';
  @override
  String get courseAttended => 'Пройдене';
  @override
  String get courseReviewed => 'Повторене';
  @override
  String get courseDoing => 'У роботі';
  @override
  String get courseHandedIn => 'Здане';
  @override
  String get courseGrade => 'Оцінка';
  @override
  String get courseUnderstood => 'Зрозуміло';
  @override
  String get courseNo => 'Ні';
  @override
  String get coursePartly => 'Частково';
  @override
  String get courseYes => 'Так';
  @override
  String get courseNeeds => 'Спершу потрібно';
  @override
  String get projectTypeOwnAbout => 'З ваших шаблонів';
  @override
  String get projectWillCreate => 'Буде створено';
  @override
  String projectWordsOf(int words, int goal) => '$words з $goal слів';
  @override
  String get projectsEmpty => 'Проєктів ще немає';
  @override
  String get projectsEmptyHint =>
      'Проєкт тримає разом нотатки однієї роботи: роман із його сценами, '
      'персонажами та місцями';
  @override
  String get projectsFolderTitle => 'Тека проєктів';
  @override
  String get projectsFolderSubtitle => 'Нові проєкти';
  @override
  String sheetNoTemplate(String kind) =>
      'Тип проєкту не має шаблону для „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Поля цього виду нотатки не вдається прочитати з шаблону';
  @override
  String get sheetOpenTemplate => 'Відкрити шаблон';
  @override
  String get manuscriptColumns => 'Стовпці';
  @override
  String get manuscriptList => 'Список';
  @override
  String get manuscriptOrder => 'Упорядкувати за';
  @override
  String get manuscriptGroup => 'Групувати за';
  @override
  String get manuscriptNoGroup => 'Без груп';
  @override
  String get manuscriptChapter => 'Розділ';
  @override
  String get manuscriptWords => 'Слова';
  @override
  String get manuscriptAddChapter => 'Додати розділ';
  @override
  String get manuscriptChapterHint => 'Назва розділу';
  @override
  String get manuscriptDeleteChapter => 'Видалити розділ';
  @override
  String get manuscriptTakeOut => 'Вийняти з книги';
  @override
  String get manuscriptNotPlaced => 'Не розміщені';
  @override
  String get manuscriptNotPlacedAbout =>
      'Нотатки проєкту, яких не називає жоден розділ';
  @override
  String get showManuscriptTooltip => 'Показати рукопис';
  @override
  String get whiteboardFromProject => 'З проєкту';
  @override
  String get whiteboardOnlyAbsent => 'Лише те, чого тут немає';
  @override
  String get whiteboardTurnInto => 'Перетворити на';
  @override
  String get whiteboardPlainNote => 'Звичайна нотатка';
  @override
  String get whiteboardLayOutScenes => 'Розкласти за розділами';
  @override
  String get overviewLast => 'Продовжити звідси';
  @override
  String get overviewChecks => 'Потрібно впорядкувати';
  @override
  String get overviewCustomise => 'Налаштувати';
  @override
  String get overviewAddPanel => 'Додати панель';
  @override
  String get overviewFromNotes => 'З нотаток проєкту';
  @override
  String get overviewFromScratch => 'З нуля';
  @override
  String get overviewOwnView => 'Власне подання';
  @override
  String get overviewOwnText => 'Текст';
  @override
  String get overviewPresent => 'Уже є';
  @override
  String get overviewStandard => 'Повернути стандартний';
  @override
  String get overviewHalf => 'Половина ширини';
  @override
  String get overviewFull => 'Уся ширина';
  @override
  String get viewEdit => 'Змінити подання';
  @override
  String get viewInsert => 'Подання нотаток';
  @override
  String get viewHow => 'Як їх показувати';
  @override
  String get viewParts => 'Готові частини';
  @override
  String get viewCounts => 'Підрахунки';
  @override
  String get viewHintTable =>
      'Рядок для кожної нотатки, стовпець для кожної властивості';
  @override
  String get viewHintCards =>
      'Картка для кожної нотатки, з її зображенням, якщо воно є';
  @override
  String get viewHintColumns =>
      'Дошка: картка, перенесена в інший стовпець, змінює свою нотатку';
  @override
  String get viewHintCounts => 'Скільки нотаток мають кожне значення';
  @override
  String get viewHintProgress => 'Написані слова порівняно з метою';
  @override
  String get viewHintProjects => 'Проєкти, які є його частиною';
  @override
  String get viewHintChapters => 'Розділи з їхніми словами';
  @override
  String get viewHintTimeline => 'Те, що відбувається, у порядку подій';
  @override
  String get viewHintChecks => 'Що залишилося впорядкувати';
  @override
  String get viewWhich => 'Які нотатки';
  @override
  String get viewWhichHint =>
      'Один вид або кілька; без вибору — нотатки всіх видів';
  @override
  String get viewAddCondition => 'Додати умову';
  @override
  String get viewIs => 'дорівнює';
  @override
  String get viewIsNot => 'не дорівнює';
  @override
  String get viewHas => 'є';
  @override
  String get viewLacks => 'відсутнє';
  @override
  String get viewRest => 'Інші слова для пошуку';
  @override
  String get viewRestHint =>
      'Як у полі пошуку: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Де шукати';
  @override
  String get viewHere => 'Цей проєкт';
  @override
  String get viewEverywhere => 'Уся бібліотека';
  @override
  String get viewSees => 'Що показувати з кожної нотатки';
  @override
  String get viewSeesHint => 'У такому порядку; перетягніть, щоб перемістити';
  @override
  String get viewOrder => 'Групи та порядок';
  @override
  String get viewNoGroup => 'Без груп';
  @override
  String get viewNoSort => 'Як їх знаходить пошук';
  @override
  String get viewMost => 'Щонайбільше';
  @override
  String get viewGroupHint =>
      'Один заголовок, стовпець або підрахунок для кожного значення';
  @override
  String get viewShowText => 'Показати текст у нотатці';
  @override
  String get viewFix => 'Виправити в редакторі';
  @override
  String get formatPanelNoView =>
      'Поза бібліотекою немає нотаток, які можна показати';
  @override
  String get viewNoProject => 'Ця нотатка не належить до жодного проєкту.';
  @override
  String get projectTypesTitle => 'Типи проєктів';
  @override
  String get projectTypesAbout =>
      'Уже написані нотатки не переписуються: властивість, прибрана тут, '
      'лишається в них.';
  @override
  String get projectOverview => 'Огляд';
  @override
  String get typeOverviewAbout =>
      'Кожен новий проєкт цього типу починається з цих панелей. Наявні проєкти '
      'лишаються як були.';
  @override
  String get typeOverviewNotesOf => 'З нотатками проєкту';
  @override
  String get kindNewAbout =>
      'Вид нотаток має власні властивості, як сцена має статус. Ви додасте їх '
      'потім.';
  @override
  String get kindOne => 'Одна називається';
  @override
  String get kindOneHint => 'Назва кнопки, що її створює.';
  @override
  String get kindMany => 'Багато називаються';
  @override
  String get kindManyHint => 'Назва їхньої теки та панелі.';
  @override
  String get kindInOverview => 'Показувати їх в огляді';
  @override
  String get kindInOverviewHint => 'Панель у нових проєктах цього типу.';
  @override
  String get kindInProjects => 'Також у проєктах, які вже є';
  @override
  String get kindInProjectsHint => 'Панель додається в кінець їхнього огляду.';
  @override
  String get fieldNameHint => 'Те, що ви читаєте на картці нотатки.';
  @override
  String get fieldTextHint => 'Кілька слів, як ви їх напишете.';
  @override
  String get fieldNumberHint => 'Число, щоб порівнювати й сортувати.';
  @override
  String get fieldDateHint => 'День календаря.';
  @override
  String get fieldStoryDateHint => 'День історії, у її власному календарі.';
  @override
  String get fieldBooleanHint => 'Так або ні, з прапорцем.';
  @override
  String get fieldPictureHint => 'Зображення з бібліотеки, показане на картці.';
  @override
  String get fieldFileHint => 'Файл із бібліотеки, що відкривається з картки.';
  @override
  String get fieldChoiceHint =>
      'Для статусу, ролі, пріоритету: завжди однакові значення, які можна '
      'рахувати й ставити в стовпці.';
  @override
  String get fieldLinkHint => 'Інша нотатка, за один дотик.';
  @override
  String get fieldLinksHint => 'Кілька нотаток, кожна за один дотик.';
  @override
  String get fieldChoicesHint => 'Стовпці й підрахунки йдуть у цьому порядку.';
  @override
  String get fieldChoiceAdd => 'Додати значення';
  @override
  String get fieldListHint => 'Поруч із назвою, у списку нотаток.';
  @override
  String get fieldTimelineHint => 'На картці свого дня: потрібна дата.';
  @override
  String get fieldWhiteboardHint => 'Під назвою, коли нотатка на дошці.';
  @override
  String get fieldSheetHint => 'На картці нотатки вона видима завжди.';
  @override
  String get fieldExample => 'Як це виглядає в нотатці';
  @override
  String get fieldWritten => 'Як це записано в нотатці';
  @override
  String get typeIntro => 'Що таке тип проєкту?';
  @override
  String get typeIntroOverview => 'Панелі, з якими відкривається новий проєкт.';
  @override
  String get typeIntroKinds => 'Види нотаток';
  @override
  String get typeIntroKindsHint =>
      'Сцени, персонажі, місця: ті, що вам потрібні.';
  @override
  String get typeIntroFieldsHint => 'Що ви записуєте про кожну й де це видно.';
  @override
  String get guideOpen => 'Відкрити посібник';
  @override
  String get projectKindAdd => 'Додати вид нотатки';
  @override
  String get projectTypeNews => 'Нове в типі застосунку';
  @override
  String get projectTypeNewsAbout =>
      'Цей тип — копія. Позначене додається до нього, і більше нічого не '
      'змінюється.';
  @override
  String get fieldStoryDate => 'дата в історії';
  @override
  String get fieldPicture => 'зображення';
  @override
  String get fieldFile => 'файл';
  @override
  String get fileFromDevice => 'З цього пристрою…';
  @override
  String get fieldChoice => 'вибір';
  @override
  String get fieldLink => 'посилання на нотатку';
  @override
  String get fieldLinks => 'посилання на нотатки';
  @override
  String get fieldChoices => 'Значення, по одному в рядку';
  @override
  String get fieldLinkAny => 'Будь-яка нотатка';
  @override
  String get fieldShownIn => 'Показується також у';
  @override
  String get fieldRenameNotes => 'Перейменувати її й у нотатках?';
  @override
  String get projectPartOf => 'Частина проєкту';
  @override
  String get overviewMisplaced =>
      'Частина самого себе або проєкту, якого немає';
  @override
  String get overviewLoose => 'Нотатки поза розділами';
  @override
  String get overviewAlone => 'Персонажі без сцен';
  @override
  String get manuscriptSceneTitles => 'Назви нотаток';
  @override
  String get manuscriptGone => 'Нотатки, яких уже немає';
  @override
  String get storyRealCalendar => 'Справжній календар';
  @override
  String get storyNewCalendar => 'Новий календар';
  @override
  String get storyMainCalendar => 'Основний календар';
  @override
  String get storyMakeMain => 'Зробити основним календарем';
  @override
  String get storyOtherCalendar =>
      'Спосіб читати й вводити дату: нотатки зберігають дату основного '
      'календаря.';
  @override
  String get storyMonths => 'Місяці';
  @override
  String get storyAddMonth => 'Додати місяць';
  @override
  String get storyMonthBroken => 'Немає кількості днів';
  @override
  String get storyDays => 'Дні';
  @override
  String get storyLeapDays => 'Високосні дні';
  @override
  String get storyLeapEvery => 'Раз на скільки років';
  @override
  String get storyWeek => 'Дні тижня';
  @override
  String get storyEra => 'Після року';
  @override
  String get storyEraBefore => 'До першого року';
  @override
  String get storyFirstDay => 'Його перший день припадає на';
  @override
  String get storySharedDay => 'Вказати спільний день';
  @override
  String get storySameDays => 'Ті самі дні в обох';
  @override
  String get storyTime => 'Час';
  @override
  String get storyOutside => 'Дати, яких немає в календарі';
  @override
  String get storyDatesMoved => 'Ці дати означали б інший день';
  @override
  String get storyDatesLeave => 'Залишити дати';
  @override
  String get storyDatesMove => 'Перенести дати';
  @override
  String get timelineTitle => 'Стрічка часу';
  @override
  String get timelineChronology => 'Хронологія';
  @override
  String get timelinePlot => 'Сюжет';
  @override
  String get timelineCompact => 'Стисло';
  @override
  String get timelineToScale => 'У масштабі';
  @override
  String get timelineOutOfOrder => 'Розказано поза порядком';
  @override
  String get timelineNoDate => 'Без дати';
  @override
  String get timelineAbout =>
      'Дайте нотатці дату, і вона буде тут, у порядку, у якому все '
      'відбувається.';
  @override
  String get timelineChanged =>
      'Не виконано: нотатка змінилася. Спробуйте ще раз.';
  @override
  String get timelineBoth => 'Хронологія і сюжет';
  @override
  String get timelinePresent => 'Присутній';
  @override
  String get timelineTwice => 'У двох сценах одночасно';
  @override
  String get timelineSetTime => 'Указати час';
  @override
  String get timelineRows => 'Рядки…';
  @override
  String get timelineAllRows => 'Усі';
  @override
  String get novelUntil => 'До';
  @override
  String get novelWhen => 'Коли';
  @override
  String get novelPov => 'Точка зору';
  @override
  String get novelStatus => 'Стан';
  @override
  String get novelPortrait => 'Портрет';
  @override
  String get novelRole => 'Роль';
  @override
  String get novelAge => 'Вік';
  @override
  String get novelBorn => 'Народження';
  @override
  String get novelHome => 'Живе в';
  @override
  String get novelWants => 'Хоче';
  @override
  String get novelFears => 'Боїться';
  @override
  String get novelTies => 'Зв’язки';
  @override
  String get novelPicture => 'Зображення';
  @override
  String get novelIdea => 'Ідея';
  @override
  String get novelDraft => 'Чернетка';
  @override
  String get novelRevision => 'Редагування';
  @override
  String get novelDone => 'Готово';
  @override
  String get novelProtagonist => 'Протагоніст';
  @override
  String get novelAlly => 'Союзник';
  @override
  String get novelAntagonist => 'Антагоніст';
  @override
  String get novelSpeaks => 'Як говорить';
  @override
  String get novelChanges => 'Що змінюється';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” потребує під собою налаштувань, наприклад label: Ім’я';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'невідомий вид поля „$name”; види: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'невідоме налаштування „$name”; поле має: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: потребує списку, наприклад [a, b]';
  @override
  String get newWhiteboardHere => 'Нова дошка тут';
  @override
  String get newWhiteboardTitle => 'Нова дошка';
  @override
  String get newWhiteboardDefault => 'Моя дошка';
  @override
  String get whiteboardChangedSize => 'Розмір змінено';
  @override
  String get whiteboardChangedText => 'Текст змінено';
  @override
  String get whiteboardChangedColor => 'Колір змінено';
  @override
  String get whiteboardChangedName => 'Перейменовано';
  @override
  String get whiteboardChangedFile => 'Інший файл';
  @override
  String get whiteboardChangedPart => 'Інша частина файлу';
  @override
  String get whiteboardChangedAddress => 'Інша адреса';
  @override
  String get whiteboardChangedBackground => 'Тло змінено';
  @override
  String get whiteboardChangedKind => 'Інший вид картки';
  @override
  String get whiteboardChangedOther => 'Змінено інші відомості';
  @override
  String get whiteboardChangedLabel => 'Підпис змінено';
  @override
  String get whiteboardChangedCards => 'Між іншими картками';
  @override
  String get whiteboardChangedEnds => 'Змінено сторони або кінці';
  @override
  String get whiteboardEmpty => 'Ця дошка порожня.';
  @override
  String get whiteboardUnreadable => 'Не вдалося прочитати цю дошку.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: текст змінено у двох місцях. Збережено обидва, поруч.';
  @override
  String get whiteboardChangedOnDisk =>
      'Інша програма змінила цю дошку. Та версія збережена в історії.';
  @override
  String get whiteboardSaveFailed =>
      'Не вдалося зберегти дошку. Niman спробує ще раз.';
  @override
  String get whiteboardGone =>
      'Цієї дошки вже немає на диску. Її вміст залишається тут.';
  @override
  String get whiteboardSaveAgain => 'Зберегти ще раз';
  @override
  String get whiteboardAddText => 'Додати текстову картку';
  @override
  String get whiteboardFit => 'Вмістити на екрані';
  @override
  String get whiteboardCards => 'Картки';
  @override
  String get whiteboardArrows => 'Стрілки';
  @override
  String get whiteboardTurnUndoNotice =>
      'Картка знову стала текстом; нотатка залишається в бібліотеці.';
  @override
  String get whiteboardIdTwice =>
      'Не змінено: інша картка або стрілка у файлі має той самий id.';
  @override
  String get whiteboardOutsideGroups => 'Поза групами';
  @override
  String get whiteboardNoteMissing => 'Нотатку не знайдено';
  @override
  String get whiteboardLookFor => 'Знайти її';
  @override
  String whiteboardInGroup(String group) => 'У групі: $group';
  @override
  String whiteboardArrowTo(String names) => 'Стрілка до: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Стрілка від: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Стрілка в обидва боки: $names';
  @override
  String whiteboardArrowLine(String names) => 'Лінія до: $names';
  @override
  String get whiteboardConnectCard => 'З’єднати з іншою карткою';
  @override
  String get whiteboardMoveToGroup => 'Перемістити до іншої групи';
  @override
  String get whiteboardAddToGroup => 'Додати картку сюди';
  @override
  String get whiteboardAddHere => 'Додати посередині екрана';
  @override
  String get whiteboardAddLibraryNote => 'Нотатка або файл із бібліотеки';
  @override
  String get whiteboardAddSystemFile => 'Зображення або файл';
  @override
  String get whiteboardAddFromLibrary => 'Додати нотатку або файл';
  @override
  String get whiteboardFindFile => 'Пошук нотаток і файлів';
  @override
  String get whiteboardAlreadyHere => 'Уже на цій дошці';
  @override
  String get whiteboardEditText => 'Редагувати текст';
  @override
  String get whiteboardFileMissing => 'Файл не знайдено';
  @override
  String get whiteboardKindText => 'Текст';
  @override
  String get whiteboardKindNote => 'Нотатка';
  @override
  String get whiteboardKindPicture => 'Зображення';
  @override
  String get whiteboardKindBook => 'Книга';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Комікс';
  @override
  String get whiteboardKindAudio => 'Аудіо';
  @override
  String get whiteboardKindVideo => 'Відео';
  @override
  String get whiteboardKindWhiteboard => 'Дошка';
  @override
  String get whiteboardKindFile => 'Файл';
  @override
  String get whiteboardKindPage => 'Вебсторінка';
  @override
  String get whiteboardKindGroup => 'Група';
  @override
  String get whiteboardKindOther => 'Картка';
  @override
  String get whiteboardEmptyText => 'Порожній текст';
  @override
  String get whiteboardUnnamedGroup => 'Група без назви';
  @override
  String get whiteboardOpenAddressTitle => 'Відкрити в іншому застосунку?';
  @override
  String get whiteboardOpenAddressBody =>
      'Ця адреса не є вебсторінкою. Її відкриє інший застосунок:';
  @override
  String get whiteboardConnectPrompt => 'Торкніться картки, до якої вона веде';
  @override
  String get whiteboardAddCard => 'Додати';
  @override
  String get whiteboardGroupName => 'Назва групи';
  @override
  String get whiteboardArrowLabel => 'Підпис стрілки';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Стрілка: «$from» → «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Вістря на початку';
  @override
  String get whiteboardArrowHeadEnd => 'Вістря в кінці';
  @override
  String get whiteboardConnect => 'З’єднати';
  @override
  String whiteboardConnectFrom(String name) => 'Від: «$name»';
  @override
  String get whiteboardBringToFront => 'На передній план';
  @override
  String get whiteboardSendToBack => 'На задній план';
  @override
  String get whiteboardTurnIntoNote => 'Перетворити на нотатку';
  @override
  String get whiteboardCopyCards => 'Копіювати картки';
  @override
  String get whiteboardPaste => 'Вставити';
  @override
  String get whiteboardColorCyan => 'Блакитний';
  @override
  String get whiteboardChooseText => 'Вибрати текст';
  @override
  String whiteboardTextsTwice(int count) => 'Тексти, збережені двічі: $count';
  @override
  String whiteboardChosen(int count) => 'Вибрано: $count';
  @override
  String get whiteboardFirstText => 'Перший текст';
  @override
  String get whiteboardSecondText => 'Другий текст';
  @override
  String get whiteboardMergedAlready => 'Уже об’єднано';
  @override
  String get whiteboardFromElsewhere => 'З іншого місця';
  @override
  String get whiteboardExportPdf => 'Експортувати як PDF';
  @override
  String get whiteboardZoomTo100 => 'Масштаб 100%';
  @override
  String get whiteboardNameNewNote => 'Назва нотатки';
  @override
  String get whiteboardWebAddress => 'Адреса сторінки';
  @override
  String get whiteboardSelectionLabel => 'Що вибрано';
  @override
  String get kanbanColumnTodo => 'Зробити';
  @override
  String get kanbanColumnDoing => 'У роботі';
  @override
  String get kanbanColumnDone => 'Готово';
  @override
  String get showKanbanTooltip => 'Показати дошку';
  @override
  String get kanbanAddCard => 'Додати картку';
  @override
  String get kanbanAddColumn => 'Додати стовпець';
  @override
  String get kanbanCardHint => 'Назва картки';
  @override
  String get kanbanColumnHint => 'Назва стовпця';
  @override
  String get kanbanCardActions => 'Дії картки';
  @override
  String get kanbanColumnActions => 'Дії стовпця';
  @override
  String get kanbanDeleteColumn => 'Видалити стовпець';
  @override
  String get kanbanMoveLeft => 'Перемістити ліворуч';
  @override
  String get kanbanMoveRight => 'Перемістити праворуч';
  @override
  String get kanbanMoveUp => 'Перемістити вгору';
  @override
  String get kanbanMoveDown => 'Перемістити вниз';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Картка $position з $total, стовпець $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Переміщено до $column, позиція $position з $total';
  @override
  String get kanbanMoveTo => 'Перемістити до…';
  @override
  String get kanbanLongPressHint => 'Утримуйте картку, щоб перемістити її';
  @override
  String get kanbanEmptyColumn => 'У цьому стовпці немає карток';
  @override
  String get kanbanEditCard => 'Редагувати картку';
  @override
  String get kanbanSetLimit => 'Задати ліміт карток…';
  @override
  String get kanbanClearLimit => 'Прибрати ліміт';
  @override
  String get kanbanLimitHint => 'Найбільша кількість карток у стовпці';
  @override
  String get kanbanCollapseColumn => 'Згорнути стовпець';
  @override
  String get kanbanExpandColumn => 'Розгорнути стовпець';
  @override
  String get kanbanUnsorted => 'Без стовпця';
  @override
  String get kanbanQueryNoColumns =>
      'Додайте до frontmatter список columns:, щоб задати стовпці дошки.';
  @override
  String kanbanQueryEmpty(String tag) => 'Жодна нотатка ще не має тега #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Відкрити $path';
  @override
  String get tasksForNoteTitle => 'Завдання до цієї нотатки';
  @override
  String get tasksForNoteEmpty => 'Жодне завдання не посилається на цю нотатку';
  @override
  String get tasksForNoteNew => 'Нове завдання';
  @override
  String get tasksForNoteNewHere => 'Нове завдання до цієї нотатки';
  @override
  String get moveToTasks => 'Перемістити в завдання';
  @override
  String get moveToTasksConfirm => 'Перемістити';
  @override
  String get movedToTasksOne => 'Переміщено в завдання';
  @override
  String movedToTasks(int n) => 'Переміщено в завдання: $n';
  @override
  String get moveToTasksHasSubItems => 'Має підпункти — спершу перемістіть їх';
  @override
  String get moveToTasksNeedsItem => 'Поставте курсор на пункт із прапорцем';
  @override
  String get moveToTasksSubtitle =>
      'Перетворює пункти з прапорцем на завдання й прибирає їх із нотатки';
  @override
  String get todoBlockTitle => 'Завдання';
  @override
  String get todoBlockLinkedHere => 'пов’язані з цією нотаткою';
  @override
  String todoBlockLinkedTo(String note) => 'пов’язані з $note';
  @override
  String todoBlockProject(String name) => 'проєкт $name';
  @override
  String todoBlockContext(String name) => 'контекст $name';
  @override
  String todoBlockTag(String name) => 'тег $name';
  @override
  String viewNot(String what) => 'не $what';
  @override
  String viewWith(String what) => 'з полем «$what»';
  @override
  String viewWithout(String what) => 'без поля «$what»';
  @override
  String get todoBlockDueOverdue => 'прострочені';
  @override
  String get todoBlockDueToday => 'термін сьогодні';
  @override
  String todoBlockDueWithin(int days) => 'термін протягом $days дн.';
  @override
  String todoBlockDueOn(String date) => 'термін $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'термін від $from до $to';
  @override
  String todoBlockPriority(String range) => 'пріоритет $range';
  @override
  String get todoBlockDoneOnly => 'виконані';
  @override
  String get todoBlockOpenAndDone => 'відкриті й виконані';
  @override
  String get todoBlockSortPriority => 'за пріоритетом';
  @override
  String get todoBlockSortFile => 'у порядку файлу';
  @override
  String todoBlockUnknownKey(String key) => 'Невідомий ключ $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Невідомий ключ $key — можливо, $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Не вдалося прочитати “$value” для $key. Очікується: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key потрібне значення';
  @override
  String get todoBlockNoColon => 'Очікується “ключ: значення”';
  @override
  String todoBlockRepeatedKey(String key) => '$key вказано двічі';
  @override
  String todoBlockLine(int n) => 'Рядок $n блока';
  @override
  String todoBlockNoNote(String name) => 'Жодна нотатка не відповідає $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Кілька нотаток відповідають $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1
      ? 'щодня'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожні $n дні'
      : 'кожні $n днів';
  @override
  String recurWeeks(int n) => n == 1
      ? 'щотижня'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожні $n тижні'
      : 'кожні $n тижнів';
  @override
  String recurMonths(int n) => n == 1
      ? 'щомісяця'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожні $n місяці'
      : 'кожні $n місяців';
  @override
  String recurYears(int n) => n == 1
      ? 'щороку'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожні $n роки'
      : 'кожні $n років';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'кожного робочого дня'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'кожні $n робочі дні'
      : 'кожні $n робочих днів';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 5, 6, 7}.contains(weekday)
        ? const ['1-а', '2-а', '3-я', '4-а', 'остання']
        : const ['1-й', '2-й', '3-й', '4-й', 'останній'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, від терміну';
  @override
  String get todoRepeat => 'Повтор';
  @override
  String get todoRepeatNever => 'Ніколи';
  @override
  String get todoRepeatCustom => 'Свій…';
  @override
  String get recurEvery => 'Кожні';
  @override
  String get recurUnitDays => 'Дні';
  @override
  String get recurUnitWeeks => 'Тижні';
  @override
  String get recurUnitMonths => 'Місяці';
  @override
  String get recurUnitYears => 'Роки';
  @override
  String get recurFromDueDate => 'Від терміну';
  @override
  String get recurFromCompletion => 'Від виконання';

  @override
  String get settingsSectionDictionaries => 'Словники';

  @override
  String get dictionariesIntro =>
      'Значення шукають у словниках, що зберігаються на цьому пристрої, по '
      'одному на мову. Пошук ніколи не виходить у мережу.';

  @override
  String get dictionariesInstalled => 'Установлені';

  @override
  String get dictionariesDownload => 'Завантажити словник';

  @override
  String get dictionariesSearchHint => 'Пошук мови';

  @override
  String get dictionariesNoneInstalled => 'Жодного словника ще не встановлено.';

  @override
  String get dictionariesUnavailable => 'Словників для завантаження ще немає.';

  @override
  String get dictionariesNoMatch => 'Жодна мова не відповідає пошуку.';

  @override
  String get dictionariesAllInstalled => 'Усі доступні словники встановлено.';

  @override
  String dictionaryDefinitions(String language) => 'Визначення: $language';

  @override
  String dictionaryServes(String languages) => 'Для: $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Видалити словник $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Звільнить $size. Його можна завантажити знову.';

  @override
  String get dictionaryUnpacking => 'Розпакування…';

  @override
  String dictionaryIndexing(int percent) => 'Створення індексу… $percent%';

  @override
  String dictionaryUnusable(String reason) =>
      'Не можна використовувати: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Не вдалося видалити словник $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Мова PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF не вказує, якою мовою він написаний, тому використовується перша '
      'мова перевірки правопису бібліотеки, доки ви не зміните її на панелі '
      "значень. Вибір запам'ятовується для цього файлу.";

  @override
  String get dictionaryNotice =>
      'Словники зберігаються в папці даних застосунку, а не в бібліотеці: '
      'вони не синхронізуються й не є нотатками. Індекс словника '
      'відновлюється сам, якщо його видалити.';

  @override
  String get dictionaryLicense =>
      'Тексти з Wiktionary, CC BY-SA 4.0 і GFDL, вилучені за допомогою '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Не вдалося створити індекс: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Значення';

  @override
  String get lookUpSelectWord => 'Виділіть слово, щоб побачити його значення';

  @override
  String get lookUpCopy => 'Копіювати визначення';

  @override
  String get lookUpAnnotate => 'Анотувати визначенням';

  @override
  String get lookUpLanguageTitle => 'Шукати в';

  @override
  String get lookUpBack => 'Назад до попереднього пошуку';

  @override
  String lookUpFromForm(String form) => 'З форми «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'З форми «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) =>
      'Форма слова «$lemma» ($tags)';

  @override
  String lookUpFormOfPlain(String lemma) => 'Форма слова «$lemma»';

  @override
  String get lookUpForms => 'Форми';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Також пишеться «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Визначення англійською';

  @override
  String get lookUpDidYouMean => 'Можливо, ви мали на увазі';

  @override
  String get lookUpNearby => 'Сусідні статті';

  @override
  String lookUpNoDefinition(String language) => '$language · без визначення';

  @override
  String lookUpNotFound(String language) =>
      'Словник: $language — для цього немає статті, як і форми, від якої її '
      'можна утворити.';

  @override
  String lookUpNoPack(String language) =>
      'На цьому пристрої немає словника: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Завантажити $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'або змінити мову';

  @override
  String lookUpNoPackOffered(String language) =>
      'Словник: $language — ще немає для завантаження.';

  @override
  String lookUpUnavailable(String language) =>
      'Словник: $language — неможливо використати.';

  @override
  String get lookUpOpenSettings => 'Відкрити словники в налаштуваннях';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'іменник',
    'name': 'власна назва',
    'verb': 'дієслово',
    'adj': 'прикметник',
    'adv': 'прислівник',
    'pron': 'займенник',
    'det': 'детермінатив',
    'prep': 'прийменник',
    'postp': 'післяйменник',
    'conj': 'сполучник',
    'intj': 'вигук',
    'num': 'числівник',
    'article': 'артикль',
    'particle': 'частка',
    'prefix': 'префікс',
    'suffix': 'суфікс',
    'phrase': 'фраза',
    'proverb': 'приказка',
    'abbrev': 'скорочення',
    'contraction': 'стягнена форма',
    'masculine': 'чоловічий рід',
    'feminine': 'жіночий рід',
    'neuter': 'середній рід',
    'common': 'спільний рід',
    'singular': 'однина',
    'plural': 'множина',
    'dual': 'двоїна',
    'first-person': 'перша особа',
    'second-person': 'друга особа',
    'third-person': 'третя особа',
    'present': 'теперішній час',
    'past': 'минулий час',
    'future': 'майбутній час',
    'imperfect': 'імперфект',
    'preterite': 'претерит',
    'participle': 'дієприкметник',
    'infinitive': 'інфінітив',
    'gerund': 'герундій',
    'indicative': 'дійсний спосіб',
    'subjunctive': 'умовний спосіб',
    'conditional': 'кондиціоналіс',
    'imperative': 'наказовий спосіб',
    'comparative': 'вищий ступінь',
    'superlative': 'найвищий ступінь',
    'diminutive': 'зменшувальна форма',
    'nominative': 'називний відмінок',
    'accusative': 'знахідний відмінок',
    'genitive': 'родовий відмінок',
    'dative': 'давальний відмінок',
    'definite': 'означений',
    'indefinite': 'неозначений',
    'active': 'активний стан',
    'passive': 'пасивний стан',
    'alternative': 'варіантна форма',
  };

  @override
  String get shortcutReaderSection => 'Читання книг і PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Нова блок-схема';
  @override
  String get diagramBuilderTitleSequence => 'Нова діаграма послідовності';
  @override
  String get diagramBuilderTitlePie => 'Нова кругова діаграма';
  @override
  String get diagramBuilderTitleMindMap => 'Нова карта думок';
  @override
  String get diagramBuilderEditTitleMindMap => 'Редагувати карту думок';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Карта думок. Теми: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Додати тему під цією';
  @override
  String get diagramBuilderAddTopicBeside => 'Додати тему поруч із цією';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Видалити цю тему?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Разом із нею видаляються й теми під нею: $count.';
  @override
  String get diagramBuilderShapePlain => 'Без контуру';
  @override
  String get diagramBuilderShapeCloud => 'Хмара';
  @override
  String get diagramBuilderShapeBang => 'Спалах';
  @override
  String get diagramBuilderTitleGantt => 'Нова діаграма Ганта';
  @override
  String get diagramBuilderEditTitleGantt => 'Редагувати діаграму Ганта';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Діаграма Ганта. Завдання: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Додайте завдання, щоб побачити діаграму.';
  @override
  String get diagramBuilderAddTask => 'Завдання';
  @override
  String get diagramBuilderAddTaskAfter => 'Додати завдання після цього';
  @override
  String get diagramBuilderTaskStarts => 'Початок';
  @override
  String get diagramBuilderTaskEnds => 'Кінець';
  @override
  String get diagramBuilderTaskPrevious => 'Коли закінчиться попереднє';
  @override
  String get diagramBuilderTaskOnDate => 'У певну дату';
  @override
  String diagramBuilderTaskUntil(String name) => 'До початку: $name';
  @override
  String get diagramBuilderTaskLasts => 'Триває';
  @override
  String get diagramBuilderTaskHours => 'Години';
  @override
  String get diagramBuilderTaskMinutes => 'Хвилини';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Пишіть у форматі $format';
  @override
  String get diagramBuilderTaskProgress => 'Перебіг';
  @override
  String get diagramBuilderTaskPlanned => 'Заплановано';
  @override
  String get diagramBuilderTaskActive => 'Виконується';
  @override
  String get diagramBuilderTaskDone => 'Готово';
  @override
  String get diagramBuilderTaskCritical => 'Критичне';
  @override
  String get diagramBuilderTaskMilestone => 'Віха';
  @override
  String get diagramBuilderDaysOff => 'Вихідні дні';
  @override
  String get diagramBuilderDayOff => 'Дата';
  @override
  String get diagramBuilderAxisFormat => 'Дати на осі';
  @override
  String get diagramBuilderTitleTimeline => 'Нова часова шкала';
  @override
  String get diagramBuilderEditTitleTimeline => 'Редагувати часову шкалу';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Часова шкала. Періоди: $periods. Події: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Додайте період, щоб побачити часову шкалу.';
  @override
  String get diagramBuilderAddPeriod => 'Період';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Видалити цей період?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Разом із ним видаляються й його події: $count.';
  @override
  String get diagramBuilderTitleState => 'Нова діаграма станів';
  @override
  String get diagramBuilderEditTitleState => 'Редагувати діаграму станів';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Діаграма станів. Стани: $states. Стрілки: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Додайте стан, щоб побачити діаграму.';
  @override
  String diagramBuilderStatesTab(int count) => 'Стани $count';
  @override
  String get diagramBuilderAddState => 'Стан';
  @override
  String get diagramBuilderAddStateAfter => 'Додати стан після цього';
  @override
  String get diagramBuilderAddStateBeside => 'Додати стан поруч із цим';
  @override
  String get diagramBuilderShapeStart => 'Початок';
  @override
  String get diagramBuilderShapeEnd => 'Кінець';
  @override
  String get diagramBuilderShapeFork => 'Розгалуження або злиття';
  @override
  String get diagramBuilderNoStates => 'Станів ще немає. Додайте нижче.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Стрілок ще немає. З’єднайте два стани за допомогою Стрілки.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Видалити цей стан?';
  @override
  String diagramBuilderGroupStates(int count) => 'Стани в групі: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Груп ще немає. Група — це стан, який містить інші.';
  @override
  String diagramBuilderNoteOn(String name) => 'Нотатка до: $name';
  @override
  String get diagramBuilderClose => 'Закрити';
  @override
  String get diagramBuilderInsert => 'Вставити';
  @override
  String get diagramBuilderDiscardTitle => 'Скасувати цю діаграму?';
  @override
  String get diagramBuilderDiscardBody =>
      'Те, що ви тут створили, ще не в нотатці.';
  @override
  String get diagramBuilderDiscard => 'Скасувати';
  @override
  String get diagramBuilderKeepEditing => 'Продовжити редагування';
  @override
  String get diagramBuilderPreviewCaption =>
      'Намалював Niman, так, як це буде в нотатці';
  @override
  String get diagramBuilderMermaidText => 'Текст Mermaid';
  @override
  String get diagramBuilderFit => 'Вмістити у вікно';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Блок-схема. Кроки: $steps. Стрілки: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Діаграма послідовності. Учасники: $participants. Повідомлення та '
      'нотатки: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Кругова діаграма. Сектори: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Додайте крок, щоб побачити блок-схему.';
  @override
  String get diagramBuilderEmptySequence =>
      'Додайте учасника, щоб побачити діаграму.';
  @override
  String get diagramBuilderEmptyPie =>
      'Додайте сектор зі значенням більше нуля, щоб побачити діаграму.';
  @override
  String get diagramBuilderCannotDraw => 'Це поки що не можна намалювати.';
  @override
  String get diagramBuilderMore => 'Більше дій';
  @override
  String get diagramBuilderDragHandle => 'Перетягніть, щоб змінити порядок';
  @override
  String get diagramBuilderLabel => 'Мітка';
  @override
  String get diagramBuilderText => 'Текст';
  @override
  String get diagramBuilderFrom => 'Звідки';
  @override
  String get diagramBuilderTo => 'Куди';
  @override
  String get diagramBuilderTitle => 'Заголовок';
  @override
  String get diagramBuilderShowValues => 'Показати значення';
  @override
  String get diagramBuilderSlices => 'Сектори';
  @override
  String diagramBuilderTotal(String total) => 'Усього $total';
  @override
  String get diagramBuilderAddSlice => 'Сектор';
  @override
  String get diagramBuilderValue => 'Значення';
  @override
  String get diagramBuilderValueDown => 'Зменшити значення';
  @override
  String get diagramBuilderValueUp => 'Збільшити значення';
  @override
  String get diagramBuilderValueInvalid => 'Введіть число більше нуля';
  @override
  String get diagramBuilderDirection => 'Напрямок';
  @override
  String get diagramBuilderDirectionDown => 'Вниз';
  @override
  String get diagramBuilderDirectionRight => 'Праворуч';
  @override
  String get diagramBuilderDirectionUp => 'Вгору';
  @override
  String get diagramBuilderDirectionLeft => 'Ліворуч';
  @override
  String diagramBuilderStepsTab(int count) => 'Кроки $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Стрілки $count';
  @override
  String get diagramBuilderAddStep => 'Крок';
  @override
  String get diagramBuilderAddChoice => 'Вибір';
  @override
  String get diagramBuilderAddArrow => 'Стрілка';
  @override
  String get diagramBuilderShape => 'Форма';
  @override
  String get diagramBuilderShapeBox => 'Прямокутник';
  @override
  String get diagramBuilderShapeRounded => 'Закруглений прямокутник';
  @override
  String get diagramBuilderShapePill => 'Капсула';
  @override
  String get diagramBuilderShapeChoice => 'Вибір';
  @override
  String get diagramBuilderShapeCircle => 'Коло';
  @override
  String get diagramBuilderNoSteps => 'Кроків ще немає. Додайте один нижче.';
  @override
  String get diagramBuilderNoArrows =>
      "Стрілок ще немає. З'єднайте два кроки за допомогою Стрілки.";
  @override
  String get diagramBuilderDeleteStepTitle => 'Видалити цей крок?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Разом із ним видаляються й стрілки, що до нього дотикаються: $arrows.';
  @override
  String get diagramBuilderEdit => 'Редагувати';
  @override
  String get diagramBuilderNewArrow => 'Нова стрілка';
  @override
  String get diagramBuilderEditArrow => 'Редагувати стрілку';
  @override
  String get diagramBuilderSwap => 'Поміняти Звідки і Куди';
  @override
  String get diagramBuilderLine => 'Лінія';
  @override
  String get diagramBuilderLineSolid => 'Суцільна';
  @override
  String get diagramBuilderLineDotted => 'Пунктирна';
  @override
  String get diagramBuilderLineThick => 'Товста';
  @override
  String get diagramBuilderLineHidden => 'Прихована';
  @override
  String get diagramBuilderEnds => 'Кінці';
  @override
  String get diagramBuilderEndsArrow => 'Стрілка';
  @override
  String get diagramBuilderEndsBoth => 'В обидва боки';
  @override
  String get diagramBuilderEndsNone => 'Немає';
  @override
  String get diagramBuilderEndsCircle => 'Коло';
  @override
  String get diagramBuilderEndsCross => 'Хрестик';
  @override
  String get diagramBuilderArrowAdd => 'Додати стрілку';
  @override
  String get diagramBuilderArrowSave => 'Зберегти';
  @override
  String get diagramBuilderAddAfter => 'Додати крок після цього';
  @override
  String get diagramBuilderAddBeside => 'Додати крок поруч із цим';

  @override
  String get diagramBuilderDrawingTab => 'Малюнок';

  @override
  String get diagramBuilderListTab => 'Список';

  @override
  String get diagramBuilderDragToConnect => 'Перетягніть, щоб з’єднати';

  @override
  String get diagramBuilderAddParticipantAfter => 'Додати учасника після цього';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Подвійне коло';
  @override
  String get diagramBuilderShapeSubroutine => 'Підпроцес';
  @override
  String get diagramBuilderShapeDatabase => 'База даних';
  @override
  String get diagramBuilderShapeHexagon => 'Шестикутник';
  @override
  String get diagramBuilderShapeFlag => 'Прапорець';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Паралелограм з нахилом праворуч';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Паралелограм з нахилом ліворуч';
  @override
  String get diagramBuilderShapeTrapezoid => 'Трапеція';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Перевернута трапеція';
  @override
  String get diagramBuilderColour => 'Колір';
  @override
  String get diagramBuilderColourNone => 'Немає';
  @override
  String get diagramBuilderColourGrey => 'Сірий';
  @override
  String get diagramBuilderColourRed => 'Червоний';
  @override
  String get diagramBuilderColourOrange => 'Помаранчевий';
  @override
  String get diagramBuilderColourYellow => 'Жовтий';
  @override
  String get diagramBuilderColourGreen => 'Зелений';
  @override
  String get diagramBuilderColourTeal => 'Бірюзовий';
  @override
  String get diagramBuilderColourBlue => 'Синій';
  @override
  String get diagramBuilderColourPurple => 'Фіолетовий';
  @override
  String get diagramBuilderColourOther => 'Інший…';
  @override
  String get diagramBuilderColourCustom => 'Власний';
  @override
  String diagramBuilderColourClass(String name) => 'Клас: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Групи $count';
  @override
  String get diagramBuilderGroup => 'Група';
  @override
  String get diagramBuilderGroupNone => 'Без групи';
  @override
  String get diagramBuilderGroupNew => 'Нова група';
  @override
  String diagramBuilderGroupSteps(int count) => 'Кроки в групі: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Груп ще немає. Група — це рамка із заголовком навколо кількох кроків.';
  @override
  String get diagramBuilderDirectionAsChart => 'Як у блок-схеми';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Вилучити цю групу?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Її вміст залишиться. Разом із групою вилучаються й стрілки, що до неї '
      'дотикаються: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Видалити деякі стрілки?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Стрілка не може торкатися порожньої групи або з’єднувати групу з тим, '
      'що всередині неї. Стрілок до видалення: $arrows.';
  @override
  String get diagramBuilderKept => 'Збережено як написано';
  @override
  String diagramBuilderKeptAfter(String name) => 'Після: $name';
  @override
  String get diagramBuilderKeptAtStart => 'На початку';
  @override
  String get diagramBuilderBlock => 'Блок';
  @override
  String get diagramBuilderBlockAlt => 'Альтернативи';
  @override
  String get diagramBuilderBlockOpt => "Необов'язково";
  @override
  String get diagramBuilderBlockLoop => 'Цикл';
  @override
  String get diagramBuilderBlockPar => 'Паралельно';
  @override
  String get diagramBuilderBlockCritical => 'Критично';
  @override
  String get diagramBuilderBlockBreak => 'Переривання';
  @override
  String get diagramBuilderBlockRect => 'Кольорове тло';
  @override
  String get diagramBuilderBlockSection => 'Розділ';
  @override
  String get diagramBuilderBlockAddSection => 'Додати розділ';
  @override
  String diagramBuilderBlockEnd(String block) => 'Кінець блоку: $block';
  @override
  String get diagramBuilderBlockWrap => 'Помістити в блок';
  @override
  String get diagramBuilderActivationStart => 'Стає активним';
  @override
  String get diagramBuilderActivationEnd => 'Більше не активний';
  @override
  String get diagramBuilderActivity => 'Активність';
  @override
  String get diagramBuilderActivityNone => 'Без змін';
  @override
  String get diagramBuilderActivityReceiver => 'Отримувач стає активним';
  @override
  String get diagramBuilderActivitySender => 'Відправник більше не активний';
  @override
  String get diagramBuilderActivityStray =>
      'Тут він не був активним, тому інші застосунки Mermaid відхиляють цю '
      'діаграму.';
  @override
  String get diagramBuilderNumbering => 'Номери повідомлень';
  @override
  String get diagramBuilderNumberingOn => 'Показано звідси';
  @override
  String get diagramBuilderNumberingOff => 'Приховано звідси';
  @override
  String get diagramBuilderNumberingStart => 'Перший номер';
  @override
  String get diagramBuilderNumberingStep => 'Приріст';
  @override
  String get diagramBuilderBox => 'Рамка';
  @override
  String get diagramBuilderBoxNone => 'Без рамки';
  @override
  String get diagramBuilderBoxNew => 'Нова рамка';
  @override
  String get diagramBuilderParticipants => 'Хто бере участь';
  @override
  String get diagramBuilderParticipant => 'Учасник';
  @override
  String get diagramBuilderActor => 'Актор';
  @override
  String get diagramBuilderName => "Ім'я";
  @override
  String get diagramBuilderMoveLeft => 'Перемістити ліворуч';
  @override
  String get diagramBuilderMoveRight => 'Перемістити праворуч';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Вилучити цього учасника?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Разом із ним вилучаються й повідомлення та нотатки, у яких він '
      'згадується: $count.';
  @override
  String get diagramBuilderRemove => 'Вилучити';
  @override
  String get diagramBuilderMessages => 'Повідомлення за порядком';
  @override
  String get diagramBuilderNoMessages => 'Повідомлень ще немає.';
  @override
  String get diagramBuilderAddMessage => 'Повідомлення';
  @override
  String get diagramBuilderAddNote => 'Нотатка';
  @override
  String get diagramBuilderReply => 'Відповідь';
  @override
  String get diagramBuilderMessageKind => 'Стиль стрілки';
  @override
  String get diagramBuilderMsgRequest => 'Запит';
  @override
  String get diagramBuilderMsgLine => 'Лінія';
  @override
  String get diagramBuilderMsgDashedLine => 'Штрихова лінія';
  @override
  String get diagramBuilderMsgCross => 'Хрестик';
  @override
  String get diagramBuilderMsgDashedCross => 'Штриховий хрестик';
  @override
  String get diagramBuilderMsgAsync => 'Асинхронно';
  @override
  String get diagramBuilderMsgDashedAsync => 'Штрихова асинхронно';
  @override
  String get diagramBuilderNotePlacement => 'Де';
  @override
  String get diagramBuilderNoteLeft => 'Ліворуч від';
  @override
  String get diagramBuilderNoteRight => 'Праворуч від';
  @override
  String get diagramBuilderNoteOver => 'Над';
  @override
  String get diagramBuilderNoteAcross => 'Через до';
  @override
  String get diagramBuilderNoteAcrossNone => 'Лише один';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Редагувати блок-схему';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Редагувати діаграму послідовності';
  @override
  String get diagramBuilderEditTitlePie => 'Редагувати кругову діаграму';
  @override
  String get diagramBuilderSave => 'Зберегти';
  @override
  String get diagramEdit => 'Редагувати діаграму';
  @override
  String get diagramEditAsText => 'Редагувати як текст';
  @override
  String get diagramSaveImage => 'Зберегти як зображення';
  @override
  String get diagramRefusedTitle => 'Цю діаграму тут не можна редагувати';
  @override
  String diagramRefusedLine(int line, String reason) => 'Рядок $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'У цій діаграмі забагато рядків, щоб зручно редагувати її тут. '
      'Відредагуйте її як текст.';
  @override
  String get diagramRefusedNested =>
      'Ця діаграма розташована всередині цитати або списку, куди візуальний '
      'редактор не може дістатися. Відредагуйте її як текст.';
  @override
  String get diagramChangedTitle => 'Діаграму змінено';
  @override
  String get diagramChangedBody =>
      'Діаграма в нотатці не та, яку ви відкрили: її змінили за цей час. '
      'Збереження перезапише цю зміну.';
  @override
  String get diagramChangedAddBelow => 'Додати нижче як нову діаграму';
  @override
  String get diagramIssueComment =>
      'Містить коментар (рядок, що починається з %%).';
  @override
  String get diagramIssueDirective => 'Містить директиву %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Містить блок front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Містить рядок стилю, який візуальний редактор не може зіставити з тим, '
      'що він стилізує (class або linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Містить subgraph, який візуальний редактор не може зберегти: з уже '
      'використаною назвою, порожній зі стрілкою до нього або напрямок поза '
      'будь-яким subgraph.';
  @override
  String get diagramIssueBlock =>
      'Містить else, and, option або end, що не відповідає своєму блоку.';
  @override
  String get diagramIssueGroup =>
      'Містить box, який порожній або охоплює не лише учасників поруч.';
  @override
  String get diagramIssueLifeline =>
      'Учасника створюють або знищують по ходу діаграми (create або destroy).';
  @override
  String get diagramIssueMetadata =>
      'Містить текст для доступності, який візуальний редактор не зберігає.';
  @override
  String get diagramIssueEdge =>
      'Стрілку записано в стилі, якого візуальний редактор не пропонує.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Щось визначено двічі, двома різними способами.';
  @override
  String get diagramIssueMessageArrow =>
      'Повідомлення використовує стрілку, якої візуальний редактор не '
      'пропонує.';
  @override
  String get diagramIssueNotePlacement =>
      'Нотатку розміщено біля учасників так, як візуальний редактор не '
      'пропонує.';
  @override
  String get diagramIssueIdentifier => 'Ідентифікатор не можна зберегти як є.';
  @override
  String get diagramIssueValue => 'Сектор має значення, яке не більше нуля.';
  @override
  String get diagramIssueUnknownStatement =>
      'Візуальний редактор не знає цього оператора.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid не може прочитати цей рядок.';
  @override
  String get diagramIssueWrongKind => 'Для цього виду діаграм немає форми.';
  @override
  String get diagramIssueNotEquivalent =>
      'Візуальний редактор не зміг записати цю діаграму назад точно такою, як '
      'її намальовано.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Потрібен курсор у круговій діаграмі, блок-схемі або діаграмі '
      'послідовності';
  @override
  String get commandNeedReadsAloud =>
      'Потрібен пристрій, який уміє читати вголос';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Сторінка $page з $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Сторінки $first–$last з $pages · $percent %';
  @override
  String get comicLookTitle => 'Вигляд коміксів';
  @override
  String get comicMoreTooltip => 'Більше для цього коміксу';
  @override
  String get comicProgressHint =>
      'Торкніться або проведіть, щоб перейти до сторінки';
  @override
  String get comicAppliesTo => 'Застосовується до';
  @override
  String get comicScopeThis => 'Цей комікс';
  @override
  String get comicScopeLibrary => 'Усі комікси цієї бібліотеки';
  @override
  String get comicScopeDevice => 'Усі комікси, відкриті ззовні';
  @override
  String comicScopeThisHint(String name) => '$name: цей вибір діє лише тут.';
  @override
  String get comicScopeLibraryHint =>
      'Вихідна точка кожного коміксу цієї бібліотеки.';
  @override
  String get comicScopeDeviceHint =>
      'Вихідна точка кожного коміксу, відкритого поза бібліотекою, на цьому '
      'пристрої.';
  @override
  String get comicModeTitle => 'Читання';
  @override
  String get comicModePages => 'По одній сторінці';
  @override
  String get comicModeStream => 'Безперервна стрічка';
  @override
  String get comicWidthTitle => 'Ширина сторінок';
  @override
  String get comicWidthAutomatic => 'Автоматична';
  @override
  String get comicWidthCustom => 'Власна';
  @override
  String get comicWidthWindow => 'Усе вікно';
  @override
  String get comicWidthHint => 'На вужчому екрані сторінки заповнюють його.';
  @override
  String get comicAxisTitle => 'Сторінки гортаються';
  @override
  String get comicAxisHorizontal => 'Горизонтально';
  @override
  String get comicAxisVertical => 'Вертикально';
  @override
  String get comicDirectionTitle => 'Напрямок';
  @override
  String get comicDirectionLtr => 'Зліва направо';
  @override
  String get comicDirectionRtl => 'Справа наліво';
  @override
  String get comicSpreadsTitle => 'Розвороти';
  @override
  String get comicSpreadsNever => 'Ніколи';
  @override
  String get comicSpreadsWide => 'На широкому екрані';
  @override
  String get comicSpreadsAlways => 'Завжди';
  @override
  String get comicCoverAloneTitle => 'Обкладинка окремо';
  @override
  String get comicCoverAloneHint =>
      'Зсуває пари на одну сторінку, якщо розвороти не збігаються.';
  @override
  String get comicRecognisedManga => 'Розпізнано як мангу за ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Розпізнано як вебтун';
  @override
  String get comicRecognisedStrips => 'Його сторінки — довгі смуги';
  @override
  String get comicUseLibraryLook => 'Використовувати вигляд бібліотеки';
  @override
  String get comicUseDeviceLook =>
      'Використовувати вигляд коміксів, відкритих ззовні';
  @override
  String get comicLookSubtitle => 'Сторінки або стрічка, напрямок, тема';
  @override
  String comicPageLabel(int page) => 'Сторінка $page';
  @override
  String get comicCopyAreaLink => 'Копіювати посилання на цю ділянку';
  @override
  String get annotationPictureHint =>
      'Зображення потрапляє в нотатку, збережене в папці '
      'вкладень, з посиланням назад сюди.';
  @override
  String get annotationPictureFailed =>
      'Для цієї анотації не вдалося створити зображення.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Каталоги';
  @override
  String get shelfYourLibrary => 'ваша бібліотека';
  @override
  String get featureOffCatalogs => 'Вимкнено: тільки власні книги бібліотеки';
  @override
  String get shelfAddCatalog => 'Додати каталог';
  @override
  String get shelfNoCatalogs =>
      'Каталогів ще немає. Додайте один, щоб переглядати його книги.';
  @override
  String get catalogEdit => 'Редагувати';
  @override
  String get catalogEditTitle => 'Редагування каталогу';
  @override
  String get catalogRemove => 'Видалити';
  @override
  String catalogRemoveTitle(String name) => 'Видалити «$name»?';
  @override
  String get catalogRemoveBody =>
      'Каталог буде вилучено з бібліотеки на всіх пристроях, а його пароль — '
      'з цього. Уже завантажені книги залишаться.';
  @override
  String get catalogAddressLabel => 'Адреса каталогу';
  @override
  String get catalogName => 'Назва';
  @override
  String get catalogPasswordNote =>
      'Пароль залишається на цьому пристрої, у захищеному сховищі системи. '
      'Назва, адреса й користувач каталогу подорожують разом з бібліотекою: '
      'інші пристрої запитують лише пароль.';
  @override
  String get catalogTry => 'Спробувати';
  @override
  String get catalogAdd => 'Додати';
  @override
  String get catalogPlainWarning =>
      'Адреса — http://: пароль і книги передаються незашифрованими. У '
      'домашній мережі або через VPN це нормально.';
  @override
  String catalogFound(String title) => 'Каталог OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Каталог OPDS «$title». Вимагає користувача й пароль.';
  @override
  String get catalogNeedsCredentials => 'Каталог вимагає користувача й пароль.';
  @override
  String get catalogCredentialsRefused =>
      'Каталог не прийняв цього користувача й пароль.';
  @override
  String get catalogNotOpds => 'Ця адреса відповідає, але не каталогом OPDS.';
  @override
  String get catalogNotFound => 'За цією адресою нічого немає.';
  @override
  String get catalogUnreachable => "Не вдалося зв'язатися з каталогом.";
  @override
  String get catalogAddressEmpty => 'Введіть адресу каталогу.';
  @override
  String get catalogAddressScheme =>
      'Адреса має починатися з http:// або https://.';
  @override
  String get catalogAddressCredentials =>
      'Не вказуйте користувача й пароль в адресі: для них є окремі поля.';
  @override
  String get catalogAddressInvalid => 'Це не вебадреса.';
  @override
  String catalogPasswordTitle(String name) => 'Пароль для «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'На цьому пристрої ще немає пароля для $user. Він залишиться тут, у '
      'захищеному сховищі системи.';
  @override
  String get catalogEnterPassword => 'Ввести пароль';
  @override
  String get catalogBack => 'Назад';
  @override
  String get catalogSearchHint => 'Шукати в каталозі';
  @override
  String get catalogEmpty => 'Тут нічого немає.';
  @override
  String get catalogMoreFailed => 'Не вдалося завантажити наступну сторінку.';
  @override
  String get catalogStateDrm => 'Захищено DRM: Niman не може його відкрити';
  @override
  String get catalogStateNoFormat => 'Немає формату, який Niman може відкрити';
  @override
  String catalogDownloading(String percent) => 'Завантаження $percent%';
  @override
  String get catalogDownloadingUnknown => 'Завантаження…';
  @override
  String get catalogFormats => 'Формат';
  @override
  String get catalogFormatNoOpen => 'не відкривається в Niman';
  @override
  String catalogFromCatalog(String name) => 'З каталогу $name';
  @override
  String get catalogDownloadIntoLibrary => 'Завантажити до бібліотеки';
  @override
  String get tabShelf => 'Книги';
  @override
  String get shelfInLibrary => 'У бібліотеці';
  @override
  String shelfFromCatalog(String name) => 'з $name';
  @override
  String get shelfFromACatalog => 'з каталогу';
  @override
  String get shelfReading => 'Читаю';
  @override
  String get shelfAll => 'Усі';
  @override
  String get shelfFound => 'Знайдені';
  @override
  String get shelfUnread => 'Непрочитані';
  @override
  String get shelfRead => 'Прочитані';
  @override
  String get shelfComics => 'Комікси';
  @override
  String get shelfKind => 'Формат';
  @override
  String get shelfState => 'Стан читання';
  @override
  String get shelfRating => 'Оцінка';
  @override
  String get shelfRatingAny => 'Будь-яка оцінка';
  @override
  String get shelfRated => 'З оцінкою';
  @override
  String get shelfUnrated => 'Без оцінки';
  @override
  String shelfStarsAtLeast(int stars) => '$stars зірки і більше';
  @override
  String shelfStars(int stars) => '$stars із 5 зірок';

  @override
  String shelfChapters(int count) => '$count розд.';
  @override
  String get shelfWithReview => 'З відгуком';
  @override
  String get shelfWithHighlights => 'З виділеннями';
  @override
  String get shelfOrigin => 'Джерело';
  @override
  String get shelfOriginAny => 'Будь-яке джерело';
  @override
  String get shelfInFolderOnly => 'Лише в теці';
  @override
  String get shelfAuthor => 'Автор';
  @override
  String get shelfAuthorAny => 'Будь-який автор';
  @override
  String get shelfSeries => 'Серія';
  @override
  String get shelfSeriesAny => 'Будь-яка серія';
  @override
  String get shelfFindName => 'Знайти за іменем';
  @override
  String get shelfYourRating => 'Ваша оцінка';
  @override
  String get shelfRatingHint =>
      'Торкніться вибраної зірки ще раз, щоб прибрати оцінку';
  @override
  String get shelfReview => 'Відгук';
  @override
  String get shelfReviewHint => 'Що ви про неї думаєте?';
  @override
  String get shelfReviewWhere =>
      'Зберігається на початку нотатки з анотаціями книги';
  @override
  String shelfReadOn(String date) => 'Прочитано $date';
  @override
  String get shelfMarkRead => 'Позначити прочитаною';
  @override
  String get shelfMarkUnread => 'Позначити непрочитаною';
  @override
  String get shelfReadAgain => 'Читати знову з початку';
  @override
  String get shelfBookDetails => 'Про книгу';
  @override
  String get shelfVerdictFailed => 'Не вдалося записати нотатку книги';
  @override
  String get shelfSaveCopy => 'Зберегти копію…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Не вдалося для $failed з $total книг';
  @override
  String get shelfTrashOff =>
      'Кошик вимкнено: видалену тут книгу не вдалося б повернути';
  @override
  String get shelfOpenPlace => 'Відкрити місце';
  @override
  String get shelfSearch => 'Пошук по книгах';
  @override
  String get shelfSearchHint => 'Назва або автор';
  @override
  String get shelfSort => 'Сортувати за';
  @override
  String get shelfSortLastRead => 'Останнє читання';
  @override
  String get shelfSortUnread => 'Спочатку непрочитані';
  @override
  String get shelfSortTitle => 'Назва';
  @override
  String get shelfSortAdded => 'Дата додавання';
  @override
  String get shelfSortChapters => 'Розділи';
  @override
  String get shelfFilters => 'Фільтри';
  @override
  String get shelfClearFilters => 'Скинути фільтри';
  @override
  String get shelfNoBooks =>
      'Книг ще немає. Тут відображаються EPUB, PDF і комікси з бібліотеки.';
  @override
  String get shelfNoMatch => 'Жодна книга не відповідає цим фільтрам.';
  @override
  String get shelfLoadFailed => 'Не вдалося прочитати книги.';
  @override
  String get catalogStorageFull => 'На пристрої не лишилося місця.';
  @override
  String get catalogStorageFailed => 'У теку бібліотеки не можна записувати.';
  @override
  String get catalogDownloadNotBook => 'Каталог не надіслав книгу.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» не завантажено. $reason';
  @override
  String get booksFolderDefault => 'Книги';
  @override
  String get unknownAuthorFolder => 'Невідомий автор';
  @override
  String get catalogDownloadFolderTitle => 'Тека завантажень';
  @override
  String get catalogDownloadFolderHint =>
      'Книги потрапляють сюди, по одній теці на автора.';
  @override
  String get catalogReadOnline => 'Читати онлайн';
  @override
  String get catalogPageNotPicture => 'Каталог не надіслав зображення.';
  @override
  String get catalogPagesNotListed =>
      'Каталог не надіслав список сторінок цього коміксу.';
  @override
  String get catalogPublicTitle => 'Публічні каталоги';
  @override
  String get catalogPublicAdded => 'Додано';
  @override
  String get catalogPublicGutenberg =>
      'Безкоштовні книжки у суспільному надбанні, багатьма мовами';
  @override
  String get catalogPublicTextos =>
      'Безкоштовна класична література іспанською';
  @override
  String get catalogPublicWolneLektury =>
      'Безкоштовна польська література та шкільна лектура';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Формат';
  @override
  String get convertHow => 'Як';
  @override
  String get convertWhere => 'Куди';
  @override
  String get convertHowBooks => 'Як, для книг';
  @override
  String get convertHowFile => 'Один файл на нотатку';
  @override
  String get convertHowFileDetail => 'Підпапки залишаються як є';
  @override
  String get convertHowBook => 'Одна книга';
  @override
  String get convertHowBookDetail => 'Кожна нотатка — розділ';
  @override
  String get convertHowZip => 'Усе в одному zip';
  @override
  String get convertHowZipDetail => 'Один файл для надсилання';
  @override
  String get convertHowOnePdf => 'Один PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Кожна нотатка з нової сторінки, спершу зміст';
  @override
  String get convertReasonPdfTooLarge =>
      'Нотатки завеликі для одного PDF. Зробіть zip.';
  @override
  String get convertPerChapterBooks => 'Папка для кожної книги';
  @override
  String get convertWhereOutsideFiles => 'У нову папку в обраному місці';
  @override
  String get convertWhereOutsideMixed =>
      'Лише файли нотаток; книги й сторінки стають нотатками в бібліотеці';
  @override
  String convertWhereLibraryAt(String folder) =>
      'У $folder · торкніться, щоб змінити';
  @override
  String get convertWhereBeside => 'Поруч з оригіналами';
  @override
  String get convertWhereBesideDetail => 'Кожен результат біля свого файлу';
  @override
  String convertLeftOut(String names) =>
      'Нічого перетворювати, пропущено: $names';
  @override
  String convertKindNotes(int n) => 'Нотатки: $n';
  @override
  String convertKindBooks(int n) => 'Книги: $n';
  @override
  String convertKindPages(int n) => 'Вебсторінки: $n';
  @override
  String get convertOriginalsStay => 'Оригінали залишаються на своїх місцях.';
  @override
  String get convertCounting => 'Підрахунок нотаток…';
  @override
  String get convertNoNotes => 'Тут немає нотатки для перетворення.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Не вдалося прочитати файл.';
  @override
  String get convertReasonPrint => 'Не вдалося надрукувати сторінку.';
  @override
  String get convertReasonOther => 'З цим файлом щось пішло не так.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Зупинити';
  @override
  String get convertStopping => 'Зупинення…';
  @override
  String get convertPaused => 'Призупинено, поки застосунок у фоновому режимі';
  @override
  String get convertPreparing => 'Підготовка…';
  @override
  String get convertBusy => 'Інше перетворення вже виконується.';
  @override
  String get convertReportDone => 'Перетворення завершено';
  @override
  String get convertReportProblems => 'Деякі файли не вдалося перетворити';
  @override
  String get convertReportStopped => 'Перетворення зупинено';
  @override
  String get convertReportNone => 'Нічого не перетворено';
  @override
  String convertReportConverted(int n) => 'Перетворено: $n';
  @override
  String convertReportIn(String place) => 'У $place';
  @override
  String convertReportFailed(int n) => 'Не перетворено: $n';
  @override
  String convertReportNotReached(int n) => 'Не оброблено: $n';
  @override
  String get convertReportDiskFull =>
      'Диск заповнений, тому решту не перетворено.';
  @override
  String get convertReportNoEngine =>
      'Засіб друку PDF зник, тому решту не перетворено.';
  @override
  String get convertClose => 'Закрити';
  @override
  String get convertNeedsLibrary =>
      'Відкрийте бібліотеку, щоб перетворювати файли.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Перетворення не вдалося: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Перетворити…';
  @override
  String get convertLibraryCommand => 'Перетворити бібліотеку…';
  @override
  String get convertBookCommand => 'Перетворити книгу…';
  @override
  String get convertPageCommand => 'Перетворити вебсторінку…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Вкладення';
  @override
  String get attachmentsManage => 'Керувати вкладеннями';
  @override
  String get attachmentsManageSubtitle =>
      'Усі файли бібліотеки з розміром і нотатками, які їх використовують';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count файл, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count файли, $size'
      : '$count файлів, $size';
  @override
  String get attachmentsNone => 'Вкладень ще немає';
  @override
  String get attachmentsImages => 'Зображення';
  @override
  String get attachmentsAudio => 'Аудіо';
  @override
  String get attachmentsDocuments => 'Документи';
  @override
  String get attachmentsOther => 'Інше';
  @override
  String get attachmentsUnused => 'Невикористані';
  @override
  String get attachmentsDuplicates => 'Дублікати';
  @override
  String attachmentUsedIn(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? 'Використовується в $notes нотатці'
      : 'Використовується в $notes нотатках';
  @override
  String attachmentNotes(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? '$notes нотатка'
      : notes % 10 >= 2 &&
            notes % 10 <= 4 &&
            (notes % 100 < 12 || notes % 100 > 14)
      ? '$notes нотатки'
      : '$notes нотаток';
  @override
  String get attachmentNotUsed => 'Не використовується';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count невикористаний файл, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count невикористані файли, $size'
      : '$count невикористаних файлів, $size';
  @override
  String get attachmentsUnusedNone => 'Усі файли використовуються';
  @override
  String get attachmentsUnusedWait =>
      'Бібліотека ще читається. Невикористані файли з’являться, коли читання '
      'завершиться.';
  @override
  String get attachmentsUnusedBooks =>
      'Книги, PDF і комікси тут ніколи не показуються.';
  @override
  String get attachmentNoUse => 'Використання не знайдено';
  @override
  String get attachmentsCheckFirst => 'Спершу перевірте';
  @override
  String get attachmentsCheckFirstHint =>
      'Жодне посилання не веде сюди, але назва є в тексті нотатки.';
  @override
  String attachmentNamedIn(String note) => 'Згадується в нотатці $note';
  @override
  String get attachmentNamedInTrash => 'Згадується в нотатці в кошику';
  @override
  String attachmentsTrashed(int count) => 'Переміщено в кошик: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Видалити назавжди $count файл ($size)?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Видалити назавжди $count файли ($size)?'
      : 'Видалити назавжди $count файлів ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Кошик у цій бібліотеці вимкнено, тому повернути їх не вийде. Старі '
      'версії нотаток не перевіряються: у них ці файли ще можуть згадуватися.';
  @override
  String attachmentsKept(int count) => 'Залишено, бо використовується: $count';
  @override
  String get attachmentsNotSaved =>
      'Не вдалося зберегти відкриту нотатку, тому нічого не переміщено.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 1 && groups % 100 != 11
      ? '$groups група, можна звільнити $size'
      : groups % 10 >= 2 &&
            groups % 10 <= 4 &&
            (groups % 100 < 12 || groups % 100 > 14)
      ? '$groups групи, можна звільнити $size'
      : '$groups груп, можна звільнити $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Файли однакового розміру читаються й порівнюються.';
  @override
  String get attachmentsDuplicatesFind => 'Знайти дублікати';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Читання файлів: $done із $total';
  @override
  String get attachmentsDuplicatesNone => 'Жоден файл не повторюється';
  @override
  String attachmentIdentical(int count, String size) =>
      'Однакові файли: $count, кожен $size';
  @override
  String get attachmentKeepOne => 'Залишити один';
  @override
  String get attachmentsKeepOneHint =>
      'Нотатки, які використовують інші копії, посилатимуться на залишений '
      'файл, а копії потраплять у кошик.';
  @override
  String get attachmentsStayTitle => 'Деякі копії залишаються';
  @override
  String get attachmentUsedElsewhere => 'Використовується поза нотатками';
  @override
  String get attachmentNameUnsure => 'Цю назву неможливо шукати';
  @override
  String get attachmentsUnusedUnread =>
      'Не всі файли вдалося прочитати, тому не можна визначити, які з них не '
      'використовуються. Нічого не переміщено.';
  @override
  String attachmentFrees(String size) => 'Звільнить $size';
  @override
  String get attachmentStayLink => 'Не вдалося змінити посилання на файл';
  @override
  String get attachmentStayNamed => 'Назва ще є в тексті';
  @override
  String get attachmentStayChanged => 'Це вже інший файл';
  @override
  String get attachmentStayFile => 'Не вдалося перемістити файл';
  @override
  String attachmentsUndoLeft(int count) => 'Не вдалося повернути: $count';
  @override
  String attachmentsUnread(int count) => 'Не вдалося прочитати: $count';

  @override
  String get renameRulesTitle => 'Перейменувати за правилами';

  @override
  String get renameRulesHint => 'Правила застосовуються згори вниз.';

  @override
  String get renameRulesRecipe => 'Рецепт';

  @override
  String get renameRulesRecipeDateFirst => 'Спочатку дата';

  @override
  String get renameRulesRecipeNumbered => 'Пронумеровано за порядком';

  @override
  String get renameRulesRecipeAuthorFirst => 'Спочатку автор';

  @override
  String get renameRulesRecipeNone => 'Без правил';

  @override
  String get renameRulesRecipeSave => 'Зберегти як рецепт';

  @override
  String get renameRulesRecipeDelete => 'Видалити рецепт';

  @override
  String get renameRulesRuleClean => 'Очистити';

  @override
  String get renameRulesRuleDate => 'Дата';

  @override
  String get renameRulesRuleCase => 'Великі літери';

  @override
  String get renameRulesRuleNumber => 'Нумерація';

  @override
  String get renameRulesCleanUnderscores => 'Підкреслення на пробіли';

  @override
  String get renameRulesCleanSpaces => 'Зайві пробіли';

  @override
  String get renameRulesCleanCopies => '«(1)» у копіях';

  @override
  String get renameRulesCleanAccents => 'Діакритичні знаки';

  @override
  String get renameRulesDateFormat => 'Записати так';

  @override
  String get renameRulesDateNone => 'Прибрати';

  @override
  String get renameRulesPlace => 'Де';

  @override
  String get renameRulesPlaceStart => 'На початку';

  @override
  String get renameRulesPlaceEnd => 'У кінці';

  @override
  String get renameRulesPlaceStay => 'Де вона є';

  @override
  String get renameRulesCaseSentence => 'Перша літера велика';

  @override
  String get renameRulesCaseTitle => 'Кожне Слово З Великої';

  @override
  String get renameRulesCaseLower => 'усе малими';

  @override
  String get renameRulesCaseUpper => 'УСЕ ВЕЛИКИМИ';

  @override
  String get renameRulesFindBroken => 'Вираз неповний: правило чекає.';

  @override
  String get renameRulesTooSlow =>
      'Вираз виконується надто довго: змініть його.';

  @override
  String get renameRulesNumberFrom => 'Почати з';

  @override
  String get renameRulesNumberDigits => 'Цифри';

  @override
  String get renameRulesTwins => 'Якщо два файли мали б однакову назву';

  @override
  String get renameRulesTwinsNumber => 'Додати 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Залишити стару назву';

  @override
  String get renameRulesTwinNumbered => 'Назва зайнята: з номером';

  @override
  String get renameRulesTwinLeft => 'Назва зайнята: без змін';

  @override
  String renameRulesLinksFollow(int count) =>
      'Посилання, які оновляться: $count';

  @override
  String get renameRulesNothing => 'Жодна назва не змінюється';

  @override
  String renameRulesDone(int count) => 'Перейменовано: $count';

  @override
  String get renameRulesUndoAll => 'Скасувати все';

  @override
  String get renameRulesUndone => 'Назви знову такі, як були.';

  @override
  String get renameRulesRules => 'Правила';

  @override
  String get renameRulesExample => 'За прикладом';

  @override
  String get renameRulesExampleHint =>
      'Напишіть одну назву так, як хочете: Niman знайде правила, які її '
      'дають.';

  @override
  String get renameRulesExampleAnother => 'Ще один приклад';

  @override
  String get renameRulesExampleFound => 'Знайдені правила';

  @override
  String get renameRulesExampleNone =>
      'Жодне правило не дає цієї назви: вона лише для цього файлу.';

  @override
  String get renameRulesExampleEdit => 'Змінити правила';

  @override
  String get renameRulesEmpty =>
      'Немає правил: виберіть рецепт або додайте правило.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Сервер Niman';
  @override
  String get srvPreview =>
      'Сервер Niman новий: він працює, але ще випробовується. Ваші файли, як '
      'завжди, залишаються на кожному пристрої; майте їхню резервну копію.';
  @override
  String get srvAddress => 'Адреса або посилання';
  @override
  String get srvAddressAbout =>
      'Адреса вашого власного сервера або посилання, яке вам дали: запрошення '
      'чи посилання, створене на іншому вашому пристрої.';
  @override
  String get srvContinue => 'Далі';
  @override
  String get srvSetupAbout =>
      'Цей сервер новий. Під час запуску він показав код налаштування: хто '
      'його введе, стане власником сервера.';
  @override
  String get srvSetupCode => 'Код налаштування';
  @override
  String get srvYourName => 'Ваше ім’я, яким його бачать інші';
  @override
  String get srvRecoverAbout =>
      'Цей сервер уже використовується. Щоб увійти з цього пристрою, створіть '
      'посилання на іншому своєму пристрої (Синхронізація, «Ваші пристрої», '
      '«Додати пристрій») або введіть тут код відновлення.';
  @override
  String srvInvited(String from, String title) =>
      '$from ділиться з вами: «$title»';
  @override
  String get srvJoinMerges =>
      'Те, що є в цій бібліотеці, і те, що є на сервері, стає одним цілим. '
      'Нічого не видаляється: де файл відрізняється, обираєте ви.';
  @override
  String get srvChooseLibrary => 'Яка бібліотека';
  @override
  String get srvNewLibrary => 'Ця бібліотека, нова на сервері';
  @override
  String srvCopiedLibrary(String path) =>
      'Копія бібліотеки, якою вона була: $path';
  @override
  String get srvRecoveryTitle => 'Код відновлення';
  @override
  String get srvRecoveryBody =>
      'Ваші нотатки зашифровані, і сервер не може їх відкрити. Якщо ви '
      'втратите всі пристрої, цей код — єдиний шлях назад. Запишіть його на '
      'папері; хто його має, може прочитати все.';
  @override
  String get srvRecoveryKept => 'Код записано';
  @override
  String get srvRecoveryAbout =>
      'Єдиний шлях назад, якщо ви втратите всі пристрої';
  @override
  String get srvRecoveryMissing =>
      'Ще не записано: без нього разом із пристроями втратите й те, що на '
      'сервері';
  @override
  String get srvLinkQr => 'Посилання як QR-код';
  @override
  String get srvRoleOwner => 'Власник';
  @override
  String get srvRoleOwnerAbout => 'Читає, пише й вирішує, хто ще бере участь';
  @override
  String get srvRoleEditor => 'Може писати';
  @override
  String get srvRoleEditorAbout => 'Читає та змінює все';
  @override
  String get srvRoleReader => 'Може читати';
  @override
  String get srvRoleReaderAbout => 'Читає й не може нічого змінити';
  @override
  String get srvPeople => 'Люди';
  @override
  String srvYou(String name) => '$name (ви)';
  @override
  String get srvThroughLibrary => 'з бібліотеки';
  @override
  String get srvInvite => 'Запросити когось';
  @override
  String get srvInviteAbout => 'Посилання для однієї людини, діє три дні';
  @override
  String get srvInviteRole => 'Що їй дозволено?';
  @override
  String srvInviteTitle(String title) => 'Запрошення до «$title»';
  @override
  String get srvInviteBody =>
      'Надішліть це посилання одній людині: воно діє один раз, упродовж трьох '
      'днів. Його вставляють у Niman, розділ Синхронізація, Сервер Niman.';
  @override
  String get srvChangeRole => 'Змінити дозволи';
  @override
  String srvRemovePersonTitle(String name) => 'Вилучити $name?';
  @override
  String get srvRemovePersonBody =>
      'Відтепер ця людина не отримує нічого нового. Те, що вже є на її '
      'пристроях, там і залишається.';
  @override
  String get srvLeave => 'Покинути цю бібліотеку';
  @override
  String get srvLeaveAbout =>
      'Вона більше не синхронізується з цим пристроєм. Ваші файли тут '
      'залишаються.';
  @override
  String get srvDevices => 'Ваші пристрої';
  @override
  String get srvDevicesAbout => 'Додайте ще один або вилучіть втрачений';
  @override
  String get srvThisDevice => 'Цей пристрій';
  @override
  String get srvUnnamedDevice => 'Пристрій без назви';
  @override
  String srvSeen(String when) => 'Востаннє тут: $when';
  @override
  String get srvAddDevice => 'Додати пристрій';
  @override
  String get srvAddDeviceAbout =>
      'Посилання для іншого вашого пристрою, діє пів години';
  @override
  String get srvAddDeviceBody =>
      'Відкрийте Niman на іншому пристрої, розділ Синхронізація, Сервер '
      'Niman, і вставте це посилання або наведіть на нього камеру. Воно дає '
      'доступ до всього, що ви маєте на сервері: нікому його не надсилайте.';
  @override
  String get srvRemoveDevice => 'Вилучити цей пристрій';
  @override
  String get srvRemoveDeviceBody =>
      'Він більше не зможе синхронізуватися, а ваші ключі буде змінено. Ви '
      'отримаєте новий код відновлення: старий перестане діяти.';
  @override
  String get srvConnected => 'З’єднано';
  @override
  String get srvNotConnected => 'Немає з’єднання';
  @override
  String get srvSharedFolder => 'Спільна папка';
  @override
  String get srvSharedNote => 'Спільна нотатка';
  @override
  String get srvShareAction => 'Поділитися…';
  @override
  String get srvShare => 'Поділитися';
  @override
  String srvShareTitle(String name) => 'Поділитися «$name»?';
  @override
  String get srvShareFolderBody =>
      'Вона залишається на своєму місці у вашій бібліотеці, з усім, що в ній '
      'є. Потім ви запрошуєте людей, кожного — читати або писати.';
  @override
  String get srvShareNoteBody =>
      'Вона залишається на своєму місці у вашій бібліотеці, а зображення з '
      'неї йдуть разом із нею. Потім ви запрошуєте людей, кожного — читати '
      'або писати.';
  @override
  String get srvUnshare => 'Припинити спільний доступ';
  @override
  String get srvUnshareAbout =>
      'Усі інші втрачають доступ; те, що вже є на їхніх пристроях, там і '
      'залишається. У вашій бібліотеці нічого не змінюється.';
  @override
  String get srvPage => 'Сторінка сервера';
  @override
  String get srvPageAbout =>
      'Стан, статистика й налаштування сервера у браузері';
  @override
  String get srvLiveTitle => 'Писати разом наживо';
  @override
  String get srvLiveAbout =>
      'Коли нотатку відкрито у двох місцях, кожен бачить літери й курсор '
      'іншого';
  @override
  String srvLiveWith(String names) => 'Зараз тут: $names';
  @override
  String get srvReadOnly => 'Цю нотатку можна читати, але не змінювати';
  @override
  String get srvPlainTitle => 'Читабельна копія на сервері';
  @override
  String get srvPlainAbout =>
      'Сервер також записує файли в папку, щоб їх можна було відкривати й '
      'копіювати. Хто керує сервером, може їх читати.';
  @override
  String get srvPlainOff =>
      'Папку буде видалено із сервера, а бібліотека отримає новий ключ.';
  @override
  String get srvVersions => 'На сервері';
  @override
  String get srvVersionsAbout => 'Версії з усіх пристроїв';
  @override
  String get srvDeleted => 'Видалене на сервері';
  @override
  String get srvDeletedAbout =>
      'Файли, видалені з будь-якого пристрою, які можна повернути';
  @override
  String srvRestored(String path) => 'Відновлено: $path';
  @override
  String get srvEraseBody =>
      'Файл і всі його версії буде видалено із сервера, і ніхто не зможе їх '
      'повернути.';
  @override
  String get srvNothing => 'Тут нічого немає';
  @override
  String get srvErrorOffline => 'Сервер не відповідає.';
  @override
  String get srvErrorNoAccount =>
      'Сервер не знає цього пристрою або вже не знає.';
  @override
  String get srvErrorLinkGone =>
      'Це посилання вже використано, або воно застаре. Попросіть інше.';
  @override
  String get srvErrorWrongCode => 'Цей код недійсний або вже недійсний.';
  @override
  String get srvErrorWrongRecovery => 'Це не код відновлення цього сервера.';
  @override
  String get srvErrorAlreadySetUp => 'Цей сервер уже має власника.';
  @override
  String get srvErrorAlreadyIn => 'Ви вже всередині.';
  @override
  String get srvErrorLastOwner =>
      'Має бути принаймні один власник. Спершу зробіть власником когось '
      'іншого.';
  @override
  String get srvErrorCreating =>
      'На цьому сервері додавати бібліотеки може лише його власник. Попросіть '
      'запрошення.';
  @override
  String get srvErrorFull => 'Бібліотека більше не має місця на сервері.';
  @override
  String get srvErrorSharedAlready =>
      'Щось у ній уже спільне. Спершу припиніть ділитися ним.';
  @override
  String get srvErrorRights => 'Тут вам цього не дозволено.';
  @override
  String get srvErrorVersion =>
      'Версії застосунку й сервера надто далекі. Оновіть старішу.';
  @override
  String get srvErrorNotAServer => 'За цією адресою немає сервера Niman.';
  @override
  String srvErrorOther(String why) => 'Не вдалося: $why';
  @override
  String get sealTitle => 'Шифрування на цьому пристрої';
  @override
  String get sealAbout =>
      'Файли цієї бібліотеки зашифровано на цьому пристрої, і відкриває їх '
      'лише Niman, за паролем.';
  @override
  String get sealAboutOthers =>
      'Інші програми більше не можуть їх тут відкрити, а назви файлів і папок '
      'усе ще можна прочитати. Інші ваші пристрої та сервер не змінюються.';
  @override
  String get sealAboutForget =>
      'Без пароля ніхто більше не відкриє ці файли. Запишіть його.';
  @override
  String get sealAboutLess =>
      'Віджети нічого не показують із цієї бібліотеки, а нагадування не '
      'кажуть, про що вони.';
  @override
  String get sealAgain => 'Пароль ще раз';
  @override
  String get sealDiffer => 'Паролі не однакові.';
  @override
  String get sealShort => 'Використайте щонайменше 8 символів.';
  @override
  String get sealWrong => 'Це не той пароль.';
  @override
  String get sealKeep => 'Відкривати без запиту на цьому пристрої';
  @override
  String get sealKeepAbout =>
      'Ключ зберігає система. Хто може користуватися цим пристроєм, може '
      'відкрити бібліотеку.';
  @override
  String get sealStart => 'Зашифрувати бібліотеку';
  @override
  String get sealWorking => 'Шифрування файлів';
  @override
  String get sealOpening => 'Зняття шифрування';
  @override
  String get sealWait =>
      'Не закривайте Niman. Якщо роботу буде перервано, нічого не втратиться: '
      'вона продовжиться під час наступного відкриття бібліотеки.';
  @override
  String sealProgress(String done, String all) => '$done з $all файлів';
  @override
  String get sealDone => 'Бібліотеку зашифровано.';
  @override
  String get sealUndone => 'Бібліотеку більше не зашифровано.';
  @override
  String sealLeft(String files) =>
      'Ці файли не вдалося змінити, вони такі, як були: $files';
  @override
  String sealAsk(String name) => '«$name» зашифровано';
  @override
  String get sealOthers => 'Інші бібліотеки';
  @override
  String get sealLock => 'Заблокувати зараз';
  @override
  String get sealLockAbout =>
      'Закриває бібліотеку й наступного разу запитує пароль';
  @override
  String get sealChange => 'Змінити пароль';
  @override
  String get sealNew => 'Новий пароль';
  @override
  String get sealChanged => 'Пароль змінено.';
  @override
  String get sealStop => 'Зняти шифрування';
  @override
  String get sealStopAbout =>
      'Хто може користуватися цим пристроєм, знову зможе читати файли.';
  @override
  String get sealReminder => 'Нагадування';
  @override
  String get sealReminderAbout => 'Відкрийте Niman, щоб прочитати його.';
  @override
  String get sealCopied =>
      'Це читабельна копія: зміни в ній не повертаються до бібліотеки.';
  @override
  String srvOutside(String files) =>
      'Її нотатки показують файли, яких у ній немає: $files. Ті, з ким ви нею '
      'ділитеся, їх не побачать.';
  @override
  String get srvBringIn => 'Перемістити їх до неї й поділитися';
  @override
  String get srvShareWithout => 'Поділитися без них';
  @override
  String srvMoveIn(String folder) =>
      '«$folder» — спільна: усі в ній побачать те, що ви туди перемістите.';
  @override
  String srvMoveOut(String folder) =>
      '«$folder» — спільна: те, що ви з неї заберете, зникне в тих, з ким ви '
      'нею ділитеся.';
  // End of the sync server.
}
