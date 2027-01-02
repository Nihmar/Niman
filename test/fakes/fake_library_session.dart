import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:meta/meta.dart';
import 'package:niman/src/activity/library_activity.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/merge_report.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/custom_theme.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/books_switch.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/features_introduction.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/core/text_scale.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/db/app_database.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/db/rename_dao.dart';
import 'package:niman/src/editor/markdown_format.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/word_count_index.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/fields.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/app_preferences.dart';
import 'package:niman/src/library/book_reading.dart';
import 'package:niman/src/library/duplicate_merge.dart' show StillNamed;
import 'package:niman/src/library/folder_spelling.dart';
import 'package:niman/src/library/heading_link_rewrites.dart';
import 'package:niman/src/library/library_preferences.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/library/library_tree.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/library/note_op_seams.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/library/note_relocation.dart';
import 'package:niman/src/library/note_rewrites.dart';
import 'package:niman/src/library/note_save_result.dart';
import 'package:niman/src/library/note_write_stream.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/library/tree_moves.dart';
import 'package:niman/src/links/block_anchors.dart';
import 'package:niman/src/links/library_links.dart';
import 'package:niman/src/links/suggester.dart';
import 'package:niman/src/lint/lint_rule.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/rename/rename_file.dart';
import 'package:niman/src/rename/rename_recipe.dart';
import 'package:niman/src/search/books/book_store.dart';
import 'package:niman/src/search/replace.dart';
import 'package:niman/src/search/saved_search.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/templates/repo.dart';
import 'package:niman/src/todo/task_link_rewrites.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/update/update_check.dart';
import 'package:niman/src/widget/widget_configs.dart';
import 'package:niman/src/workspace/workspace.dart';
import 'package:niman/src/workspace/workspace_slot.dart';
import 'package:path/path.dart' as p;

import 'fake_library_activity.dart';
import 'fake_link_source.dart';
import 'fake_replace_source.dart';
import 'fake_search_source.dart';
import 'fake_tag_source.dart';

