import 'package:flutter/foundation.dart' show listEquals;
import 'package:meta/meta.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_goals.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/settings/device_settings_store.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/json_equality.dart';
import 'package:niman/src/core/settings/library_config_json.dart';
import 'package:niman/src/core/settings/library_config_values.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show
        EditorKind,
        ExportFolder,
        LinkType,
        LinkUpdate,
        SourceFont,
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

export 'package:niman/src/core/settings/library_config_store.dart';
export 'package:niman/src/core/settings/library_config_values.dart';

/// The per-library settings, stored in the library folder itself as
/// `<library>/.niman/settings.json` (T-ML-01, T-ML-10).
///
/// A library is a self-describing folder: these settings travel with it,
/// survive a sync, and can be read and fixed in any editor — the same
/// bargain the notes get. Keys this build does not understand are preserved
/// on read and written back untouched, so a newer build's settings survive
/// an older one opening the library.
///
/// One model, two homes. The settings that shape the library — its
/// trash, history, folders, links, indentation, quick note, reminder
/// markers, tidying on close, dictionaries — are written to that file and
/// travel with it. The ones that describe this screen and this person
/// ([deviceKeys]: the tree's width and order, the text scale, the editor
/// and its toggles, the books' look) are kept on the device, per library,
/// by a [DeviceSettingsStore]: a
/// width set on a desktop means nothing on a phone, and every tweak of
/// one used to rewrite the shared file and sync it everywhere. There is
/// no notion of a library "overriding" the app — a library simply has its
/// own answers, seeded from the defaults the first time it is opened.
/// What stays app-wide is what does not depend on the library at all: the
/// language and the debug switch.
@immutable
final class LibraryConfig {
  /// Creates a library config. [extra] holds keys this build does not
  /// understand, preserved verbatim.
  const new({
    required this.trashEnabled,
    required this.historyVersions,
    required this.quickNotePath,
    required this.listNoteFolder,
    this.trashAutoEmptyDays = trashAutoEmptyOff,
    this.historyIntervalMinutes = defaultHistoryIntervalMinutes,
    this.templateFolder = defaultTemplateFolder,
    this.attachmentsFolder = defaultAttachmentsFolder,
    this.annotationsFolder = defaultAnnotationsFolder,
    this.captureFolder = defaultCaptureFolder,
    this.projectsFolder = defaultProjectsFolder,
    this.booksFolder = '',
    this.highlightColour = defaultHighlightColour,
    this.pinnedCollapsed = false,
    this.lineNumbers = true,
    this.readableLineLength = true,
    this.typewriter = false,
    this.noteColumnWidth = defaultNoteColumnWidth,
    this.editorAutofocus = false,
    this.reminderShowTokens = false,
    this.tidyOnClose = true,
    this.deleteCarriesNotes = true,
    this.cascadeChecklist = true,
    this.linkPreview = true,
    this.searchBooks = false,
    this.frontmatterPanel = true,
    this.frontmatterPanelInSource = true,
    this.lintRulesOff = LintRule.offByDefaultIds,
    this.treeSort = TreeSort.nameAsc,
    this.todoCollapsedSections = defaultTodoCollapsedSections,
    this.savedSearches = const <SavedSearch>[],
    this.renameRecipes = const <RenameRecipe>[],
    this.recentSearches = const <String>[],
    this.treeView = TreeView.list,
    this.attachmentsView = TreeView.list,
    this.treeBoxes = false,
    this.linkType = LinkType.wikilink,
    this.linkUpdate = LinkUpdate.automatic,
    this.exportFolder = ExportFolder.system,
    this.weekStart = WeekStart.system,
    this.newItemLocation = NewItemLocation.openNoteFolder,
    this.indentWidth = defaultIndentWidth,
    this.newCardsPerDay = defaultNewCardsPerDay,
    this.suspendLeeches = false,
    this.editorToolbar = '',
    this.findOptions = '',
    this.convertHtmlOnPaste = false,
    this.smartTypography = false,
    this.uiTextScale = defaultTextScale,
    this.noteTextScale = defaultTextScale,
    this.sourceFont = defaultSourceFont,
    this.treeWidth = defaultTreeWidth,
    this.dockWidth = defaultDockWidth,
    this.spellCheck = true,
    this.spellDictionaries = const <String>[],
    this.editorKind = EditorKind.source,
    this.enabledEditors = const {EditorKind.source, EditorKind.wysiwyg},
    this.journal = const JournalSettings(),
    this.epubLook = const EpubLook(),
    this.comicLook = const ComicLook(),
    this.navigation,
    this.deviceNavigation,
    this.deviceHome,
    this.features = const Features(),
    this.featuresReviewed = false,
    this.catalogs = const CatalogList(),
    this.activity,
    this.activityGoals = const ActivityGoals(),
    this.activityDevice,
    this.extra = const {},
  });

