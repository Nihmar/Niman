// The Portuguese (Brazil) strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class PortugueseStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan.',
    'fev.',
    'mar.',
    'abr.',
    'maio',
    'jun.',
    'jul.',
    'ago.',
    'set.',
    'out.',
    'nov.',
    'dez.',
  ];
  @override
  List<String> get weekdayNames => const [
    'segunda-feira',
    'terça-feira',
    'quarta-feira',
    'quinta-feira',
    'sexta-feira',
    'sábado',
    'domingo',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'seg.',
    'ter.',
    'qua.',
    'qui.',
    'sex.',
    'sáb.',
    'dom.',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Lixeira';
  @override
  String get trashOpenTitle => 'Abrir a lixeira';
  @override
  String get trashUseTitle => 'Usar a lixeira';
  @override
  String get trashSubtitle => 'Se estiver desativado, apagar é definitivo';
  @override
  String get trashAutoEmptyTitle => 'Esvaziamento automático da lixeira';
  @override
  String get trashAutoEmptySubtitle =>
      'As eliminações antigas perdem-se ao abrir a biblioteca';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nunca'
      : days == 1
      ? '1 dia'
      : '$days dias';
  @override
  String get debugLogsTitle => 'Logs de depuração';
  @override
  String get debugLogsSubtitle =>
      'Registra os eventos do app em um buffer em memória';
  @override
  String get lineNumbersTitle => 'Números de linha';
  @override
  String get lineNumbersSubtitle =>
      'Mostra a coluna de números de linha no editor';
  @override
  String get readableLineLengthTitle => 'Comprimento de linha legível';
  @override
  String get readableLineLengthSubtitle =>
      'Manter o texto da nota numa coluna centrada em vez de ocupar toda a '
      'largura da janela';
  @override
  String get noteColumnWidthTitle => 'Largura da coluna';
  @override
  String get noteColumnWidthSubtitle =>
      'A largura da coluna da nota; 100% é a predefinida';
  @override
  String get keyboardOnOpenTitle => 'Teclado ao abrir';
  @override
  String get keyboardOnOpenSubtitle =>
      'Mostra o teclado assim que uma nota abre. Se estiver desativado, ao '
      'primeiro toque.';
  @override
  String get editorKindSource => 'Fonte Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'O texto com os seus símbolos, como # e **';
  @override
  String get editorKindWysiwygSubtitle => 'Texto formatado, editado no local';
  @override
  String get editorKindLastOn => 'Pelo menos um editor tem de ficar ativado';
  @override
  String get settingsFolderToCreate => 'por criar';
  @override
  String get settingsFolderOnUse =>
      'Uma pasta em falta é criada na primeira vez que for necessária.';
  @override
  String get settingsFolderIsFile => 'Há um ficheiro com este nome';
  @override
  String get settingsFolderUnreadable => 'Não é possível ler';
  @override
  String get settingsSearchHint => 'Pesquisar definições';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 definição encontrada' : '$count definições encontradas';
  @override
  String get settingsSearchNothing =>
      'Nenhuma definição tem este nome. Tente uma palavra mais curta ou abra:';
  @override
  String get settingsSearchFeaturesHint => 'Tudo o que pode ativar';
  @override
  String get settingsWordsThemes =>
      'escuro, claro, tema escuro, modo noturno, noite, cores';
  @override
  String get settingsWordsTextSize =>
      'texto grande, texto pequeno, zoom, aumentar, letra grande';
  @override
  String get settingsWordsSpelling =>
      'ortografia, corretor, erros, sublinhado vermelho';
  @override
  String get settingsWordsSync =>
      'cópia de segurança, backup, nuvem, senha, palavra-passe, conta, outros '
      'dispositivos';
  @override
  String get settingsWordsShortcuts => 'teclas, combinações de teclas, teclado';
  @override
  String get settingsWordsFolders =>
      'caminho, localização, onde guardar os ficheiros';
  @override
  String get settingsWordsClock => 'relógio, horário';
  @override
  String get settingsWordsTray =>
      'minimizar, segundo plano, ícone, botão fechar';
  @override
  String get settingsWordsFeatures =>
      'predefinição, ativar, desativar, ocultar, simplificar';
  @override
  String get settingsWordsAbout =>
      'sobre, versão, informações, ajuda, comunicar um problema';
  @override
  String get settingsWordsProperties => 'metadados, cabeçalho, campos';
  @override
  String get settingsWordsOcr => 'digitalizar, foto, texto das imagens';
  @override
  String get settingsWordsTranscription =>
      'voz, ditado, voz para texto, gravação';
  @override
  String get settingsWordsTrash =>
      'recuperar, restaurar, notas eliminadas, versões antigas';
  @override
  String get settingsWordsReminders => 'notificações, avisos, alarme';
  @override
  String get settingsWordsNavigation =>
      'barra inferior, separadores, abas, menu, página inicial';
  @override
  String get settingsWordsStudy =>
      'cartões, repetição espaçada, baralhos, revisão';
  @override
  String get settingsWordsIndex =>
      'reparar, notas em falta, a pesquisa não encontra';
  @override
  String get settingsWordsDictionaries =>
      'significado, definição, vocabulário, procurar uma palavra';
  @override
  String get settingsToggleOn => 'Ativado';
  @override
  String get settingsToggleOff => 'Desativado';
  @override
  String settingTurnOnFirst(String setting) => 'Ative primeiro “$setting”';
  @override
  String get switchToWysiwygTooltip => 'Trocar para o editor WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Trocar para a fonte Markdown';
  @override
  String get switchToSourceLabel => 'Fonte';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Aparência e leitura';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Aspeto do editor';
  @override
  String get settingsEditorTidy => 'Arrumação do Markdown';
  @override
  String get settingsSectionReminders => 'Lembretes';
  @override
  String get keyboardShortcutsTitle => 'Atalhos de teclado';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteca $name';
  @override
  String get settingsGroupLibraryHint => 'aplica apenas a esta biblioteca';
  @override
  String get settingsGroupAppHint => 'aplica a todas as bibliotecas';
  @override
  String get settingsAreaGeneral => 'Geral';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Idioma, área de notificação, atualizações'
      : 'Idioma, atualizações';
  @override
  String get settingsAreaHelp => 'Ajuda e informações';
  @override
  String get settingsHelpHint =>
      'Comandos, guia de Markdown, registro de alterações, diagnóstico';
  @override
  String get settingsAppearanceHint => 'Texto, livros, bandas desenhadas';
  @override
  String get settingsSectionDiagnostics => 'Diagnóstico';
  @override
  String get settingsAreaJournal => 'Diário e calendário';
  @override
  String get settingsJournalHint => 'Entradas, eventos, lembretes';
  @override
  String get settingsAreaIndex => 'Índice e pesquisa';
  @override
  String get settingsIndexHint => 'PDFs e livros, reparação do índice';
  @override
  String get settingsSectionSearchMisses =>
      'Se a pesquisa não encontrar uma nota';
  @override
  String get reindexSubtitle =>
      'Lê de novo as notas do disco. Tente isto primeiro.';
  @override
  String get rebuildIndexSubtitle =>
      'Começa do zero. As notas não são tocadas.';
  @override
  String get settingsAreaTransfer => 'Importar, converter, exportar';
  @override
  String get settingsSectionImport => 'Importar';
  @override
  String get settingsSectionConvert => 'Converter';
  @override
  String get settingsSectionCalendars => 'Calendários';
  @override
  String get settingsScopeDevice => 'apenas neste dispositivo';
  @override
  String get settingsScopeLibrary =>
      'para esta biblioteca, em todos os dispositivos';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Pastas e caminhos';
  @override
  String get settingsAreaTrashHistory => 'Lixeira e cronologia';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Necessita de um teclado físico conectado';
  @override
  String get settingsSectionUpdates => 'Atualizações';
  @override
  String get autoUpdateTitle => 'Atualizações automáticas';
  @override
  String get autoUpdateSubtitle =>
      'Verifica o GitHub Releases ao iniciar e a cada 6 horas';
  @override
  String get checkForUpdatesTitle => 'Verificar atualizações';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version está disponível';
  @override
  String get updateUpToDate => 'Niman está atualizado';
  @override
  String get updateNoneFound => 'Ainda não foi encontrada nenhuma versão nova';
  @override
  String get updateCheckFailed => 'Falha ao verificar atualizações';
  @override
  String get updateInstallerStarted => 'Instalador iniciado';
  @override
  String updateDownloading(Object percent) => 'A transferir… $percent%';
  @override
  String get updateLater => 'Mais tarde';
  @override
  String get updateInstallPermissionTitle => 'Permitir instalar a atualização';
  @override
  String get updateInstallPermissionBody =>
      'O Android pergunta uma vez antes de o Niman poder instalar as próprias '
      'atualizações. Ative «Permitir desta fonte» para o Niman e volte: a '
      'instalação continua.';
  @override
  String get updateOpenSettings => 'Abrir definições';
  @override
  String get updateInstallerFailed => 'O instalador não abriu';
  @override
  String get updateInstallPermissionMissing =>
      'A atualização não pode ser instalada até que o Niman tenha '
      'permissão para instalar aplicativos. O arquivo baixado foi '
      'mantido: «Baixar» o instala sem baixá-lo de novo.';
  @override
  String get updateReleasePage => 'Página da versão';
  @override
  String get updateTestingBuild =>
      'As versões de teste não se atualizam sozinhas: instale a seguinte à '
      'mão.';
  @override
  String get updateFromAppStore => 'A App Store mantém o Niman atualizado.';
  @override
  String get updateFromReleasePage =>
      'Num computador, o Niman não se atualiza sozinho: transfira a nova '
      'versão do GitHub e instale-a como instalou esta.';
  @override
  String get settingsSpellCheckTitle => 'Conferir ortografia';
  @override
  String get settingsSpellCheckSubtitle =>
      'Soblinha palavras mal escritas enquanto você escreve.';
  @override
  String get spellCheckDictionaryTitle => 'Dicionário';
  @override
  String get spellCheckDictionarySystem => 'Padrão do sistema';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Escolher dicionários';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Escolha cada idioma em que esta biblioteca está escrita. Uma '
      'palavra está certa se algum dicionário escolhido a conhece; sem '
      'escolha, o idioma do sistema decide.';
  @override
  String get spellCheckNoDictionaries =>
      'Nenhum dicionário encontrado neste sistema.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Conferir ortografia';
  @override
  String get spellCheckTitle => 'Ortografia';
  @override
  String get spellCheckEmpty => 'Sem erros de ortografia.';
  @override
  String get spellLanguageLabel => 'Idioma da nota';
  @override
  String get spellLanguageAuto => 'Idiomas da biblioteca';
  @override
  String get spellLanguageMissing =>
      'Não há dicionário para este idioma: a nota não é verificada.';
  @override
  String get spellCheckUnavailable =>
      'hunspell não está instalado neste sistema.';
  @override
  String get spellCheckNoSuggestions => 'Sem sugestões';
  @override
  String spellCheckCount(int count) => '$count para revisar';
  @override
  String spellCheckLine(int line) => 'linha $line';
  @override
  String get addWordToDictionary => 'Adicionar ao dicionário';
  @override
  String get spellCheckIgnore => 'Ignorar';

  @override
  String indentWidthValue(int spaces) => '$spaces espaços';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Brilho';
  @override
  String get themeBrightnessSubtitle =>
      'Claro, escuro ou o que o dispositivo estiver ajustado';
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
  String get themesInUse => 'Em uso';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Tema novo';
  @override
  String get themeNewName => 'Nome';
  @override
  String get themeNewStartFrom => 'Partir de';
  @override
  String get themeNewRandom => 'Cores aleatórias';
  @override
  String get themeNameTaken => 'Já existe um tema com este nome';
  @override
  String themeDeleteBody(String name) =>
      'Eliminar «$name»? As suas cores desaparecem para sempre.';
  @override
  String get themeDuplicate => 'Duplicar';
  @override
  String get themeMenuTooltip => 'Ações do tema';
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
  String get themeEditorCalendar => 'Calendário';
  @override
  String get calendarNewEvent => 'Novo evento';
  @override
  String get calendarAdd => 'Adicionar';
  @override
  String get calendarEndOptional => 'Fim opcional';
  @override
  String get calendarRemindMe => 'Lembrar-me';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min antes';
  @override
  String get calendarLinePreview => 'A linha, como será escrita';
  @override
  String get calendarAddEvent => 'Adicionar evento';
  @override
  String get calendarOpenInFile => 'Abrir em calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Lembrete às $time';
  @override
  String get calendarEndsNever => 'Nunca termina';
  @override
  String calendarEndsOn(String date) => 'Termina em $date';
  @override
  String get calendarSkipAction => 'Ignorar';
  @override
  String get calendarScopeEditTitle => 'Editar evento recorrente';
  @override
  String get calendarScopeDeleteTitle => 'Excluir evento recorrente';
  @override
  String get calendarScopeThis => 'Este evento';
  @override
  String get calendarScopeFollowing => 'Este e os seguintes';
  @override
  String get calendarScopeAll => 'Todos os eventos';
  @override
  String get calendarEventDay => 'Dia';
  @override
  String get journalCalendarTitle => 'Calendário';
  @override
  String get journalCalendarNewTabTitle =>
      'Abrir as entradas num novo separador';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Uma entrada aberta a partir do calendário tem o seu próprio '
      'separador em vez de ocupar o da nota aberta. No telemóvel todas '
      'as notas ficam abertas de qualquer forma.';
  @override
  String get journalEventTimesTitle => 'Horas dos eventos';
  @override
  String get journalEventTimesSubtitle =>
      'Como escritas no ficheiro, ou como um relógio na sua zona';
  @override
  String get journalEventTimesWritten => 'Como escritas';
  @override
  String get journalEventTimesClock => 'Relógio';
  @override
  String get themeEditorRolesHint =>
      'Cada cor tem o nome que usa o ficheiro exportado';
  @override
  String get themeEditorDiscardTitle => 'Descartar as alterações';
  @override
  String get themeEditorDiscardBody => 'As cores que alterou não são guardadas';
  @override
  String get themeEditorDiscard => 'Descartar';
  @override
  String get themeEditorBadColor => 'Usa #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportar';
  @override
  String themeExportDone(String where) => 'Tema exportado para $where';
  @override
  String themeFileFailed(String error) =>
      'Não foi possível mover o tema: $error';
  @override
  String get themeImport => 'Importar';
  @override
  String get themeImportInvalid => 'Este ficheiro não é um tema do Niman';
  @override
  String themeImportVersion(int version) =>
      'Este tema vem de um Niman mais recente (versão $version)';
  @override
  String themeImportBadRole(String role) =>
      'O ficheiro não dá cor para «$role»';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Tamanho do texto da interface';
  @override
  String get uiTextScaleSubtitle =>
      'A árvore, as abas e os diálogos; por cima do ajuste do sistema';
  @override
  String get noteTextScaleTitle => 'Tamanho do texto das notas';
  @override
  String get noteTextScaleSubtitle =>
      'O editor e a pré-visualização, que sempre coincidem';
  @override
  String get sourceFontTitle => 'Tipo de letra do editor de código';
  @override
  String get sourceFontSubtitle =>
      'O tipo de letra do painel de código; a pré-visualização mantém o da '
      'nota';
  @override
  String get sourceFontMonospace => 'Monoespaçado';
  @override
  String get sourceFontSansSerif => 'Sem serifa';
  @override
  String get sourceFontSerif => 'Com serifa';
  @override
  String get epubLookTitle => 'Aspeto dos livros';
  @override
  String get epubLookSubtitle =>
      'Tema, tipo de letra e tamanho do texto dos livros EPUB, à parte das '
      'notas';
  @override
  String get epubSameAsApp => 'Como a app';
  @override
  String get epubFontTitle => 'Tipo de letra';
  @override
  String get epubFontSerif => 'Com serifa';
  @override
  String get epubFontSans => 'Sem serifa';
  @override
  String get epubFontMono => 'Monoespaçado';
  @override
  String get epubTextSizeTitle => 'Tamanho do texto';
  @override
  String get epubScopeThis => 'Este livro';
  @override
  String get epubScopeAll => 'Todos os livros';
  @override
  String get epubScopeThisHint => 'O que alterar aqui só vale para este livro';
  @override
  String get epubScopeAllHint => 'Para os livros sem escolhas próprias';
  @override
  String get epubUseSharedLook => 'Usar os valores de todos os livros';
  @override
  String get epubThemeForAll => 'Este separador vale para todos os livros';
  @override
  String get epubTwoPagesTitle => 'Duas páginas em ecrã largo';
  @override
  String get epubHyphenateTitle => 'Hifenização';
  @override
  String get epubHyphenateMissing => 'Não disponível para a língua deste livro';
  @override
  String get epubIndentTitle => 'Avanço da primeira linha';
  @override
  String get epubWeightTitle => 'Espessura do texto';
  @override
  String get epubWeightOnlyLiterata => 'Só com Literata';
  @override
  String get epubTabText => 'Texto';
  @override
  String get epubTabParagraphs => 'Parágrafos';
  @override
  String get epubTabPage => 'Página';
  @override
  String get epubLetterSpacingTitle => 'Espaço entre letras';
  @override
  String get epubWordSpacingTitle => 'Espaço entre palavras';
  @override
  String get epubLineSpacingTitle => 'Entrelinha';
  @override
  String get epubParagraphSpacingTitle => 'Espaço entre parágrafos';
  @override
  String get epubMarginTitle => 'Margens';
  @override
  String get epubColumnAsNotes => 'Como as notas';
  @override
  String get epubJustifyTitle => 'Texto justificado';
  @override
  String get epubSpacingNone => 'Nenhum';
  @override
  String get epubResetTab => 'Repor este separador';
  @override
  String get epubColumnFull => 'O texto já preenche o ecrã';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% do livro · capítulo $chapter de $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Capítulo ≈ $chapter · Livro ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Mostrar o progresso no livro';
  @override
  String get epubProgressShowTime => 'Mostrar o tempo restante';
  @override
  String get epubProgressShowChapter => 'Mostrar o progresso no capítulo';
  @override
  String get epubMoreTooltip => 'Mais para este livro';

  @override
  String get epubEditAction => 'Editar texto';

  @override
  String get epubEditFromHere => 'Editar a partir daqui';

  @override
  String get epubEditPreviousChapter => 'Capítulo anterior';

  @override
  String get epubEditNextChapter => 'Próximo capítulo';

  @override
  String get epubEditChecking => 'A verificar se este livro pode ser editado…';

  @override
  String get epubEditNeedsLibrary =>
      'Adicione o livro à biblioteca para o editar.';

  @override
  String get epubEditProtected =>
      'Este livro está protegido (DRM): não pode ser editado.';

  @override
  String get epubEditSigned =>
      'Este livro está assinado pela editora: uma alteração quebraria a '
      'assinatura.';

  @override
  String get epubEditUnsupportedZip =>
      'O ficheiro deste livro está construído de uma forma que não pode ser '
      'reescrita com segurança.';

  @override
  String get epubEditNotABook => 'Este ficheiro não é um livro EPUB.';

  @override
  String get epubEditUnreadable =>
      'Não foi possível ler este livro para o verificar.';

  @override
  String epubEditLocked(String reason) => 'Só de leitura: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Este capítulo não pode ser editado: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Sem alterações'
      : count == 1
      ? '1 parágrafo alterado'
      : '$count parágrafos alterados';

  @override
  String get epubEditDraftKept => 'Rascunho guardado neste dispositivo';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 parágrafo por guardar' : '$count parágrafos por guardar';

  @override
  String get epubEditStripMerged =>
      'O livro mudou depois de escrever estas alterações. Foram aplicadas de '
      'novo onde o texto é o mesmo.';

  @override
  String get epubEditContinue => 'Continuar a editar';

  @override
  String get epubEditDiscard => 'Descartar';

  @override
  String get epubEditDiscardTitle => 'Descartar as alterações?';

  @override
  String get epubEditDiscardBody =>
      'As alterações deste livro que não estão guardadas serão perdidas. Isto '
      'não pode ser desfeito.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 dos seus parágrafos não pôde ser colocado no livro alterado'
      : '$count dos seus parágrafos não puderam ser colocados no livro '
            'alterado';

  @override
  String get epubEditShow => 'Mostrar';

  @override
  String get epubEditUnplacedTitle =>
      'Parágrafos que não puderam ser colocados';

  @override
  String get epubEditUnplacedBody =>
      'O livro mudou depois de os escrever. Ficam guardados aqui até os pôr '
      'no sítio certo ou os dispensar.';

  @override
  String get epubEditCopy => 'Copiar';

  @override
  String get epubEditDismiss => 'Dispensar';

  @override
  String get epubEditBookChanged =>
      'O livro mudou no disco desde que foi aberto. Está a ser lido de novo.';

  @override
  String get epubEditLoadFailed =>
      'Não foi possível abrir este capítulo para edição.';

  @override
  String epubEditEditorLabel(String chapter) => 'A editar $chapter';

  @override
  String get epubEditLineBreak => 'Quebra de linha no parágrafo';

  @override
  String get epubEditNewParagraph => 'Novo parágrafo';

  @override
  String get epubEditLeaveTitle => 'Sair com alterações não guardadas?';

  @override
  String get epubEditLeaveBody =>
      'As alterações ainda não estão guardadas no livro. Pode mantê-las como '
      'rascunho neste dispositivo para continuar mais tarde, ou descartá-las: '
      'isto não pode ser desfeito.';

  @override
  String get epubEditLeaveKeep => 'Manter o rascunho e sair';

  @override
  String get epubEditPreviousChange => 'Alteração anterior';

  @override
  String get epubEditNextChange => 'Alteração seguinte';

  @override
  String get epubEditNoChangeToShow =>
      'Nada para mostrar no texto: as alterações que restam são parágrafos que '
      'foram removidos.';

  @override
  String get epubEditReadTooltip =>
      'Voltar à leitura. As alterações ficam como rascunho neste dispositivo.';

  @override
  String get epubEditSaveTooltip =>
      'Reveja as alterações e depois guarde-as no livro';

  @override
  String get epubEditCancelTooltip =>
      'Sair do editor. Se houver alterações, pode escolher o que fazer com '
      'elas.';

  @override
  String get epubReplaceTitle => 'Substituir no livro';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 resultado' : '$hits resultados'} em '
      '${chapters == 1 ? '1 capítulo' : '$chapters capítulos'}';

  @override
  String epubReplaceChosen(int count) =>
      count == 1 ? '1 escolhido' : '$count escolhidos';

  @override
  String get epubReplaceChooseAll => 'Escolher todos os resultados';

  @override
  String get epubReplaceScope =>
      'A pesquisa abrange títulos, parágrafos, itens de lista, citações e '
      'notas de rodapé; não abrange tabelas nem código.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Substituir o escolhido' : 'Substituir os $count escolhidos';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” passa a “$after”';

  @override
  String epubReplaceDone(int count) => 'Substituídos: $count.';

  @override
  String epubReplaceLeft(int count) => 'Não substituídos: $count';

  @override
  String get epubReplaceWhyLocked => 'em texto que não pode ser editado';

  @override
  String get epubReplaceWhyChanged => 'o texto mudou entretanto';

  @override
  String get epubReplaceWhyEmpties => 'não restaria nada do parágrafo';

  @override
  String get epubReplaceWhyLink => 'um link ficaria sem texto';

  @override
  String get epubReplaceWhyUnwritable =>
      'as palavras não podem ser escritas aí';

  @override
  String get epubReplaceWhyUnopened => 'não foi possível abrir o capítulo';

  @override
  String get epubLockBytes => 'o seu texto não pode ser reescrito byte a byte';

  @override
  String get epubLockNotXml => 'o capítulo não está bem formado';

  @override
  String get epubLockNoBody => 'o capítulo não tem corpo';

  @override
  String get epubLockNotTraced =>
      'não foi possível encontrar o seu lugar no livro';

  @override
  String get epubLockSeveralElements =>
      'é composto por vários elementos do livro';

  @override
  String get epubLockMergedCells => 'uma tabela com células unidas';

  @override
  String get epubLockNestedTable => 'uma tabela dentro de uma tabela';

  @override
  String get epubLockUnevenRows =>
      'uma tabela cujas linhas têm números diferentes de células';

  @override
  String get epubLockSvg => 'um desenho vetorial';

  @override
  String get epubLockFormula => 'uma fórmula';

  @override
  String get epubLockForeign =>
      'contém um elemento que o texto não pode manter';

  @override
  String get epubLockMissingPicture => 'uma imagem que o livro não tem';

  @override
  String get epubLockCode => 'código';

  @override
  String get epubLockTerm => 'um termo de uma lista de definições';

  @override
  String get epubLockCallout => 'uma caixa de destaque ou um diagrama';

  @override
  String get epubLockTextAfterList => 'palavras depois de uma lista aninhada';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'um bloco HTML';

  @override
  String get epubLockLinkDefinition => 'uma definição de link';

  @override
  String get epubLockColumns => 'colunas';

  @override
  String get epubLockAppBlock => 'um bloco que um livro não pode conter';

  @override
  String get epubLockContents => 'o índice do livro';

  @override
  String epubFailNotStorable(String what) =>
      'Um livro não pode guardar isto: $what.';

  @override
  String get epubFailNoteAdded =>
      'Não é possível adicionar uma nota de rodapé: as notas de rodapé de um '
      'capítulo são as do livro.';

  @override
  String get epubFailNoteStillCited =>
      'O texto de uma nota de rodapé foi retirado enquanto o capítulo ainda a '
      'cita.';

  @override
  String get epubFailDanglingNote =>
      'Há uma referência a uma nota de rodapé que não existe.';

  @override
  String get epubFailTableColumns =>
      'As colunas de uma tabela não podem ser adicionadas nem retiradas.';

  @override
  String get epubFailTableAlignment =>
      'As colunas de uma tabela não podem receber um alinhamento.';

  @override
  String get epubFailTaskBox =>
      'Não é possível adicionar nem retirar uma caixa de seleção de um item '
      'de lista.';

  @override
  String get epubFailKindChange =>
      'Um bloco não pode ser transformado neste tipo de bloco.';

  @override
  String get epubFailNoPlace => 'Não há lugar no capítulo para este bloco.';

  @override
  String get epubFailFormatting =>
      'A formatação deste parágrafo não pode ser alterada.';

  @override
  String get epubFailRunsMerge =>
      'Retirá-lo faria o texto de ambos os lados fundir-se num só parágrafo.';

  @override
  String get epubFailItemShape =>
      'Um item de lista ou uma nota de rodapé só pode conter um bloco.';

  @override
  String get epubFailEmptyChapter => 'O capítulo ficaria sem texto.';

  @override
  String get epubFailUnreadable =>
      'Não foi possível ler com segurança um bloco do livro.';

  @override
  String get epubFailMismatch =>
      'O capítulo não seria lido de volta tal como foi escrito.';

  @override
  String get epubFailMalformed => 'O capítulo não ficaria bem formado.';

  @override
  String get epubEditElsewhere => 'Este livro está a ser editado noutro local.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 parágrafo alterado em “$book”'
      : '$count parágrafos alterados em “$book”';

  @override
  String get epubReviewWorking => 'A ler as suas alterações…';

  @override
  String get epubReviewKindChanged => 'Alterado';

  @override
  String get epubReviewKindReformatted => 'Formatação alterada';

  @override
  String get epubReviewKindAdded => 'Adicionado';

  @override
  String get epubReviewKindRemoved => 'Removido';

  @override
  String get epubReviewKindMoved => 'Movido';

  @override
  String get epubReviewBefore => 'Antes';

  @override
  String get epubReviewAfter => 'Depois';

  @override
  String get epubReviewUndo => 'Desfazer esta alteração';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 marca nas suas notas é atualizada'
      : '$count marcas nas suas notas são atualizadas';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 marca fica na sua nota, sem lugar no livro'
      : '$count marcas ficam nas suas notas, sem lugar no livro';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 destaque acompanha o texto'
      : '$count destaques acompanham o texto';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 anotação acompanha o texto'
      : '$count anotações acompanham o texto';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 marcador acompanha o texto'
      : '$count marcadores acompanham o texto';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 link para este livro é atualizado'
      : '$count links para este livro são atualizados';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 passagem já não tem lugar no livro. O seu destaque fica na nota.'
      : '$count passagens já não têm lugar no livro. Os seus destaques ficam '
            'nas notas.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citação que alterou nas suas notas fica como está.'
      : '$count citações que alterou nas suas notas ficam como estão.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 nota não pôde ser lida. Tenta-se de novo ao guardar.'
      : '$count notas não puderam ser lidas. Tenta-se de novo ao guardar.';

  @override
  String get epubReviewTrash =>
      'O livro tal como era vai para a lixeira, de onde o pode restaurar.';

  @override
  String epubReviewSyncSize(String size) =>
      'A sincronização vai enviar o ficheiro inteiro outra vez ($size).';

  @override
  String get epubReviewNoTrash =>
      'A lixeira está desativada: não há maneira de voltar ao livro tal como '
      'era.';

  @override
  String get epubReviewNoTrashConfirm => 'Guardar sem volta atrás';

  @override
  String get epubReviewCannot => 'Este parágrafo não pode ser escrito';

  @override
  String get epubReviewGoTo => 'Ir para o parágrafo';

  @override
  String get epubReviewSave => 'Guardar no livro';

  @override
  String get epubReviewDiscardAll => 'Descartar tudo';

  @override
  String get epubReviewKeepWriting => 'Continuar a escrever';

  @override
  String get epubCoverMenu => 'Definir capa…';

  @override
  String get epubCoverTitle => 'Definir capa';

  @override
  String get epubCoverCurrent => 'Capa atual';

  @override
  String get epubCoverNew => 'Nova capa';

  @override
  String get epubCoverChoose => 'Escolher uma imagem…';

  @override
  String get epubCoverFromLibrary => 'Da biblioteca…';

  @override
  String get epubCoverPaste => 'Colar uma imagem';

  @override
  String get epubCoverLink => 'Endereço de uma imagem';

  @override
  String get epubCoverClipboardEmpty =>
      'Não há nenhuma imagem na área de transferência.';

  @override
  String get epubCoverNotAPicture =>
      'Isto não é uma imagem que o Niman consiga ler.';

  @override
  String get epubCoverTooLarge => 'Esta imagem é demasiado grande.';

  @override
  String get epubRewriteUnsaved =>
      'Este livro está a ser editado ou tem alterações não guardadas. '
      'Guarde-as ou descarte-as e depois tente novamente.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Entretanto, o livro mudou no disco e nada foi escrito. Tente de novo.';

  @override
  String get epubCoverSet => 'Capa definida.';

  @override
  String get epubCoverSetTrash =>
      'Capa definida. O livro tal como era está na lixeira.';

  @override
  String get epubDetailsMenu => 'Editar detalhes…';

  @override
  String get epubDetailsTitle => 'Editar detalhes';

  @override
  String get epubDetailsTitleMissing => 'Um livro precisa de um título.';

  @override
  String get epubDetailsAddAuthor => 'Adicionar autor';

  @override
  String get epubDetailsSortedAs => 'Ordenado como';

  @override
  String get epubDetailsNumber => 'Número';

  @override
  String get epubDetailsNumberWrong =>
      'Escreva um número, por exemplo 3 ou 2.5.';

  @override
  String get epubDetailsYear => 'Ano';

  @override
  String get epubDetailsYearWrong =>
      'Escreva o ano em algarismos, por exemplo 1923.';

  @override
  String get epubDetailsPublisher => 'Editora';

  @override
  String get epubDetailsLanguageWrong =>
      'Escreva um código de idioma, por exemplo pt, en ou pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identificador: $id';

  @override
  String get epubDetailsSubjects => 'Assuntos';

  @override
  String get epubDetailsAddSubject => 'Adicionar um assunto';

  @override
  String get epubDetailsDescriptionNote =>
      'Esta descrição tem formatação, que se perde se a alterar.';

  @override
  String get epubDetailsSavedTrash =>
      'Guardado no livro. O livro tal como era está na lixeira.';

  @override
  String get epubContentsDamaged =>
      'O índice deste livro está num ficheiro com erros e não pode ser '
      'editado.';

  @override
  String get epubContentsEdit => 'Editar o índice';

  @override
  String get epubContentsNone => 'Este livro não tem índice.';

  @override
  String get epubContentsAddHere => 'Adicionar uma entrada aqui';

  @override
  String get epubContentsFind => 'Encontrar os títulos no texto';

  @override
  String get epubContentsNoHeadings =>
      'O texto não tem títulos que não estejam já no índice.';

  @override
  String get epubContentsNote =>
      'Retirar uma entrada não retira o capítulo: o texto, os destaques e as '
      'ligações ficam onde estão.';

  @override
  String get epubContentsNotShown =>
      'Não aparece na leitura: não tem título ou não abre nada.';

  @override
  String get epubContentsFromText => 'Do texto';

  @override
  String get epubContentsDiffers =>
      'Este livro tem dois índices, para leitores novos e para antigos, e '
      'não dizem o mesmo. Depois de guardados, sim.';

  @override
  String get epubContentsOnlyStart =>
      'Neste capítulo não se pode marcar nada, por isso a entrada abre no '
      'seu início.';

  @override
  String get epubContentsEmpty =>
      'Um índice precisa de pelo menos uma entrada.';

  @override
  String epubContentsLevel(int level) => 'Nível $level';

  @override
  String get shelfDescriptionMore => 'Mostrar mais';

  @override
  String get shelfDescriptionLess => 'Mostrar menos';

  @override
  String get epubReviewUnplacedNote => 'Não colocado: fica no seu rascunho';

  @override
  String get epubReviewEmpty => 'Não há nada para guardar.';

  @override
  String get epubReviewBroken => 'Não foi possível rever as alterações.';

  @override
  String get epubReviewBrokenChanged =>
      'O livro mudou no disco. Volte ao editor: o livro será lido de novo.';

  @override
  String get epubSaving => 'A guardar…';

  @override
  String get epubSaved => 'Guardado no livro.';

  @override
  String get epubSaveChanged =>
      'O livro mudou no disco enquanto escrevia. As suas alterações foram '
      'aplicadas ao novo texto: reveja-as e guarde de novo.';

  @override
  String get epubSaveUnverified =>
      'O livro novo não coincidia com o antigo, por isso nada foi alterado.';

  @override
  String get epubSaveRefused =>
      'Este livro já não pode ser editado, por isso nada foi alterado.';

  @override
  String get epubSaveUnwritable =>
      'Não foi possível escrever o livro: não há espaço ou permissão. Nada '
      'foi alterado.';

  @override
  String get epubSaveStale =>
      'O texto mudou enquanto as alterações eram verificadas. Reveja-as e '
      'guarde de novo.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'O livro está guardado, mas 1 nota não pôde ser atualizada.'
      : 'O livro está guardado, mas $count notas não puderam ser atualizadas.';

  @override
  String get epubSaveTryAgain => 'Tentar de novo';

  @override
  String get epubSaveUnexpected =>
      'Não foi possível guardar o livro. Nada foi alterado; os detalhes estão '
      'no registo.';

  @override
  String get epubShowControlsHint => 'Mostrar os controles';
  @override
  String get epubStatusClockTitle => 'Hora em ecrã inteiro';
  @override
  String get epubStatusBatteryTitle => 'Bateria em ecrã inteiro';
  @override
  String get epubStatusSubtitle => 'Ao ler um livro em ecrã inteiro';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Ler em voz alta';
  @override
  String get readAloudFromHere => 'Ler em voz alta a partir daqui';
  @override
  String get readAloudStop => 'Parar a leitura';
  @override
  String get readAloudPrevious => 'Parágrafo anterior';
  @override
  String get readAloudNext => 'Próximo parágrafo';
  @override
  String get readAloudPause => 'Pausar';
  @override
  String get readAloudResume => 'Retomar';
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
  String get readAloudDefault => 'Voz padrão';
  @override
  String get readAloudLanguage => 'Idioma';
  @override
  String get readAloudFromBook => 'do livro';
  @override
  String get readAloudOnDevice => 'no dispositivo';
  @override
  String get readAloudNeedsNetwork => 'precisa da rede';
  @override
  String readAloudListen(String voice) => 'Ouvir $voice';
  @override
  String get readAloudSettings => 'Configurações de texto para fala';
  @override
  String get readAloudBackToVoice => 'Voltar à voz';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · parágrafo $paragraph de $paragraphs';
  @override
  String get readAloudPaused => 'Em pausa';
  @override
  String get readAloudDeviceVoice => 'voz do dispositivo';
  @override
  String readAloudNoVoiceTitle(String language) => 'Nenhuma voz em $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Este livro está em $language, mas o dispositivo não tem uma voz para '
      'esse idioma. Você pode instalar uma nas configurações de texto para '
      'fala do sistema ou lê-lo com a voz padrão.';
  @override
  String get readAloudUseDefault => 'Usar a voz padrão';
  @override
  String get readAloudInstallVoice => 'Instalar uma voz';
  @override
  String get readAloudSample => 'É assim que esta voz lê.';
  @override
  String get readAloudChannel => 'Leitura em voz alta';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formato do link';
  @override
  String get linkTypeSubtitle => 'O que o botão de link do editor insere';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Atualizar os links ao renomear ou mover';
  @override
  String get linkUpdateSubtitle =>
      'O que acontece com os links que apontam para uma nota ou pasta '
      'renomeada ou movida';
  @override
  String get linkUpdateAutomatic => 'Automaticamente';
  @override
  String get linkUpdateAsk => 'Perguntar sempre';
  @override
  String get linkUpdateNever => 'Nunca';
  @override
  String get linkUpdateAskTitle => 'Atualizar os links?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notas que apontam para o que foi movido: $notes. Atualizar os links '
      'delas?';
  @override
  String get linkUpdateConfirm => 'Atualizar';
  @override
  String get linkUpdateKeep => 'Deixar como estão';
  @override
  String get newItemLocationTitle => 'As novas notas e pastas vão para';
  @override
  String get newItemLocationRoot => 'Raiz da biblioteca';
  @override
  String get newItemLocationOpenNote => 'Pasta da nota aberta';
  @override
  String get indentWidthTitle => 'Largura da indentação';
  @override
  String get indentWidthSubtitle =>
      'Espaços adicionados por nível de indentação no editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Idioma';
  @override
  String get languageSubtitle => 'O idioma dos próprios textos do app';
  @override
  String get languageSystem => 'Sistema';
  @override
  String get weekStartTitle => 'Primeiro dia da semana';
  @override
  String get weekStartSubtitle =>
      'Onde os calendários começam a semana. O do sistema por omissão; um dia '
      'escolhido aqui vale em todos os dispositivos da biblioteca.';
  @override
  String get weekStartSystem => 'Sistema';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Adicionar um item';
  @override
  String get listAddTooltip => 'Adicionar um item';
  @override
  String get listEmpty => 'Ainda não há itens';
  @override
  String get listDragHandleLabel => 'Reordenar o item';
  @override
  String get shoppingListName => 'Lista de compras';
  @override
  String get checklistName => 'Lista de verificação';
  @override
  String get shoppingQuantityLabel => 'Quantidade';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Ainda não há gravações';
  @override
  String get audioRecord => 'Gravar';
  @override
  String get audioStop => 'Parar';
  @override
  String get audioPlay => 'Reproduzir';
  @override
  String get audioDelete => 'Excluir gravação';
  @override
  String get audioImport => 'Importar um arquivo de áudio';
  @override
  String get audioRecording => 'Gravando…';
  @override
  String get audioPermissionDenied =>
      'Permissão do microfone negada — ela é necessária para gravar.';
  @override
  String get newAudioNoteTitle => 'Nova nota de voz';
  @override
  String get newAudioNoteDefault => 'Minha gravação';
  @override
  String get showAudioTooltip => 'Mostrar gravações';
  @override
  String get audioMessageHint => 'Escreva uma nota…';
  @override
  String get audioSend => 'Enviar';
  @override
  String get audioRename => 'Renomear gravação';
  @override
  String get audioDescriptionHint => 'Descreva esta gravação…';
  @override
  String get audioEditDescription => 'Editar descrição';
  @override
  String get audioCopyDescription => 'Copiar descrição';
  @override
  String get audioDescriptionCopied => 'Descrição copiada';
  @override
  String get audioDeleteNote => 'Excluir nota';
  @override
  String get audioEditNote => 'Editar nota';
  @override
  String get audioPause => 'Pausar';
  @override
  String get audioSpeed => 'Velocidade de reprodução';
  @override
  String get audioEditTitle => 'Editar título';
  @override
  String get audioTitleHint => 'Título desta gravação…';
  @override
  String audioUntitled(int n) => 'Gravação $n';
  @override
  String get audioMoreActions => 'Mais ações';
  @override
  String get audioDiscardRecording => 'Descartar gravação';
  @override
  String get audioPauseRecording => 'Pausar gravação';
  @override
  String get audioResumeRecording => 'Retomar gravação';
  @override
  String get audioRecordingPaused => 'Em pausa';
  @override
  String get audioSavingRecording => 'Salvando…';

  @override
  String get audioSlideUpToLock => 'Deslize para cima para bloquear';
  @override
  String get audioPlayFailed => 'Não foi possível reproduzir o áudio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Nota rápida';
  @override
  String get trayOpen => 'Abrir o Niman';
  @override
  String get trayQuit => 'Sair';
  @override
  String get closeToTrayTitle => 'Fechar para a área de notificação';
  @override
  String get closeToTraySubtitle =>
      'O × da janela esconde o Niman e deixa-o a correr, para os lembretes '
      'continuarem a chegar. Sai-se pelo menu do ícone.';
  @override
  String get shortcutNewTodo => 'Nova tarefa';
  @override
  String get shortcutNewNote => 'Nova nota';
  @override
  String get shortcutNewList => 'Nova lista';
  @override
  String get shortcutNewAudio => 'Nova nota de voz';
  @override
  String get shortcutToggleSidebar => 'Mostrar ou ocultar a árvore de arquivos';
  @override
  String get shortcutCloseTab => 'Fechar a nota atual';
  @override
  String get shortcutReopenTab => 'Reabrir o separador fechado';
  @override
  String get shortcutNextTab => 'Nota aberta seguinte';
  @override
  String get shortcutPreviousTab => 'Nota aberta anterior';
  @override
  String get shortcutNoteBack => 'Voltar';
  @override
  String get shortcutNoteForward => 'Avançar';
  @override
  String get shortcutEditorSection => 'No editor';
  @override
  String get shortcutFormatSection => 'Formatação';
  @override
  String get shortcutCursorSection => 'Cursor e seleção';
  @override
  String get cursorWordLeft => 'Palavra à esquerda';
  @override
  String get cursorWordRight => 'Palavra à direita';
  @override
  String get cursorRowStart => 'Início da linha exibida';
  @override
  String get cursorRowEnd => 'Fim da linha exibida';
  @override
  String get cursorLineStart => 'Início da linha';
  @override
  String get cursorLineEnd => 'Fim da linha';
  @override
  String get cursorNoteStart => 'Início da nota';
  @override
  String get cursorNoteEnd => 'Fim da nota';
  @override
  String get cursorParagraphUp => 'Parágrafo anterior';
  @override
  String get cursorParagraphDown => 'Próximo parágrafo';
  @override
  String get cursorPageUp => 'Página acima';
  @override
  String get cursorPageDown => 'Página abaixo';
  @override
  String get cursorDeleteWordBefore => 'Apagar a palavra anterior';
  @override
  String get cursorDeleteWordAfter => 'Apagar a palavra seguinte';
  @override
  String get cursorDeleteToLineStart => 'Apagar até o início da linha';
  @override
  String get cursorDeleteToLineEnd => 'Apagar até o fim da linha';
  @override
  String cursorSelect(String what) => 'Selecionar: $what';
  @override
  String get shortcutFind => 'Localizar';
  @override
  String get shortcutReplace => 'Localizar e substituir';
  @override
  String get shortcutSavingNote =>
      'As edições são salvas automaticamente: não há atalho para salvar.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'A carregar…';
  @override
  String get noteStatusSaving => 'A guardar…';
  @override
  String get noteStatusUnsaved => 'Não guardado';
  @override
  String get noteStatusSaved => 'Guardado';
  @override
  String get noteStatusError => 'Erro';
  @override
  String get noteStatusSaveFailed => 'Não salva · tentar novamente';
  @override
  String get noteSaveFailedSnack =>
      'Não foi possível salvar a nota. O Niman tentará novamente.';
  @override
  String get noteStatusGone => 'Não está no disco · guardar de novo';
  @override
  String get noteGoneSnack =>
      'Esta nota já não está no disco. O texto fica guardado aqui: '
      'toque no estado para a guardar de novo.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Não foi possível guardar "$name". O texto fica guardado na '
      'memória.';
  @override
  String get noteChangedOnDisk =>
      'Outro programa alterou esta nota. Essa versão foi guardada no '
      'histórico.';
  @override
  String get noteNotText =>
      'Este ficheiro não é uma nota de texto, por isso '
      'o Niman não o pode mostrar aqui.';
  @override
  String get noteReadAsWindows1252 =>
      'Este ficheiro não está em UTF-8, por isso foi lido como Windows-1252. '
      'Ao guardar, será escrito em UTF-8.';
  @override
  String get noteLoadFailed => 'Não foi possível abrir esta nota.';
  @override
  String get noteLoadMissing => 'O arquivo desta nota não está mais no disco.';
  @override
  String get noteLoadDenied => 'O Niman não tem permissão para ler esta nota.';
  @override
  String get noteLoadLocked =>
      'Outro programa está usando esta nota. Tente novamente em instantes.';
  @override
  String wordCount(int count) => count == 1 ? '1 palavra' : '$count palavras';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Meta de palavras: $count / $goal';
  @override
  String get outlineTooltip => 'Estrutura';
  @override
  String get outlineNoHeadings => 'Sem títulos';
  @override
  String get outlineNoTitle => '(sem título)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Negrito';
  @override
  String get toolbarItalic => 'Itálico';
  @override
  String get toolbarStrikethrough => 'Riscado';

  @override
  String get toolbarHighlight => 'Realce';
  @override
  String get toolbarSuperscript => 'Sobrescrito';
  @override
  String get toolbarUnderline => 'Sublinhado';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Bloco de código';
  @override
  String get toolbarImage => 'Inserir imagem';
  @override
  String get toolbarTable => 'Tabela';

  @override
  String get toolbarColumns => 'Colunas';

  @override
  String get columnsLeft => 'Coluna esquerda';

  @override
  String get columnsRight => 'Coluna direita';
  @override
  String get tableRow => 'Linha';
  @override
  String get tableColumn => 'Coluna';
  @override
  String get tableAddRowAbove => 'Inserir linha acima';
  @override
  String get tableAddRowBelow => 'Inserir linha abaixo';
  @override
  String get tableMoveRowUp => 'Mover linha para cima';
  @override
  String get tableMoveRowDown => 'Mover linha para baixo';
  @override
  String get tableDuplicateRow => 'Duplicar linha';
  @override
  String get tableDeleteRow => 'Eliminar linha';
  @override
  String get tableAddColumnLeft => 'Inserir coluna à esquerda';
  @override
  String get tableAddColumnRight => 'Inserir coluna à direita';
  @override
  String get tableMoveColumnLeft => 'Mover coluna para a esquerda';
  @override
  String get tableMoveColumnRight => 'Mover coluna para a direita';
  @override
  String get tableAlignLeft => 'Alinhar à esquerda';
  @override
  String get tableAlignCenter => 'Centrar';
  @override
  String get tableAlignRight => 'Alinhar à direita';
  @override
  String get tableDuplicateColumn => 'Duplicar coluna';
  @override
  String get tableDeleteColumn => 'Eliminar coluna';
  @override
  String get tableSortAscending => 'Ordenar pela coluna (A → Z)';
  @override
  String get tableSortDescending => 'Ordenar pela coluna (Z → A)';
  @override
  String get tableAddRow => 'Adicionar linha';
  @override
  String get tableAddColumn => 'Adicionar coluna';
  @override
  String get cheatsheetTitle => 'Guia rápido de Markdown';
  @override
  String get cheatsheetCopy => 'Copiar';
  @override
  String get cheatsheetCopied => 'Copiado';
  @override
  String get copyCode => 'Copiar código';
  @override
  String get codeCopied => 'Código copiado';
  @override
  String get cheatsheetInsert => 'Inserir na nota';
  @override
  String get cheatHeadings => 'Títulos';
  @override
  String get cheatEmphasis => 'Negrito, itálico, riscado';
  @override
  String get cheatHtmlFormats => 'Sublinhado, sobrescrito, subscrito';
  @override
  String get cheatLists => 'Listas';
  @override
  String get cheatChecklists => 'Listas de verificação';
  @override
  String get cheatQuotes => 'Citações';

  @override
  String get cheatCallouts => 'Destaques';
  @override
  String get cheatLinks => 'Ligações';
  @override
  String get cheatWikilinks => 'Ligações para notas';
  @override
  String get cheatEmbeds => 'Imagens e incorporações';
  @override
  String get cheatTags => 'Etiquetas';
  @override
  String get cheatInlineCode => 'Código numa frase';
  @override
  String get cheatCodeBlocks => 'Blocos de código';
  @override
  String get cheatMath => 'Matemática';
  @override
  String get cheatTables => 'Tabelas';

  @override
  String get cheatColumns => 'Colunas';
  @override
  String get cheatFootnotes => 'Notas de rodapé';
  @override
  String get cheatRule => 'Linha horizontal';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadados EPUB';
  @override
  String get cheatTemplates => 'Marcadores de modelos';
  @override
  String get menuAddLink => 'Adicionar ligação';
  @override
  String get menuAddExternalLink => 'Adicionar ligação externa';
  @override
  String get menuOpenLink => 'Abrir ligação';
  @override
  String get menuCopyLink => 'Copiar ligação';
  @override
  String get menuFormat => 'Formato';
  @override
  String get menuParagraph => 'Parágrafo';
  @override
  String get menuInsert => 'Inserir';
  @override
  String get menuBody => 'Texto normal';
  @override
  String get formatSubscript => 'Subscrito';
  @override
  String get formatInlineCode => 'Código';
  @override
  String get insertFootnote => 'Nota de rodapé';
  @override
  String get insertCallout => 'Caixa de destaque';
  @override
  String get insertRule => 'Linha horizontal';
  @override
  String get insertCodeBlock => 'Bloco de código';
  @override
  String get insertMathBlock => 'Bloco matemático';
  @override
  String get menuHeadingWord => 'Título';
  @override
  String get toolbarHeading => 'Título';
  @override
  String get toolbarList => 'Lista';
  @override
  String get toolbarOrderedList => 'Lista numerada';
  @override
  String get toolbarChecklist => 'Lista de verificação';
  @override
  String get toolbarQuote => 'Citação';
  @override
  String get toolbarIndent => 'Aumentar indentação';
  @override
  String get toolbarOutdent => 'Diminuir indentação';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Ferramentas';
  @override
  String get formatPanelOpen => 'Painel de formatação';
  @override
  String get toolbarInlineMath => 'Fórmula em linha';
  @override
  String get toolbarEmbedNote => 'Incorporar uma nota';
  @override
  String get formatPanelBack => 'Voltar ao teclado';
  @override
  String get formatPanelBody => 'Texto';
  @override
  String get formatPanelImage => 'Imagem';
  @override
  String get formatPanelNoImage =>
      'Fora de uma biblioteca não há para onde copiar a imagem';
  @override
  String get editorToolsTitle => 'Ferramentas do editor';
  @override
  String get toolCountListTitle => 'Contar uma lista';
  @override
  String get toolCountListSubtitle =>
      'Soma o que as linhas enumeram, como lista de verificação';
  @override
  String get toolCountListNeedsList =>
      'Esta nota não tem nenhuma lista para contar';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Ler cada linha como';
  @override
  String get tallyCutDash => 'Nome - valores';
  @override
  String get tallyCutColon => 'Nome: valores';
  @override
  String get tallyCutCommas => 'Valores separados por vírgulas';
  @override
  String get tallyCutWhole => 'A linha inteira, como um único valor';
  @override
  String get tallySortLabel => 'Ordem';
  @override
  String get tallySortCount => 'Mais frequentes primeiro';
  @override
  String get tallySortAlphabetical => 'Alfabética';
  @override
  String get tallySortFirstSeen => 'Conforme a lista';
  @override
  String get tallyInsert => 'Inserir';
  @override
  String get tallyUpdate => 'Atualizar';
  @override
  String get tallyNothingToCount => 'Aqui não há nada para contar';
  @override
  String get headingDialogTitle => 'Nível do título';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Barra de ferramentas do editor';
  @override
  String get toolbarSettingsHint =>
      'Arraste para reordenar; o olho mostra ou oculta um botão.';
  @override
  String get toolbarShowButton => 'Mostrar';
  @override
  String get toolbarHideButton => 'Ocultar';
  @override
  String get toolbarResetOrder => 'Restaurar os padrões';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Mostrar pré-visualização';
  @override
  String get showEditorTooltip => 'Mostrar editor';
  @override
  String get noteModeEdit => 'Editar';
  @override
  String get noteModeRead => 'Ler';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Procurar nas notas';
  @override
  String get searchModeWords => 'Palavras';
  @override
  String get searchModeContains => 'Contém';
  @override
  String get searchEmptyHint =>
      'Digite para pesquisar na biblioteca. Adicione filtros como #tag, '
      'in:pasta ou status:draft; o botão ? mostra a sintaxe';
  @override
  String get searchTooShortHint => 'Digite pelo menos 2 caracteres';
  @override
  String get searchBooksTitle => 'Pesquisar dentro de PDFs e livros';
  @override
  String get searchBooksSubtitle =>
      'Lê em segundo plano o texto dos PDFs e EPUBs da biblioteca '
      'para que a pesquisa o encontre. Demora de minutos a horas, e '
      'as palavras ficam num ficheiro apenas neste dispositivo.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Livros lidos: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Ilegíveis: $count';
  @override
  String get searchBooksNone => 'Nenhum PDF ou EPUB na biblioteca';
  @override
  String get searchNoMatches => 'Nenhum resultado';
  @override
  String get searchLoadMore => 'Mostrar mais';
  @override
  String get searchFiltersTooltip => 'Filtros';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Pasta';
  @override
  String get searchFilterModifiedSince => 'Modificada desde';
  @override
  String get searchFilterModifiedBefore => 'Modificada antes de';
  @override
  String get searchFilterCreatedSince => 'Criada desde';
  @override
  String get searchFilterCreatedBefore => 'Criada antes de';
  @override
  String get searchFilterHasLinks => 'Tem links';
  @override
  String get searchFilterHasTasks => 'Tem tarefas por fazer';
  @override
  String get searchFilterType => 'Tipo de nota';
  @override
  String get searchFilterLinksTo => 'Liga a';
  @override
  String get searchOrderRelevance => 'Relevância';
  @override
  String get searchHelpTitle => 'Sintaxe de pesquisa';
  @override
  String get searchHelpWords =>
      'As duas palavras; a última também como início de palavra';
  @override
  String get searchHelpPhrase => 'A frase exata';
  @override
  String get searchHelpNot => 'Sem a palavra';
  @override
  String get searchHelpOr => 'Uma ou outra (OR em maiúsculas)';
  @override
  String get searchHelpTag => 'Tem a tag';
  @override
  String get searchHelpField =>
      'Campo do frontmatter (status = draft também serve)';
  @override
  String get searchHelpFolder => 'Dentro da pasta';
  @override
  String get searchHelpDates =>
      'Modificada ou criada: um ano, um mês ou um dia, com > < >= <=';
  @override
  String get searchHelpCompare =>
      'notas pelo número ou pela data de uma propriedade, também 18..30';
  @override
  String get searchHelpSort =>
      'pela ordem de uma propriedade; com o menos, os maiores primeiro';
  @override
  String get searchHelpLinks => 'Tem um link para outra nota';
  @override
  String get searchHelpType => 'Notas desse tipo';
  @override
  String get searchHelpLinksTo => 'Notas que ligam à nota';
  @override
  String get searchHelpNotes =>
      'OR une duas palavras ou dois filtros; entre uma palavra e um filtro é '
      'só a palavra OR.';
  @override
  String get searchInFolderAction => 'Pesquisar nesta pasta';
  @override
  String get searchRecentTitle => 'Pesquisas recentes';
  @override
  String get searchSavedTitle => 'Pesquisas guardadas';
  @override
  String get searchRemoveRecent => 'Remover das pesquisas recentes';
  @override
  String get searchSaveQuery => 'Guardar esta pesquisa';
  @override
  String get searchUnsaveQuery => 'Remover das pesquisas guardadas';
  @override
  String get searchSavedMoveToTop => 'Mover para o topo';
  @override
  String get searchStop => 'Parar';
  @override
  String searchScanning(int scanned, int total) =>
      'A pesquisar… $scanned de $total notas';
  @override
  String searchShowingFirst(int shown, int total) =>
      'A mostrar os primeiros $shown de $total';
  @override
  String searchTasksAndEvents(int count) => 'Tarefas e eventos · $count';
  @override
  String searchInBooks(int count) => 'Em livros · $count';
  @override
  String searchBookPage(String page) => 'Página $page';
  @override
  String searchNotes(int count) => 'Notas · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 ocorrência' : '$count ocorrências';
  @override
  String searchMatchesAtLeast(int count) => '$count+ ocorrências';
  @override
  String get searchMatchesFurther => 'Ocorrências mais adiante';
  @override
  String get searchLookingInIndex => 'A procurar nas palavras do índice…';
  @override
  String get searchInsideWords =>
      'Nenhuma palavra inteira encontrada — a mostrar '
      'correspondências dentro de palavras';
  @override
  String get searchNoWholeWords => 'Nenhuma palavra inteira encontrada';
  @override
  String get searchInsideWordsScan =>
      'Procurar dentro de palavras (lê todas as notas)';
  @override
  String searchDidYouMean(String text) => 'Quis dizer $text?';
  @override
  String searchGoal(String scope) => 'Objetivo $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Substituir…';
  @override
  String get replaceInNoteAction => 'Substituir nesta nota…';
  @override
  String get replaceInThisNote => 'Substituir nesta nota';
  @override
  String get replaceWithLabel => 'Substituir por';
  @override
  String get replaceCaseSensitive => 'Diferenciar maiúsculas';
  @override
  String get replaceWholeWordsHint =>
      'somente correspondências exatas de palavras inteiras são '
      'substituídas';
  @override
  String get replaceConfirm => 'Substituir';
  @override
  String get replaceCancel => 'Fechar';
  @override
  String get replaceUnavailable => 'A substituição não está disponível agora';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'cada ocorrência do texto é substituída, também dentro de palavras';
  @override
  String get replaceRegexHint =>
      r'a expressão é lida linha a linha; $1 insere um grupo';
  @override
  String replaceRegexInvalid(String message) => 'Expressão inválida: $message';

  @override
  String get replaceRegexEmpty =>
      'A expressão pode não corresponder a nenhum texto e substituiria em '
      'todo lugar: faça-a corresponder a algum texto';
  @override
  String replaceScopeCapped(int count) =>
      'nas primeiras $count notas encontradas: a prévia para aí, a '
      'substituição alcança todas as notas';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Localizar na nota';
  @override
  String get editorFindHint => 'Localizar';
  @override
  String get editorReplaceHint => 'Substituir';
  @override
  String get editorFindCaseTooltip => 'Diferenciar maiúsculas';
  @override
  String get editorFindWholeWordTooltip => 'Palavra inteira';
  @override
  String get editorFindRegexTooltip => 'Expressão regular';
  @override
  String get editorFindInSelectionTooltip => 'Na seleção';
  @override
  String get editorFindPreserveCaseTooltip => 'Preservar maiúsculas';
  @override
  String get editorFindInvalidPattern => 'Padrão inválido';
  @override
  String get editorFindPreviousTooltip => 'Correspondência anterior';
  @override
  String get editorFindNextTooltip => 'Próxima correspondência';
  @override
  String get editorFindCloseTooltip => 'Fechar a busca';
  @override
  String get readerFindListTooltip => 'Todas as correspondências';
  @override
  String get readerContentsFilter => 'Filtrar títulos';
  @override
  String get editorFindReplaceModeTooltip => 'Modo substituição';
  @override
  String get editorReplaceOneTooltip => 'Substituir esta';
  @override
  String get editorReplaceAllTooltip => 'Substituir todas';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tags';
  @override
  String get tagsTitle => 'Tags';
  @override
  String get tagsEmpty =>
      'Ainda não há tags — adicione um #tag ou tags no frontmatter';
  @override
  String get tagsBackTooltip => 'Voltar à busca';
  @override
  String get tagsNotesEmpty => 'Nenhuma nota com esta tag';
  @override
  String tagsNotesCapped(int limit) =>
      'Somente as primeiras $limit estão listadas — busque a tag para '
      'restringir';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Renomear tag';
  @override
  String get tagRenameField => 'Novo nome';
  @override
  String tagRenameCount(int notes) => '$notes nota(s) serão reescritas';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag já existe: as duas tags serão mescladas';
  @override
  String get tagRenameMergeAction => 'Mesclar';
  @override
  String get tagRenameInvalid =>
      'Uma tag é feita de letras, dígitos, _ e -, com / entre as partes';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Renomeada para #$tag em $notes nota(s)';
  @override
  String tagRenameFailed(int failed) => ' ($failed não puderam ser gravadas)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'O título "$from" agora é "$to": atualizar os links em $notes nota(s)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings títulos foram renomeados: atualizar os links em $notes '
      'nota(s)?';
  @override
  String get headingLinksUpdate => 'Atualizar links';
  @override
  String headingLinksDone(int notes) => 'Links atualizados em $notes nota(s)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Menções sem link';
  @override
  String get unlinkedMentionsEmpty => 'Nenhuma outra nota cita esta sem linkar';
  @override
  String get unlinkedMentionsLink => 'Linkar';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Link não encontrado';
  @override
  String get headingNotFoundTitle => 'Título não encontrado';
  @override
  String get blockNotFoundTitle => 'Bloco não encontrado';
  @override
  String get ambiguousLinkTitle => 'Várias notas correspondem';
  @override
  String get linksToNoteTitle => 'Links para esta nota';
  @override
  String get linksToNoteEmpty => 'Nenhuma nota aponta para cá ainda';
  @override
  String get linksToNoteEmbed => 'incorporada';
  @override
  String get linksToNoteFurther => 'Mencionada mais abaixo';
  @override
  String linksUpdating(int done, int total) =>
      'A atualizar ligações: $done de $total';
  @override
  String get openLinkFailed => 'Não foi possível abrir o link';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'A nota não existe';
  @override
  String missingNoteDialogBody(String path) => 'Criar «$path»?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Feitas';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Todas as datas';
  @override
  String get todoFilter => 'Filtrar';
  @override
  String get todoNoTokens => 'Nenhum token nesta lista';
  @override
  String get todoEmptyOpen => 'Nenhuma tarefa aberta ainda';
  @override
  String get todoEmptyFiltered => 'Nenhuma tarefa corresponde';
  @override
  String get todoTitle => 'Tarefas';
  @override
  String get todoAddTooltip => 'Adicionar tarefa';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'O formato todo.txt';
  @override
  String get todoHelpTooltip => 'Ajuda do formato';
  @override
  String get todoHelpIntro =>
      'Suas tarefas são um único arquivo de texto plano, uma tarefa por '
      'linha. O Niman escreve a sintaxe para você, mas nada fica oculto: '
      'você pode editar o arquivo em qualquer editor e o Niman o relê.';
  @override
  String get todoHelpFilesTitle => 'Os dois arquivos';
  @override
  String get todoHelpFilesBody =>
      'As tarefas abertas estão em todo.txt na raiz da sua biblioteca. '
      'Concluí-las move a linha para done.txt, para todo.txt ficar '
      'curto. Se uma linha concluída voltar para todo.txt, o Niman a '
      'arquivará na próxima leitura dos arquivos.';
  @override
  String get todoHelpLineTitle => 'Anatomia de uma linha';
  @override
  String get todoHelpLineBody =>
      'Tudo o que vem antes da descrição é opcional e deve vir nesta '
      'ordem:';
  @override
  String get todoHelpDoneBody =>
      'Marca a tarefa como feita. O Niman a adiciona quando você marca a '
      'caixinha.';
  @override
  String get todoHelpPriority => 'de (A) a (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioridade. A é a mais alta. Aparece como selo na lista.';
  @override
  String get todoHelpDatesBody =>
      'Data de conclusão e depois data de criação. Com uma única data, é '
      'a de criação, a menos que a linha comece com x.';
  @override
  String get todoHelpTokensTitle => 'Projetos, contextos e tags';
  @override
  String get todoHelpTokensBody =>
      'Em qualquer ponto da descrição, uma palavra com um destes '
      'prefixos vira um chip pelo qual você pode filtrar. Nada é '
      'predefinido: um token existe assim que você o escreve.';
  @override
  String get todoHelpProjectBody =>
      'Do que a tarefa faz parte, por exemplo +cozinha ou +tese.';
  @override
  String get todoHelpContextBody =>
      'Onde ou como você vai fazer, por exemplo @casa ou @chamadas.';
  @override
  String get todoHelpHashtagBody =>
      'Uma etiqueta livre, para tudo o que os outros dois não cobrem.';
  @override
  String get todoHelpTagsTitle => 'Datas e lembretes';
  @override
  String get todoHelpTagsBody =>
      'São tags chave:valor. O Niman as escreve a partir da janela da '
      'tarefa e as lê onde quer que apareçam na linha.';
  @override
  String get todoHelpDueBody =>
      'O prazo. Dirige o selo colorido e os filtros por data.';
  @override
  String get todoHelpRemBody =>
      'Quando enviar uma notificação, no seu fuso horário. Dispara com '
      'a tela desligada e o app fechado.';
  @override
  String get todoHelpRemDesktop =>
      'No desktop o Niman precisa estar aberto quando a hora chega: o '
      'lembrete é exibido enquanto o app está aberto, e nada dispara com '
      'ele fechado.';
  @override
  String get todoHelpOtherBody =>
      'Conservadas exatamente como escritas, para que tags de outros '
      'apps todo.txt sobrevivam à ida e volta. O Niman não age sobre '
      'elas, rec: incluída: uma tarefa recorrente ainda não se repete.';
  @override
  String get todoHelpEditTitle => 'Edição fora do Niman';
  @override
  String get todoHelpEditBody =>
      'Uma tarefa que você não tocou é reescrita byte a byte, espaçamentos '
      'estranhos incluídos. Edite uma linha e o Niman reescreve só '
      'aquela na forma canônica, deixando o resto do arquivo como está.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Adicionar tarefa';
  @override
  String get todoEditTitle => 'Editar tarefa';
  @override
  String get todoDescriptionHint => 'Descrição';
  @override
  String get todoCancel => 'Cancelar';
  @override
  String get todoSave => 'Salvar';
  @override
  String get todoEditAction => 'Editar';
  @override
  String get todoDeleteAction => 'Excluir';
  @override
  String get todoSetDue => 'Definir prazo';
  @override
  String get todoDueTomorrow => 'Amanhã';
  @override
  String get todoDueNextWeek => 'Daqui a uma semana';
  @override
  String get todoPickDate => 'Escolher data…';
  @override
  String get todoQuickAddHint =>
      'Adicionar uma tarefa — +projeto @contexto due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Atrasadas';
  @override
  String get todoDueToday => 'Hoje';
  @override
  String get todoDueNext7 => 'Próximos 7 dias';
  @override
  String get todoDueNoDate => 'Sem data';
  @override
  String get todoSectionLater => 'Mais tarde';
  @override
  String todoSectionPriority(String letter) => 'Prioridade $letter';
  @override
  String get todoSectionNoPriority => 'Sem prioridade';
  @override
  String get todoClearFilters => 'Limpar';
  @override
  String todoFilteredCount(int shown, int total) => '$shown de $total';
  @override
  String todoFilterActive(int count) => 'Filtrar · $count';
  @override
  String todoDoneOn(String date) => 'Feita $date';
  @override
  String get todoRowDue => 'Vence';
  @override
  String get todoRowDueToday => 'Vence hoje';
  @override
  String get todoSortTooltip => 'Ordenar';
  @override
  String get todoSortDue => 'Data de vencimento';
  @override
  String get todoSortPriority => 'Prioridade';
  @override
  String get todoSortCreation => 'Data de criação';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Nenhuma';
  @override
  String get todoMorePriorities => 'Mais…';
  @override
  String get todoPriorityTitle => 'Prioridade';
  @override
  String get todoNoDueDate => 'Sem data de vencimento';
  @override
  String get todoNoReminder => 'Sem lembrete';
  @override
  String get todoAddProject => '+ Projeto';
  @override
  String get todoAddContext => '@ Contexto';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Projetos';
  @override
  String get todoColumnContexts => 'Contextos';
  @override
  String get todoColumnTags => 'Tags';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Lembretes de tarefas';
  @override
  String get todoReminderChannelDescription =>
      'Alertas agendados para tarefas com horário de lembrete.';
  @override
  String get todoReminderBody => 'Lembrete de tarefa';
  @override
  String get todoReminderFallbackTitle => 'Lembrete de tarefa';
  @override
  String get todoReminderBlocked =>
      'As notificações estão desligadas, então os lembretes não aparecerão.';
  @override
  String get todoReminderBattery =>
      'A otimização de bateria está ativa para o Niman. O sistema pode '
      'colocar o app em suspensão e perder lembretes pendentes.';
  @override
  String get todoReminderInexact =>
      'Este dispositivo não permite alarmes exatos, então um lembrete '
      'pode chegar com alguns minutos de atraso com a tela desligada.';
  @override
  String get reminderShowTokensTitle => 'Tags nas notificações de lembrete';
  @override
  String get reminderShowTokensSubtitle =>
      'Mantém +projeto, @contexto e #tag na notificação. Se estiver '
      'desativado, só o texto da tarefa.';
  @override
  String get todoReminderFixAction => 'Abrir configurações';
  @override
  String get todoReminderDismissAction => 'Dispensar';
  @override
  String get todoReminderDue => 'Vence';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Cancelar';
  @override
  String get actionDownload => 'Baixar';
  @override
  String get actionCreate => 'Criar';
  @override
  String get actionNew => 'Novo';
  @override
  String get actionSave => 'Salvar';
  @override
  String get actionClear => 'Esvaziar';
  @override
  String get actionChoose => 'Escolher';
  @override
  String get actionDelete => 'Excluir';
  @override
  String get actionRename => 'Renomear';
  @override
  String get renameNameInvalid =>
      'O nome contém um carácter que o sistema de ficheiros recusa.';
  @override
  String renameNameTaken(String name) => 'Esta pasta já tem «$name».';
  @override
  String get actionMove => 'Mover';
  @override
  String get actionDuplicate => 'Duplicar';
  @override
  String get saveAndClose => 'Salvar e fechar';
  @override
  String get closeUnsavedTitle => 'Alterações não salvas';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” tem alterações que ainda não foram '
          'salvas. Salvar antes de fechar?';
    }
    return '$names.length notas têm alterações que ainda não foram '
        'salvas. Salvar antes de fechar?';
  }

  @override
  String get closeSaveFailed =>
      'Não foi possível salvar; a nota continua aberta.';
  @override
  String get actionRestore => 'Restaurar';
  @override
  String get actionEmpty => 'Esvaziar';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Ocultar o painel';
  @override
  String get showSidebarTooltip => 'Mostrar o painel';
  @override
  String get windowMinimizeTooltip => 'Minimizar';
  @override
  String get windowMaximizeTooltip => 'Maximizar';
  @override
  String get windowRestoreTooltip => 'Restaurar';
  @override
  String get windowCloseTooltip => 'Fechar';
  @override
  String get tabFiles => 'Notas';
  @override
  String get tabSearch => 'Procurar';
  @override
  String get tabSettings => 'Configurações';
  @override
  String get quickNoteTitle => 'Nota rápida';
  @override
  String get treeEmpty => 'Ainda não há notas';
  @override
  String get railHidePlace => 'Ocultar da barra';
  @override
  String get emptyLibraryTitle => 'Ainda não há nada aqui';
  @override
  String get emptyLibraryBody =>
      'Cada nota é um arquivo Markdown na pasta que você escolheu.';
  @override
  String get emptyLibraryWrite => 'Escrever a primeira nota';
  @override
  String get emptyLibraryWriteHint => 'Dê um nome e comece a escrever';
  @override
  String get emptyLibraryImportFolderHint => 'Também um cofre do Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Importar do Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Do arquivo exportado';
  @override
  String get selectANote => 'Selecione uma nota';
  @override
  String get showListTooltip => 'Mostrar lista';
  @override
  String get editRawTooltip => 'Editar a fonte';

  @override
  String get sortLastModified => 'Última modificação';

  @override
  String get sortDateCreated => 'Data de criação';

  @override
  String get sortSize => 'Tamanho';

  @override
  String get sortAscending => 'Crescente';

  @override
  String get sortDescending => 'Decrescente';
  @override
  String get viewList => 'Lista';
  @override
  String get viewGrid => 'Grelha';
  @override
  String get viewGroup => 'Vista';
  @override
  String get folderUpTooltip => 'Subir (Alt+Subir)';
  @override
  String get breadcrumbMoreTooltip => 'Mais pastas';
  @override
  String get libraryCrumb => 'Biblioteca';
  @override
  String folderEmpty(String name) => 'Ainda nada em $name';
  @override
  String get folderEmptyHint =>
      'Toca em + para criar aqui uma nota ou uma pasta.';
  @override
  String get newNoteTitle => 'Nova nota';
  @override
  String get newItemTooltip => 'Novo';
  @override
  String get closeMenuTooltip => 'Fechar';
  @override
  String get shellActionFailed => 'Não foi possível concluir a ação';
  @override
  String get newFolderTitle => 'Nova pasta';
  @override
  String get newNoteSameFolder => 'Nova nota na mesma pasta';
  @override
  String get newFromTemplateSameFolder =>
      'Nova a partir de modelo na mesma pasta';
  @override
  String trashOriginalPath(String path) => 'estava em $path';
  @override
  String get trashOriginalRoot => 'estava na raiz da biblioteca';
  @override
  String trashItemCount(int count) => count == 1 ? '1 item' : '$count itens';
  @override
  String get newNoteHere => 'Nova nota aqui';
  @override
  String get newAudioNoteHere => 'Nova nota de voz aqui';
  @override
  String get newSlidesHere => 'Nova apresentação aqui';
  @override
  String get newFlashcardsHere => 'Novos cartões aqui';
  @override
  String get newFolderHere => 'Nova pasta aqui';
  @override
  String get newListNoteTitle => 'Nova nota-lista';
  @override
  String get newListNoteDefault => 'Minha lista';
  @override
  String get setAsQuickNote => 'Definir como nota rápida';
  @override
  String get currentQuickNote => 'Nota rápida atual';
  @override
  String pinnedSectionCount(int count) => 'Fixadas · $count';
  @override
  String get templateFolderTitle => 'Pasta de modelos';
  @override
  String get newFromTemplateTitle => 'Nova a partir de modelo';
  @override
  String get newFromTemplateHere => 'Nova a partir de modelo aqui';
  @override
  String get templateOpenFailed => 'Não foi possível abrir o modelo';
  @override
  String get templateFormTitle => 'Preencher o modelo';
  @override
  String get templateFormBacklink => 'Vinculada de';
  @override
  String get templateFormNoNote => 'Sem nota';
  @override
  String get templateFormPickNote => 'Escolher a nota';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Locais reservados dos modelos';
  @override
  String get templateHelpSubtitle =>
      'Data, título e os restantes valores por preencher';
  @override
  String get quickNoteSubtitle => 'A nota que o separador Nota rápida abre';
  @override
  String get listFolderSubtitle => 'As novas listas de tarefas';
  @override
  String get templateFolderSubtitle => 'A origem de «Nova a partir de modelo»';
  @override
  String get attachmentsFolderSubtitle => 'Imagens e áudio inseridos numa nota';
  @override
  String get templateHelpIntro =>
      'Um modelo é uma nota comum com buracos. Criar uma nota a partir de '
      'um copia seu texto e preenche os buracos.';
  @override
  String get templateHelpUnknown =>
      'Um local reservado que o Niman não conhece fica exatamente como '
      'escrito, para que um erro de digitação apareça na nota em vez de '
      'engolir uma linha em silêncio.';
  @override
  String get templateHelpValuesTitle => 'Valores';
  @override
  String get templateHelpTitleBody =>
      'O nome com o qual a nota vai ser criada.';
  @override
  String get templateHelpDateBody =>
      'Hoje, e a hora agora. Os dois aceitam um formato: '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'A data e a hora juntas.';
  @override
  String get templateHelpUuidBody =>
      'Um identificador novo, diferente em cada ocorrência.';
  @override
  String get templateHelpCounterBody =>
      'Um número que conta por nome, guardado entre reinícios: a primeira '
      'nota escreve 1, a próxima 2. O mesmo nome em uma nota escreve o '
      'mesmo número; combine com |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Coloca o cursor aqui quando a nota é criada; o marcador não é '
      'escrito. O primeiro marcador vence, sem filtros, só notas novas — '
      'e o teclado abre mesmo com o auto-foco desligado.';
  @override
  String get templateHelpDatesTitle => 'Escrever uma data';
  @override
  String get templateHelpDatesBody =>
      'Estes representam partes da data dentro de um formato. O resto '
      'é literal, e também o texto entre aspas simples. Os nomes de mês '
      'e de dia seguem o idioma do app.';
  @override
  String get templateHelpYear => 'o ano: 2026, 26';
  @override
  String get templateHelpMonth => 'o mês: 03, 3, março, mar.';
  @override
  String get templateHelpDay => 'o dia: 09, 9, segunda-feira, seg.';
  @override
  String get templateHelpTime => 'horas, minutos, segundos';
  @override
  String get templateHelpWeek => 'a semana ISO e o trimestre: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtros';
  @override
  String get templateHelpFiltersBody =>
      'Um valor pode ser seguido de filtros, aplicados da esquerda para a '
      'direita.';
  @override
  String get templateHelpCaseBody =>
      'Maiúsculas, minúsculas, e a primeira letra de cada palavra — uma '
      'palavra que você capitalizou fica como está.';
  @override
  String get templateHelpSlugBody =>
      'A forma de link do texto, para construir um wikilink.';
  @override
  String get templateHelpPadBody =>
      'Remove os espaços nas pontas; preenche com zeros até uma largura; '
      'usa um valor de recuo quando o valor está vazio.';
  @override
  String get templateHelpShiftBody =>
      'Move uma data de dias, semanas, meses ou anos — a aula da semana '
      'que vem, o arquivo do mês passado.';
  @override
  String get templateHelpSnapBody =>
      'Alinha uma data ao início ou ao fim da sua semana, mês ou ano.';
  @override
  String get templateHelpAskTitle => 'Peguntando algo a você';
  @override
  String get templateHelpAskBody =>
      'Um formulário aparece antes da nota ser criada, uma caixa por '
      'pergunta — e uma para o link de volta, quando o modelo quer. A '
      'mesma etiqueta duas vezes é uma pergunta só, e a resposta '
      'preenche cada ocorrência — a pasta e o nome do arquivo '
      'incluídos.';
  @override
  String get templateHelpAskFieldBody =>
      'Uma caixa para digitar; o texto depois dos dois dois-pontos é '
      'com ele que ela começa.';
  @override
  String get templateHelpChoiceBody =>
      'Uma escolha de uma lista, separada por vírgulas.';
  @override
  String get templateHelpWhereTitle => 'Onde a nota vai';
  @override
  String get templateHelpWhereBody =>
      'Estes não são texto: são instruções, e vivem em um bloco niman: do '
      'frontmatter do próprio modelo. O bloco é executado e depois '
      'removido, então nunca aparece na nota. Seus valores podem conter '
      'locais reservados.';
  @override
  String get templateHelpFolderBody =>
      'A pasta em que a nota é criada, criada se não existir. Sem ela, a '
      'nota chega onde você estava.';
  @override
  String get templateHelpFilenameBody =>
      'O nome da nota. Um modelo que declara isso não é perguntado o '
      'nome.';
  @override
  String get templateHelpAppendBody =>
      'Adiciona à nota se ela já existe, em vez de criar uma segunda. É '
      'isso que transforma um mês de reuniões em um único arquivo.';
  @override
  String get templateHelpOpenBody =>
      'O que acontece quando a nota existe: o editor (o padrão), a '
      'pré-visualização, ou nada — a nota é arquivada e você fica onde '
      'estava.';
  @override
  String get templateHelpAroundTitle => 'Onde ela veio';
  @override
  String get templateHelpParentBody =>
      'Uma nota que você escolhe no formulário, que sugere a que está na '
      'tela; escreva [[{{parent}}]] para um link de volta.';
  @override
  String get templateHelpFolderValueBody => 'A pasta em que a nota terminou.';
  @override
  String get templateHelpProjectBody =>
      'A pasta do projeto em que a nota é criada; vazia fora de um projeto.';
  @override
  String get templateHelpClipboardBody =>
      'O que está na área de transferência, e a seleção do editor quando '
      'a nota partiu de uma.';
  @override
  String get templateHelpIncludeTitle => 'Reutilizar um pedaço';
  @override
  String get templateHelpIncludeBody =>
      'Cola outro modelo, para que dez modelos compartilhem uma única '
      'checklist. É procurado primeiro na pasta de modelos, e o .md '
      'pode ser omitido. Suas próprias perguntas entram no mesmo '
      'formulário.';
  @override
  String get templateHelpExampleTitle => 'Tudo junto';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ nenhum modelo “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” inclui a si mesmo';
  @override
  String includeTooDeep(String path) => '⚠ “$path” está aninhado demais';
  @override
  String get frontmatterTitle => 'Propriedades';
  @override
  String get frontmatterPanelTitle => 'Painel de propriedades';
  @override
  String get frontmatterPanelSubtitle =>
      'Mostra as propriedades da nota por cima. Fechado até o '
      'abrires.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Painel de propriedades no modo fonte';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Mostrá-lo também por cima do texto fonte, onde o bloco '
      'frontmatter já se vê.';

  @override
  String get convertHtmlOnPasteTitle => 'Converter HTML ao colar';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'O texto copiado de uma página web é colado como Markdown. O '
      'comando «Colar como Markdown» cola então o texto simples.';
  @override
  String get smartTypographyTitle => 'Tipografia inteligente';
  @override
  String get smartTypographySubtitle =>
      'Ao escrever, as aspas retas tornam-se tipográficas conforme '
      'o idioma da nota, -- um travessão en, --- um travessão em e '
      '... reticências. Nunca em código, fórmulas ou propriedades.';
  @override
  String get frontmatterShowRaw => 'YAML em bruto';
  @override
  String get frontmatterShowFields => 'Campos';
  @override
  String get frontmatterAddField => 'Adicionar uma propriedade';
  @override
  String get frontmatterNewField => 'Nova propriedade';
  @override
  String get frontmatterEditField => 'Editar a propriedade';
  @override
  String get frontmatterKeyLabel => 'Chave';
  @override
  String get frontmatterValueLabel => 'Valor';
  @override
  String get frontmatterTypeLabel => 'Tipo';
  @override
  String get frontmatterListHint => 'Separe os itens com vírgulas';
  @override
  String get frontmatterRemoveField => 'Remover a propriedade';
  @override
  String get frontmatterNoFields => 'Sem propriedades';
  @override
  String get frontmatterKeyUnavailable =>
      'Esta propriedade já existe e não pode ser editada aqui.';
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
  String frontmatterInvalid(String reason) => 'Frontmatter não lido: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'O frontmatter de “$template” não foi lido, então sua pasta e seu '
      'nome de arquivo não fizeram nada: $reason';
  @override
  String get templatePickerTitle => 'Escolher um modelo';
  @override
  String templatePickerEmpty(String folder) =>
      'Ainda não há modelos. Coloque uma nota em $folder/ e ela vira um.';

  // Tree actions.
  @override
  String get actionPin => 'Fixar';
  @override
  String get actionUnpin => 'Não fixar mais';
  @override
  String get pinToWidget => 'Fixar no widget da tela inicial';
  @override
  String get pinnedForWidget =>
      'Fixado: agora adicione o widget de Nota à tela inicial';
  @override
  String get pinWidgetUnavailable =>
      'Os widgets da tela inicial estão disponíveis no Android';

  @override
  String get widgetOffTodo => 'As tarefas estão desativadas nesta biblioteca';
  @override
  String get widgetOffStudy => 'O estudo está desativado nesta biblioteca';
  @override
  String get widgetOffWidgets =>
      'Os widgets da tela inicial estão desativados nesta biblioteca';
  @override
  String get widgetOpenFeatures => 'Abrir funcionalidades';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Mostrar no gerenciador de arquivos';
  @override
  String get openInDefaultApp => 'Abrir no app padrão';
  @override
  String get newTab => 'Novo separador';
  @override
  String get launcherRecent => 'Notas recentes';
  @override
  String get openNotesTooltip => 'Notas abertas';
  @override
  String get closeTabTooltip => 'Fechar';
  @override
  String get openInNewTab => 'Abrir num novo separador';
  @override
  String get splitRight => 'Dividir à direita';
  @override
  String get splitDown => 'Dividir abaixo';
  @override
  String get moveToOtherPane => 'Mover para o outro painel';
  @override
  String get openBeside => 'Abrir ao lado';
  @override
  String get actionOpen => 'Abrir';
  @override
  String get revealInTree => 'Mostrar na árvore';
  @override
  String get closeAllNotes => 'Fechar todas';
  @override
  String get tabCloseOthers => 'Fechar as outras';
  @override
  String get tabCloseToRight => 'Fechar à direita';
  @override
  String get copyPathAction => 'Copiar caminho';
  @override
  String get copyAsWikilinkAction => 'Copiar como wikilink';
  @override
  String get sidePanelTooltip => 'Mostrar ou ocultar o painel lateral';
  @override
  String get historyAllVersions => 'Todas as versões';
  @override
  String get commandPaletteTitle => 'Paleta de comandos';
  @override
  String get goToNoteTitle => 'Ir para a nota';
  @override
  String get paletteGroupNote => 'Nota';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Vista';
  @override
  String get paletteGroupLibrary => 'Biblioteca';
  @override
  String get paletteGroupGoTo => 'Ir para';
  @override
  String get appMenuTooltip => 'Menu';
  @override
  String get appMenuHelp => 'Ajuda';
  @override
  String get macMenuWindow => 'Janela';
  @override
  String get paletteGroupJournal => 'Diário';
  @override
  String get journalToday => 'Entrada de hoje';
  @override
  String get journalPrevious => 'Entrada anterior';
  @override
  String get journalNext => 'Entrada seguinte';
  @override
  String get commandNeedJournalEntry =>
      'Precisa de uma entrada do diário aberta';
  @override
  String journalCreateAsk(String day) =>
      'Ainda não há entrada para $day. Criá-la?';
  @override
  String journalTemplateMissing(String path) =>
      'Não foi possível ler o modelo do diário $path: a entrada foi criada '
      'sem ele.';
  @override
  String get journalIntro =>
      'Uma nota por dia, criada a partir de um modelo na primeira vez que '
      'abres esse dia. Estas definições viajam com a biblioteca.';
  @override
  String get journalFolderTitle => 'Pasta do diário';
  @override
  String get journalFolderSubtitle => 'Para onde vão as entradas';
  @override
  String get journalEntryNameTitle => 'Nome da entrada';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM ou M, DD ou D para a data; / cria uma pasta; o texto 'entre "
      "aspas' fica como está";
  @override
  String journalEntryNamePreview(String path) => 'Entrada de hoje: $path';
  @override
  String get journalEntryNameInvalid =>
      'Precisa de YYYY, um mês (MM ou M) e um dia (DD ou D), e nada que um '
      'nome de ficheiro não possa conter';
  @override
  String get journalTemplateTitle => 'Modelo';
  @override
  String get journalTemplateSubtitle => 'Com o que começa uma entrada nova';
  @override
  String get journalTemplateNone => 'Nenhum: um título com a data';
  @override
  String get journalDayStartTitle => 'Um novo dia começa às';
  @override
  String get journalDayStartSubtitle =>
      'Deitas-te tarde? Às 04:00 a noite fica no dia anterior';
  @override
  String get journalRecent => 'Recentes';
  @override
  String journalStreak(int days) => 'Sequência em dias: $days';
  @override
  String get journalOnThisDay => 'Neste dia';
  @override
  String get journalWeeklyReview => 'Revisão semanal';
  @override
  String get journalTasksDone => 'Tarefas concluídas';
  @override
  String get journalWeekEmpty => 'Nada esta semana';
  @override
  String get journalNoEntry => 'Sem entrada para este dia';
  @override
  String get journalOpenEntry => 'Abrir';
  @override
  String get journalNewEntry => 'Nova entrada do diário';
  @override
  String get journalShowCalendar => 'Mostrar o calendário';
  @override
  String get journalFabToday => 'Entrada de hoje do diário';
  @override
  String get journalEvents => 'Eventos';
  @override
  String get journalDayEntry => 'Entrada do dia';
  @override
  String get journalDayTasks => 'Tarefas do dia';
  @override
  String journalWeek(int week) => 'Semana $week';
  @override
  String journalDueOn(String day) => 'Vence a $day';
  @override
  String get commandsTitle => 'Comandos';
  @override
  String get commandsIntro =>
      'A paleta de comandos oferece apenas os comandos que podem ser '
      'executados onde você está. Aqui estão todos, e quando cada um aparece.';
  @override
  String get commandsKeysNote =>
      'Aqui não se altera nada. As teclas são as definidas em Atalhos de '
      'teclado e seguem qualquer alteração feita lá.';
  @override
  String get commandsOpenShortcuts => 'Alterar as teclas em Atalhos de teclado';
  @override
  String get commandsChangeKeyTooltip => 'Alterar em Atalhos de teclado';
  @override
  String get commandsSubtitle =>
      'O que a paleta de comandos pode executar, e quando';
  @override
  String get keyboardShortcutsSubtitle => 'Altera as teclas de cada comando';
  @override
  String get commandNeedNone => 'Sempre disponível';
  @override
  String get commandNeedOpenNote => 'Precisa de uma nota aberta';
  @override
  String get commandNeedTextNote => 'Precisa de uma nota de texto aberta';
  @override
  String get commandNeedProseNote => 'Precisa de uma nota em prosa';
  @override
  String get commandNeedWideWindow => 'Apenas com janela larga';
  @override
  String get commandNeedDesktop => 'Apenas no computador';
  @override
  String get commandNeedNotInZen => 'Fora do modo Zen';
  @override
  String get commandNeedZenRoom => 'Computador, com uma nota aberta numa aba';
  @override
  String get commandNeedPreview =>
      'Com a pré-visualização ativada, numa nota de texto';
  @override
  String get commandNeedTwoEditors => 'Com os dois editores ativados';
  @override
  String get searchBoxLabel => 'Procurar ou executar';
  @override
  String get searchCloseTooltip => 'Fechar a busca';
  @override
  String get paletteAll => 'Tudo';
  @override
  String get paletteShowAllBeside => 'Mostrar todos os resultados ao lado';
  @override
  String get paletteShowAll => 'Mostrar todos os resultados';
  @override
  String paletteNewNote(String text) => 'Nova nota “$text”';
  @override
  String get paletteFilterFooter => 'tab para filtrar';
  @override
  String get paletteHint => 'Procurar notas, tarefas e comandos';
  @override
  String get paletteNoResults => 'Sem resultados';
  @override
  String get paletteCommands => 'Comandos';
  @override
  String get paletteNotes => 'Notas';
  @override
  String get paletteFooter => '↑↓ para navegar · ↵ para usar · esc para fechar';
  @override
  String get paletteFooterTouch =>
      'Toque para usar · o alfinete mantém-no no topo';
  @override
  String get palettePinned => 'Fixados';
  @override
  String get palettePin => 'Fixar';
  @override
  String get paletteUnpin => 'Remover';
  @override
  String get palettePinFooter => 'alt+P para fixar';
  @override
  String get spellCheckScanning => 'A verificar a nota…';
  @override
  String get spellCheckAgain => 'Verificar de novo';
  @override
  String spellCheckCapped(int count) =>
      'São listados os primeiros $count: corrija alguns e verifique de novo '
      'para ver o resto';
  @override
  String get dropHint =>
      'Largue ficheiros Markdown para os abrir, ou uma pasta para a importar';
  @override
  String get dropNothing =>
      'O ambiente de trabalho não entregou ficheiros nesse arrasto.';
  @override
  String get importFolderAction => 'Importar';
  @override
  String get notionImportTitle => 'Importar exportação do Notion';
  @override
  String get notionImportFailed =>
      'Não foi possível importar a exportação do Notion';
  @override
  String get icsImportTitle => 'Importar eventos de um ficheiro .ics';
  @override
  String get icsExportTitle => 'Exportar eventos como ficheiro .ics';
  @override
  String icsImported(int count) => 'Eventos importados: $count';
  @override
  String icsDuplicates(int count) => 'Já no calendário: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Eventos repetidos escritos dia a dia: $events, como $lines eventos';
  @override
  String icsUnsupported(int count) =>
      'Eventos repetidos só no primeiro dia: $count';
  @override
  String icsSkipped(int count) => 'Omitidos: $count';
  @override
  String get icsImportFailed => 'Não foi possível importar esse ficheiro';
  @override
  String icsExported(int count) => 'Eventos exportados: $count';
  @override
  String get icsExportAll => 'Todos os eventos';
  @override
  String get icsExportRange => 'Escolher um intervalo…';
  @override
  String get icsExportQuestion => 'Que eventos quer exportar?';
  @override
  String dropRejected(String names) =>
      'Aqui só abrem ficheiros Markdown, livros EPUB e pastas: $names';
  @override
  String importFolderTitle(String name) => 'Importar «$name»?';
  @override
  String importFolderBody(int count) =>
      'Os seus ficheiros Markdown ($count) são copiados para uma pasta nova '
      'da biblioteca. A pasta que largou fica como está.';
  @override
  String importFolderDone(String folder) => 'Importado para $folder';
  @override
  String importFolderEmpty(String name) => 'Sem ficheiros Markdown em $name';
  @override
  String get importFolderSettingsTitle => 'Importar uma pasta';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Os seus ficheiros Markdown ($notes) são copiados e as suas páginas web '
      '($pages) convertidas em notas, numa pasta nova da biblioteca. A pasta '
      'original fica como está.';
  @override
  String get importFolderTooLarge => 'Esta pasta é grande demais para importar';
  @override
  String get importFolderFailed => 'Não foi possível importar a pasta';
  @override
  String get importFolderReading => 'A ler a pasta…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importado para $folder (ficheiros omitidos: $count)';
  @override
  String get epubConvertCommand => 'Converter EPUB para Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Converter um EPUB para Markdown';
  @override
  String get epubConvertReading => 'A ler o livro…';
  @override
  String get convertPerChapter => 'Uma nota por capítulo';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notas: $notes · pastas: $folders';
  @override
  String get convertOneNote => 'Uma nota';
  @override
  String get convertOneNoteDetail => 'O livro inteiro numa só nota';
  @override
  String get convertInto => 'Para';
  @override
  String get convertTargetNote => 'Nota Markdown';
  @override
  String get convertStart => 'Converter';
  @override
  String convertProgress(int done, int total) => 'A escrever $done de $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Convertido em $made (notas: $notes, imagens: $pictures)';
  @override
  String get epubConvertProtected =>
      'Este livro está protegido (DRM): o texto não pode ser convertido';
  @override
  String epubConvertNotABook(String name) => '«$name» não é um EPUB legível';
  @override
  String get epubConvertTooLarge => 'Este livro é grande demais para converter';
  @override
  String get addBookToLibrary => 'Adicionar à biblioteca';
  @override
  String addBookFailed(String name) =>
      'Não foi possível adicionar $name à biblioteca';
  @override
  String get convertChapterName => 'Capítulo {n}';
  @override
  String get convertOpening => 'Páginas iniciais';
  @override
  String get convertContents => 'Índice';
  @override
  String get epubConvertPickTitle => 'Escolha um EPUB para converter';
  @override
  String get htmlConvertCommand => 'Converter HTML em Markdown…';
  @override
  String get htmlConvertSettingsTitle =>
      'Converter um ficheiro HTML em Markdown';
  @override
  String get htmlConvertPickTitle => 'Escolha um ficheiro HTML para converter';
  @override
  String get htmlConvertReading => 'A ler a página…';
  @override
  String htmlConvertMany(int count) => 'Ficheiros HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => 'Não foi possível ler «$name»';
  @override
  String get htmlConvertTooLarge =>
      'Esta página é grande demais para converter';
  @override
  String get htmlConvertCharset =>
      'A codificação de texto desta página não é suportada';
  @override
  String get htmlDropTitle => 'O que fazer com o HTML largado?';
  @override
  String get htmlDropConvertDetail =>
      'Criar uma nota da página, com as imagens';
  @override
  String get htmlDropAttach => 'Anexar';
  @override
  String get htmlDropAttachDetail =>
      'Manter o ficheiro com a nota aberta, tal como está';
  @override
  String get htmlDropBoth => 'Anexar e converter';
  @override
  String get htmlDropBothDetail =>
      'Manter o ficheiro com a nota aberta e criar uma nota da página';
  @override
  String get htmlDropNeedsNote =>
      'Para anexar é preciso ter uma nota aberta na biblioteca';
  @override
  String get openFileTitle => 'Abrir ficheiro';
  @override
  String get outsideFileNote =>
      'Fora de qualquer biblioteca: guardado onde está, sem índice, sem '
      'histórico, ligações não seguidas';
  @override
  String get typewriterOn => 'Ativar o modo máquina de escrever';
  @override
  String get typewriterOff => 'Desativar o modo máquina de escrever';
  @override
  String get typewriterTitle => 'Modo máquina de escrever';
  @override
  String get formatNoteTitle => 'Arrumar o Markdown';
  @override
  String get formatNoteDone => 'A nota foi arrumada.';
  @override
  String get exportTitle => 'Exportar';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Fora do app';
  @override
  String get exportDestinationOutsideDetail =>
      'Salvo onde você escolher, com a janela do sistema';
  @override
  String get exportDestinationLibrary => 'Na biblioteca';
  @override
  String get exportDestinationLibraryDetail =>
      'Gravado numa pasta desta biblioteca';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exportar “$name” como $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportar';
  @override
  String get pdfPaperTitle => 'Papel do PDF';
  @override
  String get pdfPaperSubtitle =>
      'A folha em que um PDF exportado é impresso, para todas as bibliotecas';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exportado para $place';
  @override
  String exportFailed(Object error) => 'A exportação falhou: $error';
  @override
  String get exportSelectionName => 'Seleção';
  @override
  String get exportLibraryTitle => 'Exportar biblioteca…';
  @override
  String get exportNoteTitle => 'Exportar nota…';
  @override
  String get exportNoteOpenOne => 'Abra uma nota para exportá-la';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Livro sem metadados';
  @override
  String get exportEpubNoIndex =>
      'Esta pasta não tem nenhum index.md na raiz. O livro terá o nome '
      'da pasta e nenhum autor, capa ou série.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md não tem frontmatter. O livro terá o nome da pasta e '
      'nenhum autor, capa ou série.';
  @override
  String get exportAnyway => 'Exportar mesmo assim';
  @override
  String get exportPdfPicture =>
      'O PDF é uma imagem das páginas; instale o navegador para ter texto '
      'selecionável.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'O motor de PDF falhou ($reason): a nota foi desenhada como '
      'imagem.';

  @override
  String get exportPdfNoEngineTitle => 'PDF como imagem';

  @override
  String get exportPdfNoEngine =>
      'Não foi encontrado nenhum navegador nesta máquina. A nota é '
      'desenhada como uma imagem das páginas: o texto não pode ser '
      'selecionado nem pesquisado, e uma nota longa demora mais.';
  @override
  String get lintFixAll => 'Corrigir tudo';
  @override
  String get lintTooLong =>
      'Esta nota é demasiado longa para ser verificada aqui.';
  @override
  String get formatNoteAlreadyTidy => 'A nota já estava arrumada.';
  @override
  String get lintRulesTitle => 'Regras de Markdown';
  @override
  String get lintRulesSubtitle =>
      'O que a arrumação resolve: linhas vazias nas listas, caixas de tarefa, '
      'espaços após o marcador e blocos de código.';
  @override
  String get lintRulesReset => 'Restaurar os padrões';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Todas $all' : '$on de $all';
  @override
  String get lintRuleTightLists => 'Listas compactas';
  @override
  String get lintRuleTaskMarker => 'Caixas de tarefa';
  @override
  String get lintRuleListSpacing => 'Espaçamento de listas';
  @override
  String get lintRuleClosingFence => 'Fecho do bloco de código';
  @override
  String get lintRuleFenceLanguage => 'Linguagem do bloco de código';
  @override
  String get lintRuleJoinWrappedItems => 'Unir itens de lista quebrados';
  @override
  String get lintRuleJoinParagraphLines => 'Unir parágrafos quebrados';
  @override
  String get lintRuleSplitParagraphLines => 'Separar linhas em parágrafos';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Converter quebras de linha forçadas em parágrafos';
  @override
  String get tidyOnCloseTitle => 'Arrumar o Markdown ao fechar';
  @override
  String get tidyOnCloseSubtitle =>
      'Quando fecha uma nota que editou, o seu Markdown é arrumado como com '
      'o comando «Arrumar o Markdown». As notas com mais de 4 MB ficam como '
      'estão.';
  @override
  String get typewriterSubtitle =>
      'Manter a linha que está a escrever no meio do editor';
  @override
  String get zenMode => 'Modo zen';
  @override
  String get zoomIn => 'Aumentar zoom';
  @override
  String get zoomOut => 'Diminuir zoom';
  @override
  String get zoomReset => 'Repor zoom';
  @override
  String get zenModeEnter => 'Entrar no modo zen';
  @override
  String get zenModeLeave => 'Sair do modo zen';
  @override
  String get keySpace => 'Espaço';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Retrocesso';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Cima';
  @override
  String get keyArrowDown => 'Baixo';
  @override
  String get keyArrowLeft => 'Esquerda';
  @override
  String get keyArrowRight => 'Direita';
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
  String get shortcutNone => 'Sem atalho';
  @override
  String get shortcutRestoreDefaults => 'Repor predefinições';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Repor todos os atalhos como o Niman os fornece?';
  @override
  String get shortcutRevert => 'Voltar à predefinição';
  @override
  String get shortcutClear => 'Remover o atalho';
  @override
  String get shortcutCapturePrompt =>
      'Prima as teclas. Esc e Tab também são captados: saia com Cancelar.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Acrescente Ctrl, Alt ou Meta: uma tecla sozinha é para escrever.';
  @override
  String get shortcutMove => 'Movê-lo';
  @override
  String get shortcutUseAnyway => 'Usar mesmo assim';
  @override
  String get shortcutUndo => 'Anular';
  @override
  String get shortcutRedo => 'Refazer';
  @override
  String shortcutCaptureTitle(String command) => 'Teclas para $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys já é de $other. Movê-lo para aqui? $other ficará sem atalho.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys também é $what nos campos de texto e no editor. Aí o seu '
      'comando fica com ele.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys também é $what nos campos de texto e no editor. Aí esta tecla do '
      'cursor fica com ele.';
  @override
  String get openFileMissing => 'O arquivo desta nota não está no disco';
  @override
  String get openFileFailed => 'Não foi possível abrir esta nota fora do Niman';
  @override
  String get attachmentUnreadable => 'Não foi possível mostrar este arquivo.';
  @override
  String get attachmentMissing => 'Este arquivo não está no disco.';
  @override
  String get attachmentOpenFailed =>
      'Não foi possível abrir este arquivo fora do Niman.';
  @override
  String get pictureEditAction => 'Rodar e recortar';
  @override
  String get pictureRotateLeft => 'Rodar para a esquerda';
  @override
  String get pictureRotateRight => 'Rodar para a direita';
  @override
  String get pictureSaveCopy => 'Guardar como cópia';
  @override
  String get pictureReplace => 'Substituir o original';
  @override
  String pictureSaved(String name) => 'Guardada como $name';
  @override
  String get pictureReplaced => 'Substituída. A imagem antiga está no lixo.';
  @override
  String get pictureEditFailed => 'Não foi possível guardar a imagem.';
  @override
  String get copyPlaceLink => 'Copiar link para este ponto';
  @override
  String get placeLinkCopied => 'Link copiado';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Pasta de anotações';
  @override
  String get annotationsFolderSubtitle => 'Notas que anotam um PDF ou um livro';
  @override
  String get captureFolderTitle => 'Pasta das capturas web';
  @override
  String get captureFolderSubtitle =>
      'Páginas web e citações capturadas como notas novas';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Pasta de exportação';
  @override
  String get exportOpensInSubtitle =>
      'Onde a janela de salvar de uma exportação abre';
  @override
  String get exportOpensInSystem => 'Onde o sistema a abrir';
  @override
  String get exportOpensInLibrary => 'A pasta desta biblioteca';
  @override
  String get annotationNoteSuffix => 'Anotação';
  @override
  String get annotateAction => 'Anotar';
  @override
  String get annotationCommentHint => 'Seu comentário';
  @override
  String get annotationSaved => 'Anotação salva';
  @override
  String get annotationOpenNote => 'Abrir nota';
  @override
  String get annotationFailed => 'Não foi possível salvar a anotação';

  @override
  String get bookmarks => 'Marcadores';

  @override
  String get bookmark => 'Marcador';

  @override
  String get bookmarkAdd => 'Pôr um marcador aqui';

  @override
  String get bookmarkRemove => 'Remover o marcador';

  @override
  String get bookmarkRemoved => 'Marcador removido';

  @override
  String get bookmarkFailed => 'Não foi possível guardar o marcador';

  @override
  String get bookmarkNeedsLibrary =>
      'Adicione à biblioteca para guardar marcadores.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Ler em modo anónimo';

  @override
  String get incognitoStop => 'Desativar o modo anónimo';

  @override
  String get incognitoOn => 'Modo anónimo: a posição de leitura não é guardada';

  @override
  String get incognitoTurnOff => 'Desativar';

  @override
  String get incognitoAsk =>
      'Voltar à posição guardada ou continuar a partir daqui? Ao continuar, '
      'esta passa a ser a posição guardada.';

  @override
  String get incognitoGoBack => 'Voltar à posição guardada';

  @override
  String get incognitoGoOn => 'Continuar a partir daqui';

  @override
  String get bookmarksFilter => 'Filtrar marcadores';

  @override
  String get bookmarksEmpty =>
      'Ainda não há marcadores. O botão do marcador guarda o ponto que está a '
      'ler.';

  @override
  String get bookmarkRename => 'Mudar o nome do marcador';

  @override
  String get movedToTrash => 'Movido para a lixeira';
  @override
  String get movedMessage => 'Movido';
  @override
  String treeMarkedCount(int count) => 'Selecionados: $count';
  @override
  String get holidaysTitle => 'Festas';
  @override
  String get holidaysShownTitle => 'Decorações de festa';
  @override
  String get holidaysShownSubtitle =>
      'Um desenho no início nos dias de festa, nunca nas notas';
  @override
  String get holidaysMotionTitle => 'Animação';
  @override
  String get holidaysMotionSubtitle =>
      'Uma vez por dia, menos de três segundos';
  @override
  String get holidaysDaysTitle => 'Dias';
  @override
  String get holidaysDaysSubtitle =>
      'No início os da sua língua, para escolher um a um';
  @override
  String holidaysDaysValue(int on, int all) => '$on de $all';
  @override
  String get holidaysForEveryone => 'Para todos';
  @override
  String get holidaysForLanguage => 'Para a sua língua';
  @override
  String get holidaysOthers => 'Outros';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Ano Novo',
    Holiday.valentine => 'Dia de São Valentim',
    Holiday.easter => 'Páscoa',
    Holiday.bookDay => 'Dia do Livro',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Natal',
    Holiday.epiphany => 'Dia de Reis',
    Holiday.lunarNewYear => 'Ano Novo Lunar',
    Holiday.carnival => 'Carnaval',
    Holiday.firstMarch => 'Primeiro de março (Mărțișor)',
    Holiday.midsummer => 'Solstício de verão',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'São Nicolau',
  };
  @override
  String get treeBoxesTitle => 'Caixas de seleção sempre visíveis';
  @override
  String get treeBoxesSubtitle =>
      'Uma caixa de seleção no fim de cada linha da lista de ficheiros marca-a '
      'com um clique; abrir uma nota mantém as marcas. Só no computador.';
  @override
  String get selectRowAction => 'Selecionar';
  @override
  String get selectAllInFolderAction => 'Selecionar todos os arquivos da pasta';
  @override
  String get deselectInFolderAction => 'Desmarcar os arquivos da pasta';
  @override
  String get selectionCloseTooltip => 'Desmarcar tudo';
  @override
  String get deletedMessage => 'Excluído';
  @override
  String deleteForeverConfirm(String name) =>
      '$name será excluído permanentemente';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Eliminar também a nota sobre ele'
      : 'Eliminar também as $count notas sobre ele';

  @override
  String get deleteFileOnly => 'Eliminar apenas o arquivo';
  @override
  String get chooseDestination => 'Escolher o destino';
  @override
  String get libraryRoot => 'Raiz da biblioteca';
  @override
  String moveTitle(String name) => 'Mover $name';
  @override
  String headingLevelLabel(int level) => 'Título nível $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Ainda não há nota rápida. Escolha uma existente ou crie uma nova — '
      'a nota rápida abre aqui.';
  @override
  String get quickNoteChooseAction => 'Escolher uma nota…';
  @override
  String get quickNoteCreateAction => 'Criar uma nota nova…';
  @override
  String get quickNoteNewTitle => 'Nova nota rápida';
  @override
  String get quickNotePickerTitle => 'Escolher a nota rápida';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nova pasta';
  @override
  String get folderPickerEmpty => 'Ainda não há pastas';
  @override
  String get folderPickerFilter => 'Filtrar pastas';
  @override
  String get listFolderTitle => 'Pasta de listas';
  @override
  String get attachmentsFolderTitle => 'Pasta de anexos';

  // Trash (M1).
  @override
  String get trashEmpty => 'A lixeira está vazia';
  @override
  String get trashFilterHint => 'Filtrar por nome';
  @override
  String get trashNoMatches => 'Sem correspondências';
  @override
  String get trashEmptyAction => 'Esvaziar a lixeira';
  @override
  String get trashEmptyConfirm =>
      'Isso exclui permanentemente tudo o que está na pasta de lixeira, '
      'incluindo itens que o Niman não colocou lá.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name será excluído permanentemente (sem restauração)';
  @override
  String get trashDeletePermanently => 'Excluir permanentemente';
  @override
  String get trashActionFailed =>
      'Não foi possível restaurar ou eliminar a nota';
  @override
  String get trashEmptyFailed => 'Não foi possível esvaziar a lixeira';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Abra uma pasta de notas Markdown como sua biblioteca';
  @override
  String get openLibraryExisting => 'Abrir existente';
  @override
  String get openLibraryCreate => 'Criar nova';
  @override
  String get openLibraryCreateTitle => 'Criar uma biblioteca nova';
  @override
  String get openLibraryFolderName => 'Nome da pasta';
  @override
  String get openLibraryChooseFolder => 'Escolha a pasta da biblioteca';
  @override
  String get openLibraryNoneInDocuments =>
      'Ainda não há nenhuma biblioteca aqui: crie uma.';
  @override
  String get openLibraryChooseParent =>
      'Escolha a pasta em que a biblioteca será criada';
  @override
  String get openLibraryUnsupported =>
      'Essa pasta não é suportada. Escolha uma pasta no armazenamento do '
      'dispositivo.';
  @override
  String get indexingTitle => 'A indexar…';
  @override
  String get indexingPartial =>
      'A indexação ainda decorre: os resultados podem estar incompletos.';
  @override
  String indexingCount(int done, int total) => '$done de $total notas';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Suas bibliotecas';
  @override
  String get libraryUnreachable => 'Inacessível';
  @override
  String get libraryOpenedToday => 'Aberta hoje';
  @override
  String get libraryOpenedYesterday => 'Aberta ontem';
  @override
  String libraryOpenedDaysAgo(int days) => 'Aberta há $days dias';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Aberta em $d/$m/${when.year}';
  }

  @override
  String get libraryOpenNow => 'Abrir agora';
  @override
  String get switchLibraryTitle => 'Trocar de biblioteca';
  @override
  String get libraryForget => 'Esquecer';
  @override
  String libraryForgetTitle(String name) => 'Esquecer “$name”?';
  @override
  String get libraryForgetExplained =>
      'Ela sai desta lista. A pasta, as notas e as configurações da '
      'biblioteca ficam onde estão, e reabrindo ela volta.';

  @override
  String get libraryForgetOpenExplained =>
      'Esta biblioteca está aberta agora: fecha primeiro e depois sai da '
      'lista. A pasta, as notas e as configurações da biblioteca lá dentro '
      'ficam intactas, e voltar a abri-la traz de volta.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Conceder acesso aos arquivos';
  @override
  String get storageAccessNeeded =>
      'Sem o “acesso a todos os arquivos”, o Niman não consegue ler suas '
      'notas. Conceda-o para abrir uma biblioteca.';
  @override
  String get storageAccessExplained =>
      'O Niman lê suas notas como arquivos comuns, então o Android '
      'precisa permitir o acesso a todos os arquivos. Nada é enviado, e '
      'só a pasta da biblioteca que você escolher é lida.';
  @override
  String folderAccessDenied(Object error) =>
      'O sistema não deu acesso à pasta: $error';
  @override
  String folderPickFailed(Object error) =>
      'Não foi possível escolher a pasta: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Caminho da biblioteca';
  @override
  String get reindexTitle => 'Reindexar agora';
  @override
  String get reindexDone => 'Reindexação concluída';
  @override
  String get reindexFailed => 'Não foi possível reler a biblioteca';
  @override
  String get closeLibraryTitle => 'Fechar a biblioteca';
  @override
  String get exportLogTitle => 'Exportar o log de depuração';
  @override
  String get exportLogSubtitle =>
      'Salva os eventos registrados em um arquivo à sua escolha';
  @override
  String get exportLogEmpty => 'O buffer do log de depuração está vazio';
  @override
  String get quickNoteUnset => 'Ainda não definida';
  @override
  String exportLogDone(Object target) =>
      'Log de depuração exportado para $target';
  @override
  String exportLogFailed(Object error) => 'Falha na exportação: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Nenhuma palavra inteira “$term” foi encontrada';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '$occurrences ocorrência(s) de “$term” substituída(s) em $notes '
      'nota(s)';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped nota(s) aberta(s) ignorada(s))';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Nenhuma palavra inteira exata “$term” '
      '${only == null ? 'encontrada' : 'encontrada em $only'}';
  @override
  String get replaceScopeWholeLibrary => 'toda a biblioteca';
  @override
  String replaceScopeNote(String note) => 'em $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'em 1 nota' : 'em $count notas';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 nota não pôde ser escrita)'
      : ' ($count notas não puderam ser escritas)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versão';
  @override
  String get changelogTitle => 'Registro de alterações';
  @override
  String get changelogEmpty => 'Nenhuma entrada de registro disponível';
  @override
  String get changelogProjectsNotice =>
      'Os projetos estão em pleno desenvolvimento: o seu funcionamento ainda '
      'pode mudar nas próximas atualizações.';

  @override
  String changelogWhatsNew(String version) => 'Novidades na versão $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Histórico';
  @override
  String get noteMenuTooltip => 'Ações da nota';
  @override
  String get historyCurrentVersion => 'Versão atual';
  @override
  String get historyCurrentSubtitle => 'A nota como está agora';
  @override
  String get historyToday => 'Hoje';
  @override
  String get historyYesterday => 'Ontem';
  @override
  String get historyReasonSession => 'antes de editar';
  @override
  String get historyReasonInterval => 'durante a edição';
  @override
  String get historyReasonRestore => 'antes de restaurar';
  @override
  String get historyReasonSync => 'antes de sincronizar';
  @override
  String get historyReasonReplace => 'antes de substituir';
  @override
  String get historyReasonExternal => 'alterada fora do Niman';
  @override
  String get historyReasonUnknown => 'recuperada';
  @override
  String get historySyncBase => 'base de sincronização';
  @override
  String get historyEmpty =>
      'Nenhuma versão ainda. O Niman guarda uma quando você começa a editar '
      'a nota e, depois, no máximo uma a cada poucos minutos enquanto você '
      'escreve.';
  @override
  String historyKept(int kept, int limit) => '$kept de $limit versões';
  @override
  String get historyBaseKept =>
      'A base de sincronização é mantida além do limite.';
  @override
  String get historyOff =>
      'O histórico está desativado nesta biblioteca '
      '(Configurações, Lixeira e cronologia).';
  @override
  String get historyKeepAction => 'Manter esta versão…';
  @override
  String get historyKeepTitle => 'Manter esta versão como';
  @override
  String historyKeptDone(String name) => 'Mantida como "$name"';
  @override
  String get historyReasonKept => 'mantida manualmente';
  @override
  String get historyKeptRelease => 'Deixar de manter';
  @override
  String get historyCompareTooltip => 'Comparar duas versões';
  @override
  String get historyCompareAction => 'Comparar';
  @override
  String get historyComparePick => 'Escolha duas versões para comparar';
  @override
  String get historyCompareVersionsSubtitle =>
      'O que mudou da versão mais antiga para a mais recente';
  @override
  String get historyLoadFailed => 'Não foi possível ler o histórico';
  @override
  String get historyCompareSubtitle => 'Comparada com a versão atual';
  @override
  String get historyTabChanges => 'Alterações';
  @override
  String get historyTabVersion => 'Versão';
  @override
  String get historyNoChanges => 'Mesmo texto da versão atual.';
  @override
  String get historyRestoreAction => 'Restaurar esta versão';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Restaurar a versão de $when?';
  @override
  String get historyRestoreConfirmBody =>
      'O texto atual é guardado antes no histórico, então você sempre pode '
      'voltar atrás.';
  @override
  String get historyRestoreConfirm => 'Restaurar';
  @override
  String historyRestored(String when) => 'Versão de $when restaurada';
  @override
  String get historyRestoreFailed => 'Não foi possível restaurar a versão';
  @override
  String get actionUndo => 'Desfazer';
  @override
  String diffLineRange(int start, int end) => 'Linhas $start–$end';
  @override
  String diffLineSingle(int line) => 'Linha $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 linha sem alterações' : '$count linhas sem alterações';
  @override
  String get historyTakeHunk => 'Restaurar aqui';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Restaurar 1 alteração' : 'Restaurar $count alterações';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'As alterações escolhidas voltam ao texto desta versão. A nota como está '
      'agora é guardada antes como versão, por isso podes desfazer.';
  @override
  String get historyNoteChangedReloaded =>
      'A nota mudou enquanto estavas aqui — a comparação foi atualizada.';
  @override
  String get historyVersionsTitle => 'Versões a manter';
  @override
  String get historyVersionsSubtitle => 'Para cada nota';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Nenhuma' : '$count';
  @override
  String get historyIntervalTitle => 'Nova versão no máximo a cada';
  @override
  String get historyIntervalSubtitle =>
      'Enquanto você escreve; começar a editar uma nota sempre guarda uma';
  @override
  String get historyIntervalOff => 'Nenhuma versão é guardada';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcrição';
  @override
  String get transcriptionModelTitle => 'Modelo';
  @override
  String get transcriptionModelNone => 'Nenhum';
  @override
  String get transcriptionLanguageTitle => 'Idioma';
  @override
  String get transcriptionLanguageSubtitle =>
      'O idioma falado nas suas gravações. Indicá-lo é mais preciso do que '
      'detectá-lo.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Igual ao app ($language)';
  @override
  String get transcriptionLanguageDetect => 'Detectar automaticamente';
  @override
  String get transcriptionModelsTitle => 'Modelos de transcrição';
  @override
  String transcriptionModelsUsed(String size) => '$size em uso';
  @override
  String get transcriptionModelsInstalled => 'Baixados';
  @override
  String get transcriptionModelsDownloading => 'Baixando';
  @override
  String get transcriptionModelsAvailable => 'Disponíveis';
  @override
  String get transcriptionModelsFooter =>
      'Os modelos ficam no armazenamento do app neste dispositivo. Eles não '
      'são copiados para a biblioteca nem sincronizados.';
  @override
  String get transcriptionModelDefault => 'Padrão';
  @override
  String get transcriptionModelSlow => 'Lento';
  @override
  String get transcriptionModelHintTiny => 'O mais rápido, o menos preciso';
  @override
  String get transcriptionModelHintBase =>
      'Bom equilíbrio entre velocidade e precisão';
  @override
  String get transcriptionModelHintSmall =>
      'Mais preciso, cerca de 3× mais lento';
  @override
  String get transcriptionModelHintMedium => 'Muito preciso, lento no celular';
  @override
  String get transcriptionModelHintLarge =>
      'O mais preciso, precisa de muita memória';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Excluir o modelo $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Isso libera $size. Você pode baixar o modelo de novo mais tarde.';
  @override
  String get downloadFailed =>
      'Falha no download. Verifique a conexão e tente novamente.';
  @override
  String get actionRetry => 'Tentar novamente';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Conexão perdida, tentando novamente…';
  @override
  String downloadPaused(String progress) => 'Pausado em $progress';
  @override
  String get actionResume => 'Retomar';
  @override
  String get audioTranscribe => 'Transcrever';
  @override
  String get audioTrim => 'Cortar';
  @override
  String get audioTrimWavOnly => 'Só é possível cortar clipes WAV';
  @override
  String get audioTrimFailed => 'Não foi possível cortar o clipe.';
  @override
  String get audioTrimReplaced => 'Substituído. O clipe antigo está no lixo.';
  @override
  String get audioTranscriptNote => 'Guardar a transcrição como nota';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name já existe. Substituir?';
  @override
  String get audioTranscriptNoteFailed => 'Não foi possível guardar a nota.';
  @override
  String get audioTranscribeUnsupported =>
      'Somente gravações WAV neste dispositivo';
  @override
  String get transcriptionQueued => 'Na fila';
  @override
  String get transcriptionPreparing => 'Preparando o áudio…';
  @override
  String transcriptionRunning(int percent) => 'Transcrevendo… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Baixando $model · $percent%';
  @override
  String get transcriptionSaved => 'Transcrição adicionada à descrição';
  @override
  String get transcriptionNoSpeech => 'Nenhuma fala reconhecida nesta gravação';
  @override
  String get transcriptionFailed => 'Falha na transcrição';
  @override
  String get transcriptionPickModelTitle => 'Escolha um modelo';
  @override
  String get transcriptionPickModelBody =>
      'A transcrição acontece neste dispositivo e a gravação nunca é enviada. '
      'O modelo é baixado uma única vez.';
  @override
  String get transcriptionPickModelAction => 'Baixar e transcrever';
  @override
  String get transcriptionModelRecommended => 'Recomendado';
  @override
  String get transcriptionExistingTitle => 'Esta gravação já tem uma descrição';
  @override
  String get transcriptionExistingBody =>
      'Substituí-la pela transcrição ou adicionar a transcrição abaixo?';
  @override
  String get transcriptionAppend => 'Adicionar abaixo';
  @override
  String get transcriptionReplace => 'Substituir';
  @override
  String get settingsSectionSync => 'Sincronização';
  @override
  String get syncNotConfigured => 'Não configurada para esta biblioteca';
  @override
  String get syncNeverSynced => 'Nunca sincronizada';
  @override
  String syncLastSynced(String when) => 'Sincronizada $when';
  @override
  String get syncRunning => 'Sincronizando…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteca $library';
  @override
  String get syncUrlLabel => 'Endereço da pasta';
  @override
  String get syncUrlRequired => 'Introduza o endereço do servidor';
  @override
  String get syncUrlHint =>
      'A pasta precisa existir. Copie o endereço como o servidor '
      'o mostra.';
  @override
  String get syncBackendWebdav => 'Servidor WebDAV';
  @override
  String get syncBackendFolder => 'Pasta local';
  @override
  String get syncFolderLabel => 'Pasta';
  @override
  String get syncFolderChoose => 'Escolher uma pasta…';
  @override
  String get syncFolderHint =>
      'Uma pasta deste dispositivo que outra ferramenta mantém sincronizada — '
      'Syncthing, Dropbox, OneDrive, Google Drive. A biblioteca sincroniza-se '
      'com ela como com um servidor.';
  @override
  String get syncFolderRequired => 'Escolha primeiro uma pasta';
  @override
  String get syncHttpWarning =>
      'Conexão sem criptografia: tudo bem em uma VPN ou na sua '
      'rede local.';
  @override
  String get syncUserLabel => 'Usuário';
  @override
  String get syncUserHint =>
      'Deixe em branco se o servidor não pedir credenciais.';
  @override
  String get syncPasswordLabel => 'Senha';
  @override
  String get syncPasswordHint =>
      'Guardada no chaveiro deste dispositivo, nunca nos '
      'arquivos da biblioteca.';
  @override
  String get syncPasswordKeepHint =>
      'Deixe em branco para manter a senha salva.';
  @override
  String get syncShowPassword => 'Mostrar senha';
  @override
  String get syncHidePassword => 'Ocultar senha';
  @override
  String get syncTestAction => 'Testar conexão';
  @override
  String get syncTesting => 'Testando…';
  @override
  String get syncRetargetWarning =>
      'Com um novo endereço ou usuário, a próxima sincronização '
      'recomeça como primeira sincronização.';
  @override
  String get syncTestOk => 'A conexão funciona';
  @override
  String get syncModeFull => 'Modo completo';
  @override
  String get syncModeCompatible => 'Modo compatível';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Leitura, gravação e exclusão';
  @override
  String get syncCapEtags => 'Impressões digitais dos arquivos (ETags)';
  @override
  String get syncCapNoEtags => 'Sem impressões digitais dos arquivos (ETags)';
  @override
  String get syncCapNoEtagsDetail =>
      'Compara tamanho e data; baixa de novo em caso de dúvida';
  @override
  String get syncCapGuarded => 'Gravações protegidas';
  @override
  String get syncCapUnguarded => 'Gravações não protegidas';
  @override
  String get syncCapUnguardedDetail =>
      'Verifica o arquivo no servidor logo antes de gravar';
  @override
  String get syncCapMove => 'Renomeia sem enviar de novo';
  @override
  String get syncCapNoMove => 'Sem renomear no servidor';
  @override
  String get syncCapNoMoveDetail =>
      'Renomear vira uma exclusão e um novo envio';
  @override
  String get syncCompatibleNote =>
      'No modo compatível a sincronização funciona igual, com '
      'algumas requisições a mais.';
  @override
  String get syncTestInvalidUrl => 'Endereço inválido';
  @override
  String get syncTestInvalidUrlHint =>
      'Digite um endereço http:// ou https://, sem usuário nem '
      'senha nele.';
  @override
  String get syncTestOffline => 'Servidor inacessível';
  @override
  String get syncTestOfflineHint =>
      'A VPN está ligada? Um endereço 10.x ou 192.168.x só '
      'funciona a partir da mesma rede.';
  @override
  String get syncTestAuth => 'Usuário ou senha recusados';
  @override
  String get syncTestAuthHint => 'Verifique os dados e teste de novo.';
  @override
  String get syncTestNotFound => 'A pasta não existe';
  @override
  String get syncTestNotFoundHint =>
      'Crie-a no servidor ou corrija o endereço.';
  @override
  String get syncTestUnsupported => 'Não é uma pasta WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'O servidor responde, mas não como WebDAV.';
  @override
  String get syncTestFailed => 'O teste não funcionou';
  @override
  String get syncSaveFailed =>
      'As definições não foram guardadas: não foi possível guardar a '
      'palavra-passe aqui.';
  @override
  String get syncTestCertificate => 'O certificado não é de confiança';
  @override
  String get syncTestCertificateHint =>
      'Não é possível verificar o certificado. Confie nele apenas se a sua '
      'impressão digital corresponder à que o servidor mostra.';
  @override
  String get syncCertTrustTitle => 'Confiar neste certificado?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Não é possível verificar o certificado de $host.\n\nImpressão '
      'digital SHA-256:\n$fingerprint\n\nConfie nele apenas se for o '
      'certificado que espera. O Niman aceita apenas este certificado '
      'para este destino e nenhum outro.';
  @override
  String get syncCertTrustAction => 'Confiar neste certificado';
  @override
  String get syncCertTrustedTitle => 'Certificado de confiança';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Esquecer este certificado?';
  @override
  String get syncCertForgetBody =>
      'Este destino é testado de novo contra o armazenamento de certificados '
      'do dispositivo e um certificado autoassinado terá de ser confirmado '
      'mais uma vez. Nada mais muda.';
  @override
  String get syncCertForgetAction => 'Esquecer';
  @override
  String get syncNowAction => 'Sincronizar agora';
  @override
  String get syncSectionServer => 'Servidor';
  @override
  String get syncServerRow => 'Endereço, usuário e senha';
  @override
  String get syncRetestTitle => 'Testar o servidor de novo';
  @override
  String syncProbedAgo(String when) => 'Último teste $when';
  @override
  String get syncDisconnectTitle => 'Desconectar esta biblioteca';
  @override
  String get syncDisconnectSubtitle =>
      'Os arquivos continuam aqui e no servidor';
  @override
  String get syncDisconnectConfirmTitle => 'Desconectar a sincronização?';
  @override
  String get syncDisconnectConfirmBody =>
      'Esta biblioteca deixa de sincronizar neste dispositivo. '
      'Nenhum arquivo é excluído, nem aqui nem no servidor. Se '
      'você conectá-la de novo, a primeira sincronização '
      'recomeça do zero.';
  @override
  String get syncDisconnectConfirm => 'Desconectar';
  @override
  String get syncFirstTitle => 'Primeira sincronização';
  @override
  String get syncFirstIntro =>
      'A biblioteca foi comparada com a pasta no servidor:';
  @override
  String get syncFirstUpload => 'Para enviar';
  @override
  String get syncFirstDownload => 'Para baixar';
  @override
  String get syncFirstBoth => 'Nos dois lados';
  @override
  String get syncFirstBothHint =>
      'Idênticos: sem transferência. Diferentes: a resolver';
  @override
  String get syncFirstNoDelete =>
      'A primeira sincronização não exclui nada, nem aqui nem no '
      'servidor.';
  @override
  String get syncStartAction => 'Iniciar';
  @override
  String syncMassTrashTitle(int count) =>
      'Mover $count arquivos para a lixeira?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count dos $total arquivos sincronizados estão faltando '
      'no servidor. Isso geralmente indica um endereço errado, '
      'um disco do NAS não montado ou uma pasta esvaziada por '
      'engano.';
  @override
  String get syncMassTrashHint =>
      'Se você realmente os excluiu em outro dispositivo, '
      'confirme: aqui eles vão para a lixeira.';
  @override
  String get syncMassTrashConfirm => 'Mover para a lixeira';
  @override
  String syncMassDeleteTitle(int count) =>
      'Excluir $count arquivos do servidor?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count dos $total arquivos sincronizados estão faltando '
      'aqui. Se você não os excluiu, cancele e verifique a pasta '
      'da biblioteca.';
  @override
  String get syncMassDeleteConfirm => 'Excluir do servidor';
  @override
  String get syncStageConnecting => 'Conectando ao servidor…';
  @override
  String get syncStageComparing => 'Comparando com o servidor…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sincronizando · $done de $total';
  @override
  String get syncStatusWarnings => 'Sincronizada com avisos';
  @override
  String syncConflictsHeader(int count) =>
      'Alterados aqui e no servidor · $count';
  @override
  String get syncConflictHint => 'Nenhuma das versões foi alterada';
  @override
  String get syncResolveAction => 'Resolver';
  @override
  String syncFailuresHeader(int count) => 'Não sincronizados · $count';
  @override
  String get syncFailuresHint => 'Nova tentativa na próxima sincronização';
  @override
  String get syncAbortAuth => 'Senha recusada pelo servidor';
  @override
  String get syncAbortMissingPassword => 'Nenhuma senha salva';
  @override
  String get syncAbortOffline => 'Servidor inacessível';
  @override
  String get syncAbortRemoteMissing => 'A pasta no servidor não existe mais';
  @override
  String get syncAbortUnsupported => 'O servidor não funciona mais como WebDAV';
  @override
  String get syncAbortFailed => 'A sincronização não funcionou';
  @override
  String get syncAbortNotConfirmed => 'Sincronização cancelada';
  @override
  String get syncAbortNothingTouched =>
      'Nenhum arquivo foi alterado. Suas alterações ficam aqui '
      'até a próxima sincronização bem-sucedida.';
  @override
  String syncLastSuccess(String when) =>
      'Última sincronização bem-sucedida $when';
  @override
  String get syncNoSuccessYet => 'Nenhuma sincronização bem-sucedida ainda';
  @override
  String get syncUpdatePasswordAction => 'Atualizar senha';
  @override
  String get syncRetryAction => 'Tentar de novo';
  @override
  String get syncOpenSettingsAction => 'Configurações';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sincronizada · 1 arquivo excluído em outro lugar está na '
            'lixeira'
      : 'Sincronizada · $count arquivos excluídos em outro lugar '
            'estão na lixeira';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Sincronizada · 1 conflito a resolver'
      : 'Sincronizada · $count conflitos a resolver';
  @override
  String get syncShowAction => 'Mostrar';
  @override
  String get syncConflictTitle => 'Resolver conflito';
  @override
  String get syncConflictBinary =>
      'Não é um arquivo de texto: escolha qual cópia manter.';
  @override
  String get syncConflictKeepNote =>
      'A cópia que você não mantiver fica no histórico da nota.';
  @override
  String get syncKeepLocal => 'Manter a deste dispositivo';
  @override
  String get syncKeepRemote => 'Manter a do servidor';
  @override
  String get syncConflictLoadFailed => 'Não foi possível ler as duas versões';
  @override
  String get syncResolveFailed => 'Não foi possível resolver o conflito';
  @override
  String get syncResolved => 'Conflito resolvido';
  @override
  String get syncConflictMoved =>
      'Uma das versões mudou entretanto: o conflito foi lido de novo, escolha '
      'outra vez.';
  @override
  String get syncSectionWhen => 'Quando sincronizar';
  @override
  String get syncAutoTitle => 'Automaticamente';
  @override
  String get syncAutoSubtitle => 'Após as alterações, ao abrir e em intervalos';
  @override
  String get syncIntervalTitle => 'Verificar o servidor a cada';
  @override
  String get syncIntervalSubtitle => 'Só com o app aberto';
  @override
  String get syncIntervalDialogBody =>
      'Para ver as alterações feitas em outros dispositivos enquanto o app '
      'está aberto. Com “Nunca”, só após as alterações e ao abrir.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minuto' : '$count minutos';
  @override
  String get syncIntervalNever => 'Nunca';
  @override
  String get syncWifiOnlyTitle => 'Só com Wi-Fi';
  @override
  String get syncWifiOnlySubtitle => 'Nos dados móveis, sincronizar só à mão';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 alteração esperando' : '$count alterações esperando';
  @override
  String syncRetryIn(String wait) => 'nova tentativa em $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Esperando o Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Esperando uma conexão';
  @override
  String get syncMobileDataHint =>
      '“Sincronizar agora” usa dados móveis mesmo assim.';
  @override
  String get syncQueueKeptHint =>
      'As alterações ficam aqui, mesmo se você fechar o app, e saem sozinhas '
      'quando o servidor responde.';
  @override
  String get syncAutoPaused => 'Sincronização automática pausada';
  @override
  String get syncPausedAuthHint =>
      'Ela continua quando você atualiza a senha ou sincroniza à mão.';
  @override
  String get syncPausedServerHint =>
      'Ela continua quando você corrige o endereço ou sincroniza à mão.';
  @override
  String get syncPausedConfirmHint =>
      '“Sincronizar agora” mostra o que seria removido e pergunta antes.';
  @override
  String get syncNeedsConfirmation => 'Esperando sua confirmação';
  @override
  String get syncMergeIntro =>
      'As alterações que não se sobrepõem já estão unidas; escolha o que '
      'manter onde elas se sobrepõem.';
  @override
  String get syncMergeClean =>
      'As duas versões se unem sozinhas: nada se sobrepõe.';
  @override
  String get syncMergeNoBase =>
      'Não há uma versão comum para juntar: escolha em cada ponto onde as '
      'duas cópias diferem.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Sobreposição $index de $total';
  @override
  String get syncMergeFromLocal => 'Deste dispositivo';
  @override
  String get syncMergeFromRemote => 'Do servidor';
  @override
  String get syncMergeRemovedLines => 'Linhas removidas';
  @override
  String get syncMergeAbsentLines => 'Não está nesta cópia';
  @override
  String get syncMergeKeepLocal => 'As minhas';
  @override
  String get syncMergeKeepRemote => 'Do servidor';
  @override
  String get syncMergeKeepBoth => 'Ambas';
  @override
  String get syncMergeSave => 'Salvar a união';
  @override
  String get syncMergeKeepWhole => 'Ou mantenha uma cópia inteira';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Ignorar';
  @override
  String get welcomeNext => 'Seguinte';
  @override
  String get welcomeBack => 'Voltar';
  @override
  String get welcomeStart => 'Começar a escrever';
  @override
  String get welcomeClose => 'Fechar';
  @override
  String get welcomeNotesTitle => 'As tuas notas são ficheiros';
  @override
  String get welcomeNotesBody =>
      'Uma nota é um ficheiro .md, nas pastas que escolhes. Sem conta e '
      'sem um formato nosso: continuam a ser tuas mesmo sem o Niman, e '
      'sincronizam com o teu servidor.';
  @override
  String get welcomeModesTitle => 'Escreve como preferires';
  @override
  String get welcomeModesBody =>
      'Vê a nota já formatada enquanto a escreves, ou escreve o seu '
      'Markdown. Com [[ ligas outra nota; as fórmulas e os diagramas '
      'desenham-se sozinhos.';
  @override
  String get welcomeKindsTitle => 'Uma nota pode ser mais';
  @override
  String get welcomeKindsBody =>
      'Uma lista de compras, um quadro, um baralho de cartões, uma '
      'apresentação. Muda a forma de a ver: o ficheiro continua a ser '
      'uma nota.';
  @override
  String get welcomeWorkTitle => 'Leva adiante algo grande';
  @override
  String get welcomeWorkBody =>
      'Um projeto junta um romance, um curso, uma tese ou um software. '
      'Num quadro branco dispões notas e imagens e ligas tudo com setas.';
  @override
  String get welcomeReadTitle => 'Lê e estuda';
  @override
  String get welcomeReadBody =>
      'Os PDF, os livros e as bandas desenhadas abrem onde os deixaste. '
      'O que destacas vai para uma nota, e pode tornar-se cartões para '
      'rever.';
  @override
  String get welcomeDaysTitle => 'Segue o fio dos teus dias';
  @override
  String get welcomeDaysBody =>
      'Tarefas com prazos e lembretes, uma nota por dia no diário, os '
      'eventos no calendário. O Início reúne o que precisas hoje.';
  @override
  String get welcomeQuestionTitle => 'Já escreveste Markdown antes?';
  @override
  String get welcomeQuestionNote =>
      'Isto só define como a app arranca. Podes ligar ou desligar '
      'qualquer editor em Configurações → Editor a qualquer '
      'momento.';
  @override
  String get welcomeAnswerNone => 'Nunca';
  @override
  String get welcomeAnswerNoneHint =>
      'O editor ao vivo, e a fonte Markdown não é oferecida até a '
      'ligares.';
  @override
  String get welcomeAnswerSome => 'Um pouco';
  @override
  String get welcomeAnswerSomeHint =>
      'O editor ao vivo abre as notas; a fonte Markdown está a um '
      'interruptor.';
  @override
  String get welcomeAnswerFluent => 'Sempre';
  @override
  String get welcomeAnswerFluentHint => 'A fonte Markdown, como a app vem.';
  @override
  String get welcomeTourOffer => 'Mostra-me a app';
  @override
  String get welcomeTourOfferNote =>
      'A visita começa quando a tua primeira biblioteca estiver '
      'aberta, e aponta aos controlos reais.';
  @override
  String get welcomeDeckCommand => 'O que o Niman sabe fazer';
  @override
  String get welcomeTourCommand => 'Fazer a visita';
  @override
  String get tourDone => 'Concluído';
  @override
  String get tourOfferTitle => 'Dou-te uma volta?';
  @override
  String get tourOfferBody =>
      'Uns passos pela app, apontando aos controlos reais. Podes '
      'parar em qualquer passo e retomá-lo depois na paleta de '
      'comandos.';
  @override
  String get tourOfferYes => 'Mostra-me';
  @override
  String get tourOfferNo => 'Agora não';
  @override
  String get tourTreeTitle => 'A tua biblioteca';
  @override
  String get tourTreeBody =>
      'Esta é a pasta que escolheste, pasta a pasta. Tudo o que '
      'fizeres a um ficheiro fora do Niman aparece aqui assim que '
      'chega.';
  @override
  String get tourCreateTitle => 'Criar uma nota';
  @override
  String get tourCreateBody =>
      'Notas, listas, notas de voz, modelos, pastas e a nota rápida '
      'começam todos aqui.';
  @override
  String get tourNoteTitle => 'Uma nota de cada vez';
  @override
  String get tourNoteBody =>
      'A nota no ecrã; as que abriste ficam em separadores por '
      'cima, e um segundo painel pode abrir ao lado numa janela '
      'larga.';
  @override
  String get tourModesTitle => 'Três formas de escrever';
  @override
  String get tourModesBody =>
      'Escreve a fonte Markdown, escreve-a como se lê, ou lê-a — '
      'este interruptor é por nota, e a definição da biblioteca '
      'decide o que abre.';
  @override
  String get tourToolbarTitle => 'A barra de ferramentas';
  @override
  String get tourToolbarBody =>
      'Formatação na linha em que estás, e as mesmas ações com o '
      'botão direito. Cada construção que o Niman lê está na cola.';
  @override
  String get tourCheatsheetTitle => 'Cada construção, escrita ao lado';
  @override
  String get tourCheatsheetBody =>
      'Esta é a cola. Cada exemplo pode ser copiado, e Inserir '
      'põe-no na nota que tens aberta.';
  @override
  String get tourCheatsheetOpen => 'Abri-la';
  @override
  String get tourDockTitle => 'Estrutura, tags, histórico';
  @override
  String get tourDockBody =>
      'A estrutura da nota, as suas tags e as suas versões '
      'passadas, ao lado. No telemóvel o menu da nota abre os '
      'mesmos três.';
  @override
  String get tourLibraryTitle => 'O menu da biblioteca';
  @override
  String get tourLibraryBody =>
      'A tua biblioteca tem o nome no topo da barra. O seu menu abre '
      'outra biblioteca, mostra a sincronização, importa uma pasta e '
      'fecha esta.';
  @override
  String get tourPlacesBody =>
      'Início, Notas, Tarefas, Diário, Livros, Estudo, Projetos e '
      'Estatísticas, cada um com o seu nome. Um clique direito num deles '
      'abre o seu menu: abri-lo ao lado das tuas notas, ou ocultá-lo da '
      'barra.';
  @override
  String get tourBarBody =>
      'Os quatro lugares que mais usas; Configurações → Navegação '
      'escolhe-os. Os outros ficam em Mais.';
  @override
  String get tourColumnTitle => 'Uma coluna para cada lugar';
  @override
  String get tourColumnBody =>
      'Junto das notas, cada lugar tem a sua própria coluna: a árvore de '
      'Notas, as vistas de Tarefas, o mês do Diário, as estantes de '
      'Livros, os baralhos de Estudo. Premir o lugar em que estás '
      'mostra-a ou oculta-a.';
  @override
  String get tourSearchBody =>
      'Notas, tarefas, comandos e configurações numa só pesquisa: escreve '
      'para saltar para um, ou para o executar.';
  @override
  String get tourCreatePhoneBody =>
      'O + abre a folha Novo: uma nota, uma tarefa, um evento, a entrada '
      'de hoje do diário e o resto. Mantido premido, faz o que é próprio '
      'do lugar.';
  @override
  String get tourMoreBody =>
      'Os lugares que a barra deixa de fora, depois a biblioteca — '
      'trocar, sincronização, importar, lixeira — e as Configurações.';
  @override
  String get tourNotePhoneBody =>
      'A nota no ecrã. As notas que abriste ficam abertas: o número na '
      'sua barra abre a lista.';
  @override
  String welcomePageOf(int page, int of) => '$page de $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Marcar as caixas aninhadas';
  @override
  String get cascadeChecklistSubtitle =>
      'Marcar uma caixa marca as que estão aninhadas por baixo. '
      'Desmarcá-la deixa-as como estão.';
  @override
  String get linkPreviewTitle => 'Pré-visualizar links';
  @override
  String get linkPreviewSubtitle =>
      'Passe o rato sobre um link na leitura, ou mantenha Ctrl (⌘ no Mac) '
      'sobre um no editor, para ver a nota para a qual ele aponta num '
      'cartão pequeno. Num ecrã tátil, mantenha premido um link na leitura.';
  @override
  String get linkPreviewOpen => 'Abrir';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Reconstruir o índice';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Quis dizer $fix?';
  @override
  String get templateHintNoFix =>
      'Nenhuma correção sugerida — o texto fica como está escrito.';
  @override
  String get templateHintFixAction => 'Corrigir';
  @override
  String get templateHintDismissAction => 'Dispensar';
  @override
  String templateProblems(int count) =>
      count == 1 ? '1 problema neste modelo' : '$count problemas neste modelo';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Títulos em $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blocos em $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Títulos em toda a biblioteca';
  @override
  String get wikilinkBlocksEverywhere => 'Blocos em toda a biblioteca';
  @override
  String wikilinkPlacesIn(String named) => 'Localizações em $named';
  @override
  String get wikilinkThisNote => 'esta nota';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Nenhum título corresponde a “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Nenhum bloco corresponde a “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Nenhuma nota corresponde a “$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Nenhum ficheiro corresponde a «$query».';
  @override
  String get wikilinkNoHeading => 'esta nota não tem um título com esse nome';
  @override
  String get wikilinkNoBlock => 'esta nota não tem um bloco com esse id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'nenhuma nota da biblioteca tem um título assim';
  @override
  String get wikilinkNoBlockAnywhere =>
      'nenhuma nota da biblioteca tem um bloco com esse id';
  @override
  String get wikilinkNoNote => 'nada na biblioteca tem esse nome ou alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Uma página escolhe-se, não se nomeia de uma lista: escreve o seu '
      'número.';
  @override
  String get wikilinkFooterMove => 'mover';
  @override
  String get wikilinkFooterOr => 'ou';
  @override
  String get wikilinkFooterInsert => 'inserir';
  @override
  String get wikilinkFooterClose => 'fechar';
  @override
  String get suggesterPageHint => 'escreve um número';
  @override
  String get suggesterChapterHint => 'nomeia um ficheiro do livro';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'chavetas de abertura sem fecho: nada fecha este marcador';
  @override
  String get templateProblemEmptyPlaceholder =>
      'marcador vazio: não há nenhum nome entre as chavetas';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'marcador desconhecido “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” não tem etiqueta: não pergunta nada, e o marcador fica como '
      'está';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” não tem nome: não conta nada, e o marcador fica como está';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” não aceita filtros: o cursor não é colocado, e o marcador fica '
      'como está';
  @override
  String get templateProblemUnclosedQuote =>
      'aspas sem fechar no formato da data: tudo o que se segue é lido como '
      'texto normal';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'token de data desconhecido “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'filtro vazio: não há nenhum nome depois do “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” desloca uma data: só $formats aceitam um deslocamento, e só '
      'antes de qualquer outro filtro';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” não é um deslocamento de data: um deslocamento é um número e '
      'uma unidade, como “+7d” ou “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” alinha-se a $units, não a “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” precisa de um número para a sua largura, e “$argument” não o '
      'é';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtro desconhecido “$name”';
  @override
  String get diagramTitle => 'Diagrama';

  @override
  String get fullScreen => 'Tela cheia';
  @override
  String get commandInsertDiagram => 'Inserir diagrama…';

  @override
  String get toolbarDiagram => 'Diagrama';

  @override
  String diagramAllKinds(int count) => 'Todos os $count tipos';

  @override
  String get diagramCommonKinds => 'Tipos comuns';

  @override
  String diagramOpensBuilder(String kind) => '$kind, abre o construtor';

  @override
  String diagramInsertsStarter(String kind) =>
      '$kind, insere um modelo inicial';

  @override
  String get diagramKindFlowchart => 'Fluxograma';

  @override
  String get diagramHintFlowchart => 'Passos e decisões';

  @override
  String get diagramKindSequence => 'Sequência';

  @override
  String get diagramHintSequence => 'Mensagens por ordem';

  @override
  String get diagramKindPie => 'Circular';

  @override
  String get diagramHintPie => 'Partes de um todo';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Tarefas por datas';

  @override
  String get diagramKindMindMap => 'Mapa mental';

  @override
  String get diagramHintMindMap => 'Ideias em torno da raiz';

  @override
  String get diagramKindTimeline => 'Cronologia';

  @override
  String get diagramHintTimeline => 'Eventos por ordem';

  @override
  String get diagramKindClass => 'Classes';

  @override
  String get diagramHintClass => 'Tipos e relações';

  @override
  String get diagramKindState => 'Estados';

  @override
  String get diagramHintState => 'Estados e transições';

  @override
  String get diagramKindEr => 'Entidade-relação';

  @override
  String get diagramHintEr => 'Entidades e relações';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Pessoas e sistemas';

  @override
  String get diagramKindRequirement => 'Requisitos';

  @override
  String get diagramHintRequirement => 'Necessidades e respostas';

  @override
  String get diagramKindJourney => 'Jornada do utilizador';

  @override
  String get diagramHintJourney => 'Como correu uma tarefa';

  @override
  String get diagramKindGitGraph => 'Gráfico Git';

  @override
  String get diagramHintGitGraph => 'Ramos e commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Cartões em colunas';

  @override
  String get diagramKindQuadrant => 'Quadrante';

  @override
  String get diagramHintQuadrant => 'Pontos em dois eixos';

  @override
  String get diagramKindXyChart => 'Gráfico XY';

  @override
  String get diagramHintXyChart => 'Barras e linhas';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Fluxos entre nós';

  @override
  String get diagramKindBlock => 'Blocos';

  @override
  String get diagramHintBlock => 'Blocos numa grelha';

  @override
  String get diagramKindPacket => 'Pacote';

  @override
  String get diagramHintPacket => 'Campos por bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Curvas sobre eixos';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Uma árvore em áreas';

  @override
  String get diagramKindArchitecture => 'Arquitetura';

  @override
  String get diagramHintArchitecture => 'Serviços e ligações';

  @override
  String get commandExpandSelection => 'Expandir seleção';

  @override
  String get commandShrinkSelection => 'Reduzir seleção';

  @override
  String get commandGoToHeading => 'Ir para o título';

  @override
  String get commandGoToLine => 'Ir para a linha';

  @override
  String get commandNextHeading => 'Título seguinte';

  @override
  String get commandPreviousHeading => 'Título anterior';

  @override
  String get commandToggleFold => 'Alternar dobra';

  @override
  String get commandFoldAll => 'Dobrar tudo';

  @override
  String get commandUnfoldAll => 'Desdobrar tudo';

  @override
  String goToLineHint(int line, int lines) =>
      'Linha $line de $lines. Digite um número de linha ou linha:coluna.';

  @override
  String get commandInsertTemplate => 'Inserir modelo';
  @override
  String get commandInsertColumns => 'Inserir colunas';

  @override
  String get commandInsertEisenhower => 'Inserir matriz de Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matriz de Eisenhower';

  @override
  String get commandInsertMindMap => 'Inserir mapa mental';

  @override
  String get commandConvertListToMindMap => 'Converter lista em mapa mental';
  @override
  String get commandMoveLineUp => 'Mover linha para cima';
  @override
  String get commandMoveLineDown => 'Mover linha para baixo';
  @override
  String get commandDuplicateLineUp => 'Duplicar linha para cima';
  @override
  String get commandDuplicateLineDown => 'Duplicar linha para baixo';
  @override
  String get commandDeleteLine => 'Eliminar linha';
  @override
  String get commandInsertLineBelow => 'Inserir linha abaixo';
  @override
  String get commandInsertLineAbove => 'Inserir linha acima';
  @override
  String get commandSelectLine => 'Selecionar linha';

  @override
  String get commandFormatTable => 'Formatar tabela';
  @override
  String get commandGoToMatchingBracket => 'Ir para o parêntese correspondente';
  @override
  String get commandToggleComment => 'Alternar comentário';
  @override
  String get commandJoinLines => 'Juntar linhas';
  @override
  String get commandUpperCase => 'Transformar em maiúsculas';
  @override
  String get commandLowerCase => 'Transformar em minúsculas';
  @override
  String get commandTitleCase => 'Transformar em formato de título';
  @override
  String get commandSortLinesAscending => 'Ordenar linhas por ordem crescente';
  @override
  String get commandSortLinesDescending =>
      'Ordenar linhas por ordem decrescente';
  @override
  String get toolMindMapSubtitle =>
      'Substitui a lista no cursor por um mapa mental';

  @override
  String get toolMindMapNeedsList => 'O cursor não está numa lista';

  @override
  String get toolEisenhowerSubtitle =>
      'Uma grelha de tarefas urgentes e importantes';

  @override
  String get eisenhowerUrgent => 'Urgente';

  @override
  String get eisenhowerNotUrgent => 'Não urgente';

  @override
  String get eisenhowerImportant => 'Importante';

  @override
  String get eisenhowerNotImportant => 'Não importante';

  @override
  String get toolNeedsEditor => 'A nota não está aberta no editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Reconhecimento de texto';

  @override
  String get ocrIntro =>
      'Lê o texto de PDFs digitalizados e imagens em uma nota ao '
      'lado deles. Tudo roda neste dispositivo: o mecanismo e cada '
      'idioma são baixados uma única vez, quando necessários pela '
      'primeira vez.';

  @override
  String get ocrEngineTitle => 'Mecanismo';

  @override
  String get ocrEngineSystem => 'Biblioteca do sistema';

  @override
  String get ocrEngineBundled => 'Incluído no app';

  @override
  String get ocrEngineUnavailable => 'Nenhum mecanismo para este dispositivo';

  @override
  String get ocrEngineDeleteTitle => 'Excluir o mecanismo?';

  @override
  String get ocrQualityTitle => 'Qualidade';

  @override
  String get ocrQualityFast => 'Rápida';

  @override
  String get ocrQualityBest => 'Melhor';

  @override
  String get ocrQualityHint =>
      'Rápida: 1–4 MB por idioma, ágil em qualquer dispositivo. '
      'Melhor: 10–15 MB por idioma, mais precisa em digitalizações '
      'difíceis, de duas a três vezes mais lenta. Cada qualidade '
      'tem seus próprios idiomas.';

  @override
  String get ocrLanguageTitle => 'Idioma padrão';

  @override
  String get ocrAlsoTitle => 'Segundo idioma';

  @override
  String get ocrAlsoSubtitle => 'Para páginas que misturam dois idiomas';

  @override
  String get ocrAlsoNone => 'Nenhum';

  @override
  String ocrOnDevice(String size) => 'Neste dispositivo · $size';

  @override
  String get ocrOtherLanguages => 'Outros idiomas';

  @override
  String ocrSearchLanguages(int count) => 'Pesquisar entre $count idiomas';

  @override
  String get ocrLanguageDefault => 'Padrão';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Excluir $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Isso libera $size. O arquivo será baixado de novo quando o '
      'reconhecimento de texto precisar dele.';

  @override
  String get ocrRecognizeAction => 'Reconhecer o texto';

  @override
  String get ocrPagesTitle => 'Páginas';

  @override
  String ocrPagesAll(int count) => 'Todas as $count';

  @override
  String ocrPagesThis(int page) => 'Esta página ($page)';

  @override
  String get ocrPagesFrom => 'De';

  @override
  String get ocrPagesTo => 'a';

  @override
  String get ocrSavedAs => 'Salvo como';

  @override
  String get ocrSavedAsHint =>
      'Uma nota ao lado do arquivo, uma seção por página. A '
      'pesquisa a encontra como qualquer nota.';

  @override
  String get ocrPdfHasText =>
      'Este PDF já contém texto: talvez não seja preciso reconhecê-lo.';

  @override
  String ocrNeedsDownload(String size) => 'Antes, um download de $size';

  @override
  String get ocrNeedsDownloadHint => 'Só uma vez: depois funciona offline.';

  @override
  String get ocrDownloadAndRecognize => 'Baixar e reconhecer';

  @override
  String ocrRecognizing(int page, int total) =>
      'Reconhecendo p. $page de $total';

  @override
  String get ocrPreparing => 'Baixando o que o reconhecimento precisa…';

  @override
  String ocrRecognized(int words) => 'Texto reconhecido · $words palavras';

  @override
  String get ocrOpenText => 'Abrir o texto';

  @override
  String get ocrFailed => 'O reconhecimento de texto falhou';

  @override
  String get commandNeedOcrFile => 'Precisa de um PDF ou uma imagem na tela';

  @override
  String get ocrTextTitle => 'Texto';

  @override
  String get ocrScanTitle => 'Digitalização';

  @override
  String get ocrOpenAsNote => 'Abrir como nota';

  @override
  String get ocrShowText => 'Mostrar o texto';

  @override
  String get ocrHideText => 'Ocultar o texto';

  @override
  String get ocrCopyText => 'Copiar';
  @override
  String get ocrAreaTitle => 'Texto reconhecido';
  @override
  String get ocrAreaAction => 'Texto de uma área';
  @override
  String get ocrAreaNothing => 'Nenhum texto encontrado.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page: $lines linhas perderam o lugar na digitalização. '
      'Ali as anotações valem para a página inteira.';

  @override
  String ocrRecognizeAgain(int page) => 'Reconhecer a p. $page de novo';

  @override
  String get captureWebPage => 'Capturar página da web';

  @override
  String get capturePageField => 'Página';

  @override
  String get captureFromClipboard => 'Obtida da área de transferência.';

  @override
  String get captureInvalidUrl =>
      'Um endereço da web começa com http:// ou https://.';

  @override
  String get captureRead => 'Ler';

  @override
  String get captureDownloading => 'Baixando…';

  @override
  String captureDownloaded(String size) => 'Baixada · $size';

  @override
  String captureFewWords(int words) => 'Só foram encontradas $words palavras';

  @override
  String get captureRunningBrowser => 'Executando a página em um navegador…';

  @override
  String get captureBrowserPrivacy =>
      'O navegador roda oculto, com um perfil próprio que é apagado depois: '
      'seu navegador e os logins dele não são tocados.';

  @override
  String get captureReadInBrowser =>
      'Lida depois de executar a página em um navegador';

  @override
  String get captureNoArticle =>
      'Nenhum artigo encontrado: a nota mantém o título, a descrição e o link.';

  @override
  String get captureTitleField => 'Título';

  @override
  String get captureFolderField => 'Pasta';

  @override
  String get captureAddTag => 'Adicionar uma tag';

  @override
  String get capturePreview => 'Pré-visualização';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words palavras · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Baixar as $count imagens em $folder/';

  @override
  String get captureRemoved => 'Removido';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts e $styles estilos';

  @override
  String get captureRemovedMenu => 'O menu de navegação';

  @override
  String get captureRemovedBanner => 'Um aviso de cookies';

  @override
  String captureRemovedAround(int words) =>
      'O resto da página · $words palavras';

  @override
  String get captureSaveNote => 'Salvar nota';

  @override
  String get captureSaving => 'Salvando…';

  @override
  String captureUnreadableNotice(String url) =>
      'O Niman não conseguiu ler esta página: ela só mostra o texto depois '
      'de um login ou de um script que não pôde ser executado. [Abra o '
      'link](<$url>) para lê-la.';

  @override
  String get captureFailScheme =>
      'Só é possível capturar páginas http e https.';

  @override
  String get captureFailRedirects => 'A página redireciona vezes demais.';

  @override
  String get captureFailTimeout => 'A página não respondeu a tempo.';

  @override
  String get captureFailTooLarge => 'A página tem mais de 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Isto não é uma página da web: é um arquivo, um PDF ou uma imagem.';

  @override
  String captureFailStatus(String code) =>
      'O site respondeu com um erro ($code).';

  @override
  String get captureFailNetwork =>
      'Não foi possível acessar a página: verifique a conexão.';

  @override
  String get captureDropHint => 'Solte para capturar esta página';

  @override
  String get captureDropDetail => 'A janela de captura abre com ela.';

  @override
  String get captureSaveToNiman => 'Salvar no Niman';

  @override
  String get captureBackgroundHint =>
      'Você volta ao navegador; uma notificação avisa quando a nota estiver '
      'pronta.';

  @override
  String get captureAppendToNote => 'Adicionar a uma nota';

  @override
  String get captureAppend => 'Adicionar';

  @override
  String captureReadingHost(String host) => 'Lendo $host…';

  @override
  String captureSavedTitle(String title) => 'Salvo: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words palavras · $images imagens';

  @override
  String get captureSavedUnreadable => 'Salvo sem o artigo';

  @override
  String captureUnreadableBody(String host) =>
      'Não foi possível ler $host: título, descrição e link mantidos';

  @override
  String captureQuoteAdded(String note) => 'Citação adicionada a $note';

  @override
  String captureQuoteFrom(String title) => 'de “$title”';

  @override
  String captureFailedTitle(String host) => 'Não foi possível capturar $host';

  @override
  String get captureShowFolder => 'Mostrar pasta';

  @override
  String get captureOpen => 'Abrir';

  @override
  String get captureQuote => 'Citação';

  @override
  String captureNewNoteIn(String folder) => 'Nova nota em $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Baixar as imagens em $folder/';

  @override
  String get highlightAction => 'Destacar';

  @override
  String get highlightMark => 'Destaque';
  @override
  String get gatherHighlightsAction => 'Reunir os destaques';
  @override
  String get gatherHighlightsEmpty =>
      'Ainda não há nada destacado nem anotado.';
  @override
  String get gatherHighlightsKeep => 'Guardar na nota de anotações';
  @override
  String get gatherHighlightsKept => 'Guardado na nota de anotações.';
  @override
  String get gatherHighlightsHeading => 'Destaques';

  @override
  String get highlightRemove => 'Remover destaque';

  @override
  String get highlightFailed => 'Não foi possível salvar o destaque';

  @override
  String get highlightYellow => 'Amarelo';

  @override
  String get highlightGreen => 'Verde';

  @override
  String get highlightBlue => 'Azul';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Ouvir';

  @override
  String get highlightInYellow => 'Destacar a amarelo';

  @override
  String get highlightInGreen => 'Destacar a verde';

  @override
  String get highlightInBlue => 'Destacar a azul';

  @override
  String get highlightInPink => 'Destacar a rosa';

  @override
  String get otherApps => 'Outras aplicações';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Tradutores, assistentes, pesquisa: 1 aplicação'
      : 'Tradutores, assistentes, pesquisa: $count aplicações';

  @override
  String get otherAppsPinned => 'Fixadas';

  @override
  String get otherAppsAll => 'Todas';

  @override
  String get otherAppsPinHint =>
      'O pino põe uma aplicação na primeira folha, acima de «Outras '
      'aplicações».';

  @override
  String otherAppsFailed(String app) => '$app não conseguiu receber o texto';

  @override
  String get otherAppsBack => 'Voltar a Mais';

  @override
  String get highlightCopy => 'Copiar';

  @override
  String get pasteAsMarkdown => 'Colar como Markdown';

  @override
  String get pastedAsTable => 'Colado como tabela';

  @override
  String get pastedAsLink => 'Colado como link';

  @override
  String get pasteAsText => 'Colar como texto';

  @override
  String attachFailed(String name) => 'Não foi possível anexar $name';

  @override
  String get pastedAsMarkdown => 'Colado como Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Colado como Markdown · com a ligação para $host';

  @override
  String get settingsAreaNavigation => 'Navegação';

  @override
  String get navigationIntro =>
      'Arraste um lugar para onde o quiser; um oculto continua na paleta de '
      'comandos. No computador, a coluna da esquerda mostra todos menos os '
      'ocultos, nesta ordem.';

  @override
  String get navigationScopeLibrary => 'Esta biblioteca';

  @override
  String get navigationScopeDevice => 'Só neste dispositivo';

  @override
  String get tabMore => 'Mais';
  @override
  String get navigationPhoneBar => 'Barra do telefone';
  @override
  String get navigationSectionBar => 'Na barra';
  @override
  String get navigationSectionMore => 'Em «Mais»';
  @override
  String get navigationSectionHidden => 'Ocultos';
  @override
  String get navigationNothingHidden => 'Nada está oculto';
  @override
  String get navigationMoveToBar => 'Mover para a barra';
  @override
  String get navigationMoveUnderMore => 'Mover para «Mais»';
  @override
  String get navigationBarFull =>
      'A barra tem quatro lugares: retire um primeiro';
  @override
  String get navigationLastInBar => 'Um lugar fica sempre na barra';
  @override
  String navigationNotInBar(String place) => '$place não pode ficar na barra';
  @override
  String backToPlace(String place) => 'voltar a $place';
  @override
  String get morePlaces => 'Lugares';
  @override
  String get moreImportConvert => 'Importar e converter';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflito' : '$count conflitos';
  @override
  String get navigationAlwaysShown => 'Sempre visível';
  @override
  String get featuresTitle => 'Funcionalidades';
  @override
  String get featureOffInFeatures => 'Desativado em Funcionalidades';
  @override
  String get featureOffInLibrary => 'Desativado nesta biblioteca';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Desativado nesta biblioteca: $feature';
  @override
  String get featureNameSearch => 'Pesquisa';
  @override
  String get featureNameQuickNote => 'Nota rápida';
  @override
  String get featureNameTemplates => 'Modelos';
  @override
  String get featureNameCapture => 'Captura da web';
  @override
  String get featureNameTodo => 'Tarefas e lembretes';
  @override
  String get featureNameJournal => 'Diário';
  @override
  String get featureNameCalendar => 'Calendário';
  @override
  String get featureNameLists => 'Listas';
  @override
  String get featureNameShopping => 'Listas de compras';
  @override
  String get featureNameAudio => 'Notas de voz';
  @override
  String get featureNameTranscription => 'Transcrição';
  @override
  String get featureNameSlides => 'Apresentações';
  @override
  String get featureNameFlashcards => 'Cartões e estudo';
  @override
  String get featureNameReaders => 'Leitores de PDF, EPUB e banda desenhada';
  @override
  String get featureNameAnnotations => 'Anotações';
  @override
  String get featureNameOcr => 'Reconhecimento de texto';
  @override
  String get featureNameHome => 'Início';
  @override
  String get featureNameWidgets => 'Widgets da tela inicial';
  @override
  String get featuresDescription =>
      'O que esta biblioteca usa. Desativar não apaga nada dos seus ficheiros.';
  @override
  String get featuresPresetLabel => 'Predefinição';
  @override
  String get featurePresetEverything => 'Tudo';
  @override
  String get featurePresetWriting => 'Escrita';
  @override
  String get featurePresetNotesOnly => 'Só notas';
  @override
  String get featurePresetTasks => 'Tarefas e diário';
  @override
  String get featurePresetCustom => 'Personalizada';
  @override
  String get featurePresetEverythingHint => 'a app toda';
  @override
  String get featurePresetWritingHint => 'notas, pesquisa, modelos, leitores';
  @override
  String get featurePresetNotesOnlyHint => 'notas, pesquisa, ligações';
  @override
  String get featurePresetTasksHint => 'tarefas, diário, calendário, Início';
  @override
  String get featuresSectionFinding => 'Procurar e escrever';
  @override
  String get featuresSectionPlanning => 'Planeamento';
  @override
  String get featuresSectionKinds => 'Tipos de nota';
  @override
  String get featuresSectionReading => 'Leitura';
  @override
  String get featuresSectionAround => 'Em redor da app';
  @override
  String featureNeeds(String feature) => 'Precisa de $feature';
  @override
  String get featureAboutSearch => 'Encontra palavras em todas as notas';
  @override
  String get featureAboutQuickNote => 'Uma nota sempre à mão';
  @override
  String get featureAboutTemplates => 'Notas novas que já começam preenchidas';
  @override
  String get featureAboutCapture => 'Guarda páginas web e citações como notas';
  @override
  String get featureAboutTodo => 'Coisas a fazer em todo.txt, com lembretes';
  @override
  String get featureAboutJournal => 'Uma nota por dia';
  @override
  String get featureAboutCalendar => 'Eventos em calendar.txt, com lembretes';
  @override
  String get featureAboutLists => 'Notas com itens para assinalar';
  @override
  String get featureAboutShopping => 'O que comprar, e quanto';
  @override
  String get featureAboutAudio => 'Gravações de voz dentro de uma nota';
  @override
  String get featureAboutTranscription =>
      'Transforma as gravações de voz em texto';
  @override
  String get featureAboutSlides => 'Notas mostradas como apresentação';
  @override
  String get featureAboutFlashcards =>
      'Cartões com pergunta e resposta, para aprender de cor';
  @override
  String get featureAboutKanban =>
      'Cartões que passam de coluna em coluna à medida que o trabalho avança';
  @override
  String get featureAboutReaders =>
      'Abre PDF, livros e banda desenhada no Niman';
  @override
  String get featureAboutAnnotations =>
      'Destaques e comentários sobre o que lê';
  @override
  String get featureAboutCatalogs =>
      'Encontra e descarrega livros de catálogos online';
  @override
  String get featureAboutOcr => 'Lê o texto de imagens e digitalizações';
  @override
  String get featureAboutHome =>
      'Uma página inicial com os blocos que escolher';
  @override
  String get featureAboutWidgets =>
      'As suas tarefas e notas no ecrã inicial do telemóvel';
  @override
  String get featureOffSearch =>
      'Desativado: sem ecrã nem comandos de pesquisa';
  @override
  String get featureOffQuickNote =>
      'Desativado: o texto partilhado vai para Importar';
  @override
  String get featureOffTemplates =>
      'Desativado: as notas novas e as entradas do diário começam com o '
      'conteúdo predefinido';
  @override
  String get featureOffCapture =>
      'Desativado: sem captura de páginas; as ligações ficam como ligações '
      'simples';
  @override
  String get featureOffTodo =>
      'Desativado: todo.txt fica um ficheiro simples; sem lembretes';
  @override
  String get featureOffJournal => 'Desativado: as entradas ficam notas normais';
  @override
  String get featureOffCalendar =>
      'Desativado: calendar.txt fica um ficheiro simples; sem lembretes de '
      'eventos';
  @override
  String get featureOffKind => 'Desativado: abrem-se como notas normais';
  @override
  String get featureOffTranscription =>
      'Desativado: sem ação de transcrever; as notas de voz continuam a '
      'gravar e a reproduzir';
  @override
  String get featureOffReaders => 'Desativado: abrem-se na app do sistema';
  @override
  String get featureOffAnnotations =>
      'Desativado: sem realces nem marcas; as notas já criadas ficam';
  @override
  String get featureOffOcr =>
      'Desativado: sem digitalização; o texto já lido fica';
  @override
  String get featureOffHome => 'Desativado: sem ecrã nem mosaicos de Início';
  @override
  String get featureOffWidgets =>
      'Desativado: os widgets mostram que está desativado';
  @override
  String get featuresIntroTitle => 'Escolha o que esta biblioteca usa';
  @override
  String get featuresIntroBody =>
      'O Niman agora deixa-o escolher o que esta biblioteca usa. Tudo está '
      'ativado; desative o que não precisar. Pode alterá-lo mais tarde em '
      'Configurações → Funcionalidades.';
  @override
  String get featuresIntroDone => 'Concluído';
  @override
  String get featuresCreatedTitle => 'Para que serve esta biblioteca?';
  @override
  String get featuresCreatedBody =>
      'Escolha um ponto de partida. Só define os interruptores abaixo; pode '
      'alterar qualquer um, agora ou mais tarde em Configurações → '
      'Funcionalidades.';
  @override
  String get featuresShowIntroTitle => 'Mostrar esta introdução outra vez';
  @override
  String get featuresShowIntroBody =>
      'O cartão que explica este ecrã. Não altera nenhum interruptor.';
  @override
  String get featuresShowIntroAction => 'Mostrar';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 lembrete cancelado' : '$count lembretes cancelados';
  @override
  String get navigationStart => 'Abre em';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden está oculto: a app abre em $start.';

  @override
  String get newSlidesTitle => 'Nova apresentação';

  @override
  String get newSlidesDefault => 'A minha apresentação';

  @override
  String get showSlidesTooltip => 'Mostrar diapositivos';

  @override
  String get slidesPresent => 'Apresentar';

  @override
  String get slidesPresenterView => 'Vista do apresentador';

  @override
  String get slidesMarkdownPreview => 'Pré-visualização Markdown';

  @override
  String get slidesExportPdf => 'Exportar diapositivos como PDF';

  @override
  String get slidesSpeakerNotes => 'Notas do orador';

  @override
  String get slidesOverview => 'Vista geral';

  @override
  String get slidesNotes => 'Notas';

  @override
  String get slidesExit => 'Sair';

  @override
  String get slidesPrevious => 'Anterior';

  @override
  String get slidesNext => 'Seguinte';

  @override
  String get slidesNow => 'Agora';

  @override
  String get slidesElapsed => 'Decorrido';

  @override
  String get slidesSlideOnly => 'Só o diapositivo';

  @override
  String get slidesPause => 'Pausa';

  @override
  String get slidesRestart => 'Recomeçar';

  @override
  String get slidesSwipeToExit => 'Deslize para baixo para sair';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Precisa de uma apresentação aberta';

  @override
  String get slidesTemplateSecond => 'Segundo diapositivo';

  @override
  String get slidesTemplatePoint => 'Um ponto';

  @override
  String get slidesTemplateNote => 'o que dizer aqui — só você vê.';

  @override
  String get tabHome => 'Início';

  @override
  String get homeTileActions => 'Ações';

  @override
  String get homeTileJournalToday => 'Diário de hoje';

  @override
  String get homeTileTasksDue => 'Tarefas pendentes';

  @override
  String get homeTileRecent => 'Modificadas recentemente';
  @override
  String get homeTileContinueReading => 'Continuar a ler';

  @override
  String get homeTilePinned => 'Fixadas';

  @override
  String get homeTileJournalCalendar => 'Calendário do diário';

  @override
  String get homeTileTopTags => 'Etiquetas principais';

  @override
  String get homeTileRandomNote => 'Nota aleatória';

  @override
  String get homeTileSearch => 'Pesquisa salva';

  @override
  String get homeJournalEmpty => 'Nada escrito hoje ainda.';

  @override
  String get homeJournalWrite => 'Escrever a entrada de hoje';

  @override
  String get homeTasksEmpty => 'Nenhuma tarefa aberta.';
  @override
  String get homeTileEventsToday => 'Eventos de hoje';
  @override
  String get homeEventsEmpty => 'Sem eventos hoje';

  @override
  String get homeNotesEmpty => 'Ainda não há notas.';
  @override
  String get homeReadingEmpty =>
      'Ainda não começou nenhum livro, banda desenhada ou PDF.';

  @override
  String get homePinnedEmpty => 'Fixe uma nota e ela aparece aqui.';

  @override
  String get homeTagsEmpty => 'Ainda não há etiquetas.';

  @override
  String get homeSearchEmpty => 'Nenhum resultado.';

  @override
  String get homeSearchNoQuery => 'Ainda não há pesquisa.';

  @override
  String get homeRandomAnother => 'Outra';

  @override
  String get homeEdit => 'Editar início';

  @override
  String get homeEditDone => 'Concluído';

  @override
  String get homeReset => 'Redefinir';

  @override
  String get homeResetTitle => 'Redefinir o início?';

  @override
  String get homeResetBody => 'Todos os blocos voltam ao início padrão.';

  @override
  String get homeUseLibraryTitle => 'Usar o início da biblioteca?';

  @override
  String get homeUseLibraryBody =>
      'O início próprio deste dispositivo é descartado e o da biblioteca '
      'volta a aparecer aqui.';

  @override
  String get homeUseLibraryConfirm => 'Descartar';

  @override
  String get homeAddTiles => 'Adicionar blocos';

  @override
  String get homeHiddenTiles => 'Ocultos';

  @override
  String get homeTileOnHome => 'No início';

  @override
  String get homeTileHide => 'Ocultar';

  @override
  String get homeTileShow => 'Mostrar';

  @override
  String get homeTileMove => 'Mover e redimensionar';

  @override
  String get homeMoveLeft => 'Mover para a esquerda';

  @override
  String get homeMoveRight => 'Mover para a direita';

  @override
  String get homeMoveUp => 'Mover para cima';

  @override
  String get homeMoveDown => 'Mover para baixo';

  @override
  String get homeWider => 'Mais largo';

  @override
  String get homeNarrower => 'Mais estreito';

  @override
  String get homeTaller => 'Mais alto';

  @override
  String get homeShorter => 'Mais baixo';

  @override
  String get homeTileSettings => 'Configurações do bloco';

  @override
  String get homeSearchName => 'Nome';

  @override
  String get homeSearchQuery => 'Pesquisa';

  @override
  String get homeSearchQueryHint => 'Palavras, ou chave = valor';

  @override
  String get homeGridHint =>
      'Arraste um bloco para movê-lo, e o canto dele para redimensionar.';

  @override
  String get homeColumnHint =>
      'Segure um bloco e arraste para movê-lo. Arraste o canto dele para '
      'redimensionar.';

  @override
  String get homeActionAdd => 'Adicionar ação';

  @override
  String get homeActionAsk => 'Perguntar';

  @override
  String get homeActionAskHint => 'Perguntado ao tocar no botão';

  @override
  String get homeActionCaptureFolder => 'A pasta de capturas';

  @override
  String get homeActionDefaultFolder => 'Para onde vão as novas notas';

  @override
  String get homeActionContext => 'Contexto';

  @override
  String get homeActionEdit => 'Editar ação';

  @override
  String get homeActionFieldAdd => 'Adicionar campo';

  @override
  String get homeActionFieldKey => 'Chave do frontmatter';

  @override
  String get homeActionFields => 'Campos';

  @override
  String get homeActionFixed => 'Fixo';

  @override
  String get homeActionFixedHint => 'Texto, ou {{date}}';

  @override
  String get homeActionFolder => 'Pasta';

  @override
  String get homeActionIcon => 'Ícone';

  @override
  String get homeActionKind => 'Faz';

  @override
  String get homeActionKindOpenNote => 'Abrir uma nota';

  @override
  String get homeActionLabel => 'Rótulo';

  @override
  String get homeActionNoNote => 'Nenhuma nota escolhida';

  @override
  String get homeActionNote => 'Nota';

  @override
  String get homeActionNoTemplate => 'Nenhum: uma nota vazia';

  @override
  String get homeActionNoteName => 'Nome';

  @override
  String get homeActionOpenAfter => 'Abrir após criar';

  @override
  String get homeActionProject => 'Projeto';

  @override
  String get homeActionTemplate => 'Modelo';

  @override
  String homeActionMissing(String path) => '$path não está mais na biblioteca';

  @override
  String get flashcardsName => 'Cartões';
  @override
  String get newFlashcardsTitle => 'Novos cartões';
  @override
  String get newFlashcardsDefault => 'Os meus cartões';
  @override
  String get showFlashcardsTooltip => 'Mostrar os cartões';
  @override
  String get flashcardsNoCategory => 'Sem categoria';
  @override
  String flashcardsDueCount(int count) => '$count por rever';
  @override
  String flashcardsNewCount(int count) => '$count novos';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 cartão' : '$count cartões';
  @override
  String flashcardsStudyCount(int count) => 'Estudar $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Estudar 1 cartão' : 'Estudar $count cartões';
  @override
  String get flashcardsStudyDeck => 'Estudar este baralho';
  @override
  String get flashcardsAddCard => 'Adicionar cartão';
  @override
  String get flashcardsQuestion => 'Pergunta';
  @override
  String get flashcardsAnswer => 'Resposta';
  @override
  String get flashcardsNextColumn => 'Próximo';
  @override
  String get flashcardsDue => 'Por rever';
  @override
  String get flashcardsNew => 'Novo';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'em 1 dia' : 'em $count dias';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'em 1 mês' : 'em $count meses';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'em 1 ano' : 'em $count anos';
  @override
  String get flashcardsRepeated => 'Repetida';
  @override
  String get flashcardsRepeatedTip =>
      'Esta pergunta aparece mais do que uma vez no baralho';
  @override
  String get flashcardsEmpty => 'Ainda sem cartões';
  @override
  String get flashcardsEditCard => 'Editar cartão';
  @override
  String get highlightCardsAction => 'Criar um cartão';
  @override
  String get highlightCardsCommand =>
      'Criar cartões com os destaques deste livro…';
  @override
  String get highlightCardsTitle => 'Cartões dos destaques';
  @override
  String get highlightCardsCategory => 'Categoria do baralho';
  @override
  String get highlightCardsExisting => 'Um baralho existente…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Cartões criados: $made · já existiam: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Essa nota não é um baralho de cartões';
  @override
  String get highlightCardsNone => 'Nenhum destaque para criar cartões';
  @override
  String get flashcardsSuspend => 'Suspender cartão';
  @override
  String get flashcardsResume => 'Retomar cartão';
  @override
  String get flashcardsBury => 'Adiar até amanhã';
  @override
  String get flashcardsSuspended => 'Suspenso';
  @override
  String get flashcardsBuried => 'Adiado';
  @override
  String get flashcardsLeech => 'Difícil';
  @override
  String get flashcardsSentence => 'Frase';
  @override
  String get flashcardsEditNote =>
      'O progresso da revisão mantém-se enquanto a pergunta não mudar. '
      'O Niman reescreve este cartão na nota.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 linha de tabela' : '$count linhas de tabela';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 linha ::' : '$count linhas ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 lacuna' : '$count lacunas';
  @override
  String get flashcardsEditMarkdown => 'Editar como Markdown';
  @override
  String get flashcardsColumnsTitle => 'Colunas de pergunta e resposta';
  @override
  String get flashcardsQuestionColumn => 'Coluna da pergunta';
  @override
  String get flashcardsAnswerColumn => 'Coluna da resposta';
  @override
  String get flashcardsColumnsNone =>
      'Nenhuma tabela desta nota tem mais de duas colunas.';
  @override
  String get flashcardsResetAction => 'Repor a revisão deste baralho';
  @override
  String get flashcardsResetTitle => 'Repor a revisão?';
  @override
  String get flashcardsResetBody =>
      'Todos os cartões deste baralho voltam a ser novos. A nota não é '
      'alterada.';
  @override
  String get flashcardsResetConfirm => 'Repor';
  @override
  String get commandNeedFlashcardNote => 'Requer uma nota de cartões aberta';

  @override
  String get flashcardsCardsLabel => 'Cartões';
  @override
  String get flashcardsShowAnswer => 'Mostrar resposta';
  @override
  String get flashcardsGradeAgain => 'De novo';
  @override
  String get flashcardsGradeHard => 'Difícil';
  @override
  String get flashcardsGradeGood => 'Bom';
  @override
  String get flashcardsGradeEasy => 'Fácil';
  @override
  String get flashcardsToday => 'hoje';
  @override
  String get flashcardsTomorrow => 'amanhã';
  @override
  String flashcardsReviewTitle(String deck) => 'Estudo · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count de novo';
  @override
  String get flashcardsDoneToday => 'Concluído por hoje';
  @override
  String flashcardsReviewedCount(int count) => '$count revistas';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Seguintes: $when';
  @override
  String get flashcardsNothingScheduled => 'Nenhuma carta agendada';
  @override
  String get flashcardsNextDeck => 'Baralho seguinte';
  @override
  String get flashcardsBackToDeck => 'Voltar ao baralho';
  @override
  String get flashcardsEndReview => 'Terminar a revisão';
  @override
  String get tabStudy => 'Estudo';
  @override
  String get studyEmpty => 'Ainda não há baralhos';
  @override
  String get studyEmptyHint =>
      'Uma nota com type: flashcard é um baralho de cartas.';
  @override
  String get studyStatsTitle => 'Estatísticas';
  @override
  String get studyStatsForecast => 'A rever nos próximos 14 dias';
  @override
  String get studyStatsReviewed =>
      'Cartões revistos pela última vez nos últimos 14 dias';
  @override
  String studyStatsRetention(int percent) => 'Lembrados: $percent%';
  @override
  String studyStatsStreak(int days) => 'Sequência em dias: $days';
  @override
  String get studyStatsToday => 'Hoje';
  @override
  String get statisticsWeek => 'Semana';
  @override
  String get statisticsMonth => 'Mês';
  @override
  String get statisticsYear => 'Ano';
  @override
  String get statisticsTasks => 'Tarefas feitas';
  @override
  String get statisticsJournal => 'Dias de diário';
  @override
  String get statisticsBooks => 'Livros terminados';
  @override
  String get statisticsReading => 'Tempo de leitura';
  @override
  String get statisticsStudy => 'Tempo de estudo';
  @override
  String get statisticsCards => 'Cartões revistos';
  @override
  String get statisticsWords => 'Palavras escritas';
  @override
  String get statisticsNotes => 'Notas criadas';
  @override
  String statisticsSince(String date) => 'desde $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'As tarefas, os dias de diário e os livros terminados são '
      'contados a partir dos seus ficheiros, até onde eles vão.';
  @override
  String get statisticsFromRecord =>
      'Os outros números são contados desde o dia em que o registo foi '
      'ativado.';
  @override
  String get statisticsNothing => 'Nada neste dia';
  @override
  String statisticsActiveDays(int days) => 'Dias ativos: $days';
  @override
  String get statisticsLess => 'Menos';
  @override
  String get statisticsMore => 'Mais';
  @override
  String get statisticsRecorded => 'O que é registado';
  @override
  String get statisticsAskTitle => 'Registar a sua atividade nesta biblioteca?';
  @override
  String get statisticsAskBody =>
      'O Niman já conta as tarefas, os dias de diário e os livros '
      'terminados a partir dos seus ficheiros. Isto só pode contar a '
      'partir de agora:';
  @override
  String get statisticsReadingHint =>
      'Minutos por dia, em livros, PDF e banda desenhada';
  @override
  String get statisticsStudyHint => 'Minutos e cartões por dia';
  @override
  String get statisticsWordsHint =>
      'Palavras escritas e notas criadas por dia, em todas as notas';
  @override
  String get statisticsAskPrivacy =>
      'Só são guardados totais diários, na pasta da biblioteca: sem '
      'títulos nem texto. São sincronizados com a biblioteca. Numa '
      'biblioteca partilhada são os de todos em conjunto, sem nomes.';
  @override
  String get statisticsRecord => 'Registar';
  @override
  String get statisticsPrevious => 'Período anterior';
  @override
  String get statisticsNext => 'Período seguinte';
  @override
  String get homeTileActivity => 'Atividade';
  @override
  String get statisticsThisWeek => 'Esta semana';
  @override
  String get studyStatsRecorded => 'Cartões revistos nos últimos 14 dias';
  @override
  String get statisticsGoals => 'Objetivos';
  @override
  String get statisticsGoalsHint =>
      'Visíveis na página Estatísticas e no mosaico Atividade. Sem '
      'notificações';
  @override
  String get statisticsGoalBooks => 'Livros num ano';
  @override
  String get statisticsGoalMinutes => 'Minutos de leitura por dia';
  @override
  String statisticsBooksIn(String year) => 'Livros em $year';
  @override
  String get statisticsReadToday => 'Lido hoje';
  @override
  String statisticsOf(String done, String goal) => '$done de $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Requer o registo do tempo de leitura';
  @override
  String get featureAboutStatistics =>
      'Tarefas feitas, dias de diário, livros terminados, e o tempo e '
      'as palavras que deixar contar';
  @override
  String get featureOffStatistics =>
      'Desativado: sem página, e nada é registado. O que foi registado '
      'fica';
  @override
  String get settingsWordsStatistics =>
      'atividade, acompanhamento, tempo de leitura, palavras, '
      'privacidade';
  @override
  String get settingsNewCardsPerDay => 'Cartas novas por dia';
  @override
  String get settingsNewCardsPerDayHint =>
      'Por baralho. 0 não mostra cartas novas.';
  @override
  String get settingsSuspendLeeches => 'Suspender os cartões difíceis';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Um cartão que esqueceu $lapses vezes deixa de aparecer.';
  @override
  String get settingsStudyStartOver => 'Recomeçar';
  @override
  String get settingsResetAllReviews => 'Repor todas as revisões';
  @override
  String get resetAllReviewsTitle => 'Repor todas as revisões?';
  @override
  String get resetAllReviewsBody =>
      'Cada carta de cada baralho volta a ser nova. Nenhuma nota é alterada.';
  @override
  String get makeFlashcardsTitle => 'Criar cartões';
  @override
  String get makeFlashcardsDeck => 'Baralho';
  @override
  String get makeFlashcardsDeckHint =>
      'Categorias separadas por /. Vazio: Sem categoria.';
  @override
  String get makeFlashcardsWrites => 'Escrito no frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Criar 1 cartão' : 'Criar $count cartões';
  @override
  String get makeFlashcardsNone =>
      'Esta nota não tem tabela, linha :: nem destaque com que criar cartões.';
  @override
  String get commandNeedPlainNote => 'Requer uma nota aberta sem tipo';
  @override
  String get commandNeedEditorOpen => 'Requer uma nota aberta no editor';
  @override
  String get studyNothingToday => 'Nada para estudar hoje';
  @override
  String get featureNameKanban => 'Quadros Kanban';
  @override
  String get newKanbanHere => 'Novo quadro Kanban aqui';
  @override
  String get newKanbanTitle => 'Novo quadro Kanban';
  @override
  String get newKanbanDefault => 'O meu quadro';
  @override
  String get featureNameWhiteboards => 'Quadros brancos';
  @override
  String get featureAboutWhiteboards =>
      'Uma superfície livre de cartões e setas';
  @override
  String get featureNameProjects => 'Projetos';
  @override
  String get featureAboutProjects =>
      'Romances e outros trabalhos, com tipos de nota próprios';
  @override
  String get novelType => 'Romance';
  @override
  String get novelManuscript => 'Manuscrito';
  @override
  String get novelScenes => 'Cenas';
  @override
  String get novelCharacters => 'Personagens';
  @override
  String get novelWorld => 'Mundo';
  @override
  String get novelScene => 'Cena';
  @override
  String get novelCharacter => 'Personagem';
  @override
  String get novelPlace => 'Lugar';
  @override
  String get novelEvent => 'Evento';
  @override
  String get newProjectTitle => 'Novo projeto';
  @override
  String get projectMakeFolder => 'Tornar esta pasta um projeto';
  @override
  String get projectFolderTaken => 'Já existe algo com esse nome aqui';
  @override
  String get projectTypeEmpty => 'Vazio';
  @override
  String get projectTypeEmptyAbout => 'Uma nota de projeto e nada mais';
  @override
  String get projectTypeNovelAbout =>
      'Cenas, personagens, lugares, eventos e um manuscrito';
  @override
  String get courseType => 'Curso';
  @override
  String get projectTypeCourseAbout => 'Aulas, trabalhos, temas e materiais';
  @override
  String get researchType => 'Investigação';
  @override
  String get projectTypeResearchAbout =>
      'Perguntas, fontes, experiências e rascunhos';
  @override
  String get thesisType => 'Tese';
  @override
  String get projectTypeThesisAbout =>
      'Perguntas, fontes, experiências e um manuscrito';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Decisões, versões, trabalhos e problemas';
  @override
  String get softwareBody => 'O que o programa faz, e para quem.';
  @override
  String get softwareDecision => 'Decisão';
  @override
  String get softwareDecisions => 'Decisões';
  @override
  String get softwareVersions => 'Versões';
  @override
  String get softwareWork => 'Trabalho';
  @override
  String get softwareWorks => 'Trabalhos';
  @override
  String get softwareProblem => 'Problema';
  @override
  String get softwareProblems => 'Problemas';
  @override
  String get softwareTaken => 'Tomada em';
  @override
  String get softwareWhy => 'Porquê';
  @override
  String get softwareProposed => 'Proposta';
  @override
  String get softwareInForce => 'Em vigor';
  @override
  String get softwareSuperseded => 'Ultrapassada';
  @override
  String get softwareReplaces => 'Substitui';
  @override
  String get softwareReleaseDay => 'Data de lançamento';
  @override
  String get softwarePlanned => 'Prevista';
  @override
  String get softwareReleased => 'Lançada';
  @override
  String get softwareSeverity => 'Gravidade';
  @override
  String get softwareSevere => 'Grave';
  @override
  String get softwareMedium => 'Médio';
  @override
  String get softwareMinor => 'Ligeiro';
  @override
  String get softwareOpen => 'Aberto';
  @override
  String get softwareSolved => 'Resolvido';
  @override
  String get softwareRejected => 'Alternativas rejeitadas';
  @override
  String get softwareNews => 'Novidades';
  @override
  String get softwareRepeat => 'Como se repete';
  @override
  String get softwareCause => 'Causa';
  @override
  String get softwareOpenProblems => 'Problemas abertos';
  @override
  String get softwareDecided => 'Decisões em vigor';
  @override
  String get softwareUnexplained => 'Decisões sem um porquê';
  @override
  String get researchBody => 'O que quer descobrir, e porquê.';
  @override
  String get researchQuestions => 'Perguntas';
  @override
  String get researchSource => 'Fonte';
  @override
  String get researchSources => 'Fontes';
  @override
  String get researchExperiment => 'Experiência';
  @override
  String get researchExperiments => 'Experiências';
  @override
  String get researchDraft => 'Rascunho';
  @override
  String get researchDrafts => 'Rascunhos';
  @override
  String get researchOpen => 'Aberta';
  @override
  String get researchPartly => 'Em parte';
  @override
  String get researchSettled => 'Resolvida';
  @override
  String get researchAnswer => 'Resposta até agora';
  @override
  String get researchAgainst => 'Contradiz';
  @override
  String get researchToRead => 'Por ler';
  @override
  String get researchRead => 'Lida';
  @override
  String get researchStart => 'Início';
  @override
  String get researchEnd => 'Fim';
  @override
  String get researchToPrepare => 'Por preparar';
  @override
  String get researchConcluded => 'Concluída';
  @override
  String get researchResult => 'Resultado';
  @override
  String get researchCited => 'Fontes citadas';
  @override
  String get researchToWrite => 'Por escrever';
  @override
  String get researchWriting => 'Em redação';
  @override
  String get researchRevising => 'Em revisão';
  @override
  String get researchFinished => 'Terminado';
  @override
  String get researchMethod => 'Método';
  @override
  String get researchObservations => 'Observações';
  @override
  String get researchUnderWay => 'Experiências em curso';
  @override
  String get researchOpposing => 'Fontes contrárias';
  @override
  String get researchUnasked => 'Experiências sem pergunta';
  @override
  String get courseBody => 'De que trata o curso.';
  @override
  String get courseProgress => 'Progresso';
  @override
  String get courseNext => 'Próximos trabalhos';
  @override
  String get courseReview => 'Para rever';
  @override
  String get courseLesson => 'Aula';
  @override
  String get courseLessons => 'Aulas';
  @override
  String get courseAssignment => 'Trabalho';
  @override
  String get courseAssignments => 'Trabalhos';
  @override
  String get courseTopic => 'Tema';
  @override
  String get courseTopics => 'Temas';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Materiais';
  @override
  String get courseDue => 'Prazo';
  @override
  String get courseToAttend => 'Por assistir';
  @override
  String get courseAttended => 'Assistida';
  @override
  String get courseReviewed => 'Revista';
  @override
  String get courseDoing => 'Em curso';
  @override
  String get courseHandedIn => 'Entregue';
  @override
  String get courseGrade => 'Nota';
  @override
  String get courseUnderstood => 'Compreendido';
  @override
  String get courseNo => 'Não';
  @override
  String get coursePartly => 'Em parte';
  @override
  String get courseYes => 'Sim';
  @override
  String get courseNeeds => 'Requer antes';
  @override
  String get projectTypeOwnAbout => 'A partir dos seus modelos';
  @override
  String get projectWillCreate => 'Será criado';
  @override
  String projectWordsOf(int words, int goal) => '$words de $goal palavras';
  @override
  String get projectsEmpty => 'Ainda não há projetos';
  @override
  String get projectsEmptyHint =>
      'Um projeto reúne as notas de um trabalho: um romance com as suas '
      'cenas, personagens e lugares';
  @override
  String get projectsFolderTitle => 'Pasta de projetos';
  @override
  String get projectsFolderSubtitle => 'Os projetos novos';
  @override
  String sheetNoTemplate(String kind) =>
      'O tipo do projeto não tem modelo para “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Os campos deste tipo de nota não podem ser lidos do modelo';
  @override
  String get sheetOpenTemplate => 'Abrir o modelo';
  @override
  String get manuscriptColumns => 'Colunas';
  @override
  String get manuscriptList => 'Lista';
  @override
  String get manuscriptOrder => 'Ordenar por';
  @override
  String get manuscriptGroup => 'Agrupar por';
  @override
  String get manuscriptNoGroup => 'Sem grupos';
  @override
  String get manuscriptChapter => 'Capítulo';
  @override
  String get manuscriptWords => 'Palavras';
  @override
  String get manuscriptAddChapter => 'Adicionar um capítulo';
  @override
  String get manuscriptChapterHint => 'Título do capítulo';
  @override
  String get manuscriptDeleteChapter => 'Eliminar capítulo';
  @override
  String get manuscriptTakeOut => 'Tirar do livro';
  @override
  String get manuscriptNotPlaced => 'Por colocar';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notas do projeto que nenhum capítulo nomeia';
  @override
  String get showManuscriptTooltip => 'Mostrar o manuscrito';
  @override
  String get whiteboardFromProject => 'Do projeto';
  @override
  String get whiteboardOnlyAbsent => 'Só o que não está aqui';
  @override
  String get whiteboardTurnInto => 'Transformar em';
  @override
  String get whiteboardPlainNote => 'Nota simples';
  @override
  String get whiteboardLayOutScenes => 'Dispor por capítulo';
  @override
  String get overviewLast => 'Continuar daqui';
  @override
  String get overviewChecks => 'Por resolver';
  @override
  String get overviewCustomise => 'Personalizar';
  @override
  String get overviewAddPanel => 'Adicionar um painel';
  @override
  String get overviewFromNotes => 'Das notas do projeto';
  @override
  String get overviewFromScratch => 'Do zero';
  @override
  String get overviewOwnView => 'Uma vista sua';
  @override
  String get overviewOwnText => 'Um texto';
  @override
  String get overviewPresent => 'Já está lá';
  @override
  String get overviewStandard => 'Voltar à padrão';
  @override
  String get overviewHalf => 'Metade da largura';
  @override
  String get overviewFull => 'Toda a largura';
  @override
  String get viewEdit => 'Editar vista';
  @override
  String get viewInsert => 'Vista das notas';
  @override
  String get viewHow => 'Como mostrá-las';
  @override
  String get viewParts => 'Partes prontas';
  @override
  String get viewCounts => 'Contagens';
  @override
  String get viewHintTable =>
      'Uma linha para cada nota, uma coluna para cada propriedade';
  @override
  String get viewHintCards =>
      'Um cartão para cada nota, com a sua imagem se a tiver';
  @override
  String get viewHintColumns =>
      'Um quadro: mover um cartão para outra coluna altera a sua nota';
  @override
  String get viewHintCounts => 'Quantas notas têm cada valor';
  @override
  String get viewHintProgress => 'As palavras escritas, face ao objetivo';
  @override
  String get viewHintProjects => 'Os projetos que fazem parte dele';
  @override
  String get viewHintChapters => 'Os capítulos, com as suas palavras';
  @override
  String get viewHintTimeline => 'O que acontece, pela ordem em que acontece';
  @override
  String get viewHintChecks => 'O que falta resolver';
  @override
  String get viewWhich => 'Que notas';
  @override
  String get viewWhichHint =>
      'Um tipo ou mais; com nenhum, notas de todos os tipos';
  @override
  String get viewAddCondition => 'Adicionar uma condição';
  @override
  String get viewIs => 'é';
  @override
  String get viewIsNot => 'não é';
  @override
  String get viewHas => 'existe';
  @override
  String get viewLacks => 'falta';
  @override
  String get viewRest => 'Outras palavras a procurar';
  @override
  String get viewRestHint =>
      'Como na caixa de pesquisa: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Onde procurar';
  @override
  String get viewHere => 'Este projeto';
  @override
  String get viewEverywhere => 'Toda a biblioteca';
  @override
  String get viewSees => 'O que mostrar de cada nota';
  @override
  String get viewSeesHint => 'Por esta ordem; arraste para mover';
  @override
  String get viewOrder => 'Agrupar e ordenar';
  @override
  String get viewNoGroup => 'Sem grupos';
  @override
  String get viewNoSort => 'Como a pesquisa as encontra';
  @override
  String get viewMost => 'No máximo';
  @override
  String get viewGroupHint =>
      'Um título, uma coluna ou uma contagem para cada valor';
  @override
  String get viewShowText => 'Mostrar o texto na nota';
  @override
  String get viewFix => 'Corrigir com o editor';
  @override
  String get formatPanelNoView =>
      'Fora de uma biblioteca não há notas para mostrar';
  @override
  String get viewNoProject => 'Esta nota não está em nenhum projeto.';
  @override
  String get projectTypesTitle => 'Tipos de projeto';
  @override
  String get projectTypesAbout =>
      'As notas já escritas não são reescritas: uma propriedade retirada aqui '
      'fica nelas.';
  @override
  String get projectOverview => 'Visão geral';
  @override
  String get typeOverviewAbout =>
      'Cada novo projeto deste tipo começa com estes painéis. Os que já '
      'existem ficam como estão.';
  @override
  String get typeOverviewNotesOf => 'Com as notas de';
  @override
  String get kindNewAbout =>
      'Um tipo de nota tem as suas propriedades, como uma cena tem o seu '
      'estado. Adiciona-as depois.';
  @override
  String get kindOne => 'Uma chama-se';
  @override
  String get kindOneHint => 'O nome do botão que cria uma.';
  @override
  String get kindMany => 'Várias chamam-se';
  @override
  String get kindManyHint => 'O nome da pasta e do painel delas.';
  @override
  String get kindInOverview => 'Mostrá-las na visão geral';
  @override
  String get kindInOverviewHint => 'Um painel nos novos projetos deste tipo.';
  @override
  String get kindInProjects => 'Também nos projetos que já tem';
  @override
  String get kindInProjectsHint =>
      'O painel vai para o fim da visão geral deles.';
  @override
  String get fieldNameHint => 'O que lê na ficha da nota.';
  @override
  String get fieldTextHint => 'Algumas palavras, tal como as escreve.';
  @override
  String get fieldNumberHint => 'Um número, para comparar e ordenar.';
  @override
  String get fieldDateHint => 'Um dia do calendário.';
  @override
  String get fieldStoryDateHint =>
      'Um dia da história, no seu próprio calendário.';
  @override
  String get fieldBooleanHint => 'Sim ou não, com uma caixa para marcar.';
  @override
  String get fieldPictureHint => 'Uma imagem da biblioteca, mostrada na ficha.';
  @override
  String get fieldFileHint =>
      'Um ficheiro da biblioteca, aberto a partir da ficha.';
  @override
  String get fieldChoiceHint =>
      'Para um estado, um papel, uma prioridade: valores sempre iguais, para '
      'contar e pôr em colunas.';
  @override
  String get fieldLinkHint => 'Outra nota, à distância de um toque.';
  @override
  String get fieldLinksHint =>
      'Várias notas, cada uma à distância de um toque.';
  @override
  String get fieldChoicesHint => 'As colunas e as contagens seguem esta ordem.';
  @override
  String get fieldChoiceAdd => 'Adicionar um valor';
  @override
  String get fieldListHint => 'Ao lado do título, na lista das notas.';
  @override
  String get fieldTimelineHint => 'No cartão do seu dia: precisa de uma data.';
  @override
  String get fieldWhiteboardHint =>
      'Sob o título, quando a nota está num quadro.';
  @override
  String get fieldSheetHint => 'Na ficha da nota vê-se sempre.';
  @override
  String get fieldExample => 'Como fica na nota';
  @override
  String get fieldWritten => 'Como se escreve na nota';
  @override
  String get typeIntro => 'O que é um tipo de projeto?';
  @override
  String get typeIntroOverview => 'Os painéis com que um novo projeto abre.';
  @override
  String get typeIntroKinds => 'Tipos de nota';
  @override
  String get typeIntroKindsHint =>
      'Cenas, personagens, lugares: os de que precisa.';
  @override
  String get typeIntroFieldsHint => 'O que se anota de cada uma, e onde se vê.';
  @override
  String get guideOpen => 'Abrir o guia';
  @override
  String get projectKindAdd => 'Adicionar um tipo de nota';
  @override
  String get projectTypeNews => 'Novidades no tipo da aplicação';
  @override
  String get projectTypeNewsAbout =>
      'Este tipo é uma cópia. O que está marcado é acrescentado, e nada mais '
      'muda.';
  @override
  String get fieldStoryDate => 'data da história';
  @override
  String get fieldPicture => 'imagem';
  @override
  String get fieldFile => 'ficheiro';
  @override
  String get fileFromDevice => 'Deste dispositivo…';
  @override
  String get fieldChoice => 'escolha';
  @override
  String get fieldLink => 'ligação a uma nota';
  @override
  String get fieldLinks => 'ligações a notas';
  @override
  String get fieldChoices => 'Valores, um por linha';
  @override
  String get fieldLinkAny => 'Qualquer nota';
  @override
  String get fieldShownIn => 'Também mostrada em';
  @override
  String get fieldRenameNotes => 'Mudar o nome também nas notas?';
  @override
  String get projectPartOf => 'Parte de';
  @override
  String get overviewMisplaced =>
      'Parte de si mesmo, ou de um projeto que não existe';
  @override
  String get overviewLoose => 'Notas sem capítulo';
  @override
  String get overviewAlone => 'Personagens sem cena';
  @override
  String get manuscriptSceneTitles => 'Títulos das notas';
  @override
  String get manuscriptGone => 'Notas que já não existem';
  @override
  String get storyRealCalendar => 'Calendário real';
  @override
  String get storyNewCalendar => 'Novo calendário';
  @override
  String get storyMainCalendar => 'Calendário principal';
  @override
  String get storyMakeMain => 'Tornar o calendário principal';
  @override
  String get storyOtherCalendar =>
      'Uma forma de ler uma data e de a escrever: as notas mantêm a do '
      'calendário principal.';
  @override
  String get storyMonths => 'Meses';
  @override
  String get storyAddMonth => 'Adicionar um mês';
  @override
  String get storyMonthBroken => 'Falta o número de dias';
  @override
  String get storyDays => 'Dias';
  @override
  String get storyLeapDays => 'Dias bissextos';
  @override
  String get storyLeapEvery => 'De quantos em quantos anos';
  @override
  String get storyWeek => 'Dias da semana';
  @override
  String get storyEra => 'Depois do ano';
  @override
  String get storyEraBefore => 'Antes do primeiro ano';
  @override
  String get storyFirstDay => 'O seu primeiro dia cai em';
  @override
  String get storySharedDay => 'Indicar um dia em comum';
  @override
  String get storySameDays => 'Os mesmos dias, em ambos';
  @override
  String get storyTime => 'Hora';
  @override
  String get storyOutside => 'Datas que o calendário não tem';
  @override
  String get storyDatesMoved => 'Estas datas indicariam outro dia';
  @override
  String get storyDatesLeave => 'Deixar as datas';
  @override
  String get storyDatesMove => 'Mover as datas';
  @override
  String get timelineTitle => 'Linha do tempo';
  @override
  String get timelineChronology => 'Cronologia';
  @override
  String get timelinePlot => 'Enredo';
  @override
  String get timelineCompact => 'Compacta';
  @override
  String get timelineToScale => 'À escala';
  @override
  String get timelineOutOfOrder => 'Contada fora de ordem';
  @override
  String get timelineNoDate => 'Sem data';
  @override
  String get timelineAbout =>
      'Dê uma data a uma nota e fica aqui, na ordem em que as coisas '
      'acontecem.';
  @override
  String get timelineChanged => 'Não foi feito: a nota mudou. Tente novamente.';
  @override
  String get timelineBoth => 'Cronologia e enredo';
  @override
  String get timelinePresent => 'Presente';
  @override
  String get timelineTwice => 'Em duas cenas ao mesmo tempo';
  @override
  String get timelineSetTime => 'Definir uma hora';
  @override
  String get timelineRows => 'Linhas…';
  @override
  String get timelineAllRows => 'Todas';
  @override
  String get novelUntil => 'Até';
  @override
  String get novelWhen => 'Quando';
  @override
  String get novelPov => 'Ponto de vista';
  @override
  String get novelStatus => 'Estado';
  @override
  String get novelPortrait => 'Retrato';
  @override
  String get novelRole => 'Papel';
  @override
  String get novelAge => 'Idade';
  @override
  String get novelBorn => 'Nascimento';
  @override
  String get novelHome => 'Vive em';
  @override
  String get novelWants => 'Quer';
  @override
  String get novelFears => 'Teme';
  @override
  String get novelTies => 'Laços';
  @override
  String get novelPicture => 'Imagem';
  @override
  String get novelIdea => 'Ideia';
  @override
  String get novelDraft => 'Rascunho';
  @override
  String get novelRevision => 'Revisão';
  @override
  String get novelDone => 'Concluída';
  @override
  String get novelProtagonist => 'Protagonista';
  @override
  String get novelAlly => 'Aliado';
  @override
  String get novelAntagonist => 'Antagonista';
  @override
  String get novelSpeaks => 'Como fala';
  @override
  String get novelChanges => 'O que muda';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” precisa das suas definições por baixo, por exemplo label: Nome';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'tipo de campo desconhecido “$name”; os tipos são: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'definição desconhecida “$name”; um campo tem: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: precisa de uma lista, por exemplo [a, b]';
  @override
  String get newWhiteboardHere => 'Novo quadro branco aqui';
  @override
  String get newWhiteboardTitle => 'Novo quadro branco';
  @override
  String get newWhiteboardDefault => 'O meu quadro branco';
  @override
  String get whiteboardChangedSize => 'Tamanho alterado';
  @override
  String get whiteboardChangedText => 'Texto alterado';
  @override
  String get whiteboardChangedColor => 'Cor alterada';
  @override
  String get whiteboardChangedName => 'Nome alterado';
  @override
  String get whiteboardChangedFile => 'Outro ficheiro';
  @override
  String get whiteboardChangedPart => 'Outra parte do ficheiro';
  @override
  String get whiteboardChangedAddress => 'Outro endereço';
  @override
  String get whiteboardChangedBackground => 'Fundo alterado';
  @override
  String get whiteboardChangedKind => 'Outro tipo de cartão';
  @override
  String get whiteboardChangedOther => 'Outros detalhes alterados';
  @override
  String get whiteboardChangedLabel => 'Etiqueta alterada';
  @override
  String get whiteboardChangedCards => 'Entre outros cartões';
  @override
  String get whiteboardChangedEnds => 'Lados ou extremidades alterados';
  @override
  String get whiteboardEmpty => 'Este quadro branco está vazio.';
  @override
  String get whiteboardUnreadable => 'Não foi possível ler este quadro branco.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: um texto foi alterado em dois sítios. Ambos foram mantidos, '
      'lado a lado.';
  @override
  String get whiteboardChangedOnDisk =>
      'Outro programa alterou este quadro branco. Essa versão está guardada no '
      'histórico.';
  @override
  String get whiteboardSaveFailed =>
      'Não foi possível guardar este quadro branco. O Niman vai tentar '
      'novamente.';
  @override
  String get whiteboardGone =>
      'Este quadro branco já não está no disco. O seu conteúdo mantém-se aqui.';
  @override
  String get whiteboardSaveAgain => 'Guardar novamente';
  @override
  String get whiteboardAddText => 'Adicionar cartão de texto';
  @override
  String get whiteboardFit => 'Ajustar ao ecrã';
  @override
  String get whiteboardCards => 'Cartões';
  @override
  String get whiteboardArrows => 'Setas';
  @override
  String get whiteboardTurnUndoNotice =>
      'O cartão voltou a ser texto; a nota fica na biblioteca.';
  @override
  String get whiteboardIdTwice =>
      'Não alterado: outro cartão ou seta no ficheiro tem o mesmo id.';
  @override
  String get whiteboardOutsideGroups => 'Fora dos grupos';
  @override
  String get whiteboardNoteMissing => 'Nota não encontrada';
  @override
  String get whiteboardLookFor => 'Procurá-la';
  @override
  String whiteboardInGroup(String group) => 'Em $group';
  @override
  String whiteboardArrowTo(String names) => 'Seta para $names';
  @override
  String whiteboardArrowFrom(String names) => 'Seta de $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Seta nos dois sentidos com $names';
  @override
  String whiteboardArrowLine(String names) => 'Linha até $names';
  @override
  String get whiteboardConnectCard => 'Ligar a outro cartão';
  @override
  String get whiteboardMoveToGroup => 'Mover para outro grupo';
  @override
  String get whiteboardAddToGroup => 'Adicionar um cartão aqui';
  @override
  String get whiteboardAddHere => 'Adicionar no centro do ecrã';
  @override
  String get whiteboardAddLibraryNote => 'Nota ou ficheiro da biblioteca';
  @override
  String get whiteboardAddSystemFile => 'Imagem ou ficheiro';
  @override
  String get whiteboardAddFromLibrary => 'Adicionar uma nota ou um ficheiro';
  @override
  String get whiteboardFindFile => 'Procurar notas e ficheiros';
  @override
  String get whiteboardAlreadyHere => 'Já está neste quadro branco';
  @override
  String get whiteboardEditText => 'Editar o texto';
  @override
  String get whiteboardFileMissing => 'Ficheiro não encontrado';
  @override
  String get whiteboardKindText => 'Texto';
  @override
  String get whiteboardKindNote => 'Nota';
  @override
  String get whiteboardKindPicture => 'Imagem';
  @override
  String get whiteboardKindBook => 'Livro';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Banda desenhada';
  @override
  String get whiteboardKindAudio => 'Áudio';
  @override
  String get whiteboardKindVideo => 'Vídeo';
  @override
  String get whiteboardKindWhiteboard => 'Quadro branco';
  @override
  String get whiteboardKindFile => 'Ficheiro';
  @override
  String get whiteboardKindPage => 'Página web';
  @override
  String get whiteboardKindGroup => 'Grupo';
  @override
  String get whiteboardKindOther => 'Cartão';
  @override
  String get whiteboardEmptyText => 'Texto vazio';
  @override
  String get whiteboardUnnamedGroup => 'Grupo sem nome';
  @override
  String get whiteboardOpenAddressTitle => 'Abrir com outra aplicação?';
  @override
  String get whiteboardOpenAddressBody =>
      'Este endereço não é uma página web. Será aberto por outra aplicação:';
  @override
  String get whiteboardConnectPrompt => 'Toque no cartão a que leva';
  @override
  String get whiteboardAddCard => 'Adicionar';
  @override
  String get whiteboardGroupName => 'Nome do grupo';
  @override
  String get whiteboardArrowLabel => 'Etiqueta da seta';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Seta de «$from» para «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Ponta no início';
  @override
  String get whiteboardArrowHeadEnd => 'Ponta no fim';
  @override
  String get whiteboardConnect => 'Ligar';
  @override
  String whiteboardConnectFrom(String name) => 'De «$name»';
  @override
  String get whiteboardBringToFront => 'Trazer para a frente';
  @override
  String get whiteboardSendToBack => 'Enviar para trás';
  @override
  String get whiteboardTurnIntoNote => 'Transformar em nota';
  @override
  String get whiteboardCopyCards => 'Copiar os cartões';
  @override
  String get whiteboardPaste => 'Colar';
  @override
  String get whiteboardColorCyan => 'Ciano';
  @override
  String get whiteboardChooseText => 'Escolher o texto';
  @override
  String whiteboardTextsTwice(int count) =>
      'Textos mantidos duas vezes: $count';
  @override
  String whiteboardChosen(int count) => 'Selecionados: $count';
  @override
  String get whiteboardFirstText => 'Primeiro texto';
  @override
  String get whiteboardSecondText => 'Segundo texto';
  @override
  String get whiteboardMergedAlready => 'Já combinado';
  @override
  String get whiteboardFromElsewhere => 'De outro lugar';
  @override
  String get whiteboardExportPdf => 'Exportar como PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom a 100%';
  @override
  String get whiteboardNameNewNote => 'Nome da nota';
  @override
  String get whiteboardWebAddress => 'Endereço da página';
  @override
  String get whiteboardSelectionLabel => 'Elementos selecionados';
  @override
  String get kanbanColumnTodo => 'Por fazer';
  @override
  String get kanbanColumnDoing => 'Em curso';
  @override
  String get kanbanColumnDone => 'Concluído';
  @override
  String get showKanbanTooltip => 'Mostrar o quadro';
  @override
  String get kanbanAddCard => 'Adicionar um cartão';
  @override
  String get kanbanAddColumn => 'Adicionar uma coluna';
  @override
  String get kanbanCardHint => 'Título do cartão';
  @override
  String get kanbanColumnHint => 'Nome da coluna';
  @override
  String get kanbanCardActions => 'Ações do cartão';
  @override
  String get kanbanColumnActions => 'Ações da coluna';
  @override
  String get kanbanDeleteColumn => 'Excluir coluna';
  @override
  String get kanbanMoveLeft => 'Mover para a esquerda';
  @override
  String get kanbanMoveRight => 'Mover para a direita';
  @override
  String get kanbanMoveUp => 'Mover para cima';
  @override
  String get kanbanMoveDown => 'Mover para baixo';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Cartão $position de $total, coluna $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Movido para $column, posição $position de $total';
  @override
  String get kanbanMoveTo => 'Mover para…';
  @override
  String get kanbanLongPressHint => 'Mantenha um cartão premido para o mover';
  @override
  String get kanbanEmptyColumn => 'Não há cartões nesta coluna';
  @override
  String get kanbanEditCard => 'Editar cartão';
  @override
  String get kanbanSetLimit => 'Definir limite de cartões…';
  @override
  String get kanbanClearLimit => 'Remover o limite';
  @override
  String get kanbanLimitHint => 'Máximo de cartões na coluna';
  @override
  String get kanbanCollapseColumn => 'Recolher coluna';
  @override
  String get kanbanExpandColumn => 'Expandir coluna';
  @override
  String get kanbanUnsorted => 'Sem coluna';
  @override
  String get kanbanQueryNoColumns =>
      'Adicione uma lista columns: ao frontmatter para definir as colunas do '
      'quadro.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Nenhuma nota tem ainda a etiqueta #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Abrir $path';
  @override
  String get tasksForNoteTitle => 'Tarefas desta nota';
  @override
  String get tasksForNoteEmpty => 'Nenhuma tarefa aponta para esta nota';
  @override
  String get tasksForNoteNew => 'Nova tarefa';
  @override
  String get tasksForNoteNewHere => 'Nova tarefa para esta nota';
  @override
  String get moveToTasks => 'Mover para tarefas';
  @override
  String get moveToTasksConfirm => 'Mover';
  @override
  String get movedToTasksOne => 'Movido para tarefas';
  @override
  String movedToTasks(int n) => '$n movidas para tarefas';
  @override
  String get moveToTasksHasSubItems => 'Tem subitens — mova-os primeiro';
  @override
  String get moveToTasksNeedsItem =>
      'Coloque o cursor num item com caixa de seleção';
  @override
  String get moveToTasksSubtitle =>
      'Transforma os itens com caixa em tarefas e retira-os da nota';
  @override
  String get todoBlockTitle => 'Tarefas';
  @override
  String get todoBlockLinkedHere => 'ligadas aqui';
  @override
  String todoBlockLinkedTo(String note) => 'ligadas a $note';
  @override
  String todoBlockProject(String name) => 'projeto $name';
  @override
  String todoBlockContext(String name) => 'contexto $name';
  @override
  String todoBlockTag(String name) => 'etiqueta $name';
  @override
  String viewNot(String what) => 'não $what';
  @override
  String viewWith(String what) => 'com $what';
  @override
  String viewWithout(String what) => 'sem $what';
  @override
  String get todoBlockDueOverdue => 'em atraso';
  @override
  String get todoBlockDueToday => 'vence hoje';
  @override
  String todoBlockDueWithin(int days) => 'vence nos próximos $days dias';
  @override
  String todoBlockDueOn(String date) => 'vence $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'vence de $from a $to';
  @override
  String todoBlockPriority(String range) => 'prioridade $range';
  @override
  String get todoBlockDoneOnly => 'concluídas';
  @override
  String get todoBlockOpenAndDone => 'abertas e concluídas';
  @override
  String get todoBlockSortPriority => 'por prioridade';
  @override
  String get todoBlockSortFile => 'na ordem do ficheiro';
  @override
  String todoBlockUnknownKey(String key) => 'Chave desconhecida $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Chave desconhecida $key — quis dizer $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Não é possível ler “$value” para $key. Esperado: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key precisa de um valor';
  @override
  String get todoBlockNoColon => 'Esperado “chave: valor”';
  @override
  String todoBlockRepeatedKey(String key) => '$key foi indicada duas vezes';
  @override
  String todoBlockLine(int n) => 'Linha $n do bloco';
  @override
  String todoBlockNoNote(String name) => 'Nenhuma nota corresponde a $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Várias notas correspondem a $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'todos os dias' : 'a cada $n dias';
  @override
  String recurWeeks(int n) => n == 1 ? 'toda semana' : 'a cada $n semanas';
  @override
  String recurMonths(int n) => n == 1 ? 'todo mês' : 'a cada $n meses';
  @override
  String recurYears(int n) => n == 1 ? 'todo ano' : 'a cada $n anos';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'todo dia útil' : 'a cada $n dias úteis';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = (const <int>{1, 2, 3, 4, 5}.contains(weekday)
        ? const ['1.ª', '2.ª', '3.ª', '4.ª', 'última']
        : const ['1.º', '2.º', '3.º', '4.º', 'último'])[i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, a partir do vencimento';
  @override
  String get todoRepeat => 'Repetir';
  @override
  String get todoRepeatNever => 'Nunca';
  @override
  String get todoRepeatCustom => 'Personalizado…';
  @override
  String get recurEvery => 'A cada';
  @override
  String get recurUnitDays => 'Dias';
  @override
  String get recurUnitWeeks => 'Semanas';
  @override
  String get recurUnitMonths => 'Meses';
  @override
  String get recurUnitYears => 'Anos';
  @override
  String get recurFromDueDate => 'A partir do vencimento';
  @override
  String get recurFromCompletion => 'A partir da conclusão';

  @override
  String get settingsSectionDictionaries => 'Dicionários';

  @override
  String get dictionariesIntro =>
      'Os significados são procurados em dicionários guardados neste '
      'dispositivo, um por idioma. Uma consulta nunca vai para a rede.';

  @override
  String get dictionariesInstalled => 'Instalados';

  @override
  String get dictionariesDownload => 'Baixar um dicionário';

  @override
  String get dictionariesSearchHint => 'Procurar um idioma';

  @override
  String get dictionariesNoneInstalled =>
      'Ainda não há nenhum dicionário instalado.';

  @override
  String get dictionariesUnavailable =>
      'Ainda não há dicionários disponíveis para baixar.';

  @override
  String get dictionariesNoMatch => 'Nenhum idioma corresponde à pesquisa.';

  @override
  String get dictionariesAllInstalled =>
      'Todos os dicionários disponíveis estão instalados.';

  @override
  String dictionaryDefinitions(String language) => 'Definições: $language';

  @override
  String dictionaryServes(String languages) => 'Para $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Excluir o dicionário de $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Libera $size. Você pode baixá-lo de novo.';

  @override
  String get dictionaryUnpacking => 'Descompactando…';

  @override
  String dictionaryIndexing(int percent) => 'Criando o índice… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Não pode ser usado: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Não foi possível excluir o dicionário de $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Idioma de um PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'Um PDF não diz em que idioma está: usa-se o primeiro idioma de '
      'ortografia da biblioteca até você alterá-lo no painel de '
      'significados. A escolha fica guardada para esse arquivo.';

  @override
  String get dictionaryNotice =>
      'Os dicionários ficam na pasta de dados do app, não na biblioteca: não '
      'são sincronizados e não são notas. O índice de um dicionário se '
      'reconstrói sozinho se for apagado.';

  @override
  String get dictionaryLicense =>
      'Textos do Wiktionary, CC BY-SA 4.0 e GFDL, extraídos com o wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Não foi possível criar o índice: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Significado';

  @override
  String get lookUpSelectWord => 'Selecione uma palavra para ver o significado';

  @override
  String get lookUpCopy => 'Copiar a definição';

  @override
  String get lookUpAnnotate => 'Anotar com a definição';

  @override
  String get lookUpLanguageTitle => 'Pesquisar em';

  @override
  String get lookUpBack => 'Voltar à pesquisa anterior';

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
  String lookUpAlsoSpelled(String spelling) => 'Também escrito «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Definição em inglês';

  @override
  String get lookUpDidYouMean => 'Quis dizer';

  @override
  String get lookUpNearby => 'Entradas próximas';

  @override
  String lookUpNoDefinition(String language) => '$language · sem definição';

  @override
  String lookUpNotFound(String language) =>
      'O dicionário de $language não tem entrada para isto, nem uma forma da '
      'qual derivá-lo.';

  @override
  String lookUpNoPack(String language) =>
      'Não há dicionário de $language neste dispositivo.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Baixar $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'ou alterar o idioma';

  @override
  String lookUpNoPackOffered(String language) =>
      'Ainda não há dicionário de $language disponível para baixar.';

  @override
  String lookUpUnavailable(String language) =>
      'O dicionário de $language não pode ser usado.';

  @override
  String get lookUpOpenSettings => 'Abrir os dicionários nas Configurações';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'substantivo',
    'name': 'nome próprio',
    'verb': 'verbo',
    'adj': 'adjetivo',
    'adv': 'advérbio',
    'pron': 'pronome',
    'det': 'determinante',
    'prep': 'preposição',
    'postp': 'posposição',
    'conj': 'conjunção',
    'intj': 'interjeição',
    'num': 'numeral',
    'article': 'artigo',
    'particle': 'partícula',
    'prefix': 'prefixo',
    'suffix': 'sufixo',
    'phrase': 'locução',
    'proverb': 'provérbio',
    'abbrev': 'abreviatura',
    'contraction': 'contração',
    'masculine': 'masculino',
    'feminine': 'feminino',
    'neuter': 'neutro',
    'common': 'género comum',
    'singular': 'singular',
    'plural': 'plural',
    'dual': 'dual',
    'first-person': 'primeira pessoa',
    'second-person': 'segunda pessoa',
    'third-person': 'terceira pessoa',
    'present': 'presente',
    'past': 'passado',
    'future': 'futuro',
    'imperfect': 'imperfeito',
    'preterite': 'pretérito',
    'participle': 'particípio',
    'infinitive': 'infinitivo',
    'gerund': 'gerúndio',
    'indicative': 'indicativo',
    'subjunctive': 'conjuntivo',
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
    'active': 'ativo',
    'passive': 'passivo',
    'alternative': 'forma alternativa',
  };

  @override
  String get shortcutReaderSection => 'Leitura de livros e PDFs';

  @override
  String get diagramBuilderTitleFlowchart => 'Novo fluxograma';
  @override
  String get diagramBuilderTitleSequence => 'Novo diagrama de sequência';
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
  String get diagramBuilderAddTopicUnder => 'Adicionar um tema abaixo deste';
  @override
  String get diagramBuilderAddTopicBeside => 'Adicionar um tema ao lado deste';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Excluir este tema?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Excluí-lo também exclui os temas abaixo dele: $count.';
  @override
  String get diagramBuilderShapePlain => 'Sem contorno';
  @override
  String get diagramBuilderShapeCloud => 'Nuvem';
  @override
  String get diagramBuilderShapeBang => 'Explosão';
  @override
  String get diagramBuilderTitleGantt => 'Novo gráfico de Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Editar gráfico de Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gráfico de Gantt. Tarefas: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Adicione uma tarefa para ver o gráfico.';
  @override
  String get diagramBuilderAddTask => 'Tarefa';
  @override
  String get diagramBuilderAddTaskAfter => 'Adicionar uma tarefa depois desta';
  @override
  String get diagramBuilderTaskStarts => 'Começa';
  @override
  String get diagramBuilderTaskEnds => 'Termina';
  @override
  String get diagramBuilderTaskPrevious => 'Quando a anterior termina';
  @override
  String get diagramBuilderTaskOnDate => 'Em uma data';
  @override
  String diagramBuilderTaskUntil(String name) => 'Até o início de: $name';
  @override
  String get diagramBuilderTaskLasts => 'Dura';
  @override
  String get diagramBuilderTaskHours => 'Horas';
  @override
  String get diagramBuilderTaskMinutes => 'Minutos';
  @override
  String diagramBuilderTaskDateInvalid(String format) => 'Escreva como $format';
  @override
  String get diagramBuilderTaskProgress => 'Andamento';
  @override
  String get diagramBuilderTaskPlanned => 'Planejada';
  @override
  String get diagramBuilderTaskActive => 'Em andamento';
  @override
  String get diagramBuilderTaskDone => 'Concluída';
  @override
  String get diagramBuilderTaskCritical => 'Crítica';
  @override
  String get diagramBuilderTaskMilestone => 'Marco';
  @override
  String get diagramBuilderDaysOff => 'Dias de folga';
  @override
  String get diagramBuilderDayOff => 'Data';
  @override
  String get diagramBuilderAxisFormat => 'Datas no eixo';
  @override
  String get diagramBuilderTitleTimeline => 'Nova cronologia';
  @override
  String get diagramBuilderEditTitleTimeline => 'Editar cronologia';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Cronologia. Períodos: $periods. Eventos: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Adicione um período para ver a cronologia.';
  @override
  String get diagramBuilderAddPeriod => 'Período';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Excluir este período?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Excluí-lo também exclui os eventos dele: $count.';
  @override
  String get diagramBuilderTitleState => 'Novo diagrama de estados';
  @override
  String get diagramBuilderEditTitleState => 'Editar diagrama de estados';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagrama de estados. Estados: $states. Setas: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Adicione um estado para ver o diagrama.';
  @override
  String diagramBuilderStatesTab(int count) => 'Estados $count';
  @override
  String get diagramBuilderAddState => 'Estado';
  @override
  String get diagramBuilderAddStateAfter => 'Adicionar um estado depois deste';
  @override
  String get diagramBuilderAddStateBeside =>
      'Adicionar um estado ao lado deste';
  @override
  String get diagramBuilderShapeStart => 'Início';
  @override
  String get diagramBuilderShapeEnd => 'Fim';
  @override
  String get diagramBuilderShapeFork => 'Divisão ou junção';
  @override
  String get diagramBuilderNoStates =>
      'Nenhum estado ainda. Adicione um abaixo.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Nenhuma seta ainda. Ligue dois estados com Seta.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Excluir este estado?';
  @override
  String diagramBuilderGroupStates(int count) => 'Estados no grupo: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Nenhum grupo ainda. Um grupo é um estado que contém outros.';
  @override
  String diagramBuilderNoteOn(String name) => 'Nota sobre: $name';
  @override
  String get diagramBuilderClose => 'Fechar';
  @override
  String get diagramBuilderInsert => 'Inserir';
  @override
  String get diagramBuilderDiscardTitle => 'Descartar este diagrama?';
  @override
  String get diagramBuilderDiscardBody =>
      'O que você criou aqui ainda não está na nota.';
  @override
  String get diagramBuilderDiscard => 'Descartar';
  @override
  String get diagramBuilderKeepEditing => 'Continuar editando';
  @override
  String get diagramBuilderPreviewCaption =>
      'Desenhado pelo Niman, como aparecerá na nota';
  @override
  String get diagramBuilderMermaidText => 'Texto Mermaid';
  @override
  String get diagramBuilderFit => 'Ajustar à vista';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Fluxograma. Passos: $steps. Setas: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagrama de sequência. Participantes: $participants. Mensagens e notas: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Gráfico circular. Fatias: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Adicione um passo para ver o fluxograma.';
  @override
  String get diagramBuilderEmptySequence =>
      'Adicione um participante para ver o diagrama.';
  @override
  String get diagramBuilderEmptyPie =>
      'Adicione uma fatia com valor acima de zero para ver o gráfico.';
  @override
  String get diagramBuilderCannotDraw => 'Ainda não é possível desenhar isto.';
  @override
  String get diagramBuilderMore => 'Mais ações';
  @override
  String get diagramBuilderDragHandle => 'Arraste para reordenar';
  @override
  String get diagramBuilderLabel => 'Rótulo';
  @override
  String get diagramBuilderText => 'Texto';
  @override
  String get diagramBuilderFrom => 'De';
  @override
  String get diagramBuilderTo => 'Para';
  @override
  String get diagramBuilderTitle => 'Título';
  @override
  String get diagramBuilderShowValues => 'Mostrar valores';
  @override
  String get diagramBuilderSlices => 'Fatias';
  @override
  String diagramBuilderTotal(String total) => '$total no total';
  @override
  String get diagramBuilderAddSlice => 'Fatia';
  @override
  String get diagramBuilderValue => 'Valor';
  @override
  String get diagramBuilderValueDown => 'Diminuir valor';
  @override
  String get diagramBuilderValueUp => 'Aumentar valor';
  @override
  String get diagramBuilderValueInvalid => 'Digite um número acima de zero';
  @override
  String get diagramBuilderDirection => 'Direção';
  @override
  String get diagramBuilderDirectionDown => 'Para baixo';
  @override
  String get diagramBuilderDirectionRight => 'Para a direita';
  @override
  String get diagramBuilderDirectionUp => 'Para cima';
  @override
  String get diagramBuilderDirectionLeft => 'Para a esquerda';
  @override
  String diagramBuilderStepsTab(int count) => 'Passos $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Setas $count';
  @override
  String get diagramBuilderAddStep => 'Passo';
  @override
  String get diagramBuilderAddChoice => 'Decisão';
  @override
  String get diagramBuilderAddArrow => 'Seta';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Caixa';
  @override
  String get diagramBuilderShapeRounded => 'Caixa arredondada';
  @override
  String get diagramBuilderShapePill => 'Pílula';
  @override
  String get diagramBuilderShapeChoice => 'Decisão';
  @override
  String get diagramBuilderShapeCircle => 'Círculo';
  @override
  String get diagramBuilderNoSteps => 'Nenhum passo ainda. Adicione um abaixo.';
  @override
  String get diagramBuilderNoArrows =>
      'Nenhuma seta ainda. Ligue dois passos com Seta.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Excluir este passo?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Excluí-lo também exclui as setas ligadas a ele: $arrows.';
  @override
  String get diagramBuilderEdit => 'Editar';
  @override
  String get diagramBuilderNewArrow => 'Nova seta';
  @override
  String get diagramBuilderEditArrow => 'Editar seta';
  @override
  String get diagramBuilderSwap => 'Trocar origem e destino';
  @override
  String get diagramBuilderLine => 'Linha';
  @override
  String get diagramBuilderLineSolid => 'Contínua';
  @override
  String get diagramBuilderLineDotted => 'Pontilhada';
  @override
  String get diagramBuilderLineThick => 'Grossa';
  @override
  String get diagramBuilderLineHidden => 'Oculta';
  @override
  String get diagramBuilderEnds => 'Pontas';
  @override
  String get diagramBuilderEndsArrow => 'Seta';
  @override
  String get diagramBuilderEndsBoth => 'Dos dois lados';
  @override
  String get diagramBuilderEndsNone => 'Nenhuma';
  @override
  String get diagramBuilderEndsCircle => 'Círculo';
  @override
  String get diagramBuilderEndsCross => 'Cruz';
  @override
  String get diagramBuilderArrowAdd => 'Adicionar seta';
  @override
  String get diagramBuilderArrowSave => 'Salvar';
  @override
  String get diagramBuilderAddAfter => 'Adicionar um passo depois deste';
  @override
  String get diagramBuilderAddBeside => 'Adicionar um passo ao lado deste';

  @override
  String get diagramBuilderDrawingTab => 'Desenho';

  @override
  String get diagramBuilderListTab => 'Lista';

  @override
  String get diagramBuilderDragToConnect => 'Arraste para ligar';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Adicionar um participante depois deste';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Círculo duplo';
  @override
  String get diagramBuilderShapeSubroutine => 'Subprocesso';
  @override
  String get diagramBuilderShapeDatabase => 'Banco de dados';
  @override
  String get diagramBuilderShapeHexagon => 'Hexágono';
  @override
  String get diagramBuilderShapeFlag => 'Bandeira';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Paralelogramo inclinado para a direita';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paralelogramo inclinado para a esquerda';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapézio';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapézio invertido';
  @override
  String get diagramBuilderColour => 'Cor';
  @override
  String get diagramBuilderColourNone => 'Nenhuma';
  @override
  String get diagramBuilderColourGrey => 'Cinza';
  @override
  String get diagramBuilderColourRed => 'Vermelho';
  @override
  String get diagramBuilderColourOrange => 'Laranja';
  @override
  String get diagramBuilderColourYellow => 'Amarelo';
  @override
  String get diagramBuilderColourGreen => 'Verde';
  @override
  String get diagramBuilderColourTeal => 'Verde-azulado';
  @override
  String get diagramBuilderColourBlue => 'Azul';
  @override
  String get diagramBuilderColourPurple => 'Roxo';
  @override
  String get diagramBuilderColourOther => 'Outra…';
  @override
  String get diagramBuilderColourCustom => 'Personalizada';
  @override
  String diagramBuilderColourClass(String name) => 'Classe: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupos $count';
  @override
  String get diagramBuilderGroup => 'Grupo';
  @override
  String get diagramBuilderGroupNone => 'Sem grupo';
  @override
  String get diagramBuilderGroupNew => 'Novo grupo';
  @override
  String diagramBuilderGroupSteps(int count) => 'Passos no grupo: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Nenhum grupo ainda. Um grupo é uma moldura com título em volta de '
      'alguns passos.';
  @override
  String get diagramBuilderDirectionAsChart => 'Igual ao fluxograma';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Remover este grupo?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'O que está dentro dele fica. As setas ligadas ao grupo também são '
      'removidas: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Excluir algumas setas?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Uma seta não pode tocar um grupo vazio nem ligar um grupo ao que está '
      'dentro dele. Setas a excluir: $arrows.';
  @override
  String get diagramBuilderKept => 'Mantido como está escrito';
  @override
  String diagramBuilderKeptAfter(String name) => 'Depois de: $name';
  @override
  String get diagramBuilderKeptAtStart => 'No início';
  @override
  String get diagramBuilderBlock => 'Bloco';
  @override
  String get diagramBuilderBlockAlt => 'Alternativas';
  @override
  String get diagramBuilderBlockOpt => 'Opcional';
  @override
  String get diagramBuilderBlockLoop => 'Repetição';
  @override
  String get diagramBuilderBlockPar => 'Em paralelo';
  @override
  String get diagramBuilderBlockCritical => 'Crítico';
  @override
  String get diagramBuilderBlockBreak => 'Interrupção';
  @override
  String get diagramBuilderBlockRect => 'Fundo colorido';
  @override
  String get diagramBuilderBlockSection => 'Seção';
  @override
  String get diagramBuilderBlockAddSection => 'Adicionar uma seção';
  @override
  String diagramBuilderBlockEnd(String block) => 'Fim do bloco: $block';
  @override
  String get diagramBuilderBlockWrap => 'Colocar em um bloco';
  @override
  String get diagramBuilderActivationStart => 'Fica ativo';
  @override
  String get diagramBuilderActivationEnd => 'Deixa de estar ativo';
  @override
  String get diagramBuilderActivity => 'Atividade';
  @override
  String get diagramBuilderActivityNone => 'Sem alteração';
  @override
  String get diagramBuilderActivityReceiver => 'Quem recebe fica ativo';
  @override
  String get diagramBuilderActivitySender => 'Quem envia deixa de estar ativo';
  @override
  String get diagramBuilderActivityStray =>
      'Não estava ativo aqui, por isso outros apps Mermaid recusam este '
      'diagrama.';
  @override
  String get diagramBuilderNumbering => 'Números das mensagens';
  @override
  String get diagramBuilderNumberingOn => 'Visíveis a partir daqui';
  @override
  String get diagramBuilderNumberingOff => 'Ocultos a partir daqui';
  @override
  String get diagramBuilderNumberingStart => 'Primeiro número';
  @override
  String get diagramBuilderNumberingStep => 'Incremento';
  @override
  String get diagramBuilderBox => 'Moldura';
  @override
  String get diagramBuilderBoxNone => 'Sem moldura';
  @override
  String get diagramBuilderBoxNew => 'Nova moldura';
  @override
  String get diagramBuilderParticipants => 'Quem participa';
  @override
  String get diagramBuilderParticipant => 'Participante';
  @override
  String get diagramBuilderActor => 'Ator';
  @override
  String get diagramBuilderName => 'Nome';
  @override
  String get diagramBuilderMoveLeft => 'Mover para a esquerda';
  @override
  String get diagramBuilderMoveRight => 'Mover para a direita';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Remover este participante?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Removê-lo também remove as mensagens e notas que o citam: $count.';
  @override
  String get diagramBuilderRemove => 'Remover';
  @override
  String get diagramBuilderMessages => 'Mensagens, em ordem';
  @override
  String get diagramBuilderNoMessages => 'Nenhuma mensagem ainda.';
  @override
  String get diagramBuilderAddMessage => 'Mensagem';
  @override
  String get diagramBuilderAddNote => 'Nota';
  @override
  String get diagramBuilderReply => 'Resposta';
  @override
  String get diagramBuilderMessageKind => 'Estilo da seta';
  @override
  String get diagramBuilderMsgRequest => 'Pedido';
  @override
  String get diagramBuilderMsgLine => 'Linha';
  @override
  String get diagramBuilderMsgDashedLine => 'Linha tracejada';
  @override
  String get diagramBuilderMsgCross => 'Cruz';
  @override
  String get diagramBuilderMsgDashedCross => 'Cruz tracejada';
  @override
  String get diagramBuilderMsgAsync => 'Assíncrono';
  @override
  String get diagramBuilderMsgDashedAsync => 'Assíncrono tracejado';
  @override
  String get diagramBuilderNotePlacement => 'Onde';
  @override
  String get diagramBuilderNoteLeft => 'À esquerda de';
  @override
  String get diagramBuilderNoteRight => 'À direita de';
  @override
  String get diagramBuilderNoteOver => 'Sobre';
  @override
  String get diagramBuilderNoteAcross => 'Até';
  @override
  String get diagramBuilderNoteAcrossNone => 'Apenas um';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Editar fluxograma';
  @override
  String get diagramBuilderEditTitleSequence => 'Editar diagrama de sequência';
  @override
  String get diagramBuilderEditTitlePie => 'Editar gráfico circular';
  @override
  String get diagramBuilderSave => 'Salvar';
  @override
  String get diagramEdit => 'Editar diagrama';
  @override
  String get diagramEditAsText => 'Editar como texto';
  @override
  String get diagramSaveImage => 'Guardar como imagem';
  @override
  String get diagramRefusedTitle => 'Este diagrama não pode ser editado aqui';
  @override
  String diagramRefusedLine(int line, String reason) => 'Linha $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Este diagrama tem linhas demais para ser editado com conforto aqui. '
      'Edite-o como texto.';
  @override
  String get diagramRefusedNested =>
      'Este diagrama está dentro de uma citação ou de uma lista, onde o editor '
      'visual não consegue alcançá-lo. Edite-o como texto.';
  @override
  String get diagramChangedTitle => 'O diagrama mudou';
  @override
  String get diagramChangedBody =>
      'O diagrama na nota não é o que você abriu: ele foi alterado nesse '
      'meio-tempo. Salvar sobrescreveria essa alteração.';
  @override
  String get diagramChangedAddBelow => 'Adicionar abaixo como novo diagrama';
  @override
  String get diagramIssueComment =>
      'Tem um comentário (uma linha que começa com %%).';
  @override
  String get diagramIssueDirective => 'Tem uma diretiva %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Tem um bloco front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Tem uma linha de estilo que o editor visual não consegue associar ao '
      'que ela estiliza (class ou linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Tem um subgraph que o editor visual não consegue manter: um com nome '
      'já usado, um vazio com uma seta até ele ou uma direção fora de '
      'qualquer subgraph.';
  @override
  String get diagramIssueBlock =>
      'Tem um else, and, option ou end que não corresponde ao seu bloco.';
  @override
  String get diagramIssueGroup =>
      'Tem um box vazio ou que contém mais do que participantes lado a lado.';
  @override
  String get diagramIssueLifeline =>
      'Um participante é criado ou destruído no meio do diagrama (create ou '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Tem texto de acessibilidade que o editor visual não mantém.';
  @override
  String get diagramIssueEdge =>
      'Uma seta está escrita em um estilo que o editor visual não oferece.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Algo está definido duas vezes, de duas formas diferentes.';
  @override
  String get diagramIssueMessageArrow =>
      'Uma mensagem usa uma seta que o editor visual não oferece.';
  @override
  String get diagramIssueNotePlacement =>
      'Uma nota está sobre participantes de um jeito que o editor visual não '
      'oferece.';
  @override
  String get diagramIssueIdentifier => 'Um id não pode ser mantido como está.';
  @override
  String get diagramIssueValue =>
      'Uma fatia tem um valor que não é maior que zero.';
  @override
  String get diagramIssueUnknownStatement =>
      'O editor visual não conhece esta instrução.';
  @override
  String get diagramIssueSyntaxError =>
      'O Mermaid não consegue ler esta linha.';
  @override
  String get diagramIssueWrongKind =>
      'Não há um formulário para este tipo de diagrama.';
  @override
  String get diagramIssueNotEquivalent =>
      'O editor visual não conseguiu escrever este diagrama de volta '
      'exatamente como ele está desenhado.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Requer o cursor num gráfico circular, num fluxograma ou num diagrama de '
      'sequência';
  @override
  String get commandNeedReadsAloud =>
      'Requer um dispositivo que consiga ler em voz alta';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Página $page de $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Páginas $first–$last de $pages · $percent%';
  @override
  String get comicLookTitle => 'Aspeto das bandas desenhadas';
  @override
  String get comicMoreTooltip => 'Mais para esta banda desenhada';
  @override
  String get comicProgressHint => 'Toque ou arraste para ir para uma página';
  @override
  String get comicAppliesTo => 'Aplica-se a';
  @override
  String get comicScopeThis => 'Esta banda desenhada';
  @override
  String get comicScopeLibrary => 'Todas as bandas desenhadas desta biblioteca';
  @override
  String get comicScopeDevice =>
      'Todas as bandas desenhadas abertas do exterior';
  @override
  String comicScopeThisHint(String name) =>
      '$name: estas escolhas só valem aqui.';
  @override
  String get comicScopeLibraryHint =>
      'O ponto de partida de cada banda desenhada desta biblioteca.';
  @override
  String get comicScopeDeviceHint =>
      'O ponto de partida de cada banda desenhada aberta fora de uma '
      'biblioteca, neste dispositivo.';
  @override
  String get comicModeTitle => 'Leitura';
  @override
  String get comicModePages => 'Uma página de cada vez';
  @override
  String get comicModeStream => 'Fluxo contínuo';
  @override
  String get comicWidthTitle => 'Largura das páginas';
  @override
  String get comicWidthAutomatic => 'Automática';
  @override
  String get comicWidthCustom => 'Personalizada';
  @override
  String get comicWidthWindow => 'Toda a janela';
  @override
  String get comicWidthHint =>
      'Num ecrã mais estreito, as páginas preenchem-no.';
  @override
  String get comicAxisTitle => 'As páginas passam';
  @override
  String get comicAxisHorizontal => 'Na horizontal';
  @override
  String get comicAxisVertical => 'Na vertical';
  @override
  String get comicDirectionTitle => 'Direção';
  @override
  String get comicDirectionLtr => 'Da esquerda para a direita';
  @override
  String get comicDirectionRtl => 'Da direita para a esquerda';
  @override
  String get comicSpreadsTitle => 'Páginas duplas';
  @override
  String get comicSpreadsNever => 'Nunca';
  @override
  String get comicSpreadsWide => 'Em ecrã largo';
  @override
  String get comicSpreadsAlways => 'Sempre';
  @override
  String get comicCoverAloneTitle => 'A capa sozinha';
  @override
  String get comicCoverAloneHint =>
      'Desloca os pares uma página, se as páginas duplas não coincidirem.';
  @override
  String get comicRecognisedManga =>
      'Reconhecida como manga pelo seu ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Reconhecida como webtoon';
  @override
  String get comicRecognisedStrips => 'As suas páginas são tiras longas';
  @override
  String get comicUseLibraryLook => 'Usar o aspeto da biblioteca';
  @override
  String get comicUseDeviceLook =>
      'Usar o aspeto das bandas desenhadas abertas do exterior';
  @override
  String get comicLookSubtitle => 'Páginas ou fluxo, direção, tema';
  @override
  String comicPageLabel(int page) => 'Página $page';
  @override
  String get comicCopyAreaLink => 'Copiar link para esta área';
  @override
  String get annotationPictureHint =>
      'A imagem vai para a nota, guardada na pasta de '
      'anexos, com o link de volta aqui.';
  @override
  String get annotationPictureFailed =>
      'Não foi possível criar uma imagem para esta anotação.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Catálogos';
  @override
  String get shelfYourLibrary => 'a sua biblioteca';
  @override
  String get featureOffCatalogs =>
      'Desativado: apenas os livros da própria biblioteca';
  @override
  String get shelfAddCatalog => 'Adicionar catálogo';
  @override
  String get shelfNoCatalogs =>
      'Ainda não há catálogos. Adicione um para explorar os livros dele.';
  @override
  String get catalogEdit => 'Editar';
  @override
  String get catalogEditTitle => 'Editar catálogo';
  @override
  String get catalogRemove => 'Remover';
  @override
  String catalogRemoveTitle(String name) => 'Remover “$name”?';
  @override
  String get catalogRemoveBody =>
      'O catálogo sai da biblioteca em todos os dispositivos, e a senha dele '
      'sai deste. Os livros já baixados permanecem.';
  @override
  String get catalogAddressLabel => 'Endereço do catálogo';
  @override
  String get catalogName => 'Nome';
  @override
  String get catalogPasswordNote =>
      'A senha fica neste dispositivo, no armazenamento seguro do sistema. O '
      'nome, o endereço e o usuário do catálogo viajam com a biblioteca: os '
      'outros dispositivos pedem apenas a senha.';
  @override
  String get catalogTry => 'Testar';
  @override
  String get catalogAdd => 'Adicionar';
  @override
  String get catalogPlainWarning =>
      'O endereço é http://: a senha e os livros trafegam sem criptografia. '
      'Tudo bem em uma rede doméstica ou em uma VPN.';
  @override
  String catalogFound(String title) => 'Catálogo OPDS “$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'Catálogo OPDS “$title”. Pede usuário e senha.';
  @override
  String get catalogNeedsCredentials => 'O catálogo pede usuário e senha.';
  @override
  String get catalogCredentialsRefused =>
      'O catálogo não aceitou este usuário e esta senha.';
  @override
  String get catalogNotOpds =>
      'Este endereço responde, mas não com um catálogo OPDS.';
  @override
  String get catalogNotFound => 'Não há nada neste endereço.';
  @override
  String get catalogUnreachable => 'Não foi possível acessar o catálogo.';
  @override
  String get catalogAddressEmpty => 'Digite o endereço do catálogo.';
  @override
  String get catalogAddressScheme =>
      'O endereço deve começar com http:// ou https://.';
  @override
  String get catalogAddressCredentials =>
      'Não coloque o usuário e a senha no endereço: eles têm campos próprios.';
  @override
  String get catalogAddressInvalid => 'Isto não é um endereço web.';
  @override
  String catalogPasswordTitle(String name) => 'Senha de “$name”';
  @override
  String catalogPasswordPrompt(String user) =>
      'Este dispositivo ainda não tem a senha de $user. Ela ficará aqui, no '
      'armazenamento seguro do sistema.';
  @override
  String get catalogEnterPassword => 'Digitar senha';
  @override
  String get catalogBack => 'Voltar';
  @override
  String get catalogSearchHint => 'Pesquisar no catálogo';
  @override
  String get catalogEmpty => 'Não há nada aqui.';
  @override
  String get catalogMoreFailed => 'Não foi possível carregar a próxima página.';
  @override
  String get catalogStateDrm =>
      'Protegido por DRM: o Niman não consegue abri-lo';
  @override
  String get catalogStateNoFormat => 'Nenhum formato que o Niman consiga abrir';
  @override
  String catalogDownloading(String percent) => 'Baixando $percent%';
  @override
  String get catalogDownloadingUnknown => 'Baixando…';
  @override
  String get catalogFormats => 'Formato';
  @override
  String get catalogFormatNoOpen => 'não abre no Niman';
  @override
  String catalogFromCatalog(String name) => 'Do catálogo $name';
  @override
  String get catalogDownloadIntoLibrary => 'Baixar para a biblioteca';
  @override
  String get tabShelf => 'Livros';
  @override
  String get shelfInLibrary => 'Na biblioteca';
  @override
  String shelfFromCatalog(String name) => 'de $name';
  @override
  String get shelfFromACatalog => 'de um catálogo';
  @override
  String get shelfReading => 'Lendo';
  @override
  String get shelfAll => 'Todos';
  @override
  String get shelfFound => 'Encontrados';
  @override
  String get shelfUnread => 'Não lidos';
  @override
  String get shelfRead => 'Lidos';
  @override
  String get shelfComics => 'Bandas desenhadas';
  @override
  String get shelfKind => 'Formato';
  @override
  String get shelfState => 'Estado de leitura';
  @override
  String get shelfRating => 'Avaliação';
  @override
  String get shelfRatingAny => 'Qualquer avaliação';
  @override
  String get shelfRated => 'Avaliados';
  @override
  String get shelfUnrated => 'Sem avaliação';
  @override
  String shelfStarsAtLeast(int stars) => '$stars estrelas ou mais';
  @override
  String shelfStars(int stars) => '$stars de 5 estrelas';

  @override
  String shelfChapters(int count) => '$count cap.';
  @override
  String get shelfWithReview => 'Com resenha';
  @override
  String get shelfWithHighlights => 'Com destaques';
  @override
  String get shelfOrigin => 'Origem';
  @override
  String get shelfOriginAny => 'Qualquer origem';
  @override
  String get shelfInFolderOnly => 'Só na pasta';
  @override
  String get shelfAuthor => 'Autor';
  @override
  String get shelfAuthorAny => 'Qualquer autor';
  @override
  String get shelfSeries => 'Série';
  @override
  String get shelfSeriesAny => 'Qualquer série';
  @override
  String get shelfFindName => 'Procurar um nome';
  @override
  String get shelfYourRating => 'A sua avaliação';
  @override
  String get shelfRatingHint =>
      'Toque de novo na estrela escolhida para a retirar';
  @override
  String get shelfReview => 'Crítica';
  @override
  String get shelfReviewHint => 'O que achou?';
  @override
  String get shelfReviewWhere =>
      'Guardada no início da nota de anotações do livro';
  @override
  String shelfReadOn(String date) => 'Lido em $date';
  @override
  String get shelfMarkRead => 'Marcar como lido';
  @override
  String get shelfMarkUnread => 'Marcar como não lido';
  @override
  String get shelfReadAgain => 'Ler de novo desde o início';
  @override
  String get shelfBookDetails => 'Sobre o livro';
  @override
  String get shelfVerdictFailed => 'Não foi possível escrever a nota do livro';
  @override
  String get shelfSaveCopy => 'Guardar uma cópia…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Falhou para $failed de $total livros';
  @override
  String get shelfTrashOff =>
      'A lixeira está desativada: um livro eliminado aqui não poderia ser '
      'recuperado';
  @override
  String get shelfOpenPlace => 'Abrir o local';
  @override
  String get shelfSearch => 'Procurar nos livros';
  @override
  String get shelfSearchHint => 'Título ou autor';
  @override
  String get shelfSort => 'Ordenar por';
  @override
  String get shelfSortLastRead => 'Última leitura';
  @override
  String get shelfSortUnread => 'Não lidos primeiro';
  @override
  String get shelfSortTitle => 'Título';
  @override
  String get shelfSortAdded => 'Data de adição';
  @override
  String get shelfSortChapters => 'Capítulos';
  @override
  String get shelfFilters => 'Filtros';
  @override
  String get shelfClearFilters => 'Limpar filtros';
  @override
  String get shelfNoBooks =>
      'Ainda não há livros. Os EPUB, os PDF e as bandas desenhadas da '
      'biblioteca aparecem aqui.';
  @override
  String get shelfNoMatch => 'Nenhum livro corresponde a estes filtros.';
  @override
  String get shelfLoadFailed => 'Não foi possível ler os livros.';
  @override
  String get catalogStorageFull => 'Não há mais espaço neste dispositivo.';
  @override
  String get catalogStorageFailed =>
      'Não é possível gravar na pasta da biblioteca.';
  @override
  String get catalogDownloadNotBook => 'O catálogo não enviou um livro.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '“$title” não foi baixado. $reason';
  @override
  String get booksFolderDefault => 'Livros';
  @override
  String get unknownAuthorFolder => 'Autor desconhecido';
  @override
  String get catalogDownloadFolderTitle => 'Pasta de downloads';
  @override
  String get catalogDownloadFolderHint =>
      'Os livros vão para cá, uma pasta por autor.';
  @override
  String get catalogReadOnline => 'Ler online';
  @override
  String get catalogPageNotPicture => 'O catálogo não enviou uma imagem.';
  @override
  String get catalogPagesNotListed =>
      'O catálogo não enviou a lista de páginas deste quadrinho.';
  @override
  String get catalogPublicTitle => 'Catálogos públicos';
  @override
  String get catalogPublicAdded => 'Adicionado';
  @override
  String get catalogPublicGutenberg =>
      'Livros gratuitos em domínio público, em muitos idiomas';
  @override
  String get catalogPublicTextos =>
      'Clássicos da literatura gratuitos, em espanhol';
  @override
  String get catalogPublicWolneLektury =>
      'Literatura polonesa gratuita e leituras escolares';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formato';
  @override
  String get convertHow => 'Como';
  @override
  String get convertWhere => 'Onde';
  @override
  String get convertHowBooks => 'Como, para os livros';
  @override
  String get convertHowFile => 'Um arquivo por nota';
  @override
  String get convertHowFileDetail => 'As subpastas continuam como estão';
  @override
  String get convertHowBook => 'Um só livro';
  @override
  String get convertHowBookDetail => 'Cada nota é um capítulo';
  @override
  String get convertHowZip => 'Tudo em um zip';
  @override
  String get convertHowZipDetail => 'Um arquivo para enviar';
  @override
  String get convertHowOnePdf => 'Um só PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Cada nota numa página nova, primeiro o índice';
  @override
  String get convertReasonPdfTooLarge =>
      'As notas são demasiado grandes para um só PDF. Faça um zip.';
  @override
  String get convertPerChapterBooks => 'Uma pasta para cada livro';
  @override
  String get convertWhereOutsideFiles =>
      'Em uma nova pasta, em um local à sua escolha';
  @override
  String get convertWhereOutsideMixed =>
      'Só os arquivos das notas; livros e páginas da web viram notas da '
      'biblioteca';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Em $folder · toque para alterar';
  @override
  String get convertWhereBeside => 'Ao lado dos originais';
  @override
  String get convertWhereBesideDetail =>
      'Cada resultado ao lado do seu arquivo';
  @override
  String convertLeftOut(String names) =>
      'Nada para converter, ignorado: $names';
  @override
  String convertKindNotes(int n) => 'Notas: $n';
  @override
  String convertKindBooks(int n) => 'Livros: $n';
  @override
  String convertKindPages(int n) => 'Páginas da web: $n';
  @override
  String get convertOriginalsStay => 'Os originais continuam onde estão.';
  @override
  String get convertCounting => 'Contando as notas…';
  @override
  String get convertNoNotes => 'Não há nenhuma nota para converter aqui.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Não foi possível ler o arquivo.';
  @override
  String get convertReasonPrint => 'Não foi possível imprimir a página.';
  @override
  String get convertReasonOther => 'Algo deu errado com este arquivo.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Parar';
  @override
  String get convertStopping => 'Parando…';
  @override
  String get convertPaused => 'Em pausa enquanto o app está em segundo plano';
  @override
  String get convertPreparing => 'Preparando…';
  @override
  String get convertBusy => 'Outra conversão já está em andamento.';
  @override
  String get convertReportDone => 'Conversão concluída';
  @override
  String get convertReportProblems => 'Alguns arquivos não foram convertidos';
  @override
  String get convertReportStopped => 'Conversão interrompida';
  @override
  String get convertReportNone => 'Nada foi convertido';
  @override
  String convertReportConverted(int n) => 'Convertidos: $n';
  @override
  String convertReportIn(String place) => 'Em $place';
  @override
  String convertReportFailed(int n) => 'Não convertidos: $n';
  @override
  String convertReportNotReached(int n) => 'Não alcançados: $n';
  @override
  String get convertReportDiskFull =>
      'O disco está cheio, então o restante não foi convertido.';
  @override
  String get convertReportNoEngine =>
      'A impressora de PDF não existe mais, então o restante não foi '
      'convertido.';
  @override
  String get convertClose => 'Fechar';
  @override
  String get convertNeedsLibrary =>
      'Abra uma biblioteca para converter arquivos.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'A conversão falhou: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Converter…';
  @override
  String get convertLibraryCommand => 'Converter biblioteca…';
  @override
  String get convertBookCommand => 'Converter um livro…';
  @override
  String get convertPageCommand => 'Converter uma página da web…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Anexos';
  @override
  String get attachmentsManage => 'Gerenciar anexos';
  @override
  String get attachmentsManageSubtitle =>
      'Todos os arquivos da biblioteca, com o tamanho e as notas que os usam';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count arquivo, $size' : '$count arquivos, $size';
  @override
  String get attachmentsNone => 'Ainda não há anexos';
  @override
  String get attachmentsImages => 'Imagens';
  @override
  String get attachmentsAudio => 'Áudio';
  @override
  String get attachmentsDocuments => 'Documentos';
  @override
  String get attachmentsOther => 'Outros';
  @override
  String get attachmentsUnused => 'Não usados';
  @override
  String get attachmentsDuplicates => 'Duplicados';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Usado em $notes nota' : 'Usado em $notes notas';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes nota' : '$notes notas';
  @override
  String get attachmentNotUsed => 'Não usado';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count arquivo não usado, $size'
      : '$count arquivos não usados, $size';
  @override
  String get attachmentsUnusedNone => 'Todos os arquivos são usados';
  @override
  String get attachmentsUnusedWait =>
      'A biblioteca ainda está sendo lida. Os arquivos não usados aparecem '
      'quando a leitura terminar.';
  @override
  String get attachmentsUnusedBooks =>
      'Livros, PDF e bandas desenhadas nunca aparecem aqui.';
  @override
  String get attachmentNoUse => 'Nenhum uso encontrado';
  @override
  String get attachmentsCheckFirst => 'A verificar';
  @override
  String get attachmentsCheckFirstHint =>
      'Nenhum link aponta para aqui, mas uma nota tem o nome no texto.';
  @override
  String attachmentNamedIn(String note) => 'Mencionado em $note';
  @override
  String get attachmentNamedInTrash => 'Mencionado em uma nota na lixeira';
  @override
  String attachmentsTrashed(int count) => 'Movidos para a lixeira: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Excluir para sempre $count arquivo ($size)?'
      : 'Excluir para sempre $count arquivos ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'A lixeira está desativada nesta biblioteca, por isso não será '
      'possível recuperá-los. As versões antigas das notas não são '
      'verificadas: alguma ainda pode mencioná-los.';
  @override
  String attachmentsKept(int count) => 'Mantidos, porque algo os usa: $count';
  @override
  String get attachmentsNotSaved =>
      'Não foi possível guardar uma nota aberta, por isso nada foi movido.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grupo, $size a recuperar'
      : '$groups grupos, $size a recuperar';
  @override
  String get attachmentsDuplicatesHint =>
      'Os arquivos do mesmo tamanho são lidos e comparados.';
  @override
  String get attachmentsDuplicatesFind => 'Procurar duplicados';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Lendo arquivos: $done de $total';
  @override
  String get attachmentsDuplicatesNone => 'Nenhum arquivo está repetido';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count arquivos idênticos, $size cada';
  @override
  String get attachmentKeepOne => 'Manter um';
  @override
  String get attachmentsKeepOneHint =>
      'As notas que usam as outras cópias passam a apontar para a que você '
      'mantém, e as cópias vão para a lixeira.';
  @override
  String get attachmentsStayTitle => 'Algumas cópias ficam';
  @override
  String get attachmentUsedElsewhere => 'Usado fora das notas';
  @override
  String get attachmentNameUnsure => 'Não é possível procurar o nome';
  @override
  String get attachmentsUnusedUnread =>
      'Não foi possível ler todos os arquivos, por isso não dá para saber '
      'quais não são usados. Nada foi movido.';
  @override
  String attachmentFrees(String size) => 'Libera $size';
  @override
  String get attachmentStayLink =>
      'Não foi possível alterar um link para o arquivo';
  @override
  String get attachmentStayNamed => 'Um texto ainda contém o nome';
  @override
  String get attachmentStayChanged => 'Já não é o mesmo arquivo';
  @override
  String get attachmentStayFile => 'Não foi possível mover o arquivo';
  @override
  String attachmentsUndoLeft(int count) => 'Não foi possível restaurar: $count';
  @override
  String attachmentsUnread(int count) => 'Ilegíveis: $count';

  @override
  String get renameRulesTitle => 'Renomear com regras';

  @override
  String get renameRulesHint => 'As regras aplicam-se de cima para baixo.';

  @override
  String get renameRulesRecipe => 'Receita';

  @override
  String get renameRulesRecipeDateFirst => 'Data no início';

  @override
  String get renameRulesRecipeNumbered => 'Numerar por ordem';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autor no início';

  @override
  String get renameRulesRecipeNone => 'Sem regras';

  @override
  String get renameRulesRecipeSave => 'Guardar como receita';

  @override
  String get renameRulesRecipeDelete => 'Eliminar a receita';

  @override
  String get renameRulesRuleClean => 'Limpar';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Maiúsculas';

  @override
  String get renameRulesRuleNumber => 'Numeração';

  @override
  String get renameRulesCleanUnderscores => 'Sublinhados em espaços';

  @override
  String get renameRulesCleanSpaces => 'Espaços a mais';

  @override
  String get renameRulesCleanCopies => 'O “(1)” das cópias';

  @override
  String get renameRulesCleanAccents => 'Acentos';

  @override
  String get renameRulesDateFormat => 'Escrevê-la assim';

  @override
  String get renameRulesDateNone => 'Retirá-la';

  @override
  String get renameRulesPlace => 'Onde';

  @override
  String get renameRulesPlaceStart => 'No início';

  @override
  String get renameRulesPlaceEnd => 'No fim';

  @override
  String get renameRulesPlaceStay => 'Onde está';

  @override
  String get renameRulesCaseSentence => 'Primeira letra maiúscula';

  @override
  String get renameRulesCaseTitle => 'Cada Palavra Em Maiúscula';

  @override
  String get renameRulesCaseLower => 'tudo em minúsculas';

  @override
  String get renameRulesCaseUpper => 'TUDO EM MAIÚSCULAS';

  @override
  String get renameRulesFindBroken =>
      'A expressão não está completa: a regra espera.';

  @override
  String get renameRulesTooSlow => 'A expressão demora demasiado: altere-a.';

  @override
  String get renameRulesNumberFrom => 'Começar em';

  @override
  String get renameRulesNumberDigits => 'Algarismos';

  @override
  String get renameRulesTwins => 'Se dois ficheiros ficassem com o mesmo nome';

  @override
  String get renameRulesTwinsNumber => 'Acrescentar 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Manter o nome anterior';

  @override
  String get renameRulesTwinNumbered => 'Nome ocupado: numerado';

  @override
  String get renameRulesTwinLeft => 'Nome ocupado: fica como está';

  @override
  String renameRulesLinksFollow(int count) => 'Ligações que seguirão: $count';

  @override
  String get renameRulesNothing => 'Nenhum nome muda';

  @override
  String renameRulesDone(int count) => 'Renomeados: $count';

  @override
  String get renameRulesUndoAll => 'Anular tudo';

  @override
  String get renameRulesUndone => 'Os nomes voltaram a ser os de antes.';

  @override
  String get renameRulesRules => 'Regras';

  @override
  String get renameRulesExample => 'A partir de um exemplo';

  @override
  String get renameRulesExampleHint =>
      'Escreva um nome como o quer: o Niman encontra as regras que o dão.';

  @override
  String get renameRulesExampleAnother => 'Outro exemplo';

  @override
  String get renameRulesExampleFound => 'Regras encontradas';

  @override
  String get renameRulesExampleNone =>
      'Nenhuma regra dá este nome: vale só para este ficheiro.';

  @override
  String get renameRulesExampleEdit => 'Editar as regras';

  @override
  String get renameRulesEmpty =>
      'Sem regras: escolha uma receita ou acrescente uma.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Servidor Niman';
  @override
  String get srvPreview =>
      'O servidor Niman é novo: funciona, mas ainda está em teste. Seus '
      'arquivos continuam em cada dispositivo como sempre; mantenha um backup '
      'deles.';
  @override
  String get srvAddress => 'Endereço ou link';
  @override
  String get srvAddressAbout =>
      'O endereço do seu próprio servidor, ou um link que alguém lhe deu: um '
      'convite, ou um criado em outro dispositivo seu.';
  @override
  String get srvContinue => 'Continuar';
  @override
  String get srvSetupAbout =>
      'Este servidor é novo. Ao iniciar, ele mostrou um código de '
      'configuração: quem o digitar passa a ser o proprietário do servidor.';
  @override
  String get srvSetupCode => 'Código de configuração';
  @override
  String get srvYourName => 'Seu nome, como os outros o veem';
  @override
  String get srvRecoverAbout =>
      'Este servidor já está em uso. Para entrar com este dispositivo, crie '
      'um link em outro dispositivo seu (Sincronização, “Seus dispositivos”, '
      '“Adicionar um dispositivo”) ou digite aqui o seu código de recuperação.';
  @override
  String srvInvited(String from, String title) =>
      '$from compartilha “$title” com você';
  @override
  String get srvJoinMerges =>
      'O que está nesta biblioteca e o que está no servidor se tornam um só. '
      'Nada é excluído: onde um arquivo for diferente, você escolhe.';
  @override
  String get srvChooseLibrary => 'Qual biblioteca';
  @override
  String get srvNewLibrary => 'Esta biblioteca, nova no servidor';
  @override
  String srvCopiedLibrary(String path) =>
      'Uma cópia da biblioteca como era: $path';
  @override
  String get srvRecoveryTitle => 'Código de recuperação';
  @override
  String get srvRecoveryBody =>
      'Suas notas são criptografadas e o servidor não pode abri-las. Se você '
      'perder todos os seus dispositivos, este código é a única forma de '
      'voltar. Escreva-o em papel; quem o tiver pode ler tudo.';
  @override
  String get srvRecoveryKept => 'Já anotei';
  @override
  String get srvRecoveryAbout =>
      'A única forma de voltar se você perder todos os seus dispositivos';
  @override
  String get srvRecoveryMissing =>
      'Ainda não anotado: sem ele, perder seus dispositivos é perder o que '
      'está no servidor';
  @override
  String get srvLinkQr => 'O link como código QR';
  @override
  String get srvRoleOwner => 'Proprietário';
  @override
  String get srvRoleOwnerAbout => 'Lê, escreve e decide quem mais participa';
  @override
  String get srvRoleEditor => 'Pode escrever';
  @override
  String get srvRoleEditorAbout => 'Lê e altera tudo';
  @override
  String get srvRoleReader => 'Pode ler';
  @override
  String get srvRoleReaderAbout => 'Lê, e não pode alterar nada';
  @override
  String get srvPeople => 'Pessoas';
  @override
  String srvYou(String name) => '$name (você)';
  @override
  String get srvThroughLibrary => 'da biblioteca';
  @override
  String get srvInvite => 'Convidar alguém';
  @override
  String get srvInviteAbout => 'Um link para uma pessoa, válido por três dias';
  @override
  String get srvInviteRole => 'O que essa pessoa pode fazer?';
  @override
  String srvInviteTitle(String title) => 'Convite para “$title”';
  @override
  String get srvInviteBody =>
      'Envie este link a uma só pessoa: ele funciona uma vez, em até três '
      'dias. Ela o cola no Niman, em Sincronização, Servidor Niman.';
  @override
  String get srvChangeRole => 'Alterar o que essa pessoa pode fazer';
  @override
  String srvRemovePersonTitle(String name) => 'Remover $name?';
  @override
  String get srvRemovePersonBody =>
      'De agora em diante, essa pessoa não recebe nada novo. O que já está '
      'nos dispositivos dela fica lá.';
  @override
  String get srvLeave => 'Sair desta biblioteca';
  @override
  String get srvLeaveAbout =>
      'Ela deixa de sincronizar com este dispositivo. Seus arquivos aqui '
      'permanecem.';
  @override
  String get srvDevices => 'Seus dispositivos';
  @override
  String get srvDevicesAbout => 'Adicione outro, ou remova um que você perdeu';
  @override
  String get srvThisDevice => 'Este dispositivo';
  @override
  String get srvUnnamedDevice => 'Um dispositivo sem nome';
  @override
  String srvSeen(String when) => 'Última vez aqui: $when';
  @override
  String get srvAddDevice => 'Adicionar um dispositivo';
  @override
  String get srvAddDeviceAbout =>
      'Um link para outro dispositivo seu, válido por meia hora';
  @override
  String get srvAddDeviceBody =>
      'Abra o Niman no outro dispositivo, em Sincronização, Servidor Niman, e '
      'cole este link, ou aponte a câmera para ele. Ele dá acesso a tudo o '
      'que você tem no servidor: não o envie a ninguém.';
  @override
  String get srvRemoveDevice => 'Remover este dispositivo';
  @override
  String get srvRemoveDeviceBody =>
      'Ele não poderá mais sincronizar, e suas chaves são trocadas. Você '
      'recebe um novo código de recuperação: o antigo deixa de funcionar.';
  @override
  String get srvConnected => 'Conectado';
  @override
  String get srvNotConnected => 'Não conectado';
  @override
  String get srvSharedFolder => 'Pasta compartilhada';
  @override
  String get srvSharedNote => 'Nota compartilhada';
  @override
  String get srvShareAction => 'Compartilhar…';
  @override
  String get srvShare => 'Compartilhar';
  @override
  String srvShareTitle(String name) => 'Compartilhar “$name”?';
  @override
  String get srvShareFolderBody =>
      'Ela fica onde está na sua biblioteca, com tudo o que contém. Depois '
      'você convida pessoas, cada uma para ler ou para escrever.';
  @override
  String get srvShareNoteBody =>
      'Ela fica onde está na sua biblioteca, e as imagens que mostra vão com '
      'ela. Depois você convida pessoas, cada uma para ler ou para escrever.';
  @override
  String get srvUnshare => 'Parar de compartilhar';
  @override
  String get srvUnshareAbout =>
      'Todos os outros perdem o acesso; o que já têm em seus dispositivos '
      'fica lá. Na sua biblioteca nada muda.';
  @override
  String get srvPage => 'A página do servidor';
  @override
  String get srvPageAbout =>
      'Estado, estatísticas e configurações do servidor, no navegador';
  @override
  String get srvLiveTitle => 'Escrever juntos ao vivo';
  @override
  String get srvLiveAbout =>
      'Quando uma nota está aberta em dois lugares, cada um vê as letras e o '
      'cursor do outro';
  @override
  String srvLiveWith(String names) => 'Aqui agora: $names';
  @override
  String get srvReadOnly => 'Você pode ler esta nota, não alterá-la';
  @override
  String get srvPlainTitle => 'Cópia legível no servidor';
  @override
  String get srvPlainAbout =>
      'O servidor também grava os arquivos em uma pasta, para abrir e fazer '
      'backup. Quem administra o servidor pode lê-los.';
  @override
  String get srvPlainOff =>
      'A pasta é excluída do servidor, e a biblioteca recebe uma nova chave.';
  @override
  String get srvVersions => 'No servidor';
  @override
  String get srvVersionsAbout => 'Versões de todos os dispositivos';
  @override
  String get srvDeleted => 'Excluídos no servidor';
  @override
  String get srvDeletedAbout =>
      'Arquivos excluídos de qualquer dispositivo, para recuperar';
  @override
  String srvRestored(String path) => 'Restaurado: $path';
  @override
  String get srvEraseBody =>
      'O arquivo e todas as suas versões são excluídos do servidor, e ninguém '
      'pode recuperá-los.';
  @override
  String get srvNothing => 'Nada aqui';
  @override
  String get srvErrorOffline => 'O servidor não responde.';
  @override
  String get srvErrorNoAccount =>
      'O servidor não conhece este dispositivo, ou não conhece mais.';
  @override
  String get srvErrorLinkGone =>
      'Este link já foi usado, ou é antigo demais. Peça outro.';
  @override
  String get srvErrorWrongCode => 'Este código não é válido, ou não é mais.';
  @override
  String get srvErrorWrongRecovery =>
      'Este não é um código de recuperação deste servidor.';
  @override
  String get srvErrorAlreadySetUp => 'Este servidor já tem um proprietário.';
  @override
  String get srvErrorAlreadyIn => 'Você já está dentro.';
  @override
  String get srvErrorLastOwner =>
      'É preciso haver pelo menos um proprietário. Antes, torne outra pessoa '
      'proprietária.';
  @override
  String get srvErrorCreating =>
      'Neste servidor, só o proprietário pode adicionar bibliotecas. Peça um '
      'convite.';
  @override
  String get srvErrorFull => 'A biblioteca não tem mais espaço no servidor.';
  @override
  String get srvErrorSharedAlready =>
      'Algo dentro dela já está compartilhado. Pare de compartilhar isso '
      'primeiro.';
  @override
  String get srvErrorRights => 'Você não pode fazer isso aqui.';
  @override
  String get srvErrorVersion =>
      'As versões do aplicativo e do servidor estão distantes demais. '
      'Atualize a mais antiga.';
  @override
  String get srvErrorNotAServer => 'Não há servidor Niman neste endereço.';
  @override
  String srvErrorOther(String why) => 'Não funcionou: $why';
  @override
  String get sealTitle => 'Criptografia neste dispositivo';
  @override
  String get sealAbout =>
      'Os arquivos desta biblioteca são criptografados neste dispositivo, e '
      'só o Niman os abre, com uma senha.';
  @override
  String get sealAboutOthers =>
      'Outros programas não podem mais abri-los aqui, e os nomes de arquivos '
      'e pastas ainda podem ser lidos. Seus outros dispositivos e o servidor '
      'não mudam.';
  @override
  String get sealAboutForget =>
      'Sem a senha, ninguém pode abrir estes arquivos de novo. Anote-a.';
  @override
  String get sealAboutLess =>
      'Os widgets não mostram nada desta biblioteca, e os lembretes não dizem '
      'do que tratam.';
  @override
  String get sealAgain => 'A senha de novo';
  @override
  String get sealDiffer => 'As duas senhas não são iguais.';
  @override
  String get sealShort => 'Use pelo menos 8 caracteres.';
  @override
  String get sealWrong => 'Esta não é a senha.';
  @override
  String get sealKeep => 'Abrir sem perguntar neste dispositivo';
  @override
  String get sealKeepAbout =>
      'A chave é guardada pelo sistema. Quem puder usar este dispositivo pode '
      'abrir a biblioteca.';
  @override
  String get sealStart => 'Criptografar a biblioteca';
  @override
  String get sealWorking => 'Criptografando os arquivos';
  @override
  String get sealOpening => 'Removendo a criptografia';
  @override
  String get sealWait =>
      'Deixe o Niman aberto. Se for interrompido, nada se perde: continua na '
      'próxima vez que a biblioteca for aberta.';
  @override
  String sealProgress(String done, String all) => '$done de $all arquivos';
  @override
  String get sealDone => 'A biblioteca está criptografada.';
  @override
  String get sealUndone => 'A biblioteca não está mais criptografada.';
  @override
  String sealLeft(String files) =>
      'Estes arquivos não puderam ser alterados e estão como estavam: $files';
  @override
  String sealAsk(String name) => '“$name” está criptografada';
  @override
  String get sealOthers => 'Outras bibliotecas';
  @override
  String get sealLock => 'Bloquear agora';
  @override
  String get sealLockAbout =>
      'Fecha a biblioteca e pede a senha na próxima vez';
  @override
  String get sealChange => 'Alterar a senha';
  @override
  String get sealNew => 'Nova senha';
  @override
  String get sealChanged => 'A senha foi alterada.';
  @override
  String get sealStop => 'Remover a criptografia';
  @override
  String get sealStopAbout =>
      'Quem puder usar este dispositivo poderá ler os arquivos de novo.';
  @override
  String get sealReminder => 'Um lembrete';
  @override
  String get sealReminderAbout => 'Abra o Niman para lê-lo.';
  @override
  String get sealCopied =>
      'Esta é uma cópia legível: o que você alterar nela não volta para a '
      'biblioteca.';
  @override
  String srvOutside(String files) =>
      'As notas dela mostram arquivos que não estão nela: $files. As pessoas '
      'com quem você a compartilha não os veriam.';
  @override
  String get srvBringIn => 'Movê-los para ela e compartilhar';
  @override
  String get srvShareWithout => 'Compartilhar sem eles';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” está compartilhada: todos os que estão nela verão o que você '
      'mover para lá.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” está compartilhada: o que você tirar dela desaparece para as '
      'pessoas com quem você a compartilha.';
  // End of the sync server.
}