/// In-memory [LibrarySession] for widget tests.
///
/// `testWidgets` runs in a fake-async zone where real filesystem/sqlite I/O
/// never completes, so the UI is exercised against this fake while the real
/// controller and ops implementations are covered by the unit tests in
/// `test/unit/`.
///
/// Mirrors the real semantics the UI relies on: library-relative slash paths
/// (empty string = root), sanitized and uniquified names, directories first
/// in listings, and a trash manifest with restore.
final class FakeLibrarySession
    implements
        LibrarySession,
        NoteOperations,
        LibraryTree,
        AppPreferences,
        LibraryPreferences {
  /// Creates a fake session; [resumePath] is auto-opened by [resume] when
  /// non-null (simulates the persisted last-library path).
  new({this.resumePath});

  /// The path [resume] opens, simulating a persisted last-library path.
  final String? resumePath;

  final StreamController<int> _events = StreamController<int>.broadcast();
  final StreamController<int> _treeEvents = StreamController<int>.broadcast();
  final StreamController<Set<String>> _removals =
      StreamController<Set<String>>.broadcast();
  final List<_Row> _rows = <_Row>[];
  final List<_TrashEntry> _trash = <_TrashEntry>[];
  int _nextId = 1;
  int _revision = 0;
  int _treeRevision = 0;
  LibraryPhase _phase = LibraryPhase.none;
  String? _root;
  String? _lastError;
  bool _resumeStarted = false;
  bool _trashEnabled = true;
  String? _quickNotePath;
  String _listNoteFolder = 'Lists';
  String _templateFolder = defaultTemplateFolder;
  String _attachmentsFolder = defaultAttachmentsFolder;
  String _annotationsFolder = defaultAnnotationsFolder;
  String _captureFolder = defaultCaptureFolder;
  String _projectsFolder = defaultProjectsFolder;

  /// Search hits returned for every word query (empty = no results).
  ///
  /// Settable so shell-level tests can drive search → open flows.
  List<SearchHit> searchHits = [];
  AppLanguage _language = AppLanguage.system;
  AppBrightness _themeBrightness = AppBrightness.system;
  // A fresh install wears the app's own colors (T-M6-05).
  AppTheme _theme = const BuiltinAppTheme(AppPalette.niman);
  final List<CustomTheme> _customThemes = <CustomTheme>[];

  @override
  LibraryPhase get phase => _phase;

  @override
  String? get root => _root;

  @override
  String? get lastError => _lastError;

  @override
  int get revision => _revision;

  @override
  int get treeRevision => _treeRevision;

  /// The fake library's features; tests set `features.value` to turn some
  /// off.
  @override
  final ValueNotifier<Features> features = ValueNotifier(const Features());

  /// The introduction the fake library has still to show: what
  /// [featuresIntroduction] answers until [markFeaturesReviewed]. None by
  /// default, so a test of something else never meets the Features screen
  /// opening by itself; a test of the introduction sets it.
  FeaturesIntroduction pendingIntroduction = FeaturesIntroduction.none;

  /// Whether the introduction was seen: `featuresReviewed`, as the settings
  /// file would hold it.
  bool featuresReviewed = false;

  @override
  Future<void> setFeatures(Features features) async {
    _config = _config.copyWith(features: features);
    this.features.value = features;
  }

  /// The catalogs of the fake library; tests that browse or add some hand
  /// in a service over a temporary settings file and a fake secret store.
  @override
  CatalogService? catalogs;

  /// The fake library's activity record; tests of the Statistics page hand
  /// one in.
  @override
  LibraryActivity? activity = FakeLibraryActivity();

  /// The fake library's books: a test that downloads hands in the engine.
  @override
  LibraryBooks? books;

  /// The fake library's Shelf: a test that reads books hands in one.
  @override
  LibraryShelf? shelf;

  /// The fake library's attachments: null, or what a test hands in over an
  /// index of its own.
  @override
  LibraryAttachments? attachments;

  @override
  Future<FeaturesIntroduction> get featuresIntroduction async =>
      featuresReviewed ? FeaturesIntroduction.none : pendingIntroduction;

  @override
  Future<void> markFeaturesReviewed() async {
    featuresReviewed = true;
  }

  /// The fake indexes nothing, so there is never a scan to report on.
  /// Tests that need the indexing line set this and pump.
  IndexProgress? indexing;

  @override
  IndexProgress? get indexProgress => indexing;

  @override
  Stream<int> get events => _events.stream;

  @override
  Stream<int> get treeEvents => _treeEvents.stream;

  @override
  Stream<Set<String>> get removals => _removals.stream;

  final StreamController<Set<String>> externalChangesController =
      StreamController<Set<String>>.broadcast();

  @override
  Stream<Set<String>> get externalChanges => externalChangesController.stream;

  @override
  NoteOperations? get ops => _phase == LibraryPhase.ready ? this : null;

  /// The fake is its own tree, as it is its own [ops].
  @override
  LibraryTree get tree => this;

  /// And its own app settings, and its library's.
  @override
  AppPreferences get appSettings => this;

  @override
  LibraryPreferences get librarySettings => this;

  /// The sync the shell and settings see while open; null = none wired.
  SyncService? syncService;

  @override
  SyncService? get sync => _phase == LibraryPhase.ready ? syncService : null;

  @override
  Future<void> resume() {
    if (_resumeStarted) return Future<void>.value();
    _resumeStarted = true;
    final path = resumePath;
    if (path == null) return Future<void>.value();
    // Mirrors the real resume: non-blocking, and the in-memory index already
    // mirrors the tree, so there is nothing to reconcile.
    return open(path, create: false);
  }

  @override
  Future<void> open(String path, {required bool create}) async {
    if (_phase != LibraryPhase.none) {
      throw StateError('A library is already open (phase: ${_phase.name})');
    }
    _phase = LibraryPhase.opening;
    _lastError = null;
    _bump();
    // Held while a test wants to look at the opening screen: the progress
    // bar and the line naming the note being indexed only exist there.
    final gate = openGate;
    if (gate != null) await gate.future;
    _root = path;
    // As the real session does: the library's text sizes go on screen
    // with it (T-M6-12).
    AppTextScales.apply(ui: _config.uiTextScale, note: _config.noteTextScale);
    AppWeekStart.choice = _config.weekStart;
    _phase = LibraryPhase.ready;
    _bump();
  }

  /// Set to pause [open] in its opening phase; complete it to finish.
  Completer<void>? openGate;

  @override
  Future<void> close() async {
    _root = null;
    _phase = LibraryPhase.none;
    AppTextScales.reset();
    AppWeekStart.choice = WeekStart.system;
    EpubLooks.reset();
    ComicLooks.reset();
    _bump();
  }

  @override
  Future<void> switchTo(String libraryPath) async {
    if (libraryPath == _root) return;
    if (_phase != LibraryPhase.none) await close();
    await open(libraryPath, create: false);
  }

  /// The known-library list, newest first (T-ML-04).
  final List<KnownLibrary> _known = <KnownLibrary>[];

  @override
  Future<List<KnownLibrary>> knownLibraries() async => List.of(_known);

  @override
  Future<void> forgetLibrary(String libraryPath) async {
    // The same rule as the real controller (#286): the library on screen
    // closes first, or the list would drop the one the app is showing.
    if (_root != null && libraryPath == _root) await close();
    _known.removeWhere((entry) => entry.path == libraryPath);
    _bump();
  }

  /// The configured widget instances (issue 6), newest first.
  final List<WidgetConfig> _widgetConfigs = <WidgetConfig>[];

  @override
  Future<List<WidgetConfig>> widgetConfigsFor(String libraryPath) async {
    return [
      for (final config in _widgetConfigs)
        if (config.libraryPath == libraryPath) config,
    ];
  }

  @override
  Future<void> adoptTodoWidget(
    int id,
    String path, {
    bool replace = false,
  }) async => _adopt(id, path, 'todo', replace: replace);

  @override
  Future<void> adoptStudyWidget(
    int id,
    String path, {
    bool replace = false,
  }) async => _adopt(id, path, 'study', replace: replace);

  void _adopt(
    int androidWidgetId,
    String libraryPath,
    String provider, {
    required bool replace,
  }) {
    final existing = [
      for (final config in _widgetConfigs)
        if (config.androidWidgetId == androidWidgetId) config,
    ];
    if (existing.isNotEmpty && !replace) return;
    _widgetConfigs.removeWhere((c) => c.androidWidgetId == androidWidgetId);
    seedWidgetConfig(
      androidWidgetId: androidWidgetId,
      provider: provider,
      libraryPath: libraryPath,
    );
  }

  @override
  Future<void> adoptNoteWidget(
    int id,
    String path,
    String note, {
    bool replace = false,
  }) async {
    final existing = _widgetConfigs.any((c) => c.androidWidgetId == id);
    if (existing && !replace) return;
    _widgetConfigs.removeWhere((c) => c.androidWidgetId == id);
    seedWidgetConfig(
      androidWidgetId: id,
      provider: 'note',
      libraryPath: path,
      notePath: note,
    );
  }

  @override
  Future<void> pruneWidgetConfigs({
    required String libraryPath,
    required WidgetProvider provider,
    required Set<int> placedIds,
  }) async {
    _widgetConfigs.removeWhere(
      (config) =>
          config.libraryPath == libraryPath &&
          config.provider == provider.name &&
          !placedIds.contains(config.androidWidgetId),
    );
  }

  /// Test-only seeding of a widget instance reading [libraryPath].
  void seedWidgetConfig({
    required int androidWidgetId,
    required String provider,
    required String libraryPath,
    String? notePath,
  }) {
    _widgetConfigs
      ..removeWhere((config) => config.androidWidgetId == androidWidgetId)
      ..insert(
        0,
        WidgetConfig(
          androidWidgetId: androidWidgetId,
          provider: provider,
          libraryPath: libraryPath,
          notePath: notePath,
          updatedAt: DateTime.now(),
        ),
      );
  }

  /// Test-only seeding of the known list, so the home screen has rows
  /// without a real registry behind it.
  void seedKnownLibrary(String path, {String? name, DateTime? lastOpened}) {
    _known
      ..removeWhere((entry) => entry.path == path)
      ..insert(
        0,
        KnownLibrary(
          path: path,
          name: name ?? p.basename(path),
          lastOpened: lastOpened ?? DateTime.now(),
        ),
      );
  }

  @override
  Future<void> rescanNow() async {
    if (_root == null) throw StateError('No library is open');
    rescans++;
    final gate = rescanGate;
    if (gate != null) await gate.future;
  }

  /// Set to pause [rescanNow] in flight; complete it to finish.
  Completer<void>? rescanGate;

  /// How many times the library was re-read on request.
  int rescans = 0;

  @override
  Future<void> wrote({
    required String root,
    List<String> files = const [],
    List<String> folders = const [],
  }) async {
    if (_root == null || _root != root) return;
    writtenFiles.addAll(files);
    writtenFolders.addAll(folders);
    await wroteGate?.future;
  }

  /// The files and the folders the app told the index it wrote, absolute.
  final List<String> writtenFiles = [];
  final List<String> writtenFolders = [];

  /// While set, [wrote] answers only once it completes: the index catching
  /// up on what was written.
  Completer<void>? wroteGate;

  /// Whether the shell last said the app is on screen.
  bool visible = true;

  @override
  void appVisibilityChanged({required bool visible}) => this.visible = visible;

  @override
  Future<void> rebuildIndex() async {
    if (_root == null || _phase != LibraryPhase.ready) {
      throw StateError('No library is open');
    }
    indexRebuilds++;
    // Held while a test wants the run in flight (the row's busy state, or
    // a second tap landing mid-run).
    final gate = rebuildGate;
    if (gate != null) await gate.future;
    final error = rebuildError;
    if (error != null) throw error;
  }

  /// Set to make [rebuildIndex] fail once its gate, if any, is open.
  Exception? rebuildError;

  /// How many times the index was rebuilt on request (#368).
  int indexRebuilds = 0;

  /// Set to pause [rebuildIndex] in flight; complete it to finish.
  Completer<void>? rebuildGate;

  @override
  Future<bool> get debugLogsEnabled async => true;

  @override
  Future<void> setDebugLogsEnabled({required bool enabled}) async {}

  @override
  Future<bool> get autoUpdateEnabled async => false;

  /// Whether the window's × hides to the tray (#209).
  bool closeToTrayValue = true;

  @override
  Future<bool> get closeToTray async => closeToTrayValue;

  @override
  Future<void> setCloseToTray({required bool enabled}) async =>
      closeToTrayValue = enabled;

  /// Whether Niman is kept open in the background.
  bool keepOpenValue = false;

  @override
  Future<bool> get keepOpen async => keepOpenValue;

  @override
  Future<void> setKeepOpen({required bool enabled}) async =>
      keepOpenValue = enabled;

  @override
  Future<void> setAutoUpdateEnabled({required bool enabled}) async {}

  /// What a scheduled check left for the banner and the Updates screen;
  /// a test sets it.
  @override
  UpdateAvailable? pendingUpdate;

  @override
  void clearPendingUpdate() {
    pendingUpdate = null;
    _bump();
  }

  /// The paper a PDF export is printed on (#1285).
  PaperSize pdfPaperValue = PaperSize.a4;

  @override
  Future<PaperSize> get pdfPaper async => pdfPaperValue;

  @override
  Future<void> setPdfPaper(PaperSize paper) async => pdfPaperValue = paper;

  /// The settings a library keeps for itself (T-ML-10), in memory. A
  /// fresh fake starts at the shipped defaults, as a fresh library does.
  LibraryConfig _config = LibraryConfig.defaults;

  /// What [setKeyMap] last kept (#159).
  String? keyMapJson;

  @override
  Future<String?> get keyMap async => keyMapJson;

  @override
  Future<void> setKeyMap(String json) async => keyMapJson = json;

  /// The pinned commands as stored (#208).
  String? pinnedCommandsJson;

  @override
  Future<String?> get pinnedCommands async => pinnedCommandsJson;

  @override
  Future<void> setPinnedCommands(String json) async =>
      pinnedCommandsJson = json;

  /// The holiday decorations' choices as stored: off, so that no test has a
  /// Home that changes with the day it runs on.
  String? holidaysJson = '{"shown":false}';

  @override
  Future<String?> get holidays async => holidaysJson;

  @override
  Future<void> setHolidays(String json) async => holidaysJson = json;

  /// What the workspace slot last kept (#23).
  Workspace workspace = Workspace.empty;

  /// Every root a slot was made for, in order (#1083).
  final List<String?> workspaceSlotRoots = [];

  /// The root each slot was made for, and what each one kept, by root.
  final Map<String?, Workspace> workspacesByRoot = {};

  @override
  WorkspaceSlot get workspaceSlot {
    workspaceSlotRoots.add(_root);
    return _FakeWorkspaceSlot(this, _root);
  }

  @override
  Future<bool> get lineNumbersEnabled async => _config.lineNumbers;

  @override
  Future<void> setLineNumbersEnabled({required bool enabled}) async {
    _config = _config.copyWith(lineNumbers: enabled);
  }

  @override
  Future<bool> get readableLineLength async => _config.readableLineLength;

  @override
  Future<void> setReadableLineLength({required bool enabled}) async {
    _config = _config.copyWith(readableLineLength: enabled);
  }

  @override
  Future<bool> get typewriter async => _config.typewriter;

  @override
  Future<void> setTypewriter({required bool enabled}) async {
    _config = _config.copyWith(typewriter: enabled);
  }

  @override
  Future<bool> get cascadeChecklist async => _config.cascadeChecklist;

  @override
  Future<void> setCascadeChecklist({required bool enabled}) async {
    _config = _config.copyWith(cascadeChecklist: enabled);
  }

  /// What the fake library's queue has done: tests set `value`.
  final ValueNotifier<BookCounts?> bookProgress = ValueNotifier(null);

  @override
  late final BookReading bookReading = BookReading(
    host: (
      root: () => null,
      index: () => null,
      languages: () => const {},
      enabled: () => searchBooks,
      indexChanges: const Stream<void>.empty(),
    ),
    locate: null,
    cacheDir: () async => '',
    startPdfium: () async {},
    progress: bookProgress,
  );

  /// Whether the fake library searches its books; tests set it to see what
  /// follows.
  @override
  final ValueNotifier<BooksSwitch> searchBooks = ValueNotifier(BooksSwitch.off);

  @override
  Future<void> setSearchBooks({required bool enabled}) async {
    _config = _config.copyWith(searchBooks: enabled);
    searchBooks.value = enabled ? BooksSwitch.on : BooksSwitch.off;
  }

  @override
  Future<bool> get linkPreview async => _config.linkPreview;

  @override
  Future<void> setLinkPreview({required bool enabled}) async {
    _config = _config.copyWith(linkPreview: enabled);
  }

  @override
  Future<bool> get frontmatterPanel async => _config.frontmatterPanel;

  @override
  Future<void> setFrontmatterPanel({required bool enabled}) async {
    _config = _config.copyWith(frontmatterPanel: enabled);
  }

  @override
  Future<bool> get frontmatterPanelInSource async =>
      _config.frontmatterPanelInSource;

  @override
  Future<void> setFrontmatterPanelInSource({required bool enabled}) async {
    _config = _config.copyWith(frontmatterPanelInSource: enabled);
  }

  @override
  Future<double> get noteColumnWidth async => _config.noteColumnWidth;

  @override
  Future<void> setNoteColumnWidth(double width) async {
    _config = _config.copyWith(
      noteColumnWidth: normalizeNoteColumnWidth(width),
    );
  }

  @override
  Future<bool> get editorAutofocusEnabled async => _config.editorAutofocus;

  @override
  Future<void> setEditorAutofocusEnabled({required bool enabled}) async {
    _config = _config.copyWith(editorAutofocus: enabled);
  }

  @override
  Future<bool> get reminderShowTokens async => _config.reminderShowTokens;

  @override
  Future<void> setReminderShowTokens({required bool enabled}) async {
    _config = _config.copyWith(reminderShowTokens: enabled);
  }

  @override
  Future<bool> get tidyOnClose async => _config.tidyOnClose;

  @override
  Future<void> setTidyOnClose({required bool enabled}) async {
    _config = _config.copyWith(tidyOnClose: enabled);
  }

  @override
  Future<Set<String>> get lintRulesOff async => _config.lintRulesOff;

  @override
  Future<void> setLintRulesOff(Set<String> ids) async {
    _config = _config.copyWith(lintRulesOff: ids);
    _bump();
  }

  @override
  Future<bool> get spellCheckEnabled async => _config.spellCheck;

  @override
  Future<void> setSpellCheckEnabled({required bool enabled}) async {
    _config = _config.copyWith(spellCheck: enabled);
    _bump();
  }

  @override
  Future<List<String>> get spellDictionaries async => _config.spellDictionaries;

  @override
  Future<void> setSpellDictionaries(List<String> names) async {
    _config = _config.copyWith(spellDictionaries: names);
    _bump();
  }

  @override
  Future<EditorKind> get editorKind async => _config.editorKind;

  @override
  Future<void> setEditorKind(EditorKind kind) async {
    _config = _config.copyWith(editorKind: kind);
    _bump();
  }

  @override
  Future<Set<EditorKind>> get enabledEditors async => _config.enabledEditors;

  @override
  Future<void> setEnabledEditors(Set<EditorKind> editors) async {
    if (editors.isEmpty) return;
    _config = _config.copyWith(enabledEditors: {...editors});
    _bump();
  }

  @override
  Future<TreeSort> get treeSort async => _config.treeSort;

  /// When true, [setTreeSort] fails, like a settings file that cannot be
  /// written. The flag the shell shows is still flipped optimistically.
  bool failTreeSort = false;

  @override
  Future<void> setTreeSort(TreeSort sort) async {
    if (failTreeSort) throw StateError('tree sort was not saved');
    _config = _config.copyWith(treeSort: sort);
  }

  /// Make the folded todo sections fail to read, or to save.
  bool failTodoCollapsedRead = false;
  bool failTodoCollapsedWrite = false;

  @override
  Future<Set<String>> get todoCollapsedSections async {
    if (failTodoCollapsedRead) throw StateError('sections were not read');
    return _config.todoCollapsedSections;
  }

  @override
  Future<void> setTodoCollapsedSections(Set<String> ids) async {
    if (failTodoCollapsedWrite) throw StateError('sections were not saved');
    _config = _config.copyWith(todoCollapsedSections: {...ids});
  }

  @override
  Future<List<RenameRecipe>> get renameRecipes async => _config.renameRecipes;

  @override
  Future<void> editRenameRecipes(
    List<RenameRecipe> Function(List<RenameRecipe> recipes) change,
  ) async {
    _config = _config.copyWith(renameRecipes: change(_config.renameRecipes));
  }

  @override
  Future<List<SavedSearch>> get savedSearches async => _config.savedSearches;

  @override
  Future<List<SavedSearch>> editSavedSearches(
    List<SavedSearch> Function(List<SavedSearch> saved) change,
  ) async {
    final saved = change(_config.savedSearches);
    _config = _config.copyWith(savedSearches: saved);
    return saved;
  }

  @override
  Future<List<String>> get recentSearches async => _config.recentSearches;

  @override
  Future<List<String>> editRecentSearches(
    List<String> Function(List<String> recent) change,
  ) async {
    final recent = change(_config.recentSearches);
    _config = _config.copyWith(recentSearches: recent);
    return recent;
  }

  @override
  Future<TreeView> get treeView async => _config.treeView;

  @override
  Future<TreeView> get attachmentsView async => _config.attachmentsView;

  @override
  Future<void> setAttachmentsView(TreeView view) async {
    _config = _config.copyWith(attachmentsView: view);
  }

  @override
  Future<void> setTreeView(TreeView view) async {
    _config = _config.copyWith(treeView: view);
    _bump();
  }

  @override
  Future<bool> get treeBoxes async => _config.treeBoxes;

  @override
  Future<void> setTreeBoxes({required bool enabled}) async {
    _config = _config.copyWith(treeBoxes: enabled);
    _bump();
  }

  @override
  Future<double> get treeWidth async => _config.treeWidth;

  @override
  Future<void> setTreeWidth(double width) async {
    _config = _config.copyWith(treeWidth: width);
  }

  @override
  Future<double> get dockWidth async => _config.dockWidth;

  @override
  Future<void> setDockWidth(double width) async {
    _config = _config.copyWith(dockWidth: width);
  }

  @override
  Future<bool> get pinnedCollapsed async => _config.pinnedCollapsed;

  @override
  Future<void> setPinnedCollapsed({required bool collapsed}) async {
    _config = _config.copyWith(pinnedCollapsed: collapsed);
  }

  @override
  Future<LinkType> get linkType async => _config.linkType;

  @override
  Future<void> setLinkType(LinkType type) async {
    _config = _config.copyWith(linkType: type);
  }

  @override
  Future<LinkUpdate> get linkUpdate async => _config.linkUpdate;

  @override
  Future<void> setLinkUpdate(LinkUpdate mode) async {
    _config = _config.copyWith(linkUpdate: mode);
  }

  @override
  Future<ExportFolder> get exportFolder async => _config.exportFolder;

  @override
  Future<void> setExportFolder(ExportFolder folder) async {
    _config = _config.copyWith(exportFolder: folder);
  }

  @override
  Future<NewItemLocation> get newItemLocation async => _config.newItemLocation;

  @override
  Future<void> setNewItemLocation(NewItemLocation location) async {
    _config = _config.copyWith(newItemLocation: location);
  }

  @override
  Future<int> get indentWidth async => _config.indentWidth;

  @override
  Future<void> setIndentWidth(int width) async {
    _config = _config.copyWith(indentWidth: normalizeIndentWidth(width));
  }

  @override
  Future<int> get newCardsPerDay async => _config.newCardsPerDay;

  @override
  Future<void> setNewCardsPerDay(int count) async {
    _config = _config.copyWith(newCardsPerDay: normalizeNewCardsPerDay(count));
  }

  @override
  Future<bool> get suspendLeeches async => _config.suspendLeeches;

  @override
  Future<void> setSuspendLeeches({required bool enabled}) async {
    _config = _config.copyWith(suspendLeeches: enabled);
  }

  @override
  Future<SourceFont> get sourceFont async => _config.sourceFont;

  @override
  Future<void> setSourceFont(SourceFont font) async {
    _config = _config.copyWith(sourceFont: font);
  }

  @override
  Future<int> get trashAutoEmptyDays async => _config.trashAutoEmptyDays;

  @override
  Future<void> setTrashAutoEmptyDays(int days) async {
    _config = _config.copyWith(
      trashAutoEmptyDays: normalizeTrashAutoEmptyDays(days),
    );
  }

  @override
  Future<int> get historyVersions async => _config.historyVersions;

  @override
  Future<void> setHistoryVersions(int versions) async {
    _config = _config.copyWith(
      historyVersions: normalizeHistoryVersions(versions),
    );
  }

  @override
  Future<int> get historyIntervalMinutes async =>
      _config.historyIntervalMinutes;

  @override
  Future<void> setHistoryIntervalMinutes(int minutes) async {
    _config = _config.copyWith(
      historyIntervalMinutes: normalizeHistoryIntervalMinutes(minutes),
    );
  }

  @override
  Future<String> get editorToolbar async => _config.editorToolbar;

  @override
  Future<void> setEditorToolbar(String layout) async {
    _config = _config.copyWith(editorToolbar: layout);
  }

  @override
  Future<String> get findOptions async => _config.findOptions;

  @override
  Future<void> setFindOptions(String options) async {
    _config = _config.copyWith(findOptions: options);
  }

  @override
  Future<bool> get convertHtmlOnPaste async => _config.convertHtmlOnPaste;

  @override
  Future<void> setConvertHtmlOnPaste({required bool enabled}) async {
    _config = _config.copyWith(convertHtmlOnPaste: enabled);
  }

  @override
  Future<bool> get smartTypography async => _config.smartTypography;

  @override
  Future<void> setSmartTypography({required bool enabled}) async {
    _config = _config.copyWith(smartTypography: enabled);
  }

  @override
  Future<double> get uiTextScale async => _config.uiTextScale;

  @override
  Future<void> setUiTextScale(double scale) async {
    final clamped = normalizeTextScale(scale);
    _config = _config.copyWith(uiTextScale: clamped);
    AppTextScales.ui = clamped;
  }

  @override
  Future<double> get noteTextScale async => _config.noteTextScale;

  @override
  Future<void> setNoteTextScale(double scale) async {
    final clamped = normalizeTextScale(scale);
    _config = _config.copyWith(noteTextScale: clamped);
    AppTextScales.note = clamped;
  }

  @override
  Future<WeekStart> get weekStart async => _config.weekStart;

  @override
  Future<void> setWeekStart(WeekStart start) async {
    _config = _config.copyWith(weekStart: start);
    AppWeekStart.choice = start;
  }

  @override
  Future<EpubLook> get epubLook async => _config.epubLook;

  @override
  Future<void> setEpubLook(EpubLook look) async {
    _config = _config.copyWith(epubLook: look);
    final id = look.theme;
    final customId = id == null ? null : AppTheme.customIdIn(id);
    final custom = customId == null ? null : await customTheme(customId);
    EpubLooks.apply(
      look,
      theme: id == null || (customId != null && custom == null)
          ? null
          : themeFromId(id, custom: custom),
    );
  }

  @override
  Future<ComicLook> get comicLook async => _config.comicLook;

  @override
  Future<void> setComicLook(ComicLook look) async {
    _config = _config.copyWith(comicLook: look);
    final id = look.theme;
    final customId = id == null ? null : AppTheme.customIdIn(id);
    final custom = customId == null ? null : await customTheme(customId);
    ComicLooks.apply(
      look,
      theme: id == null || (customId != null && custom == null)
          ? null
          : themeFromId(id, custom: custom),
    );
  }

  @override
  Future<AppLanguage> get language async => _language;

  @override
  Future<void> setLanguage(AppLanguage language) async {
    _language = language;
  }

  @override
  Future<AppBrightness> get themeBrightness async => _themeBrightness;

  @override
  Future<void> setThemeBrightness(AppBrightness brightness) async {
    _themeBrightness = brightness;
  }

  @override
  Future<AppTheme> get theme async {
    final theme = _theme;
    if (theme is! CustomAppTheme) return theme;
    // Like the real session: a custom theme is read back by id, so a
    // rename or a color change reaches whoever is wearing it, and one
    // that has gone falls back to the app's own colors.
    final stored = await customTheme(theme.theme.id);
    if (stored == null) {
      return _theme = const BuiltinAppTheme(AppPalette.niman);
    }
    return CustomAppTheme(stored);
  }

  @override
  Future<void> setTheme(AppTheme theme) async {
    _theme = theme;
  }

  @override
  Future<List<CustomTheme>> customThemes() async {
    final themes = List.of(_customThemes)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return themes;
  }

  @override
  Future<CustomTheme?> customTheme(String id) async {
    for (final theme in _customThemes) {
      if (theme.id == id) return theme;
    }
    return null;
  }

  @override
  Future<void> saveCustomTheme(CustomTheme theme) async {
    final index = _customThemes.indexWhere((t) => t.id == theme.id);
    if (index == -1) {
      _customThemes.add(theme);
    } else {
      _customThemes[index] = theme;
    }
  }

  @override
  Future<void> renameCustomTheme(String id, String name) async {
    final index = _customThemes.indexWhere((t) => t.id == id);
    if (index != -1) {
      _customThemes[index] = _customThemes[index].copyWith(name: name);
    }
  }

  @override
  Future<AppTheme> deleteCustomTheme(String id) async {
    _customThemes.removeWhere((t) => t.id == id);
    if (_theme.id == '${AppTheme.customPrefix}$id') {
      _theme = const BuiltinAppTheme(AppPalette.niman);
    }
    return _theme;
  }

  @override
  Future<bool> customThemeNameTaken(String name) async {
    final wanted = CustomTheme.cleanName(name).toLowerCase();
    return _customThemes.any((t) => t.name.toLowerCase() == wanted);
  }

  @override
  void notify() => _bump();

  @override
  Future<void> dispose() async {
    await close();
    if (!_events.isClosed) {
      await _events.close();
    }
    if (!_treeEvents.isClosed) {
      await _treeEvents.close();
    }
    if (!_removals.isClosed) {
      await _removals.close();
    }
    if (!externalChangesController.isClosed) {
      await externalChangesController.close();
    }
  }

  /// Simulates a re-index that pruned [paths] from the tree (issue #289):
  /// what the shell holds open on them should close.
  void addRemoval(Set<String> paths) {
    if (paths.isNotEmpty && !_removals.isClosed) _removals.add(paths);
  }

  /// The paths [missingPaths] was asked of, one list per call.
  final List<List<String>> missingAsked = [];

  @override
  Future<Set<String>> missingPaths(Iterable<String> paths) async {
    missingAsked.add(paths.toList());
    final have = <String>{
      for (final row in _rows)
        if (!row.trashed) row.path,
    };
    return <String>{
      for (final path in paths)
        if (!have.contains(path)) path,
    };
  }

  /// The paths [byPaths] was asked of, one list per call.
  final List<List<String>> byPathsAsked = [];

  /// How many times [find] was asked for one path.
  int findCalls = 0;

  @override
  Future<Map<String, Note>> byPaths(Iterable<String> paths) async {
    final asked = paths.toList();
    byPathsAsked.add(asked);
    final wanted = asked.toSet();
    return <String, Note>{
      for (final row in _rows)
        if (!row.trashed && wanted.contains(row.path)) row.path: _toNote(row),
    };
  }

  /// The tree's order over two rows, as the DAO reads it (#726): folders
  /// first, then the field in its direction, the name breaking ties.
  static int _byTreeSort(_Row a, _Row b, TreeSort sort) {
    if (a.isDir != b.isDir) return a.isDir ? -1 : 1;
    final byField = switch (sort.order) {
      TreeOrder.name => a.name.compareTo(b.name),
      TreeOrder.modified => a.modified.compareTo(b.modified),
      TreeOrder.created => a.created.compareTo(b.created),
      TreeOrder.size => a.size.compareTo(b.size),
    };
    final field = sort.descending ? -byField : byField;
    if (field != 0) return field;
    return a.name.compareTo(b.name);
  }

  /// How many times a folder's children were read from the fake (#727): the
  /// grid's own read, which a pane nobody is looking at must not repeat.
  int childrenCalls = 0;

  /// Set to hold every folder read until it completes: a test moves the
  /// grid on while a read is still out (#727).
  Completer<void>? childrenGate;

  @override
  Future<List<Note>> children(
    int parentId, {
    TreeSort sort = TreeSort.nameAsc,
  }) async {
    childrenCalls++;
    final gate = childrenGate;
    if (gate != null) await gate.future;
    final kids = <_Row>[
      for (final row in _rows)
        if (!row.trashed && _parentIdOf(row.path) == parentId) row,
    ]..sort((a, b) => _byTreeSort(a, b, sort));
    return kids.map(_toNote).toList();
  }

  /// The live children of [parentId] in [sort]'s order, as the fake reads
  /// them: what every positional read below slices.
  List<_Row> _kidsOf(int parentId, TreeSort sort) => <_Row>[
    for (final row in _rows)
      if (!row.trashed && _parentIdOf(row.path) == parentId) row,
  ]..sort((a, b) => _byTreeSort(a, b, sort));

  @override
  Future<List<Note>> childrenPage(
    int parentId, {
    required int limit,
    TreeSort sort = TreeSort.nameAsc,
    Note? after,
    Note? before,
  }) async {
    assert(after == null || before == null, 'a page is after or before a row');
    treeCalls++;
    pageCalls++;
    if (pageError case final error?) throw error;
    _treeOutstanding++;
    if (_treeOutstanding > treePeak) treePeak = _treeOutstanding;
    try {
      final gate = treeGate;
      if (gate != null) await gate.future;
    } finally {
      _treeOutstanding--;
    }
    final kids = _kidsOf(parentId, sort);
    if (before != null) {
      // A row the fake does not hold has nothing before it.
      final at = kids.indexWhere((row) => row.path == before.path);
      final end = at == -1 ? 0 : at;
      return kids
          .sublist(end < limit ? 0 : end - limit, end)
          .map(_toNote)
          .toList();
    }
    var start = 0;
    if (after != null) {
      final at = kids.indexWhere((row) => row.path == after.path);
      start = at == -1 ? kids.length : at + 1;
    }
    return kids.skip(start).take(limit).map(_toNote).toList();
  }

  /// How many times [childCount] was asked.
  int countCalls = 0;

  /// While set, [childrenAt] waits for it before answering: a read by
  /// position that is held back, as [treeGate] holds a keyset one.
  Completer<void>? atGate;

  /// While set, [childrenPage] and [childrenAt] throw it: a read that fails,
  /// as one does when the connection closes under it.
  Exception? pageError;

  /// While set, [childCount] waits for it before answering: the read of the
  /// tree's model that outlasts the changes arriving behind it (#1200), as
  /// [treeGate] holds a page.
  Completer<void>? countGate;

  /// The most [childCount] reads that were outstanding at once.
  int countPeak = 0;
  int _countOutstanding = 0;

  @override
  Future<int> childCount(int parentId) async {
    countCalls++;
    _countOutstanding++;
    if (_countOutstanding > countPeak) countPeak = _countOutstanding;
    try {
      final gate = countGate;
      if (gate != null) await gate.future;
    } finally {
      _countOutstanding--;
    }
    return _kidsOf(parentId, TreeSort.nameAsc).length;
  }

  /// How many times [rankOf] was asked.
  int rankCalls = 0;

  /// A row the fake does not hold ranks after all of its siblings, as
  /// [childrenPage] reads nothing after it.
  @override
  Future<int> rankOf(Note note, {TreeSort sort = TreeSort.nameAsc}) async {
    rankCalls++;
    final kids = _kidsOf(note.parent, sort);
    final at = kids.indexWhere((row) => row.path == note.path);
    return at == -1 ? kids.length : at;
  }

  /// How many times [childrenAt] was asked.
  int atCalls = 0;

  @override
  Future<List<Note>> childrenAt(
    int parentId, {
    required int offset,
    required int limit,
    TreeSort sort = TreeSort.nameAsc,
  }) async {
    atCalls++;
    await atGate?.future;
    if (pageError case final error?) throw error;
    return _kidsOf(
      parentId,
      sort,
    ).skip(offset).take(limit).map(_toNote).toList();
  }

  /// How many times [firstChildStartingWith] was asked.
  int startingWithCalls = 0;

  @override
  Future<Note?> firstChildStartingWith(
    int parentId,
    String foldedPrefix, {
    TreeSort sort = TreeSort.nameAsc,
    Note? after,
  }) async {
    startingWithCalls++;
    final kids = _kidsOf(parentId, sort);
    var start = 0;
    if (after != null) {
      final at = kids.indexWhere((row) => row.path == after.path);
      start = at == -1 ? kids.length : at + 1;
    }
    for (final row in kids.skip(start)) {
      if (foldName(row.name).startsWith(foldedPrefix)) return _toNote(row);
    }
    return null;
  }

  /// How many pages of children were read, by [childrenPage].
  int pageCalls = 0;

  /// How many times the tree's rows were read from the fake (#751): a
  /// test holds a change that moved nothing the tree draws to no read.
  int treeCalls = 0;

  /// While set, [tree] waits for it before answering: a read that outlasts
  /// the changes arriving behind it (#1064).
  Completer<void>? treeGate;

  /// The most [tree] reads that were outstanding at once.
  int treePeak = 0;
  int _treeOutstanding = 0;

  @override
  Future<List<Note>> rows(
    Iterable<String> expandedPaths, {
    TreeSort sort = TreeSort.nameAsc,
  }) async {
    treeCalls++;
    _treeOutstanding++;
    if (_treeOutstanding > treePeak) treePeak = _treeOutstanding;
    try {
      final gate = treeGate;
      if (gate != null) await gate.future;
    } finally {
      _treeOutstanding--;
    }
    final expanded = Set<String>.from(expandedPaths);
    final results = <_Row>[
      for (final row in _rows)
        if (!row.trashed &&
            (parentOf(row.path).isEmpty ||
                expanded.contains(parentOf(row.path))))
          row,
    ]..sort((a, b) => _byTreeSort(a, b, sort));
    return results.map(_toNote).toList();
  }

  @override
  Future<Note?> find(String path) {
    findCalls++;
    final row = _findRow(path);
    return Future<Note?>.value(row == null ? null : _toNote(row));
  }

  /// Nothing: the fake's index is its disk, so no file is ahead of it.
  @override
  Future<List<DiskNoteStamp>> markdownOnDisk(String folder) async => const [];

  @override
  Future<List<String>> notesNamed(String query, {int limit = 50}) async {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return const [];
    final hits =
        [
          for (final row in _rows)
            if (!row.isDir && row.name.toLowerCase().contains(q)) row,
        ]..sort((a, b) {
          final pa = a.name.toLowerCase().startsWith(q) ? 0 : 1;
          final pb = b.name.toLowerCase().startsWith(q) ? 0 : 1;
          if (pa != pb) return pa - pb;
          final byLength = a.name.length - b.name.length;
          return byLength != 0 ? byLength : a.path.compareTo(b.path);
        });
    return [for (final row in hits.take(limit)) row.path];
  }

  /// Newest created first: the fake keeps no modification time, and a
  /// row's id is the order it was made in.
  @override
  Future<List<Note>> recentlyModified({
    int limit = 8,
    String excludeFolder = '',
  }) async => [
    for (final row in _rows.reversed.where(
      (r) => !r.isDir && !r.trashed && !_under(r.path, excludeFolder),
    ))
      _toNote(row),
  ].take(limit).toList();

  /// Not random at all: the first live note, so a test can predict it.
  @override
  Future<Note?> randomNote({String excludeFolder = ''}) async {
    for (final row in _rows) {
      if (!row.isDir && !row.trashed && !_under(row.path, excludeFolder)) {
        return _toNote(row);
      }
    }
    return null;
  }

  static bool _under(String path, String folder) =>
      folder.isNotEmpty && path.startsWith('$folder/');

  /// A search that replaces the fake's own.
  SearchSource? searchSourceOverride;

  @override
  Future<SearchSource?> get searchSource async =>
      searchSourceOverride ?? FakeSearchSource(hits: searchHits);

  @override
  Future<ReplaceSource?> get replaceSource async => FakeReplaceSource();

  /// The tags the library holds, for a test that wants some.
  TagSource? tagSourceOverride;

  @override
  Future<TagSource?> get tagSource async =>
      tagSourceOverride ?? FakeTagSource();

  /// Answered from the fake's own rows rather than a canned fake: the
  /// content is right there, so pinned notes and `key = value` filters
  /// behave the way they will against a real index.
  /// A field source that replaces the fake's own, so a test can script the
  /// answers and when they land.
  FieldSource? fieldSourceOverride;

  @override
  Future<FieldSource?> get fieldSource async =>
      fieldSourceOverride ?? _FakeFieldSource(this);

  /// The link source the fake answers with: its own live notes, so a
  /// companion's `annotates: "[[file]]"` resolves the way it will against
  /// the library index (#717). A test can replace it to script the
  /// answers instead.
  LibraryLinks? linkSourceOverride;

  @override
  Future<LibraryLinks?> get linkSource async =>
      linkSourceOverride ??
      FakeLinkSource(
        notes: [
          for (final note in _liveNotes())
            if (!note.isDir) note.path,
        ],
        rowOf: _noteAt,
      );

  @override
  Future<WikilinkSuggester?> get wikilinkSuggester async =>
      _FakeWikilinkSuggester(this);

  @override
  Future<List<Note>> folders() async {
    final dirs = <_Row>[
      for (final row in _rows)
        if (!row.trashed && row.isDir) row,
    ]..sort((a, b) => a.path.compareTo(b.path));
    return dirs.map(_toNote).toList();
  }

  /// Test-only bulk seeding of [count] notes at the library root.
  ///
  /// Avoids the O(n²) cost of [count] × [createNote] for the 10k-note
  /// lazy-render smoke test.
  Future<void> seedNotes(int count) async {
    if (_phase != LibraryPhase.ready) {
      throw StateError('Open the fake before seeding notes');
    }
    for (var i = 0; i < count; i++) {
      _addRow('note_$i.md', isDir: false);
    }
    _bump();
  }

  /// Test-only: gives the row at [path] the size and the times the tree's
  /// orders read (#726). Each one given is set; a bumped revision makes
  /// the tree read the new order.
  void setNoteMetrics(
    String path, {
    int? size,
    DateTime? modified,
    DateTime? created,
  }) {
    final row = _requireRow(path);
    if (size != null) row.size = size;
    if (modified != null) row.modified = modified;
    if (created != null) row.created = created;
    _bump();
  }

  /// Test-only: puts a file at [path] verbatim, extension and all.
  ///
  /// [createNote] always makes a `.md`, as the real ops do, but a library
  /// holds files nobody created through the app — attachments, a
  /// `todo.txt` — and the tree lists them. This is how a test gets one.
  Future<Note> seedFile(String path, {String content = ''}) async {
    if (_phase != LibraryPhase.ready) {
      throw StateError('Open the fake before seeding files');
    }
    _addRow(path, isDir: false).content = content;
    _bump();
    return _noteAt(path);
  }

  // -- NoteOperations --------------------------------------------------

  @override
  Future<bool> get trashEnabled async => _trashEnabled;

  @override
  Future<void> setTrashEnabled({required bool enabled}) async {
    _trashEnabled = enabled;
  }

  bool _deleteCarriesNotes = true;

  @override
  Future<bool> get deleteCarriesNotes async => _deleteCarriesNotes;

  @override
  Future<void> setDeleteCarriesNotes({required bool enabled}) async {
    _deleteCarriesNotes = enabled;
  }

  @override
  Future<String?> get quickNotePath async => _quickNotePath;

  @override
  Future<void> setQuickNotePath({required String? path}) async {
    _quickNotePath = path;
  }

  JournalSettings _journal = const JournalSettings();

  @override
  Future<JournalSettings> get journal async =>
      await _journal.resolveFolder(_folderHeldByLibrary);

  /// The journal's settings as [setJournal] last stored them: [journal]
  /// resolves the folder they name, this is the spelling kept (#1246).
  @visibleForTesting
  JournalSettings get storedJournal => _journal;

  /// [folder] as the fake library holds it, segment by segment (#1246),
  /// through the same walk the real ops uses.
  Future<String> _folderHeldByLibrary(String folder) =>
      resolveFolderSpelling<String>(
        folder,
        exact: (path) async {
          final row = _findRow(path);
          return row != null && row.isDir ? path : null;
        },
        child: (parent, segment) async {
          final held = _findDirIgnoringCase(resolvePath(parent ?? '', segment));
          return held == null ? null : (name: held.name, token: held.path);
        },
      );

  @override
  Future<void> setJournal(JournalSettings settings) async {
    _journal = settings;
  }

  NavigationLayout? _libraryNavigation;
  NavigationLayout? _deviceNavigation;

  @override
  Future<({NavigationLayout? library, NavigationLayout? device})>
  get navigation async =>
      (library: _libraryNavigation, device: _deviceNavigation);

  @override
  Future<void> setNavigation(
    NavigationLayout layout, {
    required bool onDevice,
  }) async {
    if (onDevice) {
      _deviceNavigation = layout;
    } else {
      _libraryNavigation = layout;
      _deviceNavigation = null;
    }
  }

  /// The navigation of a library saved before Search and the quick note were
  /// hidden by default: every destination placed, so shown.
  Future<void> showEveryPlace() => setNavigation(
    NavigationLayout(order: [for (final d in shellDestinations()) d.name]),
    onDevice: false,
  );

  /// The library's Home file, as a test seeds or reads it; null for none.
  HomeLayout? libraryHome;

  /// This device's own Home; null while *Only on this device* is off.
  HomeLayout? deviceHome;

  @override
  Future<({HomeLayout? library, HomeLayout? device})> get home async =>
      (library: libraryHome, device: deviceHome);

  /// While set, a Home write waits for it: one that lands late (#684).
  Future<void>? holdHomeWrites;

  @override
  Future<void> setHome(HomeLayout layout, {required bool onDevice}) async {
    await holdHomeWrites;
    if (onDevice) {
      deviceHome = layout;
    } else {
      libraryHome = layout;
      deviceHome = null;
    }
  }

  @override
  Future<HomeLayout> editHome({
    required HomeLayout from,
    required HomeLayout to,
    required bool onDevice,
  }) async {
    await holdHomeWrites;
    final current = onDevice ? deviceHome : libraryHome;
    final edited = (current ?? (onDevice ? from : HomeLayout.defaults))
        .withEdit(from: from, to: to);
    if (onDevice) {
      deviceHome = edited;
    } else {
      libraryHome = edited;
      deviceHome = null;
    }
    return edited;
  }

  @override
  Future<void> clearDeviceHome() async => deviceHome = null;

  /// What [notePathsUnder] waits for before it answers, to hold a read.
  Future<void>? pathsHeld;

  /// How many times [notePathsUnder] was asked.
  int pathsReads = 0;

  @override
  Future<List<String>> notePathsUnder(String folder) async {
    pathsReads++;
    await pathsHeld;
    return [
      for (final row in _rows)
        if (!row.isDir &&
            !row.trashed &&
            (folder.isEmpty || row.path.startsWith('$folder/')))
          row.path,
    ];
  }

  @override
  Future<int> fileCountUnder(String folder, {required int atMost}) async {
    final files = _rows.where(
      (row) =>
          !row.isDir &&
          !row.trashed &&
          (folder.isEmpty || row.path.startsWith('$folder/')),
    );
    return files.take(atMost).length;
  }

  /// The stored content of the note at [path], or null (test aid).
  String? contentOf(String path) => _findRow(path)?.content;

  @override
  Future<String> get listNoteFolder async => _listNoteFolder;

  @override
  Future<void> setListNoteFolder({required String folder}) async {
    _listNoteFolder = folder;
  }

  /// Runs once, after the next read of a note and before whoever asked has the
  /// text: an edit saved in the meantime, for a test of a write that starts
  /// from it.
  Future<void> Function()? afterNextRead;

  Future<void> _afterRead() async {
    final then = afterNextRead;
    afterNextRead = null;
    await then?.call();
  }

  @override
  Future<String> readNote(String path) async {
    final text = _requireRow(path).content;
    if (afterNextRead != null) await _afterRead();
    return text;
  }

  @override
  Future<Uint8List> readNoteBytes(String path) async =>
      Uint8List.fromList(utf8.encode(_requireRow(path).content));

  /// Every [saveNote] call, in order: `(path, content, editSession)`.
  final List<(String, String, int?)> saves = [];

  /// Held while a test wants a write open in flight (#351): [saveNote]
  /// records the call and then waits on it before it lands.
  Completer<void>? saveGate;

  /// Thrown by [saveNote] instead of writing, for a test that wants a
  /// failed write.
  Exception? saveError;

  @override
  Future<NoteSaveResult?> saveNote(
    String path,
    String content, {
    int? editSession,
    DiskStamp? expected,
    bool mustExist = false,
  }) async {
    saves.add((path, content, editSession));
    final failure = saveError;
    if (failure != null) throw failure;
    final gate = saveGate;
    if (gate != null) await gate.future;
    _saved(path, content);
    return null;
  }

  /// [path] holds [content] now: a save of a note in place moves rows in its
  /// own folder alone, as the real reindex says (#1132); a new one, anywhere.
  void _saved(String path, String content) {
    final row = _findRow(path);
    if (row == null) {
      _addRow(path, isDir: false).content = content;
      _bump();
      return;
    }
    row.content = content;
    bumpTree(folders: {_parentIdOf(path)});
  }

  /// Every [saveNoteStream] call, in order: `(path, content, editSession)`.
  final List<(String, String, int?)> streamedSaves = [];

  @override
  Future<NoteSaveResult?> saveNoteStream(
    String path,
    NoteContentProducer content, {
    int? editSession,
    NoteReferences? references,
    DiskStamp? expected,
    bool mustExist = false,
  }) async {
    final buffer = StringBuffer();
    for (var index = 0; ; index++) {
      final slice = await content(index);
      if (slice == null) break;
      buffer.write(utf8.decode(slice));
    }
    final text = buffer.toString();
    streamedSaves.add((path, text, editSession));
    _saved(path, text);
    return null;
  }

  @override
  Future<bool> editNote(
    String path,
    FutureOr<String?> Function(String text) change, {
    int? editSession,
  }) async {
    while (true) {
      final text = await readNote(path);
      final next = await change(text);
      if (next == null || next == text) return false;
      if (_requireRow(path).content != text) continue;
      await saveNote(path, next, editSession: editSession);
      return true;
    }
  }

  /// Every [tidyNote] call, in order.
  final List<String> tidied = [];

  @override
  Future<bool> tidyNote(String path, {Set<LintRule>? rules}) async {
    tidied.add(path);
    final row = _requireRow(path);
    // An audio note's body is its clip document, which a tidy would
    // rewrite: the real writer skips it (#840), and so does the fake, so
    // a widget test through the on-close tidy says what ships.
    if (frontmatterTypeOf(row.content) == 'audio') return false;
    final tidy = formatMarkdown(row.content, rules: rules);
    if (tidy == row.content) return false;
    row.content = tidy;
    _bump();
    return true;
  }

  /// Kept versions by note path: `(version, text)`, oldest first.
  final Map<String, List<(HistoryVersion, String)>> _history = {};

  /// Pins by note path.
  final Map<String, Map<String, int>> _historyPins = {};

  /// Test-only seeding of a history version of [path].
  void seedVersion(
    String path, {
    required int number,
    required DateTime savedAt,
    required String text,
    HistoryReason reason = HistoryReason.session,
    String? pin,
  }) {
    (_history[path] ??= []).add((
      HistoryVersion(
        number: number,
        savedAt: savedAt,
        reason: reason,
        size: text.length,
        sha256: 'sha-$number',
      ),
      text,
    ));
    if (pin != null) (_historyPins[path] ??= {})[pin] = number;
  }

  @override
  Future<HistoryManifest> noteHistory(String path) async => HistoryManifest(
    versions: [
      for (final (v, _) in _history[path] ?? const <(HistoryVersion, String)>[])
        v,
    ],
    pins: _historyPins[path] ?? const {},
  );

  @override
  Future<String> readNoteVersion(String path, int number) async {
    for (final (v, text)
        in _history[path] ?? const <(HistoryVersion, String)>[]) {
      if (v.number == number) return text;
    }
    throw StateError('"$path" has no version $number');
  }

  /// Every [keepNoteVersion] call, in order: `(path, name)`.
  final List<(String, String)> keeps = [];

  /// Every [releaseKeptVersion] call, in order: `(path, name)`.
  final List<(String, String)> releases = [];

  @override
  Future<String> keepNoteVersion(String path, String name) async {
    keeps.add((path, name));
    final kept = _history[path] ??= [];
    final next = kept.fold<int>(0, (m, e) => e.$1.number > m ? e.$1.number : m);
    seedVersion(
      path,
      number: next + 1,
      savedAt: DateTime.now(),
      text: _requireRow(path).content,
      reason: HistoryReason.kept,
    );
    return name;
  }

  @override
  Future<void> releaseKeptVersion(String path, String name) async {
    releases.add((path, name));
  }

  /// Every [restoreNoteVersion] call, in order: `(path, number)`.
  final List<(String, int)> restores = [];

  @override
  Future<void> restoreNoteVersion(String path, int number) async {
    restores.add((path, number));
    await restoreNoteText(path, await readNoteVersion(path, number));
  }

  /// Every [restoreNoteText] call, in order: `(path, text)`.
  final List<(String, String)> restoredTexts = [];

  @override
  Future<void> restoreNoteText(String path, String text) async {
    restoredTexts.add((path, text));
    final row = _requireRow(path);
    final kept = _history[path] ??= [];
    final next = kept.fold<int>(0, (m, e) => e.$1.number > m ? e.$1.number : m);
    seedVersion(
      path,
      number: next + 1,
      savedAt: DateTime.now(),
      text: row.content,
      reason: HistoryReason.restore,
    );
    row.content = text;
    _bump();
  }

  /// Every [rewriteNotes] call's paths, in order.
  final List<List<String>> rewrites = [];

  @override
  Future<RewriteReport> rewriteNotes(
    List<String> paths,
    NoteTextRewrite rewrite, {
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? onProgress,
  }) async {
    rewrites.add(paths);
    var changed = 0;
    for (final path in paths) {
      if (flushOpen != null) await flushOpen();
      final row = _requireRow(path);
      final next = await rewrite(path, row.content);
      if (next == null || next == row.content) continue;
      _saved(path, next);
      // A test that keeps the notes on a disk too has them read off it.
      final file = File(p.joinAll([?root, ...path.split('/')]));
      if (root != null && file.existsSync()) file.writeAsStringSync(next);
      changed++;
    }
    onProgress?.call(paths.length, paths.length);
    return RewriteReport(changed: changed, failed: const []);
  }

  /// What [planHeadingLinks] answers; null plans nothing.
  HeadingLinkPlan? headingLinkPlan;

  /// Every [planHeadingLinks] call's path, in order.
  final List<String> headingPlans = [];

  /// The outlines each of those calls compared: before, after.
  final List<(List<OutlineEntry>, List<OutlineEntry>)> headingOutlines = [];

  @override
  Future<HeadingLinkPlan?> planHeadingLinks(
    String path,
    List<OutlineEntry> before,
    List<OutlineEntry> after,
  ) async {
    headingPlans.add(path);
    headingOutlines.add((before, after));
    return headingLinkPlan;
  }

  @override
  Future<String> get templateFolder async => _templateFolder;

  @override
  Future<void> setTemplateFolder({required String folder}) async {
    _templateFolder = folder;
  }

  @override
  Future<String> get attachmentsFolder async => _attachmentsFolder;

  @override
  Future<void> setAttachmentsFolder({required String folder}) async {
    _attachmentsFolder = folder;
  }

  @override
  Future<String> get annotationsFolder async => _annotationsFolder;

  @override
  Future<void> setAnnotationsFolder({required String folder}) async {
    _annotationsFolder = folder;
  }

  @override
  Future<String> get captureFolder async => _captureFolder;

  @override
  Future<void> setCaptureFolder({required String folder}) async {
    _captureFolder = folder;
  }

  @override
  Future<String> get projectsFolder async => _projectsFolder;

  @override
  Future<void> setProjectsFolder({required String folder}) async {
    _projectsFolder = folder;
  }

  /// The colour last highlighted in (#626).
  String highlightColourId = defaultHighlightColour;

  @override
  Future<String> get highlightColour async => highlightColourId;

  @override
  Future<void> setHighlightColour(String colour) async {
    highlightColourId = colour;
  }

  /// Templates come from the fake's own rows, so a test that creates a
  /// note under the folder has a template.
  @override
  Future<TemplateSource?> get templateSource async => _FakeTemplateSource(this);

  /// Thrown by [createNote] while non-null, like a disk that refuses the
  /// file.
  Exception? createNoteError;

  @override
  Future<Note> createNote({
    required String parentPath,
    required String name,
    String content = '',
    String extension = '.md',
  }) async {
    final failure = createNoteError;
    if (failure != null) throw failure;
    _checkParent(parentPath);
    final clean = sanitizeName(name, fallback: defaultNoteName);
    final unique = _uniqueInParent(parentPath, clean, extension);
    final rel = resolvePath(parentPath, unique);
    _addRow(rel, isDir: false).content = content;
    _bump();
    return _noteAt(rel);
  }

  @override
  Future<Note> duplicate(String path) async {
    final row = _requireRow(path);
    if (row.isDir) {
      throw ArgumentError('duplicate was given a folder: "$path"');
    }
    final parts = splitFileName(row.name);
    final parent = parentOf(path);
    final target = _uniqueInParent(parent, parts.base, parts.ext);
    final rel = resolvePath(parent, target);
    _addRow(rel, isDir: false).content = row.content;
    _bump();
    return _noteAt(rel);
  }

  @override
  Future<Note> createFolder({
    required String parentPath,
    required String name,
  }) async {
    _checkParent(parentPath);
    final clean = sanitizeName(name, fallback: defaultFolderName);
    final unique = _uniqueInParent(parentPath, clean, '');
    final rel = resolvePath(parentPath, unique);
    _addRow(rel, isDir: true);
    _bump();
    return _noteAt(rel);
  }

  @override
  @useResult
  Future<Note> ensureFolder(String path) async {
    final clean = cleanFolderPath(path, '');
    if (clean.isEmpty) {
      throw ArgumentError('ensureFolder was given no folder: "$path"');
    }
    // A folder the library already has under another spelling is that
    // folder, as the real ops reuse it (#847).
    final segments = <String>[];
    for (final segment in clean.split('/')) {
      final existing = _findDirIgnoringCase(
        resolvePath(segments.join('/'), segment),
      );
      segments.add(existing?.name ?? segment);
    }
    for (var i = 1; i <= segments.length; i++) {
      final rel = segments.take(i).join('/');
      if (_findRow(rel) != null) continue;
      _addRow(rel, isDir: true);
    }
    _bump();
    return _noteAt(segments.join('/'));
  }

  @override
  Future<Note> appendToNote(String path, String content) async {
    final existing = _findRow(path);
    if (existing == null) {
      _addRow(path, isDir: false).content = content;
    } else {
      final before = existing.content.replaceFirst(RegExp(r'\s+$'), '');
      existing.content = before.isEmpty ? content : '$before\n\n$content';
    }
    _bump();
    return _noteAt(path);
  }

  /// Completed: the fake rewrites no link.
  @override
  Future<void> get linkQuestion => Future<void>.value();

  /// The paths [rename] fails on.
  final Set<String> failRenames = {};

  /// Holds each [rename] until the gate completes.
  Completer<void>? renameGate;

  /// The notes that link to the one at a path, as [toRename] says them.
  final Map<String, Set<int>> linksTo = {};

  @override
  Future<RenameFiles> toRename(Iterable<String> paths) async {
    final rows = (await byPaths(paths)).values.toList()
      ..sort((a, b) => a.path.toLowerCase().compareTo(b.path.toLowerCase()));
    final wanted = paths.toSet();
    return (
      files: [
        for (final row in rows)
          RenameFile(
            row.path,
            isDir: row.isDir,
            date: row.date,
            linkedBy: linksTo[row.path] ?? const {},
          ),
      ],
      others: {
        for (final row in rows)
          parentOf(row.path): {
            for (final other in _rows)
              if (!other.trashed &&
                  parentOf(other.path) == parentOf(row.path) &&
                  !wanted.contains(other.path))
                p.posix.basename(other.path),
          },
      },
    );
  }

  @override
  Future<Note> rename(
    String path,
    String newName, {
    bool asIs = false,
    LinkUpdateConfirm? confirmLinks,
    void Function()? onLinksRewritten,
    LinkRewriteProgress? onLinksProgress,
    FlushOpenNotes? flushOpen,
    TaskLinkRewrites? taskLinks,
  }) async {
    await renameGate?.future;
    if (failRenames.contains(path)) throw StateError('"$path" is held');
    final row = _requireRow(path);
    final parent = parentOf(path);
    var base = newName;
    if (base.endsWith('.md')) {
      base = base.substring(0, base.length - 3);
    }
    final clean = asIs
        ? base
        : sanitizeName(
            base,
            fallback: row.isDir ? defaultFolderName : defaultNoteName,
          );
    final target = _uniqueInParent(
      parent,
      clean,
      row.isDir ? '' : '.md',
      exclude: path,
    );
    final newRel = resolvePath(parent, target);
    if (newRel == path) return _noteAt(path);
    _repath(path, newRel);
    _bump();
    return _noteAt(newRel);
  }

  /// The paths [move] fails on, like a file another process holds.
  final Set<String> failMoves = {};

  /// Holds a [move] of the path until the gate completes (#1012): a test
  /// watches the tree while a marked move is part-way through.
  final Map<String, Completer<void>> moveGates = {};

  /// How many times [move] ran, by path, in the order it was asked.
  final List<String> moveCalls = [];

  @override
  Future<Note> move(
    String path,
    String targetParent, {
    LinkUpdateConfirm? confirmLinks,
    void Function()? onLinksRewritten,
    LinkRewriteProgress? onLinksProgress,
    FlushOpenNotes? flushOpen,
    TaskLinkRewrites? taskLinks,
  }) async {
    moveCalls.add(path);
    final gate = moveGates[path];
    if (gate != null) await gate.future;
    if (failMoves.contains(path)) {
      throw StateError('"$path" is held by another process');
    }
    final row = _requireRow(path);
    final same = resolvePath(targetParent, p.basename(path)) == path;
    if (same) return _noteAt(path);
    if (targetParent == path || isUnder(path, targetParent)) {
      throw ArgumentError('Cannot move "$path" into itself or its own subtree');
    }
    _checkParent(targetParent);
    final name = p.basename(path);
    final String target;
    if (row.isDir) {
      target = _uniqueInParent(targetParent, name, '');
    } else {
      final parts = splitFileName(name);
      target = _uniqueInParent(targetParent, parts.base, parts.ext);
    }
    final newRel = resolvePath(targetParent, target);
    _repath(path, newRel);
    _bump();
    // The index has the move and the caller does not know yet: the tree has
    // read it, and the screen it was asked from may be gone.
    final held = movesHeldAfter[path];
    if (held != null) await held.future;
    return _noteAt(newRel);
  }

  /// A move that [movesHeldAfter] holds returns only once its completer has
  /// completed — after the index changed and told its listeners.
  final Map<String, Completer<void>> movesHeldAfter = {};

  /// The same for [delete].
  final Map<String, Completer<void>> deletesHeldAfter = {};

  /// Pins by editing the row's content, exactly as the real ops edit the
  /// file — so a widget test that pins sees the same frontmatter a person
  /// would find in the note afterwards.
  @override
  Future<Note> setPinned(String path, {required bool pinned}) async {
    final row = _requireRow(path);
    if (row.isDir || (pinned && !isMarkdownNote(row.name))) {
      throw ArgumentError('Only Markdown notes can be pinned, not "$path"');
    }
    row.content = pinned
        ? setFrontmatterKey(row.content, 'pinned', 'true')
        : removeFrontmatterKey(row.content, 'pinned');
    _bump();
    return _toNote(row);
  }

  /// The paths [delete] fails on, like a file another process holds.
  final Set<String> failDeletes = {};

  /// Every [mergeDuplicates] call: the paths of the group, and the one kept.
  final List<(List<String>, String)> merges = [];

  /// What [mergeDuplicates] answers; null sends the copies to the trash and
  /// says so.
  MergeReport? mergeReport;

  @override
  Future<MergeReport> mergeDuplicates(
    DuplicateGroup group,
    String kept, {
    FlushOpenNotes? flushOpen,
    StillNamed? stillNamed,
    LinkRewriteProgress? onProgress,
    bool forGood = false,
    bool evenIfDifferent = false,
  }) async {
    final paths = [for (final file in group.files) file.path];
    merges.add((paths, kept));
    await flushOpen?.call();
    if (mergeReport case final report?) return report;
    final copies = paths.where((path) => path != kept).toList();
    for (final copy in copies) {
      await delete(copy);
    }
    return MergeReport(trashed: copies);
  }

  @override
  Future<void> delete(String path) async {
    if (failDeletes.contains(path)) {
      throw StateError('"$path" is held by another process');
    }
    final row = _requireRow(path);
    if (_trashEnabled) {
      final parts = splitFileName(p.basename(path));
      final trashName = row.isDir
          ? _uniqueTrashName(parts.base, '')
          : _uniqueTrashName(parts.base, parts.ext);
      _markTrashed(path, trashName);
    } else {
      _removeSubtree(path);
    }
    _bump();
    final held = deletesHeldAfter[path];
    if (held != null) await held.future;
  }

  @override
  Future<Map<String, Object>> deleteAll(List<String> paths) =>
      _each(paths, delete);

  @override
  Future<Map<String, Object>> restoreAllTrash(List<String> trashNames) =>
      _each(trashNames, restoreTrash);

  @override
  Future<Map<String, Object>> deleteAllTrash(List<String> trashNames) =>
      _each(trashNames, deleteTrashPermanently);

  static Future<Map<String, Object>> _each(
    List<String> items,
    Future<void> Function(String item) action,
  ) async {
    final failed = <String, Object>{};
    for (final item in items) {
      try {
        await action(item);
      } on Object catch (error) {
        failed[item] = error;
      }
    }
    return failed;
  }

  @override
  Future<void> replaceFile(String path, List<int> bytes) async {
    final row = _requireRow(path);
    if (_trashEnabled) {
      final parts = splitFileName(p.basename(path));
      final parent = parentOf(path);
      final copy = resolvePath(
        parent,
        _uniqueInParent(parent, parts.base, parts.ext),
      );
      _addRow(copy, isDir: false).content = row.content;
      _markTrashed(copy, _uniqueTrashName(parts.base, parts.ext));
      // The trash names where it came from: the file, not the copy.
      final made = _trash.removeLast();
      _trash.add(
        _TrashEntry(
          name: made.name,
          originalPath: path,
          deletedAt: made.deletedAt,
          rootId: made.rootId,
          rowIds: made.rowIds,
        ),
      );
    }
    final root = _root;
    if (root != null) File(p.join(root, path)).writeAsBytesSync(bytes);
    _bump();
  }

  @override
  Future<FileReplacement> replaceFileWith(
    String path,
    File temp, {
    DiskStamp? unchanged,
  }) async {
    final trashed = _trashEnabled;
    await replaceFile(path, temp.readAsBytesSync());
    temp.deleteSync();
    return (trashed: trashed, stamp: null);
  }

  @override
  Future<List<TrashItem>> trashItems() async {
    return [
      for (final entry in _trash)
        TrashItem(
          name: entry.name,
          originalPath: entry.originalPath,
          deletedAt: entry.deletedAt,
        ),
    ];
  }

  @override
  Future<Note> restoreTrash(String trashName) async {
    final entry = _findTrash(trashName);
    if (entry == null) {
      throw StateError('Not a managed trash item: "$trashName"');
    }
    final row = _rowByTrashName(trashName)!;
    final originalParent = parentOf(entry.originalPath);
    final originalDir = _findRow(originalParent);
    final restoreParent = originalDir != null && originalDir.isDir
        ? originalParent
        : '';
    // The original name comes from the manifest, as in the real ops: the
    // trash name may carry a collision timestamp.
    final originalName = p.basename(entry.originalPath);
    String base;
    String ext;
    if (row.isDir) {
      base = originalName;
      ext = '';
    } else {
      final parts = splitFileName(originalName);
      base = parts.base;
      ext = parts.ext;
    }
    final target = _uniqueInParent(restoreParent, base, ext);
    final newRel = resolvePath(restoreParent, target);
    _untrash(entry, newRel);
    _bump();
    return _noteAt(newRel);
  }

  @override
  Future<void> deleteTrashPermanently(String trashName) async {
    final entry = _findTrash(trashName);
    if (entry == null) {
      throw StateError('Not a managed trash item: "$trashName"');
    }
    _dropTrash(entry);
  }

  @override
  Future<void> emptyTrash() async {
    _trash.toList().forEach(_dropTrash);
  }

  // -- internal model --------------------------------------------------

  void _bump() => bumpTree();

  /// A tree revision, which moved rows in [folders] alone (row ids, 0 = the
  /// root) or anywhere when null: what the real indexer says of a reindex
  /// that changed a title, or of a create (#1132).
  void bumpTree({Set<int>? folders}) {
    _revision++;
    _treeRevision++;
    _moves.record(
      revision: _revision,
      treeRevision: _treeRevision,
      folders: folders,
    );
    if (!_events.isClosed) {
      _events.add(_revision);
    }
    if (!_treeEvents.isClosed) {
      _treeEvents.add(_treeRevision);
    }
  }

  /// A revision that moved nothing the tree draws (#751): a save's new size
  /// and time. The real indexer reports it as `IndexChange.contents`.
  void bumpContents() {
    _revision++;
    _moves.record(revision: _revision);
    if (!_events.isClosed) {
      _events.add(_revision);
    }
  }

  final TreeMoves _moves = TreeMoves();

  @override
  Set<int>? foldersMovedSince(int since, {required bool tree}) =>
      _moves.since(since, tree: tree);

  /// The row as an indexed note, with the frontmatter fields the real
  /// indexer would have derived from its content (T-M4-02) — so a widget
  /// test can pin a note by writing `pinned: true` into it, exactly as a
  /// person would.
  Note _toNote(_Row row) {
    final fm = row.isDir ? null : parseFrontmatter(row.content);
    return Note(
      id: row.id,
      path: row.path,
      parent: _parentIdOf(row.path),
      name: row.name,
      nameKey: nameSortKey(row.name),
      isDir: row.isDir,
      size: row.size,
      modified: row.modified,
      created: row.created,
      title: fm?.fields['title']?.first,
      date: fm?.date,
      pinned: fm?.pinned ?? false,
      words: row.isDir
          ? null
          : WordCount.wordsIn(SourceBuffer.fromText(row.content)),
    );
  }

  Note _noteAt(String path) => _toNote(_requireRow(path));

  /// Every live (untrashed) note row as an indexed note; folders included.
  Iterable<Note> _liveNotes() sync* {
    for (final row in _rows) {
      if (!row.trashed) yield _toNote(row);
    }
  }

  /// The rows of everything that is not in the trash.
  Iterable<Note> get liveRows => _liveNotes();

  /// Every live note paired with its parsed frontmatter (null for folders
  /// and for notes without a block).
  Iterable<(Note, Frontmatter?)> _liveFrontmatter() sync* {
    for (final row in _rows) {
      if (row.trashed || row.isDir) continue;
      yield (_toNote(row), parseFrontmatter(row.content));
    }
  }

  _Row? _findRow(String path) {
    for (final row in _rows) {
      if (!row.trashed && row.path == path) return row;
    }
    return null;
  }

  /// The directory row whose path spells [path] in any case, or null: the
  /// folder [ensureFolder] reuses rather than making a second one under a
  /// different spelling (#847).
  _Row? _findDirIgnoringCase(String path) {
    final exact = _findRow(path);
    if (exact != null && exact.isDir) return exact;
    final lower = _asciiLowerCase(path);
    for (final row in _rows) {
      if (!row.trashed && row.isDir && _asciiLowerCase(row.path) == lower) {
        return row;
      }
    }
    return null;
  }

  _Row _requireRow(String path) {
    final row = _findRow(path);
    if (row == null) throw StateError('No indexed note at "$path"');
    return row;
  }

  int _parentIdOf(String path) {
    final parent = parentOf(path);
    if (parent.isEmpty) return 0;
    final row = _findRow(parent);
    return row == null ? 0 : row.id;
  }

  void _checkParent(String parentPath) {
    if (parentPath.isEmpty) return;
    final row = _findRow(parentPath);
    if (row == null || !row.isDir) {
      throw StateError('Parent folder not found: "$parentPath"');
    }
  }

  /// Collision-free name for [base] + [ext] inside [parent], mirroring the
  /// numeric-suffix strategy of the real ops.
  String _uniqueInParent(
    String parent,
    String base,
    String ext, {
    String? exclude,
  }) {
    for (var i = 0; i < 100; i++) {
      final candidate = i == 0 ? '$base$ext' : '${base}_$i$ext';
      final rel = resolvePath(parent, candidate);
      if (rel == exclude) return candidate;
      if (_findRow(rel) == null) return candidate;
    }
    throw StateError('Could not find a free name for "$base$ext"');
  }

  /// Collision-safe trash name, mirroring the real trash naming: the plain
  /// name, or a timestamped one on collision.
  String _uniqueTrashName(String base, String ext) {
    final plain = '$base$ext';
    if (!_trashNameTaken(plain)) return plain;
    var suffix = trashTimestampSuffix(DateTime.now());
    while (_trashNameTaken('$base.$suffix$ext')) {
      suffix++;
    }
    return '$base.$suffix$ext';
  }

  bool _trashNameTaken(String name) =>
      _rows.any((row) => row.trashed && row.trashName == name);

  /// The fake's clock: one millisecond per row made, so the orders by
  /// time are the creation order (#726).
  int _rowClock = 0;

  _Row _addRow(String path, {required bool isDir}) {
    final now = DateTime.fromMillisecondsSinceEpoch(_rowClock++);
    final row = _Row(id: _nextId++, path: path, isDir: isDir)
      ..modified = now
      ..created = now;
    _rows.add(row);
    return row;
  }

  void _repath(String oldPath, String newPath) {
    final subtree = <_Row>[
      for (final row in _rows)
        if (!row.trashed && (row.path == oldPath || isUnder(oldPath, row.path)))
          row,
    ];
    for (final row in subtree) {
      row.path = row.path == oldPath
          ? newPath
          : '$newPath${row.path.substring(oldPath.length)}';
    }
  }

  void _markTrashed(String path, String trashName) {
    final ids = <int>{
      for (final row in _rows)
        if (!row.trashed && (row.path == path || isUnder(path, row.path)))
          row.id,
    };
    final root = _requireRow(path);
    for (final id in ids) {
      _rowById(id)!.trashed = true;
    }
    root.trashName = trashName;
    _trash.add(
      _TrashEntry(
        name: trashName,
        originalPath: path,
        deletedAt: DateTime.now(),
        rootId: root.id,
        rowIds: ids,
      ),
    );
  }

  void _removeSubtree(String path) {
    final ids = <int>{
      for (final row in _rows)
        if (!row.trashed && (row.path == path || isUnder(path, row.path)))
          row.id,
    };
    _rows.removeWhere((row) => ids.contains(row.id));
  }

  _TrashEntry? _findTrash(String name) {
    for (final entry in _trash) {
      if (entry.name == name) return entry;
    }
    return null;
  }

  _Row? _rowByTrashName(String name) {
    for (final row in _rows) {
      if (row.trashed && row.trashName == name) return row;
    }
    return null;
  }

  void _untrash(_TrashEntry entry, String newRel) {
    _trash.remove(entry);
    final prefix = entry.originalPath;
    for (final id in entry.rowIds) {
      final row = _rowById(id);
      if (row == null) continue;
      final old = row.path;
      row
        ..path = row.id == entry.rootId
            ? newRel
            : '$newRel${old.substring(prefix.length)}'
        ..trashed = false
        ..trashName = null;
    }
  }

  void _dropTrash(_TrashEntry entry) {
    _trash.remove(entry);
    _rows.removeWhere((row) => entry.rowIds.contains(row.id));
  }

  _Row? _rowById(int id) {
    for (final row in _rows) {
      if (row.id == id) return row;
    }
    return null;
  }
}

