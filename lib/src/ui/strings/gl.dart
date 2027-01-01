// The Galician strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class GalicianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'xaneiro',
    'febreiro',
    'marzo',
    'abril',
    'maio',
    'xuño',
    'xullo',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'decembro',
  ];
  @override
  List<String> get monthNamesShort => const [
    'xan',
    'feb',
    'mar',
    'abr',
    'maio',
    'xuño',
    'xul',
    'ago',
    'set',
    'out',
    'nov',
    'dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'luns',
    'martes',
    'mércores',
    'xoves',
    'venres',
    'sábado',
    'domingo',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'lu',
    'ma',
    'me',
    'xo',
    've',
    'sa',
    'do',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Paperilleiro';
  @override
  String get trashOpenTitle => 'Abrir o paperilleiro';
  @override
  String get trashUseTitle => 'Usar o paperilleiro';
  @override
  String get trashSubtitle => 'Se está desactivado, borrar é definitivo';
  @override
  String get trashAutoEmptyTitle => 'Baleirado automático do paperilleiro';
  @override
  String get trashAutoEmptySubtitle =>
      'As eliminacións antigas pérdense ao abrir a biblioteca';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nunca'
      : days == 1
      ? '1 día'
      : '$days días';
  @override
  String get debugLogsTitle => 'Rexistros de depuración';
  @override
  String get debugLogsSubtitle =>
      'Registra os acontecementos da app nun búfer de memoria';
  @override
  String get lineNumbersTitle => 'Numeros de liña';
  @override
  String get lineNumbersSubtitle =>
      'Mostra a columna de numeros de liña no editor de notas';
  @override
  String get readableLineLengthTitle => 'Lonxitude de liña lexible';
  @override
  String get readableLineLengthSubtitle =>
      'Manter o texto da nota nunha columna centrada en vez de en todo o ancho '
      'da xanela';
  @override
  String get noteColumnWidthTitle => 'Ancho da columna';
  @override
  String get noteColumnWidthSubtitle =>
      'Canto mide de ancho a columna da nota; 100% é o predeterminado';
  @override
  String get keyboardOnOpenTitle => 'Teclado ao abrir';
  @override
  String get keyboardOnOpenSubtitle =>
      'Mostra o teclado en canto se abre unha nota. Se está desactivado, co '
      'primeiro toque.';
  @override
  String get editorKindSource => 'Fonte Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'O texto cos seus símbolos, como # e **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Texto con formato, editado directamente';
  @override
  String get editorKindLastOn => 'Polo menos un editor ten que quedar activado';
  @override
  String get settingsFolderToCreate => 'por crear';
  @override
  String get settingsFolderOnUse =>
      'Un cartafol que falta créase a primeira vez que se precisa.';
  @override
  String get settingsFolderIsFile => 'Hai un ficheiro con este nome';
  @override
  String get settingsFolderUnreadable => 'Non se pode ler';
  @override
  String get settingsSearchHint => 'Buscar nos axustes';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 axuste atopado' : '$count axustes atopados';
  @override
  String get settingsSearchNothing =>
      'Ningún axuste se chama así. Proba cunha palabra máis curta ou abre:';
  @override
  String get settingsSearchFeaturesHint => 'Todo o que podes activar';
  @override
  String get settingsWordsThemes =>
      'escuro, claro, tema escuro, modo nocturno, noite, cores';
  @override
  String get settingsWordsTextSize =>
      'texto grande, texto pequeno, zoom, ampliar, letra grande';
  @override
  String get settingsWordsSpelling =>
      'ortografía, corrector, erros, faltas, subliñado vermello';
  @override
  String get settingsWordsSync =>
      'copia de seguranza, nube, contrasinal, conta, outros dispositivos';
  @override
  String get settingsWordsShortcuts => 'teclas, combinacións de teclas';
  @override
  String get settingsWordsFolders =>
      'ruta, camiño, localización, onde se gardan os ficheiros';
  @override
  String get settingsWordsClock => 'reloxo, horario';
  @override
  String get settingsWordsTray =>
      'minimizar, segundo plano, icona, botón de pechar';
  @override
  String get settingsWordsFeatures =>
      'axuste predefinido, activar, desactivar, agochar, simplificar';
  @override
  String get settingsWordsAbout =>
      'acerca de, versión, información, axuda, informar dun problema';
  @override
  String get settingsWordsProperties => 'metadatos, cabeceira, campos';
  @override
  String get settingsWordsOcr => 'escanear, foto, texto das imaxes';
  @override
  String get settingsWordsTranscription =>
      'voz, ditado, voz a texto, gravación';
  @override
  String get settingsWordsTrash =>
      'recuperar, restaurar, notas eliminadas, versións anteriores';
  @override
  String get settingsWordsReminders => 'notificacións, avisos, alarma';
  @override
  String get settingsWordsNavigation =>
      'barra inferior, lapelas, menú, páxina de inicio';
  @override
  String get settingsWordsStudy =>
      'tarxetas, repetición espazada, barallas, repaso';
  @override
  String get settingsWordsIndex =>
      'reparar, notas que faltan, a busca non atopa';
  @override
  String get settingsWordsDictionaries =>
      'significado, definición, vocabulario, buscar unha palabra';
  @override
  String get settingsToggleOn => 'Activado';
  @override
  String get settingsToggleOff => 'Desactivado';
  @override
  String settingTurnOnFirst(String setting) => 'Activa antes “$setting”';
  @override
  String get switchToWysiwygTooltip => 'Cambiar ao editor WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Cambiar á fonte Markdown';
  @override
  String get switchToSourceLabel => 'Fonte';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Aparencia e lectura';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Aspecto do editor';
  @override
  String get settingsEditorTidy => 'Arranxo do Markdown';
  @override
  String get settingsSectionReminders => 'Lembranzas';
  @override
  String get keyboardShortcutsTitle => 'Atallos de teclado';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteca $name';
  @override
  String get settingsGroupLibraryHint => 'aplícase só a esta biblioteca';
  @override
  String get settingsGroupAppHint => 'aplícase a todas as bibliotecas';
  @override
  String get settingsAreaGeneral => 'Xeral';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Lingua, área de notificación, actualizacións'
      : 'Lingua, actualizacións';
  @override
  String get settingsAreaHelp => 'Axuda e información';
  @override
  String get settingsHelpHint =>
      'Ordes, guía de Markdown, rexistro de cambios, diagnóstico';
  @override
  String get settingsAppearanceHint => 'Texto, libros, cómics';
  @override
  String get settingsSectionDiagnostics => 'Diagnóstico';
  @override
  String get settingsAreaJournal => 'Diario e calendario';
  @override
  String get settingsJournalHint => 'Entradas, eventos, lembranzas';
  @override
  String get settingsAreaIndex => 'Índice e busca';
  @override
  String get settingsIndexHint => 'PDF e libros, reparación do índice';
  @override
  String get settingsSectionSearchMisses => 'Se a busca non atopa unha nota';
  @override
  String get reindexSubtitle =>
      'Volve ler as notas do disco. Proba primeiro isto.';
  @override
  String get rebuildIndexSubtitle => 'Empeza de cero. As notas non se tocan.';
  @override
  String get settingsAreaTransfer => 'Importar, converter, exportar';
  @override
  String get settingsSectionImport => 'Importar';
  @override
  String get settingsSectionConvert => 'Converter';
  @override
  String get settingsSectionCalendars => 'Calendarios';
  @override
  String get settingsScopeDevice => 'só neste dispositivo';
  @override
  String get settingsScopeLibrary =>
      'para esta biblioteca, en todos os dispositivos';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Cartafols e camiños';
  @override
  String get settingsAreaTrashHistory => 'Paperilleiro e cronoloxía';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Necesita un teclado físico conectado';
  @override
  String get settingsSectionUpdates => 'Actualizacións';
  @override
  String get autoUpdateTitle => 'Actualizacións automáticas';
  @override
  String get autoUpdateSubtitle =>
      'Comproba GitHub Releases ao iniciar e cada 6 horas';
  @override
  String get checkForUpdatesTitle => 'Buscar actualizacións';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version está dispoñible';
  @override
  String get updateUpToDate => 'Niman está actualizado';
  @override
  String get updateNoneFound => 'Aínda non se atopou ningunha versión nova';
  @override
  String get updateCheckFailed => 'Non se puideron comprobar as actualizacións';
  @override
  String get updateInstallerStarted => 'Instalador iniciado';
  @override
  String updateDownloading(Object percent) => 'Descargando… $percent %';
  @override
  String get updateLater => 'Máis tarde';
  @override
  String get updateInstallPermissionTitle => 'Permite instalar a actualización';
  @override
  String get updateInstallPermissionBody =>
      'Android pregúntao unha vez antes de que Niman poida instalar as súas '
      'actualizacións. Activa «Permitir desta fonte» para Niman e volve: a '
      'instalación continúa.';
  @override
  String get updateOpenSettings => 'Abrir axustes';
  @override
  String get updateInstallerFailed => 'Non se puido abrir o instalador';
  @override
  String get updateInstallPermissionMissing =>
      'A actualización non se pode instalar ata que Niman teña '
      'permiso para instalar aplicacións. O ficheiro descargado '
      'consérvase: «Descargar» instálao sen volver descargalo.';
  @override
  String get updateReleasePage => 'Páxina da versión';
  @override
  String get updateTestingBuild =>
      'As versións de proba non se actualizan soas: instala a seguinte á man.';
  @override
  String get updateFromAppStore => 'A App Store mantén Niman ao día.';
  @override
  String get updateFromReleasePage =>
      'Nun ordenador, Niman non se actualiza só: descarga a nova versión '
      'de GitHub e instálaa como instalaches esta.';
  @override
  String get settingsSpellCheckTitle => 'Comprobación ortográfica';
  @override
  String get settingsSpellCheckSubtitle =>
      'Sobralinha os erros ortográficos mentres escribes.';
  @override
  String get spellCheckDictionaryTitle => 'Dicionario';
  @override
  String get spellCheckDictionarySystem => 'Predeterminado do sistema';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Escoller dicionarios';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Escolle todos os idiomas nos que está escrita a biblioteca. Unha '
      'palabra pasa cando calquera dos dicionarios escollidos a coñece; '
      'sen selección, decide o idioma do sistema.';
  @override
  String get spellCheckNoDictionaries =>
      'Non se encontraron dicionarios neste sistema.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Comprobación ortográfica';
  @override
  String get spellCheckTitle => 'Ortografía';
  @override
  String get spellCheckEmpty => 'Non hai erros ortográficos.';
  @override
  String get spellLanguageLabel => 'Lingua da nota';
  @override
  String get spellLanguageAuto => 'Linguas da biblioteca';
  @override
  String get spellLanguageMissing =>
      'Non hai dicionario para esta lingua: a nota non se revisa.';
  @override
  String get spellCheckUnavailable =>
      'hunspell non está instalado neste sistema.';
  @override
  String get spellCheckNoSuggestions => 'Sen suxestións';
  @override
  String spellCheckCount(int count) => '$count por revisar';
  @override
  String spellCheckLine(int line) => 'liña $line';
  @override
  String get addWordToDictionary => 'Engade ao diccionario';
  @override
  String get spellCheckIgnore => 'Ignorar';

  @override
  String indentWidthValue(int spaces) => '$spaces espazos';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Iluminación';
  @override
  String get themeBrightnessSubtitle =>
      'Claro, escuro ou o que teña configurado o dispositivo';
  @override
  String get themeBrightnessSystem => 'Sistema';
  @override
  String get themeBrightnessDay => 'Claro';
  @override
  String get themeBrightnessNight => 'Escuro';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sistema';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Temas';
  @override
  String get themesInUse => 'En uso';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Tema novo';
  @override
  String get themeNewName => 'Nome';
  @override
  String get themeNewStartFrom => 'Partir de';
  @override
  String get themeNewRandom => 'Cores aleatorias';
  @override
  String get themeNameTaken => 'Xa existe un tema con ese nome';
  @override
  String themeDeleteBody(String name) =>
      '¿Eliminar «$name»? As súas cores pérdense para sempre.';
  @override
  String get themeDuplicate => 'Duplicar';
  @override
  String get themeMenuTooltip => 'Accións do tema';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Editar';
  @override
  String get themeEditorTitle => 'Editar o tema';
  @override
  String get themeEditorChrome => 'Interface';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Listas de tarefas (todo.txt)';
  @override
  String get themeEditorCalendar => 'Calendario';
  @override
  String get calendarNewEvent => 'Novo evento';
  @override
  String get calendarAdd => 'Engadir';
  @override
  String get calendarEndOptional => 'Fin opcional';
  @override
  String get calendarRemindMe => 'Lembrarme';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min antes';
  @override
  String get calendarLinePreview => 'A liña, como se escribirá';
  @override
  String get calendarAddEvent => 'Engadir evento';
  @override
  String get calendarOpenInFile => 'Abrir en calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Lembrete ás $time';
  @override
  String get calendarEndsNever => 'Nunca remata';
  @override
  String calendarEndsOn(String date) => 'Remata o $date';
  @override
  String get calendarSkipAction => 'Omitir';
  @override
  String get calendarScopeEditTitle => 'Editar evento recorrente';
  @override
  String get calendarScopeDeleteTitle => 'Borrar evento recorrente';
  @override
  String get calendarScopeThis => 'Este evento';
  @override
  String get calendarScopeFollowing => 'Este e os seguintes';
  @override
  String get calendarScopeAll => 'Todos os eventos';
  @override
  String get calendarEventDay => 'Día';
  @override
  String get journalCalendarTitle => 'Calendario';
  @override
  String get journalCalendarNewTabTitle =>
      'Abrir as entradas nunha lapela nova';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Unha entrada aberta desde o calendario ten a súa propia lapela en '
      'vez de ocupar a da nota aberta. No teléfono todas as notas seguen '
      'abertas de todos os xeitos.';
  @override
  String get journalEventTimesTitle => 'Horas dos eventos';
  @override
  String get journalEventTimesSubtitle =>
      'Como se escriben no ficheiro, ou como un reloxo na túa zona';
  @override
  String get journalEventTimesWritten => 'Como se escriben';
  @override
  String get journalEventTimesClock => 'Reloxo';
  @override
  String get themeEditorRolesHint =>
      'Cada cor leva o nome que usa o ficheiro exportado';
  @override
  String get themeEditorDiscardTitle => 'Descartar os cambios';
  @override
  String get themeEditorDiscardBody => 'As cores que cambiaste non se gardan';
  @override
  String get themeEditorDiscard => 'Descartar';
  @override
  String get themeEditorBadColor => 'Usa #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportar';
  @override
  String themeExportDone(String where) => 'Tema exportado a $where';
  @override
  String themeFileFailed(String error) => 'Non se puido mover o tema: $error';
  @override
  String get themeImport => 'Importar';
  @override
  String get themeImportInvalid => 'Este ficheiro non é un tema de Niman';
  @override
  String themeImportVersion(int version) =>
      'Este tema vén dun Niman máis novo (versión $version)';
  @override
  String themeImportBadRole(String role) =>
      'O ficheiro non dá cor para «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Tamaño do texto da interfaz';
  @override
  String get uiTextScaleSubtitle =>
      'A árbore, as pestanas e os diálogos; por riba da configuración '
      'do sistema';
  @override
  String get noteTextScaleTitle => 'Tamaño do texto da nota';
  @override
  String get noteTextScaleSubtitle =>
      'O editor e a previsualización, sempre de acordo';
  @override
  String get sourceFontTitle => 'Tipografía do editor de código fonte';
  @override
  String get sourceFontSubtitle =>
      'A tipografía do panel de código fonte; a previsualización conserva a da '
      'nota';
  @override
  String get sourceFontMonospace => 'Monoespazada';
  @override
  String get sourceFontSansSerif => 'Sen serifa';
  @override
  String get sourceFontSerif => 'Con serifa';
  @override
  String get epubLookTitle => 'Aspecto dos libros';
  @override
  String get epubLookSubtitle =>
      'Tema, tipo de letra e tamaño do texto dos libros EPUB, á parte das '
      'notas';
  @override
  String get epubSameAsApp => 'Como a aplicación';
  @override
  String get epubFontTitle => 'Tipo de letra';
  @override
  String get epubFontSerif => 'Con serifa';
  @override
  String get epubFontSans => 'Sen serifa';
  @override
  String get epubFontMono => 'Monoespazada';
  @override
  String get epubTextSizeTitle => 'Tamaño do texto';
  @override
  String get epubScopeThis => 'Este libro';
  @override
  String get epubScopeAll => 'Todos os libros';
  @override
  String get epubScopeThisHint => 'O que cambies aquí só vale para este libro';
  @override
  String get epubScopeAllHint => 'Para os libros sen escollas propias';
  @override
  String get epubUseSharedLook => 'Usar os valores de todos os libros';
  @override
  String get epubThemeForAll => 'Esta lapela vale para todos os libros';
  @override
  String get epubTwoPagesTitle => 'Dúas páxinas en pantalla ancha';
  @override
  String get epubHyphenateTitle => 'División de palabras';
  @override
  String get epubHyphenateMissing => 'Non dispoñible para a lingua deste libro';
  @override
  String get epubIndentTitle => 'Sangría da primeira liña';
  @override
  String get epubWeightTitle => 'Grosor do texto';
  @override
  String get epubWeightOnlyLiterata => 'Só con Literata';
  @override
  String get epubTabText => 'Texto';
  @override
  String get epubTabParagraphs => 'Parágrafos';
  @override
  String get epubTabPage => 'Páxina';
  @override
  String get epubLetterSpacingTitle => 'Espazo entre letras';
  @override
  String get epubWordSpacingTitle => 'Espazo entre palabras';
  @override
  String get epubLineSpacingTitle => 'Interliñado';
  @override
  String get epubParagraphSpacingTitle => 'Espazo entre parágrafos';
  @override
  String get epubMarginTitle => 'Marxes';
  @override
  String get epubColumnAsNotes => 'Como as notas';
  @override
  String get epubJustifyTitle => 'Texto xustificado';
  @override
  String get epubSpacingNone => 'Ningún';
  @override
  String get epubResetTab => 'Restablecer esta lapela';
  @override
  String get epubColumnFull => 'O texto xa enche a pantalla';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % do libro · capítulo $chapter de $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Capítulo ≈ $chapter · Libro ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Amosar o progreso no libro';
  @override
  String get epubProgressShowTime => 'Amosar o tempo restante';
  @override
  String get epubProgressShowChapter => 'Amosar o progreso no capítulo';
  @override
  String get epubMoreTooltip => 'Máis para este libro';

  @override
  String get epubEditAction => 'Editar o texto';

  @override
  String get epubEditFromHere => 'Editar desde aquí';

  @override
  String get epubEditPreviousChapter => 'Capítulo anterior';

  @override
  String get epubEditNextChapter => 'Capítulo seguinte';

  @override
  String get epubEditChecking => 'Comprobando se este libro se pode editar…';

  @override
  String get epubEditNeedsLibrary =>
      'Engade o libro á biblioteca para editalo.';

  @override
  String get epubEditProtected =>
      'Este libro está protexido (DRM): non se pode editar.';

  @override
  String get epubEditSigned =>
      'Este libro está asinado pola editorial: un cambio rompería a sinatura.';

  @override
  String get epubEditUnsupportedZip =>
      'O ficheiro deste libro está construído dun xeito que non se pode '
      'reescribir con seguridade.';

  @override
  String get epubEditNotABook => 'Este ficheiro non é un libro EPUB.';

  @override
  String get epubEditUnreadable =>
      'Non se puido ler este libro para comprobalo.';

  @override
  String epubEditLocked(String reason) => 'Só lectura: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Este capítulo non se pode editar: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Sen cambios'
      : count == 1
      ? '1 parágrafo cambiado'
      : '$count parágrafos cambiados';

  @override
  String get epubEditDraftKept => 'Borrador gardado neste dispositivo';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 parágrafo por gardar' : '$count parágrafos por gardar';

  @override
  String get epubEditStripMerged =>
      'O libro cambiou despois de que escribises estes cambios. Aplicáronse '
      'de novo onde o texto é o mesmo.';

  @override
  String get epubEditContinue => 'Seguir editando';

  @override
  String get epubEditDiscard => 'Descartar';

  @override
  String get epubEditDiscardTitle => 'Descartar os cambios?';

  @override
  String get epubEditDiscardBody =>
      'Os cambios deste libro que non están gardados perderanse. Non se pode '
      'desfacer.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 dos teus parágrafos non se puido colocar no libro cambiado'
      : '$count dos teus parágrafos non se puideron colocar no libro cambiado';

  @override
  String get epubEditShow => 'Mostrar';

  @override
  String get epubEditUnplacedTitle => 'Parágrafos que non se puideron colocar';

  @override
  String get epubEditUnplacedBody =>
      'O libro cambiou despois de que os escribises. Consérvanse aquí ata que '
      'os poñas onde lles corresponde ou os descartes.';

  @override
  String get epubEditCopy => 'Copiar';

  @override
  String get epubEditDismiss => 'Descartar';

  @override
  String get epubEditBookChanged =>
      'O libro cambiou no disco desde que se abriu. Estase a ler de novo.';

  @override
  String get epubEditLoadFailed =>
      'Non se puido abrir este capítulo para editalo.';

  @override
  String epubEditEditorLabel(String chapter) => 'Editando $chapter';

  @override
  String get epubEditLineBreak => 'Salto de liña no parágrafo';

  @override
  String get epubEditNewParagraph => 'Novo parágrafo';

  @override
  String get epubEditLeaveTitle => 'Saír con cambios sen gardar?';

  @override
  String get epubEditLeaveBody =>
      'Os teus cambios aínda non están gardados no libro. Consérvaos como '
      'borrador neste dispositivo para continuar máis tarde, ou descártaos: '
      'non se pode desfacer.';

  @override
  String get epubEditLeaveKeep => 'Conservar o borrador e saír';

  @override
  String get epubEditPreviousChange => 'Cambio anterior';

  @override
  String get epubEditNextChange => 'Cambio seguinte';

  @override
  String get epubEditNoChangeToShow =>
      'Non hai nada que amosar no texto: os cambios que quedan son parágrafos '
      'que quitaches.';

  @override
  String get epubEditReadTooltip =>
      'Volver á lectura. Os teus cambios quedan como borrador neste '
      'dispositivo.';

  @override
  String get epubEditSaveTooltip =>
      'Revisa os cambios e despois gárdaos no libro';

  @override
  String get epubEditCancelTooltip =>
      'Saír do editor. Se hai cambios, ti decides que se fai con eles.';

  @override
  String get epubReplaceTitle => 'Substituír no libro';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 resultado' : '$hits resultados'} en '
      '${chapters == 1 ? '1 capítulo' : '$chapters capítulos'}';

  @override
  String epubReplaceChosen(int count) =>
      count == 1 ? '1 escollido' : '$count escollidos';

  @override
  String get epubReplaceChooseAll => 'Escoller todos os resultados';

  @override
  String get epubReplaceScope =>
      'Búscase en títulos, parágrafos, elementos de lista, citas e notas ao '
      'pé; non en táboas nin código.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Substituír o escollido' : 'Substituír os $count escollidos';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” pasa a ser “$after”';

  @override
  String epubReplaceDone(int count) => 'Substituídos: $count.';

  @override
  String epubReplaceLeft(int count) => 'Non substituídos: $count';

  @override
  String get epubReplaceWhyLocked => 'en texto que non se pode editar';

  @override
  String get epubReplaceWhyChanged => 'o texto cambiou mentres tanto';

  @override
  String get epubReplaceWhyEmpties => 'non quedaría nada do parágrafo';

  @override
  String get epubReplaceWhyLink => 'unha ligazón quedaría sen texto';

  @override
  String get epubReplaceWhyUnwritable => 'as palabras non se poden escribir aí';

  @override
  String get epubReplaceWhyUnopened => 'non se puido abrir o capítulo';

  @override
  String get epubLockBytes =>
      'o seu texto non se pode volver escribir byte a byte';

  @override
  String get epubLockNotXml => 'o capítulo non está ben formado';

  @override
  String get epubLockNoBody => 'o capítulo non ten corpo';

  @override
  String get epubLockNotTraced => 'non se atopou o seu lugar no libro';

  @override
  String get epubLockSeveralElements =>
      'está formado por varios elementos do libro';

  @override
  String get epubLockMergedCells => 'unha táboa con celas combinadas';

  @override
  String get epubLockNestedTable => 'unha táboa dentro doutra táboa';

  @override
  String get epubLockUnevenRows =>
      'unha táboa cuxas filas teñen distinto número de celas';

  @override
  String get epubLockSvg => 'un debuxo vectorial';

  @override
  String get epubLockFormula => 'unha fórmula';

  @override
  String get epubLockForeign =>
      'contén un elemento que o texto non pode conservar';

  @override
  String get epubLockMissingPicture => 'unha imaxe que o libro non ten';

  @override
  String get epubLockCode => 'código';

  @override
  String get epubLockTerm => 'un termo dunha lista de definicións';

  @override
  String get epubLockCallout => 'un cadro destacado ou un diagrama';

  @override
  String get epubLockTextAfterList => 'palabras despois dunha lista aniñada';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'un bloque HTML';

  @override
  String get epubLockLinkDefinition => 'unha definición de enlace';

  @override
  String get epubLockColumns => 'columnas';

  @override
  String get epubLockAppBlock => 'un bloque que un libro non pode conter';

  @override
  String get epubLockContents => 'o índice do libro';

  @override
  String epubFailNotStorable(String what) =>
      'Un libro non pode gardar isto: $what.';

  @override
  String get epubFailNoteAdded =>
      'Non se pode engadir unha nota ao pé: as notas ao pé dun capítulo son '
      'as do libro.';

  @override
  String get epubFailNoteStillCited =>
      'Retirouse o texto dunha nota ao pé mentres o capítulo aínda a cita.';

  @override
  String get epubFailDanglingNote =>
      'Hai unha referencia a unha nota ao pé que non existe.';

  @override
  String get epubFailTableColumns =>
      'Non se poden engadir nin quitar columnas dunha táboa.';

  @override
  String get epubFailTableAlignment =>
      'Non se pode dar un aliñamento ás columnas dunha táboa.';

  @override
  String get epubFailTaskBox =>
      'Non se pode engadir nin quitar unha caixa dun elemento de lista.';

  @override
  String get epubFailKindChange =>
      'Un bloque non se pode converter neste tipo de bloque.';

  @override
  String get epubFailNoPlace => 'Non hai lugar no capítulo para este bloque.';

  @override
  String get epubFailFormatting =>
      'Non se pode cambiar o formato deste parágrafo.';

  @override
  String get epubFailRunsMerge =>
      'Ao quitalo, o texto de ambos os lados quedaría unido nun só parágrafo.';

  @override
  String get epubFailItemShape =>
      'Un elemento de lista ou unha nota ao pé só pode conter un bloque.';

  @override
  String get epubFailEmptyChapter => 'O capítulo quedaría sen texto.';

  @override
  String get epubFailUnreadable =>
      'Non se puido ler con seguridade un bloque do libro.';

  @override
  String get epubFailMismatch =>
      'O capítulo non se leería de volta tal como se escribiu.';

  @override
  String get epubFailMalformed => 'O capítulo non estaría ben formado.';

  @override
  String get epubEditElsewhere => 'Este libro estase a editar noutro lugar.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 parágrafo cambiado en “$book”'
      : '$count parágrafos cambiados en “$book”';

  @override
  String get epubReviewWorking => 'Lendo os teus cambios…';

  @override
  String get epubReviewKindChanged => 'Cambiado';

  @override
  String get epubReviewKindReformatted => 'Formato cambiado';

  @override
  String get epubReviewKindAdded => 'Engadido';

  @override
  String get epubReviewKindRemoved => 'Eliminado';

  @override
  String get epubReviewKindMoved => 'Movido';

  @override
  String get epubReviewBefore => 'Antes';

  @override
  String get epubReviewAfter => 'Despois';

  @override
  String get epubReviewUndo => 'Desfacer este cambio';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? 'Actualízase 1 marca das túas notas'
      : 'Actualízanse $count marcas das túas notas';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 marca queda na súa nota, sen lugar no libro'
      : '$count marcas quedan nas súas notas, sen lugar no libro';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 resaltado segue o texto'
      : '$count resaltados seguen o texto';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 anotación segue o texto'
      : '$count anotacións seguen o texto';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 marcador segue o texto'
      : '$count marcadores seguen o texto';

  @override
  String epubReviewLinks(int count) => count == 1
      ? 'Actualízase 1 enlace a este libro'
      : 'Actualízanse $count enlaces a este libro';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 pasaxe xa non ten lugar no libro. O seu resaltado queda na nota.'
      : '$count pasaxes xa non teñen lugar no libro. Os seus resaltados '
            'quedan nas notas.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 cita que cambiaches nas túas notas déixase tal como está.'
      : '$count citas que cambiaches nas túas notas déixanse tal como están.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? 'Non se puido ler 1 nota. Tentarase de novo ao gardar.'
      : 'Non se puideron ler $count notas. Tentarase de novo ao gardar.';

  @override
  String get epubReviewTrash =>
      'O libro tal como era vai ao paperilleiro, desde onde podes restauralo.';

  @override
  String epubReviewSyncSize(String size) =>
      'A sincronización volverá enviar o ficheiro enteiro ($size).';

  @override
  String get epubReviewNoTrash =>
      'O paperilleiro está desactivado: non haberá xeito de volver ao libro '
      'tal como era.';

  @override
  String get epubReviewNoTrashConfirm => 'Gardar sen volta atrás';

  @override
  String get epubReviewCannot => 'Este parágrafo non se pode escribir';

  @override
  String get epubReviewGoTo => 'Ir ao parágrafo';

  @override
  String get epubReviewSave => 'Gardar no libro';

  @override
  String get epubReviewDiscardAll => 'Descartar todo';

  @override
  String get epubReviewKeepWriting => 'Seguir escribindo';

  @override
  String get epubCoverMenu => 'Establecer portada…';

  @override
  String get epubCoverTitle => 'Establecer portada';

  @override
  String get epubCoverCurrent => 'Portada actual';

  @override
  String get epubCoverNew => 'Portada nova';

  @override
  String get epubCoverChoose => 'Escoller unha imaxe…';

  @override
  String get epubCoverFromLibrary => 'Da biblioteca…';

  @override
  String get epubCoverPaste => 'Pegar unha imaxe';

  @override
  String get epubCoverLink => 'Enderezo dunha imaxe';

  @override
  String get epubCoverClipboardEmpty =>
      'Non hai ningunha imaxe no portapapeis.';

  @override
  String get epubCoverNotAPicture =>
      'Isto non é unha imaxe que Niman poida ler.';

  @override
  String get epubCoverTooLarge => 'Esta imaxe é grande de máis.';

  @override
  String get epubRewriteUnsaved =>
      'Este libro estase a editar ou ten cambios sen gardar. Gárdaos ou '
      'descártaos e téntao de novo.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Mentres tanto, o libro cambiou no disco e non se escribiu nada. Téntao '
      'de novo.';

  @override
  String get epubCoverSet => 'Portada establecida.';

  @override
  String get epubCoverSetTrash =>
      'Portada establecida. O libro tal como era está no lixo.';

  @override
  String get epubDetailsMenu => 'Editar detalles…';

  @override
  String get epubDetailsTitle => 'Editar detalles';

  @override
  String get epubDetailsTitleMissing => 'Un libro precisa un título.';

  @override
  String get epubDetailsAddAuthor => 'Engadir autor';

  @override
  String get epubDetailsSortedAs => 'Ordenado como';

  @override
  String get epubDetailsNumber => 'Número';

  @override
  String get epubDetailsNumberWrong =>
      'Escribe un número, por exemplo 3 ou 2.5.';

  @override
  String get epubDetailsYear => 'Ano';

  @override
  String get epubDetailsYearWrong =>
      'Escribe o ano en cifras, por exemplo 1923.';

  @override
  String get epubDetailsPublisher => 'Editorial';

  @override
  String get epubDetailsLanguageWrong =>
      'Escribe un código de lingua, por exemplo gl, en ou pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identificador: $id';

  @override
  String get epubDetailsSubjects => 'Temas';

  @override
  String get epubDetailsAddSubject => 'Engadir un tema';

  @override
  String get epubDetailsDescriptionNote =>
      'Esta descrición ten formato, que se perde se a cambias.';

  @override
  String get epubDetailsSavedTrash =>
      'Gardado no libro. O libro tal como era está no lixo.';

  @override
  String get epubContentsDamaged =>
      'O índice deste libro está nun ficheiro con erros e non se pode editar.';

  @override
  String get epubContentsEdit => 'Editar o índice';

  @override
  String get epubContentsNone => 'Este libro non ten índice.';

  @override
  String get epubContentsAddHere => 'Engadir unha entrada aquí';

  @override
  String get epubContentsFind => 'Atopar os títulos no texto';

  @override
  String get epubContentsNoHeadings =>
      'O texto non ten títulos que non estean xa no índice.';

  @override
  String get epubContentsNote =>
      'Quitar unha entrada non quita o capítulo: o texto, os resaltados e as '
      'ligazóns quedan onde están.';

  @override
  String get epubContentsNotShown =>
      'Non se amosa ao ler: non ten título ou non abre nada.';

  @override
  String get epubContentsFromText => 'Do texto';

  @override
  String get epubContentsDiffers =>
      'Este libro ten dous índices, para lectores novos e para antigos, e '
      'non din o mesmo. Unha vez gardados, si.';

  @override
  String get epubContentsOnlyStart =>
      'Neste capítulo non se pode marcar nada, así que a entrada se abre no '
      'seu comezo.';

  @override
  String get epubContentsEmpty => 'Un índice precisa polo menos unha entrada.';

  @override
  String epubContentsLevel(int level) => 'Nivel $level';

  @override
  String get shelfDescriptionMore => 'Amosar máis';

  @override
  String get shelfDescriptionLess => 'Amosar menos';

  @override
  String get epubReviewUnplacedNote => 'Sen colocar: queda no teu borrador';

  @override
  String get epubReviewEmpty => 'Non hai nada que gardar.';

  @override
  String get epubReviewBroken => 'Non se puideron revisar os cambios.';

  @override
  String get epubReviewBrokenChanged =>
      'O libro cambiou no disco. Volve ao editor: o libro lerase de novo.';

  @override
  String get epubSaving => 'Gardando…';

  @override
  String get epubSaved => 'Gardado no libro.';

  @override
  String get epubSaveChanged =>
      'O libro cambiou no disco mentres escribías. Os teus cambios '
      'aplicáronse ao seu texto novo: revísaos e garda de novo.';

  @override
  String get epubSaveUnverified =>
      'O libro novo non coincidía co anterior, así que non se cambiou nada.';

  @override
  String get epubSaveRefused =>
      'Este libro xa non se pode editar, así que non se cambiou nada.';

  @override
  String get epubSaveUnwritable =>
      'Non se puido escribir o libro: non hai espazo ou permiso. Non se '
      'cambiou nada.';

  @override
  String get epubSaveStale =>
      'O texto cambiou mentres se comprobaban os cambios. Revísaos e garda de '
      'novo.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'O libro está gardado, pero non se puido actualizar 1 nota.'
      : 'O libro está gardado, pero non se puideron actualizar $count notas.';

  @override
  String get epubSaveTryAgain => 'Tentar de novo';

  @override
  String get epubSaveUnexpected =>
      'Non se puido gardar o libro. Non se cambiou nada; os detalles están no '
      'rexistro.';

  @override
  String get epubShowControlsHint => 'Amosar os controis';
  @override
  String get epubStatusClockTitle => 'Hora a pantalla completa';
  @override
  String get epubStatusBatteryTitle => 'Batería a pantalla completa';
  @override
  String get epubStatusSubtitle => 'Mentres les un libro a pantalla completa';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Ler en voz alta';
  @override
  String get readAloudFromHere => 'Ler en voz alta desde aquí';
  @override
  String get readAloudStop => 'Deter a lectura';
  @override
  String get readAloudPrevious => 'Parágrafo anterior';
  @override
  String get readAloudNext => 'Parágrafo seguinte';
  @override
  String get readAloudPause => 'Pausa';
  @override
  String get readAloudResume => 'Continuar';
  @override
  String readAloudSpeed(String speed) => 'Velocidade $speed';
  @override
  String get readAloudSpeedTitle => 'Velocidade';
  @override
  String get readAloudVoice => 'Voz';
  @override
  String get readAloudVoiceTitle => 'Voz e velocidade';
  @override
  String readAloudVoiceNumber(int n) => 'Voz $n';
  @override
  String get readAloudDefault => 'Voz predeterminada';
  @override
  String get readAloudLanguage => 'Idioma';
  @override
  String get readAloudFromBook => 'do libro';
  @override
  String get readAloudOnDevice => 'no dispositivo';
  @override
  String get readAloudNeedsNetwork => 'precisa da rede';
  @override
  String readAloudListen(String voice) => 'Escoitar $voice';
  @override
  String get readAloudSettings => 'Configuración de texto a voz';
  @override
  String get readAloudBackToVoice => 'Volver á voz';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · parágrafo $paragraph de $paragraphs';
  @override
  String get readAloudPaused => 'En pausa';
  @override
  String get readAloudDeviceVoice => 'voz do dispositivo';
  @override
  String readAloudNoVoiceTitle(String language) => 'Ningunha voz en $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Este libro está en $language, pero o dispositivo non ten unha voz para '
      'ese idioma. Podes instalar unha na configuración de texto a voz do '
      'sistema ou lelo coa voz predeterminada.';
  @override
  String get readAloudUseDefault => 'Usar a voz predeterminada';
  @override
  String get readAloudInstallVoice => 'Instalar unha voz';
  @override
  String get readAloudSample => 'Así le esta voz.';
  @override
  String get readAloudChannel => 'Lectura en voz alta';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formato do enlace';
  @override
  String get linkTypeSubtitle => 'Que insere o botón de enlace no editor';
  @override
  String get linkTypeWikilink => 'Enlace wiki';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Actualizar as ligazóns ao renomear ou mover';
  @override
  String get linkUpdateSubtitle =>
      'Que pasa coas ligazóns que apuntan a unha nota ou cartafol renomeado '
      'ou movido';
  @override
  String get linkUpdateAutomatic => 'Automaticamente';
  @override
  String get linkUpdateAsk => 'Preguntar cada vez';
  @override
  String get linkUpdateNever => 'Nunca';
  @override
  String get linkUpdateAskTitle => 'Actualizar as ligazóns?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notas que apuntan ao que se moveu: $notes. Actualizar as súas ligazóns?';
  @override
  String get linkUpdateConfirm => 'Actualizar';
  @override
  String get linkUpdateKeep => 'Deixar como están';
  @override
  String get newItemLocationTitle => 'As notas e cartafoles novos van a';
  @override
  String get newItemLocationRoot => 'Raíz da biblioteca';
  @override
  String get newItemLocationOpenNote => 'Cartafol da nota aberta';
  @override
  String get indentWidthTitle => 'Ancho da sangría';
  @override
  String get indentWidthSubtitle =>
      'Espazos que se engaden por nivel de sangría no editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Idioma';
  @override
  String get languageSubtitle => 'O idioma do propio texto da app';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get weekStartTitle => 'Primeiro día da semana';
  @override
  String get weekStartSubtitle =>
      'Onde os calendarios comezan a semana. O do sistema por defecto; un día '
      'escollido aquí vale en cada dispositivo da biblioteca.';
  @override
  String get weekStartSystem => 'Sistema';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Engadir un elemento';
  @override
  String get listAddTooltip => 'Engadir un elemento';
  @override
  String get listEmpty => 'Aínda non hai elementos';
  @override
  String get listDragHandleLabel => 'Cambiar a orde do elemento';
  @override
  String get shoppingListName => 'Lista da compra';
  @override
  String get checklistName => 'Lista de control';
  @override
  String get shoppingQuantityLabel => 'Cantidade';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Aínda non hai gravacións';
  @override
  String get audioRecord => 'Gravar';
  @override
  String get audioStop => 'Deter';
  @override
  String get audioPlay => 'Reproducir';
  @override
  String get audioDelete => 'Borrar a gravación';
  @override
  String get audioImport => 'Importar un ficheiro de audio';
  @override
  String get audioRecording => 'Gravando…';
  @override
  String get audioPermissionDenied =>
      'Permiso do micrófono denegado — é necesario para gravar.';
  @override
  String get newAudioNoteTitle => 'Nota de voz nova';
  @override
  String get newAudioNoteDefault => 'A miña gravación';
  @override
  String get showAudioTooltip => 'Mostrar as gravacións';
  @override
  String get audioMessageHint => 'Escribe unha nota…';
  @override
  String get audioSend => 'Enviar';
  @override
  String get audioRename => 'Cambiar o nome da gravación';
  @override
  String get audioDescriptionHint => 'Describe esta gravación…';
  @override
  String get audioEditDescription => 'Editar a descrición';
  @override
  String get audioCopyDescription => 'Copiar a descrición';
  @override
  String get audioDescriptionCopied => 'Descrición copiada';
  @override
  String get audioDeleteNote => 'Borrar a nota';
  @override
  String get audioEditNote => 'Editar a nota';
  @override
  String get audioPause => 'Pausa';
  @override
  String get audioSpeed => 'Velocidade de reprodución';
  @override
  String get audioEditTitle => 'Editar título';
  @override
  String get audioTitleHint => 'Título desta gravación…';
  @override
  String audioUntitled(int n) => 'Gravación $n';
  @override
  String get audioMoreActions => 'Máis accións';
  @override
  String get audioDiscardRecording => 'Descartar gravación';
  @override
  String get audioPauseRecording => 'Pausar a gravación';
  @override
  String get audioResumeRecording => 'Retomar a gravación';
  @override
  String get audioRecordingPaused => 'En pausa';
  @override
  String get audioSavingRecording => 'Gardando…';

  @override
  String get audioSlideUpToLock => 'Desliza cara arriba para bloquear';
  @override
  String get audioPlayFailed => 'Non se puido reproducir o audio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Nota rápida';
  @override
  String get trayOpen => 'Abrir Niman';
  @override
  String get trayQuit => 'Saír';
  @override
  String get closeToTrayTitle => 'Pechar na área de notificación';
  @override
  String get closeToTraySubtitle =>
      'O × da xanela agocha Niman e déixao en marcha, así os recordatorios '
      'seguen chegando. Sáese desde o menú da icona.';
  @override
  String get shortcutNewTodo => 'Tarefa nova';
  @override
  String get shortcutNewNote => 'Nota nova';
  @override
  String get shortcutNewList => 'Lista nova';
  @override
  String get shortcutNewAudio => 'Nota de voz nova';
  @override
  String get shortcutToggleSidebar => 'Mostrar ou ocultar o filtro';
  @override
  String get shortcutCloseTab => 'Pechar a nota actual';
  @override
  String get shortcutReopenTab => 'Reabrir a lapela pechada';
  @override
  String get shortcutNextTab => 'Seguinte nota aberta';
  @override
  String get shortcutPreviousTab => 'Nota aberta anterior';
  @override
  String get shortcutNoteBack => 'Atrás';
  @override
  String get shortcutNoteForward => 'Adiante';
  @override
  String get shortcutEditorSection => 'No editor';
  @override
  String get shortcutFormatSection => 'Formato';
  @override
  String get shortcutCursorSection => 'Cursor e selección';
  @override
  String get cursorWordLeft => 'Palabra á esquerda';
  @override
  String get cursorWordRight => 'Palabra á dereita';
  @override
  String get cursorRowStart => 'Inicio da fila';
  @override
  String get cursorRowEnd => 'Fin da fila';
  @override
  String get cursorLineStart => 'Inicio da liña';
  @override
  String get cursorLineEnd => 'Fin da liña';
  @override
  String get cursorNoteStart => 'Inicio da nota';
  @override
  String get cursorNoteEnd => 'Fin da nota';
  @override
  String get cursorParagraphUp => 'Parágrafo anterior';
  @override
  String get cursorParagraphDown => 'Parágrafo seguinte';
  @override
  String get cursorPageUp => 'Páxina arriba';
  @override
  String get cursorPageDown => 'Páxina abaixo';
  @override
  String get cursorDeleteWordBefore => 'Borrar a palabra anterior';
  @override
  String get cursorDeleteWordAfter => 'Borrar a palabra seguinte';
  @override
  String get cursorDeleteToLineStart => 'Borrar ata o inicio da liña';
  @override
  String get cursorDeleteToLineEnd => 'Borrar ata o fin da liña';
  @override
  String cursorSelect(String what) => 'Seleccionar: $what';
  @override
  String get shortcutFind => 'Buscar';
  @override
  String get shortcutReplace => 'Buscar e substituír';
  @override
  String get shortcutSavingNote =>
      'Os cambios gárdanse automaticamente, polo que non hai atallo para '
      'gardar.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Cargando…';
  @override
  String get noteStatusSaving => 'Gardando…';
  @override
  String get noteStatusUnsaved => 'Sen gardar';
  @override
  String get noteStatusSaved => 'Gardado';
  @override
  String get noteStatusError => 'Erro';
  @override
  String get noteStatusSaveFailed => 'Sen gardar · tentar de novo';
  @override
  String get noteSaveFailedSnack =>
      'Non se puido gardar a nota. Niman tentarao de novo.';
  @override
  String get noteStatusGone => 'Non está no disco · gardar de novo';
  @override
  String get noteGoneSnack =>
      'Esta nota xa non está no disco. O seu texto consérvase aquí: '
      'toca o estado para gardala de novo.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Non se puido gardar «$name». O seu texto consérvase na memoria.';
  @override
  String get noteChangedOnDisk =>
      'Outro programa cambiou esta nota. Esa versión gardouse no historial.';
  @override
  String get noteNotText =>
      'Este ficheiro non é unha nota de texto, así '
      'que Niman non pode amosalo aquí.';
  @override
  String get noteReadAsWindows1252 =>
      'Este ficheiro non está en UTF-8, así que se leu como Windows-1252. Ao '
      'gardalo escribirase en UTF-8.';
  @override
  String get noteLoadFailed => 'Non se puido abrir esta nota.';
  @override
  String get noteLoadMissing => 'O ficheiro desta nota xa non está no disco.';
  @override
  String get noteLoadDenied => 'Niman non ten permiso para ler esta nota.';
  @override
  String get noteLoadLocked =>
      'Outro programa está a usar esta nota. Téntao de novo nun momento.';
  @override
  String wordCount(int count) => count == 1 ? '1 palabra' : '$count palabras';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Obxectivo de palabras: $count / $goal';
  @override
  String get outlineTooltip => 'Estrutura';
  @override
  String get outlineNoHeadings => 'Non hai títulos';
  @override
  String get outlineNoTitle => '(sen título)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Negrado';
  @override
  String get toolbarItalic => 'Itálica';
  @override
  String get toolbarStrikethrough => 'Rachado';

  @override
  String get toolbarHighlight => 'Resaltado';
  @override
  String get toolbarSuperscript => 'Superíndice';
  @override
  String get toolbarUnderline => 'Sobralinhado';
  @override
  String get toolbarLink => 'Enlace';
  @override
  String get toolbarCode => 'Bloque de código';
  @override
  String get toolbarImage => 'Inserir imaxe';
  @override
  String get toolbarTable => 'Táboa';

  @override
  String get toolbarColumns => 'Columnas';

  @override
  String get columnsLeft => 'Columna esquerda';

  @override
  String get columnsRight => 'Columna dereita';
  @override
  String get tableRow => 'Fila';
  @override
  String get tableColumn => 'Columna';
  @override
  String get tableAddRowAbove => 'Inserir fila enriba';
  @override
  String get tableAddRowBelow => 'Inserir fila debaixo';
  @override
  String get tableMoveRowUp => 'Subir fila';
  @override
  String get tableMoveRowDown => 'Baixar fila';
  @override
  String get tableDuplicateRow => 'Duplicar fila';
  @override
  String get tableDeleteRow => 'Eliminar fila';
  @override
  String get tableAddColumnLeft => 'Inserir columna á esquerda';
  @override
  String get tableAddColumnRight => 'Inserir columna á dereita';
  @override
  String get tableMoveColumnLeft => 'Mover columna á esquerda';
  @override
  String get tableMoveColumnRight => 'Mover columna á dereita';
  @override
  String get tableAlignLeft => 'Aliñar á esquerda';
  @override
  String get tableAlignCenter => 'Centrar';
  @override
  String get tableAlignRight => 'Aliñar á dereita';
  @override
  String get tableDuplicateColumn => 'Duplicar columna';
  @override
  String get tableDeleteColumn => 'Eliminar columna';
  @override
  String get tableSortAscending => 'Ordenar pola columna (A → Z)';
  @override
  String get tableSortDescending => 'Ordenar pola columna (Z → A)';
  @override
  String get tableAddRow => 'Engadir fila';
  @override
  String get tableAddColumn => 'Engadir columna';
  @override
  String get cheatsheetTitle => 'Guía rápida de Markdown';
  @override
  String get cheatsheetCopy => 'Copiar';
  @override
  String get cheatsheetCopied => 'Copiado';
  @override
  String get copyCode => 'Copiar o código';
  @override
  String get codeCopied => 'Código copiado';
  @override
  String get cheatsheetInsert => 'Inserir na nota';
  @override
  String get cheatHeadings => 'Títulos';
  @override
  String get cheatEmphasis => 'Negra, cursiva, riscado';
  @override
  String get cheatHtmlFormats => 'Subliñado, superíndice, subíndice';
  @override
  String get cheatLists => 'Listas';
  @override
  String get cheatChecklists => 'Listas de verificación';
  @override
  String get cheatQuotes => 'Citas';

  @override
  String get cheatCallouts => 'Destacados';
  @override
  String get cheatLinks => 'Ligazóns';
  @override
  String get cheatWikilinks => 'Ligazóns a notas';
  @override
  String get cheatEmbeds => 'Imaxes e incrustacións';
  @override
  String get cheatTags => 'Etiquetas';
  @override
  String get cheatInlineCode => 'Código nunha frase';
  @override
  String get cheatCodeBlocks => 'Bloques de código';
  @override
  String get cheatMath => 'Matemáticas';
  @override
  String get cheatTables => 'Táboas';

  @override
  String get cheatColumns => 'Columnas';
  @override
  String get cheatFootnotes => 'Notas ao pé';
  @override
  String get cheatRule => 'Liña horizontal';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadatos EPUB';
  @override
  String get cheatTemplates => 'Marcadores dos modelos';
  @override
  String get menuAddLink => 'Engadir ligazón';
  @override
  String get menuAddExternalLink => 'Engadir ligazón externa';
  @override
  String get menuOpenLink => 'Abrir a ligazón';
  @override
  String get menuCopyLink => 'Copiar a ligazón';
  @override
  String get menuFormat => 'Formato';
  @override
  String get menuParagraph => 'Parágrafo';
  @override
  String get menuInsert => 'Inserir';
  @override
  String get menuBody => 'Texto normal';
  @override
  String get formatSubscript => 'Subíndice';
  @override
  String get formatInlineCode => 'Código';
  @override
  String get insertFootnote => 'Nota ao pé';
  @override
  String get insertCallout => 'Cadro destacado';
  @override
  String get insertRule => 'Liña horizontal';
  @override
  String get insertCodeBlock => 'Bloque de código';
  @override
  String get insertMathBlock => 'Bloque matemático';
  @override
  String get menuHeadingWord => 'Título';
  @override
  String get toolbarHeading => 'Título';
  @override
  String get toolbarList => 'Lista';
  @override
  String get toolbarOrderedList => 'Lista numerada';
  @override
  String get toolbarChecklist => 'Lista de verificación';
  @override
  String get toolbarQuote => 'Cita';
  @override
  String get toolbarIndent => 'Sangrar';
  @override
  String get toolbarOutdent => 'Desfacer sangría';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Ferramentas';
  @override
  String get formatPanelOpen => 'Panel de formato';
  @override
  String get toolbarInlineMath => 'Fórmula en liña';
  @override
  String get toolbarEmbedNote => 'Incrustar unha nota';
  @override
  String get formatPanelBack => 'Volver ao teclado';
  @override
  String get formatPanelBody => 'Texto';
  @override
  String get formatPanelImage => 'Imaxe';
  @override
  String get formatPanelNoImage =>
      'Fóra dunha biblioteca non hai onde copiar a imaxe';
  @override
  String get editorToolsTitle => 'Ferramentas do editor';
  @override
  String get toolCountListTitle => 'Contar unha lista';
  @override
  String get toolCountListSubtitle =>
      'Suma o que enumeran as filas, como lista de verificación';
  @override
  String get toolCountListNeedsList =>
      'Esta nota non ten ningunha lista que contar';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Ler cada fila como';
  @override
  String get tallyCutDash => 'Nome - valores';
  @override
  String get tallyCutColon => 'Nome: valores';
  @override
  String get tallyCutCommas => 'Valores separados por comas';
  @override
  String get tallyCutWhole => 'Toda a fila, como un só valor';
  @override
  String get tallySortLabel => 'Orde';
  @override
  String get tallySortCount => 'Primeiro os máis frecuentes';
  @override
  String get tallySortAlphabetical => 'Alfabético';
  @override
  String get tallySortFirstSeen => 'Segundo a lista';
  @override
  String get tallyInsert => 'Inserir';
  @override
  String get tallyUpdate => 'Actualizar';
  @override
  String get tallyNothingToCount => 'Aquí non hai nada que contar';
  @override
  String get headingDialogTitle => 'Nivel do título';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Barra de ferramentas do editor';
  @override
  String get toolbarSettingsHint =>
      'Arrastra para cambiar a orde; o ollo mostra ou oculta un botón.';
  @override
  String get toolbarShowButton => 'Mostrar';
  @override
  String get toolbarHideButton => 'Ocultar';
  @override
  String get toolbarResetOrder => 'Restaurar o predeterminado';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Mostrar a previsualización';
  @override
  String get showEditorTooltip => 'Mostrar o editor';
  @override
  String get noteModeEdit => 'Editar';
  @override
  String get noteModeRead => 'Ler';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Buscar nas notas';
  @override
  String get searchModeWords => 'Palabras';
  @override
  String get searchModeContains => 'Contén';
  @override
  String get searchEmptyHint =>
      'Escribe para buscar na biblioteca. Engade filtros como #etiqueta, '
      'in:cartafol ou status:draft; o botón ? mostra a sintaxe';
  @override
  String get searchTooShortHint => 'Escribe como mínimo 2 caracteres';
  @override
  String get searchBooksTitle => 'Buscar dentro de PDF e libros';
  @override
  String get searchBooksSubtitle =>
      'Le en segundo plano o texto dos PDF e EPUB da biblioteca para '
      'que a busca poida atopalo. Leva de minutos a horas, e as '
      'palabras gárdanse nun ficheiro só neste dispositivo.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Libros lidos: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Non se puideron ler: $count';
  @override
  String get searchBooksNone => 'Non hai ningún PDF nin EPUB na biblioteca';
  @override
  String get searchNoMatches => 'Sen coincidencias';
  @override
  String get searchLoadMore => 'Mostrar máis';
  @override
  String get searchFiltersTooltip => 'Filtros';
  @override
  String get searchFilterTag => 'Etiqueta';
  @override
  String get searchFilterFolder => 'Cartafol';
  @override
  String get searchFilterModifiedSince => 'Modificada desde';
  @override
  String get searchFilterModifiedBefore => 'Modificada antes de';
  @override
  String get searchFilterCreatedSince => 'Creada desde';
  @override
  String get searchFilterCreatedBefore => 'Creada antes de';
  @override
  String get searchFilterHasLinks => 'Ten ligazóns';
  @override
  String get searchFilterHasTasks => 'Ten tarefas pendentes';
  @override
  String get searchFilterType => 'Tipo de nota';
  @override
  String get searchFilterLinksTo => 'Liga con';
  @override
  String get searchOrderRelevance => 'Relevancia';
  @override
  String get searchHelpTitle => 'Sintaxe da busca';
  @override
  String get searchHelpWords =>
      'As dúas palabras; a última tamén como inicio de palabra';
  @override
  String get searchHelpPhrase => 'A frase exacta';
  @override
  String get searchHelpNot => 'Sen a palabra';
  @override
  String get searchHelpOr => 'Unha ou outra (OR en maiúsculas)';
  @override
  String get searchHelpTag => 'Ten a etiqueta';
  @override
  String get searchHelpField =>
      'Campo do frontmatter (tamén vale status = draft)';
  @override
  String get searchHelpFolder => 'Dentro do cartafol';
  @override
  String get searchHelpDates =>
      'Modificada ou creada: un ano, un mes ou un día, con > < >= <=';
  @override
  String get searchHelpCompare =>
      'notas polo número ou a data dunha propiedade, tamén 18..30';
  @override
  String get searchHelpSort =>
      'na orde dunha propiedade; co menos, primeiro os maiores';
  @override
  String get searchHelpLinks => 'Ten unha ligazón a outra nota';
  @override
  String get searchHelpType => 'Notas deste tipo';
  @override
  String get searchHelpLinksTo => 'Notas que ligan coa nota';
  @override
  String get searchHelpNotes =>
      'OR une dúas palabras ou dous filtros; entre unha palabra e un filtro é '
      'só a palabra OR.';
  @override
  String get searchInFolderAction => 'Buscar neste cartafol';
  @override
  String get searchRecentTitle => 'Buscas recentes';
  @override
  String get searchSavedTitle => 'Buscas gardadas';
  @override
  String get searchRemoveRecent => 'Quitar das buscas recentes';
  @override
  String get searchSaveQuery => 'Gardar esta busca';
  @override
  String get searchUnsaveQuery => 'Quitar das buscas gardadas';
  @override
  String get searchSavedMoveToTop => 'Mover ao principio';
  @override
  String get searchStop => 'Parar';
  @override
  String searchScanning(int scanned, int total) =>
      'Buscando… $scanned de $total notas';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Mostrando os primeiros $shown de $total';
  @override
  String searchTasksAndEvents(int count) => 'Tarefas e eventos · $count';
  @override
  String searchInBooks(int count) => 'En libros · $count';
  @override
  String searchBookPage(String page) => 'Páxina $page';
  @override
  String searchNotes(int count) => 'Notas · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 coincidencia' : '$count coincidencias';
  @override
  String searchMatchesAtLeast(int count) => '$count+ coincidencias';
  @override
  String get searchMatchesFurther => 'Coincidencias máis adiante';
  @override
  String get searchLookingInIndex => 'Buscando nas palabras do índice…';
  @override
  String get searchInsideWords =>
      'Non se atoparon palabras completas: móstranse '
      'coincidencias dentro de palabras';
  @override
  String get searchNoWholeWords => 'Non se atoparon palabras completas';
  @override
  String get searchInsideWordsScan =>
      'Buscar dentro de palabras (le todas as notas)';
  @override
  String searchDidYouMean(String text) => 'Querías dicir $text?';
  @override
  String searchGoal(String scope) => 'Obxectivo $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Substituír…';
  @override
  String get replaceInNoteAction => 'Substituír nesta nota…';
  @override
  String get replaceInThisNote => 'Substituír nesta nota';
  @override
  String get replaceWithLabel => 'Substituír por';
  @override
  String get replaceCaseSensitive => 'Sensibilidade a maiúsculas/minúsculas';
  @override
  String get replaceWholeWordsHint =>
      'só se substitúen as coincidencias exactas de palabras completas';
  @override
  String get replaceConfirm => 'Substituír';
  @override
  String get replaceCancel => 'Pechar';
  @override
  String get replaceUnavailable => 'A substitución non está dispoñible agora';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'substitúese cada aparición do texto, tamén dentro das palabras';
  @override
  String get replaceRegexHint =>
      r'a expresión lese liña a liña; $1 insire un grupo';
  @override
  String replaceRegexInvalid(String message) =>
      'Expresión non válida: $message';

  @override
  String get replaceRegexEmpty =>
      'A expresión pode non coincidir con ningún texto e substituiría en '
      'todas partes: fai que coincida con algún texto';
  @override
  String replaceScopeCapped(int count) =>
      'nas primeiras $count notas atopadas: a vista previa detense aí, a '
      'substitución chega a todas as notas';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Buscar na nota';
  @override
  String get editorFindHint => 'Buscar';
  @override
  String get editorReplaceHint => 'Substituír';
  @override
  String get editorFindCaseTooltip => 'Sensibilidade a maiúsculas/minúsculas';
  @override
  String get editorFindWholeWordTooltip => 'Palabra completa';
  @override
  String get editorFindRegexTooltip => 'Expresión regular';
  @override
  String get editorFindInSelectionTooltip => 'Na selección';
  @override
  String get editorFindPreserveCaseTooltip => 'Conservar maiúsculas';
  @override
  String get editorFindInvalidPattern => 'Patrón non válido';
  @override
  String get editorFindPreviousTooltip => 'Coincidencia anterior';
  @override
  String get editorFindNextTooltip => 'Coincidencia seguinte';
  @override
  String get editorFindCloseTooltip => 'Pechar a busca';
  @override
  String get readerFindListTooltip => 'Todas as coincidencias';
  @override
  String get readerContentsFilter => 'Filtrar títulos';
  @override
  String get editorFindReplaceModeTooltip => 'Modo de substitución';
  @override
  String get editorReplaceOneTooltip => 'Substituír esta coincidencia';
  @override
  String get editorReplaceAllTooltip => 'Substituír todas as coincidencias';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Etiquetas';
  @override
  String get tagsTitle => 'Etiquetas';
  @override
  String get tagsEmpty =>
      'Aínda non hai etiquetas — engade unha #etiqueta ou etiquetas no '
      'frontmatter';
  @override
  String get tagsBackTooltip => 'Volver á busca';
  @override
  String get tagsNotesEmpty => 'Non hai notas con esta etiqueta';
  @override
  String tagsNotesCapped(int limit) =>
      'Só se mostran as primeiras $limit — busca a etiqueta para limitar';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Renomear etiqueta';
  @override
  String get tagRenameField => 'Nome novo';
  @override
  String tagRenameCount(int notes) => 'Reescribiranse $notes nota(s)';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag xa existe: as dúas etiquetas fusionaranse';
  @override
  String get tagRenameMergeAction => 'Fusionar';
  @override
  String get tagRenameInvalid =>
      'Unha etiqueta compónse de letras, díxitos, _ e -, con / entre as partes';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Renomeada a #$tag en $notes nota(s)';
  @override
  String tagRenameFailed(int failed) => ' ($failed non se puideron escribir)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'O título "$from" agora é "$to": actualizar as ligazóns en $notes '
      'nota(s)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Renomeáronse $headings títulos: actualizar as ligazóns en $notes '
      'nota(s)?';
  @override
  String get headingLinksUpdate => 'Actualizar ligazóns';
  @override
  String headingLinksDone(int notes) =>
      'Ligazóns actualizadas en $notes nota(s)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Mencións sen ligazón';
  @override
  String get unlinkedMentionsEmpty =>
      'Ningunha outra nota menciona esta sen ligazón';
  @override
  String get unlinkedMentionsLink => 'Ligar';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Non se encontrou o enlace';
  @override
  String get headingNotFoundTitle => 'Non se encontrou o título';
  @override
  String get blockNotFoundTitle => 'Non se encontrou o bloque';
  @override
  String get ambiguousLinkTitle => 'Varias notas coinciden';
  @override
  String get linksToNoteTitle => 'Ligazóns a esta nota';
  @override
  String get linksToNoteEmpty => 'Ningunha nota liga aquí aínda';
  @override
  String get linksToNoteEmbed => 'incrustada';
  @override
  String get linksToNoteFurther => 'Mencionada máis abaixo';
  @override
  String linksUpdating(int done, int total) =>
      'Actualizando ligazóns: $done de $total';
  @override
  String get openLinkFailed => 'Non se puido abrir o enlace';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'A nota non existe';
  @override
  String missingNoteDialogBody(String path) => 'Crear «$path»?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Feitas';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Todas as datas';
  @override
  String get todoFilter => 'Filtrar';
  @override
  String get todoNoTokens => 'Sen tokens nesta lista';
  @override
  String get todoEmptyOpen => 'Aínda non hai tarefas abertas';
  @override
  String get todoEmptyFiltered => 'Ningunha tarefa coincide';
  @override
  String get todoTitle => 'Por facer';
  @override
  String get todoAddTooltip => 'Engadir tarefa';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'O formato todo.txt';
  @override
  String get todoHelpTooltip => 'Información do formato';
  @override
  String get todoHelpIntro =>
      'As túas tarefas son un ficheiro de texto normal, unha tarefa por '
      'liña. Niman escribe a sintaxe por ti, pero nada se oculta: podes '
      'editar o ficheiro en calquera editor e Niman volta a lêlo.';
  @override
  String get todoHelpFilesTitle => 'Os dous ficheiros';
  @override
  String get todoHelpFilesBody =>
      'As tarefas abertas viven en todo.txt na raíz da biblioteca. '
      'Completa unha e a liña móvese a done.txt, así todo.txt mantense '
      'curto. Se unha liña completada volta a caer en todo.txt, Niman '
      'arxiva na próxima vez que lea os ficheiros.';
  @override
  String get todoHelpLineTitle => 'A anatomía dunha liña';
  @override
  String get todoHelpLineBody =>
      'Todo antes da descrición é opcional e debe vir nesta orde:';
  @override
  String get todoHelpDoneBody =>
      'Marca a tarefa como feita. Niman engádela cando marcas a caixa de '
      'verificación.';
  @override
  String get todoHelpPriority => '(A) a (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioridade. A é a máis alta. Muéstrase como insignia na lista.';
  @override
  String get todoHelpDatesBody =>
      'A data de completado e despois a data de creación. Con só unha '
      'data, é a data de creación, salvo que a liña comece con x.';
  @override
  String get todoHelpTokensTitle => 'Proxectos, contextos e etiquetas';
  @override
  String get todoHelpTokensBody =>
      'En toda a descrición, unha palabra con calquera destes prefíxos '
      'convértese nunha pastilla que se pode filtrar. Nada está '
      'predefinido: un token existe en tanto o escribes.';
  @override
  String get todoHelpProjectBody =>
      'O que a tarefa pertence, por exemplo +cociña ou +traballo.';
  @override
  String get todoHelpContextBody =>
      'Onde ou como a fas, por exemplo @casa ou @reunións.';
  @override
  String get todoHelpHashtagBody =>
      'Unha etiqueta libre, para todo o que non cubren as outras dúas.';
  @override
  String get todoHelpTagsTitle => 'Datas e lembranzas';
  @override
  String get todoHelpTagsBody =>
      'Estas son etiquetas clave:valor. Niman escríbeas desde o diálogo '
      'de tarefas e léas onde aparezan na liña.';
  @override
  String get todoHelpDueBody =>
      'O prazo. Controla a insignia de cor e os filtros de data.';
  @override
  String get todoHelpRemBody =>
      'Cando se debe enviar unha notificación, no teu horario local. '
      'Dispara cando a pantalla está apagada e a app pechada.';
  @override
  String get todoHelpRemDesktop =>
      'No escritorio, Niman debe estar en execución cando chegue a '
      'hora: a lembranza muéstrase mentres a app está aberta e nada '
      'dispara cando está pechada.';
  @override
  String get todoHelpOtherBody =>
      'Conservado exactamente como está escrito, para que as etiquetas '
      'doutros apps de todo.txt sobrevivan unha viaxe. Niman non actúa '
      'sobre elas, rec: included: unha tarefa recorrente non se repite '
      'aínda.';
  @override
  String get todoHelpEditTitle => 'Edición fóra de Niman';
  @override
  String get todoHelpEditBody =>
      'Unha tarefa que non tocaste escríbese de novo byte a byte, '
      'espazos extraños incluídos. Edita unha liña e Niman reescribe '
      'xusto esa liña no seu formato canónico e deixa o resto do '
      'ficheiro intacto.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Engadir tarefa';
  @override
  String get todoEditTitle => 'Editar tarefa';
  @override
  String get todoDescriptionHint => 'Descrición';
  @override
  String get todoCancel => 'Cancelar';
  @override
  String get todoSave => 'Gardar';
  @override
  String get todoEditAction => 'Editar';
  @override
  String get todoDeleteAction => 'Borrar';
  @override
  String get todoSetDue => 'Fixar vencemento';
  @override
  String get todoDueTomorrow => 'Mañá';
  @override
  String get todoDueNextWeek => 'Dentro dunha semana';
  @override
  String get todoPickDate => 'Escoller data…';
  @override
  String get todoQuickAddHint =>
      'Engadir unha tarefa — +proxecto @contexto due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Atrasada';
  @override
  String get todoDueToday => 'Hoxe';
  @override
  String get todoDueNext7 => 'Próximos 7 días';
  @override
  String get todoDueNoDate => 'Sen data';
  @override
  String get todoSectionLater => 'Máis adiante';
  @override
  String todoSectionPriority(String letter) => 'Prioridade $letter';
  @override
  String get todoSectionNoPriority => 'Sen prioridade';
  @override
  String get todoClearFilters => 'Limpar';
  @override
  String todoFilteredCount(int shown, int total) => '$shown de $total';
  @override
  String todoFilterActive(int count) => 'Filtrar · $count';
  @override
  String todoDoneOn(String date) => 'Feita $date';
  @override
  String get todoRowDue => 'Caduca';
  @override
  String get todoRowDueToday => 'Caduca hoxe';
  @override
  String get todoSortTooltip => 'Ordenar';
  @override
  String get todoSortDue => 'Data límite';
  @override
  String get todoSortPriority => 'Prioridade';
  @override
  String get todoSortCreation => 'Data de creación';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ninguna';
  @override
  String get todoMorePriorities => 'Máis…';
  @override
  String get todoPriorityTitle => 'Prioridade';
  @override
  String get todoNoDueDate => 'Sen data límite';
  @override
  String get todoNoReminder => 'Sen lembranza';
  @override
  String get todoAddProject => '+ Proxecto';
  @override
  String get todoAddContext => '@ Contexto';
  @override
  String get todoAddHashtag => '# Etiqueta';
  @override
  String get todoColumnProjects => 'Proxectos';
  @override
  String get todoColumnContexts => 'Contextos';
  @override
  String get todoColumnTags => 'Etiquetas';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Lembranzas de tarefas';
  @override
  String get todoReminderChannelDescription =>
      'Notificacións programadas para tarefas con hora de lembranza.';
  @override
  String get todoReminderBody => 'Lembranza de tarefa';
  @override
  String get todoReminderFallbackTitle => 'Lembranza de tarefa';
  @override
  String get todoReminderBlocked =>
      'As notificacións están desactivadas, polo que as lembranzas non '
      'se mostran.';
  @override
  String get todoReminderBattery =>
      'A optimización de batería está activada para Niman. O sistema '
      'pode poñer a app en suspensión e perder lembranzas pendentes.';
  @override
  String get todoReminderInexact =>
      'Este dispositivo non permite alarmas exactas, polo que unha '
      'lembanza pode chegar uns minutos máis tarde cando a pantalla está '
      'apagada.';
  @override
  String get reminderShowTokensTitle =>
      'Etiquetas nas notificacións de lembranza';
  @override
  String get reminderShowTokensSubtitle =>
      'Mantén +proxecto, @contexto e #etiqueta na notificación. Se está '
      'desactivado, só o texto da tarefa.';
  @override
  String get todoReminderFixAction => 'Abrir a configuración';
  @override
  String get todoReminderDismissAction => 'Descartar';
  @override
  String get todoReminderDue => 'Caducidade';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'De acordo';
  @override
  String get actionCancel => 'Cancelar';
  @override
  String get actionDownload => 'Descargar';
  @override
  String get actionCreate => 'Crear';
  @override
  String get actionNew => 'Nova';
  @override
  String get actionSave => 'Gardar';
  @override
  String get actionClear => 'Limpar';
  @override
  String get actionChoose => 'Escoller';
  @override
  String get actionDelete => 'Borrar';
  @override
  String get actionRename => 'Cambiar o nome';
  @override
  String get renameNameInvalid =>
      'O nome contén un carácter que o sistema de ficheiros rexeita.';
  @override
  String renameNameTaken(String name) => 'Este cartafol xa ten «$name».';
  @override
  String get actionMove => 'Mover';
  @override
  String get actionDuplicate => 'Duplicar';
  @override
  String get saveAndClose => 'Gardar e pechar';
  @override
  String get closeUnsavedTitle => 'Cambios sen gardar';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” ten cambios aínda non gardados. '
          'Gardalos antes de pechar?';
    }
    return '${names.length} notas teñen cambios aínda non gardados. '
        'Gardalos antes de pechar?';
  }

  @override
  String get closeSaveFailed => 'Non se puido gardar; segue aberta.';
  @override
  String get actionRestore => 'Restaurar';
  @override
  String get actionEmpty => 'Limpar';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Ocultar o panel lateral';
  @override
  String get showSidebarTooltip => 'Mostrar o panel lateral';
  @override
  String get windowMinimizeTooltip => 'Minimizar';
  @override
  String get windowMaximizeTooltip => 'Maximizar';
  @override
  String get windowRestoreTooltip => 'Restaurar';
  @override
  String get windowCloseTooltip => 'Pechar';
  @override
  String get tabFiles => 'Notas';
  @override
  String get tabSearch => 'Buscar';
  @override
  String get tabSettings => 'Configuración';
  @override
  String get quickNoteTitle => 'Nota rápida';
  @override
  String get treeEmpty => 'Aínda non hai notas';
  @override
  String get railHidePlace => 'Agochar da barra';
  @override
  String get emptyLibraryTitle => 'Aquí aínda non hai nada';
  @override
  String get emptyLibraryBody =>
      'Cada nota é un ficheiro Markdown no cartafol que escolliches.';
  @override
  String get emptyLibraryWrite => 'Escribir a primeira nota';
  @override
  String get emptyLibraryWriteHint => 'Ponlle nome e comeza a escribir';
  @override
  String get emptyLibraryImportFolderHint => 'Tamén un vault de Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Importar desde Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Desde o ficheiro exportado';
  @override
  String get selectANote => 'Escoller unha nota';
  @override
  String get showListTooltip => 'Mostrar a lista';
  @override
  String get editRawTooltip => 'Editar a bruto';

  @override
  String get sortLastModified => 'Última modificación';

  @override
  String get sortDateCreated => 'Data de creación';

  @override
  String get sortSize => 'Tamaño';

  @override
  String get sortAscending => 'Ascendente';

  @override
  String get sortDescending => 'Descendente';
  @override
  String get viewList => 'Lista';
  @override
  String get viewGrid => 'Grella';
  @override
  String get viewGroup => 'Vista';
  @override
  String get folderUpTooltip => 'Arriba (Alt+Arriba)';
  @override
  String get breadcrumbMoreTooltip => 'Máis cartafoles';
  @override
  String get libraryCrumb => 'Biblioteca';
  @override
  String folderEmpty(String name) => 'Aínda nada en $name';
  @override
  String get folderEmptyHint =>
      'Toca + para crear aquí unha nota ou un cartafol.';
  @override
  String get newNoteTitle => 'Nota nova';
  @override
  String get newItemTooltip => 'Novo';
  @override
  String get closeMenuTooltip => 'Pechar';
  @override
  String get shellActionFailed => 'Non se puido rematar a acción';
  @override
  String get newFolderTitle => 'Cartafol novo';
  @override
  String get newNoteSameFolder => 'Nova nota no mesmo cartafol';
  @override
  String get newFromTemplateSameFolder => 'Nova desde modelo no mesmo cartafol';
  @override
  String trashOriginalPath(String path) => 'estaba en $path';
  @override
  String get trashOriginalRoot => 'estaba na ra\u00edz da biblioteca';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 elemento' : '$count elementos';
  @override
  String get newNoteHere => 'Nota nova aquí';
  @override
  String get newAudioNoteHere => 'Nota de voz nova aquí';
  @override
  String get newSlidesHere => 'Nova presentación aquí';
  @override
  String get newFlashcardsHere => 'Tarxetas novas aquí';
  @override
  String get newFolderHere => 'Cartafol novo aquí';
  @override
  String get newListNoteTitle => 'Nota de lista nova';
  @override
  String get newListNoteDefault => 'A miña lista';
  @override
  String get setAsQuickNote => 'Establecer como nota rápida';
  @override
  String get currentQuickNote => 'Nota rápida actual';
  @override
  String pinnedSectionCount(int count) => 'Fixadas · $count';
  @override
  String get templateFolderTitle => 'Cartafol de plantillas';
  @override
  String get newFromTemplateTitle => 'Nova desde unha plantilla';
  @override
  String get newFromTemplateHere => 'Nova desde unha plantilla aquí';
  @override
  String get templateOpenFailed => 'Non se puido abrir o modelo';
  @override
  String get templateFormTitle => 'Encher a plantilla';
  @override
  String get templateFormBacklink => 'Enlazado desde';
  @override
  String get templateFormNoNote => 'Sen nota';
  @override
  String get templateFormPickNote => 'Escoller a nota';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Marcapases da plantilla';
  @override
  String get templateHelpSubtitle =>
      'Data, título e os demais valores por cubrir';
  @override
  String get quickNoteSubtitle => 'A nota que abre a pestana Nota rápida';
  @override
  String get listFolderSubtitle => 'As listas novas de tarefas';
  @override
  String get templateFolderSubtitle => 'A orixe de «Nova desde modelo»';
  @override
  String get attachmentsFolderSubtitle => 'Imaxes e audio inseridos nunha nota';
  @override
  String get templateHelpIntro =>
      'Unha plantilla é unha nota normal con furados. Crear unha nota '
      'desde ela copia o texto e enche os furados.';
  @override
  String get templateHelpUnknown =>
      'Un marcapase que Niman non coñece consérvase exactamente como '
      'está escrito, polo que un erro ortográfico aparece na nota en '
      'vez de romper silenciosamente unha liña.';
  @override
  String get templateHelpValuesTitle => 'Valores';
  @override
  String get templateHelpTitleBody => 'O nome co que se debe crear a nota.';
  @override
  String get templateHelpDateBody =>
      'Hoxe, e a hora actual. Ambos aceptan un formato: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Data e hora xuntas.';
  @override
  String get templateHelpUuidBody =>
      'Un identificador novo, un diferente por aparición.';
  @override
  String get templateHelpCounterBody =>
      'Un número que conta por nome, conservado entre reinicios: a '
      'primeira nota escribe 1, a seguinte 2. O mesmo nome nunha nota '
      'escribe o mesmo número; combínalo con |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Pon o cursor aquí cando se crea a nota; o marcador non se escribe. '
      'O primeiro marcador gaña, sen filtros, só notas novas — e o '
      'teclado ábrese tamén co enfoque automático desactivado.';
  @override
  String get templateHelpDatesTitle => 'Escribir unha data';
  @override
  String get templateHelpDatesBody =>
      'Estes representan partes da data nun formato. Todo o que non é '
      'iso é literal, e o texto entre comiñas simples é literal tamén. '
      'Os nomes de mes e de día da semana seguen o idioma da app.';
  @override
  String get templateHelpYear => 'o ano: 2026, 26';
  @override
  String get templateHelpMonth => 'o mes: 03, 3, marzo, mar';
  @override
  String get templateHelpDay => 'o día: 09, 9, luns, lu';
  @override
  String get templateHelpTime => 'horas, minutos, segundos';
  @override
  String get templateHelpWeek => 'a semana ISO e o trimestre: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtros';
  @override
  String get templateHelpFiltersBody =>
      'Un valor pode ir seguido de filtros, aplicados da esquerda á '
      'dereita.';
  @override
  String get templateHelpCaseBody =>
      'Maiúsculas, minúsculas, e a primeira letra de cada palabra — unha '
      'palabra que ti escribiches con inicial en maiúscula non se toca.';
  @override
  String get templateHelpSlugBody =>
      'A forma de enlace do texto, para construir un enlace wiki.';
  @override
  String get templateHelpPadBody =>
      'Recorta as pontas; enche de ceros ata un ancho; usa unha '
      'alternativa cando o valor está baleiro.';
  @override
  String get templateHelpShiftBody =>
      'Mover unha data por días, semanas, meses ou anos — a '
      'conferencia da semana que vén, o ficheiro do mes pasado.';
  @override
  String get templateHelpSnapBody =>
      'Fixar unha data ao comezo ou final da semana, do mes ou do ano.';
  @override
  String get templateHelpAskTitle => 'Preguntarte algo';
  @override
  String get templateHelpAskBody =>
      'Un formulario muéstrase antes de crear a nota, un campo por '
      'pregunta — e un para o enlace inverso, cando a plantilla queira. '
      'A mesma etiqueta dúas veces é unha pregunta, e a súa resposta '
      'enche todas as aparicións — o cartafol e o nome de ficheiro '
      'incluídos.';
  @override
  String get templateHelpAskFieldBody =>
      'Un campo para escribir; o texto despois do segundo punto e coma '
      'é como comeza.';
  @override
  String get templateHelpChoiceBody =>
      'Unha selección dunha lista, separada por comas.';
  @override
  String get templateHelpWhereTitle => 'Onde cae a nota';
  @override
  String get templateHelpWhereBody =>
      'Estas non son texto: son instrucións, e viven nun bloque niman: no '
      'propio frontmatter da plantilla. O bloque execútase e elimínase '
      'despois, polo que nunca se mostra na nota. O seu valor pode '
      'contener marcapases.';
  @override
  String get templateHelpFolderBody =>
      'O cartafol onde se crea a nota, creado se non existe. Sen iso, a '
      'nota cae onde estabas.';
  @override
  String get templateHelpFilenameBody =>
      'Que se chama a nota. Unha plantilla que di iso non se lle pide '
      'un nome.';
  @override
  String get templateHelpAppendBody =>
      'Engadir á nota se xa está, en vez de crear outra. Iso é o que fai '
      'que un mes de reunións sexa un só ficheiro.';
  @override
  String get templateHelpOpenBody =>
      'Que pasa cando a nota existe: o editor (predeterminado), a '
      'previsualización, ou nada — a nota archívase e quedas onde '
      'estabas.';
  @override
  String get templateHelpAroundTitle => 'Donde veu';
  @override
  String get templateHelpParentBody =>
      'Unha nota que escolles no formulario, que se ofrece na pantalla; '
      'escribe [[{{parent}}]] para un enlace de volta.';
  @override
  String get templateHelpFolderValueBody => 'O cartafol onde caeu a nota.';
  @override
  String get templateHelpProjectBody =>
      'O cartafol do proxecto no que se crea a nota; baleiro fóra dun '
      'proxecto.';
  @override
  String get templateHelpClipboardBody =>
      'Que hai no portapapeis, e a selección do editor cando a nota '
      'comezou desde unha.';
  @override
  String get templateHelpIncludeTitle => 'Reutilizar unha parte';
  @override
  String get templateHelpIncludeBody =>
      'Pega outra plantilla, de maneira que dez plantillas poidan '
      'compartir unha lista de verificación. Búscase primeiro no '
      'cartafol de plantillas, e .md pódese omitir. As súas propias '
      'preguntas entran no mesmo formulario.';
  @override
  String get templateHelpExampleTitle => 'Todo xunto';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ non hai plantilla “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” inclúese a si mesma';
  @override
  String includeTooDeep(String path) => '⚠ “$path” está demasiado anidada';
  @override
  String get frontmatterTitle => 'Propiedades';
  @override
  String get frontmatterPanelTitle => 'Panel de propiedades';
  @override
  String get frontmatterPanelSubtitle =>
      'Amosa as propiedades da nota enriba. Pechado ata que o abras.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Panel de propiedades en modo fonte';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Amosalo tamén sobre o texto fonte, onde o bloque frontmatter '
      'xa se ve.';

  @override
  String get convertHtmlOnPasteTitle => 'Converter o HTML ao pegar';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'O texto copiado dunha páxina web pégase como Markdown. O comando '
      '«Pegar como Markdown» pega entón o texto sen formato.';
  @override
  String get smartTypographyTitle => 'Tipografía intelixente';
  @override
  String get smartTypographySubtitle =>
      'Ao escribir, as comiñas rectas pasan a ser tipográficas '
      'segundo a lingua da nota, -- unha raia en, --- unha raia em '
      'e ... puntos suspensivos. Nunca en código, fórmulas nin '
      'propiedades.';
  @override
  String get frontmatterShowRaw => 'YAML en bruto';
  @override
  String get frontmatterShowFields => 'Campos';
  @override
  String get frontmatterAddField => 'Engadir unha propiedade';
  @override
  String get frontmatterNewField => 'Propiedade nova';
  @override
  String get frontmatterEditField => 'Editar a propiedade';
  @override
  String get frontmatterKeyLabel => 'Clave';
  @override
  String get frontmatterValueLabel => 'Valor';
  @override
  String get frontmatterTypeLabel => 'Tipo';
  @override
  String get frontmatterListHint => 'Separa os elementos con comas';
  @override
  String get frontmatterRemoveField => 'Quitar a propiedade';
  @override
  String get frontmatterNoFields => 'Non hai propiedades';
  @override
  String get frontmatterKeyUnavailable =>
      'Esta propiedade xa existe e non se pode editar aquí.';
  @override
  String get frontmatterTypeText => 'texto';
  @override
  String get frontmatterTypeNumber => 'número';
  @override
  String get frontmatterTypeDate => 'data';
  @override
  String get frontmatterTypeBoolean => 'booleano';
  @override
  String get frontmatterTypeList => 'lista';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter non lido: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'O frontmatter de “$template” non se puido ler, polo que o '
      'cartafol e o nome de ficheiro non fixeron nada: $reason';
  @override
  String get templatePickerTitle => 'Escoller unha plantilla';
  @override
  String templatePickerEmpty(String folder) =>
      'Aínda non hai plantillas. Pón unha nota en $folder/ e será unha.';

  // Tree actions.
  @override
  String get actionPin => 'Fixar';
  @override
  String get actionUnpin => 'Desfacer';
  @override
  String get pinToWidget => 'Fixar no widget da pantalla de inicio';
  @override
  String get pinnedForWidget =>
      'Fixado: agora coloca o widget de Nota na pantalla de inicio';
  @override
  String get pinWidgetUnavailable =>
      'Os widgets da pantalla de inicio están dispoñibles en Android';

  @override
  String get widgetOffTodo =>
      'A lista Por facer está desactivada nesta biblioteca';
  @override
  String get widgetOffStudy => 'O estudo está desactivado nesta biblioteca';
  @override
  String get widgetOffWidgets =>
      'Os widgets da pantalla de inicio están desactivados nesta biblioteca';
  @override
  String get widgetOpenFeatures => 'Abrir funcións';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Amosar no xestor de ficheiros';
  @override
  String get openInDefaultApp => 'Abrir coa aplicación predeterminada';
  @override
  String get newTab => 'Lapela nova';
  @override
  String get launcherRecent => 'Notas recentes';
  @override
  String get openNotesTooltip => 'Notas abertas';
  @override
  String get closeTabTooltip => 'Pechar';
  @override
  String get openInNewTab => 'Abrir nunha lapela nova';
  @override
  String get splitRight => 'Dividir á dereita';
  @override
  String get splitDown => 'Dividir abaixo';
  @override
  String get moveToOtherPane => 'Mover ao outro panel';
  @override
  String get openBeside => 'Abrir ao lado';
  @override
  String get actionOpen => 'Abrir';
  @override
  String get revealInTree => 'Amosar na árbore';
  @override
  String get closeAllNotes => 'Pechar todas';
  @override
  String get tabCloseOthers => 'Pechar as demais';
  @override
  String get tabCloseToRight => 'Pechar as da dereita';
  @override
  String get copyPathAction => 'Copiar ruta';
  @override
  String get copyAsWikilinkAction => 'Copiar como enlace wiki';
  @override
  String get sidePanelTooltip => 'Amosar ou agochar o panel lateral';
  @override
  String get historyAllVersions => 'Todas as versións';
  @override
  String get commandPaletteTitle => 'Paleta de ordes';
  @override
  String get goToNoteTitle => 'Ir á nota';
  @override
  String get paletteGroupNote => 'Nota';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Vista';
  @override
  String get paletteGroupLibrary => 'Biblioteca';
  @override
  String get paletteGroupGoTo => 'Ir a';
  @override
  String get appMenuTooltip => 'Menú';
  @override
  String get appMenuHelp => 'Axuda';
  @override
  String get macMenuWindow => 'Xanela';
  @override
  String get paletteGroupJournal => 'Diario';
  @override
  String get journalToday => 'Entrada de hoxe';
  @override
  String get journalPrevious => 'Entrada anterior';
  @override
  String get journalNext => 'Entrada seguinte';
  @override
  String get commandNeedJournalEntry =>
      'Precisa dunha entrada do diario aberta';
  @override
  String journalCreateAsk(String day) =>
      'Aínda non hai entrada para $day. Creala?';
  @override
  String journalTemplateMissing(String path) =>
      'Non se puido ler o modelo do diario $path: a entrada creouse sen el.';
  @override
  String get journalIntro =>
      'Unha nota ao día, creada a partir dun modelo a primeira vez que abres '
      'ese día. Estes axustes viaxan coa biblioteca.';
  @override
  String get journalFolderTitle => 'Cartafol do diario';
  @override
  String get journalFolderSubtitle => 'Onde van as entradas';
  @override
  String get journalEntryNameTitle => 'Nome da entrada';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM ou M, DD ou D para a data; / crea un cartafol; o texto 'entre "
      "comiñas' queda tal cal";
  @override
  String journalEntryNamePreview(String path) => 'Entrada de hoxe: $path';
  @override
  String get journalEntryNameInvalid =>
      'Precisa YYYY, un mes (MM ou M) e un día (DD ou D), e nada que un nome '
      'de ficheiro non poida conter';
  @override
  String get journalTemplateTitle => 'Modelo';
  @override
  String get journalTemplateSubtitle => 'Con que comeza unha entrada nova';
  @override
  String get journalTemplateNone => 'Ningún: un título coa data';
  @override
  String get journalDayStartTitle => 'Un novo día comeza ás';
  @override
  String get journalDayStartSubtitle =>
      'Deitaste tarde? Ás 04:00 a noite queda no día anterior';
  @override
  String get journalRecent => 'Recentes';
  @override
  String journalStreak(int days) => 'Serie en días: $days';
  @override
  String get journalOnThisDay => 'Tal día como hoxe';
  @override
  String get journalWeeklyReview => 'Revisión semanal';
  @override
  String get journalTasksDone => 'Tarefas feitas';
  @override
  String get journalWeekEmpty => 'Nada esta semana';
  @override
  String get journalNoEntry => 'Non hai entrada para este día';
  @override
  String get journalOpenEntry => 'Abrir';
  @override
  String get journalNewEntry => 'Nova entrada do diario';
  @override
  String get journalShowCalendar => 'Amosar o calendario';
  @override
  String get journalFabToday => 'Entrada de hoxe do diario';
  @override
  String get journalEvents => 'Eventos';
  @override
  String get journalDayEntry => 'Entrada do día';
  @override
  String get journalDayTasks => 'Tarefas do día';
  @override
  String journalWeek(int week) => 'Semana $week';
  @override
  String journalDueOn(String day) => 'Vence o $day';
  @override
  String get commandsTitle => 'Ordes';
  @override
  String get commandsIntro =>
      'A paleta de ordes só ofrece as ordes que se poden executar onde estás. '
      'Aquí están todas, e cando aparece cada unha.';
  @override
  String get commandsKeysNote =>
      'Aquí non se cambia nada. As teclas son as definidas en Atallos de '
      'teclado e seguen calquera cambio feito alí.';
  @override
  String get commandsOpenShortcuts => 'Cambiar as teclas en Atallos de teclado';
  @override
  String get commandsChangeKeyTooltip => 'Cambiar en Atallos de teclado';
  @override
  String get commandsSubtitle =>
      'O que pode executar a paleta de comandos, e cando';
  @override
  String get keyboardShortcutsSubtitle => 'Cambia as teclas de cada comando';
  @override
  String get commandNeedNone => 'Sempre dispoñible';
  @override
  String get commandNeedOpenNote => 'Precisa unha nota aberta';
  @override
  String get commandNeedTextNote => 'Precisa unha nota de texto aberta';
  @override
  String get commandNeedProseNote => 'Precisa unha nota en prosa';
  @override
  String get commandNeedWideWindow => 'Só con xanela ancha';
  @override
  String get commandNeedDesktop => 'Só no escritorio';
  @override
  String get commandNeedNotInZen => 'Fóra do modo Zen';
  @override
  String get commandNeedZenRoom => 'Escritorio, cunha nota aberta nunha lapela';
  @override
  String get commandNeedPreview =>
      'Coa vista previa activada, nunha nota de texto';
  @override
  String get commandNeedTwoEditors => 'Cos dous editores activados';
  @override
  String get searchBoxLabel => 'Buscar ou executar';
  @override
  String get searchCloseTooltip => 'Pechar a busca';
  @override
  String get paletteAll => 'Todo';
  @override
  String get paletteShowAllBeside => 'Amosar todos os resultados ao lado';
  @override
  String get paletteShowAll => 'Amosar todos os resultados';
  @override
  String paletteNewNote(String text) => 'Nota nova «$text»';
  @override
  String get paletteFilterFooter => 'tab para filtrar';
  @override
  String get paletteHint => 'Buscar notas, tarefas e ordes';
  @override
  String get paletteNoResults => 'Sen coincidencias';
  @override
  String get paletteCommands => 'Ordes';
  @override
  String get paletteNotes => 'Notas';
  @override
  String get paletteFooter => '↑↓ para moverte · ↵ para usar · esc para pechar';
  @override
  String get paletteFooterTouch =>
      'Toca para usar · o alfinete mantéeno arriba';
  @override
  String get palettePinned => 'Fixados';
  @override
  String get palettePin => 'Fixar';
  @override
  String get paletteUnpin => 'Quitar';
  @override
  String get palettePinFooter => 'alt+P para fixar';
  @override
  String get spellCheckScanning => 'Revisando a nota…';
  @override
  String get spellCheckAgain => 'Revisar de novo';
  @override
  String spellCheckCapped(int count) =>
      'Móstranse os primeiros $count: corrixe algúns e revisa de novo para '
      'ver o resto';
  @override
  String get dropHint =>
      'Solta ficheiros Markdown para abrilos, ou un cartafol para importalo';
  @override
  String get dropNothing =>
      'O escritorio non entregou ningún ficheiro nese arrastre.';
  @override
  String get importFolderAction => 'Importar';
  @override
  String get notionImportTitle => 'Importar exportación de Notion';
  @override
  String get notionImportFailed =>
      'Non se puido importar a exportación de Notion';
  @override
  String get icsImportTitle => 'Importar eventos dun ficheiro .ics';
  @override
  String get icsExportTitle => 'Exportar eventos como ficheiro .ics';
  @override
  String icsImported(int count) => 'Eventos importados: $count';
  @override
  String icsDuplicates(int count) => 'Xa están no calendario: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Eventos repetidos escritos día a día: $events, como $lines eventos';
  @override
  String icsUnsupported(int count) =>
      'Eventos repetidos só o primeiro día: $count';
  @override
  String icsSkipped(int count) => 'Omitidos: $count';
  @override
  String get icsImportFailed => 'Non se puido importar ese ficheiro';
  @override
  String icsExported(int count) => 'Eventos exportados: $count';
  @override
  String get icsExportAll => 'Todos os eventos';
  @override
  String get icsExportRange => 'Escoller un intervalo…';
  @override
  String get icsExportQuestion => 'Que eventos queres exportar?';
  @override
  String dropRejected(String names) =>
      'Aquí só se abren ficheiros Markdown, libros EPUB e cartafoles: $names';
  @override
  String importFolderTitle(String name) => 'Importar «$name»?';
  @override
  String importFolderBody(int count) =>
      'Os seus ficheiros Markdown ($count) cópianse nun cartafol novo da '
      'biblioteca. O cartafol que soltaches queda como está.';
  @override
  String importFolderDone(String folder) => 'Importado en $folder';
  @override
  String importFolderEmpty(String name) =>
      'Non hai ficheiros Markdown en $name';
  @override
  String get importFolderSettingsTitle => 'Importar un cartafol';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Os seus ficheiros Markdown ($notes) cópianse e as súas páxinas web '
      '($pages) conviértense en notas, nun cartafol novo da biblioteca. O '
      'cartafol orixinal queda como está.';
  @override
  String get importFolderTooLarge =>
      'Este cartafol é grande de máis para importalo';
  @override
  String get importFolderFailed => 'Non se puido importar o cartafol';
  @override
  String get importFolderReading => 'Lendo o cartafol…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importado en $folder (ficheiros omitidos: $count)';
  @override
  String get epubConvertCommand => 'Converter EPUB a Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Converter un EPUB a Markdown';
  @override
  String get epubConvertReading => 'Lendo o libro…';
  @override
  String get convertPerChapter => 'Unha nota por capítulo';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notas: $notes · cartafoles: $folders';
  @override
  String get convertOneNote => 'Unha nota';
  @override
  String get convertOneNoteDetail => 'O libro enteiro nunha soa nota';
  @override
  String get convertInto => 'En';
  @override
  String get convertTargetNote => 'Nota Markdown';
  @override
  String get convertStart => 'Converter';
  @override
  String convertProgress(int done, int total) => 'Escribindo $done de $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Convertido en $made (notas: $notes, imaxes: $pictures)';
  @override
  String get epubConvertProtected =>
      'Este libro está protexido (DRM): o seu texto non se pode converter';
  @override
  String epubConvertNotABook(String name) => '«$name» non é un EPUB lexible';
  @override
  String get epubConvertTooLarge =>
      'Este libro é grande de máis para convertelo';
  @override
  String get addBookToLibrary => 'Engadir á biblioteca';
  @override
  String addBookFailed(String name) =>
      'Non se puido engadir $name á biblioteca';
  @override
  String get convertChapterName => 'Capítulo {n}';
  @override
  String get convertOpening => 'Páxinas preliminares';
  @override
  String get convertContents => 'Índice';
  @override
  String get epubConvertPickTitle => 'Escolle un EPUB para converter';
  @override
  String get htmlConvertCommand => 'Converter HTML a Markdown…';
  @override
  String get htmlConvertSettingsTitle =>
      'Converter un ficheiro HTML a Markdown';
  @override
  String get htmlConvertPickTitle => 'Escolle un ficheiro HTML para converter';
  @override
  String get htmlConvertReading => 'Lendo a páxina…';
  @override
  String htmlConvertMany(int count) => 'Ficheiros HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '«$name» non se puido ler';
  @override
  String get htmlConvertTooLarge =>
      'Esta páxina é grande de máis para convertela';
  @override
  String get htmlConvertCharset =>
      'A codificación do texto desta páxina non é compatible';
  @override
  String get htmlDropTitle => 'Que facer co HTML soltado?';
  @override
  String get htmlDropConvertDetail =>
      'Fai unha nota da páxina, coas súas imaxes';
  @override
  String get htmlDropAttach => 'Anexar';
  @override
  String get htmlDropAttachDetail =>
      'Conserva o ficheiro coa nota aberta, tal cal';
  @override
  String get htmlDropBoth => 'Anexar e converter';
  @override
  String get htmlDropBothDetail =>
      'Conserva o ficheiro coa nota aberta e fai unha nota da páxina';
  @override
  String get htmlDropNeedsNote =>
      'Para anexar hai que ter unha nota aberta na biblioteca';
  @override
  String get openFileTitle => 'Abrir ficheiro';
  @override
  String get outsideFileNote =>
      'Fóra de toda biblioteca: gárdase onde está, sen índice, sen '
      'historial, as ligazóns non se seguen';
  @override
  String get typewriterOn => 'Activar o modo máquina de escribir';
  @override
  String get typewriterOff => 'Desactivar o modo máquina de escribir';
  @override
  String get typewriterTitle => 'Modo máquina de escribir';
  @override
  String get formatNoteTitle => 'Arranxar o Markdown';
  @override
  String get formatNoteDone => 'A nota arranxouse.';
  @override
  String get exportTitle => 'Exportar';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Fóra da aplicación';
  @override
  String get exportDestinationOutsideDetail =>
      'Gárdase onde escollas, co diálogo do sistema';
  @override
  String get exportDestinationLibrary => 'Na biblioteca';
  @override
  String get exportDestinationLibraryDetail =>
      'Escríbese nun cartafol desta biblioteca';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exportar «$name» como $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportar';
  @override
  String get pdfPaperTitle => 'Papel do PDF';
  @override
  String get pdfPaperSubtitle =>
      'A folla na que se imprime un PDF exportado, para todas as bibliotecas';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportado a $place';
  @override
  String exportFailed(Object error) => 'A exportación fallou: $error';
  @override
  String get exportSelectionName => 'Selección';
  @override
  String get exportLibraryTitle => 'Exportar a biblioteca…';
  @override
  String get exportNoteTitle => 'Exportar a nota…';
  @override
  String get exportNoteOpenOne => 'Abre unha nota para exportala';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Libro sen metadatos';
  @override
  String get exportEpubNoIndex =>
      'Este cartafol non ten ningún index.md na súa raíz. O libro '
      'levará o nome do cartafol e ningún autor, portada ou serie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md non ten frontmatter. O libro levará o nome do cartafol '
      'e ningún autor, portada ou serie.';
  @override
  String get exportAnyway => 'Exportar de todos os xeitos';
  @override
  String get exportPdfPicture =>
      'O PDF é unha imaxe das páxinas; instala un navegador para ter texto '
      'seleccionable.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'O motor de PDF fallou ($reason): a nota debuxouse como unha '
      'imaxe.';

  @override
  String get exportPdfNoEngineTitle => 'PDF como imaxe';

  @override
  String get exportPdfNoEngine =>
      'Non se atopou ningún navegador nesta máquina. A nota '
      'debúxase como unha imaxe das páxinas: o texto non se pode '
      'seleccionar nin buscar, e unha nota longa tarda máis.';
  @override
  String get lintFixAll => 'Corrixilo todo';
  @override
  String get lintTooLong => 'Esta nota é demasiado longa para revisala aquí.';
  @override
  String get formatNoteAlreadyTidy => 'A nota xa estaba arranxada.';
  @override
  String get lintRulesTitle => 'Regras de Markdown';
  @override
  String get lintRulesSubtitle =>
      'O que axeita o axuste: liñas baleiras nas listas, caixas de tarefa, '
      'espazos tras o marcador e bloques de código.';
  @override
  String get lintRulesReset => 'Restaurar os valores predeterminados';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Todas $all' : '$on de $all';
  @override
  String get lintRuleTightLists => 'Listas compactas';
  @override
  String get lintRuleTaskMarker => 'Caixas de tarefa';
  @override
  String get lintRuleListSpacing => 'Espazado de listas';
  @override
  String get lintRuleClosingFence => 'Pechadura do bloque de código';
  @override
  String get lintRuleFenceLanguage => 'Linguaxe do bloque de código';
  @override
  String get lintRuleJoinWrappedItems => 'Unir elementos de lista partidos';
  @override
  String get lintRuleJoinParagraphLines => 'Unir parágrafos partidos';
  @override
  String get lintRuleSplitParagraphLines => 'Separar as liñas en parágrafos';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Converter os saltos de liña forzados en parágrafos';
  @override
  String get tidyOnCloseTitle => 'Arranxar o Markdown ao pechar';
  @override
  String get tidyOnCloseSubtitle =>
      'Cando pechas unha nota que editaches, o seu Markdown arránxase como '
      'coa orde «Arranxar o Markdown». As notas de máis de 4 MB quedan como '
      'están.';
  @override
  String get typewriterSubtitle =>
      'Mantén a liña que escribes no medio do editor';
  @override
  String get zenMode => 'Modo zen';
  @override
  String get zoomIn => 'Ampliar';
  @override
  String get zoomOut => 'Reducir';
  @override
  String get zoomReset => 'Restablecer o zoom';
  @override
  String get zenModeEnter => 'Entrar no modo zen';
  @override
  String get zenModeLeave => 'Saír do modo zen';
  @override
  String get keySpace => 'Espazo';
  @override
  String get keyEnter => 'Intro';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Retroceso';
  @override
  String get keyDelete => 'Supr';
  @override
  String get keyArrowUp => 'Arriba';
  @override
  String get keyArrowDown => 'Abaixo';
  @override
  String get keyArrowLeft => 'Esquerda';
  @override
  String get keyArrowRight => 'Dereita';
  @override
  String get keyHome => 'Inicio';
  @override
  String get keyEnd => 'Fin';
  @override
  String get keyPageUp => 'Re Páx';
  @override
  String get keyPageDown => 'Av Páx';
  @override
  String get keyInsert => 'Insert';
  @override
  String get shortcutNone => 'Sen atallo';
  @override
  String get shortcutRestoreDefaults => 'Restaurar predeterminados';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Volver poñer todos os atallos como os trae Niman?';
  @override
  String get shortcutRevert => 'Volver ao predeterminado';
  @override
  String get shortcutClear => 'Quitar o atallo';
  @override
  String get shortcutCapturePrompt =>
      'Preme as teclas. Esc e Tab tamén se capturan: sae con Cancelar.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Engade Ctrl, Alt ou Meta: unha tecla soa é para escribir.';
  @override
  String get shortcutMove => 'Movelo';
  @override
  String get shortcutUseAnyway => 'Usar igualmente';
  @override
  String get shortcutUndo => 'Desfacer';
  @override
  String get shortcutRedo => 'Refacer';
  @override
  String shortcutCaptureTitle(String command) => 'Teclas para $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys xa é de $other. Movelo aquí? $other quedará sen atallo.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys tamén é $what nos campos de texto e no editor. Alí collerao a '
      'túa orde.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys tamén é $what nos campos de texto e no editor. Alí collerao esta '
      'tecla do cursor.';
  @override
  String get openFileMissing => 'O ficheiro desta nota non está no disco';
  @override
  String get openFileFailed => 'Non foi posible abrir esta nota fóra do Niman';
  @override
  String get attachmentUnreadable => 'Non se puido mostrar este ficheiro.';
  @override
  String get attachmentMissing => 'Este ficheiro non está no disco.';
  @override
  String get attachmentOpenFailed =>
      'Non foi posible abrir este ficheiro fóra do Niman.';
  @override
  String get pictureEditAction => 'Xirar e recortar';
  @override
  String get pictureRotateLeft => 'Xirar á esquerda';
  @override
  String get pictureRotateRight => 'Xirar á dereita';
  @override
  String get pictureSaveCopy => 'Gardar como copia';
  @override
  String get pictureReplace => 'Substituír o orixinal';
  @override
  String pictureSaved(String name) => 'Gardada como $name';
  @override
  String get pictureReplaced => 'Substituída. A imaxe anterior está no lixo.';
  @override
  String get pictureEditFailed => 'Non se puido gardar a imaxe.';
  @override
  String get copyPlaceLink => 'Copiar a ligazón a este punto';
  @override
  String get placeLinkCopied => 'Ligazón copiada';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Cartafol das anotacións';
  @override
  String get annotationsFolderSubtitle => 'Notas que anotan un PDF ou un libro';
  @override
  String get captureFolderTitle => 'Cartafol das capturas web';
  @override
  String get captureFolderSubtitle =>
      'Páxinas web e citas capturadas como notas novas';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Cartafol de exportación';
  @override
  String get exportOpensInSubtitle =>
      'Onde se abre o diálogo de gardar dunha exportación';
  @override
  String get exportOpensInSystem => 'Onde o abra o sistema';
  @override
  String get exportOpensInLibrary => 'O cartafol desta biblioteca';
  @override
  String get annotationNoteSuffix => 'Anotación';
  @override
  String get annotateAction => 'Anotar';
  @override
  String get annotationCommentHint => 'O teu comentario';
  @override
  String get annotationSaved => 'Anotación gardada';
  @override
  String get annotationOpenNote => 'Abrir a nota';
  @override
  String get annotationFailed => 'Non se puido gardar a anotación';

  @override
  String get bookmarks => 'Marcadores';

  @override
  String get bookmark => 'Marcador';

  @override
  String get bookmarkAdd => 'Poñer un marcador aquí';

  @override
  String get bookmarkRemove => 'Quitar o marcador';

  @override
  String get bookmarkRemoved => 'Marcador quitado';

  @override
  String get bookmarkFailed => 'Non se puido gardar o marcador';

  @override
  String get bookmarkNeedsLibrary =>
      'Engádeo á biblioteca para gardar marcadores.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Ler en modo de incógnito';

  @override
  String get incognitoStop => 'Desactivar o modo de incógnito';

  @override
  String get incognitoOn => 'Incógnito: non se garda o punto de lectura';

  @override
  String get incognitoTurnOff => 'Desactivar';

  @override
  String get incognitoAsk =>
      'Volver ao punto gardado ou continuar desde aquí? Ao continuar, este '
      'pasa a ser o punto gardado.';

  @override
  String get incognitoGoBack => 'Volver ao punto gardado';

  @override
  String get incognitoGoOn => 'Continuar desde aquí';

  @override
  String get bookmarksFilter => 'Filtrar marcadores';

  @override
  String get bookmarksEmpty =>
      'Aínda non hai marcadores. O botón do marcador garda o lugar que estás a '
      'ler.';

  @override
  String get bookmarkRename => 'Cambiar o nome do marcador';

  @override
  String get movedToTrash => 'Movida ao paperilleiro';
  @override
  String get movedMessage => 'Movido';
  @override
  String treeMarkedCount(int count) => 'Seleccionados: $count';
  @override
  String get holidaysTitle => 'Festas';
  @override
  String get holidaysShownTitle => 'Decoracións de festa';
  @override
  String get holidaysShownSubtitle =>
      'Un debuxo no inicio os días de festa, nunca nas notas';
  @override
  String get holidaysMotionTitle => 'Animación';
  @override
  String get holidaysMotionSubtitle =>
      'Unha vez ao día, menos de tres segundos';
  @override
  String get holidaysDaysTitle => 'Días';
  @override
  String get holidaysDaysSubtitle =>
      'Ao principio os da túa lingua, para escoller un a un';
  @override
  String holidaysDaysValue(int on, int all) => '$on de $all';
  @override
  String get holidaysForEveryone => 'Para todos';
  @override
  String get holidaysForLanguage => 'Para a túa lingua';
  @override
  String get holidaysOthers => 'Outros';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Aninovo',
    Holiday.valentine => 'San Valentín',
    Holiday.easter => 'Pascua',
    Holiday.bookDay => 'Día do Libro',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Nadal',
    Holiday.epiphany => 'Reis',
    Holiday.lunarNewYear => 'Aninovo lunar',
    Holiday.carnival => 'Entroido',
    Holiday.firstMarch => 'Primeiro de marzo (Mărțișor)',
    Holiday.midsummer => 'Solsticio de verán',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'San Nicolao',
  };
  @override
  String get treeBoxesTitle => 'Caselas sempre visibles';
  @override
  String get treeBoxesSubtitle =>
      'Unha casela ao final de cada fila da lista de ficheiros márcaa cun '
      'clic; abrir unha nota mantén as marcas. Só no ordenador.';
  @override
  String get selectRowAction => 'Seleccionar';
  @override
  String get selectAllInFolderAction =>
      'Seleccionar todos os ficheiros da carpeta';
  @override
  String get deselectInFolderAction => 'Deseleccionar os ficheiros da carpeta';
  @override
  String get selectionCloseTooltip => 'Deseleccionar todo';
  @override
  String get deletedMessage => 'Borrado';
  @override
  String deleteForeverConfirm(String name) => '$name borraráse permanentemente';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Elimina tamén a nota que o describe'
      : 'Elimina tamén as $count notas que o describen';

  @override
  String get deleteFileOnly => 'Elimina só o ficheiro';
  @override
  String get chooseDestination => 'Escoller o destino';
  @override
  String get libraryRoot => 'A raíz da biblioteca';
  @override
  String moveTitle(String name) => 'Mover $name';
  @override
  String headingLevelLabel(int level) => 'Título $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Aínda non hai nota rápida. Escolle unha nota existente ou crea '
      'una — a nota rápida abrirase aquí.';
  @override
  String get quickNoteChooseAction => 'Escoller unha nota…';
  @override
  String get quickNoteCreateAction => 'Crear unha nota nova…';
  @override
  String get quickNoteNewTitle => 'Nota rápida nova';
  @override
  String get quickNotePickerTitle => 'Escoller a nota rápida';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Cartafol novo';
  @override
  String get folderPickerEmpty => 'Aínda non hai cartafóis';
  @override
  String get folderPickerFilter => 'Filtrar cartafóis';
  @override
  String get listFolderTitle => 'Cartafol de lista';
  @override
  String get attachmentsFolderTitle => 'Cartafol de anexos';

  // Trash (M1).
  @override
  String get trashEmpty => 'O paperilleiro está baleiro';
  @override
  String get trashFilterHint => 'Filtrar por nome';
  @override
  String get trashNoMatches => 'Sen coincidencias';
  @override
  String get trashEmptyAction => 'Baleirar o paperilleiro';
  @override
  String get trashEmptyConfirm =>
      'Isto borra permanentemente todo o que hai no paperilleiro, '
      'incluídos os elementos que Niman non puxo.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name borraráse permanentemente (sen restauración)';
  @override
  String get trashDeletePermanently => 'Borrar permanentemente';
  @override
  String get trashActionFailed => 'Non se puido restaurar nin eliminar a nota';
  @override
  String get trashEmptyFailed => 'Non se puido baleirar o paperilleiro';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Abrir un cartafol de notas Markdown como biblioteca';
  @override
  String get openLibraryExisting => 'Abrir un existente';
  @override
  String get openLibraryCreate => 'Crear un novo';
  @override
  String get openLibraryCreateTitle => 'Crear unha biblioteca nova';
  @override
  String get openLibraryFolderName => 'Nome do cartafol';
  @override
  String get openLibraryChooseFolder => 'Escoller o cartafol da biblioteca';
  @override
  String get openLibraryNoneInDocuments =>
      'Aínda non hai ningunha biblioteca aquí: crea unha.';
  @override
  String get openLibraryChooseParent =>
      'Escoller o cartafol onde se creará a biblioteca';
  @override
  String get openLibraryUnsupported =>
      'Este cartafol non é compatible. Escolle un cartafol no '
      'almacenamento do dispositivo.';
  @override
  String get indexingTitle => 'Indexando…';
  @override
  String get indexingPartial =>
      'Aínda se está a indexar: os resultados poden estar incompletos.';
  @override
  String indexingCount(int done, int total) => '$done de $total notas';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'As túas bibliotecas';
  @override
  String get libraryUnreachable => 'Inaccesible';
  @override
  String get libraryOpenedToday => 'Aberta hoxe';
  @override
  String get libraryOpenedYesterday => 'Aberta onte';
  @override
  String libraryOpenedDaysAgo(int days) => 'Aberta hai $days días';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Aberta ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Aberta agora';
  @override
  String get switchLibraryTitle => 'Cambiar a biblioteca';
  @override
  String get libraryForget => 'Esquecer';
  @override
  String libraryForgetTitle(String name) => 'Esquecer “$name”?';
  @override
  String get libraryForgetExplained =>
      'Desaparecerá desta lista. O cartafol, as notas e a configuración '
      'da biblioteca nela non se tocan, e abrila de novo ponla de '
      'volta.';

  @override
  String get libraryForgetOpenExplained =>
      'Esta biblioteca está aberta agora: primeiro péchase e despois sae da '
      'lista. O cartafol, as notas e os axustes da biblioteca que contén '
      'quedan intactos, e volver abrila tráea de volta.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Dar acceso aos ficheiros';
  @override
  String get storageAccessNeeded =>
      'Niman non pode ler as túas notas sen “Acceso a todos os '
      'ficheiros”. Dállo para abrir unha biblioteca.';
  @override
  String get storageAccessExplained =>
      'Niman le as túas notas como ficheiros normais, polo que Android '
      'debe darlle acceso a todos os ficheiros. Non se envía nada, e só '
      'se le o cartafol de biblioteca que escolles.';
  @override
  String folderAccessDenied(Object error) =>
      'O sistema non deu acceso ao cartafol: $error';
  @override
  String folderPickFailed(Object error) =>
      'Non se puido escoller un cartafol: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Camiño da biblioteca';
  @override
  String get reindexTitle => 'Reindexar agora';
  @override
  String get reindexDone => 'Reindexación completada';
  @override
  String get reindexFailed => 'Non se puido volver ler a biblioteca';
  @override
  String get closeLibraryTitle => 'Pechar a biblioteca';
  @override
  String get exportLogTitle => 'Exportar o rexistro de depuración';
  @override
  String get exportLogSubtitle =>
      'Gardar os acontecementos rexistrados nun ficheiro que escolles';
  @override
  String get exportLogEmpty => 'O búfer do rexistro de depuración está baleiro';
  @override
  String get quickNoteUnset => 'Aínda non está establecido';
  @override
  String exportLogDone(Object target) =>
      'Rexistro de depuración exportado a $target';
  @override
  String exportLogFailed(Object error) => 'A exportación fallou: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Non se encontrou coincidencia exacta de palabra completa para '
      '“$term”';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Substituíronse $occurrences aparicións de “$term” en $notes '
      'notas';
  @override
  String replaceSkipped(int skipped) => ' ($skipped notas abertas omitidas)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Non se encontrou coincidencia exacta de palabra completa para '
      '“$term” ${only == null ? 'atopouse' : 'atopouse en $only'}';
  @override
  String get replaceScopeWholeLibrary => 'toda a biblioteca';
  @override
  String replaceScopeNote(String note) => 'en $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'nunha nota' : 'en $count notas';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 nota non se puido escribir)'
      : ' ($count notas non se puideron escribir)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versión';
  @override
  String get changelogTitle => 'Rexistro de cambios';
  @override
  String get changelogEmpty => 'Non hai entradas de rexistro dispoñibles';
  @override
  String get changelogProjectsNotice =>
      'Os proxectos están en pleno desenvolvemento: o seu funcionamento aínda '
      'pode cambiar nas próximas actualizacións.';

  @override
  String changelogWhatsNew(String version) => 'Novidades na versión $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historial';
  @override
  String get noteMenuTooltip => 'Accións da nota';
  @override
  String get historyCurrentVersion => 'Versión actual';
  @override
  String get historyCurrentSubtitle => 'A nota tal como está agora';
  @override
  String get historyToday => 'Hoxe';
  @override
  String get historyYesterday => 'Onte';
  @override
  String get historyReasonSession => 'antes de editar';
  @override
  String get historyReasonInterval => 'durante a edición';
  @override
  String get historyReasonRestore => 'antes de restaurar';
  @override
  String get historyReasonSync => 'antes de sincronizar';
  @override
  String get historyReasonReplace => 'antes de substituír';
  @override
  String get historyReasonExternal => 'cambiada fóra de Niman';
  @override
  String get historyReasonUnknown => 'recuperada';
  @override
  String get historySyncBase => 'base de sincronización';
  @override
  String get historyEmpty =>
      'Aínda non hai versións. Niman garda unha cando comezas a editar a '
      'nota e despois, como moito, unha cada poucos minutos mentres '
      'escribes.';
  @override
  String historyKept(int kept, int limit) => '$kept de $limit versións';
  @override
  String get historyBaseKept =>
      'A base de sincronización consérvase aínda que supere o límite.';
  @override
  String get historyOff =>
      'O historial está desactivado nesta biblioteca '
      '(Configuración, Paperilleiro e cronoloxía).';
  @override
  String get historyKeepAction => 'Conservar esta versión…';
  @override
  String get historyKeepTitle => 'Conservar a versión como';
  @override
  String historyKeptDone(String name) => 'Conservada como "$name"';
  @override
  String get historyReasonKept => 'conservada manualmente';
  @override
  String get historyKeptRelease => 'Deixar de conservar';
  @override
  String get historyCompareTooltip => 'Comparar dúas versións';
  @override
  String get historyCompareAction => 'Comparar';
  @override
  String get historyComparePick => 'Escolle dúas versións para comparar';
  @override
  String get historyCompareVersionsSubtitle =>
      'Que cambiou da versión máis antiga á máis recente';
  @override
  String get historyLoadFailed => 'Non se puido ler o historial';
  @override
  String get historyCompareSubtitle => 'Comparada coa versión actual';
  @override
  String get historyTabChanges => 'Cambios';
  @override
  String get historyTabVersion => 'Versión';
  @override
  String get historyNoChanges => 'O mesmo texto que a versión actual.';
  @override
  String get historyRestoreAction => 'Restaurar esta versión';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Restaurar a versión de $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Antes gárdase o texto actual no historial, así que sempre podes '
      'volver atrás.';
  @override
  String get historyRestoreConfirm => 'Restaurar';
  @override
  String historyRestored(String when) => 'Restaurouse a versión de $when';
  @override
  String get historyRestoreFailed => 'Non se puido restaurar a versión';
  @override
  String get actionUndo => 'Desfacer';
  @override
  String diffLineRange(int start, int end) => 'Liñas $start–$end';
  @override
  String diffLineSingle(int line) => 'Liña $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 liña sen cambios' : '$count liñas sen cambios';
  @override
  String get historyTakeHunk => 'Restaurar aquí';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Restaurar 1 cambio' : 'Restaurar $count cambios';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Os cambios escollidos volven ao texto desta versión. A nota tal como '
      'está agora consérvase antes como versión, así que podes desfacelo.';
  @override
  String get historyNoteChangedReloaded =>
      'A nota cambiou mentres estabas aquí: a comparación actualizouse.';
  @override
  String get historyVersionsTitle => 'Versións que conservar';
  @override
  String get historyVersionsSubtitle => 'Para cada nota';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Ningunha' : '$count';
  @override
  String get historyIntervalTitle => 'Nova versión como moito cada';
  @override
  String get historyIntervalSubtitle =>
      'Mentres escribes; comezar a editar unha nota sempre garda unha';
  @override
  String get historyIntervalOff => 'Non se conserva ningunha versión';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcrición';
  @override
  String get transcriptionModelTitle => 'Modelo';
  @override
  String get transcriptionModelNone => 'Ningún';
  @override
  String get transcriptionLanguageTitle => 'Idioma';
  @override
  String get transcriptionLanguageSubtitle =>
      'O idioma que se fala nas túas gravacións. Indicalo é máis preciso ca '
      'detectalo.';
  @override
  String transcriptionLanguageApp(String language) => 'Como a app ($language)';
  @override
  String get transcriptionLanguageDetect => 'Detectar automaticamente';
  @override
  String get transcriptionModelsTitle => 'Modelos de transcrición';
  @override
  String transcriptionModelsUsed(String size) => '$size en uso';
  @override
  String get transcriptionModelsInstalled => 'Descargados';
  @override
  String get transcriptionModelsDownloading => 'Descargando';
  @override
  String get transcriptionModelsAvailable => 'Dispoñibles';
  @override
  String get transcriptionModelsFooter =>
      'Os modelos quedan no almacenamento da app neste dispositivo. Non se '
      'copian na biblioteca nin se sincronizan.';
  @override
  String get transcriptionModelDefault => 'Predeterminado';
  @override
  String get transcriptionModelSlow => 'Lento';
  @override
  String get transcriptionModelHintTiny => 'O máis rápido, o menos preciso';
  @override
  String get transcriptionModelHintBase =>
      'Bo equilibrio entre velocidade e precisión';
  @override
  String get transcriptionModelHintSmall => 'Máis preciso, unhas 3× máis lento';
  @override
  String get transcriptionModelHintMedium => 'Moi preciso, lento nun teléfono';
  @override
  String get transcriptionModelHintLarge =>
      'O máis preciso, precisa moita memoria';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Eliminar o modelo $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Libera $size. Podes volver descargar o modelo máis adiante.';
  @override
  String get downloadFailed =>
      'Non se puido descargar. Comproba a conexión e téntao de novo.';
  @override
  String get actionRetry => 'Tentar de novo';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Perdeuse a conexión, tentando de novo…';
  @override
  String downloadPaused(String progress) => 'En pausa en $progress';
  @override
  String get actionResume => 'Retomar';
  @override
  String get audioTranscribe => 'Transcribir';
  @override
  String get audioTrim => 'Recortar';
  @override
  String get audioTrimWavOnly => 'Só se poden recortar os clips WAV';
  @override
  String get audioTrimFailed => 'Non se puido recortar o clip.';
  @override
  String get audioTrimReplaced => 'Substituído. O clip anterior está no lixo.';
  @override
  String get audioTranscriptNote => 'Gardar a transcrición como nota';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name xa existe. Substituíla?';
  @override
  String get audioTranscriptNoteFailed => 'Non se puido gardar a nota.';
  @override
  String get audioTranscribeUnsupported =>
      'Só gravacións WAV neste dispositivo';
  @override
  String get transcriptionQueued => 'Na cola';
  @override
  String get transcriptionPreparing => 'Preparando o audio…';
  @override
  String transcriptionRunning(int percent) => 'Transcribindo… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Descargando $model · $percent %';
  @override
  String get transcriptionSaved => 'Transcrición engadida á descrición';
  @override
  String get transcriptionNoSpeech => 'Non se recoñeceu fala nesta gravación';
  @override
  String get transcriptionFailed => 'Non se puido transcribir';
  @override
  String get transcriptionPickModelTitle => 'Escolle un modelo';
  @override
  String get transcriptionPickModelBody =>
      'A transcrición faise neste dispositivo e a gravación nunca se envía. O '
      'modelo descárgase unha soa vez.';
  @override
  String get transcriptionPickModelAction => 'Descargar e transcribir';
  @override
  String get transcriptionModelRecommended => 'Recomendado';
  @override
  String get transcriptionExistingTitle =>
      'Esta gravación xa ten unha descrición';
  @override
  String get transcriptionExistingBody =>
      'Substituíla pola transcrición ou engadir a transcrición debaixo?';
  @override
  String get transcriptionAppend => 'Engadir debaixo';
  @override
  String get transcriptionReplace => 'Substituír';
  @override
  String get settingsSectionSync => 'Sincronización';
  @override
  String get syncNotConfigured => 'Non configurada para esta biblioteca';
  @override
  String get syncNeverSynced => 'Nunca sincronizada';
  @override
  String syncLastSynced(String when) => 'Sincronizada: $when';
  @override
  String get syncRunning => 'Sincronizando…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteca $library';
  @override
  String get syncUrlLabel => 'Enderezo do cartafol';
  @override
  String get syncUrlRequired => 'Introduza o enderezo do servidor';
  @override
  String get syncUrlHint =>
      'O cartafol debe existir. Copia o enderezo tal como o '
      'mostra o servidor.';
  @override
  String get syncBackendWebdav => 'Servidor WebDAV';
  @override
  String get syncBackendFolder => 'Cartafol local';
  @override
  String get syncFolderLabel => 'Cartafol';
  @override
  String get syncFolderChoose => 'Escoller un cartafol…';
  @override
  String get syncFolderHint =>
      'Un cartafol deste dispositivo que outra ferramenta mantén sincronizado '
      '— Syncthing, Dropbox, OneDrive, Google Drive. A biblioteca sincronízase '
      'con el como cun servidor.';
  @override
  String get syncFolderRequired => 'Escolle primeiro un cartafol';
  @override
  String get syncHttpWarning =>
      'Conexión sen cifrar: vale nunha VPN ou na túa rede local.';
  @override
  String get syncUserLabel => 'Usuario';
  @override
  String get syncUserHint =>
      'Déixao baleiro se o servidor non pide credenciais.';
  @override
  String get syncPasswordLabel => 'Contrasinal';
  @override
  String get syncPasswordHint =>
      'Gárdase no chaveiro deste dispositivo, nunca nos '
      'ficheiros da biblioteca.';
  @override
  String get syncPasswordKeepHint =>
      'Déixao baleiro para manter o contrasinal gardado.';
  @override
  String get syncShowPassword => 'Mostrar o contrasinal';
  @override
  String get syncHidePassword => 'Ocultar o contrasinal';
  @override
  String get syncTestAction => 'Probar a conexión';
  @override
  String get syncTesting => 'Probando…';
  @override
  String get syncRetargetWarning =>
      'Cun enderezo ou usuario novo, a próxima sincronización '
      'comeza de novo como primeira sincronización.';
  @override
  String get syncTestOk => 'A conexión funciona';
  @override
  String get syncModeFull => 'Modo completo';
  @override
  String get syncModeCompatible => 'Modo compatible';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lectura, escritura e borrado';
  @override
  String get syncCapEtags => 'Pegadas dos ficheiros (ETag)';
  @override
  String get syncCapNoEtags => 'Sen pegadas dos ficheiros (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Comparo tamaño e data; se hai dúbida, descargo de novo';
  @override
  String get syncCapGuarded => 'Escrituras protexidas';
  @override
  String get syncCapUnguarded => 'Escrituras sen protección';
  @override
  String get syncCapUnguardedDetail =>
      'Comprobo o ficheiro no servidor xusto antes de escribir';
  @override
  String get syncCapMove => 'Cambios de nome sen volver subir';
  @override
  String get syncCapNoMove => 'Sen cambios de nome no servidor';
  @override
  String get syncCapNoMoveDetail =>
      'Un cambio de nome convértese nun borrado e nunha nova '
      'subida';
  @override
  String get syncCompatibleNote =>
      'No modo compatible a sincronización funciona igual, con '
      'algunhas peticións máis.';
  @override
  String get syncTestInvalidUrl => 'Non é un enderezo válido';
  @override
  String get syncTestInvalidUrlHint =>
      'Escribe un enderezo http:// ou https://, sen usuario nin '
      'contrasinal dentro.';
  @override
  String get syncTestOffline => 'Non se pode acceder ao servidor';
  @override
  String get syncTestOfflineHint =>
      'Está activa a VPN? Un enderezo 10.x ou 192.168.x só '
      'funciona desde a mesma rede.';
  @override
  String get syncTestAuth => 'Usuario ou contrasinal rexeitados';
  @override
  String get syncTestAuthHint => 'Revísaos e proba de novo.';
  @override
  String get syncTestNotFound => 'O cartafol non existe';
  @override
  String get syncTestNotFoundHint => 'Créao no servidor ou corrixe o enderezo.';
  @override
  String get syncTestUnsupported => 'Non é un cartafol WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'O servidor responde, pero non como WebDAV.';
  @override
  String get syncTestFailed => 'A proba non funcionou';
  @override
  String get syncSaveFailed =>
      'A configuración non se gardou: aquí non se puido gardar o contrasinal.';
  @override
  String get syncTestCertificate => 'O certificado non é de confianza';
  @override
  String get syncTestCertificateHint =>
      'Non se pode verificar o certificado. Confía nel só se a súa pegada '
      'coincide coa que mostra o servidor.';
  @override
  String get syncCertTrustTitle => 'Confiar neste certificado?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Non se pode verificar o certificado de $host.\n\nPegada '
      'SHA-256:\n$fingerprint\n\nConfía nel só se é o certificado que '
      'esperas. Niman acepta só este certificado para este destino e '
      'ningún outro.';
  @override
  String get syncCertTrustAction => 'Confiar neste certificado';
  @override
  String get syncCertTrustedTitle => 'Certificado de confianza';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Esquecer este certificado?';
  @override
  String get syncCertForgetBody =>
      'Este destino volve probarse contra o almacén de certificados do '
      'dispositivo e haberá que confirmar unha vez máis un certificado '
      'autoasinado. Nada máis cambia.';
  @override
  String get syncCertForgetAction => 'Esquecer';
  @override
  String get syncNowAction => 'Sincronizar agora';
  @override
  String get syncSectionServer => 'Servidor';
  @override
  String get syncServerRow => 'Enderezo, usuario e contrasinal';
  @override
  String get syncRetestTitle => 'Probar de novo o servidor';
  @override
  String syncProbedAgo(String when) => 'Última proba: $when';
  @override
  String get syncDisconnectTitle => 'Desconectar esta biblioteca';
  @override
  String get syncDisconnectSubtitle => 'Os ficheiros quedan aquí e no servidor';
  @override
  String get syncDisconnectConfirmTitle => 'Desconectar a sincronización?';
  @override
  String get syncDisconnectConfirmBody =>
      'Esta biblioteca deixa de sincronizarse neste dispositivo. '
      'Non se borra ningún ficheiro, nin aquí nin no servidor. '
      'Se a volves conectar, a primeira sincronización comeza de '
      'novo.';
  @override
  String get syncDisconnectConfirm => 'Desconectar';
  @override
  String get syncFirstTitle => 'Primeira sincronización';
  @override
  String get syncFirstIntro => 'Comparei a biblioteca co cartafol do servidor:';
  @override
  String get syncFirstUpload => 'Para subir';
  @override
  String get syncFirstDownload => 'Para descargar';
  @override
  String get syncFirstBoth => 'Nos dous lados';
  @override
  String get syncFirstBothHint =>
      'Idénticos: sen transferencia. Diferentes: para resolver';
  @override
  String get syncFirstNoDelete =>
      'A primeira sincronización non borra nada, nin aquí nin no '
      'servidor.';
  @override
  String get syncStartAction => 'Comezar';
  @override
  String syncMassTrashTitle(int count) =>
      'Mover $count ficheiros ao paperilleiro?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Faltan no servidor $count dos $total ficheiros '
      'sincronizados. Adoita significar un enderezo incorrecto, '
      'un disco do NAS sen montar ou un cartafol baleirado por '
      'erro.';
  @override
  String get syncMassTrashHint =>
      'Se de verdade os borraches noutro dispositivo, confirma: '
      'aquí van ao paperilleiro.';
  @override
  String get syncMassTrashConfirm => 'Mover ao paperilleiro';
  @override
  String syncMassDeleteTitle(int count) =>
      'Borrar $count ficheiros do servidor?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Faltan aquí $count dos $total ficheiros sincronizados. Se '
      'non os borraches ti, cancela e revisa o cartafol da '
      'biblioteca.';
  @override
  String get syncMassDeleteConfirm => 'Borrar do servidor';
  @override
  String get syncStageConnecting => 'Conectando co servidor…';
  @override
  String get syncStageComparing => 'Comparando co servidor…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sincronizando · $done de $total';
  @override
  String get syncStatusWarnings => 'Sincronizada con avisos';
  @override
  String syncConflictsHeader(int count) =>
      'Modificados aquí e no servidor · $count';
  @override
  String get syncConflictHint => 'Non se tocou ningunha das dúas versións';
  @override
  String get syncResolveAction => 'Resolver';
  @override
  String syncFailuresHeader(int count) => 'Sen sincronizar · $count';
  @override
  String get syncFailuresHint => 'Tentaranse de novo na próxima sincronización';
  @override
  String get syncAbortAuth => 'O servidor rexeitou o contrasinal';
  @override
  String get syncAbortMissingPassword => 'Non hai ningún contrasinal gardado';
  @override
  String get syncAbortOffline => 'Non se pode acceder ao servidor';
  @override
  String get syncAbortRemoteMissing => 'O cartafol do servidor xa non está';
  @override
  String get syncAbortUnsupported => 'O servidor xa non funciona como WebDAV';
  @override
  String get syncAbortFailed => 'A sincronización non funcionou';
  @override
  String get syncAbortNotConfirmed => 'Sincronización cancelada';
  @override
  String get syncAbortNothingTouched =>
      'Non se tocou ningún ficheiro. Os teus cambios quedan aquí '
      'ata a próxima sincronización correcta.';
  @override
  String syncLastSuccess(String when) =>
      'Última sincronización correcta: $when';
  @override
  String get syncNoSuccessYet =>
      'Aínda non hai ningunha sincronización correcta';
  @override
  String get syncUpdatePasswordAction => 'Actualizar o contrasinal';
  @override
  String get syncRetryAction => 'Tentar de novo';
  @override
  String get syncOpenSettingsAction => 'Configuración';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sincronizada · 1 ficheiro borrado noutro lugar está no '
            'paperilleiro'
      : 'Sincronizada · $count ficheiros borrados noutro lugar '
            'están no paperilleiro';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sincronizada · 1 conflito por resolver'
      : 'Sincronizada · $count conflitos por resolver';
  @override
  String get syncShowAction => 'Mostrar';
  @override
  String get syncConflictTitle => 'Resolver o conflito';
  @override
  String get syncConflictBinary =>
      'Non é un ficheiro de texto: escolle que copia conservar.';
  @override
  String get syncConflictKeepNote =>
      'A copia que non conserves queda no historial da nota.';
  @override
  String get syncKeepLocal => 'Conservar a deste dispositivo';
  @override
  String get syncKeepRemote => 'Conservar a do servidor';
  @override
  String get syncConflictLoadFailed => 'Non se puideron ler as dúas versións';
  @override
  String get syncResolveFailed => 'Non se puido resolver o conflito';
  @override
  String get syncResolved => 'Conflito resolto';
  @override
  String get syncConflictMoved =>
      'Unha das versións cambiou mentres tanto: o conflito volveuse ler, '
      'escolle de novo.';
  @override
  String get syncSectionWhen => 'Cando sincronizar';
  @override
  String get syncAutoTitle => 'Automaticamente';
  @override
  String get syncAutoSubtitle => 'Tras os cambios, ao abrir e a intervalos';
  @override
  String get syncIntervalTitle => 'Comprobar o servidor cada';
  @override
  String get syncIntervalSubtitle => 'Só coa app aberta';
  @override
  String get syncIntervalDialogBody =>
      'Para ver os cambios feitos noutros dispositivos mentres a app está '
      'aberta. Con “Nunca”, só tras os cambios e ao abrir.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minuto' : '$count minutos';
  @override
  String get syncIntervalNever => 'Nunca';
  @override
  String get syncWifiOnlyTitle => 'Só con Wi-Fi';
  @override
  String get syncWifiOnlySubtitle => 'Con datos móbiles, sincroniza só a man';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 cambio á espera' : '$count cambios á espera';
  @override
  String syncRetryIn(String wait) => 'nova tentativa en $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Agardando polo Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Agardando pola conexión';
  @override
  String get syncMobileDataHint =>
      '“Sincronizar agora” usa igual os datos móbiles.';
  @override
  String get syncQueueKeptHint =>
      'Os cambios quedan aquí, aínda que peches a app, e saen sós cando o '
      'servidor responde.';
  @override
  String get syncAutoPaused => 'Sincronización automática en pausa';
  @override
  String get syncPausedAuthHint =>
      'Retómase cando actualizas o contrasinal ou sincronizas a man.';
  @override
  String get syncPausedServerHint =>
      'Retómase cando corrixes o enderezo ou sincronizas a man.';
  @override
  String get syncPausedConfirmHint =>
      '“Sincronizar agora” mostra o que se borraría e pide confirmación.';
  @override
  String get syncNeedsConfirmation => 'Agardando pola túa confirmación';
  @override
  String get syncMergeIntro =>
      'Os cambios que non se superpoñen xa están unidos; escolle que conservar '
      'onde si se superpoñen.';
  @override
  String get syncMergeClean =>
      'As dúas versións únense soas: non hai nada que se superpoña.';
  @override
  String get syncMergeNoBase =>
      'Non hai unha versión común sobre a que fusionar: escolles ti en cada '
      'punto no que as dúas copias difiren.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Superposición $index de $total';
  @override
  String get syncMergeFromLocal => 'Deste dispositivo';
  @override
  String get syncMergeFromRemote => 'Do servidor';
  @override
  String get syncMergeRemovedLines => 'Liñas eliminadas';
  @override
  String get syncMergeAbsentLines => 'Non está nesta copia';
  @override
  String get syncMergeKeepLocal => 'As miñas';
  @override
  String get syncMergeKeepRemote => 'Do servidor';
  @override
  String get syncMergeKeepBoth => 'Ambas';
  @override
  String get syncMergeSave => 'Gardar a unión';
  @override
  String get syncMergeKeepWhole => 'Ou conserva unha copia enteira';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Omitir';
  @override
  String get welcomeNext => 'Seguinte';
  @override
  String get welcomeBack => 'Atrás';
  @override
  String get welcomeStart => 'Comeza a escribir';
  @override
  String get welcomeClose => 'Pechar';
  @override
  String get welcomeNotesTitle => 'As túas notas son ficheiros';
  @override
  String get welcomeNotesBody =>
      'Unha nota é un ficheiro .md, nos cartafoles que escollas. Sen '
      'conta e sen un formato noso: seguen sendo túas tamén sen o Niman, '
      'e sincronízanse co teu servidor.';
  @override
  String get welcomeModesTitle => 'Escribe como prefiras';
  @override
  String get welcomeModesBody =>
      'Ve a nota co seu formato mentres a escribes, ou escribe o seu '
      'Markdown. Con [[ ligas outra nota; as fórmulas e os diagramas '
      'debúxanse sós.';
  @override
  String get welcomeKindsTitle => 'Unha nota pode ser algo máis';
  @override
  String get welcomeKindsBody =>
      'Unha lista da compra, un taboleiro, un mazo de tarxetas, unha '
      'presentación. Cambia o xeito de vela: o ficheiro segue sendo unha '
      'nota.';
  @override
  String get welcomeWorkTitle => 'Saca adiante algo grande';
  @override
  String get welcomeWorkBody =>
      'Un proxecto reúne unha novela, un curso, unha tese ou un '
      'software. Nun encerado dispós notas e imaxes e únelas con frechas.';
  @override
  String get welcomeReadTitle => 'Le e estuda';
  @override
  String get welcomeReadBody =>
      'Os PDF, os libros e os cómics ábrense onde os deixaches. O que '
      'destacas vai a unha nota, e pode converterse en tarxetas para '
      'repasar.';
  @override
  String get welcomeDaysTitle => 'Segue o fío dos teus días';
  @override
  String get welcomeDaysBody =>
      'Tarefas con prazos e lembretes, unha nota ao día no diario, os '
      'eventos no calendario. O Inicio reúne o que precisas hoxe.';
  @override
  String get welcomeQuestionTitle => 'Xa escribiches Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Isto só decide como arrinca a aplicación. Podes activar ou '
      'desactivar calquera editor en Axustes → Editor cando '
      'queiras.';
  @override
  String get welcomeAnswerNone => 'Nunca';
  @override
  String get welcomeAnswerNoneHint =>
      'O editor en vivo, e a fonte Markdown non se ofrece ata que a '
      'actives.';
  @override
  String get welcomeAnswerSome => 'Un pouco';
  @override
  String get welcomeAnswerSomeHint =>
      'O editor en vivo abre as notas; a fonte Markdown está a un '
      'interruptor.';
  @override
  String get welcomeAnswerFluent => 'Sempre';
  @override
  String get welcomeAnswerFluentHint =>
      'A fonte Markdown, como vén a aplicación.';
  @override
  String get welcomeTourOffer => 'Móstra a aplicación';
  @override
  String get welcomeTourOfferNote =>
      'A visita comeza cando a túa primeira biblioteca está aberta, '
      'e sinala os controis reais.';
  @override
  String get welcomeDeckCommand => 'Que sabe facer o Niman';
  @override
  String get welcomeTourCommand => 'Fai a visita';
  @override
  String get tourDone => 'Feito';
  @override
  String get tourOfferTitle => 'Douche unha volta?';
  @override
  String get tourOfferBody =>
      'Uns cantos pasos pola aplicación, sinalando os controis '
      'reais. Podes parar en calquera paso e retomalo despois desde '
      'a paleta de ordes.';
  @override
  String get tourOfferYes => 'Móstrame';
  @override
  String get tourOfferNo => 'Agora non';
  @override
  String get tourTreeTitle => 'A túa biblioteca';
  @override
  String get tourTreeBody =>
      'Este é o cartafol que escolliches, cartafol por cartafol. '
      'Todo o que fagas a un ficheiro fóra do Niman aparece aquí en '
      'canto chega.';
  @override
  String get tourCreateTitle => 'Crea unha nota';
  @override
  String get tourCreateBody =>
      'Notas, listas, notas de voz, modelos, cartafoles e a nota rápida '
      'comezan todos aquí.';
  @override
  String get tourNoteTitle => 'Unha nota á vez';
  @override
  String get tourNoteBody =>
      'A nota na pantalla; as que abriches quedan en lapelas '
      'enriba, e un segundo panel pode abrirse ao lado nunha ventá '
      'ancha.';
  @override
  String get tourModesTitle => 'Tres xeitos de escribir';
  @override
  String get tourModesBody =>
      'Escribe a fonte Markdown, escríbea tal como se le, ou lea — '
      'este interruptor é por nota, e o axuste da biblioteca decide '
      'que se abre.';
  @override
  String get tourToolbarTitle => 'A barra de ferramentas';
  @override
  String get tourToolbarBody =>
      'Formato na liña na que estás, e as mesmas accións co clic '
      'dereito. Cada construción que o Niman le está na chuleta.';
  @override
  String get tourCheatsheetTitle => 'Cada construción, escrita ao lado';
  @override
  String get tourCheatsheetBody =>
      'Esta é a chuleta. Cada exemplo pódese copiar, e Inserir '
      'ponno na nota que tes aberta.';
  @override
  String get tourCheatsheetOpen => 'Abrila';
  @override
  String get tourDockTitle => 'Esquema, etiquetas, historial';
  @override
  String get tourDockBody =>
      'O esquema da nota, as súas etiquetas e as súas versións '
      'pasadas, ao lado. No móbil o menú da nota abre os mesmos '
      'tres.';
  @override
  String get tourLibraryTitle => 'O menú da biblioteca';
  @override
  String get tourLibraryBody =>
      'A túa biblioteca ten o nome á cabeza da barra. O seu menú abre '
      'outra biblioteca, mostra a sincronización, importa un cartafol e '
      'pecha esta.';
  @override
  String get tourPlacesBody =>
      'Inicio, Notas, Por facer, Diario, Libros, Estudo, Proxectos e '
      'Estatísticas, cada un co seu nome. Un clic dereito nun deles abre '
      'o seu menú: abrilo ao lado das túas notas, ou agochalo da barra.';
  @override
  String get tourBarBody =>
      'Os catro lugares que máis usas; Configuración → Navegación '
      'escóllenos. Os outros están en Máis.';
  @override
  String get tourColumnTitle => 'Unha columna para cada lugar';
  @override
  String get tourColumnBody =>
      'Xunto ás notas, cada lugar ten a súa propia columna: a árbore de '
      'Notas, as vistas de Por facer, o mes do Diario, as estantes de '
      'Libros, os mazos de Estudo. Premer o lugar no que estás móstraa ou '
      'agóchaa.';
  @override
  String get tourSearchBody =>
      'Notas, tarefas, ordes e configuración nunha soa busca: escribe '
      'para saltar a unha, ou para executala.';
  @override
  String get tourCreatePhoneBody =>
      'O + abre a folla Nova: unha nota, unha tarefa, un evento, a '
      'entrada de hoxe do diario e o resto. Mantido premido, fai o propio '
      'do lugar.';
  @override
  String get tourMoreBody =>
      'Os lugares que a barra deixa fóra, despois a biblioteca — cambiar, '
      'sincronización, importar, paperilleiro — e a Configuración.';
  @override
  String get tourNotePhoneBody =>
      'A nota na pantalla. As notas que abriches seguen abertas: o número '
      'da súa barra abre a lista.';
  @override
  String welcomePageOf(int page, int of) => '$page de $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Marca as casiñas aniñadas';
  @override
  String get cascadeChecklistSubtitle =>
      'Marcar unha casiña marca as que están aniñadas debaixo. '
      'Desmarcala déixaas como están.';
  @override
  String get linkPreviewTitle => 'Previsualizar ligazóns';
  @override
  String get linkPreviewSubtitle =>
      'Pasa o rato por riba dunha ligazón na lectura, ou mantén Ctrl (⌘ no '
      'Mac) sobre unha no editor, para ver a nota á que apunta nunha '
      'tarxeta pequena. Nunha pantalla táctil, mantén premida unha ligazón '
      'na lectura.';
  @override
  String get linkPreviewOpen => 'Abrir';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Reconstruír o índice';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Querías dicir $fix?';
  @override
  String get templateHintNoFix =>
      'Non se ofrece ningunha corrección: o texto queda como está escrito.';
  @override
  String get templateHintFixAction => 'Corrixir';
  @override
  String get templateHintDismissAction => 'Descartar';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problema nesta plantilla'
      : '$count problemas nesta plantilla';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Títulos en $named';
  @override
  String wikilinkBlocksIn(String named) => 'Bloques en $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Títulos en toda a biblioteca';
  @override
  String get wikilinkBlocksEverywhere => 'Bloques en toda a biblioteca';
  @override
  String wikilinkPlacesIn(String named) => 'Localizacións en $named';
  @override
  String get wikilinkThisNote => 'esta nota';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ningún título coincide con “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ningún bloque coincide con “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ningunha nota coincide con “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Ningún ficheiro coincide con «$query».';
  @override
  String get wikilinkNoHeading =>
      'esta nota non ten ningún título con ese nome';
  @override
  String get wikilinkNoBlock => 'esta nota non ten ningún bloque con ese id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ningunha nota da biblioteca ten un título así';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ningunha nota da biblioteca ten un bloque con ese id';
  @override
  String get wikilinkNoNote => 'nada na biblioteca ten ese nome nin ese alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Unha páxina escóllese, non se nomea dunha lista: escribe o seu número.';
  @override
  String get wikilinkFooterMove => 'mover';
  @override
  String get wikilinkFooterOr => 'ou';
  @override
  String get wikilinkFooterInsert => 'inserir';
  @override
  String get wikilinkFooterClose => 'pechar';
  @override
  String get suggesterPageHint => 'escribe un número';
  @override
  String get suggesterChapterHint => 'nomea un ficheiro do libro';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'chaves de apertura sen pechar: nada pecha este marcapase';
  @override
  String get templateProblemEmptyPlaceholder =>
      'marcapase baleiro: non hai ningún nome entre as chaves';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'marcapase descoñecido “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” non ten etiqueta: non pregunta nada, e o marcapase queda tal '
      'cal';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” non ten nome: non conta nada, e o marcapase queda tal cal';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” non acepta filtros: o cursor non se coloca, e o marcapase queda '
      'tal cal';
  @override
  String get templateProblemUnclosedQuote =>
      'comiña sen pechar no formato de data: todo o que segue lese como texto '
      'normal';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'token de data descoñecido “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'filtro baleiro: non hai ningún nome despois do “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” despraza unha data: só $formats aceptan un desprazamento, e '
      'só '
      'antes de calquera outro filtro';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” non é un desprazamento de data: un desprazamento é un número '
      'e '
      'unha unidade, como “+7d” ou “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” axústase a $units, non a “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” precisa un número para o seu ancho, e “$argument” non o é';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtro descoñecido “$name”';
  @override
  String get diagramTitle => 'Diagrama';

  @override
  String get fullScreen => 'Pantalla completa';
  @override
  String get commandInsertDiagram => 'Inserir diagrama…';

  @override
  String get toolbarDiagram => 'Diagrama';

  @override
  String diagramAllKinds(int count) => 'Os $count tipos';

  @override
  String get diagramCommonKinds => 'Tipos habituais';

  @override
  String diagramOpensBuilder(String kind) => '$kind, abre o construtor';

  @override
  String diagramInsertsStarter(String kind) => '$kind, insire un modelo';

  @override
  String get diagramKindFlowchart => 'Fluxograma';

  @override
  String get diagramHintFlowchart => 'Pasos e decisións';

  @override
  String get diagramKindSequence => 'Secuencia';

  @override
  String get diagramHintSequence => 'Mensaxes por orde';

  @override
  String get diagramKindPie => 'Gráfico circular';

  @override
  String get diagramHintPie => 'Partes dun todo';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Tarefas con datas';

  @override
  String get diagramKindMindMap => 'Mapa mental';

  @override
  String get diagramHintMindMap => 'Ideas arredor dunha raíz';

  @override
  String get diagramKindTimeline => 'Cronoloxía';

  @override
  String get diagramHintTimeline => 'Eventos por orde';

  @override
  String get diagramKindClass => 'Clases';

  @override
  String get diagramHintClass => 'Tipos e relacións';

  @override
  String get diagramKindState => 'Estados';

  @override
  String get diagramHintState => 'Estados e transicións';

  @override
  String get diagramKindEr => 'Entidade-relación';

  @override
  String get diagramHintEr => 'Entidades e relacións';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Persoas e sistemas';

  @override
  String get diagramKindRequirement => 'Requisitos';

  @override
  String get diagramHintRequirement => 'Necesidades e respostas';

  @override
  String get diagramKindJourney => 'Percorrido do usuario';

  @override
  String get diagramHintJourney => 'Como foi unha tarefa';

  @override
  String get diagramKindGitGraph => 'Gráfico de Git';

  @override
  String get diagramHintGitGraph => 'Ramas e commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Tarxetas en columnas';

  @override
  String get diagramKindQuadrant => 'Cuadrante';

  @override
  String get diagramHintQuadrant => 'Puntos en dous eixes';

  @override
  String get diagramKindXyChart => 'Gráfico XY';

  @override
  String get diagramHintXyChart => 'Barras e liñas';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Fluxos entre nodos';

  @override
  String get diagramKindBlock => 'Bloques';

  @override
  String get diagramHintBlock => 'Bloques nunha grella';

  @override
  String get diagramKindPacket => 'Paquete';

  @override
  String get diagramHintPacket => 'Campos polos seus bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Curvas sobre eixes';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Unha árbore en áreas';

  @override
  String get diagramKindArchitecture => 'Arquitectura';

  @override
  String get diagramHintArchitecture => 'Servizos e ligazóns';

  @override
  String get commandExpandSelection => 'Ampliar a selección';

  @override
  String get commandShrinkSelection => 'Reducir a selección';

  @override
  String get commandGoToHeading => 'Ir ao título';

  @override
  String get commandGoToLine => 'Ir á liña';

  @override
  String get commandNextHeading => 'Título seguinte';

  @override
  String get commandPreviousHeading => 'Título anterior';

  @override
  String get commandToggleFold => 'Alternar pregado';

  @override
  String get commandFoldAll => 'Pregar todo';

  @override
  String get commandUnfoldAll => 'Despregar todo';

  @override
  String goToLineHint(int line, int lines) =>
      'Liña $line de $lines. Escribe un número de liña ou liña:columna.';

  @override
  String get commandInsertTemplate => 'Inserir unha plantilla';
  @override
  String get commandInsertColumns => 'Inserir columnas';

  @override
  String get commandInsertEisenhower => 'Inserir matriz de Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matriz de Eisenhower';

  @override
  String get commandInsertMindMap => 'Inserir mapa mental';

  @override
  String get commandConvertListToMindMap => 'Converter lista en mapa mental';
  @override
  String get commandMoveLineUp => 'Mover a liña cara arriba';
  @override
  String get commandMoveLineDown => 'Mover a liña cara abaixo';
  @override
  String get commandDuplicateLineUp => 'Duplicar a liña cara arriba';
  @override
  String get commandDuplicateLineDown => 'Duplicar a liña cara abaixo';
  @override
  String get commandDeleteLine => 'Eliminar a liña';
  @override
  String get commandInsertLineBelow => 'Inserir liña debaixo';
  @override
  String get commandInsertLineAbove => 'Inserir liña enriba';
  @override
  String get commandSelectLine => 'Seleccionar a liña';

  @override
  String get commandFormatTable => 'Dar formato á táboa';
  @override
  String get commandGoToMatchingBracket => 'Ir ao corchete correspondente';
  @override
  String get commandToggleComment => 'Alternar comentario';
  @override
  String get commandJoinLines => 'Unir liñas';
  @override
  String get commandUpperCase => 'Transformar en maiúsculas';
  @override
  String get commandLowerCase => 'Transformar en minúsculas';
  @override
  String get commandTitleCase => 'Transformar en formato de título';
  @override
  String get commandSortLinesAscending => 'Ordenar liñas de forma ascendente';
  @override
  String get commandSortLinesDescending => 'Ordenar liñas de forma descendente';
  @override
  String get toolMindMapSubtitle =>
      'Substitúe a lista no cursor por un mapa mental';

  @override
  String get toolMindMapNeedsList => 'O cursor non está nunha lista';

  @override
  String get toolEisenhowerSubtitle =>
      'Unha grella de tarefas urxentes e importantes';

  @override
  String get eisenhowerUrgent => 'Urxente';

  @override
  String get eisenhowerNotUrgent => 'Non urxente';

  @override
  String get eisenhowerImportant => 'Importante';

  @override
  String get eisenhowerNotImportant => 'Non importante';

  @override
  String get toolNeedsEditor => 'A nota non está aberta no editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Recoñecemento de texto';

  @override
  String get ocrIntro =>
      'Le o texto dos PDF escaneados e das imaxes nunha nota ao seu '
      'carón. Todo funciona neste dispositivo: o motor e cada '
      'idioma descárganse unha soa vez, cando se precisan por '
      'primeira vez.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Biblioteca do sistema';

  @override
  String get ocrEngineBundled => 'Incluído na app';

  @override
  String get ocrEngineUnavailable => 'Non hai motor para este dispositivo';

  @override
  String get ocrEngineDeleteTitle => 'Eliminar o motor?';

  @override
  String get ocrQualityTitle => 'Calidade';

  @override
  String get ocrQualityFast => 'Rápida';

  @override
  String get ocrQualityBest => 'Mellor';

  @override
  String get ocrQualityHint =>
      'Rápida: 1–4 MB por idioma, áxil en calquera dispositivo. '
      'Mellor: 10–15 MB por idioma, máis precisa en escaneos '
      'difíciles, de dúas a tres veces máis lenta. Cada calidade '
      'ten os seus idiomas.';

  @override
  String get ocrLanguageTitle => 'Idioma predeterminado';

  @override
  String get ocrAlsoTitle => 'Segundo idioma';

  @override
  String get ocrAlsoSubtitle => 'Para páxinas que mesturan dous idiomas';

  @override
  String get ocrAlsoNone => 'Ningún';

  @override
  String ocrOnDevice(String size) => 'Neste dispositivo · $size';

  @override
  String get ocrOtherLanguages => 'Outros idiomas';

  @override
  String ocrSearchLanguages(int count) => 'Buscar entre $count idiomas';

  @override
  String get ocrLanguageDefault => 'Predeterminado';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Eliminar $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Isto libera $size. Volverá descargarse cando o recoñecemento '
      'de texto o precise.';

  @override
  String get ocrRecognizeAction => 'Recoñecer o texto';

  @override
  String get ocrPagesTitle => 'Páxinas';

  @override
  String ocrPagesAll(int count) => 'As $count';

  @override
  String ocrPagesThis(int page) => 'Esta páxina ($page)';

  @override
  String get ocrPagesFrom => 'De';

  @override
  String get ocrPagesTo => 'a';

  @override
  String get ocrSavedAs => 'Gardarase como';

  @override
  String get ocrSavedAsHint =>
      'Unha nota ao carón do ficheiro, unha sección por páxina. A '
      'busca atópaa coma calquera nota.';

  @override
  String get ocrPdfHasText =>
      'Este PDF xa contén texto: quizais non faga falta recoñecelo.';

  @override
  String ocrNeedsDownload(String size) => 'Primeiro, unha descarga de $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Só unha vez: despois funciona sen conexión.';

  @override
  String get ocrDownloadAndRecognize => 'Descargar e recoñecer';

  @override
  String ocrRecognizing(int page, int total) =>
      'Recoñecendo p. $page de $total';

  @override
  String get ocrPreparing => 'Descargando o que precisa o recoñecemento…';

  @override
  String ocrRecognized(int words) => 'Texto recoñecido · $words palabras';

  @override
  String get ocrOpenText => 'Abrir o texto';

  @override
  String get ocrFailed => 'Fallou o recoñecemento de texto';

  @override
  String get commandNeedOcrFile => 'Precisa un PDF ou unha imaxe na pantalla';

  @override
  String get ocrTextTitle => 'Texto';

  @override
  String get ocrScanTitle => 'Escaneo';

  @override
  String get ocrOpenAsNote => 'Abrir como nota';

  @override
  String get ocrShowText => 'Amosar o texto';

  @override
  String get ocrHideText => 'Agochar o texto';

  @override
  String get ocrCopyText => 'Copiar';
  @override
  String get ocrAreaTitle => 'Texto recoñecido';
  @override
  String get ocrAreaAction => 'Texto dunha área';
  @override
  String get ocrAreaNothing => 'Non se atopou texto.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page: $lines liñas perderon o seu lugar no escaneo. Alí '
      'as anotacións van á páxina enteira.';

  @override
  String ocrRecognizeAgain(int page) => 'Recoñecer de novo a p. $page';

  @override
  String get captureWebPage => 'Capturar páxina web';

  @override
  String get capturePageField => 'Páxina';

  @override
  String get captureFromClipboard => 'Tomada do portapapeis.';

  @override
  String get captureInvalidUrl =>
      'Un enderezo web comeza por http:// ou https://.';

  @override
  String get captureRead => 'Ler';

  @override
  String get captureDownloading => 'Descargando…';

  @override
  String captureDownloaded(String size) => 'Descargada · $size';

  @override
  String captureFewWords(int words) => 'Só se atoparon $words palabras';

  @override
  String get captureRunningBrowser => 'Executando a páxina nun navegador…';

  @override
  String get captureBrowserPrivacy =>
      'O navegador execútase agochado, cun perfil propio que se borra '
      'despois: o teu navegador e as súas sesións non se tocan.';

  @override
  String get captureReadInBrowser =>
      'Lida despois de executar a páxina nun navegador';

  @override
  String get captureNoArticle =>
      'Non se atopou ningún artigo: a nota conserva o título, a descrición e '
      'a ligazón.';

  @override
  String get captureTitleField => 'Título';

  @override
  String get captureFolderField => 'Cartafol';

  @override
  String get captureAddTag => 'Engadir unha etiqueta';

  @override
  String get capturePreview => 'Vista previa';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words palabras · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Descargar as $count imaxes en $folder/';

  @override
  String get captureRemoved => 'Eliminado';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts e $styles estilos';

  @override
  String get captureRemovedMenu => 'O menú de navegación';

  @override
  String get captureRemovedBanner => 'Un aviso de cookies';

  @override
  String captureRemovedAround(int words) =>
      'O resto da páxina · $words palabras';

  @override
  String get captureSaveNote => 'Gardar nota';

  @override
  String get captureSaving => 'Gardando…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman non puido ler esta páxina: só amosa o texto tras iniciar sesión '
      'ou cun script que non se puido executar. [Abre a ligazón](<$url>) '
      'para lela.';

  @override
  String get captureFailScheme => 'Só se poden capturar páxinas http e https.';

  @override
  String get captureFailRedirects => 'A páxina redirixe demasiadas veces.';

  @override
  String get captureFailTimeout => 'A páxina non respondeu a tempo.';

  @override
  String get captureFailTooLarge => 'A páxina ocupa máis de 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Isto non é unha páxina web: é un ficheiro, un PDF ou unha imaxe.';

  @override
  String captureFailStatus(String code) =>
      'O sitio respondeu cun erro ($code).';

  @override
  String get captureFailNetwork =>
      'Non se puido acceder á páxina: comproba a conexión.';

  @override
  String get captureDropHint => 'Solta para capturar esta páxina';

  @override
  String get captureDropDetail => 'Ábrese o diálogo de captura con ela.';

  @override
  String get captureSaveToNiman => 'Gardar en Niman';

  @override
  String get captureBackgroundHint =>
      'Volves ao navegador; unha notificación avisarate cando a nota estea '
      'lista.';

  @override
  String get captureAppendToNote => 'Engadir a unha nota';

  @override
  String get captureAppend => 'Engadir';

  @override
  String captureReadingHost(String host) => 'Lendo $host…';

  @override
  String captureSavedTitle(String title) => 'Gardado: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words palabras · $images imaxes';

  @override
  String get captureSavedUnreadable => 'Gardado sen o artigo';

  @override
  String captureUnreadableBody(String host) =>
      'Non se puido ler $host: consérvanse o título, a descrición e a ligazón';

  @override
  String captureQuoteAdded(String note) => 'Cita engadida a $note';

  @override
  String captureQuoteFrom(String title) => 'de «$title»';

  @override
  String captureFailedTitle(String host) => 'Non se puido capturar $host';

  @override
  String get captureShowFolder => 'Amosar o cartafol';

  @override
  String get captureOpen => 'Abrir';

  @override
  String get captureQuote => 'Cita';

  @override
  String captureNewNoteIn(String folder) => 'Nota nova en $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Descargar as imaxes en $folder/';

  @override
  String get highlightAction => 'Destacar';

  @override
  String get highlightMark => 'Destacado';
  @override
  String get gatherHighlightsAction => 'Reunir os resaltados';
  @override
  String get gatherHighlightsEmpty =>
      'Aínda non hai nada resaltado nin anotado.';
  @override
  String get gatherHighlightsKeep => 'Gardar na nota de anotacións';
  @override
  String get gatherHighlightsKept => 'Gardado na nota de anotacións.';
  @override
  String get gatherHighlightsHeading => 'Resaltados';

  @override
  String get highlightRemove => 'Quitar o destacado';

  @override
  String get highlightFailed => 'Non se puido gardar o destacado';

  @override
  String get highlightYellow => 'Amarelo';

  @override
  String get highlightGreen => 'Verde';

  @override
  String get highlightBlue => 'Azul';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Escoitar';

  @override
  String get highlightInYellow => 'Destacar en amarelo';

  @override
  String get highlightInGreen => 'Destacar en verde';

  @override
  String get highlightInBlue => 'Destacar en azul';

  @override
  String get highlightInPink => 'Destacar en rosa';

  @override
  String get otherApps => 'Outras aplicacións';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Tradutores, asistentes, busca: 1 aplicación'
      : 'Tradutores, asistentes, busca: $count aplicacións';

  @override
  String get otherAppsPinned => 'Fixadas';

  @override
  String get otherAppsAll => 'Todas';

  @override
  String get otherAppsPinHint =>
      'A chincheta pon unha aplicación na primeira folla, enriba de «Outras '
      'aplicacións».';

  @override
  String otherAppsFailed(String app) => '$app non puido recibir o texto';

  @override
  String get otherAppsBack => 'Volver a Máis';

  @override
  String get highlightCopy => 'Copiar';

  @override
  String get pasteAsMarkdown => 'Pegar como Markdown';

  @override
  String get pastedAsTable => 'Pegado como táboa';

  @override
  String get pastedAsLink => 'Pegado como ligazón';

  @override
  String get pasteAsText => 'Pegar como texto';

  @override
  String attachFailed(String name) => 'Non se puido anexar $name';

  @override
  String get pastedAsMarkdown => 'Pegado como Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Pegado como Markdown · coa ligazón a $host';

  @override
  String get settingsAreaNavigation => 'Navegación';

  @override
  String get navigationIntro =>
      'Arrastra un lugar a onde o queiras; un oculto segue na paleta de '
      'comandos. Nun ordenador, a columna da esquerda mostra todos agás os '
      'ocultos, nesta orde.';

  @override
  String get navigationScopeLibrary => 'Esta biblioteca';

  @override
  String get navigationScopeDevice => 'Só neste dispositivo';

  @override
  String get tabMore => 'Máis';
  @override
  String get navigationPhoneBar => 'Barra do teléfono';
  @override
  String get navigationSectionBar => 'Na barra';
  @override
  String get navigationSectionMore => 'En «Máis»';
  @override
  String get navigationSectionHidden => 'Agochados';
  @override
  String get navigationNothingHidden => 'Non hai nada agochado';
  @override
  String get navigationMoveToBar => 'Mover á barra';
  @override
  String get navigationMoveUnderMore => 'Mover a «Máis»';
  @override
  String get navigationBarFull =>
      'Na barra caben catro lugares: quita un primeiro';
  @override
  String get navigationLastInBar => 'Un lugar queda sempre na barra';
  @override
  String navigationNotInBar(String place) => '$place non pode estar na barra';
  @override
  String backToPlace(String place) => 'volver a $place';
  @override
  String get morePlaces => 'Lugares';
  @override
  String get moreImportConvert => 'Importar e converter';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflito' : '$count conflitos';
  @override
  String get navigationAlwaysShown => 'Sempre visible';
  @override
  String get featuresTitle => 'Funcións';
  @override
  String get featureOffInFeatures => 'Desactivado en Funcións';
  @override
  String get featureOffInLibrary => 'Desactivado nesta biblioteca';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Desactivado nesta biblioteca: $feature';
  @override
  String get featureNameSearch => 'Busca';
  @override
  String get featureNameQuickNote => 'Nota rápida';
  @override
  String get featureNameTemplates => 'Plantillas';
  @override
  String get featureNameCapture => 'Captura web';
  @override
  String get featureNameTodo => 'Tarefas e lembranzas';
  @override
  String get featureNameJournal => 'Diario';
  @override
  String get featureNameCalendar => 'Calendario';
  @override
  String get featureNameLists => 'Listas';
  @override
  String get featureNameShopping => 'Listas da compra';
  @override
  String get featureNameAudio => 'Notas de voz';
  @override
  String get featureNameTranscription => 'Transcrición';
  @override
  String get featureNameSlides => 'Presentacións';
  @override
  String get featureNameFlashcards => 'Tarxetas e estudo';
  @override
  String get featureNameReaders => 'Lectores de PDF, EPUB e cómics';
  @override
  String get featureNameAnnotations => 'Anotacións';
  @override
  String get featureNameOcr => 'Recoñecemento de texto';
  @override
  String get featureNameHome => 'Inicio';
  @override
  String get featureNameWidgets => 'Widgets da pantalla de inicio';
  @override
  String get featuresDescription =>
      'Que usa esta biblioteca. Desactivar algo non borra nada dos teus '
      'ficheiros.';
  @override
  String get featuresPresetLabel => 'Predefinición';
  @override
  String get featurePresetEverything => 'Todo';
  @override
  String get featurePresetWriting => 'Escritura';
  @override
  String get featurePresetNotesOnly => 'Só notas';
  @override
  String get featurePresetTasks => 'Tarefas e diario';
  @override
  String get featurePresetCustom => 'Personalizado';
  @override
  String get featurePresetEverythingHint => 'toda a app';
  @override
  String get featurePresetWritingHint => 'notas, busca, modelos, lectores';
  @override
  String get featurePresetNotesOnlyHint => 'notas, busca, ligazóns';
  @override
  String get featurePresetTasksHint => 'tarefas, diario, calendario, Inicio';
  @override
  String get featuresSectionFinding => 'Buscar e escribir';
  @override
  String get featuresSectionPlanning => 'Planificación';
  @override
  String get featuresSectionKinds => 'Tipos de nota';
  @override
  String get featuresSectionReading => 'Lectura';
  @override
  String get featuresSectionAround => 'Arredor da app';
  @override
  String featureNeeds(String feature) => 'Precisa de $feature';
  @override
  String get featureAboutSearch => 'Atopa palabras en todas as notas';
  @override
  String get featureAboutQuickNote => 'Unha nota sempre á man';
  @override
  String get featureAboutTemplates => 'Notas novas que xa comezan cubertas';
  @override
  String get featureAboutCapture => 'Garda páxinas web e citas como notas';
  @override
  String get featureAboutTodo => 'Cousas por facer en todo.txt, con lembranzas';
  @override
  String get featureAboutJournal => 'Unha nota ao día';
  @override
  String get featureAboutCalendar => 'Eventos en calendar.txt, con lembranzas';
  @override
  String get featureAboutLists => 'Notas con elementos para marcar';
  @override
  String get featureAboutShopping => 'Que mercar, e canto';
  @override
  String get featureAboutAudio => 'Gravacións de voz dentro dunha nota';
  @override
  String get featureAboutTranscription =>
      'Converte as gravacións de voz en texto';
  @override
  String get featureAboutSlides => 'Notas amosadas como presentación';
  @override
  String get featureAboutFlashcards =>
      'Tarxetas con pregunta e resposta, para aprender de memoria';
  @override
  String get featureAboutKanban =>
      'Tarxetas que pasan dunha columna a outra segundo avanza o traballo';
  @override
  String get featureAboutReaders => 'Abre PDF, libros e cómics dentro de Niman';
  @override
  String get featureAboutAnnotations => 'Realces e comentarios sobre o que les';
  @override
  String get featureAboutCatalogs =>
      'Atopa e descarga libros de catálogos en liña';
  @override
  String get featureAboutOcr => 'Le o texto das imaxes e dos escaneos';
  @override
  String get featureAboutHome =>
      'Unha páxina inicial cos mosaicos que escollas';
  @override
  String get featureAboutWidgets =>
      'As túas tarefas e notas na pantalla de inicio do teléfono';
  @override
  String get featureOffSearch =>
      'Desactivado: sen pantalla nin comandos de busca';
  @override
  String get featureOffQuickNote =>
      'Desactivado: o texto compartido vai a Importar';
  @override
  String get featureOffTemplates =>
      'Desactivado: as notas novas e as entradas do diario comezan co seu '
      'contido por defecto';
  @override
  String get featureOffCapture =>
      'Desactivado: sen captura de páxinas; as ligazóns seguen sendo ligazóns '
      'normais';
  @override
  String get featureOffTodo =>
      'Desactivado: todo.txt segue sendo un ficheiro normal; sen lembranzas';
  @override
  String get featureOffJournal =>
      'Desactivado: as entradas seguen sendo notas normais';
  @override
  String get featureOffCalendar =>
      'Desactivado: calendar.txt segue sendo un ficheiro normal; sen '
      'lembranzas de eventos';
  @override
  String get featureOffKind => 'Desactivado: ábrense como notas normais';
  @override
  String get featureOffTranscription =>
      'Desactivado: sen acción de transcribir; as notas de voz seguen '
      'gravándose e reproducíndose';
  @override
  String get featureOffReaders => 'Desactivado: ábrense na app do sistema';
  @override
  String get featureOffAnnotations =>
      'Desactivado: sen realces nin marcas; as notas xa creadas quedan';
  @override
  String get featureOffOcr =>
      'Desactivado: sen dixitalización; o texto xa lido queda';
  @override
  String get featureOffHome =>
      'Desactivado: sen pantalla nin mosaicos de Inicio';
  @override
  String get featureOffWidgets =>
      'Desactivado: os widgets amosan que está desactivado';
  @override
  String get featuresIntroTitle => 'Escolle o que usa esta biblioteca';
  @override
  String get featuresIntroBody =>
      'Niman agora déixache escoller o que usa esta biblioteca. Todo está '
      'activado; desactiva o que non necesites. Poderás cambialo máis tarde '
      'en Configuración → Funcións.';
  @override
  String get featuresIntroDone => 'Feito';
  @override
  String get featuresCreatedTitle => 'Para que serve esta biblioteca?';
  @override
  String get featuresCreatedBody =>
      'Escolle un punto de partida. Só axusta os interruptores de abaixo; '
      'podes cambiar calquera, agora ou máis tarde en Configuración → '
      'Funcións.';
  @override
  String get featuresShowIntroTitle => 'Amosar esta introdución outra vez';
  @override
  String get featuresShowIntroBody =>
      'A tarxeta que explica esta pantalla. Non cambia ningún interruptor.';
  @override
  String get featuresShowIntroAction => 'Amosar';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 lembranza cancelada' : '$count lembranzas canceladas';
  @override
  String get navigationStart => 'Ábrese en';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden está oculto: a app ábrese en $start.';

  @override
  String get newSlidesTitle => 'Nova presentación';

  @override
  String get newSlidesDefault => 'A miña presentación';

  @override
  String get showSlidesTooltip => 'Amosar as diapositivas';

  @override
  String get slidesPresent => 'Presentar';

  @override
  String get slidesPresenterView => 'Vista do presentador';

  @override
  String get slidesMarkdownPreview => 'Vista previa Markdown';

  @override
  String get slidesExportPdf => 'Exportar as diapositivas como PDF';

  @override
  String get slidesSpeakerNotes => 'Notas do orador';

  @override
  String get slidesOverview => 'Vista xeral';

  @override
  String get slidesNotes => 'Notas';

  @override
  String get slidesExit => 'Saír';

  @override
  String get slidesPrevious => 'Anterior';

  @override
  String get slidesNext => 'Seguinte';

  @override
  String get slidesNow => 'Agora';

  @override
  String get slidesElapsed => 'Transcorrido';

  @override
  String get slidesSlideOnly => 'Só a diapositiva';

  @override
  String get slidesPause => 'Pausa';

  @override
  String get slidesRestart => 'Reiniciar';

  @override
  String get slidesSwipeToExit => 'Esvara cara abaixo para saír';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Precisa dunha presentación aberta';

  @override
  String get slidesTemplateSecond => 'Segunda diapositiva';

  @override
  String get slidesTemplatePoint => 'Un punto';

  @override
  String get slidesTemplateNote => 'que dicir aquí — só ti o ves.';

  @override
  String get tabHome => 'Inicio';

  @override
  String get homeTileActions => 'Accións';

  @override
  String get homeTileJournalToday => 'Diario de hoxe';

  @override
  String get homeTileTasksDue => 'Tarefas pendentes';

  @override
  String get homeTileRecent => 'Modificadas recentemente';
  @override
  String get homeTileContinueReading => 'Continuar lendo';

  @override
  String get homeTilePinned => 'Fixadas';

  @override
  String get homeTileJournalCalendar => 'Calendario do diario';

  @override
  String get homeTileTopTags => 'Etiquetas principais';

  @override
  String get homeTileRandomNote => 'Nota ao chou';

  @override
  String get homeTileSearch => 'Busca gardada';

  @override
  String get homeJournalEmpty => 'Aínda non hai nada escrito hoxe.';

  @override
  String get homeJournalWrite => 'Escribir a entrada de hoxe';

  @override
  String get homeTasksEmpty => 'Non hai tarefas abertas.';
  @override
  String get homeTileEventsToday => 'Eventos de hoxe';
  @override
  String get homeEventsEmpty => 'Sen eventos hoxe';

  @override
  String get homeNotesEmpty => 'Aínda non hai notas.';
  @override
  String get homeReadingEmpty =>
      'Aínda non comezaches ningún libro, cómic ou PDF.';

  @override
  String get homePinnedEmpty => 'Fixa unha nota e aparecerá aquí.';

  @override
  String get homeTagsEmpty => 'Aínda non hai etiquetas.';

  @override
  String get homeSearchEmpty => 'Sen coincidencias.';

  @override
  String get homeSearchNoQuery => 'Aínda non hai consulta.';

  @override
  String get homeRandomAnother => 'Outra';

  @override
  String get homeEdit => 'Editar inicio';

  @override
  String get homeEditDone => 'Feito';

  @override
  String get homeReset => 'Restablecer';

  @override
  String get homeResetTitle => 'Restablecer o inicio?';

  @override
  String get homeResetBody =>
      'Todos os mosaicos volven ao inicio predeterminado.';

  @override
  String get homeUseLibraryTitle => 'Usar o inicio da biblioteca?';

  @override
  String get homeUseLibraryBody =>
      'Descártase o inicio propio deste dispositivo e aquí volve aparecer o '
      'da biblioteca.';

  @override
  String get homeUseLibraryConfirm => 'Descartar';

  @override
  String get homeAddTiles => 'Engadir mosaicos';

  @override
  String get homeHiddenTiles => 'Agochados';

  @override
  String get homeTileOnHome => 'No inicio';

  @override
  String get homeTileHide => 'Agochar';

  @override
  String get homeTileShow => 'Amosar';

  @override
  String get homeTileMove => 'Mover e cambiar o tamaño';

  @override
  String get homeMoveLeft => 'Mover á esquerda';

  @override
  String get homeMoveRight => 'Mover á dereita';

  @override
  String get homeMoveUp => 'Mover arriba';

  @override
  String get homeMoveDown => 'Mover abaixo';

  @override
  String get homeWider => 'Máis ancho';

  @override
  String get homeNarrower => 'Máis estreito';

  @override
  String get homeTaller => 'Máis alto';

  @override
  String get homeShorter => 'Máis baixo';

  @override
  String get homeTileSettings => 'Axustes do mosaico';

  @override
  String get homeSearchName => 'Nome';

  @override
  String get homeSearchQuery => 'Consulta';

  @override
  String get homeSearchQueryHint => 'Palabras, ou clave = valor';

  @override
  String get homeGridHint =>
      'Arrastra un mosaico para movelo, e a súa esquina para cambiar o '
      'tamaño.';

  @override
  String get homeColumnHint =>
      'Mantén premido un mosaico e arrástrao para movelo. Arrastra a súa '
      'esquina para cambiar o tamaño.';

  @override
  String get homeActionAdd => 'Engadir acción';

  @override
  String get homeActionAsk => 'Preguntar';

  @override
  String get homeActionAskHint => 'Pregúntase ao premer o botón';

  @override
  String get homeActionCaptureFolder => 'O cartafol das capturas';

  @override
  String get homeActionDefaultFolder => 'Onde van as notas novas';

  @override
  String get homeActionContext => 'Contexto';

  @override
  String get homeActionEdit => 'Editar acción';

  @override
  String get homeActionFieldAdd => 'Engadir campo';

  @override
  String get homeActionFieldKey => 'Clave do frontmatter';

  @override
  String get homeActionFields => 'Campos';

  @override
  String get homeActionFixed => 'Fixo';

  @override
  String get homeActionFixedHint => 'Texto, ou {{date}}';

  @override
  String get homeActionFolder => 'Cartafol';

  @override
  String get homeActionIcon => 'Icona';

  @override
  String get homeActionKind => 'Fai';

  @override
  String get homeActionKindOpenNote => 'Abrir unha nota';

  @override
  String get homeActionLabel => 'Etiqueta';

  @override
  String get homeActionNoNote => 'Non se escolleu ningunha nota';

  @override
  String get homeActionNote => 'Nota';

  @override
  String get homeActionNoTemplate => 'Ningún: unha nota baleira';

  @override
  String get homeActionNoteName => 'Nome';

  @override
  String get homeActionOpenAfter => 'Abrir despois de crear';

  @override
  String get homeActionProject => 'Proxecto';

  @override
  String get homeActionTemplate => 'Modelo';

  @override
  String homeActionMissing(String path) => '$path xa non está na biblioteca';

  @override
  String get flashcardsName => 'Tarxetas';
  @override
  String get newFlashcardsTitle => 'Tarxetas novas';
  @override
  String get newFlashcardsDefault => 'As miñas tarxetas';
  @override
  String get showFlashcardsTooltip => 'Mostrar as tarxetas';
  @override
  String get flashcardsNoCategory => 'Sen categoría';
  @override
  String flashcardsDueCount(int count) => '$count pendentes';
  @override
  String flashcardsNewCount(int count) => '$count novas';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 tarxeta' : '$count tarxetas';
  @override
  String flashcardsStudyCount(int count) => 'Estudar $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Estudar 1 tarxeta' : 'Estudar $count tarxetas';
  @override
  String get flashcardsStudyDeck => 'Estudar este mazo';
  @override
  String get flashcardsAddCard => 'Engadir tarxeta';
  @override
  String get flashcardsQuestion => 'Pregunta';
  @override
  String get flashcardsAnswer => 'Resposta';
  @override
  String get flashcardsNextColumn => 'Seguinte';
  @override
  String get flashcardsDue => 'Pendente';
  @override
  String get flashcardsNew => 'Nova';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'en 1 día' : 'en $count días';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'en 1 mes' : 'en $count meses';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'en 1 ano' : 'en $count anos';
  @override
  String get flashcardsRepeated => 'Repetida';
  @override
  String get flashcardsRepeatedTip =>
      'Esta pregunta aparece máis dunha vez no mazo';
  @override
  String get flashcardsEmpty => 'Aínda non hai tarxetas';
  @override
  String get flashcardsEditCard => 'Editar tarxeta';
  @override
  String get highlightCardsAction => 'Crear unha tarxeta';
  @override
  String get highlightCardsCommand =>
      'Crear tarxetas cos subliñados deste libro…';
  @override
  String get highlightCardsTitle => 'Tarxetas dos subliñados';
  @override
  String get highlightCardsCategory => 'Categoría do mazo';
  @override
  String get highlightCardsExisting => 'Un mazo existente…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Tarxetas creadas: $made · xa estaban: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Esa nota non é un mazo de tarxetas';
  @override
  String get highlightCardsNone => 'Ningún subliñado para crear tarxetas';
  @override
  String get flashcardsSuspend => 'Suspender a tarxeta';
  @override
  String get flashcardsResume => 'Retomar a tarxeta';
  @override
  String get flashcardsBury => 'Aprazar ata mañá';
  @override
  String get flashcardsSuspended => 'Suspendida';
  @override
  String get flashcardsBuried => 'Aprazada';
  @override
  String get flashcardsLeech => 'Difícil';
  @override
  String get flashcardsSentence => 'Frase';
  @override
  String get flashcardsEditNote =>
      'O progreso consérvase mentres a pregunta non cambie. Niman '
      'reescribe esta tarxeta na nota.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 fila de táboa' : '$count filas de táboa';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 liña ::' : '$count liñas ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 oco' : '$count ocos';
  @override
  String get flashcardsEditMarkdown => 'Editar como Markdown';
  @override
  String get flashcardsColumnsTitle => 'Columnas de pregunta e resposta';
  @override
  String get flashcardsQuestionColumn => 'Columna da pregunta';
  @override
  String get flashcardsAnswerColumn => 'Columna da resposta';
  @override
  String get flashcardsColumnsNone =>
      'Ningunha táboa desta nota ten máis de dúas columnas.';
  @override
  String get flashcardsResetAction => 'Reiniciar a revisión deste mazo';
  @override
  String get flashcardsResetTitle => 'Reiniciar a revisión?';
  @override
  String get flashcardsResetBody =>
      'Cada tarxeta do mazo volve ser nova. A nota non cambia.';
  @override
  String get flashcardsResetConfirm => 'Reiniciar';
  @override
  String get commandNeedFlashcardNote => 'Require unha nota de tarxetas aberta';

  @override
  String get flashcardsCardsLabel => 'Tarxetas';
  @override
  String get flashcardsShowAnswer => 'Amosar a resposta';
  @override
  String get flashcardsGradeAgain => 'Outra vez';
  @override
  String get flashcardsGradeHard => 'Difícil';
  @override
  String get flashcardsGradeGood => 'Ben';
  @override
  String get flashcardsGradeEasy => 'Doado';
  @override
  String get flashcardsToday => 'hoxe';
  @override
  String get flashcardsTomorrow => 'mañá';
  @override
  String flashcardsReviewTitle(String deck) => 'Estudo · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count outra vez';
  @override
  String get flashcardsDoneToday => 'Feito por hoxe';
  @override
  String flashcardsReviewedCount(int count) => '$count repasadas';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Seguintes: $when';
  @override
  String get flashcardsNothingScheduled => 'Ningunha tarxeta programada';
  @override
  String get flashcardsNextDeck => 'Seguinte mazo';
  @override
  String get flashcardsBackToDeck => 'Volver ao mazo';
  @override
  String get flashcardsEndReview => 'Rematar o repaso';
  @override
  String get tabStudy => 'Estudo';
  @override
  String get studyEmpty => 'Aínda non hai mazos';
  @override
  String get studyEmptyHint =>
      'Unha nota con type: flashcard é un mazo de tarxetas.';
  @override
  String get studyStatsTitle => 'Estatísticas';
  @override
  String get studyStatsForecast => 'Pendentes nos próximos 14 días';
  @override
  String get studyStatsReviewed =>
      'Tarxetas revisadas por última vez nos últimos 14 días';
  @override
  String studyStatsRetention(int percent) => 'Lembradas: $percent%';
  @override
  String studyStatsStreak(int days) => 'Serie en días: $days';
  @override
  String get studyStatsToday => 'Hoxe';
  @override
  String get statisticsWeek => 'Semana';
  @override
  String get statisticsMonth => 'Mes';
  @override
  String get statisticsYear => 'Ano';
  @override
  String get statisticsTasks => 'Tarefas feitas';
  @override
  String get statisticsJournal => 'Días de diario';
  @override
  String get statisticsBooks => 'Libros rematados';
  @override
  String get statisticsReading => 'Tempo de lectura';
  @override
  String get statisticsStudy => 'Tempo de estudo';
  @override
  String get statisticsCards => 'Tarxetas repasadas';
  @override
  String get statisticsWords => 'Palabras escritas';
  @override
  String get statisticsNotes => 'Notas creadas';
  @override
  String statisticsSince(String date) => 'desde o $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'As tarefas, os días de diario e os libros rematados cóntanse a '
      'partir dos teus ficheiros, ata onde chegan.';
  @override
  String get statisticsFromRecord =>
      'Os demais números cóntanse desde o día en que se activou o '
      'rexistro.';
  @override
  String get statisticsNothing => 'Nada neste día';
  @override
  String statisticsActiveDays(int days) => 'Días activos: $days';
  @override
  String get statisticsLess => 'Menos';
  @override
  String get statisticsMore => 'Máis';
  @override
  String get statisticsRecorded => 'Que se rexistra';
  @override
  String get statisticsAskTitle =>
      'Rexistrar a túa actividade nesta biblioteca?';
  @override
  String get statisticsAskBody =>
      'Niman xa conta as tarefas, os días de diario e os libros '
      'rematados a partir dos teus ficheiros. Isto só o pode contar '
      'desde agora:';
  @override
  String get statisticsReadingHint => 'Minutos ao día, en libros, PDF e cómics';
  @override
  String get statisticsStudyHint => 'Minutos e tarxetas ao día';
  @override
  String get statisticsWordsHint =>
      'Palabras escritas e notas creadas ao día, en todas as notas';
  @override
  String get statisticsAskPrivacy =>
      'Só se gardan totais diarios, no cartafol da biblioteca: sen '
      'títulos nin texto. Sincronízanse coa biblioteca. Nunha '
      'biblioteca compartida son os de todos xuntos, sen nomes.';
  @override
  String get statisticsRecord => 'Rexistrar';
  @override
  String get statisticsPrevious => 'Período anterior';
  @override
  String get statisticsNext => 'Período seguinte';
  @override
  String get homeTileActivity => 'Actividade';
  @override
  String get statisticsThisWeek => 'Esta semana';
  @override
  String get studyStatsRecorded => 'Tarxetas revisadas nos últimos 14 días';
  @override
  String get statisticsGoals => 'Obxectivos';
  @override
  String get statisticsGoalsHint =>
      'Móstranse na páxina Estatísticas e no recadro Actividade. Sen '
      'notificacións';
  @override
  String get statisticsGoalBooks => 'Libros nun ano';
  @override
  String get statisticsGoalMinutes => 'Minutos de lectura ao día';
  @override
  String statisticsBooksIn(String year) => 'Libros en $year';
  @override
  String get statisticsReadToday => 'Lido hoxe';
  @override
  String statisticsOf(String done, String goal) => '$done de $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Precisa que se rexistre o tempo de lectura';
  @override
  String get featureAboutStatistics =>
      'Tarefas feitas, días de diario, libros rematados, e o tempo e '
      'as palabras que lle deixes contar';
  @override
  String get featureOffStatistics =>
      'Desactivado: sen páxina, e non se rexistra nada. O rexistrado '
      'queda';
  @override
  String get settingsWordsStatistics =>
      'actividade, seguimento, tempo de lectura, palabras, privacidade';
  @override
  String get settingsNewCardsPerDay => 'Tarxetas novas ao día';
  @override
  String get settingsNewCardsPerDayHint =>
      'Por mazo. 0 non amosa tarxetas novas.';
  @override
  String get settingsSuspendLeeches => 'Suspender as tarxetas difíciles';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Unha tarxeta que esqueciches $lapses veces deixa de aparecer.';
  @override
  String get settingsStudyStartOver => 'Comezar de novo';
  @override
  String get settingsResetAllReviews => 'Reiniciar todos os repasos';
  @override
  String get resetAllReviewsTitle => 'Reiniciar todos os repasos?';
  @override
  String get resetAllReviewsBody =>
      'Cada tarxeta de cada mazo volve ser nova. Non se cambia ningunha nota.';
  @override
  String get makeFlashcardsTitle => 'Crear tarxetas';
  @override
  String get makeFlashcardsDeck => 'Mazo';
  @override
  String get makeFlashcardsDeckHint =>
      'Categorías separadas por /. Baleiro: Sen categoría.';
  @override
  String get makeFlashcardsWrites => 'Escríbese no frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Crear 1 tarxeta' : 'Crear $count tarxetas';
  @override
  String get makeFlashcardsNone =>
      'Esta nota non ten ningunha táboa, liña :: nin resaltado co que crear '
      'tarxetas.';
  @override
  String get commandNeedPlainNote => 'Require unha nota aberta sen tipo';
  @override
  String get commandNeedEditorOpen => 'Require unha nota aberta no editor';
  @override
  String get studyNothingToday => 'Hoxe non hai nada que estudar';
  @override
  String get featureNameKanban => 'Taboleiros Kanban';
  @override
  String get newKanbanHere => 'Novo taboleiro Kanban aquí';
  @override
  String get newKanbanTitle => 'Novo taboleiro Kanban';
  @override
  String get newKanbanDefault => 'O meu taboleiro';
  @override
  String get featureNameWhiteboards => 'Encerados';
  @override
  String get featureAboutWhiteboards =>
      'Unha superficie libre de tarxetas e frechas';
  @override
  String get featureNameProjects => 'Proxectos';
  @override
  String get featureAboutProjects =>
      'Novelas e outros traballos, con tipos de nota propios';
  @override
  String get novelType => 'Novela';
  @override
  String get novelManuscript => 'Manuscrito';
  @override
  String get novelScenes => 'Escenas';
  @override
  String get novelCharacters => 'Personaxes';
  @override
  String get novelWorld => 'Mundo';
  @override
  String get novelScene => 'Escena';
  @override
  String get novelCharacter => 'Personaxe';
  @override
  String get novelPlace => 'Lugar';
  @override
  String get novelEvent => 'Evento';
  @override
  String get newProjectTitle => 'Novo proxecto';
  @override
  String get projectMakeFolder => 'Facer deste cartafol un proxecto';
  @override
  String get projectFolderTaken => 'Xa hai algo con ese nome aquí';
  @override
  String get projectTypeEmpty => 'Baleiro';
  @override
  String get projectTypeEmptyAbout => 'Unha nota de proxecto e nada máis';
  @override
  String get projectTypeNovelAbout =>
      'Escenas, personaxes, lugares, eventos e un manuscrito';
  @override
  String get courseType => 'Curso';
  @override
  String get projectTypeCourseAbout => 'Clases, entregas, temas e materiais';
  @override
  String get researchType => 'Investigación';
  @override
  String get projectTypeResearchAbout =>
      'Preguntas, fontes, experimentos e borradores';
  @override
  String get thesisType => 'Tese';
  @override
  String get projectTypeThesisAbout =>
      'Preguntas, fontes, experimentos e un manuscrito';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Decisións, versións, traballos e problemas';
  @override
  String get softwareBody => 'Que fai o programa, e para quen.';
  @override
  String get softwareDecision => 'Decisión';
  @override
  String get softwareDecisions => 'Decisións';
  @override
  String get softwareVersions => 'Versións';
  @override
  String get softwareWork => 'Traballo';
  @override
  String get softwareWorks => 'Traballos';
  @override
  String get softwareProblem => 'Problema';
  @override
  String get softwareProblems => 'Problemas';
  @override
  String get softwareTaken => 'Tomada o';
  @override
  String get softwareWhy => 'Por que';
  @override
  String get softwareProposed => 'Proposta';
  @override
  String get softwareInForce => 'En vigor';
  @override
  String get softwareSuperseded => 'Superada';
  @override
  String get softwareReplaces => 'Substitúe';
  @override
  String get softwareReleaseDay => 'Data de saída';
  @override
  String get softwarePlanned => 'Prevista';
  @override
  String get softwareReleased => 'Publicada';
  @override
  String get softwareSeverity => 'Gravidade';
  @override
  String get softwareSevere => 'Grave';
  @override
  String get softwareMedium => 'Medio';
  @override
  String get softwareMinor => 'Leve';
  @override
  String get softwareOpen => 'Aberto';
  @override
  String get softwareSolved => 'Resolto';
  @override
  String get softwareRejected => 'Alternativas descartadas';
  @override
  String get softwareNews => 'Novidades';
  @override
  String get softwareRepeat => 'Como se repite';
  @override
  String get softwareCause => 'Causa';
  @override
  String get softwareOpenProblems => 'Problemas abertos';
  @override
  String get softwareDecided => 'Decisións en vigor';
  @override
  String get softwareUnexplained => 'Decisións sen un porqué';
  @override
  String get researchBody => 'Que queres descubrir, e por que.';
  @override
  String get researchQuestions => 'Preguntas';
  @override
  String get researchSource => 'Fonte';
  @override
  String get researchSources => 'Fontes';
  @override
  String get researchExperiment => 'Experimento';
  @override
  String get researchExperiments => 'Experimentos';
  @override
  String get researchDraft => 'Borrador';
  @override
  String get researchDrafts => 'Borradores';
  @override
  String get researchOpen => 'Aberta';
  @override
  String get researchPartly => 'En parte';
  @override
  String get researchSettled => 'Resolta';
  @override
  String get researchAnswer => 'Resposta ata agora';
  @override
  String get researchAgainst => 'Contradí';
  @override
  String get researchToRead => 'Por ler';
  @override
  String get researchRead => 'Lida';
  @override
  String get researchStart => 'Inicio';
  @override
  String get researchEnd => 'Fin';
  @override
  String get researchToPrepare => 'Por preparar';
  @override
  String get researchConcluded => 'Concluído';
  @override
  String get researchResult => 'Resultado';
  @override
  String get researchCited => 'Fontes citadas';
  @override
  String get researchToWrite => 'Por escribir';
  @override
  String get researchWriting => 'En redacción';
  @override
  String get researchRevising => 'En revisión';
  @override
  String get researchFinished => 'Rematado';
  @override
  String get researchMethod => 'Método';
  @override
  String get researchObservations => 'Observacións';
  @override
  String get researchUnderWay => 'Experimentos en curso';
  @override
  String get researchOpposing => 'Fontes contrarias';
  @override
  String get researchUnasked => 'Experimentos sen pregunta';
  @override
  String get courseBody => 'De que trata o curso.';
  @override
  String get courseProgress => 'Progreso';
  @override
  String get courseNext => 'Próximas entregas';
  @override
  String get courseReview => 'Para repasar';
  @override
  String get courseLesson => 'Clase';
  @override
  String get courseLessons => 'Clases';
  @override
  String get courseAssignment => 'Entrega';
  @override
  String get courseAssignments => 'Entregas';
  @override
  String get courseTopic => 'Tema';
  @override
  String get courseTopics => 'Temas';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Materiais';
  @override
  String get courseDue => 'Vence';
  @override
  String get courseToAttend => 'Por seguir';
  @override
  String get courseAttended => 'Seguida';
  @override
  String get courseReviewed => 'Repasada';
  @override
  String get courseDoing => 'En curso';
  @override
  String get courseHandedIn => 'Entregada';
  @override
  String get courseGrade => 'Nota';
  @override
  String get courseUnderstood => 'Entendido';
  @override
  String get courseNo => 'Non';
  @override
  String get coursePartly => 'A medias';
  @override
  String get courseYes => 'Si';
  @override
  String get courseNeeds => 'Require antes';
  @override
  String get projectTypeOwnAbout => 'A partir dos teus modelos';
  @override
  String get projectWillCreate => 'Crearase';
  @override
  String projectWordsOf(int words, int goal) => '$words de $goal palabras';
  @override
  String get projectsEmpty => 'Aínda non hai proxectos';
  @override
  String get projectsEmptyHint =>
      'Un proxecto reúne as notas dun traballo: unha novela coas súas '
      'escenas, personaxes e lugares';
  @override
  String get projectsFolderTitle => 'Cartafol de proxectos';
  @override
  String get projectsFolderSubtitle => 'Os proxectos novos';
  @override
  String sheetNoTemplate(String kind) =>
      'O tipo do proxecto non ten modelo para “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Os campos deste tipo de nota non se poden ler do seu modelo';
  @override
  String get sheetOpenTemplate => 'Abrir o modelo';
  @override
  String get manuscriptColumns => 'Columnas';
  @override
  String get manuscriptList => 'Lista';
  @override
  String get manuscriptOrder => 'Ordenar por';
  @override
  String get manuscriptGroup => 'Agrupar por';
  @override
  String get manuscriptNoGroup => 'Sen grupos';
  @override
  String get manuscriptChapter => 'Capítulo';
  @override
  String get manuscriptWords => 'Palabras';
  @override
  String get manuscriptAddChapter => 'Engadir un capítulo';
  @override
  String get manuscriptChapterHint => 'Título do capítulo';
  @override
  String get manuscriptDeleteChapter => 'Eliminar capítulo';
  @override
  String get manuscriptTakeOut => 'Quitar do libro';
  @override
  String get manuscriptNotPlaced => 'Sen colocar';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notas do proxecto que ningún capítulo nomea';
  @override
  String get showManuscriptTooltip => 'Amosar o manuscrito';
  @override
  String get whiteboardFromProject => 'Do proxecto';
  @override
  String get whiteboardOnlyAbsent => 'Só o que non está aquí';
  @override
  String get whiteboardTurnInto => 'Converter en';
  @override
  String get whiteboardPlainNote => 'Nota simple';
  @override
  String get whiteboardLayOutScenes => 'Dispoñer por capítulo';
  @override
  String get overviewLast => 'Seguir desde aquí';
  @override
  String get overviewChecks => 'Por resolver';
  @override
  String get overviewCustomise => 'Personalizar';
  @override
  String get overviewAddPanel => 'Engadir un panel';
  @override
  String get overviewFromNotes => 'Das notas do proxecto';
  @override
  String get overviewFromScratch => 'Desde cero';
  @override
  String get overviewOwnView => 'Unha vista túa';
  @override
  String get overviewOwnText => 'Un texto';
  @override
  String get overviewPresent => 'Xa está';
  @override
  String get overviewStandard => 'Volver ao estándar';
  @override
  String get overviewHalf => 'Media anchura';
  @override
  String get overviewFull => 'Toda a anchura';
  @override
  String get viewEdit => 'Editar vista';
  @override
  String get viewInsert => 'Vista das notas';
  @override
  String get viewHow => 'Como mostralas';
  @override
  String get viewParts => 'Partes listas';
  @override
  String get viewCounts => 'Recontos';
  @override
  String get viewHintTable =>
      'Unha fila para cada nota, unha columna para cada propiedade';
  @override
  String get viewHintCards =>
      'Unha ficha para cada nota, coa súa imaxe se a ten';
  @override
  String get viewHintColumns =>
      'Un taboleiro: mover unha ficha a outra columna cambia a súa nota';
  @override
  String get viewHintCounts => 'Cantas notas teñen cada valor';
  @override
  String get viewHintProgress => 'As palabras escritas, fronte ao obxectivo';
  @override
  String get viewHintProjects => 'Os proxectos que forman parte del';
  @override
  String get viewHintChapters => 'Os capítulos, coas súas palabras';
  @override
  String get viewHintTimeline => 'O que ocorre, na orde en que ocorre';
  @override
  String get viewHintChecks => 'O que queda por arranxar';
  @override
  String get viewWhich => 'Que notas';
  @override
  String get viewWhichHint =>
      'Un tipo ou máis; con ningún, notas de todos os tipos';
  @override
  String get viewAddCondition => 'Engadir unha condición';
  @override
  String get viewIs => 'é';
  @override
  String get viewIsNot => 'non é';
  @override
  String get viewHas => 'está';
  @override
  String get viewLacks => 'falta';
  @override
  String get viewRest => 'Outras palabras que buscar';
  @override
  String get viewRestHint =>
      'Como na caixa de busca: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Onde buscar';
  @override
  String get viewHere => 'Este proxecto';
  @override
  String get viewEverywhere => 'Toda a biblioteca';
  @override
  String get viewSees => 'Que mostrar de cada nota';
  @override
  String get viewSeesHint => 'Nesta orde; arrastra unha para movela';
  @override
  String get viewOrder => 'Agrupar e ordenar';
  @override
  String get viewNoGroup => 'Sen grupos';
  @override
  String get viewNoSort => 'Como as atopa a busca';
  @override
  String get viewMost => 'Como máximo';
  @override
  String get viewGroupHint =>
      'Un título, unha columna ou un reconto para cada valor';
  @override
  String get viewShowText => 'Mostrar o texto na nota';
  @override
  String get viewFix => 'Corrixir co editor';
  @override
  String get formatPanelNoView =>
      'Fóra dunha biblioteca non hai notas que mostrar';
  @override
  String get viewNoProject => 'Esta nota non está en ningún proxecto.';
  @override
  String get projectTypesTitle => 'Tipos de proxecto';
  @override
  String get projectTypesAbout =>
      'As notas xa escritas non se reescriben: unha propiedade quitada aquí '
      'queda nelas.';
  @override
  String get projectOverview => 'Resumo';
  @override
  String get typeOverviewAbout =>
      'Cada proxecto novo deste tipo comeza con estes paneis. Os que xa '
      'existen quedan como están.';
  @override
  String get typeOverviewNotesOf => 'Coas notas de';
  @override
  String get kindNewAbout =>
      'Un tipo de nota ten as súas propiedades, como unha escena ten o seu '
      'estado. Engádelas despois.';
  @override
  String get kindOne => 'Unha chámase';
  @override
  String get kindOneHint => 'O nome do botón que crea unha.';
  @override
  String get kindMany => 'Moitas chámanse';
  @override
  String get kindManyHint => 'O nome do seu cartafol e do seu panel.';
  @override
  String get kindInOverview => 'Mostralas no resumo';
  @override
  String get kindInOverviewHint => 'Un panel nos proxectos novos deste tipo.';
  @override
  String get kindInProjects => 'Tamén nos proxectos que xa tes';
  @override
  String get kindInProjectsHint => 'O panel vai ao final do seu resumo.';
  @override
  String get fieldNameHint => 'O que les na ficha da nota.';
  @override
  String get fieldTextHint => 'Unhas palabras, tal como as escribes.';
  @override
  String get fieldNumberHint => 'Un número, para comparar e ordenar.';
  @override
  String get fieldDateHint => 'Un día do calendario.';
  @override
  String get fieldStoryDateHint =>
      'Un día da historia, no seu propio calendario.';
  @override
  String get fieldBooleanHint => 'Si ou non, cunha caixa para marcar.';
  @override
  String get fieldPictureHint => 'Unha imaxe da biblioteca, mostrada na ficha.';
  @override
  String get fieldFileHint =>
      'Un ficheiro da biblioteca, que se abre desde a ficha.';
  @override
  String get fieldChoiceHint =>
      'Para un estado, un papel, unha prioridade: valores sempre iguais, para '
      'contar e poñer en columnas.';
  @override
  String get fieldLinkHint => 'Outra nota, a un toque.';
  @override
  String get fieldLinksHint => 'Varias notas, cada unha a un toque.';
  @override
  String get fieldChoicesHint => 'As columnas e as contas seguen esta orde.';
  @override
  String get fieldChoiceAdd => 'Engadir un valor';
  @override
  String get fieldListHint => 'A carón do título, na lista de notas.';
  @override
  String get fieldTimelineHint => 'Na tarxeta do seu día: precisa unha data.';
  @override
  String get fieldWhiteboardHint =>
      'Baixo o título, cando a nota está nun encerado.';
  @override
  String get fieldSheetHint => 'Na ficha da nota vese sempre.';
  @override
  String get fieldExample => 'Como se ve na nota';
  @override
  String get fieldWritten => 'Como se escribe na nota';
  @override
  String get typeIntro => 'Que é un tipo de proxecto?';
  @override
  String get typeIntroOverview => 'Os paneis cos que se abre un proxecto novo.';
  @override
  String get typeIntroKinds => 'Tipos de nota';
  @override
  String get typeIntroKindsHint =>
      'Escenas, personaxes, lugares: os que precisas.';
  @override
  String get typeIntroFieldsHint => 'Que se anota de cada unha e onde se ve.';
  @override
  String get guideOpen => 'Abrir a guía';
  @override
  String get projectKindAdd => 'Engadir un tipo de nota';
  @override
  String get projectTypeNews => 'Novidades no tipo da aplicación';
  @override
  String get projectTypeNewsAbout =>
      'Este tipo é unha copia. Engádeselle o marcado e non cambia nada máis.';
  @override
  String get fieldStoryDate => 'data da historia';
  @override
  String get fieldPicture => 'imaxe';
  @override
  String get fieldFile => 'ficheiro';
  @override
  String get fileFromDevice => 'Deste dispositivo…';
  @override
  String get fieldChoice => 'opción';
  @override
  String get fieldLink => 'ligazón a unha nota';
  @override
  String get fieldLinks => 'ligazóns a notas';
  @override
  String get fieldChoices => 'Valores, un por liña';
  @override
  String get fieldLinkAny => 'Calquera nota';
  @override
  String get fieldShownIn => 'Tamén se mostra en';
  @override
  String get fieldRenameNotes => 'Cambiarlle o nome tamén nas notas?';
  @override
  String get projectPartOf => 'Parte de';
  @override
  String get overviewMisplaced =>
      'Parte de si mesmo, ou dun proxecto que non existe';
  @override
  String get overviewLoose => 'Notas sen capítulo';
  @override
  String get overviewAlone => 'Personaxes sen escena';
  @override
  String get manuscriptSceneTitles => 'Títulos das notas';
  @override
  String get manuscriptGone => 'Notas que xa non están';
  @override
  String get storyRealCalendar => 'Calendario real';
  @override
  String get storyNewCalendar => 'Novo calendario';
  @override
  String get storyMainCalendar => 'Calendario principal';
  @override
  String get storyMakeMain => 'Facelo o calendario principal';
  @override
  String get storyOtherCalendar =>
      'Un xeito de ler unha data e de escribila: as notas conservan a do '
      'calendario principal.';
  @override
  String get storyMonths => 'Meses';
  @override
  String get storyAddMonth => 'Engadir un mes';
  @override
  String get storyMonthBroken => 'Falta o número de días';
  @override
  String get storyDays => 'Días';
  @override
  String get storyLeapDays => 'Días bisestos';
  @override
  String get storyLeapEvery => 'Cada cantos anos';
  @override
  String get storyWeek => 'Días da semana';
  @override
  String get storyEra => 'Despois do ano';
  @override
  String get storyEraBefore => 'Antes do primeiro ano';
  @override
  String get storyFirstDay => 'O seu primeiro día cae o';
  @override
  String get storySharedDay => 'Indicar un día en común';
  @override
  String get storySameDays => 'Os mesmos días, nos dous';
  @override
  String get storyTime => 'Hora';
  @override
  String get storyOutside => 'Datas que o calendario non ten';
  @override
  String get storyDatesMoved => 'Estas datas indicarían outro día';
  @override
  String get storyDatesLeave => 'Deixar as datas';
  @override
  String get storyDatesMove => 'Mover as datas';
  @override
  String get timelineTitle => 'Liña do tempo';
  @override
  String get timelineChronology => 'Cronoloxía';
  @override
  String get timelinePlot => 'Trama';
  @override
  String get timelineCompact => 'Compacta';
  @override
  String get timelineToScale => 'A escala';
  @override
  String get timelineOutOfOrder => 'Contada fóra de orde';
  @override
  String get timelineNoDate => 'Sen data';
  @override
  String get timelineAbout =>
      'Ponlle data a unha nota e estará aquí, na orde en que pasan as cousas.';
  @override
  String get timelineChanged => 'Non se fixo: a nota cambiou. Téntao de novo.';
  @override
  String get timelineBoth => 'Cronoloxía e trama';
  @override
  String get timelinePresent => 'Presente';
  @override
  String get timelineTwice => 'En dúas escenas á vez';
  @override
  String get timelineSetTime => 'Pór unha hora';
  @override
  String get timelineRows => 'Filas…';
  @override
  String get timelineAllRows => 'Todas';
  @override
  String get novelUntil => 'Ata';
  @override
  String get novelWhen => 'Cando';
  @override
  String get novelPov => 'Punto de vista';
  @override
  String get novelStatus => 'Estado';
  @override
  String get novelPortrait => 'Retrato';
  @override
  String get novelRole => 'Papel';
  @override
  String get novelAge => 'Idade';
  @override
  String get novelBorn => 'Nacemento';
  @override
  String get novelHome => 'Vive en';
  @override
  String get novelWants => 'Quere';
  @override
  String get novelFears => 'Teme';
  @override
  String get novelTies => 'Vínculos';
  @override
  String get novelPicture => 'Imaxe';
  @override
  String get novelIdea => 'Idea';
  @override
  String get novelDraft => 'Borrador';
  @override
  String get novelRevision => 'Revisión';
  @override
  String get novelDone => 'Rematada';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Aliado';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Como fala';
  @override
  String get novelChanges => 'Que cambia';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” precisa debaixo os seus axustes, por exemplo label: Nome';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tipo de campo descoñecido “$name”; os tipos son: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'axuste descoñecido “$name”; un campo ten: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: precisa unha lista, por exemplo [a, b]';
  @override
  String get newWhiteboardHere => 'Novo encerado aquí';
  @override
  String get newWhiteboardTitle => 'Novo encerado';
  @override
  String get newWhiteboardDefault => 'O meu encerado';
  @override
  String get whiteboardChangedSize => 'Tamaño cambiado';
  @override
  String get whiteboardChangedText => 'Texto cambiado';
  @override
  String get whiteboardChangedColor => 'Cor cambiada';
  @override
  String get whiteboardChangedName => 'Nome cambiado';
  @override
  String get whiteboardChangedFile => 'Outro ficheiro';
  @override
  String get whiteboardChangedPart => 'Outra parte do ficheiro';
  @override
  String get whiteboardChangedAddress => 'Outro enderezo';
  @override
  String get whiteboardChangedBackground => 'Fondo cambiado';
  @override
  String get whiteboardChangedKind => 'Outro tipo de tarxeta';
  @override
  String get whiteboardChangedOther => 'Outros detalles cambiados';
  @override
  String get whiteboardChangedLabel => 'Etiqueta cambiada';
  @override
  String get whiteboardChangedCards => 'Entre outras tarxetas';
  @override
  String get whiteboardChangedEnds => 'Lados ou extremos cambiados';
  @override
  String get whiteboardEmpty => 'Este encerado está baleiro.';
  @override
  String get whiteboardUnreadable => 'Non foi posible ler este encerado.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: un texto cambiouse en dous sitios. Consérvanse os dous, un a '
      'carón do outro.';
  @override
  String get whiteboardChangedOnDisk =>
      'Outro programa cambiou este encerado. Esa versión consérvase no '
      'historial.';
  @override
  String get whiteboardSaveFailed =>
      'Non foi posible gardar o encerado. Niman tentarao de novo.';
  @override
  String get whiteboardGone =>
      'Este encerado xa non está no disco. O seu contido consérvase aquí.';
  @override
  String get whiteboardSaveAgain => 'Gardar de novo';
  @override
  String get whiteboardAddText => 'Engadir tarxeta de texto';
  @override
  String get whiteboardFit => 'Axustar á pantalla';
  @override
  String get whiteboardCards => 'Tarxetas';
  @override
  String get whiteboardArrows => 'Frechas';
  @override
  String get whiteboardTurnUndoNotice =>
      'A tarxeta volve ser texto; a nota queda na biblioteca.';
  @override
  String get whiteboardIdTwice =>
      'Non se cambiou: outra tarxeta ou frecha do ficheiro ten o mesmo id.';
  @override
  String get whiteboardOutsideGroups => 'Fóra dos grupos';
  @override
  String get whiteboardNoteMissing => 'Nota non atopada';
  @override
  String get whiteboardLookFor => 'Buscala';
  @override
  String whiteboardInGroup(String group) => 'En $group';
  @override
  String whiteboardArrowTo(String names) => 'Frecha cara a $names';
  @override
  String whiteboardArrowFrom(String names) => 'Frecha desde $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Frecha nos dous sentidos con $names';
  @override
  String whiteboardArrowLine(String names) => 'Liña ata $names';
  @override
  String get whiteboardConnectCard => 'Conectar con outra tarxeta';
  @override
  String get whiteboardMoveToGroup => 'Mover a outro grupo';
  @override
  String get whiteboardAddToGroup => 'Engadir unha tarxeta aquí';
  @override
  String get whiteboardAddHere => 'Engadir no centro da pantalla';
  @override
  String get whiteboardAddLibraryNote => 'Nota ou ficheiro da biblioteca';
  @override
  String get whiteboardAddSystemFile => 'Imaxe ou ficheiro';
  @override
  String get whiteboardAddFromLibrary => 'Engadir unha nota ou un ficheiro';
  @override
  String get whiteboardFindFile => 'Buscar notas e ficheiros';
  @override
  String get whiteboardAlreadyHere => 'Xa está neste encerado';
  @override
  String get whiteboardEditText => 'Editar o texto';
  @override
  String get whiteboardFileMissing => 'Ficheiro non atopado';
  @override
  String get whiteboardKindText => 'Texto';
  @override
  String get whiteboardKindNote => 'Nota';
  @override
  String get whiteboardKindPicture => 'Imaxe';
  @override
  String get whiteboardKindBook => 'Libro';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Cómic';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Vídeo';
  @override
  String get whiteboardKindWhiteboard => 'Encerado';
  @override
  String get whiteboardKindFile => 'Ficheiro';
  @override
  String get whiteboardKindPage => 'Páxina web';
  @override
  String get whiteboardKindGroup => 'Grupo';
  @override
  String get whiteboardKindOther => 'Tarxeta';
  @override
  String get whiteboardEmptyText => 'Texto baleiro';
  @override
  String get whiteboardUnnamedGroup => 'Grupo sen nome';
  @override
  String get whiteboardOpenAddressTitle => 'Abrir con outra aplicación?';
  @override
  String get whiteboardOpenAddressBody =>
      'Este enderezo non é unha páxina web. Abrirao outra aplicación:';
  @override
  String get whiteboardConnectPrompt => 'Toca a tarxeta á que leva';
  @override
  String get whiteboardAddCard => 'Engadir';
  @override
  String get whiteboardGroupName => 'Nome do grupo';
  @override
  String get whiteboardArrowLabel => 'Etiqueta da frecha';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Frecha de «$from» a «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Punta ao principio';
  @override
  String get whiteboardArrowHeadEnd => 'Punta ao final';
  @override
  String get whiteboardConnect => 'Conectar';
  @override
  String whiteboardConnectFrom(String name) => 'Desde «$name»';
  @override
  String get whiteboardBringToFront => 'Traer á fronte';
  @override
  String get whiteboardSendToBack => 'Enviar ao fondo';
  @override
  String get whiteboardTurnIntoNote => 'Converter en nota';
  @override
  String get whiteboardCopyCards => 'Copiar as tarxetas';
  @override
  String get whiteboardPaste => 'Pegar';
  @override
  String get whiteboardColorCyan => 'Cian';
  @override
  String get whiteboardChooseText => 'Escoller o texto';
  @override
  String whiteboardTextsTwice(int count) =>
      'Textos conservados dúas veces: $count';
  @override
  String whiteboardChosen(int count) => 'Seleccionadas: $count';
  @override
  String get whiteboardFirstText => 'Primeiro texto';
  @override
  String get whiteboardSecondText => 'Segundo texto';
  @override
  String get whiteboardMergedAlready => 'Xa combinado';
  @override
  String get whiteboardFromElsewhere => 'Doutro lugar';
  @override
  String get whiteboardExportPdf => 'Exportar como PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom ao 100 %';
  @override
  String get whiteboardNameNewNote => 'Nome da nota';
  @override
  String get whiteboardWebAddress => 'Enderezo da páxina';
  @override
  String get whiteboardSelectionLabel => 'Elementos seleccionados';
  @override
  String get kanbanColumnTodo => 'Por facer';
  @override
  String get kanbanColumnDoing => 'En curso';
  @override
  String get kanbanColumnDone => 'Feito';
  @override
  String get showKanbanTooltip => 'Amosar o taboleiro';
  @override
  String get kanbanAddCard => 'Engadir unha tarxeta';
  @override
  String get kanbanAddColumn => 'Engadir unha columna';
  @override
  String get kanbanCardHint => 'Título da tarxeta';
  @override
  String get kanbanColumnHint => 'Nome da columna';
  @override
  String get kanbanCardActions => 'Accións da tarxeta';
  @override
  String get kanbanColumnActions => 'Accións da columna';
  @override
  String get kanbanDeleteColumn => 'Eliminar a columna';
  @override
  String get kanbanMoveLeft => 'Mover á esquerda';
  @override
  String get kanbanMoveRight => 'Mover á dereita';
  @override
  String get kanbanMoveUp => 'Mover cara arriba';
  @override
  String get kanbanMoveDown => 'Mover cara abaixo';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Tarxeta $position de $total, columna $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Movida a $column, posición $position de $total';
  @override
  String get kanbanMoveTo => 'Mover a…';
  @override
  String get kanbanLongPressHint => 'Mantén premida unha tarxeta para movela';
  @override
  String get kanbanEmptyColumn => 'Non hai tarxetas nesta columna';
  @override
  String get kanbanEditCard => 'Editar a tarxeta';
  @override
  String get kanbanSetLimit => 'Definir límite de tarxetas…';
  @override
  String get kanbanClearLimit => 'Quitar o límite';
  @override
  String get kanbanLimitHint => 'Máximo de tarxetas na columna';
  @override
  String get kanbanCollapseColumn => 'Contraer a columna';
  @override
  String get kanbanExpandColumn => 'Expandir a columna';
  @override
  String get kanbanUnsorted => 'Sen columna';
  @override
  String get kanbanQueryNoColumns =>
      'Engade unha lista columns: ao frontmatter para definir as columnas do '
      'taboleiro.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Ningunha nota ten aínda a etiqueta #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Abrir $path';
  @override
  String get tasksForNoteTitle => 'Tarefas desta nota';
  @override
  String get tasksForNoteEmpty => 'Ningunha tarefa liga con esta nota';
  @override
  String get tasksForNoteNew => 'Tarefa nova';
  @override
  String get tasksForNoteNewHere => 'Tarefa nova para esta nota';
  @override
  String get moveToTasks => 'Mover a tarefas';
  @override
  String get moveToTasksConfirm => 'Mover';
  @override
  String get movedToTasksOne => 'Movido a tarefas';
  @override
  String movedToTasks(int n) => 'Movidas $n a tarefas';
  @override
  String get moveToTasksHasSubItems => 'Ten subelementos — móveos primeiro';
  @override
  String get moveToTasksNeedsItem => 'Pon o cursor nun elemento con caixa';
  @override
  String get moveToTasksSubtitle =>
      'Converte os elementos con caixa en tarefas e sácaos da nota';
  @override
  String get todoBlockTitle => 'Tarefas';
  @override
  String get todoBlockLinkedHere => 'ligadas aquí';
  @override
  String todoBlockLinkedTo(String note) => 'ligadas a $note';
  @override
  String todoBlockProject(String name) => 'proxecto $name';
  @override
  String todoBlockContext(String name) => 'contexto $name';
  @override
  String todoBlockTag(String name) => 'etiqueta $name';
  @override
  String viewNot(String what) => 'non $what';
  @override
  String viewWith(String what) => 'con $what';
  @override
  String viewWithout(String what) => 'sen $what';
  @override
  String get todoBlockDueOverdue => 'atrasadas';
  @override
  String get todoBlockDueToday => 'vence hoxe';
  @override
  String todoBlockDueWithin(int days) => 'vence nos próximos $days días';
  @override
  String todoBlockDueOn(String date) => 'vence $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'vence de $from a $to';
  @override
  String todoBlockPriority(String range) => 'prioridade $range';
  @override
  String get todoBlockDoneOnly => 'feitas';
  @override
  String get todoBlockOpenAndDone => 'abertas e feitas';
  @override
  String get todoBlockSortPriority => 'por prioridade';
  @override
  String get todoBlockSortFile => 'na orde do ficheiro';
  @override
  String todoBlockUnknownKey(String key) => 'Chave descoñecida $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Chave descoñecida $key — quixo dicir $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Non se pode ler “$value” para $key. Espérase: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key precisa un valor';
  @override
  String get todoBlockNoColon => 'Espérase “chave: valor”';
  @override
  String todoBlockRepeatedKey(String key) => '$key está indicada dúas veces';
  @override
  String todoBlockLine(int n) => 'Liña $n do bloque';
  @override
  String todoBlockNoNote(String name) => 'Ningunha nota coincide con $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Varias notas coinciden con $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'cada día' : 'cada $n días';
  @override
  String recurWeeks(int n) => n == 1 ? 'cada semana' : 'cada $n semanas';
  @override
  String recurMonths(int n) => n == 1 ? 'cada mes' : 'cada $n meses';
  @override
  String recurYears(int n) => n == 1 ? 'cada ano' : 'cada $n anos';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'cada día laborable' : 'cada $n días laborables';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1º', '2º', '3º', '4º', 'último'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, desde o vencemento';
  @override
  String get todoRepeat => 'Repetir';
  @override
  String get todoRepeatNever => 'Nunca';
  @override
  String get todoRepeatCustom => 'Personalizado…';
  @override
  String get recurEvery => 'Cada';
  @override
  String get recurUnitDays => 'Días';
  @override
  String get recurUnitWeeks => 'Semanas';
  @override
  String get recurUnitMonths => 'Meses';
  @override
  String get recurUnitYears => 'Anos';
  @override
  String get recurFromDueDate => 'Desde o vencemento';
  @override
  String get recurFromCompletion => 'Desde a finalización';

  @override
  String get settingsSectionDictionaries => 'Dicionarios';

  @override
  String get dictionariesIntro =>
      'Os significados búscanse en dicionarios gardados neste dispositivo, '
      'un por lingua. Unha busca nunca vai á rede.';

  @override
  String get dictionariesInstalled => 'Instalados';

  @override
  String get dictionariesDownload => 'Descargar un dicionario';

  @override
  String get dictionariesSearchHint => 'Buscar unha lingua';

  @override
  String get dictionariesNoneInstalled =>
      'Aínda non hai ningún dicionario instalado.';

  @override
  String get dictionariesUnavailable =>
      'Aínda non hai dicionarios para descargar.';

  @override
  String get dictionariesNoMatch => 'Ningunha lingua coincide coa busca.';

  @override
  String get dictionariesAllInstalled =>
      'Todos os dicionarios dispoñibles están instalados.';

  @override
  String dictionaryDefinitions(String language) => 'Definicións: $language';

  @override
  String dictionaryServes(String languages) => 'Para $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Eliminar o dicionario de $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Libera $size. Poderás descargalo de novo.';

  @override
  String get dictionaryUnpacking => 'Descomprimindo…';

  @override
  String dictionaryIndexing(int percent) => 'Creando o índice… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Non se pode usar: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Non se puido eliminar o dicionario de $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Lingua dun PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'Un PDF non di en que lingua está: úsase a primeira lingua de '
      'ortografía da biblioteca ata que a cambies no panel de significados. '
      'A escolla gárdase para ese ficheiro.';

  @override
  String get dictionaryNotice =>
      'Os dicionarios están no cartafol de datos da app, non na biblioteca: '
      'non se sincronizan e non son notas. O índice dun dicionario '
      'reconstrúese só se se elimina.';

  @override
  String get dictionaryLicense =>
      'Textos do Wiktionary, CC BY-SA 4.0 e GFDL, extraídos con wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Non se puido crear o índice: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Significado';

  @override
  String get lookUpSelectWord =>
      'Selecciona unha palabra para ver o seu significado';

  @override
  String get lookUpCopy => 'Copiar a definición';

  @override
  String get lookUpAnnotate => 'Anotar coa definición';

  @override
  String get lookUpLanguageTitle => 'Buscar en';

  @override
  String get lookUpBack => 'Volver á busca anterior';

  @override
  String lookUpFromForm(String form) => 'De «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) => 'De «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags de «$lemma»';

  @override
  String lookUpFormOfPlain(String lemma) => 'Forma de «$lemma»';

  @override
  String get lookUpForms => 'Formas';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Tamén se escribe «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Definición en inglés';

  @override
  String get lookUpDidYouMean => 'Querías dicir';

  @override
  String get lookUpNearby => 'Entradas próximas';

  @override
  String lookUpNoDefinition(String language) => '$language · sen definición';

  @override
  String lookUpNotFound(String language) =>
      'O dicionario de $language non ten entrada para isto, nin unha forma da '
      'que derivalo.';

  @override
  String lookUpNoPack(String language) =>
      'Non hai ningún dicionario de $language neste dispositivo.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Descargar $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'ou cambiar de idioma';

  @override
  String lookUpNoPackOffered(String language) =>
      'Aínda non hai ningún dicionario de $language dispoñible para descargar.';

  @override
  String lookUpUnavailable(String language) =>
      'O dicionario de $language non se pode usar.';

  @override
  String get lookUpOpenSettings => 'Abrir os dicionarios en Configuración';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'substantivo',
    'name': 'nome propio',
    'verb': 'verbo',
    'adj': 'adxectivo',
    'adv': 'adverbio',
    'pron': 'pronome',
    'det': 'determinante',
    'prep': 'preposición',
    'postp': 'posposición',
    'conj': 'conxunción',
    'intj': 'interxección',
    'num': 'numeral',
    'article': 'artigo',
    'particle': 'partícula',
    'prefix': 'prefixo',
    'suffix': 'sufixo',
    'phrase': 'locución',
    'proverb': 'refrán',
    'abbrev': 'abreviatura',
    'contraction': 'contracción',
    'masculine': 'masculino',
    'feminine': 'feminino',
    'neuter': 'neutro',
    'common': 'xénero común',
    'singular': 'singular',
    'plural': 'plural',
    'dual': 'dual',
    'first-person': 'primeira persoa',
    'second-person': 'segunda persoa',
    'third-person': 'terceira persoa',
    'present': 'presente',
    'past': 'pasado',
    'future': 'futuro',
    'imperfect': 'pretérito imperfecto',
    'preterite': 'pretérito',
    'participle': 'participio',
    'infinitive': 'infinitivo',
    'gerund': 'xerundio',
    'indicative': 'indicativo',
    'subjunctive': 'subxuntivo',
    'conditional': 'condicional',
    'imperative': 'imperativo',
    'comparative': 'comparativo',
    'superlative': 'superlativo',
    'diminutive': 'diminutivo',
    'nominative': 'nominativo',
    'accusative': 'acusativo',
    'genitive': 'xenitivo',
    'dative': 'dativo',
    'definite': 'definido',
    'indefinite': 'indefinido',
    'active': 'activo',
    'passive': 'pasivo',
    'alternative': 'forma alternativa',
  };

  @override
  String get shortcutReaderSection => 'Lectura de libros e PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Novo fluxograma';
  @override
  String get diagramBuilderTitleSequence => 'Novo diagrama de secuencia';
  @override
  String get diagramBuilderTitlePie => 'Novo gráfico circular';
  @override
  String get diagramBuilderTitleMindMap => 'Novo mapa mental';
  @override
  String get diagramBuilderEditTitleMindMap => 'Editar mapa mental';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mapa mental. Temas: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Engadir un tema debaixo deste';
  @override
  String get diagramBuilderAddTopicBeside => 'Engadir un tema a carón deste';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Borrar este tema?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Ao borralo tamén se borran os temas que ten debaixo: $count.';
  @override
  String get diagramBuilderShapePlain => 'Sen contorno';
  @override
  String get diagramBuilderShapeCloud => 'Nube';
  @override
  String get diagramBuilderShapeBang => 'Explosión';
  @override
  String get diagramBuilderTitleGantt => 'Novo diagrama de Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Editar diagrama de Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Diagrama de Gantt. Tarefas: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Engade unha tarefa para ver o diagrama.';
  @override
  String get diagramBuilderAddTask => 'Tarefa';
  @override
  String get diagramBuilderAddTaskAfter => 'Engadir unha tarefa despois desta';
  @override
  String get diagramBuilderTaskStarts => 'Comeza';
  @override
  String get diagramBuilderTaskEnds => 'Remata';
  @override
  String get diagramBuilderTaskPrevious => 'Cando remata a anterior';
  @override
  String get diagramBuilderTaskOnDate => 'Nunha data';
  @override
  String diagramBuilderTaskUntil(String name) => 'Ata que comece: $name';
  @override
  String get diagramBuilderTaskLasts => 'Dura';
  @override
  String get diagramBuilderTaskHours => 'Horas';
  @override
  String get diagramBuilderTaskMinutes => 'Minutos';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Escríbea como $format';
  @override
  String get diagramBuilderTaskProgress => 'Progreso';
  @override
  String get diagramBuilderTaskPlanned => 'Planificada';
  @override
  String get diagramBuilderTaskActive => 'En curso';
  @override
  String get diagramBuilderTaskDone => 'Feita';
  @override
  String get diagramBuilderTaskCritical => 'Crítica';
  @override
  String get diagramBuilderTaskMilestone => 'Fito';
  @override
  String get diagramBuilderDaysOff => 'Días libres';
  @override
  String get diagramBuilderDayOff => 'Data';
  @override
  String get diagramBuilderAxisFormat => 'Datas do eixe';
  @override
  String get diagramBuilderTitleTimeline => 'Nova cronoloxía';
  @override
  String get diagramBuilderEditTitleTimeline => 'Editar cronoloxía';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Cronoloxía. Períodos: $periods. Eventos: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Engade un período para ver a cronoloxía.';
  @override
  String get diagramBuilderAddPeriod => 'Período';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Borrar este período?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Ao borralo tamén se borran os seus eventos: $count.';
  @override
  String get diagramBuilderTitleState => 'Novo diagrama de estados';
  @override
  String get diagramBuilderEditTitleState => 'Editar diagrama de estados';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagrama de estados. Estados: $states. Frechas: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Engade un estado para ver o diagrama.';
  @override
  String diagramBuilderStatesTab(int count) => 'Estados $count';
  @override
  String get diagramBuilderAddState => 'Estado';
  @override
  String get diagramBuilderAddStateAfter => 'Engadir un estado despois deste';
  @override
  String get diagramBuilderAddStateBeside => 'Engadir un estado a carón deste';
  @override
  String get diagramBuilderShapeStart => 'Inicio';
  @override
  String get diagramBuilderShapeEnd => 'Fin';
  @override
  String get diagramBuilderShapeFork => 'Bifurcación ou unión';
  @override
  String get diagramBuilderNoStates =>
      'Aínda non hai estados. Engade un abaixo.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Aínda non hai frechas. Une dous estados con Frecha.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Borrar este estado?';
  @override
  String diagramBuilderGroupStates(int count) => 'Estados que contén: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Aínda non hai grupos. Un grupo é un estado que contén outros.';
  @override
  String diagramBuilderNoteOn(String name) => 'Nota sobre: $name';
  @override
  String get diagramBuilderClose => 'Pechar';
  @override
  String get diagramBuilderInsert => 'Inserir';
  @override
  String get diagramBuilderDiscardTitle => 'Descartar este diagrama?';
  @override
  String get diagramBuilderDiscardBody =>
      'O que fixeches aquí aínda non está na nota.';
  @override
  String get diagramBuilderDiscard => 'Descartar';
  @override
  String get diagramBuilderKeepEditing => 'Seguir editando';
  @override
  String get diagramBuilderPreviewCaption =>
      'Debuxado por Niman, tal e como se verá na nota';
  @override
  String get diagramBuilderMermaidText => 'Texto Mermaid';
  @override
  String get diagramBuilderFit => 'Axustar á vista';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Fluxograma. Pasos: $steps. Frechas: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagrama de secuencia. Participantes: $participants. Mensaxes e notas: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Gráfico circular. Sectores: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Engade un paso para ver o fluxograma.';
  @override
  String get diagramBuilderEmptySequence =>
      'Engade un participante para ver o diagrama.';
  @override
  String get diagramBuilderEmptyPie =>
      'Engade un sector cun valor superior a cero para ver o gráfico.';
  @override
  String get diagramBuilderCannotDraw => 'Isto aínda non se pode debuxar.';
  @override
  String get diagramBuilderMore => 'Máis accións';
  @override
  String get diagramBuilderDragHandle => 'Arrastra para reordenar';
  @override
  String get diagramBuilderLabel => 'Etiqueta';
  @override
  String get diagramBuilderText => 'Texto';
  @override
  String get diagramBuilderFrom => 'De';
  @override
  String get diagramBuilderTo => 'A';
  @override
  String get diagramBuilderTitle => 'Título';
  @override
  String get diagramBuilderShowValues => 'Amosar os valores';
  @override
  String get diagramBuilderSlices => 'Sectores';
  @override
  String diagramBuilderTotal(String total) => '$total en total';
  @override
  String get diagramBuilderAddSlice => 'Sector';
  @override
  String get diagramBuilderValue => 'Valor';
  @override
  String get diagramBuilderValueDown => 'Diminuír o valor';
  @override
  String get diagramBuilderValueUp => 'Aumentar o valor';
  @override
  String get diagramBuilderValueInvalid => 'Escribe un número maior ca cero';
  @override
  String get diagramBuilderDirection => 'Dirección';
  @override
  String get diagramBuilderDirectionDown => 'Abaixo';
  @override
  String get diagramBuilderDirectionRight => 'Dereita';
  @override
  String get diagramBuilderDirectionUp => 'Arriba';
  @override
  String get diagramBuilderDirectionLeft => 'Esquerda';
  @override
  String diagramBuilderStepsTab(int count) => 'Pasos $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Frechas $count';
  @override
  String get diagramBuilderAddStep => 'Paso';
  @override
  String get diagramBuilderAddChoice => 'Decisión';
  @override
  String get diagramBuilderAddArrow => 'Frecha';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Caixa';
  @override
  String get diagramBuilderShapeRounded => 'Caixa arredondada';
  @override
  String get diagramBuilderShapePill => 'Píldora';
  @override
  String get diagramBuilderShapeChoice => 'Decisión';
  @override
  String get diagramBuilderShapeCircle => 'Círculo';
  @override
  String get diagramBuilderNoSteps => 'Aínda non hai pasos. Engade un abaixo.';
  @override
  String get diagramBuilderNoArrows =>
      'Aínda non hai frechas. Une dous pasos con Frecha.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Borrar este paso?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Ao borralo tamén se borran as frechas que o tocan: $arrows.';
  @override
  String get diagramBuilderEdit => 'Editar';
  @override
  String get diagramBuilderNewArrow => 'Nova frecha';
  @override
  String get diagramBuilderEditArrow => 'Editar frecha';
  @override
  String get diagramBuilderSwap => 'Intercambiar De e A';
  @override
  String get diagramBuilderLine => 'Liña';
  @override
  String get diagramBuilderLineSolid => 'Continua';
  @override
  String get diagramBuilderLineDotted => 'Punteada';
  @override
  String get diagramBuilderLineThick => 'Gruesa';
  @override
  String get diagramBuilderLineHidden => 'Oculta';
  @override
  String get diagramBuilderEnds => 'Extremos';
  @override
  String get diagramBuilderEndsArrow => 'Frecha';
  @override
  String get diagramBuilderEndsBoth => 'Nos dous sentidos';
  @override
  String get diagramBuilderEndsNone => 'Ningún';
  @override
  String get diagramBuilderEndsCircle => 'Círculo';
  @override
  String get diagramBuilderEndsCross => 'Cruz';
  @override
  String get diagramBuilderArrowAdd => 'Engadir frecha';
  @override
  String get diagramBuilderArrowSave => 'Gardar';
  @override
  String get diagramBuilderAddAfter => 'Engadir un paso despois deste';
  @override
  String get diagramBuilderAddBeside => 'Engadir un paso xunto a este';

  @override
  String get diagramBuilderDrawingTab => 'Debuxo';

  @override
  String get diagramBuilderListTab => 'Lista';

  @override
  String get diagramBuilderDragToConnect => 'Arrastra para conectar';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Engadir un participante despois deste';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Círculo dobre';
  @override
  String get diagramBuilderShapeSubroutine => 'Subproceso';
  @override
  String get diagramBuilderShapeDatabase => 'Base de datos';
  @override
  String get diagramBuilderShapeHexagon => 'Hexágono';
  @override
  String get diagramBuilderShapeFlag => 'Bandeira';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Paralelogramo inclinado á dereita';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paralelogramo inclinado á esquerda';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapecio';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapecio invertido';
  @override
  String get diagramBuilderColour => 'Cor';
  @override
  String get diagramBuilderColourNone => 'Ningunha';
  @override
  String get diagramBuilderColourGrey => 'Gris';
  @override
  String get diagramBuilderColourRed => 'Vermello';
  @override
  String get diagramBuilderColourOrange => 'Laranxa';
  @override
  String get diagramBuilderColourYellow => 'Amarelo';
  @override
  String get diagramBuilderColourGreen => 'Verde';
  @override
  String get diagramBuilderColourTeal => 'Verde azulado';
  @override
  String get diagramBuilderColourBlue => 'Azul';
  @override
  String get diagramBuilderColourPurple => 'Morado';
  @override
  String get diagramBuilderColourOther => 'Outra…';
  @override
  String get diagramBuilderColourCustom => 'Personalizada';
  @override
  String diagramBuilderColourClass(String name) => 'Clase: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupos $count';
  @override
  String get diagramBuilderGroup => 'Grupo';
  @override
  String get diagramBuilderGroupNone => 'Ningún grupo';
  @override
  String get diagramBuilderGroupNew => 'Novo grupo';
  @override
  String diagramBuilderGroupSteps(int count) => 'Pasos que contén: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Aínda non hai grupos. Un grupo é un marco con título arredor dalgúns '
      'pasos.';
  @override
  String get diagramBuilderDirectionAsChart => 'Como o diagrama';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Quitar este grupo?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'O que contén queda. Tamén se borran as frechas que tocan o grupo: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Eliminar algunhas frechas?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Unha frecha non pode tocar un grupo baleiro nin unir un grupo co que '
      'contén. Frechas que se eliminarán: $arrows.';
  @override
  String get diagramBuilderKept => 'Conservado tal como está escrito';
  @override
  String diagramBuilderKeptAfter(String name) => 'Despois de: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Ao principio';
  @override
  String get diagramBuilderBlock => 'Bloque';
  @override
  String get diagramBuilderBlockAlt => 'Alternativas';
  @override
  String get diagramBuilderBlockOpt => 'Opcional';
  @override
  String get diagramBuilderBlockLoop => 'Bucle';
  @override
  String get diagramBuilderBlockPar => 'En paralelo';
  @override
  String get diagramBuilderBlockCritical => 'Crítico';
  @override
  String get diagramBuilderBlockBreak => 'Interrupción';
  @override
  String get diagramBuilderBlockRect => 'Fondo coloreado';
  @override
  String get diagramBuilderBlockSection => 'Sección';
  @override
  String get diagramBuilderBlockAddSection => 'Engadir unha sección';
  @override
  String diagramBuilderBlockEnd(String block) => 'Fin do bloque: $block';
  @override
  String get diagramBuilderBlockWrap => 'Meter nun bloque';
  @override
  String get diagramBuilderActivationStart => 'Pasa a estar activo';
  @override
  String get diagramBuilderActivationEnd => 'Deixa de estar activo';
  @override
  String get diagramBuilderActivity => 'Actividade';
  @override
  String get diagramBuilderActivityNone => 'Sen cambios';
  @override
  String get diagramBuilderActivityReceiver => 'O receptor pasa a estar activo';
  @override
  String get diagramBuilderActivitySender => 'O emisor deixa de estar activo';
  @override
  String get diagramBuilderActivityStray =>
      'Aquí non estaba activo, así que outras aplicacións de Mermaid rexeitan '
      'este diagrama.';
  @override
  String get diagramBuilderNumbering => 'Números das mensaxes';
  @override
  String get diagramBuilderNumberingOn => 'Visibles desde aquí';
  @override
  String get diagramBuilderNumberingOff => 'Ocultos desde aquí';
  @override
  String get diagramBuilderNumberingStart => 'Primeiro número';
  @override
  String get diagramBuilderNumberingStep => 'Incremento';
  @override
  String get diagramBuilderBox => 'Recadro';
  @override
  String get diagramBuilderBoxNone => 'Ningún recadro';
  @override
  String get diagramBuilderBoxNew => 'Novo recadro';
  @override
  String get diagramBuilderParticipants => 'Quen participa';
  @override
  String get diagramBuilderParticipant => 'Participante';
  @override
  String get diagramBuilderActor => 'Actor';
  @override
  String get diagramBuilderName => 'Nome';
  @override
  String get diagramBuilderMoveLeft => 'Mover á esquerda';
  @override
  String get diagramBuilderMoveRight => 'Mover á dereita';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Quitar este participante?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Ao quitalo tamén se quitan as mensaxes e notas que o nomean: $count.';
  @override
  String get diagramBuilderRemove => 'Quitar';
  @override
  String get diagramBuilderMessages => 'Mensaxes, por orde';
  @override
  String get diagramBuilderNoMessages => 'Aínda non hai mensaxes.';
  @override
  String get diagramBuilderAddMessage => 'Mensaxe';
  @override
  String get diagramBuilderAddNote => 'Nota';
  @override
  String get diagramBuilderReply => 'Resposta';
  @override
  String get diagramBuilderMessageKind => 'Estilo da frecha';
  @override
  String get diagramBuilderMsgRequest => 'Solicitude';
  @override
  String get diagramBuilderMsgLine => 'Liña';
  @override
  String get diagramBuilderMsgDashedLine => 'Liña descontinua';
  @override
  String get diagramBuilderMsgCross => 'Cruz';
  @override
  String get diagramBuilderMsgDashedCross => 'Cruz descontinua';
  @override
  String get diagramBuilderMsgAsync => 'Asíncrona';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asíncrona descontinua';
  @override
  String get diagramBuilderNotePlacement => 'Onde';
  @override
  String get diagramBuilderNoteLeft => 'Á esquerda de';
  @override
  String get diagramBuilderNoteRight => 'Á dereita de';
  @override
  String get diagramBuilderNoteOver => 'Sobre';
  @override
  String get diagramBuilderNoteAcross => 'Ata';
  @override
  String get diagramBuilderNoteAcrossNone => 'Só un';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Editar fluxograma';
  @override
  String get diagramBuilderEditTitleSequence => 'Editar diagrama de secuencia';
  @override
  String get diagramBuilderEditTitlePie => 'Editar gráfico circular';
  @override
  String get diagramBuilderSave => 'Gardar';
  @override
  String get diagramEdit => 'Editar diagrama';
  @override
  String get diagramEditAsText => 'Editar como texto';
  @override
  String get diagramSaveImage => 'Gardar como imaxe';
  @override
  String get diagramRefusedTitle => 'Este diagrama non se pode editar aquí';
  @override
  String diagramRefusedLine(int line, String reason) => 'Liña $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Este diagrama ten demasiadas filas para editalo con comodidade aquí. '
      'Edítao como texto.';
  @override
  String get diagramRefusedNested =>
      'Este diagrama está dentro dunha cita ou dunha lista, onde o editor non '
      'pode chegar. Edítao como texto.';
  @override
  String get diagramChangedTitle => 'O diagrama cambiou';
  @override
  String get diagramChangedBody =>
      'O diagrama da nota non é o que abriches: cambiouse mentres tanto. '
      'Gardar sobrescribiría ese cambio.';
  @override
  String get diagramChangedAddBelow => 'Engadir debaixo como diagrama novo';
  @override
  String get diagramIssueComment =>
      'Ten un comentario (unha liña que comeza por %%).';
  @override
  String get diagramIssueDirective => 'Ten unha directiva %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Ten un bloque de cabeceira (---).';
  @override
  String get diagramIssueStyling =>
      'Ten unha liña de estilo que o editor non pode relacionar co que '
      'estiliza (class ou linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Ten un subgraph que o editor non pode conservar: un cun nome xa usado, '
      'un baleiro cunha frecha cara a el, ou unha dirección fóra de calquera '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'Ten un else, and, option ou end que non corresponde ao seu bloque.';
  @override
  String get diagramIssueGroup =>
      'Ten un box baleiro, ou que contén algo máis que participantes uns ao '
      'lado dos outros.';
  @override
  String get diagramIssueLifeline =>
      'Un participante créase ou destrúese polo camiño (create ou destroy).';
  @override
  String get diagramIssueMetadata =>
      'Ten texto de accesibilidade que o editor non conserva.';
  @override
  String get diagramIssueEdge =>
      'Unha frecha está escrita nun estilo que o editor non ofrece.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Hai algo definido dúas veces, de dous xeitos distintos.';
  @override
  String get diagramIssueMessageArrow =>
      'Unha mensaxe usa unha frecha que o editor non ofrece.';
  @override
  String get diagramIssueNotePlacement =>
      'Unha nota está colocada sobre participantes dun xeito que o editor non '
      'ofrece.';
  @override
  String get diagramIssueIdentifier =>
      'Un identificador non se pode conservar tal como está.';
  @override
  String get diagramIssueValue =>
      'Un sector ten un valor que non é maior ca cero.';
  @override
  String get diagramIssueUnknownStatement =>
      'O editor non coñece esta instrución.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid non pode ler esta liña.';
  @override
  String get diagramIssueWrongKind =>
      'Non hai un formulario para este tipo de diagrama.';
  @override
  String get diagramIssueNotEquivalent =>
      'O editor non puido volver escribir este diagrama exactamente como está '
      'debuxado.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Require o cursor nun gráfico circular, un fluxograma ou un diagrama de '
      'secuencia';
  @override
  String get commandNeedReadsAloud =>
      'Precisa un dispositivo que poida ler en voz alta';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Páxina $page de $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Páxinas $first–$last de $pages · $percent %';
  @override
  String get comicLookTitle => 'Aspecto dos cómics';
  @override
  String get comicMoreTooltip => 'Máis para este cómic';
  @override
  String get comicProgressHint => 'Toca ou arrastra para ir a unha páxina';
  @override
  String get comicAppliesTo => 'Aplícase a';
  @override
  String get comicScopeThis => 'Este cómic';
  @override
  String get comicScopeLibrary => 'Todos os cómics desta biblioteca';
  @override
  String get comicScopeDevice => 'Todos os cómics abertos desde fóra';
  @override
  String comicScopeThisHint(String name) =>
      '$name: estas opcións só valen aquí.';
  @override
  String get comicScopeLibraryHint =>
      'O punto de partida de cada cómic desta biblioteca.';
  @override
  String get comicScopeDeviceHint =>
      'O punto de partida de cada cómic aberto desde fóra dunha biblioteca, '
      'neste dispositivo.';
  @override
  String get comicModeTitle => 'Lectura';
  @override
  String get comicModePages => 'Unha páxina de cada vez';
  @override
  String get comicModeStream => 'Fluxo continuo';
  @override
  String get comicWidthTitle => 'Ancho das páxinas';
  @override
  String get comicWidthAutomatic => 'Automático';
  @override
  String get comicWidthCustom => 'Personalizado';
  @override
  String get comicWidthWindow => 'Toda a xanela';
  @override
  String get comicWidthHint =>
      'Nunha pantalla máis estreita, as páxinas énchena.';
  @override
  String get comicAxisTitle => 'As páxinas pasan';
  @override
  String get comicAxisHorizontal => 'Horizontalmente';
  @override
  String get comicAxisVertical => 'Verticalmente';
  @override
  String get comicDirectionTitle => 'Dirección';
  @override
  String get comicDirectionLtr => 'De esquerda a dereita';
  @override
  String get comicDirectionRtl => 'De dereita a esquerda';
  @override
  String get comicSpreadsTitle => 'Páxinas dobres';
  @override
  String get comicSpreadsNever => 'Nunca';
  @override
  String get comicSpreadsWide => 'En pantalla ancha';
  @override
  String get comicSpreadsAlways => 'Sempre';
  @override
  String get comicCoverAloneTitle => 'A cuberta soa';
  @override
  String get comicCoverAloneHint =>
      'Despraza as parellas unha páxina, se as páxinas dobres non coinciden.';
  @override
  String get comicRecognisedManga => 'Recoñecido como manga polo seu ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Recoñecido como webtoon';
  @override
  String get comicRecognisedStrips => 'As súas páxinas son tiras longas';
  @override
  String get comicUseLibraryLook => 'Usar o aspecto da biblioteca';
  @override
  String get comicUseDeviceLook =>
      'Usar o aspecto dos cómics abertos desde fóra';
  @override
  String get comicLookSubtitle => 'Páxinas ou fluxo, dirección, tema';
  @override
  String comicPageLabel(int page) => 'Páxina $page';
  @override
  String get comicCopyAreaLink => 'Copiar a ligazón a esta área';
  @override
  String get annotationPictureHint =>
      'A imaxe vai á nota, gardada no cartafol de '
      'anexos, coa ligazón de volta aquí.';
  @override
  String get annotationPictureFailed =>
      'Non se puido crear unha imaxe para esta anotación.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Catálogos';
  @override
  String get shelfYourLibrary => 'a túa biblioteca';
  @override
  String get featureOffCatalogs =>
      'Desactivado: só os libros da propia biblioteca';
  @override
  String get shelfAddCatalog => 'Engadir catálogo';
  @override
  String get shelfNoCatalogs =>
      'Aínda non hai catálogos. Engade un para explorar os seus libros.';
  @override
  String get catalogEdit => 'Editar';
  @override
  String get catalogEditTitle => 'Editar catálogo';
  @override
  String get catalogRemove => 'Quitar';
  @override
  String catalogRemoveTitle(String name) => 'Quitar «$name»?';
  @override
  String get catalogRemoveBody =>
      'O catálogo quítase da biblioteca en todos os dispositivos, e o seu '
      'contrasinal deste. Os libros xa descargados quedan.';
  @override
  String get catalogAddressLabel => 'Enderezo do catálogo';
  @override
  String get catalogName => 'Nome';
  @override
  String get catalogPasswordNote =>
      'O contrasinal queda neste dispositivo, no almacenamento seguro do '
      'sistema. O nome, o enderezo e o usuario do catálogo viaxan coa '
      'biblioteca: os outros dispositivos só piden o contrasinal.';
  @override
  String get catalogTry => 'Probar';
  @override
  String get catalogAdd => 'Engadir';
  @override
  String get catalogPlainWarning =>
      'O enderezo é http://: o contrasinal e os libros viaxan sen cifrar. Non '
      'hai problema nunha rede doméstica ou nunha VPN.';
  @override
  String catalogFound(String title) => 'Catálogo OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Catálogo OPDS «$title». Pide usuario e contrasinal.';
  @override
  String get catalogNeedsCredentials =>
      'O catálogo pide usuario e contrasinal.';
  @override
  String get catalogCredentialsRefused =>
      'O catálogo non aceptou este usuario e contrasinal.';
  @override
  String get catalogNotOpds =>
      'Este enderezo responde, pero non cun catálogo OPDS.';
  @override
  String get catalogNotFound => 'Non hai nada neste enderezo.';
  @override
  String get catalogUnreachable => 'Non se puido acceder ao catálogo.';
  @override
  String get catalogAddressEmpty => 'Escribe o enderezo do catálogo.';
  @override
  String get catalogAddressScheme =>
      'O enderezo debe comezar por http:// ou https://.';
  @override
  String get catalogAddressCredentials =>
      'Non pos o usuario e o contrasinal no enderezo: teñen os seus propios '
      'campos.';
  @override
  String get catalogAddressInvalid => 'Isto non é un enderezo web.';
  @override
  String catalogPasswordTitle(String name) => 'Contrasinal de «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'Este dispositivo aínda non ten contrasinal para $user. Quedará aquí, '
      'no almacenamento seguro do sistema.';
  @override
  String get catalogEnterPassword => 'Introducir contrasinal';
  @override
  String get catalogBack => 'Atrás';
  @override
  String get catalogSearchHint => 'Buscar no catálogo';
  @override
  String get catalogEmpty => 'Aquí non hai nada.';
  @override
  String get catalogMoreFailed => 'Non se puido cargar a páxina seguinte.';
  @override
  String get catalogStateDrm => 'Protexido con DRM: Niman non o pode abrir';
  @override
  String get catalogStateNoFormat => 'Ningún formato que Niman poida abrir';
  @override
  String catalogDownloading(String percent) => 'Descargando $percent %';
  @override
  String get catalogDownloadingUnknown => 'Descargando…';
  @override
  String get catalogFormats => 'Formato';
  @override
  String get catalogFormatNoOpen => 'non se abre en Niman';
  @override
  String catalogFromCatalog(String name) => 'Do catálogo $name';
  @override
  String get catalogDownloadIntoLibrary => 'Descargar na biblioteca';
  @override
  String get tabShelf => 'Libros';
  @override
  String get shelfInLibrary => 'Na biblioteca';
  @override
  String shelfFromCatalog(String name) => 'de $name';
  @override
  String get shelfFromACatalog => 'dun catálogo';
  @override
  String get shelfReading => 'Lendo';
  @override
  String get shelfAll => 'Todos';
  @override
  String get shelfFound => 'Atopados';
  @override
  String get shelfUnread => 'Sen ler';
  @override
  String get shelfRead => 'Lidos';
  @override
  String get shelfComics => 'Cómics';
  @override
  String get shelfKind => 'Formato';
  @override
  String get shelfState => 'Estado de lectura';
  @override
  String get shelfRating => 'Valoración';
  @override
  String get shelfRatingAny => 'Calquera valoración';
  @override
  String get shelfRated => 'Valorados';
  @override
  String get shelfUnrated => 'Sen valorar';
  @override
  String shelfStarsAtLeast(int stars) => '$stars estrelas ou máis';
  @override
  String shelfStars(int stars) => '$stars de 5 estrelas';

  @override
  String shelfChapters(int count) => '$count cap.';
  @override
  String get shelfWithReview => 'Con recensión';
  @override
  String get shelfWithHighlights => 'Con resaltados';
  @override
  String get shelfOrigin => 'Orixe';
  @override
  String get shelfOriginAny => 'Calquera orixe';
  @override
  String get shelfInFolderOnly => 'Só no cartafol';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Calquera autor';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Calquera serie';
  @override
  String get shelfFindName => 'Buscar un nome';
  @override
  String get shelfYourRating => 'A túa valoración';
  @override
  String get shelfRatingHint => 'Toca de novo a estrela elixida para quitala';
  @override
  String get shelfReview => 'Recensión';
  @override
  String get shelfReviewHint => 'Que che pareceu?';
  @override
  String get shelfReviewWhere =>
      'Gárdase ao principio da nota de anotacións do libro';
  @override
  String shelfReadOn(String date) => 'Lido o $date';
  @override
  String get shelfMarkRead => 'Marcar como lido';
  @override
  String get shelfMarkUnread => 'Marcar como non lido';
  @override
  String get shelfReadAgain => 'Ler de novo desde o principio';
  @override
  String get shelfBookDetails => 'Ficha do libro';
  @override
  String get shelfVerdictFailed => 'Non se puido escribir a nota do libro';
  @override
  String get shelfSaveCopy => 'Gardar unha copia…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Fallou en $failed de $total libros';
  @override
  String get shelfTrashOff =>
      'O paperilleiro está desactivado: un libro eliminado aquí non se '
      'podería recuperar';
  @override
  String get shelfOpenPlace => 'Abrir o lugar';
  @override
  String get shelfSearch => 'Buscar nos libros';
  @override
  String get shelfSearchHint => 'Título ou autor';
  @override
  String get shelfSort => 'Ordenar por';
  @override
  String get shelfSortLastRead => 'Última lectura';
  @override
  String get shelfSortUnread => 'Sen ler primeiro';
  @override
  String get shelfSortTitle => 'Título';
  @override
  String get shelfSortAdded => 'Data de engadido';
  @override
  String get shelfSortChapters => 'Capítulos';
  @override
  String get shelfFilters => 'Filtros';
  @override
  String get shelfClearFilters => 'Quitar os filtros';
  @override
  String get shelfNoBooks =>
      'Aínda non hai libros. Aquí aparecen os EPUB, os PDF e os cómics da '
      'biblioteca.';
  @override
  String get shelfNoMatch => 'Ningún libro coincide con estes filtros.';
  @override
  String get shelfLoadFailed => 'Non se puideron ler os libros.';
  @override
  String get catalogStorageFull => 'Non queda espazo neste dispositivo.';
  @override
  String get catalogStorageFailed =>
      'Non se pode escribir no cartafol da biblioteca.';
  @override
  String get catalogDownloadNotBook => 'O catálogo non enviou un libro.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» non se descargou. $reason';
  @override
  String get booksFolderDefault => 'Libros';
  @override
  String get unknownAuthorFolder => 'Autor descoñecido';
  @override
  String get catalogDownloadFolderTitle => 'Cartafol das descargas';
  @override
  String get catalogDownloadFolderHint =>
      'Os libros van aquí, un cartafol por autor.';
  @override
  String get catalogReadOnline => 'Ler en liña';
  @override
  String get catalogPageNotPicture => 'O catálogo non enviou unha imaxe.';
  @override
  String get catalogPagesNotListed =>
      'O catálogo non enviou a lista de páxinas deste cómic.';
  @override
  String get catalogPublicTitle => 'Catálogos públicos';
  @override
  String get catalogPublicAdded => 'Engadido';
  @override
  String get catalogPublicGutenberg =>
      'Libros gratuítos de dominio público, en moitos idiomas';
  @override
  String get catalogPublicTextos =>
      'Clásicos da literatura gratuítos, en castelán';
  @override
  String get catalogPublicWolneLektury =>
      'Literatura polaca gratuíta e lecturas escolares';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formato';
  @override
  String get convertHow => 'Como';
  @override
  String get convertWhere => 'Onde';
  @override
  String get convertHowBooks => 'Como, para os libros';
  @override
  String get convertHowFile => 'Un ficheiro por nota';
  @override
  String get convertHowFileDetail => 'Os subcartafoles manteñense';
  @override
  String get convertHowBook => 'Un libro';
  @override
  String get convertHowBookDetail => 'Cada nota é un capítulo';
  @override
  String get convertHowZip => 'Todo nun zip';
  @override
  String get convertHowZipDetail => 'Un só ficheiro para enviar';
  @override
  String get convertHowOnePdf => 'Un só PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Cada nota nunha páxina nova, primeiro o índice';
  @override
  String get convertReasonPdfTooLarge =>
      'As notas son grandes de máis para un só PDF. Fai un zip.';
  @override
  String get convertPerChapterBooks => 'Un cartafol por libro';
  @override
  String get convertWhereOutsideFiles => 'Nun cartafol novo, onde escollas';
  @override
  String get convertWhereOutsideMixed =>
      'Só os ficheiros das notas; os libros e as páxinas pasan a ser notas da '
      'biblioteca';
  @override
  String convertWhereLibraryAt(String folder) =>
      'En $folder · toca para cambiar';
  @override
  String get convertWhereBeside => 'Xunto aos orixinais';
  @override
  String get convertWhereBesideDetail => 'Cada resultado xunto ao seu ficheiro';
  @override
  String convertLeftOut(String names) => 'Nada que converter, omitidos: $names';
  @override
  String convertKindNotes(int n) => 'Notas: $n';
  @override
  String convertKindBooks(int n) => 'Libros: $n';
  @override
  String convertKindPages(int n) => 'Páxinas web: $n';
  @override
  String get convertOriginalsStay => 'Os orixinais quedan onde están.';
  @override
  String get convertCounting => 'Contando as notas…';
  @override
  String get convertNoNotes => 'Aquí non hai ningunha nota que converter.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Non se puido ler o ficheiro.';
  @override
  String get convertReasonPrint => 'Non se puido imprimir a páxina.';
  @override
  String get convertReasonOther => 'Algo saíu mal con este ficheiro.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Parar';
  @override
  String get convertStopping => 'Parando…';
  @override
  String get convertPaused =>
      'En pausa mentres a aplicación está en segundo plano';
  @override
  String get convertPreparing => 'Preparando…';
  @override
  String get convertBusy => 'Xa hai outra conversión en curso.';
  @override
  String get convertReportDone => 'Conversión feita';
  @override
  String get convertReportProblems => 'Algúns ficheiros non se converteron';
  @override
  String get convertReportStopped => 'Conversión detida';
  @override
  String get convertReportNone => 'Non se converteu nada';
  @override
  String convertReportConverted(int n) => 'Convertidos: $n';
  @override
  String convertReportIn(String place) => 'En $place';
  @override
  String convertReportFailed(int n) => 'Sen converter: $n';
  @override
  String convertReportNotReached(int n) => 'Sen procesar: $n';
  @override
  String get convertReportDiskFull =>
      'O disco está cheo, polo que o resto non se converteu.';
  @override
  String get convertReportNoEngine =>
      'A impresora de PDF desapareceu, polo que o resto non se converteu.';
  @override
  String get convertClose => 'Pechar';
  @override
  String get convertNeedsLibrary =>
      'Abre unha biblioteca para converter ficheiros.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'A conversión fallou: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Converter…';
  @override
  String get convertLibraryCommand => 'Converter a biblioteca…';
  @override
  String get convertBookCommand => 'Converter un libro…';
  @override
  String get convertPageCommand => 'Converter unha páxina web…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Anexos';
  @override
  String get attachmentsManage => 'Xestionar os anexos';
  @override
  String get attachmentsManageSubtitle =>
      'Todos os ficheiros da biblioteca, co seu tamaño e as notas que os usan';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count ficheiro, $size' : '$count ficheiros, $size';
  @override
  String get attachmentsNone => 'Aínda non hai anexos';
  @override
  String get attachmentsImages => 'Imaxes';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Documentos';
  @override
  String get attachmentsOther => 'Outros';
  @override
  String get attachmentsUnused => 'Sen usar';
  @override
  String get attachmentsDuplicates => 'Duplicados';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Usado en $notes nota' : 'Usado en $notes notas';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes nota' : '$notes notas';
  @override
  String get attachmentNotUsed => 'Sen usar';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count ficheiro sen usar, $size'
      : '$count ficheiros sen usar, $size';
  @override
  String get attachmentsUnusedNone => 'Todos os ficheiros se usan';
  @override
  String get attachmentsUnusedWait =>
      'Aínda se está a ler a biblioteca. Os ficheiros sen usar aparecerán '
      'cando remate.';
  @override
  String get attachmentsUnusedBooks =>
      'Os libros, os PDF e os cómics nunca aparecen aquí.';
  @override
  String get attachmentNoUse => 'Non se atopou ningún uso';
  @override
  String get attachmentsCheckFirst => 'Por revisar';
  @override
  String get attachmentsCheckFirstHint =>
      'Ningunha ligazón leva aquí, pero unha nota ten o nome no seu texto.';
  @override
  String attachmentNamedIn(String note) => 'Mencionado en $note';
  @override
  String get attachmentNamedInTrash => 'Mencionado nunha nota do paperilleiro';
  @override
  String attachmentsTrashed(int count) => 'Movidos ao paperilleiro: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Eliminar para sempre $count ficheiro ($size)?'
      : 'Eliminar para sempre $count ficheiros ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'O paperilleiro está desactivado nesta biblioteca, así que non se '
      'poderán recuperar. As versións anteriores das notas non se revisan: '
      'algunha aínda podería mencionalos.';
  @override
  String attachmentsKept(int count) =>
      'Conservados, porque algo os usa: $count';
  @override
  String get attachmentsNotSaved =>
      'Non se puido gardar unha nota aberta, así que non se moveu nada.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grupo, $size por recuperar'
      : '$groups grupos, $size por recuperar';
  @override
  String get attachmentsDuplicatesHint =>
      'Os ficheiros do mesmo tamaño lense e compáranse.';
  @override
  String get attachmentsDuplicatesFind => 'Buscar duplicados';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Lendo ficheiros: $done de $total';
  @override
  String get attachmentsDuplicatesNone => 'Ningún ficheiro está repetido';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count ficheiros idénticos, $size cada un';
  @override
  String get attachmentKeepOne => 'Conservar un';
  @override
  String get attachmentsKeepOneHint =>
      'As notas que usan as outras copias pasan á que conservas, e as copias '
      'van ao paperilleiro.';
  @override
  String get attachmentsStayTitle => 'Algunhas copias quedan';
  @override
  String get attachmentUsedElsewhere => 'Usado fóra das notas';
  @override
  String get attachmentNameUnsure => 'O seu nome non se pode buscar';
  @override
  String get attachmentsUnusedUnread =>
      'Non se puideron ler todos os ficheiros, así que non se pode saber '
      'cales están sen usar. Non se moveu nada.';
  @override
  String attachmentFrees(String size) => 'Libera $size';
  @override
  String get attachmentStayLink =>
      'Non se puido cambiar unha ligazón ao ficheiro';
  @override
  String get attachmentStayNamed => 'Un texto aínda contén o seu nome';
  @override
  String get attachmentStayChanged => 'Xa non é o mesmo ficheiro';
  @override
  String get attachmentStayFile => 'Non se puido mover o ficheiro';
  @override
  String attachmentsUndoLeft(int count) => 'Non se puideron restaurar: $count';
  @override
  String attachmentsUnread(int count) => 'Non se puideron ler: $count';

  @override
  String get renameRulesTitle => 'Cambiar o nome con regras';

  @override
  String get renameRulesHint => 'As regras aplícanse de arriba a abaixo.';

  @override
  String get renameRulesRecipe => 'Receita';

  @override
  String get renameRulesRecipeDateFirst => 'Data ao principio';

  @override
  String get renameRulesRecipeNumbered => 'Numerar por orde';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor ao principio';

  @override
  String get renameRulesRecipeNone => 'Sen regras';

  @override
  String get renameRulesRecipeSave => 'Gardar como receita';

  @override
  String get renameRulesRecipeDelete => 'Eliminar a receita';

  @override
  String get renameRulesRuleClean => 'Limpar';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Maiúsculas';

  @override
  String get renameRulesRuleNumber => 'Numeración';

  @override
  String get renameRulesCleanUnderscores => 'Guións baixos en espazos';

  @override
  String get renameRulesCleanSpaces => 'Espazos de máis';

  @override
  String get renameRulesCleanCopies => 'O «(1)» das copias';

  @override
  String get renameRulesCleanAccents => 'Acentos';

  @override
  String get renameRulesDateFormat => 'Escribila así';

  @override
  String get renameRulesDateNone => 'Quitala';

  @override
  String get renameRulesPlace => 'Onde';

  @override
  String get renameRulesPlaceStart => 'Ao principio';

  @override
  String get renameRulesPlaceEnd => 'Ao final';

  @override
  String get renameRulesPlaceStay => 'Onde está';

  @override
  String get renameRulesCaseSentence => 'Primeira letra maiúscula';

  @override
  String get renameRulesCaseTitle => 'Cada Palabra En Maiúscula';

  @override
  String get renameRulesCaseLower => 'todo en minúsculas';

  @override
  String get renameRulesCaseUpper => 'TODO EN MAIÚSCULAS';

  @override
  String get renameRulesFindBroken =>
      'A expresión non está completa: a regra agarda.';

  @override
  String get renameRulesTooSlow => 'A expresión tarda demasiado: cámbiaa.';

  @override
  String get renameRulesNumberFrom => 'Comezar en';

  @override
  String get renameRulesNumberDigits => 'Cifras';

  @override
  String get renameRulesTwins => 'Se dous ficheiros tivesen o mesmo nome';

  @override
  String get renameRulesTwinsNumber => 'Engadir 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Conservar o nome anterior';

  @override
  String get renameRulesTwinNumbered => 'Nome ocupado: numerado';

  @override
  String get renameRulesTwinLeft => 'Nome ocupado: queda igual';

  @override
  String renameRulesLinksFollow(int count) => 'Ligazóns que seguirán: $count';

  @override
  String get renameRulesNothing => 'Ningún nome cambia';

  @override
  String renameRulesDone(int count) => 'Renomeados: $count';

  @override
  String get renameRulesUndoAll => 'Desfacer todo';

  @override
  String get renameRulesUndone => 'Os nomes volven ser os de antes.';

  @override
  String get renameRulesRules => 'Regras';

  @override
  String get renameRulesExample => 'A partir dun exemplo';

  @override
  String get renameRulesExampleHint =>
      'Escribe un nome como o queres: Niman atopa as regras que o dan.';

  @override
  String get renameRulesExampleAnother => 'Outro exemplo';

  @override
  String get renameRulesExampleFound => 'Regras atopadas';

  @override
  String get renameRulesExampleNone =>
      'Ningunha regra dá este nome: vale só para este ficheiro.';

  @override
  String get renameRulesExampleEdit => 'Editar as regras';

  @override
  String get renameRulesEmpty =>
      'Sen regras: escolle unha receita ou engade unha.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Servidor de Niman';
  @override
  String get srvPreview =>
      'O servidor de Niman é novo: funciona, pero aínda está a proba. Os teus '
      'ficheiros seguen en cada dispositivo coma sempre; garda unha copia de '
      'seguranza.';
  @override
  String get srvAddress => 'Enderezo ou ligazón';
  @override
  String get srvAddressAbout =>
      'O enderezo do teu propio servidor, ou unha ligazón que che deron: un '
      'convite, ou unha creada noutro dispositivo teu.';
  @override
  String get srvContinue => 'Continuar';
  @override
  String get srvSetupAbout =>
      'Este servidor é novo. Ao arrincar amosou un código de configuración: '
      'quen o introduza será o seu propietario.';
  @override
  String get srvSetupCode => 'Código de configuración';
  @override
  String get srvYourName => 'O teu nome, como o ven os demais';
  @override
  String get srvRecoverAbout =>
      'Este servidor xa está en uso. Para entrar con este dispositivo, crea '
      'unha ligazón noutro dispositivo teu (Sincronización, «Os teus '
      'dispositivos», «Engadir un dispositivo») ou introduce aquí o teu '
      'código de recuperación.';
  @override
  String srvInvited(String from, String title) =>
      '$from comparte «$title» contigo';
  @override
  String get srvJoinMerges =>
      'O que hai nesta biblioteca e o que hai no servidor únense. Non se '
      'borra nada: onde un ficheiro sexa distinto, escolles ti.';
  @override
  String get srvChooseLibrary => 'Que biblioteca';
  @override
  String get srvNewLibrary => 'Esta biblioteca, nova no servidor';
  @override
  String srvCopiedLibrary(String path) =>
      'Unha copia da biblioteca tal como estaba: $path';
  @override
  String get srvRecoveryTitle => 'Código de recuperación';
  @override
  String get srvRecoveryBody =>
      'As túas notas están cifradas e o servidor non pode abrilas. Se perdes '
      'todos os teus dispositivos, este código é a única forma de volver '
      'entrar. Escríbeo en papel; quen o teña pode lelo todo.';
  @override
  String get srvRecoveryKept => 'Xa o anotei';
  @override
  String get srvRecoveryAbout =>
      'A única forma de volver entrar se perdes todos os teus dispositivos';
  @override
  String get srvRecoveryMissing =>
      'Aínda sen anotar: sen el, perder os teus dispositivos é perder o que '
      'hai no servidor';
  @override
  String get srvLinkQr => 'A ligazón como código QR';
  @override
  String get srvRoleOwner => 'Propietario';
  @override
  String get srvRoleOwnerAbout => 'Le, escribe e decide quen máis está';
  @override
  String get srvRoleEditor => 'Pode escribir';
  @override
  String get srvRoleEditorAbout => 'Le e cambia todo';
  @override
  String get srvRoleReader => 'Pode ler';
  @override
  String get srvRoleReaderAbout => 'Le, e non pode cambiar nada';
  @override
  String get srvPeople => 'Persoas';
  @override
  String srvYou(String name) => '$name (ti)';
  @override
  String get srvThroughLibrary => 'da biblioteca';
  @override
  String get srvInvite => 'Convidar a alguén';
  @override
  String get srvInviteAbout =>
      'Unha ligazón para unha persoa, válida tres días';
  @override
  String get srvInviteRole => 'Que pode facer?';
  @override
  String srvInviteTitle(String title) => 'Convite a «$title»';
  @override
  String get srvInviteBody =>
      'Envía esta ligazón a unha soa persoa: funciona unha vez, nun prazo de '
      'tres días. Pégase en Niman, en Sincronización, Servidor de Niman.';
  @override
  String get srvChangeRole => 'Cambiar o que pode facer';
  @override
  String srvRemovePersonTitle(String name) => 'Quitar a $name?';
  @override
  String get srvRemovePersonBody =>
      'Desde agora non recibe nada novo. O que xa ten nos seus dispositivos '
      'queda alí.';
  @override
  String get srvLeave => 'Deixar esta biblioteca';
  @override
  String get srvLeaveAbout =>
      'Deixa de sincronizarse con este dispositivo. Os teus ficheiros quedan '
      'aquí.';
  @override
  String get srvDevices => 'Os teus dispositivos';
  @override
  String get srvDevicesAbout => 'Engade outro, ou quita un que perdeses';
  @override
  String get srvThisDevice => 'Este dispositivo';
  @override
  String get srvUnnamedDevice => 'Un dispositivo sen nome';
  @override
  String srvSeen(String when) => 'Última vez aquí: $when';
  @override
  String get srvAddDevice => 'Engadir un dispositivo';
  @override
  String get srvAddDeviceAbout =>
      'Unha ligazón para outro dispositivo teu, válida media hora';
  @override
  String get srvAddDeviceBody =>
      'Abre Niman no outro dispositivo, en Sincronización, Servidor de Niman, '
      'e pega esta ligazón ou enfócaa coa cámara. Dá acceso a todo o que tes '
      'no servidor: non lla envíes a ninguén.';
  @override
  String get srvRemoveDevice => 'Quitar este dispositivo';
  @override
  String get srvRemoveDeviceBody =>
      'Xa non poderá sincronizarse, e as túas claves cambian. Recibes un '
      'código de recuperación novo: o anterior deixa de funcionar.';
  @override
  String get srvConnected => 'Conectado';
  @override
  String get srvNotConnected => 'Non conectado';
  @override
  String get srvSharedFolder => 'Cartafol compartido';
  @override
  String get srvSharedNote => 'Nota compartida';
  @override
  String get srvShareAction => 'Compartir…';
  @override
  String get srvShare => 'Compartir';
  @override
  String srvShareTitle(String name) => 'Compartir «$name»?';
  @override
  String get srvShareFolderBody =>
      'Queda onde está na túa biblioteca, con todo o que contén. Despois '
      'convidas a persoas, cada unha a ler ou a escribir.';
  @override
  String get srvShareNoteBody =>
      'Queda onde está na túa biblioteca, e as imaxes que amosa van con ela. '
      'Despois convidas a persoas, cada unha a ler ou a escribir.';
  @override
  String get srvUnshare => 'Deixar de compartir';
  @override
  String get srvUnshareAbout =>
      'Todos os demais perden o acceso; o que xa teñen nos seus dispositivos '
      'queda alí. Na túa biblioteca non cambia nada.';
  @override
  String get srvPage => 'A páxina do servidor';
  @override
  String get srvPageAbout =>
      'Estado, estatísticas e axustes do servidor, no navegador';
  @override
  String get srvLiveTitle => 'Escribir xuntos en directo';
  @override
  String get srvLiveAbout =>
      'Cando unha nota está aberta en dous sitios, cada un ve as letras e o '
      'cursor do outro';
  @override
  String srvLiveWith(String names) => 'Aquí agora: $names';
  @override
  String get srvReadOnly => 'Podes ler esta nota, non cambiala';
  @override
  String get srvPlainTitle => 'Copia lexible no servidor';
  @override
  String get srvPlainAbout =>
      'O servidor escribe tamén os ficheiros nun cartafol, para abrilos e '
      'gardalos. Quen administra o servidor pode lelos.';
  @override
  String get srvPlainOff =>
      'O cartafol bórrase do servidor, e a biblioteca recibe unha clave nova.';
  @override
  String get srvVersions => 'No servidor';
  @override
  String get srvVersionsAbout => 'Versións de todos os dispositivos';
  @override
  String get srvDeleted => 'Eliminados no servidor';
  @override
  String get srvDeletedAbout =>
      'Ficheiros eliminados desde calquera dispositivo, para recuperalos';
  @override
  String srvRestored(String path) => 'Restaurado: $path';
  @override
  String get srvEraseBody =>
      'O ficheiro e todas as súas versións bórranse do servidor, e ninguén '
      'pode recuperalos.';
  @override
  String get srvNothing => 'Aquí non hai nada';
  @override
  String get srvErrorOffline => 'O servidor non responde.';
  @override
  String get srvErrorNoAccount =>
      'O servidor non coñece este dispositivo, ou xa non.';
  @override
  String get srvErrorLinkGone =>
      'Esta ligazón xa se usou ou é demasiado antiga. Pide outra.';
  @override
  String get srvErrorWrongCode => 'Este código non é válido, ou xa non o é.';
  @override
  String get srvErrorWrongRecovery =>
      'Este non é un código de recuperación deste servidor.';
  @override
  String get srvErrorAlreadySetUp => 'Este servidor xa ten propietario.';
  @override
  String get srvErrorAlreadyIn => 'Xa estás dentro.';
  @override
  String get srvErrorLastOwner =>
      'Ten que haber polo menos un propietario. Fai antes propietaria a outra '
      'persoa.';
  @override
  String get srvErrorCreating =>
      'Neste servidor só o seu propietario pode engadir bibliotecas. Pide un '
      'convite.';
  @override
  String get srvErrorFull => 'Á biblioteca non lle queda espazo no servidor.';
  @override
  String get srvErrorSharedAlready =>
      'Algo do seu interior xa está compartido. Deixa antes de compartilo.';
  @override
  String get srvErrorRights => 'Aquí non podes facer iso.';
  @override
  String get srvErrorVersion =>
      'As versións da aplicación e do servidor están demasiado lonxe. '
      'Actualiza a máis antiga.';
  @override
  String get srvErrorNotAServer =>
      'Neste enderezo non hai ningún servidor de Niman.';
  @override
  String srvErrorOther(String why) => 'Non funcionou: $why';
  @override
  String get sealTitle => 'Cifrado neste dispositivo';
  @override
  String get sealAbout =>
      'Os ficheiros desta biblioteca están cifrados neste dispositivo, e só '
      'Niman os abre, cun contrasinal.';
  @override
  String get sealAboutOthers =>
      'Outros programas xa non poden abrilos aquí, e os nomes de ficheiros e '
      'cartafoles aínda se poden ler. Os teus outros dispositivos e o '
      'servidor non cambian.';
  @override
  String get sealAboutForget =>
      'Sen o contrasinal ninguén pode volver abrir estes ficheiros. Anótao.';
  @override
  String get sealAboutLess =>
      'Os widgets non amosan nada desta biblioteca, e os recordatorios non '
      'din de que tratan.';
  @override
  String get sealAgain => 'O contrasinal outra vez';
  @override
  String get sealDiffer => 'Os dous contrasinais non son iguais.';
  @override
  String get sealShort => 'Usa polo menos 8 caracteres.';
  @override
  String get sealWrong => 'Ese non é o contrasinal.';
  @override
  String get sealKeep => 'Abrir sen preguntar neste dispositivo';
  @override
  String get sealKeepAbout =>
      'O sistema garda a clave. Quen poida usar este dispositivo pode abrir a '
      'biblioteca.';
  @override
  String get sealStart => 'Cifrar a biblioteca';
  @override
  String get sealWorking => 'Cifrando os ficheiros';
  @override
  String get sealOpening => 'Quitando o cifrado';
  @override
  String get sealWait =>
      'Deixa Niman aberto. Se se interrompe non se perde nada: segue a '
      'próxima vez que se abra a biblioteca.';
  @override
  String sealProgress(String done, String all) => '$done de $all ficheiros';
  @override
  String get sealDone => 'A biblioteca está cifrada.';
  @override
  String get sealUndone => 'A biblioteca xa non está cifrada.';
  @override
  String sealLeft(String files) =>
      'Estes ficheiros non se puideron cambiar e están como estaban: $files';
  @override
  String sealAsk(String name) => '«$name» está cifrada';
  @override
  String get sealOthers => 'Outras bibliotecas';
  @override
  String get sealLock => 'Bloquear agora';
  @override
  String get sealLockAbout =>
      'Pecha a biblioteca e pide o contrasinal a próxima vez';
  @override
  String get sealChange => 'Cambiar o contrasinal';
  @override
  String get sealNew => 'Contrasinal novo';
  @override
  String get sealChanged => 'O contrasinal cambiouse.';
  @override
  String get sealStop => 'Quitar o cifrado';
  @override
  String get sealStopAbout =>
      'Quen poida usar este dispositivo poderá volver ler os ficheiros.';
  @override
  String get sealReminder => 'Un recordatorio';
  @override
  String get sealReminderAbout => 'Abre Niman para lelo.';
  @override
  String get sealCopied =>
      'Esta é unha copia lexible: o que cambies nela non volve á biblioteca.';
  @override
  String srvOutside(String files) =>
      'As súas notas amosan ficheiros que non están nel: $files. As persoas '
      'coas que o compartas non os verían.';
  @override
  String get srvBringIn => 'Movelos a el e compartir';
  @override
  String get srvShareWithout => 'Compartir sen eles';
  @override
  String srvMoveIn(String folder) =>
      '«$folder» está compartido: todos os que están nel verán o que movas '
      'alí.';
  @override
  String srvMoveOut(String folder) =>
      '«$folder» está compartido: o que saques del desaparece para as persoas '
      'coas que o compartes.';
  // End of the sync server.
}