  /// Parses the raw `settings.json` object into a config.
  ///
  /// Wrong-type known keys fall back to their defaults, an out-of-range
  /// `historyVersions` with them, and `listNoteFolder` is sanitized the
  /// way the setter sanitizes it; every other key goes into
  /// [LibraryConfig.extra].
  factory fromJsonMap(Map<String, Object?> json) =>
      libraryConfigFromJsonMap(json);

  /// The settings of a fresh library: trash enabled, 10 history versions,
  /// the default quick note at the root, list notes in `Lists`, templates
  /// in `Templates`, attachments in `assets`.
  static const LibraryConfig defaults = LibraryConfig(
    trashEnabled: true,
    historyVersions: defaultHistoryVersions,
    quickNotePath: null,
    listNoteFolder: defaultListFolder,
  );

  /// Whether deletes move notes into `.trash/` (default true).
  final bool trashEnabled;

  /// How many days an item may sit in `.trash/` before the automatic
  /// empty deletes it for good; [trashAutoEmptyOff] (the default) never
  /// deletes anything (issue #79).
  final int trashAutoEmptyDays;

  /// The number of kept `.history/` versions (default 10), in
  /// [minHistoryVersions] .. [maxHistoryVersions] when it came from the
  /// file.
  final int historyVersions;

  /// The least minutes between two history versions taken while editing
  /// (default 5); an editing session's first save and a restore always
  /// take one.
  final int historyIntervalMinutes;

  /// The user-chosen quick note (library-relative path), or null when the
  /// default `Quick note.md` at the library root is used.
  final String? quickNotePath;

  /// The folder (library-relative) holding the list notes.
  final String listNoteFolder;

  /// The folder (library-relative) holding the note templates.
  final String templateFolder;

  /// The folder (library-relative) holding the attachments: editor images
  /// and voice-note clips, copied in and linked (issue #56).
  final String attachmentsFolder;

  /// The folder (library-relative) where a note annotating a PDF or a book
  /// is made, when the file has none yet (#284).
  final String annotationsFolder;

  /// The folder (library-relative) a web page or a quote captured as a
  /// new note goes in unless another is picked for it.
  final String captureFolder;

  /// The folder new projects are made in (#1590).
  final String projectsFolder;

  /// The folder (library-relative) the books downloaded from a catalog go in,
  /// each under a folder of its author's name (#1521). Empty until the first
  /// download names it: the default is the app's language's, so the file
  /// keeps none until the user's device has said one.
  final String booksFolder;

  /// The colour a passage is highlighted in (#626): the one last chosen,
  /// by its id — `yellow`, `green`, `blue`, `pink`.
  final String highlightColour;

  /// Whether the tree's pinned section is rolled up (default false).
  final bool pinnedCollapsed;

  /// Whether the editor shows the row-number column (default true).
  final bool lineNumbers;

  /// Whether a note's text keeps to a centred column instead of the full
  /// width of its pane (default true, #171).
  final bool readableLineLength;

  /// Whether the line being written keeps to the middle of the editor
  /// (typewriter mode, #70; default false).
  final bool typewriter;

  /// The width of that column's text, in logical pixels (default
  /// [defaultNoteColumnWidth]). A pane narrower than it is the column.
  final double noteColumnWidth;