/// The fake's frontmatter-field source: parses each live note's content
/// on demand, which is cheap at the handful of notes a widget test has.
final class _FakeFieldSource implements FieldSource {
  new(this._session);

  final FakeLibrarySession _session;

  @override
  Future<List<Note>> pinnedNotes() async {
    final notes = [
      for (final note in _session._liveNotes())
        if (note.pinned) note,
    ]..sort((a, b) => a.path.compareTo(b.path));
    return notes;
  }

  @override
  Future<List<Note>> notesWithField(
    String key,
    String value, {
    int? limit,
    String? after,
  }) async {
    final wanted = value.trim().toLowerCase();
    final name = key.trim().toLowerCase();
    final out = <Note>[];
    for (final (note, fm) in _session._liveFrontmatter()) {
      final values = fm?.fields[name];
      if (values == null) continue;
      if (wanted.isEmpty || values.any((v) => v.toLowerCase() == wanted)) {
        out.add(note);
      }
    }
    out.sort((a, b) => a.path.compareTo(b.path));
    final past = after == null
        ? out
        : [
            for (final note in out)
              if (note.path.compareTo(after) > 0) note,
          ];
    return limit == null ? past : past.take(limit).toList();
  }

  @override
  Future<List<TypedNote>> typedNotes(
    Set<String> types, {
    String? folder,
  }) async {
    final out = <TypedNote>[];
    for (final (note, fm) in _session._liveFrontmatter()) {
      final type = fm?.fields['type']?.firstOrNull?.toLowerCase();
      if (type == null || !types.contains(type)) continue;
      if (folder != null && !isUnder(folder, note.path)) continue;
      out.add(TypedNote(row: note, type: type, fields: fm!.fields));
    }
    return out..sort((a, b) => a.path.compareTo(b.path));
  }

