// The German strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class GermanStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];
  @override
  List<String> get monthNamesShort => const [
    'Jan.',
    'Feb.',
    'März',
    'Apr.',
    'Mai',
    'Juni',
    'Juli',
    'Aug.',
    'Sept.',
    'Okt.',
    'Nov.',
    'Dez.',
  ];
  @override
  List<String> get weekdayNames => const [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'Mo.',
    'Di.',
    'Mi.',
    'Do.',
    'Fr.',
    'Sa.',
    'So.',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Papierkorb';
  @override
  String get trashOpenTitle => 'Papierkorb öffnen';
  @override
  String get trashUseTitle => 'Papierkorb verwenden';
  @override
  String get trashSubtitle => 'Wenn aus, wird endgültig gelöscht';
  @override
  String get trashAutoEmptyTitle => 'Papierkorb automatisch leeren';
  @override
  String get trashAutoEmptySubtitle =>
      'Ältere Löschungen verschwinden beim Öffnen endgültig';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nie'
      : days == 1
      ? '1 Tag'
      : '$days Tage';
  @override
  String get debugLogsTitle => 'Debug-Protokoll';
  @override
  String get debugLogsSubtitle =>
      'Zeichnet App-Ereignisse in einen Speicher-Puffer auf';
  @override
  String get lineNumbersTitle => 'Zeilennummern';
  @override
  String get lineNumbersSubtitle =>
      'Zeigt die Zeilennummer-Spalte im Notiz-Editor';
  @override
  String get readableLineLengthTitle => 'Lesbare Zeilenlänge';
  @override
  String get readableLineLengthSubtitle =>
      'Den Text einer Notiz in einer zentrierten Spalte halten statt über die '
      'ganze Fensterbreite';
  @override
  String get noteColumnWidthTitle => 'Spaltenbreite';
  @override
  String get noteColumnWidthSubtitle =>
      'Wie breit die Spalte der Notiz ist; 100% ist der Standard';
  @override
  String get keyboardOnOpenTitle => 'Tastatur beim Öffnen';
  @override
  String get keyboardOnOpenSubtitle =>
      'Zeigt die Tastatur, sobald eine Notiz geöffnet wird. Wenn aus, erst '
      'beim ersten Tippen.';
  @override
  String get editorKindSource => 'Markdown-Quelltext';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Der Text mit seinen Zeichen, etwa # und **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Formatierter Text, direkt bearbeitet';
  @override
  String get editorKindLastOn =>
      'Mindestens ein Editor muss eingeschaltet bleiben';
  @override
  String get settingsFolderToCreate => 'zu erstellen';
  @override
  String get settingsFolderOnUse =>
      'Ein fehlender Ordner wird angelegt, sobald er zum ersten Mal gebraucht '
      'wird.';
  @override
  String get settingsFolderIsFile => 'Eine Datei heißt so';
  @override
  String get settingsFolderUnreadable => 'Nicht lesbar';
  @override
  String get settingsSearchHint => 'Einstellungen durchsuchen';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 Einstellung gefunden' : '$count Einstellungen gefunden';
  @override
  String get settingsSearchNothing =>
      'Keine Einstellung heißt so. Versuche ein kürzeres Wort oder öffne:';
  @override
  String get settingsSearchFeaturesHint => 'Alles, was du einschalten kannst';
  @override
  String get settingsWordsThemes =>
      'dunkel, hell, dunkles Design, Dunkelmodus, Nacht, Farben, Thema';
  @override
  String get settingsWordsTextSize =>
      'große Schrift, kleine Schrift, Zoom, vergrößern, Schriftgröße';
  @override
  String get settingsWordsSpelling =>
      'Rechtschreibung, Rechtschreibprüfung, Tippfehler, Fehler, rot '
      'unterstrichen';
  @override
  String get settingsWordsSync =>
      'Backup, Sicherung, Cloud, Passwort, Konto, andere Geräte';
  @override
  String get settingsWordsShortcuts => 'Tasten, Tastenkombinationen, Shortcuts';
  @override
  String get settingsWordsFolders =>
      'Pfad, Speicherort, wo Dateien gespeichert werden';
  @override
  String get settingsWordsClock => 'Uhr, Zeit';
  @override
  String get settingsWordsTray =>
      'minimieren, Hintergrund, Symbol, Schließen-Schaltfläche';
  @override
  String get settingsWordsFeatures =>
      'Voreinstellung, einschalten, ausschalten, ausblenden, vereinfachen';
  @override
  String get settingsWordsAbout =>
      'Über, Version, Informationen, Hilfe, Problem melden';
  @override
  String get settingsWordsProperties => 'Metadaten, Kopfbereich, Felder';
  @override
  String get settingsWordsOcr => 'scannen, Foto, Text aus Bildern';
  @override
  String get settingsWordsTranscription =>
      'Stimme, Diktat, Sprache zu Text, Aufnahme';
  @override
  String get settingsWordsTrash =>
      'wiederherstellen, gelöschte Notizen, alte Versionen, zurückholen';
  @override
  String get settingsWordsReminders =>
      'Benachrichtigungen, Hinweise, Alarm, Wecker';
  @override
  String get settingsWordsNavigation => 'untere Leiste, Tabs, Menü, Startseite';
  @override
  String get settingsWordsStudy =>
      'Karteikarten, verteiltes Wiederholen, Stapel, Wiederholung';
  @override
  String get settingsWordsIndex =>
      'reparieren, fehlende Notizen, Suche findet nichts';
  @override
  String get settingsWordsDictionaries =>
      'Bedeutung, Definition, nachschlagen, Wortschatz';
  @override
  String get settingsToggleOn => 'An';
  @override
  String get settingsToggleOff => 'Aus';
  @override
  String settingTurnOnFirst(String setting) => 'Schalte zuerst „$setting“ ein';
  @override
  String get switchToWysiwygTooltip => 'Zum WYSIWYG-Editor wechseln';
  @override
  String get switchToSourceTooltip => 'Zum Markdown-Quelltext wechseln';
  @override
  String get switchToSourceLabel => 'Quelle';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Aussehen und Lesen';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Aussehen des Editors';
  @override
  String get settingsEditorTidy => 'Aufräumen des Markdowns';
  @override
  String get settingsSectionReminders => 'Erinnerungen';
  @override
  String get keyboardShortcutsTitle => 'Tastaturkürzel';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliothek $name';
  @override
  String get settingsGroupLibraryHint => 'gilt nur für diese Bibliothek';
  @override
  String get settingsGroupAppHint => 'gilt für alle Bibliotheken';
  @override
  String get settingsAreaGeneral => 'Allgemein';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Sprache, Infobereich, Updates' : 'Sprache, Updates';
  @override
  String get settingsAreaHelp => 'Hilfe und Info';
  @override
  String get settingsHelpHint =>
      'Befehle, Markdown-Spickzettel, Änderungsprotokoll, Diagnose';
  @override
  String get settingsAppearanceHint => 'Text, Bücher, Comics';
  @override
  String get settingsSectionDiagnostics => 'Diagnose';
  @override
  String get settingsAreaJournal => 'Tagebuch und Kalender';
  @override
  String get settingsJournalHint => 'Einträge, Termine, Erinnerungen';
  @override
  String get settingsAreaIndex => 'Index und Suche';
  @override
  String get settingsIndexHint => 'PDFs und Bücher, Index reparieren';
  @override
  String get settingsSectionSearchMisses =>
      'Wenn die Suche eine Notiz nicht findet';
  @override
  String get reindexSubtitle =>
      'Liest die Notizen neu von der Festplatte. Probiere das zuerst.';
  @override
  String get rebuildIndexSubtitle =>
      'Fängt bei null an. Die Notizen bleiben unberührt.';
  @override
  String get settingsAreaTransfer => 'Importieren, umwandeln, exportieren';
  @override
  String get settingsSectionImport => 'Importieren';
  @override
  String get settingsSectionConvert => 'Umwandeln';
  @override
  String get settingsSectionCalendars => 'Kalender';
  @override
  String get settingsScopeDevice => 'nur auf diesem Gerät';
  @override
  String get settingsScopeLibrary => 'für diese Bibliothek, auf allen Geräten';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Ordner und Pfade';
  @override
  String get settingsAreaTrashHistory => 'Papierkorb und Verlauf';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Benötigt eine angeschlossene physische Tastatur';
  @override
  String get settingsSectionUpdates => 'Updates';
  @override
  String get autoUpdateTitle => 'Automatische Updates';
  @override
  String get autoUpdateSubtitle =>
      'GitHub Releases beim Start und alle 6 Stunden prüfen';
  @override
  String get checkForUpdatesTitle => 'Nach Updates suchen';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version ist verfügbar';
  @override
  String get updateUpToDate => 'Niman ist auf dem neuesten Stand';
  @override
  String get updateNoneFound => 'Noch keine neue Version gefunden';
  @override
  String get updateCheckFailed => 'Update-Prüfung fehlgeschlagen';
  @override
  String get updateInstallerStarted => 'Installationsprogramm gestartet';
  @override
  String updateDownloading(Object percent) => 'Wird geladen … $percent %';
  @override
  String get updateLater => 'Später';
  @override
  String get updateInstallPermissionTitle =>
      'Installation des Updates erlauben';
  @override
  String get updateInstallPermissionBody =>
      'Android fragt einmal, bevor Niman eigene Updates installieren darf. '
      'Schalte für Niman „Dieser Quelle vertrauen“ ein und kehre zurück: Die '
      'Installation geht weiter.';
  @override
  String get updateOpenSettings => 'Einstellungen öffnen';
  @override
  String get updateInstallerFailed =>
      'Das Installationsprogramm ließ sich nicht öffnen';
  @override
  String get updateInstallPermissionMissing =>
      'Das Update lässt sich erst installieren, wenn Niman Apps '
      'installieren darf. Die heruntergeladene Datei bleibt erhalten: '
      '„Herunterladen“ installiert sie, ohne sie erneut zu laden.';
  @override
  String get updateReleasePage => 'Release-Seite';
  @override
  String get updateTestingBuild =>
      'Testversionen aktualisieren sich nicht selbst: Installiere die nächste '
      'von Hand.';
  @override
  String get updateFromAppStore => 'Der App Store hält Niman aktuell.';
  @override
  String get updateFromReleasePage =>
      'Auf einem Computer aktualisiert sich Niman nicht selbst: Lade die '
      'neue Version von GitHub herunter und installiere sie wie diese.';
  @override
  String get settingsSpellCheckTitle => 'Rechtschreibung prüfen';
  @override
  String get settingsSpellCheckSubtitle =>
      'Unterstreicht falsch geschriebene Wörter beim Schreiben.';
  @override
  String get spellCheckDictionaryTitle => 'Wörterbuch';
  @override
  String get spellCheckDictionarySystem => 'Systemstandard';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Wörterbücher wählen';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Wähle jede Sprache, in der diese Bibliothek geschrieben ist. Ein '
      'Wort ist korrekt, wenn es ein gewähltes Wörterbuch kennt; ohne '
      'Wahl entscheidet die Systemeinstellung.';
  @override
  String get spellCheckNoDictionaries =>
      'Auf diesem System wurden keine Wörterbücher gefunden.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Rechtschreibung prüfen';
  @override
  String get spellCheckTitle => 'Rechtschreibung';
  @override
  String get spellCheckEmpty => 'Keine Rechtschreibfehler.';
  @override
  String get spellLanguageLabel => 'Sprache der Notiz';
  @override
  String get spellLanguageAuto => 'Sprachen der Bibliothek';
  @override
  String get spellLanguageMissing =>
      'Kein Wörterbuch für diese Sprache: Die Notiz wird nicht '
      'geprüft.';
  @override
  String get spellCheckUnavailable =>
      'hunspell ist auf diesem System nicht installiert.';
  @override
  String get spellCheckNoSuggestions => 'Keine Vorschläge';
  @override
  String spellCheckCount(int count) => '$count zu prüfen';
  @override
  String spellCheckLine(int line) => 'Zeile $line';
  @override
  String get addWordToDictionary => 'Zum Wörterbuch hinzufügen';
  @override
  String get spellCheckIgnore => 'Ignorieren';

  @override
  String indentWidthValue(int spaces) => '$spaces Leerzeichen';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Helligkeit';
  @override
  String get themeBrightnessSubtitle =>
      'Hell, dunkel oder wie auf dem Gerät eingestellt';
  @override
  String get themeBrightnessSystem => 'System';
  @override
  String get themeBrightnessDay => 'Hell';
  @override
  String get themeBrightnessNight => 'Dunkel';
  @override
  String get themeTitle => 'Design';
  @override
  String get themePaletteSystem => 'System';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Designs';
  @override
  String get themesInUse => 'In Verwendung';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Neues Design';
  @override
  String get themeNewName => 'Name';
  @override
  String get themeNewStartFrom => 'Beginnen mit';
  @override
  String get themeNewRandom => 'Zufällige Farben';
  @override
  String get themeNameTaken => 'Ein Design mit diesem Namen gibt es schon';
  @override
  String themeDeleteBody(String name) =>
      '„$name“ löschen? Seine Farben sind dann endgültig weg.';
  @override
  String get themeDuplicate => 'Duplizieren';
  @override
  String get themeMenuTooltip => 'Design-Aktionen';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Bearbeiten';
  @override
  String get themeEditorTitle => 'Design bearbeiten';
  @override
  String get themeEditorChrome => 'Oberfläche';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Aufgabenlisten (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalender';
  @override
  String get calendarNewEvent => 'Neuer Termin';
  @override
  String get calendarAdd => 'Hinzufügen';
  @override
  String get calendarEndOptional => 'Ende optional';
  @override
  String get calendarRemindMe => 'Erinnern';
  @override
  String calendarRemindBefore(int minutes) => '$minutes Min. vorher';
  @override
  String get calendarLinePreview => 'Die Zeile, wie sie geschrieben wird';
  @override
  String get calendarAddEvent => 'Termin hinzufügen';
  @override
  String get calendarOpenInFile => 'In calendar.txt öffnen';
  @override
  String calendarReminderAt(String time) => 'Erinnerung um $time';
  @override
  String get calendarEndsNever => 'Endet nie';
  @override
  String calendarEndsOn(String date) => 'Endet am $date';
  @override
  String get calendarSkipAction => 'Überspringen';
  @override
  String get calendarScopeEditTitle => 'Wiederkehrenden Termin bearbeiten';
  @override
  String get calendarScopeDeleteTitle => 'Wiederkehrenden Termin löschen';
  @override
  String get calendarScopeThis => 'Dieser Termin';
  @override
  String get calendarScopeFollowing => 'Dieser und alle folgenden Termine';
  @override
  String get calendarScopeAll => 'Alle Termine';
  @override
  String get calendarEventDay => 'Tag';
  @override
  String get journalCalendarTitle => 'Kalender';
  @override
  String get journalCalendarNewTabTitle => 'Einträge in neuem Tab öffnen';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Ein aus dem Kalender geöffneter Eintrag bekommt einen eigenen '
      'Tab, statt die offene Notiz zu ersetzen. Auf dem Telefon bleiben '
      'ohnehin alle Notizen offen.';
  @override
  String get journalEventTimesTitle => 'Terminzeiten';
  @override
  String get journalEventTimesSubtitle =>
      'Wie in der Datei geschrieben oder als Uhr in Ihrer Zeitzone';
  @override
  String get journalEventTimesWritten => 'Wie geschrieben';
  @override
  String get journalEventTimesClock => 'Uhr';
  @override
  String get themeEditorRolesHint =>
      'Jede Farbe heißt so, wie die exportierte Datei sie nennt';
  @override
  String get themeEditorDiscardTitle => 'Änderungen verwerfen';
  @override
  String get themeEditorDiscardBody =>
      'Die Farben, die du geändert hast, werden nicht gespeichert';
  @override
  String get themeEditorDiscard => 'Verwerfen';
  @override
  String get themeEditorBadColor => '#RRGGBB verwenden';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportieren';
  @override
  String themeExportDone(String where) => 'Design exportiert nach $where';
  @override
  String themeFileFailed(String error) =>
      'Das Design konnte nicht übertragen werden: $error';
  @override
  String get themeImport => 'Importieren';
  @override
  String get themeImportInvalid => 'Diese Datei ist kein Niman-Design';
  @override
  String themeImportVersion(int version) =>
      'Dieses Design stammt aus einem neueren Niman (Version $version)';
  @override
  String themeImportBadRole(String role) =>
      'Die Datei gibt keine Farbe für „$role“ an';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Textgröße der Oberfläche';
  @override
  String get uiTextScaleSubtitle =>
      'Der Baum, die Registerkarten und die Dialoge; zusätzlich zur '
      'Systemeinstellung';
  @override
  String get noteTextScaleTitle => 'Textgröße der Notizen';
  @override
  String get noteTextScaleSubtitle =>
      'Der Editor und die Vorschau, die immer übereinstimmen';
  @override
  String get sourceFontTitle => 'Schriftart des Quelltexteditors';
  @override
  String get sourceFontSubtitle =>
      'Die Schriftart der Quelltextansicht; die Vorschau behält die der Notiz';
  @override
  String get sourceFontMonospace => 'Festbreite';
  @override
  String get sourceFontSansSerif => 'Serifenlos';
  @override
  String get sourceFontSerif => 'Mit Serifen';
  @override
  String get epubLookTitle => 'Aussehen der Bücher';
  @override
  String get epubLookSubtitle =>
      'Design, Schrift und Textgröße der EPUB-Bücher, getrennt von den Notizen';
  @override
  String get epubSameAsApp => 'Wie die App';
  @override
  String get epubFontTitle => 'Schrift';
  @override
  String get epubFontSerif => 'Serifen';
  @override
  String get epubFontSans => 'Serifenlos';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Textgröße';
  @override
  String get epubScopeThis => 'Dieses Buch';
  @override
  String get epubScopeAll => 'Alle Bücher';
  @override
  String get epubScopeThisHint => 'Änderungen hier gelten nur für dieses Buch';
  @override
  String get epubScopeAllHint => 'Für Bücher ohne eigene Auswahl';
  @override
  String get epubUseSharedLook => 'Werte aller Bücher verwenden';
  @override
  String get epubThemeForAll => 'Dieser Tab gilt für alle Bücher';
  @override
  String get epubTwoPagesTitle => 'Zwei Seiten auf breitem Bildschirm';
  @override
  String get epubHyphenateTitle => 'Silbentrennung';
  @override
  String get epubHyphenateMissing =>
      'Für die Sprache dieses Buchs nicht verfügbar';
  @override
  String get epubIndentTitle => 'Einzug der ersten Zeile';
  @override
  String get epubWeightTitle => 'Schriftstärke';
  @override
  String get epubWeightOnlyLiterata => 'Nur mit Literata';
  @override
  String get epubTabText => 'Text';
  @override
  String get epubTabParagraphs => 'Absätze';
  @override
  String get epubTabPage => 'Seite';
  @override
  String get epubLetterSpacingTitle => 'Abstand zwischen Buchstaben';
  @override
  String get epubWordSpacingTitle => 'Abstand zwischen Wörtern';
  @override
  String get epubLineSpacingTitle => 'Zeilenabstand';
  @override
  String get epubParagraphSpacingTitle => 'Abstand zwischen Absätzen';
  @override
  String get epubMarginTitle => 'Ränder';
  @override
  String get epubColumnAsNotes => 'Wie die Notizen';
  @override
  String get epubJustifyTitle => 'Blocksatz';
  @override
  String get epubSpacingNone => 'Keiner';
  @override
  String get epubResetTab => 'Diesen Tab zurücksetzen';
  @override
  String get epubColumnFull => 'Der Text füllt den Bildschirm bereits';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % des Buchs · Kapitel $chapter von $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kapitel ≈ $chapter · Buch ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes Min.' : '$hours Std. $minutes Min.';
  @override
  String get epubProgressShowBook => 'Fortschritt im Buch zeigen';
  @override
  String get epubProgressShowTime => 'Verbleibende Zeit zeigen';
  @override
  String get epubProgressShowChapter => 'Fortschritt im Kapitel zeigen';
  @override
  String get epubMoreTooltip => 'Mehr zu diesem Buch';

  @override
  String get epubEditAction => 'Text bearbeiten';

  @override
  String get epubEditFromHere => 'Ab hier bearbeiten';

  @override
  String get epubEditPreviousChapter => 'Vorheriges Kapitel';

  @override
  String get epubEditNextChapter => 'Nächstes Kapitel';

  @override
  String get epubEditChecking =>
      'Es wird geprüft, ob dieses Buch bearbeitet werden kann…';

  @override
  String get epubEditNeedsLibrary =>
      'Füge das Buch der Bibliothek hinzu, um es zu bearbeiten.';

  @override
  String get epubEditProtected =>
      'Dieses Buch ist geschützt (DRM): Es kann nicht bearbeitet werden.';

  @override
  String get epubEditSigned =>
      'Dieses Buch ist vom Verlag signiert: Eine Änderung würde die Signatur '
      'ungültig machen.';

  @override
  String get epubEditUnsupportedZip =>
      'Die Datei dieses Buches ist so aufgebaut, dass sie sich nicht sicher '
      'neu schreiben lässt.';

  @override
  String get epubEditNotABook => 'Diese Datei ist kein EPUB-Buch.';

  @override
  String get epubEditUnreadable =>
      'Dieses Buch konnte zur Prüfung nicht gelesen werden.';

  @override
  String epubEditLocked(String reason) => 'Schreibgeschützt: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Dieses Kapitel kann nicht bearbeitet werden: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Keine Änderungen'
      : count == 1
      ? '1 Absatz geändert'
      : '$count Absätze geändert';

  @override
  String get epubEditDraftKept => 'Entwurf auf diesem Gerät gespeichert';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 Absatz zu speichern' : '$count Absätze zu speichern';

  @override
  String get epubEditStripMerged =>
      'Das Buch hat sich geändert, nachdem du diese Änderungen geschrieben '
      'hast. Sie wurden dort erneut angewendet, wo der Text derselbe ist.';

  @override
  String get epubEditContinue => 'Weiter bearbeiten';

  @override
  String get epubEditDiscard => 'Verwerfen';

  @override
  String get epubEditDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get epubEditDiscardBody =>
      'Die nicht gespeicherten Änderungen an diesem Buch gehen verloren. Das '
      'lässt sich nicht rückgängig machen.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 deiner Absätze konnte im geänderten Buch nicht platziert werden'
      : '$count deiner Absätze konnten im geänderten Buch nicht platziert '
            'werden';

  @override
  String get epubEditShow => 'Zeigen';

  @override
  String get epubEditUnplacedTitle =>
      'Absätze, die nicht platziert werden konnten';

  @override
  String get epubEditUnplacedBody =>
      'Das Buch hat sich geändert, nachdem du diese geschrieben hast. Sie '
      'werden hier aufbewahrt, bis du sie an die richtige Stelle setzt oder '
      'verwirfst.';

  @override
  String get epubEditCopy => 'Kopieren';

  @override
  String get epubEditDismiss => 'Verwerfen';

  @override
  String get epubEditBookChanged =>
      'Das Buch hat sich seit dem Öffnen auf dem Datenträger geändert. Es '
      'wird neu gelesen.';

  @override
  String get epubEditLoadFailed =>
      'Dieses Kapitel konnte nicht zur Bearbeitung geöffnet werden.';

  @override
  String epubEditEditorLabel(String chapter) => 'Bearbeiten: $chapter';

  @override
  String get epubEditLineBreak => 'Zeilenumbruch im Absatz';

  @override
  String get epubEditNewParagraph => 'Neuer Absatz';

  @override
  String get epubEditLeaveTitle =>
      'Mit nicht gespeicherten Änderungen verlassen?';

  @override
  String get epubEditLeaveBody =>
      'Deine Änderungen sind noch nicht im Buch gespeichert. Behalte sie als '
      'Entwurf auf diesem Gerät, um später weiterzumachen, oder verwirf sie: '
      'Das lässt sich nicht rückgängig machen.';

  @override
  String get epubEditLeaveKeep => 'Entwurf behalten und verlassen';

  @override
  String get epubEditPreviousChange => 'Vorherige Änderung';

  @override
  String get epubEditNextChange => 'Nächste Änderung';

  @override
  String get epubEditNoChangeToShow =>
      'Im Text gibt es nichts zu zeigen: Die übrigen Änderungen sind Absätze, '
      'die du entfernt hast.';

  @override
  String get epubEditReadTooltip =>
      'Zurück zum Lesen. Deine Änderungen bleiben als Entwurf auf diesem '
      'Gerät.';

  @override
  String get epubEditSaveTooltip =>
      'Änderungen prüfen und dann im Buch speichern';

  @override
  String get epubEditCancelTooltip =>
      'Editor verlassen. Bei Änderungen entscheidest du, was damit geschieht.';

  @override
  String get epubReplaceTitle => 'Im Buch ersetzen';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 Treffer' : '$hits Treffer'} in '
      '${chapters == 1 ? '1 Kapitel' : '$chapters Kapiteln'}';

  @override
  String epubReplaceChosen(int count) => '$count ausgewählt';

  @override
  String get epubReplaceChooseAll => 'Alle Treffer auswählen';

  @override
  String get epubReplaceScope =>
      'Durchsucht werden Überschriften, Absätze, Listenpunkte, Zitate und '
      'Fußnoten, nicht aber Tabellen und Code.';

  @override
  String epubReplaceButton(int count) => '$count ausgewählte ersetzen';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before“ wird zu „$after“';

  @override
  String epubReplaceDone(int count) => 'Ersetzt: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nicht ersetzt: $count';

  @override
  String get epubReplaceWhyLocked =>
      'in Text, der nicht bearbeitet werden kann';

  @override
  String get epubReplaceWhyChanged => 'der Text hat sich inzwischen geändert';

  @override
  String get epubReplaceWhyEmpties => 'vom Absatz bliebe nichts übrig';

  @override
  String get epubReplaceWhyLink => 'ein Link bliebe ohne Text';

  @override
  String get epubReplaceWhyUnwritable =>
      'die Wörter lassen sich dort nicht schreiben';

  @override
  String get epubReplaceWhyUnopened =>
      'das Kapitel konnte nicht geöffnet werden';

  @override
  String get epubLockBytes =>
      'sein Text lässt sich nicht Byte für Byte zurückschreiben';

  @override
  String get epubLockNotXml => 'das Kapitel ist nicht wohlgeformt';

  @override
  String get epubLockNoBody => 'das Kapitel hat keinen Textkörper';

  @override
  String get epubLockNotTraced => 'seine Stelle im Buch wurde nicht gefunden';

  @override
  String get epubLockSeveralElements =>
      'es besteht aus mehreren Elementen des Buchs';

  @override
  String get epubLockMergedCells => 'eine Tabelle mit verbundenen Zellen';

  @override
  String get epubLockNestedTable => 'eine Tabelle in einer Tabelle';

  @override
  String get epubLockUnevenRows =>
      'eine Tabelle, deren Zeilen unterschiedlich viele Zellen haben';

  @override
  String get epubLockSvg => 'eine Vektorgrafik';

  @override
  String get epubLockFormula => 'eine Formel';

  @override
  String get epubLockForeign =>
      'es enthält ein Element, das der Text nicht behalten kann';

  @override
  String get epubLockMissingPicture => 'ein Bild, das das Buch nicht hat';

  @override
  String get epubLockCode => 'Code';

  @override
  String get epubLockTerm => 'ein Begriff einer Definitionsliste';

  @override
  String get epubLockCallout => 'ein Hinweiskasten oder ein Diagramm';

  @override
  String get epubLockTextAfterList => 'Wörter nach einer verschachtelten Liste';

  @override
  String get epubLockFrontMatter => 'Frontmatter';

  @override
  String get epubLockHtmlBlock => 'ein HTML-Block';

  @override
  String get epubLockLinkDefinition => 'eine Linkdefinition';

  @override
  String get epubLockColumns => 'Spalten';

  @override
  String get epubLockAppBlock => 'ein Block, den ein Buch nicht enthalten kann';

  @override
  String get epubLockContents => 'das Inhaltsverzeichnis des Buchs';

  @override
  String epubFailNotStorable(String what) =>
      'Ein Buch kann das nicht speichern: $what.';

  @override
  String get epubFailNoteAdded =>
      'Eine Fußnote kann nicht hinzugefügt werden: Die Fußnoten eines '
      'Kapitels gehören zum Buch.';

  @override
  String get epubFailNoteStillCited =>
      'Der Text einer Fußnote wurde entfernt, obwohl das Kapitel sie noch '
      'zitiert.';

  @override
  String get epubFailDanglingNote =>
      'Es gibt einen Verweis auf eine Fußnote, die nicht existiert.';

  @override
  String get epubFailTableColumns =>
      'Spalten einer Tabelle können nicht hinzugefügt oder entfernt werden.';

  @override
  String get epubFailTableAlignment =>
      'Spalten einer Tabelle können nicht ausgerichtet werden.';

  @override
  String get epubFailTaskBox =>
      'Ein Kontrollkästchen kann einem Listenpunkt nicht hinzugefügt oder von '
      'ihm entfernt werden.';

  @override
  String get epubFailKindChange =>
      'Ein Block kann nicht zu dieser Art von Block gemacht werden.';

  @override
  String get epubFailNoPlace =>
      'Im Kapitel gibt es keinen Platz für diesen Block.';

  @override
  String get epubFailFormatting =>
      'Die Formatierung dieses Absatzes kann nicht geändert werden.';

  @override
  String get epubFailRunsMerge =>
      'Wird das entfernt, liefen der Text davor und danach zu einem Absatz '
      'zusammen.';

  @override
  String get epubFailItemShape =>
      'Ein Listenpunkt oder eine Fußnote kann nur einen Block enthalten.';

  @override
  String get epubFailEmptyChapter => 'Das Kapitel bliebe ohne Text.';

  @override
  String get epubFailUnreadable =>
      'Ein Block des Buchs konnte nicht sicher gelesen werden.';

  @override
  String get epubFailMismatch =>
      'Das Kapitel ließe sich nicht so zurücklesen, wie es geschrieben wurde.';

  @override
  String get epubFailMalformed => 'Das Kapitel wäre nicht wohlgeformt.';

  @override
  String get epubEditElsewhere =>
      'Dieses Buch wird an anderer Stelle bearbeitet.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 Absatz in „$book“ geändert'
      : '$count Absätze in „$book“ geändert';

  @override
  String get epubReviewWorking => 'Deine Änderungen werden gelesen…';

  @override
  String get epubReviewKindChanged => 'Geändert';

  @override
  String get epubReviewKindReformatted => 'Formatierung geändert';

  @override
  String get epubReviewKindAdded => 'Hinzugefügt';

  @override
  String get epubReviewKindRemoved => 'Entfernt';

  @override
  String get epubReviewKindMoved => 'Verschoben';

  @override
  String get epubReviewBefore => 'Vorher';

  @override
  String get epubReviewAfter => 'Nachher';

  @override
  String get epubReviewUndo => 'Diese Änderung rückgängig machen';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 Markierung in deinen Notizen wird aktualisiert'
      : '$count Markierungen in deinen Notizen werden aktualisiert';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 Markierung bleibt in ihrer Notiz, ohne Platz im Buch'
      : '$count Markierungen bleiben in ihren Notizen, ohne Platz im Buch';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 Hervorhebung folgt dem Text'
      : '$count Hervorhebungen folgen dem Text';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 Anmerkung folgt dem Text'
      : '$count Anmerkungen folgen dem Text';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 Lesezeichen folgt dem Text'
      : '$count Lesezeichen folgen dem Text';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 Link auf dieses Buch wird aktualisiert'
      : '$count Links auf dieses Buch werden aktualisiert';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 Textstelle hat keinen Platz mehr im Buch. Ihre Hervorhebung bleibt '
            'in der Notiz.'
      : '$count Textstellen haben keinen Platz mehr im Buch. Ihre '
            'Hervorhebungen bleiben in den Notizen.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote“';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 Zitat, das du in deinen Notizen geändert hast, bleibt, wie es ist.'
      : '$count Zitate, die du in deinen Notizen geändert hast, bleiben, wie '
            'sie sind.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 Notiz konnte nicht gelesen werden. Beim Speichern wird es erneut '
            'versucht.'
      : '$count Notizen konnten nicht gelesen werden. Beim Speichern wird es '
            'erneut versucht.';

  @override
  String get epubReviewTrash =>
      'Das Buch, wie es war, kommt in den Papierkorb, wo du es '
      'wiederherstellen kannst.';

  @override
  String epubReviewSyncSize(String size) =>
      'Die Synchronisierung sendet die ganze Datei erneut ($size).';

  @override
  String get epubReviewNoTrash =>
      'Der Papierkorb ist aus: Es gibt keinen Weg zurück zum Buch, wie es war.';

  @override
  String get epubReviewNoTrashConfirm => 'Ohne Weg zurück speichern';

  @override
  String get epubReviewCannot => 'Dieser Absatz kann nicht geschrieben werden';

  @override
  String get epubReviewGoTo => 'Zum Absatz gehen';

  @override
  String get epubReviewSave => 'Im Buch speichern';

  @override
  String get epubReviewDiscardAll => 'Alle verwerfen';

  @override
  String get epubReviewKeepWriting => 'Weiterschreiben';

  @override
  String get epubCoverMenu => 'Cover festlegen…';

  @override
  String get epubCoverTitle => 'Cover festlegen';

  @override
  String get epubCoverCurrent => 'Aktuelles Cover';

  @override
  String get epubCoverNew => 'Neues Cover';

  @override
  String get epubCoverChoose => 'Bild auswählen…';

  @override
  String get epubCoverFromLibrary => 'Aus der Bibliothek…';

  @override
  String get epubCoverPaste => 'Bild einfügen';

  @override
  String get epubCoverLink => 'Adresse eines Bildes';

  @override
  String get epubCoverClipboardEmpty => 'In der Zwischenablage ist kein Bild.';

  @override
  String get epubCoverNotAPicture => 'Das ist kein Bild, das Niman lesen kann.';

  @override
  String get epubCoverTooLarge => 'Dieses Bild ist zu groß.';

  @override
  String get epubRewriteUnsaved =>
      'Dieses Buch wird gerade bearbeitet oder hat nicht gespeicherte '
      'Änderungen. Speichere oder verwirf sie und versuche es dann erneut.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Das Buch hat sich inzwischen auf dem Datenträger geändert, und es wurde '
      'nichts geschrieben. Versuche es erneut.';

  @override
  String get epubCoverSet => 'Cover festgelegt.';

  @override
  String get epubCoverSetTrash =>
      'Cover festgelegt. Das Buch, wie es war, liegt im Papierkorb.';

  @override
  String get epubDetailsMenu => 'Details bearbeiten…';

  @override
  String get epubDetailsTitle => 'Details bearbeiten';

  @override
  String get epubDetailsTitleMissing => 'Ein Buch braucht einen Titel.';

  @override
  String get epubDetailsAddAuthor => 'Autor hinzufügen';

  @override
  String get epubDetailsSortedAs => 'Einsortiert als';

  @override
  String get epubDetailsNumber => 'Nummer';

  @override
  String get epubDetailsNumberWrong =>
      'Schreibe eine Zahl, zum Beispiel 3 oder 2.5.';

  @override
  String get epubDetailsYear => 'Jahr';

  @override
  String get epubDetailsYearWrong =>
      'Schreibe das Jahr in Ziffern, zum Beispiel 1923.';

  @override
  String get epubDetailsPublisher => 'Verlag';

  @override
  String get epubDetailsLanguageWrong =>
      'Schreibe einen Sprachcode, zum Beispiel de, en oder pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Kennung: $id';

  @override
  String get epubDetailsSubjects => 'Themen';

  @override
  String get epubDetailsAddSubject => 'Thema hinzufügen';

  @override
  String get epubDetailsDescriptionNote =>
      'Diese Beschreibung ist formatiert. Wenn du sie änderst, geht die '
      'Formatierung verloren.';

  @override
  String get epubDetailsSavedTrash =>
      'Im Buch gespeichert. Das Buch, wie es war, liegt im Papierkorb.';

  @override
  String get epubContentsDamaged =>
      'Das Inhaltsverzeichnis dieses Buches steht in einer fehlerhaften '
      'Datei und kann nicht bearbeitet werden.';

  @override
  String get epubContentsEdit => 'Inhalt bearbeiten';

  @override
  String get epubContentsNone => 'Dieses Buch hat kein Inhaltsverzeichnis.';

  @override
  String get epubContentsAddHere => 'Hier einen Eintrag hinzufügen';

  @override
  String get epubContentsFind => 'Überschriften im Text suchen';

  @override
  String get epubContentsNoHeadings =>
      'Der Text hat keine Überschriften, die nicht schon im Inhalt stehen.';

  @override
  String get epubContentsNote =>
      'Einen Eintrag zu entfernen entfernt nicht das Kapitel: Text, '
      'Markierungen und Links bleiben, wo sie sind.';

  @override
  String get epubContentsNotShown =>
      'Wird beim Lesen nicht gezeigt: Er hat keinen Titel oder nichts zu '
      'öffnen.';

  @override
  String get epubContentsFromText => 'Aus dem Text';

  @override
  String get epubContentsDiffers =>
      'Dieses Buch hat zwei Inhaltsverzeichnisse, für neuere und für ältere '
      'Lesegeräte, und sie stimmen nicht überein. Nach dem Speichern schon.';

  @override
  String get epubContentsOnlyStart =>
      'In diesem Kapitel lässt sich nichts markieren, daher öffnet der '
      'Eintrag seinen Anfang.';

  @override
  String get epubContentsEmpty =>
      'Ein Inhaltsverzeichnis braucht mindestens einen Eintrag.';

  @override
  String epubContentsLevel(int level) => 'Ebene $level';

  @override
  String get shelfDescriptionMore => 'Mehr anzeigen';

  @override
  String get shelfDescriptionLess => 'Weniger anzeigen';

  @override
  String get epubReviewUnplacedNote =>
      'Nicht platziert: bleibt in deinem Entwurf';

  @override
  String get epubReviewEmpty => 'Es gibt nichts zu speichern.';

  @override
  String get epubReviewBroken => 'Die Änderungen konnten nicht geprüft werden.';

  @override
  String get epubReviewBrokenChanged =>
      'Das Buch hat sich auf dem Datenträger geändert. Geh zurück zum Editor: '
      'Das Buch wird neu gelesen.';

  @override
  String get epubSaving => 'Wird gespeichert…';

  @override
  String get epubSaved => 'Im Buch gespeichert.';

  @override
  String get epubSaveChanged =>
      'Das Buch hat sich auf dem Datenträger geändert, während du geschrieben '
      'hast. Deine Änderungen wurden auf den neuen Text angewendet: Sieh sie '
      'dir an und speichere erneut.';

  @override
  String get epubSaveUnverified =>
      'Das neue Buch stimmte nicht mit dem alten überein, daher wurde nichts '
      'geändert.';

  @override
  String get epubSaveRefused =>
      'Dieses Buch kann nicht mehr bearbeitet werden, daher wurde nichts '
      'geändert.';

  @override
  String get epubSaveUnwritable =>
      'Das Buch konnte nicht geschrieben werden: Es fehlt Platz oder die '
      'Berechtigung. Es wurde nichts geändert.';

  @override
  String get epubSaveStale =>
      'Der Text hat sich geändert, während die Änderungen geprüft wurden. '
      'Sieh sie dir an und speichere erneut.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Das Buch ist gespeichert, aber 1 Notiz konnte nicht aktualisiert '
            'werden.'
      : 'Das Buch ist gespeichert, aber $count Notizen konnten nicht '
            'aktualisiert werden.';

  @override
  String get epubSaveTryAgain => 'Erneut versuchen';

  @override
  String get epubSaveUnexpected =>
      'Das Buch konnte nicht gespeichert werden. Es wurde nichts geändert; '
      'die Einzelheiten stehen im Protokoll.';

  @override
  String get epubShowControlsHint => 'Bedienelemente zeigen';
  @override
  String get epubStatusClockTitle => 'Uhrzeit im Vollbild';
  @override
  String get epubStatusBatteryTitle => 'Akkustand im Vollbild';
  @override
  String get epubStatusSubtitle => 'Beim Lesen eines Buchs im Vollbild';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Vorlesen';
  @override
  String get readAloudFromHere => 'Ab hier vorlesen';
  @override
  String get readAloudStop => 'Vorlesen beenden';
  @override
  String get readAloudPrevious => 'Vorheriger Absatz';
  @override
  String get readAloudNext => 'Nächster Absatz';
  @override
  String get readAloudPause => 'Pause';
  @override
  String get readAloudResume => 'Fortsetzen';
  @override
  String readAloudSpeed(String speed) => 'Tempo $speed';
  @override
  String get readAloudSpeedTitle => 'Tempo';
  @override
  String get readAloudVoice => 'Stimme';
  @override
  String get readAloudVoiceTitle => 'Stimme und Tempo';
  @override
  String readAloudVoiceNumber(int n) => 'Stimme $n';
  @override
  String get readAloudDefault => 'Standardstimme';
  @override
  String get readAloudLanguage => 'Sprache';
  @override
  String get readAloudFromBook => 'aus dem Buch';
  @override
  String get readAloudOnDevice => 'auf dem Gerät';
  @override
  String get readAloudNeedsNetwork => 'braucht das Netz';
  @override
  String readAloudListen(String voice) => '$voice anhören';
  @override
  String get readAloudSettings => 'Sprachausgabe-Einstellungen';
  @override
  String get readAloudBackToVoice => 'Zurück zur Stimme';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · Absatz $paragraph von $paragraphs';
  @override
  String get readAloudPaused => 'Pausiert';
  @override
  String get readAloudDeviceVoice => 'Gerätestimme';
  @override
  String readAloudNoVoiceTitle(String language) => 'Keine Stimme für $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Dieses Buch ist auf $language, aber das Gerät hat keine Stimme dafür. '
      'Du kannst eine in den Sprachausgabe-Einstellungen des Systems '
      'installieren oder es mit der Standardstimme vorlesen lassen.';
  @override
  String get readAloudUseDefault => 'Standardstimme verwenden';
  @override
  String get readAloudInstallVoice => 'Stimme installieren';
  @override
  String get readAloudSample => 'So liest diese Stimme.';
  @override
  String get readAloudChannel => 'Vorlesen';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Linkformat';
  @override
  String get linkTypeSubtitle => 'Was der Link-Knopf im Editor einfügt';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Links nach Umbenennen oder Verschieben aktualisieren';
  @override
  String get linkUpdateSubtitle =>
      'Was mit Links geschieht, die auf eine umbenannte oder verschobene '
      'Notiz oder einen Ordner zeigen';
  @override
  String get linkUpdateAutomatic => 'Automatisch';
  @override
  String get linkUpdateAsk => 'Jedes Mal fragen';
  @override
  String get linkUpdateNever => 'Nie';
  @override
  String get linkUpdateAskTitle => 'Links aktualisieren?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notizen, die auf das Verschobene verweisen: $notes. Ihre Links '
      'aktualisieren?';
  @override
  String get linkUpdateConfirm => 'Aktualisieren';
  @override
  String get linkUpdateKeep => 'Unverändert lassen';
  @override
  String get newItemLocationTitle => 'Neue Notizen und Ordner kommen in';
  @override
  String get newItemLocationRoot => 'Bibliothekswurzel';
  @override
  String get newItemLocationOpenNote => 'Ordner der geöffneten Notiz';
  @override
  String get indentWidthTitle => 'Einzugstiefe';
  @override
  String get indentWidthSubtitle => 'Leerzeichen pro Einzugsebene im Editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Sprache';
  @override
  String get languageSubtitle => 'Die Sprache der App-eigenen Texte';
  @override
  String get languageSystem => 'System';
  @override
  String get weekStartTitle => 'Erster Wochentag';
  @override
  String get weekStartSubtitle =>
      'Mit welchem Tag die Kalender die Woche beginnen. Standardmäßig der des '
      'Systems; ein hier gewählter Tag gilt auf jedem Gerät der Bibliothek.';
  @override
  String get weekStartSystem => 'System';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Eintrag hinzufügen';
  @override
  String get listAddTooltip => 'Eintrag hinzufügen';
  @override
  String get listEmpty => 'Noch keine Einträge';
  @override
  String get listDragHandleLabel => 'Eintrag umsortieren';
  @override
  String get shoppingListName => 'Einkaufsliste';
  @override
  String get checklistName => 'Checkliste';
  @override
  String get shoppingQuantityLabel => 'Menge';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Noch keine Aufnahmen';
  @override
  String get audioRecord => 'Aufnehmen';
  @override
  String get audioStop => 'Stopp';
  @override
  String get audioPlay => 'Abspielen';
  @override
  String get audioDelete => 'Aufnahme löschen';
  @override
  String get audioImport => 'Audiodatei importieren';
  @override
  String get audioRecording => 'Aufnahme läuft…';
  @override
  String get audioPermissionDenied =>
      'Mikrofonzugriff verweigert — für Aufnahmen erforderlich.';
  @override
  String get newAudioNoteTitle => 'Neue Sprachnotiz';
  @override
  String get newAudioNoteDefault => 'Meine Aufnahme';
  @override
  String get showAudioTooltip => 'Aufnahmen anzeigen';
  @override
  String get audioMessageHint => 'Notiz schreiben…';
  @override
  String get audioSend => 'Senden';
  @override
  String get audioRename => 'Aufnahme umbenennen';
  @override
  String get audioDescriptionHint => 'Beschreibe diese Aufnahme…';
  @override
  String get audioEditDescription => 'Beschreibung bearbeiten';
  @override
  String get audioCopyDescription => 'Beschreibung kopieren';
  @override
  String get audioDescriptionCopied => 'Beschreibung kopiert';
  @override
  String get audioDeleteNote => 'Notiz löschen';
  @override
  String get audioEditNote => 'Notiz bearbeiten';
  @override
  String get audioPause => 'Pause';
  @override
  String get audioSpeed => 'Wiedergabegeschwindigkeit';
  @override
  String get audioEditTitle => 'Titel bearbeiten';
  @override
  String get audioTitleHint => 'Titel für diese Aufnahme…';
  @override
  String audioUntitled(int n) => 'Aufnahme $n';
  @override
  String get audioMoreActions => 'Weitere Aktionen';
  @override
  String get audioDiscardRecording => 'Aufnahme verwerfen';
  @override
  String get audioPauseRecording => 'Aufnahme pausieren';
  @override
  String get audioResumeRecording => 'Aufnahme fortsetzen';
  @override
  String get audioRecordingPaused => 'Pausiert';
  @override
  String get audioSavingRecording => 'Wird gespeichert…';

  @override
  String get audioSlideUpToLock => 'Nach oben ziehen zum Sperren';
  @override
  String get audioPlayFailed => 'Audio konnte nicht abgespielt werden';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Schnellnotiz';
  @override
  String get trayOpen => 'Niman öffnen';
  @override
  String get trayQuit => 'Beenden';
  @override
  String get closeToTrayTitle => 'In den Infobereich schließen';
  @override
  String get closeToTraySubtitle =>
      'Das × des Fensters blendet Niman aus und lässt es laufen, damit '
      'Erinnerungen weiter kommen. Beenden über das Menü des Symbols.';
  @override
  String get shortcutNewTodo => 'Neue Aufgabe';
  @override
  String get shortcutNewNote => 'Neue Notiz';
  @override
  String get shortcutNewList => 'Neue Liste';
  @override
  String get shortcutNewAudio => 'Neue Sprachnotiz';
  @override
  String get shortcutToggleSidebar => 'Dateibaum anzeigen oder ausblenden';
  @override
  String get shortcutCloseTab => 'Aktuelle Notiz schließen';
  @override
  String get shortcutReopenTab => 'Geschlossenen Tab wieder öffnen';
  @override
  String get shortcutNextTab => 'Nächste offene Notiz';
  @override
  String get shortcutPreviousTab => 'Vorherige offene Notiz';
  @override
  String get shortcutNoteBack => 'Zurück';
  @override
  String get shortcutNoteForward => 'Vorwärts';
  @override
  String get shortcutEditorSection => 'Im Editor';
  @override
  String get shortcutFormatSection => 'Formatierung';
  @override
  String get shortcutCursorSection => 'Cursor und Auswahl';
  @override
  String get cursorWordLeft => 'Wort links';
  @override
  String get cursorWordRight => 'Wort rechts';
  @override
  String get cursorRowStart => 'Anfang der Zeile (Anzeige)';
  @override
  String get cursorRowEnd => 'Ende der Zeile (Anzeige)';
  @override
  String get cursorLineStart => 'Anfang der Zeile';
  @override
  String get cursorLineEnd => 'Ende der Zeile';
  @override
  String get cursorNoteStart => 'Anfang der Notiz';
  @override
  String get cursorNoteEnd => 'Ende der Notiz';
  @override
  String get cursorParagraphUp => 'Vorheriger Absatz';
  @override
  String get cursorParagraphDown => 'Nächster Absatz';
  @override
  String get cursorPageUp => 'Seite hoch';
  @override
  String get cursorPageDown => 'Seite runter';
  @override
  String get cursorDeleteWordBefore => 'Wort davor löschen';
  @override
  String get cursorDeleteWordAfter => 'Wort danach löschen';
  @override
  String get cursorDeleteToLineStart => 'Bis Zeilenanfang löschen';
  @override
  String get cursorDeleteToLineEnd => 'Bis Zeilenende löschen';
  @override
  String cursorSelect(String what) => 'Auswählen: $what';
  @override
  String get shortcutFind => 'Suchen';
  @override
  String get shortcutReplace => 'Suchen und ersetzen';
  @override
  String get shortcutSavingNote =>
      'Änderungen werden automatisch gespeichert: es gibt kein '
      'Speichern-Kürzel.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Wird geladen…';
  @override
  String get noteStatusSaving => 'Wird gespeichert…';
  @override
  String get noteStatusUnsaved => 'Nicht gespeichert';
  @override
  String get noteStatusSaved => 'Gespeichert';
  @override
  String get noteStatusError => 'Fehler';
  @override
  String get noteStatusSaveFailed => 'Nicht gespeichert · erneut versuchen';
  @override
  String get noteSaveFailedSnack =>
      'Die Notiz konnte nicht gespeichert werden. Niman versucht es erneut.';
  @override
  String get noteStatusGone => 'Nicht auf dem Datenträger · erneut speichern';
  @override
  String get noteGoneSnack =>
      'Diese Notiz ist nicht mehr auf dem Datenträger. Ihr Text bleibt '
      'hier erhalten – tippen Sie auf den Status, um sie erneut zu '
      'speichern.';
  @override
  String noteHeldSaveFailed(String name) =>
      '„$name“ konnte nicht gespeichert werden. Der Text bleibt im '
      'Speicher erhalten.';
  @override
  String get noteChangedOnDisk =>
      'Ein anderes Programm hat diese Notiz geändert. Diese Fassung ist im '
      'Verlauf gesichert.';
  @override
  String get noteNotText =>
      'Diese Datei ist keine Textnotiz, daher kann '
      'Niman sie hier nicht anzeigen.';
  @override
  String get noteReadAsWindows1252 =>
      'Diese Datei ist nicht UTF-8 und wurde deshalb als Windows-1252 '
      'gelesen. Beim Speichern wird sie als UTF-8 geschrieben.';
  @override
  String get noteLoadFailed => 'Diese Notiz konnte nicht geöffnet werden.';
  @override
  String get noteLoadMissing =>
      'Die Datei dieser Notiz ist nicht mehr auf dem Datenträger.';
  @override
  String get noteLoadDenied => 'Niman darf diese Notiz nicht lesen.';
  @override
  String get noteLoadLocked =>
      'Ein anderes Programm verwendet diese Notiz. Versuche es gleich noch '
      'einmal.';
  @override
  String wordCount(int count) => count == 1 ? '1 Wort' : '$count Wörter';
  @override
  String wordGoalTooltip(int count, int goal) => 'Wortziel: $count / $goal';
  @override
  String get outlineTooltip => 'Übersicht';
  @override
  String get outlineNoHeadings => 'Keine Überschriften';
  @override
  String get outlineNoTitle => '(ohne Titel)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Fett';
  @override
  String get toolbarItalic => 'Kursiv';
  @override
  String get toolbarStrikethrough => 'Durchgestrichen';

  @override
  String get toolbarHighlight => 'Hervorheben';
  @override
  String get toolbarSuperscript => 'Oberhalb';
  @override
  String get toolbarUnderline => 'Unterstreichen';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Codeblock';
  @override
  String get toolbarImage => 'Bild einfügen';
  @override
  String get toolbarTable => 'Tabelle';

  @override
  String get toolbarColumns => 'Spalten';

  @override
  String get columnsLeft => 'Linke Spalte';

  @override
  String get columnsRight => 'Rechte Spalte';
  @override
  String get tableRow => 'Zeile';
  @override
  String get tableColumn => 'Spalte';
  @override
  String get tableAddRowAbove => 'Zeile darüber einfügen';
  @override
  String get tableAddRowBelow => 'Zeile darunter einfügen';
  @override
  String get tableMoveRowUp => 'Zeile nach oben';
  @override
  String get tableMoveRowDown => 'Zeile nach unten';
  @override
  String get tableDuplicateRow => 'Zeile duplizieren';
  @override
  String get tableDeleteRow => 'Zeile löschen';
  @override
  String get tableAddColumnLeft => 'Spalte links einfügen';
  @override
  String get tableAddColumnRight => 'Spalte rechts einfügen';
  @override
  String get tableMoveColumnLeft => 'Spalte nach links';
  @override
  String get tableMoveColumnRight => 'Spalte nach rechts';
  @override
  String get tableAlignLeft => 'Linksbündig';
  @override
  String get tableAlignCenter => 'Zentriert';
  @override
  String get tableAlignRight => 'Rechtsbündig';
  @override
  String get tableDuplicateColumn => 'Spalte duplizieren';
  @override
  String get tableDeleteColumn => 'Spalte löschen';
  @override
  String get tableSortAscending => 'Nach Spalte sortieren (A → Z)';
  @override
  String get tableSortDescending => 'Nach Spalte sortieren (Z → A)';
  @override
  String get tableAddRow => 'Zeile hinzufügen';
  @override
  String get tableAddColumn => 'Spalte hinzufügen';
  @override
  String get cheatsheetTitle => 'Markdown-Spickzettel';
  @override
  String get cheatsheetCopy => 'Kopieren';
  @override
  String get cheatsheetCopied => 'Kopiert';
  @override
  String get copyCode => 'Code kopieren';
  @override
  String get codeCopied => 'Code kopiert';
  @override
  String get cheatsheetInsert => 'In die Notiz einfügen';
  @override
  String get cheatHeadings => 'Überschriften';
  @override
  String get cheatEmphasis => 'Fett, kursiv, durchgestrichen';
  @override
  String get cheatHtmlFormats => 'Unterstrichen, hochgestellt, tiefgestellt';
  @override
  String get cheatLists => 'Listen';
  @override
  String get cheatChecklists => 'Checklisten';
  @override
  String get cheatQuotes => 'Zitate';

  @override
  String get cheatCallouts => 'Callouts';
  @override
  String get cheatLinks => 'Links';
  @override
  String get cheatWikilinks => 'Links zu Notizen';
  @override
  String get cheatEmbeds => 'Bilder und Einbettungen';
  @override
  String get cheatTags => 'Tags';
  @override
  String get cheatInlineCode => 'Code im Satz';
  @override
  String get cheatCodeBlocks => 'Codeblöcke';
  @override
  String get cheatMath => 'Mathematik';
  @override
  String get cheatTables => 'Tabellen';

  @override
  String get cheatColumns => 'Spalten';
  @override
  String get cheatFootnotes => 'Fußnoten';
  @override
  String get cheatRule => 'Trennlinie';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB-Metadaten';
  @override
  String get cheatTemplates => 'Vorlagen-Platzhalter';
  @override
  String get menuAddLink => 'Link hinzufügen';
  @override
  String get menuAddExternalLink => 'Externen Link hinzufügen';
  @override
  String get menuOpenLink => 'Link öffnen';
  @override
  String get menuCopyLink => 'Link kopieren';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Absatz';
  @override
  String get menuInsert => 'Einfügen';
  @override
  String get menuBody => 'Fließtext';
  @override
  String get formatSubscript => 'Tiefgestellt';
  @override
  String get formatInlineCode => 'Code';
  @override
  String get insertFootnote => 'Fußnote';
  @override
  String get insertCallout => 'Callout';
  @override
  String get insertRule => 'Trennlinie';
  @override
  String get insertCodeBlock => 'Codeblock';
  @override
  String get insertMathBlock => 'Mathematikblock';
  @override
  String get menuHeadingWord => 'Überschrift';
  @override
  String get toolbarHeading => 'Überschrift';
  @override
  String get toolbarList => 'Liste';
  @override
  String get toolbarOrderedList => 'Nummerierte Liste';
  @override
  String get toolbarChecklist => 'Checkliste';
  @override
  String get toolbarQuote => 'Zitat';
  @override
  String get toolbarIndent => 'Einzug vergrößern';
  @override
  String get toolbarOutdent => 'Einzug verkleinern';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Werkzeuge';
  @override
  String get formatPanelOpen => 'Format-Panel';
  @override
  String get toolbarInlineMath => 'Formel im Text';
  @override
  String get toolbarEmbedNote => 'Notiz einbetten';
  @override
  String get formatPanelBack => 'Zurück zur Tastatur';
  @override
  String get formatPanelBody => 'Text';
  @override
  String get formatPanelImage => 'Bild';
  @override
  String get formatPanelNoImage =>
      'Außerhalb einer Bibliothek gibt es keinen Ort, an den das Bild '
      'kopiert werden kann';
  @override
  String get editorToolsTitle => 'Editor-Werkzeuge';
  @override
  String get toolCountListTitle => 'Liste zählen';
  @override
  String get toolCountListSubtitle =>
      'Zählt zusammen, was die Zeilen aufführen, als Checkliste';
  @override
  String get toolCountListNeedsList => 'Diese Notiz hat keine Liste zum Zählen';
  @override
  String get tallySourceLabel => 'Liste';
  @override
  String get tallyCutLabel => 'Jede Zeile lesen als';
  @override
  String get tallyCutDash => 'Name - Werte';
  @override
  String get tallyCutColon => 'Name: Werte';
  @override
  String get tallyCutCommas => 'Werte, durch Komma getrennt';
  @override
  String get tallyCutWhole => 'Die ganze Zeile als ein Wert';
  @override
  String get tallySortLabel => 'Reihenfolge';
  @override
  String get tallySortCount => 'Häufigste zuerst';
  @override
  String get tallySortAlphabetical => 'Alphabetisch';
  @override
  String get tallySortFirstSeen => 'Wie aufgeführt';
  @override
  String get tallyInsert => 'Einfügen';
  @override
  String get tallyUpdate => 'Aktualisieren';
  @override
  String get tallyNothingToCount => 'Hier gibt es nichts zu zählen';
  @override
  String get headingDialogTitle => 'Überschriftsstufe';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Editor-Symbolleiste';
  @override
  String get toolbarSettingsHint =>
      'Ziehen zum Umsortieren; das Auge zeigt oder blendet einen Knopf '
      'aus.';
  @override
  String get toolbarShowButton => 'Zeigen';
  @override
  String get toolbarHideButton => 'Ausblenden';
  @override
  String get toolbarResetOrder => 'Standard wiederherstellen';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Vorschau zeigen';
  @override
  String get showEditorTooltip => 'Editor zeigen';
  @override
  String get noteModeEdit => 'Bearbeiten';
  @override
  String get noteModeRead => 'Lesen';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Notizen durchsuchen';
  @override
  String get searchModeWords => 'Wörter';
  @override
  String get searchModeContains => 'Enthält';
  @override
  String get searchEmptyHint =>
      'Tippen, um die Bibliothek zu durchsuchen. Filter wie #tag, in:ordner '
      'oder status:draft ergänzen; die Taste ? zeigt die Syntax';
  @override
  String get searchTooShortHint => 'Gib mindestens 2 Zeichen ein';
  @override
  String get searchBooksTitle => 'In PDFs und Büchern suchen';
  @override
  String get searchBooksSubtitle =>
      'Liest den Text der PDFs und EPUBs der Bibliothek im '
      'Hintergrund, damit die Suche ihn finden kann. Das dauert '
      'Minuten bis Stunden, und die Wörter liegen nur in einer Datei '
      'auf diesem Gerät.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Gelesene Bücher: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nicht lesbar: $count';
  @override
  String get searchBooksNone => 'Keine PDFs oder EPUBs in der Bibliothek';
  @override
  String get searchNoMatches => 'Keine Treffer';
  @override
  String get searchLoadMore => 'Mehr anzeigen';
  @override
  String get searchFiltersTooltip => 'Filter';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Ordner';
  @override
  String get searchFilterModifiedSince => 'Geändert seit';
  @override
  String get searchFilterModifiedBefore => 'Geändert vor';
  @override
  String get searchFilterCreatedSince => 'Erstellt seit';
  @override
  String get searchFilterCreatedBefore => 'Erstellt vor';
  @override
  String get searchFilterHasLinks => 'Hat Links';
  @override
  String get searchFilterHasTasks => 'Hat offene Aufgaben';
  @override
  String get searchFilterType => 'Notizart';
  @override
  String get searchFilterLinksTo => 'Verlinkt auf';
  @override
  String get searchOrderRelevance => 'Relevanz';
  @override
  String get searchHelpTitle => 'Suchsyntax';
  @override
  String get searchHelpWords => 'Beide Wörter; das letzte auch als Wortanfang';
  @override
  String get searchHelpPhrase => 'Die genaue Wortgruppe';
  @override
  String get searchHelpNot => 'Ohne das Wort';
  @override
  String get searchHelpOr => 'Eines von beiden (OR in Großbuchstaben)';
  @override
  String get searchHelpTag => 'Hat das Tag';
  @override
  String get searchHelpField => 'Frontmatter-Feld (auch status = draft geht)';
  @override
  String get searchHelpFolder => 'Im Ordner';
  @override
  String get searchHelpDates =>
      'Geändert oder erstellt: Jahr, Monat oder Tag, mit > < >= <=';
  @override
  String get searchHelpCompare =>
      'Notizen nach der Zahl oder dem Datum einer Eigenschaft, auch 18..30';
  @override
  String get searchHelpSort =>
      'in der Reihenfolge einer Eigenschaft; mit Minus die größten zuerst';
  @override
  String get searchHelpLinks => 'Hat einen Link auf eine andere Notiz';
  @override
  String get searchHelpType => 'Notizen dieser Art';
  @override
  String get searchHelpLinksTo => 'Notizen, die auf die Notiz verlinken';
  @override
  String get searchHelpNotes =>
      'OR verbindet zwei Wörter oder zwei Filter; zwischen einem Wort und '
      'einem Filter ist es nur das Wort OR.';
  @override
  String get searchInFolderAction => 'In diesem Ordner suchen';
  @override
  String get searchRecentTitle => 'Letzte Suchen';
  @override
  String get searchSavedTitle => 'Gespeicherte Suchen';
  @override
  String get searchRemoveRecent => 'Aus den letzten Suchen entfernen';
  @override
  String get searchSaveQuery => 'Diese Suche speichern';
  @override
  String get searchUnsaveQuery => 'Aus den gespeicherten Suchen entfernen';
  @override
  String get searchSavedMoveToTop => 'Nach oben verschieben';
  @override
  String get searchStop => 'Stopp';
  @override
  String searchScanning(int scanned, int total) =>
      'Suche… $scanned von $total Notizen';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Die ersten $shown von $total';
  @override
  String searchTasksAndEvents(int count) => 'Aufgaben und Termine · $count';
  @override
  String searchInBooks(int count) => 'In Büchern · $count';
  @override
  String searchBookPage(String page) => 'Seite $page';
  @override
  String searchNotes(int count) => 'Notizen · $count';
  @override
  String searchMatches(int count) => '$count Treffer';
  @override
  String searchMatchesAtLeast(int count) => '$count+ Treffer';
  @override
  String get searchMatchesFurther => 'Treffer weiter hinten';
  @override
  String get searchLookingInIndex => 'Durchsuche die Wörter des Index…';
  @override
  String get searchInsideWords =>
      'Keine ganzen Wörter gefunden — Treffer innerhalb von Wörtern';
  @override
  String get searchNoWholeWords => 'Keine ganzen Wörter gefunden';
  @override
  String get searchInsideWordsScan => 'In Wörtern suchen (liest alle Notizen)';
  @override
  String searchDidYouMean(String text) => 'Meinten Sie $text?';
  @override
  String searchGoal(String scope) => 'Ziel: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Ersetzen…';
  @override
  String get replaceInNoteAction => 'In dieser Notiz ersetzen…';
  @override
  String get replaceInThisNote => 'In dieser Notiz ersetzen';
  @override
  String get replaceWithLabel => 'Ersetzen durch';
  @override
  String get replaceCaseSensitive => 'Groß-/Kleinschreibung beachten';
  @override
  String get replaceWholeWordsHint =>
      'nur exakte Treffer ganzer Wörter werden ersetzt';
  @override
  String get replaceConfirm => 'Ersetzen';
  @override
  String get replaceCancel => 'Schließen';
  @override
  String get replaceUnavailable => 'Ersetzen ist gerade nicht verfügbar';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'jedes Vorkommen des Textes wird ersetzt, auch in Wörtern';
  @override
  String get replaceRegexHint =>
      r'der Ausdruck wird zeilenweise gelesen; $1 setzt eine Gruppe ein';
  @override
  String replaceRegexInvalid(String message) =>
      'Kein gültiger Ausdruck: $message';

  @override
  String get replaceRegexEmpty =>
      'Der Ausdruck kann auf keinen Text passen und würde daher überall '
      'ersetzen: Er muss etwas Text treffen';
  @override
  String replaceScopeCapped(int count) =>
      'in den ersten $count gefundenen Notizen: die Vorschau endet dort, das '
      'Ersetzen erreicht jede Notiz';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'In Notiz suchen';
  @override
  String get editorFindHint => 'Suchen';
  @override
  String get editorReplaceHint => 'Ersetzen';
  @override
  String get editorFindCaseTooltip => 'Groß-/Kleinschreibung beachten';
  @override
  String get editorFindWholeWordTooltip => 'Ganzes Wort';
  @override
  String get editorFindRegexTooltip => 'Regulärer Ausdruck';
  @override
  String get editorFindInSelectionTooltip => 'In Auswahl';
  @override
  String get editorFindPreserveCaseTooltip => 'Schreibung beibehalten';
  @override
  String get editorFindInvalidPattern => 'Ungültiges Muster';
  @override
  String get editorFindPreviousTooltip => 'Vorheriger Treffer';
  @override
  String get editorFindNextTooltip => 'Nächster Treffer';
  @override
  String get editorFindCloseTooltip => 'Suche schließen';
  @override
  String get readerFindListTooltip => 'Alle Treffer';
  @override
  String get readerContentsFilter => 'Titel filtern';
  @override
  String get editorFindReplaceModeTooltip => 'Ersetzen-Modus';
  @override
  String get editorReplaceOneTooltip => 'Diesen Treffer ersetzen';
  @override
  String get editorReplaceAllTooltip => 'Alle Treffer ersetzen';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tags';
  @override
  String get tagsTitle => 'Tags';
  @override
  String get tagsEmpty =>
      'Noch keine Tags — füge ein #tag oder Frontmatter-Tags hinzu';
  @override
  String get tagsBackTooltip => 'Zurück zur Suche';
  @override
  String get tagsNotesEmpty => 'Keine Notizen mit diesem Tag';
  @override
  String tagsNotesCapped(int limit) =>
      'Nur die ersten $limit sind aufgelistet — suche den Tag, um zu '
      'filtern';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Tag umbenennen';
  @override
  String get tagRenameField => 'Neuer Name';
  @override
  String tagRenameCount(int notes) => '$notes Notiz(en) werden umgeschrieben';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag gibt es schon: die beiden Tags werden zusammengeführt';
  @override
  String get tagRenameMergeAction => 'Zusammenführen';
  @override
  String get tagRenameInvalid =>
      'Ein Tag besteht aus Buchstaben, Ziffern, _ und -, mit / zwischen den '
      'Teilen';
  @override
  String tagRenameDone(String tag, int notes) =>
      'In $notes Notiz(en) in #$tag umbenannt';
  @override
  String tagRenameFailed(int failed) =>
      ' ($failed konnten nicht geschrieben werden)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Überschrift "$from" heißt jetzt "$to": Links darauf in $notes '
      'Notiz(en) aktualisieren?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings Überschriften wurden umbenannt: Links darauf in $notes '
      'Notiz(en) aktualisieren?';
  @override
  String get headingLinksUpdate => 'Links aktualisieren';
  @override
  String headingLinksDone(int notes) =>
      'Links in $notes Notiz(en) aktualisiert';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Erwähnungen ohne Link';
  @override
  String get unlinkedMentionsEmpty =>
      'Keine andere Notiz nennt diese ohne Link';
  @override
  String get unlinkedMentionsLink => 'Verlinken';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Link nicht gefunden';
  @override
  String get headingNotFoundTitle => 'Überschrift nicht gefunden';
  @override
  String get blockNotFoundTitle => 'Block nicht gefunden';
  @override
  String get ambiguousLinkTitle => 'Mehrere Notizen passen';
  @override
  String get linksToNoteTitle => 'Links auf diese Notiz';
  @override
  String get linksToNoteEmpty => 'Noch keine Notiz verlinkt hierher';
  @override
  String get linksToNoteEmbed => 'eingebettet';
  @override
  String get linksToNoteFurther => 'Weiter unten erwähnt';
  @override
  String linksUpdating(int done, int total) =>
      'Links werden aktualisiert: $done von $total';
  @override
  String get openLinkFailed => 'Link konnte nicht geöffnet werden';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Notiz existiert nicht';
  @override
  String missingNoteDialogBody(String path) => '„$path" erstellen?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Erledigt';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Alle Daten';
  @override
  String get todoFilter => 'Filtern';
  @override
  String get todoNoTokens => 'Keine Token in dieser Liste';
  @override
  String get todoEmptyOpen => 'Noch keine offenen Aufgaben';
  @override
  String get todoEmptyFiltered => 'Keine Aufgabe passt';
  @override
  String get todoTitle => 'Aufgaben';
  @override
  String get todoAddTooltip => 'Aufgabe hinzufügen';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Das todo.txt-Format';
  @override
  String get todoHelpTooltip => 'Format-Hilfe';
  @override
  String get todoHelpIntro =>
      'Deine Aufgaben sind eine einfache Textdatei, eine Aufgabe pro '
      'Zeile. Niman schreibt die Syntax für dich, aber nichts ist '
      'verborgen: Du kannst die Datei in jedem Editor bearbeiten und '
      'Niman liest sie wieder ein.';
  @override
  String get todoHelpFilesTitle => 'Die zwei Dateien';
  @override
  String get todoHelpFilesBody =>
      'Offene Aufgaben liegen in todo.txt im Wurzelverzeichnis deiner '
      'Bibliothek. Wenn du eine abschließt, wandert ihre Zeile nach '
      'done.txt, damit todo.txt kurz bleibt. Landet eine abgeschlossene '
      'Zeile wieder in todo.txt, archiviert Niman sie beim nächsten '
      'Lesen der Dateien.';
  @override
  String get todoHelpLineTitle => 'Aufbau einer Zeile';
  @override
  String get todoHelpLineBody =>
      'Alles vor der Beschreibung ist optional und muss in dieser '
      'Reihenfolge stehen:';
  @override
  String get todoHelpDoneBody =>
      'Markiert die Aufgabe als erledigt. Niman fügt sie hinzu, wenn du '
      'das Kontrollkästchen anhäkst.';
  @override
  String get todoHelpPriority => 'von (A) bis (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Priorität. A ist die höchste. Wird als Abzeichen in der Liste '
      'gezeigt.';
  @override
  String get todoHelpDatesBody =>
      'Erledigungsdatum, dann Erstellungsdatum. Mit nur einem Datum ist '
      'es das Erstellungsdatum, außer die Zeile beginnt mit x.';
  @override
  String get todoHelpTokensTitle => 'Projekte, Kontexte und Tags';
  @override
  String get todoHelpTokensBody =>
      'Überall in der Beschreibung wird ein Wort mit einem dieser '
      'Präfixe zu einem Chip, nach dem du filtern kannst. Nichts ist '
      'vorgegeben: Ein Token existiert, sobald du es schreibst.';
  @override
  String get todoHelpProjectBody =>
      'Wozu die Aufgabe gehört, zum Beispiel +küche oder +arbeit.';
  @override
  String get todoHelpContextBody =>
      'Wo oder wie du sie machst, zum Beispiel @zuhaus oder @anrufe.';
  @override
  String get todoHelpHashtagBody =>
      'Ein freies Label, für alles, was die anderen beiden nicht '
      'abdecken.';
  @override
  String get todoHelpTagsTitle => 'Daten und Erinnerungen';
  @override
  String get todoHelpTagsBody =>
      'Das sind Schlüssel:Wert-Tags. Niman schreibt sie aus dem '
      'Aufgaben-Dialog und liest sie überall dort, wo sie in der Zeile '
      'stehen.';
  @override
  String get todoHelpDueBody =>
      'Das Fälligkeitsdatum. Steuert das farbige Abzeichen und die '
      'Fälligkeitsfilter.';
  @override
  String get todoHelpRemBody =>
      'Wann eine Benachrichtigung gesendet wird, in deiner lokalen Zeit. '
      'Sie löst aus, wenn der Bildschirm aus ist und die App geschlossen.';
  @override
  String get todoHelpRemDesktop =>
      'Am Desktop muss Niman laufen, wenn der Zeitpunkt kommt: Die '
      'Erinnerung wird angezeigt, während die App offen ist, und es '
      'löst nichts aus, wenn sie geschlossen ist.';
  @override
  String get todoHelpOtherBody =>
      'Wird exakt so gespeichert, wie geschrieben, damit Tags anderer '
      'todo.txt-Apps den Hin- und Rückweg überstehen. Niman reagiert '
      'nicht darauf, rec: inklusive: Eine wiederkehrende Aufgabe wird '
      'noch nicht wiederholt.';
  @override
  String get todoHelpEditTitle => 'Bearbeiten außerhalb von Niman';
  @override
  String get todoHelpEditBody =>
      'Eine Aufgabe, die du nicht angefasst hast, wird bytegenau '
      'zurückgeschrieben, seltsame Abstände inklusive. Bearbeite eine '
      'Zeile, und Niman schreibt genau diese Zeile in ihrer kanonischen '
      'Form um und lässt den Rest der Datei in Ruhe.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Aufgabe hinzufügen';
  @override
  String get todoEditTitle => 'Aufgabe bearbeiten';
  @override
  String get todoDescriptionHint => 'Beschreibung';
  @override
  String get todoCancel => 'Abbrechen';
  @override
  String get todoSave => 'Speichern';
  @override
  String get todoEditAction => 'Bearbeiten';
  @override
  String get todoDeleteAction => 'Löschen';
  @override
  String get todoSetDue => 'Fälligkeit setzen';
  @override
  String get todoDueTomorrow => 'Morgen';
  @override
  String get todoDueNextWeek => 'In einer Woche';
  @override
  String get todoPickDate => 'Datum wählen…';
  @override
  String get todoQuickAddHint => 'Aufgabe hinzufügen — +Projekt @Kontext due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Überfällig';
  @override
  String get todoDueToday => 'Heute';
  @override
  String get todoDueNext7 => 'Nächste 7 Tage';
  @override
  String get todoDueNoDate => 'Ohne Datum';
  @override
  String get todoSectionLater => 'Später';
  @override
  String todoSectionPriority(String letter) => 'Priorität $letter';
  @override
  String get todoSectionNoPriority => 'Keine Priorität';
  @override
  String get todoClearFilters => 'Zurücksetzen';
  @override
  String todoFilteredCount(int shown, int total) => '$shown von $total';
  @override
  String todoFilterActive(int count) => 'Filtern · $count';
  @override
  String todoDoneOn(String date) => 'Erledigt $date';
  @override
  String get todoRowDue => 'Fällig';
  @override
  String get todoRowDueToday => 'Heute fällig';
  @override
  String get todoSortTooltip => 'Sortieren';
  @override
  String get todoSortDue => 'Fälligkeitsdatum';
  @override
  String get todoSortPriority => 'Priorität';
  @override
  String get todoSortCreation => 'Erstellungsdatum';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Keine';
  @override
  String get todoMorePriorities => 'Mehr…';
  @override
  String get todoPriorityTitle => 'Priorität';
  @override
  String get todoNoDueDate => 'Ohne Fälligkeitsdatum';
  @override
  String get todoNoReminder => 'Ohne Erinnerung';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontext';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Projekte';
  @override
  String get todoColumnContexts => 'Kontexte';
  @override
  String get todoColumnTags => 'Tags';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Aufgabenerinnerungen';
  @override
  String get todoReminderChannelDescription =>
      'Geplante Meldungen für Aufgaben mit Erinnerungszeit.';
  @override
  String get todoReminderBody => 'Aufgabenerinnerung';
  @override
  String get todoReminderFallbackTitle => 'Aufgabenerinnerung';
  @override
  String get todoReminderBlocked =>
      'Benachrichtigungen sind aus, daher erscheinen Erinnerungen nicht.';
  @override
  String get todoReminderBattery =>
      'Die Akkulaufzeit-Optimierung ist für Niman aktiv. Das System '
      'kann die App schlafen legen und ausstehende Erinnerungen verfallen '
      'lassen.';
  @override
  String get todoReminderInexact =>
      'Dieses Gerät erlaubt keine exakten Wecker, daher kann eine '
      'Erinnerung mit dem Bildschirm aus einige Minuten spät eintreffen.';
  @override
  String get reminderShowTokensTitle =>
      'Tags in Erinnerungs-Benachrichtigungen';
  @override
  String get reminderShowTokensSubtitle =>
      'Behält +projekt, @kontext und #tag in der Benachrichtigung. Wenn aus, '
      'nur den Text der Aufgabe.';
  @override
  String get todoReminderFixAction => 'Einstellungen öffnen';
  @override
  String get todoReminderDismissAction => 'Verwerfen';
  @override
  String get todoReminderDue => 'Fällig';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Abbrechen';
  @override
  String get actionDownload => 'Herunterladen';
  @override
  String get actionCreate => 'Erstellen';
  @override
  String get actionNew => 'Neu';
  @override
  String get actionSave => 'Speichern';
  @override
  String get actionClear => 'Leeren';
  @override
  String get actionChoose => 'Wählen';
  @override
  String get actionDelete => 'Löschen';
  @override
  String get actionRename => 'Umbenennen';
  @override
  String get renameNameInvalid =>
      'Der Name enthält ein Zeichen, das das Dateisystem ablehnt.';
  @override
  String renameNameTaken(String name) =>
      'Dieser Ordner enthält bereits „$name“.';
  @override
  String get actionMove => 'Verschieben';
  @override
  String get actionDuplicate => 'Duplizieren';
  @override
  String get saveAndClose => 'Speichern und schließen';
  @override
  String get closeUnsavedTitle => 'Nicht gespeicherte Änderungen';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}“ hat noch nicht gespeicherte Änderungen. '
          'Vor dem Schließen speichern?';
    }
    return '$names.length Notizen haben noch nicht gespeicherte '
        'Änderungen. Vor dem Schließen speichern?';
  }

  @override
  String get closeSaveFailed =>
      'Speichern nicht möglich; die Notiz bleibt geöffnet.';
  @override
  String get actionRestore => 'Wiederherstellen';
  @override
  String get actionEmpty => 'Leeren';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Seitenleiste ausblenden';
  @override
  String get showSidebarTooltip => 'Seitenleiste anzeigen';
  @override
  String get windowMinimizeTooltip => 'Minimieren';
  @override
  String get windowMaximizeTooltip => 'Maximieren';
  @override
  String get windowRestoreTooltip => 'Wiederherstellen';
  @override
  String get windowCloseTooltip => 'Schließen';
  @override
  String get tabFiles => 'Notizen';
  @override
  String get tabSearch => 'Suche';
  @override
  String get tabSettings => 'Einstellungen';
  @override
  String get quickNoteTitle => 'Schnellnotiz';
  @override
  String get treeEmpty => 'Noch keine Notizen';
  @override
  String get railHidePlace => 'In der Leiste ausblenden';
  @override
  String get emptyLibraryTitle => 'Hier ist noch nichts';
  @override
  String get emptyLibraryBody =>
      'Jede Notiz ist eine Markdown-Datei in dem Ordner, den du gewählt hast.';
  @override
  String get emptyLibraryWrite => 'Erste Notiz schreiben';
  @override
  String get emptyLibraryWriteHint => 'Benennen und losschreiben';
  @override
  String get emptyLibraryImportFolderHint => 'Auch ein Obsidian-Vault';
  @override
  String get emptyLibraryImportNotion => 'Aus Notion importieren';
  @override
  String get emptyLibraryImportNotionHint => 'Aus der exportierten Datei';
  @override
  String get selectANote => 'Notiz auswählen';
  @override
  String get showListTooltip => 'Liste anzeigen';
  @override
  String get editRawTooltip => 'Rohdaten bearbeiten';

  @override
  String get sortLastModified => 'Zuletzt geändert';

  @override
  String get sortDateCreated => 'Erstelldatum';

  @override
  String get sortSize => 'Größe';

  @override
  String get sortAscending => 'Aufsteigend';

  @override
  String get sortDescending => 'Absteigend';
  @override
  String get viewList => 'Liste';
  @override
  String get viewGrid => 'Raster';
  @override
  String get viewGroup => 'Ansicht';
  @override
  String get folderUpTooltip => 'Auf (Alt+Auf)';
  @override
  String get breadcrumbMoreTooltip => 'Weitere Ordner';
  @override
  String get libraryCrumb => 'Bibliothek';
  @override
  String folderEmpty(String name) => 'Noch nichts in $name';
  @override
  String get folderEmptyHint =>
      'Tippe auf +, um hier eine Notiz oder einen Ordner anzulegen.';
  @override
  String get newNoteTitle => 'Neue Notiz';
  @override
  String get newItemTooltip => 'Neu';
  @override
  String get closeMenuTooltip => 'Schließen';
  @override
  String get shellActionFailed => 'Aktion konnte nicht abgeschlossen werden';
  @override
  String get newFolderTitle => 'Neuer Ordner';
  @override
  String get newNoteSameFolder => 'Neue Notiz im selben Ordner';
  @override
  String get newFromTemplateSameFolder => 'Neu aus Vorlage im selben Ordner';
  @override
  String trashOriginalPath(String path) => 'war in $path';
  @override
  String get trashOriginalRoot => 'war im Hauptordner der Bibliothek';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 Element' : '$count Elemente';
  @override
  String get newNoteHere => 'Neue Notiz hier';
  @override
  String get newAudioNoteHere => 'Neue Sprachnotiz hier';
  @override
  String get newSlidesHere => 'Neue Präsentation hier';
  @override
  String get newFlashcardsHere => 'Neue Karteikarten hier';
  @override
  String get newFolderHere => 'Neuer Ordner hier';
  @override
  String get newListNoteTitle => 'Neue Listen-Notiz';
  @override
  String get newListNoteDefault => 'Meine Liste';
  @override
  String get setAsQuickNote => 'Als Schnellnotiz festlegen';
  @override
  String get currentQuickNote => 'Aktuelle Schnellnotiz';
  @override
  String pinnedSectionCount(int count) => 'Angeheftet · $count';
  @override
  String get templateFolderTitle => 'Vorlagen-Ordner';
  @override
  String get newFromTemplateTitle => 'Neu aus Vorlage';
  @override
  String get newFromTemplateHere => 'Neu aus Vorlage hier';
  @override
  String get templateOpenFailed => 'Vorlage konnte nicht geöffnet werden';
  @override
  String get templateFormTitle => 'Vorlage ausfüllen';
  @override
  String get templateFormBacklink => 'Verlinkt von';
  @override
  String get templateFormNoNote => 'Keine Notiz';
  @override
  String get templateFormPickNote => 'Notiz wählen';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Vorlagen-Platzhalter';
  @override
  String get templateHelpSubtitle =>
      'Datum, Titel und die übrigen auszufüllenden Werte';
  @override
  String get quickNoteSubtitle => 'Die Notiz, die der Reiter Kurznotiz öffnet';
  @override
  String get listFolderSubtitle => 'Die neuen Aufgabenlisten';
  @override
  String get templateFolderSubtitle => 'Die Quelle für „Neu aus Vorlage“';
  @override
  String get attachmentsFolderSubtitle => 'Bilder und Audio in einer Notiz';
  @override
  String get templateHelpIntro =>
      'Eine Vorlage ist eine gewöhnliche Notiz mit Löchern. Eine Notiz '
      'aus ihr zu erstellen kopiert ihren Text und füllt die Löcher.';
  @override
  String get templateHelpUnknown =>
      'Ein Platzhalter, den Niman nicht kennt, bleibt exakt so, wie '
      'geschrieben, damit ein Tippfehler in der Notiz sichtbar wird '
      'statt eine Zeile still zu fressen.';
  @override
  String get templateHelpValuesTitle => 'Werte';
  @override
  String get templateHelpTitleBody =>
      'Der Name, unter dem die Notiz erstellt wird.';
  @override
  String get templateHelpDateBody =>
      'Heute, und die Uhrzeit jetzt. Beide nehmen ein Format: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Datum und Uhrzeit zusammen.';
  @override
  String get templateHelpUuidBody =>
      'Eine frische Kennung, bei jedem Vorkommen anders.';
  @override
  String get templateHelpCounterBody =>
      'Eine Zahl, die pro Namen hochzählt und über Neustarts erhalten '
      'bleibt: Die erste Notiz schreibt 1, die nächste 2. Gleicher Name '
      'in einer Notiz schreibt die gleiche Zahl; mit |pad:3 kombinieren.';
  @override
  String get templateHelpCursorBody =>
      'Setzt den Cursor hier, wenn die Notiz erstellt wird; der Marker '
      'selbst wird nicht geschrieben. Der erste Marker gewinnt, keine '
      'Filter, nur neue Notizen — und die Tastatur öffnet sich auch mit '
      'ausgeschaltetem Auto-Fokus.';
  @override
  String get templateHelpDatesTitle => 'Ein Datum schreiben';
  @override
  String get templateHelpDatesBody =>
      'Diese stehen für Teile des Datums in einem Format. Alles andere '
      'ist wörtlich, und auch Text in einfachen Anführungszeichen. '
      'Monats- und Wochentagsnamen folgen der App-Sprache.';
  @override
  String get templateHelpYear => 'das Jahr: 2026, 26';
  @override
  String get templateHelpMonth => 'der Monat: 03, 3, März, März';
  @override
  String get templateHelpDay => 'der Tag: 09, 9, Montag, Mo.';
  @override
  String get templateHelpTime => 'Stunden, Minuten, Sekunden';
  @override
  String get templateHelpWeek => 'die ISO-Woche und das Quartal: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filter';
  @override
  String get templateHelpFiltersBody =>
      'Einem Wert können Filter folgen, von links nach rechts angewendet.';
  @override
  String get templateHelpCaseBody =>
      'Großschreibung, Kleinschreibung, und der Anfangsbuchstabe jedes '
      'Worts — ein Wort, das du selbst großgeschrieben hast, bleibt so.';
  @override
  String get templateHelpSlugBody =>
      'Die Link-Form des Textes, um einen Wikilink zu bauen.';
  @override
  String get templateHelpPadBody =>
      'Enden abschneiden; mit Nullen auf eine Breite auffüllen; ein '
      'Rückgriff, wenn der Wert leer ist.';
  @override
  String get templateHelpShiftBody =>
      'Ein Datum um Tage, Wochen, Monate oder Jahre verschieben — der '
      'Vortrag nächste Woche, die Datei vom letzten Monat.';
  @override
  String get templateHelpSnapBody =>
      'Ein Datum auf den Anfang oder das Ende seiner Woche, seines '
      'Monats oder seiner Jahres ansetzen.';
  @override
  String get templateHelpAskTitle => 'Etwas von dir verlangen';
  @override
  String get templateHelpAskBody =>
      'Vor der Erstellung erscheint ein Formular, ein Feld pro Frage — '
      'und eines für den Rückverweis, wenn die Vorlage ihn will. Dieselbe '
      'Beschriftung zweimal ist eine Frage, und ihre Antwort füllt '
      'jedes Vorkommen — Ordner und Dateiname inklusive.';
  @override
  String get templateHelpAskFieldBody =>
      'Ein Feld zum Tippen; der Text nach dem zweiten Doppelpunkt ist, '
      'mit dem es beginnt.';
  @override
  String get templateHelpChoiceBody =>
      'Eine Auswahl aus einer Liste, getrennt durch Kommas.';
  @override
  String get templateHelpWhereTitle => 'Wohin die Notiz geht';
  @override
  String get templateHelpWhereBody =>
      'Das sind kein Text: Das sind Anweisungen, und sie stehen in einem '
      'niman:-Block im eigenen Frontmatter der Vorlage. Der Block wird '
      'ausgeführt und dann entfernt, er erscheint also nie in der Notiz. '
      'Ihre Werte können Platzhalter enthalten.';
  @override
  String get templateHelpFolderBody =>
      'Der Ordner, in dem die Notiz erstellt wird, erstellt, wenn er '
      'nicht da ist. Ohne ihn landet die Notiz, wo du warst.';
  @override
  String get templateHelpFilenameBody =>
      'Wie die Notiz heißt. Eine Vorlage, die das angibt, wird nicht '
      'nach einem Namen gefragt.';
  @override
  String get templateHelpAppendBody =>
      'Fügt der Notiz hinzu, wenn sie schon da ist, statt eine zweite zu '
      'erstellen. Das macht aus einem Monat Meetings eine einzige Datei.';
  @override
  String get templateHelpOpenBody =>
      'Was passiert, wenn die Notiz existiert: der Editor (der '
      'Standard), die Vorschau, oder nichts — die Notiz wird abgelegt '
      'und du bleibst, wo du warst.';
  @override
  String get templateHelpAroundTitle => 'Woher sie kommt';
  @override
  String get templateHelpParentBody =>
      'Eine Notiz, die du im Formular wählst, die die auf dem Bildschirm '
      'vorschlägt; schreibe [[{{parent}}]] für einen Rückverweis.';
  @override
  String get templateHelpFolderValueBody =>
      'Der Ordner, in dem die Notiz gelandet ist.';
  @override
  String get templateHelpProjectBody =>
      'Der Ordner des Projekts, in dem die Notiz entsteht; außerhalb eines '
      'Projekts leer.';
  @override
  String get templateHelpClipboardBody =>
      'Was in der Zwischenablage liegt, und die Editor-Auswahl, wenn die '
      'Notiz von einer ausging.';
  @override
  String get templateHelpIncludeTitle => 'Ein Stück wiederverwenden';
  @override
  String get templateHelpIncludeBody =>
      'Fügt eine andere Vorlage ein, damit zehn Vorlagen eine einzige '
      'Checkliste teilen. Gesucht wird zuerst im Vorlagen-Ordner, und '
      'die .md kann weggelassen werden. Ihre eigenen Fragen kommen in '
      'dasselbe Formular.';
  @override
  String get templateHelpExampleTitle => 'Alles zusammen';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ keine Vorlage „$path“';
  @override
  String includeCycle(String path) => '⚠ „$path“ enthält sich selbst';
  @override
  String includeTooDeep(String path) => '⚠ „$path“ ist zu tief verschachtelt';
  @override
  String get frontmatterTitle => 'Eigenschaften';
  @override
  String get frontmatterPanelTitle => 'Eigenschaften-Leiste';
  @override
  String get frontmatterPanelSubtitle =>
      'Zeigt die Eigenschaften der Notiz darüber. Geschlossen, bis '
      'du es öffnest.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Eigenschaftenbereich im Quellmodus';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Auch über dem Quelltext zeigen, in dem der Frontmatter-Block '
      'schon zu sehen ist.';

  @override
  String get convertHtmlOnPasteTitle => 'HTML beim Einfügen umwandeln';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Von einer Webseite kopierter Text wird als Markdown eingefügt. Der'
      ' '
      'Befehl „Als Markdown einfügen“ fügt dann den reinen Text ein.';
  @override
  String get smartTypographyTitle => 'Intelligente Typografie';
  @override
  String get smartTypographySubtitle =>
      'Beim Tippen werden gerade Anführungszeichen je nach Sprache '
      'der Notiz typografisch, -- wird zum Halbgeviertstrich, --- '
      'zum Geviertstrich und ... zum Auslassungszeichen. Nie in '
      'Code, Formeln oder Eigenschaften.';
  @override
  String get frontmatterShowRaw => 'Rohes YAML';
  @override
  String get frontmatterShowFields => 'Felder';
  @override
  String get frontmatterAddField => 'Eigenschaft hinzufügen';
  @override
  String get frontmatterNewField => 'Neue Eigenschaft';
  @override
  String get frontmatterEditField => 'Eigenschaft bearbeiten';
  @override
  String get frontmatterKeyLabel => 'Schlüssel';
  @override
  String get frontmatterValueLabel => 'Wert';
  @override
  String get frontmatterTypeLabel => 'Typ';
  @override
  String get frontmatterListHint => 'Einträge mit Kommas trennen';
  @override
  String get frontmatterRemoveField => 'Eigenschaft entfernen';
  @override
  String get frontmatterNoFields => 'Keine Eigenschaften';
  @override
  String get frontmatterKeyUnavailable =>
      'Diese Eigenschaft existiert bereits und lässt sich hier '
      'nicht bearbeiten.';
  @override
  String get frontmatterTypeText => 'Text';
  @override
  String get frontmatterTypeNumber => 'Zahl';
  @override
  String get frontmatterTypeDate => 'Datum';
  @override
  String get frontmatterTypeBoolean => 'Boolesch';
  @override
  String get frontmatterTypeList => 'Liste';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter nicht gelesen: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Das Frontmatter von „$template“ wurde nicht gelesen, daher haben '
      'sein Ordner und Dateiname nichts getan: $reason';
  @override
  String get templatePickerTitle => 'Vorlage wählen';
  @override
  String templatePickerEmpty(String folder) =>
      'Noch keine Vorlagen. Lege eine Notiz in $folder/ ab, und sie wird '
      'eine.';

  // Tree actions.
  @override
  String get actionPin => 'Anheften';
  @override
  String get actionUnpin => 'Loslösen';
  @override
  String get pinToWidget => 'An Home-Widget anheften';
  @override
  String get pinnedForWidget =>
      'Geheftet: füge jetzt das Notiz-Widget zum Startbildschirm hinzu';
  @override
  String get pinWidgetUnavailable =>
      'Home-Bildschirm-Widgets sind auf Android verfügbar';

  @override
  String get widgetOffTodo =>
      'Aufgaben sind in dieser Bibliothek ausgeschaltet';
  @override
  String get widgetOffStudy => 'Lernen ist in dieser Bibliothek ausgeschaltet';
  @override
  String get widgetOffWidgets =>
      'Home-Bildschirm-Widgets sind in dieser Bibliothek ausgeschaltet';
  @override
  String get widgetOpenFeatures => 'Funktionen öffnen';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Im Dateimanager anzeigen';
  @override
  String get openInDefaultApp => 'Mit Standard-App öffnen';
  @override
  String get newTab => 'Neuer Tab';
  @override
  String get launcherRecent => 'Zuletzt geöffnet';
  @override
  String get openNotesTooltip => 'Offene Notizen';
  @override
  String get closeTabTooltip => 'Schließen';
  @override
  String get openInNewTab => 'In neuem Tab öffnen';
  @override
  String get splitRight => 'Rechts teilen';
  @override
  String get splitDown => 'Unten teilen';
  @override
  String get moveToOtherPane => 'In den anderen Bereich verschieben';
  @override
  String get openBeside => 'Daneben öffnen';
  @override
  String get actionOpen => 'Öffnen';
  @override
  String get revealInTree => 'Im Baum zeigen';
  @override
  String get closeAllNotes => 'Alle schließen';
  @override
  String get tabCloseOthers => 'Andere schließen';
  @override
  String get tabCloseToRight => 'Rechts schließen';
  @override
  String get copyPathAction => 'Pfad kopieren';
  @override
  String get copyAsWikilinkAction => 'Als Wikilink kopieren';
  @override
  String get sidePanelTooltip => 'Seitenleiste ein- oder ausblenden';
  @override
  String get historyAllVersions => 'Alle Versionen';
  @override
  String get commandPaletteTitle => 'Befehlspalette';
  @override
  String get goToNoteTitle => 'Zur Notiz';
  @override
  String get paletteGroupNote => 'Notiz';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Ansicht';
  @override
  String get paletteGroupLibrary => 'Bibliothek';
  @override
  String get paletteGroupGoTo => 'Gehe zu';
  @override
  String get appMenuTooltip => 'Menü';
  @override
  String get appMenuHelp => 'Hilfe';
  @override
  String get macMenuWindow => 'Fenster';
  @override
  String get paletteGroupJournal => 'Tagebuch';
  @override
  String get journalToday => 'Heutiger Eintrag';
  @override
  String get journalPrevious => 'Vorheriger Eintrag';
  @override
  String get journalNext => 'Nächster Eintrag';
  @override
  String get commandNeedJournalEntry => 'Braucht einen offenen Tagebucheintrag';
  @override
  String journalCreateAsk(String day) =>
      'Für $day gibt es noch keinen Eintrag. Anlegen?';
  @override
  String journalTemplateMissing(String path) =>
      'Die Tagebuchvorlage $path ließ sich nicht lesen: Der Eintrag wurde '
      'ohne sie angelegt.';
  @override
  String get journalIntro =>
      'Eine Notiz pro Tag, beim ersten Öffnen des Tages aus einer Vorlage '
      'angelegt. Diese Einstellungen reisen mit der Bibliothek.';
  @override
  String get journalFolderTitle => 'Tagebuchordner';
  @override
  String get journalFolderSubtitle => 'Wohin die Einträge kommen';
  @override
  String get journalEntryNameTitle => 'Name des Eintrags';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM oder M, DD oder D für das Datum; / legt einen Ordner an; Text '
      "in 'Anführungszeichen' bleibt, wie er ist";
  @override
  String journalEntryNamePreview(String path) => 'Heutiger Eintrag: $path';
  @override
  String get journalEntryNameInvalid =>
      'Braucht YYYY, einen Monat (MM oder M) und einen Tag (DD oder D), und '
      'nichts, was ein Dateiname nicht enthalten darf';
  @override
  String get journalTemplateTitle => 'Vorlage';
  @override
  String get journalTemplateSubtitle => 'Womit ein neuer Eintrag beginnt';
  @override
  String get journalTemplateNone => 'Keine: eine Überschrift mit dem Datum';
  @override
  String get journalDayStartTitle => 'Ein neuer Tag beginnt um';
  @override
  String get journalDayStartSubtitle =>
      'Lange auf? Um 04:00 bleibt die Nacht beim Vortag';
  @override
  String get journalRecent => 'Zuletzt';
  @override
  String journalStreak(int days) => 'Serie in Tagen: $days';
  @override
  String get journalOnThisDay => 'An diesem Tag';
  @override
  String get journalWeeklyReview => 'Wochenrückblick';
  @override
  String get journalTasksDone => 'Erledigte Aufgaben';
  @override
  String get journalWeekEmpty => 'Nichts in dieser Woche';
  @override
  String get journalNoEntry => 'Kein Eintrag für diesen Tag';
  @override
  String get journalOpenEntry => 'Öffnen';
  @override
  String get journalNewEntry => 'Neuer Tagebucheintrag';
  @override
  String get journalShowCalendar => 'Kalender zeigen';
  @override
  String get journalFabToday => 'Heutiger Tagebucheintrag';
  @override
  String get journalEvents => 'Termine';
  @override
  String get journalDayEntry => 'Eintrag des Tages';
  @override
  String get journalDayTasks => 'Aufgaben des Tages';
  @override
  String journalWeek(int week) => 'Woche $week';
  @override
  String journalDueOn(String day) => 'Fällig am $day';
  @override
  String get commandsTitle => 'Befehle';
  @override
  String get commandsIntro =>
      'Die Befehlspalette bietet nur die Befehle an, die dort ausführbar '
      'sind, wo du gerade bist. Hier stehen alle, und wann jeder erscheint.';
  @override
  String get commandsKeysNote =>
      'Hier wird nichts geändert. Die Tasten sind die unter „Tastaturkürzel“ '
      'festgelegten und folgen jeder Änderung dort.';
  @override
  String get commandsOpenShortcuts => 'Tasten unter „Tastaturkürzel“ ändern';
  @override
  String get commandsChangeKeyTooltip => 'Unter „Tastaturkürzel“ ändern';
  @override
  String get commandsSubtitle =>
      'Was die Befehlspalette ausführen kann, und wann';
  @override
  String get keyboardShortcutsSubtitle => 'Die Tasten jedes Befehls ändern';
  @override
  String get commandNeedNone => 'Immer verfügbar';
  @override
  String get commandNeedOpenNote => 'Braucht eine offene Notiz';
  @override
  String get commandNeedTextNote => 'Braucht eine offene Textnotiz';
  @override
  String get commandNeedProseNote => 'Braucht eine Prosa-Notiz';
  @override
  String get commandNeedWideWindow => 'Nur in breiten Fenstern';
  @override
  String get commandNeedDesktop => 'Nur auf dem Desktop';
  @override
  String get commandNeedNotInZen => 'Nicht im Zen-Modus';
  @override
  String get commandNeedZenRoom => 'Desktop, mit einer Notiz in einem Tab';
  @override
  String get commandNeedPreview =>
      'Mit aktivierter Vorschau, bei einer Textnotiz';
  @override
  String get commandNeedTwoEditors => 'Wenn beide Editoren aktiviert sind';
  @override
  String get searchBoxLabel => 'Suchen oder ausführen';
  @override
  String get searchCloseTooltip => 'Suche schließen';
  @override
  String get paletteAll => 'Alle';
  @override
  String get paletteShowAllBeside => 'Alle Ergebnisse daneben anzeigen';
  @override
  String get paletteShowAll => 'Alle Ergebnisse anzeigen';
  @override
  String paletteNewNote(String text) => 'Neue Notiz „$text“';
  @override
  String get paletteFilterFooter => 'Tab zum Filtern';
  @override
  String get paletteHint => 'Notizen, Aufgaben und Befehle suchen';
  @override
  String get paletteNoResults => 'Keine Treffer';
  @override
  String get paletteCommands => 'Befehle';
  @override
  String get paletteNotes => 'Notizen';
  @override
  String get paletteFooter =>
      '↑↓ zum Bewegen · ↵ zum Ausführen · Esc zum Schließen';
  @override
  String get paletteFooterTouch =>
      'Tippen zum Ausführen · die Nadel hält es oben';
  @override
  String get palettePinned => 'Angepinnt';
  @override
  String get palettePin => 'Anpinnen';
  @override
  String get paletteUnpin => 'Lösen';
  @override
  String get palettePinFooter => 'alt+P zum Anpinnen';
  @override
  String get spellCheckScanning => 'Notiz wird geprüft…';
  @override
  String get spellCheckAgain => 'Erneut prüfen';
  @override
  String spellCheckCapped(int count) =>
      'Die ersten $count werden angezeigt: einige korrigieren, dann für den '
      'Rest erneut prüfen';
  @override
  String get dropHint =>
      'Markdown-Dateien ablegen, um sie zu öffnen, oder einen Ordner, um ihn '
      'zu importieren';
  @override
  String get dropNothing =>
      'Der Desktop hat für dieses Ablegen keine Dateien übergeben.';
  @override
  String get importFolderAction => 'Importieren';
  @override
  String get notionImportTitle => 'Notion-Export importieren';
  @override
  String get notionImportFailed =>
      'Notion-Export konnte nicht importiert werden';
  @override
  String get icsImportTitle => 'Termine aus einer .ics-Datei importieren';
  @override
  String get icsExportTitle => 'Termine als .ics-Datei exportieren';
  @override
  String icsImported(int count) => 'Importierte Termine: $count';
  @override
  String icsDuplicates(int count) => 'Schon im Kalender: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Wiederkehrende Termine Tag für Tag geschrieben: $events, als $lines '
      'Termine';
  @override
  String icsUnsupported(int count) =>
      'Wiederkehrende Termine nur am ersten Tag: $count';
  @override
  String icsSkipped(int count) => 'Ausgelassen: $count';
  @override
  String get icsImportFailed => 'Diese Datei konnte nicht importiert werden';
  @override
  String icsExported(int count) => 'Exportierte Termine: $count';
  @override
  String get icsExportAll => 'Alle Termine';
  @override
  String get icsExportRange => 'Zeitraum wählen …';
  @override
  String get icsExportQuestion => 'Welche Termine exportieren?';
  @override
  String dropRejected(String names) =>
      'Hier öffnen sich nur Markdown-Dateien, EPUB-Bücher und Ordner: $names';
  @override
  String importFolderTitle(String name) => '„$name“ importieren?';
  @override
  String importFolderBody(int count) =>
      'Seine Markdown-Dateien ($count) werden in einen neuen Ordner der '
      'Bibliothek kopiert. Der abgelegte Ordner bleibt, wie er ist.';
  @override
  String importFolderDone(String folder) => 'Importiert nach $folder';
  @override
  String importFolderEmpty(String name) => 'Keine Markdown-Dateien in $name';
  @override
  String get importFolderSettingsTitle => 'Ordner importieren';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Seine Markdown-Dateien ($notes) werden kopiert und seine Webseiten '
      '($pages) in Notizen umgewandelt, in einen neuen Ordner der Bibliothek. '
      'Der ursprüngliche Ordner bleibt, wie er ist.';
  @override
  String get importFolderTooLarge =>
      'Dieser Ordner ist zu groß zum Importieren';
  @override
  String get importFolderFailed => 'Der Ordner konnte nicht importiert werden';
  @override
  String get importFolderReading => 'Ordner wird gelesen…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importiert nach $folder (ausgelassene Dateien: $count)';
  @override
  String get epubConvertCommand => 'EPUB in Markdown umwandeln…';
  @override
  String get epubConvertSettingsTitle => 'Ein EPUB in Markdown umwandeln';
  @override
  String get epubConvertReading => 'Buch wird gelesen…';
  @override
  String get convertPerChapter => 'Eine Notiz pro Kapitel';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notizen: $notes · Ordner: $folders';
  @override
  String get convertOneNote => 'Eine Notiz';
  @override
  String get convertOneNoteDetail => 'Das ganze Buch in einer Notiz';
  @override
  String get convertInto => 'Nach';
  @override
  String get convertTargetNote => 'Markdown-Notiz';
  @override
  String get convertStart => 'Umwandeln';
  @override
  String convertProgress(int done, int total) => 'Schreibe $done von $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Umgewandelt nach $made (Notizen: $notes, Bilder: $pictures)';
  @override
  String get epubConvertProtected =>
      'Dieses Buch ist geschützt (DRM): sein Text kann nicht umgewandelt '
      'werden';
  @override
  String epubConvertNotABook(String name) => '„$name“ ist kein lesbares EPUB';
  @override
  String get epubConvertTooLarge => 'Dieses Buch ist zu groß zum Umwandeln';
  @override
  String get addBookToLibrary => 'Zur Bibliothek hinzufügen';
  @override
  String addBookFailed(String name) =>
      '$name konnte nicht zur Bibliothek hinzugefügt werden';
  @override
  String get convertChapterName => 'Kapitel {n}';
  @override
  String get convertOpening => 'Titelei';
  @override
  String get convertContents => 'Inhalt';
  @override
  String get epubConvertPickTitle => 'EPUB zum Umwandeln wählen';
  @override
  String get htmlConvertCommand => 'HTML in Markdown umwandeln…';
  @override
  String get htmlConvertSettingsTitle => 'HTML-Datei in Markdown umwandeln';
  @override
  String get htmlConvertPickTitle => 'HTML-Datei zum Umwandeln wählen';
  @override
  String get htmlConvertReading => 'Seite wird gelesen…';
  @override
  String htmlConvertMany(int count) => 'HTML-Dateien: $count';
  @override
  String htmlConvertUnreadable(String name) =>
      '„$name“ konnte nicht gelesen werden';
  @override
  String get htmlConvertTooLarge => 'Diese Seite ist zu groß zum Umwandeln';
  @override
  String get htmlConvertCharset =>
      'Die Zeichenkodierung dieser Seite wird nicht unterstützt';
  @override
  String get htmlDropTitle => 'Was soll mit dem abgelegten HTML geschehen?';
  @override
  String get htmlDropConvertDetail =>
      'Aus der Seite eine Notiz machen, samt Bildern';
  @override
  String get htmlDropAttach => 'Anhängen';
  @override
  String get htmlDropAttachDetail =>
      'Die Datei unverändert bei der offenen Notiz aufbewahren';
  @override
  String get htmlDropBoth => 'Anhängen und umwandeln';
  @override
  String get htmlDropBothDetail =>
      'Die Datei bei der offenen Notiz aufbewahren '
      'und aus der Seite eine Notiz machen';
  @override
  String get htmlDropNeedsNote =>
      'Zum Anhängen muss eine Notiz in der Bibliothek geöffnet sein';
  @override
  String get openFileTitle => 'Datei öffnen';
  @override
  String get outsideFileNote =>
      'Außerhalb jeder Bibliothek: dort gespeichert, wo sie liegt, nicht '
      'indiziert, ohne Verlauf, Links werden nicht verfolgt';
  @override
  String get typewriterOn => 'Schreibmaschinenmodus einschalten';
  @override
  String get typewriterOff => 'Schreibmaschinenmodus ausschalten';
  @override
  String get typewriterTitle => 'Schreibmaschinenmodus';
  @override
  String get formatNoteTitle => 'Markdown aufräumen';
  @override
  String get formatNoteDone => 'Die Notiz wurde aufgeräumt.';
  @override
  String get exportTitle => 'Exportieren';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Außerhalb der App';
  @override
  String get exportDestinationOutsideDetail =>
      'Gespeichert, wo du willst, mit dem System-Dialog';
  @override
  String get exportDestinationLibrary => 'In die Bibliothek';
  @override
  String get exportDestinationLibraryDetail =>
      'In einen Ordner dieser Bibliothek geschrieben';
  @override
  String exportDestinationWhat(String format, String name) =>
      '„$name“ als $format exportieren';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportieren';
  @override
  String get pdfPaperTitle => 'PDF-Papier';
  @override
  String get pdfPaperSubtitle =>
      'Das Blatt, auf das ein PDF-Export gedruckt wird, für alle Bibliotheken';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportiert nach $place';
  @override
  String exportFailed(Object error) => 'Export fehlgeschlagen: $error';
  @override
  String get exportSelectionName => 'Auswahl';
  @override
  String get exportLibraryTitle => 'Bibliothek exportieren…';
  @override
  String get exportNoteTitle => 'Notiz exportieren…';
  @override
  String get exportNoteOpenOne => 'Eine Notiz öffnen, um sie zu exportieren';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Buch ohne Metadaten';
  @override
  String get exportEpubNoIndex =>
      'Dieser Ordner hat keine index.md in seinem Stammverzeichnis. '
      'Das Buch trägt den Ordnernamen und keinen Autor, kein Cover und '
      'keine Reihe.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md hat kein Frontmatter. Das Buch trägt den Ordnernamen '
      'und keinen Autor, kein Cover und keine Reihe.';
  @override
  String get exportAnyway => 'Trotzdem exportieren';
  @override
  String get exportPdfPicture =>
      'Das PDF ist ein Bild der Seiten; mit einem Browser wird der Text '
      'auswählbar.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Die PDF-Engine ist fehlgeschlagen ($reason): die Notiz wurde '
      'als Bild gezeichnet.';

  @override
  String get exportPdfNoEngineTitle => 'PDF als Bild';

  @override
  String get exportPdfNoEngine =>
      'Auf diesem Rechner wurde kein Browser gefunden. Die Notiz '
      'wird als Bild der Seiten gezeichnet: Der Text lässt sich '
      'weder markieren noch durchsuchen, und eine lange Notiz '
      'dauert länger.';
  @override
  String get lintFixAll => 'Alles korrigieren';
  @override
  String get lintTooLong =>
      'Diese Notiz ist zu lang, um hier geprüft zu werden.';
  @override
  String get formatNoteAlreadyTidy => 'Die Notiz war schon aufgeräumt.';
  @override
  String get lintRulesTitle => 'Markdown-Regeln';
  @override
  String get lintRulesSubtitle =>
      'Was das Aufräumen regelt: Leerzeilen in Listen, Aufgabenkästchen, '
      'Abstände nach dem Marker und Codeblöcke.';
  @override
  String get lintRulesReset => 'Auf Standard zurücksetzen';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Alle $all' : '$on von $all';
  @override
  String get lintRuleTightLists => 'Enge Listen';
  @override
  String get lintRuleTaskMarker => 'Aufgabenkästchen';
  @override
  String get lintRuleListSpacing => 'Listenabstände';
  @override
  String get lintRuleClosingFence => 'Schließender Zaun';
  @override
  String get lintRuleFenceLanguage => 'Zaunsprache';
  @override
  String get lintRuleJoinWrappedItems =>
      'Umbrochene Listeneinträge zusammenführen';
  @override
  String get lintRuleJoinParagraphLines => 'Umbrochene Absätze zusammenführen';
  @override
  String get lintRuleSplitParagraphLines => 'Zeilen in Absätze aufteilen';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Erzwungene Zeilenumbrüche in Absätze umwandeln';
  @override
  String get tidyOnCloseTitle => 'Markdown beim Schließen aufräumen';
  @override
  String get tidyOnCloseSubtitle =>
      'Wenn Sie eine bearbeitete Notiz schließen, wird ihr Markdown '
      'aufgeräumt wie mit dem Befehl „Markdown aufräumen“. Notizen über '
      '4 MB bleiben, wie sie sind.';
  @override
  String get typewriterSubtitle =>
      'Die Zeile, in der Sie schreiben, bleibt in der Mitte des Editors';
  @override
  String get zenMode => 'Zen-Modus';
  @override
  String get zoomIn => 'Vergrößern';
  @override
  String get zoomOut => 'Verkleinern';
  @override
  String get zoomReset => 'Zoom zurücksetzen';
  @override
  String get zenModeEnter => 'Zen-Modus starten';
  @override
  String get zenModeLeave => 'Zen-Modus verlassen';
  @override
  String get keySpace => 'Leertaste';
  @override
  String get keyEnter => 'Eingabe';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Rücktaste';
  @override
  String get keyDelete => 'Entf';
  @override
  String get keyArrowUp => 'Nach oben';
  @override
  String get keyArrowDown => 'Nach unten';
  @override
  String get keyArrowLeft => 'Nach links';
  @override
  String get keyArrowRight => 'Nach rechts';
  @override
  String get keyHome => 'Pos1';
  @override
  String get keyEnd => 'Ende';
  @override
  String get keyPageUp => 'Bild auf';
  @override
  String get keyPageDown => 'Bild ab';
  @override
  String get keyInsert => 'Einfg';
  @override
  String get shortcutNone => 'Kein Kürzel';
  @override
  String get shortcutRestoreDefaults => 'Standard wiederherstellen';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Alle Kürzel so zurücksetzen, wie Niman sie ausliefert?';
  @override
  String get shortcutRevert => 'Zurück zum Standard';
  @override
  String get shortcutClear => 'Kürzel entfernen';
  @override
  String get shortcutCapturePrompt =>
      'Drücken Sie die Tasten. Auch Esc und Tab werden aufgenommen: '
      'Abbrechen führt hinaus.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Fügen Sie Strg, Alt oder Meta hinzu: eine Taste allein ist zum '
      'Schreiben da.';
  @override
  String get shortcutMove => 'Verschieben';
  @override
  String get shortcutUseAnyway => 'Trotzdem verwenden';
  @override
  String get shortcutUndo => 'Rückgängig';
  @override
  String get shortcutRedo => 'Wiederholen';
  @override
  String shortcutCaptureTitle(String command) => 'Tasten für $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys gehört schon zu $other. Hierher verschieben? $other hat dann '
      'kein Kürzel.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys ist in Textfeldern und im Editor auch $what. Dort übernimmt Ihr '
      'Befehl sie.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys ist in Textfeldern und im Editor auch $what. Dort übernimmt diese '
      'Cursor-Taste sie.';
  @override
  String get openFileMissing =>
      'Die Datei dieser Notiz liegt nicht auf dem Datenträger';
  @override
  String get openFileFailed =>
      'Diese Notiz konnte außerhalb von Niman nicht geöffnet werden';
  @override
  String get attachmentUnreadable =>
      'Diese Datei konnte nicht angezeigt werden.';
  @override
  String get attachmentMissing =>
      'Diese Datei liegt nicht auf dem Datenträger.';
  @override
  String get attachmentOpenFailed =>
      'Diese Datei konnte außerhalb von Niman nicht geöffnet werden.';
  @override
  String get pictureEditAction => 'Drehen und zuschneiden';
  @override
  String get pictureRotateLeft => 'Nach links drehen';
  @override
  String get pictureRotateRight => 'Nach rechts drehen';
  @override
  String get pictureSaveCopy => 'Als Kopie speichern';
  @override
  String get pictureReplace => 'Original ersetzen';
  @override
  String pictureSaved(String name) => 'Gespeichert als $name';
  @override
  String get pictureReplaced => 'Ersetzt. Das alte Bild liegt im Papierkorb.';
  @override
  String get pictureEditFailed => 'Das Bild konnte nicht gespeichert werden.';
  @override
  String get copyPlaceLink => 'Link zu dieser Stelle kopieren';
  @override
  String get placeLinkCopied => 'Link kopiert';
  @override
  String pdfPageLabel(String name, int page) => '$name, S. $page';
  @override
  String get annotationsFolderTitle => 'Ordner für Anmerkungen';
  @override
  String get annotationsFolderSubtitle =>
      'Notizen, die ein PDF oder Buch annotieren';
  @override
  String get captureFolderTitle => 'Ordner für Web-Erfassungen';
  @override
  String get captureFolderSubtitle =>
      'Webseiten und Zitate, als neue Notizen erfasst';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Exportordner';
  @override
  String get exportOpensInSubtitle =>
      'Wo sich der Speicherdialog eines Exports öffnet';
  @override
  String get exportOpensInSystem => 'Wo das System ihn öffnet';
  @override
  String get exportOpensInLibrary => 'Der Ordner dieser Bibliothek';
  @override
  String get annotationNoteSuffix => 'Anmerkung';
  @override
  String get annotateAction => 'Anmerken';
  @override
  String get annotationCommentHint => 'Dein Kommentar';
  @override
  String get annotationSaved => 'Anmerkung gespeichert';
  @override
  String get annotationOpenNote => 'Notiz öffnen';
  @override
  String get annotationFailed =>
      'Die Anmerkung konnte nicht gespeichert werden';

  @override
  String get bookmarks => 'Lesezeichen';

  @override
  String get bookmark => 'Lesezeichen';

  @override
  String get bookmarkAdd => 'Hier ein Lesezeichen setzen';

  @override
  String get bookmarkRemove => 'Lesezeichen entfernen';

  @override
  String get bookmarkRemoved => 'Lesezeichen entfernt';

  @override
  String get bookmarkFailed =>
      'Das Lesezeichen konnte nicht gespeichert werden';

  @override
  String get bookmarkNeedsLibrary =>
      'Zur Bibliothek hinzufügen, um Lesezeichen zu speichern.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Inkognito lesen';

  @override
  String get incognitoStop => 'Inkognito ausschalten';

  @override
  String get incognitoOn =>
      'Inkognito: Die Leseposition wird nicht gespeichert';

  @override
  String get incognitoTurnOff => 'Ausschalten';

  @override
  String get incognitoAsk =>
      'Zurück zur gespeicherten Stelle oder von hier aus weiterlesen? Beim '
      'Weiterlesen wird diese Stelle gespeichert.';

  @override
  String get incognitoGoBack => 'Zurück zur gespeicherten Stelle';

  @override
  String get incognitoGoOn => 'Von hier weiterlesen';

  @override
  String get bookmarksFilter => 'Lesezeichen filtern';

  @override
  String get bookmarksEmpty =>
      'Noch keine Lesezeichen. Die Lesezeichen-Taste merkt sich die Stelle, '
      'die du gerade liest.';

  @override
  String get bookmarkRename => 'Lesezeichen umbenennen';

  @override
  String get movedToTrash => 'In den Papierkorb verschoben';
  @override
  String get movedMessage => 'Verschoben';
  @override
  String treeMarkedCount(int count) => 'Ausgewählt: $count';
  @override
  String get holidaysTitle => 'Feste';
  @override
  String get holidaysShownTitle => 'Festliche Dekoration';
  @override
  String get holidaysShownSubtitle =>
      'Eine Zeichnung auf der Startansicht an Festtagen, nie in den Notizen';
  @override
  String get holidaysMotionTitle => 'Animation';
  @override
  String get holidaysMotionSubtitle => 'Einmal am Tag, unter drei Sekunden';
  @override
  String get holidaysDaysTitle => 'Tage';
  @override
  String get holidaysDaysSubtitle =>
      'Anfangs die deiner Sprache, einzeln wählbar';
  @override
  String holidaysDaysValue(int on, int all) => '$on von $all';
  @override
  String get holidaysForEveryone => 'Für alle';
  @override
  String get holidaysForLanguage => 'Für deine Sprache';
  @override
  String get holidaysOthers => 'Weitere';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Silvester und Neujahr',
    Holiday.valentine => 'Valentinstag',
    Holiday.easter => 'Ostern',
    Holiday.bookDay => 'Welttag des Buches',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Weihnachten',
    Holiday.epiphany => 'Dreikönigstag',
    Holiday.lunarNewYear => 'Mondneujahr',
    Holiday.carnival => 'Karneval',
    Holiday.firstMarch => 'Erster März (Mărțișor)',
    Holiday.midsummer => 'Mittsommer',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Nikolaus',
  };
  @override
  String get treeBoxesTitle => 'Kontrollkästchen immer sichtbar';
  @override
  String get treeBoxesSubtitle =>
      'Ein Kontrollkästchen am Ende jeder Zeile der Dateiliste markiert sie '
      'per Klick; eine Notiz zu öffnen lässt die Markierungen stehen. Nur am '
      'Computer.';
  @override
  String get selectRowAction => 'Auswählen';
  @override
  String get selectAllInFolderAction => 'Alle Dateien im Ordner auswählen';
  @override
  String get deselectInFolderAction => 'Dateien im Ordner abwählen';
  @override
  String get selectionCloseTooltip => 'Alle abwählen';
  @override
  String get deletedMessage => 'Gelöscht';
  @override
  String deleteForeverConfirm(String name) => '$name wird endgültig gelöscht';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Auch die zugehörige Notiz löschen'
      : 'Auch die $count zugehörigen Notizen löschen';

  @override
  String get deleteFileOnly => 'Nur die Datei löschen';
  @override
  String get chooseDestination => 'Ziel wählen';
  @override
  String get libraryRoot => 'Bibliotheks-Wurzel';
  @override
  String moveTitle(String name) => '$name verschieben';
  @override
  String headingLevelLabel(int level) => 'Überschrift Stufe $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Noch keine Schnellnotiz. Wähle eine vorhandene Notiz oder erstelle '
      'eine neue — die Schnellnotiz öffnet sich hier.';
  @override
  String get quickNoteChooseAction => 'Notiz wählen…';
  @override
  String get quickNoteCreateAction => 'Neue Notiz erstellen…';
  @override
  String get quickNoteNewTitle => 'Neue Schnellnotiz';
  @override
  String get quickNotePickerTitle => 'Schnellnotiz wählen';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Neuer Ordner';
  @override
  String get folderPickerEmpty => 'Noch keine Ordner';
  @override
  String get folderPickerFilter => 'Ordner filtern';
  @override
  String get listFolderTitle => 'Listen-Ordner';
  @override
  String get attachmentsFolderTitle => 'Anhänge-Ordner';

  // Trash (M1).
  @override
  String get trashEmpty => 'Der Papierkorb ist leer';
  @override
  String get trashFilterHint => 'Nach Name filtern';
  @override
  String get trashNoMatches => 'Keine Treffer';
  @override
  String get trashEmptyAction => 'Papierkorb leeren';
  @override
  String get trashEmptyConfirm =>
      'Das löscht alles im Papierkorb-Ordner endgültig, auch Einträge, '
      'die Niman dort nicht hingelegt hat.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name wird endgültig gelöscht (ohne Wiederherstellung)';
  @override
  String get trashDeletePermanently => 'Endgültig löschen';
  @override
  String get trashActionFailed =>
      'Notiz konnte nicht wiederhergestellt oder gelöscht werden';
  @override
  String get trashEmptyFailed => 'Papierkorb konnte nicht geleert werden';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Öffne einen Ordner mit Markdown-Notizen als Bibliothek';
  @override
  String get openLibraryExisting => 'Bestehende öffnen';
  @override
  String get openLibraryCreate => 'Neue erstellen';
  @override
  String get openLibraryCreateTitle => 'Neue Bibliothek erstellen';
  @override
  String get openLibraryFolderName => 'Ordnername';
  @override
  String get openLibraryChooseFolder => 'Bibliotheks-Ordner wählen';
  @override
  String get openLibraryNoneInDocuments =>
      'Hier gibt es noch keine Bibliothek: lege eine an.';
  @override
  String get openLibraryChooseParent =>
      'Ordner wählen, in dem die Bibliothek erstellt wird';
  @override
  String get openLibraryUnsupported =>
      'Dieser Ordner wird nicht unterstützt. Wähle einen Ordner im '
      'Speicher des Geräts.';
  @override
  String get indexingTitle => 'Indizierung…';
  @override
  String get indexingPartial =>
      'Die Indizierung läuft noch: Ergebnisse können unvollständig sein.';
  @override
  String indexingCount(int done, int total) => '$done von $total Notizen';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Deine Bibliotheken';
  @override
  String get libraryUnreachable => 'Nicht erreichbar';
  @override
  String get libraryOpenedToday => 'Heute geöffnet';
  @override
  String get libraryOpenedYesterday => 'Gestern geöffnet';
  @override
  String libraryOpenedDaysAgo(int days) => 'Vor $days Tagen geöffnet';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Geöffnet am $d.$m.${when.year}';
  }

  @override
  String get libraryOpenNow => 'Jetzt öffnen';
  @override
  String get switchLibraryTitle => 'Bibliothek wechseln';
  @override
  String get libraryForget => 'Vergessen';
  @override
  String libraryForgetTitle(String name) => '„$name“ vergessen?';
  @override
  String get libraryForgetExplained =>
      'Sie verschwindet aus dieser Liste. Der Ordner, die Notizen und '
      'die Bibliothekseinstellungen bleiben, wo sie sind, und das '
      'erneute Öffnen bringt sie zurück.';

  @override
  String get libraryForgetOpenExplained =>
      'Diese Bibliothek ist gerade geöffnet: Sie wird zuerst geschlossen '
      'und verschwindet dann aus der Liste. Der Ordner, die Notizen und die '
      'Bibliothekseinstellungen darin bleiben unangetastet, und ein '
      'erneutes Öffnen bringt sie zurück.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Dateizugriff erteilen';
  @override
  String get storageAccessNeeded =>
      'Ohne „Zugriff auf alle Dateien“ kann Niman deine Notizen nicht '
      'lesen. Erteile ihn, um eine Bibliothek zu öffnen.';
  @override
  String get storageAccessExplained =>
      'Niman liest deine Notizen als gewöhnliche Dateien, daher muss '
      'Android ihm den Zugriff auf alle Dateien erlauben. Es wird '
      'nichts hochgeladen, und nur der gewählte Bibliotheks-Ordner '
      'wird gelesen.';
  @override
  String folderAccessDenied(Object error) =>
      'Das System hat keinen Zugriff auf den Ordner gegeben: $error';
  @override
  String folderPickFailed(Object error) =>
      'Ordner konnte nicht gewählt werden: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliothekspfad';
  @override
  String get reindexTitle => 'Jetzt neu indizieren';
  @override
  String get reindexDone => 'Neu-Indizierung abgeschlossen';
  @override
  String get reindexFailed => 'Bibliothek konnte nicht neu eingelesen werden';
  @override
  String get closeLibraryTitle => 'Bibliothek schließen';
  @override
  String get exportLogTitle => 'Debug-Protokoll exportieren';
  @override
  String get exportLogSubtitle =>
      'Speichert die aufgezeichneten Ereignisse in eine Datei deiner '
      'Wahl';
  @override
  String get exportLogEmpty => 'Der Debug-Protokoll-Puffer ist leer';
  @override
  String get quickNoteUnset => 'Noch nicht festgelegt';
  @override
  String exportLogDone(Object target) =>
      'Debug-Protokoll nach $target exportiert';
  @override
  String exportLogFailed(Object error) => 'Export fehlgeschlagen: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Kein Treffer des ganzen Worts „$term“ gefunden';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '$occurrences Vorkommen von „$term“ in $notes Notiz(en) ersetzt';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped offene Notiz(en) übersprungen)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Kein exakter Treffer des ganzen Worts „$term“ '
      '${only == null ? 'gefunden' : 'gefunden in $only'}';
  @override
  String get replaceScopeWholeLibrary => 'gesamte Bibliothek';
  @override
  String replaceScopeNote(String note) => 'in $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'in 1 Notiz' : 'in $count Notizen';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 Notiz konnte nicht geschrieben werden)'
      : ' ($count Notizen konnten nicht geschrieben werden)';

  // About (issue #80).
  @override
  String get versionTitle => 'Version';
  @override
  String get changelogTitle => 'Änderungsprotokoll';
  @override
  String get changelogEmpty => 'Keine Einträge im Änderungsprotokoll';
  @override
  String get changelogProjectsNotice =>
      'Projekte werden derzeit intensiv weiterentwickelt: Ihre Funktionsweise '
      'kann sich in künftigen Updates noch ändern.';

  @override
  String changelogWhatsNew(String version) => 'Neu in Version $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Verlauf';
  @override
  String get noteMenuTooltip => 'Notizaktionen';
  @override
  String get historyCurrentVersion => 'Aktuelle Version';
  @override
  String get historyCurrentSubtitle => 'Die Notiz in ihrem jetzigen Stand';
  @override
  String get historyToday => 'Heute';
  @override
  String get historyYesterday => 'Gestern';
  @override
  String get historyReasonSession => 'vor dem Bearbeiten';
  @override
  String get historyReasonInterval => 'beim Bearbeiten';
  @override
  String get historyReasonRestore => 'vor dem Wiederherstellen';
  @override
  String get historyReasonSync => 'vor dem Synchronisieren';
  @override
  String get historyReasonReplace => 'vor dem Ersetzen';
  @override
  String get historyReasonExternal => 'außerhalb von Niman geändert';
  @override
  String get historyReasonUnknown => 'wiedergefunden';
  @override
  String get historySyncBase => 'Sync-Basis';
  @override
  String get historyEmpty =>
      'Noch keine Versionen. Niman legt eine an, wenn du mit dem Bearbeiten '
      'der Notiz beginnst, und danach höchstens alle paar Minuten eine, '
      'während du schreibst.';
  @override
  String historyKept(int kept, int limit) => '$kept von $limit Versionen';
  @override
  String get historyBaseKept =>
      'Die Sync-Basis bleibt auch über das Limit hinaus erhalten.';
  @override
  String get historyOff =>
      'Der Verlauf ist für diese Bibliothek ausgeschaltet '
      '(Einstellungen, Papierkorb und Verlauf).';
  @override
  String get historyKeepAction => 'Diese Version behalten…';
  @override
  String get historyKeepTitle => 'Diese Version behalten als';
  @override
  String historyKeptDone(String name) => 'Als "$name" behalten';
  @override
  String get historyReasonKept => 'von Hand behalten';
  @override
  String get historyKeptRelease => 'Nicht mehr behalten';
  @override
  String get historyCompareTooltip => 'Zwei Versionen vergleichen';
  @override
  String get historyCompareAction => 'Vergleichen';
  @override
  String get historyComparePick => 'Zwei Versionen zum Vergleichen wählen';
  @override
  String get historyCompareVersionsSubtitle =>
      'Was sich von der älteren zur neueren Version geändert hat';
  @override
  String get historyLoadFailed => 'Verlauf konnte nicht gelesen werden';
  @override
  String get historyCompareSubtitle => 'Verglichen mit der aktuellen Version';
  @override
  String get historyTabChanges => 'Änderungen';
  @override
  String get historyTabVersion => 'Version';
  @override
  String get historyNoChanges => 'Gleicher Text wie die aktuelle Version.';
  @override
  String get historyRestoreAction => 'Diese Version wiederherstellen';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Version von $when wiederherstellen?';
  @override
  String get historyRestoreConfirmBody =>
      'Der aktuelle Text wird vorher im Verlauf gesichert, du kannst also '
      'jederzeit zurück.';
  @override
  String get historyRestoreConfirm => 'Wiederherstellen';
  @override
  String historyRestored(String when) => 'Version von $when wiederhergestellt';
  @override
  String get historyRestoreFailed =>
      'Version konnte nicht wiederhergestellt werden';
  @override
  String get actionUndo => 'Rückgängig';
  @override
  String diffLineRange(int start, int end) => 'Zeilen $start–$end';
  @override
  String diffLineSingle(int line) => 'Zeile $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 unveränderte Zeile' : '$count unveränderte Zeilen';
  @override
  String get historyTakeHunk => 'Hier wiederherstellen';
  @override
  String historyRestoreSelectedAction(int count) => count == 1
      ? '1 Änderung wiederherstellen'
      : '$count Änderungen wiederherstellen';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Die gewählten Änderungen kehren zum Text dieser Version zurück. Die '
      'Notiz in ihrem jetzigen Stand wird zuvor als Version behalten, du '
      'kannst das also rückgängig machen.';
  @override
  String get historyNoteChangedReloaded =>
      'Die Notiz hat sich geändert, während du hier warst — der Vergleich '
      'wurde aktualisiert.';
  @override
  String get historyVersionsTitle => 'Aufbewahrte Versionen';
  @override
  String get historyVersionsSubtitle => 'Für jede Notiz';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Keine' : '$count';
  @override
  String get historyIntervalTitle => 'Neue Version höchstens alle';
  @override
  String get historyIntervalSubtitle =>
      'Beim Schreiben; zu Beginn einer Bearbeitung entsteht immer eine';
  @override
  String get historyIntervalOff => 'Es werden keine Versionen aufbewahrt';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkription';
  @override
  String get transcriptionModelTitle => 'Modell';
  @override
  String get transcriptionModelNone => 'Keins';
  @override
  String get transcriptionLanguageTitle => 'Sprache';
  @override
  String get transcriptionLanguageSubtitle =>
      'Die Sprache in deinen Aufnahmen. Sie anzugeben ist genauer, als sie '
      'erkennen zu lassen.';
  @override
  String transcriptionLanguageApp(String language) => 'Wie die App ($language)';
  @override
  String get transcriptionLanguageDetect => 'Automatisch erkennen';
  @override
  String get transcriptionModelsTitle => 'Transkriptionsmodelle';
  @override
  String transcriptionModelsUsed(String size) => '$size belegt';
  @override
  String get transcriptionModelsInstalled => 'Heruntergeladen';
  @override
  String get transcriptionModelsDownloading => 'Wird heruntergeladen';
  @override
  String get transcriptionModelsAvailable => 'Verfügbar';
  @override
  String get transcriptionModelsFooter =>
      'Modelle bleiben im Speicher der App auf diesem Gerät. Sie werden weder '
      'in die Bibliothek kopiert noch synchronisiert.';
  @override
  String get transcriptionModelDefault => 'Standard';
  @override
  String get transcriptionModelSlow => 'Langsam';
  @override
  String get transcriptionModelHintTiny => 'Am schnellsten, am ungenauesten';
  @override
  String get transcriptionModelHintBase =>
      'Gute Balance aus Tempo und Genauigkeit';
  @override
  String get transcriptionModelHintSmall => 'Genauer, etwa 3× langsamer';
  @override
  String get transcriptionModelHintMedium =>
      'Sehr genau, langsam auf dem Handy';
  @override
  String get transcriptionModelHintLarge =>
      'Am genauesten, braucht viel Arbeitsspeicher';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Modell $model löschen?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Das gibt $size frei. Du kannst das Modell später erneut herunterladen.';
  @override
  String get downloadFailed =>
      'Download fehlgeschlagen. Prüfe die Verbindung und versuche es erneut.';
  @override
  String get actionRetry => 'Erneut versuchen';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Verbindung unterbrochen, neuer Versuch…';
  @override
  String downloadPaused(String progress) => 'Pausiert bei $progress';
  @override
  String get actionResume => 'Fortsetzen';
  @override
  String get audioTranscribe => 'Transkribieren';
  @override
  String get audioTrim => 'Kürzen';
  @override
  String get audioTrimWavOnly => 'Nur WAV-Clips lassen sich kürzen';
  @override
  String get audioTrimFailed => 'Der Clip konnte nicht gekürzt werden.';
  @override
  String get audioTrimReplaced => 'Ersetzt. Der alte Clip liegt im Papierkorb.';
  @override
  String get audioTranscriptNote => 'Transkript als Notiz speichern';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name gibt es schon. Ersetzen?';
  @override
  String get audioTranscriptNoteFailed =>
      'Die Notiz konnte nicht gespeichert werden.';
  @override
  String get audioTranscribeUnsupported => 'Auf diesem Gerät nur WAV-Aufnahmen';
  @override
  String get transcriptionQueued => 'In der Warteschlange';
  @override
  String get transcriptionPreparing => 'Audio wird vorbereitet…';
  @override
  String transcriptionRunning(int percent) => 'Transkription… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      '$model wird geladen · $percent %';
  @override
  String get transcriptionSaved => 'Transkription zur Beschreibung hinzugefügt';
  @override
  String get transcriptionNoSpeech =>
      'In dieser Aufnahme wurde keine Sprache erkannt';
  @override
  String get transcriptionFailed => 'Transkription fehlgeschlagen';
  @override
  String get transcriptionPickModelTitle => 'Modell auswählen';
  @override
  String get transcriptionPickModelBody =>
      'Die Transkription läuft auf diesem Gerät, die Aufnahme wird nie '
      'hochgeladen. Das Modell wird nur einmal heruntergeladen.';
  @override
  String get transcriptionPickModelAction => 'Herunterladen und transkribieren';
  @override
  String get transcriptionModelRecommended => 'Empfohlen';
  @override
  String get transcriptionExistingTitle =>
      'Diese Aufnahme hat schon eine Beschreibung';
  @override
  String get transcriptionExistingBody =>
      'Durch die Transkription ersetzen oder die Transkription darunter '
      'anfügen?';
  @override
  String get transcriptionAppend => 'Darunter anfügen';
  @override
  String get transcriptionReplace => 'Ersetzen';
  @override
  String get settingsSectionSync => 'Synchronisierung';
  @override
  String get syncNotConfigured => 'Für diese Bibliothek nicht eingerichtet';
  @override
  String get syncNeverSynced => 'Noch nie synchronisiert';
  @override
  String syncLastSynced(String when) => 'Synchronisiert $when';
  @override
  String get syncRunning => 'Wird synchronisiert…';
  @override
  String syncScreenSubtitle(String library) => 'Bibliothek $library';
  @override
  String get syncUrlLabel => 'Ordneradresse';
  @override
  String get syncUrlRequired => 'Serveradresse eingeben';
  @override
  String get syncUrlHint =>
      'Der Ordner muss existieren. Kopiere die Adresse so, wie '
      'der Server sie anzeigt.';
  @override
  String get syncBackendWebdav => 'WebDAV-Server';
  @override
  String get syncBackendFolder => 'Lokaler Ordner';
  @override
  String get syncFolderLabel => 'Ordner';
  @override
  String get syncFolderChoose => 'Ordner wählen …';
  @override
  String get syncFolderHint =>
      'Ein Ordner auf diesem Gerät, den ein anderes Programm synchron hält — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Die Bibliothek wird damit '
      'wie mit einem Server abgeglichen.';
  @override
  String get syncFolderRequired => 'Wähle zuerst einen Ordner';
  @override
  String get syncHttpWarning =>
      'Unverschlüsselte Verbindung: in Ordnung über VPN oder im '
      'lokalen Netzwerk.';
  @override
  String get syncUserLabel => 'Benutzer';
  @override
  String get syncUserHint =>
      'Leer lassen, wenn der Server keine Zugangsdaten verlangt.';
  @override
  String get syncPasswordLabel => 'Passwort';
  @override
  String get syncPasswordHint =>
      'Liegt im Schlüsselbund dieses Geräts, nie in den Dateien '
      'der Bibliothek.';
  @override
  String get syncPasswordKeepHint =>
      'Leer lassen, um das gespeicherte Passwort zu behalten.';
  @override
  String get syncShowPassword => 'Passwort anzeigen';
  @override
  String get syncHidePassword => 'Passwort verbergen';
  @override
  String get syncTestAction => 'Verbindung testen';
  @override
  String get syncTesting => 'Wird getestet…';
  @override
  String get syncRetargetWarning =>
      'Mit einer neuen Adresse oder einem neuen Benutzer beginnt '
      'die nächste Synchronisierung wieder als erste.';
  @override
  String get syncTestOk => 'Verbindung funktioniert';
  @override
  String get syncModeFull => 'Voller Modus';
  @override
  String get syncModeCompatible => 'Kompatibler Modus';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lesen, Schreiben und Löschen';
  @override
  String get syncCapEtags => 'Datei-Fingerabdrücke (ETags)';
  @override
  String get syncCapNoEtags => 'Keine Datei-Fingerabdrücke (ETags)';
  @override
  String get syncCapNoEtagsDetail =>
      'Vergleicht Größe und Datum; lädt im Zweifel neu herunter';
  @override
  String get syncCapGuarded => 'Geschützte Schreibvorgänge';
  @override
  String get syncCapUnguarded => 'Ungeschützte Schreibvorgänge';
  @override
  String get syncCapUnguardedDetail =>
      'Prüft die Datei auf dem Server direkt vor dem Schreiben';
  @override
  String get syncCapMove => 'Umbenennen ohne erneutes Hochladen';
  @override
  String get syncCapNoMove => 'Kein Umbenennen auf dem Server';
  @override
  String get syncCapNoMoveDetail =>
      'Eine Umbenennung wird zu Löschen und neuem Hochladen';
  @override
  String get syncCompatibleNote =>
      'Im kompatiblen Modus funktioniert die Synchronisierung '
      'genauso, nur mit ein paar Anfragen mehr.';
  @override
  String get syncTestInvalidUrl => 'Keine gültige Adresse';
  @override
  String get syncTestInvalidUrlHint =>
      'Gib eine Adresse mit http:// oder https:// ein, ohne '
      'Benutzer oder Passwort darin.';
  @override
  String get syncTestOffline => 'Server nicht erreichbar';
  @override
  String get syncTestOfflineHint =>
      'Ist das VPN an? Eine Adresse 10.x oder 192.168.x '
      'funktioniert nur aus demselben Netzwerk.';
  @override
  String get syncTestAuth => 'Benutzer oder Passwort abgelehnt';
  @override
  String get syncTestAuthHint => 'Prüfe beides und teste erneut.';
  @override
  String get syncTestNotFound => 'Der Ordner existiert nicht';
  @override
  String get syncTestNotFoundHint =>
      'Lege ihn auf dem Server an oder korrigiere die Adresse.';
  @override
  String get syncTestUnsupported => 'Kein WebDAV-Ordner';
  @override
  String get syncTestUnsupportedHint =>
      'Der Server antwortet, aber nicht als WebDAV.';
  @override
  String get syncTestFailed => 'Der Test hat nicht funktioniert';
  @override
  String get syncSaveFailed =>
      'Die Einstellungen wurden nicht gespeichert: Das Passwort konnte hier '
      'nicht abgelegt werden.';
  @override
  String get syncTestCertificate => 'Dem Zertifikat wird nicht vertraut';
  @override
  String get syncTestCertificateHint =>
      'Das Zertifikat lässt sich nicht überprüfen. Vertraue ihm nur, wenn sein '
      'Fingerabdruck dem entspricht, den der Server zeigt.';
  @override
  String get syncCertTrustTitle => 'Diesem Zertifikat vertrauen?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Das Zertifikat für $host lässt sich nicht '
      'überprüfen.\n\nSHA-256-Fingerabdruck:\n$fingerprint\n\nVertraue '
      'ihm nur, wenn es das Zertifikat ist, das du erwartest. Niman '
      'akzeptiert nur dieses eine Zertifikat für dieses Ziel und kein '
      'anderes.';
  @override
  String get syncCertTrustAction => 'Diesem Zertifikat vertrauen';
  @override
  String get syncCertTrustedTitle => 'Vertrauenswürdiges Zertifikat';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Dieses Zertifikat vergessen?';
  @override
  String get syncCertForgetBody =>
      'Dieses Ziel wird erneut gegen den Zertifikatsspeicher des Geräts '
      'geprüft, und ein selbstsigniertes Zertifikat muss noch einmal bestätigt '
      'werden. Sonst ändert sich nichts.';
  @override
  String get syncCertForgetAction => 'Vergessen';
  @override
  String get syncNowAction => 'Jetzt synchronisieren';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adresse, Benutzer und Passwort';
  @override
  String get syncRetestTitle => 'Server erneut testen';
  @override
  String syncProbedAgo(String when) => 'Letzter Test: $when';
  @override
  String get syncDisconnectTitle => 'Diese Bibliothek trennen';
  @override
  String get syncDisconnectSubtitle =>
      'Die Dateien bleiben hier und auf dem Server';
  @override
  String get syncDisconnectConfirmTitle => 'Synchronisierung trennen?';
  @override
  String get syncDisconnectConfirmBody =>
      'Diese Bibliothek wird auf diesem Gerät nicht mehr '
      'synchronisiert. Es wird keine Datei gelöscht, weder hier '
      'noch auf dem Server. Wenn du sie wieder verbindest, '
      'beginnt die erste Synchronisierung von vorn.';
  @override
  String get syncDisconnectConfirm => 'Trennen';
  @override
  String get syncFirstTitle => 'Erste Synchronisierung';
  @override
  String get syncFirstIntro =>
      'Ich habe die Bibliothek mit dem Ordner auf dem Server '
      'verglichen:';
  @override
  String get syncFirstUpload => 'Hochzuladen';
  @override
  String get syncFirstDownload => 'Herunterzuladen';
  @override
  String get syncFirstBoth => 'Auf beiden Seiten';
  @override
  String get syncFirstBothHint =>
      'Gleich: keine Übertragung. Verschieden: zu klären';
  @override
  String get syncFirstNoDelete =>
      'Die erste Synchronisierung löscht nichts, weder hier noch '
      'auf dem Server.';
  @override
  String get syncStartAction => 'Starten';
  @override
  String syncMassTrashTitle(int count) =>
      '$count Dateien in den Papierkorb verschieben?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count der $total synchronisierten Dateien fehlen auf dem '
      'Server. Meist steckt eine falsche Adresse, eine nicht '
      'eingebundene NAS-Festplatte oder ein versehentlich '
      'geleerter Ordner dahinter.';
  @override
  String get syncMassTrashHint =>
      'Wenn du sie wirklich auf einem anderen Gerät gelöscht '
      'hast, bestätige: Hier landen sie im Papierkorb.';
  @override
  String get syncMassTrashConfirm => 'In den Papierkorb';
  @override
  String syncMassDeleteTitle(int count) => '$count Dateien vom Server löschen?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count der $total synchronisierten Dateien fehlen hier. '
      'Wenn du sie nicht gelöscht hast, brich ab und prüfe den '
      'Bibliotheks-Ordner.';
  @override
  String get syncMassDeleteConfirm => 'Vom Server löschen';
  @override
  String get syncStageConnecting => 'Verbindung zum Server…';
  @override
  String get syncStageComparing => 'Vergleich mit dem Server…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synchronisierung · $done von $total';
  @override
  String get syncStatusWarnings => 'Mit Warnungen synchronisiert';
  @override
  String syncConflictsHeader(int count) =>
      'Hier und auf dem Server geändert · $count';
  @override
  String get syncConflictHint => 'Keine der beiden Versionen wurde angetastet';
  @override
  String get syncResolveAction => 'Lösen';
  @override
  String syncFailuresHeader(int count) => 'Nicht synchronisiert · $count';
  @override
  String get syncFailuresHint =>
      'Neuer Versuch bei der nächsten Synchronisierung';
  @override
  String get syncAbortAuth => 'Passwort vom Server abgelehnt';
  @override
  String get syncAbortMissingPassword => 'Kein Passwort gespeichert';
  @override
  String get syncAbortOffline => 'Server nicht erreichbar';
  @override
  String get syncAbortRemoteMissing => 'Der Ordner auf dem Server ist weg';
  @override
  String get syncAbortUnsupported =>
      'Der Server arbeitet nicht mehr als WebDAV';
  @override
  String get syncAbortFailed => 'Synchronisierung hat nicht funktioniert';
  @override
  String get syncAbortNotConfirmed => 'Synchronisierung abgebrochen';
  @override
  String get syncAbortNothingTouched =>
      'Keine Datei wurde angetastet. Deine Änderungen bleiben '
      'hier bis zur nächsten erfolgreichen Synchronisierung.';
  @override
  String syncLastSuccess(String when) =>
      'Letzte erfolgreiche Synchronisierung: $when';
  @override
  String get syncNoSuccessYet => 'Noch keine erfolgreiche Synchronisierung';
  @override
  String get syncUpdatePasswordAction => 'Passwort aktualisieren';
  @override
  String get syncRetryAction => 'Erneut versuchen';
  @override
  String get syncOpenSettingsAction => 'Einstellungen';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synchronisiert · 1 anderswo gelöschte Datei liegt im '
            'Papierkorb'
      : 'Synchronisiert · $count anderswo gelöschte Dateien liegen '
            'im Papierkorb';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synchronisiert · 1 Konflikt zu lösen'
      : 'Synchronisiert · $count Konflikte zu lösen';
  @override
  String get syncShowAction => 'Anzeigen';
  @override
  String get syncConflictTitle => 'Konflikt lösen';
  @override
  String get syncConflictBinary =>
      'Keine Textdatei: Wähle, welche Kopie du behältst.';
  @override
  String get syncConflictKeepNote =>
      'Die Kopie, die du nicht behältst, bleibt im Verlauf der '
      'Notiz.';
  @override
  String get syncKeepLocal => 'Version dieses Geräts behalten';
  @override
  String get syncKeepRemote => 'Version des Servers behalten';
  @override
  String get syncConflictLoadFailed =>
      'Die beiden Versionen konnten nicht gelesen werden';
  @override
  String get syncResolveFailed => 'Konflikt konnte nicht gelöst werden';
  @override
  String get syncResolved => 'Konflikt gelöst';
  @override
  String get syncConflictMoved =>
      'Eine Seite hat sich inzwischen geändert; der Konflikt wurde neu '
      'gelesen. Bitte erneut wählen.';
  @override
  String get syncSectionWhen => 'Wann synchronisiert wird';
  @override
  String get syncAutoTitle => 'Automatisch';
  @override
  String get syncAutoSubtitle =>
      'Nach Änderungen, beim Öffnen und in Abständen';
  @override
  String get syncIntervalTitle => 'Intervall für Serverabfrage';
  @override
  String get syncIntervalSubtitle => 'Nur solange die App geöffnet ist';
  @override
  String get syncIntervalDialogBody =>
      'Um Änderungen von anderen Geräten zu sehen, während die App geöffnet '
      'ist. Mit „Nie“ nur nach Änderungen und beim Öffnen.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 Minute' : '$count Minuten';
  @override
  String get syncIntervalNever => 'Nie';
  @override
  String get syncWifiOnlyTitle => 'Nur mit WLAN';
  @override
  String get syncWifiOnlySubtitle =>
      'Mit mobilen Daten nur von Hand synchronisieren';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 Änderung wartet' : '$count Änderungen warten';
  @override
  String syncRetryIn(String wait) => 'neuer Versuch in $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Warten auf WLAN';
  @override
  String get syncWaitingForNetwork => 'Warten auf Verbindung';
  @override
  String get syncMobileDataHint =>
      '„Jetzt synchronisieren“ nutzt trotzdem mobile Daten.';
  @override
  String get syncQueueKeptHint =>
      'Änderungen bleiben hier, auch wenn du die App schließt, und werden von '
      'selbst übertragen, sobald der Server antwortet.';
  @override
  String get syncAutoPaused => 'Automatische Synchronisierung pausiert';
  @override
  String get syncPausedAuthHint =>
      'Sie läuft weiter, wenn du das Passwort aktualisierst oder von Hand '
      'synchronisierst.';
  @override
  String get syncPausedServerHint =>
      'Sie läuft weiter, wenn du die Adresse korrigierst oder von Hand '
      'synchronisierst.';
  @override
  String get syncPausedConfirmHint =>
      '„Jetzt synchronisieren“ zeigt, was entfernt würde, und fragt vorher '
      'nach.';
  @override
  String get syncNeedsConfirmation => 'Wartet auf deine Bestätigung';
  @override
  String get syncMergeIntro =>
      'Änderungen, die sich nicht überschneiden, sind schon zusammengeführt; '
      'wähle bei Überschneidungen, was bleibt.';
  @override
  String get syncMergeClean =>
      'Die beiden Versionen lassen sich von selbst zusammenführen: nichts '
      'überschneidet sich.';
  @override
  String get syncMergeNoBase =>
      'Es gibt keine gemeinsame Version zum Zusammenführen: An jeder Stelle, '
      'an der sich die Kopien unterscheiden, wählst du.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Überschneidung $index von $total';
  @override
  String get syncMergeFromLocal => 'Von diesem Gerät';
  @override
  String get syncMergeFromRemote => 'Vom Server';
  @override
  String get syncMergeRemovedLines => 'Entfernte Zeilen';
  @override
  String get syncMergeAbsentLines => 'Nicht in dieser Kopie';
  @override
  String get syncMergeKeepLocal => 'Meine';
  @override
  String get syncMergeKeepRemote => 'Vom Server';
  @override
  String get syncMergeKeepBoth => 'Beide';
  @override
  String get syncMergeSave => 'Zusammenführung speichern';
  @override
  String get syncMergeKeepWhole => 'Oder eine ganze Kopie behalten';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Überspringen';
  @override
  String get welcomeNext => 'Weiter';
  @override
  String get welcomeBack => 'Zurück';
  @override
  String get welcomeStart => 'Schreiben beginnen';
  @override
  String get welcomeClose => 'Schließen';
  @override
  String get welcomeNotesTitle => 'Deine Notizen sind Dateien';
  @override
  String get welcomeNotesBody =>
      'Eine Notiz ist eine .md-Datei, in Ordnern deiner Wahl. Kein '
      'Konto, kein eigenes Format: Sie gehören dir auch ohne Niman und '
      'werden mit deinem eigenen Server synchronisiert.';
  @override
  String get welcomeModesTitle => 'Schreib, wie du magst';
  @override
  String get welcomeModesBody =>
      'Sieh die Notiz beim Schreiben schon formatiert, oder schreib ihr '
      'Markdown. Mit [[ verknüpfst du eine andere Notiz; Formeln und '
      'Diagramme zeichnen sich von selbst.';
  @override
  String get welcomeKindsTitle => 'Eine Notiz kann mehr sein';
  @override
  String get welcomeKindsBody =>
      'Eine Einkaufsliste, ein Board, ein Stapel Karteikarten, eine '
      'Präsentation. Nur die Ansicht ändert sich: Die Datei bleibt eine '
      'Notiz.';
  @override
  String get welcomeWorkTitle => 'Nimm dir etwas Großes vor';
  @override
  String get welcomeWorkBody =>
      'Ein Projekt hält einen Roman, einen Kurs, eine Abschlussarbeit '
      'oder eine Software zusammen. Auf einem Whiteboard ordnest du '
      'Notizen und Bilder an und verbindest sie mit Pfeilen.';
  @override
  String get welcomeReadTitle => 'Lesen und lernen';
  @override
  String get welcomeReadBody =>
      'PDFs, Bücher und Comics öffnen sich dort, wo du aufgehört hast. '
      'Was du markierst, landet in einer Notiz und kann zu Karteikarten '
      'werden.';
  @override
  String get welcomeDaysTitle => 'Behalte deine Tage im Blick';
  @override
  String get welcomeDaysBody =>
      'Aufgaben mit Fälligkeit und Erinnerung, eine Notiz am Tag im '
      'Tagebuch, Termine im Kalender. Der Start sammelt, was du heute '
      'brauchst.';
  @override
  String get welcomeQuestionTitle => 'Hast du schon Markdown geschrieben?';
  @override
  String get welcomeQuestionNote =>
      'Das legt nur fest, wie die App startet. Du kannst jeden '
      'Editor jederzeit in Einstellungen → Editor ein- oder '
      'ausschalten.';
  @override
  String get welcomeAnswerNone => 'Nie';
  @override
  String get welcomeAnswerNoneHint =>
      'Der Live-Editor, und der Markdown-Quelltext wird nicht '
      'angeboten, bis du ihn einschaltest.';
  @override
  String get welcomeAnswerSome => 'Ein wenig';
  @override
  String get welcomeAnswerSomeHint =>
      'Der Live-Editor öffnet Notizen; der Markdown-Quelltext ist '
      'einen Schalter entfernt.';
  @override
  String get welcomeAnswerFluent => 'Ständig';
  @override
  String get welcomeAnswerFluentHint =>
      'Der Markdown-Quelltext, so wie die App kommt.';
  @override
  String get welcomeTourOffer => 'Zeig mir die App';
  @override
  String get welcomeTourOfferNote =>
      'Die Tour beginnt, sobald deine erste Bibliothek offen ist, '
      'und zeigt auf die echten Bedienelemente.';
  @override
  String get welcomeDeckCommand => 'Was Niman kann';
  @override
  String get welcomeTourCommand => 'Tour starten';
  @override
  String get tourDone => 'Fertig';
  @override
  String get tourOfferTitle => 'Soll ich dir was zeigen?';
  @override
  String get tourOfferBody =>
      'Ein paar Schritte durch die App, auf die echten '
      'Bedienelemente zeigend. Du kannst bei jedem Schritt aufhören '
      'und ihn später aus der Befehlspalette fortsetzen.';
  @override
  String get tourOfferYes => 'Zeig mir';
  @override
  String get tourOfferNo => 'Jetzt nicht';
  @override
  String get tourTreeTitle => 'Deine Bibliothek';
  @override
  String get tourTreeBody =>
      'Das ist der Ordner, den du gewählt hast, Ordner für Ordner. '
      'Alles, was du außerhalb von Niman mit einer Datei machst, '
      'erscheint hier, sobald es ankommt.';
  @override
  String get tourCreateTitle => 'Eine Notiz anlegen';
  @override
  String get tourCreateBody =>
      'Notizen, Listen, Sprachnotizen, Vorlagen, Ordner und die '
      'Schnellnotiz beginnen alle hier.';
  @override
  String get tourNoteTitle => 'Eine Notiz nach der anderen';
  @override
  String get tourNoteBody =>
      'Die Notiz auf dem Bildschirm; die geöffneten bleiben in Tabs '
      'darüber, und ein zweiter Bereich kann sich daneben öffnen, '
      'wenn das Fenster breit ist.';
  @override
  String get tourModesTitle => 'Drei Wege zu schreiben';
  @override
  String get tourModesBody =>
      'Schreibe den Markdown-Quelltext, schreibe ihn so, wie er '
      'sich liest, oder lies ihn — dieser Schalter gilt pro Notiz, '
      'und die Bibliothekseinstellung entscheidet, was sich öffnet.';
  @override
  String get tourToolbarTitle => 'Die Werkzeugleiste';
  @override
  String get tourToolbarBody =>
      'Formatierung in der Zeile, in der du bist, und dieselben '
      'Aktionen per Rechtsklick. Jedes Konstrukt, das Niman liest, '
      'steht im Spickzettel.';
  @override
  String get tourCheatsheetTitle => 'Jedes Konstrukt, daneben geschrieben';
  @override
  String get tourCheatsheetBody =>
      'Das ist der Spickzettel. Jedes Beispiel lässt sich kopieren, '
      'und Einfügen setzt es in die Notiz, die du offen hast.';
  @override
  String get tourCheatsheetOpen => 'Öffnen';
  @override
  String get tourDockTitle => 'Gliederung, Tags, Verlauf';
  @override
  String get tourDockBody =>
      'Die Gliederung der Notiz, ihre Tags und ihre früheren '
      'Versionen, daneben. Auf dem Handy öffnet das Notizmenü '
      'dieselben drei.';
  @override
  String get tourLibraryTitle => 'Das Bibliotheksmenü';
  @override
  String get tourLibraryBody =>
      'Deine Bibliothek steht oben in der Leiste. Ihr Menü öffnet eine '
      'andere Bibliothek, zeigt die Synchronisierung, importiert einen '
      'Ordner und schließt diese.';
  @override
  String get tourPlacesBody =>
      'Start, Notizen, Aufgaben, Tagebuch, Bücher, Lernen, Projekte und '
      'Statistik, jeweils mit Namen. Ein Rechtsklick auf einen öffnet '
      'sein Menü: neben deinen Notizen zeigen oder aus der Leiste '
      'ausblenden.';
  @override
  String get tourBarBody =>
      'Die vier Orte, die du am meisten nutzt; Einstellungen → Navigation '
      'wählt sie aus. Die übrigen findest du unter Mehr.';
  @override
  String get tourColumnTitle => 'Eine Spalte für jeden Ort';
  @override
  String get tourColumnBody =>
      'Neben den Notizen hat jeder Ort seine eigene Spalte: den Baum von '
      'Notizen, die Ansichten von Aufgaben, den Monat des Tagebuchs, die '
      'Regale von Bücher, die Stapel von Lernen. Ein Klick auf den '
      'aktiven Ort zeigt oder verbirgt sie.';
  @override
  String get tourSearchBody =>
      'Notizen, Aufgaben, Befehle und Einstellungen in einer Suche: '
      'tippe, um zu einem zu springen oder ihn auszuführen.';
  @override
  String get tourCreatePhoneBody =>
      'Das + öffnet das Blatt Neu: eine Notiz, eine Aufgabe, ein Termin, '
      'der heutige Tagebucheintrag und mehr. Gedrückt gehalten, macht es '
      'das, wofür der Ort da ist.';
  @override
  String get tourMoreBody =>
      'Die Orte, die die Leiste auslässt, dann die Bibliothek — wechseln, '
      'Synchronisierung, Import, Papierkorb — und die Einstellungen.';
  @override
  String get tourNotePhoneBody =>
      'Die Notiz auf dem Bildschirm. Die geöffneten Notizen bleiben '
      'offen: die Zahl in ihrer Leiste öffnet die Liste.';
  @override
  String welcomePageOf(int page, int of) => '$page von $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Verschachtelte Kästchen mitnehmen';
  @override
  String get cascadeChecklistSubtitle =>
      'Ein Häkchen setzt auch die darunter verschachtelten. Es '
      'wieder zu entfernen lässt sie, wie sie sind.';
  @override
  String get linkPreviewTitle => 'Linkvorschau';
  @override
  String get linkPreviewSubtitle =>
      'Fahre in der Leseansicht über einen Link – oder halte im Editor Strg '
      '(⌘ auf dem Mac) darüber gedrückt –, um die Notiz, auf die er zeigt, '
      'in einer kleinen Karte zu sehen. Auf einem Touchscreen halte einen '
      'Link in der Leseansicht gedrückt.';
  @override
  String get linkPreviewOpen => 'Öffnen';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Index neu aufbauen';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Meinten Sie $fix?';
  @override
  String get templateHintNoFix =>
      'Keine Korrektur vorgeschlagen — der Text bleibt wie geschrieben.';
  @override
  String get templateHintFixAction => 'Korrigieren';
  @override
  String get templateHintDismissAction => 'Verwerfen';
  @override
  String templateProblems(int count) => count == 1
      ? '1 Problem in dieser Vorlage'
      : '$count Probleme in dieser Vorlage';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Überschriften in $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blöcke in $named';
  @override
  String get wikilinkHeadingsEverywhere =>
      'Überschriften in der ganzen Bibliothek';
  @override
  String get wikilinkBlocksEverywhere => 'Blöcke in der ganzen Bibliothek';
  @override
  String wikilinkPlacesIn(String named) => 'Stellen in $named';
  @override
  String get wikilinkThisNote => 'diese Notiz';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Keine Überschrift passt zu „$query“.';
  @override
  String wikilinkNoMatchBlock(String query) => 'Kein Block passt zu „$query“.';
  @override
  String wikilinkNoMatchNote(String query) => 'Keine Notiz passt zu „$query“.';
  @override
  String wikilinkNoMatchFile(String query) => 'Keine Datei passt zu „$query“.';
  @override
  String get wikilinkNoHeading =>
      'diese Notiz hat keine Überschrift mit diesem Namen';
  @override
  String get wikilinkNoBlock => 'diese Notiz hat keinen Block mit dieser ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'keine Notiz der Bibliothek hat eine solche Überschrift';
  @override
  String get wikilinkNoBlockAnywhere =>
      'keine Notiz der Bibliothek hat einen Block mit dieser ID';
  @override
  String get wikilinkNoNote =>
      'nichts in der Bibliothek trägt diesen Namen oder Alias';
  @override
  String wikilinkAlias(String alias) => 'Alias $alias';
  @override
  String get wikilinkBookNote =>
      'Eine Seite wird gewählt, nicht aus einer Liste benannt: gib ihre Nummer '
      'ein.';
  @override
  String get wikilinkFooterMove => 'bewegen';
  @override
  String get wikilinkFooterOr => 'oder';
  @override
  String get wikilinkFooterInsert => 'einfügen';
  @override
  String get wikilinkFooterClose => 'schließen';
  @override
  String get suggesterPageHint => 'eine Zahl eingeben';
  @override
  String get suggesterChapterHint => 'eine Datei im Buch benennen';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'geöffnete geschweifte Klammern ohne Schluss: nichts schließt diesen '
      'Platzhalter';
  @override
  String get templateProblemEmptyPlaceholder =>
      'leerer Platzhalter: kein Name zwischen den Klammern';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'unbekannter Platzhalter „$name“';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name“ hat keine Beschriftung: es fragt nichts, und der Platzhalter '
      'bleibt stehen';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name“ hat keinen Namen: es zählt nichts, und der Platzhalter bleibt '
      'stehen';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name“ nimmt keine Filter: der Cursor wird nicht gesetzt, und der '
      'Platzhalter bleibt stehen';
  @override
  String get templateProblemUnclosedQuote =>
      'nicht geschlossenes Anführungszeichen im Datumsformat: alles danach '
      'wird '
      'als gewöhnlicher Text gelesen';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'unbekanntes Datums-Token „$token“';
  @override
  String get templateProblemEmptyFilter =>
      'leerer Filter: kein Name nach dem „|“';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter“ verschiebt ein Datum: nur $formats nehmen eine Verschiebung, '
      'und nur vor jedem anderen Filter';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter“ ist keine Datumsverschiebung: eine Verschiebung ist eine Zahl '
      'und eine Einheit, wie „+7d“ oder „-1w“';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter“ richtet sich auf $units aus, nicht auf „$unit“';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter“ braucht eine Zahl für die Breite, und „$argument“ ist keine';
  @override
  String templateProblemUnknownFilter(String name) =>
      'unbekannter Filter „$name“';
  @override
  String get diagramTitle => 'Diagramm';

  @override
  String get fullScreen => 'Vollbild';
  @override
  String get commandInsertDiagram => 'Diagramm einfügen…';

  @override
  String get toolbarDiagram => 'Diagramm';

  @override
  String diagramAllKinds(int count) => 'Alle $count Arten';

  @override
  String get diagramCommonKinds => 'Häufige Arten';

  @override
  String diagramOpensBuilder(String kind) => '$kind, öffnet den Assistenten';

  @override
  String diagramInsertsStarter(String kind) => '$kind, fügt eine Vorlage ein';

  @override
  String get diagramKindFlowchart => 'Flussdiagramm';

  @override
  String get diagramHintFlowchart => 'Schritte und Entscheidungen';

  @override
  String get diagramKindSequence => 'Sequenz';

  @override
  String get diagramHintSequence => 'Nachrichten der Reihe nach';

  @override
  String get diagramKindPie => 'Kreis';

  @override
  String get diagramHintPie => 'Anteile eines Ganzen';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Aufgaben mit Terminen';

  @override
  String get diagramKindMindMap => 'Mindmap';

  @override
  String get diagramHintMindMap => 'Ideen rund um eine Wurzel';

  @override
  String get diagramKindTimeline => 'Zeitleiste';

  @override
  String get diagramHintTimeline => 'Ereignisse in Reihenfolge';

  @override
  String get diagramKindClass => 'Klassen';

  @override
  String get diagramHintClass => 'Typen und Beziehungen';

  @override
  String get diagramKindState => 'Zustand';

  @override
  String get diagramHintState => 'Zustände und Übergänge';

  @override
  String get diagramKindEr => 'Entity-Relationship';

  @override
  String get diagramHintEr => 'Entitäten und Beziehungen';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Personen und Systeme';

  @override
  String get diagramKindRequirement => 'Anforderungen';

  @override
  String get diagramHintRequirement => 'Bedarf und Erfüllung';

  @override
  String get diagramKindJourney => 'User Journey';

  @override
  String get diagramHintJourney => 'Wie eine Aufgabe verlief';

  @override
  String get diagramKindGitGraph => 'Git-Graph';

  @override
  String get diagramHintGitGraph => 'Branches und Commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Karten in Spalten';

  @override
  String get diagramKindQuadrant => 'Quadrant';

  @override
  String get diagramHintQuadrant => 'Punkte auf zwei Achsen';

  @override
  String get diagramKindXyChart => 'XY-Diagramm';

  @override
  String get diagramHintXyChart => 'Balken und Linien';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Flüsse zwischen Knoten';

  @override
  String get diagramKindBlock => 'Block';

  @override
  String get diagramHintBlock => 'Blöcke in einem Raster';

  @override
  String get diagramKindPacket => 'Paket';

  @override
  String get diagramHintPacket => 'Felder nach Bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Kurven über Achsen';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Ein Baum als Flächen';

  @override
  String get diagramKindArchitecture => 'Architektur';

  @override
  String get diagramHintArchitecture => 'Dienste und Verbindungen';

  @override
  String get commandExpandSelection => 'Auswahl erweitern';

  @override
  String get commandShrinkSelection => 'Auswahl verkleinern';

  @override
  String get commandGoToHeading => 'Gehe zu Überschrift';

  @override
  String get commandGoToLine => 'Gehe zu Zeile';

  @override
  String get commandNextHeading => 'Nächste Überschrift';

  @override
  String get commandPreviousHeading => 'Vorherige Überschrift';

  @override
  String get commandToggleFold => 'Auf-/Zuklappen';

  @override
  String get commandFoldAll => 'Alle zuklappen';

  @override
  String get commandUnfoldAll => 'Alle aufklappen';

  @override
  String goToLineHint(int line, int lines) =>
      'Zeile $line von $lines. Gib eine Zeilennummer ein oder Zeile:Spalte.';

  @override
  String get commandInsertTemplate => 'Vorlage einfügen';
  @override
  String get commandInsertColumns => 'Spalten einfügen';

  @override
  String get commandInsertEisenhower => 'Eisenhower-Matrix einfügen';

  @override
  String get eisenhowerMatrix => 'Eisenhower-Matrix';

  @override
  String get commandInsertMindMap => 'Mindmap einfügen';

  @override
  String get commandConvertListToMindMap => 'Liste in Mindmap umwandeln';
  @override
  String get commandMoveLineUp => 'Zeile nach oben verschieben';
  @override
  String get commandMoveLineDown => 'Zeile nach unten verschieben';
  @override
  String get commandDuplicateLineUp => 'Zeile nach oben duplizieren';
  @override
  String get commandDuplicateLineDown => 'Zeile nach unten duplizieren';
  @override
  String get commandDeleteLine => 'Zeile löschen';
  @override
  String get commandInsertLineBelow => 'Zeile darunter einfügen';
  @override
  String get commandInsertLineAbove => 'Zeile darüber einfügen';
  @override
  String get commandSelectLine => 'Zeile auswählen';

  @override
  String get commandFormatTable => 'Tabelle formatieren';
  @override
  String get commandGoToMatchingBracket => 'Zur passenden Klammer springen';
  @override
  String get commandToggleComment => 'Kommentar umschalten';
  @override
  String get commandJoinLines => 'Zeilen verbinden';
  @override
  String get commandUpperCase => 'In Großbuchstaben umwandeln';
  @override
  String get commandLowerCase => 'In Kleinbuchstaben umwandeln';
  @override
  String get commandTitleCase => 'In Titelschreibweise umwandeln';
  @override
  String get commandSortLinesAscending => 'Zeilen aufsteigend sortieren';
  @override
  String get commandSortLinesDescending => 'Zeilen absteigend sortieren';
  @override
  String get toolMindMapSubtitle =>
      'Ersetzt die Liste am Cursor durch eine Mindmap';

  @override
  String get toolMindMapNeedsList => 'Der Cursor steht nicht in einer Liste';

  @override
  String get toolEisenhowerSubtitle =>
      'Ein Raster aus dringenden und wichtigen Aufgaben';

  @override
  String get eisenhowerUrgent => 'Dringend';

  @override
  String get eisenhowerNotUrgent => 'Nicht dringend';

  @override
  String get eisenhowerImportant => 'Wichtig';

  @override
  String get eisenhowerNotImportant => 'Nicht wichtig';

  @override
  String get toolNeedsEditor => 'Die Notiz ist nicht im Editor geöffnet';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Texterkennung';

  @override
  String get ocrIntro =>
      'Liest den Text gescannter PDFs und Bilder in eine Notiz '
      'daneben. Alles läuft auf diesem Gerät: Die Engine und jede '
      'Sprache werden einmal heruntergeladen, wenn sie zum ersten '
      'Mal gebraucht werden.';

  @override
  String get ocrEngineTitle => 'Engine';

  @override
  String get ocrEngineSystem => 'Systembibliothek';

  @override
  String get ocrEngineBundled => 'In der App enthalten';

  @override
  String get ocrEngineUnavailable => 'Keine Engine für dieses Gerät';

  @override
  String get ocrEngineDeleteTitle => 'Engine löschen?';

  @override
  String get ocrQualityTitle => 'Qualität';

  @override
  String get ocrQualityFast => 'Schnell';

  @override
  String get ocrQualityBest => 'Beste';

  @override
  String get ocrQualityHint =>
      'Schnell: 1–4 MB pro Sprache, flott auf jedem Gerät. Beste: '
      '10–15 MB pro Sprache, besser bei schwierigen Scans, zwei- '
      'bis dreimal langsamer. Jede Qualität hat ihre eigenen '
      'Sprachen.';

  @override
  String get ocrLanguageTitle => 'Standardsprache';

  @override
  String get ocrAlsoTitle => 'Zweite Sprache';

  @override
  String get ocrAlsoSubtitle => 'Für Seiten, die zwei Sprachen mischen';

  @override
  String get ocrAlsoNone => 'Keine';

  @override
  String ocrOnDevice(String size) => 'Auf diesem Gerät · $size';

  @override
  String get ocrOtherLanguages => 'Weitere Sprachen';

  @override
  String ocrSearchLanguages(int count) => '$count Sprachen durchsuchen';

  @override
  String get ocrLanguageDefault => 'Standard';

  @override
  String ocrLanguageDeleteTitle(String language) => '$language löschen?';

  @override
  String ocrDeleteBody(String size) =>
      'Das gibt $size frei. Die Datei wird erneut heruntergeladen, '
      'wenn die Texterkennung sie braucht.';

  @override
  String get ocrRecognizeAction => 'Text erkennen';

  @override
  String get ocrPagesTitle => 'Seiten';

  @override
  String ocrPagesAll(int count) => 'Alle $count';

  @override
  String ocrPagesThis(int page) => 'Diese Seite ($page)';

  @override
  String get ocrPagesFrom => 'Von';

  @override
  String get ocrPagesTo => 'bis';

  @override
  String get ocrSavedAs => 'Gespeichert als';

  @override
  String get ocrSavedAsHint =>
      'Eine Notiz neben der Datei, ein Abschnitt pro Seite. Die '
      'Suche findet sie wie jede Notiz.';

  @override
  String get ocrPdfHasText =>
      'Dieses PDF enthält bereits Text: Es muss vielleicht nicht erkannt '
      'werden.';

  @override
  String ocrNeedsDownload(String size) => 'Zuerst ein Download von $size';

  @override
  String get ocrNeedsDownloadHint => 'Nur einmal: danach geht es offline.';

  @override
  String get ocrDownloadAndRecognize => 'Herunterladen und erkennen';

  @override
  String ocrRecognizing(int page, int total) => 'Erkenne S. $page von $total';

  @override
  String get ocrPreparing => 'Lade, was die Texterkennung braucht…';

  @override
  String ocrRecognized(int words) => 'Text erkannt · $words Wörter';

  @override
  String get ocrOpenText => 'Text öffnen';

  @override
  String get ocrFailed => 'Texterkennung fehlgeschlagen';

  @override
  String get commandNeedOcrFile =>
      'Braucht ein PDF oder ein Bild auf dem Bildschirm';

  @override
  String get ocrTextTitle => 'Text';

  @override
  String get ocrScanTitle => 'Scan';

  @override
  String get ocrOpenAsNote => 'Als Notiz öffnen';

  @override
  String get ocrShowText => 'Text anzeigen';

  @override
  String get ocrHideText => 'Text ausblenden';

  @override
  String get ocrCopyText => 'Kopieren';
  @override
  String get ocrAreaTitle => 'Erkannter Text';
  @override
  String get ocrAreaAction => 'Text eines Bereichs';
  @override
  String get ocrAreaNothing => 'Kein Text gefunden.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'S. $page: $lines Zeilen haben ihren Platz auf dem Scan '
      'verloren. Anmerkungen dort gelten der ganzen Seite.';

  @override
  String ocrRecognizeAgain(int page) => 'S. $page erneut erkennen';

  @override
  String get captureWebPage => 'Webseite erfassen';

  @override
  String get capturePageField => 'Seite';

  @override
  String get captureFromClipboard => 'Aus der Zwischenablage übernommen.';

  @override
  String get captureInvalidUrl =>
      'Eine Webadresse beginnt mit http:// oder https://.';

  @override
  String get captureRead => 'Lesen';

  @override
  String get captureDownloading => 'Wird heruntergeladen…';

  @override
  String captureDownloaded(String size) => 'Heruntergeladen · $size';

  @override
  String captureFewWords(int words) => 'Nur $words Wörter gefunden';

  @override
  String get captureRunningBrowser => 'Die Seite läuft in einem Browser…';

  @override
  String get captureBrowserPrivacy =>
      'Der Browser läuft verborgen, mit einem eigenen Profil, das danach '
      'gelöscht wird: Ihr Browser und seine Anmeldungen bleiben unberührt.';

  @override
  String get captureReadInBrowser =>
      'Gelesen, nachdem die Seite in einem Browser lief';

  @override
  String get captureNoArticle =>
      'Kein Artikel gefunden: Die Notiz behält Titel, Beschreibung und Link.';

  @override
  String get captureTitleField => 'Titel';

  @override
  String get captureFolderField => 'Ordner';

  @override
  String get captureAddTag => 'Tag hinzufügen';

  @override
  String get capturePreview => 'Vorschau';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words Wörter · $minutes Min.';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Die $count Bilder nach $folder/ herunterladen';

  @override
  String get captureRemoved => 'Entfernt';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts Skripte und $styles Stile';

  @override
  String get captureRemovedMenu => 'Das Navigationsmenü';

  @override
  String get captureRemovedBanner => 'Ein Cookie-Banner';

  @override
  String captureRemovedAround(int words) =>
      'Der Rest der Seite · $words Wörter';

  @override
  String get captureSaveNote => 'Notiz speichern';

  @override
  String get captureSaving => 'Wird gespeichert…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman konnte diese Seite nicht lesen: Sie zeigt ihren Text erst nach '
      'einer Anmeldung oder einem Skript, das nicht ausgeführt werden '
      'konnte. [Öffnen Sie den Link](<$url>), um sie zu lesen.';

  @override
  String get captureFailScheme =>
      'Nur http- und https-Seiten können erfasst werden.';

  @override
  String get captureFailRedirects => 'Die Seite leitet zu oft weiter.';

  @override
  String get captureFailTimeout =>
      'Die Seite hat nicht rechtzeitig geantwortet.';

  @override
  String get captureFailTooLarge => 'Die Seite ist größer als 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Das ist keine Webseite: eine Datei, ein PDF oder ein Bild.';

  @override
  String captureFailStatus(String code) =>
      'Die Website hat mit einem Fehler geantwortet ($code).';

  @override
  String get captureFailNetwork =>
      'Die Seite ist nicht erreichbar: Prüfen Sie die Verbindung.';

  @override
  String get captureDropHint => 'Ablegen, um diese Seite zu erfassen';

  @override
  String get captureDropDetail => 'Der Erfassungsdialog öffnet sich damit.';

  @override
  String get captureSaveToNiman => 'In Niman speichern';

  @override
  String get captureBackgroundHint =>
      'Sie kehren zum Browser zurück; eine Benachrichtigung meldet, wenn die '
      'Notiz fertig ist.';

  @override
  String get captureAppendToNote => 'An Notiz anhängen';

  @override
  String get captureAppend => 'Anhängen';

  @override
  String captureReadingHost(String host) => '$host wird gelesen…';

  @override
  String captureSavedTitle(String title) => 'Gespeichert: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words Wörter · $images Bilder';

  @override
  String get captureSavedUnreadable => 'Ohne den Artikel gespeichert';

  @override
  String captureUnreadableBody(String host) =>
      '$host konnte nicht gelesen werden: Titel, Beschreibung und Link bleiben';

  @override
  String captureQuoteAdded(String note) => 'Zitat an $note angehängt';

  @override
  String captureQuoteFrom(String title) => 'aus „$title“';

  @override
  String captureFailedTitle(String host) => '$host konnte nicht erfasst werden';

  @override
  String get captureShowFolder => 'Ordner zeigen';

  @override
  String get captureOpen => 'Öffnen';

  @override
  String get captureQuote => 'Zitat';

  @override
  String captureNewNoteIn(String folder) => 'Neue Notiz in $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Die Bilder nach $folder/ herunterladen';

  @override
  String get highlightAction => 'Markieren';

  @override
  String get highlightMark => 'Markierung';
  @override
  String get gatherHighlightsAction => 'Markierungen sammeln';
  @override
  String get gatherHighlightsEmpty => 'Noch nichts markiert oder kommentiert.';
  @override
  String get gatherHighlightsKeep => 'In der Anmerkungsnotiz behalten';
  @override
  String get gatherHighlightsKept => 'In der Anmerkungsnotiz gespeichert.';
  @override
  String get gatherHighlightsHeading => 'Markierungen';

  @override
  String get highlightRemove => 'Markierung entfernen';

  @override
  String get highlightFailed =>
      'Die Markierung konnte nicht gespeichert werden';

  @override
  String get highlightYellow => 'Gelb';

  @override
  String get highlightGreen => 'Grün';

  @override
  String get highlightBlue => 'Blau';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Anhören';

  @override
  String get highlightInYellow => 'Gelb markieren';

  @override
  String get highlightInGreen => 'Grün markieren';

  @override
  String get highlightInBlue => 'Blau markieren';

  @override
  String get highlightInPink => 'Rosa markieren';

  @override
  String get otherApps => 'Andere Apps';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Übersetzer, Assistenten, Suche: 1 App'
      : 'Übersetzer, Assistenten, Suche: $count Apps';

  @override
  String get otherAppsPinned => 'Angepinnt';

  @override
  String get otherAppsAll => 'Alle';

  @override
  String get otherAppsPinHint =>
      'Die Pinnnadel setzt eine App auf das erste Blatt, über „Andere Apps“.';

  @override
  String otherAppsFailed(String app) => '$app konnte den Text nicht übernehmen';

  @override
  String get otherAppsBack => 'Zurück zu Mehr';

  @override
  String get highlightCopy => 'Kopieren';

  @override
  String get pasteAsMarkdown => 'Als Markdown einfügen';

  @override
  String get pastedAsTable => 'Als Tabelle eingefügt';

  @override
  String get pastedAsLink => 'Als Link eingefügt';

  @override
  String get pasteAsText => 'Als Text einfügen';

  @override
  String attachFailed(String name) => '$name konnte nicht angehängt werden';

  @override
  String get pastedAsMarkdown => 'Als Markdown eingefügt';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Als Markdown eingefügt · mit dem Link zu $host';

  @override
  String get settingsAreaNavigation => 'Navigation';

  @override
  String get navigationIntro =>
      'Zieh einen Ort dorthin, wo du ihn haben willst; ein ausgeblendeter '
      'bleibt in der Befehlspalette. Am Computer zeigt die Spalte links alle '
      'außer den ausgeblendeten, in dieser Reihenfolge.';

  @override
  String get navigationScopeLibrary => 'Diese Bibliothek';

  @override
  String get navigationScopeDevice => 'Nur auf diesem Gerät';

  @override
  String get tabMore => 'Mehr';
  @override
  String get navigationPhoneBar => 'Leiste auf dem Telefon';
  @override
  String get navigationSectionBar => 'In der Leiste';
  @override
  String get navigationSectionMore => 'Unter „Mehr“';
  @override
  String get navigationSectionHidden => 'Ausgeblendet';
  @override
  String get navigationNothingHidden => 'Nichts ist ausgeblendet';
  @override
  String get navigationMoveToBar => 'In die Leiste verschieben';
  @override
  String get navigationMoveUnderMore => 'Unter „Mehr“ verschieben';
  @override
  String get navigationBarFull =>
      'In die Leiste passen vier Orte: Nimm zuerst einen heraus';
  @override
  String get navigationLastInBar => 'Ein Ort bleibt immer in der Leiste';
  @override
  String navigationNotInBar(String place) =>
      '$place kann nicht in der Leiste stehen';
  @override
  String backToPlace(String place) => 'zurück zu $place';
  @override
  String get morePlaces => 'Orte';
  @override
  String get moreImportConvert => 'Importieren und konvertieren';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 Konflikt' : '$count Konflikte';
  @override
  String get navigationAlwaysShown => 'Immer sichtbar';
  @override
  String get featuresTitle => 'Funktionen';
  @override
  String get featureOffInFeatures => 'In Funktionen deaktiviert';
  @override
  String get featureOffInLibrary => 'In dieser Bibliothek deaktiviert';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature ist in dieser Bibliothek deaktiviert';
  @override
  String get featureNameSearch => 'Suche';
  @override
  String get featureNameQuickNote => 'Schnellnotiz';
  @override
  String get featureNameTemplates => 'Vorlagen';
  @override
  String get featureNameCapture => 'Webseiten-Erfassung';
  @override
  String get featureNameTodo => 'Aufgaben und Erinnerungen';
  @override
  String get featureNameJournal => 'Tagebuch';
  @override
  String get featureNameCalendar => 'Kalender';
  @override
  String get featureNameLists => 'Listen';
  @override
  String get featureNameShopping => 'Einkaufslisten';
  @override
  String get featureNameAudio => 'Sprachnotizen';
  @override
  String get featureNameTranscription => 'Transkription';
  @override
  String get featureNameSlides => 'Präsentationen';
  @override
  String get featureNameFlashcards => 'Karteikarten und Lernen';
  @override
  String get featureNameReaders => 'PDF-, EPUB- und Comic-Leser';
  @override
  String get featureNameAnnotations => 'Anmerkungen';
  @override
  String get featureNameOcr => 'Texterkennung';
  @override
  String get featureNameHome => 'Start';
  @override
  String get featureNameWidgets => 'Widgets für den Startbildschirm';
  @override
  String get featuresDescription =>
      'Was diese Bibliothek nutzt. Ausschalten löscht nichts aus deinen '
      'Dateien.';
  @override
  String get featuresPresetLabel => 'Voreinstellung';
  @override
  String get featurePresetEverything => 'Alles';
  @override
  String get featurePresetWriting => 'Schreiben';
  @override
  String get featurePresetNotesOnly => 'Nur Notizen';
  @override
  String get featurePresetTasks => 'Aufgaben und Tagebuch';
  @override
  String get featurePresetCustom => 'Benutzerdefiniert';
  @override
  String get featurePresetEverythingHint => 'die ganze App';
  @override
  String get featurePresetWritingHint => 'Notizen, Suche, Vorlagen, Leser';
  @override
  String get featurePresetNotesOnlyHint => 'Notizen, Suche, Links';
  @override
  String get featurePresetTasksHint => 'Aufgaben, Tagebuch, Kalender, Start';
  @override
  String get featuresSectionFinding => 'Finden und Schreiben';
  @override
  String get featuresSectionPlanning => 'Planung';
  @override
  String get featuresSectionKinds => 'Notizarten';
  @override
  String get featuresSectionReading => 'Lesen';
  @override
  String get featuresSectionAround => 'Rund um die App';
  @override
  String featureNeeds(String feature) => 'Braucht $feature';
  @override
  String get featureAboutSearch => 'Findet Wörter in allen Notizen';
  @override
  String get featureAboutQuickNote => 'Eine Notiz, die immer griffbereit ist';
  @override
  String get featureAboutTemplates =>
      'Neue Notizen, die schon ausgefüllt beginnen';
  @override
  String get featureAboutCapture =>
      'Speichert Webseiten und Zitate als Notizen';
  @override
  String get featureAboutTodo => 'Aufgaben in todo.txt, mit Erinnerungen';
  @override
  String get featureAboutJournal => 'Eine Notiz pro Tag';
  @override
  String get featureAboutCalendar =>
      'Termine in calendar.txt, mit Erinnerungen';
  @override
  String get featureAboutLists => 'Notizen mit Punkten zum Abhaken';
  @override
  String get featureAboutShopping => 'Was zu kaufen ist, und wie viel davon';
  @override
  String get featureAboutAudio => 'Sprachaufnahmen in einer Notiz';
  @override
  String get featureAboutTranscription => 'Macht aus Sprachaufnahmen Text';
  @override
  String get featureAboutSlides => 'Notizen, als Präsentation gezeigt';
  @override
  String get featureAboutFlashcards =>
      'Karten mit Frage und Antwort zum Auswendiglernen';
  @override
  String get featureAboutKanban =>
      'Karten, die mit dem Fortschritt der Arbeit von Spalte zu Spalte wandern';
  @override
  String get featureAboutReaders => 'Öffnet PDFs, Bücher und Comics in Niman';
  @override
  String get featureAboutAnnotations =>
      'Hervorhebungen und Kommentare zu dem, was du liest';
  @override
  String get featureAboutCatalogs =>
      'Findet Bücher in Online-Katalogen und lädt sie herunter';
  @override
  String get featureAboutOcr => 'Liest den Text in Bildern und Scans';
  @override
  String get featureAboutHome => 'Eine Startseite mit den Kacheln deiner Wahl';
  @override
  String get featureAboutWidgets =>
      'Deine Aufgaben und Notizen auf dem Startbildschirm des Telefons';
  @override
  String get featureOffSearch => 'Aus: kein Suchbildschirm, keine Suchbefehle';
  @override
  String get featureOffQuickNote =>
      'Aus: geteilter Text geht stattdessen nach „Importieren“';
  @override
  String get featureOffTemplates =>
      'Aus: neue Notizen und Tagebucheinträge beginnen mit ihrem '
      'Standardinhalt';
  @override
  String get featureOffCapture =>
      'Aus: keine Seitenerfassung; Links bleiben einfache Links';
  @override
  String get featureOffTodo =>
      'Aus: todo.txt bleibt eine einfache Datei; keine Erinnerungen';
  @override
  String get featureOffJournal => 'Aus: Einträge bleiben gewöhnliche Notizen';
  @override
  String get featureOffCalendar =>
      'Aus: calendar.txt bleibt eine einfache Datei; keine Terminerinnerungen';
  @override
  String get featureOffKind => 'Aus: sie öffnen sich als gewöhnliche Notizen';
  @override
  String get featureOffTranscription =>
      'Aus: keine Transkriptionsaktion; Sprachnotizen lassen sich weiter '
      'aufnehmen und abspielen';
  @override
  String get featureOffReaders => 'Aus: sie öffnen sich in der System-App';
  @override
  String get featureOffAnnotations =>
      'Aus: keine Markierungen oder Zeichen; bereits erstellte Notizen bleiben';
  @override
  String get featureOffOcr =>
      'Aus: kein Scannen; bereits gelesener Text bleibt';
  @override
  String get featureOffHome => 'Aus: kein Start-Bildschirm und keine Kacheln';
  @override
  String get featureOffWidgets =>
      'Aus: Widgets zeigen, dass dies ausgeschaltet ist';
  @override
  String get featuresIntroTitle => 'Wähle, was diese Bibliothek nutzt';
  @override
  String get featuresIntroBody =>
      'Niman lässt dich jetzt wählen, was diese Bibliothek nutzt. Alles ist '
      'an; schalte aus, was du nicht brauchst. Du kannst das später unter '
      'Einstellungen → Funktionen ändern.';
  @override
  String get featuresIntroDone => 'Fertig';
  @override
  String get featuresCreatedTitle => 'Wofür ist diese Bibliothek?';
  @override
  String get featuresCreatedBody =>
      'Wähle einen Start. Er stellt nur die Schalter unten ein; du kannst '
      'jeden davon umlegen, jetzt oder später unter Einstellungen → '
      'Funktionen.';
  @override
  String get featuresShowIntroTitle => 'Einführung erneut anzeigen';
  @override
  String get featuresShowIntroBody =>
      'Die Karte, die diesen Bildschirm erklärt. Sie ändert keinen Schalter.';
  @override
  String get featuresShowIntroAction => 'Anzeigen';
  @override
  String featuresRemindersCancelled(int count) => count == 1
      ? '1 Erinnerung abgebrochen'
      : '$count Erinnerungen abgebrochen';
  @override
  String get navigationStart => 'Startet mit';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden ist ausgeblendet: Die App startet mit $start.';

  @override
  String get newSlidesTitle => 'Neue Präsentation';

  @override
  String get newSlidesDefault => 'Meine Präsentation';

  @override
  String get showSlidesTooltip => 'Folien zeigen';

  @override
  String get slidesPresent => 'Präsentieren';

  @override
  String get slidesPresenterView => 'Referentenansicht';

  @override
  String get slidesMarkdownPreview => 'Markdown-Vorschau';

  @override
  String get slidesExportPdf => 'Folien als PDF exportieren';

  @override
  String get slidesSpeakerNotes => 'Sprechernotizen';

  @override
  String get slidesOverview => 'Übersicht';

  @override
  String get slidesNotes => 'Notizen';

  @override
  String get slidesExit => 'Beenden';

  @override
  String get slidesPrevious => 'Zurück';

  @override
  String get slidesNext => 'Weiter';

  @override
  String get slidesNow => 'Jetzt';

  @override
  String get slidesElapsed => 'Vergangen';

  @override
  String get slidesSlideOnly => 'Nur Folie';

  @override
  String get slidesPause => 'Pause';

  @override
  String get slidesRestart => 'Neu starten';

  @override
  String get slidesSwipeToExit => 'Zum Beenden nach unten wischen';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Braucht eine offene Präsentation';

  @override
  String get slidesTemplateSecond => 'Zweite Folie';

  @override
  String get slidesTemplatePoint => 'Ein Punkt';

  @override
  String get slidesTemplateNote => 'was hier zu sagen ist — nur du siehst es.';

  @override
  String get tabHome => 'Start';

  @override
  String get homeTileActions => 'Aktionen';

  @override
  String get homeTileJournalToday => 'Heutiges Journal';

  @override
  String get homeTileTasksDue => 'Fällige Aufgaben';

  @override
  String get homeTileRecent => 'Zuletzt geändert';
  @override
  String get homeTileContinueReading => 'Weiterlesen';

  @override
  String get homeTilePinned => 'Angeheftet';

  @override
  String get homeTileJournalCalendar => 'Journalkalender';

  @override
  String get homeTileTopTags => 'Häufigste Tags';

  @override
  String get homeTileRandomNote => 'Zufällige Notiz';

  @override
  String get homeTileSearch => 'Gespeicherte Suche';

  @override
  String get homeJournalEmpty => 'Heute noch nichts geschrieben.';

  @override
  String get homeJournalWrite => 'Heutigen Eintrag schreiben';

  @override
  String get homeTasksEmpty => 'Keine offenen Aufgaben.';
  @override
  String get homeTileEventsToday => 'Termine heute';
  @override
  String get homeEventsEmpty => 'Heute keine Termine';

  @override
  String get homeNotesEmpty => 'Noch keine Notizen.';
  @override
  String get homeReadingEmpty => 'Noch kein Buch, Comic oder PDF begonnen.';

  @override
  String get homePinnedEmpty => 'Hefte eine Notiz an, dann erscheint sie hier.';

  @override
  String get homeTagsEmpty => 'Noch keine Tags.';

  @override
  String get homeSearchEmpty => 'Keine Treffer.';

  @override
  String get homeSearchNoQuery => 'Noch keine Suchanfrage.';

  @override
  String get homeRandomAnother => 'Eine andere';

  @override
  String get homeEdit => 'Start bearbeiten';

  @override
  String get homeEditDone => 'Fertig';

  @override
  String get homeReset => 'Zurücksetzen';

  @override
  String get homeResetTitle => 'Start zurücksetzen?';

  @override
  String get homeResetBody => 'Alle Kacheln kehren zum Standard-Start zurück.';

  @override
  String get homeUseLibraryTitle => 'Den Start der Bibliothek verwenden?';

  @override
  String get homeUseLibraryBody =>
      'Der eigene Start dieses Geräts wird verworfen, und der der Bibliothek '
      'erscheint wieder.';

  @override
  String get homeUseLibraryConfirm => 'Verwerfen';

  @override
  String get homeAddTiles => 'Kacheln hinzufügen';

  @override
  String get homeHiddenTiles => 'Ausgeblendet';

  @override
  String get homeTileOnHome => 'Auf dem Start';

  @override
  String get homeTileHide => 'Ausblenden';

  @override
  String get homeTileShow => 'Einblenden';

  @override
  String get homeTileMove => 'Verschieben und Größe';

  @override
  String get homeMoveLeft => 'Nach links';

  @override
  String get homeMoveRight => 'Nach rechts';

  @override
  String get homeMoveUp => 'Nach oben';

  @override
  String get homeMoveDown => 'Nach unten';

  @override
  String get homeWider => 'Breiter';

  @override
  String get homeNarrower => 'Schmaler';

  @override
  String get homeTaller => 'Höher';

  @override
  String get homeShorter => 'Niedriger';

  @override
  String get homeTileSettings => 'Kachel-Einstellungen';

  @override
  String get homeSearchName => 'Name';

  @override
  String get homeSearchQuery => 'Suche';

  @override
  String get homeSearchQueryHint => 'Wörter oder Schlüssel = Wert';

  @override
  String get homeGridHint =>
      'Ziehe eine Kachel, um sie zu verschieben, und ihre Ecke, um die Größe '
      'zu ändern.';

  @override
  String get homeColumnHint =>
      'Halte eine Kachel gedrückt und ziehe sie, um sie zu verschieben. '
      'Ziehe ihre Ecke, um die Größe zu ändern.';

  @override
  String get homeActionAdd => 'Aktion hinzufügen';

  @override
  String get homeActionAsk => 'Fragen';

  @override
  String get homeActionAskHint => 'Wird beim Drücken gefragt';

  @override
  String get homeActionCaptureFolder => 'Der Ordner für Aufnahmen';

  @override
  String get homeActionDefaultFolder => 'Wohin neue Notizen kommen';

  @override
  String get homeActionContext => 'Kontext';

  @override
  String get homeActionEdit => 'Aktion bearbeiten';

  @override
  String get homeActionFieldAdd => 'Feld hinzufügen';

  @override
  String get homeActionFieldKey => 'Frontmatter-Schlüssel';

  @override
  String get homeActionFields => 'Felder';

  @override
  String get homeActionFixed => 'Fest';

  @override
  String get homeActionFixedHint => 'Text oder {{date}}';

  @override
  String get homeActionFolder => 'Ordner';

  @override
  String get homeActionIcon => 'Symbol';

  @override
  String get homeActionKind => 'Macht';

  @override
  String get homeActionKindOpenNote => 'Eine Notiz öffnen';

  @override
  String get homeActionLabel => 'Beschriftung';

  @override
  String get homeActionNoNote => 'Keine Notiz gewählt';

  @override
  String get homeActionNote => 'Notiz';

  @override
  String get homeActionNoTemplate => 'Keine: eine leere Notiz';

  @override
  String get homeActionNoteName => 'Name';

  @override
  String get homeActionOpenAfter => 'Nach dem Erstellen öffnen';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Vorlage';

  @override
  String homeActionMissing(String path) =>
      '$path ist nicht mehr in der Bibliothek';

  @override
  String get flashcardsName => 'Karteikarten';
  @override
  String get newFlashcardsTitle => 'Neue Karteikarten';
  @override
  String get newFlashcardsDefault => 'Meine Karteikarten';
  @override
  String get showFlashcardsTooltip => 'Karteikarten anzeigen';
  @override
  String get flashcardsNoCategory => 'Ohne Kategorie';
  @override
  String flashcardsDueCount(int count) => '$count fällig';
  @override
  String flashcardsNewCount(int count) => '$count neu';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 Karte' : '$count Karten';
  @override
  String flashcardsStudyCount(int count) => '$count lernen';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? '1 Karte lernen' : '$count Karten lernen';
  @override
  String get flashcardsStudyDeck => 'Diesen Stapel lernen';
  @override
  String get flashcardsAddCard => 'Karte hinzufügen';
  @override
  String get flashcardsQuestion => 'Frage';
  @override
  String get flashcardsAnswer => 'Antwort';
  @override
  String get flashcardsNextColumn => 'Nächste';
  @override
  String get flashcardsDue => 'Fällig';
  @override
  String get flashcardsNew => 'Neu';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'in 1 Tag' : 'in $count Tagen';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'in 1 Monat' : 'in $count Monaten';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'in 1 Jahr' : 'in $count Jahren';
  @override
  String get flashcardsRepeated => 'Wiederholt';
  @override
  String get flashcardsRepeatedTip =>
      'Diese Frage kommt im Stapel mehrfach vor';
  @override
  String get flashcardsEmpty => 'Noch keine Karten';
  @override
  String get flashcardsEditCard => 'Karte bearbeiten';
  @override
  String get highlightCardsAction => 'Lernkarte erstellen';
  @override
  String get highlightCardsCommand =>
      'Lernkarten aus den Markierungen dieses Buchs erstellen …';
  @override
  String get highlightCardsTitle => 'Lernkarten aus Markierungen';
  @override
  String get highlightCardsCategory => 'Kategorie des Stapels';
  @override
  String get highlightCardsExisting => 'Vorhandener Stapel …';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Erstellte Karten: $made · schon vorhanden: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Diese Notiz ist kein Kartenstapel';
  @override
  String get highlightCardsNone => 'Keine Markierung für Lernkarten';
  @override
  String get flashcardsSuspend => 'Karte aussetzen';
  @override
  String get flashcardsResume => 'Karte fortsetzen';
  @override
  String get flashcardsBury => 'Bis morgen zurückstellen';
  @override
  String get flashcardsSuspended => 'Ausgesetzt';
  @override
  String get flashcardsBuried => 'Zurückgestellt';
  @override
  String get flashcardsLeech => 'Schwierig';
  @override
  String get flashcardsSentence => 'Satz';
  @override
  String get flashcardsEditNote =>
      'Der Lernfortschritt bleibt erhalten, solange die Frage gleich '
      'bleibt. Niman schreibt diese Karte in der Notiz neu.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 Tabellenzeile' : '$count Tabellenzeilen';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-Zeile' : '$count ::-Zeilen';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 Lückentext' : '$count Lückentexte';
  @override
  String get flashcardsEditMarkdown => 'Als Markdown bearbeiten';
  @override
  String get flashcardsColumnsTitle => 'Frage- und Antwortspalten';
  @override
  String get flashcardsQuestionColumn => 'Fragespalte';
  @override
  String get flashcardsAnswerColumn => 'Antwortspalte';
  @override
  String get flashcardsColumnsNone =>
      'Keine Tabelle dieser Notiz hat mehr als zwei Spalten.';
  @override
  String get flashcardsResetAction => 'Lernstand dieses Stapels zurücksetzen';
  @override
  String get flashcardsResetTitle => 'Lernstand zurücksetzen?';
  @override
  String get flashcardsResetBody =>
      'Jede Karte dieses Stapels wird wieder neu. Die Notiz bleibt '
      'unverändert.';
  @override
  String get flashcardsResetConfirm => 'Zurücksetzen';
  @override
  String get commandNeedFlashcardNote =>
      'Benötigt eine geöffnete Karteikarten-Notiz';

  @override
  String get flashcardsCardsLabel => 'Karten';
  @override
  String get flashcardsShowAnswer => 'Antwort zeigen';
  @override
  String get flashcardsGradeAgain => 'Nochmal';
  @override
  String get flashcardsGradeHard => 'Schwer';
  @override
  String get flashcardsGradeGood => 'Gut';
  @override
  String get flashcardsGradeEasy => 'Einfach';
  @override
  String get flashcardsToday => 'heute';
  @override
  String get flashcardsTomorrow => 'morgen';
  @override
  String flashcardsReviewTitle(String deck) => 'Lernen · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count nochmal';
  @override
  String get flashcardsDoneToday => 'Für heute fertig';
  @override
  String flashcardsReviewedCount(int count) => '$count wiederholt';
  @override
  String flashcardsMinutes(int count) => '$count Min.';
  @override
  String flashcardsNextOn(String when) => 'Nächste: $when';
  @override
  String get flashcardsNothingScheduled => 'Keine Karten geplant';
  @override
  String get flashcardsNextDeck => 'Nächster Stapel';
  @override
  String get flashcardsBackToDeck => 'Zurück zum Stapel';
  @override
  String get flashcardsEndReview => 'Lernen beenden';
  @override
  String get tabStudy => 'Lernen';
  @override
  String get studyEmpty => 'Noch keine Stapel';
  @override
  String get studyEmptyHint =>
      'Eine Notiz mit type: flashcard ist ein Kartenstapel.';
  @override
  String get studyStatsTitle => 'Statistik';
  @override
  String get studyStatsForecast => 'Fällig in den nächsten 14 Tagen';
  @override
  String get studyStatsReviewed =>
      'Zuletzt wiederholte Karten der letzten 14 Tage';
  @override
  String studyStatsRetention(int percent) => 'Behalten: $percent%';
  @override
  String studyStatsStreak(int days) => 'Serie in Tagen: $days';
  @override
  String get studyStatsToday => 'Heute';
  @override
  String get statisticsWeek => 'Woche';
  @override
  String get statisticsMonth => 'Monat';
  @override
  String get statisticsYear => 'Jahr';
  @override
  String get statisticsTasks => 'Erledigte Aufgaben';
  @override
  String get statisticsJournal => 'Tagebuchtage';
  @override
  String get statisticsBooks => 'Beendete Bücher';
  @override
  String get statisticsReading => 'Lesezeit';
  @override
  String get statisticsStudy => 'Lernzeit';
  @override
  String get statisticsCards => 'Wiederholte Karten';
  @override
  String get statisticsWords => 'Geschriebene Wörter';
  @override
  String get statisticsNotes => 'Erstellte Notizen';
  @override
  String statisticsSince(String date) => 'seit $date';
  @override
  String statisticsHours(int hours) => '$hours Std.';
  @override
  String get statisticsFromFiles =>
      'Aufgaben, Tagebuchtage und beendete Bücher werden aus deinen '
      'Dateien gezählt, so weit sie zurückreichen.';
  @override
  String get statisticsFromRecord =>
      'Die anderen Zahlen werden ab dem Tag gezählt, an dem die '
      'Aufzeichnung eingeschaltet wurde.';
  @override
  String get statisticsNothing => 'Nichts an diesem Tag';
  @override
  String statisticsActiveDays(int days) => 'Aktive Tage: $days';
  @override
  String get statisticsLess => 'Weniger';
  @override
  String get statisticsMore => 'Mehr';
  @override
  String get statisticsRecorded => 'Was aufgezeichnet wird';
  @override
  String get statisticsAskTitle =>
      'Deine Aktivität in dieser Bibliothek aufzeichnen?';
  @override
  String get statisticsAskBody =>
      'Niman zählt Aufgaben, Tagebuchtage und beendete Bücher schon '
      'aus deinen Dateien. Dies kann es erst ab jetzt zählen:';
  @override
  String get statisticsReadingHint =>
      'Minuten pro Tag, in Büchern, PDFs und Comics';
  @override
  String get statisticsStudyHint => 'Minuten und Karten pro Tag';
  @override
  String get statisticsWordsHint =>
      'Geschriebene Wörter und erstellte Notizen pro Tag, über alle '
      'Notizen';
  @override
  String get statisticsAskPrivacy =>
      'Es werden nur Tagessummen aufbewahrt, im Ordner der Bibliothek: '
      'keine Titel, kein Text. Sie werden mit der Bibliothek '
      'synchronisiert. In einer geteilten Bibliothek sind es die von '
      'allen zusammen, ohne Namen.';
  @override
  String get statisticsRecord => 'Aufzeichnen';
  @override
  String get statisticsPrevious => 'Vorheriger Zeitraum';
  @override
  String get statisticsNext => 'Nächster Zeitraum';
  @override
  String get homeTileActivity => 'Aktivität';
  @override
  String get statisticsThisWeek => 'Diese Woche';
  @override
  String get studyStatsRecorded => 'In den letzten 14 Tagen wiederholte Karten';
  @override
  String get statisticsGoals => 'Ziele';
  @override
  String get statisticsGoalsHint =>
      'Auf der Seite Statistik und der Kachel Aktivität zu sehen. Keine '
      'Benachrichtigungen';
  @override
  String get statisticsGoalBooks => 'Bücher im Jahr';
  @override
  String get statisticsGoalMinutes => 'Leseminuten am Tag';
  @override
  String statisticsBooksIn(String year) => 'Bücher $year';
  @override
  String get statisticsReadToday => 'Heute gelesen';
  @override
  String statisticsOf(String done, String goal) => '$done von $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Dafür muss die Lesezeit aufgezeichnet werden';
  @override
  String get featureAboutStatistics =>
      'Erledigte Aufgaben, Tagebuchtage, beendete Bücher und die Zeit '
      'und Wörter, die du zählen lässt';
  @override
  String get featureOffStatistics =>
      'Aus: keine Seite, und nichts wird aufgezeichnet. Das '
      'Aufgezeichnete bleibt';
  @override
  String get settingsWordsStatistics =>
      'Aktivität, Verlauf, Lesezeit, Wörter, Datenschutz';
  @override
  String get settingsNewCardsPerDay => 'Neue Karten pro Tag';
  @override
  String get settingsNewCardsPerDayHint =>
      'Pro Stapel. 0 zeigt keine neuen Karten.';
  @override
  String get settingsSuspendLeeches => 'Schwierige Karten aussetzen';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Eine Karte, die du $lapses-mal vergessen hast, erscheint nicht mehr.';
  @override
  String get settingsStudyStartOver => 'Von vorn beginnen';
  @override
  String get settingsResetAllReviews => 'Alle Lernstände zurücksetzen';
  @override
  String get resetAllReviewsTitle => 'Alle Lernstände zurücksetzen?';
  @override
  String get resetAllReviewsBody =>
      'Jede Karte jedes Stapels wird wieder neu. Keine Notiz wird geändert.';
  @override
  String get makeFlashcardsTitle => 'Karteikarten erstellen';
  @override
  String get makeFlashcardsDeck => 'Stapel';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorien durch / getrennt. Leer: Ohne Kategorie.';
  @override
  String get makeFlashcardsWrites => 'Wird in das Frontmatter geschrieben';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? '1 Karte erstellen' : '$count Karten erstellen';
  @override
  String get makeFlashcardsNone =>
      'Diese Notiz hat keine Tabelle, keine ::-Zeile und keine Hervorhebung, '
      'aus der Karten werden könnten.';
  @override
  String get commandNeedPlainNote => 'Benötigt eine geöffnete Notiz ohne Typ';
  @override
  String get commandNeedEditorOpen =>
      'Erfordert eine im Editor geöffnete Notiz';
  @override
  String get studyNothingToday => 'Heute nichts zu lernen';
  @override
  String get featureNameKanban => 'Kanban-Boards';
  @override
  String get newKanbanHere => 'Neues Kanban-Board hier';
  @override
  String get newKanbanTitle => 'Neues Kanban-Board';
  @override
  String get newKanbanDefault => 'Mein Board';
  @override
  String get featureNameWhiteboards => 'Whiteboards';
  @override
  String get featureAboutWhiteboards =>
      'Eine freie Fläche aus Karten und Pfeilen';
  @override
  String get featureNameProjects => 'Projekte';
  @override
  String get featureAboutProjects =>
      'Romane und andere Arbeiten mit eigenen Notizarten';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Manuskript';
  @override
  String get novelScenes => 'Szenen';
  @override
  String get novelCharacters => 'Figuren';
  @override
  String get novelWorld => 'Welt';
  @override
  String get novelScene => 'Szene';
  @override
  String get novelCharacter => 'Figur';
  @override
  String get novelPlace => 'Ort';
  @override
  String get novelEvent => 'Ereignis';
  @override
  String get newProjectTitle => 'Neues Projekt';
  @override
  String get projectMakeFolder => 'Diesen Ordner zum Projekt machen';
  @override
  String get projectFolderTaken => 'Hier gibt es schon etwas mit diesem Namen';
  @override
  String get projectTypeEmpty => 'Leer';
  @override
  String get projectTypeEmptyAbout => 'Eine Projektnotiz und sonst nichts';
  @override
  String get projectTypeNovelAbout =>
      'Szenen, Figuren, Orte, Ereignisse und ein Manuskript';
  @override
  String get courseType => 'Kurs';
  @override
  String get projectTypeCourseAbout =>
      'Lektionen, Aufgaben, Themen und Materialien';
  @override
  String get researchType => 'Forschung';
  @override
  String get projectTypeResearchAbout =>
      'Fragen, Quellen, Experimente und Entwürfe';
  @override
  String get thesisType => 'Abschlussarbeit';
  @override
  String get projectTypeThesisAbout =>
      'Fragen, Quellen, Experimente und ein Manuskript';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Entscheidungen, Versionen, Arbeiten und Probleme';
  @override
  String get softwareBody => 'Was das Programm tut, und für wen.';
  @override
  String get softwareDecision => 'Entscheidung';
  @override
  String get softwareDecisions => 'Entscheidungen';
  @override
  String get softwareVersions => 'Versionen';
  @override
  String get softwareWork => 'Arbeit';
  @override
  String get softwareWorks => 'Arbeiten';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Probleme';
  @override
  String get softwareTaken => 'Getroffen am';
  @override
  String get softwareWhy => 'Warum';
  @override
  String get softwareProposed => 'Vorgeschlagen';
  @override
  String get softwareInForce => 'In Kraft';
  @override
  String get softwareSuperseded => 'Überholt';
  @override
  String get softwareReplaces => 'Ersetzt';
  @override
  String get softwareReleaseDay => 'Erscheinungstag';
  @override
  String get softwarePlanned => 'Geplant';
  @override
  String get softwareReleased => 'Erschienen';
  @override
  String get softwareSeverity => 'Schwere';
  @override
  String get softwareSevere => 'Schwer';
  @override
  String get softwareMedium => 'Mittel';
  @override
  String get softwareMinor => 'Leicht';
  @override
  String get softwareOpen => 'Offen';
  @override
  String get softwareSolved => 'Gelöst';
  @override
  String get softwareRejected => 'Verworfene Alternativen';
  @override
  String get softwareNews => 'Neuerungen';
  @override
  String get softwareRepeat => 'Wie es sich wiederholen lässt';
  @override
  String get softwareCause => 'Ursache';
  @override
  String get softwareOpenProblems => 'Offene Probleme';
  @override
  String get softwareDecided => 'Geltende Entscheidungen';
  @override
  String get softwareUnexplained => 'Entscheidungen ohne Begründung';
  @override
  String get researchBody => 'Was du herausfinden willst, und warum.';
  @override
  String get researchQuestions => 'Fragen';
  @override
  String get researchSource => 'Quelle';
  @override
  String get researchSources => 'Quellen';
  @override
  String get researchExperiment => 'Experiment';
  @override
  String get researchExperiments => 'Experimente';
  @override
  String get researchDraft => 'Entwurf';
  @override
  String get researchDrafts => 'Entwürfe';
  @override
  String get researchOpen => 'Offen';
  @override
  String get researchPartly => 'Teilweise';
  @override
  String get researchSettled => 'Geklärt';
  @override
  String get researchAnswer => 'Antwort bisher';
  @override
  String get researchAgainst => 'Widerspricht';
  @override
  String get researchToRead => 'Zu lesen';
  @override
  String get researchRead => 'Gelesen';
  @override
  String get researchStart => 'Beginn';
  @override
  String get researchEnd => 'Ende';
  @override
  String get researchToPrepare => 'Vorzubereiten';
  @override
  String get researchConcluded => 'Abgeschlossen';
  @override
  String get researchResult => 'Ergebnis';
  @override
  String get researchCited => 'Zitierte Quellen';
  @override
  String get researchToWrite => 'Zu schreiben';
  @override
  String get researchWriting => 'Im Schreiben';
  @override
  String get researchRevising => 'In Überarbeitung';
  @override
  String get researchFinished => 'Fertig';
  @override
  String get researchMethod => 'Methode';
  @override
  String get researchObservations => 'Beobachtungen';
  @override
  String get researchUnderWay => 'Laufende Experimente';
  @override
  String get researchOpposing => 'Widersprechende Quellen';
  @override
  String get researchUnasked => 'Experimente ohne Frage';
  @override
  String get courseBody => 'Worum es im Kurs geht.';
  @override
  String get courseProgress => 'Fortschritt';
  @override
  String get courseNext => 'Nächste Aufgaben';
  @override
  String get courseReview => 'Zu wiederholen';
  @override
  String get courseLesson => 'Lektion';
  @override
  String get courseLessons => 'Lektionen';
  @override
  String get courseAssignment => 'Aufgabe';
  @override
  String get courseAssignments => 'Aufgaben';
  @override
  String get courseTopic => 'Thema';
  @override
  String get courseTopics => 'Themen';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Materialien';
  @override
  String get courseDue => 'Fällig';
  @override
  String get courseToAttend => 'Offen';
  @override
  String get courseAttended => 'Besucht';
  @override
  String get courseReviewed => 'Wiederholt';
  @override
  String get courseDoing => 'In Arbeit';
  @override
  String get courseHandedIn => 'Abgegeben';
  @override
  String get courseGrade => 'Note';
  @override
  String get courseUnderstood => 'Verstanden';
  @override
  String get courseNo => 'Nein';
  @override
  String get coursePartly => 'Teilweise';
  @override
  String get courseYes => 'Ja';
  @override
  String get courseNeeds => 'Setzt voraus';
  @override
  String get projectTypeOwnAbout => 'Aus deinen eigenen Vorlagen';
  @override
  String get projectWillCreate => 'Das wird erstellt';
  @override
  String projectWordsOf(int words, int goal) => '$words von $goal Wörtern';
  @override
  String get projectsEmpty => 'Noch keine Projekte';
  @override
  String get projectsEmptyHint =>
      'Ein Projekt hält die Notizen einer Arbeit zusammen: einen Roman mit '
      'seinen Szenen, Figuren und Orten';
  @override
  String get projectsFolderTitle => 'Ordner für Projekte';
  @override
  String get projectsFolderSubtitle => 'Neue Projekte';
  @override
  String sheetNoTemplate(String kind) =>
      'Der Projekttyp hat keine Vorlage für „$kind“';
  @override
  String get sheetBrokenTemplate =>
      'Die Felder dieser Art von Notiz lassen sich aus ihrer Vorlage nicht '
      'lesen';
  @override
  String get sheetOpenTemplate => 'Vorlage öffnen';
  @override
  String get manuscriptColumns => 'Spalten';
  @override
  String get manuscriptList => 'Liste';
  @override
  String get manuscriptOrder => 'Sortieren nach';
  @override
  String get manuscriptGroup => 'Gruppieren nach';
  @override
  String get manuscriptNoGroup => 'Keine Gruppen';
  @override
  String get manuscriptChapter => 'Kapitel';
  @override
  String get manuscriptWords => 'Wörter';
  @override
  String get manuscriptAddChapter => 'Kapitel hinzufügen';
  @override
  String get manuscriptChapterHint => 'Titel des Kapitels';
  @override
  String get manuscriptDeleteChapter => 'Kapitel löschen';
  @override
  String get manuscriptTakeOut => 'Aus dem Buch nehmen';
  @override
  String get manuscriptNotPlaced => 'Nicht eingeordnet';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notizen des Projekts, die kein Kapitel nennt';
  @override
  String get showManuscriptTooltip => 'Manuskript zeigen';
  @override
  String get whiteboardFromProject => 'Aus dem Projekt';
  @override
  String get whiteboardOnlyAbsent => 'Nur was hier fehlt';
  @override
  String get whiteboardTurnInto => 'Umwandeln in';
  @override
  String get whiteboardPlainNote => 'Einfache Notiz';
  @override
  String get whiteboardLayOutScenes => 'Nach Kapiteln anordnen';
  @override
  String get overviewLast => 'Hier weitermachen';
  @override
  String get overviewChecks => 'Zu klären';
  @override
  String get overviewCustomise => 'Anpassen';
  @override
  String get overviewAddPanel => 'Feld hinzufügen';
  @override
  String get overviewFromNotes => 'Aus den Notizen des Projekts';
  @override
  String get overviewFromScratch => 'Von Grund auf';
  @override
  String get overviewOwnView => 'Eigene Ansicht';
  @override
  String get overviewOwnText => 'Ein Text';
  @override
  String get overviewPresent => 'Schon vorhanden';
  @override
  String get overviewStandard => 'Zurück zur Standardübersicht';
  @override
  String get overviewHalf => 'Halbe Breite';
  @override
  String get overviewFull => 'Ganze Breite';
  @override
  String get viewEdit => 'Ansicht bearbeiten';
  @override
  String get viewInsert => 'Ansicht der Notizen';
  @override
  String get viewHow => 'Wie sie gezeigt werden';
  @override
  String get viewParts => 'Fertige Teile';
  @override
  String get viewCounts => 'Anzahlen';
  @override
  String get viewHintTable => 'Eine Zeile je Notiz, eine Spalte je Eigenschaft';
  @override
  String get viewHintCards =>
      'Eine Karte je Notiz, mit ihrem Bild, wenn sie eines hat';
  @override
  String get viewHintColumns =>
      'Eine Tafel: Eine in eine andere Spalte gezogene Karte ändert ihre Notiz';
  @override
  String get viewHintCounts => 'Wie viele Notizen jeden Wert haben';
  @override
  String get viewHintProgress =>
      'Die geschriebenen Wörter im Vergleich zum Ziel';
  @override
  String get viewHintProjects => 'Die Projekte, die dazugehören';
  @override
  String get viewHintChapters => 'Die Kapitel mit ihren Wörtern';
  @override
  String get viewHintTimeline =>
      'Was geschieht, in der Reihenfolge, in der es geschieht';
  @override
  String get viewHintChecks => 'Was noch zu klären ist';
  @override
  String get viewWhich => 'Welche Notizen';
  @override
  String get viewWhichHint =>
      'Eine Art oder mehrere; ohne Auswahl Notizen aller Arten';
  @override
  String get viewAddCondition => 'Bedingung hinzufügen';
  @override
  String get viewIs => 'ist';
  @override
  String get viewIsNot => 'ist nicht';
  @override
  String get viewHas => 'ist vorhanden';
  @override
  String get viewLacks => 'fehlt';
  @override
  String get viewRest => 'Weitere Suchwörter';
  @override
  String get viewRestHint =>
      'Wie im Suchfeld: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Wo gesucht wird';
  @override
  String get viewHere => 'Dieses Projekt';
  @override
  String get viewEverywhere => 'Die ganze Bibliothek';
  @override
  String get viewSees => 'Was von jeder Notiz gezeigt wird';
  @override
  String get viewSeesHint => 'In dieser Reihenfolge; zum Verschieben ziehen';
  @override
  String get viewOrder => 'Gruppieren und ordnen';
  @override
  String get viewNoGroup => 'Keine Gruppen';
  @override
  String get viewNoSort => 'Wie die Suche sie findet';
  @override
  String get viewMost => 'Höchstens';
  @override
  String get viewGroupHint => 'Eine Überschrift, Spalte oder Anzahl je Wert';
  @override
  String get viewShowText => 'Text in der Notiz zeigen';
  @override
  String get viewFix => 'Mit dem Editor beheben';
  @override
  String get formatPanelNoView =>
      'Außerhalb einer Bibliothek gibt es keine Notizen zu zeigen';
  @override
  String get viewNoProject => 'Diese Notiz gehört zu keinem Projekt.';
  @override
  String get projectTypesTitle => 'Projekttypen';
  @override
  String get projectTypesAbout =>
      'Schon geschriebene Notizen werden nicht umgeschrieben: Eine hier '
      'entfernte Eigenschaft bleibt in ihnen.';
  @override
  String get projectOverview => 'Übersicht';
  @override
  String get typeOverviewAbout =>
      'Jedes neue Projekt dieses Typs beginnt mit diesen Feldern. Vorhandene '
      'Projekte bleiben, wie sie sind.';
  @override
  String get typeOverviewNotesOf => 'Mit den Notizen von';
  @override
  String get kindNewAbout =>
      'Eine Notizart hat eigene Eigenschaften, wie eine Szene ihren Status '
      'hat. Sie fügen sie danach hinzu.';
  @override
  String get kindOne => 'Eine heißt';
  @override
  String get kindOneHint => 'Der Name der Schaltfläche, die eine anlegt.';
  @override
  String get kindMany => 'Mehrere heißen';
  @override
  String get kindManyHint => 'Der Name ihres Ordners und ihres Feldes.';
  @override
  String get kindInOverview => 'In der Übersicht anzeigen';
  @override
  String get kindInOverviewHint => 'Ein Feld in neuen Projekten dieses Typs.';
  @override
  String get kindInProjects => 'Auch in den vorhandenen Projekten';
  @override
  String get kindInProjectsHint => 'Das Feld kommt ans Ende ihrer Übersicht.';
  @override
  String get fieldNameHint => 'Was Sie auf dem Blatt der Notiz lesen.';
  @override
  String get fieldTextHint => 'Ein paar Worte, wie Sie sie schreiben.';
  @override
  String get fieldNumberHint => 'Eine Zahl, zum Vergleichen und Sortieren.';
  @override
  String get fieldDateHint => 'Ein Tag des Kalenders.';
  @override
  String get fieldStoryDateHint =>
      'Ein Tag der Geschichte, in ihrem eigenen Kalender.';
  @override
  String get fieldBooleanHint =>
      'Ja oder nein, mit einem Kästchen zum Abhaken.';
  @override
  String get fieldPictureHint =>
      'Ein Bild der Bibliothek, auf dem Blatt gezeigt.';
  @override
  String get fieldFileHint =>
      'Eine Datei der Bibliothek, vom Blatt aus zu öffnen.';
  @override
  String get fieldChoiceHint =>
      'Für einen Status, eine Rolle, eine Priorität: immer gleiche Werte, zum '
      'Zählen und für Spalten.';
  @override
  String get fieldLinkHint => 'Eine andere Notiz, einen Druck entfernt.';
  @override
  String get fieldLinksHint => 'Mehrere Notizen, jede einen Druck entfernt.';
  @override
  String get fieldChoicesHint =>
      'Spalten und Zählungen folgen dieser Reihenfolge.';
  @override
  String get fieldChoiceAdd => 'Wert hinzufügen';
  @override
  String get fieldListHint => 'Neben dem Titel, in der Liste der Notizen.';
  @override
  String get fieldTimelineHint =>
      'Auf der Karte ihres Tages: Es braucht ein Datum.';
  @override
  String get fieldWhiteboardHint =>
      'Unter dem Titel, wenn die Notiz auf einem Whiteboard ist.';
  @override
  String get fieldSheetHint =>
      'Auf dem Blatt der Notiz ist sie immer zu sehen.';
  @override
  String get fieldExample => 'So sieht es in der Notiz aus';
  @override
  String get fieldWritten => 'So steht es in der Notiz';
  @override
  String get typeIntro => 'Was ist ein Projekttyp?';
  @override
  String get typeIntroOverview =>
      'Die Felder, mit denen sich ein neues Projekt öffnet.';
  @override
  String get typeIntroKinds => 'Notizarten';
  @override
  String get typeIntroKindsHint =>
      'Szenen, Figuren, Orte: die, die Sie brauchen.';
  @override
  String get typeIntroFieldsHint =>
      'Was Sie zu jeder festhalten und wo es erscheint.';
  @override
  String get guideOpen => 'Anleitung öffnen';
  @override
  String get projectKindAdd => 'Notizart hinzufügen';
  @override
  String get projectTypeNews => 'Neu im Typ der App';
  @override
  String get projectTypeNewsAbout =>
      'Dieser Typ ist eine Kopie. Das Angehakte wird hinzugefügt, sonst ändert '
      'sich nichts.';
  @override
  String get fieldStoryDate => 'Datum der Geschichte';
  @override
  String get fieldPicture => 'Bild';
  @override
  String get fieldFile => 'Datei';
  @override
  String get fileFromDevice => 'Von diesem Gerät…';
  @override
  String get fieldChoice => 'Auswahl';
  @override
  String get fieldLink => 'Link zu einer Notiz';
  @override
  String get fieldLinks => 'Links zu Notizen';
  @override
  String get fieldChoices => 'Werte, einer pro Zeile';
  @override
  String get fieldLinkAny => 'Jede Notiz';
  @override
  String get fieldShownIn => 'Auch angezeigt in';
  @override
  String get fieldRenameNotes => 'Auch in den Notizen umbenennen?';
  @override
  String get projectPartOf => 'Teil von';
  @override
  String get overviewMisplaced =>
      'Teil von sich selbst oder von einem Projekt, das es nicht gibt';
  @override
  String get overviewLoose => 'Notizen in keinem Kapitel';
  @override
  String get overviewAlone => 'Figuren in keiner Szene';
  @override
  String get manuscriptSceneTitles => 'Notiztitel';
  @override
  String get manuscriptGone => 'Notizen, die es nicht mehr gibt';
  @override
  String get storyRealCalendar => 'Realer Kalender';
  @override
  String get storyNewCalendar => 'Neuer Kalender';
  @override
  String get storyMainCalendar => 'Hauptkalender';
  @override
  String get storyMakeMain => 'Zum Hauptkalender machen';
  @override
  String get storyOtherCalendar =>
      'Eine Art, ein Datum zu lesen und einzugeben: Die Notizen behalten das '
      'des Hauptkalenders.';
  @override
  String get storyMonths => 'Monate';
  @override
  String get storyAddMonth => 'Monat hinzufügen';
  @override
  String get storyMonthBroken => 'Anzahl der Tage fehlt';
  @override
  String get storyDays => 'Tage';
  @override
  String get storyLeapDays => 'Schalttage';
  @override
  String get storyLeapEvery => 'Alle wie viele Jahre';
  @override
  String get storyWeek => 'Wochentage';
  @override
  String get storyEra => 'Nach dem Jahr';
  @override
  String get storyEraBefore => 'Vor dem ersten Jahr';
  @override
  String get storyFirstDay => 'Sein erster Tag fällt auf';
  @override
  String get storySharedDay => 'Einen gemeinsamen Tag angeben';
  @override
  String get storySameDays => 'Dieselben Tage in beiden';
  @override
  String get storyTime => 'Uhrzeit';
  @override
  String get storyOutside => 'Daten, die es im Kalender nicht gibt';
  @override
  String get storyDatesMoved =>
      'Diese Daten würden einen anderen Tag bezeichnen';
  @override
  String get storyDatesLeave => 'Daten lassen';
  @override
  String get storyDatesMove => 'Daten verschieben';
  @override
  String get timelineTitle => 'Zeitachse';
  @override
  String get timelineChronology => 'Chronologie';
  @override
  String get timelinePlot => 'Handlung';
  @override
  String get timelineCompact => 'Kompakt';
  @override
  String get timelineToScale => 'Maßstäblich';
  @override
  String get timelineOutOfOrder => 'Außer der Reihe erzählt';
  @override
  String get timelineNoDate => 'Ohne Datum';
  @override
  String get timelineAbout =>
      'Gib einer Notiz ein Datum, und sie steht hier, in der Reihenfolge des '
      'Geschehens.';
  @override
  String get timelineChanged =>
      'Nicht ausgeführt: Die Notiz hat sich geändert. Versuche es erneut.';
  @override
  String get timelineBoth => 'Chronologie und Handlung';
  @override
  String get timelinePresent => 'Anwesend';
  @override
  String get timelineTwice => 'In zwei Szenen zugleich';
  @override
  String get timelineSetTime => 'Uhrzeit festlegen';
  @override
  String get timelineRows => 'Zeilen…';
  @override
  String get timelineAllRows => 'Alle';
  @override
  String get novelUntil => 'Bis';
  @override
  String get novelWhen => 'Wann';
  @override
  String get novelPov => 'Perspektive';
  @override
  String get novelStatus => 'Status';
  @override
  String get novelPortrait => 'Porträt';
  @override
  String get novelRole => 'Rolle';
  @override
  String get novelAge => 'Alter';
  @override
  String get novelBorn => 'Geboren';
  @override
  String get novelHome => 'Lebt in';
  @override
  String get novelWants => 'Will';
  @override
  String get novelFears => 'Fürchtet';
  @override
  String get novelTies => 'Beziehungen';
  @override
  String get novelPicture => 'Bild';
  @override
  String get novelIdea => 'Idee';
  @override
  String get novelDraft => 'Entwurf';
  @override
  String get novelRevision => 'Überarbeitung';
  @override
  String get novelDone => 'Fertig';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Verbündeter';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Sprechweise';
  @override
  String get novelChanges => 'Was sich ändert';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name“ braucht darunter eigene Einstellungen, etwa label: Name';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'unbekannte Feldart „$name“; die Arten sind: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'unbekannte Einstellung „$name“; ein Feld hat: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: braucht eine Liste, etwa [a, b]';
  @override
  String get newWhiteboardHere => 'Neues Whiteboard hier';
  @override
  String get newWhiteboardTitle => 'Neues Whiteboard';
  @override
  String get newWhiteboardDefault => 'Mein Whiteboard';
  @override
  String get whiteboardChangedSize => 'Größe geändert';
  @override
  String get whiteboardChangedText => 'Text geändert';
  @override
  String get whiteboardChangedColor => 'Farbe geändert';
  @override
  String get whiteboardChangedName => 'Umbenannt';
  @override
  String get whiteboardChangedFile => 'Andere Datei';
  @override
  String get whiteboardChangedPart => 'Anderer Teil der Datei';
  @override
  String get whiteboardChangedAddress => 'Andere Adresse';
  @override
  String get whiteboardChangedBackground => 'Hintergrund geändert';
  @override
  String get whiteboardChangedKind => 'Andere Art von Karte';
  @override
  String get whiteboardChangedOther => 'Andere Angaben geändert';
  @override
  String get whiteboardChangedLabel => 'Beschriftung geändert';
  @override
  String get whiteboardChangedCards => 'Zwischen anderen Karten';
  @override
  String get whiteboardChangedEnds => 'Seiten oder Enden geändert';
  @override
  String get whiteboardEmpty => 'Dieses Whiteboard ist leer.';
  @override
  String get whiteboardUnreadable =>
      'Dieses Whiteboard konnte nicht gelesen werden.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: Ein Text wurde an zwei Stellen geändert. Beide bleiben '
      'erhalten, nebeneinander.';
  @override
  String get whiteboardChangedOnDisk =>
      'Ein anderes Programm hat dieses Whiteboard geändert. Jene Version ist '
      'im Verlauf aufbewahrt.';
  @override
  String get whiteboardSaveFailed =>
      'Dieses Whiteboard konnte nicht gespeichert werden. Niman versucht es '
      'erneut.';
  @override
  String get whiteboardGone =>
      'Dieses Whiteboard ist nicht mehr auf dem Datenträger. Sein Inhalt '
      'bleibt hier erhalten.';
  @override
  String get whiteboardSaveAgain => 'Erneut speichern';
  @override
  String get whiteboardAddText => 'Textkarte hinzufügen';
  @override
  String get whiteboardFit => 'An den Bildschirm anpassen';
  @override
  String get whiteboardCards => 'Karten';
  @override
  String get whiteboardArrows => 'Pfeile';
  @override
  String get whiteboardTurnUndoNotice =>
      'Die Karte ist wieder Text; die Notiz bleibt in der Bibliothek.';
  @override
  String get whiteboardIdTwice =>
      'Nicht geändert: Eine andere Karte oder ein anderer Pfeil in '
      'der Datei hat dieselbe ID.';
  @override
  String get whiteboardOutsideGroups => 'Außerhalb der Gruppen';
  @override
  String get whiteboardNoteMissing => 'Notiz nicht gefunden';
  @override
  String get whiteboardLookFor => 'Suchen';
  @override
  String whiteboardInGroup(String group) => 'In $group';
  @override
  String whiteboardArrowTo(String names) => 'Pfeil zu $names';
  @override
  String whiteboardArrowFrom(String names) => 'Pfeil von $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Pfeil in beide Richtungen mit $names';
  @override
  String whiteboardArrowLine(String names) => 'Linie zu $names';
  @override
  String get whiteboardConnectCard => 'Mit einer anderen Karte verbinden';
  @override
  String get whiteboardMoveToGroup => 'In eine andere Gruppe verschieben';
  @override
  String get whiteboardAddToGroup => 'Hier eine Karte hinzufügen';
  @override
  String get whiteboardAddHere => 'In der Bildschirmmitte hinzufügen';
  @override
  String get whiteboardAddLibraryNote => 'Notiz oder Datei der Bibliothek';
  @override
  String get whiteboardAddSystemFile => 'Bild oder Datei';
  @override
  String get whiteboardAddFromLibrary => 'Notiz oder Datei hinzufügen';
  @override
  String get whiteboardFindFile => 'Notizen und Dateien suchen';
  @override
  String get whiteboardAlreadyHere => 'Schon auf diesem Whiteboard';
  @override
  String get whiteboardEditText => 'Text bearbeiten';
  @override
  String get whiteboardFileMissing => 'Datei nicht gefunden';
  @override
  String get whiteboardKindText => 'Text';
  @override
  String get whiteboardKindNote => 'Notiz';
  @override
  String get whiteboardKindPicture => 'Bild';
  @override
  String get whiteboardKindBook => 'Buch';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Comic';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Whiteboard';
  @override
  String get whiteboardKindFile => 'Datei';
  @override
  String get whiteboardKindPage => 'Webseite';
  @override
  String get whiteboardKindGroup => 'Gruppe';
  @override
  String get whiteboardKindOther => 'Karte';
  @override
  String get whiteboardEmptyText => 'Leerer Text';
  @override
  String get whiteboardUnnamedGroup => 'Gruppe ohne Namen';
  @override
  String get whiteboardOpenAddressTitle => 'Mit einer anderen App öffnen?';
  @override
  String get whiteboardOpenAddressBody =>
      'Diese Adresse ist keine Webseite. Eine andere App öffnet sie:';
  @override
  String get whiteboardConnectPrompt => 'Tippe auf die Karte, zu der er führt';
  @override
  String get whiteboardAddCard => 'Hinzufügen';
  @override
  String get whiteboardGroupName => 'Name der Gruppe';
  @override
  String get whiteboardArrowLabel => 'Beschriftung des Pfeils';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Pfeil von „$from“ zu „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Spitze am Anfang';
  @override
  String get whiteboardArrowHeadEnd => 'Spitze am Ende';
  @override
  String get whiteboardConnect => 'Verbinden';
  @override
  String whiteboardConnectFrom(String name) => 'Von „$name“';
  @override
  String get whiteboardBringToFront => 'In den Vordergrund';
  @override
  String get whiteboardSendToBack => 'In den Hintergrund';
  @override
  String get whiteboardTurnIntoNote => 'In eine Notiz umwandeln';
  @override
  String get whiteboardCopyCards => 'Karten kopieren';
  @override
  String get whiteboardPaste => 'Einfügen';
  @override
  String get whiteboardColorCyan => 'Cyan';
  @override
  String get whiteboardChooseText => 'Text auswählen';
  @override
  String whiteboardTextsTwice(int count) => 'Doppelt behaltene Texte: $count';
  @override
  String whiteboardChosen(int count) => 'Ausgewählt: $count';
  @override
  String get whiteboardFirstText => 'Erster Text';
  @override
  String get whiteboardSecondText => 'Zweiter Text';
  @override
  String get whiteboardMergedAlready => 'Bereits zusammengeführt';
  @override
  String get whiteboardFromElsewhere => 'Von anderswo';
  @override
  String get whiteboardExportPdf => 'Als PDF exportieren';
  @override
  String get whiteboardZoomTo100 => 'Zoom auf 100 %';
  @override
  String get whiteboardNameNewNote => 'Name der Notiz';
  @override
  String get whiteboardWebAddress => 'Adresse der Seite';
  @override
  String get whiteboardSelectionLabel => 'Was ausgewählt ist';
  @override
  String get kanbanColumnTodo => 'Zu erledigen';
  @override
  String get kanbanColumnDoing => 'In Arbeit';
  @override
  String get kanbanColumnDone => 'Erledigt';
  @override
  String get showKanbanTooltip => 'Board zeigen';
  @override
  String get kanbanAddCard => 'Karte hinzufügen';
  @override
  String get kanbanAddColumn => 'Spalte hinzufügen';
  @override
  String get kanbanCardHint => 'Kartentitel';
  @override
  String get kanbanColumnHint => 'Spaltenname';
  @override
  String get kanbanCardActions => 'Kartenaktionen';
  @override
  String get kanbanColumnActions => 'Spaltenaktionen';
  @override
  String get kanbanDeleteColumn => 'Spalte löschen';
  @override
  String get kanbanMoveLeft => 'Nach links verschieben';
  @override
  String get kanbanMoveRight => 'Nach rechts verschieben';
  @override
  String get kanbanMoveUp => 'Nach oben verschieben';
  @override
  String get kanbanMoveDown => 'Nach unten verschieben';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Karte $position von $total, Spalte $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Verschoben nach $column, Position $position von $total';
  @override
  String get kanbanMoveTo => 'Verschieben nach…';
  @override
  String get kanbanLongPressHint =>
      'Karte lange drücken, um sie zu verschieben';
  @override
  String get kanbanEmptyColumn => 'Keine Karten in dieser Spalte';
  @override
  String get kanbanEditCard => 'Karte bearbeiten';
  @override
  String get kanbanSetLimit => 'Kartenlimit festlegen…';
  @override
  String get kanbanClearLimit => 'Limit entfernen';
  @override
  String get kanbanLimitHint => 'Höchstzahl der Karten in der Spalte';
  @override
  String get kanbanCollapseColumn => 'Spalte einklappen';
  @override
  String get kanbanExpandColumn => 'Spalte ausklappen';
  @override
  String get kanbanUnsorted => 'Ohne Spalte';
  @override
  String get kanbanQueryNoColumns =>
      'Füge dem Frontmatter eine Liste columns: hinzu, um die Spalten des '
      'Boards festzulegen.';
  @override
  String kanbanQueryEmpty(String tag) => 'Noch keine Notiz mit dem Tag #$tag';
  @override
  String taskLinkOpenTooltip(String path) => '$path öffnen';
  @override
  String get tasksForNoteTitle => 'Aufgaben zu dieser Notiz';
  @override
  String get tasksForNoteEmpty => 'Keine Aufgabe verlinkt auf diese Notiz';
  @override
  String get tasksForNoteNew => 'Neue Aufgabe';
  @override
  String get tasksForNoteNewHere => 'Neue Aufgabe zu dieser Notiz';
  @override
  String get moveToTasks => 'In Aufgaben verschieben';
  @override
  String get moveToTasksConfirm => 'Verschieben';
  @override
  String get movedToTasksOne => 'In Aufgaben verschoben';
  @override
  String movedToTasks(int n) => '$n in Aufgaben verschoben';
  @override
  String get moveToTasksHasSubItems =>
      'Hat Unterpunkte — zuerst diese verschieben';
  @override
  String get moveToTasksNeedsItem =>
      'Den Cursor auf einen Punkt mit Kontrollkästchen setzen';
  @override
  String get moveToTasksSubtitle =>
      'Macht Punkte mit Kontrollkästchen zu '
      'Aufgaben und nimmt sie aus der Notiz';
  @override
  String get todoBlockTitle => 'Aufgaben';
  @override
  String get todoBlockLinkedHere => 'hier verknüpft';
  @override
  String todoBlockLinkedTo(String note) => 'mit $note verknüpft';
  @override
  String todoBlockProject(String name) => 'Projekt $name';
  @override
  String todoBlockContext(String name) => 'Kontext $name';
  @override
  String todoBlockTag(String name) => 'Tag $name';
  @override
  String viewNot(String what) => 'nicht $what';
  @override
  String viewWith(String what) => 'mit „$what“';
  @override
  String viewWithout(String what) => 'ohne „$what“';
  @override
  String get todoBlockDueOverdue => 'überfällig';
  @override
  String get todoBlockDueToday => 'heute fällig';
  @override
  String todoBlockDueWithin(int days) => 'fällig innerhalb von $days Tagen';
  @override
  String todoBlockDueOn(String date) => 'fällig $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'fällig von $from bis $to';
  @override
  String todoBlockPriority(String range) => 'Priorität $range';
  @override
  String get todoBlockDoneOnly => 'erledigt';
  @override
  String get todoBlockOpenAndDone => 'offen und erledigt';
  @override
  String get todoBlockSortPriority => 'nach Priorität';
  @override
  String get todoBlockSortFile => 'in Dateireihenfolge';
  @override
  String todoBlockUnknownKey(String key) => 'Unbekannter Schlüssel $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Unbekannter Schlüssel $key — meinten Sie $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '„$value“ ist für $key nicht lesbar. Erwartet: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key braucht einen Wert';
  @override
  String get todoBlockNoColon => 'Erwartet „Schlüssel: Wert“';
  @override
  String todoBlockRepeatedKey(String key) => '$key ist doppelt angegeben';
  @override
  String todoBlockLine(int n) => 'Zeile $n des Blocks';
  @override
  String todoBlockNoNote(String name) => 'Keine Notiz passt zu $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Mehrere Notizen passen zu $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'jeden Tag' : 'alle $n Tage';
  @override
  String recurWeeks(int n) => n == 1 ? 'jede Woche' : 'alle $n Wochen';
  @override
  String recurMonths(int n) => n == 1 ? 'jeden Monat' : 'alle $n Monate';
  @override
  String recurYears(int n) => n == 1 ? 'jedes Jahr' : 'alle $n Jahre';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'jeden Werktag' : 'alle $n Werktage';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule am $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'letzten'][i];
    return '$rule am $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule ab Fälligkeitsdatum';
  @override
  String get todoRepeat => 'Wiederholen';
  @override
  String get todoRepeatNever => 'Nie';
  @override
  String get todoRepeatCustom => 'Benutzerdefiniert…';
  @override
  String get recurEvery => 'Alle';
  @override
  String get recurUnitDays => 'Tage';
  @override
  String get recurUnitWeeks => 'Wochen';
  @override
  String get recurUnitMonths => 'Monate';
  @override
  String get recurUnitYears => 'Jahre';
  @override
  String get recurFromDueDate => 'Ab Fälligkeitsdatum';
  @override
  String get recurFromCompletion => 'Ab Erledigung';

  @override
  String get settingsSectionDictionaries => 'Wörterbücher';

  @override
  String get dictionariesIntro =>
      'Bedeutungen werden in Wörterbüchern nachgeschlagen, die auf diesem '
      'Gerät liegen, eines pro Sprache. Ein Nachschlagen geht nie ins Netz.';

  @override
  String get dictionariesInstalled => 'Installiert';

  @override
  String get dictionariesDownload => 'Wörterbuch herunterladen';

  @override
  String get dictionariesSearchHint => 'Sprache suchen';

  @override
  String get dictionariesNoneInstalled => 'Noch kein Wörterbuch installiert.';

  @override
  String get dictionariesUnavailable =>
      'Noch sind keine Wörterbücher zum Herunterladen verfügbar.';

  @override
  String get dictionariesNoMatch => 'Keine Sprache passt zur Suche.';

  @override
  String get dictionariesAllInstalled =>
      'Alle verfügbaren Wörterbücher sind installiert.';

  @override
  String dictionaryDefinitions(String language) => 'Definitionen: $language';

  @override
  String dictionaryServes(String languages) => 'Für $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Wörterbuch $language löschen?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Das gibt $size frei. Es lässt sich erneut herunterladen.';

  @override
  String get dictionaryUnpacking => 'Wird entpackt…';

  @override
  String dictionaryIndexing(int percent) => 'Index wird erstellt… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Nicht verwendbar: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Das Wörterbuch $language konnte nicht gelöscht werden: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Sprache eines PDFs';

  @override
  String get dictionaryPdfLanguageNote =>
      'Ein PDF gibt seine Sprache nicht an: Es gilt die erste '
      'Rechtschreibsprache der Bibliothek, bis sie im Bedeutungsfeld '
      'geändert wird. Die Wahl bleibt für diese Datei erhalten.';

  @override
  String get dictionaryNotice =>
      'Wörterbücher liegen im Datenordner der App, nicht in der Bibliothek: '
      'Sie werden nicht synchronisiert und sind keine Notizen. Der Index '
      'eines Wörterbuchs baut sich selbst neu auf, wenn er gelöscht wird.';

  @override
  String get dictionaryLicense =>
      'Texte aus Wiktionary, CC BY-SA 4.0 und GFDL, extrahiert mit '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Der Index konnte nicht erstellt werden: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Nachschlagen';

  @override
  String get lookUpSelectWord => 'Wort markieren, um es nachzuschlagen';

  @override
  String get lookUpCopy => 'Definition kopieren';

  @override
  String get lookUpAnnotate => 'Mit der Definition annotieren';

  @override
  String get lookUpLanguageTitle => 'Nachschlagen in';

  @override
  String get lookUpBack => 'Zurück zum vorherigen Eintrag';

  @override
  String lookUpFromForm(String form) => 'Von „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Von „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags von „$lemma“';

  @override
  String lookUpFormOfPlain(String lemma) => 'Form von „$lemma“';

  @override
  String get lookUpForms => 'Formen';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Auch geschrieben „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Definition auf Englisch';

  @override
  String get lookUpDidYouMean => 'Meintest du';

  @override
  String get lookUpNearby => 'Einträge in der Nähe';

  @override
  String lookUpNoDefinition(String language) => '$language · keine Definition';

  @override
  String lookUpNotFound(String language) =>
      'Das Wörterbuch $language hat keinen Eintrag dafür und keine Form, von '
      'der es sich ableiten lässt.';

  @override
  String lookUpNoPack(String language) =>
      'Auf diesem Gerät gibt es kein Wörterbuch $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Herunterladen: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'oder Sprache ändern';

  @override
  String lookUpNoPackOffered(String language) =>
      'Das Wörterbuch $language steht noch nicht zum Download bereit.';

  @override
  String lookUpUnavailable(String language) =>
      'Das Wörterbuch $language kann nicht verwendet werden.';

  @override
  String get lookUpOpenSettings => 'Wörterbücher in den Einstellungen öffnen';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'Substantiv',
    'name': 'Eigenname',
    'verb': 'Verb',
    'adj': 'Adjektiv',
    'adv': 'Adverb',
    'pron': 'Pronomen',
    'det': 'Determinativ',
    'prep': 'Präposition',
    'postp': 'Postposition',
    'conj': 'Konjunktion',
    'intj': 'Interjektion',
    'num': 'Numerale',
    'article': 'Artikel',
    'particle': 'Partikel',
    'prefix': 'Präfix',
    'suffix': 'Suffix',
    'phrase': 'Phrase',
    'proverb': 'Sprichwort',
    'abbrev': 'Abkürzung',
    'contraction': 'Kontraktion',
    'masculine': 'Maskulinum',
    'feminine': 'Femininum',
    'neuter': 'Neutrum',
    'common': 'gemeinsames Genus',
    'singular': 'Singular',
    'plural': 'Plural',
    'dual': 'Dual',
    'first-person': '1. Person',
    'second-person': '2. Person',
    'third-person': '3. Person',
    'present': 'Präsens',
    'past': 'Vergangenheit',
    'future': 'Futur',
    'imperfect': 'Imperfekt',
    'preterite': 'Präteritum',
    'participle': 'Partizip',
    'infinitive': 'Infinitiv',
    'gerund': 'Gerundium',
    'indicative': 'Indikativ',
    'subjunctive': 'Konjunktiv',
    'conditional': 'Konditional',
    'imperative': 'Imperativ',
    'comparative': 'Komparativ',
    'superlative': 'Superlativ',
    'diminutive': 'Diminutiv',
    'nominative': 'Nominativ',
    'accusative': 'Akkusativ',
    'genitive': 'Genitiv',
    'dative': 'Dativ',
    'definite': 'bestimmt',
    'indefinite': 'unbestimmt',
    'active': 'Aktiv',
    'passive': 'Passiv',
    'alternative': 'alternative Form',
  };

  @override
  String get shortcutReaderSection => 'Bücher und PDFs lesen';

  @override
  String get diagramBuilderTitleFlowchart => 'Neues Flussdiagramm';
  @override
  String get diagramBuilderTitleSequence => 'Neues Sequenzdiagramm';
  @override
  String get diagramBuilderTitlePie => 'Neues Kreisdiagramm';
  @override
  String get diagramBuilderTitleMindMap => 'Neue Mindmap';
  @override
  String get diagramBuilderEditTitleMindMap => 'Mindmap bearbeiten';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mindmap. Themen: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Thema unter diesem hinzufügen';
  @override
  String get diagramBuilderAddTopicBeside => 'Thema neben diesem hinzufügen';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Dieses Thema löschen?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Beim Löschen werden auch die Themen darunter gelöscht: $count.';
  @override
  String get diagramBuilderShapePlain => 'Ohne Umriss';
  @override
  String get diagramBuilderShapeCloud => 'Wolke';
  @override
  String get diagramBuilderShapeBang => 'Explosion';
  @override
  String get diagramBuilderTitleGantt => 'Neues Gantt-Diagramm';
  @override
  String get diagramBuilderEditTitleGantt => 'Gantt-Diagramm bearbeiten';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt-Diagramm. Aufgaben: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Füge eine Aufgabe hinzu, um das Diagramm zu sehen.';
  @override
  String get diagramBuilderAddTask => 'Aufgabe';
  @override
  String get diagramBuilderAddTaskAfter => 'Aufgabe nach dieser hinzufügen';
  @override
  String get diagramBuilderTaskStarts => 'Beginnt';
  @override
  String get diagramBuilderTaskEnds => 'Endet';
  @override
  String get diagramBuilderTaskPrevious => 'Wenn die vorige endet';
  @override
  String get diagramBuilderTaskOnDate => 'An einem Datum';
  @override
  String diagramBuilderTaskUntil(String name) => 'Bis zum Beginn von: $name';
  @override
  String get diagramBuilderTaskLasts => 'Dauert';
  @override
  String get diagramBuilderTaskHours => 'Stunden';
  @override
  String get diagramBuilderTaskMinutes => 'Minuten';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Schreib es als $format';
  @override
  String get diagramBuilderTaskProgress => 'Fortschritt';
  @override
  String get diagramBuilderTaskPlanned => 'Geplant';
  @override
  String get diagramBuilderTaskActive => 'In Arbeit';
  @override
  String get diagramBuilderTaskDone => 'Erledigt';
  @override
  String get diagramBuilderTaskCritical => 'Kritisch';
  @override
  String get diagramBuilderTaskMilestone => 'Meilenstein';
  @override
  String get diagramBuilderDaysOff => 'Freie Tage';
  @override
  String get diagramBuilderDayOff => 'Datum';
  @override
  String get diagramBuilderAxisFormat => 'Daten auf der Achse';
  @override
  String get diagramBuilderTitleTimeline => 'Neue Zeitleiste';
  @override
  String get diagramBuilderEditTitleTimeline => 'Zeitleiste bearbeiten';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Zeitleiste. Zeiträume: $periods. Ereignisse: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Füge einen Zeitraum hinzu, um die Zeitleiste zu sehen.';
  @override
  String get diagramBuilderAddPeriod => 'Zeitraum';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Diesen Zeitraum löschen?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Beim Löschen werden auch seine Ereignisse gelöscht: $count.';
  @override
  String get diagramBuilderTitleState => 'Neues Zustandsdiagramm';
  @override
  String get diagramBuilderEditTitleState => 'Zustandsdiagramm bearbeiten';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Zustandsdiagramm. Zustände: $states. Pfeile: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Füge einen Zustand hinzu, um das Diagramm zu sehen.';
  @override
  String diagramBuilderStatesTab(int count) => 'Zustände $count';
  @override
  String get diagramBuilderAddState => 'Zustand';
  @override
  String get diagramBuilderAddStateAfter => 'Zustand nach diesem hinzufügen';
  @override
  String get diagramBuilderAddStateBeside => 'Zustand neben diesem hinzufügen';
  @override
  String get diagramBuilderShapeStart => 'Start';
  @override
  String get diagramBuilderShapeEnd => 'Ende';
  @override
  String get diagramBuilderShapeFork => 'Gabelung oder Zusammenführung';
  @override
  String get diagramBuilderNoStates =>
      'Noch keine Zustände. Füge unten einen hinzu.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Noch keine Pfeile. Verbinde zwei Zustände mit Pfeil.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Diesen Zustand löschen?';
  @override
  String diagramBuilderGroupStates(int count) => 'Zustände darin: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Noch keine Gruppen. Eine Gruppe ist ein Zustand, der andere enthält.';
  @override
  String diagramBuilderNoteOn(String name) => 'Notiz zu: $name';
  @override
  String get diagramBuilderClose => 'Schließen';
  @override
  String get diagramBuilderInsert => 'Einfügen';
  @override
  String get diagramBuilderDiscardTitle => 'Dieses Diagramm verwerfen?';
  @override
  String get diagramBuilderDiscardBody =>
      'Was du hier erstellt hast, ist noch nicht in der Notiz.';
  @override
  String get diagramBuilderDiscard => 'Verwerfen';
  @override
  String get diagramBuilderKeepEditing => 'Weiter bearbeiten';
  @override
  String get diagramBuilderPreviewCaption =>
      'Von Niman gezeichnet, so wie es in der Notiz erscheint';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-Text';
  @override
  String get diagramBuilderFit => 'An Ansicht anpassen';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Flussdiagramm. Schritte: $steps. Pfeile: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sequenzdiagramm. Teilnehmer: $participants. Nachrichten und Notizen: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Kreisdiagramm. Segmente: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Füge einen Schritt hinzu, um das Flussdiagramm zu sehen.';
  @override
  String get diagramBuilderEmptySequence =>
      'Füge einen Teilnehmer hinzu, um das Diagramm zu sehen.';
  @override
  String get diagramBuilderEmptyPie =>
      'Füge ein Segment mit einem Wert über null hinzu, um das Diagramm zu '
      'sehen.';
  @override
  String get diagramBuilderCannotDraw => 'Das lässt sich noch nicht zeichnen.';
  @override
  String get diagramBuilderMore => 'Weitere Aktionen';
  @override
  String get diagramBuilderDragHandle => 'Zum Umsortieren ziehen';
  @override
  String get diagramBuilderLabel => 'Beschriftung';
  @override
  String get diagramBuilderText => 'Text';
  @override
  String get diagramBuilderFrom => 'Von';
  @override
  String get diagramBuilderTo => 'Nach';
  @override
  String get diagramBuilderTitle => 'Titel';
  @override
  String get diagramBuilderShowValues => 'Werte anzeigen';
  @override
  String get diagramBuilderSlices => 'Segmente';
  @override
  String diagramBuilderTotal(String total) => 'Insgesamt $total';
  @override
  String get diagramBuilderAddSlice => 'Segment';
  @override
  String get diagramBuilderValue => 'Wert';
  @override
  String get diagramBuilderValueDown => 'Wert verringern';
  @override
  String get diagramBuilderValueUp => 'Wert erhöhen';
  @override
  String get diagramBuilderValueInvalid => 'Gib eine Zahl über null ein';
  @override
  String get diagramBuilderDirection => 'Richtung';
  @override
  String get diagramBuilderDirectionDown => 'Nach unten';
  @override
  String get diagramBuilderDirectionRight => 'Nach rechts';
  @override
  String get diagramBuilderDirectionUp => 'Nach oben';
  @override
  String get diagramBuilderDirectionLeft => 'Nach links';
  @override
  String diagramBuilderStepsTab(int count) => 'Schritte $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Pfeile $count';
  @override
  String get diagramBuilderAddStep => 'Schritt';
  @override
  String get diagramBuilderAddChoice => 'Entscheidung';
  @override
  String get diagramBuilderAddArrow => 'Pfeil';
  @override
  String get diagramBuilderShape => 'Form';
  @override
  String get diagramBuilderShapeBox => 'Kasten';
  @override
  String get diagramBuilderShapeRounded => 'Abgerundeter Kasten';
  @override
  String get diagramBuilderShapePill => 'Kapsel';
  @override
  String get diagramBuilderShapeChoice => 'Entscheidung';
  @override
  String get diagramBuilderShapeCircle => 'Kreis';
  @override
  String get diagramBuilderNoSteps =>
      'Noch keine Schritte. Füge unten einen hinzu.';
  @override
  String get diagramBuilderNoArrows =>
      'Noch keine Pfeile. Verbinde zwei Schritte mit Pfeil.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Diesen Schritt löschen?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Beim Löschen werden auch die Pfeile gelöscht, die ihn berühren: '
      '$arrows.';
  @override
  String get diagramBuilderEdit => 'Bearbeiten';
  @override
  String get diagramBuilderNewArrow => 'Neuer Pfeil';
  @override
  String get diagramBuilderEditArrow => 'Pfeil bearbeiten';
  @override
  String get diagramBuilderSwap => 'Start und Ziel tauschen';
  @override
  String get diagramBuilderLine => 'Linie';
  @override
  String get diagramBuilderLineSolid => 'Durchgezogen';
  @override
  String get diagramBuilderLineDotted => 'Gepunktet';
  @override
  String get diagramBuilderLineThick => 'Dick';
  @override
  String get diagramBuilderLineHidden => 'Ausgeblendet';
  @override
  String get diagramBuilderEnds => 'Enden';
  @override
  String get diagramBuilderEndsArrow => 'Pfeil';
  @override
  String get diagramBuilderEndsBoth => 'In beide Richtungen';
  @override
  String get diagramBuilderEndsNone => 'Keine';
  @override
  String get diagramBuilderEndsCircle => 'Kreis';
  @override
  String get diagramBuilderEndsCross => 'Kreuz';
  @override
  String get diagramBuilderArrowAdd => 'Pfeil hinzufügen';
  @override
  String get diagramBuilderArrowSave => 'Speichern';
  @override
  String get diagramBuilderAddAfter => 'Schritt nach diesem hinzufügen';
  @override
  String get diagramBuilderAddBeside => 'Schritt neben diesem hinzufügen';

  @override
  String get diagramBuilderDrawingTab => 'Zeichnung';

  @override
  String get diagramBuilderListTab => 'Liste';

  @override
  String get diagramBuilderDragToConnect => 'Zum Verbinden ziehen';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Teilnehmer nach diesem hinzufügen';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Doppelkreis';
  @override
  String get diagramBuilderShapeSubroutine => 'Unterprozess';
  @override
  String get diagramBuilderShapeDatabase => 'Datenbank';
  @override
  String get diagramBuilderShapeHexagon => 'Sechseck';
  @override
  String get diagramBuilderShapeFlag => 'Fahne';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Parallelogramm, nach rechts geneigt';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallelogramm, nach links geneigt';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapez';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Umgedrehtes Trapez';
  @override
  String get diagramBuilderColour => 'Farbe';
  @override
  String get diagramBuilderColourNone => 'Keine';
  @override
  String get diagramBuilderColourGrey => 'Grau';
  @override
  String get diagramBuilderColourRed => 'Rot';
  @override
  String get diagramBuilderColourOrange => 'Orange';
  @override
  String get diagramBuilderColourYellow => 'Gelb';
  @override
  String get diagramBuilderColourGreen => 'Grün';
  @override
  String get diagramBuilderColourTeal => 'Blaugrün';
  @override
  String get diagramBuilderColourBlue => 'Blau';
  @override
  String get diagramBuilderColourPurple => 'Lila';
  @override
  String get diagramBuilderColourOther => 'Andere…';
  @override
  String get diagramBuilderColourCustom => 'Benutzerdefiniert';
  @override
  String diagramBuilderColourClass(String name) => 'Klasse: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Gruppen $count';
  @override
  String get diagramBuilderGroup => 'Gruppe';
  @override
  String get diagramBuilderGroupNone => 'Keine Gruppe';
  @override
  String get diagramBuilderGroupNew => 'Neue Gruppe';
  @override
  String diagramBuilderGroupSteps(int count) => 'Schritte darin: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Noch keine Gruppen. Eine Gruppe ist ein Rahmen mit Titel um einige '
      'Schritte.';
  @override
  String get diagramBuilderDirectionAsChart => 'Wie das Diagramm';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Diese Gruppe entfernen?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Der Inhalt bleibt. Auch die Pfeile, die die Gruppe berühren, werden '
      'entfernt: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Einige Pfeile löschen?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Ein Pfeil kann weder eine leere Gruppe berühren noch eine Gruppe mit '
      'ihrem eigenen Inhalt verbinden. Zu löschende Pfeile: $arrows.';
  @override
  String get diagramBuilderKept => 'Unverändert beibehalten';
  @override
  String diagramBuilderKeptAfter(String name) => 'Nach: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Am Anfang';
  @override
  String get diagramBuilderBlock => 'Block';
  @override
  String get diagramBuilderBlockAlt => 'Alternativen';
  @override
  String get diagramBuilderBlockOpt => 'Optional';
  @override
  String get diagramBuilderBlockLoop => 'Schleife';
  @override
  String get diagramBuilderBlockPar => 'Parallel';
  @override
  String get diagramBuilderBlockCritical => 'Kritisch';
  @override
  String get diagramBuilderBlockBreak => 'Abbruch';
  @override
  String get diagramBuilderBlockRect => 'Farbiger Hintergrund';
  @override
  String get diagramBuilderBlockSection => 'Abschnitt';
  @override
  String get diagramBuilderBlockAddSection => 'Abschnitt hinzufügen';
  @override
  String diagramBuilderBlockEnd(String block) => 'Ende des Blocks: $block';
  @override
  String get diagramBuilderBlockWrap => 'In einen Block setzen';
  @override
  String get diagramBuilderActivationStart => 'Wird aktiv';
  @override
  String get diagramBuilderActivationEnd => 'Nicht mehr aktiv';
  @override
  String get diagramBuilderActivity => 'Aktivität';
  @override
  String get diagramBuilderActivityNone => 'Keine Änderung';
  @override
  String get diagramBuilderActivityReceiver => 'Der Empfänger wird aktiv';
  @override
  String get diagramBuilderActivitySender =>
      'Der Absender ist nicht mehr aktiv';
  @override
  String get diagramBuilderActivityStray =>
      'Er war hier nicht aktiv, daher lehnen andere Mermaid-Apps dieses '
      'Diagramm ab.';
  @override
  String get diagramBuilderNumbering => 'Nachrichtennummern';
  @override
  String get diagramBuilderNumberingOn => 'Ab hier angezeigt';
  @override
  String get diagramBuilderNumberingOff => 'Ab hier ausgeblendet';
  @override
  String get diagramBuilderNumberingStart => 'Erste Nummer';
  @override
  String get diagramBuilderNumberingStep => 'Schrittweite';
  @override
  String get diagramBuilderBox => 'Rahmen';
  @override
  String get diagramBuilderBoxNone => 'Kein Rahmen';
  @override
  String get diagramBuilderBoxNew => 'Neuer Rahmen';
  @override
  String get diagramBuilderParticipants => 'Wer teilnimmt';
  @override
  String get diagramBuilderParticipant => 'Teilnehmer';
  @override
  String get diagramBuilderActor => 'Akteur';
  @override
  String get diagramBuilderName => 'Name';
  @override
  String get diagramBuilderMoveLeft => 'Nach links verschieben';
  @override
  String get diagramBuilderMoveRight => 'Nach rechts verschieben';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Diesen Teilnehmer entfernen?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Beim Entfernen werden auch die Nachrichten und Notizen entfernt, die '
      'ihn nennen: $count.';
  @override
  String get diagramBuilderRemove => 'Entfernen';
  @override
  String get diagramBuilderMessages => 'Nachrichten der Reihe nach';
  @override
  String get diagramBuilderNoMessages => 'Noch keine Nachrichten.';
  @override
  String get diagramBuilderAddMessage => 'Nachricht';
  @override
  String get diagramBuilderAddNote => 'Notiz';
  @override
  String get diagramBuilderReply => 'Antwort';
  @override
  String get diagramBuilderMessageKind => 'Pfeilstil';
  @override
  String get diagramBuilderMsgRequest => 'Anfrage';
  @override
  String get diagramBuilderMsgLine => 'Linie';
  @override
  String get diagramBuilderMsgDashedLine => 'Gestrichelte Linie';
  @override
  String get diagramBuilderMsgCross => 'Kreuz';
  @override
  String get diagramBuilderMsgDashedCross => 'Gestricheltes Kreuz';
  @override
  String get diagramBuilderMsgAsync => 'Asynchron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Gestrichelt asynchron';
  @override
  String get diagramBuilderNotePlacement => 'Wo';
  @override
  String get diagramBuilderNoteLeft => 'Links von';
  @override
  String get diagramBuilderNoteRight => 'Rechts von';
  @override
  String get diagramBuilderNoteOver => 'Über';
  @override
  String get diagramBuilderNoteAcross => 'Bis zu';
  @override
  String get diagramBuilderNoteAcrossNone => 'Nur einer';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Flussdiagramm bearbeiten';
  @override
  String get diagramBuilderEditTitleSequence => 'Sequenzdiagramm bearbeiten';
  @override
  String get diagramBuilderEditTitlePie => 'Kreisdiagramm bearbeiten';
  @override
  String get diagramBuilderSave => 'Speichern';
  @override
  String get diagramEdit => 'Diagramm bearbeiten';
  @override
  String get diagramEditAsText => 'Als Text bearbeiten';
  @override
  String get diagramSaveImage => 'Als Bild speichern';
  @override
  String get diagramRefusedTitle =>
      'Dieses Diagramm lässt sich hier nicht bearbeiten';
  @override
  String diagramRefusedLine(int line, String reason) => 'Zeile $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Dieses Diagramm hat zu viele Zeilen, um es hier bequem zu bearbeiten. '
      'Bearbeite es als Text.';
  @override
  String get diagramRefusedNested =>
      'Dieses Diagramm steht in einem Zitat oder einer Liste, wo der Editor es '
      'nicht erreicht. Bearbeite es als Text.';
  @override
  String get diagramChangedTitle => 'Das Diagramm wurde geändert';
  @override
  String get diagramChangedBody =>
      'Das Diagramm in der Notiz ist nicht mehr das, das du geöffnet hast: Es '
      'wurde zwischenzeitlich geändert. Beim Speichern würde diese Änderung '
      'überschrieben.';
  @override
  String get diagramChangedAddBelow => 'Darunter als neues Diagramm hinzufügen';
  @override
  String get diagramIssueComment =>
      'Es enthält einen Kommentar (eine Zeile, die mit %% beginnt).';
  @override
  String get diagramIssueDirective => 'Es enthält eine %%{ }%%-Direktive.';
  @override
  String get diagramIssueFrontMatter =>
      'Es enthält einen Front-Matter-Block (---).';
  @override
  String get diagramIssueStyling =>
      'Es enthält eine Stilzeile, die der Editor dem Gestalteten nicht '
      'zuordnen kann (class oder linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Es enthält einen subgraph, den der Editor nicht beibehalten kann: '
      'einen mit einem schon verwendeten Namen, einen leeren mit einem Pfeil '
      'darauf oder eine Richtung außerhalb jedes subgraph.';
  @override
  String get diagramIssueBlock =>
      'Es enthält ein else, and, option oder end, das nicht zu seinem Block '
      'passt.';
  @override
  String get diagramIssueGroup =>
      'Es enthält eine box, die leer ist oder mehr als nebeneinanderstehende '
      'Teilnehmer enthält.';
  @override
  String get diagramIssueLifeline =>
      'Ein Teilnehmer wird unterwegs erzeugt oder zerstört (create oder '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Es enthält Barrierefreiheitstext, den der Editor nicht beibehält.';
  @override
  String get diagramIssueEdge =>
      'Ein Pfeil ist in einem Stil geschrieben, den der Editor nicht anbietet.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Etwas ist doppelt definiert, auf zwei verschiedene Arten.';
  @override
  String get diagramIssueMessageArrow =>
      'Eine Nachricht verwendet einen Pfeil, den der Editor nicht anbietet.';
  @override
  String get diagramIssueNotePlacement =>
      'Eine Notiz steht bei Teilnehmern auf eine Weise, die der Editor nicht '
      'anbietet.';
  @override
  String get diagramIssueIdentifier =>
      'Eine ID lässt sich nicht unverändert beibehalten.';
  @override
  String get diagramIssueValue =>
      'Ein Segment hat einen Wert, der nicht größer als null ist.';
  @override
  String get diagramIssueUnknownStatement =>
      'Der Editor kennt diese Anweisung nicht.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid kann diese Zeile nicht lesen.';
  @override
  String get diagramIssueWrongKind =>
      'Für diese Art von Diagramm gibt es kein Formular.';
  @override
  String get diagramIssueNotEquivalent =>
      'Der Editor konnte dieses Diagramm nicht genau so zurückschreiben, wie '
      'es gezeichnet ist.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Erfordert den Cursor in einem Kreisdiagramm, Flussdiagramm oder '
      'Sequenzdiagramm';
  @override
  String get commandNeedReadsAloud => 'Braucht ein Gerät, das vorlesen kann';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Seite $page von $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Seiten $first–$last von $pages · $percent %';
  @override
  String get comicLookTitle => 'Aussehen der Comics';
  @override
  String get comicMoreTooltip => 'Mehr zu diesem Comic';
  @override
  String get comicProgressHint =>
      'Tippen oder ziehen, um zu einer Seite zu springen';
  @override
  String get comicAppliesTo => 'Gilt für';
  @override
  String get comicScopeThis => 'Dieser Comic';
  @override
  String get comicScopeLibrary => 'Alle Comics dieser Bibliothek';
  @override
  String get comicScopeDevice => 'Alle von außen geöffneten Comics';
  @override
  String comicScopeThisHint(String name) =>
      '$name: Diese Einstellungen gelten nur hier.';
  @override
  String get comicScopeLibraryHint =>
      'Der Ausgangspunkt für jeden Comic dieser Bibliothek.';
  @override
  String get comicScopeDeviceHint =>
      'Der Ausgangspunkt für jeden Comic, der von außerhalb einer Bibliothek '
      'geöffnet wird, auf diesem Gerät.';
  @override
  String get comicModeTitle => 'Lesen';
  @override
  String get comicModePages => 'Eine Seite nach der anderen';
  @override
  String get comicModeStream => 'Fortlaufender Strom';
  @override
  String get comicWidthTitle => 'Seitenbreite';
  @override
  String get comicWidthAutomatic => 'Automatisch';
  @override
  String get comicWidthCustom => 'Eigene';
  @override
  String get comicWidthWindow => 'Ganzes Fenster';
  @override
  String get comicWidthHint =>
      'Auf einem schmaleren Bildschirm füllen die Seiten ihn aus.';
  @override
  String get comicAxisTitle => 'Seiten blättern';
  @override
  String get comicAxisHorizontal => 'Horizontal';
  @override
  String get comicAxisVertical => 'Vertikal';
  @override
  String get comicDirectionTitle => 'Richtung';
  @override
  String get comicDirectionLtr => 'Von links nach rechts';
  @override
  String get comicDirectionRtl => 'Von rechts nach links';
  @override
  String get comicSpreadsTitle => 'Doppelseiten';
  @override
  String get comicSpreadsNever => 'Nie';
  @override
  String get comicSpreadsWide => 'Auf breitem Bildschirm';
  @override
  String get comicSpreadsAlways => 'Immer';
  @override
  String get comicCoverAloneTitle => 'Titelseite allein';
  @override
  String get comicCoverAloneHint =>
      'Verschiebt die Paare um eine Seite, wenn die Doppelseiten nicht '
      'zusammenpassen.';
  @override
  String get comicRecognisedManga => 'Anhand der ComicInfo als Manga erkannt';
  @override
  String get comicRecognisedWebtoon => 'Als Webtoon erkannt';
  @override
  String get comicRecognisedStrips => 'Die Seiten sind lange Streifen';
  @override
  String get comicUseLibraryLook => 'Aussehen der Bibliothek verwenden';
  @override
  String get comicUseDeviceLook =>
      'Aussehen der von außen geöffneten Comics verwenden';
  @override
  String get comicLookSubtitle => 'Seiten oder Strom, Richtung, Farben';
  @override
  String comicPageLabel(int page) => 'Seite $page';
  @override
  String get comicCopyAreaLink => 'Link zu diesem Bereich kopieren';
  @override
  String get annotationPictureHint =>
      'Das Bild kommt in die Notiz, gespeichert im '
      'Anhänge-Ordner, mit dem Link zurück hierher.';
  @override
  String get annotationPictureFailed =>
      'Für diese Anmerkung konnte kein Bild erstellt werden.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Kataloge';
  @override
  String get shelfYourLibrary => 'deine Bibliothek';
  @override
  String get featureOffCatalogs => 'Aus: nur die Bücher der Bibliothek selbst';
  @override
  String get shelfAddCatalog => 'Katalog hinzufügen';
  @override
  String get shelfNoCatalogs =>
      'Noch keine Kataloge. Füge einen hinzu, um seine Bücher zu durchsuchen.';
  @override
  String get catalogEdit => 'Bearbeiten';
  @override
  String get catalogEditTitle => 'Katalog bearbeiten';
  @override
  String get catalogRemove => 'Entfernen';
  @override
  String catalogRemoveTitle(String name) => '„$name“ entfernen?';
  @override
  String get catalogRemoveBody =>
      'Der Katalog wird auf allen Geräten aus der Bibliothek entfernt, sein '
      'Passwort von diesem Gerät. Bereits heruntergeladene Bücher bleiben.';
  @override
  String get catalogAddressLabel => 'Adresse des Katalogs';
  @override
  String get catalogName => 'Name';
  @override
  String get catalogPasswordNote =>
      'Das Passwort bleibt auf diesem Gerät, im sicheren Speicher des '
      'Systems. Name, Adresse und Benutzer des Katalogs reisen mit der '
      'Bibliothek: Andere Geräte fragen nur nach dem Passwort.';
  @override
  String get catalogTry => 'Testen';
  @override
  String get catalogAdd => 'Hinzufügen';
  @override
  String get catalogPlainWarning =>
      'Die Adresse ist http://: Passwort und Bücher werden unverschlüsselt '
      'übertragen. Im Heimnetz oder über ein VPN ist das in Ordnung.';
  @override
  String catalogFound(String title) => 'OPDS-Katalog „$title“.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-Katalog „$title“. Er verlangt Benutzer und Passwort.';
  @override
  String get catalogNeedsCredentials =>
      'Der Katalog verlangt Benutzer und Passwort.';
  @override
  String get catalogCredentialsRefused =>
      'Der Katalog hat diesen Benutzer und dieses Passwort nicht akzeptiert.';
  @override
  String get catalogNotOpds =>
      'Diese Adresse antwortet, aber nicht mit einem OPDS-Katalog.';
  @override
  String get catalogNotFound => 'Unter dieser Adresse ist nichts zu finden.';
  @override
  String get catalogUnreachable => 'Der Katalog ist nicht erreichbar.';
  @override
  String get catalogAddressEmpty => 'Gib die Adresse des Katalogs ein.';
  @override
  String get catalogAddressScheme =>
      'Die Adresse muss mit http:// oder https:// beginnen.';
  @override
  String get catalogAddressCredentials =>
      'Lass Benutzer und Passwort aus der Adresse weg: Dafür gibt es eigene '
      'Felder.';
  @override
  String get catalogAddressInvalid => 'Das ist keine Webadresse.';
  @override
  String catalogPasswordTitle(String name) => 'Passwort für „$name“';
  @override
  String catalogPasswordPrompt(String user) =>
      'Dieses Gerät hat noch kein Passwort für $user. Es bleibt hier, im '
      'sicheren Speicher des Systems.';
  @override
  String get catalogEnterPassword => 'Passwort eingeben';
  @override
  String get catalogBack => 'Zurück';
  @override
  String get catalogSearchHint => 'Im Katalog suchen';
  @override
  String get catalogEmpty => 'Hier ist nichts.';
  @override
  String get catalogMoreFailed =>
      'Die nächste Seite konnte nicht geladen werden.';
  @override
  String get catalogStateDrm => 'Mit DRM geschützt: Niman kann es nicht öffnen';
  @override
  String get catalogStateNoFormat => 'Kein Format, das Niman öffnen kann';
  @override
  String catalogDownloading(String percent) => 'Lädt herunter $percent %';
  @override
  String get catalogDownloadingUnknown => 'Lädt herunter …';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'lässt sich in Niman nicht öffnen';
  @override
  String catalogFromCatalog(String name) => 'Aus dem Katalog $name';
  @override
  String get catalogDownloadIntoLibrary => 'In die Bibliothek herunterladen';
  @override
  String get tabShelf => 'Bücher';
  @override
  String get shelfInLibrary => 'In der Bibliothek';
  @override
  String shelfFromCatalog(String name) => 'aus $name';
  @override
  String get shelfFromACatalog => 'aus einem Katalog';
  @override
  String get shelfReading => 'Wird gelesen';
  @override
  String get shelfAll => 'Alle';
  @override
  String get shelfFound => 'Gefunden';
  @override
  String get shelfUnread => 'Ungelesen';
  @override
  String get shelfRead => 'Gelesen';
  @override
  String get shelfComics => 'Comics';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Lesestatus';
  @override
  String get shelfRating => 'Bewertung';
  @override
  String get shelfRatingAny => 'Beliebige Bewertung';
  @override
  String get shelfRated => 'Bewertet';
  @override
  String get shelfUnrated => 'Nicht bewertet';
  @override
  String shelfStarsAtLeast(int stars) => '$stars Sterne oder mehr';
  @override
  String shelfStars(int stars) => '$stars von 5 Sternen';

  @override
  String shelfChapters(int count) => '$count Kap.';
  @override
  String get shelfWithReview => 'Mit Rezension';
  @override
  String get shelfWithHighlights => 'Mit Markierungen';
  @override
  String get shelfOrigin => 'Herkunft';
  @override
  String get shelfOriginAny => 'Beliebige Herkunft';
  @override
  String get shelfInFolderOnly => 'Nur im Ordner';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Beliebiger Autor';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Beliebige Serie';
  @override
  String get shelfFindName => 'Namen suchen';
  @override
  String get shelfYourRating => 'Deine Bewertung';
  @override
  String get shelfRatingHint =>
      'Den gewählten Stern noch einmal antippen, um die Bewertung zu entfernen';
  @override
  String get shelfReview => 'Rezension';
  @override
  String get shelfReviewHint => 'Wie fandest du es?';
  @override
  String get shelfReviewWhere =>
      'Steht am Anfang der Anmerkungsnotiz des Buchs';
  @override
  String shelfReadOn(String date) => 'Gelesen am $date';
  @override
  String get shelfMarkRead => 'Als gelesen markieren';
  @override
  String get shelfMarkUnread => 'Als ungelesen markieren';
  @override
  String get shelfReadAgain => 'Von vorn lesen';
  @override
  String get shelfBookDetails => 'Über das Buch';
  @override
  String get shelfVerdictFailed =>
      'Die Notiz des Buchs konnte nicht geschrieben werden';
  @override
  String get shelfSaveCopy => 'Kopie speichern…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Bei $failed von $total Büchern fehlgeschlagen';
  @override
  String get shelfTrashOff =>
      'Der Papierkorb ist aus: Ein hier gelöschtes Buch ließe sich nicht '
      'zurückholen';
  @override
  String get shelfOpenPlace => 'Stelle öffnen';
  @override
  String get shelfSearch => 'In den Büchern suchen';
  @override
  String get shelfSearchHint => 'Titel oder Autor';
  @override
  String get shelfSort => 'Sortieren nach';
  @override
  String get shelfSortLastRead => 'Zuletzt gelesen';
  @override
  String get shelfSortUnread => 'Ungelesene zuerst';
  @override
  String get shelfSortTitle => 'Titel';
  @override
  String get shelfSortAdded => 'Hinzugefügt am';
  @override
  String get shelfSortChapters => 'Kapitel';
  @override
  String get shelfFilters => 'Filter';
  @override
  String get shelfClearFilters => 'Filter zurücksetzen';
  @override
  String get shelfNoBooks =>
      'Noch keine Bücher. Die EPUBs, PDFs und Comics der Bibliothek '
      'erscheinen hier.';
  @override
  String get shelfNoMatch => 'Kein Buch passt zu diesen Filtern.';
  @override
  String get shelfLoadFailed => 'Die Bücher konnten nicht gelesen werden.';
  @override
  String get catalogStorageFull => 'Auf dem Gerät ist kein Platz mehr.';
  @override
  String get catalogStorageFailed =>
      'In den Ordner der Bibliothek kann nicht geschrieben werden.';
  @override
  String get catalogDownloadNotBook => 'Der Katalog hat kein Buch geschickt.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title“ wurde nicht heruntergeladen. $reason';
  @override
  String get booksFolderDefault => 'Bücher';
  @override
  String get unknownAuthorFolder => 'Unbekannter Autor';
  @override
  String get catalogDownloadFolderTitle => 'Ordner für heruntergeladene Bücher';
  @override
  String get catalogDownloadFolderHint =>
      'Die Bücher kommen hierher, ein Ordner je Autor.';
  @override
  String get catalogReadOnline => 'Online lesen';
  @override
  String get catalogPageNotPicture => 'Der Katalog hat kein Bild geschickt.';
  @override
  String get catalogPagesNotListed =>
      'Der Katalog hat keine Liste der Seiten dieses Comics geschickt.';
  @override
  String get catalogPublicTitle => 'Öffentliche Kataloge';
  @override
  String get catalogPublicAdded => 'Hinzugefügt';
  @override
  String get catalogPublicGutenberg =>
      'Kostenlose gemeinfreie Bücher in vielen Sprachen';
  @override
  String get catalogPublicTextos =>
      'Kostenlose Klassiker der Literatur auf Spanisch';
  @override
  String get catalogPublicWolneLektury =>
      'Kostenlose polnische Literatur und Schullektüre';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Wie';
  @override
  String get convertWhere => 'Wohin';
  @override
  String get convertHowBooks => 'Wie, bei den Büchern';
  @override
  String get convertHowFile => 'Eine Datei pro Notiz';
  @override
  String get convertHowFileDetail => 'Unterordner bleiben erhalten';
  @override
  String get convertHowBook => 'Ein Buch';
  @override
  String get convertHowBookDetail => 'Jede Notiz ist ein Kapitel';
  @override
  String get convertHowZip => 'Alles in einer ZIP-Datei';
  @override
  String get convertHowZipDetail => 'Eine Datei zum Verschicken';
  @override
  String get convertHowOnePdf => 'Ein PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Jede Notiz auf einer neuen Seite, zuerst das Inhaltsverzeichnis';
  @override
  String get convertReasonPdfTooLarge =>
      'Die Notizen sind zu groß für ein PDF. Erstelle ein Zip.';
  @override
  String get convertPerChapterBooks => 'Ein Ordner pro Buch';
  @override
  String get convertWhereOutsideFiles =>
      'In einem neuen Ordner an einem Ort deiner Wahl';
  @override
  String get convertWhereOutsideMixed =>
      'Nur die Dateien der Notizen; Bücher und Seiten werden zu Notizen der '
      'Bibliothek';
  @override
  String convertWhereLibraryAt(String folder) =>
      'In $folder · zum Ändern tippen';
  @override
  String get convertWhereBeside => 'Neben den Originalen';
  @override
  String get convertWhereBesideDetail => 'Jedes Ergebnis neben seiner Datei';
  @override
  String convertLeftOut(String names) =>
      'Nichts umzuwandeln, ausgelassen: $names';
  @override
  String convertKindNotes(int n) => 'Notizen: $n';
  @override
  String convertKindBooks(int n) => 'Bücher: $n';
  @override
  String convertKindPages(int n) => 'Webseiten: $n';
  @override
  String get convertOriginalsStay => 'Die Originale bleiben, wo sie sind.';
  @override
  String get convertCounting => 'Notizen werden gezählt…';
  @override
  String get convertNoNotes => 'Hier gibt es keine Notiz zum Umwandeln.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable =>
      'Die Datei konnte nicht gelesen werden.';
  @override
  String get convertReasonPrint => 'Die Seite konnte nicht gedruckt werden.';
  @override
  String get convertReasonOther => 'Mit dieser Datei ist etwas schiefgelaufen.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stopp';
  @override
  String get convertStopping => 'Wird gestoppt…';
  @override
  String get convertPaused => 'Pausiert, solange die App im Hintergrund ist';
  @override
  String get convertPreparing => 'Wird vorbereitet…';
  @override
  String get convertBusy => 'Es läuft bereits eine andere Umwandlung.';
  @override
  String get convertReportDone => 'Umwandlung abgeschlossen';
  @override
  String get convertReportProblems => 'Einige Dateien wurden nicht umgewandelt';
  @override
  String get convertReportStopped => 'Umwandlung gestoppt';
  @override
  String get convertReportNone => 'Nichts wurde umgewandelt';
  @override
  String convertReportConverted(int n) => 'Umgewandelt: $n';
  @override
  String convertReportIn(String place) => 'In $place';
  @override
  String convertReportFailed(int n) => 'Nicht umgewandelt: $n';
  @override
  String convertReportNotReached(int n) => 'Nicht erreicht: $n';
  @override
  String get convertReportDiskFull =>
      'Die Festplatte ist voll, der Rest wurde nicht umgewandelt.';
  @override
  String get convertReportNoEngine =>
      'Der PDF-Drucker ist weg, der Rest wurde nicht umgewandelt.';
  @override
  String get convertClose => 'Schließen';
  @override
  String get convertNeedsLibrary =>
      'Öffne eine Bibliothek, um Dateien umzuwandeln.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Umwandlung fehlgeschlagen: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Umwandeln…';
  @override
  String get convertLibraryCommand => 'Bibliothek umwandeln…';
  @override
  String get convertBookCommand => 'Buch umwandeln…';
  @override
  String get convertPageCommand => 'Webseite umwandeln…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Anhänge';
  @override
  String get attachmentsManage => 'Anhänge verwalten';
  @override
  String get attachmentsManageSubtitle =>
      'Alle Dateien der Bibliothek mit Größe und den Notizen, die sie '
      'verwenden';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count Datei, $size' : '$count Dateien, $size';
  @override
  String get attachmentsNone => 'Noch keine Anhänge';
  @override
  String get attachmentsImages => 'Bilder';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Dokumente';
  @override
  String get attachmentsOther => 'Andere';
  @override
  String get attachmentsUnused => 'Unbenutzt';
  @override
  String get attachmentsDuplicates => 'Duplikate';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'In $notes Notiz verwendet' : 'In $notes Notizen verwendet';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes Notiz' : '$notes Notizen';
  @override
  String get attachmentNotUsed => 'Nicht verwendet';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count unbenutzte Datei, $size'
      : '$count unbenutzte Dateien, $size';
  @override
  String get attachmentsUnusedNone => 'Alle Dateien werden verwendet';
  @override
  String get attachmentsUnusedWait =>
      'Die Bibliothek wird noch gelesen. Unbenutzte Dateien erscheinen, '
      'sobald das fertig ist.';
  @override
  String get attachmentsUnusedBooks =>
      'Bücher, PDFs und Comics werden hier nie aufgeführt.';
  @override
  String get attachmentNoUse => 'Keine Verwendung gefunden';
  @override
  String get attachmentsCheckFirst => 'Erst prüfen';
  @override
  String get attachmentsCheckFirstHint =>
      'Kein Link führt hierher, aber der Name steht im Text einer Notiz.';
  @override
  String attachmentNamedIn(String note) => 'Erwähnt in $note';
  @override
  String get attachmentNamedInTrash => 'Erwähnt in einer Notiz im Papierkorb';
  @override
  String attachmentsTrashed(int count) =>
      'In den Papierkorb verschoben: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? '$count Datei endgültig löschen ($size)?'
      : '$count Dateien endgültig löschen ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Der Papierkorb ist in dieser Bibliothek aus, sie lassen sich also '
      'nicht zurückholen. Ältere Versionen der Notizen werden nicht geprüft: '
      'Eine davon könnte sie noch erwähnen.';
  @override
  String attachmentsKept(int count) =>
      'Behalten, weil sie verwendet werden: $count';
  @override
  String get attachmentsNotSaved =>
      'Eine offene Notiz konnte nicht gespeichert werden, daher wurde nichts '
      'verschoben.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups Gruppe, $size einzusparen'
      : '$groups Gruppen, $size einzusparen';
  @override
  String get attachmentsDuplicatesHint =>
      'Dateien gleicher Größe werden gelesen und verglichen.';
  @override
  String get attachmentsDuplicatesFind => 'Duplikate suchen';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Dateien werden gelesen: $done von $total';
  @override
  String get attachmentsDuplicatesNone => 'Keine Datei ist doppelt vorhanden';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count identische Dateien, je $size';
  @override
  String get attachmentKeepOne => 'Eine behalten';
  @override
  String get attachmentsKeepOneHint =>
      'Notizen, die die anderen Kopien verwenden, verweisen dann auf die '
      'behaltene, und die Kopien kommen in den Papierkorb.';
  @override
  String get attachmentsStayTitle => 'Einige Kopien bleiben';
  @override
  String get attachmentUsedElsewhere => 'Außerhalb der Notizen verwendet';
  @override
  String get attachmentNameUnsure => 'Nach dem Namen lässt sich nicht suchen';
  @override
  String get attachmentsUnusedUnread =>
      'Nicht alle Dateien waren lesbar, daher lässt sich nicht sagen, welche '
      'unbenutzt sind. Es wurde nichts verschoben.';
  @override
  String attachmentFrees(String size) => 'Gibt $size frei';
  @override
  String get attachmentStayLink =>
      'Ein Link auf die Datei ließ sich nicht ändern';
  @override
  String get attachmentStayNamed => 'Der Name steht noch in einem Text';
  @override
  String get attachmentStayChanged => 'Es ist nicht mehr dieselbe Datei';
  @override
  String get attachmentStayFile => 'Die Datei ließ sich nicht verschieben';
  @override
  String attachmentsUndoLeft(int count) => 'Nicht wiederhergestellt: $count';
  @override
  String attachmentsUnread(int count) => 'Nicht lesbar: $count';

  @override
  String get renameRulesTitle => 'Mit Regeln umbenennen';

  @override
  String get renameRulesHint =>
      'Die Regeln werden von oben nach unten angewendet.';

  @override
  String get renameRulesRecipe => 'Rezept';

  @override
  String get renameRulesRecipeDateFirst => 'Datum zuerst';

  @override
  String get renameRulesRecipeNumbered => 'Der Reihe nach nummeriert';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor zuerst';

  @override
  String get renameRulesRecipeNone => 'Keine Regeln';

  @override
  String get renameRulesRecipeSave => 'Als Rezept speichern';

  @override
  String get renameRulesRecipeDelete => 'Rezept löschen';

  @override
  String get renameRulesRuleClean => 'Aufräumen';

  @override
  String get renameRulesRuleDate => 'Datum';

  @override
  String get renameRulesRuleCase => 'Großschreibung';

  @override
  String get renameRulesRuleNumber => 'Nummerierung';

  @override
  String get renameRulesCleanUnderscores => 'Unterstriche zu Leerzeichen';

  @override
  String get renameRulesCleanSpaces => 'Überzählige Leerzeichen';

  @override
  String get renameRulesCleanCopies => 'Das „(1)“ von Kopien';

  @override
  String get renameRulesCleanAccents => 'Akzente';

  @override
  String get renameRulesDateFormat => 'So schreiben';

  @override
  String get renameRulesDateNone => 'Entfernen';

  @override
  String get renameRulesPlace => 'Wo';

  @override
  String get renameRulesPlaceStart => 'Am Anfang';

  @override
  String get renameRulesPlaceEnd => 'Am Ende';

  @override
  String get renameRulesPlaceStay => 'Wo es steht';

  @override
  String get renameRulesCaseSentence => 'Erster Buchstabe groß';

  @override
  String get renameRulesCaseTitle => 'Jedes Wort Groß';

  @override
  String get renameRulesCaseLower => 'alles klein';

  @override
  String get renameRulesCaseUpper => 'ALLES GROSS';

  @override
  String get renameRulesFindBroken =>
      'Der Ausdruck ist unvollständig: Die Regel wartet.';

  @override
  String get renameRulesTooSlow => 'Der Ausdruck dauert zu lange: Ändere ihn.';

  @override
  String get renameRulesNumberFrom => 'Beginnen bei';

  @override
  String get renameRulesNumberDigits => 'Ziffern';

  @override
  String get renameRulesTwins => 'Wenn zwei Dateien gleich heißen würden';

  @override
  String get renameRulesTwinsNumber => '2, 3… anhängen';

  @override
  String get renameRulesTwinsLeave => 'Alten Namen behalten';

  @override
  String get renameRulesTwinNumbered => 'Name vergeben: nummeriert';

  @override
  String get renameRulesTwinLeft => 'Name vergeben: unverändert';

  @override
  String renameRulesLinksFollow(int count) => 'Links, die folgen: $count';

  @override
  String get renameRulesNothing => 'Kein Name ändert sich';

  @override
  String renameRulesDone(int count) => 'Umbenannt: $count';

  @override
  String get renameRulesUndoAll => 'Alles rückgängig';

  @override
  String get renameRulesUndone => 'Die Namen sind wieder wie vorher.';

  @override
  String get renameRulesRules => 'Regeln';

  @override
  String get renameRulesExample => 'Nach einem Beispiel';

  @override
  String get renameRulesExampleHint =>
      'Schreib einen Namen, wie du ihn willst: Niman findet die '
      'passenden Regeln.';

  @override
  String get renameRulesExampleAnother => 'Noch ein Beispiel';

  @override
  String get renameRulesExampleFound => 'Gefundene Regeln';

  @override
  String get renameRulesExampleNone =>
      'Keine Regel ergibt diesen Namen: Er gilt nur für diese Datei.';

  @override
  String get renameRulesExampleEdit => 'Regeln bearbeiten';

  @override
  String get renameRulesEmpty =>
      'Keine Regel: Wähle ein Rezept oder füge eine hinzu.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-Server';
  @override
  String get srvPreview =>
      'Der Niman-Server ist neu: Er funktioniert, wird aber noch erprobt. '
      'Deine Dateien bleiben wie immer auf jedem Gerät; behalte eine '
      'Sicherung davon.';
  @override
  String get srvAddress => 'Adresse oder Link';
  @override
  String get srvAddressAbout =>
      'Die Adresse deines eigenen Servers oder ein Link, den du bekommen '
      'hast: eine Einladung oder einer, den du auf einem anderen deiner '
      'Geräte erstellt hast.';
  @override
  String get srvContinue => 'Weiter';
  @override
  String get srvSetupAbout =>
      'Dieser Server ist neu. Beim Start hat er einen Einrichtungscode '
      'angezeigt: Wer ihn eingibt, dem gehört der Server.';
  @override
  String get srvSetupCode => 'Einrichtungscode';
  @override
  String get srvYourName => 'Dein Name, wie andere ihn sehen';
  @override
  String get srvRecoverAbout =>
      'Dieser Server ist schon in Gebrauch. Um mit diesem Gerät '
      'hineinzukommen, erstelle einen Link auf einem anderen deiner Geräte '
      '(Synchronisierung, „Deine Geräte“, „Gerät hinzufügen“) oder gib hier '
      'deinen Wiederherstellungscode ein.';
  @override
  String srvInvited(String from, String title) =>
      '$from teilt „$title“ mit dir';
  @override
  String get srvJoinMerges =>
      'Was in dieser Bibliothek und was auf dem Server ist, wird eins. Nichts '
      'wird gelöscht: Wo eine Datei abweicht, entscheidest du.';
  @override
  String get srvChooseLibrary => 'Welche Bibliothek';
  @override
  String get srvNewLibrary => 'Diese Bibliothek, neu auf dem Server';
  @override
  String srvCopiedLibrary(String path) =>
      'Eine Kopie der Bibliothek, wie sie war: $path';
  @override
  String get srvRecoveryTitle => 'Wiederherstellungscode';
  @override
  String get srvRecoveryBody =>
      'Deine Notizen sind verschlüsselt, und der Server kann sie nicht '
      'öffnen. Wenn du alle deine Geräte verlierst, ist dieser Code der '
      'einzige Weg zurück. Schreib ihn auf Papier; wer ihn hat, kann alles '
      'lesen.';
  @override
  String get srvRecoveryKept => 'Ich habe ihn aufgeschrieben';
  @override
  String get srvRecoveryAbout =>
      'Der einzige Weg zurück, wenn du alle deine Geräte verlierst';
  @override
  String get srvRecoveryMissing =>
      'Noch nicht aufgeschrieben: Ohne ihn verlierst du mit deinen Geräten '
      'auch, was auf dem Server ist';
  @override
  String get srvLinkQr => 'Der Link als QR-Code';
  @override
  String get srvRoleOwner => 'Besitzer';
  @override
  String get srvRoleOwnerAbout =>
      'Liest, schreibt und entscheidet, wer noch dabei ist';
  @override
  String get srvRoleEditor => 'Darf schreiben';
  @override
  String get srvRoleEditorAbout => 'Liest und ändert alles';
  @override
  String get srvRoleReader => 'Darf lesen';
  @override
  String get srvRoleReaderAbout => 'Liest und kann nichts ändern';
  @override
  String get srvPeople => 'Personen';
  @override
  String srvYou(String name) => '$name (du)';
  @override
  String get srvThroughLibrary => 'aus der Bibliothek';
  @override
  String get srvInvite => 'Jemanden einladen';
  @override
  String get srvInviteAbout => 'Ein Link für eine Person, drei Tage gültig';
  @override
  String get srvInviteRole => 'Was darf die Person?';
  @override
  String srvInviteTitle(String title) => 'Einladung zu „$title“';
  @override
  String get srvInviteBody =>
      'Schick diesen Link an eine Person: Er funktioniert einmal, innerhalb '
      'von drei Tagen. Sie fügt ihn in Niman unter Synchronisierung, '
      'Niman-Server ein.';
  @override
  String get srvChangeRole => 'Ändern, was die Person darf';
  @override
  String srvRemovePersonTitle(String name) => '$name entfernen?';
  @override
  String get srvRemovePersonBody =>
      'Ab jetzt kommt dort nichts Neues mehr an. Was schon auf den Geräten '
      'ist, bleibt dort.';
  @override
  String get srvLeave => 'Diese Bibliothek verlassen';
  @override
  String get srvLeaveAbout =>
      'Sie wird nicht mehr mit diesem Gerät abgeglichen. Deine Dateien hier '
      'bleiben.';
  @override
  String get srvDevices => 'Deine Geräte';
  @override
  String get srvDevicesAbout =>
      'Füge eines hinzu oder entferne eines, das du verloren hast';
  @override
  String get srvThisDevice => 'Dieses Gerät';
  @override
  String get srvUnnamedDevice => 'Ein Gerät ohne Namen';
  @override
  String srvSeen(String when) => 'Zuletzt hier: $when';
  @override
  String get srvAddDevice => 'Gerät hinzufügen';
  @override
  String get srvAddDeviceAbout =>
      'Ein Link für ein anderes deiner Geräte, eine halbe Stunde gültig';
  @override
  String get srvAddDeviceBody =>
      'Öffne Niman auf dem anderen Gerät unter Synchronisierung, Niman-Server '
      'und füge diesen Link ein oder erfasse ihn mit der Kamera. Er gibt '
      'Zugang zu allem, was du auf dem Server hast: Schick ihn niemandem.';
  @override
  String get srvRemoveDevice => 'Dieses Gerät entfernen';
  @override
  String get srvRemoveDeviceBody =>
      'Es kann nicht mehr abgleichen, und deine Schlüssel werden geändert. Du '
      'bekommst einen neuen Wiederherstellungscode: Der alte gilt nicht mehr.';
  @override
  String get srvConnected => 'Verbunden';
  @override
  String get srvNotConnected => 'Nicht verbunden';
  @override
  String get srvSharedFolder => 'Geteilter Ordner';
  @override
  String get srvSharedNote => 'Geteilte Notiz';
  @override
  String get srvShareAction => 'Teilen …';
  @override
  String get srvShare => 'Teilen';
  @override
  String srvShareTitle(String name) => '„$name“ teilen?';
  @override
  String get srvShareFolderBody =>
      'Er bleibt, wo er in deiner Bibliothek ist, mit allem, was darin ist. '
      'Danach lädst du Personen ein, jede zum Lesen oder zum Schreiben.';
  @override
  String get srvShareNoteBody =>
      'Sie bleibt, wo sie in deiner Bibliothek ist, und die Bilder, die sie '
      'zeigt, gehen mit. Danach lädst du Personen ein, jede zum Lesen oder '
      'zum Schreiben.';
  @override
  String get srvUnshare => 'Nicht mehr teilen';
  @override
  String get srvUnshareAbout =>
      'Alle anderen verlieren den Zugang; was sie schon auf ihren Geräten '
      'haben, bleibt dort. In deiner Bibliothek ändert sich nichts.';
  @override
  String get srvPage => 'Die Seite des Servers';
  @override
  String get srvPageAbout =>
      'Status, Statistik und Einstellungen des Servers, im Browser';
  @override
  String get srvLiveTitle => 'Gemeinsam live schreiben';
  @override
  String get srvLiveAbout =>
      'Ist eine Notiz an zwei Orten offen, sieht jeder die Buchstaben und den '
      'Cursor des anderen';
  @override
  String srvLiveWith(String names) => 'Gerade hier: $names';
  @override
  String get srvReadOnly => 'Du kannst diese Notiz lesen, aber nicht ändern';
  @override
  String get srvPlainTitle => 'Lesbare Kopie auf dem Server';
  @override
  String get srvPlainAbout =>
      'Der Server schreibt die Dateien auch in einen Ordner, zum Öffnen und '
      'Sichern. Wer den Server betreibt, kann sie lesen.';
  @override
  String get srvPlainOff =>
      'Der Ordner wird vom Server gelöscht, und die Bibliothek bekommt einen '
      'neuen Schlüssel.';
  @override
  String get srvVersions => 'Auf dem Server';
  @override
  String get srvVersionsAbout => 'Versionen von jedem Gerät';
  @override
  String get srvDeleted => 'Auf dem Server gelöscht';
  @override
  String get srvDeletedAbout =>
      'Von irgendeinem Gerät gelöschte Dateien, zum Zurückholen';
  @override
  String srvRestored(String path) => 'Wiederhergestellt: $path';
  @override
  String get srvEraseBody =>
      'Die Datei und alle ihre Versionen werden vom Server gelöscht, und '
      'niemand kann sie zurückholen.';
  @override
  String get srvNothing => 'Hier ist nichts';
  @override
  String get srvErrorOffline => 'Der Server antwortet nicht.';
  @override
  String get srvErrorNoAccount =>
      'Der Server kennt dieses Gerät nicht oder nicht mehr.';
  @override
  String get srvErrorLinkGone =>
      'Dieser Link wurde schon benutzt oder ist zu alt. Bitte um einen neuen.';
  @override
  String get srvErrorWrongCode => 'Dieser Code gilt nicht oder nicht mehr.';
  @override
  String get srvErrorWrongRecovery =>
      'Das ist kein Wiederherstellungscode dieses Servers.';
  @override
  String get srvErrorAlreadySetUp => 'Dieser Server hat schon einen Besitzer.';
  @override
  String get srvErrorAlreadyIn => 'Du bist schon dabei.';
  @override
  String get srvErrorLastOwner =>
      'Es muss mindestens einen Besitzer geben. Mach zuerst jemand anderen '
      'zum Besitzer.';
  @override
  String get srvErrorCreating =>
      'Auf diesem Server darf nur sein Besitzer Bibliotheken hinzufügen. '
      'Bitte um eine Einladung.';
  @override
  String get srvErrorFull =>
      'Die Bibliothek hat auf dem Server keinen Platz mehr.';
  @override
  String get srvErrorSharedAlready =>
      'Etwas darin ist schon geteilt. Beende das zuerst.';
  @override
  String get srvErrorRights => 'Das darfst du hier nicht.';
  @override
  String get srvErrorVersion =>
      'Die Versionen von App und Server liegen zu weit auseinander. '
      'Aktualisiere die ältere.';
  @override
  String get srvErrorNotAServer =>
      'Unter dieser Adresse gibt es keinen Niman-Server.';
  @override
  String srvErrorOther(String why) => 'Es hat nicht geklappt: $why';
  @override
  String get sealTitle => 'Verschlüsselung auf diesem Gerät';
  @override
  String get sealAbout =>
      'Die Dateien dieser Bibliothek sind auf diesem Gerät verschlüsselt, und '
      'nur Niman öffnet sie, mit einem Passwort.';
  @override
  String get sealAboutOthers =>
      'Andere Programme können sie hier nicht mehr öffnen, und die Namen von '
      'Dateien und Ordnern bleiben lesbar. Deine anderen Geräte und der '
      'Server ändern sich nicht.';
  @override
  String get sealAboutForget =>
      'Ohne das Passwort kann niemand diese Dateien wieder öffnen. Schreib es '
      'auf.';
  @override
  String get sealAboutLess =>
      'Widgets zeigen nichts aus dieser Bibliothek, und Erinnerungen sagen '
      'nicht, worum es geht.';
  @override
  String get sealAgain => 'Das Passwort noch einmal';
  @override
  String get sealDiffer => 'Die beiden Passwörter sind nicht gleich.';
  @override
  String get sealShort => 'Nimm mindestens 8 Zeichen.';
  @override
  String get sealWrong => 'Das ist nicht das Passwort.';
  @override
  String get sealKeep => 'Auf diesem Gerät ohne Nachfrage öffnen';
  @override
  String get sealKeepAbout =>
      'Das System bewahrt den Schlüssel auf. Wer dieses Gerät benutzen kann, '
      'kann die Bibliothek öffnen.';
  @override
  String get sealStart => 'Bibliothek verschlüsseln';
  @override
  String get sealWorking => 'Die Dateien werden verschlüsselt';
  @override
  String get sealOpening => 'Die Verschlüsselung wird entfernt';
  @override
  String get sealWait =>
      'Lass Niman offen. Bei einer Unterbrechung geht nichts verloren: Es '
      'geht weiter, wenn die Bibliothek das nächste Mal geöffnet wird.';
  @override
  String sealProgress(String done, String all) => '$done von $all Dateien';
  @override
  String get sealDone => 'Die Bibliothek ist verschlüsselt.';
  @override
  String get sealUndone => 'Die Bibliothek ist nicht mehr verschlüsselt.';
  @override
  String sealLeft(String files) =>
      'Diese Dateien konnten nicht geändert werden und sind, wie sie waren: '
      '$files';
  @override
  String sealAsk(String name) => '„$name“ ist verschlüsselt';
  @override
  String get sealOthers => 'Andere Bibliotheken';
  @override
  String get sealLock => 'Jetzt sperren';
  @override
  String get sealLockAbout =>
      'Schließt die Bibliothek und fragt beim nächsten Mal nach dem Passwort';
  @override
  String get sealChange => 'Passwort ändern';
  @override
  String get sealNew => 'Neues Passwort';
  @override
  String get sealChanged => 'Das Passwort wurde geändert.';
  @override
  String get sealStop => 'Verschlüsselung entfernen';
  @override
  String get sealStopAbout =>
      'Wer dieses Gerät benutzen kann, kann die Dateien wieder lesen.';
  @override
  String get sealReminder => 'Eine Erinnerung';
  @override
  String get sealReminderAbout => 'Öffne Niman, um sie zu lesen.';
  @override
  String get sealCopied =>
      'Das ist eine lesbare Kopie: Was du darin änderst, kommt nicht in die '
      'Bibliothek zurück.';
  @override
  String srvOutside(String files) =>
      'Seine Notizen zeigen Dateien, die nicht darin sind: $files. Wer den '
      'Ordner geteilt bekommt, würde sie nicht sehen.';
  @override
  String get srvBringIn => 'Hineinverschieben und teilen';
  @override
  String get srvShareWithout => 'Ohne sie teilen';
  @override
  String srvMoveIn(String folder) =>
      '„$folder“ ist geteilt: Alle darin sehen, was du dorthin verschiebst.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder“ ist geteilt: Was du herausnimmst, verschwindet bei denen, '
      'mit denen du ihn teilst.';
  // End of the sync server.
}
