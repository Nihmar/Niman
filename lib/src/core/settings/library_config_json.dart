/// How a [LibraryConfig] reads from and writes to its JSON object, the
/// one `.niman/settings.json` holds: the known keys, the readers of the
/// values that need more than a type check, and the migration of the
/// legacy keys.
library;

import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show
        EditorKind,
        ExportFolder,
        LinkType,
        LinkUpdate,
        TreeSort,
        TreeView,
        defaultAnnotationsFolder,
        defaultAttachmentsFolder,
        defaultCaptureFolder,
        defaultHighlightColour,
        defaultListFolder,
        defaultProjectsFolder,
        defaultTemplateFolder;
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/opds/catalog/catalog_list.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/search/saved_search.dart';

/// The bool in [raw], or [fallback] when it is anything else.
bool _boolOr(Object? raw, bool fallback) => raw is bool ? raw : fallback;

/// Reads an `enabledEditors` list out of the settings file.
///
/// Unknown names are dropped; an empty or missing list reads back as both
/// editors — the file must never resolve to no editor, and files written
/// before the switch existed offered both.
Set<EditorKind> _enabledEditorsFrom(Object? raw) {
  final kinds = <EditorKind>{};
  if (raw is List) {
    for (final name in raw) {
      for (final kind in EditorKind.values) {
        if (name == kind.name) kinds.add(kind);
      }
    }
  }
  return kinds.isEmpty ? const {EditorKind.source, EditorKind.wysiwyg} : kinds;
}

/// Reads a `todoCollapsedSections` list out of the settings file.
///
/// An absent or malformed value is the default (Done folded); a list is
/// taken as it stands, so an empty one means every section is open. Ids
/// are kept as written, whatever they are: a section a newer build knows
/// is not this build's to drop.
Set<String> _todoCollapsedSectionsFrom(Object? raw) {
  if (raw is! List) return defaultTodoCollapsedSections;
  return <String>{
    for (final id in raw)
      if (id is String && id.isNotEmpty) id,
  };
}

/// The non-empty strings of the list in [raw]; none for anything else.
List<String> _stringsFrom(Object? raw) => raw is List<Object?>
    ? [
        for (final entry in raw)
          if (entry is String && entry.trim().isNotEmpty) entry.trim(),
      ]
    : const [];

/// The #72 rules that do not run in this library, by [LintRule.id], out
/// of the settings file's `lintRulesOff` and `lintRulesOn` lists.
///
/// The file stores what a library changed from the defaults: the rules on
/// by default it turned off, and the ones off by default it turned on. So a
/// rule added in a later build runs, or not, as it ships without a
/// migration — and an unknown id (a rule a newer build wrote, or one since
/// removed) is dropped.
Set<String> _lintRulesOffFrom(Object? off, Object? on) {
  final turnedOff = _ids(off);
  final turnedOn = _ids(on);
  return <String>{
    for (final rule in LintRule.values)
      if (rule.onByDefault
          ? turnedOff.contains(rule.id)
          : !turnedOn.contains(rule.id))
        rule.id,
  };
}

/// The strings of [raw], when it is a list.
Set<String> _ids(Object? raw) => raw is List
    ? <String>{
        for (final id in raw)
          if (id is String) id,
      }
    : const <String>{};

/// Reads a `spellDictionaries` list out of the settings file.
///
/// Accepts the legacy single `spellDictionary` string as well, so an
/// older library opens with its one dictionary selected. Blank and
/// duplicate names are dropped; the order is the selection order.
List<String> _spellDictionariesFrom(Object? raw) {
  final names = switch (raw) {
    final List<Object?> list => [
      for (final name in list)
        if (name is String) name,
    ],
    final String name => [name],
    _ => const <String>[],
  };
  final clean = <String>[];
  for (final name in names) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || clean.contains(trimmed)) continue;
    clean.add(trimmed);
  }
  return clean;
}