  @override
  Future<List<TypedNote>> notesOf(List<int> ids, Set<String> keys) async => [
    for (final id in ids)
      for (final (note, fm) in _session._liveFrontmatter())
        if (note.id == id)
          TypedNote(
            row: note,
            type: fm?.fields['type']?.firstOrNull?.toLowerCase() ?? '',
            fields: fm?.fields ?? const {},
          ),
  ];

  @override
  Future<List<Note>> filesUnder(String folder, String extension) async => [
    for (final row in _session._rows)
      if (!row.isDir &&
          !row.trashed &&
          isUnder(folder, row.path) &&
          row.path.toLowerCase().endsWith(extension))
        _session._noteAt(row.path),
  ]..sort((a, b) => a.path.compareTo(b.path));

  @override
  Future<int> countWithField(String key, String value) async =>
      (await notesWithField(key, value)).length;

  @override
  Future<List<({Note note, String value})>> fieldValues(String key) async {
    final name = key.trim().toLowerCase();
    final out = [
      for (final (note, fm) in _session._liveFrontmatter())
        for (final value in fm?.fields[name] ?? const <String>[])
          (note: note, value: value),
    ];
    return out..sort((a, b) => a.note.path.compareTo(b.note.path));
  }

  @override
  Future<List<String>> topValues(String key, {int limit = 20}) async {
    final name = key.trim().toLowerCase();
    final counts = <String, int>{};
    for (final (_, fm) in _session._liveFrontmatter()) {
      for (final value in fm?.fields[name] ?? const <String>[]) {
        counts[value] = (counts[value] ?? 0) + 1;
      }
    }
    final values = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    return values.take(limit).toList();
  }