  /// Whether opening a note raises the keyboard (default false).
  final bool editorAutofocus;

  /// Whether a reminder's notification keeps the `+project`, `@context`
  /// and `#tag` markers (default false).
  final bool reminderShowTokens;

  /// Whether a note edited and then closed has its Markdown tidied, as
  /// the "Tidy the Markdown" command does (default true). Library-wide:
  /// it decides how the library's files are written, so it travels with
  /// them.
  final bool tidyOnClose;

  /// Whether the delete of a file or folder takes its own notes
  /// (companions, an OCR sidecar) along by default (#717): which of the
  /// question's two actions is emphasised, remembered from the last
  /// answer. The notes are never taken silently — the question is still
  /// asked.
  final bool deleteCarriesNotes;

  /// Whether ticking a checklist item also ticks the tasks nested under it
  /// (default true, #326). Library-wide, and one-way: clearing a parent
  /// leaves its children as they are.
  final bool cascadeChecklist;

  /// Whether hovering a link previews the note it points at (default true,
  /// #846): a card at the pointer in the read view, with Ctrl (⌘) held in the
  /// editor, and a sheet from a long press on a touch screen.
  final bool linkPreview;

  /// Whether the text of the library's PDFs and EPUBs is searched (#1510):
  /// off by default, since reading a shelf takes minutes to hours. The words
  /// are kept in a file of their own on each device, made while this is on
  /// and deleted when it goes off; the switch travels with the library.
  final bool searchBooks;

  /// Whether a note's leading frontmatter is drawn as the properties panel
  /// above it (default true, #157).
  ///
  /// Off, the note is its own text everywhere and no panel stands over it.
  /// On, the panel is the note's head: closed until it is opened, one row of
  /// chrome while it is closed, and scrolled off with the note's first lines.
  final bool frontmatterPanel;

  /// Whether that panel stands over the note in source mode too (default
  /// true), where the block it draws is on screen as text. It says nothing
  /// while [frontmatterPanel] is off.
  final bool frontmatterPanelInSource;

  /// The #72 rules that do not run in this library, by [LintRule.id].
  ///
  /// The file stores only what the library changed from the defaults: a
  /// rule added in a later build runs, or not, as it ships without a
  /// migration, and an id a newer build wrote is dropped on read. The
  /// default is [LintRule.offByDefaultIds]: every rule runs but the ones
  /// off until a library turns them on.
  final Set<String> lintRulesOff;

  /// The tree's sort order (default [TreeSort.nameAsc]).
  final TreeSort treeSort;

  /// The todo list's sections folded on this device, by section id (#1003).
  ///
  /// Kept on the device ([deviceKeys]) like the view the Files pane takes:
  /// a phone folds what a wide window leaves open. Done starts folded
  /// ([defaultTodoCollapsedSections]); an empty set means every section is
  /// open.
  final Set<String> todoCollapsedSections;

  /// The searches saved in the library (#1462), in the order Search lists
  /// them: query texts, each with an optional name. Library-wide, so they
  /// travel with the folder and the sync.
  final List<SavedSearch> savedSearches;

  /// The recipes of rename rules (`renameRecipes`).
  final List<RenameRecipe> renameRecipes;

  /// The searches last meant on this device (#1462), newest first, at most
  /// `recentSearchLimit` of them ([deviceKeys]): what one device looked for
  /// is not a fact about the library.
  final List<String> recentSearches;

  /// How the Files pane shows a folder, the tree or the grid (default
  /// [TreeView.list], #727).
  ///
  /// Kept on the device ([deviceKeys]): a wide window wants the grid, a
  /// phone the tree it always had, and a library opened on both keeps an
  /// answer per screen.
  final TreeView treeView;

  /// How the attachment manager shows the files, a list or a grid of pictures
  /// (default [TreeView.list], #1580). Kept on the device ([deviceKeys]), as
  /// [treeView] is.
  final TreeView attachmentsView;