/// The keys [LibraryConfig] reads; every other key of the file is kept
/// in [LibraryConfig.extra].
const Set<String> _knownKeys = {
  'trashEnabled',
  'trashAutoEmptyDays',
  'historyVersions',
  'historyIntervalMinutes',
  'quickNotePath',
  'listNoteFolder',
  'templateFolder',
  'attachmentsFolder',
  'annotationsFolder',
  'captureFolder',
  'projectsFolder',
  'booksFolder',
  'highlightColour',
  'pinnedCollapsed',
  'lineNumbers',
  'readableLineLength',
  'typewriter',
  'noteColumnWidth',
  'editorAutofocus',
  'reminderShowTokens',
  'tidyOnClose',
  'deleteCarriesNotes',
  'cascadeChecklist',
  'linkPreview',
  'searchBooks',
  'frontmatterPanel',
  'frontmatterPanelInSource',
  'lintRulesOff',
  'lintRulesOn',
  'treeSort',
  'todoCollapsedSections',
  'savedSearches',
  'renameRecipes',
  'recentSearches',
  'treeView',
  'attachmentsView',
  'treeBoxes',
  'linkType',
  'linkUpdate',
  'exportFolder',
  'weekStart',
  'newItemLocation',
  // Legacy dead-link setting, read never written (#850): the new key
  // takes its value over, and the file must not hand it back as an
  // unknown one to preserve forever.
  'missingNoteLocation',
  'indentWidth',
  'newCardsPerDay',
  'suspendLeeches',
  'editorToolbar',
  'findOptions',
  'convertHtmlOnPaste',
  'smartTypography',
  'uiTextScale',
  'noteTextScale',
  'sourceFont',
  'treeWidth',
  'dockWidth',
  'spellCheck',
  'spellDictionary', // Legacy single-dictionary key (read, never written).
  'spellDictionaries',
  'editorKind',
  // The engine switch, read never written: the unified engine is the
  // only one now (#247), and a file that still carries the key must not
  // have it handed back as an unknown one to preserve forever.
  'markdownEngine',
  'enabledEditors',
  // Legacy preview switch, read never written: the preview is part of
  // the app now, and a file that still carries the key must not have it
  // handed back as an unknown one to preserve forever.
  'previewEnabled',
  'navigation',
  'deviceNavigation',
  'deviceHome',
  'features',
  'featuresReviewed',
  'catalogs',
  'activity',
  'activityGoals',
  'activityDevice',
  ...JournalSettings.keys,
  ...EpubLook.keys,
  ...ComicLook.keys,
};