  @override
  Future<List<FieldKeyCount>> fieldKeys() async {
    final counts = <String, int>{};
    for (final (_, fm) in _session._liveFrontmatter()) {
      for (final key in fm?.fields.keys ?? const <String>[]) {
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }
    final keys = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    return [
      for (final key in keys) FieldKeyCount(key: key, count: counts[key]!),
    ];
  }
}

/// The fake's template source: the live notes under the configured
/// folder, named the way the real repo names them.
final class _FakeTemplateSource implements TemplateSource {
  new(this._session);

  final FakeLibrarySession _session;

  @override
  Future<String> get folder => _session.templateFolder;

  @override
  Future<List<TemplateEntry>> templates() async {
    final root = await folder;
    final out = <TemplateEntry>[];
    for (final note in _session._liveNotes()) {
      if (note.isDir || !note.name.toLowerCase().endsWith('.md')) continue;
      if (!note.path.startsWith('$root/')) continue;
      var name = note.path.substring(root.length + 1);
      name = name.substring(0, name.length - 3);
      out.add(TemplateEntry(path: note.path, name: name));
    }
    return out
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}

/// One in-memory row of the fake index (a live or trashed note/folder).
final class _Row {
  /// Creates a row at library-relative [path].
  new({required this.id, required this.path, required this.isDir});

