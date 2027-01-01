// The French strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class FrenchStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];
  @override
  List<String> get monthNamesShort => const [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];
  @override
  List<String> get weekdayNames => const [
    'lundi',
    'mardi',
    'mercredi',
    'jeudi',
    'vendredi',
    'samedi',
    'dimanche',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'lun.',
    'mar.',
    'mer.',
    'jeu.',
    'ven.',
    'sam.',
    'dim.',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Corbeille';
  @override
  String get trashOpenTitle => 'Ouvrir la corbeille';
  @override
  String get trashUseTitle => 'Utiliser la corbeille';
  @override
  String get trashSubtitle =>
      'Si c’est désactivé, la suppression est définitive';
  @override
  String get trashAutoEmptyTitle => 'Vidage automatique de la corbeille';
  @override
  String get trashAutoEmptySubtitle =>
      'Les suppressions anciennes disparaissent à l’ouverture';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Jamais'
      : days == 1
      ? '1 jour'
      : '$days jours';
  @override
  String get debugLogsTitle => 'Journaux de débogage';
  @override
  String get debugLogsSubtitle =>
      'Enregistre les événements de l’app dans un tampon en mémoire';
  @override
  String get lineNumbersTitle => 'Numéros de ligne';
  @override
  String get lineNumbersSubtitle =>
      'Affiche la colonne des numéros de ligne dans l’éditeur';
  @override
  String get readableLineLengthTitle => 'Longueur de ligne lisible';
  @override
  String get readableLineLengthSubtitle =>
      'Garder le texte de la note dans une colonne centrée plutôt que sur '
      'toute la largeur de la fenêtre';
  @override
  String get noteColumnWidthTitle => 'Largeur de la colonne';
  @override
  String get noteColumnWidthSubtitle =>
      'La largeur de la colonne de la note ; 100% est la valeur par défaut';
  @override
  String get keyboardOnOpenTitle => 'Clavier à l’ouverture';
  @override
  String get keyboardOnOpenSubtitle =>
      'Affiche le clavier dès qu’une note s’ouvre. Si c’est désactivé, au '
      'premier appui.';
  @override
  String get editorKindSource => 'Source Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Le texte avec ses symboles, comme # et **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Texte mis en forme, modifié sur place';
  @override
  String get editorKindLastOn => 'Au moins un éditeur doit rester activé';
  @override
  String get settingsFolderToCreate => 'à créer';
  @override
  String get settingsFolderOnUse =>
      'Un dossier manquant est créé la première fois qu’il sert.';
  @override
  String get settingsFolderIsFile => 'Un fichier porte ce nom';
  @override
  String get settingsFolderUnreadable => 'Illisible';
  @override
  String get settingsSearchHint => 'Rechercher dans les réglages';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 réglage trouvé' : '$count réglages trouvés';
  @override
  String get settingsSearchNothing =>
      'Aucun réglage ne porte ce nom. Essayez un mot plus court, ou ouvrez :';
  @override
  String get settingsSearchFeaturesHint => 'Tout ce que vous pouvez activer';
  @override
  String get settingsWordsThemes =>
      'sombre, clair, thème sombre, mode nuit, couleurs';
  @override
  String get settingsWordsTextSize =>
      'grand texte, petit texte, zoom, agrandir, gros caractères';
  @override
  String get settingsWordsSpelling =>
      'orthographe, correcteur, fautes, erreurs, soulignement rouge';
  @override
  String get settingsWordsSync =>
      'sauvegarde, cloud, mot de passe, compte, autres appareils';
  @override
  String get settingsWordsShortcuts =>
      'touches, combinaisons de touches, clavier';
  @override
  String get settingsWordsFolders =>
      'chemin, emplacement, où enregistrer les fichiers';
  @override
  String get settingsWordsClock => 'horloge, heure';
  @override
  String get settingsWordsTray => 'réduire, arrière-plan, icône, bouton fermer';
  @override
  String get settingsWordsFeatures =>
      'préréglage, activer, désactiver, masquer, simplifier';
  @override
  String get settingsWordsAbout =>
      'à propos, version, informations, aide, signaler un problème';
  @override
  String get settingsWordsProperties => 'métadonnées, en-tête, champs';
  @override
  String get settingsWordsOcr => 'numériser, scan, photo, texte des images';
  @override
  String get settingsWordsTranscription =>
      'voix, dictée, parole en texte, enregistrement';
  @override
  String get settingsWordsTrash =>
      'récupérer, restaurer, notes supprimées, anciennes versions';
  @override
  String get settingsWordsReminders => 'notifications, alertes, alarme';
  @override
  String get settingsWordsNavigation =>
      'barre du bas, onglets, menu, page de démarrage';
  @override
  String get settingsWordsStudy =>
      'cartes mémoire, répétition espacée, paquets, apprendre';
  @override
  String get settingsWordsIndex =>
      'réparer, notes manquantes, la recherche ne trouve rien';
  @override
  String get settingsWordsDictionaries =>
      'signification, définition, vocabulaire, chercher un mot';
  @override
  String get settingsToggleOn => 'Activé';
  @override
  String get settingsToggleOff => 'Désactivé';
  @override
  String settingTurnOnFirst(String setting) => 'Activez d’abord « $setting »';
  @override
  String get switchToWysiwygTooltip => 'Passer à l’éditeur WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Passer à la source Markdown';
  @override
  String get switchToSourceLabel => 'Source';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Apparence et lecture';
  @override
  String get settingsSectionEditor => 'Éditeur';
  @override
  String get settingsEditorLook => 'Aspect de l’éditeur';
  @override
  String get settingsEditorTidy => 'Rangement du Markdown';
  @override
  String get settingsSectionReminders => 'Rappels';
  @override
  String get keyboardShortcutsTitle => 'Raccourcis clavier';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliothèque $name';
  @override
  String get settingsGroupLibraryHint =>
      "s'applique uniquement à cette bibliothèque";
  @override
  String get settingsGroupAppHint => 's’applique à toutes les bibliothèques';
  @override
  String get settingsAreaGeneral => 'Général';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Langue, zone de notification, mises à jour'
      : 'Langue, mises à jour';
  @override
  String get settingsAreaHelp => 'Aide et infos';
  @override
  String get settingsHelpHint =>
      'Commandes, aide-mémoire Markdown, modifications, diagnostic';
  @override
  String get settingsAppearanceHint => 'Texte, livres, bandes dessinées';
  @override
  String get settingsSectionDiagnostics => 'Diagnostic';
  @override
  String get settingsAreaJournal => 'Journal et calendrier';
  @override
  String get settingsJournalHint => 'Entrées, événements, rappels';
  @override
  String get settingsAreaIndex => 'Index et recherche';
  @override
  String get settingsIndexHint => 'PDF et livres, réparation de l’index';
  @override
  String get settingsSectionSearchMisses =>
      'Si la recherche ne trouve pas une note';
  @override
  String get reindexSubtitle =>
      'Relit les notes sur le disque. Essayez d’abord ceci.';
  @override
  String get rebuildIndexSubtitle =>
      'Repart de zéro. Les notes ne sont pas touchées.';
  @override
  String get settingsAreaTransfer => 'Importer, convertir, exporter';
  @override
  String get settingsSectionImport => 'Importer';
  @override
  String get settingsSectionConvert => 'Convertir';
  @override
  String get settingsSectionCalendars => 'Calendriers';
  @override
  String get settingsScopeDevice => 'uniquement sur cet appareil';
  @override
  String get settingsScopeLibrary =>
      'pour cette bibliothèque, sur tous les appareils';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Dossiers et chemins';
  @override
  String get settingsAreaTrashHistory => 'Corbeille et chronologie';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Nécessite un clavier physique connecté';
  @override
  String get settingsSectionUpdates => 'Mises à jour';
  @override
  String get autoUpdateTitle => 'Mises à jour automatiques';
  @override
  String get autoUpdateSubtitle =>
      'Vérifie GitHub Releases au lancement et toutes les 6 heures';
  @override
  String get checkForUpdatesTitle => 'Rechercher des mises à jour';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version est disponible';
  @override
  String get updateUpToDate => 'Niman est à jour';
  @override
  String get updateNoneFound =>
      'Aucune nouvelle version trouvée pour l’instant';
  @override
  String get updateCheckFailed => 'Échec de la recherche de mises à jour';
  @override
  String get updateInstallerStarted => 'Programme d’installation lancé';
  @override
  String updateDownloading(Object percent) => 'Téléchargement… $percent %';
  @override
  String get updateLater => 'Plus tard';
  @override
  String get updateInstallPermissionTitle =>
      'Autoriser l’installation de la mise à jour';
  @override
  String get updateInstallPermissionBody =>
      'Android le demande une fois avant que Niman puisse installer ses '
      'propres mises à jour. Activez « Autoriser cette source » pour Niman, '
      'puis revenez : l’installation continue.';
  @override
  String get updateOpenSettings => 'Ouvrir les paramètres';
  @override
  String get updateInstallerFailed =>
      'Le programme d’installation ne s’est pas ouvert';
  @override
  String get updateInstallPermissionMissing =>
      'La mise à jour ne peut pas être installée tant que Niman n’est '
      'pas autorisé à installer des applications. Le fichier '
      'téléchargé est conservé : « Télécharger » l’installe sans le '
      'télécharger de nouveau.';
  @override
  String get updateReleasePage => 'Page de la version';
  @override
  String get updateTestingBuild =>
      'Les versions de test ne se mettent pas à jour seules : installez la '
      'suivante à la main.';
  @override
  String get updateFromAppStore => "L'App Store tient Niman à jour.";
  @override
  String get updateFromReleasePage =>
      'Sur un ordinateur, Niman ne se met pas à jour tout seul : '
      'téléchargez la nouvelle version sur GitHub et installez-la comme '
      'celle-ci.';
  @override
  String get settingsSpellCheckTitle => 'Vérifier l’orthographe';
  @override
  String get settingsSpellCheckSubtitle =>
      'Souligne les mots mal orthographiés pendant la saisie.';
  @override
  String get spellCheckDictionaryTitle => 'Dictionnaire';
  @override
  String get spellCheckDictionarySystem => 'Par défaut du système';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Choisir les dictionnaires';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Choisissez chaque langue dans laquelle cette bibliothèque est '
      'écrite. Un mot est correct si un dictionnaire choisi le connaît ; '
      'sans choix, c’est la locale du système qui décide.';
  @override
  String get spellCheckNoDictionaries =>
      'Aucun dictionnaire trouvé sur ce système.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Vérifier l’orthographe';
  @override
  String get spellCheckTitle => 'Orthographe';
  @override
  String get spellCheckEmpty => 'Aucune faute d’orthographe.';
  @override
  String get spellLanguageLabel => 'Langue de la note';
  @override
  String get spellLanguageAuto => 'Langues de la bibliothèque';
  @override
  String get spellLanguageMissing =>
      'Aucun dictionnaire pour cette langue : la note n’est pas '
      'vérifiée.';
  @override
  String get spellCheckUnavailable =>
      'hunspell n’est pas installé sur ce système.';
  @override
  String get spellCheckNoSuggestions => 'Aucune suggestion';
  @override
  String spellCheckCount(int count) => '$count à relire';
  @override
  String spellCheckLine(int line) => 'ligne $line';
  @override
  String get addWordToDictionary => 'Ajouter au dictionnaire';
  @override
  String get spellCheckIgnore => 'Ignorer';

  @override
  String indentWidthValue(int spaces) => '$spaces espaces';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Luminosité';
  @override
  String get themeBrightnessSubtitle =>
      'Claire, sombre ou celle réglée sur l’appareil';
  @override
  String get themeBrightnessSystem => 'Système';
  @override
  String get themeBrightnessDay => 'Claire';
  @override
  String get themeBrightnessNight => 'Sombre';
  @override
  String get themeTitle => 'Thème';
  @override
  String get themePaletteSystem => 'Système';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Thèmes';
  @override
  String get themesInUse => 'Utilisé';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nouveau thème';
  @override
  String get themeNewName => 'Nom';
  @override
  String get themeNewStartFrom => 'Partir de';
  @override
  String get themeNewRandom => 'Couleurs aléatoires';
  @override
  String get themeNameTaken => 'Un thème portant ce nom existe déjà';
  @override
  String themeDeleteBody(String name) =>
      'Supprimer « $name » ? Ses couleurs seront perdues définitivement.';
  @override
  String get themeDuplicate => 'Dupliquer';
  @override
  String get themeMenuTooltip => 'Actions du thème';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Modifier';
  @override
  String get themeEditorTitle => 'Modifier le thème';
  @override
  String get themeEditorChrome => 'Interface';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Listes de tâches (todo.txt)';
  @override
  String get themeEditorCalendar => 'Calendrier';
  @override
  String get calendarNewEvent => 'Nouvel événement';
  @override
  String get calendarAdd => 'Ajouter';
  @override
  String get calendarEndOptional => 'Fin facultative';
  @override
  String get calendarRemindMe => 'Me rappeler';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min avant';
  @override
  String get calendarLinePreview => "La ligne, telle qu'elle sera écrite";
  @override
  String get calendarAddEvent => 'Ajouter un événement';
  @override
  String get calendarOpenInFile => 'Ouvrir dans calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Rappel à $time';
  @override
  String get calendarEndsNever => 'Ne se termine jamais';
  @override
  String calendarEndsOn(String date) => 'Se termine le $date';
  @override
  String get calendarSkipAction => 'Ignorer';
  @override
  String get calendarScopeEditTitle => 'Modifier l’événement récurrent';
  @override
  String get calendarScopeDeleteTitle => 'Supprimer l’événement récurrent';
  @override
  String get calendarScopeThis => 'Cet événement';
  @override
  String get calendarScopeFollowing => 'Cet événement et les suivants';
  @override
  String get calendarScopeAll => 'Tous les événements';
  @override
  String get calendarEventDay => 'Jour';
  @override
  String get journalCalendarTitle => 'Calendrier';
  @override
  String get journalCalendarNewTabTitle =>
      'Ouvrir les entrées dans un nouvel onglet';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Une entrée ouverte depuis le calendrier a son propre onglet au '
      'lieu de prendre la place de la note ouverte. Sur un téléphone, '
      'toutes les notes restent ouvertes de toute façon.';
  @override
  String get journalEventTimesTitle => 'Heures des événements';
  @override
  String get journalEventTimesSubtitle =>
      "Telles qu'écrites, ou comme une horloge dans votre fuseau";
  @override
  String get journalEventTimesWritten => "Telles qu'écrites";
  @override
  String get journalEventTimesClock => 'Horloge';
  @override
  String get themeEditorRolesHint =>
      'Chaque couleur porte le nom que lui donne le fichier exporté';
  @override
  String get themeEditorDiscardTitle => 'Abandonner les modifications';
  @override
  String get themeEditorDiscardBody =>
      'Les couleurs que vous avez modifiées ne seront pas enregistrées';
  @override
  String get themeEditorDiscard => 'Abandonner';
  @override
  String get themeEditorBadColor => 'Utiliser #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exporter';
  @override
  String themeExportDone(String where) => 'Thème exporté vers $where';
  @override
  String themeFileFailed(String error) =>
      'Le thème n’a pas pu être déplacé : $error';
  @override
  String get themeImport => 'Importer';
  @override
  String get themeImportInvalid => 'Ce fichier n’est pas un thème Niman';
  @override
  String themeImportVersion(int version) =>
      'Ce thème vient d’une version plus récente de Niman (version $version)';
  @override
  String themeImportBadRole(String role) =>
      'Le fichier ne donne pas de couleur pour « $role »';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Taille du texte de l’interface';
  @override
  String get uiTextScaleSubtitle =>
      'L’arborescence, les onglets et les dialogues ; en plus du réglage '
      'du système';
  @override
  String get noteTextScaleTitle => 'Taille du texte des notes';
  @override
  String get noteTextScaleSubtitle =>
      'L’éditeur et l’aperçu, qui restent d’accord';
  @override
  String get sourceFontTitle => 'Police de l’éditeur source';
  @override
  String get sourceFontSubtitle =>
      'La police du volet source ; l’aperçu garde celle de la note';
  @override
  String get sourceFontMonospace => 'À chasse fixe';
  @override
  String get sourceFontSansSerif => 'Sans empattement';
  @override
  String get sourceFontSerif => 'Avec empattement';
  @override
  String get epubLookTitle => 'Apparence des livres';
  @override
  String get epubLookSubtitle =>
      'Thème, police et taille du texte des livres EPUB, à part des notes';
  @override
  String get epubSameAsApp => "Comme l'application";
  @override
  String get epubFontTitle => 'Police';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Chasse fixe';
  @override
  String get epubTextSizeTitle => 'Taille du texte';
  @override
  String get epubScopeThis => 'Ce livre';
  @override
  String get epubScopeAll => 'Tous les livres';
  @override
  String get epubScopeThisHint =>
      'Ce que vous changez ici ne vaut que pour ce livre';
  @override
  String get epubScopeAllHint => 'Pour les livres sans choix propres';
  @override
  String get epubUseSharedLook => 'Utiliser les valeurs de tous les livres';
  @override
  String get epubThemeForAll => 'Cet onglet vaut pour tous les livres';
  @override
  String get epubTwoPagesTitle => 'Deux pages sur un écran large';
  @override
  String get epubHyphenateTitle => 'Césure';
  @override
  String get epubHyphenateMissing => 'Indisponible pour la langue de ce livre';
  @override
  String get epubIndentTitle => 'Retrait de la première ligne';
  @override
  String get epubWeightTitle => 'Graisse du texte';
  @override
  String get epubWeightOnlyLiterata => 'Seulement avec Literata';
  @override
  String get epubTabText => 'Texte';
  @override
  String get epubTabParagraphs => 'Paragraphes';
  @override
  String get epubTabPage => 'Page';
  @override
  String get epubLetterSpacingTitle => 'Espace entre les lettres';
  @override
  String get epubWordSpacingTitle => 'Espace entre les mots';
  @override
  String get epubLineSpacingTitle => 'Interligne';
  @override
  String get epubParagraphSpacingTitle => 'Espace entre les paragraphes';
  @override
  String get epubMarginTitle => 'Marges';
  @override
  String get epubColumnAsNotes => 'Comme les notes';
  @override
  String get epubJustifyTitle => 'Texte justifié';
  @override
  String get epubSpacingNone => 'Aucun';
  @override
  String get epubResetTab => 'Réinitialiser cet onglet';
  @override
  String get epubColumnFull => 'Le texte remplit déjà l’écran';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % du livre · chapitre $chapter sur $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Chapitre ≈ $chapter · Livre ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Afficher la progression dans le livre';
  @override
  String get epubProgressShowTime => 'Afficher le temps restant';
  @override
  String get epubProgressShowChapter =>
      'Afficher la progression dans le chapitre';
  @override
  String get epubMoreTooltip => 'Plus pour ce livre';

  @override
  String get epubEditAction => 'Modifier le texte';

  @override
  String get epubEditFromHere => 'Modifier à partir d’ici';

  @override
  String get epubEditPreviousChapter => 'Chapitre précédent';

  @override
  String get epubEditNextChapter => 'Chapitre suivant';

  @override
  String get epubEditChecking =>
      'Vérification de la possibilité de modifier ce livre…';

  @override
  String get epubEditNeedsLibrary =>
      'Ajoutez le livre à la bibliothèque pour le modifier.';

  @override
  String get epubEditProtected =>
      'Ce livre est protégé (DRM) : il ne peut pas être modifié.';

  @override
  String get epubEditSigned =>
      'Ce livre est signé par son éditeur : une modification briserait la '
      'signature.';

  @override
  String get epubEditUnsupportedZip =>
      'Le fichier de ce livre est construit d’une façon qui ne permet pas de '
      'le réécrire en toute sécurité.';

  @override
  String get epubEditNotABook => 'Ce fichier n’est pas un livre EPUB.';

  @override
  String get epubEditUnreadable =>
      'Ce livre n’a pas pu être lu pour être vérifié.';

  @override
  String epubEditLocked(String reason) => 'Lecture seule : $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Ce chapitre ne peut pas être modifié : $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Aucune modification'
      : count == 1
      ? '1 paragraphe modifié'
      : '$count paragraphes modifiés';

  @override
  String get epubEditDraftKept => 'Brouillon conservé sur cet appareil';

  @override
  String epubEditStrip(int count) => count == 1
      ? '1 paragraphe à enregistrer'
      : '$count paragraphes à enregistrer';

  @override
  String get epubEditStripMerged =>
      'Le livre a changé après que vous avez écrit ces modifications. Elles '
      'ont été réappliquées là où le texte est identique.';

  @override
  String get epubEditContinue => 'Continuer la modification';

  @override
  String get epubEditDiscard => 'Abandonner';

  @override
  String get epubEditDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get epubEditDiscardBody =>
      'Les modifications de ce livre qui ne sont pas enregistrées seront '
      'perdues. Cette action est irréversible.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 de vos paragraphes n’a pas pu être placé dans le livre modifié'
      : '$count de vos paragraphes n’ont pas pu être placés dans le livre '
            'modifié';

  @override
  String get epubEditShow => 'Afficher';

  @override
  String get epubEditUnplacedTitle =>
      'Paragraphes qui n’ont pas pu être placés';

  @override
  String get epubEditUnplacedBody =>
      'Le livre a changé après que vous les avez écrits. Ils sont conservés '
      'ici jusqu’à ce que vous les remettiez à leur place ou que vous les '
      'ignoriez.';

  @override
  String get epubEditCopy => 'Copier';

  @override
  String get epubEditDismiss => 'Ignorer';

  @override
  String get epubEditBookChanged =>
      'Le livre a changé sur le disque depuis son ouverture. Il est relu.';

  @override
  String get epubEditLoadFailed =>
      'Ce chapitre n’a pas pu être ouvert pour modification.';

  @override
  String epubEditEditorLabel(String chapter) => 'Modification de $chapter';

  @override
  String get epubEditLineBreak => 'Saut de ligne dans le paragraphe';

  @override
  String get epubEditNewParagraph => 'Nouveau paragraphe';

  @override
  String get epubEditLeaveTitle =>
      'Quitter avec des modifications non enregistrées ?';

  @override
  String get epubEditLeaveBody =>
      'Vos modifications ne sont pas encore enregistrées dans le livre. '
      'Conservez-les comme brouillon sur cet appareil pour continuer plus '
      'tard, ou abandonnez-les : cette action est irréversible.';

  @override
  String get epubEditLeaveKeep => 'Garder le brouillon et quitter';

  @override
  String get epubEditPreviousChange => 'Modification précédente';

  @override
  String get epubEditNextChange => 'Modification suivante';

  @override
  String get epubEditNoChangeToShow =>
      'Rien à montrer dans le texte : les modifications restantes sont des '
      'paragraphes que vous avez supprimés.';

  @override
  String get epubEditReadTooltip =>
      'Retour à la lecture. Vos modifications restent en brouillon sur cet '
      'appareil.';

  @override
  String get epubEditSaveTooltip =>
      'Relire les modifications, puis les enregistrer dans le livre';

  @override
  String get epubEditCancelTooltip =>
      'Quitter l’éditeur. S’il y a des modifications, vous choisissez ce '
      'qu’elles deviennent.';

  @override
  String get epubReplaceTitle => 'Remplacer dans le livre';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 résultat' : '$hits résultats'} dans '
      '${chapters == 1 ? '1 chapitre' : '$chapters chapitres'}';

  @override
  String epubReplaceChosen(int count) =>
      count == 1 ? '1 choisi' : '$count choisis';

  @override
  String get epubReplaceChooseAll => 'Choisir tous les résultats';

  @override
  String get epubReplaceScope =>
      'La recherche porte sur les titres, paragraphes, éléments de liste, '
      'citations et notes de bas de page, pas sur les tableaux ni le code.';

  @override
  String epubReplaceButton(int count) => count == 1
      ? 'Remplacer le résultat choisi'
      : 'Remplacer les $count choisis';

  @override
  String epubReplaceRow(String before, String after) =>
      '« $before » devient « $after »';

  @override
  String epubReplaceDone(int count) => 'Remplacés : $count.';

  @override
  String epubReplaceLeft(int count) => 'Non remplacés : $count';

  @override
  String get epubReplaceWhyLocked =>
      'dans un texte qui ne peut pas être modifié';

  @override
  String get epubReplaceWhyChanged => 'le texte a changé entre-temps';

  @override
  String get epubReplaceWhyEmpties => 'il ne resterait rien du paragraphe';

  @override
  String get epubReplaceWhyLink => 'un lien resterait sans texte';

  @override
  String get epubReplaceWhyUnwritable =>
      'les mots ne peuvent pas être écrits à cet endroit';

  @override
  String get epubReplaceWhyUnopened => 'le chapitre n’a pas pu être ouvert';

  @override
  String get epubLockBytes =>
      'son texte ne peut pas être réécrit octet par octet';

  @override
  String get epubLockNotXml => 'le chapitre n’est pas bien formé';

  @override
  String get epubLockNoBody => 'le chapitre n’a pas de corps';

  @override
  String get epubLockNotTraced => 'sa place dans le livre est introuvable';

  @override
  String get epubLockSeveralElements =>
      'il est composé de plusieurs éléments du livre';

  @override
  String get epubLockMergedCells => 'un tableau avec des cellules fusionnées';

  @override
  String get epubLockNestedTable => 'un tableau dans un tableau';

  @override
  String get epubLockUnevenRows =>
      'un tableau dont les lignes ont un nombre de cellules différent';

  @override
  String get epubLockSvg => 'un dessin vectoriel';

  @override
  String get epubLockFormula => 'une formule';

  @override
  String get epubLockForeign =>
      'il contient un élément que le texte ne peut pas conserver';

  @override
  String get epubLockMissingPicture => 'une image que le livre n’a pas';

  @override
  String get epubLockCode => 'du code';

  @override
  String get epubLockTerm => 'un terme d’une liste de définitions';

  @override
  String get epubLockCallout => 'un encadré ou un diagramme';

  @override
  String get epubLockTextAfterList => 'des mots après une liste imbriquée';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'un bloc HTML';

  @override
  String get epubLockLinkDefinition => 'une définition de lien';

  @override
  String get epubLockColumns => 'des colonnes';

  @override
  String get epubLockAppBlock => 'un bloc qu’un livre ne peut pas contenir';

  @override
  String get epubLockContents => 'la table des matières du livre';

  @override
  String epubFailNotStorable(String what) =>
      'Un livre ne peut pas stocker ceci : $what.';

  @override
  String get epubFailNoteAdded =>
      'Une note de bas de page ne peut pas être ajoutée : celles d’un '
      'chapitre appartiennent au livre.';

  @override
  String get epubFailNoteStillCited =>
      'Le texte d’une note de bas de page a été retiré alors que le chapitre '
      'la cite encore.';

  @override
  String get epubFailDanglingNote =>
      'Il existe une référence à une note de bas de page qui n’existe pas.';

  @override
  String get epubFailTableColumns =>
      'Les colonnes d’un tableau ne peuvent pas être ajoutées ni retirées.';

  @override
  String get epubFailTableAlignment =>
      'Les colonnes d’un tableau ne peuvent pas recevoir d’alignement.';

  @override
  String get epubFailTaskBox =>
      'Une case à cocher ne peut pas être ajoutée à un élément de liste ni '
      'retirée.';

  @override
  String get epubFailKindChange =>
      'Un bloc ne peut pas devenir ce type de bloc.';

  @override
  String get epubFailNoPlace =>
      'Il n’y a pas de place dans le chapitre pour ce bloc.';

  @override
  String get epubFailFormatting =>
      'La mise en forme de ce paragraphe ne peut pas être modifiée.';

  @override
  String get epubFailRunsMerge =>
      'Le retirer ferait fusionner le texte de part et d’autre en un seul '
      'paragraphe.';

  @override
  String get epubFailItemShape =>
      'Un élément de liste ou une note de bas de page ne peut contenir qu’un '
      'seul bloc.';

  @override
  String get epubFailEmptyChapter => 'Le chapitre se retrouverait sans texte.';

  @override
  String get epubFailUnreadable =>
      'Un bloc du livre n’a pas pu être lu en toute sécurité.';

  @override
  String get epubFailMismatch =>
      'Le chapitre ne se relirait pas tel qu’il a été écrit.';

  @override
  String get epubFailMalformed => 'Le chapitre ne serait pas bien formé.';

  @override
  String get epubEditElsewhere =>
      'Ce livre est en cours de modification ailleurs.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 paragraphe modifié dans « $book »'
      : '$count paragraphes modifiés dans « $book »';

  @override
  String get epubReviewWorking => 'Lecture de vos modifications…';

  @override
  String get epubReviewKindChanged => 'Modifié';

  @override
  String get epubReviewKindReformatted => 'Mise en forme modifiée';

  @override
  String get epubReviewKindAdded => 'Ajouté';

  @override
  String get epubReviewKindRemoved => 'Retiré';

  @override
  String get epubReviewKindMoved => 'Déplacé';

  @override
  String get epubReviewBefore => 'Avant';

  @override
  String get epubReviewAfter => 'Après';

  @override
  String get epubReviewUndo => 'Annuler cette modification';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 marque de vos notes est mise à jour'
      : '$count marques de vos notes sont mises à jour';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 marque reste dans sa note, sans place dans le livre'
      : '$count marques restent dans leurs notes, sans place dans le livre';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 surlignage suit le texte'
      : '$count surlignages suivent le texte';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 annotation suit le texte'
      : '$count annotations suivent le texte';

  @override
  String epubReviewBookmarks(int count) =>
      count == 1 ? '1 signet suit le texte' : '$count signets suivent le texte';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 lien vers ce livre est mis à jour'
      : '$count liens vers ce livre sont mis à jour';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 passage n’a plus de place dans le livre. Son surlignage reste dans '
            'la note.'
      : '$count passages n’ont plus de place dans le livre. Leurs surlignages '
            'restent dans les notes.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note : « $quote »';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citation que vous avez modifiée dans vos notes est laissée telle '
            'quelle.'
      : '$count citations que vous avez modifiées dans vos notes sont '
            'laissées telles quelles.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 note n’a pas pu être lue. Une nouvelle tentative aura lieu à '
            'l’enregistrement.'
      : '$count notes n’ont pas pu être lues. Une nouvelle tentative aura '
            'lieu à l’enregistrement.';

  @override
  String get epubReviewTrash =>
      'Le livre tel qu’il était va dans la corbeille, d’où vous pouvez le '
      'restaurer.';

  @override
  String epubReviewSyncSize(String size) =>
      'La synchronisation renverra le fichier entier ($size).';

  @override
  String get epubReviewNoTrash =>
      'La corbeille est désactivée : il n’y a aucun moyen de revenir au livre '
      'tel qu’il était.';

  @override
  String get epubReviewNoTrashConfirm => 'Enregistrer sans retour possible';

  @override
  String get epubReviewCannot => 'Ce paragraphe ne peut pas être écrit';

  @override
  String get epubReviewGoTo => 'Aller au paragraphe';

  @override
  String get epubReviewSave => 'Enregistrer dans le livre';

  @override
  String get epubReviewDiscardAll => 'Tout abandonner';

  @override
  String get epubReviewKeepWriting => 'Continuer à écrire';

  @override
  String get epubCoverMenu => 'Définir la couverture…';

  @override
  String get epubCoverTitle => 'Définir la couverture';

  @override
  String get epubCoverCurrent => 'Couverture actuelle';

  @override
  String get epubCoverNew => 'Nouvelle couverture';

  @override
  String get epubCoverChoose => 'Choisir une image…';

  @override
  String get epubCoverFromLibrary => 'Depuis la bibliothèque…';

  @override
  String get epubCoverPaste => 'Coller une image';

  @override
  String get epubCoverLink => 'Adresse d’une image';

  @override
  String get epubCoverClipboardEmpty =>
      'Il n’y a pas d’image dans le presse-papiers.';

  @override
  String get epubCoverNotAPicture =>
      'Ce n’est pas une image que Niman peut lire.';

  @override
  String get epubCoverTooLarge => 'Cette image est trop grande.';

  @override
  String get epubRewriteUnsaved =>
      'Ce livre est en cours de modification ou a des modifications non '
      'enregistrées. Enregistrez-les ou abandonnez-les, puis réessayez.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Entre-temps, le livre a changé sur le disque et rien n’a été écrit. '
      'Réessayez.';

  @override
  String get epubCoverSet => 'Couverture définie.';

  @override
  String get epubCoverSetTrash =>
      'Couverture définie. Le livre tel qu’il était est dans la corbeille.';

  @override
  String get epubDetailsMenu => 'Modifier les détails…';

  @override
  String get epubDetailsTitle => 'Modifier les détails';

  @override
  String get epubDetailsTitleMissing => 'Un livre a besoin d’un titre.';

  @override
  String get epubDetailsAddAuthor => 'Ajouter un auteur';

  @override
  String get epubDetailsSortedAs => 'Classé sous';

  @override
  String get epubDetailsNumber => 'Numéro';

  @override
  String get epubDetailsNumberWrong =>
      'Écrivez un nombre, par exemple 3 ou 2.5.';

  @override
  String get epubDetailsYear => 'Année';

  @override
  String get epubDetailsYearWrong =>
      'Écrivez l’année en chiffres, par exemple 1923.';

  @override
  String get epubDetailsPublisher => 'Éditeur';

  @override
  String get epubDetailsLanguageWrong =>
      'Écrivez un code de langue, par exemple fr, en ou pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifiant : $id';

  @override
  String get epubDetailsSubjects => 'Sujets';

  @override
  String get epubDetailsAddSubject => 'Ajouter un sujet';

  @override
  String get epubDetailsDescriptionNote =>
      'Cette description est mise en forme ; la modifier efface cette mise '
      'en forme.';

  @override
  String get epubDetailsSavedTrash =>
      'Enregistré dans le livre. Le livre tel qu’il était est dans la '
      'corbeille.';

  @override
  String get epubContentsDamaged =>
      'La table des matières de ce livre est dans un fichier qui contient '
      'des erreurs et ne peut pas être modifiée.';

  @override
  String get epubContentsEdit => 'Modifier la table des matières';

  @override
  String get epubContentsNone => 'Ce livre n’a pas de table des matières.';

  @override
  String get epubContentsAddHere => 'Ajouter une entrée ici';

  @override
  String get epubContentsFind => 'Trouver les titres dans le texte';

  @override
  String get epubContentsNoHeadings =>
      'Le texte n’a pas de titres qui ne soient déjà dans la table des '
      'matières.';

  @override
  String get epubContentsNote =>
      'Retirer une entrée ne retire pas le chapitre : le texte, les '
      'surlignages et les liens restent où ils sont.';

  @override
  String get epubContentsNotShown =>
      'Pas affichée à la lecture : elle n’a pas de titre, ou rien à ouvrir.';

  @override
  String get epubContentsFromText => 'Du texte';

  @override
  String get epubContentsDiffers =>
      'Ce livre a deux tables des matières, pour les liseuses récentes et '
      'pour les anciennes, et elles ne disent pas la même chose. Une fois '
      'enregistrées, si.';

  @override
  String get epubContentsOnlyStart =>
      'Rien dans ce chapitre ne peut être marqué : l’entrée s’ouvre donc à '
      'son début.';

  @override
  String get epubContentsEmpty =>
      'Une table des matières a besoin d’au moins une entrée.';

  @override
  String epubContentsLevel(int level) => 'Niveau $level';

  @override
  String get shelfDescriptionMore => 'Afficher plus';

  @override
  String get shelfDescriptionLess => 'Afficher moins';

  @override
  String get epubReviewUnplacedNote =>
      'Non placé : il reste dans votre brouillon';

  @override
  String get epubReviewEmpty => 'Il n’y a rien à enregistrer.';

  @override
  String get epubReviewBroken =>
      'Les modifications n’ont pas pu être examinées.';

  @override
  String get epubReviewBrokenChanged =>
      'Le livre a changé sur le disque. Revenez à l’éditeur : le livre sera '
      'relu.';

  @override
  String get epubSaving => 'Enregistrement…';

  @override
  String get epubSaved => 'Enregistré dans le livre.';

  @override
  String get epubSaveChanged =>
      'Le livre a changé sur le disque pendant que vous écriviez. Vos '
      'modifications ont été appliquées à son nouveau texte : relisez-les et '
      'enregistrez de nouveau.';

  @override
  String get epubSaveUnverified =>
      'Le nouveau livre ne correspondait pas à l’ancien, donc rien n’a été '
      'modifié.';

  @override
  String get epubSaveRefused =>
      'Ce livre ne peut plus être modifié, donc rien n’a été modifié.';

  @override
  String get epubSaveUnwritable =>
      'Le livre n’a pas pu être écrit : il n’y a pas de place ou pas '
      'd’autorisation. Rien n’a été modifié.';

  @override
  String get epubSaveStale =>
      'Le texte a changé pendant la vérification des modifications. '
      'Relisez-les et enregistrez de nouveau.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Le livre est enregistré, mais 1 note n’a pas pu être mise à jour.'
      : 'Le livre est enregistré, mais $count notes n’ont pas pu être mises à '
            'jour.';

  @override
  String get epubSaveTryAgain => 'Réessayer';

  @override
  String get epubSaveUnexpected =>
      'Le livre n’a pas pu être enregistré. Rien n’a été modifié ; les '
      'détails sont dans le journal.';

  @override
  String get epubShowControlsHint => 'Afficher les commandes';
  @override
  String get epubStatusClockTitle => 'Heure en plein écran';
  @override
  String get epubStatusBatteryTitle => 'Batterie en plein écran';
  @override
  String get epubStatusSubtitle =>
      'Pendant la lecture d’un livre en plein écran';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Lire à voix haute';
  @override
  String get readAloudFromHere => 'Lire à voix haute à partir d’ici';
  @override
  String get readAloudStop => 'Arrêter la lecture';
  @override
  String get readAloudPrevious => 'Paragraphe précédent';
  @override
  String get readAloudNext => 'Paragraphe suivant';
  @override
  String get readAloudPause => 'Pause';
  @override
  String get readAloudResume => 'Reprendre';
  @override
  String readAloudSpeed(String speed) => 'Vitesse $speed';
  @override
  String get readAloudSpeedTitle => 'Vitesse';
  @override
  String get readAloudVoice => 'Voix';
  @override
  String get readAloudVoiceTitle => 'Voix et vitesse';
  @override
  String readAloudVoiceNumber(int n) => 'Voix $n';
  @override
  String get readAloudDefault => 'Voix par défaut';
  @override
  String get readAloudLanguage => 'Langue';
  @override
  String get readAloudFromBook => 'du livre';
  @override
  String get readAloudOnDevice => 'sur l’appareil';
  @override
  String get readAloudNeedsNetwork => 'nécessite le réseau';
  @override
  String readAloudListen(String voice) => 'Écouter $voice';
  @override
  String get readAloudSettings => 'Paramètres de synthèse vocale';
  @override
  String get readAloudBackToVoice => 'Revenir à la voix';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · paragraphe $paragraph sur $paragraphs';
  @override
  String get readAloudPaused => 'En pause';
  @override
  String get readAloudDeviceVoice => 'voix de l’appareil';
  @override
  String readAloudNoVoiceTitle(String language) => 'Aucune voix en $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ce livre est en $language, mais l’appareil n’a pas de voix pour cette '
      'langue. Vous pouvez en installer une dans les paramètres de synthèse '
      'vocale du système, ou le faire lire avec la voix par défaut.';
  @override
  String get readAloudUseDefault => 'Utiliser la voix par défaut';
  @override
  String get readAloudInstallVoice => 'Installer une voix';
  @override
  String get readAloudSample => 'Voici comment lit cette voix.';
  @override
  String get readAloudChannel => 'Lecture à voix haute';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Format du lien';
  @override
  String get linkTypeSubtitle => 'Ce que le bouton lien de l’éditeur insère';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Mettre à jour les liens après un renommage ou un déplacement';
  @override
  String get linkUpdateSubtitle =>
      'Ce qui arrive aux liens qui pointent vers une note ou un dossier '
      'renommé ou déplacé';
  @override
  String get linkUpdateAutomatic => 'Automatiquement';
  @override
  String get linkUpdateAsk => 'Demander à chaque fois';
  @override
  String get linkUpdateNever => 'Jamais';
  @override
  String get linkUpdateAskTitle => 'Mettre à jour les liens ?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notes qui pointent vers ce qui a bougé : $notes. Mettre à jour leurs '
      'liens ?';
  @override
  String get linkUpdateConfirm => 'Mettre à jour';
  @override
  String get linkUpdateKeep => 'Laisser tels quels';
  @override
  String get newItemLocationTitle =>
      'Les nouvelles notes et dossiers vont dans';
  @override
  String get newItemLocationRoot => 'Racine de la bibliothèque';
  @override
  String get newItemLocationOpenNote => 'Dossier de la note ouverte';
  @override
  String get indentWidthTitle => 'Largeur d’indentation';
  @override
  String get indentWidthSubtitle =>
      'Espaces ajoutés à chaque niveau d’indentation dans l’éditeur';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Langue';
  @override
  String get languageSubtitle => 'La langue des textes de l’app';
  @override
  String get languageSystem => 'Système';
  @override
  String get weekStartTitle => 'Premier jour de la semaine';
  @override
  String get weekStartSubtitle =>
      'Le jour où les calendriers commencent la semaine. Celui du système par '
      'défaut ; un jour choisi ici vaut sur chaque appareil de la '
      'bibliothèque.';
  @override
  String get weekStartSystem => 'Système';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Ajouter un élément';
  @override
  String get listAddTooltip => 'Ajouter un élément';
  @override
  String get listEmpty => 'Aucun élément pour l’instant';
  @override
  String get listDragHandleLabel => 'Réorganiser l’élément';
  @override
  String get shoppingListName => 'Liste de courses';
  @override
  String get checklistName => 'Liste de contrôle';
  @override
  String get shoppingQuantityLabel => 'Quantité';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Aucun enregistrement pour l’instant';
  @override
  String get audioRecord => 'Enregistrer';
  @override
  String get audioStop => 'Arrêter';
  @override
  String get audioPlay => 'Lire';
  @override
  String get audioDelete => 'Supprimer l’enregistrement';
  @override
  String get audioImport => 'Importer un fichier audio';
  @override
  String get audioRecording => 'Enregistrement…';
  @override
  String get audioPermissionDenied =>
      'Accès au microphone refusé — il est nécessaire pour enregistrer.';
  @override
  String get newAudioNoteTitle => 'Nouvelle note vocale';
  @override
  String get newAudioNoteDefault => 'Mon enregistrement';
  @override
  String get showAudioTooltip => 'Afficher les enregistrements';
  @override
  String get audioMessageHint => 'Écrire une note…';
  @override
  String get audioSend => 'Envoyer';
  @override
  String get audioRename => 'Renommer l’enregistrement';
  @override
  String get audioDescriptionHint => 'Décrire cet enregistrement…';
  @override
  String get audioEditDescription => 'Modifier la description';
  @override
  String get audioCopyDescription => 'Copier la description';
  @override
  String get audioDescriptionCopied => 'Description copiée';
  @override
  String get audioDeleteNote => 'Supprimer la note';
  @override
  String get audioEditNote => 'Modifier la note';
  @override
  String get audioPause => 'Pause';
  @override
  String get audioSpeed => 'Vitesse de lecture';
  @override
  String get audioEditTitle => 'Modifier le titre';
  @override
  String get audioTitleHint => 'Titre de cet enregistrement…';
  @override
  String audioUntitled(int n) => 'Enregistrement $n';
  @override
  String get audioMoreActions => "Plus d'actions";
  @override
  String get audioDiscardRecording => "Abandonner l'enregistrement";
  @override
  String get audioPauseRecording => 'Mettre l’enregistrement en pause';
  @override
  String get audioResumeRecording => 'Reprendre l’enregistrement';
  @override
  String get audioRecordingPaused => 'En pause';
  @override
  String get audioSavingRecording => 'Enregistrement du fichier…';

  @override
  String get audioSlideUpToLock =>
      'Faites glisser vers le haut pour verrouiller';
  @override
  String get audioPlayFailed => 'Impossible de lire l’audio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Note rapide';
  @override
  String get trayOpen => 'Ouvrir Niman';
  @override
  String get trayQuit => 'Quitter';
  @override
  String get closeToTrayTitle => 'Fermer dans la zone de notification';
  @override
  String get closeToTraySubtitle =>
      'Le × de la fenêtre masque Niman et le laisse tourner, pour que les '
      'rappels arrivent encore. On quitte depuis le menu de l’icône.';
  @override
  String get shortcutNewTodo => 'Nouvelle tâche';
  @override
  String get shortcutNewNote => 'Nouvelle note';
  @override
  String get shortcutNewList => 'Nouvelle liste';
  @override
  String get shortcutNewAudio => 'Nouvelle note vocale';
  @override
  String get shortcutToggleSidebar =>
      'Afficher ou masquer l’arborescence des fichiers';
  @override
  String get shortcutCloseTab => 'Fermer la note actuelle';
  @override
  String get shortcutReopenTab => "Rouvrir l'onglet fermé";
  @override
  String get shortcutNextTab => 'Note ouverte suivante';
  @override
  String get shortcutPreviousTab => 'Note ouverte précédente';
  @override
  String get shortcutNoteBack => 'Précédent';
  @override
  String get shortcutNoteForward => 'Suivant';
  @override
  String get shortcutEditorSection => 'Dans l’éditeur';
  @override
  String get shortcutFormatSection => 'Mise en forme';
  @override
  String get shortcutCursorSection => 'Curseur et sélection';
  @override
  String get cursorWordLeft => 'Mot à gauche';
  @override
  String get cursorWordRight => 'Mot à droite';
  @override
  String get cursorRowStart => 'Début de la ligne affichée';
  @override
  String get cursorRowEnd => 'Fin de la ligne affichée';
  @override
  String get cursorLineStart => 'Début de la ligne';
  @override
  String get cursorLineEnd => 'Fin de la ligne';
  @override
  String get cursorNoteStart => 'Début de la note';
  @override
  String get cursorNoteEnd => 'Fin de la note';
  @override
  String get cursorParagraphUp => 'Paragraphe précédent';
  @override
  String get cursorParagraphDown => 'Paragraphe suivant';
  @override
  String get cursorPageUp => 'Page précédente';
  @override
  String get cursorPageDown => 'Page suivante';
  @override
  String get cursorDeleteWordBefore => 'Supprimer le mot avant';
  @override
  String get cursorDeleteWordAfter => 'Supprimer le mot après';
  @override
  String get cursorDeleteToLineStart => 'Supprimer jusqu’au début de la ligne';
  @override
  String get cursorDeleteToLineEnd => 'Supprimer jusqu’à la fin de la ligne';
  @override
  String cursorSelect(String what) => 'Sélectionner : $what';
  @override
  String get shortcutFind => 'Rechercher';
  @override
  String get shortcutReplace => 'Rechercher et remplacer';
  @override
  String get shortcutSavingNote =>
      'Les modifications sont enregistrées automatiquement : il n’y a pas '
      'de raccourci d’enregistrement.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Chargement…';
  @override
  String get noteStatusSaving => 'Enregistrement…';
  @override
  String get noteStatusUnsaved => 'Non enregistré';
  @override
  String get noteStatusSaved => 'Enregistré';
  @override
  String get noteStatusError => 'Erreur';
  @override
  String get noteStatusSaveFailed => 'Non enregistrée · réessayer';
  @override
  String get noteSaveFailedSnack =>
      'Cette note n’a pas pu être enregistrée. Niman va réessayer.';
  @override
  String get noteStatusGone => 'Absente du disque · réenregistrer';
  @override
  String get noteGoneSnack =>
      'Cette note n’est plus sur le disque. Son texte est conservé ici '
      ': touchez l’état pour la réenregistrer.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Impossible d’enregistrer « $name ». Son texte est conservé en '
      'mémoire.';
  @override
  String get noteChangedOnDisk =>
      'Un autre programme a modifié cette note. Cette version est conservée '
      'dans l’historique.';
  @override
  String get noteNotText =>
      'Ce fichier n’est pas une note texte, Niman '
      'ne peut donc pas l’afficher ici.';
  @override
  String get noteReadAsWindows1252 =>
      "Ce fichier n'est pas en UTF-8 ; il a été lu comme du Windows-1252. À "
      "l'enregistrement, il sera écrit en UTF-8.";
  @override
  String get noteLoadFailed => 'Impossible d’ouvrir cette note.';
  @override
  String get noteLoadMissing =>
      'Le fichier de cette note n’est plus sur le disque.';
  @override
  String get noteLoadDenied =>
      'Niman n’a pas l’autorisation de lire cette note.';
  @override
  String get noteLoadLocked =>
      'Un autre programme utilise cette note. Réessayez dans un instant.';
  @override
  String wordCount(int count) => count == 1 ? '1 mot' : '$count mots';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Objectif de mots : $count / $goal';
  @override
  String get outlineTooltip => 'Plan';
  @override
  String get outlineNoHeadings => 'Aucun titre';
  @override
  String get outlineNoTitle => '(sans titre)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Gras';
  @override
  String get toolbarItalic => 'Italique';
  @override
  String get toolbarStrikethrough => 'Barré';

  @override
  String get toolbarHighlight => 'Surligné';
  @override
  String get toolbarSuperscript => 'Exposant';
  @override
  String get toolbarUnderline => 'Souligné';
  @override
  String get toolbarLink => 'Lien';
  @override
  String get toolbarCode => 'Bloc de code';
  @override
  String get toolbarImage => 'Insérer une image';
  @override
  String get toolbarTable => 'Tableau';

  @override
  String get toolbarColumns => 'Colonnes';

  @override
  String get columnsLeft => 'Colonne de gauche';

  @override
  String get columnsRight => 'Colonne de droite';
  @override
  String get tableRow => 'Ligne';
  @override
  String get tableColumn => 'Colonne';
  @override
  String get tableAddRowAbove => 'Insérer une ligne au-dessus';
  @override
  String get tableAddRowBelow => 'Insérer une ligne en dessous';
  @override
  String get tableMoveRowUp => 'Monter la ligne';
  @override
  String get tableMoveRowDown => 'Descendre la ligne';
  @override
  String get tableDuplicateRow => 'Dupliquer la ligne';
  @override
  String get tableDeleteRow => 'Supprimer la ligne';
  @override
  String get tableAddColumnLeft => 'Insérer une colonne à gauche';
  @override
  String get tableAddColumnRight => 'Insérer une colonne à droite';
  @override
  String get tableMoveColumnLeft => 'Déplacer la colonne à gauche';
  @override
  String get tableMoveColumnRight => 'Déplacer la colonne à droite';
  @override
  String get tableAlignLeft => 'Aligner à gauche';
  @override
  String get tableAlignCenter => 'Centrer';
  @override
  String get tableAlignRight => 'Aligner à droite';
  @override
  String get tableDuplicateColumn => 'Dupliquer la colonne';
  @override
  String get tableDeleteColumn => 'Supprimer la colonne';
  @override
  String get tableSortAscending => 'Trier par colonne (A → Z)';
  @override
  String get tableSortDescending => 'Trier par colonne (Z → A)';
  @override
  String get tableAddRow => 'Ajouter une ligne';
  @override
  String get tableAddColumn => 'Ajouter une colonne';
  @override
  String get cheatsheetTitle => 'Aide-mémoire Markdown';
  @override
  String get cheatsheetCopy => 'Copier';
  @override
  String get cheatsheetCopied => 'Copié';
  @override
  String get copyCode => 'Copier le code';
  @override
  String get codeCopied => 'Code copié';
  @override
  String get cheatsheetInsert => 'Insérer dans la note';
  @override
  String get cheatHeadings => 'Titres';
  @override
  String get cheatEmphasis => 'Gras, italique, barré';
  @override
  String get cheatHtmlFormats => 'Souligné, exposant, indice';
  @override
  String get cheatLists => 'Listes';
  @override
  String get cheatChecklists => 'Listes de cases à cocher';
  @override
  String get cheatQuotes => 'Citations';

  @override
  String get cheatCallouts => 'Encadrés';
  @override
  String get cheatLinks => 'Liens';
  @override
  String get cheatWikilinks => 'Liens vers des notes';
  @override
  String get cheatEmbeds => 'Images et intégrations';
  @override
  String get cheatTags => 'Tags';
  @override
  String get cheatInlineCode => 'Code dans une phrase';
  @override
  String get cheatCodeBlocks => 'Blocs de code';
  @override
  String get cheatMath => 'Mathématiques';
  @override
  String get cheatTables => 'Tableaux';

  @override
  String get cheatColumns => 'Colonnes';
  @override
  String get cheatFootnotes => 'Notes de bas de page';
  @override
  String get cheatRule => 'Ligne horizontale';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Métadonnées EPUB';
  @override
  String get cheatTemplates => 'Espaces réservés des modèles';
  @override
  String get menuAddLink => 'Ajouter un lien';
  @override
  String get menuAddExternalLink => 'Ajouter un lien externe';
  @override
  String get menuOpenLink => 'Ouvrir le lien';
  @override
  String get menuCopyLink => 'Copier le lien';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Paragraphe';
  @override
  String get menuInsert => 'Insérer';
  @override
  String get menuBody => 'Corps du texte';
  @override
  String get formatSubscript => 'Indice';
  @override
  String get formatInlineCode => 'Code';
  @override
  String get insertFootnote => 'Note de bas de page';
  @override
  String get insertCallout => 'Encadré';
  @override
  String get insertRule => 'Ligne horizontale';
  @override
  String get insertCodeBlock => 'Bloc de code';
  @override
  String get insertMathBlock => 'Bloc mathématique';
  @override
  String get menuHeadingWord => 'Titre';
  @override
  String get toolbarHeading => 'Titre';
  @override
  String get toolbarList => 'Liste';
  @override
  String get toolbarOrderedList => 'Liste numérotée';
  @override
  String get toolbarChecklist => 'Liste de cases à cocher';
  @override
  String get toolbarQuote => 'Citation';
  @override
  String get toolbarIndent => 'Augmenter l’indentation';
  @override
  String get toolbarOutdent => 'Réduire l’indentation';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Outils';
  @override
  String get formatPanelOpen => 'Panneau de format';
  @override
  String get toolbarInlineMath => 'Formule en ligne';
  @override
  String get toolbarEmbedNote => 'Incorporer une note';
  @override
  String get formatPanelBack => 'Retour au clavier';
  @override
  String get formatPanelBody => 'Texte';
  @override
  String get formatPanelImage => 'Image';
  @override
  String get formatPanelNoImage =>
      'Hors d’une bibliothèque, il n’y a nulle part où copier l’image';
  @override
  String get editorToolsTitle => "Outils de l'éditeur";
  @override
  String get toolCountListTitle => 'Compter une liste';
  @override
  String get toolCountListSubtitle =>
      'Additionne ce que les lignes énumèrent, en liste à cocher';
  @override
  String get toolCountListNeedsList => "Cette note n'a aucune liste à compter";
  @override
  String get tallySourceLabel => 'Liste';
  @override
  String get tallyCutLabel => 'Lire chaque ligne comme';
  @override
  String get tallyCutDash => 'Nom - valeurs';
  @override
  String get tallyCutColon => 'Nom : valeurs';
  @override
  String get tallyCutCommas => 'Valeurs séparées par des virgules';
  @override
  String get tallyCutWhole => 'Toute la ligne, comme une seule valeur';
  @override
  String get tallySortLabel => 'Ordre';
  @override
  String get tallySortCount => "Les plus nombreux d'abord";
  @override
  String get tallySortAlphabetical => 'Alphabétique';
  @override
  String get tallySortFirstSeen => "Dans l'ordre de la liste";
  @override
  String get tallyInsert => 'Insérer';
  @override
  String get tallyUpdate => 'Mettre à jour';
  @override
  String get tallyNothingToCount => 'Rien à compter ici';
  @override
  String get headingDialogTitle => 'Niveau du titre';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Barre d’outils de l’éditeur';
  @override
  String get toolbarSettingsHint =>
      'Glissez pour réorganiser ; l’œil affiche ou masque un bouton.';
  @override
  String get toolbarShowButton => 'Afficher';
  @override
  String get toolbarHideButton => 'Masquer';
  @override
  String get toolbarResetOrder => 'Restaurer les valeurs par défaut';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Afficher l’aperçu';
  @override
  String get showEditorTooltip => 'Afficher l’éditeur';
  @override
  String get noteModeEdit => 'Modifier';
  @override
  String get noteModeRead => 'Lire';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Rechercher dans les notes';
  @override
  String get searchModeWords => 'Mots';
  @override
  String get searchModeContains => 'Contient';
  @override
  String get searchEmptyHint =>
      'Saisissez pour chercher dans la bibliothèque. Ajoutez des filtres comme '
      '#tag, in:dossier ou status:draft ; le bouton ? montre la syntaxe';
  @override
  String get searchTooShortHint => 'Saisissez au moins 2 caractères';
  @override
  String get searchBooksTitle => 'Rechercher dans les PDF et les livres';
  @override
  String get searchBooksSubtitle =>
      'Lit en arrière-plan le texte des PDF et des EPUB de la '
      'bibliothèque pour que la recherche puisse le trouver. Cela '
      'prend de quelques minutes à plusieurs heures, et les mots sont '
      'conservés dans un fichier sur cet appareil uniquement.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Livres lus: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Illisibles: $count';
  @override
  String get searchBooksNone => 'Aucun PDF ni EPUB dans la bibliothèque';
  @override
  String get searchNoMatches => 'Aucun résultat';
  @override
  String get searchLoadMore => 'Afficher plus';
  @override
  String get searchFiltersTooltip => 'Filtres';
  @override
  String get searchFilterTag => 'Étiquette';
  @override
  String get searchFilterFolder => 'Dossier';
  @override
  String get searchFilterModifiedSince => 'Modifiée depuis';
  @override
  String get searchFilterModifiedBefore => 'Modifiée avant';
  @override
  String get searchFilterCreatedSince => 'Créée depuis';
  @override
  String get searchFilterCreatedBefore => 'Créée avant';
  @override
  String get searchFilterHasLinks => 'A des liens';
  @override
  String get searchFilterHasTasks => 'A des tâches à faire';
  @override
  String get searchFilterType => 'Type de note';
  @override
  String get searchFilterLinksTo => 'Pointe vers';
  @override
  String get searchOrderRelevance => 'Pertinence';
  @override
  String get searchHelpTitle => 'Syntaxe de recherche';
  @override
  String get searchHelpWords =>
      'Les deux mots ; le dernier aussi comme début de mot';
  @override
  String get searchHelpPhrase => "L'expression exacte";
  @override
  String get searchHelpNot => 'Sans le mot';
  @override
  String get searchHelpOr => "L'un ou l'autre (OR en majuscules)";
  @override
  String get searchHelpTag => "A l'étiquette";
  @override
  String get searchHelpField =>
      'Champ du frontmatter (status = draft marche aussi)';
  @override
  String get searchHelpFolder => 'Dans le dossier';
  @override
  String get searchHelpDates =>
      'Modifiée ou créée : année, mois ou jour, avec > < >= <=';
  @override
  String get searchHelpCompare =>
      'notes selon le nombre ou la date d’une propriété, aussi 18..30';
  @override
  String get searchHelpSort =>
      'dans l’ordre d’une propriété ; avec le moins, les plus grands d’abord';
  @override
  String get searchHelpLinks => 'A un lien vers une autre note';
  @override
  String get searchHelpType => 'Notes de ce type';
  @override
  String get searchHelpLinksTo => 'Notes qui pointent vers la note';
  @override
  String get searchHelpNotes =>
      "OR relie deux mots ou deux filtres ; entre un mot et un filtre, c'est "
      'simplement le mot OR.';
  @override
  String get searchInFolderAction => 'Rechercher dans ce dossier';
  @override
  String get searchRecentTitle => 'Recherches récentes';
  @override
  String get searchSavedTitle => 'Recherches enregistrées';
  @override
  String get searchRemoveRecent => 'Retirer des recherches récentes';
  @override
  String get searchSaveQuery => 'Enregistrer cette recherche';
  @override
  String get searchUnsaveQuery => 'Retirer des recherches enregistrées';
  @override
  String get searchSavedMoveToTop => 'Déplacer en haut';
  @override
  String get searchStop => 'Arrêter';
  @override
  String searchScanning(int scanned, int total) =>
      'Recherche… $scanned sur $total notes';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Les $shown premiers sur $total';
  @override
  String searchTasksAndEvents(int count) => 'Tâches et événements · $count';
  @override
  String searchInBooks(int count) => 'Dans les livres · $count';
  @override
  String searchBookPage(String page) => 'Page $page';
  @override
  String searchNotes(int count) => 'Notes · $count';
  @override
  String searchMatches(int count) =>
      count == 1 ? '1 occurrence' : '$count occurrences';
  @override
  String searchMatchesAtLeast(int count) => '$count+ occurrences';
  @override
  String get searchMatchesFurther => 'Occurrences plus loin';
  @override
  String get searchLookingInIndex => "Recherche dans les mots de l'index…";
  @override
  String get searchInsideWords =>
      "Aucun mot entier trouvé — résultats à l'intérieur des mots";
  @override
  String get searchNoWholeWords => 'Aucun mot entier trouvé';
  @override
  String get searchInsideWordsScan =>
      "Chercher à l'intérieur des mots (lit toutes les notes)";
  @override
  String searchDidYouMean(String text) => 'Vouliez-vous dire $text\u00A0?';
  @override
  String searchGoal(String scope) => 'Objectif $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Remplacer…';
  @override
  String get replaceInNoteAction => 'Remplacer dans cette note…';
  @override
  String get replaceInThisNote => 'Remplacer dans cette note';
  @override
  String get replaceWithLabel => 'Remplacer par';
  @override
  String get replaceCaseSensitive => 'Respecter la casse';
  @override
  String get replaceWholeWordsHint =>
      'seuls les mots entiers exacts sont remplacés';
  @override
  String get replaceConfirm => 'Remplacer';
  @override
  String get replaceCancel => 'Fermer';
  @override
  String get replaceUnavailable =>
      'Le remplacement n’est pas disponible pour l’instant';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'chaque occurrence du texte est remplacée, y compris dans les mots';
  @override
  String get replaceRegexHint =>
      r"l'expression est lue ligne par ligne ; $1 insère un groupe";
  @override
  String replaceRegexInvalid(String message) =>
      'Expression non valide : $message';

  @override
  String get replaceRegexEmpty =>
      "L'expression peut ne correspondre à aucun texte et remplacerait donc "
      'partout : faites-la correspondre à du texte';
  @override
  String replaceScopeCapped(int count) =>
      "dans les $count premières notes trouvées : l'aperçu s'arrête là, le "
      'remplacement touche toutes les notes';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Rechercher dans la note';
  @override
  String get editorFindHint => 'Rechercher';
  @override
  String get editorReplaceHint => 'Remplacer';
  @override
  String get editorFindCaseTooltip => 'Respecter la casse';
  @override
  String get editorFindWholeWordTooltip => 'Mot entier';
  @override
  String get editorFindRegexTooltip => 'Expression régulière';
  @override
  String get editorFindInSelectionTooltip => 'Dans la sélection';
  @override
  String get editorFindPreserveCaseTooltip => 'Conserver la casse';
  @override
  String get editorFindInvalidPattern => 'Motif non valide';
  @override
  String get editorFindPreviousTooltip => 'Correspondance précédente';
  @override
  String get editorFindNextTooltip => 'Correspondance suivante';
  @override
  String get editorFindCloseTooltip => 'Fermer la recherche';
  @override
  String get readerFindListTooltip => 'Toutes les occurrences';
  @override
  String get readerContentsFilter => 'Filtrer les titres';
  @override
  String get editorFindReplaceModeTooltip => 'Mode remplacement';
  @override
  String get editorReplaceOneTooltip => 'Remplacer cette correspondance';
  @override
  String get editorReplaceAllTooltip => 'Remplacer toutes';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Étiquettes';
  @override
  String get tagsTitle => 'Étiquettes';
  @override
  String get tagsEmpty =>
      'Aucune étiquette pour l’instant — ajoutez un #tag ou des '
      'étiquettes dans le frontmatter';
  @override
  String get tagsBackTooltip => 'Retour à la recherche';
  @override
  String get tagsNotesEmpty => 'Aucune note avec cette étiquette';
  @override
  String tagsNotesCapped(int limit) =>
      'Seules les $limit premières sont listées — recherchez l’étiquette '
      'pour restreindre';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Renommer le tag';
  @override
  String get tagRenameField => 'Nouveau nom';
  @override
  String tagRenameCount(int notes) => '$notes note(s) seront réécrites';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag existe déjà : les deux tags seront fusionnés';
  @override
  String get tagRenameMergeAction => 'Fusionner';
  @override
  String get tagRenameInvalid =>
      'Un tag est fait de lettres, chiffres, _ et -, avec / entre ses parties';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Renommé en #$tag dans $notes note(s)';
  @override
  String tagRenameFailed(int failed) => ' ($failed n’ont pas pu être écrites)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Le titre "$from" devient "$to" : mettre à jour les liens dans $notes '
      'note(s) ?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings titres ont été renommés : mettre à jour les liens dans '
      '$notes note(s) ?';
  @override
  String get headingLinksUpdate => 'Mettre à jour les liens';
  @override
  String headingLinksDone(int notes) => 'Liens mis à jour dans $notes note(s)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Mentions sans lien';
  @override
  String get unlinkedMentionsEmpty =>
      'Aucune autre note ne cite celle-ci sans la lier';
  @override
  String get unlinkedMentionsLink => 'Lier';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Lien introuvable';
  @override
  String get headingNotFoundTitle => 'Titre introuvable';
  @override
  String get blockNotFoundTitle => 'Bloc introuvable';
  @override
  String get ambiguousLinkTitle => 'Plusieurs notes correspondent';
  @override
  String get linksToNoteTitle => 'Liens vers cette note';
  @override
  String get linksToNoteEmpty => 'Aucune note ne renvoie ici';
  @override
  String get linksToNoteEmbed => 'intégrée';
  @override
  String get linksToNoteFurther => 'Mentionnée plus bas';
  @override
  String linksUpdating(int done, int total) =>
      'Mise à jour des liens : $done sur $total';
  @override
  String get openLinkFailed => 'Impossible d’ouvrir le lien';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'La note n’existe pas';
  @override
  String missingNoteDialogBody(String path) => 'Créer « $path » ?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Faites';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Toutes les dates';
  @override
  String get todoFilter => 'Filtrer';
  @override
  String get todoNoTokens => 'Aucun jeton dans cette liste';
  @override
  String get todoEmptyOpen => 'Aucune tâche à faire pour l’instant';
  @override
  String get todoEmptyFiltered => 'Aucune tâche ne correspond';
  @override
  String get todoTitle => 'Tâches';
  @override
  String get todoAddTooltip => 'Ajouter une tâche';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Le format todo.txt';
  @override
  String get todoHelpTooltip => 'Aide sur le format';
  @override
  String get todoHelpIntro =>
      'Vos tâches sont un simple fichier texte, une tâche par ligne. '
      'Niman écrit la syntaxe pour vous, mais rien n’est caché : vous '
      'pouvez modifier le fichier dans n’importe quel éditeur et Niman '
      'le relira.';
  @override
  String get todoHelpFilesTitle => 'Les deux fichiers';
  @override
  String get todoHelpFilesBody =>
      'Les tâches à faire sont dans todo.txt à la racine de votre '
      'bibliothèque. En terminant une tâche, sa ligne passe dans '
      'done.txt, pour que todo.txt reste court. Si une ligne terminée '
      'retrouve sa place dans todo.txt, Niman l’archive à la prochaine '
      'lecture des fichiers.';
  @override
  String get todoHelpLineTitle => 'Anatomie d’une ligne';
  @override
  String get todoHelpLineBody =>
      'Tout ce qui précède la description est facultatif et doit '
      'apparaître dans cet ordre :';
  @override
  String get todoHelpDoneBody =>
      'Marque la tâche comme faite. Niman l’ajoute quand vous cochez la '
      'case.';
  @override
  String get todoHelpPriority => 'de (A) à (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Priorité. A est la plus haute. Affichée en badge dans la liste.';
  @override
  String get todoHelpDatesBody =>
      'Date de complétion, puis date de création. Avec une seule date, '
      'c’est la date de création, sauf si la ligne commence par x.';
  @override
  String get todoHelpTokensTitle => 'Projets, contextes et étiquettes';
  @override
  String get todoHelpTokensBody =>
      'Partout dans la description, un mot avec l’un de ces préfixes '
      'devient une pastille sur laquelle filtrer. Rien n’est prédéfini : '
      'un jeton existe dès que vous l’écrivez.';
  @override
  String get todoHelpProjectBody =>
      'De quoi la tâche fait partie, par exemple +cuisine ou +thèse.';
  @override
  String get todoHelpContextBody =>
      'Où ou comment vous la ferez, par exemple @domicile ou @appels.';
  @override
  String get todoHelpHashtagBody =>
      'Une étiquette libre, pour tout ce que les deux autres ne '
      'couvrent pas.';
  @override
  String get todoHelpTagsTitle => 'Dates et rappels';
  @override
  String get todoHelpTagsBody =>
      'Ce sont des étiquettes clé:valeur. Niman les écrit depuis la '
      'fenêtre de la tâche et les lit où qu’elles apparaissent dans la '
      'ligne.';
  @override
  String get todoHelpDueBody =>
      'La date d’échéance. Elle conduit le badge coloré et les filtres '
      'par date.';
  @override
  String get todoHelpRemBody =>
      'Quand envoyer une notification, dans votre heure locale. Elle se '
      'déclenche écran éteint et application fermée.';
  @override
  String get todoHelpRemDesktop =>
      'Sur bureau, Niman doit être en marche quand l’heure arrive : le '
      'rappel s’affiche pendant que l’app est ouverte, et rien ne se '
      'déclenche quand elle est fermée.';
  @override
  String get todoHelpOtherBody =>
      'Conservées exactement comme écrites, pour que les étiquettes '
      'd’autres applications todo.txt survivent au voyage. Niman ne '
      'les interprète pas, rec: compris : une tâche récurrente n’est '
      'pas encore répétée.';
  @override
  String get todoHelpEditTitle => 'Édition hors de Niman';
  @override
  String get todoHelpEditBody =>
      'Une tâche que vous n’avez pas touchée est réécrite byte pour '
      'byte, espacements étranges compris. Modifiez une ligne et Niman '
      'réécrit cette ligne en forme canonique, en laissant le reste du '
      'fichier tranquille.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Ajouter une tâche';
  @override
  String get todoEditTitle => 'Modifier la tâche';
  @override
  String get todoDescriptionHint => 'Description';
  @override
  String get todoCancel => 'Annuler';
  @override
  String get todoSave => 'Enregistrer';
  @override
  String get todoEditAction => 'Modifier';
  @override
  String get todoDeleteAction => 'Supprimer';
  @override
  String get todoSetDue => 'Définir l’échéance';
  @override
  String get todoDueTomorrow => 'Demain';
  @override
  String get todoDueNextWeek => 'Dans une semaine';
  @override
  String get todoPickDate => 'Choisir une date…';
  @override
  String get todoQuickAddHint => 'Ajouter une tâche — +projet @contexte due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'En retard';
  @override
  String get todoDueToday => 'Aujourd’hui';
  @override
  String get todoDueNext7 => '7 prochains jours';
  @override
  String get todoDueNoDate => 'Sans date';
  @override
  String get todoSectionLater => 'Plus tard';
  @override
  String todoSectionPriority(String letter) => 'Priorité $letter';
  @override
  String get todoSectionNoPriority => 'Sans priorité';
  @override
  String get todoClearFilters => 'Effacer';
  @override
  String todoFilteredCount(int shown, int total) => '$shown sur $total';
  @override
  String todoFilterActive(int count) => 'Filtrer · $count';
  @override
  String todoDoneOn(String date) => 'Fait le $date';
  @override
  String get todoRowDue => 'Échéance';
  @override
  String get todoRowDueToday => 'Échéance aujourd’hui';
  @override
  String get todoSortTooltip => 'Trier';
  @override
  String get todoSortDue => 'Date d’échéance';
  @override
  String get todoSortPriority => 'Priorité';
  @override
  String get todoSortCreation => 'Date de création';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Aucune';
  @override
  String get todoMorePriorities => 'Plus…';
  @override
  String get todoPriorityTitle => 'Priorité';
  @override
  String get todoNoDueDate => 'Sans date d’échéance';
  @override
  String get todoNoReminder => 'Sans rappel';
  @override
  String get todoAddProject => '+ Projet';
  @override
  String get todoAddContext => '@ Contexte';
  @override
  String get todoAddHashtag => '# Étiquette';
  @override
  String get todoColumnProjects => 'Projets';
  @override
  String get todoColumnContexts => 'Contextes';
  @override
  String get todoColumnTags => 'Étiquettes';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Rappels de tâches';
  @override
  String get todoReminderChannelDescription =>
      'Alertes planifiées pour les tâches avec un horaire de rappel.';
  @override
  String get todoReminderBody => 'Rappel de tâche';
  @override
  String get todoReminderFallbackTitle => 'Rappel de tâche';
  @override
  String get todoReminderBlocked =>
      'Les notifications sont désactivées, les rappels ne s’afficheront '
      'pas.';
  @override
  String get todoReminderBattery =>
      'L’optimisation de la batterie est activée pour Niman. Le système '
      'peut mettre l’app en veille et perdre les rappels en attente.';
  @override
  String get todoReminderInexact =>
      'Cet appareil n’autorise pas les alarmes exactes : un rappel peut '
      'arriver avec quelques minutes de retard, écran éteint.';
  @override
  String get reminderShowTokensTitle =>
      'Étiquettes dans les notifications de rappel';
  @override
  String get reminderShowTokensSubtitle =>
      'Conserve +projet, @contexte et #tag dans la notification. Si c’est '
      'désactivé, seulement le texte de la tâche.';
  @override
  String get todoReminderFixAction => 'Ouvrir les paramètres';
  @override
  String get todoReminderDismissAction => 'Ignorer';
  @override
  String get todoReminderDue => 'Échéance';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Annuler';
  @override
  String get actionDownload => 'Télécharger';
  @override
  String get actionCreate => 'Créer';
  @override
  String get actionNew => 'Nouveau';
  @override
  String get actionSave => 'Enregistrer';
  @override
  String get actionClear => 'Vider';
  @override
  String get actionChoose => 'Choisir';
  @override
  String get actionDelete => 'Supprimer';
  @override
  String get actionRename => 'Renommer';
  @override
  String get renameNameInvalid =>
      'Le nom contient un caractère refusé par le système de fichiers.';
  @override
  String renameNameTaken(String name) => 'Ce dossier contient déjà « $name ».';
  @override
  String get actionMove => 'Déplacer';
  @override
  String get actionDuplicate => 'Dupliquer';
  @override
  String get saveAndClose => 'Enregistrer et fermer';
  @override
  String get closeUnsavedTitle => 'Modifications non enregistrées';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '« ${names.first} » contient des modifications non '
          'enregistrées. Les enregistrer avant de fermer ?';
    }
    return '$names.length notes contiennent des modifications non '
        'enregistrées. Les enregistrer avant de fermer ?';
  }

  @override
  String get closeSaveFailed =>
      'Enregistrement impossible ; la note reste ouverte.';
  @override
  String get actionRestore => 'Restaurer';
  @override
  String get actionEmpty => 'Vider';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Masquer le panneau';
  @override
  String get showSidebarTooltip => 'Afficher le panneau';
  @override
  String get windowMinimizeTooltip => 'Réduire';
  @override
  String get windowMaximizeTooltip => 'Agrandir';
  @override
  String get windowRestoreTooltip => 'Restaurer';
  @override
  String get windowCloseTooltip => 'Fermer';
  @override
  String get tabFiles => 'Notes';
  @override
  String get tabSearch => 'Recherche';
  @override
  String get tabSettings => 'Paramètres';
  @override
  String get quickNoteTitle => 'Note rapide';
  @override
  String get treeEmpty => 'Aucune note pour l’instant';
  @override
  String get railHidePlace => 'Masquer de la barre';
  @override
  String get emptyLibraryTitle => 'Il n’y a encore rien ici';
  @override
  String get emptyLibraryBody =>
      'Chaque note est un fichier Markdown dans le dossier que vous avez '
      'choisi.';
  @override
  String get emptyLibraryWrite => 'Écrire la première note';
  @override
  String get emptyLibraryWriteHint => 'Donnez-lui un nom et commencez à écrire';
  @override
  String get emptyLibraryImportFolderHint => 'Un coffre Obsidian aussi';
  @override
  String get emptyLibraryImportNotion => 'Importer depuis Notion';
  @override
  String get emptyLibraryImportNotionHint => 'À partir du fichier exporté';
  @override
  String get selectANote => 'Sélectionnez une note';
  @override
  String get showListTooltip => 'Afficher la liste';
  @override
  String get editRawTooltip => 'Modifier le texte brut';

  @override
  String get sortLastModified => 'Dernière modification';

  @override
  String get sortDateCreated => 'Date de création';

  @override
  String get sortSize => 'Taille';

  @override
  String get sortAscending => 'Croissant';

  @override
  String get sortDescending => 'Décroissant';
  @override
  String get viewList => 'Liste';
  @override
  String get viewGrid => 'Grille';
  @override
  String get viewGroup => 'Affichage';
  @override
  String get folderUpTooltip => 'Haut (Alt+Haut)';
  @override
  String get breadcrumbMoreTooltip => 'Autres dossiers';
  @override
  String get libraryCrumb => 'Bibliothèque';
  @override
  String folderEmpty(String name) => "Rien dans $name pour l'instant";
  @override
  String get folderEmptyHint =>
      'Touchez + pour créer une note ou un dossier ici.';
  @override
  String get newNoteTitle => 'Nouvelle note';
  @override
  String get newItemTooltip => 'Nouveau';
  @override
  String get closeMenuTooltip => 'Fermer';
  @override
  String get shellActionFailed => 'Impossible de terminer cette action';
  @override
  String get newFolderTitle => 'Nouveau dossier';
  @override
  String get newNoteSameFolder => 'Nouvelle note dans le même dossier';
  @override
  String get newFromTemplateSameFolder =>
      'Nouvelle depuis un modèle dans le même dossier';
  @override
  String trashOriginalPath(String path) => 'était dans $path';
  @override
  String get trashOriginalRoot =>
      '\u00e9tait \u00e0 la racine de la biblioth\u00e8que';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 \u00e9l\u00e9ment' : '$count \u00e9l\u00e9ments';
  @override
  String get newNoteHere => 'Nouvelle note ici';
  @override
  String get newAudioNoteHere => 'Nouvelle note vocale ici';
  @override
  String get newSlidesHere => 'Nouvelle présentation ici';
  @override
  String get newFlashcardsHere => 'Nouvelles cartes mémoire ici';
  @override
  String get newFolderHere => 'Nouveau dossier ici';
  @override
  String get newListNoteTitle => 'Nouvelle note-liste';
  @override
  String get newListNoteDefault => 'Ma liste';
  @override
  String get setAsQuickNote => 'Définir comme note rapide';
  @override
  String get currentQuickNote => 'Note rapide actuelle';
  @override
  String pinnedSectionCount(int count) => 'Épinglées · $count';
  @override
  String get templateFolderTitle => 'Dossier des modèles';
  @override
  String get newFromTemplateTitle => 'Nouveau depuis un modèle';
  @override
  String get newFromTemplateHere => 'Nouveau depuis un modèle ici';
  @override
  String get templateOpenFailed => 'Impossible d’ouvrir le modèle';
  @override
  String get templateFormTitle => 'Remplir le modèle';
  @override
  String get templateFormBacklink => 'Liée depuis';
  @override
  String get templateFormNoNote => 'Aucune note';
  @override
  String get templateFormPickNote => 'Choisir la note';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Emplacements réservés des modèles';
  @override
  String get templateHelpSubtitle =>
      'Date, titre et les autres valeurs à renseigner';
  @override
  String get quickNoteSubtitle => 'La note qu’ouvre l’onglet Note rapide';
  @override
  String get listFolderSubtitle => 'Les nouvelles listes de tâches';
  @override
  String get templateFolderSubtitle =>
      'La source de « Nouveau depuis un modèle »';
  @override
  String get attachmentsFolderSubtitle =>
      'Images et audio insérés dans une note';
  @override
  String get templateHelpIntro =>
      'Un modèle est une note ordinaire avec des trous. Créer une note '
      'depuis un modèle copie son texte et remplit les trous.';
  @override
  String get templateHelpUnknown =>
      'Un emplacement réservé que Niman ne connaît pas reste tel quel, '
      'pour qu’une coquille se voie dans la note au lieu de faire '
      'disparaître une ligne en silence.';
  @override
  String get templateHelpValuesTitle => 'Valeurs';
  @override
  String get templateHelpTitleBody =>
      'Le nom sous lequel la note va être créée.';
  @override
  String get templateHelpDateBody =>
      'Aujourd’hui, et l’heure maintenant. Les deux prennent un format : '
      '{{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'La date et l’heure ensemble.';
  @override
  String get templateHelpUuidBody =>
      'Un identifiant neuf, différent à chaque occurrence.';
  @override
  String get templateHelpCounterBody =>
      'Un nombre qui compte par nom, conservé entre les redémarrages : '
      'la première note écrit 1, la suivante 2. Le même nom dans une '
      'note écrit le même nombre ; à combiner avec |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Place le curseur ici quand la note est créée ; le marqueur '
      'lui-même n’est pas écrit. Le premier marqueur l’emporte, pas de '
      'filtres, notes neuves seulement — et le clavier s’ouvre même '
      'avec l’auto-focus désactivé.';
  @override
  String get templateHelpDatesTitle => 'Écrire une date';
  @override
  String get templateHelpDatesBody =>
      'Ceux-ci désignent des parties de la date dans un format. Tout le '
      'reste est littéral, et aussi le texte entre guillemets simples. '
      'Les noms de mois et de jour suivent la langue de l’app.';
  @override
  String get templateHelpYear => 'l’année : 2026, 26';
  @override
  String get templateHelpMonth => 'le mois : 03, 3, mars, mars';
  @override
  String get templateHelpDay => 'le jour : 09, 9, lundi, lun.';
  @override
  String get templateHelpTime => 'heures, minutes, secondes';
  @override
  String get templateHelpWeek => 'la semaine ISO et le trimestre : 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtres';
  @override
  String get templateHelpFiltersBody =>
      'Une valeur peut être suivie de filtres, appliqués de gauche à '
      'droite.';
  @override
  String get templateHelpCaseBody =>
      'Majuscules, minuscules, et la première lettre de chaque mot — un '
      'mot que vous avez capitalisé vous-même est laissé tel quel.';
  @override
  String get templateHelpSlugBody =>
      'La forme lien du texte, pour construire un wikilink.';
  @override
  String get templateHelpPadBody =>
      'Supprime les espaces aux extrémités ; remplit de zéros jusqu’à une '
      'largeur ; utilise un repli quand la valeur est vide.';
  @override
  String get templateHelpShiftBody =>
      'Décale une date de jours, semaines, mois ou années — le cours de '
      'la semaine prochaine, le fichier du mois dernier.';
  @override
  String get templateHelpSnapBody =>
      'Aligne une date sur le début ou la fin de sa semaine, de son mois '
      'ou de son année.';
  @override
  String get templateHelpAskTitle => 'Vous demander quelque chose';
  @override
  String get templateHelpAskBody =>
      'Un formulaire apparaît avant que la note soit créée, une case par '
      'question — et une pour le lien retour, quand le modèle en veut '
      'un. La même étiquette deux fois est une seule question, et sa '
      'réponse remplit chaque occurrence — le dossier et le nom du '
      'fichier compris.';
  @override
  String get templateHelpAskFieldBody =>
      'Une case à remplir ; le texte après les deux-points doubles est '
      'celui avec lequel elle part.';
  @override
  String get templateHelpChoiceBody =>
      'Un choix dans une liste, séparé par des virgules.';
  @override
  String get templateHelpWhereTitle => 'Où va la note';
  @override
  String get templateHelpWhereBody =>
      'Ce ne sont pas du texte : ce sont des instructions, et elles '
      'vivent dans un bloc niman: du frontmatter du modèle lui-même. Le '
      'bloc est exécuté puis retiré, il n’apparaît donc jamais dans la '
      'note. Leurs valeurs peuvent contenir des emplacements réservés.';
  @override
  String get templateHelpFolderBody =>
      'Le dossier dans lequel la note est créée, créé s’il n’existe pas. '
      'Sans lui, la note arrive là où vous étiez.';
  @override
  String get templateHelpFilenameBody =>
      'Ce que la note s’appelle. Un modèle qui le déclare n’est pas '
      'interrogé sur le nom.';
  @override
  String get templateHelpAppendBody =>
      'Ajoute à la note si elle existe déjà, au lieu d’en créer une '
      'seconde. C’est ce qui transforme un mois de réunions en un seul '
      'fichier.';
  @override
  String get templateHelpOpenBody =>
      'Ce qui se passe quand la note existe : l’éditeur (la valeur par '
      'défaut), l’aperçu, ou rien — la note est classée et vous restez '
      'là où vous étiez.';
  @override
  String get templateHelpAroundTitle => 'D’où elle vient';
  @override
  String get templateHelpParentBody =>
      'Une note que vous choisissez dans le formulaire, qui propose '
      'celle à l’écran ; écrivez [[{{parent}}]] pour un lien retour.';
  @override
  String get templateHelpFolderValueBody =>
      'Le dossier dans lequel la note a atterri.';
  @override
  String get templateHelpProjectBody =>
      'Le dossier du projet où la note est créée ; vide hors d’un projet.';
  @override
  String get templateHelpClipboardBody =>
      'Ce qui est dans le presse-papiers, et la sélection de l’éditeur '
      'quand la note est partie d’une sélection.';
  @override
  String get templateHelpIncludeTitle => 'Réutiliser un morceau';
  @override
  String get templateHelpIncludeBody =>
      'Colle un autre modèle, pour que dix modèles partagent une seule '
      'checklist. Il est cherché d’abord dans le dossier des modèles, et '
      'le .md peut être omis. Ses propres questions rejoignent le même '
      'formulaire.';
  @override
  String get templateHelpExampleTitle => 'Tout ensemble';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ aucun modèle « $path »';
  @override
  String includeCycle(String path) => '⚠ « $path » s’inclut lui-même';
  @override
  String includeTooDeep(String path) =>
      '⚠ « $path » est imbriqué trop profondément';
  @override
  String get frontmatterTitle => 'Propriétés';
  @override
  String get frontmatterPanelTitle => 'Panneau des propriétés';
  @override
  String get frontmatterPanelSubtitle =>
      'Affiche les propriétés de la note au-dessus. Fermé jusqu’à '
      'son ouverture.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Panneau des propriétés en mode source';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'L’afficher aussi au-dessus du texte source, où le bloc '
      'frontmatter est déjà visible.';

  @override
  String get convertHtmlOnPasteTitle => 'Convertir le HTML au collage';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Le texte copié depuis une page web est collé en Markdown. La '
      'commande « Coller en Markdown » colle alors le texte brut.';
  @override
  String get smartTypographyTitle => 'Typographie intelligente';
  @override
  String get smartTypographySubtitle =>
      'En tapant, les guillemets droits deviennent typographiques '
      'selon la langue de la note, -- un tiret demi-cadratin, --- '
      'un tiret cadratin et ... des points de suspension. Jamais '
      'dans le code, les formules ou les propriétés.';
  @override
  String get frontmatterShowRaw => 'YAML brut';
  @override
  String get frontmatterShowFields => 'Champs';
  @override
  String get frontmatterAddField => 'Ajouter une propriété';
  @override
  String get frontmatterNewField => 'Nouvelle propriété';
  @override
  String get frontmatterEditField => 'Modifier la propriété';
  @override
  String get frontmatterKeyLabel => 'Clé';
  @override
  String get frontmatterValueLabel => 'Valeur';
  @override
  String get frontmatterTypeLabel => 'Type';
  @override
  String get frontmatterListHint => 'Séparez les éléments par des virgules';
  @override
  String get frontmatterRemoveField => 'Supprimer la propriété';
  @override
  String get frontmatterNoFields => 'Aucune propriété';
  @override
  String get frontmatterKeyUnavailable =>
      'Cette propriété existe déjà et ne peut pas être modifiée ici.';
  @override
  String get frontmatterTypeText => 'texte';
  @override
  String get frontmatterTypeNumber => 'nombre';
  @override
  String get frontmatterTypeDate => 'date';
  @override
  String get frontmatterTypeBoolean => 'booléen';
  @override
  String get frontmatterTypeList => 'liste';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter non lu : $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Le frontmatter de « $template » n’a pas été lu, son dossier et son '
      'nom de fichier n’ont donc rien fait : $reason';
  @override
  String get templatePickerTitle => 'Choisir un modèle';
  @override
  String templatePickerEmpty(String folder) =>
      'Aucun modèle pour l’instant. Mettez une note dans $folder/ et elle '
      'devient un modèle.';

  // Tree actions.
  @override
  String get actionPin => 'Épingler';
  @override
  String get actionUnpin => 'Désépingler';
  @override
  String get pinToWidget => 'Épingler dans le widget d’accueil';
  @override
  String get pinnedForWidget =>
      'Épinglé : placez maintenant le widget Note sur l’écran d’accueil';
  @override
  String get pinWidgetUnavailable =>
      'Les widgets de l’écran d’accueil sont disponibles sur Android';

  @override
  String get widgetOffTodo =>
      'Les tâches sont désactivées dans cette bibliothèque';
  @override
  String get widgetOffStudy =>
      'La révision est désactivée dans cette bibliothèque';
  @override
  String get widgetOffWidgets =>
      'Les widgets de l’écran d’accueil sont '
      'désactivés dans cette bibliothèque';
  @override
  String get widgetOpenFeatures => 'Ouvrir les fonctionnalités';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Afficher dans le gestionnaire de fichiers';
  @override
  String get openInDefaultApp => 'Ouvrir avec l’application par défaut';
  @override
  String get newTab => 'Nouvel onglet';
  @override
  String get launcherRecent => 'Notes récentes';
  @override
  String get openNotesTooltip => 'Notes ouvertes';
  @override
  String get closeTabTooltip => 'Fermer';
  @override
  String get openInNewTab => 'Ouvrir dans un nouvel onglet';
  @override
  String get splitRight => 'Diviser à droite';
  @override
  String get splitDown => 'Diviser en bas';
  @override
  String get moveToOtherPane => 'Déplacer dans l’autre volet';
  @override
  String get openBeside => 'Ouvrir à côté';
  @override
  String get actionOpen => 'Ouvrir';
  @override
  String get revealInTree => 'Afficher dans l’arborescence';
  @override
  String get closeAllNotes => 'Tout fermer';
  @override
  String get tabCloseOthers => 'Fermer les autres';
  @override
  String get tabCloseToRight => 'Fermer à droite';
  @override
  String get copyPathAction => 'Copier le chemin';
  @override
  String get copyAsWikilinkAction => 'Copier comme wikilink';
  @override
  String get sidePanelTooltip => 'Afficher ou masquer le panneau latéral';
  @override
  String get historyAllVersions => 'Toutes les versions';
  @override
  String get commandPaletteTitle => 'Palette de commandes';
  @override
  String get goToNoteTitle => 'Aller à la note';
  @override
  String get paletteGroupNote => 'Note';
  @override
  String get paletteGroupEditor => 'Éditeur';
  @override
  String get paletteGroupView => 'Affichage';
  @override
  String get paletteGroupLibrary => 'Bibliothèque';
  @override
  String get paletteGroupGoTo => 'Aller à';
  @override
  String get appMenuTooltip => 'Menu';
  @override
  String get appMenuHelp => 'Aide';
  @override
  String get macMenuWindow => 'Fenêtre';
  @override
  String get paletteGroupJournal => 'Journal';
  @override
  String get journalToday => 'Entrée du jour';
  @override
  String get journalPrevious => 'Entrée précédente';
  @override
  String get journalNext => 'Entrée suivante';
  @override
  String get commandNeedJournalEntry =>
      'Nécessite une entrée du journal ouverte';
  @override
  String journalCreateAsk(String day) =>
      'Pas encore d’entrée pour $day. La créer ?';
  @override
  String journalTemplateMissing(String path) =>
      'Le modèle du journal $path est illisible : l’entrée a été créée sans '
      'lui.';
  @override
  String get journalIntro =>
      'Une note par jour, créée à partir d’un modèle la première fois que '
      'vous ouvrez ce jour. Ces réglages voyagent avec la bibliothèque.';
  @override
  String get journalFolderTitle => 'Dossier du journal';
  @override
  String get journalFolderSubtitle => 'Où vont les entrées';
  @override
  String get journalEntryNameTitle => 'Nom de l’entrée';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM ou M, DD ou D pour la date ; / crée un dossier ; le texte '
      "'entre apostrophes' reste tel quel";
  @override
  String journalEntryNamePreview(String path) => 'Entrée du jour : $path';
  @override
  String get journalEntryNameInvalid =>
      'Il faut YYYY, un mois (MM ou M) et un jour (DD ou D), et rien qu’un '
      'nom de fichier ne puisse contenir';
  @override
  String get journalTemplateTitle => 'Modèle';
  @override
  String get journalTemplateSubtitle =>
      'Ce par quoi commence une nouvelle entrée';
  @override
  String get journalTemplateNone => 'Aucun : un titre avec la date';
  @override
  String get journalDayStartTitle => 'Un nouveau jour commence à';
  @override
  String get journalDayStartSubtitle =>
      'Couche-tard ? À 04:00, la nuit reste sur la veille';
  @override
  String get journalRecent => 'Récentes';
  @override
  String journalStreak(int days) => 'Série en jours : $days';
  @override
  String get journalOnThisDay => 'Ce jour-là';
  @override
  String get journalWeeklyReview => 'Bilan de la semaine';
  @override
  String get journalTasksDone => 'Tâches terminées';
  @override
  String get journalWeekEmpty => 'Rien cette semaine';
  @override
  String get journalNoEntry => 'Aucune entrée pour ce jour';
  @override
  String get journalOpenEntry => 'Ouvrir';
  @override
  String get journalNewEntry => 'Nouvelle entrée du journal';
  @override
  String get journalShowCalendar => 'Afficher le calendrier';
  @override
  String get journalFabToday => 'Entrée du journal d’aujourd’hui';
  @override
  String get journalEvents => 'Événements';
  @override
  String get journalDayEntry => 'Entrée du jour';
  @override
  String get journalDayTasks => 'Tâches du jour';
  @override
  String journalWeek(int week) => 'Semaine $week';
  @override
  String journalDueOn(String day) => 'À faire pour le $day';
  @override
  String get commandsTitle => 'Commandes';
  @override
  String get commandsIntro =>
      'La palette de commandes ne propose que les commandes exécutables là où '
      'vous êtes. Les voici toutes, avec le moment où chacune apparaît.';
  @override
  String get commandsKeysNote =>
      'Rien ne se modifie ici. Les touches sont celles définies dans '
      'Raccourcis clavier et suivent chaque changement fait là-bas.';
  @override
  String get commandsOpenShortcuts =>
      'Modifier les touches dans Raccourcis clavier';
  @override
  String get commandsChangeKeyTooltip => 'Modifier dans Raccourcis clavier';
  @override
  String get commandsSubtitle =>
      'Ce que la palette de commandes peut exécuter, et quand';
  @override
  String get keyboardShortcutsSubtitle =>
      'Modifier les touches de chaque commande';
  @override
  String get commandNeedNone => 'Toujours disponible';
  @override
  String get commandNeedOpenNote => 'Nécessite une note ouverte';
  @override
  String get commandNeedTextNote => 'Nécessite une note texte ouverte';
  @override
  String get commandNeedProseNote => 'Nécessite une note en prose';
  @override
  String get commandNeedWideWindow => 'Fenêtre large uniquement';
  @override
  String get commandNeedDesktop => 'Bureau uniquement';
  @override
  String get commandNeedNotInZen => 'Pas en mode Zen';
  @override
  String get commandNeedZenRoom =>
      'Bureau, avec une note ouverte dans un onglet';
  @override
  String get commandNeedPreview => "Avec l'aperçu activé, sur une note texte";
  @override
  String get commandNeedTwoEditors => 'Avec les deux éditeurs activés';
  @override
  String get searchBoxLabel => 'Chercher ou exécuter';
  @override
  String get searchCloseTooltip => 'Fermer la recherche';
  @override
  String get paletteAll => 'Tout';
  @override
  String get paletteShowAllBeside => 'Afficher tous les résultats à côté';
  @override
  String get paletteShowAll => 'Afficher tous les résultats';
  @override
  String paletteNewNote(String text) => 'Nouvelle note «\u00A0$text\u00A0»';
  @override
  String get paletteFilterFooter => 'tab pour filtrer';
  @override
  String get paletteHint => 'Chercher des notes, des tâches et des commandes';
  @override
  String get paletteNoResults => 'Aucun résultat';
  @override
  String get paletteCommands => 'Commandes';
  @override
  String get paletteNotes => 'Notes';
  @override
  String get paletteFooter =>
      '↑↓ pour naviguer · ↵ pour utiliser · échap pour fermer';
  @override
  String get paletteFooterTouch =>
      'Touchez pour exécuter · l’épingle le garde en haut';
  @override
  String get palettePinned => 'Épinglés';
  @override
  String get palettePin => 'Épingler';
  @override
  String get paletteUnpin => 'Détacher';
  @override
  String get palettePinFooter => 'alt+P pour épingler';
  @override
  String get spellCheckScanning => 'Vérification de la note…';
  @override
  String get spellCheckAgain => 'Vérifier à nouveau';
  @override
  String spellCheckCapped(int count) =>
      'Les $count premiers sont listés : corrigez-en quelques-uns, puis '
      'vérifiez à nouveau pour le reste';
  @override
  String get dropHint =>
      'Déposez des fichiers Markdown pour les ouvrir, ou un dossier pour '
      'l’importer';
  @override
  String get dropNothing =>
      'Le bureau n’a transmis aucun fichier pour ce dépôt.';
  @override
  String get importFolderAction => 'Importer';
  @override
  String get notionImportTitle => 'Importer une exportation Notion';
  @override
  String get notionImportFailed => 'Impossible d’importer l’export Notion';
  @override
  String get icsImportTitle => 'Importer des événements depuis un fichier .ics';
  @override
  String get icsExportTitle => 'Exporter les événements dans un fichier .ics';
  @override
  String icsImported(int count) => 'Événements importés : $count';
  @override
  String icsDuplicates(int count) => 'Déjà dans le calendrier : $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Événements répétés écrits jour par jour : $events, soit $lines '
      'événements';
  @override
  String icsUnsupported(int count) =>
      'Événements répétés gardés le premier jour seulement : $count';
  @override
  String icsSkipped(int count) => 'Ignorés : $count';
  @override
  String get icsImportFailed => "Ce fichier n'a pas pu être importé";
  @override
  String icsExported(int count) => 'Événements exportés : $count';
  @override
  String get icsExportAll => 'Tous les événements';
  @override
  String get icsExportRange => 'Choisir une période…';
  @override
  String get icsExportQuestion => 'Quels événements exporter ?';
  @override
  String dropRejected(String names) =>
      'Seuls les fichiers Markdown, les livres EPUB et les dossiers s’ouvrent '
      'ici : $names';
  @override
  String importFolderTitle(String name) => 'Importer « $name » ?';
  @override
  String importFolderBody(int count) =>
      'Ses fichiers Markdown ($count) sont copiés dans un nouveau dossier de '
      'la bibliothèque. Le dossier déposé reste tel quel.';
  @override
  String importFolderDone(String folder) => 'Importé dans $folder';
  @override
  String importFolderEmpty(String name) => 'Aucun fichier Markdown dans $name';
  @override
  String get importFolderSettingsTitle => 'Importer un dossier';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Ses fichiers Markdown ($notes) sont copiés et ses pages web ($pages) '
      'converties en notes, dans un nouveau dossier de la bibliothèque. Le '
      'dossier d’origine reste tel quel.';
  @override
  String get importFolderTooLarge =>
      'Ce dossier est trop volumineux pour être importé';
  @override
  String get importFolderFailed => 'Le dossier n’a pas pu être importé';
  @override
  String get importFolderReading => 'Lecture du dossier…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importé dans $folder (fichiers ignorés : $count)';
  @override
  String get epubConvertCommand => 'Convertir un EPUB en Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Convertir un EPUB en Markdown';
  @override
  String get epubConvertReading => 'Lecture du livre…';
  @override
  String get convertPerChapter => 'Une note par chapitre';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notes : $notes · dossiers : $folders';
  @override
  String get convertOneNote => 'Une seule note';
  @override
  String get convertOneNoteDetail => 'Le livre entier dans une seule note';
  @override
  String get convertInto => 'Dans';
  @override
  String get convertTargetNote => 'Note Markdown';
  @override
  String get convertStart => 'Convertir';
  @override
  String convertProgress(int done, int total) => 'Écriture $done sur $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Converti dans $made (notes : $notes, images : $pictures)';
  @override
  String get epubConvertProtected =>
      'Ce livre est protégé (DRM) : son texte ne peut pas être converti';
  @override
  String epubConvertNotABook(String name) =>
      '« $name » n’est pas un EPUB lisible';
  @override
  String get epubConvertTooLarge =>
      'Ce livre est trop volumineux pour être converti';
  @override
  String get addBookToLibrary => 'Ajouter à la bibliothèque';
  @override
  String addBookFailed(String name) =>
      'Impossible d’ajouter $name à la bibliothèque';
  @override
  String get convertChapterName => 'Chapitre {n}';
  @override
  String get convertOpening => 'Pages liminaires';
  @override
  String get convertContents => 'Table des matières';
  @override
  String get epubConvertPickTitle => 'Choisir un EPUB à convertir';
  @override
  String get htmlConvertCommand => 'Convertir du HTML en Markdown…';
  @override
  String get htmlConvertSettingsTitle =>
      'Convertir un fichier HTML en Markdown';
  @override
  String get htmlConvertPickTitle => 'Choisir un fichier HTML à convertir';
  @override
  String get htmlConvertReading => 'Lecture de la page…';
  @override
  String htmlConvertMany(int count) => 'Fichiers HTML : $count';
  @override
  String htmlConvertUnreadable(String name) => '« $name » n’a pas pu être lu';
  @override
  String get htmlConvertTooLarge =>
      'Cette page est trop volumineuse pour être convertie';
  @override
  String get htmlConvertCharset =>
      'L’encodage du texte de cette page n’est pas pris en charge';
  @override
  String get htmlDropTitle => 'Que faire du HTML déposé ?';
  @override
  String get htmlDropConvertDetail =>
      'Créer une note de la page, avec ses images';
  @override
  String get htmlDropAttach => 'Joindre';
  @override
  String get htmlDropAttachDetail =>
      'Garder le fichier avec la note ouverte, tel quel';
  @override
  String get htmlDropBoth => 'Joindre et convertir';
  @override
  String get htmlDropBothDetail =>
      'Garder le fichier avec la note ouverte et créer une note de la page';
  @override
  String get htmlDropNeedsNote =>
      'Pour joindre, une note doit être ouverte dans la bibliothèque';
  @override
  String get openFileTitle => 'Ouvrir un fichier';
  @override
  String get outsideFileNote =>
      'Hors de toute bibliothèque : enregistré sur place, non indexé, sans '
      'historique, liens non suivis';
  @override
  String get typewriterOn => 'Activer le mode machine à écrire';
  @override
  String get typewriterOff => 'Désactiver le mode machine à écrire';
  @override
  String get typewriterTitle => 'Mode machine à écrire';
  @override
  String get formatNoteTitle => 'Ranger le Markdown';
  @override
  String get formatNoteDone => 'La note a été rangée.';
  @override
  String get exportTitle => 'Exporter';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Hors de l’application';
  @override
  String get exportDestinationOutsideDetail =>
      'Enregistré où vous voulez, avec la boîte de dialogue du système';
  @override
  String get exportDestinationLibrary => 'Dans la bibliothèque';
  @override
  String get exportDestinationLibraryDetail =>
      'Écrit dans un dossier de cette bibliothèque';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exporter « $name » en $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exporter';
  @override
  String get pdfPaperTitle => 'Papier du PDF';
  @override
  String get pdfPaperSubtitle =>
      'La feuille sur laquelle un export PDF est imprimé, pour toutes les '
      'bibliothèques';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exporté vers $place';
  @override
  String exportFailed(Object error) => 'Échec de l’export : $error';
  @override
  String get exportSelectionName => 'Sélection';
  @override
  String get exportLibraryTitle => 'Exporter la bibliothèque…';
  @override
  String get exportNoteTitle => 'Exporter la note…';
  @override
  String get exportNoteOpenOne => 'Ouvrez une note pour l’exporter';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Livre sans métadonnées';
  @override
  String get exportEpubNoIndex =>
      'Ce dossier n’a pas d’index.md à sa racine. Le livre portera le '
      'nom du dossier et n’aura ni auteur, ni couverture, ni série.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md n’a pas de frontmatter. Le livre portera le nom du '
      'dossier et n’aura ni auteur, ni couverture, ni série.';
  @override
  String get exportAnyway => 'Exporter quand même';
  @override
  String get exportPdfPicture =>
      'Le PDF est une image des pages ; installez un navigateur pour un texte '
      'sélectionnable.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Le moteur PDF a échoué ($reason) : la note a été dessinée '
      'comme une image.';

  @override
  String get exportPdfNoEngineTitle => 'PDF en image';

  @override
  String get exportPdfNoEngine =>
      "Aucun navigateur n'a été trouvé sur cette machine. La note "
      'est dessinée comme une image des pages : le texte ne peut '
      'être ni sélectionné ni recherché, et une note longue prend '
      'plus de temps.';
  @override
  String get lintFixAll => 'Tout corriger';
  @override
  String get lintTooLong =>
      'Cette note est trop longue pour être vérifiée ici.';
  @override
  String get formatNoteAlreadyTidy => 'La note était déjà rangée.';
  @override
  String get lintRulesTitle => 'Règles Markdown';
  @override
  String get lintRulesSubtitle =>
      'Ce que le rangement règle : lignes vides dans les listes, cases de '
      'tâche, espaces après le marqueur et blocs de code.';
  @override
  String get lintRulesReset => 'Rétablir les valeurs par défaut';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Toutes $all' : '$on sur $all';
  @override
  String get lintRuleTightLists => 'Listes compactes';
  @override
  String get lintRuleTaskMarker => 'Cases de tâche';
  @override
  String get lintRuleListSpacing => 'Espacement des listes';
  @override
  String get lintRuleClosingFence => 'Fermeture du bloc de code';
  @override
  String get lintRuleFenceLanguage => 'Langage du bloc de code';
  @override
  String get lintRuleJoinWrappedItems => 'Joindre les éléments de liste coupés';
  @override
  String get lintRuleJoinParagraphLines => 'Joindre les paragraphes coupés';
  @override
  String get lintRuleSplitParagraphLines => 'Séparer les lignes en paragraphes';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Transformer les sauts de ligne forcés en paragraphes';
  @override
  String get tidyOnCloseTitle => 'Ranger le Markdown à la fermeture';
  @override
  String get tidyOnCloseSubtitle =>
      'Quand une note que vous avez modifiée est fermée, son Markdown est '
      'rangé comme avec la commande « Ranger le Markdown ». Les notes de '
      'plus de 4 Mo restent telles quelles.';
  @override
  String get typewriterSubtitle =>
      'Garder la ligne en cours d’écriture au milieu de l’éditeur';
  @override
  String get zenMode => 'Mode zen';
  @override
  String get zoomIn => 'Zoom avant';
  @override
  String get zoomOut => 'Zoom arrière';
  @override
  String get zoomReset => 'Réinitialiser le zoom';
  @override
  String get zenModeEnter => 'Passer en mode zen';
  @override
  String get zenModeLeave => 'Quitter le mode zen';
  @override
  String get keySpace => 'Espace';
  @override
  String get keyEnter => 'Entrée';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Échap';
  @override
  String get keyBackspace => 'Retour arrière';
  @override
  String get keyDelete => 'Suppr';
  @override
  String get keyArrowUp => 'Haut';
  @override
  String get keyArrowDown => 'Bas';
  @override
  String get keyArrowLeft => 'Gauche';
  @override
  String get keyArrowRight => 'Droite';
  @override
  String get keyHome => 'Début';
  @override
  String get keyEnd => 'Fin';
  @override
  String get keyPageUp => 'Page préc.';
  @override
  String get keyPageDown => 'Page suiv.';
  @override
  String get keyInsert => 'Inser';
  @override
  String get shortcutNone => 'Aucun raccourci';
  @override
  String get shortcutRestoreDefaults => 'Rétablir les valeurs par défaut';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Remettre tous les raccourcis comme Niman les livre ?';
  @override
  String get shortcutRevert => 'Revenir à la valeur par défaut';
  @override
  String get shortcutClear => 'Retirer le raccourci';
  @override
  String get shortcutCapturePrompt =>
      'Appuyez sur les touches. Échap et Tab sont capturées aussi : sortez '
      'avec Annuler.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Ajoutez Ctrl, Alt ou Méta : une touche seule sert à écrire.';
  @override
  String get shortcutMove => 'Le déplacer';
  @override
  String get shortcutUseAnyway => 'Utiliser quand même';
  @override
  String get shortcutUndo => 'Annuler la saisie';
  @override
  String get shortcutRedo => 'Rétablir';
  @override
  String shortcutCaptureTitle(String command) => 'Touches pour $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys appartient déjà à $other. Le déplacer ici ? $other n’aura plus '
      'de raccourci.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys est aussi $what dans les champs de texte et l’éditeur. Votre '
      'commande le prendra là aussi.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys est aussi $what dans les champs de texte et l’éditeur. Cette '
      'touche du curseur le prendra là aussi.';
  @override
  String get openFileMissing =>
      'Le fichier de cette note est introuvable sur le disque';
  @override
  String get openFileFailed =>
      'Impossible d’ouvrir cette note en dehors de Niman';
  @override
  String get attachmentUnreadable => 'Impossible d’afficher ce fichier.';
  @override
  String get attachmentMissing => 'Ce fichier est introuvable sur le disque.';
  @override
  String get attachmentOpenFailed =>
      'Impossible d’ouvrir ce fichier en dehors de Niman.';
  @override
  String get pictureEditAction => 'Pivoter et rogner';
  @override
  String get pictureRotateLeft => 'Pivoter à gauche';
  @override
  String get pictureRotateRight => 'Pivoter à droite';
  @override
  String get pictureSaveCopy => 'Enregistrer une copie';
  @override
  String get pictureReplace => "Remplacer l'original";
  @override
  String pictureSaved(String name) => 'Enregistrée sous $name';
  @override
  String get pictureReplaced =>
      "Remplacée. L'ancienne image est dans la corbeille.";
  @override
  String get pictureEditFailed => "L'image n'a pas pu être enregistrée.";
  @override
  String get copyPlaceLink => 'Copier le lien vers cet endroit';
  @override
  String get placeLinkCopied => 'Lien copié';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Dossier des annotations';
  @override
  String get annotationsFolderSubtitle =>
      'Notes qui annotent un PDF ou un livre';
  @override
  String get captureFolderTitle => 'Dossier des captures web';
  @override
  String get captureFolderSubtitle =>
      'Pages web et citations capturées en nouvelles notes';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Dossier d’export';
  @override
  String get exportOpensInSubtitle =>
      'L’endroit où s’ouvre la fenêtre d’enregistrement d’un export';
  @override
  String get exportOpensInSystem => 'Là où le système l’ouvre';
  @override
  String get exportOpensInLibrary => 'Le dossier de cette bibliothèque';
  @override
  String get annotationNoteSuffix => 'Annotation';
  @override
  String get annotateAction => 'Annoter';
  @override
  String get annotationCommentHint => 'Votre commentaire';
  @override
  String get annotationSaved => 'Annotation enregistrée';
  @override
  String get annotationOpenNote => 'Ouvrir la note';
  @override
  String get annotationFailed => "L'annotation n'a pas pu être enregistrée";

  @override
  String get bookmarks => 'Signets';

  @override
  String get bookmark => 'Signet';

  @override
  String get bookmarkAdd => 'Mettre un signet ici';

  @override
  String get bookmarkRemove => 'Retirer le signet';

  @override
  String get bookmarkRemoved => 'Signet retiré';

  @override
  String get bookmarkFailed => 'Le signet n’a pas pu être enregistré';

  @override
  String get bookmarkNeedsLibrary =>
      'Ajoutez-le à la bibliothèque pour garder des signets.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Lire en mode incognito';

  @override
  String get incognitoStop => 'Désactiver le mode incognito';

  @override
  String get incognitoOn =>
      'Incognito : la position de lecture n’est pas enregistrée';

  @override
  String get incognitoTurnOff => 'Désactiver';

  @override
  String get incognitoAsk =>
      'Revenir à la position enregistrée ou continuer à partir d’ici ? En '
      'continuant, cette position sera enregistrée.';

  @override
  String get incognitoGoBack => 'Revenir à la position enregistrée';

  @override
  String get incognitoGoOn => 'Continuer à partir d’ici';

  @override
  String get bookmarksFilter => 'Filtrer les signets';

  @override
  String get bookmarksEmpty =>
      'Aucun signet pour l’instant. Le bouton du signet garde l’endroit que '
      'vous lisez.';

  @override
  String get bookmarkRename => 'Renommer le signet';

  @override
  String get movedToTrash => 'Mis à la corbeille';
  @override
  String get movedMessage => 'Déplacé';
  @override
  String treeMarkedCount(int count) => 'Sélectionnés: $count';
  @override
  String get holidaysTitle => 'Fêtes';
  @override
  String get holidaysShownTitle => 'Décorations de fête';
  @override
  String get holidaysShownSubtitle =>
      'Un dessin sur l’accueil les jours de fête, jamais dans les notes';
  @override
  String get holidaysMotionTitle => 'Animation';
  @override
  String get holidaysMotionSubtitle =>
      'Une fois par jour, moins de trois secondes';
  @override
  String get holidaysDaysTitle => 'Jours';
  @override
  String get holidaysDaysSubtitle =>
      'Au départ ceux de votre langue, à choisir un par un';
  @override
  String holidaysDaysValue(int on, int all) => '$on sur $all';
  @override
  String get holidaysForEveryone => 'Pour tous';
  @override
  String get holidaysForLanguage => 'Pour votre langue';
  @override
  String get holidaysOthers => 'Autres';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nouvel An',
    Holiday.valentine => 'Saint-Valentin',
    Holiday.easter => 'Pâques',
    Holiday.bookDay => 'Journée du livre',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Noël',
    Holiday.epiphany => 'Épiphanie',
    Holiday.lunarNewYear => 'Nouvel An lunaire',
    Holiday.carnival => 'Carnaval',
    Holiday.firstMarch => 'Premier mars (Mărțișor)',
    Holiday.midsummer => 'Solstice d’été',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Saint-Nicolas',
  };
  @override
  String get treeBoxesTitle => 'Cases à cocher toujours visibles';
  @override
  String get treeBoxesSubtitle =>
      'Une case à cocher au bout de chaque ligne de la liste des fichiers la '
      "marque d'un clic ; ouvrir une note conserve les marques. Sur ordinateur "
      'seulement.';
  @override
  String get selectRowAction => 'Sélectionner';
  @override
  String get selectAllInFolderAction =>
      'Sélectionner tous les fichiers du dossier';
  @override
  String get deselectInFolderAction => 'Désélectionner les fichiers du dossier';
  @override
  String get selectionCloseTooltip => 'Tout désélectionner';
  @override
  String get deletedMessage => 'Supprimé';
  @override
  String deleteForeverConfirm(String name) =>
      '$name sera définitivement supprimé';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Supprimer aussi la note associée'
      : 'Supprimer aussi les $count notes associées';

  @override
  String get deleteFileOnly => 'Supprimer uniquement le fichier';
  @override
  String get chooseDestination => 'Choisir la destination';
  @override
  String get libraryRoot => 'Racine de la bibliothèque';
  @override
  String moveTitle(String name) => 'Déplacer $name';
  @override
  String headingLevelLabel(int level) => 'Titre niveau $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Aucune note rapide pour l’instant. Choisissez une note existante '
      'ou créez-en une nouvelle — la note rapide s’ouvre ici.';
  @override
  String get quickNoteChooseAction => 'Choisir une note…';
  @override
  String get quickNoteCreateAction => 'Créer une nouvelle note…';
  @override
  String get quickNoteNewTitle => 'Nouvelle note rapide';
  @override
  String get quickNotePickerTitle => 'Choisir la note rapide';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Nouveau dossier';
  @override
  String get folderPickerEmpty => 'Aucun dossier pour l’instant';
  @override
  String get folderPickerFilter => 'Filtrer les dossiers';
  @override
  String get listFolderTitle => 'Dossier des listes';
  @override
  String get attachmentsFolderTitle => 'Dossier des pièces jointes';

  // Trash (M1).
  @override
  String get trashEmpty => 'La corbeille est vide';
  @override
  String get trashFilterHint => 'Filtrer par nom';
  @override
  String get trashNoMatches => 'Aucun résultat';
  @override
  String get trashEmptyAction => 'Vider la corbeille';
  @override
  String get trashEmptyConfirm =>
      'Cela supprime définitivement tout le contenu du dossier corbeille, '
      'y compris les éléments que Niman n’y a pas mis.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name sera définitivement supprimé (sans restauration)';
  @override
  String get trashDeletePermanently => 'Supprimer définitivement';
  @override
  String get trashActionFailed =>
      'Impossible de restaurer ou de supprimer la note';
  @override
  String get trashEmptyFailed => 'Impossible de vider la corbeille';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Ouvrez un dossier de notes Markdown comme bibliothèque';
  @override
  String get openLibraryExisting => 'Ouvrir une existante';
  @override
  String get openLibraryCreate => 'Créer une nouvelle';
  @override
  String get openLibraryCreateTitle => 'Créer une nouvelle bibliothèque';
  @override
  String get openLibraryFolderName => 'Nom du dossier';
  @override
  String get openLibraryChooseFolder => 'Choisir le dossier de la bibliothèque';
  @override
  String get openLibraryNoneInDocuments =>
      'Aucune bibliothèque ici pour le moment : créez-en une.';
  @override
  String get openLibraryChooseParent =>
      'Choisir le dossier dans lequel la bibliothèque sera créée';
  @override
  String get openLibraryUnsupported =>
      'Ce dossier n’est pas pris en charge. Choisissez un dossier du '
      'stockage de l’appareil.';
  @override
  String get indexingTitle => 'Indexation…';
  @override
  String get indexingPartial =>
      "L'indexation est en cours : les résultats peuvent être incomplets.";
  @override
  String indexingCount(int done, int total) => '$done notes sur $total';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Vos bibliothèques';
  @override
  String get libraryUnreachable => 'Inaccessible';
  @override
  String get libraryOpenedToday => 'Ouverte aujourd’hui';
  @override
  String get libraryOpenedYesterday => 'Ouverte hier';
  @override
  String libraryOpenedDaysAgo(int days) => 'Ouverte il y a $days jours';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Ouverte le $d/$m/${when.year}';
  }

  @override
  String get libraryOpenNow => 'Ouvrir maintenant';
  @override
  String get switchLibraryTitle => 'Changer de bibliothèque';
  @override
  String get libraryForget => 'Oublier';
  @override
  String libraryForgetTitle(String name) => 'Oublier « $name » ?';
  @override
  String get libraryForgetExplained =>
      'Elle quitte cette liste. Le dossier, les notes et les paramètres '
      'de la bibliothèque sont laissés tels quels, et la rouvrir la '
      'ramène.';

  @override
  String get libraryForgetOpenExplained =>
      'Cette bibliothèque est ouverte en ce moment : elle se ferme d’abord, '
      'puis disparaît de la liste. Le dossier, les notes et les réglages de '
      'la bibliothèque qu’il contient restent intacts, et la rouvrir la '
      'fait revenir.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Accorder l’accès aux fichiers';
  @override
  String get storageAccessNeeded =>
      'Sans l’accès à tous les fichiers, Niman ne peut pas lire vos '
      'notes. Accordez-le pour ouvrir une bibliothèque.';
  @override
  String get storageAccessExplained =>
      'Niman lit vos notes comme des fichiers ordinaires, il faut donc '
      'que lui permette Android l’accès à tous les fichiers. Rien n’est '
      'téléversé, et seul le dossier de bibliothèque que vous '
      'choisissez est lu.';
  @override
  String folderAccessDenied(Object error) =>
      'Le système n’a pas donné accès au dossier : $error';
  @override
  String folderPickFailed(Object error) =>
      'Impossible de choisir un dossier : $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Chemin de la bibliothèque';
  @override
  String get reindexTitle => 'Re-indexer maintenant';
  @override
  String get reindexDone => 'Ré-indexation terminée';
  @override
  String get reindexFailed => 'Impossible de relire la bibliothèque';
  @override
  String get closeLibraryTitle => 'Fermer la bibliothèque';
  @override
  String get exportLogTitle => 'Exporter le journal de débogage';
  @override
  String get exportLogSubtitle =>
      'Sauvegarde les événements enregistrés dans un fichier de votre '
      'choix';
  @override
  String get exportLogEmpty => 'Le tampon du journal de débogage est vide';
  @override
  String get quickNoteUnset => 'Pas encore définie';
  @override
  String exportLogDone(Object target) =>
      'Journal de débogage exporté vers $target';
  @override
  String exportLogFailed(Object error) => 'Échec de l’exportation : $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Aucun mot entier « $term » n’a été trouvé';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      '$occurrences occurrence(s) de « $term » remplacée(s) dans $notes '
      'note(s)';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped note(s) ouverte(s) ignorée(s))';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Aucun mot entier exact « $term » '
      '${only == null ? 'trouvé' : 'trouvé dans $only'}';
  @override
  String get replaceScopeWholeLibrary => 'toute la bibliothèque';
  @override
  String replaceScopeNote(String note) => 'dans $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'dans 1 note' : 'dans $count notes';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 note n’a pas pu être écrite)'
      : ' ($count notes n’ont pas pu être écrites)';

  // About (issue #80).
  @override
  String get versionTitle => 'Version';
  @override
  String get changelogTitle => 'Journal des modifications';
  @override
  String get changelogEmpty => 'Aucune entrée du journal disponible';
  @override
  String get changelogProjectsNotice =>
      'Les projets sont en plein développement : leur fonctionnement peut '
      'encore changer dans les prochaines mises à jour.';

  @override
  String changelogWhatsNew(String version) =>
      'Nouveautés de la version $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historique';
  @override
  String get noteMenuTooltip => 'Actions sur la note';
  @override
  String get historyCurrentVersion => 'Version actuelle';
  @override
  String get historyCurrentSubtitle => 'La note telle qu’elle est maintenant';
  @override
  String get historyToday => 'Aujourd’hui';
  @override
  String get historyYesterday => 'Hier';
  @override
  String get historyReasonSession => 'avant modification';
  @override
  String get historyReasonInterval => 'pendant la modification';
  @override
  String get historyReasonRestore => 'avant restauration';
  @override
  String get historyReasonSync => 'avant synchronisation';
  @override
  String get historyReasonReplace => 'avant remplacement';
  @override
  String get historyReasonExternal => 'modifiée hors de Niman';
  @override
  String get historyReasonUnknown => 'récupérée';
  @override
  String get historySyncBase => 'base de synchronisation';
  @override
  String get historyEmpty =>
      'Aucune version pour l’instant. Niman en conserve une quand vous '
      'commencez à modifier la note, puis au plus une toutes les quelques '
      'minutes pendant que vous écrivez.';
  @override
  String historyKept(int kept, int limit) => kept < 2
      ? '$kept version conservée sur $limit'
      : '$kept versions conservées sur $limit';
  @override
  String get historyBaseKept =>
      'La base de synchronisation est conservée au-delà de la limite.';
  @override
  String get historyOff =>
      'L’historique est désactivé pour cette bibliothèque '
      '(Paramètres, Corbeille et chronologie).';
  @override
  String get historyKeepAction => 'Garder cette version…';
  @override
  String get historyKeepTitle => 'Garder cette version sous le nom';
  @override
  String historyKeptDone(String name) => 'Gardée sous le nom "$name"';
  @override
  String get historyReasonKept => 'gardée à la main';
  @override
  String get historyKeptRelease => 'Ne plus garder';
  @override
  String get historyCompareTooltip => 'Comparer deux versions';
  @override
  String get historyCompareAction => 'Comparer';
  @override
  String get historyComparePick => 'Choisissez deux versions à comparer';
  @override
  String get historyCompareVersionsSubtitle =>
      'Ce qui a changé de la version la plus ancienne à la plus récente';
  @override
  String get historyLoadFailed => 'Impossible de lire l’historique';
  @override
  String get historyCompareSubtitle => 'Comparée à la version actuelle';
  @override
  String get historyTabChanges => 'Modifications';
  @override
  String get historyTabVersion => 'Version';
  @override
  String get historyNoChanges => 'Même texte que la version actuelle.';
  @override
  String get historyRestoreAction => 'Restaurer cette version';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Restaurer la version ($when) ?';
  @override
  String get historyRestoreConfirmBody =>
      'Le texte actuel est d’abord conservé dans l’historique : vous '
      'pourrez toujours revenir en arrière.';
  @override
  String get historyRestoreConfirm => 'Restaurer';
  @override
  String historyRestored(String when) => 'Version ($when) restaurée';
  @override
  String get historyRestoreFailed => 'Impossible de restaurer la version';
  @override
  String get actionUndo => 'Annuler';
  @override
  String diffLineRange(int start, int end) => 'Lignes $start–$end';
  @override
  String diffLineSingle(int line) => 'Ligne $line';
  @override
  String diffUnchanged(int count) =>
      count < 2 ? '$count ligne inchangée' : '$count lignes inchangées';
  @override
  String get historyTakeHunk => 'Restaurer ici';
  @override
  String historyRestoreSelectedAction(int count) => count == 1
      ? 'Restaurer 1 modification'
      : 'Restaurer $count modifications';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Les modifications choisies reviennent au texte de cette version. La '
      "note telle qu'elle est maintenant est d'abord conservée comme "
      'version, vous pouvez donc annuler.';
  @override
  String get historyNoteChangedReloaded =>
      'La note a changé pendant que vous étiez ici — la comparaison a été '
      'actualisée.';
  @override
  String get historyVersionsTitle => 'Versions à conserver';
  @override
  String get historyVersionsSubtitle => 'Pour chaque note';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Aucune' : '$count';
  @override
  String get historyIntervalTitle => 'Nouvelle version au plus toutes les';
  @override
  String get historyIntervalSubtitle =>
      'Pendant l’écriture ; commencer à modifier une note en conserve '
      'toujours une';
  @override
  String get historyIntervalOff => 'Aucune version n’est conservée';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcription';
  @override
  String get transcriptionModelTitle => 'Modèle';
  @override
  String get transcriptionModelNone => 'Aucun';
  @override
  String get transcriptionLanguageTitle => 'Langue';
  @override
  String get transcriptionLanguageSubtitle =>
      "La langue parlée dans vos enregistrements. L'indiquer est plus précis "
      'que la détecter.';
  @override
  String transcriptionLanguageApp(String language) =>
      "Comme l'application ($language)";
  @override
  String get transcriptionLanguageDetect => 'Détecter automatiquement';
  @override
  String get transcriptionModelsTitle => 'Modèles de transcription';
  @override
  String transcriptionModelsUsed(String size) => '$size utilisés';
  @override
  String get transcriptionModelsInstalled => 'Téléchargés';
  @override
  String get transcriptionModelsDownloading => 'Téléchargement en cours';
  @override
  String get transcriptionModelsAvailable => 'Disponibles';
  @override
  String get transcriptionModelsFooter =>
      "Les modèles restent dans le stockage de l'application sur cet "
      'appareil. Ils ne sont ni copiés dans la bibliothèque ni synchronisés.';
  @override
  String get transcriptionModelDefault => 'Par défaut';
  @override
  String get transcriptionModelSlow => 'Lent';
  @override
  String get transcriptionModelHintTiny => 'Le plus rapide, le moins précis';
  @override
  String get transcriptionModelHintBase =>
      'Bon équilibre entre vitesse et précision';
  @override
  String get transcriptionModelHintSmall => 'Plus précis, environ 3× plus lent';
  @override
  String get transcriptionModelHintMedium =>
      'Très précis, lent sur un téléphone';
  @override
  String get transcriptionModelHintLarge =>
      'Le plus précis, demande beaucoup de mémoire';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Supprimer le modèle $model ?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Cela libère $size. Vous pourrez retélécharger le modèle plus tard.';
  @override
  String get downloadFailed =>
      'Échec du téléchargement. Vérifiez la connexion et réessayez.';
  @override
  String get actionRetry => 'Réessayer';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Connexion perdue, nouvelle tentative…';
  @override
  String downloadPaused(String progress) => 'En pause à $progress';
  @override
  String get actionResume => 'Reprendre';
  @override
  String get audioTranscribe => 'Transcrire';
  @override
  String get audioTrim => 'Rogner';
  @override
  String get audioTrimWavOnly => 'Seuls les clips WAV peuvent être rognés';
  @override
  String get audioTrimFailed => "Le clip n'a pas pu être rogné.";
  @override
  String get audioTrimReplaced =>
      "Remplacé. L'ancien clip est dans la corbeille.";
  @override
  String get audioTranscriptNote => 'Enregistrer la transcription comme note';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name existe déjà. La remplacer ?';
  @override
  String get audioTranscriptNoteFailed =>
      "La note n'a pas pu être enregistrée.";
  @override
  String get audioTranscribeUnsupported =>
      'Enregistrements WAV uniquement sur cet appareil';
  @override
  String get transcriptionQueued => "En file d'attente";
  @override
  String get transcriptionPreparing => "Préparation de l'audio…";
  @override
  String transcriptionRunning(int percent) => 'Transcription… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Téléchargement de $model · $percent %';
  @override
  String get transcriptionSaved => 'Transcription ajoutée à la description';
  @override
  String get transcriptionNoSpeech =>
      'Aucune parole reconnue dans cet enregistrement';
  @override
  String get transcriptionFailed => 'Échec de la transcription';
  @override
  String get transcriptionPickModelTitle => 'Choisissez un modèle';
  @override
  String get transcriptionPickModelBody =>
      "La transcription se fait sur cet appareil et l'enregistrement n'est "
      "jamais envoyé. Le modèle n'est téléchargé qu'une fois.";
  @override
  String get transcriptionPickModelAction => 'Télécharger et transcrire';
  @override
  String get transcriptionModelRecommended => 'Recommandé';
  @override
  String get transcriptionExistingTitle =>
      'Cet enregistrement a déjà une description';
  @override
  String get transcriptionExistingBody =>
      'La remplacer par la transcription, ou ajouter la transcription en '
      'dessous ?';
  @override
  String get transcriptionAppend => 'Ajouter en dessous';
  @override
  String get transcriptionReplace => 'Remplacer';
  @override
  String get settingsSectionSync => 'Synchronisation';
  @override
  String get syncNotConfigured => 'Non configurée pour cette bibliothèque';
  @override
  String get syncNeverSynced => 'Jamais synchronisée';
  @override
  String syncLastSynced(String when) => 'Synchronisée : $when';
  @override
  String get syncRunning => 'Synchronisation…';
  @override
  String syncScreenSubtitle(String library) => 'Bibliothèque $library';
  @override
  String get syncUrlLabel => 'Adresse du dossier';
  @override
  String get syncUrlRequired => 'Saisissez l’adresse du serveur';
  @override
  String get syncUrlHint =>
      'Le dossier doit exister. Copiez l’adresse telle que le '
      'serveur l’affiche.';
  @override
  String get syncBackendWebdav => 'Serveur WebDAV';
  @override
  String get syncBackendFolder => 'Dossier local';
  @override
  String get syncFolderLabel => 'Dossier';
  @override
  String get syncFolderChoose => 'Choisir un dossier…';
  @override
  String get syncFolderHint =>
      "Un dossier de cet appareil qu'un autre outil garde synchronisé — "
      'Syncthing, Dropbox, OneDrive, Google Drive. La bibliothèque se '
      'synchronise avec lui comme avec un serveur.';
  @override
  String get syncFolderRequired => "Choisissez d'abord un dossier";
  @override
  String get syncHttpWarning =>
      'Connexion non chiffrée : acceptable via un VPN ou sur '
      'votre réseau local.';
  @override
  String get syncUserLabel => 'Utilisateur';
  @override
  String get syncUserHint =>
      'Laissez vide si le serveur ne demande pas d’identifiants.';
  @override
  String get syncPasswordLabel => 'Mot de passe';
  @override
  String get syncPasswordHint =>
      'Conservé dans le trousseau de cet appareil, jamais dans '
      'les fichiers de la bibliothèque.';
  @override
  String get syncPasswordKeepHint =>
      'Laissez vide pour garder le mot de passe enregistré.';
  @override
  String get syncShowPassword => 'Afficher le mot de passe';
  @override
  String get syncHidePassword => 'Masquer le mot de passe';
  @override
  String get syncTestAction => 'Tester la connexion';
  @override
  String get syncTesting => 'Test en cours…';
  @override
  String get syncRetargetWarning =>
      'Avec une autre adresse ou un autre utilisateur, la '
      'prochaine synchronisation repart comme une première '
      'synchronisation.';
  @override
  String get syncTestOk => 'La connexion fonctionne';
  @override
  String get syncModeFull => 'Mode complet';
  @override
  String get syncModeCompatible => 'Mode compatible';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lecture, écriture et suppression';
  @override
  String get syncCapEtags => 'Empreintes des fichiers (ETag)';
  @override
  String get syncCapNoEtags => 'Pas d’empreintes des fichiers (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Je compare taille et date ; en cas de doute, je '
      'retélécharge';
  @override
  String get syncCapGuarded => 'Écritures protégées';
  @override
  String get syncCapUnguarded => 'Écritures non protégées';
  @override
  String get syncCapUnguardedDetail =>
      'Je vérifie le fichier sur le serveur juste avant d’écrire';
  @override
  String get syncCapMove => 'Renommage sans nouvel envoi';
  @override
  String get syncCapNoMove => 'Pas de renommage sur le serveur';
  @override
  String get syncCapNoMoveDetail =>
      'Un renommage devient une suppression et un nouvel envoi';
  @override
  String get syncCompatibleNote =>
      'En mode compatible, la synchronisation fonctionne de la '
      'même façon, avec quelques requêtes de plus.';
  @override
  String get syncTestInvalidUrl => 'Adresse non valide';
  @override
  String get syncTestInvalidUrlHint =>
      'Saisissez une adresse http:// ou https://, sans '
      'utilisateur ni mot de passe dedans.';
  @override
  String get syncTestOffline => 'Serveur injoignable';
  @override
  String get syncTestOfflineHint =>
      'Le VPN est-il actif ? Une adresse 10.x ou 192.168.x ne '
      'fonctionne que depuis le même réseau.';
  @override
  String get syncTestAuth => 'Utilisateur ou mot de passe refusé';
  @override
  String get syncTestAuthHint => 'Vérifiez-les, puis testez à nouveau.';
  @override
  String get syncTestNotFound => 'Le dossier n’existe pas';
  @override
  String get syncTestNotFoundHint =>
      'Créez-le sur le serveur ou corrigez l’adresse.';
  @override
  String get syncTestUnsupported => 'Ce n’est pas un dossier WebDAV';
  @override
  String get syncTestUnsupportedHint =>
      'Le serveur répond, mais pas en WebDAV.';
  @override
  String get syncTestFailed => 'Le test n’a pas abouti';
  @override
  String get syncSaveFailed =>
      'Les réglages n’ont pas été enregistrés : le mot de passe n’a pas pu '
      'être conservé ici.';
  @override
  String get syncTestCertificate => 'Le certificat n’est pas approuvé';
  @override
  String get syncTestCertificateHint =>
      'Le certificat ne peut pas être vérifié. Ne l’approuvez que si son '
      'empreinte correspond à celle affichée par le serveur.';
  @override
  String get syncCertTrustTitle => 'Approuver ce certificat ?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Le certificat de $host ne peut pas être vérifié.\n\nEmpreinte '
      'SHA-256 :\n$fingerprint\n\nNe l’approuvez que si c’est le '
      'certificat attendu. Niman accepte uniquement ce certificat pour '
      'cette destination, et aucun autre.';
  @override
  String get syncCertTrustAction => 'Approuver ce certificat';
  @override
  String get syncCertTrustedTitle => 'Certificat approuvé';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Oublier ce certificat ?';
  @override
  String get syncCertForgetBody =>
      'Cette destination est de nouveau testée contre le magasin de '
      'certificats de l’appareil, et un certificat auto-signé devra être '
      'confirmé une fois de plus. Rien d’autre ne change.';
  @override
  String get syncCertForgetAction => 'Oublier';
  @override
  String get syncNowAction => 'Synchroniser maintenant';
  @override
  String get syncSectionServer => 'Serveur';
  @override
  String get syncServerRow => 'Adresse, utilisateur et mot de passe';
  @override
  String get syncRetestTitle => 'Tester à nouveau le serveur';
  @override
  String syncProbedAgo(String when) => 'Dernier test : $when';
  @override
  String get syncDisconnectTitle => 'Déconnecter cette bibliothèque';
  @override
  String get syncDisconnectSubtitle =>
      'Les fichiers restent ici et sur le serveur';
  @override
  String get syncDisconnectConfirmTitle => 'Déconnecter la synchronisation ?';
  @override
  String get syncDisconnectConfirmBody =>
      'Cette bibliothèque ne se synchronise plus sur cet '
      'appareil. Aucun fichier n’est supprimé, ni ici ni sur le '
      'serveur. Si vous la reconnectez, la première '
      'synchronisation recommence depuis le début.';
  @override
  String get syncDisconnectConfirm => 'Déconnecter';
  @override
  String get syncFirstTitle => 'Première synchronisation';
  @override
  String get syncFirstIntro =>
      'J’ai comparé la bibliothèque avec le dossier sur le '
      'serveur :';
  @override
  String get syncFirstUpload => 'À envoyer';
  @override
  String get syncFirstDownload => 'À télécharger';
  @override
  String get syncFirstBoth => 'Des deux côtés';
  @override
  String get syncFirstBothHint =>
      'Identiques : aucun transfert. Différents : à résoudre';
  @override
  String get syncFirstNoDelete =>
      'La première synchronisation ne supprime rien, ni ici ni '
      'sur le serveur.';
  @override
  String get syncStartAction => 'Démarrer';
  @override
  String syncMassTrashTitle(int count) =>
      'Mettre $count fichiers à la corbeille ?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count des $total fichiers synchronisés manquent sur le '
      'serveur. En général, cela signifie une mauvaise adresse, '
      'un disque du NAS non monté ou un dossier vidé par erreur.';
  @override
  String get syncMassTrashHint =>
      'Si vous les avez vraiment supprimés sur un autre '
      'appareil, confirmez : ici, ils vont à la corbeille.';
  @override
  String get syncMassTrashConfirm => 'Mettre à la corbeille';
  @override
  String syncMassDeleteTitle(int count) =>
      'Supprimer $count fichiers du serveur ?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count des $total fichiers synchronisés manquent ici. Si '
      'vous ne les avez pas supprimés, annulez et vérifiez le '
      'dossier de la bibliothèque.';
  @override
  String get syncMassDeleteConfirm => 'Supprimer du serveur';
  @override
  String get syncStageConnecting => 'Connexion au serveur…';
  @override
  String get syncStageComparing => 'Comparaison avec le serveur…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synchronisation · $done sur $total';
  @override
  String get syncStatusWarnings => 'Synchronisée avec des avertissements';
  @override
  String syncConflictsHeader(int count) =>
      'Modifiés ici et sur le serveur · $count';
  @override
  String get syncConflictHint => 'Aucune des deux versions n’a été touchée';
  @override
  String get syncResolveAction => 'Résoudre';
  @override
  String syncFailuresHeader(int count) => 'Non synchronisés · $count';
  @override
  String get syncFailuresHint => 'Nouvel essai à la prochaine synchronisation';
  @override
  String get syncAbortAuth => 'Mot de passe refusé par le serveur';
  @override
  String get syncAbortMissingPassword => 'Aucun mot de passe enregistré';
  @override
  String get syncAbortOffline => 'Serveur injoignable';
  @override
  String get syncAbortRemoteMissing =>
      'Le dossier sur le serveur n’existe plus';
  @override
  String get syncAbortUnsupported => 'Le serveur ne fonctionne plus en WebDAV';
  @override
  String get syncAbortFailed => 'La synchronisation n’a pas abouti';
  @override
  String get syncAbortNotConfirmed => 'Synchronisation annulée';
  @override
  String get syncAbortNothingTouched =>
      'Aucun fichier n’a été touché. Vos modifications restent '
      'ici jusqu’à la prochaine synchronisation réussie.';
  @override
  String syncLastSuccess(String when) =>
      'Dernière synchronisation réussie : $when';
  @override
  String get syncNoSuccessYet =>
      'Aucune synchronisation réussie pour l’instant';
  @override
  String get syncUpdatePasswordAction => 'Mettre à jour le mot de passe';
  @override
  String get syncRetryAction => 'Réessayer';
  @override
  String get syncOpenSettingsAction => 'Paramètres';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synchronisée · 1 fichier supprimé ailleurs est dans la '
            'corbeille'
      : 'Synchronisée · $count fichiers supprimés ailleurs sont '
            'dans la corbeille';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synchronisée · 1 conflit à résoudre'
      : 'Synchronisée · $count conflits à résoudre';
  @override
  String get syncShowAction => 'Afficher';
  @override
  String get syncConflictTitle => 'Résoudre le conflit';
  @override
  String get syncConflictBinary =>
      'Ce n’est pas un fichier texte : choisissez la copie à '
      'garder.';
  @override
  String get syncConflictKeepNote =>
      'La copie que vous ne gardez pas reste dans l’historique '
      'de la note.';
  @override
  String get syncKeepLocal => 'Garder celle de cet appareil';
  @override
  String get syncKeepRemote => 'Garder celle du serveur';
  @override
  String get syncConflictLoadFailed => 'Impossible de lire les deux versions';
  @override
  String get syncResolveFailed => 'Impossible de résoudre le conflit';
  @override
  String get syncResolved => 'Conflit résolu';
  @override
  String get syncConflictMoved =>
      'Une des versions a changé entre-temps : le conflit a été relu, '
      'choisissez à nouveau.';
  @override
  String get syncSectionWhen => 'Quand synchroniser';
  @override
  String get syncAutoTitle => 'Automatiquement';
  @override
  String get syncAutoSubtitle =>
      'Après les modifications, à l’ouverture et à intervalles';
  @override
  String get syncIntervalTitle => 'Vérifier le serveur toutes les';
  @override
  String get syncIntervalSubtitle => 'Seulement quand l’app est ouverte';
  @override
  String get syncIntervalDialogBody =>
      'Pour voir les modifications faites sur d’autres appareils pendant que '
      'l’app est ouverte. Avec « Jamais », seulement après les modifications '
      'et à l’ouverture.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minute' : '$count minutes';
  @override
  String get syncIntervalNever => 'Jamais';
  @override
  String get syncWifiOnlyTitle => 'Wi-Fi uniquement';
  @override
  String get syncWifiOnlySubtitle =>
      'En données mobiles, synchroniser seulement à la main';
  @override
  String syncPendingChanges(int count) => count == 1
      ? '1 modification en attente'
      : '$count modifications en attente';
  @override
  String syncRetryIn(String wait) => 'nouvel essai dans $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'En attente du Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'En attente d’une connexion';
  @override
  String get syncMobileDataHint =>
      '« Synchroniser maintenant » utilise quand même les données mobiles.';
  @override
  String get syncQueueKeptHint =>
      'Les modifications restent ici, même si vous fermez l’app, et partent '
      'd’elles-mêmes quand le serveur répond.';
  @override
  String get syncAutoPaused => 'Synchronisation automatique en pause';
  @override
  String get syncPausedAuthHint =>
      'Elle reprend quand vous mettez à jour le mot de passe ou synchronisez '
      'à la main.';
  @override
  String get syncPausedServerHint =>
      'Elle reprend quand vous corrigez l’adresse ou synchronisez à la main.';
  @override
  String get syncPausedConfirmHint =>
      '« Synchroniser maintenant » montre ce qui serait supprimé et demande '
      'd’abord.';
  @override
  String get syncNeedsConfirmation => 'En attente de votre confirmation';
  @override
  String get syncMergeIntro =>
      'Les modifications qui ne se chevauchent pas sont déjà fusionnées ; '
      'choisissez quoi garder là où elles se chevauchent.';
  @override
  String get syncMergeClean =>
      'Les deux versions fusionnent d’elles-mêmes : rien ne se chevauche.';
  @override
  String get syncMergeNoBase =>
      'Aucune version commune pour fusionner : c’est à vous de choisir '
      'partout où les deux copies diffèrent.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Chevauchement $index sur $total';
  @override
  String get syncMergeFromLocal => 'De cet appareil';
  @override
  String get syncMergeFromRemote => 'Du serveur';
  @override
  String get syncMergeRemovedLines => 'Lignes supprimées';
  @override
  String get syncMergeAbsentLines => 'Absent de cette copie';
  @override
  String get syncMergeKeepLocal => 'Les miennes';
  @override
  String get syncMergeKeepRemote => 'Du serveur';
  @override
  String get syncMergeKeepBoth => 'Les deux';
  @override
  String get syncMergeSave => 'Enregistrer la fusion';
  @override
  String get syncMergeKeepWhole => 'Ou garder une copie entière';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Passer';
  @override
  String get welcomeNext => 'Suivant';
  @override
  String get welcomeBack => 'Retour';
  @override
  String get welcomeStart => 'Commencer à écrire';
  @override
  String get welcomeClose => 'Fermer';
  @override
  String get welcomeNotesTitle => 'Vos notes sont des fichiers';
  @override
  String get welcomeNotesBody =>
      'Une note est un fichier .md, dans les dossiers que vous '
      'choisissez. Aucun compte, aucun format à nous : elles restent à '
      'vous même sans Niman, et se synchronisent avec votre serveur.';
  @override
  String get welcomeModesTitle => 'Écrivez comme vous voulez';
  @override
  String get welcomeModesBody =>
      "Voyez la note mise en forme pendant que vous l'écrivez, ou "
      'écrivez son Markdown. Avec [[ vous liez une autre note ; formules '
      'et diagrammes se dessinent tout seuls.';
  @override
  String get welcomeKindsTitle => 'Une note peut être autre chose';
  @override
  String get welcomeKindsBody =>
      'Une liste de courses, un tableau, un paquet de cartes, une '
      'présentation. Seule la vue change : le fichier reste une note.';
  @override
  String get welcomeWorkTitle => 'Menez un grand projet';
  @override
  String get welcomeWorkBody =>
      'Un projet réunit un roman, un cours, une thèse ou un logiciel. '
      'Sur un tableau blanc, vous disposez notes et images et les reliez '
      'par des flèches.';
  @override
  String get welcomeReadTitle => 'Lisez et révisez';
  @override
  String get welcomeReadBody =>
      "PDF, livres et BD s'ouvrent là où vous les aviez laissés. Ce que "
      'vous surlignez va dans une note, et peut devenir des cartes à '
      'réviser.';
  @override
  String get welcomeDaysTitle => 'Gardez le fil de vos journées';
  @override
  String get welcomeDaysBody =>
      'Des tâches avec échéances et rappels, une note par jour dans le '
      "journal, les événements au calendrier. L'accueil réunit ce qu'il "
      "vous faut aujourd'hui.";
  @override
  String get welcomeQuestionTitle => 'Avez-vous déjà écrit du Markdown ?';
  @override
  String get welcomeQuestionNote =>
      "Cela règle seulement le démarrage de l'app. Vous pouvez "
      'activer ou désactiver tout éditeur dans Paramètres → '
      'Éditeur, à tout moment.';
  @override
  String get welcomeAnswerNone => 'Jamais';
  @override
  String get welcomeAnswerNoneHint =>
      "L'éditeur direct, et la source Markdown n'est pas proposée "
      "avant que vous l'activiez.";
  @override
  String get welcomeAnswerSome => 'Un peu';
  @override
  String get welcomeAnswerSomeHint =>
      "L'éditeur direct ouvre les notes ; la source Markdown est à "
      'un interrupteur.';
  @override
  String get welcomeAnswerFluent => 'Tout le temps';
  @override
  String get welcomeAnswerFluentHint =>
      "La source Markdown, comme l'app arrive.";
  @override
  String get welcomeTourOffer => "Faites-moi visiter l'app";
  @override
  String get welcomeTourOfferNote =>
      'La visite commence une fois votre première bibliothèque '
      'ouverte, et pointe les vrais contrôles.';
  @override
  String get welcomeDeckCommand => 'Ce que Niman sait faire';
  @override
  String get welcomeTourCommand => 'Faire la visite';
  @override
  String get tourDone => 'Terminé';
  @override
  String get tourOfferTitle => 'Je vous fais visiter ?';
  @override
  String get tourOfferBody =>
      "Quelques étapes dans l'app, en pointant les vrais contrôles. "
      "Vous pouvez arrêter à n'importe quelle étape et reprendre "
      'plus tard depuis la palette de commandes.';
  @override
  String get tourOfferYes => 'Montrez-moi';
  @override
  String get tourOfferNo => 'Pas maintenant';
  @override
  String get tourTreeTitle => 'Votre bibliothèque';
  @override
  String get tourTreeBody =>
      "C'est le dossier que vous avez choisi, dossier par dossier. "
      'Tout ce que vous faites à un fichier hors de Niman apparaît '
      "ici dès qu'il arrive.";
  @override
  String get tourCreateTitle => 'Créer une note';
  @override
  String get tourCreateBody =>
      'Notes, listes, notes vocales, modèles, dossiers et la note rapide '
      'commencent tous ici.';
  @override
  String get tourNoteTitle => 'Une note à la fois';
  @override
  String get tourNoteBody =>
      "La note à l'écran ; celles que vous avez ouvertes restent "
      "dans des onglets au-dessus, et un second volet peut s'ouvrir "
      'à côté sur une fenêtre large.';
  @override
  String get tourModesTitle => "Trois façons d'écrire";
  @override
  String get tourModesBody =>
      "Écrivez la source Markdown, écrivez-la telle qu'elle se lit, "
      'ou lisez-la — cet interrupteur est par note, et le réglage '
      "de la bibliothèque décide ce qui s'ouvre.";
  @override
  String get tourToolbarTitle => "La barre d'outils";
  @override
  String get tourToolbarBody =>
      'Le formatage sur la ligne où vous êtes, et les mêmes actions '
      'au clic droit. Chaque construction que Niman lit est dans '
      "l'aide-mémoire.";
  @override
  String get tourCheatsheetTitle => 'Chaque construction, écrite à côté';
  @override
  String get tourCheatsheetBody =>
      "Ceci est l'aide-mémoire. Chaque exemple peut être copié, et "
      'Insérer le met dans la note que vous avez ouverte.';
  @override
  String get tourCheatsheetOpen => "L'ouvrir";
  @override
  String get tourDockTitle => 'Plan, étiquettes, historique';
  @override
  String get tourDockBody =>
      'Le plan de la note, ses étiquettes et ses versions passées, '
      'à côté. Sur téléphone, le menu de la note ouvre les mêmes '
      'trois.';
  @override
  String get tourLibraryTitle => 'Le menu de la bibliothèque';
  @override
  String get tourLibraryBody =>
      'Votre bibliothèque est nommée en tête de la barre. Son menu ouvre '
      'une autre bibliothèque, montre la synchronisation, importe un '
      'dossier et ferme celle-ci.';
  @override
  String get tourPlacesBody =>
      'Accueil, Notes, Tâches, Journal, Livres, Révision, Projets et '
      "Statistiques, chacun avec son nom. Un clic droit sur l'un d'eux "
      "ouvre son menu : l'afficher à côté de vos notes, ou le masquer de "
      'la barre.';
  @override
  String get tourBarBody =>
      'Les quatre lieux que vous utilisez le plus ; Paramètres → '
      'Navigation les choisit. Les autres sont sous Plus.';
  @override
  String get tourColumnTitle => 'Une colonne pour chaque lieu';
  @override
  String get tourColumnBody =>
      "À côté des notes, chaque lieu a sa propre colonne : l'arborescence "
      'de Notes, les vues de Tâches, le mois du Journal, les étagères de '
      "Livres, les paquets de Révision. Appuyer sur le lieu où l'on est "
      "l'affiche ou la masque.";
  @override
  String get tourSearchBody =>
      'Notes, tâches, commandes et paramètres dans une seule recherche : '
      "tapez pour sauter à l'un d'eux, ou pour l'exécuter.";
  @override
  String get tourCreatePhoneBody =>
      'Le + ouvre la feuille Nouveau : une note, une tâche, un événement, '
      "l'entrée du journal d'aujourd'hui et le reste. Maintenu appuyé, il "
      'fait ce pour quoi le lieu existe.';
  @override
  String get tourMoreBody =>
      'Les lieux que la barre laisse de côté, puis la bibliothèque — '
      'changer, synchronisation, import, corbeille — et les Paramètres.';
  @override
  String get tourNotePhoneBody =>
      "La note à l'écran. Les notes que vous avez ouvertes restent "
      'ouvertes : le nombre dans sa barre ouvre la liste.';
  @override
  String welcomePageOf(int page, int of) => '$page sur $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Cocher les cases imbriquées';
  @override
  String get cascadeChecklistSubtitle =>
      'Cocher une case coche celles qui sont imbriquées dessous. La '
      'décocher les laisse telles quelles.';
  @override
  String get linkPreviewTitle => 'Aperçu des liens';
  @override
  String get linkPreviewSubtitle =>
      'Survolez un lien en lecture, ou maintenez Ctrl (⌘ sur Mac) au-dessus '
      'd’un lien dans l’éditeur, pour voir la note vers laquelle il pointe '
      'dans une petite carte. Sur un écran tactile, appuyez longuement sur '
      'un lien en lecture.';
  @override
  String get linkPreviewOpen => 'Ouvrir';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => "Reconstruire l'index";

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Vouliez-vous dire $fix ?';
  @override
  String get templateHintNoFix =>
      'Aucune correction proposée — le texte reste tel qu’il est écrit.';
  @override
  String get templateHintFixAction => 'Corriger';
  @override
  String get templateHintDismissAction => 'Ignorer';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problème dans ce modèle'
      : '$count problèmes dans ce modèle';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Titres dans $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blocs dans $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Titres dans toute la bibliothèque';
  @override
  String get wikilinkBlocksEverywhere => 'Blocs dans toute la bibliothèque';
  @override
  String wikilinkPlacesIn(String named) => 'Emplacements dans $named';
  @override
  String get wikilinkThisNote => 'cette note';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Aucun titre ne correspond à « $query ».';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Aucun bloc ne correspond à « $query ».';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Aucune note ne correspond à « $query ».';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Aucun fichier ne correspond à « $query ».';
  @override
  String get wikilinkNoHeading => 'cette note n’a aucun titre de ce nom';
  @override
  String get wikilinkNoBlock =>
      'cette note n’a aucun bloc avec cet identifiant';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'aucune note de la bibliothèque n’a un tel titre';
  @override
  String get wikilinkNoBlockAnywhere =>
      'aucune note de la bibliothèque n’a un bloc avec cet identifiant';
  @override
  String get wikilinkNoNote =>
      'rien dans la bibliothèque ne porte ce nom ni cet alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Une page se choisit, elle ne se nomme pas dans une liste : tapez son '
      'numéro.';
  @override
  String get wikilinkFooterMove => 'déplacer';
  @override
  String get wikilinkFooterOr => 'ou';
  @override
  String get wikilinkFooterInsert => 'insérer';
  @override
  String get wikilinkFooterClose => 'fermer';
  @override
  String get suggesterPageHint => 'tapez un nombre';
  @override
  String get suggesterChapterHint => 'nommez un fichier du livre';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'accolades ouvrantes non fermées : rien ne ferme cet emplacement réservé';
  @override
  String get templateProblemEmptyPlaceholder =>
      'emplacement réservé vide : aucun nom entre les accolades';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'emplacement réservé inconnu « $name »';
  @override
  String templateProblemAskNoLabel(String name) =>
      '« $name » n’a pas de libellé : il ne demande rien, et l’emplacement '
      'réservé reste en place';
  @override
  String templateProblemCounterNoName(String name) =>
      '« $name » n’a pas de nom : il ne compte rien, et l’emplacement réservé '
      'reste en place';
  @override
  String templateProblemCursorFilters(String name) =>
      '« $name » n’accepte pas de filtres : le curseur n’est pas placé, et '
      'l’emplacement réservé reste en place';
  @override
  String get templateProblemUnclosedQuote =>
      'guillemet non fermé dans le format de date : tout ce qui suit est lu '
      'comme du texte ordinaire';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'jeton de date inconnu « $token »';
  @override
  String get templateProblemEmptyFilter =>
      'filtre vide : aucun nom après le « | »';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '« $filter » décale une date : seuls $formats acceptent un décalage, et '
      'seulement avant tout autre filtre';
  @override
  String templateProblemNotADateMove(String filter) =>
      '« $filter » n’est pas un décalage de date : un décalage est un nombre '
      'et '
      'une unité, comme « +7d » ou « -1w »';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '« $filter » s’aligne sur $units, pas sur « $unit »';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '« $filter » demande un nombre pour sa largeur, et « $argument » n’en '
      'est '
      'pas un';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtre inconnu « $name »';
  @override
  String get diagramTitle => 'Diagramme';

  @override
  String get fullScreen => 'Plein écran';
  @override
  String get commandInsertDiagram => 'Insérer un diagramme…';

  @override
  String get toolbarDiagram => 'Diagramme';

  @override
  String diagramAllKinds(int count) => 'Les $count types';

  @override
  String get diagramCommonKinds => 'Types courants';

  @override
  String diagramOpensBuilder(String kind) => '$kind, ouvre l’assistant';

  @override
  String diagramInsertsStarter(String kind) => '$kind, insère un modèle';

  @override
  String get diagramKindFlowchart => 'Logigramme';

  @override
  String get diagramHintFlowchart => 'Étapes et choix';

  @override
  String get diagramKindSequence => 'Séquence';

  @override
  String get diagramHintSequence => 'Messages dans l’ordre';

  @override
  String get diagramKindPie => 'Camembert';

  @override
  String get diagramHintPie => 'Parts d’un tout';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Tâches sur des dates';

  @override
  String get diagramKindMindMap => 'Carte mentale';

  @override
  String get diagramHintMindMap => 'Idées autour d’une racine';

  @override
  String get diagramKindTimeline => 'Chronologie';

  @override
  String get diagramHintTimeline => 'Événements dans l’ordre';

  @override
  String get diagramKindClass => 'Classes';

  @override
  String get diagramHintClass => 'Types et relations';

  @override
  String get diagramKindState => 'États';

  @override
  String get diagramHintState => 'États et transitions';

  @override
  String get diagramKindEr => 'Entité-relation';

  @override
  String get diagramHintEr => 'Entités et relations';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Personnes et systèmes';

  @override
  String get diagramKindRequirement => 'Exigences';

  @override
  String get diagramHintRequirement => 'Besoins et réponses';

  @override
  String get diagramKindJourney => 'Parcours utilisateur';

  @override
  String get diagramHintJourney => 'Déroulé d’une tâche';

  @override
  String get diagramKindGitGraph => 'Graphe Git';

  @override
  String get diagramHintGitGraph => 'Branches et commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Cartes en colonnes';

  @override
  String get diagramKindQuadrant => 'Quadrant';

  @override
  String get diagramHintQuadrant => 'Points sur deux axes';

  @override
  String get diagramKindXyChart => 'Graphique XY';

  @override
  String get diagramHintXyChart => 'Barres et lignes';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Flux entre nœuds';

  @override
  String get diagramKindBlock => 'Blocs';

  @override
  String get diagramHintBlock => 'Blocs sur une grille';

  @override
  String get diagramKindPacket => 'Paquet';

  @override
  String get diagramHintPacket => 'Champs par leurs bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Courbes sur des axes';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Un arbre en surfaces';

  @override
  String get diagramKindArchitecture => 'Architecture';

  @override
  String get diagramHintArchitecture => 'Services et liens';

  @override
  String get commandExpandSelection => 'Étendre la sélection';

  @override
  String get commandShrinkSelection => 'Réduire la sélection';

  @override
  String get commandGoToHeading => 'Aller au titre';

  @override
  String get commandGoToLine => 'Aller à la ligne';

  @override
  String get commandNextHeading => 'Titre suivant';

  @override
  String get commandPreviousHeading => 'Titre précédent';

  @override
  String get commandToggleFold => 'Basculer le pliage';

  @override
  String get commandFoldAll => 'Tout replier';

  @override
  String get commandUnfoldAll => 'Tout déplier';

  @override
  String goToLineHint(int line, int lines) =>
      'Ligne $line sur $lines. Saisissez un numéro de ligne, ou ligne:colonne.';

  @override
  String get commandInsertTemplate => 'Insérer un modèle';
  @override
  String get commandInsertColumns => 'Insérer des colonnes';

  @override
  String get commandInsertEisenhower => 'Insérer une matrice d’Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matrice d’Eisenhower';

  @override
  String get commandInsertMindMap => 'Insérer une carte mentale';

  @override
  String get commandConvertListToMindMap =>
      'Convertir la liste en carte mentale';
  @override
  String get commandMoveLineUp => 'Déplacer la ligne vers le haut';
  @override
  String get commandMoveLineDown => 'Déplacer la ligne vers le bas';
  @override
  String get commandDuplicateLineUp => 'Dupliquer la ligne vers le haut';
  @override
  String get commandDuplicateLineDown => 'Dupliquer la ligne vers le bas';
  @override
  String get commandDeleteLine => 'Supprimer la ligne';
  @override
  String get commandInsertLineBelow => 'Insérer une ligne dessous';
  @override
  String get commandInsertLineAbove => 'Insérer une ligne dessus';
  @override
  String get commandSelectLine => 'Sélectionner la ligne';

  @override
  String get commandFormatTable => 'Mettre en forme le tableau';
  @override
  String get commandGoToMatchingBracket =>
      'Aller à la parenthèse correspondante';
  @override
  String get commandToggleComment => 'Basculer le commentaire';
  @override
  String get commandJoinLines => 'Joindre les lignes';
  @override
  String get commandUpperCase => 'Convertir en majuscules';
  @override
  String get commandLowerCase => 'Convertir en minuscules';
  @override
  String get commandTitleCase => 'Convertir en casse de titre';
  @override
  String get commandSortLinesAscending =>
      'Trier les lignes par ordre croissant';
  @override
  String get commandSortLinesDescending =>
      'Trier les lignes par ordre décroissant';
  @override
  String get toolMindMapSubtitle =>
      'Remplace la liste au curseur par une carte mentale';

  @override
  String get toolMindMapNeedsList => "Le curseur n'est pas dans une liste";

  @override
  String get toolEisenhowerSubtitle =>
      'Une grille de tâches urgentes et importantes';

  @override
  String get eisenhowerUrgent => 'Urgent';

  @override
  String get eisenhowerNotUrgent => 'Pas urgent';

  @override
  String get eisenhowerImportant => 'Important';

  @override
  String get eisenhowerNotImportant => 'Pas important';

  @override
  String get toolNeedsEditor => 'La note n’est pas ouverte dans l’éditeur';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Reconnaissance de texte';

  @override
  String get ocrIntro =>
      'Lit le texte des PDF numérisés et des images dans une note '
      'placée à côté. Tout se fait sur cet appareil : le moteur et '
      'chaque langue sont téléchargés une seule fois, au premier '
      'besoin.';

  @override
  String get ocrEngineTitle => 'Moteur';

  @override
  String get ocrEngineSystem => 'Bibliothèque du système';

  @override
  String get ocrEngineBundled => "Inclus dans l'app";

  @override
  String get ocrEngineUnavailable => 'Aucun moteur pour cet appareil';

  @override
  String get ocrEngineDeleteTitle => 'Supprimer le moteur ?';

  @override
  String get ocrQualityTitle => 'Qualité';

  @override
  String get ocrQualityFast => 'Rapide';

  @override
  String get ocrQualityBest => 'Meilleure';

  @override
  String get ocrQualityHint =>
      'Rapide : 1–4 Mo par langue, vive sur tout appareil. '
      'Meilleure : 10–15 Mo par langue, plus fiable sur les '
      'numérisations difficiles, deux à trois fois plus lente. '
      'Chaque qualité a ses propres langues.';

  @override
  String get ocrLanguageTitle => 'Langue par défaut';

  @override
  String get ocrAlsoTitle => 'Deuxième langue';

  @override
  String get ocrAlsoSubtitle => 'Pour les pages qui mêlent deux langues';

  @override
  String get ocrAlsoNone => 'Aucune';

  @override
  String ocrOnDevice(String size) => 'Sur cet appareil · $size';

  @override
  String get ocrOtherLanguages => 'Autres langues';

  @override
  String ocrSearchLanguages(int count) => 'Rechercher parmi $count langues';

  @override
  String get ocrLanguageDefault => 'Par défaut';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Supprimer $language ?';

  @override
  String ocrDeleteBody(String size) =>
      'Cela libère $size. Le fichier sera de nouveau téléchargé '
      'quand la reconnaissance de texte en aura besoin.';

  @override
  String get ocrRecognizeAction => 'Reconnaître le texte';

  @override
  String get ocrPagesTitle => 'Pages';

  @override
  String ocrPagesAll(int count) => 'Toutes les $count';

  @override
  String ocrPagesThis(int page) => 'Cette page ($page)';

  @override
  String get ocrPagesFrom => 'De';

  @override
  String get ocrPagesTo => 'à';

  @override
  String get ocrSavedAs => 'Enregistré sous';

  @override
  String get ocrSavedAsHint =>
      'Une note à côté du fichier, une section par page. La '
      'recherche la trouve comme toute note.';

  @override
  String get ocrPdfHasText =>
      'Ce PDF contient déjà du texte, il n’a peut-être pas besoin d’être '
      'reconnu.';

  @override
  String ocrNeedsDownload(String size) => "D'abord, un téléchargement de $size";

  @override
  String get ocrNeedsDownloadHint =>
      'Une seule fois : ensuite, tout fonctionne hors ligne.';

  @override
  String get ocrDownloadAndRecognize => 'Télécharger et reconnaître';

  @override
  String ocrRecognizing(int page, int total) =>
      'Reconnaissance p. $page sur $total';

  @override
  String get ocrPreparing =>
      "Téléchargement de ce qu'il faut à la reconnaissance…";

  @override
  String ocrRecognized(int words) => 'Texte reconnu · $words mots';

  @override
  String get ocrOpenText => 'Ouvrir le texte';

  @override
  String get ocrFailed => 'La reconnaissance du texte a échoué';

  @override
  String get commandNeedOcrFile => "Il faut un PDF ou une image à l'écran";

  @override
  String get ocrTextTitle => 'Texte';

  @override
  String get ocrScanTitle => 'Scan';

  @override
  String get ocrOpenAsNote => 'Ouvrir comme note';

  @override
  String get ocrShowText => 'Afficher le texte';

  @override
  String get ocrHideText => 'Masquer le texte';

  @override
  String get ocrCopyText => 'Copier';
  @override
  String get ocrAreaTitle => 'Texte reconnu';
  @override
  String get ocrAreaAction => "Texte d'une zone";
  @override
  String get ocrAreaNothing => 'Aucun texte trouvé.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page : $lines lignes ont perdu leur place sur le scan. '
      'Les annotations y portent sur toute la page.';

  @override
  String ocrRecognizeAgain(int page) => 'Reconnaître à nouveau la p. $page';

  @override
  String get captureWebPage => 'Capturer une page web';

  @override
  String get capturePageField => 'Page';

  @override
  String get captureFromClipboard => 'Pris dans le presse-papiers.';

  @override
  String get captureInvalidUrl =>
      'Une adresse web commence par http:// ou https://.';

  @override
  String get captureRead => 'Lire';

  @override
  String get captureDownloading => 'Téléchargement…';

  @override
  String captureDownloaded(String size) => 'Téléchargée · $size';

  @override
  String captureFewWords(int words) => 'Seulement $words mots trouvés';

  @override
  String get captureRunningBrowser =>
      'Exécution de la page dans un navigateur…';

  @override
  String get captureBrowserPrivacy =>
      'Le navigateur tourne en arrière-plan, avec un profil à lui, supprimé '
      'ensuite : votre navigateur et ses connexions ne sont pas touchés.';

  @override
  String get captureReadInBrowser =>
      'Lue après avoir exécuté la page dans un navigateur';

  @override
  String get captureNoArticle =>
      'Aucun article trouvé : la note garde le titre, la description et le '
      'lien.';

  @override
  String get captureTitleField => 'Titre';

  @override
  String get captureFolderField => 'Dossier';

  @override
  String get captureAddTag => 'Ajouter une étiquette';

  @override
  String get capturePreview => 'Aperçu';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words mots · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Télécharger les $count images dans $folder/';

  @override
  String get captureRemoved => 'Retiré';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts et $styles styles';

  @override
  String get captureRemovedMenu => 'Le menu de navigation';

  @override
  String get captureRemovedBanner => 'Un bandeau de cookies';

  @override
  String captureRemovedAround(int words) => 'Le reste de la page · $words mots';

  @override
  String get captureSaveNote => 'Enregistrer la note';

  @override
  String get captureSaving => 'Enregistrement…';

  @override
  String captureUnreadableNotice(String url) =>
      "Niman n'a pas pu lire cette page : elle n'affiche son texte qu'après "
      "une connexion ou un script qui n'a pas pu être exécuté. [Ouvrez le "
      'lien](<$url>) pour la lire.';

  @override
  String get captureFailScheme =>
      'Seules les pages http et https peuvent être capturées.';

  @override
  String get captureFailRedirects => 'La page redirige trop de fois.';

  @override
  String get captureFailTimeout => "La page n'a pas répondu à temps.";

  @override
  String get captureFailTooLarge => 'La page dépasse 10 Mo.';

  @override
  String get captureFailNotHtml =>
      "Ce n'est pas une page web : un fichier, un PDF ou une image.";

  @override
  String captureFailStatus(String code) =>
      'Le site a répondu par une erreur ($code).';

  @override
  String get captureFailNetwork =>
      'La page est injoignable : vérifiez la connexion.';

  @override
  String get captureDropHint => 'Déposez pour capturer cette page';

  @override
  String get captureDropDetail => "La boîte de capture s'ouvre avec elle.";

  @override
  String get captureSaveToNiman => 'Enregistrer dans Niman';

  @override
  String get captureBackgroundHint =>
      'Vous revenez au navigateur ; une notification vous dira quand la note '
      'sera prête.';

  @override
  String get captureAppendToNote => 'Ajouter à une note';

  @override
  String get captureAppend => 'Ajouter';

  @override
  String captureReadingHost(String host) => 'Lecture de $host…';

  @override
  String captureSavedTitle(String title) => 'Enregistré : $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words mots · $images images';

  @override
  String get captureSavedUnreadable => "Enregistré sans l'article";

  @override
  String captureUnreadableBody(String host) =>
      "$host n'a pas pu être lu : titre, description et lien conservés";

  @override
  String captureQuoteAdded(String note) => 'Citation ajoutée à $note';

  @override
  String captureQuoteFrom(String title) => 'de « $title »';

  @override
  String captureFailedTitle(String host) => 'Impossible de capturer $host';

  @override
  String get captureShowFolder => 'Afficher le dossier';

  @override
  String get captureOpen => 'Ouvrir';

  @override
  String get captureQuote => 'Citation';

  @override
  String captureNewNoteIn(String folder) => 'Nouvelle note dans $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Télécharger les images dans $folder/';

  @override
  String get highlightAction => 'Surligner';

  @override
  String get highlightMark => 'Surlignage';
  @override
  String get gatherHighlightsAction => 'Rassembler les surlignages';
  @override
  String get gatherHighlightsEmpty => "Rien n'est encore surligné ni annoté.";
  @override
  String get gatherHighlightsKeep => "Garder dans la note d'annotations";
  @override
  String get gatherHighlightsKept => "Gardé dans la note d'annotations.";
  @override
  String get gatherHighlightsHeading => 'Surlignages';

  @override
  String get highlightRemove => 'Retirer le surlignage';

  @override
  String get highlightFailed => "Le surlignage n'a pas pu être enregistré";

  @override
  String get highlightYellow => 'Jaune';

  @override
  String get highlightGreen => 'Vert';

  @override
  String get highlightBlue => 'Bleu';

  @override
  String get highlightPink => 'Rose';

  @override
  String get selectionListen => 'Écouter';

  @override
  String get highlightInYellow => 'Surligner en jaune';

  @override
  String get highlightInGreen => 'Surligner en vert';

  @override
  String get highlightInBlue => 'Surligner en bleu';

  @override
  String get highlightInPink => 'Surligner en rose';

  @override
  String get otherApps => 'Autres applis';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Traducteurs, assistants, recherche : 1 appli'
      : 'Traducteurs, assistants, recherche : $count applis';

  @override
  String get otherAppsPinned => 'Épinglées';

  @override
  String get otherAppsAll => 'Toutes';

  @override
  String get otherAppsPinHint =>
      'L’épingle place une appli sur la première feuille, au-dessus de « '
      'Autres applis ».';

  @override
  String otherAppsFailed(String app) => '$app n’a pas pu recevoir le texte';

  @override
  String get otherAppsBack => 'Retour à Plus';

  @override
  String get highlightCopy => 'Copier';

  @override
  String get pasteAsMarkdown => 'Coller en Markdown';

  @override
  String get pastedAsTable => 'Collé sous forme de tableau';

  @override
  String get pastedAsLink => 'Collé sous forme de lien';

  @override
  String get pasteAsText => 'Coller comme texte';

  @override
  String attachFailed(String name) => 'Impossible de joindre $name';

  @override
  String get pastedAsMarkdown => 'Collé en Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Collé en Markdown · avec le lien vers $host';

  @override
  String get settingsAreaNavigation => 'Navigation';

  @override
  String get navigationIntro =>
      'Faites glisser un lieu là où vous le voulez ; un lieu masqué reste '
      'dans la palette de commandes. Sur un ordinateur, la colonne de gauche '
      'les affiche tous sauf les masqués, dans cet ordre.';

  @override
  String get navigationScopeLibrary => 'Cette bibliothèque';

  @override
  String get navigationScopeDevice => 'Seulement sur cet appareil';

  @override
  String get tabMore => 'Plus';
  @override
  String get navigationPhoneBar => 'Barre du téléphone';
  @override
  String get navigationSectionBar => 'Dans la barre';
  @override
  String get navigationSectionMore => 'Sous « Plus »';
  @override
  String get navigationSectionHidden => 'Masqués';
  @override
  String get navigationNothingHidden => 'Rien n’est masqué';
  @override
  String get navigationMoveToBar => 'Déplacer dans la barre';
  @override
  String get navigationMoveUnderMore => 'Déplacer sous « Plus »';
  @override
  String get navigationBarFull =>
      'La barre contient quatre lieux : retirez-en un d’abord';
  @override
  String get navigationLastInBar => 'Un lieu reste toujours dans la barre';
  @override
  String navigationNotInBar(String place) =>
      '$place ne peut pas être dans la barre';
  @override
  String backToPlace(String place) => 'retour à $place';
  @override
  String get morePlaces => 'Lieux';
  @override
  String get moreImportConvert => 'Importer et convertir';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflit' : '$count conflits';
  @override
  String get navigationAlwaysShown => 'Toujours affiché';
  @override
  String get featuresTitle => 'Fonctions';
  @override
  String get featureOffInFeatures => 'Désactivé dans Fonctions';
  @override
  String get featureOffInLibrary => 'Désactivé dans cette bibliothèque';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Désactivé dans cette bibliothèque : $feature';
  @override
  String get featureNameSearch => 'Recherche';
  @override
  String get featureNameQuickNote => 'Note rapide';
  @override
  String get featureNameTemplates => 'Modèles';
  @override
  String get featureNameCapture => 'Capture web';
  @override
  String get featureNameTodo => 'Tâches et rappels';
  @override
  String get featureNameJournal => 'Journal';
  @override
  String get featureNameCalendar => 'Calendrier';
  @override
  String get featureNameLists => 'Listes';
  @override
  String get featureNameShopping => 'Listes de courses';
  @override
  String get featureNameAudio => 'Notes vocales';
  @override
  String get featureNameTranscription => 'Transcription';
  @override
  String get featureNameSlides => 'Présentations';
  @override
  String get featureNameFlashcards => 'Cartes mémoire et révision';
  @override
  String get featureNameReaders => 'Lecteurs PDF, EPUB et BD';
  @override
  String get featureNameAnnotations => 'Annotations';
  @override
  String get featureNameOcr => 'Reconnaissance de texte';
  @override
  String get featureNameHome => 'Accueil';
  @override
  String get featureNameWidgets => 'Widgets de l’écran d’accueil';
  @override
  String get featuresDescription =>
      'Ce que cette bibliothèque utilise. Désactiver ne supprime rien de vos '
      'fichiers.';
  @override
  String get featuresPresetLabel => 'Préréglage';
  @override
  String get featurePresetEverything => 'Tout';
  @override
  String get featurePresetWriting => 'Écriture';
  @override
  String get featurePresetNotesOnly => 'Notes seules';
  @override
  String get featurePresetTasks => 'Tâches et journal';
  @override
  String get featurePresetCustom => 'Personnalisé';
  @override
  String get featurePresetEverythingHint => 'toute l’application';
  @override
  String get featurePresetWritingHint => 'notes, recherche, modèles, lecteurs';
  @override
  String get featurePresetNotesOnlyHint => 'notes, recherche, liens';
  @override
  String get featurePresetTasksHint => 'tâches, journal, calendrier, Accueil';
  @override
  String get featuresSectionFinding => 'Chercher et écrire';
  @override
  String get featuresSectionPlanning => 'Organisation';
  @override
  String get featuresSectionKinds => 'Types de notes';
  @override
  String get featuresSectionReading => 'Lecture';
  @override
  String get featuresSectionAround => 'Autour de l’application';
  @override
  String featureNeeds(String feature) => 'Nécessite $feature';
  @override
  String get featureAboutSearch => 'Trouve des mots dans toutes vos notes';
  @override
  String get featureAboutQuickNote => 'Une note toujours sous la main';
  @override
  String get featureAboutTemplates =>
      'De nouvelles notes déjà remplies au départ';
  @override
  String get featureAboutCapture =>
      'Enregistre des pages web et des citations comme notes';
  @override
  String get featureAboutTodo =>
      'Les choses à faire dans todo.txt, avec des rappels';
  @override
  String get featureAboutJournal => 'Une note par jour';
  @override
  String get featureAboutCalendar =>
      'Les événements dans calendar.txt, avec des rappels';
  @override
  String get featureAboutLists => 'Des notes avec des éléments à cocher';
  @override
  String get featureAboutShopping => 'Ce qu’il faut acheter, et combien';
  @override
  String get featureAboutAudio => 'Des enregistrements vocaux dans une note';
  @override
  String get featureAboutTranscription =>
      'Transforme les enregistrements vocaux en texte';
  @override
  String get featureAboutSlides => 'Des notes affichées comme une présentation';
  @override
  String get featureAboutFlashcards =>
      'Des cartes question-réponse, pour apprendre par cœur';
  @override
  String get featureAboutKanban =>
      'Des cartes qui passent d’une colonne à l’autre au fil du travail';
  @override
  String get featureAboutReaders =>
      'Ouvre les PDF, les livres et les BD dans Niman';
  @override
  String get featureAboutAnnotations =>
      'Surlignages et commentaires sur ce que vous lisez';
  @override
  String get featureAboutCatalogs =>
      'Trouve et télécharge des livres depuis des catalogues en ligne';
  @override
  String get featureAboutOcr => 'Lit le texte des images et des numérisations';
  @override
  String get featureAboutHome =>
      'Une page de départ avec les tuiles que vous choisissez';
  @override
  String get featureAboutWidgets =>
      'Vos tâches et vos notes sur l’écran d’accueil du téléphone';
  @override
  String get featureOffSearch =>
      'Désactivé : ni écran ni commandes de recherche';
  @override
  String get featureOffQuickNote =>
      'Désactivé : le texte partagé va dans Importer';
  @override
  String get featureOffTemplates =>
      'Désactivé : les nouvelles notes et entrées du journal démarrent avec '
      'leur contenu par défaut';
  @override
  String get featureOffCapture =>
      'Désactivé : pas de capture de page ; les liens restent de simples liens';
  @override
  String get featureOffTodo =>
      'Désactivé : todo.txt reste un fichier ordinaire ; pas de rappels';
  @override
  String get featureOffJournal =>
      'Désactivé : les entrées restent des notes ordinaires';
  @override
  String get featureOffCalendar =>
      'Désactivé : calendar.txt reste un fichier ordinaire ; pas de rappels '
      'd’événements';
  @override
  String get featureOffKind =>
      'Désactivé : elles s’ouvrent comme des notes ordinaires';
  @override
  String get featureOffTranscription =>
      'Désactivé : pas d’action de transcription ; les notes audio '
      's’enregistrent et se lisent toujours';
  @override
  String get featureOffReaders =>
      'Désactivé : ils s’ouvrent dans l’application du système';
  @override
  String get featureOffAnnotations =>
      'Désactivé : ni surlignages ni marques ; les notes déjà créées restent';
  @override
  String get featureOffOcr =>
      'Désactivé : pas de numérisation ; le texte déjà lu reste';
  @override
  String get featureOffHome => 'Désactivé : ni écran ni tuiles Accueil';
  @override
  String get featureOffWidgets =>
      'Désactivé : les widgets indiquent que la fonction est désactivée';
  @override
  String get featuresIntroTitle =>
      'Choisissez ce que cette bibliothèque utilise';
  @override
  String get featuresIntroBody =>
      'Niman vous laisse désormais choisir ce que cette bibliothèque utilise. '
      'Tout est activé ; désactivez ce dont vous n’avez pas besoin. Vous '
      'pourrez le modifier plus tard dans Paramètres → Fonctions.';
  @override
  String get featuresIntroDone => 'Terminé';
  @override
  String get featuresCreatedTitle => 'À quoi sert cette bibliothèque ?';
  @override
  String get featuresCreatedBody =>
      'Choisissez un point de départ. Il règle seulement les interrupteurs '
      'ci-dessous ; vous pouvez les modifier un par un, maintenant ou plus '
      'tard dans Paramètres → Fonctions.';
  @override
  String get featuresShowIntroTitle => 'Afficher de nouveau cette introduction';
  @override
  String get featuresShowIntroBody =>
      'La carte qui explique cet écran. Elle ne modifie aucun interrupteur.';
  @override
  String get featuresShowIntroAction => 'Afficher';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 rappel annulé' : '$count rappels annulés';
  @override
  String get navigationStart => 'S’ouvre sur';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden est masqué : l’app s’ouvre sur $start.';

  @override
  String get newSlidesTitle => 'Nouvelle présentation';

  @override
  String get newSlidesDefault => 'Ma présentation';

  @override
  String get showSlidesTooltip => 'Afficher les diapositives';

  @override
  String get slidesPresent => 'Présenter';

  @override
  String get slidesPresenterView => 'Mode présentateur';

  @override
  String get slidesMarkdownPreview => 'Aperçu Markdown';

  @override
  String get slidesExportPdf => 'Exporter les diapositives en PDF';

  @override
  String get slidesSpeakerNotes => "Notes de l'orateur";

  @override
  String get slidesOverview => "Vue d'ensemble";

  @override
  String get slidesNotes => 'Notes';

  @override
  String get slidesExit => 'Quitter';

  @override
  String get slidesPrevious => 'Précédente';

  @override
  String get slidesNext => 'Suivante';

  @override
  String get slidesNow => 'Maintenant';

  @override
  String get slidesElapsed => 'Écoulé';

  @override
  String get slidesSlideOnly => 'Diapositive seule';

  @override
  String get slidesPause => 'Pause';

  @override
  String get slidesRestart => 'Recommencer';

  @override
  String get slidesSwipeToExit => 'Glisser vers le bas pour quitter';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Nécessite une présentation ouverte';

  @override
  String get slidesTemplateSecond => 'Deuxième diapositive';

  @override
  String get slidesTemplatePoint => 'Un point';

  @override
  String get slidesTemplateNote =>
      "ce qu'il faut dire ici — vous seul le voyez.";

  @override
  String get tabHome => 'Accueil';

  @override
  String get homeTileActions => 'Actions';

  @override
  String get homeTileJournalToday => 'Journal du jour';

  @override
  String get homeTileTasksDue => 'Tâches à faire';

  @override
  String get homeTileRecent => 'Modifiées récemment';
  @override
  String get homeTileContinueReading => 'Reprendre la lecture';

  @override
  String get homeTilePinned => 'Épinglées';

  @override
  String get homeTileJournalCalendar => 'Calendrier du journal';

  @override
  String get homeTileTopTags => 'Étiquettes principales';

  @override
  String get homeTileRandomNote => 'Note au hasard';

  @override
  String get homeTileSearch => 'Recherche enregistrée';

  @override
  String get homeJournalEmpty => "Rien d'écrit aujourd'hui pour l'instant.";

  @override
  String get homeJournalWrite => "Écrire l'entrée du jour";

  @override
  String get homeTasksEmpty => 'Aucune tâche ouverte.';
  @override
  String get homeTileEventsToday => 'Événements du jour';
  @override
  String get homeEventsEmpty => "Aucun événement aujourd'hui";

  @override
  String get homeNotesEmpty => "Aucune note pour l'instant.";
  @override
  String get homeReadingEmpty => 'Aucun livre, bande dessinée ou PDF commencé.';

  @override
  String get homePinnedEmpty => "Épinglez une note et elle s'affichera ici.";

  @override
  String get homeTagsEmpty => "Aucune étiquette pour l'instant.";

  @override
  String get homeSearchEmpty => 'Aucun résultat.';

  @override
  String get homeSearchNoQuery => "Aucune requête pour l'instant.";

  @override
  String get homeRandomAnother => 'Une autre';

  @override
  String get homeEdit => "Modifier l'accueil";

  @override
  String get homeEditDone => 'Terminé';

  @override
  String get homeReset => 'Réinitialiser';

  @override
  String get homeResetTitle => "Réinitialiser l'accueil ?";

  @override
  String get homeResetBody =>
      "Toutes les tuiles reviennent à l'accueil par défaut.";

  @override
  String get homeUseLibraryTitle => "Utiliser l'accueil de la bibliothèque ?";

  @override
  String get homeUseLibraryBody =>
      "L'accueil propre à cet appareil est abandonné, et celui de la "
      "bibliothèque s'affiche de nouveau.";

  @override
  String get homeUseLibraryConfirm => 'Abandonner';

  @override
  String get homeAddTiles => 'Ajouter des tuiles';

  @override
  String get homeHiddenTiles => 'Masquées';

  @override
  String get homeTileOnHome => "Sur l'accueil";

  @override
  String get homeTileHide => 'Masquer';

  @override
  String get homeTileShow => 'Afficher';

  @override
  String get homeTileMove => 'Déplacer et redimensionner';

  @override
  String get homeMoveLeft => 'Déplacer à gauche';

  @override
  String get homeMoveRight => 'Déplacer à droite';

  @override
  String get homeMoveUp => 'Déplacer vers le haut';

  @override
  String get homeMoveDown => 'Déplacer vers le bas';

  @override
  String get homeWider => 'Plus large';

  @override
  String get homeNarrower => 'Plus étroit';

  @override
  String get homeTaller => 'Plus haut';

  @override
  String get homeShorter => 'Moins haut';

  @override
  String get homeTileSettings => 'Réglages de la tuile';

  @override
  String get homeSearchName => 'Nom';

  @override
  String get homeSearchQuery => 'Requête';

  @override
  String get homeSearchQueryHint => 'Des mots, ou clé = valeur';

  @override
  String get homeGridHint =>
      'Faites glisser une tuile pour la déplacer, et son coin pour la '
      'redimensionner.';

  @override
  String get homeColumnHint =>
      'Maintenez une tuile appuyée, puis faites-la glisser pour la '
      'déplacer. Faites glisser son coin pour la redimensionner.';

  @override
  String get homeActionAdd => 'Ajouter une action';

  @override
  String get homeActionAsk => 'Demander';

  @override
  String get homeActionAskHint => "Demandé à l'appui du bouton";

  @override
  String get homeActionCaptureFolder => 'Le dossier des captures';

  @override
  String get homeActionDefaultFolder => 'Là où vont les nouvelles notes';

  @override
  String get homeActionContext => 'Contexte';

  @override
  String get homeActionEdit => "Modifier l'action";

  @override
  String get homeActionFieldAdd => 'Ajouter un champ';

  @override
  String get homeActionFieldKey => 'Clé du frontmatter';

  @override
  String get homeActionFields => 'Champs';

  @override
  String get homeActionFixed => 'Fixe';

  @override
  String get homeActionFixedHint => 'Du texte, ou {{date}}';

  @override
  String get homeActionFolder => 'Dossier';

  @override
  String get homeActionIcon => 'Icône';

  @override
  String get homeActionKind => 'Fait';

  @override
  String get homeActionKindOpenNote => 'Ouvrir une note';

  @override
  String get homeActionLabel => 'Libellé';

  @override
  String get homeActionNoNote => 'Aucune note choisie';

  @override
  String get homeActionNote => 'Note';

  @override
  String get homeActionNoTemplate => 'Aucun : une note vide';

  @override
  String get homeActionNoteName => 'Nom';

  @override
  String get homeActionOpenAfter => 'Ouvrir après la création';

  @override
  String get homeActionProject => 'Projet';

  @override
  String get homeActionTemplate => 'Modèle';

  @override
  String homeActionMissing(String path) =>
      "$path n'est plus dans la bibliothèque";

  @override
  String get flashcardsName => 'Cartes mémoire';
  @override
  String get newFlashcardsTitle => 'Nouvelles cartes mémoire';
  @override
  String get newFlashcardsDefault => 'Mes cartes mémoire';
  @override
  String get showFlashcardsTooltip => 'Afficher les cartes mémoire';
  @override
  String get flashcardsNoCategory => 'Sans catégorie';
  @override
  String flashcardsDueCount(int count) => '$count à revoir';
  @override
  String flashcardsNewCount(int count) => '$count nouvelles';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 carte' : '$count cartes';
  @override
  String flashcardsStudyCount(int count) => 'Réviser $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Réviser 1 carte' : 'Réviser $count cartes';
  @override
  String get flashcardsStudyDeck => 'Réviser ce paquet';
  @override
  String get flashcardsAddCard => 'Ajouter une carte';
  @override
  String get flashcardsQuestion => 'Question';
  @override
  String get flashcardsAnswer => 'Réponse';
  @override
  String get flashcardsNextColumn => 'Prochaine';
  @override
  String get flashcardsDue => 'À revoir';
  @override
  String get flashcardsNew => 'Nouvelle';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'dans 1 jour' : 'dans $count jours';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'dans 1 mois' : 'dans $count mois';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'dans 1 an' : 'dans $count ans';
  @override
  String get flashcardsRepeated => 'Répétée';
  @override
  String get flashcardsRepeatedTip =>
      'Cette question apparaît plusieurs fois dans le paquet';
  @override
  String get flashcardsEmpty => 'Aucune carte pour l’instant';
  @override
  String get flashcardsEditCard => 'Modifier la carte';
  @override
  String get highlightCardsAction => 'Créer une carte';
  @override
  String get highlightCardsCommand =>
      'Créer des cartes à partir des surlignages de ce livre…';
  @override
  String get highlightCardsTitle => 'Cartes des surlignages';
  @override
  String get highlightCardsCategory => 'Catégorie du paquet';
  @override
  String get highlightCardsExisting => 'Un paquet existant…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Cartes créées : $made · déjà là : $already · $deck';
  @override
  String get highlightCardsNotDeck =>
      "Cette note n'est pas un paquet de cartes";
  @override
  String get highlightCardsNone => 'Aucun surlignage dont faire des cartes';
  @override
  String get flashcardsSuspend => 'Suspendre la carte';
  @override
  String get flashcardsResume => 'Reprendre la carte';
  @override
  String get flashcardsBury => "Enterrer jusqu'à demain";
  @override
  String get flashcardsSuspended => 'Suspendue';
  @override
  String get flashcardsBuried => 'Enterrée';
  @override
  String get flashcardsLeech => 'Difficile';
  @override
  String get flashcardsSentence => 'Phrase';
  @override
  String get flashcardsEditNote =>
      'La progression est conservée tant que la question ne change pas. '
      'Niman réécrit cette carte dans la note.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 ligne de tableau' : '$count lignes de tableau';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ligne ::' : '$count lignes ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 texte à trous' : '$count textes à trous';
  @override
  String get flashcardsEditMarkdown => 'Modifier en Markdown';
  @override
  String get flashcardsColumnsTitle => 'Colonnes de question et de réponse';
  @override
  String get flashcardsQuestionColumn => 'Colonne de la question';
  @override
  String get flashcardsAnswerColumn => 'Colonne de la réponse';
  @override
  String get flashcardsColumnsNone =>
      'Aucun tableau de cette note n’a plus de deux colonnes.';
  @override
  String get flashcardsResetAction => 'Réinitialiser la révision de ce paquet';
  @override
  String get flashcardsResetTitle => 'Réinitialiser la révision ?';
  @override
  String get flashcardsResetBody =>
      'Chaque carte de ce paquet redevient nouvelle. La note n’est pas '
      'modifiée.';
  @override
  String get flashcardsResetConfirm => 'Réinitialiser';
  @override
  String get commandNeedFlashcardNote =>
      'Nécessite une note de cartes mémoire ouverte';

  @override
  String get flashcardsCardsLabel => 'Cartes';
  @override
  String get flashcardsShowAnswer => 'Afficher la réponse';
  @override
  String get flashcardsGradeAgain => 'Encore';
  @override
  String get flashcardsGradeHard => 'Difficile';
  @override
  String get flashcardsGradeGood => 'Correct';
  @override
  String get flashcardsGradeEasy => 'Facile';
  @override
  String get flashcardsToday => 'aujourd’hui';
  @override
  String get flashcardsTomorrow => 'demain';
  @override
  String flashcardsReviewTitle(String deck) => 'Révision · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Encore : $count';
  @override
  String get flashcardsDoneToday => 'Terminé pour aujourd’hui';
  @override
  String flashcardsReviewedCount(int count) => '$count révisées';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Prochaines : $when';
  @override
  String get flashcardsNothingScheduled => 'Aucune carte prévue';
  @override
  String get flashcardsNextDeck => 'Paquet suivant';
  @override
  String get flashcardsBackToDeck => 'Retour au paquet';
  @override
  String get flashcardsEndReview => 'Terminer la révision';
  @override
  String get tabStudy => 'Révision';
  @override
  String get studyEmpty => 'Aucun paquet pour l’instant';
  @override
  String get studyEmptyHint =>
      'Une note avec type: flashcard est un paquet de cartes.';
  @override
  String get studyStatsTitle => 'Statistiques';
  @override
  String get studyStatsForecast => 'À réviser dans les 14 prochains jours';
  @override
  String get studyStatsReviewed =>
      'Cartes révisées pour la dernière fois ces 14 derniers jours';
  @override
  String studyStatsRetention(int percent) => 'Retenues : $percent %';
  @override
  String studyStatsStreak(int days) => 'Série en jours : $days';
  @override
  String get studyStatsToday => "Aujourd'hui";
  @override
  String get statisticsWeek => 'Semaine';
  @override
  String get statisticsMonth => 'Mois';
  @override
  String get statisticsYear => 'Année';
  @override
  String get statisticsTasks => 'Tâches terminées';
  @override
  String get statisticsJournal => 'Jours de journal';
  @override
  String get statisticsBooks => 'Livres terminés';
  @override
  String get statisticsReading => 'Temps de lecture';
  @override
  String get statisticsStudy => 'Temps de révision';
  @override
  String get statisticsCards => 'Cartes révisées';
  @override
  String get statisticsWords => 'Mots écrits';
  @override
  String get statisticsNotes => 'Notes créées';
  @override
  String statisticsSince(String date) => 'depuis le $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Les tâches, les jours de journal et les livres terminés sont '
      'comptés d’après vos fichiers, aussi loin qu’ils remontent.';
  @override
  String get statisticsFromRecord =>
      'Les autres nombres sont comptés à partir du jour où '
      'l’enregistrement a été activé.';
  @override
  String get statisticsNothing => 'Rien ce jour-là';
  @override
  String statisticsActiveDays(int days) => 'Jours actifs : $days';
  @override
  String get statisticsLess => 'Moins';
  @override
  String get statisticsMore => 'Plus';
  @override
  String get statisticsRecorded => 'Ce qui est enregistré';
  @override
  String get statisticsAskTitle =>
      'Enregistrer votre activité dans cette bibliothèque ?';
  @override
  String get statisticsAskBody =>
      'Niman compte déjà les tâches, les jours de journal et les '
      'livres terminés d’après vos fichiers. Ceci ne peut être compté '
      'qu’à partir de maintenant :';
  @override
  String get statisticsReadingHint =>
      'Minutes par jour, dans les livres, les PDF et les bandes '
      'dessinées';
  @override
  String get statisticsStudyHint => 'Minutes et cartes par jour';
  @override
  String get statisticsWordsHint =>
      'Mots écrits et notes créées par jour, toutes notes confondues';
  @override
  String get statisticsAskPrivacy =>
      'Seuls des totaux quotidiens sont conservés, dans le dossier de '
      'la bibliothèque : ni titres, ni texte. Ils se synchronisent '
      'avec la bibliothèque. Dans une bibliothèque partagée, ce sont '
      'ceux de tout le monde ensemble, sans noms.';
  @override
  String get statisticsRecord => 'Enregistrer';
  @override
  String get statisticsPrevious => 'Période précédente';
  @override
  String get statisticsNext => 'Période suivante';
  @override
  String get homeTileActivity => 'Activité';
  @override
  String get statisticsThisWeek => 'Cette semaine';
  @override
  String get studyStatsRecorded => 'Cartes révisées ces 14 derniers jours';
  @override
  String get statisticsGoals => 'Objectifs';
  @override
  String get statisticsGoalsHint =>
      'Affichés sur la page Statistiques et sur la tuile Activité. Aucune '
      'notification';
  @override
  String get statisticsGoalBooks => 'Livres par an';
  @override
  String get statisticsGoalMinutes => 'Minutes de lecture par jour';
  @override
  String statisticsBooksIn(String year) => 'Livres en $year';
  @override
  String get statisticsReadToday => 'Lu aujourd’hui';
  @override
  String statisticsOf(String done, String goal) => '$done sur $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Nécessite l’enregistrement du temps de lecture';
  @override
  String get featureAboutStatistics =>
      'Tâches terminées, jours de journal, livres terminés, et le '
      'temps et les mots que vous laissez compter';
  @override
  String get featureOffStatistics =>
      'Désactivé : pas de page, et rien n’est enregistré. Ce qui a été '
      'enregistré reste';
  @override
  String get settingsWordsStatistics =>
      'activité, suivi, temps de lecture, mots, confidentialité';
  @override
  String get settingsNewCardsPerDay => 'Nouvelles cartes par jour';
  @override
  String get settingsNewCardsPerDayHint =>
      'Par paquet. 0 n’affiche aucune nouvelle carte.';
  @override
  String get settingsSuspendLeeches => 'Suspendre les cartes difficiles';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Une carte oubliée $lapses fois ne vous est plus proposée.';
  @override
  String get settingsStudyStartOver => 'Recommencer';
  @override
  String get settingsResetAllReviews => 'Réinitialiser toutes les révisions';
  @override
  String get resetAllReviewsTitle => 'Réinitialiser toutes les révisions ?';
  @override
  String get resetAllReviewsBody =>
      'Chaque carte de chaque paquet redevient nouvelle. Aucune note n’est '
      'modifiée.';
  @override
  String get makeFlashcardsTitle => 'Créer des cartes mémoire';
  @override
  String get makeFlashcardsDeck => 'Paquet';
  @override
  String get makeFlashcardsDeckHint =>
      'Catégories séparées par /. Vide : Sans catégorie.';
  @override
  String get makeFlashcardsWrites => 'Écrit dans le frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Créer 1 carte' : 'Créer $count cartes';
  @override
  String get makeFlashcardsNone =>
      'Cette note n’a ni tableau, ni ligne ::, ni surlignage dont faire des '
      'cartes.';
  @override
  String get commandNeedPlainNote => 'Nécessite une note ouverte sans type';
  @override
  String get commandNeedEditorOpen =>
      'Nécessite une note ouverte dans l’éditeur';
  @override
  String get studyNothingToday => 'Rien à réviser aujourd’hui';
  @override
  String get featureNameKanban => 'Tableaux Kanban';
  @override
  String get newKanbanHere => 'Nouveau tableau Kanban ici';
  @override
  String get newKanbanTitle => 'Nouveau tableau Kanban';
  @override
  String get newKanbanDefault => 'Mon tableau';
  @override
  String get featureNameWhiteboards => 'Tableaux blancs';
  @override
  String get featureAboutWhiteboards =>
      'Une surface libre de cartes et de flèches';
  @override
  String get featureNameProjects => 'Projets';
  @override
  String get featureAboutProjects =>
      'Romans et autres travaux, avec leurs propres types de notes';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Manuscrit';
  @override
  String get novelScenes => 'Scènes';
  @override
  String get novelCharacters => 'Personnages';
  @override
  String get novelWorld => 'Monde';
  @override
  String get novelScene => 'Scène';
  @override
  String get novelCharacter => 'Personnage';
  @override
  String get novelPlace => 'Lieu';
  @override
  String get novelEvent => 'Événement';
  @override
  String get newProjectTitle => 'Nouveau projet';
  @override
  String get projectMakeFolder => 'Faire de ce dossier un projet';
  @override
  String get projectFolderTaken => 'Ce nom est déjà pris ici';
  @override
  String get projectTypeEmpty => 'Vide';
  @override
  String get projectTypeEmptyAbout => "Une note de projet et rien d'autre";
  @override
  String get projectTypeNovelAbout =>
      'Scènes, personnages, lieux, événements et un manuscrit';
  @override
  String get courseType => 'Cours';
  @override
  String get projectTypeCourseAbout => 'Leçons, devoirs, sujets et supports';
  @override
  String get researchType => 'Recherche';
  @override
  String get projectTypeResearchAbout =>
      'Questions, sources, expériences et brouillons';
  @override
  String get thesisType => 'Thèse';
  @override
  String get projectTypeThesisAbout =>
      'Questions, sources, expériences et un manuscrit';
  @override
  String get softwareType => 'Logiciel';
  @override
  String get projectTypeSoftwareAbout =>
      'Décisions, versions, travaux et problèmes';
  @override
  String get softwareBody => 'Ce que fait le programme, et pour qui.';
  @override
  String get softwareDecision => 'Décision';
  @override
  String get softwareDecisions => 'Décisions';
  @override
  String get softwareVersions => 'Versions';
  @override
  String get softwareWork => 'Tâche';
  @override
  String get softwareWorks => 'Travaux';
  @override
  String get softwareProblem => 'Problème';
  @override
  String get softwareProblems => 'Problèmes';
  @override
  String get softwareTaken => 'Prise le';
  @override
  String get softwareWhy => 'Pourquoi';
  @override
  String get softwareProposed => 'Proposée';
  @override
  String get softwareInForce => 'En vigueur';
  @override
  String get softwareSuperseded => 'Dépassée';
  @override
  String get softwareReplaces => 'Remplace';
  @override
  String get softwareReleaseDay => 'Date de sortie';
  @override
  String get softwarePlanned => 'Prévue';
  @override
  String get softwareReleased => 'Sortie';
  @override
  String get softwareSeverity => 'Gravité';
  @override
  String get softwareSevere => 'Grave';
  @override
  String get softwareMedium => 'Moyen';
  @override
  String get softwareMinor => 'Léger';
  @override
  String get softwareOpen => 'Ouvert';
  @override
  String get softwareSolved => 'Résolu';
  @override
  String get softwareRejected => 'Alternatives écartées';
  @override
  String get softwareNews => 'Nouveautés';
  @override
  String get softwareRepeat => 'Comment le reproduire';
  @override
  String get softwareCause => 'Cause';
  @override
  String get softwareOpenProblems => 'Problèmes ouverts';
  @override
  String get softwareDecided => 'Décisions en vigueur';
  @override
  String get softwareUnexplained => 'Décisions sans pourquoi';
  @override
  String get researchBody => 'Ce que vous voulez comprendre, et pourquoi.';
  @override
  String get researchQuestions => 'Questions';
  @override
  String get researchSource => 'Source';
  @override
  String get researchSources => 'Sources';
  @override
  String get researchExperiment => 'Expérience';
  @override
  String get researchExperiments => 'Expériences';
  @override
  String get researchDraft => 'Brouillon';
  @override
  String get researchDrafts => 'Brouillons';
  @override
  String get researchOpen => 'Ouverte';
  @override
  String get researchPartly => 'En partie';
  @override
  String get researchSettled => 'Résolue';
  @override
  String get researchAnswer => 'Réponse à ce jour';
  @override
  String get researchAgainst => 'Contredit';
  @override
  String get researchToRead => 'À lire';
  @override
  String get researchRead => 'Lue';
  @override
  String get researchStart => 'Début';
  @override
  String get researchEnd => 'Fin';
  @override
  String get researchToPrepare => 'À préparer';
  @override
  String get researchConcluded => 'Terminée';
  @override
  String get researchResult => 'Résultat';
  @override
  String get researchCited => 'Sources citées';
  @override
  String get researchToWrite => 'À écrire';
  @override
  String get researchWriting => 'En rédaction';
  @override
  String get researchRevising => 'En révision';
  @override
  String get researchFinished => 'Fini';
  @override
  String get researchMethod => 'Méthode';
  @override
  String get researchObservations => 'Observations';
  @override
  String get researchUnderWay => 'Expériences en cours';
  @override
  String get researchOpposing => 'Sources contraires';
  @override
  String get researchUnasked => 'Expériences sans question';
  @override
  String get courseBody => 'De quoi parle le cours.';
  @override
  String get courseProgress => 'Avancement';
  @override
  String get courseNext => 'Prochains devoirs';
  @override
  String get courseReview => 'À réviser';
  @override
  String get courseLesson => 'Leçon';
  @override
  String get courseLessons => 'Leçons';
  @override
  String get courseAssignment => 'Devoir';
  @override
  String get courseAssignments => 'Devoirs';
  @override
  String get courseTopic => 'Sujet';
  @override
  String get courseTopics => 'Sujets';
  @override
  String get courseMaterial => 'Support';
  @override
  String get courseMaterials => 'Supports';
  @override
  String get courseDue => 'Échéance';
  @override
  String get courseToAttend => 'À suivre';
  @override
  String get courseAttended => 'Suivie';
  @override
  String get courseReviewed => 'Révisée';
  @override
  String get courseDoing => 'En cours';
  @override
  String get courseHandedIn => 'Rendu';
  @override
  String get courseGrade => 'Note';
  @override
  String get courseUnderstood => 'Compris';
  @override
  String get courseNo => 'Non';
  @override
  String get coursePartly => 'En partie';
  @override
  String get courseYes => 'Oui';
  @override
  String get courseNeeds => 'Demande d’abord';
  @override
  String get projectTypeOwnAbout => 'À partir de vos modèles';
  @override
  String get projectWillCreate => 'Seront créés';
  @override
  String projectWordsOf(int words, int goal) => '$words mots sur $goal';
  @override
  String get projectsEmpty => "Aucun projet pour l'instant";
  @override
  String get projectsEmptyHint =>
      "Un projet réunit les notes d'un travail : un roman avec ses scènes, "
      'ses personnages et ses lieux';
  @override
  String get projectsFolderTitle => 'Dossier des projets';
  @override
  String get projectsFolderSubtitle => 'Les nouveaux projets';
  @override
  String sheetNoTemplate(String kind) =>
      "Le type du projet n'a pas de modèle pour « $kind »";
  @override
  String get sheetBrokenTemplate =>
      'Les champs de ce genre de note ne peuvent pas être lus dans son modèle';
  @override
  String get sheetOpenTemplate => 'Ouvrir le modèle';
  @override
  String get manuscriptColumns => 'Colonnes';
  @override
  String get manuscriptList => 'Liste';
  @override
  String get manuscriptOrder => 'Trier par';
  @override
  String get manuscriptGroup => 'Grouper par';
  @override
  String get manuscriptNoGroup => 'Sans groupes';
  @override
  String get manuscriptChapter => 'Chapitre';
  @override
  String get manuscriptWords => 'Mots';
  @override
  String get manuscriptAddChapter => 'Ajouter un chapitre';
  @override
  String get manuscriptChapterHint => 'Titre du chapitre';
  @override
  String get manuscriptDeleteChapter => 'Supprimer le chapitre';
  @override
  String get manuscriptTakeOut => 'Retirer du livre';
  @override
  String get manuscriptNotPlaced => 'Non placées';
  @override
  String get manuscriptNotPlacedAbout =>
      "Notes du projet qu'aucun chapitre ne nomme";
  @override
  String get showManuscriptTooltip => 'Afficher le manuscrit';
  @override
  String get whiteboardFromProject => 'Du projet';
  @override
  String get whiteboardOnlyAbsent => "Seulement ce qui n'est pas ici";
  @override
  String get whiteboardTurnInto => 'Transformer en';
  @override
  String get whiteboardPlainNote => 'Note simple';
  @override
  String get whiteboardLayOutScenes => 'Disposer par chapitre';
  @override
  String get overviewLast => 'Reprendre ici';
  @override
  String get overviewChecks => 'À régler';
  @override
  String get overviewCustomise => 'Personnaliser';
  @override
  String get overviewAddPanel => 'Ajouter un panneau';
  @override
  String get overviewFromNotes => 'Depuis les notes du projet';
  @override
  String get overviewFromScratch => 'À partir de zéro';
  @override
  String get overviewOwnView => 'Une vue à vous';
  @override
  String get overviewOwnText => 'Un texte';
  @override
  String get overviewPresent => 'Déjà présent';
  @override
  String get overviewStandard => 'Revenir à la vue standard';
  @override
  String get overviewHalf => 'Demi-largeur';
  @override
  String get overviewFull => 'Toute la largeur';
  @override
  String get viewEdit => 'Modifier la vue';
  @override
  String get viewInsert => 'Vue des notes';
  @override
  String get viewHow => 'Comment les montrer';
  @override
  String get viewParts => 'Parties prêtes';
  @override
  String get viewCounts => 'Décomptes';
  @override
  String get viewHintTable => 'Une ligne par note, une colonne par propriété';
  @override
  String get viewHintCards =>
      'Une carte par note, avec son image si elle en a une';
  @override
  String get viewHintColumns =>
      'Un tableau : déplacer une carte dans une autre colonne modifie sa note';
  @override
  String get viewHintCounts => 'Combien de notes ont chaque valeur';
  @override
  String get viewHintProgress => "Les mots écrits, par rapport à l'objectif";
  @override
  String get viewHintProjects => 'Les projets qui en font partie';
  @override
  String get viewHintChapters => 'Les chapitres, avec leurs mots';
  @override
  String get viewHintTimeline =>
      "Ce qui se passe, dans l'ordre où cela se passe";
  @override
  String get viewHintChecks => 'Ce qui reste à régler';
  @override
  String get viewWhich => 'Quelles notes';
  @override
  String get viewWhichHint =>
      'Un type ou plusieurs ; avec aucun, les notes de tous les types';
  @override
  String get viewAddCondition => 'Ajouter une condition';
  @override
  String get viewIs => 'est';
  @override
  String get viewIsNot => "n'est pas";
  @override
  String get viewHas => 'est présent';
  @override
  String get viewLacks => 'est absent';
  @override
  String get viewRest => 'Autres mots à chercher';
  @override
  String get viewRestHint =>
      'Comme dans la zone de recherche : #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Où chercher';
  @override
  String get viewHere => 'Ce projet';
  @override
  String get viewEverywhere => 'Toute la bibliothèque';
  @override
  String get viewSees => 'Que montrer de chaque note';
  @override
  String get viewSeesHint => 'Dans cet ordre ; faites glisser pour déplacer';
  @override
  String get viewOrder => 'Grouper et trier';
  @override
  String get viewNoGroup => 'Aucun groupe';
  @override
  String get viewNoSort => 'Comme la recherche les trouve';
  @override
  String get viewMost => 'Au plus';
  @override
  String get viewGroupHint => 'Un titre, une colonne ou un décompte par valeur';
  @override
  String get viewShowText => 'Montrer le texte dans la note';
  @override
  String get viewFix => "Corriger avec l'éditeur";
  @override
  String get formatPanelNoView =>
      "Hors d'une bibliothèque, il n'y a pas de notes à montrer";
  @override
  String get viewNoProject => "Cette note n'est dans aucun projet.";
  @override
  String get projectTypesTitle => 'Types de projet';
  @override
  String get projectTypesAbout =>
      'Les notes déjà écrites ne sont pas réécrites : une propriété retirée '
      'ici y reste.';
  @override
  String get projectOverview => "Vue d'ensemble";
  @override
  String get typeOverviewAbout =>
      'Chaque nouveau projet de ce type commence avec ces panneaux. Les '
      'projets existants restent tels quels.';
  @override
  String get typeOverviewNotesOf => 'Avec les notes de';
  @override
  String get kindNewAbout =>
      'Un type de note a ses propres propriétés, comme une scène a son statut. '
      'Vous les ajoutez ensuite.';
  @override
  String get kindOne => "Une s'appelle";
  @override
  String get kindOneHint => 'Le nom du bouton qui en crée une.';
  @override
  String get kindMany => "Plusieurs s'appellent";
  @override
  String get kindManyHint => 'Le nom de leur dossier et de leur panneau.';
  @override
  String get kindInOverview => "Les montrer dans la vue d'ensemble";
  @override
  String get kindInOverviewHint =>
      'Un panneau dans les nouveaux projets de ce type.';
  @override
  String get kindInProjects => 'Aussi dans les projets existants';
  @override
  String get kindInProjectsHint =>
      "Le panneau va à la fin de leur vue d'ensemble.";
  @override
  String get fieldNameHint => 'Ce que vous lisez sur la fiche de la note.';
  @override
  String get fieldTextHint => 'Quelques mots, comme vous les écrivez.';
  @override
  String get fieldNumberHint => 'Un nombre, pour comparer et trier.';
  @override
  String get fieldDateHint => 'Un jour du calendrier.';
  @override
  String get fieldStoryDateHint =>
      "Un jour de l'histoire, dans son propre calendrier.";
  @override
  String get fieldBooleanHint => 'Oui ou non, avec une case à cocher.';
  @override
  String get fieldPictureHint =>
      'Une image de la bibliothèque, montrée sur la fiche.';
  @override
  String get fieldFileHint =>
      'Un fichier de la bibliothèque, ouvert depuis la fiche.';
  @override
  String get fieldChoiceHint =>
      'Pour un statut, un rôle, une priorité : des valeurs toujours '
      'identiques, à compter et à mettre en colonnes.';
  @override
  String get fieldLinkHint => 'Une autre note, à portée de clic.';
  @override
  String get fieldLinksHint => 'Plusieurs notes, chacune à portée de clic.';
  @override
  String get fieldChoicesHint =>
      'Les colonnes et les totaux suivent cet ordre.';
  @override
  String get fieldChoiceAdd => 'Ajouter une valeur';
  @override
  String get fieldListHint => 'À côté du titre, dans la liste des notes.';
  @override
  String get fieldTimelineHint =>
      'Sur la carte de son jour : il faut une date.';
  @override
  String get fieldWhiteboardHint =>
      'Sous le titre, quand la note est sur un tableau blanc.';
  @override
  String get fieldSheetHint =>
      'Sur la fiche de la note, elle se voit toujours.';
  @override
  String get fieldExample => 'Ce que cela donne dans la note';
  @override
  String get fieldWritten => "Comment c'est écrit dans la note";
  @override
  String get typeIntro => "Qu'est-ce qu'un type de projet ?";
  @override
  String get typeIntroOverview =>
      "Les panneaux sur lesquels s'ouvre un nouveau projet.";
  @override
  String get typeIntroKinds => 'Types de note';
  @override
  String get typeIntroKindsHint =>
      "Scènes, personnages, lieux : ceux qu'il vous faut.";
  @override
  String get typeIntroFieldsHint =>
      "Ce que l'on note de chacune, et où cela se voit.";
  @override
  String get guideOpen => 'Ouvrir le guide';
  @override
  String get projectKindAdd => 'Ajouter un type de note';
  @override
  String get projectTypeNews => "Nouveautés du type de l'application";
  @override
  String get projectTypeNewsAbout =>
      "Ce type est une copie. Ce qui est coché y est ajouté, et rien d'autre "
      'ne change.';
  @override
  String get fieldStoryDate => 'date du récit';
  @override
  String get fieldPicture => 'image';
  @override
  String get fieldFile => 'fichier';
  @override
  String get fileFromDevice => 'Depuis cet appareil…';
  @override
  String get fieldChoice => 'choix';
  @override
  String get fieldLink => 'lien vers une note';
  @override
  String get fieldLinks => 'liens vers des notes';
  @override
  String get fieldChoices => 'Valeurs, une par ligne';
  @override
  String get fieldLinkAny => "N'importe quelle note";
  @override
  String get fieldShownIn => 'Aussi affichée dans';
  @override
  String get fieldRenameNotes => 'La renommer aussi dans les notes ?';
  @override
  String get projectPartOf => 'Fait partie de';
  @override
  String get overviewMisplaced =>
      "Fait partie de lui-même, ou d'un projet qui n'existe pas";
  @override
  String get overviewLoose => 'Notes hors chapitre';
  @override
  String get overviewAlone => 'Personnages sans scène';
  @override
  String get manuscriptSceneTitles => 'Titres des notes';
  @override
  String get manuscriptGone => 'Notes disparues';
  @override
  String get storyRealCalendar => 'Calendrier réel';
  @override
  String get storyNewCalendar => 'Nouveau calendrier';
  @override
  String get storyMainCalendar => 'Calendrier principal';
  @override
  String get storyMakeMain => 'En faire le calendrier principal';
  @override
  String get storyOtherCalendar =>
      'Une façon de lire une date et de la saisir : les notes gardent celle du '
      'calendrier principal.';
  @override
  String get storyMonths => 'Mois';
  @override
  String get storyAddMonth => 'Ajouter un mois';
  @override
  String get storyMonthBroken => 'Nombre de jours manquant';
  @override
  String get storyDays => 'Jours';
  @override
  String get storyLeapDays => 'Jours bissextiles';
  @override
  String get storyLeapEvery => 'Tous les combien d’ans';
  @override
  String get storyWeek => 'Jours de la semaine';
  @override
  String get storyEra => 'Après l’année';
  @override
  String get storyEraBefore => 'Avant la première année';
  @override
  String get storyFirstDay => 'Son premier jour tombe le';
  @override
  String get storySharedDay => 'Indiquer un jour commun';
  @override
  String get storySameDays => 'Les mêmes jours, dans les deux';
  @override
  String get storyTime => 'Heure';
  @override
  String get storyOutside => 'Dates absentes du calendrier';
  @override
  String get storyDatesMoved => 'Ces dates désigneraient un autre jour';
  @override
  String get storyDatesLeave => 'Laisser les dates';
  @override
  String get storyDatesMove => 'Déplacer les dates';
  @override
  String get timelineTitle => 'Chronologie';
  @override
  String get timelineChronology => 'Ordre des faits';
  @override
  String get timelinePlot => 'Ordre du récit';
  @override
  String get timelineCompact => 'Compacte';
  @override
  String get timelineToScale => 'À l’échelle';
  @override
  String get timelineOutOfOrder => 'Racontée hors de l’ordre';
  @override
  String get timelineNoDate => 'Sans date';
  @override
  String get timelineAbout =>
      'Donnez une date à une note et elle est ici, dans l’ordre des faits.';
  @override
  String get timelineChanged => 'Non effectué : la note a changé. Réessayez.';
  @override
  String get timelineBoth => 'Faits et récit';
  @override
  String get timelinePresent => 'Présent';
  @override
  String get timelineTwice => 'Dans deux scènes à la fois';
  @override
  String get timelineSetTime => 'Indiquer une heure';
  @override
  String get timelineRows => 'Lignes…';
  @override
  String get timelineAllRows => 'Toutes';
  @override
  String get novelUntil => 'Jusqu’à';
  @override
  String get novelWhen => 'Quand';
  @override
  String get novelPov => 'Point de vue';
  @override
  String get novelStatus => 'État';
  @override
  String get novelPortrait => 'Portrait';
  @override
  String get novelRole => 'Rôle';
  @override
  String get novelAge => 'Âge';
  @override
  String get novelBorn => 'Naissance';
  @override
  String get novelHome => 'Vit à';
  @override
  String get novelWants => 'Veut';
  @override
  String get novelFears => 'Craint';
  @override
  String get novelTies => 'Liens';
  @override
  String get novelPicture => 'Image';
  @override
  String get novelIdea => 'Idée';
  @override
  String get novelDraft => 'Brouillon';
  @override
  String get novelRevision => 'Révision';
  @override
  String get novelDone => 'Terminée';
  @override
  String get novelProtagonist => 'Protagoniste';
  @override
  String get novelAlly => 'Allié';
  @override
  String get novelAntagonist => 'Antagoniste';
  @override
  String get novelSpeaks => 'Façon de parler';
  @override
  String get novelChanges => 'Ce qui change';
  @override
  String templateProblemFieldEmpty(String name) =>
      '« $name » attend ses réglages en dessous, par exemple label: Nom';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'type de champ inconnu « $name » ; les types sont : $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'réglage inconnu « $name » ; un champ a : $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: attend une liste, par exemple [a, b]';
  @override
  String get newWhiteboardHere => 'Nouveau tableau blanc ici';
  @override
  String get newWhiteboardTitle => 'Nouveau tableau blanc';
  @override
  String get newWhiteboardDefault => 'Mon tableau blanc';
  @override
  String get whiteboardChangedSize => 'Taille modifiée';
  @override
  String get whiteboardChangedText => 'Texte modifié';
  @override
  String get whiteboardChangedColor => 'Couleur modifiée';
  @override
  String get whiteboardChangedName => 'Renommé';
  @override
  String get whiteboardChangedFile => 'Un autre fichier';
  @override
  String get whiteboardChangedPart => 'Une autre partie du fichier';
  @override
  String get whiteboardChangedAddress => 'Une autre adresse';
  @override
  String get whiteboardChangedBackground => 'Fond modifié';
  @override
  String get whiteboardChangedKind => 'Un autre type de carte';
  @override
  String get whiteboardChangedOther => 'Autres détails modifiés';
  @override
  String get whiteboardChangedLabel => 'Étiquette modifiée';
  @override
  String get whiteboardChangedCards => 'Entre d’autres cartes';
  @override
  String get whiteboardChangedEnds => 'Côtés ou extrémités modifiés';
  @override
  String get whiteboardEmpty => 'Ce tableau blanc est vide.';
  @override
  String get whiteboardUnreadable => 'Ce tableau blanc n’a pas pu être lu.';
  @override
  String whiteboardKeptTwice(String name) =>
      '« $name » : un texte a été modifié à deux endroits. Les deux sont '
      'conservés, côte à côte.';
  @override
  String get whiteboardChangedOnDisk =>
      'Un autre programme a modifié ce tableau blanc. Cette version est '
      'conservée dans l’historique.';
  @override
  String get whiteboardSaveFailed =>
      'Ce tableau blanc n’a pas pu être enregistré. Niman réessaiera.';
  @override
  String get whiteboardGone =>
      'Ce tableau blanc n’est plus sur le disque. Son contenu est conservé '
      'ici.';
  @override
  String get whiteboardSaveAgain => 'Enregistrer à nouveau';
  @override
  String get whiteboardAddText => 'Ajouter une carte de texte';
  @override
  String get whiteboardFit => 'Ajuster à l’écran';
  @override
  String get whiteboardCards => 'Cartes';
  @override
  String get whiteboardArrows => 'Flèches';
  @override
  String get whiteboardTurnUndoNotice =>
      'La carte est de nouveau du texte ; la note reste dans la bibliothèque.';
  @override
  String get whiteboardIdTwice =>
      'Non modifié : une autre carte ou flèche du fichier a le même id.';
  @override
  String get whiteboardOutsideGroups => 'Hors des groupes';
  @override
  String get whiteboardNoteMissing => 'Note introuvable';
  @override
  String get whiteboardLookFor => 'La rechercher';
  @override
  String whiteboardInGroup(String group) => 'Dans $group';
  @override
  String whiteboardArrowTo(String names) => 'Flèche vers $names';
  @override
  String whiteboardArrowFrom(String names) => 'Flèche depuis $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Flèche dans les deux sens avec $names';
  @override
  String whiteboardArrowLine(String names) => 'Trait vers $names';
  @override
  String get whiteboardConnectCard => 'Relier à une autre carte';
  @override
  String get whiteboardMoveToGroup => 'Déplacer vers un autre groupe';
  @override
  String get whiteboardAddToGroup => 'Ajouter une carte ici';
  @override
  String get whiteboardAddHere => 'Ajouter au centre de l’écran';
  @override
  String get whiteboardAddLibraryNote => 'Note ou fichier de la bibliothèque';
  @override
  String get whiteboardAddSystemFile => 'Image ou fichier';
  @override
  String get whiteboardAddFromLibrary => 'Ajouter une note ou un fichier';
  @override
  String get whiteboardFindFile => 'Rechercher des notes et des fichiers';
  @override
  String get whiteboardAlreadyHere => 'Déjà sur ce tableau blanc';
  @override
  String get whiteboardEditText => 'Modifier le texte';
  @override
  String get whiteboardFileMissing => 'Fichier introuvable';
  @override
  String get whiteboardKindText => 'Texte';
  @override
  String get whiteboardKindNote => 'Note';
  @override
  String get whiteboardKindPicture => 'Image';
  @override
  String get whiteboardKindBook => 'Livre';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'BD';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Vidéo';
  @override
  String get whiteboardKindWhiteboard => 'Tableau blanc';
  @override
  String get whiteboardKindFile => 'Fichier';
  @override
  String get whiteboardKindPage => 'Page web';
  @override
  String get whiteboardKindGroup => 'Groupe';
  @override
  String get whiteboardKindOther => 'Carte';
  @override
  String get whiteboardEmptyText => 'Texte vide';
  @override
  String get whiteboardUnnamedGroup => 'Groupe sans nom';
  @override
  String get whiteboardOpenAddressTitle =>
      'Ouvrir avec une autre application ?';
  @override
  String get whiteboardOpenAddressBody =>
      'Cette adresse n’est pas une page web. Une autre application l’ouvrira :';
  @override
  String get whiteboardConnectPrompt =>
      'Touchez la carte vers laquelle elle mène';
  @override
  String get whiteboardAddCard => 'Ajouter';
  @override
  String get whiteboardGroupName => 'Nom du groupe';
  @override
  String get whiteboardArrowLabel => 'Étiquette de la flèche';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Flèche de « $from » à « $to »';
  @override
  String get whiteboardArrowHeadStart => 'Pointe au début';
  @override
  String get whiteboardArrowHeadEnd => 'Pointe à la fin';
  @override
  String get whiteboardConnect => 'Relier';
  @override
  String whiteboardConnectFrom(String name) => 'Depuis « $name »';
  @override
  String get whiteboardBringToFront => 'Mettre au premier plan';
  @override
  String get whiteboardSendToBack => 'Mettre à l’arrière-plan';
  @override
  String get whiteboardTurnIntoNote => 'Transformer en note';
  @override
  String get whiteboardCopyCards => 'Copier les cartes';
  @override
  String get whiteboardPaste => 'Coller';
  @override
  String get whiteboardColorCyan => 'Cyan';
  @override
  String get whiteboardChooseText => 'Choisir le texte';
  @override
  String whiteboardTextsTwice(int count) =>
      'Textes conservés en double: $count';
  @override
  String whiteboardChosen(int count) => 'Sélection: $count';
  @override
  String get whiteboardFirstText => 'Premier texte';
  @override
  String get whiteboardSecondText => 'Second texte';
  @override
  String get whiteboardMergedAlready => 'Déjà fusionné';
  @override
  String get whiteboardFromElsewhere => 'D’ailleurs';
  @override
  String get whiteboardExportPdf => 'Exporter en PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom à 100 %';
  @override
  String get whiteboardNameNewNote => 'Nom de la note';
  @override
  String get whiteboardWebAddress => 'Adresse de la page';
  @override
  String get whiteboardSelectionLabel => 'Éléments sélectionnés';
  @override
  String get kanbanColumnTodo => 'À faire';
  @override
  String get kanbanColumnDoing => 'En cours';
  @override
  String get kanbanColumnDone => 'Terminé';
  @override
  String get showKanbanTooltip => 'Afficher le tableau';
  @override
  String get kanbanAddCard => 'Ajouter une carte';
  @override
  String get kanbanAddColumn => 'Ajouter une colonne';
  @override
  String get kanbanCardHint => 'Titre de la carte';
  @override
  String get kanbanColumnHint => 'Nom de la colonne';
  @override
  String get kanbanCardActions => 'Actions de la carte';
  @override
  String get kanbanColumnActions => 'Actions de la colonne';
  @override
  String get kanbanDeleteColumn => 'Supprimer la colonne';
  @override
  String get kanbanMoveLeft => 'Déplacer à gauche';
  @override
  String get kanbanMoveRight => 'Déplacer à droite';
  @override
  String get kanbanMoveUp => 'Déplacer vers le haut';
  @override
  String get kanbanMoveDown => 'Déplacer vers le bas';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Carte $position sur $total, colonne $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Déplacée vers $column, position $position sur $total';
  @override
  String get kanbanMoveTo => 'Déplacer vers…';
  @override
  String get kanbanLongPressHint =>
      'Appuyez longuement sur une carte pour la déplacer';
  @override
  String get kanbanEmptyColumn => 'Aucune carte dans cette colonne';
  @override
  String get kanbanEditCard => 'Modifier la carte';
  @override
  String get kanbanSetLimit => 'Définir une limite de cartes…';
  @override
  String get kanbanClearLimit => 'Supprimer la limite';
  @override
  String get kanbanLimitHint => 'Nombre maximal de cartes dans la colonne';
  @override
  String get kanbanCollapseColumn => 'Réduire la colonne';
  @override
  String get kanbanExpandColumn => 'Développer la colonne';
  @override
  String get kanbanUnsorted => 'Sans colonne';
  @override
  String get kanbanQueryNoColumns =>
      'Ajoutez une liste columns: au frontmatter pour définir les colonnes '
      'du tableau.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Aucune note n’a encore l’étiquette #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Ouvrir $path';
  @override
  String get tasksForNoteTitle => 'Tâches de cette note';
  @override
  String get tasksForNoteEmpty => 'Aucune tâche ne renvoie à cette note';
  @override
  String get tasksForNoteNew => 'Nouvelle tâche';
  @override
  String get tasksForNoteNewHere => 'Nouvelle tâche pour cette note';
  @override
  String get moveToTasks => 'Déplacer vers les tâches';
  @override
  String get moveToTasksConfirm => 'Déplacer';
  @override
  String get movedToTasksOne => 'Déplacé vers les tâches';
  @override
  String movedToTasks(int n) => '$n déplacées vers les tâches';
  @override
  String get moveToTasksHasSubItems =>
      "Contient des sous-éléments — déplacez-les d'abord";
  @override
  String get moveToTasksNeedsItem =>
      'Placez le curseur sur un élément avec case à cocher';
  @override
  String get moveToTasksSubtitle =>
      'Transforme les éléments à cocher en tâches et les retire de la note';
  @override
  String get todoBlockTitle => 'Tâches';
  @override
  String get todoBlockLinkedHere => 'liées ici';
  @override
  String todoBlockLinkedTo(String note) => 'liées à $note';
  @override
  String todoBlockProject(String name) => 'projet $name';
  @override
  String todoBlockContext(String name) => 'contexte $name';
  @override
  String todoBlockTag(String name) => 'étiquette $name';
  @override
  String viewNot(String what) => 'pas $what';
  @override
  String viewWith(String what) => 'avec $what';
  @override
  String viewWithout(String what) => 'sans $what';
  @override
  String get todoBlockDueOverdue => 'en retard';
  @override
  String get todoBlockDueToday => 'échéance aujourd’hui';
  @override
  String todoBlockDueWithin(int days) => 'échéance dans les $days jours';
  @override
  String todoBlockDueOn(String date) => 'échéance $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'échéance du $from au $to';
  @override
  String todoBlockPriority(String range) => 'priorité $range';
  @override
  String get todoBlockDoneOnly => 'terminées';
  @override
  String get todoBlockOpenAndDone => 'ouvertes et terminées';
  @override
  String get todoBlockSortPriority => 'par priorité';
  @override
  String get todoBlockSortFile => 'dans l’ordre du fichier';
  @override
  String todoBlockUnknownKey(String key) => 'Clé inconnue $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Clé inconnue $key — vouliez-vous dire $suggestion ?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Impossible de lire “$value” pour $key. Attendu : $expected';
  @override
  String todoBlockMissingValue(String key) => '$key a besoin d’une valeur';
  @override
  String get todoBlockNoColon => 'Attendu “clé: valeur”';
  @override
  String todoBlockRepeatedKey(String key) => '$key est donnée deux fois';
  @override
  String todoBlockLine(int n) => 'Ligne $n du bloc';
  @override
  String todoBlockNoNote(String name) => 'Aucune note ne correspond à $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Plusieurs notes correspondent à $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'chaque jour' : 'tous les $n jours';
  @override
  String recurWeeks(int n) =>
      n == 1 ? 'chaque semaine' : 'toutes les $n semaines';
  @override
  String recurMonths(int n) => n == 1 ? 'chaque mois' : 'tous les $n mois';
  @override
  String recurYears(int n) => n == 1 ? 'chaque année' : 'tous les $n ans';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'chaque jour ouvré' : 'tous les $n jours ouvrés';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule : $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1er', '2e', '3e', '4e', 'dernier'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, à partir de l’échéance';
  @override
  String get todoRepeat => 'Répéter';
  @override
  String get todoRepeatNever => 'Jamais';
  @override
  String get todoRepeatCustom => 'Personnalisé…';
  @override
  String get recurEvery => 'Tous les';
  @override
  String get recurUnitDays => 'Jours';
  @override
  String get recurUnitWeeks => 'Semaines';
  @override
  String get recurUnitMonths => 'Mois';
  @override
  String get recurUnitYears => 'Ans';
  @override
  String get recurFromDueDate => 'Depuis l’échéance';
  @override
  String get recurFromCompletion => 'Depuis l’achèvement';

  @override
  String get settingsSectionDictionaries => 'Dictionnaires';

  @override
  String get dictionariesIntro =>
      'Les sens se cherchent dans des dictionnaires conservés sur cet '
      'appareil, un par langue. Une recherche ne passe jamais par le réseau.';

  @override
  String get dictionariesInstalled => 'Installés';

  @override
  String get dictionariesDownload => 'Télécharger un dictionnaire';

  @override
  String get dictionariesSearchHint => 'Rechercher une langue';

  @override
  String get dictionariesNoneInstalled =>
      "Aucun dictionnaire installé pour l'instant.";

  @override
  String get dictionariesUnavailable =>
      "Aucun dictionnaire n'est encore disponible au téléchargement.";

  @override
  String get dictionariesNoMatch =>
      'Aucune langue ne correspond à la recherche.';

  @override
  String get dictionariesAllInstalled =>
      'Tous les dictionnaires disponibles sont installés.';

  @override
  String dictionaryDefinitions(String language) => 'Définitions : $language';

  @override
  String dictionaryServes(String languages) => 'Pour $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Supprimer le dictionnaire $language ?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Libère $size. Vous pourrez le télécharger à nouveau.';

  @override
  String get dictionaryUnpacking => 'Décompression…';

  @override
  String dictionaryIndexing(int percent) => "Création de l'index… $percent %";

  @override
  String dictionaryUnusable(String reason) => 'Inutilisable : $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Impossible de supprimer le dictionnaire $language : $reason';

  @override
  String get dictionaryPdfLanguageTitle => "Langue d'un PDF";

  @override
  String get dictionaryPdfLanguageNote =>
      "Un PDF n'indique pas sa langue : on utilise la première langue de "
      "correction orthographique de la bibliothèque, jusqu'à ce que vous la "
      'changiez dans le panneau de définition. Le choix est conservé pour ce '
      'fichier.';

  @override
  String get dictionaryNotice =>
      "Les dictionnaires sont dans le dossier de données de l'app, pas dans "
      'la bibliothèque : ils ne se synchronisent pas et ne sont pas des '
      "notes. L'index d'un dictionnaire se reconstruit tout seul s'il est "
      'supprimé.';

  @override
  String get dictionaryLicense =>
      'Textes de Wiktionary, CC BY-SA 4.0 et GFDL, extraits avec wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      "Impossible de créer l'index : $reason";

  // Look up (#1383).
  @override
  String get lookUpAction => 'Définition';

  @override
  String get lookUpSelectWord => 'Sélectionnez un mot pour voir sa définition';

  @override
  String get lookUpCopy => 'Copier la définition';

  @override
  String get lookUpAnnotate => 'Annoter avec la définition';

  @override
  String get lookUpLanguageTitle => 'Rechercher dans';

  @override
  String get lookUpBack => 'Retour à la recherche précédente';

  @override
  String lookUpFromForm(String form) => 'Depuis « $form »';

  @override
  String lookUpFromFormTags(String form, String tags) =>
      'Depuis « $form », $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags de « $lemma »';

  @override
  String lookUpFormOfPlain(String lemma) => 'Forme de « $lemma »';

  @override
  String get lookUpForms => 'Formes';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Écrit aussi « $spelling »';

  @override
  String get lookUpDefinitionEnglish => 'Définition en anglais';

  @override
  String get lookUpDidYouMean => 'Vouliez-vous dire';

  @override
  String get lookUpNearby => 'Entrées voisines';

  @override
  String lookUpNoDefinition(String language) => '$language · aucune définition';

  @override
  String lookUpNotFound(String language) =>
      'Le dictionnaire $language ne contient ni entrée pour ce mot, ni forme '
      'dont il dériverait.';

  @override
  String lookUpNoPack(String language) =>
      "Aucun dictionnaire $language n'est installé sur cet appareil.";

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Télécharger $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'ou changer de langue';

  @override
  String lookUpNoPackOffered(String language) =>
      "Aucun dictionnaire $language n'est encore disponible au téléchargement.";

  @override
  String lookUpUnavailable(String language) =>
      'Le dictionnaire $language est inutilisable.';

  @override
  String get lookUpOpenSettings => 'Ouvrir les dictionnaires dans les réglages';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'nom',
    'name': 'nom propre',
    'verb': 'verbe',
    'adj': 'adjectif',
    'adv': 'adverbe',
    'pron': 'pronom',
    'det': 'déterminant',
    'prep': 'préposition',
    'postp': 'postposition',
    'conj': 'conjonction',
    'intj': 'interjection',
    'num': 'numéral',
    'article': 'article',
    'particle': 'particule',
    'prefix': 'préfixe',
    'suffix': 'suffixe',
    'phrase': 'locution',
    'proverb': 'proverbe',
    'abbrev': 'abréviation',
    'contraction': 'contraction',
    'masculine': 'masculin',
    'feminine': 'féminin',
    'neuter': 'neutre',
    'common': 'genre commun',
    'singular': 'singulier',
    'plural': 'pluriel',
    'dual': 'duel',
    'first-person': 'première personne',
    'second-person': 'deuxième personne',
    'third-person': 'troisième personne',
    'present': 'présent',
    'past': 'passé',
    'future': 'futur',
    'imperfect': 'imparfait',
    'preterite': 'passé simple',
    'participle': 'participe',
    'infinitive': 'infinitif',
    'gerund': 'gérondif',
    'indicative': 'indicatif',
    'subjunctive': 'subjonctif',
    'conditional': 'conditionnel',
    'imperative': 'impératif',
    'comparative': 'comparatif',
    'superlative': 'superlatif',
    'diminutive': 'diminutif',
    'nominative': 'nominatif',
    'accusative': 'accusatif',
    'genitive': 'génitif',
    'dative': 'datif',
    'definite': 'défini',
    'indefinite': 'indéfini',
    'active': 'actif',
    'passive': 'passif',
    'alternative': 'forme alternative',
  };

  @override
  String get shortcutReaderSection => 'Lecture de livres et de PDF';

  @override
  String get diagramBuilderTitleFlowchart => 'Nouveau logigramme';
  @override
  String get diagramBuilderTitleSequence => 'Nouveau diagramme de séquence';
  @override
  String get diagramBuilderTitlePie => 'Nouveau camembert';
  @override
  String get diagramBuilderTitleMindMap => 'Nouvelle carte mentale';
  @override
  String get diagramBuilderEditTitleMindMap => 'Modifier la carte mentale';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Carte mentale. Sujets : $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Ajouter un sujet sous celui-ci';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Ajouter un sujet à côté de celui-ci';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Supprimer ce sujet ?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Cela supprime aussi les sujets qui en dépendent : $count.';
  @override
  String get diagramBuilderShapePlain => 'Sans contour';
  @override
  String get diagramBuilderShapeCloud => 'Nuage';
  @override
  String get diagramBuilderShapeBang => 'Éclat';
  @override
  String get diagramBuilderTitleGantt => 'Nouveau diagramme de Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Modifier le diagramme de Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Diagramme de Gantt. Tâches : $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Ajoutez une tâche pour voir le diagramme.';
  @override
  String get diagramBuilderAddTask => 'Tâche';
  @override
  String get diagramBuilderAddTaskAfter => 'Ajouter une tâche après celle-ci';
  @override
  String get diagramBuilderTaskStarts => 'Début';
  @override
  String get diagramBuilderTaskEnds => 'Fin';
  @override
  String get diagramBuilderTaskPrevious => 'Quand la précédente se termine';
  @override
  String get diagramBuilderTaskOnDate => 'À une date';
  @override
  String diagramBuilderTaskUntil(String name) => 'Jusqu’au début de : $name';
  @override
  String get diagramBuilderTaskLasts => 'Durée';
  @override
  String get diagramBuilderTaskHours => 'Heures';
  @override
  String get diagramBuilderTaskMinutes => 'Minutes';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Écrivez-la sous la forme $format';
  @override
  String get diagramBuilderTaskProgress => 'Avancement';
  @override
  String get diagramBuilderTaskPlanned => 'Prévue';
  @override
  String get diagramBuilderTaskActive => 'En cours';
  @override
  String get diagramBuilderTaskDone => 'Terminée';
  @override
  String get diagramBuilderTaskCritical => 'Critique';
  @override
  String get diagramBuilderTaskMilestone => 'Jalon';
  @override
  String get diagramBuilderDaysOff => 'Jours chômés';
  @override
  String get diagramBuilderDayOff => 'Date';
  @override
  String get diagramBuilderAxisFormat => 'Dates sur l’axe';
  @override
  String get diagramBuilderTitleTimeline => 'Nouvelle chronologie';
  @override
  String get diagramBuilderEditTitleTimeline => 'Modifier la chronologie';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Chronologie. Périodes : $periods. Événements : $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Ajoutez une période pour voir la chronologie.';
  @override
  String get diagramBuilderAddPeriod => 'Période';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Supprimer cette période ?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Cela supprime aussi ses événements : $count.';
  @override
  String get diagramBuilderTitleState => 'Nouveau diagramme d’états';
  @override
  String get diagramBuilderEditTitleState => 'Modifier le diagramme d’états';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagramme d’états. États : $states. Flèches : $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Ajoutez un état pour voir le diagramme.';
  @override
  String diagramBuilderStatesTab(int count) => 'États $count';
  @override
  String get diagramBuilderAddState => 'État';
  @override
  String get diagramBuilderAddStateAfter => 'Ajouter un état après celui-ci';
  @override
  String get diagramBuilderAddStateBeside =>
      'Ajouter un état à côté de celui-ci';
  @override
  String get diagramBuilderShapeStart => 'Début';
  @override
  String get diagramBuilderShapeEnd => 'Fin';
  @override
  String get diagramBuilderShapeFork => 'Séparation ou réunion';
  @override
  String get diagramBuilderNoStates =>
      'Aucun état pour l’instant. Ajoutez-en un ci-dessous.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Aucune flèche pour l’instant. Reliez deux états avec Flèche.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Supprimer cet état ?';
  @override
  String diagramBuilderGroupStates(int count) => 'États contenus : $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Aucun groupe pour l’instant. Un groupe est un état qui en contient '
      'd’autres.';
  @override
  String diagramBuilderNoteOn(String name) => 'Note sur : $name';
  @override
  String get diagramBuilderClose => 'Fermer';
  @override
  String get diagramBuilderInsert => 'Insérer';
  @override
  String get diagramBuilderDiscardTitle => 'Abandonner ce diagramme ?';
  @override
  String get diagramBuilderDiscardBody =>
      'Ce que vous avez fait ici n’est pas encore dans la note.';
  @override
  String get diagramBuilderDiscard => 'Abandonner';
  @override
  String get diagramBuilderKeepEditing => 'Continuer à modifier';
  @override
  String get diagramBuilderPreviewCaption =>
      'Dessiné par Niman, tel qu’il apparaîtra dans la note';
  @override
  String get diagramBuilderMermaidText => 'Texte Mermaid';
  @override
  String get diagramBuilderFit => 'Ajuster à la vue';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Logigramme. Étapes : $steps. Flèches : $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagramme de séquence. Participants : $participants. Messages et notes '
      ': $items.';
  @override
  String diagramBuilderSummaryPie(int slices) => 'Camembert. Parts : $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Ajoutez une étape pour voir le logigramme.';
  @override
  String get diagramBuilderEmptySequence =>
      'Ajoutez un participant pour voir le diagramme.';
  @override
  String get diagramBuilderEmptyPie =>
      'Ajoutez une part de valeur supérieure à zéro pour voir le camembert.';
  @override
  String get diagramBuilderCannotDraw =>
      'Ce diagramme ne peut pas encore être dessiné.';
  @override
  String get diagramBuilderMore => 'Plus d’actions';
  @override
  String get diagramBuilderDragHandle => 'Glisser pour réorganiser';
  @override
  String get diagramBuilderLabel => 'Libellé';
  @override
  String get diagramBuilderText => 'Texte';
  @override
  String get diagramBuilderFrom => 'De';
  @override
  String get diagramBuilderTo => 'À';
  @override
  String get diagramBuilderTitle => 'Titre';
  @override
  String get diagramBuilderShowValues => 'Afficher les valeurs';
  @override
  String get diagramBuilderSlices => 'Parts';
  @override
  String diagramBuilderTotal(String total) => '$total au total';
  @override
  String get diagramBuilderAddSlice => 'Part';
  @override
  String get diagramBuilderValue => 'Valeur';
  @override
  String get diagramBuilderValueDown => 'Diminuer la valeur';
  @override
  String get diagramBuilderValueUp => 'Augmenter la valeur';
  @override
  String get diagramBuilderValueInvalid =>
      'Saisissez un nombre supérieur à zéro';
  @override
  String get diagramBuilderDirection => 'Direction';
  @override
  String get diagramBuilderDirectionDown => 'Vers le bas';
  @override
  String get diagramBuilderDirectionRight => 'Vers la droite';
  @override
  String get diagramBuilderDirectionUp => 'Vers le haut';
  @override
  String get diagramBuilderDirectionLeft => 'Vers la gauche';
  @override
  String diagramBuilderStepsTab(int count) => 'Étapes $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Flèches $count';
  @override
  String get diagramBuilderAddStep => 'Étape';
  @override
  String get diagramBuilderAddChoice => 'Choix';
  @override
  String get diagramBuilderAddArrow => 'Flèche';
  @override
  String get diagramBuilderShape => 'Forme';
  @override
  String get diagramBuilderShapeBox => 'Rectangle';
  @override
  String get diagramBuilderShapeRounded => 'Rectangle arrondi';
  @override
  String get diagramBuilderShapePill => 'Pilule';
  @override
  String get diagramBuilderShapeChoice => 'Choix';
  @override
  String get diagramBuilderShapeCircle => 'Cercle';
  @override
  String get diagramBuilderNoSteps =>
      'Aucune étape pour l’instant. Ajoutez-en une ci-dessous.';
  @override
  String get diagramBuilderNoArrows =>
      'Aucune flèche pour l’instant. Reliez deux étapes avec Flèche.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Supprimer cette étape ?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Cela supprime aussi les flèches qui la touchent : $arrows.';
  @override
  String get diagramBuilderEdit => 'Modifier';
  @override
  String get diagramBuilderNewArrow => 'Nouvelle flèche';
  @override
  String get diagramBuilderEditArrow => 'Modifier la flèche';
  @override
  String get diagramBuilderSwap => 'Inverser De et À';
  @override
  String get diagramBuilderLine => 'Trait';
  @override
  String get diagramBuilderLineSolid => 'Continu';
  @override
  String get diagramBuilderLineDotted => 'Pointillé';
  @override
  String get diagramBuilderLineThick => 'Épais';
  @override
  String get diagramBuilderLineHidden => 'Masqué';
  @override
  String get diagramBuilderEnds => 'Extrémités';
  @override
  String get diagramBuilderEndsArrow => 'Flèche';
  @override
  String get diagramBuilderEndsBoth => 'Dans les deux sens';
  @override
  String get diagramBuilderEndsNone => 'Aucune';
  @override
  String get diagramBuilderEndsCircle => 'Cercle';
  @override
  String get diagramBuilderEndsCross => 'Croix';
  @override
  String get diagramBuilderArrowAdd => 'Ajouter la flèche';
  @override
  String get diagramBuilderArrowSave => 'Enregistrer';
  @override
  String get diagramBuilderAddAfter => 'Ajouter une étape après celle-ci';
  @override
  String get diagramBuilderAddBeside => 'Ajouter une étape à côté de celle-ci';

  @override
  String get diagramBuilderDrawingTab => 'Dessin';

  @override
  String get diagramBuilderListTab => 'Liste';

  @override
  String get diagramBuilderDragToConnect => 'Glisser pour relier';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Ajouter un participant après celui-ci';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Double cercle';
  @override
  String get diagramBuilderShapeSubroutine => 'Sous-processus';
  @override
  String get diagramBuilderShapeDatabase => 'Base de données';
  @override
  String get diagramBuilderShapeHexagon => 'Hexagone';
  @override
  String get diagramBuilderShapeFlag => 'Drapeau';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Parallélogramme incliné à droite';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallélogramme incliné à gauche';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapèze';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapèze inversé';
  @override
  String get diagramBuilderColour => 'Couleur';
  @override
  String get diagramBuilderColourNone => 'Aucune';
  @override
  String get diagramBuilderColourGrey => 'Gris';
  @override
  String get diagramBuilderColourRed => 'Rouge';
  @override
  String get diagramBuilderColourOrange => 'Orange';
  @override
  String get diagramBuilderColourYellow => 'Jaune';
  @override
  String get diagramBuilderColourGreen => 'Vert';
  @override
  String get diagramBuilderColourTeal => 'Bleu-vert';
  @override
  String get diagramBuilderColourBlue => 'Bleu';
  @override
  String get diagramBuilderColourPurple => 'Violet';
  @override
  String get diagramBuilderColourOther => 'Autre…';
  @override
  String get diagramBuilderColourCustom => 'Personnalisée';
  @override
  String diagramBuilderColourClass(String name) => 'Classe : $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Groupes $count';
  @override
  String get diagramBuilderGroup => 'Groupe';
  @override
  String get diagramBuilderGroupNone => 'Aucun groupe';
  @override
  String get diagramBuilderGroupNew => 'Nouveau groupe';
  @override
  String diagramBuilderGroupSteps(int count) => 'Étapes contenues : $count';
  @override
  String get diagramBuilderNoGroups =>
      'Aucun groupe pour l’instant. Un groupe est un cadre avec un titre '
      'autour de quelques étapes.';
  @override
  String get diagramBuilderDirectionAsChart => 'Comme le diagramme';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Retirer ce groupe ?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Son contenu reste. Les flèches qui touchent le groupe sont aussi '
      'supprimées : $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Supprimer certaines flèches ?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Une flèche ne peut ni toucher un groupe vide, ni relier un groupe à ce '
      'qu’il contient. Flèches à supprimer : $arrows.';
  @override
  String get diagramBuilderKept => 'Conservé tel quel';
  @override
  String diagramBuilderKeptAfter(String name) => 'Après : $name';
  @override
  String get diagramBuilderKeptAtStart => 'Au début';
  @override
  String get diagramBuilderBlock => 'Bloc';
  @override
  String get diagramBuilderBlockAlt => 'Alternatives';
  @override
  String get diagramBuilderBlockOpt => 'Facultatif';
  @override
  String get diagramBuilderBlockLoop => 'Boucle';
  @override
  String get diagramBuilderBlockPar => 'En parallèle';
  @override
  String get diagramBuilderBlockCritical => 'Critique';
  @override
  String get diagramBuilderBlockBreak => 'Interruption';
  @override
  String get diagramBuilderBlockRect => 'Fond coloré';
  @override
  String get diagramBuilderBlockSection => 'Section';
  @override
  String get diagramBuilderBlockAddSection => 'Ajouter une section';
  @override
  String diagramBuilderBlockEnd(String block) => 'Fin du bloc : $block';
  @override
  String get diagramBuilderBlockWrap => 'Mettre dans un bloc';
  @override
  String get diagramBuilderActivationStart => 'Devient actif';
  @override
  String get diagramBuilderActivationEnd => 'N’est plus actif';
  @override
  String get diagramBuilderActivity => 'Activité';
  @override
  String get diagramBuilderActivityNone => 'Aucun changement';
  @override
  String get diagramBuilderActivityReceiver => 'Le destinataire devient actif';
  @override
  String get diagramBuilderActivitySender => 'L’expéditeur n’est plus actif';
  @override
  String get diagramBuilderActivityStray =>
      'Il n’était pas actif ici : d’autres applis Mermaid refusent ce '
      'diagramme.';
  @override
  String get diagramBuilderNumbering => 'Numéros des messages';
  @override
  String get diagramBuilderNumberingOn => 'Affichés à partir d’ici';
  @override
  String get diagramBuilderNumberingOff => 'Masqués à partir d’ici';
  @override
  String get diagramBuilderNumberingStart => 'Premier numéro';
  @override
  String get diagramBuilderNumberingStep => 'Incrément';
  @override
  String get diagramBuilderBox => 'Cadre';
  @override
  String get diagramBuilderBoxNone => 'Aucun cadre';
  @override
  String get diagramBuilderBoxNew => 'Nouveau cadre';
  @override
  String get diagramBuilderParticipants => 'Qui participe';
  @override
  String get diagramBuilderParticipant => 'Participant';
  @override
  String get diagramBuilderActor => 'Acteur';
  @override
  String get diagramBuilderName => 'Nom';
  @override
  String get diagramBuilderMoveLeft => 'Déplacer à gauche';
  @override
  String get diagramBuilderMoveRight => 'Déplacer à droite';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Retirer ce participant ?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Cela retire aussi les messages et notes qui le nomment : $count.';
  @override
  String get diagramBuilderRemove => 'Retirer';
  @override
  String get diagramBuilderMessages => 'Messages, dans l’ordre';
  @override
  String get diagramBuilderNoMessages => 'Aucun message pour l’instant.';
  @override
  String get diagramBuilderAddMessage => 'Message';
  @override
  String get diagramBuilderAddNote => 'Note';
  @override
  String get diagramBuilderReply => 'Réponse';
  @override
  String get diagramBuilderMessageKind => 'Style de flèche';
  @override
  String get diagramBuilderMsgRequest => 'Requête';
  @override
  String get diagramBuilderMsgLine => 'Trait';
  @override
  String get diagramBuilderMsgDashedLine => 'Trait pointillé';
  @override
  String get diagramBuilderMsgCross => 'Croix';
  @override
  String get diagramBuilderMsgDashedCross => 'Croix pointillée';
  @override
  String get diagramBuilderMsgAsync => 'Asynchrone';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asynchrone pointillé';
  @override
  String get diagramBuilderNotePlacement => 'Où';
  @override
  String get diagramBuilderNoteLeft => 'À gauche de';
  @override
  String get diagramBuilderNoteRight => 'À droite de';
  @override
  String get diagramBuilderNoteOver => 'Au-dessus de';
  @override
  String get diagramBuilderNoteAcross => 'Jusqu’à';
  @override
  String get diagramBuilderNoteAcrossNone => 'Un seul';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Modifier le logigramme';
  @override
  String get diagramBuilderEditTitleSequence =>
      'Modifier le diagramme de séquence';
  @override
  String get diagramBuilderEditTitlePie => 'Modifier le camembert';
  @override
  String get diagramBuilderSave => 'Enregistrer';
  @override
  String get diagramEdit => 'Modifier le diagramme';
  @override
  String get diagramEditAsText => 'Modifier en texte';
  @override
  String get diagramSaveImage => 'Enregistrer comme image';
  @override
  String get diagramRefusedTitle => 'Ce diagramme ne peut pas être modifié ici';
  @override
  String diagramRefusedLine(int line, String reason) => 'Ligne $line : $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Ce diagramme compte trop de lignes pour être modifié confortablement '
      'ici. Modifiez-le en texte.';
  @override
  String get diagramRefusedNested =>
      'Ce diagramme se trouve dans une citation ou une liste, où l’éditeur ne '
      'peut pas l’atteindre. Modifiez-le en texte.';
  @override
  String get diagramChangedTitle => 'Le diagramme a changé';
  @override
  String get diagramChangedBody =>
      'Le diagramme de la note n’est pas celui que vous avez ouvert : il a été '
      'modifié entre-temps. Enregistrer écraserait cette modification.';
  @override
  String get diagramChangedAddBelow =>
      'Ajouter dessous comme nouveau diagramme';
  @override
  String get diagramIssueComment =>
      'Il contient un commentaire (une ligne qui commence par %%).';
  @override
  String get diagramIssueDirective => 'Il contient une directive %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Il contient un bloc d’en-tête (---).';
  @override
  String get diagramIssueStyling =>
      'Il contient une ligne de style que l’éditeur ne peut pas relier à ce '
      'qu’elle met en forme (class ou linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Il contient un subgraph que l’éditeur ne peut pas conserver : un nom '
      'déjà utilisé, un subgraph vide visé par une flèche, ou une direction '
      'hors de tout subgraph.';
  @override
  String get diagramIssueBlock =>
      'Il contient un else, and, option ou end qui ne correspond pas à son '
      'bloc.';
  @override
  String get diagramIssueGroup =>
      'Il contient un box vide, ou qui contient autre chose que des '
      'participants côte à côte.';
  @override
  String get diagramIssueLifeline =>
      'Un participant est créé ou détruit en cours de route (create ou '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Il contient un texte d’accessibilité que l’éditeur ne conserve pas.';
  @override
  String get diagramIssueEdge =>
      'Une flèche est écrite dans un style que l’éditeur ne propose pas.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Quelque chose est défini deux fois, de deux façons différentes.';
  @override
  String get diagramIssueMessageArrow =>
      'Un message utilise une flèche que l’éditeur ne propose pas.';
  @override
  String get diagramIssueNotePlacement =>
      'Une note est placée sur des participants d’une façon que l’éditeur ne '
      'propose pas.';
  @override
  String get diagramIssueIdentifier =>
      'Un identifiant ne peut pas être conservé tel quel.';
  @override
  String get diagramIssueValue =>
      'Une part a une valeur qui n’est pas supérieure à zéro.';
  @override
  String get diagramIssueUnknownStatement =>
      'L’éditeur ne connaît pas cette instruction.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid ne peut pas lire cette ligne.';
  @override
  String get diagramIssueWrongKind =>
      'Il n’y a pas de formulaire pour ce type de diagramme.';
  @override
  String get diagramIssueNotEquivalent =>
      'L’éditeur n’a pas pu réécrire ce diagramme exactement tel qu’il est '
      'dessiné.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Nécessite le curseur dans un camembert, un logigramme ou un diagramme '
      'de séquence';
  @override
  String get commandNeedReadsAloud =>
      'Nécessite un appareil capable de lire à voix haute';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Page $page sur $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Pages $first–$last sur $pages · $percent %';
  @override
  String get comicLookTitle => 'Apparence des bandes dessinées';
  @override
  String get comicMoreTooltip => 'Plus pour cette bande dessinée';
  @override
  String get comicProgressHint =>
      'Touchez ou faites glisser pour aller à une page';
  @override
  String get comicAppliesTo => "S'applique à";
  @override
  String get comicScopeThis => 'Cette bande dessinée';
  @override
  String get comicScopeLibrary =>
      'Toutes les bandes dessinées de cette bibliothèque';
  @override
  String get comicScopeDevice =>
      "Toutes les bandes dessinées ouvertes de l'extérieur";
  @override
  String comicScopeThisHint(String name) =>
      "$name : ces choix ne valent qu'ici.";
  @override
  String get comicScopeLibraryHint =>
      'Le point de départ de chaque bande dessinée de cette bibliothèque.';
  @override
  String get comicScopeDeviceHint =>
      "Le point de départ de chaque bande dessinée ouverte depuis l'extérieur "
      "d'une bibliothèque, sur cet appareil.";
  @override
  String get comicModeTitle => 'Lecture';
  @override
  String get comicModePages => 'Une page à la fois';
  @override
  String get comicModeStream => 'Défilement continu';
  @override
  String get comicWidthTitle => 'Largeur des pages';
  @override
  String get comicWidthAutomatic => 'Automatique';
  @override
  String get comicWidthCustom => 'Personnalisée';
  @override
  String get comicWidthWindow => 'Toute la fenêtre';
  @override
  String get comicWidthHint =>
      'Sur un écran plus étroit, les pages le remplissent.';
  @override
  String get comicAxisTitle => 'Les pages tournent';
  @override
  String get comicAxisHorizontal => 'Horizontalement';
  @override
  String get comicAxisVertical => 'Verticalement';
  @override
  String get comicDirectionTitle => 'Sens';
  @override
  String get comicDirectionLtr => 'De gauche à droite';
  @override
  String get comicDirectionRtl => 'De droite à gauche';
  @override
  String get comicSpreadsTitle => 'Doubles pages';
  @override
  String get comicSpreadsNever => 'Jamais';
  @override
  String get comicSpreadsWide => 'Sur grand écran';
  @override
  String get comicSpreadsAlways => 'Toujours';
  @override
  String get comicCoverAloneTitle => 'Couverture seule';
  @override
  String get comicCoverAloneHint =>
      "Décale les paires d'une page, si les doubles pages ne tombent pas "
      'juste.';
  @override
  String get comicRecognisedManga =>
      "Reconnue comme un manga d'après son ComicInfo";
  @override
  String get comicRecognisedWebtoon => 'Reconnue comme un webtoon';
  @override
  String get comicRecognisedStrips => 'Ses pages sont de longues bandes';
  @override
  String get comicUseLibraryLook => "Utiliser l'apparence de la bibliothèque";
  @override
  String get comicUseDeviceLook =>
      "Utiliser l'apparence des bandes dessinées ouvertes de l'extérieur";
  @override
  String get comicLookSubtitle => 'Pages ou défilement, sens, thème';
  @override
  String comicPageLabel(int page) => 'Page $page';
  @override
  String get comicCopyAreaLink => 'Copier le lien vers cette zone';
  @override
  String get annotationPictureHint =>
      "L'image va dans la note, enregistrée dans le dossier des "
      'pièces jointes, avec le lien de retour ici.';
  @override
  String get annotationPictureFailed =>
      "Aucune image n'a pu être créée pour cette annotation.";

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Catalogues';
  @override
  String get shelfYourLibrary => 'votre bibliothèque';
  @override
  String get featureOffCatalogs =>
      'Désactivé : seulement les livres de la bibliothèque';
  @override
  String get shelfAddCatalog => 'Ajouter un catalogue';
  @override
  String get shelfNoCatalogs =>
      "Aucun catalogue pour l'instant. Ajoutez-en un pour parcourir ses "
      'livres.';
  @override
  String get catalogEdit => 'Modifier';
  @override
  String get catalogEditTitle => 'Modifier le catalogue';
  @override
  String get catalogRemove => 'Retirer';
  @override
  String catalogRemoveTitle(String name) => 'Retirer « $name » ?';
  @override
  String get catalogRemoveBody =>
      'Le catalogue est retiré de la bibliothèque sur tous les appareils, et '
      'son mot de passe de celui-ci. Les livres déjà téléchargés restent.';
  @override
  String get catalogAddressLabel => 'Adresse du catalogue';
  @override
  String get catalogName => 'Nom';
  @override
  String get catalogPasswordNote =>
      'Le mot de passe reste sur cet appareil, dans le stockage sécurisé du '
      "système. Le nom, l'adresse et l'utilisateur du catalogue voyagent avec "
      'la bibliothèque : les autres appareils ne demandent que le mot de '
      'passe.';
  @override
  String get catalogTry => 'Essayer';
  @override
  String get catalogAdd => 'Ajouter';
  @override
  String get catalogPlainWarning =>
      "L'adresse est en http:// : le mot de passe et les livres circulent en "
      "clair. C'est acceptable sur un réseau domestique ou un VPN.";
  @override
  String catalogFound(String title) => 'Catalogue OPDS « $title ».';
  @override
  String catalogFoundAccount(String title) =>
      'Catalogue OPDS « $title ». Il demande un utilisateur et un mot de '
      'passe.';
  @override
  String get catalogNeedsCredentials =>
      'Le catalogue demande un utilisateur et un mot de passe.';
  @override
  String get catalogCredentialsRefused =>
      "Le catalogue n'a pas accepté cet utilisateur et ce mot de passe.";
  @override
  String get catalogNotOpds =>
      'Cette adresse répond, mais pas avec un catalogue OPDS.';
  @override
  String get catalogNotFound => "Il n'y a rien à cette adresse.";
  @override
  String get catalogUnreachable => 'Le catalogue est injoignable.';
  @override
  String get catalogAddressEmpty => "Saisissez l'adresse du catalogue.";
  @override
  String get catalogAddressScheme =>
      "L'adresse doit commencer par http:// ou https://.";
  @override
  String get catalogAddressCredentials =>
      "Ne mettez ni utilisateur ni mot de passe dans l'adresse : ils ont "
      'leurs propres champs.';
  @override
  String get catalogAddressInvalid => "Ce n'est pas une adresse web.";
  @override
  String catalogPasswordTitle(String name) => 'Mot de passe de « $name »';
  @override
  String catalogPasswordPrompt(String user) =>
      "Cet appareil n'a pas encore de mot de passe pour $user. Il restera "
      'ici, dans le stockage sécurisé du système.';
  @override
  String get catalogEnterPassword => 'Saisir le mot de passe';
  @override
  String get catalogBack => 'Retour';
  @override
  String get catalogSearchHint => 'Rechercher dans le catalogue';
  @override
  String get catalogEmpty => 'Rien ici.';
  @override
  String get catalogMoreFailed => "La page suivante n'a pas pu être chargée.";
  @override
  String get catalogStateDrm => "Protégé par DRM : Niman ne peut pas l'ouvrir";
  @override
  String get catalogStateNoFormat => 'Aucun format que Niman puisse ouvrir';
  @override
  String catalogDownloading(String percent) => 'Téléchargement $percent %';
  @override
  String get catalogDownloadingUnknown => 'Téléchargement…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => "ne s'ouvre pas dans Niman";
  @override
  String catalogFromCatalog(String name) => 'Du catalogue $name';
  @override
  String get catalogDownloadIntoLibrary => 'Télécharger dans la bibliothèque';
  @override
  String get tabShelf => 'Livres';
  @override
  String get shelfInLibrary => 'Dans la bibliothèque';
  @override
  String shelfFromCatalog(String name) => 'depuis $name';
  @override
  String get shelfFromACatalog => "d'un catalogue";
  @override
  String get shelfReading => 'En cours de lecture';
  @override
  String get shelfAll => 'Tous';
  @override
  String get shelfFound => 'Trouvés';
  @override
  String get shelfUnread => 'Non lus';
  @override
  String get shelfRead => 'Lus';
  @override
  String get shelfComics => 'Bandes dessinées';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'État de lecture';
  @override
  String get shelfRating => 'Note';
  @override
  String get shelfRatingAny => 'Toutes les notes';
  @override
  String get shelfRated => 'Notés';
  @override
  String get shelfUnrated => 'Non notés';
  @override
  String shelfStarsAtLeast(int stars) => '$stars étoiles ou plus';
  @override
  String shelfStars(int stars) =>
      stars == 1 ? '1 étoile sur 5' : '$stars étoiles sur 5';

  @override
  String shelfChapters(int count) => '$count chap.';
  @override
  String get shelfWithReview => 'Avec une critique';
  @override
  String get shelfWithHighlights => 'Avec des surlignages';
  @override
  String get shelfOrigin => 'Origine';
  @override
  String get shelfOriginAny => 'Toute origine';
  @override
  String get shelfInFolderOnly => 'Dans le dossier seulement';
  @override
  String get shelfAuthor => 'Auteur';
  @override
  String get shelfAuthorAny => 'Tous les auteurs';
  @override
  String get shelfSeries => 'Série';
  @override
  String get shelfSeriesAny => 'Toutes les séries';
  @override
  String get shelfFindName => 'Chercher un nom';
  @override
  String get shelfYourRating => 'Votre note';
  @override
  String get shelfRatingHint =>
      "Touchez à nouveau l'étoile choisie pour retirer la note";
  @override
  String get shelfReview => 'Critique';
  @override
  String get shelfReviewHint => "Qu'en avez-vous pensé ?";
  @override
  String get shelfReviewWhere =>
      "Conservée en tête de la note d'annotations du livre";
  @override
  String shelfReadOn(String date) => 'Lu le $date';
  @override
  String get shelfMarkRead => 'Marquer comme lu';
  @override
  String get shelfMarkUnread => 'Marquer comme non lu';
  @override
  String get shelfReadAgain => 'Relire depuis le début';
  @override
  String get shelfBookDetails => 'À propos du livre';
  @override
  String get shelfVerdictFailed => "La note du livre n'a pas pu être écrite";
  @override
  String get shelfSaveCopy => 'Enregistrer une copie…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Échec pour $failed des $total livres';
  @override
  String get shelfTrashOff =>
      'La corbeille est désactivée : un livre supprimé ici ne pourrait pas '
      'être récupéré';
  @override
  String get shelfOpenPlace => 'Ouvrir le passage';
  @override
  String get shelfSearch => 'Rechercher dans les livres';
  @override
  String get shelfSearchHint => 'Titre ou auteur';
  @override
  String get shelfSort => 'Trier par';
  @override
  String get shelfSortLastRead => 'Dernière lecture';
  @override
  String get shelfSortUnread => 'Non lus en premier';
  @override
  String get shelfSortTitle => 'Titre';
  @override
  String get shelfSortAdded => "Date d'ajout";
  @override
  String get shelfSortChapters => 'Chapitres';
  @override
  String get shelfFilters => 'Filtres';
  @override
  String get shelfClearFilters => 'Effacer les filtres';
  @override
  String get shelfNoBooks =>
      "Aucun livre pour l'instant. Les EPUB, les PDF et les bandes dessinées "
      'de la bibliothèque apparaissent ici.';
  @override
  String get shelfNoMatch => 'Aucun livre ne correspond à ces filtres.';
  @override
  String get shelfLoadFailed => "Les livres n'ont pas pu être lus.";
  @override
  String get catalogStorageFull => "Il n'y a plus de place sur cet appareil.";
  @override
  String get catalogStorageFailed =>
      "Impossible d'écrire dans le dossier de la bibliothèque.";
  @override
  String get catalogDownloadNotBook => "Le catalogue n'a pas envoyé de livre.";
  @override
  String catalogDownloadFailed(String title, String reason) =>
      "« $title » n'a pas été téléchargé. $reason";
  @override
  String get booksFolderDefault => 'Livres';
  @override
  String get unknownAuthorFolder => 'Auteur inconnu';
  @override
  String get catalogDownloadFolderTitle => 'Dossier des téléchargements';
  @override
  String get catalogDownloadFolderHint =>
      'Les livres vont ici, un dossier par auteur.';
  @override
  String get catalogReadOnline => 'Lire en ligne';
  @override
  String get catalogPageNotPicture => "Le catalogue n'a pas envoyé d'image.";
  @override
  String get catalogPagesNotListed =>
      "Le catalogue n'a pas envoyé la liste des pages de cette bande dessinée.";
  @override
  String get catalogPublicTitle => 'Catalogues publics';
  @override
  String get catalogPublicAdded => 'Ajouté';
  @override
  String get catalogPublicGutenberg =>
      'Livres gratuits du domaine public, en de nombreuses langues';
  @override
  String get catalogPublicTextos =>
      'Classiques de la littérature gratuits, en espagnol';
  @override
  String get catalogPublicWolneLektury =>
      'Littérature polonaise gratuite et lectures scolaires';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Comment';
  @override
  String get convertWhere => 'Où';
  @override
  String get convertHowBooks => 'Comment, pour les livres';
  @override
  String get convertHowFile => 'Un fichier par note';
  @override
  String get convertHowFileDetail => 'Les sous-dossiers sont conservés';
  @override
  String get convertHowBook => 'Un livre';
  @override
  String get convertHowBookDetail => 'Chaque note est un chapitre';
  @override
  String get convertHowZip => 'Tout dans un zip';
  @override
  String get convertHowZipDetail => 'Un seul fichier à envoyer';
  @override
  String get convertHowOnePdf => 'Un seul PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Chaque note sur une nouvelle page, le sommaire en premier';
  @override
  String get convertReasonPdfTooLarge =>
      'Les notes sont trop volumineuses pour un seul PDF. Faites un zip.';
  @override
  String get convertPerChapterBooks => 'Un dossier par livre';
  @override
  String get convertWhereOutsideFiles =>
      'Dans un nouveau dossier, à l’endroit de votre choix';
  @override
  String get convertWhereOutsideMixed =>
      'Seulement les fichiers des notes ; les livres et les pages deviennent '
      'des notes de la bibliothèque';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Dans $folder · touchez pour changer';
  @override
  String get convertWhereBeside => 'À côté des originaux';
  @override
  String get convertWhereBesideDetail =>
      'Chaque résultat à côté de son fichier';
  @override
  String convertLeftOut(String names) => 'Rien à convertir, ignoré : $names';
  @override
  String convertKindNotes(int n) => 'Notes : $n';
  @override
  String convertKindBooks(int n) => 'Livres : $n';
  @override
  String convertKindPages(int n) => 'Pages web : $n';
  @override
  String get convertOriginalsStay => 'Les originaux restent où ils sont.';
  @override
  String get convertCounting => 'Comptage des notes…';
  @override
  String get convertNoNotes => 'Il n’y a aucune note à convertir ici.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Le fichier n’a pas pu être lu.';
  @override
  String get convertReasonPrint => 'La page n’a pas pu être imprimée.';
  @override
  String get convertReasonOther => 'Un problème est survenu avec ce fichier.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Arrêter';
  @override
  String get convertStopping => 'Arrêt…';
  @override
  String get convertPaused =>
      'En pause tant que l’application est en arrière-plan';
  @override
  String get convertPreparing => 'Préparation…';
  @override
  String get convertBusy => 'Une autre conversion est déjà en cours.';
  @override
  String get convertReportDone => 'Conversion terminée';
  @override
  String get convertReportProblems =>
      'Certains fichiers n’ont pas été convertis';
  @override
  String get convertReportStopped => 'Conversion arrêtée';
  @override
  String get convertReportNone => 'Rien n’a été converti';
  @override
  String convertReportConverted(int n) => 'Convertis : $n';
  @override
  String convertReportIn(String place) => 'Dans $place';
  @override
  String convertReportFailed(int n) => 'Non convertis : $n';
  @override
  String convertReportNotReached(int n) => 'Non traités : $n';
  @override
  String get convertReportDiskFull =>
      'Le disque est plein, le reste n’a donc pas été converti.';
  @override
  String get convertReportNoEngine =>
      'L’imprimante PDF a disparu, le reste n’a donc pas été converti.';
  @override
  String get convertClose => 'Fermer';
  @override
  String get convertNeedsLibrary =>
      'Ouvrez une bibliothèque pour convertir des fichiers.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Échec de la conversion : $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Convertir…';
  @override
  String get convertLibraryCommand => 'Convertir la bibliothèque…';
  @override
  String get convertBookCommand => 'Convertir un livre…';
  @override
  String get convertPageCommand => 'Convertir une page web…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Pièces jointes';
  @override
  String get attachmentsManage => 'Gérer les pièces jointes';
  @override
  String get attachmentsManageSubtitle =>
      'Tous les fichiers de la bibliothèque, avec leur taille et les notes '
      'qui les utilisent';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count fichier, $size' : '$count fichiers, $size';
  @override
  String get attachmentsNone => 'Aucune pièce jointe pour l’instant';
  @override
  String get attachmentsImages => 'Images';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Documents';
  @override
  String get attachmentsOther => 'Autres';
  @override
  String get attachmentsUnused => 'Inutilisés';
  @override
  String get attachmentsDuplicates => 'Doublons';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Utilisé dans $notes note' : 'Utilisé dans $notes notes';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes note' : '$notes notes';
  @override
  String get attachmentNotUsed => 'Non utilisé';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count fichier inutilisé, $size'
      : '$count fichiers inutilisés, $size';
  @override
  String get attachmentsUnusedNone => 'Tous les fichiers sont utilisés';
  @override
  String get attachmentsUnusedWait =>
      'La bibliothèque est encore en cours de lecture. Les fichiers '
      'inutilisés s’afficheront une fois la lecture terminée.';
  @override
  String get attachmentsUnusedBooks =>
      'Les livres, les PDF et les bandes dessinées n’apparaissent jamais ici.';
  @override
  String get attachmentNoUse => 'Aucune utilisation trouvée';
  @override
  String get attachmentsCheckFirst => 'À vérifier';
  @override
  String get attachmentsCheckFirstHint =>
      'Aucun lien ne mène ici, mais une note contient ce nom dans son texte.';
  @override
  String attachmentNamedIn(String note) => 'Mentionné dans $note';
  @override
  String get attachmentNamedInTrash =>
      'Mentionné dans une note de la corbeille';
  @override
  String attachmentsTrashed(int count) => 'Mis à la corbeille : $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Supprimer définitivement $count fichier ($size) ?'
      : 'Supprimer définitivement $count fichiers ($size) ?';
  @override
  String get attachmentsDeleteBody =>
      'La corbeille est désactivée dans cette bibliothèque : ils ne pourront '
      'pas être récupérés. Les anciennes versions des notes ne sont pas '
      'vérifiées : l’une d’elles peut encore les mentionner.';
  @override
  String attachmentsKept(int count) =>
      'Gardés, car quelque chose les utilise : $count';
  @override
  String get attachmentsNotSaved =>
      'Une note ouverte n’a pas pu être enregistrée, rien n’a donc été '
      'déplacé.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups groupe, $size à récupérer'
      : '$groups groupes, $size à récupérer';
  @override
  String get attachmentsDuplicatesHint =>
      'Les fichiers de même taille sont lus et comparés.';
  @override
  String get attachmentsDuplicatesFind => 'Chercher les doublons';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Lecture des fichiers : $done sur $total';
  @override
  String get attachmentsDuplicatesNone => 'Aucun fichier n’est en double';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count fichiers identiques, $size chacun';
  @override
  String get attachmentKeepOne => 'En garder un';
  @override
  String get attachmentsKeepOneHint =>
      'Les notes qui utilisent les autres copies pointeront vers celle que '
      'vous gardez, et les copies iront à la corbeille.';
  @override
  String get attachmentsStayTitle => 'Certaines copies restent';
  @override
  String get attachmentUsedElsewhere => 'Utilisé hors des notes';
  @override
  String get attachmentNameUnsure => 'Son nom ne peut pas être recherché';
  @override
  String get attachmentsUnusedUnread =>
      'Certains fichiers n’ont pas pu être lus : impossible de savoir '
      'lesquels sont inutilisés. Rien n’a été déplacé.';
  @override
  String attachmentFrees(String size) => 'Libère $size';
  @override
  String get attachmentStayLink =>
      'Un lien vers le fichier n’a pas pu être modifié';
  @override
  String get attachmentStayNamed => 'Un texte contient encore son nom';
  @override
  String get attachmentStayChanged => 'Ce n’est plus le même fichier';
  @override
  String get attachmentStayFile => 'Le fichier n’a pas pu être déplacé';
  @override
  String attachmentsUndoLeft(int count) => 'Non rétablis : $count';
  @override
  String attachmentsUnread(int count) => 'Illisibles : $count';

  @override
  String get renameRulesTitle => 'Renommer avec des règles';

  @override
  String get renameRulesHint => 'Les règles s’appliquent de haut en bas.';

  @override
  String get renameRulesRecipe => 'Recette';

  @override
  String get renameRulesRecipeDateFirst => 'Date au début';

  @override
  String get renameRulesRecipeNumbered => 'Numéroter dans l’ordre';

  @override
  String get renameRulesRecipeAuthorFirst => 'Auteur au début';

  @override
  String get renameRulesRecipeNone => 'Aucune règle';

  @override
  String get renameRulesRecipeSave => 'Enregistrer comme recette';

  @override
  String get renameRulesRecipeDelete => 'Supprimer la recette';

  @override
  String get renameRulesRuleClean => 'Nettoyer';

  @override
  String get renameRulesRuleDate => 'Date';

  @override
  String get renameRulesRuleCase => 'Majuscules';

  @override
  String get renameRulesRuleNumber => 'Numérotation';

  @override
  String get renameRulesCleanUnderscores => 'Tirets bas en espaces';

  @override
  String get renameRulesCleanSpaces => 'Espaces en trop';

  @override
  String get renameRulesCleanCopies => 'Le « (1) » des copies';

  @override
  String get renameRulesCleanAccents => 'Accents';

  @override
  String get renameRulesDateFormat => 'L’écrire ainsi';

  @override
  String get renameRulesDateNone => 'L’enlever';

  @override
  String get renameRulesPlace => 'Où';

  @override
  String get renameRulesPlaceStart => 'Au début';

  @override
  String get renameRulesPlaceEnd => 'À la fin';

  @override
  String get renameRulesPlaceStay => 'Là où elle est';

  @override
  String get renameRulesCaseSentence => 'Première lettre en majuscule';

  @override
  String get renameRulesCaseTitle => 'Chaque Mot En Majuscule';

  @override
  String get renameRulesCaseLower => 'tout en minuscules';

  @override
  String get renameRulesCaseUpper => 'TOUT EN MAJUSCULES';

  @override
  String get renameRulesFindBroken =>
      'L’expression est incomplète : la règle attend.';

  @override
  String get renameRulesTooSlow =>
      'L’expression prend trop de temps : modifiez-la.';

  @override
  String get renameRulesNumberFrom => 'Commencer à';

  @override
  String get renameRulesNumberDigits => 'Chiffres';

  @override
  String get renameRulesTwins => 'Si deux fichiers avaient le même nom';

  @override
  String get renameRulesTwinsNumber => 'Ajouter 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Garder l’ancien nom';

  @override
  String get renameRulesTwinNumbered => 'Nom déjà pris : numéroté';

  @override
  String get renameRulesTwinLeft => 'Nom déjà pris : inchangé';

  @override
  String renameRulesLinksFollow(int count) => 'Liens qui suivront : $count';

  @override
  String get renameRulesNothing => 'Aucun nom ne change';

  @override
  String renameRulesDone(int count) => 'Renommés : $count';

  @override
  String get renameRulesUndoAll => 'Tout annuler';

  @override
  String get renameRulesUndone => 'Les noms sont comme avant.';

  @override
  String get renameRulesRules => 'Règles';

  @override
  String get renameRulesExample => 'À partir d’un exemple';

  @override
  String get renameRulesExampleHint =>
      'Écrivez un nom comme vous le voulez : Niman trouve les règles qui '
      'le donnent.';

  @override
  String get renameRulesExampleAnother => 'Un autre exemple';

  @override
  String get renameRulesExampleFound => 'Règles trouvées';

  @override
  String get renameRulesExampleNone =>
      'Aucune règle ne donne ce nom : il ne vaut que pour ce fichier.';

  @override
  String get renameRulesExampleEdit => 'Modifier les règles';

  @override
  String get renameRulesEmpty =>
      'Aucune règle : choisissez une recette ou ajoutez-en une.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Serveur Niman';
  @override
  String get srvPreview =>
      'Le serveur Niman est nouveau : il fonctionne, mais il est encore à '
      'l’essai. Vos fichiers restent comme toujours sur chaque appareil ; '
      'gardez-en une sauvegarde.';
  @override
  String get srvAddress => 'Adresse ou lien';
  @override
  String get srvAddressAbout =>
      'L’adresse de votre propre serveur, ou un lien qu’on vous a donné : une '
      'invitation, ou un lien créé sur un autre de vos appareils.';
  @override
  String get srvContinue => 'Continuer';
  @override
  String get srvSetupAbout =>
      'Ce serveur est nouveau. À son démarrage, il a affiché un code de '
      'configuration : la personne qui le saisit en devient propriétaire.';
  @override
  String get srvSetupCode => 'Code de configuration';
  @override
  String get srvYourName => 'Votre nom, tel que les autres le voient';
  @override
  String get srvRecoverAbout =>
      'Ce serveur est déjà utilisé. Pour entrer avec cet appareil, créez un '
      'lien sur un autre de vos appareils (Synchronisation, « Vos appareils '
      '», « Ajouter un appareil ») ou saisissez ici votre code de '
      'récupération.';
  @override
  String srvInvited(String from, String title) =>
      '$from partage « $title » avec vous';
  @override
  String get srvJoinMerges =>
      'Ce qui est dans cette bibliothèque et ce qui est sur le serveur sont '
      'réunis. Rien n’est supprimé : là où un fichier diffère, vous '
      'choisissez.';
  @override
  String get srvChooseLibrary => 'Quelle bibliothèque';
  @override
  String get srvNewLibrary => 'Cette bibliothèque, nouvelle sur le serveur';
  @override
  String srvCopiedLibrary(String path) =>
      'Une copie de la bibliothèque telle qu’elle était : $path';
  @override
  String get srvRecoveryTitle => 'Code de récupération';
  @override
  String get srvRecoveryBody =>
      'Vos notes sont chiffrées et le serveur ne peut pas les ouvrir. Si vous '
      'perdez tous vos appareils, ce code est le seul moyen de revenir. '
      'Écrivez-le sur papier ; quiconque l’a peut tout lire.';
  @override
  String get srvRecoveryKept => 'Je l’ai noté';
  @override
  String get srvRecoveryAbout =>
      'Le seul moyen de revenir si vous perdez tous vos appareils';
  @override
  String get srvRecoveryMissing =>
      'Pas encore noté : sans lui, perdre vos appareils, c’est perdre ce qui '
      'est sur le serveur';
  @override
  String get srvLinkQr => 'Le lien sous forme de code QR';
  @override
  String get srvRoleOwner => 'Propriétaire';
  @override
  String get srvRoleOwnerAbout => 'Lit, écrit et décide qui d’autre participe';
  @override
  String get srvRoleEditor => 'Peut écrire';
  @override
  String get srvRoleEditorAbout => 'Lit et modifie tout';
  @override
  String get srvRoleReader => 'Peut lire';
  @override
  String get srvRoleReaderAbout => 'Lit, et ne peut rien modifier';
  @override
  String get srvPeople => 'Personnes';
  @override
  String srvYou(String name) => '$name (vous)';
  @override
  String get srvThroughLibrary => 'depuis la bibliothèque';
  @override
  String get srvInvite => 'Inviter quelqu’un';
  @override
  String get srvInviteAbout => 'Un lien pour une personne, valable trois jours';
  @override
  String get srvInviteRole => 'Que peut faire cette personne ?';
  @override
  String srvInviteTitle(String title) => 'Invitation à « $title »';
  @override
  String get srvInviteBody =>
      'Envoyez ce lien à une seule personne : il fonctionne une fois, dans '
      'les trois jours. Il se colle dans Niman, sous Synchronisation, Serveur '
      'Niman.';
  @override
  String get srvChangeRole => 'Changer ce que cette personne peut faire';
  @override
  String srvRemovePersonTitle(String name) => 'Retirer $name ?';
  @override
  String get srvRemovePersonBody =>
      'Cette personne ne reçoit désormais plus rien de nouveau. Ce qui est '
      'déjà sur ses appareils y reste.';
  @override
  String get srvLeave => 'Quitter cette bibliothèque';
  @override
  String get srvLeaveAbout =>
      'Elle ne se synchronise plus avec cet appareil. Vos fichiers restent '
      'ici.';
  @override
  String get srvDevices => 'Vos appareils';
  @override
  String get srvDevicesAbout =>
      'Ajoutez-en un, ou retirez celui que vous avez perdu';
  @override
  String get srvThisDevice => 'Cet appareil';
  @override
  String get srvUnnamedDevice => 'Un appareil sans nom';
  @override
  String srvSeen(String when) => 'Dernière visite : $when';
  @override
  String get srvAddDevice => 'Ajouter un appareil';
  @override
  String get srvAddDeviceAbout =>
      'Un lien pour un autre de vos appareils, valable une demi-heure';
  @override
  String get srvAddDeviceBody =>
      'Ouvrez Niman sur l’autre appareil, sous Synchronisation, Serveur '
      'Niman, et collez ce lien, ou cadrez-le avec l’appareil photo. Il donne '
      'accès à tout ce que vous avez sur le serveur : ne l’envoyez à personne.';
  @override
  String get srvRemoveDevice => 'Retirer cet appareil';
  @override
  String get srvRemoveDeviceBody =>
      'Il ne peut plus se synchroniser, et vos clés changent. Vous recevez un '
      'nouveau code de récupération : l’ancien ne fonctionne plus.';
  @override
  String get srvConnected => 'Connecté';
  @override
  String get srvNotConnected => 'Non connecté';
  @override
  String get srvSharedFolder => 'Dossier partagé';
  @override
  String get srvSharedNote => 'Note partagée';
  @override
  String get srvShareAction => 'Partager…';
  @override
  String get srvShare => 'Partager';
  @override
  String srvShareTitle(String name) => 'Partager « $name » ?';
  @override
  String get srvShareFolderBody =>
      'Il reste à sa place dans votre bibliothèque, avec tout son contenu. '
      'Ensuite, vous invitez des personnes, chacune à lire ou à écrire.';
  @override
  String get srvShareNoteBody =>
      'Elle reste à sa place dans votre bibliothèque, et les images qu’elle '
      'montre l’accompagnent. Ensuite, vous invitez des personnes, chacune à '
      'lire ou à écrire.';
  @override
  String get srvUnshare => 'Ne plus partager';
  @override
  String get srvUnshareAbout =>
      'Toutes les autres personnes perdent l’accès ; ce qu’elles ont déjà sur '
      'leurs appareils y reste. Rien ne change dans votre bibliothèque.';
  @override
  String get srvPage => 'La page du serveur';
  @override
  String get srvPageAbout =>
      'État, statistiques et réglages du serveur, dans le navigateur';
  @override
  String get srvLiveTitle => 'Écrire ensemble en direct';
  @override
  String get srvLiveAbout =>
      'Quand une note est ouverte à deux endroits, chacun voit les lettres et '
      'le curseur de l’autre';
  @override
  String srvLiveWith(String names) => 'Ici en ce moment : $names';
  @override
  String get srvReadOnly => 'Vous pouvez lire cette note, pas la modifier';
  @override
  String get srvPlainTitle => 'Copie lisible sur le serveur';
  @override
  String get srvPlainAbout =>
      'Le serveur écrit aussi les fichiers dans un dossier, à ouvrir et à '
      'sauvegarder. La personne qui gère le serveur peut les lire.';
  @override
  String get srvPlainOff =>
      'Le dossier est supprimé du serveur, et la bibliothèque reçoit une '
      'nouvelle clé.';
  @override
  String get srvVersions => 'Sur le serveur';
  @override
  String get srvVersionsAbout => 'Versions de tous les appareils';
  @override
  String get srvDeleted => 'Supprimés sur le serveur';
  @override
  String get srvDeletedAbout =>
      'Fichiers supprimés depuis n’importe quel appareil, à récupérer';
  @override
  String srvRestored(String path) => 'Restauré : $path';
  @override
  String get srvEraseBody =>
      'Le fichier et toutes ses versions sont supprimés du serveur, et '
      'personne ne peut les récupérer.';
  @override
  String get srvNothing => 'Rien ici';
  @override
  String get srvErrorOffline => 'Le serveur ne répond pas.';
  @override
  String get srvErrorNoAccount =>
      'Le serveur ne connaît pas cet appareil, ou plus.';
  @override
  String get srvErrorLinkGone =>
      'Ce lien a déjà servi, ou il est trop ancien. Demandez-en un autre.';
  @override
  String get srvErrorWrongCode =>
      'Ce code n’est pas valable, ou ne l’est plus.';
  @override
  String get srvErrorWrongRecovery =>
      'Ce n’est pas un code de récupération de ce serveur.';
  @override
  String get srvErrorAlreadySetUp => 'Ce serveur a déjà un propriétaire.';
  @override
  String get srvErrorAlreadyIn => 'Vous y êtes déjà.';
  @override
  String get srvErrorLastOwner =>
      'Il faut au moins un propriétaire. Donnez d’abord ce rôle à quelqu’un '
      'd’autre.';
  @override
  String get srvErrorCreating =>
      'Sur ce serveur, seul son propriétaire peut ajouter des bibliothèques. '
      'Demandez une invitation.';
  @override
  String get srvErrorFull =>
      'La bibliothèque n’a plus d’espace sur le serveur.';
  @override
  String get srvErrorSharedAlready =>
      'Un élément à l’intérieur est déjà partagé. Cessez d’abord de le '
      'partager.';
  @override
  String get srvErrorRights => 'Vous ne pouvez pas faire cela ici.';
  @override
  String get srvErrorVersion =>
      'Les versions de l’application et du serveur sont trop éloignées. '
      'Mettez à jour la plus ancienne.';
  @override
  String get srvErrorNotAServer =>
      'Il n’y a pas de serveur Niman à cette adresse.';
  @override
  String srvErrorOther(String why) => 'Cela n’a pas fonctionné : $why';
  @override
  String get sealTitle => 'Chiffrement sur cet appareil';
  @override
  String get sealAbout =>
      'Les fichiers de cette bibliothèque sont chiffrés sur cet appareil, et '
      'seul Niman les ouvre, avec un mot de passe.';
  @override
  String get sealAboutOthers =>
      'Les autres programmes ne peuvent plus les ouvrir ici, et les noms des '
      'fichiers et des dossiers restent lisibles. Vos autres appareils et le '
      'serveur ne changent pas.';
  @override
  String get sealAboutForget =>
      'Sans le mot de passe, plus personne ne peut ouvrir ces fichiers. '
      'Notez-le.';
  @override
  String get sealAboutLess =>
      'Les widgets ne montrent rien de cette bibliothèque, et les rappels ne '
      'disent pas de quoi il s’agit.';
  @override
  String get sealAgain => 'Le mot de passe à nouveau';
  @override
  String get sealDiffer => 'Les deux mots de passe ne sont pas identiques.';
  @override
  String get sealShort => 'Utilisez au moins 8 caractères.';
  @override
  String get sealWrong => 'Ce n’est pas le mot de passe.';
  @override
  String get sealKeep => 'Ouvrir sans demander sur cet appareil';
  @override
  String get sealKeepAbout =>
      'La clé est conservée par le système. Quiconque peut utiliser cet '
      'appareil peut ouvrir la bibliothèque.';
  @override
  String get sealStart => 'Chiffrer la bibliothèque';
  @override
  String get sealWorking => 'Chiffrement des fichiers';
  @override
  String get sealOpening => 'Suppression du chiffrement';
  @override
  String get sealWait =>
      'Laissez Niman ouvert. En cas d’interruption, rien n’est perdu : cela '
      'reprend à la prochaine ouverture de la bibliothèque.';
  @override
  String sealProgress(String done, String all) => '$done fichiers sur $all';
  @override
  String get sealDone => 'La bibliothèque est chiffrée.';
  @override
  String get sealUndone => 'La bibliothèque n’est plus chiffrée.';
  @override
  String sealLeft(String files) =>
      'Ces fichiers n’ont pas pu être changés et sont comme avant : $files';
  @override
  String sealAsk(String name) => '« $name » est chiffrée';
  @override
  String get sealOthers => 'Autres bibliothèques';
  @override
  String get sealLock => 'Verrouiller maintenant';
  @override
  String get sealLockAbout =>
      'Ferme la bibliothèque, et demande le mot de passe la prochaine fois';
  @override
  String get sealChange => 'Changer le mot de passe';
  @override
  String get sealNew => 'Nouveau mot de passe';
  @override
  String get sealChanged => 'Le mot de passe a été changé.';
  @override
  String get sealStop => 'Supprimer le chiffrement';
  @override
  String get sealStopAbout =>
      'Quiconque peut utiliser cet appareil pourra de nouveau lire les '
      'fichiers.';
  @override
  String get sealReminder => 'Un rappel';
  @override
  String get sealReminderAbout => 'Ouvrez Niman pour le lire.';
  @override
  String get sealCopied =>
      'Ceci est une copie lisible : ce que vous y changez ne revient pas dans '
      'la bibliothèque.';
  @override
  String srvOutside(String files) =>
      'Ses notes montrent des fichiers qui n’y sont pas : $files. Les '
      'personnes avec qui vous le partagez ne les verraient pas.';
  @override
  String get srvBringIn => 'Les y déplacer et partager';
  @override
  String get srvShareWithout => 'Partager sans eux';
  @override
  String srvMoveIn(String folder) =>
      '« $folder » est partagé : toutes les personnes qui y sont verront ce '
      'que vous y déplacez.';
  @override
  String srvMoveOut(String folder) =>
      '« $folder » est partagé : ce que vous en sortez disparaît pour les '
      'personnes avec qui vous le partagez.';
  // End of the sync server.
}