  /// Whether the Files list shows a check box at the end of every row, on a
  /// desktop (default false, #1549): a click on the box marks the row, and a
  /// click on the row opens it and leaves the marks. Kept on the device: it
  /// is a mouse's setting, and a phone has the selection instead.
  final bool treeBoxes;

  /// What the editor's link button inserts (default a wikilink).
  final LinkType linkType;

  /// What a rename or a move does to the links pointing at what moved
  /// (default: rewrite them, as it always has, #848).
  final LinkUpdate linkUpdate;

  /// Where an export's save dialog opens (#1286): wherever the system opens
  /// it, by default, or the library's own folder.
  final ExportFolder exportFolder;

  /// The day the calendars start the week on (#566): the system's by
  /// default; a library sets one for every device it is opened on.
  final WeekStart weekStart;

  /// Where new notes and folders go when no folder is named (default the
  /// folder of the open note, issue #850; it absorbed the dead-link
  /// setting `missingNoteLocation` of issue #78).
  final NewItemLocation newItemLocation;

  /// Spaces added per indent level (default 2).
  final int indentWidth;

  /// The new flashcards each deck shows per day (default 20, 0 = none,
  /// #533).
  final int newCardsPerDay;

  /// Whether a card forgotten too often (a leech) is suspended as it is
  /// marked (default off, #1484).
  final bool suspendLeeches;

  /// The arranged editor toolbar; empty means the shipped one.
  final String editorToolbar;

  /// The find bar's toggles that are on, as `FindOptions.encode` writes them
  /// (#1394); empty when none is.
  final String findOptions;

  /// Whether a plain paste whose clipboard carries a web page's HTML goes in
  /// as Markdown (#1397), and Paste as Markdown pastes the plain text. Off by
  /// default; kept on the device, since what a clipboard holds is the
  /// device's.
  final bool convertHtmlOnPaste;

  /// Whether typing replaces straight quotes with typographic ones by the
  /// note's language, `--` with an en dash, `---` with an em dash and `...`
  /// with an ellipsis (#1469). Off by default; library-wide.
  final bool smartTypography;

  /// How much larger than shipped the interface text is (default 1.0).
  ///
  /// Per library rather than per install (user, 2026-09-09): the size a
  /// library wants to be read at is a property of what is in it, and a
  /// library read on a tablet and on a phone wants the same text on both.
  final double uiTextScale;

  /// How much larger than shipped the note text is, in the editor and in
  /// the preview alike (default 1.0).
  final double noteTextScale;

  /// The face the source editor is set in (default [defaultSourceFont], the
  /// monospace face it shipped with, issue #259).
  ///
  /// The read view and `live` are drawn in the note's own face whatever this
  /// says: only the source pane, which is read as text, changes.
  ///
  /// Kept on the device ([deviceKeys]), like the note's text size it sits
  /// under: the face a screen reads a file in is that screen's own answer,
  /// and the folder travels between a phone and a desktop.
  final SourceFont sourceFont;

  /// The tree pane's width in logical pixels (default
  /// [defaultTreeWidth]), dragged on wide screens.
  final double treeWidth;

  /// The right dock's width in logical pixels (default
  /// [defaultDockWidth]), dragged on wide screens (#297).
  final double dockWidth;

  /// Whether the editor underlines misspelled words (default true).
  final bool spellCheck;

  /// The hunspell dictionaries the spell checker uses (`<name>`s found
  /// on the machine), in selection order. Empty means the locale's default.
  /// Several are checked at once, a word passing when any of them knows it
  /// (T-PP-09, revised).
  final List<String> spellDictionaries;

  /// Which editor this library writes in (default source).
  final EditorKind editorKind;

  /// Which editors the library offers (default both): the settings screen
  /// enables source, WYSIWYG, or both, never none; the note's status row
  /// switches between them only when both are enabled.
  final Set<EditorKind> enabledEditors;

  /// The journal's settings (#7).
  final JournalSettings journal;

  /// How the library's books look (#280).
  final EpubLook epubLook;

  /// How the library's comics look and read (#1420).
  final ComicLook comicLook;

  /// The navigation's order and hidden destinations (#536), as the
  /// library keeps them for every device; null is the defaults.
  final NavigationLayout? navigation;