  final int id;
  final bool isDir;

  /// When the row was written by the fake, and when it was made: a
  /// counter stamps each new row, so rows made in order sort in that
  /// order (#726). A test may set them.
  DateTime modified = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime created = DateTime.fromMillisecondsSinceEpoch(0);

  /// The file's size in bytes; a test may set it (#726).
  int size = 0;

  /// The note's content (created notes; the fake never edits it).
  String content = '';

  /// Library-relative slash path; kept on its original value while trashed.
  String path;

  bool trashed = false;

  /// Name inside `.trash/` while [trashed]; unique among trashed rows.
  String? trashName;

  /// Display name: the last path segment.
  String get name => p.basename(path);
}

/// One manifest entry of the fake trash.
final class _TrashEntry {
  /// Creates a manifest entry for the trashed subtree rooted at [rootId].
  new({
    required this.name,
    required this.originalPath,
    required this.deletedAt,
    required this.rootId,
    required this.rowIds,
  });

  /// Name inside `.trash/`.
  final String name;

  /// Library-relative path before the delete.
  final String originalPath;

  /// When the item was deleted.
  final DateTime deletedAt;

  /// Row id of the trashed root.
  final int rootId;

  /// Row ids of the whole trashed subtree.
  final Set<int> rowIds;
}

/// The fake's [WikilinkSuggester]: the notes it holds as `[[` rows (stem,
/// folder dimmed), their headings read off the note's own content after a
/// `#`, and a book's place form from the target's extension (#475).
final class _FakeWikilinkSuggester implements WikilinkSuggester {
  /// Creates a suggester over [_session]'s rows.
  new(this._session);