/// Parses the raw `settings.json` object into a config: the body of
/// [LibraryConfig.fromJsonMap].
LibraryConfig libraryConfigFromJsonMap(Map<String, Object?> json) {
  final extra = <String, Object?>{};
  for (final entry in json.entries) {
    if (!_knownKeys.contains(entry.key)) {
      extra[entry.key] = entry.value;
    }
  }
  final trash = json['trashEnabled'];
  final versions = json['historyVersions'];
  final quick = json['quickNotePath'];
  final folder = json['listNoteFolder'];
  final templates = json['templateFolder'];
  final attachments = json['attachmentsFolder'];
  final annotations = json['annotationsFolder'];
  final captures = json['captureFolder'];
  final projects = json['projectsFolder'];
  final books = json['booksFolder'];
  final highlight = json['highlightColour'];
  return LibraryConfig(
    trashEnabled: switch (trash) {
      final bool enabled => enabled,
      _ => true,
    },
    trashAutoEmptyDays: normalizeTrashAutoEmptyDays(json['trashAutoEmptyDays']),
    historyVersions: normalizeHistoryVersions(versions),
    historyIntervalMinutes: normalizeHistoryIntervalMinutes(
      json['historyIntervalMinutes'],
    ),
    quickNotePath: quick is String ? quick : null,
    listNoteFolder: folder is String
        ? cleanListFolder(folder)
        : defaultListFolder,
    templateFolder: templates is String
        ? cleanTemplateFolder(templates)
        : defaultTemplateFolder,
    attachmentsFolder: attachments is String
        ? cleanAttachmentsFolder(attachments)
        : defaultAttachmentsFolder,
    annotationsFolder: annotations is String
        ? cleanAnnotationsFolder(annotations)
        : defaultAnnotationsFolder,
    captureFolder: captures is String
        ? cleanCaptureFolder(captures)
        : defaultCaptureFolder,
    projectsFolder: projects is String
        ? cleanProjectsFolder(projects)
        : defaultProjectsFolder,
    booksFolder: books is String ? cleanBooksFolder(books) : '',
    highlightColour: highlight is String && highlight.trim().isNotEmpty
        ? highlight.trim()
        : defaultHighlightColour,
    pinnedCollapsed: _boolOr(json['pinnedCollapsed'], false),
    lineNumbers: _boolOr(json['lineNumbers'], true),
    readableLineLength: _boolOr(json['readableLineLength'], true),
    typewriter: _boolOr(json['typewriter'], false),
    noteColumnWidth: normalizeNoteColumnWidth(json['noteColumnWidth']),
    editorAutofocus: _boolOr(json['editorAutofocus'], false),
    reminderShowTokens: _boolOr(json['reminderShowTokens'], false),
    tidyOnClose: _boolOr(json['tidyOnClose'], true),
    deleteCarriesNotes: _boolOr(json['deleteCarriesNotes'], true),
    cascadeChecklist: _boolOr(json['cascadeChecklist'], true),
    linkPreview: _boolOr(json['linkPreview'], true),
    searchBooks: _boolOr(json['searchBooks'], false),
    frontmatterPanel: _boolOr(json['frontmatterPanel'], true),
    frontmatterPanelInSource: _boolOr(json['frontmatterPanelInSource'], true),
    lintRulesOff: _lintRulesOffFrom(json['lintRulesOff'], json['lintRulesOn']),
    // The enum's name is the stored id (#726): a value a later build
    // added reads back as the default here, which is what the setting
    // has always done with an unknown one.
    treeSort: switch (json['treeSort']) {
      final String id => TreeSort.values.firstWhere(
        (sort) => sort.name == id,
        orElse: () => TreeSort.nameAsc,
      ),
      _ => TreeSort.nameAsc,
    },
    todoCollapsedSections: _todoCollapsedSectionsFrom(
      json['todoCollapsedSections'],
    ),
    savedSearches: savedSearchesFrom(json['savedSearches']),
    renameRecipes: RenameRecipe.listFrom(json['renameRecipes']),
    recentSearches: _stringsFrom(json['recentSearches']),
    // The enum's name is the stored id, as the sort's is: an unknown
    // value reads back as the list view (#727).
    treeView: switch (json['treeView']) {
      'grid' => TreeView.grid,
      _ => TreeView.list,
    },
    attachmentsView: switch (json['attachmentsView']) {
      'grid' => TreeView.grid,
      _ => TreeView.list,
    },
    treeBoxes: _boolOr(json['treeBoxes'], false),
    linkType: switch (json['linkType']) {
      'markdown' => LinkType.markdown,
      _ => LinkType.wikilink,
    },
    // The enum's name is the stored id; a file without the key, or with
    // one this build does not know, keeps the rewrite it always had (#848).
    linkUpdate: switch (json['linkUpdate']) {
      'ask' => LinkUpdate.ask,
      'never' => LinkUpdate.never,
      _ => LinkUpdate.automatic,
    },
    exportFolder: ExportFolder.fromName(json['exportFolder']),
    weekStart: WeekStart.fromName(json['weekStart']),
    // The old dead-link setting reads into the new one when the new key
    // is absent (#850); it is never written again.
    newItemLocation:
        newItemLocationFromId(json['newItemLocation']) ??
        newItemLocationFromLegacy(json['missingNoteLocation']),
    indentWidth: normalizeIndentWidth(json['indentWidth']),
    newCardsPerDay: normalizeNewCardsPerDay(json['newCardsPerDay']),
    suspendLeeches: _boolOr(json['suspendLeeches'], false),
    editorToolbar: switch (json['editorToolbar']) {
      final String layout => layout,
      _ => '',
    },
    findOptions: switch (json['findOptions']) {
      final String options => options,
      _ => '',
    },
    convertHtmlOnPaste: _boolOr(json['convertHtmlOnPaste'], false),
    smartTypography: _boolOr(json['smartTypography'], false),
    uiTextScale: normalizeTextScale(json['uiTextScale']),
    noteTextScale: normalizeTextScale(json['noteTextScale']),
    sourceFont: normalizeSourceFont(json['sourceFont']),
    treeWidth: normalizeTreeWidth(json['treeWidth']),
    dockWidth: normalizeDockWidth(json['dockWidth']),
    spellCheck: _boolOr(json['spellCheck'], true),
    // The legacy single-dictionary key migrates to the list.
    spellDictionaries: _spellDictionariesFrom(
      json['spellDictionaries'] ?? json['spellDictionary'],
    ),
    editorKind: switch (json['editorKind']) {
      'wysiwyg' => EditorKind.wysiwyg,
      _ => EditorKind.source,
    },
    // Absent on files written before the switch existed: both editors
    // were offered then (the status row always switched), so both stay
    // on. An empty or all-unknown list reads back the same way — the
    // file must never resolve to no editor.
    enabledEditors: _enabledEditorsFrom(json['enabledEditors']),
    journal: JournalSettings.fromJson(json),
    epubLook: EpubLook.fromJson(json),
    comicLook: ComicLook.fromJson(json),
    navigation: json['navigation'] == null
        ? null
        : NavigationLayout.fromJson(json['navigation']),
    deviceNavigation: json['deviceNavigation'] == null
        ? null
        : NavigationLayout.fromJson(json['deviceNavigation']),
    deviceHome: switch (json['deviceHome']) {
      final Map<Object?, Object?> home => {
        for (final e in home.entries) e.key.toString(): e.value,
      },
      _ => null,
    },
    features: Features.fromJson(json['features']),
    featuresReviewed: _boolOr(json['featuresReviewed'], false),
    catalogs: CatalogList.fromJson(json['catalogs']),
    activity: ActivityChoice.fromJson(json['activity']),
    activityGoals: ActivityGoals.fromJson(json['activityGoals']),
    activityDevice: switch (json['activityDevice']) {
      final String id when id.isNotEmpty => id,
      _ => null,
    },
    extra: extra,
  );
}

