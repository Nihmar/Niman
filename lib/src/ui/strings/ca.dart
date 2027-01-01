// The Catalan strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class CatalanStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'gener',
    'febrer',
    'març',
    'abril',
    'maig',
    'juny',
    'juliol',
    'agost',
    'setembre',
    'octubre',
    'novembre',
    'desembre',
  ];
  @override
  List<String> get monthNamesShort => const [
    'gen',
    'febr',
    'març',
    'abr',
    'maig',
    'juny',
    'jul',
    'ag',
    'set',
    'oct',
    'nov',
    'des',
  ];
  @override
  List<String> get weekdayNames => const [
    'dilluns',
    'dimarts',
    'dimecres',
    'dijous',
    'divendres',
    'dissabte',
    'diumenge',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'dl',
    'dt',
    'dc',
    'dj',
    'dv',
    'ds',
    'dg',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Paperera';
  @override
  String get trashOpenTitle => 'Obre la paperera';
  @override
  String get trashUseTitle => 'Fes servir la paperera';
  @override
  String get trashSubtitle => 'Si està desactivat, esborrar és definitiu';
  @override
  String get trashAutoEmptyTitle => 'Buidatge automàtic de la paperera';
  @override
  String get trashAutoEmptySubtitle =>
      'Les supressions antigues desapareixen per sempre en obrir la biblioteca';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Mai'
      : days == 1
      ? '1 dia'
      : '$days dies';
  @override
  String get debugLogsTitle => 'Registres de depuració';
  @override
  String get debugLogsSubtitle =>
      'Registra els esdeveniments de l’app en un búfer de memòria';
  @override
  String get lineNumbersTitle => 'Numeros de línia';
  @override
  String get lineNumbersSubtitle =>
      'Mostra la columna de numeros de línia a l’editor de notes';
  @override
  String get readableLineLengthTitle => 'Longitud de línia llegible';
  @override
  String get readableLineLengthSubtitle =>
      'Mantén el text de la nota en una columna centrada en lloc de tota '
      'l’amplada de la finestra';
  @override
  String get noteColumnWidthTitle => 'Amplada de la columna';
  @override
  String get noteColumnWidthSubtitle =>
      'L’amplada de la columna de la nota; 100% és la predeterminada';
  @override
  String get keyboardOnOpenTitle => 'Teclat en obrir';
  @override
  String get keyboardOnOpenSubtitle =>
      'Mostra el teclat tan bon punt s’obre una nota. Si està desactivat, amb '
      'el primer toc.';
  @override
  String get editorKindSource => 'Font Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'El text amb els seus símbols, com ara # i **';
  @override
  String get editorKindWysiwygSubtitle => 'Text amb format, editat directament';
  @override
  String get editorKindLastOn => 'Almenys un editor ha de quedar activat';
  @override
  String get settingsFolderToCreate => 'per crear';
  @override
  String get settingsFolderOnUse =>
      'Una carpeta que falta es crea el primer cop que cal.';
  @override
  String get settingsFolderIsFile => 'Hi ha un fitxer amb aquest nom';
  @override
  String get settingsFolderUnreadable => 'No es pot llegir';
  @override
  String get settingsSearchHint => 'Cerca la configuració';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 paràmetre trobat' : '$count paràmetres trobats';
  @override
  String get settingsSearchNothing =>
      'Cap paràmetre no es diu així. Prova amb una paraula més curta o obre:';
  @override
  String get settingsSearchFeaturesHint => 'Tot el que pots activar';
  @override
  String get settingsWordsThemes => 'fosc, clar, tema fosc, mode nit, colors';
  @override
  String get settingsWordsTextSize =>
      'text gran, text petit, zoom, ampliar, lletra gran';
  @override
  String get settingsWordsSpelling =>
      'ortografia, corrector, errors, faltes, subratllat vermell';
  @override
  String get settingsWordsSync =>
      'còpia de seguretat, núvol, contrasenya, compte, altres dispositius';
  @override
  String get settingsWordsShortcuts => 'tecles, combinacions de tecles';
  @override
  String get settingsWordsFolders => 'camí, ubicació, on es desen els fitxers';
  @override
  String get settingsWordsClock => 'rellotge, horari';
  @override
  String get settingsWordsTray =>
      'minimitzar, segon pla, icona, botó de tancar';
  @override
  String get settingsWordsFeatures =>
      'predefinit, activar, desactivar, amagar, simplificar';
  @override
  String get settingsWordsAbout =>
      'quant a, versió, informació, ajuda, informar d’un problema';
  @override
  String get settingsWordsProperties => 'metadades, capçalera, camps';
  @override
  String get settingsWordsOcr => 'escanejar, foto, text de les imatges';
  @override
  String get settingsWordsTranscription => 'veu, dictat, veu a text, gravació';
  @override
  String get settingsWordsTrash =>
      'recuperar, restaurar, notes eliminades, versions anteriors';
  @override
  String get settingsWordsReminders => 'notificacions, avisos, alarma';
  @override
  String get settingsWordsNavigation =>
      'barra inferior, pestanyes, menú, pàgina d’inici';
  @override
  String get settingsWordsStudy =>
      'targetes, repetició espaiada, baralles, repàs';
  @override
  String get settingsWordsIndex =>
      'reparar, notes que falten, la cerca no troba';
  @override
  String get settingsWordsDictionaries =>
      'significat, definició, vocabulari, cercar una paraula';
  @override
  String get settingsToggleOn => 'Activat';
  @override
  String get settingsToggleOff => 'Desactivat';
  @override
  String settingTurnOnFirst(String setting) => 'Primer activa “$setting”';
  @override
  String get switchToWysiwygTooltip => 'Canvia a l’editor WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Canvia a la font Markdown';
  @override
  String get switchToSourceLabel => 'Font';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Aspecte i lectura';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Aspecte de l’editor';
  @override
  String get settingsEditorTidy => 'Endreça del Markdown';
  @override
  String get settingsSectionReminders => 'Recordatoris';
  @override
  String get keyboardShortcutsTitle => 'Dreceres de teclat';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteca $name';
  @override
  String get settingsGroupLibraryHint => "només s'aplica a aquesta biblioteca";
  @override
  String get settingsGroupAppHint => 's’aplica a totes les biblioteques';
  @override
  String get settingsAreaGeneral => 'General';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Idioma, àrea de notificació, actualitzacions'
      : 'Idioma, actualitzacions';
  @override
  String get settingsAreaHelp => 'Ajuda i informació';
  @override
  String get settingsHelpHint =>
      'Ordres, guia de Markdown, registre de canvis, diagnòstic';
  @override
  String get settingsAppearanceHint => 'Text, llibres, còmics';
  @override
  String get settingsSectionDiagnostics => 'Diagnòstic';
  @override
  String get settingsAreaJournal => 'Diari i calendari';
  @override
  String get settingsJournalHint => 'Entrades, esdeveniments, recordatoris';
  @override
  String get settingsAreaIndex => 'Índex i cerca';
  @override
  String get settingsIndexHint => 'PDF i llibres, reparació de l’índex';
  @override
  String get settingsSectionSearchMisses => 'Si la cerca no troba una nota';
  @override
  String get reindexSubtitle =>
      'Torna a llegir les notes del disc. Prova primer això.';
  @override
  String get rebuildIndexSubtitle => 'Comença de zero. Les notes no es toquen.';
  @override
  String get settingsAreaTransfer => 'Importa, converteix, exporta';
  @override
  String get settingsSectionImport => 'Importació';
  @override
  String get settingsSectionConvert => 'Conversió';
  @override
  String get settingsSectionCalendars => 'Calendaris';
  @override
  String get settingsScopeDevice => 'només en aquest dispositiu';
  @override
  String get settingsScopeLibrary =>
      'per a aquesta biblioteca, a tots els dispositius';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Carpetes i camins';
  @override
  String get settingsAreaTrashHistory => 'Paperera i cronologia';
  @override
  String get settingsAreaKeyboardDisabled => 'Cal un teclat físic connectat';
  @override
  String get settingsSectionUpdates => 'Actualitzacions';
  @override
  String get autoUpdateTitle => 'Actualitzacions automàtiques';
  @override
  String get autoUpdateSubtitle =>
      'Comprova GitHub Releases en iniciar i cada 6 hores';
  @override
  String get checkForUpdatesTitle => 'Cerca actualitzacions';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version està disponible';
  @override
  String get updateUpToDate => 'Niman està actualitzat';
  @override
  String get updateNoneFound => 'Encara no s’ha trobat cap versió nova';
  @override
  String get updateCheckFailed =>
      'No s’han pogut comprovar les actualitzacions';
  @override
  String get updateInstallerStarted => 'Instal·lador iniciat';
  @override
  String updateDownloading(Object percent) => 'Baixant… $percent%';
  @override
  String get updateLater => 'Més tard';
  @override
  String get updateInstallPermissionTitle =>
      'Permeteu instal·lar l’actualització';
  @override
  String get updateInstallPermissionBody =>
      'Android ho demana una vegada abans que Niman pugui instal·lar les '
      'seves actualitzacions. Activeu «Permet d’aquesta font» per a Niman i '
      'torneu: la instal·lació continua.';
  @override
  String get updateOpenSettings => 'Obre la configuració';
  @override
  String get updateInstallerFailed => 'No s’ha pogut obrir l’instal·lador';
  @override
  String get updateInstallPermissionMissing =>
      'L’actualització no es pot instal·lar fins que Niman tingui '
      'permís per instal·lar aplicacions. El fitxer baixat es '
      'conserva: «Baixa» l’instal·la sense tornar-lo a baixar.';
  @override
  String get updateReleasePage => 'Pàgina de la versió';
  @override
  String get updateTestingBuild =>
      'Les versions de prova no s’actualitzen soles: instal·leu la següent a '
      'mà.';
  @override
  String get updateFromAppStore => "L'App Store manté el Niman al dia.";
  @override
  String get updateFromReleasePage =>
      "En un ordinador, Niman no s'actualitza sol: baixa la nova versió "
      'de GitHub i instal·la-la com vas instal·lar aquesta.';
  @override
  String get settingsSpellCheckTitle => 'Comprovació d’ortografia';
  @override
  String get settingsSpellCheckSubtitle =>
      'Subratlla els errors d’escritura mentre escreis.';
  @override
  String get spellCheckDictionaryTitle => 'Diccionari';
  @override
  String get spellCheckDictionarySystem => 'Per defecte del sistema';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Trieu diccionaris';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Trieu tots els idiomes en què està escrita la biblioteca. Una '
      'paraula passa quan algun dels diccionaris triats la coneix; sense '
      'selecció, l’idioma del sistema decideix.';
  @override
  String get spellCheckNoDictionaries =>
      'No s’ha trobat cap diccionari en aquest sistema.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Comprovació d’ortografia';
  @override
  String get spellCheckTitle => 'Ortografia';
  @override
  String get spellCheckEmpty => 'No hi ha errors d’ortografia.';
  @override
  String get spellLanguageLabel => 'Llengua de la nota';
  @override
  String get spellLanguageAuto => 'Llengües de la biblioteca';
  @override
  String get spellLanguageMissing =>
      'No hi ha diccionari per a aquesta llengua: la nota no es '
      'revisa.';
  @override
  String get spellCheckUnavailable =>
      'hunspell no està instal·lat en aquest sistema.';
  @override
  String get spellCheckNoSuggestions => 'Cap suggeriment';
  @override
  String spellCheckCount(int count) => '$count a revisar';
  @override
  String spellCheckLine(int line) => 'línia $line';
  @override
  String get addWordToDictionary => 'Afegeix al diccionari';
  @override
  String get spellCheckIgnore => 'Ignora';

  @override
  String indentWidthValue(int spaces) => '$spaces espais';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Il·luminació';
  @override
  String get themeBrightnessSubtitle =>
      'Clar, fosc o el que tingui configurat el dispositiu';
  @override
  String get themeBrightnessSystem => 'Sistema';
  @override
  String get themeBrightnessDay => 'Clar';
  @override
  String get themeBrightnessNight => 'Fosc';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sistema';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Temes';
  @override
  String get themesInUse => 'En ús';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Tema nou';
  @override
  String get themeNewName => 'Nom';
  @override
  String get themeNewStartFrom => 'Parteix de';
  @override
  String get themeNewRandom => 'Colors aleatoris';
  @override
  String get themeNameTaken => 'Ja existeix un tema amb aquest nom';
  @override
  String themeDeleteBody(String name) =>
      'Voleu suprimir «$name»? Els seus colors es perdran per sempre.';
  @override
  String get themeDuplicate => 'Duplica';
  @override
  String get themeMenuTooltip => 'Accions del tema';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Edita';
  @override
  String get themeEditorTitle => 'Edita el tema';
  @override
  String get themeEditorChrome => 'Interfície';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Llistes de tasques (todo.txt)';
  @override
  String get themeEditorCalendar => 'Calendari';
  @override
  String get calendarNewEvent => 'Esdeveniment nou';
  @override
  String get calendarAdd => 'Afegeix';
  @override
  String get calendarEndOptional => 'Fi opcional';
  @override
  String get calendarRemindMe => "Recorda-m'ho";
  @override
  String calendarRemindBefore(int minutes) => '$minutes min abans';
  @override
  String get calendarLinePreview => "La línia, tal com s'escriurà";
  @override
  String get calendarAddEvent => 'Afegeix esdeveniment';
  @override
  String get calendarOpenInFile => 'Obre a calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Recordatori a les $time';
  @override
  String get calendarEndsNever => 'No acaba mai';
  @override
  String calendarEndsOn(String date) => 'Acaba el $date';
  @override
  String get calendarSkipAction => 'Omet';
  @override
  String get calendarScopeEditTitle => "Edita l'esdeveniment repetit";
  @override
  String get calendarScopeDeleteTitle => "Esborra l'esdeveniment repetit";
  @override
  String get calendarScopeThis => 'Aquest esdeveniment';
  @override
  String get calendarScopeFollowing => 'Aquest i els següents';
  @override
  String get calendarScopeAll => 'Tots els esdeveniments';
  @override
  String get calendarEventDay => 'Dia';
  @override
  String get journalCalendarTitle => 'Calendari';
  @override
  String get journalCalendarNewTabTitle =>
      'Obre les entrades en una pestanya nova';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Una entrada oberta des del calendari té la seva pestanya en lloc '
      'd’ocupar la de la nota oberta. Al telèfon totes les notes ja '
      'queden obertes.';
  @override
  String get journalEventTimesTitle => 'Hores dels esdeveniments';
  @override
  String get journalEventTimesSubtitle =>
      "Tal com s'escriuen al fitxer, o com un rellotge a la vostra zona";
  @override
  String get journalEventTimesWritten => "Tal com s'escriuen";
  @override
  String get journalEventTimesClock => 'Rellotge';
  @override
  String get themeEditorRolesHint =>
      'Cada color porta el nom que fa servir el fitxer exportat';
  @override
  String get themeEditorDiscardTitle => 'Descarta els canvis';
  @override
  String get themeEditorDiscardBody => 'Els colors que has canviat no es desen';
  @override
  String get themeEditorDiscard => 'Descarta';
  @override
  String get themeEditorBadColor => 'Fes servir #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exporta';
  @override
  String themeExportDone(String where) => 'Tema exportat a $where';
  @override
  String themeFileFailed(String error) => 'No s’ha pogut moure el tema: $error';
  @override
  String get themeImport => 'Importa';
  @override
  String get themeImportInvalid => 'Aquest fitxer no és un tema del Niman';
  @override
  String themeImportVersion(int version) =>
      'Aquest tema és d’un Niman més nou (versió $version)';
  @override
  String themeImportBadRole(String role) =>
      'El fitxer no dona cap color per a «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Mida del text de la interfície';
  @override
  String get uiTextScaleSubtitle =>
      'L’arbre, les pestanyes i els diàlegs; per sobre de la '
      'configuració del sistema';
  @override
  String get noteTextScaleTitle => 'Mida del text de la nota';
  @override
  String get noteTextScaleSubtitle =>
      'L’editor i la previsualització, sempre d’acord';
  @override
  String get sourceFontTitle => 'Tipografia de l’editor de codi font';
  @override
  String get sourceFontSubtitle =>
      'La tipografia del plafó de codi font; la previsualització manté la de '
      'la nota';
  @override
  String get sourceFontMonospace => 'Monoespaiada';
  @override
  String get sourceFontSansSerif => 'Sense serifes';
  @override
  String get sourceFontSerif => 'Amb serifes';
  @override
  String get epubLookTitle => 'Aspecte dels llibres';
  @override
  String get epubLookSubtitle =>
      'Tema, tipus de lletra i mida del text dels llibres EPUB, a part de les '
      'notes';
  @override
  String get epubSameAsApp => "Com l'aplicació";
  @override
  String get epubFontTitle => 'Tipus de lletra';
  @override
  String get epubFontSerif => 'Amb gràcia';
  @override
  String get epubFontSans => 'Sense gràcia';
  @override
  String get epubFontMono => 'Monoespaiat';
  @override
  String get epubTextSizeTitle => 'Mida del text';
  @override
  String get epubScopeThis => 'Aquest llibre';
  @override
  String get epubScopeAll => 'Tots els llibres';
  @override
  String get epubScopeThisHint =>
      'El que canvies aquí només val per a aquest llibre';
  @override
  String get epubScopeAllHint => 'Per als llibres sense tria pròpia';
  @override
  String get epubUseSharedLook => 'Usa els valors de tots els llibres';
  @override
  String get epubThemeForAll => 'Aquesta pestanya val per a tots els llibres';
  @override
  String get epubTwoPagesTitle => 'Dues pàgines en pantalla ampla';
  @override
  String get epubHyphenateTitle => 'Partició de mots';
  @override
  String get epubHyphenateMissing =>
      "No disponible per a la llengua d'aquest llibre";
  @override
  String get epubIndentTitle => 'Sagnat de la primera línia';
  @override
  String get epubWeightTitle => 'Gruix del text';
  @override
  String get epubWeightOnlyLiterata => 'Només amb Literata';
  @override
  String get epubTabText => 'Text';
  @override
  String get epubTabParagraphs => 'Paràgrafs';
  @override
  String get epubTabPage => 'Pàgina';
  @override
  String get epubLetterSpacingTitle => 'Espai entre lletres';
  @override
  String get epubWordSpacingTitle => 'Espai entre paraules';
  @override
  String get epubLineSpacingTitle => 'Interlineat';
  @override
  String get epubParagraphSpacingTitle => 'Espai entre paràgrafs';
  @override
  String get epubMarginTitle => 'Marges';
  @override
  String get epubColumnAsNotes => 'Com les notes';
  @override
  String get epubJustifyTitle => 'Text justificat';
  @override
  String get epubSpacingNone => 'Cap';
  @override
  String get epubResetTab => 'Restableix aquesta pestanya';
  @override
  String get epubColumnFull => 'El text ja omple la pantalla';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % del llibre · capítol $chapter de $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Capítol ≈ $chapter · Llibre ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Mostra el progrés al llibre';
  @override
  String get epubProgressShowTime => 'Mostra el temps que queda';
  @override
  String get epubProgressShowChapter => 'Mostra el progrés al capítol';
  @override
  String get epubMoreTooltip => 'Més per a aquest llibre';

  @override
  String get epubEditAction => 'Edita el text';

  @override
  String get epubEditFromHere => 'Edita des d’aquí';

  @override
  String get epubEditPreviousChapter => 'Capítol anterior';

  @override
  String get epubEditNextChapter => 'Capítol següent';

  @override
  String get epubEditChecking =>
      'S’està comprovant si aquest llibre es pot editar…';

  @override
  String get epubEditNeedsLibrary =>
      'Afegiu el llibre a la biblioteca per editar-lo.';

  @override
  String get epubEditProtected =>
      'Aquest llibre està protegit (DRM): no es pot editar.';

  @override
  String get epubEditSigned =>
      'Aquest llibre està signat per l’editorial: un canvi trencaria la '
      'signatura.';

  @override
  String get epubEditUnsupportedZip =>
      'El fitxer d’aquest llibre està construït d’una manera que no es pot '
      'reescriure amb seguretat.';

  @override
  String get epubEditNotABook => 'Aquest fitxer no és un llibre EPUB.';

  @override
  String get epubEditUnreadable =>
      'No s’ha pogut llegir aquest llibre per comprovar-lo.';

  @override
  String epubEditLocked(String reason) => 'Només lectura: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Aquest capítol no es pot editar: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Cap canvi'
      : count == 1
      ? '1 paràgraf canviat'
      : '$count paràgrafs canviats';

  @override
  String get epubEditDraftKept => 'Esborrany desat en aquest dispositiu';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 paràgraf per desar' : '$count paràgrafs per desar';

  @override
  String get epubEditStripMerged =>
      'El llibre ha canviat després que escrivíssiu aquests canvis. S’han '
      'tornat a aplicar allà on el text coincideix.';

  @override
  String get epubEditContinue => 'Continua editant';

  @override
  String get epubEditDiscard => 'Descarta';

  @override
  String get epubEditDiscardTitle => 'Voleu descartar els canvis?';

  @override
  String get epubEditDiscardBody =>
      'Els canvis d’aquest llibre que no s’han desat es perdran. No es pot '
      'desfer.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 dels vostres paràgrafs no s’ha pogut col·locar al llibre canviat'
      : '$count dels vostres paràgrafs no s’han pogut col·locar al llibre '
            'canviat';

  @override
  String get epubEditShow => 'Mostra';

  @override
  String get epubEditUnplacedTitle => 'Paràgrafs que no s’han pogut col·locar';

  @override
  String get epubEditUnplacedBody =>
      'El llibre ha canviat després que els escrivíssiu. Es conserven aquí '
      'fins que els col·loqueu al lloc que els correspon o els descarteu.';

  @override
  String get epubEditCopy => 'Copia';

  @override
  String get epubEditDismiss => 'Descarta';

  @override
  String get epubEditBookChanged =>
      'El llibre ha canviat al disc des que es va obrir. Es torna a llegir.';

  @override
  String get epubEditLoadFailed =>
      'No s’ha pogut obrir aquest capítol per editar-lo.';

  @override
  String epubEditEditorLabel(String chapter) => 'Edició: $chapter';

  @override
  String get epubEditLineBreak => 'Salt de línia dins del paràgraf';

  @override
  String get epubEditNewParagraph => 'Paràgraf nou';

  @override
  String get epubEditLeaveTitle => 'Voleu sortir amb canvis sense guardar?';

  @override
  String get epubEditLeaveBody =>
      'Els canvis encara no estan guardats al llibre. Conserveu-los com a '
      'esborrany en aquest dispositiu per continuar més tard, o descarteu-los: '
      'no es pot desfer.';

  @override
  String get epubEditLeaveKeep => 'Conserva l’esborrany i surt';

  @override
  String get epubEditPreviousChange => 'Canvi anterior';

  @override
  String get epubEditNextChange => 'Canvi següent';

  @override
  String get epubEditNoChangeToShow =>
      'No hi ha res a mostrar al text: els canvis que queden són paràgrafs que '
      'heu eliminat.';

  @override
  String get epubEditReadTooltip =>
      'Torna a la lectura. Els canvis es conserven com a esborrany en aquest '
      'dispositiu.';

  @override
  String get epubEditSaveTooltip =>
      'Reviseu els canvis i després guardeu-los al llibre';

  @override
  String get epubEditCancelTooltip =>
      'Surt de l’editor. Si hi ha canvis, vosaltres decidiu què se’n fa.';

  @override
  String get epubReplaceTitle => 'Reemplaça al llibre';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 resultat' : '$hits resultats'} en '
      '${chapters == 1 ? '1 capítol' : '$chapters capítols'}';

  @override
  String epubReplaceChosen(int count) =>
      count == 1 ? '1 triat' : '$count triats';

  @override
  String get epubReplaceChooseAll => 'Tria tots els resultats';

  @override
  String get epubReplaceScope =>
      'Es cerca als títols, paràgrafs, elements de llista, citacions i notes '
      'al peu; no a les taules ni al codi.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Reemplaça el triat' : 'Reemplaça els $count triats';

  @override
  String epubReplaceRow(String before, String after) =>
      '«$before» passa a ser «$after»';

  @override
  String epubReplaceDone(int count) => 'Reemplaçats: $count.';

  @override
  String epubReplaceLeft(int count) => 'No reemplaçats: $count';

  @override
  String get epubReplaceWhyLocked => 'en text que no es pot editar';

  @override
  String get epubReplaceWhyChanged => 'el text ha canviat mentrestant';

  @override
  String get epubReplaceWhyEmpties => 'no quedaria res del paràgraf';

  @override
  String get epubReplaceWhyLink => 'un enllaç es quedaria sense text';

  @override
  String get epubReplaceWhyUnwritable => 'les paraules no s’hi poden escriure';

  @override
  String get epubReplaceWhyUnopened => 'no s’ha pogut obrir el capítol';

  @override
  String get epubLockBytes =>
      'el seu text no es pot escriure de nou byte per byte';

  @override
  String get epubLockNotXml => 'el capítol no està ben format';

  @override
  String get epubLockNoBody => 'el capítol no té cos';

  @override
  String get epubLockNotTraced => 'no s’ha trobat el seu lloc al llibre';

  @override
  String get epubLockSeveralElements =>
      'està format per diversos elements del llibre';

  @override
  String get epubLockMergedCells => 'una taula amb cel·les combinades';

  @override
  String get epubLockNestedTable => 'una taula dins d’una taula';

  @override
  String get epubLockUnevenRows =>
      'una taula amb files de diferent nombre de cel·les';

  @override
  String get epubLockSvg => 'un dibuix vectorial';

  @override
  String get epubLockFormula => 'una fórmula';

  @override
  String get epubLockForeign => 'conté un element que el text no pot conservar';

  @override
  String get epubLockMissingPicture => 'una imatge que el llibre no té';

  @override
  String get epubLockCode => 'codi';

  @override
  String get epubLockTerm => 'un terme d’una llista de definicions';

  @override
  String get epubLockCallout => 'un quadre destacat o un diagrama';

  @override
  String get epubLockTextAfterList => 'paraules després d’una llista imbricada';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'un bloc HTML';

  @override
  String get epubLockLinkDefinition => 'una definició d’enllaç';

  @override
  String get epubLockColumns => 'columnes';

  @override
  String get epubLockAppBlock => 'un bloc que un llibre no pot contenir';

  @override
  String get epubLockContents => 'l’índex del llibre';

  @override
  String epubFailNotStorable(String what) =>
      'Un llibre no pot desar això: $what.';

  @override
  String get epubFailNoteAdded =>
      'No es pot afegir una nota al peu: les notes al peu d’un capítol són '
      'les del llibre.';

  @override
  String get epubFailNoteStillCited =>
      'S’ha tret el text d’una nota al peu mentre el capítol encara la cita.';

  @override
  String get epubFailDanglingNote =>
      'Hi ha una referència a una nota al peu que no existeix.';

  @override
  String get epubFailTableColumns =>
      'No es poden afegir ni treure columnes d’una taula.';

  @override
  String get epubFailTableAlignment =>
      'No es pot assignar una alineació a les columnes d’una taula.';

  @override
  String get epubFailTaskBox =>
      'No es pot afegir ni treure una casella d’un element de llista.';

  @override
  String get epubFailKindChange =>
      'Un bloc no es pot convertir en aquest tipus de bloc.';

  @override
  String get epubFailNoPlace => 'No hi ha lloc al capítol per a aquest bloc.';

  @override
  String get epubFailFormatting =>
      'No es pot canviar el format d’aquest paràgraf.';

  @override
  String get epubFailRunsMerge =>
      'Si es traguessin, el text de banda i banda s’ajuntaria en un sol '
      'paràgraf.';

  @override
  String get epubFailItemShape =>
      'Un element de llista o una nota al peu només pot contenir un bloc.';

  @override
  String get epubFailEmptyChapter => 'El capítol es quedaria sense text.';

  @override
  String get epubFailUnreadable =>
      'Un bloc del llibre no s’ha pogut llegir amb seguretat.';

  @override
  String get epubFailMismatch =>
      'El capítol no es llegiria tal com s’ha escrit.';

  @override
  String get epubFailMalformed => 'El capítol no estaria ben format.';

  @override
  String get epubEditElsewhere =>
      'Aquest llibre s’està editant en un altre lloc.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 paràgraf canviat a «$book»'
      : '$count paràgrafs canviats a «$book»';

  @override
  String get epubReviewWorking => 'S’estan llegint els vostres canvis…';

  @override
  String get epubReviewKindChanged => 'Canviat';

  @override
  String get epubReviewKindReformatted => 'Format canviat';

  @override
  String get epubReviewKindAdded => 'Afegit';

  @override
  String get epubReviewKindRemoved => 'Eliminat';

  @override
  String get epubReviewKindMoved => 'Mogut';

  @override
  String get epubReviewBefore => 'Abans';

  @override
  String get epubReviewAfter => 'Després';

  @override
  String get epubReviewUndo => 'Desfés aquest canvi';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 marca de les vostres notes s’actualitza'
      : '$count marques de les vostres notes s’actualitzen';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 marca es queda a la seva nota, sense lloc al llibre'
      : '$count marques es queden a les seves notes, sense lloc al llibre';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 ressaltat segueix el text'
      : '$count ressaltats segueixen el text';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 anotació segueix el text'
      : '$count anotacions segueixen el text';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 marcador segueix el text'
      : '$count marcadors segueixen el text';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 enllaç a aquest llibre s’actualitza'
      : '$count enllaços a aquest llibre s’actualitzen';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 fragment ja no té lloc al llibre. El seu ressaltat es queda a la '
            'nota.'
      : '$count fragments ja no tenen lloc al llibre. Els seus ressaltats es '
            'queden a les notes.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: «$quote»';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 cita que heu canviat a les notes es deixa tal com és.'
      : '$count cites que heu canviat a les notes es deixen tal com són.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 nota no s’ha pogut llegir. Es tornarà a provar en desar.'
      : '$count notes no s’han pogut llegir. Es tornaran a provar en desar.';

  @override
  String get epubReviewTrash =>
      'El llibre tal com era va a la paperera, des d’on el podeu restaurar.';

  @override
  String epubReviewSyncSize(String size) =>
      'La sincronització tornarà a enviar el fitxer sencer ($size).';

  @override
  String get epubReviewNoTrash =>
      'La paperera està desactivada: no hi haurà manera de tornar al llibre '
      'tal com era.';

  @override
  String get epubReviewNoTrashConfirm => 'Desa sense poder tornar enrere';

  @override
  String get epubReviewCannot => 'Aquest paràgraf no es pot escriure';

  @override
  String get epubReviewGoTo => 'Ves al paràgraf';

  @override
  String get epubReviewSave => 'Desa al llibre';

  @override
  String get epubReviewDiscardAll => 'Descarta-ho tot';

  @override
  String get epubReviewKeepWriting => 'Continua escrivint';

  @override
  String get epubCoverMenu => 'Defineix la coberta…';

  @override
  String get epubCoverTitle => 'Defineix la coberta';

  @override
  String get epubCoverCurrent => 'Coberta actual';

  @override
  String get epubCoverNew => 'Coberta nova';

  @override
  String get epubCoverChoose => 'Trieu una imatge…';

  @override
  String get epubCoverFromLibrary => 'De la biblioteca…';

  @override
  String get epubCoverPaste => 'Enganxa una imatge';

  @override
  String get epubCoverLink => 'Adreça d’una imatge';

  @override
  String get epubCoverClipboardEmpty => 'No hi ha cap imatge al porta-retalls.';

  @override
  String get epubCoverNotAPicture =>
      'Això no és una imatge que el Niman pugui llegir.';

  @override
  String get epubCoverTooLarge => 'Aquesta imatge és massa gran.';

  @override
  String get epubRewriteUnsaved =>
      'Aquest llibre s’està editant o té canvis sense desar. Deseu-los o '
      'descarteu-los i torneu-ho a provar.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Mentrestant, el llibre ha canviat al disc i no s’hi ha escrit res. '
      'Torneu-ho a provar.';

  @override
  String get epubCoverSet => 'S’ha definit la coberta.';

  @override
  String get epubCoverSetTrash =>
      'S’ha definit la coberta. El llibre tal com era és a la paperera.';

  @override
  String get epubDetailsMenu => 'Edita els detalls…';

  @override
  String get epubDetailsTitle => 'Edita els detalls';

  @override
  String get epubDetailsTitleMissing => 'Un llibre necessita un títol.';

  @override
  String get epubDetailsAddAuthor => 'Afegeix un autor';

  @override
  String get epubDetailsSortedAs => 'Ordenat com';

  @override
  String get epubDetailsNumber => 'Número';

  @override
  String get epubDetailsNumberWrong =>
      'Escriviu un número, per exemple 3 o 2.5.';

  @override
  String get epubDetailsYear => 'Any';

  @override
  String get epubDetailsYearWrong =>
      'Escriviu l’any en xifres, per exemple 1923.';

  @override
  String get epubDetailsPublisher => 'Editorial';

  @override
  String get epubDetailsLanguageWrong =>
      'Escriviu un codi de llengua, per exemple ca, en o pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identificador: $id';

  @override
  String get epubDetailsSubjects => 'Temes';

  @override
  String get epubDetailsAddSubject => 'Afegeix un tema';

  @override
  String get epubDetailsDescriptionNote =>
      'Aquesta descripció té format, que es perd si la canvieu.';

  @override
  String get epubDetailsSavedTrash =>
      'Desat al llibre. El llibre tal com era és a la paperera.';

  @override
  String get epubContentsDamaged =>
      'L’índex d’aquest llibre és en un fitxer amb errors i no es pot editar.';

  @override
  String get epubContentsEdit => 'Edita l’índex';

  @override
  String get epubContentsNone => 'Aquest llibre no té índex.';

  @override
  String get epubContentsAddHere => 'Afegeix una entrada aquí';

  @override
  String get epubContentsFind => 'Cerca els títols al text';

  @override
  String get epubContentsNoHeadings =>
      'El text no té títols que no siguin ja a l’índex.';

  @override
  String get epubContentsNote =>
      'Treure una entrada no treu el capítol: el text, els ressaltats i els '
      'enllaços es queden on són.';

  @override
  String get epubContentsNotShown =>
      'No es mostra en llegir: no té títol o no obre res.';

  @override
  String get epubContentsFromText => 'Del text';

  @override
  String get epubContentsDiffers =>
      'Aquest llibre té dos índexs, per a lectors nous i per a antics, i no '
      'diuen el mateix. Un cop desats, sí.';

  @override
  String get epubContentsOnlyStart =>
      'En aquest capítol no es pot marcar res, així que l’entrada s’obre al '
      'començament.';

  @override
  String get epubContentsEmpty => 'Un índex necessita almenys una entrada.';

  @override
  String epubContentsLevel(int level) => 'Nivell $level';

  @override
  String get shelfDescriptionMore => 'Mostra’n més';

  @override
  String get shelfDescriptionLess => 'Mostra’n menys';

  @override
  String get epubReviewUnplacedNote => 'No col·locat: es queda a l’esborrany';

  @override
  String get epubReviewEmpty => 'No hi ha res per desar.';

  @override
  String get epubReviewBroken => 'No s’han pogut revisar els canvis.';

  @override
  String get epubReviewBrokenChanged =>
      'El llibre ha canviat al disc. Torneu a l’editor: el llibre es tornarà '
      'a llegir.';

  @override
  String get epubSaving => 'S’està desant…';

  @override
  String get epubSaved => 'Desat al llibre.';

  @override
  String get epubSaveChanged =>
      'El llibre ha canviat al disc mentre escrivíeu. Els vostres canvis '
      's’han aplicat al text nou: repasseu-los i torneu a desar.';

  @override
  String get epubSaveUnverified =>
      'El llibre nou no ha coincidit amb l’antic, de manera que no s’ha '
      'canviat res.';

  @override
  String get epubSaveRefused =>
      'Aquest llibre ja no es pot editar, de manera que no s’ha canviat res.';

  @override
  String get epubSaveUnwritable =>
      'No s’ha pogut escriure el llibre: no hi ha espai o permís. No s’ha '
      'canviat res.';

  @override
  String get epubSaveStale =>
      'El text ha canviat mentre es comprovaven els canvis. Repasseu-los i '
      'torneu a desar.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'El llibre s’ha desat, però 1 nota no s’ha pogut actualitzar.'
      : 'El llibre s’ha desat, però $count notes no s’han pogut actualitzar.';

  @override
  String get epubSaveTryAgain => 'Torna-ho a provar';

  @override
  String get epubSaveUnexpected =>
      'No s’ha pogut desar el llibre. No s’ha canviat res; els detalls són al '
      'registre.';

  @override
  String get epubShowControlsHint => 'Mostra els controls';
  @override
  String get epubStatusClockTitle => 'Hora a pantalla completa';
  @override
  String get epubStatusBatteryTitle => 'Bateria a pantalla completa';
  @override
  String get epubStatusSubtitle =>
      'Mentre llegeixes un llibre a pantalla completa';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Llegeix en veu alta';
  @override
  String get readAloudFromHere => 'Llegeix en veu alta des d’aquí';
  @override
  String get readAloudStop => 'Atura la lectura';
  @override
  String get readAloudPrevious => 'Paràgraf anterior';
  @override
  String get readAloudNext => 'Paràgraf següent';
  @override
  String get readAloudPause => 'Pausa';
  @override
  String get readAloudResume => 'Reprèn';
  @override
  String readAloudSpeed(String speed) => 'Velocitat $speed';
  @override
  String get readAloudSpeedTitle => 'Velocitat';
  @override
  String get readAloudVoice => 'Veu';
  @override
  String get readAloudVoiceTitle => 'Veu i velocitat';
  @override
  String readAloudVoiceNumber(int n) => 'Veu $n';
  @override
  String get readAloudDefault => 'Veu predeterminada';
  @override
  String get readAloudLanguage => 'Idioma';
  @override
  String get readAloudFromBook => 'del llibre';
  @override
  String get readAloudOnDevice => 'al dispositiu';
  @override
  String get readAloudNeedsNetwork => 'necessita la xarxa';
  @override
  String readAloudListen(String voice) => 'Escolta $voice';
  @override
  String get readAloudSettings => 'Configuració de text a veu';
  @override
  String get readAloudBackToVoice => 'Torna a la veu';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · paràgraf $paragraph de $paragraphs';
  @override
  String get readAloudPaused => 'En pausa';
  @override
  String get readAloudDeviceVoice => 'veu del dispositiu';
  @override
  String readAloudNoVoiceTitle(String language) => 'Cap veu en $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Aquest llibre és en $language, però el dispositiu no té cap veu per a '
      'aquest idioma. En pots instal·lar una a la configuració de text a veu '
      'del sistema, o fer-lo llegir amb la veu predeterminada.';
  @override
  String get readAloudUseDefault => 'Usa la veu predeterminada';
  @override
  String get readAloudInstallVoice => 'Instal·la una veu';
  @override
  String get readAloudSample => 'Així llegeix aquesta veu.';
  @override
  String get readAloudChannel => 'Lectura en veu alta';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Format de l’enllaç';
  @override
  String get linkTypeSubtitle =>
      'Què insereix el botó d’enllaç a '
      'l’editor';
  @override
  String get linkTypeWikilink => 'Enllaç wiki';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Actualitza els enllaços en reanomenar o moure';
  @override
  String get linkUpdateSubtitle =>
      'Què passa amb els enllaços que apunten a una nota o carpeta '
      'reanomenada o moguda';
  @override
  String get linkUpdateAutomatic => 'Automàticament';
  @override
  String get linkUpdateAsk => 'Pregunta cada vegada';
  @override
  String get linkUpdateNever => 'Mai';
  @override
  String get linkUpdateAskTitle => 'Voleu actualitzar els enllaços?';
  @override
  String linkUpdateAskBody(int notes) =>
      "Notes que enllacen amb el que s'ha mogut: $notes. Voleu actualitzar-ne "
      'els enllaços?';
  @override
  String get linkUpdateConfirm => 'Actualitza';
  @override
  String get linkUpdateKeep => 'Deixa-ho tal com està';
  @override
  String get newItemLocationTitle => 'Les notes i carpetes noves van a';
  @override
  String get newItemLocationRoot => 'Arrel de la biblioteca';
  @override
  String get newItemLocationOpenNote => 'Carpeta de la nota oberta';
  @override
  String get indentWidthTitle => 'Ample del sagnat';
  @override
  String get indentWidthSubtitle =>
      'Espaces que s’afegeixen per nivell de sagnat a l’editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Idioma';
  @override
  String get languageSubtitle => 'L’idioma del propi text de l’app';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get weekStartTitle => 'Primer dia de la setmana';
  @override
  String get weekStartSubtitle =>
      'On els calendaris comencen la setmana. El del sistema per defecte; un '
      'dia triat aquí val a cada dispositiu de la biblioteca.';
  @override
  String get weekStartSystem => 'Sistema';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Afegeix un element';
  @override
  String get listAddTooltip => 'Afegeix un element';
  @override
  String get listEmpty => 'Encara no hi ha elements';
  @override
  String get listDragHandleLabel => 'Canvia l’ordre de l’element';
  @override
  String get shoppingListName => 'Llista de la compra';
  @override
  String get checklistName => 'Llista de control';
  @override
  String get shoppingQuantityLabel => 'Quantitat';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Encara no hi ha enregistraments';
  @override
  String get audioRecord => 'Enregistra';
  @override
  String get audioStop => 'Atura';
  @override
  String get audioPlay => 'Reprodueix';
  @override
  String get audioDelete => 'Esborra l’enregistrament';
  @override
  String get audioImport => 'Importa un fitxer d’àudio';
  @override
  String get audioRecording => 'Enregistrant…';
  @override
  String get audioPermissionDenied =>
      'Permís del micròfon denegat — cal per enregistrar.';
  @override
  String get newAudioNoteTitle => 'Nota de veu nova';
  @override
  String get newAudioNoteDefault => 'El meu enregistrament';
  @override
  String get showAudioTooltip => 'Mostra els enregistraments';
  @override
  String get audioMessageHint => 'Escriu una nota…';
  @override
  String get audioSend => 'Envia';
  @override
  String get audioRename => 'Canvia el nom de l’enregistrament';
  @override
  String get audioDescriptionHint => 'Descriu aquest enregistrament…';
  @override
  String get audioEditDescription => 'Edita la descripció';
  @override
  String get audioCopyDescription => 'Copia la descripció';
  @override
  String get audioDescriptionCopied => 'Descripció copiada';
  @override
  String get audioDeleteNote => 'Esborra la nota';
  @override
  String get audioEditNote => 'Edita la nota';
  @override
  String get audioPause => 'Pausa';
  @override
  String get audioSpeed => 'Velocitat de reproducció';
  @override
  String get audioEditTitle => 'Edita el títol';
  @override
  String get audioTitleHint => "Títol d'aquesta gravació…";
  @override
  String audioUntitled(int n) => 'Gravació $n';
  @override
  String get audioMoreActions => 'Més accions';
  @override
  String get audioDiscardRecording => 'Descarta la gravació';
  @override
  String get audioPauseRecording => 'Posa en pausa la gravació';
  @override
  String get audioResumeRecording => 'Reprèn la gravació';
  @override
  String get audioRecordingPaused => 'En pausa';
  @override
  String get audioSavingRecording => 'Desant…';

  @override
  String get audioSlideUpToLock => 'Llisca cap amunt per bloquejar';
  @override
  String get audioPlayFailed => 'No s’ha pogut reproduir l’àudio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Nota ràpida';
  @override
  String get trayOpen => 'Obre el Niman';
  @override
  String get trayQuit => 'Surt';
  @override
  String get closeToTrayTitle => 'Tanca a l’àrea de notificació';
  @override
  String get closeToTraySubtitle =>
      'La × de la finestra amaga el Niman i el deixa funcionant, així els '
      'recordatoris segueixen arribant. Se surt des del menú de la icona.';
  @override
  String get shortcutNewTodo => 'Tasca nova';
  @override
  String get shortcutNewNote => 'Nota nova';
  @override
  String get shortcutNewList => 'Llista nova';
  @override
  String get shortcutNewAudio => 'Nota de veu nova';
  @override
  String get shortcutToggleSidebar => 'Mostra o amaga el filtre';
  @override
  String get shortcutCloseTab => 'Tanca la nota actual';
  @override
  String get shortcutReopenTab => 'Reobre la pestanya tancada';
  @override
  String get shortcutNextTab => 'Nota oberta següent';
  @override
  String get shortcutPreviousTab => 'Nota oberta anterior';
  @override
  String get shortcutNoteBack => 'Enrere';
  @override
  String get shortcutNoteForward => 'Endavant';
  @override
  String get shortcutEditorSection => 'A l’editor';
  @override
  String get shortcutFormatSection => 'Format';
  @override
  String get shortcutCursorSection => 'Cursor i selecció';
  @override
  String get cursorWordLeft => 'Paraula a l’esquerra';
  @override
  String get cursorWordRight => 'Paraula a la dreta';
  @override
  String get cursorRowStart => 'Inici de la fila';
  @override
  String get cursorRowEnd => 'Final de la fila';
  @override
  String get cursorLineStart => 'Inici de la línia';
  @override
  String get cursorLineEnd => 'Final de la línia';
  @override
  String get cursorNoteStart => 'Inici de la nota';
  @override
  String get cursorNoteEnd => 'Final de la nota';
  @override
  String get cursorParagraphUp => 'Paràgraf anterior';
  @override
  String get cursorParagraphDown => 'Paràgraf següent';
  @override
  String get cursorPageUp => 'Pàgina amunt';
  @override
  String get cursorPageDown => 'Pàgina avall';
  @override
  String get cursorDeleteWordBefore => 'Esborra la paraula anterior';
  @override
  String get cursorDeleteWordAfter => 'Esborra la paraula següent';
  @override
  String get cursorDeleteToLineStart => 'Esborra fins a l’inici de la línia';
  @override
  String get cursorDeleteToLineEnd => 'Esborra fins al final de la línia';
  @override
  String cursorSelect(String what) => 'Selecciona: $what';
  @override
  String get shortcutFind => 'Cerca';
  @override
  String get shortcutReplace => 'Cerca i reemplaça';
  @override
  String get shortcutSavingNote =>
      'Els canvis es guarden automàticament, per tant no hi ha cap '
      'drecera de guardat.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Carregant…';
  @override
  String get noteStatusSaving => 'Desant…';
  @override
  String get noteStatusUnsaved => 'Sense desar';
  @override
  String get noteStatusSaved => 'Desat';
  @override
  String get noteStatusError => 'Error';
  @override
  String get noteStatusSaveFailed => 'No desat · torna-ho a provar';
  @override
  String get noteSaveFailedSnack =>
      'No s’ha pogut guardar la nota. Niman ho tornarà a provar.';
  @override
  String get noteStatusGone => 'No és al disc · desa-la de nou';
  @override
  String get noteGoneSnack =>
      'Aquesta nota ja no és al disc. El text es conserva aquí: toca '
      "l'estat per desar-la de nou.";
  @override
  String noteHeldSaveFailed(String name) =>
      "No s'ha pogut desar «$name». El text es conserva a la memòria.";
  @override
  String get noteChangedOnDisk =>
      'Un altre programa ha canviat aquesta nota. Aquella versió s’ha desat a '
      'l’historial.';
  @override
  String get noteNotText =>
      'Aquest fitxer no és una nota de text, així '
      'que Niman no el pot mostrar aquí.';
  @override
  String get noteReadAsWindows1252 =>
      "Aquest fitxer no és UTF-8, així que s'ha llegit com a Windows-1252. "
      "En desar-lo s'escriurà en UTF-8.";
  @override
  String get noteLoadFailed => 'No s’ha pogut obrir aquesta nota.';
  @override
  String get noteLoadMissing => 'El fitxer d’aquesta nota ja no és al disc.';
  @override
  String get noteLoadDenied => 'Niman no té permís per llegir aquesta nota.';
  @override
  String get noteLoadLocked =>
      'Un altre programa està utilitzant aquesta nota. Torna-ho a provar '
      'd’aquí a un moment.';
  @override
  String wordCount(int count) => count == 1 ? '1 paraula' : '$count paraules';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Objectiu de paraules: $count / $goal';
  @override
  String get outlineTooltip => 'Estructura';
  @override
  String get outlineNoHeadings => 'Cap títol';
  @override
  String get outlineNoTitle => '(sense títol)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Negreta';
  @override
  String get toolbarItalic => 'Cursiva';
  @override
  String get toolbarStrikethrough => 'Ratllat';

  @override
  String get toolbarHighlight => 'Ressaltat';
  @override
  String get toolbarSuperscript => 'Exponent';
  @override
  String get toolbarUnderline => 'Subratllat';
  @override
  String get toolbarLink => 'Enllaç';
  @override
  String get toolbarCode => 'Bloc de codi';
  @override
  String get toolbarImage => 'Insereix imatge';
  @override
  String get toolbarTable => 'Taula';

  @override
  String get toolbarColumns => 'Columnes';

  @override
  String get columnsLeft => 'Columna esquerra';

  @override
  String get columnsRight => 'Columna dreta';
  @override
  String get tableRow => 'Fila';
  @override
  String get tableColumn => 'Columna';
  @override
  String get tableAddRowAbove => 'Insereix una fila a sobre';
  @override
  String get tableAddRowBelow => 'Insereix una fila a sota';
  @override
  String get tableMoveRowUp => 'Puja la fila';
  @override
  String get tableMoveRowDown => 'Baixa la fila';
  @override
  String get tableDuplicateRow => 'Duplica la fila';
  @override
  String get tableDeleteRow => 'Suprimeix la fila';
  @override
  String get tableAddColumnLeft => "Insereix una columna a l'esquerra";
  @override
  String get tableAddColumnRight => 'Insereix una columna a la dreta';
  @override
  String get tableMoveColumnLeft => "Mou la columna a l'esquerra";
  @override
  String get tableMoveColumnRight => 'Mou la columna a la dreta';
  @override
  String get tableAlignLeft => "Alinea a l'esquerra";
  @override
  String get tableAlignCenter => 'Centra';
  @override
  String get tableAlignRight => 'Alinea a la dreta';
  @override
  String get tableDuplicateColumn => 'Duplica la columna';
  @override
  String get tableDeleteColumn => 'Suprimeix la columna';
  @override
  String get tableSortAscending => 'Ordena per columna (A → Z)';
  @override
  String get tableSortDescending => 'Ordena per columna (Z → A)';
  @override
  String get tableAddRow => 'Afegeix una fila';
  @override
  String get tableAddColumn => 'Afegeix una columna';
  @override
  String get cheatsheetTitle => 'Guia ràpida de Markdown';
  @override
  String get cheatsheetCopy => 'Copia';
  @override
  String get cheatsheetCopied => 'Copiat';
  @override
  String get copyCode => 'Copia el codi';
  @override
  String get codeCopied => 'Codi copiat';
  @override
  String get cheatsheetInsert => 'Insereix a la nota';
  @override
  String get cheatHeadings => 'Títols';
  @override
  String get cheatEmphasis => 'Negreta, cursiva, ratllat';
  @override
  String get cheatHtmlFormats => 'Subratllat, superíndex, subíndex';
  @override
  String get cheatLists => 'Llistes';
  @override
  String get cheatChecklists => 'Llistes de control';
  @override
  String get cheatQuotes => 'Cites';

  @override
  String get cheatCallouts => 'Destacats';
  @override
  String get cheatLinks => 'Enllaços';
  @override
  String get cheatWikilinks => 'Enllaços a notes';
  @override
  String get cheatEmbeds => 'Imatges i incrustacions';
  @override
  String get cheatTags => 'Etiquetes';
  @override
  String get cheatInlineCode => 'Codi en una frase';
  @override
  String get cheatCodeBlocks => 'Blocs de codi';
  @override
  String get cheatMath => 'Matemàtiques';
  @override
  String get cheatTables => 'Taules';

  @override
  String get cheatColumns => 'Columnes';
  @override
  String get cheatFootnotes => 'Notes al peu';
  @override
  String get cheatRule => 'Línia horitzontal';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadades EPUB';
  @override
  String get cheatTemplates => 'Marcadors de les plantilles';
  @override
  String get menuAddLink => 'Afegeix un enllaç';
  @override
  String get menuAddExternalLink => 'Afegeix un enllaç extern';
  @override
  String get menuOpenLink => "Obre l'enllaç";
  @override
  String get menuCopyLink => "Copia l'enllaç";
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Paràgraf';
  @override
  String get menuInsert => 'Insereix';
  @override
  String get menuBody => 'Text normal';
  @override
  String get formatSubscript => 'Subíndex';
  @override
  String get formatInlineCode => 'Codi';
  @override
  String get insertFootnote => 'Nota al peu';
  @override
  String get insertCallout => 'Quadre destacat';
  @override
  String get insertRule => 'Línia horitzontal';
  @override
  String get insertCodeBlock => 'Bloc de codi';
  @override
  String get insertMathBlock => 'Bloc matemàtic';
  @override
  String get menuHeadingWord => 'Títol';
  @override
  String get toolbarHeading => 'Títol';
  @override
  String get toolbarList => 'Llista';
  @override
  String get toolbarOrderedList => 'Llista numerada';
  @override
  String get toolbarChecklist => 'Llista de control';
  @override
  String get toolbarQuote => 'Cita';
  @override
  String get toolbarIndent => 'Sagna';
  @override
  String get toolbarOutdent => 'Desfà sagnat';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Eines';
  @override
  String get formatPanelOpen => 'Tauler de format';
  @override
  String get toolbarInlineMath => 'Fórmula en línia';
  @override
  String get toolbarEmbedNote => 'Incrusta una nota';
  @override
  String get formatPanelBack => 'Torna al teclat';
  @override
  String get formatPanelBody => 'Text';
  @override
  String get formatPanelImage => 'Imatge';
  @override
  String get formatPanelNoImage =>
      'Fora d’una biblioteca no hi ha on copiar la imatge';
  @override
  String get editorToolsTitle => "Eines de l'editor";
  @override
  String get toolCountListTitle => 'Compta una llista';
  @override
  String get toolCountListSubtitle =>
      'Suma el que enumeren les files, com una llista de verificació';
  @override
  String get toolCountListNeedsList =>
      'Aquesta nota no té cap llista per comptar';
  @override
  String get tallySourceLabel => 'Llista';
  @override
  String get tallyCutLabel => 'Llegeix cada fila com a';
  @override
  String get tallyCutDash => 'Nom - valors';
  @override
  String get tallyCutColon => 'Nom: valors';
  @override
  String get tallyCutCommas => 'Valors separats per comes';
  @override
  String get tallyCutWhole => 'Tota la fila, com un sol valor';
  @override
  String get tallySortLabel => 'Ordre';
  @override
  String get tallySortCount => 'Primer els més freqüents';
  @override
  String get tallySortAlphabetical => 'Alfabètic';
  @override
  String get tallySortFirstSeen => 'Tal com són a la llista';
  @override
  String get tallyInsert => 'Insereix';
  @override
  String get tallyUpdate => 'Actualitza';
  @override
  String get tallyNothingToCount => 'Aquí no hi ha res per comptar';
  @override
  String get headingDialogTitle => 'Nivell del títol';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Barra d’eines de l’editor';
  @override
  String get toolbarSettingsHint =>
      'Arrossega per canviar l’ordre; l’ull mostra o amaga un '
      'botó.';
  @override
  String get toolbarShowButton => 'Mostra';
  @override
  String get toolbarHideButton => 'Amaga';
  @override
  String get toolbarResetOrder => 'Restaura el predeterminat';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Mostra la previsualització';
  @override
  String get showEditorTooltip => 'Mostra l’editor';
  @override
  String get noteModeEdit => 'Edició';
  @override
  String get noteModeRead => 'Lectura';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Cerca a les notes';
  @override
  String get searchModeWords => 'Paraules';
  @override
  String get searchModeContains => 'Conté';
  @override
  String get searchEmptyHint =>
      'Escriu per cercar a la biblioteca. Afegeix filtres com #etiqueta, '
      'in:carpeta o status:draft; el botó ? mostra la sintaxi';
  @override
  String get searchTooShortHint => 'Escriu com a mínim 2 caràcters';
  @override
  String get searchBooksTitle => 'Cerca dins de PDF i llibres';
  @override
  String get searchBooksSubtitle =>
      'Llegeix en segon pla el text dels PDF i EPUB de la biblioteca '
      'perquè la cerca el pugui trobar. Triga de minuts a hores, i '
      'les paraules es guarden en un fitxer només en aquest '
      'dispositiu.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Llibres llegits: $done / $total';
  @override
  String searchBooksUnreadable(int count) => "No s'han pogut llegir: $count";
  @override
  String get searchBooksNone => 'No hi ha cap PDF ni EPUB a la biblioteca';
  @override
  String get searchNoMatches => 'Cap coincidència';
  @override
  String get searchLoadMore => 'Mostra més';
  @override
  String get searchFiltersTooltip => 'Filtres';
  @override
  String get searchFilterTag => 'Etiqueta';
  @override
  String get searchFilterFolder => 'Carpeta';
  @override
  String get searchFilterModifiedSince => 'Modificada des de';
  @override
  String get searchFilterModifiedBefore => 'Modificada abans de';
  @override
  String get searchFilterCreatedSince => 'Creada des de';
  @override
  String get searchFilterCreatedBefore => 'Creada abans de';
  @override
  String get searchFilterHasLinks => 'Té enllaços';
  @override
  String get searchFilterHasTasks => 'Té tasques per fer';
  @override
  String get searchFilterType => 'Tipus de nota';
  @override
  String get searchFilterLinksTo => 'Enllaça a';
  @override
  String get searchOrderRelevance => 'Rellevància';
  @override
  String get searchHelpTitle => 'Sintaxi de cerca';
  @override
  String get searchHelpWords =>
      "Les dues paraules; l'última també com a inici de paraula";
  @override
  String get searchHelpPhrase => 'La frase exacta';
  @override
  String get searchHelpNot => 'Sense la paraula';
  @override
  String get searchHelpOr => "L'una o l'altra (OR en majúscules)";
  @override
  String get searchHelpTag => "Té l'etiqueta";
  @override
  String get searchHelpField =>
      'Camp del frontmatter (també val status = draft)';
  @override
  String get searchHelpFolder => 'Dins la carpeta';
  @override
  String get searchHelpDates =>
      'Modificada o creada: un any, un mes o un dia, amb > < >= <=';
  @override
  String get searchHelpCompare =>
      'notes pel nombre o la data d’una propietat, també 18..30';
  @override
  String get searchHelpSort =>
      'en l’ordre d’una propietat; amb el menys, primer els més grans';
  @override
  String get searchHelpLinks => 'Té un enllaç a una altra nota';
  @override
  String get searchHelpType => "Notes d'aquest tipus";
  @override
  String get searchHelpLinksTo => 'Notes que enllacen a la nota';
  @override
  String get searchHelpNotes =>
      'OR uneix dues paraules o dos filtres; entre una paraula i un filtre és '
      'només la paraula OR.';
  @override
  String get searchInFolderAction => 'Cerca en aquesta carpeta';
  @override
  String get searchRecentTitle => 'Cerques recents';
  @override
  String get searchSavedTitle => 'Cerques desades';
  @override
  String get searchRemoveRecent => 'Elimina de les cerques recents';
  @override
  String get searchSaveQuery => 'Desa aquesta cerca';
  @override
  String get searchUnsaveQuery => 'Elimina de les cerques desades';
  @override
  String get searchSavedMoveToTop => 'Mou al capdamunt';
  @override
  String get searchStop => 'Atura';
  @override
  String searchScanning(int scanned, int total) =>
      "S'està cercant… $scanned de $total notes";
  @override
  String searchShowingFirst(int shown, int total) =>
      'Es mostren els primers $shown de $total';
  @override
  String searchTasksAndEvents(int count) => 'Tasques i esdeveniments · $count';
  @override
  String searchInBooks(int count) => 'En llibres · $count';
  @override
  String searchBookPage(String page) => 'Pàgina $page';
  @override
  String searchNotes(int count) => 'Notes · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 coincidència' : '$count coincidències';
  @override
  String searchMatchesAtLeast(int count) => '$count+ coincidències';
  @override
  String get searchMatchesFurther => 'Coincidències més endavant';
  @override
  String get searchLookingInIndex => "Cercant entre les paraules de l'índex…";
  @override
  String get searchInsideWords =>
      "No s'han trobat paraules senceres: es mostren coincidències "
      'dins de paraules';
  @override
  String get searchNoWholeWords => "No s'han trobat paraules senceres";
  @override
  String get searchInsideWordsScan =>
      'Cerca dins de paraules (llegeix totes les notes)';
  @override
  String searchDidYouMean(String text) => 'Volíeu dir $text?';
  @override
  String searchGoal(String scope) => 'Objectiu $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Reemplaça…';
  @override
  String get replaceInNoteAction => 'Reemplaça en aquesta nota…';
  @override
  String get replaceInThisNote => 'Reemplaça en aquesta nota';
  @override
  String get replaceWithLabel => 'Reemplaça per';
  @override
  String get replaceCaseSensitive => 'Sensibilitat a majúscules i minúscules';
  @override
  String get replaceWholeWordsHint =>
      'només es reemplaça les coincidències exactes de paraules senceres';
  @override
  String get replaceConfirm => 'Reemplaça';
  @override
  String get replaceCancel => 'Tanca';
  @override
  String get replaceUnavailable => 'La substitució no està disponible ara';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'se substitueix cada aparició del text, també dins de paraules';
  @override
  String get replaceRegexHint =>
      r"l'expressió es llegeix línia a línia; $1 insereix un grup";
  @override
  String replaceRegexInvalid(String message) => 'Expressió no vàlida: $message';

  @override
  String get replaceRegexEmpty =>
      "L'expressió pot no coincidir amb cap text i substituiria a tot arreu: "
      'fes que coincideixi amb algun text';
  @override
  String replaceScopeCapped(int count) =>
      "a les primeres $count notes trobades: la previsualització s'atura "
      'aquí, la substitució arriba a totes les notes';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Cerca a la nota';
  @override
  String get editorFindHint => 'Cerca';
  @override
  String get editorReplaceHint => 'Reemplaça';
  @override
  String get editorFindCaseTooltip => 'Sensibilitat a majúscules i minúscules';
  @override
  String get editorFindWholeWordTooltip => 'Paraula sencera';
  @override
  String get editorFindRegexTooltip => 'Expressió regular';
  @override
  String get editorFindInSelectionTooltip => 'A la selecció';
  @override
  String get editorFindPreserveCaseTooltip => 'Conserva les majúscules';
  @override
  String get editorFindInvalidPattern => 'Patró no vàlid';
  @override
  String get editorFindPreviousTooltip => 'Coincidència anterior';
  @override
  String get editorFindNextTooltip => 'Coincidència següent';
  @override
  String get editorFindCloseTooltip => 'Tanca la cerca';
  @override
  String get readerFindListTooltip => 'Totes les coincidències';
  @override
  String get readerContentsFilter => 'Filtra els títols';
  @override
  String get editorFindReplaceModeTooltip => 'Mode de substitució';
  @override
  String get editorReplaceOneTooltip => 'Reemplaça aquesta coincidència';
  @override
  String get editorReplaceAllTooltip => 'Reemplaça totes les coincidències';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Etiquetes';
  @override
  String get tagsTitle => 'Etiquetes';
  @override
  String get tagsEmpty =>
      'Encara no hi ha etiquetes — afegeix una #etiqueta o etiquetes al '
      'frontmatter';
  @override
  String get tagsBackTooltip => 'Torna a la cerca';
  @override
  String get tagsNotesEmpty => 'Cap nota amb aquesta etiqueta';
  @override
  String tagsNotesCapped(int limit) =>
      'Només es mostren les primeres $limit — busca l’etiqueta per '
      'limitar';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => "Canvia el nom de l'etiqueta";
  @override
  String get tagRenameField => 'Nom nou';
  @override
  String tagRenameCount(int notes) => 'Es reescriuran $notes nota/notes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag ja existeix: les dues etiquetes es fusionaran';
  @override
  String get tagRenameMergeAction => 'Fusiona';
  @override
  String get tagRenameInvalid =>
      'Una etiqueta es compon de lletres, dígits, _ i -, amb / entre les parts';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Reanomenada a #$tag en $notes nota/notes';
  @override
  String tagRenameFailed(int failed) => " ($failed no s'han pogut escriure)";

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'El títol "$from" ara és "$to": vols actualitzar els enllaços a $notes '
      'nota/notes?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      "S'han reanomenat $headings títols: vols actualitzar els enllaços a "
      '$notes nota/notes?';
  @override
  String get headingLinksUpdate => 'Actualitza els enllaços';
  @override
  String headingLinksDone(int notes) =>
      'Enllaços actualitzats a $notes nota/notes';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Mencions sense enllaç';
  @override
  String get unlinkedMentionsEmpty =>
      'Cap altra nota esmenta aquesta sense enllaçar-la';
  @override
  String get unlinkedMentionsLink => 'Enllaça';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'No s’ha trobat l’enllaç';
  @override
  String get headingNotFoundTitle => 'No s’ha trobat el títol';
  @override
  String get blockNotFoundTitle => 'No s’ha trobat el bloc';
  @override
  String get ambiguousLinkTitle => 'Diverses notes coincideixen';
  @override
  String get linksToNoteTitle => 'Enllaços a aquesta nota';
  @override
  String get linksToNoteEmpty => 'Cap nota enllaça aquí encara';
  @override
  String get linksToNoteEmbed => 'incrustada';
  @override
  String get linksToNoteFurther => 'Esmentada més avall';
  @override
  String linksUpdating(int done, int total) =>
      'Actualitzant enllaços: $done de $total';
  @override
  String get openLinkFailed => 'No s’ha pogut obrir l’enllaç';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'La nota no existeix';
  @override
  String missingNoteDialogBody(String path) => 'Crear «$path»?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Fetes';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Totes les dates';
  @override
  String get todoFilter => 'Filtra';
  @override
  String get todoNoTokens => 'Cap token en aquesta llista';
  @override
  String get todoEmptyOpen => 'Encara no hi ha tasques obertes';
  @override
  String get todoEmptyFiltered => 'Cap tasca coincideix';
  @override
  String get todoTitle => 'Per fer';
  @override
  String get todoAddTooltip => 'Afegeix tasca';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'El format todo.txt';
  @override
  String get todoHelpTooltip => 'Informació del format';
  @override
  String get todoHelpIntro =>
      'Les teves tasques són un fitxer de text normal, una tasca per '
      'línia. Niman escriu la sintaxi per tu, però no s’oculta res: '
      'pots editar el fitxer a qualsevol editor i Niman el torna a '
      'llegir.';
  @override
  String get todoHelpFilesTitle => 'Els dos fitxers';
  @override
  String get todoHelpFilesBody =>
      'Les tasques obertes viuen a todo.txt a l’arrel de la '
      'biblioteca. Completa una i la línia es mou a done.txt, així '
      'todo.txt es manté curt. Si una línia completada torna a caure a '
      'todo.txt, Niman l’arxiva la propera vegada que llegeix els '
      'fitxers.';
  @override
  String get todoHelpLineTitle => 'L’anatomia d’una línia';
  @override
  String get todoHelpLineBody =>
      'Tot abans de la descripció és opcional i ha de venir en aquest '
      'ordre:';
  @override
  String get todoHelpDoneBody =>
      'Marca la tasca com a feta. Niman l’afegeix quan marques la '
      'casella de verificació.';
  @override
  String get todoHelpPriority => '(A) a (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritat. A és la més alta. Es mostra com una insignia a la '
      'llista.';
  @override
  String get todoHelpDatesBody =>
      'La data de completament, i llavors la data de creació. Amb només '
      'una data, és la data de creació, llevat que la línia comenci amb x.';
  @override
  String get todoHelpTokensTitle => 'Projectes, contextos i etiquetes';
  @override
  String get todoHelpTokensBody =>
      'Per tota la descripció, una paraula amb un d’aquests prefixos '
      'es converteix en una pastilla que es pot filtrar. Res és '
      'predefinit: un token existeix en el moment que l’escrius.';
  @override
  String get todoHelpProjectBody =>
      'El que la tasca pertany, per exemple +cuina o +treball.';
  @override
  String get todoHelpContextBody =>
      'On o com la fas, per exemple @casa o @reunions.';
  @override
  String get todoHelpHashtagBody =>
      'Una etiqueta lliure, per tot el que no cobreixen les altres dues.';
  @override
  String get todoHelpTagsTitle => 'Dates i recordatoris';
  @override
  String get todoHelpTagsBody =>
      'Aquestes són etiquetes clau:valor. Niman les escriu des del '
      'diàleg de tasques i les llegeix allà on apareguin a la línia.';
  @override
  String get todoHelpDueBody =>
      'La data límit. Controla la insignia de color i els filtres de '
      'data.';
  @override
  String get todoHelpRemBody =>
      'Quan s’ha d’enviar una notificació, en el teu horari '
      'local. Es dispara amb la pantalla apagada i l’app tancada.';
  @override
  String get todoHelpRemDesktop =>
      'A l’escriptori, Niman ha d’estar en execució quan '
      'arribi l’hora: el recordatori es mostra mentre l’app '
      'és oberta i no res es dispara quan està tancada.';
  @override
  String get todoHelpOtherBody =>
      'Conservat exactament com està escrit, perquè les etiquetes '
      'd’altres apps de todo.txt sobreviuen un viatge. Niman no '
      'actua sobre elles, rec: included: una tasca recurrent no es '
      'repeteix encara.';
  @override
  String get todoHelpEditTitle => 'Edició fora de Niman';
  @override
  String get todoHelpEditBody =>
      'Una tasca que no has tocat s’escriu de nou byte a byte, '
      'espais estranys inclosos. Edita una línia i Niman reescriu just '
      'aquesta línia en el seu format canònic i deixa la resta del '
      'fitxer intacta.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Afegeix tasca';
  @override
  String get todoEditTitle => 'Edita tasca';
  @override
  String get todoDescriptionHint => 'Descripció';
  @override
  String get todoCancel => 'Cancel·la';
  @override
  String get todoSave => 'Guarda';
  @override
  String get todoEditAction => 'Edita';
  @override
  String get todoDeleteAction => 'Esborra';
  @override
  String get todoSetDue => 'Estableix venciment';
  @override
  String get todoDueTomorrow => 'Demà';
  @override
  String get todoDueNextWeek => 'D’aquí a una setmana';
  @override
  String get todoPickDate => 'Tria una data…';
  @override
  String get todoQuickAddHint => 'Afegeix una tasca — +projecte @context due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Endarrerida';
  @override
  String get todoDueToday => 'Avui';
  @override
  String get todoDueNext7 => 'Pròxims 7 dies';
  @override
  String get todoDueNoDate => 'Sense data';
  @override
  String get todoSectionLater => 'Més endavant';
  @override
  String todoSectionPriority(String letter) => 'Prioritat $letter';
  @override
  String get todoSectionNoPriority => 'Sense prioritat';
  @override
  String get todoClearFilters => 'Esborra';
  @override
  String todoFilteredCount(int shown, int total) => '$shown de $total';
  @override
  String todoFilterActive(int count) => 'Filtra · $count';
  @override
  String todoDoneOn(String date) => 'Feta $date';
  @override
  String get todoRowDue => 'Caduca';
  @override
  String get todoRowDueToday => 'Caduca avui';
  @override
  String get todoSortTooltip => 'Ordena';
  @override
  String get todoSortDue => 'Data límit';
  @override
  String get todoSortPriority => 'Prioritat';
  @override
  String get todoSortCreation => 'Data de creació';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Cap';
  @override
  String get todoMorePriorities => 'Més…';
  @override
  String get todoPriorityTitle => 'Prioritat';
  @override
  String get todoNoDueDate => 'Sense data límit';
  @override
  String get todoNoReminder => 'Sense recordatori';
  @override
  String get todoAddProject => '+ Projecte';
  @override
  String get todoAddContext => '@ Contexte';
  @override
  String get todoAddHashtag => '# Etiqueta';
  @override
  String get todoColumnProjects => 'Projectes';
  @override
  String get todoColumnContexts => 'Contextos';
  @override
  String get todoColumnTags => 'Etiquetes';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Recordatoris de tasques';
  @override
  String get todoReminderChannelDescription =>
      'Notificacions programades per a tasques amb hora de recordatori.';
  @override
  String get todoReminderBody => 'Recordatori de tasques';
  @override
  String get todoReminderFallbackTitle => 'Recordatori de tasques';
  @override
  String get todoReminderBlocked =>
      'Les notificacions estan desactivades, per tant els recordatoris no '
      'es mostren.';
  @override
  String get todoReminderBattery =>
      'L’optimització de bateria està activada per a Niman. El '
      'sistema pot posar l’app en sospens i perdre recordatoris '
      'pendents.';
  @override
  String get todoReminderInexact =>
      'Aquest dispositiu no permet alarmes exactes, per tant un '
      'recordatori pot arribar uns minuts més tard amb la pantalla '
      'apagada.';
  @override
  String get reminderShowTokensTitle =>
      'Etiquetes a les notificacions de recordatori';
  @override
  String get reminderShowTokensSubtitle =>
      'Manté +projecte, @context i #etiqueta a la notificació. Si està '
      'desactivat, només el text de la tasca.';
  @override
  String get todoReminderFixAction => 'Obre la configuració';
  @override
  String get todoReminderDismissAction => 'Descarta';
  @override
  String get todoReminderDue => 'Caducitat';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'D’acord';
  @override
  String get actionCancel => 'Cancel·la';
  @override
  String get actionDownload => 'Baixa';
  @override
  String get actionCreate => 'Crea';
  @override
  String get actionNew => 'Nova';
  @override
  String get actionSave => 'Guarda';
  @override
  String get actionClear => 'Buida';
  @override
  String get actionChoose => 'Tria';
  @override
  String get actionDelete => 'Esborra';
  @override
  String get actionRename => 'Canvia el nom';
  @override
  String get renameNameInvalid =>
      'El nom conté un caràcter que el sistema de fitxers rebutja.';
  @override
  String renameNameTaken(String name) => 'Aquesta carpeta ja té «$name».';
  @override
  String get actionMove => 'Mou';
  @override
  String get actionDuplicate => 'Duplica';
  @override
  String get saveAndClose => 'Guarda i tanca';
  @override
  String get closeUnsavedTitle => 'Canvis sense guardar';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” té canvis encara no guardats. '
          'Guardar-los abans de tancar?';
    }
    return '${names.length} notes tenen canvis encara no guardats. '
        'Guardar-los abans de tancar?';
  }

  @override
  String get closeSaveFailed => 'No s’ha pogut guardar; segueix oberta.';
  @override
  String get actionRestore => 'Restaura';
  @override
  String get actionEmpty => 'Buideja';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Amaga el panell lateral';
  @override
  String get showSidebarTooltip => 'Mostra el panell lateral';
  @override
  String get windowMinimizeTooltip => 'Minimitza';
  @override
  String get windowMaximizeTooltip => 'Maximitza';
  @override
  String get windowRestoreTooltip => 'Restaura';
  @override
  String get windowCloseTooltip => 'Tanca';
  @override
  String get tabFiles => 'Notes';
  @override
  String get tabSearch => 'Cerca';
  @override
  String get tabSettings => 'Configuració';
  @override
  String get quickNoteTitle => 'Nota ràpida';
  @override
  String get treeEmpty => 'Encara no hi ha notes';
  @override
  String get railHidePlace => 'Amaga de la barra';
  @override
  String get emptyLibraryTitle => 'Encara no hi ha res aquí';
  @override
  String get emptyLibraryBody =>
      'Cada nota és un fitxer Markdown a la carpeta que has triat.';
  @override
  String get emptyLibraryWrite => 'Escriu la primera nota';
  @override
  String get emptyLibraryWriteHint => 'Posa-li nom i comença a escriure';
  @override
  String get emptyLibraryImportFolderHint => 'També un vault d’Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Importa de Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Del fitxer exportat';
  @override
  String get selectANote => 'Tria una nota';
  @override
  String get showListTooltip => 'Mostra la llista';
  @override
  String get editRawTooltip => 'Edita en brut';

  @override
  String get sortLastModified => 'Darrera modificació';

  @override
  String get sortDateCreated => 'Data de creació';

  @override
  String get sortSize => 'Mida';

  @override
  String get sortAscending => 'Ascendent';

  @override
  String get sortDescending => 'Descendent';
  @override
  String get viewList => 'Llista';
  @override
  String get viewGrid => 'Quadrícula';
  @override
  String get viewGroup => 'Visualització';
  @override
  String get folderUpTooltip => 'Amunt (Alt+Amunt)';
  @override
  String get breadcrumbMoreTooltip => 'Més carpetes';
  @override
  String get libraryCrumb => 'Biblioteca';
  @override
  String folderEmpty(String name) => 'Encara no hi ha res a $name';
  @override
  String get folderEmptyHint =>
      'Toqueu + per crear una nota o una carpeta aquí.';
  @override
  String get newNoteTitle => 'Nota nova';
  @override
  String get newItemTooltip => 'Nou';
  @override
  String get closeMenuTooltip => 'Tanca';
  @override
  String get shellActionFailed => 'No s’ha pogut acabar l’acció';
  @override
  String get newFolderTitle => 'Carpeta nova';
  @override
  String get newNoteSameFolder => 'Nova nota a la mateixa carpeta';
  @override
  String get newFromTemplateSameFolder =>
      'Nova des de plantilla a la mateixa carpeta';
  @override
  String trashOriginalPath(String path) => 'era a $path';
  @override
  String get trashOriginalRoot => 'era a l\u2019arrel de la biblioteca';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 element' : '$count elements';
  @override
  String get newNoteHere => 'Nota nova aquí';
  @override
  String get newAudioNoteHere => 'Nota de veu nova aquí';
  @override
  String get newSlidesHere => 'Nova presentació aquí';
  @override
  String get newFlashcardsHere => 'Targetes noves aquí';
  @override
  String get newFolderHere => 'Carpeta nova aquí';
  @override
  String get newListNoteTitle => 'Nota de llista nova';
  @override
  String get newListNoteDefault => 'La meva llista';
  @override
  String get setAsQuickNote => 'Estableix com a nota ràpida';
  @override
  String get currentQuickNote => 'Nota ràpida actual';
  @override
  String pinnedSectionCount(int count) => 'Fixades · $count';
  @override
  String get templateFolderTitle => 'Carpeta de plantilles';
  @override
  String get newFromTemplateTitle => 'Nova des d’una plantilla';
  @override
  String get newFromTemplateHere => 'Nova des d’una plantilla aquí';
  @override
  String get templateOpenFailed => 'No s’ha pogut obrir la plantilla';
  @override
  String get templateFormTitle => 'Ompla la plantilla';
  @override
  String get templateFormBacklink => 'Enllaçat des de';
  @override
  String get templateFormNoNote => 'Cap nota';
  @override
  String get templateFormPickNote => 'Tria la nota';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Espais reservats de la plantilla';
  @override
  String get templateHelpSubtitle =>
      'Data, títol i els altres valors per omplir';
  @override
  String get quickNoteSubtitle => 'La nota que obre la pestanya de nota ràpida';
  @override
  String get listFolderSubtitle => 'Les llistes noves de tasques';
  @override
  String get templateFolderSubtitle => 'L’origen de «Nova des de plantilla»';
  @override
  String get attachmentsFolderSubtitle =>
      'Imatges i àudio inserits en una nota';
  @override
  String get templateHelpIntro =>
      'Una plantilla és una nota normal amb forats. Crear una nota '
      'des d’ella copia el text i omple els forats.';
  @override
  String get templateHelpUnknown =>
      'Un espai reservat que Niman no coneix es conserva exactament com '
      'està escrit, per tant un error d’escritura apareix a la nota '
      'en lloc de rompre silenciosament una línia.';
  @override
  String get templateHelpValuesTitle => 'Valors';
  @override
  String get templateHelpTitleBody =>
      'El nom amb què s’ha de crear '
      'la nota.';
  @override
  String get templateHelpDateBody =>
      'Avui, i l’hora actual. Ambdós accepten un format: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Data i hora juntes.';
  @override
  String get templateHelpUuidBody =>
      'Un identificador nou, un de diferent per aparició.';
  @override
  String get templateHelpCounterBody =>
      'Un número que compta per nom, conservat entre reinicis: la '
      'primera nota escriu 1, la següent 2. El mateix nom en una nota '
      'escriu el mateix número; combina-ho amb |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Posa el cursor aquí quan es crea la nota; el marcador no '
      's’escriu. El primer marcador guanya, sense filtres, només '
      'notes noves — i el teclat també s’obre amb l’enfocament '
      'automàtic desactivat.';
  @override
  String get templateHelpDatesTitle => 'Escriure una data';
  @override
  String get templateHelpDatesBody =>
      'Aquests representen parts de la data en un format. Tot el que no '
      'és això és literal, i el text entre cometes senceres també és '
      'literal. Els noms de mes i dia de setmana segueixen l’idioma '
      'de l’app.';
  @override
  String get templateHelpYear => 'l’any: 2026, 26';
  @override
  String get templateHelpMonth => 'el mes: 03, 3, març, mar';
  @override
  String get templateHelpDay => 'el dia: 09, 9, dilluns, dl';
  @override
  String get templateHelpTime => 'hores, minuts, segons';
  @override
  String get templateHelpWeek => 'la setmana ISO i el trimestre: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtres';
  @override
  String get templateHelpFiltersBody =>
      'Un valor pot anar seguit de filtres, aplicats de dreta a '
      'esquerra.';
  @override
  String get templateHelpCaseBody =>
      'Majúscules, minúscules, i la primera lletra de cada paraula — una '
      'paraula que tu hagis escrit amb majúscula inicial no es toca.';
  @override
  String get templateHelpSlugBody =>
      'La forma d’enllaç del text, per construir un enllaç wiki.';
  @override
  String get templateHelpPadBody =>
      'Retalla els extrems; omple amb zeros fins a un ample; usa una '
      'alternativa quan el valor és buit.';
  @override
  String get templateHelpShiftBody =>
      'Mou una data per dies, setmanes, mesos o anys — la conferència de '
      'la setmana vinent, el fitxer del mes passat.';
  @override
  String get templateHelpSnapBody =>
      'Fixa una data al principi o al final de la setmana, el mes o '
      'l’any.';
  @override
  String get templateHelpAskTitle => 'Preguntar-te alguna cosa';
  @override
  String get templateHelpAskBody =>
      'Un formulari es mostra abans de crear la nota, un camp per '
      'pregunta — i un per l’enllaç invers, quan la plantilla en '
      'vulgui. La mateixa etiqueta dues vegades és una pregunta, i la '
      'seva resposta omple totes les aparicions — la carpeta i el nom '
      'de fitxer inclosos.';
  @override
  String get templateHelpAskFieldBody =>
      'Un camp on escriure; el text després del segon punt i coma és com '
      'comença.';
  @override
  String get templateHelpChoiceBody =>
      'Una selecció d’una llista, separada per comes.';
  @override
  String get templateHelpWhereTitle => 'On cau la nota';
  @override
  String get templateHelpWhereBody =>
      'Aquestes no són text: són instruccions, i viuen en un bloc niman: '
      'al propi frontmatter de la plantilla. El bloc s’executa i es '
      'suprimeix després, per tant mai es mostra a la nota. El seu valor '
      'pot contenir espais reservats.';
  @override
  String get templateHelpFolderBody =>
      'La carpeta on es crea la nota, creada si no existeix. Sense '
      'això, la nota cau on eres.';
  @override
  String get templateHelpFilenameBody =>
      'Què s’anomena la nota. Una plantilla que això digui no se li '
      'demana un nom.';
  @override
  String get templateHelpAppendBody =>
      'Afegeix a la nota si ja hi és, en lloc de crear-ne una altra. '
      'Això és el que fa que un mes de reunions sigui un sol fitxer.';
  @override
  String get templateHelpOpenBody =>
      'Què passa quan la nota existeix: l’editor (predeterminat), '
      'la previsualització, o res — la nota s’arxiva i quedes on '
      'eres.';
  @override
  String get templateHelpAroundTitle => 'D’on ha vingut';
  @override
  String get templateHelpParentBody =>
      'Una nota que trius al formulari, que se t’ofereix a la '
      'pantalla; escriu [[{{parent}}]] per a un enllaç enrere.';
  @override
  String get templateHelpFolderValueBody => 'La carpeta on ha caigut la nota.';
  @override
  String get templateHelpProjectBody =>
      'La carpeta del projecte on es crea la nota; buida fora d’un projecte.';
  @override
  String get templateHelpClipboardBody =>
      'Què hi ha al porta-retalls, i la selecció de l’editor quan '
      'la nota ha començat des d’una.';
  @override
  String get templateHelpIncludeTitle => 'Reutilitzar una part';
  @override
  String get templateHelpIncludeBody =>
      'Enganxa una altra plantilla, de manera que deu plantilles puguin '
      'compartir una llista de verificació. Es busca primer a la carpeta '
      'de plantilles, i .md es pot ometre. Les seves pròpies preguntes '
      'entren al mateix formulari.';
  @override
  String get templateHelpExampleTitle => 'Tot junt';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ no hi ha plantilla “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” s’inclou a si mateixa';
  @override
  String includeTooDeep(String path) => '⚠ “$path” és massa enfilada';
  @override
  String get frontmatterTitle => 'Propietats';
  @override
  String get frontmatterPanelTitle => 'Tauler de propietats';
  @override
  String get frontmatterPanelSubtitle =>
      'Mostra les propietats de la nota a sobre. Tancat fins que '
      'l’obriu.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Tauler de propietats en mode font';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Mostra’l també sobre el text font, on el bloc frontmatter ja '
      'es veu.';

  @override
  String get convertHtmlOnPasteTitle => "Converteix l'HTML en enganxar";

  @override
  String get convertHtmlOnPasteSubtitle =>
      "El text copiat d'una pàgina web s'enganxa com a Markdown. L'ordre "
      '«Enganxa com a Markdown» enganxa llavors el text net.';
  @override
  String get smartTypographyTitle => 'Tipografia intel·ligent';
  @override
  String get smartTypographySubtitle =>
      'En escriure, les cometes rectes passen a ser tipogràfiques '
      'segons la llengua de la nota, -- una ratlla en, --- una '
      'ratlla em i ... punts suspensius. Mai en codi, fórmules ni '
      'propietats.';
  @override
  String get frontmatterShowRaw => 'YAML en brut';
  @override
  String get frontmatterShowFields => 'Camps';
  @override
  String get frontmatterAddField => 'Afegeix una propietat';
  @override
  String get frontmatterNewField => 'Propietat nova';
  @override
  String get frontmatterEditField => 'Edita la propietat';
  @override
  String get frontmatterKeyLabel => 'Clau';
  @override
  String get frontmatterValueLabel => 'Valor';
  @override
  String get frontmatterTypeLabel => 'Tipus';
  @override
  String get frontmatterListHint => 'Separa els elements amb comes';
  @override
  String get frontmatterRemoveField => 'Elimina la propietat';
  @override
  String get frontmatterNoFields => 'Cap propietat';
  @override
  String get frontmatterKeyUnavailable =>
      'Aquesta propietat ja existeix i no es pot editar aquí.';
  @override
  String get frontmatterTypeText => 'text';
  @override
  String get frontmatterTypeNumber => 'nombre';
  @override
  String get frontmatterTypeDate => 'data';
  @override
  String get frontmatterTypeBoolean => 'booleà';
  @override
  String get frontmatterTypeList => 'llista';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter no llegit: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'El frontmatter de “$template” no es pot llegir, per tant la '
      'carpeta i el nom de fitxer no han fet res: $reason';
  @override
  String get templatePickerTitle => 'Tria una plantilla';
  @override
  String templatePickerEmpty(String folder) =>
      'Encara no hi ha plantilles. Posa una nota a $folder/ i serà una.';

  // Tree actions.
  @override
  String get actionPin => 'Fixa';
  @override
  String get actionUnpin => 'Desfixa';
  @override
  String get pinToWidget => 'Fixa al giny d’inici';
  @override
  String get pinnedForWidget =>
      'Fixat: ara col·loca el giny de Nota a la pantalla d’inici';
  @override
  String get pinWidgetUnavailable =>
      'Els ginys de la pantalla d’inici estan disponibles a Android';

  @override
  String get widgetOffTodo =>
      'La llista Per fer està desactivada en aquesta biblioteca';
  @override
  String get widgetOffStudy => 'L’estudi està desactivat en aquesta biblioteca';
  @override
  String get widgetOffWidgets =>
      'Els ginys de la pantalla d’inici estan '
      'desactivats en aquesta biblioteca';
  @override
  String get widgetOpenFeatures => 'Obre les funcions';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Mostra al gestor de fitxers';
  @override
  String get openInDefaultApp => 'Obre amb l’aplicació per defecte';
  @override
  String get newTab => 'Pestanya nova';
  @override
  String get launcherRecent => 'Notes recents';
  @override
  String get openNotesTooltip => 'Notes obertes';
  @override
  String get closeTabTooltip => 'Tanca';
  @override
  String get openInNewTab => 'Obre en una pestanya nova';
  @override
  String get splitRight => 'Divideix a la dreta';
  @override
  String get splitDown => 'Divideix a sota';
  @override
  String get moveToOtherPane => 'Mou a l’altra subfinestra';
  @override
  String get openBeside => 'Obre al costat';
  @override
  String get actionOpen => 'Obre';
  @override
  String get revealInTree => 'Mostra a l’arbre';
  @override
  String get closeAllNotes => 'Tanca-les totes';
  @override
  String get tabCloseOthers => 'Tanca les altres';
  @override
  String get tabCloseToRight => 'Tanca les de la dreta';
  @override
  String get copyPathAction => 'Copia el camí';
  @override
  String get copyAsWikilinkAction => 'Copia com a enllaç wiki';
  @override
  String get sidePanelTooltip => 'Mostra o amaga el plafó lateral';
  @override
  String get historyAllVersions => 'Totes les versions';
  @override
  String get commandPaletteTitle => 'Paleta d’ordres';
  @override
  String get goToNoteTitle => 'Ves a la nota';
  @override
  String get paletteGroupNote => 'Nota';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Visualització';
  @override
  String get paletteGroupLibrary => 'Biblioteca';
  @override
  String get paletteGroupGoTo => 'Ves a';
  @override
  String get appMenuTooltip => 'Menú';
  @override
  String get appMenuHelp => 'Ajuda';
  @override
  String get macMenuWindow => 'Finestra';
  @override
  String get paletteGroupJournal => 'Diari';
  @override
  String get journalToday => 'Entrada d’avui';
  @override
  String get journalPrevious => 'Entrada anterior';
  @override
  String get journalNext => 'Entrada següent';
  @override
  String get commandNeedJournalEntry => 'Cal una entrada del diari oberta';
  @override
  String journalCreateAsk(String day) =>
      'Encara no hi ha cap entrada per a $day. La vols crear?';
  @override
  String journalTemplateMissing(String path) =>
      'No s’ha pogut llegir la plantilla del diari $path: l’entrada s’ha '
      'creat sense.';
  @override
  String get journalIntro =>
      'Una nota al dia, creada a partir d’una plantilla la primera vegada que '
      'obres aquell dia. Aquests paràmetres viatgen amb la biblioteca.';
  @override
  String get journalFolderTitle => 'Carpeta del diari';
  @override
  String get journalFolderSubtitle => 'On van les entrades';
  @override
  String get journalEntryNameTitle => 'Nom de l’entrada';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM o M, DD o D per a la data; / crea una carpeta; el text 'entre "
      "cometes' es queda tal qual";
  @override
  String journalEntryNamePreview(String path) => 'Entrada d’avui: $path';
  @override
  String get journalEntryNameInvalid =>
      'Cal YYYY, un mes (MM o M) i un dia (DD o D), i res que un nom de '
      'fitxer no pugui contenir';
  @override
  String get journalTemplateTitle => 'Plantilla';
  @override
  String get journalTemplateSubtitle => 'Amb què comença una entrada nova';
  @override
  String get journalTemplateNone => 'Cap: un títol amb la data';
  @override
  String get journalDayStartTitle => 'Un dia nou comença a les';
  @override
  String get journalDayStartSubtitle =>
      'Et fas tard? A les 04:00 la nit queda en el dia anterior';
  @override
  String get journalRecent => 'Recents';
  @override
  String journalStreak(int days) => 'Ratxa en dies: $days';
  @override
  String get journalOnThisDay => 'Un dia com avui';
  @override
  String get journalWeeklyReview => 'Revisió setmanal';
  @override
  String get journalTasksDone => 'Tasques fetes';
  @override
  String get journalWeekEmpty => 'Res aquesta setmana';
  @override
  String get journalNoEntry => 'Cap entrada per a aquest dia';
  @override
  String get journalOpenEntry => 'Obre';
  @override
  String get journalNewEntry => 'Nova entrada del diari';
  @override
  String get journalShowCalendar => 'Mostra el calendari';
  @override
  String get journalFabToday => 'Entrada d’avui del diari';
  @override
  String get journalEvents => 'Esdeveniments';
  @override
  String get journalDayEntry => 'Entrada del dia';
  @override
  String get journalDayTasks => 'Tasques del dia';
  @override
  String journalWeek(int week) => 'Setmana $week';
  @override
  String journalDueOn(String day) => 'Venç el $day';
  @override
  String get commandsTitle => 'Ordres';
  @override
  String get commandsIntro =>
      "La paleta d'ordres només ofereix les ordres que es poden executar on "
      'ets. Aquí hi són totes, i quan apareix cadascuna.';
  @override
  String get commandsKeysNote =>
      'Aquí no es canvia res. Les tecles són les definides a Dreceres de '
      'teclat i segueixen qualsevol canvi fet allà.';
  @override
  String get commandsOpenShortcuts => 'Canvia les tecles a Dreceres de teclat';
  @override
  String get commandsChangeKeyTooltip => 'Canvia a Dreceres de teclat';
  @override
  String get commandsSubtitle =>
      'El que pot executar la paleta d’ordres, i quan';
  @override
  String get keyboardShortcutsSubtitle => 'Canvia les tecles de cada ordre';
  @override
  String get commandNeedNone => 'Sempre disponible';
  @override
  String get commandNeedOpenNote => 'Cal una nota oberta';
  @override
  String get commandNeedTextNote => 'Cal una nota de text oberta';
  @override
  String get commandNeedProseNote => 'Cal una nota en prosa';
  @override
  String get commandNeedWideWindow => 'Només amb finestra ampla';
  @override
  String get commandNeedDesktop => "Només a l'escriptori";
  @override
  String get commandNeedNotInZen => 'Fora del mode Zen';
  @override
  String get commandNeedZenRoom =>
      'Escriptori, amb una nota oberta en una pestanya';
  @override
  String get commandNeedPreview =>
      'Amb la previsualització activada, en una nota de text';
  @override
  String get commandNeedTwoEditors => 'Amb tots dos editors activats';
  @override
  String get searchBoxLabel => 'Cerca o executa';
  @override
  String get searchCloseTooltip => 'Tanca la cerca';
  @override
  String get paletteAll => 'Tot';
  @override
  String get paletteShowAllBeside => 'Mostra tots els resultats al costat';
  @override
  String get paletteShowAll => 'Mostra tots els resultats';
  @override
  String paletteNewNote(String text) => 'Nota nova «$text»';
  @override
  String get paletteFilterFooter => 'tab per filtrar';
  @override
  String get paletteHint => 'Cerca notes, tasques i ordres';
  @override
  String get paletteNoResults => 'Cap coincidència';
  @override
  String get paletteCommands => 'Ordres';
  @override
  String get paletteNotes => 'Notes';
  @override
  String get paletteFooter => '↑↓ per moure’t · ↵ per usar · esc per tancar';
  @override
  String get paletteFooterTouch =>
      'Toca per fer-ho servir · la xinxeta el manté a dalt';
  @override
  String get palettePinned => 'Fixats';
  @override
  String get palettePin => 'Fixa';
  @override
  String get paletteUnpin => 'Treu';
  @override
  String get palettePinFooter => 'alt+P per fixar';
  @override
  String get spellCheckScanning => 'S’està revisant la nota…';
  @override
  String get spellCheckAgain => 'Torna a revisar';
  @override
  String spellCheckCapped(int count) =>
      'Es mostren els primers $count: corregiu-ne alguns i torneu a revisar '
      'per veure la resta';
  @override
  String get dropHint =>
      'Deixeu anar fitxers Markdown per obrir-los, o una carpeta per '
      'importar-la';
  @override
  String get dropNothing =>
      'L’escriptori no ha lliurat cap fitxer en aquest arrossegament.';
  @override
  String get importFolderAction => 'Importa';
  @override
  String get notionImportTitle => 'Importa exportació de Notion';
  @override
  String get notionImportFailed =>
      'No s’ha pogut importar l’exportació de Notion';
  @override
  String get icsImportTitle => "Importa esdeveniments d'un fitxer .ics";
  @override
  String get icsExportTitle => 'Exporta els esdeveniments com a fitxer .ics';
  @override
  String icsImported(int count) => 'Esdeveniments importats: $count';
  @override
  String icsDuplicates(int count) => 'Ja són al calendari: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Esdeveniments repetits escrits dia a dia: $events, com a $lines '
      'esdeveniments';
  @override
  String icsUnsupported(int count) =>
      'Esdeveniments repetits només el primer dia: $count';
  @override
  String icsSkipped(int count) => 'Omesos: $count';
  @override
  String get icsImportFailed => "No s'ha pogut importar aquest fitxer";
  @override
  String icsExported(int count) => 'Esdeveniments exportats: $count';
  @override
  String get icsExportAll => 'Tots els esdeveniments';
  @override
  String get icsExportRange => 'Tria un interval…';
  @override
  String get icsExportQuestion => 'Quins esdeveniments vols exportar?';
  @override
  String dropRejected(String names) =>
      'Aquí només s’obren fitxers Markdown, llibres EPUB i carpetes: $names';
  @override
  String importFolderTitle(String name) => 'Voleu importar «$name»?';
  @override
  String importFolderBody(int count) =>
      'Els seus fitxers Markdown ($count) es copien en una carpeta nova de '
      'la biblioteca. La carpeta que heu deixat anar queda igual.';
  @override
  String importFolderDone(String folder) => 'Importat a $folder';
  @override
  String importFolderEmpty(String name) => 'No hi ha fitxers Markdown a $name';
  @override
  String get importFolderSettingsTitle => 'Importa una carpeta';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Els seus fitxers Markdown ($notes) es copien i les pàgines web ($pages) '
      'es converteixen en notes, en una carpeta nova de la biblioteca. La '
      'carpeta original queda igual.';
  @override
  String get importFolderTooLarge =>
      'Aquesta carpeta és massa gran per importar-la';
  @override
  String get importFolderFailed => 'No s’ha pogut importar la carpeta';
  @override
  String get importFolderReading => 'Llegint la carpeta…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importat a $folder (fitxers omesos: $count)';
  @override
  String get epubConvertCommand => 'Converteix un EPUB a Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Converteix un EPUB a Markdown';
  @override
  String get epubConvertReading => 'S’està llegint el llibre…';
  @override
  String get convertPerChapter => 'Una nota per capítol';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notes: $notes · carpetes: $folders';
  @override
  String get convertOneNote => 'Una nota';
  @override
  String get convertOneNoteDetail => 'Tot el llibre en una sola nota';
  @override
  String get convertInto => 'A';
  @override
  String get convertTargetNote => 'Nota Markdown';
  @override
  String get convertStart => 'Converteix';
  @override
  String convertProgress(int done, int total) =>
      'S’està escrivint $done de $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Convertit a $made (notes: $notes, imatges: $pictures)';
  @override
  String get epubConvertProtected =>
      'Aquest llibre està protegit (DRM): el seu text no es pot convertir';
  @override
  String epubConvertNotABook(String name) => '«$name» no és un EPUB llegible';
  @override
  String get epubConvertTooLarge =>
      'Aquest llibre és massa gran per convertir-lo';
  @override
  String get addBookToLibrary => 'Afegeix a la biblioteca';
  @override
  String addBookFailed(String name) =>
      'No s’ha pogut afegir $name a la biblioteca';
  @override
  String get convertChapterName => 'Capítol {n}';
  @override
  String get convertOpening => 'Pàgines preliminars';
  @override
  String get convertContents => 'Índex';
  @override
  String get epubConvertPickTitle => 'Trieu un EPUB per convertir';
  @override
  String get htmlConvertCommand => 'Converteix HTML a Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Converteix un fitxer HTML a Markdown';
  @override
  String get htmlConvertPickTitle => 'Trieu un fitxer HTML per convertir';
  @override
  String get htmlConvertReading => 'Llegint la pàgina…';
  @override
  String htmlConvertMany(int count) => 'Fitxers HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '«$name» no s’ha pogut llegir';
  @override
  String get htmlConvertTooLarge =>
      'Aquesta pàgina és massa gran per convertir-la';
  @override
  String get htmlConvertCharset =>
      'La codificació del text d’aquesta pàgina no és compatible';
  @override
  String get htmlDropTitle => 'Què voleu fer amb l’HTML deixat anar?';
  @override
  String get htmlDropConvertDetail =>
      'Crea una nota de la pàgina, amb les seves imatges';
  @override
  String get htmlDropAttach => 'Adjunta';
  @override
  String get htmlDropAttachDetail =>
      'Conserva el fitxer amb la nota oberta, tal com és';
  @override
  String get htmlDropBoth => 'Adjunta i converteix';
  @override
  String get htmlDropBothDetail =>
      'Conserva el fitxer amb la nota oberta i crea una nota de la pàgina';
  @override
  String get htmlDropNeedsNote =>
      'Per adjuntar cal tenir una nota oberta a la biblioteca';
  @override
  String get openFileTitle => 'Obre un fitxer';
  @override
  String get outsideFileNote =>
      'Fora de cap biblioteca: es desa on és, sense índex, sense historial, '
      'els enllaços no se segueixen';
  @override
  String get typewriterOn => 'Activa el mode màquina d’escriure';
  @override
  String get typewriterOff => 'Desactiva el mode màquina d’escriure';
  @override
  String get typewriterTitle => 'Mode màquina d’escriure';
  @override
  String get formatNoteTitle => 'Endreça el Markdown';
  @override
  String get formatNoteDone => 'La nota s’ha endreçat.';
  @override
  String get exportTitle => 'Exporta';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Fora de l’aplicació';
  @override
  String get exportDestinationOutsideDetail =>
      'Es desa on triïs, amb el diàleg del sistema';
  @override
  String get exportDestinationLibrary => 'A la biblioteca';
  @override
  String get exportDestinationLibraryDetail =>
      'S’escriu en una carpeta d’aquesta biblioteca';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exporta «$name» com a $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportació';
  @override
  String get pdfPaperTitle => 'Paper del PDF';
  @override
  String get pdfPaperSubtitle =>
      'El full on s’imprimeix un PDF exportat, per a totes les biblioteques';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportat a $place';
  @override
  String exportFailed(Object error) => 'L’exportació ha fallat: $error';
  @override
  String get exportSelectionName => 'Selecció';
  @override
  String get exportLibraryTitle => 'Exporta la biblioteca…';
  @override
  String get exportNoteTitle => 'Exporta la nota…';
  @override
  String get exportNoteOpenOne => 'Obre una nota per exportar-la';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Llibre sense metadades';
  @override
  String get exportEpubNoIndex =>
      'Aquesta carpeta no té cap index.md a l’arrel. El llibre portarà '
      'el nom de la carpeta i cap autor, portada ni sèrie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md no té frontmatter. El llibre portarà el nom de la '
      'carpeta i cap autor, portada ni sèrie.';
  @override
  String get exportAnyway => 'Exporta igualment';
  @override
  String get exportPdfPicture =>
      'El PDF és una imatge de les pàgines; instal·la un navegador per tenir '
      'text seleccionable.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'El motor de PDF ha fallat ($reason): la nota s’ha dibuixat '
      'com una imatge.';

  @override
  String get exportPdfNoEngineTitle => 'PDF com a imatge';

  @override
  String get exportPdfNoEngine =>
      "No s'ha trobat cap navegador en aquest ordinador. La nota es "
      'dibuixa com una imatge de les pàgines: el text no es pot '
      'seleccionar ni cercar, i una nota llarga triga més.';
  @override
  String get lintFixAll => 'Corregeix-ho tot';
  @override
  String get lintTooLong => 'Aquesta nota és massa llarga per revisar-la aquí.';
  @override
  String get formatNoteAlreadyTidy => 'La nota ja estava endreçada.';
  @override
  String get lintRulesTitle => 'Regles de Markdown';
  @override
  String get lintRulesSubtitle =>
      'Què arregla l’ordenació: línies buides a les llistes, caselles de '
      'tasca, espais després del marcador i blocs de codi.';
  @override
  String get lintRulesReset => 'Restaura els valors per defecte';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Totes $all' : '$on de $all';
  @override
  String get lintRuleTightLists => 'Llistes compactes';
  @override
  String get lintRuleTaskMarker => 'Caselles de tasca';
  @override
  String get lintRuleListSpacing => 'Espaiat de llistes';
  @override
  String get lintRuleClosingFence => 'Tancament del bloc de codi';
  @override
  String get lintRuleFenceLanguage => 'Llengua del bloc de codi';
  @override
  String get lintRuleJoinWrappedItems => 'Uneix els elements de llista partits';
  @override
  String get lintRuleJoinParagraphLines => 'Uneix els paràgrafs partits';
  @override
  String get lintRuleSplitParagraphLines => 'Separa les línies en paràgrafs';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Converteix els salts de línia forçats en paràgrafs';
  @override
  String get tidyOnCloseTitle => 'Endreça el Markdown en tancar';
  @override
  String get tidyOnCloseSubtitle =>
      'Quan tanqueu una nota que heu editat, el seu Markdown s’endreça com '
      'amb l’ordre «Endreça el Markdown». Les notes de més de 4 MB es '
      'queden com estan.';
  @override
  String get typewriterSubtitle =>
      'Mantén la línia que escriviu al mig de l’editor';
  @override
  String get zenMode => 'Mode zen';
  @override
  String get zoomIn => 'Amplia';
  @override
  String get zoomOut => 'Redueix';
  @override
  String get zoomReset => 'Restableix el zoom';
  @override
  String get zenModeEnter => 'Entra al mode zen';
  @override
  String get zenModeLeave => 'Surt del mode zen';
  @override
  String get keySpace => 'Espai';
  @override
  String get keyEnter => 'Retorn';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Retrocés';
  @override
  String get keyDelete => 'Supr';
  @override
  String get keyArrowUp => 'Amunt';
  @override
  String get keyArrowDown => 'Avall';
  @override
  String get keyArrowLeft => 'Esquerra';
  @override
  String get keyArrowRight => 'Dreta';
  @override
  String get keyHome => 'Inici';
  @override
  String get keyEnd => 'Fi';
  @override
  String get keyPageUp => 'Re Pàg';
  @override
  String get keyPageDown => 'Av Pàg';
  @override
  String get keyInsert => 'Insereix';
  @override
  String get shortcutNone => 'Cap drecera';
  @override
  String get shortcutRestoreDefaults => 'Restaura les predeterminades';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Tornar totes les dreceres tal com les porta Niman?';
  @override
  String get shortcutRevert => 'Torna a la predeterminada';
  @override
  String get shortcutClear => 'Treu la drecera';
  @override
  String get shortcutCapturePrompt =>
      'Premeu les tecles. Esc i Tab també es capturen: sortiu amb Cancel·la.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Afegiu Ctrl, Alt o Meta: una tecla sola és per escriure.';
  @override
  String get shortcutMove => 'Mou-la';
  @override
  String get shortcutUseAnyway => 'Fes-la servir igualment';
  @override
  String get shortcutUndo => 'Desfés';
  @override
  String get shortcutRedo => 'Refés';
  @override
  String shortcutCaptureTitle(String command) => 'Tecles per a $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys ja és de $other. La voleu moure aquí? $other es quedarà sense '
      'drecera.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys també és $what als camps de text i a l’editor. Allà l’agafarà '
      'la vostra ordre.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys també és $what als camps de text i a l’editor. Allà l’agafarà '
      'aquesta tecla del cursor.';
  @override
  String get openFileMissing => 'El fitxer d’aquesta nota no és al disc';
  @override
  String get openFileFailed =>
      'No s’ha pogut obrir aquesta nota fora del Niman';
  @override
  String get attachmentUnreadable => 'No s’ha pogut mostrar aquest fitxer.';
  @override
  String get attachmentMissing => 'Aquest fitxer no és al disc.';
  @override
  String get attachmentOpenFailed =>
      'No s’ha pogut obrir aquest fitxer fora del Niman.';
  @override
  String get pictureEditAction => 'Gira i retalla';
  @override
  String get pictureRotateLeft => "Gira a l'esquerra";
  @override
  String get pictureRotateRight => 'Gira a la dreta';
  @override
  String get pictureSaveCopy => 'Desa com a còpia';
  @override
  String get pictureReplace => "Substitueix l'original";
  @override
  String pictureSaved(String name) => 'Desada com a $name';
  @override
  String get pictureReplaced =>
      'Substituïda. La imatge antiga és a la paperera.';
  @override
  String get pictureEditFailed => "No s'ha pogut desar la imatge.";
  @override
  String get copyPlaceLink => "Copia l'enllaç a aquest punt";
  @override
  String get placeLinkCopied => 'Enllaç copiat';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => "Carpeta d'anotacions";
  @override
  String get annotationsFolderSubtitle => 'Notes que anoten un PDF o un llibre';
  @override
  String get captureFolderTitle => 'Carpeta de captures web';
  @override
  String get captureFolderSubtitle =>
      'Pàgines web i citacions capturades com a notes noves';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Carpeta d’exportació';
  @override
  String get exportOpensInSubtitle =>
      'On s’obre el diàleg de desar d’una exportació';
  @override
  String get exportOpensInSystem => 'On l’obri el sistema';
  @override
  String get exportOpensInLibrary => 'La carpeta d’aquesta biblioteca';
  @override
  String get annotationNoteSuffix => 'Anotació';
  @override
  String get annotateAction => 'Anota';
  @override
  String get annotationCommentHint => 'El teu comentari';
  @override
  String get annotationSaved => 'Anotació desada';
  @override
  String get annotationOpenNote => 'Obre la nota';
  @override
  String get annotationFailed => "No s'ha pogut desar l'anotació";

  @override
  String get bookmarks => 'Marcadors';

  @override
  String get bookmark => 'Marcador';

  @override
  String get bookmarkAdd => 'Posa un marcador aquí';

  @override
  String get bookmarkRemove => 'Elimina el marcador';

  @override
  String get bookmarkRemoved => 'S’ha eliminat el marcador';

  @override
  String get bookmarkFailed => 'No s’ha pogut desar el marcador';

  @override
  String get bookmarkNeedsLibrary =>
      'Afegiu-lo a la biblioteca per desar marcadors.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Llegeix en mode d’incògnit';

  @override
  String get incognitoStop => 'Desactiva el mode d’incògnit';

  @override
  String get incognitoOn => 'Incògnit: el punt de lectura no es desa';

  @override
  String get incognitoTurnOff => 'Desactiva';

  @override
  String get incognitoAsk =>
      'Voleu tornar al punt desat o continuar des d’aquí? Si continueu, '
      'aquest passa a ser el punt desat.';

  @override
  String get incognitoGoBack => 'Torna al punt desat';

  @override
  String get incognitoGoOn => 'Continua des d’aquí';

  @override
  String get bookmarksFilter => 'Filtra els marcadors';

  @override
  String get bookmarksEmpty =>
      'Encara no hi ha marcadors. El botó del marcador desa el lloc que esteu '
      'llegint.';

  @override
  String get bookmarkRename => 'Canvia el nom del marcador';

  @override
  String get movedToTrash => 'Moguda a la paperera';
  @override
  String get movedMessage => 'Mogut';
  @override
  String treeMarkedCount(int count) => 'Seleccionats: $count';
  @override
  String get holidaysTitle => 'Festes';
  @override
  String get holidaysShownTitle => 'Decoracions de festa';
  @override
  String get holidaysShownSubtitle =>
      'Un dibuix a l’inici els dies de festa, mai a les notes';
  @override
  String get holidaysMotionTitle => 'Animació';
  @override
  String get holidaysMotionSubtitle => 'Un cop al dia, menys de tres segons';
  @override
  String get holidaysDaysTitle => 'Dies';
  @override
  String get holidaysDaysSubtitle =>
      'Al principi els de la teva llengua, per triar-los un a un';
  @override
  String holidaysDaysValue(int on, int all) => '$on de $all';
  @override
  String get holidaysForEveryone => 'Per a tothom';
  @override
  String get holidaysForLanguage => 'Per a la teva llengua';
  @override
  String get holidaysOthers => 'Altres';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Cap d’Any',
    Holiday.valentine => 'Sant Valentí',
    Holiday.easter => 'Pasqua',
    Holiday.bookDay => 'Sant Jordi, Dia del Llibre',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Nadal',
    Holiday.epiphany => 'Reis',
    Holiday.lunarNewYear => 'Any Nou lunar',
    Holiday.carnival => 'Carnaval',
    Holiday.firstMarch => 'Primer de març (Mărțișor)',
    Holiday.midsummer => 'Solstici d’estiu',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Sant Nicolau',
  };
  @override
  String get treeBoxesTitle => 'Caselles sempre visibles';
  @override
  String get treeBoxesSubtitle =>
      'Una casella al final de cada fila de la llista de fitxers la marca amb '
      "un clic; obrir una nota manté les marques. Només a l'ordinador.";
  @override
  String get selectRowAction => 'Selecciona';
  @override
  String get selectAllInFolderAction =>
      'Selecciona tots els fitxers de la carpeta';
  @override
  String get deselectInFolderAction =>
      'Desselecciona els fitxers de la carpeta';
  @override
  String get selectionCloseTooltip => 'Desselecciona-ho tot';
  @override
  String get deletedMessage => 'Esborrat';
  @override
  String deleteForeverConfirm(String name) => '$name s’esborrarà permanentment';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Elimina també la nota que el descriu'
      : 'Elimina també les $count notes que el descriuen';

  @override
  String get deleteFileOnly => 'Elimina només el fitxer';
  @override
  String get chooseDestination => 'Tria el destí';
  @override
  String get libraryRoot => 'L’arrel de la biblioteca';
  @override
  String moveTitle(String name) => 'Mou $name';
  @override
  String headingLevelLabel(int level) => 'Títol $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Encara no hi ha nota ràpida. Tria una nota existent o crea-ne '
      'una — la nota ràpida s’obrirà aquí.';
  @override
  String get quickNoteChooseAction => 'Tria una nota…';
  @override
  String get quickNoteCreateAction => 'Crea una nota nova…';
  @override
  String get quickNoteNewTitle => 'Nota ràpida nova';
  @override
  String get quickNotePickerTitle => 'Tria la nota ràpida';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Carpeta nova';
  @override
  String get folderPickerEmpty => 'Encara no hi ha carpetes';
  @override
  String get folderPickerFilter => 'Filtra carpetes';
  @override
  String get listFolderTitle => 'Carpeta de llista';
  @override
  String get attachmentsFolderTitle => "Carpeta d'adjunts";

  // Trash (M1).
  @override
  String get trashEmpty => 'La paperera és buida';
  @override
  String get trashFilterHint => 'Filtra pel nom';
  @override
  String get trashNoMatches => 'Cap coincidència';
  @override
  String get trashEmptyAction => 'Buideja la paperera';
  @override
  String get trashEmptyConfirm =>
      'Això esborra permanentment tot el que hi ha a la paperera, '
      'inclosos els elements que Niman no hi ha posat.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name s’esborrarà permanentment (sense restauració)';
  @override
  String get trashDeletePermanently => 'Esborra permanentment';
  @override
  String get trashActionFailed => 'No s’ha pogut restaurar ni eliminar la nota';
  @override
  String get trashEmptyFailed => 'No s’ha pogut buidar la paperera';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Obre una carpeta de notes Markdown com a biblioteca';
  @override
  String get openLibraryExisting => 'Obre una existent';
  @override
  String get openLibraryCreate => 'Crea una nova';
  @override
  String get openLibraryCreateTitle => 'Crea una biblioteca nova';
  @override
  String get openLibraryFolderName => 'Nom de la carpeta';
  @override
  String get openLibraryChooseFolder => 'Tria la carpeta de la biblioteca';
  @override
  String get openLibraryNoneInDocuments =>
      'Encara no hi ha cap biblioteca aquí: creeu-ne una.';
  @override
  String get openLibraryChooseParent =>
      'Tria la carpeta on es crearà la biblioteca';
  @override
  String get openLibraryUnsupported =>
      'Aquesta carpeta no és compatible. Tria una carpeta a '
      'l’emmagatzematge del dispositiu.';
  @override
  String get indexingTitle => 'Indexant…';
  @override
  String get indexingPartial =>
      "Encara s'està indexant: els resultats poden ser incomplets.";
  @override
  String indexingCount(int done, int total) => '$done de $total notes';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Les teves biblioteques';
  @override
  String get libraryUnreachable => 'Inaccessible';
  @override
  String get libraryOpenedToday => 'Oberta avui';
  @override
  String get libraryOpenedYesterday => 'Oberta ahir';
  @override
  String libraryOpenedDaysAgo(int days) => 'Oberta fa $days dies';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Oberta ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Oberta ara';
  @override
  String get switchLibraryTitle => 'Canvia la biblioteca';
  @override
  String get libraryForget => 'Oblida';
  @override
  String libraryForgetTitle(String name) => 'Oblidar “$name”?';
  @override
  String get libraryForgetExplained =>
      'Es mourà d’aquesta llista. La carpeta, les notes i la '
      'configuració de la biblioteca dins d’ella no es toquen, i '
      'tornar a obrir-la la torna a posar.';

  @override
  String get libraryForgetOpenExplained =>
      'Aquesta biblioteca està oberta ara: primer es tanca i després surt '
      'de la llista. La carpeta, les notes i la configuració de la '
      'biblioteca que hi ha a dins no es toquen, i tornar-la a obrir la '
      'recupera.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Dóna accés als fitxers';
  @override
  String get storageAccessNeeded =>
      'Niman no pot llegir les teves notes sense “Accés a tots els '
      'fitxers”. Dóna-li-ho per obrir una biblioteca.';
  @override
  String get storageAccessExplained =>
      'Niman llegeix les teves notes com fitxers normals, per tant '
      'Android ha de donar-li accés a tots els fitxers. No s’envia '
      'res a cap lloc, i només es llegeix la carpeta de biblioteca que '
      'triïs.';
  @override
  String folderAccessDenied(Object error) =>
      'El sistema no ha donat accés a la carpeta: $error';
  @override
  String folderPickFailed(Object error) =>
      'No s’ha pogut triar una carpeta: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Camí de la biblioteca';
  @override
  String get reindexTitle => 'Torna a indexar ara';
  @override
  String get reindexDone => 'Reindexació completada';
  @override
  String get reindexFailed => 'No s’ha pogut tornar a llegir la biblioteca';
  @override
  String get closeLibraryTitle => 'Tanca la biblioteca';
  @override
  String get exportLogTitle => 'Exporta el registre de depuració';
  @override
  String get exportLogSubtitle =>
      'Guarda els esdeveniments registrats a un fitxer que triïs';
  @override
  String get exportLogEmpty => 'El búfer del registre de depuració està buit';
  @override
  String get quickNoteUnset => 'Encara no està establert';
  @override
  String exportLogDone(Object target) =>
      'Registre de depuració exportat a $target';
  @override
  String exportLogFailed(Object error) => 'L’exportació ha fallat: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'No s’ha trobat cap coincidència exacta de paraula sencera per '
      'a “$term”';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'S’han reemplaçat $occurrences ocurrencies de “$term” a '
      '$notes notes';
  @override
  String replaceSkipped(int skipped) => ' ($skipped notes obertes s’han omès)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'No s’ha trobat cap coincidència exacta de paraula sencera per '
      'a “$term” ${only == null ? 's’ha trobat' : 'trobat a $only'}';
  @override
  String get replaceScopeWholeLibrary => 'tota la biblioteca';
  @override
  String replaceScopeNote(String note) => 'a $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'a 1 nota' : 'a $count notes';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 nota no s’ha pogut escriure)'
      : ' ($count notes no s’han pogut escriure)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versió';
  @override
  String get changelogTitle => 'Registre de canvis';
  @override
  String get changelogEmpty => 'No hi ha entrades de registre disponibles';
  @override
  String get changelogProjectsNotice =>
      'Els projectes estan en ple desenvolupament: el seu funcionament encara '
      'pot canviar en les properes actualitzacions.';

  @override
  String changelogWhatsNew(String version) => 'Novetats a la versió $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historial';
  @override
  String get noteMenuTooltip => 'Accions de la nota';
  @override
  String get historyCurrentVersion => 'Versió actual';
  @override
  String get historyCurrentSubtitle => 'La nota tal com és ara';
  @override
  String get historyToday => 'Avui';
  @override
  String get historyYesterday => 'Ahir';
  @override
  String get historyReasonSession => 'abans d’editar';
  @override
  String get historyReasonInterval => 'durant l’edició';
  @override
  String get historyReasonRestore => 'abans de restaurar';
  @override
  String get historyReasonSync => 'abans de sincronitzar';
  @override
  String get historyReasonReplace => 'abans de reemplaçar';
  @override
  String get historyReasonExternal => 'canviada fora de Niman';
  @override
  String get historyReasonUnknown => 'recuperada';
  @override
  String get historySyncBase => 'base de sincronització';
  @override
  String get historyEmpty =>
      'Encara no hi ha versions. Niman en guarda una quan comences a editar '
      'la nota i després, com a màxim, una cada pocs minuts mentre escrius.';
  @override
  String historyKept(int kept, int limit) => '$kept de $limit versions';
  @override
  String get historyBaseKept =>
      'La base de sincronització es conserva més enllà del límit.';
  @override
  String get historyOff =>
      'L’historial està desactivat per a aquesta biblioteca '
      '(Configuració, Paperera i cronologia).';
  @override
  String get historyKeepAction => 'Conserva aquesta versió…';
  @override
  String get historyKeepTitle => 'Conserva la versió com a';
  @override
  String historyKeptDone(String name) => 'Conservada com a "$name"';
  @override
  String get historyReasonKept => 'conservada manualment';
  @override
  String get historyKeptRelease => 'Deixa de conservar';
  @override
  String get historyCompareTooltip => 'Compara dues versions';
  @override
  String get historyCompareAction => 'Compara';
  @override
  String get historyComparePick => 'Tria dues versions per comparar';
  @override
  String get historyCompareVersionsSubtitle =>
      'Què ha canviat de la versió més antiga a la més recent';
  @override
  String get historyLoadFailed => 'No s’ha pogut llegir l’historial';
  @override
  String get historyCompareSubtitle => 'Comparada amb la versió actual';
  @override
  String get historyTabChanges => 'Canvis';
  @override
  String get historyTabVersion => 'Versió';
  @override
  String get historyNoChanges => 'El mateix text que la versió actual.';
  @override
  String get historyRestoreAction => 'Restaura aquesta versió';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Restaurar la versió ($when)?';
  @override
  String get historyRestoreConfirmBody =>
      'Abans es guarda el text actual a l’historial, així que sempre pots '
      'tornar enrere.';
  @override
  String get historyRestoreConfirm => 'Restaura';
  @override
  String historyRestored(String when) => 'S’ha restaurat la versió ($when)';
  @override
  String get historyRestoreFailed => 'No s’ha pogut restaurar la versió';
  @override
  String get actionUndo => 'Desfés';
  @override
  String diffLineRange(int start, int end) => 'Línies $start–$end';
  @override
  String diffLineSingle(int line) => 'Línia $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 línia sense canvis' : '$count línies sense canvis';
  @override
  String get historyTakeHunk => 'Restaura-ho aquí';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Restaura 1 canvi' : 'Restaura $count canvis';
  @override
  String get historyRestoreSelectedConfirmBody =>
      "Els canvis triats tornen al text d'aquesta versió. La nota tal com és "
      'ara es conserva abans com a versió, així que ho pots desfer.';
  @override
  String get historyNoteChangedReloaded =>
      "La nota ha canviat mentre eres aquí: la comparació s'ha actualitzat.";
  @override
  String get historyVersionsTitle => 'Versions que es conserven';
  @override
  String get historyVersionsSubtitle => 'Per a cada nota';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Cap' : '$count';
  @override
  String get historyIntervalTitle => 'Nova versió com a màxim cada';
  @override
  String get historyIntervalSubtitle =>
      'Mentre escrius; començar a editar una nota sempre en guarda una';
  @override
  String get historyIntervalOff => 'No es desa cap versió';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcripció';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Cap';
  @override
  String get transcriptionLanguageTitle => 'Idioma';
  @override
  String get transcriptionLanguageSubtitle =>
      "L'idioma que es parla als teus enregistraments. Indicar-lo és més "
      'precís que detectar-lo.';
  @override
  String transcriptionLanguageApp(String language) => "Com l'app ($language)";
  @override
  String get transcriptionLanguageDetect => 'Detecta automàticament';
  @override
  String get transcriptionModelsTitle => 'Models de transcripció';
  @override
  String transcriptionModelsUsed(String size) => '$size en ús';
  @override
  String get transcriptionModelsInstalled => 'Baixats';
  @override
  String get transcriptionModelsDownloading => "S'estan baixant";
  @override
  String get transcriptionModelsAvailable => 'Disponibles';
  @override
  String get transcriptionModelsFooter =>
      "Els models es queden a l'emmagatzematge de l'app en aquest dispositiu. "
      'No es copien a la biblioteca ni es sincronitzen.';
  @override
  String get transcriptionModelDefault => 'Per defecte';
  @override
  String get transcriptionModelSlow => 'Lent';
  @override
  String get transcriptionModelHintTiny => 'El més ràpid, el menys precís';
  @override
  String get transcriptionModelHintBase =>
      'Bon equilibri entre velocitat i precisió';
  @override
  String get transcriptionModelHintSmall => 'Més precís, unes 3× més lent';
  @override
  String get transcriptionModelHintMedium => 'Molt precís, lent en un telèfon';
  @override
  String get transcriptionModelHintLarge =>
      'El més precís, necessita molta memòria';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Vols suprimir el model $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Allibera $size. Pots tornar a baixar el model més endavant.';
  @override
  String get downloadFailed =>
      "No s'ha pogut baixar. Comprova la connexió i torna-ho a provar.";
  @override
  String get actionRetry => 'Torna-ho a provar';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying =>
      "S'ha perdut la connexió, s'està tornant a provar…";
  @override
  String downloadPaused(String progress) => 'En pausa a $progress';
  @override
  String get actionResume => 'Reprèn';
  @override
  String get audioTranscribe => 'Transcriu';
  @override
  String get audioTrim => 'Retalla';
  @override
  String get audioTrimWavOnly => 'Només es poden retallar els clips WAV';
  @override
  String get audioTrimFailed => "No s'ha pogut retallar el clip.";
  @override
  String get audioTrimReplaced => 'Substituït. El clip antic és a la paperera.';
  @override
  String get audioTranscriptNote => 'Desa la transcripció com a nota';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name ja existeix. La substitueixo?';
  @override
  String get audioTranscriptNoteFailed => "No s'ha pogut desar la nota.";
  @override
  String get audioTranscribeUnsupported =>
      'Només enregistraments WAV en aquest dispositiu';
  @override
  String get transcriptionQueued => 'A la cua';
  @override
  String get transcriptionPreparing => "S'està preparant l'àudio…";
  @override
  String transcriptionRunning(int percent) => "S'està transcrivint… $percent %";
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      "S'està baixant $model · $percent %";
  @override
  String get transcriptionSaved => 'Transcripció afegida a la descripció';
  @override
  String get transcriptionNoSpeech =>
      "No s'ha reconegut cap veu en aquest enregistrament";
  @override
  String get transcriptionFailed => "No s'ha pogut transcriure";
  @override
  String get transcriptionPickModelTitle => 'Tria un model';
  @override
  String get transcriptionPickModelBody =>
      "La transcripció es fa en aquest dispositiu i l'enregistrament no "
      "s'envia mai. El model es baixa una sola vegada.";
  @override
  String get transcriptionPickModelAction => 'Baixa i transcriu';
  @override
  String get transcriptionModelRecommended => 'Recomanat';
  @override
  String get transcriptionExistingTitle =>
      'Aquest enregistrament ja té una descripció';
  @override
  String get transcriptionExistingBody =>
      'Vols substituir-la per la transcripció o afegir la transcripció a '
      'sota?';
  @override
  String get transcriptionAppend => 'Afegeix a sota';
  @override
  String get transcriptionReplace => 'Substitueix';
  @override
  String get settingsSectionSync => 'Sincronització';
  @override
  String get syncNotConfigured => 'Sense configurar per a aquesta biblioteca';
  @override
  String get syncNeverSynced => 'Mai sincronitzada';
  @override
  String syncLastSynced(String when) => 'Sincronitzada $when';
  @override
  String get syncRunning => 'Sincronitzant…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteca $library';
  @override
  String get syncUrlLabel => 'Adreça de la carpeta';
  @override
  String get syncUrlRequired => 'Introduïu l’adreça del servidor';
  @override
  String get syncUrlHint =>
      'La carpeta ha d’existir. Copia l’adreça tal com la mostra '
      'el servidor.';
  @override
  String get syncBackendWebdav => 'Servidor WebDAV';
  @override
  String get syncBackendFolder => 'Carpeta local';
  @override
  String get syncFolderLabel => 'Carpeta';
  @override
  String get syncFolderChoose => 'Tria una carpeta…';
  @override
  String get syncFolderHint =>
      "Una carpeta d'aquest dispositiu que una altra eina manté sincronitzada "
      '— Syncthing, Dropbox, OneDrive, Google Drive. La biblioteca es '
      'sincronitza amb ella com amb un servidor.';
  @override
  String get syncFolderRequired => 'Tria primer una carpeta';
  @override
  String get syncHttpWarning =>
      'Connexió sense xifrar: és correcte en una VPN o a la teva '
      'xarxa local.';
  @override
  String get syncUserLabel => 'Usuari';
  @override
  String get syncUserHint =>
      'Deixa-ho buit si el servidor no demana credencials.';
  @override
  String get syncPasswordLabel => 'Contrasenya';
  @override
  String get syncPasswordHint =>
      'Es guarda al clauer d’aquest dispositiu, mai als fitxers '
      'de la biblioteca.';
  @override
  String get syncPasswordKeepHint =>
      'Deixa-ho buit per mantenir la contrasenya guardada.';
  @override
  String get syncShowPassword => 'Mostra la contrasenya';
  @override
  String get syncHidePassword => 'Amaga la contrasenya';
  @override
  String get syncTestAction => 'Prova la connexió';
  @override
  String get syncTesting => 'Provant…';
  @override
  String get syncRetargetWarning =>
      'Amb una altra adreça o un altre usuari, la propera '
      'sincronització torna a començar com la primera.';
  @override
  String get syncTestOk => 'La connexió funciona';
  @override
  String get syncModeFull => 'Mode complet';
  @override
  String get syncModeCompatible => 'Mode compatible';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lectura, escriptura i esborrament';
  @override
  String get syncCapEtags => 'Empremtes dels fitxers (ETags)';
  @override
  String get syncCapNoEtags => 'Sense empremtes dels fitxers (ETags)';
  @override
  String get syncCapNoEtagsDetail =>
      'Compara la mida i la data; si hi ha dubtes, torna a baixar';
  @override
  String get syncCapGuarded => 'Escriptures protegides';
  @override
  String get syncCapUnguarded => 'Escriptures no protegides';
  @override
  String get syncCapUnguardedDetail =>
      'Comprova el fitxer al servidor just abans d’escriure';
  @override
  String get syncCapMove => 'Canvia el nom sense tornar a pujar';
  @override
  String get syncCapNoMove => 'Sense canvis de nom al servidor';
  @override
  String get syncCapNoMoveDetail =>
      'Un canvi de nom esdevé un esborrament i una pujada nova';
  @override
  String get syncCompatibleNote =>
      'En mode compatible la sincronització funciona igual, amb '
      'unes quantes peticions més.';
  @override
  String get syncTestInvalidUrl => 'No és una adreça vàlida';
  @override
  String get syncTestInvalidUrlHint =>
      'Escriu una adreça http:// o https://, sense usuari ni '
      'contrasenya a dins.';
  @override
  String get syncTestOffline => 'Servidor inaccessible';
  @override
  String get syncTestOfflineHint =>
      'La VPN està activa? Una adreça 10.x o 192.168.x només '
      'funciona des de la mateixa xarxa.';
  @override
  String get syncTestAuth => 'Usuari o contrasenya rebutjats';
  @override
  String get syncTestAuthHint => 'Revisa’ls i torna a provar.';
  @override
  String get syncTestNotFound => 'La carpeta no existeix';
  @override
  String get syncTestNotFoundHint =>
      'Crea-la al servidor o corregeix l’adreça.';
  @override
  String get syncTestUnsupported => 'No és una carpeta WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'El servidor respon, però no com a WebDAV.';
  @override
  String get syncTestFailed => 'La prova no ha funcionat';
  @override
  String get syncSaveFailed =>
      'La configuració no s’ha desat: aquí no s’ha pogut guardar la '
      'contrasenya.';
  @override
  String get syncTestCertificate => 'El certificat no és de confiança';
  @override
  String get syncTestCertificateHint =>
      'No es pot verificar el certificat. Confia-hi només si la seva empremta '
      'coincideix amb la que mostra el servidor.';
  @override
  String get syncCertTrustTitle => 'Confiar en aquest certificat?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'No es pot verificar el certificat de $host.\n\nEmpremta '
      'SHA-256:\n$fingerprint\n\nConfia-hi només si és el certificat que '
      'esperes. Niman accepta només aquest certificat per a aquesta '
      'destinació i cap altre.';
  @override
  String get syncCertTrustAction => 'Confia en aquest certificat';
  @override
  String get syncCertTrustedTitle => 'Certificat de confiança';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Oblidar aquest certificat?';
  @override
  String get syncCertForgetBody =>
      'Aquesta destinació es torna a provar contra l’emmagatzematge de '
      'certificats del dispositiu i caldrà tornar a confirmar un certificat '
      'autofirmat. Res més no canvia.';
  @override
  String get syncCertForgetAction => 'Oblida';
  @override
  String get syncNowAction => 'Sincronitza ara';
  @override
  String get syncSectionServer => 'Servidor';
  @override
  String get syncServerRow => 'Adreça, usuari i contrasenya';
  @override
  String get syncRetestTitle => 'Torna a provar el servidor';
  @override
  String syncProbedAgo(String when) => 'Última prova: $when';
  @override
  String get syncDisconnectTitle => 'Desconnecta aquesta biblioteca';
  @override
  String get syncDisconnectSubtitle =>
      'Els fitxers es queden aquí i al servidor';
  @override
  String get syncDisconnectConfirmTitle => 'Desconnectar la sincronització?';
  @override
  String get syncDisconnectConfirmBody =>
      'Aquesta biblioteca deixa de sincronitzar-se en aquest '
      'dispositiu. No s’esborra cap fitxer, ni aquí ni al '
      'servidor. Si la tornes a connectar, la primera '
      'sincronització torna a començar.';
  @override
  String get syncDisconnectConfirm => 'Desconnecta';
  @override
  String get syncFirstTitle => 'Primera sincronització';
  @override
  String get syncFirstIntro =>
      'He comparat la biblioteca amb la carpeta del servidor:';
  @override
  String get syncFirstUpload => 'Per pujar';
  @override
  String get syncFirstDownload => 'Per baixar';
  @override
  String get syncFirstBoth => 'A tots dos costats';
  @override
  String get syncFirstBothHint =>
      'Iguals: sense transferència. Diferents: per resoldre';
  @override
  String get syncFirstNoDelete =>
      'La primera sincronització no esborra res, ni aquí ni al '
      'servidor.';
  @override
  String get syncStartAction => 'Comença';
  @override
  String syncMassTrashTitle(int count) => 'Moure $count fitxers a la paperera?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Al servidor falten $count dels $total fitxers '
      'sincronitzats. Normalment vol dir una adreça errònia, un '
      'disc del NAS sense muntar o una carpeta buidada per error.';
  @override
  String get syncMassTrashHint =>
      'Si de debò els has esborrat en un altre dispositiu, '
      'confirma-ho: aquí van a la paperera.';
  @override
  String get syncMassTrashConfirm => 'Mou a la paperera';
  @override
  String syncMassDeleteTitle(int count) =>
      'Esborrar $count fitxers del servidor?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Aquí falten $count dels $total fitxers sincronitzats. Si '
      'no els has esborrat tu, cancel·la i revisa la carpeta de '
      'la biblioteca.';
  @override
  String get syncMassDeleteConfirm => 'Esborra del servidor';
  @override
  String get syncStageConnecting => 'Connectant amb el servidor…';
  @override
  String get syncStageComparing => 'Comparant amb el servidor…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sincronitzant · $done de $total';
  @override
  String get syncStatusWarnings => 'Sincronitzada amb avisos';
  @override
  String syncConflictsHeader(int count) =>
      'Modificats aquí i al servidor · $count';
  @override
  String get syncConflictHint => 'No s’ha tocat cap de les dues versions';
  @override
  String get syncResolveAction => 'Resol';
  @override
  String syncFailuresHeader(int count) => 'Sense sincronitzar · $count';
  @override
  String get syncFailuresHint =>
      'Es tornaran a provar a la propera sincronització';
  @override
  String get syncAbortAuth => 'El servidor ha rebutjat la contrasenya';
  @override
  String get syncAbortMissingPassword => 'No hi ha cap contrasenya guardada';
  @override
  String get syncAbortOffline => 'Servidor inaccessible';
  @override
  String get syncAbortRemoteMissing => 'La carpeta del servidor ja no hi és';
  @override
  String get syncAbortUnsupported => 'El servidor ja no funciona com a WebDAV';
  @override
  String get syncAbortFailed => 'La sincronització no ha funcionat';
  @override
  String get syncAbortNotConfirmed => 'Sincronització cancel·lada';
  @override
  String get syncAbortNothingTouched =>
      'No s’ha tocat cap fitxer. Els teus canvis es queden aquí '
      'fins a la propera sincronització correcta.';
  @override
  String syncLastSuccess(String when) =>
      'Última sincronització correcta: $when';
  @override
  String get syncNoSuccessYet => 'Encara no hi ha cap sincronització correcta';
  @override
  String get syncUpdatePasswordAction => 'Actualitza la contrasenya';
  @override
  String get syncRetryAction => 'Torna-ho a provar';
  @override
  String get syncOpenSettingsAction => 'Configuració';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sincronitzada · 1 fitxer esborrat en un altre lloc és a '
            'la paperera'
      : 'Sincronitzada · $count fitxers esborrats en un altre lloc '
            'són a la paperera';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sincronitzada · 1 conflicte per resoldre'
      : 'Sincronitzada · $count conflictes per resoldre';
  @override
  String get syncShowAction => 'Mostra';
  @override
  String get syncConflictTitle => 'Resol el conflicte';
  @override
  String get syncConflictBinary =>
      'No és un fitxer de text: tria quina còpia vols conservar.';
  @override
  String get syncConflictKeepNote =>
      'La còpia que no conservis es queda a l’historial de la '
      'nota.';
  @override
  String get syncKeepLocal => 'Conserva la d’aquest dispositiu';
  @override
  String get syncKeepRemote => 'Conserva la del servidor';
  @override
  String get syncConflictLoadFailed =>
      'No s’han pogut llegir les dues versions';
  @override
  String get syncResolveFailed => 'No s’ha pogut resoldre el conflicte';
  @override
  String get syncResolved => 'Conflicte resolt';
  @override
  String get syncConflictMoved =>
      'Una de les versions ha canviat mentrestant: el conflicte s’ha tornat a '
      'llegir, torna a triar.';
  @override
  String get syncSectionWhen => 'Quan sincronitzar';
  @override
  String get syncAutoTitle => 'Automàticament';
  @override
  String get syncAutoSubtitle => 'Després dels canvis, en obrir i a intervals';
  @override
  String get syncIntervalTitle => 'Comprova el servidor cada';
  @override
  String get syncIntervalSubtitle => 'Només amb l’app oberta';
  @override
  String get syncIntervalDialogBody =>
      'Per veure els canvis fets en altres dispositius mentre l’app és '
      'oberta. Amb “Mai”, només després dels canvis i en obrir.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minut' : '$count minuts';
  @override
  String get syncIntervalNever => 'Mai';
  @override
  String get syncWifiOnlyTitle => 'Només amb Wi-Fi';
  @override
  String get syncWifiOnlySubtitle => 'Amb dades mòbils, sincronitza només a mà';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 canvi en espera' : '$count canvis en espera';
  @override
  String syncRetryIn(String wait) => 'nou intent d’aquí a $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Esperant el Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Esperant la connexió';
  @override
  String get syncMobileDataHint =>
      '“Sincronitza ara” fa servir igualment les dades mòbils.';
  @override
  String get syncQueueKeptHint =>
      'Els canvis es queden aquí, encara que tanquis l’app, i surten sols '
      'quan el servidor respon.';
  @override
  String get syncAutoPaused => 'Sincronització automàtica en pausa';
  @override
  String get syncPausedAuthHint =>
      'Es reprèn quan actualitzes la contrasenya o sincronitzes a mà.';
  @override
  String get syncPausedServerHint =>
      'Es reprèn quan corregeixes l’adreça o sincronitzes a mà.';
  @override
  String get syncPausedConfirmHint =>
      '“Sincronitza ara” mostra què s’eliminaria i demana confirmació.';
  @override
  String get syncNeedsConfirmation => 'Esperant la teva confirmació';
  @override
  String get syncMergeIntro =>
      'Les modificacions que no se superposen ja estan unides; tria què '
      'conservar on sí que se superposen.';
  @override
  String get syncMergeClean =>
      'Les dues versions s’uneixen soles: no hi ha res que se superposi.';
  @override
  String get syncMergeNoBase =>
      'No hi ha cap versió comuna per fusionar: tries tu a cada punt on les '
      'dues còpies difereixen.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Superposició $index de $total';
  @override
  String get syncMergeFromLocal => 'D’aquest dispositiu';
  @override
  String get syncMergeFromRemote => 'Del servidor';
  @override
  String get syncMergeRemovedLines => 'Línies eliminades';
  @override
  String get syncMergeAbsentLines => 'No és en aquesta còpia';
  @override
  String get syncMergeKeepLocal => 'Les meves';
  @override
  String get syncMergeKeepRemote => 'Del servidor';
  @override
  String get syncMergeKeepBoth => 'Totes dues';
  @override
  String get syncMergeSave => 'Desa la unió';
  @override
  String get syncMergeKeepWhole => 'O conserva una còpia sencera';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Omet';
  @override
  String get welcomeNext => 'Següent';
  @override
  String get welcomeBack => 'Enrere';
  @override
  String get welcomeStart => 'Comença a escriure';
  @override
  String get welcomeClose => 'Tanca';
  @override
  String get welcomeNotesTitle => 'Les teves notes són fitxers';
  @override
  String get welcomeNotesBody =>
      'Una nota és un fitxer .md, a les carpetes que triïs. Sense compte '
      'i sense un format nostre: continuen sent teves també sense el '
      'Niman, i se sincronitzen amb el teu servidor.';
  @override
  String get welcomeModesTitle => 'Escriu com prefereixis';
  @override
  String get welcomeModesBody =>
      'Mira la nota ja formatada mentre l’escrius, o escriu-ne el '
      'Markdown. Amb [[ enllaces una altra nota; les fórmules i els '
      'diagrames es dibuixen sols.';
  @override
  String get welcomeKindsTitle => 'Una nota pot ser més coses';
  @override
  String get welcomeKindsBody =>
      'Una llista de la compra, un tauler, una baralla de targetes, una '
      'presentació. Canvia la manera de veure-la: el fitxer continua '
      'sent una nota.';
  @override
  String get welcomeWorkTitle => 'Tira endavant una cosa gran';
  @override
  String get welcomeWorkBody =>
      'Un projecte aplega una novel·la, un curs, una tesi o un '
      'programari. En una pissarra disposes notes i imatges i les '
      'uneixes amb fletxes.';
  @override
  String get welcomeReadTitle => 'Llegeix i estudia';
  @override
  String get welcomeReadBody =>
      'Els PDF, els llibres i els còmics s’obren on els vas deixar. El '
      'que ressaltes va a una nota, i pot convertir-se en targetes per '
      'repassar.';
  @override
  String get welcomeDaysTitle => 'Segueix el fil dels teus dies';
  @override
  String get welcomeDaysBody =>
      'Tasques amb venciments i recordatoris, una nota al dia al diari, '
      'els esdeveniments al calendari. L’Inici aplega el que necessites '
      'avui.';
  @override
  String get welcomeQuestionTitle => 'Has escrit Markdown abans?';
  @override
  String get welcomeQuestionNote =>
      'Això només decideix com arrenca l’aplicació. Pots activar o '
      'desactivar qualsevol editor a Configuració → Editor quan '
      'vulguis.';
  @override
  String get welcomeAnswerNone => 'Mai';
  @override
  String get welcomeAnswerNoneHint =>
      'L’editor en directe, i la font Markdown no s’ofereix fins '
      'que l’activis.';
  @override
  String get welcomeAnswerSome => 'Una mica';
  @override
  String get welcomeAnswerSomeHint =>
      'L’editor en directe obre les notes; la font Markdown és a un '
      'commutador.';
  @override
  String get welcomeAnswerFluent => 'Sempre';
  @override
  String get welcomeAnswerFluentHint =>
      'La font Markdown, tal com arriba l’aplicació.';
  @override
  String get welcomeTourOffer => 'Ensenya’m l’aplicació';
  @override
  String get welcomeTourOfferNote =>
      'El recorregut comença quan la teva primera biblioteca és '
      'oberta, i assenyala els controls reals.';
  @override
  String get welcomeDeckCommand => 'Què sap fer el Niman';
  @override
  String get welcomeTourCommand => 'Fes el recorregut';
  @override
  String get tourDone => 'Fet';
  @override
  String get tourOfferTitle => 'Et faig un recorregut?';
  @override
  String get tourOfferBody =>
      'Uns quants passos per l’aplicació, assenyalant els controls '
      'reals. Pots aturar-te a qualsevol pas i reprendre’l més tard '
      'des de la paleta d’ordres.';
  @override
  String get tourOfferYes => 'Mostra’m';
  @override
  String get tourOfferNo => 'Ara no';
  @override
  String get tourTreeTitle => 'La teva biblioteca';
  @override
  String get tourTreeBody =>
      'Aquesta és la carpeta que vas triar, carpeta per carpeta. '
      'Tot el que facis a un fitxer fora del Niman apareix aquí tan '
      'bon punt arriba.';
  @override
  String get tourCreateTitle => 'Crea una nota';
  @override
  String get tourCreateBody =>
      'Notes, llistes, notes de veu, plantilles, carpetes i la nota '
      'ràpida comencen totes aquí.';
  @override
  String get tourNoteTitle => 'Una nota alhora';
  @override
  String get tourNoteBody =>
      'La nota a la pantalla; les que has obert es queden en '
      'pestanyes a sobre, i un segon panell es pot obrir al costat '
      'en una finestra ampla.';
  @override
  String get tourModesTitle => 'Tres maneres d’escriure';
  @override
  String get tourModesBody =>
      'Escriu la font Markdown, escriu-la tal com es llegeix, o '
      'llegeix-la — aquest commutador és per nota, i la '
      'configuració de la biblioteca decideix què s’obre.';
  @override
  String get tourToolbarTitle => 'La barra d’eines';
  @override
  String get tourToolbarBody =>
      'Format a la línia on ets, i les mateixes accions amb el clic '
      'dret. Cada construcció que el Niman llegeix és a la xitxa.';
  @override
  String get tourCheatsheetTitle => 'Cada construcció, escrita al costat';
  @override
  String get tourCheatsheetBody =>
      'Aquesta és la xitxa. Cada exemple es pot copiar, i Insereix '
      'el posa a la nota que tens oberta.';
  @override
  String get tourCheatsheetOpen => 'Obre-la';
  @override
  String get tourDockTitle => 'Esquema, etiquetes, historial';
  @override
  String get tourDockBody =>
      'L’esquema de la nota, les seves etiquetes i les seves '
      'versions passades, al costat. Al mòbil el menú de la nota '
      'obre els mateixos tres.';
  @override
  String get tourLibraryTitle => 'El menú de la biblioteca';
  @override
  String get tourLibraryBody =>
      'La teva biblioteca té el nom al cap de la barra. El seu menú obre '
      'una altra biblioteca, mostra la sincronització, importa una '
      'carpeta i tanca aquesta.';
  @override
  String get tourPlacesBody =>
      'Inici, Notes, Per fer, Diari, Llibres, Estudi, Projectes i '
      'Estadístiques, cadascun amb el seu nom. Un clic dret en un d’ells '
      'obre el seu menú: obrir-lo al costat de les teves notes, o '
      'amagar-lo de la barra.';
  @override
  String get tourBarBody =>
      'Els quatre llocs que més fas servir; Configuració → Navegació els '
      'tria. Els altres són a Més.';
  @override
  String get tourColumnTitle => 'Una columna per a cada lloc';
  @override
  String get tourColumnBody =>
      'Al costat de les notes, cada lloc té la seva pròpia columna: '
      'l’arbre de Notes, les vistes de Per fer, el mes del Diari, els '
      'prestatges de Llibres, les baralles d’Estudi. Prémer el lloc on '
      'ets la mostra o l’amaga.';
  @override
  String get tourSearchBody =>
      'Notes, tasques, ordres i configuració en una sola cerca: escriu '
      'per saltar a una, o per executar-la.';
  @override
  String get tourCreatePhoneBody =>
      'El + obre el full Nou: una nota, una tasca, un esdeveniment, '
      'l’entrada d’avui del diari i la resta. Mantingut premut, fa el que '
      'és propi del lloc.';
  @override
  String get tourMoreBody =>
      'Els llocs que la barra deixa fora, després la biblioteca — '
      'canviar, sincronització, importar, paperera — i la Configuració.';
  @override
  String get tourNotePhoneBody =>
      'La nota a la pantalla. Les notes que has obert continuen obertes: '
      'el nombre de la seva barra n’obre la llista.';
  @override
  String welcomePageOf(int page, int of) => '$page de $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Marca les caselles imbricades';
  @override
  String get cascadeChecklistSubtitle =>
      'Marcar una casella marca les que hi ha imbricades a sota. '
      'Desmarcar-la les deixa tal com estan.';
  @override
  String get linkPreviewTitle => 'Previsualitza els enllaços';
  @override
  String get linkPreviewSubtitle =>
      'Passa el ratolí per sobre d’un enllaç a la lectura, o mantén Ctrl (⌘ '
      'al Mac) sobre un a l’editor, per veure la nota a la qual apunta en '
      'una targeta petita. En una pantalla tàctil, mantén premut un enllaç '
      'a la lectura.';
  @override
  String get linkPreviewOpen => 'Obre';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => "Reconstrueix l'índex";

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Volíeu dir $fix?';
  @override
  String get templateHintNoFix =>
      'No s’ofereix cap correcció — el text queda tal com està escrit.';
  @override
  String get templateHintFixAction => 'Corregeix';
  @override
  String get templateHintDismissAction => 'Descarta';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problema en aquesta plantilla'
      : '$count problemes en aquesta plantilla';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Títols a $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blocs a $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Títols a tota la biblioteca';
  @override
  String get wikilinkBlocksEverywhere => 'Blocs a tota la biblioteca';
  @override
  String wikilinkPlacesIn(String named) => 'Ubicacions a $named';
  @override
  String get wikilinkThisNote => 'aquesta nota';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Cap títol coincideix amb “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Cap bloc coincideix amb “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Cap nota coincideix amb “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Cap fitxer coincideix amb «$query».';
  @override
  String get wikilinkNoHeading => 'aquesta nota no té cap títol amb aquest nom';
  @override
  String get wikilinkNoBlock => 'aquesta nota no té cap bloc amb aquest id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'cap nota de la biblioteca té un títol així';
  @override
  String get wikilinkNoBlockAnywhere =>
      'cap nota de la biblioteca té un bloc amb aquest id';
  @override
  String get wikilinkNoNote =>
      'res de la biblioteca no té aquest nom ni aquest àlies';
  @override
  String wikilinkAlias(String alias) => 'àlies $alias';
  @override
  String get wikilinkBookNote =>
      'Una pàgina es tria, no es nomena d’una llista: escriu-ne el número.';
  @override
  String get wikilinkFooterMove => 'mou';
  @override
  String get wikilinkFooterOr => 'o';
  @override
  String get wikilinkFooterInsert => 'insereix';
  @override
  String get wikilinkFooterClose => 'tanca';
  @override
  String get suggesterPageHint => 'escriu un número';
  @override
  String get suggesterChapterHint => 'nomena un fitxer del llibre';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'claus d’obertura sense tancar: res no tanca aquest espai reservat';
  @override
  String get templateProblemEmptyPlaceholder =>
      'espai reservat buit: no hi ha cap nom entre les claus';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'espai reservat desconegut “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” no té etiqueta: no pregunta res, i l’espai reservat queda tal '
      'com és';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” no té nom: no compta res, i l’espai reservat queda tal com és';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” no accepta filtres: el cursor no es col·loca, i l’espai '
      'reservat '
      'queda tal com és';
  @override
  String get templateProblemUnclosedQuote =>
      'cometa sense tancar al format de data: tot el que segueix es llegeix '
      'com '
      'a text normal';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'token de data desconegut “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'filtre buit: no hi ha cap nom després del “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” desplaça una data: només $formats accepten un desplaçament, i '
      'només abans de qualsevol altre filtre';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” no és un desplaçament de data: un desplaçament és un número i '
      'una unitat, com “+7d” o “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” s’ajusta a $units, no a “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” necessita un número per a l’amplada, i “$argument” no ho és';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtre desconegut “$name”';
  @override
  String get diagramTitle => 'Diagrama';

  @override
  String get fullScreen => 'Pantalla completa';
  @override
  String get commandInsertDiagram => 'Insereix diagrama…';

  @override
  String get toolbarDiagram => 'Diagrama';

  @override
  String diagramAllKinds(int count) => 'Els $count tipus';

  @override
  String get diagramCommonKinds => 'Tipus habituals';

  @override
  String diagramOpensBuilder(String kind) => '$kind, obre el constructor';

  @override
  String diagramInsertsStarter(String kind) => '$kind, insereix una plantilla';

  @override
  String get diagramKindFlowchart => 'Diagrama de flux';

  @override
  String get diagramHintFlowchart => 'Passos i decisions';

  @override
  String get diagramKindSequence => 'Seqüència';

  @override
  String get diagramHintSequence => 'Missatges per ordre';

  @override
  String get diagramKindPie => 'Circular';

  @override
  String get diagramHintPie => 'Parts d’un tot';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Tasques amb dates';

  @override
  String get diagramKindMindMap => 'Mapa mental';

  @override
  String get diagramHintMindMap => 'Idees entorn d’una arrel';

  @override
  String get diagramKindTimeline => 'Cronologia';

  @override
  String get diagramHintTimeline => 'Fets per ordre';

  @override
  String get diagramKindClass => 'Classes';

  @override
  String get diagramHintClass => 'Tipus i relacions';

  @override
  String get diagramKindState => 'Estats';

  @override
  String get diagramHintState => 'Estats i transicions';

  @override
  String get diagramKindEr => 'Entitat-relació';

  @override
  String get diagramHintEr => 'Entitats i relacions';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Persones i sistemes';

  @override
  String get diagramKindRequirement => 'Requisits';

  @override
  String get diagramHintRequirement => 'Necessitats i compliment';

  @override
  String get diagramKindJourney => 'Recorregut de l’usuari';

  @override
  String get diagramHintJourney => 'Com ha anat una tasca';

  @override
  String get diagramKindGitGraph => 'Graf de Git';

  @override
  String get diagramHintGitGraph => 'Branques i commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Fitxes en columnes';

  @override
  String get diagramKindQuadrant => 'Quadrant';

  @override
  String get diagramHintQuadrant => 'Punts en dos eixos';

  @override
  String get diagramKindXyChart => 'Gràfic XY';

  @override
  String get diagramHintXyChart => 'Barres i línies';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Fluxos entre nodes';

  @override
  String get diagramKindBlock => 'Blocs';

  @override
  String get diagramHintBlock => 'Blocs en una quadrícula';

  @override
  String get diagramKindPacket => 'Paquet';

  @override
  String get diagramHintPacket => 'Camps segons els bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Corbes sobre eixos';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Un arbre com a àrees';

  @override
  String get diagramKindArchitecture => 'Arquitectura';

  @override
  String get diagramHintArchitecture => 'Serveis i enllaços';

  @override
  String get commandExpandSelection => 'Amplia la selecció';

  @override
  String get commandShrinkSelection => 'Redueix la selecció';

  @override
  String get commandGoToHeading => 'Ves al títol';

  @override
  String get commandGoToLine => 'Ves a la línia';

  @override
  String get commandNextHeading => 'Títol següent';

  @override
  String get commandPreviousHeading => 'Títol anterior';

  @override
  String get commandToggleFold => 'Alterna el plegament';

  @override
  String get commandFoldAll => 'Plega-ho tot';

  @override
  String get commandUnfoldAll => 'Desplega-ho tot';

  @override
  String goToLineHint(int line, int lines) =>
      'Línia $line de $lines. Escriviu un número de línia o línia:columna.';

  @override
  String get commandInsertTemplate => 'Insereix una plantilla';
  @override
  String get commandInsertColumns => 'Insereix columnes';

  @override
  String get commandInsertEisenhower => 'Insereix la matriu d’Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matriu d’Eisenhower';

  @override
  String get commandInsertMindMap => 'Insereix mapa mental';

  @override
  String get commandConvertListToMindMap =>
      'Converteix la llista en mapa mental';
  @override
  String get commandMoveLineUp => 'Mou la línia amunt';
  @override
  String get commandMoveLineDown => 'Mou la línia avall';
  @override
  String get commandDuplicateLineUp => 'Duplica la línia amunt';
  @override
  String get commandDuplicateLineDown => 'Duplica la línia avall';
  @override
  String get commandDeleteLine => 'Elimina la línia';
  @override
  String get commandInsertLineBelow => 'Insereix una línia a sota';
  @override
  String get commandInsertLineAbove => 'Insereix una línia a sobre';
  @override
  String get commandSelectLine => 'Selecciona la línia';

  @override
  String get commandFormatTable => 'Formata la taula';
  @override
  String get commandGoToMatchingBracket => 'Vés al claudàtor corresponent';
  @override
  String get commandToggleComment => 'Alterna el comentari';
  @override
  String get commandJoinLines => 'Uneix les línies';
  @override
  String get commandUpperCase => 'Transforma en majúscules';
  @override
  String get commandLowerCase => 'Transforma en minúscules';
  @override
  String get commandTitleCase => 'Transforma en format de títol';
  @override
  String get commandSortLinesAscending =>
      'Ordena les línies de manera ascendent';
  @override
  String get commandSortLinesDescending =>
      'Ordena les línies de manera descendent';
  @override
  String get toolMindMapSubtitle =>
      'Reemplaça la llista del cursor per un mapa mental';

  @override
  String get toolMindMapNeedsList => 'El cursor no és en una llista';

  @override
  String get toolEisenhowerSubtitle =>
      'Una graella de tasques urgents i importants';

  @override
  String get eisenhowerUrgent => 'Urgent';

  @override
  String get eisenhowerNotUrgent => 'No urgent';

  @override
  String get eisenhowerImportant => 'Important';

  @override
  String get eisenhowerNotImportant => 'No important';

  @override
  String get toolNeedsEditor => 'La nota no està oberta a l’editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Reconeixement de text';

  @override
  String get ocrIntro =>
      'Llegeix el text dels PDF escanejats i de les imatges en una '
      'nota al costat. Tot funciona en aquest dispositiu: el motor '
      'i cada idioma es baixen una sola vegada, el primer cop que '
      'calen.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Biblioteca del sistema';

  @override
  String get ocrEngineBundled => "Inclòs a l'aplicació";

  @override
  String get ocrEngineUnavailable =>
      'No hi ha cap motor per a aquest dispositiu';

  @override
  String get ocrEngineDeleteTitle => 'Vols suprimir el motor?';

  @override
  String get ocrQualityTitle => 'Qualitat';

  @override
  String get ocrQualityFast => 'Ràpida';

  @override
  String get ocrQualityBest => 'Millor';

  @override
  String get ocrQualityHint =>
      'Ràpida: 1–4 MB per idioma, àgil en qualsevol dispositiu. '
      'Millor: 10–15 MB per idioma, més precisa amb escanejats '
      'difícils, de dues a tres vegades més lenta. Cada qualitat té '
      'els seus idiomes.';

  @override
  String get ocrLanguageTitle => 'Idioma per defecte';

  @override
  String get ocrAlsoTitle => 'Segon idioma';

  @override
  String get ocrAlsoSubtitle => 'Per a pàgines que barregen dos idiomes';

  @override
  String get ocrAlsoNone => 'Cap';

  @override
  String ocrOnDevice(String size) => 'En aquest dispositiu · $size';

  @override
  String get ocrOtherLanguages => 'Altres idiomes';

  @override
  String ocrSearchLanguages(int count) => 'Cerca entre $count idiomes';

  @override
  String get ocrLanguageDefault => 'Per defecte';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Vols suprimir $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Això allibera $size. Es tornarà a baixar quan el '
      'reconeixement de text el necessiti.';

  @override
  String get ocrRecognizeAction => 'Reconeix el text';

  @override
  String get ocrPagesTitle => 'Pàgines';

  @override
  String ocrPagesAll(int count) => 'Totes les $count';

  @override
  String ocrPagesThis(int page) => 'Aquesta pàgina ($page)';

  @override
  String get ocrPagesFrom => 'De';

  @override
  String get ocrPagesTo => 'a';

  @override
  String get ocrSavedAs => 'Es desarà com a';

  @override
  String get ocrSavedAsHint =>
      'Una nota al costat del fitxer, una secció per pàgina. La '
      'cerca la troba com qualsevol nota.';

  @override
  String get ocrPdfHasText =>
      'Aquest PDF ja conté text: potser no cal reconèixer-lo.';

  @override
  String ocrNeedsDownload(String size) => 'Primer, una baixada de $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Només un cop: després funciona sense connexió.';

  @override
  String get ocrDownloadAndRecognize => 'Baixa i reconeix';

  @override
  String ocrRecognizing(int page, int total) =>
      'Reconeixent p. $page de $total';

  @override
  String get ocrPreparing => 'Baixant el que necessita el reconeixement…';

  @override
  String ocrRecognized(int words) => 'Text reconegut · $words paraules';

  @override
  String get ocrOpenText => 'Obre el text';

  @override
  String get ocrFailed => 'El reconeixement de text ha fallat';

  @override
  String get commandNeedOcrFile => 'Cal un PDF o una imatge a la pantalla';

  @override
  String get ocrTextTitle => 'Text';

  @override
  String get ocrScanTitle => 'Escaneig';

  @override
  String get ocrOpenAsNote => 'Obre com a nota';

  @override
  String get ocrShowText => 'Mostra el text';

  @override
  String get ocrHideText => 'Amaga el text';

  @override
  String get ocrCopyText => 'Copia';
  @override
  String get ocrAreaTitle => 'Text reconegut';
  @override
  String get ocrAreaAction => "Text d'una àrea";
  @override
  String get ocrAreaNothing => "No s'ha trobat cap text.";

  @override
  String ocrLostPlaces(int page, int lines) =>
      "p. $page: $lines línies han perdut el lloc a l'escaneig. "
      "Allà les anotacions s'apliquen a tota la pàgina.";

  @override
  String ocrRecognizeAgain(int page) => 'Reconeix de nou la p. $page';

  @override
  String get captureWebPage => 'Captura una pàgina web';

  @override
  String get capturePageField => 'Pàgina';

  @override
  String get captureFromClipboard => 'Agafada del porta-retalls.';

  @override
  String get captureInvalidUrl =>
      'Una adreça web comença per http:// o https://.';

  @override
  String get captureRead => 'Llegeix';

  @override
  String get captureDownloading => "S'està baixant…";

  @override
  String captureDownloaded(String size) => 'Baixada · $size';

  @override
  String captureFewWords(int words) => "Només s'han trobat $words paraules";

  @override
  String get captureRunningBrowser =>
      "S'està executant la pàgina en un navegador…";

  @override
  String get captureBrowserPrivacy =>
      "El navegador s'executa amagat, amb un perfil propi que s'esborra "
      'després: el vostre navegador i els seus inicis de sessió no es '
      'toquen.';

  @override
  String get captureReadInBrowser =>
      "Llegida després d'executar la pàgina en un navegador";

  @override
  String get captureNoArticle =>
      "No s'ha trobat cap article: la nota conserva el títol, la descripció "
      "i l'enllaç.";

  @override
  String get captureTitleField => 'Títol';

  @override
  String get captureFolderField => 'Carpeta';

  @override
  String get captureAddTag => 'Afegeix una etiqueta';

  @override
  String get capturePreview => 'Previsualització';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words paraules · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Baixa les $count imatges a $folder/';

  @override
  String get captureRemoved => 'Eliminat';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts i $styles estils';

  @override
  String get captureRemovedMenu => 'El menú de navegació';

  @override
  String get captureRemovedBanner => 'Un bàner de galetes';

  @override
  String captureRemovedAround(int words) =>
      'La resta de la pàgina · $words paraules';

  @override
  String get captureSaveNote => 'Desa la nota';

  @override
  String get captureSaving => "S'està desant…";

  @override
  String captureUnreadableNotice(String url) =>
      'Niman no ha pogut llegir aquesta pàgina: només mostra el text després '
      "d'iniciar sessió o d'un script que no ha pogut executar. [Obriu "
      "l'enllaç](<$url>) per llegir-la.";

  @override
  String get captureFailScheme =>
      'Només es poden capturar pàgines http i https.';

  @override
  String get captureFailRedirects => 'La pàgina redirigeix massa vegades.';

  @override
  String get captureFailTimeout => 'La pàgina no ha respost a temps.';

  @override
  String get captureFailTooLarge => 'La pàgina ocupa més de 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Això no és una pàgina web: és un fitxer, un PDF o una imatge.';

  @override
  String captureFailStatus(String code) =>
      'El lloc ha respost amb un error ($code).';

  @override
  String get captureFailNetwork =>
      "No s'ha pogut accedir a la pàgina: comproveu la connexió.";

  @override
  String get captureDropHint => 'Deixeu anar per capturar aquesta pàgina';

  @override
  String get captureDropDetail => "S'obre el diàleg de captura amb ella.";

  @override
  String get captureSaveToNiman => 'Desa a Niman';

  @override
  String get captureBackgroundHint =>
      'Tornareu al navegador; una notificació us dirà quan la nota estigui '
      'llesta.';

  @override
  String get captureAppendToNote => 'Afegeix a una nota';

  @override
  String get captureAppend => 'Afegeix';

  @override
  String captureReadingHost(String host) => "S'està llegint $host…";

  @override
  String captureSavedTitle(String title) => 'Desat: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words paraules · $images imatges';

  @override
  String get captureSavedUnreadable => "Desat sense l'article";

  @override
  String captureUnreadableBody(String host) =>
      "No s'ha pogut llegir $host: es conserven el títol, la descripció i "
      "l'enllaç";

  @override
  String captureQuoteAdded(String note) => 'Cita afegida a $note';

  @override
  String captureQuoteFrom(String title) => 'de «$title»';

  @override
  String captureFailedTitle(String host) => "No s'ha pogut capturar $host";

  @override
  String get captureShowFolder => 'Mostra la carpeta';

  @override
  String get captureOpen => 'Obre';

  @override
  String get captureQuote => 'Cita';

  @override
  String captureNewNoteIn(String folder) => 'Nota nova a $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Baixa les imatges a $folder/';

  @override
  String get highlightAction => 'Ressalta';

  @override
  String get highlightMark => 'Ressaltat';
  @override
  String get gatherHighlightsAction => 'Reuneix els subratllats';
  @override
  String get gatherHighlightsEmpty =>
      'Encara no hi ha res subratllat ni anotat.';
  @override
  String get gatherHighlightsKeep => "Desa a la nota d'anotacions";
  @override
  String get gatherHighlightsKept => "Desat a la nota d'anotacions.";
  @override
  String get gatherHighlightsHeading => 'Subratllats';

  @override
  String get highlightRemove => 'Treu el ressaltat';

  @override
  String get highlightFailed => "No s'ha pogut desar el ressaltat";

  @override
  String get highlightYellow => 'Groc';

  @override
  String get highlightGreen => 'Verd';

  @override
  String get highlightBlue => 'Blau';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Escolta';

  @override
  String get highlightInYellow => 'Ressalta en groc';

  @override
  String get highlightInGreen => 'Ressalta en verd';

  @override
  String get highlightInBlue => 'Ressalta en blau';

  @override
  String get highlightInPink => 'Ressalta en rosa';

  @override
  String get otherApps => 'Altres aplicacions';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Traductors, assistents, cerca: 1 aplicació'
      : 'Traductors, assistents, cerca: $count aplicacions';

  @override
  String get otherAppsPinned => 'Fixades';

  @override
  String get otherAppsAll => 'Totes';

  @override
  String get otherAppsPinHint =>
      'La xinxeta posa una aplicació al primer full, damunt d’«Altres '
      'aplicacions».';

  @override
  String otherAppsFailed(String app) => '$app no ha pogut rebre el text';

  @override
  String get otherAppsBack => 'Torna a Més';

  @override
  String get highlightCopy => 'Copia';

  @override
  String get pasteAsMarkdown => 'Enganxa com a Markdown';

  @override
  String get pastedAsTable => 'Enganxat com a taula';

  @override
  String get pastedAsLink => 'Enganxat com a enllaç';

  @override
  String get pasteAsText => 'Enganxa com a text';

  @override
  String attachFailed(String name) => "No s'ha pogut adjuntar $name";

  @override
  String get pastedAsMarkdown => 'Enganxat com a Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      "Enganxat com a Markdown · amb l'enllaç a $host";

  @override
  String get settingsAreaNavigation => 'Navegació';

  @override
  String get navigationIntro =>
      'Arrossega un lloc on el vulguis; un d’amagat continua a la paleta '
      'd’ordres. En un ordinador, la columna de l’esquerra els mostra tots '
      'menys els amagats, en aquest ordre.';

  @override
  String get navigationScopeLibrary => 'Aquesta biblioteca';

  @override
  String get navigationScopeDevice => 'Només en aquest dispositiu';

  @override
  String get tabMore => 'Més';
  @override
  String get navigationPhoneBar => 'Barra del telèfon';
  @override
  String get navigationSectionBar => 'A la barra';
  @override
  String get navigationSectionMore => 'A «Més»';
  @override
  String get navigationSectionHidden => 'Amagats';
  @override
  String get navigationNothingHidden => 'No hi ha res amagat';
  @override
  String get navigationMoveToBar => 'Mou a la barra';
  @override
  String get navigationMoveUnderMore => 'Mou a «Més»';
  @override
  String get navigationBarFull =>
      'A la barra hi caben quatre llocs: treu-ne un primer';
  @override
  String get navigationLastInBar => 'Un lloc es queda sempre a la barra';
  @override
  String navigationNotInBar(String place) => '$place no pot estar a la barra';
  @override
  String backToPlace(String place) => 'torna a $place';
  @override
  String get morePlaces => 'Llocs';
  @override
  String get moreImportConvert => 'Importa i converteix';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflicte' : '$count conflictes';
  @override
  String get navigationAlwaysShown => 'Sempre visible';
  @override
  String get featuresTitle => 'Funcions';
  @override
  String get featureOffInFeatures => 'Desactivat a Funcions';
  @override
  String get featureOffInLibrary => 'Desactivat en aquesta biblioteca';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Desactivat en aquesta biblioteca: $feature';
  @override
  String get featureNameSearch => 'Cerca';
  @override
  String get featureNameQuickNote => 'Nota ràpida';
  @override
  String get featureNameTemplates => 'Plantilles';
  @override
  String get featureNameCapture => 'Captura web';
  @override
  String get featureNameTodo => 'Tasques i recordatoris';
  @override
  String get featureNameJournal => 'Diari';
  @override
  String get featureNameCalendar => 'Calendari';
  @override
  String get featureNameLists => 'Llistes';
  @override
  String get featureNameShopping => 'Llistes de la compra';
  @override
  String get featureNameAudio => 'Notes de veu';
  @override
  String get featureNameTranscription => 'Transcripció';
  @override
  String get featureNameSlides => 'Presentacions';
  @override
  String get featureNameFlashcards => 'Targetes i estudi';
  @override
  String get featureNameReaders => 'Lectors de PDF, EPUB i còmics';
  @override
  String get featureNameAnnotations => 'Anotacions';
  @override
  String get featureNameOcr => 'Reconeixement de text';
  @override
  String get featureNameHome => 'Inici';
  @override
  String get featureNameWidgets => 'Ginys de la pantalla d’inici';
  @override
  String get featuresDescription =>
      'Què fa servir aquesta biblioteca. Desactivar no esborra res dels teus '
      'fitxers.';
  @override
  String get featuresPresetLabel => 'Predefinit';
  @override
  String get featurePresetEverything => 'Tot';
  @override
  String get featurePresetWriting => 'Escriptura';
  @override
  String get featurePresetNotesOnly => 'Només notes';
  @override
  String get featurePresetTasks => 'Tasques i diari';
  @override
  String get featurePresetCustom => 'Personalitzat';
  @override
  String get featurePresetEverythingHint => 'tota l’app';
  @override
  String get featurePresetWritingHint => 'notes, cerca, plantilles, lectors';
  @override
  String get featurePresetNotesOnlyHint => 'notes, cerca, enllaços';
  @override
  String get featurePresetTasksHint => 'tasques, diari, calendari, Inici';
  @override
  String get featuresSectionFinding => 'Cercar i escriure';
  @override
  String get featuresSectionPlanning => 'Planificació';
  @override
  String get featuresSectionKinds => 'Tipus de nota';
  @override
  String get featuresSectionReading => 'Lectura';
  @override
  String get featuresSectionAround => 'Al voltant de l’app';
  @override
  String featureNeeds(String feature) => 'Necessita $feature';
  @override
  String get featureAboutSearch => 'Troba paraules a totes les notes';
  @override
  String get featureAboutQuickNote => 'Una nota sempre a mà';
  @override
  String get featureAboutTemplates => 'Notes noves que ja comencen emplenades';
  @override
  String get featureAboutCapture => 'Desa pàgines web i citacions com a notes';
  @override
  String get featureAboutTodo => 'Coses per fer a todo.txt, amb recordatoris';
  @override
  String get featureAboutJournal => 'Una nota al dia';
  @override
  String get featureAboutCalendar =>
      'Esdeveniments a calendar.txt, amb recordatoris';
  @override
  String get featureAboutLists => 'Notes amb elements per marcar';
  @override
  String get featureAboutShopping => 'Què cal comprar, i quant';
  @override
  String get featureAboutAudio => 'Enregistraments de veu dins d’una nota';
  @override
  String get featureAboutTranscription =>
      'Converteix els enregistraments de veu en text';
  @override
  String get featureAboutSlides => 'Notes mostrades com a presentació';
  @override
  String get featureAboutFlashcards =>
      'Targetes amb pregunta i resposta, per aprendre de memòria';
  @override
  String get featureAboutKanban =>
      'Targetes que passen d’una columna a l’altra a mesura que avança la '
      'feina';
  @override
  String get featureAboutReaders => 'Obre PDF, llibres i còmics dins de Niman';
  @override
  String get featureAboutAnnotations =>
      'Ressaltats i comentaris sobre el que llegeixes';
  @override
  String get featureAboutCatalogs =>
      'Troba i baixa llibres de catàlegs en línia';
  @override
  String get featureAboutOcr =>
      'Llegeix el text de les imatges i els escanejos';
  @override
  String get featureAboutHome => 'Una pàgina inicial amb les rajoles que triïs';
  @override
  String get featureAboutWidgets =>
      'Les teves tasques i notes a la pantalla d’inici del telèfon';
  @override
  String get featureOffSearch =>
      'Desactivat: sense pantalla ni ordres de cerca';
  @override
  String get featureOffQuickNote =>
      'Desactivat: el text compartit va a Importa';
  @override
  String get featureOffTemplates =>
      'Desactivat: les notes noves i les entrades del diari comencen amb el '
      'contingut per defecte';
  @override
  String get featureOffCapture =>
      'Desactivat: sense captura de pàgines; els enllaços continuen sent '
      'enllaços normals';
  @override
  String get featureOffTodo =>
      'Desactivat: todo.txt continua sent un fitxer normal; sense recordatoris';
  @override
  String get featureOffJournal =>
      'Desactivat: les entrades continuen sent notes normals';
  @override
  String get featureOffCalendar =>
      'Desactivat: calendar.txt continua sent un fitxer normal; sense '
      'recordatoris d’esdeveniments';
  @override
  String get featureOffKind => 'Desactivat: s’obren com a notes normals';
  @override
  String get featureOffTranscription =>
      'Desactivat: sense acció de transcriure; les notes de veu continuen '
      'gravant-se i reproduint-se';
  @override
  String get featureOffReaders => 'Desactivat: s’obren a l’app del sistema';
  @override
  String get featureOffAnnotations =>
      'Desactivat: sense ressaltats ni marques; les notes ja creades es queden';
  @override
  String get featureOffOcr =>
      'Desactivat: sense escaneig; el text ja llegit es queda';
  @override
  String get featureOffHome => 'Desactivat: sense pantalla ni mosaics d’Inici';
  @override
  String get featureOffWidgets =>
      'Desactivat: els ginys mostren que està desactivat';
  @override
  String get featuresIntroTitle => 'Tria què fa servir aquesta biblioteca';
  @override
  String get featuresIntroBody =>
      'Niman ara et deixa triar què fa servir aquesta biblioteca. Tot està '
      'activat; desactiva el que no necessitis. Ho podràs canviar més '
      'endavant a Configuració → Funcions.';
  @override
  String get featuresIntroDone => 'Fet';
  @override
  String get featuresCreatedTitle => 'Per a què serveix aquesta biblioteca?';
  @override
  String get featuresCreatedBody =>
      'Tria un punt de partida. Només ajusta els interruptors de sota; en '
      'pots canviar qualsevol, ara o més endavant a Configuració → Funcions.';
  @override
  String get featuresShowIntroTitle =>
      'Mostra aquesta introducció una altra vegada';
  @override
  String get featuresShowIntroBody =>
      'La targeta que explica aquesta pantalla. No canvia cap interruptor.';
  @override
  String get featuresShowIntroAction => 'Mostra';
  @override
  String featuresRemindersCancelled(int count) => count == 1
      ? '1 recordatori cancel·lat'
      : '$count recordatoris cancel·lats';
  @override
  String get navigationStart => 'S’obre a';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden està amagat: l’app s’obre a $start.';

  @override
  String get newSlidesTitle => 'Nova presentació';

  @override
  String get newSlidesDefault => 'La meva presentació';

  @override
  String get showSlidesTooltip => 'Mostra les diapositives';

  @override
  String get slidesPresent => 'Presenta';

  @override
  String get slidesPresenterView => 'Vista del presentador';

  @override
  String get slidesMarkdownPreview => 'Previsualització Markdown';

  @override
  String get slidesExportPdf => 'Exporta les diapositives com a PDF';

  @override
  String get slidesSpeakerNotes => "Notes de l'orador";

  @override
  String get slidesOverview => 'Vista general';

  @override
  String get slidesNotes => 'Notes';

  @override
  String get slidesExit => 'Surt';

  @override
  String get slidesPrevious => 'Anterior';

  @override
  String get slidesNext => 'Següent';

  @override
  String get slidesNow => 'Ara';

  @override
  String get slidesElapsed => 'Transcorregut';

  @override
  String get slidesSlideOnly => 'Només la diapositiva';

  @override
  String get slidesPause => 'Pausa';

  @override
  String get slidesRestart => 'Torna a començar';

  @override
  String get slidesSwipeToExit => 'Llisca avall per sortir';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Cal una presentació oberta';

  @override
  String get slidesTemplateSecond => 'Segona diapositiva';

  @override
  String get slidesTemplatePoint => 'Un punt';

  @override
  String get slidesTemplateNote => 'què dir aquí — només tu ho veus.';

  @override
  String get tabHome => 'Inici';

  @override
  String get homeTileActions => 'Accions';

  @override
  String get homeTileJournalToday => "Diari d'avui";

  @override
  String get homeTileTasksDue => 'Tasques pendents';

  @override
  String get homeTileRecent => 'Modificades fa poc';
  @override
  String get homeTileContinueReading => 'Continua llegint';

  @override
  String get homeTilePinned => 'Fixades';

  @override
  String get homeTileJournalCalendar => 'Calendari del diari';

  @override
  String get homeTileTopTags => 'Etiquetes principals';

  @override
  String get homeTileRandomNote => "Nota a l'atzar";

  @override
  String get homeTileSearch => 'Cerca desada';

  @override
  String get homeJournalEmpty => 'Avui encara no hi ha res escrit.';

  @override
  String get homeJournalWrite => "Escriu l'entrada d'avui";

  @override
  String get homeTasksEmpty => 'No hi ha tasques obertes.';
  @override
  String get homeTileEventsToday => "Esdeveniments d'avui";
  @override
  String get homeEventsEmpty => 'Cap esdeveniment avui';

  @override
  String get homeNotesEmpty => 'Encara no hi ha notes.';
  @override
  String get homeReadingEmpty => 'Cap llibre, còmic o PDF començat encara.';

  @override
  String get homePinnedEmpty => 'Fixa una nota i apareixerà aquí.';

  @override
  String get homeTagsEmpty => 'Encara no hi ha etiquetes.';

  @override
  String get homeSearchEmpty => 'Cap coincidència.';

  @override
  String get homeSearchNoQuery => 'Encara no hi ha cap consulta.';

  @override
  String get homeRandomAnother => 'Una altra';

  @override
  String get homeEdit => "Edita l'inici";

  @override
  String get homeEditDone => 'Fet';

  @override
  String get homeReset => 'Restableix';

  @override
  String get homeResetTitle => "Vols restablir l'inici?";

  @override
  String get homeResetBody => "Totes les rajoles tornen a l'inici per defecte.";

  @override
  String get homeUseLibraryTitle => "Vols fer servir l'inici de la biblioteca?";

  @override
  String get homeUseLibraryBody =>
      "Es descarta l'inici propi d'aquest dispositiu i aquí torna a "
      'aparèixer el de la biblioteca.';

  @override
  String get homeUseLibraryConfirm => 'Descarta';

  @override
  String get homeAddTiles => 'Afegeix rajoles';

  @override
  String get homeHiddenTiles => 'Amagades';

  @override
  String get homeTileOnHome => "A l'inici";

  @override
  String get homeTileHide => 'Amaga';

  @override
  String get homeTileShow => 'Mostra';

  @override
  String get homeTileMove => 'Mou i canvia la mida';

  @override
  String get homeMoveLeft => "Mou a l'esquerra";

  @override
  String get homeMoveRight => 'Mou a la dreta';

  @override
  String get homeMoveUp => 'Mou amunt';

  @override
  String get homeMoveDown => 'Mou avall';

  @override
  String get homeWider => 'Més ample';

  @override
  String get homeNarrower => 'Més estret';

  @override
  String get homeTaller => 'Més alt';

  @override
  String get homeShorter => 'Més baix';

  @override
  String get homeTileSettings => 'Configuració de la rajola';

  @override
  String get homeSearchName => 'Nom';

  @override
  String get homeSearchQuery => 'Consulta';

  @override
  String get homeSearchQueryHint => 'Paraules, o clau = valor';

  @override
  String get homeGridHint =>
      'Arrossega una rajola per moure-la, i la cantonada per canviar-ne la '
      'mida.';

  @override
  String get homeColumnHint =>
      "Mantén premuda una rajola i arrossega-la per moure-la. Arrossega'n "
      'la cantonada per canviar-ne la mida.';

  @override
  String get homeActionAdd => 'Afegeix una acció';

  @override
  String get homeActionAsk => 'Pregunta';

  @override
  String get homeActionAskHint => 'Es pregunta en prémer el botó';

  @override
  String get homeActionCaptureFolder => 'La carpeta de captures';

  @override
  String get homeActionDefaultFolder => 'On van les notes noves';

  @override
  String get homeActionContext => 'Context';

  @override
  String get homeActionEdit => "Edita l'acció";

  @override
  String get homeActionFieldAdd => 'Afegeix un camp';

  @override
  String get homeActionFieldKey => 'Clau del frontmatter';

  @override
  String get homeActionFields => 'Camps';

  @override
  String get homeActionFixed => 'Fix';

  @override
  String get homeActionFixedHint => 'Text, o {{date}}';

  @override
  String get homeActionFolder => 'Carpeta';

  @override
  String get homeActionIcon => 'Icona';

  @override
  String get homeActionKind => 'Fa';

  @override
  String get homeActionKindOpenNote => 'Obre una nota';

  @override
  String get homeActionLabel => 'Etiqueta';

  @override
  String get homeActionNoNote => "No s'ha triat cap nota";

  @override
  String get homeActionNote => 'Nota';

  @override
  String get homeActionNoTemplate => 'Cap: una nota buida';

  @override
  String get homeActionNoteName => 'Nom';

  @override
  String get homeActionOpenAfter => 'Obre després de crear';

  @override
  String get homeActionProject => 'Projecte';

  @override
  String get homeActionTemplate => 'Plantilla';

  @override
  String homeActionMissing(String path) => '$path ja no és a la biblioteca';

  @override
  String get flashcardsName => 'Targetes';
  @override
  String get newFlashcardsTitle => 'Targetes noves';
  @override
  String get newFlashcardsDefault => 'Les meves targetes';
  @override
  String get showFlashcardsTooltip => 'Mostra les targetes';
  @override
  String get flashcardsNoCategory => 'Sense categoria';
  @override
  String flashcardsDueCount(int count) => '$count pendents';
  @override
  String flashcardsNewCount(int count) => '$count noves';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 targeta' : '$count targetes';
  @override
  String flashcardsStudyCount(int count) => 'Estudia $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Estudia 1 targeta' : 'Estudia $count targetes';
  @override
  String get flashcardsStudyDeck => 'Estudia aquesta baralla';
  @override
  String get flashcardsAddCard => 'Afegeix una targeta';
  @override
  String get flashcardsQuestion => 'Pregunta';
  @override
  String get flashcardsAnswer => 'Resposta';
  @override
  String get flashcardsNextColumn => 'Propera';
  @override
  String get flashcardsDue => 'Pendent';
  @override
  String get flashcardsNew => 'Nova';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'd’aquí a 1 dia' : 'd’aquí a $count dies';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'd’aquí a 1 mes' : 'd’aquí a $count mesos';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'd’aquí a 1 any' : 'd’aquí a $count anys';
  @override
  String get flashcardsRepeated => 'Repetida';
  @override
  String get flashcardsRepeatedTip =>
      'Aquesta pregunta apareix més d’una vegada a la baralla';
  @override
  String get flashcardsEmpty => 'Encara no hi ha targetes';
  @override
  String get flashcardsEditCard => 'Edita la targeta';
  @override
  String get highlightCardsAction => 'Fes una targeta';
  @override
  String get highlightCardsCommand =>
      "Fes targetes dels ressaltats d'aquest llibre…";
  @override
  String get highlightCardsTitle => 'Targetes dels ressaltats';
  @override
  String get highlightCardsCategory => 'Categoria de la baralla';
  @override
  String get highlightCardsExisting => 'Una baralla existent…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Targetes fetes: $made · ja hi eren: $already · $deck';
  @override
  String get highlightCardsNotDeck =>
      'Aquesta nota no és una baralla de targetes';
  @override
  String get highlightCardsNone => 'Cap ressaltat per fer targetes';
  @override
  String get flashcardsSuspend => 'Suspèn la targeta';
  @override
  String get flashcardsResume => 'Represa la targeta';
  @override
  String get flashcardsBury => 'Ajorna fins demà';
  @override
  String get flashcardsSuspended => 'Suspesa';
  @override
  String get flashcardsBuried => 'Ajornada';
  @override
  String get flashcardsLeech => 'Difícil';
  @override
  String get flashcardsSentence => 'Frase';
  @override
  String get flashcardsEditNote =>
      'El progrés es conserva mentre la pregunta no canviï. Niman '
      'reescriu aquesta targeta a la nota.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 fila de taula' : '$count files de taula';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 línia ::' : '$count línies ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 buit' : '$count buits';
  @override
  String get flashcardsEditMarkdown => 'Edita com a Markdown';
  @override
  String get flashcardsColumnsTitle => 'Columnes de pregunta i resposta';
  @override
  String get flashcardsQuestionColumn => 'Columna de la pregunta';
  @override
  String get flashcardsAnswerColumn => 'Columna de la resposta';
  @override
  String get flashcardsColumnsNone =>
      'Cap taula d’aquesta nota té més de dues columnes.';
  @override
  String get flashcardsResetAction => 'Reinicia la revisió d’aquesta baralla';
  @override
  String get flashcardsResetTitle => 'Vols reiniciar la revisió?';
  @override
  String get flashcardsResetBody =>
      'Cada targeta de la baralla torna a ser nova. La nota no canvia.';
  @override
  String get flashcardsResetConfirm => 'Reinicia';
  @override
  String get commandNeedFlashcardNote => 'Cal una nota de targetes oberta';

  @override
  String get flashcardsCardsLabel => 'Targetes';
  @override
  String get flashcardsShowAnswer => 'Mostra la resposta';
  @override
  String get flashcardsGradeAgain => 'Una altra vegada';
  @override
  String get flashcardsGradeHard => 'Difícil';
  @override
  String get flashcardsGradeGood => 'Bé';
  @override
  String get flashcardsGradeEasy => 'Fàcil';
  @override
  String get flashcardsToday => 'avui';
  @override
  String get flashcardsTomorrow => 'demà';
  @override
  String flashcardsReviewTitle(String deck) => 'Estudi · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count una altra vegada';
  @override
  String get flashcardsDoneToday => 'Fet per avui';
  @override
  String flashcardsReviewedCount(int count) => '$count revisades';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Següents: $when';
  @override
  String get flashcardsNothingScheduled => 'Cap targeta programada';
  @override
  String get flashcardsNextDeck => 'Baralla següent';
  @override
  String get flashcardsBackToDeck => 'Torna a la baralla';
  @override
  String get flashcardsEndReview => 'Acaba la revisió';
  @override
  String get tabStudy => 'Estudi';
  @override
  String get studyEmpty => 'Encara no hi ha cap baralla';
  @override
  String get studyEmptyHint =>
      'Una nota amb type: flashcard és una baralla de targetes.';
  @override
  String get studyStatsTitle => 'Estadístiques';
  @override
  String get studyStatsForecast => 'Pendents els propers 14 dies';
  @override
  String get studyStatsReviewed =>
      'Targetes revisades per darrera vegada els últims 14 dies';
  @override
  String studyStatsRetention(int percent) => 'Recordades: $percent%';
  @override
  String studyStatsStreak(int days) => 'Ratxa en dies: $days';
  @override
  String get studyStatsToday => 'Avui';
  @override
  String get statisticsWeek => 'Setmana';
  @override
  String get statisticsMonth => 'Mes';
  @override
  String get statisticsYear => 'Any';
  @override
  String get statisticsTasks => 'Tasques fetes';
  @override
  String get statisticsJournal => 'Dies de diari';
  @override
  String get statisticsBooks => 'Llibres acabats';
  @override
  String get statisticsReading => 'Temps de lectura';
  @override
  String get statisticsStudy => 'Temps d’estudi';
  @override
  String get statisticsCards => 'Targetes repassades';
  @override
  String get statisticsWords => 'Paraules escrites';
  @override
  String get statisticsNotes => 'Notes creades';
  @override
  String statisticsSince(String date) => 'des del $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Les tasques, els dies de diari i els llibres acabats es compten '
      'a partir dels teus fitxers, fins on arriben.';
  @override
  String get statisticsFromRecord =>
      'Els altres nombres es compten des del dia que es va activar el '
      'registre.';
  @override
  String get statisticsNothing => 'Res aquest dia';
  @override
  String statisticsActiveDays(int days) => 'Dies actius: $days';
  @override
  String get statisticsLess => 'Menys';
  @override
  String get statisticsMore => 'Més';
  @override
  String get statisticsRecorded => 'Què es registra';
  @override
  String get statisticsAskTitle =>
      'Vols registrar la teva activitat en aquesta biblioteca?';
  @override
  String get statisticsAskBody =>
      'Niman ja compta les tasques, els dies de diari i els llibres '
      'acabats a partir dels teus fitxers. Això només ho pot comptar a '
      'partir d’ara:';
  @override
  String get statisticsReadingHint => 'Minuts al dia, en llibres, PDF i còmics';
  @override
  String get statisticsStudyHint => 'Minuts i targetes al dia';
  @override
  String get statisticsWordsHint =>
      'Paraules escrites i notes creades al dia, en totes les notes';
  @override
  String get statisticsAskPrivacy =>
      'Només es guarden totals diaris, a la carpeta de la biblioteca: '
      'ni títols ni text. Se sincronitzen amb la biblioteca. En una '
      'biblioteca compartida són els de tothom junts, sense noms.';
  @override
  String get statisticsRecord => 'Registra';
  @override
  String get statisticsPrevious => 'Període anterior';
  @override
  String get statisticsNext => 'Període següent';
  @override
  String get homeTileActivity => 'Activitat';
  @override
  String get statisticsThisWeek => 'Aquesta setmana';
  @override
  String get studyStatsRecorded => 'Targetes revisades els últims 14 dies';
  @override
  String get statisticsGoals => 'Objectius';
  @override
  String get statisticsGoalsHint =>
      'Es mostren a la pàgina Estadístiques i al mosaic Activitat. Sense '
      'notificacions';
  @override
  String get statisticsGoalBooks => 'Llibres en un any';
  @override
  String get statisticsGoalMinutes => 'Minuts de lectura al dia';
  @override
  String statisticsBooksIn(String year) => 'Llibres el $year';
  @override
  String get statisticsReadToday => 'Llegit avui';
  @override
  String statisticsOf(String done, String goal) => '$done de $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Cal que es registri el temps de lectura';
  @override
  String get featureAboutStatistics =>
      'Tasques fetes, dies de diari, llibres acabats, i el temps i les '
      'paraules que li deixis comptar';
  @override
  String get featureOffStatistics =>
      'Desactivat: sense pàgina, i no es registra res. El que s’ha '
      'registrat es queda';
  @override
  String get settingsWordsStatistics =>
      'activitat, seguiment, temps de lectura, paraules, privadesa';
  @override
  String get settingsNewCardsPerDay => 'Targetes noves al dia';
  @override
  String get settingsNewCardsPerDayHint =>
      'Per baralla. 0 no mostra cap targeta nova.';
  @override
  String get settingsSuspendLeeches => 'Suspèn les targetes difícils';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Una targeta que has oblidat $lapses vegades deixa de sortir.';
  @override
  String get settingsStudyStartOver => 'Torna a començar';
  @override
  String get settingsResetAllReviews => 'Reinicia totes les revisions';
  @override
  String get resetAllReviewsTitle => 'Vols reiniciar totes les revisions?';
  @override
  String get resetAllReviewsBody =>
      'Totes les targetes de totes les baralles tornen a ser noves. No es '
      'canvia cap nota.';
  @override
  String get makeFlashcardsTitle => 'Fes targetes';
  @override
  String get makeFlashcardsDeck => 'Baralla';
  @override
  String get makeFlashcardsDeckHint =>
      'Categories separades per /. Buit: Sense categoria.';
  @override
  String get makeFlashcardsWrites => 'S’escriu al frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Fes 1 targeta' : 'Fes $count targetes';
  @override
  String get makeFlashcardsNone =>
      'Aquesta nota no té cap taula, línia :: ni ressaltat per fer-ne '
      'targetes.';
  @override
  String get commandNeedPlainNote => 'Cal una nota oberta sense tipus';
  @override
  String get commandNeedEditorOpen => 'Cal una nota oberta a l’editor';
  @override
  String get studyNothingToday => 'Avui no hi ha res per estudiar';
  @override
  String get featureNameKanban => 'Taulers Kanban';
  @override
  String get newKanbanHere => 'Nou tauler Kanban aquí';
  @override
  String get newKanbanTitle => 'Nou tauler Kanban';
  @override
  String get newKanbanDefault => 'El meu tauler';
  @override
  String get featureNameWhiteboards => 'Pissarres';
  @override
  String get featureAboutWhiteboards =>
      'Una superfície lliure de targetes i fletxes';
  @override
  String get featureNameProjects => 'Projectes';
  @override
  String get featureAboutProjects =>
      'Novel·les i altres treballs, amb tipus de nota propis';
  @override
  String get novelType => 'Novel·la';
  @override
  String get novelManuscript => 'Manuscrit';
  @override
  String get novelScenes => 'Escenes';
  @override
  String get novelCharacters => 'Personatges';
  @override
  String get novelWorld => 'Món';
  @override
  String get novelScene => 'Escena';
  @override
  String get novelCharacter => 'Personatge';
  @override
  String get novelPlace => 'Lloc';
  @override
  String get novelEvent => 'Esdeveniment';
  @override
  String get newProjectTitle => 'Projecte nou';
  @override
  String get projectMakeFolder => 'Converteix aquesta carpeta en un projecte';
  @override
  String get projectFolderTaken => 'Aquí ja hi ha alguna cosa amb aquest nom';
  @override
  String get projectTypeEmpty => 'Buit';
  @override
  String get projectTypeEmptyAbout => 'Una nota de projecte i res més';
  @override
  String get projectTypeNovelAbout =>
      'Escenes, personatges, llocs, esdeveniments i un manuscrit';
  @override
  String get courseType => 'Curs';
  @override
  String get projectTypeCourseAbout =>
      'Classes, lliuraments, temes i materials';
  @override
  String get researchType => 'Recerca';
  @override
  String get projectTypeResearchAbout =>
      'Preguntes, fonts, experiments i esborranys';
  @override
  String get thesisType => 'Tesi';
  @override
  String get projectTypeThesisAbout =>
      'Preguntes, fonts, experiments i un manuscrit';
  @override
  String get softwareType => 'Programari';
  @override
  String get projectTypeSoftwareAbout =>
      'Decisions, versions, feines i problemes';
  @override
  String get softwareBody => 'Què fa el programa, i per a qui.';
  @override
  String get softwareDecision => 'Decisió';
  @override
  String get softwareDecisions => 'Decisions';
  @override
  String get softwareVersions => 'Versions';
  @override
  String get softwareWork => 'Feina';
  @override
  String get softwareWorks => 'Feines';
  @override
  String get softwareProblem => 'Problema';
  @override
  String get softwareProblems => 'Problemes';
  @override
  String get softwareTaken => 'Presa el';
  @override
  String get softwareWhy => 'Per què';
  @override
  String get softwareProposed => 'Proposada';
  @override
  String get softwareInForce => 'En vigor';
  @override
  String get softwareSuperseded => 'Superada';
  @override
  String get softwareReplaces => 'Substitueix';
  @override
  String get softwareReleaseDay => 'Data de sortida';
  @override
  String get softwarePlanned => 'Prevista';
  @override
  String get softwareReleased => 'Publicada';
  @override
  String get softwareSeverity => 'Gravetat';
  @override
  String get softwareSevere => 'Greu';
  @override
  String get softwareMedium => 'Mitjà';
  @override
  String get softwareMinor => 'Lleu';
  @override
  String get softwareOpen => 'Obert';
  @override
  String get softwareSolved => 'Resolt';
  @override
  String get softwareRejected => 'Alternatives descartades';
  @override
  String get softwareNews => 'Novetats';
  @override
  String get softwareRepeat => 'Com es repeteix';
  @override
  String get softwareCause => 'Causa';
  @override
  String get softwareOpenProblems => 'Problemes oberts';
  @override
  String get softwareDecided => 'Decisions en vigor';
  @override
  String get softwareUnexplained => 'Decisions sense un perquè';
  @override
  String get researchBody => 'Què vols esbrinar, i per què.';
  @override
  String get researchQuestions => 'Preguntes';
  @override
  String get researchSource => 'Font';
  @override
  String get researchSources => 'Fonts';
  @override
  String get researchExperiment => 'Experiment';
  @override
  String get researchExperiments => 'Experiments';
  @override
  String get researchDraft => 'Esborrany';
  @override
  String get researchDrafts => 'Esborranys';
  @override
  String get researchOpen => 'Oberta';
  @override
  String get researchPartly => 'En part';
  @override
  String get researchSettled => 'Resolta';
  @override
  String get researchAnswer => 'Resposta fins ara';
  @override
  String get researchAgainst => 'Contradiu';
  @override
  String get researchToRead => 'Per llegir';
  @override
  String get researchRead => 'Llegida';
  @override
  String get researchStart => 'Inici';
  @override
  String get researchEnd => 'Final';
  @override
  String get researchToPrepare => 'Per preparar';
  @override
  String get researchConcluded => 'Conclòs';
  @override
  String get researchResult => 'Resultat';
  @override
  String get researchCited => 'Fonts citades';
  @override
  String get researchToWrite => 'Per escriure';
  @override
  String get researchWriting => 'En redacció';
  @override
  String get researchRevising => 'En revisió';
  @override
  String get researchFinished => 'Acabat';
  @override
  String get researchMethod => 'Mètode';
  @override
  String get researchObservations => 'Observacions';
  @override
  String get researchUnderWay => 'Experiments en curs';
  @override
  String get researchOpposing => 'Fonts contràries';
  @override
  String get researchUnasked => 'Experiments sense pregunta';
  @override
  String get courseBody => 'De què tracta el curs.';
  @override
  String get courseProgress => 'Progrés';
  @override
  String get courseNext => 'Propers lliuraments';
  @override
  String get courseReview => 'Per repassar';
  @override
  String get courseLesson => 'Classe';
  @override
  String get courseLessons => 'Classes';
  @override
  String get courseAssignment => 'Lliurament';
  @override
  String get courseAssignments => 'Lliuraments';
  @override
  String get courseTopic => 'Tema';
  @override
  String get courseTopics => 'Temes';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Materials';
  @override
  String get courseDue => 'Venciment';
  @override
  String get courseToAttend => 'Per seguir';
  @override
  String get courseAttended => 'Seguida';
  @override
  String get courseReviewed => 'Repassada';
  @override
  String get courseDoing => 'En curs';
  @override
  String get courseHandedIn => 'Lliurat';
  @override
  String get courseGrade => 'Nota';
  @override
  String get courseUnderstood => 'Entès';
  @override
  String get courseNo => 'No';
  @override
  String get coursePartly => 'A mitges';
  @override
  String get courseYes => 'Sí';
  @override
  String get courseNeeds => 'Cal abans';
  @override
  String get projectTypeOwnAbout => 'A partir de les teves plantilles';
  @override
  String get projectWillCreate => 'Es crearà';
  @override
  String projectWordsOf(int words, int goal) => '$words de $goal paraules';
  @override
  String get projectsEmpty => 'Encara no hi ha projectes';
  @override
  String get projectsEmptyHint =>
      "Un projecte aplega les notes d'un treball: una novel·la amb les seves "
      'escenes, personatges i llocs';
  @override
  String get projectsFolderTitle => 'Carpeta de projectes';
  @override
  String get projectsFolderSubtitle => 'Els projectes nous';
  @override
  String sheetNoTemplate(String kind) =>
      'El tipus del projecte no té plantilla per a “$kind”';
  @override
  String get sheetBrokenTemplate =>
      "Els camps d'aquesta mena de nota no es poden llegir de la plantilla";
  @override
  String get sheetOpenTemplate => 'Obre la plantilla';
  @override
  String get manuscriptColumns => 'Columnes';
  @override
  String get manuscriptList => 'Llista';
  @override
  String get manuscriptOrder => 'Ordena per';
  @override
  String get manuscriptGroup => 'Agrupa per';
  @override
  String get manuscriptNoGroup => 'Sense grups';
  @override
  String get manuscriptChapter => 'Capítol';
  @override
  String get manuscriptWords => 'Paraules';
  @override
  String get manuscriptAddChapter => 'Afegeix un capítol';
  @override
  String get manuscriptChapterHint => 'Títol del capítol';
  @override
  String get manuscriptDeleteChapter => 'Suprimeix el capítol';
  @override
  String get manuscriptTakeOut => 'Treu del llibre';
  @override
  String get manuscriptNotPlaced => 'Sense col·locar';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notes del projecte que cap capítol anomena';
  @override
  String get showManuscriptTooltip => 'Mostra el manuscrit';
  @override
  String get whiteboardFromProject => 'Del projecte';
  @override
  String get whiteboardOnlyAbsent => 'Només el que no és aquí';
  @override
  String get whiteboardTurnInto => 'Converteix en';
  @override
  String get whiteboardPlainNote => 'Nota simple';
  @override
  String get whiteboardLayOutScenes => 'Disposa per capítol';
  @override
  String get overviewLast => "Continua des d'aquí";
  @override
  String get overviewChecks => 'Per endreçar';
  @override
  String get overviewCustomise => 'Personalitza';
  @override
  String get overviewAddPanel => 'Afegeix un quadre';
  @override
  String get overviewFromNotes => 'De les notes del projecte';
  @override
  String get overviewFromScratch => 'Des de zero';
  @override
  String get overviewOwnView => 'Una vista teva';
  @override
  String get overviewOwnText => 'Un text';
  @override
  String get overviewPresent => 'Ja hi és';
  @override
  String get overviewStandard => "Torna a l'estàndard";
  @override
  String get overviewHalf => 'Mitja amplada';
  @override
  String get overviewFull => "Tota l'amplada";
  @override
  String get viewEdit => 'Edita la vista';
  @override
  String get viewInsert => 'Vista de les notes';
  @override
  String get viewHow => 'Com mostrar-les';
  @override
  String get viewParts => 'Parts a punt';
  @override
  String get viewCounts => 'Recomptes';
  @override
  String get viewHintTable =>
      'Una fila per a cada nota, una columna per a cada propietat';
  @override
  String get viewHintCards =>
      'Una fitxa per a cada nota, amb la seva imatge si en té';
  @override
  String get viewHintColumns =>
      'Un tauler: moure una fitxa a una altra columna canvia la seva nota';
  @override
  String get viewHintCounts => 'Quantes notes tenen cada valor';
  @override
  String get viewHintProgress => "Les paraules escrites, respecte a l'objectiu";
  @override
  String get viewHintProjects => 'Els projectes que en formen part';
  @override
  String get viewHintChapters => 'Els capítols, amb les seves paraules';
  @override
  String get viewHintTimeline => "El que passa, en l'ordre en què passa";
  @override
  String get viewHintChecks => 'El que queda per arreglar';
  @override
  String get viewWhich => 'Quines notes';
  @override
  String get viewWhichHint =>
      'Un tipus o més; amb cap, notes de tots els tipus';
  @override
  String get viewAddCondition => 'Afegeix una condició';
  @override
  String get viewIs => 'és';
  @override
  String get viewIsNot => 'no és';
  @override
  String get viewHas => 'hi és';
  @override
  String get viewLacks => 'hi falta';
  @override
  String get viewRest => 'Altres paraules per cercar';
  @override
  String get viewRestHint =>
      'Com al quadre de cerca: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'On cercar';
  @override
  String get viewHere => 'Aquest projecte';
  @override
  String get viewEverywhere => 'Tota la biblioteca';
  @override
  String get viewSees => 'Què mostrar de cada nota';
  @override
  String get viewSeesHint => "En aquest ordre; arrossega'n una per moure-la";
  @override
  String get viewOrder => 'Agrupa i ordena';
  @override
  String get viewNoGroup => 'Sense grups';
  @override
  String get viewNoSort => 'Com les troba la cerca';
  @override
  String get viewMost => 'Com a màxim';
  @override
  String get viewGroupHint =>
      'Un títol, una columna o un recompte per a cada valor';
  @override
  String get viewShowText => 'Mostra el text a la nota';
  @override
  String get viewFix => "Corregeix amb l'editor";
  @override
  String get formatPanelNoView =>
      "Fora d'una biblioteca no hi ha notes per mostrar";
  @override
  String get viewNoProject => 'Aquesta nota no és a cap projecte.';
  @override
  String get projectTypesTitle => 'Tipus de projecte';
  @override
  String get projectTypesAbout =>
      "Les notes ja escrites no es reescriuen: una propietat treta d'aquí hi "
      'roman.';
  @override
  String get projectOverview => 'Resum';
  @override
  String get typeOverviewAbout =>
      "Cada projecte nou d'aquest tipus comença amb aquests quadres. Els que "
      'ja hi ha es queden com estan.';
  @override
  String get typeOverviewNotesOf => 'Amb les notes de';
  @override
  String get kindNewAbout =>
      "Un tipus de nota té les seves propietats, com una escena té l'estat. "
      'Les afegeixes després.';
  @override
  String get kindOne => 'Una es diu';
  @override
  String get kindOneHint => 'El nom del botó que en crea una.';
  @override
  String get kindMany => 'Moltes es diuen';
  @override
  String get kindManyHint => 'El nom de la seva carpeta i del seu quadre.';
  @override
  String get kindInOverview => 'Mostra-les al resum';
  @override
  String get kindInOverviewHint =>
      "Un quadre als projectes nous d'aquest tipus.";
  @override
  String get kindInProjects => 'També als projectes que ja tens';
  @override
  String get kindInProjectsHint => 'El quadre va al final del seu resum.';
  @override
  String get fieldNameHint => 'El que llegeixes a la fitxa de la nota.';
  @override
  String get fieldTextHint => 'Unes quantes paraules, tal com les escrius.';
  @override
  String get fieldNumberHint => 'Un nombre, per comparar i ordenar.';
  @override
  String get fieldDateHint => 'Un dia del calendari.';
  @override
  String get fieldStoryDateHint =>
      'Un dia de la història, en el seu calendari.';
  @override
  String get fieldBooleanHint => 'Sí o no, amb una casella per marcar.';
  @override
  String get fieldPictureHint =>
      'Una imatge de la biblioteca, mostrada a la fitxa.';
  @override
  String get fieldFileHint =>
      "Un fitxer de la biblioteca, que s'obre des de la fitxa.";
  @override
  String get fieldChoiceHint =>
      'Per a un estat, un paper, una prioritat: valors sempre iguals, per '
      'comptar i posar en columnes.';
  @override
  String get fieldLinkHint => 'Una altra nota, a un toc.';
  @override
  String get fieldLinksHint => 'Diverses notes, cadascuna a un toc.';
  @override
  String get fieldChoicesHint =>
      'Les columnes i els recomptes segueixen aquest ordre.';
  @override
  String get fieldChoiceAdd => 'Afegeix un valor';
  @override
  String get fieldListHint => 'Al costat del títol, a la llista de notes.';
  @override
  String get fieldTimelineHint => 'A la targeta del seu dia: cal una data.';
  @override
  String get fieldWhiteboardHint =>
      'Sota el títol, quan la nota és en una pissarra.';
  @override
  String get fieldSheetHint => 'A la fitxa de la nota es veu sempre.';
  @override
  String get fieldExample => 'Com es veu a la nota';
  @override
  String get fieldWritten => "Com s'escriu a la nota";
  @override
  String get typeIntro => 'Què és un tipus de projecte?';
  @override
  String get typeIntroOverview => "Els quadres amb què s'obre un projecte nou.";
  @override
  String get typeIntroKinds => 'Tipus de nota';
  @override
  String get typeIntroKindsHint =>
      'Escenes, personatges, llocs: els que necessites.';
  @override
  String get typeIntroFieldsHint => "Què s'anota de cadascuna i on es veu.";
  @override
  String get guideOpen => 'Obre la guia';
  @override
  String get projectKindAdd => 'Afegeix un tipus de nota';
  @override
  String get projectTypeNews => "Novetats al tipus de l'aplicació";
  @override
  String get projectTypeNewsAbout =>
      "Aquest tipus és una còpia. S'hi afegeix el que està marcat, i no canvia "
      'res més.';
  @override
  String get fieldStoryDate => 'data de la història';
  @override
  String get fieldPicture => 'imatge';
  @override
  String get fieldFile => 'fitxer';
  @override
  String get fileFromDevice => 'D’aquest dispositiu…';
  @override
  String get fieldChoice => 'opció';
  @override
  String get fieldLink => 'enllaç a una nota';
  @override
  String get fieldLinks => 'enllaços a notes';
  @override
  String get fieldChoices => 'Valors, un per línia';
  @override
  String get fieldLinkAny => 'Qualsevol nota';
  @override
  String get fieldShownIn => 'També es mostra a';
  @override
  String get fieldRenameNotes => 'Voleu canviar-ne el nom també a les notes?';
  @override
  String get projectPartOf => 'Part de';
  @override
  String get overviewMisplaced =>
      "Part de si mateix, o d'un projecte que no hi és";
  @override
  String get overviewLoose => 'Notes fora dels capítols';
  @override
  String get overviewAlone => 'Personatges sense escena';
  @override
  String get manuscriptSceneTitles => 'Títols de les notes';
  @override
  String get manuscriptGone => 'Notes que ja no hi són';
  @override
  String get storyRealCalendar => 'Calendari real';
  @override
  String get storyNewCalendar => 'Calendari nou';
  @override
  String get storyMainCalendar => 'Calendari principal';
  @override
  String get storyMakeMain => 'Fes-lo el calendari principal';
  @override
  String get storyOtherCalendar =>
      'Una manera de llegir una data i d’escriure-la: les notes conserven la '
      'del calendari principal.';
  @override
  String get storyMonths => 'Mesos';
  @override
  String get storyAddMonth => 'Afegeix un mes';
  @override
  String get storyMonthBroken => 'Falta el nombre de dies';
  @override
  String get storyDays => 'Dies';
  @override
  String get storyLeapDays => 'Dies de traspàs';
  @override
  String get storyLeapEvery => 'Cada quants anys';
  @override
  String get storyWeek => 'Dies de la setmana';
  @override
  String get storyEra => 'Després de l’any';
  @override
  String get storyEraBefore => 'Abans del primer any';
  @override
  String get storyFirstDay => 'El seu primer dia cau el';
  @override
  String get storySharedDay => 'Indica un dia en comú';
  @override
  String get storySameDays => 'Els mateixos dies, en tots dos';
  @override
  String get storyTime => 'Hora';
  @override
  String get storyOutside => 'Dates que el calendari no té';
  @override
  String get storyDatesMoved => 'Aquestes dates indicarien un altre dia';
  @override
  String get storyDatesLeave => 'Deixa les dates';
  @override
  String get storyDatesMove => 'Mou les dates';
  @override
  String get timelineTitle => 'Línia de temps';
  @override
  String get timelineChronology => 'Cronologia';
  @override
  String get timelinePlot => 'Trama';
  @override
  String get timelineCompact => 'Compacta';
  @override
  String get timelineToScale => 'A escala';
  @override
  String get timelineOutOfOrder => 'Explicada fora d’ordre';
  @override
  String get timelineNoDate => 'Sense data';
  @override
  String get timelineAbout =>
      'Posa data a una nota i serà aquí, en l’ordre en què passen les coses.';
  @override
  String get timelineChanged =>
      'No s’ha fet: la nota ha canviat. Torna-ho a provar.';
  @override
  String get timelineBoth => 'Cronologia i trama';
  @override
  String get timelinePresent => 'Present';
  @override
  String get timelineTwice => 'En dues escenes alhora';
  @override
  String get timelineSetTime => 'Posa una hora';
  @override
  String get timelineRows => 'Files…';
  @override
  String get timelineAllRows => 'Totes';
  @override
  String get novelUntil => 'Fins a';
  @override
  String get novelWhen => 'Quan';
  @override
  String get novelPov => 'Punt de vista';
  @override
  String get novelStatus => 'Estat';
  @override
  String get novelPortrait => 'Retrat';
  @override
  String get novelRole => 'Paper';
  @override
  String get novelAge => 'Edat';
  @override
  String get novelBorn => 'Naixement';
  @override
  String get novelHome => 'Viu a';
  @override
  String get novelWants => 'Vol';
  @override
  String get novelFears => 'Tem';
  @override
  String get novelTies => 'Vincles';
  @override
  String get novelPicture => 'Imatge';
  @override
  String get novelIdea => 'Idea';
  @override
  String get novelDraft => 'Esborrany';
  @override
  String get novelRevision => 'Revisió';
  @override
  String get novelDone => 'Acabada';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Aliat';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Com parla';
  @override
  String get novelChanges => 'Què canvia';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” necessita a sota la seva configuració, per exemple label: Nom';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tipus de camp desconegut “$name”; els tipus són: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'opció desconeguda “$name”; un camp té: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: necessita una llista, per exemple [a, b]';
  @override
  String get newWhiteboardHere => 'Nova pissarra aquí';
  @override
  String get newWhiteboardTitle => 'Nova pissarra';
  @override
  String get newWhiteboardDefault => 'La meva pissarra';
  @override
  String get whiteboardChangedSize => 'Mida canviada';
  @override
  String get whiteboardChangedText => 'Text canviat';
  @override
  String get whiteboardChangedColor => 'Color canviat';
  @override
  String get whiteboardChangedName => 'Nom canviat';
  @override
  String get whiteboardChangedFile => 'Un altre fitxer';
  @override
  String get whiteboardChangedPart => 'Una altra part del fitxer';
  @override
  String get whiteboardChangedAddress => 'Una altra adreça';
  @override
  String get whiteboardChangedBackground => 'Fons canviat';
  @override
  String get whiteboardChangedKind => 'Un altre tipus de targeta';
  @override
  String get whiteboardChangedOther => 'Altres detalls canviats';
  @override
  String get whiteboardChangedLabel => 'Etiqueta canviada';
  @override
  String get whiteboardChangedCards => 'Entre altres targetes';
  @override
  String get whiteboardChangedEnds => 'Costats o extrems canviats';
  @override
  String get whiteboardEmpty => 'Aquesta pissarra és buida.';
  @override
  String get whiteboardUnreadable => 'No s’ha pogut llegir aquesta pissarra.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: un text s’ha canviat en dos llocs. Es conserven tots dos, l’un '
      'al costat de l’altre.';
  @override
  String get whiteboardChangedOnDisk =>
      'Un altre programa ha canviat aquesta pissarra. Aquella versió es '
      'conserva a l’historial.';
  @override
  String get whiteboardSaveFailed =>
      'No s’ha pogut desar la pissarra. Niman ho tornarà a provar.';
  @override
  String get whiteboardGone =>
      'Aquesta pissarra ja no és al disc. El seu contingut es conserva aquí.';
  @override
  String get whiteboardSaveAgain => 'Torna a desar';
  @override
  String get whiteboardAddText => 'Afegeix una targeta de text';
  @override
  String get whiteboardFit => 'Ajusta a la pantalla';
  @override
  String get whiteboardCards => 'Targetes';
  @override
  String get whiteboardArrows => 'Fletxes';
  @override
  String get whiteboardTurnUndoNotice =>
      'La targeta torna a ser text; la nota es queda a la biblioteca.';
  @override
  String get whiteboardIdTwice =>
      "No s'ha canviat: una altra targeta o fletxa del fitxer té el mateix id.";
  @override
  String get whiteboardOutsideGroups => 'Fora dels grups';
  @override
  String get whiteboardNoteMissing => 'Nota no trobada';
  @override
  String get whiteboardLookFor => 'Cerca-la';
  @override
  String whiteboardInGroup(String group) => 'A $group';
  @override
  String whiteboardArrowTo(String names) => 'Fletxa cap a $names';
  @override
  String whiteboardArrowFrom(String names) => 'Fletxa des de $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Fletxa en els dos sentits amb $names';
  @override
  String whiteboardArrowLine(String names) => 'Línia fins a $names';
  @override
  String get whiteboardConnectCard => 'Connecta amb una altra targeta';
  @override
  String get whiteboardMoveToGroup => 'Mou a un altre grup';
  @override
  String get whiteboardAddToGroup => 'Afegeix una targeta aquí';
  @override
  String get whiteboardAddHere => 'Afegeix al centre de la pantalla';
  @override
  String get whiteboardAddLibraryNote => 'Nota o fitxer de la biblioteca';
  @override
  String get whiteboardAddSystemFile => 'Imatge o fitxer';
  @override
  String get whiteboardAddFromLibrary => 'Afegeix una nota o un fitxer';
  @override
  String get whiteboardFindFile => 'Cerca notes i fitxers';
  @override
  String get whiteboardAlreadyHere => 'Ja és en aquesta pissarra';
  @override
  String get whiteboardEditText => 'Edita el text';
  @override
  String get whiteboardFileMissing => 'Fitxer no trobat';
  @override
  String get whiteboardKindText => 'Text';
  @override
  String get whiteboardKindNote => 'Nota';
  @override
  String get whiteboardKindPicture => 'Imatge';
  @override
  String get whiteboardKindBook => 'Llibre';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Còmic';
  @override
  String get whiteboardKindAudio => 'Àudio';
  @override
  String get whiteboardKindVideo => 'Vídeo';
  @override
  String get whiteboardKindWhiteboard => 'Pissarra';
  @override
  String get whiteboardKindFile => 'Fitxer';
  @override
  String get whiteboardKindPage => 'Pàgina web';
  @override
  String get whiteboardKindGroup => 'Grup';
  @override
  String get whiteboardKindOther => 'Targeta';
  @override
  String get whiteboardEmptyText => 'Text buit';
  @override
  String get whiteboardUnnamedGroup => 'Grup sense nom';
  @override
  String get whiteboardOpenAddressTitle =>
      'Vols obrir-ho amb una altra aplicació?';
  @override
  String get whiteboardOpenAddressBody =>
      'Aquesta adreça no és una pàgina web. L’obrirà una altra aplicació:';
  @override
  String get whiteboardConnectPrompt => 'Toca la targeta on porta';
  @override
  String get whiteboardAddCard => 'Afegeix';
  @override
  String get whiteboardGroupName => 'Nom del grup';
  @override
  String get whiteboardArrowLabel => 'Etiqueta de la fletxa';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Fletxa de «$from» a «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Punta a l’inici';
  @override
  String get whiteboardArrowHeadEnd => 'Punta al final';
  @override
  String get whiteboardConnect => 'Connecta';
  @override
  String whiteboardConnectFrom(String name) => 'Des de «$name»';
  @override
  String get whiteboardBringToFront => 'Porta al davant';
  @override
  String get whiteboardSendToBack => 'Envia al darrere';
  @override
  String get whiteboardTurnIntoNote => 'Converteix en nota';
  @override
  String get whiteboardCopyCards => 'Copia les targetes';
  @override
  String get whiteboardPaste => 'Enganxa';
  @override
  String get whiteboardColorCyan => 'Cian';
  @override
  String get whiteboardChooseText => 'Tria el text';
  @override
  String whiteboardTextsTwice(int count) =>
      'Textos conservats dues vegades: $count';
  @override
  String whiteboardChosen(int count) => 'Seleccionades: $count';
  @override
  String get whiteboardFirstText => 'Primer text';
  @override
  String get whiteboardSecondText => 'Segon text';
  @override
  String get whiteboardMergedAlready => 'Ja combinat';
  @override
  String get whiteboardFromElsewhere => 'D’un altre lloc';
  @override
  String get whiteboardExportPdf => 'Exporta com a PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom al 100%';
  @override
  String get whiteboardNameNewNote => 'Nom de la nota';
  @override
  String get whiteboardWebAddress => 'Adreça de la pàgina';
  @override
  String get whiteboardSelectionLabel => 'Elements seleccionats';
  @override
  String get kanbanColumnTodo => 'Per fer';
  @override
  String get kanbanColumnDoing => 'En curs';
  @override
  String get kanbanColumnDone => 'Fet';
  @override
  String get showKanbanTooltip => 'Mostra el tauler';
  @override
  String get kanbanAddCard => 'Afegeix una targeta';
  @override
  String get kanbanAddColumn => 'Afegeix una columna';
  @override
  String get kanbanCardHint => 'Títol de la targeta';
  @override
  String get kanbanColumnHint => 'Nom de la columna';
  @override
  String get kanbanCardActions => 'Accions de la targeta';
  @override
  String get kanbanColumnActions => 'Accions de la columna';
  @override
  String get kanbanDeleteColumn => 'Suprimeix la columna';
  @override
  String get kanbanMoveLeft => "Mou a l'esquerra";
  @override
  String get kanbanMoveRight => 'Mou a la dreta';
  @override
  String get kanbanMoveUp => 'Mou amunt';
  @override
  String get kanbanMoveDown => 'Mou avall';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Targeta $position de $total, columna $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Moguda a $column, posició $position de $total';
  @override
  String get kanbanMoveTo => 'Mou a…';
  @override
  String get kanbanLongPressHint => 'Mantén premuda una targeta per moure-la';
  @override
  String get kanbanEmptyColumn => 'No hi ha targetes en aquesta columna';
  @override
  String get kanbanEditCard => 'Edita la targeta';
  @override
  String get kanbanSetLimit => 'Defineix un límit de fitxes…';
  @override
  String get kanbanClearLimit => 'Elimina el límit';
  @override
  String get kanbanLimitHint => 'Màxim de fitxes a la columna';
  @override
  String get kanbanCollapseColumn => 'Replega la columna';
  @override
  String get kanbanExpandColumn => 'Desplega la columna';
  @override
  String get kanbanUnsorted => 'Sense columna';
  @override
  String get kanbanQueryNoColumns =>
      'Afegiu una llista columns: al frontmatter per definir les columnes '
      'del tauler.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Encara no hi ha cap nota amb l’etiqueta #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Obre $path';
  @override
  String get tasksForNoteTitle => "Tasques d'aquesta nota";
  @override
  String get tasksForNoteEmpty => 'Cap tasca enllaça amb aquesta nota';
  @override
  String get tasksForNoteNew => 'Tasca nova';
  @override
  String get tasksForNoteNewHere => 'Tasca nova per a aquesta nota';
  @override
  String get moveToTasks => 'Mou a tasques';
  @override
  String get moveToTasksConfirm => 'Mou';
  @override
  String get movedToTasksOne => "S'ha mogut a tasques";
  @override
  String movedToTasks(int n) => "S'han mogut $n a tasques";
  @override
  String get moveToTasksHasSubItems => 'Té subelements — mou-los primer';
  @override
  String get moveToTasksNeedsItem => 'Posa el cursor en un element amb casella';
  @override
  String get moveToTasksSubtitle =>
      'Converteix els elements amb casella en tasques i els treu de la nota';
  @override
  String get todoBlockTitle => 'Tasques';
  @override
  String get todoBlockLinkedHere => 'enllaçades aquí';
  @override
  String todoBlockLinkedTo(String note) => 'enllaçades a $note';
  @override
  String todoBlockProject(String name) => 'projecte $name';
  @override
  String todoBlockContext(String name) => 'context $name';
  @override
  String todoBlockTag(String name) => 'etiqueta $name';
  @override
  String viewNot(String what) => 'no $what';
  @override
  String viewWith(String what) => 'amb $what';
  @override
  String viewWithout(String what) => 'sense $what';
  @override
  String get todoBlockDueOverdue => 'endarrerides';
  @override
  String get todoBlockDueToday => 'venç avui';
  @override
  String todoBlockDueWithin(int days) => 'venç en els propers $days dies';
  @override
  String todoBlockDueOn(String date) => 'venç $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'venç de $from a $to';
  @override
  String todoBlockPriority(String range) => 'prioritat $range';
  @override
  String get todoBlockDoneOnly => 'fetes';
  @override
  String get todoBlockOpenAndDone => 'obertes i fetes';
  @override
  String get todoBlockSortPriority => 'per prioritat';
  @override
  String get todoBlockSortFile => 'en l’ordre del fitxer';
  @override
  String todoBlockUnknownKey(String key) => 'Clau desconeguda $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Clau desconeguda $key — volíeu dir $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'No es pot llegir “$value” per a $key. S’espera: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key necessita un valor';
  @override
  String get todoBlockNoColon => 'S’espera “clau: valor”';
  @override
  String todoBlockRepeatedKey(String key) => '$key està indicada dues vegades';
  @override
  String todoBlockLine(int n) => 'Línia $n del bloc';
  @override
  String todoBlockNoNote(String name) => 'Cap nota coincideix amb $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Diverses notes coincideixen amb $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'cada dia' : 'cada $n dies';
  @override
  String recurWeeks(int n) => n == 1 ? 'cada setmana' : 'cada $n setmanes';
  @override
  String recurMonths(int n) => n == 1 ? 'cada mes' : 'cada $n mesos';
  @override
  String recurYears(int n) => n == 1 ? 'cada any' : 'cada $n anys';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'cada dia laborable' : 'cada $n dies laborables';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1r', '2n', '3r', '4t', 'últim'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, des del venciment';
  @override
  String get todoRepeat => 'Repeteix';
  @override
  String get todoRepeatNever => 'Mai';
  @override
  String get todoRepeatCustom => 'Personalitzat…';
  @override
  String get recurEvery => 'Cada';
  @override
  String get recurUnitDays => 'Dies';
  @override
  String get recurUnitWeeks => 'Setmanes';
  @override
  String get recurUnitMonths => 'Mesos';
  @override
  String get recurUnitYears => 'Anys';
  @override
  String get recurFromDueDate => 'Des del venciment';
  @override
  String get recurFromCompletion => 'Des de la finalització';

  @override
  String get settingsSectionDictionaries => 'Diccionaris';

  @override
  String get dictionariesIntro =>
      'Els significats es busquen en diccionaris guardats en aquest '
      'dispositiu, un per llengua. Una cerca no va mai a la xarxa.';

  @override
  String get dictionariesInstalled => 'Instal·lats';

  @override
  String get dictionariesDownload => 'Baixa un diccionari';

  @override
  String get dictionariesSearchHint => 'Cerca una llengua';

  @override
  String get dictionariesNoneInstalled =>
      'Encara no hi ha cap diccionari instal·lat.';

  @override
  String get dictionariesUnavailable =>
      'Encara no hi ha diccionaris per baixar.';

  @override
  String get dictionariesNoMatch => 'Cap llengua coincideix amb la cerca.';

  @override
  String get dictionariesAllInstalled =>
      'Tots els diccionaris disponibles estan instal·lats.';

  @override
  String dictionaryDefinitions(String language) => 'Definicions: $language';

  @override
  String dictionaryServes(String languages) => 'Per a $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Vols suprimir el diccionari de $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Allibera $size. Podràs tornar-lo a baixar.';

  @override
  String get dictionaryUnpacking => 'Descomprimint…';

  @override
  String dictionaryIndexing(int percent) => "Creant l'índex… $percent %";

  @override
  String dictionaryUnusable(String reason) => 'No es pot fer servir: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      "No s'ha pogut suprimir el diccionari de $language: $reason";

  @override
  String get dictionaryPdfLanguageTitle => "Llengua d'un PDF";

  @override
  String get dictionaryPdfLanguageNote =>
      "Un PDF no diu en quina llengua està: s'utilitza la primera llengua "
      "d'ortografia de la biblioteca fins que la canviïs al panell de "
      "significats. L'elecció es guarda per a aquest fitxer.";

  @override
  String get dictionaryNotice =>
      "Els diccionaris són a la carpeta de dades de l'app, no a la "
      "biblioteca: no se sincronitzen i no són notes. L'índex d'un "
      'diccionari es reconstrueix sol si se suprimeix.';

  @override
  String get dictionaryLicense =>
      'Textos del Wiktionary, CC BY-SA 4.0 i GFDL, extrets amb wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      "No s'ha pogut crear l'índex: $reason";

  // Look up (#1383).
  @override
  String get lookUpAction => 'Significat';

  @override
  String get lookUpSelectWord =>
      'Selecciona una paraula per veure’n el significat';

  @override
  String get lookUpCopy => 'Copia la definició';

  @override
  String get lookUpAnnotate => 'Anota amb la definició';

  @override
  String get lookUpLanguageTitle => 'Cerca en';

  @override
  String get lookUpBack => 'Torna a la cerca anterior';

  @override
  String lookUpFromForm(String form) => 'De «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) => 'De «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags de «$lemma»';

  @override
  String lookUpFormOfPlain(String lemma) => 'Forma de «$lemma»';

  @override
  String get lookUpForms => 'Formes';

  @override
  String lookUpAlsoSpelled(String spelling) => "També s'escriu «$spelling»";

  @override
  String get lookUpDefinitionEnglish => 'Definició en anglès';

  @override
  String get lookUpDidYouMean => 'Potser volies dir';

  @override
  String get lookUpNearby => 'Entrades properes';

  @override
  String lookUpNoDefinition(String language) => '$language · sense definició';

  @override
  String lookUpNotFound(String language) =>
      'Diccionari: $language — no hi ha cap entrada per a això, ni cap forma '
      'de la qual derivar-la.';

  @override
  String lookUpNoPack(String language) =>
      'En aquest dispositiu no hi ha cap diccionari: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Baixa: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'o canvia la llengua';

  @override
  String lookUpNoPackOffered(String language) =>
      'Diccionari: $language — encara no hi ha cap versió per baixar.';

  @override
  String lookUpUnavailable(String language) =>
      'Diccionari: $language — no es pot utilitzar.';

  @override
  String get lookUpOpenSettings => 'Obre els diccionaris a Configuració';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'nom',
    'name': 'nom propi',
    'verb': 'verb',
    'adj': 'adjectiu',
    'adv': 'adverbi',
    'pron': 'pronom',
    'det': 'determinant',
    'prep': 'preposició',
    'postp': 'postposició',
    'conj': 'conjunció',
    'intj': 'interjecció',
    'num': 'numeral',
    'article': 'article',
    'particle': 'partícula',
    'prefix': 'prefix',
    'suffix': 'sufix',
    'phrase': 'locució',
    'proverb': 'proverbi',
    'abbrev': 'abreviatura',
    'contraction': 'contracció',
    'masculine': 'masculí',
    'feminine': 'femení',
    'neuter': 'neutre',
    'common': 'gènere comú',
    'singular': 'singular',
    'plural': 'plural',
    'dual': 'dual',
    'first-person': 'primera persona',
    'second-person': 'segona persona',
    'third-person': 'tercera persona',
    'present': 'present',
    'past': 'passat',
    'future': 'futur',
    'imperfect': 'imperfet',
    'preterite': 'pretèrit',
    'participle': 'participi',
    'infinitive': 'infinitiu',
    'gerund': 'gerundi',
    'indicative': 'indicatiu',
    'subjunctive': 'subjuntiu',
    'conditional': 'condicional',
    'imperative': 'imperatiu',
    'comparative': 'comparatiu',
    'superlative': 'superlatiu',
    'diminutive': 'diminutiu',
    'nominative': 'nominatiu',
    'accusative': 'acusatiu',
    'genitive': 'genitiu',
    'dative': 'datiu',
    'definite': 'definit',
    'indefinite': 'indefinit',
    'active': 'actiu',
    'passive': 'passiu',
    'alternative': 'forma alternativa',
  };

  @override
  String get shortcutReaderSection => 'Lectura de llibres i PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nou diagrama de flux';
  @override
  String get diagramBuilderTitleSequence => 'Nou diagrama de seqüència';
  @override
  String get diagramBuilderTitlePie => 'Nou gràfic circular';
  @override
  String get diagramBuilderTitleMindMap => 'Nou mapa mental';
  @override
  String get diagramBuilderEditTitleMindMap => 'Edició del mapa mental';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mapa mental. Temes: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Afegeix un tema sota d’aquest';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Afegeix un tema al costat d’aquest';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Vols esborrar aquest tema?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'En esborrar-lo, també s’esborren els temes que té a sota: $count.';
  @override
  String get diagramBuilderShapePlain => 'Sense contorn';
  @override
  String get diagramBuilderShapeCloud => 'Núvol';
  @override
  String get diagramBuilderShapeBang => 'Esclat';
  @override
  String get diagramBuilderTitleGantt => 'Nou diagrama de Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Edició del diagrama de Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Diagrama de Gantt. Tasques: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Afegeix una tasca per veure el diagrama.';
  @override
  String get diagramBuilderAddTask => 'Tasca';
  @override
  String get diagramBuilderAddTaskAfter =>
      'Afegeix una tasca després d’aquesta';
  @override
  String get diagramBuilderTaskStarts => 'Comença';
  @override
  String get diagramBuilderTaskEnds => 'Acaba';
  @override
  String get diagramBuilderTaskPrevious => 'Quan acaba l’anterior';
  @override
  String get diagramBuilderTaskOnDate => 'En una data';
  @override
  String diagramBuilderTaskUntil(String name) => 'Fins que comenci: $name';
  @override
  String get diagramBuilderTaskLasts => 'Dura';
  @override
  String get diagramBuilderTaskHours => 'Hores';
  @override
  String get diagramBuilderTaskMinutes => 'Minuts';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Escriu-la com a $format';
  @override
  String get diagramBuilderTaskProgress => 'Progrés';
  @override
  String get diagramBuilderTaskPlanned => 'Planificada';
  @override
  String get diagramBuilderTaskActive => 'En curs';
  @override
  String get diagramBuilderTaskDone => 'Feta';
  @override
  String get diagramBuilderTaskCritical => 'Crítica';
  @override
  String get diagramBuilderTaskMilestone => 'Fita';
  @override
  String get diagramBuilderDaysOff => 'Dies lliures';
  @override
  String get diagramBuilderDayOff => 'Data';
  @override
  String get diagramBuilderAxisFormat => 'Dates de l’eix';
  @override
  String get diagramBuilderTitleTimeline => 'Nova cronologia';
  @override
  String get diagramBuilderEditTitleTimeline => 'Edició de la cronologia';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Cronologia. Períodes: $periods. Esdeveniments: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Afegeix un període per veure la cronologia.';
  @override
  String get diagramBuilderAddPeriod => 'Període';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Vols esborrar aquest període?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'En esborrar-lo, també s’esborren els seus esdeveniments: $count.';
  @override
  String get diagramBuilderTitleState => 'Nou diagrama d’estats';
  @override
  String get diagramBuilderEditTitleState => 'Edició del diagrama d’estats';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagrama d’estats. Estats: $states. Fletxes: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Afegeix un estat per veure el diagrama.';
  @override
  String diagramBuilderStatesTab(int count) => 'Estats $count';
  @override
  String get diagramBuilderAddState => 'Estat';
  @override
  String get diagramBuilderAddStateAfter => 'Afegeix un estat després d’aquest';
  @override
  String get diagramBuilderAddStateBeside =>
      'Afegeix un estat al costat d’aquest';
  @override
  String get diagramBuilderShapeStart => 'Inici';
  @override
  String get diagramBuilderShapeEnd => 'Final';
  @override
  String get diagramBuilderShapeFork => 'Bifurcació o unió';
  @override
  String get diagramBuilderNoStates =>
      'Encara no hi ha cap estat. Afegeix-ne un a sota.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Encara no hi ha cap fletxa. Uneix dos estats amb Fletxa.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Vols esborrar aquest estat?';
  @override
  String diagramBuilderGroupStates(int count) => 'Estats que conté: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Encara no hi ha cap grup. Un grup és un estat que en conté d’altres.';
  @override
  String diagramBuilderNoteOn(String name) => 'Nota sobre: $name';
  @override
  String get diagramBuilderClose => 'Tanca';
  @override
  String get diagramBuilderInsert => 'Insereix';
  @override
  String get diagramBuilderDiscardTitle => 'Vols descartar aquest diagrama?';
  @override
  String get diagramBuilderDiscardBody =>
      'El que has fet aquí encara no és a la nota.';
  @override
  String get diagramBuilderDiscard => 'Descarta';
  @override
  String get diagramBuilderKeepEditing => 'Continua editant';
  @override
  String get diagramBuilderPreviewCaption =>
      'Dibuixat per Niman, tal com es veurà a la nota';
  @override
  String get diagramBuilderMermaidText => 'Text Mermaid';
  @override
  String get diagramBuilderFit => 'Ajusta a la vista';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Diagrama de flux. Passos: $steps. Fletxes: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagrama de seqüència. Participants: $participants. Missatges i notes: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Gràfic circular. Porcions: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Afegeix un pas per veure el diagrama de flux.';
  @override
  String get diagramBuilderEmptySequence =>
      'Afegeix un participant per veure el diagrama.';
  @override
  String get diagramBuilderEmptyPie =>
      'Afegeix una porció amb un valor superior a zero per veure el gràfic.';
  @override
  String get diagramBuilderCannotDraw => 'Això encara no es pot dibuixar.';
  @override
  String get diagramBuilderMore => 'Més accions';
  @override
  String get diagramBuilderDragHandle => 'Arrossega per reordenar';
  @override
  String get diagramBuilderLabel => 'Etiqueta';
  @override
  String get diagramBuilderText => 'Text';
  @override
  String get diagramBuilderFrom => 'Origen';
  @override
  String get diagramBuilderTo => 'Destí';
  @override
  String get diagramBuilderTitle => 'Títol';
  @override
  String get diagramBuilderShowValues => 'Mostra els valors';
  @override
  String get diagramBuilderSlices => 'Porcions';
  @override
  String diagramBuilderTotal(String total) => '$total en total';
  @override
  String get diagramBuilderAddSlice => 'Porció';
  @override
  String get diagramBuilderValue => 'Valor';
  @override
  String get diagramBuilderValueDown => 'Redueix el valor';
  @override
  String get diagramBuilderValueUp => 'Augmenta el valor';
  @override
  String get diagramBuilderValueInvalid =>
      'Introdueix un nombre superior a zero';
  @override
  String get diagramBuilderDirection => 'Direcció';
  @override
  String get diagramBuilderDirectionDown => 'Avall';
  @override
  String get diagramBuilderDirectionRight => 'Dreta';
  @override
  String get diagramBuilderDirectionUp => 'Amunt';
  @override
  String get diagramBuilderDirectionLeft => 'Esquerra';
  @override
  String diagramBuilderStepsTab(int count) => 'Passos $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Fletxes $count';
  @override
  String get diagramBuilderAddStep => 'Pas';
  @override
  String get diagramBuilderAddChoice => 'Decisió';
  @override
  String get diagramBuilderAddArrow => 'Fletxa';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Caixa';
  @override
  String get diagramBuilderShapeRounded => 'Caixa arrodonida';
  @override
  String get diagramBuilderShapePill => 'Píndola';
  @override
  String get diagramBuilderShapeChoice => 'Decisió';
  @override
  String get diagramBuilderShapeCircle => 'Cercle';
  @override
  String get diagramBuilderNoSteps =>
      'Encara no hi ha cap pas. Afegeix-ne un a sota.';
  @override
  String get diagramBuilderNoArrows =>
      'Encara no hi ha cap fletxa. Uneix dos passos amb Fletxa.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Vols esborrar aquest pas?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'En esborrar-lo, també s’esborren les fletxes que el toquen: $arrows.';
  @override
  String get diagramBuilderEdit => 'Edita';
  @override
  String get diagramBuilderNewArrow => 'Fletxa nova';
  @override
  String get diagramBuilderEditArrow => 'Edita la fletxa';
  @override
  String get diagramBuilderSwap => 'Intercanvia origen i destí';
  @override
  String get diagramBuilderLine => 'Línia';
  @override
  String get diagramBuilderLineSolid => 'Contínua';
  @override
  String get diagramBuilderLineDotted => 'Puntejada';
  @override
  String get diagramBuilderLineThick => 'Gruixuda';
  @override
  String get diagramBuilderLineHidden => 'Oculta';
  @override
  String get diagramBuilderEnds => 'Extrems';
  @override
  String get diagramBuilderEndsArrow => 'Fletxa';
  @override
  String get diagramBuilderEndsBoth => 'En tots dos sentits';
  @override
  String get diagramBuilderEndsNone => 'Cap';
  @override
  String get diagramBuilderEndsCircle => 'Cercle';
  @override
  String get diagramBuilderEndsCross => 'Creu';
  @override
  String get diagramBuilderArrowAdd => 'Afegeix la fletxa';
  @override
  String get diagramBuilderArrowSave => 'Guarda';
  @override
  String get diagramBuilderAddAfter => 'Afegeix un pas després d’aquest';
  @override
  String get diagramBuilderAddBeside => 'Afegeix un pas al costat d’aquest';

  @override
  String get diagramBuilderDrawingTab => 'Dibuix';

  @override
  String get diagramBuilderListTab => 'Llista';

  @override
  String get diagramBuilderDragToConnect => 'Arrossega per connectar';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Afegeix un participant després d’aquest';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Cercle doble';
  @override
  String get diagramBuilderShapeSubroutine => 'Subprocés';
  @override
  String get diagramBuilderShapeDatabase => 'Base de dades';
  @override
  String get diagramBuilderShapeHexagon => 'Hexàgon';
  @override
  String get diagramBuilderShapeFlag => 'Bandera';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Paral·lelogram inclinat a la dreta';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paral·lelogram inclinat a l’esquerra';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapezi';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapezi invertit';
  @override
  String get diagramBuilderColour => 'Color';
  @override
  String get diagramBuilderColourNone => 'Cap';
  @override
  String get diagramBuilderColourGrey => 'Gris';
  @override
  String get diagramBuilderColourRed => 'Vermell';
  @override
  String get diagramBuilderColourOrange => 'Taronja';
  @override
  String get diagramBuilderColourYellow => 'Groc';
  @override
  String get diagramBuilderColourGreen => 'Verd';
  @override
  String get diagramBuilderColourTeal => 'Verd blavós';
  @override
  String get diagramBuilderColourBlue => 'Blau';
  @override
  String get diagramBuilderColourPurple => 'Lila';
  @override
  String get diagramBuilderColourOther => 'Altre…';
  @override
  String get diagramBuilderColourCustom => 'Personalitzat';
  @override
  String diagramBuilderColourClass(String name) => 'Classe: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grups $count';
  @override
  String get diagramBuilderGroup => 'Grup';
  @override
  String get diagramBuilderGroupNone => 'Cap grup';
  @override
  String get diagramBuilderGroupNew => 'Grup nou';
  @override
  String diagramBuilderGroupSteps(int count) => 'Passos que conté: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Encara no hi ha cap grup. Un grup és un marc amb títol al voltant '
      'd’uns quants passos.';
  @override
  String get diagramBuilderDirectionAsChart => 'Com el diagrama';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Vols treure aquest grup?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'El que conté es queda. També es treuen les fletxes que toquen el grup: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Vols suprimir algunes fletxes?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Una fletxa no pot tocar un grup buit ni unir un grup amb el que conté. '
      'Fletxes que se suprimiran: $arrows.';
  @override
  String get diagramBuilderKept => 'Es conserva tal com és';
  @override
  String diagramBuilderKeptAfter(String name) => 'Després de: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Al principi';
  @override
  String get diagramBuilderBlock => 'Bloc';
  @override
  String get diagramBuilderBlockAlt => 'Alternatives';
  @override
  String get diagramBuilderBlockOpt => 'Opcional';
  @override
  String get diagramBuilderBlockLoop => 'Bucle';
  @override
  String get diagramBuilderBlockPar => 'En paral·lel';
  @override
  String get diagramBuilderBlockCritical => 'Crític';
  @override
  String get diagramBuilderBlockBreak => 'Interrupció';
  @override
  String get diagramBuilderBlockRect => 'Fons de color';
  @override
  String get diagramBuilderBlockSection => 'Secció';
  @override
  String get diagramBuilderBlockAddSection => 'Afegeix una secció';
  @override
  String diagramBuilderBlockEnd(String block) => 'Final del bloc: $block';
  @override
  String get diagramBuilderBlockWrap => 'Posa en un bloc';
  @override
  String get diagramBuilderActivationStart => 'Passa a ser actiu';
  @override
  String get diagramBuilderActivationEnd => 'Ja no és actiu';
  @override
  String get diagramBuilderActivity => 'Activitat';
  @override
  String get diagramBuilderActivityNone => 'Cap canvi';
  @override
  String get diagramBuilderActivityReceiver => 'Qui rep passa a ser actiu';
  @override
  String get diagramBuilderActivitySender => 'Qui envia ja no és actiu';
  @override
  String get diagramBuilderActivityStray =>
      'Aquí no era actiu, i per això altres aplicacions amb Mermaid rebutgen '
      'aquest diagrama.';
  @override
  String get diagramBuilderNumbering => 'Números dels missatges';
  @override
  String get diagramBuilderNumberingOn => 'Visibles des d’aquí';
  @override
  String get diagramBuilderNumberingOff => 'Ocults des d’aquí';
  @override
  String get diagramBuilderNumberingStart => 'Primer número';
  @override
  String get diagramBuilderNumberingStep => 'Increment';
  @override
  String get diagramBuilderBox => 'Requadre';
  @override
  String get diagramBuilderBoxNone => 'Cap requadre';
  @override
  String get diagramBuilderBoxNew => 'Requadre nou';
  @override
  String get diagramBuilderParticipants => 'Qui hi participa';
  @override
  String get diagramBuilderParticipant => 'Participant';
  @override
  String get diagramBuilderActor => 'Actor';
  @override
  String get diagramBuilderName => 'Nom';
  @override
  String get diagramBuilderMoveLeft => 'Mou a l’esquerra';
  @override
  String get diagramBuilderMoveRight => 'Mou a la dreta';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Vols treure aquest participant?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'En treure’l, també es treuen els missatges i les notes que el nomenen: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Treu';
  @override
  String get diagramBuilderMessages => 'Missatges, per ordre';
  @override
  String get diagramBuilderNoMessages => 'Encara no hi ha cap missatge.';
  @override
  String get diagramBuilderAddMessage => 'Missatge';
  @override
  String get diagramBuilderAddNote => 'Nota';
  @override
  String get diagramBuilderReply => 'Resposta';
  @override
  String get diagramBuilderMessageKind => 'Estil de la fletxa';
  @override
  String get diagramBuilderMsgRequest => 'Petició';
  @override
  String get diagramBuilderMsgLine => 'Línia';
  @override
  String get diagramBuilderMsgDashedLine => 'Línia discontínua';
  @override
  String get diagramBuilderMsgCross => 'Creu';
  @override
  String get diagramBuilderMsgDashedCross => 'Creu discontínua';
  @override
  String get diagramBuilderMsgAsync => 'Asíncron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asíncron discontinu';
  @override
  String get diagramBuilderNotePlacement => 'On';
  @override
  String get diagramBuilderNoteLeft => 'A l’esquerra de';
  @override
  String get diagramBuilderNoteRight => 'A la dreta de';
  @override
  String get diagramBuilderNoteOver => 'Sobre';
  @override
  String get diagramBuilderNoteAcross => 'Fins a';
  @override
  String get diagramBuilderNoteAcrossNone => 'Només un';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Edició del diagrama de flux';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Edició del diagrama de seqüència';
  @override
  String get diagramBuilderEditTitlePie => 'Edició del gràfic circular';
  @override
  String get diagramBuilderSave => 'Guarda';
  @override
  String get diagramEdit => 'Edita el diagrama';
  @override
  String get diagramEditAsText => 'Edita com a text';
  @override
  String get diagramSaveImage => 'Desa com a imatge';
  @override
  String get diagramRefusedTitle => 'Aquest diagrama no es pot editar aquí';
  @override
  String diagramRefusedLine(int line, String reason) => 'Línia $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Aquest diagrama té massa files per editar-lo còmodament aquí. Edita’l '
      'com a text.';
  @override
  String get diagramRefusedNested =>
      'Aquest diagrama és dins d’una cita o d’una llista, on l’editor no hi '
      'pot arribar. Edita’l com a text.';
  @override
  String get diagramChangedTitle => 'El diagrama ha canviat';
  @override
  String get diagramChangedBody =>
      'El diagrama de la nota no és el que has obert: s’ha canviat '
      'mentrestant. Guardar-lo sobreescriuria aquest canvi.';
  @override
  String get diagramChangedAddBelow => 'Afegeix a sota com a diagrama nou';
  @override
  String get diagramIssueComment =>
      'Té un comentari (una línia que comença per %%).';
  @override
  String get diagramIssueDirective => 'Té una directiva %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Té un bloc de front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Té una línia d’estil que l’editor no pot relacionar amb el que formata '
      '(class o linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Té un subgraph que l’editor no pot conservar: un amb un nom ja usat, '
      'un de buit amb una fletxa que hi va o una direcció fora de qualsevol '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'Té un else, and, option o end que no correspon al seu bloc.';
  @override
  String get diagramIssueGroup =>
      'Té un box buit o que conté altres coses a més de participants l’un al '
      'costat de l’altre.';
  @override
  String get diagramIssueLifeline =>
      'Un participant es crea o es destrueix pel camí (create o destroy).';
  @override
  String get diagramIssueMetadata =>
      'Té text d’accessibilitat que l’editor no conserva.';
  @override
  String get diagramIssueEdge =>
      'Una fletxa està escrita en un estil que l’editor no ofereix.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Alguna cosa està definida dues vegades, de dues maneres diferents.';
  @override
  String get diagramIssueMessageArrow =>
      'Un missatge fa servir una fletxa que l’editor no ofereix.';
  @override
  String get diagramIssueNotePlacement =>
      'Una nota és sobre participants d’una manera que l’editor no ofereix.';
  @override
  String get diagramIssueIdentifier =>
      'Un identificador no es pot conservar tal com és.';
  @override
  String get diagramIssueValue =>
      'Una porció té un valor que no és superior a zero.';
  @override
  String get diagramIssueUnknownStatement =>
      'L’editor no coneix aquesta instrucció.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid no pot llegir aquesta línia.';
  @override
  String get diagramIssueWrongKind =>
      'L’editor no té cap formulari per a aquest tipus de diagrama.';
  @override
  String get diagramIssueNotEquivalent =>
      'L’editor no ha pogut tornar a escriure aquest diagrama exactament com '
      'està dibuixat.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Cal el cursor en un diagrama circular, un diagrama de flux o un '
      'diagrama de seqüència';
  @override
  String get commandNeedReadsAloud =>
      'Cal un dispositiu que pugui llegir en veu alta';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Pàgina $page de $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Pàgines $first–$last de $pages · $percent %';
  @override
  String get comicLookTitle => 'Aspecte dels còmics';
  @override
  String get comicMoreTooltip => 'Més per a aquest còmic';
  @override
  String get comicProgressHint => 'Toqueu o arrossegueu per anar a una pàgina';
  @override
  String get comicAppliesTo => "S'aplica a";
  @override
  String get comicScopeThis => 'Aquest còmic';
  @override
  String get comicScopeLibrary => "Tots els còmics d'aquesta biblioteca";
  @override
  String get comicScopeDevice => 'Tots els còmics oberts des de fora';
  @override
  String comicScopeThisHint(String name) =>
      '$name: aquestes opcions només valen aquí.';
  @override
  String get comicScopeLibraryHint =>
      "El punt de partida de cada còmic d'aquesta biblioteca.";
  @override
  String get comicScopeDeviceHint =>
      "El punt de partida de cada còmic obert des de fora d'una biblioteca, en "
      'aquest dispositiu.';
  @override
  String get comicModeTitle => 'Lectura';
  @override
  String get comicModePages => 'Una pàgina cada cop';
  @override
  String get comicModeStream => 'Flux continu';
  @override
  String get comicWidthTitle => 'Amplada de les pàgines';
  @override
  String get comicWidthAutomatic => 'Automàtica';
  @override
  String get comicWidthCustom => 'Personalitzada';
  @override
  String get comicWidthWindow => 'Tota la finestra';
  @override
  String get comicWidthHint =>
      'En una pantalla més estreta, les pàgines l’omplen.';
  @override
  String get comicAxisTitle => 'Les pàgines passen';
  @override
  String get comicAxisHorizontal => 'Horitzontalment';
  @override
  String get comicAxisVertical => 'Verticalment';
  @override
  String get comicDirectionTitle => 'Direcció';
  @override
  String get comicDirectionLtr => "D'esquerra a dreta";
  @override
  String get comicDirectionRtl => 'De dreta a esquerra';
  @override
  String get comicSpreadsTitle => 'Pàgines dobles';
  @override
  String get comicSpreadsNever => 'Mai';
  @override
  String get comicSpreadsWide => 'En pantalla ampla';
  @override
  String get comicSpreadsAlways => 'Sempre';
  @override
  String get comicCoverAloneTitle => 'La coberta sola';
  @override
  String get comicCoverAloneHint =>
      'Desplaça les parelles una pàgina, si les pàgines dobles no quadren.';
  @override
  String get comicRecognisedManga => 'Reconegut com a manga pel seu ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Reconegut com a webtoon';
  @override
  String get comicRecognisedStrips => 'Les seves pàgines són tires llargues';
  @override
  String get comicUseLibraryLook => "Usa l'aspecte de la biblioteca";
  @override
  String get comicUseDeviceLook =>
      "Usa l'aspecte dels còmics oberts des de fora";
  @override
  String get comicLookSubtitle => 'Pàgines o flux, direcció, tema';
  @override
  String comicPageLabel(int page) => 'Pàgina $page';
  @override
  String get comicCopyAreaLink => "Copia l'enllaç a aquesta àrea";
  @override
  String get annotationPictureHint =>
      'La imatge va a la nota, desada a la carpeta '
      "d'adjunts, amb l'enllaç de tornada aquí.";
  @override
  String get annotationPictureFailed =>
      "No s'ha pogut crear cap imatge per a aquesta anotació.";

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Catàlegs';
  @override
  String get shelfYourLibrary => 'la teva biblioteca';
  @override
  String get featureOffCatalogs =>
      'Desactivat: només els llibres de la biblioteca';
  @override
  String get shelfAddCatalog => 'Afegeix un catàleg';
  @override
  String get shelfNoCatalogs =>
      'Encara no hi ha cap catàleg. Afegiu-ne un per explorar-ne els llibres.';
  @override
  String get catalogEdit => 'Edita';
  @override
  String get catalogEditTitle => 'Edició del catàleg';
  @override
  String get catalogRemove => 'Suprimeix';
  @override
  String catalogRemoveTitle(String name) => 'Voleu suprimir «$name»?';
  @override
  String get catalogRemoveBody =>
      'El catàleg se suprimeix de la biblioteca a tots els dispositius, i la '
      "contrasenya, d'aquest. Els llibres ja baixats es queden.";
  @override
  String get catalogAddressLabel => 'Adreça del catàleg';
  @override
  String get catalogName => 'Nom';
  @override
  String get catalogPasswordNote =>
      "La contrasenya es queda en aquest dispositiu, a l'emmagatzematge segur "
      "del sistema. El nom, l'adreça i l'usuari del catàleg viatgen amb la "
      'biblioteca: els altres dispositius només en demanen la contrasenya.';
  @override
  String get catalogTry => 'Prova';
  @override
  String get catalogAdd => 'Afegeix';
  @override
  String get catalogPlainWarning =>
      "L'adreça és http://: la contrasenya i els llibres viatgen sense "
      'xifrar. No hi ha problema en una xarxa domèstica o amb una VPN.';
  @override
  String catalogFound(String title) => 'Catàleg OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Catàleg OPDS «$title». Demana usuari i contrasenya.';
  @override
  String get catalogNeedsCredentials =>
      'El catàleg demana usuari i contrasenya.';
  @override
  String get catalogCredentialsRefused =>
      'El catàleg no ha acceptat aquest usuari i contrasenya.';
  @override
  String get catalogNotOpds =>
      'Aquesta adreça respon, però no amb un catàleg OPDS.';
  @override
  String get catalogNotFound => 'No hi ha res en aquesta adreça.';
  @override
  String get catalogUnreachable => "No s'ha pogut accedir al catàleg.";
  @override
  String get catalogAddressEmpty => "Escriviu l'adreça del catàleg.";
  @override
  String get catalogAddressScheme =>
      "L'adreça ha de començar per http:// o https://.";
  @override
  String get catalogAddressCredentials =>
      "No poseu l'usuari ni la contrasenya a l'adreça: tenen els seus propis "
      'camps.';
  @override
  String get catalogAddressInvalid => 'Això no és una adreça web.';
  @override
  String catalogPasswordTitle(String name) => 'Contrasenya de «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'Aquest dispositiu encara no té contrasenya per a $user. Es quedarà '
      "aquí, a l'emmagatzematge segur del sistema.";
  @override
  String get catalogEnterPassword => 'Introdueix la contrasenya';
  @override
  String get catalogBack => 'Enrere';
  @override
  String get catalogSearchHint => 'Cerca al catàleg';
  @override
  String get catalogEmpty => 'Aquí no hi ha res.';
  @override
  String get catalogMoreFailed => "No s'ha pogut carregar la pàgina següent.";
  @override
  String get catalogStateDrm => 'Protegit amb DRM: Niman no el pot obrir';
  @override
  String get catalogStateNoFormat => 'Cap format que Niman pugui obrir';
  @override
  String catalogDownloading(String percent) => 'Baixant $percent%';
  @override
  String get catalogDownloadingUnknown => 'Baixant…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => "no s'obre a Niman";
  @override
  String catalogFromCatalog(String name) => 'Del catàleg $name';
  @override
  String get catalogDownloadIntoLibrary => 'Baixa a la biblioteca';
  @override
  String get tabShelf => 'Llibres';
  @override
  String get shelfInLibrary => 'A la biblioteca';
  @override
  String shelfFromCatalog(String name) => 'de $name';
  @override
  String get shelfFromACatalog => "d'un catàleg";
  @override
  String get shelfReading => 'Llegint';
  @override
  String get shelfAll => 'Tots';
  @override
  String get shelfFound => 'Trobats';
  @override
  String get shelfUnread => 'No llegits';
  @override
  String get shelfRead => 'Llegits';
  @override
  String get shelfComics => 'Còmics';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Estat de lectura';
  @override
  String get shelfRating => 'Valoració';
  @override
  String get shelfRatingAny => 'Qualsevol valoració';
  @override
  String get shelfRated => 'Valorats';
  @override
  String get shelfUnrated => 'Sense valoració';
  @override
  String shelfStarsAtLeast(int stars) => '$stars estrelles o més';
  @override
  String shelfStars(int stars) => '$stars de 5 estrelles';

  @override
  String shelfChapters(int count) => '$count cap.';
  @override
  String get shelfWithReview => 'Amb ressenya';
  @override
  String get shelfWithHighlights => 'Amb ressaltats';
  @override
  String get shelfOrigin => 'Origen';
  @override
  String get shelfOriginAny => 'Qualsevol origen';
  @override
  String get shelfInFolderOnly => 'Només a la carpeta';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Qualsevol autor';
  @override
  String get shelfSeries => 'Sèrie';
  @override
  String get shelfSeriesAny => 'Qualsevol sèrie';
  @override
  String get shelfFindName => 'Cerca un nom';
  @override
  String get shelfYourRating => 'La teva valoració';
  @override
  String get shelfRatingHint =>
      "Torna a tocar l'estrella triada per treure la valoració";
  @override
  String get shelfReview => 'Ressenya';
  @override
  String get shelfReviewHint => "Què n'has pensat?";
  @override
  String get shelfReviewWhere =>
      "Es desa al principi de la nota d'anotacions del llibre";
  @override
  String shelfReadOn(String date) => 'Llegit el $date';
  @override
  String get shelfMarkRead => 'Marca com a llegit';
  @override
  String get shelfMarkUnread => 'Marca com a no llegit';
  @override
  String get shelfReadAgain => 'Torna a llegir des del principi';
  @override
  String get shelfBookDetails => 'Fitxa del llibre';
  @override
  String get shelfVerdictFailed => "No s'ha pogut escriure la nota del llibre";
  @override
  String get shelfSaveCopy => 'Desa una còpia…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Ha fallat per a $failed de $total llibres';
  @override
  String get shelfTrashOff =>
      'La paperera està desactivada: un llibre eliminat aquí no es podria '
      'recuperar';
  @override
  String get shelfOpenPlace => 'Obre el lloc';
  @override
  String get shelfSearch => 'Cerca entre els llibres';
  @override
  String get shelfSearchHint => 'Títol o autor';
  @override
  String get shelfSort => 'Ordena per';
  @override
  String get shelfSortLastRead => 'Última lectura';
  @override
  String get shelfSortUnread => 'Primer els no llegits';
  @override
  String get shelfSortTitle => 'Títol';
  @override
  String get shelfSortAdded => "Data d'addició";
  @override
  String get shelfSortChapters => 'Capítols';
  @override
  String get shelfFilters => 'Filtres';
  @override
  String get shelfClearFilters => 'Treu els filtres';
  @override
  String get shelfNoBooks =>
      'Encara no hi ha cap llibre. Aquí apareixen els EPUB, els PDF i els '
      'còmics de la biblioteca.';
  @override
  String get shelfNoMatch => 'Cap llibre coincideix amb aquests filtres.';
  @override
  String get shelfLoadFailed => "No s'han pogut llegir els llibres.";
  @override
  String get catalogStorageFull => 'No queda espai en aquest dispositiu.';
  @override
  String get catalogStorageFailed =>
      'No es pot escriure a la carpeta de la biblioteca.';
  @override
  String get catalogDownloadNotBook => 'El catàleg no ha enviat cap llibre.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      "«$title» no s'ha baixat. $reason";
  @override
  String get booksFolderDefault => 'Llibres';
  @override
  String get unknownAuthorFolder => 'Autor desconegut';
  @override
  String get catalogDownloadFolderTitle => 'Carpeta de les baixades';
  @override
  String get catalogDownloadFolderHint =>
      'Els llibres hi van, una carpeta per autor.';
  @override
  String get catalogReadOnline => 'Llegeix en línia';
  @override
  String get catalogPageNotPicture => 'El catàleg no ha enviat cap imatge.';
  @override
  String get catalogPagesNotListed =>
      "El catàleg no ha enviat la llista de pàgines d'aquest còmic.";
  @override
  String get catalogPublicTitle => 'Catàlegs públics';
  @override
  String get catalogPublicAdded => 'Afegit';
  @override
  String get catalogPublicGutenberg =>
      'Llibres gratuïts de domini públic, en molts idiomes';
  @override
  String get catalogPublicTextos =>
      'Clàssics gratuïts de la literatura en castellà';
  @override
  String get catalogPublicWolneLektury =>
      'Literatura polonesa gratuïta i lectures escolars';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Com';
  @override
  String get convertWhere => 'On';
  @override
  String get convertHowBooks => 'Com, per als llibres';
  @override
  String get convertHowFile => 'Un fitxer per nota';
  @override
  String get convertHowFileDetail => 'Les subcarpetes es mantenen';
  @override
  String get convertHowBook => 'Un llibre';
  @override
  String get convertHowBookDetail => 'Cada nota és un capítol';
  @override
  String get convertHowZip => 'Tot en un sol zip';
  @override
  String get convertHowZipDetail => 'Un sol fitxer per enviar';
  @override
  String get convertHowOnePdf => 'Un sol PDF';
  @override
  String get convertHowOnePdfDetail =>
      "Cada nota en una pàgina nova, primer l'índex";
  @override
  String get convertReasonPdfTooLarge =>
      'Les notes són massa grans per a un sol PDF. Feu-ne un zip.';
  @override
  String get convertPerChapterBooks => 'Una carpeta per a cada llibre';
  @override
  String get convertWhereOutsideFiles =>
      'En una carpeta nova, en un lloc que triïs';
  @override
  String get convertWhereOutsideMixed =>
      'Només els fitxers de les notes; els llibres i les pàgines es '
      'converteixen en notes de la biblioteca';
  @override
  String convertWhereLibraryAt(String folder) =>
      'A $folder · toca per canviar-ho';
  @override
  String get convertWhereBeside => 'Al costat dels originals';
  @override
  String get convertWhereBesideDetail =>
      'Cada resultat al costat del seu fitxer';
  @override
  String convertLeftOut(String names) => 'Res a convertir, s’ha omès: $names';
  @override
  String convertKindNotes(int n) => 'Notes: $n';
  @override
  String convertKindBooks(int n) => 'Llibres: $n';
  @override
  String convertKindPages(int n) => 'Pàgines web: $n';
  @override
  String get convertOriginalsStay => 'Els originals es queden on són.';
  @override
  String get convertCounting => 'S’estan comptant les notes…';
  @override
  String get convertNoNotes => 'Aquí no hi ha cap nota per convertir.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'No s’ha pogut llegir el fitxer.';
  @override
  String get convertReasonPrint => 'No s’ha pogut imprimir la pàgina.';
  @override
  String get convertReasonOther => 'Alguna cosa ha fallat amb aquest fitxer.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Atura';
  @override
  String get convertStopping => 'S’està aturant…';
  @override
  String get convertPaused => 'En pausa mentre l’aplicació és en segon pla';
  @override
  String get convertPreparing => 'S’està preparant…';
  @override
  String get convertBusy => 'Ja hi ha una altra conversió en curs.';
  @override
  String get convertReportDone => 'Conversió acabada';
  @override
  String get convertReportProblems => 'Alguns fitxers no s’han convertit';
  @override
  String get convertReportStopped => 'Conversió aturada';
  @override
  String get convertReportNone => 'No s’ha convertit res';
  @override
  String convertReportConverted(int n) => 'Convertits: $n';
  @override
  String convertReportIn(String place) => 'A $place';
  @override
  String convertReportFailed(int n) => 'No convertits: $n';
  @override
  String convertReportNotReached(int n) => 'Sense processar: $n';
  @override
  String get convertReportDiskFull =>
      'El disc és ple, així que la resta no s’ha convertit.';
  @override
  String get convertReportNoEngine =>
      'La impressora de PDF ja no hi és, així que la resta no s’ha convertit.';
  @override
  String get convertClose => 'Tanca';
  @override
  String get convertNeedsLibrary =>
      'Obre una biblioteca per convertir fitxers.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'La conversió ha fallat: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Converteix…';
  @override
  String get convertLibraryCommand => 'Converteix la biblioteca…';
  @override
  String get convertBookCommand => 'Converteix un llibre…';
  @override
  String get convertPageCommand => 'Converteix una pàgina web…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Adjunts';
  @override
  String get attachmentsManage => 'Gestiona els adjunts';
  @override
  String get attachmentsManageSubtitle =>
      'Tots els fitxers de la biblioteca, amb la mida i les notes que els '
      'fan servir';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count fitxer, $size' : '$count fitxers, $size';
  @override
  String get attachmentsNone => 'Encara no hi ha cap adjunt';
  @override
  String get attachmentsImages => 'Imatges';
  @override
  String get attachmentsAudio => 'Àudio';
  @override
  String get attachmentsDocuments => 'Documents';
  @override
  String get attachmentsOther => 'Altres';
  @override
  String get attachmentsUnused => 'Sense ús';
  @override
  String get attachmentsDuplicates => 'Duplicats';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'En ús a $notes nota' : 'En ús a $notes notes';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes nota' : '$notes notes';
  @override
  String get attachmentNotUsed => 'Sense ús';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count fitxer sense ús, $size'
      : '$count fitxers sense ús, $size';
  @override
  String get attachmentsUnusedNone => 'Tots els fitxers es fan servir';
  @override
  String get attachmentsUnusedWait =>
      'Encara s’està llegint la biblioteca. Els fitxers sense ús apareixeran '
      'quan acabi.';
  @override
  String get attachmentsUnusedBooks =>
      'Els llibres, els PDF i els còmics no apareixen mai aquí.';
  @override
  String get attachmentNoUse => 'No s’ha trobat cap ús';
  @override
  String get attachmentsCheckFirst => 'Per comprovar';
  @override
  String get attachmentsCheckFirstHint =>
      'Cap enllaç no porta aquí, però una nota té el nom al text.';
  @override
  String attachmentNamedIn(String note) => 'Esmentat a $note';
  @override
  String get attachmentNamedInTrash => 'Esmentat en una nota de la paperera';
  @override
  String attachmentsTrashed(int count) => 'Moguts a la paperera: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Vols eliminar per sempre $count fitxer ($size)?'
      : 'Vols eliminar per sempre $count fitxers ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'La paperera està desactivada en aquesta biblioteca i no es podran '
      'recuperar. Les versions anteriors de les notes no es comproven: '
      'alguna encara els podria esmentar.';
  @override
  String attachmentsKept(int count) =>
      'Conservats, perquè alguna cosa els fa servir: $count';
  @override
  String get attachmentsNotSaved =>
      'No s’ha pogut desar una nota oberta i no s’ha mogut res.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grup, $size per recuperar'
      : '$groups grups, $size per recuperar';
  @override
  String get attachmentsDuplicatesHint =>
      'Els fitxers de la mateixa mida es llegeixen i es comparen.';
  @override
  String get attachmentsDuplicatesFind => 'Cerca duplicats';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Lectura de fitxers: $done de $total';
  @override
  String get attachmentsDuplicatesNone => 'Cap fitxer no està repetit';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count fitxers idèntics, $size cadascun';
  @override
  String get attachmentKeepOne => 'Conserva’n un';
  @override
  String get attachmentsKeepOneHint =>
      'Les notes que fan servir les altres còpies passen a la que conserves, '
      'i les còpies van a la paperera.';
  @override
  String get attachmentsStayTitle => 'Algunes còpies es queden';
  @override
  String get attachmentUsedElsewhere => 'En ús fora de les notes';
  @override
  String get attachmentNameUnsure => 'El seu nom no es pot cercar';
  @override
  String get attachmentsUnusedUnread =>
      'No s’han pogut llegir tots els fitxers i no es pot saber quins no es '
      'fan servir. No s’ha mogut res.';
  @override
  String attachmentFrees(String size) => 'Allibera $size';
  @override
  String get attachmentStayLink => 'No s’ha pogut canviar un enllaç al fitxer';
  @override
  String get attachmentStayNamed => 'Un text encara en conté el nom';
  @override
  String get attachmentStayChanged => 'Ja no és el mateix fitxer';
  @override
  String get attachmentStayFile => 'No s’ha pogut moure el fitxer';
  @override
  String attachmentsUndoLeft(int count) => 'No s’han pogut restaurar: $count';
  @override
  String attachmentsUnread(int count) => 'No s’han pogut llegir: $count';

  @override
  String get renameRulesTitle => 'Canvia el nom amb regles';

  @override
  String get renameRulesHint => 'Les regles s’apliquen de dalt a baix.';

  @override
  String get renameRulesRecipe => 'Recepta';

  @override
  String get renameRulesRecipeDateFirst => 'Data al principi';

  @override
  String get renameRulesRecipeNumbered => 'Numera per ordre';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor al principi';

  @override
  String get renameRulesRecipeNone => 'Cap regla';

  @override
  String get renameRulesRecipeSave => 'Desa com a recepta';

  @override
  String get renameRulesRecipeDelete => 'Suprimeix la recepta';

  @override
  String get renameRulesRuleClean => 'Neteja';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Majúscules';

  @override
  String get renameRulesRuleNumber => 'Numeració';

  @override
  String get renameRulesCleanUnderscores => 'Guions baixos en espais';

  @override
  String get renameRulesCleanSpaces => 'Espais sobrers';

  @override
  String get renameRulesCleanCopies => 'El «(1)» de les còpies';

  @override
  String get renameRulesCleanAccents => 'Accents';

  @override
  String get renameRulesDateFormat => 'Escriu-la així';

  @override
  String get renameRulesDateNone => 'Treu-la';

  @override
  String get renameRulesPlace => 'On';

  @override
  String get renameRulesPlaceStart => 'Al principi';

  @override
  String get renameRulesPlaceEnd => 'Al final';

  @override
  String get renameRulesPlaceStay => 'On és';

  @override
  String get renameRulesCaseSentence => 'Primera lletra majúscula';

  @override
  String get renameRulesCaseTitle => 'Cada Paraula En Majúscula';

  @override
  String get renameRulesCaseLower => 'tot en minúscules';

  @override
  String get renameRulesCaseUpper => 'TOT EN MAJÚSCULES';

  @override
  String get renameRulesFindBroken =>
      'L’expressió no és completa: la regla espera.';

  @override
  String get renameRulesTooSlow => 'L’expressió triga massa: canvia-la.';

  @override
  String get renameRulesNumberFrom => 'Comença per';

  @override
  String get renameRulesNumberDigits => 'Xifres';

  @override
  String get renameRulesTwins => 'Si dos fitxers tinguessin el mateix nom';

  @override
  String get renameRulesTwinsNumber => 'Afegeix 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Conserva el nom anterior';

  @override
  String get renameRulesTwinNumbered => 'Nom ocupat: numerat';

  @override
  String get renameRulesTwinLeft => 'Nom ocupat: es queda igual';

  @override
  String renameRulesLinksFollow(int count) => 'Enllaços que seguiran: $count';

  @override
  String get renameRulesNothing => 'Cap nom no canvia';

  @override
  String renameRulesDone(int count) => 'Reanomenats: $count';

  @override
  String get renameRulesUndoAll => 'Desfés-ho tot';

  @override
  String get renameRulesUndone => 'Els noms tornen a ser els d’abans.';

  @override
  String get renameRulesRules => 'Regles';

  @override
  String get renameRulesExample => 'A partir d’un exemple';

  @override
  String get renameRulesExampleHint =>
      'Escriu un nom com el vols: Niman troba les regles que el donen.';

  @override
  String get renameRulesExampleAnother => 'Un altre exemple';

  @override
  String get renameRulesExampleFound => 'Regles trobades';

  @override
  String get renameRulesExampleNone =>
      'Cap regla no dona aquest nom: només val per a aquest fitxer.';

  @override
  String get renameRulesExampleEdit => 'Edita les regles';

  @override
  String get renameRulesEmpty =>
      'Cap regla: tria una recepta o afegeix-ne una.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Servidor Niman';
  @override
  String get srvPreview =>
      'El servidor Niman és nou: funciona, però encara està a prova. Els teus '
      'fitxers continuen a cada dispositiu com sempre; guarda’n una còpia de '
      'seguretat.';
  @override
  String get srvAddress => 'Adreça o enllaç';
  @override
  String get srvAddressAbout =>
      'L’adreça del teu propi servidor, o un enllaç que t’hagin donat: una '
      'invitació, o un de creat en un altre dispositiu teu.';
  @override
  String get srvContinue => 'Continua';
  @override
  String get srvSetupAbout =>
      'Aquest servidor és nou. En engegar-se ha mostrat un codi de '
      'configuració: qui l’introdueixi en serà el propietari.';
  @override
  String get srvSetupCode => 'Codi de configuració';
  @override
  String get srvYourName => 'El teu nom, tal com el veuen els altres';
  @override
  String get srvRecoverAbout =>
      'Aquest servidor ja s’està fent servir. Per entrar amb aquest '
      'dispositiu, crea un enllaç en un altre dispositiu teu (Sincronització, '
      '«Els teus dispositius», «Afegeix un dispositiu») o introdueix aquí el '
      'codi de recuperació.';
  @override
  String srvInvited(String from, String title) =>
      '$from comparteix «$title» amb tu';
  @override
  String get srvJoinMerges =>
      'El que hi ha en aquesta biblioteca i el que hi ha al servidor '
      's’uneixen. No s’esborra res: on un fitxer sigui diferent, tries tu.';
  @override
  String get srvChooseLibrary => 'Quina biblioteca';
  @override
  String get srvNewLibrary => 'Aquesta biblioteca, nova al servidor';
  @override
  String srvCopiedLibrary(String path) =>
      'Una còpia de la biblioteca tal com era: $path';
  @override
  String get srvRecoveryTitle => 'Codi de recuperació';
  @override
  String get srvRecoveryBody =>
      'Les teves notes estan xifrades i el servidor no les pot obrir. Si '
      'perds tots els dispositius, aquest codi és l’única manera de tornar a '
      'entrar. Escriu-lo en paper; qui el tingui ho pot llegir tot.';
  @override
  String get srvRecoveryKept => 'Ja l’he apuntat';
  @override
  String get srvRecoveryAbout =>
      'L’única manera de tornar a entrar si perds tots els dispositius';
  @override
  String get srvRecoveryMissing =>
      'Encara no apuntat: sense ell, perdre els dispositius és perdre el que '
      'hi ha al servidor';
  @override
  String get srvLinkQr => 'L’enllaç com a codi QR';
  @override
  String get srvRoleOwner => 'Propietari';
  @override
  String get srvRoleOwnerAbout => 'Llegeix, escriu i decideix qui més hi ha';
  @override
  String get srvRoleEditor => 'Pot escriure';
  @override
  String get srvRoleEditorAbout => 'Ho llegeix i ho canvia tot';
  @override
  String get srvRoleReader => 'Pot llegir';
  @override
  String get srvRoleReaderAbout => 'Llegeix, i no pot canviar res';
  @override
  String get srvPeople => 'Persones';
  @override
  String srvYou(String name) => '$name (tu)';
  @override
  String get srvThroughLibrary => 'de la biblioteca';
  @override
  String get srvInvite => 'Convida algú';
  @override
  String get srvInviteAbout => 'Un enllaç per a una persona, vàlid tres dies';
  @override
  String get srvInviteRole => 'Què pot fer?';
  @override
  String srvInviteTitle(String title) => 'Invitació a «$title»';
  @override
  String get srvInviteBody =>
      'Envia aquest enllaç a una sola persona: funciona una vegada, en un '
      'termini de tres dies. S’enganxa a Niman, a Sincronització, Servidor '
      'Niman.';
  @override
  String get srvChangeRole => 'Canvia què pot fer';
  @override
  String srvRemovePersonTitle(String name) => 'Vols treure $name?';
  @override
  String get srvRemovePersonBody =>
      'Des d’ara no rep res de nou. El que ja té als seus dispositius s’hi '
      'queda.';
  @override
  String get srvLeave => 'Deixa aquesta biblioteca';
  @override
  String get srvLeaveAbout =>
      'Deixa de sincronitzar-se amb aquest dispositiu. Els teus fitxers '
      'd’aquí es queden.';
  @override
  String get srvDevices => 'Els teus dispositius';
  @override
  String get srvDevicesAbout =>
      'Afegeix-ne un altre, o treu el que hagis perdut';
  @override
  String get srvThisDevice => 'Aquest dispositiu';
  @override
  String get srvUnnamedDevice => 'Un dispositiu sense nom';
  @override
  String srvSeen(String when) => 'Darrera vegada aquí: $when';
  @override
  String get srvAddDevice => 'Afegeix un dispositiu';
  @override
  String get srvAddDeviceAbout =>
      'Un enllaç per a un altre dispositiu teu, vàlid mitja hora';
  @override
  String get srvAddDeviceBody =>
      'Obre Niman a l’altre dispositiu, a Sincronització, Servidor Niman, i '
      'enganxa aquest enllaç, o enfoca’l amb la càmera. Dona accés a tot el '
      'que tens al servidor: no l’enviïs a ningú.';
  @override
  String get srvRemoveDevice => 'Treu aquest dispositiu';
  @override
  String get srvRemoveDeviceBody =>
      'Ja no es podrà sincronitzar, i les teves claus canvien. Reps un codi '
      'de recuperació nou: l’antic deixa de funcionar.';
  @override
  String get srvConnected => 'Connectat';
  @override
  String get srvNotConnected => 'No connectat';
  @override
  String get srvSharedFolder => 'Carpeta compartida';
  @override
  String get srvSharedNote => 'Nota compartida';
  @override
  String get srvShareAction => 'Comparteix…';
  @override
  String get srvShare => 'Comparteix';
  @override
  String srvShareTitle(String name) => 'Vols compartir «$name»?';
  @override
  String get srvShareFolderBody =>
      'Es queda on és a la teva biblioteca, amb tot el que conté. Després '
      'convides persones, cadascuna a llegir o a escriure.';
  @override
  String get srvShareNoteBody =>
      'Es queda on és a la teva biblioteca, i les imatges que mostra hi van. '
      'Després convides persones, cadascuna a llegir o a escriure.';
  @override
  String get srvUnshare => 'Deixa de compartir';
  @override
  String get srvUnshareAbout =>
      'Tots els altres perden l’accés; el que ja tenen als seus dispositius '
      's’hi queda. A la teva biblioteca no canvia res.';
  @override
  String get srvPage => 'La pàgina del servidor';
  @override
  String get srvPageAbout =>
      'Estat, estadístiques i configuració del servidor, al navegador';
  @override
  String get srvLiveTitle => 'Escriure junts en directe';
  @override
  String get srvLiveAbout =>
      'Quan una nota és oberta en dos llocs, cadascú veu les lletres i el '
      'cursor de l’altre';
  @override
  String srvLiveWith(String names) => 'Aquí ara: $names';
  @override
  String get srvReadOnly => 'Pots llegir aquesta nota, no canviar-la';
  @override
  String get srvPlainTitle => 'Còpia llegible al servidor';
  @override
  String get srvPlainAbout =>
      'El servidor també escriu els fitxers en una carpeta, per obrir-los i '
      'desar-los. Qui gestiona el servidor els pot llegir.';
  @override
  String get srvPlainOff =>
      'La carpeta s’esborra del servidor, i la biblioteca rep una clau nova.';
  @override
  String get srvVersions => 'Al servidor';
  @override
  String get srvVersionsAbout => 'Versions de tots els dispositius';
  @override
  String get srvDeleted => 'Esborrats al servidor';
  @override
  String get srvDeletedAbout =>
      'Fitxers esborrats des de qualsevol dispositiu, per recuperar';
  @override
  String srvRestored(String path) => 'Restaurat: $path';
  @override
  String get srvEraseBody =>
      'El fitxer i totes les seves versions s’esborren del servidor, i ningú '
      'no els pot recuperar.';
  @override
  String get srvNothing => 'Aquí no hi ha res';
  @override
  String get srvErrorOffline => 'El servidor no respon.';
  @override
  String get srvErrorNoAccount =>
      'El servidor no coneix aquest dispositiu, o ja no.';
  @override
  String get srvErrorLinkGone =>
      'Aquest enllaç ja s’ha fet servir, o és massa antic. Demana’n un altre.';
  @override
  String get srvErrorWrongCode => 'Aquest codi no és vàlid, o ja no ho és.';
  @override
  String get srvErrorWrongRecovery =>
      'Aquest no és un codi de recuperació d’aquest servidor.';
  @override
  String get srvErrorAlreadySetUp => 'Aquest servidor ja té propietari.';
  @override
  String get srvErrorAlreadyIn => 'Ja hi ets.';
  @override
  String get srvErrorLastOwner =>
      'Hi ha d’haver almenys un propietari. Primer fes propietari algú altre.';
  @override
  String get srvErrorCreating =>
      'En aquest servidor només el propietari pot afegir biblioteques. Demana '
      'una invitació.';
  @override
  String get srvErrorFull => 'A la biblioteca no li queda espai al servidor.';
  @override
  String get srvErrorSharedAlready =>
      'Alguna cosa de dins ja està compartida. Primer deixa de compartir-la.';
  @override
  String get srvErrorRights => 'Aquí no pots fer això.';
  @override
  String get srvErrorVersion =>
      'Les versions de l’aplicació i del servidor són massa lluny. Actualitza '
      'la més antiga.';
  @override
  String get srvErrorNotAServer =>
      'En aquesta adreça no hi ha cap servidor Niman.';
  @override
  String srvErrorOther(String why) => 'No ha funcionat: $why';
  @override
  String get sealTitle => 'Xifratge en aquest dispositiu';
  @override
  String get sealAbout =>
      'Els fitxers d’aquesta biblioteca estan xifrats en aquest dispositiu, i '
      'només Niman els obre, amb una contrasenya.';
  @override
  String get sealAboutOthers =>
      'Aquí els altres programes ja no els poden obrir, i els noms de fitxers '
      'i carpetes encara es poden llegir. Els teus altres dispositius i el '
      'servidor no canvien.';
  @override
  String get sealAboutForget =>
      'Sense la contrasenya ningú no pot tornar a obrir aquests fitxers. '
      'Apunta-la.';
  @override
  String get sealAboutLess =>
      'Els ginys no mostren res d’aquesta biblioteca, i els recordatoris no '
      'diuen de què tracten.';
  @override
  String get sealAgain => 'La contrasenya una altra vegada';
  @override
  String get sealDiffer => 'Les dues contrasenyes no són iguals.';
  @override
  String get sealShort => 'Fes servir almenys 8 caràcters.';
  @override
  String get sealWrong => 'Aquesta no és la contrasenya.';
  @override
  String get sealKeep => 'Obre sense preguntar en aquest dispositiu';
  @override
  String get sealKeepAbout =>
      'El sistema guarda la clau. Qui pugui fer servir aquest dispositiu pot '
      'obrir la biblioteca.';
  @override
  String get sealStart => 'Xifra la biblioteca';
  @override
  String get sealWorking => 'S’estan xifrant els fitxers';
  @override
  String get sealOpening => 'S’està traient el xifratge';
  @override
  String get sealWait =>
      'Deixa Niman obert. Si s’interromp no es perd res: continua la propera '
      'vegada que s’obri la biblioteca.';
  @override
  String sealProgress(String done, String all) => '$done de $all fitxers';
  @override
  String get sealDone => 'La biblioteca està xifrada.';
  @override
  String get sealUndone => 'La biblioteca ja no està xifrada.';
  @override
  String sealLeft(String files) =>
      'Aquests fitxers no s’han pogut canviar i estan com estaven: $files';
  @override
  String sealAsk(String name) => '«$name» està xifrada';
  @override
  String get sealOthers => 'Altres biblioteques';
  @override
  String get sealLock => 'Bloqueja ara';
  @override
  String get sealLockAbout =>
      'Tanca la biblioteca, i demana la contrasenya la propera vegada';
  @override
  String get sealChange => 'Canvia la contrasenya';
  @override
  String get sealNew => 'Contrasenya nova';
  @override
  String get sealChanged => 'La contrasenya s’ha canviat.';
  @override
  String get sealStop => 'Treu el xifratge';
  @override
  String get sealStopAbout =>
      'Qui pugui fer servir aquest dispositiu podrà tornar a llegir els '
      'fitxers.';
  @override
  String get sealReminder => 'Un recordatori';
  @override
  String get sealReminderAbout => 'Obre Niman per llegir-lo.';
  @override
  String get sealCopied =>
      'Això és una còpia llegible: el que hi canviïs no torna a la biblioteca.';
  @override
  String srvOutside(String files) =>
      'Les seves notes mostren fitxers que no hi són: $files. Les persones '
      'amb qui la comparteixis no els veurien.';
  @override
  String get srvBringIn => 'Mou-los-hi i comparteix';
  @override
  String get srvShareWithout => 'Comparteix sense ells';
  @override
  String srvMoveIn(String folder) =>
      '«$folder» està compartida: tothom qui hi és veurà el que hi moguis.';
  @override
  String srvMoveOut(String folder) =>
      '«$folder» està compartida: el que en treguis desapareix per a les '
      'persones amb qui la comparteixes.';
  // End of the sync server.
}