  final FakeLibrarySession _session;

  @override
  Future<List<NoteSuggestion>> notes(String query) async {
    final q = query.trim().toLowerCase();
    final notes = <NoteSuggestion>[];
    for (final row in _session._rows) {
      if (row.isDir || row.trashed) continue;
      final name = p.basenameWithoutExtension(row.path);
      if (q.isNotEmpty && !name.toLowerCase().contains(q)) continue;
      final folder = p.dirname(row.path);
      notes.add(
        NoteSuggestion(
          name: name,
          folder: folder == '.' ? '' : folder,
          target: name,
        ),
      );
    }
    notes.sort((a, b) {
      final ap = q.isNotEmpty && a.name.toLowerCase().startsWith(q);
      final bp = q.isNotEmpty && b.name.toLowerCase().startsWith(q);
      if (ap != bp) return ap ? -1 : 1;
      final byFolder = a.folder.compareTo(b.folder);
      return byFolder != 0 ? byFolder : a.name.compareTo(b.name);
    });
    return notes;
  }

  @override
  Future<String> targetOf(String path) async {
    final name = p.basename(path);
    final bare = name.toLowerCase().endsWith('.md')
        ? p.basenameWithoutExtension(name)
        : name;
    final shared = _session._rows.where(
      (row) => !row.trashed && p.basename(row.path) == name,
    );
    if (shared.length <= 1) return bare;
    final folder = p.dirname(path);
    return folder == '.' ? bare : '$folder/$bare';
  }