  /// This device's own navigation ([deviceKeys]), set by *Only on this
  /// device*; while it is there it wins over [navigation].
  final NavigationLayout? deviceNavigation;

  /// This device's own Home (#535), set by *Only on this device*: the
  /// object `.niman/home.json` would hold (`HomeLayout`). While it is there
  /// it wins over the file.
  final Map<String, Object?>? deviceHome;

  /// Which of the library's features are on (#1109); every one when the
  /// file has no `features` key.
  final Features features;

  /// Whether the Features introduction has been seen in this library; false
  /// when the file does not say.
  final bool featuresReviewed;

  /// The library's OPDS catalogs (#1520): their names, addresses and user
  /// names, which travel with the library; the passwords stay on the device.
  final CatalogList catalogs;

  /// What the library records of its activity (#1576); null until it was
  /// asked. The library's, since the record travels with it.
  final ActivityChoice? activity;

  /// The library's goals (#1578), each off until it is set.
  final ActivityGoals activityGoals;

  /// The id this device writes its part of the activity record under
  /// ([deviceKeys]): random, made at the first write, and saying nothing of
  /// the machine. Null until then.
  final String? activityDevice;

  /// Keys this build does not understand, preserved verbatim.
  final Map<String, Object?> extra;

  /// A copy with the given fields replaced.
  LibraryConfig copyWith({
    bool? trashEnabled,
    int? trashAutoEmptyDays,
    int? historyVersions,
    int? historyIntervalMinutes,
    String? quickNotePath,
    bool clearQuickNotePath = false,
    String? listNoteFolder,
    String? templateFolder,
    String? attachmentsFolder,
    String? annotationsFolder,
    String? captureFolder,
    String? projectsFolder,
    String? booksFolder,
    String? highlightColour,
    bool? pinnedCollapsed,
    bool? lineNumbers,
    bool? readableLineLength,
    bool? typewriter,
    double? noteColumnWidth,
    bool? editorAutofocus,
    bool? reminderShowTokens,
    bool? tidyOnClose,
    bool? deleteCarriesNotes,
    bool? cascadeChecklist,
    bool? linkPreview,
    bool? searchBooks,
    bool? frontmatterPanel,
    bool? frontmatterPanelInSource,
    Set<String>? lintRulesOff,
    TreeSort? treeSort,
    Set<String>? todoCollapsedSections,
    List<SavedSearch>? savedSearches,
    List<RenameRecipe>? renameRecipes,
    List<String>? recentSearches,
    TreeView? treeView,
    TreeView? attachmentsView,
    bool? treeBoxes,
    LinkType? linkType,
    LinkUpdate? linkUpdate,
    ExportFolder? exportFolder,
    WeekStart? weekStart,
    NewItemLocation? newItemLocation,
    int? indentWidth,
    int? newCardsPerDay,
    bool? suspendLeeches,
    String? editorToolbar,
    String? findOptions,
    bool? convertHtmlOnPaste,
    bool? smartTypography,
    double? uiTextScale,
    double? noteTextScale,
    SourceFont? sourceFont,
    double? treeWidth,
    double? dockWidth,
    bool? spellCheck,
    List<String>? spellDictionaries,
    EditorKind? editorKind,
    Set<EditorKind>? enabledEditors,
    JournalSettings? journal,
    EpubLook? epubLook,
    ComicLook? comicLook,
    NavigationLayout? navigation,
    NavigationLayout? deviceNavigation,
    bool clearDeviceNavigation = false,
    Map<String, Object?>? deviceHome,
    bool clearDeviceHome = false,
    Features? features,
    bool? featuresReviewed,
    CatalogList? catalogs,
    ActivityChoice? activity,
    ActivityGoals? activityGoals,
    String? activityDevice,
  }) {
    return LibraryConfig(
      trashEnabled: trashEnabled ?? this.trashEnabled,
      trashAutoEmptyDays: trashAutoEmptyDays ?? this.trashAutoEmptyDays,
      historyVersions: historyVersions ?? this.historyVersions,
      historyIntervalMinutes:
          historyIntervalMinutes ?? this.historyIntervalMinutes,
      quickNotePath: clearQuickNotePath
          ? null
          : quickNotePath ?? this.quickNotePath,
      listNoteFolder: listNoteFolder ?? this.listNoteFolder,
      templateFolder: templateFolder ?? this.templateFolder,
      attachmentsFolder: attachmentsFolder ?? this.attachmentsFolder,
      annotationsFolder: annotationsFolder ?? this.annotationsFolder,
      captureFolder: captureFolder ?? this.captureFolder,
      projectsFolder: projectsFolder ?? this.projectsFolder,
      booksFolder: booksFolder ?? this.booksFolder,
      highlightColour: highlightColour ?? this.highlightColour,
      pinnedCollapsed: pinnedCollapsed ?? this.pinnedCollapsed,
      lineNumbers: lineNumbers ?? this.lineNumbers,
      readableLineLength: readableLineLength ?? this.readableLineLength,
      typewriter: typewriter ?? this.typewriter,
      noteColumnWidth: noteColumnWidth ?? this.noteColumnWidth,
      editorAutofocus: editorAutofocus ?? this.editorAutofocus,
      reminderShowTokens: reminderShowTokens ?? this.reminderShowTokens,
      tidyOnClose: tidyOnClose ?? this.tidyOnClose,
      deleteCarriesNotes: deleteCarriesNotes ?? this.deleteCarriesNotes,
      cascadeChecklist: cascadeChecklist ?? this.cascadeChecklist,
      linkPreview: linkPreview ?? this.linkPreview,
      searchBooks: searchBooks ?? this.searchBooks,
      frontmatterPanel: frontmatterPanel ?? this.frontmatterPanel,
      frontmatterPanelInSource:
          frontmatterPanelInSource ?? this.frontmatterPanelInSource,
      lintRulesOff: lintRulesOff ?? this.lintRulesOff,
      treeSort: treeSort ?? this.treeSort,
      todoCollapsedSections:
          todoCollapsedSections ?? this.todoCollapsedSections,
      savedSearches: savedSearches ?? this.savedSearches,
      renameRecipes: renameRecipes ?? this.renameRecipes,
      recentSearches: recentSearches ?? this.recentSearches,
      treeView: treeView ?? this.treeView,
      attachmentsView: attachmentsView ?? this.attachmentsView,
      treeBoxes: treeBoxes ?? this.treeBoxes,
      linkType: linkType ?? this.linkType,
      linkUpdate: linkUpdate ?? this.linkUpdate,
      exportFolder: exportFolder ?? this.exportFolder,
      weekStart: weekStart ?? this.weekStart,
      newItemLocation: newItemLocation ?? this.newItemLocation,
      indentWidth: indentWidth ?? this.indentWidth,
      newCardsPerDay: newCardsPerDay ?? this.newCardsPerDay,
      suspendLeeches: suspendLeeches ?? this.suspendLeeches,
      editorToolbar: editorToolbar ?? this.editorToolbar,
      findOptions: findOptions ?? this.findOptions,
      convertHtmlOnPaste: convertHtmlOnPaste ?? this.convertHtmlOnPaste,
      smartTypography: smartTypography ?? this.smartTypography,
      uiTextScale: uiTextScale ?? this.uiTextScale,
      noteTextScale: noteTextScale ?? this.noteTextScale,
      sourceFont: sourceFont ?? this.sourceFont,
      treeWidth: treeWidth ?? this.treeWidth,
      dockWidth: dockWidth ?? this.dockWidth,
      spellCheck: spellCheck ?? this.spellCheck,
      spellDictionaries: spellDictionaries ?? this.spellDictionaries,
      editorKind: editorKind ?? this.editorKind,
      enabledEditors: enabledEditors ?? this.enabledEditors,
      journal: journal ?? this.journal,
      epubLook: epubLook ?? this.epubLook,
      comicLook: comicLook ?? this.comicLook,
      navigation: navigation ?? this.navigation,
      deviceNavigation: clearDeviceNavigation
          ? null
          : deviceNavigation ?? this.deviceNavigation,
      deviceHome: clearDeviceHome ? null : deviceHome ?? this.deviceHome,
      features: features ?? this.features,
      featuresReviewed: featuresReviewed ?? this.featuresReviewed,
      catalogs: catalogs ?? this.catalogs,
      activity: activity ?? this.activity,
      activityGoals: activityGoals ?? this.activityGoals,
      activityDevice: activityDevice ?? this.activityDevice,
      extra: extra,
    );
  }