/// The JSON object [config] writes: the body of
/// [LibraryConfig.toJsonMap].
Map<String, Object?> libraryConfigToJsonMap(LibraryConfig config) {
  final json = <String, Object?>{
    'trashEnabled': config.trashEnabled,
    'trashAutoEmptyDays': config.trashAutoEmptyDays,
    'historyVersions': config.historyVersions,
    'historyIntervalMinutes': config.historyIntervalMinutes,
    'listNoteFolder': config.listNoteFolder,
    'templateFolder': config.templateFolder,
    'attachmentsFolder': config.attachmentsFolder,
    'annotationsFolder': config.annotationsFolder,
    'captureFolder': config.captureFolder,
    'projectsFolder': config.projectsFolder,
    'highlightColour': config.highlightColour,
    'pinnedCollapsed': config.pinnedCollapsed,
    'lineNumbers': config.lineNumbers,
    'readableLineLength': config.readableLineLength,
    'typewriter': config.typewriter,
    'noteColumnWidth': config.noteColumnWidth,
    'editorAutofocus': config.editorAutofocus,
    'reminderShowTokens': config.reminderShowTokens,
    'tidyOnClose': config.tidyOnClose,
    'deleteCarriesNotes': config.deleteCarriesNotes,
    'cascadeChecklist': config.cascadeChecklist,
    'linkPreview': config.linkPreview,
    'searchBooks': config.searchBooks,
    'frontmatterPanel': config.frontmatterPanel,
    'frontmatterPanelInSource': config.frontmatterPanelInSource,
    'treeSort': config.treeSort.name,
    // Sorted, so the file does not churn on a set rebuilt in another
    // order; written even when empty, which is "all open" rather than
    // the default.
    'todoCollapsedSections': config.todoCollapsedSections.toList()..sort(),
    'treeView': config.treeView.name,
    'attachmentsView': config.attachmentsView.name,
    'treeBoxes': config.treeBoxes,
    'linkType': config.linkType.name,
    'linkUpdate': config.linkUpdate.name,
    'exportFolder': config.exportFolder.name,
    'weekStart': config.weekStart.name,
    'newItemLocation': config.newItemLocation.name,
    'indentWidth': config.indentWidth,
    'newCardsPerDay': config.newCardsPerDay,
    'suspendLeeches': config.suspendLeeches,
    'editorToolbar': config.editorToolbar,
    'findOptions': config.findOptions,
    'convertHtmlOnPaste': config.convertHtmlOnPaste,
    'smartTypography': config.smartTypography,
    'uiTextScale': config.uiTextScale,
    'noteTextScale': config.noteTextScale,
    'sourceFont': config.sourceFont.name,
    'treeWidth': config.treeWidth,
    'dockWidth': config.dockWidth,
    'spellCheck': config.spellCheck,
    'editorKind': config.editorKind.name,
    // Canonical order, so the file does not churn when the set is
    // rebuilt insertion-ordered differently.
    'enabledEditors': [
      for (final kind in EditorKind.values)
        if (config.enabledEditors.contains(kind)) kind.name,
    ],
    ...config.journal.toJson(),
    ...config.epubLook.toJson(),
    ...config.comicLook.toJson(),
  };
  if (config.quickNotePath != null) {
    json['quickNotePath'] = config.quickNotePath;
  }
  // Written only once there is one, so a library that never saves a search
  // keeps its file as it was (#1462).
  if (config.renameRecipes.isNotEmpty) {
    json['renameRecipes'] = [
      for (final recipe in config.renameRecipes) recipe.toJson(),
    ];
  }
  if (config.savedSearches.isNotEmpty) {
    json['savedSearches'] = [
      for (final saved in config.savedSearches) saved.toJson(),
    ];
  }
  if (config.recentSearches.isNotEmpty) {
    json['recentSearches'] = config.recentSearches;
  }
  if (config.spellDictionaries.isNotEmpty) {
    json['spellDictionaries'] = config.spellDictionaries;
  }
  if (config.navigation case final layout?) {
    json['navigation'] = layout.toJson();
  }
  if (config.deviceNavigation case final layout?) {
    json['deviceNavigation'] = layout.toJson();
  }
  if (config.deviceHome case final home?) json['deviceHome'] = home;
  // Only the switches that are off: a library that never opens the
  // screen writes no key, and its file stays as it was.
  final off = config.features.toJson();
  if (off.isNotEmpty) json['features'] = off;
  if (config.featuresReviewed) json['featuresReviewed'] = true;
  // Only when the library has catalogs: one that never adds one keeps its
  // file as it was.
  if (!config.catalogs.isEmpty) json['catalogs'] = config.catalogs.toJson();
  // Only once it was asked, and once this device wrote some.
  if (config.activity case final choice?) json['activity'] = choice.toJson();
  if (!config.activityGoals.isEmpty) {
    json['activityGoals'] = config.activityGoals.toJson();
  }
  if (config.activityDevice case final id?) json['activityDevice'] = id;
  // Only once a download has named it, for the same reason.
  if (config.booksFolder.isNotEmpty) json['booksFolder'] = config.booksFolder;
  // What the library changed from the defaults, in canonical order, so the
  // file does not churn on a set rebuilt insertion-ordered differently.
  final rulesOff = [
    for (final rule in LintRule.values)
      if (rule.onByDefault && config.lintRulesOff.contains(rule.id)) rule.id,
  ];
  if (rulesOff.isNotEmpty) json['lintRulesOff'] = rulesOff;
  final rulesOn = [
    for (final rule in LintRule.values)
      if (!rule.onByDefault && !config.lintRulesOff.contains(rule.id)) rule.id,
  ];
  if (rulesOn.isNotEmpty) json['lintRulesOn'] = rulesOn;
  for (final entry in config.extra.entries) {
    if (_knownKeys.contains(entry.key)) continue;
    json[entry.key] = entry.value;
  }
  return json;
}
