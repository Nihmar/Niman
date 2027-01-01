// The Romanian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class RomanianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'ianuarie',
    'februarie',
    'martie',
    'aprilie',
    'mai',
    'iunie',
    'iulie',
    'august',
    'septembrie',
    'octombrie',
    'noiembrie',
    'decembrie',
  ];
  @override
  List<String> get monthNamesShort => const [
    'ian',
    'feb',
    'mar',
    'apr',
    'mai',
    'iun',
    'iul',
    'aug',
    'sept',
    'oct',
    'nov',
    'dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'luni',
    'marți',
    'miercuri',
    'joi',
    'vineri',
    'sâmbătă',
    'duminică',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'lun',
    'mar',
    'mie',
    'joi',
    'vin',
    'sâm',
    'dum',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Coș';
  @override
  String get trashOpenTitle => 'Deschide coșul';
  @override
  String get trashUseTitle => 'Folosește coșul';
  @override
  String get trashSubtitle => 'Dacă e dezactivat, ștergerea este definitivă';
  @override
  String get trashAutoEmptyTitle => 'Golire automată a coșului';
  @override
  String get trashAutoEmptySubtitle =>
      'Ștergerile mai vechi dispar definitiv la deschiderea bibliotecii';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Niciodată'
      : days == 1
      ? '1 zi'
      : days % 100 == 0 || days % 100 >= 20
      ? '$days de zile'
      : '$days zile';
  @override
  String get debugLogsTitle => 'Jurnale de depanare';
  @override
  String get debugLogsSubtitle =>
      'Înregistrează evenimentele aplicației într-un buffer de memorie';
  @override
  String get lineNumbersTitle => 'Numerele de linie';
  @override
  String get lineNumbersSubtitle =>
      'Afișează coloana cu numerele de linie în editorul de note';
  @override
  String get readableLineLengthTitle => 'Lungime de rând lizibilă';
  @override
  String get readableLineLengthSubtitle =>
      'Păstrează textul notei într-o coloană centrată în loc de toată lățimea '
      'ferestrei';
  @override
  String get noteColumnWidthTitle => 'Lățimea coloanei';
  @override
  String get noteColumnWidthSubtitle =>
      'Cât de lată este coloana notei; 100% este implicită';
  @override
  String get keyboardOnOpenTitle => 'Tastatura la deschidere';
  @override
  String get keyboardOnOpenSubtitle =>
      'Afișează tastatura imediat ce se deschide o notă. Dacă e dezactivat, '
      'la prima atingere.';
  @override
  String get editorKindSource => 'Sursă Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Textul cu simbolurile lui, precum # și **';
  @override
  String get editorKindWysiwygSubtitle => 'Text formatat, editat pe loc';
  @override
  String get editorKindLastOn =>
      'Cel puțin un editor trebuie să rămână activat';
  @override
  String get settingsFolderToCreate => 'de creat';
  @override
  String get settingsFolderOnUse =>
      'Un dosar care lipsește este creat prima dată când e nevoie de el.';
  @override
  String get settingsFolderIsFile => 'Există un fișier cu acest nume';
  @override
  String get settingsFolderUnreadable => 'Nu poate fi citit';
  @override
  String get settingsSearchHint => 'Caută în setări';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 setare găsită' : '$count setări găsite';
  @override
  String get settingsSearchNothing =>
      'Nicio setare nu se numește așa. Încearcă un cuvânt mai scurt sau '
      'deschide:';
  @override
  String get settingsSearchFeaturesHint => 'Tot ce poți activa';
  @override
  String get settingsWordsThemes =>
      'întunecat, luminos, temă întunecată, mod noapte, culori';
  @override
  String get settingsWordsTextSize =>
      'text mare, text mic, zoom, mărire, litere mari';
  @override
  String get settingsWordsSpelling =>
      'ortografie, corector, greșeli, erori, subliniere roșie';
  @override
  String get settingsWordsSync =>
      'copie de rezervă, backup, cloud, parolă, cont, alte dispozitive';
  @override
  String get settingsWordsShortcuts => 'taste, combinații de taste';
  @override
  String get settingsWordsFolders =>
      'cale, locație, unde se salvează fișierele';
  @override
  String get settingsWordsClock => 'ceas, orar';
  @override
  String get settingsWordsTray =>
      'minimizare, fundal, pictogramă, buton de închidere';
  @override
  String get settingsWordsFeatures =>
      'presetare, activare, dezactivare, ascundere, simplificare';
  @override
  String get settingsWordsAbout =>
      'despre, versiune, informații, ajutor, raportează o problemă';
  @override
  String get settingsWordsProperties => 'metadate, antet, câmpuri';
  @override
  String get settingsWordsOcr => 'scanare, fotografie, text din imagini';
  @override
  String get settingsWordsTranscription =>
      'voce, dictare, vorbire în text, înregistrare';
  @override
  String get settingsWordsTrash =>
      'recuperare, restaurare, notițe șterse, versiuni vechi';
  @override
  String get settingsWordsReminders => 'notificări, alerte, alarmă';
  @override
  String get settingsWordsNavigation =>
      'bara de jos, file, meniu, pagina de pornire';
  @override
  String get settingsWordsStudy =>
      'carduri, repetiție spațiată, pachete, recapitulare';
  @override
  String get settingsWordsIndex =>
      'reparare, notițe lipsă, căutarea nu găsește';
  @override
  String get settingsWordsDictionaries =>
      'semnificație, definiție, vocabular, caută un cuvânt';
  @override
  String get settingsToggleOn => 'Activat';
  @override
  String get settingsToggleOff => 'Dezactivat';
  @override
  String settingTurnOnFirst(String setting) => 'Activează mai întâi „$setting”';
  @override
  String get switchToWysiwygTooltip => 'Comută la editorul WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Comută la sursa Markdown';
  @override
  String get switchToSourceLabel => 'Sursă';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Aspect și citire';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Aspectul editorului';
  @override
  String get settingsEditorTidy => 'Aranjarea Markdown-ului';
  @override
  String get settingsSectionReminders => 'Mementouri';
  @override
  String get keyboardShortcutsTitle => 'Scurtături de tastatură';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliotecă $name';
  @override
  String get settingsGroupLibraryHint => 'se aplică numai acestei biblioteci';
  @override
  String get settingsGroupAppHint => 'se aplică tuturor bibliotecilor';
  @override
  String get settingsAreaGeneral => 'General';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Limbă, zona de notificare, actualizări' : 'Limbă, actualizări';
  @override
  String get settingsAreaHelp => 'Ajutor și info';
  @override
  String get settingsHelpHint =>
      'Comenzi, fițuică Markdown, jurnalul modificărilor, diagnostic';
  @override
  String get settingsAppearanceHint => 'Text, cărți, benzi desenate';
  @override
  String get settingsSectionDiagnostics => 'Diagnostic';
  @override
  String get settingsAreaJournal => 'Jurnal și calendar';
  @override
  String get settingsJournalHint => 'Intrări, evenimente, mementouri';
  @override
  String get settingsAreaIndex => 'Index și căutare';
  @override
  String get settingsIndexHint => 'PDF-uri și cărți, repararea indexului';
  @override
  String get settingsSectionSearchMisses => 'Dacă căutarea nu găsește o notiță';
  @override
  String get reindexSubtitle =>
      'Recitește notițele de pe disc. Încearcă întâi asta.';
  @override
  String get rebuildIndexSubtitle =>
      'Pornește de la zero. Notițele nu sunt atinse.';
  @override
  String get settingsAreaTransfer => 'Importă, convertește, exportă';
  @override
  String get settingsSectionImport => 'Importare';
  @override
  String get settingsSectionConvert => 'Conversie';
  @override
  String get settingsSectionCalendars => 'Calendare';
  @override
  String get settingsScopeDevice => 'numai pe acest dispozitiv';
  @override
  String get settingsScopeLibrary =>
      'pentru această bibliotecă, pe toate dispozitivele';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Dosare și căi';
  @override
  String get settingsAreaTrashHistory => 'Coș și cronologie';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Necesită o tastatură fizică conectată';
  @override
  String get settingsSectionUpdates => 'Actualizări';
  @override
  String get autoUpdateTitle => 'Actualizări automate';
  @override
  String get autoUpdateSubtitle =>
      'Verifică GitHub Releases la pornire și la fiecare 6 ore';
  @override
  String get checkForUpdatesTitle => 'Caută actualizări';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version este disponibil';
  @override
  String get updateUpToDate => 'Niman este actualizat';
  @override
  String get updateNoneFound => 'Încă nu s-a găsit o versiune nouă';
  @override
  String get updateCheckFailed => 'Verificarea actualizărilor a eșuat';
  @override
  String get updateInstallerStarted => 'Programul de instalare a pornit';
  @override
  String updateDownloading(Object percent) => 'Se descarcă… $percent%';
  @override
  String get updateLater => 'Mai târziu';
  @override
  String get updateInstallPermissionTitle =>
      'Permiteți instalarea actualizării';
  @override
  String get updateInstallPermissionBody =>
      'Android întreabă o dată înainte ca Niman să-și poată instala '
      'actualizările. Activați „Permiteți din această sursă” pentru Niman, '
      'apoi reveniți: instalarea continuă.';
  @override
  String get updateOpenSettings => 'Deschide setările';
  @override
  String get updateInstallerFailed => 'Programul de instalare nu s-a deschis';
  @override
  String get updateInstallPermissionMissing =>
      'Actualizarea nu poate fi instalată până când Niman nu are '
      'permisiunea de a instala aplicații. Fișierul descărcat este '
      'păstrat: „Descarcă” îl instalează fără a-l descărca din nou.';
  @override
  String get updateReleasePage => 'Pagina versiunii';
  @override
  String get updateTestingBuild =>
      'Versiunile de test nu se actualizează singure: instalați-o manual pe '
      'următoarea.';
  @override
  String get updateFromAppStore => 'App Store ține Niman la zi.';
  @override
  String get updateFromReleasePage =>
      'Pe un computer, Niman nu se actualizează singur: descarcă noua '
      'versiune de pe GitHub și instaleaz-o așa cum ai instalat-o pe '
      'aceasta.';
  @override
  String get settingsSpellCheckTitle => 'Verificarea ortografiei';
  @override
  String get settingsSpellCheckSubtitle =>
      'Subliniază greșelile de ortografie în timp ce scrii.';
  @override
  String get spellCheckDictionaryTitle => 'Dicționar';
  @override
  String get spellCheckDictionarySystem => 'Implicitul sistemului';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Alegere dicționare';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Alege toate limbile în care este scrisă biblioteca. Un cuvânt '
      'trece dacă oricare dintre dicționarele alese îl cunoaște; fără '
      'selecție, decide limba sistemului.';
  @override
  String get spellCheckNoDictionaries =>
      'Nu s-au găsit dicționare pe acest sistem.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Verificarea ortografiei';
  @override
  String get spellCheckTitle => 'Ortografie';
  @override
  String get spellCheckEmpty => 'Nicio greșeală de ortografie.';
  @override
  String get spellLanguageLabel => 'Limba notei';
  @override
  String get spellLanguageAuto => 'Limbile bibliotecii';
  @override
  String get spellLanguageMissing =>
      'Nu există dicționar pentru această limbă: nota nu este '
      'verificată.';
  @override
  String get spellCheckUnavailable =>
      'hunspell nu este instalat pe acest sistem.';
  @override
  String get spellCheckNoSuggestions => 'Nicio sugestie';
  @override
  String spellCheckCount(int count) => '$count de verificat';
  @override
  String spellCheckLine(int line) => 'linia $line';
  @override
  String get addWordToDictionary => 'Adaugă în dicționar';
  @override
  String get spellCheckIgnore => 'Ignoră';

  @override
  String indentWidthValue(int spaces) => '$spaces spații';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Luminanță';
  @override
  String get themeBrightnessSubtitle =>
      'Clar, întunecat sau setarea dispozitivului';
  @override
  String get themeBrightnessSystem => 'Sistem';
  @override
  String get themeBrightnessDay => 'Clar';
  @override
  String get themeBrightnessNight => 'Întunecat';
  @override
  String get themeTitle => 'Temă';
  @override
  String get themePaletteSystem => 'Sistem';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Teme';
  @override
  String get themesInUse => 'În uz';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Temă nouă';
  @override
  String get themeNewName => 'Nume';
  @override
  String get themeNewStartFrom => 'Pornește de la';
  @override
  String get themeNewRandom => 'Culori aleatorii';
  @override
  String get themeNameTaken => 'Există deja o temă cu acest nume';
  @override
  String themeDeleteBody(String name) =>
      'Ștergi „$name”? Culorile se pierd definitiv.';
  @override
  String get themeDuplicate => 'Duplică';
  @override
  String get themeMenuTooltip => 'Acțiuni pentru temă';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Editează';
  @override
  String get themeEditorTitle => 'Editează tema';
  @override
  String get themeEditorChrome => 'Interfață';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Liste de sarcini (todo.txt)';
  @override
  String get themeEditorCalendar => 'Calendar';
  @override
  String get calendarNewEvent => 'Eveniment nou';
  @override
  String get calendarAdd => 'Adaugă';
  @override
  String get calendarEndOptional => 'Sfârșit opțional';
  @override
  String get calendarRemindMe => 'Amintește-mi';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min înainte';
  @override
  String get calendarLinePreview => 'Linia, așa cum va fi scrisă';
  @override
  String get calendarAddEvent => 'Adaugă eveniment';
  @override
  String get calendarOpenInFile => 'Deschide în calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Memento la $time';
  @override
  String get calendarEndsNever => 'Nu se termină niciodată';
  @override
  String calendarEndsOn(String date) => 'Se termină la $date';
  @override
  String get calendarSkipAction => 'Omite';
  @override
  String get calendarScopeEditTitle => 'Editează evenimentul repetitiv';
  @override
  String get calendarScopeDeleteTitle => 'Șterge evenimentul repetitiv';
  @override
  String get calendarScopeThis => 'Acest eveniment';
  @override
  String get calendarScopeFollowing => 'Acest eveniment și următoarele';
  @override
  String get calendarScopeAll => 'Toate evenimentele';
  @override
  String get calendarEventDay => 'Ziua';
  @override
  String get journalCalendarTitle => 'Calendar';
  @override
  String get journalCalendarNewTabTitle =>
      'Deschide intrările într-o filă nouă';
  @override
  String get journalCalendarNewTabSubtitle =>
      'O intrare deschisă din calendar primește propria filă în loc să '
      'ia locul notei deschise. Pe telefon toate notele rămân oricum '
      'deschise.';
  @override
  String get journalEventTimesTitle => 'Orele evenimentelor';
  @override
  String get journalEventTimesSubtitle =>
      'Așa cum sunt scrise în fișier sau ca un ceas în fusul dvs';
  @override
  String get journalEventTimesWritten => 'Așa cum sunt scrise';
  @override
  String get journalEventTimesClock => 'Ceas';
  @override
  String get themeEditorRolesHint =>
      'Fiecare culoare poartă numele din fișierul exportat';
  @override
  String get themeEditorDiscardTitle => 'Renunță la modificări';
  @override
  String get themeEditorDiscardBody =>
      'Culorile pe care le-ai modificat nu se salvează';
  @override
  String get themeEditorDiscard => 'Renunță';
  @override
  String get themeEditorBadColor => 'Folosește #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportă';
  @override
  String themeExportDone(String where) => 'Tema exportată în $where';
  @override
  String themeFileFailed(String error) => 'Tema nu a putut fi mutată: $error';
  @override
  String get themeImport => 'Importă';
  @override
  String get themeImportInvalid => 'Acest fișier nu este o temă Niman';
  @override
  String themeImportVersion(int version) =>
      'Această temă provine dintr-un Niman mai nou (versiunea $version)';
  @override
  String themeImportBadRole(String role) =>
      'Fișierul nu dă nicio culoare pentru „$role”';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Mărimea textului interfeței';
  @override
  String get uiTextScaleSubtitle =>
      'Arborele, filele și dialogurile; peste setarea sistemului';
  @override
  String get noteTextScaleTitle => 'Mărimea textului notei';
  @override
  String get noteTextScaleSubtitle =>
      'Editorul și previzualizarea, mereu de acord';
  @override
  String get sourceFontTitle => 'Fontul editorului de sursă';
  @override
  String get sourceFontSubtitle =>
      'Fontul în care este așezat panoul sursă; previzualizarea păstrează '
      'fontul notei';
  @override
  String get sourceFontMonospace => 'Monospațiat';
  @override
  String get sourceFontSansSerif => 'Fără serife';
  @override
  String get sourceFontSerif => 'Cu serife';
  @override
  String get epubLookTitle => 'Aspectul cărților';
  @override
  String get epubLookSubtitle =>
      'Tema, fontul și dimensiunea textului cărților EPUB, separat de note';
  @override
  String get epubSameAsApp => 'Ca aplicația';
  @override
  String get epubFontTitle => 'Font';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Monospațiat';
  @override
  String get epubTextSizeTitle => 'Dimensiunea textului';
  @override
  String get epubScopeThis => 'Această carte';
  @override
  String get epubScopeAll => 'Toate cărțile';
  @override
  String get epubScopeThisHint =>
      'Ce schimbi aici este doar pentru această carte';
  @override
  String get epubScopeAllHint => 'Pentru cărțile fără alegeri proprii';
  @override
  String get epubUseSharedLook => 'Folosește valorile tuturor cărților';
  @override
  String get epubThemeForAll => 'Această filă este pentru toate cărțile';
  @override
  String get epubTwoPagesTitle => 'Două pagini pe ecran lat';
  @override
  String get epubHyphenateTitle => 'Despărțirea în silabe';
  @override
  String get epubHyphenateMissing =>
      'Nu este disponibilă pentru limba acestei cărți';
  @override
  String get epubIndentTitle => 'Indentarea primului rând';
  @override
  String get epubWeightTitle => 'Grosimea textului';
  @override
  String get epubWeightOnlyLiterata => 'Doar cu Literata';
  @override
  String get epubTabText => 'Text';
  @override
  String get epubTabParagraphs => 'Paragrafe';
  @override
  String get epubTabPage => 'Pagină';
  @override
  String get epubLetterSpacingTitle => 'Spațiul dintre litere';
  @override
  String get epubWordSpacingTitle => 'Spațiul dintre cuvinte';
  @override
  String get epubLineSpacingTitle => 'Spațierea rândurilor';
  @override
  String get epubParagraphSpacingTitle => 'Spațiul dintre paragrafe';
  @override
  String get epubMarginTitle => 'Margini';
  @override
  String get epubColumnAsNotes => 'Ca notițele';
  @override
  String get epubJustifyTitle => 'Text aliniat stânga-dreapta';
  @override
  String get epubSpacingNone => 'Niciunul';
  @override
  String get epubResetTab => 'Resetează această filă';
  @override
  String get epubColumnFull => 'Textul umple deja ecranul';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% din carte · capitolul $chapter din $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Capitol ≈ $chapter · Carte ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Arată progresul în carte';
  @override
  String get epubProgressShowTime => 'Arată timpul rămas';
  @override
  String get epubProgressShowChapter => 'Arată progresul în capitol';
  @override
  String get epubMoreTooltip => 'Mai multe pentru această carte';

  @override
  String get epubEditAction => 'Editează textul';

  @override
  String get epubEditFromHere => 'Editează de aici';

  @override
  String get epubEditPreviousChapter => 'Capitolul anterior';

  @override
  String get epubEditNextChapter => 'Capitolul următor';

  @override
  String get epubEditChecking =>
      'Se verifică dacă această carte poate fi editată…';

  @override
  String get epubEditNeedsLibrary =>
      'Adaugă cartea în bibliotecă pentru a o edita.';

  @override
  String get epubEditProtected =>
      'Această carte este protejată (DRM): nu poate fi editată.';

  @override
  String get epubEditSigned =>
      'Această carte este semnată de editor: o modificare ar strica semnătura.';

  @override
  String get epubEditUnsupportedZip =>
      'Fișierul acestei cărți este construit într-un mod care nu permite '
      'rescrierea lui în siguranță.';

  @override
  String get epubEditNotABook => 'Acest fișier nu este o carte EPUB.';

  @override
  String get epubEditUnreadable =>
      'Această carte nu a putut fi citită pentru verificare.';

  @override
  String epubEditLocked(String reason) => 'Doar citire: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Acest capitol nu poate fi editat: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Nicio modificare'
      : count == 1
      ? '1 paragraf modificat'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de paragrafe modificate'
      : '$count paragrafe modificate';

  @override
  String get epubEditDraftKept => 'Ciornă păstrată pe acest dispozitiv';

  @override
  String epubEditStrip(int count) => count == 1
      ? '1 paragraf de salvat'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de paragrafe de salvat'
      : '$count paragrafe de salvat';

  @override
  String get epubEditStripMerged =>
      'Cartea s-a schimbat după ce ai scris aceste modificări. Au fost '
      'aplicate din nou acolo unde textul este același.';

  @override
  String get epubEditContinue => 'Continuă editarea';

  @override
  String get epubEditDiscard => 'Renunță';

  @override
  String get epubEditDiscardTitle => 'Renunți la modificări?';

  @override
  String get epubEditDiscardBody =>
      'Modificările acestei cărți care nu sunt salvate vor fi pierdute. '
      'Acțiunea nu poate fi anulată.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 dintre paragrafele tale nu a putut fi plasat în cartea modificată'
      : '$count dintre paragrafele tale nu au putut fi plasate în cartea '
            'modificată';

  @override
  String get epubEditShow => 'Arată';

  @override
  String get epubEditUnplacedTitle => 'Paragrafe care nu au putut fi plasate';

  @override
  String get epubEditUnplacedBody =>
      'Cartea s-a schimbat după ce le-ai scris. Sunt păstrate aici până le '
      'pui la locul lor sau le respingi.';

  @override
  String get epubEditCopy => 'Copiază';

  @override
  String get epubEditDismiss => 'Respinge';

  @override
  String get epubEditBookChanged =>
      'Cartea s-a schimbat pe disc de când a fost deschisă. Este citită din '
      'nou.';

  @override
  String get epubEditLoadFailed =>
      'Acest capitol nu a putut fi deschis pentru editare.';

  @override
  String epubEditEditorLabel(String chapter) => 'Se editează $chapter';

  @override
  String get epubEditLineBreak => 'Linie nouă în paragraf';

  @override
  String get epubEditNewParagraph => 'Paragraf nou';

  @override
  String get epubEditLeaveTitle => 'Ieși cu modificări nesalvate?';

  @override
  String get epubEditLeaveBody =>
      'Modificările tale nu sunt încă salvate în carte. Păstrează-le ca ciornă '
      'pe acest dispozitiv pentru a continua mai târziu sau renunță la ele: '
      'acțiunea nu poate fi anulată.';

  @override
  String get epubEditLeaveKeep => 'Păstrează ciorna și ieși';

  @override
  String get epubEditPreviousChange => 'Modificarea anterioară';

  @override
  String get epubEditNextChange => 'Modificarea următoare';

  @override
  String get epubEditNoChangeToShow =>
      'Nu e nimic de arătat în text: modificările rămase sunt paragrafe pe '
      'care le-ai șters.';

  @override
  String get epubEditReadTooltip =>
      'Înapoi la citire. Modificările tale rămân ca ciornă pe acest '
      'dispozitiv.';

  @override
  String get epubEditSaveTooltip =>
      'Verifică modificările, apoi salvează-le în carte';

  @override
  String get epubEditCancelTooltip =>
      'Ieși din editor. Dacă există modificări, tu alegi ce se întâmplă cu '
      'ele.';

  @override
  String get epubReplaceTitle => 'Înlocuiește în carte';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Rezultate: $hits · capitole: $chapters';

  @override
  String epubReplaceChosen(int count) => 'alese: $count';

  @override
  String get epubReplaceChooseAll => 'Alege toate rezultatele';

  @override
  String get epubReplaceScope =>
      'Se caută în titluri, paragrafe, elemente de listă, citate și note de '
      'subsol; nu în tabele și cod.';

  @override
  String epubReplaceButton(int count) => 'Înlocuiește cele alese ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '„$before” devine „$after”';

  @override
  String epubReplaceDone(int count) => 'Înlocuite: $count.';

  @override
  String epubReplaceLeft(int count) => 'Neînlocuite: $count';

  @override
  String get epubReplaceWhyLocked => 'în text care nu poate fi editat';

  @override
  String get epubReplaceWhyChanged => 'textul s-a schimbat între timp';

  @override
  String get epubReplaceWhyEmpties => 'din paragraf nu ar mai rămâne nimic';

  @override
  String get epubReplaceWhyLink => 'un link ar rămâne fără text';

  @override
  String get epubReplaceWhyUnwritable => 'cuvintele nu pot fi scrise acolo';

  @override
  String get epubReplaceWhyUnopened => 'capitolul nu a putut fi deschis';

  @override
  String get epubLockBytes =>
      'textul său nu poate fi scris înapoi octet cu octet';

  @override
  String get epubLockNotXml => 'capitolul nu este bine format';

  @override
  String get epubLockNoBody => 'capitolul nu are corp';

  @override
  String get epubLockNotTraced => 'locul lui în carte nu a putut fi găsit';

  @override
  String get epubLockSeveralElements =>
      'este alcătuit din mai multe elemente ale cărții';

  @override
  String get epubLockMergedCells => 'un tabel cu celule îmbinate';

  @override
  String get epubLockNestedTable => 'un tabel într-un tabel';

  @override
  String get epubLockUnevenRows =>
      'un tabel ale cărui rânduri au un număr diferit de celule';

  @override
  String get epubLockSvg => 'un desen vectorial';

  @override
  String get epubLockFormula => 'o formulă';

  @override
  String get epubLockForeign =>
      'conține un element pe care textul nu îl poate păstra';

  @override
  String get epubLockMissingPicture => 'o imagine pe care cartea nu o are';

  @override
  String get epubLockCode => 'cod';

  @override
  String get epubLockTerm => 'un termen dintr-o listă de definiții';

  @override
  String get epubLockCallout => 'o casetă evidențiată sau o diagramă';

  @override
  String get epubLockTextAfterList => 'cuvinte după o listă imbricată';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'un bloc HTML';

  @override
  String get epubLockLinkDefinition => 'o definiție de link';

  @override
  String get epubLockColumns => 'coloane';

  @override
  String get epubLockAppBlock => 'un bloc pe care o carte nu îl poate conține';

  @override
  String get epubLockContents => 'cuprinsul cărții';

  @override
  String epubFailNotStorable(String what) =>
      'O carte nu poate stoca asta: $what.';

  @override
  String get epubFailNoteAdded =>
      'O notă de subsol nu poate fi adăugată: notele de subsol ale unui '
      'capitol aparțin cărții.';

  @override
  String get epubFailNoteStillCited =>
      'Textul unei note de subsol a fost scos, deși capitolul o citează încă.';

  @override
  String get epubFailDanglingNote =>
      'Există o referință la o notă de subsol care nu există.';

  @override
  String get epubFailTableColumns =>
      'Coloanele unui tabel nu pot fi adăugate sau scoase.';

  @override
  String get epubFailTableAlignment =>
      'Coloanelor unui tabel nu li se poate da o aliniere.';

  @override
  String get epubFailTaskBox =>
      'O casetă de bifat nu poate fi adăugată la un element de listă sau '
      'scoasă de pe el.';

  @override
  String get epubFailKindChange => 'Un bloc nu poate deveni acest fel de bloc.';

  @override
  String get epubFailNoPlace => 'În capitol nu există loc pentru acest bloc.';

  @override
  String get epubFailFormatting =>
      'Formatarea acestui paragraf nu poate fi schimbată.';

  @override
  String get epubFailRunsMerge =>
      'Scoaterea lui ar uni într-un singur paragraf textul de o parte și de '
      'alta.';

  @override
  String get epubFailItemShape =>
      'Un element de listă sau o notă de subsol poate conține un singur bloc.';

  @override
  String get epubFailEmptyChapter => 'Capitolul ar rămâne fără text.';

  @override
  String get epubFailUnreadable =>
      'Un bloc al cărții nu a putut fi citit în siguranță.';

  @override
  String get epubFailMismatch =>
      'Capitolul nu ar putea fi citit înapoi așa cum a fost scris.';

  @override
  String get epubFailMalformed => 'Capitolul nu ar fi bine format.';

  @override
  String get epubEditElsewhere => 'Această carte este editată în alt loc.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 paragraf modificat în „$book”'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de paragrafe modificate în „$book”'
      : '$count paragrafe modificate în „$book”';

  @override
  String get epubReviewWorking => 'Se citesc modificările tale…';

  @override
  String get epubReviewKindChanged => 'Modificat';

  @override
  String get epubReviewKindReformatted => 'Formatare modificată';

  @override
  String get epubReviewKindAdded => 'Adăugat';

  @override
  String get epubReviewKindRemoved => 'Eliminat';

  @override
  String get epubReviewKindMoved => 'Mutat';

  @override
  String get epubReviewBefore => 'Înainte';

  @override
  String get epubReviewAfter => 'După';

  @override
  String get epubReviewUndo => 'Anulează această modificare';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 marcaj din notele tale este actualizat'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de marcaje din notele tale sunt actualizate'
      : '$count marcaje din notele tale sunt actualizate';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 marcaj rămâne în nota lui, fără loc în carte'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de marcaje rămân în notele lor, fără loc în carte'
      : '$count marcaje rămân în notele lor, fără loc în carte';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 evidențiere urmează textul'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de evidențieri urmează textul'
      : '$count evidențieri urmează textul';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 adnotare urmează textul'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de adnotări urmează textul'
      : '$count adnotări urmează textul';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 semn de carte urmează textul'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de semne de carte urmează textul'
      : '$count semne de carte urmează textul';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 link către această carte este actualizat'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de linkuri către această carte sunt actualizate'
      : '$count linkuri către această carte sunt actualizate';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 pasaj nu mai are loc în carte. Evidențierea lui rămâne în notă.'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de pasaje nu mai au loc în carte. Evidențierile lor rămân în '
            'note.'
      : '$count pasaje nu mai au loc în carte. Evidențierile lor rămân în '
            'note.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: „$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citat pe care l-ai modificat în note este lăsat așa cum este.'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de citate pe care le-ai modificat în note sunt lăsate așa cum '
            'sunt.'
      : '$count citate pe care le-ai modificat în note sunt lăsate așa cum '
            'sunt.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 notă nu a putut fi citită. Se încearcă din nou la salvare.'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de note nu au putut fi citite. Se încearcă din nou la salvare.'
      : '$count note nu au putut fi citite. Se încearcă din nou la salvare.';

  @override
  String get epubReviewTrash =>
      'Cartea așa cum era ajunge în coș, de unde o poți restaura.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sincronizarea va trimite din nou tot fișierul ($size).';

  @override
  String get epubReviewNoTrash =>
      'Coșul este dezactivat: nu există cale de întoarcere la cartea așa cum '
      'era.';

  @override
  String get epubReviewNoTrashConfirm => 'Salvează fără cale de întoarcere';

  @override
  String get epubReviewCannot => 'Acest paragraf nu poate fi scris';

  @override
  String get epubReviewGoTo => 'Mergi la paragraf';

  @override
  String get epubReviewSave => 'Salvează în carte';

  @override
  String get epubReviewDiscardAll => 'Renunță la toate';

  @override
  String get epubReviewKeepWriting => 'Continuă să scrii';

  @override
  String get epubCoverMenu => 'Setează coperta…';

  @override
  String get epubCoverTitle => 'Setează coperta';

  @override
  String get epubCoverCurrent => 'Coperta actuală';

  @override
  String get epubCoverNew => 'Coperta nouă';

  @override
  String get epubCoverChoose => 'Alege o imagine…';

  @override
  String get epubCoverFromLibrary => 'Din bibliotecă…';

  @override
  String get epubCoverPaste => 'Lipește o imagine';

  @override
  String get epubCoverLink => 'Adresa unei imagini';

  @override
  String get epubCoverClipboardEmpty => 'Nu există nicio imagine în clipboard.';

  @override
  String get epubCoverNotAPicture =>
      'Aceasta nu este o imagine pe care Niman o poate citi.';

  @override
  String get epubCoverTooLarge => 'Această imagine este prea mare.';

  @override
  String get epubRewriteUnsaved =>
      'Cartea este în curs de editare sau are modificări nesalvate. '
      'Salvează-le sau renunță la ele, apoi încearcă din nou.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Între timp, cartea s-a schimbat pe disc și nu s-a scris nimic. Încearcă '
      'din nou.';

  @override
  String get epubCoverSet => 'Coperta a fost setată.';

  @override
  String get epubCoverSetTrash =>
      'Coperta a fost setată. Cartea așa cum era este în coș.';

  @override
  String get epubDetailsMenu => 'Editează detaliile…';

  @override
  String get epubDetailsTitle => 'Editează detaliile';

  @override
  String get epubDetailsTitleMissing => 'O carte are nevoie de un titlu.';

  @override
  String get epubDetailsAddAuthor => 'Adaugă autor';

  @override
  String get epubDetailsSortedAs => 'Ordonat ca';

  @override
  String get epubDetailsNumber => 'Număr';

  @override
  String get epubDetailsNumberWrong => 'Scrie un număr, de exemplu 3 sau 2.5.';

  @override
  String get epubDetailsYear => 'An';

  @override
  String get epubDetailsYearWrong => 'Scrie anul în cifre, de exemplu 1923.';

  @override
  String get epubDetailsPublisher => 'Editură';

  @override
  String get epubDetailsLanguageWrong =>
      'Scrie un cod de limbă, de exemplu ro, en sau pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identificator: $id';

  @override
  String get epubDetailsSubjects => 'Subiecte';

  @override
  String get epubDetailsAddSubject => 'Adaugă un subiect';

  @override
  String get epubDetailsDescriptionNote =>
      'Această descriere are formatare, care se pierde dacă o modifici.';

  @override
  String get epubDetailsSavedTrash =>
      'Salvat în carte. Cartea așa cum era este în coș.';

  @override
  String get epubContentsDamaged =>
      'Cuprinsul acestei cărți este într-un fișier cu erori și nu poate fi '
      'editat.';

  @override
  String get epubContentsEdit => 'Editează cuprinsul';

  @override
  String get epubContentsNone => 'Această carte nu are cuprins.';

  @override
  String get epubContentsAddHere => 'Adaugă o intrare aici';

  @override
  String get epubContentsFind => 'Găsește titlurile în text';

  @override
  String get epubContentsNoHeadings =>
      'Textul nu are titluri care să nu fie deja în cuprins.';

  @override
  String get epubContentsNote =>
      'Eliminarea unei intrări nu elimină capitolul: textul, evidențierile '
      'și linkurile rămân unde sunt.';

  @override
  String get epubContentsNotShown =>
      'Nu apare la citire: nu are titlu sau nu are ce deschide.';

  @override
  String get epubContentsFromText => 'Din text';

  @override
  String get epubContentsDiffers =>
      'Această carte are două cuprinsuri, pentru cititoare noi și pentru '
      'cele vechi, iar ele nu spun același lucru. După salvare, da.';

  @override
  String get epubContentsOnlyStart =>
      'În acest capitol nu se poate marca nimic, așa că intrarea se deschide '
      'la începutul lui.';

  @override
  String get epubContentsEmpty =>
      'Un cuprins are nevoie de cel puțin o intrare.';

  @override
  String epubContentsLevel(int level) => 'Nivelul $level';

  @override
  String get shelfDescriptionMore => 'Arată mai mult';

  @override
  String get shelfDescriptionLess => 'Arată mai puțin';

  @override
  String get epubReviewUnplacedNote => 'Neplasat: rămâne în ciorna ta';

  @override
  String get epubReviewEmpty => 'Nu e nimic de salvat.';

  @override
  String get epubReviewBroken => 'Modificările nu au putut fi examinate.';

  @override
  String get epubReviewBrokenChanged =>
      'Cartea s-a schimbat pe disc. Întoarce-te în editor: cartea va fi '
      'citită din nou.';

  @override
  String get epubSaving => 'Se salvează…';

  @override
  String get epubSaved => 'Salvat în carte.';

  @override
  String get epubSaveChanged =>
      'Cartea s-a schimbat pe disc cât ai scris. Modificările tale au fost '
      'aplicate pe noul text: verifică-le și salvează din nou.';

  @override
  String get epubSaveUnverified =>
      'Cartea nouă nu s-a potrivit cu cea veche, așa că nu s-a schimbat nimic.';

  @override
  String get epubSaveRefused =>
      'Această carte nu mai poate fi editată, așa că nu s-a schimbat nimic.';

  @override
  String get epubSaveUnwritable =>
      'Cartea nu a putut fi scrisă: nu este loc sau permisiune. Nu s-a '
      'schimbat nimic.';

  @override
  String get epubSaveStale =>
      'Textul s-a schimbat în timp ce modificările erau verificate. '
      'Verifică-le și salvează din nou.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Cartea este salvată, dar 1 notă nu a putut fi actualizată.'
      : count % 100 >= 20 || count % 100 == 0
      ? 'Cartea este salvată, dar $count de note nu au putut fi actualizate.'
      : 'Cartea este salvată, dar $count note nu au putut fi actualizate.';

  @override
  String get epubSaveTryAgain => 'Încearcă din nou';

  @override
  String get epubSaveUnexpected =>
      'Cartea nu a putut fi salvată. Nu s-a schimbat nimic; detaliile sunt în '
      'jurnal.';

  @override
  String get epubShowControlsHint => 'Arată comenzile';
  @override
  String get epubStatusClockTitle => 'Ora pe tot ecranul';
  @override
  String get epubStatusBatteryTitle => 'Bateria pe tot ecranul';
  @override
  String get epubStatusSubtitle => 'Când citești o carte pe tot ecranul';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Citește cu voce tare';
  @override
  String get readAloudFromHere => 'Citește cu voce tare de aici';
  @override
  String get readAloudStop => 'Oprește citirea';
  @override
  String get readAloudPrevious => 'Paragraful anterior';
  @override
  String get readAloudNext => 'Paragraful următor';
  @override
  String get readAloudPause => 'Pauză';
  @override
  String get readAloudResume => 'Reia';
  @override
  String readAloudSpeed(String speed) => 'Viteză $speed';
  @override
  String get readAloudSpeedTitle => 'Viteză';
  @override
  String get readAloudVoice => 'Voce';
  @override
  String get readAloudVoiceTitle => 'Voce și viteză';
  @override
  String readAloudVoiceNumber(int n) => 'Vocea $n';
  @override
  String get readAloudDefault => 'Voce implicită';
  @override
  String get readAloudLanguage => 'Limbă';
  @override
  String get readAloudFromBook => 'din carte';
  @override
  String get readAloudOnDevice => 'pe dispozitiv';
  @override
  String get readAloudNeedsNetwork => 'necesită rețea';
  @override
  String readAloudListen(String voice) => 'Ascultă: $voice';
  @override
  String get readAloudSettings =>
      'Setări pentru transformarea textului în vorbire';
  @override
  String get readAloudBackToVoice => 'Înapoi la voce';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · paragraful $paragraph din $paragraphs';
  @override
  String get readAloudPaused => 'În pauză';
  @override
  String get readAloudDeviceVoice => 'vocea dispozitivului';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Nicio voce pentru $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Această carte este în $language, dar dispozitivul nu are o voce pentru '
      'această limbă. Poți instala una din setările de transformare a textului '
      'în vorbire ale sistemului sau o poți citi cu vocea implicită.';
  @override
  String get readAloudUseDefault => 'Folosește vocea implicită';
  @override
  String get readAloudInstallVoice => 'Instalează o voce';
  @override
  String get readAloudSample => 'Așa citește această voce.';
  @override
  String get readAloudChannel => 'Citire cu voce tare';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formatul linkului';
  @override
  String get linkTypeSubtitle => 'Ce inserează butonul de link în editor';
  @override
  String get linkTypeWikilink => 'Link wiki';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Actualizează linkurile după redenumire sau mutare';
  @override
  String get linkUpdateSubtitle =>
      'Ce se întâmplă cu linkurile către o notă sau un dosar redenumit ori '
      'mutat';
  @override
  String get linkUpdateAutomatic => 'Automat';
  @override
  String get linkUpdateAsk => 'Întreabă de fiecare dată';
  @override
  String get linkUpdateNever => 'Niciodată';
  @override
  String get linkUpdateAskTitle => 'Actualizezi linkurile?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Note care trimit la ce a fost mutat: $notes. Actualizezi linkurile lor?';
  @override
  String get linkUpdateConfirm => 'Actualizează';
  @override
  String get linkUpdateKeep => 'Lasă-le neschimbate';
  @override
  String get newItemLocationTitle => 'Notele și dosarele noi merg în';
  @override
  String get newItemLocationRoot => 'Rădăcina bibliotecii';
  @override
  String get newItemLocationOpenNote => 'Dosarul notei deschise';
  @override
  String get indentWidthTitle => 'Lățimea indentării';
  @override
  String get indentWidthSubtitle =>
      'Spațiile adăugate pe fiecare nivel de indentare în editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Limba';
  @override
  String get languageSubtitle => 'Limba propriului text al aplicației';
  @override
  String get languageSystem => 'Sistem';
  @override
  String get weekStartTitle => 'Prima zi a săptămânii';
  @override
  String get weekStartSubtitle =>
      'Ziua cu care calendarele încep săptămâna. Implicit cea a sistemului; o '
      'zi aleasă aici se aplică pe fiecare dispozitiv al bibliotecii.';
  @override
  String get weekStartSystem => 'Sistem';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Adaugă un element';
  @override
  String get listAddTooltip => 'Adaugă un element';
  @override
  String get listEmpty => 'Niciun element încă';
  @override
  String get listDragHandleLabel => 'Schimbă ordinea elementului';
  @override
  String get shoppingListName => 'Listă de cumpărături';
  @override
  String get checklistName => 'Listă de verificare';
  @override
  String get shoppingQuantityLabel => 'Cantitate';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Nicio înregistrare încă';
  @override
  String get audioRecord => 'Înregistrează';
  @override
  String get audioStop => 'Oprește';
  @override
  String get audioPlay => 'Redă';
  @override
  String get audioDelete => 'Șterge înregistrarea';
  @override
  String get audioImport => 'Importă un fișier audio';
  @override
  String get audioRecording => 'Se înregistrează…';
  @override
  String get audioPermissionDenied =>
      'Permisiunea pentru microfon a fost refuzată — este necesară pentru '
      'înregistrare.';
  @override
  String get newAudioNoteTitle => 'Notă vocală nouă';
  @override
  String get newAudioNoteDefault => 'Înregistrarea mea';
  @override
  String get showAudioTooltip => 'Afișează înregistrările';
  @override
  String get audioMessageHint => 'Scrie o notă…';
  @override
  String get audioSend => 'Trimite';
  @override
  String get audioRename => 'Redenumește înregistrarea';
  @override
  String get audioDescriptionHint => 'Descrie această înregistrare…';
  @override
  String get audioEditDescription => 'Editează descrierea';
  @override
  String get audioCopyDescription => 'Copiază descrierea';
  @override
  String get audioDescriptionCopied => 'Descriere copiată';
  @override
  String get audioDeleteNote => 'Șterge nota';
  @override
  String get audioEditNote => 'Editează nota';
  @override
  String get audioPause => 'Pauză';
  @override
  String get audioSpeed => 'Viteza de redare';
  @override
  String get audioEditTitle => 'Editează titlul';
  @override
  String get audioTitleHint => 'Titlul acestei înregistrări…';
  @override
  String audioUntitled(int n) => 'Înregistrarea $n';
  @override
  String get audioMoreActions => 'Mai multe acțiuni';
  @override
  String get audioDiscardRecording => 'Renunță la înregistrare';
  @override
  String get audioPauseRecording => 'Întrerupe înregistrarea';
  @override
  String get audioResumeRecording => 'Reia înregistrarea';
  @override
  String get audioRecordingPaused => 'În pauză';
  @override
  String get audioSavingRecording => 'Se salvează…';

  @override
  String get audioSlideUpToLock => 'Glisează în sus pentru a bloca';
  @override
  String get audioPlayFailed => 'Audio-ul nu a putut fi redat';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Notă rapidă';
  @override
  String get trayOpen => 'Deschide Niman';
  @override
  String get trayQuit => 'Ieși';
  @override
  String get closeToTrayTitle => 'Închide în zona de notificare';
  @override
  String get closeToTraySubtitle =>
      '× al ferestrei ascunde Niman și îl lasă pornit, așa că mementourile '
      'vin în continuare. Se iese din meniul pictogramei.';
  @override
  String get shortcutNewTodo => 'Sarcină nouă';
  @override
  String get shortcutNewNote => 'Notă nouă';
  @override
  String get shortcutNewList => 'Listă nouă';
  @override
  String get shortcutNewAudio => 'Notă vocală nouă';
  @override
  String get shortcutToggleSidebar => 'Afișează sau ascunde filtrul';
  @override
  String get shortcutCloseTab => 'Închide nota curentă';
  @override
  String get shortcutReopenTab => 'Redeschide fila închisă';
  @override
  String get shortcutNextTab => 'Nota deschisă următoare';
  @override
  String get shortcutPreviousTab => 'Nota deschisă anterioară';
  @override
  String get shortcutNoteBack => 'Înapoi';
  @override
  String get shortcutNoteForward => 'Înainte';
  @override
  String get shortcutEditorSection => 'În editor';
  @override
  String get shortcutFormatSection => 'Formatare';
  @override
  String get shortcutCursorSection => 'Cursor și selecție';
  @override
  String get cursorWordLeft => 'Cuvânt la stânga';
  @override
  String get cursorWordRight => 'Cuvânt la dreapta';
  @override
  String get cursorRowStart => 'Începutul rândului afișat';
  @override
  String get cursorRowEnd => 'Sfârșitul rândului afișat';
  @override
  String get cursorLineStart => 'Începutul liniei';
  @override
  String get cursorLineEnd => 'Sfârșitul liniei';
  @override
  String get cursorNoteStart => 'Începutul notei';
  @override
  String get cursorNoteEnd => 'Sfârșitul notei';
  @override
  String get cursorParagraphUp => 'Paragraful anterior';
  @override
  String get cursorParagraphDown => 'Paragraful următor';
  @override
  String get cursorPageUp => 'Pagină în sus';
  @override
  String get cursorPageDown => 'Pagină în jos';
  @override
  String get cursorDeleteWordBefore => 'Șterge cuvântul dinainte';
  @override
  String get cursorDeleteWordAfter => 'Șterge cuvântul de după';
  @override
  String get cursorDeleteToLineStart => 'Șterge până la începutul liniei';
  @override
  String get cursorDeleteToLineEnd => 'Șterge până la sfârșitul liniei';
  @override
  String cursorSelect(String what) => 'Selectează: $what';
  @override
  String get shortcutFind => 'Caută';
  @override
  String get shortcutReplace => 'Caută și înlocuiește';
  @override
  String get shortcutSavingNote =>
      'Modificările se salvează automat, deci nu există scurtătură pentru '
      'salvare.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Se încarcă…';
  @override
  String get noteStatusSaving => 'Se salvează…';
  @override
  String get noteStatusUnsaved => 'Nesalvat';
  @override
  String get noteStatusSaved => 'Salvat';
  @override
  String get noteStatusError => 'Eroare';
  @override
  String get noteStatusSaveFailed => 'Nesalvată · încearcă din nou';
  @override
  String get noteSaveFailedSnack =>
      'Nota nu a putut fi salvată. Niman va încerca din nou.';
  @override
  String get noteStatusGone => 'Nu este pe disc · salvează din nou';
  @override
  String get noteGoneSnack =>
      'Această notă nu mai este pe disc. Textul ei este păstrat aici – '
      'atingeți starea pentru a o salva din nou.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Nu s-a putut salva „$name”. Textul ei este păstrat în memorie.';
  @override
  String get noteChangedOnDisk =>
      'Un alt program a modificat această notă. Acea versiune este păstrată '
      'în istoric.';
  @override
  String get noteNotText =>
      'Acest fișier nu este o notă text, așa că Niman nu îl poate afișa aici.';
  @override
  String get noteReadAsWindows1252 =>
      'Acest fișier nu este UTF-8, așa că a fost citit ca Windows-1252. La '
      'salvare va fi scris ca UTF-8.';
  @override
  String get noteLoadFailed => 'Această notă nu a putut fi deschisă.';
  @override
  String get noteLoadMissing => 'Fișierul acestei note nu mai este pe disc.';
  @override
  String get noteLoadDenied =>
      'Niman nu are permisiunea de a citi această notă.';
  @override
  String get noteLoadLocked =>
      'Un alt program folosește această notă. Încearcă din nou peste un '
      'moment.';
  @override
  String wordCount(int count) => count == 1
      ? '1 cuvânt'
      : count % 100 >= 20 || count % 100 == 0
      ? '$count de cuvinte'
      : '$count cuvinte';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Obiectiv de cuvinte: $count / $goal';
  @override
  String get outlineTooltip => 'Structură';
  @override
  String get outlineNoHeadings => 'Niciun titlu';
  @override
  String get outlineNoTitle => '(fără titlu)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Îngroșat';
  @override
  String get toolbarItalic => 'Cursiv';
  @override
  String get toolbarStrikethrough => 'Tăiat';

  @override
  String get toolbarHighlight => 'Evidențiat';
  @override
  String get toolbarSuperscript => 'Indice sus';
  @override
  String get toolbarUnderline => 'Subliniat';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Bloc de cod';
  @override
  String get toolbarImage => 'Inserează imagine';
  @override
  String get toolbarTable => 'Tabel';

  @override
  String get toolbarColumns => 'Coloane';

  @override
  String get columnsLeft => 'Coloana din stânga';

  @override
  String get columnsRight => 'Coloana din dreapta';
  @override
  String get tableRow => 'Rând';
  @override
  String get tableColumn => 'Coloană';
  @override
  String get tableAddRowAbove => 'Inserează rând deasupra';
  @override
  String get tableAddRowBelow => 'Inserează rând dedesubt';
  @override
  String get tableMoveRowUp => 'Mută rândul în sus';
  @override
  String get tableMoveRowDown => 'Mută rândul în jos';
  @override
  String get tableDuplicateRow => 'Duplică rândul';
  @override
  String get tableDeleteRow => 'Șterge rândul';
  @override
  String get tableAddColumnLeft => 'Inserează coloană la stânga';
  @override
  String get tableAddColumnRight => 'Inserează coloană la dreapta';
  @override
  String get tableMoveColumnLeft => 'Mută coloana la stânga';
  @override
  String get tableMoveColumnRight => 'Mută coloana la dreapta';
  @override
  String get tableAlignLeft => 'Aliniază la stânga';
  @override
  String get tableAlignCenter => 'Centrează';
  @override
  String get tableAlignRight => 'Aliniază la dreapta';
  @override
  String get tableDuplicateColumn => 'Duplică coloana';
  @override
  String get tableDeleteColumn => 'Șterge coloana';
  @override
  String get tableSortAscending => 'Sortează după coloană (A → Z)';
  @override
  String get tableSortDescending => 'Sortează după coloană (Z → A)';
  @override
  String get tableAddRow => 'Adaugă rând';
  @override
  String get tableAddColumn => 'Adaugă coloană';
  @override
  String get cheatsheetTitle => 'Fițuică Markdown';
  @override
  String get cheatsheetCopy => 'Copiază';
  @override
  String get cheatsheetCopied => 'Copiat';
  @override
  String get copyCode => 'Copiază codul';
  @override
  String get codeCopied => 'Cod copiat';
  @override
  String get cheatsheetInsert => 'Inserează în notă';
  @override
  String get cheatHeadings => 'Titluri';
  @override
  String get cheatEmphasis => 'Aldin, cursiv, tăiat';
  @override
  String get cheatHtmlFormats => 'Subliniat, exponent, indice';
  @override
  String get cheatLists => 'Liste';
  @override
  String get cheatChecklists => 'Liste de verificare';
  @override
  String get cheatQuotes => 'Citate';

  @override
  String get cheatCallouts => 'Casete evidențiate';
  @override
  String get cheatLinks => 'Linkuri';
  @override
  String get cheatWikilinks => 'Linkuri către note';
  @override
  String get cheatEmbeds => 'Imagini și încorporări';
  @override
  String get cheatTags => 'Etichete';
  @override
  String get cheatInlineCode => 'Cod într-o propoziție';
  @override
  String get cheatCodeBlocks => 'Blocuri de cod';
  @override
  String get cheatMath => 'Matematică';
  @override
  String get cheatTables => 'Tabele';

  @override
  String get cheatColumns => 'Coloane';
  @override
  String get cheatFootnotes => 'Note de subsol';
  @override
  String get cheatRule => 'Linie orizontală';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadate EPUB';
  @override
  String get cheatTemplates => 'Substituenți de șabloane';
  @override
  String get menuAddLink => 'Adaugă link';
  @override
  String get menuAddExternalLink => 'Adaugă link extern';
  @override
  String get menuOpenLink => 'Deschide linkul';
  @override
  String get menuCopyLink => 'Copiază linkul';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Paragraf';
  @override
  String get menuInsert => 'Inserează';
  @override
  String get menuBody => 'Text normal';
  @override
  String get formatSubscript => 'Indice';
  @override
  String get formatInlineCode => 'Cod';
  @override
  String get insertFootnote => 'Notă de subsol';
  @override
  String get insertCallout => 'Casetă evidențiată';
  @override
  String get insertRule => 'Linie orizontală';
  @override
  String get insertCodeBlock => 'Bloc de cod';
  @override
  String get insertMathBlock => 'Bloc matematic';
  @override
  String get menuHeadingWord => 'Titlu';
  @override
  String get toolbarHeading => 'Titlu';
  @override
  String get toolbarList => 'Listă';
  @override
  String get toolbarOrderedList => 'Listă numerotată';
  @override
  String get toolbarChecklist => 'Listă de verificare';
  @override
  String get toolbarQuote => 'Citat';
  @override
  String get toolbarIndent => 'Indentare';
  @override
  String get toolbarOutdent => 'Scoate indentarea';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Instrumente';
  @override
  String get formatPanelOpen => 'Panou de formatare';
  @override
  String get toolbarInlineMath => 'Formulă în linie';
  @override
  String get toolbarEmbedNote => 'Încorporează o notă';
  @override
  String get formatPanelBack => 'Înapoi la tastatură';
  @override
  String get formatPanelBody => 'Text';
  @override
  String get formatPanelImage => 'Imagine';
  @override
  String get formatPanelNoImage =>
      'În afara unei biblioteci nu există unde să fie copiată imaginea';
  @override
  String get editorToolsTitle => 'Instrumentele editorului';
  @override
  String get toolCountListTitle => 'Numără o listă';
  @override
  String get toolCountListSubtitle =>
      'Adună ce enumeră rândurile, ca listă de bifat';
  @override
  String get toolCountListNeedsList =>
      'Această notiță nu are nicio listă de numărat';
  @override
  String get tallySourceLabel => 'Listă';
  @override
  String get tallyCutLabel => 'Citește fiecare rând ca';
  @override
  String get tallyCutDash => 'Nume - valori';
  @override
  String get tallyCutColon => 'Nume: valori';
  @override
  String get tallyCutCommas => 'Valori separate prin virgulă';
  @override
  String get tallyCutWhole => 'Tot rândul, ca o singură valoare';
  @override
  String get tallySortLabel => 'Ordine';
  @override
  String get tallySortCount => 'Cele mai multe întâi';
  @override
  String get tallySortAlphabetical => 'Alfabetic';
  @override
  String get tallySortFirstSeen => 'În ordinea listei';
  @override
  String get tallyInsert => 'Inserează';
  @override
  String get tallyUpdate => 'Actualizează';
  @override
  String get tallyNothingToCount => 'Aici nu e nimic de numărat';
  @override
  String get headingDialogTitle => 'Nivelul titlului';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Bara de unelte a editorului';
  @override
  String get toolbarSettingsHint =>
      'Trage pentru a schimba ordinea; ochiul arată sau ascunde un buton.';
  @override
  String get toolbarShowButton => 'Arată';
  @override
  String get toolbarHideButton => 'Ascunde';
  @override
  String get toolbarResetOrder => 'Restaurează implicitul';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Afișează previzualizarea';
  @override
  String get showEditorTooltip => 'Afișează editorul';
  @override
  String get noteModeEdit => 'Editare';
  @override
  String get noteModeRead => 'Citire';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Caută în note';
  @override
  String get searchModeWords => 'Cuvinte';
  @override
  String get searchModeContains => 'Conține';
  @override
  String get searchEmptyHint =>
      'Scrie pentru a căuta în bibliotecă. Adaugă filtre precum #etichetă, '
      'in:dosar sau status:draft; butonul ? arată sintaxa';
  @override
  String get searchTooShortHint => 'Scrie cel puțin 2 caractere';
  @override
  String get searchBooksTitle => 'Caută în PDF-uri și cărți';
  @override
  String get searchBooksSubtitle =>
      'Citește în fundal textul PDF-urilor și EPUB-urilor din '
      'bibliotecă, pentru ca și căutarea să îl poată găsi. Durează de '
      'la minute la ore, iar cuvintele sunt păstrate într-un fișier '
      'doar pe acest dispozitiv.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Cărți citite: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nu au putut fi citite: $count';
  @override
  String get searchBooksNone => 'Niciun PDF sau EPUB în bibliotecă';
  @override
  String get searchNoMatches => 'Niciun rezultat';
  @override
  String get searchLoadMore => 'Afișează mai multe';
  @override
  String get searchFiltersTooltip => 'Filtre';
  @override
  String get searchFilterTag => 'Etichetă';
  @override
  String get searchFilterFolder => 'Dosar';
  @override
  String get searchFilterModifiedSince => 'Modificată de la';
  @override
  String get searchFilterModifiedBefore => 'Modificată înainte de';
  @override
  String get searchFilterCreatedSince => 'Creată de la';
  @override
  String get searchFilterCreatedBefore => 'Creată înainte de';
  @override
  String get searchFilterHasLinks => 'Are legături';
  @override
  String get searchFilterHasTasks => 'Are sarcini deschise';
  @override
  String get searchFilterType => 'Tip de notă';
  @override
  String get searchFilterLinksTo => 'Face legătură la';
  @override
  String get searchOrderRelevance => 'Relevanță';
  @override
  String get searchHelpTitle => 'Sintaxa căutării';
  @override
  String get searchHelpWords =>
      'Ambele cuvinte; ultimul și ca început de cuvânt';
  @override
  String get searchHelpPhrase => 'Fraza exactă';
  @override
  String get searchHelpNot => 'Fără cuvântul';
  @override
  String get searchHelpOr => 'Unul sau celălalt (OR cu majuscule)';
  @override
  String get searchHelpTag => 'Are eticheta';
  @override
  String get searchHelpField => 'Câmp frontmatter (merge și status = draft)';
  @override
  String get searchHelpFolder => 'În dosar';
  @override
  String get searchHelpDates =>
      'Modificată sau creată: un an, o lună sau o zi, cu > < >= <=';
  @override
  String get searchHelpCompare =>
      'note după numărul sau data dintr-o proprietate, și 18..30';
  @override
  String get searchHelpSort =>
      'în ordinea unei proprietăți; cu minus, întâi cele mai mari';
  @override
  String get searchHelpLinks => 'Are o legătură la altă notă';
  @override
  String get searchHelpType => 'Note de acel tip';
  @override
  String get searchHelpLinksTo => 'Note care fac legătură la notă';
  @override
  String get searchHelpNotes =>
      'OR leagă două cuvinte sau două filtre; între un cuvânt și un filtru '
      'este doar cuvântul OR.';
  @override
  String get searchInFolderAction => 'Caută în acest dosar';
  @override
  String get searchRecentTitle => 'Căutări recente';
  @override
  String get searchSavedTitle => 'Căutări salvate';
  @override
  String get searchRemoveRecent => 'Elimină din căutările recente';
  @override
  String get searchSaveQuery => 'Salvează această căutare';
  @override
  String get searchUnsaveQuery => 'Elimină din căutările salvate';
  @override
  String get searchSavedMoveToTop => 'Mută în partea de sus';
  @override
  String get searchStop => 'Oprește';
  @override
  String searchScanning(int scanned, int total) =>
      'Căutare… $scanned din $total notițe';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Primele $shown din $total';
  @override
  String searchTasksAndEvents(int count) => 'Sarcini și evenimente · $count';
  @override
  String searchInBooks(int count) => 'În cărți · $count';
  @override
  String searchBookPage(String page) => 'Pagina $page';
  @override
  String searchNotes(int count) => 'Note · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 potrivire' : '$count potriviri';
  @override
  String searchMatchesAtLeast(int count) => '$count+ potriviri';
  @override
  String get searchMatchesFurther => 'Potriviri mai departe';
  @override
  String get searchLookingInIndex => 'Se caută în cuvintele indexului…';
  @override
  String get searchInsideWords =>
      'Nu s-au găsit cuvinte întregi — se afișează '
      'potriviri din interiorul cuvintelor';
  @override
  String get searchNoWholeWords => 'Nu s-au găsit cuvinte întregi';
  @override
  String get searchInsideWordsScan =>
      'Caută în interiorul cuvintelor (citește toate notițele)';
  @override
  String searchDidYouMean(String text) => 'Ați vrut să spuneți $text?';
  @override
  String searchGoal(String scope) => 'Obiectiv $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Înlocuiește…';
  @override
  String get replaceInNoteAction => 'Înlocuiește în această notă…';
  @override
  String get replaceInThisNote => 'Înlocuiește în această notă';
  @override
  String get replaceWithLabel => 'Înlocuiește cu';
  @override
  String get replaceCaseSensitive => 'Distinge majusculele de minuscule';
  @override
  String get replaceWholeWordsHint =>
      'se înlocuiesc doar potrivirile exacte de cuvinte întregi';
  @override
  String get replaceConfirm => 'Înlocuiește';
  @override
  String get replaceCancel => 'Închide';
  @override
  String get replaceUnavailable => 'Înlocuirea nu este disponibilă acum';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'se înlocuiește fiecare apariție a textului, chiar și în interiorul '
      'cuvintelor';
  @override
  String get replaceRegexHint =>
      r'expresia este citită rând cu rând; $1 inserează un grup';
  @override
  String replaceRegexInvalid(String message) => 'Expresie nevalidă: $message';

  @override
  String get replaceRegexEmpty =>
      'Expresia poate să nu se potrivească cu niciun text și ar înlocui peste '
      'tot: fă-o să se potrivească cu un text';
  @override
  String replaceScopeCapped(int count) =>
      'în primele $count note găsite: previzualizarea se oprește acolo, '
      'înlocuirea ajunge la fiecare notă';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Caută în notă';
  @override
  String get editorFindHint => 'Caută';
  @override
  String get editorReplaceHint => 'Înlocuiește';
  @override
  String get editorFindCaseTooltip => 'Distinge majusculele de minuscule';
  @override
  String get editorFindWholeWordTooltip => 'Cuvinte întregi';
  @override
  String get editorFindRegexTooltip => 'Expresie regulată';
  @override
  String get editorFindInSelectionTooltip => 'În selecție';
  @override
  String get editorFindPreserveCaseTooltip => 'Păstrează majusculele';
  @override
  String get editorFindInvalidPattern => 'Model nevalid';
  @override
  String get editorFindPreviousTooltip => 'Potrivirea anterioară';
  @override
  String get editorFindNextTooltip => 'Potrivirea următoare';
  @override
  String get editorFindCloseTooltip => 'Închide căutarea';
  @override
  String get readerFindListTooltip => 'Toate potrivirile';
  @override
  String get readerContentsFilter => 'Filtrează titlurile';
  @override
  String get editorFindReplaceModeTooltip => 'Modul de înlocuire';
  @override
  String get editorReplaceOneTooltip => 'Înlocuiește această potrivire';
  @override
  String get editorReplaceAllTooltip => 'Înlocuiește toate potrivirile';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Etichete';
  @override
  String get tagsTitle => 'Etichete';
  @override
  String get tagsEmpty =>
      'Nicio etichetă încă — adaugă o #etichetă sau etichete în '
      'frontmatter';
  @override
  String get tagsBackTooltip => 'Înapoi la căutare';
  @override
  String get tagsNotesEmpty => 'Nicio notă cu această etichetă';
  @override
  String tagsNotesCapped(int limit) =>
      'Se afișează doar primele $limit — caută eticheta pentru a limita';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Redenumește eticheta';
  @override
  String get tagRenameField => 'Nume nou';
  @override
  String tagRenameCount(int notes) => 'Vor fi rescrise $notes notă/note';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag există deja: cele două etichete vor fi îmbinate';
  @override
  String get tagRenameMergeAction => 'Îmbină';
  @override
  String get tagRenameInvalid =>
      'O etichetă este făcută din litere, cifre, _ și -, cu / între părți';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Redenumită în #$tag în $notes notă/note';
  @override
  String tagRenameFailed(int failed) => ' ($failed nu au putut fi scrise)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Titlul "$from" este acum "$to": actualizezi linkurile în $notes '
      'notă/note?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings titluri au fost redenumite: actualizezi linkurile în $notes '
      'notă/note?';
  @override
  String get headingLinksUpdate => 'Actualizează linkurile';
  @override
  String headingLinksDone(int notes) =>
      'Linkuri actualizate în $notes notă/note';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Mențiuni fără link';
  @override
  String get unlinkedMentionsEmpty =>
      'Nicio altă notă nu o menționează pe aceasta fără link';
  @override
  String get unlinkedMentionsLink => 'Leagă';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Linkul nu a fost găsit';
  @override
  String get headingNotFoundTitle => 'Titlul nu a fost găsit';
  @override
  String get blockNotFoundTitle => 'Blocul nu a fost găsit';
  @override
  String get ambiguousLinkTitle => 'Mai multe note se potrivesc';
  @override
  String get linksToNoteTitle => 'Linkuri către această notă';
  @override
  String get linksToNoteEmpty => 'Nicio notă nu trimite încă aici';
  @override
  String get linksToNoteEmbed => 'încorporată';
  @override
  String get linksToNoteFurther => 'Menționată mai jos';
  @override
  String linksUpdating(int done, int total) =>
      'Se actualizează linkurile: $done din $total';
  @override
  String get openLinkFailed => 'Linkul nu a putut fi deschis';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Notița nu există';
  @override
  String missingNoteDialogBody(String path) => 'Se creează „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Finalizate';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Toate datele';
  @override
  String get todoFilter => 'Filtrează';
  @override
  String get todoNoTokens => 'Niciun token în această listă';
  @override
  String get todoEmptyOpen => 'Nicio sarcină deschisă încă';
  @override
  String get todoEmptyFiltered => 'Nicio sarcină nu se potrivește';
  @override
  String get todoTitle => 'De făcut';
  @override
  String get todoAddTooltip => 'Adaugă sarcină';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Formatul todo.txt';
  @override
  String get todoHelpTooltip => 'Informații despre format';
  @override
  String get todoHelpIntro =>
      'Sarcinile tale sunt un fișier de text obișnuit, o sarcină pe linie. '
      'Niman scrie sintaxa pentru tine, dar nu ascunde nimic: poți edita '
      'fișierul în orice editor și Niman îl citește din nou.';
  @override
  String get todoHelpFilesTitle => 'Cele două fișiere';
  @override
  String get todoHelpFilesBody =>
      'Sarcinile deschise locuiesc în todo.txt din rădăcina bibliotecii. '
      'Finalizează una și linia se mută în done.txt, astfel todo.txt '
      'rămâne scurt. O linie finalizată care ajunge din nou în todo.txt '
      'este arhivată de Niman la următoarea citire a fișierelor.';
  @override
  String get todoHelpLineTitle => 'Anatomia unei linii';
  @override
  String get todoHelpLineBody =>
      'Tot ce este înainte de descriere este opțional și trebuie să vină '
      'în această ordine:';
  @override
  String get todoHelpDoneBody =>
      'Marchează sarcina ca finalizată. Niman o adaugă când bifezi '
      'căsuța.';
  @override
  String get todoHelpPriority => '(A) până la (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritate. A este cea mai înaltă. Se afișează ca emblemă în listă.';
  @override
  String get todoHelpDatesBody =>
      'Data finalizării, apoi data creării. Cu o singură dată, este data '
      'creării, cu excepția cazului în care linia începe cu x.';
  @override
  String get todoHelpTokensTitle => 'Proiecte, contexte și etichete';
  @override
  String get todoHelpTokensBody =>
      'Întreaga descriere, un cuvânt cu oricare dintre aceste prefixe '
      'devine o etichetă care poate fi filtrată. Nimic nu este predefinit: '
      'un token există cât timp îl scrii.';
  @override
  String get todoHelpProjectBody =>
      'La ce proiect aparține sarcina, de exemplu +bucătărie sau +muncă.';
  @override
  String get todoHelpContextBody =>
      'Unde sau cum o faci, de exemplu @acasă sau @întâlniri.';
  @override
  String get todoHelpHashtagBody =>
      'O etichetă liberă pentru orice nu acoperă primele două.';
  @override
  String get todoHelpTagsTitle => 'Date și mementouri';
  @override
  String get todoHelpTagsBody =>
      'Acestea sunt etichete cheie:valoare. Niman le scrie din dialogul de '
      'sarcini și le citește oriunde apar în linie.';
  @override
  String get todoHelpDueBody =>
      'Termenul. Controlează culoarea emblemei și filtrele de date.';
  @override
  String get todoHelpRemBody =>
      'Când ar trebui trimisă notificarea, în fusul tău orar. Se declanșează '
      'când ecranul este stins și aplicația închisă.';
  @override
  String get todoHelpRemDesktop =>
      'Pe desktop, Niman trebuie să ruleze când vine ora: mementorul se '
      'arată cât timp aplicația este deschisă și nimic nu se declanșează '
      'când este închisă.';
  @override
  String get todoHelpOtherBody =>
      'Păstrat exact cum a fost scris, astfel încât etichetele din alte '
      'aplicații todo.txt să supraviețuiască unei călătorii. Niman nu '
      'acționează asupra lor, rec: included: o sarcină recurentă nu se '
      'repetă încă.';
  @override
  String get todoHelpEditTitle => 'Editare în afara Niman';
  @override
  String get todoHelpEditBody =>
      'O sarcină pe care nu o atingi se rescrie byte cu byte, inclusiv '
      'spații ciudate. Editezi o linie și Niman rescrie doar acea linie în '
      'formatul ei canonic și lasă restul fișierului intact.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Adaugă sarcină';
  @override
  String get todoEditTitle => 'Editează sarcină';
  @override
  String get todoDescriptionHint => 'Descriere';
  @override
  String get todoCancel => 'Anulează';
  @override
  String get todoSave => 'Salvează';
  @override
  String get todoEditAction => 'Editează';
  @override
  String get todoDeleteAction => 'Șterge';
  @override
  String get todoSetDue => 'Setează termenul';
  @override
  String get todoDueTomorrow => 'Mâine';
  @override
  String get todoDueNextWeek => 'Peste o săptămână';
  @override
  String get todoPickDate => 'Alege o dată…';
  @override
  String get todoQuickAddHint => 'Adaugă o sarcină — +proiect @context due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Întârziat';
  @override
  String get todoDueToday => 'Astăzi';
  @override
  String get todoDueNext7 => 'Următoarele 7 zile';
  @override
  String get todoDueNoDate => 'Fără dată';
  @override
  String get todoSectionLater => 'Mai târziu';
  @override
  String todoSectionPriority(String letter) => 'Prioritate $letter';
  @override
  String get todoSectionNoPriority => 'Fără prioritate';
  @override
  String get todoClearFilters => 'Șterge';
  @override
  String todoFilteredCount(int shown, int total) => '$shown din $total';
  @override
  String todoFilterActive(int count) => 'Filtrează · $count';
  @override
  String todoDoneOn(String date) => 'Finalizat $date';
  @override
  String get todoRowDue => 'Termen';
  @override
  String get todoRowDueToday => 'Termen astăzi';
  @override
  String get todoSortTooltip => 'Sortează';
  @override
  String get todoSortDue => 'Data termenului';
  @override
  String get todoSortPriority => 'Prioritate';
  @override
  String get todoSortCreation => 'Data creării';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Niciuna';
  @override
  String get todoMorePriorities => 'Mai multe…';
  @override
  String get todoPriorityTitle => 'Prioritate';
  @override
  String get todoNoDueDate => 'Fără termen';
  @override
  String get todoNoReminder => 'Fără mementou';
  @override
  String get todoAddProject => '+ Proiect';
  @override
  String get todoAddContext => '@ Context';
  @override
  String get todoAddHashtag => '# Etichetă';
  @override
  String get todoColumnProjects => 'Proiecte';
  @override
  String get todoColumnContexts => 'Contexte';
  @override
  String get todoColumnTags => 'Etichete';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Mementouri de sarcini';
  @override
  String get todoReminderChannelDescription =>
      'Notificări programate pentru sarcini cu oră de mementou.';
  @override
  String get todoReminderBody => 'Mementou de sarcină';
  @override
  String get todoReminderFallbackTitle => 'Mementou de sarcină';
  @override
  String get todoReminderBlocked =>
      'Notificările sunt dezactivate, deci mementourile nu se vor afișa.';
  @override
  String get todoReminderBattery =>
      'Optimizarea bateriei este activă pentru Niman. Sistemul poate '
      'suspenda aplicația și poate pierde mementouri în așteptare.';
  @override
  String get todoReminderInexact =>
      'Acest dispozitiv nu permite alarme exacte, deci un mementou poate '
      'sosi cu câteva minute mai târziu când ecranul este stins.';
  @override
  String get reminderShowTokensTitle => 'Etichete în notificările de mementou';
  @override
  String get reminderShowTokensSubtitle =>
      'Păstrează +proiect, @context și #etichetă în notificare. Dacă e '
      'dezactivat, doar textul sarcinii.';
  @override
  String get todoReminderFixAction => 'Deschide setările';
  @override
  String get todoReminderDismissAction => 'Respinge';
  @override
  String get todoReminderDue => 'Termen';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Anulează';
  @override
  String get actionDownload => 'Descarcă';
  @override
  String get actionCreate => 'Creează';
  @override
  String get actionNew => 'Nouă';
  @override
  String get actionSave => 'Salvează';
  @override
  String get actionClear => 'Golește';
  @override
  String get actionChoose => 'Alege';
  @override
  String get actionDelete => 'Șterge';
  @override
  String get actionRename => 'Redenumește';
  @override
  String get renameNameInvalid =>
      'Numele conține un caracter pe care sistemul de fișiere îl refuză.';
  @override
  String renameNameTaken(String name) => 'Acest dosar are deja „$name”.';
  @override
  String get actionMove => 'Mută';
  @override
  String get actionDuplicate => 'Duplică';
  @override
  String get saveAndClose => 'Salvează și închide';
  @override
  String get closeUnsavedTitle => 'Modificări nesalvate';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” are modificări nesalvate. '
          'Salvăm-le înainte de închidere?';
    }
    return '${names.length} note au modificări nesalvate. '
        'Salvăm-le înainte de închidere?';
  }

  @override
  String get closeSaveFailed => 'Salvarea a eșuat; rămâne deschisă.';
  @override
  String get actionRestore => 'Restaurează';
  @override
  String get actionEmpty => 'Golește';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Ascunde panoul lateral';
  @override
  String get showSidebarTooltip => 'Afișează panoul lateral';
  @override
  String get windowMinimizeTooltip => 'Minimizează';
  @override
  String get windowMaximizeTooltip => 'Maximizează';
  @override
  String get windowRestoreTooltip => 'Restaurează';
  @override
  String get windowCloseTooltip => 'Închide';
  @override
  String get tabFiles => 'Note';
  @override
  String get tabSearch => 'Căutare';
  @override
  String get tabSettings => 'Setări';
  @override
  String get quickNoteTitle => 'Notă rapidă';
  @override
  String get treeEmpty => 'Nicio notă încă';
  @override
  String get railHidePlace => 'Ascunde din bară';
  @override
  String get emptyLibraryTitle => 'Nu este încă nimic aici';
  @override
  String get emptyLibraryBody =>
      'Fiecare notă este un fișier Markdown din dosarul pe care l-ai ales.';
  @override
  String get emptyLibraryWrite => 'Scrie prima notă';
  @override
  String get emptyLibraryWriteHint => 'Dă-i un nume și începe să scrii';
  @override
  String get emptyLibraryImportFolderHint => 'Și un seif Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Importă din Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Din fișierul exportat';
  @override
  String get selectANote => 'Alege o notă';
  @override
  String get showListTooltip => 'Afișează lista';
  @override
  String get editRawTooltip => 'Editează brut';

  @override
  String get sortLastModified => 'Ultima modificare';

  @override
  String get sortDateCreated => 'Data creării';

  @override
  String get sortSize => 'Dimensiune';

  @override
  String get sortAscending => 'Crescător';

  @override
  String get sortDescending => 'Descrescător';
  @override
  String get viewList => 'Listă';
  @override
  String get viewGrid => 'Grilă';
  @override
  String get viewGroup => 'Vizualizare';
  @override
  String get folderUpTooltip => 'Sus (Alt+Sus)';
  @override
  String get breadcrumbMoreTooltip => 'Mai multe foldere';
  @override
  String get libraryCrumb => 'Bibliotecă';
  @override
  String folderEmpty(String name) => 'Încă nimic în $name';
  @override
  String get folderEmptyHint =>
      'Atinge + pentru a crea aici o notă sau un folder.';
  @override
  String get newNoteTitle => 'Notă nouă';
  @override
  String get newItemTooltip => 'Nou';
  @override
  String get closeMenuTooltip => 'Închide';
  @override
  String get shellActionFailed => 'Acțiunea nu a putut fi finalizată';
  @override
  String get newFolderTitle => 'Dosar nou';
  @override
  String get newNoteSameFolder => 'Notă nouă în același dosar';
  @override
  String get newFromTemplateSameFolder => 'Nouă din șablon în același dosar';
  @override
  String trashOriginalPath(String path) => 'era în $path';
  @override
  String get trashOriginalRoot => 'era \u00een r\u0103d\u0103cina bibliotecii';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 element' : '$count elemente';
  @override
  String get newNoteHere => 'Notă nouă aici';
  @override
  String get newAudioNoteHere => 'Notă vocală nouă aici';
  @override
  String get newSlidesHere => 'Prezentare nouă aici';
  @override
  String get newFlashcardsHere => 'Carduri noi aici';
  @override
  String get newFolderHere => 'Dosar nou aici';
  @override
  String get newListNoteTitle => 'Notă de listă nouă';
  @override
  String get newListNoteDefault => 'Lista mea';
  @override
  String get setAsQuickNote => 'Setează ca notă rapidă';
  @override
  String get currentQuickNote => 'Notă rapidă curentă';
  @override
  String pinnedSectionCount(int count) => 'Fixate · $count';
  @override
  String get templateFolderTitle => 'Dosar de șabloane';
  @override
  String get newFromTemplateTitle => 'Nouă din șablon';
  @override
  String get newFromTemplateHere => 'Nouă din șablon aici';
  @override
  String get templateOpenFailed => 'Șablonul nu a putut fi deschis';
  @override
  String get templateFormTitle => 'Completează șablonul';
  @override
  String get templateFormBacklink => 'Legat de';
  @override
  String get templateFormNoNote => 'Fără notă';
  @override
  String get templateFormPickNote => 'Alege nota';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Markeri de șablon';
  @override
  String get templateHelpSubtitle =>
      'Data, titlul și celelalte valori de completat';
  @override
  String get quickNoteSubtitle => 'Nota pe care o deschide fila Notă rapidă';
  @override
  String get listFolderSubtitle => 'Noile liste de sarcini';
  @override
  String get templateFolderSubtitle => 'Sursa pentru „Nou din șablon“';
  @override
  String get attachmentsFolderSubtitle =>
      'Imagini și sunet inserate într-o notă';
  @override
  String get templateHelpIntro =>
      'Un șablon este o notă obișnuită cu găuri. Crearea unei note din ea '
      'copiază textul și completează găurile.';
  @override
  String get templateHelpUnknown =>
      'Un marker pe care Niman nu îl cunoaște rămâne exact cum a fost '
      'scris, astfel încât o greșeală de tastare apare în notă, în loc să '
      'rupă în tăcere o linie.';
  @override
  String get templateHelpValuesTitle => 'Valori';
  @override
  String get templateHelpTitleBody => 'Numele sub care trebuie creată nota.';
  @override
  String get templateHelpDateBody =>
      'Astăzi și ora curentă. Ambele acceptă un format: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Data și ora împreună.';
  @override
  String get templateHelpUuidBody =>
      'Un identificator nou, diferit la fiecare apariție.';
  @override
  String get templateHelpCounterBody =>
      'Un număr care numără după nume, păstrat între reporniri: prima notă '
      'scrie 1, următoarea 2. Același nume într-o notă scrie același '
      'număr; combină-l cu |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Pune cursorul aici când se creează nota; markerul nu se scrie. '
      'Primul marker câștigă, fără filtre, doar note noi — și tastatura se '
      'deschide și la autofocus dezactivat.';
  @override
  String get templateHelpDatesTitle => 'Scrierea unei date';
  @override
  String get templateHelpDatesBody =>
      'Acestea reprezintă părți ale datei într-un format. Tot restul este '
      'literal, și textul din ghilimele simple. Numele lunilor și ale '
      'zilelor săptămânii urmează limba aplicației.';
  @override
  String get templateHelpYear => 'anul: 2026, 26';
  @override
  String get templateHelpMonth => 'luna: 03, 3, martie, mar';
  @override
  String get templateHelpDay => 'ziua: 09, 9, luni, lun';
  @override
  String get templateHelpTime => 'ore, minute, secunde';
  @override
  String get templateHelpWeek => 'săptămâna ISO și trimestrul: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtre';
  @override
  String get templateHelpFiltersBody =>
      'O valoare poate fi urmată de filtre, aplicate din stânga în dreapta.';
  @override
  String get templateHelpCaseBody =>
      'Majuscule, minuscule și prima literă a fiecărui cuvânt — un cuvânt '
      'pe care l-ai scris cu majuscule nu este atins.';
  @override
  String get templateHelpSlugBody =>
      'Forma de link a textului, pentru a construi un link wiki.';
  @override
  String get templateHelpPadBody =>
      'Taie capetele; completează cu zerouri până la lățimea dorită; '
      'folosește o alternativă când valoarea este goală.';
  @override
  String get templateHelpShiftBody =>
      'Mută o dată cu zile, săptămâni, luni sau ani — conferința de '
      'săptămâna viitoare, fișierul de luna trecută.';
  @override
  String get templateHelpSnapBody =>
      'Fixează o dată la începutul sau sfârșitul săptămânii, lunii sau '
      'anului.';
  @override
  String get templateHelpAskTitle => 'Să te întreb ceva';
  @override
  String get templateHelpAskBody =>
      'Un formular se arată înainte de crearea notei, un câmp pe întrebare '
      '— și unul pentru linkul invers, când șablonul cere. Eticheta aceea '
      'de două ori este o întrebare, iar răspunsul ei completează toate '
      'aparițiile — inclusiv dosarul și numele fișierului.';
  @override
  String get templateHelpAskFieldBody =>
      'Un câmp de scris; textul după al doilea douăpunct este începutul.';
  @override
  String get templateHelpChoiceBody =>
      'O alegere dintr-o listă, separată prin virgule.';
  @override
  String get templateHelpWhereTitle => 'Unde ajunge nota';
  @override
  String get templateHelpWhereBody =>
      'Acestea nu sunt text: sunt instrucțiuni și locuiesc într-un bloc '
      'niman: din propriul frontmatter al șablonului. Blocul se execută și '
      'se șterge, astfel nu se arată niciodată în notă. Valoarea sa poate '
      'conține markeri.';
  @override
  String get templateHelpFolderBody =>
      'Dosarul în care se creează nota, creat dacă nu există. Fără el, nota '
      'ajunge unde erai.';
  @override
  String get templateHelpFilenameBody =>
      'Cum se numește nota. Un șablon care spune asta nu este întrebat de '
      'nume.';
  @override
  String get templateHelpAppendBody =>
      'Adaugă la notă dacă deja există, în loc să creezi alta. Astfel o '
      'lună de întâlniri devine un singur fișier.';
  @override
  String get templateHelpOpenBody =>
      'Ce se întâmplă când nota există: editorul (implicit), previzualizarea, '
      'sau nimic — nota este arhivată și rămâi unde erai.';
  @override
  String get templateHelpAroundTitle => 'De unde a venit';
  @override
  String get templateHelpParentBody =>
      'O notă pe care o alegi în formular, oferită pe ecran; scrie '
      '[[{{parent}}]] pentru un link de întoarcere.';
  @override
  String get templateHelpFolderValueBody => 'Dosarul în care a ajuns nota.';
  @override
  String get templateHelpProjectBody =>
      'Dosarul proiectului în care se face nota; gol în afara unui proiect.';
  @override
  String get templateHelpClipboardBody =>
      'Ce este în clipboard și selecția din editor când nota a pornit de '
      'acolo.';
  @override
  String get templateHelpIncludeTitle => 'Reutilizarea unei părți';
  @override
  String get templateHelpIncludeBody =>
      'Lipește alt șablon, astfel încât zece șabloane să poată împărți o '
      'listă de verificare. Cautat întâi în dosarul de șabloane, .md poate '
      'fi omis. Întrebările sale proprii intră în același formular.';
  @override
  String get templateHelpExampleTitle => 'Totul la un loc';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ nu există șablonul “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” se include pe sine';
  @override
  String includeTooDeep(String path) => '⚠ “$path” este înfipt prea adânc';
  @override
  String get frontmatterTitle => 'Proprietăți';
  @override
  String get frontmatterPanelTitle => 'Panoul de proprietăți';
  @override
  String get frontmatterPanelSubtitle =>
      'Arată proprietățile notei deasupra ei. Închis până îl '
      'deschizi.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Panoul de proprietăți în modul sursă';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Arată-l și deasupra textului sursă, unde blocul frontmatter '
      'se vede deja.';

  @override
  String get convertHtmlOnPasteTitle => 'Convertește HTML la lipire';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Textul copiat dintr-o pagină web este lipit ca Markdown. Comanda '
      '„Lipește ca Markdown” lipește atunci textul simplu.';
  @override
  String get smartTypographyTitle => 'Tipografie inteligentă';
  @override
  String get smartTypographySubtitle =>
      'La scriere, ghilimelele drepte devin tipografice după limba '
      'notei, -- devine cratimă lungă (en), --- linie de dialog '
      '(em), iar ... puncte de suspensie. Niciodată în cod, formule '
      'sau proprietăți.';
  @override
  String get frontmatterShowRaw => 'YAML brut';
  @override
  String get frontmatterShowFields => 'Câmpuri';
  @override
  String get frontmatterAddField => 'Adaugă o proprietate';
  @override
  String get frontmatterNewField => 'Proprietate nouă';
  @override
  String get frontmatterEditField => 'Editează proprietatea';
  @override
  String get frontmatterKeyLabel => 'Cheie';
  @override
  String get frontmatterValueLabel => 'Valoare';
  @override
  String get frontmatterTypeLabel => 'Tip';
  @override
  String get frontmatterListHint => 'Separă elementele prin virgule';
  @override
  String get frontmatterRemoveField => 'Elimină proprietatea';
  @override
  String get frontmatterNoFields => 'Nicio proprietate';
  @override
  String get frontmatterKeyUnavailable =>
      'Această proprietate există deja și nu poate fi editată aici.';
  @override
  String get frontmatterTypeText => 'text';
  @override
  String get frontmatterTypeNumber => 'număr';
  @override
  String get frontmatterTypeDate => 'dată';
  @override
  String get frontmatterTypeBoolean => 'logic';
  @override
  String get frontmatterTypeList => 'listă';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter necitit: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatterul “$template” nu a putut fi citit, deci dosarul și '
      'numele fișierului nu au făcut nimic: $reason';
  @override
  String get templatePickerTitle => 'Alegere șablon';
  @override
  String templatePickerEmpty(String folder) =>
      'Niciun șablon încă. Pune o notă în $folder/ și va fi șablon.';

  // Tree actions.
  @override
  String get actionPin => 'Fixează';
  @override
  String get actionUnpin => 'Dezfixează';
  @override
  String get pinToWidget => 'Fixează în widgetul de start';
  @override
  String get pinnedForWidget =>
      'Fixat: acum plasează widgetul Notă pe ecranul de start';
  @override
  String get pinWidgetUnavailable =>
      'Widgeturile de pe ecranul de start sunt disponibile pe Android';

  @override
  String get widgetOffTodo =>
      'Sarcinile sunt dezactivate în această bibliotecă';
  @override
  String get widgetOffStudy => 'Studiul este dezactivat în această bibliotecă';
  @override
  String get widgetOffWidgets =>
      'Widgeturile de pe ecranul de start sunt '
      'dezactivate în această bibliotecă';
  @override
  String get widgetOpenFeatures => 'Deschide funcțiile';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Arată în managerul de fișiere';
  @override
  String get openInDefaultApp => 'Deschide cu aplicația implicită';
  @override
  String get newTab => 'Filă nouă';
  @override
  String get launcherRecent => 'Note recente';
  @override
  String get openNotesTooltip => 'Note deschise';
  @override
  String get closeTabTooltip => 'Închide';
  @override
  String get openInNewTab => 'Deschide într-o filă nouă';
  @override
  String get splitRight => 'Împarte la dreapta';
  @override
  String get splitDown => 'Împarte în jos';
  @override
  String get moveToOtherPane => 'Mută în celălalt panou';
  @override
  String get openBeside => 'Deschide alături';
  @override
  String get actionOpen => 'Deschide';
  @override
  String get revealInTree => 'Arată în arbore';
  @override
  String get closeAllNotes => 'Închide toate';
  @override
  String get tabCloseOthers => 'Închide celelalte';
  @override
  String get tabCloseToRight => 'Închide la dreapta';
  @override
  String get copyPathAction => 'Copiază calea';
  @override
  String get copyAsWikilinkAction => 'Copiază ca link wiki';
  @override
  String get sidePanelTooltip => 'Afișează sau ascunde panoul lateral';
  @override
  String get historyAllVersions => 'Toate versiunile';
  @override
  String get commandPaletteTitle => 'Paleta de comenzi';
  @override
  String get goToNoteTitle => 'Mergi la notă';
  @override
  String get paletteGroupNote => 'Notă';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Vizualizare';
  @override
  String get paletteGroupLibrary => 'Bibliotecă';
  @override
  String get paletteGroupGoTo => 'Mergi la';
  @override
  String get appMenuTooltip => 'Meniu';
  @override
  String get appMenuHelp => 'Ajutor';
  @override
  String get macMenuWindow => 'Fereastră';
  @override
  String get paletteGroupJournal => 'Jurnal';
  @override
  String get journalToday => 'Intrarea de azi';
  @override
  String get journalPrevious => 'Intrarea anterioară';
  @override
  String get journalNext => 'Intrarea următoare';
  @override
  String get commandNeedJournalEntry => 'Necesită o intrare de jurnal deschisă';
  @override
  String journalCreateAsk(String day) =>
      'Încă nu există o intrare pentru $day. O creezi?';
  @override
  String journalTemplateMissing(String path) =>
      'Șablonul jurnalului $path nu a putut fi citit: intrarea a fost creată '
      'fără el.';
  @override
  String get journalIntro =>
      'O notă pe zi, creată dintr-un șablon prima dată când deschizi ziua '
      'respectivă. Aceste setări călătoresc cu biblioteca.';
  @override
  String get journalFolderTitle => 'Dosarul jurnalului';
  @override
  String get journalFolderSubtitle => 'Unde merg intrările';
  @override
  String get journalEntryNameTitle => 'Numele intrării';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM sau M, DD sau D pentru dată; / creează un dosar; textul între '
      "'ghilimele' rămâne cum este";
  @override
  String journalEntryNamePreview(String path) => 'Intrarea de azi: $path';
  @override
  String get journalEntryNameInvalid =>
      'Necesită YYYY, o lună (MM sau M) și o zi (DD sau D), și nimic ce un '
      'nume de fișier nu poate conține';
  @override
  String get journalTemplateTitle => 'Șablon';
  @override
  String get journalTemplateSubtitle => 'Cu ce începe o intrare nouă';
  @override
  String get journalTemplateNone => 'Niciunul: un titlu cu data';
  @override
  String get journalDayStartTitle => 'O zi nouă începe la';
  @override
  String get journalDayStartSubtitle =>
      'Stai până târziu? La 04:00 noaptea rămâne în ziua dinainte';
  @override
  String get journalRecent => 'Recente';
  @override
  String journalStreak(int days) => 'Serie în zile: $days';
  @override
  String get journalOnThisDay => 'În această zi';
  @override
  String get journalWeeklyReview => 'Recapitulare săptămânală';
  @override
  String get journalTasksDone => 'Sarcini finalizate';
  @override
  String get journalWeekEmpty => 'Nimic în această săptămână';
  @override
  String get journalNoEntry => 'Nicio intrare pentru această zi';
  @override
  String get journalOpenEntry => 'Deschide';
  @override
  String get journalNewEntry => 'Intrare nouă în jurnal';
  @override
  String get journalShowCalendar => 'Arată calendarul';
  @override
  String get journalFabToday => 'Intrarea de azi din jurnal';
  @override
  String get journalEvents => 'Evenimente';
  @override
  String get journalDayEntry => 'Intrarea zilei';
  @override
  String get journalDayTasks => 'Sarcinile zilei';
  @override
  String journalWeek(int week) => 'Săptămâna $week';
  @override
  String journalDueOn(String day) => 'Scadent $day';
  @override
  String get commandsTitle => 'Comenzi';
  @override
  String get commandsIntro =>
      'Paleta de comenzi oferă doar comenzile care pot rula acolo unde ești. '
      'Aici sunt toate, și când apare fiecare.';
  @override
  String get commandsKeysNote =>
      'Aici nu se schimbă nimic. Tastele sunt cele setate în „Scurtături de '
      'tastatură” și urmează orice schimbare făcută acolo.';
  @override
  String get commandsOpenShortcuts =>
      'Schimbă tastele în „Scurtături de tastatură”';
  @override
  String get commandsChangeKeyTooltip => 'Schimbă în „Scurtături de tastatură”';
  @override
  String get commandsSubtitle => 'Ce poate rula paleta de comenzi, și când';
  @override
  String get keyboardShortcutsSubtitle => 'Schimbă tastele fiecărei comenzi';
  @override
  String get commandNeedNone => 'Mereu disponibilă';
  @override
  String get commandNeedOpenNote => 'Necesită o notă deschisă';
  @override
  String get commandNeedTextNote => 'Necesită o notă text deschisă';
  @override
  String get commandNeedProseNote => 'Necesită o notă în proză';
  @override
  String get commandNeedWideWindow => 'Doar în fereastră lată';
  @override
  String get commandNeedDesktop => 'Doar pe desktop';
  @override
  String get commandNeedNotInZen => 'Nu în modul Zen';
  @override
  String get commandNeedZenRoom => 'Desktop, cu o notă deschisă într-o filă';
  @override
  String get commandNeedPreview => 'Cu previzualizarea activă, pe o notă text';
  @override
  String get commandNeedTwoEditors => 'Cu ambele editoare activate';
  @override
  String get searchBoxLabel => 'Caută sau rulează';
  @override
  String get searchCloseTooltip => 'Închide căutarea';
  @override
  String get paletteAll => 'Tot';
  @override
  String get paletteShowAllBeside => 'Arată toate rezultatele alături';
  @override
  String get paletteShowAll => 'Arată toate rezultatele';
  @override
  String paletteNewNote(String text) => 'Notă nouă „$text”';
  @override
  String get paletteFilterFooter => 'tab pentru filtrare';
  @override
  String get paletteHint => 'Caută note, sarcini și comenzi';
  @override
  String get paletteNoResults => 'Nimic nu se potrivește';
  @override
  String get paletteCommands => 'Comenzi';
  @override
  String get paletteNotes => 'Note';
  @override
  String get paletteFooter =>
      '↑↓ pentru navigare · ↵ pentru a folosi · esc pentru a închide';
  @override
  String get paletteFooterTouch =>
      'Atinge pentru a folosi · pioneza îl ține sus';
  @override
  String get palettePinned => 'Fixate';
  @override
  String get palettePin => 'Fixează';
  @override
  String get paletteUnpin => 'Elimină';
  @override
  String get palettePinFooter => 'alt+P pentru a fixa';
  @override
  String get spellCheckScanning => 'Se verifică nota…';
  @override
  String get spellCheckAgain => 'Verifică din nou';
  @override
  String spellCheckCapped(int count) =>
      'Sunt afișate primele $count: corectează câteva, apoi verifică din nou '
      'pentru rest';
  @override
  String get dropHint =>
      'Plasează fișiere Markdown pentru a le deschide sau un dosar pentru '
      'a-l importa';
  @override
  String get dropNothing =>
      'Desktopul nu a predat niciun fișier la acea plasare.';
  @override
  String get importFolderAction => 'Importă';
  @override
  String get notionImportTitle => 'Importă exportul Notion';
  @override
  String get notionImportFailed => 'Exportul din Notion nu a putut fi importat';
  @override
  String get icsImportTitle => 'Importă evenimente dintr-un fișier .ics';
  @override
  String get icsExportTitle => 'Exportă evenimentele ca fișier .ics';
  @override
  String icsImported(int count) => 'Evenimente importate: $count';
  @override
  String icsDuplicates(int count) => 'Deja în calendar: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Evenimente repetitive scrise zi cu zi: $events, ca $lines evenimente';
  @override
  String icsUnsupported(int count) =>
      'Evenimente repetitive doar în prima zi: $count';
  @override
  String icsSkipped(int count) => 'Omise: $count';
  @override
  String get icsImportFailed => 'Fișierul nu a putut fi importat';
  @override
  String icsExported(int count) => 'Evenimente exportate: $count';
  @override
  String get icsExportAll => 'Toate evenimentele';
  @override
  String get icsExportRange => 'Alege un interval…';
  @override
  String get icsExportQuestion => 'Ce evenimente vrei să exporți?';
  @override
  String dropRejected(String names) =>
      'Aici se deschid doar fișiere Markdown, cărți EPUB și dosare: $names';
  @override
  String importFolderTitle(String name) => 'Imporți „$name”?';
  @override
  String importFolderBody(int count) =>
      'Fișierele sale Markdown ($count) sunt copiate într-un dosar nou al '
      'bibliotecii. Dosarul plasat rămâne neschimbat.';
  @override
  String importFolderDone(String folder) => 'Importat în $folder';
  @override
  String importFolderEmpty(String name) => 'Niciun fișier Markdown în $name';
  @override
  String get importFolderSettingsTitle => 'Importă un dosar';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Fișierele sale Markdown ($notes) sunt copiate, iar paginile sale web '
      '($pages) sunt convertite în notițe, într-un dosar nou al bibliotecii. '
      'Dosarul original rămâne neschimbat.';
  @override
  String get importFolderTooLarge =>
      'Acest dosar este prea mare pentru a fi importat';
  @override
  String get importFolderFailed => 'Dosarul nu a putut fi importat';
  @override
  String get importFolderReading => 'Se citește dosarul…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importat în $folder (fișiere omise: $count)';
  @override
  String get epubConvertCommand => 'Convertește EPUB în Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Convertește un EPUB în Markdown';
  @override
  String get epubConvertReading => 'Se citește cartea…';
  @override
  String get convertPerChapter => 'O notă pe capitol';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Note: $notes · dosare: $folders';
  @override
  String get convertOneNote => 'O singură notă';
  @override
  String get convertOneNoteDetail => 'Toată cartea într-o singură notă';
  @override
  String get convertInto => 'În';
  @override
  String get convertTargetNote => 'Notă Markdown';
  @override
  String get convertStart => 'Convertește';
  @override
  String convertProgress(int done, int total) => 'Se scrie $done din $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Convertit în $made (note: $notes, imagini: $pictures)';
  @override
  String get epubConvertProtected =>
      'Această carte este protejată (DRM): textul ei nu poate fi convertit';
  @override
  String epubConvertNotABook(String name) => '„$name” nu este un EPUB lizibil';
  @override
  String get epubConvertTooLarge =>
      'Această carte este prea mare pentru a fi convertită';
  @override
  String get addBookToLibrary => 'Adaugă în bibliotecă';
  @override
  String addBookFailed(String name) =>
      '$name nu a putut fi adăugat în bibliotecă';
  @override
  String get convertChapterName => 'Capitolul {n}';
  @override
  String get convertOpening => 'Pagini preliminare';
  @override
  String get convertContents => 'Cuprins';
  @override
  String get epubConvertPickTitle => 'Alege un EPUB de convertit';
  @override
  String get htmlConvertCommand => 'Convertește HTML în Markdown…';
  @override
  String get htmlConvertSettingsTitle =>
      'Convertește un fișier HTML în Markdown';
  @override
  String get htmlConvertPickTitle => 'Alege un fișier HTML de convertit';
  @override
  String get htmlConvertReading => 'Se citește pagina…';
  @override
  String htmlConvertMany(int count) => 'Fișiere HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '„$name” nu a putut fi citit';
  @override
  String get htmlConvertTooLarge =>
      'Pagina este prea mare pentru a fi convertită';
  @override
  String get htmlConvertCharset =>
      'Codificarea textului acestei pagini nu este acceptată';
  @override
  String get htmlDropTitle => 'Ce să se facă cu HTML-ul plasat aici?';
  @override
  String get htmlDropConvertDetail =>
      'Creează o notă din pagină, împreună cu imaginile ei';
  @override
  String get htmlDropAttach => 'Atașează';
  @override
  String get htmlDropAttachDetail =>
      'Păstrează fișierul lângă nota deschisă, așa cum este';
  @override
  String get htmlDropBoth => 'Atașează și convertește';
  @override
  String get htmlDropBothDetail =>
      'Păstrează fișierul lângă nota deschisă și creează o notă din pagină';
  @override
  String get htmlDropNeedsNote =>
      'Pentru atașare trebuie să fie deschisă o notă în bibliotecă';
  @override
  String get openFileTitle => 'Deschide fișier';
  @override
  String get outsideFileNote =>
      'În afara oricărei biblioteci: salvat unde se află, neindexat, fără '
      'istoric, legăturile nu sunt urmate';
  @override
  String get typewriterOn => 'Activează modul mașină de scris';
  @override
  String get typewriterOff => 'Dezactivează modul mașină de scris';
  @override
  String get typewriterTitle => 'Mod mașină de scris';
  @override
  String get formatNoteTitle => 'Aranjează Markdown-ul';
  @override
  String get formatNoteDone => 'Nota a fost aranjată.';
  @override
  String get exportTitle => 'Exportă';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'În afara aplicației';
  @override
  String get exportDestinationOutsideDetail =>
      'Salvat unde alegi, cu fereastra sistemului';
  @override
  String get exportDestinationLibrary => 'În bibliotecă';
  @override
  String get exportDestinationLibraryDetail =>
      'Scris într-un dosar al acestei biblioteci';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exportă „$name” ca $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportare';
  @override
  String get pdfPaperTitle => 'Hârtie PDF';
  @override
  String get pdfPaperSubtitle =>
      'Coala pe care se tipărește un PDF exportat, pentru toate bibliotecile';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportat în $place';
  @override
  String exportFailed(Object error) => 'Exportul a eșuat: $error';
  @override
  String get exportSelectionName => 'Selecție';
  @override
  String get exportLibraryTitle => 'Exportă biblioteca…';
  @override
  String get exportNoteTitle => 'Exportă nota…';
  @override
  String get exportNoteOpenOne => 'Deschide o notă ca s-o exporți';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Carte fără metadate';
  @override
  String get exportEpubNoIndex =>
      'Acest dosar nu are index.md în rădăcină. Cartea va purta numele '
      'dosarului și nu va avea autor, copertă sau serie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nu are frontmatter. Cartea va purta numele dosarului '
      'și nu va avea autor, copertă sau serie.';
  @override
  String get exportAnyway => 'Exportă oricum';
  @override
  String get exportPdfPicture =>
      'PDF-ul este o imagine a paginilor; instalați un browser pentru text '
      'selectabil.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Motorul PDF a eșuat ($reason): nota a fost desenată ca '
      'imagine.';

  @override
  String get exportPdfNoEngineTitle => 'PDF ca imagine';

  @override
  String get exportPdfNoEngine =>
      'Pe acest calculator nu a fost găsit niciun browser. Nota '
      'este desenată ca o imagine a paginilor: textul nu poate fi '
      'selectat sau căutat, iar o notă lungă durează mai mult.';
  @override
  String get lintFixAll => 'Corectează tot';
  @override
  String get lintTooLong =>
      'Această notă este prea lungă pentru a fi verificată aici.';
  @override
  String get formatNoteAlreadyTidy => 'Nota era deja aranjată.';
  @override
  String get lintRulesTitle => 'Reguli Markdown';
  @override
  String get lintRulesSubtitle =>
      'Ce aranjează curățarea: rânduri goale în liste, casete de activitate, '
      'spații după marcator și blocuri de cod.';
  @override
  String get lintRulesReset => 'Revenire la valorile implicite';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Toate $all' : '$on din $all';
  @override
  String get lintRuleTightLists => 'Liste compacte';
  @override
  String get lintRuleTaskMarker => 'Casete de activitate';
  @override
  String get lintRuleListSpacing => 'Spațierea listelor';
  @override
  String get lintRuleClosingFence => 'Închiderea blocului de cod';
  @override
  String get lintRuleFenceLanguage => 'Limbajul blocului de cod';
  @override
  String get lintRuleJoinWrappedItems => 'Unește elementele de listă rupte';
  @override
  String get lintRuleJoinParagraphLines => 'Unește paragrafele rupte';
  @override
  String get lintRuleSplitParagraphLines => 'Separă rândurile în paragrafe';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Transformă întreruperile de rând forțate în paragrafe';
  @override
  String get tidyOnCloseTitle => 'Aranjează Markdown-ul la închidere';
  @override
  String get tidyOnCloseSubtitle =>
      'Când închizi o notă pe care ai modificat-o, Markdown-ul ei este '
      'aranjat ca prin comanda „Aranjează Markdown-ul”. Notele de peste '
      '4 MB rămân așa cum sunt.';
  @override
  String get typewriterSubtitle =>
      'Rândul pe care scrii rămâne în mijlocul editorului';
  @override
  String get zenMode => 'Mod zen';
  @override
  String get zoomIn => 'Mărește';
  @override
  String get zoomOut => 'Micșorează';
  @override
  String get zoomReset => 'Resetează zoomul';
  @override
  String get zenModeEnter => 'Intră în modul zen';
  @override
  String get zenModeLeave => 'Ieși din modul zen';
  @override
  String get keySpace => 'Spațiu';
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
  String get keyArrowUp => 'Sus';
  @override
  String get keyArrowDown => 'Jos';
  @override
  String get keyArrowLeft => 'Stânga';
  @override
  String get keyArrowRight => 'Dreapta';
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
  String get shortcutNone => 'Fără scurtătură';
  @override
  String get shortcutRestoreDefaults => 'Restabilește implicitele';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Refaci toate scurtăturile așa cum le livrează Niman?';
  @override
  String get shortcutRevert => 'Înapoi la implicită';
  @override
  String get shortcutClear => 'Elimină scurtătura';
  @override
  String get shortcutCapturePrompt =>
      'Apasă tastele. Și Esc și Tab sunt preluate: ieși cu Anulează.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Adaugă Ctrl, Alt sau Meta: o tastă singură e pentru scris.';
  @override
  String get shortcutMove => 'Mut-o';
  @override
  String get shortcutUseAnyway => 'Folosește oricum';
  @override
  String get shortcutUndo => 'Anulează acțiunea';
  @override
  String get shortcutRedo => 'Refă';
  @override
  String shortcutCaptureTitle(String command) => 'Taste pentru $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys este deja a $other. O muți aici? $other va rămâne fără '
      'scurtătură.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys este și $what în câmpurile de text și în editor. Acolo o va '
      'prelua comanda ta.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys este și $what în câmpurile de text și în editor. Acolo o va '
      'prelua această tastă a cursorului.';
  @override
  String get openFileMissing => 'Fișierul acestei note nu este pe disc';
  @override
  String get openFileFailed => 'Nota nu a putut fi deschisă în afara Niman';
  @override
  String get attachmentUnreadable => 'Acest fișier nu a putut fi afișat.';
  @override
  String get attachmentMissing => 'Acest fișier nu este pe disc.';
  @override
  String get attachmentOpenFailed =>
      'Fișierul nu a putut fi deschis în afara Niman.';
  @override
  String get pictureEditAction => 'Rotește și decupează';
  @override
  String get pictureRotateLeft => 'Rotește la stânga';
  @override
  String get pictureRotateRight => 'Rotește la dreapta';
  @override
  String get pictureSaveCopy => 'Salvează ca o copie';
  @override
  String get pictureReplace => 'Înlocuiește originalul';
  @override
  String pictureSaved(String name) => 'Salvată ca $name';
  @override
  String get pictureReplaced =>
      'Înlocuită. Imaginea veche este în coșul de gunoi.';
  @override
  String get pictureEditFailed => 'Imaginea nu a putut fi salvată.';
  @override
  String get copyPlaceLink => 'Copiază linkul către acest loc';
  @override
  String get placeLinkCopied => 'Link copiat';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Dosarul adnotărilor';
  @override
  String get annotationsFolderSubtitle =>
      'Notițe care adnotează un PDF sau o carte';
  @override
  String get captureFolderTitle => 'Dosarul capturilor web';
  @override
  String get captureFolderSubtitle =>
      'Pagini web și citate salvate ca note noi';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Dosar de export';
  @override
  String get exportOpensInSubtitle =>
      'Unde se deschide fereastra de salvare a unui export';
  @override
  String get exportOpensInSystem => 'Unde o deschide sistemul';
  @override
  String get exportOpensInLibrary => 'Dosarul acestei biblioteci';
  @override
  String get annotationNoteSuffix => 'Adnotare';
  @override
  String get annotateAction => 'Adnotează';
  @override
  String get annotationCommentHint => 'Comentariul tău';
  @override
  String get annotationSaved => 'Adnotare salvată';
  @override
  String get annotationOpenNote => 'Deschide notița';
  @override
  String get annotationFailed => 'Adnotarea nu a putut fi salvată';

  @override
  String get bookmarks => 'Semne de carte';

  @override
  String get bookmark => 'Semn de carte';

  @override
  String get bookmarkAdd => 'Pune un semn de carte aici';

  @override
  String get bookmarkRemove => 'Elimină semnul de carte';

  @override
  String get bookmarkRemoved => 'Semnul de carte a fost eliminat';

  @override
  String get bookmarkFailed => 'Semnul de carte nu a putut fi salvat';

  @override
  String get bookmarkNeedsLibrary =>
      'Adaugă în bibliotecă pentru a păstra semne de carte.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Citește în modul incognito';

  @override
  String get incognitoStop => 'Dezactivează modul incognito';

  @override
  String get incognitoOn => 'Incognito: locul din lectură nu se salvează';

  @override
  String get incognitoTurnOff => 'Dezactivează';

  @override
  String get incognitoAsk =>
      'Revii la locul salvat sau continui de aici? Dacă continui, acesta '
      'devine locul salvat.';

  @override
  String get incognitoGoBack => 'Revino la locul salvat';

  @override
  String get incognitoGoOn => 'Continuă de aici';

  @override
  String get bookmarksFilter => 'Filtrează semnele de carte';

  @override
  String get bookmarksEmpty =>
      'Încă nu există semne de carte. Butonul păstrează locul pe care îl '
      'citești.';

  @override
  String get bookmarkRename => 'Redenumește semnul de carte';

  @override
  String get movedToTrash => 'Mutat în coș';
  @override
  String get movedMessage => 'Mutat';
  @override
  String treeMarkedCount(int count) => 'Selectate: $count';
  @override
  String get holidaysTitle => 'Sărbători';
  @override
  String get holidaysShownTitle => 'Decorațiuni de sărbători';
  @override
  String get holidaysShownSubtitle =>
      'Un desen pe ecranul Acasă în zilele de sărbătoare, niciodată în notițe';
  @override
  String get holidaysMotionTitle => 'Animație';
  @override
  String get holidaysMotionSubtitle => 'O dată pe zi, sub trei secunde';
  @override
  String get holidaysDaysTitle => 'Zile';
  @override
  String get holidaysDaysSubtitle =>
      'La început cele ale limbii tale, de ales una câte una';
  @override
  String holidaysDaysValue(int on, int all) => '$on din $all';
  @override
  String get holidaysForEveryone => 'Pentru toți';
  @override
  String get holidaysForLanguage => 'Pentru limba ta';
  @override
  String get holidaysOthers => 'Altele';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Anul Nou',
    Holiday.valentine => 'Ziua Îndrăgostiților',
    Holiday.easter => 'Paște',
    Holiday.bookDay => 'Ziua Cărții',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Crăciun',
    Holiday.epiphany => 'Bobotează',
    Holiday.lunarNewYear => 'Anul Nou lunar',
    Holiday.carnival => 'Carnaval',
    Holiday.firstMarch => 'Mărțișor',
    Holiday.midsummer => 'Solstițiul de vară',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Moș Nicolae',
  };
  @override
  String get treeBoxesTitle => 'Casete de selectare mereu vizibile';
  @override
  String get treeBoxesSubtitle =>
      'O casetă la capătul fiecărui rând din lista de fișiere îl bifează cu un '
      'clic; deschiderea unei notițe păstrează bifele. Doar pe computer.';
  @override
  String get selectRowAction => 'Selectează';
  @override
  String get selectAllInFolderAction => 'Selectează toate fișierele din folder';
  @override
  String get deselectInFolderAction => 'Deselectează fișierele din folder';
  @override
  String get selectionCloseTooltip => 'Deselectează tot';
  @override
  String get deletedMessage => 'Șters';
  @override
  String deleteForeverConfirm(String name) => '$name se șterge permanent';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Șterge și nota care îl descrie'
      : 'Șterge și cele $count note care îl descriu';

  @override
  String get deleteFileOnly => 'Șterge doar fișierul';
  @override
  String get chooseDestination => 'Alege destinația';
  @override
  String get libraryRoot => 'Rădăcina bibliotecii';
  @override
  String moveTitle(String name) => 'Mută $name';
  @override
  String headingLevelLabel(int level) => 'Titlu $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Nicio notă rapidă încă. Alege o notă existentă sau creează — nota '
      'rapidă se va deschide aici.';
  @override
  String get quickNoteChooseAction => 'Alege o notă…';
  @override
  String get quickNoteCreateAction => 'Creează o notă nouă…';
  @override
  String get quickNoteNewTitle => 'Notă rapidă nouă';
  @override
  String get quickNotePickerTitle => 'Alegere notă rapidă';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Dosar nou';
  @override
  String get folderPickerEmpty => 'Niciun dosar încă';
  @override
  String get folderPickerFilter => 'Filtrează dosarele';
  @override
  String get listFolderTitle => 'Dosar de liste';
  @override
  String get attachmentsFolderTitle => 'Dosar de atașamente';

  // Trash (M1).
  @override
  String get trashEmpty => 'Coșul este gol';
  @override
  String get trashFilterHint => 'Filtrează după nume';
  @override
  String get trashNoMatches => 'Niciun rezultat';
  @override
  String get trashEmptyAction => 'Golește coșul';
  @override
  String get trashEmptyConfirm =>
      'Asta șterge permanent tot ce este în coș, inclusiv elementele pe '
      'care Niman nu le-a pus.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name se șterge permanent (fără restaurare)';
  @override
  String get trashDeletePermanently => 'Șterge permanent';
  @override
  String get trashActionFailed => 'Nota nu a putut fi restaurată sau ștearsă';
  @override
  String get trashEmptyFailed => 'Coșul nu a putut fi golit';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Deschide un dosar de note Markdown ca bibliotecă';
  @override
  String get openLibraryExisting => 'Deschide una existentă';
  @override
  String get openLibraryCreate => 'Creează una nouă';
  @override
  String get openLibraryCreateTitle => 'Creează o bibliotecă nouă';
  @override
  String get openLibraryFolderName => 'Numele dosarului';
  @override
  String get openLibraryChooseFolder => 'Alege dosarul bibliotecii';
  @override
  String get openLibraryNoneInDocuments =>
      'Încă nu există nicio bibliotecă aici: creează una.';
  @override
  String get openLibraryChooseParent =>
      'Alege dosarul în care se va crea biblioteca';
  @override
  String get openLibraryUnsupported =>
      'Acest dosar nu este compatibil. Alege un dosar din stocarea '
      'dispozitivului.';
  @override
  String get indexingTitle => 'Se indexează…';
  @override
  String get indexingPartial =>
      'Indexarea încă rulează: rezultatele pot fi incomplete.';
  @override
  String indexingCount(int done, int total) => '$done din $total note';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Bibliotecile tale';
  @override
  String get libraryUnreachable => 'Nedisponibilă';
  @override
  String get libraryOpenedToday => 'Deschisă azi';
  @override
  String get libraryOpenedYesterday => 'Deschisă ieri';
  @override
  String libraryOpenedDaysAgo(int days) => 'Deschisă acum $days zile';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Deschisă ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Deschisă acum';
  @override
  String get switchLibraryTitle => 'Schimbă biblioteca';
  @override
  String get libraryForget => 'Uită';
  @override
  String libraryForgetTitle(String name) => 'Uită „$name”?';
  @override
  String get libraryForgetExplained =>
      'Dispare din această listă. Dosarul, notele și setările bibliotecii '
      'rămân neatinse, iar redeschiderea o pune la loc.';

  @override
  String get libraryForgetOpenExplained =>
      'Această bibliotecă este deschisă acum: se închide mai întâi, apoi '
      'dispare din listă. Folderul, notițele și setările bibliotecii din el '
      'rămân neatinse, iar redeschiderea o aduce înapoi.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Dă acces la fișiere';
  @override
  String get storageAccessNeeded =>
      'Niman nu poate citi notele tale fără „Acces la toate fișierele”. '
      'Dă-l pentru a deschide o bibliotecă.';
  @override
  String get storageAccessExplained =>
      'Niman citește notele tale ca fișiere obișnuite, deci Android trebuie '
      'să-i dea acces la toate fișierele. Nimic nu este trimis, și se '
      'citește doar dosarul de bibliotecă pe care îl alegi.';
  @override
  String folderAccessDenied(Object error) =>
      'Sistemul nu a dat acces la dosar: $error';
  @override
  String folderPickFailed(Object error) => 'Dosarul nu a putut fi ales: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Calea bibliotecii';
  @override
  String get reindexTitle => 'Reindexează acum';
  @override
  String get reindexDone => 'Reindexare finalizată';
  @override
  String get reindexFailed => 'Biblioteca nu a putut fi recitită';
  @override
  String get closeLibraryTitle => 'Închide biblioteca';
  @override
  String get exportLogTitle => 'Exportă jurnalul de depanare';
  @override
  String get exportLogSubtitle =>
      'Salvează evenimentele înregistrate într-un fișier pe care îl alegi';
  @override
  String get exportLogEmpty => 'Bufferul jurnalului de depanare este gol';
  @override
  String get quickNoteUnset => 'Nesetate';
  @override
  String exportLogDone(Object target) =>
      'Jurnalul de depanare exportat în $target';
  @override
  String exportLogFailed(Object error) => 'Exportul a eșuat: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Nicio potrivire exactă de cuvânt întreg pentru „$term”';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'S-au înlocuit $occurrences apariții ale „$term” în $notes note';
  @override
  String replaceSkipped(int skipped) => ' ($skipped note deschise omitate)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Nicio potrivire exactă de cuvânt întreg pentru „$term”'
      '${only == null ? ' a fost găsită' : ' a fost găsită în $only'}';
  @override
  String get replaceScopeWholeLibrary => 'toată biblioteca';
  @override
  String replaceScopeNote(String note) => 'în $note';
  @override
  String replaceScopeNotes(int count) => count == 1
      ? 'în 1 notă'
      : count % 100 == 0 || count % 100 >= 20
      ? 'în $count de note'
      : 'în $count note';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 notă nu a putut fi scrisă)'
      : count % 100 == 0 || count % 100 >= 20
      ? ' ($count de note nu au putut fi scrise)'
      : ' ($count note nu au putut fi scrise)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versiune';
  @override
  String get changelogTitle => 'Jurnalul modificărilor';
  @override
  String get changelogEmpty => 'Nicio intrare în jurnal disponibilă';
  @override
  String get changelogProjectsNotice =>
      'Proiectele sunt în plină dezvoltare: modul lor de funcționare se mai '
      'poate schimba în actualizările viitoare.';

  @override
  String changelogWhatsNew(String version) => 'Noutăți în versiunea $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Istoric';
  @override
  String get noteMenuTooltip => 'Acțiuni pentru notă';
  @override
  String get historyCurrentVersion => 'Versiunea curentă';
  @override
  String get historyCurrentSubtitle => 'Nota așa cum este acum';
  @override
  String get historyToday => 'Azi';
  @override
  String get historyYesterday => 'Ieri';
  @override
  String get historyReasonSession => 'înainte de editare';
  @override
  String get historyReasonInterval => 'în timpul editării';
  @override
  String get historyReasonRestore => 'înainte de restaurare';
  @override
  String get historyReasonSync => 'înainte de sincronizare';
  @override
  String get historyReasonReplace => 'înainte de înlocuire';
  @override
  String get historyReasonExternal => 'modificată în afara Niman';
  @override
  String get historyReasonUnknown => 'recuperată';
  @override
  String get historySyncBase => 'bază de sincronizare';
  @override
  String get historyEmpty =>
      'Încă nicio versiune. Niman păstrează una când începi să editezi '
      'nota, apoi cel mult una la câteva minute cât timp scrii.';
  @override
  String historyKept(int kept, int limit) {
    final noun = limit == 1
        ? 'versiune'
        : limit % 100 == 0 || limit % 100 >= 20
        ? 'de versiuni'
        : 'versiuni';
    return '$kept din $limit $noun păstrate';
  }

  @override
  String get historyBaseKept =>
      'Baza de sincronizare se păstrează și peste limită.';
  @override
  String get historyOff =>
      'Istoricul este dezactivat pentru această bibliotecă '
      '(Setări, Coș și cronologie).';
  @override
  String get historyKeepAction => 'Păstrează această versiune…';
  @override
  String get historyKeepTitle => 'Păstrează versiunea ca';
  @override
  String historyKeptDone(String name) => 'Păstrată ca "$name"';
  @override
  String get historyReasonKept => 'păstrată manual';
  @override
  String get historyKeptRelease => 'Nu mai păstra';
  @override
  String get historyCompareTooltip => 'Compară două versiuni';
  @override
  String get historyCompareAction => 'Compară';
  @override
  String get historyComparePick => 'Alege două versiuni de comparat';
  @override
  String get historyCompareVersionsSubtitle =>
      'Ce s-a schimbat de la versiunea mai veche la cea mai nouă';
  @override
  String get historyLoadFailed => 'Istoricul nu a putut fi citit';
  @override
  String get historyCompareSubtitle => 'Comparată cu versiunea curentă';
  @override
  String get historyTabChanges => 'Modificări';
  @override
  String get historyTabVersion => 'Versiune';
  @override
  String get historyNoChanges => 'Același text ca în versiunea curentă.';
  @override
  String get historyRestoreAction => 'Restaurează această versiune';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Restaurezi versiunea din $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Textul curent este mai întâi păstrat în istoric, așa că poți reveni '
      'oricând.';
  @override
  String get historyRestoreConfirm => 'Restaurează';
  @override
  String historyRestored(String when) =>
      'Versiunea din $when a fost restaurată';
  @override
  String get historyRestoreFailed => 'Versiunea nu a putut fi restaurată';
  @override
  String get actionUndo => 'Anulează';
  @override
  String diffLineRange(int start, int end) => 'Liniile $start–$end';
  @override
  String diffLineSingle(int line) => 'Linia $line';
  @override
  String diffUnchanged(int count) => count == 1
      ? '1 linie nemodificată'
      : count % 100 == 0 || count % 100 >= 20
      ? '$count de linii nemodificate'
      : '$count linii nemodificate';
  @override
  String get historyTakeHunk => 'Restaurează aici';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Restaurează 1 modificare' : 'Restaurează $count modificări';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Modificările alese revin la textul acestei versiuni. Nota așa cum este '
      'acum este păstrată mai întâi ca versiune, așa că poți anula.';
  @override
  String get historyNoteChangedReloaded =>
      'Nota s-a schimbat cât ai fost aici — comparația a fost actualizată.';
  @override
  String get historyVersionsTitle => 'Versiuni de păstrat';
  @override
  String get historyVersionsSubtitle => 'Pentru fiecare notă';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Niciuna' : '$count';
  @override
  String get historyIntervalTitle => 'Versiune nouă cel mult o dată la';
  @override
  String get historyIntervalSubtitle =>
      'Cât timp scrii; începerea editării unei note păstrează mereu una';
  @override
  String get historyIntervalOff => 'Nu se păstrează nicio versiune';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcriere';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Niciunul';
  @override
  String get transcriptionLanguageTitle => 'Limbă';
  @override
  String get transcriptionLanguageSubtitle =>
      'Limba vorbită în înregistrările tale. S-o indici e mai precis decât '
      's-o lași detectată.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Ca aplicația ($language)';
  @override
  String get transcriptionLanguageDetect => 'Detectează automat';
  @override
  String get transcriptionModelsTitle => 'Modele de transcriere';
  @override
  String transcriptionModelsUsed(String size) => '$size folosiți';
  @override
  String get transcriptionModelsInstalled => 'Descărcate';
  @override
  String get transcriptionModelsDownloading => 'Se descarcă';
  @override
  String get transcriptionModelsAvailable => 'Disponibile';
  @override
  String get transcriptionModelsFooter =>
      'Modelele rămân în spațiul de stocare al aplicației pe acest '
      'dispozitiv. Nu sunt copiate în bibliotecă și nici sincronizate.';
  @override
  String get transcriptionModelDefault => 'Implicit';
  @override
  String get transcriptionModelSlow => 'Lent';
  @override
  String get transcriptionModelHintTiny =>
      'Cel mai rapid, cel mai puțin precis';
  @override
  String get transcriptionModelHintBase =>
      'Echilibru bun între viteză și precizie';
  @override
  String get transcriptionModelHintSmall => 'Mai precis, de circa 3× mai lent';
  @override
  String get transcriptionModelHintMedium => 'Foarte precis, lent pe telefon';
  @override
  String get transcriptionModelHintLarge =>
      'Cel mai precis, are nevoie de multă memorie';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Ștergi modelul $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Se eliberează $size. Poți descărca modelul din nou mai târziu.';
  @override
  String get downloadFailed =>
      'Descărcarea a eșuat. Verifică conexiunea și încearcă din nou.';
  @override
  String get actionRetry => 'Încearcă din nou';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Conexiune pierdută, se reîncearcă…';
  @override
  String downloadPaused(String progress) => 'Întrerupt la $progress';
  @override
  String get actionResume => 'Reia';
  @override
  String get audioTranscribe => 'Transcrie';
  @override
  String get audioTrim => 'Taie';
  @override
  String get audioTrimWavOnly => 'Se pot tăia doar clipurile WAV';
  @override
  String get audioTrimFailed => 'Clipul nu a putut fi tăiat.';
  @override
  String get audioTrimReplaced =>
      'Înlocuit. Clipul vechi este în coșul de gunoi.';
  @override
  String get audioTranscriptNote => 'Salvează transcrierea ca notă';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name există deja. O înlocuiești?';
  @override
  String get audioTranscriptNoteFailed => 'Nota nu a putut fi salvată.';
  @override
  String get audioTranscribeUnsupported =>
      'Doar înregistrări WAV pe acest dispozitiv';
  @override
  String get transcriptionQueued => 'În așteptare';
  @override
  String get transcriptionPreparing => 'Se pregătește sunetul…';
  @override
  String transcriptionRunning(int percent) => 'Se transcrie… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Se descarcă $model · $percent%';
  @override
  String get transcriptionSaved => 'Transcrierea a fost adăugată la descriere';
  @override
  String get transcriptionNoSpeech =>
      'Nu s-a recunoscut vorbire în această înregistrare';
  @override
  String get transcriptionFailed => 'Transcrierea a eșuat';
  @override
  String get transcriptionPickModelTitle => 'Alege un model';
  @override
  String get transcriptionPickModelBody =>
      'Transcrierea se face pe acest dispozitiv, iar înregistrarea nu este '
      'trimisă nicăieri. Modelul se descarcă o singură dată.';
  @override
  String get transcriptionPickModelAction => 'Descarcă și transcrie';
  @override
  String get transcriptionModelRecommended => 'Recomandat';
  @override
  String get transcriptionExistingTitle =>
      'Această înregistrare are deja o descriere';
  @override
  String get transcriptionExistingBody =>
      'O înlocuiești cu transcrierea sau adaugi transcrierea dedesubt?';
  @override
  String get transcriptionAppend => 'Adaugă dedesubt';
  @override
  String get transcriptionReplace => 'Înlocuiește';
  @override
  String get settingsSectionSync => 'Sincronizare';
  @override
  String get syncNotConfigured => 'Neconfigurată pentru această bibliotecă';
  @override
  String get syncNeverSynced => 'Nesincronizată niciodată';
  @override
  String syncLastSynced(String when) => 'Sincronizată $when';
  @override
  String get syncRunning => 'Se sincronizează…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteca $library';
  @override
  String get syncUrlLabel => 'Adresa dosarului';
  @override
  String get syncUrlRequired => 'Introduceți adresa serverului';
  @override
  String get syncUrlHint =>
      'Dosarul trebuie să existe. Copiază adresa așa cum o arată '
      'serverul.';
  @override
  String get syncBackendWebdav => 'Server WebDAV';
  @override
  String get syncBackendFolder => 'Dosar local';
  @override
  String get syncFolderLabel => 'Dosar';
  @override
  String get syncFolderChoose => 'Alege un dosar…';
  @override
  String get syncFolderHint =>
      'Un dosar de pe acest dispozitiv pe care un alt instrument îl ține '
      'sincronizat — Syncthing, Dropbox, OneDrive, Google Drive. Biblioteca se '
      'sincronizează cu el ca cu un server.';
  @override
  String get syncFolderRequired => 'Alege mai întâi un dosar';
  @override
  String get syncHttpWarning =>
      'Conexiune necriptată: e în regulă prin VPN sau în rețeaua '
      'locală.';
  @override
  String get syncUserLabel => 'Utilizator';
  @override
  String get syncUserHint =>
      'Lasă gol dacă serverul nu cere date de autentificare.';
  @override
  String get syncPasswordLabel => 'Parolă';
  @override
  String get syncPasswordHint =>
      'Păstrată în depozitul de chei al acestui dispozitiv, '
      'niciodată în fișierele bibliotecii.';
  @override
  String get syncPasswordKeepHint => 'Lasă gol pentru a păstra parola salvată.';
  @override
  String get syncShowPassword => 'Arată parola';
  @override
  String get syncHidePassword => 'Ascunde parola';
  @override
  String get syncTestAction => 'Testează conexiunea';
  @override
  String get syncTesting => 'Se testează…';
  @override
  String get syncRetargetWarning =>
      'Cu o adresă sau un utilizator nou, următoarea '
      'sincronizare o ia de la capăt ca primă sincronizare.';
  @override
  String get syncTestOk => 'Conexiunea funcționează';
  @override
  String get syncModeFull => 'Mod complet';
  @override
  String get syncModeCompatible => 'Mod compatibil';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Citire, scriere și ștergere';
  @override
  String get syncCapEtags => 'Amprente de fișier (ETag)';
  @override
  String get syncCapNoEtags => 'Fără amprente de fișier (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Compară dimensiunea și data; în caz de îndoială descarcă '
      'din nou';
  @override
  String get syncCapGuarded => 'Scrieri protejate';
  @override
  String get syncCapUnguarded => 'Scrieri neprotejate';
  @override
  String get syncCapUnguardedDetail =>
      'Verifică fișierul pe server chiar înainte de scriere';
  @override
  String get syncCapMove => 'Redenumește fără reîncărcare';
  @override
  String get syncCapNoMove => 'Fără redenumire pe server';
  @override
  String get syncCapNoMoveDetail =>
      'O redenumire devine o ștergere și o nouă încărcare';
  @override
  String get syncCompatibleNote =>
      'În modul compatibil sincronizarea funcționează la fel, cu '
      'câteva cereri în plus.';
  @override
  String get syncTestInvalidUrl => 'Adresă nevalidă';
  @override
  String get syncTestInvalidUrlHint =>
      'Introdu o adresă http:// sau https://, fără utilizator '
      'sau parolă în ea.';
  @override
  String get syncTestOffline => 'Serverul nu poate fi accesat';
  @override
  String get syncTestOfflineHint =>
      'VPN-ul este pornit? O adresă 10.x sau 192.168.x '
      'funcționează doar din aceeași rețea.';
  @override
  String get syncTestAuth => 'Utilizator sau parolă respinse';
  @override
  String get syncTestAuthHint => 'Verifică-le, apoi testează din nou.';
  @override
  String get syncTestNotFound => 'Dosarul nu există';
  @override
  String get syncTestNotFoundHint =>
      'Creează-l pe server sau corectează adresa.';
  @override
  String get syncTestUnsupported => 'Nu este un dosar WebDAV';
  @override
  String get syncTestUnsupportedHint => 'Serverul răspunde, dar nu ca WebDAV.';
  @override
  String get syncTestFailed => 'Testul nu a reușit';
  @override
  String get syncSaveFailed =>
      'Setările nu au fost salvate: parola nu a putut fi păstrată aici.';
  @override
  String get syncTestCertificate => 'Certificatul nu este de încredere';
  @override
  String get syncTestCertificateHint =>
      'Certificatul nu poate fi verificat. Ai încredere în el doar dacă '
      'amprenta lui se potrivește cu cea arătată de server.';
  @override
  String get syncCertTrustTitle => 'Ai încredere în acest certificat?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certificatul pentru $host nu poate fi verificat.\n\nAmprentă '
      'SHA-256:\n$fingerprint\n\nAi încredere în el doar dacă este '
      'certificatul așteptat. Niman acceptă doar acest certificat pentru '
      'această destinație și niciun altul.';
  @override
  String get syncCertTrustAction => 'Ai încredere în acest certificat';
  @override
  String get syncCertTrustedTitle => 'Certificat de încredere';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Uităm acest certificat?';
  @override
  String get syncCertForgetBody =>
      'Această destinație este testată din nou împotriva depozitului de '
      'certificate al dispozitivului, iar un certificat auto-semnat va trebui '
      'confirmat încă o dată. Nimic altceva nu se schimbă.';
  @override
  String get syncCertForgetAction => 'Uită';
  @override
  String get syncNowAction => 'Sincronizează acum';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adresă, utilizator și parolă';
  @override
  String get syncRetestTitle => 'Testează din nou serverul';
  @override
  String syncProbedAgo(String when) => 'Ultimul test $when';
  @override
  String get syncDisconnectTitle => 'Deconectează această bibliotecă';
  @override
  String get syncDisconnectSubtitle => 'Fișierele rămân aici și pe server';
  @override
  String get syncDisconnectConfirmTitle => 'Deconectezi sincronizarea?';
  @override
  String get syncDisconnectConfirmBody =>
      'Această bibliotecă nu se mai sincronizează pe acest '
      'dispozitiv. Niciun fișier nu este șters, nici aici, nici '
      'pe server. Dacă o conectezi din nou, prima sincronizare o '
      'ia de la capăt.';
  @override
  String get syncDisconnectConfirm => 'Deconectează';
  @override
  String get syncFirstTitle => 'Prima sincronizare';
  @override
  String get syncFirstIntro =>
      'Biblioteca a fost comparată cu dosarul de pe server:';
  @override
  String get syncFirstUpload => 'De încărcat';
  @override
  String get syncFirstDownload => 'De descărcat';
  @override
  String get syncFirstBoth => 'Pe ambele părți';
  @override
  String get syncFirstBothHint =>
      'Identice: niciun transfer. Diferite: de rezolvat';
  @override
  String get syncFirstNoDelete =>
      'Prima sincronizare nu șterge nimic, nici aici, nici pe '
      'server.';
  @override
  String get syncStartAction => 'Pornește';
  @override
  String syncMassTrashTitle(int count) => count % 100 == 0 || count % 100 >= 20
      ? 'Muți $count de fișiere în coș?'
      : 'Muți $count fișiere în coș?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Fișiere sincronizate care lipsesc de pe server: $count '
      'din $total. De obicei asta înseamnă o adresă greșită, un '
      'disc NAS nemontat sau un dosar golit din greșeală.';
  @override
  String get syncMassTrashHint =>
      'Dacă chiar le-ai șters pe alt dispozitiv, confirmă: aici '
      'ajung în coș.';
  @override
  String get syncMassTrashConfirm => 'Mută în coș';
  @override
  String syncMassDeleteTitle(int count) => count % 100 == 0 || count % 100 >= 20
      ? 'Ștergi $count de fișiere de pe server?'
      : 'Ștergi $count fișiere de pe server?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Fișiere sincronizate care lipsesc aici: $count din '
      '$total. Dacă nu le-ai șters tu, anulează și verifică '
      'dosarul bibliotecii.';
  @override
  String get syncMassDeleteConfirm => 'Șterge de pe server';
  @override
  String get syncStageConnecting => 'Conectare la server…';
  @override
  String get syncStageComparing => 'Comparare cu serverul…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sincronizare · $done din $total';
  @override
  String get syncStatusWarnings => 'Sincronizată cu avertismente';
  @override
  String syncConflictsHeader(int count) =>
      'Modificate aici și pe server · $count';
  @override
  String get syncConflictHint => 'Niciuna dintre versiuni nu a fost atinsă';
  @override
  String get syncResolveAction => 'Rezolvă';
  @override
  String syncFailuresHeader(int count) => 'Nesincronizate · $count';
  @override
  String get syncFailuresHint => 'Se reîncearcă la următoarea sincronizare';
  @override
  String get syncAbortAuth => 'Parolă respinsă de server';
  @override
  String get syncAbortMissingPassword => 'Nicio parolă salvată';
  @override
  String get syncAbortOffline => 'Serverul nu poate fi accesat';
  @override
  String get syncAbortRemoteMissing => 'Dosarul de pe server nu mai există';
  @override
  String get syncAbortUnsupported => 'Serverul nu mai funcționează ca WebDAV';
  @override
  String get syncAbortFailed => 'Sincronizarea nu a reușit';
  @override
  String get syncAbortNotConfirmed => 'Sincronizare anulată';
  @override
  String get syncAbortNothingTouched =>
      'Niciun fișier nu a fost atins. Modificările tale rămân '
      'aici până la următoarea sincronizare reușită.';
  @override
  String syncLastSuccess(String when) => 'Ultima sincronizare reușită $when';
  @override
  String get syncNoSuccessYet => 'Nicio sincronizare reușită încă';
  @override
  String get syncUpdatePasswordAction => 'Actualizează parola';
  @override
  String get syncRetryAction => 'Încearcă din nou';
  @override
  String get syncOpenSettingsAction => 'Setări';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sincronizată · 1 fișier șters în altă parte este în coș'
      : count % 100 == 0 || count % 100 >= 20
      ? 'Sincronizată · $count de fișiere șterse în altă parte '
            'sunt în coș'
      : 'Sincronizată · $count fișiere șterse în altă parte sunt '
            'în coș';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sincronizată · 1 conflict de rezolvat'
      : count % 100 == 0 || count % 100 >= 20
      ? 'Sincronizată · $count de conflicte de rezolvat'
      : 'Sincronizată · $count conflicte de rezolvat';
  @override
  String get syncShowAction => 'Arată';
  @override
  String get syncConflictTitle => 'Rezolvă conflictul';
  @override
  String get syncConflictBinary =>
      'Nu este un fișier text: alege ce copie păstrezi.';
  @override
  String get syncConflictKeepNote =>
      'Copia pe care nu o păstrezi rămâne în istoricul notei.';
  @override
  String get syncKeepLocal => 'Păstrează varianta de pe acest dispozitiv';
  @override
  String get syncKeepRemote => 'Păstrează varianta de pe server';
  @override
  String get syncConflictLoadFailed =>
      'Cele două versiuni nu au putut fi citite';
  @override
  String get syncResolveFailed => 'Conflictul nu a putut fi rezolvat';
  @override
  String get syncResolved => 'Conflict rezolvat';
  @override
  String get syncConflictMoved =>
      'Una dintre versiuni s-a schimbat între timp: conflictul a fost '
      'recitit, alegeți din nou.';
  @override
  String get syncSectionWhen => 'Când se sincronizează';
  @override
  String get syncAutoTitle => 'Automat';
  @override
  String get syncAutoSubtitle =>
      'După modificări, la deschidere și la intervale';
  @override
  String get syncIntervalTitle => 'Verifică serverul la fiecare';
  @override
  String get syncIntervalSubtitle => 'Doar cât timp aplicația e deschisă';
  @override
  String get syncIntervalDialogBody =>
      'Ca să vezi modificările făcute pe alte dispozitive cât timp aplicația '
      'e deschisă. Cu „Niciodată”, doar după modificări și la deschidere.';
  @override
  String syncIntervalMinutes(int count) => count == 1
      ? '1 minut'
      : count % 100 == 0 || count % 100 >= 20
      ? '$count de minute'
      : '$count minute';
  @override
  String get syncIntervalNever => 'Niciodată';
  @override
  String get syncWifiOnlyTitle => 'Doar prin Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Pe date mobile, sincronizează doar manual';
  @override
  String syncPendingChanges(int count) => count == 1
      ? '1 modificare în așteptare'
      : count % 100 == 0 || count % 100 >= 20
      ? '$count de modificări în așteptare'
      : '$count modificări în așteptare';
  @override
  String syncRetryIn(String wait) => 'se reîncearcă în $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Se așteaptă Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Se așteaptă o conexiune';
  @override
  String get syncMobileDataHint =>
      '„Sincronizează acum” folosește tot date mobile.';
  @override
  String get syncQueueKeptHint =>
      'Modificările rămân aici, chiar dacă închizi aplicația, și pleacă '
      'singure când serverul răspunde.';
  @override
  String get syncAutoPaused => 'Sincronizarea automată e în pauză';
  @override
  String get syncPausedAuthHint =>
      'Reia când actualizezi parola sau sincronizezi manual.';
  @override
  String get syncPausedServerHint =>
      'Reia când corectezi adresa sau sincronizezi manual.';
  @override
  String get syncPausedConfirmHint =>
      '„Sincronizează acum” arată ce ar fi șters și întreabă întâi.';
  @override
  String get syncNeedsConfirmation => 'Se așteaptă confirmarea ta';
  @override
  String get syncMergeIntro =>
      'Modificările care nu se suprapun sunt deja îmbinate; alege ce păstrezi '
      'acolo unde se suprapun.';
  @override
  String get syncMergeClean =>
      'Cele două versiuni se îmbină singure: nimic nu se suprapune.';
  @override
  String get syncMergeNoBase =>
      'Nu există o versiune comună pentru îmbinare: alegi tu în fiecare loc '
      'în care cele două copii diferă.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Suprapunerea $index din $total';
  @override
  String get syncMergeFromLocal => 'De pe acest dispozitiv';
  @override
  String get syncMergeFromRemote => 'De pe server';
  @override
  String get syncMergeRemovedLines => 'Linii eliminate';
  @override
  String get syncMergeAbsentLines => 'Nu există în această copie';
  @override
  String get syncMergeKeepLocal => 'Ale mele';
  @override
  String get syncMergeKeepRemote => 'De pe server';
  @override
  String get syncMergeKeepBoth => 'Ambele';
  @override
  String get syncMergeSave => 'Salvează îmbinarea';
  @override
  String get syncMergeKeepWhole => 'Sau păstrează o copie întreagă';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Sari peste';
  @override
  String get welcomeNext => 'Înainte';
  @override
  String get welcomeBack => 'Înapoi';
  @override
  String get welcomeStart => 'Începe să scrii';
  @override
  String get welcomeClose => 'Închide';
  @override
  String get welcomeNotesTitle => 'Notițele tale sunt fișiere';
  @override
  String get welcomeNotesBody =>
      'O notă este un fișier .md, în dosarele pe care le alegi. Fără '
      'cont și fără un format al nostru: rămân ale tale și fără Niman și '
      'se sincronizează cu serverul tău.';
  @override
  String get welcomeModesTitle => 'Scrie cum îți place';
  @override
  String get welcomeModesBody =>
      'Vezi nota gata formatată în timp ce o scrii sau scrie-i '
      'Markdown-ul. Cu [[ legi o altă notă; formulele și diagramele se '
      'desenează singure.';
  @override
  String get welcomeKindsTitle => 'O notă poate fi mai mult';
  @override
  String get welcomeKindsBody =>
      'O listă de cumpărături, un panou, un pachet de carduri, o '
      'prezentare. Se schimbă felul în care o vezi: fișierul rămâne o '
      'notă.';
  @override
  String get welcomeWorkTitle => 'Du la capăt ceva mare';
  @override
  String get welcomeWorkBody =>
      'Un proiect ține laolaltă un roman, un curs, o teză sau un '
      'software. Pe un tablou alb așezi note și imagini și le legi cu '
      'săgeți.';
  @override
  String get welcomeReadTitle => 'Citește și învață';
  @override
  String get welcomeReadBody =>
      'PDF-urile, cărțile și benzile desenate se deschid unde le-ai '
      'lăsat. Ce evidențiezi ajunge într-o notă și poate deveni carduri '
      'de repetat.';
  @override
  String get welcomeDaysTitle => 'Ține firul zilelor';
  @override
  String get welcomeDaysBody =>
      'Sarcini cu termene și mementouri, o notă pe zi în jurnal, '
      'evenimentele în calendar. Pagina Acasă adună ce îți trebuie azi.';
  @override
  String get welcomeQuestionTitle => 'Ai mai scris Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Asta stabilește doar cum pornește aplicația. Poți porni sau '
      'opri orice editor în Setări → Editor oricând.';
  @override
  String get welcomeAnswerNone => 'Niciodată';
  @override
  String get welcomeAnswerNoneHint =>
      'Editorul live, iar sursa Markdown nu este oferită până nu o '
      'pornești.';
  @override
  String get welcomeAnswerSome => 'Puțin';
  @override
  String get welcomeAnswerSomeHint =>
      'Editorul live deschide notițele; sursa Markdown este la un '
      'comutator.';
  @override
  String get welcomeAnswerFluent => 'Tot timpul';
  @override
  String get welcomeAnswerFluentHint =>
      'Sursa Markdown, așa cum vine aplicația.';
  @override
  String get welcomeTourOffer => 'Arată-mi aplicația';
  @override
  String get welcomeTourOfferNote =>
      'Turul începe odată ce prima ta bibliotecă este deschisă, și '
      'arată spre controalele reale.';
  @override
  String get welcomeDeckCommand => 'Ce știe Niman să facă';
  @override
  String get welcomeTourCommand => 'Fă turul';
  @override
  String get tourDone => 'Gata';
  @override
  String get tourOfferTitle => 'Te plimb prin aplicație?';
  @override
  String get tourOfferBody =>
      'Câțiva pași prin aplicație, arătând spre controalele reale. '
      'Te poți opri la orice pas și relua mai târziu din paleta de '
      'comenzi.';
  @override
  String get tourOfferYes => 'Arată-mi';
  @override
  String get tourOfferNo => 'Nu acum';
  @override
  String get tourTreeTitle => 'Biblioteca ta';
  @override
  String get tourTreeBody =>
      'Acesta este dosarul pe care l-ai ales, dosar cu dosar. Tot '
      'ce faci unui fișier în afara Niman apare aici în momentul în '
      'care ajunge.';
  @override
  String get tourCreateTitle => 'Creează o notă';
  @override
  String get tourCreateBody =>
      'Notele, listele, notele vocale, șabloanele, dosarele și nota '
      'rapidă încep toate de aici.';
  @override
  String get tourNoteTitle => 'O notă odată';
  @override
  String get tourNoteBody =>
      'Nota de pe ecran; cele deschise rămân în file deasupra, și '
      'un al doilea panou se poate deschide alături într-o '
      'fereastră lată.';
  @override
  String get tourModesTitle => 'Trei feluri de a scrie';
  @override
  String get tourModesBody =>
      'Scrie sursa Markdown, scrie-o așa cum se citește, sau '
      'citește-o — acest comutator este pe notă, și setarea '
      'bibliotecii decide ce se deschide.';
  @override
  String get tourToolbarTitle => 'Bara de instrumente';
  @override
  String get tourToolbarBody =>
      'Formatare pe linia în care ești, și aceleași acțiuni la clic '
      'dreapta. Fiecare construcție pe care o citește Niman este în '
      'fituica.';
  @override
  String get tourCheatsheetTitle => 'Fiecare construcție, scrisă alături';
  @override
  String get tourCheatsheetBody =>
      'Aceasta este fituica. Fiecare exemplu poate fi copiat, iar '
      'Inserează îl pune în nota pe care o ai deschisă.';
  @override
  String get tourCheatsheetOpen => 'Deschide-o';
  @override
  String get tourDockTitle => 'Structură, etichete, istoric';
  @override
  String get tourDockBody =>
      'Structura notei, etichetele și versiunile ei trecute, '
      'alături. Pe telefon meniul notei deschide aceleași trei.';
  @override
  String get tourLibraryTitle => 'Meniul bibliotecii';
  @override
  String get tourLibraryBody =>
      'Biblioteca ta are numele în capul barei. Meniul ei deschide altă '
      'bibliotecă, arată sincronizarea, importă un dosar și o închide pe '
      'aceasta.';
  @override
  String get tourPlacesBody =>
      'Acasă, Note, De făcut, Jurnal, Cărți, Studiu, Proiecte și '
      'Statistici, fiecare cu numele lui. Un clic dreapta pe unul '
      'deschide meniul lui: deschide-l lângă notele tale sau ascunde-l '
      'din bară.';
  @override
  String get tourBarBody =>
      'Cele patru locuri pe care le folosești cel mai mult; le alege '
      'Setări → Navigare. Celelalte sunt sub Mai mult.';
  @override
  String get tourColumnTitle => 'O coloană pentru fiecare loc';
  @override
  String get tourColumnBody =>
      'Lângă note, fiecare loc are propria coloană: arborele Notelor, '
      'vederile din De făcut, luna Jurnalului, rafturile Cărților, '
      'pachetele din Studiu. Apăsarea locului în care ești o arată sau o '
      'ascunde.';
  @override
  String get tourSearchBody =>
      'Note, sarcini, comenzi și setări într-o singură căutare: scrie ca '
      'să sari la una sau ca s-o rulezi.';
  @override
  String get tourCreatePhoneBody =>
      'Plusul deschide foaia Nou: o notă, o sarcină, un eveniment, '
      'intrarea de azi din jurnal și restul. Ținut apăsat, face ceea ce e '
      'locul menit să facă.';
  @override
  String get tourMoreBody =>
      'Locurile pe care bara le lasă deoparte, apoi biblioteca — '
      'schimbare, sincronizare, import, coș — și Setările.';
  @override
  String get tourNotePhoneBody =>
      'Nota de pe ecran. Notele pe care le-ai deschis rămân deschise: '
      'numărul din bara ei deschide lista lor.';
  @override
  String welcomePageOf(int page, int of) => '$page din $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Bifează casetele imbricate';
  @override
  String get cascadeChecklistSubtitle =>
      'Bifarea unei casete le bifează și pe cele imbricate '
      'dedesubt. Debifarea le lasă așa.';
  @override
  String get linkPreviewTitle => 'Previzualizare linkuri';
  @override
  String get linkPreviewSubtitle =>
      'Treceți cursorul peste un link în vizualizarea de citire sau țineți '
      'apăsat Ctrl (⌘ pe Mac) peste unul în editor, pentru a vedea nota '
      'spre care duce într-un card mic. Pe un ecran tactil, apăsați lung un '
      'link în vizualizarea de citire.';
  @override
  String get linkPreviewOpen => 'Deschide';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Reconstruiește indexul';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Ai vrut să spui $fix?';
  @override
  String get templateHintNoFix =>
      'Nu se propune nicio corectare — textul rămâne așa cum a fost scris.';
  @override
  String get templateHintFixAction => 'Corectează';
  @override
  String get templateHintDismissAction => 'Respinge';
  @override
  String templateProblems(int count) {
    if (count == 1) return '1 problemă în acest șablon';
    if (count % 100 >= 1 && count % 100 <= 19) {
      return '$count probleme în acest șablon';
    }
    return '$count de probleme în acest șablon';
  }
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Titluri în $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blocuri în $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Titluri din toată biblioteca';
  @override
  String get wikilinkBlocksEverywhere => 'Blocuri din toată biblioteca';
  @override
  String wikilinkPlacesIn(String named) => 'Locuri în $named';
  @override
  String get wikilinkThisNote => 'această notă';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Niciun titlu nu corespunde cu “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Niciun bloc nu corespunde cu “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Nicio notă nu corespunde cu “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Niciun fișier nu se potrivește cu „$query”.';
  @override
  String get wikilinkNoHeading =>
      'această notă nu are niciun titlu cu acest nume';
  @override
  String get wikilinkNoBlock => 'această notă nu are niciun bloc cu acest id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'nicio notă din bibliotecă nu are un asemenea titlu';
  @override
  String get wikilinkNoBlockAnywhere =>
      'nicio notă din bibliotecă nu are un bloc cu acest id';
  @override
  String get wikilinkNoNote =>
      'nimic din bibliotecă nu are acest nume sau alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'O pagină se alege, nu se numește dintr-o listă: scrie numărul ei.';
  @override
  String get wikilinkFooterMove => 'mută';
  @override
  String get wikilinkFooterOr => 'sau';
  @override
  String get wikilinkFooterInsert => 'inserează';
  @override
  String get wikilinkFooterClose => 'închide';
  @override
  String get suggesterPageHint => 'scrie un număr';
  @override
  String get suggesterChapterHint => 'numește un fișier din carte';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'acolade deschise fără închidere: nimic nu închide acest substituent';
  @override
  String get templateProblemEmptyPlaceholder =>
      'substituent gol: nu există niciun nume între acolade';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'substituent necunoscut “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” nu are etichetă: nu întreabă nimic, iar substituentul rămâne pe '
      'loc';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” nu are nume: nu numără nimic, iar substituentul rămâne pe loc';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” nu acceptă filtre: cursorul nu este plasat, iar substituentul '
      'rămâne pe loc';
  @override
  String get templateProblemUnclosedQuote =>
      'ghilimea neînchisă în formatul de dată: tot ce urmează este citit ca '
      'text obișnuit';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'token de dată necunoscut “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'filtru gol: nu există niciun nume după “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” mută o dată: doar $formats acceptă o mutare, și doar înaintea '
      'oricărui alt filtru';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” nu este o mutare de dată: o mutare este un număr și o '
      'unitate, '
      'ca “+7d” sau “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” se aliniază la $units, nu la “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” are nevoie de un număr pentru lățime, iar “$argument” nu este '
      'unul';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtru necunoscut “$name”';
  @override
  String get diagramTitle => 'Diagramă';

  @override
  String get fullScreen => 'Ecran complet';
  @override
  String get commandInsertDiagram => 'Inserează diagramă…';

  @override
  String get toolbarDiagram => 'Diagramă';

  @override
  String diagramAllKinds(int count) => 'Toate cele $count tipuri';

  @override
  String get diagramCommonKinds => 'Tipuri frecvente';

  @override
  String diagramOpensBuilder(String kind) => '$kind, deschide generatorul';

  @override
  String diagramInsertsStarter(String kind) => '$kind, inserează un model';

  @override
  String get diagramKindFlowchart => 'Diagramă de flux';

  @override
  String get diagramHintFlowchart => 'Pași și decizii';

  @override
  String get diagramKindSequence => 'Secvență';

  @override
  String get diagramHintSequence => 'Mesaje pe rând';

  @override
  String get diagramKindPie => 'Diagramă circulară';

  @override
  String get diagramHintPie => 'Părți dintr-un întreg';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Sarcini pe date';

  @override
  String get diagramKindMindMap => 'Hartă mentală';

  @override
  String get diagramHintMindMap => 'Idei în jurul unei teme';

  @override
  String get diagramKindTimeline => 'Cronologie';

  @override
  String get diagramHintTimeline => 'Evenimente în ordine';

  @override
  String get diagramKindClass => 'Clase';

  @override
  String get diagramHintClass => 'Tipuri și relații';

  @override
  String get diagramKindState => 'Stări';

  @override
  String get diagramHintState => 'Stări și tranziții';

  @override
  String get diagramKindEr => 'Entitate-relație';

  @override
  String get diagramHintEr => 'Entități și relații';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Oameni și sisteme';

  @override
  String get diagramKindRequirement => 'Cerințe';

  @override
  String get diagramHintRequirement => 'Nevoi și ce le acoperă';

  @override
  String get diagramKindJourney => 'Parcurs utilizator';

  @override
  String get diagramHintJourney => 'Cum a decurs o sarcină';

  @override
  String get diagramKindGitGraph => 'Graf Git';

  @override
  String get diagramHintGitGraph => 'Ramuri și commituri';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Carduri pe coloane';

  @override
  String get diagramKindQuadrant => 'Cadran';

  @override
  String get diagramHintQuadrant => 'Puncte pe două axe';

  @override
  String get diagramKindXyChart => 'Grafic XY';

  @override
  String get diagramHintXyChart => 'Bare și linii';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Fluxuri între noduri';

  @override
  String get diagramKindBlock => 'Bloc';

  @override
  String get diagramHintBlock => 'Blocuri pe o grilă';

  @override
  String get diagramKindPacket => 'Pachet';

  @override
  String get diagramHintPacket => 'Câmpuri pe biți';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Curbe pe axe';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Un arbore ca suprafețe';

  @override
  String get diagramKindArchitecture => 'Arhitectură';

  @override
  String get diagramHintArchitecture => 'Servicii și legături';

  @override
  String get commandExpandSelection => 'Extinde selecția';

  @override
  String get commandShrinkSelection => 'Restrânge selecția';

  @override
  String get commandGoToHeading => 'Mergi la titlu';

  @override
  String get commandGoToLine => 'Mergi la linia';

  @override
  String get commandNextHeading => 'Titlul următor';

  @override
  String get commandPreviousHeading => 'Titlul anterior';

  @override
  String get commandToggleFold => 'Restrânge sau extinde';

  @override
  String get commandFoldAll => 'Restrânge tot';

  @override
  String get commandUnfoldAll => 'Extinde tot';

  @override
  String goToLineHint(int line, int lines) =>
      'Linia $line din $lines. '
      'Introduceți un număr de linie sau linie:coloană.';

  @override
  String get commandInsertTemplate => 'Inserează un șablon';
  @override
  String get commandInsertColumns => 'Inserează coloane';

  @override
  String get commandInsertEisenhower => 'Inserează matricea Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matricea Eisenhower';

  @override
  String get commandInsertMindMap => 'Inserează hartă mentală';

  @override
  String get commandConvertListToMindMap => 'Transformă lista în hartă mentală';
  @override
  String get commandMoveLineUp => 'Mută linia în sus';
  @override
  String get commandMoveLineDown => 'Mută linia în jos';
  @override
  String get commandDuplicateLineUp => 'Duplică linia în sus';
  @override
  String get commandDuplicateLineDown => 'Duplică linia în jos';
  @override
  String get commandDeleteLine => 'Șterge linia';
  @override
  String get commandInsertLineBelow => 'Inserează o linie dedesubt';
  @override
  String get commandInsertLineAbove => 'Inserează o linie deasupra';
  @override
  String get commandSelectLine => 'Selectează linia';

  @override
  String get commandFormatTable => 'Formatează tabelul';
  @override
  String get commandGoToMatchingBracket => 'Salt la paranteza corespunzătoare';
  @override
  String get commandToggleComment => 'Comută comentariul';
  @override
  String get commandJoinLines => 'Îmbină liniile';
  @override
  String get commandUpperCase => 'Transformă în majuscule';
  @override
  String get commandLowerCase => 'Transformă în minuscule';
  @override
  String get commandTitleCase =>
      'Transformă în majuscule la începutul cuvintelor';
  @override
  String get commandSortLinesAscending => 'Sortează liniile crescător';
  @override
  String get commandSortLinesDescending => 'Sortează liniile descrescător';
  @override
  String get toolMindMapSubtitle =>
      'Înlocuiește lista de la cursor cu o hartă mentală';

  @override
  String get toolMindMapNeedsList => 'Cursorul nu este într-o listă';

  @override
  String get toolEisenhowerSubtitle =>
      'O grilă de sarcini urgente și importante';

  @override
  String get eisenhowerUrgent => 'Urgent';

  @override
  String get eisenhowerNotUrgent => 'Nu e urgent';

  @override
  String get eisenhowerImportant => 'Important';

  @override
  String get eisenhowerNotImportant => 'Nu e important';

  @override
  String get toolNeedsEditor => 'Nota nu este deschisă în editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Recunoașterea textului';

  @override
  String get ocrIntro =>
      'Citește textul PDF-urilor scanate și al imaginilor într-o '
      'notă de lângă ele. Totul rulează pe acest dispozitiv: '
      'motorul și fiecare limbă se descarcă o singură dată, când e '
      'nevoie de ele prima oară.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Bibliotecă de sistem';

  @override
  String get ocrEngineBundled => 'Inclus în aplicație';

  @override
  String get ocrEngineUnavailable => 'Niciun motor pentru acest dispozitiv';

  @override
  String get ocrEngineDeleteTitle => 'Ștergi motorul?';

  @override
  String get ocrQualityTitle => 'Calitate';

  @override
  String get ocrQualityFast => 'Rapidă';

  @override
  String get ocrQualityBest => 'Cea mai bună';

  @override
  String get ocrQualityHint =>
      'Rapidă: 1–4 MB pe limbă, vioaie pe orice dispozitiv. Cea mai '
      'bună: 10–15 MB pe limbă, mai precisă pe scanări dificile, de '
      'două-trei ori mai lentă. Fiecare calitate are limbile ei.';

  @override
  String get ocrLanguageTitle => 'Limba implicită';

  @override
  String get ocrAlsoTitle => 'A doua limbă';

  @override
  String get ocrAlsoSubtitle => 'Pentru pagini care amestecă două limbi';

  @override
  String get ocrAlsoNone => 'Niciuna';

  @override
  String ocrOnDevice(String size) => 'Pe acest dispozitiv · $size';

  @override
  String get ocrOtherLanguages => 'Alte limbi';

  @override
  String ocrSearchLanguages(int count) => 'Caută printre $count limbi';

  @override
  String get ocrLanguageDefault => 'Implicită';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Ștergi $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Se eliberează $size. Fișierul se descarcă din nou când '
      'recunoașterea textului are nevoie de el.';

  @override
  String get ocrRecognizeAction => 'Recunoaște textul';

  @override
  String get ocrPagesTitle => 'Pagini';

  @override
  String ocrPagesAll(int count) => 'Toate cele $count';

  @override
  String ocrPagesThis(int page) => 'Pagina aceasta ($page)';

  @override
  String get ocrPagesFrom => 'De la';

  @override
  String get ocrPagesTo => 'la';

  @override
  String get ocrSavedAs => 'Se salvează ca';

  @override
  String get ocrSavedAsHint =>
      'O notă lângă fișier, o secțiune pe pagină. Căutarea o '
      'găsește ca pe orice notă.';

  @override
  String get ocrPdfHasText =>
      'Acest PDF conține deja text: poate nu trebuie recunoscut.';

  @override
  String ocrNeedsDownload(String size) => 'Mai întâi, o descărcare de $size';

  @override
  String get ocrNeedsDownloadHint =>
      'O singură dată: apoi funcționează offline.';

  @override
  String get ocrDownloadAndRecognize => 'Descarcă și recunoaște';

  @override
  String ocrRecognizing(int page, int total) =>
      'Recunoaștere p. $page din $total';

  @override
  String get ocrPreparing => 'Se descarcă ce îi trebuie recunoașterii…';

  @override
  String ocrRecognized(int words) => 'Text recunoscut · $words cuvinte';

  @override
  String get ocrOpenText => 'Deschide textul';

  @override
  String get ocrFailed => 'Recunoașterea textului a eșuat';

  @override
  String get commandNeedOcrFile => 'Necesită un PDF sau o imagine pe ecran';

  @override
  String get ocrTextTitle => 'Text';

  @override
  String get ocrScanTitle => 'Scanare';

  @override
  String get ocrOpenAsNote => 'Deschide ca notă';

  @override
  String get ocrShowText => 'Arată textul';

  @override
  String get ocrHideText => 'Ascunde textul';

  @override
  String get ocrCopyText => 'Copiază';
  @override
  String get ocrAreaTitle => 'Text recunoscut';
  @override
  String get ocrAreaAction => 'Textul unei zone';
  @override
  String get ocrAreaNothing => 'Nu s-a găsit text.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page: $lines rânduri și-au pierdut locul pe scanare. '
      'Acolo adnotările se leagă de toată pagina.';

  @override
  String ocrRecognizeAgain(int page) => 'Recunoaște din nou p. $page';

  @override
  String get captureWebPage => 'Salvează pagina web';

  @override
  String get capturePageField => 'Pagină';

  @override
  String get captureFromClipboard => 'Preluată din clipboard.';

  @override
  String get captureInvalidUrl =>
      'O adresă web începe cu http:// sau https://.';

  @override
  String get captureRead => 'Citește';

  @override
  String get captureDownloading => 'Se descarcă…';

  @override
  String captureDownloaded(String size) => 'Descărcată · $size';

  @override
  String captureFewWords(int words) => 'S-au găsit doar $words cuvinte';

  @override
  String get captureRunningBrowser => 'Pagina rulează într-un browser…';

  @override
  String get captureBrowserPrivacy =>
      'Browserul rulează ascuns, cu un profil propriu care e șters apoi: '
      'browserul tău și autentificările lui nu sunt atinse.';

  @override
  String get captureReadInBrowser =>
      'Citită după rularea paginii într-un browser';

  @override
  String get captureNoArticle =>
      'Nu s-a găsit niciun articol: nota păstrează titlul, descrierea și '
      'linkul.';

  @override
  String get captureTitleField => 'Titlu';

  @override
  String get captureFolderField => 'Dosar';

  @override
  String get captureAddTag => 'Adaugă o etichetă';

  @override
  String get capturePreview => 'Previzualizare';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words cuvinte · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Descarcă imaginile ($count) în $folder/';

  @override
  String get captureRemoved => 'Eliminat';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripturi și $styles stiluri';

  @override
  String get captureRemovedMenu => 'Meniul de navigare';

  @override
  String get captureRemovedBanner => 'Un banner de cookie-uri';

  @override
  String captureRemovedAround(int words) => 'Restul paginii · $words cuvinte';

  @override
  String get captureSaveNote => 'Salvează nota';

  @override
  String get captureSaving => 'Se salvează…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman nu a putut citi această pagină: își arată textul doar după '
      'autentificare sau după un script care nu a putut rula. [Deschide '
      'linkul](<$url>) ca s-o citești.';

  @override
  String get captureFailScheme => 'Se pot salva doar pagini http și https.';

  @override
  String get captureFailRedirects =>
      'Pagina redirecționează de prea multe ori.';

  @override
  String get captureFailTimeout => 'Pagina nu a răspuns la timp.';

  @override
  String get captureFailTooLarge => 'Pagina are peste 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Aceasta nu e o pagină web: e un fișier, un PDF sau o imagine.';

  @override
  String captureFailStatus(String code) =>
      'Site-ul a răspuns cu o eroare ($code).';

  @override
  String get captureFailNetwork =>
      'Pagina nu a putut fi accesată: verifică conexiunea.';

  @override
  String get captureDropHint => 'Eliberează pentru a salva această pagină';

  @override
  String get captureDropDetail => 'Se deschide fereastra de salvare cu ea.';

  @override
  String get captureSaveToNiman => 'Salvează în Niman';

  @override
  String get captureBackgroundHint =>
      'Te întorci în browser; o notificare îți spune când nota e gata.';

  @override
  String get captureAppendToNote => 'Adaugă la o notă';

  @override
  String get captureAppend => 'Adaugă';

  @override
  String captureReadingHost(String host) => 'Se citește $host…';

  @override
  String captureSavedTitle(String title) => 'Salvat: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words cuvinte · $images imagini';

  @override
  String get captureSavedUnreadable => 'Salvat fără articol';

  @override
  String captureUnreadableBody(String host) =>
      '$host nu a putut fi citit: titlul, descrierea și linkul au fost '
      'păstrate';

  @override
  String captureQuoteAdded(String note) => 'Citat adăugat la $note';

  @override
  String captureQuoteFrom(String title) => 'din „$title”';

  @override
  String captureFailedTitle(String host) => '$host nu a putut fi salvat';

  @override
  String get captureShowFolder => 'Arată dosarul';

  @override
  String get captureOpen => 'Deschide';

  @override
  String get captureQuote => 'Citat';

  @override
  String captureNewNoteIn(String folder) => 'Notă nouă în $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Descarcă imaginile în $folder/';

  @override
  String get highlightAction => 'Evidențiază';

  @override
  String get highlightMark => 'Evidențiere';
  @override
  String get gatherHighlightsAction => 'Adună evidențierile';
  @override
  String get gatherHighlightsEmpty => 'Încă nu e nimic evidențiat sau adnotat.';
  @override
  String get gatherHighlightsKeep => 'Păstrează în nota cu adnotări';
  @override
  String get gatherHighlightsKept => 'Păstrat în nota cu adnotări.';
  @override
  String get gatherHighlightsHeading => 'Evidențieri';

  @override
  String get highlightRemove => 'Elimină evidențierea';

  @override
  String get highlightFailed => 'Evidențierea nu a putut fi salvată';

  @override
  String get highlightYellow => 'Galben';

  @override
  String get highlightGreen => 'Verde';

  @override
  String get highlightBlue => 'Albastru';

  @override
  String get highlightPink => 'Roz';

  @override
  String get selectionListen => 'Ascultă';

  @override
  String get highlightInYellow => 'Evidențiază cu galben';

  @override
  String get highlightInGreen => 'Evidențiază cu verde';

  @override
  String get highlightInBlue => 'Evidențiază cu albastru';

  @override
  String get highlightInPink => 'Evidențiază cu roz';

  @override
  String get otherApps => 'Alte aplicații';

  @override
  String otherAppsCount(int count) =>
      'Traducători, asistenți, căutare · $count';

  @override
  String get otherAppsPinned => 'Fixate';

  @override
  String get otherAppsAll => 'Toate';

  @override
  String get otherAppsPinHint =>
      'Pioneza pune o aplicație pe prima foaie, deasupra „Alte aplicații”.';

  @override
  String otherAppsFailed(String app) => '$app nu a putut prelua textul';

  @override
  String get otherAppsBack => 'Înapoi la Mai mult';

  @override
  String get highlightCopy => 'Copiază';

  @override
  String get pasteAsMarkdown => 'Lipește ca Markdown';

  @override
  String get pastedAsTable => 'Lipit ca tabel';

  @override
  String get pastedAsLink => 'Lipit ca link';

  @override
  String get pasteAsText => 'Lipește ca text';

  @override
  String attachFailed(String name) => '$name nu a putut fi atașat';

  @override
  String get pastedAsMarkdown => 'Lipit ca Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Lipit ca Markdown · cu linkul către $host';

  @override
  String get settingsAreaNavigation => 'Navigare';

  @override
  String get navigationIntro =>
      'Trage un loc acolo unde îl vrei; unul ascuns rămâne în paleta de '
      'comenzi. Pe un computer, coloana din stânga le arată pe toate în afară '
      'de cele ascunse, în această ordine.';

  @override
  String get navigationScopeLibrary => 'Această bibliotecă';

  @override
  String get navigationScopeDevice => 'Doar pe acest dispozitiv';

  @override
  String get tabMore => 'Mai mult';
  @override
  String get navigationPhoneBar => 'Bara telefonului';
  @override
  String get navigationSectionBar => 'În bară';
  @override
  String get navigationSectionMore => 'La „Mai mult”';
  @override
  String get navigationSectionHidden => 'Ascunse';
  @override
  String get navigationNothingHidden => 'Nimic nu este ascuns';
  @override
  String get navigationMoveToBar => 'Mută în bară';
  @override
  String get navigationMoveUnderMore => 'Mută la „Mai mult”';
  @override
  String get navigationBarFull =>
      'În bară încap patru locuri: scoate mai întâi unul';
  @override
  String get navigationLastInBar => 'Un loc rămâne mereu în bară';
  @override
  String navigationNotInBar(String place) => '$place nu poate sta în bară';
  @override
  String backToPlace(String place) => 'înapoi la $place';
  @override
  String get morePlaces => 'Locuri';
  @override
  String get moreImportConvert => 'Importă și convertește';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflict' : '$count conflicte';
  @override
  String get navigationAlwaysShown => 'Mereu vizibil';
  @override
  String get featuresTitle => 'Funcții';
  @override
  String get featureOffInFeatures => 'Dezactivat în Funcții';
  @override
  String get featureOffInLibrary => 'Dezactivat în această bibliotecă';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Dezactivat în această bibliotecă: $feature';
  @override
  String get featureNameSearch => 'Căutare';
  @override
  String get featureNameQuickNote => 'Notă rapidă';
  @override
  String get featureNameTemplates => 'Șabloane';
  @override
  String get featureNameCapture => 'Salvarea paginilor web';
  @override
  String get featureNameTodo => 'Sarcini și mementouri';
  @override
  String get featureNameJournal => 'Jurnal';
  @override
  String get featureNameCalendar => 'Calendar';
  @override
  String get featureNameLists => 'Liste';
  @override
  String get featureNameShopping => 'Liste de cumpărături';
  @override
  String get featureNameAudio => 'Note vocale';
  @override
  String get featureNameTranscription => 'Transcriere';
  @override
  String get featureNameSlides => 'Prezentări';
  @override
  String get featureNameFlashcards => 'Carduri și studiu';
  @override
  String get featureNameReaders => 'Cititoare PDF, EPUB și benzi desenate';
  @override
  String get featureNameAnnotations => 'Adnotări';
  @override
  String get featureNameOcr => 'Recunoașterea textului';
  @override
  String get featureNameHome => 'Acasă';
  @override
  String get featureNameWidgets => 'Widgeturi pentru ecranul de start';
  @override
  String get featuresDescription =>
      'Ce folosește această bibliotecă. Dezactivarea nu șterge nimic din '
      'fișierele tale.';
  @override
  String get featuresPresetLabel => 'Presetare';
  @override
  String get featurePresetEverything => 'Totul';
  @override
  String get featurePresetWriting => 'Scriere';
  @override
  String get featurePresetNotesOnly => 'Doar notițe';
  @override
  String get featurePresetTasks => 'Sarcini și jurnal';
  @override
  String get featurePresetCustom => 'Personalizat';
  @override
  String get featurePresetEverythingHint => 'toată aplicația';
  @override
  String get featurePresetWritingHint => 'notițe, căutare, șabloane, cititoare';
  @override
  String get featurePresetNotesOnlyHint => 'notițe, căutare, legături';
  @override
  String get featurePresetTasksHint => 'sarcini, jurnal, calendar, Acasă';
  @override
  String get featuresSectionFinding => 'Căutare și scriere';
  @override
  String get featuresSectionPlanning => 'Planificare';
  @override
  String get featuresSectionKinds => 'Tipuri de notițe';
  @override
  String get featuresSectionReading => 'Citire';
  @override
  String get featuresSectionAround => 'În jurul aplicației';
  @override
  String featureNeeds(String feature) => 'Necesită $feature';
  @override
  String get featureAboutSearch => 'Găsește cuvinte în toate notițele';
  @override
  String get featureAboutQuickNote => 'O notiță mereu la îndemână';
  @override
  String get featureAboutTemplates => 'Notițe noi care încep deja completate';
  @override
  String get featureAboutCapture => 'Salvează pagini web și citate ca notițe';
  @override
  String get featureAboutTodo => 'Lucruri de făcut în todo.txt, cu mementouri';
  @override
  String get featureAboutJournal => 'O notiță pe zi';
  @override
  String get featureAboutCalendar =>
      'Evenimente în calendar.txt, cu mementouri';
  @override
  String get featureAboutLists => 'Notițe cu elemente de bifat';
  @override
  String get featureAboutShopping => 'Ce să cumperi și cât';
  @override
  String get featureAboutAudio => 'Înregistrări vocale într-o notiță';
  @override
  String get featureAboutTranscription =>
      'Transformă înregistrările vocale în text';
  @override
  String get featureAboutSlides => 'Notițe afișate ca prezentare';
  @override
  String get featureAboutFlashcards =>
      'Carduri cu întrebare și răspuns, de învățat pe de rost';
  @override
  String get featureAboutKanban =>
      'Carduri care trec dintr-o coloană în alta pe măsură ce lucrul avansează';
  @override
  String get featureAboutReaders =>
      'Deschide PDF-uri, cărți și benzi desenate în Niman';
  @override
  String get featureAboutAnnotations =>
      'Evidențieri și comentarii la ceea ce citești';
  @override
  String get featureAboutCatalogs =>
      'Găsește și descarcă cărți din cataloage online';
  @override
  String get featureAboutOcr => 'Citește textul din imagini și scanări';
  @override
  String get featureAboutHome => 'O pagină de start cu dalele pe care le alegi';
  @override
  String get featureAboutWidgets =>
      'Sarcinile și notițele tale pe ecranul de start al telefonului';
  @override
  String get featureOffSearch =>
      'Dezactivat: fără ecran sau comenzi de căutare';
  @override
  String get featureOffQuickNote =>
      'Dezactivat: textul partajat merge în Importă';
  @override
  String get featureOffTemplates =>
      'Dezactivat: notițele noi și intrările din jurnal încep cu conținutul '
      'implicit';
  @override
  String get featureOffCapture =>
      'Dezactivat: fără captură de pagini; linkurile rămân linkuri simple';
  @override
  String get featureOffTodo =>
      'Dezactivat: todo.txt rămâne un fișier simplu; fără mementouri';
  @override
  String get featureOffJournal =>
      'Dezactivat: intrările rămân notițe obișnuite';
  @override
  String get featureOffCalendar =>
      'Dezactivat: calendar.txt rămâne un fișier simplu; fără mementouri '
      'pentru evenimente';
  @override
  String get featureOffKind => 'Dezactivat: se deschid ca notițe obișnuite';
  @override
  String get featureOffTranscription =>
      'Dezactivat: fără acțiunea de transcriere; notițele vocale se '
      'înregistrează și se redau în continuare';
  @override
  String get featureOffReaders =>
      'Dezactivat: se deschid în aplicația sistemului';
  @override
  String get featureOffAnnotations =>
      'Dezactivat: fără evidențieri sau semne; notițele deja create rămân';
  @override
  String get featureOffOcr =>
      'Dezactivat: fără scanare; textul deja citit rămâne';
  @override
  String get featureOffHome => 'Dezactivat: fără ecran sau dale Acasă';
  @override
  String get featureOffWidgets =>
      'Dezactivat: widgeturile arată că funcția este dezactivată';
  @override
  String get featuresIntroTitle => 'Alege ce folosește această bibliotecă';
  @override
  String get featuresIntroBody =>
      'Niman îți permite acum să alegi ce folosește această bibliotecă. Totul '
      'este activat; dezactivează ce nu ai nevoie. Poți schimba asta mai '
      'târziu în Setări → Funcții.';
  @override
  String get featuresIntroDone => 'Gata';
  @override
  String get featuresCreatedTitle => 'Pentru ce este această bibliotecă?';
  @override
  String get featuresCreatedBody =>
      'Alege un punct de plecare. Setează doar comutatoarele de mai jos; poți '
      'schimba oricare dintre ele, acum sau mai târziu în Setări → Funcții.';
  @override
  String get featuresShowIntroTitle => 'Afișează din nou această introducere';
  @override
  String get featuresShowIntroBody =>
      'Cardul care explică acest ecran. Nu schimbă niciun comutator.';
  @override
  String get featuresShowIntroAction => 'Afișează';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 memento anulat' : '$count mementouri anulate';
  @override
  String get navigationStart => 'Se deschide pe';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden este ascuns: aplicația se deschide pe $start.';

  @override
  String get newSlidesTitle => 'Prezentare nouă';

  @override
  String get newSlidesDefault => 'Prezentarea mea';

  @override
  String get showSlidesTooltip => 'Arată diapozitivele';

  @override
  String get slidesPresent => 'Prezintă';

  @override
  String get slidesPresenterView => 'Vizualizare prezentator';

  @override
  String get slidesMarkdownPreview => 'Previzualizare Markdown';

  @override
  String get slidesExportPdf => 'Exportă diapozitivele ca PDF';

  @override
  String get slidesSpeakerNotes => 'Notele vorbitorului';

  @override
  String get slidesOverview => 'Prezentare generală';

  @override
  String get slidesNotes => 'Note';

  @override
  String get slidesExit => 'Ieșire';

  @override
  String get slidesPrevious => 'Anterior';

  @override
  String get slidesNext => 'Următor';

  @override
  String get slidesNow => 'Acum';

  @override
  String get slidesElapsed => 'Scurs';

  @override
  String get slidesSlideOnly => 'Doar diapozitivul';

  @override
  String get slidesPause => 'Pauză';

  @override
  String get slidesRestart => 'Reîncepe';

  @override
  String get slidesSwipeToExit => 'Glisează în jos pentru a ieși';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Necesită o prezentare deschisă';

  @override
  String get slidesTemplateSecond => 'Al doilea diapozitiv';

  @override
  String get slidesTemplatePoint => 'Un punct';

  @override
  String get slidesTemplateNote => 'ce spui aici — doar tu vezi.';

  @override
  String get tabHome => 'Acasă';

  @override
  String get homeTileActions => 'Acțiuni';

  @override
  String get homeTileJournalToday => 'Jurnalul de azi';

  @override
  String get homeTileTasksDue => 'Sarcini scadente';

  @override
  String get homeTileRecent => 'Modificate recent';
  @override
  String get homeTileContinueReading => 'Continuă lectura';

  @override
  String get homeTilePinned => 'Fixate';

  @override
  String get homeTileJournalCalendar => 'Calendarul jurnalului';

  @override
  String get homeTileTopTags => 'Etichete principale';

  @override
  String get homeTileRandomNote => 'Notiță aleatorie';

  @override
  String get homeTileSearch => 'Căutare salvată';

  @override
  String get homeJournalEmpty => 'Nimic scris încă azi.';

  @override
  String get homeJournalWrite => 'Scrie intrarea de azi';

  @override
  String get homeTasksEmpty => 'Nicio sarcină deschisă.';
  @override
  String get homeTileEventsToday => 'Evenimentele de azi';
  @override
  String get homeEventsEmpty => 'Niciun eveniment azi';

  @override
  String get homeNotesEmpty => 'Încă nu există notițe.';
  @override
  String get homeReadingEmpty =>
      'Nicio carte, benzi desenate sau PDF început încă.';

  @override
  String get homePinnedEmpty => 'Fixează o notiță și va apărea aici.';

  @override
  String get homeTagsEmpty => 'Încă nu există etichete.';

  @override
  String get homeSearchEmpty => 'Niciun rezultat.';

  @override
  String get homeSearchNoQuery => 'Încă nu există căutare.';

  @override
  String get homeRandomAnother => 'Alta';

  @override
  String get homeEdit => 'Editează acasă';

  @override
  String get homeEditDone => 'Gata';

  @override
  String get homeReset => 'Resetează';

  @override
  String get homeResetTitle => 'Resetezi pagina de pornire?';

  @override
  String get homeResetBody =>
      'Toate plăcile revin la pagina de pornire implicită.';

  @override
  String get homeUseLibraryTitle =>
      'Folosești pagina de pornire a bibliotecii?';

  @override
  String get homeUseLibraryBody =>
      'Pagina de pornire proprie a acestui dispozitiv se renunță, iar aici '
      'apare din nou cea a bibliotecii.';

  @override
  String get homeUseLibraryConfirm => 'Renunță';

  @override
  String get homeAddTiles => 'Adaugă plăci';

  @override
  String get homeHiddenTiles => 'Ascunse';

  @override
  String get homeTileOnHome => 'Pe pagina de pornire';

  @override
  String get homeTileHide => 'Ascunde';

  @override
  String get homeTileShow => 'Afișează';

  @override
  String get homeTileMove => 'Mută și redimensionează';

  @override
  String get homeMoveLeft => 'Mută la stânga';

  @override
  String get homeMoveRight => 'Mută la dreapta';

  @override
  String get homeMoveUp => 'Mută în sus';

  @override
  String get homeMoveDown => 'Mută în jos';

  @override
  String get homeWider => 'Mai lat';

  @override
  String get homeNarrower => 'Mai îngust';

  @override
  String get homeTaller => 'Mai înalt';

  @override
  String get homeShorter => 'Mai scund';

  @override
  String get homeTileSettings => 'Setările plăcii';

  @override
  String get homeSearchName => 'Nume';

  @override
  String get homeSearchQuery => 'Căutare';

  @override
  String get homeSearchQueryHint => 'Cuvinte sau cheie = valoare';

  @override
  String get homeGridHint =>
      'Trage o placă pentru a o muta, iar colțul ei pentru a o redimensiona.';

  @override
  String get homeColumnHint =>
      'Ține apăsată o placă, apoi trage pentru a o muta. Trage colțul ei '
      'pentru a o redimensiona.';

  @override
  String get homeActionAdd => 'Adaugă acțiune';

  @override
  String get homeActionAsk => 'Întreabă';

  @override
  String get homeActionAskHint => 'Se cere la apăsarea butonului';

  @override
  String get homeActionCaptureFolder => 'Dosarul capturilor';

  @override
  String get homeActionDefaultFolder => 'Unde merg notele noi';

  @override
  String get homeActionContext => 'Context';

  @override
  String get homeActionEdit => 'Editează acțiunea';

  @override
  String get homeActionFieldAdd => 'Adaugă câmp';

  @override
  String get homeActionFieldKey => 'Cheie frontmatter';

  @override
  String get homeActionFields => 'Câmpuri';

  @override
  String get homeActionFixed => 'Fix';

  @override
  String get homeActionFixedHint => 'Text sau {{date}}';

  @override
  String get homeActionFolder => 'Dosar';

  @override
  String get homeActionIcon => 'Pictogramă';

  @override
  String get homeActionKind => 'Face';

  @override
  String get homeActionKindOpenNote => 'Deschide o notiță';

  @override
  String get homeActionLabel => 'Etichetă';

  @override
  String get homeActionNoNote => 'Nicio notiță aleasă';

  @override
  String get homeActionNote => 'Notiță';

  @override
  String get homeActionNoTemplate => 'Niciunul: o notiță goală';

  @override
  String get homeActionNoteName => 'Nume';

  @override
  String get homeActionOpenAfter => 'Deschide după creare';

  @override
  String get homeActionProject => 'Proiect';

  @override
  String get homeActionTemplate => 'Șablon';

  @override
  String homeActionMissing(String path) => '$path nu mai este în bibliotecă';

  @override
  String get flashcardsName => 'Carduri';
  @override
  String get newFlashcardsTitle => 'Carduri noi';
  @override
  String get newFlashcardsDefault => 'Cardurile mele';
  @override
  String get showFlashcardsTooltip => 'Arată cardurile';
  @override
  String get flashcardsNoCategory => 'Fără categorie';
  @override
  String flashcardsDueCount(int count) => '$count de repetat';
  @override
  String flashcardsNewCount(int count) => '$count noi';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 card' : '$count carduri';
  @override
  String flashcardsStudyCount(int count) => 'Studiază $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Studiază 1 card' : 'Studiază $count carduri';
  @override
  String get flashcardsStudyDeck => 'Studiază acest pachet';
  @override
  String get flashcardsAddCard => 'Adaugă card';
  @override
  String get flashcardsQuestion => 'Întrebare';
  @override
  String get flashcardsAnswer => 'Răspuns';
  @override
  String get flashcardsNextColumn => 'Următorul';
  @override
  String get flashcardsDue => 'De repetat';
  @override
  String get flashcardsNew => 'Nou';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'peste 1 zi' : 'peste $count zile';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'peste 1 lună' : 'peste $count luni';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'peste 1 an' : 'peste $count ani';
  @override
  String get flashcardsRepeated => 'Repetat';
  @override
  String get flashcardsRepeatedTip =>
      'Această întrebare apare de mai multe ori în pachet';
  @override
  String get flashcardsEmpty => 'Niciun card încă';
  @override
  String get flashcardsEditCard => 'Editează cardul';
  @override
  String get highlightCardsAction => 'Creează un card';
  @override
  String get highlightCardsCommand =>
      'Creează carduri din evidențierile acestei cărți…';
  @override
  String get highlightCardsTitle => 'Carduri din evidențieri';
  @override
  String get highlightCardsCategory => 'Categoria pachetului';
  @override
  String get highlightCardsExisting => 'Un pachet existent…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Carduri create: $made · existau deja: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Nota aceea nu este un pachet de carduri';
  @override
  String get highlightCardsNone => 'Nicio evidențiere pentru carduri';
  @override
  String get flashcardsSuspend => 'Suspendă cardul';
  @override
  String get flashcardsResume => 'Reia cardul';
  @override
  String get flashcardsBury => 'Amână până mâine';
  @override
  String get flashcardsSuspended => 'Suspendat';
  @override
  String get flashcardsBuried => 'Amânat';
  @override
  String get flashcardsLeech => 'Dificil';
  @override
  String get flashcardsSentence => 'Propoziție';
  @override
  String get flashcardsEditNote =>
      'Progresul se păstrează cât timp întrebarea rămâne aceeași. Niman '
      'rescrie acest card în notă.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 rând de tabel' : '$count rânduri de tabel';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 linie ::' : '$count linii ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 spațiu de completat' : '$count spații de completat';
  @override
  String get flashcardsEditMarkdown => 'Editează ca Markdown';
  @override
  String get flashcardsColumnsTitle => 'Coloanele întrebării și răspunsului';
  @override
  String get flashcardsQuestionColumn => 'Coloana întrebării';
  @override
  String get flashcardsAnswerColumn => 'Coloana răspunsului';
  @override
  String get flashcardsColumnsNone =>
      'Niciun tabel din această notă nu are mai mult de două coloane.';
  @override
  String get flashcardsResetAction => 'Resetează repetarea acestui pachet';
  @override
  String get flashcardsResetTitle => 'Resetezi repetarea?';
  @override
  String get flashcardsResetBody =>
      'Fiecare card din pachet redevine nou. Nota nu se modifică.';
  @override
  String get flashcardsResetConfirm => 'Resetează';
  @override
  String get commandNeedFlashcardNote => 'Necesită o notă de carduri deschisă';

  @override
  String get flashcardsCardsLabel => 'Carduri';
  @override
  String get flashcardsShowAnswer => 'Arată răspunsul';
  @override
  String get flashcardsGradeAgain => 'Din nou';
  @override
  String get flashcardsGradeHard => 'Greu';
  @override
  String get flashcardsGradeGood => 'Bine';
  @override
  String get flashcardsGradeEasy => 'Ușor';
  @override
  String get flashcardsToday => 'azi';
  @override
  String get flashcardsTomorrow => 'mâine';
  @override
  String flashcardsReviewTitle(String deck) => 'Studiu · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Din nou: $count';
  @override
  String get flashcardsDoneToday => 'Gata pentru azi';
  @override
  String flashcardsReviewedCount(int count) => 'Repetate: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Următoarele: $when';
  @override
  String get flashcardsNothingScheduled => 'Nicio carte programată';
  @override
  String get flashcardsNextDeck => 'Pachetul următor';
  @override
  String get flashcardsBackToDeck => 'Înapoi la pachet';
  @override
  String get flashcardsEndReview => 'Încheie repetarea';
  @override
  String get tabStudy => 'Studiu';
  @override
  String get studyEmpty => 'Încă nu există pachete';
  @override
  String get studyEmptyHint =>
      'O notă cu type: flashcard este un pachet de cărți.';
  @override
  String get studyStatsTitle => 'Statistici';
  @override
  String get studyStatsForecast => 'De repetat în următoarele 14 zile';
  @override
  String get studyStatsReviewed =>
      'Carduri repetate ultima dată în ultimele 14 zile';
  @override
  String studyStatsRetention(int percent) => 'Reținute: $percent%';
  @override
  String studyStatsStreak(int days) => 'Serie în zile: $days';
  @override
  String get studyStatsToday => 'Astăzi';
  @override
  String get statisticsWeek => 'Săptămână';
  @override
  String get statisticsMonth => 'Lună';
  @override
  String get statisticsYear => 'An';
  @override
  String get statisticsTasks => 'Sarcini făcute';
  @override
  String get statisticsJournal => 'Zile de jurnal';
  @override
  String get statisticsBooks => 'Cărți terminate';
  @override
  String get statisticsReading => 'Timp de citit';
  @override
  String get statisticsStudy => 'Timp de studiu';
  @override
  String get statisticsCards => 'Carduri repetate';
  @override
  String get statisticsWords => 'Cuvinte scrise';
  @override
  String get statisticsNotes => 'Note create';
  @override
  String statisticsSince(String date) => 'din $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Sarcinile, zilele de jurnal și cărțile terminate sunt numărate '
      'din fișierele tale, până unde ajung ele.';
  @override
  String get statisticsFromRecord =>
      'Celelalte numere sunt numărate din ziua în care a fost activată '
      'înregistrarea.';
  @override
  String get statisticsNothing => 'Nimic în această zi';
  @override
  String statisticsActiveDays(int days) => 'Zile active: $days';
  @override
  String get statisticsLess => 'Mai puțin';
  @override
  String get statisticsMore => 'Mai mult';
  @override
  String get statisticsRecorded => 'Ce se înregistrează';
  @override
  String get statisticsAskTitle =>
      'Înregistrezi activitatea ta în această bibliotecă?';
  @override
  String get statisticsAskBody =>
      'Niman numără deja sarcinile, zilele de jurnal și cărțile '
      'terminate din fișierele tale. Pe acestea le poate număra doar '
      'de acum înainte:';
  @override
  String get statisticsReadingHint =>
      'Minute pe zi, în cărți, PDF-uri și benzi desenate';
  @override
  String get statisticsStudyHint => 'Minute și carduri pe zi';
  @override
  String get statisticsWordsHint =>
      'Cuvinte scrise și note create pe zi, în toate notele';
  @override
  String get statisticsAskPrivacy =>
      'Se păstrează doar totaluri zilnice, în dosarul bibliotecii: '
      'fără titluri, fără text. Se sincronizează cu biblioteca. Într-o '
      'bibliotecă partajată sunt ale tuturor împreună, fără nume.';
  @override
  String get statisticsRecord => 'Înregistrează';
  @override
  String get statisticsPrevious => 'Perioada anterioară';
  @override
  String get statisticsNext => 'Perioada următoare';
  @override
  String get homeTileActivity => 'Activitate';
  @override
  String get statisticsThisWeek => 'Săptămâna aceasta';
  @override
  String get studyStatsRecorded => 'Carduri repetate în ultimele 14 zile';
  @override
  String get statisticsGoals => 'Obiective';
  @override
  String get statisticsGoalsHint =>
      'Apar pe pagina Statistici și pe caseta Activitate. Fără notificări';
  @override
  String get statisticsGoalBooks => 'Cărți pe an';
  @override
  String get statisticsGoalMinutes => 'Minute de citit pe zi';
  @override
  String statisticsBooksIn(String year) => 'Cărți în $year';
  @override
  String get statisticsReadToday => 'Citit astăzi';
  @override
  String statisticsOf(String done, String goal) => '$done din $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Necesită înregistrarea timpului de citit';
  @override
  String get featureAboutStatistics =>
      'Sarcini făcute, zile de jurnal, cărți terminate, plus timpul și '
      'cuvintele pe care îl lași să le numere';
  @override
  String get featureOffStatistics =>
      'Dezactivat: fără pagină și nimic nu se înregistrează. Ce s-a '
      'înregistrat rămâne';
  @override
  String get settingsWordsStatistics =>
      'activitate, urmărire, timp de citit, cuvinte, confidențialitate';
  @override
  String get settingsNewCardsPerDay => 'Cărți noi pe zi';
  @override
  String get settingsNewCardsPerDayHint => 'Pe pachet. 0 nu arată cărți noi.';
  @override
  String get settingsSuspendLeeches => 'Suspendă cardurile dificile';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Un card uitat de $lapses ori nu mai apare.';
  @override
  String get settingsStudyStartOver => 'Ia-o de la capăt';
  @override
  String get settingsResetAllReviews => 'Resetează toate repetările';
  @override
  String get resetAllReviewsTitle => 'Resetezi toate repetările?';
  @override
  String get resetAllReviewsBody =>
      'Fiecare carte din fiecare pachet redevine nouă. Nicio notă nu se '
      'schimbă.';
  @override
  String get makeFlashcardsTitle => 'Creează carduri';
  @override
  String get makeFlashcardsDeck => 'Pachet';
  @override
  String get makeFlashcardsDeckHint =>
      'Categorii separate prin /. Gol: Fără categorie.';
  @override
  String get makeFlashcardsWrites => 'Se scrie în frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Creează carduri: $count';
  @override
  String get makeFlashcardsNone =>
      'Această notă nu are tabel, rând :: sau evidențiere din care să facă '
      'carduri.';
  @override
  String get commandNeedPlainNote => 'Necesită o notă deschisă fără tip';
  @override
  String get commandNeedEditorOpen => 'Necesită o notă deschisă în editor';
  @override
  String get studyNothingToday => 'Nimic de studiat azi';
  @override
  String get featureNameKanban => 'Panouri Kanban';
  @override
  String get newKanbanHere => 'Panou Kanban nou aici';
  @override
  String get newKanbanTitle => 'Panou Kanban nou';
  @override
  String get newKanbanDefault => 'Panoul meu';
  @override
  String get featureNameWhiteboards => 'Tablouri albe';
  @override
  String get featureAboutWhiteboards =>
      'O suprafață liberă de carduri și săgeți';
  @override
  String get featureNameProjects => 'Proiecte';
  @override
  String get featureAboutProjects =>
      'Romane și alte lucrări, cu propriile tipuri de note';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Manuscris';
  @override
  String get novelScenes => 'Scene';
  @override
  String get novelCharacters => 'Personaje';
  @override
  String get novelWorld => 'Lume';
  @override
  String get novelScene => 'Scenă';
  @override
  String get novelCharacter => 'Personaj';
  @override
  String get novelPlace => 'Loc';
  @override
  String get novelEvent => 'Eveniment';
  @override
  String get newProjectTitle => 'Proiect nou';
  @override
  String get projectMakeFolder => 'Transformă acest dosar într-un proiect';
  @override
  String get projectFolderTaken => 'Există deja ceva cu acest nume aici';
  @override
  String get projectTypeEmpty => 'Gol';
  @override
  String get projectTypeEmptyAbout => 'O notă de proiect și nimic altceva';
  @override
  String get projectTypeNovelAbout =>
      'Scene, personaje, locuri, evenimente și un manuscris';
  @override
  String get courseType => 'Curs';
  @override
  String get projectTypeCourseAbout => 'Lecții, teme, subiecte și materiale';
  @override
  String get researchType => 'Cercetare';
  @override
  String get projectTypeResearchAbout =>
      'Întrebări, surse, experimente și ciorne';
  @override
  String get thesisType => 'Teză';
  @override
  String get projectTypeThesisAbout =>
      'Întrebări, surse, experimente și un manuscris';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Decizii, versiuni, lucrări și probleme';
  @override
  String get softwareBody => 'Ce face programul, și pentru cine.';
  @override
  String get softwareDecision => 'Decizie';
  @override
  String get softwareDecisions => 'Decizii';
  @override
  String get softwareVersions => 'Versiuni';
  @override
  String get softwareWork => 'Lucrare';
  @override
  String get softwareWorks => 'Lucrări';
  @override
  String get softwareProblem => 'Problemă';
  @override
  String get softwareProblems => 'Probleme';
  @override
  String get softwareTaken => 'Luată la';
  @override
  String get softwareWhy => 'De ce';
  @override
  String get softwareProposed => 'Propusă';
  @override
  String get softwareInForce => 'În vigoare';
  @override
  String get softwareSuperseded => 'Depășită';
  @override
  String get softwareReplaces => 'Înlocuiește';
  @override
  String get softwareReleaseDay => 'Ziua lansării';
  @override
  String get softwarePlanned => 'Planificată';
  @override
  String get softwareReleased => 'Lansată';
  @override
  String get softwareSeverity => 'Gravitate';
  @override
  String get softwareSevere => 'Gravă';
  @override
  String get softwareMedium => 'Medie';
  @override
  String get softwareMinor => 'Ușoară';
  @override
  String get softwareOpen => 'Deschisă';
  @override
  String get softwareSolved => 'Rezolvată';
  @override
  String get softwareRejected => 'Alternative respinse';
  @override
  String get softwareNews => 'Noutăți';
  @override
  String get softwareRepeat => 'Cum se repetă';
  @override
  String get softwareCause => 'Cauză';
  @override
  String get softwareOpenProblems => 'Probleme deschise';
  @override
  String get softwareDecided => 'Decizii în vigoare';
  @override
  String get softwareUnexplained => 'Decizii fără un motiv';
  @override
  String get researchBody => 'Ce vrei să afli, și de ce.';
  @override
  String get researchQuestions => 'Întrebări';
  @override
  String get researchSource => 'Sursă';
  @override
  String get researchSources => 'Surse';
  @override
  String get researchExperiment => 'Experiment';
  @override
  String get researchExperiments => 'Experimente';
  @override
  String get researchDraft => 'Ciornă';
  @override
  String get researchDrafts => 'Ciorne';
  @override
  String get researchOpen => 'Deschisă';
  @override
  String get researchPartly => 'Parțial';
  @override
  String get researchSettled => 'Rezolvată';
  @override
  String get researchAnswer => 'Răspunsul de până acum';
  @override
  String get researchAgainst => 'Contrazice';
  @override
  String get researchToRead => 'De citit';
  @override
  String get researchRead => 'Citită';
  @override
  String get researchStart => 'Început';
  @override
  String get researchEnd => 'Sfârșit';
  @override
  String get researchToPrepare => 'De pregătit';
  @override
  String get researchConcluded => 'Încheiat';
  @override
  String get researchResult => 'Rezultat';
  @override
  String get researchCited => 'Surse citate';
  @override
  String get researchToWrite => 'De scris';
  @override
  String get researchWriting => 'În scriere';
  @override
  String get researchRevising => 'În revizuire';
  @override
  String get researchFinished => 'Terminată';
  @override
  String get researchMethod => 'Metodă';
  @override
  String get researchObservations => 'Observații';
  @override
  String get researchUnderWay => 'Experimente în curs';
  @override
  String get researchOpposing => 'Surse contrare';
  @override
  String get researchUnasked => 'Experimente fără întrebare';
  @override
  String get courseBody => 'Despre ce este cursul.';
  @override
  String get courseProgress => 'Progres';
  @override
  String get courseNext => 'Temele următoare';
  @override
  String get courseReview => 'De recapitulat';
  @override
  String get courseLesson => 'Lecție';
  @override
  String get courseLessons => 'Lecții';
  @override
  String get courseAssignment => 'Temă';
  @override
  String get courseAssignments => 'Teme';
  @override
  String get courseTopic => 'Subiect';
  @override
  String get courseTopics => 'Subiecte';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Materiale';
  @override
  String get courseDue => 'Termen';
  @override
  String get courseToAttend => 'De urmat';
  @override
  String get courseAttended => 'Urmată';
  @override
  String get courseReviewed => 'Recapitulată';
  @override
  String get courseDoing => 'În lucru';
  @override
  String get courseHandedIn => 'Predată';
  @override
  String get courseGrade => 'Notă';
  @override
  String get courseUnderstood => 'Înțeles';
  @override
  String get courseNo => 'Nu';
  @override
  String get coursePartly => 'Parțial';
  @override
  String get courseYes => 'Da';
  @override
  String get courseNeeds => 'Necesită înainte';
  @override
  String get projectTypeOwnAbout => 'Din șabloanele tale';
  @override
  String get projectWillCreate => 'Se vor crea';
  @override
  String projectWordsOf(int words, int goal) => '$words din $goal cuvinte';
  @override
  String get projectsEmpty => 'Niciun proiect încă';
  @override
  String get projectsEmptyHint =>
      'Un proiect ține împreună notele unei lucrări: un roman cu scenele, '
      'personajele și locurile lui';
  @override
  String get projectsFolderTitle => 'Dosarul proiectelor';
  @override
  String get projectsFolderSubtitle => 'Proiectele noi';
  @override
  String sheetNoTemplate(String kind) =>
      'Tipul proiectului nu are un șablon pentru “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Câmpurile acestui fel de notă nu pot fi citite din șablonul ei';
  @override
  String get sheetOpenTemplate => 'Deschide șablonul';
  @override
  String get manuscriptColumns => 'Coloane';
  @override
  String get manuscriptList => 'Listă';
  @override
  String get manuscriptOrder => 'Ordonează după';
  @override
  String get manuscriptGroup => 'Grupează după';
  @override
  String get manuscriptNoGroup => 'Fără grupuri';
  @override
  String get manuscriptChapter => 'Capitol';
  @override
  String get manuscriptWords => 'Cuvinte';
  @override
  String get manuscriptAddChapter => 'Adaugă un capitol';
  @override
  String get manuscriptChapterHint => 'Titlul capitolului';
  @override
  String get manuscriptDeleteChapter => 'Șterge capitolul';
  @override
  String get manuscriptTakeOut => 'Scoate din carte';
  @override
  String get manuscriptNotPlaced => 'Neașezate';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notele proiectului pe care niciun capitol nu le numește';
  @override
  String get showManuscriptTooltip => 'Arată manuscrisul';
  @override
  String get whiteboardFromProject => 'Din proiect';
  @override
  String get whiteboardOnlyAbsent => 'Doar ce nu este aici';
  @override
  String get whiteboardTurnInto => 'Transformă în';
  @override
  String get whiteboardPlainNote => 'Notă simplă';
  @override
  String get whiteboardLayOutScenes => 'Așază pe capitole';
  @override
  String get overviewLast => 'Continuă de aici';
  @override
  String get overviewChecks => 'De rezolvat';
  @override
  String get overviewCustomise => 'Personalizează';
  @override
  String get overviewAddPanel => 'Adaugă un panou';
  @override
  String get overviewFromNotes => 'Din notele proiectului';
  @override
  String get overviewFromScratch => 'De la zero';
  @override
  String get overviewOwnView => 'O vizualizare a ta';
  @override
  String get overviewOwnText => 'Un text';
  @override
  String get overviewPresent => 'Există deja';
  @override
  String get overviewStandard => 'Înapoi la cea standard';
  @override
  String get overviewHalf => 'Jumătate din lățime';
  @override
  String get overviewFull => 'Toată lățimea';
  @override
  String get viewEdit => 'Editează vizualizarea';
  @override
  String get viewInsert => 'Vizualizare a notelor';
  @override
  String get viewHow => 'Cum să fie afișate';
  @override
  String get viewParts => 'Părți gata făcute';
  @override
  String get viewCounts => 'Numărători';
  @override
  String get viewHintTable =>
      'Un rând pentru fiecare notă, o coloană pentru fiecare proprietate';
  @override
  String get viewHintCards =>
      'Un card pentru fiecare notă, cu imaginea ei dacă are';
  @override
  String get viewHintColumns =>
      'O tablă: un card mutat în altă coloană își schimbă nota';
  @override
  String get viewHintCounts => 'Câte note au fiecare valoare';
  @override
  String get viewHintProgress => 'Cuvintele scrise, față de obiectiv';
  @override
  String get viewHintProjects => 'Proiectele care fac parte din el';
  @override
  String get viewHintChapters => 'Capitolele, cu cuvintele lor';
  @override
  String get viewHintTimeline =>
      'Ce se întâmplă, în ordinea în care se întâmplă';
  @override
  String get viewHintChecks => 'Ce a rămas de rezolvat';
  @override
  String get viewWhich => 'Care note';
  @override
  String get viewWhichHint =>
      'Un tip sau mai multe; fără niciunul, note de orice tip';
  @override
  String get viewAddCondition => 'Adaugă o condiție';
  @override
  String get viewIs => 'este';
  @override
  String get viewIsNot => 'nu este';
  @override
  String get viewHas => 'există';
  @override
  String get viewLacks => 'lipsește';
  @override
  String get viewRest => 'Alte cuvinte de căutat';
  @override
  String get viewRestHint =>
      'Ca în caseta de căutare: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Unde se caută';
  @override
  String get viewHere => 'Acest proiect';
  @override
  String get viewEverywhere => 'Toată biblioteca';
  @override
  String get viewSees => 'Ce se arată din fiecare notă';
  @override
  String get viewSeesHint => 'În această ordine; trage pentru a muta';
  @override
  String get viewOrder => 'Grupare și ordine';
  @override
  String get viewNoGroup => 'Fără grupuri';
  @override
  String get viewNoSort => 'Cum le găsește căutarea';
  @override
  String get viewMost => 'Cel mult';
  @override
  String get viewGroupHint =>
      'Un titlu, o coloană sau un număr pentru fiecare valoare';
  @override
  String get viewShowText => 'Arată textul în notă';
  @override
  String get viewFix => 'Corectează cu editorul';
  @override
  String get formatPanelNoView =>
      'În afara unei biblioteci nu există note de arătat';
  @override
  String get viewNoProject => 'Această notă nu este în niciun proiect.';
  @override
  String get projectTypesTitle => 'Tipuri de proiect';
  @override
  String get projectTypesAbout =>
      'Notele deja scrise nu sunt rescrise: o proprietate scoasă aici rămâne '
      'în ele.';
  @override
  String get projectOverview => 'Prezentare generală';
  @override
  String get typeOverviewAbout =>
      'Fiecare proiect nou de acest tip începe cu aceste panouri. Cele '
      'existente rămân cum sunt.';
  @override
  String get typeOverviewNotesOf => 'Cu notele din';
  @override
  String get kindNewAbout =>
      'Un fel de notă are proprietățile lui, așa cum o scenă are starea ei. Le '
      'adaugi după aceea.';
  @override
  String get kindOne => 'Una se numește';
  @override
  String get kindOneHint => 'Numele butonului care creează una.';
  @override
  String get kindMany => 'Mai multe se numesc';
  @override
  String get kindManyHint => 'Numele dosarului și al panoului lor.';
  @override
  String get kindInOverview => 'Arată-le în prezentarea generală';
  @override
  String get kindInOverviewHint => 'Un panou în proiectele noi de acest tip.';
  @override
  String get kindInProjects => 'Și în proiectele pe care le ai deja';
  @override
  String get kindInProjectsHint =>
      'Panoul ajunge la sfârșitul prezentării lor.';
  @override
  String get fieldNameHint => 'Ce citești pe fișa notei.';
  @override
  String get fieldTextHint => 'Câteva cuvinte, așa cum le scrii.';
  @override
  String get fieldNumberHint => 'Un număr, pentru comparat și ordonat.';
  @override
  String get fieldDateHint => 'O zi din calendar.';
  @override
  String get fieldStoryDateHint => 'O zi a poveștii, în calendarul ei.';
  @override
  String get fieldBooleanHint => 'Da sau nu, cu o casetă de bifat.';
  @override
  String get fieldPictureHint => 'O imagine din bibliotecă, arătată pe fișă.';
  @override
  String get fieldFileHint => 'Un fișier din bibliotecă, deschis de pe fișă.';
  @override
  String get fieldChoiceHint =>
      'Pentru o stare, un rol, o prioritate: valori mereu la fel, de numărat '
      'și de pus în coloane.';
  @override
  String get fieldLinkHint => 'Altă notă, la o atingere distanță.';
  @override
  String get fieldLinksHint =>
      'Mai multe note, fiecare la o atingere distanță.';
  @override
  String get fieldChoicesHint =>
      'Coloanele și numărătorile urmează această ordine.';
  @override
  String get fieldChoiceAdd => 'Adaugă o valoare';
  @override
  String get fieldListHint => 'Lângă titlu, în lista notelor.';
  @override
  String get fieldTimelineHint => 'Pe cardul zilei sale: are nevoie de o dată.';
  @override
  String get fieldWhiteboardHint => 'Sub titlu, când nota este pe o tablă.';
  @override
  String get fieldSheetHint => 'Pe fișa notei se vede mereu.';
  @override
  String get fieldExample => 'Cum arată în notă';
  @override
  String get fieldWritten => 'Cum este scris în notă';
  @override
  String get typeIntro => 'Ce este un tip de proiect?';
  @override
  String get typeIntroOverview =>
      'Panourile cu care se deschide un proiect nou.';
  @override
  String get typeIntroKinds => 'Feluri de note';
  @override
  String get typeIntroKindsHint =>
      'Scene, personaje, locuri: cele de care ai nevoie.';
  @override
  String get typeIntroFieldsHint => 'Ce notezi despre fiecare și unde se vede.';
  @override
  String get guideOpen => 'Deschide ghidul';
  @override
  String get projectKindAdd => 'Adaugă un fel de notă';
  @override
  String get projectTypeNews => 'Noutăți în tipul aplicației';
  @override
  String get projectTypeNewsAbout =>
      'Acest tip este o copie. Ce este bifat i se adaugă și nimic altceva nu '
      'se schimbă.';
  @override
  String get fieldStoryDate => 'dată din poveste';
  @override
  String get fieldPicture => 'imagine';
  @override
  String get fieldFile => 'fișier';
  @override
  String get fileFromDevice => 'De pe acest dispozitiv…';
  @override
  String get fieldChoice => 'alegere';
  @override
  String get fieldLink => 'link către o notă';
  @override
  String get fieldLinks => 'linkuri către note';
  @override
  String get fieldChoices => 'Valori, una pe rând';
  @override
  String get fieldLinkAny => 'Orice notă';
  @override
  String get fieldShownIn => 'Afișată și în';
  @override
  String get fieldRenameNotes => 'O redenumești și în note?';
  @override
  String get projectPartOf => 'Parte din';
  @override
  String get overviewMisplaced =>
      'Parte din el însuși sau dintr-un proiect care nu există';
  @override
  String get overviewLoose => 'Note în niciun capitol';
  @override
  String get overviewAlone => 'Personaje în nicio scenă';
  @override
  String get manuscriptSceneTitles => 'Titlurile notelor';
  @override
  String get manuscriptGone => 'Note care nu mai există';
  @override
  String get storyRealCalendar => 'Calendar real';
  @override
  String get storyNewCalendar => 'Calendar nou';
  @override
  String get storyMainCalendar => 'Calendar principal';
  @override
  String get storyMakeMain => 'Fă-l calendarul principal';
  @override
  String get storyOtherCalendar =>
      'Un mod de a citi o dată și de a o scrie: notele o păstrează pe cea a '
      'calendarului principal.';
  @override
  String get storyMonths => 'Luni';
  @override
  String get storyAddMonth => 'Adaugă o lună';
  @override
  String get storyMonthBroken => 'Lipsește numărul de zile';
  @override
  String get storyDays => 'Zile';
  @override
  String get storyLeapDays => 'Zile bisecte';
  @override
  String get storyLeapEvery => 'La câți ani';
  @override
  String get storyWeek => 'Zilele săptămânii';
  @override
  String get storyEra => 'După an';
  @override
  String get storyEraBefore => 'Înainte de primul an';
  @override
  String get storyFirstDay => 'Prima lui zi cade pe';
  @override
  String get storySharedDay => 'Indică o zi comună';
  @override
  String get storySameDays => 'Aceleași zile, în ambele';
  @override
  String get storyTime => 'Oră';
  @override
  String get storyOutside => 'Date pe care calendarul nu le are';
  @override
  String get storyDatesMoved => 'Aceste date ar însemna altă zi';
  @override
  String get storyDatesLeave => 'Lasă datele';
  @override
  String get storyDatesMove => 'Mută datele';
  @override
  String get timelineTitle => 'Cronologie';
  @override
  String get timelineChronology => 'Ordinea faptelor';
  @override
  String get timelinePlot => 'Intrigă';
  @override
  String get timelineCompact => 'Compact';
  @override
  String get timelineToScale => 'La scară';
  @override
  String get timelineOutOfOrder => 'Povestită în altă ordine';
  @override
  String get timelineNoDate => 'Fără dată';
  @override
  String get timelineAbout =>
      'Dă o dată unei note și va fi aici, în ordinea în care se întâmplă '
      'lucrurile.';
  @override
  String get timelineChanged =>
      'Nu s-a făcut: nota s-a schimbat. Încearcă din nou.';
  @override
  String get timelineBoth => 'Fapte și intrigă';
  @override
  String get timelinePresent => 'Prezent';
  @override
  String get timelineTwice => 'În două scene deodată';
  @override
  String get timelineSetTime => 'Setează o oră';
  @override
  String get timelineRows => 'Rânduri…';
  @override
  String get timelineAllRows => 'Toate';
  @override
  String get novelUntil => 'Până la';
  @override
  String get novelWhen => 'Când';
  @override
  String get novelPov => 'Punct de vedere';
  @override
  String get novelStatus => 'Stare';
  @override
  String get novelPortrait => 'Portret';
  @override
  String get novelRole => 'Rol';
  @override
  String get novelAge => 'Vârstă';
  @override
  String get novelBorn => 'Naștere';
  @override
  String get novelHome => 'Locuiește în';
  @override
  String get novelWants => 'Vrea';
  @override
  String get novelFears => 'Se teme de';
  @override
  String get novelTies => 'Legături';
  @override
  String get novelPicture => 'Imagine';
  @override
  String get novelIdea => 'Idee';
  @override
  String get novelDraft => 'Ciornă';
  @override
  String get novelRevision => 'Revizuire';
  @override
  String get novelDone => 'Gata';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Aliat';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Cum vorbește';
  @override
  String get novelChanges => 'Ce se schimbă';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” are nevoie dedesubt de setările sale, de exemplu label: Nume';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tip de câmp necunoscut “$name”; tipurile sunt: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'setare necunoscută “$name”; un câmp are: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: are nevoie de o listă, de exemplu [a, b]';
  @override
  String get newWhiteboardHere => 'Tablou alb nou aici';
  @override
  String get newWhiteboardTitle => 'Tablou alb nou';
  @override
  String get newWhiteboardDefault => 'Tabloul meu alb';
  @override
  String get whiteboardChangedSize => 'Dimensiune schimbată';
  @override
  String get whiteboardChangedText => 'Text schimbat';
  @override
  String get whiteboardChangedColor => 'Culoare schimbată';
  @override
  String get whiteboardChangedName => 'Redenumit';
  @override
  String get whiteboardChangedFile => 'Alt fișier';
  @override
  String get whiteboardChangedPart => 'Altă parte a fișierului';
  @override
  String get whiteboardChangedAddress => 'Altă adresă';
  @override
  String get whiteboardChangedBackground => 'Fundal schimbat';
  @override
  String get whiteboardChangedKind => 'Alt fel de card';
  @override
  String get whiteboardChangedOther => 'Alte detalii schimbate';
  @override
  String get whiteboardChangedLabel => 'Etichetă schimbată';
  @override
  String get whiteboardChangedCards => 'Între alte carduri';
  @override
  String get whiteboardChangedEnds => 'Laturi sau capete schimbate';
  @override
  String get whiteboardEmpty => 'Acest tablou alb este gol.';
  @override
  String get whiteboardUnreadable => 'Acest tablou alb nu a putut fi citit.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name”: un text a fost schimbat în două locuri. Sunt păstrate ambele, '
      'unul lângă altul.';
  @override
  String get whiteboardChangedOnDisk =>
      'Alt program a schimbat acest tablou alb. Acea versiune este păstrată în '
      'istoric.';
  @override
  String get whiteboardSaveFailed =>
      'Tabloul alb nu a putut fi salvat. Niman va încerca din nou.';
  @override
  String get whiteboardGone =>
      'Acest tablou alb nu mai este pe disc. Conținutul lui rămâne aici.';
  @override
  String get whiteboardSaveAgain => 'Salvează din nou';
  @override
  String get whiteboardAddText => 'Adaugă un card de text';
  @override
  String get whiteboardFit => 'Potrivește la ecran';
  @override
  String get whiteboardCards => 'Carduri';
  @override
  String get whiteboardArrows => 'Săgeți';
  @override
  String get whiteboardTurnUndoNotice =>
      'Cardul este din nou text; nota rămâne în bibliotecă.';
  @override
  String get whiteboardIdTwice =>
      'Nu s-a modificat: alt card sau altă săgeată din fișier are același id.';
  @override
  String get whiteboardOutsideGroups => 'În afara grupurilor';
  @override
  String get whiteboardNoteMissing => 'Nota nu a fost găsită';
  @override
  String get whiteboardLookFor => 'Caut-o';
  @override
  String whiteboardInGroup(String group) => 'În $group';
  @override
  String whiteboardArrowTo(String names) => 'Săgeată spre $names';
  @override
  String whiteboardArrowFrom(String names) => 'Săgeată dinspre $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Săgeată în ambele sensuri cu $names';
  @override
  String whiteboardArrowLine(String names) => 'Linie spre $names';
  @override
  String get whiteboardConnectCard => 'Leagă de alt card';
  @override
  String get whiteboardMoveToGroup => 'Mută în alt grup';
  @override
  String get whiteboardAddToGroup => 'Adaugă un card aici';
  @override
  String get whiteboardAddHere => 'Adaugă în mijlocul ecranului';
  @override
  String get whiteboardAddLibraryNote => 'Notă sau fișier din bibliotecă';
  @override
  String get whiteboardAddSystemFile => 'Imagine sau fișier';
  @override
  String get whiteboardAddFromLibrary => 'Adaugă o notă sau un fișier';
  @override
  String get whiteboardFindFile => 'Caută note și fișiere';
  @override
  String get whiteboardAlreadyHere => 'Este deja pe acest tablou alb';
  @override
  String get whiteboardEditText => 'Editează textul';
  @override
  String get whiteboardFileMissing => 'Fișierul nu a fost găsit';
  @override
  String get whiteboardKindText => 'Text';
  @override
  String get whiteboardKindNote => 'Notă';
  @override
  String get whiteboardKindPicture => 'Imagine';
  @override
  String get whiteboardKindBook => 'Carte';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Benzi desenate';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Tablou alb';
  @override
  String get whiteboardKindFile => 'Fișier';
  @override
  String get whiteboardKindPage => 'Pagină web';
  @override
  String get whiteboardKindGroup => 'Grup';
  @override
  String get whiteboardKindOther => 'Card';
  @override
  String get whiteboardEmptyText => 'Text gol';
  @override
  String get whiteboardUnnamedGroup => 'Grup fără nume';
  @override
  String get whiteboardOpenAddressTitle => 'Deschizi cu altă aplicație?';
  @override
  String get whiteboardOpenAddressBody =>
      'Această adresă nu este o pagină web. O va deschide altă aplicație:';
  @override
  String get whiteboardConnectPrompt => 'Atinge cardul spre care duce';
  @override
  String get whiteboardAddCard => 'Adaugă';
  @override
  String get whiteboardGroupName => 'Numele grupului';
  @override
  String get whiteboardArrowLabel => 'Eticheta săgeții';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Săgeată de la „$from” la „$to”';
  @override
  String get whiteboardArrowHeadStart => 'Vârf la început';
  @override
  String get whiteboardArrowHeadEnd => 'Vârf la sfârșit';
  @override
  String get whiteboardConnect => 'Leagă';
  @override
  String whiteboardConnectFrom(String name) => 'De la „$name”';
  @override
  String get whiteboardBringToFront => 'Adu în față';
  @override
  String get whiteboardSendToBack => 'Trimite în spate';
  @override
  String get whiteboardTurnIntoNote => 'Transformă în notă';
  @override
  String get whiteboardCopyCards => 'Copiază cardurile';
  @override
  String get whiteboardPaste => 'Lipește';
  @override
  String get whiteboardColorCyan => 'Cyan';
  @override
  String get whiteboardChooseText => 'Alege textul';
  @override
  String whiteboardTextsTwice(int count) =>
      'Texte păstrate de două ori: $count';
  @override
  String whiteboardChosen(int count) => 'Selectate: $count';
  @override
  String get whiteboardFirstText => 'Primul text';
  @override
  String get whiteboardSecondText => 'Al doilea text';
  @override
  String get whiteboardMergedAlready => 'Deja îmbinat';
  @override
  String get whiteboardFromElsewhere => 'Din altă parte';
  @override
  String get whiteboardExportPdf => 'Exportă ca PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom la 100%';
  @override
  String get whiteboardNameNewNote => 'Numele notei';
  @override
  String get whiteboardWebAddress => 'Adresa paginii';
  @override
  String get whiteboardSelectionLabel => 'Ce este selectat';
  @override
  String get kanbanColumnTodo => 'De făcut';
  @override
  String get kanbanColumnDoing => 'În lucru';
  @override
  String get kanbanColumnDone => 'Finalizat';
  @override
  String get showKanbanTooltip => 'Arată panoul';
  @override
  String get kanbanAddCard => 'Adaugă un card';
  @override
  String get kanbanAddColumn => 'Adaugă o coloană';
  @override
  String get kanbanCardHint => 'Titlul cardului';
  @override
  String get kanbanColumnHint => 'Numele coloanei';
  @override
  String get kanbanCardActions => 'Acțiuni card';
  @override
  String get kanbanColumnActions => 'Acțiuni coloană';
  @override
  String get kanbanDeleteColumn => 'Șterge coloana';
  @override
  String get kanbanMoveLeft => 'Mută la stânga';
  @override
  String get kanbanMoveRight => 'Mută la dreapta';
  @override
  String get kanbanMoveUp => 'Mută în sus';
  @override
  String get kanbanMoveDown => 'Mută în jos';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Card $position din $total, coloana $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Mutat în $column, poziția $position din $total';
  @override
  String get kanbanMoveTo => 'Mută în…';
  @override
  String get kanbanLongPressHint => 'Ține apăsat pe un card pentru a-l muta';
  @override
  String get kanbanEmptyColumn => 'Niciun card în această coloană';
  @override
  String get kanbanEditCard => 'Editează cardul';
  @override
  String get kanbanSetLimit => 'Setează limita de carduri…';
  @override
  String get kanbanClearLimit => 'Elimină limita';
  @override
  String get kanbanLimitHint => 'Numărul maxim de carduri din coloană';
  @override
  String get kanbanCollapseColumn => 'Restrânge coloana';
  @override
  String get kanbanExpandColumn => 'Extinde coloana';
  @override
  String get kanbanUnsorted => 'Fără coloană';
  @override
  String get kanbanQueryNoColumns =>
      'Adaugă o listă columns: în frontmatter pentru a stabili coloanele '
      'tablei.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Nicio notă nu are încă eticheta #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Deschide $path';
  @override
  String get tasksForNoteTitle => 'Sarcinile acestei note';
  @override
  String get tasksForNoteEmpty => 'Nicio sarcină nu trimite la această notă';
  @override
  String get tasksForNoteNew => 'Sarcină nouă';
  @override
  String get tasksForNoteNewHere => 'Sarcină nouă pentru această notă';
  @override
  String get moveToTasks => 'Mută în sarcini';
  @override
  String get moveToTasksConfirm => 'Mută';
  @override
  String get movedToTasksOne => 'Mutat în sarcini';
  @override
  String movedToTasks(int n) => 'Mutate $n în sarcini';
  @override
  String get moveToTasksHasSubItems => 'Are subelemente — mutați-le mai întâi';
  @override
  String get moveToTasksNeedsItem => 'Puneți cursorul pe un element cu casetă';
  @override
  String get moveToTasksSubtitle =>
      'Transformă elementele cu casetă în sarcini și le scoate din notă';
  @override
  String get todoBlockTitle => 'Sarcini';
  @override
  String get todoBlockLinkedHere => 'legate aici';
  @override
  String todoBlockLinkedTo(String note) => 'legate de $note';
  @override
  String todoBlockProject(String name) => 'proiect $name';
  @override
  String todoBlockContext(String name) => 'context $name';
  @override
  String todoBlockTag(String name) => 'etichetă $name';
  @override
  String viewNot(String what) => 'nu $what';
  @override
  String viewWith(String what) => 'cu „$what”';
  @override
  String viewWithout(String what) => 'fără „$what”';
  @override
  String get todoBlockDueOverdue => 'întârziate';
  @override
  String get todoBlockDueToday => 'termen azi';
  @override
  String todoBlockDueWithin(int days) => 'termen în următoarele $days zile';
  @override
  String todoBlockDueOn(String date) => 'termen $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'termen de la $from la $to';
  @override
  String todoBlockPriority(String range) => 'prioritate $range';
  @override
  String get todoBlockDoneOnly => 'terminate';
  @override
  String get todoBlockOpenAndDone => 'deschise și terminate';
  @override
  String get todoBlockSortPriority => 'după prioritate';
  @override
  String get todoBlockSortFile => 'în ordinea fișierului';
  @override
  String todoBlockUnknownKey(String key) => 'Cheie necunoscută $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Cheie necunoscută $key — ați vrut să scrieți $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Nu se poate citi „$value” pentru $key. Se așteaptă: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key are nevoie de o valoare';
  @override
  String get todoBlockNoColon => 'Se așteaptă „cheie: valoare”';
  @override
  String todoBlockRepeatedKey(String key) => '$key este dată de două ori';
  @override
  String todoBlockLine(int n) => 'Linia $n a blocului';
  @override
  String todoBlockNoNote(String name) => 'Nicio notă nu se potrivește cu $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Mai multe note se potrivesc cu $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) =>
      n == 1 ? 'în fiecare zi' : 'la fiecare $n ${_de(n)}zile';
  @override
  String recurWeeks(int n) =>
      n == 1 ? 'în fiecare săptămână' : 'la fiecare $n ${_de(n)}săptămâni';
  @override
  String recurMonths(int n) =>
      n == 1 ? 'în fiecare lună' : 'la fiecare $n ${_de(n)}luni';
  @override
  String recurYears(int n) =>
      n == 1 ? 'în fiecare an' : 'la fiecare $n ${_de(n)}ani';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'în fiecare zi lucrătoare'
      : 'la fiecare $n ${_de(n)}zile lucrătoare';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['prima', 'a doua', 'a treia', 'a patra', 'ultima'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, de la termen';
  @override
  String get todoRepeat => 'Repetă';
  @override
  String get todoRepeatNever => 'Niciodată';
  @override
  String get todoRepeatCustom => 'Personalizat…';
  @override
  String get recurEvery => 'La fiecare';
  @override
  String get recurUnitDays => 'Zile';
  @override
  String get recurUnitWeeks => 'Săptămâni';
  @override
  String get recurUnitMonths => 'Luni';
  @override
  String get recurUnitYears => 'Ani';
  @override
  String get recurFromDueDate => 'De la termen';
  @override
  String get recurFromCompletion => 'De la finalizare';

  @override
  String get settingsSectionDictionaries => 'Dicționare';

  @override
  String get dictionariesIntro =>
      'Sensurile se caută în dicționare păstrate pe acest dispozitiv, câte '
      'unul pentru fiecare limbă. O căutare nu merge niciodată online.';

  @override
  String get dictionariesInstalled => 'Instalate';

  @override
  String get dictionariesDownload => 'Descarcă un dicționar';

  @override
  String get dictionariesSearchHint => 'Caută o limbă';

  @override
  String get dictionariesNoneInstalled => 'Niciun dicționar instalat încă.';

  @override
  String get dictionariesUnavailable =>
      'Nu există încă dicționare de descărcat.';

  @override
  String get dictionariesNoMatch => 'Nicio limbă nu corespunde căutării.';

  @override
  String get dictionariesAllInstalled =>
      'Toate dicționarele disponibile sunt instalate.';

  @override
  String dictionaryDefinitions(String language) => 'Definiții: $language';

  @override
  String dictionaryServes(String languages) => 'Pentru $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Ștergi dicționarul $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Eliberează $size. Îl poți descărca din nou.';

  @override
  String get dictionaryUnpacking => 'Se dezarhivează…';

  @override
  String dictionaryIndexing(int percent) =>
      'Se construiește indexul… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Nu poate fi folosit: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Dicționarul $language nu a putut fi șters: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Limba unui PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'Un PDF nu spune în ce limbă este: se folosește prima limbă de '
      'ortografie a bibliotecii, până o schimbi în panoul de sensuri. '
      'Alegerea se păstrează pentru acel fișier.';

  @override
  String get dictionaryNotice =>
      'Dicționarele sunt în folderul de date al aplicației, nu în '
      'bibliotecă: nu se sincronizează și nu sunt notițe. Indexul unui '
      'dicționar se reconstruiește singur dacă este șters.';

  @override
  String get dictionaryLicense =>
      'Texte din Wiktionary, CC BY-SA 4.0 și GFDL, extrase cu wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Indexul nu a putut fi construit: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Definiție';

  @override
  String get lookUpSelectWord =>
      'Selectați un cuvânt pentru a-i vedea definiția';

  @override
  String get lookUpCopy => 'Copiază definiția';

  @override
  String get lookUpAnnotate => 'Adnotează cu definiția';

  @override
  String get lookUpLanguageTitle => 'Caută în';

  @override
  String get lookUpBack => 'Înapoi la căutarea anterioară';

  @override
  String lookUpFromForm(String form) => 'Din „$form”';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Din „$form”, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => 'Formă de „$lemma” ($tags)';

  @override
  String lookUpFormOfPlain(String lemma) => 'Formă de „$lemma”';

  @override
  String get lookUpForms => 'Forme';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Scris și „$spelling”';

  @override
  String get lookUpDefinitionEnglish => 'Definiție în engleză';

  @override
  String get lookUpDidYouMean => 'Ai vrut să spui';

  @override
  String get lookUpNearby => 'Intrări apropiate';

  @override
  String lookUpNoDefinition(String language) => '$language · fără definiție';

  @override
  String lookUpNotFound(String language) =>
      'Dicționar $language: nicio intrare pentru aceasta și nicio formă din '
      'care să fie derivată.';

  @override
  String lookUpNoPack(String language) =>
      'Pe acest dispozitiv nu există niciun dicționar $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Descarcă $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'sau schimbă limba';

  @override
  String lookUpNoPackOffered(String language) =>
      'Nu este încă disponibil la descărcare niciun dicționar $language.';

  @override
  String lookUpUnavailable(String language) =>
      'Dicționarul $language nu poate fi folosit.';

  @override
  String get lookUpOpenSettings => 'Deschide dicționarele din Setări';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'substantiv',
    'name': 'substantiv propriu',
    'verb': 'verb',
    'adj': 'adjectiv',
    'adv': 'adverb',
    'pron': 'pronume',
    'det': 'determinant',
    'prep': 'prepoziție',
    'postp': 'postpoziție',
    'conj': 'conjuncție',
    'intj': 'interjecție',
    'num': 'numeral',
    'article': 'articol',
    'particle': 'particulă',
    'prefix': 'prefix',
    'suffix': 'sufix',
    'phrase': 'locuțiune',
    'proverb': 'proverb',
    'abbrev': 'abreviere',
    'contraction': 'contragere',
    'masculine': 'masculin',
    'feminine': 'feminin',
    'neuter': 'neutru',
    'common': 'gen comun',
    'singular': 'singular',
    'plural': 'plural',
    'dual': 'dual',
    'first-person': 'persoana I',
    'second-person': 'persoana a II-a',
    'third-person': 'persoana a III-a',
    'present': 'prezent',
    'past': 'trecut',
    'future': 'viitor',
    'imperfect': 'imperfect',
    'preterite': 'perfect simplu',
    'participle': 'participiu',
    'infinitive': 'infinitiv',
    'gerund': 'gerunziu',
    'indicative': 'indicativ',
    'subjunctive': 'conjunctiv',
    'conditional': 'condițional',
    'imperative': 'imperativ',
    'comparative': 'comparativ',
    'superlative': 'superlativ',
    'diminutive': 'diminutiv',
    'nominative': 'nominativ',
    'accusative': 'acuzativ',
    'genitive': 'genitiv',
    'dative': 'dativ',
    'definite': 'hotărât',
    'indefinite': 'nehotărât',
    'active': 'activ',
    'passive': 'pasiv',
    'alternative': 'formă alternativă',
  };

  @override
  String get shortcutReaderSection => 'Citirea cărților și a fișierelor PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Diagramă de flux nouă';
  @override
  String get diagramBuilderTitleSequence => 'Diagramă de secvență nouă';
  @override
  String get diagramBuilderTitlePie => 'Diagramă circulară nouă';
  @override
  String get diagramBuilderTitleMindMap => 'Hartă mentală nouă';
  @override
  String get diagramBuilderEditTitleMindMap => 'Editează harta mentală';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Hartă mentală. Subiecte: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Adaugă un subiect sub acesta';
  @override
  String get diagramBuilderAddTopicBeside => 'Adaugă un subiect lângă acesta';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Ștergi acest subiect?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Dacă îl ștergi, se șterg și subiectele de sub el: $count.';
  @override
  String get diagramBuilderShapePlain => 'Fără contur';
  @override
  String get diagramBuilderShapeCloud => 'Nor';
  @override
  String get diagramBuilderShapeBang => 'Explozie';
  @override
  String get diagramBuilderTitleGantt => 'Diagramă Gantt nouă';
  @override
  String get diagramBuilderEditTitleGantt => 'Editează diagrama Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Diagramă Gantt. Sarcini: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Adaugă o sarcină ca să vezi diagrama.';
  @override
  String get diagramBuilderAddTask => 'Sarcină';
  @override
  String get diagramBuilderAddTaskAfter => 'Adaugă o sarcină după aceasta';
  @override
  String get diagramBuilderTaskStarts => 'Începe';
  @override
  String get diagramBuilderTaskEnds => 'Se termină';
  @override
  String get diagramBuilderTaskPrevious => 'Când se termină precedenta';
  @override
  String get diagramBuilderTaskOnDate => 'La o dată';
  @override
  String diagramBuilderTaskUntil(String name) => 'Până începe: $name';
  @override
  String get diagramBuilderTaskLasts => 'Durează';
  @override
  String get diagramBuilderTaskHours => 'Ore';
  @override
  String get diagramBuilderTaskMinutes => 'Minute';
  @override
  String diagramBuilderTaskDateInvalid(String format) => 'Scrie-o ca $format';
  @override
  String get diagramBuilderTaskProgress => 'Progres';
  @override
  String get diagramBuilderTaskPlanned => 'Planificată';
  @override
  String get diagramBuilderTaskActive => 'În curs';
  @override
  String get diagramBuilderTaskDone => 'Gata';
  @override
  String get diagramBuilderTaskCritical => 'Critică';
  @override
  String get diagramBuilderTaskMilestone => 'Jalon';
  @override
  String get diagramBuilderDaysOff => 'Zile libere';
  @override
  String get diagramBuilderDayOff => 'Dată';
  @override
  String get diagramBuilderAxisFormat => 'Datele de pe axă';
  @override
  String get diagramBuilderTitleTimeline => 'Cronologie nouă';
  @override
  String get diagramBuilderEditTitleTimeline => 'Editează cronologia';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Cronologie. Perioade: $periods. Evenimente: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Adaugă o perioadă ca să vezi cronologia.';
  @override
  String get diagramBuilderAddPeriod => 'Perioadă';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Ștergi această perioadă?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Dacă o ștergi, se șterg și evenimentele ei: $count.';
  @override
  String get diagramBuilderTitleState => 'Diagramă de stări nouă';
  @override
  String get diagramBuilderEditTitleState => 'Editează diagrama de stări';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagramă de stări. Stări: $states. Săgeți: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Adaugă o stare ca să vezi diagrama.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stări $count';
  @override
  String get diagramBuilderAddState => 'Stare';
  @override
  String get diagramBuilderAddStateAfter => 'Adaugă o stare după aceasta';
  @override
  String get diagramBuilderAddStateBeside => 'Adaugă o stare lângă aceasta';
  @override
  String get diagramBuilderShapeStart => 'Început';
  @override
  String get diagramBuilderShapeEnd => 'Sfârșit';
  @override
  String get diagramBuilderShapeFork => 'Ramificare sau unire';
  @override
  String get diagramBuilderNoStates => 'Nicio stare încă. Adaugă una mai jos.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Nicio săgeată încă. Unește două stări cu Săgeată.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Ștergi această stare?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stări în grup: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Niciun grup încă. Un grup este o stare care conține altele.';
  @override
  String diagramBuilderNoteOn(String name) => 'Notă despre: $name';
  @override
  String get diagramBuilderClose => 'Închide';
  @override
  String get diagramBuilderInsert => 'Inserează';
  @override
  String get diagramBuilderDiscardTitle => 'Renunți la această diagramă?';
  @override
  String get diagramBuilderDiscardBody =>
      'Ce ai făcut aici nu este încă în notă.';
  @override
  String get diagramBuilderDiscard => 'Renunță';
  @override
  String get diagramBuilderKeepEditing => 'Continuă editarea';
  @override
  String get diagramBuilderPreviewCaption =>
      'Desenat de Niman, așa cum va apărea în notă';
  @override
  String get diagramBuilderMermaidText => 'Text Mermaid';
  @override
  String get diagramBuilderFit => 'Potrivește în vedere';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Diagramă de flux. Pași: $steps. Săgeți: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagramă de secvență. Participanți: $participants. Mesaje și note: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Diagramă circulară. Felii: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Adaugă un pas ca să vezi diagrama de flux.';
  @override
  String get diagramBuilderEmptySequence =>
      'Adaugă un participant ca să vezi diagrama.';
  @override
  String get diagramBuilderEmptyPie =>
      'Adaugă o felie cu o valoare peste zero ca să vezi diagrama.';
  @override
  String get diagramBuilderCannotDraw => 'Încă nu se poate desena.';
  @override
  String get diagramBuilderMore => 'Mai multe acțiuni';
  @override
  String get diagramBuilderDragHandle => 'Trage pentru a reordona';
  @override
  String get diagramBuilderLabel => 'Etichetă';
  @override
  String get diagramBuilderText => 'Text';
  @override
  String get diagramBuilderFrom => 'De la';
  @override
  String get diagramBuilderTo => 'La';
  @override
  String get diagramBuilderTitle => 'Titlu';
  @override
  String get diagramBuilderShowValues => 'Arată valorile';
  @override
  String get diagramBuilderSlices => 'Felii';
  @override
  String diagramBuilderTotal(String total) => '$total în total';
  @override
  String get diagramBuilderAddSlice => 'Felie';
  @override
  String get diagramBuilderValue => 'Valoare';
  @override
  String get diagramBuilderValueDown => 'Scade valoarea';
  @override
  String get diagramBuilderValueUp => 'Crește valoarea';
  @override
  String get diagramBuilderValueInvalid => 'Introdu un număr peste zero';
  @override
  String get diagramBuilderDirection => 'Direcție';
  @override
  String get diagramBuilderDirectionDown => 'Jos';
  @override
  String get diagramBuilderDirectionRight => 'Dreapta';
  @override
  String get diagramBuilderDirectionUp => 'Sus';
  @override
  String get diagramBuilderDirectionLeft => 'Stânga';
  @override
  String diagramBuilderStepsTab(int count) => 'Pași $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Săgeți $count';
  @override
  String get diagramBuilderAddStep => 'Pas';
  @override
  String get diagramBuilderAddChoice => 'Alegere';
  @override
  String get diagramBuilderAddArrow => 'Săgeată';
  @override
  String get diagramBuilderShape => 'Formă';
  @override
  String get diagramBuilderShapeBox => 'Casetă';
  @override
  String get diagramBuilderShapeRounded => 'Casetă rotunjită';
  @override
  String get diagramBuilderShapePill => 'Pastilă';
  @override
  String get diagramBuilderShapeChoice => 'Alegere';
  @override
  String get diagramBuilderShapeCircle => 'Cerc';
  @override
  String get diagramBuilderNoSteps => 'Niciun pas încă. Adaugă unul mai jos.';
  @override
  String get diagramBuilderNoArrows =>
      'Nicio săgeată încă. Unește doi pași cu Săgeată.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Ștergi acest pas?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Dacă îl ștergi, se șterg și săgețile care îl ating: $arrows.';
  @override
  String get diagramBuilderEdit => 'Editează';
  @override
  String get diagramBuilderNewArrow => 'Săgeată nouă';
  @override
  String get diagramBuilderEditArrow => 'Editează săgeata';
  @override
  String get diagramBuilderSwap => 'Inversează De la și La';
  @override
  String get diagramBuilderLine => 'Linie';
  @override
  String get diagramBuilderLineSolid => 'Continuă';
  @override
  String get diagramBuilderLineDotted => 'Punctată';
  @override
  String get diagramBuilderLineThick => 'Groasă';
  @override
  String get diagramBuilderLineHidden => 'Ascunsă';
  @override
  String get diagramBuilderEnds => 'Capete';
  @override
  String get diagramBuilderEndsArrow => 'Săgeată';
  @override
  String get diagramBuilderEndsBoth => 'În ambele sensuri';
  @override
  String get diagramBuilderEndsNone => 'Niciunul';
  @override
  String get diagramBuilderEndsCircle => 'Cerc';
  @override
  String get diagramBuilderEndsCross => 'Cruce';
  @override
  String get diagramBuilderArrowAdd => 'Adaugă săgeata';
  @override
  String get diagramBuilderArrowSave => 'Salvează';
  @override
  String get diagramBuilderAddAfter => 'Adaugă un pas după acesta';
  @override
  String get diagramBuilderAddBeside => 'Adaugă un pas lângă acesta';

  @override
  String get diagramBuilderDrawingTab => 'Desen';

  @override
  String get diagramBuilderListTab => 'Listă';

  @override
  String get diagramBuilderDragToConnect => 'Trage pentru a conecta';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Adaugă un participant după acesta';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Cerc dublu';
  @override
  String get diagramBuilderShapeSubroutine => 'Subproces';
  @override
  String get diagramBuilderShapeDatabase => 'Bază de date';
  @override
  String get diagramBuilderShapeHexagon => 'Hexagon';
  @override
  String get diagramBuilderShapeFlag => 'Steag';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Paralelogram înclinat la dreapta';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paralelogram înclinat la stânga';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapez';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapez răsturnat';
  @override
  String get diagramBuilderColour => 'Culoare';
  @override
  String get diagramBuilderColourNone => 'Niciuna';
  @override
  String get diagramBuilderColourGrey => 'Gri';
  @override
  String get diagramBuilderColourRed => 'Roșu';
  @override
  String get diagramBuilderColourOrange => 'Portocaliu';
  @override
  String get diagramBuilderColourYellow => 'Galben';
  @override
  String get diagramBuilderColourGreen => 'Verde';
  @override
  String get diagramBuilderColourTeal => 'Turcoaz';
  @override
  String get diagramBuilderColourBlue => 'Albastru';
  @override
  String get diagramBuilderColourPurple => 'Violet';
  @override
  String get diagramBuilderColourOther => 'Alta…';
  @override
  String get diagramBuilderColourCustom => 'Personalizată';
  @override
  String diagramBuilderColourClass(String name) => 'Clasă: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupuri $count';
  @override
  String get diagramBuilderGroup => 'Grup';
  @override
  String get diagramBuilderGroupNone => 'Fără grup';
  @override
  String get diagramBuilderGroupNew => 'Grup nou';
  @override
  String diagramBuilderGroupSteps(int count) => 'Pași în grup: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Niciun grup încă. Un grup este un chenar cu titlu în jurul unor pași.';
  @override
  String get diagramBuilderDirectionAsChart => 'La fel ca diagrama';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Elimini acest grup?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Conținutul lui rămâne. Se elimină și săgețile care ating grupul: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Ștergi unele săgeți?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'O săgeată nu poate atinge un grup gol și nici nu poate uni un grup cu '
      'ce se află în el. Săgeți de șters: $arrows.';
  @override
  String get diagramBuilderKept => 'Păstrat așa cum este scris';
  @override
  String diagramBuilderKeptAfter(String name) => 'După: $name';
  @override
  String get diagramBuilderKeptAtStart => 'La început';
  @override
  String get diagramBuilderBlock => 'Bloc';
  @override
  String get diagramBuilderBlockAlt => 'Alternative';
  @override
  String get diagramBuilderBlockOpt => 'Opțional';
  @override
  String get diagramBuilderBlockLoop => 'Buclă';
  @override
  String get diagramBuilderBlockPar => 'În paralel';
  @override
  String get diagramBuilderBlockCritical => 'Critic';
  @override
  String get diagramBuilderBlockBreak => 'Întrerupere';
  @override
  String get diagramBuilderBlockRect => 'Fundal colorat';
  @override
  String get diagramBuilderBlockSection => 'Secțiune';
  @override
  String get diagramBuilderBlockAddSection => 'Adaugă o secțiune';
  @override
  String diagramBuilderBlockEnd(String block) => 'Sfârșitul blocului: $block';
  @override
  String get diagramBuilderBlockWrap => 'Pune într-un bloc';
  @override
  String get diagramBuilderActivationStart => 'Devine activ';
  @override
  String get diagramBuilderActivationEnd => 'Nu mai este activ';
  @override
  String get diagramBuilderActivity => 'Activitate';
  @override
  String get diagramBuilderActivityNone => 'Nicio schimbare';
  @override
  String get diagramBuilderActivityReceiver => 'Destinatarul devine activ';
  @override
  String get diagramBuilderActivitySender => 'Expeditorul nu mai este activ';
  @override
  String get diagramBuilderActivityStray =>
      'Nu era activ aici, așa că alte aplicații Mermaid refuză această '
      'diagramă.';
  @override
  String get diagramBuilderNumbering => 'Numerele mesajelor';
  @override
  String get diagramBuilderNumberingOn => 'Afișate de aici';
  @override
  String get diagramBuilderNumberingOff => 'Ascunse de aici';
  @override
  String get diagramBuilderNumberingStart => 'Primul număr';
  @override
  String get diagramBuilderNumberingStep => 'Increment';
  @override
  String get diagramBuilderBox => 'Chenar';
  @override
  String get diagramBuilderBoxNone => 'Fără chenar';
  @override
  String get diagramBuilderBoxNew => 'Chenar nou';
  @override
  String get diagramBuilderParticipants => 'Cine participă';
  @override
  String get diagramBuilderParticipant => 'Participant';
  @override
  String get diagramBuilderActor => 'Actor';
  @override
  String get diagramBuilderName => 'Nume';
  @override
  String get diagramBuilderMoveLeft => 'Mută la stânga';
  @override
  String get diagramBuilderMoveRight => 'Mută la dreapta';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Elimini acest participant?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Dacă îl elimini, se elimină și mesajele și notele care îl menționează: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Elimină';
  @override
  String get diagramBuilderMessages => 'Mesaje, în ordine';
  @override
  String get diagramBuilderNoMessages => 'Niciun mesaj încă.';
  @override
  String get diagramBuilderAddMessage => 'Mesaj';
  @override
  String get diagramBuilderAddNote => 'Notă';
  @override
  String get diagramBuilderReply => 'Răspuns';
  @override
  String get diagramBuilderMessageKind => 'Stilul săgeții';
  @override
  String get diagramBuilderMsgRequest => 'Cerere';
  @override
  String get diagramBuilderMsgLine => 'Linie';
  @override
  String get diagramBuilderMsgDashedLine => 'Linie întreruptă';
  @override
  String get diagramBuilderMsgCross => 'Cruce';
  @override
  String get diagramBuilderMsgDashedCross => 'Cruce întreruptă';
  @override
  String get diagramBuilderMsgAsync => 'Asincron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asincron întrerupt';
  @override
  String get diagramBuilderNotePlacement => 'Unde';
  @override
  String get diagramBuilderNoteLeft => 'În stânga';
  @override
  String get diagramBuilderNoteRight => 'În dreapta';
  @override
  String get diagramBuilderNoteOver => 'Deasupra';
  @override
  String get diagramBuilderNoteAcross => 'Peste, până la';
  @override
  String get diagramBuilderNoteAcrossNone => 'Doar unul';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Editează diagrama de flux';
  @override
  String get diagramBuilderEditTitleSequence => 'Editează diagrama de secvență';
  @override
  String get diagramBuilderEditTitlePie => 'Editează diagrama circulară';
  @override
  String get diagramBuilderSave => 'Salvează';
  @override
  String get diagramEdit => 'Editează diagrama';
  @override
  String get diagramEditAsText => 'Editează ca text';
  @override
  String get diagramSaveImage => 'Salvează ca imagine';
  @override
  String get diagramRefusedTitle => 'Această diagramă nu poate fi editată aici';
  @override
  String diagramRefusedLine(int line, String reason) => 'Linia $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Această diagramă are prea multe rânduri pentru a fi editată comod aici. '
      'Editeaz-o ca text.';
  @override
  String get diagramRefusedNested =>
      'Această diagramă se află într-un citat sau într-o listă, unde editorul '
      'vizual nu o poate atinge. Editeaz-o ca text.';
  @override
  String get diagramChangedTitle => 'Diagrama s-a schimbat';
  @override
  String get diagramChangedBody =>
      'Diagrama din notă nu este cea pe care ai deschis-o: a fost modificată '
      'între timp. Salvarea ar suprascrie acea modificare.';
  @override
  String get diagramChangedAddBelow => 'Adaugă dedesubt ca diagramă nouă';
  @override
  String get diagramIssueComment =>
      'Conține un comentariu (o linie care începe cu %%).';
  @override
  String get diagramIssueDirective => 'Conține o directivă %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Conține un bloc front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Conține o linie de stil pe care editorul vizual nu o poate asocia cu '
      'ceea ce stilizează (class sau linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Conține un subgraph pe care editorul vizual nu îl poate păstra: unul '
      'cu un nume deja folosit, unul gol cu o săgeată spre el sau o direcție '
      'în afara oricărui subgraph.';
  @override
  String get diagramIssueBlock =>
      'Conține un else, and, option sau end care nu se potrivește cu blocul '
      'său.';
  @override
  String get diagramIssueGroup =>
      'Conține un box gol sau care cuprinde mai mult decât participanți '
      'alăturați.';
  @override
  String get diagramIssueLifeline =>
      'Un participant este creat sau distrus pe parcurs (create sau destroy).';
  @override
  String get diagramIssueMetadata =>
      'Conține text de accesibilitate pe care editorul vizual nu îl păstrează.';
  @override
  String get diagramIssueEdge =>
      'O săgeată este scrisă într-un stil pe care editorul vizual nu îl oferă.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Ceva este definit de două ori, în două moduri diferite.';
  @override
  String get diagramIssueMessageArrow =>
      'Un mesaj folosește o săgeată pe care editorul vizual nu o oferă.';
  @override
  String get diagramIssueNotePlacement =>
      'O notă este plasată pe participanți într-un mod pe care editorul vizual '
      'nu îl oferă.';
  @override
  String get diagramIssueIdentifier => 'Un id nu poate fi păstrat ca atare.';
  @override
  String get diagramIssueValue =>
      'O felie are o valoare care nu este peste zero.';
  @override
  String get diagramIssueUnknownStatement =>
      'Editorul vizual nu cunoaște această instrucțiune.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid nu poate citi această linie.';
  @override
  String get diagramIssueWrongKind =>
      'Nu există un formular pentru acest tip de diagramă.';
  @override
  String get diagramIssueNotEquivalent =>
      'Editorul vizual nu a putut scrie diagrama înapoi exact așa cum este '
      'desenată.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Necesită cursorul într-o diagramă circulară, o diagramă de flux sau o '
      'diagramă de secvență';
  @override
  String get commandNeedReadsAloud =>
      'Necesită un dispozitiv care poate citi cu voce tare';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Pagina $page din $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Paginile $first–$last din $pages · $percent%';
  @override
  String get comicLookTitle => 'Aspectul benzilor desenate';
  @override
  String get comicMoreTooltip => 'Mai multe pentru această bandă desenată';
  @override
  String get comicProgressHint =>
      'Atingeți sau trageți pentru a merge la o pagină';
  @override
  String get comicAppliesTo => 'Se aplică la';
  @override
  String get comicScopeThis => 'Această bandă desenată';
  @override
  String get comicScopeLibrary =>
      'Toate benzile desenate din această bibliotecă';
  @override
  String get comicScopeDevice => 'Toate benzile desenate deschise din exterior';
  @override
  String comicScopeThisHint(String name) =>
      '$name: aceste alegeri se aplică doar aici.';
  @override
  String get comicScopeLibraryHint =>
      'Punctul de pornire al fiecărei benzi desenate din această bibliotecă.';
  @override
  String get comicScopeDeviceHint =>
      'Punctul de pornire al fiecărei benzi desenate deschise din afara unei '
      'biblioteci, pe acest dispozitiv.';
  @override
  String get comicModeTitle => 'Citire';
  @override
  String get comicModePages => 'O pagină pe rând';
  @override
  String get comicModeStream => 'Flux continuu';
  @override
  String get comicWidthTitle => 'Lățimea paginilor';
  @override
  String get comicWidthAutomatic => 'Automată';
  @override
  String get comicWidthCustom => 'Personalizată';
  @override
  String get comicWidthWindow => 'Toată fereastra';
  @override
  String get comicWidthHint => 'Pe un ecran mai îngust, paginile îl umplu.';
  @override
  String get comicAxisTitle => 'Paginile se întorc';
  @override
  String get comicAxisHorizontal => 'Orizontal';
  @override
  String get comicAxisVertical => 'Vertical';
  @override
  String get comicDirectionTitle => 'Direcție';
  @override
  String get comicDirectionLtr => 'De la stânga la dreapta';
  @override
  String get comicDirectionRtl => 'De la dreapta la stânga';
  @override
  String get comicSpreadsTitle => 'Pagini alăturate';
  @override
  String get comicSpreadsNever => 'Niciodată';
  @override
  String get comicSpreadsWide => 'Pe ecran lat';
  @override
  String get comicSpreadsAlways => 'Întotdeauna';
  @override
  String get comicCoverAloneTitle => 'Coperta singură';
  @override
  String get comicCoverAloneHint =>
      'Mută perechile cu o pagină, dacă paginile duble nu se potrivesc.';
  @override
  String get comicRecognisedManga => 'Recunoscută ca manga după ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Recunoscută ca webtoon';
  @override
  String get comicRecognisedStrips => 'Paginile sale sunt benzi lungi';
  @override
  String get comicUseLibraryLook => 'Folosește aspectul bibliotecii';
  @override
  String get comicUseDeviceLook =>
      'Folosește aspectul benzilor desenate deschise din exterior';
  @override
  String get comicLookSubtitle => 'Pagini sau flux, direcție, temă';
  @override
  String comicPageLabel(int page) => 'Pagina $page';
  @override
  String get comicCopyAreaLink => 'Copiază linkul către această zonă';
  @override
  String get annotationPictureHint =>
      'Imaginea intră în notă, salvată în dosarul de '
      'atașamente, cu linkul înapoi aici.';
  @override
  String get annotationPictureFailed =>
      'Nu s-a putut crea o imagine pentru această adnotare.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Cataloage';
  @override
  String get shelfYourLibrary => 'biblioteca ta';
  @override
  String get featureOffCatalogs =>
      'Dezactivat: doar cărțile bibliotecii înseși';
  @override
  String get shelfAddCatalog => 'Adaugă catalog';
  @override
  String get shelfNoCatalogs =>
      'Încă nu există cataloage. Adaugă unul ca să-i răsfoiești cărțile.';
  @override
  String get catalogEdit => 'Editează';
  @override
  String get catalogEditTitle => 'Editare catalog';
  @override
  String get catalogRemove => 'Elimină';
  @override
  String catalogRemoveTitle(String name) => 'Elimini „$name”?';
  @override
  String get catalogRemoveBody =>
      'Catalogul este eliminat din bibliotecă pe toate dispozitivele, iar '
      'parola lui de pe acesta. Cărțile deja descărcate rămân.';
  @override
  String get catalogAddressLabel => 'Adresa catalogului';
  @override
  String get catalogName => 'Nume';
  @override
  String get catalogPasswordNote =>
      'Parola rămâne pe acest dispozitiv, în stocarea sigură a sistemului. '
      'Numele, adresa și utilizatorul catalogului circulă împreună cu '
      'biblioteca: celelalte dispozitive cer doar parola.';
  @override
  String get catalogTry => 'Încearcă';
  @override
  String get catalogAdd => 'Adaugă';
  @override
  String get catalogPlainWarning =>
      'Adresa este http://: parola și cărțile circulă necriptate. E în regulă '
      'într-o rețea de acasă sau printr-un VPN.';
  @override
  String catalogFound(String title) => 'Catalog OPDS „$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'Catalog OPDS „$title”. Cere utilizator și parolă.';
  @override
  String get catalogNeedsCredentials => 'Catalogul cere utilizator și parolă.';
  @override
  String get catalogCredentialsRefused =>
      'Catalogul nu a acceptat acest utilizator și această parolă.';
  @override
  String get catalogNotOpds => 'Adresa răspunde, dar nu cu un catalog OPDS.';
  @override
  String get catalogNotFound => 'La această adresă nu există nimic.';
  @override
  String get catalogUnreachable => 'Catalogul nu poate fi accesat.';
  @override
  String get catalogAddressEmpty => 'Introdu adresa catalogului.';
  @override
  String get catalogAddressScheme =>
      'Adresa trebuie să înceapă cu http:// sau https://.';
  @override
  String get catalogAddressCredentials =>
      'Nu pune utilizatorul și parola în adresă: au câmpuri proprii.';
  @override
  String get catalogAddressInvalid => 'Aceasta nu este o adresă web.';
  @override
  String catalogPasswordTitle(String name) => 'Parola pentru „$name”';
  @override
  String catalogPasswordPrompt(String user) =>
      'Acest dispozitiv nu are încă parola pentru $user. Va rămâne aici, în '
      'stocarea sigură a sistemului.';
  @override
  String get catalogEnterPassword => 'Introdu parola';
  @override
  String get catalogBack => 'Înapoi';
  @override
  String get catalogSearchHint => 'Caută în catalog';
  @override
  String get catalogEmpty => 'Nu este nimic aici.';
  @override
  String get catalogMoreFailed => 'Pagina următoare nu a putut fi încărcată.';
  @override
  String get catalogStateDrm => 'Protejat prin DRM: Niman nu îl poate deschide';
  @override
  String get catalogStateNoFormat =>
      'Niciun format pe care Niman să-l poată deschide';
  @override
  String catalogDownloading(String percent) => 'Se descarcă $percent%';
  @override
  String get catalogDownloadingUnknown => 'Se descarcă…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'nu se deschide în Niman';
  @override
  String catalogFromCatalog(String name) => 'Din catalogul $name';
  @override
  String get catalogDownloadIntoLibrary => 'Descarcă în bibliotecă';
  @override
  String get tabShelf => 'Cărți';
  @override
  String get shelfInLibrary => 'În bibliotecă';
  @override
  String shelfFromCatalog(String name) => 'din $name';
  @override
  String get shelfFromACatalog => 'dintr-un catalog';
  @override
  String get shelfReading => 'În lectură';
  @override
  String get shelfAll => 'Toate';
  @override
  String get shelfFound => 'Găsite';
  @override
  String get shelfUnread => 'Necitite';
  @override
  String get shelfRead => 'Citite';
  @override
  String get shelfComics => 'Benzi desenate';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Stare de lectură';
  @override
  String get shelfRating => 'Notă';
  @override
  String get shelfRatingAny => 'Orice notă';
  @override
  String get shelfRated => 'Cu notă';
  @override
  String get shelfUnrated => 'Fără notă';
  @override
  String shelfStarsAtLeast(int stars) => '$stars stele sau mai multe';
  @override
  String shelfStars(int stars) => '$stars din 5 stele';

  @override
  String shelfChapters(int count) => '$count cap.';
  @override
  String get shelfWithReview => 'Cu recenzie';
  @override
  String get shelfWithHighlights => 'Cu evidențieri';
  @override
  String get shelfOrigin => 'Origine';
  @override
  String get shelfOriginAny => 'Orice origine';
  @override
  String get shelfInFolderOnly => 'Doar în dosar';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Orice autor';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Orice serie';
  @override
  String get shelfFindName => 'Caută un nume';
  @override
  String get shelfYourRating => 'Evaluarea ta';
  @override
  String get shelfRatingHint => 'Atinge din nou steaua aleasă ca să o elimini';
  @override
  String get shelfReview => 'Recenzie';
  @override
  String get shelfReviewHint => 'Ce părere ai?';
  @override
  String get shelfReviewWhere =>
      'Se păstrează la începutul notei de adnotări a cărții';
  @override
  String shelfReadOn(String date) => 'Citită pe $date';
  @override
  String get shelfMarkRead => 'Marchează ca citită';
  @override
  String get shelfMarkUnread => 'Marchează ca necitită';
  @override
  String get shelfReadAgain => 'Citește din nou de la început';
  @override
  String get shelfBookDetails => 'Despre carte';
  @override
  String get shelfVerdictFailed => 'Nota cărții nu a putut fi scrisă';
  @override
  String get shelfSaveCopy => 'Salvează o copie…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'A eșuat pentru $failed din $total cărți';
  @override
  String get shelfTrashOff =>
      'Coșul este dezactivat: o carte ștearsă aici nu ar mai putea fi '
      'recuperată';
  @override
  String get shelfOpenPlace => 'Deschide locul';
  @override
  String get shelfSearch => 'Caută în cărți';
  @override
  String get shelfSearchHint => 'Titlu sau autor';
  @override
  String get shelfSort => 'Sortează după';
  @override
  String get shelfSortLastRead => 'Ultima citire';
  @override
  String get shelfSortUnread => 'Necitite mai întâi';
  @override
  String get shelfSortTitle => 'Titlu';
  @override
  String get shelfSortAdded => 'Data adăugării';
  @override
  String get shelfSortChapters => 'Capitole';
  @override
  String get shelfFilters => 'Filtre';
  @override
  String get shelfClearFilters => 'Șterge filtrele';
  @override
  String get shelfNoBooks =>
      'Încă nu există cărți. EPUB-urile, PDF-urile și benzile desenate din '
      'bibliotecă apar aici.';
  @override
  String get shelfNoMatch => 'Nicio carte nu se potrivește cu aceste filtre.';
  @override
  String get shelfLoadFailed => 'Cărțile nu au putut fi citite.';
  @override
  String get catalogStorageFull => 'Pe acest dispozitiv nu mai este loc.';
  @override
  String get catalogStorageFailed =>
      'În dosarul bibliotecii nu se poate scrie.';
  @override
  String get catalogDownloadNotBook => 'Catalogul nu a trimis o carte.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '„$title” nu a fost descărcată. $reason';
  @override
  String get booksFolderDefault => 'Cărți';
  @override
  String get unknownAuthorFolder => 'Autor necunoscut';
  @override
  String get catalogDownloadFolderTitle => 'Dosarul descărcărilor';
  @override
  String get catalogDownloadFolderHint =>
      'Cărțile ajung aici, câte un dosar pentru fiecare autor.';
  @override
  String get catalogReadOnline => 'Citește online';
  @override
  String get catalogPageNotPicture => 'Catalogul nu a trimis o imagine.';
  @override
  String get catalogPagesNotListed =>
      'Catalogul nu a trimis lista paginilor acestei benzi desenate.';
  @override
  String get catalogPublicTitle => 'Cataloage publice';
  @override
  String get catalogPublicAdded => 'Adăugat';
  @override
  String get catalogPublicGutenberg =>
      'Cărți gratuite din domeniul public, în multe limbi';
  @override
  String get catalogPublicTextos =>
      'Clasici ai literaturii, gratuit, în spaniolă';
  @override
  String get catalogPublicWolneLektury =>
      'Literatură poloneză gratuită și lecturi școlare';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Cum';
  @override
  String get convertWhere => 'Unde';
  @override
  String get convertHowBooks => 'Cum, pentru cărți';
  @override
  String get convertHowFile => 'Un fișier pentru fiecare notă';
  @override
  String get convertHowFileDetail => 'Subdosarele rămân ca sunt';
  @override
  String get convertHowBook => 'O carte';
  @override
  String get convertHowBookDetail => 'Fiecare notă e un capitol';
  @override
  String get convertHowZip => 'Totul într-un singur zip';
  @override
  String get convertHowZipDetail => 'Un singur fișier de trimis';
  @override
  String get convertHowOnePdf => 'Un singur PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Fiecare notiță pe o pagină nouă, întâi cuprinsul';
  @override
  String get convertReasonPdfTooLarge =>
      'Notițele sunt prea mari pentru un singur PDF. Fă un zip.';
  @override
  String get convertPerChapterBooks => 'Un dosar pentru fiecare carte';
  @override
  String get convertWhereOutsideFiles =>
      'Într-un dosar nou, într-un loc la alegere';
  @override
  String get convertWhereOutsideMixed =>
      'Doar fișierele notelor; cărțile și paginile devin note în bibliotecă';
  @override
  String convertWhereLibraryAt(String folder) =>
      'În $folder · atinge pentru a schimba';
  @override
  String get convertWhereBeside => 'Lângă originale';
  @override
  String get convertWhereBesideDetail => 'Fiecare rezultat lângă fișierul său';
  @override
  String convertLeftOut(String names) => 'Nimic de convertit, omise: $names';
  @override
  String convertKindNotes(int n) => 'Note: $n';
  @override
  String convertKindBooks(int n) => 'Cărți: $n';
  @override
  String convertKindPages(int n) => 'Pagini web: $n';
  @override
  String get convertOriginalsStay => 'Originalele rămân unde sunt.';
  @override
  String get convertCounting => 'Se numără notele…';
  @override
  String get convertNoNotes => 'Aici nu există nicio notă de convertit.';
  @override
  String get convertReasonUnreadable => 'Fișierul nu a putut fi citit.';
  @override
  String get convertReasonPrint => 'Pagina nu a putut fi tipărită.';
  @override
  String get convertReasonOther => 'Ceva nu a mers bine cu acest fișier.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Oprește';
  @override
  String get convertStopping => 'Se oprește…';
  @override
  String get convertPaused => 'În pauză cât timp aplicația e în fundal';
  @override
  String get convertPreparing => 'Se pregătește…';
  @override
  String get convertBusy => 'O altă conversie rulează deja.';
  @override
  String get convertReportDone => 'Conversie terminată';
  @override
  String get convertReportProblems => 'Unele fișiere nu au fost convertite';
  @override
  String get convertReportStopped => 'Conversie oprită';
  @override
  String get convertReportNone => 'Nimic nu a fost convertit';
  @override
  String convertReportConverted(int n) => 'Convertite: $n';
  @override
  String convertReportIn(String place) => 'În $place';
  @override
  String convertReportFailed(int n) => 'Neconvertite: $n';
  @override
  String convertReportNotReached(int n) => 'Neprelucrate: $n';
  @override
  String get convertReportDiskFull =>
      'Discul e plin, așa că restul nu a fost convertit.';
  @override
  String get convertReportNoEngine =>
      'Imprimanta PDF a dispărut, așa că restul nu a fost convertit.';
  @override
  String get convertClose => 'Închide';
  @override
  String get convertNeedsLibrary =>
      'Deschide o bibliotecă pentru a converti fișiere.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Conversia a eșuat: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Convertește…';
  @override
  String get convertLibraryCommand => 'Convertește biblioteca…';
  @override
  String get convertBookCommand => 'Convertește o carte…';
  @override
  String get convertPageCommand => 'Convertește o pagină web…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Atașamente';
  @override
  String get attachmentsManage => 'Gestionează atașamentele';
  @override
  String get attachmentsManageSubtitle =>
      'Toate fișierele bibliotecii, cu dimensiunea și notele care le folosesc';
  @override
  String attachmentsSummary(int count, String size) => count == 1
      ? '$count fișier, $size'
      : '$count ${_de(count)}fișiere, $size';
  @override
  String get attachmentsNone => 'Încă nu există atașamente';
  @override
  String get attachmentsImages => 'Imagini';
  @override
  String get attachmentsAudio => 'Sunet';
  @override
  String get attachmentsDocuments => 'Documente';
  @override
  String get attachmentsOther => 'Altele';
  @override
  String get attachmentsUnused => 'Nefolosite';
  @override
  String get attachmentsDuplicates => 'Duplicate';
  @override
  String attachmentUsedIn(int notes) => notes == 1
      ? 'Folosit în $notes notă'
      : 'Folosit în $notes ${_de(notes)}note';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes notă' : '$notes ${_de(notes)}note';
  @override
  String get attachmentNotUsed => 'Nefolosit';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count fișier nefolosit, $size'
      : '$count ${_de(count)}fișiere nefolosite, $size';
  @override
  String get attachmentsUnusedNone => 'Toate fișierele sunt folosite';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteca este încă în curs de citire. Fișierele nefolosite apar '
      'când se termină.';
  @override
  String get attachmentsUnusedBooks =>
      'Cărțile, PDF-urile și benzile desenate nu apar niciodată aici.';
  @override
  String get attachmentNoUse => 'Nicio utilizare găsită';
  @override
  String get attachmentsCheckFirst => 'De verificat';
  @override
  String get attachmentsCheckFirstHint =>
      'Niciun link nu duce aici, dar o notă are numele în text.';
  @override
  String attachmentNamedIn(String note) => 'Menționat în $note';
  @override
  String get attachmentNamedInTrash => 'Menționat într-o notă din coș';
  @override
  String attachmentsTrashed(int count) => 'Mutate în coș: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Ștergi definitiv $count fișier ($size)?'
      : 'Ștergi definitiv $count ${_de(count)}fișiere ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Coșul este dezactivat în această bibliotecă, deci nu vor putea fi '
      'recuperate. Versiunile vechi ale notelor nu sunt verificate: una '
      'le-ar putea menționa încă.';
  @override
  String attachmentsKept(int count) =>
      'Păstrate, pentru că sunt folosite: $count';
  @override
  String get attachmentsNotSaved =>
      'O notă deschisă nu a putut fi salvată, așa că nu s-a mutat nimic.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grup, $size de recuperat'
      : '$groups ${_de(groups)}grupuri, $size de recuperat';
  @override
  String get attachmentsDuplicatesHint =>
      'Fișierele de aceeași dimensiune sunt citite și comparate.';
  @override
  String get attachmentsDuplicatesFind => 'Caută duplicate';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Se citesc fișierele: $done din $total';
  @override
  String get attachmentsDuplicatesNone => 'Niciun fișier nu se repetă';
  @override
  String attachmentIdentical(int count, String size) =>
      'Fișiere identice: $count, câte $size fiecare';
  @override
  String get attachmentKeepOne => 'Păstrează unul';
  @override
  String get attachmentsKeepOneHint =>
      'Notele care folosesc celelalte copii vor trimite la cea păstrată, iar '
      'copiile ajung în coș.';
  @override
  String get attachmentsStayTitle => 'Unele copii rămân';
  @override
  String get attachmentUsedElsewhere => 'Folosit în afara notelor';
  @override
  String get attachmentNameUnsure => 'Numele nu poate fi căutat';
  @override
  String get attachmentsUnusedUnread =>
      'Nu toate fișierele au putut fi citite, așa că nu se poate spune care '
      'sunt nefolosite. Nu s-a mutat nimic.';
  @override
  String attachmentFrees(String size) => 'Eliberează $size';
  @override
  String get attachmentStayLink =>
      'Un link către fișier nu a putut fi schimbat';
  @override
  String get attachmentStayNamed => 'Un text îi conține încă numele';
  @override
  String get attachmentStayChanged => 'Nu mai este același fișier';
  @override
  String get attachmentStayFile => 'Fișierul nu a putut fi mutat';
  @override
  String attachmentsUndoLeft(int count) => 'Nu au putut fi restaurate: $count';
  @override
  String attachmentsUnread(int count) => 'Nu au putut fi citite: $count';

  @override
  String get renameRulesTitle => 'Redenumește cu reguli';

  @override
  String get renameRulesHint => 'Regulile se aplică de sus în jos.';

  @override
  String get renameRulesRecipe => 'Rețetă';

  @override
  String get renameRulesRecipeDateFirst => 'Data la început';

  @override
  String get renameRulesRecipeNumbered => 'Numerotate în ordine';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autorul la început';

  @override
  String get renameRulesRecipeNone => 'Fără reguli';

  @override
  String get renameRulesRecipeSave => 'Salvează ca rețetă';

  @override
  String get renameRulesRecipeDelete => 'Șterge rețeta';

  @override
  String get renameRulesRuleClean => 'Curăță';

  @override
  String get renameRulesRuleDate => 'Dată';

  @override
  String get renameRulesRuleCase => 'Majuscule';

  @override
  String get renameRulesRuleNumber => 'Numerotare';

  @override
  String get renameRulesCleanUnderscores => 'Liniuțe jos în spații';

  @override
  String get renameRulesCleanSpaces => 'Spații în plus';

  @override
  String get renameRulesCleanCopies => '„(1)” al copiilor';

  @override
  String get renameRulesCleanAccents => 'Accente';

  @override
  String get renameRulesDateFormat => 'Scrie-o așa';

  @override
  String get renameRulesDateNone => 'Scoate-o';

  @override
  String get renameRulesPlace => 'Unde';

  @override
  String get renameRulesPlaceStart => 'La început';

  @override
  String get renameRulesPlaceEnd => 'La sfârșit';

  @override
  String get renameRulesPlaceStay => 'Unde este';

  @override
  String get renameRulesCaseSentence => 'Prima literă mare';

  @override
  String get renameRulesCaseTitle => 'Fiecare Cuvânt Cu Majusculă';

  @override
  String get renameRulesCaseLower => 'totul cu litere mici';

  @override
  String get renameRulesCaseUpper => 'TOTUL CU MAJUSCULE';

  @override
  String get renameRulesFindBroken =>
      'Expresia nu este completă: regula așteaptă.';

  @override
  String get renameRulesTooSlow => 'Expresia durează prea mult: schimb-o.';

  @override
  String get renameRulesNumberFrom => 'Începe de la';

  @override
  String get renameRulesNumberDigits => 'Cifre';

  @override
  String get renameRulesTwins => 'Dacă două fișiere ar avea același nume';

  @override
  String get renameRulesTwinsNumber => 'Adaugă 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Păstrează numele vechi';

  @override
  String get renameRulesTwinNumbered => 'Nume ocupat: numerotat';

  @override
  String get renameRulesTwinLeft => 'Nume ocupat: rămâne la fel';

  @override
  String renameRulesLinksFollow(int count) => 'Linkuri care vor urma: $count';

  @override
  String get renameRulesNothing => 'Niciun nume nu se schimbă';

  @override
  String renameRulesDone(int count) => 'Redenumite: $count';

  @override
  String get renameRulesUndoAll => 'Anulează tot';

  @override
  String get renameRulesUndone => 'Numele sunt din nou ca înainte.';

  @override
  String get renameRulesRules => 'Reguli';

  @override
  String get renameRulesExample => 'Dintr-un exemplu';

  @override
  String get renameRulesExampleHint =>
      'Scrie un nume așa cum îl vrei: Niman găsește regulile care îl dau.';

  @override
  String get renameRulesExampleAnother => 'Alt exemplu';

  @override
  String get renameRulesExampleFound => 'Reguli găsite';

  @override
  String get renameRulesExampleNone =>
      'Nicio regulă nu dă acest nume: e doar pentru acest fișier.';

  @override
  String get renameRulesExampleEdit => 'Editează regulile';

  @override
  String get renameRulesEmpty => 'Nicio regulă: alege o rețetă sau adaugă una.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Server Niman';
  @override
  String get srvPreview =>
      'Serverul Niman este nou: funcționează, dar este încă în probă. '
      'Fișierele tale rămân ca întotdeauna pe fiecare dispozitiv; păstrează o '
      'copie de siguranță.';
  @override
  String get srvAddress => 'Adresă sau link';
  @override
  String get srvAddressAbout =>
      'Adresa propriului tău server sau un link primit: o invitație ori unul '
      'creat pe alt dispozitiv al tău.';
  @override
  String get srvContinue => 'Continuă';
  @override
  String get srvSetupAbout =>
      'Acest server este nou. La pornire a afișat un cod de configurare: cine '
      'îl introduce devine proprietarul serverului.';
  @override
  String get srvSetupCode => 'Cod de configurare';
  @override
  String get srvYourName => 'Numele tău, așa cum îl văd ceilalți';
  @override
  String get srvRecoverAbout =>
      'Acest server este deja folosit. Ca să intri cu acest dispozitiv, '
      'creează un link pe alt dispozitiv al tău (Sincronizare, „Dispozitivele '
      'tale”, „Adaugă un dispozitiv”) sau introdu aici codul de recuperare.';
  @override
  String srvInvited(String from, String title) =>
      '$from partajează „$title” cu tine';
  @override
  String get srvJoinMerges =>
      'Ce este în această bibliotecă și ce este pe server devin una. Nu se '
      'șterge nimic: unde un fișier diferă, alegi tu.';
  @override
  String get srvChooseLibrary => 'Ce bibliotecă';
  @override
  String get srvNewLibrary => 'Această bibliotecă, nouă pe server';
  @override
  String srvCopiedLibrary(String path) =>
      'O copie a bibliotecii așa cum era: $path';
  @override
  String get srvRecoveryTitle => 'Cod de recuperare';
  @override
  String get srvRecoveryBody =>
      'Notele tale sunt criptate și serverul nu le poate deschide. Dacă îți '
      'pierzi toate dispozitivele, acest cod este singura cale înapoi. '
      'Scrie-l pe hârtie; cine îl are poate citi tot.';
  @override
  String get srvRecoveryKept => 'L-am notat';
  @override
  String get srvRecoveryAbout =>
      'Singura cale înapoi dacă îți pierzi toate dispozitivele';
  @override
  String get srvRecoveryMissing =>
      'Încă nenotat: fără el, dacă pierzi dispozitivele, pierzi și ce este pe '
      'server';
  @override
  String get srvLinkQr => 'Linkul ca un cod QR';
  @override
  String get srvRoleOwner => 'Proprietar';
  @override
  String get srvRoleOwnerAbout =>
      'Citește, scrie și hotărăște cine mai participă';
  @override
  String get srvRoleEditor => 'Poate scrie';
  @override
  String get srvRoleEditorAbout => 'Citește și modifică tot';
  @override
  String get srvRoleReader => 'Poate citi';
  @override
  String get srvRoleReaderAbout => 'Citește și nu poate modifica nimic';
  @override
  String get srvPeople => 'Persoane';
  @override
  String srvYou(String name) => '$name (tu)';
  @override
  String get srvThroughLibrary => 'din bibliotecă';
  @override
  String get srvInvite => 'Invită pe cineva';
  @override
  String get srvInviteAbout => 'Un link pentru o persoană, valabil trei zile';
  @override
  String get srvInviteRole => 'Ce poate face?';
  @override
  String srvInviteTitle(String title) => 'Invitație la „$title”';
  @override
  String get srvInviteBody =>
      'Trimite acest link unei singure persoane: funcționează o dată, în cel '
      'mult trei zile. Se lipește în Niman, la Sincronizare, Server Niman.';
  @override
  String get srvChangeRole => 'Schimbă ce poate face';
  @override
  String srvRemovePersonTitle(String name) => 'Elimini $name?';
  @override
  String get srvRemovePersonBody =>
      'De acum nu mai primește nimic nou. Ce are deja pe dispozitive rămâne '
      'acolo.';
  @override
  String get srvLeave => 'Părăsește această bibliotecă';
  @override
  String get srvLeaveAbout =>
      'Nu se mai sincronizează cu acest dispozitiv. Fișierele tale de aici '
      'rămân.';
  @override
  String get srvDevices => 'Dispozitivele tale';
  @override
  String get srvDevicesAbout => 'Adaugă altul sau elimină unul pierdut';
  @override
  String get srvThisDevice => 'Acest dispozitiv';
  @override
  String get srvUnnamedDevice => 'Un dispozitiv fără nume';
  @override
  String srvSeen(String when) => 'Ultima dată aici: $when';
  @override
  String get srvAddDevice => 'Adaugă un dispozitiv';
  @override
  String get srvAddDeviceAbout =>
      'Un link pentru alt dispozitiv al tău, valabil o jumătate de oră';
  @override
  String get srvAddDeviceBody =>
      'Deschide Niman pe celălalt dispozitiv, la Sincronizare, Server Niman, '
      'și lipește acest link sau îndreaptă camera spre el. Dă acces la tot ce '
      'ai pe server: nu-l trimite nimănui.';
  @override
  String get srvRemoveDevice => 'Elimină acest dispozitiv';
  @override
  String get srvRemoveDeviceBody =>
      'Nu se mai poate sincroniza, iar cheile tale se schimbă. Primești un '
      'cod de recuperare nou: cel vechi nu mai funcționează.';
  @override
  String get srvConnected => 'Conectat';
  @override
  String get srvNotConnected => 'Neconectat';
  @override
  String get srvSharedFolder => 'Dosar partajat';
  @override
  String get srvSharedNote => 'Notă partajată';
  @override
  String get srvShareAction => 'Partajează…';
  @override
  String get srvShare => 'Partajează';
  @override
  String srvShareTitle(String name) => 'Partajezi „$name”?';
  @override
  String get srvShareFolderBody =>
      'Rămâne unde este în biblioteca ta, cu tot ce conține. Apoi inviți '
      'persoane, fiecare să citească sau să scrie.';
  @override
  String get srvShareNoteBody =>
      'Rămâne unde este în biblioteca ta, iar imaginile pe care le arată merg '
      'cu ea. Apoi inviți persoane, fiecare să citească sau să scrie.';
  @override
  String get srvUnshare => 'Nu mai partaja';
  @override
  String get srvUnshareAbout =>
      'Toți ceilalți pierd accesul; ce au deja pe dispozitive rămâne acolo. '
      'În biblioteca ta nu se schimbă nimic.';
  @override
  String get srvPage => 'Pagina serverului';
  @override
  String get srvPageAbout =>
      'Starea, statisticile și setările serverului, în browser';
  @override
  String get srvLiveTitle => 'Scriere împreună, în direct';
  @override
  String get srvLiveAbout =>
      'Când o notă este deschisă în două locuri, fiecare vede literele și '
      'cursorul celuilalt';
  @override
  String srvLiveWith(String names) => 'Aici acum: $names';
  @override
  String get srvReadOnly => 'Poți citi această notă, dar nu o poți modifica';
  @override
  String get srvPlainTitle => 'Copie lizibilă pe server';
  @override
  String get srvPlainAbout =>
      'Serverul scrie fișierele și într-un dosar, pentru a le deschide și a '
      'le salva. Cine administrează serverul le poate citi.';
  @override
  String get srvPlainOff =>
      'Dosarul este șters de pe server, iar biblioteca primește o cheie nouă.';
  @override
  String get srvVersions => 'Pe server';
  @override
  String get srvVersionsAbout => 'Versiuni de pe toate dispozitivele';
  @override
  String get srvDeleted => 'Șterse pe server';
  @override
  String get srvDeletedAbout =>
      'Fișiere șterse de pe orice dispozitiv, de recuperat';
  @override
  String srvRestored(String path) => 'Restaurat: $path';
  @override
  String get srvEraseBody =>
      'Fișierul și toate versiunile lui sunt șterse de pe server și nimeni nu '
      'le mai poate recupera.';
  @override
  String get srvNothing => 'Nimic aici';
  @override
  String get srvErrorOffline => 'Serverul nu răspunde.';
  @override
  String get srvErrorNoAccount =>
      'Serverul nu cunoaște acest dispozitiv sau nu îl mai cunoaște.';
  @override
  String get srvErrorLinkGone =>
      'Acest link a fost deja folosit sau este prea vechi. Cere altul.';
  @override
  String get srvErrorWrongCode => 'Acest cod nu este bun sau nu mai este.';
  @override
  String get srvErrorWrongRecovery =>
      'Acesta nu este un cod de recuperare al acestui server.';
  @override
  String get srvErrorAlreadySetUp => 'Acest server are deja un proprietar.';
  @override
  String get srvErrorAlreadyIn => 'Ești deja înăuntru.';
  @override
  String get srvErrorLastOwner =>
      'Trebuie să existe cel puțin un proprietar. Fă mai întâi proprietar pe '
      'altcineva.';
  @override
  String get srvErrorCreating =>
      'Pe acest server doar proprietarul poate adăuga biblioteci. Cere o '
      'invitație.';
  @override
  String get srvErrorFull => 'Biblioteca nu mai are spațiu pe server.';
  @override
  String get srvErrorSharedAlready =>
      'Ceva din interior este deja partajat. Oprește mai întâi acea partajare.';
  @override
  String get srvErrorRights => 'Nu poți face asta aici.';
  @override
  String get srvErrorVersion =>
      'Versiunile aplicației și serverului sunt prea îndepărtate. '
      'Actualizeaz-o pe cea mai veche.';
  @override
  String get srvErrorNotAServer =>
      'La această adresă nu există un server Niman.';
  @override
  String srvErrorOther(String why) => 'Nu a funcționat: $why';
  @override
  String get sealTitle => 'Criptare pe acest dispozitiv';
  @override
  String get sealAbout =>
      'Fișierele acestei biblioteci sunt criptate pe acest dispozitiv și '
      'numai Niman le deschide, cu o parolă.';
  @override
  String get sealAboutOthers =>
      'Alte programe nu le mai pot deschide aici, iar numele fișierelor și '
      'dosarelor pot fi citite în continuare. Celelalte dispozitive ale tale '
      'și serverul nu se schimbă.';
  @override
  String get sealAboutForget =>
      'Fără parolă nimeni nu mai poate deschide aceste fișiere. Noteaz-o.';
  @override
  String get sealAboutLess =>
      'Widgeturile nu arată nimic din această bibliotecă, iar mementourile nu '
      'spun despre ce este vorba.';
  @override
  String get sealAgain => 'Parola din nou';
  @override
  String get sealDiffer => 'Cele două parole nu sunt la fel.';
  @override
  String get sealShort => 'Folosește cel puțin 8 caractere.';
  @override
  String get sealWrong => 'Aceasta nu este parola.';
  @override
  String get sealKeep => 'Deschide fără să întrebe pe acest dispozitiv';
  @override
  String get sealKeepAbout =>
      'Cheia este păstrată de sistem. Cine poate folosi acest dispozitiv '
      'poate deschide biblioteca.';
  @override
  String get sealStart => 'Criptează biblioteca';
  @override
  String get sealWorking => 'Se criptează fișierele';
  @override
  String get sealOpening => 'Se elimină criptarea';
  @override
  String get sealWait =>
      'Lasă Niman deschis. Dacă se întrerupe, nu se pierde nimic: continuă la '
      'următoarea deschidere a bibliotecii.';
  @override
  String sealProgress(String done, String all) => '$done din $all fișiere';
  @override
  String get sealDone => 'Biblioteca este criptată.';
  @override
  String get sealUndone => 'Biblioteca nu mai este criptată.';
  @override
  String sealLeft(String files) =>
      'Aceste fișiere nu au putut fi modificate și sunt cum erau: $files';
  @override
  String sealAsk(String name) => '„$name” este criptată';
  @override
  String get sealOthers => 'Alte biblioteci';
  @override
  String get sealLock => 'Blochează acum';
  @override
  String get sealLockAbout => 'Închide biblioteca și cere parola data viitoare';
  @override
  String get sealChange => 'Schimbă parola';
  @override
  String get sealNew => 'Parolă nouă';
  @override
  String get sealChanged => 'Parola a fost schimbată.';
  @override
  String get sealStop => 'Elimină criptarea';
  @override
  String get sealStopAbout =>
      'Cine poate folosi acest dispozitiv va putea citi din nou fișierele.';
  @override
  String get sealReminder => 'Un memento';
  @override
  String get sealReminderAbout => 'Deschide Niman ca să îl citești.';
  @override
  String get sealCopied =>
      'Aceasta este o copie lizibilă: ce modifici în ea nu se întoarce în '
      'bibliotecă.';
  @override
  String srvOutside(String files) =>
      'Notele din el arată fișiere care nu sunt în el: $files. Cei cu care îl '
      'partajezi nu le-ar vedea.';
  @override
  String get srvBringIn => 'Mută-le în el și partajează';
  @override
  String get srvShareWithout => 'Partajează fără ele';
  @override
  String srvMoveIn(String folder) =>
      '„$folder” este partajat: toți cei din el vor vedea ce muți acolo.';
  @override
  String srvMoveOut(String folder) =>
      '„$folder” este partajat: ce scoți din el dispare pentru cei cu care îl '
      'partajezi.';
  // End of the sync server.
}

/// The "de" Romanian puts between a number from 20 up and what it counts:
/// 2 zile, 19 zile, 20 de zile.
String _de(int n) => n % 100 == 0 || n % 100 >= 20 ? 'de ' : '';