  /// This config with every library-relative path that pointed at the item
  /// that moved from [from] to [to] rewritten (#506): the quick note, the
  /// list, template, attachments, annotations and capture folders, and the
  /// journal's own folder and template.
  ///
  /// A folder carries everything under it; a note only itself. A config
  /// nothing pointed to comes back equal, so the write is skipped and the
  /// settings file is not churned.
  LibraryConfig renamed(String from, String to, {required bool isDir}) {
    String rewrite(String value) =>
        pathAfterMove(value, from, to, isDir: isDir) ?? value;
    return copyWith(
      quickNotePath: pathAfterMove(quickNotePath, from, to, isDir: isDir),
      listNoteFolder: rewrite(listNoteFolder),
      templateFolder: rewrite(templateFolder),
      attachmentsFolder: rewrite(attachmentsFolder),
      annotationsFolder: rewrite(annotationsFolder),
      captureFolder: rewrite(captureFolder),
      projectsFolder: rewrite(projectsFolder),
      booksFolder: rewrite(booksFolder),
      journal: journal.copyWith(
        folder: rewrite(journal.folder),
        template: pathAfterMove(journal.template, from, to, isDir: isDir),
      ),
    );
  }

  /// The keys kept on the device rather than in `settings.json`.
  static const Set<String> deviceKeys = {
    'pinnedCollapsed',
    'lineNumbers',
    'readableLineLength',
    'typewriter',
    'noteColumnWidth',
    'editorAutofocus',
    'treeSort',
    'todoCollapsedSections',
    'recentSearches',
    'treeView',
    'attachmentsView',
    'treeBoxes',
    'editorToolbar',
    'findOptions',
    'convertHtmlOnPaste',
    'uiTextScale',
    'noteTextScale',
    'sourceFont',
    'treeWidth',
    'dockWidth',
    'spellCheck',
    'editorKind',
    'enabledEditors',
    'deviceNavigation',
    'deviceHome',
    'activityDevice',
    ...EpubLook.keys,
    ...ComicLook.keys,
  };

