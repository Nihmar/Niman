// The Polish strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class PolishStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'styczeń',
    'luty',
    'marzec',
    'kwiecień',
    'maj',
    'czerwiec',
    'lipiec',
    'sierpień',
    'wrzesień',
    'październik',
    'listopad',
    'grudzień',
  ];
  @override
  List<String> get monthNamesShort => const [
    'sty',
    'lut',
    'mar',
    'kwi',
    'maj',
    'cze',
    'lip',
    'sie',
    'wrz',
    'paź',
    'lis',
    'gru',
  ];
  @override
  List<String> get weekdayNames => const [
    'poniedziałek',
    'wtorek',
    'środa',
    'czwartek',
    'piątek',
    'sobota',
    'niedziela',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'pon',
    'wt',
    'śr',
    'czw',
    'pt',
    'sob',
    'niedz',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Kosz';
  @override
  String get trashOpenTitle => 'Otwórz kosz';
  @override
  String get trashUseTitle => 'Używaj kosza';
  @override
  String get trashSubtitle => 'Gdy wyłączone, usuwanie jest nieodwracalne';
  @override
  String get trashAutoEmptyTitle => 'Automatyczne opróżnianie kosza';
  @override
  String get trashAutoEmptySubtitle =>
      'Starsze usunięcia znikają na zawsze przy otwarciu biblioteki';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nigdy'
      : days == 1
      ? '1 dzień'
      : '$days dni';
  @override
  String get debugLogsTitle => 'Logi debugowania';
  @override
  String get debugLogsSubtitle =>
      'Zapisuje zdarzenia aplikacji w buforze pamięci';
  @override
  String get lineNumbersTitle => 'Numery linii';
  @override
  String get lineNumbersSubtitle =>
      'Pokaż kolumnę numerów linii w edytorze notatek';
  @override
  String get readableLineLengthTitle => 'Czytelna długość wiersza';
  @override
  String get readableLineLengthSubtitle =>
      'Trzymaj tekst notatki w wyśrodkowanej kolumnie zamiast na całej '
      'szerokości okna';
  @override
  String get noteColumnWidthTitle => 'Szerokość kolumny';
  @override
  String get noteColumnWidthSubtitle =>
      'Jak szeroka jest kolumna notatki; 100% to domyślna';
  @override
  String get keyboardOnOpenTitle => 'Klawiatura po otwarciu';
  @override
  String get keyboardOnOpenSubtitle =>
      'Pokazuje klawiaturę zaraz po otwarciu notatki. Gdy wyłączone, przy '
      'pierwszym dotknięciu.';
  @override
  String get editorKindSource => 'Źródło Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Tekst ze swoimi znakami, takimi jak # i **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Tekst sformatowany, edytowany w miejscu';
  @override
  String get editorKindLastOn =>
      'Co najmniej jeden edytor musi pozostać włączony';
  @override
  String get settingsFolderToCreate => 'do utworzenia';
  @override
  String get settingsFolderOnUse =>
      'Brakujący folder powstaje, gdy jest potrzebny po raz pierwszy.';
  @override
  String get settingsFolderIsFile => 'Istnieje plik o tej nazwie';
  @override
  String get settingsFolderUnreadable => 'Nie można odczytać';
  @override
  String get settingsSearchHint => 'Szukaj w ustawieniach';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 znalezione ustawienie' : '$count znalezionych ustawień';
  @override
  String get settingsSearchNothing =>
      'Żadne ustawienie tak się nie nazywa. Spróbuj krótszego słowa albo '
      'otwórz:';
  @override
  String get settingsSearchFeaturesHint => 'Wszystko, co można włączyć';
  @override
  String get settingsWordsThemes =>
      'ciemny, jasny, ciemny motyw, tryb nocny, noc, kolory';
  @override
  String get settingsWordsTextSize =>
      'duży tekst, mały tekst, powiększenie, zoom, większe litery';
  @override
  String get settingsWordsSpelling =>
      'pisownia, ortografia, literówki, błędy, czerwone podkreślenie';
  @override
  String get settingsWordsSync =>
      'kopia zapasowa, chmura, hasło, konto, inne urządzenia';
  @override
  String get settingsWordsShortcuts =>
      'klawisze, kombinacje klawiszy, klawiatura';
  @override
  String get settingsWordsFolders =>
      'ścieżka, lokalizacja, gdzie zapisywać pliki';
  @override
  String get settingsWordsClock => 'zegar, czas';
  @override
  String get settingsWordsTray => 'minimalizuj, tło, ikona, przycisk zamykania';
  @override
  String get settingsWordsFeatures =>
      'gotowy zestaw, włącz, wyłącz, ukryj, uprość';
  @override
  String get settingsWordsAbout =>
      'o programie, wersja, informacje, pomoc, zgłoś problem';
  @override
  String get settingsWordsProperties => 'metadane, nagłówek, pola';
  @override
  String get settingsWordsOcr => 'skanowanie, zdjęcie, tekst z obrazów';
  @override
  String get settingsWordsTranscription =>
      'głos, dyktowanie, mowa na tekst, nagranie';
  @override
  String get settingsWordsTrash =>
      'odzyskaj, przywróć, usunięte notatki, stare wersje';
  @override
  String get settingsWordsReminders => 'powiadomienia, alerty, alarm';
  @override
  String get settingsWordsNavigation =>
      'dolny pasek, karty, menu, strona startowa';
  @override
  String get settingsWordsStudy =>
      'fiszki, powtórki, powtarzanie w odstępach, talie';
  @override
  String get settingsWordsIndex =>
      'napraw, brakujące notatki, wyszukiwanie nic nie znajduje';
  @override
  String get settingsWordsDictionaries =>
      'znaczenie, definicja, sprawdź słowo, słownictwo';
  @override
  String get settingsToggleOn => 'Włączone';
  @override
  String get settingsToggleOff => 'Wyłączone';
  @override
  String settingTurnOnFirst(String setting) => 'Najpierw włącz „$setting”';
  @override
  String get switchToWysiwygTooltip => 'Przełącz na edytor WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Przełącz na źródło Markdown';
  @override
  String get switchToSourceLabel => 'Źródło';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Wygląd i czytanie';
  @override
  String get settingsSectionEditor => 'Edytor';
  @override
  String get settingsEditorLook => 'Wygląd edytora';
  @override
  String get settingsEditorTidy => 'Porządkowanie Markdownu';
  @override
  String get settingsSectionReminders => 'Przypomnienia';
  @override
  String get keyboardShortcutsTitle => 'Skróty klawiszowe';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteka $name';
  @override
  String get settingsGroupLibraryHint => 'dotyczy tylko tej biblioteki';
  @override
  String get settingsGroupAppHint => 'dotyczy wszystkich bibliotek';
  @override
  String get settingsAreaGeneral => 'Ogólne';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Język, obszar powiadomień, aktualizacje' : 'Język, aktualizacje';
  @override
  String get settingsAreaHelp => 'Pomoc i info';
  @override
  String get settingsHelpHint =>
      'Polecenia, ściągawka Markdown, dziennik zmian, diagnostyka';
  @override
  String get settingsAppearanceHint => 'Tekst, książki, komiksy';
  @override
  String get settingsSectionDiagnostics => 'Diagnostyka';
  @override
  String get settingsAreaJournal => 'Dziennik i kalendarz';
  @override
  String get settingsJournalHint => 'Wpisy, wydarzenia, przypomnienia';
  @override
  String get settingsAreaIndex => 'Indeks i wyszukiwanie';
  @override
  String get settingsIndexHint => 'Pliki PDF i książki, naprawa indeksu';
  @override
  String get settingsSectionSearchMisses =>
      'Jeśli wyszukiwanie nie znajduje notatki';
  @override
  String get reindexSubtitle =>
      'Ponownie odczytuje notatki z dysku. Najpierw spróbuj tego.';
  @override
  String get rebuildIndexSubtitle =>
      'Zaczyna od zera. Notatki pozostają nietknięte.';
  @override
  String get settingsAreaTransfer => 'Import, konwersja, eksport';
  @override
  String get settingsSectionImport => 'Import';
  @override
  String get settingsSectionConvert => 'Konwersja';
  @override
  String get settingsSectionCalendars => 'Kalendarze';
  @override
  String get settingsScopeDevice => 'tylko na tym urządzeniu';
  @override
  String get settingsScopeLibrary =>
      'dla tej biblioteki, na wszystkich urządzeniach';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Foldery i ścieżki';
  @override
  String get settingsAreaTrashHistory => 'Kosz i historia';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Wymaga podłączonej fizycznej klawiatury';
  @override
  String get settingsSectionUpdates => 'Aktualizacje';
  @override
  String get autoUpdateTitle => 'Automatyczne aktualizacje';
  @override
  String get autoUpdateSubtitle =>
      'Sprawdza GitHub Releases przy uruchomieniu i co 6 godzin';
  @override
  String get checkForUpdatesTitle => 'Sprawdź aktualizacje';
  @override
  String updateAvailableMessage(Object version) =>
      'Dostępny jest Niman $version';
  @override
  String get updateUpToDate => 'Niman jest aktualny';
  @override
  String get updateNoneFound => 'Nie znaleziono jeszcze nowej wersji';
  @override
  String get updateCheckFailed => 'Nie udało się sprawdzić aktualizacji';
  @override
  String get updateInstallerStarted => 'Uruchomiono instalator';
  @override
  String updateDownloading(Object percent) => 'Pobieranie… $percent%';
  @override
  String get updateLater => 'Później';
  @override
  String get updateInstallPermissionTitle =>
      'Zezwól na instalację aktualizacji';
  @override
  String get updateInstallPermissionBody =>
      'Android pyta raz, zanim Niman będzie mógł instalować swoje '
      'aktualizacje. Włącz „Zezwalaj z tego źródła” dla Niman i wróć: '
      'instalacja będzie kontynuowana.';
  @override
  String get updateOpenSettings => 'Otwórz ustawienia';
  @override
  String get updateInstallerFailed => 'Nie udało się otworzyć instalatora';
  @override
  String get updateInstallPermissionMissing =>
      'Aktualizacji nie można zainstalować, dopóki Niman nie ma '
      'zezwolenia na instalowanie aplikacji. Pobrany plik został '
      'zachowany: „Pobierz” zainstaluje go bez ponownego pobierania.';
  @override
  String get updateReleasePage => 'Strona wydania';
  @override
  String get updateTestingBuild =>
      'Wersje testowe nie aktualizują się same: następną zainstaluj ręcznie.';
  @override
  String get updateFromAppStore => 'App Store dba o aktualizacje Nimana.';
  @override
  String get updateFromReleasePage =>
      'Na komputerze Niman nie aktualizuje się sam: pobierz nową wersję '
      'z GitHuba i zainstaluj ją tak jak tę.';
  @override
  String get settingsSpellCheckTitle => 'Sprawdzanie pisowni';
  @override
  String get settingsSpellCheckSubtitle =>
      'Podkreśla błędy ortograficzne podczas pisania.';
  @override
  String get spellCheckDictionaryTitle => 'Słownik';
  @override
  String get spellCheckDictionarySystem => 'Domyślny systemu';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Wybór słowników';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Wybierz wszystkie języki, w których zapisana jest biblioteka. '
      'Słowo przechodzi, gdy choćby jeden z wybranych słowników je zna; '
      'bez wyboru decyduje język systemu.';
  @override
  String get spellCheckNoDictionaries =>
      'Nie znaleziono słowników w tym systemie.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Sprawdzanie pisowni';
  @override
  String get spellCheckTitle => 'Pisownia';
  @override
  String get spellCheckEmpty => 'Brak błędów ortograficznych.';
  @override
  String get spellLanguageLabel => 'Język notatki';
  @override
  String get spellLanguageAuto => 'Języki biblioteki';
  @override
  String get spellLanguageMissing =>
      'Brak słownika dla tego języka: notatka nie jest sprawdzana.';
  @override
  String get spellCheckUnavailable =>
      'hunspell nie jest zainstalowany w tym systemie.';
  @override
  String get spellCheckNoSuggestions => 'Brak sugestii';
  @override
  String spellCheckCount(int count) => '$count do sprawdzenia';
  @override
  String spellCheckLine(int line) => 'linia $line';
  @override
  String get addWordToDictionary => 'Dodaj do słownika';
  @override
  String get spellCheckIgnore => 'Ignoruj';

  @override
  String indentWidthValue(int spaces) => '$spaces spacje';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Tryb jasności';
  @override
  String get themeBrightnessSubtitle =>
      'Jasny, ciemny lub ustawienie urządzenia';
  @override
  String get themeBrightnessSystem => 'System';
  @override
  String get themeBrightnessDay => 'Jasny';
  @override
  String get themeBrightnessNight => 'Ciemny';
  @override
  String get themeTitle => 'Motyw';
  @override
  String get themePaletteSystem => 'System';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Motywy';
  @override
  String get themesInUse => 'W użyciu';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nowy motyw';
  @override
  String get themeNewName => 'Nazwa';
  @override
  String get themeNewStartFrom => 'Zacznij od';
  @override
  String get themeNewRandom => 'Losowe kolory';
  @override
  String get themeNameTaken => 'Motyw o tej nazwie już istnieje';
  @override
  String themeDeleteBody(String name) =>
      'Usunąć „$name”? Jego kolory przepadną na zawsze.';
  @override
  String get themeDuplicate => 'Duplikuj';
  @override
  String get themeMenuTooltip => 'Działania motywu';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Edytuj';
  @override
  String get themeEditorTitle => 'Edytuj motyw';
  @override
  String get themeEditorChrome => 'Interfejs';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Listy zadań (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalendarz';
  @override
  String get calendarNewEvent => 'Nowe wydarzenie';
  @override
  String get calendarAdd => 'Dodaj';
  @override
  String get calendarEndOptional => 'Koniec (opcjonalnie)';
  @override
  String get calendarRemindMe => 'Przypomnij';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min przed';
  @override
  String get calendarLinePreview => 'Linia, jak zostanie zapisana';
  @override
  String get calendarAddEvent => 'Dodaj wydarzenie';
  @override
  String get calendarOpenInFile => 'Otwórz w calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Przypomnienie o $time';
  @override
  String get calendarEndsNever => 'Nigdy się nie kończy';
  @override
  String calendarEndsOn(String date) => 'Kończy się $date';
  @override
  String get calendarSkipAction => 'Pomiń';
  @override
  String get calendarScopeEditTitle => 'Edytuj wydarzenie cykliczne';
  @override
  String get calendarScopeDeleteTitle => 'Usuń wydarzenie cykliczne';
  @override
  String get calendarScopeThis => 'To wydarzenie';
  @override
  String get calendarScopeFollowing => 'To i następne wydarzenia';
  @override
  String get calendarScopeAll => 'Wszystkie wydarzenia';
  @override
  String get calendarEventDay => 'Dzień';
  @override
  String get journalCalendarTitle => 'Kalendarz';
  @override
  String get journalCalendarNewTabTitle => 'Otwieraj wpisy w nowej karcie';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Wpis otwarty z kalendarza dostaje własną kartę, zamiast zajmować '
      'miejsce otwartej notatki. Na telefonie wszystkie notatki i tak '
      'pozostają otwarte.';
  @override
  String get journalEventTimesTitle => 'Godziny wydarzeń';
  @override
  String get journalEventTimesSubtitle =>
      'Tak jak zapisano w pliku lub jako zegar w Twojej strefie';
  @override
  String get journalEventTimesWritten => 'Tak jak zapisano';
  @override
  String get journalEventTimesClock => 'Zegar';
  @override
  String get themeEditorRolesHint =>
      'Każdy kolor nazywa się tak jak w wyeksportowanym pliku';
  @override
  String get themeEditorDiscardTitle => 'Odrzuć zmiany';
  @override
  String get themeEditorDiscardBody => 'Zmienione kolory nie zostaną zapisane';
  @override
  String get themeEditorDiscard => 'Odrzuć';
  @override
  String get themeEditorBadColor => 'Użyj #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Eksportuj';
  @override
  String themeExportDone(String where) => 'Motyw wyeksportowany do $where';
  @override
  String themeFileFailed(String error) =>
      'Nie udało się przenieść motywu: $error';
  @override
  String get themeImport => 'Importuj';
  @override
  String get themeImportInvalid => 'Ten plik nie jest motywem Niman';
  @override
  String themeImportVersion(int version) =>
      'Ten motyw pochodzi z nowszego Nimana (wersja $version)';
  @override
  String themeImportBadRole(String role) =>
      'Plik nie podaje koloru dla „$role”';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Rozmiar tekstu interfejsu';
  @override
  String get uiTextScaleSubtitle =>
      'Drzewo, karty i okna dialogowe; nad ustawieniem systemu';
  @override
  String get noteTextScaleTitle => 'Rozmiar tekstu notatki';
  @override
  String get noteTextScaleSubtitle =>
      'Edytor i podgląd, zawsze zsynchronizowane';
  @override
  String get sourceFontTitle => 'Czcionka edytora źródła';
  @override
  String get sourceFontSubtitle =>
      'Czcionka, którą złożono panel źródła; podgląd zachowuje własną czcionkę '
      'notatki';
  @override
  String get sourceFontMonospace => 'Stała szerokość';
  @override
  String get sourceFontSansSerif => 'Bez szeryfów';
  @override
  String get sourceFontSerif => 'Z szeryfami';
  @override
  String get epubLookTitle => 'Wygląd książek';
  @override
  String get epubLookSubtitle =>
      'Motyw, czcionka i rozmiar tekstu książek EPUB, osobno od notatek';
  @override
  String get epubSameAsApp => 'Jak w aplikacji';
  @override
  String get epubFontTitle => 'Czcionka';
  @override
  String get epubFontSerif => 'Szeryfowa';
  @override
  String get epubFontSans => 'Bezszeryfowa';
  @override
  String get epubFontMono => 'Stałej szerokości';
  @override
  String get epubTextSizeTitle => 'Rozmiar tekstu';
  @override
  String get epubScopeThis => 'Ta książka';
  @override
  String get epubScopeAll => 'Wszystkie książki';
  @override
  String get epubScopeThisHint => 'Zmiany tutaj dotyczą tylko tej książki';
  @override
  String get epubScopeAllHint => 'Dla książek bez własnych ustawień';
  @override
  String get epubUseSharedLook => 'Użyj wartości wszystkich książek';
  @override
  String get epubThemeForAll => 'Ta karta dotyczy wszystkich książek';
  @override
  String get epubTwoPagesTitle => 'Dwie strony na szerokim ekranie';
  @override
  String get epubHyphenateTitle => 'Dzielenie wyrazów';
  @override
  String get epubHyphenateMissing => 'Niedostępne dla języka tej książki';
  @override
  String get epubIndentTitle => 'Wcięcie pierwszego wiersza';
  @override
  String get epubWeightTitle => 'Grubość tekstu';
  @override
  String get epubWeightOnlyLiterata => 'Tylko z Literata';
  @override
  String get epubTabText => 'Tekst';
  @override
  String get epubTabParagraphs => 'Akapity';
  @override
  String get epubTabPage => 'Strona';
  @override
  String get epubLetterSpacingTitle => 'Odstęp między literami';
  @override
  String get epubWordSpacingTitle => 'Odstęp między słowami';
  @override
  String get epubLineSpacingTitle => 'Interlinia';
  @override
  String get epubParagraphSpacingTitle => 'Odstęp między akapitami';
  @override
  String get epubMarginTitle => 'Marginesy';
  @override
  String get epubColumnAsNotes => 'Jak notatki';
  @override
  String get epubJustifyTitle => 'Tekst wyjustowany';
  @override
  String get epubSpacingNone => 'Brak';
  @override
  String get epubResetTab => 'Przywróć tę kartę';
  @override
  String get epubColumnFull => 'Tekst już wypełnia ekran';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% książki · rozdział $chapter z $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Rozdział ≈ $chapter · Książka ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours godz. $minutes min';
  @override
  String get epubProgressShowBook => 'Pokaż postęp w książce';
  @override
  String get epubProgressShowTime => 'Pokaż pozostały czas';
  @override
  String get epubProgressShowChapter => 'Pokaż postęp w rozdziale';
  @override
  String get epubMoreTooltip => 'Więcej dla tej książki';

  @override
  String get epubEditAction => 'Edytuj tekst';

  @override
  String get epubEditFromHere => 'Edytuj od tego miejsca';

  @override
  String get epubEditPreviousChapter => 'Poprzedni rozdział';

  @override
  String get epubEditNextChapter => 'Następny rozdział';

  @override
  String get epubEditChecking => 'Sprawdzanie, czy tę książkę można edytować…';

  @override
  String get epubEditNeedsLibrary =>
      'Dodaj książkę do biblioteki, aby ją edytować.';

  @override
  String get epubEditProtected =>
      'Ta książka jest chroniona (DRM): nie można jej edytować.';

  @override
  String get epubEditSigned =>
      'Ta książka jest podpisana przez wydawcę: zmiana zniszczyłaby podpis.';

  @override
  String get epubEditUnsupportedZip =>
      'Plik tej książki jest zbudowany w sposób, który nie pozwala go '
      'bezpiecznie przepisać.';

  @override
  String get epubEditNotABook => 'Ten plik nie jest książką EPUB.';

  @override
  String get epubEditUnreadable =>
      'Nie udało się odczytać tej książki, aby ją sprawdzić.';

  @override
  String epubEditLocked(String reason) => 'Tylko do odczytu: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Tego rozdziału nie można edytować: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Brak zmian'
      : count == 1
      ? '$count akapit zmieniony'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count akapity zmienione'
      : '$count akapitów zmienionych';

  @override
  String get epubEditDraftKept => 'Wersja robocza zachowana na tym urządzeniu';

  @override
  String epubEditStrip(int count) => count == 1
      ? 'Do zapisania: $count akapit'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Do zapisania: $count akapity'
      : 'Do zapisania: $count akapitów';

  @override
  String get epubEditStripMerged =>
      'Książka zmieniła się po wprowadzeniu tych zmian. Zastosowano je '
      'ponownie tam, gdzie tekst jest taki sam.';

  @override
  String get epubEditContinue => 'Kontynuuj edycję';

  @override
  String get epubEditDiscard => 'Odrzuć';

  @override
  String get epubEditDiscardTitle => 'Odrzucić zmiany?';

  @override
  String get epubEditDiscardBody =>
      'Niezapisane zmiany w tej książce zostaną utracone. Nie można tego '
      'cofnąć.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? 'Nie udało się umieścić w zmienionej książce $count twojego akapitu'
      : 'Nie udało się umieścić w zmienionej książce $count twoich akapitów';

  @override
  String get epubEditShow => 'Pokaż';

  @override
  String get epubEditUnplacedTitle => 'Akapity, których nie udało się umieścić';

  @override
  String get epubEditUnplacedBody =>
      'Książka zmieniła się po ich napisaniu. Są tu przechowywane, dopóki nie '
      'umieścisz ich we właściwym miejscu lub ich nie odrzucisz.';

  @override
  String get epubEditCopy => 'Kopiuj';

  @override
  String get epubEditDismiss => 'Odrzuć';

  @override
  String get epubEditBookChanged =>
      'Książka zmieniła się na dysku od czasu otwarcia. Jest czytana ponownie.';

  @override
  String get epubEditLoadFailed =>
      'Nie udało się otworzyć tego rozdziału do edycji.';

  @override
  String epubEditEditorLabel(String chapter) => 'Edycja: $chapter';

  @override
  String get epubEditLineBreak => 'Złamanie wiersza w akapicie';

  @override
  String get epubEditNewParagraph => 'Nowy akapit';

  @override
  String get epubEditLeaveTitle => 'Wyjść z niezapisanymi zmianami?';

  @override
  String get epubEditLeaveBody =>
      'Twoje zmiany nie są jeszcze zapisane w książce. Zachowaj je jako wersję '
      'roboczą na tym urządzeniu, aby kontynuować później, albo je odrzuć: '
      'tego nie można cofnąć.';

  @override
  String get epubEditLeaveKeep => 'Zachowaj wersję roboczą i wyjdź';

  @override
  String get epubEditPreviousChange => 'Poprzednia zmiana';

  @override
  String get epubEditNextChange => 'Następna zmiana';

  @override
  String get epubEditNoChangeToShow =>
      'W tekście nie ma nic do pokazania: pozostałe zmiany to usunięte '
      'akapity.';

  @override
  String get epubEditReadTooltip =>
      'Wróć do czytania. Twoje zmiany zostaną jako wersja robocza na tym '
      'urządzeniu.';

  @override
  String get epubEditSaveTooltip =>
      'Przejrzyj zmiany, a potem zapisz je w książce';

  @override
  String get epubEditCancelTooltip =>
      'Zamknij edytor. Jeśli są zmiany, wybierasz, co się z nimi stanie.';

  @override
  String get epubReplaceTitle => 'Zamień w książce';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Wyniki: $hits · rozdziały: $chapters';

  @override
  String epubReplaceChosen(int count) => 'wybrane: $count';

  @override
  String get epubReplaceChooseAll => 'Wybierz wszystkie wyniki';

  @override
  String get epubReplaceScope =>
      'Przeszukiwane są nagłówki, akapity, elementy list, cytaty i przypisy; '
      'tabele i kod nie.';

  @override
  String epubReplaceButton(int count) => 'Zamień wybrane ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before” zmieni się w „$after”';

  @override
  String epubReplaceDone(int count) => 'Zamieniono: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nie zamieniono: $count';

  @override
  String get epubReplaceWhyLocked => 'w tekście, którego nie można edytować';

  @override
  String get epubReplaceWhyChanged => 'tekst zmienił się w międzyczasie';

  @override
  String get epubReplaceWhyEmpties => 'z akapitu nic by nie zostało';

  @override
  String get epubReplaceWhyLink => 'link zostałby bez tekstu';

  @override
  String get epubReplaceWhyUnwritable => 'tych słów nie można tam zapisać';

  @override
  String get epubReplaceWhyUnopened => 'nie udało się otworzyć rozdziału';

  @override
  String get epubLockBytes =>
      'jego tekstu nie można zapisać z powrotem bajt po bajcie';

  @override
  String get epubLockNotXml => 'rozdział nie jest poprawnie zbudowany';

  @override
  String get epubLockNoBody => 'rozdział nie ma treści';

  @override
  String get epubLockNotTraced =>
      'nie udało się znaleźć jego miejsca w książce';

  @override
  String get epubLockSeveralElements => 'składa się z kilku elementów książki';

  @override
  String get epubLockMergedCells => 'tabela ze scalonymi komórkami';

  @override
  String get epubLockNestedTable => 'tabela w tabeli';

  @override
  String get epubLockUnevenRows =>
      'tabela, której wiersze mają różną liczbę komórek';

  @override
  String get epubLockSvg => 'rysunek wektorowy';

  @override
  String get epubLockFormula => 'wzór';

  @override
  String get epubLockForeign =>
      'zawiera element, którego tekst nie może zachować';

  @override
  String get epubLockMissingPicture => 'obraz, którego nie ma w książce';

  @override
  String get epubLockCode => 'kod';

  @override
  String get epubLockTerm => 'pojęcie z listy definicji';

  @override
  String get epubLockCallout => 'ramka z wyróżnieniem lub diagram';

  @override
  String get epubLockTextAfterList => 'słowa po zagnieżdżonej liście';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'blok HTML';

  @override
  String get epubLockLinkDefinition => 'definicja linku';

  @override
  String get epubLockColumns => 'kolumny';

  @override
  String get epubLockAppBlock => 'blok, którego książka nie może zawierać';

  @override
  String get epubLockContents => 'spis treści książki';

  @override
  String epubFailNotStorable(String what) =>
      'Książka nie może zapisać tego: $what.';

  @override
  String get epubFailNoteAdded =>
      'Nie można dodać przypisu: przypisy rozdziału należą do książki.';

  @override
  String get epubFailNoteStillCited =>
      'Tekst przypisu został usunięty, choć rozdział nadal się na niego '
      'powołuje.';

  @override
  String get epubFailDanglingNote =>
      'Istnieje odwołanie do przypisu, który nie istnieje.';

  @override
  String get epubFailTableColumns =>
      'Kolumn tabeli nie można dodawać ani usuwać.';

  @override
  String get epubFailTableAlignment =>
      'Kolumnom tabeli nie można nadać wyrównania.';

  @override
  String get epubFailTaskBox =>
      'Pola wyboru nie można dodać do elementu listy ani z niego zdjąć.';

  @override
  String get epubFailKindChange =>
      'Bloku nie można zmienić w blok tego rodzaju.';

  @override
  String get epubFailNoPlace => 'W rozdziale nie ma miejsca na ten blok.';

  @override
  String get epubFailFormatting =>
      'Formatowania tego akapitu nie można zmienić.';

  @override
  String get epubFailRunsMerge =>
      'Usunięcie tego połączyłoby tekst po obu stronach w jeden akapit.';

  @override
  String get epubFailItemShape =>
      'Element listy lub przypis może zawierać tylko jeden blok.';

  @override
  String get epubFailEmptyChapter => 'W rozdziale nie zostałby żaden tekst.';

  @override
  String get epubFailUnreadable =>
      'Nie udało się bezpiecznie odczytać bloku książki.';

  @override
  String get epubFailMismatch =>
      'Rozdział nie odczytałby się z powrotem tak, jak został napisany.';

  @override
  String get epubFailMalformed => 'Rozdział nie byłby poprawnie zbudowany.';

  @override
  String get epubEditElsewhere => 'Ta książka jest edytowana w innym miejscu.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? 'W „$book” zmieniono $count akapit'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'W „$book” zmieniono $count akapity'
      : 'W „$book” zmieniono $count akapitów';

  @override
  String get epubReviewWorking => 'Odczytywanie twoich zmian…';

  @override
  String get epubReviewKindChanged => 'Zmieniono';

  @override
  String get epubReviewKindReformatted => 'Zmieniono formatowanie';

  @override
  String get epubReviewKindAdded => 'Dodano';

  @override
  String get epubReviewKindRemoved => 'Usunięto';

  @override
  String get epubReviewKindMoved => 'Przeniesiono';

  @override
  String get epubReviewBefore => 'Przed';

  @override
  String get epubReviewAfter => 'Po';

  @override
  String get epubReviewUndo => 'Cofnij tę zmianę';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? 'Aktualizowany jest $count znacznik w twoich notatkach'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Aktualizowane są $count znaczniki w twoich notatkach'
      : 'Aktualizowanych jest $count znaczników w twoich notatkach';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '$count znacznik zostaje w swojej notatce, ale w książce nie ma już '
            'dla niego miejsca'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count znaczniki zostają w swoich notatkach, ale w książce nie ma '
            'już dla nich miejsca'
      : '$count znaczników zostaje w swoich notatkach, ale w książce nie ma '
            'już dla nich miejsca';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '$count wyróżnienie podąża za tekstem'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count wyróżnienia podążają za tekstem'
      : '$count wyróżnień podąża za tekstem';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '$count adnotacja podąża za tekstem'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count adnotacje podążają za tekstem'
      : '$count adnotacji podąża za tekstem';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '$count zakładka podąża za tekstem'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count zakładki podążają za tekstem'
      : '$count zakładek podąża za tekstem';

  @override
  String epubReviewLinks(int count) => count == 1
      ? 'Aktualizowany jest $count link do tej książki'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Aktualizowane są $count linki do tej książki'
      : 'Aktualizowanych jest $count linków do tej książki';

  @override
  String epubReviewLost(int count) => count == 1
      ? '$count fragment nie ma już miejsca w książce. Jego wyróżnienie '
            'zostaje w notatce.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count fragmenty nie mają już miejsca w książce. Ich wyróżnienia '
            'zostają w notatkach.'
      : '$count fragmentów nie ma już miejsca w książce. Ich wyróżnienia '
            'zostają w notatkach.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '$count cytat zmieniony w notatkach zostaje bez zmian.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count cytaty zmienione w notatkach zostają bez zmian.'
      : '$count cytatów zmienionych w notatkach zostaje bez zmian.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? 'Nie udało się odczytać $count notatki. Próba zostanie ponowiona przy '
            'zapisie.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Nie udało się odczytać $count notatek. Próba zostanie ponowiona przy '
            'zapisie.'
      : 'Nie udało się odczytać $count notatek. Próba zostanie ponowiona przy '
            'zapisie.';

  @override
  String get epubReviewTrash =>
      'Książka w dawnej postaci trafia do kosza, skąd możesz ją przywrócić.';

  @override
  String epubReviewSyncSize(String size) =>
      'Synchronizacja wyśle cały plik ponownie ($size).';

  @override
  String get epubReviewNoTrash =>
      'Kosz jest wyłączony: nie ma drogi powrotu do książki w dawnej postaci.';

  @override
  String get epubReviewNoTrashConfirm => 'Zapisz bez drogi powrotu';

  @override
  String get epubReviewCannot => 'Tego akapitu nie można zapisać';

  @override
  String get epubReviewGoTo => 'Przejdź do akapitu';

  @override
  String get epubReviewSave => 'Zapisz w książce';

  @override
  String get epubReviewDiscardAll => 'Odrzuć wszystko';

  @override
  String get epubReviewKeepWriting => 'Pisz dalej';

  @override
  String get epubCoverMenu => 'Ustaw okładkę…';

  @override
  String get epubCoverTitle => 'Ustaw okładkę';

  @override
  String get epubCoverCurrent => 'Obecna okładka';

  @override
  String get epubCoverNew => 'Nowa okładka';

  @override
  String get epubCoverChoose => 'Wybierz obraz…';

  @override
  String get epubCoverFromLibrary => 'Z biblioteki…';

  @override
  String get epubCoverPaste => 'Wklej obraz';

  @override
  String get epubCoverLink => 'Adres obrazu';

  @override
  String get epubCoverClipboardEmpty => 'W schowku nie ma obrazu.';

  @override
  String get epubCoverNotAPicture =>
      'To nie jest obraz, który Niman potrafi odczytać.';

  @override
  String get epubCoverTooLarge => 'Ten obraz jest za duży.';

  @override
  String get epubRewriteUnsaved =>
      'Ta książka jest edytowana lub ma niezapisane zmiany. Zapisz je lub '
      'odrzuć, a potem spróbuj ponownie.';

  @override
  String get epubRewriteChangedOnDisk =>
      'W międzyczasie książka zmieniła się na dysku i nic nie zapisano. '
      'Spróbuj ponownie.';

  @override
  String get epubCoverSet => 'Okładka ustawiona.';

  @override
  String get epubCoverSetTrash =>
      'Okładka ustawiona. Książka w dawnej postaci jest w koszu.';

  @override
  String get epubDetailsMenu => 'Edytuj szczegóły…';

  @override
  String get epubDetailsTitle => 'Edytuj szczegóły';

  @override
  String get epubDetailsTitleMissing => 'Książka musi mieć tytuł.';

  @override
  String get epubDetailsAddAuthor => 'Dodaj autora';

  @override
  String get epubDetailsSortedAs => 'Sortuj jako';

  @override
  String get epubDetailsNumber => 'Numer';

  @override
  String get epubDetailsNumberWrong => 'Wpisz liczbę, na przykład 3 lub 2.5.';

  @override
  String get epubDetailsYear => 'Rok';

  @override
  String get epubDetailsYearWrong => 'Wpisz rok cyframi, na przykład 1923.';

  @override
  String get epubDetailsPublisher => 'Wydawca';

  @override
  String get epubDetailsLanguageWrong =>
      'Wpisz kod języka, na przykład pl, en lub pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identyfikator: $id';

  @override
  String get epubDetailsSubjects => 'Tematy';

  @override
  String get epubDetailsAddSubject => 'Dodaj temat';

  @override
  String get epubDetailsDescriptionNote =>
      'Ten opis ma formatowanie, które przepadnie, jeśli go zmienisz.';

  @override
  String get epubDetailsSavedTrash =>
      'Zapisano w książce. Książka w dawnej postaci jest w koszu.';

  @override
  String get epubContentsDamaged =>
      'Spis treści tej książki jest w pliku z błędami i nie można go '
      'edytować.';

  @override
  String get epubContentsEdit => 'Edytuj spis treści';

  @override
  String get epubContentsNone => 'Ta książka nie ma spisu treści.';

  @override
  String get epubContentsAddHere => 'Dodaj pozycję tutaj';

  @override
  String get epubContentsFind => 'Znajdź nagłówki w tekście';

  @override
  String get epubContentsNoHeadings =>
      'W tekście nie ma nagłówków, których nie byłoby już w spisie treści.';

  @override
  String get epubContentsNote =>
      'Usunięcie pozycji nie usuwa rozdziału: tekst, wyróżnienia i linki '
      'zostają na swoim miejscu.';

  @override
  String get epubContentsNotShown =>
      'Niewidoczna podczas czytania: nie ma tytułu albo nie ma czego '
      'otworzyć.';

  @override
  String get epubContentsFromText => 'Z tekstu';

  @override
  String get epubContentsDiffers =>
      'Ta książka ma dwa spisy treści, dla nowszych i dla starszych '
      'czytników, i różnią się one od siebie. Po zapisaniu będą takie same.';

  @override
  String get epubContentsOnlyStart =>
      'W tym rozdziale nie da się niczego oznaczyć, więc pozycja otwiera '
      'jego początek.';

  @override
  String get epubContentsEmpty =>
      'Spis treści musi mieć co najmniej jedną pozycję.';

  @override
  String epubContentsLevel(int level) => 'Poziom $level';

  @override
  String get shelfDescriptionMore => 'Pokaż więcej';

  @override
  String get shelfDescriptionLess => 'Pokaż mniej';

  @override
  String get epubReviewUnplacedNote =>
      'Nie umieszczono: zostaje w twojej wersji roboczej';

  @override
  String get epubReviewEmpty => 'Nie ma czego zapisać.';

  @override
  String get epubReviewBroken => 'Nie udało się przejrzeć zmian.';

  @override
  String get epubReviewBrokenChanged =>
      'Książka zmieniła się na dysku. Wróć do edytora: książka zostanie '
      'odczytana ponownie.';

  @override
  String get epubSaving => 'Zapisywanie…';

  @override
  String get epubSaved => 'Zapisano w książce.';

  @override
  String get epubSaveChanged =>
      'Książka zmieniła się na dysku w trakcie pisania. Twoje zmiany '
      'zastosowano do jej nowego tekstu: przejrzyj je i zapisz ponownie.';

  @override
  String get epubSaveUnverified =>
      'Nowa książka nie zgadzała się ze starą, więc nic nie zmieniono.';

  @override
  String get epubSaveRefused =>
      'Tej książki nie można już edytować, więc nic nie zmieniono.';

  @override
  String get epubSaveUnwritable =>
      'Nie udało się zapisać książki: brak miejsca lub uprawnień. Nic nie '
      'zmieniono.';

  @override
  String get epubSaveStale =>
      'Tekst zmienił się podczas sprawdzania zmian. Przejrzyj je i zapisz '
      'ponownie.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Książka jest zapisana, ale nie udało się zaktualizować $count notatki.'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Książka jest zapisana, ale nie udało się zaktualizować $count notatek.'
      : 'Książka jest zapisana, ale nie udało się zaktualizować $count '
            'notatek.';

  @override
  String get epubSaveTryAgain => 'Spróbuj ponownie';

  @override
  String get epubSaveUnexpected =>
      'Nie udało się zapisać książki. Nic nie zmieniono; szczegóły są w '
      'dzienniku.';

  @override
  String get epubShowControlsHint => 'Pokaż elementy sterujące';
  @override
  String get epubStatusClockTitle => 'Godzina na pełnym ekranie';
  @override
  String get epubStatusBatteryTitle => 'Bateria na pełnym ekranie';
  @override
  String get epubStatusSubtitle => 'Podczas czytania książki na pełnym ekranie';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Czytaj na głos';
  @override
  String get readAloudFromHere => 'Czytaj na głos od tego miejsca';
  @override
  String get readAloudStop => 'Zatrzymaj czytanie';
  @override
  String get readAloudPrevious => 'Poprzedni akapit';
  @override
  String get readAloudNext => 'Następny akapit';
  @override
  String get readAloudPause => 'Wstrzymaj';
  @override
  String get readAloudResume => 'Wznów';
  @override
  String readAloudSpeed(String speed) => 'Szybkość $speed';
  @override
  String get readAloudSpeedTitle => 'Szybkość';
  @override
  String get readAloudVoice => 'Głos';
  @override
  String get readAloudVoiceTitle => 'Głos i szybkość';
  @override
  String readAloudVoiceNumber(int n) => 'Głos $n';
  @override
  String get readAloudDefault => 'Głos domyślny';
  @override
  String get readAloudLanguage => 'Język';
  @override
  String get readAloudFromBook => 'z książki';
  @override
  String get readAloudOnDevice => 'na urządzeniu';
  @override
  String get readAloudNeedsNetwork => 'wymaga sieci';
  @override
  String readAloudListen(String voice) => 'Posłuchaj: $voice';
  @override
  String get readAloudSettings => 'Ustawienia zamiany tekstu na mowę';
  @override
  String get readAloudBackToVoice => 'Wróć do głosu';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · akapit $paragraph z $paragraphs';
  @override
  String get readAloudPaused => 'Wstrzymano';
  @override
  String get readAloudDeviceVoice => 'głos urządzenia';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Brak głosu dla języka: $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ta książka jest w języku: $language, ale urządzenie nie ma dla niego '
      'głosu. Możesz go zainstalować w systemowych ustawieniach zamiany tekstu '
      'na mowę lub czytać głosem domyślnym.';
  @override
  String get readAloudUseDefault => 'Użyj głosu domyślnego';
  @override
  String get readAloudInstallVoice => 'Zainstaluj głos';
  @override
  String get readAloudSample => 'Tak czyta ten głos.';
  @override
  String get readAloudChannel => 'Czytanie na głos';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Format linku';
  @override
  String get linkTypeSubtitle => 'Co przycisk linku wstawia do edytora';
  @override
  String get linkTypeWikilink => 'Link wiki';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Aktualizuj linki po zmianie nazwy lub przeniesieniu';
  @override
  String get linkUpdateSubtitle =>
      'Co dzieje się z linkami do notatki lub folderu, którego nazwę '
      'zmieniono lub który przeniesiono';
  @override
  String get linkUpdateAutomatic => 'Automatycznie';
  @override
  String get linkUpdateAsk => 'Pytaj za każdym razem';
  @override
  String get linkUpdateNever => 'Nigdy';
  @override
  String get linkUpdateAskTitle => 'Zaktualizować linki?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notatki z linkami do przeniesionego elementu: $notes. Zaktualizować '
      'ich linki?';
  @override
  String get linkUpdateConfirm => 'Zaktualizuj';
  @override
  String get linkUpdateKeep => 'Zostaw bez zmian';
  @override
  String get newItemLocationTitle => 'Nowe notatki i katalogi trafiają do';
  @override
  String get newItemLocationRoot => 'Korzeń biblioteki';
  @override
  String get newItemLocationOpenNote => 'Katalog otwartej notatki';
  @override
  String get indentWidthTitle => 'Szerokość wcięcia';
  @override
  String get indentWidthSubtitle =>
      'Liczba spacji dodawanych na każdym poziomie wcięcia w edytorze';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Język';
  @override
  String get languageSubtitle => 'Język właściwego tekstu aplikacji';
  @override
  String get languageSystem => 'System';
  @override
  String get weekStartTitle => 'Pierwszy dzień tygodnia';
  @override
  String get weekStartSubtitle =>
      'Od którego dnia kalendarze zaczynają tydzień. Domyślnie systemowy; '
      'dzień wybrany tutaj obowiązuje na każdym urządzeniu biblioteki.';
  @override
  String get weekStartSystem => 'System';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Dodaj element';
  @override
  String get listAddTooltip => 'Dodaj element';
  @override
  String get listEmpty => 'Nie ma jeszcze elementów';
  @override
  String get listDragHandleLabel => 'Zmień kolejność elementu';
  @override
  String get shoppingListName => 'Lista zakupów';
  @override
  String get checklistName => 'Lista kontrolna';
  @override
  String get shoppingQuantityLabel => 'Ilość';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Nie ma jeszcze nagrań';
  @override
  String get audioRecord => 'Nagraj';
  @override
  String get audioStop => 'Zatrzymaj';
  @override
  String get audioPlay => 'Odtwórz';
  @override
  String get audioDelete => 'Usuń nagranie';
  @override
  String get audioImport => 'Importuj plik audio';
  @override
  String get audioRecording => 'Nagrywanie…';
  @override
  String get audioPermissionDenied =>
      'Brak uprawnienia do mikrofonu — jest potrzebne do nagrywania.';
  @override
  String get newAudioNoteTitle => 'Nowa notatka głosowa';
  @override
  String get newAudioNoteDefault => 'Moje nagranie';
  @override
  String get showAudioTooltip => 'Pokaż nagrania';
  @override
  String get audioMessageHint => 'Napisz notatkę…';
  @override
  String get audioSend => 'Wyślij';
  @override
  String get audioRename => 'Zmień nazwę nagrania';
  @override
  String get audioDescriptionHint => 'Opisz to nagranie…';
  @override
  String get audioEditDescription => 'Edytuj opis';
  @override
  String get audioCopyDescription => 'Kopiuj opis';
  @override
  String get audioDescriptionCopied => 'Opis skopiowany';
  @override
  String get audioDeleteNote => 'Usuń notatkę';
  @override
  String get audioEditNote => 'Edytuj notatkę';
  @override
  String get audioPause => 'Wstrzymaj';
  @override
  String get audioSpeed => 'Prędkość odtwarzania';
  @override
  String get audioEditTitle => 'Edytuj tytuł';
  @override
  String get audioTitleHint => 'Tytuł tego nagrania…';
  @override
  String audioUntitled(int n) => 'Nagranie $n';
  @override
  String get audioMoreActions => 'Więcej działań';
  @override
  String get audioDiscardRecording => 'Odrzuć nagranie';
  @override
  String get audioPauseRecording => 'Wstrzymaj nagrywanie';
  @override
  String get audioResumeRecording => 'Wznów nagrywanie';
  @override
  String get audioRecordingPaused => 'Wstrzymano';
  @override
  String get audioSavingRecording => 'Zapisywanie…';

  @override
  String get audioSlideUpToLock => 'Przesuń w górę, aby zablokować';
  @override
  String get audioPlayFailed => 'Nie udało się odtworzyć dźwięku';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Szybka notatka';
  @override
  String get trayOpen => 'Otwórz Niman';
  @override
  String get trayQuit => 'Zakończ';
  @override
  String get closeToTrayTitle => 'Zamknij do zasobnika';
  @override
  String get closeToTraySubtitle =>
      '× okna ukrywa Niman i zostawia go uruchomionym, więc przypomnienia '
      'nadal przychodzą. Wyjście z menu ikony.';
  @override
  String get shortcutNewTodo => 'Nowe zadanie';
  @override
  String get shortcutNewNote => 'Nowa notatka';
  @override
  String get shortcutNewList => 'Nowa lista';
  @override
  String get shortcutNewAudio => 'Nowa notatka głosowa';
  @override
  String get shortcutToggleSidebar => 'Pokaż lub ukryj filtr';
  @override
  String get shortcutCloseTab => 'Zamknij bieżącą notatkę';
  @override
  String get shortcutReopenTab => 'Otwórz ponownie zamkniętą kartę';
  @override
  String get shortcutNextTab => 'Następna otwarta notatka';
  @override
  String get shortcutPreviousTab => 'Poprzednia otwarta notatka';
  @override
  String get shortcutNoteBack => 'Wstecz';
  @override
  String get shortcutNoteForward => 'Dalej';
  @override
  String get shortcutEditorSection => 'W edytorze';
  @override
  String get shortcutFormatSection => 'Formatowanie';
  @override
  String get shortcutCursorSection => 'Kursor i zaznaczenie';
  @override
  String get cursorWordLeft => 'Słowo w lewo';
  @override
  String get cursorWordRight => 'Słowo w prawo';
  @override
  String get cursorRowStart => 'Początek wiersza na ekranie';
  @override
  String get cursorRowEnd => 'Koniec wiersza na ekranie';
  @override
  String get cursorLineStart => 'Początek wiersza';
  @override
  String get cursorLineEnd => 'Koniec wiersza';
  @override
  String get cursorNoteStart => 'Początek notatki';
  @override
  String get cursorNoteEnd => 'Koniec notatki';
  @override
  String get cursorParagraphUp => 'Poprzedni akapit';
  @override
  String get cursorParagraphDown => 'Następny akapit';
  @override
  String get cursorPageUp => 'Strona w górę';
  @override
  String get cursorPageDown => 'Strona w dół';
  @override
  String get cursorDeleteWordBefore => 'Usuń słowo przed kursorem';
  @override
  String get cursorDeleteWordAfter => 'Usuń słowo za kursorem';
  @override
  String get cursorDeleteToLineStart => 'Usuń do początku wiersza';
  @override
  String get cursorDeleteToLineEnd => 'Usuń do końca wiersza';
  @override
  String cursorSelect(String what) => 'Zaznacz: $what';
  @override
  String get shortcutFind => 'Znajdź';
  @override
  String get shortcutReplace => 'Znajdź i zamień';
  @override
  String get shortcutSavingNote =>
      'Zmiany są zapisywane automatycznie, więc nie ma skrótu do '
      'zapisu.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Wczytywanie…';
  @override
  String get noteStatusSaving => 'Zapisywanie…';
  @override
  String get noteStatusUnsaved => 'Niezapisane';
  @override
  String get noteStatusSaved => 'Zapisano';
  @override
  String get noteStatusError => 'Błąd';
  @override
  String get noteStatusSaveFailed => 'Nie zapisano · ponów';
  @override
  String get noteSaveFailedSnack =>
      'Nie udało się zapisać notatki. Niman spróbuje ponownie.';
  @override
  String get noteStatusGone => 'Brak na dysku · zapisz ponownie';
  @override
  String get noteGoneSnack =>
      'Tej notatki nie ma już na dysku. Jej tekst jest zachowany tutaj '
      '– dotknij stanu, aby zapisać ją ponownie.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Nie udało się zapisać notatki „$name”. Jej tekst jest zachowany '
      'w pamięci.';
  @override
  String get noteChangedOnDisk =>
      'Inny program zmienił tę notatkę. Ta wersja jest zachowana w historii.';
  @override
  String get noteNotText =>
      'Ten plik nie jest notatką tekstową, więc Niman nie może go tu pokazać.';
  @override
  String get noteReadAsWindows1252 =>
      'Ten plik nie jest w UTF-8, więc został odczytany jako Windows-1252. '
      'Po zapisaniu zostanie zapisany w UTF-8.';
  @override
  String get noteLoadFailed => 'Nie udało się otworzyć tej notatki.';
  @override
  String get noteLoadMissing => 'Pliku tej notatki nie ma już na dysku.';
  @override
  String get noteLoadDenied => 'Niman nie ma uprawnień do odczytu tej notatki.';
  @override
  String get noteLoadLocked =>
      'Inny program używa tej notatki. Spróbuj ponownie za chwilę.';
  @override
  String wordCount(int count) => count == 1
      ? '1 słowo'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            !(count % 100 >= 12 && count % 100 <= 14)
      ? '$count słowa'
      : '$count słów';
  @override
  String wordGoalTooltip(int count, int goal) => 'Cel słów: $count / $goal';
  @override
  String get outlineTooltip => 'Struktura';
  @override
  String get outlineNoHeadings => 'Brak nagłówków';
  @override
  String get outlineNoTitle => '(bez tytułu)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Pogrubienie';
  @override
  String get toolbarItalic => 'Kursywa';
  @override
  String get toolbarStrikethrough => 'Przekreślenie';

  @override
  String get toolbarHighlight => 'Wyróżnienie';
  @override
  String get toolbarSuperscript => 'Indeks górny';
  @override
  String get toolbarUnderline => 'Podkreślenie';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Blok kodu';
  @override
  String get toolbarImage => 'Wstaw obraz';
  @override
  String get toolbarTable => 'Tabela';

  @override
  String get toolbarColumns => 'Kolumny';

  @override
  String get columnsLeft => 'Lewa kolumna';

  @override
  String get columnsRight => 'Prawa kolumna';
  @override
  String get tableRow => 'Wiersz';
  @override
  String get tableColumn => 'Kolumna';
  @override
  String get tableAddRowAbove => 'Wstaw wiersz powyżej';
  @override
  String get tableAddRowBelow => 'Wstaw wiersz poniżej';
  @override
  String get tableMoveRowUp => 'Przesuń wiersz w górę';
  @override
  String get tableMoveRowDown => 'Przesuń wiersz w dół';
  @override
  String get tableDuplicateRow => 'Duplikuj wiersz';
  @override
  String get tableDeleteRow => 'Usuń wiersz';
  @override
  String get tableAddColumnLeft => 'Wstaw kolumnę po lewej';
  @override
  String get tableAddColumnRight => 'Wstaw kolumnę po prawej';
  @override
  String get tableMoveColumnLeft => 'Przesuń kolumnę w lewo';
  @override
  String get tableMoveColumnRight => 'Przesuń kolumnę w prawo';
  @override
  String get tableAlignLeft => 'Wyrównaj do lewej';
  @override
  String get tableAlignCenter => 'Wyśrodkuj';
  @override
  String get tableAlignRight => 'Wyrównaj do prawej';
  @override
  String get tableDuplicateColumn => 'Duplikuj kolumnę';
  @override
  String get tableDeleteColumn => 'Usuń kolumnę';
  @override
  String get tableSortAscending => 'Sortuj według kolumny (A → Z)';
  @override
  String get tableSortDescending => 'Sortuj według kolumny (Z → A)';
  @override
  String get tableAddRow => 'Dodaj wiersz';
  @override
  String get tableAddColumn => 'Dodaj kolumnę';
  @override
  String get cheatsheetTitle => 'Ściągawka Markdown';
  @override
  String get cheatsheetCopy => 'Kopiuj';
  @override
  String get cheatsheetCopied => 'Skopiowano';
  @override
  String get copyCode => 'Kopiuj kod';
  @override
  String get codeCopied => 'Skopiowano kod';
  @override
  String get cheatsheetInsert => 'Wstaw do notatki';
  @override
  String get cheatHeadings => 'Nagłówki';
  @override
  String get cheatEmphasis => 'Pogrubienie, kursywa, przekreślenie';
  @override
  String get cheatHtmlFormats => 'Podkreślenie, indeks górny, indeks dolny';
  @override
  String get cheatLists => 'Listy';
  @override
  String get cheatChecklists => 'Listy kontrolne';
  @override
  String get cheatQuotes => 'Cytaty';

  @override
  String get cheatCallouts => 'Wyróżnione bloki';
  @override
  String get cheatLinks => 'Linki';
  @override
  String get cheatWikilinks => 'Linki do notatek';
  @override
  String get cheatEmbeds => 'Obrazy i osadzenia';
  @override
  String get cheatTags => 'Tagi';
  @override
  String get cheatInlineCode => 'Kod w zdaniu';
  @override
  String get cheatCodeBlocks => 'Bloki kodu';
  @override
  String get cheatMath => 'Matematyka';
  @override
  String get cheatTables => 'Tabele';

  @override
  String get cheatColumns => 'Kolumny';
  @override
  String get cheatFootnotes => 'Przypisy';
  @override
  String get cheatRule => 'Linia pozioma';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadane EPUB';
  @override
  String get cheatTemplates => 'Symbole zastępcze szablonów';
  @override
  String get menuAddLink => 'Dodaj link';
  @override
  String get menuAddExternalLink => 'Dodaj link zewnętrzny';
  @override
  String get menuOpenLink => 'Otwórz link';
  @override
  String get menuCopyLink => 'Kopiuj link';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Akapit';
  @override
  String get menuInsert => 'Wstaw';
  @override
  String get menuBody => 'Zwykły tekst';
  @override
  String get formatSubscript => 'Indeks dolny';
  @override
  String get formatInlineCode => 'Kod';
  @override
  String get insertFootnote => 'Przypis';
  @override
  String get insertCallout => 'Wyróżniony blok';
  @override
  String get insertRule => 'Linia pozioma';
  @override
  String get insertCodeBlock => 'Blok kodu';
  @override
  String get insertMathBlock => 'Blok matematyczny';
  @override
  String get menuHeadingWord => 'Nagłówek';
  @override
  String get toolbarHeading => 'Nagłówek';
  @override
  String get toolbarList => 'Lista';
  @override
  String get toolbarOrderedList => 'Lista numerowana';
  @override
  String get toolbarChecklist => 'Lista kontrolna';
  @override
  String get toolbarQuote => 'Cytat';
  @override
  String get toolbarIndent => 'Wcinij';
  @override
  String get toolbarOutdent => 'Usuń wcięcie';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Narzędzia';
  @override
  String get formatPanelOpen => 'Panel formatowania';
  @override
  String get toolbarInlineMath => 'Wzór w wierszu';
  @override
  String get toolbarEmbedNote => 'Osadź notatkę';
  @override
  String get formatPanelBack => 'Wróć do klawiatury';
  @override
  String get formatPanelBody => 'Tekst';
  @override
  String get formatPanelImage => 'Obraz';
  @override
  String get formatPanelNoImage =>
      'Poza biblioteką nie ma dokąd skopiować obrazu';
  @override
  String get editorToolsTitle => 'Narzędzia edytora';
  @override
  String get toolCountListTitle => 'Policz listę';
  @override
  String get toolCountListSubtitle =>
      'Sumuje to, co wymieniają wiersze, jako listę z polami wyboru';
  @override
  String get toolCountListNeedsList => 'Ta notatka nie ma listy do policzenia';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Czytaj każdy wiersz jako';
  @override
  String get tallyCutDash => 'Nazwa - wartości';
  @override
  String get tallyCutColon => 'Nazwa: wartości';
  @override
  String get tallyCutCommas => 'Wartości oddzielone przecinkami';
  @override
  String get tallyCutWhole => 'Cały wiersz jako jedna wartość';
  @override
  String get tallySortLabel => 'Kolejność';
  @override
  String get tallySortCount => 'Najwięcej najpierw';
  @override
  String get tallySortAlphabetical => 'Alfabetycznie';
  @override
  String get tallySortFirstSeen => 'W kolejności listy';
  @override
  String get tallyInsert => 'Wstaw';
  @override
  String get tallyUpdate => 'Zaktualizuj';
  @override
  String get tallyNothingToCount => 'Tu nie ma czego liczyć';
  @override
  String get headingDialogTitle => 'Poziom nagłówka';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Pasek narzędzi edytora';
  @override
  String get toolbarSettingsHint =>
      'Przeciągnij, aby zmienić kolejność; oko pokazuje lub ukrywa '
      'przycisk.';
  @override
  String get toolbarShowButton => 'Pokaż';
  @override
  String get toolbarHideButton => 'Ukryj';
  @override
  String get toolbarResetOrder => 'Przywróć domyślną';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Pokaż podgląd';
  @override
  String get showEditorTooltip => 'Pokaż edytor';
  @override
  String get noteModeEdit => 'Edycja';
  @override
  String get noteModeRead => 'Czytanie';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Szukaj w notatkach';
  @override
  String get searchModeWords => 'Słowa';
  @override
  String get searchModeContains => 'Zawiera';
  @override
  String get searchEmptyHint =>
      'Wpisz, aby przeszukać bibliotekę. Dodaj filtry, np. #tag, in:folder lub '
      'status:draft; przycisk ? pokazuje składnię';
  @override
  String get searchTooShortHint => 'Wpisz co najmniej 2 znaki';
  @override
  String get searchBooksTitle => 'Szukaj w plikach PDF i książkach';
  @override
  String get searchBooksSubtitle =>
      'Czyta w tle tekst plików PDF i EPUB z biblioteki, aby '
      'wyszukiwanie mogło go znaleźć. Trwa to od minut do godzin, a '
      'słowa są przechowywane w pliku tylko na tym urządzeniu.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Przeczytane książki: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nie udało się odczytać: $count';
  @override
  String get searchBooksNone => 'Brak plików PDF i EPUB w bibliotece';
  @override
  String get searchNoMatches => 'Brak wyników';
  @override
  String get searchLoadMore => 'Pokaż więcej';
  @override
  String get searchFiltersTooltip => 'Filtry';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Folder';
  @override
  String get searchFilterModifiedSince => 'Zmieniona od';
  @override
  String get searchFilterModifiedBefore => 'Zmieniona przed';
  @override
  String get searchFilterCreatedSince => 'Utworzona od';
  @override
  String get searchFilterCreatedBefore => 'Utworzona przed';
  @override
  String get searchFilterHasLinks => 'Ma łącza';
  @override
  String get searchFilterHasTasks => 'Ma otwarte zadania';
  @override
  String get searchFilterType => 'Rodzaj notatki';
  @override
  String get searchFilterLinksTo => 'Linkuje do';
  @override
  String get searchOrderRelevance => 'Trafność';
  @override
  String get searchHelpTitle => 'Składnia wyszukiwania';
  @override
  String get searchHelpWords => 'Oba słowa; ostatnie także jako początek słowa';
  @override
  String get searchHelpPhrase => 'Dokładna fraza';
  @override
  String get searchHelpNot => 'Bez słowa';
  @override
  String get searchHelpOr => 'Jedno lub drugie (OR wielkimi literami)';
  @override
  String get searchHelpTag => 'Ma tag';
  @override
  String get searchHelpField => 'Pole frontmatter (status = draft też działa)';
  @override
  String get searchHelpFolder => 'Wewnątrz folderu';
  @override
  String get searchHelpDates =>
      'Zmieniona lub utworzona: rok, miesiąc lub dzień, z > < >= <=';
  @override
  String get searchHelpCompare =>
      'notatki według liczby lub daty we właściwości, także 18..30';
  @override
  String get searchHelpSort =>
      'w kolejności właściwości; z minusem najpierw największe';
  @override
  String get searchHelpLinks => 'Ma link do innej notatki';
  @override
  String get searchHelpType => 'Notatki tego rodzaju';
  @override
  String get searchHelpLinksTo => 'Notatki linkujące do notatki';
  @override
  String get searchHelpNotes =>
      'OR łączy dwa słowa lub dwa filtry; między słowem a filtrem to po prostu '
      'słowo OR.';
  @override
  String get searchInFolderAction => 'Szukaj w tym folderze';
  @override
  String get searchRecentTitle => 'Ostatnie wyszukiwania';
  @override
  String get searchSavedTitle => 'Zapisane wyszukiwania';
  @override
  String get searchRemoveRecent => 'Usuń z ostatnich wyszukiwań';
  @override
  String get searchSaveQuery => 'Zapisz to wyszukiwanie';
  @override
  String get searchUnsaveQuery => 'Usuń z zapisanych wyszukiwań';
  @override
  String get searchSavedMoveToTop => 'Przenieś na górę';
  @override
  String get searchStop => 'Zatrzymaj';
  @override
  String searchScanning(int scanned, int total) =>
      'Szukanie… $scanned z $total notatek';
  @override
  String searchShowingFirst(int shown, int total) => 'Pierwsze $shown z $total';
  @override
  String searchTasksAndEvents(int count) => 'Zadania i wydarzenia · $count';
  @override
  String searchInBooks(int count) => 'W książkach · $count';
  @override
  String searchBookPage(String page) => 'Strona $page';
  @override
  String searchNotes(int count) => 'Notatki · $count';
  @override
  String searchMatches(int count) => 'Dopasowania: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Dopasowania: $count+';
  @override
  String get searchMatchesFurther => 'Dopasowania dalej';
  @override
  String get searchLookingInIndex => 'Szukanie wśród słów indeksu…';
  @override
  String get searchInsideWords =>
      'Nie znaleziono całych słów — pokazano trafienia wewnątrz słów';
  @override
  String get searchNoWholeWords => 'Nie znaleziono całych słów';
  @override
  String get searchInsideWordsScan =>
      'Szukaj wewnątrz słów (czyta wszystkie notatki)';
  @override
  String searchDidYouMean(String text) => 'Czy chodziło Ci o $text?';
  @override
  String searchGoal(String scope) => 'Cel: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Zamień…';
  @override
  String get replaceInNoteAction => 'Zamień w tej notatce…';
  @override
  String get replaceInThisNote => 'Zamień w tej notatce';
  @override
  String get replaceWithLabel => 'Zamień na';
  @override
  String get replaceCaseSensitive => 'Uwzględnij wielkość liter';
  @override
  String get replaceWholeWordsHint =>
      'zamieniane są tylko dokładne dopasowania całych słów';
  @override
  String get replaceConfirm => 'Zamień';
  @override
  String get replaceCancel => 'Zamknij';
  @override
  String get replaceUnavailable => 'Zamiana nie jest teraz dostępna';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'zamieniane jest każde wystąpienie tekstu, także wewnątrz słów';
  @override
  String get replaceRegexHint =>
      r'wyrażenie jest czytane wiersz po wierszu; $1 wstawia grupę';
  @override
  String replaceRegexInvalid(String message) =>
      'Nieprawidłowe wyrażenie: $message';

  @override
  String get replaceRegexEmpty =>
      'Wyrażenie może nie pasować do żadnego tekstu i zamieniałoby wszędzie: '
      'niech pasuje do jakiegoś tekstu';
  @override
  String replaceScopeCapped(int count) =>
      'w pierwszych $count znalezionych notatkach: podgląd kończy się tam, '
      'zamiana obejmuje każdą notatkę';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Szukaj w notatce';
  @override
  String get editorFindHint => 'Szukaj';
  @override
  String get editorReplaceHint => 'Zamień';
  @override
  String get editorFindCaseTooltip => 'Uwzględnij wielkość liter';
  @override
  String get editorFindWholeWordTooltip => 'Całe wyrazy';
  @override
  String get editorFindRegexTooltip => 'Wyrażenie regularne';
  @override
  String get editorFindInSelectionTooltip => 'W zaznaczeniu';
  @override
  String get editorFindPreserveCaseTooltip => 'Zachowaj wielkość liter';
  @override
  String get editorFindInvalidPattern => 'Nieprawidłowy wzorzec';
  @override
  String get editorFindPreviousTooltip => 'Poprzednie dopasowanie';
  @override
  String get editorFindNextTooltip => 'Następne dopasowanie';
  @override
  String get editorFindCloseTooltip => 'Zamknij wyszukiwanie';
  @override
  String get readerFindListTooltip => 'Wszystkie trafienia';
  @override
  String get readerContentsFilter => 'Filtruj tytuły';
  @override
  String get editorFindReplaceModeTooltip => 'Tryb zamiany';
  @override
  String get editorReplaceOneTooltip => 'Zamień to dopasowanie';
  @override
  String get editorReplaceAllTooltip => 'Zamień wszystkie dopasowania';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tagi';
  @override
  String get tagsTitle => 'Tagi';
  @override
  String get tagsEmpty =>
      'Nie ma jeszcze tagów — dodaj #tag lub tagi w frontmatter';
  @override
  String get tagsBackTooltip => 'Wróć do wyszukiwania';
  @override
  String get tagsNotesEmpty => 'Brak notatek z tym tagiem';
  @override
  String tagsNotesCapped(int limit) =>
      'Pokażono tylko pierwsze $limit — wyszukaj tag, aby zawęzić';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Zmień nazwę tagu';
  @override
  String get tagRenameField => 'Nowa nazwa';
  @override
  String tagRenameCount(int notes) => 'Zostanie zmienionych notatek: $notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag już istnieje: oba tagi zostaną scalone';
  @override
  String get tagRenameMergeAction => 'Scal';
  @override
  String get tagRenameInvalid =>
      'Tag składa się z liter, cyfr, _ i -, z / między częściami';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Zmieniono nazwę na #$tag w notatkach: $notes';
  @override
  String tagRenameFailed(int failed) => ' (nie udało się zapisać: $failed)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Nagłówek "$from" to teraz "$to": zaktualizować odnośniki w notatkach: '
      '$notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Zmieniono nazwy nagłówków ($headings): zaktualizować odnośniki w '
      'notatkach: $notes?';
  @override
  String get headingLinksUpdate => 'Zaktualizuj odnośniki';
  @override
  String headingLinksDone(int notes) =>
      'Zaktualizowano odnośniki w notatkach: $notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Wzmianki bez odnośnika';
  @override
  String get unlinkedMentionsEmpty =>
      'Żadna inna notatka nie wspomina o tej bez odnośnika';
  @override
  String get unlinkedMentionsLink => 'Dodaj odnośnik';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Nie znaleziono linku';
  @override
  String get headingNotFoundTitle => 'Nie znaleziono nagłówka';
  @override
  String get blockNotFoundTitle => 'Nie znaleziono bloku';
  @override
  String get ambiguousLinkTitle => 'Wiele notatek pasuje';
  @override
  String get linksToNoteTitle => 'Linki do tej notatki';
  @override
  String get linksToNoteEmpty => 'Żadna notatka jeszcze tu nie prowadzi';
  @override
  String get linksToNoteEmbed => 'osadzona';
  @override
  String get linksToNoteFurther => 'Wspomniana niżej';
  @override
  String linksUpdating(int done, int total) =>
      'Aktualizacja linków: $done z $total';
  @override
  String get openLinkFailed => 'Nie udało się otworzyć linku';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Notatka nie istnieje';
  @override
  String missingNoteDialogBody(String path) => 'Utworzyć „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Ukończone';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Wszystkie daty';
  @override
  String get todoFilter => 'Filtruj';
  @override
  String get todoNoTokens => 'Brak tokenów na tej liście';
  @override
  String get todoEmptyOpen => 'Nie ma jeszcze otwartych zadań';
  @override
  String get todoEmptyFiltered => 'Żadne zadanie nie pasuje';
  @override
  String get todoTitle => 'Do zrobienia';
  @override
  String get todoAddTooltip => 'Dodaj zadanie';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Format todo.txt';
  @override
  String get todoHelpTooltip => 'Informacje o formacie';
  @override
  String get todoHelpIntro =>
      'Twoje zadania to zwykły plik tekstowy, jedno zadanie na linię. '
      'Niman pisze składnię za Ciebie, ale nic nie ukrywa: możesz '
      'edytować plik w dowolnym edytorze, a Niman ponownie go odczyta.';
  @override
  String get todoHelpFilesTitle => 'Dwa pliki';
  @override
  String get todoHelpFilesBody =>
      'Otwarte zadania żyją w todo.txt w katalogu głównym biblioteki. '
      'Ukończ jedno, a linia trafi do done.txt, dzięki czemu todo.txt '
      'pozostaje krótkie. Jeśli zakończona linia znów trafi do todo.txt, '
      'Niman zarchiwizuje ją przy następnym odczycie plików.';
  @override
  String get todoHelpLineTitle => 'Anatomia linii';
  @override
  String get todoHelpLineBody =>
      'Wszystko przed opisem jest opcjonalne i musi występować w tej '
      'kolejności:';
  @override
  String get todoHelpDoneBody =>
      'Oznacza zadanie jako ukończone. Niman doda ją, gdy oznaczysz pole '
      'wyboru.';
  @override
  String get todoHelpPriority => '(A) do (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Priorytet. A jest najwyższy. Pokazywany jako odznaka na liście.';
  @override
  String get todoHelpDatesBody =>
      'Data ukończenia, potem data utworzenia. Przy jednej dacie jest to '
      'data utworzenia, chyba że linia zaczyna się od x.';
  @override
  String get todoHelpTokensTitle => 'Projekty, konteksty i tagi';
  @override
  String get todoHelpTokensBody =>
      'W całym opisie słowo z dowolnym z tych prefiksów staje się '
      'filtrowalną etykietką. Nic nie jest zdefiniowane z góry: token '
      'istnieje, gdy go napiszesz.';
  @override
  String get todoHelpProjectBody =>
      'Do czego należy zadanie, np. +kuchnia lub +praca.';
  @override
  String get todoHelpContextBody =>
      'Gdzie lub jak to robisz, np. @dom lub @spotkania.';
  @override
  String get todoHelpHashtagBody =>
      'Dowolny tag na wszystko, czego nie obejmują dwie poprzednie.';
  @override
  String get todoHelpTagsTitle => 'Daty i przypomnienia';
  @override
  String get todoHelpTagsBody =>
      'To etykiety klucz:wartość. Niman pisze je z okna zadań i czyta '
      'je tam, gdzie się pojawiają w linii.';
  @override
  String get todoHelpDueBody =>
      'Termin. Steruje kolorem odznaki i filtrami dat.';
  @override
  String get todoHelpRemBody =>
      'Kiedy wysłać powiadomienie, w Twojej strefie czasowej. Zostaje '
      'wysłane, gdy ekran jest wyłączony, a aplikacja zamknięta.';
  @override
  String get todoHelpRemDesktop =>
      'Na komputerze Niman musi działać w momencie terminu: przypomnienie '
      'pokazuje się, gdy aplikacja jest otwarta, i nic się nie '
      'wyświetli, gdy jest zamknięta.';
  @override
  String get todoHelpOtherBody =>
      'Zachowane dokładnie tak, jak zapisano, by etykiety z innych '
      'aplikacji todo.txt przetrwały podróż. Niman nie działa na nich, '
      'rec: included: zadanie cykliczne jeszcze się nie powtarza.';
  @override
  String get todoHelpEditTitle => 'Edycja poza Niman';
  @override
  String get todoHelpEditBody =>
      'Zadanie, którego nie dotkniesz, zostanie przepisane bajt po '
      'bajcie, łącznie ze swoistymi odstępami. Zedytuj linię, a Niman '
      'przepisze tylko tę linię w swoim kanonicznym formacie i zostawi '
      'resztę pliku nietkniętą.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Dodaj zadanie';
  @override
  String get todoEditTitle => 'Edytuj zadanie';
  @override
  String get todoDescriptionHint => 'Opis';
  @override
  String get todoCancel => 'Anuluj';
  @override
  String get todoSave => 'Zapisz';
  @override
  String get todoEditAction => 'Edytuj';
  @override
  String get todoDeleteAction => 'Usuń';
  @override
  String get todoSetDue => 'Ustaw termin';
  @override
  String get todoDueTomorrow => 'Jutro';
  @override
  String get todoDueNextWeek => 'Za tydzień';
  @override
  String get todoPickDate => 'Wybierz datę…';
  @override
  String get todoQuickAddHint => 'Dodaj zadanie — +projekt @kontekst due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Po terminie';
  @override
  String get todoDueToday => 'Dziś';
  @override
  String get todoDueNext7 => 'Następne 7 dni';
  @override
  String get todoDueNoDate => 'Bez daty';
  @override
  String get todoSectionLater => 'Później';
  @override
  String todoSectionPriority(String letter) => 'Priorytet $letter';
  @override
  String get todoSectionNoPriority => 'Bez priorytetu';
  @override
  String get todoClearFilters => 'Wyczyść';
  @override
  String todoFilteredCount(int shown, int total) => '$shown z $total';
  @override
  String todoFilterActive(int count) => 'Filtruj · $count';
  @override
  String todoDoneOn(String date) => 'Ukończono $date';
  @override
  String get todoRowDue => 'Termin';
  @override
  String get todoRowDueToday => 'Termin dziś';
  @override
  String get todoSortTooltip => 'Sortuj';
  @override
  String get todoSortDue => 'Data terminu';
  @override
  String get todoSortPriority => 'Priorytet';
  @override
  String get todoSortCreation => 'Data utworzenia';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Brak';
  @override
  String get todoMorePriorities => 'Więcej…';
  @override
  String get todoPriorityTitle => 'Priorytet';
  @override
  String get todoNoDueDate => 'Bez daty terminu';
  @override
  String get todoNoReminder => 'Bez przypomnienia';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontekst';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Projekty';
  @override
  String get todoColumnContexts => 'Konteksty';
  @override
  String get todoColumnTags => 'Tagi';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Przypomnienia zadań';
  @override
  String get todoReminderChannelDescription =>
      'Zaplanowane powiadomienia dla zadań z godziną przypomnienia.';
  @override
  String get todoReminderBody => 'Przypomnienie zadania';
  @override
  String get todoReminderFallbackTitle => 'Przypomnienie zadania';
  @override
  String get todoReminderBlocked =>
      'Powiadomienia są wyłączone, więc przypomnienia nie będą '
      'pokazywane.';
  @override
  String get todoReminderBattery =>
      'Optymalizacja baterii jest włączona dla Niman. System może '
      'wstrzymać aplikację i utracić oczekujące przypomnienia.';
  @override
  String get todoReminderInexact =>
      'To urządzenie nie obsługuje dokładnych alarmów, więc '
      'przypomnienie może przyjść kilka minut później, gdy ekran jest '
      'wyłączony.';
  @override
  String get reminderShowTokensTitle =>
      'Tagi w powiadomieniach o przypomnieniach';
  @override
  String get reminderShowTokensSubtitle =>
      'Zostawia +projekt, @kontekst i #tag w powiadomieniu. Gdy wyłączone, '
      'tylko treść zadania.';
  @override
  String get todoReminderFixAction => 'Otwórz ustawienia';
  @override
  String get todoReminderDismissAction => 'Odrzuć';
  @override
  String get todoReminderDue => 'Termin';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Anuluj';
  @override
  String get actionDownload => 'Pobierz';
  @override
  String get actionCreate => 'Utwórz';
  @override
  String get actionNew => 'Nowa';
  @override
  String get actionSave => 'Zapisz';
  @override
  String get actionClear => 'Wyczyść';
  @override
  String get actionChoose => 'Wybierz';
  @override
  String get actionDelete => 'Usuń';
  @override
  String get actionRename => 'Zmień nazwę';
  @override
  String get renameNameInvalid =>
      'Nazwa zawiera znak, którego system plików nie przyjmuje.';
  @override
  String renameNameTaken(String name) => 'Ten folder ma już „$name”.';
  @override
  String get actionMove => 'Przenieś';
  @override
  String get actionDuplicate => 'Duplikuj';
  @override
  String get saveAndClose => 'Zapisz i zamknij';
  @override
  String get closeUnsavedTitle => 'Niezapisane zmiany';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” ma niezapisane zmiany. '
          'Zapisz je przed zamknięciem?';
    }
    return '${names.length} notatki mają niezapisane zmiany. '
        'Zapisz je przed zamknięciem?';
  }

  @override
  String get closeSaveFailed => 'Nie udało się zapisać; pozostaje otwarta.';
  @override
  String get actionRestore => 'Przywróć';
  @override
  String get actionEmpty => 'Opróżnij';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Ukryj panel boczny';
  @override
  String get showSidebarTooltip => 'Pokaż panel boczny';
  @override
  String get windowMinimizeTooltip => 'Zminimalizuj';
  @override
  String get windowMaximizeTooltip => 'Zmaksymalizuj';
  @override
  String get windowRestoreTooltip => 'Przywróć';
  @override
  String get windowCloseTooltip => 'Zamknij';
  @override
  String get tabFiles => 'Notatki';
  @override
  String get tabSearch => 'Szukaj';
  @override
  String get tabSettings => 'Ustawienia';
  @override
  String get quickNoteTitle => 'Szybka notatka';
  @override
  String get treeEmpty => 'Nie ma jeszcze notatek';
  @override
  String get railHidePlace => 'Ukryj z paska';
  @override
  String get emptyLibraryTitle => 'Nic tu jeszcze nie ma';
  @override
  String get emptyLibraryBody =>
      'Każda notatka to plik Markdown w wybranym przez Ciebie folderze.';
  @override
  String get emptyLibraryWrite => 'Napisz pierwszą notatkę';
  @override
  String get emptyLibraryWriteHint => 'Nadaj jej nazwę i zacznij pisać';
  @override
  String get emptyLibraryImportFolderHint => 'Także skarbiec Obsidiana';
  @override
  String get emptyLibraryImportNotion => 'Importuj z Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Z wyeksportowanego pliku';
  @override
  String get selectANote => 'Wybierz notatkę';
  @override
  String get showListTooltip => 'Pokaż listę';
  @override
  String get editRawTooltip => 'Edytuj surowo';

  @override
  String get sortLastModified => 'Ostatnia zmiana';

  @override
  String get sortDateCreated => 'Data utworzenia';

  @override
  String get sortSize => 'Rozmiar';

  @override
  String get sortAscending => 'Rosnąco';

  @override
  String get sortDescending => 'Malejąco';
  @override
  String get viewList => 'Lista';
  @override
  String get viewGrid => 'Siatka';
  @override
  String get viewGroup => 'Widok';
  @override
  String get folderUpTooltip => 'W górę (Alt+W górę)';
  @override
  String get breadcrumbMoreTooltip => 'Więcej folderów';
  @override
  String get libraryCrumb => 'Biblioteka';
  @override
  String folderEmpty(String name) => 'Nic jeszcze w $name';
  @override
  String get folderEmptyHint =>
      'Stuknij +, aby utworzyć tu notatkę lub folder.';
  @override
  String get newNoteTitle => 'Nowa notatka';
  @override
  String get newItemTooltip => 'Nowy';
  @override
  String get closeMenuTooltip => 'Zamknij';
  @override
  String get shellActionFailed => 'Nie udało się dokończyć tej czynności';
  @override
  String get newFolderTitle => 'Nowy katalog';
  @override
  String get newNoteSameFolder => 'Nowa notatka w tym samym folderze';
  @override
  String get newFromTemplateSameFolder =>
      'Nowa z szablonu w tym samym folderze';
  @override
  String trashOriginalPath(String path) => 'była w $path';
  @override
  String get trashOriginalRoot =>
      'by\u0142o w katalogu g\u0142\u00f3wnym biblioteki';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 element' : '$count element\u00f3w';
  @override
  String get newNoteHere => 'Nowa notatka tutaj';
  @override
  String get newAudioNoteHere => 'Nowa notatka głosowa tutaj';
  @override
  String get newSlidesHere => 'Nowa prezentacja tutaj';
  @override
  String get newFlashcardsHere => 'Nowe fiszki tutaj';
  @override
  String get newFolderHere => 'Nowy katalog tutaj';
  @override
  String get newListNoteTitle => 'Nowa notatka-lista';
  @override
  String get newListNoteDefault => 'Moja lista';
  @override
  String get setAsQuickNote => 'Ustaw jako szybką notatkę';
  @override
  String get currentQuickNote => 'Aktualna szybka notatka';
  @override
  String pinnedSectionCount(int count) => 'Przypięte · $count';
  @override
  String get templateFolderTitle => 'Katalog szablonów';
  @override
  String get newFromTemplateTitle => 'Nowa ze szablonu';
  @override
  String get newFromTemplateHere => 'Nowa ze szablonu tutaj';
  @override
  String get templateOpenFailed => 'Nie udało się otworzyć szablonu';
  @override
  String get templateFormTitle => 'Wypełnij szablon';
  @override
  String get templateFormBacklink => 'Powiązane z';
  @override
  String get templateFormNoNote => 'Bez notatki';
  @override
  String get templateFormPickNote => 'Wybierz notatkę';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Placeholdery szablonu';
  @override
  String get templateHelpSubtitle =>
      'Data, tytuł i pozostałe wartości do wypełnienia';
  @override
  String get quickNoteSubtitle => 'Notatka, którą otwiera karta Szybka notatka';
  @override
  String get listFolderSubtitle => 'Nowe listy zadań';
  @override
  String get templateFolderSubtitle => 'Źródło „Nowa z szablonu“';
  @override
  String get attachmentsFolderSubtitle =>
      'Obrazy i dźwięk wstawione do notatki';
  @override
  String get templateHelpIntro =>
      'Szablon to zwykła notatka z dziurami. Utworzenie notatki z niego '
      'kopiuje tekst i wypełnia dziury.';
  @override
  String get templateHelpUnknown =>
      'Placeholder nieznany Nimanowi pozostaje dokładnie tak, jak '
      'zapisany, więc literówka pojawi się w notatce, zamiast cicho '
      'zepsuć linię.';
  @override
  String get templateHelpValuesTitle => 'Wartości';
  @override
  String get templateHelpTitleBody =>
      'Nazwa, pod którą należy utworzyć notatkę.';
  @override
  String get templateHelpDateBody =>
      'Dziś oraz bieżąca godzina. Oba przyjmują format: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Data i godzina razem.';
  @override
  String get templateHelpUuidBody =>
      'Nowy identyfikator, inny przy każdym użyciu.';
  @override
  String get templateHelpCounterBody =>
      'Liczba licząca według nazwy, zachowywana między restartami: '
      'pierwsza notatka zapisze 1, następna 2. Ta sama nazwa w notatce '
      'zapisze tę samą liczbę; połącz z |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Ustaw kursor tutaj przy tworzeniu notatki; znacznik nie jest '
      'zapisywany. Pierwszy znacznik wygrywa, bez filtrów, tylko nowe '
      'notatki — i klawiatura otworzy się też przy wyłączonym '
      'autofokisie.';
  @override
  String get templateHelpDatesTitle => 'Zapisywanie daty';
  @override
  String get templateHelpDatesBody =>
      'One reprezentują części daty w formacie. Wszystko, co nie jest '
      'częścią daty, jest dosłowne, również tekst w pojedynczych '
      'cudzysłowach. Miesiące i dni tygodnia zależą od języka aplikacji.';
  @override
  String get templateHelpYear => 'rok: 2026, 26';
  @override
  String get templateHelpMonth => 'miesiąc: 03, 3, marzec, mar';
  @override
  String get templateHelpDay => 'dzień: 09, 9, poniedziałek, pon';
  @override
  String get templateHelpTime => 'godziny, minuty, sekundy';
  @override
  String get templateHelpWeek => 'tydzień ISO i kwartał: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtry';
  @override
  String get templateHelpFiltersBody =>
      'Wartość może być połączona z filtrami, stosowanymi z lewej na '
      'prawą.';
  @override
  String get templateHelpCaseBody =>
      'Wielkie, małe i wielka pierwsza litera każdego słowa — słowo, '
      'które napisałeś z wielką pierwszą literą, nie jest zmieniane.';
  @override
  String get templateHelpSlugBody =>
      'Postać linku tekstu, by zbudować link wiki.';
  @override
  String get templateHelpPadBody =>
      'Przycinaj końce; dopełniaj zerami do szerokości; używaj '
      'alternatywy, gdy wartość jest pusta.';
  @override
  String get templateHelpShiftBody =>
      'Przesuń datę o dni, tygodnie, miesiące lub lata — konferencja '
      'przyszłego tygodnia, plik z poprzedniego miesiąca.';
  @override
  String get templateHelpSnapBody =>
      'Przypnij datę do początku lub końca tygodnia, miesiąca lub roku.';
  @override
  String get templateHelpAskTitle => 'Pytanie do Ciebie';
  @override
  String get templateHelpAskBody =>
      'Formularz pokazuje się przed utworzeniem notatki, jedno pole na '
      'pytanie — i jedno dla linku powrotnego, gdy szablon tego wymaga. '
      'Ta sama etykieta dwa razy to pytanie, a jej odpowiedź wypełnia '
      'wszystkie wystąpienia — włącznie z katalogiem i nazwą pliku.';
  @override
  String get templateHelpAskFieldBody =>
      'Pole do wpisywania; tekst po drugim dwukropku jest początkiem.';
  @override
  String get templateHelpChoiceBody => 'Wybór z listy, oddzielony przecinkami.';
  @override
  String get templateHelpWhereTitle => 'Gdzie trafi notatka';
  @override
  String get templateHelpWhereBody =>
      'To nie tekst: to instrukcje, które żyją w bloku niman: we '
      'frontmatterze szablonu. Blok wykonuje się i usuwa, więc nigdy nie '
      'jest pokazywany w notatce. Jego wartość może zawierać placeholdery.';
  @override
  String get templateHelpFolderBody =>
      'Katalog, w którym utworzona zostanie notatka, tworzony, jeśli nie '
      'istnieje. Bez niego notatka trafi tam, gdzie byłeś.';
  @override
  String get templateHelpFilenameBody =>
      'Jak ma się nazywać notatka. Szablon, który to mówi, nie prosi o '
      'nazwę.';
  @override
  String get templateHelpAppendBody =>
      'Dopisz do notatki, jeśli już istnieje, zamiast tworzyć kolejną. '
      'To dzięki temu miesiąc spotkań to jeden plik.';
  @override
  String get templateHelpOpenBody =>
      'Co się dzieje, gdy notatka istnieje: edytor (domyślnie), podgląd, '
      'albo nic — notatka jest archiwizowana i zostajesz tam, gdzie '
      'byłeś.';
  @override
  String get templateHelpAroundTitle => 'Skąd przyszła';
  @override
  String get templateHelpParentBody =>
      'Notatka, którą wybierasz w formularzu, oferowana na ekranie; '
      'zapisz [[{{parent}}]], by stworzyć link powrotny.';
  @override
  String get templateHelpFolderValueBody =>
      'Katalog, w którym trafiła notatka.';
  @override
  String get templateHelpProjectBody =>
      'Folder projektu, w którym powstaje notatka; poza projektem pusty.';
  @override
  String get templateHelpClipboardBody =>
      'Co jest w schowku i zaznaczenie w edytorze, gdy notatka '
      'rozpoczęła się z niego.';
  @override
  String get templateHelpIncludeTitle => 'Ponowne użycie części';
  @override
  String get templateHelpIncludeBody =>
      'Wklej inny szablon, tak by dziesięć szablonów mogło dzielić '
      'jedną listę kontrolną. Szukany najpierw w katalogu szablonów, '
      'a .md można pominąć. Jego własne pytania wchodzą do tego samego '
      'formularza.';
  @override
  String get templateHelpExampleTitle => 'Wszystko razem';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ nie ma szablonu „$path”';
  @override
  String includeCycle(String path) => '⚠ „$path” zawiera samą siebie';
  @override
  String includeTooDeep(String path) =>
      '⚠ „$path” jest zbyt głęboko zagnieżdżony';
  @override
  String get frontmatterTitle => 'Właściwości';
  @override
  String get frontmatterPanelTitle => 'Panel właściwości';
  @override
  String get frontmatterPanelSubtitle =>
      'Pokazuje właściwości notatki nad nią. Zamknięty, dopóki go '
      'nie otworzysz.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Panel właściwości w trybie źródła';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Pokazuj go też nad tekstem źródłowym, gdzie blok frontmatter '
      'już widać.';

  @override
  String get convertHtmlOnPasteTitle => 'Konwertuj HTML przy wklejaniu';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Tekst skopiowany ze strony internetowej jest wklejany jako '
      'Markdown. Polecenie „Wklej jako Markdown” wkleja wtedy zwykły '
      'tekst.';
  @override
  String get smartTypographyTitle => 'Inteligentna typografia';
  @override
  String get smartTypographySubtitle =>
      'Podczas pisania proste cudzysłowy zamieniają się w '
      'typograficzne zgodnie z językiem notatki, -- w półpauzę, --- '
      'w pauzę, a ... w wielokropek. Nigdy w kodzie, wzorach ani '
      'właściwościach.';
  @override
  String get frontmatterShowRaw => 'Surowy YAML';
  @override
  String get frontmatterShowFields => 'Pola';
  @override
  String get frontmatterAddField => 'Dodaj właściwość';
  @override
  String get frontmatterNewField => 'Nowa właściwość';
  @override
  String get frontmatterEditField => 'Edytuj właściwość';
  @override
  String get frontmatterKeyLabel => 'Klucz';
  @override
  String get frontmatterValueLabel => 'Wartość';
  @override
  String get frontmatterTypeLabel => 'Typ';
  @override
  String get frontmatterListHint => 'Oddzielaj elementy przecinkami';
  @override
  String get frontmatterRemoveField => 'Usuń właściwość';
  @override
  String get frontmatterNoFields => 'Brak właściwości';
  @override
  String get frontmatterKeyUnavailable =>
      'Ta właściwość już istnieje i nie można jej tutaj edytować.';
  @override
  String get frontmatterTypeText => 'tekst';
  @override
  String get frontmatterTypeNumber => 'liczba';
  @override
  String get frontmatterTypeDate => 'data';
  @override
  String get frontmatterTypeBoolean => 'logiczna';
  @override
  String get frontmatterTypeList => 'lista';
  @override
  String frontmatterInvalid(String reason) =>
      'Nieprzeczytany frontmatter: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter „$template” nie mógł zostać przeczytany, więc katalog '
      'i nazwa pliku nie zadziałały: $reason';
  @override
  String get templatePickerTitle => 'Wybór szablonu';
  @override
  String templatePickerEmpty(String folder) =>
      'Nie ma jeszcze szablonów. Włóż notatkę w $folder/ i będzie.';

  // Tree actions.
  @override
  String get actionPin => 'Przypnij';
  @override
  String get actionUnpin => 'Odepnij';
  @override
  String get pinToWidget => 'Przypnij do widgeta ekranu głównego';
  @override
  String get pinnedForWidget =>
      'Przypięto: umieść teraz widget Notatka na ekranie głównym';
  @override
  String get pinWidgetUnavailable =>
      'Widgety ekranu głównego są dostępne w Androidzie';

  @override
  String get widgetOffTodo => 'Zadania są wyłączone w tej bibliotece';
  @override
  String get widgetOffStudy => 'Nauka jest wyłączona w tej bibliotece';
  @override
  String get widgetOffWidgets =>
      'Widgety ekranu głównego są wyłączone w tej bibliotece';
  @override
  String get widgetOpenFeatures => 'Otwórz funkcje';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Pokaż w menedżerze plików';
  @override
  String get openInDefaultApp => 'Otwórz w domyślnej aplikacji';
  @override
  String get newTab => 'Nowa karta';
  @override
  String get launcherRecent => 'Ostatnie notatki';
  @override
  String get openNotesTooltip => 'Otwarte notatki';
  @override
  String get closeTabTooltip => 'Zamknij';
  @override
  String get openInNewTab => 'Otwórz w nowej karcie';
  @override
  String get splitRight => 'Podziel w prawo';
  @override
  String get splitDown => 'Podziel w dół';
  @override
  String get moveToOtherPane => 'Przenieś do drugiego panelu';
  @override
  String get openBeside => 'Otwórz obok';
  @override
  String get actionOpen => 'Otwórz';
  @override
  String get revealInTree => 'Pokaż w drzewie';
  @override
  String get closeAllNotes => 'Zamknij wszystkie';
  @override
  String get tabCloseOthers => 'Zamknij pozostałe';
  @override
  String get tabCloseToRight => 'Zamknij po prawej';
  @override
  String get copyPathAction => 'Kopiuj ścieżkę';
  @override
  String get copyAsWikilinkAction => 'Kopiuj jako link wiki';
  @override
  String get sidePanelTooltip => 'Pokaż lub ukryj panel boczny';
  @override
  String get historyAllVersions => 'Wszystkie wersje';
  @override
  String get commandPaletteTitle => 'Paleta poleceń';
  @override
  String get goToNoteTitle => 'Przejdź do notatki';
  @override
  String get paletteGroupNote => 'Notatka';
  @override
  String get paletteGroupEditor => 'Edytor';
  @override
  String get paletteGroupView => 'Widok';
  @override
  String get paletteGroupLibrary => 'Biblioteka';
  @override
  String get paletteGroupGoTo => 'Przejdź do';
  @override
  String get appMenuTooltip => 'Menu';
  @override
  String get appMenuHelp => 'Pomoc';
  @override
  String get macMenuWindow => 'Okno';
  @override
  String get paletteGroupJournal => 'Dziennik';
  @override
  String get journalToday => 'Dzisiejszy wpis';
  @override
  String get journalPrevious => 'Poprzedni wpis';
  @override
  String get journalNext => 'Następny wpis';
  @override
  String get commandNeedJournalEntry => 'Wymaga otwartego wpisu dziennika';
  @override
  String journalCreateAsk(String day) =>
      'Brak jeszcze wpisu na $day. Utworzyć?';
  @override
  String journalTemplateMissing(String path) =>
      'Nie udało się odczytać szablonu dziennika $path: wpis utworzono bez '
      'niego.';
  @override
  String get journalIntro =>
      'Jedna notatka dziennie, tworzona z szablonu przy pierwszym otwarciu '
      'danego dnia. Te ustawienia podróżują z biblioteką.';
  @override
  String get journalFolderTitle => 'Folder dziennika';
  @override
  String get journalFolderSubtitle => 'Gdzie trafiają wpisy';
  @override
  String get journalEntryNameTitle => 'Nazwa wpisu';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM lub M, DD lub D dla daty; / tworzy folder; tekst w '
      "'cudzysłowie' zostaje bez zmian";
  @override
  String journalEntryNamePreview(String path) => 'Dzisiejszy wpis: $path';
  @override
  String get journalEntryNameInvalid =>
      'Wymaga YYYY, miesiąca (MM lub M) i dnia (DD lub D), i niczego, czego '
      'nie może zawierać nazwa pliku';
  @override
  String get journalTemplateTitle => 'Szablon';
  @override
  String get journalTemplateSubtitle => 'Od czego zaczyna się nowy wpis';
  @override
  String get journalTemplateNone => 'Brak: nagłówek z datą';
  @override
  String get journalDayStartTitle => 'Nowy dzień zaczyna się o';
  @override
  String get journalDayStartSubtitle =>
      'Późno? O 04:00 noc wciąż należy do poprzedniego dnia';
  @override
  String get journalRecent => 'Ostatnie';
  @override
  String journalStreak(int days) => 'Seria w dniach: $days';
  @override
  String get journalOnThisDay => 'W tym dniu';
  @override
  String get journalWeeklyReview => 'Przegląd tygodnia';
  @override
  String get journalTasksDone => 'Wykonane zadania';
  @override
  String get journalWeekEmpty => 'Nic w tym tygodniu';
  @override
  String get journalNoEntry => 'Brak wpisu na ten dzień';
  @override
  String get journalOpenEntry => 'Otwórz';
  @override
  String get journalNewEntry => 'Nowy wpis w dzienniku';
  @override
  String get journalShowCalendar => 'Pokaż kalendarz';
  @override
  String get journalFabToday => 'Dzisiejszy wpis w dzienniku';
  @override
  String get journalEvents => 'Wydarzenia';
  @override
  String get journalDayEntry => 'Wpis z tego dnia';
  @override
  String get journalDayTasks => 'Zadania na ten dzień';
  @override
  String journalWeek(int week) => 'Tydzień $week';
  @override
  String journalDueOn(String day) => 'Termin: $day';
  @override
  String get commandsTitle => 'Polecenia';
  @override
  String get commandsIntro =>
      'Paleta poleceń pokazuje tylko polecenia, które można wykonać tam, '
      'gdzie jesteś. Tu są wszystkie i kiedy każde się pojawia.';
  @override
  String get commandsKeysNote =>
      'Tutaj nic się nie zmienia. Klawisze to te ustawione w sekcji „Skróty '
      'klawiszowe” i podążają za każdą zmianą tam.';
  @override
  String get commandsOpenShortcuts =>
      'Zmień klawisze w sekcji „Skróty klawiszowe”';
  @override
  String get commandsChangeKeyTooltip => 'Zmień w sekcji „Skróty klawiszowe”';
  @override
  String get commandsSubtitle => 'Co może uruchomić paleta poleceń, i kiedy';
  @override
  String get keyboardShortcutsSubtitle => 'Zmień klawisze każdego polecenia';
  @override
  String get commandNeedNone => 'Zawsze dostępne';
  @override
  String get commandNeedOpenNote => 'Wymaga otwartej notatki';
  @override
  String get commandNeedTextNote => 'Wymaga otwartej notatki tekstowej';
  @override
  String get commandNeedProseNote => 'Wymaga prozatorskiej notatki';
  @override
  String get commandNeedWideWindow => 'Tylko w szerokim oknie';
  @override
  String get commandNeedDesktop => 'Tylko na komputerze';
  @override
  String get commandNeedNotInZen => 'Nie w trybie Zen';
  @override
  String get commandNeedZenRoom => 'Komputer, z notatką otwartą w karcie';
  @override
  String get commandNeedPreview => 'Z włączonym podglądem, w notatce tekstowej';
  @override
  String get commandNeedTwoEditors => 'Gdy oba edytory są włączone';
  @override
  String get searchBoxLabel => 'Szukaj lub uruchom';
  @override
  String get searchCloseTooltip => 'Zamknij wyszukiwanie';
  @override
  String get paletteAll => 'Wszystko';
  @override
  String get paletteShowAllBeside => 'Pokaż wszystkie wyniki obok';
  @override
  String get paletteShowAll => 'Pokaż wszystkie wyniki';
  @override
  String paletteNewNote(String text) => 'Nowa notatka „$text”';
  @override
  String get paletteFilterFooter => 'tab filtruje';
  @override
  String get paletteHint => 'Szukaj notatek, zadań i poleceń';
  @override
  String get paletteNoResults => 'Brak wyników';
  @override
  String get paletteCommands => 'Polecenia';
  @override
  String get paletteNotes => 'Notatki';
  @override
  String get paletteFooter => '↑↓ aby przejść · ↵ aby użyć · esc aby zamknąć';
  @override
  String get paletteFooterTouch =>
      'Dotknij, aby użyć · pinezka trzyma na górze';
  @override
  String get palettePinned => 'Przypięte';
  @override
  String get palettePin => 'Przypnij';
  @override
  String get paletteUnpin => 'Odepnij';
  @override
  String get palettePinFooter => 'alt+P przypina';
  @override
  String get spellCheckScanning => 'Sprawdzanie notatki…';
  @override
  String get spellCheckAgain => 'Sprawdź ponownie';
  @override
  String spellCheckCapped(int count) =>
      'Wyświetlono pierwsze $count: popraw kilka, a potem sprawdź ponownie '
      'resztę';
  @override
  String get dropHint =>
      'Upuść pliki Markdown, aby je otworzyć, lub folder, aby go zaimportować';
  @override
  String get dropNothing =>
      'Pulpit nie przekazał żadnych plików przy tym upuszczeniu.';
  @override
  String get importFolderAction => 'Importuj';
  @override
  String get notionImportTitle => 'Importuj eksport Notion';
  @override
  String get notionImportFailed =>
      'Nie udało się zaimportować eksportu z Notion';
  @override
  String get icsImportTitle => 'Importuj wydarzenia z pliku .ics';
  @override
  String get icsExportTitle => 'Eksportuj wydarzenia do pliku .ics';
  @override
  String icsImported(int count) => 'Zaimportowane wydarzenia: $count';
  @override
  String icsDuplicates(int count) => 'Już w kalendarzu: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Powtarzające się wydarzenia zapisane dzień po dniu: $events, jako '
      '$lines wydarzeń';
  @override
  String icsUnsupported(int count) =>
      'Powtarzające się wydarzenia tylko w pierwszym dniu: $count';
  @override
  String icsSkipped(int count) => 'Pominięte: $count';
  @override
  String get icsImportFailed => 'Nie udało się zaimportować tego pliku';
  @override
  String icsExported(int count) => 'Wyeksportowane wydarzenia: $count';
  @override
  String get icsExportAll => 'Wszystkie wydarzenia';
  @override
  String get icsExportRange => 'Wybierz zakres…';
  @override
  String get icsExportQuestion => 'Które wydarzenia wyeksportować?';
  @override
  String dropRejected(String names) =>
      'Tutaj otwierają się tylko pliki Markdown, książki EPUB i foldery: '
      '$names';
  @override
  String importFolderTitle(String name) => 'Zaimportować „$name”?';
  @override
  String importFolderBody(int count) =>
      'Jego pliki Markdown ($count) zostaną skopiowane do nowego folderu '
      'biblioteki. Upuszczony folder pozostaje bez zmian.';
  @override
  String importFolderDone(String folder) => 'Zaimportowano do $folder';
  @override
  String importFolderEmpty(String name) => 'Brak plików Markdown w $name';
  @override
  String get importFolderSettingsTitle => 'Importuj folder';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Jego pliki Markdown ($notes) zostaną skopiowane, a strony internetowe '
      '($pages) przekonwertowane na notatki, w nowym folderze biblioteki. '
      'Oryginalny folder pozostaje bez zmian.';
  @override
  String get importFolderTooLarge =>
      'Ten folder jest za duży do zaimportowania';
  @override
  String get importFolderFailed => 'Nie udało się zaimportować folderu';
  @override
  String get importFolderReading => 'Wczytywanie folderu…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Zaimportowano do $folder (pominięte pliki: $count)';
  @override
  String get epubConvertCommand => 'Konwertuj EPUB na Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Konwertuj EPUB na Markdown';
  @override
  String get epubConvertReading => 'Czytanie książki…';
  @override
  String get convertPerChapter => 'Jedna notatka na rozdział';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notatki: $notes · foldery: $folders';
  @override
  String get convertOneNote => 'Jedna notatka';
  @override
  String get convertOneNoteDetail => 'Cała książka w jednej notatce';
  @override
  String get convertInto => 'Do';
  @override
  String get convertTargetNote => 'Notatka Markdown';
  @override
  String get convertStart => 'Konwertuj';
  @override
  String convertProgress(int done, int total) => 'Zapisywanie $done z $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Skonwertowano do $made (notatki: $notes, obrazy: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ta książka jest chroniona (DRM): jej tekstu nie da się skonwertować';
  @override
  String epubConvertNotABook(String name) =>
      '„$name” nie jest czytelnym plikiem EPUB';
  @override
  String get epubConvertTooLarge => 'Ta książka jest za duża do konwersji';
  @override
  String get addBookToLibrary => 'Dodaj do biblioteki';
  @override
  String addBookFailed(String name) =>
      'Nie udało się dodać $name do biblioteki';
  @override
  String get convertChapterName => 'Rozdział {n}';
  @override
  String get convertOpening => 'Strony tytułowe';
  @override
  String get convertContents => 'Spis treści';
  @override
  String get epubConvertPickTitle => 'Wybierz EPUB do konwersji';
  @override
  String get htmlConvertCommand => 'Konwertuj HTML na Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Konwertuj plik HTML na Markdown';
  @override
  String get htmlConvertPickTitle => 'Wybierz plik HTML do konwersji';
  @override
  String get htmlConvertReading => 'Wczytywanie strony…';
  @override
  String htmlConvertMany(int count) => 'Pliki HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => 'Nie można odczytać „$name”';
  @override
  String get htmlConvertTooLarge => 'Ta strona jest za duża do konwersji';
  @override
  String get htmlConvertCharset =>
      'Kodowanie tekstu tej strony nie jest obsługiwane';
  @override
  String get htmlDropTitle => 'Co zrobić z upuszczonym plikiem HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Utwórz notatkę ze strony, razem z obrazami';
  @override
  String get htmlDropAttach => 'Załącz';
  @override
  String get htmlDropAttachDetail =>
      'Zachowaj plik przy otwartej notatce, bez zmian';
  @override
  String get htmlDropBoth => 'Załącz i skonwertuj';
  @override
  String get htmlDropBothDetail =>
      'Zachowaj plik przy otwartej notatce i utwórz notatkę ze strony';
  @override
  String get htmlDropNeedsNote =>
      'Załączanie wymaga otwartej notatki w bibliotece';
  @override
  String get openFileTitle => 'Otwórz plik';
  @override
  String get outsideFileNote =>
      'Poza biblioteką: zapisywany na miejscu, bez indeksu, bez historii, '
      'łącza nie są otwierane';
  @override
  String get typewriterOn => 'Włącz tryb maszyny do pisania';
  @override
  String get typewriterOff => 'Wyłącz tryb maszyny do pisania';
  @override
  String get typewriterTitle => 'Tryb maszyny do pisania';
  @override
  String get formatNoteTitle => 'Uporządkuj Markdown';
  @override
  String get formatNoteDone => 'Notatka została uporządkowana.';
  @override
  String get exportTitle => 'Eksportuj';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Poza aplikacją';
  @override
  String get exportDestinationOutsideDetail =>
      'Zapisane tam, gdzie wskażesz, w oknie systemowym';
  @override
  String get exportDestinationLibrary => 'Do biblioteki';
  @override
  String get exportDestinationLibraryDetail =>
      'Zapisane w folderze tej biblioteki';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Eksportuj „$name” jako $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Eksport';
  @override
  String get pdfPaperTitle => 'Papier PDF';
  @override
  String get pdfPaperSubtitle =>
      'Arkusz, na którym drukowany jest eksportowany PDF, dla wszystkich '
      'bibliotek';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Wyeksportowano do $place';
  @override
  String exportFailed(Object error) => 'Eksport nie powiódł się: $error';
  @override
  String get exportSelectionName => 'Zaznaczenie';
  @override
  String get exportLibraryTitle => 'Eksportuj bibliotekę…';
  @override
  String get exportNoteTitle => 'Eksportuj notatkę…';
  @override
  String get exportNoteOpenOne => 'Otwórz notatkę, aby ją wyeksportować';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Książka bez metadanych';
  @override
  String get exportEpubNoIndex =>
      'Ten folder nie ma pliku index.md w katalogu głównym. Książka '
      'będzie nosić nazwę folderu i nie będzie mieć autora, okładki '
      'ani serii.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nie ma frontmatter. Książka będzie nosić nazwę folderu '
      'i nie będzie mieć autora, okładki ani serii.';
  @override
  String get exportAnyway => 'Eksportuj mimo to';
  @override
  String get exportPdfPicture =>
      'PDF to obraz stron; zainstaluj przeglądarkę, aby tekst można było '
      'zaznaczać.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Silnik PDF zawiódł ($reason): notatka została narysowana jako '
      'obraz.';

  @override
  String get exportPdfNoEngineTitle => 'PDF jako obraz';

  @override
  String get exportPdfNoEngine =>
      'Na tym komputerze nie znaleziono przeglądarki. Notatka jest '
      'rysowana jako obraz stron: tekstu nie można zaznaczyć ani '
      'przeszukać, a długa notatka zajmuje więcej czasu.';
  @override
  String get lintFixAll => 'Popraw wszystko';
  @override
  String get lintTooLong => 'Ta notatka jest zbyt długa, aby ją tu sprawdzić.';
  @override
  String get formatNoteAlreadyTidy => 'Notatka była już uporządkowana.';
  @override
  String get lintRulesTitle => 'Reguły Markdown';
  @override
  String get lintRulesSubtitle =>
      'Co porządkuje upraszczanie: puste wiersze na listach, pola zadań, '
      'odstępy po znaczniku i bloki kodu.';
  @override
  String get lintRulesReset => 'Przywróć domyślne';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Wszystkie $all' : '$on z $all';
  @override
  String get lintRuleTightLists => 'Zwarte listy';
  @override
  String get lintRuleTaskMarker => 'Pola zadań';
  @override
  String get lintRuleListSpacing => 'Odstępy listy';
  @override
  String get lintRuleClosingFence => 'Zamknięcie bloku kodu';
  @override
  String get lintRuleFenceLanguage => 'Język bloku kodu';
  @override
  String get lintRuleJoinWrappedItems => 'Scalaj zawinięte elementy listy';
  @override
  String get lintRuleJoinParagraphLines => 'Scalaj zawinięte akapity';
  @override
  String get lintRuleSplitParagraphLines => 'Dziel wiersze na akapity';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Zamieniaj wymuszone podziały wiersza na akapity';
  @override
  String get tidyOnCloseTitle => 'Porządkuj Markdown przy zamykaniu';
  @override
  String get tidyOnCloseSubtitle =>
      'Gdy zamykasz edytowaną notatkę, jej Markdown jest porządkowany jak '
      'poleceniem „Uporządkuj Markdown”. Notatki większe niż 4 MB pozostają '
      'bez zmian.';
  @override
  String get typewriterSubtitle =>
      'Wiersz, który piszesz, zostaje na środku edytora';
  @override
  String get zenMode => 'Tryb zen';
  @override
  String get zoomIn => 'Powiększ';
  @override
  String get zoomOut => 'Pomniejsz';
  @override
  String get zoomReset => 'Resetuj powiększenie';
  @override
  String get zenModeEnter => 'Włącz tryb zen';
  @override
  String get zenModeLeave => 'Wyjdź z trybu zen';
  @override
  String get keySpace => 'Spacja';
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
  String get keyArrowUp => 'W górę';
  @override
  String get keyArrowDown => 'W dół';
  @override
  String get keyArrowLeft => 'W lewo';
  @override
  String get keyArrowRight => 'W prawo';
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
  String get shortcutNone => 'Brak skrótu';
  @override
  String get shortcutRestoreDefaults => 'Przywróć domyślne';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Przywrócić wszystkie skróty tak, jak dostarcza je Niman?';
  @override
  String get shortcutRevert => 'Przywróć domyślny';
  @override
  String get shortcutClear => 'Usuń skrót';
  @override
  String get shortcutCapturePrompt =>
      'Naciśnij klawisze. Esc i Tab też są przechwytywane: wyjście przez '
      'Anuluj.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Dodaj Ctrl, Alt lub Meta: sam klawisz służy do pisania.';
  @override
  String get shortcutMove => 'Przenieś';
  @override
  String get shortcutUseAnyway => 'Użyj mimo to';
  @override
  String get shortcutUndo => 'Cofnij';
  @override
  String get shortcutRedo => 'Ponów';
  @override
  String shortcutCaptureTitle(String command) => 'Klawisze dla: $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys należy już do: $other. Przenieść tutaj? $other zostanie bez '
      'skrótu.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys to także $what w polach tekstowych i edytorze. Tam przejmie go '
      'Twoje polecenie.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys to także $what w polach tekstowych i edytorze. Tam przejmie go '
      'ten klawisz kursora.';
  @override
  String get openFileMissing => 'Pliku tej notatki nie ma na dysku';
  @override
  String get openFileFailed =>
      'Nie udało się otworzyć tej notatki poza Nimanem';
  @override
  String get attachmentUnreadable => 'Nie udało się wyświetlić tego pliku.';
  @override
  String get attachmentMissing => 'Tego pliku nie ma na dysku.';
  @override
  String get attachmentOpenFailed =>
      'Nie udało się otworzyć tego pliku poza Nimanem.';
  @override
  String get pictureEditAction => 'Obróć i przytnij';
  @override
  String get pictureRotateLeft => 'Obróć w lewo';
  @override
  String get pictureRotateRight => 'Obróć w prawo';
  @override
  String get pictureSaveCopy => 'Zapisz jako kopię';
  @override
  String get pictureReplace => 'Zastąp oryginał';
  @override
  String pictureSaved(String name) => 'Zapisano jako $name';
  @override
  String get pictureReplaced => 'Zastąpiono. Stary obraz jest w koszu.';
  @override
  String get pictureEditFailed => 'Nie udało się zapisać obrazu.';
  @override
  String get copyPlaceLink => 'Kopiuj link do tego miejsca';
  @override
  String get placeLinkCopied => 'Skopiowano link';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Folder adnotacji';
  @override
  String get annotationsFolderSubtitle =>
      'Notatki z adnotacjami do PDF-a lub książki';
  @override
  String get captureFolderTitle => 'Folder zapisów z sieci';
  @override
  String get captureFolderSubtitle =>
      'Strony internetowe i cytaty zapisane jako nowe notatki';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Folder eksportu';
  @override
  String get exportOpensInSubtitle => 'Gdzie otwiera się okno zapisu eksportu';
  @override
  String get exportOpensInSystem => 'Tam, gdzie otworzy je system';
  @override
  String get exportOpensInLibrary => 'Folder tej biblioteki';
  @override
  String get annotationNoteSuffix => 'Adnotacja';
  @override
  String get annotateAction => 'Dodaj adnotację';
  @override
  String get annotationCommentHint => 'Twój komentarz';
  @override
  String get annotationSaved => 'Zapisano adnotację';
  @override
  String get annotationOpenNote => 'Otwórz notatkę';
  @override
  String get annotationFailed => 'Nie udało się zapisać adnotacji';

  @override
  String get bookmarks => 'Zakładki';

  @override
  String get bookmark => 'Zakładka';

  @override
  String get bookmarkAdd => 'Wstaw tu zakładkę';

  @override
  String get bookmarkRemove => 'Usuń zakładkę';

  @override
  String get bookmarkRemoved => 'Zakładka usunięta';

  @override
  String get bookmarkFailed => 'Nie udało się zapisać zakładki';

  @override
  String get bookmarkNeedsLibrary =>
      'Dodaj do biblioteki, aby przechowywać zakładki.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Czytaj w trybie incognito';

  @override
  String get incognitoStop => 'Wyłącz tryb incognito';

  @override
  String get incognitoOn => 'Incognito: miejsce czytania nie jest zapisywane';

  @override
  String get incognitoTurnOff => 'Wyłącz';

  @override
  String get incognitoAsk =>
      'Wrócić do zapisanego miejsca czy kontynuować stąd? Po wybraniu '
      'kontynuacji to miejsce zostanie zapisane.';

  @override
  String get incognitoGoBack => 'Wróć do zapisanego miejsca';

  @override
  String get incognitoGoOn => 'Kontynuuj stąd';

  @override
  String get bookmarksFilter => 'Filtruj zakładki';

  @override
  String get bookmarksEmpty =>
      'Nie ma jeszcze zakładek. Przycisk zakładki zapamiętuje czytane miejsce.';

  @override
  String get bookmarkRename => 'Zmień nazwę zakładki';

  @override
  String get movedToTrash => 'Przeniesiono do kosza';
  @override
  String get movedMessage => 'Przeniesiono';
  @override
  String treeMarkedCount(int count) => 'Zaznaczono: $count';
  @override
  String get holidaysTitle => 'Święta';
  @override
  String get holidaysShownTitle => 'Świąteczne dekoracje';
  @override
  String get holidaysShownSubtitle =>
      'Rysunek na stronie głównej w święta, nigdy w notatkach';
  @override
  String get holidaysMotionTitle => 'Animacja';
  @override
  String get holidaysMotionSubtitle => 'Raz dziennie, krócej niż trzy sekundy';
  @override
  String get holidaysDaysTitle => 'Dni';
  @override
  String get holidaysDaysSubtitle =>
      'Na początku te z Twojego języka, do wyboru po kolei';
  @override
  String holidaysDaysValue(int on, int all) => '$on z $all';
  @override
  String get holidaysForEveryone => 'Dla wszystkich';
  @override
  String get holidaysForLanguage => 'Dla Twojego języka';
  @override
  String get holidaysOthers => 'Inne';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nowy Rok',
    Holiday.valentine => 'Walentynki',
    Holiday.easter => 'Wielkanoc',
    Holiday.bookDay => 'Światowy Dzień Książki',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Boże Narodzenie',
    Holiday.epiphany => 'Trzech Króli',
    Holiday.lunarNewYear => 'Księżycowy Nowy Rok',
    Holiday.carnival => 'Karnawał',
    Holiday.firstMarch => 'Pierwszy marca (Mărțișor)',
    Holiday.midsummer => 'Noc świętojańska',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Mikołajki',
  };
  @override
  String get treeBoxesTitle => 'Pola wyboru zawsze widoczne';
  @override
  String get treeBoxesSubtitle =>
      'Pole wyboru na końcu każdego wiersza listy plików zaznacza go '
      'kliknięciem; otwarcie notatki zachowuje zaznaczenia. Tylko na '
      'komputerze.';
  @override
  String get selectRowAction => 'Zaznacz';
  @override
  String get selectAllInFolderAction => 'Zaznacz wszystkie pliki w folderze';
  @override
  String get deselectInFolderAction => 'Odznacz pliki w folderze';
  @override
  String get selectionCloseTooltip => 'Odznacz wszystko';
  @override
  String get deletedMessage => 'Usunięto';
  @override
  String deleteForeverConfirm(String name) => '$name zostanie trwale usunięte';

  @override
  String deleteNotesToo(int count) => 'Usuń także powiązane notatki ($count)';

  @override
  String get deleteFileOnly => 'Usuń tylko plik';
  @override
  String get chooseDestination => 'Wybierz cel';
  @override
  String get libraryRoot => 'Katalog główny biblioteki';
  @override
  String moveTitle(String name) => 'Przenieś $name';
  @override
  String headingLevelLabel(int level) => 'Nagłówek $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Nie ma jeszcze szybkiej notatki. Wybierz istniejącą notatkę lub '
      'utwórz — szybka notatka otworzy się tutaj.';
  @override
  String get quickNoteChooseAction => 'Wybierz notatkę…';
  @override
  String get quickNoteCreateAction => 'Utwórz nową notatkę…';
  @override
  String get quickNoteNewTitle => 'Nowa szybka notatka';
  @override
  String get quickNotePickerTitle => 'Wybór szybkiej notatki';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nowy katalog';
  @override
  String get folderPickerEmpty => 'Nie ma jeszcze katalogów';
  @override
  String get folderPickerFilter => 'Filtruj katalogi';
  @override
  String get listFolderTitle => 'Katalog list';
  @override
  String get attachmentsFolderTitle => 'Katalog załączników';

  // Trash (M1).
  @override
  String get trashEmpty => 'Kosz jest pusty';
  @override
  String get trashFilterHint => 'Filtruj według nazwy';
  @override
  String get trashNoMatches => 'Brak wyników';
  @override
  String get trashEmptyAction => 'Opróżnij kosz';
  @override
  String get trashEmptyConfirm =>
      'To trwale usunie wszystko, co jest w koszu, również elementy, '
      'których Niman nie umieścił.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name zostanie trwale usunięte (bez przywracania)';
  @override
  String get trashDeletePermanently => 'Usuń trwale';
  @override
  String get trashActionFailed => 'Nie udało się przywrócić ani usunąć notatki';
  @override
  String get trashEmptyFailed => 'Nie udało się opróżnić kosza';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Otwórz katalog notatek Markdown jako bibliotekę';
  @override
  String get openLibraryExisting => 'Otwórz istniejący';
  @override
  String get openLibraryCreate => 'Utwórz nowy';
  @override
  String get openLibraryCreateTitle => 'Utwórz nową bibliotekę';
  @override
  String get openLibraryFolderName => 'Nazwa katalogu';
  @override
  String get openLibraryChooseFolder => 'Wybierz katalog biblioteki';
  @override
  String get openLibraryNoneInDocuments =>
      'Nie ma tu jeszcze biblioteki: utwórz ją.';
  @override
  String get openLibraryChooseParent =>
      'Wybierz katalog, w którym będzie utworzona biblioteka';
  @override
  String get openLibraryUnsupported =>
      'Ten katalog nie jest obsługiwany. Wybierz katalog w pamięci '
      'urządzenia.';
  @override
  String get indexingTitle => 'Indeksowanie…';
  @override
  String get indexingPartial => 'Indeksowanie trwa: wyniki mogą być niepełne.';
  @override
  String indexingCount(int done, int total) => '$done z $total notatek';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Twoje biblioteki';
  @override
  String get libraryUnreachable => 'Niedostępna';
  @override
  String get libraryOpenedToday => 'Otwarta dziś';
  @override
  String get libraryOpenedYesterday => 'Otwarta wczoraj';
  @override
  String libraryOpenedDaysAgo(int days) => 'Otwarta $days dni temu';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Otwarta ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Otwarta teraz';
  @override
  String get switchLibraryTitle => 'Zmień bibliotekę';
  @override
  String get libraryForget => 'Zapomnij';
  @override
  String libraryForgetTitle(String name) => 'Zapomnieć „$name”?';
  @override
  String get libraryForgetExplained =>
      'Zniknie z tej listy. Katalog, notatki i ustawienia biblioteki '
      'w niej nie zostaną dotknięte, a ponowne otwarcie ją przywróci.';

  @override
  String get libraryForgetOpenExplained =>
      'Ta biblioteka jest teraz otwarta: najpierw zostanie zamknięta, a '
      'potem zniknie z listy. Folder, notatki i ustawienia biblioteki w nim '
      'pozostają nietknięte, a ponowne otwarcie przywróci ją z powrotem.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Udziel dostęp do plików';
  @override
  String get storageAccessNeeded =>
      'Niman nie może czytać Twoich notatek bez „Dostępu do wszystkich '
      'plików”. Udziel go, aby otworzyć bibliotekę.';
  @override
  String get storageAccessExplained =>
      'Niman czyta Twoje notatki jako zwykłe pliki, więc Android musi '
      'udzielić mu dostępu do wszystkich plików. Nic nie jest '
      'wysyłane i tylko katalog biblioteki, który wybierzesz, jest '
      'czytany.';
  @override
  String folderAccessDenied(Object error) =>
      'System nie udzielił dostępu do katalogu: $error';
  @override
  String folderPickFailed(Object error) =>
      'Nie udało się wybrać katalogu: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Ścieżka biblioteki';
  @override
  String get reindexTitle => 'Przeindeksuj teraz';
  @override
  String get reindexDone => 'Przeindeksowanie zakończone';
  @override
  String get reindexFailed => 'Nie udało się ponownie odczytać biblioteki';
  @override
  String get closeLibraryTitle => 'Zamknij bibliotekę';
  @override
  String get exportLogTitle => 'Eksportuj log debugowania';
  @override
  String get exportLogSubtitle =>
      'Zapisz zarejestrowane zdarzenia w wybranym pliku';
  @override
  String get exportLogEmpty => 'Bufor logu debugowania jest pusty';
  @override
  String get quickNoteUnset => 'Nieustawione';
  @override
  String exportLogDone(Object target) =>
      'Log debugowania wyeksportowany do $target';
  @override
  String exportLogFailed(Object error) => 'Eksport nie powiódł się: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Nie znaleziono dokładnego dopasowania całego słowa dla “$term”';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Zamieniono $occurrences wystąpień “$term” w $notes notatkach';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped otwartych notatek pominięto)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Nie znaleziono dokładnego dopasowania całego słowa dla “$term”'
      '${only == null ? '' : ' w $only'}';
  @override
  String get replaceScopeWholeLibrary => 'cała biblioteka';
  @override
  String replaceScopeNote(String note) => 'w $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'w 1 notatce' : 'w $count notatkach';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 notatki nie udało się zapisać)'
      : ' ($count notatek nie udało się zapisać)';

  // About (issue #80).
  @override
  String get versionTitle => 'Wersja';
  @override
  String get changelogTitle => 'Dziennik zmian';
  @override
  String get changelogEmpty => 'Brak wpisów w dzienniku zmian';
  @override
  String get changelogProjectsNotice =>
      'Projekty są intensywnie rozwijane: sposób ich działania może się '
      'jeszcze zmienić w kolejnych aktualizacjach.';

  @override
  String changelogWhatsNew(String version) => 'Nowości w wersji $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historia';
  @override
  String get noteMenuTooltip => 'Działania na notatce';
  @override
  String get historyCurrentVersion => 'Bieżąca wersja';
  @override
  String get historyCurrentSubtitle => 'Notatka w obecnej postaci';
  @override
  String get historyToday => 'Dzisiaj';
  @override
  String get historyYesterday => 'Wczoraj';
  @override
  String get historyReasonSession => 'przed edycją';
  @override
  String get historyReasonInterval => 'podczas edycji';
  @override
  String get historyReasonRestore => 'przed przywróceniem';
  @override
  String get historyReasonSync => 'przed synchronizacją';
  @override
  String get historyReasonReplace => 'przed zamianą';
  @override
  String get historyReasonExternal => 'zmieniona poza Niman';
  @override
  String get historyReasonUnknown => 'odzyskana';
  @override
  String get historySyncBase => 'baza synchronizacji';
  @override
  String get historyEmpty =>
      'Brak wersji. Niman zachowuje jedną, gdy zaczynasz edytować notatkę, '
      'a potem najwyżej jedną co kilka minut podczas pisania.';
  @override
  String historyKept(int kept, int limit) => 'Zachowano $kept z $limit wersji';
  @override
  String get historyBaseKept =>
      'Baza synchronizacji jest zachowywana ponad limit.';
  @override
  String get historyOff =>
      'Historia jest wyłączona dla tej '
      'biblioteki (Ustawienia, Kosz i historia).';
  @override
  String get historyKeepAction => 'Zachowaj tę wersję…';
  @override
  String get historyKeepTitle => 'Zachowaj wersję jako';
  @override
  String historyKeptDone(String name) => 'Zachowano jako "$name"';
  @override
  String get historyReasonKept => 'zachowana ręcznie';
  @override
  String get historyKeptRelease => 'Przestań zachowywać';
  @override
  String get historyCompareTooltip => 'Porównaj dwie wersje';
  @override
  String get historyCompareAction => 'Porównaj';
  @override
  String get historyComparePick => 'Wybierz dwie wersje do porównania';
  @override
  String get historyCompareVersionsSubtitle =>
      'Co zmieniło się od starszej do nowszej wersji';
  @override
  String get historyLoadFailed => 'Nie udało się odczytać historii';
  @override
  String get historyCompareSubtitle => 'W porównaniu z bieżącą wersją';
  @override
  String get historyTabChanges => 'Zmiany';
  @override
  String get historyTabVersion => 'Wersja';
  @override
  String get historyNoChanges => 'Taki sam tekst jak w bieżącej wersji.';
  @override
  String get historyRestoreAction => 'Przywróć tę wersję';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Przywrócić wersję z $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Bieżący tekst zostanie najpierw zapisany w historii, więc zawsze '
      'możesz wrócić.';
  @override
  String get historyRestoreConfirm => 'Przywróć';
  @override
  String historyRestored(String when) => 'Przywrócono wersję z $when';
  @override
  String get historyRestoreFailed => 'Nie udało się przywrócić wersji';
  @override
  String get actionUndo => 'Cofnij';
  @override
  String diffLineRange(int start, int end) => 'Linie $start–$end';
  @override
  String diffLineSingle(int line) => 'Linia $line';
  @override
  String diffUnchanged(int count) => count == 1
      ? '1 niezmieniona linia'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count niezmienione linie'
      : '$count niezmienionych linii';
  @override
  String get historyTakeHunk => 'Przywróć tutaj';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Przywróć 1 zmianę' : 'Przywróć $count zmian';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Wybrane zmiany wracają do tekstu tej wersji. Notatka w obecnej postaci '
      'jest najpierw zachowywana jako wersja, więc możesz to cofnąć.';
  @override
  String get historyNoteChangedReloaded =>
      'Notatka zmieniła się, gdy tu byłeś — porównanie zostało odświeżone.';
  @override
  String get historyVersionsTitle => 'Liczba wersji do zachowania';
  @override
  String get historyVersionsSubtitle => 'Dla każdej notatki';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Brak' : '$count';
  @override
  String get historyIntervalTitle => 'Nowa wersja najwyżej co';
  @override
  String get historyIntervalSubtitle =>
      'Podczas pisania; rozpoczęcie edycji notatki zawsze zachowuje jedną';
  @override
  String get historyIntervalOff => 'Żadne wersje nie są przechowywane';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkrypcja';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Brak';
  @override
  String get transcriptionLanguageTitle => 'Język';
  @override
  String get transcriptionLanguageSubtitle =>
      'Język, w którym mówisz na nagraniach. Wskazanie go jest dokładniejsze '
      'niż wykrywanie.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Jak w aplikacji ($language)';
  @override
  String get transcriptionLanguageDetect => 'Wykrywaj automatycznie';
  @override
  String get transcriptionModelsTitle => 'Modele transkrypcji';
  @override
  String transcriptionModelsUsed(String size) => 'Zajęte: $size';
  @override
  String get transcriptionModelsInstalled => 'Pobrane';
  @override
  String get transcriptionModelsDownloading => 'Pobieranie';
  @override
  String get transcriptionModelsAvailable => 'Dostępne';
  @override
  String get transcriptionModelsFooter =>
      'Modele pozostają w pamięci aplikacji na tym urządzeniu. Nie są '
      'kopiowane do biblioteki ani synchronizowane.';
  @override
  String get transcriptionModelDefault => 'Domyślny';
  @override
  String get transcriptionModelSlow => 'Wolny';
  @override
  String get transcriptionModelHintTiny => 'Najszybszy, najmniej dokładny';
  @override
  String get transcriptionModelHintBase =>
      'Dobry balans szybkości i dokładności';
  @override
  String get transcriptionModelHintSmall =>
      'Dokładniejszy, około 3× wolniejszy';
  @override
  String get transcriptionModelHintMedium =>
      'Bardzo dokładny, wolny na telefonie';
  @override
  String get transcriptionModelHintLarge =>
      'Najdokładniejszy, wymaga dużo pamięci';
  @override
  String transcriptionModelDeleteTitle(String model) => 'Usunąć model $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Zwolni to $size. Model możesz później pobrać ponownie.';
  @override
  String get downloadFailed =>
      'Nie udało się pobrać. Sprawdź połączenie i spróbuj ponownie.';
  @override
  String get actionRetry => 'Spróbuj ponownie';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Utracono połączenie, ponawianie…';
  @override
  String downloadPaused(String progress) => 'Wstrzymano przy $progress';
  @override
  String get actionResume => 'Wznów';
  @override
  String get audioTranscribe => 'Transkrybuj';
  @override
  String get audioTrim => 'Przytnij';
  @override
  String get audioTrimWavOnly => 'Przycinać można tylko klipy WAV';
  @override
  String get audioTrimFailed => 'Nie udało się przyciąć klipu.';
  @override
  String get audioTrimReplaced => 'Zastąpiono. Stary klip jest w koszu.';
  @override
  String get audioTranscriptNote => 'Zapisz transkrypcję jako notatkę';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name już istnieje. Zastąpić?';
  @override
  String get audioTranscriptNoteFailed => 'Nie udało się zapisać notatki.';
  @override
  String get audioTranscribeUnsupported =>
      'Na tym urządzeniu tylko nagrania WAV';
  @override
  String get transcriptionQueued => 'W kolejce';
  @override
  String get transcriptionPreparing => 'Przygotowywanie dźwięku…';
  @override
  String transcriptionRunning(int percent) => 'Transkrypcja… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Pobieranie $model · $percent%';
  @override
  String get transcriptionSaved => 'Transkrypcję dodano do opisu';
  @override
  String get transcriptionNoSpeech => 'Nie rozpoznano mowy w tym nagraniu';
  @override
  String get transcriptionFailed => 'Transkrypcja nie powiodła się';
  @override
  String get transcriptionPickModelTitle => 'Wybierz model';
  @override
  String get transcriptionPickModelBody =>
      'Transkrypcja odbywa się na tym urządzeniu, a nagranie nigdy nie jest '
      'wysyłane. Model pobierasz tylko raz.';
  @override
  String get transcriptionPickModelAction => 'Pobierz i transkrybuj';
  @override
  String get transcriptionModelRecommended => 'Zalecany';
  @override
  String get transcriptionExistingTitle => 'To nagranie ma już opis';
  @override
  String get transcriptionExistingBody =>
      'Zastąpić go transkrypcją czy dodać transkrypcję pod spodem?';
  @override
  String get transcriptionAppend => 'Dodaj pod spodem';
  @override
  String get transcriptionReplace => 'Zastąp';
  @override
  String get settingsSectionSync => 'Synchronizacja';
  @override
  String get syncNotConfigured => 'Nieskonfigurowana dla tej biblioteki';
  @override
  String get syncNeverSynced => 'Jeszcze nie zsynchronizowano';
  @override
  String syncLastSynced(String when) => 'Zsynchronizowano $when';
  @override
  String get syncRunning => 'Synchronizowanie…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteka $library';
  @override
  String get syncUrlLabel => 'Adres katalogu';
  @override
  String get syncUrlRequired => 'Wpisz adres serwera';
  @override
  String get syncUrlHint =>
      'Katalog musi istnieć. Skopiuj adres tak, jak pokazuje go '
      'serwer.';
  @override
  String get syncBackendWebdav => 'Serwer WebDAV';
  @override
  String get syncBackendFolder => 'Folder lokalny';
  @override
  String get syncFolderLabel => 'Folder';
  @override
  String get syncFolderChoose => 'Wybierz folder…';
  @override
  String get syncFolderHint =>
      'Folder na tym urządzeniu, który inne narzędzie utrzymuje '
      'zsynchronizowany — Syncthing, Dropbox, OneDrive, Google Drive. '
      'Biblioteka synchronizuje się z nim jak z serwerem.';
  @override
  String get syncFolderRequired => 'Najpierw wybierz folder';
  @override
  String get syncHttpWarning =>
      'Połączenie nieszyfrowane: w porządku przez VPN lub w '
      'sieci lokalnej.';
  @override
  String get syncUserLabel => 'Użytkownik';
  @override
  String get syncUserHint =>
      'Zostaw puste, jeśli serwer nie wymaga danych logowania.';
  @override
  String get syncPasswordLabel => 'Hasło';
  @override
  String get syncPasswordHint =>
      'Przechowywane w pęku kluczy tego urządzenia, nigdy w '
      'plikach biblioteki.';
  @override
  String get syncPasswordKeepHint =>
      'Zostaw puste, aby zachować zapisane hasło.';
  @override
  String get syncShowPassword => 'Pokaż hasło';
  @override
  String get syncHidePassword => 'Ukryj hasło';
  @override
  String get syncTestAction => 'Testuj połączenie';
  @override
  String get syncTesting => 'Testowanie…';
  @override
  String get syncRetargetWarning =>
      'Po zmianie adresu lub użytkownika następna synchronizacja '
      'zacznie się od nowa jako pierwsza.';
  @override
  String get syncTestOk => 'Połączenie działa';
  @override
  String get syncModeFull => 'Tryb pełny';
  @override
  String get syncModeCompatible => 'Tryb zgodności';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Odczyt, zapis i usuwanie';
  @override
  String get syncCapEtags => 'Odciski plików (ETag)';
  @override
  String get syncCapNoEtags => 'Brak odcisków plików (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Porównuje rozmiar i datę; w razie wątpliwości pobiera '
      'ponownie';
  @override
  String get syncCapGuarded => 'Chroniony zapis';
  @override
  String get syncCapUnguarded => 'Niechroniony zapis';
  @override
  String get syncCapUnguardedDetail =>
      'Sprawdza plik na serwerze tuż przed zapisem';
  @override
  String get syncCapMove => 'Zmiana nazwy bez ponownego wysyłania';
  @override
  String get syncCapNoMove => 'Brak zmiany nazw na serwerze';
  @override
  String get syncCapNoMoveDetail =>
      'Zmiana nazwy staje się usunięciem i nowym wysłaniem';
  @override
  String get syncCompatibleNote =>
      'W trybie zgodności synchronizacja działa tak samo, z '
      'kilkoma dodatkowymi żądaniami.';
  @override
  String get syncTestInvalidUrl => 'Nieprawidłowy adres';
  @override
  String get syncTestInvalidUrlHint =>
      'Wpisz adres http:// lub https:// bez użytkownika i hasła.';
  @override
  String get syncTestOffline => 'Serwer jest nieosiągalny';
  @override
  String get syncTestOfflineHint =>
      'Czy VPN jest włączony? Adres 10.x lub 192.168.x działa '
      'tylko z tej samej sieci.';
  @override
  String get syncTestAuth => 'Użytkownik lub hasło odrzucone';
  @override
  String get syncTestAuthHint => 'Sprawdź je i przetestuj ponownie.';
  @override
  String get syncTestNotFound => 'Katalog nie istnieje';
  @override
  String get syncTestNotFoundHint => 'Utwórz go na serwerze lub popraw adres.';
  @override
  String get syncTestUnsupported => 'To nie jest katalog WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'Serwer odpowiada, ale nie jako WebDAV.';
  @override
  String get syncTestFailed => 'Test się nie powiódł';
  @override
  String get syncSaveFailed =>
      'Nie udało się zapisać ustawień: hasła nie można było tutaj zachować.';
  @override
  String get syncTestCertificate => 'Certyfikat nie jest zaufany';
  @override
  String get syncTestCertificateHint =>
      'Nie można zweryfikować certyfikatu. Zaufaj mu tylko wtedy, gdy jego '
      'odcisk jest zgodny z tym, który pokazuje serwer.';
  @override
  String get syncCertTrustTitle => 'Zaufać temu certyfikatowi?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Nie można zweryfikować certyfikatu dla $host.\n\nOdcisk '
      'SHA-256:\n$fingerprint\n\nZaufaj mu tylko wtedy, gdy to '
      'certyfikat, którego oczekujesz. Niman akceptuje tylko ten jeden '
      'certyfikat dla tego miejsca docelowego i żaden inny.';
  @override
  String get syncCertTrustAction => 'Zaufaj temu certyfikatowi';
  @override
  String get syncCertTrustedTitle => 'Certyfikat zaufany';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Zapomnieć ten certyfikat?';
  @override
  String get syncCertForgetBody =>
      'To miejsce docelowe zostanie ponownie sprawdzone względem magazynu '
      'certyfikatów urządzenia, a certyfikat z podpisem własnym trzeba będzie '
      'potwierdzić jeszcze raz. Nic więcej się nie zmienia.';
  @override
  String get syncCertForgetAction => 'Zapomnij';
  @override
  String get syncNowAction => 'Synchronizuj teraz';
  @override
  String get syncSectionServer => 'Serwer';
  @override
  String get syncServerRow => 'Adres, użytkownik i hasło';
  @override
  String get syncRetestTitle => 'Przetestuj serwer ponownie';
  @override
  String syncProbedAgo(String when) => 'Ostatni test $when';
  @override
  String get syncDisconnectTitle => 'Odłącz tę bibliotekę';
  @override
  String get syncDisconnectSubtitle => 'Pliki zostają tutaj i na serwerze';
  @override
  String get syncDisconnectConfirmTitle => 'Odłączyć synchronizację?';
  @override
  String get syncDisconnectConfirmBody =>
      'Ta biblioteka przestanie się synchronizować na tym '
      'urządzeniu. Żaden plik nie zostanie usunięty ani tutaj, '
      'ani na serwerze. Jeśli połączysz ją ponownie, pierwsza '
      'synchronizacja zacznie się od nowa.';
  @override
  String get syncDisconnectConfirm => 'Odłącz';
  @override
  String get syncFirstTitle => 'Pierwsza synchronizacja';
  @override
  String get syncFirstIntro => 'Porównano bibliotekę z katalogiem na serwerze:';
  @override
  String get syncFirstUpload => 'Do wysłania';
  @override
  String get syncFirstDownload => 'Do pobrania';
  @override
  String get syncFirstBoth => 'Po obu stronach';
  @override
  String get syncFirstBothHint =>
      'Identyczne: bez przesyłania. Różne: do rozwiązania';
  @override
  String get syncFirstNoDelete =>
      'Pierwsza synchronizacja niczego nie usuwa ani tutaj, ani '
      'na serwerze.';
  @override
  String get syncStartAction => 'Rozpocznij';
  @override
  String syncMassTrashTitle(int count) => 'Przenieść pliki do kosza ($count)?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Na serwerze brakuje $count z $total zsynchronizowanych '
      'plików. Zwykle oznacza to błędny adres, niezamontowany '
      'dysk NAS lub katalog opróżniony przez pomyłkę.';
  @override
  String get syncMassTrashHint =>
      'Jeśli naprawdę zostały usunięte na innym urządzeniu, '
      'potwierdź: tutaj trafią do kosza.';
  @override
  String get syncMassTrashConfirm => 'Przenieś do kosza';
  @override
  String syncMassDeleteTitle(int count) => 'Usunąć pliki z serwera ($count)?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Tutaj brakuje $count z $total zsynchronizowanych plików. '
      'Jeśli nie usunięto ich celowo, anuluj i sprawdź katalog '
      'biblioteki.';
  @override
  String get syncMassDeleteConfirm => 'Usuń z serwera';
  @override
  String get syncStageConnecting => 'Łączenie z serwerem…';
  @override
  String get syncStageComparing => 'Porównywanie z serwerem…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synchronizowanie · $done z $total';
  @override
  String get syncStatusWarnings => 'Zsynchronizowano z ostrzeżeniami';
  @override
  String syncConflictsHeader(int count) =>
      'Zmienione tutaj i na serwerze · $count';
  @override
  String get syncConflictHint => 'Żadna wersja nie została zmieniona';
  @override
  String get syncResolveAction => 'Rozwiąż';
  @override
  String syncFailuresHeader(int count) => 'Niezsynchronizowane · $count';
  @override
  String get syncFailuresHint => 'Ponowna próba przy następnej synchronizacji';
  @override
  String get syncAbortAuth => 'Serwer odrzucił hasło';
  @override
  String get syncAbortMissingPassword => 'Brak zapisanego hasła';
  @override
  String get syncAbortOffline => 'Serwer jest nieosiągalny';
  @override
  String get syncAbortRemoteMissing => 'Katalogu na serwerze już nie ma';
  @override
  String get syncAbortUnsupported => 'Serwer nie działa już jako WebDAV';
  @override
  String get syncAbortFailed => 'Synchronizacja się nie powiodła';
  @override
  String get syncAbortNotConfirmed => 'Synchronizacja anulowana';
  @override
  String get syncAbortNothingTouched =>
      'Żaden plik nie został zmieniony. Twoje zmiany zostają '
      'tutaj do następnej udanej synchronizacji.';
  @override
  String syncLastSuccess(String when) => 'Ostatnia udana synchronizacja $when';
  @override
  String get syncNoSuccessYet => 'Jeszcze nie było udanej synchronizacji';
  @override
  String get syncUpdatePasswordAction => 'Zaktualizuj hasło';
  @override
  String get syncRetryAction => 'Spróbuj ponownie';
  @override
  String get syncOpenSettingsAction => 'Ustawienia';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Zsynchronizowano · 1 plik usunięty gdzie indziej jest w '
            'koszu'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Zsynchronizowano · $count pliki usunięte gdzie indziej są '
            'w koszu'
      : 'Zsynchronizowano · $count plików usuniętych gdzie indziej '
            'jest w koszu';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Zsynchronizowano · 1 konflikt do rozwiązania'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Zsynchronizowano · $count konflikty do rozwiązania'
      : 'Zsynchronizowano · $count konfliktów do rozwiązania';
  @override
  String get syncShowAction => 'Pokaż';
  @override
  String get syncConflictTitle => 'Rozwiąż konflikt';
  @override
  String get syncConflictBinary =>
      'To nie jest plik tekstowy: wybierz, którą kopię zachować.';
  @override
  String get syncConflictKeepNote =>
      'Kopia, której nie zachowasz, zostaje w historii notatki.';
  @override
  String get syncKeepLocal => 'Zachowaj z tego urządzenia';
  @override
  String get syncKeepRemote => 'Zachowaj z serwera';
  @override
  String get syncConflictLoadFailed => 'Nie udało się odczytać obu wersji';
  @override
  String get syncResolveFailed => 'Nie udało się rozwiązać konfliktu';
  @override
  String get syncResolved => 'Konflikt rozwiązany';
  @override
  String get syncConflictMoved =>
      'Jedna z wersji zmieniła się w międzyczasie: konflikt wczytano '
      'ponownie, wybierz jeszcze raz.';
  @override
  String get syncSectionWhen => 'Kiedy synchronizować';
  @override
  String get syncAutoTitle => 'Automatycznie';
  @override
  String get syncAutoSubtitle => 'Po zmianach, przy otwarciu i co jakiś czas';
  @override
  String get syncIntervalTitle => 'Sprawdzaj serwer co';
  @override
  String get syncIntervalSubtitle => 'Tylko gdy aplikacja jest otwarta';
  @override
  String get syncIntervalDialogBody =>
      'Aby widzieć zmiany wprowadzone na innych urządzeniach, gdy aplikacja '
      'jest otwarta. Przy „Nigdy” tylko po zmianach i przy otwarciu.';
  @override
  String syncIntervalMinutes(int count) => count == 1
      ? '1 minuta'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count minuty'
      : '$count minut';
  @override
  String get syncIntervalNever => 'Nigdy';
  @override
  String get syncWifiOnlyTitle => 'Tylko Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Przy danych komórkowych synchronizuj tylko ręcznie';
  @override
  String syncPendingChanges(int count) => count == 1
      ? '1 zmiana czeka'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count zmiany czekają'
      : '$count zmian czeka';
  @override
  String syncRetryIn(String wait) => 'ponowna próba za $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Czekanie na Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Czekanie na połączenie';
  @override
  String get syncMobileDataHint =>
      '„Synchronizuj teraz” i tak używa danych komórkowych.';
  @override
  String get syncQueueKeptHint =>
      'Zmiany zostają tutaj, nawet gdy zamkniesz aplikację, i wychodzą same, '
      'gdy serwer odpowie.';
  @override
  String get syncAutoPaused => 'Automatyczna synchronizacja wstrzymana';
  @override
  String get syncPausedAuthHint =>
      'Wznowi się, gdy zaktualizujesz hasło lub zsynchronizujesz ręcznie.';
  @override
  String get syncPausedServerHint =>
      'Wznowi się, gdy poprawisz adres lub zsynchronizujesz ręcznie.';
  @override
  String get syncPausedConfirmHint =>
      '„Synchronizuj teraz” pokaże, co zostałoby usunięte, i najpierw zapyta.';
  @override
  String get syncNeedsConfirmation => 'Czeka na Twoje potwierdzenie';
  @override
  String get syncMergeIntro =>
      'Zmiany, które się nie nakładają, są już scalone; tam, gdzie się '
      'nakładają, wybierz, co zachować.';
  @override
  String get syncMergeClean =>
      'Obie wersje scalają się same: nic się nie nakłada.';
  @override
  String get syncMergeNoBase =>
      'Brak wspólnej wersji do scalenia: wszędzie, gdzie kopie się różnią, '
      'wybierasz ty.';
  @override
  String syncMergeOverlap(int index, int total) => 'Nakładanie $index z $total';
  @override
  String get syncMergeFromLocal => 'Z tego urządzenia';
  @override
  String get syncMergeFromRemote => 'Z serwera';
  @override
  String get syncMergeRemovedLines => 'Usunięte linie';
  @override
  String get syncMergeAbsentLines => 'Brak w tej kopii';
  @override
  String get syncMergeKeepLocal => 'Moje';
  @override
  String get syncMergeKeepRemote => 'Serwera';
  @override
  String get syncMergeKeepBoth => 'Obie';
  @override
  String get syncMergeSave => 'Zapisz scalenie';
  @override
  String get syncMergeKeepWhole => 'Albo zachowaj jedną całą kopię';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Pomiń';
  @override
  String get welcomeNext => 'Dalej';
  @override
  String get welcomeBack => 'Wstecz';
  @override
  String get welcomeStart => 'Zacznij pisać';
  @override
  String get welcomeClose => 'Zamknij';
  @override
  String get welcomeNotesTitle => 'Twoje notatki to pliki';
  @override
  String get welcomeNotesBody =>
      'Jedna notatka to jeden plik .md, w wybranych przez ciebie '
      'katalogach. Bez konta i bez naszego formatu: są twoje także bez '
      'Nimana i synchronizują się z twoim serwerem.';
  @override
  String get welcomeModesTitle => 'Pisz tak, jak lubisz';
  @override
  String get welcomeModesBody =>
      'Zobacz notatkę od razu sformatowaną albo pisz jej Markdown. '
      'Znakami [[ połączysz inną notatkę, a wzory i diagramy rysują się '
      'same.';
  @override
  String get welcomeKindsTitle => 'Notatka może być czymś więcej';
  @override
  String get welcomeKindsBody =>
      'Lista zakupów, tablica, talia fiszek, prezentacja. Zmienia się '
      'tylko widok: plik pozostaje notatką.';
  @override
  String get welcomeWorkTitle => 'Weź się za coś dużego';
  @override
  String get welcomeWorkBody =>
      'Projekt trzyma razem powieść, kurs, pracę dyplomową albo '
      'oprogramowanie. Na tablicy układasz notatki i obrazy i łączysz je '
      'strzałkami.';
  @override
  String get welcomeReadTitle => 'Czytaj i ucz się';
  @override
  String get welcomeReadBody =>
      'Pliki PDF, książki i komiksy otwierają się tam, gdzie je '
      'zostawiono. To, co zaznaczysz, trafia do notatki i może stać się '
      'fiszkami do powtórek.';
  @override
  String get welcomeDaysTitle => 'Trzymaj rękę na pulsie dni';
  @override
  String get welcomeDaysBody =>
      'Zadania z terminami i przypomnieniami, notatka dziennie w '
      'dzienniku, wydarzenia w kalendarzu. Start zbiera to, czego '
      'potrzebujesz dziś.';
  @override
  String get welcomeQuestionTitle => 'Pisałeś już w Markdownie?';
  @override
  String get welcomeQuestionNote =>
      'To ustawia tylko, jak startuje aplikacja. Każdy edytor '
      'możesz włączyć lub wyłączyć w Ustawienia → Edytor w dowolnej '
      'chwili.';
  @override
  String get welcomeAnswerNone => 'Nigdy';
  @override
  String get welcomeAnswerNoneHint =>
      'Edytor na żywo, a źródło Markdown nie jest oferowane, dopóki '
      'go nie włączysz.';
  @override
  String get welcomeAnswerSome => 'Trochę';
  @override
  String get welcomeAnswerSomeHint =>
      'Edytor na żywo otwiera notatki; źródło Markdown jest o jeden '
      'przełącznik dalej.';
  @override
  String get welcomeAnswerFluent => 'Cały czas';
  @override
  String get welcomeAnswerFluentHint =>
      'Źródło Markdown, tak jak aplikacja przychodzi.';
  @override
  String get welcomeTourOffer => 'Pokaż mi aplikację';
  @override
  String get welcomeTourOfferNote =>
      'Zwiedzanie zaczyna się, gdy twoja pierwsza biblioteka jest '
      'otwarta, i wskazuje prawdziwe elementy sterujące.';
  @override
  String get welcomeDeckCommand => 'Co potrafi Niman';
  @override
  String get welcomeTourCommand => 'Obejdź aplikację';
  @override
  String get tourDone => 'Gotowe';
  @override
  String get tourOfferTitle => 'Oprowadzić cię?';
  @override
  String get tourOfferBody =>
      'Kilka kroków przez aplikację, wskazujących prawdziwe '
      'elementy sterujące. Możesz zatrzymać się na dowolnym kroku i '
      'wrócić później z palety poleceń.';
  @override
  String get tourOfferYes => 'Pokaż';
  @override
  String get tourOfferNo => 'Nie teraz';
  @override
  String get tourTreeTitle => 'Twoja biblioteka';
  @override
  String get tourTreeBody =>
      'To katalog, który wybrałeś, katalog po katalogu. Wszystko, '
      'co zrobisz z plikiem poza Nimanem, pojawia się tutaj, gdy '
      'tylko dotrze.';
  @override
  String get tourCreateTitle => 'Utwórz notatkę';
  @override
  String get tourCreateBody =>
      'Notatki, listy, notatki głosowe, szablony, katalogi i szybka '
      'notatka zaczynają się tutaj.';
  @override
  String get tourNoteTitle => 'Jedna notatka naraz';
  @override
  String get tourNoteBody =>
      'Notatka na ekranie; otwarte zostają w kartach powyżej, a '
      'drugi panel może otworzyć się obok w szerokim oknie.';
  @override
  String get tourModesTitle => 'Trzy sposoby pisania';
  @override
  String get tourModesBody =>
      'Pisz źródło Markdown, pisz je tak, jak się czyta, albo je '
      'czytaj — ten przełącznik jest dla notatki, a ustawienie '
      'biblioteki decyduje, co się otwiera.';
  @override
  String get tourToolbarTitle => 'Pasek narzędzi';
  @override
  String get tourToolbarBody =>
      'Formatowanie w linii, w której jesteś, i te same akcje pod '
      'prawym przyciskiem. Każda konstrukcja, którą czyta Niman, '
      'jest w ściądze.';
  @override
  String get tourCheatsheetTitle => 'Każda konstrukcja, obok zapisana';
  @override
  String get tourCheatsheetBody =>
      'To ściąga. Każdy przykład można skopiować, a Wstaw wstawia '
      'go do otwartej notatki.';
  @override
  String get tourCheatsheetOpen => 'Otwórz ją';
  @override
  String get tourDockTitle => 'Konspekt, tagi, historia';
  @override
  String get tourDockBody =>
      'Konspekt notatki, jej tagi i poprzednie wersje, obok. W '
      'telefonie menu notatki otwiera te same trzy.';
  @override
  String get tourLibraryTitle => 'Menu biblioteki';
  @override
  String get tourLibraryBody =>
      'Twoja biblioteka ma swoją nazwę na początku paska. Jej menu '
      'otwiera inną bibliotekę, pokazuje synchronizację, importuje '
      'katalog i zamyka tę.';
  @override
  String get tourPlacesBody =>
      'Start, Notatki, Do zrobienia, Dziennik, Książki, Nauka, Projekty '
      'i Statystyki, każde z własną nazwą. Prawy klik na jednym otwiera '
      'jego menu: otwórz je obok notatek albo ukryj z paska.';
  @override
  String get tourBarBody =>
      'Cztery miejsca, których używasz najczęściej; wybierają je '
      'Ustawienia → Nawigacja. Pozostałe są pod Więcej.';
  @override
  String get tourColumnTitle => 'Kolumna dla każdego miejsca';
  @override
  String get tourColumnBody =>
      'Obok notatek każde miejsce ma własną kolumnę: drzewo Notatek, '
      'widoki Do zrobienia, miesiąc Dziennika, półki Książek, talie '
      'Nauki. Naciśnięcie miejsca, w którym jesteś, pokazuje ją lub '
      'ukrywa.';
  @override
  String get tourSearchBody =>
      'Notatki, zadania, polecenia i ustawienia w jednym wyszukiwaniu: '
      'wpisz, aby przejść do jednego z nich lub go uruchomić.';
  @override
  String get tourCreatePhoneBody =>
      'Plus otwiera arkusz Nowa: notatkę, zadanie, wydarzenie, dzisiejszy '
      'wpis w dzienniku i resztę. Przytrzymany robi to, do czego służy '
      'miejsce.';
  @override
  String get tourMoreBody =>
      'Miejsca, które pasek pomija, potem biblioteka — zmiana, '
      'synchronizacja, import, kosz — i Ustawienia.';
  @override
  String get tourNotePhoneBody =>
      'Notatka na ekranie. Otwarte notatki zostają otwarte: liczba na jej '
      'pasku otwiera ich listę.';
  @override
  String welcomePageOf(int page, int of) => '$page z $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Zaznacz zagnieżdżone pola';
  @override
  String get cascadeChecklistSubtitle =>
      'Zaznaczenie pola zaznacza też te zagnieżdżone pod nim. '
      'Odznaczenie zostawia je bez zmian.';
  @override
  String get linkPreviewTitle => 'Podgląd linków';
  @override
  String get linkPreviewSubtitle =>
      'Najedź kursorem na link w widoku czytania lub przytrzymaj Ctrl (⌘ na '
      'Macu) nad linkiem w edytorze, aby zobaczyć notatkę, do której '
      'prowadzi, na małej karcie. Na ekranie dotykowym przytrzymaj link w '
      'widoku czytania.';
  @override
  String get linkPreviewOpen => 'Otwórz';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Odbuduj indeks';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Czy chodziło o $fix?';
  @override
  String get templateHintNoFix =>
      'Nie proponujemy poprawki — tekst zostaje tak, jak został zapisany.';
  @override
  String get templateHintFixAction => 'Popraw';
  @override
  String get templateHintDismissAction => 'Odrzuć';
  @override
  String templateProblems(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (count == 1) return '1 problem w tym szablonie';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count problemy w tym szablonie';
    }
    return '$count problemów w tym szablonie';
  }
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Nagłówki w $named';
  @override
  String wikilinkBlocksIn(String named) => 'Bloki w $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Nagłówki w całej bibliotece';
  @override
  String get wikilinkBlocksEverywhere => 'Bloki w całej bibliotece';
  @override
  String wikilinkPlacesIn(String named) => 'Miejsca w $named';
  @override
  String get wikilinkThisNote => 'ta notatka';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Żaden nagłówek nie pasuje do „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Żaden blok nie pasuje do „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Żadna notatka nie pasuje do „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Żaden plik nie pasuje do „$query”.';
  @override
  String get wikilinkNoHeading => 'ta notatka nie ma nagłówka o tej nazwie';
  @override
  String get wikilinkNoBlock => 'ta notatka nie ma bloku o tym identyfikatorze';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'żadna notatka w bibliotece nie ma takiego nagłówka';
  @override
  String get wikilinkNoBlockAnywhere =>
      'żadna notatka w bibliotece nie ma bloku o tym identyfikatorze';
  @override
  String get wikilinkNoNote => 'nic w bibliotece nie ma tej nazwy ani aliasu';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Stronę wybiera się, a nie nazywa z listy: wpisz jej numer.';
  @override
  String get wikilinkFooterMove => 'przenieś';
  @override
  String get wikilinkFooterOr => 'lub';
  @override
  String get wikilinkFooterInsert => 'wstaw';
  @override
  String get wikilinkFooterClose => 'zamknij';
  @override
  String get suggesterPageHint => 'wpisz numer';
  @override
  String get suggesterChapterHint => 'wskaż plik w książce';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'otwarte nawiasy klamrowe bez zamknięcia: nic nie zamyka tego symbolu '
      'zastępczego';
  @override
  String get templateProblemEmptyPlaceholder =>
      'pusty symbol zastępczy: między nawiasami nie ma nazwy';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'nieznany symbol zastępczy „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” nie ma etykiety: o nic nie pyta, a symbol zastępczy zostaje na '
      'miejscu';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” nie ma nazwy: nic nie liczy, a symbol zastępczy zostaje na '
      'miejscu';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” nie przyjmuje filtrów: kursor nie zostaje umieszczony, a symbol '
      'zastępczy zostaje na miejscu';
  @override
  String get templateProblemUnclosedQuote =>
      'niezamknięty cudzysłów w formacie daty: wszystko po nim jest czytane '
      'jak '
      'zwykły tekst';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'nieznany token daty „$token”';
  @override
  String get templateProblemEmptyFilter => 'pusty filtr: po „|” nie ma nazwy';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” przesuwa datę: przesunięcie przyjmują tylko $formats, i tylko '
      'przed każdym innym filtrem';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” to nie przesunięcie daty: przesunięcie to liczba i jednostka, '
      'jak „+7d” lub „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” przyciąga do $units, a nie do „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” potrzebuje liczby jako szerokości, a „$argument” nią nie jest';
  @override
  String templateProblemUnknownFilter(String name) => 'nieznany filtr „$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Pełny ekran';
  @override
  String get commandInsertDiagram => 'Wstaw diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Wszystkie rodzaje ($count)';

  @override
  String get diagramCommonKinds => 'Popularne rodzaje';

  @override
  String diagramOpensBuilder(String kind) => '$kind, otwiera kreator';

  @override
  String diagramInsertsStarter(String kind) =>
      '$kind, wstawia szablon startowy';

  @override
  String get diagramKindFlowchart => 'Schemat blokowy';

  @override
  String get diagramHintFlowchart => 'Kroki i decyzje';

  @override
  String get diagramKindSequence => 'Diagram sekwencji';

  @override
  String get diagramHintSequence => 'Wiadomości po kolei';

  @override
  String get diagramKindPie => 'Wykres kołowy';

  @override
  String get diagramHintPie => 'Udziały w całości';

  @override
  String get diagramKindGantt => 'Wykres Gantta';

  @override
  String get diagramHintGantt => 'Zadania w czasie';

  @override
  String get diagramKindMindMap => 'Mapa myśli';

  @override
  String get diagramHintMindMap => 'Pomysły wokół korzenia';

  @override
  String get diagramKindTimeline => 'Oś czasu';

  @override
  String get diagramHintTimeline => 'Zdarzenia po kolei';

  @override
  String get diagramKindClass => 'Diagram klas';

  @override
  String get diagramHintClass => 'Typy i relacje';

  @override
  String get diagramKindState => 'Diagram stanów';

  @override
  String get diagramHintState => 'Stany i przejścia';

  @override
  String get diagramKindEr => 'Diagram ER';

  @override
  String get diagramHintEr => 'Encje i relacje';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Ludzie i systemy';

  @override
  String get diagramKindRequirement => 'Wymagania';

  @override
  String get diagramHintRequirement => 'Potrzeby i ich spełnienie';

  @override
  String get diagramKindJourney => 'Ścieżka użytkownika';

  @override
  String get diagramHintJourney => 'Jak przebiegło zadanie';

  @override
  String get diagramKindGitGraph => 'Graf Git';

  @override
  String get diagramHintGitGraph => 'Gałęzie i commity';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Karty w kolumnach';

  @override
  String get diagramKindQuadrant => 'Kwadrant';

  @override
  String get diagramHintQuadrant => 'Punkty na dwóch osiach';

  @override
  String get diagramKindXyChart => 'Wykres XY';

  @override
  String get diagramHintXyChart => 'Słupki i linie';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Przepływy między węzłami';

  @override
  String get diagramKindBlock => 'Bloki';

  @override
  String get diagramHintBlock => 'Bloki na siatce';

  @override
  String get diagramKindPacket => 'Pakiet';

  @override
  String get diagramHintPacket => 'Pola według bitów';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Krzywe na osiach';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Drzewo jako pola';

  @override
  String get diagramKindArchitecture => 'Architektura';

  @override
  String get diagramHintArchitecture => 'Usługi i połączenia';

  @override
  String get commandExpandSelection => 'Rozszerz zaznaczenie';

  @override
  String get commandShrinkSelection => 'Zawęź zaznaczenie';

  @override
  String get commandGoToHeading => 'Przejdź do nagłówka';

  @override
  String get commandGoToLine => 'Przejdź do wiersza';

  @override
  String get commandNextHeading => 'Następny nagłówek';

  @override
  String get commandPreviousHeading => 'Poprzedni nagłówek';

  @override
  String get commandToggleFold => 'Zwiń lub rozwiń';

  @override
  String get commandFoldAll => 'Zwiń wszystko';

  @override
  String get commandUnfoldAll => 'Rozwiń wszystko';

  @override
  String goToLineHint(int line, int lines) =>
      'Wiersz $line z $lines. Wpisz numer wiersza lub wiersz:kolumna.';

  @override
  String get commandInsertTemplate => 'Wstaw szablon';
  @override
  String get commandInsertColumns => 'Wstaw kolumny';

  @override
  String get commandInsertEisenhower => 'Wstaw macierz Eisenhowera';

  @override
  String get eisenhowerMatrix => 'Macierz Eisenhowera';

  @override
  String get commandInsertMindMap => 'Wstaw mapę myśli';

  @override
  String get commandConvertListToMindMap => 'Przekształć listę w mapę myśli';
  @override
  String get commandMoveLineUp => 'Przenieś wiersz w górę';
  @override
  String get commandMoveLineDown => 'Przenieś wiersz w dół';
  @override
  String get commandDuplicateLineUp => 'Powiel wiersz w górę';
  @override
  String get commandDuplicateLineDown => 'Powiel wiersz w dół';
  @override
  String get commandDeleteLine => 'Usuń wiersz';
  @override
  String get commandInsertLineBelow => 'Wstaw wiersz poniżej';
  @override
  String get commandInsertLineAbove => 'Wstaw wiersz powyżej';
  @override
  String get commandSelectLine => 'Zaznacz wiersz';

  @override
  String get commandFormatTable => 'Formatuj tabelę';
  @override
  String get commandGoToMatchingBracket => 'Przejdź do pasującego nawiasu';
  @override
  String get commandToggleComment => 'Przełącz komentarz';
  @override
  String get commandJoinLines => 'Połącz wiersze';
  @override
  String get commandUpperCase => 'Zamień na wielkie litery';
  @override
  String get commandLowerCase => 'Zamień na małe litery';
  @override
  String get commandTitleCase => 'Zamień na wielkie litery w wyrazach';
  @override
  String get commandSortLinesAscending => 'Sortuj wiersze rosnąco';
  @override
  String get commandSortLinesDescending => 'Sortuj wiersze malejąco';
  @override
  String get toolMindMapSubtitle => 'Zastępuje listę pod kursorem mapą myśli';

  @override
  String get toolMindMapNeedsList => 'Kursor nie znajduje się na liście';

  @override
  String get toolEisenhowerSubtitle => 'Siatka pilnych i ważnych zadań';

  @override
  String get eisenhowerUrgent => 'Pilne';

  @override
  String get eisenhowerNotUrgent => 'Niepilne';

  @override
  String get eisenhowerImportant => 'Ważne';

  @override
  String get eisenhowerNotImportant => 'Nieważne';

  @override
  String get toolNeedsEditor => 'Notatka nie jest otwarta w edytorze';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Rozpoznawanie tekstu';

  @override
  String get ocrIntro =>
      'Odczytuje tekst zeskanowanych plików PDF i obrazów do '
      'notatki obok nich. Wszystko działa na tym urządzeniu: silnik '
      'i każdy język pobierane są raz, gdy są potrzebne po raz '
      'pierwszy.';

  @override
  String get ocrEngineTitle => 'Silnik';

  @override
  String get ocrEngineSystem => 'Biblioteka systemowa';

  @override
  String get ocrEngineBundled => 'Wbudowany w aplikację';

  @override
  String get ocrEngineUnavailable => 'Brak silnika dla tego urządzenia';

  @override
  String get ocrEngineDeleteTitle => 'Usunąć silnik?';

  @override
  String get ocrQualityTitle => 'Jakość';

  @override
  String get ocrQualityFast => 'Szybka';

  @override
  String get ocrQualityBest => 'Najlepsza';

  @override
  String get ocrQualityHint =>
      'Szybka: 1–4 MB na język, sprawna na każdym urządzeniu. '
      'Najlepsza: 10–15 MB na język, lepsza przy trudnych skanach, '
      'dwa–trzy razy wolniejsza. Każda jakość ma własne języki.';

  @override
  String get ocrLanguageTitle => 'Domyślny język';

  @override
  String get ocrAlsoTitle => 'Drugi język';

  @override
  String get ocrAlsoSubtitle => 'Dla stron, na których mieszają się dwa języki';

  @override
  String get ocrAlsoNone => 'Brak';

  @override
  String ocrOnDevice(String size) => 'Na tym urządzeniu · $size';

  @override
  String get ocrOtherLanguages => 'Inne języki';

  @override
  String ocrSearchLanguages(int count) => 'Szukaj wśród $count języków';

  @override
  String get ocrLanguageDefault => 'Domyślny';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Usunąć $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Zwolni to $size. Plik zostanie pobrany ponownie, gdy '
      'rozpoznawanie tekstu będzie go potrzebować.';

  @override
  String get ocrRecognizeAction => 'Rozpoznaj tekst';

  @override
  String get ocrPagesTitle => 'Strony';

  @override
  String ocrPagesAll(int count) => 'Wszystkie ($count)';

  @override
  String ocrPagesThis(int page) => 'Ta strona ($page)';

  @override
  String get ocrPagesFrom => 'Od';

  @override
  String get ocrPagesTo => 'do';

  @override
  String get ocrSavedAs => 'Zapisane jako';

  @override
  String get ocrSavedAsHint =>
      'Notatka obok pliku, jedna sekcja na stronę. Wyszukiwanie '
      'znajdzie ją jak każdą notatkę.';

  @override
  String get ocrPdfHasText =>
      'Ten PDF zawiera już tekst: być może nie trzeba go rozpoznawać.';

  @override
  String ocrNeedsDownload(String size) => 'Najpierw pobieranie: $size';

  @override
  String get ocrNeedsDownloadHint => 'Tylko raz: potem działa offline.';

  @override
  String get ocrDownloadAndRecognize => 'Pobierz i rozpoznaj';

  @override
  String ocrRecognizing(int page, int total) =>
      'Rozpoznawanie s. $page z $total';

  @override
  String get ocrPreparing => 'Pobieranie tego, czego potrzebuje rozpoznawanie…';

  @override
  String ocrRecognized(int words) => 'Tekst rozpoznany · słów: $words';

  @override
  String get ocrOpenText => 'Otwórz tekst';

  @override
  String get ocrFailed => 'Rozpoznawanie tekstu nie powiodło się';

  @override
  String get commandNeedOcrFile => 'Wymaga pliku PDF lub obrazu na ekranie';

  @override
  String get ocrTextTitle => 'Tekst';

  @override
  String get ocrScanTitle => 'Skan';

  @override
  String get ocrOpenAsNote => 'Otwórz jako notatkę';

  @override
  String get ocrShowText => 'Pokaż tekst';

  @override
  String get ocrHideText => 'Ukryj tekst';

  @override
  String get ocrCopyText => 'Kopiuj';
  @override
  String get ocrAreaTitle => 'Rozpoznany tekst';
  @override
  String get ocrAreaAction => 'Tekst obszaru';
  @override
  String get ocrAreaNothing => 'Nie znaleziono tekstu.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: wiersze bez miejsca na skanie: $lines. Adnotacje '
      'odnoszą się tam do całej strony.';

  @override
  String ocrRecognizeAgain(int page) => 'Rozpoznaj ponownie s. $page';

  @override
  String get captureWebPage => 'Zapisz stronę internetową';

  @override
  String get capturePageField => 'Strona';

  @override
  String get captureFromClipboard => 'Pobrano ze schowka.';

  @override
  String get captureInvalidUrl =>
      'Adres internetowy zaczyna się od http:// lub https://.';

  @override
  String get captureRead => 'Wczytaj';

  @override
  String get captureDownloading => 'Pobieranie…';

  @override
  String captureDownloaded(String size) => 'Pobrano · $size';

  @override
  String captureFewWords(int words) => 'Znaleziono tylko słów: $words';

  @override
  String get captureRunningBrowser => 'Uruchamianie strony w przeglądarce…';

  @override
  String get captureBrowserPrivacy =>
      'Przeglądarka działa w ukryciu, z własnym profilem usuwanym potem: '
      'Twoja przeglądarka i jej logowania pozostają nietknięte.';

  @override
  String get captureReadInBrowser =>
      'Wczytano po uruchomieniu strony w przeglądarce';

  @override
  String get captureNoArticle =>
      'Nie znaleziono artykułu: notatka zachowa tytuł, opis i link.';

  @override
  String get captureTitleField => 'Tytuł';

  @override
  String get captureFolderField => 'Folder';

  @override
  String get captureAddTag => 'Dodaj tag';

  @override
  String get capturePreview => 'Podgląd';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      'Słów: $words · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Pobierz obrazy ($count) do $folder/';

  @override
  String get captureRemoved => 'Usunięto';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Skrypty: $scripts, style: $styles';

  @override
  String get captureRemovedMenu => 'Menu nawigacji';

  @override
  String get captureRemovedBanner => 'Baner o ciasteczkach';

  @override
  String captureRemovedAround(int words) => 'Reszta strony · słów: $words';

  @override
  String get captureSaveNote => 'Zapisz notatkę';

  @override
  String get captureSaving => 'Zapisywanie…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman nie mógł odczytać tej strony: pokazuje ona tekst dopiero po '
      'zalogowaniu lub po skrypcie, którego nie udało się uruchomić. [Otwórz '
      'link](<$url>), aby ją przeczytać.';

  @override
  String get captureFailScheme => 'Zapisać można tylko strony http i https.';

  @override
  String get captureFailRedirects => 'Strona przekierowuje zbyt wiele razy.';

  @override
  String get captureFailTimeout => 'Strona nie odpowiedziała na czas.';

  @override
  String get captureFailTooLarge => 'Strona przekracza 10 MB.';

  @override
  String get captureFailNotHtml =>
      'To nie jest strona internetowa: plik, PDF lub obraz.';

  @override
  String captureFailStatus(String code) =>
      'Witryna odpowiedziała błędem ($code).';

  @override
  String get captureFailNetwork =>
      'Nie udało się połączyć ze stroną: sprawdź połączenie.';

  @override
  String get captureDropHint => 'Upuść, aby zapisać tę stronę';

  @override
  String get captureDropDetail => 'Otworzy się z nią okno zapisu.';

  @override
  String get captureSaveToNiman => 'Zapisz w Niman';

  @override
  String get captureBackgroundHint =>
      'Wrócisz do przeglądarki; powiadomienie da znać, gdy notatka będzie '
      'gotowa.';

  @override
  String get captureAppendToNote => 'Dołącz do notatki';

  @override
  String get captureAppend => 'Dołącz';

  @override
  String captureReadingHost(String host) => 'Wczytywanie $host…';

  @override
  String captureSavedTitle(String title) => 'Zapisano: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · słów: $words · obrazów: $images';

  @override
  String get captureSavedUnreadable => 'Zapisano bez artykułu';

  @override
  String captureUnreadableBody(String host) =>
      'Nie udało się odczytać $host: zachowano tytuł, opis i link';

  @override
  String captureQuoteAdded(String note) => 'Cytat dodano do $note';

  @override
  String captureQuoteFrom(String title) => 'z „$title”';

  @override
  String captureFailedTitle(String host) => 'Nie udało się zapisać $host';

  @override
  String get captureShowFolder => 'Pokaż folder';

  @override
  String get captureOpen => 'Otwórz';

  @override
  String get captureQuote => 'Cytat';

  @override
  String captureNewNoteIn(String folder) => 'Nowa notatka w $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Pobierz obrazy do $folder/';

  @override
  String get highlightAction => 'Zaznacz';

  @override
  String get highlightMark => 'Zaznaczenie';
  @override
  String get gatherHighlightsAction => 'Zbierz wyróżnienia';
  @override
  String get gatherHighlightsEmpty =>
      'Nic jeszcze nie zostało wyróżnione ani opatrzone notatką.';
  @override
  String get gatherHighlightsKeep => 'Zachowaj w notatce z adnotacjami';
  @override
  String get gatherHighlightsKept => 'Zachowano w notatce z adnotacjami.';
  @override
  String get gatherHighlightsHeading => 'Wyróżnienia';

  @override
  String get highlightRemove => 'Usuń zaznaczenie';

  @override
  String get highlightFailed => 'Nie udało się zapisać zaznaczenia';

  @override
  String get highlightYellow => 'Żółty';

  @override
  String get highlightGreen => 'Zielony';

  @override
  String get highlightBlue => 'Niebieski';

  @override
  String get highlightPink => 'Różowy';

  @override
  String get selectionListen => 'Słuchaj';

  @override
  String get highlightInYellow => 'Zaznacz na żółto';

  @override
  String get highlightInGreen => 'Zaznacz na zielono';

  @override
  String get highlightInBlue => 'Zaznacz na niebiesko';

  @override
  String get highlightInPink => 'Zaznacz na różowo';

  @override
  String get otherApps => 'Inne aplikacje';

  @override
  String otherAppsCount(int count) =>
      'Tłumacze, asystenci, wyszukiwanie · $count';

  @override
  String get otherAppsPinned => 'Przypięte';

  @override
  String get otherAppsAll => 'Wszystkie';

  @override
  String get otherAppsPinHint =>
      'Pinezka umieszcza aplikację na pierwszym arkuszu, nad „Innymi '
      'aplikacjami”.';

  @override
  String otherAppsFailed(String app) =>
      'Aplikacja $app nie mogła przyjąć tekstu';

  @override
  String get otherAppsBack => 'Wróć do Więcej';

  @override
  String get highlightCopy => 'Kopiuj';

  @override
  String get pasteAsMarkdown => 'Wklej jako Markdown';

  @override
  String get pastedAsTable => 'Wklejono jako tabelę';

  @override
  String get pastedAsLink => 'Wklejono jako link';

  @override
  String get pasteAsText => 'Wklej jako tekst';

  @override
  String attachFailed(String name) => 'Nie udało się dołączyć $name';

  @override
  String get pastedAsMarkdown => 'Wklejono jako Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Wklejono jako Markdown · z linkiem do $host';

  @override
  String get settingsAreaNavigation => 'Nawigacja';

  @override
  String get navigationIntro =>
      'Przeciągnij miejsce tam, gdzie chcesz; ukryte zostaje w palecie '
      'poleceń. Na komputerze kolumna po lewej pokazuje wszystkie poza '
      'ukrytymi, w tej kolejności.';

  @override
  String get navigationScopeLibrary => 'Ta biblioteka';

  @override
  String get navigationScopeDevice => 'Tylko na tym urządzeniu';

  @override
  String get tabMore => 'Więcej';
  @override
  String get navigationPhoneBar => 'Pasek telefonu';
  @override
  String get navigationSectionBar => 'Na pasku';
  @override
  String get navigationSectionMore => 'W sekcji „Więcej”';
  @override
  String get navigationSectionHidden => 'Ukryte';
  @override
  String get navigationNothingHidden => 'Nic nie jest ukryte';
  @override
  String get navigationMoveToBar => 'Przenieś na pasek';
  @override
  String get navigationMoveUnderMore => 'Przenieś do „Więcej”';
  @override
  String get navigationBarFull =>
      'Na pasku mieszczą się cztery miejsca: najpierw zdejmij jedno';
  @override
  String get navigationLastInBar => 'Jedno miejsce zawsze zostaje na pasku';
  @override
  String navigationNotInBar(String place) => '$place nie może być na pasku';
  @override
  String backToPlace(String place) => 'wróć do: $place';
  @override
  String get morePlaces => 'Miejsca';
  @override
  String get moreImportConvert => 'Importuj i konwertuj';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konfliktów';
  @override
  String get navigationAlwaysShown => 'Zawsze widoczne';
  @override
  String get featuresTitle => 'Funkcje';
  @override
  String get featureOffInFeatures => 'Wyłączone w Funkcjach';
  @override
  String get featureOffInLibrary => 'Wyłączone w tej bibliotece';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Wyłączone w tej bibliotece: $feature';
  @override
  String get featureNameSearch => 'Wyszukiwanie';
  @override
  String get featureNameQuickNote => 'Szybka notatka';
  @override
  String get featureNameTemplates => 'Szablony';
  @override
  String get featureNameCapture => 'Zapisywanie stron internetowych';
  @override
  String get featureNameTodo => 'Zadania i przypomnienia';
  @override
  String get featureNameJournal => 'Dziennik';
  @override
  String get featureNameCalendar => 'Kalendarz';
  @override
  String get featureNameLists => 'Listy';
  @override
  String get featureNameShopping => 'Listy zakupów';
  @override
  String get featureNameAudio => 'Notatki głosowe';
  @override
  String get featureNameTranscription => 'Transkrypcja';
  @override
  String get featureNameSlides => 'Prezentacje';
  @override
  String get featureNameFlashcards => 'Fiszki i nauka';
  @override
  String get featureNameReaders => 'Czytniki PDF, EPUB i komiksów';
  @override
  String get featureNameAnnotations => 'Adnotacje';
  @override
  String get featureNameOcr => 'Rozpoznawanie tekstu';
  @override
  String get featureNameHome => 'Start';
  @override
  String get featureNameWidgets => 'Widżety ekranu głównego';
  @override
  String get featuresDescription =>
      'Z czego korzysta ta biblioteka. Wyłączenie niczego nie usuwa z twoich '
      'plików.';
  @override
  String get featuresPresetLabel => 'Ustawienie';
  @override
  String get featurePresetEverything => 'Wszystko';
  @override
  String get featurePresetWriting => 'Pisanie';
  @override
  String get featurePresetNotesOnly => 'Tylko notatki';
  @override
  String get featurePresetTasks => 'Zadania i dziennik';
  @override
  String get featurePresetCustom => 'Własne';
  @override
  String get featurePresetEverythingHint => 'cała aplikacja';
  @override
  String get featurePresetWritingHint =>
      'notatki, wyszukiwanie, szablony, czytniki';
  @override
  String get featurePresetNotesOnlyHint => 'notatki, wyszukiwanie, linki';
  @override
  String get featurePresetTasksHint => 'zadania, dziennik, kalendarz, Start';
  @override
  String get featuresSectionFinding => 'Szukanie i pisanie';
  @override
  String get featuresSectionPlanning => 'Planowanie';
  @override
  String get featuresSectionKinds => 'Rodzaje notatek';
  @override
  String get featuresSectionReading => 'Czytanie';
  @override
  String get featuresSectionAround => 'Wokół aplikacji';
  @override
  String featureNeeds(String feature) => 'Wymaga: $feature';
  @override
  String get featureAboutSearch => 'Znajduje słowa we wszystkich notatkach';
  @override
  String get featureAboutQuickNote => 'Jedna notatka zawsze pod ręką';
  @override
  String get featureAboutTemplates =>
      'Nowe notatki, które od razu są wypełnione';
  @override
  String get featureAboutCapture =>
      'Zapisuje strony internetowe i cytaty jako notatki';
  @override
  String get featureAboutTodo =>
      'Rzeczy do zrobienia w todo.txt, z przypomnieniami';
  @override
  String get featureAboutJournal => 'Jedna notatka dziennie';
  @override
  String get featureAboutCalendar =>
      'Wydarzenia w calendar.txt, z przypomnieniami';
  @override
  String get featureAboutLists => 'Notatki z pozycjami do odhaczania';
  @override
  String get featureAboutShopping => 'Co kupić i ile';
  @override
  String get featureAboutAudio => 'Nagrania głosowe w notatce';
  @override
  String get featureAboutTranscription => 'Zamienia nagrania głosowe na tekst';
  @override
  String get featureAboutSlides => 'Notatki pokazywane jako prezentacja';
  @override
  String get featureAboutFlashcards =>
      'Fiszki z pytaniem i odpowiedzią, do nauki na pamięć';
  @override
  String get featureAboutKanban =>
      'Karty, które przechodzą z kolumny do kolumny wraz z postępem pracy';
  @override
  String get featureAboutReaders =>
      'Otwiera pliki PDF, książki i komiksy w Nimanie';
  @override
  String get featureAboutAnnotations =>
      'Wyróżnienia i komentarze do tego, co czytasz';
  @override
  String get featureAboutCatalogs =>
      'Znajduje i pobiera książki z katalogów internetowych';
  @override
  String get featureAboutOcr => 'Odczytuje tekst z obrazów i skanów';
  @override
  String get featureAboutHome =>
      'Strona startowa z wybranymi przez ciebie kafelkami';
  @override
  String get featureAboutWidgets =>
      'Twoje zadania i notatki na ekranie głównym telefonu';
  @override
  String get featureOffSearch =>
      'Wyłączone: brak ekranu i poleceń wyszukiwania';
  @override
  String get featureOffQuickNote =>
      'Wyłączone: udostępniony tekst trafia do: Importuj';
  @override
  String get featureOffTemplates =>
      'Wyłączone: nowe notatki i wpisy dziennika zaczynają się od domyślnej '
      'treści';
  @override
  String get featureOffCapture =>
      'Wyłączone: brak zapisywania stron; linki pozostają zwykłymi linkami';
  @override
  String get featureOffTodo =>
      'Wyłączone: todo.txt pozostaje zwykłym plikiem; brak przypomnień';
  @override
  String get featureOffJournal =>
      'Wyłączone: wpisy pozostają zwykłymi notatkami';
  @override
  String get featureOffCalendar =>
      'Wyłączone: calendar.txt pozostaje zwykłym plikiem; brak przypomnień o '
      'wydarzeniach';
  @override
  String get featureOffKind => 'Wyłączone: otwierają się jako zwykłe notatki';
  @override
  String get featureOffTranscription =>
      'Wyłączone: brak akcji transkrypcji; notatki głosowe nadal można '
      'nagrywać i odtwarzać';
  @override
  String get featureOffReaders =>
      'Wyłączone: otwierają się w aplikacji systemowej';
  @override
  String get featureOffAnnotations =>
      'Wyłączone: brak zaznaczeń i oznaczeń; już utworzone notatki zostają';
  @override
  String get featureOffOcr =>
      'Wyłączone: brak skanowania; już odczytany tekst zostaje';
  @override
  String get featureOffHome => 'Wyłączone: brak ekranu i kafelków Start';
  @override
  String get featureOffWidgets =>
      'Wyłączone: widżety pokazują, że to jest wyłączone';
  @override
  String get featuresIntroTitle => 'Wybierz, z czego korzysta ta biblioteka';
  @override
  String get featuresIntroBody =>
      'Niman pozwala teraz wybrać, z czego korzysta ta biblioteka. Wszystko '
      'jest włączone; wyłącz to, czego nie potrzebujesz. Możesz to zmienić '
      'później w: Ustawienia → Funkcje.';
  @override
  String get featuresIntroDone => 'Gotowe';
  @override
  String get featuresCreatedTitle => 'Do czego służy ta biblioteka?';
  @override
  String get featuresCreatedBody =>
      'Wybierz punkt wyjścia. Ustawia on tylko przełączniki poniżej; każdy z '
      'nich możesz zmienić, teraz lub później w: Ustawienia → Funkcje.';
  @override
  String get featuresShowIntroTitle => 'Pokaż to wprowadzenie ponownie';
  @override
  String get featuresShowIntroBody =>
      'Karta, która wyjaśnia ten ekran. Nie zmienia żadnego przełącznika.';
  @override
  String get featuresShowIntroAction => 'Pokaż';
  @override
  String featuresRemindersCancelled(int count) =>
      'Anulowane przypomnienia: $count';
  @override
  String get navigationStart => 'Otwiera się na';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden jest ukryte: aplikacja otwiera się na $start.';

  @override
  String get newSlidesTitle => 'Nowa prezentacja';

  @override
  String get newSlidesDefault => 'Moja prezentacja';

  @override
  String get showSlidesTooltip => 'Pokaż slajdy';

  @override
  String get slidesPresent => 'Prezentuj';

  @override
  String get slidesPresenterView => 'Widok prezentera';

  @override
  String get slidesMarkdownPreview => 'Podgląd Markdown';

  @override
  String get slidesExportPdf => 'Eksportuj slajdy jako PDF';

  @override
  String get slidesSpeakerNotes => 'Notatki prelegenta';

  @override
  String get slidesOverview => 'Przegląd';

  @override
  String get slidesNotes => 'Notatki';

  @override
  String get slidesExit => 'Zakończ';

  @override
  String get slidesPrevious => 'Poprzedni';

  @override
  String get slidesNext => 'Następny';

  @override
  String get slidesNow => 'Teraz';

  @override
  String get slidesElapsed => 'Upłynęło';

  @override
  String get slidesSlideOnly => 'Tylko slajd';

  @override
  String get slidesPause => 'Wstrzymaj';

  @override
  String get slidesRestart => 'Zacznij od nowa';

  @override
  String get slidesSwipeToExit => 'Przesuń w dół, aby zakończyć';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Wymaga otwartej prezentacji';

  @override
  String get slidesTemplateSecond => 'Drugi slajd';

  @override
  String get slidesTemplatePoint => 'Punkt';

  @override
  String get slidesTemplateNote => 'co tu powiedzieć — widzisz to tylko ty.';

  @override
  String get tabHome => 'Start';

  @override
  String get homeTileActions => 'Akcje';

  @override
  String get homeTileJournalToday => 'Dzisiejszy dziennik';

  @override
  String get homeTileTasksDue => 'Zadania do zrobienia';

  @override
  String get homeTileRecent => 'Ostatnio zmienione';
  @override
  String get homeTileContinueReading => 'Kontynuuj czytanie';

  @override
  String get homeTilePinned => 'Przypięte';

  @override
  String get homeTileJournalCalendar => 'Kalendarz dziennika';

  @override
  String get homeTileTopTags => 'Najczęstsze tagi';

  @override
  String get homeTileRandomNote => 'Losowa notatka';

  @override
  String get homeTileSearch => 'Zapisane wyszukiwanie';

  @override
  String get homeJournalEmpty => 'Dziś jeszcze nic nie napisano.';

  @override
  String get homeJournalWrite => 'Napisz dzisiejszy wpis';

  @override
  String get homeTasksEmpty => 'Brak otwartych zadań.';
  @override
  String get homeTileEventsToday => 'Dzisiejsze wydarzenia';
  @override
  String get homeEventsEmpty => 'Brak wydarzeń na dziś';

  @override
  String get homeNotesEmpty => 'Brak notatek.';
  @override
  String get homeReadingEmpty =>
      'Nie rozpoczęto jeszcze żadnej książki, komiksu ani PDF-a.';

  @override
  String get homePinnedEmpty => 'Przypnij notatkę, a pojawi się tutaj.';

  @override
  String get homeTagsEmpty => 'Brak tagów.';

  @override
  String get homeSearchEmpty => 'Brak wyników.';

  @override
  String get homeSearchNoQuery => 'Brak zapytania.';

  @override
  String get homeRandomAnother => 'Inna';

  @override
  String get homeEdit => 'Edytuj start';

  @override
  String get homeEditDone => 'Gotowe';

  @override
  String get homeReset => 'Przywróć';

  @override
  String get homeResetTitle => 'Przywrócić start?';

  @override
  String get homeResetBody => 'Wszystkie kafelki wracają do domyślnego startu.';

  @override
  String get homeUseLibraryTitle => 'Użyć startu biblioteki?';

  @override
  String get homeUseLibraryBody =>
      'Własny start tego urządzenia zostanie odrzucony, a tu znów pojawi się '
      'start biblioteki.';

  @override
  String get homeUseLibraryConfirm => 'Odrzuć';

  @override
  String get homeAddTiles => 'Dodaj kafelki';

  @override
  String get homeHiddenTiles => 'Ukryte';

  @override
  String get homeTileOnHome => 'Na starcie';

  @override
  String get homeTileHide => 'Ukryj';

  @override
  String get homeTileShow => 'Pokaż';

  @override
  String get homeTileMove => 'Przenieś i zmień rozmiar';

  @override
  String get homeMoveLeft => 'Przesuń w lewo';

  @override
  String get homeMoveRight => 'Przesuń w prawo';

  @override
  String get homeMoveUp => 'Przesuń w górę';

  @override
  String get homeMoveDown => 'Przesuń w dół';

  @override
  String get homeWider => 'Szerszy';

  @override
  String get homeNarrower => 'Węższy';

  @override
  String get homeTaller => 'Wyższy';

  @override
  String get homeShorter => 'Niższy';

  @override
  String get homeTileSettings => 'Ustawienia kafelka';

  @override
  String get homeSearchName => 'Nazwa';

  @override
  String get homeSearchQuery => 'Zapytanie';

  @override
  String get homeSearchQueryHint => 'Słowa lub klucz = wartość';

  @override
  String get homeGridHint =>
      'Przeciągnij kafelek, aby go przenieść, a jego róg, aby zmienić '
      'rozmiar.';

  @override
  String get homeColumnHint =>
      'Przytrzymaj kafelek i przeciągnij, aby go przenieść. Przeciągnij '
      'jego róg, aby zmienić rozmiar.';

  @override
  String get homeActionAdd => 'Dodaj akcję';

  @override
  String get homeActionAsk => 'Pytaj';

  @override
  String get homeActionAskHint => 'Pytane po naciśnięciu przycisku';

  @override
  String get homeActionCaptureFolder => 'Folder przechwyceń';

  @override
  String get homeActionDefaultFolder => 'Dokąd trafiają nowe notatki';

  @override
  String get homeActionContext => 'Kontekst';

  @override
  String get homeActionEdit => 'Edytuj akcję';

  @override
  String get homeActionFieldAdd => 'Dodaj pole';

  @override
  String get homeActionFieldKey => 'Klucz frontmattera';

  @override
  String get homeActionFields => 'Pola';

  @override
  String get homeActionFixed => 'Stałe';

  @override
  String get homeActionFixedHint => 'Tekst lub {{date}}';

  @override
  String get homeActionFolder => 'Folder';

  @override
  String get homeActionIcon => 'Ikona';

  @override
  String get homeActionKind => 'Robi';

  @override
  String get homeActionKindOpenNote => 'Otwórz notatkę';

  @override
  String get homeActionLabel => 'Etykieta';

  @override
  String get homeActionNoNote => 'Nie wybrano notatki';

  @override
  String get homeActionNote => 'Notatka';

  @override
  String get homeActionNoTemplate => 'Brak: pusta notatka';

  @override
  String get homeActionNoteName => 'Nazwa';

  @override
  String get homeActionOpenAfter => 'Otwórz po utworzeniu';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Szablon';

  @override
  String homeActionMissing(String path) => '$path nie ma już w bibliotece';

  @override
  String get flashcardsName => 'Fiszki';
  @override
  String get newFlashcardsTitle => 'Nowe fiszki';
  @override
  String get newFlashcardsDefault => 'Moje fiszki';
  @override
  String get showFlashcardsTooltip => 'Pokaż fiszki';
  @override
  String get flashcardsNoCategory => 'Bez kategorii';
  @override
  String flashcardsDueCount(int count) => 'Do powtórki: $count';
  @override
  String flashcardsNewCount(int count) => 'Nowe: $count';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 fiszka' : 'Fiszek: $count';
  @override
  String flashcardsStudyCount(int count) => 'Ucz się: $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Ucz się: 1 fiszka' : 'Ucz się: $count fiszek';
  @override
  String get flashcardsStudyDeck => 'Ucz się tej talii';
  @override
  String get flashcardsAddCard => 'Dodaj fiszkę';
  @override
  String get flashcardsQuestion => 'Pytanie';
  @override
  String get flashcardsAnswer => 'Odpowiedź';
  @override
  String get flashcardsNextColumn => 'Następna';
  @override
  String get flashcardsDue => 'Do powtórki';
  @override
  String get flashcardsNew => 'Nowa';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'za 1 dzień' : 'za $count dni';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'za 1 miesiąc' : 'za $count mies.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'za 1 rok' : 'za $count l.';
  @override
  String get flashcardsRepeated => 'Powtórzone';
  @override
  String get flashcardsRepeatedTip =>
      'To pytanie występuje w talii więcej niż raz';
  @override
  String get flashcardsEmpty => 'Brak fiszek';
  @override
  String get flashcardsEditCard => 'Edytuj fiszkę';
  @override
  String get highlightCardsAction => 'Utwórz fiszkę';
  @override
  String get highlightCardsCommand =>
      'Utwórz fiszki z zaznaczeń w tej książce…';
  @override
  String get highlightCardsTitle => 'Fiszki z zaznaczeń';
  @override
  String get highlightCardsCategory => 'Kategoria talii';
  @override
  String get highlightCardsExisting => 'Istniejąca talia…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Utworzone fiszki: $made · już były: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ta notatka nie jest talią fiszek';
  @override
  String get highlightCardsNone => 'Brak zaznaczeń do fiszek';
  @override
  String get flashcardsSuspend => 'Zawieś fiszkę';
  @override
  String get flashcardsResume => 'Wznów fiszkę';
  @override
  String get flashcardsBury => 'Odłóż do jutra';
  @override
  String get flashcardsSuspended => 'Zawieszona';
  @override
  String get flashcardsBuried => 'Odłożona';
  @override
  String get flashcardsLeech => 'Trudna';
  @override
  String get flashcardsSentence => 'Zdanie';
  @override
  String get flashcardsEditNote =>
      'Postęp nauki zostaje, dopóki pytanie się nie zmieni. Niman '
      'przepisuje tę fiszkę w notatce.';
  @override
  String flashcardsKindRows(int count) => 'Wierszy tabeli: $count';
  @override
  String flashcardsKindLines(int count) => 'Linii „::”: $count';
  @override
  String flashcardsKindClozes(int count) => 'Luk: $count';
  @override
  String get flashcardsEditMarkdown => 'Edytuj jako Markdown';
  @override
  String get flashcardsColumnsTitle => 'Kolumny pytania i odpowiedzi';
  @override
  String get flashcardsQuestionColumn => 'Kolumna pytania';
  @override
  String get flashcardsAnswerColumn => 'Kolumna odpowiedzi';
  @override
  String get flashcardsColumnsNone =>
      'Żadna tabela w tej notatce nie ma więcej niż dwóch kolumn.';
  @override
  String get flashcardsResetAction => 'Zresetuj naukę tej talii';
  @override
  String get flashcardsResetTitle => 'Zresetować naukę?';
  @override
  String get flashcardsResetBody =>
      'Każda fiszka w tej talii znów będzie nowa. Notatka się nie '
      'zmieni.';
  @override
  String get flashcardsResetConfirm => 'Zresetuj';
  @override
  String get commandNeedFlashcardNote => 'Wymaga otwartej notatki z fiszkami';

  @override
  String get flashcardsCardsLabel => 'Fiszki';
  @override
  String get flashcardsShowAnswer => 'Pokaż odpowiedź';
  @override
  String get flashcardsGradeAgain => 'Jeszcze raz';
  @override
  String get flashcardsGradeHard => 'Trudne';
  @override
  String get flashcardsGradeGood => 'Dobre';
  @override
  String get flashcardsGradeEasy => 'Łatwe';
  @override
  String get flashcardsToday => 'dziś';
  @override
  String get flashcardsTomorrow => 'jutro';
  @override
  String flashcardsReviewTitle(String deck) => 'Nauka · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Jeszcze raz: $count';
  @override
  String get flashcardsDoneToday => 'Na dziś koniec';
  @override
  String flashcardsReviewedCount(int count) => 'Powtórzone: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Następne: $when';
  @override
  String get flashcardsNothingScheduled => 'Brak zaplanowanych fiszek';
  @override
  String get flashcardsNextDeck => 'Następna talia';
  @override
  String get flashcardsBackToDeck => 'Wróć do talii';
  @override
  String get flashcardsEndReview => 'Zakończ naukę';
  @override
  String get tabStudy => 'Nauka';
  @override
  String get studyEmpty => 'Brak talii';
  @override
  String get studyEmptyHint => 'Notatka z type: flashcard to talia fiszek.';
  @override
  String get studyStatsTitle => 'Statystyki';
  @override
  String get studyStatsForecast => 'Do powtórki w ciągu najbliższych 14 dni';
  @override
  String get studyStatsReviewed =>
      'Fiszki ostatnio powtórzone w ciągu ostatnich 14 dni';
  @override
  String studyStatsRetention(int percent) => 'Zapamiętane: $percent%';
  @override
  String studyStatsStreak(int days) => 'Seria w dniach: $days';
  @override
  String get studyStatsToday => 'Dzisiaj';
  @override
  String get statisticsWeek => 'Tydzień';
  @override
  String get statisticsMonth => 'Miesiąc';
  @override
  String get statisticsYear => 'Rok';
  @override
  String get statisticsTasks => 'Wykonane zadania';
  @override
  String get statisticsJournal => 'Dni w dzienniku';
  @override
  String get statisticsBooks => 'Przeczytane książki';
  @override
  String get statisticsReading => 'Czas czytania';
  @override
  String get statisticsStudy => 'Czas nauki';
  @override
  String get statisticsCards => 'Powtórzone fiszki';
  @override
  String get statisticsWords => 'Napisane słowa';
  @override
  String get statisticsNotes => 'Utworzone notatki';
  @override
  String statisticsSince(String date) => 'od $date';
  @override
  String statisticsHours(int hours) => '$hours godz.';
  @override
  String get statisticsFromFiles =>
      'Zadania, dni w dzienniku i przeczytane książki są liczone z '
      'twoich plików, tak daleko, jak sięgają.';
  @override
  String get statisticsFromRecord =>
      'Pozostałe liczby są liczone od dnia włączenia zapisywania.';
  @override
  String get statisticsNothing => 'Nic tego dnia';
  @override
  String statisticsActiveDays(int days) => 'Aktywne dni: $days';
  @override
  String get statisticsLess => 'Mniej';
  @override
  String get statisticsMore => 'Więcej';
  @override
  String get statisticsRecorded => 'Co jest zapisywane';
  @override
  String get statisticsAskTitle =>
      'Zapisywać twoją aktywność w tej bibliotece?';
  @override
  String get statisticsAskBody =>
      'Niman już liczy zadania, dni w dzienniku i przeczytane książki '
      'z twoich plików. To może liczyć dopiero od teraz:';
  @override
  String get statisticsReadingHint =>
      'Minuty dziennie, w książkach, PDF-ach i komiksach';
  @override
  String get statisticsStudyHint => 'Minuty i fiszki dziennie';
  @override
  String get statisticsWordsHint =>
      'Napisane słowa i utworzone notatki dziennie, we wszystkich '
      'notatkach';
  @override
  String get statisticsAskPrivacy =>
      'Przechowywane są tylko sumy dzienne, w folderze biblioteki: bez '
      'tytułów i bez treści. Synchronizują się z biblioteką. We '
      'wspólnej bibliotece są to sumy wszystkich razem, bez nazwisk.';
  @override
  String get statisticsRecord => 'Zapisuj';
  @override
  String get statisticsPrevious => 'Poprzedni okres';
  @override
  String get statisticsNext => 'Następny okres';
  @override
  String get homeTileActivity => 'Aktywność';
  @override
  String get statisticsThisWeek => 'Ten tydzień';
  @override
  String get studyStatsRecorded => 'Fiszki powtórzone w ciągu ostatnich 14 dni';
  @override
  String get statisticsGoals => 'Cele';
  @override
  String get statisticsGoalsHint =>
      'Widoczne na stronie Statystyki i na kafelku Aktywność. Bez powiadomień';
  @override
  String get statisticsGoalBooks => 'Książek w roku';
  @override
  String get statisticsGoalMinutes => 'Minut czytania dziennie';
  @override
  String statisticsBooksIn(String year) => 'Książki w $year';
  @override
  String get statisticsReadToday => 'Czytanie dzisiaj';
  @override
  String statisticsOf(String done, String goal) => '$done z $goal';
  @override
  String get statisticsGoalNeedsReading => 'Wymaga zapisywania czasu czytania';
  @override
  String get featureAboutStatistics =>
      'Wykonane zadania, dni w dzienniku, przeczytane książki oraz '
      'czas i słowa, na których liczenie pozwolisz';
  @override
  String get featureOffStatistics =>
      'Wyłączone: brak strony i nic nie jest zapisywane. To, co '
      'zapisano, zostaje';
  @override
  String get settingsWordsStatistics =>
      'aktywność, śledzenie, czas czytania, słowa, prywatność';
  @override
  String get settingsNewCardsPerDay => 'Nowych fiszek dziennie';
  @override
  String get settingsNewCardsPerDayHint =>
      'Na talię. 0 nie pokazuje nowych fiszek.';
  @override
  String get settingsSuspendLeeches => 'Zawieszaj trudne fiszki';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Fiszka zapomniana $lapses razy przestaje się pojawiać.';
  @override
  String get settingsStudyStartOver => 'Zacznij od nowa';
  @override
  String get settingsResetAllReviews => 'Zresetuj całą naukę';
  @override
  String get resetAllReviewsTitle => 'Zresetować całą naukę?';
  @override
  String get resetAllReviewsBody =>
      'Każda fiszka każdej talii znów stanie się nowa. Żadna notatka się nie '
      'zmienia.';
  @override
  String get makeFlashcardsTitle => 'Utwórz fiszki';
  @override
  String get makeFlashcardsDeck => 'Talia';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorie oddzielone /. Puste: Bez kategorii.';
  @override
  String get makeFlashcardsWrites => 'Zapisywane we frontmatterze';
  @override
  String makeFlashcardsAction(int count) => 'Utwórz fiszki: $count';
  @override
  String get makeFlashcardsNone =>
      'Ta notatka nie ma tabeli, wiersza :: ani wyróżnienia, z których '
      'powstałyby fiszki.';
  @override
  String get commandNeedPlainNote => 'Wymaga otwartej notatki bez typu';
  @override
  String get commandNeedEditorOpen => 'Wymaga notatki otwartej w edytorze';
  @override
  String get studyNothingToday => 'Dziś nie ma nic do nauki';
  @override
  String get featureNameKanban => 'Tablice Kanban';
  @override
  String get newKanbanHere => 'Nowa tablica Kanban tutaj';
  @override
  String get newKanbanTitle => 'Nowa tablica Kanban';
  @override
  String get newKanbanDefault => 'Moja tablica';
  @override
  String get featureNameWhiteboards => 'Tablice';
  @override
  String get featureAboutWhiteboards => 'Wolna powierzchnia kart i strzałek';
  @override
  String get featureNameProjects => 'Projekty';
  @override
  String get featureAboutProjects =>
      'Powieści i inne prace z własnymi rodzajami notatek';
  @override
  String get novelType => 'Powieść';
  @override
  String get novelManuscript => 'Rękopis';
  @override
  String get novelScenes => 'Sceny';
  @override
  String get novelCharacters => 'Postacie';
  @override
  String get novelWorld => 'Świat';
  @override
  String get novelScene => 'Scena';
  @override
  String get novelCharacter => 'Postać';
  @override
  String get novelPlace => 'Miejsce';
  @override
  String get novelEvent => 'Wydarzenie';
  @override
  String get newProjectTitle => 'Nowy projekt';
  @override
  String get projectMakeFolder => 'Zrób z tego folderu projekt';
  @override
  String get projectFolderTaken => 'Jest tu już coś o tej nazwie';
  @override
  String get projectTypeEmpty => 'Pusty';
  @override
  String get projectTypeEmptyAbout => 'Notatka projektu i nic więcej';
  @override
  String get projectTypeNovelAbout =>
      'Sceny, postacie, miejsca, wydarzenia i rękopis';
  @override
  String get courseType => 'Kurs';
  @override
  String get projectTypeCourseAbout => 'Lekcje, zadania, tematy i materiały';
  @override
  String get researchType => 'Badania';
  @override
  String get projectTypeResearchAbout =>
      'Pytania, źródła, eksperymenty i szkice';
  @override
  String get thesisType => 'Praca dyplomowa';
  @override
  String get projectTypeThesisAbout =>
      'Pytania, źródła, eksperymenty i rękopis';
  @override
  String get softwareType => 'Oprogramowanie';
  @override
  String get projectTypeSoftwareAbout => 'Decyzje, wersje, prace i problemy';
  @override
  String get softwareBody => 'Co robi program, i dla kogo.';
  @override
  String get softwareDecision => 'Decyzja';
  @override
  String get softwareDecisions => 'Decyzje';
  @override
  String get softwareVersions => 'Wersje';
  @override
  String get softwareWork => 'Praca';
  @override
  String get softwareWorks => 'Prace';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Problemy';
  @override
  String get softwareTaken => 'Podjęta dnia';
  @override
  String get softwareWhy => 'Dlaczego';
  @override
  String get softwareProposed => 'Proponowana';
  @override
  String get softwareInForce => 'Obowiązuje';
  @override
  String get softwareSuperseded => 'Nieaktualna';
  @override
  String get softwareReplaces => 'Zastępuje';
  @override
  String get softwareReleaseDay => 'Dzień wydania';
  @override
  String get softwarePlanned => 'Planowana';
  @override
  String get softwareReleased => 'Wydana';
  @override
  String get softwareSeverity => 'Waga';
  @override
  String get softwareSevere => 'Poważny';
  @override
  String get softwareMedium => 'Średni';
  @override
  String get softwareMinor => 'Drobny';
  @override
  String get softwareOpen => 'Otwarty';
  @override
  String get softwareSolved => 'Rozwiązany';
  @override
  String get softwareRejected => 'Odrzucone możliwości';
  @override
  String get softwareNews => 'Nowości';
  @override
  String get softwareRepeat => 'Jak to powtórzyć';
  @override
  String get softwareCause => 'Przyczyna';
  @override
  String get softwareOpenProblems => 'Otwarte problemy';
  @override
  String get softwareDecided => 'Obowiązujące decyzje';
  @override
  String get softwareUnexplained => 'Decyzje bez uzasadnienia';
  @override
  String get researchBody => 'Czego chcesz się dowiedzieć, i dlaczego.';
  @override
  String get researchQuestions => 'Pytania';
  @override
  String get researchSource => 'Źródło';
  @override
  String get researchSources => 'Źródła';
  @override
  String get researchExperiment => 'Eksperyment';
  @override
  String get researchExperiments => 'Eksperymenty';
  @override
  String get researchDraft => 'Szkic';
  @override
  String get researchDrafts => 'Szkice';
  @override
  String get researchOpen => 'Otwarte';
  @override
  String get researchPartly => 'Częściowo';
  @override
  String get researchSettled => 'Rozstrzygnięte';
  @override
  String get researchAnswer => 'Dotychczasowa odpowiedź';
  @override
  String get researchAgainst => 'Zaprzecza';
  @override
  String get researchToRead => 'Do przeczytania';
  @override
  String get researchRead => 'Przeczytane';
  @override
  String get researchStart => 'Początek';
  @override
  String get researchEnd => 'Koniec';
  @override
  String get researchToPrepare => 'Do przygotowania';
  @override
  String get researchConcluded => 'Zakończony';
  @override
  String get researchResult => 'Wynik';
  @override
  String get researchCited => 'Cytowane źródła';
  @override
  String get researchToWrite => 'Do napisania';
  @override
  String get researchWriting => 'Pisany';
  @override
  String get researchRevising => 'W korekcie';
  @override
  String get researchFinished => 'Gotowy';
  @override
  String get researchMethod => 'Metoda';
  @override
  String get researchObservations => 'Obserwacje';
  @override
  String get researchUnderWay => 'Trwające eksperymenty';
  @override
  String get researchOpposing => 'Sprzeczne źródła';
  @override
  String get researchUnasked => 'Eksperymenty bez pytania';
  @override
  String get courseBody => 'O czym jest kurs.';
  @override
  String get courseProgress => 'Postęp';
  @override
  String get courseNext => 'Najbliższe zadania';
  @override
  String get courseReview => 'Do powtórki';
  @override
  String get courseLesson => 'Lekcja';
  @override
  String get courseLessons => 'Lekcje';
  @override
  String get courseAssignment => 'Zadanie';
  @override
  String get courseAssignments => 'Zadania';
  @override
  String get courseTopic => 'Temat';
  @override
  String get courseTopics => 'Tematy';
  @override
  String get courseMaterial => 'Materiał';
  @override
  String get courseMaterials => 'Materiały';
  @override
  String get courseDue => 'Termin';
  @override
  String get courseToAttend => 'Przed nami';
  @override
  String get courseAttended => 'Odbyta';
  @override
  String get courseReviewed => 'Powtórzona';
  @override
  String get courseDoing => 'W toku';
  @override
  String get courseHandedIn => 'Oddane';
  @override
  String get courseGrade => 'Ocena';
  @override
  String get courseUnderstood => 'Zrozumiane';
  @override
  String get courseNo => 'Nie';
  @override
  String get coursePartly => 'Częściowo';
  @override
  String get courseYes => 'Tak';
  @override
  String get courseNeeds => 'Wymaga wcześniej';
  @override
  String get projectTypeOwnAbout => 'Z twoich szablonów';
  @override
  String get projectWillCreate => 'Zostanie utworzone';
  @override
  String projectWordsOf(int words, int goal) => '$words z $goal słów';
  @override
  String get projectsEmpty => 'Nie ma jeszcze projektów';
  @override
  String get projectsEmptyHint =>
      'Projekt trzyma razem notatki jednej pracy: powieść z jej scenami, '
      'postaciami i miejscami';
  @override
  String get projectsFolderTitle => 'Folder projektów';
  @override
  String get projectsFolderSubtitle => 'Nowe projekty';
  @override
  String sheetNoTemplate(String kind) =>
      'Typ projektu nie ma szablonu dla „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Pól tego rodzaju notatki nie można odczytać z jej szablonu';
  @override
  String get sheetOpenTemplate => 'Otwórz szablon';
  @override
  String get manuscriptColumns => 'Kolumny';
  @override
  String get manuscriptList => 'Lista';
  @override
  String get manuscriptOrder => 'Sortuj według';
  @override
  String get manuscriptGroup => 'Grupuj według';
  @override
  String get manuscriptNoGroup => 'Bez grup';
  @override
  String get manuscriptChapter => 'Rozdział';
  @override
  String get manuscriptWords => 'Słowa';
  @override
  String get manuscriptAddChapter => 'Dodaj rozdział';
  @override
  String get manuscriptChapterHint => 'Tytuł rozdziału';
  @override
  String get manuscriptDeleteChapter => 'Usuń rozdział';
  @override
  String get manuscriptTakeOut => 'Wyjmij z książki';
  @override
  String get manuscriptNotPlaced => 'Nieumieszczone';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notatki projektu, których nie wymienia żaden rozdział';
  @override
  String get showManuscriptTooltip => 'Pokaż rękopis';
  @override
  String get whiteboardFromProject => 'Z projektu';
  @override
  String get whiteboardOnlyAbsent => 'Tylko to, czego tu nie ma';
  @override
  String get whiteboardTurnInto => 'Zmień w';
  @override
  String get whiteboardPlainNote => 'Zwykła notatka';
  @override
  String get whiteboardLayOutScenes => 'Rozłóż według rozdziałów';
  @override
  String get overviewLast => 'Kontynuuj stąd';
  @override
  String get overviewChecks => 'Do uporządkowania';
  @override
  String get overviewCustomise => 'Dostosuj';
  @override
  String get overviewAddPanel => 'Dodaj panel';
  @override
  String get overviewFromNotes => 'Z notatek projektu';
  @override
  String get overviewFromScratch => 'Od zera';
  @override
  String get overviewOwnView => 'Własny widok';
  @override
  String get overviewOwnText => 'Tekst';
  @override
  String get overviewPresent => 'Już jest';
  @override
  String get overviewStandard => 'Wróć do standardowego';
  @override
  String get overviewHalf => 'Połowa szerokości';
  @override
  String get overviewFull => 'Cała szerokość';
  @override
  String get viewEdit => 'Edytuj widok';
  @override
  String get viewInsert => 'Widok notatek';
  @override
  String get viewHow => 'Jak je pokazać';
  @override
  String get viewParts => 'Gotowe części';
  @override
  String get viewCounts => 'Liczby';
  @override
  String get viewHintTable =>
      'Wiersz dla każdej notatki, kolumna dla każdej właściwości';
  @override
  String get viewHintCards =>
      'Karta dla każdej notatki, z obrazkiem, jeśli go ma';
  @override
  String get viewHintColumns =>
      'Tablica: karta przeniesiona do innej kolumny zmienia swoją notatkę';
  @override
  String get viewHintCounts => 'Ile notatek ma każdą wartość';
  @override
  String get viewHintProgress => 'Napisane słowa w porównaniu z celem';
  @override
  String get viewHintProjects => 'Projekty, które są jego częścią';
  @override
  String get viewHintChapters => 'Rozdziały z liczbą słów';
  @override
  String get viewHintTimeline =>
      'Co się dzieje, w kolejności, w jakiej się dzieje';
  @override
  String get viewHintChecks => 'Co zostało do uporządkowania';
  @override
  String get viewWhich => 'Które notatki';
  @override
  String get viewWhichHint =>
      'Jeden rodzaj lub więcej; bez wyboru notatki każdego rodzaju';
  @override
  String get viewAddCondition => 'Dodaj warunek';
  @override
  String get viewIs => 'jest';
  @override
  String get viewIsNot => 'nie jest';
  @override
  String get viewHas => 'istnieje';
  @override
  String get viewLacks => 'brakuje';
  @override
  String get viewRest => 'Inne szukane słowa';
  @override
  String get viewRestHint =>
      'Jak w polu wyszukiwania: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Gdzie szukać';
  @override
  String get viewHere => 'Ten projekt';
  @override
  String get viewEverywhere => 'Cała biblioteka';
  @override
  String get viewSees => 'Co pokazać z każdej notatki';
  @override
  String get viewSeesHint => 'W tej kolejności; przeciągnij, aby przenieść';
  @override
  String get viewOrder => 'Grupuj i sortuj';
  @override
  String get viewNoGroup => 'Bez grup';
  @override
  String get viewNoSort => 'Tak, jak znajduje je wyszukiwanie';
  @override
  String get viewMost => 'Najwyżej';
  @override
  String get viewGroupHint =>
      'Jeden nagłówek, kolumna lub liczba dla każdej wartości';
  @override
  String get viewShowText => 'Pokaż tekst w notatce';
  @override
  String get viewFix => 'Popraw w edytorze';
  @override
  String get formatPanelNoView => 'Poza biblioteką nie ma notatek do pokazania';
  @override
  String get viewNoProject => 'Ta notatka nie należy do żadnego projektu.';
  @override
  String get projectTypesTitle => 'Typy projektów';
  @override
  String get projectTypesAbout =>
      'Notatki już napisane nie są zmieniane: właściwość usunięta tutaj '
      'zostaje w nich.';
  @override
  String get projectOverview => 'Przegląd';
  @override
  String get typeOverviewAbout =>
      'Każdy nowy projekt tego typu zaczyna się od tych paneli. Istniejące '
      'projekty pozostają bez zmian.';
  @override
  String get typeOverviewNotesOf => 'Z notatkami projektu';
  @override
  String get kindNewAbout =>
      'Rodzaj notatki ma własne właściwości, tak jak scena ma status. Dodasz '
      'je potem.';
  @override
  String get kindOne => 'Jedna nazywa się';
  @override
  String get kindOneHint => 'Nazwa przycisku, który ją tworzy.';
  @override
  String get kindMany => 'Wiele nazywa się';
  @override
  String get kindManyHint => 'Nazwa ich folderu i panelu.';
  @override
  String get kindInOverview => 'Pokaż je w przeglądzie';
  @override
  String get kindInOverviewHint => 'Panel w nowych projektach tego typu.';
  @override
  String get kindInProjects => 'Także w projektach, które już masz';
  @override
  String get kindInProjectsHint => 'Panel trafia na koniec ich przeglądu.';
  @override
  String get fieldNameHint => 'To, co czytasz na karcie notatki.';
  @override
  String get fieldTextHint => 'Kilka słów, tak jak je napiszesz.';
  @override
  String get fieldNumberHint => 'Liczba, do porównywania i sortowania.';
  @override
  String get fieldDateHint => 'Dzień kalendarza.';
  @override
  String get fieldStoryDateHint => 'Dzień opowieści, w jej własnym kalendarzu.';
  @override
  String get fieldBooleanHint => 'Tak lub nie, z polem do zaznaczenia.';
  @override
  String get fieldPictureHint => 'Obraz z biblioteki, pokazany na karcie.';
  @override
  String get fieldFileHint => 'Plik z biblioteki, otwierany z karty.';
  @override
  String get fieldChoiceHint =>
      'Dla stanu, roli, priorytetu: zawsze te same wartości, które można '
      'liczyć i układać w kolumny.';
  @override
  String get fieldLinkHint => 'Inna notatka, na jedno dotknięcie.';
  @override
  String get fieldLinksHint => 'Kilka notatek, każda na jedno dotknięcie.';
  @override
  String get fieldChoicesHint =>
      'Kolumny i liczby trzymają się tej kolejności.';
  @override
  String get fieldChoiceAdd => 'Dodaj wartość';
  @override
  String get fieldListHint => 'Obok tytułu, na liście notatek.';
  @override
  String get fieldTimelineHint =>
      'Na karcie swojego dnia: potrzebna jest data.';
  @override
  String get fieldWhiteboardHint => 'Pod tytułem, gdy notatka jest na tablicy.';
  @override
  String get fieldSheetHint => 'Na karcie notatki widać ją zawsze.';
  @override
  String get fieldExample => 'Jak to wygląda w notatce';
  @override
  String get fieldWritten => 'Jak to jest zapisane w notatce';
  @override
  String get typeIntro => 'Czym jest typ projektu?';
  @override
  String get typeIntroOverview => 'Panele, z którymi otwiera się nowy projekt.';
  @override
  String get typeIntroKinds => 'Rodzaje notatek';
  @override
  String get typeIntroKindsHint =>
      'Sceny, postacie, miejsca: te, których potrzebujesz.';
  @override
  String get typeIntroFieldsHint => 'Co zapisujesz o każdej i gdzie to widać.';
  @override
  String get guideOpen => 'Otwórz przewodnik';
  @override
  String get projectKindAdd => 'Dodaj rodzaj notatki';
  @override
  String get projectTypeNews => 'Nowości w typie aplikacji';
  @override
  String get projectTypeNewsAbout =>
      'Ten typ jest kopią. Zaznaczone elementy zostaną dodane, a nic innego '
      'się nie zmieni.';
  @override
  String get fieldStoryDate => 'data w opowieści';
  @override
  String get fieldPicture => 'obraz';
  @override
  String get fieldFile => 'plik';
  @override
  String get fileFromDevice => 'Z tego urządzenia…';
  @override
  String get fieldChoice => 'wybór';
  @override
  String get fieldLink => 'link do notatki';
  @override
  String get fieldLinks => 'linki do notatek';
  @override
  String get fieldChoices => 'Wartości, po jednej w wierszu';
  @override
  String get fieldLinkAny => 'Dowolna notatka';
  @override
  String get fieldShownIn => 'Widoczna też w';
  @override
  String get fieldRenameNotes => 'Zmienić jej nazwę także w notatkach?';
  @override
  String get projectPartOf => 'Część projektu';
  @override
  String get overviewMisplaced =>
      'Część samego siebie albo projektu, którego nie ma';
  @override
  String get overviewLoose => 'Notatki poza rozdziałami';
  @override
  String get overviewAlone => 'Postacie bez sceny';
  @override
  String get manuscriptSceneTitles => 'Tytuły notatek';
  @override
  String get manuscriptGone => 'Notatki, których już nie ma';
  @override
  String get storyRealCalendar => 'Prawdziwy kalendarz';
  @override
  String get storyNewCalendar => 'Nowy kalendarz';
  @override
  String get storyMainCalendar => 'Kalendarz główny';
  @override
  String get storyMakeMain => 'Ustaw jako kalendarz główny';
  @override
  String get storyOtherCalendar =>
      'Sposób odczytywania i wpisywania daty: notatki zachowują datę '
      'kalendarza głównego.';
  @override
  String get storyMonths => 'Miesiące';
  @override
  String get storyAddMonth => 'Dodaj miesiąc';
  @override
  String get storyMonthBroken => 'Brak liczby dni';
  @override
  String get storyDays => 'Dni';
  @override
  String get storyLeapDays => 'Dni przestępne';
  @override
  String get storyLeapEvery => 'Co ile lat';
  @override
  String get storyWeek => 'Dni tygodnia';
  @override
  String get storyEra => 'Po roku';
  @override
  String get storyEraBefore => 'Przed pierwszym rokiem';
  @override
  String get storyFirstDay => 'Jego pierwszy dzień przypada na';
  @override
  String get storySharedDay => 'Podaj wspólny dzień';
  @override
  String get storySameDays => 'Te same dni w obu';
  @override
  String get storyTime => 'Godzina';
  @override
  String get storyOutside => 'Daty, których kalendarz nie ma';
  @override
  String get storyDatesMoved => 'Te daty oznaczałyby inny dzień';
  @override
  String get storyDatesLeave => 'Zostaw daty';
  @override
  String get storyDatesMove => 'Przesuń daty';
  @override
  String get timelineTitle => 'Oś czasu';
  @override
  String get timelineChronology => 'Chronologia';
  @override
  String get timelinePlot => 'Fabuła';
  @override
  String get timelineCompact => 'Zwarta';
  @override
  String get timelineToScale => 'W skali';
  @override
  String get timelineOutOfOrder => 'Opowiedziana poza kolejnością';
  @override
  String get timelineNoDate => 'Bez daty';
  @override
  String get timelineAbout =>
      'Nadaj notatce datę, a będzie tutaj, w kolejności, w jakiej wszystko się '
      'dzieje.';
  @override
  String get timelineChanged =>
      'Nie wykonano: notatka się zmieniła. Spróbuj ponownie.';
  @override
  String get timelineBoth => 'Chronologia i fabuła';
  @override
  String get timelinePresent => 'Obecny';
  @override
  String get timelineTwice => 'W dwóch scenach naraz';
  @override
  String get timelineSetTime => 'Ustaw godzinę';
  @override
  String get timelineRows => 'Wiersze…';
  @override
  String get timelineAllRows => 'Wszystkie';
  @override
  String get novelUntil => 'Do';
  @override
  String get novelWhen => 'Kiedy';
  @override
  String get novelPov => 'Punkt widzenia';
  @override
  String get novelStatus => 'Stan';
  @override
  String get novelPortrait => 'Portret';
  @override
  String get novelRole => 'Rola';
  @override
  String get novelAge => 'Wiek';
  @override
  String get novelBorn => 'Narodziny';
  @override
  String get novelHome => 'Mieszka w';
  @override
  String get novelWants => 'Pragnie';
  @override
  String get novelFears => 'Boi się';
  @override
  String get novelTies => 'Więzi';
  @override
  String get novelPicture => 'Obraz';
  @override
  String get novelIdea => 'Pomysł';
  @override
  String get novelDraft => 'Szkic';
  @override
  String get novelRevision => 'Redakcja';
  @override
  String get novelDone => 'Gotowa';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Sojusznik';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Sposób mówienia';
  @override
  String get novelChanges => 'Co się zmienia';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” wymaga pod sobą ustawień, na przykład label: Nazwa';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'nieznany rodzaj pola „$name”; rodzaje to: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'nieznane ustawienie „$name”; pole ma: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: wymaga listy, na przykład [a, b]';
  @override
  String get newWhiteboardHere => 'Nowa tablica tutaj';
  @override
  String get newWhiteboardTitle => 'Nowa tablica';
  @override
  String get newWhiteboardDefault => 'Moja tablica';
  @override
  String get whiteboardChangedSize => 'Zmieniono rozmiar';
  @override
  String get whiteboardChangedText => 'Zmieniono tekst';
  @override
  String get whiteboardChangedColor => 'Zmieniono kolor';
  @override
  String get whiteboardChangedName => 'Zmieniono nazwę';
  @override
  String get whiteboardChangedFile => 'Inny plik';
  @override
  String get whiteboardChangedPart => 'Inna część pliku';
  @override
  String get whiteboardChangedAddress => 'Inny adres';
  @override
  String get whiteboardChangedBackground => 'Zmieniono tło';
  @override
  String get whiteboardChangedKind => 'Inny rodzaj karty';
  @override
  String get whiteboardChangedOther => 'Zmieniono inne szczegóły';
  @override
  String get whiteboardChangedLabel => 'Zmieniono etykietę';
  @override
  String get whiteboardChangedCards => 'Między innymi kartami';
  @override
  String get whiteboardChangedEnds => 'Zmieniono boki lub końce';
  @override
  String get whiteboardEmpty => 'Ta tablica jest pusta.';
  @override
  String get whiteboardUnreadable => 'Nie udało się odczytać tej tablicy.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name”: tekst zmieniono w dwóch miejscach. Zachowano oba, obok siebie.';
  @override
  String get whiteboardChangedOnDisk =>
      'Inny program zmienił tę tablicę. Tamta wersja jest zachowana w '
      'historii.';
  @override
  String get whiteboardSaveFailed =>
      'Nie udało się zapisać tablicy. Niman spróbuje ponownie.';
  @override
  String get whiteboardGone =>
      'Tej tablicy nie ma już na dysku. Jej zawartość pozostaje tutaj.';
  @override
  String get whiteboardSaveAgain => 'Zapisz ponownie';
  @override
  String get whiteboardAddText => 'Dodaj kartę tekstową';
  @override
  String get whiteboardFit => 'Dopasuj do ekranu';
  @override
  String get whiteboardCards => 'Karty';
  @override
  String get whiteboardArrows => 'Strzałki';
  @override
  String get whiteboardTurnUndoNotice =>
      'Karta jest znowu tekstem; notatka zostaje w bibliotece.';
  @override
  String get whiteboardIdTwice =>
      'Nie zmieniono: inna karta lub strzałka w pliku ma to samo id.';
  @override
  String get whiteboardOutsideGroups => 'Poza grupami';
  @override
  String get whiteboardNoteMissing => 'Nie znaleziono notatki';
  @override
  String get whiteboardLookFor => 'Wyszukaj';
  @override
  String whiteboardInGroup(String group) => 'W grupie: $group';
  @override
  String whiteboardArrowTo(String names) => 'Strzałka do: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Strzałka od: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Strzałka w obie strony: $names';
  @override
  String whiteboardArrowLine(String names) => 'Linia do: $names';
  @override
  String get whiteboardConnectCard => 'Połącz z inną kartą';
  @override
  String get whiteboardMoveToGroup => 'Przenieś do innej grupy';
  @override
  String get whiteboardAddToGroup => 'Dodaj kartę tutaj';
  @override
  String get whiteboardAddHere => 'Dodaj na środku ekranu';
  @override
  String get whiteboardAddLibraryNote => 'Notatka lub plik z biblioteki';
  @override
  String get whiteboardAddSystemFile => 'Obraz lub plik';
  @override
  String get whiteboardAddFromLibrary => 'Dodaj notatkę lub plik';
  @override
  String get whiteboardFindFile => 'Szukaj notatek i plików';
  @override
  String get whiteboardAlreadyHere => 'Już jest na tej tablicy';
  @override
  String get whiteboardEditText => 'Edytuj tekst';
  @override
  String get whiteboardFileMissing => 'Nie znaleziono pliku';
  @override
  String get whiteboardKindText => 'Tekst';
  @override
  String get whiteboardKindNote => 'Notatka';
  @override
  String get whiteboardKindPicture => 'Obraz';
  @override
  String get whiteboardKindBook => 'Książka';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Komiks';
  @override
  String get whiteboardKindAudio => 'Dźwięk';
  @override
  String get whiteboardKindVideo => 'Wideo';
  @override
  String get whiteboardKindWhiteboard => 'Tablica';
  @override
  String get whiteboardKindFile => 'Plik';
  @override
  String get whiteboardKindPage => 'Strona internetowa';
  @override
  String get whiteboardKindGroup => 'Grupa';
  @override
  String get whiteboardKindOther => 'Karta';
  @override
  String get whiteboardEmptyText => 'Pusty tekst';
  @override
  String get whiteboardUnnamedGroup => 'Grupa bez nazwy';
  @override
  String get whiteboardOpenAddressTitle => 'Otworzyć w innej aplikacji?';
  @override
  String get whiteboardOpenAddressBody =>
      'Ten adres nie jest stroną internetową. Otworzy go inna aplikacja:';
  @override
  String get whiteboardConnectPrompt => 'Dotknij karty, do której prowadzi';
  @override
  String get whiteboardAddCard => 'Dodaj';
  @override
  String get whiteboardGroupName => 'Nazwa grupy';
  @override
  String get whiteboardArrowLabel => 'Etykieta strzałki';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Strzałka: „$from” → „$to”';
  @override
  String get whiteboardArrowHeadStart => 'Grot na początku';
  @override
  String get whiteboardArrowHeadEnd => 'Grot na końcu';
  @override
  String get whiteboardConnect => 'Połącz';
  @override
  String whiteboardConnectFrom(String name) => 'Od: „$name”';
  @override
  String get whiteboardBringToFront => 'Przesuń na wierzch';
  @override
  String get whiteboardSendToBack => 'Przesuń na spód';
  @override
  String get whiteboardTurnIntoNote => 'Zmień w notatkę';
  @override
  String get whiteboardCopyCards => 'Kopiuj karty';
  @override
  String get whiteboardPaste => 'Wklej';
  @override
  String get whiteboardColorCyan => 'Cyjan';
  @override
  String get whiteboardChooseText => 'Wybierz tekst';
  @override
  String whiteboardTextsTwice(int count) =>
      'Teksty zachowane dwukrotnie: $count';
  @override
  String whiteboardChosen(int count) => 'Zaznaczono: $count';
  @override
  String get whiteboardFirstText => 'Pierwszy tekst';
  @override
  String get whiteboardSecondText => 'Drugi tekst';
  @override
  String get whiteboardMergedAlready => 'Już scalone';
  @override
  String get whiteboardFromElsewhere => 'Z innego miejsca';
  @override
  String get whiteboardExportPdf => 'Eksportuj jako PDF';
  @override
  String get whiteboardZoomTo100 => 'Powiększenie 100%';
  @override
  String get whiteboardNameNewNote => 'Nazwa notatki';
  @override
  String get whiteboardWebAddress => 'Adres strony';
  @override
  String get whiteboardSelectionLabel => 'Co jest zaznaczone';
  @override
  String get kanbanColumnTodo => 'Do zrobienia';
  @override
  String get kanbanColumnDoing => 'W toku';
  @override
  String get kanbanColumnDone => 'Gotowe';
  @override
  String get showKanbanTooltip => 'Pokaż tablicę';
  @override
  String get kanbanAddCard => 'Dodaj kartę';
  @override
  String get kanbanAddColumn => 'Dodaj kolumnę';
  @override
  String get kanbanCardHint => 'Tytuł karty';
  @override
  String get kanbanColumnHint => 'Nazwa kolumny';
  @override
  String get kanbanCardActions => 'Akcje karty';
  @override
  String get kanbanColumnActions => 'Akcje kolumny';
  @override
  String get kanbanDeleteColumn => 'Usuń kolumnę';
  @override
  String get kanbanMoveLeft => 'Przenieś w lewo';
  @override
  String get kanbanMoveRight => 'Przenieś w prawo';
  @override
  String get kanbanMoveUp => 'Przenieś w górę';
  @override
  String get kanbanMoveDown => 'Przenieś w dół';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Karta $position z $total, kolumna $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Przeniesiono do $column, pozycja $position z $total';
  @override
  String get kanbanMoveTo => 'Przenieś do…';
  @override
  String get kanbanLongPressHint => 'Przytrzymaj kartę, aby ją przenieść';
  @override
  String get kanbanEmptyColumn => 'Brak kart w tej kolumnie';
  @override
  String get kanbanEditCard => 'Edytuj kartę';
  @override
  String get kanbanSetLimit => 'Ustaw limit kart…';
  @override
  String get kanbanClearLimit => 'Usuń limit';
  @override
  String get kanbanLimitHint => 'Największa liczba kart w kolumnie';
  @override
  String get kanbanCollapseColumn => 'Zwiń kolumnę';
  @override
  String get kanbanExpandColumn => 'Rozwiń kolumnę';
  @override
  String get kanbanUnsorted => 'Bez kolumny';
  @override
  String get kanbanQueryNoColumns =>
      'Dodaj do frontmatter listę columns:, aby określić kolumny tablicy.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Żadna notatka nie ma jeszcze tagu #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Otwórz $path';
  @override
  String get tasksForNoteTitle => 'Zadania do tej notatki';
  @override
  String get tasksForNoteEmpty => 'Żadne zadanie nie prowadzi do tej notatki';
  @override
  String get tasksForNoteNew => 'Nowe zadanie';
  @override
  String get tasksForNoteNewHere => 'Nowe zadanie do tej notatki';
  @override
  String get moveToTasks => 'Przenieś do zadań';
  @override
  String get moveToTasksConfirm => 'Przenieś';
  @override
  String get movedToTasksOne => 'Przeniesiono do zadań';
  @override
  String movedToTasks(int n) => 'Przeniesiono do zadań: $n';
  @override
  String get moveToTasksHasSubItems => 'Ma podpunkty — najpierw przenieś je';
  @override
  String get moveToTasksNeedsItem => 'Ustaw kursor na pozycji z polem wyboru';
  @override
  String get moveToTasksSubtitle =>
      'Zamienia pozycje z polem wyboru w zadania i usuwa je z notatki';
  @override
  String get todoBlockTitle => 'Zadania';
  @override
  String get todoBlockLinkedHere => 'powiązane z tą notatką';
  @override
  String todoBlockLinkedTo(String note) => 'powiązane z $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontekst $name';
  @override
  String todoBlockTag(String name) => 'tag $name';
  @override
  String viewNot(String what) => 'nie $what';
  @override
  String viewWith(String what) => 'z polem „$what”';
  @override
  String viewWithout(String what) => 'bez pola „$what”';
  @override
  String get todoBlockDueOverdue => 'po terminie';
  @override
  String get todoBlockDueToday => 'termin dziś';
  @override
  String todoBlockDueWithin(int days) => 'termin w ciągu $days dni';
  @override
  String todoBlockDueOn(String date) => 'termin $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'termin od $from do $to';
  @override
  String todoBlockPriority(String range) => 'priorytet $range';
  @override
  String get todoBlockDoneOnly => 'zrobione';
  @override
  String get todoBlockOpenAndDone => 'otwarte i zrobione';
  @override
  String get todoBlockSortPriority => 'według priorytetu';
  @override
  String get todoBlockSortFile => 'w kolejności pliku';
  @override
  String todoBlockUnknownKey(String key) => 'Nieznany klucz $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Nieznany klucz $key — czy chodziło o $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Nie można odczytać „$value” dla $key. Oczekiwano: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key wymaga wartości';
  @override
  String get todoBlockNoColon => 'Oczekiwano „klucz: wartość”';
  @override
  String todoBlockRepeatedKey(String key) => '$key podano dwa razy';
  @override
  String todoBlockLine(int n) => 'Wiersz $n bloku';
  @override
  String todoBlockNoNote(String name) => 'Żadna notatka nie pasuje do $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Kilka notatek pasuje do $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'codziennie' : 'co $n dni';
  @override
  String recurWeeks(int n) => n == 1
      ? 'co tydzień'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'co $n tygodnie'
      : 'co $n tygodni';
  @override
  String recurMonths(int n) => n == 1
      ? 'co miesiąc'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'co $n miesiące'
      : 'co $n miesięcy';
  @override
  String recurYears(int n) => n == 1
      ? 'co rok'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'co $n lata'
      : 'co $n lat';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'w każdy dzień roboczy'
      : (n % 10 >= 2 && n % 10 <= 4 && !(n % 100 >= 12 && n % 100 <= 14))
      ? 'co $n dni robocze'
      : 'co $n dni roboczych';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{3, 6, 7}.contains(weekday)
        ? const ['1.', '2.', '3.', '4.', 'ostatnia']
        : const ['1.', '2.', '3.', '4.', 'ostatni'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, od terminu';
  @override
  String get todoRepeat => 'Powtarzaj';
  @override
  String get todoRepeatNever => 'Nigdy';
  @override
  String get todoRepeatCustom => 'Własne…';
  @override
  String get recurEvery => 'Co';
  @override
  String get recurUnitDays => 'Dni';
  @override
  String get recurUnitWeeks => 'Tygodnie';
  @override
  String get recurUnitMonths => 'Miesiące';
  @override
  String get recurUnitYears => 'Lata';
  @override
  String get recurFromDueDate => 'Od terminu';
  @override
  String get recurFromCompletion => 'Od wykonania';

  @override
  String get settingsSectionDictionaries => 'Słowniki';

  @override
  String get dictionariesIntro =>
      'Znaczenia wyszukuje się w słownikach przechowywanych na tym '
      'urządzeniu, po jednym na język. Wyszukiwanie nigdy nie łączy się z '
      'siecią.';

  @override
  String get dictionariesInstalled => 'Zainstalowane';

  @override
  String get dictionariesDownload => 'Pobierz słownik';

  @override
  String get dictionariesSearchHint => 'Szukaj języka';

  @override
  String get dictionariesNoneInstalled =>
      'Nie zainstalowano jeszcze żadnego słownika.';

  @override
  String get dictionariesUnavailable => 'Nie ma jeszcze słowników do pobrania.';

  @override
  String get dictionariesNoMatch => 'Żaden język nie pasuje do wyszukiwania.';

  @override
  String get dictionariesAllInstalled =>
      'Wszystkie dostępne słowniki są zainstalowane.';

  @override
  String dictionaryDefinitions(String language) => 'Definicje: $language';

  @override
  String dictionaryServes(String languages) => 'Dla: $languages';

  @override
  String dictionaryDeleteTitle(String language) => 'Usunąć słownik: $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Zwalnia $size. Możesz go pobrać ponownie.';

  @override
  String get dictionaryUnpacking => 'Rozpakowywanie…';

  @override
  String dictionaryIndexing(int percent) => 'Tworzenie indeksu… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Nie można użyć: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Nie udało się usunąć słownika ($language): $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Język pliku PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'Plik PDF nie podaje swojego języka, więc używany jest pierwszy język '
      'pisowni biblioteki, dopóki nie zmienisz go w panelu znaczeń. Wybór '
      'jest zapamiętywany dla tego pliku.';

  @override
  String get dictionaryNotice =>
      'Słowniki są w folderze danych aplikacji, nie w bibliotece: nie '
      'synchronizują się i nie są notatkami. Indeks słownika odtwarza się '
      'sam, jeśli zostanie usunięty.';

  @override
  String get dictionaryLicense =>
      'Teksty z Wiktionary, CC BY-SA 4.0 i GFDL, wyodrębnione za pomocą '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Nie udało się utworzyć indeksu: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Znaczenie';

  @override
  String get lookUpSelectWord => 'Zaznacz słowo, aby zobaczyć jego znaczenie';

  @override
  String get lookUpCopy => 'Kopiuj definicję';

  @override
  String get lookUpAnnotate => 'Dodaj adnotację z definicją';

  @override
  String get lookUpLanguageTitle => 'Szukaj w języku';

  @override
  String get lookUpBack => 'Wróć do poprzedniego wyszukiwania';

  @override
  String lookUpFromForm(String form) => 'Z formy „$form”';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Z formy „$form”, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags wyrazu „$lemma”';

  @override
  String lookUpFormOfPlain(String lemma) => 'Forma wyrazu „$lemma”';

  @override
  String get lookUpForms => 'Formy';

  @override
  String lookUpAlsoSpelled(String spelling) =>
      'Zapisywane też jako „$spelling”';

  @override
  String get lookUpDefinitionEnglish => 'Definicja po angielsku';

  @override
  String get lookUpDidYouMean => 'Czy chodziło o';

  @override
  String get lookUpNearby => 'Pobliskie hasła';

  @override
  String lookUpNoDefinition(String language) => '$language · brak definicji';

  @override
  String lookUpNotFound(String language) =>
      'Słownik: $language — brak hasła dla tego wyrazu ani formy, od której '
      'można by go wyprowadzić.';

  @override
  String lookUpNoPack(String language) =>
      'Na tym urządzeniu nie ma słownika: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Pobierz $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'lub zmień język';

  @override
  String lookUpNoPackOffered(String language) =>
      'Słownik: $language nie jest jeszcze dostępny do pobrania.';

  @override
  String lookUpUnavailable(String language) =>
      'Nie można użyć słownika: $language.';

  @override
  String get lookUpOpenSettings => 'Otwórz słowniki w Ustawieniach';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'rzeczownik',
    'name': 'nazwa własna',
    'verb': 'czasownik',
    'adj': 'przymiotnik',
    'adv': 'przysłówek',
    'pron': 'zaimek',
    'det': 'określnik',
    'prep': 'przyimek',
    'postp': 'postpozycja',
    'conj': 'spójnik',
    'intj': 'wykrzyknik',
    'num': 'liczebnik',
    'article': 'rodzajnik',
    'particle': 'partykuła',
    'prefix': 'przedrostek',
    'suffix': 'przyrostek',
    'phrase': 'fraza',
    'proverb': 'przysłowie',
    'abbrev': 'skrót',
    'contraction': 'forma ściągnięta',
    'masculine': 'rodzaj męski',
    'feminine': 'rodzaj żeński',
    'neuter': 'rodzaj nijaki',
    'common': 'rodzaj wspólny',
    'singular': 'liczba pojedyncza',
    'plural': 'liczba mnoga',
    'dual': 'liczba podwójna',
    'first-person': 'pierwsza osoba',
    'second-person': 'druga osoba',
    'third-person': 'trzecia osoba',
    'present': 'czas teraźniejszy',
    'past': 'czas przeszły',
    'future': 'czas przyszły',
    'imperfect': 'imperfekt',
    'preterite': 'preteryt',
    'participle': 'imiesłów',
    'infinitive': 'bezokolicznik',
    'gerund': 'gerundium',
    'indicative': 'tryb oznajmujący',
    'subjunctive': 'koniunktiw',
    'conditional': 'tryb warunkowy',
    'imperative': 'tryb rozkazujący',
    'comparative': 'stopień wyższy',
    'superlative': 'stopień najwyższy',
    'diminutive': 'zdrobnienie',
    'nominative': 'mianownik',
    'accusative': 'biernik',
    'genitive': 'dopełniacz',
    'dative': 'celownik',
    'definite': 'określony',
    'indefinite': 'nieokreślony',
    'active': 'strona czynna',
    'passive': 'strona bierna',
    'alternative': 'forma alternatywna',
  };

  @override
  String get shortcutReaderSection => 'Czytanie książek i plików PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nowy schemat blokowy';
  @override
  String get diagramBuilderTitleSequence => 'Nowy diagram sekwencji';
  @override
  String get diagramBuilderTitlePie => 'Nowy wykres kołowy';
  @override
  String get diagramBuilderTitleMindMap => 'Nowa mapa myśli';
  @override
  String get diagramBuilderEditTitleMindMap => 'Edytuj mapę myśli';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mapa myśli. Tematy: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Dodaj temat pod tym';
  @override
  String get diagramBuilderAddTopicBeside => 'Dodaj temat obok tego';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Usunąć ten temat?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Usunięcie go usuwa też tematy pod nim: $count.';
  @override
  String get diagramBuilderShapePlain => 'Bez obrysu';
  @override
  String get diagramBuilderShapeCloud => 'Chmura';
  @override
  String get diagramBuilderShapeBang => 'Wybuch';
  @override
  String get diagramBuilderTitleGantt => 'Nowy wykres Gantta';
  @override
  String get diagramBuilderEditTitleGantt => 'Edytuj wykres Gantta';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Wykres Gantta. Zadania: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Dodaj zadanie, aby zobaczyć wykres.';
  @override
  String get diagramBuilderAddTask => 'Zadanie';
  @override
  String get diagramBuilderAddTaskAfter => 'Dodaj zadanie po tym';
  @override
  String get diagramBuilderTaskStarts => 'Początek';
  @override
  String get diagramBuilderTaskEnds => 'Koniec';
  @override
  String get diagramBuilderTaskPrevious => 'Gdy skończy się poprzednie';
  @override
  String get diagramBuilderTaskOnDate => 'W danym dniu';
  @override
  String diagramBuilderTaskUntil(String name) => 'Do początku: $name';
  @override
  String get diagramBuilderTaskLasts => 'Trwa';
  @override
  String get diagramBuilderTaskHours => 'Godziny';
  @override
  String get diagramBuilderTaskMinutes => 'Minuty';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Zapisz ją jako $format';
  @override
  String get diagramBuilderTaskProgress => 'Postęp';
  @override
  String get diagramBuilderTaskPlanned => 'Zaplanowane';
  @override
  String get diagramBuilderTaskActive => 'W toku';
  @override
  String get diagramBuilderTaskDone => 'Gotowe';
  @override
  String get diagramBuilderTaskCritical => 'Krytyczne';
  @override
  String get diagramBuilderTaskMilestone => 'Kamień milowy';
  @override
  String get diagramBuilderDaysOff => 'Dni wolne';
  @override
  String get diagramBuilderDayOff => 'Data';
  @override
  String get diagramBuilderAxisFormat => 'Daty na osi';
  @override
  String get diagramBuilderTitleTimeline => 'Nowa oś czasu';
  @override
  String get diagramBuilderEditTitleTimeline => 'Edytuj oś czasu';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Oś czasu. Okresy: $periods. Wydarzenia: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Dodaj okres, aby zobaczyć oś czasu.';
  @override
  String get diagramBuilderAddPeriod => 'Okres';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Usunąć ten okres?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Usunięcie go usuwa też jego wydarzenia: $count.';
  @override
  String get diagramBuilderTitleState => 'Nowy diagram stanów';
  @override
  String get diagramBuilderEditTitleState => 'Edytuj diagram stanów';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagram stanów. Stany: $states. Strzałki: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Dodaj stan, aby zobaczyć diagram.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stany $count';
  @override
  String get diagramBuilderAddState => 'Stan';
  @override
  String get diagramBuilderAddStateAfter => 'Dodaj stan po tym';
  @override
  String get diagramBuilderAddStateBeside => 'Dodaj stan obok tego';
  @override
  String get diagramBuilderShapeStart => 'Początek';
  @override
  String get diagramBuilderShapeEnd => 'Koniec';
  @override
  String get diagramBuilderShapeFork => 'Rozwidlenie lub połączenie';
  @override
  String get diagramBuilderNoStates => 'Brak stanów. Dodaj jeden poniżej.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Brak strzałek. Połącz dwa stany przyciskiem Strzałka.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Usunąć ten stan?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stany w grupie: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Brak grup. Grupa to stan, który zawiera inne.';
  @override
  String diagramBuilderNoteOn(String name) => 'Notatka do: $name';
  @override
  String get diagramBuilderClose => 'Zamknij';
  @override
  String get diagramBuilderInsert => 'Wstaw';
  @override
  String get diagramBuilderDiscardTitle => 'Odrzucić ten diagram?';
  @override
  String get diagramBuilderDiscardBody =>
      'To, co tu powstało, nie jest jeszcze w notatce.';
  @override
  String get diagramBuilderDiscard => 'Odrzuć';
  @override
  String get diagramBuilderKeepEditing => 'Edytuj dalej';
  @override
  String get diagramBuilderPreviewCaption =>
      'Narysowane przez Niman, tak jak pojawi się w notatce';
  @override
  String get diagramBuilderMermaidText => 'Tekst Mermaid';
  @override
  String get diagramBuilderFit => 'Dopasuj do widoku';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Schemat blokowy. Kroki: $steps. Strzałki: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagram sekwencji. Uczestnicy: $participants. Wiadomości i notatki: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Wykres kołowy. Wycinki: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Dodaj krok, aby zobaczyć schemat blokowy.';
  @override
  String get diagramBuilderEmptySequence =>
      'Dodaj uczestnika, aby zobaczyć diagram.';
  @override
  String get diagramBuilderEmptyPie =>
      'Dodaj wycinek o wartości większej niż zero, aby zobaczyć wykres.';
  @override
  String get diagramBuilderCannotDraw => 'Tego nie można jeszcze narysować.';
  @override
  String get diagramBuilderMore => 'Więcej działań';
  @override
  String get diagramBuilderDragHandle => 'Przeciągnij, aby zmienić kolejność';
  @override
  String get diagramBuilderLabel => 'Etykieta';
  @override
  String get diagramBuilderText => 'Tekst';
  @override
  String get diagramBuilderFrom => 'Od';
  @override
  String get diagramBuilderTo => 'Do';
  @override
  String get diagramBuilderTitle => 'Tytuł';
  @override
  String get diagramBuilderShowValues => 'Pokaż wartości';
  @override
  String get diagramBuilderSlices => 'Wycinki';
  @override
  String diagramBuilderTotal(String total) => 'Razem: $total';
  @override
  String get diagramBuilderAddSlice => 'Wycinek';
  @override
  String get diagramBuilderValue => 'Wartość';
  @override
  String get diagramBuilderValueDown => 'Zmniejsz wartość';
  @override
  String get diagramBuilderValueUp => 'Zwiększ wartość';
  @override
  String get diagramBuilderValueInvalid => 'Wpisz liczbę większą niż zero';
  @override
  String get diagramBuilderDirection => 'Kierunek';
  @override
  String get diagramBuilderDirectionDown => 'W dół';
  @override
  String get diagramBuilderDirectionRight => 'W prawo';
  @override
  String get diagramBuilderDirectionUp => 'W górę';
  @override
  String get diagramBuilderDirectionLeft => 'W lewo';
  @override
  String diagramBuilderStepsTab(int count) => 'Kroki $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Strzałki $count';
  @override
  String get diagramBuilderAddStep => 'Krok';
  @override
  String get diagramBuilderAddChoice => 'Decyzja';
  @override
  String get diagramBuilderAddArrow => 'Strzałka';
  @override
  String get diagramBuilderShape => 'Kształt';
  @override
  String get diagramBuilderShapeBox => 'Prostokąt';
  @override
  String get diagramBuilderShapeRounded => 'Zaokrąglony prostokąt';
  @override
  String get diagramBuilderShapePill => 'Pigułka';
  @override
  String get diagramBuilderShapeChoice => 'Decyzja';
  @override
  String get diagramBuilderShapeCircle => 'Koło';
  @override
  String get diagramBuilderNoSteps => 'Brak kroków. Dodaj pierwszy poniżej.';
  @override
  String get diagramBuilderNoArrows =>
      'Brak strzałek. Połącz dwa kroki przyciskiem Strzałka.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Usunąć ten krok?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Usunięcie go usuwa też strzałki, które do niego prowadzą: $arrows.';
  @override
  String get diagramBuilderEdit => 'Edytuj';
  @override
  String get diagramBuilderNewArrow => 'Nowa strzałka';
  @override
  String get diagramBuilderEditArrow => 'Edytuj strzałkę';
  @override
  String get diagramBuilderSwap => 'Zamień początek i koniec';
  @override
  String get diagramBuilderLine => 'Linia';
  @override
  String get diagramBuilderLineSolid => 'Ciągła';
  @override
  String get diagramBuilderLineDotted => 'Kropkowana';
  @override
  String get diagramBuilderLineThick => 'Gruba';
  @override
  String get diagramBuilderLineHidden => 'Ukryta';
  @override
  String get diagramBuilderEnds => 'Końce';
  @override
  String get diagramBuilderEndsArrow => 'Strzałka';
  @override
  String get diagramBuilderEndsBoth => 'W obie strony';
  @override
  String get diagramBuilderEndsNone => 'Brak';
  @override
  String get diagramBuilderEndsCircle => 'Kółko';
  @override
  String get diagramBuilderEndsCross => 'Krzyżyk';
  @override
  String get diagramBuilderArrowAdd => 'Dodaj strzałkę';
  @override
  String get diagramBuilderArrowSave => 'Zapisz';
  @override
  String get diagramBuilderAddAfter => 'Dodaj krok po tym';
  @override
  String get diagramBuilderAddBeside => 'Dodaj krok obok tego';

  @override
  String get diagramBuilderDrawingTab => 'Rysunek';

  @override
  String get diagramBuilderListTab => 'Lista';

  @override
  String get diagramBuilderDragToConnect => 'Przeciągnij, aby połączyć';

  @override
  String get diagramBuilderAddParticipantAfter => 'Dodaj uczestnika po tym';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Podwójne koło';
  @override
  String get diagramBuilderShapeSubroutine => 'Podproces';
  @override
  String get diagramBuilderShapeDatabase => 'Baza danych';
  @override
  String get diagramBuilderShapeHexagon => 'Sześciokąt';
  @override
  String get diagramBuilderShapeFlag => 'Flaga';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Równoległobok pochylony w prawo';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Równoległobok pochylony w lewo';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapez';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Odwrócony trapez';
  @override
  String get diagramBuilderColour => 'Kolor';
  @override
  String get diagramBuilderColourNone => 'Brak';
  @override
  String get diagramBuilderColourGrey => 'Szary';
  @override
  String get diagramBuilderColourRed => 'Czerwony';
  @override
  String get diagramBuilderColourOrange => 'Pomarańczowy';
  @override
  String get diagramBuilderColourYellow => 'Żółty';
  @override
  String get diagramBuilderColourGreen => 'Zielony';
  @override
  String get diagramBuilderColourTeal => 'Morski';
  @override
  String get diagramBuilderColourBlue => 'Niebieski';
  @override
  String get diagramBuilderColourPurple => 'Fioletowy';
  @override
  String get diagramBuilderColourOther => 'Inny…';
  @override
  String get diagramBuilderColourCustom => 'Własny';
  @override
  String diagramBuilderColourClass(String name) => 'Klasa: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupy $count';
  @override
  String get diagramBuilderGroup => 'Grupa';
  @override
  String get diagramBuilderGroupNone => 'Bez grupy';
  @override
  String get diagramBuilderGroupNew => 'Nowa grupa';
  @override
  String diagramBuilderGroupSteps(int count) => 'Kroki w grupie: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Brak grup. Grupa to ramka z tytułem wokół kilku kroków.';
  @override
  String get diagramBuilderDirectionAsChart => 'Jak schemat';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Usunąć tę grupę?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Jej zawartość zostanie. Znikną też strzałki połączone z grupą: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Usunąć niektóre strzałki?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Strzałka nie może dotykać pustej grupy ani łączyć grupy z tym, co jest '
      'w środku. Strzałki do usunięcia: $arrows.';
  @override
  String get diagramBuilderKept => 'Zachowane bez zmian';
  @override
  String diagramBuilderKeptAfter(String name) => 'Po: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Na początku';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Alternatywy';
  @override
  String get diagramBuilderBlockOpt => 'Opcjonalnie';
  @override
  String get diagramBuilderBlockLoop => 'Pętla';
  @override
  String get diagramBuilderBlockPar => 'Równolegle';
  @override
  String get diagramBuilderBlockCritical => 'Krytyczny';
  @override
  String get diagramBuilderBlockBreak => 'Przerwanie';
  @override
  String get diagramBuilderBlockRect => 'Kolorowe tło';
  @override
  String get diagramBuilderBlockSection => 'Sekcja';
  @override
  String get diagramBuilderBlockAddSection => 'Dodaj sekcję';
  @override
  String diagramBuilderBlockEnd(String block) => 'Koniec bloku: $block';
  @override
  String get diagramBuilderBlockWrap => 'Umieść w bloku';
  @override
  String get diagramBuilderActivationStart => 'Staje się aktywny';
  @override
  String get diagramBuilderActivationEnd => 'Przestaje być aktywny';
  @override
  String get diagramBuilderActivity => 'Aktywność';
  @override
  String get diagramBuilderActivityNone => 'Bez zmian';
  @override
  String get diagramBuilderActivityReceiver => 'Odbiorca staje się aktywny';
  @override
  String get diagramBuilderActivitySender => 'Nadawca przestaje być aktywny';
  @override
  String get diagramBuilderActivityStray =>
      'Tutaj nie był aktywny, więc inne aplikacje Mermaid odrzucają ten '
      'diagram.';
  @override
  String get diagramBuilderNumbering => 'Numery wiadomości';
  @override
  String get diagramBuilderNumberingOn => 'Widoczne odtąd';
  @override
  String get diagramBuilderNumberingOff => 'Ukryte odtąd';
  @override
  String get diagramBuilderNumberingStart => 'Pierwszy numer';
  @override
  String get diagramBuilderNumberingStep => 'Przyrost';
  @override
  String get diagramBuilderBox => 'Ramka';
  @override
  String get diagramBuilderBoxNone => 'Bez ramki';
  @override
  String get diagramBuilderBoxNew => 'Nowa ramka';
  @override
  String get diagramBuilderParticipants => 'Kto bierze udział';
  @override
  String get diagramBuilderParticipant => 'Uczestnik';
  @override
  String get diagramBuilderActor => 'Aktor';
  @override
  String get diagramBuilderName => 'Nazwa';
  @override
  String get diagramBuilderMoveLeft => 'Przesuń w lewo';
  @override
  String get diagramBuilderMoveRight => 'Przesuń w prawo';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Usunąć tego uczestnika?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Usunięcie go usuwa też wiadomości i notatki, które go wymieniają: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Usuń';
  @override
  String get diagramBuilderMessages => 'Wiadomości, w kolejności';
  @override
  String get diagramBuilderNoMessages => 'Brak wiadomości.';
  @override
  String get diagramBuilderAddMessage => 'Wiadomość';
  @override
  String get diagramBuilderAddNote => 'Notatka';
  @override
  String get diagramBuilderReply => 'Odpowiedź';
  @override
  String get diagramBuilderMessageKind => 'Styl strzałki';
  @override
  String get diagramBuilderMsgRequest => 'Żądanie';
  @override
  String get diagramBuilderMsgLine => 'Linia';
  @override
  String get diagramBuilderMsgDashedLine => 'Linia przerywana';
  @override
  String get diagramBuilderMsgCross => 'Krzyżyk';
  @override
  String get diagramBuilderMsgDashedCross => 'Krzyżyk przerywany';
  @override
  String get diagramBuilderMsgAsync => 'Asynchroniczna';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asynchroniczna przerywana';
  @override
  String get diagramBuilderNotePlacement => 'Gdzie';
  @override
  String get diagramBuilderNoteLeft => 'Po lewej od';
  @override
  String get diagramBuilderNoteRight => 'Po prawej od';
  @override
  String get diagramBuilderNoteOver => 'Nad';
  @override
  String get diagramBuilderNoteAcross => 'Do';
  @override
  String get diagramBuilderNoteAcrossNone => 'Tylko jeden';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Edytuj schemat blokowy';
  @override
  String get diagramBuilderEditTitleSequence => 'Edytuj diagram sekwencji';
  @override
  String get diagramBuilderEditTitlePie => 'Edytuj wykres kołowy';
  @override
  String get diagramBuilderSave => 'Zapisz';
  @override
  String get diagramEdit => 'Edytuj diagram';
  @override
  String get diagramEditAsText => 'Edytuj jako tekst';
  @override
  String get diagramSaveImage => 'Zapisz jako obraz';
  @override
  String get diagramRefusedTitle => 'Tego diagramu nie można tu edytować';
  @override
  String diagramRefusedLine(int line, String reason) => 'Wiersz $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Ten diagram ma zbyt wiele wierszy, by wygodnie edytować go tutaj. '
      'Edytuj go jako tekst.';
  @override
  String get diagramRefusedNested =>
      'Ten diagram znajduje się w cytacie lub na liście, do których edytor '
      'wizualny nie sięga. Edytuj go jako tekst.';
  @override
  String get diagramChangedTitle => 'Diagram się zmienił';
  @override
  String get diagramChangedBody =>
      'Diagram w notatce to nie ten, który otwarto: w międzyczasie został '
      'zmieniony. Zapisanie nadpisałoby tę zmianę.';
  @override
  String get diagramChangedAddBelow => 'Dodaj poniżej jako nowy diagram';
  @override
  String get diagramIssueComment =>
      'Zawiera komentarz (wiersz zaczynający się od %%).';
  @override
  String get diagramIssueDirective => 'Zawiera dyrektywę %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Zawiera blok front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Zawiera wiersz stylu, którego edytor wizualny nie może powiązać z tym, '
      'co on styluje (class lub linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Zawiera subgraph, którego edytor wizualny nie może zachować: o nazwie '
      'już użytej, pusty ze strzałką do niego albo kierunek poza jakimkolwiek '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'Zawiera else, and, option lub end, które nie pasuje do swojego bloku.';
  @override
  String get diagramIssueGroup =>
      'Zawiera box, który jest pusty lub obejmuje coś więcej niż uczestników '
      'obok siebie.';
  @override
  String get diagramIssueLifeline =>
      'Uczestnik jest tworzony lub usuwany w trakcie (create lub destroy).';
  @override
  String get diagramIssueMetadata =>
      'Zawiera tekst dostępności, którego edytor wizualny nie zachowuje.';
  @override
  String get diagramIssueEdge =>
      'Strzałka jest zapisana w stylu, którego edytor wizualny nie oferuje.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Coś jest zdefiniowane dwa razy, na dwa różne sposoby.';
  @override
  String get diagramIssueMessageArrow =>
      'Wiadomość używa strzałki, której edytor wizualny nie oferuje.';
  @override
  String get diagramIssueNotePlacement =>
      'Notatka jest umieszczona przy uczestnikach w sposób, którego edytor '
      'wizualny nie oferuje.';
  @override
  String get diagramIssueIdentifier =>
      'Identyfikatora nie można zachować w obecnej postaci.';
  @override
  String get diagramIssueValue => 'Wycinek ma wartość nie większą niż zero.';
  @override
  String get diagramIssueUnknownStatement =>
      'Edytor wizualny nie zna tej instrukcji.';
  @override
  String get diagramIssueSyntaxError =>
      'Mermaid nie może odczytać tego wiersza.';
  @override
  String get diagramIssueWrongKind =>
      'Dla tego rodzaju diagramu nie ma formularza.';
  @override
  String get diagramIssueNotEquivalent =>
      'Edytor wizualny nie mógł zapisać tego diagramu z powrotem dokładnie '
      'tak, jak jest narysowany.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Wymaga kursora w wykresie kołowym, schemacie blokowym lub diagramie '
      'sekwencji';
  @override
  String get commandNeedReadsAloud =>
      'Wymaga urządzenia, które potrafi czytać na głos';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Strona $page z $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Strony $first–$last z $pages · $percent%';
  @override
  String get comicLookTitle => 'Wygląd komiksów';
  @override
  String get comicMoreTooltip => 'Więcej dla tego komiksu';
  @override
  String get comicProgressHint =>
      'Dotknij lub przeciągnij, aby przejść do strony';
  @override
  String get comicAppliesTo => 'Dotyczy';
  @override
  String get comicScopeThis => 'Tego komiksu';
  @override
  String get comicScopeLibrary => 'Wszystkich komiksów w tej bibliotece';
  @override
  String get comicScopeDevice => 'Wszystkich komiksów otwartych z zewnątrz';
  @override
  String comicScopeThisHint(String name) =>
      '$name: te wybory dotyczą tylko tego komiksu.';
  @override
  String get comicScopeLibraryHint =>
      'Punkt wyjścia każdego komiksu w tej bibliotece.';
  @override
  String get comicScopeDeviceHint =>
      'Punkt wyjścia każdego komiksu otwartego spoza biblioteki, na tym '
      'urządzeniu.';
  @override
  String get comicModeTitle => 'Czytanie';
  @override
  String get comicModePages => 'Jedna strona naraz';
  @override
  String get comicModeStream => 'Ciągły strumień';
  @override
  String get comicWidthTitle => 'Szerokość stron';
  @override
  String get comicWidthAutomatic => 'Automatyczna';
  @override
  String get comicWidthCustom => 'Własna';
  @override
  String get comicWidthWindow => 'Całe okno';
  @override
  String get comicWidthHint => 'Na węższym ekranie strony go wypełniają.';
  @override
  String get comicAxisTitle => 'Strony zmieniają się';
  @override
  String get comicAxisHorizontal => 'Poziomo';
  @override
  String get comicAxisVertical => 'Pionowo';
  @override
  String get comicDirectionTitle => 'Kierunek';
  @override
  String get comicDirectionLtr => 'Od lewej do prawej';
  @override
  String get comicDirectionRtl => 'Od prawej do lewej';
  @override
  String get comicSpreadsTitle => 'Rozkładówki';
  @override
  String get comicSpreadsNever => 'Nigdy';
  @override
  String get comicSpreadsWide => 'Na szerokim ekranie';
  @override
  String get comicSpreadsAlways => 'Zawsze';
  @override
  String get comicCoverAloneTitle => 'Okładka osobno';
  @override
  String get comicCoverAloneHint =>
      'Przesuwa pary o jedną stronę, jeśli rozkładówki nie pasują.';
  @override
  String get comicRecognisedManga =>
      'Rozpoznany jako manga na podstawie ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Rozpoznany jako webtoon';
  @override
  String get comicRecognisedStrips => 'Jego strony to długie paski';
  @override
  String get comicUseLibraryLook => 'Użyj wyglądu biblioteki';
  @override
  String get comicUseDeviceLook => 'Użyj wyglądu komiksów otwartych z zewnątrz';
  @override
  String get comicLookSubtitle => 'Strony lub strumień, kierunek, motyw';
  @override
  String comicPageLabel(int page) => 'Strona $page';
  @override
  String get comicCopyAreaLink => 'Kopiuj link do tego obszaru';
  @override
  String get annotationPictureHint =>
      'Obraz trafia do notatki, zapisany w katalogu '
      'załączników, z linkiem powrotnym tutaj.';
  @override
  String get annotationPictureFailed =>
      'Nie udało się utworzyć obrazu dla tej adnotacji.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalogi';
  @override
  String get shelfYourLibrary => 'twoja biblioteka';
  @override
  String get featureOffCatalogs => 'Wyłączone: tylko książki samej biblioteki';
  @override
  String get shelfAddCatalog => 'Dodaj katalog';
  @override
  String get shelfNoCatalogs =>
      'Brak katalogów. Dodaj jeden, aby przeglądać jego książki.';
  @override
  String get catalogEdit => 'Edytuj';
  @override
  String get catalogEditTitle => 'Edycja katalogu';
  @override
  String get catalogRemove => 'Usuń';
  @override
  String catalogRemoveTitle(String name) => 'Usunąć „$name”?';
  @override
  String get catalogRemoveBody =>
      'Katalog zniknie z biblioteki na wszystkich urządzeniach, a jego hasło '
      'z tego. Pobrane już książki zostaną.';
  @override
  String get catalogAddressLabel => 'Adres katalogu';
  @override
  String get catalogName => 'Nazwa';
  @override
  String get catalogPasswordNote =>
      'Hasło zostaje na tym urządzeniu, w bezpiecznym magazynie systemu. '
      'Nazwa, adres i użytkownik katalogu podróżują z biblioteką: inne '
      'urządzenia pytają tylko o hasło.';
  @override
  String get catalogTry => 'Wypróbuj';
  @override
  String get catalogAdd => 'Dodaj';
  @override
  String get catalogPlainWarning =>
      'Adres to http://: hasło i książki są przesyłane bez szyfrowania. W '
      'sieci domowej lub przez VPN to w porządku.';
  @override
  String catalogFound(String title) => 'Katalog OPDS „$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'Katalog OPDS „$title”. Wymaga użytkownika i hasła.';
  @override
  String get catalogNeedsCredentials => 'Katalog wymaga użytkownika i hasła.';
  @override
  String get catalogCredentialsRefused =>
      'Katalog nie przyjął tego użytkownika i hasła.';
  @override
  String get catalogNotOpds => 'Ten adres odpowiada, ale nie katalogiem OPDS.';
  @override
  String get catalogNotFound => 'Pod tym adresem nic nie ma.';
  @override
  String get catalogUnreachable => 'Nie można połączyć się z katalogiem.';
  @override
  String get catalogAddressEmpty => 'Wpisz adres katalogu.';
  @override
  String get catalogAddressScheme =>
      'Adres musi zaczynać się od http:// lub https://.';
  @override
  String get catalogAddressCredentials =>
      'Nie wpisuj użytkownika i hasła w adresie: mają osobne pola.';
  @override
  String get catalogAddressInvalid => 'To nie jest adres internetowy.';
  @override
  String catalogPasswordTitle(String name) => 'Hasło do „$name”';
  @override
  String catalogPasswordPrompt(String user) =>
      'To urządzenie nie ma jeszcze hasła dla $user. Zostanie tutaj, w '
      'bezpiecznym magazynie systemu.';
  @override
  String get catalogEnterPassword => 'Wpisz hasło';
  @override
  String get catalogBack => 'Wstecz';
  @override
  String get catalogSearchHint => 'Szukaj w katalogu';
  @override
  String get catalogEmpty => 'Nic tu nie ma.';
  @override
  String get catalogMoreFailed => 'Nie udało się wczytać następnej strony.';
  @override
  String get catalogStateDrm => 'Chronione DRM: Niman nie może tego otworzyć';
  @override
  String get catalogStateNoFormat =>
      'Brak formatu, który Niman potrafi otworzyć';
  @override
  String catalogDownloading(String percent) => 'Pobieranie $percent%';
  @override
  String get catalogDownloadingUnknown => 'Pobieranie…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'nie otwiera się w Niman';
  @override
  String catalogFromCatalog(String name) => 'Z katalogu $name';
  @override
  String get catalogDownloadIntoLibrary => 'Pobierz do biblioteki';
  @override
  String get tabShelf => 'Książki';
  @override
  String get shelfInLibrary => 'W bibliotece';
  @override
  String shelfFromCatalog(String name) => 'z $name';
  @override
  String get shelfFromACatalog => 'z katalogu';
  @override
  String get shelfReading => 'W trakcie czytania';
  @override
  String get shelfAll => 'Wszystkie';
  @override
  String get shelfFound => 'Znalezione';
  @override
  String get shelfUnread => 'Nieprzeczytane';
  @override
  String get shelfRead => 'Przeczytane';
  @override
  String get shelfComics => 'Komiksy';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Stan czytania';
  @override
  String get shelfRating => 'Ocena';
  @override
  String get shelfRatingAny => 'Dowolna ocena';
  @override
  String get shelfRated => 'Ocenione';
  @override
  String get shelfUnrated => 'Bez oceny';
  @override
  String shelfStarsAtLeast(int stars) => '$stars gwiazdki lub więcej';
  @override
  String shelfStars(int stars) => '$stars z 5 gwiazdek';

  @override
  String shelfChapters(int count) => '$count rozdz.';
  @override
  String get shelfWithReview => 'Z recenzją';
  @override
  String get shelfWithHighlights => 'Z zaznaczeniami';
  @override
  String get shelfOrigin => 'Pochodzenie';
  @override
  String get shelfOriginAny => 'Dowolne pochodzenie';
  @override
  String get shelfInFolderOnly => 'Tylko w folderze';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Dowolny autor';
  @override
  String get shelfSeries => 'Seria';
  @override
  String get shelfSeriesAny => 'Dowolna seria';
  @override
  String get shelfFindName => 'Znajdź nazwę';
  @override
  String get shelfYourRating => 'Twoja ocena';
  @override
  String get shelfRatingHint =>
      'Dotknij ponownie wybranej gwiazdki, aby ją usunąć';
  @override
  String get shelfReview => 'Recenzja';
  @override
  String get shelfReviewHint => 'Co o niej sądzisz?';
  @override
  String get shelfReviewWhere =>
      'Przechowywana na początku notatki z adnotacjami książki';
  @override
  String shelfReadOn(String date) => 'Przeczytano $date';
  @override
  String get shelfMarkRead => 'Oznacz jako przeczytaną';
  @override
  String get shelfMarkUnread => 'Oznacz jako nieprzeczytaną';
  @override
  String get shelfReadAgain => 'Czytaj ponownie od początku';
  @override
  String get shelfBookDetails => 'O książce';
  @override
  String get shelfVerdictFailed => 'Nie udało się zapisać notatki książki';
  @override
  String get shelfSaveCopy => 'Zapisz kopię…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Nie udało się dla $failed z $total książek';
  @override
  String get shelfTrashOff =>
      'Kosz jest wyłączony: usuniętej tutaj książki nie dałoby się przywrócić';
  @override
  String get shelfOpenPlace => 'Otwórz miejsce';
  @override
  String get shelfSearch => 'Szukaj w książkach';
  @override
  String get shelfSearchHint => 'Tytuł lub autor';
  @override
  String get shelfSort => 'Sortuj według';
  @override
  String get shelfSortLastRead => 'Ostatnio czytane';
  @override
  String get shelfSortUnread => 'Najpierw nieprzeczytane';
  @override
  String get shelfSortTitle => 'Tytuł';
  @override
  String get shelfSortAdded => 'Data dodania';
  @override
  String get shelfSortChapters => 'Rozdziały';
  @override
  String get shelfFilters => 'Filtry';
  @override
  String get shelfClearFilters => 'Wyczyść filtry';
  @override
  String get shelfNoBooks =>
      'Nie ma jeszcze książek. EPUB-y, PDF-y i komiksy z biblioteki pojawiają '
      'się tutaj.';
  @override
  String get shelfNoMatch => 'Żadna książka nie pasuje do tych filtrów.';
  @override
  String get shelfLoadFailed => 'Nie udało się odczytać książek.';
  @override
  String get catalogStorageFull => 'Na urządzeniu nie ma już miejsca.';
  @override
  String get catalogStorageFailed =>
      'Do folderu biblioteki nie można zapisywać.';
  @override
  String get catalogDownloadNotBook => 'Katalog nie przysłał książki.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title” nie została pobrana. $reason';
  @override
  String get booksFolderDefault => 'Książki';
  @override
  String get unknownAuthorFolder => 'Nieznany autor';
  @override
  String get catalogDownloadFolderTitle => 'Folder pobranych książek';
  @override
  String get catalogDownloadFolderHint =>
      'Książki trafiają tutaj, po jednym folderze na autora.';
  @override
  String get catalogReadOnline => 'Czytaj online';
  @override
  String get catalogPageNotPicture => 'Katalog nie przysłał obrazu.';
  @override
  String get catalogPagesNotListed =>
      'Katalog nie przysłał listy stron tego komiksu.';
  @override
  String get catalogPublicTitle => 'Katalogi publiczne';
  @override
  String get catalogPublicAdded => 'Dodano';
  @override
  String get catalogPublicGutenberg =>
      'Darmowe książki w domenie publicznej, w wielu językach';
  @override
  String get catalogPublicTextos => 'Darmowa klasyka literatury po hiszpańsku';
  @override
  String get catalogPublicWolneLektury =>
      'Darmowa literatura polska i lektury szkolne';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Jak';
  @override
  String get convertWhere => 'Gdzie';
  @override
  String get convertHowBooks => 'Jak, dla książek';
  @override
  String get convertHowFile => 'Jeden plik na notatkę';
  @override
  String get convertHowFileDetail => 'Podfoldery zostają bez zmian';
  @override
  String get convertHowBook => 'Jedna książka';
  @override
  String get convertHowBookDetail => 'Każda notatka to rozdział';
  @override
  String get convertHowZip => 'Wszystko w jednym pliku zip';
  @override
  String get convertHowZipDetail => 'Jeden plik do wysłania';
  @override
  String get convertHowOnePdf => 'Jeden PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Każda notatka na nowej stronie, najpierw spis treści';
  @override
  String get convertReasonPdfTooLarge =>
      'Notatki są za duże na jeden PDF. Utwórz zip.';
  @override
  String get convertPerChapterBooks => 'Folder dla każdej książki';
  @override
  String get convertWhereOutsideFiles => 'W nowym folderze, w wybranym miejscu';
  @override
  String get convertWhereOutsideMixed =>
      'Tylko pliki notatek; książki i strony internetowe stają się notatkami '
      'w bibliotece';
  @override
  String convertWhereLibraryAt(String folder) =>
      'W $folder · dotknij, aby zmienić';
  @override
  String get convertWhereBeside => 'Obok oryginałów';
  @override
  String get convertWhereBesideDetail => 'Każdy wynik obok swojego pliku';
  @override
  String convertLeftOut(String names) =>
      'Nie ma czego konwertować, pominięto: $names';
  @override
  String convertKindNotes(int n) => 'Notatki: $n';
  @override
  String convertKindBooks(int n) => 'Książki: $n';
  @override
  String convertKindPages(int n) => 'Strony internetowe: $n';
  @override
  String get convertOriginalsStay => 'Oryginały zostają tam, gdzie są.';
  @override
  String get convertCounting => 'Liczenie notatek…';
  @override
  String get convertNoNotes => 'Nie ma tu notatek do skonwertowania.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Nie udało się odczytać pliku.';
  @override
  String get convertReasonPrint => 'Nie udało się wydrukować strony.';
  @override
  String get convertReasonOther => 'Coś poszło nie tak z tym plikiem.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Zatrzymaj';
  @override
  String get convertStopping => 'Zatrzymywanie…';
  @override
  String get convertPaused => 'Wstrzymano, gdy aplikacja działa w tle';
  @override
  String get convertPreparing => 'Przygotowywanie…';
  @override
  String get convertBusy => 'Trwa już inna konwersja.';
  @override
  String get convertReportDone => 'Konwersja zakończona';
  @override
  String get convertReportProblems =>
      'Niektóre pliki nie zostały skonwertowane';
  @override
  String get convertReportStopped => 'Konwersja zatrzymana';
  @override
  String get convertReportNone => 'Nic nie zostało skonwertowane';
  @override
  String convertReportConverted(int n) => 'Skonwertowano: $n';
  @override
  String convertReportIn(String place) => 'W $place';
  @override
  String convertReportFailed(int n) => 'Nie skonwertowano: $n';
  @override
  String convertReportNotReached(int n) => 'Nieobsłużone: $n';
  @override
  String get convertReportDiskFull =>
      'Dysk jest pełny, więc reszta nie została skonwertowana.';
  @override
  String get convertReportNoEngine =>
      'Drukarki PDF już nie ma, więc reszta nie została skonwertowana.';
  @override
  String get convertClose => 'Zamknij';
  @override
  String get convertNeedsLibrary => 'Otwórz bibliotekę, aby konwertować pliki.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Konwersja nie powiodła się: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Konwertuj…';
  @override
  String get convertLibraryCommand => 'Konwertuj bibliotekę…';
  @override
  String get convertBookCommand => 'Konwertuj książkę…';
  @override
  String get convertPageCommand => 'Konwertuj stronę internetową…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Załączniki';
  @override
  String get attachmentsManage => 'Zarządzaj załącznikami';
  @override
  String get attachmentsManageSubtitle =>
      'Wszystkie pliki biblioteki z rozmiarem i notatkami, które ich używają';
  @override
  String attachmentsSummary(int count, String size) => count == 1
      ? '$count plik, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count pliki, $size'
      : '$count plików, $size';
  @override
  String get attachmentsNone => 'Nie ma jeszcze załączników';
  @override
  String get attachmentsImages => 'Obrazy';
  @override
  String get attachmentsAudio => 'Dźwięk';
  @override
  String get attachmentsDocuments => 'Dokumenty';
  @override
  String get attachmentsOther => 'Inne';
  @override
  String get attachmentsUnused => 'Nieużywane';
  @override
  String get attachmentsDuplicates => 'Duplikaty';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Używany w $notes notatce' : 'Używany w $notes notatkach';
  @override
  String attachmentNotes(int notes) => notes == 1
      ? '$notes notatka'
      : notes % 10 >= 2 &&
            notes % 10 <= 4 &&
            (notes % 100 < 12 || notes % 100 > 14)
      ? '$notes notatki'
      : '$notes notatek';
  @override
  String get attachmentNotUsed => 'Nieużywany';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count nieużywany plik, $size'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? '$count nieużywane pliki, $size'
      : '$count nieużywanych plików, $size';
  @override
  String get attachmentsUnusedNone => 'Wszystkie pliki są używane';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteka jest jeszcze odczytywana. Nieużywane pliki pojawią się, '
      'gdy to się skończy.';
  @override
  String get attachmentsUnusedBooks =>
      'Książki, PDF-y i komiksy nigdy się tu nie pojawiają.';
  @override
  String get attachmentNoUse => 'Nie znaleziono użycia';
  @override
  String get attachmentsCheckFirst => 'Najpierw sprawdź';
  @override
  String get attachmentsCheckFirstHint =>
      'Żaden link tu nie prowadzi, ale nazwa występuje w tekście notatki.';
  @override
  String attachmentNamedIn(String note) => 'Wspomniany w notatce $note';
  @override
  String get attachmentNamedInTrash => 'Wspomniany w notatce w koszu';
  @override
  String attachmentsTrashed(int count) => 'Przeniesiono do kosza: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Trwale usunąć $count plik ($size)?'
      : count % 10 >= 2 &&
            count % 10 <= 4 &&
            (count % 100 < 12 || count % 100 > 14)
      ? 'Trwale usunąć $count pliki ($size)?'
      : 'Trwale usunąć $count plików ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Kosz w tej bibliotece jest wyłączony, więc plików nie będzie można '
      'przywrócić. Starsze wersje notatek nie są sprawdzane: któraś może '
      'nadal o nich wspominać.';
  @override
  String attachmentsKept(int count) => 'Zachowano, bo coś ich używa: $count';
  @override
  String get attachmentsNotSaved =>
      'Nie udało się zapisać otwartej notatki, więc niczego nie przeniesiono.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grupa, do odzyskania $size'
      : groups % 10 >= 2 &&
            groups % 10 <= 4 &&
            (groups % 100 < 12 || groups % 100 > 14)
      ? '$groups grupy, do odzyskania $size'
      : '$groups grup, do odzyskania $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Pliki o tym samym rozmiarze są odczytywane i porównywane.';
  @override
  String get attachmentsDuplicatesFind => 'Znajdź duplikaty';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Odczytywanie plików: $done z $total';
  @override
  String get attachmentsDuplicatesNone => 'Żaden plik się nie powtarza';
  @override
  String attachmentIdentical(int count, String size) =>
      'Identyczne pliki: $count, każdy $size';
  @override
  String get attachmentKeepOne => 'Zachowaj jeden';
  @override
  String get attachmentsKeepOneHint =>
      'Notatki, które używają innych kopii, będą wskazywać zachowany plik, a '
      'kopie trafią do kosza.';
  @override
  String get attachmentsStayTitle => 'Niektóre kopie zostają';
  @override
  String get attachmentUsedElsewhere => 'Używany poza notatkami';
  @override
  String get attachmentNameUnsure => 'Tej nazwy nie da się wyszukać';
  @override
  String get attachmentsUnusedUnread =>
      'Nie udało się odczytać wszystkich plików, więc nie wiadomo, które są '
      'nieużywane. Niczego nie przeniesiono.';
  @override
  String attachmentFrees(String size) => 'Zwalnia $size';
  @override
  String get attachmentStayLink => 'Nie udało się zmienić linku do pliku';
  @override
  String get attachmentStayNamed => 'Nazwa nadal występuje w tekście';
  @override
  String get attachmentStayChanged => 'To już nie jest ten sam plik';
  @override
  String get attachmentStayFile => 'Nie udało się przenieść pliku';
  @override
  String attachmentsUndoLeft(int count) => 'Nie udało się przywrócić: $count';
  @override
  String attachmentsUnread(int count) => 'Nie udało się odczytać: $count';

  @override
  String get renameRulesTitle => 'Zmień nazwy według reguł';

  @override
  String get renameRulesHint => 'Reguły działają od góry do dołu.';

  @override
  String get renameRulesRecipe => 'Przepis';

  @override
  String get renameRulesRecipeDateFirst => 'Najpierw data';

  @override
  String get renameRulesRecipeNumbered => 'Ponumerowane po kolei';

  @override
  String get renameRulesRecipeAuthorFirst => 'Najpierw autor';

  @override
  String get renameRulesRecipeNone => 'Bez reguł';

  @override
  String get renameRulesRecipeSave => 'Zapisz jako przepis';

  @override
  String get renameRulesRecipeDelete => 'Usuń przepis';

  @override
  String get renameRulesRuleClean => 'Oczyść';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Wielkie litery';

  @override
  String get renameRulesRuleNumber => 'Numeracja';

  @override
  String get renameRulesCleanUnderscores => 'Podkreślenia na spacje';

  @override
  String get renameRulesCleanSpaces => 'Zbędne spacje';

  @override
  String get renameRulesCleanCopies => '„(1)” w kopiach';

  @override
  String get renameRulesCleanAccents => 'Znaki diakrytyczne';

  @override
  String get renameRulesDateFormat => 'Zapisz ją tak';

  @override
  String get renameRulesDateNone => 'Usuń ją';

  @override
  String get renameRulesPlace => 'Gdzie';

  @override
  String get renameRulesPlaceStart => 'Na początku';

  @override
  String get renameRulesPlaceEnd => 'Na końcu';

  @override
  String get renameRulesPlaceStay => 'Tam, gdzie jest';

  @override
  String get renameRulesCaseSentence => 'Pierwsza litera wielka';

  @override
  String get renameRulesCaseTitle => 'Każde Słowo Wielką';

  @override
  String get renameRulesCaseLower => 'wszystko małymi';

  @override
  String get renameRulesCaseUpper => 'WSZYSTKO WIELKIMI';

  @override
  String get renameRulesFindBroken => 'Wyrażenie nie jest pełne: reguła czeka.';

  @override
  String get renameRulesTooSlow => 'Wyrażenie trwa zbyt długo: zmień je.';

  @override
  String get renameRulesNumberFrom => 'Zacznij od';

  @override
  String get renameRulesNumberDigits => 'Cyfry';

  @override
  String get renameRulesTwins => 'Gdyby dwa pliki miały mieć tę samą nazwę';

  @override
  String get renameRulesTwinsNumber => 'Dodaj 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Zostaw starą nazwę';

  @override
  String get renameRulesTwinNumbered => 'Nazwa zajęta: z numerem';

  @override
  String get renameRulesTwinLeft => 'Nazwa zajęta: bez zmian';

  @override
  String renameRulesLinksFollow(int count) => 'Linki, które podążą: $count';

  @override
  String get renameRulesNothing => 'Żadna nazwa się nie zmienia';

  @override
  String renameRulesDone(int count) => 'Zmienione nazwy: $count';

  @override
  String get renameRulesUndoAll => 'Cofnij wszystko';

  @override
  String get renameRulesUndone => 'Nazwy są znów takie jak przedtem.';

  @override
  String get renameRulesRules => 'Reguły';

  @override
  String get renameRulesExample => 'Z przykładu';

  @override
  String get renameRulesExampleHint =>
      'Napisz jedną nazwę tak, jak chcesz: Niman znajdzie reguły, które '
      'ją dają.';

  @override
  String get renameRulesExampleAnother => 'Kolejny przykład';

  @override
  String get renameRulesExampleFound => 'Znalezione reguły';

  @override
  String get renameRulesExampleNone =>
      'Żadna reguła nie daje tej nazwy: dotyczy tylko tego pliku.';

  @override
  String get renameRulesExampleEdit => 'Edytuj reguły';

  @override
  String get renameRulesEmpty =>
      'Brak reguł: wybierz przepis albo dodaj regułę.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Serwer Niman';
  @override
  String get srvPreview =>
      'Serwer Niman jest nowy: działa, ale wciąż jest wypróbowywany. Twoje '
      'pliki jak zawsze zostają na każdym urządzeniu; miej ich kopię zapasową.';
  @override
  String get srvAddress => 'Adres lub link';
  @override
  String get srvAddressAbout =>
      'Adres twojego własnego serwera albo otrzymany link: zaproszenie lub '
      'link utworzony na innym twoim urządzeniu.';
  @override
  String get srvContinue => 'Dalej';
  @override
  String get srvSetupAbout =>
      'Ten serwer jest nowy. Po uruchomieniu wyświetlił kod konfiguracji: kto '
      'go wpisze, zostaje właścicielem serwera.';
  @override
  String get srvSetupCode => 'Kod konfiguracji';
  @override
  String get srvYourName => 'Twoje imię, tak jak widzą je inni';
  @override
  String get srvRecoverAbout =>
      'Ten serwer jest już używany. Aby wejść z tego urządzenia, utwórz link '
      'na innym swoim urządzeniu (Synchronizacja, „Twoje urządzenia”, „Dodaj '
      'urządzenie”) albo wpisz tutaj swój kod odzyskiwania.';
  @override
  String srvInvited(String from, String title) =>
      '$from udostępnia ci „$title”';
  @override
  String get srvJoinMerges =>
      'To, co jest w tej bibliotece, i to, co jest na serwerze, staje się '
      'jednym. Nic nie zostaje usunięte: gdy plik się różni, wybierasz ty.';
  @override
  String get srvChooseLibrary => 'Która biblioteka';
  @override
  String get srvNewLibrary => 'Ta biblioteka, nowa na serwerze';
  @override
  String srvCopiedLibrary(String path) =>
      'Kopia biblioteki takiej, jaka była: $path';
  @override
  String get srvRecoveryTitle => 'Kod odzyskiwania';
  @override
  String get srvRecoveryBody =>
      'Twoje notatki są zaszyfrowane i serwer nie może ich otworzyć. Jeśli '
      'stracisz wszystkie urządzenia, ten kod jest jedyną drogą powrotu. '
      'Zapisz go na papierze; kto go ma, może przeczytać wszystko.';
  @override
  String get srvRecoveryKept => 'Kod jest zapisany';
  @override
  String get srvRecoveryAbout =>
      'Jedyna droga powrotu, jeśli stracisz wszystkie urządzenia';
  @override
  String get srvRecoveryMissing =>
      'Jeszcze niezapisany: bez niego utrata urządzeń oznacza utratę tego, co '
      'jest na serwerze';
  @override
  String get srvLinkQr => 'Link jako kod QR';
  @override
  String get srvRoleOwner => 'Właściciel';
  @override
  String get srvRoleOwnerAbout =>
      'Czyta, pisze i decyduje, kto jeszcze ma dostęp';
  @override
  String get srvRoleEditor => 'Może pisać';
  @override
  String get srvRoleEditorAbout => 'Czyta i zmienia wszystko';
  @override
  String get srvRoleReader => 'Może czytać';
  @override
  String get srvRoleReaderAbout => 'Czyta i nie może niczego zmienić';
  @override
  String get srvPeople => 'Osoby';
  @override
  String srvYou(String name) => '$name (ty)';
  @override
  String get srvThroughLibrary => 'z biblioteki';
  @override
  String get srvInvite => 'Zaproś kogoś';
  @override
  String get srvInviteAbout => 'Link dla jednej osoby, ważny trzy dni';
  @override
  String get srvInviteRole => 'Co wolno tej osobie?';
  @override
  String srvInviteTitle(String title) => 'Zaproszenie do „$title”';
  @override
  String get srvInviteBody =>
      'Wyślij ten link jednej osobie: działa raz, w ciągu trzech dni. Wkleja '
      'się go w Nimanie, w Synchronizacja, Serwer Niman.';
  @override
  String get srvChangeRole => 'Zmień, co wolno tej osobie';
  @override
  String srvRemovePersonTitle(String name) => 'Usunąć $name?';
  @override
  String get srvRemovePersonBody =>
      'Od teraz ta osoba nie dostaje nic nowego. To, co już ma na swoich '
      'urządzeniach, tam zostaje.';
  @override
  String get srvLeave => 'Opuść tę bibliotekę';
  @override
  String get srvLeaveAbout =>
      'Przestaje się synchronizować z tym urządzeniem. Twoje pliki tutaj '
      'zostają.';
  @override
  String get srvDevices => 'Twoje urządzenia';
  @override
  String get srvDevicesAbout => 'Dodaj kolejne albo usuń utracone';
  @override
  String get srvThisDevice => 'To urządzenie';
  @override
  String get srvUnnamedDevice => 'Urządzenie bez nazwy';
  @override
  String srvSeen(String when) => 'Ostatnio tutaj: $when';
  @override
  String get srvAddDevice => 'Dodaj urządzenie';
  @override
  String get srvAddDeviceAbout =>
      'Link dla innego twojego urządzenia, ważny pół godziny';
  @override
  String get srvAddDeviceBody =>
      'Otwórz Niman na drugim urządzeniu, w Synchronizacja, Serwer Niman, i '
      'wklej ten link albo skieruj na niego aparat. Daje dostęp do '
      'wszystkiego, co masz na serwerze: nie wysyłaj go nikomu.';
  @override
  String get srvRemoveDevice => 'Usuń to urządzenie';
  @override
  String get srvRemoveDeviceBody =>
      'Nie będzie już mogło się synchronizować, a twoje klucze zostaną '
      'zmienione. Dostaniesz nowy kod odzyskiwania: stary przestaje działać.';
  @override
  String get srvConnected => 'Połączono';
  @override
  String get srvNotConnected => 'Brak połączenia';
  @override
  String get srvSharedFolder => 'Udostępniony katalog';
  @override
  String get srvSharedNote => 'Udostępniona notatka';
  @override
  String get srvShareAction => 'Udostępnij…';
  @override
  String get srvShare => 'Udostępnij';
  @override
  String srvShareTitle(String name) => 'Udostępnić „$name”?';
  @override
  String get srvShareFolderBody =>
      'Zostaje na swoim miejscu w twojej bibliotece, ze wszystkim, co '
      'zawiera. Potem zapraszasz osoby, każdą do czytania albo do pisania.';
  @override
  String get srvShareNoteBody =>
      'Zostaje na swoim miejscu w twojej bibliotece, a obrazy, które '
      'pokazuje, idą razem z nią. Potem zapraszasz osoby, każdą do czytania '
      'albo do pisania.';
  @override
  String get srvUnshare => 'Przestań udostępniać';
  @override
  String get srvUnshareAbout =>
      'Wszyscy inni tracą dostęp; to, co już mają na swoich urządzeniach, tam '
      'zostaje. W twojej bibliotece nic się nie zmienia.';
  @override
  String get srvPage => 'Strona serwera';
  @override
  String get srvPageAbout =>
      'Stan, statystyki i ustawienia serwera, w przeglądarce';
  @override
  String get srvLiveTitle => 'Pisanie razem na żywo';
  @override
  String get srvLiveAbout =>
      'Gdy notatka jest otwarta w dwóch miejscach, każdy widzi litery i '
      'kursor drugiej osoby';
  @override
  String srvLiveWith(String names) => 'Teraz tutaj: $names';
  @override
  String get srvReadOnly => 'Możesz czytać tę notatkę, ale nie zmieniać';
  @override
  String get srvPlainTitle => 'Czytelna kopia na serwerze';
  @override
  String get srvPlainAbout =>
      'Serwer zapisuje też pliki w katalogu, do otwierania i tworzenia kopii. '
      'Kto prowadzi serwer, może je czytać.';
  @override
  String get srvPlainOff =>
      'Katalog zostaje usunięty z serwera, a biblioteka dostaje nowy klucz.';
  @override
  String get srvVersions => 'Na serwerze';
  @override
  String get srvVersionsAbout => 'Wersje ze wszystkich urządzeń';
  @override
  String get srvDeleted => 'Usunięte na serwerze';
  @override
  String get srvDeletedAbout =>
      'Pliki usunięte z dowolnego urządzenia, do odzyskania';
  @override
  String srvRestored(String path) => 'Przywrócono: $path';
  @override
  String get srvEraseBody =>
      'Plik i wszystkie jego wersje zostaną usunięte z serwera i nikt nie '
      'będzie mógł ich odzyskać.';
  @override
  String get srvNothing => 'Nic tu nie ma';
  @override
  String get srvErrorOffline => 'Serwer nie odpowiada.';
  @override
  String get srvErrorNoAccount =>
      'Serwer nie zna tego urządzenia albo już go nie zna.';
  @override
  String get srvErrorLinkGone =>
      'Ten link został już użyty albo jest za stary. Poproś o inny.';
  @override
  String get srvErrorWrongCode =>
      'Ten kod jest nieprawidłowy albo już nieważny.';
  @override
  String get srvErrorWrongRecovery =>
      'To nie jest kod odzyskiwania tego serwera.';
  @override
  String get srvErrorAlreadySetUp => 'Ten serwer ma już właściciela.';
  @override
  String get srvErrorAlreadyIn => 'Masz już dostęp.';
  @override
  String get srvErrorLastOwner =>
      'Musi być co najmniej jeden właściciel. Najpierw uczyń właścicielem '
      'kogoś innego.';
  @override
  String get srvErrorCreating =>
      'Na tym serwerze biblioteki może dodawać tylko jego właściciel. Poproś '
      'o zaproszenie.';
  @override
  String get srvErrorFull => 'Biblioteka nie ma już miejsca na serwerze.';
  @override
  String get srvErrorSharedAlready =>
      'Coś w środku jest już udostępnione. Najpierw przestań to udostępniać.';
  @override
  String get srvErrorRights => 'Nie możesz tego tutaj zrobić.';
  @override
  String get srvErrorVersion =>
      'Wersje aplikacji i serwera są zbyt odległe. Zaktualizuj starszą.';
  @override
  String get srvErrorNotAServer => 'Pod tym adresem nie ma serwera Niman.';
  @override
  String srvErrorOther(String why) => 'Nie udało się: $why';
  @override
  String get sealTitle => 'Szyfrowanie na tym urządzeniu';
  @override
  String get sealAbout =>
      'Pliki tej biblioteki są na tym urządzeniu zaszyfrowane i otwiera je '
      'tylko Niman, po podaniu hasła.';
  @override
  String get sealAboutOthers =>
      'Inne programy nie mogą ich już tutaj otwierać, a nazwy plików i '
      'katalogów wciąż można odczytać. Twoje inne urządzenia i serwer się nie '
      'zmieniają.';
  @override
  String get sealAboutForget =>
      'Bez hasła nikt już nie otworzy tych plików. Zapisz je.';
  @override
  String get sealAboutLess =>
      'Widżety nie pokazują nic z tej biblioteki, a przypomnienia nie mówią, '
      'czego dotyczą.';
  @override
  String get sealAgain => 'Hasło jeszcze raz';
  @override
  String get sealDiffer => 'Hasła nie są takie same.';
  @override
  String get sealShort => 'Użyj co najmniej 8 znaków.';
  @override
  String get sealWrong => 'To nie jest właściwe hasło.';
  @override
  String get sealKeep => 'Otwieraj bez pytania na tym urządzeniu';
  @override
  String get sealKeepAbout =>
      'Klucz przechowuje system. Kto może używać tego urządzenia, może '
      'otworzyć bibliotekę.';
  @override
  String get sealStart => 'Zaszyfruj bibliotekę';
  @override
  String get sealWorking => 'Szyfrowanie plików';
  @override
  String get sealOpening => 'Usuwanie szyfrowania';
  @override
  String get sealWait =>
      'Zostaw Niman otwarty. W razie przerwania nic nie ginie: praca będzie '
      'kontynuowana przy następnym otwarciu biblioteki.';
  @override
  String sealProgress(String done, String all) => '$done z $all plików';
  @override
  String get sealDone => 'Biblioteka jest zaszyfrowana.';
  @override
  String get sealUndone => 'Biblioteka nie jest już zaszyfrowana.';
  @override
  String sealLeft(String files) =>
      'Tych plików nie udało się zmienić i są takie, jakie były: $files';
  @override
  String sealAsk(String name) => '„$name” jest zaszyfrowana';
  @override
  String get sealOthers => 'Inne biblioteki';
  @override
  String get sealLock => 'Zablokuj teraz';
  @override
  String get sealLockAbout =>
      'Zamyka bibliotekę i następnym razem pyta o hasło';
  @override
  String get sealChange => 'Zmień hasło';
  @override
  String get sealNew => 'Nowe hasło';
  @override
  String get sealChanged => 'Hasło zostało zmienione.';
  @override
  String get sealStop => 'Usuń szyfrowanie';
  @override
  String get sealStopAbout =>
      'Kto może używać tego urządzenia, znów będzie mógł czytać pliki.';
  @override
  String get sealReminder => 'Przypomnienie';
  @override
  String get sealReminderAbout => 'Otwórz Niman, aby je przeczytać.';
  @override
  String get sealCopied =>
      'To jest czytelna kopia: zmiany w niej nie wracają do biblioteki.';
  @override
  String srvOutside(String files) =>
      'Jego notatki pokazują pliki, których w nim nie ma: $files. Osoby, '
      'którym go udostępniasz, nie widziałyby ich.';
  @override
  String get srvBringIn => 'Przenieś je do niego i udostępnij';
  @override
  String get srvShareWithout => 'Udostępnij bez nich';
  @override
  String srvMoveIn(String folder) =>
      '„$folder” jest udostępniony: wszyscy w nim zobaczą to, co tam '
      'przeniesiesz.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder” jest udostępniony: to, co z niego przeniesiesz, zniknie u '
      'osób, którym go udostępniasz.';
  // End of the sync server.
}
