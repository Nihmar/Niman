// The Italian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class ItalianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'gennaio',
    'febbraio',
    'marzo',
    'aprile',
    'maggio',
    'giugno',
    'luglio',
    'agosto',
    'settembre',
    'ottobre',
    'novembre',
    'dicembre',
  ];
  @override
  List<String> get monthNamesShort => const [
    'gen',
    'feb',
    'mar',
    'apr',
    'mag',
    'giu',
    'lug',
    'ago',
    'set',
    'ott',
    'nov',
    'dic',
  ];
  @override
  List<String> get weekdayNames => const [
    'lunedì',
    'martedì',
    'mercoledì',
    'giovedì',
    'venerdì',
    'sabato',
    'domenica',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'lun',
    'mar',
    'mer',
    'gio',
    'ven',
    'sab',
    'dom',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Cestino';
  @override
  String get trashOpenTitle => 'Apri il cestino';
  @override
  String get trashUseTitle => 'Usa il cestino';
  @override
  String get trashSubtitle => 'Se è disattivato, eliminare è definitivo';
  @override
  String get trashAutoEmptyTitle => 'Svuotamento automatico del cestino';
  @override
  String get trashAutoEmptySubtitle =>
      'Le eliminazioni più vecchie spariscono all’apertura';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Mai'
      : days == 1
      ? '1 giorno'
      : '$days giorni';
  @override
  String get debugLogsTitle => 'Log di debug';
  @override
  String get debugLogsSubtitle =>
      'Registra gli eventi dell’app in un buffer in memoria';
  @override
  String get lineNumbersTitle => 'Numeri di riga';
  @override
  String get lineNumbersSubtitle =>
      'Mostra la colonna dei numeri di riga nell’editor';
  @override
  String get readableLineLengthTitle => 'Lunghezza di riga leggibile';
  @override
  String get readableLineLengthSubtitle =>
      'Tieni il testo della nota in una colonna centrata invece che su tutta '
      'la larghezza della finestra';
  @override
  String get noteColumnWidthTitle => 'Larghezza della colonna';
  @override
  String get noteColumnWidthSubtitle =>
      'Quanto è larga la colonna della nota; 100% è il predefinito';
  @override
  String get keyboardOnOpenTitle => 'Tastiera all’apertura';
  @override
  String get keyboardOnOpenSubtitle =>
      'Mostra la tastiera appena si apre una nota. Se è disattivato, al primo '
      'tocco.';
  @override
  String get editorKindSource => 'Sorgente Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Il testo con i suoi simboli, come # e **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Testo formattato, modificato sul posto';
  @override
  String get editorKindLastOn => 'Almeno un editor deve restare attivo';
  @override
  String get settingsFolderToCreate => 'da creare';
  @override
  String get settingsFolderOnUse =>
      'Una cartella che manca nasce al primo uso.';
  @override
  String get settingsFolderIsFile => 'C’è un file con questo nome';
  @override
  String get settingsFolderUnreadable => 'Non si può leggere';
  @override
  String get settingsSearchHint => 'Cerca nelle impostazioni';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 impostazione trovata' : '$count impostazioni trovate';
  @override
  String get settingsSearchNothing =>
      'Nessuna impostazione con questo nome. Prova una parola più breve, o '
      'apri:';
  @override
  String get settingsSearchFeaturesHint => 'Tutto quello che si può accendere';
  @override
  String get settingsWordsThemes => 'scuro, chiaro, tema scuro, notte, colori';
  @override
  String get settingsWordsTextSize =>
      'testo grande, testo piccolo, zoom, ingrandire, caratteri grandi';
  @override
  String get settingsWordsSpelling =>
      'ortografia, correttore, controllo ortografico, errori, sottolineatura '
      'rossa';
  @override
  String get settingsWordsSync =>
      'backup, copia di sicurezza, cloud, password, account, altri dispositivi';
  @override
  String get settingsWordsShortcuts =>
      'tasti, combinazioni di tasti, tasti rapidi';
  @override
  String get settingsWordsFolders => 'percorso, posizione, dove salvare i file';
  @override
  String get settingsWordsClock => 'orologio, orario';
  @override
  String get settingsWordsTray =>
      'ridurre a icona, sfondo, icona, pulsante chiudi';
  @override
  String get settingsWordsFeatures =>
      'preset, preimpostazioni, attivare, disattivare, nascondere, '
      'semplificare';
  @override
  String get settingsWordsAbout =>
      'informazioni, versione, aiuto, guida, segnalare un problema';
  @override
  String get settingsWordsProperties => 'metadati, intestazione, campi';
  @override
  String get settingsWordsOcr => 'scansione, foto, testo dalle immagini';
  @override
  String get settingsWordsTranscription =>
      'voce, dettatura, parlato in testo, registrazione';
  @override
  String get settingsWordsTrash =>
      'recuperare, ripristinare, note eliminate, versioni precedenti';
  @override
  String get settingsWordsReminders => 'notifiche, avvisi, sveglia';
  @override
  String get settingsWordsNavigation =>
      'barra in basso, schede, menu, pagina iniziale';
  @override
  String get settingsWordsStudy =>
      'flashcard, ripetizione dilazionata, mazzi, ripasso, carte';
  @override
  String get settingsWordsIndex =>
      'riparare, note mancanti, la ricerca non trova';
  @override
  String get settingsWordsDictionaries =>
      'significato, definizione, vocabolario, cercare una parola';
  @override
  String get settingsToggleOn => 'Attivo';
  @override
  String get settingsToggleOff => 'Non attivo';
  @override
  String settingTurnOnFirst(String setting) => 'Prima attiva «$setting»';
  @override
  String get switchToWysiwygTooltip => 'Passa all’editor WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Passa al sorgente Markdown';
  @override
  String get switchToSourceLabel => 'Sorgente';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Aspetto e lettura';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Aspetto dell’editor';
  @override
  String get settingsEditorTidy => 'Pulizia del Markdown';
  @override
  String get settingsSectionReminders => 'Promemoria';
  @override
  String get keyboardShortcutsTitle => 'Scorciatoie da tastiera';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Libreria $name';
  @override
  String get settingsGroupLibraryHint => 'vale solo per questa libreria';
  @override
  String get settingsGroupAppHint => 'vale per tutte le librerie';
  @override
  String get settingsAreaGeneral => 'Generale';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Lingua, area di notifica, aggiornamenti'
      : 'Lingua, aggiornamenti';
  @override
  String get settingsAreaHelp => 'Aiuto e info';
  @override
  String get settingsHelpHint =>
      'Comandi, guida al Markdown, novità, diagnostica';
  @override
  String get settingsAppearanceHint => 'Testo, libri, fumetti';
  @override
  String get settingsSectionDiagnostics => 'Diagnostica';
  @override
  String get settingsAreaJournal => 'Diario e calendario';
  @override
  String get settingsJournalHint => 'Voci, eventi, promemoria';
  @override
  String get settingsAreaIndex => 'Indice e ricerca';
  @override
  String get settingsIndexHint => 'PDF e libri, riparazione dell’indice';
  @override
  String get settingsSectionSearchMisses => 'Se la ricerca non trova una nota';
  @override
  String get reindexSubtitle =>
      'Rilegge le note dal disco. Prova prima questo.';
  @override
  String get rebuildIndexSubtitle =>
      'Riparte da zero. Le note non vengono toccate.';
  @override
  String get settingsAreaTransfer => 'Importa, converti, esporta';
  @override
  String get settingsSectionImport => 'Importa';
  @override
  String get settingsSectionConvert => 'Converti';
  @override
  String get settingsSectionCalendars => 'Calendari';
  @override
  String get settingsScopeDevice => 'solo su questo dispositivo';
  @override
  String get settingsScopeLibrary => 'per questa libreria, su ogni dispositivo';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Cartelle e percorsi';
  @override
  String get settingsAreaTrashHistory => 'Cestino e cronologia';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Serve una tastiera fisica collegata';
  @override
  String get settingsSectionUpdates => 'Aggiornamenti';
  @override
  String get autoUpdateTitle => 'Aggiornamenti automatici';
  @override
  String get autoUpdateSubtitle =>
      'Controlla GitHub Releases all’avvio e ogni 6 ore';
  @override
  String get checkForUpdatesTitle => 'Controlla aggiornamenti';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version è disponibile';
  @override
  String get updateUpToDate => 'Niman è aggiornato';
  @override
  String get updateNoneFound => 'Ancora nessuna versione nuova trovata';
  @override
  String get updateCheckFailed => 'Controllo aggiornamenti non riuscito';
  @override
  String get updateInstallerStarted => 'Programma di installazione avviato';
  @override
  String updateDownloading(Object percent) => 'Download in corso… $percent%';
  @override
  String get updateLater => 'Più tardi';
  @override
  String get updateInstallPermissionTitle =>
      'Consenti l’installazione dell’aggiornamento';
  @override
  String get updateInstallPermissionBody =>
      'Android lo chiede una volta prima che Niman possa installare i propri '
      'aggiornamenti. Attiva «Consenti da questa fonte» per Niman e torna '
      'qui: l’installazione prosegue.';
  @override
  String get updateOpenSettings => 'Apri impostazioni';
  @override
  String get updateInstallerFailed =>
      'Il programma di installazione non si è aperto';
  @override
  String get updateInstallPermissionMissing =>
      'L’aggiornamento non può essere installato finché Niman non ha '
      'il permesso di installare app. Il file scaricato viene '
      'conservato: «Scarica» lo installa senza riscaricarlo.';
  @override
  String get updateReleasePage => 'Pagina della versione';
  @override
  String get updateTestingBuild =>
      'Le build di prova non si aggiornano da sole: installa la prossima a '
      'mano.';
  @override
  String get updateFromAppStore => "Niman si aggiorna dall'App Store.";
  @override
  String get updateFromReleasePage =>
      'Su un computer Niman non si aggiorna da solo: scarica la nuova '
      'versione da GitHub e installala come hai installato questa.';
  @override
  String get settingsSpellCheckTitle => 'Controlla ortografia';
  @override
  String get settingsSpellCheckSubtitle =>
      'Sottolinea le parole errate mentre scrivi.';
  @override
  String get spellCheckDictionaryTitle => 'Dizionario';
  @override
  String get spellCheckDictionarySystem => 'Predefinito di sistema';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Scegli dizionari';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Scegli ogni lingua in cui è scritta questa libreria. Una parola è '
      'corretta se la conosce almeno un dizionario scelto; senza scelte '
      'decide la lingua di sistema.';
  @override
  String get spellCheckNoDictionaries =>
      'Nessun dizionario trovato su questo sistema.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Controlla ortografia';
  @override
  String get spellCheckTitle => 'Ortografia';
  @override
  String get spellCheckEmpty => 'Nessun errore di ortografia.';
  @override
  String get spellLanguageLabel => 'Lingua della nota';
  @override
  String get spellLanguageAuto => 'Lingue della libreria';
  @override
  String get spellLanguageMissing =>
      'Nessun dizionario per questa lingua: la nota non viene '
      'controllata.';
  @override
  String get spellCheckUnavailable =>
      'hunspell non è installato su questo sistema.';
  @override
  String get spellCheckNoSuggestions => 'Nessun suggerimento';
  @override
  String spellCheckCount(int count) => '$count da rivedere';
  @override
  String spellCheckLine(int line) => 'riga $line';
  @override
  String get addWordToDictionary => 'Aggiungi al dizionario';
  @override
  String get spellCheckIgnore => 'Ignora';

  @override
  String indentWidthValue(int spaces) => '$spaces spazi';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Luminosità';
  @override
  String get themeBrightnessSubtitle =>
      'Chiara, scura o quella impostata sul dispositivo';
  @override
  String get themeBrightnessSystem => 'Sistema';
  @override
  String get themeBrightnessDay => 'Chiara';
  @override
  String get themeBrightnessNight => 'Scura';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sistema';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Temi';
  @override
  String get themesInUse => 'In uso';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nuovo tema';
  @override
  String get themeNewName => 'Nome';
  @override
  String get themeNewStartFrom => 'Parti da';
  @override
  String get themeNewRandom => 'Colori casuali';
  @override
  String get themeNameTaken => 'Esiste già un tema con questo nome';
  @override
  String themeDeleteBody(String name) =>
      'Eliminare «$name»? I suoi colori spariranno per sempre.';
  @override
  String get themeDuplicate => 'Duplica';
  @override
  String get themeMenuTooltip => 'Azioni del tema';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Modifica';
  @override
  String get themeEditorTitle => 'Modifica il tema';
  @override
  String get themeEditorChrome => 'Interfaccia';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Liste di attività (todo.txt)';
  @override
  String get themeEditorCalendar => 'Calendario';
  @override
  String get calendarNewEvent => 'Nuovo evento';
  @override
  String get calendarAdd => 'Aggiungi';
  @override
  String get calendarEndOptional => 'Fine facoltativa';
  @override
  String get calendarRemindMe => 'Ricordamelo';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min prima';
  @override
  String get calendarLinePreview => 'La riga, come verrà scritta';
  @override
  String get calendarAddEvent => 'Aggiungi evento';
  @override
  String get calendarOpenInFile => 'Apri in calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Promemoria alle $time';
  @override
  String get calendarEndsNever => 'Non finisce mai';
  @override
  String calendarEndsOn(String date) => 'Termina il $date';
  @override
  String get calendarSkipAction => 'Salta';
  @override
  String get calendarScopeEditTitle => 'Modifica evento ripetuto';
  @override
  String get calendarScopeDeleteTitle => 'Elimina evento ripetuto';
  @override
  String get calendarScopeThis => 'Solo questo evento';
  @override
  String get calendarScopeFollowing => 'Questo e i successivi';
  @override
  String get calendarScopeAll => 'Tutti gli eventi';
  @override
  String get calendarEventDay => 'Giorno';
  @override
  String get journalCalendarTitle => 'Calendario';
  @override
  String get journalCalendarNewTabTitle => 'Apri le voci in una nuova scheda';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Una voce aperta dal calendario ha una scheda sua invece di '
      'prendere il posto della nota aperta. Sul telefono tutte le note '
      'restano comunque aperte.';
  @override
  String get journalEventTimesTitle => 'Orari degli eventi';
  @override
  String get journalEventTimesSubtitle =>
      'Come scritti nel file, o come orologio nel tuo fuso';
  @override
  String get journalEventTimesWritten => 'Come scritti';
  @override
  String get journalEventTimesClock => 'Orologio';
  @override
  String get themeEditorRolesHint =>
      'Ogni colore porta il nome che usa il file esportato';
  @override
  String get themeEditorDiscardTitle => 'Annulla le modifiche';
  @override
  String get themeEditorDiscardBody =>
      'I colori che hai cambiato non vengono salvati';
  @override
  String get themeEditorDiscard => 'Annulla';
  @override
  String get themeEditorBadColor => 'Usa #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Esporta';
  @override
  String themeExportDone(String where) => 'Tema esportato in $where';
  @override
  String themeFileFailed(String error) =>
      'Non è stato possibile spostare il tema: $error';
  @override
  String get themeImport => 'Importa';
  @override
  String get themeImportInvalid => 'Questo file non è un tema di Niman';
  @override
  String themeImportVersion(int version) =>
      'Questo tema viene da un Niman più recente (versione $version)';
  @override
  String themeImportBadRole(String role) =>
      'Il file non dà alcun colore per «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Dimensione del testo dell’interfaccia';
  @override
  String get uiTextScaleSubtitle =>
      'L’albero, le schede e i dialoghi; oltre all’impostazione di '
      'sistema';
  @override
  String get noteTextScaleTitle => 'Dimensione del testo delle note';
  @override
  String get noteTextScaleSubtitle =>
      'L’editor e l’anteprima, che restano d’accordo';
  @override
  String get sourceFontTitle => 'Carattere dell’editor sorgente';
  @override
  String get sourceFontSubtitle =>
      'Il carattere con cui è composto il riquadro sorgente; l’anteprima '
      'mantiene quello della nota';
  @override
  String get sourceFontMonospace => 'Monospazio';
  @override
  String get sourceFontSansSerif => 'Senza grazie';
  @override
  String get sourceFontSerif => 'Con grazie';
  @override
  String get epubLookTitle => 'Aspetto dei libri';
  @override
  String get epubLookSubtitle =>
      'Tema, font e dimensione del testo dei libri EPUB, a parte le note';
  @override
  String get epubSameAsApp => "Come l'app";
  @override
  String get epubFontTitle => 'Font';
  @override
  String get epubFontSerif => 'Con grazie';
  @override
  String get epubFontSans => 'Senza grazie';
  @override
  String get epubFontMono => 'Monospazio';
  @override
  String get epubTextSizeTitle => 'Dimensione del testo';
  @override
  String get epubScopeThis => 'Questo libro';
  @override
  String get epubScopeAll => 'Tutti i libri';
  @override
  String get epubScopeThisHint =>
      'Ciò che cambi qui vale solo per questo libro';
  @override
  String get epubScopeAllHint => 'Per i libri che non hanno scelte loro';
  @override
  String get epubUseSharedLook => 'Usa i valori di tutti i libri';
  @override
  String get epubThemeForAll => 'Questa scheda vale per tutti i libri';
  @override
  String get epubTwoPagesTitle => 'Due pagine su schermo largo';
  @override
  String get epubHyphenateTitle => 'Sillabazione';
  @override
  String get epubHyphenateMissing =>
      'Non disponibile per la lingua di questo libro';
  @override
  String get epubIndentTitle => 'Rientro della prima riga';
  @override
  String get epubWeightTitle => 'Spessore del testo';
  @override
  String get epubWeightOnlyLiterata => 'Solo con Literata';
  @override
  String get epubTabText => 'Testo';
  @override
  String get epubTabParagraphs => 'Paragrafi';
  @override
  String get epubTabPage => 'Pagina';
  @override
  String get epubLetterSpacingTitle => 'Spazio tra le lettere';
  @override
  String get epubWordSpacingTitle => 'Spazio tra le parole';
  @override
  String get epubLineSpacingTitle => 'Interlinea';
  @override
  String get epubParagraphSpacingTitle => 'Spazio tra i paragrafi';
  @override
  String get epubMarginTitle => 'Margini';
  @override
  String get epubColumnAsNotes => 'Come le note';
  @override
  String get epubJustifyTitle => 'Testo giustificato';
  @override
  String get epubSpacingNone => 'Nessuno';
  @override
  String get epubResetTab => 'Ripristina questa scheda';
  @override
  String get epubColumnFull => 'Il testo riempie già lo schermo';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% del libro · capitolo $chapter di $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Capitolo ≈ $chapter · Libro ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Mostra l’avanzamento nel libro';
  @override
  String get epubProgressShowTime => 'Mostra il tempo che resta';
  @override
  String get epubProgressShowChapter => 'Mostra l’avanzamento nel capitolo';
  @override
  String get epubMoreTooltip => 'Altro sul libro';

  @override
  String get epubEditAction => 'Modifica il testo';

  @override
  String get epubEditFromHere => 'Modifica da qui';

  @override
  String get epubEditPreviousChapter => 'Capitolo precedente';

  @override
  String get epubEditNextChapter => 'Capitolo successivo';

  @override
  String get epubEditChecking =>
      'Verifica se questo libro può essere modificato…';

  @override
  String get epubEditNeedsLibrary =>
      'Aggiungi il libro alla libreria per modificarlo.';

  @override
  String get epubEditProtected =>
      'Questo libro è protetto (DRM): non può essere modificato.';

  @override
  String get epubEditSigned =>
      'Questo libro è firmato dall’editore: una modifica ne rovinerebbe la '
      'firma.';

  @override
  String get epubEditUnsupportedZip =>
      'Il file di questo libro è costruito in un modo che non permette di '
      'riscriverlo in sicurezza.';

  @override
  String get epubEditNotABook => 'Questo file non è un libro EPUB.';

  @override
  String get epubEditUnreadable =>
      'Non è stato possibile leggere questo libro per verificarlo.';

  @override
  String epubEditLocked(String reason) => 'Sola lettura: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Questo capitolo non può essere modificato: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Nessuna modifica'
      : count == 1
      ? '1 paragrafo modificato'
      : '$count paragrafi modificati';

  @override
  String get epubEditDraftKept => 'Bozza conservata su questo dispositivo';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 paragrafo da salvare' : '$count paragrafi da salvare';

  @override
  String get epubEditStripMerged =>
      'Il libro è cambiato dopo che hai scritto queste modifiche. Sono state '
      'applicate di nuovo dove il testo è lo stesso.';

  @override
  String get epubEditContinue => 'Continua a modificare';

  @override
  String get epubEditDiscard => 'Scarta';

  @override
  String get epubEditDiscardTitle => 'Scartare le modifiche?';

  @override
  String get epubEditDiscardBody =>
      'Le modifiche a questo libro non ancora salvate andranno perse. '
      'L’operazione non si può annullare.';

  @override
  String epubEditUnplacedBanner(int count) =>
      'Non è stato possibile collocare nel libro modificato $count dei tuoi '
      'paragrafi';

  @override
  String get epubEditShow => 'Mostra';

  @override
  String get epubEditUnplacedTitle =>
      'Paragrafi che non è stato possibile collocare';

  @override
  String get epubEditUnplacedBody =>
      'Il libro è cambiato dopo che li hai scritti. Restano qui finché non li '
      'metti dove vanno o li ignori.';

  @override
  String get epubEditCopy => 'Copia';

  @override
  String get epubEditDismiss => 'Ignora';

  @override
  String get epubEditBookChanged =>
      'Il libro è cambiato sul disco da quando è stato aperto. Viene riletto.';

  @override
  String get epubEditLoadFailed =>
      'Non è stato possibile aprire questo capitolo per la modifica.';

  @override
  String epubEditEditorLabel(String chapter) => 'Modifica di $chapter';

  @override
  String get epubEditLineBreak => 'A capo nel paragrafo';

  @override
  String get epubEditNewParagraph => 'Nuovo paragrafo';

  @override
  String get epubEditLeaveTitle => 'Uscire con modifiche non salvate?';

  @override
  String get epubEditLeaveBody =>
      'Le tue modifiche non sono ancora salvate nel libro. Conservale come '
      'bozza su questo dispositivo per continuare più tardi, oppure scartale: '
      'non si può annullare.';

  @override
  String get epubEditLeaveKeep => 'Conserva la bozza ed esci';

  @override
  String get epubEditPreviousChange => 'Modifica precedente';

  @override
  String get epubEditNextChange => 'Modifica successiva';

  @override
  String get epubEditNoChangeToShow =>
      'Niente da mostrare nel testo: le modifiche rimaste sono paragrafi che '
      'hai tolto.';

  @override
  String get epubEditReadTooltip =>
      'Torna alla lettura. Le tue modifiche restano come bozza su questo '
      'dispositivo.';

  @override
  String get epubEditSaveTooltip =>
      'Rivedi le modifiche, poi salvale nel libro';

  @override
  String get epubEditCancelTooltip =>
      'Esci dall’editor. Se ci sono modifiche, scegli tu che cosa farne.';

  @override
  String get epubReplaceTitle => 'Sostituisci nel libro';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 risultato' : '$hits risultati'} in '
      '${chapters == 1 ? '1 capitolo' : '$chapters capitoli'}';

  @override
  String epubReplaceChosen(int count) =>
      count == 1 ? '1 scelto' : '$count scelti';

  @override
  String get epubReplaceChooseAll => 'Scegli tutti i risultati';

  @override
  String get epubReplaceScope =>
      'Si cerca in titoli, paragrafi, elementi di elenco, citazioni e note a '
      'piè di pagina; non in tabelle e codice.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Sostituisci quello scelto' : 'Sostituisci i $count scelti';

  @override
  String epubReplaceRow(String before, String after) =>
      '«$before» diventa «$after»';

  @override
  String epubReplaceDone(int count) => 'Sostituiti: $count.';

  @override
  String epubReplaceLeft(int count) => 'Non sostituiti: $count';

  @override
  String get epubReplaceWhyLocked => 'in testo che non si può modificare';

  @override
  String get epubReplaceWhyChanged => 'il testo è cambiato nel frattempo';

  @override
  String get epubReplaceWhyEmpties => 'del paragrafo non resterebbe nulla';

  @override
  String get epubReplaceWhyLink => 'un link resterebbe senza parole';

  @override
  String get epubReplaceWhyUnwritable => 'lì le parole non si possono scrivere';

  @override
  String get epubReplaceWhyUnopened => 'il capitolo non si è potuto aprire';

  @override
  String get epubLockBytes =>
      'il suo testo non può essere riscritto byte per byte';

  @override
  String get epubLockNotXml => 'il capitolo non è ben formato';

  @override
  String get epubLockNoBody => 'il capitolo non ha un corpo';

  @override
  String get epubLockNotTraced =>
      'non è stato possibile trovare la sua posizione nel libro';

  @override
  String get epubLockSeveralElements => 'è composto da più elementi del libro';

  @override
  String get epubLockMergedCells => 'una tabella con celle unite';

  @override
  String get epubLockNestedTable => 'una tabella dentro una tabella';

  @override
  String get epubLockUnevenRows =>
      'una tabella le cui righe hanno un numero diverso di celle';

  @override
  String get epubLockSvg => 'un disegno vettoriale';

  @override
  String get epubLockFormula => 'una formula';

  @override
  String get epubLockForeign =>
      'contiene un elemento che il testo non può conservare';

  @override
  String get epubLockMissingPicture => 'un’immagine che il libro non ha';

  @override
  String get epubLockCode => 'codice';

  @override
  String get epubLockTerm => 'un termine di un elenco di definizioni';

  @override
  String get epubLockCallout => 'un riquadro o un diagramma';

  @override
  String get epubLockTextAfterList => 'parole dopo un elenco annidato';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'un blocco HTML';

  @override
  String get epubLockLinkDefinition => 'una definizione di link';

  @override
  String get epubLockColumns => 'colonne';

  @override
  String get epubLockAppBlock => 'un blocco che un libro non può contenere';

  @override
  String get epubLockContents => 'l’indice del libro';

  @override
  String epubFailNotStorable(String what) =>
      'Un libro non può memorizzare questo: $what.';

  @override
  String get epubFailNoteAdded =>
      'Non è possibile aggiungere una nota a piè di pagina: quelle di un '
      'capitolo appartengono al libro.';

  @override
  String get epubFailNoteStillCited =>
      'Il testo di una nota a piè di pagina è stato tolto mentre il capitolo '
      'la cita ancora.';

  @override
  String get epubFailDanglingNote =>
      'C’è un riferimento a una nota a piè di pagina che non esiste.';

  @override
  String get epubFailTableColumns =>
      'Le colonne di una tabella non possono essere aggiunte o tolte.';

  @override
  String get epubFailTableAlignment =>
      'Le colonne di una tabella non possono avere un allineamento.';

  @override
  String get epubFailTaskBox =>
      'Una casella di controllo non può essere aggiunta a una voce di elenco '
      'né tolta.';

  @override
  String get epubFailKindChange =>
      'Un blocco non può diventare questo tipo di blocco.';

  @override
  String get epubFailNoPlace => 'Nel capitolo non c’è posto per questo blocco.';

  @override
  String get epubFailFormatting =>
      'La formattazione di questo paragrafo non può essere cambiata.';

  @override
  String get epubFailRunsMerge =>
      'Toglierlo unirebbe in un solo paragrafo il testo che lo precede e '
      'quello che lo segue.';

  @override
  String get epubFailItemShape =>
      'Una voce di elenco o una nota a piè di pagina può contenere un solo '
      'blocco.';

  @override
  String get epubFailEmptyChapter => 'Il capitolo resterebbe senza testo.';

  @override
  String get epubFailUnreadable =>
      'Un blocco del libro non è stato letto in modo sicuro.';

  @override
  String get epubFailMismatch =>
      'Il capitolo non verrebbe riletto così com’è stato scritto.';

  @override
  String get epubFailMalformed => 'Il capitolo non sarebbe ben formato.';

  @override
  String get epubEditElsewhere => 'Questo libro è in modifica altrove.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 paragrafo modificato in «$book»'
      : '$count paragrafi modificati in «$book»';

  @override
  String get epubReviewWorking => 'Lettura delle tue modifiche…';

  @override
  String get epubReviewKindChanged => 'Modificato';

  @override
  String get epubReviewKindReformatted => 'Formattazione modificata';

  @override
  String get epubReviewKindAdded => 'Aggiunto';

  @override
  String get epubReviewKindRemoved => 'Tolto';

  @override
  String get epubReviewKindMoved => 'Spostato';

  @override
  String get epubReviewBefore => 'Prima';

  @override
  String get epubReviewAfter => 'Dopo';

  @override
  String get epubReviewUndo => 'Annulla questa modifica';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 segno nelle tue note viene aggiornato'
      : '$count segni nelle tue note vengono aggiornati';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 segno resta nella sua nota, senza più posto nel libro'
      : '$count segni restano nelle loro note, senza più posto nel libro';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 evidenziazione segue il testo'
      : '$count evidenziazioni seguono il testo';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 annotazione segue il testo'
      : '$count annotazioni seguono il testo';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 segnalibro segue il testo'
      : '$count segnalibri seguono il testo';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 link a questo libro viene aggiornato'
      : '$count link a questo libro vengono aggiornati';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 passaggio non ha più posto nel libro. La sua evidenziazione resta '
            'nella nota.'
      : '$count passaggi non hanno più posto nel libro. Le loro '
            'evidenziazioni restano nelle note.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: «$quote»';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citazione che hai modificato nelle tue note viene lasciata così '
            'com’è.'
      : '$count citazioni che hai modificato nelle tue note vengono lasciate '
            'così come sono.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 nota non è stata letta. Si riprova al salvataggio.'
      : '$count note non sono state lette. Si riprova al salvataggio.';

  @override
  String get epubReviewTrash =>
      'Il libro com’era va nel cestino, da cui puoi ripristinarlo.';

  @override
  String epubReviewSyncSize(String size) =>
      'La sincronizzazione invierà di nuovo l’intero file ($size).';

  @override
  String get epubReviewNoTrash =>
      'Il cestino è disattivato: non c’è modo di tornare al libro com’era.';

  @override
  String get epubReviewNoTrashConfirm => 'Salva senza via di ritorno';

  @override
  String get epubReviewCannot => 'Questo paragrafo non può essere scritto';

  @override
  String get epubReviewGoTo => 'Vai al paragrafo';

  @override
  String get epubReviewSave => 'Salva nel libro';

  @override
  String get epubReviewDiscardAll => 'Scarta tutto';

  @override
  String get epubReviewKeepWriting => 'Continua a scrivere';

  @override
  String get epubCoverMenu => 'Imposta copertina…';

  @override
  String get epubCoverTitle => 'Imposta copertina';

  @override
  String get epubCoverCurrent => 'Copertina attuale';

  @override
  String get epubCoverNew => 'Nuova copertina';

  @override
  String get epubCoverChoose => 'Scegli un’immagine…';

  @override
  String get epubCoverFromLibrary => 'Dalla libreria…';

  @override
  String get epubCoverPaste => 'Incolla un’immagine';

  @override
  String get epubCoverLink => 'Indirizzo di un’immagine';

  @override
  String get epubCoverClipboardEmpty => 'Negli appunti non c’è un’immagine.';

  @override
  String get epubCoverNotAPicture =>
      'Questa non è un’immagine che Niman sa leggere.';

  @override
  String get epubCoverTooLarge => 'Questa immagine è troppo grande.';

  @override
  String get epubRewriteUnsaved =>
      'Questo libro è in modifica o ha modifiche non salvate. Salvale o '
      'scartale, poi riprova.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Nel frattempo il libro è cambiato sul disco e non è stato scritto '
      'nulla. Riprova.';

  @override
  String get epubCoverSet => 'Copertina impostata.';

  @override
  String get epubCoverSetTrash =>
      'Copertina impostata. Il libro com’era è nel cestino.';

  @override
  String get epubDetailsMenu => 'Modifica dettagli…';

  @override
  String get epubDetailsTitle => 'Modifica dettagli';

  @override
  String get epubDetailsTitleMissing => 'Un libro ha bisogno di un titolo.';

  @override
  String get epubDetailsAddAuthor => 'Aggiungi autore';

  @override
  String get epubDetailsSortedAs => 'Ordinato come';

  @override
  String get epubDetailsNumber => 'Numero';

  @override
  String get epubDetailsNumberWrong => 'Scrivi un numero, per esempio 3 o 2.5.';

  @override
  String get epubDetailsYear => 'Anno';

  @override
  String get epubDetailsYearWrong =>
      'Scrivi l’anno in cifre, per esempio 1923.';

  @override
  String get epubDetailsPublisher => 'Editore';

  @override
  String get epubDetailsLanguageWrong =>
      'Scrivi il codice di una lingua, per esempio it, en o pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identificatore: $id';

  @override
  String get epubDetailsSubjects => 'Argomenti';

  @override
  String get epubDetailsAddSubject => 'Aggiungi un argomento';

  @override
  String get epubDetailsDescriptionNote =>
      'Questa descrizione ha una formattazione, che si perde se la modifichi.';

  @override
  String get epubDetailsSavedTrash =>
      'Salvato nel libro. Il libro com’era è nel cestino.';

  @override
  String get epubContentsDamaged =>
      'L’indice di questo libro è in un file con degli errori e non si può '
      'modificare.';

  @override
  String get epubContentsEdit => 'Modifica l’indice';

  @override
  String get epubContentsNone => 'Questo libro non ha un indice.';

  @override
  String get epubContentsAddHere => 'Aggiungi una voce qui';

  @override
  String get epubContentsFind => 'Trova i titoli nel testo';

  @override
  String get epubContentsNoHeadings =>
      'Il testo non ha titoli che non siano già nell’indice.';

  @override
  String get epubContentsNote =>
      'Togliere una voce non toglie il capitolo: il testo, le evidenziazioni '
      'e i link restano dove sono.';

  @override
  String get epubContentsNotShown =>
      'Non si vede durante la lettura: non ha un titolo o non apre nulla.';

  @override
  String get epubContentsFromText => 'Dal testo';

  @override
  String get epubContentsDiffers =>
      'Questo libro ha due indici, per i lettori nuovi e per quelli vecchi, '
      'e non dicono lo stesso. Una volta salvati, sì.';

  @override
  String get epubContentsOnlyStart =>
      'In questo capitolo non si può segnare nulla, quindi la voce si apre '
      'al suo inizio.';

  @override
  String get epubContentsEmpty => 'Un indice ha bisogno di almeno una voce.';

  @override
  String epubContentsLevel(int level) => 'Livello $level';

  @override
  String get shelfDescriptionMore => 'Mostra tutto';

  @override
  String get shelfDescriptionLess => 'Mostra meno';

  @override
  String get epubReviewUnplacedNote => 'Non collocato: resta nella tua bozza';

  @override
  String get epubReviewEmpty => 'Non c’è niente da salvare.';

  @override
  String get epubReviewBroken =>
      'Non è stato possibile esaminare le modifiche.';

  @override
  String get epubReviewBrokenChanged =>
      'Il libro è cambiato sul disco. Torna all’editor: il libro verrà '
      'riletto.';

  @override
  String get epubSaving => 'Salvataggio…';

  @override
  String get epubSaved => 'Salvato nel libro.';

  @override
  String get epubSaveChanged =>
      'Il libro è cambiato sul disco mentre scrivevi. Le tue modifiche sono '
      'state applicate al suo nuovo testo: rivedile e salva di nuovo.';

  @override
  String get epubSaveUnverified =>
      'Il nuovo libro non corrispondeva al vecchio, quindi non è stato '
      'cambiato nulla.';

  @override
  String get epubSaveRefused =>
      'Questo libro non può più essere modificato, quindi non è stato '
      'cambiato nulla.';

  @override
  String get epubSaveUnwritable =>
      'Non è stato possibile scrivere il libro: manca spazio o permesso. Non '
      'è stato cambiato nulla.';

  @override
  String get epubSaveStale =>
      'Il testo è cambiato mentre le modifiche venivano controllate. Rivedile '
      'e salva di nuovo.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Il libro è salvato, ma 1 nota non ha potuto essere aggiornata.'
      : 'Il libro è salvato, ma $count note non hanno potuto essere '
            'aggiornate.';

  @override
  String get epubSaveTryAgain => 'Riprova';

  @override
  String get epubSaveUnexpected =>
      'Non è stato possibile salvare il libro. Non è stato cambiato nulla; i '
      'dettagli sono nel log.';

  @override
  String get epubShowControlsHint => 'Mostra i comandi';
  @override
  String get epubStatusClockTitle => 'Ora a schermo intero';
  @override
  String get epubStatusBatteryTitle => 'Batteria a schermo intero';
  @override
  String get epubStatusSubtitle => 'Mentre leggi un libro a schermo intero';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Leggi ad alta voce';
  @override
  String get readAloudFromHere => 'Leggi ad alta voce da qui';
  @override
  String get readAloudStop => 'Ferma la lettura';
  @override
  String get readAloudPrevious => 'Paragrafo precedente';
  @override
  String get readAloudNext => 'Paragrafo successivo';
  @override
  String get readAloudPause => 'Pausa';
  @override
  String get readAloudResume => 'Riprendi';
  @override
  String readAloudSpeed(String speed) => 'Velocità $speed';
  @override
  String get readAloudSpeedTitle => 'Velocità';
  @override
  String get readAloudVoice => 'Voce';
  @override
  String get readAloudVoiceTitle => 'Voce e velocità';
  @override
  String readAloudVoiceNumber(int n) => 'Voce $n';
  @override
  String get readAloudDefault => 'Voce predefinita';
  @override
  String get readAloudLanguage => 'Lingua';
  @override
  String get readAloudFromBook => 'dal libro';
  @override
  String get readAloudOnDevice => 'sul dispositivo';
  @override
  String get readAloudNeedsNetwork => 'richiede la rete';
  @override
  String readAloudListen(String voice) => 'Ascolta: $voice';
  @override
  String get readAloudSettings => 'Impostazioni di sintesi vocale';
  @override
  String get readAloudBackToVoice => 'Torna alla voce';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · paragrafo $paragraph di $paragraphs';
  @override
  String get readAloudPaused => 'In pausa';
  @override
  String get readAloudDeviceVoice => 'voce del dispositivo';
  @override
  String readAloudNoVoiceTitle(String language) => 'Nessuna voce in $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Questo libro è in $language, ma sul dispositivo non c’è una voce per '
      'questa lingua. Puoi installarla dalle impostazioni di sintesi vocale '
      'del sistema, oppure farlo leggere con la voce predefinita.';
  @override
  String get readAloudUseDefault => 'Usa la voce predefinita';
  @override
  String get readAloudInstallVoice => 'Installa una voce';
  @override
  String get readAloudSample => 'Così legge questa voce.';
  @override
  String get readAloudChannel => 'Lettura ad alta voce';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formato dei link';
  @override
  String get linkTypeSubtitle => 'Cosa inserisce il pulsante link dell’editor';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Aggiorna i link dopo uno spostamento o una rinomina';
  @override
  String get linkUpdateSubtitle =>
      'Cosa succede ai link che puntano a una nota o a una cartella '
      'rinominata o spostata';
  @override
  String get linkUpdateAutomatic => 'Automaticamente';
  @override
  String get linkUpdateAsk => 'Chiedi ogni volta';
  @override
  String get linkUpdateNever => 'Mai';
  @override
  String get linkUpdateAskTitle => 'Aggiornare i link?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Note che rimandano a ciò che è stato spostato: $notes. Aggiornare i '
      'loro link?';
  @override
  String get linkUpdateConfirm => 'Aggiorna';
  @override
  String get linkUpdateKeep => 'Lascia invariati';
  @override
  String get newItemLocationTitle => 'Le nuove note e cartelle vanno in';
  @override
  String get newItemLocationRoot => 'Radice della libreria';
  @override
  String get newItemLocationOpenNote => 'Cartella della nota aperta';
  @override
  String get indentWidthTitle => 'Ampiezza del rientro';
  @override
  String get indentWidthSubtitle =>
      'Spazi aggiunti per ogni livello di rientro nell’editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Lingua';
  @override
  String get languageSubtitle => 'La lingua dei testi dell’app';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get weekStartTitle => 'Primo giorno della settimana';
  @override
  String get weekStartSubtitle =>
      'Da dove i calendari iniziano la settimana. Quello di sistema per '
      'impostazione predefinita; un giorno scelto qui vale su ogni '
      'dispositivo della libreria.';
  @override
  String get weekStartSystem => 'Sistema';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Aggiungi un elemento';
  @override
  String get listAddTooltip => 'Aggiungi un elemento';
  @override
  String get listEmpty => 'Nessun elemento per ora';
  @override
  String get listDragHandleLabel => 'Riordina l’elemento';
  @override
  String get shoppingListName => 'Lista della spesa';
  @override
  String get checklistName => 'Checklist';
  @override
  String get shoppingQuantityLabel => 'Quantità';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Nessuna registrazione per ora';
  @override
  String get audioRecord => 'Registra';
  @override
  String get audioStop => 'Ferma';
  @override
  String get audioPlay => 'Riproduci';
  @override
  String get audioDelete => 'Elimina registrazione';
  @override
  String get audioImport => 'Importa un file audio';
  @override
  String get audioRecording => 'Registrazione…';
  @override
  String get audioPermissionDenied =>
      'Permesso del microfono negato — serve per registrare.';
  @override
  String get newAudioNoteTitle => 'Nuova nota vocale';
  @override
  String get newAudioNoteDefault => 'La mia registrazione';
  @override
  String get showAudioTooltip => 'Mostra registrazioni';
  @override
  String get audioMessageHint => 'Scrivi una nota…';
  @override
  String get audioSend => 'Invia';
  @override
  String get audioRename => 'Rinomina registrazione';
  @override
  String get audioDescriptionHint => 'Descrivi questa registrazione…';
  @override
  String get audioEditDescription => 'Modifica descrizione';
  @override
  String get audioCopyDescription => 'Copia descrizione';
  @override
  String get audioDescriptionCopied => 'Descrizione copiata';
  @override
  String get audioDeleteNote => 'Elimina nota';
  @override
  String get audioEditNote => 'Modifica nota';
  @override
  String get audioPause => 'Pausa';
  @override
  String get audioSpeed => 'Velocità di riproduzione';
  @override
  String get audioEditTitle => 'Modifica titolo';
  @override
  String get audioTitleHint => 'Dai un titolo alla registrazione…';
  @override
  String audioUntitled(int n) => 'Registrazione $n';
  @override
  String get audioMoreActions => 'Altre azioni';
  @override
  String get audioDiscardRecording => 'Scarta registrazione';
  @override
  String get audioPauseRecording => 'Metti in pausa la registrazione';
  @override
  String get audioResumeRecording => 'Riprendi la registrazione';
  @override
  String get audioRecordingPaused => 'In pausa';
  @override
  String get audioSavingRecording => 'Salvataggio…';

  @override
  String get audioSlideUpToLock => 'Scorri su per bloccare';
  @override
  String get audioPlayFailed => 'Impossibile riprodurre l’audio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Nota rapida';
  @override
  String get trayOpen => 'Apri Niman';
  @override
  String get trayQuit => 'Esci';
  @override
  String get closeToTrayTitle => 'Chiudi nell’area di notifica';
  @override
  String get closeToTraySubtitle =>
      'La × della finestra nasconde Niman e lo lascia in esecuzione, così i '
      'promemoria continuano ad arrivare. Si esce dal menu dell’icona.';
  @override
  String get shortcutNewTodo => 'Nuova attività';
  @override
  String get shortcutNewNote => 'Nuova nota';
  @override
  String get shortcutNewList => 'Nuova lista';
  @override
  String get shortcutNewAudio => 'Nuova nota vocale';
  @override
  String get shortcutToggleSidebar => 'Mostra o nascondi l’albero dei file';
  @override
  String get shortcutCloseTab => 'Chiudi la nota corrente';
  @override
  String get shortcutReopenTab => 'Riapri la scheda chiusa';
  @override
  String get shortcutNextTab => 'Nota aperta successiva';
  @override
  String get shortcutPreviousTab => 'Nota aperta precedente';
  @override
  String get shortcutNoteBack => 'Indietro';
  @override
  String get shortcutNoteForward => 'Avanti';
  @override
  String get shortcutEditorSection => 'Nell’editor';
  @override
  String get shortcutFormatSection => 'Formattazione';
  @override
  String get shortcutCursorSection => 'Cursore e selezione';
  @override
  String get cursorWordLeft => 'Parola a sinistra';
  @override
  String get cursorWordRight => 'Parola a destra';
  @override
  String get cursorRowStart => 'Inizio della riga visiva';
  @override
  String get cursorRowEnd => 'Fine della riga visiva';
  @override
  String get cursorLineStart => 'Inizio della riga';
  @override
  String get cursorLineEnd => 'Fine della riga';
  @override
  String get cursorNoteStart => 'Inizio della nota';
  @override
  String get cursorNoteEnd => 'Fine della nota';
  @override
  String get cursorParagraphUp => 'Paragrafo precedente';
  @override
  String get cursorParagraphDown => 'Paragrafo successivo';
  @override
  String get cursorPageUp => 'Pagina su';
  @override
  String get cursorPageDown => 'Pagina giù';
  @override
  String get cursorDeleteWordBefore => 'Elimina parola prima';
  @override
  String get cursorDeleteWordAfter => 'Elimina parola dopo';
  @override
  String get cursorDeleteToLineStart => 'Elimina fino a inizio riga';
  @override
  String get cursorDeleteToLineEnd => 'Elimina fino a fine riga';
  @override
  String cursorSelect(String what) => 'Seleziona: $what';
  @override
  String get shortcutFind => 'Trova';
  @override
  String get shortcutReplace => 'Trova e sostituisci';
  @override
  String get shortcutSavingNote =>
      'Le modifiche si salvano da sole: non c’è una scorciatoia per '
      'salvare.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Caricamento…';
  @override
  String get noteStatusSaving => 'Salvataggio…';
  @override
  String get noteStatusUnsaved => 'Non salvato';
  @override
  String get noteStatusSaved => 'Salvato';
  @override
  String get noteStatusError => 'Errore';
  @override
  String get noteStatusSaveFailed => 'Non salvata · riprova';
  @override
  String get noteSaveFailedSnack =>
      'Impossibile salvare la nota. Niman riproverà.';
  @override
  String get noteStatusGone => 'Non è sul disco · salva di nuovo';
  @override
  String get noteGoneSnack =>
      'Questa nota non è più sul disco. Il suo testo resta qui: tocca '
      'lo stato per salvarla di nuovo.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Impossibile salvare "$name". Il suo testo resta in memoria.';
  @override
  String get noteChangedOnDisk =>
      'Un altro programma ha modificato questa nota. Quella versione è '
      'conservata nella cronologia.';
  @override
  String get noteNotText =>
      'Questo file non è una nota di testo, quindi '
      'Niman non può mostrarlo qui.';
  @override
  String get noteReadAsWindows1252 =>
      'Questo file non è UTF-8, quindi è stato letto come Windows-1252. '
      'Salvandolo verrà scritto in UTF-8.';
  @override
  String get noteLoadFailed => 'Impossibile aprire questa nota.';
  @override
  String get noteLoadMissing => 'Il file di questa nota non è più sul disco.';
  @override
  String get noteLoadDenied =>
      'Niman non ha il permesso di leggere questa nota.';
  @override
  String get noteLoadLocked =>
      'Un altro programma sta usando questa nota. Riprova tra un momento.';
  @override
  String wordCount(int count) => count == 1 ? '1 parola' : '$count parole';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Obiettivo di parole: $count / $goal';
  @override
  String get outlineTooltip => 'Struttura';
  @override
  String get outlineNoHeadings => 'Nessun titolo';
  @override
  String get outlineNoTitle => '(senza titolo)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Grassetto';
  @override
  String get toolbarItalic => 'Corsivo';
  @override
  String get toolbarStrikethrough => 'Barrato';

  @override
  String get toolbarHighlight => 'Evidenziato';
  @override
  String get toolbarSuperscript => 'Apice';
  @override
  String get toolbarUnderline => 'Sottolineato';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Blocco di codice';
  @override
  String get toolbarImage => 'Inserisci immagine';
  @override
  String get toolbarTable => 'Tabella';

  @override
  String get toolbarColumns => 'Colonne';

  @override
  String get columnsLeft => 'Colonna sinistra';

  @override
  String get columnsRight => 'Colonna destra';
  @override
  String get tableRow => 'Riga';
  @override
  String get tableColumn => 'Colonna';
  @override
  String get tableAddRowAbove => 'Aggiungi riga sopra';
  @override
  String get tableAddRowBelow => 'Aggiungi riga sotto';
  @override
  String get tableMoveRowUp => 'Sposta riga su';
  @override
  String get tableMoveRowDown => 'Sposta riga giù';
  @override
  String get tableDuplicateRow => 'Duplica riga';
  @override
  String get tableDeleteRow => 'Elimina riga';
  @override
  String get tableAddColumnLeft => 'Aggiungi colonna a sinistra';
  @override
  String get tableAddColumnRight => 'Aggiungi colonna a destra';
  @override
  String get tableMoveColumnLeft => 'Sposta colonna a sinistra';
  @override
  String get tableMoveColumnRight => 'Sposta colonna a destra';
  @override
  String get tableAlignLeft => 'Allinea a sinistra';
  @override
  String get tableAlignCenter => 'Allinea al centro';
  @override
  String get tableAlignRight => 'Allinea a destra';
  @override
  String get tableDuplicateColumn => 'Duplica colonna';
  @override
  String get tableDeleteColumn => 'Elimina colonna';
  @override
  String get tableSortAscending => 'Ordina per colonna (A → Z)';
  @override
  String get tableSortDescending => 'Ordina per colonna (Z → A)';
  @override
  String get tableAddRow => 'Aggiungi riga';
  @override
  String get tableAddColumn => 'Aggiungi colonna';
  @override
  String get cheatsheetTitle => 'Guida rapida al Markdown';
  @override
  String get cheatsheetCopy => 'Copia';
  @override
  String get cheatsheetCopied => 'Copiato';
  @override
  String get copyCode => 'Copia il codice';
  @override
  String get codeCopied => 'Codice copiato';
  @override
  String get cheatsheetInsert => 'Inserisci nella nota';
  @override
  String get cheatHeadings => 'Titoli';
  @override
  String get cheatEmphasis => 'Grassetto, corsivo, barrato';
  @override
  String get cheatHtmlFormats => 'Sottolineato, apice, pedice';
  @override
  String get cheatLists => 'Elenchi';
  @override
  String get cheatChecklists => 'Liste di controllo';
  @override
  String get cheatQuotes => 'Citazioni';

  @override
  String get cheatCallouts => 'Callout';
  @override
  String get cheatLinks => 'Link';
  @override
  String get cheatWikilinks => 'Link alle note';
  @override
  String get cheatEmbeds => 'Immagini e incorporamenti';
  @override
  String get cheatTags => 'Tag';
  @override
  String get cheatInlineCode => 'Codice in una frase';
  @override
  String get cheatCodeBlocks => 'Blocchi di codice';
  @override
  String get cheatMath => 'Matematica';
  @override
  String get cheatTables => 'Tabelle';

  @override
  String get cheatColumns => 'Colonne';
  @override
  String get cheatFootnotes => 'Note a piè di pagina';
  @override
  String get cheatRule => 'Linea orizzontale';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadati EPUB';
  @override
  String get cheatTemplates => 'Segnaposto dei modelli';
  @override
  String get menuAddLink => 'Aggiungi link';
  @override
  String get menuAddExternalLink => 'Aggiungi link esterno';
  @override
  String get menuOpenLink => 'Apri link';
  @override
  String get menuCopyLink => 'Copia link';
  @override
  String get menuFormat => 'Formato';
  @override
  String get menuParagraph => 'Paragrafo';
  @override
  String get menuInsert => 'Inserisci';
  @override
  String get menuBody => 'Testo normale';
  @override
  String get formatSubscript => 'Pedice';
  @override
  String get formatInlineCode => 'Codice';
  @override
  String get insertFootnote => 'Nota a piè di pagina';
  @override
  String get insertCallout => 'Callout';
  @override
  String get insertRule => 'Linea orizzontale';
  @override
  String get insertCodeBlock => 'Blocco di codice';
  @override
  String get insertMathBlock => 'Blocco matematico';
  @override
  String get menuHeadingWord => 'Titolo';
  @override
  String get toolbarHeading => 'Titolo';
  @override
  String get toolbarList => 'Elenco';
  @override
  String get toolbarOrderedList => 'Elenco numerato';
  @override
  String get toolbarChecklist => 'Lista di controllo';
  @override
  String get toolbarQuote => 'Citazione';
  @override
  String get toolbarIndent => 'Aumenta rientro';
  @override
  String get toolbarOutdent => 'Riduci rientro';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Strumenti';
  @override
  String get formatPanelOpen => 'Pannello formato';
  @override
  String get toolbarInlineMath => 'Formula in linea';
  @override
  String get toolbarEmbedNote => 'Incorpora una nota';
  @override
  String get formatPanelBack => 'Torna alla tastiera';
  @override
  String get formatPanelBody => 'Testo';
  @override
  String get formatPanelImage => 'Immagine';
  @override
  String get formatPanelNoImage =>
      'Fuori da una libreria non c’è dove copiare l’immagine';
  @override
  String get editorToolsTitle => "Strumenti dell'editor";
  @override
  String get toolCountListTitle => 'Conta una lista';
  @override
  String get toolCountListSubtitle =>
      'Somma quello che le righe elencano, come lista di spunta';
  @override
  String get toolCountListNeedsList =>
      'Questa nota non ha nessuna lista da contare';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Leggi ogni riga come';
  @override
  String get tallyCutDash => 'Nome - valori';
  @override
  String get tallyCutColon => 'Nome: valori';
  @override
  String get tallyCutCommas => 'Valori separati da virgola';
  @override
  String get tallyCutWhole => 'Tutta la riga, come un solo valore';
  @override
  String get tallySortLabel => 'Ordine';
  @override
  String get tallySortCount => 'Prima i più numerosi';
  @override
  String get tallySortAlphabetical => 'Alfabetico';
  @override
  String get tallySortFirstSeen => "Nell'ordine della lista";
  @override
  String get tallyInsert => 'Inserisci';
  @override
  String get tallyUpdate => 'Aggiorna';
  @override
  String get tallyNothingToCount => "Qui non c'è niente da contare";
  @override
  String get headingDialogTitle => 'Livello del titolo';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Barra dell’editor';
  @override
  String get toolbarSettingsHint =>
      'Trascina per riordinare; l’occhio mostra o nasconde un pulsante.';
  @override
  String get toolbarShowButton => 'Mostra';
  @override
  String get toolbarHideButton => 'Nascondi';
  @override
  String get toolbarResetOrder => 'Ripristina predefiniti';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Mostra anteprima';
  @override
  String get showEditorTooltip => 'Mostra editor';
  @override
  String get noteModeEdit => 'Modifica';
  @override
  String get noteModeRead => 'Lettura';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Cerca nelle note';
  @override
  String get searchModeWords => 'Parole';
  @override
  String get searchModeContains => 'Contiene';
  @override
  String get searchEmptyHint =>
      'Scrivi per cercare nella libreria. Aggiungi filtri come #tag, '
      'in:cartella o status:draft; il pulsante ? mostra la sintassi';
  @override
  String get searchTooShortHint => 'Scrivi almeno 2 caratteri';
  @override
  String get searchBooksTitle => 'Cerca dentro PDF e libri';
  @override
  String get searchBooksSubtitle =>
      'Legge in background il testo dei PDF e degli EPUB della '
      'libreria, perché la ricerca possa trovarlo. Richiede da minuti '
      'a ore, e le parole restano in un file solo su questo '
      'dispositivo.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Libri letti: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Non leggibili: $count';
  @override
  String get searchBooksNone => 'Nessun PDF o EPUB nella libreria';
  @override
  String get searchNoMatches => 'Nessuna corrispondenza';
  @override
  String get searchLoadMore => 'Mostra altri';
  @override
  String get searchFiltersTooltip => 'Filtri';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Cartella';
  @override
  String get searchFilterModifiedSince => 'Modificata dopo';
  @override
  String get searchFilterModifiedBefore => 'Modificata prima';
  @override
  String get searchFilterCreatedSince => 'Creata dopo';
  @override
  String get searchFilterCreatedBefore => 'Creata prima';
  @override
  String get searchFilterHasLinks => 'Ha collegamenti';
  @override
  String get searchFilterHasTasks => 'Ha attività da fare';
  @override
  String get searchFilterType => 'Tipo di nota';
  @override
  String get searchFilterLinksTo => 'Collegate a';
  @override
  String get searchOrderRelevance => 'Pertinenza';
  @override
  String get searchHelpTitle => 'Sintassi di ricerca';
  @override
  String get searchHelpWords =>
      "Entrambe le parole; l'ultima anche come inizio di parola";
  @override
  String get searchHelpPhrase => 'La frase esatta';
  @override
  String get searchHelpNot => 'Senza la parola';
  @override
  String get searchHelpOr => "L'una o l'altra (OR in maiuscolo)";
  @override
  String get searchHelpTag => 'Ha il tag';
  @override
  String get searchHelpField =>
      'Campo del frontmatter (vale anche status = draft)';
  @override
  String get searchHelpFolder => 'Dentro la cartella';
  @override
  String get searchHelpDates =>
      'Modificata o creata: anno, mese o giorno, con > < >= <=';
  @override
  String get searchHelpCompare =>
      'note per il numero o la data in una proprietà, anche 18..30';
  @override
  String get searchHelpSort =>
      'nell’ordine di una proprietà; con il meno, prima i maggiori';
  @override
  String get searchHelpLinks => "Ha un collegamento a un'altra nota";
  @override
  String get searchHelpType => 'Note di quel tipo';
  @override
  String get searchHelpLinksTo => 'Note che rimandano alla nota';
  @override
  String get searchHelpNotes =>
      'OR unisce due parole o due filtri; tra una parola e un filtro è solo la '
      'parola OR.';
  @override
  String get searchInFolderAction => 'Cerca in questa cartella';
  @override
  String get searchRecentTitle => 'Ricerche recenti';
  @override
  String get searchSavedTitle => 'Ricerche salvate';
  @override
  String get searchRemoveRecent => 'Rimuovi dalle ricerche recenti';
  @override
  String get searchSaveQuery => 'Salva questa ricerca';
  @override
  String get searchUnsaveQuery => 'Rimuovi dalle ricerche salvate';
  @override
  String get searchSavedMoveToTop => 'Sposta in cima';
  @override
  String get searchStop => 'Ferma';
  @override
  String searchScanning(int scanned, int total) =>
      'Ricerca… $scanned di $total note';
  @override
  String searchShowingFirst(int shown, int total) => 'Primi $shown di $total';
  @override
  String searchTasksAndEvents(int count) => 'Attività ed eventi · $count';
  @override
  String searchInBooks(int count) => 'Nei libri · $count';
  @override
  String searchBookPage(String page) => 'Pagina $page';
  @override
  String searchNotes(int count) => 'Note · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 corrispondenza' : '$count corrispondenze';
  @override
  String searchMatchesAtLeast(int count) => '$count+ corrispondenze';
  @override
  String get searchMatchesFurther => 'Corrispondenze più avanti';
  @override
  String get searchLookingInIndex => "Cerco tra le parole dell'indice…";
  @override
  String get searchInsideWords =>
      'Nessuna parola intera trovata — mostro le '
      'corrispondenze dentro le parole';
  @override
  String get searchNoWholeWords => 'Nessuna parola intera trovata';
  @override
  String get searchInsideWordsScan =>
      'Cerca dentro le parole (legge tutte le note)';
  @override
  String searchDidYouMean(String text) => 'Intendevi $text?';
  @override
  String searchGoal(String scope) => 'Obiettivo $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Sostituisci…';
  @override
  String get replaceInNoteAction => 'Sostituisci in questa nota…';
  @override
  String get replaceInThisNote => 'Sostituisci in questa nota';
  @override
  String get replaceWithLabel => 'Sostituisci con';
  @override
  String get replaceCaseSensitive => 'Distingui maiuscole';
  @override
  String get replaceWholeWordsHint =>
      'si sostituiscono solo le parole intere esatte';
  @override
  String get replaceConfirm => 'Sostituisci';
  @override
  String get replaceCancel => 'Chiudi';
  @override
  String get replaceUnavailable => 'La sostituzione non è disponibile ora';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'si sostituisce ogni occorrenza del testo, anche dentro le parole';
  @override
  String get replaceRegexHint =>
      r"l'espressione è letta una riga alla volta; $1 inserisce un gruppo";
  @override
  String replaceRegexInvalid(String message) =>
      'Espressione non valida: $message';

  @override
  String get replaceRegexEmpty =>
      "L'espressione può non corrispondere a nessun testo, quindi "
      'sostituirebbe ovunque: falla corrispondere a del testo';
  @override
  String replaceScopeCapped(int count) =>
      "nelle prime $count note trovate: l'anteprima si ferma qui, la "
      'sostituzione raggiunge ogni nota';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Trova nella nota';
  @override
  String get editorFindHint => 'Trova';
  @override
  String get editorReplaceHint => 'Sostituisci';
  @override
  String get editorFindCaseTooltip => 'Distingui maiuscole';
  @override
  String get editorFindWholeWordTooltip => 'Parola intera';
  @override
  String get editorFindRegexTooltip => 'Espressione regolare';
  @override
  String get editorFindInSelectionTooltip => 'Nella selezione';
  @override
  String get editorFindPreserveCaseTooltip => 'Mantieni maiuscole';
  @override
  String get editorFindInvalidPattern => 'Modello non valido';
  @override
  String get editorFindPreviousTooltip => 'Corrispondenza precedente';
  @override
  String get editorFindNextTooltip => 'Corrispondenza successiva';
  @override
  String get editorFindCloseTooltip => 'Chiudi la ricerca';
  @override
  String get readerFindListTooltip => 'Tutte le occorrenze';
  @override
  String get readerContentsFilter => 'Filtra i titoli';
  @override
  String get editorFindReplaceModeTooltip => 'Modalità sostituzione';
  @override
  String get editorReplaceOneTooltip => 'Sostituisci questa';
  @override
  String get editorReplaceAllTooltip => 'Sostituisci tutte';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tag';
  @override
  String get tagsTitle => 'Tag';
  @override
  String get tagsEmpty =>
      'Nessun tag per ora — aggiungi un #tag o i tag nel frontmatter';
  @override
  String get tagsBackTooltip => 'Torna alla ricerca';
  @override
  String get tagsNotesEmpty => 'Nessuna nota con questo tag';
  @override
  String tagsNotesCapped(int limit) =>
      'Sono elencate solo le prime $limit — cerca il tag per restringere';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Rinomina tag';
  @override
  String get tagRenameField => 'Nuovo nome';
  @override
  String tagRenameCount(int notes) => '$notes note verranno riscritte';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag esiste già: i due tag verranno uniti';
  @override
  String get tagRenameMergeAction => 'Unisci';
  @override
  String get tagRenameInvalid =>
      'Un tag è fatto di lettere, cifre, _ e -, con / tra le sue parti';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Rinominato in #$tag in $notes note';
  @override
  String tagRenameFailed(int failed) => ' ($failed non scrivibili)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Il titolo "$from" ora è "$to": aggiornare i link in $notes note?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings titoli sono stati rinominati: aggiornare i link in $notes '
      'note?';
  @override
  String get headingLinksUpdate => 'Aggiorna i link';
  @override
  String headingLinksDone(int notes) => 'Link aggiornati in $notes note';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Menzioni senza link';
  @override
  String get unlinkedMentionsEmpty =>
      "Nessun'altra nota nomina questa senza collegarla";
  @override
  String get unlinkedMentionsLink => 'Collega';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Link non trovato';
  @override
  String get headingNotFoundTitle => 'Titolo non trovato';
  @override
  String get blockNotFoundTitle => 'Blocco non trovato';
  @override
  String get ambiguousLinkTitle => 'Più note corrispondono';
  @override
  String get linksToNoteTitle => 'Link a questa nota';
  @override
  String get linksToNoteEmpty => 'Nessuna nota rimanda qui';
  @override
  String get linksToNoteEmbed => 'incorporata';
  @override
  String get linksToNoteFurther => 'Citata più in basso';
  @override
  String linksUpdating(int done, int total) =>
      'Aggiornamento dei link: $done di $total';
  @override
  String get openLinkFailed => 'Impossibile aprire il link';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'La nota non esiste';
  @override
  String missingNoteDialogBody(String path) => 'Creare «$path»?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Fatte';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Tutte le date';
  @override
  String get todoFilter => 'Filtra';
  @override
  String get todoNoTokens => 'Nessun token in questa lista';
  @override
  String get todoEmptyOpen => 'Nessuna attività da fare';
  @override
  String get todoEmptyFiltered => 'Nessuna attività corrisponde';
  @override
  String get todoTitle => 'Attività';
  @override
  String get todoAddTooltip => 'Aggiungi attività';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Il formato todo.txt';
  @override
  String get todoHelpTooltip => 'Guida al formato';
  @override
  String get todoHelpIntro =>
      'Le tue attività sono un unico file di testo, una per riga. Niman '
      'scrive la sintassi per te, ma non nasconde niente: puoi '
      'modificare il file in qualsiasi editor e Niman lo rilegge.';
  @override
  String get todoHelpFilesTitle => 'I due file';
  @override
  String get todoHelpFilesBody =>
      'Le attività da fare stanno in todo.txt alla radice della libreria. '
      'Completandone una, la riga passa in done.txt, così todo.txt '
      'resta corto. Se una riga completata torna in todo.txt, Niman '
      'la archivia alla lettura successiva.';
  @override
  String get todoHelpLineTitle => 'Anatomia di una riga';
  @override
  String get todoHelpLineBody =>
      'Tutto ciò che precede la descrizione è facoltativo e va in '
      'quest’ordine:';
  @override
  String get todoHelpDoneBody =>
      'Segna l’attività come fatta. Niman la aggiunge quando spunti la '
      'casella.';
  @override
  String get todoHelpPriority => 'da (A) a (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Priorità. A è la più alta. Compare come pastiglia nella lista.';
  @override
  String get todoHelpDatesBody =>
      'Data di completamento, poi data di creazione. Con una sola data è '
      'quella di creazione, a meno che la riga inizi con x.';
  @override
  String get todoHelpTokensTitle => 'Progetti, contesti e tag';
  @override
  String get todoHelpTokensBody =>
      'In qualsiasi punto della descrizione, una parola con uno di questi '
      'prefissi diventa una pastiglia con cui filtrare. Niente è '
      'predefinito: un token esiste appena lo scrivi.';
  @override
  String get todoHelpProjectBody =>
      'Di cosa fa parte l’attività, per esempio +cucina o +tesi.';
  @override
  String get todoHelpContextBody =>
      'Dove o come la farai, per esempio @casa o @telefonate.';
  @override
  String get todoHelpHashtagBody =>
      'Un’etichetta libera, per tutto ciò che gli altri due non coprono.';
  @override
  String get todoHelpTagsTitle => 'Date e promemoria';
  @override
  String get todoHelpTagsBody =>
      'Sono tag chiave:valore. Niman li scrive dalla finestra '
      'dell’attività e li legge ovunque compaiano nella riga.';
  @override
  String get todoHelpDueBody =>
      'La scadenza. Guida la pastiglia colorata e i filtri per data.';
  @override
  String get todoHelpRemBody =>
      'Quando inviare una notifica, nella tua ora locale. Arriva anche a '
      'schermo spento e con l’app chiusa.';
  @override
  String get todoHelpRemDesktop =>
      'Su desktop Niman deve essere aperto al momento giusto: il promemoria '
      'compare mentre l’app è aperta, e nulla scatta a app chiusa.';
  @override
  String get todoHelpOtherBody =>
      'Conservati esattamente come scritti, così i tag di altre app '
      'todo.txt sopravvivono al giro. Niman non li interpreta, rec: '
      'compreso: un’attività ricorrente non viene ancora ripetuta.';
  @override
  String get todoHelpEditTitle => 'Modifiche fuori da Niman';
  @override
  String get todoHelpEditBody =>
      'Un’attività che non hai toccato viene riscritta byte per byte, '
      'spaziature strane comprese. Se modifichi una riga, Niman '
      'riscrive solo quella in forma canonica e lascia stare il resto.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Aggiungi attività';
  @override
  String get todoEditTitle => 'Modifica attività';
  @override
  String get todoDescriptionHint => 'Descrizione';
  @override
  String get todoCancel => 'Annulla';
  @override
  String get todoSave => 'Salva';
  @override
  String get todoEditAction => 'Modifica';
  @override
  String get todoDeleteAction => 'Elimina';
  @override
  String get todoSetDue => 'Imposta scadenza';
  @override
  String get todoDueTomorrow => 'Domani';
  @override
  String get todoDueNextWeek => 'Tra una settimana';
  @override
  String get todoPickDate => 'Scegli una data…';
  @override
  String get todoQuickAddHint =>
      'Aggiungi un’attività — +progetto @contesto due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Scadute';
  @override
  String get todoDueToday => 'Oggi';
  @override
  String get todoDueNext7 => 'Prossimi 7 giorni';
  @override
  String get todoDueNoDate => 'Senza data';
  @override
  String get todoSectionLater => 'Più avanti';
  @override
  String todoSectionPriority(String letter) => 'Priorità $letter';
  @override
  String get todoSectionNoPriority => 'Senza priorità';
  @override
  String get todoClearFilters => 'Azzera';
  @override
  String todoFilteredCount(int shown, int total) => '$shown di $total';
  @override
  String todoFilterActive(int count) => 'Filtra · $count';
  @override
  String todoDoneOn(String date) => 'Completato $date';
  @override
  String get todoRowDue => 'Scade';
  @override
  String get todoRowDueToday => 'Scade oggi';
  @override
  String get todoSortTooltip => 'Ordina';
  @override
  String get todoSortDue => 'Scadenza';
  @override
  String get todoSortPriority => 'Priorità';
  @override
  String get todoSortCreation => 'Data di creazione';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Nessuna';
  @override
  String get todoMorePriorities => 'Altre…';
  @override
  String get todoPriorityTitle => 'Priorità';
  @override
  String get todoNoDueDate => 'Nessuna scadenza';
  @override
  String get todoNoReminder => 'Nessun promemoria';
  @override
  String get todoAddProject => '+ Progetto';
  @override
  String get todoAddContext => '@ Contesto';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Progetti';
  @override
  String get todoColumnContexts => 'Contesti';
  @override
  String get todoColumnTags => 'Tag';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Promemoria attività';
  @override
  String get todoReminderChannelDescription =>
      'Avvisi programmati per le attività con un orario di promemoria.';
  @override
  String get todoReminderBody => 'Promemoria';
  @override
  String get todoReminderFallbackTitle => 'Promemoria attività';
  @override
  String get todoReminderBlocked =>
      'Le notifiche sono disattivate, quindi i promemoria non compaiono.';
  @override
  String get todoReminderBattery =>
      'L’utilizzo in background è disattivato per Niman. Il sistema non '
      'avvia l’app in background, quindi un promemoria non può scattare. '
      'Consenti l’utilizzo in background nelle impostazioni batteria di '
      'Niman.';
  @override
  String get todoReminderInexact =>
      'Questo dispositivo non consente sveglie esatte, quindi un '
      'promemoria può arrivare con qualche minuto di ritardo a schermo '
      'spento.';
  @override
  String get reminderShowTokensTitle => 'Tag nelle notifiche dei promemoria';
  @override
  String get reminderShowTokensSubtitle =>
      'Mantiene +progetto, @contesto e #tag nella notifica. Se è disattivato, '
      'solo il testo dell’attività.';
  @override
  String get todoReminderFixAction => 'Apri impostazioni';
  @override
  String get todoReminderDismissAction => 'Ignora';
  @override
  String get todoReminderDue => 'Scade';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Annulla';
  @override
  String get actionDownload => 'Scarica';
  @override
  String get actionCreate => 'Crea';
  @override
  String get actionNew => 'Nuovo';
  @override
  String get actionSave => 'Salva';
  @override
  String get actionClear => 'Svuota';
  @override
  String get actionChoose => 'Scegli';
  @override
  String get actionDelete => 'Elimina';
  @override
  String get actionRename => 'Rinomina';
  @override
  String get renameNameInvalid =>
      'Il nome contiene un carattere che il file system rifiuta.';
  @override
  String renameNameTaken(String name) => 'In questa cartella c’è già “$name”.';
  @override
  String get actionMove => 'Sposta';
  @override
  String get actionDuplicate => 'Duplica';
  @override
  String get saveAndClose => 'Salva e chiudi';
  @override
  String get closeUnsavedTitle => 'Modifiche non salvate';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return "'${names.first}' ha modifiche non ancora salvate. "
          'Salvarle prima di chiudere?';
    }
    return '${names.length} note hanno modifiche non ancora salvate. '
        'Salvarle prima di chiudere?';
  }

  @override
  String get closeSaveFailed => 'Salvataggio fallito: ancora aperta.';
  @override
  String get actionRestore => 'Ripristina';
  @override
  String get actionEmpty => 'Svuota';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Nascondi il pannello';
  @override
  String get showSidebarTooltip => 'Mostra il pannello';
  @override
  String get windowMinimizeTooltip => 'Riduci a icona';
  @override
  String get windowMaximizeTooltip => 'Ingrandisci';
  @override
  String get windowRestoreTooltip => 'Ripristina';
  @override
  String get windowCloseTooltip => 'Chiudi';
  @override
  String get tabFiles => 'Note';
  @override
  String get tabSearch => 'Cerca';
  @override
  String get tabSettings => 'Impostazioni';
  @override
  String get quickNoteTitle => 'Nota rapida';
  @override
  String get treeEmpty => 'Nessuna nota';
  @override
  String get railHidePlace => 'Nascondi dalla barra';
  @override
  String get emptyLibraryTitle => 'Qui non c’è ancora nulla';
  @override
  String get emptyLibraryBody =>
      'Ogni nota è un file Markdown nella cartella che hai scelto.';
  @override
  String get emptyLibraryWrite => 'Scrivi la prima nota';
  @override
  String get emptyLibraryWriteHint => 'Dalle un nome e comincia a scrivere';
  @override
  String get emptyLibraryImportFolderHint => 'Anche un vault di Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Importa da Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Dal file esportato';
  @override
  String get selectANote => 'Seleziona una nota';
  @override
  String get showListTooltip => 'Mostra elenco';
  @override
  String get editRawTooltip => 'Modifica il sorgente';

  @override
  String get sortLastModified => 'Ultima modifica';

  @override
  String get sortDateCreated => 'Data di creazione';

  @override
  String get sortSize => 'Dimensione';

  @override
  String get sortAscending => 'Crescente';

  @override
  String get sortDescending => 'Decrescente';
  @override
  String get viewList => 'Elenco';
  @override
  String get viewGrid => 'Griglia';
  @override
  String get viewGroup => 'Vista';
  @override
  String get folderUpTooltip => 'Su (Alt+Su)';
  @override
  String get breadcrumbMoreTooltip => 'Altre cartelle';
  @override
  String get libraryCrumb => 'Libreria';
  @override
  String folderEmpty(String name) => 'Ancora niente in $name';
  @override
  String get folderEmptyHint =>
      'Tocca + per creare qui una nota o una cartella.';
  @override
  String get newNoteTitle => 'Nuova nota';
  @override
  String get newItemTooltip => 'Nuovo';
  @override
  String get closeMenuTooltip => 'Chiudi';
  @override
  String get shellActionFailed => 'Impossibile completare l’azione';
  @override
  String get newFolderTitle => 'Nuova cartella';
  @override
  String get newNoteSameFolder => 'Nuova nota nella stessa cartella';
  @override
  String get newFromTemplateSameFolder =>
      'Nuova da modello nella stessa cartella';
  @override
  String trashOriginalPath(String path) => 'era in $path';
  @override
  String get trashOriginalRoot => 'era in radice della libreria';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 elemento' : '$count elementi';
  @override
  String get newNoteHere => 'Nuova nota qui';
  @override
  String get newAudioNoteHere => 'Nuova nota vocale qui';
  @override
  String get newSlidesHere => 'Nuova presentazione qui';
  @override
  String get newFlashcardsHere => 'Nuove flashcard qui';
  @override
  String get newFolderHere => 'Nuova cartella qui';
  @override
  String get newListNoteTitle => 'Nuova lista';
  @override
  String get newListNoteDefault => 'La mia lista';
  @override
  String get setAsQuickNote => 'Imposta come nota rapida';
  @override
  String get currentQuickNote => 'Nota rapida attuale';
  @override
  String pinnedSectionCount(int count) => 'Fissate · $count';
  @override
  String get templateFolderTitle => 'Cartella dei modelli';
  @override
  String get newFromTemplateTitle => 'Nuova da modello';
  @override
  String get newFromTemplateHere => 'Nuova da modello qui';
  @override
  String get templateOpenFailed => 'Impossibile aprire il modello';
  @override
  String get templateFormTitle => 'Compila il modello';
  @override
  String get templateFormBacklink => 'Collegata da';
  @override
  String get templateFormNoNote => 'Nessuna nota';
  @override
  String get templateFormPickNote => 'Scegli la nota';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Segnaposto dei modelli';
  @override
  String get templateHelpSubtitle =>
      'Data, titolo e gli altri valori da sostituire';
  @override
  String get quickNoteSubtitle => 'La nota che apre la scheda Nota rapida';
  @override
  String get listFolderSubtitle => 'Le nuove liste di cose da fare';
  @override
  String get templateFolderSubtitle => 'Da cui pesca «Nuova da modello»';
  @override
  String get attachmentsFolderSubtitle =>
      'Immagini e audio inseriti in una nota';
  @override
  String get templateHelpIntro =>
      'Un modello è una nota come le altre, con dei buchi dentro. Creare '
      'una nota da un modello ne copia il testo e riempie i buchi.';
  @override
  String get templateHelpUnknown =>
      'Un segnaposto che Niman non conosce resta scritto com’è, così un '
      'errore di battitura si vede nella nota invece di mangiarsi una '
      'riga in silenzio.';
  @override
  String get templateHelpValuesTitle => 'Valori';
  @override
  String get templateHelpTitleBody =>
      'Il nome con cui la nota sta per essere creata.';
  @override
  String get templateHelpDateBody =>
      'Oggi, e l’ora adesso. Entrambi accettano un formato: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'La data e l’ora insieme.';
  @override
  String get templateHelpUuidBody =>
      'Un identificatore nuovo, diverso a ogni occorrenza.';
  @override
  String get templateHelpCounterBody =>
      'Un numero che cresce per nome, conservato tra i riavvii: la prima '
      'nota scrive 1, la successiva 2. Lo stesso nome in una nota scrive '
      'lo stesso numero; da combinare con |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Mette il cursore qui quando la nota viene creata; il marcatore non '
      'viene scritto. Vince il primo marcatore, niente filtri, solo note '
      'nuove — e la tastiera si apre anche con auto-focus spento.';
  @override
  String get templateHelpDatesTitle => 'Scrivere una data';
  @override
  String get templateHelpDatesBody =>
      'Questi stanno per le parti della data dentro un formato. Tutto il '
      'resto è letterale, e anche il testo fra apici singoli lo è. I '
      'nomi di mese e di giorno seguono la lingua dell’app.';
  @override
  String get templateHelpYear => 'l’anno: 2026, 26';
  @override
  String get templateHelpMonth => 'il mese: 03, 3, marzo, mar';
  @override
  String get templateHelpDay => 'il giorno: 09, 9, lunedì, lun';
  @override
  String get templateHelpTime => 'ore, minuti, secondi';
  @override
  String get templateHelpWeek => 'la settimana ISO e il trimestre: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtri';
  @override
  String get templateHelpFiltersBody =>
      'Un valore può essere seguito da filtri, applicati da sinistra a '
      'destra.';
  @override
  String get templateHelpCaseBody =>
      'Maiuscolo, minuscolo, e l’iniziale di ogni parola — una parola che '
      'hai scritto tu con la maiuscola resta com’è.';
  @override
  String get templateHelpSlugBody =>
      'La forma da link del testo, per costruire un wikilink.';
  @override
  String get templateHelpPadBody =>
      'Toglie gli spazi ai lati; riempie di zeri fino a una larghezza; usa '
      'un ripiego quando il valore è vuoto.';
  @override
  String get templateHelpShiftBody =>
      'Sposta una data di giorni, settimane, mesi o anni — la lezione della '
      'settimana prossima, il file del mese scorso.';
  @override
  String get templateHelpSnapBody =>
      'Porta una data all’inizio o alla fine della sua settimana, del mese '
      'o dell’anno.';
  @override
  String get templateHelpAskTitle => 'Chiedere qualcosa';
  @override
  String get templateHelpAskBody =>
      'Prima che la nota venga creata compare un modulo, una casella per '
      'domanda, più una per il collegamento se il modello lo vuole. '
      'La stessa etichetta due volte è una domanda sola, e la '
      'risposta riempie ogni occorrenza — cartella e nome del file '
      'compresi.';
  @override
  String get templateHelpAskFieldBody =>
      'Una casella in cui scrivere; il testo dopo i secondi due punti è '
      'quello con cui parte.';
  @override
  String get templateHelpChoiceBody =>
      'Una scelta da una lista, separata da virgole.';
  @override
  String get templateHelpWhereTitle => 'Dove va la nota';
  @override
  String get templateHelpWhereBody =>
      'Questi non sono testo: sono istruzioni, e stanno in un blocco '
      'niman: nel frontmatter del modello stesso. Il blocco viene '
      'eseguito e poi rimosso, quindi non compare mai nella nota. I '
      'loro valori possono contenere segnaposto.';
  @override
  String get templateHelpFolderBody =>
      'La cartella in cui la nota viene creata, creata se non esiste. Senza '
      'di essa la nota finisce dove eri tu.';
  @override
  String get templateHelpFilenameBody =>
      'Come si chiama la nota. A un modello che lo dichiara non viene '
      'chiesto il nome.';
  @override
  String get templateHelpAppendBody =>
      'Aggiunge alla nota se esiste già, invece di crearne una seconda. È '
      'quello che trasforma un mese di riunioni in un solo file.';
  @override
  String get templateHelpOpenBody =>
      'Cosa succede quando la nota esiste: l’editor (il valore '
      'predefinito), l’anteprima, o niente — la nota viene archiviata e '
      'tu resti dove eri.';
  @override
  String get templateHelpAroundTitle => 'Da dove arriva';
  @override
  String get templateHelpParentBody =>
      'Una nota che scegli nel modulo, che ti propone quella sullo schermo; '
      'scrivi [[{{parent}}]] per un link che ci riporta.';
  @override
  String get templateHelpFolderValueBody =>
      'La cartella in cui la nota è finita.';
  @override
  String get templateHelpProjectBody =>
      'La cartella del progetto in cui nasce la nota; vuota fuori da un '
      'progetto.';
  @override
  String get templateHelpClipboardBody =>
      'Cosa c’è negli appunti, e la selezione dell’editor se la nota è '
      'partita da una.';
  @override
  String get templateHelpIncludeTitle => 'Riusare un pezzo';
  @override
  String get templateHelpIncludeBody =>
      'Incolla un altro modello, così dieci modelli possono condividere una '
      'sola checklist. Viene cercato prima nella cartella dei modelli, e '
      'il .md si può omettere. Le sue domande finiscono nello stesso '
      'modulo.';
  @override
  String get templateHelpExampleTitle => 'Tutto insieme';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ nessun modello “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” include sé stesso';
  @override
  String includeTooDeep(String path) =>
      '⚠ “$path” è annidato troppo in profondità';
  @override
  String get frontmatterTitle => 'Proprietà';
  @override
  String get frontmatterPanelTitle => 'Pannello delle proprietà';
  @override
  String get frontmatterPanelSubtitle =>
      'Mostra le proprietà della nota sopra di essa. Chiuso finché '
      'non lo apri.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Pannello delle proprietà nel sorgente';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Mostralo anche sopra il testo sorgente, dove il blocco '
      'frontmatter si vede già.';

  @override
  String get convertHtmlOnPasteTitle => "Converti l'HTML all'incolla";

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Il testo copiato da una pagina web viene incollato come Markdown. '
      'Il comando «Incolla come Markdown» incolla allora il testo '
      'semplice.';
  @override
  String get smartTypographyTitle => 'Tipografia intelligente';
  @override
  String get smartTypographySubtitle =>
      'Scrivendo, le virgolette dritte diventano tipografiche '
      'secondo la lingua della nota, -- un trattino en, --- un '
      'trattino em e ... i puntini di sospensione. Mai nel codice, '
      'nelle formule o nelle proprietà.';
  @override
  String get frontmatterShowRaw => 'YAML grezzo';
  @override
  String get frontmatterShowFields => 'Campi';
  @override
  String get frontmatterAddField => 'Aggiungi una proprietà';
  @override
  String get frontmatterNewField => 'Nuova proprietà';
  @override
  String get frontmatterEditField => 'Modifica proprietà';
  @override
  String get frontmatterKeyLabel => 'Chiave';
  @override
  String get frontmatterValueLabel => 'Valore';
  @override
  String get frontmatterTypeLabel => 'Tipo';
  @override
  String get frontmatterListHint => 'Separa le voci con le virgole';
  @override
  String get frontmatterRemoveField => 'Rimuovi proprietà';
  @override
  String get frontmatterNoFields => 'Nessuna proprietà';
  @override
  String get frontmatterKeyUnavailable =>
      'Questa proprietà esiste già e non si può modificare qui.';
  @override
  String get frontmatterTypeText => 'testo';
  @override
  String get frontmatterTypeNumber => 'numero';
  @override
  String get frontmatterTypeDate => 'data';
  @override
  String get frontmatterTypeBoolean => 'booleano';
  @override
  String get frontmatterTypeList => 'elenco';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter non letto: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Il frontmatter di “$template” non è stato letto, quindi la sua '
      'cartella e il nome del file non hanno fatto nulla: $reason';
  @override
  String get templatePickerTitle => 'Scegli un modello';
  @override
  String templatePickerEmpty(String folder) =>
      'Nessun modello. Metti una nota in $folder/ e diventa un modello.';

  // Tree actions.
  @override
  String get actionPin => 'Fissa in alto';
  @override
  String get actionUnpin => 'Non fissare più';
  @override
  String get pinToWidget => 'Fissa nel widget';
  @override
  String get pinnedForWidget =>
      'Fissata: ora aggiungi il widget Nota alla schermata home';
  @override
  String get pinWidgetUnavailable => 'I widget sono disponibili su Android';

  @override
  String get widgetOffTodo => 'Le attività sono disattivate in questa libreria';
  @override
  String get widgetOffStudy => 'Lo studio è disattivato in questa libreria';
  @override
  String get widgetOffWidgets =>
      'I widget della schermata Home sono disattivati in questa libreria';
  @override
  String get widgetOpenFeatures => 'Apri Funzioni';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Mostra nel file manager';
  @override
  String get openInDefaultApp => 'Apri con l’app predefinita';
  @override
  String get newTab => 'Nuova scheda';
  @override
  String get launcherRecent => 'Note recenti';
  @override
  String get openNotesTooltip => 'Note aperte';
  @override
  String get closeTabTooltip => 'Chiudi';
  @override
  String get openInNewTab => 'Apri in una nuova scheda';
  @override
  String get splitRight => 'Dividi a destra';
  @override
  String get splitDown => 'Dividi in basso';
  @override
  String get moveToOtherPane => 'Sposta nell’altro pannello';
  @override
  String get openBeside => 'Apri di lato';
  @override
  String get actionOpen => 'Apri';
  @override
  String get revealInTree => 'Mostra nell’albero';
  @override
  String get closeAllNotes => 'Chiudi tutte';
  @override
  String get tabCloseOthers => 'Chiudi le altre';
  @override
  String get tabCloseToRight => 'Chiudi a destra';
  @override
  String get copyPathAction => 'Copia percorso';
  @override
  String get copyAsWikilinkAction => 'Copia come wikilink';
  @override
  String get sidePanelTooltip => 'Mostra o nascondi il pannello laterale';
  @override
  String get historyAllVersions => 'Tutte le versioni';
  @override
  String get commandPaletteTitle => 'Palette dei comandi';
  @override
  String get goToNoteTitle => 'Vai alla nota';
  @override
  String get paletteGroupNote => 'Nota';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Vista';
  @override
  String get paletteGroupLibrary => 'Libreria';
  @override
  String get paletteGroupGoTo => 'Vai a';
  @override
  String get appMenuTooltip => 'Menu';
  @override
  String get appMenuHelp => 'Aiuto';
  @override
  String get macMenuWindow => 'Finestra';
  @override
  String get paletteGroupJournal => 'Diario';
  @override
  String get journalToday => 'Voce di oggi';
  @override
  String get journalPrevious => 'Voce precedente';
  @override
  String get journalNext => 'Voce successiva';
  @override
  String get commandNeedJournalEntry => 'Serve una voce del diario aperta';
  @override
  String journalCreateAsk(String day) =>
      "Non c'è ancora una voce per $day. Crearla?";
  @override
  String journalTemplateMissing(String path) =>
      'Il modello del diario $path non si può leggere: la voce è stata '
      'creata senza.';
  @override
  String get journalIntro =>
      'Una nota al giorno, creata da un modello la prima volta che apri quel '
      'giorno. Queste impostazioni viaggiano con la libreria.';
  @override
  String get journalFolderTitle => 'Cartella del diario';
  @override
  String get journalFolderSubtitle => 'Dove vanno le voci';
  @override
  String get journalEntryNameTitle => 'Nome della voce';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM o M, DD o D per la data; / crea una cartella; il testo 'tra "
      "apici' resta com'è";
  @override
  String journalEntryNamePreview(String path) => 'Voce di oggi: $path';
  @override
  String get journalEntryNameInvalid =>
      'Servono YYYY, un mese (MM o M) e un giorno (DD o D), e niente che un '
      'nome di file non possa contenere';
  @override
  String get journalTemplateTitle => 'Modello';
  @override
  String get journalTemplateSubtitle => 'Con cosa inizia una voce nuova';
  @override
  String get journalTemplateNone => 'Nessuno: un titolo con la data';
  @override
  String get journalDayStartTitle => 'Un nuovo giorno inizia alle';
  @override
  String get journalDayStartSubtitle =>
      'Fai tardi? Alle 04:00 la notte resta sul giorno prima';
  @override
  String get journalRecent => 'Recenti';
  @override
  String journalStreak(int days) => 'Serie in giorni: $days';
  @override
  String get journalOnThisDay => 'In questo giorno';
  @override
  String get journalWeeklyReview => 'Revisione settimanale';
  @override
  String get journalTasksDone => 'Attività completate';
  @override
  String get journalWeekEmpty => 'Niente questa settimana';
  @override
  String get journalNoEntry => 'Nessuna voce per questo giorno';
  @override
  String get journalOpenEntry => 'Apri';
  @override
  String get journalNewEntry => 'Nuova voce del diario';
  @override
  String get journalShowCalendar => 'Mostra il calendario';
  @override
  String get journalFabToday => 'Voce di oggi del diario';
  @override
  String get journalEvents => 'Eventi';
  @override
  String get journalDayEntry => 'Voce del giorno';
  @override
  String get journalDayTasks => 'Attività del giorno';
  @override
  String journalWeek(int week) => 'Settimana $week';
  @override
  String journalDueOn(String day) => 'In scadenza $day';
  @override
  String get commandsTitle => 'Comandi';
  @override
  String get commandsIntro =>
      'La palette dei comandi offre solo i comandi che si possono eseguire '
      'dove sei. Qui ci sono tutti, e quando compare ciascuno.';
  @override
  String get commandsKeysNote =>
      'Qui non si modifica nulla. I tasti sono quelli impostati in '
      'Scorciatoie da tastiera e seguono ogni modifica fatta lì.';
  @override
  String get commandsOpenShortcuts =>
      'Cambia i tasti in Scorciatoie da tastiera';
  @override
  String get commandsChangeKeyTooltip => 'Cambia in Scorciatoie da tastiera';
  @override
  String get commandsSubtitle =>
      'Cosa può eseguire la palette dei comandi, e quando';
  @override
  String get keyboardShortcutsSubtitle => 'Cambia i tasti di ogni comando';
  @override
  String get commandNeedNone => 'Sempre disponibile';
  @override
  String get commandNeedOpenNote => 'Serve una nota aperta';
  @override
  String get commandNeedTextNote => 'Serve una nota di testo aperta';
  @override
  String get commandNeedProseNote => 'Serve una nota in prosa';
  @override
  String get commandNeedWideWindow => 'Solo con finestra larga';
  @override
  String get commandNeedDesktop => 'Solo desktop';
  @override
  String get commandNeedNotInZen => 'Non in modalità Zen';
  @override
  String get commandNeedZenRoom => 'Desktop, con una nota aperta in una scheda';
  @override
  String get commandNeedPreview =>
      "Con l'anteprima attiva, su una nota di testo";
  @override
  String get commandNeedTwoEditors => 'Con entrambi gli editor abilitati';
  @override
  String get searchBoxLabel => 'Cerca o esegui';
  @override
  String get searchCloseTooltip => 'Chiudi la ricerca';
  @override
  String get paletteAll => 'Tutto';
  @override
  String get paletteShowAllBeside => 'Mostra tutti i risultati a lato';
  @override
  String get paletteShowAll => 'Mostra tutti i risultati';
  @override
  String paletteNewNote(String text) => 'Nuova nota «$text»';
  @override
  String get paletteFilterFooter => 'tab per filtrare';
  @override
  String get paletteHint => 'Cerca note, attività e comandi';
  @override
  String get paletteNoResults => 'Nessun risultato';
  @override
  String get paletteCommands => 'Comandi';
  @override
  String get paletteNotes => 'Note';
  @override
  String get paletteFooter =>
      '↑↓ per spostarti · ↵ per usare · esc per chiudere';
  @override
  String get paletteFooterTouch =>
      'Tocca per usare · la puntina lo tiene in cima';
  @override
  String get palettePinned => 'Fissati';
  @override
  String get palettePin => 'Fissa';
  @override
  String get paletteUnpin => 'Togli';
  @override
  String get palettePinFooter => 'alt+P per fissare';
  @override
  String get spellCheckScanning => 'Controllo della nota…';
  @override
  String get spellCheckAgain => 'Controlla di nuovo';
  @override
  String spellCheckCapped(int count) =>
      'Sono elencati i primi $count: correggine alcuni, poi controlla di '
      'nuovo per gli altri';
  @override
  String get dropHint =>
      'Rilascia file Markdown per aprirli, o una cartella per importarla';
  @override
  String get dropNothing =>
      'Il sistema non ha passato nessun file per quel trascinamento.';
  @override
  String get importFolderAction => 'Importa';
  @override
  String get notionImportTitle => 'Importa esportazione Notion';
  @override
  String get notionImportFailed =>
      'Impossibile importare l’esportazione di Notion';
  @override
  String get icsImportTitle => 'Importa eventi da un file .ics';
  @override
  String get icsExportTitle => 'Esporta eventi in un file .ics';
  @override
  String icsImported(int count) => 'Eventi importati: $count';
  @override
  String icsDuplicates(int count) => 'Già nel calendario: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Eventi ripetuti scritti giorno per giorno: $events, come $lines eventi';
  @override
  String icsUnsupported(int count) =>
      'Eventi ripetuti tenuti solo al primo giorno: $count';
  @override
  String icsSkipped(int count) => 'Esclusi: $count';
  @override
  String get icsImportFailed => 'Non è stato possibile importare quel file';
  @override
  String icsExported(int count) => 'Eventi esportati: $count';
  @override
  String get icsExportAll => 'Tutti gli eventi';
  @override
  String get icsExportRange => 'Scegli un intervallo…';
  @override
  String get icsExportQuestion => 'Quali eventi vuoi esportare?';
  @override
  String dropRejected(String names) =>
      'Qui si aprono solo file Markdown, libri EPUB e cartelle: $names';
  @override
  String importFolderTitle(String name) => 'Importare «$name»?';
  @override
  String importFolderBody(int count) =>
      'I suoi file Markdown ($count) vengono copiati in una nuova cartella '
      'della libreria. La cartella rilasciata resta com’è.';
  @override
  String importFolderDone(String folder) => 'Importata in $folder';
  @override
  String importFolderEmpty(String name) => 'Nessun file Markdown in $name';
  @override
  String get importFolderSettingsTitle => 'Importa una cartella';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'I suoi file Markdown ($notes) vengono copiati e le sue pagine web '
      '($pages) convertite in note, in una nuova cartella della libreria. La '
      'cartella originale resta com’è.';
  @override
  String get importFolderTooLarge =>
      'Questa cartella è troppo grande da importare';
  @override
  String get importFolderFailed =>
      'Non è stato possibile importare la cartella';
  @override
  String get importFolderReading => 'Lettura della cartella…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importata in $folder (file saltati: $count)';
  @override
  String get epubConvertCommand => 'Converti EPUB in Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Converti un EPUB in Markdown';
  @override
  String get epubConvertReading => 'Lettura del libro…';
  @override
  String get convertPerChapter => 'Una nota per capitolo';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Note: $notes · cartelle: $folders';
  @override
  String get convertOneNote => 'Una nota';
  @override
  String get convertOneNoteDetail => 'Tutto il libro in una sola nota';
  @override
  String get convertInto => 'In';
  @override
  String get convertTargetNote => 'Nota Markdown';
  @override
  String get convertStart => 'Converti';
  @override
  String convertProgress(int done, int total) => 'Scrittura $done di $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Convertito in $made (note: $notes, immagini: $pictures)';
  @override
  String get epubConvertProtected =>
      'Questo libro è protetto (DRM): il suo testo non può essere convertito';
  @override
  String epubConvertNotABook(String name) => '«$name» non è un EPUB leggibile';
  @override
  String get epubConvertTooLarge =>
      'Questo libro è troppo grande da convertire';
  @override
  String get addBookToLibrary => 'Aggiungi alla libreria';
  @override
  String addBookFailed(String name) =>
      'Impossibile aggiungere $name alla libreria';
  @override
  String get convertChapterName => 'Capitolo {n}';
  @override
  String get convertOpening => 'Prime pagine';
  @override
  String get convertContents => 'Indice';
  @override
  String get epubConvertPickTitle => 'Scegli un EPUB da convertire';
  @override
  String get htmlConvertCommand => 'Converti HTML in Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Converti un file HTML in Markdown';
  @override
  String get htmlConvertPickTitle => 'Scegli un file HTML da convertire';
  @override
  String get htmlConvertReading => 'Lettura della pagina…';
  @override
  String htmlConvertMany(int count) => 'File HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '«$name» non può essere letto';
  @override
  String get htmlConvertTooLarge =>
      'Questa pagina è troppo grande da convertire';
  @override
  String get htmlConvertCharset =>
      'La codifica del testo di questa pagina non è supportata';
  @override
  String get htmlDropTitle => 'Cosa fare con l’HTML trascinato?';
  @override
  String get htmlDropConvertDetail =>
      'Crea una nota dalla pagina, con le sue immagini';
  @override
  String get htmlDropAttach => 'Allega';
  @override
  String get htmlDropAttachDetail =>
      'Conserva il file con la nota aperta, così com’è';
  @override
  String get htmlDropBoth => 'Allega e converti';
  @override
  String get htmlDropBothDetail =>
      'Conserva il file con la nota aperta e crea una nota dalla pagina';
  @override
  String get htmlDropNeedsNote =>
      'Per allegare serve una nota aperta nella libreria';
  @override
  String get openFileTitle => 'Apri file';
  @override
  String get outsideFileNote =>
      'Fuori da ogni libreria: salvato dov’è, non indicizzato, senza '
      'cronologia, link non seguiti';
  @override
  String get typewriterOn => 'Attiva la modalità macchina da scrivere';
  @override
  String get typewriterOff => 'Disattiva la modalità macchina da scrivere';
  @override
  String get typewriterTitle => 'Modalità macchina da scrivere';
  @override
  String get formatNoteTitle => 'Sistema il Markdown';
  @override
  String get formatNoteDone => 'Nota sistemata.';
  @override
  String get exportTitle => 'Esporta';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Fuori dall’app';
  @override
  String get exportDestinationOutsideDetail =>
      'Salvato dove scegli, con la finestra di sistema';
  @override
  String get exportDestinationLibrary => 'Nella libreria';
  @override
  String get exportDestinationLibraryDetail =>
      'Scritto in una cartella di questa libreria';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Esporta “$name” come $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Esporta';
  @override
  String get pdfPaperTitle => 'Carta del PDF';
  @override
  String get pdfPaperSubtitle =>
      'Il foglio su cui si stampa un PDF esportato, per tutte le librerie';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Esportato in $place';
  @override
  String exportFailed(Object error) => 'Esportazione non riuscita: $error';
  @override
  String get exportSelectionName => 'Selezione';
  @override
  String get exportLibraryTitle => 'Esporta libreria…';
  @override
  String get exportNoteTitle => 'Esporta nota…';
  @override
  String get exportNoteOpenOne => 'Apri una nota per esportarla';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Libro senza metadati';
  @override
  String get exportEpubNoIndex =>
      'Questa cartella non ha un index.md nella sua radice. Il libro '
      'porterà il nome della cartella e nessun autore, copertina o '
      'serie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md non ha frontmatter. Il libro porterà il nome della '
      'cartella e nessun autore, copertina o serie.';
  @override
  String get exportAnyway => 'Esporta comunque';
  @override
  String get exportPdfPicture =>
      "Il PDF è un'immagine delle pagine; installa un browser per "
      'avere testo selezionabile.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Il motore PDF ha fallito ($reason): la nota è stata disegnata '
      'come immagine.';

  @override
  String get exportPdfNoEngineTitle => 'PDF come immagine';

  @override
  String get exportPdfNoEngine =>
      'Su questa macchina non è stato trovato alcun motore di '
      "browser. La nota viene disegnata come un'immagine delle "
      'pagine: il testo non può essere selezionato né cercato, e '
      'una nota lunga richiede più tempo.';
  @override
  String get lintFixAll => 'Correggi tutto';
  @override
  String get lintTooLong =>
      'Questa nota è troppo lunga per essere controllata qui.';
  @override
  String get formatNoteAlreadyTidy => 'La nota era già a posto.';
  @override
  String get lintRulesTitle => 'Regole Markdown';
  @override
  String get lintRulesSubtitle =>
      'Cosa sistema la formattazione: righe vuote negli elenchi, caselle '
      'attività, spazi dopo il marcatore e blocchi di codice.';
  @override
  String get lintRulesReset => 'Ripristina i valori predefiniti';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Tutte $all' : '$on di $all';
  @override
  String get lintRuleTightLists => 'Elenchi compatti';
  @override
  String get lintRuleTaskMarker => 'Caselle attività';
  @override
  String get lintRuleListSpacing => 'Spaziatura elenchi';
  @override
  String get lintRuleClosingFence => 'Chiusura del blocco di codice';
  @override
  String get lintRuleFenceLanguage => 'Linguaggio del blocco di codice';
  @override
  String get lintRuleJoinWrappedItems => 'Unisci gli elementi di elenco a capo';
  @override
  String get lintRuleJoinParagraphLines => 'Unisci i paragrafi a capo';
  @override
  String get lintRuleSplitParagraphLines => 'Separa le righe in paragrafi';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Trasforma gli a capo forzati in paragrafi';
  @override
  String get tidyOnCloseTitle => 'Sistema il Markdown alla chiusura';
  @override
  String get tidyOnCloseSubtitle =>
      'Quando chiudi una nota che hai modificato, il suo Markdown viene '
      'sistemato come con il comando «Sistema il Markdown». Le note oltre '
      '4 MB restano come sono.';
  @override
  String get typewriterSubtitle =>
      'Tieni la riga che stai scrivendo al centro dell’editor';
  @override
  String get zenMode => 'Modalità Zen';
  @override
  String get zoomIn => 'Ingrandisci il testo';
  @override
  String get zoomOut => 'Riduci il testo';
  @override
  String get zoomReset => 'Ripristina la dimensione del testo';
  @override
  String get zenModeEnter => 'Entra in modalità Zen';
  @override
  String get zenModeLeave => 'Esci dalla modalità Zen';
  @override
  String get keySpace => 'Spazio';
  @override
  String get keyEnter => 'Invio';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Backspace';
  @override
  String get keyDelete => 'Canc';
  @override
  String get keyArrowUp => 'Su';
  @override
  String get keyArrowDown => 'Giù';
  @override
  String get keyArrowLeft => 'Sinistra';
  @override
  String get keyArrowRight => 'Destra';
  @override
  String get keyHome => 'Home';
  @override
  String get keyEnd => 'Fine';
  @override
  String get keyPageUp => 'Pag su';
  @override
  String get keyPageDown => 'Pag giù';
  @override
  String get keyInsert => 'Ins';
  @override
  String get shortcutNone => 'Nessuna scorciatoia';
  @override
  String get shortcutRestoreDefaults => 'Ripristina predefinite';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Rimettere tutte le scorciatoie come le fornisce Niman?';
  @override
  String get shortcutRevert => 'Torna alla predefinita';
  @override
  String get shortcutClear => 'Rimuovi la scorciatoia';
  @override
  String get shortcutCapturePrompt =>
      'Premi i tasti. Anche Esc e Tab vengono presi: si esce con Annulla.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Aggiungi Ctrl, Alt o Meta: un tasto da solo serve per scrivere.';
  @override
  String get shortcutMove => 'Spostala';
  @override
  String get shortcutUseAnyway => 'Usa comunque';
  @override
  String get shortcutUndo => 'Annulla';
  @override
  String get shortcutRedo => 'Ripeti';
  @override
  String shortcutCaptureTitle(String command) => 'Tasti per $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys è già di $other. Spostarla qui? $other resterà senza scorciatoia.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys è anche $what nei campi di testo e nell’editor. Lì la prenderà '
      'il tuo comando.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys è anche $what nei campi di testo e nell’editor. Lì la prenderà '
      'questo tasto del cursore.';
  @override
  String get openFileMissing => 'Il file di questa nota non è sul disco';
  @override
  String get openFileFailed => 'Impossibile aprire questa nota fuori da Niman';
  @override
  String get attachmentUnreadable => 'Impossibile mostrare questo file.';
  @override
  String get attachmentMissing => 'Questo file non è sul disco.';
  @override
  String get attachmentOpenFailed =>
      'Impossibile aprire questo file fuori da Niman.';
  @override
  String get pictureEditAction => 'Ruota e ritaglia';
  @override
  String get pictureRotateLeft => 'Ruota a sinistra';
  @override
  String get pictureRotateRight => 'Ruota a destra';
  @override
  String get pictureSaveCopy => 'Salva come copia';
  @override
  String get pictureReplace => "Sostituisci l'originale";
  @override
  String pictureSaved(String name) => 'Salvata come $name';
  @override
  String get pictureReplaced =>
      'Sostituita. La vecchia immagine è nel cestino.';
  @override
  String get pictureEditFailed => "Non è stato possibile salvare l'immagine.";
  @override
  String get copyPlaceLink => 'Copia il link a questo punto';
  @override
  String get placeLinkCopied => 'Link copiato';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Cartella delle annotazioni';
  @override
  String get annotationsFolderSubtitle => 'Note che annotano un PDF o un libro';
  @override
  String get captureFolderTitle => 'Cartella delle catture web';
  @override
  String get captureFolderSubtitle =>
      'Pagine web e citazioni catturate come nuove note';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Cartella di esportazione';
  @override
  String get exportOpensInSubtitle =>
      'Dove si apre la finestra di salvataggio di un’esportazione';
  @override
  String get exportOpensInSystem => 'Dove la apre il sistema';
  @override
  String get exportOpensInLibrary => 'La cartella di questa libreria';
  @override
  String get annotationNoteSuffix => 'Annotazione';
  @override
  String get annotateAction => 'Annota';
  @override
  String get annotationCommentHint => 'Il tuo commento';
  @override
  String get annotationSaved => 'Annotazione salvata';
  @override
  String get annotationOpenNote => 'Apri la nota';
  @override
  String get annotationFailed => "Impossibile salvare l'annotazione";

  @override
  String get bookmarks => 'Segnalibri';

  @override
  String get bookmark => 'Segnalibro';

  @override
  String get bookmarkAdd => 'Metti un segnalibro qui';

  @override
  String get bookmarkRemove => 'Rimuovi il segnalibro';

  @override
  String get bookmarkRemoved => 'Segnalibro rimosso';

  @override
  String get bookmarkFailed => 'Impossibile salvare il segnalibro';

  @override
  String get bookmarkNeedsLibrary =>
      'Aggiungilo alla libreria per tenere i segnalibri.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Leggi in incognito';

  @override
  String get incognitoStop => 'Disattiva l’incognito';

  @override
  String get incognitoOn =>
      'In incognito: il punto di lettura non viene salvato';

  @override
  String get incognitoTurnOff => 'Disattiva';

  @override
  String get incognitoAsk =>
      'Vuoi tornare al punto salvato o continuare da qui? Continuando, questo '
      'diventa il punto salvato.';

  @override
  String get incognitoGoBack => 'Torna al punto salvato';

  @override
  String get incognitoGoOn => 'Continua da qui';

  @override
  String get bookmarksFilter => 'Filtra i segnalibri';

  @override
  String get bookmarksEmpty =>
      'Ancora nessun segnalibro. Il pulsante del segnalibro tiene il punto che '
      'stai leggendo.';

  @override
  String get bookmarkRename => 'Rinomina il segnalibro';

  @override
  String get movedToTrash => 'Spostato nel cestino';
  @override
  String get movedMessage => 'Spostato';
  @override
  String treeMarkedCount(int count) => 'Selezionati: $count';
  @override
  String get holidaysTitle => 'Feste';
  @override
  String get holidaysShownTitle => 'Decorazioni delle feste';
  @override
  String get holidaysShownSubtitle =>
      'Un disegno nella Home nei giorni di festa, mai nelle note';
  @override
  String get holidaysMotionTitle => 'Animazione';
  @override
  String get holidaysMotionSubtitle =>
      'Una volta al giorno, per meno di tre secondi';
  @override
  String get holidaysDaysTitle => 'Giorni';
  @override
  String get holidaysDaysSubtitle =>
      'All’inizio quelli della tua lingua, da scegliere uno a uno';
  @override
  String holidaysDaysValue(int on, int all) => '$on di $all';
  @override
  String get holidaysForEveryone => 'Per tutti';
  @override
  String get holidaysForLanguage => 'Per la tua lingua';
  @override
  String get holidaysOthers => 'Altri';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Capodanno',
    Holiday.valentine => 'San Valentino',
    Holiday.easter => 'Pasqua',
    Holiday.bookDay => 'Giornata del libro',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Natale',
    Holiday.epiphany => 'Befana',
    Holiday.lunarNewYear => 'Capodanno lunare',
    Holiday.carnival => 'Carnevale',
    Holiday.firstMarch => 'Primo marzo (Mărțișor)',
    Holiday.midsummer => 'Mezza estate',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'San Nicola',
  };
  @override
  String get treeBoxesTitle => 'Caselle sempre visibili';
  @override
  String get treeBoxesSubtitle =>
      "Una casella in fondo a ogni riga dell'elenco dei file per selezionarla "
      'con un clic; aprire una nota mantiene la selezione. Solo sul computer.';
  @override
  String get selectRowAction => 'Seleziona';
  @override
  String get selectAllInFolderAction => 'Seleziona tutti i file nella cartella';
  @override
  String get deselectInFolderAction => 'Deseleziona i file nella cartella';
  @override
  String get selectionCloseTooltip => 'Deseleziona tutto';
  @override
  String get deletedMessage => 'Eliminato';
  @override
  String deleteForeverConfirm(String name) =>
      '$name verrà eliminato definitivamente';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Elimina anche la nota che lo riguarda'
      : 'Elimina anche le $count note che lo riguardano';

  @override
  String get deleteFileOnly => 'Elimina solo il file';
  @override
  String get chooseDestination => 'Scegli la destinazione';
  @override
  String get libraryRoot => 'Radice della libreria';
  @override
  String moveTitle(String name) => 'Sposta $name';
  @override
  String headingLevelLabel(int level) => 'Titolo $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Nessuna nota rapida. Scegline una esistente o creane una nuova: '
      'la nota rapida si apre qui.';
  @override
  String get quickNoteChooseAction => 'Scegli una nota…';
  @override
  String get quickNoteCreateAction => 'Crea una nuova nota…';
  @override
  String get quickNoteNewTitle => 'Nuova nota rapida';
  @override
  String get quickNotePickerTitle => 'Scegli la nota rapida';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nuova cartella';
  @override
  String get folderPickerEmpty => 'Nessuna cartella';
  @override
  String get folderPickerFilter => 'Filtra cartelle';
  @override
  String get listFolderTitle => 'Cartella delle liste';
  @override
  String get attachmentsFolderTitle => 'Cartella degli allegati';

  // Trash (M1).
  @override
  String get trashEmpty => 'Il cestino è vuoto';
  @override
  String get trashFilterHint => 'Filtra per nome';
  @override
  String get trashNoMatches => 'Nessuna corrispondenza';
  @override
  String get trashEmptyAction => 'Svuota il cestino';
  @override
  String get trashEmptyConfirm =>
      'Elimina definitivamente tutto ciò che è nel cestino, compreso '
      'ciò che non ci ha messo Niman.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name verrà eliminato definitivamente, senza ripristino';
  @override
  String get trashDeletePermanently => 'Elimina definitivamente';
  @override
  String get trashActionFailed =>
      'Impossibile ripristinare o eliminare la nota';
  @override
  String get trashEmptyFailed => 'Impossibile svuotare il cestino';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Apri una cartella di note Markdown come libreria';
  @override
  String get openLibraryExisting => 'Apri esistente';
  @override
  String get openLibraryCreate => 'Creane una nuova';
  @override
  String get openLibraryCreateTitle => 'Crea una nuova libreria';
  @override
  String get openLibraryFolderName => 'Nome della cartella';
  @override
  String get openLibraryChooseFolder => 'Scegli la cartella della libreria';
  @override
  String get openLibraryNoneInDocuments =>
      'Ancora nessuna libreria qui: creane una.';
  @override
  String get openLibraryChooseParent =>
      'Scegli la cartella in cui creare la libreria';
  @override
  String get openLibraryUnsupported =>
      'Quella cartella non è supportata. Scegline una nella memoria del '
      'dispositivo.';
  @override
  String get indexingTitle => 'Indicizzazione…';
  @override
  String get indexingPartial =>
      'Indicizzazione in corso: i risultati potrebbero essere incompleti.';
  @override
  String indexingCount(int done, int total) => '$done di $total note';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Le tue librerie';
  @override
  String get libraryUnreachable => 'Non raggiungibile';
  @override
  String get libraryOpenedToday => 'Aperta oggi';
  @override
  String get libraryOpenedYesterday => 'Aperta ieri';
  @override
  String libraryOpenedDaysAgo(int days) => 'Aperta $days giorni fa';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Aperta il $d/$m/${when.year}';
  }

  @override
  String get libraryOpenNow => 'Aperta ora';
  @override
  String get switchLibraryTitle => 'Cambia libreria';
  @override
  String get libraryForget => 'Dimentica';
  @override
  String libraryForgetTitle(String name) => 'Dimenticare «$name»?';
  @override
  String get libraryForgetExplained =>
      'Sparisce da questo elenco. La cartella, le note e le impostazioni '
      'della libreria restano dove sono, e riaprendola torna '
      'nell’elenco.';

  @override
  String get libraryForgetOpenExplained =>
      'Questa libreria è aperta adesso: prima viene chiusa, poi esce '
      'dall’elenco. La cartella, le note e le impostazioni della libreria '
      'al suo interno restano intatte, e riaprirla la riporta qui.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Concedi l’accesso ai file';
  @override
  String get storageAccessNeeded =>
      'Senza l’accesso a tutti i file Niman non può leggere le tue '
      'note. Concedilo per aprire una libreria.';
  @override
  String get storageAccessExplained =>
      'Niman legge le note come file normali, quindi Android deve '
      'concedergli l’accesso a tutti i file. Non viene caricato '
      'niente, e viene letta solo la cartella che scegli.';
  @override
  String folderAccessDenied(Object error) =>
      'Il sistema non ha dato accesso alla cartella: $error';
  @override
  String folderPickFailed(Object error) =>
      'Impossibile scegliere una cartella: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Percorso della libreria';
  @override
  String get reindexTitle => 'Reindicizza ora';
  @override
  String get reindexDone => 'Reindicizzazione completata';
  @override
  String get reindexFailed => 'Impossibile rileggere la libreria';
  @override
  String get closeLibraryTitle => 'Chiudi la libreria';
  @override
  String get exportLogTitle => 'Esporta il log di debug';
  @override
  String get exportLogSubtitle =>
      'Salva gli eventi registrati in un file a tua scelta';
  @override
  String get exportLogEmpty => 'Il buffer del log di debug è vuoto';
  @override
  String get quickNoteUnset => 'Non impostata';
  @override
  String exportLogDone(Object target) => 'Log di debug esportato in $target';
  @override
  String exportLogFailed(Object error) => 'Esportazione non riuscita: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) => 'Nessuna parola intera "$term" trovata';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Sostituite $occurrences occorrenze di "$term" in $notes note';
  @override
  String replaceSkipped(int skipped) => ' ($skipped note aperte saltate)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Nessuna parola intera esatta "$term" '
      '${only == null ? 'trovata' : 'trovata in $only'}';
  @override
  String get replaceScopeWholeLibrary => 'tutta la libreria';
  @override
  String replaceScopeNote(String note) => 'in $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'in 1 nota' : 'in $count note';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 nota non è stata scritta)'
      : ' ($count note non sono state scritte)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versione';
  @override
  String get changelogTitle => 'Registro delle modifiche';
  @override
  String get changelogEmpty => 'Nessuna voce del registro disponibile';
  @override
  String get changelogProjectsNotice =>
      'La gestione dei progetti è in pieno sviluppo: il suo funzionamento può '
      'ancora cambiare nei prossimi aggiornamenti.';

  @override
  String changelogWhatsNew(String version) => 'Novità nella versione $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Cronologia';
  @override
  String get noteMenuTooltip => 'Azioni sulla nota';
  @override
  String get historyCurrentVersion => 'Versione attuale';
  @override
  String get historyCurrentSubtitle => 'La nota com’è adesso';
  @override
  String get historyToday => 'Oggi';
  @override
  String get historyYesterday => 'Ieri';
  @override
  String get historyReasonSession => 'prima delle modifiche';
  @override
  String get historyReasonInterval => 'durante la modifica';
  @override
  String get historyReasonRestore => 'prima del ripristino';
  @override
  String get historyReasonSync => 'prima del sync';
  @override
  String get historyReasonReplace => 'prima di sostituisci';
  @override
  String get historyReasonExternal => 'modificata fuori da Niman';
  @override
  String get historyReasonUnknown => 'recuperata';
  @override
  String get historySyncBase => 'base sync';
  @override
  String get historyEmpty =>
      'Ancora nessuna versione. Niman ne conserva una quando inizi a '
      'modificare la nota, poi al massimo una ogni pochi minuti mentre scrivi.';
  @override
  String historyKept(int kept, int limit) => '$kept versioni su $limit';
  @override
  String get historyBaseKept => 'La base sync resta anche oltre il limite.';
  @override
  String get historyOff =>
      'La cronologia è disattivata per questa libreria '
      '(Impostazioni, Cestino e cronologia).';
  @override
  String get historyKeepAction => 'Conserva questa versione…';
  @override
  String get historyKeepTitle => 'Conserva questa versione come';
  @override
  String historyKeptDone(String name) => 'Conservata come "$name"';
  @override
  String get historyReasonKept => 'conservata a mano';
  @override
  String get historyKeptRelease => 'Smetti di conservare';
  @override
  String get historyCompareTooltip => 'Confronta due versioni';
  @override
  String get historyCompareAction => 'Confronta';
  @override
  String get historyComparePick => 'Scegli due versioni da confrontare';
  @override
  String get historyCompareVersionsSubtitle =>
      'Cosa è cambiato dalla versione più vecchia alla più recente';
  @override
  String get historyLoadFailed => 'Impossibile leggere la cronologia';
  @override
  String get historyCompareSubtitle => 'Confrontata con la versione attuale';
  @override
  String get historyTabChanges => 'Differenze';
  @override
  String get historyTabVersion => 'Versione';
  @override
  String get historyNoChanges => 'Stesso testo della versione attuale.';
  @override
  String get historyRestoreAction => 'Ripristina questa versione';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Ripristinare la versione di $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Il testo attuale viene prima salvato nella cronologia, quindi puoi '
      'sempre tornare indietro.';
  @override
  String get historyRestoreConfirm => 'Ripristina';
  @override
  String historyRestored(String when) => 'Ripristinata la versione di $when';
  @override
  String get historyRestoreFailed => 'Impossibile ripristinare la versione';
  @override
  String get actionUndo => 'Annulla';
  @override
  String diffLineRange(int start, int end) => 'Righe $start–$end';
  @override
  String diffLineSingle(int line) => 'Riga $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 riga invariata' : '$count righe invariate';
  @override
  String get historyTakeHunk => 'Ripristina qui';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Ripristina 1 modifica' : 'Ripristina $count modifiche';
  @override
  String get historyRestoreSelectedConfirmBody =>
      "Le modifiche scelte tornano al testo di questa versione. La nota com'è "
      'ora viene prima conservata come versione, così puoi annullare.';
  @override
  String get historyNoteChangedReloaded =>
      'La nota è cambiata mentre eri qui: il confronto è stato aggiornato.';
  @override
  String get historyVersionsTitle => 'Versioni da conservare';
  @override
  String get historyVersionsSubtitle => 'Per ogni nota';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Nessuna' : '$count';
  @override
  String get historyIntervalTitle => 'Nuova versione al massimo ogni';
  @override
  String get historyIntervalSubtitle =>
      'Mentre scrivi; iniziare a modificare una nota ne conserva sempre una';
  @override
  String get historyIntervalOff => 'Non si conserva nessuna versione';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Trascrizione';
  @override
  String get transcriptionModelTitle => 'Modello';
  @override
  String get transcriptionModelNone => 'Nessuno';
  @override
  String get transcriptionLanguageTitle => 'Lingua';
  @override
  String get transcriptionLanguageSubtitle =>
      'La lingua parlata nelle registrazioni. Indicarla è più preciso che '
      'rilevarla.';
  @override
  String transcriptionLanguageApp(String language) => "Come l'app ($language)";
  @override
  String get transcriptionLanguageDetect => 'Rileva automaticamente';
  @override
  String get transcriptionModelsTitle => 'Modelli di trascrizione';
  @override
  String transcriptionModelsUsed(String size) => '$size usati';
  @override
  String get transcriptionModelsInstalled => 'Scaricati';
  @override
  String get transcriptionModelsDownloading => 'In download';
  @override
  String get transcriptionModelsAvailable => 'Disponibili';
  @override
  String get transcriptionModelsFooter =>
      "I modelli restano nella memoria dell'app su questo dispositivo. Non "
      'vengono copiati nella libreria né sincronizzati.';
  @override
  String get transcriptionModelDefault => 'Predefinito';
  @override
  String get transcriptionModelSlow => 'Lento';
  @override
  String get transcriptionModelHintTiny => 'Il più veloce, il meno preciso';
  @override
  String get transcriptionModelHintBase =>
      'Buon equilibrio tra velocità e precisione';
  @override
  String get transcriptionModelHintSmall => 'Più preciso, circa 3× più lento';
  @override
  String get transcriptionModelHintMedium =>
      'Molto preciso, lento sul telefono';
  @override
  String get transcriptionModelHintLarge =>
      'Il più preciso, richiede molta memoria';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Eliminare il modello $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Libera $size. Potrai scaricare di nuovo il modello in seguito.';
  @override
  String get downloadFailed =>
      'Download non riuscito. Controlla la connessione e riprova.';
  @override
  String get actionRetry => 'Riprova';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Connessione persa, nuovo tentativo…';
  @override
  String downloadPaused(String progress) => 'In pausa a $progress';
  @override
  String get actionResume => 'Riprendi';
  @override
  String get audioTranscribe => 'Trascrivi';
  @override
  String get audioTrim => 'Ritaglia';
  @override
  String get audioTrimWavOnly => 'Si possono ritagliare solo le clip WAV';
  @override
  String get audioTrimFailed => 'Non è stato possibile ritagliare la clip.';
  @override
  String get audioTrimReplaced => 'Sostituita. La vecchia clip è nel cestino.';
  @override
  String get audioTranscriptNote => 'Salva la trascrizione come nota';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name esiste già. Sostituirla?';
  @override
  String get audioTranscriptNoteFailed =>
      'Non è stato possibile salvare la nota.';
  @override
  String get audioTranscribeUnsupported =>
      'Solo registrazioni WAV su questo dispositivo';
  @override
  String get transcriptionQueued => 'In coda';
  @override
  String get transcriptionPreparing => "Preparo l'audio…";
  @override
  String transcriptionRunning(int percent) => 'Trascrizione… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Scarico $model · $percent%';
  @override
  String get transcriptionSaved => 'Trascrizione aggiunta alla descrizione';
  @override
  String get transcriptionNoSpeech =>
      'Nessun parlato riconosciuto in questa registrazione';
  @override
  String get transcriptionFailed => 'Trascrizione non riuscita';
  @override
  String get transcriptionPickModelTitle => 'Scegli un modello';
  @override
  String get transcriptionPickModelBody =>
      'La trascrizione avviene su questo dispositivo e la registrazione non '
      'viene mai inviata. Il modello si scarica una volta sola.';
  @override
  String get transcriptionPickModelAction => 'Scarica e trascrivi';
  @override
  String get transcriptionModelRecommended => 'Consigliato';
  @override
  String get transcriptionExistingTitle =>
      'La registrazione ha già una descrizione';
  @override
  String get transcriptionExistingBody =>
      'Sostituirla con la trascrizione o aggiungere la trascrizione in fondo?';
  @override
  String get transcriptionAppend => 'Aggiungi in fondo';
  @override
  String get transcriptionReplace => 'Sostituisci';
  @override
  String get settingsSectionSync => 'Sincronizzazione';
  @override
  String get syncNotConfigured => 'Non configurata per questa libreria';
  @override
  String get syncNeverSynced => 'Mai sincronizzata';
  @override
  String syncLastSynced(String when) => 'Sincronizzata $when';
  @override
  String get syncRunning => 'Sincronizzazione in corso…';
  @override
  String syncScreenSubtitle(String library) => 'Libreria $library';
  @override
  String get syncUrlLabel => 'Indirizzo della cartella';
  @override
  String get syncUrlRequired => 'Inserisci l’indirizzo del server';
  @override
  String get syncUrlHint =>
      "La cartella deve esistere. Copia l'indirizzo come lo "
      'mostra il server.';
  @override
  String get syncBackendWebdav => 'Server WebDAV';
  @override
  String get syncBackendFolder => 'Cartella locale';
  @override
  String get syncFolderLabel => 'Cartella';
  @override
  String get syncFolderChoose => 'Scegli una cartella…';
  @override
  String get syncFolderHint =>
      'Una cartella di questo dispositivo che un altro strumento tiene '
      'sincronizzata — Syncthing, Dropbox, OneDrive, Google Drive. La libreria '
      'si sincronizza con essa come con un server.';
  @override
  String get syncFolderRequired => 'Scegli prima una cartella';
  @override
  String get syncHttpWarning =>
      'Connessione non cifrata: va bene in VPN o in rete locale.';
  @override
  String get syncUserLabel => 'Utente';
  @override
  String get syncUserHint => 'Vuoto se il server non chiede credenziali.';
  @override
  String get syncPasswordLabel => 'Password';
  @override
  String get syncPasswordHint =>
      'Salvata nel portachiavi del dispositivo, mai nei file '
      'della libreria.';
  @override
  String get syncPasswordKeepHint => 'Lascia vuoto per tenere quella salvata.';
  @override
  String get syncShowPassword => 'Mostra password';
  @override
  String get syncHidePassword => 'Nascondi password';
  @override
  String get syncTestAction => 'Prova connessione';
  @override
  String get syncTesting => 'Prova in corso…';
  @override
  String get syncRetargetWarning =>
      'Con un altro indirizzo o utente il prossimo sync riparte '
      'come primo sync.';
  @override
  String get syncTestOk => 'Connessione riuscita';
  @override
  String get syncModeFull => 'Modalità completa';
  @override
  String get syncModeCompatible => 'Modalità compatibile';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lettura, scrittura e cancellazione';
  @override
  String get syncCapEtags => 'Impronte dei file (ETag)';
  @override
  String get syncCapNoEtags => 'Nessuna impronta dei file (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Confronto dimensione e data; in caso di dubbio riscarico';
  @override
  String get syncCapGuarded => 'Scritture protette';
  @override
  String get syncCapUnguarded => 'Scritture non protette';
  @override
  String get syncCapUnguardedDetail =>
      'Controllo il file sul server subito prima di scrivere';
  @override
  String get syncCapMove => 'Rinomina senza ricaricare';
  @override
  String get syncCapNoMove => 'Nessuna rinomina sul server';
  @override
  String get syncCapNoMoveDetail =>
      'Una rinomina diventa eliminazione e nuovo caricamento';
  @override
  String get syncCompatibleNote =>
      'In modalità compatibile il sync funziona uguale, con '
      'qualche richiesta in più.';
  @override
  String get syncTestInvalidUrl => 'Indirizzo non valido';
  @override
  String get syncTestInvalidUrlHint =>
      'Scrivi un indirizzo http:// o https:// senza utente e '
      'password dentro.';
  @override
  String get syncTestOffline => 'Server non raggiungibile';
  @override
  String get syncTestOfflineHint =>
      'La VPN è attiva? Un indirizzo 10.x o 192.168.x si '
      'raggiunge solo dalla stessa rete.';
  @override
  String get syncTestAuth => 'Utente o password rifiutati';
  @override
  String get syncTestAuthHint => 'Controllali e prova di nuovo.';
  @override
  String get syncTestNotFound => 'La cartella non esiste';
  @override
  String get syncTestNotFoundHint =>
      "Creala sul server o correggi l'indirizzo.";
  @override
  String get syncTestUnsupported => 'Non è una cartella WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'Il server risponde, ma non come WebDAV.';
  @override
  String get syncTestFailed => 'Prova non riuscita';
  @override
  String get syncSaveFailed =>
      'Le impostazioni non sono state salvate: qui non è stato possibile '
      'conservare la password.';
  @override
  String get syncTestCertificate => 'Il certificato non è attendibile';
  @override
  String get syncTestCertificateHint =>
      'Il certificato non può essere verificato. Consideralo attendibile solo '
      'se la sua impronta corrisponde a quella mostrata dal server.';
  @override
  String get syncCertTrustTitle =>
      'Considerare attendibile questo certificato?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Il certificato di $host non può essere verificato.\n\nImpronta '
      'SHA-256:\n$fingerprint\n\nConsideralo attendibile solo se è il '
      'certificato che ti aspetti. Niman accetta solo questo certificato '
      'per questa destinazione e nessun altro.';
  @override
  String get syncCertTrustAction => 'Considera attendibile questo certificato';
  @override
  String get syncCertTrustedTitle => 'Certificato attendibile';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Dimenticare questo certificato?';
  @override
  String get syncCertForgetBody =>
      'Questa destinazione viene di nuovo verificata rispetto all’archivio dei '
      'certificati del dispositivo e un certificato autofirmato dovrà essere '
      'confermato ancora una volta. Nient’altro cambia.';
  @override
  String get syncCertForgetAction => 'Dimentica';
  @override
  String get syncNowAction => 'Sincronizza ora';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Indirizzo, utente e password';
  @override
  String get syncRetestTitle => 'Prova di nuovo il server';
  @override
  String syncProbedAgo(String when) => 'Ultima prova $when';
  @override
  String get syncDisconnectTitle => 'Scollega questa libreria';
  @override
  String get syncDisconnectSubtitle => 'I file restano qui e sul server';
  @override
  String get syncDisconnectConfirmTitle => 'Scollegare la sincronizzazione?';
  @override
  String get syncDisconnectConfirmBody =>
      'La libreria smette di sincronizzarsi su questo '
      'dispositivo. Nessun file viene eliminato, né qui né sul '
      'server. Se la ricolleghi, il primo sync riparte da capo.';
  @override
  String get syncDisconnectConfirm => 'Scollega';
  @override
  String get syncFirstTitle => 'Prima sincronizzazione';
  @override
  String get syncFirstIntro =>
      'Ho confrontato la libreria con la cartella sul server:';
  @override
  String get syncFirstUpload => 'Da caricare';
  @override
  String get syncFirstDownload => 'Da scaricare';
  @override
  String get syncFirstBoth => 'Su entrambi';
  @override
  String get syncFirstBothHint =>
      'Uguali: nessun trasferimento. Diversi: da risolvere';
  @override
  String get syncFirstNoDelete =>
      'Il primo sync non elimina nulla, né qui né sul server.';
  @override
  String get syncStartAction => 'Avvia';
  @override
  String syncMassTrashTitle(int count) => 'Spostare $count file nel cestino?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Sul server mancano $count dei $total file sincronizzati. '
      'Di solito vuol dire indirizzo sbagliato, disco del NAS '
      'non montato o cartella svuotata per errore.';
  @override
  String get syncMassTrashHint =>
      'Se li hai eliminati davvero da un altro dispositivo, '
      'conferma: qui finiscono nel cestino.';
  @override
  String get syncMassTrashConfirm => 'Sposta nel cestino';
  @override
  String syncMassDeleteTitle(int count) => 'Eliminare $count file dal server?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Qui mancano $count dei $total file sincronizzati. Se non '
      'li hai eliminati tu, annulla e controlla la cartella '
      'della libreria.';
  @override
  String get syncMassDeleteConfirm => 'Elimina dal server';
  @override
  String get syncStageConnecting => 'Connessione al server…';
  @override
  String get syncStageComparing => 'Confronto con il server…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sincronizzazione · $done di $total';
  @override
  String get syncStatusWarnings => 'Sincronizzata con avvisi';
  @override
  String syncConflictsHeader(int count) =>
      'Modificati qui e sul server · $count';
  @override
  String get syncConflictHint => 'Nessuna delle due versioni è stata toccata';
  @override
  String get syncResolveAction => 'Risolvi';
  @override
  String syncFailuresHeader(int count) => 'Non riusciti · $count';
  @override
  String get syncFailuresHint => 'Riprovati al prossimo sync';
  @override
  String get syncAbortAuth => 'Password rifiutata dal server';
  @override
  String get syncAbortMissingPassword => 'Nessuna password salvata';
  @override
  String get syncAbortOffline => 'Server non raggiungibile';
  @override
  String get syncAbortRemoteMissing => "La cartella sul server non c'è più";
  @override
  String get syncAbortUnsupported => 'Il server non risponde più come WebDAV';
  @override
  String get syncAbortFailed => 'Sincronizzazione non riuscita';
  @override
  String get syncAbortNotConfirmed => 'Sincronizzazione annullata';
  @override
  String get syncAbortNothingTouched =>
      'Nessun file è stato toccato. Le modifiche restano qui '
      'fino al prossimo sync riuscito.';
  @override
  String syncLastSuccess(String when) => 'Ultimo sync riuscito $when';
  @override
  String get syncNoSuccessYet => 'Nessun sync riuscito finora';
  @override
  String get syncUpdatePasswordAction => 'Aggiorna password';
  @override
  String get syncRetryAction => 'Riprova';
  @override
  String get syncOpenSettingsAction => 'Impostazioni';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sincronizzata · 1 file eliminato altrove è nel cestino'
      : 'Sincronizzata · $count file eliminati altrove sono nel '
            'cestino';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sincronizzata · 1 conflitto da risolvere'
      : 'Sincronizzata · $count conflitti da risolvere';
  @override
  String get syncShowAction => 'Mostra';
  @override
  String get syncConflictTitle => 'Risolvi conflitto';
  @override
  String get syncConflictBinary =>
      'Non è un file di testo: scegli quale copia tenere.';
  @override
  String get syncConflictKeepNote =>
      'La copia che non tieni resta nella cronologia della nota.';
  @override
  String get syncKeepLocal => 'Tieni questo dispositivo';
  @override
  String get syncKeepRemote => 'Tieni la versione del server';
  @override
  String get syncConflictLoadFailed => 'Non riesco a leggere le due versioni';
  @override
  String get syncResolveFailed => 'Risoluzione non riuscita';
  @override
  String get syncResolved => 'Conflitto risolto';
  @override
  String get syncConflictMoved =>
      'Una delle due versioni è cambiata nel frattempo: il conflitto è stato '
      'riletto, scegli di nuovo.';
  @override
  String get syncSectionWhen => 'Quando sincronizzare';
  @override
  String get syncAutoTitle => 'Automaticamente';
  @override
  String get syncAutoSubtitle =>
      "Dopo le modifiche, all'apertura e a intervalli";
  @override
  String get syncIntervalTitle => 'Controlla il server ogni';
  @override
  String get syncIntervalSubtitle => "Solo con l'app aperta";
  @override
  String get syncIntervalDialogBody =>
      "Per vedere le modifiche fatte su altri dispositivi mentre l'app è "
      "aperta. Con «Mai», solo dopo le modifiche e all'apertura.";
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minuto' : '$count minuti';
  @override
  String get syncIntervalNever => 'Mai';
  @override
  String get syncWifiOnlyTitle => 'Solo con Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Con i dati mobili sincronizza solo a mano';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 modifica in attesa' : '$count modifiche in attesa';
  @override
  String syncRetryIn(String wait) => 'nuovo tentativo tra $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'In attesa del Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'In attesa della connessione';
  @override
  String get syncMobileDataHint =>
      '«Sincronizza ora» usa comunque i dati mobili.';
  @override
  String get syncQueueKeptHint =>
      "Le modifiche restano qui, anche se chiudi l'app, e ripartono da sole "
      'quando il server risponde.';
  @override
  String get syncAutoPaused => 'Sync automatico in pausa';
  @override
  String get syncPausedAuthHint =>
      'Riprende quando aggiorni la password o sincronizzi a mano.';
  @override
  String get syncPausedServerHint =>
      "Riprende quando correggi l'indirizzo o sincronizzi a mano.";
  @override
  String get syncPausedConfirmHint =>
      '«Sincronizza ora» mostra cosa verrebbe eliminato e chiede conferma.';
  @override
  String get syncNeedsConfirmation => 'Serve una conferma';
  @override
  String get syncMergeIntro =>
      'Le modifiche che non si sovrappongono sono già unite; scegli cosa '
      'tenere dove si sovrappongono.';
  @override
  String get syncMergeClean =>
      "Le due versioni si uniscono da sole: non c'è nulla che si sovrappone.";
  @override
  String get syncMergeNoBase =>
      "Non c'è una versione comune su cui unire: scegli tu in ogni punto in "
      'cui le due copie differiscono.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Sovrapposizione $index di $total';
  @override
  String get syncMergeFromLocal => 'Da questo dispositivo';
  @override
  String get syncMergeFromRemote => 'Dal server';
  @override
  String get syncMergeRemovedLines => 'Righe rimosse';
  @override
  String get syncMergeAbsentLines => 'Non presenti in questa copia';
  @override
  String get syncMergeKeepLocal => 'Le mie';
  @override
  String get syncMergeKeepRemote => 'Del server';
  @override
  String get syncMergeKeepBoth => 'Entrambe';
  @override
  String get syncMergeSave => "Salva l'unione";
  @override
  String get syncMergeKeepWhole => 'Oppure tieni una copia intera';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Salta';
  @override
  String get welcomeNext => 'Avanti';
  @override
  String get welcomeBack => 'Indietro';
  @override
  String get welcomeStart => 'Inizia a scrivere';
  @override
  String get welcomeClose => 'Chiudi';
  @override
  String get welcomeNotesTitle => 'Le tue note sono file';
  @override
  String get welcomeNotesBody =>
      'Una nota è un file .md, nelle cartelle che scegli tu. Nessun '
      'account e nessun formato nostro: restano tue anche senza Niman, e '
      'si sincronizzano con il tuo server.';
  @override
  String get welcomeModesTitle => 'Scrivi come preferisci';
  @override
  String get welcomeModesBody =>
      'Vedi la nota già formattata mentre la scrivi, oppure scrivi il '
      "suo Markdown. Con [[ colleghi un'altra nota; formule e diagrammi "
      'si disegnano da soli.';
  @override
  String get welcomeKindsTitle => 'Una nota può essere altro';
  @override
  String get welcomeKindsBody =>
      'Una lista della spesa, una bacheca, un mazzo di carte, una '
      'presentazione. Cambia il modo di vederla: il file resta una nota.';
  @override
  String get welcomeWorkTitle => 'Porta avanti un lavoro grande';
  @override
  String get welcomeWorkBody =>
      'Un progetto tiene insieme un romanzo, un corso, una tesi o un '
      'software. Su una lavagna disponi note e immagini e le colleghi '
      'con le frecce.';
  @override
  String get welcomeReadTitle => 'Leggi e studia';
  @override
  String get welcomeReadBody =>
      'PDF, libri e fumetti si riaprono dove li avevi lasciati. Quello '
      'che evidenzi finisce in una nota, e può diventare carte da '
      'ripassare.';
  @override
  String get welcomeDaysTitle => 'Tieni il filo dei giorni';
  @override
  String get welcomeDaysBody =>
      'Attività con scadenze e promemoria, una nota al giorno nel '
      'diario, gli eventi sul calendario. La Home raccoglie quello che '
      'serve oggi.';
  @override
  String get welcomeQuestionTitle => 'Hai mai scritto Markdown?';
  @override
  String get welcomeQuestionNote =>
      "Questo decide solo come parte l'app. Puoi accendere o "
      'spegnere qualsiasi editor in Impostazioni → Editor quando '
      'vuoi.';
  @override
  String get welcomeAnswerNone => 'Mai';
  @override
  String get welcomeAnswerNoneHint =>
      "L'editor dal vivo, e il sorgente Markdown non viene offerto "
      'finché non lo accendi.';
  @override
  String get welcomeAnswerSome => "Un po'";
  @override
  String get welcomeAnswerSomeHint =>
      "L'editor dal vivo apre le note; il sorgente Markdown è a un "
      'interruttore.';
  @override
  String get welcomeAnswerFluent => 'Sempre';
  @override
  String get welcomeAnswerFluentHint =>
      "Il sorgente Markdown, come arriva l'app.";
  @override
  String get welcomeTourOffer => "Fammi vedere l'app";
  @override
  String get welcomeTourOfferNote =>
      'Il tour parte quando la tua prima libreria è aperta, e '
      'indica i comandi veri.';
  @override
  String get welcomeDeckCommand => 'Cosa sa fare Niman';
  @override
  String get welcomeTourCommand => 'Fai il tour';
  @override
  String get tourDone => 'Fine';
  @override
  String get tourOfferTitle => 'Ti faccio vedere?';
  @override
  String get tourOfferBody =>
      "Qualche passo nell'app, indicando i comandi veri. Puoi "
      'fermarti a qualsiasi passo e riprenderlo dopo dalla palette '
      'dei comandi.';
  @override
  String get tourOfferYes => 'Mostrami';
  @override
  String get tourOfferNo => 'Non ora';
  @override
  String get tourTreeTitle => 'La tua libreria';
  @override
  String get tourTreeBody =>
      'Questa è la cartella che hai scelto, cartella per cartella. '
      'Tutto ciò che fai a un file fuori da Niman compare qui '
      'appena arriva.';
  @override
  String get tourCreateTitle => 'Crea una nota';
  @override
  String get tourCreateBody =>
      'Note, liste, note vocali, modelli, cartelle e la nota rapida '
      'partono tutti da qui.';
  @override
  String get tourNoteTitle => 'Una nota alla volta';
  @override
  String get tourNoteBody =>
      'La nota sullo schermo; quelle che hai aperto restano in '
      'schede sopra, e un secondo pannello può aprirsi accanto in '
      'una finestra larga.';
  @override
  String get tourModesTitle => 'Tre modi per scrivere';
  @override
  String get tourModesBody =>
      'Scrivi il sorgente Markdown, scrivilo come si legge, oppure '
      "leggilo — questo interruttore è per nota, e l'impostazione "
      'della libreria decide cosa si apre.';
  @override
  String get tourToolbarTitle => 'La barra degli strumenti';
  @override
  String get tourToolbarBody =>
      'La formattazione sulla riga in cui sei, e le stesse azioni '
      'col tasto destro. Ogni costrutto che Niman legge è nel '
      'bigino.';
  @override
  String get tourCheatsheetTitle => 'Ogni costrutto, scritto di fianco';
  @override
  String get tourCheatsheetBody =>
      'Questo è il bigino. Ogni esempio si può copiare, e Inserisci '
      'lo mette nella nota che hai aperta.';
  @override
  String get tourCheatsheetOpen => 'Aprilo';
  @override
  String get tourDockTitle => 'Struttura, tag, cronologia';
  @override
  String get tourDockBody =>
      'La struttura della nota, i suoi tag e le sue versioni '
      'passate, di fianco. Sul telefono il menu della nota apre gli '
      'stessi tre.';
  @override
  String get tourLibraryTitle => 'Il menu della libreria';
  @override
  String get tourLibraryBody =>
      'La tua libreria ha il suo nome in cima alla barra. Il suo menu '
      'apre un’altra libreria, mostra la sincronizzazione, importa una '
      'cartella e chiude questa.';
  @override
  String get tourPlacesBody =>
      'Home, Note, Attività, Diario, Libri, Studio, Progetti e '
      'Statistiche, ognuno con il suo nome. Un clic destro su uno apre '
      'il suo menu: aprirlo di lato alle tue note, o nasconderlo dalla '
      'barra.';
  @override
  String get tourBarBody =>
      'I quattro luoghi che usi di più; Impostazioni → Navigazione li '
      'sceglie. Gli altri sono sotto Altro.';
  @override
  String get tourColumnTitle => 'Una colonna per ogni luogo';
  @override
  String get tourColumnBody =>
      'Accanto alle note, ogni luogo ha la sua colonna: l’albero di Note, '
      'le viste di Attività, il mese del Diario, gli scaffali di Libri, i '
      'mazzi di Studio. Premere il luogo in cui sei la mostra o la '
      'nasconde.';
  @override
  String get tourSearchBody =>
      'Note, attività, comandi e impostazioni in un’unica ricerca: scrivi '
      'per saltare a uno, o per eseguirlo.';
  @override
  String get tourCreatePhoneBody =>
      'Il + apre il foglio Nuovo: una nota, un’attività, un evento, la '
      'voce di oggi del diario e il resto. Tenuto premuto, fa ciò per cui '
      'il luogo è fatto.';
  @override
  String get tourMoreBody =>
      'I luoghi che la barra lascia fuori, poi la libreria — cambio, '
      'sincronizzazione, importazione, cestino — e le Impostazioni.';
  @override
  String get tourNotePhoneBody =>
      'La nota sullo schermo. Le note che hai aperto restano aperte: il '
      'conteggio nella sua barra apre l’elenco.';
  @override
  String welcomePageOf(int page, int of) => '$page di $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Spunta le caselle annidate';
  @override
  String get cascadeChecklistSubtitle =>
      'Spuntare una casella spunta quelle annidate sotto. Toglierla '
      'le lascia come sono.';
  @override
  String get linkPreviewTitle => 'Anteprima dei link';
  @override
  String get linkPreviewSubtitle =>
      'Passa il mouse su un link nella lettura, o tieni premuto Ctrl (⌘ su '
      'Mac) su uno nell’editor, per vedere la nota a cui punta in una '
      'piccola scheda. Su uno schermo touch, tieni premuto un link nella '
      'lettura.';
  @override
  String get linkPreviewOpen => 'Apri';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => "Ricostruisci l'indice";

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Intendevi $fix?';
  @override
  String get templateHintNoFix =>
      'Nessuna correzione proposta — il testo resta come scritto.';
  @override
  String get templateHintFixAction => 'Correggi';
  @override
  String get templateHintDismissAction => 'Ignora';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problema in questo modello'
      : '$count problemi in questo modello';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Titoli in $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blocchi in $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Titoli in tutta la libreria';
  @override
  String get wikilinkBlocksEverywhere => 'Blocchi in tutta la libreria';
  @override
  String wikilinkPlacesIn(String named) => 'Posizioni in $named';
  @override
  String get wikilinkThisNote => 'questa nota';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Nessun titolo corrisponde a “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Nessun blocco corrisponde a “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Nessuna nota corrisponde a “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Nessun file corrisponde a “$query”.';
  @override
  String get wikilinkNoHeading => 'questa nota non ha un titolo con quel nome';
  @override
  String get wikilinkNoBlock => 'questa nota non ha un blocco con quell’id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'nessuna nota della libreria ha un titolo simile';
  @override
  String get wikilinkNoBlockAnywhere =>
      'nessuna nota della libreria ha un blocco con quell’id';
  @override
  String get wikilinkNoNote => 'niente nella libreria ha quel nome o alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'La pagina si sceglie, non si indica da un elenco: digita il suo numero.';
  @override
  String get wikilinkFooterMove => 'sposta';
  @override
  String get wikilinkFooterOr => 'o';
  @override
  String get wikilinkFooterInsert => 'inserisci';
  @override
  String get wikilinkFooterClose => 'chiudi';
  @override
  String get suggesterPageHint => 'digita un numero';
  @override
  String get suggesterChapterHint => 'indica un file del libro';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'parentesi aperte non chiuse: nulla chiude questo segnaposto';
  @override
  String get templateProblemEmptyPlaceholder =>
      'segnaposto vuoto: non c’è alcun nome tra le parentesi';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'segnaposto sconosciuto “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” non ha un’etichetta: non chiede nulla, e il segnaposto resta al '
      'suo posto';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” non ha un nome: non conta nulla, e il segnaposto resta al suo '
      'posto';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” non accetta filtri: il cursore non viene posizionato, e il '
      'segnaposto resta al suo posto';
  @override
  String get templateProblemUnclosedQuote =>
      'virgoletta non chiusa nel formato data: tutto ciò che segue viene letto '
      'come testo normale';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'token data sconosciuto “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'filtro vuoto: non c’è alcun nome dopo la “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” sposta una data: solo $formats accettano uno spostamento, e '
      'solo prima di qualsiasi altro filtro';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” non è uno spostamento di data: uno spostamento è un numero e '
      'un’unità, come “+7d” o “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” si aggancia a $units, non a “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” vuole un numero per la sua larghezza, e “$argument” non lo è';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtro sconosciuto “$name”';
  @override
  String get diagramTitle => 'Diagramma';

  @override
  String get fullScreen => 'Schermo intero';
  @override
  String get commandInsertDiagram => 'Inserisci diagramma…';

  @override
  String get toolbarDiagram => 'Diagramma';

  @override
  String diagramAllKinds(int count) => 'Tutti i $count tipi';

  @override
  String get diagramCommonKinds => 'Tipi comuni';

  @override
  String diagramOpensBuilder(String kind) => '$kind, apre la creazione guidata';

  @override
  String diagramInsertsStarter(String kind) =>
      '$kind, inserisce uno schema di partenza';

  @override
  String get diagramKindFlowchart => 'Diagramma di flusso';

  @override
  String get diagramHintFlowchart => 'Passi e decisioni';

  @override
  String get diagramKindSequence => 'Sequenza';

  @override
  String get diagramHintSequence => 'Messaggi in ordine';

  @override
  String get diagramKindPie => 'Torta';

  @override
  String get diagramHintPie => 'Quote di un totale';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Attività con date';

  @override
  String get diagramKindMindMap => 'Mappa mentale';

  @override
  String get diagramHintMindMap => 'Idee attorno a una radice';

  @override
  String get diagramKindTimeline => 'Cronologia';

  @override
  String get diagramHintTimeline => 'Eventi in ordine';

  @override
  String get diagramKindClass => 'Classi';

  @override
  String get diagramHintClass => 'Tipi e relazioni';

  @override
  String get diagramKindState => 'Stati';

  @override
  String get diagramHintState => 'Stati e transizioni';

  @override
  String get diagramKindEr => 'Entità-relazione';

  @override
  String get diagramHintEr => 'Entità e relazioni';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Persone e sistemi';

  @override
  String get diagramKindRequirement => 'Requisiti';

  @override
  String get diagramHintRequirement => 'Requisiti e chi li soddisfa';

  @override
  String get diagramKindJourney => 'Percorso utente';

  @override
  String get diagramHintJourney => "Com'è andata un'attività";

  @override
  String get diagramKindGitGraph => 'Grafico Git';

  @override
  String get diagramHintGitGraph => 'Rami e commit';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Schede in colonne';

  @override
  String get diagramKindQuadrant => 'Quadrante';

  @override
  String get diagramHintQuadrant => 'Punti su due assi';

  @override
  String get diagramKindXyChart => 'Grafico XY';

  @override
  String get diagramHintXyChart => 'Barre e linee';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Flussi tra nodi';

  @override
  String get diagramKindBlock => 'Blocchi';

  @override
  String get diagramHintBlock => 'Blocchi su una griglia';

  @override
  String get diagramKindPacket => 'Pacchetto';

  @override
  String get diagramHintPacket => 'Campi per bit';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Curve sugli assi';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Un albero ad aree';

  @override
  String get diagramKindArchitecture => 'Architettura';

  @override
  String get diagramHintArchitecture => 'Servizi e collegamenti';

  @override
  String get commandExpandSelection => 'Espandi selezione';

  @override
  String get commandShrinkSelection => 'Riduci selezione';

  @override
  String get commandGoToHeading => 'Vai al titolo';

  @override
  String get commandGoToLine => 'Vai alla riga';

  @override
  String get commandNextHeading => 'Titolo successivo';

  @override
  String get commandPreviousHeading => 'Titolo precedente';

  @override
  String get commandToggleFold => 'Comprimi o espandi';

  @override
  String get commandFoldAll => 'Comprimi tutto';

  @override
  String get commandUnfoldAll => 'Espandi tutto';

  @override
  String goToLineHint(int line, int lines) =>
      'Riga $line di $lines. Scrivi un numero di riga, o riga:colonna.';

  @override
  String get commandInsertTemplate => 'Inserisci modello';
  @override
  String get commandInsertColumns => 'Inserisci colonne';

  @override
  String get commandInsertEisenhower => 'Inserisci matrice di Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matrice di Eisenhower';

  @override
  String get commandInsertMindMap => 'Inserisci mappa mentale';

  @override
  String get commandConvertListToMindMap => 'Converti elenco in mappa mentale';
  @override
  String get commandMoveLineUp => 'Sposta riga su';
  @override
  String get commandMoveLineDown => 'Sposta riga giù';
  @override
  String get commandDuplicateLineUp => 'Duplica riga sopra';
  @override
  String get commandDuplicateLineDown => 'Duplica riga sotto';
  @override
  String get commandDeleteLine => 'Elimina riga';
  @override
  String get commandInsertLineBelow => 'Inserisci riga sotto';
  @override
  String get commandInsertLineAbove => 'Inserisci riga sopra';
  @override
  String get commandSelectLine => 'Seleziona riga';

  @override
  String get commandFormatTable => 'Formatta tabella';
  @override
  String get commandGoToMatchingBracket => 'Vai alla parentesi corrispondente';
  @override
  String get commandToggleComment => 'Attiva/disattiva commento';
  @override
  String get commandJoinLines => 'Unisci righe';
  @override
  String get commandUpperCase => 'Trasforma in maiuscolo';
  @override
  String get commandLowerCase => 'Trasforma in minuscolo';
  @override
  String get commandTitleCase => 'Trasforma in iniziali maiuscole';
  @override
  String get commandSortLinesAscending => 'Ordina righe in modo crescente';
  @override
  String get commandSortLinesDescending => 'Ordina righe in modo decrescente';
  @override
  String get toolMindMapSubtitle =>
      'Sostituisce con una mappa mentale l’elenco in cui si trova il cursore';

  @override
  String get toolMindMapNeedsList => 'Il cursore non è in un elenco';

  @override
  String get toolEisenhowerSubtitle =>
      'Una griglia di attività urgenti e importanti';

  @override
  String get eisenhowerUrgent => 'Urgente';

  @override
  String get eisenhowerNotUrgent => 'Non urgente';

  @override
  String get eisenhowerImportant => 'Importante';

  @override
  String get eisenhowerNotImportant => 'Non importante';

  @override
  String get toolNeedsEditor => 'La nota non è aperta nell’editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Riconoscimento del testo';

  @override
  String get ocrIntro =>
      'Legge il testo di PDF scansionati e immagini in una nota '
      'accanto a essi. Funziona su questo dispositivo: il motore e '
      'ogni lingua si scaricano una volta sola, quando servono la '
      'prima volta.';

  @override
  String get ocrEngineTitle => 'Motore';

  @override
  String get ocrEngineSystem => 'Libreria di sistema';

  @override
  String get ocrEngineBundled => "Incluso nell'app";

  @override
  String get ocrEngineUnavailable => 'Nessun motore per questo dispositivo';

  @override
  String get ocrEngineDeleteTitle => 'Eliminare il motore?';

  @override
  String get ocrQualityTitle => 'Qualità';

  @override
  String get ocrQualityFast => 'Veloce';

  @override
  String get ocrQualityBest => 'Migliore';

  @override
  String get ocrQualityHint =>
      'Veloce: 1–4 MB per lingua, rapida su qualsiasi dispositivo. '
      'Migliore: 10–15 MB per lingua, più precisa sulle scansioni '
      'difficili, da due a tre volte più lenta. Ogni qualità ha le '
      'sue lingue.';

  @override
  String get ocrLanguageTitle => 'Lingua predefinita';

  @override
  String get ocrAlsoTitle => 'Seconda lingua';

  @override
  String get ocrAlsoSubtitle => 'Per le pagine che mescolano due lingue';

  @override
  String get ocrAlsoNone => 'Nessuna';

  @override
  String ocrOnDevice(String size) => 'Su questo dispositivo · $size';

  @override
  String get ocrOtherLanguages => 'Altre lingue';

  @override
  String ocrSearchLanguages(int count) => 'Cerca tra $count lingue';

  @override
  String get ocrLanguageDefault => 'Predefinita';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Eliminare $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Libera $size. Si riscarica quando il riconoscimento del '
      'testo ne ha bisogno.';

  @override
  String get ocrRecognizeAction => 'Riconosci il testo';

  @override
  String get ocrPagesTitle => 'Pagine';

  @override
  String ocrPagesAll(int count) => 'Tutte e $count';

  @override
  String ocrPagesThis(int page) => 'Questa pagina ($page)';

  @override
  String get ocrPagesFrom => 'Da';

  @override
  String get ocrPagesTo => 'a';

  @override
  String get ocrSavedAs => 'Salvato come';

  @override
  String get ocrSavedAsHint =>
      'Una nota accanto al file, una sezione per pagina. La ricerca '
      'la trova come ogni nota.';

  @override
  String get ocrPdfHasText =>
      'Questo PDF contiene già del testo: forse non serve riconoscerlo.';

  @override
  String ocrNeedsDownload(String size) => 'Prima, un download di $size';

  @override
  String get ocrNeedsDownloadHint => 'Una volta sola: poi funziona offline.';

  @override
  String get ocrDownloadAndRecognize => 'Scarica e riconosci';

  @override
  String ocrRecognizing(int page, int total) =>
      'Riconoscimento p. $page di $total';

  @override
  String get ocrPreparing => 'Download di ciò che serve al riconoscimento…';

  @override
  String ocrRecognized(int words) => 'Testo riconosciuto · $words parole';

  @override
  String get ocrOpenText => 'Apri il testo';

  @override
  String get ocrFailed => 'Riconoscimento del testo non riuscito';

  @override
  String get commandNeedOcrFile => "Serve un PDF o un'immagine sullo schermo";

  @override
  String get ocrTextTitle => 'Testo';

  @override
  String get ocrScanTitle => 'Scansione';

  @override
  String get ocrOpenAsNote => 'Apri come nota';

  @override
  String get ocrShowText => 'Mostra il testo';

  @override
  String get ocrHideText => 'Nascondi il testo';

  @override
  String get ocrCopyText => 'Copia';
  @override
  String get ocrAreaTitle => 'Testo riconosciuto';
  @override
  String get ocrAreaAction => "Testo di un'area";
  @override
  String get ocrAreaNothing => 'Nessun testo trovato.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page: $lines righe hanno perso la posizione sulla '
      'scansione. Lì le annotazioni si legano alla pagina intera.';

  @override
  String ocrRecognizeAgain(int page) => 'Riconosci di nuovo p. $page';

  @override
  String get captureWebPage => 'Cattura pagina web';

  @override
  String get capturePageField => 'Pagina';

  @override
  String get captureFromClipboard => 'Presa dagli appunti.';

  @override
  String get captureInvalidUrl =>
      'Un indirizzo web comincia con http:// o https://.';

  @override
  String get captureRead => 'Leggi';

  @override
  String get captureDownloading => 'Download in corso…';

  @override
  String captureDownloaded(String size) => 'Scaricata · $size';

  @override
  String captureFewWords(int words) => 'Trovate solo $words parole';

  @override
  String get captureRunningBrowser => 'La pagina gira in un browser…';

  @override
  String get captureBrowserPrivacy =>
      'Il browser gira nascosto, con un profilo tutto suo che poi viene '
      'eliminato: il tuo browser e i suoi accessi non vengono toccati.';

  @override
  String get captureReadInBrowser =>
      'Letta dopo aver eseguito la pagina in un browser';

  @override
  String get captureNoArticle =>
      'Nessun articolo trovato: la nota tiene il titolo, la descrizione e il '
      'link.';

  @override
  String get captureTitleField => 'Titolo';

  @override
  String get captureFolderField => 'Cartella';

  @override
  String get captureAddTag => 'Aggiungi un tag';

  @override
  String get capturePreview => 'Anteprima';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words parole · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Scarica le $count immagini in $folder/';

  @override
  String get captureRemoved => 'Tolto';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts script e $styles stili';

  @override
  String get captureRemovedMenu => 'Il menu di navigazione';

  @override
  String get captureRemovedBanner => 'Un banner dei cookie';

  @override
  String captureRemovedAround(int words) =>
      'Il resto della pagina · $words parole';

  @override
  String get captureSaveNote => 'Salva nota';

  @override
  String get captureSaving => 'Salvataggio…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman non è riuscito a leggere questa pagina: mostra il testo solo '
      'dopo un accesso o uno script che non ha potuto eseguire. [Apri il '
      'link](<$url>) per leggerla.';

  @override
  String get captureFailScheme =>
      'Si possono catturare solo pagine http e https.';

  @override
  String get captureFailRedirects => 'La pagina reindirizza troppe volte.';

  @override
  String get captureFailTimeout => 'La pagina non ha risposto in tempo.';

  @override
  String get captureFailTooLarge => 'La pagina supera i 10 MB.';

  @override
  String get captureFailNotHtml =>
      "Questa non è una pagina web: è un file, un PDF o un'immagine.";

  @override
  String captureFailStatus(String code) =>
      'Il sito ha risposto con un errore ($code).';

  @override
  String get captureFailNetwork =>
      'La pagina non è raggiungibile: controlla la connessione.';

  @override
  String get captureDropHint => 'Rilascia per catturare questa pagina';

  @override
  String get captureDropDetail =>
      'Si apre la finestra di cattura con questa pagina.';

  @override
  String get captureSaveToNiman => 'Salva in Niman';

  @override
  String get captureBackgroundHint =>
      'Torni al browser; una notifica ti dirà quando la nota è pronta.';

  @override
  String get captureAppendToNote => 'Aggiungi a una nota';

  @override
  String get captureAppend => 'Aggiungi';

  @override
  String captureReadingHost(String host) => 'Lettura di $host…';

  @override
  String captureSavedTitle(String title) => 'Salvata: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words parole · $images immagini';

  @override
  String get captureSavedUnreadable => "Salvata senza l'articolo";

  @override
  String captureUnreadableBody(String host) =>
      'Impossibile leggere $host: titolo, descrizione e link conservati';

  @override
  String captureQuoteAdded(String note) => 'Citazione aggiunta a $note';

  @override
  String captureQuoteFrom(String title) => 'da «$title»';

  @override
  String captureFailedTitle(String host) => 'Impossibile catturare $host';

  @override
  String get captureShowFolder => 'Mostra cartella';

  @override
  String get captureOpen => 'Apri';

  @override
  String get captureQuote => 'Citazione';

  @override
  String captureNewNoteIn(String folder) => 'Nuova nota in $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Scarica le immagini in $folder/';

  @override
  String get highlightAction => 'Evidenzia';

  @override
  String get highlightMark => 'Evidenziazione';
  @override
  String get gatherHighlightsAction => 'Raccogli le evidenziazioni';
  @override
  String get gatherHighlightsEmpty => 'Ancora nulla di evidenziato o annotato.';
  @override
  String get gatherHighlightsKeep => 'Tieni nella nota delle annotazioni';
  @override
  String get gatherHighlightsKept => 'Salvato nella nota delle annotazioni.';
  @override
  String get gatherHighlightsHeading => 'Evidenziazioni';

  @override
  String get highlightRemove => 'Rimuovi evidenziazione';

  @override
  String get highlightFailed => "Impossibile salvare l'evidenziazione";

  @override
  String get highlightYellow => 'Giallo';

  @override
  String get highlightGreen => 'Verde';

  @override
  String get highlightBlue => 'Blu';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Ascolta';

  @override
  String get highlightInYellow => 'Evidenzia in giallo';

  @override
  String get highlightInGreen => 'Evidenzia in verde';

  @override
  String get highlightInBlue => 'Evidenzia in blu';

  @override
  String get highlightInPink => 'Evidenzia in rosa';

  @override
  String get otherApps => 'Altre app';

  @override
  String otherAppsCount(int count) =>
      'Traduttori, assistenti, ricerca: $count app';

  @override
  String get otherAppsPinned => 'In primo piano';

  @override
  String get otherAppsAll => 'Tutte';

  @override
  String get otherAppsPinHint =>
      'La puntina porta un’app nel primo foglio, sopra «Altre app».';

  @override
  String otherAppsFailed(String app) => '$app non ha potuto prendere il testo';

  @override
  String get otherAppsBack => 'Torna ad Altro';

  @override
  String get highlightCopy => 'Copia';

  @override
  String get pasteAsMarkdown => 'Incolla come Markdown';

  @override
  String get pastedAsTable => 'Incollato come tabella';

  @override
  String get pastedAsLink => 'Incollato come link';

  @override
  String get pasteAsText => 'Incolla come testo';

  @override
  String attachFailed(String name) => 'Impossibile allegare $name';

  @override
  String get pastedAsMarkdown => 'Incollato come Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Incollato come Markdown · con il link a $host';

  @override
  String get settingsAreaNavigation => 'Navigazione';

  @override
  String get navigationIntro =>
      'Trascina un luogo dove lo vuoi; uno nascosto resta nella palette dei '
      'comandi. Sul computer la colonna di sinistra mostra tutti tranne i '
      'nascosti, in quest’ordine.';

  @override
  String get navigationScopeLibrary => 'Questa libreria';

  @override
  String get navigationScopeDevice => 'Solo su questo dispositivo';

  @override
  String get tabMore => 'Altro';
  @override
  String get navigationPhoneBar => 'Barra del telefono';
  @override
  String get navigationSectionBar => 'Nella barra';
  @override
  String get navigationSectionMore => 'Sotto Altro';
  @override
  String get navigationSectionHidden => 'Nascosti';
  @override
  String get navigationNothingHidden => 'Niente di nascosto';
  @override
  String get navigationMoveToBar => 'Sposta nella barra';
  @override
  String get navigationMoveUnderMore => 'Sposta sotto Altro';
  @override
  String get navigationBarFull =>
      'La barra tiene quattro luoghi: prima togline uno';
  @override
  String get navigationLastInBar => 'Un luogo resta sempre nella barra';
  @override
  String navigationNotInBar(String place) => '$place non può stare nella barra';
  @override
  String backToPlace(String place) => 'torna a $place';
  @override
  String get morePlaces => 'Luoghi';
  @override
  String get moreImportConvert => 'Importa e converti';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflitto' : '$count conflitti';
  @override
  String get navigationAlwaysShown => 'Sempre visibile';
  @override
  String get featuresTitle => 'Funzionalità';
  @override
  String get featureOffInFeatures => 'Disattivato in Funzionalità';
  @override
  String get featureOffInLibrary => 'Disattivato in questa libreria';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Disattivato in questa libreria: $feature';
  @override
  String get featureNameSearch => 'Ricerca';
  @override
  String get featureNameQuickNote => 'Nota rapida';
  @override
  String get featureNameTemplates => 'Modelli';
  @override
  String get featureNameCapture => 'Cattura web';
  @override
  String get featureNameTodo => 'Attività e promemoria';
  @override
  String get featureNameJournal => 'Diario';
  @override
  String get featureNameCalendar => 'Calendario';
  @override
  String get featureNameLists => 'Liste';
  @override
  String get featureNameShopping => 'Liste della spesa';
  @override
  String get featureNameAudio => 'Note vocali';
  @override
  String get featureNameTranscription => 'Trascrizione';
  @override
  String get featureNameSlides => 'Presentazioni';
  @override
  String get featureNameFlashcards => 'Flashcard e Studio';
  @override
  String get featureNameReaders => 'Lettori PDF, EPUB e fumetti';
  @override
  String get featureNameAnnotations => 'Annotazioni';
  @override
  String get featureNameOcr => 'Riconoscimento del testo';
  @override
  String get featureNameHome => 'Home';
  @override
  String get featureNameWidgets => 'Widget della schermata Home';
  @override
  String get featuresDescription =>
      'Cosa usa questa libreria. Disattivare non cancella nulla dai tuoi file.';
  @override
  String get featuresPresetLabel => 'Preimpostazione';
  @override
  String get featurePresetEverything => 'Tutto';
  @override
  String get featurePresetWriting => 'Scrittura';
  @override
  String get featurePresetNotesOnly => 'Solo note';
  @override
  String get featurePresetTasks => 'Attività e diario';
  @override
  String get featurePresetCustom => 'Personalizzata';
  @override
  String get featurePresetEverythingHint => 'tutta l’app';
  @override
  String get featurePresetWritingHint => 'note, ricerca, modelli, lettori';
  @override
  String get featurePresetNotesOnlyHint => 'note, ricerca, collegamenti';
  @override
  String get featurePresetTasksHint => 'attività, diario, calendario, Home';
  @override
  String get featuresSectionFinding => 'Cercare e scrivere';
  @override
  String get featuresSectionPlanning => 'Pianificazione';
  @override
  String get featuresSectionKinds => 'Tipi di nota';
  @override
  String get featuresSectionReading => 'Lettura';
  @override
  String get featuresSectionAround => 'Intorno all’app';
  @override
  String featureNeeds(String feature) => 'Richiede $feature';
  @override
  String get featureAboutSearch => 'Trova parole in tutte le note';
  @override
  String get featureAboutQuickNote => 'Una nota sempre a portata di mano';
  @override
  String get featureAboutTemplates => 'Note nuove già impostate';
  @override
  String get featureAboutCapture => 'Salva pagine web e citazioni come note';
  @override
  String get featureAboutTodo => 'Cose da fare in todo.txt, con promemoria';
  @override
  String get featureAboutJournal => 'Una nota al giorno';
  @override
  String get featureAboutCalendar => 'Eventi in calendar.txt, con promemoria';
  @override
  String get featureAboutLists => 'Note con voci da spuntare';
  @override
  String get featureAboutShopping => 'Cosa comprare, e quanto';
  @override
  String get featureAboutAudio => 'Registrazioni vocali dentro una nota';
  @override
  String get featureAboutTranscription =>
      'Trasforma le registrazioni vocali in testo';
  @override
  String get featureAboutSlides => 'Note mostrate come presentazione';
  @override
  String get featureAboutFlashcards =>
      'Carte con domanda e risposta, per imparare a memoria';
  @override
  String get featureAboutKanban =>
      'Schede che passano da una colonna all’altra man mano che il lavoro '
      'avanza';
  @override
  String get featureAboutReaders => 'Apre PDF, libri e fumetti dentro Niman';
  @override
  String get featureAboutAnnotations =>
      'Evidenziazioni e commenti su ciò che leggi';
  @override
  String get featureAboutCatalogs =>
      'Trova e scarica libri da cataloghi online';
  @override
  String get featureAboutOcr =>
      'Legge il testo nelle immagini e nelle scansioni';
  @override
  String get featureAboutHome =>
      'Una pagina iniziale con i riquadri che scegli';
  @override
  String get featureAboutWidgets =>
      'Le tue attività e le tue note nella schermata Home del telefono';
  @override
  String get featureOffSearch =>
      'Disattivato: niente schermata né comandi di ricerca';
  @override
  String get featureOffQuickNote =>
      'Disattivato: il testo condiviso va in Importa';
  @override
  String get featureOffTemplates =>
      'Disattivato: le nuove note e le voci del diario partono con il loro '
      'contenuto predefinito';
  @override
  String get featureOffCapture =>
      'Disattivato: niente cattura di pagine; i link restano semplici link';
  @override
  String get featureOffTodo =>
      'Disattivato: todo.txt resta un file semplice; niente promemoria';
  @override
  String get featureOffJournal => 'Disattivato: le voci restano note normali';
  @override
  String get featureOffCalendar =>
      'Disattivato: calendar.txt resta un file semplice; niente promemoria '
      'degli eventi';
  @override
  String get featureOffKind => 'Disattivato: si aprono come note normali';
  @override
  String get featureOffTranscription =>
      'Disattivato: niente azione di trascrizione; le note vocali si '
      'registrano e si ascoltano';
  @override
  String get featureOffReaders => 'Disattivato: si aprono nell’app di sistema';
  @override
  String get featureOffAnnotations =>
      'Disattivato: niente evidenziazioni né segni; le note già create restano';
  @override
  String get featureOffOcr =>
      'Disattivato: niente scansione; il testo già letto resta';
  @override
  String get featureOffHome => 'Disattivato: niente schermata né riquadri Home';
  @override
  String get featureOffWidgets =>
      'Disattivato: i widget mostrano che la funzione è disattivata';
  @override
  String get featuresIntroTitle => 'Scegli cosa usa questa libreria';
  @override
  String get featuresIntroBody =>
      'Niman ora ti lascia scegliere cosa usa questa libreria. Tutto è '
      'attivo; disattiva ciò che non ti serve. Potrai cambiarlo più tardi in '
      'Impostazioni → Funzionalità.';
  @override
  String get featuresIntroDone => 'Fatto';
  @override
  String get featuresCreatedTitle => 'A cosa serve questa libreria?';
  @override
  String get featuresCreatedBody =>
      'Scegli un punto di partenza. Imposta solo gli interruttori qui sotto; '
      'puoi cambiarli uno a uno, ora o più tardi in Impostazioni → '
      'Funzionalità.';
  @override
  String get featuresShowIntroTitle => 'Mostra di nuovo questa introduzione';
  @override
  String get featuresShowIntroBody =>
      'La scheda che spiega questa schermata. Non cambia nessun interruttore.';
  @override
  String get featuresShowIntroAction => 'Mostra';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 promemoria annullato' : '$count promemoria annullati';
  @override
  String get navigationStart => 'Si apre su';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden è nascosta: l’app si apre su $start.';

  @override
  String get newSlidesTitle => 'Nuova presentazione';

  @override
  String get newSlidesDefault => 'La mia presentazione';

  @override
  String get showSlidesTooltip => 'Mostra slide';

  @override
  String get slidesPresent => 'Presenta';

  @override
  String get slidesPresenterView => 'Vista relatore';

  @override
  String get slidesMarkdownPreview => 'Anteprima Markdown';

  @override
  String get slidesExportPdf => 'Esporta slide in PDF';

  @override
  String get slidesSpeakerNotes => 'Note del relatore';

  @override
  String get slidesOverview => 'Panoramica';

  @override
  String get slidesNotes => 'Note';

  @override
  String get slidesExit => 'Esci';

  @override
  String get slidesPrevious => 'Precedente';

  @override
  String get slidesNext => 'Successiva';

  @override
  String get slidesNow => 'Ora';

  @override
  String get slidesElapsed => 'Trascorso';

  @override
  String get slidesSlideOnly => 'Solo slide';

  @override
  String get slidesPause => 'Pausa';

  @override
  String get slidesRestart => 'Ricomincia';

  @override
  String get slidesSwipeToExit => 'Scorri in giù per uscire';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Serve una presentazione aperta';

  @override
  String get slidesTemplateSecond => 'Seconda slide';

  @override
  String get slidesTemplatePoint => 'Un punto';

  @override
  String get slidesTemplateNote => 'cosa dire qui — lo vedi solo tu.';

  @override
  String get tabHome => 'Home';

  @override
  String get homeTileActions => 'Azioni';

  @override
  String get homeTileJournalToday => 'Diario di oggi';

  @override
  String get homeTileTasksDue => 'Attività in scadenza';

  @override
  String get homeTileRecent => 'Modificate di recente';
  @override
  String get homeTileContinueReading => 'Continua a leggere';

  @override
  String get homeTilePinned => 'Fissate';

  @override
  String get homeTileJournalCalendar => 'Calendario del diario';

  @override
  String get homeTileTopTags => 'Tag principali';

  @override
  String get homeTileRandomNote => 'Nota a caso';

  @override
  String get homeTileSearch => 'Ricerca salvata';

  @override
  String get homeJournalEmpty => 'Oggi non hai ancora scritto niente.';

  @override
  String get homeJournalWrite => 'Scrivi la pagina di oggi';

  @override
  String get homeTasksEmpty => 'Nessuna attività aperta.';
  @override
  String get homeTileEventsToday => 'Eventi di oggi';
  @override
  String get homeEventsEmpty => 'Nessun evento oggi';

  @override
  String get homeNotesEmpty => 'Ancora nessuna nota.';
  @override
  String get homeReadingEmpty => 'Nessun libro, fumetto o PDF iniziato.';

  @override
  String get homePinnedEmpty => 'Fissa una nota e comparirà qui.';

  @override
  String get homeTagsEmpty => 'Ancora nessun tag.';

  @override
  String get homeSearchEmpty => 'Nessun risultato.';

  @override
  String get homeSearchNoQuery => 'Ancora nessuna ricerca.';

  @override
  String get homeRandomAnother => "Un'altra";

  @override
  String get homeEdit => 'Modifica home';

  @override
  String get homeEditDone => 'Fatto';

  @override
  String get homeReset => 'Ripristina';

  @override
  String get homeResetTitle => 'Ripristinare la home?';

  @override
  String get homeResetBody => 'Tutti i riquadri tornano alla home predefinita.';

  @override
  String get homeUseLibraryTitle => 'Usare la home della libreria?';

  @override
  String get homeUseLibraryBody =>
      'La home propria di questo dispositivo viene scartata e torna quella '
      'della libreria.';

  @override
  String get homeUseLibraryConfirm => 'Scarta';

  @override
  String get homeAddTiles => 'Aggiungi riquadri';

  @override
  String get homeHiddenTiles => 'Nascosti';

  @override
  String get homeTileOnHome => 'Già nella home';

  @override
  String get homeTileHide => 'Nascondi';

  @override
  String get homeTileShow => 'Mostra';

  @override
  String get homeTileMove => 'Sposta e ridimensiona';

  @override
  String get homeMoveLeft => 'Sposta a sinistra';

  @override
  String get homeMoveRight => 'Sposta a destra';

  @override
  String get homeMoveUp => 'Sposta in alto';

  @override
  String get homeMoveDown => 'Sposta in basso';

  @override
  String get homeWider => 'Più largo';

  @override
  String get homeNarrower => 'Più stretto';

  @override
  String get homeTaller => 'Più alto';

  @override
  String get homeShorter => 'Più basso';

  @override
  String get homeTileSettings => 'Impostazioni del riquadro';

  @override
  String get homeSearchName => 'Nome';

  @override
  String get homeSearchQuery => 'Ricerca';

  @override
  String get homeSearchQueryHint => 'Parole, oppure chiave = valore';

  @override
  String get homeGridHint =>
      'Trascina un riquadro per spostarlo, il suo angolo per ridimensionarlo.';

  @override
  String get homeColumnHint =>
      'Tieni premuto un riquadro e trascinalo per spostarlo. Trascina il '
      'suo angolo per ridimensionarlo.';

  @override
  String get homeActionAdd => 'Aggiungi azione';

  @override
  String get homeActionAsk => 'Chiedi';

  @override
  String get homeActionAskHint => 'Chiesto quando si preme il pulsante';

  @override
  String get homeActionCaptureFolder => 'La cartella delle catture';

  @override
  String get homeActionDefaultFolder => 'Dove vanno le nuove note';

  @override
  String get homeActionContext => 'Contesto';

  @override
  String get homeActionEdit => 'Modifica azione';

  @override
  String get homeActionFieldAdd => 'Aggiungi campo';

  @override
  String get homeActionFieldKey => 'Chiave del frontmatter';

  @override
  String get homeActionFields => 'Campi';

  @override
  String get homeActionFixed => 'Fisso';

  @override
  String get homeActionFixedHint => 'Testo, oppure {{date}}';

  @override
  String get homeActionFolder => 'Cartella';

  @override
  String get homeActionIcon => 'Icona';

  @override
  String get homeActionKind => 'Fa';

  @override
  String get homeActionKindOpenNote => 'Apri una nota';

  @override
  String get homeActionLabel => 'Etichetta';

  @override
  String get homeActionNoNote => 'Nessuna nota scelta';

  @override
  String get homeActionNote => 'Nota';

  @override
  String get homeActionNoTemplate => 'Nessuno: una nota vuota';

  @override
  String get homeActionNoteName => 'Nome';

  @override
  String get homeActionOpenAfter => 'Apri dopo la creazione';

  @override
  String get homeActionProject => 'Progetto';

  @override
  String get homeActionTemplate => 'Modello';

  @override
  String homeActionMissing(String path) => '$path non è più nella libreria';

  @override
  String get flashcardsName => 'Flashcard';
  @override
  String get newFlashcardsTitle => 'Nuove flashcard';
  @override
  String get newFlashcardsDefault => 'Le mie flashcard';
  @override
  String get showFlashcardsTooltip => 'Mostra le flashcard';
  @override
  String get flashcardsNoCategory => 'Senza categoria';
  @override
  String flashcardsDueCount(int count) => '$count da ripassare';
  @override
  String flashcardsNewCount(int count) => '$count nuove';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 carta' : '$count carte';
  @override
  String flashcardsStudyCount(int count) => 'Studia $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Studia 1 carta' : 'Studia $count carte';
  @override
  String get flashcardsStudyDeck => 'Studia questo mazzo';
  @override
  String get flashcardsAddCard => 'Aggiungi carta';
  @override
  String get flashcardsQuestion => 'Domanda';
  @override
  String get flashcardsAnswer => 'Risposta';
  @override
  String get flashcardsNextColumn => 'Prossima';
  @override
  String get flashcardsDue => 'Da ripassare';
  @override
  String get flashcardsNew => 'Nuova';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'tra 1 giorno' : 'tra $count giorni';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'tra 1 mese' : 'tra $count mesi';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'tra 1 anno' : 'tra $count anni';
  @override
  String get flashcardsRepeated => 'Ripetuta';
  @override
  String get flashcardsRepeatedTip =>
      'Questa domanda compare più volte nel mazzo';
  @override
  String get flashcardsEmpty => 'Ancora nessuna carta';
  @override
  String get flashcardsEditCard => 'Modifica carta';
  @override
  String get highlightCardsAction => 'Crea una carta';
  @override
  String get highlightCardsCommand =>
      'Crea carte dalle evidenziazioni di questo libro…';
  @override
  String get highlightCardsTitle => 'Carte dalle evidenziazioni';
  @override
  String get highlightCardsCategory => 'Categoria del mazzo';
  @override
  String get highlightCardsExisting => 'Un mazzo esistente…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Carte create: $made · già presenti: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Quella nota non è un mazzo di carte';
  @override
  String get highlightCardsNone => 'Nessuna evidenziazione da cui creare carte';
  @override
  String get flashcardsSuspend => 'Sospendi la carta';
  @override
  String get flashcardsResume => 'Riprendi la carta';
  @override
  String get flashcardsBury => 'Rimanda a domani';
  @override
  String get flashcardsSuspended => 'Sospesa';
  @override
  String get flashcardsBuried => 'Rimandata';
  @override
  String get flashcardsLeech => 'Difficile';
  @override
  String get flashcardsSentence => 'Frase';
  @override
  String get flashcardsEditNote =>
      'Il progresso del ripasso resta finché la domanda non cambia. '
      'Niman riscrive questa carta nella nota.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 riga di tabella' : '$count righe di tabella';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 riga ::' : '$count righe ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 cloze' : '$count cloze';
  @override
  String get flashcardsEditMarkdown => 'Modifica come Markdown';
  @override
  String get flashcardsColumnsTitle => 'Colonne di domanda e risposta';
  @override
  String get flashcardsQuestionColumn => 'Colonna della domanda';
  @override
  String get flashcardsAnswerColumn => 'Colonna della risposta';
  @override
  String get flashcardsColumnsNone =>
      'Nessuna tabella di questa nota ha più di due colonne.';
  @override
  String get flashcardsResetAction => 'Azzera il ripasso di questo mazzo';
  @override
  String get flashcardsResetTitle => 'Azzerare il ripasso?';
  @override
  String get flashcardsResetBody =>
      'Ogni carta di questo mazzo torna nuova. La nota non cambia.';
  @override
  String get flashcardsResetConfirm => 'Azzera';
  @override
  String get commandNeedFlashcardNote =>
      'Richiede una nota di flashcard aperta';

  @override
  String get flashcardsCardsLabel => 'Carte';
  @override
  String get flashcardsShowAnswer => 'Mostra la risposta';
  @override
  String get flashcardsGradeAgain => 'Ancora';
  @override
  String get flashcardsGradeHard => 'Difficile';
  @override
  String get flashcardsGradeGood => 'Bene';
  @override
  String get flashcardsGradeEasy => 'Facile';
  @override
  String get flashcardsToday => 'oggi';
  @override
  String get flashcardsTomorrow => 'domani';
  @override
  String flashcardsReviewTitle(String deck) => 'Studio · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count di nuovo';
  @override
  String get flashcardsDoneToday => 'Finito per oggi';
  @override
  String flashcardsReviewedCount(int count) => '$count ripassate';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Prossime: $when';
  @override
  String get flashcardsNothingScheduled => 'Nessuna carta in programma';
  @override
  String get flashcardsNextDeck => 'Mazzo successivo';
  @override
  String get flashcardsBackToDeck => 'Torna al mazzo';
  @override
  String get flashcardsEndReview => 'Termina il ripasso';
  @override
  String get tabStudy => 'Studio';
  @override
  String get studyEmpty => 'Ancora nessun mazzo';
  @override
  String get studyEmptyHint =>
      'Una nota con type: flashcard è un mazzo di carte.';
  @override
  String get studyStatsTitle => 'Statistiche';
  @override
  String get studyStatsForecast => 'In scadenza nei prossimi 14 giorni';
  @override
  String get studyStatsReviewed =>
      "Carte riviste per l'ultima volta negli ultimi 14 giorni";
  @override
  String studyStatsRetention(int percent) => 'Ricordate: $percent%';
  @override
  String studyStatsStreak(int days) => 'Serie in giorni: $days';
  @override
  String get studyStatsToday => 'Oggi';
  @override
  String get statisticsWeek => 'Settimana';
  @override
  String get statisticsMonth => 'Mese';
  @override
  String get statisticsYear => 'Anno';
  @override
  String get statisticsTasks => 'Attività fatte';
  @override
  String get statisticsJournal => 'Giorni di diario';
  @override
  String get statisticsBooks => 'Libri finiti';
  @override
  String get statisticsReading => 'Tempo di lettura';
  @override
  String get statisticsStudy => 'Tempo di studio';
  @override
  String get statisticsCards => 'Carte ripassate';
  @override
  String get statisticsWords => 'Parole scritte';
  @override
  String get statisticsNotes => 'Note create';
  @override
  String statisticsSince(String date) => 'dal $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Attività, giorni di diario e libri finiti sono contati dai tuoi '
      'file, fin dove arrivano.';
  @override
  String get statisticsFromRecord =>
      'Gli altri numeri sono contati dal giorno in cui la '
      'registrazione è stata attivata.';
  @override
  String get statisticsNothing => 'Niente in questo giorno';
  @override
  String statisticsActiveDays(int days) => 'Giorni attivi: $days';
  @override
  String get statisticsLess => 'Meno';
  @override
  String get statisticsMore => 'Più';
  @override
  String get statisticsRecorded => 'Cosa viene registrato';
  @override
  String get statisticsAskTitle =>
      'Registrare la tua attività in questa libreria?';
  @override
  String get statisticsAskBody =>
      'Niman conta già attività, giorni di diario e libri finiti dai '
      'tuoi file. Queste cose può contarle solo da ora in poi:';
  @override
  String get statisticsReadingHint =>
      'Minuti al giorno, in libri, PDF e fumetti';
  @override
  String get statisticsStudyHint => 'Minuti e carte al giorno';
  @override
  String get statisticsWordsHint =>
      'Parole scritte e note create al giorno, su tutte le note';
  @override
  String get statisticsAskPrivacy =>
      'Si conservano solo i totali giornalieri, nella cartella della '
      'libreria: niente titoli, niente testo. Si sincronizzano con la '
      'libreria. In una libreria condivisa sono quelli di tutti '
      'insieme, senza nomi.';
  @override
  String get statisticsRecord => 'Registra';
  @override
  String get statisticsPrevious => 'Periodo precedente';
  @override
  String get statisticsNext => 'Periodo successivo';
  @override
  String get homeTileActivity => 'Attività svolta';
  @override
  String get statisticsThisWeek => 'Questa settimana';
  @override
  String get studyStatsRecorded => 'Carte ripassate negli ultimi 14 giorni';
  @override
  String get statisticsGoals => 'Obiettivi';
  @override
  String get statisticsGoalsHint =>
      'Mostrati nella pagina Statistiche e nel riquadro Attività svolta. '
      'Nessuna notifica';
  @override
  String get statisticsGoalBooks => 'Libri in un anno';
  @override
  String get statisticsGoalMinutes => 'Minuti di lettura al giorno';
  @override
  String statisticsBooksIn(String year) => 'Libri nel $year';
  @override
  String get statisticsReadToday => 'Letto oggi';
  @override
  String statisticsOf(String done, String goal) => '$done di $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Serve la registrazione del Tempo di lettura';
  @override
  String get featureAboutStatistics =>
      'Attività fatte, giorni di diario, libri finiti, e il tempo e le '
      'parole che gli lasci contare';
  @override
  String get featureOffStatistics =>
      'Disattivato: niente pagina e niente viene registrato. Ciò che è '
      'stato registrato resta';
  @override
  String get settingsWordsStatistics =>
      'attività, monitoraggio, tempo di lettura, parole, privacy';
  @override
  String get settingsNewCardsPerDay => 'Nuove carte al giorno';
  @override
  String get settingsNewCardsPerDayHint =>
      'Per mazzo. 0 non mostra carte nuove.';
  @override
  String get settingsSuspendLeeches => 'Sospendi le carte difficili';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Una carta dimenticata $lapses volte non viene più proposta.';
  @override
  String get settingsStudyStartOver => 'Ricomincia';
  @override
  String get settingsResetAllReviews => 'Azzera tutti i ripassi';
  @override
  String get resetAllReviewsTitle => 'Azzerare tutti i ripassi?';
  @override
  String get resetAllReviewsBody =>
      'Ogni carta di ogni mazzo torna nuova. Nessuna nota viene modificata.';
  @override
  String get makeFlashcardsTitle => 'Crea flashcard';
  @override
  String get makeFlashcardsDeck => 'Mazzo';
  @override
  String get makeFlashcardsDeckHint =>
      'Categorie separate da /. Vuoto: Senza categoria.';
  @override
  String get makeFlashcardsWrites => 'Scritto nel frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Crea 1 carta' : 'Crea $count carte';
  @override
  String get makeFlashcardsNone =>
      'Questa nota non ha tabelle, righe :: o evidenziazioni da cui creare '
      'carte.';
  @override
  String get commandNeedPlainNote => 'Richiede una nota aperta senza un tipo';
  @override
  String get commandNeedEditorOpen => 'Richiede una nota aperta nell’editor';
  @override
  String get studyNothingToday => 'Niente da studiare oggi';
  @override
  String get featureNameKanban => 'Bacheche Kanban';
  @override
  String get newKanbanHere => 'Nuova bacheca Kanban qui';
  @override
  String get newKanbanTitle => 'Nuova bacheca Kanban';
  @override
  String get newKanbanDefault => 'La mia bacheca';
  @override
  String get featureNameWhiteboards => 'Lavagne';
  @override
  String get featureAboutWhiteboards =>
      'Una superficie libera di schede e frecce';
  @override
  String get featureNameProjects => 'Progetti';
  @override
  String get featureAboutProjects =>
      'Romanzi e altri lavori, con tipi di nota propri';
  @override
  String get novelType => 'Romanzo';
  @override
  String get novelManuscript => 'Manoscritto';
  @override
  String get novelScenes => 'Scene';
  @override
  String get novelCharacters => 'Personaggi';
  @override
  String get novelWorld => 'Mondo';
  @override
  String get novelScene => 'Scena';
  @override
  String get novelCharacter => 'Personaggio';
  @override
  String get novelPlace => 'Luogo';
  @override
  String get novelEvent => 'Evento';
  @override
  String get newProjectTitle => 'Nuovo progetto';
  @override
  String get projectMakeFolder => 'Rendi questa cartella un progetto';
  @override
  String get projectFolderTaken => "Qui c'è già qualcosa con questo nome";
  @override
  String get projectTypeEmpty => 'Vuoto';
  @override
  String get projectTypeEmptyAbout => "Una nota di progetto e nient'altro";
  @override
  String get projectTypeNovelAbout =>
      'Scene, personaggi, luoghi, eventi e un manoscritto';
  @override
  String get courseType => 'Corso';
  @override
  String get projectTypeCourseAbout =>
      'Lezioni, consegne, argomenti e materiali';
  @override
  String get researchType => 'Ricerca';
  @override
  String get projectTypeResearchAbout => 'Domande, fonti, esperimenti e bozze';
  @override
  String get thesisType => 'Tesi';
  @override
  String get projectTypeThesisAbout =>
      'Domande, fonti, esperimenti e un manoscritto';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Decisioni, versioni, lavori e problemi';
  @override
  String get softwareBody => 'Che cosa fa il programma, e per chi.';
  @override
  String get softwareDecision => 'Decisione';
  @override
  String get softwareDecisions => 'Decisioni';
  @override
  String get softwareVersions => 'Versioni';
  @override
  String get softwareWork => 'Lavoro';
  @override
  String get softwareWorks => 'Lavori';
  @override
  String get softwareProblem => 'Problema';
  @override
  String get softwareProblems => 'Problemi';
  @override
  String get softwareTaken => 'Presa il';
  @override
  String get softwareWhy => 'Perché';
  @override
  String get softwareProposed => 'Proposta';
  @override
  String get softwareInForce => 'In vigore';
  @override
  String get softwareSuperseded => 'Superata';
  @override
  String get softwareReplaces => 'Sostituisce';
  @override
  String get softwareReleaseDay => 'Data di uscita';
  @override
  String get softwarePlanned => 'In programma';
  @override
  String get softwareReleased => 'Uscita';
  @override
  String get softwareSeverity => 'Gravità';
  @override
  String get softwareSevere => 'Grave';
  @override
  String get softwareMedium => 'Medio';
  @override
  String get softwareMinor => 'Lieve';
  @override
  String get softwareOpen => 'Aperto';
  @override
  String get softwareSolved => 'Risolto';
  @override
  String get softwareRejected => 'Alternative scartate';
  @override
  String get softwareNews => 'Novità';
  @override
  String get softwareRepeat => 'Come si ripete';
  @override
  String get softwareCause => 'Causa';
  @override
  String get softwareOpenProblems => 'Problemi aperti';
  @override
  String get softwareDecided => 'Decisioni in vigore';
  @override
  String get softwareUnexplained => 'Decisioni senza un perché';
  @override
  String get researchBody => 'Che cosa vuoi capire, e perché.';
  @override
  String get researchQuestions => 'Domande';
  @override
  String get researchSource => 'Fonte';
  @override
  String get researchSources => 'Fonti';
  @override
  String get researchExperiment => 'Esperimento';
  @override
  String get researchExperiments => 'Esperimenti';
  @override
  String get researchDraft => 'Bozza';
  @override
  String get researchDrafts => 'Bozze';
  @override
  String get researchOpen => 'Aperta';
  @override
  String get researchPartly => 'In parte';
  @override
  String get researchSettled => 'Risolta';
  @override
  String get researchAnswer => 'Risposta finora';
  @override
  String get researchAgainst => 'Contraddice';
  @override
  String get researchToRead => 'Da leggere';
  @override
  String get researchRead => 'Letta';
  @override
  String get researchStart => 'Inizio';
  @override
  String get researchEnd => 'Fine';
  @override
  String get researchToPrepare => 'Da preparare';
  @override
  String get researchConcluded => 'Concluso';
  @override
  String get researchResult => 'Risultato';
  @override
  String get researchCited => 'Fonti citate';
  @override
  String get researchToWrite => 'Da scrivere';
  @override
  String get researchWriting => 'In scrittura';
  @override
  String get researchRevising => 'In revisione';
  @override
  String get researchFinished => 'Finita';
  @override
  String get researchMethod => 'Metodo';
  @override
  String get researchObservations => 'Osservazioni';
  @override
  String get researchUnderWay => 'Esperimenti in corso';
  @override
  String get researchOpposing => 'Fonti contrarie';
  @override
  String get researchUnasked => 'Esperimenti senza domanda';
  @override
  String get courseBody => 'Di cosa parla il corso.';
  @override
  String get courseProgress => 'Avanzamento';
  @override
  String get courseNext => 'Prossime consegne';
  @override
  String get courseReview => 'Da ripassare';
  @override
  String get courseLesson => 'Lezione';
  @override
  String get courseLessons => 'Lezioni';
  @override
  String get courseAssignment => 'Consegna';
  @override
  String get courseAssignments => 'Consegne';
  @override
  String get courseTopic => 'Argomento';
  @override
  String get courseTopics => 'Argomenti';
  @override
  String get courseMaterial => 'Materiale';
  @override
  String get courseMaterials => 'Materiali';
  @override
  String get courseDue => 'Scadenza';
  @override
  String get courseToAttend => 'Da seguire';
  @override
  String get courseAttended => 'Seguita';
  @override
  String get courseReviewed => 'Ripassata';
  @override
  String get courseDoing => 'In corso';
  @override
  String get courseHandedIn => 'Consegnata';
  @override
  String get courseGrade => 'Voto';
  @override
  String get courseUnderstood => 'Capito';
  @override
  String get courseNo => 'No';
  @override
  String get coursePartly => 'A metà';
  @override
  String get courseYes => 'Sì';
  @override
  String get courseNeeds => 'Serve prima';
  @override
  String get projectTypeOwnAbout => 'Dai tuoi modelli';
  @override
  String get projectWillCreate => 'Verranno creati';
  @override
  String projectWordsOf(int words, int goal) => '$words di $goal parole';
  @override
  String get projectsEmpty => 'Ancora nessun progetto';
  @override
  String get projectsEmptyHint =>
      'Un progetto tiene insieme le note di un lavoro: un romanzo con le sue '
      'scene, i personaggi e i luoghi';
  @override
  String get projectsFolderTitle => 'Cartella dei progetti';
  @override
  String get projectsFolderSubtitle => 'I nuovi progetti';
  @override
  String sheetNoTemplate(String kind) =>
      'Il tipo del progetto non ha un modello per “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'I campi di questo genere di nota non si leggono dal suo modello';
  @override
  String get sheetOpenTemplate => 'Apri il modello';
  @override
  String get manuscriptColumns => 'Colonne';
  @override
  String get manuscriptList => 'Elenco';
  @override
  String get manuscriptOrder => 'Ordina per';
  @override
  String get manuscriptGroup => 'Raggruppa per';
  @override
  String get manuscriptNoGroup => 'Nessun gruppo';
  @override
  String get manuscriptChapter => 'Capitolo';
  @override
  String get manuscriptWords => 'Parole';
  @override
  String get manuscriptAddChapter => 'Aggiungi un capitolo';
  @override
  String get manuscriptChapterHint => 'Titolo del capitolo';
  @override
  String get manuscriptDeleteChapter => 'Elimina capitolo';
  @override
  String get manuscriptTakeOut => 'Togli dal libro';
  @override
  String get manuscriptNotPlaced => 'Non collocate';
  @override
  String get manuscriptNotPlacedAbout =>
      'Note del progetto che nessun capitolo nomina';
  @override
  String get showManuscriptTooltip => 'Mostra il manoscritto';
  @override
  String get whiteboardFromProject => 'Dal progetto';
  @override
  String get whiteboardOnlyAbsent => 'Solo ciò che non è qui';
  @override
  String get whiteboardTurnInto => 'Trasforma in';
  @override
  String get whiteboardPlainNote => 'Nota semplice';
  @override
  String get whiteboardLayOutScenes => 'Disponi per capitolo';
  @override
  String get overviewLast => 'Riprendi da qui';
  @override
  String get overviewChecks => 'Da sistemare';
  @override
  String get overviewCustomise => 'Personalizza';
  @override
  String get overviewAddPanel => 'Aggiungi un riquadro';
  @override
  String get overviewFromNotes => 'Dalle note del progetto';
  @override
  String get overviewFromScratch => 'Da zero';
  @override
  String get overviewOwnView => 'Una vista tua';
  @override
  String get overviewOwnText => 'Un testo';
  @override
  String get overviewPresent => "C'è già";
  @override
  String get overviewStandard => 'Torna a quella standard';
  @override
  String get overviewHalf => 'Metà larghezza';
  @override
  String get overviewFull => 'Tutta la larghezza';
  @override
  String get viewEdit => 'Modifica vista';
  @override
  String get viewInsert => 'Vista delle note';
  @override
  String get viewHow => 'Come mostrarle';
  @override
  String get viewParts => 'Parti pronte';
  @override
  String get viewCounts => 'Conteggi';
  @override
  String get viewHintTable =>
      'Una riga per ogni nota, una colonna per ogni proprietà';
  @override
  String get viewHintCards =>
      "Una scheda per ogni nota, con la sua immagine se ce l'ha";
  @override
  String get viewHintColumns =>
      "Una bacheca: spostare una scheda in un'altra colonna cambia la sua nota";
  @override
  String get viewHintCounts => 'Quante note hanno ogni valore';
  @override
  String get viewHintProgress => "Le parole scritte, rispetto all'obiettivo";
  @override
  String get viewHintProjects => 'I progetti che ne fanno parte';
  @override
  String get viewHintChapters => 'I capitoli, con le loro parole';
  @override
  String get viewHintTimeline =>
      "Quello che succede, nell'ordine in cui succede";
  @override
  String get viewHintChecks => 'Quello che resta da sistemare';
  @override
  String get viewWhich => 'Quali note';
  @override
  String get viewWhichHint => 'Un tipo o più; con nessuno, note di ogni tipo';
  @override
  String get viewAddCondition => 'Aggiungi una condizione';
  @override
  String get viewIs => 'è';
  @override
  String get viewIsNot => 'non è';
  @override
  String get viewHas => "c'è";
  @override
  String get viewLacks => 'manca';
  @override
  String get viewRest => 'Altre parole da cercare';
  @override
  String get viewRestHint =>
      'Come nella casella di ricerca: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Dove cercare';
  @override
  String get viewHere => 'Questo progetto';
  @override
  String get viewEverywhere => 'Tutta la libreria';
  @override
  String get viewSees => 'Che cosa mostrare di ogni nota';
  @override
  String get viewSeesHint => "In quest'ordine; trascinane una per spostarla";
  @override
  String get viewOrder => 'Raggruppa e ordina';
  @override
  String get viewNoGroup => 'Nessun gruppo';
  @override
  String get viewNoSort => 'Come le trova la ricerca';
  @override
  String get viewMost => 'Al massimo';
  @override
  String get viewGroupHint =>
      'Un titolo, una colonna o un conteggio per ogni valore';
  @override
  String get viewShowText => 'Mostra il testo nella nota';
  @override
  String get viewFix => "Correggi con l'editor";
  @override
  String get formatPanelNoView =>
      'Fuori da una libreria non ci sono note da mostrare';
  @override
  String get viewNoProject => 'Questa nota non è in un progetto.';
  @override
  String get projectTypesTitle => 'Tipi di progetto';
  @override
  String get projectTypesAbout =>
      'Le note già scritte non vengono riscritte: una proprietà tolta qui '
      'resta in esse.';
  @override
  String get projectOverview => 'Panoramica';
  @override
  String get typeOverviewAbout =>
      'Ogni progetto nuovo di questo tipo comincia con questi riquadri. Quelli '
      'che hai già restano come sono.';
  @override
  String get typeOverviewNotesOf => 'Con le note di';
  @override
  String get kindNewAbout =>
      'Un tipo di nota ha le sue proprietà, come una scena ha lo stato. Le '
      'aggiungi dopo.';
  @override
  String get kindOne => 'Una si chiama';
  @override
  String get kindOneHint => 'Il nome del pulsante con cui ne crei una.';
  @override
  String get kindMany => 'Tante si chiamano';
  @override
  String get kindManyHint => 'Il nome della loro cartella e del loro riquadro.';
  @override
  String get kindInOverview => 'Mostrale nella Panoramica';
  @override
  String get kindInOverviewHint =>
      'Un riquadro nei progetti nuovi di questo tipo.';
  @override
  String get kindInProjects => 'Anche nei progetti che hai già';
  @override
  String get kindInProjectsHint =>
      'Il riquadro va in fondo alla loro Panoramica.';
  @override
  String get fieldNameHint => 'Quello che leggi nella scheda della nota.';
  @override
  String get fieldTextHint => 'Qualche parola, come la scrivi.';
  @override
  String get fieldNumberHint => 'Un numero, per confrontare e ordinare.';
  @override
  String get fieldDateHint => 'Un giorno del calendario.';
  @override
  String get fieldStoryDateHint =>
      'Un giorno della storia, nel suo calendario.';
  @override
  String get fieldBooleanHint => 'Sì o no, con una casella da spuntare.';
  @override
  String get fieldPictureHint =>
      "Un'immagine della libreria, mostrata nella scheda.";
  @override
  String get fieldFileHint =>
      'Un file della libreria, che si apre dalla scheda.';
  @override
  String get fieldChoiceHint =>
      'Per uno stato, un ruolo, una priorità: valori sempre uguali, da contare '
      'e mettere in colonna.';
  @override
  String get fieldLinkHint => "Un'altra nota, a portata di tocco.";
  @override
  String get fieldLinksHint => 'Più note, ognuna a portata di tocco.';
  @override
  String get fieldChoicesHint =>
      "Le colonne e i conteggi seguono quest'ordine.";
  @override
  String get fieldChoiceAdd => 'Aggiungi un valore';
  @override
  String get fieldListHint => "Accanto al titolo, nell'elenco delle note.";
  @override
  String get fieldTimelineHint =>
      'Sulla scheda del suo giorno: serve una data.';
  @override
  String get fieldWhiteboardHint =>
      'Sotto il titolo, quando la nota è su una lavagna.';
  @override
  String get fieldSheetHint => 'Nella scheda della nota si vede sempre.';
  @override
  String get fieldExample => 'Così nella nota';
  @override
  String get fieldWritten => 'Come è scritta nella nota';
  @override
  String get typeIntro => "Che cos'è un tipo di progetto?";
  @override
  String get typeIntroOverview =>
      'I riquadri con cui si apre un progetto nuovo.';
  @override
  String get typeIntroKinds => 'Tipi di nota';
  @override
  String get typeIntroKindsHint =>
      'Scene, personaggi, luoghi: quelli che ti servono.';
  @override
  String get typeIntroFieldsHint =>
      'Che cosa si annota di ognuno, e dove si vede.';
  @override
  String get guideOpen => 'Apri la guida';
  @override
  String get projectKindAdd => 'Aggiungi un tipo di nota';
  @override
  String get projectTypeNews => "Novità nel tipo dell'app";
  @override
  String get projectTypeNewsAbout =>
      'Questo tipo è una copia. Ciò che è spuntato viene aggiunto, e '
      "nient'altro cambia.";
  @override
  String get fieldStoryDate => 'data della storia';
  @override
  String get fieldPicture => 'immagine';
  @override
  String get fieldFile => 'file';
  @override
  String get fileFromDevice => 'Da questo dispositivo…';
  @override
  String get fieldChoice => 'scelta';
  @override
  String get fieldLink => 'link a una nota';
  @override
  String get fieldLinks => 'link a note';
  @override
  String get fieldChoices => 'Valori, uno per riga';
  @override
  String get fieldLinkAny => 'Qualsiasi nota';
  @override
  String get fieldShownIn => 'Mostrata anche in';
  @override
  String get fieldRenameNotes => 'Rinominarla anche nelle note?';
  @override
  String get projectPartOf => 'Parte di';
  @override
  String get overviewMisplaced =>
      "Parte di sé stesso, o di un progetto che non c'è";
  @override
  String get overviewLoose => 'Note in nessun capitolo';
  @override
  String get overviewAlone => 'Personaggi in nessuna scena';
  @override
  String get manuscriptSceneTitles => 'Titoli delle note';
  @override
  String get manuscriptGone => 'Note che non ci sono più';
  @override
  String get storyRealCalendar => 'Calendario reale';
  @override
  String get storyNewCalendar => 'Nuovo calendario';
  @override
  String get storyMainCalendar => 'Calendario principale';
  @override
  String get storyMakeMain => 'Rendilo il calendario principale';
  @override
  String get storyOtherCalendar =>
      'Un modo di leggere una data e di scriverla: le note tengono quella del '
      'calendario principale.';
  @override
  String get storyMonths => 'Mesi';
  @override
  String get storyAddMonth => 'Aggiungi un mese';
  @override
  String get storyMonthBroken => 'Manca il numero di giorni';
  @override
  String get storyDays => 'Giorni';
  @override
  String get storyLeapDays => 'Giorni bisestili';
  @override
  String get storyLeapEvery => 'Ogni quanti anni';
  @override
  String get storyWeek => 'Giorni della settimana';
  @override
  String get storyEra => 'Dopo l’anno';
  @override
  String get storyEraBefore => 'Prima dell’anno uno';
  @override
  String get storyFirstDay => 'Il suo primo giorno cade il';
  @override
  String get storySharedDay => 'Indica un giorno in comune';
  @override
  String get storySameDays => 'Gli stessi giorni, in entrambi';
  @override
  String get storyTime => 'Ora';
  @override
  String get storyOutside => 'Date che il calendario non ha';
  @override
  String get storyDatesMoved => 'Queste date indicherebbero un altro giorno';
  @override
  String get storyDatesLeave => 'Lascia le date';
  @override
  String get storyDatesMove => 'Sposta le date';
  @override
  String get timelineTitle => 'Linea del tempo';
  @override
  String get timelineChronology => 'Cronologia';
  @override
  String get timelinePlot => 'Intreccio';
  @override
  String get timelineCompact => 'Compatta';
  @override
  String get timelineToScale => 'In scala';
  @override
  String get timelineOutOfOrder => 'Raccontata fuori ordine';
  @override
  String get timelineNoDate => 'Senza data';
  @override
  String get timelineAbout =>
      'Dai una data a una nota e la trovi qui, nell’ordine in cui le cose '
      'accadono.';
  @override
  String get timelineChanged => 'Non fatto: la nota è cambiata. Riprova.';
  @override
  String get timelineBoth => 'Cronologia e intreccio';
  @override
  String get timelinePresent => 'Presente';
  @override
  String get timelineTwice => 'In due scene insieme';
  @override
  String get timelineSetTime => 'Imposta un’ora';
  @override
  String get timelineRows => 'Righe…';
  @override
  String get timelineAllRows => 'Tutte';
  @override
  String get novelUntil => 'Fino a';
  @override
  String get novelWhen => 'Quando';
  @override
  String get novelPov => 'Punto di vista';
  @override
  String get novelStatus => 'Stato';
  @override
  String get novelPortrait => 'Ritratto';
  @override
  String get novelRole => 'Ruolo';
  @override
  String get novelAge => 'Età';
  @override
  String get novelBorn => 'Nascita';
  @override
  String get novelHome => 'Vive a';
  @override
  String get novelWants => 'Vuole';
  @override
  String get novelFears => 'Teme';
  @override
  String get novelTies => 'Legami';
  @override
  String get novelPicture => 'Immagine';
  @override
  String get novelIdea => 'Idea';
  @override
  String get novelDraft => 'Bozza';
  @override
  String get novelRevision => 'Revisione';
  @override
  String get novelDone => 'Finita';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Alleato';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Come parla';
  @override
  String get novelChanges => 'Cosa cambia';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” vuole sotto di sé le sue impostazioni, per esempio label: Nome';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tipo di campo sconosciuto “$name”; i tipi sono: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'impostazione sconosciuta “$name”; un campo ha: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: vuole un elenco, per esempio [a, b]';
  @override
  String get newWhiteboardHere => 'Nuova lavagna qui';
  @override
  String get newWhiteboardTitle => 'Nuova lavagna';
  @override
  String get newWhiteboardDefault => 'La mia lavagna';
  @override
  String get whiteboardChangedSize => 'Ridimensionata';
  @override
  String get whiteboardChangedText => 'Testo cambiato';
  @override
  String get whiteboardChangedColor => 'Colore cambiato';
  @override
  String get whiteboardChangedName => 'Rinominata';
  @override
  String get whiteboardChangedFile => 'Un altro file';
  @override
  String get whiteboardChangedPart => 'Un’altra parte del file';
  @override
  String get whiteboardChangedAddress => 'Un altro indirizzo';
  @override
  String get whiteboardChangedBackground => 'Sfondo cambiato';
  @override
  String get whiteboardChangedKind => 'Un altro tipo di scheda';
  @override
  String get whiteboardChangedOther => 'Altri dettagli cambiati';
  @override
  String get whiteboardChangedLabel => 'Etichetta cambiata';
  @override
  String get whiteboardChangedCards => 'Tra altre schede';
  @override
  String get whiteboardChangedEnds => 'Lati o estremità cambiati';
  @override
  String get whiteboardEmpty => 'Questa lavagna è vuota.';
  @override
  String get whiteboardUnreadable =>
      'Non è stato possibile leggere questa lavagna.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: un testo è stato modificato in due posti. Sono conservati '
      'entrambi, uno accanto all’altro.';
  @override
  String get whiteboardChangedOnDisk =>
      'Un altro programma ha modificato questa lavagna. Quella versione '
      'è conservata nella cronologia.';
  @override
  String get whiteboardSaveFailed =>
      'Impossibile salvare la lavagna. Niman riproverà.';
  @override
  String get whiteboardGone =>
      'Questa lavagna non è più sul disco. Il suo contenuto resta qui.';
  @override
  String get whiteboardSaveAgain => 'Salva di nuovo';
  @override
  String get whiteboardAddText => 'Aggiungi scheda di testo';
  @override
  String get whiteboardFit => 'Adatta allo schermo';
  @override
  String get whiteboardCards => 'Schede';
  @override
  String get whiteboardArrows => 'Frecce';
  @override
  String get whiteboardTurnUndoNotice =>
      'La scheda è di nuovo testo; la nota resta nella libreria.';
  @override
  String get whiteboardIdTwice =>
      'Non modificato: un’altra scheda o freccia nel file ha lo stesso id.';
  @override
  String get whiteboardOutsideGroups => 'Fuori dai gruppi';
  @override
  String get whiteboardNoteMissing => 'Nota non trovata';
  @override
  String get whiteboardLookFor => 'Cercala';
  @override
  String whiteboardInGroup(String group) => 'In $group';
  @override
  String whiteboardArrowTo(String names) => 'Freccia verso $names';
  @override
  String whiteboardArrowFrom(String names) => 'Freccia da $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Freccia nei due sensi con $names';
  @override
  String whiteboardArrowLine(String names) => 'Linea verso $names';
  @override
  String get whiteboardConnectCard => "Collega a un'altra scheda";
  @override
  String get whiteboardMoveToGroup => 'Sposta in un altro gruppo';
  @override
  String get whiteboardAddToGroup => 'Aggiungi una scheda qui';
  @override
  String get whiteboardAddHere => 'Aggiungi al centro dello schermo';
  @override
  String get whiteboardAddLibraryNote => 'Nota o file della libreria';
  @override
  String get whiteboardAddSystemFile => 'Immagine o file';
  @override
  String get whiteboardAddFromLibrary => 'Aggiungi una nota o un file';
  @override
  String get whiteboardFindFile => 'Cerca note e file';
  @override
  String get whiteboardAlreadyHere => 'Già su questa lavagna';
  @override
  String get whiteboardEditText => 'Modifica il testo';
  @override
  String get whiteboardFileMissing => 'File non trovato';
  @override
  String get whiteboardKindText => 'Testo';
  @override
  String get whiteboardKindNote => 'Nota';
  @override
  String get whiteboardKindPicture => 'Immagine';
  @override
  String get whiteboardKindBook => 'Libro';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Fumetto';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Lavagna';
  @override
  String get whiteboardKindFile => 'File';
  @override
  String get whiteboardKindPage => 'Pagina web';
  @override
  String get whiteboardKindGroup => 'Gruppo';
  @override
  String get whiteboardKindOther => 'Scheda';
  @override
  String get whiteboardEmptyText => 'Testo vuoto';
  @override
  String get whiteboardUnnamedGroup => 'Gruppo senza nome';
  @override
  String get whiteboardOpenAddressTitle => "Aprire con un'altra app?";
  @override
  String get whiteboardOpenAddressBody =>
      "Questo indirizzo non è una pagina web. Lo aprirà un'altra app:";
  @override
  String get whiteboardConnectPrompt => 'Tocca la scheda a cui porta';
  @override
  String get whiteboardAddCard => 'Aggiungi';
  @override
  String get whiteboardGroupName => 'Nome del gruppo';
  @override
  String get whiteboardArrowLabel => 'Etichetta della freccia';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Freccia da «$from» a «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Punta all’inizio';
  @override
  String get whiteboardArrowHeadEnd => 'Punta alla fine';
  @override
  String get whiteboardConnect => 'Collega';
  @override
  String whiteboardConnectFrom(String name) => 'Da «$name»';
  @override
  String get whiteboardBringToFront => 'Porta in primo piano';
  @override
  String get whiteboardSendToBack => 'Porta in secondo piano';
  @override
  String get whiteboardTurnIntoNote => 'Trasforma in nota';
  @override
  String get whiteboardCopyCards => 'Copia le schede';
  @override
  String get whiteboardPaste => 'Incolla';
  @override
  String get whiteboardColorCyan => 'Ciano';
  @override
  String get whiteboardChooseText => 'Scegli il testo';
  @override
  String whiteboardTextsTwice(int count) =>
      'Testi conservati due volte: $count';
  @override
  String whiteboardChosen(int count) => 'Selezionate: $count';
  @override
  String get whiteboardFirstText => 'Primo testo';
  @override
  String get whiteboardSecondText => 'Secondo testo';
  @override
  String get whiteboardMergedAlready => 'Già uniti';
  @override
  String get whiteboardFromElsewhere => 'Da altrove';
  @override
  String get whiteboardExportPdf => 'Esporta come PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom al 100%';
  @override
  String get whiteboardNameNewNote => 'Nome della nota';
  @override
  String get whiteboardWebAddress => 'Indirizzo della pagina';
  @override
  String get whiteboardSelectionLabel => 'Elementi selezionati';
  @override
  String get kanbanColumnTodo => 'Da fare';
  @override
  String get kanbanColumnDoing => 'In corso';
  @override
  String get kanbanColumnDone => 'Fatto';
  @override
  String get showKanbanTooltip => 'Mostra la bacheca';
  @override
  String get kanbanAddCard => 'Aggiungi una scheda';
  @override
  String get kanbanAddColumn => 'Aggiungi una colonna';
  @override
  String get kanbanCardHint => 'Titolo della scheda';
  @override
  String get kanbanColumnHint => 'Nome della colonna';
  @override
  String get kanbanCardActions => 'Azioni della scheda';
  @override
  String get kanbanColumnActions => 'Azioni della colonna';
  @override
  String get kanbanDeleteColumn => 'Elimina colonna';
  @override
  String get kanbanMoveLeft => 'Sposta a sinistra';
  @override
  String get kanbanMoveRight => 'Sposta a destra';
  @override
  String get kanbanMoveUp => 'Sposta su';
  @override
  String get kanbanMoveDown => 'Sposta giù';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Scheda $position di $total, colonna $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Spostata in $column, posizione $position di $total';
  @override
  String get kanbanMoveTo => 'Sposta in…';
  @override
  String get kanbanLongPressHint => 'Tieni premuta una scheda per spostarla';
  @override
  String get kanbanEmptyColumn => 'Nessuna scheda in questa colonna';
  @override
  String get kanbanEditCard => 'Modifica scheda';
  @override
  String get kanbanSetLimit => 'Imposta limite di schede…';
  @override
  String get kanbanClearLimit => 'Rimuovi il limite';
  @override
  String get kanbanLimitHint => 'Massimo di schede nella colonna';
  @override
  String get kanbanCollapseColumn => 'Comprimi colonna';
  @override
  String get kanbanExpandColumn => 'Espandi colonna';
  @override
  String get kanbanUnsorted => 'Senza colonna';
  @override
  String get kanbanQueryNoColumns =>
      'Aggiungi un elenco columns: al frontmatter per dare le colonne alla '
      'bacheca.';
  @override
  String kanbanQueryEmpty(String tag) => 'Nessuna nota ha ancora il tag #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Apri $path';
  @override
  String get tasksForNoteTitle => 'Attività di questa nota';
  @override
  String get tasksForNoteEmpty => 'Nessuna attività rimanda a questa nota';
  @override
  String get tasksForNoteNew => 'Nuova attività';
  @override
  String get tasksForNoteNewHere => 'Nuova attività per questa nota';
  @override
  String get moveToTasks => 'Sposta nelle attività';
  @override
  String get moveToTasksConfirm => 'Sposta';
  @override
  String get movedToTasksOne => 'Spostato nelle attività';
  @override
  String movedToTasks(int n) => 'Spostate $n nelle attività';
  @override
  String get moveToTasksHasSubItems =>
      'Ha sotto-elementi — sposta prima quelli';
  @override
  String get moveToTasksNeedsItem => 'Metti il cursore su una voce con casella';
  @override
  String get moveToTasksSubtitle =>
      'Trasforma le voci con casella in attività e le toglie dalla nota';
  @override
  String get todoBlockTitle => 'Attività';
  @override
  String get todoBlockLinkedHere => 'collegate qui';
  @override
  String todoBlockLinkedTo(String note) => 'collegate a $note';
  @override
  String todoBlockProject(String name) => 'progetto $name';
  @override
  String todoBlockContext(String name) => 'contesto $name';
  @override
  String todoBlockTag(String name) => 'tag $name';
  @override
  String viewNot(String what) => 'non $what';
  @override
  String viewWith(String what) => 'con $what';
  @override
  String viewWithout(String what) => 'senza $what';
  @override
  String get todoBlockDueOverdue => 'scadute';
  @override
  String get todoBlockDueToday => 'scadenza oggi';
  @override
  String todoBlockDueWithin(int days) => 'scadenza entro $days giorni';
  @override
  String todoBlockDueOn(String date) => 'scadenza $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'scadenza dal $from al $to';
  @override
  String todoBlockPriority(String range) => 'priorità $range';
  @override
  String get todoBlockDoneOnly => 'fatte';
  @override
  String get todoBlockOpenAndDone => 'aperte e fatte';
  @override
  String get todoBlockSortPriority => 'per priorità';
  @override
  String get todoBlockSortFile => 'nell’ordine del file';
  @override
  String todoBlockUnknownKey(String key) => 'Chiave sconosciuta $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Chiave sconosciuta $key — intendevi $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Impossibile leggere “$value” per $key. Atteso: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key richiede un valore';
  @override
  String get todoBlockNoColon => 'Atteso “chiave: valore”';
  @override
  String todoBlockRepeatedKey(String key) => '$key è indicata due volte';
  @override
  String todoBlockLine(int n) => 'Riga $n del blocco';
  @override
  String todoBlockNoNote(String name) => 'Nessuna nota corrisponde a $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Più note corrispondono a $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'ogni giorno' : 'ogni $n giorni';
  @override
  String recurWeeks(int n) => n == 1 ? 'ogni settimana' : 'ogni $n settimane';
  @override
  String recurMonths(int n) => n == 1 ? 'ogni mese' : 'ogni $n mesi';
  @override
  String recurYears(int n) => n == 1 ? 'ogni anno' : 'ogni $n anni';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'ogni giorno feriale' : 'ogni $n giorni feriali';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{7}.contains(weekday)
        ? const ['1ª', '2ª', '3ª', '4ª', 'ultima']
        : const ['1º', '2º', '3º', '4º', 'ultimo'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, dalla scadenza';
  @override
  String get todoRepeat => 'Ripeti';
  @override
  String get todoRepeatNever => 'Mai';
  @override
  String get todoRepeatCustom => 'Personalizzata…';
  @override
  String get recurEvery => 'Ogni';
  @override
  String get recurUnitDays => 'Giorni';
  @override
  String get recurUnitWeeks => 'Settimane';
  @override
  String get recurUnitMonths => 'Mesi';
  @override
  String get recurUnitYears => 'Anni';
  @override
  String get recurFromDueDate => 'Dalla scadenza';
  @override
  String get recurFromCompletion => 'Dal completamento';

  @override
  String get settingsSectionDictionaries => 'Dizionari';

  @override
  String get dictionariesIntro =>
      'I significati si cercano in dizionari tenuti su questo dispositivo, '
      'uno per lingua. Una ricerca non va mai in rete.';

  @override
  String get dictionariesInstalled => 'Installati';

  @override
  String get dictionariesDownload => 'Scarica un dizionario';

  @override
  String get dictionariesSearchHint => 'Cerca una lingua';

  @override
  String get dictionariesNoneInstalled => 'Nessun dizionario installato.';

  @override
  String get dictionariesUnavailable =>
      'Non ci sono ancora dizionari da scaricare.';

  @override
  String get dictionariesNoMatch => 'Nessuna lingua corrisponde alla ricerca.';

  @override
  String get dictionariesAllInstalled =>
      'Tutti i dizionari disponibili sono installati.';

  @override
  String dictionaryDefinitions(String language) => 'Definizioni: $language';

  @override
  String dictionaryServes(String languages) => 'Per $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Eliminare il dizionario $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Libera $size. Potrai scaricarlo di nuovo.';

  @override
  String get dictionaryUnpacking => 'Estrazione in corso…';

  @override
  String dictionaryIndexing(int percent) => "Creazione dell'indice… $percent%";

  @override
  String dictionaryUnusable(String reason) => 'Non utilizzabile: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Impossibile eliminare il dizionario $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Lingua di un PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'Un PDF non dice in che lingua è: si usa la prima lingua del controllo '
      'ortografico della libreria, finché non la cambi nel riquadro del '
      'significato. La scelta resta per quel file.';

  @override
  String get dictionaryNotice =>
      "I dizionari stanno nella cartella dei dati dell'app, non nella "
      "libreria: non si sincronizzano e non sono note. L'indice di un "
      'dizionario si ricostruisce da solo se viene cancellato.';

  @override
  String get dictionaryLicense =>
      'Testi da Wiktionary, CC BY-SA 4.0 e GFDL, estratti con wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      "Impossibile creare l'indice: $reason";

  // Look up (#1383).
  @override
  String get lookUpAction => 'Significato';

  @override
  String get lookUpSelectWord =>
      'Seleziona una parola per vederne il significato';

  @override
  String get lookUpCopy => 'Copia la definizione';

  @override
  String get lookUpAnnotate => 'Annota con la definizione';

  @override
  String get lookUpLanguageTitle => 'Cerca in';

  @override
  String get lookUpBack => 'Torna alla ricerca precedente';

  @override
  String lookUpFromForm(String form) => 'Da «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Da «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags di «$lemma»';

  @override
  String lookUpFormOfPlain(String lemma) => 'Forma di «$lemma»';

  @override
  String get lookUpForms => 'Forme';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Si scrive anche «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Definizione in inglese';

  @override
  String get lookUpDidYouMean => 'Cercavi';

  @override
  String get lookUpNearby => 'Voci vicine';

  @override
  String lookUpNoDefinition(String language) =>
      '$language · nessuna definizione';

  @override
  String lookUpNotFound(String language) =>
      'Dizionario $language: nessuna voce per questo termine, né una forma da '
      'cui derivarlo.';

  @override
  String lookUpNoPack(String language) =>
      "Su questo dispositivo non c'è il dizionario $language.";

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Scarica $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'oppure cambia lingua';

  @override
  String lookUpNoPackOffered(String language) =>
      'Il dizionario $language non è ancora disponibile per il download.';

  @override
  String lookUpUnavailable(String language) =>
      'Il dizionario $language non può essere usato.';

  @override
  String get lookUpOpenSettings => 'Apri i dizionari nelle Impostazioni';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'sostantivo',
    'name': 'nome proprio',
    'verb': 'verbo',
    'adj': 'aggettivo',
    'adv': 'avverbio',
    'pron': 'pronome',
    'det': 'determinante',
    'prep': 'preposizione',
    'postp': 'postposizione',
    'conj': 'congiunzione',
    'intj': 'interiezione',
    'num': 'numerale',
    'article': 'articolo',
    'particle': 'particella',
    'prefix': 'prefisso',
    'suffix': 'suffisso',
    'phrase': 'locuzione',
    'proverb': 'proverbio',
    'abbrev': 'abbreviazione',
    'contraction': 'contrazione',
    'masculine': 'maschile',
    'feminine': 'femminile',
    'neuter': 'neutro',
    'common': 'genere comune',
    'singular': 'singolare',
    'plural': 'plurale',
    'dual': 'duale',
    'first-person': 'prima persona',
    'second-person': 'seconda persona',
    'third-person': 'terza persona',
    'present': 'presente',
    'past': 'passato',
    'future': 'futuro',
    'imperfect': 'imperfetto',
    'preterite': 'passato remoto',
    'participle': 'participio',
    'infinitive': 'infinito',
    'gerund': 'gerundio',
    'indicative': 'indicativo',
    'subjunctive': 'congiuntivo',
    'conditional': 'condizionale',
    'imperative': 'imperativo',
    'comparative': 'comparativo',
    'superlative': 'superlativo',
    'diminutive': 'diminutivo',
    'nominative': 'nominativo',
    'accusative': 'accusativo',
    'genitive': 'genitivo',
    'dative': 'dativo',
    'definite': 'determinativo',
    'indefinite': 'indeterminativo',
    'active': 'attivo',
    'passive': 'passivo',
    'alternative': 'forma alternativa',
  };

  @override
  String get shortcutReaderSection => 'Lettura di libri e PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nuovo diagramma di flusso';
  @override
  String get diagramBuilderTitleSequence => 'Nuovo diagramma di sequenza';
  @override
  String get diagramBuilderTitlePie => 'Nuovo grafico a torta';
  @override
  String get diagramBuilderTitleMindMap => 'Nuova mappa mentale';
  @override
  String get diagramBuilderEditTitleMindMap => 'Modifica mappa mentale';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mappa mentale. Argomenti: $topics.';
  @override
  String get diagramBuilderAddTopicUnder =>
      'Aggiungi un argomento sotto questo';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Aggiungi un argomento accanto a questo';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Eliminare questo argomento?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Verranno eliminati anche gli argomenti sotto di esso: $count.';
  @override
  String get diagramBuilderShapePlain => 'Senza contorno';
  @override
  String get diagramBuilderShapeCloud => 'Nuvola';
  @override
  String get diagramBuilderShapeBang => 'Esplosione';
  @override
  String get diagramBuilderTitleGantt => 'Nuovo diagramma di Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Modifica diagramma di Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Diagramma di Gantt. Attività: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Aggiungi un’attività per vedere il diagramma.';
  @override
  String get diagramBuilderAddTask => 'Attività';
  @override
  String get diagramBuilderAddTaskAfter => 'Aggiungi un’attività dopo questa';
  @override
  String get diagramBuilderTaskStarts => 'Inizia';
  @override
  String get diagramBuilderTaskEnds => 'Finisce';
  @override
  String get diagramBuilderTaskPrevious => 'Quando finisce la precedente';
  @override
  String get diagramBuilderTaskOnDate => 'In una data';
  @override
  String diagramBuilderTaskUntil(String name) => 'Fino all’inizio di: $name';
  @override
  String get diagramBuilderTaskLasts => 'Dura';
  @override
  String get diagramBuilderTaskHours => 'Ore';
  @override
  String get diagramBuilderTaskMinutes => 'Minuti';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Scrivila come $format';
  @override
  String get diagramBuilderTaskProgress => 'Avanzamento';
  @override
  String get diagramBuilderTaskPlanned => 'Prevista';
  @override
  String get diagramBuilderTaskActive => 'In corso';
  @override
  String get diagramBuilderTaskDone => 'Fatta';
  @override
  String get diagramBuilderTaskCritical => 'Critica';
  @override
  String get diagramBuilderTaskMilestone => 'Traguardo';
  @override
  String get diagramBuilderDaysOff => 'Giorni liberi';
  @override
  String get diagramBuilderDayOff => 'Data';
  @override
  String get diagramBuilderAxisFormat => 'Date sull’asse';
  @override
  String get diagramBuilderTitleTimeline => 'Nuova cronologia';
  @override
  String get diagramBuilderEditTitleTimeline => 'Modifica cronologia';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Cronologia. Periodi: $periods. Eventi: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Aggiungi un periodo per vedere la cronologia.';
  @override
  String get diagramBuilderAddPeriod => 'Periodo';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Eliminare questo periodo?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Verranno eliminati anche i suoi eventi: $count.';
  @override
  String get diagramBuilderTitleState => 'Nuovo diagramma di stato';
  @override
  String get diagramBuilderEditTitleState => 'Modifica diagramma di stato';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagramma di stato. Stati: $states. Frecce: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Aggiungi uno stato per vedere il diagramma.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stati $count';
  @override
  String get diagramBuilderAddState => 'Stato';
  @override
  String get diagramBuilderAddStateAfter => 'Aggiungi uno stato dopo questo';
  @override
  String get diagramBuilderAddStateBeside =>
      'Aggiungi uno stato accanto a questo';
  @override
  String get diagramBuilderShapeStart => 'Inizio';
  @override
  String get diagramBuilderShapeEnd => 'Fine';
  @override
  String get diagramBuilderShapeFork => 'Divisione o unione';
  @override
  String get diagramBuilderNoStates =>
      'Ancora nessuno stato. Aggiungine uno qui sotto.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Ancora nessuna freccia. Unisci due stati con Freccia.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Eliminare questo stato?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stati contenuti: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Ancora nessun gruppo. Un gruppo è uno stato che ne contiene altri.';
  @override
  String diagramBuilderNoteOn(String name) => 'Nota su: $name';
  @override
  String get diagramBuilderClose => 'Chiudi';
  @override
  String get diagramBuilderInsert => 'Inserisci';
  @override
  String get diagramBuilderDiscardTitle => 'Scartare questo diagramma?';
  @override
  String get diagramBuilderDiscardBody =>
      'Quello che hai creato qui non è ancora nella nota.';
  @override
  String get diagramBuilderDiscard => 'Scarta';
  @override
  String get diagramBuilderKeepEditing => 'Continua a modificare';
  @override
  String get diagramBuilderPreviewCaption =>
      'Disegnato da Niman, come apparirà nella nota';
  @override
  String get diagramBuilderMermaidText => 'Testo Mermaid';
  @override
  String get diagramBuilderFit => 'Adatta alla vista';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Diagramma di flusso. Passi: $steps. Frecce: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagramma di sequenza. Partecipanti: $participants. Messaggi e note: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Grafico a torta. Fette: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Aggiungi un passo per vedere il diagramma di flusso.';
  @override
  String get diagramBuilderEmptySequence =>
      'Aggiungi un partecipante per vedere il diagramma.';
  @override
  String get diagramBuilderEmptyPie =>
      'Aggiungi una fetta con un valore maggiore di zero per vedere la torta.';
  @override
  String get diagramBuilderCannotDraw => 'Per ora non si può disegnare.';
  @override
  String get diagramBuilderMore => 'Altre azioni';
  @override
  String get diagramBuilderDragHandle => 'Trascina per riordinare';
  @override
  String get diagramBuilderLabel => 'Etichetta';
  @override
  String get diagramBuilderText => 'Testo';
  @override
  String get diagramBuilderFrom => 'Da';
  @override
  String get diagramBuilderTo => 'A';
  @override
  String get diagramBuilderTitle => 'Titolo';
  @override
  String get diagramBuilderShowValues => 'Mostra i valori';
  @override
  String get diagramBuilderSlices => 'Fette';
  @override
  String diagramBuilderTotal(String total) => '$total in totale';
  @override
  String get diagramBuilderAddSlice => 'Fetta';
  @override
  String get diagramBuilderValue => 'Valore';
  @override
  String get diagramBuilderValueDown => 'Diminuisci il valore';
  @override
  String get diagramBuilderValueUp => 'Aumenta il valore';
  @override
  String get diagramBuilderValueInvalid =>
      'Inserisci un numero maggiore di zero';
  @override
  String get diagramBuilderDirection => 'Direzione';
  @override
  String get diagramBuilderDirectionDown => 'Giù';
  @override
  String get diagramBuilderDirectionRight => 'Destra';
  @override
  String get diagramBuilderDirectionUp => 'Su';
  @override
  String get diagramBuilderDirectionLeft => 'Sinistra';
  @override
  String diagramBuilderStepsTab(int count) => 'Passi $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Frecce $count';
  @override
  String get diagramBuilderAddStep => 'Passo';
  @override
  String get diagramBuilderAddChoice => 'Scelta';
  @override
  String get diagramBuilderAddArrow => 'Freccia';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Rettangolo';
  @override
  String get diagramBuilderShapeRounded => 'Rettangolo arrotondato';
  @override
  String get diagramBuilderShapePill => 'Pillola';
  @override
  String get diagramBuilderShapeChoice => 'Scelta';
  @override
  String get diagramBuilderShapeCircle => 'Cerchio';
  @override
  String get diagramBuilderNoSteps =>
      'Ancora nessun passo. Aggiungine uno qui sotto.';
  @override
  String get diagramBuilderNoArrows =>
      'Ancora nessuna freccia. Unisci due passi con Freccia.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Eliminare questo passo?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Verranno eliminate anche le frecce che lo toccano: $arrows.';
  @override
  String get diagramBuilderEdit => 'Modifica';
  @override
  String get diagramBuilderNewArrow => 'Nuova freccia';
  @override
  String get diagramBuilderEditArrow => 'Modifica freccia';
  @override
  String get diagramBuilderSwap => 'Scambia da e a';
  @override
  String get diagramBuilderLine => 'Linea';
  @override
  String get diagramBuilderLineSolid => 'Continua';
  @override
  String get diagramBuilderLineDotted => 'Punteggiata';
  @override
  String get diagramBuilderLineThick => 'Spessa';
  @override
  String get diagramBuilderLineHidden => 'Nascosta';
  @override
  String get diagramBuilderEnds => 'Estremi';
  @override
  String get diagramBuilderEndsArrow => 'Freccia';
  @override
  String get diagramBuilderEndsBoth => 'Entrambi i versi';
  @override
  String get diagramBuilderEndsNone => 'Nessuno';
  @override
  String get diagramBuilderEndsCircle => 'Cerchio';
  @override
  String get diagramBuilderEndsCross => 'Croce';
  @override
  String get diagramBuilderArrowAdd => 'Aggiungi freccia';
  @override
  String get diagramBuilderArrowSave => 'Salva';
  @override
  String get diagramBuilderAddAfter => 'Aggiungi un passo dopo questo';
  @override
  String get diagramBuilderAddBeside => 'Aggiungi un passo accanto a questo';

  @override
  String get diagramBuilderDrawingTab => 'Disegno';

  @override
  String get diagramBuilderListTab => 'Elenco';

  @override
  String get diagramBuilderDragToConnect => 'Trascina per collegare';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Aggiungi un partecipante dopo questo';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Doppio cerchio';
  @override
  String get diagramBuilderShapeSubroutine => 'Sottoprocesso';
  @override
  String get diagramBuilderShapeDatabase => 'Database';
  @override
  String get diagramBuilderShapeHexagon => 'Esagono';
  @override
  String get diagramBuilderShapeFlag => 'Bandiera';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Parallelogramma inclinato a destra';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallelogramma inclinato a sinistra';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapezio';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapezio rovesciato';
  @override
  String get diagramBuilderColour => 'Colore';
  @override
  String get diagramBuilderColourNone => 'Nessuno';
  @override
  String get diagramBuilderColourGrey => 'Grigio';
  @override
  String get diagramBuilderColourRed => 'Rosso';
  @override
  String get diagramBuilderColourOrange => 'Arancione';
  @override
  String get diagramBuilderColourYellow => 'Giallo';
  @override
  String get diagramBuilderColourGreen => 'Verde';
  @override
  String get diagramBuilderColourTeal => 'Verde acqua';
  @override
  String get diagramBuilderColourBlue => 'Blu';
  @override
  String get diagramBuilderColourPurple => 'Viola';
  @override
  String get diagramBuilderColourOther => 'Altro…';
  @override
  String get diagramBuilderColourCustom => 'Personalizzato';
  @override
  String diagramBuilderColourClass(String name) => 'Classe: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Gruppi $count';
  @override
  String get diagramBuilderGroup => 'Gruppo';
  @override
  String get diagramBuilderGroupNone => 'Nessun gruppo';
  @override
  String get diagramBuilderGroupNew => 'Nuovo gruppo';
  @override
  String diagramBuilderGroupSteps(int count) => 'Passi contenuti: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Ancora nessun gruppo. Un gruppo è una cornice con un titolo intorno ad '
      'alcuni passi.';
  @override
  String get diagramBuilderDirectionAsChart => 'Come il diagramma';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Rimuovere questo gruppo?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Il contenuto resta. Verranno eliminate anche le frecce che toccano il '
      'gruppo: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Eliminare alcune frecce?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Una freccia non può toccare un gruppo vuoto, né unire un gruppo a ciò '
      'che contiene. Frecce da eliminare: $arrows.';
  @override
  String get diagramBuilderKept => 'Lasciato com’è scritto';
  @override
  String diagramBuilderKeptAfter(String name) => 'Dopo: $name';
  @override
  String get diagramBuilderKeptAtStart => 'All’inizio';
  @override
  String get diagramBuilderBlock => 'Blocco';
  @override
  String get diagramBuilderBlockAlt => 'Alternative';
  @override
  String get diagramBuilderBlockOpt => 'Facoltativo';
  @override
  String get diagramBuilderBlockLoop => 'Ripetizione';
  @override
  String get diagramBuilderBlockPar => 'In parallelo';
  @override
  String get diagramBuilderBlockCritical => 'Critico';
  @override
  String get diagramBuilderBlockBreak => 'Interruzione';
  @override
  String get diagramBuilderBlockRect => 'Sfondo colorato';
  @override
  String get diagramBuilderBlockSection => 'Sezione';
  @override
  String get diagramBuilderBlockAddSection => 'Aggiungi una sezione';
  @override
  String diagramBuilderBlockEnd(String block) => 'Fine del blocco: $block';
  @override
  String get diagramBuilderBlockWrap => 'Metti in un blocco';
  @override
  String get diagramBuilderActivationStart => 'Diventa attivo';
  @override
  String get diagramBuilderActivationEnd => 'Non è più attivo';
  @override
  String get diagramBuilderActivity => 'Attività';
  @override
  String get diagramBuilderActivityNone => 'Nessun cambio';
  @override
  String get diagramBuilderActivityReceiver => 'Chi riceve diventa attivo';
  @override
  String get diagramBuilderActivitySender => 'Chi invia non è più attivo';
  @override
  String get diagramBuilderActivityStray =>
      'Qui non era attivo: altre app Mermaid rifiutano questo diagramma.';
  @override
  String get diagramBuilderNumbering => 'Numeri dei messaggi';
  @override
  String get diagramBuilderNumberingOn => 'Mostrati da qui';
  @override
  String get diagramBuilderNumberingOff => 'Nascosti da qui';
  @override
  String get diagramBuilderNumberingStart => 'Primo numero';
  @override
  String get diagramBuilderNumberingStep => 'Di quanto in quanto';
  @override
  String get diagramBuilderBox => 'Riquadro';
  @override
  String get diagramBuilderBoxNone => 'Nessun riquadro';
  @override
  String get diagramBuilderBoxNew => 'Nuovo riquadro';
  @override
  String get diagramBuilderParticipants => 'Chi partecipa';
  @override
  String get diagramBuilderParticipant => 'Partecipante';
  @override
  String get diagramBuilderActor => 'Attore';
  @override
  String get diagramBuilderName => 'Nome';
  @override
  String get diagramBuilderMoveLeft => 'Sposta a sinistra';
  @override
  String get diagramBuilderMoveRight => 'Sposta a destra';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Rimuovere questo partecipante?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Verranno rimossi anche i messaggi e le note che lo nominano: $count.';
  @override
  String get diagramBuilderRemove => 'Rimuovi';
  @override
  String get diagramBuilderMessages => 'Messaggi, in ordine';
  @override
  String get diagramBuilderNoMessages => 'Ancora nessun messaggio.';
  @override
  String get diagramBuilderAddMessage => 'Messaggio';
  @override
  String get diagramBuilderAddNote => 'Nota';
  @override
  String get diagramBuilderReply => 'Risposta';
  @override
  String get diagramBuilderMessageKind => 'Stile della freccia';
  @override
  String get diagramBuilderMsgRequest => 'Richiesta';
  @override
  String get diagramBuilderMsgLine => 'Linea';
  @override
  String get diagramBuilderMsgDashedLine => 'Linea tratteggiata';
  @override
  String get diagramBuilderMsgCross => 'Croce';
  @override
  String get diagramBuilderMsgDashedCross => 'Croce tratteggiata';
  @override
  String get diagramBuilderMsgAsync => 'Asincrono';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asincrono tratteggiato';
  @override
  String get diagramBuilderNotePlacement => 'Dove';
  @override
  String get diagramBuilderNoteLeft => 'A sinistra di';
  @override
  String get diagramBuilderNoteRight => 'A destra di';
  @override
  String get diagramBuilderNoteOver => 'Sopra';
  @override
  String get diagramBuilderNoteAcross => 'Fino a';
  @override
  String get diagramBuilderNoteAcrossNone => 'Solo uno';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Modifica diagramma di flusso';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Modifica diagramma di sequenza';
  @override
  String get diagramBuilderEditTitlePie => 'Modifica grafico a torta';
  @override
  String get diagramBuilderSave => 'Salva';
  @override
  String get diagramEdit => 'Modifica diagramma';
  @override
  String get diagramEditAsText => 'Modifica come testo';
  @override
  String get diagramSaveImage => 'Salva come immagine';
  @override
  String get diagramRefusedTitle =>
      'Questo diagramma non si può modificare qui';
  @override
  String diagramRefusedLine(int line, String reason) => 'Riga $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Questo diagramma ha troppe righe per essere modificato comodamente qui. '
      'Modificalo come testo.';
  @override
  String get diagramRefusedNested =>
      'Questo diagramma si trova dentro una citazione o un elenco, dove '
      "l'editor visuale non può raggiungerlo. Modificalo come testo.";
  @override
  String get diagramChangedTitle => 'Il diagramma è cambiato';
  @override
  String get diagramChangedBody =>
      'Il diagramma nella nota non è quello che hai aperto: nel frattempo è '
      'stato modificato. Salvando sovrascriveresti quella modifica.';
  @override
  String get diagramChangedAddBelow => 'Aggiungi sotto come nuovo diagramma';
  @override
  String get diagramIssueComment =>
      'Contiene un commento (una riga che inizia con %%).';
  @override
  String get diagramIssueDirective => 'Contiene una direttiva %%{ }%%.';
  @override
  String get diagramIssueFrontMatter =>
      'Contiene un blocco front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Contiene una riga di stile che non si può collegare a ciò che colora '
      '(class o linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Contiene un subgraph che non si può conservare: con un nome già usato, '
      'vuoto e con una freccia, oppure una direzione fuori da ogni subgraph.';
  @override
  String get diagramIssueBlock =>
      'Contiene un else, and, option o end che non corrisponde al suo blocco.';
  @override
  String get diagramIssueGroup =>
      'Contiene un box vuoto, o con altro oltre a partecipanti affiancati.';
  @override
  String get diagramIssueLifeline =>
      'Un partecipante viene creato o eliminato lungo il percorso (create o '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Contiene un testo di accessibilità che non verrebbe conservato.';
  @override
  String get diagramIssueEdge =>
      "Una freccia è scritta in uno stile che l'editor visuale non offre.";
  @override
  String get diagramIssueRepeatedDefinition =>
      'Qualcosa è definito due volte, in due modi diversi.';
  @override
  String get diagramIssueMessageArrow =>
      "Un messaggio usa una freccia che l'editor visuale non offre.";
  @override
  String get diagramIssueNotePlacement =>
      "Una nota è posta sui partecipanti in un modo che l'editor visuale non "
      'offre.';
  @override
  String get diagramIssueIdentifier =>
      'Un identificatore non può restare com’è.';
  @override
  String get diagramIssueValue =>
      'Una fetta ha un valore non maggiore di zero.';
  @override
  String get diagramIssueUnknownStatement =>
      "L'editor visuale non conosce questa istruzione.";
  @override
  String get diagramIssueSyntaxError =>
      'Mermaid non riesce a leggere questa riga.';
  @override
  String get diagramIssueWrongKind =>
      'Non c’è un modulo per questo tipo di diagramma.';
  @override
  String get diagramIssueNotEquivalent =>
      "L'editor visuale non è riuscito a riscrivere questo diagramma "
      'esattamente come è disegnato.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Richiede il cursore in un grafico a torta, un diagramma di flusso o un '
      'diagramma di sequenza';
  @override
  String get commandNeedReadsAloud =>
      'Serve un dispositivo che sappia leggere ad alta voce';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Pagina $page di $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Pagine $first–$last di $pages · $percent%';
  @override
  String get comicLookTitle => 'Aspetto dei fumetti';
  @override
  String get comicMoreTooltip => 'Altro sul fumetto';
  @override
  String get comicProgressHint => 'Tocca o trascina per andare a una pagina';
  @override
  String get comicAppliesTo => 'Vale per';
  @override
  String get comicScopeThis => 'Questo fumetto';
  @override
  String get comicScopeLibrary => 'Tutti i fumetti della libreria';
  @override
  String get comicScopeDevice => "Tutti i fumetti aperti dall'esterno";
  @override
  String comicScopeThisHint(String name) =>
      '$name: queste scelte valgono solo qui.';
  @override
  String get comicScopeLibraryHint =>
      'Il punto di partenza di ogni fumetto di questa libreria.';
  @override
  String get comicScopeDeviceHint =>
      "Il punto di partenza di ogni fumetto aperto dall'esterno di una "
      'libreria, su questo dispositivo.';
  @override
  String get comicModeTitle => 'Lettura';
  @override
  String get comicModePages => 'Una pagina alla volta';
  @override
  String get comicModeStream => 'Flusso continuo';
  @override
  String get comicWidthTitle => 'Larghezza delle pagine';
  @override
  String get comicWidthAutomatic => 'Automatica';
  @override
  String get comicWidthCustom => 'Su misura';
  @override
  String get comicWidthWindow => 'Tutta la finestra';
  @override
  String get comicWidthHint =>
      'Su uno schermo più stretto le pagine lo riempiono.';
  @override
  String get comicAxisTitle => 'Le pagine scorrono';
  @override
  String get comicAxisHorizontal => 'In orizzontale';
  @override
  String get comicAxisVertical => 'In verticale';
  @override
  String get comicDirectionTitle => 'Direzione';
  @override
  String get comicDirectionLtr => 'Da sinistra a destra';
  @override
  String get comicDirectionRtl => 'Da destra a sinistra';
  @override
  String get comicSpreadsTitle => 'Pagine affiancate';
  @override
  String get comicSpreadsNever => 'Mai';
  @override
  String get comicSpreadsWide => 'Su schermo largo';
  @override
  String get comicSpreadsAlways => 'Sempre';
  @override
  String get comicCoverAloneTitle => 'La copertina da sola';
  @override
  String get comicCoverAloneHint =>
      'Sposta le coppie di una pagina, se le doppie pagine non combaciano.';
  @override
  String get comicRecognisedManga =>
      'Riconosciuto come manga dal suo ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Riconosciuto come webtoon';
  @override
  String get comicRecognisedStrips => 'Le sue pagine sono strisce lunghe';
  @override
  String get comicUseLibraryLook => "Usa l'aspetto della libreria";
  @override
  String get comicUseDeviceLook =>
      "Usa l'aspetto dei fumetti aperti dall'esterno";
  @override
  String get comicLookSubtitle => 'Pagine o flusso, direzione, tema';
  @override
  String comicPageLabel(int page) => 'Pagina $page';
  @override
  String get comicCopyAreaLink => "Copia il link a quest'area";
  @override
  String get annotationPictureHint =>
      "L'immagine va nella nota, salvata nella cartella "
      'degli allegati, con il link che riporta qui.';
  @override
  String get annotationPictureFailed =>
      "Non è stato possibile creare l'immagine per questa annotazione.";

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Cataloghi';
  @override
  String get shelfYourLibrary => 'la tua libreria';
  @override
  String get featureOffCatalogs => 'Disattivato: solo i libri della libreria';
  @override
  String get shelfAddCatalog => 'Aggiungi catalogo';
  @override
  String get shelfNoCatalogs =>
      'Ancora nessun catalogo. Aggiungine uno per sfogliarne i libri.';
  @override
  String get catalogEdit => 'Modifica';
  @override
  String get catalogEditTitle => 'Modifica catalogo';
  @override
  String get catalogRemove => 'Rimuovi';
  @override
  String catalogRemoveTitle(String name) => 'Rimuovere «$name»?';
  @override
  String get catalogRemoveBody =>
      'Il catalogo esce dalla libreria su ogni dispositivo, e la sua password '
      'da questo. I libri già scaricati restano.';
  @override
  String get catalogAddressLabel => 'Indirizzo del catalogo';
  @override
  String get catalogName => 'Nome';
  @override
  String get catalogPasswordNote =>
      "La password resta su questo dispositivo, nell'archivio sicuro del "
      'sistema. Nome, indirizzo e utente del catalogo viaggiano con la '
      'libreria: gli altri dispositivi chiedono solo la password.';
  @override
  String get catalogTry => 'Prova';
  @override
  String get catalogAdd => 'Aggiungi';
  @override
  String get catalogPlainWarning =>
      "L'indirizzo è http://: la password e i libri viaggiano in chiaro. Va "
      'bene sulla rete di casa o in una VPN.';
  @override
  String catalogFound(String title) => 'Catalogo OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Catalogo OPDS «$title». Chiede utente e password.';
  @override
  String get catalogNeedsCredentials => 'Il catalogo chiede utente e password.';
  @override
  String get catalogCredentialsRefused =>
      'Il catalogo non ha accettato questo utente e questa password.';
  @override
  String get catalogNotOpds =>
      'Questo indirizzo risponde, ma non con un catalogo OPDS.';
  @override
  String get catalogNotFound => "A questo indirizzo non c'è nulla.";
  @override
  String get catalogUnreachable => 'Il catalogo non è raggiungibile.';
  @override
  String get catalogAddressEmpty => "Scrivi l'indirizzo del catalogo.";
  @override
  String get catalogAddressScheme =>
      "L'indirizzo deve iniziare con http:// o https://.";
  @override
  String get catalogAddressCredentials =>
      "Non mettere utente e password nell'indirizzo: hanno i loro campi.";
  @override
  String get catalogAddressInvalid => 'Questo non è un indirizzo web.';
  @override
  String catalogPasswordTitle(String name) => 'Password per «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'Questo dispositivo non ha ancora la password di $user. Resterà qui, '
      "nell'archivio sicuro del sistema.";
  @override
  String get catalogEnterPassword => 'Inserisci la password';
  @override
  String get catalogBack => 'Indietro';
  @override
  String get catalogSearchHint => 'Cerca nel catalogo';
  @override
  String get catalogEmpty => "Qui non c'è nulla.";
  @override
  String get catalogMoreFailed => 'La pagina successiva non si è caricata.';
  @override
  String get catalogStateDrm => 'Protetto da DRM: Niman non può aprirlo';
  @override
  String get catalogStateNoFormat => 'Nessun formato che Niman possa aprire';
  @override
  String catalogDownloading(String percent) => 'Scaricamento $percent%';
  @override
  String get catalogDownloadingUnknown => 'Scaricamento…';
  @override
  String get catalogFormats => 'Formato';
  @override
  String get catalogFormatNoOpen => 'non si apre in Niman';
  @override
  String catalogFromCatalog(String name) => 'Dal catalogo $name';
  @override
  String get catalogDownloadIntoLibrary => 'Scarica nella libreria';
  @override
  String get tabShelf => 'Libri';
  @override
  String get shelfInLibrary => 'Nella libreria';
  @override
  String shelfFromCatalog(String name) => 'da $name';
  @override
  String get shelfFromACatalog => 'da un catalogo';
  @override
  String get shelfReading => 'In lettura';
  @override
  String get shelfAll => 'Tutti';
  @override
  String get shelfFound => 'Trovati';
  @override
  String get shelfUnread => 'Non letti';
  @override
  String get shelfRead => 'Letti';
  @override
  String get shelfComics => 'Fumetti';
  @override
  String get shelfKind => 'Formato';
  @override
  String get shelfState => 'Stato di lettura';
  @override
  String get shelfRating => 'Voto';
  @override
  String get shelfRatingAny => 'Qualsiasi voto';
  @override
  String get shelfRated => 'Con un voto';
  @override
  String get shelfUnrated => 'Senza voto';
  @override
  String shelfStarsAtLeast(int stars) => 'Da $stars stelle in su';
  @override
  String shelfStars(int stars) => '$stars stelle su 5';

  @override
  String shelfChapters(int count) => '$count cap.';
  @override
  String get shelfWithReview => 'Con recensione';
  @override
  String get shelfWithHighlights => 'Con evidenziazioni';
  @override
  String get shelfOrigin => 'Origine';
  @override
  String get shelfOriginAny => 'Qualsiasi origine';
  @override
  String get shelfInFolderOnly => 'Solo nella cartella';
  @override
  String get shelfAuthor => 'Autore';
  @override
  String get shelfAuthorAny => 'Qualsiasi autore';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Qualsiasi serie';
  @override
  String get shelfFindName => 'Cerca un nome';
  @override
  String get shelfYourRating => 'Il tuo voto';
  @override
  String get shelfRatingHint =>
      'Tocca di nuovo la stella scelta per togliere il voto';
  @override
  String get shelfReview => 'Recensione';
  @override
  String get shelfReviewHint => 'Che cosa ne pensi?';
  @override
  String get shelfReviewWhere =>
      'In testa alla nota delle annotazioni del libro';
  @override
  String shelfReadOn(String date) => 'Letto il $date';
  @override
  String get shelfMarkRead => 'Segna come letto';
  @override
  String get shelfMarkUnread => 'Segna come non letto';
  @override
  String get shelfReadAgain => "Rileggi dall'inizio";
  @override
  String get shelfBookDetails => 'Scheda del libro';
  @override
  String get shelfVerdictFailed =>
      'Non è stato possibile scrivere la nota del libro';
  @override
  String get shelfSaveCopy => 'Salva una copia…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Non riuscito per $failed di $total libri';
  @override
  String get shelfTrashOff =>
      'Il cestino è disattivato: un libro eliminato da qui non si potrebbe '
      'recuperare';
  @override
  String get shelfOpenPlace => 'Apri il punto';
  @override
  String get shelfSearch => 'Cerca tra i libri';
  @override
  String get shelfSearchHint => 'Titolo o autore';
  @override
  String get shelfSort => 'Ordina per';
  @override
  String get shelfSortLastRead => 'Ultima lettura';
  @override
  String get shelfSortUnread => 'Prima i non letti';
  @override
  String get shelfSortTitle => 'Titolo';
  @override
  String get shelfSortAdded => 'Data di aggiunta';
  @override
  String get shelfSortChapters => 'Capitoli';
  @override
  String get shelfFilters => 'Filtri';
  @override
  String get shelfClearFilters => 'Togli i filtri';
  @override
  String get shelfNoBooks =>
      'Ancora nessun libro. Qui compaiono gli EPUB, i PDF e i fumetti '
      'della libreria.';
  @override
  String get shelfNoMatch => 'Nessun libro corrisponde a questi filtri.';
  @override
  String get shelfLoadFailed => 'Non è stato possibile leggere i libri.';
  @override
  String get catalogStorageFull => "Sul dispositivo non c'è più spazio.";
  @override
  String get catalogStorageFailed =>
      'Non si può scrivere nella cartella della libreria.';
  @override
  String get catalogDownloadNotBook => 'Il catalogo non ha mandato un libro.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» non è stato scaricato. $reason';
  @override
  String get booksFolderDefault => 'Libri';
  @override
  String get unknownAuthorFolder => 'Autore sconosciuto';
  @override
  String get catalogDownloadFolderTitle => 'Cartella dei download';
  @override
  String get catalogDownloadFolderHint =>
      'I libri vanno qui, una cartella per autore.';
  @override
  String get catalogReadOnline => 'Leggi online';
  @override
  String get catalogPageNotPicture => "Il catalogo non ha mandato un'immagine.";
  @override
  String get catalogPagesNotListed =>
      "Il catalogo non ha mandato l'elenco delle pagine di questo fumetto.";
  @override
  String get catalogPublicTitle => 'Cataloghi pubblici';
  @override
  String get catalogPublicAdded => 'Aggiunto';
  @override
  String get catalogPublicGutenberg =>
      'Libri gratuiti di pubblico dominio, in molte lingue';
  @override
  String get catalogPublicTextos =>
      'Classici della letteratura gratuiti, in spagnolo';
  @override
  String get catalogPublicWolneLektury =>
      'Letteratura polacca gratuita e letture scolastiche';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formato';
  @override
  String get convertHow => 'Come';
  @override
  String get convertWhere => 'Dove';
  @override
  String get convertHowBooks => 'Come, per i libri';
  @override
  String get convertHowFile => 'Un file per nota';
  @override
  String get convertHowFileDetail => 'Le sottocartelle restano come sono';
  @override
  String get convertHowBook => 'Un solo libro';
  @override
  String get convertHowBookDetail => 'Ogni nota è un capitolo';
  @override
  String get convertHowZip => 'Tutto in uno zip';
  @override
  String get convertHowZipDetail => 'Un solo file da inviare';
  @override
  String get convertHowOnePdf => 'Un solo PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Ogni nota su una pagina nuova, prima il sommario';
  @override
  String get convertReasonPdfTooLarge =>
      'Le note sono troppo grandi per un solo PDF. Fai uno zip.';
  @override
  String get convertPerChapterBooks => 'Una cartella per ogni libro';
  @override
  String get convertWhereOutsideFiles =>
      'In una nuova cartella, in un posto a tua scelta';
  @override
  String get convertWhereOutsideMixed =>
      'Solo i file delle note; libri e pagine diventano note della libreria';
  @override
  String convertWhereLibraryAt(String folder) =>
      'In $folder · tocca per cambiare';
  @override
  String get convertWhereBeside => 'Accanto agli originali';
  @override
  String get convertWhereBesideDetail => 'Ogni risultato accanto al suo file';
  @override
  String convertLeftOut(String names) =>
      'Niente da convertire, esclusi: $names';
  @override
  String convertKindNotes(int n) => 'Note: $n';
  @override
  String convertKindBooks(int n) => 'Libri: $n';
  @override
  String convertKindPages(int n) => 'Pagine web: $n';
  @override
  String get convertOriginalsStay => 'Gli originali restano dove sono.';
  @override
  String get convertCounting => 'Conteggio delle note…';
  @override
  String get convertNoNotes => 'Qui non c’è nessuna nota da convertire.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable =>
      'Non è stato possibile leggere il file.';
  @override
  String get convertReasonPrint => 'Non è stato possibile stampare la pagina.';
  @override
  String get convertReasonOther => 'Qualcosa è andato storto con questo file.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Interrompi';
  @override
  String get convertStopping => 'Interruzione…';
  @override
  String get convertPaused => 'In pausa mentre l’app è in secondo piano';
  @override
  String get convertPreparing => 'Preparazione…';
  @override
  String get convertBusy => 'Un’altra conversione è già in corso.';
  @override
  String get convertReportDone => 'Conversione completata';
  @override
  String get convertReportProblems => 'Alcuni file non sono stati convertiti';
  @override
  String get convertReportStopped => 'Conversione interrotta';
  @override
  String get convertReportNone => 'Nessun file convertito';
  @override
  String convertReportConverted(int n) => 'Convertiti: $n';
  @override
  String convertReportIn(String place) => 'In $place';
  @override
  String convertReportFailed(int n) => 'Non convertiti: $n';
  @override
  String convertReportNotReached(int n) => 'Non raggiunti: $n';
  @override
  String get convertReportDiskFull =>
      'Il disco è pieno, quindi il resto non è stato convertito.';
  @override
  String get convertReportNoEngine =>
      'Il programma di stampa PDF non c’è più, quindi il resto non è stato '
      'convertito.';
  @override
  String get convertClose => 'Chiudi';
  @override
  String get convertNeedsLibrary => 'Apri una libreria per convertire i file.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Conversione non riuscita: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Converti…';
  @override
  String get convertLibraryCommand => 'Converti libreria…';
  @override
  String get convertBookCommand => 'Converti un libro…';
  @override
  String get convertPageCommand => 'Converti una pagina web…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Allegati';
  @override
  String get attachmentsManage => 'Gestisci allegati';
  @override
  String get attachmentsManageSubtitle =>
      'Tutti i file della libreria, con la dimensione e le note che li usano';
  @override
  String attachmentsSummary(int count, String size) => '$count file, $size';
  @override
  String get attachmentsNone => 'Ancora nessun allegato';
  @override
  String get attachmentsImages => 'Immagini';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Documenti';
  @override
  String get attachmentsOther => 'Altro';
  @override
  String get attachmentsUnused => 'Inutilizzati';
  @override
  String get attachmentsDuplicates => 'Duplicati';
  @override
  String attachmentUsedIn(int notes) =>
      'Usato in $notes ${notes == 1 ? 'nota' : 'note'}';
  @override
  String attachmentNotes(int notes) => '$notes ${notes == 1 ? 'nota' : 'note'}';
  @override
  String get attachmentNotUsed => 'Non usato';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      '$count file ${count == 1 ? 'inutilizzato' : 'inutilizzati'}, $size';
  @override
  String get attachmentsUnusedNone => 'Tutti i file sono usati';
  @override
  String get attachmentsUnusedWait =>
      'La libreria è ancora in lettura. I file inutilizzati compaiono quando '
      'ha finito.';
  @override
  String get attachmentsUnusedBooks =>
      'Libri, PDF e fumetti non compaiono mai qui.';
  @override
  String get attachmentNoUse => 'Nessun uso trovato';
  @override
  String get attachmentsCheckFirst => 'Da controllare';
  @override
  String get attachmentsCheckFirstHint =>
      'Nessun link porta qui, ma una nota ha il nome nel testo.';
  @override
  String attachmentNamedIn(String note) => 'Nominato in $note';
  @override
  String get attachmentNamedInTrash => 'Nominato in una nota nel cestino';
  @override
  String attachmentsTrashed(int count) => 'Spostati nel cestino: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      'Eliminare per sempre $count file ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'In questa libreria il cestino è spento, quindi non si possono '
      'recuperare. Le versioni precedenti delle note non vengono controllate: '
      'una potrebbe nominarli ancora.';
  @override
  String attachmentsKept(int count) => 'Tenuti, perché qualcosa li usa: $count';
  @override
  String get attachmentsNotSaved =>
      'Una nota aperta non si è potuta salvare, quindi nulla è stato spostato.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      '$groups ${groups == 1 ? 'gruppo' : 'gruppi'}, $size da recuperare';
  @override
  String get attachmentsDuplicatesHint =>
      'I file della stessa dimensione vengono letti e confrontati.';
  @override
  String get attachmentsDuplicatesFind => 'Cerca duplicati';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Lettura di $done file su $total';
  @override
  String get attachmentsDuplicatesNone => 'Nessun file è presente due volte';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count file identici, $size ciascuno';
  @override
  String get attachmentKeepOne => 'Tienine uno';
  @override
  String get attachmentsKeepOneHint =>
      'Le note che usano le altre copie passano a quella che tieni, e le '
      'copie vanno nel cestino.';
  @override
  String get attachmentsStayTitle => 'Alcune copie restano';
  @override
  String get attachmentUsedElsewhere => 'Usato fuori dalle note';
  @override
  String get attachmentNameUnsure => 'Il suo nome non si può cercare';
  @override
  String get attachmentsUnusedUnread =>
      'Non tutti i file si sono potuti leggere, quindi non si può dire quali '
      'siano inutilizzati. Non è stato spostato niente.';
  @override
  String attachmentFrees(String size) => 'Libera $size';
  @override
  String get attachmentStayLink => 'Un link al file non si è potuto modificare';
  @override
  String get attachmentStayNamed => 'Un testo contiene ancora il suo nome';
  @override
  String get attachmentStayChanged => 'Non è più lo stesso file';
  @override
  String get attachmentStayFile => 'Il file non si è potuto spostare';
  @override
  String attachmentsUndoLeft(int count) => 'Non ripristinati: $count';
  @override
  String attachmentsUnread(int count) => 'Non leggibili: $count';

  @override
  String get renameRulesTitle => 'Rinomina con regole';

  @override
  String get renameRulesHint => 'Le regole si applicano dall’alto in basso.';

  @override
  String get renameRulesRecipe => 'Ricetta';

  @override
  String get renameRulesRecipeDateFirst => 'Data all’inizio';

  @override
  String get renameRulesRecipeNumbered => 'Numera in ordine';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autore davanti';

  @override
  String get renameRulesRecipeNone => 'Nessuna regola';

  @override
  String get renameRulesRecipeSave => 'Salva come ricetta';

  @override
  String get renameRulesRecipeDelete => 'Elimina la ricetta';

  @override
  String get renameRulesRuleClean => 'Pulisci';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Maiuscole';

  @override
  String get renameRulesRuleNumber => 'Numera';

  @override
  String get renameRulesCleanUnderscores => 'Trattini bassi in spazi';

  @override
  String get renameRulesCleanSpaces => 'Spazi di troppo';

  @override
  String get renameRulesCleanCopies => '«(1)» delle copie';

  @override
  String get renameRulesCleanAccents => 'Accenti';

  @override
  String get renameRulesDateFormat => 'Scrivila così';

  @override
  String get renameRulesDateNone => 'Toglila';

  @override
  String get renameRulesPlace => 'Dove';

  @override
  String get renameRulesPlaceStart => 'All’inizio';

  @override
  String get renameRulesPlaceEnd => 'Alla fine';

  @override
  String get renameRulesPlaceStay => 'Dove sta';

  @override
  String get renameRulesCaseSentence => 'Prima lettera maiuscola';

  @override
  String get renameRulesCaseTitle => 'Ogni Parola Maiuscola';

  @override
  String get renameRulesCaseLower => 'tutto minuscolo';

  @override
  String get renameRulesCaseUpper => 'TUTTO MAIUSCOLO';

  @override
  String get renameRulesFindBroken =>
      'L’espressione non è completa: la regola aspetta.';

  @override
  String get renameRulesTooSlow => 'L’espressione impiega troppo: cambiala.';

  @override
  String get renameRulesNumberFrom => 'Parti da';

  @override
  String get renameRulesNumberDigits => 'Cifre';

  @override
  String get renameRulesTwins => 'Se due file avrebbero lo stesso nome';

  @override
  String get renameRulesTwinsNumber => 'Aggiungi 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Lascia il nome di prima';

  @override
  String get renameRulesTwinNumbered => 'Nome doppio: numerato';

  @override
  String get renameRulesTwinLeft => 'Nome doppio: resta com’è';

  @override
  String renameRulesLinksFollow(int count) => 'Link che seguiranno: $count';

  @override
  String get renameRulesNothing => 'Nessun nome cambia';

  @override
  String renameRulesDone(int count) => 'Rinominati: $count';

  @override
  String get renameRulesUndoAll => 'Annulla tutto';

  @override
  String get renameRulesUndone => 'I nomi sono tornati come prima.';

  @override
  String get renameRulesRules => 'Regole';

  @override
  String get renameRulesExample => 'Da un esempio';

  @override
  String get renameRulesExampleHint =>
      'Scrivi come vuoi un nome: Niman trova le regole che lo danno.';

  @override
  String get renameRulesExampleAnother => 'Un altro esempio';

  @override
  String get renameRulesExampleFound => 'Regole trovate';

  @override
  String get renameRulesExampleNone =>
      'Nessuna regola dà questo nome: vale solo per questo file.';

  @override
  String get renameRulesExampleEdit => 'Modifica le regole';

  @override
  String get renameRulesEmpty =>
      'Nessuna regola: scegli una ricetta o aggiungine una.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Server Niman';
  @override
  String get srvPreview =>
      'Il server Niman è nuovo: funziona, ma è ancora in prova. I tuoi file '
      'restano come sempre su ogni dispositivo; tienine un backup.';
  @override
  String get srvAddress => 'Indirizzo o link';
  @override
  String get srvAddressAbout =>
      'L’indirizzo del tuo server, oppure un link che ti hanno dato: un '
      'invito, o quello creato su un altro tuo dispositivo.';
  @override
  String get srvContinue => 'Continua';
  @override
  String get srvSetupAbout =>
      'Questo server è nuovo. All’avvio ha mostrato un codice di '
      'configurazione: chi lo inserisce ne diventa il proprietario.';
  @override
  String get srvSetupCode => 'Codice di configurazione';
  @override
  String get srvYourName => 'Il tuo nome, come lo vedono gli altri';
  @override
  String get srvRecoverAbout =>
      'Questo server è già in uso. Per entrare con questo dispositivo crea un '
      'link su un altro tuo dispositivo (Sincronizzazione, “I tuoi '
      'dispositivi”, “Aggiungi un dispositivo”), oppure inserisci qui il '
      'codice di recupero.';
  @override
  String srvInvited(String from, String title) =>
      '$from condivide “$title” con te';
  @override
  String get srvJoinMerges =>
      'Quello che c’è in questa libreria e quello che c’è sul server '
      'diventano una cosa sola. Non si cancella nulla: dove un file è '
      'diverso, scegli tu.';
  @override
  String get srvChooseLibrary => 'Quale libreria';
  @override
  String get srvNewLibrary => 'Questa libreria, nuova sul server';
  @override
  String srvCopiedLibrary(String path) =>
      'Una copia della libreria com’era: $path';
  @override
  String get srvRecoveryTitle => 'Codice di recupero';
  @override
  String get srvRecoveryBody =>
      'Le tue note sono cifrate e il server non può aprirle. Se perdi tutti i '
      'tuoi dispositivi, questo codice è l’unico modo per rientrare. Scrivilo '
      'su carta; chi lo ha può leggere tutto.';
  @override
  String get srvRecoveryKept => 'L’ho scritto';
  @override
  String get srvRecoveryAbout =>
      'L’unico modo per rientrare se perdi tutti i dispositivi';
  @override
  String get srvRecoveryMissing =>
      'Non ancora scritto: senza, perdere i dispositivi vuol dire perdere ciò '
      'che è sul server';
  @override
  String get srvLinkQr => 'Il link come codice QR';
  @override
  String get srvRoleOwner => 'Proprietario';
  @override
  String get srvRoleOwnerAbout => 'Legge, scrive e decide chi altro c’è';
  @override
  String get srvRoleEditor => 'Può scrivere';
  @override
  String get srvRoleEditorAbout => 'Legge e modifica tutto';
  @override
  String get srvRoleReader => 'Può leggere';
  @override
  String get srvRoleReaderAbout => 'Legge, e non può cambiare nulla';
  @override
  String get srvPeople => 'Persone';
  @override
  String srvYou(String name) => '$name (tu)';
  @override
  String get srvThroughLibrary => 'dalla libreria';
  @override
  String get srvInvite => 'Invita qualcuno';
  @override
  String get srvInviteAbout => 'Un link per una persona, valido tre giorni';
  @override
  String get srvInviteRole => 'Che cosa può fare?';
  @override
  String srvInviteTitle(String title) => 'Invito a “$title”';
  @override
  String get srvInviteBody =>
      'Manda questo link a una sola persona: funziona una volta, entro tre '
      'giorni. Va incollato in Niman, in Sincronizzazione, Server Niman.';
  @override
  String get srvChangeRole => 'Cambia che cosa può fare';
  @override
  String srvRemovePersonTitle(String name) => 'Rimuovere $name?';
  @override
  String get srvRemovePersonBody =>
      'Da ora non riceve più nulla di nuovo. Quello che ha già sui suoi '
      'dispositivi resta lì.';
  @override
  String get srvLeave => 'Lascia questa libreria';
  @override
  String get srvLeaveAbout =>
      'Smette di sincronizzarsi con questo dispositivo. I tuoi file qui '
      'restano.';
  @override
  String get srvDevices => 'I tuoi dispositivi';
  @override
  String get srvDevicesAbout =>
      'Aggiungine un altro, o rimuovi quello che hai perso';
  @override
  String get srvThisDevice => 'Questo dispositivo';
  @override
  String get srvUnnamedDevice => 'Un dispositivo senza nome';
  @override
  String srvSeen(String when) => 'Ultima volta qui: $when';
  @override
  String get srvAddDevice => 'Aggiungi un dispositivo';
  @override
  String get srvAddDeviceAbout =>
      'Un link per un altro tuo dispositivo, valido mezz’ora';
  @override
  String get srvAddDeviceBody =>
      'Apri Niman sull’altro dispositivo, in Sincronizzazione, Server Niman, '
      'e incolla questo link, o inquadralo con la fotocamera. Dà accesso a '
      'tutto quello che hai sul server: non mandarlo a nessuno.';
  @override
  String get srvRemoveDevice => 'Rimuovi questo dispositivo';
  @override
  String get srvRemoveDeviceBody =>
      'Non può più sincronizzarsi, e le tue chiavi cambiano. Ricevi un nuovo '
      'codice di recupero: il vecchio smette di funzionare.';
  @override
  String get srvConnected => 'Connesso';
  @override
  String get srvNotConnected => 'Non connesso';
  @override
  String get srvSharedFolder => 'Cartella condivisa';
  @override
  String get srvSharedNote => 'Nota condivisa';
  @override
  String get srvShareAction => 'Condividi…';
  @override
  String get srvShare => 'Condividi';
  @override
  String srvShareTitle(String name) => 'Condividere “$name”?';
  @override
  String get srvShareFolderBody =>
      'Resta dov’è nella tua libreria, con tutto quello che contiene. Poi '
      'inviti le persone, ognuna a leggere o a scrivere.';
  @override
  String get srvShareNoteBody =>
      'Resta dov’è nella tua libreria, e le immagini che mostra vanno con '
      'lei. Poi inviti le persone, ognuna a leggere o a scrivere.';
  @override
  String get srvUnshare => 'Smetti di condividere';
  @override
  String get srvUnshareAbout =>
      'Tutti gli altri perdono l’accesso; quello che hanno già sui loro '
      'dispositivi resta lì. Nella tua libreria non cambia nulla.';
  @override
  String get srvPage => 'La pagina del server';
  @override
  String get srvPageAbout =>
      'Stato, statistiche e impostazioni del server, nel browser';
  @override
  String get srvLiveTitle => 'Scrivere insieme dal vivo';
  @override
  String get srvLiveAbout =>
      'Quando una nota è aperta in due posti, ognuno vede le lettere e il '
      'cursore dell’altro';
  @override
  String srvLiveWith(String names) => 'Qui adesso: $names';
  @override
  String get srvReadOnly => 'Puoi leggere questa nota, non modificarla';
  @override
  String get srvPlainTitle => 'Copia leggibile sul server';
  @override
  String get srvPlainAbout =>
      'Il server scrive i file anche in una cartella, da aprire e salvare '
      'altrove. Chi gestisce il server può leggerli.';
  @override
  String get srvPlainOff =>
      'La cartella viene eliminata dal server, e la libreria riceve una nuova '
      'chiave.';
  @override
  String get srvVersions => 'Sul server';
  @override
  String get srvVersionsAbout => 'Versioni da tutti i dispositivi';
  @override
  String get srvDeleted => 'Eliminati sul server';
  @override
  String get srvDeletedAbout =>
      'File eliminati da qualsiasi dispositivo, da riprendere';
  @override
  String srvRestored(String path) => 'Ripristinato: $path';
  @override
  String get srvEraseBody =>
      'Il file e tutte le sue versioni vengono eliminati dal server, e '
      'nessuno può riprenderli.';
  @override
  String get srvNothing => 'Qui non c’è nulla';
  @override
  String get srvErrorOffline => 'Il server non risponde.';
  @override
  String get srvErrorNoAccount =>
      'Il server non conosce questo dispositivo, o non più.';
  @override
  String get srvErrorLinkGone =>
      'Questo link è già stato usato, o è troppo vecchio. Chiedine un altro.';
  @override
  String get srvErrorWrongCode => 'Questo codice non è valido, o non lo è più.';
  @override
  String get srvErrorWrongRecovery =>
      'Questo non è un codice di recupero di questo server.';
  @override
  String get srvErrorAlreadySetUp => 'Questo server ha già un proprietario.';
  @override
  String get srvErrorAlreadyIn => 'Sei già dentro.';
  @override
  String get srvErrorLastOwner =>
      'Serve almeno un proprietario. Prima rendi proprietario qualcun altro.';
  @override
  String get srvErrorCreating =>
      'Su questo server solo il proprietario può aggiungere librerie. Chiedi '
      'un invito.';
  @override
  String get srvErrorFull => 'La libreria non ha più spazio sul server.';
  @override
  String get srvErrorSharedAlready =>
      'Qualcosa al suo interno è già condiviso. Smetti prima di condividerlo.';
  @override
  String get srvErrorRights => 'Qui non puoi farlo.';
  @override
  String get srvErrorVersion =>
      'L’app e il server sono di versioni troppo lontane. Aggiorna quello più '
      'vecchio.';
  @override
  String get srvErrorNotAServer =>
      'A questo indirizzo non c’è un server Niman.';
  @override
  String srvErrorOther(String why) => 'Non ha funzionato: $why';
  @override
  String get sealTitle => 'Cifratura su questo dispositivo';
  @override
  String get sealAbout =>
      'I file di questa libreria sono cifrati su questo dispositivo, e solo '
      'Niman li apre, con una password.';
  @override
  String get sealAboutOthers =>
      'Qui gli altri programmi non possono più aprirli, e i nomi di file e '
      'cartelle si possono ancora leggere. Gli altri tuoi dispositivi e il '
      'server non cambiano.';
  @override
  String get sealAboutForget =>
      'Senza la password nessuno può più aprire questi file. Scrivila.';
  @override
  String get sealAboutLess =>
      'I widget non mostrano nulla di questa libreria, e i promemoria non '
      'dicono di che cosa si tratta.';
  @override
  String get sealAgain => 'Di nuovo la password';
  @override
  String get sealDiffer => 'Le due password non sono uguali.';
  @override
  String get sealShort => 'Usa almeno 8 caratteri.';
  @override
  String get sealWrong => 'Non è la password giusta.';
  @override
  String get sealKeep => 'Apri senza chiedere su questo dispositivo';
  @override
  String get sealKeepAbout =>
      'La chiave è custodita dal sistema. Chi può usare questo dispositivo '
      'può aprire la libreria.';
  @override
  String get sealStart => 'Cifra la libreria';
  @override
  String get sealWorking => 'Cifratura dei file';
  @override
  String get sealOpening => 'Rimozione della cifratura';
  @override
  String get sealWait =>
      'Lascia Niman aperto. Se si interrompe non si perde nulla: riprende '
      'alla prossima apertura della libreria.';
  @override
  String sealProgress(String done, String all) => '$done file su $all';
  @override
  String get sealDone => 'La libreria è cifrata.';
  @override
  String get sealUndone => 'La libreria non è più cifrata.';
  @override
  String sealLeft(String files) =>
      'Questi file non sono stati cambiati e sono com’erano: $files';
  @override
  String sealAsk(String name) => '“$name” è cifrata';
  @override
  String get sealOthers => 'Altre librerie';
  @override
  String get sealLock => 'Blocca ora';
  @override
  String get sealLockAbout =>
      'Chiude la libreria, e la prossima volta chiede la password';
  @override
  String get sealChange => 'Cambia la password';
  @override
  String get sealNew => 'Nuova password';
  @override
  String get sealChanged => 'La password è stata cambiata.';
  @override
  String get sealStop => 'Rimuovi la cifratura';
  @override
  String get sealStopAbout =>
      'Chi può usare questo dispositivo può leggere di nuovo i file.';
  @override
  String get sealReminder => 'Un promemoria';
  @override
  String get sealReminderAbout => 'Apri Niman per leggerlo.';
  @override
  String get sealCopied =>
      'Questa è una copia leggibile: quello che vi cambi non torna nella '
      'libreria.';
  @override
  String srvOutside(String files) =>
      'Le sue note mostrano file che non sono al suo interno: $files. Chi la '
      'riceve non li vedrebbe.';
  @override
  String get srvBringIn => 'Spostali dentro e condividi';
  @override
  String get srvShareWithout => 'Condividi senza';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” è condivisa: chi ne fa parte vedrà ciò che vi sposti.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” è condivisa: ciò che togli da qui sparisce per le persone '
      'con cui la condividi.';
  // End of the sync server.
}