  /// The device keys for the two editor settings, as the file spells
  /// them, for the first-open seed the welcome's answer gives (#266).
  ///
  /// Built here rather than in `core/welcome.dart` so the JSON names and
  /// the enum spelling live with the serialization they belong to.
  static Map<String, Object?> editorDeviceKeys({
    required EditorKind kind,
    required Set<EditorKind> enabled,
  }) {
    return {
      'editorKind': kind.name,
      'enabledEditors': [
        for (final option in EditorKind.values)
          if (enabled.contains(option)) option.name,
      ],
    };
  }

  /// What `settings.json` holds: [toJsonMap] without the [deviceKeys].
  Map<String, Object?> libraryJsonMap() => {
    for (final entry in toJsonMap().entries)
      if (!deviceKeys.contains(entry.key)) entry.key: entry.value,
  };

  /// What the device keeps: the [deviceKeys] of [toJsonMap].
  Map<String, Object?> deviceJsonMap() => {
    for (final entry in toJsonMap().entries)
      if (deviceKeys.contains(entry.key)) entry.key: entry.value,
  };

  /// The JSON object to write: the known keys (a null quick note is
  /// omitted) followed by the preserved unknown keys.
  ///
  /// A known key found in [extra] is dropped rather than written. It
  /// cannot get there through [LibraryConfig.fromJsonMap], which filters
  /// the known ones
  /// out, but a config built by hand could carry one, and an `addAll`
  /// would then let it overwrite the typed field it duplicates. The typed
  /// field is the authority; this makes that true by construction instead
  /// of by the caller's care.
  Map<String, Object?> toJsonMap() => libraryConfigToJsonMap(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LibraryConfig) return false;
    return trashEnabled == other.trashEnabled &&
        trashAutoEmptyDays == other.trashAutoEmptyDays &&
        historyVersions == other.historyVersions &&
        historyIntervalMinutes == other.historyIntervalMinutes &&
        quickNotePath == other.quickNotePath &&
        listNoteFolder == other.listNoteFolder &&
        templateFolder == other.templateFolder &&
        attachmentsFolder == other.attachmentsFolder &&
        annotationsFolder == other.annotationsFolder &&
        captureFolder == other.captureFolder &&
        projectsFolder == other.projectsFolder &&
        booksFolder == other.booksFolder &&
        highlightColour == other.highlightColour &&
        pinnedCollapsed == other.pinnedCollapsed &&
        lineNumbers == other.lineNumbers &&
        readableLineLength == other.readableLineLength &&
        typewriter == other.typewriter &&
        noteColumnWidth == other.noteColumnWidth &&
        editorAutofocus == other.editorAutofocus &&
        reminderShowTokens == other.reminderShowTokens &&
        tidyOnClose == other.tidyOnClose &&
        deleteCarriesNotes == other.deleteCarriesNotes &&
        cascadeChecklist == other.cascadeChecklist &&
        linkPreview == other.linkPreview &&
        searchBooks == other.searchBooks &&
        lintRulesOff.length == other.lintRulesOff.length &&
        lintRulesOff.containsAll(other.lintRulesOff) &&
        treeSort == other.treeSort &&
        todoCollapsedSections.length == other.todoCollapsedSections.length &&
        todoCollapsedSections.containsAll(other.todoCollapsedSections) &&
        listEquals(savedSearches, other.savedSearches) &&
        listEquals(renameRecipes, other.renameRecipes) &&
        jsonDeepEquals(recentSearches, other.recentSearches) &&
        treeView == other.treeView &&
        attachmentsView == other.attachmentsView &&
        treeBoxes == other.treeBoxes &&
        linkType == other.linkType &&
        linkUpdate == other.linkUpdate &&
        exportFolder == other.exportFolder &&
        weekStart == other.weekStart &&
        newItemLocation == other.newItemLocation &&
        indentWidth == other.indentWidth &&
        newCardsPerDay == other.newCardsPerDay &&
        suspendLeeches == other.suspendLeeches &&
        editorToolbar == other.editorToolbar &&
        findOptions == other.findOptions &&
        convertHtmlOnPaste == other.convertHtmlOnPaste &&
        smartTypography == other.smartTypography &&
        uiTextScale == other.uiTextScale &&
        noteTextScale == other.noteTextScale &&
        sourceFont == other.sourceFont &&
        treeWidth == other.treeWidth &&
        dockWidth == other.dockWidth &&
        spellCheck == other.spellCheck &&
        jsonDeepEquals(spellDictionaries, other.spellDictionaries) &&
        editorKind == other.editorKind &&
        enabledEditors.length == other.enabledEditors.length &&
        enabledEditors.containsAll(other.enabledEditors) &&
        journal == other.journal &&
        epubLook == other.epubLook &&
        comicLook == other.comicLook &&
        navigation == other.navigation &&
        deviceNavigation == other.deviceNavigation &&
        jsonDeepEquals(deviceHome, other.deviceHome) &&
        features == other.features &&
        featuresReviewed == other.featuresReviewed &&
        catalogs == other.catalogs &&
        activity == other.activity &&
        activityGoals == other.activityGoals &&
        activityDevice == other.activityDevice &&
        jsonDeepEquals(extra, other.extra);
  }

  /// Hashed over [toJsonMap], which is the same filtered view `==`
  /// compares. The spread this replaced had the shadowing problem too: a
  /// known key in [extra] displaced the typed field it duplicates, so two
  /// configs that compare equal could hash differently.
  @override
  int get hashCode => jsonStableHash(toJsonMap());
}
