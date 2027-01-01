// The Spanish strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class SpanishStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  @override
  List<String> get monthNamesShort => const [
    'ene.',
    'feb.',
    'mar.',
    'abr.',
    'may.',
    'jun.',
    'jul.',
    'ago.',
    'sept.',
    'oct.',
    'nov.',
    'dic.',
  ];
  @override
  List<String> get weekdayNames => const [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'lun.',
    'mar.',
    'mié.',
    'jue.',
    'vie.',
    'sáb.',
    'dom.',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Papelera';
  @override
  String get trashOpenTitle => 'Abrir la papelera';
  @override
  String get trashUseTitle => 'Usar la papelera';
  @override
  String get trashSubtitle => 'Si está desactivado, eliminar es definitivo';
  @override
  String get trashAutoEmptyTitle => 'Vaciado automático de la papelera';
  @override
  String get trashAutoEmptySubtitle =>
      'Las eliminaciones antiguas se pierden al abrir la biblioteca';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nunca'
      : days == 1
      ? '1 día'
      : '$days días';
  @override
  String get debugLogsTitle => 'Registros de depuración';
  @override
  String get debugLogsSubtitle =>
      'Registra los eventos de la app en un búfer en memoria';
  @override
  String get lineNumbersTitle => 'Números de línea';
  @override
  String get lineNumbersSubtitle =>
      'Muestra la columna de números de línea en el editor';
  @override
  String get readableLineLengthTitle => 'Longitud de línea legible';
  @override
  String get readableLineLengthSubtitle =>
      'Mantén el texto de la nota en una columna centrada en lugar de todo el '
      'ancho de la ventana';
  @override
  String get noteColumnWidthTitle => 'Ancho de la columna';
  @override
  String get noteColumnWidthSubtitle =>
      'Cuánto mide de ancho la columna de la nota; 100% es el predeterminado';
  @override
  String get keyboardOnOpenTitle => 'Teclado al abrir';
  @override
  String get keyboardOnOpenSubtitle =>
      'Muestra el teclado en cuanto se abre una nota. Si está desactivado, al '
      'primer toque.';
  @override
  String get editorKindSource => 'Fuente Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'El texto con sus símbolos, como # y **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Texto con formato, editado directamente';
  @override
  String get editorKindLastOn => 'Al menos un editor tiene que quedar activado';
  @override
  String get settingsFolderToCreate => 'por crear';
  @override
  String get settingsFolderOnUse =>
      'Una carpeta que falta se crea la primera vez que hace falta.';
  @override
  String get settingsFolderIsFile => 'Hay un archivo con este nombre';
  @override
  String get settingsFolderUnreadable => 'No se puede leer';
  @override
  String get settingsSearchHint => 'Buscar ajustes';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 ajuste encontrado' : '$count ajustes encontrados';
  @override
  String get settingsSearchNothing =>
      'Ningún ajuste se llama así. Prueba con una palabra más corta o abre:';
  @override
  String get settingsSearchFeaturesHint => 'Todo lo que puedes activar';
  @override
  String get settingsWordsThemes =>
      'oscuro, claro, tema oscuro, modo noche, colores';
  @override
  String get settingsWordsTextSize =>
      'texto grande, texto pequeño, zoom, ampliar, letra grande';
  @override
  String get settingsWordsSpelling =>
      'ortografía, corrector, errores, faltas, subrayado rojo';
  @override
  String get settingsWordsSync =>
      'copia de seguridad, nube, contraseña, cuenta, otros dispositivos';
  @override
  String get settingsWordsShortcuts =>
      'teclas, combinaciones de teclas, teclado';
  @override
  String get settingsWordsFolders =>
      'ruta, ubicación, dónde se guardan los archivos';
  @override
  String get settingsWordsClock => 'reloj, horario';
  @override
  String get settingsWordsTray =>
      'minimizar, segundo plano, icono, botón de cerrar';
  @override
  String get settingsWordsFeatures =>
      'ajuste predefinido, activar, desactivar, ocultar, simplificar';
  @override
  String get settingsWordsAbout =>
      'acerca de, versión, información, ayuda, informar de un problema';
  @override
  String get settingsWordsProperties => 'metadatos, encabezado, campos';
  @override
  String get settingsWordsOcr => 'escanear, foto, texto de imágenes';
  @override
  String get settingsWordsTranscription =>
      'voz, dictado, voz a texto, grabación';
  @override
  String get settingsWordsTrash =>
      'recuperar, restaurar, notas eliminadas, versiones anteriores';
  @override
  String get settingsWordsReminders => 'notificaciones, avisos, alarma';
  @override
  String get settingsWordsNavigation =>
      'barra inferior, pestañas, menú, página de inicio';
  @override
  String get settingsWordsStudy =>
      'tarjetas, repetición espaciada, mazos, repaso';
  @override
  String get settingsWordsIndex =>
      'reparar, notas que faltan, la búsqueda no encuentra';
  @override
  String get settingsWordsDictionaries =>
      'significado, definición, vocabulario, buscar una palabra';
  @override
  String get settingsToggleOn => 'Activado';
  @override
  String get settingsToggleOff => 'Desactivado';
  @override
  String settingTurnOnFirst(String setting) => 'Activa antes «$setting»';
  @override
  String get switchToWysiwygTooltip => 'Cambiar al editor WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Cambiar a la fuente Markdown';
  @override
  String get switchToSourceLabel => 'Fuente';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Aspecto y lectura';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Aspecto del editor';
  @override
  String get settingsEditorTidy => 'Orden del Markdown';
  @override
  String get settingsSectionReminders => 'Recordatorios';
  @override
  String get keyboardShortcutsTitle => 'Atajos de teclado';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteca $name';
  @override
  String get settingsGroupLibraryHint => 'aplica solo a esta biblioteca';
  @override
  String get settingsGroupAppHint => 'se aplica a todas las bibliotecas';
  @override
  String get settingsAreaGeneral => 'General';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Idioma, área de notificación, actualizaciones'
      : 'Idioma, actualizaciones';
  @override
  String get settingsAreaHelp => 'Ayuda e información';
  @override
  String get settingsHelpHint =>
      'Comandos, guía de Markdown, registro de cambios, diagnóstico';
  @override
  String get settingsAppearanceHint => 'Texto, libros, cómics';
  @override
  String get settingsSectionDiagnostics => 'Diagnóstico';
  @override
  String get settingsAreaJournal => 'Diario y calendario';
  @override
  String get settingsJournalHint => 'Entradas, eventos, recordatorios';
  @override
  String get settingsAreaIndex => 'Índice y búsqueda';
  @override
  String get settingsIndexHint => 'PDF y libros, reparación del índice';
  @override
  String get settingsSectionSearchMisses =>
      'Si la búsqueda no encuentra una nota';
  @override
  String get reindexSubtitle =>
      'Vuelve a leer las notas del disco. Prueba primero esto.';
  @override
  String get rebuildIndexSubtitle => 'Empieza de cero. Las notas no se tocan.';
  @override
  String get settingsAreaTransfer => 'Importar, convertir, exportar';
  @override
  String get settingsSectionImport => 'Importar';
  @override
  String get settingsSectionConvert => 'Convertir';
  @override
  String get settingsSectionCalendars => 'Calendarios';
  @override
  String get settingsScopeDevice => 'solo en este dispositivo';
  @override
  String get settingsScopeLibrary =>
      'para esta biblioteca, en todos los dispositivos';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Carpetas y rutas';
  @override
  String get settingsAreaTrashHistory => 'Papelera y cronología';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Necesita un teclado físico conectado';
  @override
  String get settingsSectionUpdates => 'Actualizaciones';
  @override
  String get autoUpdateTitle => 'Actualizaciones automáticas';
  @override
  String get autoUpdateSubtitle =>
      'Comprueba GitHub Releases al iniciar y cada 6 horas';
  @override
  String get checkForUpdatesTitle => 'Buscar actualizaciones';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version está disponible';
  @override
  String get updateUpToDate => 'Niman está actualizado';
  @override
  String get updateNoneFound => 'Aún no se ha encontrado ninguna versión nueva';
  @override
  String get updateCheckFailed => 'Error al buscar actualizaciones';
  @override
  String get updateInstallerStarted => 'Instalador iniciado';
  @override
  String updateDownloading(Object percent) => 'Descargando… $percent %';
  @override
  String get updateLater => 'Más tarde';
  @override
  String get updateInstallPermissionTitle =>
      'Permite instalar la actualización';
  @override
  String get updateInstallPermissionBody =>
      'Android lo pregunta una vez antes de que Niman pueda instalar sus '
      'actualizaciones. Activa «Permitir de esta fuente» para Niman y vuelve: '
      'la instalación continúa.';
  @override
  String get updateOpenSettings => 'Abrir ajustes';
  @override
  String get updateInstallerFailed => 'No se pudo abrir el instalador';
  @override
  String get updateInstallPermissionMissing =>
      'La actualización no se puede instalar hasta que Niman tenga '
      'permiso para instalar aplicaciones. El archivo descargado se '
      'conserva: «Descargar» lo instala sin volver a descargarlo.';
  @override
  String get updateReleasePage => 'Página de la versión';
  @override
  String get updateTestingBuild =>
      'Las versiones de prueba no se actualizan solas: instala la siguiente a '
      'mano.';
  @override
  String get updateFromAppStore => 'El App Store mantiene Niman actualizado.';
  @override
  String get updateFromReleasePage =>
      'En un ordenador, Niman no se actualiza solo: descarga la nueva '
      'versión de GitHub e instálala como instalaste esta.';
  @override
  String get settingsSpellCheckTitle => 'Comprobar ortografía';
  @override
  String get settingsSpellCheckSubtitle =>
      'Subraya las palabras mal escritas mientras escribes.';
  @override
  String get spellCheckDictionaryTitle => 'Diccionario';
  @override
  String get spellCheckDictionarySystem => 'Predeterminado del sistema';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Elegir diccionarios';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Elige cada idioma en el que está escrita esta biblioteca. Una '
      'palabra es correcta si la conoce algún diccionario elegido; sin '
      'elección, decide el idioma del sistema.';
  @override
  String get spellCheckNoDictionaries =>
      'No se encontraron diccionarios en este sistema.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Comprobar ortografía';
  @override
  String get spellCheckTitle => 'Ortografía';
  @override
  String get spellCheckEmpty => 'Sin errores de ortografía.';
  @override
  String get spellLanguageLabel => 'Idioma de la nota';
  @override
  String get spellLanguageAuto => 'Idiomas de la biblioteca';
  @override
  String get spellLanguageMissing =>
      'No hay diccionario para este idioma: la nota no se revisa.';
  @override
  String get spellCheckUnavailable =>
      'hunspell no está instalado en este sistema.';
  @override
  String get spellCheckNoSuggestions => 'Sin sugerencias';
  @override
  String spellCheckCount(int count) => '$count por revisar';
  @override
  String spellCheckLine(int line) => 'línea $line';
  @override
  String get addWordToDictionary => 'Añadir al diccionario';
  @override
  String get spellCheckIgnore => 'Ignorar';

  @override
  String indentWidthValue(int spaces) => '$spaces espacios';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Brillo';
  @override
  String get themeBrightnessSubtitle =>
      'Claro, oscuro o el que tenga el dispositivo';
  @override
  String get themeBrightnessSystem => 'Sistema';
  @override
  String get themeBrightnessDay => 'Claro';
  @override
  String get themeBrightnessNight => 'Oscuro';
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
  String get themeNewTitle => 'Tema nuevo';
  @override
  String get themeNewName => 'Nombre';
  @override
  String get themeNewStartFrom => 'Partir de';
  @override
  String get themeNewRandom => 'Colores aleatorios';
  @override
  String get themeNameTaken => 'Ya existe un tema con ese nombre';
  @override
  String themeDeleteBody(String name) =>
      '¿Eliminar «$name»? Sus colores se pierden para siempre.';
  @override
  String get themeDuplicate => 'Duplicar';
  @override
  String get themeMenuTooltip => 'Acciones del tema';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Editar';
  @override
  String get themeEditorTitle => 'Editar el tema';
  @override
  String get themeEditorChrome => 'Interfaz';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Listas de tareas (todo.txt)';
  @override
  String get themeEditorCalendar => 'Calendario';
  @override
  String get calendarNewEvent => 'Nuevo evento';
  @override
  String get calendarAdd => 'Añadir';
  @override
  String get calendarEndOptional => 'Fin opcional';
  @override
  String get calendarRemindMe => 'Recordármelo';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min antes';
  @override
  String get calendarLinePreview => 'La línea, como se escribirá';
  @override
  String get calendarAddEvent => 'Añadir evento';
  @override
  String get calendarOpenInFile => 'Abrir en calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Recordatorio a las $time';
  @override
  String get calendarEndsNever => 'No termina nunca';
  @override
  String calendarEndsOn(String date) => 'Termina el $date';
  @override
  String get calendarSkipAction => 'Omitir';
  @override
  String get calendarScopeEditTitle => 'Editar evento recurrente';
  @override
  String get calendarScopeDeleteTitle => 'Eliminar evento recurrente';
  @override
  String get calendarScopeThis => 'Este evento';
  @override
  String get calendarScopeFollowing => 'Este y los siguientes';
  @override
  String get calendarScopeAll => 'Todos los eventos';
  @override
  String get calendarEventDay => 'Día';
  @override
  String get journalCalendarTitle => 'Calendario';
  @override
  String get journalCalendarNewTabTitle =>
      'Abrir las entradas en una pestaña nueva';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Una entrada abierta desde el calendario tiene su propia pestaña '
      'en vez de ocupar la de la nota abierta. En el teléfono todas las '
      'notas siguen abiertas de todos modos.';
  @override
  String get journalEventTimesTitle => 'Horas de los eventos';
  @override
  String get journalEventTimesSubtitle =>
      'Como se escriben en el archivo, o como un reloj en tu zona';
  @override
  String get journalEventTimesWritten => 'Como se escriben';
  @override
  String get journalEventTimesClock => 'Reloj';
  @override
  String get themeEditorRolesHint =>
      'Cada color lleva el nombre que usa el archivo exportado';
  @override
  String get themeEditorDiscardTitle => 'Descartar los cambios';
  @override
  String get themeEditorDiscardBody =>
      'Los colores que has cambiado no se guardan';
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
  String themeFileFailed(String error) =>
      'No se ha podido mover el tema: $error';
  @override
  String get themeImport => 'Importar';
  @override
  String get themeImportInvalid => 'Ese archivo no es un tema de Niman';
  @override
  String themeImportVersion(int version) =>
      'Ese tema viene de un Niman más nuevo (versión $version)';
  @override
  String themeImportBadRole(String role) =>
      'El archivo no da ningún color para «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Tamaño del texto de la interfaz';
  @override
  String get uiTextScaleSubtitle =>
      'El árbol, las pestañas y los diálogos; encima de la '
      'configuración del sistema';
  @override
  String get noteTextScaleTitle => 'Tamaño del texto de las notas';
  @override
  String get noteTextScaleSubtitle =>
      'El editor y la vista previa, que siempre coinciden';
  @override
  String get sourceFontTitle => 'Tipografía del editor de código fuente';
  @override
  String get sourceFontSubtitle =>
      'La tipografía del panel de código fuente; la vista previa conserva la '
      'de la nota';
  @override
  String get sourceFontMonospace => 'Monoespaciada';
  @override
  String get sourceFontSansSerif => 'Sin serifa';
  @override
  String get sourceFontSerif => 'Con serifa';
  @override
  String get epubLookTitle => 'Aspecto de los libros';
  @override
  String get epubLookSubtitle =>
      'Tema, fuente y tamaño del texto de los libros EPUB, aparte de las notas';
  @override
  String get epubSameAsApp => 'Como la app';
  @override
  String get epubFontTitle => 'Fuente';
  @override
  String get epubFontSerif => 'Con serifa';
  @override
  String get epubFontSans => 'Sin serifa';
  @override
  String get epubFontMono => 'Monoespaciada';
  @override
  String get epubTextSizeTitle => 'Tamaño del texto';
  @override
  String get epubScopeThis => 'Este libro';
  @override
  String get epubScopeAll => 'Todos los libros';
  @override
  String get epubScopeThisHint =>
      'Lo que cambies aquí solo vale para este libro';
  @override
  String get epubScopeAllHint => 'Para los libros sin ajustes propios';
  @override
  String get epubUseSharedLook => 'Usar los valores de todos los libros';
  @override
  String get epubThemeForAll => 'Esta pestaña vale para todos los libros';
  @override
  String get epubTwoPagesTitle => 'Dos páginas en pantalla ancha';
  @override
  String get epubHyphenateTitle => 'Separación silábica';
  @override
  String get epubHyphenateMissing =>
      'No disponible para el idioma de este libro';
  @override
  String get epubIndentTitle => 'Sangría de la primera línea';
  @override
  String get epubWeightTitle => 'Grosor del texto';
  @override
  String get epubWeightOnlyLiterata => 'Solo con Literata';
  @override
  String get epubTabText => 'Texto';
  @override
  String get epubTabParagraphs => 'Párrafos';
  @override
  String get epubTabPage => 'Página';
  @override
  String get epubLetterSpacingTitle => 'Espacio entre letras';
  @override
  String get epubWordSpacingTitle => 'Espacio entre palabras';
  @override
  String get epubLineSpacingTitle => 'Interlineado';
  @override
  String get epubParagraphSpacingTitle => 'Espacio entre párrafos';
  @override
  String get epubMarginTitle => 'Márgenes';
  @override
  String get epubColumnAsNotes => 'Como las notas';
  @override
  String get epubJustifyTitle => 'Texto justificado';
  @override
  String get epubSpacingNone => 'Ninguno';
  @override
  String get epubResetTab => 'Restablecer esta pestaña';
  @override
  String get epubColumnFull => 'El texto ya llena la pantalla';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % del libro · capítulo $chapter de $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Capítulo ≈ $chapter · Libro ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Mostrar el progreso en el libro';
  @override
  String get epubProgressShowTime => 'Mostrar el tiempo restante';
  @override
  String get epubProgressShowChapter => 'Mostrar el progreso en el capítulo';
  @override
  String get epubMoreTooltip => 'Más para este libro';

  @override
  String get epubEditAction => 'Editar texto';

  @override
  String get epubEditFromHere => 'Editar desde aquí';

  @override
  String get epubEditPreviousChapter => 'Capítulo anterior';

  @override
  String get epubEditNextChapter => 'Capítulo siguiente';

  @override
  String get epubEditChecking => 'Comprobando si este libro se puede editar…';

  @override
  String get epubEditNeedsLibrary =>
      'Añade el libro a la biblioteca para editarlo.';

  @override
  String get epubEditProtected =>
      'Este libro está protegido (DRM): no se puede editar.';

  @override
  String get epubEditSigned =>
      'Este libro está firmado por su editorial: un cambio rompería la firma.';

  @override
  String get epubEditUnsupportedZip =>
      'El archivo de este libro está construido de una forma que no se puede '
      'reescribir con seguridad.';

  @override
  String get epubEditNotABook => 'Este archivo no es un libro EPUB.';

  @override
  String get epubEditUnreadable =>
      'No se pudo leer este libro para comprobarlo.';

  @override
  String epubEditLocked(String reason) => 'Solo lectura: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Este capítulo no se puede editar: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Sin cambios'
      : count == 1
      ? '1 párrafo modificado'
      : '$count párrafos modificados';

  @override
  String get epubEditDraftKept => 'Borrador guardado en este dispositivo';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 párrafo por guardar' : '$count párrafos por guardar';

  @override
  String get epubEditStripMerged =>
      'El libro cambió después de que escribieras estos cambios. Se aplicaron '
      'de nuevo donde el texto es el mismo.';

  @override
  String get epubEditContinue => 'Seguir editando';

  @override
  String get epubEditDiscard => 'Descartar';

  @override
  String get epubEditDiscardTitle => '¿Descartar los cambios?';

  @override
  String get epubEditDiscardBody =>
      'Los cambios de este libro que no se han guardado se perderán. No se '
      'puede deshacer.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 de tus párrafos no se pudo colocar en el libro modificado'
      : '$count de tus párrafos no se pudieron colocar en el libro modificado';

  @override
  String get epubEditShow => 'Mostrar';

  @override
  String get epubEditUnplacedTitle => 'Párrafos que no se pudieron colocar';

  @override
  String get epubEditUnplacedBody =>
      'El libro cambió después de que los escribieras. Se conservan aquí '
      'hasta que los pongas donde corresponde o los descartes.';

  @override
  String get epubEditCopy => 'Copiar';

  @override
  String get epubEditDismiss => 'Descartar';

  @override
  String get epubEditBookChanged =>
      'El libro cambió en el disco desde que se abrió. Se está leyendo de '
      'nuevo.';

  @override
  String get epubEditLoadFailed =>
      'No se pudo abrir este capítulo para editarlo.';

  @override
  String epubEditEditorLabel(String chapter) => 'Editando $chapter';

  @override
  String get epubEditLineBreak => 'Salto de línea en el párrafo';

  @override
  String get epubEditNewParagraph => 'Párrafo nuevo';

  @override
  String get epubEditLeaveTitle => '¿Salir con cambios sin guardar?';

  @override
  String get epubEditLeaveBody =>
      'Tus cambios aún no están guardados en el libro. Consérvalos como '
      'borrador en este dispositivo para seguir más tarde, o descártalos: no '
      'se puede deshacer.';

  @override
  String get epubEditLeaveKeep => 'Conservar borrador y salir';

  @override
  String get epubEditPreviousChange => 'Cambio anterior';

  @override
  String get epubEditNextChange => 'Cambio siguiente';

  @override
  String get epubEditNoChangeToShow =>
      'No hay nada que mostrar en el texto: los cambios que quedan son '
      'párrafos que quitaste.';

  @override
  String get epubEditReadTooltip =>
      'Volver a la lectura. Tus cambios se quedan como borrador en este '
      'dispositivo.';

  @override
  String get epubEditSaveTooltip =>
      'Revisa los cambios y luego guárdalos en el libro';

  @override
  String get epubEditCancelTooltip =>
      'Salir del editor. Si hay cambios, tú decides qué se hace con ellos.';

  @override
  String get epubReplaceTitle => 'Reemplazar en el libro';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 resultado' : '$hits resultados'} en '
      '${chapters == 1 ? '1 capítulo' : '$chapters capítulos'}';

  @override
  String epubReplaceChosen(int count) =>
      count == 1 ? '1 elegido' : '$count elegidos';

  @override
  String get epubReplaceChooseAll => 'Elegir todos los resultados';

  @override
  String get epubReplaceScope =>
      'Se busca en títulos, párrafos, elementos de lista, citas y notas al '
      'pie; no en tablas ni código.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Reemplazar el elegido' : 'Reemplazar los $count elegidos';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” pasa a ser “$after”';

  @override
  String epubReplaceDone(int count) => 'Reemplazados: $count.';

  @override
  String epubReplaceLeft(int count) => 'No reemplazados: $count';

  @override
  String get epubReplaceWhyLocked => 'en texto que no se puede editar';

  @override
  String get epubReplaceWhyChanged => 'el texto ha cambiado mientras tanto';

  @override
  String get epubReplaceWhyEmpties => 'no quedaría nada del párrafo';

  @override
  String get epubReplaceWhyLink => 'un enlace se quedaría sin texto';

  @override
  String get epubReplaceWhyUnwritable =>
      'las palabras no se pueden escribir ahí';

  @override
  String get epubReplaceWhyUnopened => 'no se pudo abrir el capítulo';

  @override
  String get epubLockBytes =>
      'su texto no se puede volver a escribir byte a byte';

  @override
  String get epubLockNotXml => 'el capítulo no está bien formado';

  @override
  String get epubLockNoBody => 'el capítulo no tiene cuerpo';

  @override
  String get epubLockNotTraced => 'no se encontró su lugar en el libro';

  @override
  String get epubLockSeveralElements =>
      'está formado por varios elementos del libro';

  @override
  String get epubLockMergedCells => 'una tabla con celdas combinadas';

  @override
  String get epubLockNestedTable => 'una tabla dentro de una tabla';

  @override
  String get epubLockUnevenRows =>
      'una tabla cuyas filas tienen distinto número de celdas';

  @override
  String get epubLockSvg => 'un dibujo vectorial';

  @override
  String get epubLockFormula => 'una fórmula';

  @override
  String get epubLockForeign =>
      'contiene un elemento que el texto no puede conservar';

  @override
  String get epubLockMissingPicture => 'una imagen que el libro no tiene';

  @override
  String get epubLockCode => 'código';

  @override
  String get epubLockTerm => 'un término de una lista de definiciones';

  @override
  String get epubLockCallout => 'un recuadro destacado o un diagrama';

  @override
  String get epubLockTextAfterList => 'palabras después de una lista anidada';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'un bloque HTML';

  @override
  String get epubLockLinkDefinition => 'una definición de enlace';

  @override
  String get epubLockColumns => 'columnas';

  @override
  String get epubLockAppBlock => 'un bloque que un libro no puede contener';

  @override
  String get epubLockContents => 'el índice del libro';

  @override
  String epubFailNotStorable(String what) =>
      'Un libro no puede guardar esto: $what.';

  @override
  String get epubFailNoteAdded =>
      'No se puede añadir una nota al pie: las notas al pie de un capítulo '
      'son las del libro.';

  @override
  String get epubFailNoteStillCited =>
      'Se quitó el texto de una nota al pie mientras el capítulo aún la cita.';

  @override
  String get epubFailDanglingNote =>
      'Hay una referencia a una nota al pie que no existe.';

  @override
  String get epubFailTableColumns =>
      'No se pueden añadir ni quitar columnas de una tabla.';

  @override
  String get epubFailTableAlignment =>
      'No se puede dar una alineación a las columnas de una tabla.';

  @override
  String get epubFailTaskBox =>
      'No se puede añadir ni quitar una casilla de un elemento de lista.';

  @override
  String get epubFailKindChange =>
      'Un bloque no se puede convertir en este tipo de bloque.';

  @override
  String get epubFailNoPlace => 'No hay lugar en el capítulo para este bloque.';

  @override
  String get epubFailFormatting =>
      'No se puede cambiar el formato de este párrafo.';

  @override
  String get epubFailRunsMerge =>
      'Al quitarlo, el texto de ambos lados quedaría unido en un solo párrafo.';

  @override
  String get epubFailItemShape =>
      'Un elemento de lista o una nota al pie solo puede contener un bloque.';

  @override
  String get epubFailEmptyChapter => 'El capítulo se quedaría sin texto.';

  @override
  String get epubFailUnreadable =>
      'No se pudo leer con seguridad un bloque del libro.';

  @override
  String get epubFailMismatch =>
      'El capítulo no se leería de vuelta tal como se escribió.';

  @override
  String get epubFailMalformed => 'El capítulo no estaría bien formado.';

  @override
  String get epubEditElsewhere => 'Este libro se está editando en otro lugar.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 párrafo modificado en “$book”'
      : '$count párrafos modificados en “$book”';

  @override
  String get epubReviewWorking => 'Leyendo tus cambios…';

  @override
  String get epubReviewKindChanged => 'Modificado';

  @override
  String get epubReviewKindReformatted => 'Formato modificado';

  @override
  String get epubReviewKindAdded => 'Añadido';

  @override
  String get epubReviewKindRemoved => 'Eliminado';

  @override
  String get epubReviewKindMoved => 'Movido';

  @override
  String get epubReviewBefore => 'Antes';

  @override
  String get epubReviewAfter => 'Después';

  @override
  String get epubReviewUndo => 'Deshacer este cambio';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? 'Se actualiza 1 marca de tus notas'
      : 'Se actualizan $count marcas de tus notas';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 marca se queda en su nota, sin lugar en el libro'
      : '$count marcas se quedan en sus notas, sin lugar en el libro';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 resaltado sigue al texto'
      : '$count resaltados siguen al texto';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 anotación sigue al texto'
      : '$count anotaciones siguen al texto';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 marcador sigue al texto'
      : '$count marcadores siguen al texto';

  @override
  String epubReviewLinks(int count) => count == 1
      ? 'Se actualiza 1 enlace a este libro'
      : 'Se actualizan $count enlaces a este libro';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 pasaje ya no tiene lugar en el libro. Su resaltado se queda en la '
            'nota.'
      : '$count pasajes ya no tienen lugar en el libro. Sus resaltados se '
            'quedan en las notas.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 cita que cambiaste en tus notas se deja tal como está.'
      : '$count citas que cambiaste en tus notas se dejan tal como están.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? 'No se pudo leer 1 nota. Se vuelve a intentar al guardar.'
      : 'No se pudieron leer $count notas. Se vuelve a intentar al guardar.';

  @override
  String get epubReviewTrash =>
      'El libro tal como era va a la papelera, desde donde puedes restaurarlo.';

  @override
  String epubReviewSyncSize(String size) =>
      'La sincronización volverá a enviar el archivo entero ($size).';

  @override
  String get epubReviewNoTrash =>
      'La papelera está desactivada: no habrá forma de volver al libro tal '
      'como era.';

  @override
  String get epubReviewNoTrashConfirm => 'Guardar sin vuelta atrás';

  @override
  String get epubReviewCannot => 'Este párrafo no se puede escribir';

  @override
  String get epubReviewGoTo => 'Ir al párrafo';

  @override
  String get epubReviewSave => 'Guardar en el libro';

  @override
  String get epubReviewDiscardAll => 'Descartar todo';

  @override
  String get epubReviewKeepWriting => 'Seguir escribiendo';

  @override
  String get epubCoverMenu => 'Establecer portada…';

  @override
  String get epubCoverTitle => 'Establecer portada';

  @override
  String get epubCoverCurrent => 'Portada actual';

  @override
  String get epubCoverNew => 'Portada nueva';

  @override
  String get epubCoverChoose => 'Elegir una imagen…';

  @override
  String get epubCoverFromLibrary => 'De la biblioteca…';

  @override
  String get epubCoverPaste => 'Pegar una imagen';

  @override
  String get epubCoverLink => 'Dirección de una imagen';

  @override
  String get epubCoverClipboardEmpty =>
      'No hay ninguna imagen en el portapapeles.';

  @override
  String get epubCoverNotAPicture =>
      'Esto no es una imagen que Niman pueda leer.';

  @override
  String get epubCoverTooLarge => 'Esta imagen es demasiado grande.';

  @override
  String get epubRewriteUnsaved =>
      'Este libro se está editando o tiene cambios sin guardar. Guárdalos o '
      'descártalos y vuelve a intentarlo.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Mientras tanto, el libro cambió en el disco y no se escribió nada. '
      'Inténtalo de nuevo.';

  @override
  String get epubCoverSet => 'Portada establecida.';

  @override
  String get epubCoverSetTrash =>
      'Portada establecida. El libro tal como era está en la papelera.';

  @override
  String get epubDetailsMenu => 'Editar detalles…';

  @override
  String get epubDetailsTitle => 'Editar detalles';

  @override
  String get epubDetailsTitleMissing => 'Un libro necesita un título.';

  @override
  String get epubDetailsAddAuthor => 'Añadir autor';

  @override
  String get epubDetailsSortedAs => 'Ordenado como';

  @override
  String get epubDetailsNumber => 'Número';

  @override
  String get epubDetailsNumberWrong =>
      'Escribe un número, por ejemplo 3 o 2.5.';

  @override
  String get epubDetailsYear => 'Año';

  @override
  String get epubDetailsYearWrong =>
      'Escribe el año en cifras, por ejemplo 1923.';

  @override
  String get epubDetailsPublisher => 'Editorial';

  @override
  String get epubDetailsLanguageWrong =>
      'Escribe un código de idioma, por ejemplo es, en o pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identificador: $id';

  @override
  String get epubDetailsSubjects => 'Temas';

  @override
  String get epubDetailsAddSubject => 'Añadir un tema';

  @override
  String get epubDetailsDescriptionNote =>
      'Esta descripción tiene formato, que se pierde si la cambias.';

  @override
  String get epubDetailsSavedTrash =>
      'Guardado en el libro. El libro tal como era está en la papelera.';

  @override
  String get epubContentsDamaged =>
      'El índice de este libro está en un archivo con errores y no se puede '
      'editar.';

  @override
  String get epubContentsEdit => 'Editar el índice';

  @override
  String get epubContentsNone => 'Este libro no tiene índice.';

  @override
  String get epubContentsAddHere => 'Añadir una entrada aquí';

  @override
  String get epubContentsFind => 'Buscar los encabezados en el texto';

  @override
  String get epubContentsNoHeadings =>
      'El texto no tiene encabezados que no estén ya en el índice.';

  @override
  String get epubContentsNote =>
      'Quitar una entrada no quita el capítulo: el texto, los resaltados y '
      'los enlaces se quedan donde están.';

  @override
  String get epubContentsNotShown =>
      'No se muestra al leer: no tiene título o no abre nada.';

  @override
  String get epubContentsFromText => 'Del texto';

  @override
  String get epubContentsDiffers =>
      'Este libro tiene dos índices, para lectores nuevos y para antiguos, y '
      'no dicen lo mismo. Una vez guardados, sí.';

  @override
  String get epubContentsOnlyStart =>
      'En este capítulo no se puede marcar nada, así que la entrada se abre '
      'en su comienzo.';

  @override
  String get epubContentsEmpty => 'Un índice necesita al menos una entrada.';

  @override
  String epubContentsLevel(int level) => 'Nivel $level';

  @override
  String get shelfDescriptionMore => 'Mostrar más';

  @override
  String get shelfDescriptionLess => 'Mostrar menos';

  @override
  String get epubReviewUnplacedNote => 'Sin colocar: se queda en tu borrador';

  @override
  String get epubReviewEmpty => 'No hay nada que guardar.';

  @override
  String get epubReviewBroken => 'No se pudieron revisar los cambios.';

  @override
  String get epubReviewBrokenChanged =>
      'El libro cambió en el disco. Vuelve al editor: el libro se leerá de '
      'nuevo.';

  @override
  String get epubSaving => 'Guardando…';

  @override
  String get epubSaved => 'Guardado en el libro.';

  @override
  String get epubSaveChanged =>
      'El libro cambió en el disco mientras escribías. Tus cambios se '
      'aplicaron a su texto nuevo: revísalos y guarda de nuevo.';

  @override
  String get epubSaveUnverified =>
      'El libro nuevo no coincidía con el anterior, así que no se cambió nada.';

  @override
  String get epubSaveRefused =>
      'Este libro ya no se puede editar, así que no se cambió nada.';

  @override
  String get epubSaveUnwritable =>
      'No se pudo escribir el libro: no hay espacio o permiso. No se cambió '
      'nada.';

  @override
  String get epubSaveStale =>
      'El texto cambió mientras se comprobaban los cambios. Revísalos y '
      'guarda de nuevo.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'El libro está guardado, pero no se pudo actualizar 1 nota.'
      : 'El libro está guardado, pero no se pudieron actualizar $count notas.';

  @override
  String get epubSaveTryAgain => 'Reintentar';

  @override
  String get epubSaveUnexpected =>
      'No se pudo guardar el libro. No se cambió nada; los detalles están en '
      'el registro.';

  @override
  String get epubShowControlsHint => 'Mostrar los controles';
  @override
  String get epubStatusClockTitle => 'Hora a pantalla completa';
  @override
  String get epubStatusBatteryTitle => 'Batería a pantalla completa';
  @override
  String get epubStatusSubtitle => 'Mientras lees un libro a pantalla completa';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Leer en voz alta';
  @override
  String get readAloudFromHere => 'Leer en voz alta desde aquí';
  @override
  String get readAloudStop => 'Detener la lectura';
  @override
  String get readAloudPrevious => 'Párrafo anterior';
  @override
  String get readAloudNext => 'Párrafo siguiente';
  @override
  String get readAloudPause => 'Pausa';
  @override
  String get readAloudResume => 'Reanudar';
  @override
  String readAloudSpeed(String speed) => 'Velocidad $speed';
  @override
  String get readAloudSpeedTitle => 'Velocidad';
  @override
  String get readAloudVoice => 'Voz';
  @override
  String get readAloudVoiceTitle => 'Voz y velocidad';
  @override
  String readAloudVoiceNumber(int n) => 'Voz $n';
  @override
  String get readAloudDefault => 'Voz predeterminada';
  @override
  String get readAloudLanguage => 'Idioma';
  @override
  String get readAloudFromBook => 'del libro';
  @override
  String get readAloudOnDevice => 'en el dispositivo';
  @override
  String get readAloudNeedsNetwork => 'necesita la red';
  @override
  String readAloudListen(String voice) => 'Escuchar $voice';
  @override
  String get readAloudSettings => 'Ajustes de texto a voz';
  @override
  String get readAloudBackToVoice => 'Volver a la voz';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · párrafo $paragraph de $paragraphs';
  @override
  String get readAloudPaused => 'En pausa';
  @override
  String get readAloudDeviceVoice => 'voz del dispositivo';
  @override
  String readAloudNoVoiceTitle(String language) => 'No hay voz en $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Este libro está en $language, pero el dispositivo no tiene una voz para '
      'ese idioma. Puedes instalar una en los ajustes de texto a voz del '
      'sistema o leerlo con la voz predeterminada.';
  @override
  String get readAloudUseDefault => 'Usar la voz predeterminada';
  @override
  String get readAloudInstallVoice => 'Instalar una voz';
  @override
  String get readAloudSample => 'Así lee esta voz.';
  @override
  String get readAloudChannel => 'Lectura en voz alta';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formato del enlace';
  @override
  String get linkTypeSubtitle => 'Lo que inserta el botón de enlace del editor';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Actualizar los enlaces al renombrar o mover';
  @override
  String get linkUpdateSubtitle =>
      'Qué ocurre con los enlaces que apuntan a una nota o carpeta renombrada '
      'o movida';
  @override
  String get linkUpdateAutomatic => 'Automáticamente';
  @override
  String get linkUpdateAsk => 'Preguntar cada vez';
  @override
  String get linkUpdateNever => 'Nunca';
  @override
  String get linkUpdateAskTitle => '¿Actualizar los enlaces?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notas que enlazan a lo que se movió: $notes. ¿Actualizar sus enlaces?';
  @override
  String get linkUpdateConfirm => 'Actualizar';
  @override
  String get linkUpdateKeep => 'Dejar como están';
  @override
  String get newItemLocationTitle => 'Las notas y carpetas nuevas van a';
  @override
  String get newItemLocationRoot => 'Raíz de la biblioteca';
  @override
  String get newItemLocationOpenNote => 'Carpeta de la nota abierta';
  @override
  String get indentWidthTitle => 'Anchura de sangría';
  @override
  String get indentWidthSubtitle =>
      'Espacios añadidos por nivel de sangría en el editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Idioma';
  @override
  String get languageSubtitle => 'El idioma de los propios textos de la app';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get weekStartTitle => 'Primer día de la semana';
  @override
  String get weekStartSubtitle =>
      'Dónde empiezan la semana los calendarios. El del sistema por defecto; '
      'un día elegido aquí vale en cada dispositivo de la biblioteca.';
  @override
  String get weekStartSystem => 'Sistema';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Añadir un elemento';
  @override
  String get listAddTooltip => 'Añadir un elemento';
  @override
  String get listEmpty => 'Aún no hay elementos';
  @override
  String get listDragHandleLabel => 'Reordenar el elemento';
  @override
  String get shoppingListName => 'Lista de la compra';
  @override
  String get checklistName => 'Lista de verificación';
  @override
  String get shoppingQuantityLabel => 'Cantidad';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Aún no hay grabaciones';
  @override
  String get audioRecord => 'Grabar';
  @override
  String get audioStop => 'Detener';
  @override
  String get audioPlay => 'Reproducir';
  @override
  String get audioDelete => 'Eliminar la grabación';
  @override
  String get audioImport => 'Importar un archivo de audio';
  @override
  String get audioRecording => 'Grabando…';
  @override
  String get audioPermissionDenied =>
      'Permiso del micrófono denegado — hace falta para grabar.';
  @override
  String get newAudioNoteTitle => 'Nueva nota de voz';
  @override
  String get newAudioNoteDefault => 'Mi grabación';
  @override
  String get showAudioTooltip => 'Mostrar las grabaciones';
  @override
  String get audioMessageHint => 'Escribe una nota…';
  @override
  String get audioSend => 'Enviar';
  @override
  String get audioRename => 'Renombrar la grabación';
  @override
  String get audioDescriptionHint => 'Describe esta grabación…';
  @override
  String get audioEditDescription => 'Editar la descripción';
  @override
  String get audioCopyDescription => 'Copiar la descripción';
  @override
  String get audioDescriptionCopied => 'Descripción copiada';
  @override
  String get audioDeleteNote => 'Eliminar la nota';
  @override
  String get audioEditNote => 'Editar la nota';
  @override
  String get audioPause => 'Pausa';
  @override
  String get audioSpeed => 'Velocidad de reproducción';
  @override
  String get audioEditTitle => 'Editar título';
  @override
  String get audioTitleHint => 'Título de esta grabación…';
  @override
  String audioUntitled(int n) => 'Grabación $n';
  @override
  String get audioMoreActions => 'Más acciones';
  @override
  String get audioDiscardRecording => 'Descartar grabación';
  @override
  String get audioPauseRecording => 'Pausar grabación';
  @override
  String get audioResumeRecording => 'Reanudar grabación';
  @override
  String get audioRecordingPaused => 'En pausa';
  @override
  String get audioSavingRecording => 'Guardando…';

  @override
  String get audioSlideUpToLock => 'Desliza hacia arriba para bloquear';
  @override
  String get audioPlayFailed => 'No se pudo reproducir el audio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Nota rápida';
  @override
  String get trayOpen => 'Abrir Niman';
  @override
  String get trayQuit => 'Salir';
  @override
  String get closeToTrayTitle => 'Cerrar al área de notificación';
  @override
  String get closeToTraySubtitle =>
      'La × de la ventana oculta Niman y lo deja en marcha, así los '
      'recordatorios siguen llegando. Se sale desde el menú del icono.';
  @override
  String get shortcutNewTodo => 'Nueva tarea';
  @override
  String get shortcutNewNote => 'Nueva nota';
  @override
  String get shortcutNewList => 'Nueva lista';
  @override
  String get shortcutNewAudio => 'Nueva nota de voz';
  @override
  String get shortcutToggleSidebar => 'Mostrar u ocultar el árbol de archivos';
  @override
  String get shortcutCloseTab => 'Cerrar la nota actual';
  @override
  String get shortcutReopenTab => 'Reabrir la pestaña cerrada';
  @override
  String get shortcutNextTab => 'Siguiente nota abierta';
  @override
  String get shortcutPreviousTab => 'Nota abierta anterior';
  @override
  String get shortcutNoteBack => 'Atrás';
  @override
  String get shortcutNoteForward => 'Adelante';
  @override
  String get shortcutEditorSection => 'En el editor';
  @override
  String get shortcutFormatSection => 'Formato';
  @override
  String get shortcutCursorSection => 'Cursor y selección';
  @override
  String get cursorWordLeft => 'Palabra a la izquierda';
  @override
  String get cursorWordRight => 'Palabra a la derecha';
  @override
  String get cursorRowStart => 'Inicio de la fila';
  @override
  String get cursorRowEnd => 'Fin de la fila';
  @override
  String get cursorLineStart => 'Inicio de la línea';
  @override
  String get cursorLineEnd => 'Fin de la línea';
  @override
  String get cursorNoteStart => 'Inicio de la nota';
  @override
  String get cursorNoteEnd => 'Fin de la nota';
  @override
  String get cursorParagraphUp => 'Párrafo anterior';
  @override
  String get cursorParagraphDown => 'Párrafo siguiente';
  @override
  String get cursorPageUp => 'Página arriba';
  @override
  String get cursorPageDown => 'Página abajo';
  @override
  String get cursorDeleteWordBefore => 'Borrar la palabra anterior';
  @override
  String get cursorDeleteWordAfter => 'Borrar la palabra siguiente';
  @override
  String get cursorDeleteToLineStart => 'Borrar hasta el inicio de la línea';
  @override
  String get cursorDeleteToLineEnd => 'Borrar hasta el fin de la línea';
  @override
  String cursorSelect(String what) => 'Seleccionar: $what';
  @override
  String get shortcutFind => 'Buscar';
  @override
  String get shortcutReplace => 'Buscar y reemplazar';
  @override
  String get shortcutSavingNote =>
      'Los cambios se guardan automáticamente: no hay un atajo para '
      'guardar.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Cargando…';
  @override
  String get noteStatusSaving => 'Guardando…';
  @override
  String get noteStatusUnsaved => 'Sin guardar';
  @override
  String get noteStatusSaved => 'Guardado';
  @override
  String get noteStatusError => 'Error';
  @override
  String get noteStatusSaveFailed => 'No guardada · reintentar';
  @override
  String get noteSaveFailedSnack =>
      'No se pudo guardar la nota. Niman lo intentará de nuevo.';
  @override
  String get noteStatusGone => 'No está en el disco · guardar de nuevo';
  @override
  String get noteGoneSnack =>
      'Esta nota ya no está en el disco. Su texto se conserva aquí: '
      'toca el estado para guardarla de nuevo.';
  @override
  String noteHeldSaveFailed(String name) =>
      'No se pudo guardar «$name». Su texto se conserva en memoria.';
  @override
  String get noteChangedOnDisk =>
      'Otro programa cambió esta nota. Esa versión se guardó en el historial.';
  @override
  String get noteNotText =>
      'Este archivo no es una nota de texto, así que '
      'Niman no puede mostrarlo aquí.';
  @override
  String get noteReadAsWindows1252 =>
      'Este archivo no es UTF-8, así que se ha leído como Windows-1252. Al '
      'guardarlo se escribirá como UTF-8.';
  @override
  String get noteLoadFailed => 'No se pudo abrir esta nota.';
  @override
  String get noteLoadMissing =>
      'El archivo de esta nota ya no está en el disco.';
  @override
  String get noteLoadDenied => 'Niman no tiene permiso para leer esta nota.';
  @override
  String get noteLoadLocked =>
      'Otro programa está usando esta nota. Inténtalo de nuevo en un momento.';
  @override
  String wordCount(int count) => count == 1 ? '1 palabra' : '$count palabras';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Objetivo de palabras: $count / $goal';
  @override
  String get outlineTooltip => 'Esquema';
  @override
  String get outlineNoHeadings => 'Sin títulos';
  @override
  String get outlineNoTitle => '(sin título)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Negrita';
  @override
  String get toolbarItalic => 'Cursiva';
  @override
  String get toolbarStrikethrough => 'Tachado';

  @override
  String get toolbarHighlight => 'Resaltado';
  @override
  String get toolbarSuperscript => 'Superíndice';
  @override
  String get toolbarUnderline => 'Subrayado';
  @override
  String get toolbarLink => 'Enlace';
  @override
  String get toolbarCode => 'Bloque de código';
  @override
  String get toolbarImage => 'Insertar imagen';
  @override
  String get toolbarTable => 'Tabla';

  @override
  String get toolbarColumns => 'Columnas';

  @override
  String get columnsLeft => 'Columna izquierda';

  @override
  String get columnsRight => 'Columna derecha';
  @override
  String get tableRow => 'Fila';
  @override
  String get tableColumn => 'Columna';
  @override
  String get tableAddRowAbove => 'Insertar fila encima';
  @override
  String get tableAddRowBelow => 'Insertar fila debajo';
  @override
  String get tableMoveRowUp => 'Subir fila';
  @override
  String get tableMoveRowDown => 'Bajar fila';
  @override
  String get tableDuplicateRow => 'Duplicar fila';
  @override
  String get tableDeleteRow => 'Eliminar fila';
  @override
  String get tableAddColumnLeft => 'Insertar columna a la izquierda';
  @override
  String get tableAddColumnRight => 'Insertar columna a la derecha';
  @override
  String get tableMoveColumnLeft => 'Mover columna a la izquierda';
  @override
  String get tableMoveColumnRight => 'Mover columna a la derecha';
  @override
  String get tableAlignLeft => 'Alinear a la izquierda';
  @override
  String get tableAlignCenter => 'Centrar';
  @override
  String get tableAlignRight => 'Alinear a la derecha';
  @override
  String get tableDuplicateColumn => 'Duplicar columna';
  @override
  String get tableDeleteColumn => 'Eliminar columna';
  @override
  String get tableSortAscending => 'Ordenar por columna (A → Z)';
  @override
  String get tableSortDescending => 'Ordenar por columna (Z → A)';
  @override
  String get tableAddRow => 'Añadir fila';
  @override
  String get tableAddColumn => 'Añadir columna';
  @override
  String get cheatsheetTitle => 'Guía rápida de Markdown';
  @override
  String get cheatsheetCopy => 'Copiar';
  @override
  String get cheatsheetCopied => 'Copiado';
  @override
  String get copyCode => 'Copiar el código';
  @override
  String get codeCopied => 'Código copiado';
  @override
  String get cheatsheetInsert => 'Insertar en la nota';
  @override
  String get cheatHeadings => 'Encabezados';
  @override
  String get cheatEmphasis => 'Negrita, cursiva, tachado';
  @override
  String get cheatHtmlFormats => 'Subrayado, superíndice, subíndice';
  @override
  String get cheatLists => 'Listas';
  @override
  String get cheatChecklists => 'Listas de verificación';
  @override
  String get cheatQuotes => 'Citas';

  @override
  String get cheatCallouts => 'Destacados';
  @override
  String get cheatLinks => 'Enlaces';
  @override
  String get cheatWikilinks => 'Enlaces a notas';
  @override
  String get cheatEmbeds => 'Imágenes e incrustaciones';
  @override
  String get cheatTags => 'Etiquetas';
  @override
  String get cheatInlineCode => 'Código en una frase';
  @override
  String get cheatCodeBlocks => 'Bloques de código';
  @override
  String get cheatMath => 'Matemáticas';
  @override
  String get cheatTables => 'Tablas';

  @override
  String get cheatColumns => 'Columnas';
  @override
  String get cheatFootnotes => 'Notas al pie';
  @override
  String get cheatRule => 'Línea horizontal';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadatos EPUB';
  @override
  String get cheatTemplates => 'Marcadores de plantillas';
  @override
  String get menuAddLink => 'Añadir enlace';
  @override
  String get menuAddExternalLink => 'Añadir enlace externo';
  @override
  String get menuOpenLink => 'Abrir enlace';
  @override
  String get menuCopyLink => 'Copiar enlace';
  @override
  String get menuFormat => 'Formato';
  @override
  String get menuParagraph => 'Párrafo';
  @override
  String get menuInsert => 'Insertar';
  @override
  String get menuBody => 'Texto normal';
  @override
  String get formatSubscript => 'Subíndice';
  @override
  String get formatInlineCode => 'Código';
  @override
  String get insertFootnote => 'Nota al pie';
  @override
  String get insertCallout => 'Recuadro destacado';
  @override
  String get insertRule => 'Línea horizontal';
  @override
  String get insertCodeBlock => 'Bloque de código';
  @override
  String get insertMathBlock => 'Bloque matemático';
  @override
  String get menuHeadingWord => 'Encabezado';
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
  String get toolbarIndent => 'Aumentar sangría';
  @override
  String get toolbarOutdent => 'Reducir sangría';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Herramientas';
  @override
  String get formatPanelOpen => 'Panel de formato';
  @override
  String get toolbarInlineMath => 'Fórmula en línea';
  @override
  String get toolbarEmbedNote => 'Incrustar una nota';
  @override
  String get formatPanelBack => 'Volver al teclado';
  @override
  String get formatPanelBody => 'Texto';
  @override
  String get formatPanelImage => 'Imagen';
  @override
  String get formatPanelNoImage =>
      'Fuera de una biblioteca no hay dónde copiar la imagen';
  @override
  String get editorToolsTitle => 'Herramientas del editor';
  @override
  String get toolCountListTitle => 'Contar una lista';
  @override
  String get toolCountListSubtitle =>
      'Suma lo que enumeran las filas, como lista de verificación';
  @override
  String get toolCountListNeedsList =>
      'Esta nota no tiene ninguna lista que contar';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Leer cada fila como';
  @override
  String get tallyCutDash => 'Nombre - valores';
  @override
  String get tallyCutColon => 'Nombre: valores';
  @override
  String get tallyCutCommas => 'Valores separados por comas';
  @override
  String get tallyCutWhole => 'Toda la fila, como un solo valor';
  @override
  String get tallySortLabel => 'Orden';
  @override
  String get tallySortCount => 'Primero los más frecuentes';
  @override
  String get tallySortAlphabetical => 'Alfabético';
  @override
  String get tallySortFirstSeen => 'Según la lista';
  @override
  String get tallyInsert => 'Insertar';
  @override
  String get tallyUpdate => 'Actualizar';
  @override
  String get tallyNothingToCount => 'Aquí no hay nada que contar';
  @override
  String get headingDialogTitle => 'Nivel del título';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Barra de herramientas del editor';
  @override
  String get toolbarSettingsHint =>
      'Arrastra para reordenar; el ojo muestra u oculta un botón.';
  @override
  String get toolbarShowButton => 'Mostrar';
  @override
  String get toolbarHideButton => 'Ocultar';
  @override
  String get toolbarResetOrder => 'Restaurar los predeterminados';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Mostrar vista previa';
  @override
  String get showEditorTooltip => 'Mostrar editor';
  @override
  String get noteModeEdit => 'Editar';
  @override
  String get noteModeRead => 'Leer';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Buscar en las notas';
  @override
  String get searchModeWords => 'Palabras';
  @override
  String get searchModeContains => 'Contiene';
  @override
  String get searchEmptyHint =>
      'Escribe para buscar en la biblioteca. Añade filtros como #etiqueta, '
      'in:carpeta o status:draft; el botón ? muestra la sintaxis';
  @override
  String get searchTooShortHint => 'Escribe al menos 2 caracteres';
  @override
  String get searchBooksTitle => 'Buscar dentro de PDF y libros';
  @override
  String get searchBooksSubtitle =>
      'Lee en segundo plano el texto de los PDF y EPUB de la '
      'biblioteca para que la búsqueda pueda encontrarlo. Tarda de '
      'minutos a horas, y las palabras se guardan en un archivo solo '
      'en este dispositivo.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Libros leídos: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'No se pudieron leer: $count';
  @override
  String get searchBooksNone => 'No hay PDF ni EPUB en la biblioteca';
  @override
  String get searchNoMatches => 'Sin coincidencias';
  @override
  String get searchLoadMore => 'Mostrar más';
  @override
  String get searchFiltersTooltip => 'Filtros';
  @override
  String get searchFilterTag => 'Etiqueta';
  @override
  String get searchFilterFolder => 'Carpeta';
  @override
  String get searchFilterModifiedSince => 'Modificada desde';
  @override
  String get searchFilterModifiedBefore => 'Modificada antes de';
  @override
  String get searchFilterCreatedSince => 'Creada desde';
  @override
  String get searchFilterCreatedBefore => 'Creada antes de';
  @override
  String get searchFilterHasLinks => 'Tiene enlaces';
  @override
  String get searchFilterHasTasks => 'Tiene tareas pendientes';
  @override
  String get searchFilterType => 'Tipo de nota';
  @override
  String get searchFilterLinksTo => 'Enlaza a';
  @override
  String get searchOrderRelevance => 'Relevancia';
  @override
  String get searchHelpTitle => 'Sintaxis de búsqueda';
  @override
  String get searchHelpWords =>
      'Las dos palabras; la última también como inicio de palabra';
  @override
  String get searchHelpPhrase => 'La frase exacta';
  @override
  String get searchHelpNot => 'Sin la palabra';
  @override
  String get searchHelpOr => 'Una u otra (OR en mayúsculas)';
  @override
  String get searchHelpTag => 'Tiene la etiqueta';
  @override
  String get searchHelpField =>
      'Campo del frontmatter (también vale status = draft)';
  @override
  String get searchHelpFolder => 'Dentro de la carpeta';
  @override
  String get searchHelpDates =>
      'Modificada o creada: un año, un mes o un día, con > < >= <=';
  @override
  String get searchHelpCompare =>
      'notas por el número o la fecha de una propiedad, también 18..30';
  @override
  String get searchHelpSort =>
      'en el orden de una propiedad; con el menos, primero los mayores';
  @override
  String get searchHelpLinks => 'Tiene un enlace a otra nota';
  @override
  String get searchHelpType => 'Notas de ese tipo';
  @override
  String get searchHelpLinksTo => 'Notas que enlazan a la nota';
  @override
  String get searchHelpNotes =>
      'OR une dos palabras o dos filtros; entre una palabra y un filtro es '
      'solo la palabra OR.';
  @override
  String get searchInFolderAction => 'Buscar en esta carpeta';
  @override
  String get searchRecentTitle => 'Búsquedas recientes';
  @override
  String get searchSavedTitle => 'Búsquedas guardadas';
  @override
  String get searchRemoveRecent => 'Quitar de las búsquedas recientes';
  @override
  String get searchSaveQuery => 'Guardar esta búsqueda';
  @override
  String get searchUnsaveQuery => 'Quitar de las búsquedas guardadas';
  @override
  String get searchSavedMoveToTop => 'Mover al principio';
  @override
  String get searchStop => 'Detener';
  @override
  String searchScanning(int scanned, int total) =>
      'Buscando… $scanned de $total notas';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Mostrando los primeros $shown de $total';
  @override
  String searchTasksAndEvents(int count) => 'Tareas y eventos · $count';
  @override
  String searchInBooks(int count) => 'En libros · $count';
  @override
  String searchBookPage(String page) => 'Página $page';
  @override
  String searchNotes(int count) => 'Notas · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 coincidencia' : '$count coincidencias';
  @override
  String searchMatchesAtLeast(int count) => '$count+ coincidencias';
  @override
  String get searchMatchesFurther => 'Coincidencias más adelante';
  @override
  String get searchLookingInIndex => 'Buscando en las palabras del índice…';
  @override
  String get searchInsideWords =>
      'No se encontraron palabras completas: se muestran '
      'coincidencias dentro de palabras';
  @override
  String get searchNoWholeWords => 'No se encontraron palabras completas';
  @override
  String get searchInsideWordsScan =>
      'Buscar dentro de palabras (lee todas las notas)';
  @override
  String searchDidYouMean(String text) => '¿Quisiste decir $text?';
  @override
  String searchGoal(String scope) => 'Objetivo $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Reemplazar…';
  @override
  String get replaceInNoteAction => 'Reemplazar en esta nota…';
  @override
  String get replaceInThisNote => 'Reemplazar en esta nota';
  @override
  String get replaceWithLabel => 'Reemplazar con';
  @override
  String get replaceCaseSensitive => 'Distinguir mayúsculas';
  @override
  String get replaceWholeWordsHint =>
      'solo se reemplazan coincidencias exactas de palabras completas';
  @override
  String get replaceConfirm => 'Reemplazar';
  @override
  String get replaceCancel => 'Cerrar';
  @override
  String get replaceUnavailable =>
      'El reemplazo no está disponible ahora mismo';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'se reemplaza cada aparición del texto, también dentro de palabras';
  @override
  String get replaceRegexHint =>
      r'la expresión se lee línea a línea; $1 inserta un grupo';
  @override
  String replaceRegexInvalid(String message) => 'Expresión no válida: $message';

  @override
  String get replaceRegexEmpty =>
      'La expresión puede no coincidir con ningún texto y reemplazaría en '
      'todas partes: haz que coincida con algún texto';
  @override
  String replaceScopeCapped(int count) =>
      'en las primeras $count notas encontradas: la vista previa se detiene '
      'ahí, el reemplazo alcanza todas las notas';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Buscar en la nota';
  @override
  String get editorFindHint => 'Buscar';
  @override
  String get editorReplaceHint => 'Reemplazar';
  @override
  String get editorFindCaseTooltip => 'Distinguir mayúsculas';
  @override
  String get editorFindWholeWordTooltip => 'Palabra completa';
  @override
  String get editorFindRegexTooltip => 'Expresión regular';
  @override
  String get editorFindInSelectionTooltip => 'En la selección';
  @override
  String get editorFindPreserveCaseTooltip => 'Conservar mayúsculas';
  @override
  String get editorFindInvalidPattern => 'Patrón no válido';
  @override
  String get editorFindPreviousTooltip => 'Coincidencia anterior';
  @override
  String get editorFindNextTooltip => 'Coincidencia siguiente';
  @override
  String get editorFindCloseTooltip => 'Cerrar la búsqueda';
  @override
  String get readerFindListTooltip => 'Todas las coincidencias';
  @override
  String get readerContentsFilter => 'Filtrar títulos';
  @override
  String get editorFindReplaceModeTooltip => 'Modo reemplazo';
  @override
  String get editorReplaceOneTooltip => 'Reemplazar esta coincidencia';
  @override
  String get editorReplaceAllTooltip => 'Reemplazar todas';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Etiquetas';
  @override
  String get tagsTitle => 'Etiquetas';
  @override
  String get tagsEmpty =>
      'Aún no hay etiquetas — añade un #tag o etiquetas en el '
      'frontmatter';
  @override
  String get tagsBackTooltip => 'Volver a la búsqueda';
  @override
  String get tagsNotesEmpty => 'Ninguna nota con esta etiqueta';
  @override
  String tagsNotesCapped(int limit) =>
      'Solo se listan las primeras $limit — busca la etiqueta para '
      'restringir';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Renombrar etiqueta';
  @override
  String get tagRenameField => 'Nuevo nombre';
  @override
  String tagRenameCount(int notes) => 'Se reescribirán $notes nota(s)';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag ya existe: las dos etiquetas se fusionarán';
  @override
  String get tagRenameMergeAction => 'Fusionar';
  @override
  String get tagRenameInvalid =>
      'Una etiqueta se compone de letras, dígitos, _ y -, con / entre sus '
      'partes';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Renombrada a #$tag en $notes nota(s)';
  @override
  String tagRenameFailed(int failed) => ' ($failed no se pudieron escribir)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'El encabezado "$from" ahora es "$to": ¿actualizar los enlaces en '
      '$notes nota(s)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Se renombraron $headings encabezados: ¿actualizar los enlaces en '
      '$notes nota(s)?';
  @override
  String get headingLinksUpdate => 'Actualizar enlaces';
  @override
  String headingLinksDone(int notes) =>
      'Enlaces actualizados en $notes nota(s)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Menciones sin enlace';
  @override
  String get unlinkedMentionsEmpty =>
      'Ninguna otra nota nombra esta sin enlazarla';
  @override
  String get unlinkedMentionsLink => 'Enlazar';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Enlace no encontrado';
  @override
  String get headingNotFoundTitle => 'Título no encontrado';
  @override
  String get blockNotFoundTitle => 'Bloque no encontrado';
  @override
  String get ambiguousLinkTitle => 'Varias notas coinciden';
  @override
  String get linksToNoteTitle => 'Enlaces a esta nota';
  @override
  String get linksToNoteEmpty => 'Ninguna nota enlaza aquí todavía';
  @override
  String get linksToNoteEmbed => 'incrustada';
  @override
  String get linksToNoteFurther => 'Mencionada más abajo';
  @override
  String linksUpdating(int done, int total) =>
      'Actualizando enlaces: $done de $total';
  @override
  String get openLinkFailed => 'No se pudo abrir el enlace';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'La nota no existe';
  @override
  String missingNoteDialogBody(String path) => '¿Crear «$path»?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Hechas';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Todas las fechas';
  @override
  String get todoFilter => 'Filtrar';
  @override
  String get todoNoTokens => 'Sin tokens en esta lista';
  @override
  String get todoEmptyOpen => 'Aún no hay tareas pendientes';
  @override
  String get todoEmptyFiltered => 'Ninguna tarea coincide';
  @override
  String get todoTitle => 'Tareas';
  @override
  String get todoAddTooltip => 'Añadir tarea';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'El formato todo.txt';
  @override
  String get todoHelpTooltip => 'Ayuda del formato';
  @override
  String get todoHelpIntro =>
      'Tus tareas son un único archivo de texto plano, una tarea por '
      'línea. Niman escribe la sintaxis por ti, pero nada está oculto: '
      'puedes editar el archivo en cualquier editor y Niman lo volverá '
      'a leer.';
  @override
  String get todoHelpFilesTitle => 'Los dos archivos';
  @override
  String get todoHelpFilesBody =>
      'Las tareas pendientes están en todo.txt en la raíz de tu '
      'biblioteca. Al completar una, su línea pasa a done.txt, para que '
      'todo.txt se mantenga corto. Si una línea completada vuelve a '
      'todo.txt, Niman la archiva la próxima vez que lea los archivos.';
  @override
  String get todoHelpLineTitle => 'Anatomía de una línea';
  @override
  String get todoHelpLineBody =>
      'Todo lo que precede a la descripción es opcional y debe ir en '
      'este orden:';
  @override
  String get todoHelpDoneBody =>
      'Marca la tarea como hecha. Niman la añade cuando marcas la '
      'casilla.';
  @override
  String get todoHelpPriority => 'de (A) a (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioridad. A es la más alta. Aparece como insignia en la lista.';
  @override
  String get todoHelpDatesBody =>
      'Fecha de completar y luego fecha de creación. Con una sola fecha '
      'es la de creación, a menos que la línea empiece con x.';
  @override
  String get todoHelpTokensTitle => 'Proyectos, contextos y etiquetas';
  @override
  String get todoHelpTokensBody =>
      'En cualquier punto de la descripción, una palabra con uno de '
      'estos prefijos se convierte en una ficha por la que puedes '
      'filtrar. Nada está predefinido: un token existe en cuanto lo '
      'escribes.';
  @override
  String get todoHelpProjectBody =>
      'De qué forma parte la tarea, por ejemplo +cocina o +tesis.';
  @override
  String get todoHelpContextBody =>
      'Dónde o cómo la harás, por ejemplo @casa o @llamadas.';
  @override
  String get todoHelpHashtagBody =>
      'Una etiqueta libre, para todo lo que las otras dos no cubren.';
  @override
  String get todoHelpTagsTitle => 'Fechas y recordatorios';
  @override
  String get todoHelpTagsBody =>
      'Son etiquetas clave:valor. Niman las escribe desde el diálogo de '
      'la tarea y las lee dondequiera que aparezcan en la línea.';
  @override
  String get todoHelpDueBody =>
      'La fecha límite. Dirige la insignia de color y los filtros por '
      'fecha.';
  @override
  String get todoHelpRemBody =>
      'Cuándo enviar una notificación, en tu hora local. Se dispara con '
      'la pantalla apagada y la app cerrada.';
  @override
  String get todoHelpRemDesktop =>
      'En escritorio Niman debe estar abierto cuando llega el momento: el '
      'recordatorio se muestra mientras la app está abierta, y no se '
      'dispara nada con ella cerrada.';
  @override
  String get todoHelpOtherBody =>
      'Se conservan exactamente como se escribieron, para que las '
      'etiquetas de otras apps todo.txt sobrevivan al viaje. Niman no '
      'actúa sobre ellas, rec: incluida: una tarea recurrente aún no se '
      'repite.';
  @override
  String get todoHelpEditTitle => 'Edición fuera de Niman';
  @override
  String get todoHelpEditBody =>
      'Una tarea que no has tocado se reescribe byte a byte, espacios '
      'raros incluidos. Edita una línea y Niman reescribe solo esa en su '
      'forma canónica, dejando el resto del archivo tal cual.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Añadir tarea';
  @override
  String get todoEditTitle => 'Editar tarea';
  @override
  String get todoDescriptionHint => 'Descripción';
  @override
  String get todoCancel => 'Cancelar';
  @override
  String get todoSave => 'Guardar';
  @override
  String get todoEditAction => 'Editar';
  @override
  String get todoDeleteAction => 'Eliminar';
  @override
  String get todoSetDue => 'Fijar vencimiento';
  @override
  String get todoDueTomorrow => 'Mañana';
  @override
  String get todoDueNextWeek => 'Dentro de una semana';
  @override
  String get todoPickDate => 'Elegir fecha…';
  @override
  String get todoQuickAddHint => 'Añadir una tarea — +proyecto @contexto due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Vencidas';
  @override
  String get todoDueToday => 'Hoy';
  @override
  String get todoDueNext7 => 'Próximos 7 días';
  @override
  String get todoDueNoDate => 'Sin fecha';
  @override
  String get todoSectionLater => 'Más adelante';
  @override
  String todoSectionPriority(String letter) => 'Prioridad $letter';
  @override
  String get todoSectionNoPriority => 'Sin prioridad';
  @override
  String get todoClearFilters => 'Borrar';
  @override
  String todoFilteredCount(int shown, int total) => '$shown de $total';
  @override
  String todoFilterActive(int count) => 'Filtrar · $count';
  @override
  String todoDoneOn(String date) => 'Hecha $date';
  @override
  String get todoRowDue => 'Vence';
  @override
  String get todoRowDueToday => 'Vence hoy';
  @override
  String get todoSortTooltip => 'Ordenar';
  @override
  String get todoSortDue => 'Fecha límite';
  @override
  String get todoSortPriority => 'Prioridad';
  @override
  String get todoSortCreation => 'Fecha de creación';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ninguna';
  @override
  String get todoMorePriorities => 'Más…';
  @override
  String get todoPriorityTitle => 'Prioridad';
  @override
  String get todoNoDueDate => 'Sin fecha límite';
  @override
  String get todoNoReminder => 'Sin recordatorio';
  @override
  String get todoAddProject => '+ Proyecto';
  @override
  String get todoAddContext => '@ Contexto';
  @override
  String get todoAddHashtag => '# Etiqueta';
  @override
  String get todoColumnProjects => 'Proyectos';
  @override
  String get todoColumnContexts => 'Contextos';
  @override
  String get todoColumnTags => 'Etiquetas';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Recordatorios de tareas';
  @override
  String get todoReminderChannelDescription =>
      'Alertas programadas para tareas con hora de recordatorio.';
  @override
  String get todoReminderBody => 'Recordatorio de tarea';
  @override
  String get todoReminderFallbackTitle => 'Recordatorio de tarea';
  @override
  String get todoReminderBlocked =>
      'Las notificaciones están desactivadas, por lo que los '
      'recordatorios no aparecerán.';
  @override
  String get todoReminderBattery =>
      'La optimización de batería está activa para Niman. El sistema '
      'puede poner la app en suspensión y perder recordatorios '
      'pendientes.';
  @override
  String get todoReminderInexact =>
      'Este dispositivo no permite alarmas exactas, por lo que un '
      'recordatorio puede llegar con varios minutos de retraso con la '
      'pantalla apagada.';
  @override
  String get reminderShowTokensTitle =>
      'Etiquetas en las notificaciones de recordatorio';
  @override
  String get reminderShowTokensSubtitle =>
      'Mantiene +proyecto, @contexto y #etiqueta en la notificación. Si está '
      'desactivado, solo el texto de la tarea.';
  @override
  String get todoReminderFixAction => 'Abrir ajustes';
  @override
  String get todoReminderDismissAction => 'Descartar';
  @override
  String get todoReminderDue => 'Vence';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Cancelar';
  @override
  String get actionDownload => 'Descargar';
  @override
  String get actionCreate => 'Crear';
  @override
  String get actionNew => 'Nuevo';
  @override
  String get actionSave => 'Guardar';
  @override
  String get actionClear => 'Vaciar';
  @override
  String get actionChoose => 'Elegir';
  @override
  String get actionDelete => 'Eliminar';
  @override
  String get actionRename => 'Renombrar';
  @override
  String get renameNameInvalid =>
      'El nombre contiene un carácter que el sistema de archivos rechaza.';
  @override
  String renameNameTaken(String name) => 'Esta carpeta ya tiene «$name».';
  @override
  String get actionMove => 'Mover';
  @override
  String get actionDuplicate => 'Duplicar';
  @override
  String get saveAndClose => 'Guardar y cerrar';
  @override
  String get closeUnsavedTitle => 'Cambios sin guardar';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '«${names.first}» tiene cambios que aún no se guardaron. '
          '¿Guardarlos antes de cerrar?';
    }
    return '$names.length notas tienen cambios que aún no se guardaron. '
        '¿Guardarlos antes de cerrar?';
  }

  @override
  String get closeSaveFailed => 'No se pudo guardar; sigue abierta.';
  @override
  String get actionRestore => 'Restaurar';
  @override
  String get actionEmpty => 'Vaciar';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Ocultar el panel';
  @override
  String get showSidebarTooltip => 'Mostrar el panel';
  @override
  String get windowMinimizeTooltip => 'Minimizar';
  @override
  String get windowMaximizeTooltip => 'Maximizar';
  @override
  String get windowRestoreTooltip => 'Restaurar';
  @override
  String get windowCloseTooltip => 'Cerrar';
  @override
  String get tabFiles => 'Notas';
  @override
  String get tabSearch => 'Buscar';
  @override
  String get tabSettings => 'Ajustes';
  @override
  String get quickNoteTitle => 'Nota rápida';
  @override
  String get treeEmpty => 'Aún no hay notas';
  @override
  String get railHidePlace => 'Ocultar de la barra';
  @override
  String get emptyLibraryTitle => 'Aún no hay nada aquí';
  @override
  String get emptyLibraryBody =>
      'Cada nota es un archivo Markdown en la carpeta que elegiste.';
  @override
  String get emptyLibraryWrite => 'Escribir la primera nota';
  @override
  String get emptyLibraryWriteHint => 'Ponle nombre y empieza a escribir';
  @override
  String get emptyLibraryImportFolderHint => 'También un vault de Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Importar desde Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Desde el archivo exportado';
  @override
  String get selectANote => 'Selecciona una nota';
  @override
  String get showListTooltip => 'Mostrar lista';
  @override
  String get editRawTooltip => 'Editar la fuente';

  @override
  String get sortLastModified => 'Última modificación';

  @override
  String get sortDateCreated => 'Fecha de creación';

  @override
  String get sortSize => 'Tamaño';

  @override
  String get sortAscending => 'Ascendente';

  @override
  String get sortDescending => 'Descendente';
  @override
  String get viewList => 'Lista';
  @override
  String get viewGrid => 'Cuadrícula';
  @override
  String get viewGroup => 'Vista';
  @override
  String get folderUpTooltip => 'Subir (Alt+Subir)';
  @override
  String get breadcrumbMoreTooltip => 'Más carpetas';
  @override
  String get libraryCrumb => 'Biblioteca';
  @override
  String folderEmpty(String name) => 'Nada en $name todavía';
  @override
  String get folderEmptyHint =>
      'Toca + para crear aquí una nota o una carpeta.';
  @override
  String get newNoteTitle => 'Nueva nota';
  @override
  String get newItemTooltip => 'Nuevo';
  @override
  String get closeMenuTooltip => 'Cerrar';
  @override
  String get shellActionFailed => 'No se pudo completar la acción';
  @override
  String get newFolderTitle => 'Nueva carpeta';
  @override
  String get newNoteSameFolder => 'Nueva nota en la misma carpeta';
  @override
  String get newFromTemplateSameFolder =>
      'Nueva desde plantilla en la misma carpeta';
  @override
  String trashOriginalPath(String path) => 'estaba en $path';
  @override
  String get trashOriginalRoot => 'estaba en la ra\u00edz de la biblioteca';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 elemento' : '$count elementos';
  @override
  String get newNoteHere => 'Nueva nota aquí';
  @override
  String get newAudioNoteHere => 'Nueva nota de voz aquí';
  @override
  String get newSlidesHere => 'Nueva presentación aquí';
  @override
  String get newFlashcardsHere => 'Nuevas tarjetas aquí';
  @override
  String get newFolderHere => 'Nueva carpeta aquí';
  @override
  String get newListNoteTitle => 'Nueva nota-lista';
  @override
  String get newListNoteDefault => 'Mi lista';
  @override
  String get setAsQuickNote => 'Fijar como nota rápida';
  @override
  String get currentQuickNote => 'Nota rápida actual';
  @override
  String pinnedSectionCount(int count) => 'Fijadas · $count';
  @override
  String get templateFolderTitle => 'Carpeta de plantillas';
  @override
  String get newFromTemplateTitle => 'Nueva desde plantilla';
  @override
  String get newFromTemplateHere => 'Nueva desde plantilla aquí';
  @override
  String get templateOpenFailed => 'No se pudo abrir la plantilla';
  @override
  String get templateFormTitle => 'Rellenar la plantilla';
  @override
  String get templateFormBacklink => 'Enlazada desde';
  @override
  String get templateFormNoNote => 'Sin nota';
  @override
  String get templateFormPickNote => 'Elegir la nota';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Marcadores de posición de las plantillas';
  @override
  String get templateHelpSubtitle =>
      'Fecha, título y los demás valores por rellenar';
  @override
  String get quickNoteSubtitle => 'La nota que abre la pestaña Nota rápida';
  @override
  String get listFolderSubtitle => 'Las listas nuevas de tareas';
  @override
  String get templateFolderSubtitle => 'El origen de «Nueva desde plantilla»';
  @override
  String get attachmentsFolderSubtitle =>
      'Imágenes y audio insertados en una nota';
  @override
  String get templateHelpIntro =>
      'Una plantilla es una nota ordinaria con huecos. Crear una nota '
      'desde una copia su texto y rellena los huecos.';
  @override
  String get templateHelpUnknown =>
      'Un marcador que Niman no conoce queda tal como está escrito, para '
      'que un error de tecleo se vea en la nota en vez de tragar una '
      'línea en silencio.';
  @override
  String get templateHelpValuesTitle => 'Valores';
  @override
  String get templateHelpTitleBody =>
      'El nombre con el que se va a crear la nota.';
  @override
  String get templateHelpDateBody =>
      'Hoy, y la hora ahora. Ambos aceptan un formato: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'La fecha y la hora juntas.';
  @override
  String get templateHelpUuidBody =>
      'Un identificador nuevo, distinto en cada aparición.';
  @override
  String get templateHelpCounterBody =>
      'Un número que cuenta por nombre y se conserva entre reinicios: la '
      'primera nota escribe 1, la siguiente 2. El mismo nombre en una '
      'nota escribe el mismo número; combínalo con |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Coloca el cursor aquí cuando se crea la nota; el marcador no se '
      'escribe. Gana el primer marcador, sin filtros, solo notas '
      'nuevas — y el teclado se abre incluso con el auto-enfoque '
      'apagado.';
  @override
  String get templateHelpDatesTitle => 'Escribir una fecha';
  @override
  String get templateHelpDatesBody =>
      'Estos representan partes de la fecha dentro de un formato. Todo '
      'lo demás es literal, y también el texto entre comillas simples. '
      'Los nombres de mes y de día siguen el idioma de la app.';
  @override
  String get templateHelpYear => 'el año: 2026, 26';
  @override
  String get templateHelpMonth => 'el mes: 03, 3, marzo, mar.';
  @override
  String get templateHelpDay => 'el día: 09, 9, lunes, lun.';
  @override
  String get templateHelpTime => 'horas, minutos, segundos';
  @override
  String get templateHelpWeek => 'la semana ISO y el trimestre: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtros';
  @override
  String get templateHelpFiltersBody =>
      'Un valor puede ir seguido de filtros, aplicados de izquierda a '
      'derecha.';
  @override
  String get templateHelpCaseBody =>
      'Mayúsculas, minúsculas, y la primera letra de cada palabra — una '
      'palabra que capitalizaste tú queda como está.';
  @override
  String get templateHelpSlugBody =>
      'La forma de enlace del texto, para construir un wikilink.';
  @override
  String get templateHelpPadBody =>
      'Recorta los extremos; rellena con ceros hasta un ancho; usa un '
      'respaldo cuando el valor está vacío.';
  @override
  String get templateHelpShiftBody =>
      'Desplaza una fecha de días, semanas, meses o años — la clase de '
      'la semana próxima, el archivo del mes pasado.';
  @override
  String get templateHelpSnapBody =>
      'Ajusta una fecha al principio o al final de su semana, mes o año.';
  @override
  String get templateHelpAskTitle => 'Pedirte algo';
  @override
  String get templateHelpAskBody =>
      'Antes de crear la nota aparece un formulario, una caja por '
      'pregunta — y una para el enlace inverso, cuando la plantilla lo '
      'pide. La misma etiqueta dos veces es una sola pregunta, y su '
      'respuesta rellena cada aparición — la carpeta y el nombre del '
      'archivo incluidos.';
  @override
  String get templateHelpAskFieldBody =>
      'Una caja para escribir; el texto tras los dos puntos dobles es '
      'con el que empieza.';
  @override
  String get templateHelpChoiceBody =>
      'Una elección de una lista, separada por comas.';
  @override
  String get templateHelpWhereTitle => 'Dónde va la nota';
  @override
  String get templateHelpWhereBody =>
      'No son texto: son instrucciones, y viven en un bloque niman: del '
      'frontmatter propio de la plantilla. El bloque se ejecuta y luego '
      'se retira, por lo que nunca aparece en la nota. Sus valores '
      'pueden contener marcadores.';
  @override
  String get templateHelpFolderBody =>
      'La carpeta en la que se crea la nota, creada si no existe. Sin '
      'ella, la nota llega a donde estabas.';
  @override
  String get templateHelpFilenameBody =>
      'Cómo se llama la nota. A una plantilla que lo declara no se le '
      'pide el nombre.';
  @override
  String get templateHelpAppendBody =>
      'Añade a la nota si ya existe, en vez de crear una segunda. Esto '
      'convierte un mes de reuniones en un solo archivo.';
  @override
  String get templateHelpOpenBody =>
      'Lo que pasa cuando la nota existe: el editor (el valor '
      'predeterminado), la vista previa, o nada — la nota se archiva y '
      'tú sigues donde estabas.';
  @override
  String get templateHelpAroundTitle => 'De dónde viene';
  @override
  String get templateHelpParentBody =>
      'Una nota que eliges en el formulario, que te propone la que está '
      'en pantalla; escribe [[{{parent}}]] para un enlace de vuelta.';
  @override
  String get templateHelpFolderValueBody =>
      'La carpeta en la que ha acabado la nota.';
  @override
  String get templateHelpProjectBody =>
      'La carpeta del proyecto en que se crea la nota; vacía fuera de un '
      'proyecto.';
  @override
  String get templateHelpClipboardBody =>
      'Lo que hay en el portapapeles, y la selección del editor cuando la '
      'nota se inició desde una.';
  @override
  String get templateHelpIncludeTitle => 'Reutilizar un trozo';
  @override
  String get templateHelpIncludeBody =>
      'Pega otra plantilla, para que diez plantillas compartan una única '
      'lista de verificación. Se busca primero en la carpeta de '
      'plantillas, y la .md puede omitirse. Sus propias preguntas se '
      'unen al mismo formulario.';
  @override
  String get templateHelpExampleTitle => 'Todo junto';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ no hay plantilla «$path»';
  @override
  String includeCycle(String path) => '⚠ «$path» se incluye a sí misma';
  @override
  String includeTooDeep(String path) =>
      '⚠ «$path» está anidada demasiado profundamente';
  @override
  String get frontmatterTitle => 'Propiedades';
  @override
  String get frontmatterPanelTitle => 'Panel de propiedades';
  @override
  String get frontmatterPanelSubtitle =>
      'Muestra las propiedades de la nota encima. Cerrado hasta que '
      'lo abras.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Panel de propiedades en modo fuente';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Mostrarlo también sobre el texto fuente, donde el bloque '
      'frontmatter ya se ve.';

  @override
  String get convertHtmlOnPasteTitle => 'Convertir HTML al pegar';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'El texto copiado de una página web se pega como Markdown. El '
      'comando «Pegar como Markdown» pega entonces el texto sin formato.';
  @override
  String get smartTypographyTitle => 'Tipografía inteligente';
  @override
  String get smartTypographySubtitle =>
      'Al escribir, las comillas rectas pasan a ser tipográficas '
      'según el idioma de la nota, -- una raya en, --- una raya em '
      'y ... puntos suspensivos. Nunca en código, fórmulas ni '
      'propiedades.';
  @override
  String get frontmatterShowRaw => 'YAML sin procesar';
  @override
  String get frontmatterShowFields => 'Campos';
  @override
  String get frontmatterAddField => 'Añadir una propiedad';
  @override
  String get frontmatterNewField => 'Propiedad nueva';
  @override
  String get frontmatterEditField => 'Editar la propiedad';
  @override
  String get frontmatterKeyLabel => 'Clave';
  @override
  String get frontmatterValueLabel => 'Valor';
  @override
  String get frontmatterTypeLabel => 'Tipo';
  @override
  String get frontmatterListHint => 'Separa los elementos con comas';
  @override
  String get frontmatterRemoveField => 'Quitar la propiedad';
  @override
  String get frontmatterNoFields => 'No hay propiedades';
  @override
  String get frontmatterKeyUnavailable =>
      'Esta propiedad ya existe y no se puede editar aquí.';
  @override
  String get frontmatterTypeText => 'texto';
  @override
  String get frontmatterTypeNumber => 'número';
  @override
  String get frontmatterTypeDate => 'fecha';
  @override
  String get frontmatterTypeBoolean => 'booleano';
  @override
  String get frontmatterTypeList => 'lista';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter no leído: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'El frontmatter de «$template» no se leyó, por lo que su carpeta y '
      'su nombre de archivo no hicieron nada: $reason';
  @override
  String get templatePickerTitle => 'Elegir una plantilla';
  @override
  String templatePickerEmpty(String folder) =>
      'Aún no hay plantillas. Pon una nota en $folder/ y se convierte en '
      'una.';

  // Tree actions.
  @override
  String get actionPin => 'Fijar';
  @override
  String get actionUnpin => 'Dejar de fijar';
  @override
  String get pinToWidget => 'Fijar en el widget de inicio';
  @override
  String get pinnedForWidget =>
      'Fijada: ahora coloca el widget de Nota en la pantalla de inicio';
  @override
  String get pinWidgetUnavailable =>
      'Los widgets de la pantalla de inicio están disponibles en Android';

  @override
  String get widgetOffTodo =>
      'Las tareas están desactivadas en esta biblioteca';
  @override
  String get widgetOffStudy => 'El estudio está desactivado en esta biblioteca';
  @override
  String get widgetOffWidgets =>
      'Los widgets de la pantalla de inicio están '
      'desactivados en esta biblioteca';
  @override
  String get widgetOpenFeatures => 'Abrir funciones';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Mostrar en el gestor de archivos';
  @override
  String get openInDefaultApp => 'Abrir con la app predeterminada';
  @override
  String get newTab => 'Pestaña nueva';
  @override
  String get launcherRecent => 'Notas recientes';
  @override
  String get openNotesTooltip => 'Notas abiertas';
  @override
  String get closeTabTooltip => 'Cerrar';
  @override
  String get openInNewTab => 'Abrir en una pestaña nueva';
  @override
  String get splitRight => 'Dividir a la derecha';
  @override
  String get splitDown => 'Dividir hacia abajo';
  @override
  String get moveToOtherPane => 'Mover al otro panel';
  @override
  String get openBeside => 'Abrir al lado';
  @override
  String get actionOpen => 'Abrir';
  @override
  String get revealInTree => 'Mostrar en el árbol';
  @override
  String get closeAllNotes => 'Cerrar todas';
  @override
  String get tabCloseOthers => 'Cerrar las demás';
  @override
  String get tabCloseToRight => 'Cerrar las de la derecha';
  @override
  String get copyPathAction => 'Copiar ruta';
  @override
  String get copyAsWikilinkAction => 'Copiar como wikilink';
  @override
  String get sidePanelTooltip => 'Mostrar u ocultar el panel lateral';
  @override
  String get historyAllVersions => 'Todas las versiones';
  @override
  String get commandPaletteTitle => 'Paleta de comandos';
  @override
  String get goToNoteTitle => 'Ir a la nota';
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
  String get appMenuHelp => 'Ayuda';
  @override
  String get macMenuWindow => 'Ventana';
  @override
  String get paletteGroupJournal => 'Diario';
  @override
  String get journalToday => 'Entrada de hoy';
  @override
  String get journalPrevious => 'Entrada anterior';
  @override
  String get journalNext => 'Entrada siguiente';
  @override
  String get commandNeedJournalEntry =>
      'Necesita una entrada del diario abierta';
  @override
  String journalCreateAsk(String day) =>
      'Aún no hay entrada para $day. ¿Crearla?';
  @override
  String journalTemplateMissing(String path) =>
      'No se pudo leer la plantilla del diario $path: la entrada se creó sin '
      'ella.';
  @override
  String get journalIntro =>
      'Una nota al día, creada a partir de una plantilla la primera vez que '
      'abres ese día. Estos ajustes viajan con la biblioteca.';
  @override
  String get journalFolderTitle => 'Carpeta del diario';
  @override
  String get journalFolderSubtitle => 'Dónde van las entradas';
  @override
  String get journalEntryNameTitle => 'Nombre de la entrada';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM o M, DD o D para la fecha; / crea una carpeta; el texto '
      "'entre comillas' se queda tal cual";
  @override
  String journalEntryNamePreview(String path) => 'Entrada de hoy: $path';
  @override
  String get journalEntryNameInvalid =>
      'Necesita YYYY, un mes (MM o M) y un día (DD o D), y nada que un nombre '
      'de archivo no pueda contener';
  @override
  String get journalTemplateTitle => 'Plantilla';
  @override
  String get journalTemplateSubtitle => 'Con qué empieza una entrada nueva';
  @override
  String get journalTemplateNone => 'Ninguna: un título con la fecha';
  @override
  String get journalDayStartTitle => 'Un nuevo día empieza a las';
  @override
  String get journalDayStartSubtitle =>
      '¿Trasnochas? A las 04:00 la noche sigue en el día anterior';
  @override
  String get journalRecent => 'Recientes';
  @override
  String journalStreak(int days) => 'Racha en días: $days';
  @override
  String get journalOnThisDay => 'Tal día como hoy';
  @override
  String get journalWeeklyReview => 'Revisión semanal';
  @override
  String get journalTasksDone => 'Tareas hechas';
  @override
  String get journalWeekEmpty => 'Nada esta semana';
  @override
  String get journalNoEntry => 'No hay entrada para este día';
  @override
  String get journalOpenEntry => 'Abrir';
  @override
  String get journalNewEntry => 'Nueva entrada del diario';
  @override
  String get journalShowCalendar => 'Mostrar el calendario';
  @override
  String get journalFabToday => 'Entrada de hoy del diario';
  @override
  String get journalEvents => 'Eventos';
  @override
  String get journalDayEntry => 'Entrada del día';
  @override
  String get journalDayTasks => 'Tareas del día';
  @override
  String journalWeek(int week) => 'Semana $week';
  @override
  String journalDueOn(String day) => 'Vence el $day';
  @override
  String get commandsTitle => 'Comandos';
  @override
  String get commandsIntro =>
      'La paleta de comandos ofrece solo los comandos que se pueden ejecutar '
      'donde estás. Aquí están todos, y cuándo aparece cada uno.';
  @override
  String get commandsKeysNote =>
      'Aquí no se cambia nada. Las teclas son las definidas en Atajos de '
      'teclado y siguen cualquier cambio hecho allí.';
  @override
  String get commandsOpenShortcuts => 'Cambiar las teclas en Atajos de teclado';
  @override
  String get commandsChangeKeyTooltip => 'Cambiar en Atajos de teclado';
  @override
  String get commandsSubtitle =>
      'Lo que puede ejecutar la paleta de comandos, y cuándo';
  @override
  String get keyboardShortcutsSubtitle => 'Cambia las teclas de cada comando';
  @override
  String get commandNeedNone => 'Siempre disponible';
  @override
  String get commandNeedOpenNote => 'Necesita una nota abierta';
  @override
  String get commandNeedTextNote => 'Necesita una nota de texto abierta';
  @override
  String get commandNeedProseNote => 'Necesita una nota en prosa';
  @override
  String get commandNeedWideWindow => 'Solo con ventana ancha';
  @override
  String get commandNeedDesktop => 'Solo en escritorio';
  @override
  String get commandNeedNotInZen => 'Fuera del modo Zen';
  @override
  String get commandNeedZenRoom =>
      'Escritorio, con una nota abierta en una pestaña';
  @override
  String get commandNeedPreview =>
      'Con la vista previa activada, en una nota de texto';
  @override
  String get commandNeedTwoEditors => 'Con ambos editores activados';
  @override
  String get searchBoxLabel => 'Buscar o ejecutar';
  @override
  String get searchCloseTooltip => 'Cerrar la búsqueda';
  @override
  String get paletteAll => 'Todo';
  @override
  String get paletteShowAllBeside => 'Mostrar todos los resultados al lado';
  @override
  String get paletteShowAll => 'Mostrar todos los resultados';
  @override
  String paletteNewNote(String text) => 'Nueva nota «$text»';
  @override
  String get paletteFilterFooter => 'tab para filtrar';
  @override
  String get paletteHint => 'Buscar notas, tareas y comandos';
  @override
  String get paletteNoResults => 'Sin coincidencias';
  @override
  String get paletteCommands => 'Comandos';
  @override
  String get paletteNotes => 'Notas';
  @override
  String get paletteFooter => '↑↓ para moverte · ↵ para usar · esc para cerrar';
  @override
  String get paletteFooterTouch =>
      'Toca para usar · el alfiler lo mantiene arriba';
  @override
  String get palettePinned => 'Fijados';
  @override
  String get palettePin => 'Fijar';
  @override
  String get paletteUnpin => 'Quitar';
  @override
  String get palettePinFooter => 'alt+P para fijar';
  @override
  String get spellCheckScanning => 'Revisando la nota…';
  @override
  String get spellCheckAgain => 'Revisar de nuevo';
  @override
  String spellCheckCapped(int count) =>
      'Se muestran los primeros $count: corrige algunos y vuelve a revisar '
      'para ver el resto';
  @override
  String get dropHint =>
      'Suelta archivos Markdown para abrirlos, o una carpeta para importarla';
  @override
  String get dropNothing =>
      'El escritorio no entregó ningún archivo en ese arrastre.';
  @override
  String get importFolderAction => 'Importar';
  @override
  String get notionImportTitle => 'Importar exportación de Notion';
  @override
  String get notionImportFailed =>
      'No se pudo importar la exportación de Notion';
  @override
  String get icsImportTitle => 'Importar eventos de un archivo .ics';
  @override
  String get icsExportTitle => 'Exportar eventos como archivo .ics';
  @override
  String icsImported(int count) => 'Eventos importados: $count';
  @override
  String icsDuplicates(int count) => 'Ya están en el calendario: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Eventos repetidos escritos día a día: $events, como $lines eventos';
  @override
  String icsUnsupported(int count) =>
      'Eventos repetidos solo el primer día: $count';
  @override
  String icsSkipped(int count) => 'Omitidos: $count';
  @override
  String get icsImportFailed => 'No se pudo importar ese archivo';
  @override
  String icsExported(int count) => 'Eventos exportados: $count';
  @override
  String get icsExportAll => 'Todos los eventos';
  @override
  String get icsExportRange => 'Elegir un intervalo…';
  @override
  String get icsExportQuestion => '¿Qué eventos quieres exportar?';
  @override
  String dropRejected(String names) =>
      'Aquí solo se abren archivos Markdown, libros EPUB y carpetas: $names';
  @override
  String importFolderTitle(String name) => '¿Importar «$name»?';
  @override
  String importFolderBody(int count) =>
      'Sus archivos Markdown ($count) se copian en una carpeta nueva de la '
      'biblioteca. La carpeta que soltaste queda como está.';
  @override
  String importFolderDone(String folder) => 'Importado en $folder';
  @override
  String importFolderEmpty(String name) => 'No hay archivos Markdown en $name';
  @override
  String get importFolderSettingsTitle => 'Importar una carpeta';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Sus archivos Markdown ($notes) se copian y sus páginas web ($pages) se '
      'convierten en notas, en una carpeta nueva de la biblioteca. La carpeta '
      'original queda como está.';
  @override
  String get importFolderTooLarge =>
      'Esta carpeta es demasiado grande para importarla';
  @override
  String get importFolderFailed => 'No se pudo importar la carpeta';
  @override
  String get importFolderReading => 'Leyendo la carpeta…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importado en $folder (archivos omitidos: $count)';
  @override
  String get epubConvertCommand => 'Convertir EPUB a Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Convertir un EPUB a Markdown';
  @override
  String get epubConvertReading => 'Leyendo el libro…';
  @override
  String get convertPerChapter => 'Una nota por capítulo';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notas: $notes · carpetas: $folders';
  @override
  String get convertOneNote => 'Una nota';
  @override
  String get convertOneNoteDetail => 'Todo el libro en una sola nota';
  @override
  String get convertInto => 'En';
  @override
  String get convertTargetNote => 'Nota Markdown';
  @override
  String get convertStart => 'Convertir';
  @override
  String convertProgress(int done, int total) => 'Escribiendo $done de $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Convertido en $made (notas: $notes, imágenes: $pictures)';
  @override
  String get epubConvertProtected =>
      'Este libro está protegido (DRM): su texto no se puede convertir';
  @override
  String epubConvertNotABook(String name) => '«$name» no es un EPUB legible';
  @override
  String get epubConvertTooLarge =>
      'Este libro es demasiado grande para convertirlo';
  @override
  String get addBookToLibrary => 'Añadir a la biblioteca';
  @override
  String addBookFailed(String name) =>
      'No se pudo añadir $name a la biblioteca';
  @override
  String get convertChapterName => 'Capítulo {n}';
  @override
  String get convertOpening => 'Páginas preliminares';
  @override
  String get convertContents => 'Índice';
  @override
  String get epubConvertPickTitle => 'Elige un EPUB para convertir';
  @override
  String get htmlConvertCommand => 'Convertir HTML a Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Convertir un archivo HTML a Markdown';
  @override
  String get htmlConvertPickTitle => 'Elige un archivo HTML para convertir';
  @override
  String get htmlConvertReading => 'Leyendo la página…';
  @override
  String htmlConvertMany(int count) => 'Archivos HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => 'No se pudo leer «$name»';
  @override
  String get htmlConvertTooLarge =>
      'Esta página es demasiado grande para convertirla';
  @override
  String get htmlConvertCharset =>
      'No se admite la codificación de texto de esta página';
  @override
  String get htmlDropTitle => '¿Qué hacer con el HTML soltado?';
  @override
  String get htmlDropConvertDetail =>
      'Crea una nota de la página, con sus imágenes';
  @override
  String get htmlDropAttach => 'Adjuntar';
  @override
  String get htmlDropAttachDetail =>
      'Conserva el archivo con la nota abierta, tal cual';
  @override
  String get htmlDropBoth => 'Adjuntar y convertir';
  @override
  String get htmlDropBothDetail =>
      'Conserva el archivo con la nota abierta y crea una nota de la página';
  @override
  String get htmlDropNeedsNote =>
      'Para adjuntar hace falta una nota abierta en la biblioteca';
  @override
  String get openFileTitle => 'Abrir archivo';
  @override
  String get outsideFileNote =>
      'Fuera de toda biblioteca: se guarda donde está, sin índice, sin '
      'historial, los enlaces no se siguen';
  @override
  String get typewriterOn => 'Activar el modo máquina de escribir';
  @override
  String get typewriterOff => 'Desactivar el modo máquina de escribir';
  @override
  String get typewriterTitle => 'Modo máquina de escribir';
  @override
  String get formatNoteTitle => 'Ordenar el Markdown';
  @override
  String get formatNoteDone => 'La nota se ha ordenado.';
  @override
  String get exportTitle => 'Exportar';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Fuera de la app';
  @override
  String get exportDestinationOutsideDetail =>
      'Se guarda donde elijas, con el diálogo del sistema';
  @override
  String get exportDestinationLibrary => 'En la biblioteca';
  @override
  String get exportDestinationLibraryDetail =>
      'Se escribe en una carpeta de esta biblioteca';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exportar «$name» como $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportar';
  @override
  String get pdfPaperTitle => 'Papel del PDF';
  @override
  String get pdfPaperSubtitle =>
      'La hoja en la que se imprime un PDF exportado, para todas las '
      'bibliotecas';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportado a $place';
  @override
  String exportFailed(Object error) => 'La exportación falló: $error';
  @override
  String get exportSelectionName => 'Selección';
  @override
  String get exportLibraryTitle => 'Exportar biblioteca…';
  @override
  String get exportNoteTitle => 'Exportar nota…';
  @override
  String get exportNoteOpenOne => 'Abre una nota para exportarla';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Libro sin metadatos';
  @override
  String get exportEpubNoIndex =>
      'Esta carpeta no tiene ningún index.md en su raíz. El libro '
      'llevará el nombre de la carpeta y ningún autor, portada ni '
      'serie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md no tiene frontmatter. El libro llevará el nombre de la '
      'carpeta y ningún autor, portada ni serie.';
  @override
  String get exportAnyway => 'Exportar de todos modos';
  @override
  String get exportPdfPicture =>
      'El PDF es una imagen de las páginas; instala un navegador para tener '
      'texto seleccionable.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'El motor de PDF ha fallado ($reason): la nota se dibujó como '
      'una imagen.';

  @override
  String get exportPdfNoEngineTitle => 'PDF como imagen';

  @override
  String get exportPdfNoEngine =>
      'No se encontró ningún navegador en este equipo. La nota se '
      'dibuja como una imagen de las páginas: el texto no se puede '
      'seleccionar ni buscar, y una nota larga tarda más.';
  @override
  String get lintFixAll => 'Corregir todo';
  @override
  String get lintTooLong => 'Esta nota es demasiado larga para revisarla aquí.';
  @override
  String get formatNoteAlreadyTidy => 'La nota ya estaba ordenada.';
  @override
  String get lintRulesTitle => 'Reglas de Markdown';
  @override
  String get lintRulesSubtitle =>
      'Lo que corrige el ordenado: líneas en blanco en listas, casillas de '
      'tarea, espacios tras el marcador y bloques de código.';
  @override
  String get lintRulesReset => 'Restablecer los valores predeterminados';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Todas $all' : '$on de $all';
  @override
  String get lintRuleTightLists => 'Listas compactas';
  @override
  String get lintRuleTaskMarker => 'Casillas de tarea';
  @override
  String get lintRuleListSpacing => 'Espaciado de listas';
  @override
  String get lintRuleClosingFence => 'Cierre del bloque de código';
  @override
  String get lintRuleFenceLanguage => 'Lenguaje del bloque de código';
  @override
  String get lintRuleJoinWrappedItems => 'Unir elementos de lista partidos';
  @override
  String get lintRuleJoinParagraphLines => 'Unir párrafos partidos';
  @override
  String get lintRuleSplitParagraphLines => 'Separar las líneas en párrafos';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Convertir los saltos de línea forzados en párrafos';
  @override
  String get tidyOnCloseTitle => 'Ordenar el Markdown al cerrar';
  @override
  String get tidyOnCloseSubtitle =>
      'Cuando cierras una nota que has editado, su Markdown se ordena como '
      'con el comando «Ordenar el Markdown». Las notas de más de 4 MB se '
      'quedan como están.';
  @override
  String get typewriterSubtitle =>
      'Mantén la línea que escribes en el centro del editor';
  @override
  String get zenMode => 'Modo zen';
  @override
  String get zoomIn => 'Acercar';
  @override
  String get zoomOut => 'Alejar';
  @override
  String get zoomReset => 'Restablecer el zoom';
  @override
  String get zenModeEnter => 'Entrar en modo zen';
  @override
  String get zenModeLeave => 'Salir del modo zen';
  @override
  String get keySpace => 'Espacio';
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
  String get keyArrowDown => 'Abajo';
  @override
  String get keyArrowLeft => 'Izquierda';
  @override
  String get keyArrowRight => 'Derecha';
  @override
  String get keyHome => 'Inicio';
  @override
  String get keyEnd => 'Fin';
  @override
  String get keyPageUp => 'Re Pág';
  @override
  String get keyPageDown => 'Av Pág';
  @override
  String get keyInsert => 'Insert';
  @override
  String get shortcutNone => 'Sin atajo';
  @override
  String get shortcutRestoreDefaults => 'Restaurar predeterminados';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      '¿Devolver todos los atajos a como los trae Niman?';
  @override
  String get shortcutRevert => 'Volver al predeterminado';
  @override
  String get shortcutClear => 'Quitar el atajo';
  @override
  String get shortcutCapturePrompt =>
      'Pulsa las teclas. Esc y Tab también se capturan: sal con Cancelar.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Añade Ctrl, Alt o Meta: una tecla sola es para escribir.';
  @override
  String get shortcutMove => 'Moverlo';
  @override
  String get shortcutUseAnyway => 'Usar de todos modos';
  @override
  String get shortcutUndo => 'Deshacer';
  @override
  String get shortcutRedo => 'Rehacer';
  @override
  String shortcutCaptureTitle(String command) => 'Teclas para $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys ya es de $other. ¿Moverlo aquí? $other se quedará sin atajo.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys también es $what en los campos de texto y el editor. Allí lo '
      'tomará tu comando.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys también es $what en los campos de texto y el editor. Allí lo '
      'tomará esta tecla del cursor.';
  @override
  String get openFileMissing => 'El archivo de esta nota no está en el disco';
  @override
  String get openFileFailed => 'No se pudo abrir esta nota fuera de Niman';
  @override
  String get attachmentUnreadable => 'No se pudo mostrar este archivo.';
  @override
  String get attachmentMissing => 'Este archivo no está en el disco.';
  @override
  String get attachmentOpenFailed =>
      'No se pudo abrir este archivo fuera de Niman.';
  @override
  String get pictureEditAction => 'Girar y recortar';
  @override
  String get pictureRotateLeft => 'Girar a la izquierda';
  @override
  String get pictureRotateRight => 'Girar a la derecha';
  @override
  String get pictureSaveCopy => 'Guardar como copia';
  @override
  String get pictureReplace => 'Reemplazar el original';
  @override
  String pictureSaved(String name) => 'Guardada como $name';
  @override
  String get pictureReplaced =>
      'Reemplazada. La imagen anterior está en la papelera.';
  @override
  String get pictureEditFailed => 'No se pudo guardar la imagen.';
  @override
  String get copyPlaceLink => 'Copiar enlace a este punto';
  @override
  String get placeLinkCopied => 'Enlace copiado';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Carpeta de anotaciones';
  @override
  String get annotationsFolderSubtitle => 'Notas que anotan un PDF o un libro';
  @override
  String get captureFolderTitle => 'Carpeta de capturas web';
  @override
  String get captureFolderSubtitle =>
      'Páginas web y citas capturadas como notas nuevas';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Carpeta de exportación';
  @override
  String get exportOpensInSubtitle =>
      'Dónde se abre el diálogo de guardado de una exportación';
  @override
  String get exportOpensInSystem => 'Donde lo abra el sistema';
  @override
  String get exportOpensInLibrary => 'La carpeta de esta biblioteca';
  @override
  String get annotationNoteSuffix => 'Anotación';
  @override
  String get annotateAction => 'Anotar';
  @override
  String get annotationCommentHint => 'Tu comentario';
  @override
  String get annotationSaved => 'Anotación guardada';
  @override
  String get annotationOpenNote => 'Abrir nota';
  @override
  String get annotationFailed => 'No se pudo guardar la anotación';

  @override
  String get bookmarks => 'Marcadores';

  @override
  String get bookmark => 'Marcador';

  @override
  String get bookmarkAdd => 'Poner un marcador aquí';

  @override
  String get bookmarkRemove => 'Quitar el marcador';

  @override
  String get bookmarkRemoved => 'Marcador quitado';

  @override
  String get bookmarkFailed => 'No se pudo guardar el marcador';

  @override
  String get bookmarkNeedsLibrary =>
      'Añádelo a la biblioteca para guardar marcadores.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Leer en modo incógnito';

  @override
  String get incognitoStop => 'Desactivar el modo incógnito';

  @override
  String get incognitoOn => 'Incógnito: no se guarda el punto de lectura';

  @override
  String get incognitoTurnOff => 'Desactivar';

  @override
  String get incognitoAsk =>
      '¿Volver al punto guardado o continuar desde aquí? Al continuar, este '
      'pasa a ser el punto guardado.';

  @override
  String get incognitoGoBack => 'Volver al punto guardado';

  @override
  String get incognitoGoOn => 'Continuar desde aquí';

  @override
  String get bookmarksFilter => 'Filtrar marcadores';

  @override
  String get bookmarksEmpty =>
      'Aún no hay marcadores. El botón de marcador guarda el lugar que estás '
      'leyendo.';

  @override
  String get bookmarkRename => 'Cambiar el nombre del marcador';

  @override
  String get movedToTrash => 'Movido a la papelera';
  @override
  String get movedMessage => 'Movido';
  @override
  String treeMarkedCount(int count) => 'Seleccionados: $count';
  @override
  String get holidaysTitle => 'Fiestas';
  @override
  String get holidaysShownTitle => 'Decoración de fiestas';
  @override
  String get holidaysShownSubtitle =>
      'Un dibujo en el inicio los días de fiesta, nunca en las notas';
  @override
  String get holidaysMotionTitle => 'Animación';
  @override
  String get holidaysMotionSubtitle => 'Una vez al día, menos de tres segundos';
  @override
  String get holidaysDaysTitle => 'Días';
  @override
  String get holidaysDaysSubtitle =>
      'Al principio los de tu idioma, para elegir uno a uno';
  @override
  String holidaysDaysValue(int on, int all) => '$on de $all';
  @override
  String get holidaysForEveryone => 'Para todos';
  @override
  String get holidaysForLanguage => 'Para tu idioma';
  @override
  String get holidaysOthers => 'Otros';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Año Nuevo',
    Holiday.valentine => 'San Valentín',
    Holiday.easter => 'Pascua',
    Holiday.bookDay => 'Día del Libro',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Navidad',
    Holiday.epiphany => 'Reyes Magos',
    Holiday.lunarNewYear => 'Año Nuevo lunar',
    Holiday.carnival => 'Carnaval',
    Holiday.firstMarch => 'Primero de marzo (Mărțișor)',
    Holiday.midsummer => 'Fiesta del solsticio de verano',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'San Nicolás',
  };
  @override
  String get treeBoxesTitle => 'Casillas siempre visibles';
  @override
  String get treeBoxesSubtitle =>
      'Una casilla al final de cada fila de la lista de archivos la marca con '
      'un clic; abrir una nota mantiene las marcas. Solo en el ordenador.';
  @override
  String get selectRowAction => 'Seleccionar';
  @override
  String get selectAllInFolderAction =>
      'Seleccionar todos los archivos de la carpeta';
  @override
  String get deselectInFolderAction =>
      'Deseleccionar los archivos de la carpeta';
  @override
  String get selectionCloseTooltip => 'Deseleccionar todo';
  @override
  String get deletedMessage => 'Eliminado';
  @override
  String deleteForeverConfirm(String name) =>
      '$name se eliminará permanentemente';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Eliminar también la nota que lo describe'
      : 'Eliminar también las $count notas que lo describen';

  @override
  String get deleteFileOnly => 'Eliminar solo el archivo';
  @override
  String get chooseDestination => 'Elegir el destino';
  @override
  String get libraryRoot => 'Raíz de la biblioteca';
  @override
  String moveTitle(String name) => 'Mover $name';
  @override
  String headingLevelLabel(int level) => 'Título nivel $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Aún no hay nota rápida. Elige una existente o crea una nueva: la '
      'nota rápida se abre aquí.';
  @override
  String get quickNoteChooseAction => 'Elegir una nota…';
  @override
  String get quickNoteCreateAction => 'Crear una nota nueva…';
  @override
  String get quickNoteNewTitle => 'Nueva nota rápida';
  @override
  String get quickNotePickerTitle => 'Elegir la nota rápida';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nueva carpeta';
  @override
  String get folderPickerEmpty => 'Aún no hay carpetas';
  @override
  String get folderPickerFilter => 'Filtrar carpetas';
  @override
  String get listFolderTitle => 'Carpeta de listas';
  @override
  String get attachmentsFolderTitle => 'Carpeta de adjuntos';

  // Trash (M1).
  @override
  String get trashEmpty => 'La papelera está vacía';
  @override
  String get trashFilterHint => 'Filtrar por nombre';
  @override
  String get trashNoMatches => 'Sin coincidencias';
  @override
  String get trashEmptyAction => 'Vaciar la papelera';
  @override
  String get trashEmptyConfirm =>
      'Esto borra permanentemente todo lo que hay en la papelera, '
      'incluidos los elementos que Niman no puso ahí.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name se eliminará permanentemente (sin restauración)';
  @override
  String get trashDeletePermanently => 'Eliminar permanentemente';
  @override
  String get trashActionFailed => 'No se pudo restaurar ni eliminar la nota';
  @override
  String get trashEmptyFailed => 'No se pudo vaciar la papelera';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Abre una carpeta de notas Markdown como tu biblioteca';
  @override
  String get openLibraryExisting => 'Abrir existente';
  @override
  String get openLibraryCreate => 'Crear nueva';
  @override
  String get openLibraryCreateTitle => 'Crear una biblioteca nueva';
  @override
  String get openLibraryFolderName => 'Nombre de la carpeta';
  @override
  String get openLibraryChooseFolder => 'Elegir la carpeta de la biblioteca';
  @override
  String get openLibraryNoneInDocuments =>
      'Todavía no hay ninguna biblioteca aquí: crea una.';
  @override
  String get openLibraryChooseParent =>
      'Elegir la carpeta en la que se creará la biblioteca';
  @override
  String get openLibraryUnsupported =>
      'Esa carpeta no está soportada. Elige una carpeta del almacenamiento '
      'del dispositivo.';
  @override
  String get indexingTitle => 'Indexando…';
  @override
  String get indexingPartial =>
      'Aún se está indexando: los resultados pueden estar incompletos.';
  @override
  String indexingCount(int done, int total) => '$done de $total notas';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Tus bibliotecas';
  @override
  String get libraryUnreachable => 'No accesible';
  @override
  String get libraryOpenedToday => 'Abierta hoy';
  @override
  String get libraryOpenedYesterday => 'Abierta ayer';
  @override
  String libraryOpenedDaysAgo(int days) => 'Abierta hace $days días';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Abierta el $d/$m/${when.year}';
  }

  @override
  String get libraryOpenNow => 'Abrir ahora';
  @override
  String get switchLibraryTitle => 'Cambiar de biblioteca';
  @override
  String get libraryForget => 'Olvidar';
  @override
  String libraryForgetTitle(String name) => '¿Olvidar «$name»?';
  @override
  String get libraryForgetExplained =>
      'Sale de esta lista. La carpeta, las notas y los ajustes de la '
      'biblioteca se quedan donde están, y al abrirla vuelve a aparecer.';

  @override
  String get libraryForgetOpenExplained =>
      'Esta biblioteca está abierta ahora: se cierra primero y luego sale '
      'de la lista. La carpeta, las notas y los ajustes de la biblioteca '
      'que contiene quedan intactos, y volver a abrirla la recupera.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Conceder el acceso a los archivos';
  @override
  String get storageAccessNeeded =>
      'Sin el «acceso a todos los archivos», Niman no puede leer tus '
      'notas. Concedérmelo para abrir una biblioteca.';
  @override
  String get storageAccessExplained =>
      'Niman lee tus notas como archivos ordinarios, por lo que Android '
      'debe permitirle el acceso a todos los archivos. No se sube nada, '
      'y solo se lee la carpeta de la biblioteca que elijas.';
  @override
  String folderAccessDenied(Object error) =>
      'El sistema no dio acceso a la carpeta: $error';
  @override
  String folderPickFailed(Object error) =>
      'No se pudo elegir la carpeta: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Ruta de la biblioteca';
  @override
  String get reindexTitle => 'Reindexar ahora';
  @override
  String get reindexDone => 'Reindexación completada';
  @override
  String get reindexFailed => 'No se pudo volver a leer la biblioteca';
  @override
  String get closeLibraryTitle => 'Cerrar la biblioteca';
  @override
  String get exportLogTitle => 'Exportar el registro de depuración';
  @override
  String get exportLogSubtitle =>
      'Guarda los eventos registrados en un archivo a tu elección';
  @override
  String get exportLogEmpty => 'El búfer del registro de depuración está vacío';
  @override
  String get quickNoteUnset => 'Aún no fijada';
  @override
  String exportLogDone(Object target) =>
      'Registro de depuración exportado a $target';
  @override
  String exportLogFailed(Object error) => 'Error al exportar: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'No se encontró ninguna palabra completa «$term»';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '$occurrences ocurrencia(s) de «$term» reemplazadas en $notes '
      'nota(s)';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped nota(s) abierta(s) omitidas)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'No hay ninguna palabra completa exacta «$term» '
      '${only == null ? 'encontrada' : 'encontrada en $only'}';
  @override
  String get replaceScopeWholeLibrary => 'toda la biblioteca';
  @override
  String replaceScopeNote(String note) => 'en $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'en 1 nota' : 'en $count notas';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (no se pudo escribir 1 nota)'
      : ' (no se pudieron escribir $count notas)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versión';
  @override
  String get changelogTitle => 'Registro de cambios';
  @override
  String get changelogEmpty => 'No hay entradas de registro disponibles';
  @override
  String get changelogProjectsNotice =>
      'Los proyectos están en pleno desarrollo: su funcionamiento '
      'todavía puede cambiar en próximas actualizaciones.';

  @override
  String changelogWhatsNew(String version) =>
      'Novedades en la versión $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historial';
  @override
  String get noteMenuTooltip => 'Acciones de la nota';
  @override
  String get historyCurrentVersion => 'Versión actual';
  @override
  String get historyCurrentSubtitle => 'La nota tal como está ahora';
  @override
  String get historyToday => 'Hoy';
  @override
  String get historyYesterday => 'Ayer';
  @override
  String get historyReasonSession => 'antes de editar';
  @override
  String get historyReasonInterval => 'durante la edición';
  @override
  String get historyReasonRestore => 'antes de restaurar';
  @override
  String get historyReasonSync => 'antes de sincronizar';
  @override
  String get historyReasonReplace => 'antes de reemplazar';
  @override
  String get historyReasonExternal => 'cambiada fuera de Niman';
  @override
  String get historyReasonUnknown => 'recuperada';
  @override
  String get historySyncBase => 'base de sincronización';
  @override
  String get historyEmpty =>
      'Aún no hay versiones. Niman guarda una cuando empiezas a editar la '
      'nota y luego, como mucho, una cada pocos minutos mientras escribes.';
  @override
  String historyKept(int kept, int limit) => '$kept de $limit versiones';
  @override
  String get historyBaseKept =>
      'La base de sincronización se conserva aunque supere el límite.';
  @override
  String get historyOff =>
      'El historial está desactivado en esta biblioteca '
      '(Ajustes, Papelera y cronología).';
  @override
  String get historyKeepAction => 'Conservar esta versión…';
  @override
  String get historyKeepTitle => 'Conservar esta versión como';
  @override
  String historyKeptDone(String name) => 'Conservada como "$name"';
  @override
  String get historyReasonKept => 'conservada a mano';
  @override
  String get historyKeptRelease => 'Dejar de conservar';
  @override
  String get historyCompareTooltip => 'Comparar dos versiones';
  @override
  String get historyCompareAction => 'Comparar';
  @override
  String get historyComparePick => 'Elige dos versiones para comparar';
  @override
  String get historyCompareVersionsSubtitle =>
      'Qué cambió de la versión más antigua a la más reciente';
  @override
  String get historyLoadFailed => 'No se pudo leer el historial';
  @override
  String get historyCompareSubtitle => 'Comparada con la versión actual';
  @override
  String get historyTabChanges => 'Cambios';
  @override
  String get historyTabVersion => 'Versión';
  @override
  String get historyNoChanges => 'El mismo texto que la versión actual.';
  @override
  String get historyRestoreAction => 'Restaurar esta versión';
  @override
  String historyRestoreConfirmTitle(String when) =>
      '¿Restaurar la versión de $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Antes se guarda el texto actual en el historial, así que siempre '
      'puedes volver atrás.';
  @override
  String get historyRestoreConfirm => 'Restaurar';
  @override
  String historyRestored(String when) => 'Versión de $when restaurada';
  @override
  String get historyRestoreFailed => 'No se pudo restaurar la versión';
  @override
  String get actionUndo => 'Deshacer';
  @override
  String diffLineRange(int start, int end) => 'Líneas $start–$end';
  @override
  String diffLineSingle(int line) => 'Línea $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 línea sin cambios' : '$count líneas sin cambios';
  @override
  String get historyTakeHunk => 'Restaurar aquí';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Restaurar 1 cambio' : 'Restaurar $count cambios';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Los cambios elegidos vuelven al texto de esta versión. La nota tal como '
      'está ahora se conserva antes como versión, así que puedes deshacerlo.';
  @override
  String get historyNoteChangedReloaded =>
      'La nota cambió mientras estabas aquí: la comparación se ha actualizado.';
  @override
  String get historyVersionsTitle => 'Versiones que conservar';
  @override
  String get historyVersionsSubtitle => 'Para cada nota';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Ninguna' : '$count';
  @override
  String get historyIntervalTitle => 'Nueva versión como máximo cada';
  @override
  String get historyIntervalSubtitle =>
      'Mientras escribes; empezar a editar una nota siempre guarda una';
  @override
  String get historyIntervalOff => 'No se conserva ninguna versión';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcripción';
  @override
  String get transcriptionModelTitle => 'Modelo';
  @override
  String get transcriptionModelNone => 'Ninguno';
  @override
  String get transcriptionLanguageTitle => 'Idioma';
  @override
  String get transcriptionLanguageSubtitle =>
      'El idioma que se habla en tus grabaciones. Indicarlo es más preciso '
      'que detectarlo.';
  @override
  String transcriptionLanguageApp(String language) => 'Como la app ($language)';
  @override
  String get transcriptionLanguageDetect => 'Detectar automáticamente';
  @override
  String get transcriptionModelsTitle => 'Modelos de transcripción';
  @override
  String transcriptionModelsUsed(String size) => '$size en uso';
  @override
  String get transcriptionModelsInstalled => 'Descargados';
  @override
  String get transcriptionModelsDownloading => 'Descargando';
  @override
  String get transcriptionModelsAvailable => 'Disponibles';
  @override
  String get transcriptionModelsFooter =>
      'Los modelos se quedan en el almacenamiento de la app en este '
      'dispositivo. No se copian a la biblioteca ni se sincronizan.';
  @override
  String get transcriptionModelDefault => 'Predeterminado';
  @override
  String get transcriptionModelSlow => 'Lento';
  @override
  String get transcriptionModelHintTiny => 'El más rápido, el menos preciso';
  @override
  String get transcriptionModelHintBase =>
      'Buen equilibrio entre velocidad y precisión';
  @override
  String get transcriptionModelHintSmall => 'Más preciso, unas 3× más lento';
  @override
  String get transcriptionModelHintMedium =>
      'Muy preciso, lento en un teléfono';
  @override
  String get transcriptionModelHintLarge =>
      'El más preciso, necesita mucha memoria';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      '¿Eliminar el modelo $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Libera $size. Puedes volver a descargar el modelo más adelante.';
  @override
  String get downloadFailed =>
      'No se pudo descargar. Comprueba la conexión y vuelve a intentarlo.';
  @override
  String get actionRetry => 'Reintentar';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Conexión perdida, reintentando…';
  @override
  String downloadPaused(String progress) => 'En pausa en $progress';
  @override
  String get actionResume => 'Reanudar';
  @override
  String get audioTranscribe => 'Transcribir';
  @override
  String get audioTrim => 'Recortar';
  @override
  String get audioTrimWavOnly => 'Solo se pueden recortar los clips WAV';
  @override
  String get audioTrimFailed => 'No se pudo recortar el clip.';
  @override
  String get audioTrimReplaced =>
      'Reemplazado. El clip anterior está en la papelera.';
  @override
  String get audioTranscriptNote => 'Guardar la transcripción como nota';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name ya existe. ¿Reemplazarla?';
  @override
  String get audioTranscriptNoteFailed => 'No se pudo guardar la nota.';
  @override
  String get audioTranscribeUnsupported =>
      'Solo grabaciones WAV en este dispositivo';
  @override
  String get transcriptionQueued => 'En cola';
  @override
  String get transcriptionPreparing => 'Preparando el audio…';
  @override
  String transcriptionRunning(int percent) => 'Transcribiendo… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Descargando $model · $percent %';
  @override
  String get transcriptionSaved => 'Transcripción añadida a la descripción';
  @override
  String get transcriptionNoSpeech => 'No se reconoció voz en esta grabación';
  @override
  String get transcriptionFailed => 'No se pudo transcribir';
  @override
  String get transcriptionPickModelTitle => 'Elige un modelo';
  @override
  String get transcriptionPickModelBody =>
      'La transcripción se hace en este dispositivo y la grabación nunca se '
      'sube. El modelo se descarga una sola vez.';
  @override
  String get transcriptionPickModelAction => 'Descargar y transcribir';
  @override
  String get transcriptionModelRecommended => 'Recomendado';
  @override
  String get transcriptionExistingTitle =>
      'Esta grabación ya tiene una descripción';
  @override
  String get transcriptionExistingBody =>
      '¿Reemplazarla por la transcripción o añadir la transcripción debajo?';
  @override
  String get transcriptionAppend => 'Añadir debajo';
  @override
  String get transcriptionReplace => 'Reemplazar';
  @override
  String get settingsSectionSync => 'Sincronización';
  @override
  String get syncNotConfigured => 'Sin configurar en esta biblioteca';
  @override
  String get syncNeverSynced => 'Nunca sincronizada';
  @override
  String syncLastSynced(String when) => 'Sincronizada $when';
  @override
  String get syncRunning => 'Sincronizando…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteca $library';
  @override
  String get syncUrlLabel => 'Dirección de la carpeta';
  @override
  String get syncUrlRequired => 'Introduce la dirección del servidor';
  @override
  String get syncUrlHint =>
      'La carpeta debe existir. Copia la dirección tal como la '
      'muestra el servidor.';
  @override
  String get syncBackendWebdav => 'Servidor WebDAV';
  @override
  String get syncBackendFolder => 'Carpeta local';
  @override
  String get syncFolderLabel => 'Carpeta';
  @override
  String get syncFolderChoose => 'Elegir una carpeta…';
  @override
  String get syncFolderHint =>
      'Una carpeta de este dispositivo que otra herramienta mantiene '
      'sincronizada — Syncthing, Dropbox, OneDrive, Google Drive. La '
      'biblioteca se sincroniza con ella como con un servidor.';
  @override
  String get syncFolderRequired => 'Elige primero una carpeta';
  @override
  String get syncHttpWarning =>
      'Conexión sin cifrar: está bien en una VPN o en tu red '
      'local.';
  @override
  String get syncUserLabel => 'Usuario';
  @override
  String get syncUserHint =>
      'Déjalo vacío si el servidor no pide credenciales.';
  @override
  String get syncPasswordLabel => 'Contraseña';
  @override
  String get syncPasswordHint =>
      'Se guarda en el llavero de este dispositivo, nunca en los '
      'archivos de la biblioteca.';
  @override
  String get syncPasswordKeepHint =>
      'Déjala vacía para mantener la contraseña guardada.';
  @override
  String get syncShowPassword => 'Mostrar contraseña';
  @override
  String get syncHidePassword => 'Ocultar contraseña';
  @override
  String get syncTestAction => 'Probar conexión';
  @override
  String get syncTesting => 'Probando…';
  @override
  String get syncRetargetWarning =>
      'Con otra dirección u otro usuario, la próxima '
      'sincronización empieza de nuevo como la primera.';
  @override
  String get syncTestOk => 'La conexión funciona';
  @override
  String get syncModeFull => 'Modo completo';
  @override
  String get syncModeCompatible => 'Modo compatible';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lectura, escritura y borrado';
  @override
  String get syncCapEtags => 'Huellas de archivo (ETags)';
  @override
  String get syncCapNoEtags => 'Sin huellas de archivo (ETags)';
  @override
  String get syncCapNoEtagsDetail =>
      'Compara tamaño y fecha; ante la duda, vuelve a descargar';
  @override
  String get syncCapGuarded => 'Escrituras protegidas';
  @override
  String get syncCapUnguarded => 'Escrituras sin protección';
  @override
  String get syncCapUnguardedDetail =>
      'Comprueba el archivo en el servidor justo antes de '
      'escribir';
  @override
  String get syncCapMove => 'Renombra sin volver a subir';
  @override
  String get syncCapNoMove => 'Sin renombrado en el servidor';
  @override
  String get syncCapNoMoveDetail =>
      'Un renombrado se convierte en un borrado y una nueva '
      'subida';
  @override
  String get syncCompatibleNote =>
      'En modo compatible la sincronización funciona igual, con '
      'algunas peticiones más.';
  @override
  String get syncTestInvalidUrl => 'Dirección no válida';
  @override
  String get syncTestInvalidUrlHint =>
      'Escribe una dirección http:// o https://, sin usuario ni '
      'contraseña dentro.';
  @override
  String get syncTestOffline => 'Servidor no accesible';
  @override
  String get syncTestOfflineHint =>
      '¿Está activa la VPN? Una dirección 10.x o 192.168.x solo '
      'funciona desde la misma red.';
  @override
  String get syncTestAuth => 'Usuario o contraseña rechazados';
  @override
  String get syncTestAuthHint => 'Revísalos y vuelve a probar.';
  @override
  String get syncTestNotFound => 'La carpeta no existe';
  @override
  String get syncTestNotFoundHint =>
      'Créala en el servidor o corrige la dirección.';
  @override
  String get syncTestUnsupported => 'No es una carpeta WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'El servidor responde, pero no como WebDAV.';
  @override
  String get syncTestFailed => 'La prueba no funcionó';
  @override
  String get syncSaveFailed =>
      'La configuración no se ha guardado: aquí no se ha podido guardar la '
      'contraseña.';
  @override
  String get syncTestCertificate => 'El certificado no es de confianza';
  @override
  String get syncTestCertificateHint =>
      'No se puede verificar el certificado. Confía en él solo si su huella '
      'coincide con la que muestra el servidor.';
  @override
  String get syncCertTrustTitle => '¿Confiar en este certificado?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'No se puede verificar el certificado de $host.\n\nHuella '
      'SHA-256:\n$fingerprint\n\nConfía en él solo si es el certificado '
      'que esperas. Niman acepta solo este certificado para este destino '
      'y ningún otro.';
  @override
  String get syncCertTrustAction => 'Confiar en este certificado';
  @override
  String get syncCertTrustedTitle => 'Certificado de confianza';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => '¿Olvidar este certificado?';
  @override
  String get syncCertForgetBody =>
      'Este destino se vuelve a probar contra el almacén de certificados del '
      'dispositivo y un certificado autofirmado tendrá que confirmarse una vez '
      'más. Nada más cambia.';
  @override
  String get syncCertForgetAction => 'Olvidar';
  @override
  String get syncNowAction => 'Sincronizar ahora';
  @override
  String get syncSectionServer => 'Servidor';
  @override
  String get syncServerRow => 'Dirección, usuario y contraseña';
  @override
  String get syncRetestTitle => 'Probar de nuevo el servidor';
  @override
  String syncProbedAgo(String when) => 'Última prueba: $when';
  @override
  String get syncDisconnectTitle => 'Desconectar esta biblioteca';
  @override
  String get syncDisconnectSubtitle =>
      'Los archivos se quedan aquí y en el servidor';
  @override
  String get syncDisconnectConfirmTitle => '¿Desconectar la sincronización?';
  @override
  String get syncDisconnectConfirmBody =>
      'Esta biblioteca deja de sincronizarse en este '
      'dispositivo. No se elimina ningún archivo, ni aquí ni en '
      'el servidor. Si la vuelves a conectar, la primera '
      'sincronización empieza de nuevo.';
  @override
  String get syncDisconnectConfirm => 'Desconectar';
  @override
  String get syncFirstTitle => 'Primera sincronización';
  @override
  String get syncFirstIntro =>
      'He comparado la biblioteca con la carpeta del servidor:';
  @override
  String get syncFirstUpload => 'Por subir';
  @override
  String get syncFirstDownload => 'Por descargar';
  @override
  String get syncFirstBoth => 'En ambos lados';
  @override
  String get syncFirstBothHint =>
      'Iguales: sin transferencia. Distintos: por resolver';
  @override
  String get syncFirstNoDelete =>
      'La primera sincronización no elimina nada, ni aquí ni en '
      'el servidor.';
  @override
  String get syncStartAction => 'Empezar';
  @override
  String syncMassTrashTitle(int count) =>
      '¿Mover $count archivos a la papelera?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Faltan en el servidor $count de los $total archivos '
      'sincronizados. Suele indicar una dirección errónea, un '
      'disco del NAS sin montar o una carpeta vaciada por error.';
  @override
  String get syncMassTrashHint =>
      'Si de verdad los eliminaste en otro dispositivo, '
      'confirma: aquí van a la papelera.';
  @override
  String get syncMassTrashConfirm => 'Mover a la papelera';
  @override
  String syncMassDeleteTitle(int count) =>
      '¿Eliminar $count archivos del servidor?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Faltan aquí $count de los $total archivos sincronizados. '
      'Si no los eliminaste tú, cancela y revisa la carpeta de '
      'la biblioteca.';
  @override
  String get syncMassDeleteConfirm => 'Eliminar del servidor';
  @override
  String get syncStageConnecting => 'Conectando con el servidor…';
  @override
  String get syncStageComparing => 'Comparando con el servidor…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sincronizando · $done de $total';
  @override
  String get syncStatusWarnings => 'Sincronizada con avisos';
  @override
  String syncConflictsHeader(int count) =>
      'Modificados aquí y en el servidor · $count';
  @override
  String get syncConflictHint => 'No se tocó ninguna de las dos versiones';
  @override
  String get syncResolveAction => 'Resolver';
  @override
  String syncFailuresHeader(int count) => 'Sin sincronizar · $count';
  @override
  String get syncFailuresHint => 'Se reintentan en la próxima sincronización';
  @override
  String get syncAbortAuth => 'El servidor rechazó la contraseña';
  @override
  String get syncAbortMissingPassword => 'No hay contraseña guardada';
  @override
  String get syncAbortOffline => 'Servidor no accesible';
  @override
  String get syncAbortRemoteMissing => 'La carpeta del servidor ya no está';
  @override
  String get syncAbortUnsupported => 'El servidor ya no funciona como WebDAV';
  @override
  String get syncAbortFailed => 'La sincronización no funcionó';
  @override
  String get syncAbortNotConfirmed => 'Sincronización cancelada';
  @override
  String get syncAbortNothingTouched =>
      'No se tocó ningún archivo. Tus cambios se quedan aquí '
      'hasta la próxima sincronización correcta.';
  @override
  String syncLastSuccess(String when) =>
      'Última sincronización correcta: $when';
  @override
  String get syncNoSuccessYet => 'Aún no hay ninguna sincronización correcta';
  @override
  String get syncUpdatePasswordAction => 'Actualizar contraseña';
  @override
  String get syncRetryAction => 'Reintentar';
  @override
  String get syncOpenSettingsAction => 'Ajustes';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sincronizada · 1 archivo eliminado en otro lugar está en '
            'la papelera'
      : 'Sincronizada · $count archivos eliminados en otro lugar '
            'están en la papelera';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sincronizada · 1 conflicto por resolver'
      : 'Sincronizada · $count conflictos por resolver';
  @override
  String get syncShowAction => 'Mostrar';
  @override
  String get syncConflictTitle => 'Resolver conflicto';
  @override
  String get syncConflictBinary =>
      'No es un archivo de texto: elige qué copia conservar.';
  @override
  String get syncConflictKeepNote =>
      'La copia que no conserves queda en el historial de la '
      'nota.';
  @override
  String get syncKeepLocal => 'Conservar la de este dispositivo';
  @override
  String get syncKeepRemote => 'Conservar la del servidor';
  @override
  String get syncConflictLoadFailed => 'No se pudieron leer las dos versiones';
  @override
  String get syncResolveFailed => 'No se pudo resolver el conflicto';
  @override
  String get syncResolved => 'Conflicto resuelto';
  @override
  String get syncConflictMoved =>
      'Una de las versiones cambió mientras tanto: el conflicto se ha vuelto '
      'a leer, elige de nuevo.';
  @override
  String get syncSectionWhen => 'Cuándo sincronizar';
  @override
  String get syncAutoTitle => 'Automáticamente';
  @override
  String get syncAutoSubtitle => 'Tras los cambios, al abrir y a intervalos';
  @override
  String get syncIntervalTitle => 'Comprobar el servidor cada';
  @override
  String get syncIntervalSubtitle => 'Solo con la app abierta';
  @override
  String get syncIntervalDialogBody =>
      'Para ver los cambios hechos en otros dispositivos mientras la app está '
      'abierta. Con «Nunca», solo tras los cambios y al abrir.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minuto' : '$count minutos';
  @override
  String get syncIntervalNever => 'Nunca';
  @override
  String get syncWifiOnlyTitle => 'Solo con Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Con datos móviles, sincroniza solo a mano';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 cambio en espera' : '$count cambios en espera';
  @override
  String syncRetryIn(String wait) => 'nuevo intento en $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Esperando al Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Esperando la conexión';
  @override
  String get syncMobileDataHint =>
      '«Sincronizar ahora» usa datos móviles igualmente.';
  @override
  String get syncQueueKeptHint =>
      'Los cambios se quedan aquí, aunque cierres la app, y salen solos '
      'cuando el servidor responde.';
  @override
  String get syncAutoPaused => 'Sincronización automática en pausa';
  @override
  String get syncPausedAuthHint =>
      'Se reanuda cuando actualizas la contraseña o sincronizas a mano.';
  @override
  String get syncPausedServerHint =>
      'Se reanuda cuando corriges la dirección o sincronizas a mano.';
  @override
  String get syncPausedConfirmHint =>
      '«Sincronizar ahora» muestra qué se eliminaría y pide confirmación.';
  @override
  String get syncNeedsConfirmation => 'Esperando tu confirmación';
  @override
  String get syncMergeIntro =>
      'Los cambios que no se superponen ya están unidos; elige qué conservar '
      'donde sí se superponen.';
  @override
  String get syncMergeClean =>
      'Las dos versiones se unen solas: no hay nada que se superponga.';
  @override
  String get syncMergeNoBase =>
      'No hay una versión común sobre la que fusionar: eliges tú en cada '
      'punto en que las dos copias difieren.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Superposición $index de $total';
  @override
  String get syncMergeFromLocal => 'De este dispositivo';
  @override
  String get syncMergeFromRemote => 'Del servidor';
  @override
  String get syncMergeRemovedLines => 'Líneas eliminadas';
  @override
  String get syncMergeAbsentLines => 'No está en esta copia';
  @override
  String get syncMergeKeepLocal => 'Las mías';
  @override
  String get syncMergeKeepRemote => 'Del servidor';
  @override
  String get syncMergeKeepBoth => 'Ambas';
  @override
  String get syncMergeSave => 'Guardar la unión';
  @override
  String get syncMergeKeepWhole => 'O conserva una copia entera';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Omitir';
  @override
  String get welcomeNext => 'Siguiente';
  @override
  String get welcomeBack => 'Atrás';
  @override
  String get welcomeStart => 'Empezar a escribir';
  @override
  String get welcomeClose => 'Cerrar';
  @override
  String get welcomeNotesTitle => 'Tus notas son archivos';
  @override
  String get welcomeNotesBody =>
      'Una nota es un archivo .md, en las carpetas que elijas. Sin '
      'cuenta y sin un formato nuestro: siguen siendo tuyas también sin '
      'Niman, y se sincronizan con tu servidor.';
  @override
  String get welcomeModesTitle => 'Escribe como prefieras';
  @override
  String get welcomeModesBody =>
      'Ve la nota con su formato mientras la escribes, o escribe su '
      'Markdown. Con [[ enlazas otra nota; las fórmulas y los diagramas '
      'se dibujan solos.';
  @override
  String get welcomeKindsTitle => 'Una nota puede ser algo más';
  @override
  String get welcomeKindsBody =>
      'Una lista de la compra, un tablero, un mazo de tarjetas, una '
      'presentación. Cambia la forma de verla: el archivo sigue siendo '
      'una nota.';
  @override
  String get welcomeWorkTitle => 'Saca adelante algo grande';
  @override
  String get welcomeWorkBody =>
      'Un proyecto reúne una novela, un curso, una tesis o un software. '
      'En una pizarra colocas notas e imágenes y las unes con flechas.';
  @override
  String get welcomeReadTitle => 'Lee y estudia';
  @override
  String get welcomeReadBody =>
      'Los PDF, los libros y los cómics se abren donde los dejaste. Lo '
      'que subrayas va a una nota, y puede convertirse en tarjetas para '
      'repasar.';
  @override
  String get welcomeDaysTitle => 'Sigue el hilo de tus días';
  @override
  String get welcomeDaysBody =>
      'Tareas con fechas y recordatorios, una nota al día en el diario, '
      'los eventos en el calendario. Inicio reúne lo que necesitas hoy.';
  @override
  String get welcomeQuestionTitle => '¿Has escrito Markdown antes?';
  @override
  String get welcomeQuestionNote =>
      'Esto solo decide cómo arranca la app. Puedes activar o '
      'desactivar cualquier editor en Ajustes → Editor cuando '
      'quieras.';
  @override
  String get welcomeAnswerNone => 'Nunca';
  @override
  String get welcomeAnswerNoneHint =>
      'El editor en vivo, y la fuente Markdown no se ofrece hasta '
      'que la actives.';
  @override
  String get welcomeAnswerSome => 'Un poco';
  @override
  String get welcomeAnswerSomeHint =>
      'El editor en vivo abre las notas; la fuente Markdown está a '
      'un interruptor.';
  @override
  String get welcomeAnswerFluent => 'Todo el tiempo';
  @override
  String get welcomeAnswerFluentHint =>
      'La fuente Markdown, tal como viene la app.';
  @override
  String get welcomeTourOffer => 'Enséñame la app';
  @override
  String get welcomeTourOfferNote =>
      'El recorrido empieza cuando tu primera biblioteca esté '
      'abierta y señala los controles reales.';
  @override
  String get welcomeDeckCommand => 'Lo que Niman puede hacer';
  @override
  String get welcomeTourCommand => 'Hacer el recorrido';
  @override
  String get tourDone => 'Hecho';
  @override
  String get tourOfferTitle => '¿Te doy una vuelta?';
  @override
  String get tourOfferBody =>
      'Unos pasos por la app, señalando los controles reales. '
      'Puedes parar en cualquier paso y retomarlo luego desde la '
      'paleta de comandos.';
  @override
  String get tourOfferYes => 'Muéstrame';
  @override
  String get tourOfferNo => 'Ahora no';
  @override
  String get tourTreeTitle => 'Tu biblioteca';
  @override
  String get tourTreeBody =>
      'Esta es la carpeta que elegiste, carpeta por carpeta. Todo '
      'lo que le hagas a un archivo fuera de Niman aparece aquí en '
      'cuanto llega.';
  @override
  String get tourCreateTitle => 'Crear una nota';
  @override
  String get tourCreateBody =>
      'Notas, listas, notas de voz, plantillas, carpetas y la nota rápida '
      'empiezan todas aquí.';
  @override
  String get tourNoteTitle => 'Una nota a la vez';
  @override
  String get tourNoteBody =>
      'La nota en pantalla; las que abriste se quedan en pestañas '
      'encima, y un segundo panel puede abrirse a su lado en una '
      'ventana ancha.';
  @override
  String get tourModesTitle => 'Tres formas de escribir';
  @override
  String get tourModesBody =>
      'Escribe la fuente Markdown, escríbela tal como se lee, o '
      'léela — este interruptor es por nota, y el ajuste de la '
      'biblioteca decide qué se abre.';
  @override
  String get tourToolbarTitle => 'La barra de herramientas';
  @override
  String get tourToolbarBody =>
      'Formato en la línea en la que estás, y las mismas acciones '
      'con el clic derecho. Cada construcción que Niman lee está en '
      'la chuleta.';
  @override
  String get tourCheatsheetTitle => 'Cada construcción, escrita al lado';
  @override
  String get tourCheatsheetBody =>
      'Esta es la chuleta. Cada ejemplo se puede copiar, e Insertar '
      'lo pone en la nota que tengas abierta.';
  @override
  String get tourCheatsheetOpen => 'Abrirla';
  @override
  String get tourDockTitle => 'Esquema, etiquetas, historial';
  @override
  String get tourDockBody =>
      'El esquema de la nota, sus etiquetas y sus versiones '
      'pasadas, al lado. En el móvil el menú de la nota abre los '
      'mismos tres.';
  @override
  String get tourLibraryTitle => 'El menú de la biblioteca';
  @override
  String get tourLibraryBody =>
      'Tu biblioteca aparece con su nombre al principio de la barra. Su '
      'menú abre otra biblioteca, muestra la sincronización, importa una '
      'carpeta y cierra esta.';
  @override
  String get tourPlacesBody =>
      'Inicio, Notas, Tareas, Diario, Libros, Estudio, Proyectos y '
      'Estadísticas, cada uno con su nombre. Un clic derecho en uno abre '
      'su menú: abrirlo al lado de tus notas, o ocultarlo de la barra.';
  @override
  String get tourBarBody =>
      'Los cuatro lugares que más usas; Ajustes → Navegación los elige. '
      'Los demás están en Más.';
  @override
  String get tourColumnTitle => 'Una columna para cada lugar';
  @override
  String get tourColumnBody =>
      'Junto a las notas, cada lugar tiene su propia columna: el árbol de '
      'Notas, las vistas de Tareas, el mes del Diario, las estanterías de '
      'Libros, los mazos de Estudio. Pulsar el lugar en el que estás la '
      'muestra o la oculta.';
  @override
  String get tourSearchBody =>
      'Notas, tareas, comandos y ajustes en una sola búsqueda: escribe '
      'para saltar a uno, o para ejecutarlo.';
  @override
  String get tourCreatePhoneBody =>
      'El + abre la hoja Nuevo: una nota, una tarea, un evento, la '
      'entrada de hoy del diario y el resto. Mantenido pulsado, hace lo '
      'propio del lugar.';
  @override
  String get tourMoreBody =>
      'Los lugares que la barra deja fuera, luego la biblioteca — '
      'cambiar, sincronización, importar, papelera — y los Ajustes.';
  @override
  String get tourNotePhoneBody =>
      'La nota en pantalla. Las notas que abriste siguen abiertas: el '
      'número de su barra abre la lista.';
  @override
  String welcomePageOf(int page, int of) => '$page de $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Marcar las casillas anidadas';
  @override
  String get cascadeChecklistSubtitle =>
      'Marcar una casilla marca las que están anidadas debajo. '
      'Desmarcarla las deja como están.';
  @override
  String get linkPreviewTitle => 'Vista previa de enlaces';
  @override
  String get linkPreviewSubtitle =>
      'Pasa el ratón por un enlace en la lectura, o mantén Ctrl (⌘ en Mac) '
      'sobre uno en el editor, para ver la nota a la que apunta en una '
      'tarjeta pequeña. En una pantalla táctil, mantén pulsado un enlace en '
      'la lectura.';
  @override
  String get linkPreviewOpen => 'Abrir';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Reconstruir el índice';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => '¿Querías decir $fix?';
  @override
  String get templateHintNoFix =>
      'No se ofrece ninguna corrección: el texto se deja como está escrito.';
  @override
  String get templateHintFixAction => 'Corregir';
  @override
  String get templateHintDismissAction => 'Descartar';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problema en esta plantilla'
      : '$count problemas en esta plantilla';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Títulos en $named';
  @override
  String wikilinkBlocksIn(String named) => 'Bloques en $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Títulos en toda la biblioteca';
  @override
  String get wikilinkBlocksEverywhere => 'Bloques en toda la biblioteca';
  @override
  String wikilinkPlacesIn(String named) => 'Ubicaciones en $named';
  @override
  String get wikilinkThisNote => 'esta nota';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ningún título coincide con «$query».';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Ningún bloque coincide con «$query».';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ninguna nota coincide con «$query».';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Ningún archivo coincide con «$query».';
  @override
  String get wikilinkNoHeading => 'esta nota no tiene un título con ese nombre';
  @override
  String get wikilinkNoBlock => 'esta nota no tiene un bloque con ese id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ninguna nota de la biblioteca tiene un título así';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ninguna nota de la biblioteca tiene un bloque con ese id';
  @override
  String get wikilinkNoNote =>
      'nada en la biblioteca tiene ese nombre ni ese alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Una página se elige, no se nombra de una lista: escribe su número.';
  @override
  String get wikilinkFooterMove => 'mover';
  @override
  String get wikilinkFooterOr => 'o';
  @override
  String get wikilinkFooterInsert => 'insertar';
  @override
  String get wikilinkFooterClose => 'cerrar';
  @override
  String get suggesterPageHint => 'escribe un número';
  @override
  String get suggesterChapterHint => 'nombra un archivo del libro';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'llaves de apertura sin cerrar: nada cierra este marcador';
  @override
  String get templateProblemEmptyPlaceholder =>
      'marcador vacío: no hay ningún nombre entre las llaves';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'marcador desconocido «$name»';
  @override
  String templateProblemAskNoLabel(String name) =>
      '«$name» no tiene etiqueta: no pregunta nada, y el marcador queda tal '
      'cual';
  @override
  String templateProblemCounterNoName(String name) =>
      '«$name» no tiene nombre: no cuenta nada, y el marcador queda tal cual';
  @override
  String templateProblemCursorFilters(String name) =>
      '«$name» no acepta filtros: el cursor no se coloca, y el marcador queda '
      'tal cual';
  @override
  String get templateProblemUnclosedQuote =>
      'comilla sin cerrar en el formato de fecha: todo lo que sigue se lee '
      'como '
      'texto normal';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'token de fecha desconocido «$token»';
  @override
  String get templateProblemEmptyFilter =>
      'filtro vacío: no hay ningún nombre después del «|»';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '«$filter» desplaza una fecha: solo $formats aceptan un desplazamiento, '
      'y '
      'solo antes de cualquier otro filtro';
  @override
  String templateProblemNotADateMove(String filter) =>
      '«$filter» no es un desplazamiento de fecha: un desplazamiento es un '
      'número y una unidad, como «+7d» o «-1w»';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '«$filter» se ajusta a $units, no a «$unit»';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '«$filter» necesita un número para su ancho, y «$argument» no lo es';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtro desconocido «$name»';
  @override
  String get diagramTitle => 'Diagrama';

  @override
  String get fullScreen => 'Pantalla completa';
  @override
  String get commandInsertDiagram => 'Insertar diagrama…';

  @override
  String get toolbarDiagram => 'Diagrama';

  @override
  String diagramAllKinds(int count) => 'Los $count tipos';

  @override
  String get diagramCommonKinds => 'Tipos habituales';

  @override
  String diagramOpensBuilder(String kind) => '$kind, abre el constructor';

  @override
  String diagramInsertsStarter(String kind) => '$kind, inserta una plantilla';

  @override
  String get diagramKindFlowchart => 'Diagrama de flujo';

  @override
  String get diagramHintFlowchart => 'Pasos y decisiones';

  @override
  String get diagramKindSequence => 'Secuencia';

  @override
  String get diagramHintSequence => 'Mensajes por turnos';

  @override
  String get diagramKindPie => 'Circular';

  @override
  String get diagramHintPie => 'Partes de un todo';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Tareas con fechas';

  @override
  String get diagramKindMindMap => 'Mapa mental';

  @override
  String get diagramHintMindMap => 'Ideas en torno a una raíz';

  @override
  String get diagramKindTimeline => 'Cronología';

  @override
  String get diagramHintTimeline => 'Hechos en orden';

  @override
  String get diagramKindClass => 'Clases';

  @override
  String get diagramHintClass => 'Tipos y relaciones';

  @override
  String get diagramKindState => 'Estados';

  @override
  String get diagramHintState => 'Estados y transiciones';

  @override
  String get diagramKindEr => 'Entidad-relación';

  @override
  String get diagramHintEr => 'Entidades y relaciones';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Personas y sistemas';

  @override
  String get diagramKindRequirement => 'Requisitos';

  @override
  String get diagramHintRequirement => 'Necesidades y su cobertura';

  @override
  String get diagramKindJourney => 'Recorrido del usuario';

  @override
  String get diagramHintJourney => 'Cómo fue una tarea';

  @override
  String get diagramKindGitGraph => 'Gráfico de Git';

  @override
  String get diagramHintGitGraph => 'Ramas y commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Tarjetas en columnas';

  @override
  String get diagramKindQuadrant => 'Cuadrante';

  @override
  String get diagramHintQuadrant => 'Puntos en dos ejes';

  @override
  String get diagramKindXyChart => 'Gráfico XY';

  @override
  String get diagramHintXyChart => 'Barras y líneas';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Flujos entre nodos';

  @override
  String get diagramKindBlock => 'Bloques';

  @override
  String get diagramHintBlock => 'Bloques en una cuadrícula';

  @override
  String get diagramKindPacket => 'Paquete';

  @override
  String get diagramHintPacket => 'Campos según sus bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Curvas sobre ejes';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Un árbol como áreas';

  @override
  String get diagramKindArchitecture => 'Arquitectura';

  @override
  String get diagramHintArchitecture => 'Servicios y enlaces';

  @override
  String get commandExpandSelection => 'Ampliar selección';

  @override
  String get commandShrinkSelection => 'Reducir selección';

  @override
  String get commandGoToHeading => 'Ir al título';

  @override
  String get commandGoToLine => 'Ir a la línea';

  @override
  String get commandNextHeading => 'Título siguiente';

  @override
  String get commandPreviousHeading => 'Título anterior';

  @override
  String get commandToggleFold => 'Alternar plegado';

  @override
  String get commandFoldAll => 'Plegar todo';

  @override
  String get commandUnfoldAll => 'Desplegar todo';

  @override
  String goToLineHint(int line, int lines) =>
      'Línea $line de $lines. Escribe un número de línea, o línea:columna.';

  @override
  String get commandInsertTemplate => 'Insertar plantilla';
  @override
  String get commandInsertColumns => 'Insertar columnas';

  @override
  String get commandInsertEisenhower => 'Insertar matriz de Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matriz de Eisenhower';

  @override
  String get commandInsertMindMap => 'Insertar mapa mental';

  @override
  String get commandConvertListToMindMap => 'Convertir la lista en mapa mental';
  @override
  String get commandMoveLineUp => 'Mover línea hacia arriba';
  @override
  String get commandMoveLineDown => 'Mover línea hacia abajo';
  @override
  String get commandDuplicateLineUp => 'Duplicar línea hacia arriba';
  @override
  String get commandDuplicateLineDown => 'Duplicar línea hacia abajo';
  @override
  String get commandDeleteLine => 'Eliminar línea';
  @override
  String get commandInsertLineBelow => 'Insertar línea debajo';
  @override
  String get commandInsertLineAbove => 'Insertar línea encima';
  @override
  String get commandSelectLine => 'Seleccionar línea';

  @override
  String get commandFormatTable => 'Dar formato a la tabla';
  @override
  String get commandGoToMatchingBracket => 'Ir al corchete correspondiente';
  @override
  String get commandToggleComment => 'Alternar comentario';
  @override
  String get commandJoinLines => 'Unir líneas';
  @override
  String get commandUpperCase => 'Transformar en mayúsculas';
  @override
  String get commandLowerCase => 'Transformar en minúsculas';
  @override
  String get commandTitleCase => 'Transformar en tipo título';
  @override
  String get commandSortLinesAscending => 'Ordenar líneas de forma ascendente';
  @override
  String get commandSortLinesDescending =>
      'Ordenar líneas de forma descendente';
  @override
  String get toolMindMapSubtitle =>
      'Reemplaza la lista del cursor por un mapa mental';

  @override
  String get toolMindMapNeedsList => 'El cursor no está en una lista';

  @override
  String get toolEisenhowerSubtitle =>
      'Una cuadrícula de tareas urgentes e importantes';

  @override
  String get eisenhowerUrgent => 'Urgente';

  @override
  String get eisenhowerNotUrgent => 'No urgente';

  @override
  String get eisenhowerImportant => 'Importante';

  @override
  String get eisenhowerNotImportant => 'No importante';

  @override
  String get toolNeedsEditor => 'La nota no está abierta en el editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Reconocimiento de texto';

  @override
  String get ocrIntro =>
      'Lee el texto de PDF escaneados e imágenes en una nota junto '
      'a ellos. Funciona en este dispositivo: el motor y cada '
      'idioma se descargan una sola vez, cuando hacen falta por '
      'primera vez.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Biblioteca del sistema';

  @override
  String get ocrEngineBundled => 'Incluido en la app';

  @override
  String get ocrEngineUnavailable => 'No hay motor para este dispositivo';

  @override
  String get ocrEngineDeleteTitle => '¿Eliminar el motor?';

  @override
  String get ocrQualityTitle => 'Calidad';

  @override
  String get ocrQualityFast => 'Rápida';

  @override
  String get ocrQualityBest => 'Mejor';

  @override
  String get ocrQualityHint =>
      'Rápida: 1–4 MB por idioma, ágil en cualquier dispositivo. '
      'Mejor: 10–15 MB por idioma, más precisa en escaneos '
      'difíciles, de dos a tres veces más lenta. Cada calidad tiene '
      'sus propios idiomas.';

  @override
  String get ocrLanguageTitle => 'Idioma predeterminado';

  @override
  String get ocrAlsoTitle => 'Segundo idioma';

  @override
  String get ocrAlsoSubtitle => 'Para páginas que mezclan dos idiomas';

  @override
  String get ocrAlsoNone => 'Ninguno';

  @override
  String ocrOnDevice(String size) => 'En este dispositivo · $size';

  @override
  String get ocrOtherLanguages => 'Otros idiomas';

  @override
  String ocrSearchLanguages(int count) => 'Buscar entre $count idiomas';

  @override
  String get ocrLanguageDefault => 'Predeterminado';

  @override
  String ocrLanguageDeleteTitle(String language) => '¿Eliminar $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Esto libera $size. Se volverá a descargar cuando el '
      'reconocimiento de texto lo necesite.';

  @override
  String get ocrRecognizeAction => 'Reconocer el texto';

  @override
  String get ocrPagesTitle => 'Páginas';

  @override
  String ocrPagesAll(int count) => 'Las $count';

  @override
  String ocrPagesThis(int page) => 'Esta página ($page)';

  @override
  String get ocrPagesFrom => 'De';

  @override
  String get ocrPagesTo => 'a';

  @override
  String get ocrSavedAs => 'Se guardará como';

  @override
  String get ocrSavedAsHint =>
      'Una nota junto al archivo, una sección por página. La '
      'búsqueda la encuentra como cualquier nota.';

  @override
  String get ocrPdfHasText =>
      'Este PDF ya contiene texto: quizá no haga falta reconocerlo.';

  @override
  String ocrNeedsDownload(String size) => 'Primero, una descarga de $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Solo una vez: luego funciona sin conexión.';

  @override
  String get ocrDownloadAndRecognize => 'Descargar y reconocer';

  @override
  String ocrRecognizing(int page, int total) =>
      'Reconociendo p. $page de $total';

  @override
  String get ocrPreparing => 'Descargando lo que necesita el reconocimiento…';

  @override
  String ocrRecognized(int words) => 'Texto reconocido · $words palabras';

  @override
  String get ocrOpenText => 'Abrir el texto';

  @override
  String get ocrFailed => 'Falló el reconocimiento de texto';

  @override
  String get commandNeedOcrFile => 'Necesita un PDF o una imagen en pantalla';

  @override
  String get ocrTextTitle => 'Texto';

  @override
  String get ocrScanTitle => 'Escaneo';

  @override
  String get ocrOpenAsNote => 'Abrir como nota';

  @override
  String get ocrShowText => 'Mostrar el texto';

  @override
  String get ocrHideText => 'Ocultar el texto';

  @override
  String get ocrCopyText => 'Copiar';
  @override
  String get ocrAreaTitle => 'Texto reconocido';
  @override
  String get ocrAreaAction => 'Texto de un área';
  @override
  String get ocrAreaNothing => 'No se encontró texto.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page: $lines líneas perdieron su lugar en el escaneo. '
      'Ahí las anotaciones se refieren a toda la página.';

  @override
  String ocrRecognizeAgain(int page) => 'Reconocer de nuevo la p. $page';

  @override
  String get captureWebPage => 'Capturar página web';

  @override
  String get capturePageField => 'Página';

  @override
  String get captureFromClipboard => 'Tomada del portapapeles.';

  @override
  String get captureInvalidUrl =>
      'Una dirección web empieza por http:// o https://.';

  @override
  String get captureRead => 'Leer';

  @override
  String get captureDownloading => 'Descargando…';

  @override
  String captureDownloaded(String size) => 'Descargada · $size';

  @override
  String captureFewWords(int words) => 'Solo se encontraron $words palabras';

  @override
  String get captureRunningBrowser => 'Ejecutando la página en un navegador…';

  @override
  String get captureBrowserPrivacy =>
      'El navegador se ejecuta oculto, con un perfil propio que se borra '
      'después: tu navegador y sus sesiones no se tocan.';

  @override
  String get captureReadInBrowser =>
      'Leída tras ejecutar la página en un navegador';

  @override
  String get captureNoArticle =>
      'No se encontró ningún artículo: la nota conserva el título, la '
      'descripción y el enlace.';

  @override
  String get captureTitleField => 'Título';

  @override
  String get captureFolderField => 'Carpeta';

  @override
  String get captureAddTag => 'Añadir una etiqueta';

  @override
  String get capturePreview => 'Vista previa';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words palabras · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Descargar las $count imágenes en $folder/';

  @override
  String get captureRemoved => 'Eliminado';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts y $styles estilos';

  @override
  String get captureRemovedMenu => 'El menú de navegación';

  @override
  String get captureRemovedBanner => 'Un aviso de cookies';

  @override
  String captureRemovedAround(int words) =>
      'El resto de la página · $words palabras';

  @override
  String get captureSaveNote => 'Guardar nota';

  @override
  String get captureSaving => 'Guardando…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman no pudo leer esta página: solo muestra su texto tras iniciar '
      'sesión o con un script que no pudo ejecutar. [Abre el enlace](<$url>) '
      'para leerla.';

  @override
  String get captureFailScheme =>
      'Solo se pueden capturar páginas http y https.';

  @override
  String get captureFailRedirects => 'La página redirige demasiadas veces.';

  @override
  String get captureFailTimeout => 'La página no respondió a tiempo.';

  @override
  String get captureFailTooLarge => 'La página ocupa más de 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Esto no es una página web: es un archivo, un PDF o una imagen.';

  @override
  String captureFailStatus(String code) =>
      'El sitio respondió con un error ($code).';

  @override
  String get captureFailNetwork =>
      'No se pudo acceder a la página: comprueba la conexión.';

  @override
  String get captureDropHint => 'Suelta para capturar esta página';

  @override
  String get captureDropDetail => 'Se abre el diálogo de captura con ella.';

  @override
  String get captureSaveToNiman => 'Guardar en Niman';

  @override
  String get captureBackgroundHint =>
      'Vuelves al navegador; una notificación te avisará cuando la nota esté '
      'lista.';

  @override
  String get captureAppendToNote => 'Añadir a una nota';

  @override
  String get captureAppend => 'Añadir';

  @override
  String captureReadingHost(String host) => 'Leyendo $host…';

  @override
  String captureSavedTitle(String title) => 'Guardado: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words palabras · $images imágenes';

  @override
  String get captureSavedUnreadable => 'Guardado sin el artículo';

  @override
  String captureUnreadableBody(String host) =>
      'No se pudo leer $host: se conservan el título, la descripción y el '
      'enlace';

  @override
  String captureQuoteAdded(String note) => 'Cita añadida a $note';

  @override
  String captureQuoteFrom(String title) => 'de «$title»';

  @override
  String captureFailedTitle(String host) => 'No se pudo capturar $host';

  @override
  String get captureShowFolder => 'Mostrar carpeta';

  @override
  String get captureOpen => 'Abrir';

  @override
  String get captureQuote => 'Cita';

  @override
  String captureNewNoteIn(String folder) => 'Nueva nota en $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Descargar las imágenes en $folder/';

  @override
  String get highlightAction => 'Resaltar';

  @override
  String get highlightMark => 'Resaltado';
  @override
  String get gatherHighlightsAction => 'Reunir los resaltados';
  @override
  String get gatherHighlightsEmpty => 'Aún no hay nada resaltado ni anotado.';
  @override
  String get gatherHighlightsKeep => 'Guardar en la nota de anotaciones';
  @override
  String get gatherHighlightsKept => 'Guardado en la nota de anotaciones.';
  @override
  String get gatherHighlightsHeading => 'Resaltados';

  @override
  String get highlightRemove => 'Quitar resaltado';

  @override
  String get highlightFailed => 'No se pudo guardar el resaltado';

  @override
  String get highlightYellow => 'Amarillo';

  @override
  String get highlightGreen => 'Verde';

  @override
  String get highlightBlue => 'Azul';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Escuchar';

  @override
  String get highlightInYellow => 'Resaltar en amarillo';

  @override
  String get highlightInGreen => 'Resaltar en verde';

  @override
  String get highlightInBlue => 'Resaltar en azul';

  @override
  String get highlightInPink => 'Resaltar en rosa';

  @override
  String get otherApps => 'Otras aplicaciones';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Traductores, asistentes, búsqueda: 1 aplicación'
      : 'Traductores, asistentes, búsqueda: $count aplicaciones';

  @override
  String get otherAppsPinned => 'Fijadas';

  @override
  String get otherAppsAll => 'Todas';

  @override
  String get otherAppsPinHint =>
      'La chincheta pone una aplicación en la primera hoja, encima de «Otras '
      'aplicaciones».';

  @override
  String otherAppsFailed(String app) => '$app no pudo recibir el texto';

  @override
  String get otherAppsBack => 'Volver a Más';

  @override
  String get highlightCopy => 'Copiar';

  @override
  String get pasteAsMarkdown => 'Pegar como Markdown';

  @override
  String get pastedAsTable => 'Pegado como tabla';

  @override
  String get pastedAsLink => 'Pegado como enlace';

  @override
  String get pasteAsText => 'Pegar como texto';

  @override
  String attachFailed(String name) => 'No se pudo adjuntar $name';

  @override
  String get pastedAsMarkdown => 'Pegado como Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Pegado como Markdown · con el enlace a $host';

  @override
  String get settingsAreaNavigation => 'Navegación';

  @override
  String get navigationIntro =>
      'Arrastra un lugar adonde lo quieras; uno oculto sigue en la paleta de '
      'comandos. En un ordenador, la columna de la izquierda muestra todos '
      'menos los ocultos, en este orden.';

  @override
  String get navigationScopeLibrary => 'Esta biblioteca';

  @override
  String get navigationScopeDevice => 'Solo en este dispositivo';

  @override
  String get tabMore => 'Más';
  @override
  String get navigationPhoneBar => 'Barra del teléfono';
  @override
  String get navigationSectionBar => 'En la barra';
  @override
  String get navigationSectionMore => 'En «Más»';
  @override
  String get navigationSectionHidden => 'Ocultos';
  @override
  String get navigationNothingHidden => 'No hay nada oculto';
  @override
  String get navigationMoveToBar => 'Mover a la barra';
  @override
  String get navigationMoveUnderMore => 'Mover a «Más»';
  @override
  String get navigationBarFull =>
      'En la barra caben cuatro lugares: quita uno primero';
  @override
  String get navigationLastInBar => 'Un lugar se queda siempre en la barra';
  @override
  String navigationNotInBar(String place) =>
      '$place no puede estar en la barra';
  @override
  String backToPlace(String place) => 'volver a $place';
  @override
  String get morePlaces => 'Lugares';
  @override
  String get moreImportConvert => 'Importar y convertir';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflicto' : '$count conflictos';
  @override
  String get navigationAlwaysShown => 'Siempre visible';
  @override
  String get featuresTitle => 'Funciones';
  @override
  String get featureOffInFeatures => 'Desactivado en Funciones';
  @override
  String get featureOffInLibrary => 'Desactivado en esta biblioteca';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Desactivado en esta biblioteca: $feature';
  @override
  String get featureNameSearch => 'Búsqueda';
  @override
  String get featureNameQuickNote => 'Nota rápida';
  @override
  String get featureNameTemplates => 'Plantillas';
  @override
  String get featureNameCapture => 'Captura web';
  @override
  String get featureNameTodo => 'Tareas y recordatorios';
  @override
  String get featureNameJournal => 'Diario';
  @override
  String get featureNameCalendar => 'Calendario';
  @override
  String get featureNameLists => 'Listas';
  @override
  String get featureNameShopping => 'Listas de la compra';
  @override
  String get featureNameAudio => 'Notas de voz';
  @override
  String get featureNameTranscription => 'Transcripción';
  @override
  String get featureNameSlides => 'Presentaciones';
  @override
  String get featureNameFlashcards => 'Tarjetas y estudio';
  @override
  String get featureNameReaders => 'Lectores de PDF, EPUB y cómics';
  @override
  String get featureNameAnnotations => 'Anotaciones';
  @override
  String get featureNameOcr => 'Reconocimiento de texto';
  @override
  String get featureNameHome => 'Inicio';
  @override
  String get featureNameWidgets => 'Widgets de la pantalla de inicio';
  @override
  String get featuresDescription =>
      'Lo que usa esta biblioteca. Desactivar algo no borra nada de tus '
      'archivos.';
  @override
  String get featuresPresetLabel => 'Ajuste predefinido';
  @override
  String get featurePresetEverything => 'Todo';
  @override
  String get featurePresetWriting => 'Escritura';
  @override
  String get featurePresetNotesOnly => 'Solo notas';
  @override
  String get featurePresetTasks => 'Tareas y diario';
  @override
  String get featurePresetCustom => 'Personalizado';
  @override
  String get featurePresetEverythingHint => 'toda la app';
  @override
  String get featurePresetWritingHint =>
      'notas, búsqueda, plantillas, lectores';
  @override
  String get featurePresetNotesOnlyHint => 'notas, búsqueda, enlaces';
  @override
  String get featurePresetTasksHint => 'tareas, diario, calendario, Inicio';
  @override
  String get featuresSectionFinding => 'Buscar y escribir';
  @override
  String get featuresSectionPlanning => 'Planificación';
  @override
  String get featuresSectionKinds => 'Tipos de nota';
  @override
  String get featuresSectionReading => 'Lectura';
  @override
  String get featuresSectionAround => 'Alrededor de la app';
  @override
  String featureNeeds(String feature) => 'Necesita $feature';
  @override
  String get featureAboutSearch => 'Encuentra palabras en todas tus notas';
  @override
  String get featureAboutQuickNote => 'Una nota siempre a mano';
  @override
  String get featureAboutTemplates => 'Notas nuevas que ya empiezan rellenas';
  @override
  String get featureAboutCapture => 'Guarda páginas web y citas como notas';
  @override
  String get featureAboutTodo =>
      'Cosas por hacer en todo.txt, con recordatorios';
  @override
  String get featureAboutJournal => 'Una nota al día';
  @override
  String get featureAboutCalendar =>
      'Eventos en calendar.txt, con recordatorios';
  @override
  String get featureAboutLists => 'Notas con elementos para marcar';
  @override
  String get featureAboutShopping => 'Qué comprar, y cuánto';
  @override
  String get featureAboutAudio => 'Grabaciones de voz dentro de una nota';
  @override
  String get featureAboutTranscription =>
      'Convierte las grabaciones de voz en texto';
  @override
  String get featureAboutSlides => 'Notas mostradas como presentación';
  @override
  String get featureAboutFlashcards =>
      'Tarjetas con pregunta y respuesta, para aprender de memoria';
  @override
  String get featureAboutKanban =>
      'Tarjetas que pasan de una columna a otra según avanza el trabajo';
  @override
  String get featureAboutReaders => 'Abre PDF, libros y cómics dentro de Niman';
  @override
  String get featureAboutAnnotations =>
      'Resaltados y comentarios sobre lo que lees';
  @override
  String get featureAboutCatalogs =>
      'Encuentra y descarga libros de catálogos en línea';
  @override
  String get featureAboutOcr => 'Lee el texto de imágenes y escaneos';
  @override
  String get featureAboutHome =>
      'Una página inicial con los mosaicos que elijas';
  @override
  String get featureAboutWidgets =>
      'Tus tareas y notas en la pantalla de inicio del teléfono';
  @override
  String get featureOffSearch =>
      'Desactivado: sin pantalla ni comandos de búsqueda';
  @override
  String get featureOffQuickNote =>
      'Desactivado: el texto compartido va a Importar';
  @override
  String get featureOffTemplates =>
      'Desactivado: las notas nuevas y las entradas del diario empiezan con su '
      'contenido por defecto';
  @override
  String get featureOffCapture =>
      'Desactivado: sin captura de páginas; los enlaces siguen siendo enlaces '
      'normales';
  @override
  String get featureOffTodo =>
      'Desactivado: todo.txt sigue siendo un archivo normal; sin recordatorios';
  @override
  String get featureOffJournal =>
      'Desactivado: las entradas siguen siendo notas normales';
  @override
  String get featureOffCalendar =>
      'Desactivado: calendar.txt sigue siendo un archivo normal; sin '
      'recordatorios de eventos';
  @override
  String get featureOffKind => 'Desactivado: se abren como notas normales';
  @override
  String get featureOffTranscription =>
      'Desactivado: sin acción de transcribir; las notas de voz se siguen '
      'grabando y reproduciendo';
  @override
  String get featureOffReaders => 'Desactivado: se abren en la app del sistema';
  @override
  String get featureOffAnnotations =>
      'Desactivado: sin resaltados ni marcas; las notas ya creadas se quedan';
  @override
  String get featureOffOcr =>
      'Desactivado: sin escaneo; el texto ya leído se queda';
  @override
  String get featureOffHome =>
      'Desactivado: sin pantalla ni mosaicos de Inicio';
  @override
  String get featureOffWidgets =>
      'Desactivado: los widgets muestran que está desactivado';
  @override
  String get featuresIntroTitle => 'Elige lo que usa esta biblioteca';
  @override
  String get featuresIntroBody =>
      'Niman ahora te deja elegir lo que usa esta biblioteca. Todo está '
      'activado; desactiva lo que no necesites. Podrás cambiarlo más tarde en '
      'Ajustes → Funciones.';
  @override
  String get featuresIntroDone => 'Hecho';
  @override
  String get featuresCreatedTitle => '¿Para qué es esta biblioteca?';
  @override
  String get featuresCreatedBody =>
      'Elige un punto de partida. Solo ajusta los interruptores de abajo; '
      'puedes cambiar cualquiera, ahora o más tarde en Ajustes → Funciones.';
  @override
  String get featuresShowIntroTitle => 'Mostrar de nuevo esta introducción';
  @override
  String get featuresShowIntroBody =>
      'La tarjeta que explica esta pantalla. No cambia ningún interruptor.';
  @override
  String get featuresShowIntroAction => 'Mostrar';
  @override
  String featuresRemindersCancelled(int count) => count == 1
      ? '1 recordatorio cancelado'
      : '$count recordatorios cancelados';
  @override
  String get navigationStart => 'Se abre en';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden está oculto: la app se abre en $start.';

  @override
  String get newSlidesTitle => 'Nueva presentación';

  @override
  String get newSlidesDefault => 'Mi presentación';

  @override
  String get showSlidesTooltip => 'Mostrar diapositivas';

  @override
  String get slidesPresent => 'Presentar';

  @override
  String get slidesPresenterView => 'Vista del presentador';

  @override
  String get slidesMarkdownPreview => 'Vista previa Markdown';

  @override
  String get slidesExportPdf => 'Exportar diapositivas como PDF';

  @override
  String get slidesSpeakerNotes => 'Notas del orador';

  @override
  String get slidesOverview => 'Vista general';

  @override
  String get slidesNotes => 'Notas';

  @override
  String get slidesExit => 'Salir';

  @override
  String get slidesPrevious => 'Anterior';

  @override
  String get slidesNext => 'Siguiente';

  @override
  String get slidesNow => 'Ahora';

  @override
  String get slidesElapsed => 'Transcurrido';

  @override
  String get slidesSlideOnly => 'Solo la diapositiva';

  @override
  String get slidesPause => 'Pausa';

  @override
  String get slidesRestart => 'Reiniciar';

  @override
  String get slidesSwipeToExit => 'Desliza hacia abajo para salir';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Necesita una presentación abierta';

  @override
  String get slidesTemplateSecond => 'Segunda diapositiva';

  @override
  String get slidesTemplatePoint => 'Un punto';

  @override
  String get slidesTemplateNote => 'qué decir aquí — solo tú lo ves.';

  @override
  String get tabHome => 'Inicio';

  @override
  String get homeTileActions => 'Acciones';

  @override
  String get homeTileJournalToday => 'Diario de hoy';

  @override
  String get homeTileTasksDue => 'Tareas pendientes';

  @override
  String get homeTileRecent => 'Modificadas recientemente';
  @override
  String get homeTileContinueReading => 'Continuar leyendo';

  @override
  String get homeTilePinned => 'Fijadas';

  @override
  String get homeTileJournalCalendar => 'Calendario del diario';

  @override
  String get homeTileTopTags => 'Etiquetas principales';

  @override
  String get homeTileRandomNote => 'Nota al azar';

  @override
  String get homeTileSearch => 'Búsqueda guardada';

  @override
  String get homeJournalEmpty => 'Aún no hay nada escrito hoy.';

  @override
  String get homeJournalWrite => 'Escribir la entrada de hoy';

  @override
  String get homeTasksEmpty => 'No hay tareas abiertas.';
  @override
  String get homeTileEventsToday => 'Eventos de hoy';
  @override
  String get homeEventsEmpty => 'Sin eventos hoy';

  @override
  String get homeNotesEmpty => 'Aún no hay notas.';
  @override
  String get homeReadingEmpty =>
      'Aún no has empezado ningún libro, cómic ni PDF.';

  @override
  String get homePinnedEmpty => 'Fija una nota y aparecerá aquí.';

  @override
  String get homeTagsEmpty => 'Aún no hay etiquetas.';

  @override
  String get homeSearchEmpty => 'Sin coincidencias.';

  @override
  String get homeSearchNoQuery => 'Aún no hay consulta.';

  @override
  String get homeRandomAnother => 'Otra';

  @override
  String get homeEdit => 'Editar inicio';

  @override
  String get homeEditDone => 'Listo';

  @override
  String get homeReset => 'Restablecer';

  @override
  String get homeResetTitle => '¿Restablecer el inicio?';

  @override
  String get homeResetBody =>
      'Todos los mosaicos vuelven al inicio predeterminado.';

  @override
  String get homeUseLibraryTitle => '¿Usar el inicio de la biblioteca?';

  @override
  String get homeUseLibraryBody =>
      'Se descarta el inicio propio de este dispositivo y aquí vuelve a '
      'aparecer el de la biblioteca.';

  @override
  String get homeUseLibraryConfirm => 'Descartar';

  @override
  String get homeAddTiles => 'Añadir mosaicos';

  @override
  String get homeHiddenTiles => 'Ocultos';

  @override
  String get homeTileOnHome => 'En el inicio';

  @override
  String get homeTileHide => 'Ocultar';

  @override
  String get homeTileShow => 'Mostrar';

  @override
  String get homeTileMove => 'Mover y cambiar tamaño';

  @override
  String get homeMoveLeft => 'Mover a la izquierda';

  @override
  String get homeMoveRight => 'Mover a la derecha';

  @override
  String get homeMoveUp => 'Mover arriba';

  @override
  String get homeMoveDown => 'Mover abajo';

  @override
  String get homeWider => 'Más ancho';

  @override
  String get homeNarrower => 'Más estrecho';

  @override
  String get homeTaller => 'Más alto';

  @override
  String get homeShorter => 'Más bajo';

  @override
  String get homeTileSettings => 'Ajustes del mosaico';

  @override
  String get homeSearchName => 'Nombre';

  @override
  String get homeSearchQuery => 'Consulta';

  @override
  String get homeSearchQueryHint => 'Palabras, o clave = valor';

  @override
  String get homeGridHint =>
      'Arrastra un mosaico para moverlo, y su esquina para cambiar su tamaño.';

  @override
  String get homeColumnHint =>
      'Mantén pulsado un mosaico y arrástralo para moverlo. Arrastra su '
      'esquina para cambiar su tamaño.';

  @override
  String get homeActionAdd => 'Añadir acción';

  @override
  String get homeActionAsk => 'Preguntar';

  @override
  String get homeActionAskHint => 'Se pregunta al pulsar el botón';

  @override
  String get homeActionCaptureFolder => 'La carpeta de capturas';

  @override
  String get homeActionDefaultFolder => 'Donde van las notas nuevas';

  @override
  String get homeActionContext => 'Contexto';

  @override
  String get homeActionEdit => 'Editar acción';

  @override
  String get homeActionFieldAdd => 'Añadir campo';

  @override
  String get homeActionFieldKey => 'Clave del frontmatter';

  @override
  String get homeActionFields => 'Campos';

  @override
  String get homeActionFixed => 'Fijo';

  @override
  String get homeActionFixedHint => 'Texto, o {{date}}';

  @override
  String get homeActionFolder => 'Carpeta';

  @override
  String get homeActionIcon => 'Icono';

  @override
  String get homeActionKind => 'Hace';

  @override
  String get homeActionKindOpenNote => 'Abrir una nota';

  @override
  String get homeActionLabel => 'Etiqueta';

  @override
  String get homeActionNoNote => 'Ninguna nota elegida';

  @override
  String get homeActionNote => 'Nota';

  @override
  String get homeActionNoTemplate => 'Ninguna: una nota vacía';

  @override
  String get homeActionNoteName => 'Nombre';

  @override
  String get homeActionOpenAfter => 'Abrir tras crear';

  @override
  String get homeActionProject => 'Proyecto';

  @override
  String get homeActionTemplate => 'Plantilla';

  @override
  String homeActionMissing(String path) => '$path ya no está en la biblioteca';

  @override
  String get flashcardsName => 'Tarjetas';
  @override
  String get newFlashcardsTitle => 'Tarjetas nuevas';
  @override
  String get newFlashcardsDefault => 'Mis tarjetas';
  @override
  String get showFlashcardsTooltip => 'Mostrar las tarjetas';
  @override
  String get flashcardsNoCategory => 'Sin categoría';
  @override
  String flashcardsDueCount(int count) => '$count pendientes';
  @override
  String flashcardsNewCount(int count) => '$count nuevas';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 tarjeta' : '$count tarjetas';
  @override
  String flashcardsStudyCount(int count) => 'Estudiar $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Estudiar 1 tarjeta' : 'Estudiar $count tarjetas';
  @override
  String get flashcardsStudyDeck => 'Estudiar este mazo';
  @override
  String get flashcardsAddCard => 'Añadir tarjeta';
  @override
  String get flashcardsQuestion => 'Pregunta';
  @override
  String get flashcardsAnswer => 'Respuesta';
  @override
  String get flashcardsNextColumn => 'Próxima';
  @override
  String get flashcardsDue => 'Pendiente';
  @override
  String get flashcardsNew => 'Nueva';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'en 1 día' : 'en $count días';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'en 1 mes' : 'en $count meses';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'en 1 año' : 'en $count años';
  @override
  String get flashcardsRepeated => 'Repetida';
  @override
  String get flashcardsRepeatedTip =>
      'Esta pregunta aparece más de una vez en el mazo';
  @override
  String get flashcardsEmpty => 'Aún no hay tarjetas';
  @override
  String get flashcardsEditCard => 'Editar tarjeta';
  @override
  String get highlightCardsAction => 'Crear una tarjeta';
  @override
  String get highlightCardsCommand =>
      'Crear tarjetas con los subrayados de este libro…';
  @override
  String get highlightCardsTitle => 'Tarjetas de los subrayados';
  @override
  String get highlightCardsCategory => 'Categoría del mazo';
  @override
  String get highlightCardsExisting => 'Un mazo existente…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Tarjetas creadas: $made · ya estaban: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Esa nota no es un mazo de tarjetas';
  @override
  String get highlightCardsNone => 'Ningún subrayado para crear tarjetas';
  @override
  String get flashcardsSuspend => 'Suspender tarjeta';
  @override
  String get flashcardsResume => 'Reanudar tarjeta';
  @override
  String get flashcardsBury => 'Aplazar hasta mañana';
  @override
  String get flashcardsSuspended => 'Suspendida';
  @override
  String get flashcardsBuried => 'Aplazada';
  @override
  String get flashcardsLeech => 'Difícil';
  @override
  String get flashcardsSentence => 'Frase';
  @override
  String get flashcardsEditNote =>
      'El progreso del repaso se conserva mientras la pregunta no '
      'cambie. Niman reescribe esta tarjeta en la nota.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 fila de tabla' : '$count filas de tabla';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 línea ::' : '$count líneas ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 hueco' : '$count huecos';
  @override
  String get flashcardsEditMarkdown => 'Editar como Markdown';
  @override
  String get flashcardsColumnsTitle => 'Columnas de pregunta y respuesta';
  @override
  String get flashcardsQuestionColumn => 'Columna de la pregunta';
  @override
  String get flashcardsAnswerColumn => 'Columna de la respuesta';
  @override
  String get flashcardsColumnsNone =>
      'Ninguna tabla de esta nota tiene más de dos columnas.';
  @override
  String get flashcardsResetAction => 'Reiniciar el repaso de este mazo';
  @override
  String get flashcardsResetTitle => '¿Reiniciar el repaso?';
  @override
  String get flashcardsResetBody =>
      'Cada tarjeta de este mazo vuelve a ser nueva. La nota no cambia.';
  @override
  String get flashcardsResetConfirm => 'Reiniciar';
  @override
  String get commandNeedFlashcardNote =>
      'Requiere una nota de tarjetas abierta';

  @override
  String get flashcardsCardsLabel => 'Tarjetas';
  @override
  String get flashcardsShowAnswer => 'Mostrar respuesta';
  @override
  String get flashcardsGradeAgain => 'Otra vez';
  @override
  String get flashcardsGradeHard => 'Difícil';
  @override
  String get flashcardsGradeGood => 'Bien';
  @override
  String get flashcardsGradeEasy => 'Fácil';
  @override
  String get flashcardsToday => 'hoy';
  @override
  String get flashcardsTomorrow => 'mañana';
  @override
  String flashcardsReviewTitle(String deck) => 'Estudio · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count otra vez';
  @override
  String get flashcardsDoneToday => 'Listo por hoy';
  @override
  String flashcardsReviewedCount(int count) => '$count repasadas';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Siguientes: $when';
  @override
  String get flashcardsNothingScheduled => 'Ninguna tarjeta programada';
  @override
  String get flashcardsNextDeck => 'Siguiente mazo';
  @override
  String get flashcardsBackToDeck => 'Volver al mazo';
  @override
  String get flashcardsEndReview => 'Terminar el repaso';
  @override
  String get tabStudy => 'Estudio';
  @override
  String get studyEmpty => 'Aún no hay mazos';
  @override
  String get studyEmptyHint =>
      'Una nota con type: flashcard es un mazo de tarjetas.';
  @override
  String get studyStatsTitle => 'Estadísticas';
  @override
  String get studyStatsForecast => 'Pendientes en los próximos 14 días';
  @override
  String get studyStatsReviewed =>
      'Tarjetas repasadas por última vez en los últimos 14 días';
  @override
  String studyStatsRetention(int percent) => 'Recordadas: $percent%';
  @override
  String studyStatsStreak(int days) => 'Racha en días: $days';
  @override
  String get studyStatsToday => 'Hoy';
  @override
  String get statisticsWeek => 'Semana';
  @override
  String get statisticsMonth => 'Mes';
  @override
  String get statisticsYear => 'Año';
  @override
  String get statisticsTasks => 'Tareas hechas';
  @override
  String get statisticsJournal => 'Días de diario';
  @override
  String get statisticsBooks => 'Libros terminados';
  @override
  String get statisticsReading => 'Tiempo de lectura';
  @override
  String get statisticsStudy => 'Tiempo de estudio';
  @override
  String get statisticsCards => 'Tarjetas repasadas';
  @override
  String get statisticsWords => 'Palabras escritas';
  @override
  String get statisticsNotes => 'Notas creadas';
  @override
  String statisticsSince(String date) => 'desde el $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Las tareas, los días de diario y los libros terminados se '
      'cuentan a partir de tus archivos, hasta donde llegan.';
  @override
  String get statisticsFromRecord =>
      'Los demás números se cuentan desde el día en que se activó el '
      'registro.';
  @override
  String get statisticsNothing => 'Nada este día';
  @override
  String statisticsActiveDays(int days) => 'Días activos: $days';
  @override
  String get statisticsLess => 'Menos';
  @override
  String get statisticsMore => 'Más';
  @override
  String get statisticsRecorded => 'Qué se registra';
  @override
  String get statisticsAskTitle =>
      '¿Registrar tu actividad en esta biblioteca?';
  @override
  String get statisticsAskBody =>
      'Niman ya cuenta las tareas, los días de diario y los libros '
      'terminados a partir de tus archivos. Esto solo puede contarlo '
      'desde ahora:';
  @override
  String get statisticsReadingHint => 'Minutos al día, en libros, PDF y cómics';
  @override
  String get statisticsStudyHint => 'Minutos y tarjetas al día';
  @override
  String get statisticsWordsHint =>
      'Palabras escritas y notas creadas al día, en todas las notas';
  @override
  String get statisticsAskPrivacy =>
      'Solo se guardan totales diarios, en la carpeta de la '
      'biblioteca: sin títulos ni texto. Se sincronizan con la '
      'biblioteca. En una biblioteca compartida son los de todos '
      'juntos, sin nombres.';
  @override
  String get statisticsRecord => 'Registrar';
  @override
  String get statisticsPrevious => 'Periodo anterior';
  @override
  String get statisticsNext => 'Periodo siguiente';
  @override
  String get homeTileActivity => 'Actividad';
  @override
  String get statisticsThisWeek => 'Esta semana';
  @override
  String get studyStatsRecorded => 'Tarjetas repasadas en los últimos 14 días';
  @override
  String get statisticsGoals => 'Objetivos';
  @override
  String get statisticsGoalsHint =>
      'Se muestran en la página Estadísticas y en el recuadro Actividad. Sin '
      'notificaciones';
  @override
  String get statisticsGoalBooks => 'Libros en un año';
  @override
  String get statisticsGoalMinutes => 'Minutos de lectura al día';
  @override
  String statisticsBooksIn(String year) => 'Libros en $year';
  @override
  String get statisticsReadToday => 'Leído hoy';
  @override
  String statisticsOf(String done, String goal) => '$done de $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Necesita que se registre el tiempo de lectura';
  @override
  String get featureAboutStatistics =>
      'Tareas hechas, días de diario, libros terminados, y el tiempo y '
      'las palabras que le dejes contar';
  @override
  String get featureOffStatistics =>
      'Desactivado: sin página y sin registrar nada. Lo registrado se '
      'queda';
  @override
  String get settingsWordsStatistics =>
      'actividad, seguimiento, tiempo de lectura, palabras, privacidad';
  @override
  String get settingsNewCardsPerDay => 'Tarjetas nuevas al día';
  @override
  String get settingsNewCardsPerDayHint =>
      'Por mazo. 0 no muestra tarjetas nuevas.';
  @override
  String get settingsSuspendLeeches => 'Suspender las tarjetas difíciles';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Una tarjeta que has olvidado $lapses veces deja de aparecer.';
  @override
  String get settingsStudyStartOver => 'Empezar de nuevo';
  @override
  String get settingsResetAllReviews => 'Reiniciar todos los repasos';
  @override
  String get resetAllReviewsTitle => '¿Reiniciar todos los repasos?';
  @override
  String get resetAllReviewsBody =>
      'Cada tarjeta de cada mazo vuelve a ser nueva. No se cambia ninguna '
      'nota.';
  @override
  String get makeFlashcardsTitle => 'Crear tarjetas';
  @override
  String get makeFlashcardsDeck => 'Mazo';
  @override
  String get makeFlashcardsDeckHint =>
      'Categorías separadas por /. Vacío: Sin categoría.';
  @override
  String get makeFlashcardsWrites => 'Se escribe en el frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Crear 1 tarjeta' : 'Crear $count tarjetas';
  @override
  String get makeFlashcardsNone =>
      'Esta nota no tiene ninguna tabla, línea :: ni resaltado con que crear '
      'tarjetas.';
  @override
  String get commandNeedPlainNote => 'Requiere una nota abierta sin tipo';
  @override
  String get commandNeedEditorOpen => 'Requiere una nota abierta en el editor';
  @override
  String get studyNothingToday => 'Nada que estudiar hoy';
  @override
  String get featureNameKanban => 'Tableros Kanban';
  @override
  String get newKanbanHere => 'Nuevo tablero Kanban aquí';
  @override
  String get newKanbanTitle => 'Nuevo tablero Kanban';
  @override
  String get newKanbanDefault => 'Mi tablero';
  @override
  String get featureNameWhiteboards => 'Pizarras';
  @override
  String get featureAboutWhiteboards =>
      'Una superficie libre de tarjetas y flechas';
  @override
  String get featureNameProjects => 'Proyectos';
  @override
  String get featureAboutProjects =>
      'Novelas y otros trabajos, con sus propios tipos de nota';
  @override
  String get novelType => 'Novela';
  @override
  String get novelManuscript => 'Manuscrito';
  @override
  String get novelScenes => 'Escenas';
  @override
  String get novelCharacters => 'Personajes';
  @override
  String get novelWorld => 'Mundo';
  @override
  String get novelScene => 'Escena';
  @override
  String get novelCharacter => 'Personaje';
  @override
  String get novelPlace => 'Lugar';
  @override
  String get novelEvent => 'Evento';
  @override
  String get newProjectTitle => 'Nuevo proyecto';
  @override
  String get projectMakeFolder => 'Convertir esta carpeta en un proyecto';
  @override
  String get projectFolderTaken => 'Aquí ya hay algo con ese nombre';
  @override
  String get projectTypeEmpty => 'Vacío';
  @override
  String get projectTypeEmptyAbout => 'Una nota de proyecto y nada más';
  @override
  String get projectTypeNovelAbout =>
      'Escenas, personajes, lugares, eventos y un manuscrito';
  @override
  String get courseType => 'Curso';
  @override
  String get projectTypeCourseAbout => 'Clases, entregas, temas y materiales';
  @override
  String get researchType => 'Investigación';
  @override
  String get projectTypeResearchAbout =>
      'Preguntas, fuentes, experimentos y borradores';
  @override
  String get thesisType => 'Tesis';
  @override
  String get projectTypeThesisAbout =>
      'Preguntas, fuentes, experimentos y un manuscrito';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Decisiones, versiones, trabajos y problemas';
  @override
  String get softwareBody => 'Qué hace el programa, y para quién.';
  @override
  String get softwareDecision => 'Decisión';
  @override
  String get softwareDecisions => 'Decisiones';
  @override
  String get softwareVersions => 'Versiones';
  @override
  String get softwareWork => 'Trabajo';
  @override
  String get softwareWorks => 'Trabajos';
  @override
  String get softwareProblem => 'Problema';
  @override
  String get softwareProblems => 'Problemas';
  @override
  String get softwareTaken => 'Tomada el';
  @override
  String get softwareWhy => 'Por qué';
  @override
  String get softwareProposed => 'Propuesta';
  @override
  String get softwareInForce => 'En vigor';
  @override
  String get softwareSuperseded => 'Superada';
  @override
  String get softwareReplaces => 'Sustituye';
  @override
  String get softwareReleaseDay => 'Fecha de salida';
  @override
  String get softwarePlanned => 'Prevista';
  @override
  String get softwareReleased => 'Publicada';
  @override
  String get softwareSeverity => 'Gravedad';
  @override
  String get softwareSevere => 'Grave';
  @override
  String get softwareMedium => 'Medio';
  @override
  String get softwareMinor => 'Leve';
  @override
  String get softwareOpen => 'Abierto';
  @override
  String get softwareSolved => 'Resuelto';
  @override
  String get softwareRejected => 'Alternativas descartadas';
  @override
  String get softwareNews => 'Novedades';
  @override
  String get softwareRepeat => 'Cómo se repite';
  @override
  String get softwareCause => 'Causa';
  @override
  String get softwareOpenProblems => 'Problemas abiertos';
  @override
  String get softwareDecided => 'Decisiones en vigor';
  @override
  String get softwareUnexplained => 'Decisiones sin un porqué';
  @override
  String get researchBody => 'Qué quieres averiguar, y por qué.';
  @override
  String get researchQuestions => 'Preguntas';
  @override
  String get researchSource => 'Fuente';
  @override
  String get researchSources => 'Fuentes';
  @override
  String get researchExperiment => 'Experimento';
  @override
  String get researchExperiments => 'Experimentos';
  @override
  String get researchDraft => 'Borrador';
  @override
  String get researchDrafts => 'Borradores';
  @override
  String get researchOpen => 'Abierta';
  @override
  String get researchPartly => 'En parte';
  @override
  String get researchSettled => 'Resuelta';
  @override
  String get researchAnswer => 'Respuesta hasta ahora';
  @override
  String get researchAgainst => 'Contradice';
  @override
  String get researchToRead => 'Por leer';
  @override
  String get researchRead => 'Leída';
  @override
  String get researchStart => 'Inicio';
  @override
  String get researchEnd => 'Fin';
  @override
  String get researchToPrepare => 'Por preparar';
  @override
  String get researchConcluded => 'Concluido';
  @override
  String get researchResult => 'Resultado';
  @override
  String get researchCited => 'Fuentes citadas';
  @override
  String get researchToWrite => 'Por escribir';
  @override
  String get researchWriting => 'En redacción';
  @override
  String get researchRevising => 'En revisión';
  @override
  String get researchFinished => 'Terminado';
  @override
  String get researchMethod => 'Método';
  @override
  String get researchObservations => 'Observaciones';
  @override
  String get researchUnderWay => 'Experimentos en curso';
  @override
  String get researchOpposing => 'Fuentes contrarias';
  @override
  String get researchUnasked => 'Experimentos sin pregunta';
  @override
  String get courseBody => 'De qué trata el curso.';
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
  String get courseMaterials => 'Materiales';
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
  String get courseNo => 'No';
  @override
  String get coursePartly => 'A medias';
  @override
  String get courseYes => 'Sí';
  @override
  String get courseNeeds => 'Requiere antes';
  @override
  String get projectTypeOwnAbout => 'A partir de tus plantillas';
  @override
  String get projectWillCreate => 'Se creará';
  @override
  String projectWordsOf(int words, int goal) => '$words de $goal palabras';
  @override
  String get projectsEmpty => 'Aún no hay proyectos';
  @override
  String get projectsEmptyHint =>
      'Un proyecto reúne las notas de un trabajo: una novela con sus escenas, '
      'personajes y lugares';
  @override
  String get projectsFolderTitle => 'Carpeta de proyectos';
  @override
  String get projectsFolderSubtitle => 'Los proyectos nuevos';
  @override
  String sheetNoTemplate(String kind) =>
      'El tipo del proyecto no tiene plantilla para «$kind»';
  @override
  String get sheetBrokenTemplate =>
      'Los campos de este tipo de nota no se pueden leer de su plantilla';
  @override
  String get sheetOpenTemplate => 'Abrir la plantilla';
  @override
  String get manuscriptColumns => 'Columnas';
  @override
  String get manuscriptList => 'Lista';
  @override
  String get manuscriptOrder => 'Ordenar por';
  @override
  String get manuscriptGroup => 'Agrupar por';
  @override
  String get manuscriptNoGroup => 'Sin grupos';
  @override
  String get manuscriptChapter => 'Capítulo';
  @override
  String get manuscriptWords => 'Palabras';
  @override
  String get manuscriptAddChapter => 'Añadir un capítulo';
  @override
  String get manuscriptChapterHint => 'Título del capítulo';
  @override
  String get manuscriptDeleteChapter => 'Eliminar capítulo';
  @override
  String get manuscriptTakeOut => 'Sacar del libro';
  @override
  String get manuscriptNotPlaced => 'Sin colocar';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notas del proyecto que ningún capítulo nombra';
  @override
  String get showManuscriptTooltip => 'Mostrar el manuscrito';
  @override
  String get whiteboardFromProject => 'Del proyecto';
  @override
  String get whiteboardOnlyAbsent => 'Solo lo que no está aquí';
  @override
  String get whiteboardTurnInto => 'Convertir en';
  @override
  String get whiteboardPlainNote => 'Nota simple';
  @override
  String get whiteboardLayOutScenes => 'Disponer por capítulo';
  @override
  String get overviewLast => 'Seguir desde aquí';
  @override
  String get overviewChecks => 'Por resolver';
  @override
  String get overviewCustomise => 'Personalizar';
  @override
  String get overviewAddPanel => 'Añadir un panel';
  @override
  String get overviewFromNotes => 'De las notas del proyecto';
  @override
  String get overviewFromScratch => 'Desde cero';
  @override
  String get overviewOwnView => 'Una vista tuya';
  @override
  String get overviewOwnText => 'Un texto';
  @override
  String get overviewPresent => 'Ya está';
  @override
  String get overviewStandard => 'Volver al estándar';
  @override
  String get overviewHalf => 'Media anchura';
  @override
  String get overviewFull => 'Toda la anchura';
  @override
  String get viewEdit => 'Editar vista';
  @override
  String get viewInsert => 'Vista de las notas';
  @override
  String get viewHow => 'Cómo mostrarlas';
  @override
  String get viewParts => 'Partes listas';
  @override
  String get viewCounts => 'Recuentos';
  @override
  String get viewHintTable =>
      'Una fila para cada nota, una columna para cada propiedad';
  @override
  String get viewHintCards =>
      'Una ficha para cada nota, con su imagen si la tiene';
  @override
  String get viewHintColumns =>
      'Un tablero: mover una ficha a otra columna cambia su nota';
  @override
  String get viewHintCounts => 'Cuántas notas tienen cada valor';
  @override
  String get viewHintProgress => 'Las palabras escritas, frente al objetivo';
  @override
  String get viewHintProjects => 'Los proyectos que forman parte de él';
  @override
  String get viewHintChapters => 'Los capítulos, con sus palabras';
  @override
  String get viewHintTimeline => 'Lo que ocurre, en el orden en que ocurre';
  @override
  String get viewHintChecks => 'Lo que queda por arreglar';
  @override
  String get viewWhich => 'Qué notas';
  @override
  String get viewWhichHint =>
      'Un tipo o más; con ninguno, notas de todos los tipos';
  @override
  String get viewAddCondition => 'Añadir una condición';
  @override
  String get viewIs => 'es';
  @override
  String get viewIsNot => 'no es';
  @override
  String get viewHas => 'está';
  @override
  String get viewLacks => 'falta';
  @override
  String get viewRest => 'Otras palabras que buscar';
  @override
  String get viewRestHint =>
      'Como en el cuadro de búsqueda: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Dónde buscar';
  @override
  String get viewHere => 'Este proyecto';
  @override
  String get viewEverywhere => 'Toda la biblioteca';
  @override
  String get viewSees => 'Qué mostrar de cada nota';
  @override
  String get viewSeesHint => 'En este orden; arrastra una para moverla';
  @override
  String get viewOrder => 'Agrupar y ordenar';
  @override
  String get viewNoGroup => 'Sin grupos';
  @override
  String get viewNoSort => 'Como las encuentra la búsqueda';
  @override
  String get viewMost => 'Como máximo';
  @override
  String get viewGroupHint =>
      'Un título, una columna o un recuento para cada valor';
  @override
  String get viewShowText => 'Mostrar el texto en la nota';
  @override
  String get viewFix => 'Corregir con el editor';
  @override
  String get formatPanelNoView =>
      'Fuera de una biblioteca no hay notas que mostrar';
  @override
  String get viewNoProject => 'Esta nota no está en ningún proyecto.';
  @override
  String get projectTypesTitle => 'Tipos de proyecto';
  @override
  String get projectTypesAbout =>
      'Las notas ya escritas no se reescriben: una propiedad quitada aquí se '
      'queda en ellas.';
  @override
  String get projectOverview => 'Resumen';
  @override
  String get typeOverviewAbout =>
      'Cada proyecto nuevo de este tipo empieza con estos paneles. Los que ya '
      'existen se quedan como están.';
  @override
  String get typeOverviewNotesOf => 'Con las notas de';
  @override
  String get kindNewAbout =>
      'Un tipo de nota tiene sus propiedades, como una escena tiene su estado. '
      'Las añades después.';
  @override
  String get kindOne => 'Una se llama';
  @override
  String get kindOneHint => 'El nombre del botón que crea una.';
  @override
  String get kindMany => 'Muchas se llaman';
  @override
  String get kindManyHint => 'El nombre de su carpeta y de su panel.';
  @override
  String get kindInOverview => 'Mostrarlas en el resumen';
  @override
  String get kindInOverviewHint =>
      'Un panel en los proyectos nuevos de este tipo.';
  @override
  String get kindInProjects => 'También en los proyectos que ya tienes';
  @override
  String get kindInProjectsHint => 'El panel va al final de su resumen.';
  @override
  String get fieldNameHint => 'Lo que lees en la ficha de la nota.';
  @override
  String get fieldTextHint => 'Unas palabras, tal como las escribes.';
  @override
  String get fieldNumberHint => 'Un número, para comparar y ordenar.';
  @override
  String get fieldDateHint => 'Un día del calendario.';
  @override
  String get fieldStoryDateHint =>
      'Un día de la historia, en su propio calendario.';
  @override
  String get fieldBooleanHint => 'Sí o no, con una casilla para marcar.';
  @override
  String get fieldPictureHint =>
      'Una imagen de la biblioteca, mostrada en la ficha.';
  @override
  String get fieldFileHint =>
      'Un archivo de la biblioteca, que se abre desde la ficha.';
  @override
  String get fieldChoiceHint =>
      'Para un estado, un papel, una prioridad: valores siempre iguales, para '
      'contar y poner en columnas.';
  @override
  String get fieldLinkHint => 'Otra nota, a un toque.';
  @override
  String get fieldLinksHint => 'Varias notas, cada una a un toque.';
  @override
  String get fieldChoicesHint =>
      'Las columnas y los recuentos siguen este orden.';
  @override
  String get fieldChoiceAdd => 'Añadir un valor';
  @override
  String get fieldListHint => 'Junto al título, en la lista de notas.';
  @override
  String get fieldTimelineHint =>
      'En la tarjeta de su día: necesita una fecha.';
  @override
  String get fieldWhiteboardHint =>
      'Bajo el título, cuando la nota está en una pizarra.';
  @override
  String get fieldSheetHint => 'En la ficha de la nota se ve siempre.';
  @override
  String get fieldExample => 'Cómo se ve en la nota';
  @override
  String get fieldWritten => 'Cómo se escribe en la nota';
  @override
  String get typeIntro => '¿Qué es un tipo de proyecto?';
  @override
  String get typeIntroOverview =>
      'Los paneles con los que se abre un proyecto nuevo.';
  @override
  String get typeIntroKinds => 'Tipos de nota';
  @override
  String get typeIntroKindsHint =>
      'Escenas, personajes, lugares: los que necesitas.';
  @override
  String get typeIntroFieldsHint => 'Qué se anota de cada una y dónde se ve.';
  @override
  String get guideOpen => 'Abrir la guía';
  @override
  String get projectKindAdd => 'Añadir un tipo de nota';
  @override
  String get projectTypeNews => 'Novedades del tipo de la aplicación';
  @override
  String get projectTypeNewsAbout =>
      'Este tipo es una copia. Se le añade lo marcado y no cambia nada más.';
  @override
  String get fieldStoryDate => 'fecha de la historia';
  @override
  String get fieldPicture => 'imagen';
  @override
  String get fieldFile => 'archivo';
  @override
  String get fileFromDevice => 'De este dispositivo…';
  @override
  String get fieldChoice => 'opción';
  @override
  String get fieldLink => 'enlace a una nota';
  @override
  String get fieldLinks => 'enlaces a notas';
  @override
  String get fieldChoices => 'Valores, uno por línea';
  @override
  String get fieldLinkAny => 'Cualquier nota';
  @override
  String get fieldShownIn => 'También se muestra en';
  @override
  String get fieldRenameNotes => '¿Cambiarle el nombre también en las notas?';
  @override
  String get projectPartOf => 'Parte de';
  @override
  String get overviewMisplaced =>
      'Parte de sí mismo, o de un proyecto que no existe';
  @override
  String get overviewLoose => 'Notas sin capítulo';
  @override
  String get overviewAlone => 'Personajes sin escena';
  @override
  String get manuscriptSceneTitles => 'Títulos de las notas';
  @override
  String get manuscriptGone => 'Notas que ya no están';
  @override
  String get storyRealCalendar => 'Calendario real';
  @override
  String get storyNewCalendar => 'Nuevo calendario';
  @override
  String get storyMainCalendar => 'Calendario principal';
  @override
  String get storyMakeMain => 'Hacerlo el calendario principal';
  @override
  String get storyOtherCalendar =>
      'Una forma de leer una fecha y de escribirla: las notas conservan la del '
      'calendario principal.';
  @override
  String get storyMonths => 'Meses';
  @override
  String get storyAddMonth => 'Añadir un mes';
  @override
  String get storyMonthBroken => 'Falta el número de días';
  @override
  String get storyDays => 'Días';
  @override
  String get storyLeapDays => 'Días bisiestos';
  @override
  String get storyLeapEvery => 'Cada cuántos años';
  @override
  String get storyWeek => 'Días de la semana';
  @override
  String get storyEra => 'Después del año';
  @override
  String get storyEraBefore => 'Antes del primer año';
  @override
  String get storyFirstDay => 'Su primer día cae el';
  @override
  String get storySharedDay => 'Indicar un día en común';
  @override
  String get storySameDays => 'Los mismos días, en ambos';
  @override
  String get storyTime => 'Hora';
  @override
  String get storyOutside => 'Fechas que el calendario no tiene';
  @override
  String get storyDatesMoved => 'Estas fechas indicarían otro día';
  @override
  String get storyDatesLeave => 'Dejar las fechas';
  @override
  String get storyDatesMove => 'Mover las fechas';
  @override
  String get timelineTitle => 'Línea de tiempo';
  @override
  String get timelineChronology => 'Cronología';
  @override
  String get timelinePlot => 'Trama';
  @override
  String get timelineCompact => 'Compacta';
  @override
  String get timelineToScale => 'A escala';
  @override
  String get timelineOutOfOrder => 'Contada fuera de orden';
  @override
  String get timelineNoDate => 'Sin fecha';
  @override
  String get timelineAbout =>
      'Pon fecha a una nota y aparecerá aquí, en el orden en que suceden las '
      'cosas.';
  @override
  String get timelineChanged =>
      'No se ha hecho: la nota ha cambiado. Inténtalo de nuevo.';
  @override
  String get timelineBoth => 'Cronología y trama';
  @override
  String get timelinePresent => 'Presente';
  @override
  String get timelineTwice => 'En dos escenas a la vez';
  @override
  String get timelineSetTime => 'Poner una hora';
  @override
  String get timelineRows => 'Filas…';
  @override
  String get timelineAllRows => 'Todas';
  @override
  String get novelUntil => 'Hasta';
  @override
  String get novelWhen => 'Cuándo';
  @override
  String get novelPov => 'Punto de vista';
  @override
  String get novelStatus => 'Estado';
  @override
  String get novelPortrait => 'Retrato';
  @override
  String get novelRole => 'Papel';
  @override
  String get novelAge => 'Edad';
  @override
  String get novelBorn => 'Nacimiento';
  @override
  String get novelHome => 'Vive en';
  @override
  String get novelWants => 'Quiere';
  @override
  String get novelFears => 'Teme';
  @override
  String get novelTies => 'Vínculos';
  @override
  String get novelPicture => 'Imagen';
  @override
  String get novelIdea => 'Idea';
  @override
  String get novelDraft => 'Borrador';
  @override
  String get novelRevision => 'Revisión';
  @override
  String get novelDone => 'Terminada';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Aliado';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Cómo habla';
  @override
  String get novelChanges => 'Qué cambia';
  @override
  String templateProblemFieldEmpty(String name) =>
      '«$name» necesita debajo sus ajustes, por ejemplo label: Nombre';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tipo de campo desconocido «$name»; los tipos son: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'ajuste desconocido «$name»; un campo tiene: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: necesita una lista, por ejemplo [a, b]';
  @override
  String get newWhiteboardHere => 'Nueva pizarra aquí';
  @override
  String get newWhiteboardTitle => 'Nueva pizarra';
  @override
  String get newWhiteboardDefault => 'Mi pizarra';
  @override
  String get whiteboardChangedSize => 'Tamaño cambiado';
  @override
  String get whiteboardChangedText => 'Texto cambiado';
  @override
  String get whiteboardChangedColor => 'Color cambiado';
  @override
  String get whiteboardChangedName => 'Nombre cambiado';
  @override
  String get whiteboardChangedFile => 'Otro archivo';
  @override
  String get whiteboardChangedPart => 'Otra parte del archivo';
  @override
  String get whiteboardChangedAddress => 'Otra dirección';
  @override
  String get whiteboardChangedBackground => 'Fondo cambiado';
  @override
  String get whiteboardChangedKind => 'Otro tipo de tarjeta';
  @override
  String get whiteboardChangedOther => 'Otros detalles cambiados';
  @override
  String get whiteboardChangedLabel => 'Etiqueta cambiada';
  @override
  String get whiteboardChangedCards => 'Entre otras tarjetas';
  @override
  String get whiteboardChangedEnds => 'Lados o extremos cambiados';
  @override
  String get whiteboardEmpty => 'Esta pizarra está vacía.';
  @override
  String get whiteboardUnreadable => 'No se pudo leer esta pizarra.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: un texto se cambió en dos sitios. Se conservan los dos, uno al '
      'lado del otro.';
  @override
  String get whiteboardChangedOnDisk =>
      'Otro programa cambió esta pizarra. Esa versión se conserva en el '
      'historial.';
  @override
  String get whiteboardSaveFailed =>
      'No se pudo guardar la pizarra. Niman lo intentará de nuevo.';
  @override
  String get whiteboardGone =>
      'Esta pizarra ya no está en el disco. Su contenido se conserva aquí.';
  @override
  String get whiteboardSaveAgain => 'Guardar de nuevo';
  @override
  String get whiteboardAddText => 'Añadir tarjeta de texto';
  @override
  String get whiteboardFit => 'Ajustar a la pantalla';
  @override
  String get whiteboardCards => 'Tarjetas';
  @override
  String get whiteboardArrows => 'Flechas';
  @override
  String get whiteboardTurnUndoNotice =>
      'La tarjeta vuelve a ser texto; la nota se queda en la biblioteca.';
  @override
  String get whiteboardIdTwice =>
      'No se ha cambiado: otra tarjeta o flecha del archivo tiene el mismo id.';
  @override
  String get whiteboardOutsideGroups => 'Fuera de los grupos';
  @override
  String get whiteboardNoteMissing => 'Nota no encontrada';
  @override
  String get whiteboardLookFor => 'Buscarla';
  @override
  String whiteboardInGroup(String group) => 'En $group';
  @override
  String whiteboardArrowTo(String names) => 'Flecha hacia $names';
  @override
  String whiteboardArrowFrom(String names) => 'Flecha desde $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Flecha en ambos sentidos con $names';
  @override
  String whiteboardArrowLine(String names) => 'Línea hasta $names';
  @override
  String get whiteboardConnectCard => 'Conectar con otra tarjeta';
  @override
  String get whiteboardMoveToGroup => 'Mover a otro grupo';
  @override
  String get whiteboardAddToGroup => 'Añadir una tarjeta aquí';
  @override
  String get whiteboardAddHere => 'Añadir en el centro de la pantalla';
  @override
  String get whiteboardAddLibraryNote => 'Nota o archivo de la biblioteca';
  @override
  String get whiteboardAddSystemFile => 'Imagen o archivo';
  @override
  String get whiteboardAddFromLibrary => 'Añadir una nota o un archivo';
  @override
  String get whiteboardFindFile => 'Buscar notas y archivos';
  @override
  String get whiteboardAlreadyHere => 'Ya está en esta pizarra';
  @override
  String get whiteboardEditText => 'Editar el texto';
  @override
  String get whiteboardFileMissing => 'Archivo no encontrado';
  @override
  String get whiteboardKindText => 'Texto';
  @override
  String get whiteboardKindNote => 'Nota';
  @override
  String get whiteboardKindPicture => 'Imagen';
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
  String get whiteboardKindWhiteboard => 'Pizarra';
  @override
  String get whiteboardKindFile => 'Archivo';
  @override
  String get whiteboardKindPage => 'Página web';
  @override
  String get whiteboardKindGroup => 'Grupo';
  @override
  String get whiteboardKindOther => 'Tarjeta';
  @override
  String get whiteboardEmptyText => 'Texto vacío';
  @override
  String get whiteboardUnnamedGroup => 'Grupo sin nombre';
  @override
  String get whiteboardOpenAddressTitle => '¿Abrir con otra aplicación?';
  @override
  String get whiteboardOpenAddressBody =>
      'Esta dirección no es una página web. La abrirá otra aplicación:';
  @override
  String get whiteboardConnectPrompt => 'Toca la tarjeta a la que lleva';
  @override
  String get whiteboardAddCard => 'Añadir';
  @override
  String get whiteboardGroupName => 'Nombre del grupo';
  @override
  String get whiteboardArrowLabel => 'Etiqueta de la flecha';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Flecha de «$from» a «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Punta al principio';
  @override
  String get whiteboardArrowHeadEnd => 'Punta al final';
  @override
  String get whiteboardConnect => 'Conectar';
  @override
  String whiteboardConnectFrom(String name) => 'Desde «$name»';
  @override
  String get whiteboardBringToFront => 'Traer al frente';
  @override
  String get whiteboardSendToBack => 'Enviar al fondo';
  @override
  String get whiteboardTurnIntoNote => 'Convertir en nota';
  @override
  String get whiteboardCopyCards => 'Copiar las tarjetas';
  @override
  String get whiteboardPaste => 'Pegar';
  @override
  String get whiteboardColorCyan => 'Cian';
  @override
  String get whiteboardChooseText => 'Elegir el texto';
  @override
  String whiteboardTextsTwice(int count) =>
      'Textos conservados dos veces: $count';
  @override
  String whiteboardChosen(int count) => 'Seleccionadas: $count';
  @override
  String get whiteboardFirstText => 'Primer texto';
  @override
  String get whiteboardSecondText => 'Segundo texto';
  @override
  String get whiteboardMergedAlready => 'Ya combinado';
  @override
  String get whiteboardFromElsewhere => 'De otro lugar';
  @override
  String get whiteboardExportPdf => 'Exportar como PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom al 100 %';
  @override
  String get whiteboardNameNewNote => 'Nombre de la nota';
  @override
  String get whiteboardWebAddress => 'Dirección de la página';
  @override
  String get whiteboardSelectionLabel => 'Elementos seleccionados';
  @override
  String get kanbanColumnTodo => 'Por hacer';
  @override
  String get kanbanColumnDoing => 'En curso';
  @override
  String get kanbanColumnDone => 'Hecho';
  @override
  String get showKanbanTooltip => 'Mostrar el tablero';
  @override
  String get kanbanAddCard => 'Añadir una tarjeta';
  @override
  String get kanbanAddColumn => 'Añadir una columna';
  @override
  String get kanbanCardHint => 'Título de la tarjeta';
  @override
  String get kanbanColumnHint => 'Nombre de la columna';
  @override
  String get kanbanCardActions => 'Acciones de la tarjeta';
  @override
  String get kanbanColumnActions => 'Acciones de la columna';
  @override
  String get kanbanDeleteColumn => 'Eliminar columna';
  @override
  String get kanbanMoveLeft => 'Mover a la izquierda';
  @override
  String get kanbanMoveRight => 'Mover a la derecha';
  @override
  String get kanbanMoveUp => 'Mover arriba';
  @override
  String get kanbanMoveDown => 'Mover abajo';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Tarjeta $position de $total, columna $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Movida a $column, posición $position de $total';
  @override
  String get kanbanMoveTo => 'Mover a…';
  @override
  String get kanbanLongPressHint => 'Mantén pulsada una tarjeta para moverla';
  @override
  String get kanbanEmptyColumn => 'No hay tarjetas en esta columna';
  @override
  String get kanbanEditCard => 'Editar tarjeta';
  @override
  String get kanbanSetLimit => 'Fijar límite de tarjetas…';
  @override
  String get kanbanClearLimit => 'Quitar el límite';
  @override
  String get kanbanLimitHint => 'Máximo de tarjetas en la columna';
  @override
  String get kanbanCollapseColumn => 'Contraer columna';
  @override
  String get kanbanExpandColumn => 'Expandir columna';
  @override
  String get kanbanUnsorted => 'Sin columna';
  @override
  String get kanbanQueryNoColumns =>
      'Añade una lista columns: al frontmatter para definir las columnas del '
      'tablero.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Ninguna nota tiene aún la etiqueta #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Abrir $path';
  @override
  String get tasksForNoteTitle => 'Tareas de esta nota';
  @override
  String get tasksForNoteEmpty => 'Ninguna tarea enlaza con esta nota';
  @override
  String get tasksForNoteNew => 'Nueva tarea';
  @override
  String get tasksForNoteNewHere => 'Nueva tarea para esta nota';
  @override
  String get moveToTasks => 'Mover a tareas';
  @override
  String get moveToTasksConfirm => 'Mover';
  @override
  String get movedToTasksOne => 'Movido a tareas';
  @override
  String movedToTasks(int n) => 'Movidas $n a tareas';
  @override
  String get moveToTasksHasSubItems => 'Tiene subelementos — muévelos primero';
  @override
  String get moveToTasksNeedsItem => 'Pon el cursor en un elemento con casilla';
  @override
  String get moveToTasksSubtitle =>
      'Convierte los elementos con casilla en tareas y los saca de la nota';
  @override
  String get todoBlockTitle => 'Tareas';
  @override
  String get todoBlockLinkedHere => 'enlazadas aquí';
  @override
  String todoBlockLinkedTo(String note) => 'enlazadas a $note';
  @override
  String todoBlockProject(String name) => 'proyecto $name';
  @override
  String todoBlockContext(String name) => 'contexto $name';
  @override
  String todoBlockTag(String name) => 'etiqueta $name';
  @override
  String viewNot(String what) => 'no $what';
  @override
  String viewWith(String what) => 'con $what';
  @override
  String viewWithout(String what) => 'sin $what';
  @override
  String get todoBlockDueOverdue => 'vencidas';
  @override
  String get todoBlockDueToday => 'vence hoy';
  @override
  String todoBlockDueWithin(int days) => 'vence en los próximos $days días';
  @override
  String todoBlockDueOn(String date) => 'vence $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'vence de $from a $to';
  @override
  String todoBlockPriority(String range) => 'prioridad $range';
  @override
  String get todoBlockDoneOnly => 'hechas';
  @override
  String get todoBlockOpenAndDone => 'abiertas y hechas';
  @override
  String get todoBlockSortPriority => 'por prioridad';
  @override
  String get todoBlockSortFile => 'en el orden del archivo';
  @override
  String todoBlockUnknownKey(String key) => 'Clave desconocida $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Clave desconocida $key — ¿quiso decir $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'No se puede leer “$value” para $key. Se espera: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key necesita un valor';
  @override
  String get todoBlockNoColon => 'Se espera “clave: valor”';
  @override
  String todoBlockRepeatedKey(String key) => '$key está indicada dos veces';
  @override
  String todoBlockLine(int n) => 'Línea $n del bloque';
  @override
  String todoBlockNoNote(String name) => 'Ninguna nota coincide con $name';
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
  String recurYears(int n) => n == 1 ? 'cada año' : 'cada $n años';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'cada día laborable' : 'cada $n días laborables';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule el $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.º', '2.º', '3.º', '4.º', 'último'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, desde el vencimiento';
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
  String get recurUnitYears => 'Años';
  @override
  String get recurFromDueDate => 'Desde el vencimiento';
  @override
  String get recurFromCompletion => 'Desde la finalización';

  @override
  String get settingsSectionDictionaries => 'Diccionarios';

  @override
  String get dictionariesIntro =>
      'Los significados se buscan en diccionarios guardados en este '
      'dispositivo, uno por idioma. Una búsqueda nunca va a la red.';

  @override
  String get dictionariesInstalled => 'Instalados';

  @override
  String get dictionariesDownload => 'Descargar un diccionario';

  @override
  String get dictionariesSearchHint => 'Buscar un idioma';

  @override
  String get dictionariesNoneInstalled =>
      'Todavía no hay ningún diccionario instalado.';

  @override
  String get dictionariesUnavailable =>
      'Aún no hay diccionarios disponibles para descargar.';

  @override
  String get dictionariesNoMatch => 'Ningún idioma coincide con la búsqueda.';

  @override
  String get dictionariesAllInstalled =>
      'Todos los diccionarios disponibles están instalados.';

  @override
  String dictionaryDefinitions(String language) => 'Definiciones: $language';

  @override
  String dictionaryServes(String languages) => 'Para $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      '¿Eliminar el diccionario de $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Libera $size. Podrás descargarlo de nuevo.';

  @override
  String get dictionaryUnpacking => 'Descomprimiendo…';

  @override
  String dictionaryIndexing(int percent) => 'Creando el índice… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'No se puede usar: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'No se pudo eliminar el diccionario de $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Idioma de un PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'Un PDF no dice en qué idioma está: se usa el primer idioma de '
      'ortografía de la biblioteca hasta que lo cambies en el panel de '
      'significados. La elección se guarda para ese archivo.';

  @override
  String get dictionaryNotice =>
      'Los diccionarios están en la carpeta de datos de la app, no en la '
      'biblioteca: no se sincronizan y no son notas. El índice de un '
      'diccionario se reconstruye solo si se borra.';

  @override
  String get dictionaryLicense =>
      'Textos de Wiktionary, CC BY-SA 4.0 y GFDL, extraídos con wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'No se pudo crear el índice: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Significado';

  @override
  String get lookUpSelectWord =>
      'Selecciona una palabra para ver su significado';

  @override
  String get lookUpCopy => 'Copiar la definición';

  @override
  String get lookUpAnnotate => 'Anotar con la definición';

  @override
  String get lookUpLanguageTitle => 'Buscar en';

  @override
  String get lookUpBack => 'Volver a la consulta anterior';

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
  String lookUpAlsoSpelled(String spelling) => 'También se escribe «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Definición en inglés';

  @override
  String get lookUpDidYouMean => 'Quizá querías decir';

  @override
  String get lookUpNearby => 'Entradas cercanas';

  @override
  String lookUpNoDefinition(String language) => '$language · sin definición';

  @override
  String lookUpNotFound(String language) =>
      'Diccionario: $language — no hay entrada para esto, ni una forma de la '
      'que derivarla.';

  @override
  String lookUpNoPack(String language) =>
      'En este dispositivo no hay diccionario: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Descargar: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'o cambiar el idioma';

  @override
  String lookUpNoPackOffered(String language) =>
      'Diccionario: $language — aún no está disponible para descargar.';

  @override
  String lookUpUnavailable(String language) =>
      'Diccionario: $language — no se puede usar.';

  @override
  String get lookUpOpenSettings => 'Abrir los diccionarios en Ajustes';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'sustantivo',
    'name': 'nombre propio',
    'verb': 'verbo',
    'adj': 'adjetivo',
    'adv': 'adverbio',
    'pron': 'pronombre',
    'det': 'determinante',
    'prep': 'preposición',
    'postp': 'posposición',
    'conj': 'conjunción',
    'intj': 'interjección',
    'num': 'numeral',
    'article': 'artículo',
    'particle': 'partícula',
    'prefix': 'prefijo',
    'suffix': 'sufijo',
    'phrase': 'locución',
    'proverb': 'refrán',
    'abbrev': 'abreviatura',
    'contraction': 'contracción',
    'masculine': 'masculino',
    'feminine': 'femenino',
    'neuter': 'neutro',
    'common': 'género común',
    'singular': 'singular',
    'plural': 'plural',
    'dual': 'dual',
    'first-person': 'primera persona',
    'second-person': 'segunda persona',
    'third-person': 'tercera persona',
    'present': 'presente',
    'past': 'pasado',
    'future': 'futuro',
    'imperfect': 'imperfecto',
    'preterite': 'pretérito',
    'participle': 'participio',
    'infinitive': 'infinitivo',
    'gerund': 'gerundio',
    'indicative': 'indicativo',
    'subjunctive': 'subjuntivo',
    'conditional': 'condicional',
    'imperative': 'imperativo',
    'comparative': 'comparativo',
    'superlative': 'superlativo',
    'diminutive': 'diminutivo',
    'nominative': 'nominativo',
    'accusative': 'acusativo',
    'genitive': 'genitivo',
    'dative': 'dativo',
    'definite': 'definido',
    'indefinite': 'indefinido',
    'active': 'activo',
    'passive': 'pasivo',
    'alternative': 'forma alternativa',
  };

  @override
  String get shortcutReaderSection => 'Lectura de libros y PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nuevo diagrama de flujo';
  @override
  String get diagramBuilderTitleSequence => 'Nuevo diagrama de secuencia';
  @override
  String get diagramBuilderTitlePie => 'Nuevo gráfico circular';
  @override
  String get diagramBuilderTitleMindMap => 'Nuevo mapa mental';
  @override
  String get diagramBuilderEditTitleMindMap => 'Editar mapa mental';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mapa mental. Temas: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Añadir un tema debajo de este';
  @override
  String get diagramBuilderAddTopicBeside => 'Añadir un tema junto a este';
  @override
  String get diagramBuilderDeleteTopicTitle => '¿Eliminar este tema?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Al eliminarlo, también se eliminan los temas que tiene debajo: $count.';
  @override
  String get diagramBuilderShapePlain => 'Sin contorno';
  @override
  String get diagramBuilderShapeCloud => 'Nube';
  @override
  String get diagramBuilderShapeBang => 'Explosión';
  @override
  String get diagramBuilderTitleGantt => 'Nuevo diagrama de Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Editar diagrama de Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Diagrama de Gantt. Tareas: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Añade una tarea para ver el diagrama.';
  @override
  String get diagramBuilderAddTask => 'Tarea';
  @override
  String get diagramBuilderAddTaskAfter => 'Añadir una tarea después de esta';
  @override
  String get diagramBuilderTaskStarts => 'Empieza';
  @override
  String get diagramBuilderTaskEnds => 'Termina';
  @override
  String get diagramBuilderTaskPrevious => 'Cuando termina la anterior';
  @override
  String get diagramBuilderTaskOnDate => 'En una fecha';
  @override
  String diagramBuilderTaskUntil(String name) => 'Hasta que empiece: $name';
  @override
  String get diagramBuilderTaskLasts => 'Dura';
  @override
  String get diagramBuilderTaskHours => 'Horas';
  @override
  String get diagramBuilderTaskMinutes => 'Minutos';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Escríbela como $format';
  @override
  String get diagramBuilderTaskProgress => 'Progreso';
  @override
  String get diagramBuilderTaskPlanned => 'Planificada';
  @override
  String get diagramBuilderTaskActive => 'En curso';
  @override
  String get diagramBuilderTaskDone => 'Hecha';
  @override
  String get diagramBuilderTaskCritical => 'Crítica';
  @override
  String get diagramBuilderTaskMilestone => 'Hito';
  @override
  String get diagramBuilderDaysOff => 'Días libres';
  @override
  String get diagramBuilderDayOff => 'Fecha';
  @override
  String get diagramBuilderAxisFormat => 'Fechas del eje';
  @override
  String get diagramBuilderTitleTimeline => 'Nueva cronología';
  @override
  String get diagramBuilderEditTitleTimeline => 'Editar cronología';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Cronología. Periodos: $periods. Eventos: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Añade un periodo para ver la cronología.';
  @override
  String get diagramBuilderAddPeriod => 'Periodo';
  @override
  String get diagramBuilderDeletePeriodTitle => '¿Eliminar este periodo?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Al eliminarlo, también se eliminan sus eventos: $count.';
  @override
  String get diagramBuilderTitleState => 'Nuevo diagrama de estados';
  @override
  String get diagramBuilderEditTitleState => 'Editar diagrama de estados';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagrama de estados. Estados: $states. Flechas: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Añade un estado para ver el diagrama.';
  @override
  String diagramBuilderStatesTab(int count) => 'Estados $count';
  @override
  String get diagramBuilderAddState => 'Estado';
  @override
  String get diagramBuilderAddStateAfter => 'Añadir un estado después de este';
  @override
  String get diagramBuilderAddStateBeside => 'Añadir un estado junto a este';
  @override
  String get diagramBuilderShapeStart => 'Inicio';
  @override
  String get diagramBuilderShapeEnd => 'Fin';
  @override
  String get diagramBuilderShapeFork => 'Bifurcación o unión';
  @override
  String get diagramBuilderNoStates => 'Aún no hay estados. Añade uno abajo.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Aún no hay flechas. Une dos estados con Flecha.';
  @override
  String get diagramBuilderDeleteStateTitle => '¿Eliminar este estado?';
  @override
  String diagramBuilderGroupStates(int count) => 'Estados que contiene: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Aún no hay grupos. Un grupo es un estado que contiene otros.';
  @override
  String diagramBuilderNoteOn(String name) => 'Nota sobre: $name';
  @override
  String get diagramBuilderClose => 'Cerrar';
  @override
  String get diagramBuilderInsert => 'Insertar';
  @override
  String get diagramBuilderDiscardTitle => '¿Descartar este diagrama?';
  @override
  String get diagramBuilderDiscardBody =>
      'Lo que has hecho aquí todavía no está en la nota.';
  @override
  String get diagramBuilderDiscard => 'Descartar';
  @override
  String get diagramBuilderKeepEditing => 'Seguir editando';
  @override
  String get diagramBuilderPreviewCaption =>
      'Dibujado por Niman, tal como se verá en la nota';
  @override
  String get diagramBuilderMermaidText => 'Texto Mermaid';
  @override
  String get diagramBuilderFit => 'Ajustar a la vista';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Diagrama de flujo. Pasos: $steps. Flechas: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagrama de secuencia. Participantes: $participants. Mensajes y notas: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Gráfico circular. Porciones: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Añade un paso para ver el diagrama de flujo.';
  @override
  String get diagramBuilderEmptySequence =>
      'Añade un participante para ver el diagrama.';
  @override
  String get diagramBuilderEmptyPie =>
      'Añade una porción con un valor mayor que cero para ver el gráfico.';
  @override
  String get diagramBuilderCannotDraw => 'Esto todavía no se puede dibujar.';
  @override
  String get diagramBuilderMore => 'Más acciones';
  @override
  String get diagramBuilderDragHandle => 'Arrastra para reordenar';
  @override
  String get diagramBuilderLabel => 'Etiqueta';
  @override
  String get diagramBuilderText => 'Texto';
  @override
  String get diagramBuilderFrom => 'Origen';
  @override
  String get diagramBuilderTo => 'Destino';
  @override
  String get diagramBuilderTitle => 'Título';
  @override
  String get diagramBuilderShowValues => 'Mostrar valores';
  @override
  String get diagramBuilderSlices => 'Porciones';
  @override
  String diagramBuilderTotal(String total) => '$total en total';
  @override
  String get diagramBuilderAddSlice => 'Porción';
  @override
  String get diagramBuilderValue => 'Valor';
  @override
  String get diagramBuilderValueDown => 'Reducir el valor';
  @override
  String get diagramBuilderValueUp => 'Aumentar el valor';
  @override
  String get diagramBuilderValueInvalid => 'Introduce un número mayor que cero';
  @override
  String get diagramBuilderDirection => 'Dirección';
  @override
  String get diagramBuilderDirectionDown => 'Abajo';
  @override
  String get diagramBuilderDirectionRight => 'Derecha';
  @override
  String get diagramBuilderDirectionUp => 'Arriba';
  @override
  String get diagramBuilderDirectionLeft => 'Izquierda';
  @override
  String diagramBuilderStepsTab(int count) => 'Pasos $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Flechas $count';
  @override
  String get diagramBuilderAddStep => 'Paso';
  @override
  String get diagramBuilderAddChoice => 'Decisión';
  @override
  String get diagramBuilderAddArrow => 'Flecha';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Caja';
  @override
  String get diagramBuilderShapeRounded => 'Caja redondeada';
  @override
  String get diagramBuilderShapePill => 'Píldora';
  @override
  String get diagramBuilderShapeChoice => 'Decisión';
  @override
  String get diagramBuilderShapeCircle => 'Círculo';
  @override
  String get diagramBuilderNoSteps => 'Aún no hay pasos. Añade uno abajo.';
  @override
  String get diagramBuilderNoArrows =>
      'Aún no hay flechas. Une dos pasos con Flecha.';
  @override
  String get diagramBuilderDeleteStepTitle => '¿Eliminar este paso?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Al eliminarlo, también se eliminan las flechas que lo tocan: $arrows.';
  @override
  String get diagramBuilderEdit => 'Editar';
  @override
  String get diagramBuilderNewArrow => 'Nueva flecha';
  @override
  String get diagramBuilderEditArrow => 'Editar flecha';
  @override
  String get diagramBuilderSwap => 'Intercambiar origen y destino';
  @override
  String get diagramBuilderLine => 'Línea';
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
  String get diagramBuilderEndsArrow => 'Flecha';
  @override
  String get diagramBuilderEndsBoth => 'En ambos sentidos';
  @override
  String get diagramBuilderEndsNone => 'Ninguno';
  @override
  String get diagramBuilderEndsCircle => 'Círculo';
  @override
  String get diagramBuilderEndsCross => 'Cruz';
  @override
  String get diagramBuilderArrowAdd => 'Añadir flecha';
  @override
  String get diagramBuilderArrowSave => 'Guardar';
  @override
  String get diagramBuilderAddAfter => 'Añadir un paso después de este';
  @override
  String get diagramBuilderAddBeside => 'Añadir un paso junto a este';

  @override
  String get diagramBuilderDrawingTab => 'Dibujo';

  @override
  String get diagramBuilderListTab => 'Lista';

  @override
  String get diagramBuilderDragToConnect => 'Arrastra para conectar';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Añadir un participante después de este';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Círculo doble';
  @override
  String get diagramBuilderShapeSubroutine => 'Subproceso';
  @override
  String get diagramBuilderShapeDatabase => 'Base de datos';
  @override
  String get diagramBuilderShapeHexagon => 'Hexágono';
  @override
  String get diagramBuilderShapeFlag => 'Bandera';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Paralelogramo inclinado a la derecha';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paralelogramo inclinado a la izquierda';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapecio';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapecio invertido';
  @override
  String get diagramBuilderColour => 'Color';
  @override
  String get diagramBuilderColourNone => 'Ninguno';
  @override
  String get diagramBuilderColourGrey => 'Gris';
  @override
  String get diagramBuilderColourRed => 'Rojo';
  @override
  String get diagramBuilderColourOrange => 'Naranja';
  @override
  String get diagramBuilderColourYellow => 'Amarillo';
  @override
  String get diagramBuilderColourGreen => 'Verde';
  @override
  String get diagramBuilderColourTeal => 'Verde azulado';
  @override
  String get diagramBuilderColourBlue => 'Azul';
  @override
  String get diagramBuilderColourPurple => 'Morado';
  @override
  String get diagramBuilderColourOther => 'Otro…';
  @override
  String get diagramBuilderColourCustom => 'Personalizado';
  @override
  String diagramBuilderColourClass(String name) => 'Clase: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupos $count';
  @override
  String get diagramBuilderGroup => 'Grupo';
  @override
  String get diagramBuilderGroupNone => 'Ningún grupo';
  @override
  String get diagramBuilderGroupNew => 'Nuevo grupo';
  @override
  String diagramBuilderGroupSteps(int count) => 'Pasos que contiene: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Aún no hay grupos. Un grupo es un marco con título alrededor de '
      'algunos pasos.';
  @override
  String get diagramBuilderDirectionAsChart => 'Como el diagrama';
  @override
  String get diagramBuilderRemoveGroupTitle => '¿Quitar este grupo?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Lo que contiene se queda. También se quitan las flechas que tocan el '
      'grupo: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => '¿Eliminar algunas flechas?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Una flecha no puede tocar un grupo vacío ni unir un grupo con lo que '
      'contiene. Flechas que se eliminarán: $arrows.';
  @override
  String get diagramBuilderKept => 'Se conserva tal cual';
  @override
  String diagramBuilderKeptAfter(String name) => 'Después de: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Al principio';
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
  String get diagramBuilderBlockRect => 'Fondo de color';
  @override
  String get diagramBuilderBlockSection => 'Sección';
  @override
  String get diagramBuilderBlockAddSection => 'Añadir una sección';
  @override
  String diagramBuilderBlockEnd(String block) => 'Fin del bloque: $block';
  @override
  String get diagramBuilderBlockWrap => 'Poner en un bloque';
  @override
  String get diagramBuilderActivationStart => 'Pasa a estar activo';
  @override
  String get diagramBuilderActivationEnd => 'Ya no está activo';
  @override
  String get diagramBuilderActivity => 'Actividad';
  @override
  String get diagramBuilderActivityNone => 'Sin cambios';
  @override
  String get diagramBuilderActivityReceiver =>
      'Quien recibe pasa a estar activo';
  @override
  String get diagramBuilderActivitySender => 'Quien envía ya no está activo';
  @override
  String get diagramBuilderActivityStray =>
      'Aquí no estaba activo, así que otras aplicaciones con Mermaid rechazan '
      'este diagrama.';
  @override
  String get diagramBuilderNumbering => 'Números de los mensajes';
  @override
  String get diagramBuilderNumberingOn => 'Visibles desde aquí';
  @override
  String get diagramBuilderNumberingOff => 'Ocultos desde aquí';
  @override
  String get diagramBuilderNumberingStart => 'Primer número';
  @override
  String get diagramBuilderNumberingStep => 'Incremento';
  @override
  String get diagramBuilderBox => 'Recuadro';
  @override
  String get diagramBuilderBoxNone => 'Ningún recuadro';
  @override
  String get diagramBuilderBoxNew => 'Nuevo recuadro';
  @override
  String get diagramBuilderParticipants => 'Quién participa';
  @override
  String get diagramBuilderParticipant => 'Participante';
  @override
  String get diagramBuilderActor => 'Actor';
  @override
  String get diagramBuilderName => 'Nombre';
  @override
  String get diagramBuilderMoveLeft => 'Mover a la izquierda';
  @override
  String get diagramBuilderMoveRight => 'Mover a la derecha';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      '¿Quitar este participante?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Al quitarlo, también se quitan los mensajes y las notas que lo nombran: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Quitar';
  @override
  String get diagramBuilderMessages => 'Mensajes, por orden';
  @override
  String get diagramBuilderNoMessages => 'Aún no hay mensajes.';
  @override
  String get diagramBuilderAddMessage => 'Mensaje';
  @override
  String get diagramBuilderAddNote => 'Nota';
  @override
  String get diagramBuilderReply => 'Respuesta';
  @override
  String get diagramBuilderMessageKind => 'Estilo de flecha';
  @override
  String get diagramBuilderMsgRequest => 'Petición';
  @override
  String get diagramBuilderMsgLine => 'Línea';
  @override
  String get diagramBuilderMsgDashedLine => 'Línea discontinua';
  @override
  String get diagramBuilderMsgCross => 'Cruz';
  @override
  String get diagramBuilderMsgDashedCross => 'Cruz discontinua';
  @override
  String get diagramBuilderMsgAsync => 'Asíncrono';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asíncrono discontinuo';
  @override
  String get diagramBuilderNotePlacement => 'Dónde';
  @override
  String get diagramBuilderNoteLeft => 'A la izquierda de';
  @override
  String get diagramBuilderNoteRight => 'A la derecha de';
  @override
  String get diagramBuilderNoteOver => 'Sobre';
  @override
  String get diagramBuilderNoteAcross => 'Hasta';
  @override
  String get diagramBuilderNoteAcrossNone => 'Solo uno';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Editar diagrama de flujo';
  @override
  String get diagramBuilderEditTitleSequence => 'Editar diagrama de secuencia';
  @override
  String get diagramBuilderEditTitlePie => 'Editar gráfico circular';
  @override
  String get diagramBuilderSave => 'Guardar';
  @override
  String get diagramEdit => 'Editar diagrama';
  @override
  String get diagramEditAsText => 'Editar como texto';
  @override
  String get diagramSaveImage => 'Guardar como imagen';
  @override
  String get diagramRefusedTitle => 'Este diagrama no se puede editar aquí';
  @override
  String diagramRefusedLine(int line, String reason) => 'Línea $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Este diagrama tiene demasiadas filas para editarlo cómodamente aquí. '
      'Edítalo como texto.';
  @override
  String get diagramRefusedNested =>
      'Este diagrama está dentro de una cita o una lista, donde el editor no '
      'puede llegar. Edítalo como texto.';
  @override
  String get diagramChangedTitle => 'El diagrama ha cambiado';
  @override
  String get diagramChangedBody =>
      'El diagrama de la nota no es el que abriste: se cambió mientras tanto. '
      'Guardar sobrescribiría ese cambio.';
  @override
  String get diagramChangedAddBelow => 'Añadir debajo como diagrama nuevo';
  @override
  String get diagramIssueComment =>
      'Tiene un comentario (una línea que empieza por %%).';
  @override
  String get diagramIssueDirective => 'Tiene una directiva %%{ }%%.';
  @override
  String get diagramIssueFrontMatter =>
      'Tiene un bloque de front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Tiene una línea de estilo que el editor no puede relacionar con lo que '
      'formatea (class o linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Tiene un subgraph que el editor no puede conservar: uno con un nombre '
      'ya usado, uno vacío con una flecha hacia él o una dirección fuera de '
      'cualquier subgraph.';
  @override
  String get diagramIssueBlock =>
      'Tiene un else, and, option o end que no corresponde a su bloque.';
  @override
  String get diagramIssueGroup =>
      'Tiene un box vacío o que contiene algo más que participantes uno al '
      'lado del otro.';
  @override
  String get diagramIssueLifeline =>
      'Un participante se crea o se destruye por el camino (create o destroy).';
  @override
  String get diagramIssueMetadata =>
      'Tiene texto de accesibilidad que el editor no conserva.';
  @override
  String get diagramIssueEdge =>
      'Una flecha está escrita en un estilo que el editor no ofrece.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Algo está definido dos veces, de dos formas distintas.';
  @override
  String get diagramIssueMessageArrow =>
      'Un mensaje usa una flecha que el editor no ofrece.';
  @override
  String get diagramIssueNotePlacement =>
      'Una nota está sobre participantes de una forma que el editor no ofrece.';
  @override
  String get diagramIssueIdentifier =>
      'Un identificador no se puede conservar tal cual.';
  @override
  String get diagramIssueValue =>
      'Una porción tiene un valor que no es mayor que cero.';
  @override
  String get diagramIssueUnknownStatement =>
      'El editor no conoce esta instrucción.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid no puede leer esta línea.';
  @override
  String get diagramIssueWrongKind =>
      'No hay un formulario para este tipo de diagrama.';
  @override
  String get diagramIssueNotEquivalent =>
      'El editor no pudo volver a escribir este diagrama exactamente como está '
      'dibujado.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Requiere el cursor en un gráfico circular, un diagrama de flujo o un '
      'diagrama de secuencia';
  @override
  String get commandNeedReadsAloud =>
      'Necesita un dispositivo que pueda leer en voz alta';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Página $page de $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Páginas $first–$last de $pages · $percent %';
  @override
  String get comicLookTitle => 'Aspecto de los cómics';
  @override
  String get comicMoreTooltip => 'Más para este cómic';
  @override
  String get comicProgressHint => 'Toca o arrastra para ir a una página';
  @override
  String get comicAppliesTo => 'Se aplica a';
  @override
  String get comicScopeThis => 'Este cómic';
  @override
  String get comicScopeLibrary => 'Todos los cómics de esta biblioteca';
  @override
  String get comicScopeDevice => 'Todos los cómics abiertos desde fuera';
  @override
  String comicScopeThisHint(String name) =>
      '$name: estas opciones solo valen aquí.';
  @override
  String get comicScopeLibraryHint =>
      'El punto de partida de cada cómic de esta biblioteca.';
  @override
  String get comicScopeDeviceHint =>
      'El punto de partida de cada cómic abierto desde fuera de una '
      'biblioteca, en este dispositivo.';
  @override
  String get comicModeTitle => 'Lectura';
  @override
  String get comicModePages => 'Una página cada vez';
  @override
  String get comicModeStream => 'Flujo continuo';
  @override
  String get comicWidthTitle => 'Ancho de las páginas';
  @override
  String get comicWidthAutomatic => 'Automático';
  @override
  String get comicWidthCustom => 'Personalizado';
  @override
  String get comicWidthWindow => 'Toda la ventana';
  @override
  String get comicWidthHint =>
      'En una pantalla más estrecha, las páginas la llenan.';
  @override
  String get comicAxisTitle => 'Las páginas pasan';
  @override
  String get comicAxisHorizontal => 'Horizontalmente';
  @override
  String get comicAxisVertical => 'Verticalmente';
  @override
  String get comicDirectionTitle => 'Dirección';
  @override
  String get comicDirectionLtr => 'De izquierda a derecha';
  @override
  String get comicDirectionRtl => 'De derecha a izquierda';
  @override
  String get comicSpreadsTitle => 'Páginas dobles';
  @override
  String get comicSpreadsNever => 'Nunca';
  @override
  String get comicSpreadsWide => 'En pantalla ancha';
  @override
  String get comicSpreadsAlways => 'Siempre';
  @override
  String get comicCoverAloneTitle => 'La portada sola';
  @override
  String get comicCoverAloneHint =>
      'Desplaza las parejas una página, si las páginas dobles no coinciden.';
  @override
  String get comicRecognisedManga => 'Reconocido como manga por su ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Reconocido como webtoon';
  @override
  String get comicRecognisedStrips => 'Sus páginas son tiras largas';
  @override
  String get comicUseLibraryLook => 'Usar el aspecto de la biblioteca';
  @override
  String get comicUseDeviceLook =>
      'Usar el aspecto de los cómics abiertos desde fuera';
  @override
  String get comicLookSubtitle => 'Páginas o flujo, dirección, tema';
  @override
  String comicPageLabel(int page) => 'Página $page';
  @override
  String get comicCopyAreaLink => 'Copiar enlace a esta área';
  @override
  String get annotationPictureHint =>
      'La imagen va a la nota, guardada en la carpeta de '
      'adjuntos, con el enlace de vuelta aquí.';
  @override
  String get annotationPictureFailed =>
      'No se pudo crear una imagen para esta anotación.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Catálogos';
  @override
  String get shelfYourLibrary => 'tu biblioteca';
  @override
  String get featureOffCatalogs =>
      'Desactivado: solo los libros de la propia biblioteca';
  @override
  String get shelfAddCatalog => 'Añadir catálogo';
  @override
  String get shelfNoCatalogs =>
      'Aún no hay catálogos. Añade uno para explorar sus libros.';
  @override
  String get catalogEdit => 'Editar';
  @override
  String get catalogEditTitle => 'Editar catálogo';
  @override
  String get catalogRemove => 'Quitar';
  @override
  String catalogRemoveTitle(String name) => '¿Quitar «$name»?';
  @override
  String get catalogRemoveBody =>
      'El catálogo se quita de la biblioteca en todos los dispositivos, y su '
      'contraseña de este. Los libros ya descargados se quedan.';
  @override
  String get catalogAddressLabel => 'Dirección del catálogo';
  @override
  String get catalogName => 'Nombre';
  @override
  String get catalogPasswordNote =>
      'La contraseña se queda en este dispositivo, en el almacenamiento '
      'seguro del sistema. El nombre, la dirección y el usuario del catálogo '
      'viajan con la biblioteca: los demás dispositivos solo piden la '
      'contraseña.';
  @override
  String get catalogTry => 'Probar';
  @override
  String get catalogAdd => 'Añadir';
  @override
  String get catalogPlainWarning =>
      'La dirección es http://: la contraseña y los libros viajan sin cifrar. '
      'Es aceptable en una red doméstica o con una VPN.';
  @override
  String catalogFound(String title) => 'Catálogo OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Catálogo OPDS «$title». Pide usuario y contraseña.';
  @override
  String get catalogNeedsCredentials =>
      'El catálogo pide usuario y contraseña.';
  @override
  String get catalogCredentialsRefused =>
      'El catálogo no ha aceptado este usuario y contraseña.';
  @override
  String get catalogNotOpds =>
      'Esta dirección responde, pero no con un catálogo OPDS.';
  @override
  String get catalogNotFound => 'No hay nada en esta dirección.';
  @override
  String get catalogUnreachable => 'No se ha podido acceder al catálogo.';
  @override
  String get catalogAddressEmpty => 'Escribe la dirección del catálogo.';
  @override
  String get catalogAddressScheme =>
      'La dirección debe empezar por http:// o https://.';
  @override
  String get catalogAddressCredentials =>
      'No pongas el usuario y la contraseña en la dirección: tienen sus '
      'propios campos.';
  @override
  String get catalogAddressInvalid => 'Esto no es una dirección web.';
  @override
  String catalogPasswordTitle(String name) => 'Contraseña de «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'Este dispositivo aún no tiene contraseña para $user. Se quedará aquí, '
      'en el almacenamiento seguro del sistema.';
  @override
  String get catalogEnterPassword => 'Introducir contraseña';
  @override
  String get catalogBack => 'Atrás';
  @override
  String get catalogSearchHint => 'Buscar en el catálogo';
  @override
  String get catalogEmpty => 'No hay nada aquí.';
  @override
  String get catalogMoreFailed => 'No se ha podido cargar la página siguiente.';
  @override
  String get catalogStateDrm => 'Protegido con DRM: Niman no puede abrirlo';
  @override
  String get catalogStateNoFormat => 'Ningún formato que Niman pueda abrir';
  @override
  String catalogDownloading(String percent) => 'Descargando $percent %';
  @override
  String get catalogDownloadingUnknown => 'Descargando…';
  @override
  String get catalogFormats => 'Formato';
  @override
  String get catalogFormatNoOpen => 'no se abre en Niman';
  @override
  String catalogFromCatalog(String name) => 'Del catálogo $name';
  @override
  String get catalogDownloadIntoLibrary => 'Descargar a la biblioteca';
  @override
  String get tabShelf => 'Libros';
  @override
  String get shelfInLibrary => 'En la biblioteca';
  @override
  String shelfFromCatalog(String name) => 'de $name';
  @override
  String get shelfFromACatalog => 'de un catálogo';
  @override
  String get shelfReading => 'Leyendo';
  @override
  String get shelfAll => 'Todos';
  @override
  String get shelfFound => 'Encontrados';
  @override
  String get shelfUnread => 'Sin leer';
  @override
  String get shelfRead => 'Leídos';
  @override
  String get shelfComics => 'Cómics';
  @override
  String get shelfKind => 'Formato';
  @override
  String get shelfState => 'Estado de lectura';
  @override
  String get shelfRating => 'Valoración';
  @override
  String get shelfRatingAny => 'Cualquier valoración';
  @override
  String get shelfRated => 'Valorados';
  @override
  String get shelfUnrated => 'Sin valorar';
  @override
  String shelfStarsAtLeast(int stars) => '$stars estrellas o más';
  @override
  String shelfStars(int stars) => '$stars de 5 estrellas';

  @override
  String shelfChapters(int count) => '$count cap.';
  @override
  String get shelfWithReview => 'Con reseña';
  @override
  String get shelfWithHighlights => 'Con resaltados';
  @override
  String get shelfOrigin => 'Origen';
  @override
  String get shelfOriginAny => 'Cualquier origen';
  @override
  String get shelfInFolderOnly => 'Solo en la carpeta';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Cualquier autor';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Cualquier serie';
  @override
  String get shelfFindName => 'Buscar un nombre';
  @override
  String get shelfYourRating => 'Tu valoración';
  @override
  String get shelfRatingHint =>
      'Toca de nuevo la estrella elegida para quitarla';
  @override
  String get shelfReview => 'Reseña';
  @override
  String get shelfReviewHint => '¿Qué te ha parecido?';
  @override
  String get shelfReviewWhere =>
      'Se guarda al principio de la nota de anotaciones del libro';
  @override
  String shelfReadOn(String date) => 'Leído el $date';
  @override
  String get shelfMarkRead => 'Marcar como leído';
  @override
  String get shelfMarkUnread => 'Marcar como no leído';
  @override
  String get shelfReadAgain => 'Volver a leer desde el principio';
  @override
  String get shelfBookDetails => 'Ficha del libro';
  @override
  String get shelfVerdictFailed => 'No se pudo escribir la nota del libro';
  @override
  String get shelfSaveCopy => 'Guardar una copia…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Ha fallado en $failed de $total libros';
  @override
  String get shelfTrashOff =>
      'La papelera está desactivada: un libro eliminado aquí no se podría '
      'recuperar';
  @override
  String get shelfOpenPlace => 'Abrir el lugar';
  @override
  String get shelfSearch => 'Buscar en los libros';
  @override
  String get shelfSearchHint => 'Título o autor';
  @override
  String get shelfSort => 'Ordenar por';
  @override
  String get shelfSortLastRead => 'Última lectura';
  @override
  String get shelfSortUnread => 'Sin leer primero';
  @override
  String get shelfSortTitle => 'Título';
  @override
  String get shelfSortAdded => 'Fecha de adición';
  @override
  String get shelfSortChapters => 'Capítulos';
  @override
  String get shelfFilters => 'Filtros';
  @override
  String get shelfClearFilters => 'Quitar filtros';
  @override
  String get shelfNoBooks =>
      'Aún no hay libros. Aquí aparecen los EPUB, los PDF y los cómics de la '
      'biblioteca.';
  @override
  String get shelfNoMatch => 'Ningún libro coincide con estos filtros.';
  @override
  String get shelfLoadFailed => 'No se pudieron leer los libros.';
  @override
  String get catalogStorageFull => 'No queda espacio en este dispositivo.';
  @override
  String get catalogStorageFailed =>
      'No se puede escribir en la carpeta de la biblioteca.';
  @override
  String get catalogDownloadNotBook => 'El catálogo no ha enviado un libro.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» no se ha descargado. $reason';
  @override
  String get booksFolderDefault => 'Libros';
  @override
  String get unknownAuthorFolder => 'Autor desconocido';
  @override
  String get catalogDownloadFolderTitle => 'Carpeta de descargas';
  @override
  String get catalogDownloadFolderHint =>
      'Los libros van aquí, una carpeta por autor.';
  @override
  String get catalogReadOnline => 'Leer en línea';
  @override
  String get catalogPageNotPicture => 'El catálogo no ha enviado una imagen.';
  @override
  String get catalogPagesNotListed =>
      'El catálogo no ha enviado la lista de páginas de este cómic.';
  @override
  String get catalogPublicTitle => 'Catálogos públicos';
  @override
  String get catalogPublicAdded => 'Añadido';
  @override
  String get catalogPublicGutenberg =>
      'Libros gratuitos de dominio público, en muchos idiomas';
  @override
  String get catalogPublicTextos =>
      'Clásicos de la literatura gratuitos, en español';
  @override
  String get catalogPublicWolneLektury =>
      'Literatura polaca gratuita y lecturas escolares';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formato';
  @override
  String get convertHow => 'Cómo';
  @override
  String get convertWhere => 'Dónde';
  @override
  String get convertHowBooks => 'Cómo, para los libros';
  @override
  String get convertHowFile => 'Un archivo por nota';
  @override
  String get convertHowFileDetail => 'Las subcarpetas se mantienen';
  @override
  String get convertHowBook => 'Un libro';
  @override
  String get convertHowBookDetail => 'Cada nota es un capítulo';
  @override
  String get convertHowZip => 'Todo en un zip';
  @override
  String get convertHowZipDetail => 'Un solo archivo para enviar';
  @override
  String get convertHowOnePdf => 'Un solo PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Cada nota en una página nueva, primero el índice';
  @override
  String get convertReasonPdfTooLarge =>
      'Las notas son demasiado grandes para un solo PDF. Haz un zip.';
  @override
  String get convertPerChapterBooks => 'Una carpeta por cada libro';
  @override
  String get convertWhereOutsideFiles =>
      'En una carpeta nueva, en el lugar que elijas';
  @override
  String get convertWhereOutsideMixed =>
      'Solo los archivos de las notas; los libros y las páginas pasan a ser '
      'notas de la biblioteca';
  @override
  String convertWhereLibraryAt(String folder) =>
      'En $folder · toca para cambiar';
  @override
  String get convertWhereBeside => 'Junto a los originales';
  @override
  String get convertWhereBesideDetail => 'Cada resultado junto a su archivo';
  @override
  String convertLeftOut(String names) => 'Nada que convertir, omitido: $names';
  @override
  String convertKindNotes(int n) => 'Notas: $n';
  @override
  String convertKindBooks(int n) => 'Libros: $n';
  @override
  String convertKindPages(int n) => 'Páginas web: $n';
  @override
  String get convertOriginalsStay => 'Los originales se quedan donde están.';
  @override
  String get convertCounting => 'Contando las notas…';
  @override
  String get convertNoNotes => 'Aquí no hay ninguna nota que convertir.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'No se pudo leer el archivo.';
  @override
  String get convertReasonPrint => 'No se pudo imprimir la página.';
  @override
  String get convertReasonOther => 'Algo salió mal con este archivo.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Detener';
  @override
  String get convertStopping => 'Deteniendo…';
  @override
  String get convertPaused => 'En pausa mientras la app está en segundo plano';
  @override
  String get convertPreparing => 'Preparando…';
  @override
  String get convertBusy => 'Ya hay otra conversión en curso.';
  @override
  String get convertReportDone => 'Conversión terminada';
  @override
  String get convertReportProblems => 'Algunos archivos no se convirtieron';
  @override
  String get convertReportStopped => 'Conversión detenida';
  @override
  String get convertReportNone => 'No se convirtió nada';
  @override
  String convertReportConverted(int n) => 'Convertidos: $n';
  @override
  String convertReportIn(String place) => 'En $place';
  @override
  String convertReportFailed(int n) => 'Sin convertir: $n';
  @override
  String convertReportNotReached(int n) => 'Sin procesar: $n';
  @override
  String get convertReportDiskFull =>
      'El disco está lleno, así que el resto no se convirtió.';
  @override
  String get convertReportNoEngine =>
      'La impresora de PDF ya no está, así que el resto no se convirtió.';
  @override
  String get convertClose => 'Cerrar';
  @override
  String get convertNeedsLibrary =>
      'Abre una biblioteca para convertir archivos.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'La conversión falló: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Convertir…';
  @override
  String get convertLibraryCommand => 'Convertir biblioteca…';
  @override
  String get convertBookCommand => 'Convertir un libro…';
  @override
  String get convertPageCommand => 'Convertir una página web…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Adjuntos';
  @override
  String get attachmentsManage => 'Gestionar adjuntos';
  @override
  String get attachmentsManageSubtitle =>
      'Todos los archivos de la biblioteca, con su tamaño y las notas que '
      'los usan';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count archivo, $size' : '$count archivos, $size';
  @override
  String get attachmentsNone => 'Aún no hay adjuntos';
  @override
  String get attachmentsImages => 'Imágenes';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Documentos';
  @override
  String get attachmentsOther => 'Otros';
  @override
  String get attachmentsUnused => 'Sin usar';
  @override
  String get attachmentsDuplicates => 'Duplicados';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Usado en $notes nota' : 'Usado en $notes notas';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes nota' : '$notes notas';
  @override
  String get attachmentNotUsed => 'Sin usar';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count archivo sin usar, $size'
      : '$count archivos sin usar, $size';
  @override
  String get attachmentsUnusedNone => 'Todos los archivos se usan';
  @override
  String get attachmentsUnusedWait =>
      'Aún se está leyendo la biblioteca. Los archivos sin usar aparecerán '
      'cuando termine.';
  @override
  String get attachmentsUnusedBooks =>
      'Los libros, los PDF y los cómics nunca aparecen aquí.';
  @override
  String get attachmentNoUse => 'No se encontró ningún uso';
  @override
  String get attachmentsCheckFirst => 'Por revisar';
  @override
  String get attachmentsCheckFirstHint =>
      'Ningún enlace lleva aquí, pero una nota tiene el nombre en su texto.';
  @override
  String attachmentNamedIn(String note) => 'Mencionado en $note';
  @override
  String get attachmentNamedInTrash => 'Mencionado en una nota de la papelera';
  @override
  String attachmentsTrashed(int count) => 'Movidos a la papelera: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? '¿Eliminar para siempre $count archivo ($size)?'
      : '¿Eliminar para siempre $count archivos ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'La papelera está desactivada en esta biblioteca, así que no se podrán '
      'recuperar. Las versiones anteriores de las notas no se revisan: '
      'alguna aún podría mencionarlos.';
  @override
  String attachmentsKept(int count) =>
      'Conservados, porque algo los usa: $count';
  @override
  String get attachmentsNotSaved =>
      'No se pudo guardar una nota abierta, así que no se movió nada.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grupo, $size por recuperar'
      : '$groups grupos, $size por recuperar';
  @override
  String get attachmentsDuplicatesHint =>
      'Los archivos del mismo tamaño se leen y se comparan.';
  @override
  String get attachmentsDuplicatesFind => 'Buscar duplicados';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Leyendo archivos: $done de $total';
  @override
  String get attachmentsDuplicatesNone => 'Ningún archivo está repetido';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count archivos idénticos, $size cada uno';
  @override
  String get attachmentKeepOne => 'Conservar uno';
  @override
  String get attachmentsKeepOneHint =>
      'Las notas que usan las otras copias pasan a la que conservas, y las '
      'copias van a la papelera.';
  @override
  String get attachmentsStayTitle => 'Algunas copias se quedan';
  @override
  String get attachmentUsedElsewhere => 'Usado fuera de las notas';
  @override
  String get attachmentNameUnsure => 'Su nombre no se puede buscar';
  @override
  String get attachmentsUnusedUnread =>
      'No se pudieron leer todos los archivos, así que no se puede saber '
      'cuáles están sin usar. No se movió nada.';
  @override
  String attachmentFrees(String size) => 'Libera $size';
  @override
  String get attachmentStayLink => 'No se pudo cambiar un enlace al archivo';
  @override
  String get attachmentStayNamed => 'Un texto aún contiene su nombre';
  @override
  String get attachmentStayChanged => 'Ya no es el mismo archivo';
  @override
  String get attachmentStayFile => 'No se pudo mover el archivo';
  @override
  String attachmentsUndoLeft(int count) => 'No se pudieron restaurar: $count';
  @override
  String attachmentsUnread(int count) => 'No se pudieron leer: $count';

  @override
  String get renameRulesTitle => 'Renombrar con reglas';

  @override
  String get renameRulesHint => 'Las reglas se aplican de arriba abajo.';

  @override
  String get renameRulesRecipe => 'Receta';

  @override
  String get renameRulesRecipeDateFirst => 'Fecha al principio';

  @override
  String get renameRulesRecipeNumbered => 'Numerar en orden';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor al principio';

  @override
  String get renameRulesRecipeNone => 'Sin reglas';

  @override
  String get renameRulesRecipeSave => 'Guardar como receta';

  @override
  String get renameRulesRecipeDelete => 'Eliminar la receta';

  @override
  String get renameRulesRuleClean => 'Limpiar';

  @override
  String get renameRulesRuleDate => 'Fecha';

  @override
  String get renameRulesRuleCase => 'Mayúsculas';

  @override
  String get renameRulesRuleNumber => 'Numeración';

  @override
  String get renameRulesCleanUnderscores => 'Guiones bajos en espacios';

  @override
  String get renameRulesCleanSpaces => 'Espacios de más';

  @override
  String get renameRulesCleanCopies => 'El «(1)» de las copias';

  @override
  String get renameRulesCleanAccents => 'Acentos';

  @override
  String get renameRulesDateFormat => 'Escribirla así';

  @override
  String get renameRulesDateNone => 'Quitarla';

  @override
  String get renameRulesPlace => 'Dónde';

  @override
  String get renameRulesPlaceStart => 'Al principio';

  @override
  String get renameRulesPlaceEnd => 'Al final';

  @override
  String get renameRulesPlaceStay => 'Donde está';

  @override
  String get renameRulesCaseSentence => 'Primera letra mayúscula';

  @override
  String get renameRulesCaseTitle => 'Cada Palabra En Mayúscula';

  @override
  String get renameRulesCaseLower => 'todo en minúsculas';

  @override
  String get renameRulesCaseUpper => 'TODO EN MAYÚSCULAS';

  @override
  String get renameRulesFindBroken =>
      'La expresión no está completa: la regla espera.';

  @override
  String get renameRulesTooSlow => 'La expresión tarda demasiado: cámbiala.';

  @override
  String get renameRulesNumberFrom => 'Empezar en';

  @override
  String get renameRulesNumberDigits => 'Cifras';

  @override
  String get renameRulesTwins => 'Si dos archivos tuvieran el mismo nombre';

  @override
  String get renameRulesTwinsNumber => 'Añadir 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Conservar el nombre anterior';

  @override
  String get renameRulesTwinNumbered => 'Nombre ocupado: numerado';

  @override
  String get renameRulesTwinLeft => 'Nombre ocupado: sin cambios';

  @override
  String renameRulesLinksFollow(int count) => 'Enlaces que seguirán: $count';

  @override
  String get renameRulesNothing => 'Ningún nombre cambia';

  @override
  String renameRulesDone(int count) => 'Renombrados: $count';

  @override
  String get renameRulesUndoAll => 'Deshacer todo';

  @override
  String get renameRulesUndone => 'Los nombres vuelven a ser los de antes.';

  @override
  String get renameRulesRules => 'Reglas';

  @override
  String get renameRulesExample => 'A partir de un ejemplo';

  @override
  String get renameRulesExampleHint =>
      'Escribe un nombre como lo quieres: Niman encuentra las reglas que '
      'lo dan.';

  @override
  String get renameRulesExampleAnother => 'Otro ejemplo';

  @override
  String get renameRulesExampleFound => 'Reglas encontradas';

  @override
  String get renameRulesExampleNone =>
      'Ninguna regla da este nombre: vale solo para este archivo.';

  @override
  String get renameRulesExampleEdit => 'Editar las reglas';

  @override
  String get renameRulesEmpty => 'Sin reglas: elige una receta o añade una.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Servidor de Niman';
  @override
  String get srvPreview =>
      'El servidor de Niman es nuevo: funciona, pero aún está a prueba. Tus '
      'archivos siguen en cada dispositivo como siempre; guarda una copia de '
      'seguridad.';
  @override
  String get srvAddress => 'Dirección o enlace';
  @override
  String get srvAddressAbout =>
      'La dirección de tu propio servidor, o un enlace que te hayan dado: una '
      'invitación, o uno creado en otro dispositivo tuyo.';
  @override
  String get srvContinue => 'Continuar';
  @override
  String get srvSetupAbout =>
      'Este servidor es nuevo. Al arrancar mostró un código de configuración: '
      'quien lo introduzca será su propietario.';
  @override
  String get srvSetupCode => 'Código de configuración';
  @override
  String get srvYourName => 'Tu nombre, como lo ven los demás';
  @override
  String get srvRecoverAbout =>
      'Este servidor ya está en uso. Para entrar con este dispositivo, crea '
      'un enlace en otro dispositivo tuyo (Sincronización, «Tus '
      'dispositivos», «Añadir un dispositivo») o introduce aquí tu código de '
      'recuperación.';
  @override
  String srvInvited(String from, String title) =>
      '$from comparte «$title» contigo';
  @override
  String get srvJoinMerges =>
      'Lo que hay en esta biblioteca y lo que hay en el servidor se unen. No '
      'se borra nada: donde un archivo sea distinto, eliges tú.';
  @override
  String get srvChooseLibrary => 'Qué biblioteca';
  @override
  String get srvNewLibrary => 'Esta biblioteca, nueva en el servidor';
  @override
  String srvCopiedLibrary(String path) =>
      'Una copia de la biblioteca tal como estaba: $path';
  @override
  String get srvRecoveryTitle => 'Código de recuperación';
  @override
  String get srvRecoveryBody =>
      'Tus notas están cifradas y el servidor no puede abrirlas. Si pierdes '
      'todos tus dispositivos, este código es la única forma de volver a '
      'entrar. Escríbelo en papel; quien lo tenga puede leerlo todo.';
  @override
  String get srvRecoveryKept => 'Ya lo he anotado';
  @override
  String get srvRecoveryAbout =>
      'La única forma de volver a entrar si pierdes todos tus dispositivos';
  @override
  String get srvRecoveryMissing =>
      'Aún sin anotar: sin él, perder tus dispositivos es perder lo que hay '
      'en el servidor';
  @override
  String get srvLinkQr => 'El enlace como código QR';
  @override
  String get srvRoleOwner => 'Propietario';
  @override
  String get srvRoleOwnerAbout => 'Lee, escribe y decide quién más está';
  @override
  String get srvRoleEditor => 'Puede escribir';
  @override
  String get srvRoleEditorAbout => 'Lee y cambia todo';
  @override
  String get srvRoleReader => 'Puede leer';
  @override
  String get srvRoleReaderAbout => 'Lee, y no puede cambiar nada';
  @override
  String get srvPeople => 'Personas';
  @override
  String srvYou(String name) => '$name (tú)';
  @override
  String get srvThroughLibrary => 'de la biblioteca';
  @override
  String get srvInvite => 'Invitar a alguien';
  @override
  String get srvInviteAbout => 'Un enlace para una persona, válido tres días';
  @override
  String get srvInviteRole => '¿Qué puede hacer?';
  @override
  String srvInviteTitle(String title) => 'Invitación a «$title»';
  @override
  String get srvInviteBody =>
      'Envía este enlace a una sola persona: funciona una vez, en un plazo de '
      'tres días. Se pega en Niman, en Sincronización, Servidor de Niman.';
  @override
  String get srvChangeRole => 'Cambiar lo que puede hacer';
  @override
  String srvRemovePersonTitle(String name) => '¿Quitar a $name?';
  @override
  String get srvRemovePersonBody =>
      'Desde ahora no recibe nada nuevo. Lo que ya tiene en sus dispositivos '
      'se queda allí.';
  @override
  String get srvLeave => 'Dejar esta biblioteca';
  @override
  String get srvLeaveAbout =>
      'Deja de sincronizarse con este dispositivo. Tus archivos se quedan '
      'aquí.';
  @override
  String get srvDevices => 'Tus dispositivos';
  @override
  String get srvDevicesAbout => 'Añade otro, o quita uno que hayas perdido';
  @override
  String get srvThisDevice => 'Este dispositivo';
  @override
  String get srvUnnamedDevice => 'Un dispositivo sin nombre';
  @override
  String srvSeen(String when) => 'Última vez aquí: $when';
  @override
  String get srvAddDevice => 'Añadir un dispositivo';
  @override
  String get srvAddDeviceAbout =>
      'Un enlace para otro dispositivo tuyo, válido media hora';
  @override
  String get srvAddDeviceBody =>
      'Abre Niman en el otro dispositivo, en Sincronización, Servidor de '
      'Niman, y pega este enlace o enfócalo con la cámara. Da acceso a todo '
      'lo que tienes en el servidor: no se lo envíes a nadie.';
  @override
  String get srvRemoveDevice => 'Quitar este dispositivo';
  @override
  String get srvRemoveDeviceBody =>
      'Ya no podrá sincronizarse, y tus claves se cambian. Recibes un código '
      'de recuperación nuevo: el anterior deja de funcionar.';
  @override
  String get srvConnected => 'Conectado';
  @override
  String get srvNotConnected => 'No conectado';
  @override
  String get srvSharedFolder => 'Carpeta compartida';
  @override
  String get srvSharedNote => 'Nota compartida';
  @override
  String get srvShareAction => 'Compartir…';
  @override
  String get srvShare => 'Compartir';
  @override
  String srvShareTitle(String name) => '¿Compartir «$name»?';
  @override
  String get srvShareFolderBody =>
      'Se queda donde está en tu biblioteca, con todo lo que contiene. '
      'Después invitas a otras personas, cada una a leer o a escribir.';
  @override
  String get srvShareNoteBody =>
      'Se queda donde está en tu biblioteca, y las imágenes que muestra van '
      'con ella. Después invitas a otras personas, cada una a leer o a '
      'escribir.';
  @override
  String get srvUnshare => 'Dejar de compartir';
  @override
  String get srvUnshareAbout =>
      'Todos los demás pierden el acceso; lo que ya tienen en sus '
      'dispositivos se queda allí. En tu biblioteca no cambia nada.';
  @override
  String get srvPage => 'La página del servidor';
  @override
  String get srvPageAbout =>
      'Estado, estadísticas y ajustes del servidor, en el navegador';
  @override
  String get srvLiveTitle => 'Escribir juntos en vivo';
  @override
  String get srvLiveAbout =>
      'Cuando una nota está abierta en dos sitios, cada uno ve las letras y '
      'el cursor del otro';
  @override
  String srvLiveWith(String names) => 'Aquí ahora: $names';
  @override
  String get srvReadOnly => 'Puedes leer esta nota, no cambiarla';
  @override
  String get srvPlainTitle => 'Copia legible en el servidor';
  @override
  String get srvPlainAbout =>
      'El servidor escribe además los archivos en una carpeta, para abrirlos '
      'y guardarlos. Quien administra el servidor puede leerlos.';
  @override
  String get srvPlainOff =>
      'La carpeta se borra del servidor, y la biblioteca recibe una clave '
      'nueva.';
  @override
  String get srvVersions => 'En el servidor';
  @override
  String get srvVersionsAbout => 'Versiones de todos los dispositivos';
  @override
  String get srvDeleted => 'Eliminados en el servidor';
  @override
  String get srvDeletedAbout =>
      'Archivos eliminados desde cualquier dispositivo, para recuperarlos';
  @override
  String srvRestored(String path) => 'Restaurado: $path';
  @override
  String get srvEraseBody =>
      'El archivo y todas sus versiones se borran del servidor, y nadie puede '
      'recuperarlos.';
  @override
  String get srvNothing => 'Aquí no hay nada';
  @override
  String get srvErrorOffline => 'El servidor no responde.';
  @override
  String get srvErrorNoAccount =>
      'El servidor no conoce este dispositivo, o ya no.';
  @override
  String get srvErrorLinkGone =>
      'Este enlace ya se usó o es demasiado antiguo. Pide otro.';
  @override
  String get srvErrorWrongCode => 'Este código no es válido, o ya no lo es.';
  @override
  String get srvErrorWrongRecovery =>
      'Este no es un código de recuperación de este servidor.';
  @override
  String get srvErrorAlreadySetUp => 'Este servidor ya tiene propietario.';
  @override
  String get srvErrorAlreadyIn => 'Ya estás dentro.';
  @override
  String get srvErrorLastOwner =>
      'Tiene que haber al menos un propietario. Haz antes propietario a otra '
      'persona.';
  @override
  String get srvErrorCreating =>
      'En este servidor solo su propietario puede añadir bibliotecas. Pide '
      'una invitación.';
  @override
  String get srvErrorFull =>
      'A la biblioteca no le queda espacio en el servidor.';
  @override
  String get srvErrorSharedAlready =>
      'Algo de su interior ya está compartido. Deja antes de compartirlo.';
  @override
  String get srvErrorRights => 'Aquí no puedes hacer eso.';
  @override
  String get srvErrorVersion =>
      'Las versiones de la aplicación y del servidor están demasiado lejos. '
      'Actualiza la más antigua.';
  @override
  String get srvErrorNotAServer =>
      'En esta dirección no hay ningún servidor de Niman.';
  @override
  String srvErrorOther(String why) => 'No ha funcionado: $why';
  @override
  String get sealTitle => 'Cifrado en este dispositivo';
  @override
  String get sealAbout =>
      'Los archivos de esta biblioteca están cifrados en este dispositivo, y '
      'solo Niman los abre, con una contraseña.';
  @override
  String get sealAboutOthers =>
      'Otros programas ya no pueden abrirlos aquí, y los nombres de archivos '
      'y carpetas se siguen pudiendo leer. Tus otros dispositivos y el '
      'servidor no cambian.';
  @override
  String get sealAboutForget =>
      'Sin la contraseña nadie puede volver a abrir estos archivos. Anótala.';
  @override
  String get sealAboutLess =>
      'Los widgets no muestran nada de esta biblioteca, y los recordatorios '
      'no dicen de qué tratan.';
  @override
  String get sealAgain => 'La contraseña otra vez';
  @override
  String get sealDiffer => 'Las dos contraseñas no son iguales.';
  @override
  String get sealShort => 'Usa al menos 8 caracteres.';
  @override
  String get sealWrong => 'Esa no es la contraseña.';
  @override
  String get sealKeep => 'Abrir sin preguntar en este dispositivo';
  @override
  String get sealKeepAbout =>
      'El sistema guarda la clave. Quien pueda usar este dispositivo puede '
      'abrir la biblioteca.';
  @override
  String get sealStart => 'Cifrar la biblioteca';
  @override
  String get sealWorking => 'Cifrando los archivos';
  @override
  String get sealOpening => 'Quitando el cifrado';
  @override
  String get sealWait =>
      'Deja Niman abierto. Si se interrumpe no se pierde nada: sigue la '
      'próxima vez que se abra la biblioteca.';
  @override
  String sealProgress(String done, String all) => '$done de $all archivos';
  @override
  String get sealDone => 'La biblioteca está cifrada.';
  @override
  String get sealUndone => 'La biblioteca ya no está cifrada.';
  @override
  String sealLeft(String files) =>
      'Estos archivos no se pudieron cambiar y están como estaban: $files';
  @override
  String sealAsk(String name) => '«$name» está cifrada';
  @override
  String get sealOthers => 'Otras bibliotecas';
  @override
  String get sealLock => 'Bloquear ahora';
  @override
  String get sealLockAbout =>
      'Cierra la biblioteca y pide la contraseña la próxima vez';
  @override
  String get sealChange => 'Cambiar la contraseña';
  @override
  String get sealNew => 'Contraseña nueva';
  @override
  String get sealChanged => 'La contraseña se ha cambiado.';
  @override
  String get sealStop => 'Quitar el cifrado';
  @override
  String get sealStopAbout =>
      'Quien pueda usar este dispositivo podrá volver a leer los archivos.';
  @override
  String get sealReminder => 'Un recordatorio';
  @override
  String get sealReminderAbout => 'Abre Niman para leerlo.';
  @override
  String get sealCopied =>
      'Esta es una copia legible: lo que cambies en ella no vuelve a la '
      'biblioteca.';
  @override
  String srvOutside(String files) =>
      'Sus notas muestran archivos que no están en ella: $files. Las personas '
      'con quienes la compartas no los verían.';
  @override
  String get srvBringIn => 'Moverlos a ella y compartir';
  @override
  String get srvShareWithout => 'Compartir sin ellos';
  @override
  String srvMoveIn(String folder) =>
      '«$folder» está compartida: todos los que están en ella verán lo que '
      'muevas ahí.';
  @override
  String srvMoveOut(String folder) =>
      '«$folder» está compartida: lo que saques de ella desaparece para las '
      'personas con quienes la compartes.';
  // End of the sync server.
}