  @override
  Future<List<NoteSuggestion>> embeds(String query) async {
    final q = query.trim().toLowerCase();
    final folder = '${await _session.attachmentsFolder}/';
    final files = <NoteSuggestion>[];
    for (final row in _session._rows) {
      if (row.isDir || row.trashed || row.path.endsWith('.md')) continue;
      final name = p.basename(row.path);
      if (q.isNotEmpty && !name.toLowerCase().contains(q)) continue;
      final dir = p.dirname(row.path);
      files.add(
        NoteSuggestion(name: name, folder: dir == '.' ? '' : dir, target: name),
      );
    }
    int rank(NoteSuggestion f) => '${f.folder}/'.startsWith(folder) ? 0 : 1;
    files.sort((a, b) {
      final byPlace = rank(a) - rank(b);
      return byPlace != 0 ? byPlace : a.name.compareTo(b.name);
    });
    final notes = {
      for (final row in _session._rows)
        if (row.path.endsWith('.md')) p.basenameWithoutExtension(row.path),
    };
    return [
      ...files,
      for (final note in await this.notes(query))
        if (notes.contains(note.name)) note,
    ];
  }

  @override
  Future<List<HeadingSuggestion>> headings(String target) async {
    final stem = p.basenameWithoutExtension(target).toLowerCase();
    final row = _session._rows
        .where(
          (row) =>
              !row.isDir &&
              !row.trashed &&
              p.basenameWithoutExtension(row.path).toLowerCase() == stem,
        )
        .firstOrNull;
    if (row == null) return const <HeadingSuggestion>[];
    return <HeadingSuggestion>[
      for (final heading in outlineOfText(row.content))
        HeadingSuggestion(heading.text),
    ];
  }

  @override
  Future<List<BlockIdSuggestion>> blocks(String target) async {
    final stem = p.basenameWithoutExtension(target).toLowerCase();
    final row = _session._rows
        .where(
          (row) =>
              !row.isDir &&
              !row.trashed &&
              p.basenameWithoutExtension(row.path).toLowerCase() == stem,
        )
        .firstOrNull;
    if (row == null) return const <BlockIdSuggestion>[];
    return <BlockIdSuggestion>[
      for (final block in blockAnchorsOfText(row.content))
        BlockIdSuggestion(block.id, excerpt: block.excerpt),
    ];
  }

  @override
  Future<List<HeadingSuggestion>> headingsAcross(String query) async {
    final q = query.trim().toLowerCase();
    return <HeadingSuggestion>[
      for (final row in _session._rows)
        if (!row.isDir && !row.trashed && row.path.endsWith('.md'))
          for (final heading in outlineOfText(row.content))
            if (heading.text.toLowerCase().contains(q))
              HeadingSuggestion(
                heading.text,
                path: row.path,
                target: p.basenameWithoutExtension(row.path),
              ),
    ];
  }

  @override
  Future<List<BlockIdSuggestion>> blocksAcross(String query) async {
    final q = query.trim().toLowerCase();
    return <BlockIdSuggestion>[
      for (final row in _session._rows)
        if (!row.isDir && !row.trashed && row.path.endsWith('.md'))
          for (final block in blockAnchorsOfText(row.content))
            if ('${block.id} ${block.excerpt}'.toLowerCase().contains(q))
              BlockIdSuggestion(
                block.id,
                excerpt: block.excerpt,
                path: row.path,
                target: p.basenameWithoutExtension(row.path),
              ),
    ];
  }

  @override
  Future<List<BookSuggestion>> bookPlaces(String target) async {
    switch (p.extension(target).toLowerCase()) {
      case '.pdf':
        return const <BookSuggestion>[
          BookSuggestion(form: 'page=', hint: 'type a number'),
        ];
      case '.epub':
        return const <BookSuggestion>[
          BookSuggestion(form: 'chapter=', hint: 'name a file in the book'),
        ];
      case '.cbz' || '.cbr' || '.cb7' || '.cbt':
        return const <BookSuggestion>[
          BookSuggestion(form: 'page=', hint: 'type a number'),
        ];
      default:
        return const <BookSuggestion>[];
    }
  }
}

/// The fake's [WorkspaceSlot]: bound to the root the session had when it was
/// made (#1083), as the real one is; what it keeps is the session's workspace.
final class _FakeWorkspaceSlot implements WorkspaceSlot {
  new(this._session, this._root);

  final FakeLibrarySession _session;
  final String? _root;

  @override
  Future<Workspace> load() async => _session.workspace;

  @override
  Future<void> save(Workspace workspace) async {
    _session
      ..workspace = workspace
      ..workspacesByRoot[_root] = workspace;
  }
}

/// [text] lowercased the way SQLite's `NOCASE` collation and `lower()`
/// fold it — A–Z only, everything else as it is — so a case-insensitive
/// lookup here answers exactly where the index would (#1246). Dart's own
/// `toLowerCase` is Unicode, which would let a test pass on a pairing the
/// real library does not fold.
String _asciiLowerCase(String text) {
  final units = List<int>.generate(text.length, (i) {
    final unit = text.codeUnitAt(i);
    return unit >= 0x41 && unit <= 0x5A ? unit + 0x20 : unit;
  }, growable: false);
  return String.fromCharCodes(units);
}
